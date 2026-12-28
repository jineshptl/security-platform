# Security Platform

Shared security checks for my repos.

## Setup

```bash
brew install syft grype jq
```

## Scan

```bash
# GitHub link (public repos)
./scripts/scan-url.sh https://github.com/jineshptl/python-demo-app

# local folder
./scripts/scan.sh ../python-demo-app
```

Exit code:

- 0 = pass
- 2 = high or critical found
- other = scan broke

## Test

```bash
./scripts/scan.sh known-vulnerable/high-flask
```

Should exit 2.

## Limits

Checks packages only. Not code, secrets or Terraform.

## CI

GitHub Actions runs the scan tests on every PR.
