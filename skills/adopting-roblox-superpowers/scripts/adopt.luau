--!strict
--[[
    Non-destructive retrofit of roblox-superpowers into an existing Roblox project.
    Detects existing setup, lists what's missing, prints a diff, and applies
    only the missing pieces. Idempotent — running twice is a no-op.

    Usage:
      lune run adopt.luau <target-dir> <vars-json> [--apply]

    Without --apply: dry-run. Prints what would change.
    With    --apply: writes the changes.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local args = process.args
if #args < 2 then
    print("usage: lune run adopt.luau <target-dir> <vars-json> [--apply]")
    process.exit(2)
end

local target = args[1]
local vars = serde.decode("json", args[2]) :: { [string]: string }
local apply = table.find(args, "--apply") ~= nil

if not fs.isDir(target) then
    print(`target does not exist: {target}`)
    process.exit(1)
end

-- Classify the existing project
local function detectKind(): string
    if fs.isFile(target .. "/default.project.json") then
        local raw = fs.readFile(target .. "/default.project.json")
        local ok, data = pcall(serde.decode, "json", raw)
        if ok and data.tree and data.tree.ReplicatedStorage
            and data.tree.ReplicatedStorage[data.name or vars.PROJECT_NAME]
            and not data.tree.ServerScriptService then
            return "library"
        end
    end
    return "game"  -- default assumption
end

local kind = vars.KIND or detectKind()
local pluginRoot = process.env.ROBLOX_SUPERPOWERS_ROOT or process.cwd
local src = pluginRoot .. "/templates/" .. kind

local function substitute(s: string): string
    for k, v in vars do
        s = s:gsub("{{" .. k .. "}}", (v:gsub("%%", "%%%%")))
    end
    return s
end

local function scan(from: string, to: string, actions: { { op: string, path: string, reason: string } })
    for _, e in fs.readDir(from) do
        local f = from .. "/" .. e
        local t = to .. "/" .. e
        if fs.isDir(f) then
            if not fs.isDir(t) then
                table.insert(actions, { op = "mkdir", path = t, reason = "missing directory" })
            end
            scan(f, t, actions)
        else
            if not fs.isFile(t) then
                table.insert(actions, { op = "create", path = t, reason = "missing" })
            else
                -- File exists. Don't overwrite. Just note it.
                table.insert(actions, { op = "skip", path = t, reason = "already exists" })
            end
        end
    end
end

local actions = {}
scan(src, target, actions)

-- Summary
local created, skipped, mkdirs = 0, 0, 0
for _, a in actions do
    if a.op == "create" then created += 1
    elseif a.op == "skip" then skipped += 1
    elseif a.op == "mkdir" then mkdirs += 1 end
end

print(`Adoption plan for {target} (detected as {kind}):`)
print(`  {mkdirs} directories to create`)
print(`  {created} files to create`)
print(`  {skipped} files already exist (will be left untouched)`)
print("")

if not apply then
    print("Files to create:")
    for _, a in actions do
        if a.op == "create" then print(`  + {a.path}`) end
    end
    print("")
    print("Dry-run only. Re-run with --apply to make changes.")
    process.exit(0)
end

-- Apply
for _, a in actions do
    if a.op == "mkdir" then
        fs.writeDir(a.path)
    elseif a.op == "create" then
        local srcPath = src .. a.path:sub(#target + 1)
        local content = fs.readFile(srcPath)
        fs.writeFile(a.path, substitute(content))
    end
end

-- Stamp rule-pack version (create, don't overwrite)
if not fs.isFile(target .. "/.roblox-superpowers/rule-pack-version") then
    fs.writeDir(target .. "/.roblox-superpowers")
    fs.writeFile(target .. "/.roblox-superpowers/rule-pack-version", "1.0.0\n")
end

-- Install git hooks if .git exists
if fs.isDir(target .. "/.git") then
    local r = process.spawn("lune", { "run", pluginRoot .. "/hooks/install-hooks.luau", target })
    if not r.ok then
        print("WARN: git hooks install failed; run hooks/install-hooks.luau manually later")
    end
end

print(`Applied {created + mkdirs} changes. {skipped} existing files left untouched.`)
