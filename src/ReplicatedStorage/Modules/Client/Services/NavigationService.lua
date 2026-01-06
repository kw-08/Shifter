local CENTER = UDim2.fromScale(0.5, 0.5)
local TRANSITION_TIME = 0.5
local DEFAULT_TWEEN_INFO = TweenInfo.new(TRANSITION_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

local TweenService = game:GetService("TweenService")

local NavigationService = {}

-- Simply tweens one frame to a position
function NavigationService:TweenFrame(frame: GuiObject, position: UDim2)
	TweenService:Create(frame, DEFAULT_TWEEN_INFO, {Position = position}):Play()
end

-- Creates a tween transition between two frames, from first to the second
function NavigationService:TransitionFrames(frame1: GuiObject, frame2: GuiObject, diff: UDim2)
	frame2.Position = CENTER + diff
	NavigationService:TweenFrame(frame1, CENTER - diff)
	NavigationService:TweenFrame(frame2, CENTER)
end

return NavigationService