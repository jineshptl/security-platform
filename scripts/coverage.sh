#!/usr/bin/env bash
# lists every repo of one owner and shows which ones are scanned (read only)
# usage: scripts/coverage.sh [owner]
# exit codes: 0 = all scanned, 2 = some are not, other = error
set -euo pipefail

owner="${1:-jineshptl}"
list="$(dirname "$0")/../policy/repos.txt"

query='query($owner: String!, $endCursor: String) {
  repositoryOwner(login: $owner) {
    repositories(first: 50, after: $endCursor, ownerAffiliations: OWNER) {
      pageInfo { hasNextPage endCursor }
      nodes {
        nameWithOwner
        isArchived
        primaryLanguage { name }
        workflows: object(expression: "HEAD:.github/workflows") {
          ... on Tree { entries { object { ... on Blob { text } } } }
        }
        defaultBranchRef { target { ... on Commit {
          committedDate
          statusCheckRollup { contexts(first: 100) { nodes { ... on CheckRun { name } } } }
        } } }
      }
    }
  }
}'

data="$(gh api graphql --paginate -f owner="$owner" -f query="$query")"

# PR scan is "yes" only if main calls scan.yml and the check really ran
rows="$(jq -rs --rawfile list "$list" '
  ($list | ascii_downcase | split("\n")) as $nightly
  | [.[].data.repositoryOwner.repositories.nodes[]
    | (.defaultBranchRef.target) as $commit
    | ([.workflows.entries[]?.object.text // "" | split("\n")[]
        | select(test("^\\s*uses:\\s*jineshptl/security-platform/.github/workflows/scan.yml@"))] | length > 0) as $calls
    | ([$commit.statusCheckRollup.contexts.nodes[]?.name] | index("scan / scan") != null) as $ran
    | (if $calls and $ran then "yes" elif $calls then "not run" else "no" end) as $pr
    | (if (.nameWithOwner | ascii_downcase) as $n | $nightly | index($n) then "yes" else "no" end) as $night
    | (if .isArchived then "archived"
       elif $commit == null then "empty"
       elif $pr == "yes" and $night == "yes" then "scanned"
       elif $pr == "no" and $night == "no" then "NOT SCANNED"
       else "PARTLY SCANNED" end) as $status
    | [$status, .nameWithOwner, .primaryLanguage.name // "none",
       ($commit.committedDate // "none")[:10], $pr, $night]]
  | sort[] | @tsv' <<< "$data")"

[ -n "$rows" ] || { echo "no repos found for $owner" >&2; exit 1; }

while IFS=$'\t' read -r status repo language date pr night; do
  printf '%-15s %-17s %-12s %-8s %-8s %s\n' "$status" "$language" "$date" "$pr" "$night" "$repo"
done <<< $'STATUS\tREPO\tLANGUAGE\tLAST COMMIT\tPR SCAN\tNIGHTLY\n'"$rows"

total="$(grep -cvE '^(archived|empty)' <<< "$rows" || true)"
scanned="$(grep -c '^scanned' <<< "$rows" || true)"
echo "$scanned of $total repos scanned"

[ "$scanned" -eq "$total" ] || exit 2
