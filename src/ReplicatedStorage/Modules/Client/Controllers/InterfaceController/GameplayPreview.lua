local DEFAULT_POSITION = UDim2.fromScale(0.5, 0.8)
	
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local module = {}

local mainGameplayFrame = nil
local platformContainer = nil
local current = 1
local currentXPos = 0
local xPos = 0
local previousMove = false -- true if left
local repeated = 0 -- number of repeated lefts/rights
local platforms = {} -- entry is true if left

local function createPlatform()
	local clone = script.Platform:Clone()
	Debris:AddItem(clone, 15)
	return clone
end

local function generateDirection()
	return math.random(1, 2) == 1 and -1 or 1
end

local function getOffset(dir : number, xSteps : number, ySteps : number) -- offset 0.2 0.15
	return UDim2.fromScale(dir * 0.2, -0.2 * ySteps) + UDim2.fromScale(0.2 * xSteps)
end

local function addPlatform()
	local dir = generateDirection()
	table.insert(platforms, dir)
	
	local platform = createPlatform()
	local offset = getOffset(dir, xPos, #platforms)
	xPos += dir
	
	platform.Position = DEFAULT_POSITION + offset
	platform.Parent = platformContainer
end

module.Setup = function(previewFrame : Frame)
	mainGameplayFrame = previewFrame.Main.Gameplay
	platformContainer = mainGameplayFrame.PlatformContainer
	
	local previous = createPlatform()
	previous.Position = DEFAULT_POSITION - getOffset(generateDirection(), 0, 1)
	previous.Parent = platformContainer
	
	local first = createPlatform()
	first.Position = DEFAULT_POSITION
	first.Parent = platformContainer
	
	for i = 1, 7 do
		addPlatform()
	end
	
	local keys = 0
	local function addKey()
		keys += 1
		previewFrame.Main.OtherInfo.KeysPerSecond.Text = string.format('%.1f MPS', keys / 3)
		task.delay(3, function()
			keys -= 1
			previewFrame.Main.OtherInfo.KeysPerSecond.Text = string.format('%.1f MPS', keys / 3)
		end)
	end
	
	local function pulseKey(key)
		key.Border.Transparency = 0
		key.Border.Thickness = 2
		key.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
		TweenService:Create(key.Border, TweenInfo.new(0.25), {Transparency = 0.5}):Play()
		TweenService:Create(key.Border, TweenInfo.new(0.25), {Thickness = 1}):Play()
		TweenService:Create(key, TweenInfo.new(0.25), {BackgroundColor3 = Color3.fromRGB(0, 0, 0)}):Play()
	end
	
	task.spawn(function()
		while task.wait(0 * (math.sin(os.clock() * 6) + 1) / 12 + 0.1) do
			local dir = platforms[current]
			local newPos = -getOffset(dir, currentXPos, current)
			local newRot = 90 * (currentXPos + dir)
			TweenService:Create(platformContainer, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {Position = newPos}):Play()
			TweenService:Create(mainGameplayFrame.Player, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {Rotation = newRot}):Play()
			
			local fxFrame = dir == -1 and previewFrame.Main.ShiftLeft or previewFrame.Main.ShiftRight
			fxFrame.BackgroundTransparency = 0
			TweenService:Create(fxFrame, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
			
			currentXPos += dir
			current += 1
			addPlatform()
			
			previewFrame.Main.Combo.Size = UDim2.fromScale(0.5, 0.08)
			TweenService:Create(previewFrame.Main.Combo, TweenInfo.new(0.1), {Size = UDim2.fromScale(0.5, 0.05)}):Play()
			
			previewFrame.Main.Combo.Text = string.format('%ix', current)
			previewFrame.Main.Altitude.Text = string.format('%im', current)
			previewFrame.Main.OtherInfo.MaxCombo.Text = string.format('Max Combo: %ix', current)
			addKey()
			
			repeated += dir == previousMove and 1 or -repeated
			previousMove = dir
			pulseKey(previewFrame.Main.KeyOverlay[string.format('%s%i', dir == -1 and 'Left' or 'Right', repeated % 2 + 1)])
		end
	end)
end

return module