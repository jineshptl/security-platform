#!/usr/bin/env bash
# opens a PR that moves one app to a new version
# usage: scripts/update-app.sh OWNER/REPO v1.2.0
set -euo pipefail

repo="${1:?give owner/repo}"
export version="${2:?give a version, like v1.2.0}"

sha="$(gh api "repos/jineshptl/security-platform/commits/tags/$version" --jq .sha)" || { echo "no such version: $version" >&2; exit 1; }
export sha

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
gh repo clone "$repo" "$tmp/app" -- --quiet
cd "$tmp/app"

grep -qs "scan.yml@" .github/workflows/security.yml || { echo "$repo is not connected to the scan" >&2; exit 1; }

perl -pi -e 's{scan\.yml\@.*}{scan.yml\@$ENV{sha} # $ENV{version}}' .github/workflows/security.yml
if git diff --quiet; then
  echo "$repo already uses $version"
  exit 0
fi

git switch --quiet -c "use-$version"
git commit --quiet -am "Use security scan $version"
git push --quiet -u origin "use-$version"
gh pr create --title "Use security scan $version" --body "Moves the scan to $version."
