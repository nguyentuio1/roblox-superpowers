--!strict
local fs = require("@lune/fs")

local M = {}

function M.check(file: string): { string }
    local violations = {}
    local src = fs.readFile(file)
    -- find OnServerEvent:Connect patterns
    for handler in src:gmatch("OnServerEvent:Connect%(function%((.-)%)(.-)end%)") do
        local args = handler:match("^([^%)]+)")
        if args then
            local params = {}
            for p in args:gmatch("[^,]+") do
                table.insert(params, p:match("^%s*(.-)%s*$"))
            end
            -- Expect params[1] is player; further params should be type-guarded in the body.
            if #params > 1 then
                local body = handler:sub(#args + 1)
                local hasTypeCheck = body:find("type%(") or body:find("typeof%(") or body:find("::")
                if not hasTypeCheck then
                    table.insert(violations, `{file}: OnServerEvent handler has extra args without visible type/value guard`)
                end
            end
        end
    end
    return violations
end

return M
