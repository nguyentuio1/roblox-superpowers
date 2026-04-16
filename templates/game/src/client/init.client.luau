--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = require(ReplicatedStorage.Shared)

local player: Player = Players.LocalPlayer

print(`[client] hello from {player.Name}`)
