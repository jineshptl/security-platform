#!/usr/bin/env bash
# usage: scripts/scan-url.sh https://github.com/OWNER/REPO [file to save the report]
set -euo pipefail

url="${1:?give a GitHub repo link}"
url="${url%.git}"
save="${2:-}"
case "$url" in
  https://github.com/*) ;;
  *) echo "not a GitHub link: $url"; exit 1 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/app"

curl -fsSL "$url/archive/HEAD.tar.gz" -o "$tmp/repo.tgz"
tar xzf "$tmp/repo.tgz" -C "$tmp/app" --strip-components 1

code=0
"$(dirname "$0")/scan.sh" "$tmp/app" "${url#https://github.com/}" || code=$?

# save only finished scans, a failed one can leave a bad report behind
if [ -n "$save" ] && { [ "$code" -eq 0 ] || [ "$code" -eq 2 ]; }; then
  cp "$tmp/app/reports/grype.json" "$save"
fi
exit "$code"
