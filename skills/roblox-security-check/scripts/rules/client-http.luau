--!strict
local fs = require("@lune/fs")

local M = {}

local function isClientScript(path: string): boolean
    return path:find("src/client/") ~= nil
        or path:match("%.client%.luau?$") ~= nil
end

function M.check(file: string): { string }
    if not isClientScript(file) then return {} end
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        if (l:find("HttpService") and (l:find(":GetAsync") or l:find(":PostAsync"))) and not l:match("^%s*%-%-") then
            table.insert(violations, `{file}:{line}: HttpService called from client script`)
        end
    end
    return violations
end

return M
