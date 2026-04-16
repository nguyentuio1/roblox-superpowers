# Task 046: Failure-mode handlers in the orchestrator

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 042
**Blocks:** 049

## Goal

Harden `roblox-feature-workflow` against the documented failure modes (3-strike test fail, gitleaks hit = hard stop, MCP disconnect, CI failure) so the orchestrator produces clear, actionable output and never silently proceeds.

## Files

- Create: `skills/roblox-feature-workflow/references/failure-playbook.md`
- Modify: `skills/roblox-feature-workflow/SKILL.md` + `AGENTS.md` + `GEMINI.md` (reference the playbook)

## Steps

- [ ] **1. Create `skills/roblox-feature-workflow/references/failure-playbook.md`**

```markdown
# Failure playbook

How the orchestrator reacts to each failure mode. These rules are **non-negotiable** — a skilled operator should not "just try one more time" past them without intervention.

## Test failures during TDD

- **RED verification fails** (test passes immediately) → DELETE the test; you're testing existing behavior. Rewrite.
- **GREEN verification fails 1st time** → read the error, adjust implementation, retry.
- **GREEN verification fails 2nd time** → take a step back; is the test right? Is the design right?
- **GREEN verification fails 3rd time** → STOP. Dump full test output. Ask the human. Do not loop indefinitely.

Track attempts per test in `.roblox-superpowers/checkpoints/<run-id>/tdd-attempts.log`.

## Security-check failures

### Selene non-fixable
- Surface the violations to the user with file:line.
- Do NOT attempt to silence rules via `--allow` or `[allow]` additions in `selene.toml`. That's a tech-lead review item.
- Fix the underlying code.

### gitleaks hit
- **HARD STOP**. Do not push. Do not `--no-verify`.
- Instruct the user to:
  1. Immediately rotate the exposed secret in the affected system.
  2. Evaluate whether to rewrite git history (`git filter-repo`) or leave the commit and rotate (depends on whether the commit is public yet).
  3. Re-run the pipeline after cleanup.
- Record the incident in `.roblox-superpowers/checkpoints/<run-id>/security-incident.json`.

### Strict-Luau missing
- Prepend `--!strict` to the listed files and retry.

### AST rule violation (server-localplayer, dynamic-require, etc.)
- These are security-critical. Never bypass. Ask the human if uncertain.

## Visual-tier gate

- **User skips the gate** ("just commit it") → warn loudly, record `overridden: true`, pass through to commit. The PR body flags the override.
- **User's confirmation note is too short** (< 20 chars) → the record script already rejects it; ask for a specific note.

## MCP disconnects mid-run

- Checkpoint directory preserves partial state.
- Tell the human to reconnect (Studio plugin sometimes drops after idle).
- Do not retry blindly — re-read `reading-roblox-state` context first, since Studio state may have changed.

## CI failure after push

- Do not auto-merge under any circumstance.
- Suggest re-running `/roblox-feature` with `--fix "<failure description>"` — a future skill (v1.1+) may automate this; for v1.0, the human drives the fix.
- Log the CI failure URL to `.roblox-superpowers/checkpoints/<run-id>/ci-fail.json`.

## Pre-commit / pre-push hook bypass requests

- If the human asks to `--no-verify`, require them to state the explicit reason in plain English. Record it in `.roblox-superpowers/checkpoints/<run-id>/hook-bypass.json` with timestamp.
- Only hook bypasses with a justifying note may proceed.

## Run-abort

If the human cancels mid-run:
- Leave checkpoint directory intact.
- Do not revert partial commits.
- Tell the human what's on disk and what the next pipeline stage would have been.
```

- [ ] **2. Update `skills/roblox-feature-workflow/SKILL.md`**

Replace the "Failure recovery" section with:

```markdown
## Failure recovery

See `references/failure-playbook.md` for the full enumerated policy. Summary of non-negotiables:

- **Test fails 3× without progress** → stop, dump output, ask human.
- **gitleaks hit** → HARD STOP. Incident response only.
- **Tier 3 change without confirmation** → refuse to commit.
- **MCP disconnect** → checkpoint-preserving stop; reconnect and re-read context before resuming.
- **CI failure** → report, do not auto-merge.
- **Hook bypass request** → require explicit justification, record it.
```

Mirror the update into `AGENTS.md` and `GEMINI.md`.

- [ ] **3. Verify**

```bash
ls skills/roblox-feature-workflow/references/failure-playbook.md
```

File exists. All three skill docs reference the playbook.

## Verification

- Playbook file exists and enumerates all 8 failure modes.
- Orchestrator docs reference it.

## Commit

```bash
git add skills/roblox-feature-workflow/references/failure-playbook.md skills/roblox-feature-workflow/SKILL.md skills/roblox-feature-workflow/AGENTS.md skills/roblox-feature-workflow/GEMINI.md
git commit -m "feat(workflow): add failure playbook with non-negotiable stop rules"
```
