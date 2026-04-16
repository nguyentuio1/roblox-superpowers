--!strict
--[[
    Entry point for Lune-driven test runs.
    Mirrors the layout Studio uses so tests are runnable in both environments.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

-- Lune does not ship Jest-Lua natively; we use a small Jest-style shim for Tier 1.
-- For Tier 2 (Studio), the orchestrator runs jest-lua via MCP (task 030).

local function collect(dir: string): { string }
    local out = {}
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
local pass, fail = 0, 0
local failures: { string } = {}

for _, spec in specs do
    local env = {
        describe = function(_, body: () -> ()) body() end,
        test = function(name: string, body: () -> ())
            local ok, err: any = pcall(body)
            if ok then pass += 1
            else fail += 1; table.insert(failures, `{spec}: {name} — {tostring(err)}`) end
        end,
        expect = function(actual: any)
            return {
                toBe = function(_self: any, expected: any)
                    if actual ~= expected then
                        error(`expected {tostring(expected)}, got {tostring(actual)}`, 2)
                    end
                end,
                toEqual = function(_self: any, expected: any)
                    -- shallow equality for tables
                    if type(actual) == "table" and type(expected) == "table" then
                        for k, v in expected do
                            if actual[k] ~= v then
                                error(`expected [{k}]={v}, got {actual[k]}`, 2)
                            end
                        end
                        for k in actual do
                            if expected[k] == nil then
                                error(`unexpected key {k}`, 2)
                            end
                        end
                    elseif actual ~= expected then
                        error(`expected {tostring(expected)}, got {tostring(actual)}`, 2)
                    end
                end,
            }
        end,
    }
    local loader = loadfile(spec, "t", env :: any)
    assert(loader, `failed to load {spec}`)
    loader()
end

print(`Tests: {pass} passed, {fail} failed`)
for _, f in failures do print(`  {f}`) end
process.exit(if fail == 0 then 0 else 1)
