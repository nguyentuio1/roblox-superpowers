# Task 038: `/roblox-feature` slash command

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 029, 024
**Blocks:** 049

## Goal

Wire up the `/roblox-feature` slash command as the primary entry point. It delegates to the `roblox-feature-workflow` skill (task 042) with the user-provided description.

## Files

- Create: `commands/roblox-feature.md`

## Steps

- [ ] **1. Create `commands/roblox-feature.md`**

```markdown
---
name: roblox-feature
description: End-to-end Roblox feature pipeline — scaffold if needed, read Studio state, TDD, security, visual-tier gate, commit, push, PR. The "big red button" for Roblox work.
arguments:
  - name: description
    description: What to build (e.g., "add double-jump to character").
    required: true
---

# /roblox-feature

Drives the full roblox-superpowers workflow for the feature described in `{{arguments.description}}`.

## What happens

1. **Context probe** — detect project type (game/library/not-a-Roblox-project) and MCP status.
2. **Dispatch** `using-roblox-superpowers` to confirm routing.
3. **Invoke** `roblox-feature-workflow` skill with the description.
4. The workflow skill orchestrates: scaffold-if-needed → read state → TDD → security → visual gate (if needed) → commit-flow.
5. **Report** the PR URL and CI status.

## Usage

```
/roblox-feature "add double-jump to character with configurable height"
/roblox-feature "fix bug where DataStore retries don't back off exponentially"
/roblox-feature "refactor inventory to use Promise-based API"
```

## When NOT to use

- `/roblox-scaffold` if you just want to bootstrap a new project.
- `/roblox-adopt` if you want to retrofit an existing project.
- `/roblox-release` for publishing a library.

## Agent instructions

Read `skills/using-roblox-superpowers/SKILL.md` first, then dispatch `roblox-feature-workflow` with `{{arguments.description}}` as input. Do not do anything else in this turn.
```

## Verification

```bash
ls commands/roblox-feature.md
```

File exists. Once installed as a plugin, Claude Code's `/help` lists the command.

## Commit

```bash
git add commands/roblox-feature.md
git commit -m "feat(command): add /roblox-feature slash command"
```
