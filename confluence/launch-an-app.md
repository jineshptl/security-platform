# Launch an app safely

Follow this before an app goes live for the first time, or when one of its packages has a new vulnerability.

Go in order. Don't start a step until the one before it is done.

You need `git`, `gh`, and the tools from [Setup](../README.md#setup). Run the commands from the `security-platform` folder.

Set the app once and stay in the same terminal:

```bash
app=OWNER/REPO
```

## 1. Fill in the facts

Copy this into the app's launch ticket. Ask the people who built it.

    App:
    Owner after launch:
    Users: internal only / public
    Data it uses or saves:
    Where it runs:
    What it can access:
    Launch date, and can it move:

**Done when:** every line has an answer. No owner means no launch.

## 2. Get a clean copy

```bash
rm -rf /tmp/app
gh repo clone "$app" /tmp/app
```

**Done when:** the app is in `/tmp/app`.

## 3. Scan it

```bash
./scripts/scan.sh /tmp/app; echo "exit: $?"
./scripts/scan-secrets.sh /tmp/app; echo "exit: $?"
```

| Exit | Do this |
|---|---|
| 0 for both | Check that the app's packages are in the list, then go to step 6 |
| 2 from the first | Go to step 4 |
| 2 from the second | Go to step 5 |
| Anything else | The scan broke. Read the error, fix it, scan again |

**Done when:** both scans finished and you wrote down the results.

## 4. Fix the package

See where the app uses it:

```bash
grep -rn "PACKAGE" /tmp/app --include='*.py'
```

Then:

1. Make a branch: `git -C /tmp/app switch -c fix-packages`
2. Change the package to the version under `FIXED IN`. Python: `requirements.txt`. JavaScript: [Fix an npm package by hand](../docs/fix-npm.md).
3. Run the app's tests. If there are none, open the app and try each main feature.
4. Do step 3 again.
5. Commit, push and open a pull request.

If there is no fixed version, do one of these:

- turn off the feature that uses it
- replace the package
- limit the app to internal users
- add an exception with an owner and an end date: [Exceptions](../README.md#exceptions)

**Done when:** the scan ends with exit 0, or there is an exception with an end date.

## 5. Replace a leaked key

Skip this if step 3 found no leak.

1. Make a new key and turn off the old one.
2. Check the logs for use you don't recognize.
3. Store the new key outside the code, like in a secret manager.
4. Remove the old one from the code.

**Done when:** the old key no longer works.

The scan will still find the old key in past commits. Ask the repo owner about cleaning them.

## 6. Try it in a test environment

- [ ] It starts and the main features work
- [ ] People must sign in, unless it is meant to be public
- [ ] It can only reach what it needs
- [ ] No passwords in the code or the logs
- [ ] Someone gets an alert when it fails
- [ ] You went back to the old version once, and it worked

**Done when:** every box is checked.

## 7. Decide

| Decision | Choose it when |
|---|---|
| Launch | Steps 1 to 6 are done |
| Launch with limits | A small risk is left. Start with internal users or a small group |
| Wait | A High or Critical problem is open, or there is no owner |

Write the decision, the reason and who made it in the ticket.

**Done when:** the owner agrees and everyone who needs to know was told.

## 8. Launch and watch

1. Launch it.
2. Try the main features.
3. Watch errors and logs.
4. If something is wrong, go back to the old version first. Find out why after.

**Done when:** it ran for a full working day with no new errors.

## 9. Keep it scanned

Connect the app so every change is checked: [Connect one repo](scan-many-repos.md#4-connect-one-repo).

**Done when:** the app shows as `scanned` in `./scripts/coverage.sh`.
