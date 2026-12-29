#!/usr/bin/env bash
# checks the findings table: a real finding, an empty report, a failed scan
set -euo pipefail

cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# old flask must be listed as High
app=known-vulnerable/high-flask
code=0
./scripts/scan.sh "$app" > /dev/null || code=$?
[ "$code" -eq 2 ] || { echo "high-flask: got $code, want 2"; exit 1; }
./scripts/findings.sh high-flask "$app/reports/grype.json" | tee "$tmp/rows"
grep -q '| 2.2.2 | High |' "$tmp/rows" || { echo "High finding is missing"; exit 1; }
echo "finding is listed: ok"

# an empty report must not look clean
touch "$tmp/empty.json"
if ./scripts/findings.sh empty "$tmp/empty.json"; then
  echo "empty report passed"
  exit 1
fi
echo "empty report fails: ok"

# a failed scan must be in the table
echo "jineshptl/no-such-repo" > "$tmp/list"
code=0
GITHUB_STEP_SUMMARY=/dev/null ./scripts/scan-all.sh "$tmp/list" > "$tmp/out" || code=$?
[ "$code" -eq 1 ] || { echo "failed scan: got $code, want 1"; exit 1; }
grep -q '| jineshptl/no-such-repo | SCAN FAILED |' "$tmp/out" || { echo "failed scan is not in the table"; exit 1; }
echo "failed scan is listed: ok"
