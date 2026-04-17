--!strict
local fs = require("@lune/fs")

local M = {}

local function isServerScript(path: string): boolean
    return path:find("src/server/") ~= nil
        or path:match("%.server%.luau?$") ~= nil
end

function M.check(file: string): { string }
    if not isServerScript(file) then return {} end
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        if l:find("LocalPlayer") and not l:match("^%s*%-%-") then
            table.insert(violations, `{file}:{line}: LocalPlayer referenced in a server script`)
        end
    end
    return violations
end

return M
