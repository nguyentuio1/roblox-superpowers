# Task 029: Skill `luau-tdd`

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 024
**Blocks:** 030, 031, 034, 035, 036, 037, 038, 042

## Goal

The Luau TDD skill. Wraps `superpowers:test-driven-development` with Jest-Lua + Lune specifics. Drives the RED → GREEN → REFACTOR cycle. Handles Tier 1 (pure logic in Lune); Tier 2 integration is task 030.

## Files

- Create: `skills/luau-tdd/SKILL.md`
- Create: `skills/luau-tdd/AGENTS.md`
- Create: `skills/luau-tdd/GEMINI.md`
- Create: `skills/luau-tdd/scripts/watch.luau`
- Create: `tests/fixtures/luau-tdd-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/luau-tdd-basic.json`:

```json
{
  "skill": "luau-tdd",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "luau-tdd" }
}
```

- [ ] **2. Verify RED**

```bash
lune run tests/run-all.luau
```

- [ ] **3. Create `skills/luau-tdd/scripts/watch.luau`** — fast test-watcher for Tier 1

```lua
--!strict
--[[
    Simple file-watcher: re-runs `tests/run-all.luau` whenever a .luau file
    under src/ or tests/ changes. For Tier 1 (pure logic) iteration.
    Uses stat-mtime polling; good enough for our feedback-loop needs.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local task = require("@lune/task")

local function collect(dir: string): { [string]: number }
    local out = {}
    local function walk(d: string)
        if not fs.isDir(d) then return end
        for _, e in fs.readDir(d) do
            local p = d .. "/" .. e
            if fs.isDir(p) then walk(p)
            elseif p:match("%.luau?$") then
                out[p] = fs.metadata(p).modifiedAt.unixTimestamp
            end
        end
    end
    walk(dir)
    return out
end

local function snapshot(): { [string]: number }
    local a = collect("src")
    local b = collect("tests")
    for k, v in b do a[k] = v end
    return a
end

local function changed(prev: { [string]: number }, curr: { [string]: number }): boolean
    for k, v in curr do
        if prev[k] ~= v then return true end
    end
    for k in prev do
        if curr[k] == nil then return true end
    end
    return false
end

local function runTests()
    print("\n=== running tests ===")
    local r = process.spawn("lune", { "run", "tests/run-all.luau" }, { stdio = "default" })
    print(if r.ok then "[GREEN]" else "[RED]")
end

local prev = snapshot()
runTests()
while true do
    task.wait(0.5)
    local curr = snapshot()
    if changed(prev, curr) then
        prev = curr
        runTests()
    end
end
```

- [ ] **4. Create `skills/luau-tdd/SKILL.md`**

```markdown
---
name: luau-tdd
description: Drive test-driven development in Luau using Jest-Lua in Lune (Tier 1) or Studio via MCP (Tier 2). Red-green-refactor with mandatory RED verification. Use whenever implementing a feature or bugfix.
---

# luau-tdd

## When to invoke

- Any new feature, bugfix, refactor in a Roblox project.
- Before writing production code. **No exceptions.**
- Invoked by `roblox-feature-workflow` after tier classification.

## Prerequisites

1. Project scaffolded or adopted (so `tests/run-all.luau` exists).
2. `rokit install && wally install` has run at least once in this project.
3. Target tier identified (Tier 1 pure / Tier 2 service-dependent).

If the target is Tier 3 (visual), **do not use this skill** — use `verifying-visual-tier` instead. You cannot meaningfully TDD visual outcomes.

## The cycle (from superpowers:test-driven-development)

> **Iron law:** NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST. If you wrote code first, delete it. Start over.

### RED — write the failing test

Put it in `tests/<area>/<ModuleName>.spec.luau`. One behavior per test. Real code, minimal mocks.

```lua
--!strict
local M = require("../../src/shared/M")

describe("M.add", function()
    test("adds two positive numbers", function()
        expect(M.add(2, 3)):toBe(5)
    end)
end)
```

### Verify RED — watch it fail

```bash
lune run tests/run-all.luau
```

Must fail. Failure must be because the code is missing (not a typo). If it passes, you're testing existing behavior — rewrite the test.

### GREEN — minimal implementation

In `src/shared/M.luau`:

```lua
--!strict
local M = {}
function M.add(a: number, b: number): number
    return a + b
end
return M
```

### Verify GREEN

```bash
lune run tests/run-all.luau
```

Must pass. All other tests must still pass. No warnings in output.

### REFACTOR (optional)

Remove duplication. Improve names. Extract helpers. Tests stay green.

### Next test

Repeat. Small, incremental.

## Fast loop with watcher

For tight iteration on Tier 1 work:

```bash
lune run skills/luau-tdd/scripts/watch.luau
```

Re-runs tests every time you save a `.luau` file.

## When a test is hard to write

That's the design talking. If you can't cleanly test without huge setup or 10 mocks, the unit boundaries are wrong. Restructure:
- Extract pure logic from Roblox-service-dependent code.
- Use dependency injection.
- Split large modules.

## Tier classification reminder

| Symptom | Tier |
|---|---|
| Uses only pure Luau (math, tables, strings, state machines) | **Tier 1** — Lune |
| Touches `game`, `workspace`, DataStore, RemoteEvents, Players | **Tier 2** — Studio via MCP (task 030) |
| Animations, VFX, physics, UI layout pixel positions, camera | **Tier 3** — `verifying-visual-tier` |

Tier 2 tests use the exact same Jest-Lua API; only the runner differs. Keep logic pure when possible so it stays in Tier 1.

## Do not

- Write production code without a failing test first.
- Delete a test because it's "hard to fix" — fix the code.
- `--no-verify` the pre-commit hook to sneak in untested code.
- Mock Roblox services when the logic can be extracted pure and tested in Lune.
```

- [ ] **5. Create `AGENTS.md`, `GEMINI.md`** — mirror SKILL.md content.

- [ ] **6. Re-run harness**

```bash
lune run tests/run-all.luau
```

Expected: `luau-tdd / skill structure exists — PASS`.

## Verification

- Skill dir + 3 docs + watcher script exist.
- Harness passes.

## Commit

```bash
git add skills/luau-tdd/ tests/fixtures/luau-tdd-basic.json
git commit -m "feat(skill): add luau-tdd (Jest-Lua + Lune, tier 1 focus)"
```
