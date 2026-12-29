#!/usr/bin/env bash
# checks the exceptions file and applies it to one Grype report
# usage: scripts/exceptions.sh FILE [OWNER/REPO [path/to/grype.json]]
# exit codes: 0 = ok, 2 = a finding has no active exception, 1 = error
set -euo pipefail

file="${1:?give the exceptions file}"
repo="${2:-}"
report="${3:-}"
today="$(date -u +%F)"

# one bad entry stops every scan, so a mistake can't be missed
bad="$(jq -rs '
  def ok: type == "object"
    and keys == ["end_date", "id", "owner", "package", "reason", "repo"]
    and all(.[]; type == "string" and test("[^[:space:]]") and (test("[[:cntrl:]]") | not))
    and (.end_date as $d | (try ($d | strptime("%Y-%m-%d") | mktime | strftime("%Y-%m-%d")) catch "") == $d);
  if length != 1 or (.[0] | type) != "array" then "file must be one list"
  else .[0] | to_entries[] | select(.value | ok | not) | "entry \(.key + 1) has a missing or wrong field" end
' "$file")" || { echo "cannot read exceptions file: $file" >&2; exit 1; }
[ -z "$bad" ] || { echo "exceptions file: $bad" >&2; exit 1; }

[ -n "$repo" ] || exit 0

if [ -z "$report" ]; then
  jq -r --arg repo "$repo" --arg today "$today" '.[] | select(.repo == $repo)
    | (if .end_date >= $today then "ACTIVE" else "EXPIRED" end)
      + " EXCEPTION: \(.package) \(.id), until \(.end_date), owner \(.owner): \(.reason)"' "$file"
  exit 0
fi

# every high or critical needs its own active exception
result="$(jq -r --slurpfile list "$file" --arg repo "$repo" --arg today "$today" '
  [.matches[] | select(.vulnerability.severity | IN("High", "Critical"))
    | .artifact.name as $package
    | [.vulnerability.id, .relatedVulnerabilities[]?.id] as $ids
    | any($list[0][]; .repo == $repo and .package == $package and .end_date >= $today
        and (.id as $id | $ids | index($id) != null))]
  | if length == 0 then "error" elif all then "ok" else "blocked" end' "$report")" || exit 1

case "$result" in
  ok) echo "every high or critical finding has an active exception" ;;
  blocked) exit 2 ;;
  *) echo "cannot use report: $report" >&2; exit 1 ;;
esac
