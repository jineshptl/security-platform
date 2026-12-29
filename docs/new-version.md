# Release a new version

Apps stay on their version until you update them.

Changes to `policy/exceptions.json` and `policy/repos.txt` don't need a release.

## 1. Pick a number

- v1.2.1 = small fix
- v1.3.0 = something new
- v2.0.0 = apps must change something to keep working

## 2. Release it

Merge your change first, then:

    git switch main && git pull
    gh release create v1.3.0 --target "$(git rev-parse HEAD)" --title "v1.3.0" --notes "What changed"

## 3. Update one app first

    ./scripts/update-app.sh jineshptl/python-demo-app v1.3.0

This opens a PR. Merge it when the checks are green.

## 4. Update the rest

    for repo in $(cat policy/repos.txt); do ./scripts/update-app.sh "$repo" v1.3.0; done

Apps that already have it are skipped.

## If it breaks

Go back to the last good version:

    ./scripts/update-app.sh jineshptl/python-demo-app v1.2.0

Never move or delete a tag. Release a new one.
