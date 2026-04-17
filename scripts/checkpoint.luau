--!strict
--[[
    Shared checkpoint-log writer. Every stage calls this to persist its
    result. Run-id is resolved from env var ROBLOX_SUPERPOWERS_RUN_ID, or
    defaults to "latest".

    Usage from other Luau scripts:
      local checkpoint = require("<plugin-root>/scripts/checkpoint")
      checkpoint.write("security", { allPassed = true, checks = {...} })

    Resulting path:
      .roblox-superpowers/checkpoints/<run-id>/security.json
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local M = {}

local function runId(): string
    return process.env.ROBLOX_SUPERPOWERS_RUN_ID or "latest"
end

function M.dir(): string
    return ".roblox-superpowers/checkpoints/" .. runId()
end

function M.write(stage: string, payload: any)
    local d = M.dir()
    fs.writeDir(d)
    fs.writeFile(d .. "/" .. stage .. ".json", serde.encode("json", payload, true))
end

function M.read(stage: string): any?
    local p = M.dir() .. "/" .. stage .. ".json"
    if not fs.isFile(p) then return nil end
    return serde.decode("json", fs.readFile(p))
end

function M.list(): { string }
    local d = M.dir()
    if not fs.isDir(d) then return {} end
    local out = {}
    for _, e in fs.readDir(d) do
        if e:match("%.json$") then
            table.insert(out, e:gsub("%.json$", ""))
        end
    end
    return out
end

function M.startRun(): string
    local id = tostring(os.time()) .. "-" .. string.format("%04x", math.random(0, 0xFFFF))
    -- Also keep a "latest" symlink-like copy: simply write to both paths
    fs.writeDir(".roblox-superpowers/checkpoints/" .. id)
    -- Caller exports ROBLOX_SUPERPOWERS_RUN_ID = <id> into child processes
    return id
end

return M
