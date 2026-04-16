# Task 022: Library template — `src/` + `tests/` scaffold

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 020
**Blocks:** 024, 026

## Goal

Library source + test scaffold. Uses a real-but-trivial example function (`sum`) so `lune run tests/run-all.luau` passes on a fresh scaffold.

## Files

- Create: `templates/library/src/init.luau`
- Create: `templates/library/tests/run-all.luau`
- Create: `templates/library/tests/jest.config.luau`
- Create: `templates/library/tests/sum.spec.luau`

## Steps

- [ ] **1. `templates/library/src/init.luau`** — library entry

```lua
--!strict
--[[
    {{PROJECT_NAME}} — scaffolded by roblox-superpowers.

    Replace this starter with your library's public API. The sum() example
    exists so the test suite is green on a fresh scaffold; delete it when
    you add real exports.
]]

local M = {}

function M.sum(a: number, b: number): number
    return a + b
end

return M
```

- [ ] **2. `templates/library/tests/jest.config.luau`**

```lua
--!strict
return {
    testMatch = { "**/*.spec" },
}
```

- [ ] **3. `templates/library/tests/run-all.luau`**

Use the exact same Lune harness as `templates/game/tests/run-all.luau` (task 018 step 2). Copy verbatim — don't re-invent. Only change: the spec-collection root is `tests/` as well, and specs import from `../../src/` (the library root).

Paste the contents of `templates/game/tests/run-all.luau` here:

```lua
--!strict
local process = require("@lune/process")
local fs = require("@lune/fs")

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
                    if type(actual) == "table" and type(expected) == "table" then
                        for k, v in expected do
                            if actual[k] ~= v then error(`expected [{k}]={v}, got {actual[k]}`, 2) end
                        end
                        for k in actual do
                            if expected[k] == nil then error(`unexpected key {k}`, 2) end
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

- [ ] **4. `templates/library/tests/sum.spec.luau`**

```lua
--!strict
local Lib = require("../src/init")

describe("sum", function()
    test("adds positive numbers", function()
        expect(Lib.sum(2, 3)):toBe(5)
    end)

    test("handles zero", function()
        expect(Lib.sum(0, 0)):toBe(0)
    end)

    test("handles negatives", function()
        expect(Lib.sum(-4, 1)):toBe(-3)
    end)
end)
```

- [ ] **5. Verify strict annotation**

```bash
for f in templates/library/src/init.luau templates/library/tests/run-all.luau templates/library/tests/jest.config.luau templates/library/tests/sum.spec.luau; do
    if head -n1 "$f" | grep -q '^--!strict'; then echo "OK  $f"; else echo "FAIL $f"; exit 1; fi
done
```

Expected: all OK.

## Verification

- Four files exist.
- All begin with `--!strict`.
- Three non-trivial tests (not a placeholder).

## Commit

```bash
git add templates/library/src/ templates/library/tests/
git commit -m "feat(templates): add library template src + tests with sum example"
```
