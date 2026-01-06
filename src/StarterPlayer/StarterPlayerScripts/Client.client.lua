local replicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local modules = replicatedStorage:WaitForChild("Modules")

local controllers = modules.Client.Controllers

function loadModules(folder : Folder)
	for i, module in folder:GetChildren() do
		if not module:IsA("ModuleScript") then continue end

		local success, result = pcall(require, module)
		if not success then
			warn("Module loader failed to load:", module.Name, result)
		end
	end
end

repeat task.wait() until game:IsLoaded()
repeat task.wait() until game.Players.LocalPlayer:GetAttribute('Loaded')

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
for i, screenGui : ScreenGui in StarterGui:GetChildren() do
	screenGui:Clone().Parent = game.Players.LocalPlayer.PlayerGui
end
loadModules(controllers)