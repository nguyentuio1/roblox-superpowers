# Task 033: `hooks/pre-push` template

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 014
**Blocks:** 037, 042

## Goal

Pre-push hook: runs a gitleaks scan on the commits being pushed (history-based, not just staged) and runs the Lune test suite once more. Catches secrets that slipped through pre-commit (e.g., via `--no-verify`) and stale broken commits.

## Files

- Create: `hooks/pre-push`
- Create: `hooks/pre-push.cmd`

## Steps

- [ ] **1. `hooks/pre-push`** — bash

```bash
#!/usr/bin/env bash
set -euo pipefail

# roblox-superpowers pre-push hook.
# git passes: <local-ref> <local-sha> <remote-ref> <remote-sha>  (one per line on stdin)

fail=0

echo "→ gitleaks (full history of pushed commits)..."
if command -v gitleaks >/dev/null 2>&1; then
    while read -r local_ref local_sha remote_ref remote_sha; do
        if [ "$local_sha" = "0000000000000000000000000000000000000000" ]; then
            # Deletion — nothing to scan
            continue
        fi
        if [ "$remote_sha" = "0000000000000000000000000000000000000000" ]; then
            # New branch — scan from root to local_sha
            range="$local_sha"
        else
            range="$remote_sha..$local_sha"
        fi
        echo "  scanning $range"
        gitleaks detect --log-opts="$range" --redact --no-banner || fail=1
    done
else
    echo "  WARN gitleaks not installed (install via rokit install or separately)"
fi

echo "→ Lune tests..."
if command -v lune >/dev/null 2>&1; then
    lune run tests/run-all.luau || fail=1
fi

if [ $fail -ne 0 ]; then
    echo ""
    echo "❌ pre-push failed."
    echo "   gitleaks hit → rotate the secret, rewrite history if necessary (git filter-repo)."
    echo "   Test failure → fix, commit, push again."
    echo "   DO NOT --no-verify without team approval."
    exit 1
fi

echo "✅ pre-push checks passed"
```

- [ ] **2. `hooks/pre-push.cmd`** — Windows

```cmd
@echo off
setlocal enabledelayedexpansion
set fail=0

echo ^-^> gitleaks (pushed commits)...
where gitleaks >nul 2>nul || (echo   WARN gitleaks not installed & goto tests)
for /f "tokens=1,2,3,4" %%A in ('type con') do (
    if "%%B"=="0000000000000000000000000000000000000000" (
        rem deletion, skip
    ) else if "%%D"=="0000000000000000000000000000000000000000" (
        gitleaks detect --log-opts="%%B" --redact --no-banner || set fail=1
    ) else (
        gitleaks detect --log-opts="%%D..%%B" --redact --no-banner || set fail=1
    )
)

:tests
echo ^-^> Lune tests...
where lune >nul 2>nul && (lune run tests\run-all.luau || set fail=1)

if !fail! neq 0 (
    echo.
    echo [FAILED] pre-push.
    exit /b 1
)
echo [OK] pre-push checks passed
```

(Note: Windows cmd doesn't handle stdin-per-line cleanly. A robust implementation would use PowerShell; for v0.1 the bash version is the primary path, and Windows users can run through git-bash which uses the bash variant.)

- [ ] **3. Update `hooks/install-hooks.luau`** — already generalized to cover pre-push in task 032. Nothing else needed here; the installer loops `{ "pre-commit", "pre-push" }`.

- [ ] **4. Live test on a throwaway repo**

```bash
temp=$(mktemp -d)
cd "$temp"
git init -b main
git commit --allow-empty -m "initial"
cp -r "<path-to-roblox-superpowers>/hooks/pre-push" .git/hooks/pre-push
chmod +x .git/hooks/pre-push

# Inject a fake secret
echo 'api_key = "AKIAIOSFODNN7EXAMPLE"' > src/secret.luau
git add src/secret.luau
git commit -m "test: accidentally commit a secret" --no-verify
git remote add origin /dev/null  # fake remote for testing
# Simulate a push
echo "refs/heads/main $(git rev-parse HEAD) refs/heads/main 0000000000000000000000000000000000000000" | .git/hooks/pre-push
cd -
```

Expected: non-zero exit, gitleaks flags the AWS-style test key.

## Verification

- Both hook variants exist.
- Installer (updated in task 032) copies the appropriate one.
- Live test detects a planted secret.

## Commit

```bash
git add hooks/pre-push hooks/pre-push.cmd
git commit -m "feat(hooks): add pre-push template (gitleaks history scan + lune tests)"
```
