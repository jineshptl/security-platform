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

# a partial clone has no old commits, so deleted keys would be missed
partial="$(git -C "$target" rev-parse --is-shallow-repository)"
if [ "$partial" = "true" ]; then
  echo "partial clone, run this first: git fetch --unshallow" >&2
  exit 1
fi

# --redact hides the secret, because logs of public repos are public
# --no-allow-signatures stops a code comment from hiding a key
# --include adds places that are skipped by default
betterleaks git "$target" --redact --no-banner --exit-code 2 \
  --no-allow-signatures --include=merges,commit-messages
