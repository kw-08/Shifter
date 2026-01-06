local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerUI = player.PlayerGui

local PlayService = require(ReplicatedStorage.Modules.Client.Services.PlayService)

PlayService:SetupInterface(playerUI:WaitForChild('MainScreen').PlayFrame)
PlayService:Setup(playerUI.MainScreen.Gameplay, playerUI.MainScreen.ResultsFrame)

task.wait(1)
--PlayService:Play()


return true