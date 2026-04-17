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
