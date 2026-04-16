# Task 018: Game template — `tests/` scaffold

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 015, 017
**Blocks:** 024, 026

## Goal

Scaffold `tests/` so the project has a working Jest-Lua test runner both in Lune (Tier 1) and Studio (Tier 2). Include a non-trivial example test so `lune run tests/run-all.luau` passes on a fresh scaffold.

## Files

- Create: `templates/game/tests/run-all.luau`
- Create: `templates/game/tests/jest.config.luau`
- Create: `templates/game/tests/shared/Signal.spec.luau`

## Steps

- [ ] **1. `templates/game/tests/jest.config.luau`**

```lua
--!strict
return {
    testMatch = { "**/*.spec" },
    snapshotFormat = {
        escapeString = false,
        printBasicPrototype = false,
    },
}
```

- [ ] **2. `templates/game/tests/run-all.luau`** — Lune entry point

```lua
--!strict
--[[
    Entry point for Lune-driven test runs.
    Mirrors the layout Studio uses so tests are runnable in both environments.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

-- Lune does not ship Jest-Lua natively; we use a small Jest-style shim for Tier 1.
-- For Tier 2 (Studio), the orchestrator runs jest-lua via MCP (task 030).

local function collect(dir: string): { string }
    local out = {}
    for _, e in fs.readDir(dir) do
        local p = dir .. "/" .. e
        if fs.isDir(p) then
            for _, sub in collect(p) do table.insert(out, sub) end
        elseif p:match("%.spec%.luau$") then
            table.insert(out, p)
        end
    end
    return out
end

local specs = collect("tests")
local pass, fail = 0, 0
local failures: { string } = {}

for _, spec in specs do
    local env = {
        describe = function(_, body: () -> ()) body() end,
        test = function(name: string, body: () -> ())
            local ok, err: any = pcall(body)
            if ok then pass += 1
            else fail += 1; table.insert(failures, `{spec}: {name} — {tostring(err)}`) end
        end,
        expect = function(actual: any)
            return {
                toBe = function(_self: any, expected: any)
                    if actual ~= expected then
                        error(`expected {tostring(expected)}, got {tostring(actual)}`, 2)
                    end
                end,
                toEqual = function(_self: any, expected: any)
                    -- shallow equality for tables
                    if type(actual) == "table" and type(expected) == "table" then
                        for k, v in expected do
                            if actual[k] ~= v then
                                error(`expected [{k}]={v}, got {actual[k]}`, 2)
                            end
                        end
                        for k in actual do
                            if expected[k] == nil then
                                error(`unexpected key {k}`, 2)
                            end
                        end
                    elseif actual ~= expected then
                        error(`expected {tostring(expected)}, got {tostring(actual)}`, 2)
                    end
                end,
            }
        end,
    }
    local loader = loadfile(spec, "t", env :: any)
    assert(loader, `failed to load {spec}`)
    loader()
end

print(`Tests: {pass} passed, {fail} failed`)
for _, f in failures do print(`  {f}`) end
process.exit(if fail == 0 then 0 else 1)
```

- [ ] **3. `templates/game/tests/shared/Signal.spec.luau`** — real test, not a placeholder

```lua
--!strict
local Signal = require("../../src/shared/Signal")

describe("Signal", function()
    test("Fire dispatches to connected handlers", function()
        local sig = Signal.new()
        local got = {}
        sig:Connect(function(msg) table.insert(got, msg) end)
        sig:Fire("hello")
        task.wait(0)  -- handlers run via task.spawn
        expect(#got):toBe(1)
        expect(got[1]):toBe("hello")
    end)

    test("Disconnect removes the handler", function()
        local sig = Signal.new()
        local count = 0
        local conn = sig:Connect(function() count += 1 end)
        conn:Disconnect()
        sig:Fire()
        task.wait(0)
        expect(count):toBe(0)
    end)

    test("DisconnectAll clears every handler", function()
        local sig = Signal.new()
        sig:Connect(function() end)
        sig:Connect(function() end)
        sig:DisconnectAll()
        expect(#sig._handlers):toBe(0)
    end)
end)
```

Note: `task.wait(0)` works in Lune ≥ 0.8. If the Lune runtime differs, use an immediate `for i=1,10 do end` yield substitute.

- [ ] **4. Expected run output** — will be validated after scaffolding skill (task 024) materializes a real project. At that point:

```bash
cd /tmp/test-scaffold-game
rokit install
wally install
lune run tests/run-all.luau
```

Expected:
```
Tests: 3 passed, 0 failed
```

## Verification

- Three test files exist.
- Spec file tests real behavior (Fire dispatches, Disconnect removes, DisconnectAll clears), not stubs.

## Commit

```bash
git add templates/game/tests/
git commit -m "feat(templates): add game template tests/ with jest shim and Signal.spec.luau"
```
