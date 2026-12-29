#!/usr/bin/env bash
# scans main of every repo in policy/repos.txt and lists all findings
# usage: scripts/scan-all.sh [list file]
# exit codes: 0 = pass, 2 = high or critical found, 1 = a scan broke
set -euo pipefail

here="$(dirname "$0")"
list="${1:-$here/../policy/repos.txt}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

results=""
findings=""
count=0
broke=0
high=0

while read -r repo || [ -n "$repo" ]; do
  [ -n "$repo" ] || continue
  echo "== $repo"
  count=$((count + 1))
  report="$tmp/$count.json"
  code=0
  "$here/scan-url.sh" "https://github.com/$repo" "$report" < /dev/null || code=$?

  # a scan with no readable report counts as broken
  rows=""
  if [ "$code" -eq 0 ] || [ "$code" -eq 2 ]; then
    rows="$("$here/findings.sh" "$repo" "$report")" || code=1
  fi

  case "$code" in
    0) text="pass" ;;
    2) text="high or critical found"; high=1 ;;
    *) text="SCAN FAILED (exit $code)"; broke=$((broke + 1)); rows="| $repo | SCAN FAILED | ? | ? | ? | ? |" ;;
  esac
  results="$results| $repo | $text |"$'\n'
  [ -z "$rows" ] || findings="$findings$rows"$'\n'
done < "$list"

[ "$count" -gt 0 ] || { echo "no repos in $list" >&2; exit 1; }

# GitHub shows these tables on the run page
{
  printf '| Repo | Result |\n|---|---|\n%s\n' "$results"
  printf '| Repo | Package | Version | Severity | Fixed in | ID |\n|---|---|---|---|---|---|\n%s\n' "$findings"
  total="$(printf '%s' "$findings" | grep -cv 'SCAN FAILED' || true)"
  echo "$total findings in $((count - broke)) repos. $broke scans failed."
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"

[ "$broke" -eq 0 ] || exit 1
[ "$high" -eq 0 ] || exit 2
