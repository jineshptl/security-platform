# Security Platform

A shared security scanner for my GitHub repos.

- Syft lists packages.
- Grype checks for vulnerabilities.
- Betterleaks looks for passwords and keys.
- GitHub Actions runs the scan on every PR. With the merge rule on, a failed scan blocks the merge.

![Scan results](docs/scan.png)

## How it works

    pull request -> scan.yml -> list packages -> find vulnerabilities -> find secrets -> pass or fail
    once a day   -> nightly.yml -> check the packages of every repo in policy/repos.txt

Each app has one small file, `security.yml`, that calls `scan.yml` here.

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

## Nightly scan

Checks the packages of every repo in `policy/repos.txt` once a day. It does not look for leaked passwords.

It is set for 4:17 AM New York time, but GitHub can start it hours late. The first two ran around noon.

To see the report, sign in to GitHub, open [Nightly scan](https://github.com/jineshptl/security-platform/actions/workflows/nightly.yml), click the newest run and scroll down to the summary.

![Nightly report, six repos pass](docs/nightly.png)

- Green = nothing High or Critical was found.
- Red = a problem was found, or a scan broke. Open the run to see which repo.

Example of a red run: [Nightly scan #4](https://github.com/jineshptl/security-platform/actions/runs/52992684082). I made it fail on purpose by scanning an app with an old `urllib3`.

![Red report, one app has 13 problems in urllib3 and five apps pass](docs/nightly-red.png)

GitHub also sends me an email when it fails:

![Email from GitHub, Nightly scan: All jobs have failed](docs/nightly-email.png)

To run it now:

    gh workflow run nightly.yml --repo jineshptl/security-platform

## Exit Codes

- 0 = Nothing High or Critical, and no secrets. Lower problems are listed but pass.
- 2 = High or critical vulnerability, or a secret
- Other = Error, the scan did not finish

For `coverage.sh`, 2 means some repos are not scanned.

## Add a Repo

1. Copy [security.yml](https://github.com/jineshptl/python-demo-app/blob/main/.github/workflows/security.yml) into .github/workflows/ and merge it.
2. Add OWNER/REPO to policy/repos.txt.
3. When the owner is ready to block bad merges, run `./scripts/protect.sh OWNER/REPO`.

Until step 3, the scan only reports.

## Exceptions

To accept a finding for a short time, add it to policy/exceptions.json with a PR.
Every field is required. After end_date, the finding fails the scan again.

    [{"repo": "OWNER/REPO", "package": "NAME", "id": "CVE or GHSA ID",
      "owner": "WHO", "reason": "WHY", "end_date": "YYYY-MM-DD"}]

## Files

Workflows (`.github/workflows/`)

- `scan.yml`: the scan every app uses
- `nightly.yml`: scans the packages of all apps once a day
- `test-scan.yml`: tests the scanner itself

Policy (`policy/`)

- `repos.txt`: which apps are covered
- `exceptions.json`: findings we accept for a short time
- `protect-main.json`: merge rules for the apps
- `protect-platform.json`: merge rules for this repo

Scripts (`scripts/`)

- `scan.sh`: scans one folder
- `scan-url.sh`: scans one GitHub repo
- `scan-all.sh`: scans the packages of all apps and lists the results
- `scan-secrets.sh`: looks for passwords and keys
- `sbom.sh`: lists the packages
- `findings.sh`: turns a report into table rows
- `exceptions.sh`: checks the exceptions
- `coverage.sh`: shows which repos are not scanned
- `update-app.sh`: moves an app to a new version
- `protect.sh`, `protect-all.sh`: apply the merge rules
- `install-tools.sh`: installs the tools in GitHub Actions
- `test-*.sh`: tests for the scripts

Test apps

- `known-vulnerable/`: old packages to test the scan
- `unpinned/`: packages with no version, the scan must stop

## Limits

- Does not check your own code for bugs.
- Does not check Terraform settings.
- Does not check Docker images.
- Python packages in `requirements.txt` need exact versions. A project with only `pyproject.toml` can pass without being checked.
- Skips npm test and build tools (dev dependencies).
- A project without a lock file can pass without being checked.
- Some Go and Java packages may be missed.
- Does not check for secrets outside Git, like PR comments.
- `scan-url.sh`, `scan-all.sh` and the nightly scan only work on public repos.

More: [How to scan](docs/how-to-scan.md), [Roll out a new version](confluence/roll-out.md), [Drills](docs/drills.md), [Fix an npm package by hand](docs/fix-npm.md), [Security Platform Guide](confluence/security-platform.md)

Step by step: [Launch an app safely](confluence/launch-an-app.md), [Set up scanning for many repos](confluence/scan-many-repos.md)
