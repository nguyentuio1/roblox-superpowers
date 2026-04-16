# Task 034: Tier classification helper

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 029
**Blocks:** 042

## Goal

A decision helper that, given a diff or a set of source files, heuristically classifies the change as Tier 1 / 2 / 3 and writes its recommendation to the checkpoint log. Final tier choice is still a human/agent judgment call, but the helper catches obvious misclassification (e.g., "you touched TweenService and called this Tier 1").

## Files

- Create: `skills/luau-tdd/scripts/classify-tier.luau`

## Steps

- [ ] **1. Create `skills/luau-tdd/scripts/classify-tier.luau`**

```lua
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
local serde = require("@lune/serde")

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

fs.writeDir(".roblox-superpowers/checkpoints/latest")
fs.writeFile(".roblox-superpowers/checkpoints/latest/tier-classification.json",
    serde.encode("json", result, true))

print(`Recommended tier: {recommended}`)
if recommended == 3 then
    print("Tier 3 matches (3D/visual/physics):")
    for _, h in hits.tier3 do print("  " .. h) end
    print("→ verifying-visual-tier REQUIRED before commit.")
elseif recommended == 2 then
    print("Tier 2 matches (Roblox services):")
    for _, h in hits.tier2 do print("  " .. h) end
    print("→ Use luau-tdd Tier 2 protocol (Studio via MCP).")
else
    print("Tier 1 — pure logic, test in Lune.")
end
```

- [ ] **2. Sanity test with synthetic inputs**

Create three temp files:

```bash
mkdir -p /tmp/tier-test
cat > /tmp/tier-test/pure.luau <<'EOF'
--!strict
local M = {}
function M.clamp(n: number, lo: number, hi: number): number
    return math.max(lo, math.min(hi, n))
end
return M
EOF

cat > /tmp/tier-test/service.luau <<'EOF'
--!strict
local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(p) print(p.Name) end)
EOF

cat > /tmp/tier-test/visual.luau <<'EOF'
--!strict
local TweenService = game:GetService("TweenService")
local tween = TweenService:Create(workspace.Camera, TweenInfo.new(1), { FieldOfView = 90 })
tween:Play()
EOF

lune run skills/luau-tdd/scripts/classify-tier.luau /tmp/tier-test/pure.luau
# Expected: Recommended tier: 1

lune run skills/luau-tdd/scripts/classify-tier.luau /tmp/tier-test/service.luau
# Expected: Recommended tier: 2

lune run skills/luau-tdd/scripts/classify-tier.luau /tmp/tier-test/visual.luau
# Expected: Recommended tier: 3
```

- [ ] **3. Update `skills/luau-tdd/SKILL.md`** — add a note pointing to the classifier

Insert after the "Tier classification reminder" section:

```markdown
## Automated classification hint

```bash
lune run skills/luau-tdd/scripts/classify-tier.luau --from-staged
```

This analyses staged Luau files and writes a recommended tier to `.roblox-superpowers/checkpoints/latest/tier-classification.json`. **The recommendation is a hint, not a ruling.** Final tier is your call (and the human's if ambiguous).
```

Mirror the addition into AGENTS.md and GEMINI.md.

## Verification

- Script runs on three inputs and returns correct tier each time.
- Writes JSON to checkpoint log.
- Skill docs updated.

## Commit

```bash
git add skills/luau-tdd/scripts/classify-tier.luau skills/luau-tdd/SKILL.md skills/luau-tdd/AGENTS.md skills/luau-tdd/GEMINI.md
git commit -m "feat(tdd): add tier-classification helper (heuristic 1/2/3)"
```
