#!/usr/bin/env bash
# makes a fake key, deletes it, and checks that the scan still finds it
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

save() {
  git -C "$tmp" add .
  git -C "$tmp" -c user.name=test -c user.email=test@example.com commit --quiet -m "$1"
}

check() {
  code=0
  "$here/scan-secrets.sh" "$tmp" || code=$?
  echo "$1: got $code, want $2"
  [ "$code" -eq "$2" ]
}

git init --quiet "$tmp"
echo 'print("hello")' > "$tmp/app.py"
save "clean"
check "clean repo" 0

echo "token = \"ghp_$(openssl rand -hex 18)\"" > "$tmp/app.py"
save "add key"
check "key in code" 2

echo 'token = ""' > "$tmp/app.py"
save "remove key"
check "deleted key" 2
