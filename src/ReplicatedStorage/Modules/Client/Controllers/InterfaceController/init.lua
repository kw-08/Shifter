local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local modules = ReplicatedStorage.Modules
local services = modules.Client.Utilities

local player = Players.LocalPlayer
local playerUI = player.PlayerGui

task.wait(1) -- remove later

local screen = playerUI.MainScreen
local mainScreen = screen.TitleFrames
mainScreen.Main.Main.UIPadding.PaddingTop = UDim.new(0, GuiService:GetGuiInset().Y)
screen.PlayFrame.Main.UIPadding.PaddingTop = UDim.new(0, GuiService:GetGuiInset().Y)
screen.ResultsFrame.Main.Main.UIPadding.PaddingTop = UDim.new(0, GuiService:GetGuiInset().Y)

require(script.ClickEffect).Setup(screen)
require(script.DynamicInterface).Setup(mainScreen.MainBackground)
require(script.GameplayPreview).Setup(mainScreen.Secondary.GameplayPreview)
require(script.ProfileFrame).Setup(mainScreen.Secondary.Profile)
require(script.PlayerList).Setup(mainScreen.Secondary.PlayerList)
require(script.Navigation).Setup(screen, mainScreen.Main.Main)

return true