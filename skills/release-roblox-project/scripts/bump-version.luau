--!strict
--[[
    Bump version in wally.toml + move [Unreleased] section in CHANGELOG.md under
    the new version heading with today's date.

    Usage:
      lune run bump-version.luau <patch|minor|major|vX.Y.Z>

    Prints the new version to stdout.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local arg = process.args[1]
if not arg then
    print("usage: lune run bump-version.luau <patch|minor|major|vX.Y.Z>")
    process.exit(2)
end

-- Read current version from wally.toml
local wally = fs.readFile("wally.toml")
local current = wally:match('version%s*=%s*"([^"]+)"')
if not current then
    print("could not find version in wally.toml")
    process.exit(1)
end

local function parse(v: string): (number, number, number)
    local M, m, p = v:match("^(%d+)%.(%d+)%.(%d+)$")
    return tonumber(M) or 0, tonumber(m) or 0, tonumber(p) or 0
end

local newVersion: string
if arg == "patch" then
    local M, m, p = parse(current)
    newVersion = `{M}.{m}.{p + 1}`
elseif arg == "minor" then
    local M, m = parse(current)
    newVersion = `{M}.{m + 1}.0`
elseif arg == "major" then
    local M = parse(current)
    newVersion = `{M + 1}.0.0`
elseif arg:match("^v?%d+%.%d+%.%d+$") then
    newVersion = arg:gsub("^v", "")
else
    print(`invalid bump: {arg}`)
    process.exit(2)
end

-- Update wally.toml
local newWally = wally:gsub(
    '(version%s*=%s*")[^"]+(")',
    "%1" .. newVersion .. "%2",
    1
)
fs.writeFile("wally.toml", newWally)

-- Update CHANGELOG.md
local today = os.date("%Y-%m-%d")
local changelog = fs.readFile("CHANGELOG.md")
local replaced = changelog:gsub(
    "## %[Unreleased%]",
    `## [Unreleased]\n\n## [{newVersion}] - {today}`,
    1
)
if replaced == changelog then
    print("WARN: [Unreleased] section not found in CHANGELOG.md — version bumped in wally.toml only")
else
    fs.writeFile("CHANGELOG.md", replaced)
end

print(newVersion)
