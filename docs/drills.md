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

## See it on GitHub

These PRs stay open to show a blocked merge:

- [Broken code](https://github.com/jineshptl/python-demo-app/pull/8): test fails
- [App won't start](https://github.com/jineshptl/python-demo-app/pull/9): build fails
- [Old package](https://github.com/jineshptl/python-demo-app/pull/10): scan fails
