--!strict
local fs = require("@lune/fs")

local M = {}

function M.check(file: string): { string }
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        -- Heuristic: :GetAsync(...) or :SetAsync(..., key) where key is a concat expression
        if l:find(":GetAsync%(") or l:find(":SetAsync%(") or l:find(":UpdateAsync%(") then
            if l:find("%.%.") and not l:match("^%s*%-%-") then
                table.insert(violations, `{file}:{line}: DataStore key uses concatenation -- ensure inputs are sanitized`)
            end
        end
    end
    return violations
end

return M
