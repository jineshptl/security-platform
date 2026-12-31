# Drills

Break an app on purpose and check that the scan catches it.
Everything runs on a copy in /tmp, so nothing real changes.
Run the commands from the security-platform folder.

    rm -rf /tmp/drill
    git clone -q https://github.com/jineshptl/python-demo-app.git /tmp/drill

## 1. Old package

    echo 'urllib3==1.24.1' >> /tmp/drill/requirements.txt
    ./scripts/scan.sh /tmp/drill; echo "exit: $?"
    git -C /tmp/drill restore .

Fails with exit 2. The table lists urllib3 as High.

Fix: use the version in the FIXED IN column.

## 2. Package with no version

    echo 'requests' >> /tmp/drill/requirements.txt
    ./scripts/scan.sh /tmp/drill; echo "exit: $?"
    git -C /tmp/drill restore .

Fails with exit 1: `use an exact version (==) for each package`.

Fix: write the version, like `requests==2.32.5`.

## 3. Broken exceptions file

    echo 'oops' > /tmp/bad.json
    EXCEPTIONS_FILE=/tmp/bad.json ./scripts/scan.sh /tmp/drill; echo "exit: $?"

Fails with exit 1: `cannot read exceptions file`.

Fix: undo the last change to `policy/exceptions.json`.

## 4. Version that doesn't exist

    ./scripts/update-app.sh jineshptl/python-demo-app v9.9.9; echo "exit: $?"

Fails with exit 1: `no such version: v9.9.9`. No PR is opened.

## 5. Missing lock file (not caught yet)

    rm -rf /tmp/drill-node
    git clone -q https://github.com/jineshptl/node-orders-api.git /tmp/drill-node
    rm /tmp/drill-node/package-lock.json
    ./scripts/scan.sh /tmp/drill-node; echo "exit: $?"

Passes with exit 0, but it shouldn't. Express is never checked.
Look at the package list, not only the result.

## 6. Key deleted, but still in an old commit

This makes a fake key in a new folder. Never use a real one, and don't push it.

    rm -rf /tmp/drill-key && git init -q /tmp/drill-key
    echo "token = \"ghp_$(openssl rand -hex 18)\"" > /tmp/drill-key/key.py
    git -C /tmp/drill-key add . && git -C /tmp/drill-key commit -qm "add key"
    git -C /tmp/drill-key rm -q key.py && git -C /tmp/drill-key commit -qm "remove key"
    ./scripts/scan-secrets.sh /tmp/drill-key; echo "exit: $?"

Fails with exit 2, even though the file is gone.

![A key found in key.py, shown as REDACTED](leak.png)

Fix: make a new key and turn off the old one. Then clean up the code.

## 7. Only part of the history

    rm -rf /tmp/drill-part
    git clone -q --depth 1 https://github.com/jineshptl/python-demo-app.git /tmp/drill-part
    ./scripts/scan-secrets.sh /tmp/drill-part; echo "exit: $?"

Fails with exit 1: `partial clone`. Old commits are missing, so a leak could hide there.

Fix: `git -C /tmp/drill-part fetch --unshallow`, then scan again.

## 8. Exception that ran out

    echo 'urllib3==1.24.1' >> /tmp/drill/requirements.txt
    echo '[{"repo":"demo/app","package":"urllib3","id":"GHSA-test","owner":"me","reason":"drill","end_date":"2026-01-01"}]' > /tmp/old.json
    EXCEPTIONS_FILE=/tmp/old.json ./scripts/scan.sh /tmp/drill demo/app; echo "exit: $?"
    git -C /tmp/drill restore .

Shows `EXPIRED EXCEPTION` and fails with exit 2.

Fix: upgrade the package. If it needs more time, the owner asks for a new end date in a pull request.

## 9. One repo in the list can't be scanned

    printf 'jineshptl/python-demo-app\njineshptl/not-a-repo\n' > /tmp/repos.txt
    ./scripts/scan-all.sh /tmp/repos.txt; echo "exit: $?"

The good repo is still scanned. The other says `SCAN FAILED`, and the run ends with exit 1.

![One repo passes and one says SCAN FAILED](scan-failed.png)

Fix: check the name and that you have access. Don't count it as clean.

## See it on GitHub

These PRs stay open to show a blocked merge:

- [Broken code](https://github.com/jineshptl/python-demo-app/pull/8): test fails
- [App won't start](https://github.com/jineshptl/python-demo-app/pull/9): build fails
- [Old package](https://github.com/jineshptl/python-demo-app/pull/10): scan fails
