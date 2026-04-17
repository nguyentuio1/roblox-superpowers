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
