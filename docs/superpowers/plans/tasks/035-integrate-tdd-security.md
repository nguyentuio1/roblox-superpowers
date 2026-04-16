# Task 035: Integrate TDD with security-check + Roblox AST security lints

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 029, 014
**Blocks:** 037, 042, 044

## Goal

Extend `roblox-security-check` (task 009) with the Roblox-specific AST lints that Selene can't express:
- `require(dynamicId)` where the argument isn't a literal
- Server-side `LocalPlayer` reference
- Unguarded `RemoteEvent.OnServerEvent` handler (first arg is `player: Player`, followed by unchecked args)
- DataStore key built from non-constant concatenation
- `HttpService:GetAsync` / `PostAsync` on the client side

## Files

- Create: `skills/roblox-security-check/scripts/rules/dynamic-require.luau`
- Create: `skills/roblox-security-check/scripts/rules/server-localplayer.luau`
- Create: `skills/roblox-security-check/scripts/rules/unguarded-remote.luau`
- Create: `skills/roblox-security-check/scripts/rules/datastore-key.luau`
- Create: `skills/roblox-security-check/scripts/rules/client-http.luau`
- Create: `skills/roblox-security-check/scripts/rules/init.luau` — rule aggregator
- Modify: `skills/roblox-security-check/scripts/run.luau` — call the AST rules

## Steps

- [ ] **1. Build each rule as a pure Luau text scanner**

All five rules use regex/text-level heuristics rather than full AST parsing (avoids adding luau-ast as a dep). Heuristics are documented as "best effort — false positives possible, tune via `--skip-rule`".

### `dynamic-require.luau`

```lua
--!strict
local fs = require("@lune/fs")

local M = {}

function M.check(file: string): { string }
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        -- match `require(X)` where X is not a simple identifier or string literal
        for arg in l:gmatch("require%(([^)]+)%)") do
            if not arg:match("^[%s]*[%w%._:]+[%s]*$")
                and not arg:match('^[%s]*"[^"]+"[%s]*$')
                and not arg:match("^[%s]*'[^']+'[%s]*$") then
                table.insert(violations, `{file}:{line}: require() with non-literal argument: {arg}`)
            end
        end
    end
    return violations
end

return M
```

### `server-localplayer.luau`

```lua
--!strict
local fs = require("@lune/fs")

local M = {}

local function isServerScript(path: string): boolean
    return path:find("src/server/") ~= nil
        or path:match("%.server%.luau?$") ~= nil
end

function M.check(file: string): { string }
    if not isServerScript(file) then return {} end
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        if l:find("LocalPlayer") and not l:match("^%s*%-%-") then
            table.insert(violations, `{file}:{line}: LocalPlayer referenced in a server script`)
        end
    end
    return violations
end

return M
```

### `unguarded-remote.luau`

```lua
--!strict
local fs = require("@lune/fs")

local M = {}

function M.check(file: string): { string }
    local violations = {}
    local src = fs.readFile(file)
    -- find OnServerEvent:Connect patterns
    for handler in src:gmatch("OnServerEvent:Connect%(function%((.-)%)(.-)end%)") do
        local args = handler:match("^([^%)]+)")
        if args then
            local params = {}
            for p in args:gmatch("[^,]+") do
                table.insert(params, p:match("^%s*(.-)%s*$"))
            end
            -- Expect params[1] is player; further params should be type-guarded in the body.
            if #params > 1 then
                local body = handler:sub(#args + 1)
                local hasTypeCheck = body:find("type%(") or body:find("typeof%(") or body:find("::")
                if not hasTypeCheck then
                    table.insert(violations, `{file}: OnServerEvent handler has extra args without visible type/value guard`)
                end
            end
        end
    end
    return violations
end

return M
```

### `datastore-key.luau`

```lua
--!strict
local fs = require("@lune/fs")

local M = {}

function M.check(file: string): { string }
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        -- Heuristic: :GetAsync(...) or :SetAsync(..., key) where key is a concat expression
        if l:find(":GetAsync%(") or l:find(":SetAsync%(") or l:find(":UpdateAsync%(") then
            if l:find("%.%.") and not l:match("^%s*%-%-") then
                table.insert(violations, `{file}:{line}: DataStore key uses concatenation — ensure inputs are sanitized`)
            end
        end
    end
    return violations
end

return M
```

### `client-http.luau`

```lua
--!strict
local fs = require("@lune/fs")

local M = {}

local function isClientScript(path: string): boolean
    return path:find("src/client/") ~= nil
        or path:match("%.client%.luau?$") ~= nil
end

function M.check(file: string): { string }
    if not isClientScript(file) then return {} end
    local violations = {}
    local src = fs.readFile(file)
    local line = 0
    for l in src:gmatch("[^\n]*") do
        line += 1
        if (l:find("HttpService") and (l:find(":GetAsync") or l:find(":PostAsync"))) and not l:match("^%s*%-%-") then
            table.insert(violations, `{file}:{line}: HttpService called from client script`)
        end
    end
    return violations
end

return M
```

### `init.luau` (aggregator)

```lua
--!strict
local M = {}

M.rules = {
    require("./dynamic-require"),
    require("./server-localplayer"),
    require("./unguarded-remote"),
    require("./datastore-key"),
    require("./client-http"),
}

function M.checkAll(files: { string }): { string }
    local all = {}
    for _, rule in M.rules do
        for _, file in files do
            for _, v in rule.check(file) do
                table.insert(all, v)
            end
        end
    end
    return all
end

return M
```

- [ ] **2. Modify `skills/roblox-security-check/scripts/run.luau`** to call the aggregator

Add just before building the `results` table:

```lua
local roboxRules = require("./rules")

local function collectLuauFiles(root: string): { string }
    local out = {}
    local function walk(d: string)
        if not fs.isDir(d) then return end
        for _, e in fs.readDir(d) do
            local p = d .. "/" .. e
            if fs.isDir(p) then walk(p)
            elseif p:match("%.luau?$") then table.insert(out, p) end
        end
    end
    walk(root)
    return out
end

local files = collectLuauFiles(target)
local roboxViolations = roboxRules.checkAll(files)
local roboxResult = {
    tool = "roblox-ast-rules",
    passed = #roboxViolations == 0,
    violations = #roboxViolations,
    output = table.concat(roboxViolations, "\n"),
}
```

Then append `roboxResult` to the `results` table:

```lua
table.insert(results, roboxResult)
```

- [ ] **3. Live test on a contrived bad project**

Create `tests/fixtures/security-bad-project/src/server/evil.server.luau`:

```lua
--!strict
local Players = game:GetService("Players")
print(Players.LocalPlayer.Name)  -- server-localplayer violation

local mod = require(12345)  -- dynamic-require violation

local RE = game:GetService("ReplicatedStorage"):WaitForChild("Bad")
RE.OnServerEvent:Connect(function(player, payload)
    return payload.amount  -- unguarded-remote (payload not type-checked)
end)

local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("main")
local userInput = "foo"
store:GetAsync("user_" .. userInput)  -- datastore-key concat
```

Run:

```bash
lune run skills/roblox-security-check/scripts/run.luau tests/fixtures/security-bad-project/src
```

Expected: `roblox-ast-rules` check fails with at least 4 violations.

## Verification

- Five rule files + aggregator exist.
- `run.luau` calls the aggregator and adds the result to the report.
- Contrived bad project triggers at least 4 distinct violations.

## Commit

```bash
git add skills/roblox-security-check/scripts/rules/ skills/roblox-security-check/scripts/run.luau tests/fixtures/security-bad-project/
git commit -m "feat(security): add Roblox AST security rules (dynamic-require, server-localplayer, unguarded-remote, datastore-key, client-http)"
```
