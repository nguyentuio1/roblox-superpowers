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
