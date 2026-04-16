# Task 042: Skill `roblox-feature-workflow` (orchestrator)

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 024, 025, 029, 031, 034, 036
**Blocks:** 049

## Goal

The orchestrator skill. Drives the full end-to-end pipeline: scaffold-if-needed → read state → classify tier → TDD → security → visual-tier gate (if needed) → commit → push → PR. Each stage emits a checkpoint artifact the next stage consumes.

## Files

- Create: `skills/roblox-feature-workflow/SKILL.md`
- Create: `skills/roblox-feature-workflow/AGENTS.md`
- Create: `skills/roblox-feature-workflow/GEMINI.md`
- Create: `skills/roblox-feature-workflow/scripts/start-run.luau`
- Create: `tests/fixtures/roblox-feature-workflow-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/roblox-feature-workflow-basic.json`:

```json
{
  "skill": "roblox-feature-workflow",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "roblox-feature-workflow" }
}
```

- [ ] **2. `skills/roblox-feature-workflow/scripts/start-run.luau`**

```lua
--!strict
--[[
    Start a new orchestrated run. Allocates a fresh run-id so every stage
    writes into the same timestamped checkpoint folder.

    Emits an env-var assignment for the calling shell to `eval`:
      eval "$(lune run start-run.luau)"
    Then subsequent scripts see ROBLOX_SUPERPOWERS_RUN_ID.
]]

local process = require("@lune/process")

math.randomseed(os.time())
local id = tostring(os.time()) .. "-" .. string.format("%04x", math.random(0, 0xFFFF))

print(`export ROBLOX_SUPERPOWERS_RUN_ID={id}`)
print(`# Run id: {id}`)
```

- [ ] **3. `skills/roblox-feature-workflow/SKILL.md`**

```markdown
---
name: roblox-feature-workflow
description: Orchestrate the end-to-end Roblox feature pipeline — scaffold/adopt → read → classify tier → TDD → security → visual gate → commit/PR. The "big red button" skill. Invoked by /roblox-feature.
---

# roblox-feature-workflow

Drives the complete pipeline. Reads input as a natural-language feature description ("add double-jump to character").

## Prerequisites

- Project is a Roblox project (has `default.project.json` or `wally.toml`). If not, this skill first offers `scaffolding-roblox-project` or `adopting-roblox-superpowers` based on directory state.
- MCP server connected (for Tier 2 work). If not, Tier 1 still proceeds.
- Git repository initialized.

## Pipeline

```
┌─────────────────────────────────────────────────────────────┐
│  Input: feature description                                 │
└───────────┬─────────────────────────────────────────────────┘
            ▼
  [0] Start run → allocate run-id, set ROBLOX_SUPERPOWERS_RUN_ID
            ▼
  [1] Detect project state
        ├─ not a Roblox project → offer scaffolding-roblox-project, stop
        ├─ Roblox project but missing plugin baseline → offer adopting-roblox-superpowers
        └─ Ready → continue
            ▼
  [2] reading-roblox-state (MCP reads)
      → checkpoints/<id>/context.json  (file tree, selection, relevant scripts)
            ▼
  [3] Propose approach (briefly — 2-3 sentences, no brainstorming unless asked)
      → user confirms or redirects
            ▼
  [4] luau-tdd/classify-tier (helper) on target files
      → checkpoints/<id>/tier-classification.json
            ▼
  [5] Branch per tier:
      │
      ├─ Tier 1 or 2:
      │    luau-tdd RED → GREEN → REFACTOR
      │    (Tier 2: use Studio-via-MCP per luau-tdd/references/tier-2-protocol.md)
      │    → checkpoints/<id>/tests.json
      │
      └─ Tier 3:
          verifying-visual-tier
          → checkpoints/<id>/visual-tier.json
          (human must confirm before continuing)
            ▼
  [6] roblox-security-check
      → checkpoints/<id>/security.json
      (hard-stop if gitleaks hit)
            ▼
  [7] verifying-visual-tier  (only if skipped earlier AND diff touches Tier 3 APIs)
      → checkpoints/<id>/visual-tier.json  (updated)
            ▼
  [8] roblox-commit-flow
      - compose commit message (Conventional Commits)
      - git add <specific files>, git commit, git push
      - gh pr create with body built from checkpoint artifacts (task 045)
      - dispatch luau-code-reviewer agent (task 044)
            ▼
  [9] Watch CI (poll `gh pr checks`); report status; do NOT auto-merge
            ▼
  [DONE]
```

## Starting a run

```bash
eval "$(lune run skills/roblox-feature-workflow/scripts/start-run.luau)"
```

This exports `ROBLOX_SUPERPOWERS_RUN_ID`. Every subsequent script writes to `.roblox-superpowers/checkpoints/<id>/`.

## Agent playbook

For each stage in order:
1. Invoke the target skill (`reading-roblox-state`, `luau-tdd`, etc.).
2. Verify its exit / checkpoint file exists.
3. Never skip stages.
4. Between stages, give the human a 1-line status update.

## Failure recovery

- **Tier 1/2 test fails 3 times without progress** → stop, show output, ask human.
- **gitleaks hit** → HARD STOP, do not push.
- **Tier 3 change without confirmation** → refuse to commit.
- **CI failure** → report, suggest remediation, do not retry automatically.
- **MCP disconnect mid-run** → stop; checkpoint directory preserves partial state.

## Do not

- Run multiple stages in parallel. Sequential by design.
- Skip `reading-roblox-state` — downstream stages assume context is loaded.
- Invoke `roblox-commit-flow` without first running `roblox-security-check`.
- Dispatch the code reviewer while tests are still RED.
- Mark "done" without a PR URL + CI running.
```

- [ ] **4. Create `AGENTS.md` and `GEMINI.md`** — mirror SKILL.md body. Adjust any tool-naming assumptions (e.g., reference `AGENTS.md` variants of sub-skills, not `SKILL.md`).

- [ ] **5. Re-run harness**

```bash
lune run tests/run-all.luau
```

Expected: `roblox-feature-workflow / skill structure exists — PASS`.

## Verification

- Skill dir + 3 docs + start-run script exist.
- Harness passes.

## Commit

```bash
git add skills/roblox-feature-workflow/ tests/fixtures/roblox-feature-workflow-basic.json
git commit -m "feat(skill): add roblox-feature-workflow orchestrator"
```
