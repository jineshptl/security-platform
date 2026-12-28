# Security Platform

Shared security checks for my repos.

## Test .gitignore

```bash
git check-ignore -v .env prod.tfvars reports/sbom.json
```

Should show all 3 files which were added into gitignore.

