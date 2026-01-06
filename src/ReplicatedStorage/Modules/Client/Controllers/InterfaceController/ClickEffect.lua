local InputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local constants = require(game:GetService('ReplicatedStorage').Modules.Shared.Constants)

local module = {}
local main = nil
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Circular)

local colors = {
	constants.PRIMARY_COLOR,
	constants.SECONDARY_COLOR,
	constants.WHITE,
}

module.Setup = function(screenUI: ScreenGui)
	main = screenUI
end

InputService.InputBegan:Connect(function(input : InputObject, gpe : boolean)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local inputPos = InputService:GetMouseLocation()
	local pos = Vector2.new(inputPos.X, inputPos.Y)
	pos = UDim2.fromOffset(pos.X, pos.Y)

	local clone = script.ClickCircle:Clone()
	clone.Parent = main
	clone.Position = pos

	TweenService:Create(clone, tweenInfo, {Size = UDim2.fromOffset(100, 100)}):Play()
	task.delay(0.1, function()
		TweenService:Create(clone.UIStroke, tweenInfo, {Transparency = 1}):Play()
	end)

	for i = 1, math.random(3, 6) do
		local pulse = script.ClickPulse:Clone()
		local angle = math.rad(math.random(0, 360))
		local x = math.cos(angle)
		local y = math.sin(angle)
		local offset = UDim2.fromOffset(x * math.random(25, 100), y * math.random(25, 100))

		pulse.Rotation = math.random(0, 360)
		pulse.Position = UDim2.fromScale(0.5, 0.5)
		pulse.Size = UDim2.fromOffset(math.random(5, 20), math.random(5, 20))
		pulse.ImageColor3 = colors[math.random(1, #colors)]
		pulse.Parent = clone
		TweenService:Create(pulse, tweenInfo, {Position = pulse.Position + offset}):Play()
		task.delay(0.1, function()
			TweenService:Create(pulse, tweenInfo, {ImageTransparency = 1}):Play()
		end)
		task.delay(0.15, function()
			TweenService:Create(pulse, tweenInfo, {Size = UDim2.fromScale(0, 0)}):Play()
		end)
	end

	Debris:AddItem(clone, 2)
end)

return module