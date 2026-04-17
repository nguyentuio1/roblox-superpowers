--!strict
local M = {}

M.rules = {
    require("./dynamic-require"),
    require("./server-localplayer"),
    require("./unguarded-remote"),
    require("./datastore-key"),
    require("./client-http"),
}

function M.checkAll(files: { string }): { string }
    local all = {}
    for _, rule in M.rules do
        for _, file in files do
            for _, v in rule.check(file) do
                table.insert(all, v)
            end
        end
    end
    return all
end

return M
