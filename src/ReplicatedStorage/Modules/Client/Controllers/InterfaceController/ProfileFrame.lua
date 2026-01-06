local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService = game:GetService('TweenService')
local Players = game:GetService('Players')

local modules = ReplicatedStorage.Modules
local InterfaceService = require(modules.Client.Services.InterfaceService)

local main = nil
local player = Players.LocalPlayer
local module = {}

local function updateStats()
	local ascent = player:GetAttribute('Ascent')
	local playtime = player:GetAttribute('Playtime')
	local ascentText = InterfaceService:AddCommas(ascent)
	local playtimeText = InterfaceService:FormatPlaytime(playtime)
	local mps = playtime == 0 and 0 or ascent / playtime
	main.ProfileInfo.Ascent.Text = string.format('Total Ascent: %sm', ascentText)
	main.ProfileInfo.Playtime.Text = string.format('Total Playtime: %s (%.02f MPS)', playtimeText, mps)
end

module.Setup = function(frame: Frame)
	main = frame.Main
	
	main.PlayerImageHolder.PlayerImage.Image = InterfaceService:GetPlayerImage(player.UserId)
	main.ProfileInfo.PlayerName.Text = string.format('%s (@%s)', player.DisplayName, player.Name)
	
	player:GetAttributeChangedSignal('Playtime'):Connect(updateStats)
	player:GetAttributeChangedSignal('Ascent'):Connect(updateStats)
	updateStats()
end

return module