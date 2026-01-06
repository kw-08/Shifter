local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService = game:GetService('TweenService')
local Players = game:GetService('Players')

local modules = ReplicatedStorage.Modules
local InterfaceService = require(modules.Client.Services.InterfaceService)

local list = nil
local module = {}

local function addPlayer(player: Player)
	local clone = script.Template:Clone()
	clone.DisplayName.Text = player.DisplayName
	clone.PlayerName.Text = '@' .. player.Name
	clone.PlayerImageHolder.PlayerImage.Image = InterfaceService:GetPlayerImage(player.UserId)
	
	clone.Name = player.Name
	clone.Parent = list.Main.Container
	return clone
end

local function removePlayer(player: Player)
	local frame = list.Main.Container:FindFirstChild(player.Name)
	if frame then
		frame:Destroy()
	end
end

module.Setup = function(playerList: Frame)
	list = playerList
	
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)
	
	for i, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return module