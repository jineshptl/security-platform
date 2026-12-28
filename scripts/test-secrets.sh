#!/usr/bin/env bash
# makes fake keys in temporary repos and checks that the scan finds them
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

fake_key() { echo "ghp_$(openssl rand -hex 18)"; }

new_repo() {
  git init --quiet -b main "$tmp/$1"
  cd "$tmp/$1"
  echo 'print("hello")' > app.py
  save "start"
}

save() {
  git add .
  git commit --quiet --allow-empty -m "$1"
}

check() {
  code=0
  "$here/scan-secrets.sh" "$tmp/$1" || code=$?
  echo "$1: got $code, want $2"
  [ "$code" -eq "$2" ]
}

new_repo clean
check clean 0

new_repo deleted-key
echo "token = \"$(fake_key)\"" > key.py
save "add key"
rm key.py
save "remove key"
check deleted-key 2

git clone --quiet --depth 1 "file://$tmp/deleted-key" "$tmp/partial-clone"
check partial-clone 1

new_repo allow-comment
echo "token = \"$(fake_key)\" # betterleaks:allow" > key.py
save "add key"
check allow-comment 2

new_repo commit-message
save "use $(fake_key)"
check commit-message 2

new_repo merge-commit
git switch --quiet -c other
echo 1 > other.txt
save "other"
git switch --quiet main
git merge --quiet --no-ff --no-commit other
echo "token = \"$(fake_key)\"" > key.py
save "merge"
check merge-commit 2
