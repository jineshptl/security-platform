# Security Platform

A shared security scanner for my GitHub repos.

- Syft lists packages.
- Grype checks for vulnerabilities.
- GitHub Actions blocks PRs with high or critical issues.

## Setup

    git clone https://github.com/jineshptl/security-platform.git
    cd security-platform
    brew install syft grype jq gh
    gh auth login

## Scan

    ./scripts/scan-url.sh https://github.com/OWNER/REPO
    ./scripts/scan.sh path/to/app
    ./scripts/sbom.sh path/to/app
    ./scripts/scan-all.sh

## Exit Codes

- 0 = Pass
- 2 = High or critical vulnerability
- Other = Error

## Add a Repo

1. Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml) into .github/workflows/ and merge it.
2. Add OWNER/REPO to policy/repos.txt.
3. Run ./scripts/protect-all.sh.

## Limits

- Checks packages, not code or secrets.
- Does not check Terraform settings.
- Python packages need exact versions.
- Some Go and Java packages may be missed.

More: [Security Platform Guide](confluence/security-platform.md)
