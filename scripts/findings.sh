#!/usr/bin/env bash
# turns one Grype report into table rows, worst first
# usage: scripts/findings.sh NAME path/to/grype.json
set -euo pipefail

name="${1:?give a name}"
report="${2:?give a grype.json file}"

# -e makes an empty or broken report an error, not a clean result
jq -e '.matches | type == "array"' "$report" > /dev/null

jq -r --arg name "$name" '
  {Critical: 0, High: 1, Medium: 2, Low: 3, Negligible: 4} as $order
  | [.matches[]
    | .vulnerability as $v
    | ([.relatedVulnerabilities[]?.id | select(startswith("CVE-"))][0] // $v.id) as $id
    | (if ($v.fix.versions | length) > 0 then $v.fix.versions | join(", ") else "no fix (\($v.fix.state))" end) as $fix
    | [$order[$v.severity] // 5, .artifact.name, .artifact.version, $v.severity, $fix, $id]]
  | unique[] | "| \($name) | \(.[1:] | join(" | ")) |"' "$report"
