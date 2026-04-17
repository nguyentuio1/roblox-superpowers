--!strict
--[[
    Start a new orchestrated run. Allocates a fresh run-id so every stage
    writes into the same timestamped checkpoint folder.

    Emits an env-var assignment for the calling shell to `eval`:
      eval "$(lune run start-run.luau)"
    Then subsequent scripts see ROBLOX_SUPERPOWERS_RUN_ID.
]]

local process = require("@lune/process")

math.randomseed(os.time())
local id = tostring(os.time()) .. "-" .. string.format("%04x", math.random(0, 0xFFFF))

print(`export ROBLOX_SUPERPOWERS_RUN_ID={id}`)
print(`# Run id: {id}`)
