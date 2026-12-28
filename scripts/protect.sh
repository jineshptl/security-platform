#!/usr/bin/env bash
# usage: scripts/protect.sh jineshptl/python-demo-app
set -euo pipefail

repo="${1:?give owner/repo}"
rule="$(dirname "$0")/../policy/protect-main.json"

id="$(gh api "repos/$repo/rulesets" --jq '.[] | select(.name == "protect main") | .id')"

if [ -n "$id" ]; then
  gh api -X PUT "repos/$repo/rulesets/$id" --input "$rule" --jq '.name + ": " + .enforcement'
else
  gh api -X POST "repos/$repo/rulesets" --input "$rule" --jq '.name + ": " + .enforcement'
fi
