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
