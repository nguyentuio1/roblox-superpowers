# Task 036: Checkpoint artifact writer

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 029
**Blocks:** 037, 042, 045

## Goal

A small shared utility that every stage uses to write its JSON checkpoint. Standardizes the directory layout (`.roblox-superpowers/checkpoints/<run-id>/<stage>.json`) and lets the compliance-artifact aggregator (task 045) consume predictable inputs.

## Files

- Create: `scripts/checkpoint.luau`
- Modify: scripts in `skills/roblox-security-check/`, `skills/verifying-visual-tier/`, `skills/luau-tdd/` to use the shared writer

## Steps

- [ ] **1. Create `scripts/checkpoint.luau`**

```lua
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
```

- [ ] **2. Update `skills/roblox-security-check/scripts/run.luau`**

Replace the manual `fs.writeFile(outPath, ...)` block with:

```lua
local checkpoint = require(pluginRoot .. "/scripts/checkpoint")
checkpoint.write("security", report)
```

Where `pluginRoot` is resolved from `ROBLOX_SUPERPOWERS_ROOT` env var (fall back to searching upward for a `plugin.json`).

- [ ] **3. Update `skills/verifying-visual-tier/scripts/record-confirmation.luau`**

Replace the manual JSON write with:

```lua
local checkpoint = require(pluginRoot .. "/scripts/checkpoint")
-- Load existing (if any), append, then write back:
local existing = checkpoint.read("visual-tier") or { required = true, confirmations = {} }
existing.confirmations = existing.confirmations or {}
table.insert(existing.confirmations, { timestamp = now, by = by, note = note })
existing.confirmation = existing.confirmations[#existing.confirmations]
checkpoint.write("visual-tier", existing)
```

- [ ] **4. Update `skills/luau-tdd/scripts/classify-tier.luau`**

Replace the manual JSON write with:

```lua
local checkpoint = require(pluginRoot .. "/scripts/checkpoint")
checkpoint.write("tier-classification", result)
```

- [ ] **5. Add a unit test** in `tests/fixtures/checkpoint.spec.luau`:

```lua
--!strict
local checkpoint = require("../../scripts/checkpoint")
local fs = require("@lune/fs")

describe("checkpoint", function()
    test("writes and reads back", function()
        checkpoint.write("unit-test", { hello = "world", n = 42 })
        local got = checkpoint.read("unit-test")
        expect(got.hello):toBe("world")
        expect(got.n):toBe(42)
    end)

    test("list enumerates stages", function()
        checkpoint.write("a", {})
        checkpoint.write("b", {})
        local stages = checkpoint.list()
        local hasA, hasB = false, false
        for _, s in stages do
            if s == "a" then hasA = true end
            if s == "b" then hasB = true end
        end
        expect(hasA):toBe(true)
        expect(hasB):toBe(true)
    end)
end)
```

Extend `tests/run-all.luau` to pick up `.spec.luau` files from `tests/fixtures/` as well. (One-line addition to the `collect()` call.)

- [ ] **6. Run**

```bash
rm -rf .roblox-superpowers/checkpoints/latest
lune run tests/run-all.luau
```

Expected: checkpoint tests pass.

## Verification

- `scripts/checkpoint.luau` exists and all three stage scripts use it.
- Unit tests pass.
- `.roblox-superpowers/checkpoints/latest/` contains predictable JSON files.

## Commit

```bash
git add scripts/checkpoint.luau skills/roblox-security-check/scripts/run.luau skills/verifying-visual-tier/scripts/record-confirmation.luau skills/luau-tdd/scripts/classify-tier.luau tests/fixtures/checkpoint.spec.luau tests/run-all.luau
git commit -m "feat(checkpoint): add shared checkpoint writer; migrate security/visual/tier scripts"
```
