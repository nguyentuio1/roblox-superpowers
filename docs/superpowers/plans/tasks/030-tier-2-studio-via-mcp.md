# Task 030: Tier 2 integration — Jest-Lua in Studio via MCP

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 029
**Blocks:** 036, 037, 042

## Goal

Enable TDD for code that touches Roblox services. Instead of Lune, tests run in Studio via the MCP `start_playtest` / `get_playtest_output` loop. Same Jest-Lua API, different runner.

## Files

- Create: `skills/luau-tdd/scripts/run-tier-2.luau`
- Create: `skills/luau-tdd/references/tier-2-protocol.md`

## Steps

- [ ] **1. Create `skills/luau-tdd/references/tier-2-protocol.md`**

```markdown
# Tier 2 testing protocol (Studio via MCP)

## When

Tests that need Roblox services: DataStore, Players, RemoteEvents/RemoteFunctions, Workspace queries, HttpService, etc. These cannot run in Lune.

## Prerequisites

- Rojo `serve` is running and syncing `src/` into Studio.
- Jest-Lua is installed via Wally (`jsdotlua/jest`).
- robloxstudio-mcp plugin is connected.
- A test runner script exists at `ReplicatedStorage.TestRunner` that invokes Jest. Scaffolding supplies a stub; the user can customize it.

## Sequence

1. **Ensure Rojo has synced** — agent calls `get_script_source` on a known `tests/` spec via MCP; if content doesn't match the local `.luau` file, wait and retry (up to 5s).

2. **Call `start_playtest`** — this enters Play Solo or Run mode (Studio-configured).

3. **Poll `get_playtest_output`** for the TestRunner log markers:
   - Start marker: `[tier-2] tests starting`
   - End marker: `[tier-2] tests complete: <passed>/<total>`

4. **Call `stop_playtest`** once the end marker is seen (or a 30s timeout fires).

5. **Parse** the log to build the `checkpoints/latest/tests.json` entry:
   ```json
   {
     "lune": { "passed": 0, "total": 0 },
     "studio": { "passed": 7, "total": 7, "duration_ms": 1200 }
   }
   ```

## TestRunner stub (added in project scaffold)

```lua
--!strict
-- ReplicatedStorage.TestRunner: runs Jest-Lua in Studio, prints markers the MCP watches for
local Jest = require(game:GetService("ReplicatedStorage").Packages.Jest)

print("[tier-2] tests starting")
local result = Jest.runCLI(script.Parent, {}, { script.Parent.tests })
print(`[tier-2] tests complete: {result.passed}/{result.total}`)
```

(The scaffolding skill — task 024 — may want to ship this as a separate later task; for v0.1 Tier 2 it can be added manually when first needed.)

## Failure modes

| Symptom | Action |
|---|---|
| No `[tier-2] tests starting` marker in 10s | Fail the Tier 2 run; tell user Studio isn't picking up tests. Check Rojo sync. |
| Timeout on end marker | Fail; dump latest output for debugging. |
| Missing `get_playtest_output` tool on MCP | Inspector edition needed. Tell user. |
```

- [ ] **2. Create `skills/luau-tdd/scripts/run-tier-2.luau`** — Lune-side orchestrator

```lua
--!strict
--[[
    Tier 2 test driver. Instructs the agent to call MCP tools.
    This Lune script is a *template* for agent action — it doesn't call
    MCP directly (Lune has no MCP client). Instead it prints structured
    instructions the agent follows.
]]

print([[
Tier 2 test run protocol (agent follows each step):

  1. mcp.get_script_source(path="tests/run-all.luau")
     → if stale (doesn't match local file), wait 1s and retry up to 5 times

  2. mcp.start_playtest()

  3. Poll mcp.get_playtest_output() every 500ms until output contains:
       - "[tier-2] tests complete: <pass>/<total>"
     Timeout: 30s.

  4. mcp.stop_playtest()

  5. Parse the pass/total and write:
       .roblox-superpowers/checkpoints/latest/tests.json
     {
       "studio": { "passed": <pass>, "total": <total>, "duration_ms": <ms> }
     }
     (Preserve any existing "lune" key if file exists.)

Return exit 0 if passed == total, 1 otherwise.
]])
```

- [ ] **3. Update `skills/luau-tdd/SKILL.md`** to reference Tier 2

Add a new section after "Tier classification reminder":

```markdown
## Tier 2 execution (Studio via MCP)

For tests that need Roblox services, run via MCP. Sequence in `references/tier-2-protocol.md`.

Trigger:

```bash
lune run skills/luau-tdd/scripts/run-tier-2.luau
```

The script prints the MCP-call sequence the agent must follow. Reading Studio output via `get_playtest_output` and writing results to `.roblox-superpowers/checkpoints/latest/tests.json`.

Tier 2 is slower (1-3 seconds per cycle) than Tier 1 (sub-second). **Prefer Tier 1**: architect your code so most logic is pure, testable in Lune, and only service glue needs Tier 2.
```

- [ ] **4. Mirror the addition into AGENTS.md and GEMINI.md**

- [ ] **5. Verify**

```bash
lune run skills/luau-tdd/scripts/run-tier-2.luau
```

Expected: the protocol instructions print; exit 0.

```bash
lune run tests/run-all.luau
```

Expected: all scenarios PASS.

## Verification

- Tier 2 protocol file exists.
- Lune-side driver runs and prints the protocol.
- luau-tdd SKILL.md updated with Tier 2 section (and AGENTS/GEMINI synced).

## Commit

```bash
git add skills/luau-tdd/scripts/run-tier-2.luau skills/luau-tdd/references/ skills/luau-tdd/SKILL.md skills/luau-tdd/AGENTS.md skills/luau-tdd/GEMINI.md
git commit -m "feat(tdd): add Tier 2 protocol (Jest-Lua in Studio via MCP)"
```
