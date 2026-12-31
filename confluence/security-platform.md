# Security Platform Guide

## How It Works

1. A PR is opened.
2. Syft lists packages.
3. Grype checks for vulnerabilities.
4. Betterleaks looks for passwords and keys, including in old commits.
5. High or critical issues, or a secret, fail the scan. With the merge rule on, that blocks the PR.

The nightly scan checks the packages of every repo in policy/repos.txt. It does not look for secrets.

## Add a Repo

1. Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml) into .github/workflows/ and merge it.
2. Add OWNER/REPO to policy/repos.txt.
3. When the owner is ready to block bad merges, run `./scripts/protect.sh OWNER/REPO`.

## Fix a Failed Scan

1. Find the vulnerable package.
2. Check the FIXED IN versions.
3. Upgrade to a safe version.
4. Test the app and push again.

Python packages need exact versions, like flask==3.1.3.

## If a Secret Is Found

1. Cancel the key and make a new one. Deleting it from the code is not enough.
2. Move the new one out of the code.
3. Ask the repo owner about cleaning the old commits.

## What It Does Not Check

- Your own code
- Terraform settings
- Docker images
- npm test and build tools (dev dependencies)
- Some Go and Java packages
- Python projects with only pyproject.toml
- Projects without a lock file, like Node without package-lock.json
- Secrets outside Git, like in PR comments or CI settings
