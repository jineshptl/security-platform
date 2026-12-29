# Security Platform

A shared security scanner for my GitHub repos.

- Syft lists packages.
- Grype checks for vulnerabilities.
- Betterleaks looks for passwords and keys.
- GitHub Actions blocks PRs with serious issues.

![Scan results](docs/scan.png)

## Setup

    git clone https://github.com/jineshptl/security-platform.git
    cd security-platform
    brew install syft grype betterleaks jq gh
    gh auth login

## Scan

    ./scripts/scan-url.sh https://github.com/OWNER/REPO
    ./scripts/scan.sh path/to/app
    ./scripts/sbom.sh path/to/app
    ./scripts/coverage.sh
    ./scripts/scan-all.sh
    ./scripts/scan-secrets.sh https://github.com/OWNER/REPO

## Exit Codes

- 0 = Pass
- 2 = High or critical vulnerability, or a secret
- Other = Error

## Add a Repo

1. Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml) into .github/workflows/ and merge it.
2. Add OWNER/REPO to policy/repos.txt.
3. Run ./scripts/protect-all.sh.

## Exceptions

To accept a finding for a short time, add it to policy/exceptions.json with a PR.
Every field is required. After end_date, the finding fails the scan again.

    [{"repo": "OWNER/REPO", "package": "NAME", "id": "CVE-ID",
      "owner": "WHO", "reason": "WHY", "end_date": "YYYY-MM-DD"}]

## Limits

- Does not check your own code for bugs.
- Does not check Terraform settings.
- Python packages need exact versions.
- A project without a lock file can pass without being checked.
- Some Go and Java packages may be missed.
- Does not check for secrets outside Git, like PR comments.

More: [Roll out a new version](confluence/roll-out.md), [Drills](docs/drills.md), [Security Platform Guide](confluence/security-platform.md)
