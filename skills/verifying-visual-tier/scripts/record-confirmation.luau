--!strict
--[[
    Record a human playtest confirmation to the checkpoint log.
    Usage:
      lune run record-confirmation.luau "<note>" "<by>"
    Writes:
      .roblox-superpowers/checkpoints/<run-id>/visual-tier.json
]]

local process = require("@lune/process")
local checkpoint = require("../../../scripts/checkpoint")

local args = process.args
if #args < 2 then
    print("usage: lune run record-confirmation.luau '<verification note>' '<user identifier>'")
    process.exit(2)
end
local note, by = args[1], args[2]
if #note < 20 then
    print("verification note must be at least 20 characters — describe specifically what was tested and what you observed")
    process.exit(2)
end

local now = os.date("!%Y-%m-%dT%H:%M:%SZ")
local existing = checkpoint.read("visual-tier") or { required = true, confirmations = {} }

if not existing.confirmations then existing.confirmations = {} end
table.insert(existing.confirmations, {
    timestamp = now,
    by = by,
    note = note,
})
existing.required = true
existing.confirmation = existing.confirmations[#existing.confirmations]  -- latest

checkpoint.write("visual-tier", existing)
print(`Visual-tier confirmation recorded at {now} by {by}`)
print(`Note: {note}`)
