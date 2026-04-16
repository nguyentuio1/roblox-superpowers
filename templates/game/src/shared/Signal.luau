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
