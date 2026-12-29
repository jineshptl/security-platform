#!/usr/bin/env bash
# usage: scripts/scan.sh ../python-demo-app [OWNER/REPO]
# exceptions are used only if OWNER/REPO is given
set -euo pipefail

app="${1:?give the app folder}"
repo="${2:-}"
here="$(dirname "$0")"
exceptions="${EXCEPTIONS_FILE:-$here/../policy/exceptions.json}"
report="$app/reports/grype.json"

"$here/exceptions.sh" "$exceptions" "$repo"
"$here/sbom.sh" "$app"

code=0
grype "sbom:$app/reports/sbom.cdx.json" --fail-on high -o table -o "json=$report" || code=$?

# an exception can clear a finding (2), but never a broken scan
if [ "$code" -eq 2 ] && [ -n "$repo" ]; then
  code=0
  "$here/exceptions.sh" "$exceptions" "$repo" "$report" || code=$?
fi
exit "$code"
