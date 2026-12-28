--!strict
-- Small idle motion near the camera: hovering drones, the swinging crate and one confident chicken.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local AmbientController = {}
local RANGE = 170

function AmbientController.Start()
	local homes: { [PVInstance]: CFrame } = {}
	local function track(tag: string)
		local function add(item: Instance)
			-- Room signs hover in place because their screens are separate parts.
			if item:IsA("PVInstance") and not CollectionService:HasTag(item, "RoomScreen") and not item.Name:find("_Sign") then
				homes[item] = item:GetPivot()
			end
		end
		for _, item in CollectionService:GetTagged(tag) do
			add(item)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(item)
			homes[item :: any] = nil
		end)
	end
	track("Hover")
	track("Sway")
	track("Chicken")
	RunService.PreRender:Connect(function()
		local camera = workspace.CurrentCamera
		if GuiService.ReducedMotionEnabled or not camera then
			return
		end
		local t = workspace:GetServerTimeNow() % 3600
		for item, home in homes do
			if (home.Position - camera.CFrame.Position).Magnitude > RANGE then
				continue
			end
			local phase = home.X * 0.7
			if CollectionService:HasTag(item, "Sway") then
				local rope = CFrame.new(0, 21, 0)
				item:PivotTo(home * rope * CFrame.Angles(math.rad(2.2) * math.sin(t * 0.7), 0, math.rad(3) * math.sin(t * 0.55)) * rope:Inverse())
			elseif CollectionService:HasTag(item, "Chicken") then
				local walk = t * 0.35
				local at = Vector3.new(5 * math.sin(walk), 0.16 * math.abs(math.sin(t * 7)), 4 * math.sin(walk * 2))
				local ahead = Vector3.new(5 * math.cos(walk), 0, 8 * math.cos(walk * 2))
				item:PivotTo(CFrame.lookAlong(home.Position + at, -ahead) * CFrame.Angles(0, 0, math.rad(5) * math.sin(t * 7)))
			else
				item:PivotTo(home * CFrame.new(1.6 * math.sin(t * 0.6 + phase), 0.7 * math.sin(t * 1.3 + phase), 0) * CFrame.Angles(0, math.rad(12) * math.sin(t * 0.5 + phase), math.rad(-5) * math.cos(t * 0.6 + phase)))
			end
		end
	end)
end

return AmbientController
