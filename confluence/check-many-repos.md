# Check many repos for vulnerable packages

Use this when there are hundreds of repos and nobody knows what is in them.

This plan is for about 1,000 repos in six months. The goal is to **check** every app. Fixing is separate work, but urgent problems go to their owner right away.

## First 30 days

### Week 1: make a list

```bash
gh repo list OWNER --limit 2000 \
  --json nameWithOwner,pushedAt,primaryLanguage,isArchived \
  --jq '.[] | [.nameWithOwner, .pushedAt[:10], .primaryLanguage.name, .isArchived] | @csv' > repos.csv
wc -l < repos.csv
```

This only sees GitHub repos you have access to. Ask teams about code kept anywhere else.

Also ask which systems can never go down.

### Week 2: sort it

| Group | What is in it |
|---|---|
| First | Open to the internet, has private data, or the business needs it every day |
| Next | Other apps people still use |
| Last | Old repos. Ask if they can be archived |

Write one owner next to each repo. "No owner" is a result too, so count it.

### Week 3: test tools

Try two or three tools on the same 20 repos. Start with what the company already pays for.

Pick a mix: different languages, one old app, and a few scripts from people who aren't developers.

| Check | Why |
|---|---|
| Does it find a problem we know is there? | Shows that it works |
| What does it skip without saying so? | A green check can be wrong |
| How many false alarms? | Too many and people stop reading |
| Is it easy to understand? | Not everyone is a developer |
| What access does it need? | The tool can be hacked too |
| What does it cost for all repos? | A pilot price can be misleading |

[Drills](../docs/drills.md) has tests you can use for the first two.

### Week 4: agree on a plan

Bring one tool, the cost, the order and the risks. Get a yes before going wider.

## Rollout

| When | Repos checked in total | What happens |
|---|---|---|
| Month 1 | 20 | Fix what confuses people |
| Months 2 and 3 | 150 | Riskiest first, results only |
| Months 4 to 6 | All | In groups, with help |

**Report first, block later.** Start blocking only when the owner agrees, and only for new, serious problems that have a fix.

For systems that can't stop, only report. Changes happen at a time the owner picks.

## Keep people on your side

- Tell teams before anything is turned on.
- Check a finding yourself before you send it.
- Send the few that matter, not the whole list.
- Open the setup change for them, so they only review it.
- Give people who aren't developers simple steps and someone to ask. Example: [Fix an npm package by hand](../docs/fix-npm.md).
- Never share a list of the worst teams.

A message you can send:

> Hi, we're checking all repos for packages with known problems. Yours is next.
> Nothing will be blocked, and you don't need to install anything.
> If we find something serious, I'll show you what it is and how to fix it.

## Keep your manager updated

Every two weeks, four numbers:

1. Repos checked, out of the total
2. Serious problems still open
3. Days the oldest one has been open
4. Repos with no owner

Then two lines: what is stuck, and what you need.

If something is urgent, tell them the same day.

## Try it small with this repo

```bash
./scripts/coverage.sh          # which repos are scanned
./scripts/scan-all.sh          # problems in every repo on the list
```

This is a small version, tested on six apps. It shows the idea, but it isn't ready for 1,000 repos.
