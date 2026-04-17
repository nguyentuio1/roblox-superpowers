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
