# Security Platform

Checks my repos for vulnerable packages.

## What it does

1. Lists every package in an app (Syft)
2. Checks them for known vulnerabilities (Grype)
3. Fails on high or critical
4. Blocks the pull request

## Setup

```bash
git clone https://github.com/jineshptl/security-platform.git
cd security-platform
brew install syft grype jq gh
gh auth login
```

## Commands

Scan a GitHub repo (public):

```bash
./scripts/scan-url.sh https://github.com/jineshptl/python-demo-app
```

Scan a local folder:

```bash
./scripts/scan.sh path/to/app
```

List packages only:

```bash
./scripts/sbom.sh path/to/app
```

Test the scanner, should fail:

```bash
./scripts/scan.sh known-vulnerable/high-flask
```

See the result code, right after a scan:

```bash
echo $?
```

- 0 = pass
- 2 = high or critical found
- other = scan broke

## Add to a repo

1. Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml) to `.github/workflows/` and merge it
2. Add the repo to `policy/repos.txt`
3. Block bad pull requests (needs admin access):

```bash
./scripts/protect-all.sh
```

This repo has its own rule, because its checks have different names:

```bash
./scripts/protect.sh jineshptl/security-platform policy/protect-platform.json
```

## Limits

- packages only, not code, secrets or Terraform
- Python packages need exact versions
