--!strict
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

local checkpointDir = ".roblox-superpowers/checkpoints/latest"

local function section(title: string, body: string): string
    return `<details><summary>{title}</summary>\n\n{body}\n\n</details>`
end

local parts = { "## Checkpoint log (auto-generated)" }

local securityPath = checkpointDir .. "/security.json"
if fs.isFile(securityPath) then
    local data = serde.decode("json", fs.readFile(securityPath))
    local lines = {}
    for _, c in data.checks do
        table.insert(lines, `- {c.tool}: {if c.passed then "PASS" else `FAIL ({c.violations} violations)`}`)
    end
    table.insert(parts, section("Security", table.concat(lines, "\n")))
end

local testsPath = checkpointDir .. "/tests.json"
if fs.isFile(testsPath) then
    local data = serde.decode("json", fs.readFile(testsPath))
    local lines = {
        `- Lune tests: {data.lune.passed}/{data.lune.total} passed`,
    }
    if data.studio then
        table.insert(lines, `- Studio-via-MCP tests: {data.studio.passed}/{data.studio.total} passed`)
    end
    table.insert(parts, section("Tests", table.concat(lines, "\n")))end

local visualPath = checkpointDir .. "/visual-tier.json"
if fs.isFile(visualPath) then
    local data = serde.decode("json", fs.readFile(visualPath))
    local lines = {
        `- Required: {tostring(data.required)}`,
    }
    if data.confirmation then
        table.insert(lines, `- Human verification: "{data.confirmation.note}" ({data.confirmation.timestamp}, {data.confirmation.by})`)
    end
    table.insert(parts, section("Visual tier", table.concat(lines, "\n")))
end

print(table.concat(parts, "\n\n"))
