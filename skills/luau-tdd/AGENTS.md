---
name: luau-tdd
description: Agent-neutral — drive test-driven development in Luau using Jest-Lua in Lune (Tier 1) or Studio via MCP (Tier 2). Red-green-refactor with mandatory RED verification. Use whenever implementing a feature or bugfix.
---

# luau-tdd

## Superpowers integration

This skill invokes `superpowers:test-driven-development` for the TDD discipline layer (RED → GREEN → REFACTOR with mandatory RED verification). If superpowers is installed:

1. Read `superpowers:test-driven-development` SKILL.md and follow its discipline verbatim.
2. Use *this* skill's Luau/Jest/Lune-specific commands where it says "run tests".

If superpowers is NOT installed:
- Proceed with the same discipline using only this skill's content.
- Print once per run: "Install superpowers for the full TDD rigor (https://github.com/obra/superpowers)."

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

## Automated classification hint

```bash
lune run skills/luau-tdd/scripts/classify-tier.luau --from-staged
```

This analyses staged Luau files and writes a recommended tier to `.roblox-superpowers/checkpoints/latest/tier-classification.json`. **The recommendation is a hint, not a ruling.** Final tier is your call (and the human's if ambiguous).

## Tier 2 execution (Studio via MCP)

For tests that need Roblox services, run via MCP. Sequence in `references/tier-2-protocol.md`.

Trigger:

```bash
lune run skills/luau-tdd/scripts/run-tier-2.luau
```

The script prints the MCP-call sequence the agent must follow. Reading Studio output via `get_playtest_output` and writing results to `.roblox-superpowers/checkpoints/latest/tests.json`.

Tier 2 is slower (1-3 seconds per cycle) than Tier 1 (sub-second). **Prefer Tier 1**: architect your code so most logic is pure, testable in Lune, and only service glue needs Tier 2.

## Do not

- Write production code without a failing test first.
- Delete a test because it's "hard to fix" — fix the code.
- `--no-verify` the pre-commit hook to sneak in untested code.
- Mock Roblox services when the logic can be extracted pure and tested in Lune.
