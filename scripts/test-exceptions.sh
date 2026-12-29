#!/usr/bin/env bash
# checks that exceptions work, using the old flask test app
set -euo pipefail

cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export EXCEPTIONS_FILE="$tmp/exceptions.json"

# makes one exception, then changes it with a jq filter
entry() {
  jq -n '[{repo: "test/app", package: "flask", id: "CVE-2023-30861",
    owner: "test", reason: "test only", end_date: "2099-12-31"}]' | jq "$1" > "$EXCEPTIONS_FILE"
}

check() {
  code=0
  ./scripts/scan.sh known-vulnerable/high-flask test/app > "$tmp/log" 2>&1 || code=$?
  echo "$1: got $code, want $2"
  [ "$code" -eq "$2" ] || { cat "$tmp/log"; exit 1; }
}

entry '.'
check "active" 0
grep "ACTIVE EXCEPTION: flask" "$tmp/log"

entry '.[0].end_date = "2020-01-01"'
check "expired" 2
grep "EXPIRED EXCEPTION: flask" "$tmp/log"

entry '.[0].repo = "test/other"'
check "wrong repo" 2

entry '.[0].package = "werkzeug"'
check "wrong package" 2

entry '.[0].id = "CVE-2023-00000"'
check "wrong vulnerability" 2

entry 'del(.[0].owner)'
check "missing owner" 1

echo '[{"repo":' > "$EXCEPTIONS_FILE"
check "broken file" 1

rm "$EXCEPTIONS_FILE"
check "missing file" 1
