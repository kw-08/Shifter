local TweenService = game:GetService("TweenService")
local Players = game:GetService('Players')

local InterfaceService = {}

function InterfaceService:AddCommas(number)
	return tostring(number):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

function InterfaceService:FormatTime(seconds)
	local minutes = seconds % 3600 / 60
	local seconds = seconds % 60
	
	return string.format('%.01i:%.02i.%.03i', minutes, seconds, math.round(1000 * (seconds % 1)))
end

function InterfaceService:FormatPlaytime(seconds)
	local days = seconds / 86400
	local hours = seconds % 86400 / 3600
	local minutes = seconds % 3600 / 60
	local seconds = seconds % 60
	
	if days >= 1 then
		return string.format('%id %ih %im %is', days, hours, minutes, seconds)
	elseif hours >= 1 then
		return string.format('%ih %im %is', hours, minutes, seconds)
	else
		return string.format('%im %is', minutes, seconds)
	end
end

function InterfaceService:GetPlayerImage(id: number)
	return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
end

function InterfaceService:SetupButtonHoverOutline(object: GuiObject, fadeTime: number)
	fadeTime = fadeTime or 0.2

	local stroke = object.Border
	local thickness = stroke.Thickness

	object.MouseEnter:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(fadeTime), {Transparency = 0}):Play()
	end)

	object.MouseLeave:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(fadeTime), {Transparency = 0.5}):Play()
	end)

	object.MouseButton1Down:Connect(function()
		stroke.Thickness = thickness + 2
		TweenService:Create(stroke, TweenInfo.new(fadeTime), {Thickness = thickness}):Play()
	end)

	object.MouseButton2Down:Connect(function()
		stroke.Thickness = thickness + 2
		TweenService:Create(stroke, TweenInfo.new(fadeTime), {Thickness = thickness}):Play()
	end)
end

function InterfaceService:ToggleButton(button: GuiObject, toggle: boolean)
	local color = toggle and Color3.fromRGB(125, 125, 125) or Color3.fromRGB(0, 0, 0)
	TweenService:Create(button, TweenInfo.new(0.1), {BackgroundColor3 = color}):Play()
end

function InterfaceService:SetupTextButtonTween(button: TextButton)
	local left = button.LeftUndertext
	local right = button.RightUndertext
	
	local enterTween1 = TweenService:Create(left, TweenInfo.new(0.25), {TextTransparency = 1})
	local enterTween2 = TweenService:Create(right, TweenInfo.new(0.25), {TextTransparency = 1})
	local leaveTween1 = TweenService:Create(left, TweenInfo.new(0.25), {TextTransparency = 0})
	local leaveTween2 = TweenService:Create(right, TweenInfo.new(0.25), {TextTransparency = 0})
	local clickTween = TweenService:Create(button, TweenInfo.new(0.25), {})

	button:GetPropertyChangedSignal("GuiState"):Connect(function()
		local state = button.GuiState
		if clickTween.PlaybackState == Enum.PlaybackState.Playing then
			clickTween.Completed:Wait()
		end

		if button.GuiState == Enum.GuiState.Idle then
			leaveTween1:Play()
			leaveTween2:Play()
		else
			--module.PlaySFX("Hover")
			enterTween1:Play()
			enterTween2:Play()
		end
		if state == Enum.GuiState.Press then
			--module.PlaySFX("Click")
			clickTween:Play()
			clickTween.Completed:Wait()
			if button.GuiState == Enum.GuiState.Idle then
				leaveTween1:Play()
				leaveTween2:Play()
			else
				--module.PlaySFX("Hover")
				enterTween1:Play()
				enterTween2:Play()
			end
		end
	end)
end

function InterfaceService:SetupUnderlineText(button: TextButton, anchor: Vector2, fadeTime: number)
	anchor = anchor or Vector2.new(0.5, 0.5)
	fadeTime = fadeTime or 0.2

	local font = button.FontFace
	local underline = script.Underline:Clone()
	underline.AnchorPoint = anchor
	underline.Position = UDim2.fromScale(anchor.X, 1)
	underline.Parent = button

	button.MouseEnter:Connect(function()
		TweenService:Create(underline, TweenInfo.new(fadeTime), {Size = UDim2.fromOffset(button.TextBounds.X, 2)}):Play()
	end)

	button.MouseLeave:Connect(function()
		TweenService:Create(underline, TweenInfo.new(fadeTime), {Size = UDim2.fromOffset(0, 2)}):Play()
	end)
end

return InterfaceService