local TWEEN_INFO_OUT = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local TWEEN_INFO_IN = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
local DEFAULT_POSITION = UDim2.fromScale(0.5, 0.78)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local modules = ReplicatedStorage.Modules
local playModes = require(modules.Shared.PlayModes)
local InterfaceService = require(modules.Client.Services.InterfaceService)
local NavigationService = require(modules.Client.Services.NavigationService)
local BridgeNet2 = require(modules.Shared.BridgeNet2)

local player = Players.LocalPlayer
local submitScoreBridge = BridgeNet2.ClientBridge('submitScore')
local PlayService = {}

local tweens = {
	OtherInfo = {
		Delay = 0,
		Enter = UDim2.fromScale(0, 1),
		Leave = UDim2.fromScale(0, 1.5),
	},
	KeyOverlay = {
		Delay = 0.4,
		Enter = UDim2.fromScale(0.95, 0.95),
		Leave = UDim2.fromScale(0.95, 1.5),
	},
	Accuracy = {
		Delay = 0.1,
		Enter = UDim2.fromScale(0.5, 0.55),
		Leave = UDim2.fromScale(0.5, -0.2),
	},
	Altitude = {
		Delay = 0.25,
		Enter = UDim2.fromScale(0.5, 0.5),
		Leave = UDim2.fromScale(0.5, -0.2),
	},
	Combo = {
		Delay = 0.4,
		Enter = UDim2.fromScale(0.5, 0.45),
		Leave = UDim2.fromScale(0.5, -0.2),
	},
}

local gameplayFrame
local resultsFrame
local platformContainer
local currentlyPlaying
local keybinds = {Enum.KeyCode.Q, Enum.KeyCode.W, Enum.KeyCode.O, Enum.KeyCode.P}

local current = 0
local combo = 0
local misses = 0
local maxCombo = 0
local peakMPS = 0

local limit = {}
local startTime = 0
local endTime = 0
local currentXPos = 0
local xPos = 0
local platforms = {} -- entry is true if left
local keysPressed = {0, 0, 0, 0}

local function generateDirection()
	return math.random(1, 2) == 1 and -1 or 1
end

local function getOffset(dir : number, xSteps : number, ySteps : number) -- offset 0.13 0.10
	return UDim2.fromScale(dir * 0.13, -0.1 * ySteps) + UDim2.fromScale(0.13 * xSteps)
end

local function updateLabels()
	local total = current + misses
	gameplayFrame.Combo.Text = string.format('%ix', combo)
	gameplayFrame.Altitude.Text = string.format('%im', current)
	gameplayFrame.Accuracy.Text = string.format('%.02f%%', 100 * (total == 0 and 1 or current / total))
	
	gameplayFrame.OtherInfo.Misses.Text = string.format('Misses: %i', misses)
	gameplayFrame.OtherInfo.MaxCombo.Text = string.format('Max Combo: %ix', maxCombo)
end

local function addPlatform()
	local dir = generateDirection()
	local platform = script.Platform:Clone()
	local offset = getOffset(dir, xPos, #platforms + 1)
	xPos += dir
	
	table.insert(platforms, {dir, platform})

	platform.Position = DEFAULT_POSITION + offset
	platform.Parent = platformContainer
end

local keys = 0
local function addKey()
	keys += 1
	
	local mps = keys / 3
	gameplayFrame.OtherInfo.KeysPerSecond.Text = string.format('%.1f MPS', mps)
	if mps > peakMPS then
		peakMPS = mps
	end
	
	task.delay(3, function()
		keys -= 1
		gameplayFrame.OtherInfo.KeysPerSecond.Text = string.format('%.1f MPS', keys / 3)
	end)
end

local function pulseKey(key, amount)
	key.Text = amount
	key.Border.Transparency = 0
	key.Border.Thickness = 2
	key.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
	TweenService:Create(key.Border, TweenInfo.new(0.25), {Transparency = 0.5}):Play()
	TweenService:Create(key.Border, TweenInfo.new(0.25), {Thickness = 1}):Play()
	TweenService:Create(key, TweenInfo.new(0.25), {BackgroundColor3 = Color3.fromRGB(0, 0, 0)}):Play()
end

local function pulseTimer(timer, text)
	timer.Text = text
	timer.TextTransparency = 0
	TweenService:Create(timer, TweenInfo.new(0.8), {TextTransparency = 1}):Play()
end

function PlayService:SetupInterface(playFrame: Frame)
	local custom = false
	local chosenMode = 0 -- 1 for time, 2 for stairs
	local chosenAmount = 0 -- if not custom, then represents id, else represennts seconds or stairs
	
	local main = playFrame.Main.Main
	local bestStatsMain = playFrame.BestStatsFrame.Main
	
	local function updateBestStats()
		if custom or chosenMode == 0 or chosenAmount == 0 then
			NavigationService:TweenFrame(bestStatsMain.Parent, UDim2.fromScale(1.5, 1))
			return
		end
		local modeData = playModes[chosenMode == 1 and 'Timed' or 'Stairs'][chosenAmount]
		local score = player[chosenMode == 1 and 'TimedScores' or 'StairsScores'][chosenAmount]
		
		bestStatsMain.Category.Text = modeData[1]
		bestStatsMain.Parent.Position = UDim2.fromScale(1.5, 1)
		NavigationService:TweenFrame(bestStatsMain.Parent, UDim2.fromScale(1, 1))
		
		if score.Value == 0 then
			for i, textLabel: TextLabel in bestStatsMain.Results:GetChildren() do
				if not textLabel:IsA('TextLabel') then continue end
				textLabel.Text = 'N/A'
			end
			return
		end
		
		local ascent = score.Value
		local misses = score:GetAttribute('Misses')
		local timePlayed = score:GetAttribute('TimePlayed')
		
		bestStatsMain.Results.TimePlayed.Text = InterfaceService:FormatTime(timePlayed)
		bestStatsMain.Results.KeysPressed.Text = score.Value
		bestStatsMain.Results.Misses.Text = misses
		bestStatsMain.Results.Accuracy.Text = string.format('%.02f%%', 100 * (ascent / (ascent + misses)))
		bestStatsMain.Results.MPS.Text = string.format('%.1f MPS', ascent / timePlayed)
		bestStatsMain.Results.PeakMPS.Text = string.format('%.1f MPS', score:GetAttribute('PeakMPS'))
	end
	
	local function chooseMode(isCustom: boolean, mode: number, id: number) -- id is amount if custom
		if chosenMode ~= 0 then
			if custom then
				InterfaceService:ToggleButton(main[chosenMode == 1 and 'CustomTimed' or 'CustomStairs'], false)
			else
				InterfaceService:ToggleButton(main[chosenMode == 1 and 'Timed' or 'Stairs'][chosenAmount], false)
			end
		end
		if isCustom == custom and chosenMode == mode and chosenAmount == id then -- clicked same button
			custom = false
			chosenMode = 0
			chosenAmount = 0
			updateBestStats()
			return
		end
		custom = isCustom
		chosenMode = mode
		chosenAmount = id
		updateBestStats()
		
		if custom then
			InterfaceService:ToggleButton(main[mode == 1 and 'CustomTimed' or 'CustomStairs'], true)
		else
			InterfaceService:ToggleButton(main[mode == 1 and 'Timed' or 'Stairs'][id], true)
		end
	end
	
	local function parseCustomInput(mode)
		if mode == 0 then return end
		
		local amount = tonumber(main.CustomInput.Text)
		if not tonumber(amount) then
			main.CustomInput.Text = ''
			return 0
		end
		amount = math.clamp(amount, 1, mode == 1 and 86400 or 1000000)
		main.CustomInput.Text = amount
		return amount
	end
	
	for i, modeData in playModes.Timed do
		local button = main.Timed[i]
		button.Text = modeData[1]
		
		InterfaceService:SetupButtonHoverOutline(button)
		button.MouseButton1Down:Connect(function()
			chooseMode(false, 1, i)
		end)
	end
	for i, modeData in playModes.Stairs do
		local button = main.Stairs[i]
		button.Text = modeData[1]

		InterfaceService:SetupButtonHoverOutline(button)
		button.MouseButton1Down:Connect(function()
			chooseMode(false, 2, i)
		end)
	end
	
	InterfaceService:SetupButtonHoverOutline(main.CustomTimed)
	InterfaceService:SetupButtonHoverOutline(main.CustomStairs)
	main.CustomTimed.MouseButton1Down:Connect(function()
		chooseMode(true, 1, parseCustomInput(1))
	end)
	main.CustomStairs.MouseButton1Down:Connect(function()
		chooseMode(true, 2, parseCustomInput(2))
	end)
	main.CustomInput.FocusLost:Connect(function()
		if not custom then return end
		chosenAmount = parseCustomInput(chosenMode)
	end)
	
	InterfaceService:SetupTextButtonTween(main.Play)
	InterfaceService:SetupUnderlineText(main.Play)
	main.Play.MouseButton1Down:Connect(function()
		if chosenMode == 0 or chosenAmount == 0 then return end
		NavigationService:TweenFrame(playFrame, UDim2.fromScale(-1.5, 0.5))
		PlayService:Play({custom, chosenMode, chosenAmount})
		chooseMode(custom, chosenMode, chosenAmount)
	end)
end

function PlayService:Setup(gpFrame: Frame, resultsUI: Frame)
	gameplayFrame = gpFrame
	resultsFrame = resultsUI
	platformContainer = gpFrame.Main.PlatformContainer

	InputService.InputBegan:Connect(function(input: InputObject, gpe: boolean)
		for num = 1, 4 do
			if input.KeyCode ~= keybinds[num] then continue end
			local dir = num == 1 and -1 or num == 2 and -1 or 1
			local keyName = string.format('%s%i', dir == -1 and 'Left' or 'Right', (num - 1) % 2 + 1)
			
			keysPressed[num] += 1
			pulseKey(gameplayFrame.KeyOverlay.Keys[keyName], keysPressed[num])
			PlayService:Advance(dir)
			break
		end
	end)
	
	local resultsNav = resultsFrame.Navigation.Main

	InterfaceService:SetupTextButtonTween(resultsNav.Replay)
	InterfaceService:SetupUnderlineText(resultsNav.Replay)
	resultsNav.Replay.MouseButton1Down:Connect(function()
		if currentlyPlaying then return end
		NavigationService:TransitionFrames(resultsFrame, gameplayFrame, UDim2.fromScale(-1, 0))
		PlayService:Play(limit)
	end)
end

function PlayService:Play(playMode)
	if currentlyPlaying then return end
	currentlyPlaying = true
	
	for frameName, tween in tweens do
		task.delay(tween.Delay, function()
			TweenService:Create(gameplayFrame[frameName], TWEEN_INFO_OUT, {Position = tween.Enter}):Play()
		end)
	end
	
	-- reset variables
	current = 0
	combo = 0
	misses = 0
	maxCombo = 0
	peakMPS = 0
	
	limit = playMode -- {custom: boolean, playMode: number, amount/id:number}
	startTime = 0
	endTime = 0
	currentXPos = 0
	xPos = 0
	platforms = {}
	keysPressed = {0, 0, 0, 0}
	
	for num = 1, 4 do
		local dir = num == 1 and -1 or num == 2 and -1 or 1
		pulseKey(gameplayFrame.KeyOverlay.Keys[string.format('%s%i', dir == -1 and 'Left' or 'Right', (num - 1) % 2 + 1)], 0)
		gameplayFrame.KeyOverlay.KeyNames[num].Text = keybinds[num].Name
	end

	for i, platform in platformContainer:GetChildren() do
		platform:Destroy()
	end
	
	updateLabels()
	gameplayFrame.OtherInfo.TimePlayed.Text = InterfaceService:FormatTime(0)

	local previous = script.Platform:Clone()
	previous.Position = DEFAULT_POSITION - getOffset(generateDirection(), 0, 1)
	previous.Parent = platformContainer

	local first = script.Platform:Clone()
	first.Position = DEFAULT_POSITION
	first.Parent = platformContainer

	for i = 1, 7 do
		addPlatform()
	end
	
	task.wait(1)
	pulseTimer(gameplayFrame.Timer, '3')
	task.wait(1)
	pulseTimer(gameplayFrame.Timer, '2')
	task.wait(1)
	pulseTimer(gameplayFrame.Timer, '1')
	task.wait(1)
	pulseTimer(gameplayFrame.Timer, 'START!')
	
	startTime = os.clock()
	
	local checkTime = limit[2] == 1
	local playLimit = limit[1] and limit[3] or playModes[checkTime and 'Timed' or 'Stairs'][limit[3]][2]
	task.spawn(function()
		while task.wait() do
			local elapsed = (endTime == 0 and os.clock() or endTime) - startTime
			gameplayFrame.OtherInfo.TimePlayed.Text = InterfaceService:FormatTime(elapsed)
			
			if not currentlyPlaying then return end
			if checkTime and elapsed > playLimit then
				-- exceeded time limit
				endTime = os.clock()
				PlayService:LeavePlay()
				return
			end
		end
	end)
end

function PlayService:Advance(direction)
	if not currentlyPlaying then return end
	if startTime == 0 then return end
	
	local dir = platforms[current + 1][1]
	if dir ~= direction then -- wrong key pressed, add miss
		combo = 0
		misses += 1
		gameplayFrame.MissOverlay.BackgroundTransparency = 0.5
		gameplayFrame.MissNotifier.TextTransparency = 0
		TweenService:Create(gameplayFrame.MissOverlay, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
		TweenService:Create(gameplayFrame.MissNotifier, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
		updateLabels()
		return
	end
	
	local newPos = -getOffset(dir, currentXPos, current + 1)
	local newRot = 90 * (currentXPos + dir)
	TweenService:Create(platformContainer, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Position = newPos}):Play()
	TweenService:Create(gameplayFrame.Main.Player, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Rotation = newRot}):Play()

	local fxFrame = dir == -1 and gameplayFrame.ShiftLeft or gameplayFrame.ShiftRight
	fxFrame.BackgroundTransparency = 0
	TweenService:Create(fxFrame, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()

	currentXPos += dir
	current += 1
	combo += 1
	maxCombo = math.max(maxCombo, combo)
	addPlatform()
	if current - 6 > 0 then
		platforms[current - 6][2]:Destroy()
	end

	gameplayFrame.Combo.Size = UDim2.fromScale(0.5, 0.08)
	TweenService:Create(gameplayFrame.Combo, TweenInfo.new(0.1), {Size = UDim2.fromScale(0.5, 0.05)}):Play()

	updateLabels()
	addKey()
	
	if limit[2] == 2 and current >= (limit[1] and limit[3] or playModes.Stairs[limit[3]][2]) then
		endTime = os.clock()
		PlayService:LeavePlay()
	end
end

function PlayService:UpdateResultsScreen()
	local main = resultsFrame.Main.Main
	local total = current + misses
	local formattedTime = InterfaceService:FormatTime(endTime - startTime)
	main.Results.TimePlayed.Text = formattedTime
	main.Results.KeysPressed.Text = current
	main.Results.Misses.Text = misses
	main.Results.Accuracy.Text = string.format('%.02f%%', 100 * (total == 0 and 1 or current / total))
	main.Results.MPS.Text = string.format('%.1f MPS', current / (endTime - startTime))
	main.Results.PeakMPS.Text = string.format('%.1f MPS', peakMPS)
	
	main.PlayerImageHolder.PlayerImage.Image = InterfaceService:GetPlayerImage(player.UserId)
	
	local playedDate = tostring(DateTime.now():FormatUniversalTime('MMMM DD, YYYY, @ HH:mm UTC', 'en-us'))
	main.PlayedBy.Text = string.format('Played by: %s (@%s)', player.DisplayName, player.Name)
	main.PlayedOn.Text = string.format('Played on: %s', playedDate)
	
	resultsFrame.Navigation.Main.GainedAscentTitle.Text = string.format('+%im total ascent', current)
	resultsFrame.Navigation.Main.GainedPlaytimeTitle.Text = string.format('+%s total playtime', formattedTime)
	
	local t = limit[1] and (limit[2] == 1 and InterfaceService:FormatTime(limit[3]) or string.format('%sm', limit[3]))
	if not limit[1] then
		t = playModes[limit[2] == 1 and 'Timed' or 'Stairs'][limit[3]][1]
	end
	local replayText = string.format('< REPLAY %s', t)
	resultsFrame.Navigation.Main.Replay.Text = replayText
	resultsFrame.Navigation.Main.Replay.LeftUndertext.Text = replayText
	resultsFrame.Navigation.Main.Replay.RightUndertext.Text = replayText
	
	main.PersonalBest.Text = 'Submitting score...'
	local result = submitScoreBridge:InvokeServerAsync({endTime - startTime, current, misses, peakMPS, limit})
	main.PersonalBest.TextColor3 = result[1] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 0, 0)
	main.PersonalBest.Text = result[1] and result[2] or string.format('ERROR: %s', result[2])
end

function PlayService:LeavePlay()
	currentlyPlaying = false
	script.Platform:Clone().Parent = platformContainer

	PlayService:UpdateResultsScreen()
	for frameName, tween in tweens do
		task.delay(0.4 - tween.Delay, function()
			TweenService:Create(gameplayFrame[frameName], TWEEN_INFO_IN, {Position = tween.Leave}):Play()
		end)
	end
	task.wait(1)
	NavigationService:TransitionFrames(gameplayFrame, resultsFrame, UDim2.fromScale(1, 0))
	task.wait(1)
	gameplayFrame.Main.PlatformContainer.Position = UDim2.fromScale(0, 0)
	script.Platform:Clone().Parent = platformContainer
end

return PlayService