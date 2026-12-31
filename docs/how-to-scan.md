# How to scan

Run everything from the `security-platform` folder. Set up the tools first: [Setup](../README.md#setup).

These scans only read. They don't change any repo.

## Scan one repo

**1. Look for vulnerable packages**

```bash
./scripts/scan-url.sh https://github.com/OWNER/REPO
echo "exit: $?"
```

First comes the list of packages, then the problems. Check the list too. If it is almost empty, the scan missed something.

To see what a problem looks like, scan a test app from this repo:

```bash
./scripts/scan.sh known-vulnerable/high-flask
echo "exit: $?"
```

![Flask 2.2.2 has a High problem, fixed in 2.2.5](scan-one.png)

**2. Look for leaked passwords and keys**

```bash
./scripts/scan-secrets.sh https://github.com/OWNER/REPO
echo "exit: $?"
```

This checks old commits too. The secret itself is hidden in the output.

![A key found in key.py, shown as REDACTED](leak.png)

## Scan many repos

The list is in `policy/repos.txt`, one `OWNER/REPO` per line.
That file is only for repos you own, because other scripts change them. To scan others, make your own list and use `./scripts/scan-all.sh my-list.txt`.

**1. Vulnerable packages in every repo**

```bash
./scripts/scan-all.sh
echo "exit: $?"
```

The last tables show pass or fail for each repo, and every problem with the version that fixes it.

![Six repos pass, with 0 findings](scan-many.png)

**2. Leaks in every repo**

```bash
for repo in $(cat policy/repos.txt); do
  if ./scripts/scan-secrets.sh "https://github.com/$repo" > /dev/null 2>&1; then
    echo "clean   $repo"
  else
    echo "LOOK    $repo"
  fi
done
```

For each `LOOK`, scan that repo alone to see why. It can be a leak or a scan that broke.

**3. Repos nobody scans**

```bash
./scripts/coverage.sh
```

## What the result means

| Exit | Meaning | What to do |
|---|---|---|
| 0 | Nothing serious found | Check that the package list looks right |
| 2 | High or critical problem, or a leak | Fix it, see below |
| other | The scan broke | Read the error. This is not a pass |

## Fix it

**Vulnerable package**

1. Find the package in the table and look at `FIXED IN`.
2. Change it to that version. Python: `requirements.txt`. JavaScript: [Fix an npm package by hand](fix-npm.md).
3. Run the app's tests.
4. Scan again, then open a pull request.

No fixed version? Stop using that part, or add an exception with an owner and an end date to `policy/exceptions.json`.

**Leaked password or key**

1. Make a new key and turn off the old one. Do this first.
2. Check if anyone used the old key.
3. Remove it from the code and keep the new one out of Git.

Deleting the line is not enough. The old commit still has it.
