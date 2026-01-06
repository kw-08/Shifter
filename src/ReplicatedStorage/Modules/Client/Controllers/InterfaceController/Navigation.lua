local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService = game:GetService('TweenService')
local Players = game:GetService('Players')

local modules = ReplicatedStorage.Modules
local InterfaceService = require(modules.Client.Services.InterfaceService)
local NavigationService = require(modules.Client.Services.NavigationService)

local screen = nil
local module = {}

module.Setup = function(mainScreen: ScreenGui)
	screen = mainScreen
	local main = mainScreen.TitleFrames.Main
	
	local playButton = main.Main.Play
	local settingsButton = main.Main.Settings
	local playReturn = mainScreen.PlayFrame.Main.Main.Return
	local resultsReturn = mainScreen.ResultsFrame.Navigation.Main.Return
	
	InterfaceService:SetupTextButtonTween(playButton)
	InterfaceService:SetupUnderlineText(playButton)
	
	InterfaceService:SetupTextButtonTween(settingsButton)
	InterfaceService:SetupUnderlineText(settingsButton)
	
	playButton.MouseButton1Down:Connect(function()
		NavigationService:TransitionFrames(main.Parent, mainScreen.PlayFrame, UDim2.fromScale(1, 0))
		NavigationService:TransitionFrames(main.Parent, mainScreen.Gameplay, UDim2.fromScale(1, 0))
	end)

	InterfaceService:SetupTextButtonTween(playReturn)
	InterfaceService:SetupUnderlineText(playReturn)

	playReturn.MouseButton1Down:Connect(function()
		NavigationService:TransitionFrames(mainScreen.PlayFrame, main.Parent, UDim2.fromScale(-1, 0))
		NavigationService:TransitionFrames(mainScreen.Gameplay, main.Parent, UDim2.fromScale(-1, 0))
	end)

	InterfaceService:SetupTextButtonTween(resultsReturn)
	InterfaceService:SetupUnderlineText(resultsReturn)

	resultsReturn.MouseButton1Down:Connect(function()
		NavigationService:TransitionFrames(mainScreen.ResultsFrame, main.Parent, UDim2.fromScale(1, 0))
	end)
end

return module