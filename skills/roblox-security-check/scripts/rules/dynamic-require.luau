--!strict
local fs = require("@lune/fs")

local M = {}

function M.check(file: string): { string }
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        -- match `require(X)` where X is not a simple identifier or string literal
        for arg in l:gmatch("require%(([^)]+)%)") do
            local trimmed = arg:match("^%s*(.-)%s*$") or arg
            -- Flag numeric IDs (legacy Roblox dynamic require)
            local isNumericId = trimmed:match("^%d+$") ~= nil
            -- Safe: dotted identifier path (e.g. script.Parent.Module)
            local isIdentifier = trimmed:match("^[%a_][%w%._:]*$") ~= nil
            -- Safe: string literal
            local isStringLiteral = trimmed:match('^"[^"]+"$') ~= nil
                or trimmed:match("^'[^']+'$") ~= nil
            if isNumericId or (not isIdentifier and not isStringLiteral) then
                table.insert(violations, `{file}:{line}: require() with non-literal argument: {arg}`)
            end
        end
    end
    return violations
end

return M
