--!strict
--[[
    Materialize a Roblox project template into a target directory.
    Usage:
      lune run scaffold.luau <game|library> <target-dir> <vars-json>

    vars-json is a JSON string of placeholder substitutions:
      {"PROJECT_NAME":"MyGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane",
       "GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com",
       "PROJECT_DESCRIPTION":"A thing"}
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local args = process.args
if #args < 3 then
    print("usage: lune run scaffold.luau <game|library> <target-dir> <vars-json>")
    process.exit(2)
end

local kind = args[1]
local target = args[2]
local vars = serde.decode("json", args[3]) :: { [string]: string }

if kind ~= "game" and kind ~= "library" then
    print(`unknown kind: {kind}`)
    process.exit(2)
end

local pluginRoot = process.env.ROBLOX_SUPERPOWERS_ROOT or process.cwd
local src = pluginRoot .. "/templates/" .. kind
if not fs.isDir(src) then
    print(`template not found: {src}`)
    process.exit(1)
end

if fs.isDir(target) and #fs.readDir(target) > 0 then
    print(`target exists and is non-empty: {target} — refusing to overwrite. Use adopting-roblox-superpowers instead.`)
    process.exit(1)
end
fs.writeDir(target)

local function substitute(s: string): string
    for k, v in vars do
        s = s:gsub("{{" .. k .. "}}", (v:gsub("%%", "%%%%")))
    end
    return s
end

local function isBinary(path: string): boolean
    return path:match("%.rbxl$") or path:match("%.rbxlx$")
        or path:match("%.png$") or path:match("%.jpg$")
        or path:match("%.ogg$") or path:match("%.mp3$")
        or path:match("%.wav$") or path:match("%.fbx$") ~= nil
end

local function copyTree(from: string, to: string)
    for _, e in fs.readDir(from) do
        local f = from .. "/" .. e
        local t = to .. "/" .. e
        if fs.isDir(f) then
            fs.writeDir(t)
            copyTree(f, t)
        else
            if isBinary(f) then
                fs.copy(f, t)
            else
                local content = fs.readFile(f)
                fs.writeFile(t, substitute(content))
            end
        end
    end
end

copyTree(src, target)

-- Handle LICENSE.template → LICENSE
local licenseTemplate = target .. "/LICENSE.template"
if fs.isFile(licenseTemplate) then
    local choice = vars.LICENSE or "MIT"
    local licenseText
    if choice == "MIT" then
        licenseText = string.format([[
MIT License

Copyright (c) %s %s

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]], os.date("%Y"), vars.AUTHOR or "the authors")
    else
        licenseText = `Replace this file with the text of the ${choice} license.`
    end
    fs.writeFile(target .. "/LICENSE", licenseText)
    fs.removeFile(licenseTemplate)
end

-- Stamp rule-pack version
fs.writeDir(target .. "/.roblox-superpowers")
fs.writeFile(target .. "/.roblox-superpowers/rule-pack-version", "1.0.0\n")

-- Install git hooks if .git exists
if fs.isDir(target .. "/.git") then
    local r = process.spawn("lune", { "run", pluginRoot .. "/hooks/install-hooks.luau", target })
    if not r.ok then
        print("WARN: git hooks install failed; run hooks/install-hooks.luau manually later")
    end
end

print(`Scaffolded {kind} → {target}`)
