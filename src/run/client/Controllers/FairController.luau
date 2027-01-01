--!strict
-- The rides of the circus never stop: the big wheel turns with its gondolas upright, and the carousel goes round at the speed of the floor
-- people stand on, see server/Carousel. In the volcano the bit of the drill and the wheels of the pumps turn, on the
-- moon the dish of the radar. Only looks, the server never asks for any of it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Places = require(ReplicatedStorage.Run.Places)

local FairController = {}

type Moved = { part: BasePart, at: CFrame, centre: CFrame, kind: string, hub: CFrame? }

local TURNS = { BigWheelRim = true, WheelGondola = true, CarouselRide = true, DrillBit = true, PumpWheel = true, Dish = true } :: { [string]: boolean }
local OWN = { DrillBit = Vector3.new(0, 1.4, 0), PumpWheel = Vector3.new(0, 0, 0.7), Dish = Vector3.new(0, 0.25, 0) } :: { [string]: Vector3 } -- around their own middle, radians a second
local HOMES = { Circus = true, Volcano = true, Moon = true } :: { [string]: boolean }
local WHEEL = 0.09 -- turns of the big wheel, in radians a second

local map: Instance? = nil
local moved: { Moved } = {}
local hubs: { [Instance]: CFrame } = {}
local link: RBXScriptConnection? = nil

local function meet(item: Instance)
	if not item:IsA("BasePart") or not TURNS[item.Name] or not item.Parent then
		return
	end
	local centre = item:GetAttribute("Centre") :: Vector3?
	local at = item.CFrame * CFrame.new(-(centre or Vector3.zero))
	if item.Name == "BigWheelRim" then
		hubs[item.Parent] = at
	end
	table.insert(moved, { part = item, at = at, centre = CFrame.new(centre or Vector3.zero), kind = item.Name })
end

local function turn(t: number)
	local spin = Places.List.Circus.spin
	for i = #moved, 1, -1 do
		local one = moved[i]
		if not one.part.Parent or not one.part.Anchored then
			table.remove(moved, i) -- it broke
		elseif OWN[one.kind] then
			local by = OWN[one.kind] * t
			one.part.CFrame = one.at * one.centre * CFrame.Angles(0, by.Y % (math.pi * 2), by.Z % (math.pi * 2))
		elseif one.kind == "CarouselRide" then
			one.part.CFrame = one.at * CFrame.Angles(0, t * spin % (math.pi * 2), 0) * one.centre
		else
			local hub = hubs[one.part.Parent]
			if hub then
				local angle = t * WHEEL % (math.pi * 2)
				local round = hub * CFrame.Angles(0, 0, angle)
				if one.kind == "BigWheelRim" then
					one.part.CFrame = round * one.centre
				else
					local arm = hub:PointToObjectSpace(one.at.Position)
					one.part.CFrame = one.at.Rotation + round:PointToWorldSpace(arm)
					one.part.CFrame *= one.centre
				end
			end
		end
	end
end

local function leave()
	if link then
		link:Disconnect()
		link = nil
	end
	map = nil
	table.clear(moved)
	table.clear(hubs)
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map or not HOMES[tostring(new:GetAttribute("Place"))] or not new:GetAttribute("Open") then
		return
	end
	leave()
	map = new
	link = new.DescendantAdded:Connect(meet)
	for _, item in new:GetDescendants() do
		meet(item)
	end
end

function FairController.Start()
	Workspace.ChildAdded:Connect(enter)
	Workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	local now = Workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	RunService.PreRender:Connect(function()
		if map then
			turn(Workspace:GetServerTimeNow())
		end
	end)
end

return FairController
