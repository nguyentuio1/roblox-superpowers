--!strict
--[[
    Classify a change as Tier 1, 2, or 3 based on the APIs it touches.
    Usage:
      lune run classify-tier.luau <file1> [<file2> ...]
      lune run classify-tier.luau --from-staged    # uses `git diff --cached --name-only`
    Writes:
      .roblox-superpowers/checkpoints/latest/tier-classification.json
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local checkpoint = require("../../../scripts/checkpoint")

local TIER_3_PATTERNS = {
    "TweenService", "PhysicsService", "Animator", "AnimationController",
    "Humanoid:MoveTo", "Humanoid:ApplyImpulse", "Humanoid:TakeDamage",
    "BodyVelocity", "BodyForce", "AlignPosition", "AlignOrientation",
    "ParticleEmitter", "Trail", "Beam", "PointLight", "SpotLight",
    "Camera%.CFrame", "CurrentCamera",
    "ScreenGui", "Frame%.Position", "Frame%.Size", "UIListLayout",
    "UIPadding", "UIScale", "UIAspectRatioConstraint",
    "SoundService:PlayLocalSound", ":Play%(%)", "TextLabel%.Text",
    "PostProcessing", "Lighting%.Ambient", "Lighting%.ClockTime",
}

local TIER_2_PATTERNS = {
    "game:GetService", "game%.Players", "game%.Workspace",
    "DataStoreService", "MemoryStore", "HttpService", "TeleportService",
    "RemoteEvent:FireServer", "RemoteEvent:FireClient", "RemoteFunction",
    "ReplicatedStorage", "ServerStorage", "StarterGui", "StarterPlayer",
    "BindableEvent", "BindableFunction",
    "Players%.LocalPlayer", "Players%.PlayerAdded",
    "workspace:Raycast", "workspace:FindPartsInRegion",
    "CollectionService", "PhysicsService", "RunService:Heartbeat",
}

local args = process.args
local files: { string } = {}

if args[1] == "--from-staged" then
    local r = process.spawn("git", { "diff", "--cached", "--name-only" })
    for line in (r.stdout or ""):gmatch("[^\n]+") do
        if line:match("%.luau?$") then table.insert(files, line) end
    end
else
    for _, f in args do table.insert(files, f) end
end

local hits: { tier3: { string }, tier2: { string } } = { tier3 = {}, tier2 = {} }

for _, path in files do
    if not fs.isFile(path) then continue end
    local src = fs.readFile(path)
    for _, pat in TIER_3_PATTERNS do
        if src:find(pat) then
            table.insert(hits.tier3, `{path} :: {pat}`)
            break
        end
    end
    for _, pat in TIER_2_PATTERNS do
        if src:find(pat) then
            table.insert(hits.tier2, `{path} :: {pat}`)
            break
        end
    end
end

local recommended = if #hits.tier3 > 0 then 3
    elseif #hits.tier2 > 0 then 2
    else 1

local result = {
    recommended_tier = recommended,
    hits = hits,
    files_analyzed = #files,
}

checkpoint.write("tier-classification", result)

print(`Recommended tier: {recommended}`)
if recommended == 3 then
    print("Tier 3 matches (3D/visual/physics):")
    for _, h in hits.tier3 do print("  " .. h) end
    print("-> verifying-visual-tier REQUIRED before commit.")
elseif recommended == 2 then
    print("Tier 2 matches (Roblox services):")
    for _, h in hits.tier2 do print("  " .. h) end
    print("-> Use luau-tdd Tier 2 protocol (Studio via MCP).")
else
    print("Tier 1 -- pure logic, test in Lune.")
end
