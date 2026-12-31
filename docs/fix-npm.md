# Fix a vulnerable npm package by hand

For JavaScript apps. No security background needed. Go one step at a time.

You need Node, and a terminal open in the folder that has `package-lock.json`.
If PowerShell blocks `npm`, open Command Prompt instead. If this is a work computer, ask IT first.

## 1. Make a safe copy

```bash
git switch -c fix-packages
npm ci --ignore-scripts
npm test
```

Write down the test result. You will compare it at the end.

`--ignore-scripts` stops new packages from running their own setup code. A few apps need that setup, so if the tests can't start, ask for help.

## 2. See what is wrong

```bash
npm audit
```

For each problem, read three things: the package name, the severity, and "fix available".

- Critical or High: fix first.
- Moderate or Low: fix after that.

If it says `ENOLOCK`, you are in the wrong folder, or the app has no lock file.

## 3. Does it affect users?

```bash
npm audit --omit=dev
```

This hides test and build tools. What is left is in the app itself, so fix that first.

It only hides the others. It does not fix them. "0 vulnerabilities" here can still mean problems in step 2.

## 4. Find where it comes from

```bash
npm ls PACKAGE
```

- Right under your app's name: you installed it. Go to 5a.
- Deeper down: another package brought it in. Go to 5b.

## 5. Fix it

Try the easy way first:

```bash
npm audit fix --ignore-scripts
```

If npm itself crashes, try a newer one: `npx npm@latest audit fix --ignore-scripts`.

If that is not enough, fix one package at a time.

**5a. You installed it.** Use the fixed version from `npm audit`:

```bash
npm install --ignore-scripts PACKAGE@VERSION
```

**5b. Another package brought it in.** Upgrade that other package the same way. If there is no newer one, force the safe version:

```bash
npm pkg set overrides.PACKAGE=VERSION
npm install --ignore-scripts
```

Don't use `--force`. It can make big changes that break the app.

## 6. Check

```bash
npm audit
npm test
```

The problem should be gone, and the tests should match step 1. Also open the app and try it.

## 7. Save it

```bash
git add package.json package-lock.json
git commit -m "Upgrade vulnerable packages"
git push -u origin fix-packages
```

Open a pull request. Someone else should look at it before it is merged.

## Stop and ask for help if

- the tests worked before and fail now
- there is no fixed version
- the first number of the version changes, like 2.x to 3.x
- the app is one the business can't work without

## Practice

This makes a small app with an old, vulnerable package. Do it in an empty folder, and delete it after.

```bash
mkdir npm-practice && cd npm-practice
npm init -y
npm install --ignore-scripts mkdirp@0.5.1
npm audit
npm ls minimist
npm pkg set overrides.minimist=1.2.8
npm install --ignore-scripts
npm audit
```

The first audit shows 2 critical. The last one shows 0.
