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
