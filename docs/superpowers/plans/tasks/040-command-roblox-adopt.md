# Task 040: `/roblox-adopt` slash command

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 025
**Blocks:** 049

## Goal

Wire up `/roblox-adopt` as a shortcut to the retrofit skill.

## Files

- Create: `commands/roblox-adopt.md`

## Steps

- [ ] **1. Create `commands/roblox-adopt.md`**

```markdown
---
name: roblox-adopt
description: Non-destructively retrofit roblox-superpowers onto an existing Roblox project. Idempotent — missing pieces added, existing files left alone. Shows dry-run diff before applying.
---

# /roblox-adopt

Adds the roblox-superpowers team-grade baseline (CI, CODEOWNERS, Selene/StyLua configs, SECURITY.md, branch-protection guide) to an existing project without overwriting anything.

## What happens

1. Agent invokes `adopting-roblox-superpowers` skill.
2. Detects game vs library from the existing `default.project.json`.
3. Runs a dry-run and shows the diff (list of files that WOULD be created).
4. Asks user to confirm.
5. On confirmation, applies changes, installs git hooks, commits.

## Agent instructions

Read `skills/adopting-roblox-superpowers/SKILL.md` and follow its steps. The dry-run MUST be shown to the user before any `--apply` invocation.
```

## Verification

File exists.

## Commit

```bash
git add commands/roblox-adopt.md
git commit -m "feat(command): add /roblox-adopt slash command"
```
