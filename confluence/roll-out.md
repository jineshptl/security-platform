# Roll out a new version

Apps stay on their version until you update them. Go in this order: release, one app, then the rest.

Changes to `policy/exceptions.json` and `policy/repos.txt` don't need a rollout.

## Before you start

- Your change is merged and the checks are green.
- You are in the `security-platform` folder and signed in to `gh`.
- Pick a number: v1.2.1 = small fix, v1.3.0 = something new, v2.0.0 = apps must change something.

Set it once. The other commands use it, so stay in the same terminal.

```bash
version=v1.3.0
```

## 1. Release

```bash
git switch main && git pull
gh release create "$version" --target "$(git rev-parse HEAD)" --title "$version" --notes "What changed"
```

## 2. Update one app

```bash
./scripts/update-app.sh jineshptl/python-demo-app "$version"
sleep 30
gh pr checks "use-$version" --repo jineshptl/python-demo-app --watch
```

If it's green, merge it:

```bash
gh pr merge "use-$version" --repo jineshptl/python-demo-app --merge --delete-branch
```

If it's red, stop here and fix it. The other apps are not affected.

## 3. Update the rest

Open the PRs:

```bash
for repo in $(cat policy/repos.txt); do ./scripts/update-app.sh "$repo" "$version"; done
```

Merge the green ones:

```bash
sleep 30
for repo in $(grep -v python-demo-app policy/repos.txt); do
  gh pr checks "use-$version" --repo "$repo" --watch && gh pr merge "use-$version" --repo "$repo" --merge --delete-branch
done
```

A red one is skipped. Open its PR and read the log.

## 4. Check

```bash
sleep 90
./scripts/coverage.sh
```

Every app in `policy/repos.txt` should say `scanned`.

## Go back

Use the last good version. This opens a PR, so merge it like in step 2.

```bash
version=v1.2.0
./scripts/update-app.sh jineshptl/python-demo-app "$version"
```

Never move or delete a tag. Release a new one.
