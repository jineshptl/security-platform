# A new app has to go live this week

Use this when a team wants to launch an app soon and one of its packages has a new vulnerability.

The goal is a clear answer before launch day: **go**, **go with limits**, or **wait**.

## 1. Ask the team first

| Ask | Why |
|---|---|
| Who will use it? Only people with a company login, or anyone? | A public app is much riskier |
| What data does it use or save? | Personal or financial data needs more care |
| Where does it run, and what can it access? | Shows how far a problem could spread |
| Is there a list of its packages with exact versions? | Without it, the scan can't check them |
| What happens if it is a few days late? | Tells you if the date can move |
| Who looks after it once it is live? | No owner means no one fixes it later |

## 2. Day 1: is the app affected?

Get a copy and scan it. Run this from the `security-platform` folder.

```bash
rm -rf /tmp/app
git clone https://github.com/OWNER/REPO /tmp/app
./scripts/scan.sh /tmp/app; echo "exit: $?"
./scripts/scan-secrets.sh /tmp/app; echo "exit: $?"
```

Look for the package in the list, then see where the app uses it:

```bash
grep -rn "PACKAGE" /tmp/app --include='*.py'
```

Read the public advisory and answer three questions:

1. Do we have the bad version?
2. Do we use the unsafe part?
3. Is there a fixed version?

If the scan found a password or key, replace it today. Deleting it is not enough.

Not sure how to read the result? See [How to scan](../docs/how-to-scan.md).

## 3. Day 2: fix it

**There is a fix**

1. Change the version in `requirements.txt`.
2. Run the tests. If there are only a few, ask the team to try the app with you.
3. Scan again.
4. Open a pull request.

**There is no fix yet.** Pick one:

- turn off the part that uses it
- use a different package
- keep the app internal only
- wait

If someone accepts the risk for a short time, write it in `policy/exceptions.json` with an owner and an end date.

## 4. Day 3: try it somewhere safe

- Put it in a test environment.
- Add company login.
- Give it only the access it needs.
- Keep passwords out of the code.
- Practise going back to the old version.

## 5. The day before: decide

| Decision | When |
|---|---|
| Go | Fixed, tested, scan is clean, has an owner |
| Go with limits | Small risk left. Internal users only, or a small group |
| Wait | Serious problem still open, or nobody owns the app |

Don't decide on launch morning. The team needs time to plan.

## 6. Tell your manager

Put the answer first and use plain words.

> We can go live on Friday, but only for internal users.
> One package had a known problem. We upgraded it and tested it again.
> If something looks wrong, we can go back to the old version.
> I'll check it again on Monday.

If the answer is wait, say it early and give a new date.

## After launch

- Connect the app so every change is scanned: [Add a Repo](security-platform.md#add-a-repo)
- Check errors and logs on the first day.
