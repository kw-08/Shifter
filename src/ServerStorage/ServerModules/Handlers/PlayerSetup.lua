local ReplicatedStorage = game:GetService('ReplicatedStorage')
local DataStoreService = game:GetService('DataStoreService')
local ServerStorage = game:GetService('ServerStorage')

local serverModules = ServerStorage.ServerModules
local modules = ReplicatedStorage.Modules
local shared = modules.Shared

local functions = require(shared.Functions)

local playModes = require(shared.PlayModes)
local constants = require(shared.Constants)

local BridgeNet = require(shared.BridgeNet2)
local ProfileStore = require(serverModules.Utilities.ProfileStore)
local PROFILE_TEMPLATE = require(serverModules.Utilities.ProfileTemplate)
local Players = game:GetService('Players')

local PlayerStore = ProfileStore.New('Data', PROFILE_TEMPLATE)
local Profiles: {[Player]: typeof(PlayerStore:StartSessionAsync())} = {}

local function playerAdded(player: Player)
	local profile = PlayerStore:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick('Profile load fail - Please rejoin')
		return
	end

	profile:AddUserId(player.UserId) -- GDPR compliance
	profile:Reconcile() -- Fill in missing variables from PROFILE_TEMPLATE (optional)

	profile.OnSessionEnd:Connect(function()
		Profiles[player] = nil
		player:Kick('Profile session end - Please rejoin')
	end)
	profile.OnLastSave:Connect(function()
		profile.Data.LastPlayed = os.time()
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end
	Profiles[player] = profile
	print(string.format('Profile loaded for %s (@%s)!', player.DisplayName, player.Name))
	
	local data = profile.Data
	local attributeListeners = {}
	local function addSavingAttribute(field: string)
		player:SetAttribute(field, data[field])
		attributeListeners[field] = true
	end
	
	local playerSettings = functions.Create('Folder', 'Settings', player)
	local bestTimedScores = functions.Create('Folder', 'TimedScores', player)
	local bestStairsScores = functions.Create('Folder', 'StairsScores', player)
	
	addSavingAttribute('Ascent')
	addSavingAttribute('Playtime')
	addSavingAttribute('LastTimeSentScore')
	
	for i, setting in data.Settings do
		playerSettings:SetAttribute(i, setting)
	end
	
	for i, modeData in playModes.Timed do
		local score = functions.Create('IntValue', i, bestTimedScores)
		score.Value = data.BestTimed[i][1]
		score:SetAttribute('TimePlayed', data.BestTimed[i][2])
		score:SetAttribute('Misses', data.BestTimed[i][3])
		score:SetAttribute('PeakMPS', data.BestTimed[i][4])

		score.Changed:Connect(function()
			data.BestTimed[i] = {
				score.Value,
				score:GetAttribute('TimePlayed'),
				score:GetAttribute('Misses'),
				score:GetAttribute('PeakMPS')
			}
		end)
		score:GetAttributeChangedSignal('TimePlayed'):Connect(function()
			data.BestTimed[i] = {
				score.Value,
				score:GetAttribute('TimePlayed'),
				score:GetAttribute('Misses'),
				score:GetAttribute('PeakMPS')
			}
		end)
	end

	for i, modeData in playModes.Stairs do
		local score = functions.Create('IntValue', i, bestStairsScores)
		score.Value = data.BestStairs[i][1]
		score:SetAttribute('TimePlayed', data.BestStairs[i][2])
		score:SetAttribute('Misses', data.BestStairs[i][3])
		score:SetAttribute('PeakMPS', data.BestStairs[i][4])
		
		score.Changed:Connect(function()
			data.BestStairs[i] = {
				score.Value,
				score:GetAttribute('TimePlayed'),
				score:GetAttribute('Misses'),
				score:GetAttribute('PeakMPS')
			}
		end)
		score:GetAttributeChangedSignal('TimePlayed'):Connect(function()
			data.BestStairs[i] = {
				score.Value,
				score:GetAttribute('TimePlayed'),
				score:GetAttribute('Misses'),
				score:GetAttribute('PeakMPS')
			}
		end)
	end
	
	player.AttributeChanged:Connect(function(attribute)
		local value = player:GetAttribute(attribute)
		
		if attributeListeners[attribute] then
			data[attribute] = value
		end
	end)
	
	player:SetAttribute('Loaded', true)
end

Players.PlayerAdded:Connect(playerAdded)
for i, player in Players:GetPlayers() do
	task.spawn(playerAdded, player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	local profile = Profiles[player]
	
	if profile ~= nil then
		profile:EndSession()
	end
end)

-- event example
--[[
BridgeNet.ServerBridge('ClaimDaily'):Connect(function(player: Player, content)
	
end)]]

BridgeNet.ServerBridge('submitScore').OnServerInvoke = function(player: Player, scoreData)
	local timePlayed = scoreData[1]
	local ascent = scoreData[2]
	local misses = scoreData[3]
	local peakMPS = scoreData[4]
	local playData = scoreData[5]

	if os.time() - player:GetAttribute('LastTimeSentScore') < timePlayed then return
		{false, 'Score sent too quickly'}
	end
	if not (timePlayed and ascent and misses and peakMPS) then
		return {false, 'Mutated data'}
	end
	if ascent / (ascent + misses) < 0.9 then
		return {false, 'Accuracy too low'}
	end
	if ascent / timePlayed > 20 then
		return {false, 'Average MPS exceeds threshold'}
	end
	if peakMPS > 20 then
		return {false, 'Peak MPS exceeds threshold'}
	end
	
	functions.IncrementAttribute(player, 'Ascent', ascent)
	functions.IncrementAttribute(player, 'Playtime', timePlayed)
	
	player:SetAttribute('LastTimeSentScore', os.time())
	
	if not playData[1] then
		local timed = playData[2] == 1
		local score = player[timed and 'TimedScores' or 'StairsScores'][playData[3]]
		
		if timed and ascent <= score.Value then return {true, ''} end
		if not timed and timePlayed >= score:GetAttribute('TimePlayed') and score.Value ~= 0 then return {true, ''} end

		score:SetAttribute('TimePlayed', timePlayed)
		score:SetAttribute('Misses', misses)
		score:SetAttribute('PeakMPS', peakMPS)
		score.Value = ascent
		return {true, 'NEW PERSONAL BEST!'}
	end
	
	return {true, ''}
end

return true