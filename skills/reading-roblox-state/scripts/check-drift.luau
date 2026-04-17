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
