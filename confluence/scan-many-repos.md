# Set up scanning for many repos

Follow this to go from "we don't know what we have" to every repo being checked.

Go in order and at your own speed. Move on when a step says it is done, not when a date says so.

You need `gh` signed in with access to the repos, and the tools from [Setup](../README.md#setup). Run the commands from the `security-platform` folder.

Using this outside my account? Copy this repo first, then replace `jineshptl` with your own account name in `scripts/`, `policy/repos.txt` and the block in step 4.

## 1. List every repo

```bash
owner=OWNER
gh repo list "$owner" --limit 5000 \
  --json nameWithOwner,pushedAt,primaryLanguage,isArchived \
  --jq '.[] | [.nameWithOwner, .pushedAt[:10], .primaryLanguage.name, .isArchived] | @csv' > /tmp/repos.csv
wc -l < /tmp/repos.csv
```

Open it in a spreadsheet and add four columns: `Owner`, `Used by`, `Public or internal`, `Group`.

It only has repos you can access. Ask teams if they keep code anywhere else. Don't commit this file, it can list private repos.

**Done when:** the count matches what GitHub shows.

## 2. Put them in groups

| Group | Put it here if |
|---|---|
| A | It is public, has private data, or the business stops without it |
| B | People use it, but it is not in A |
| C | No changes in a year and nobody says they use it |

- Find one owner for each repo in A and B.
- Ask before you archive anything in C.
- Mark systems that can never stop. They stay on report only.

**Done when:** every repo has a group, and every A has an owner.

## 3. Pick a tool

Choose about 20 repos: different languages, one old app, and a few small scripts. Run each tool on the same 20.

- [ ] It finds a problem you know is there. Use the apps in `known-vulnerable/`
- [ ] It tells you when it can't read something. Use the tests in [Drills](../docs/drills.md)
- [ ] Most of what it finds is real. Check ten by hand
- [ ] Someone new can understand the result
- [ ] It only needs read access
- [ ] You know the price for all repos, not only for 20

The next steps use the scan in this repo. With another tool, the order stays the same.

**Done when:** one tool passes, and its gaps are written down.

## 4. Connect one repo

Start with one that is easy to fix.

```bash
repo=OWNER/REPO
rm -rf /tmp/connect
gh repo clone "$repo" /tmp/connect
git -C /tmp/connect switch -c add-security-scan
mkdir -p /tmp/connect/.github/workflows
cat > /tmp/connect/.github/workflows/security.yml <<'YML'
name: Security

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  scan:
    uses: jineshptl/security-platform/.github/workflows/scan.yml@af5f771ed58906841ab0c035c09688e35f4f3daf # v1.2.0
YML
git -C /tmp/connect add .github/workflows/security.yml
git -C /tmp/connect commit -m "Add security scan"
git -C /tmp/connect push -u origin add-security-scan
(cd /tmp/connect && gh pr create --title "Add security scan" --body "Checks packages and looks for leaked keys. It only reports, it does not block.")
```

If the main branch is not called `main`, change it in the file.

Merge the PR, then add the repo to `policy/repos.txt` with a PR here. The nightly scan reads public repos only.

**Done when:** `scan / scan` shows up on the PR, and `./scripts/coverage.sh "$owner"` says `scanned`.

## 5. Report only

Right now a red check does not stop anyone from merging. Keep it that way while people learn.

For each problem found:

1. Check that it is real. Is that version really used? Is there a fix?
2. Send it to the owner with the package, the fixed version and the link.
3. Agree on a date.

A message you can copy:

> Hi, your repo NAME now has a security scan. Nothing is blocked.
> It found one serious problem: PACKAGE VERSION. Version FIXED solves it.
> Can you upgrade it by DATE? I can help if you get stuck.

**Done when:** the owner knows what to do, and each serious problem has a date.

## 6. Add more repos

Repeat steps 4 and 5 in this order:

1. The 20 repos from step 3
2. The rest of group A
3. Group B, one team at a time
4. Group C repos that are staying

Stop and fix the process if owners are confused, false alarms pile up, or messages go unanswered. Then go on.

**Done when:** every repo is scanned, archived, or on a list with a reason.

## 7. Turn on blocking

Do this one repo at a time, only when:

- [ ] the owner agreed
- [ ] there are no serious problems open
- [ ] it is not a system that must never be blocked
- [ ] people know how to ask for an [exception](../README.md#exceptions)

```bash
./scripts/protect.sh "$repo"
```

After this, changes to the main branch need a pull request with a green scan.

To undo it, open the repo on GitHub, go to Settings, Rules, Rulesets, and disable `protect main`.

**Done when:** a test PR with an old package can't be merged.

## 8. Keep it working

| How often | Do this |
|---|---|
| Every day | Look at the nightly scan. A broken scan is not a pass |
| Every two weeks | Write down the four numbers below |
| Every month | Run step 1 again to find new repos |
| When the scan changes | [Roll out a new version](roll-out.md) |
| When a big vulnerability is in the news | Run `./scripts/scan-all.sh` and look for the package |

The four numbers:

    Repos scanned, out of the total:
    Serious problems open:
    Age of the oldest one, in days:
    Repos with no owner:

**Done when:** someone else can do this without asking you.
