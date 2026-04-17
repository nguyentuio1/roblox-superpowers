---
name: roblox-commit-flow
description: Commit and push Roblox work with Conventional Commits, build a compliance-artifact PR body from checkpoint logs, open a PR via gh. Invoke after security-check passes.
---

# roblox-commit-flow

## When to invoke

- After `roblox-security-check` reports `allPassed: true`.
- After any required `verifying-visual-tier` confirmation is recorded.
- Never before security-check passes. Never to bypass a `gitleaks` hit.

## Steps

### 1. Compose the commit message

```bash
lune run skills/roblox-commit-flow/scripts/compose-commit.luau \
    <type> <scope> "<subject>" "<optional body>"
```

Types: `feat`, `fix`, `chore`, `docs`, `test`, `refactor`, `perf`, `ci`, `build`, `style`, `revert`.

Subject must be ≤ 72 chars, no trailing period, imperative mood.

### 2. Stage specific files (never `git add -A`)

```bash
git add <exact paths you changed>
```

### 3. Commit

```bash
git commit -m "<composed message>"
```

Pre-commit hook (installed by scaffolding/adopt) runs lint, tests, gitleaks. If it fails, **fix the root cause**, re-stage, create a new commit. **Never `--no-verify`.**

### 4. Push

```bash
git push -u origin <branch>
```

### 5. Open PR

```bash
body=$(lune run skills/roblox-commit-flow/scripts/build-pr-body.luau)
gh pr create --title "<type>(<scope>): <subject>" --body "$body"
```

### 6. Dispatch code review (optional in basic flow; required in full orchestrator — task 042)

For basic v0.1, just print the PR URL and stop. Full `luau-code-reviewer` dispatch is wired in task 044.

## Superpowers integration for commit/review

If superpowers is installed:
- **Before push**: invoke `superpowers:finishing-a-development-branch` to verify the branch is ready (tests pass, no uncommitted changes, CHANGELOG updated).
- **After push**: invoke `superpowers:requesting-code-review` in addition to dispatching `luau-code-reviewer`.

If superpowers is NOT installed:
- Skip those invocations.
- The basic commit-flow logic covers the essential checks.
- Print once: "Install superpowers for stricter branch-finishing discipline."

## Failure modes

| Failure | Action |
|---|---|
| Pre-commit hook fails | Fix root cause. Re-stage. New commit. Never `--no-verify`. |
| Pre-push hook fails | Same: fix and push again. |
| gitleaks hit pre-push | **HARD STOP.** Rotate the secret. Rewrite history if necessary. Never force-push to shared branches without team sign-off. |
| `gh pr create` fails | Verify `gh auth status`; if logged in, check the remote URL matches a GitHub repo. |

## Do not

- Do not `--no-verify`.
- Do not `git add -A` or `git add .` (may stage secrets).
- Do not force-push to `main`.
- Do not open a PR without a pushed branch.
