#!/usr/bin/env bash
# usage: scripts/scan.sh ../python-demo-app
set -euo pipefail

app="${1:?give the app folder}"

"$(dirname "$0")/sbom.sh" "$app"

# keep grype last, its exit code is the result
grype "sbom:$app/reports/sbom.cdx.json" --fail-on high -o table -o "json=$app/reports/grype.json"
