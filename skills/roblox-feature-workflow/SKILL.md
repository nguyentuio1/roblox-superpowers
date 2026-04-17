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
  [2a] Check for drift
       → lune run skills/reading-roblox-state/scripts/check-drift.luau ...
       → if drift.json reports drift > 0, STOP and ask human which side to keep
            ▼
  [3] Propose approach
       - If the feature description is unambiguous (e.g., "fix typo in Main.luau"), proceed directly.
       - If ambiguous or complex (e.g., "rework the inventory system"), invoke
         `superpowers:brainstorming` to explore requirements and produce a design.
         → Only proceed past step [3] once design is approved by user.
       - If superpowers missing, just ask 2-3 clarifying questions before continuing.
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

See `references/failure-playbook.md` for the full enumerated policy. Summary of non-negotiables:

- **Test fails 3x without progress** → stop, dump output, ask human.
- **gitleaks hit** → HARD STOP. Incident response only.
- **Tier 3 change without confirmation** → refuse to commit.
- **MCP disconnect** → checkpoint-preserving stop; reconnect and re-read context before resuming.
- **CI failure** → report, do not auto-merge.
- **Hook bypass request** → require explicit justification, record it.

## Do not

- Run multiple stages in parallel. Sequential by design.
- Skip `reading-roblox-state` — downstream stages assume context is loaded.
- Invoke `roblox-commit-flow` without first running `roblox-security-check`.
- Dispatch the code reviewer while tests are still RED.
- Mark "done" without a PR URL + CI running.
