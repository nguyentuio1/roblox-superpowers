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
