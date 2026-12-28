#!/usr/bin/env bash
# applies the rule to every repo in policy/repos.txt
set -euo pipefail

here="$(dirname "$0")"
while read -r repo; do
  echo "$repo"
  "$here/protect.sh" "$repo" < /dev/null
done < "$here/../policy/repos.txt"
