local ReplicatedStorage = game:GetService('ReplicatedStorage')
local MarketService = game:GetService('MarketplaceService')
local TweenService = game:GetService('TweenService')
local Players = game:GetService('Players')

local localPlayer = Players.LocalPlayer
local module = {}

-- Returns a new instance of type <code>instanceType</code> named <code>name</code> parented to <code>parent</code>
module.Create = function(instanceType : string, name : string, parent : Object, value : any)
	local ins = Instance.new(instanceType)
	ins.Name = name
	if value then
		ins.Value = value
	end
	ins.Parent = parent

	return ins
end

-- Rounds number <code>number</code> to <code>digits</code> extra decimal digits, or rounds to integer if unspecified
module.Round = function(number : number, digits : number)
	digits = digits or 0

	return math.round(number * 10 ^ digits) / (10 ^ digits)
end

-- Returns a string from number <code>number</code> with commas in the number
module.AddCommas = function(number : number)
	number = tostring(number)
	return #number % 3 == 0 and number:reverse():gsub('(%d%d%d)', '%1,'):reverse():sub(2) or number:reverse():gsub('(%d%d%d)', '%1,'):reverse()
end

-- A list of suffixes to shorten numbers
module.Suffixes = {'K', 'M', 'B', 'T', 'Qd', 'Qn', 'Sx', 'Sp', 'Oc', 'No', 'De', 'Und', 'DDe', 'TDc', 'QdDc', 'QnDc'}

-- Appends a suffix to a number <code>number</code> with optional prefix <code>prefix</code>
module.FormatNumber = function(int : number, prefix : string, isSuffix : boolean)
	local isNegative = int < 0
	local result
	int = math.round(math.abs(int))
	
	if int < 1000 then
		if isSuffix then
			result = string.format('%.0f%s', int, prefix)
		else
			result = (prefix or '') .. string.format('%.0f', int)
		end
		return (isNegative and '-' or '') .. result
	end

	local floorLog10 = math.floor(math.log10(int))
	local suffixNum = math.floor(floorLog10 / 3)
	local places = 2 - floorLog10 % 3
	local num = math.floor(int / (1000 ^ suffixNum) * 10 ^ places) / (10 ^ places)
	
	local result
	if isSuffix then
		result = string.format(string.format('%%.%if%%s%%s', places), num, module.Suffixes[suffixNum], prefix or '')
	else
		result = string.format(string.format('%%s%%.%if%%s', places), prefix or '', num, module.Suffixes[suffixNum])
	end
	
	return (isNegative and '-' or '') .. result
end

-- Attempts to add a value <code>value</code> to attribute <code>attribute</code> of Object <code>object</code>
module.IncrementAttribute = function(object : Object, attribute : string, increment : number)
	if not object:GetAttribute(attribute) then return end
	object:SetAttribute(attribute, object:GetAttribute(attribute) + increment)
end

-- Attempts to clamp an attribute <code>attribute</code> of Object <code>object</code> between numbers <code>min</code> and <code>max</code>
module.ClampAttribute = function(object : Object, attribute : string, min : number, max : number)
	if not object:GetAttribute(attribute) then return end
	local newVal = max and math.clamp(object:GetAttribute(attribute), min, max) or math.max(object:GetAttribute(attribute), min)
	object:SetAttribute(attribute, newVal)
end

-- Attempts to increment an object's attribute and then clamp it between min and max
module.ClampIncrementAttribute = function(object : Object, attribute : string, increment : number, min : number, max : number)
	if not object:GetAttribute(attribute) then return end
	module.IncrementAttribute(object, attribute, increment)
	module.ClampAttribute(object, attribute, min, max)
end

-- Sets the collision groups of Model <code>model</code>'s parts to <code>collisionGroup</code>
module.SetCollision = function(model : Model, collisionGroup : string)
	for i, part : BasePart in model:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end
		part.CollisionGroup = collisionGroup
	end
end

module.IsWeekend = function()
	local day = os.date('!*t').wday
	return day == 1 or day == 7
end

module.ConvertToTime = function(t : number)
	return string.format('%.02i:%.02i', t / 60, t % 60)
end

module.Notify = function(text : string, duration : number)
	local frame = localPlayer.PlayerGui:WaitForChild('Main'):WaitForChild('Notifier').Container
	local clone = frame.UIListLayout.NotifierText:Clone()
	clone.Text = text
	clone.TextTransparency = 1
	clone.UIStroke.Transparency = 1

	clone.Parent = frame

	TweenService:Create(clone, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
	TweenService:Create(clone.UIStroke, TweenInfo.new(0.3), {Transparency = 0}):Play()

	task.delay(duration, function()
		TweenService:Create(clone, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
		TweenService:Create(clone.UIStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
		task.wait(1)
		clone:Destroy()
	end)
end

module.GetProductPriceText = function(id : number)
	local price = MarketService:GetProductInfo(id, Enum.InfoType.Product).PriceInRobux
	return string.format('%s%i', utf8.char(0xE002), price)
end

module.GetGamepassPriceText = function(id : number)
	local price = MarketService:GetProductInfo(id, Enum.InfoType.GamePass).PriceInRobux
	return string.format('%s%i', utf8.char(0xE002), price)
end

module.GetUserIdImage = function(id : number)
	return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
end

return module