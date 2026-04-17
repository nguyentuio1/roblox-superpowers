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
