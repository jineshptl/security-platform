#!/usr/bin/env bash
# usage: scripts/scan-url.sh https://github.com/jineshptl/python-demo-app
set -euo pipefail

url="${1:?give a GitHub repo link}"
case "$url" in
  https://github.com/*) ;;
  *) echo "not a GitHub link: $url"; exit 1 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/app"

curl -fsSL "${url%.git}/archive/HEAD.tar.gz" -o "$tmp/repo.tgz"
tar xzf "$tmp/repo.tgz" -C "$tmp/app" --strip-components 1

"$(dirname "$0")/scan.sh" "$tmp/app"
