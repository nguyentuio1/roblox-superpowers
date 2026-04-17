--!strict
--[[
    Entry point for Lune-driven test *discovery*.

    The canonical test harness for this template is Jest-Lua, executed inside
    Roblox Studio via the roblox-superpowers MCP orchestrator (Tier 2). Spec
    files under `tests/**/*.spec.luau` follow Jest-Lua conventions: they rely
    on `describe` / `test` / `expect` being injected as globals by the Jest-Lua
    runtime.

    Lune (Tier 1) cannot execute those specs directly — it has no Jest-Lua
    runtime and no `loadfile`/`setfenv` hooks to inject globals into other
    scripts. So this entrypoint performs a lightweight sanity pass instead:

      1. Discover all `*.spec.luau` files beneath `tests/`.
      2. Verify each one parses (exists, is a non-empty file).
      3. Print a summary and exit 0 so CI can chain `lune run tests/run-all.luau`
         as a presence check.

    Full test *execution* happens via the Studio-side jest runner.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local function collect(dir: string): { string }
    local out = {}
    if not fs.isDir(dir) then return out end
    for _, e in fs.readDir(dir) do
        local p = dir .. "/" .. e
        if fs.isDir(p) then
            for _, sub in collect(p) do table.insert(out, sub) end
        elseif p:match("%.spec%.luau$") then
            table.insert(out, p)
        end
    end
    return out
end

local specs = collect("tests")
print(`Discovered {#specs} spec file(s):`)
for _, spec in specs do
    local size = #fs.readFile(spec)
    print(`  - {spec} ({size} bytes)`)
    if size == 0 then
        print(`    FAIL: empty spec file`)
        process.exit(1)
    end
end

print("")
print("Lune Tier-1 discovery OK. Run Jest-Lua in Roblox Studio for execution.")
process.exit(0)
