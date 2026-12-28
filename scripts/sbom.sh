#!/usr/bin/env bash
# usage: scripts/sbom.sh ../python-demo-app
set -euo pipefail

app="${1:?give the app folder}"
out="$app/reports/sbom.cdx.json"

[ -d "$app" ] || { echo "no such folder: $app"; exit 1; }

# Syft skips Python packages that have no exact version, so stop here.
options='--(hash|index-url|extra-index-url|require-hashes|only-binary|no-binary)'
pinned='^[[:space:]]*($|#|'"$options"'|[A-Za-z0-9._-]+(\[[^]]*\])?[[:space:]]*==[[:space:]]*[0-9][^*,[:space:]]*[[:space:]]*($|[;#\\]))'
bad="$(find "$app" -name .venv -prune -o -name '*requirements*.txt' -exec grep -HnvE "$pinned" {} + || true)"
if [ -n "$bad" ]; then
  echo "use an exact version (==) for each package:" >&2
  echo "$bad" >&2
  exit 1
fi

mkdir -p "$app/reports"

syft scan "dir:$app" --exclude './.venv/**' -o "cyclonedx-json=$out"
jq -r '.components[] | select(.type=="library") | "\(.name)==\(.version)"' "$out"
