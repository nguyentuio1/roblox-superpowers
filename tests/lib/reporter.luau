--!strict
local M = {}

M.pass = 0
M.fail = 0
M.failures = {} :: { { name: string, reason: string } }

function M.record(name: string, ok: boolean, reason: string)
    if ok then
        M.pass += 1
        print(`  PASS  {name}`)
    else
        M.fail += 1
        table.insert(M.failures, { name = name, reason = reason })
        print(`  FAIL  {name} — {reason}`)
    end
end

function M.summary(): number
    print(`\nResults: {M.pass} passed, {M.fail} failed.`)
    if M.fail > 0 then
        for _, f in M.failures do
            print(`  - {f.name}: {f.reason}`)
        end
        return 1
    end
    return 0
end

return M
