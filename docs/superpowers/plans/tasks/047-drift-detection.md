# Task 047: Drift detection (MCP ↔ git)

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 042
**Blocks:** 049

## Goal

Detect when Studio's current script content (via MCP) diverges from the local `.luau` files tracked in git. Drift indicates someone edited a script in Studio directly (violating "Rojo owns scripts"), or that Rojo isn't syncing.

## Files

- Create: `skills/reading-roblox-state/scripts/check-drift.luau`
- Modify: `skills/reading-roblox-state/SKILL.md` + `AGENTS.md` + `GEMINI.md` (reference it)

## Steps

- [ ] **1. `skills/reading-roblox-state/scripts/check-drift.luau`**

```lua
--!strict
--[[
    Compare Studio script content (via MCP get_script_source) to local .luau files.
    Reports any script where the Studio content differs from disk.

    This script does not call MCP itself (Lune has no MCP client); it prints
    structured instructions the agent follows. The agent calls MCP, compares
    hashes, and returns the drift report.

    Input: JSON list of script paths to check (relative to project root).
    Output: markdown report.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local args = process.args
if #args < 1 then
    print("usage: lune run check-drift.luau <json-array-of-paths>")
    print("example: lune run check-drift.luau '[\"src/server/init.server.luau\",\"src/shared/init.luau\"]'")
    process.exit(2)
end

print([[
Drift-check protocol (agent executes):

For each path in the input JSON array:
  1. localContent = Read(path)
  2. studioContent = mcp.get_script_source(rojo_path=<translate path per default.project.json>)
  3. If studioContent is nil (no corresponding Studio script) → mark "not-synced".
  4. Else if localContent == studioContent → mark "in-sync".
  5. Else → mark "DRIFT", include unified diff (first 30 lines).

Write report to:
  .roblox-superpowers/checkpoints/<run-id>/drift.json
    {
      "checked": <n>,
      "in_sync": <n>,
      "not_synced": <n>,
      "drift": <n>,
      "details": [ { path, status, diff? } ]
    }

If `drift > 0`, the orchestrator must STOP and ask the human how to resolve:
  - Accept Studio's version (rare — violates Rojo-owns-scripts).
  - Accept git's version (usual — force Rojo to re-sync).
  - Manual merge.
]])

-- Print the input paths so the agent knows what to check:
print("Input paths:")
print(args[1])
```

- [ ] **2. Update `skills/reading-roblox-state/SKILL.md`**

Add a new section near the end:

```markdown
## Drift detection

Before starting a new feature run, verify there's no divergence between Studio and git:

```bash
# Agent discovers paths to check (e.g., via get_file_tree), then:
lune run skills/reading-roblox-state/scripts/check-drift.luau '["src/server/init.server.luau","src/shared/init.luau"]'
```

The script prints the protocol the agent follows with MCP. If drift is detected (Studio content != git content for a tracked script), the orchestrator stops and asks the human which source of truth to keep.

Drift is always an anomaly. The cause is usually one of:
1. Someone edited a script in Studio directly (violates "Rojo owns scripts").
2. Rojo's watch process crashed.
3. A Standard-edition MCP session wrote to a script (forbidden — see SECURITY.md).
```

Mirror into AGENTS.md and GEMINI.md.

- [ ] **3. Update `skills/roblox-feature-workflow/SKILL.md`** step [2]

Add after `reading-roblox-state`:

```markdown
  [2a] Check for drift
       → lune run skills/reading-roblox-state/scripts/check-drift.luau ...
       → if drift.json reports drift > 0, STOP and ask human which side to keep
```

Mirror into AGENTS.md and GEMINI.md.

## Verification

- Drift script exists and prints the protocol.
- Skill docs updated in both reading-roblox-state and roblox-feature-workflow (all three face files each).

## Commit

```bash
git add skills/reading-roblox-state/scripts/check-drift.luau skills/reading-roblox-state/*.md skills/roblox-feature-workflow/*.md
git commit -m "feat(reading): add drift-detection (Studio MCP vs git) + orchestrator integration"
```
