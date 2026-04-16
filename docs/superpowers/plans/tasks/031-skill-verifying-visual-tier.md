# Task 031: Skill `verifying-visual-tier`

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 029
**Blocks:** 037, 042

## Goal

The "AI stops, human plays" gate. For Tier 3 (visual / 3D / physics / UI layout) changes, this skill halts the agent, emits a specific playtest checklist, and accepts ONLY a timestamped human confirmation to proceed. The confirmation is recorded as a compliance artifact.

## Files

- Create: `skills/verifying-visual-tier/SKILL.md`
- Create: `skills/verifying-visual-tier/AGENTS.md`
- Create: `skills/verifying-visual-tier/GEMINI.md`
- Create: `skills/verifying-visual-tier/scripts/record-confirmation.luau`
- Create: `tests/fixtures/verifying-visual-tier-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/verifying-visual-tier-basic.json`:

```json
{
  "skill": "verifying-visual-tier",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "verifying-visual-tier" }
}
```

- [ ] **2. Verify RED**

```bash
lune run tests/run-all.luau
```

- [ ] **3. Create `skills/verifying-visual-tier/scripts/record-confirmation.luau`**

```lua
--!strict
--[[
    Record a human playtest confirmation to the checkpoint log.
    Usage:
      lune run record-confirmation.luau "<note>" "<by>"
    Writes:
      .roblox-superpowers/checkpoints/latest/visual-tier.json
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local args = process.args
if #args < 2 then
    print("usage: lune run record-confirmation.luau '<verification note>' '<user identifier>'")
    process.exit(2)
end
local note, by = args[1], args[2]
if #note < 20 then
    print("verification note must be at least 20 characters — describe specifically what was tested and what you observed")
    process.exit(2)
end

local dir = ".roblox-superpowers/checkpoints/latest"
fs.writeDir(dir)

local now = os.date("!%Y-%m-%dT%H:%M:%SZ")
local existing = if fs.isFile(dir .. "/visual-tier.json")
    then serde.decode("json", fs.readFile(dir .. "/visual-tier.json"))
    else { required = true, confirmations = {} }

if not existing.confirmations then existing.confirmations = {} end
table.insert(existing.confirmations, {
    timestamp = now,
    by = by,
    note = note,
})
existing.required = true
existing.confirmation = existing.confirmations[#existing.confirmations]  -- latest

fs.writeFile(dir .. "/visual-tier.json", serde.encode("json", existing, true))
print(`Visual-tier confirmation recorded at {now} by {by}`)
print(`Note: {note}`)
```

- [ ] **4. Create `skills/verifying-visual-tier/SKILL.md`**

```markdown
---
name: verifying-visual-tier
description: Human-gate skill for Tier 3 (visual / 3D / physics / UI layout) changes. STOPS the agent, emits a specific playtest checklist, records a timestamped human confirmation. Required before commit for any visual change.
---

# verifying-visual-tier

## When to invoke

- Change touches: animations, VFX, particles, physics behavior, UI layout (absolute positions, AspectRatio, screen-size-dependent rendering), camera, lighting, sounds, material properties, tweens, post-processing.
- `roblox-feature-workflow` tier classifier returned Tier 3.
- Unsure? Assume Tier 3. Cheaper to gate unnecessarily than to ship broken visuals.

## The iron rule

> **You (the agent) cannot see the 3D world. You cannot playtest. You cannot certify visual work.**
>
> **Only a human can confirm Tier 3 changes look and behave correctly.**

No `--!strict` workaround. No "I'll test in CI later." No "it compiles so it must work." Stop and ask.

## Steps

### 1. Identify what to test

Produce a **specific** playtest checklist — not "test the feature". Each item must be:
- A concrete action the human performs.
- A specific observation they report.

Example for a double-jump feature:

```
Please playtest in Studio and confirm each item:

  [ ] Press Space once → character jumps ~7 studs high (first jump)
  [ ] In mid-air, press Space again → character jumps another ~5 studs
  [ ] Third Space press while still airborne → no additional jump
  [ ] Landing on the ground → double-jump available again next time
  [ ] No visual glitches during the second jump (no teleporting, stretched model, etc.)
  [ ] Animation transitions smoothly from ground → first jump → second jump → fall
```

### 2. Ask the human to playtest

Show the checklist. Tell them:
> Press Play in Studio, work through the checklist. Then tell me what passed, what didn't, and anything else you noticed.

### 3. Interpret the response

- **All pass + no issues** → record confirmation, proceed.
- **Partial pass** → STOP. Diagnose with the user. Fix code. Re-run TDD (Tier 1/2 where possible). Ask the human to playtest again.
- **Catastrophic fail** → STOP. Discuss whether the architecture is wrong.
- **Evasive answer** ("looks fine") without item-by-item confirmation → ask again specifically.

### 4. Record the confirmation

```bash
lune run skills/verifying-visual-tier/scripts/record-confirmation.luau \
    "<specific note quoting what the user tested and observed>" \
    "<user's github handle or name>"
```

Note MUST be ≥ 20 chars and describe what was tested specifically. The script rejects "looks fine" type notes.

### 5. Continue to `roblox-security-check` → `roblox-commit-flow`

The PR body (built in task 045) will include the confirmation as a compliance artifact.

## Do not

- **Do not skip this step for any Tier 3 change.**
- **Do not record a confirmation the human didn't explicitly give.**
- **Do not write a generic note like "tested, works" — be specific.**
- **Do not record a confirmation using your own agent identity as `by`.** The `by` field is the human.

## If the human tries to skip

If the human says "just commit it, I'll test later":
1. Warn: "Tier 3 changes without playtest confirmation create the exact regressions this skill prevents. Roblox teams repeatedly ship broken visuals this way."
2. Ask: "Are you explicitly overriding the Tier 3 gate for this commit?"
3. If yes, record the override in `visual-tier.json` with `overridden: true` and the human's explicit note. The PR body will flag it loudly for reviewers.
```

- [ ] **5. Create `AGENTS.md`, `GEMINI.md`** — mirror SKILL.md body.

- [ ] **6. Re-run harness**

```bash
lune run tests/run-all.luau
```

Expected: PASS.

- [ ] **7. Live test the confirmation recorder**

```bash
rm -rf .roblox-superpowers/checkpoints/latest
lune run skills/verifying-visual-tier/scripts/record-confirmation.luau \
    "Playtested double-jump: first jump 7 studs, second jump 5 studs, third press no-op — confirmed working." \
    "test-user"
cat .roblox-superpowers/checkpoints/latest/visual-tier.json
```

Expected: JSON with `required: true` and `confirmations[0]` containing note + timestamp + by.

```bash
lune run skills/verifying-visual-tier/scripts/record-confirmation.luau "too short" "test-user"
```

Expected: exit 2, "verification note must be at least 20 characters".

## Verification

- Skill + 3 docs + script exist.
- Script enforces the 20-char minimum.
- Harness passes.
- Confirmation written to checkpoint log correctly.

## Commit

```bash
git add skills/verifying-visual-tier/ tests/fixtures/verifying-visual-tier-basic.json
git commit -m "feat(skill): add verifying-visual-tier human-gate for Tier 3 changes"
```
