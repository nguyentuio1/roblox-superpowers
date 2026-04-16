# Task 039: `/roblox-scaffold` slash command

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 024
**Blocks:** 049

## Goal

Wire up `/roblox-scaffold` as a shortcut to the scaffolding skill.

## Files

- Create: `commands/roblox-scaffold.md`

## Steps

- [ ] **1. Create `commands/roblox-scaffold.md`**

```markdown
---
name: roblox-scaffold
description: Bootstrap a new Roblox game or library with roblox-superpowers baseline — strict-Luau, Rojo/Wally/Lune/Selene/StyLua, CI, CODEOWNERS, SECURITY.md, branch-protection guide.
---

# /roblox-scaffold

Creates a new Roblox project in a target directory you specify.

## What happens

1. Agent invokes `scaffolding-roblox-project` skill.
2. Prompts for: game-or-library, project name, target directory, Wally scope, author, GitHub org, contact domain, license choice.
3. Materializes template → runs `git init` → `rokit install` → `wally install` → `lune run tests/run-all.luau`.
4. Prints next steps (branch protection, Rojo serve).

## Agent instructions

Read `skills/scaffolding-roblox-project/SKILL.md` and follow its steps. Ask the user for each input one at a time; do not pre-fill values.
```

## Verification

File exists.

## Commit

```bash
git add commands/roblox-scaffold.md
git commit -m "feat(command): add /roblox-scaffold slash command"
```
