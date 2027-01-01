--!strict
-- Draws a dark line around every model with the tag "Edged", for the nearest ones only, because the engine has a limit for such lines.
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local EdgeController = {}
local REACH = 110 -- studs from the camera
local STEP = 0.4 -- seconds

local lines: { [Model]: Highlight } = {}

local function most(): number
	return if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 12 else 30
end

local function look()
	local camera = workspace.CurrentCamera
	local near: { { model: Model, away: number } } = {}
	for _, model in if camera then CollectionService:GetTagged("Edged") else {} do
		if model:IsA("Model") and model:IsDescendantOf(workspace) then
			local away = (model:GetPivot().Position - camera.CFrame.Position).Magnitude
			if away < REACH then
				table.insert(near, { model = model, away = away })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.away < b.away
	end)
	local wanted: { [Model]: boolean } = {}
	for i = 1, math.min(#near, most()) do
		wanted[near[i].model] = true
	end
	for model, line in lines do
		if not wanted[model] then
			line:Destroy()
			lines[model] = nil
		end
	end
	for model in wanted do
		if not lines[model] then
			local line = Instance.new("Highlight")
			line.Name, line.FillTransparency, line.OutlineColor, line.DepthMode = "Edge", 1, Color3.fromHex("3B3550"), Enum.HighlightDepthMode.Occluded
			line.Adornee, line.Parent = model, script
			lines[model] = line
		end
	end
end

function EdgeController.Start()
	while true do
		if next(lines) or #CollectionService:GetTagged("Edged") > 0 then
			look()
		end
		task.wait(STEP)
	end
end

return EdgeController
