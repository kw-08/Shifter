local TweenService = game:GetService('TweenService')

local module = {}

local backgroundFrame = nil

local function pulseTriangle(triangle)
	triangle:SetAttribute('PulseOffset', triangle:GetAttribute('PulseOffset') + 1)
	if triangle:GetAttribute('PulseOffset') > 50 then
		triangle.ImageTransparency = 0.75
		TweenService:Create(triangle, TweenInfo.new(0.25), {ImageTransparency = 0.9}):Play()
		
		triangle:SetAttribute('PulseOffset', math.random(-10, 10))
		triangle.Size = triangle:GetAttribute('Size') + UDim2.fromScale(0.05, 0.05)
		TweenService:Create(triangle, TweenInfo.new(0.25), {Size = triangle:GetAttribute('Size')}):Play()
	end
end

module.Setup = function(frame : Frame)
	backgroundFrame = frame
	
	for i, triangle in backgroundFrame.TopTriangles:GetChildren() do
		triangle.ImageTransparency = 0.9
		triangle:SetAttribute('Size', triangle.Size)
		triangle:SetAttribute('PulseOffset', math.random(1, 50))
	end
	for i, triangle in backgroundFrame.BottomTriangles:GetChildren() do
		triangle.ImageTransparency = 0.9
		triangle:SetAttribute('Size', triangle.Size)
		triangle:SetAttribute('PulseOffset', math.random(1, 50))
	end
	
	task.spawn(function()
		while task.wait() do
			for i, triangle in backgroundFrame.TopTriangles:GetChildren() do
				pulseTriangle(triangle)
			end
			for i, triangle in backgroundFrame.BottomTriangles:GetChildren() do
				pulseTriangle(triangle)
			end
		end
	end)
end

return module