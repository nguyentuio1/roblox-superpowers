--!strict
--[[
    Install pre-commit and pre-push hooks into a target project's .git/hooks/.
    Usage:
      lune run install-hooks.luau <project-dir>
    Cross-platform: copies appropriate script for current OS.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local target = process.args[1]
if not target then
    print("usage: lune run install-hooks.luau <project-dir>")
    process.exit(2)
end

local gitHooks = target .. "/.git/hooks"
if not fs.isDir(gitHooks) then
    print(`{gitHooks} does not exist — run git init first`)
    process.exit(1)
end

local pluginRoot = process.env.ROBLOX_SUPERPOWERS_ROOT or process.cwd
local isWindows = process.os == "windows"

for _, name in { "pre-commit", "pre-push" } do
    local srcName = if isWindows then name .. ".cmd" else name
    local dstName = name -- git always names it "pre-commit", "pre-push"
    local src = pluginRoot .. "/hooks/" .. srcName
    local dst = gitHooks .. "/" .. dstName
    if fs.isFile(src) then
        fs.copy(src, dst, true)
        if not isWindows then
            process.spawn("chmod", { "+x", dst })
        end
        print(`Installed {dstName}`)
    else
        print(`WARN: {src} not found — skipped`)
    end
end
