--!strict
--[[
    Check if the superpowers plugin is installed and reachable. Prints
    "installed" / "missing" to stdout; exits 0 either way.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

-- Heuristic: Claude Code caches installed plugins under
-- ~/.claude/plugins/cache/claude-plugins-official/superpowers/<version>/
local home = process.env.HOME or process.env.USERPROFILE or ""
local cache = home .. "/.claude/plugins/cache/claude-plugins-official/superpowers"
if fs.isDir(cache) then
    for _, entry in fs.readDir(cache) do
        if fs.isDir(cache .. "/" .. entry) and fs.isFile(cache .. "/" .. entry .. "/package.json") then
            print("installed")
            print(entry)
            process.exit(0)
        end
    end
end

print("missing")
process.exit(0)
