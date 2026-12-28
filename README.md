# Security Platform

Shared security checks for my repos.

## Setup

```bash
brew install syft grype jq
```

## Scan

```bash
./scripts/scan-url.sh https://github.com/jineshptl/python-demo-app
```

Fails on high or critical.

## Test

```bash
./scripts/scan.sh known-vulnerable/high-flask
```

Should fail.
