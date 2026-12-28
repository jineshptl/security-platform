#!/usr/bin/env bash
# looks for passwords and keys in a repo, including old commits
# usage: scripts/scan-secrets.sh FOLDER or https://github.com/OWNER/REPO
set -euo pipefail

target="${1:?give a repo folder or GitHub link}"

case "$target" in
  https://github.com/*)
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    GIT_TERMINAL_PROMPT=0 git clone --quiet "$target" "$tmp/repo"
    target="$tmp/repo"
    ;;
esac

# --redact hides the secret, because logs of public repos are public
betterleaks git "$target" --redact --no-banner --exit-code 2
