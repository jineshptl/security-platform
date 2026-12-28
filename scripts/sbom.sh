#!/usr/bin/env bash
# usage: scripts/sbom.sh ../python-demo-app
set -euo pipefail

app="${1:?give the app folder}"
out="$app/reports/sbom.cdx.json"

[ -d "$app" ] || { echo "no such folder: $app"; exit 1; }
mkdir -p "$app/reports"

syft scan "dir:$app" --exclude './.venv/**' -o "cyclonedx-json=$out"
jq -r '.components[] | select(.type=="library") | "\(.name)==\(.version)"' "$out"
