--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local scenario = require("./lib/skill-scenario")
local reporter = require("./lib/reporter")

print("roblox-superpowers self-tests")
print("=============================")

local function collect(dir: string): { string }
    local out = {}
    if not fs.isDir(dir) then return out end
    for _, entry in fs.readDir(dir) do
        local full = dir .. "/" .. entry
        if fs.isDir(full) then
            for _, sub in collect(full) do
                table.insert(out, sub)
            end
        elseif full:match("%.json$") then
            table.insert(out, full)
        end
    end
    return out
end

local files = collect("tests/fixtures")
for _, f in files do
    local sc = scenario.load(f)
    local ok, reason = scenario.run(sc)
    reporter.record(`{sc.skill} / {sc.scenario}`, ok, reason)
end

process.exit(reporter.summary())
