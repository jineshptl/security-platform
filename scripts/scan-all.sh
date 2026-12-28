#!/usr/bin/env bash
# scans main of every repo in policy/repos.txt
# usage: scripts/scan-all.sh [list file]
set -euo pipefail

here="$(dirname "$0")"
list="${1:-$here/../policy/repos.txt}"
rows=""
result=0

while read -r repo; do
  echo "== $repo"
  code=0
  "$here/scan-url.sh" "https://github.com/$repo" < /dev/null || code=$?
  case "$code" in
    0) text="pass" ;;
    2) text="high or critical found" ;;
    *) text="scan broke (exit $code)" ;;
  esac
  [ "$code" -eq 0 ] || result=1
  rows="$rows| $repo | $text |"$'\n'
done < "$list"

# GitHub shows this table on the run page
printf '| Repo | Result |\n|---|---|\n%s' "$rows" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
exit "$result"
