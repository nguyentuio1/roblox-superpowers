---
name: adopting-roblox-superpowers
description: Agent-neutral — non-destructively retrofit roblox-superpowers onto an existing Roblox project. Idempotent — missing pieces added, existing files left alone. Dry-run by default.
---

# adopting-roblox-superpowers

## When to invoke

- User says "add roblox-superpowers to my existing project".
- `/roblox-adopt` slash command.
- First step of `/roblox-feature` when `default.project.json` exists but plugin artifacts are missing.

## Steps

### 1. Detect project type

Automatically classifies as `game` or `library` based on the existing `default.project.json` structure. Ask the user if uncertain.

### 2. Gather vars

Same inputs as scaffolding, except `PROJECT_NAME` and `WALLY_SCOPE` may be inferable from `wally.toml` if present.

### 3. Dry-run

```bash
vars='{"PROJECT_NAME":"<name>","WALLY_SCOPE":"<scope>",...}'
lune run skills/adopting-roblox-superpowers/scripts/adopt.luau /path/to/existing "$vars"
```

Output lists every file that WOULD be created. Show this to the user.

### 4. Ask for confirmation

Prompt the user: "Apply these changes?"

### 5. Apply

```bash
lune run skills/adopting-roblox-superpowers/scripts/adopt.luau /path/to/existing "$vars" --apply
```

### 6. Commit the retrofit

```bash
cd /path/to/existing
git add -A   # OK here: user reviewed the diff
git commit -m "chore: adopt roblox-superpowers workflow baseline"
```

### 7. Guide follow-ups

- Install pre-commit/pre-push hooks: `cp hooks/pre-commit .git/hooks/ && chmod +x .git/hooks/pre-commit` (details in task 032/033 templates once installed).
- Configure branch protection on GitHub per `docs/branch-protection.md`.
- Run `selene src` and `stylua --check src` — expect violations in existing code. Fix incrementally, tracked in issues.

## Idempotency guarantee

Running `adopt.luau` twice with no changes between runs MUST be a no-op on disk (no file content changes, no new files). Task 027 tests this.

## Do not

- Do not overwrite files that exist.
- Do not run with `--apply` before showing the dry-run diff to the user.
- Do not `git add -A` before the user has reviewed the adoption diff.
