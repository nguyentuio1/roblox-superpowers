# Task 017: Game template — `src/` scaffold

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 015
**Blocks:** 024, 026

## Goal

Create the `src/` scaffold: `client/`, `server/`, `shared/` with minimal but real strict-Luau starter code. No placeholder `TODO` — actual working entry points.

## Files

- Create: `templates/game/src/client/init.client.luau`
- Create: `templates/game/src/server/init.server.luau`
- Create: `templates/game/src/shared/init.luau`
- Create: `templates/game/src/shared/Signal.luau`
- Create: `templates/game/src/shared/Types.luau`

## Steps

- [ ] **1. `src/shared/Types.luau`** — shared type definitions

```lua
--!strict
--[[
    Shared type aliases used across client, server, and tests.
    Add new types here rather than inline so they are discoverable and testable.
]]

export type PlayerState = {
    userId: number,
    coins: number,
    lastSeen: number,
}

export type RemoteResult<T> = {
    ok: true,
    value: T,
} | {
    ok: false,
    error: string,
}

return {}
```

- [ ] **2. `src/shared/Signal.luau`** — minimal typed signal helper (real code, no "TODO")

```lua
--!strict
--[[
    Minimal typed signal. Tiny, Lune-testable, no RBXScriptSignal dependency.
    Prefer this over raw BindableEvents for cross-context code that must also
    run under Lune in tests.
]]

export type Connection = {
    Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
    Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
    Fire: (self: Signal<T...>, T...) -> (),
    DisconnectAll: (self: Signal<T...>) -> (),
}

local Signal = {}
Signal.__index = Signal

function Signal.new<T...>(): Signal<T...>
    local self = setmetatable({
        _handlers = {} :: { (T...) -> () },
    }, Signal)
    return (self :: any) :: Signal<T...>
end

function Signal:Connect(callback)
    table.insert(self._handlers, callback)
    local connected = true
    return {
        Disconnect = function()
            if not connected then return end
            connected = false
            for i, h in self._handlers do
                if h == callback then
                    table.remove(self._handlers, i)
                    break
                end
            end
        end,
    }
end

function Signal:Fire(...)
    for _, h in self._handlers do
        task.spawn(h, ...)
    end
end

function Signal:DisconnectAll()
    table.clear(self._handlers)
end

return Signal
```

- [ ] **3. `src/shared/init.luau`** — shared module index

```lua
--!strict
local Signal = require(script.Signal)
local Types = require(script.Types)

return {
    Signal = Signal,
    Types = Types,
}
```

- [ ] **4. `src/server/init.server.luau`** — server entry

```lua
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = require(ReplicatedStorage.Shared)

local onJoin = Shared.Signal.new()

Players.PlayerAdded:Connect(function(player: Player)
    onJoin:Fire(player)
    print(`[server] {player.Name} joined`)
end)

print("[server] ready")
```

- [ ] **5. `src/client/init.client.luau`** — client entry

```lua
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = require(ReplicatedStorage.Shared)

local player: Player = Players.LocalPlayer

print(`[client] hello from {player.Name}`)
```

- [ ] **6. Verify strict annotation on all**

```bash
for f in templates/game/src/client/init.client.luau \
         templates/game/src/server/init.server.luau \
         templates/game/src/shared/init.luau \
         templates/game/src/shared/Signal.luau \
         templates/game/src/shared/Types.luau; do
    if head -n1 "$f" | grep -q '^--!strict'; then
        echo "OK  $f"
    else
        echo "FAIL $f"
        exit 1
    fi
done
```

Expected: all five `OK`.

## Verification

- All five source files exist.
- Every file begins with `--!strict`.
- Signal.luau is real code (not a `-- TODO` stub).

## Commit

```bash
git add templates/game/src/
git commit -m "feat(templates): add game template src/ strict-Luau scaffold"
```
