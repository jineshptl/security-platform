# Security Platform Guide

## How It Works

1. A PR is opened.
2. Syft lists packages.
3. Grype checks for vulnerabilities.
4. High or critical issues block the PR.

Nightly scans check all repos for new vulnerabilities.

## Add a Repo

1. Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml) into .github/workflows/ and merge it.
2. Add OWNER/REPO to policy/repos.txt.
3. Run ./scripts/protect-all.sh.

## Fix a Failed Scan

1. Find the vulnerable package.
2. Check the FIXED IN versions.
3. Upgrade to a safe version.
4. Test the app and push again.

Python packages need exact versions, like flask==3.1.3.

## What It Does Not Check

- Your own code
- Secrets
- Terraform settings
- Some Go and Java packages
- Python projects with only pyproject.toml
