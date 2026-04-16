--!strict
-- Compose a Conventional Commits message from type, scope, subject, body, footer.
local process = require("@lune/process")

local types = { "feat", "fix", "chore", "docs", "test", "refactor", "perf", "ci", "build", "style", "revert" }

local args = process.args
if #args < 3 then
    print("usage: lune run compose-commit.luau <type> <scope> <subject> [body]")
    process.exit(2)
end

local t, scope, subject = args[1], args[2], args[3]
local body = args[4]

local validType = false
for _, v in types do if v == t then validType = true break end end
if not validType then
    print(`invalid type: {t}. Allowed: {table.concat(types, ", ")}`)
    process.exit(2)
end
if #subject > 72 then
    print(`subject line > 72 chars ({#subject}). Shorten it.`)
    process.exit(2)
end
if subject:match("%.$") then
    print("subject must not end with a period.")
    process.exit(2)
end

local msg = if scope == "" or scope == "-"
    then `{t}: {subject}`
    else `{t}({scope}): {subject}`

if body and #body > 0 then
    msg ..= "\n\n" .. body
end

print(msg)
