# Security Platform

Shared security checks for my repos.

## Scan

```bash
brew install syft grype jq
./scripts/scan-url.sh https://github.com/jineshptl/python-demo-app
```

Fails on high or critical.

## Add to a repo

Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml)

## Block bad PRs

Add the repo to `policy/repos.txt`, then:

```bash
./scripts/protect-all.sh
```

Checks packages only.
