local ServerStorage = game:GetService("ServerStorage")
local modules = ServerStorage:WaitForChild("ServerModules")

local handlers = modules.Handlers

function loadModules(folder : Folder)
	for i, module in folder:GetChildren() do
		if not module:IsA("ModuleScript") then continue end

		local success, result = pcall(require, module)
		if not success then
			warn("[SCRIPT ERROR] Module loader failed to load:", module.Name, result)
		end
	end
end

loadModules(handlers)