--!strict
-- Small idle motion near the camera: delivery drones on lazy loops, bobbing signs and waving greeter robots.
-- A room sign also steps aside while its own capsule climbs through the space it floats in.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RoomConfig = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("RoomConfig"))

local Client = script.Parent.Parent
local Obey = require(Client:WaitForChild("Obey"))
local Ui = require(Client:WaitForChild("Ui"))

local AmbientController = {}
local RANGE = 190
local ASIDE, LEAN = Vector3.new(23, 2.5, 0), math.rad(-13) -- where a sign waits during a launch, leaning in to watch

local MOVES: { [string]: (CFrame, number, number) -> CFrame } = {
	Hover = function(home, t, phase)
		local a = t * 0.32 + phase
		local at = Vector3.new(9 * math.sin(a), 1.1 * math.sin(t * 1.3 + phase), 4.5 * math.sin(a * 2))
		local ahead = Vector3.new(9 * math.cos(a), 0, 9 * math.cos(a * 2))
		local bank = math.clamp(-math.sin(a) * 9, -9, 9)
		return CFrame.lookAlong(home:PointToWorldSpace(at), -home:VectorToWorldSpace(ahead)) * CFrame.Angles(math.rad(5), 0, math.rad(bank))
	end,
	Sign = function(home, t, phase)
		return home * CFrame.new(0, 0.28 * math.sin(t * 1.1 + phase), 0) * CFrame.Angles(0, 0, math.rad(0.7) * math.sin(t * 0.8 + phase))
	end,
	Wave = function(home, t, phase)
		local hop = math.max(0, math.sin(t * 1.1 + phase)) ^ 8
		return home * CFrame.new(0, 0.45 * hop, 0) * CFrame.Angles(0, math.rad(10) * math.sin(t * 0.5 + phase), math.rad(5) * math.sin(t * 2.6 + phase))
	end,
}

type Mover = { home: CFrame, extra: boolean, move: (CFrame, number, number) -> CFrame, room: string?, side: number, aside: number }

local function roomTag(item: Instance): string?
	for id in RoomConfig.Names do
		if CollectionService:HasTag(item, RoomConfig.tag(id)) then
			return RoomConfig.tag(id)
		end
	end
	return nil
end

function AmbientController.Start()
	local homes: { [PVInstance]: Mover } = {}
	local states = ReplicatedStorage:WaitForChild("RoomState")
	for tag, move in MOVES do
		local function add(item: Instance)
			if item:IsA("PVInstance") then
				local home = item:GetPivot()
				-- outer signs move outwards, so they never cover the next room
				homes[item] = { home = home, extra = tag == "Hover", move = move, room = if tag == "Sign" then roomTag(item) else nil, side = if home.RightVector.X * home.Position.X < 0 then -1 else 1, aside = 0 }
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
	local extras = true -- low graphics park the drones
	Obey.follow({ "Graphics" }, function()
		extras = Obey.look().extras
	end)
	RunService.PreRender:Connect(function(dt)
		local camera = workspace.CurrentCamera
		local still = Ui.calm()
		if not camera then
			return
		end
		local t = workspace:GetServerTimeNow() % 3600
		local wait = ((workspace:GetAttribute("HoverRest") or 0) :: number) > workspace:GetServerTimeNow() -- they all stop and look
		for item, entry in homes do
			local before = entry.aside
			if entry.room then
				local state = states:FindFirstChild(entry.room)
				local goal = if state and state:GetAttribute("State") == "Launching" then 1 else 0
				entry.aside = if math.abs(goal - before) < 0.002 then goal else before + (goal - before) * (1 - math.exp(-3 * dt))
			end
			local moved = entry.aside ~= before
			if moved or (not still and not (wait and entry.extra) and (extras or not entry.extra) and (entry.home.Position - camera.CFrame.Position).Magnitude < RANGE) then
				local pose = if still then entry.home else entry.move(entry.home, t, entry.home.X * 0.7)
				if entry.aside > 0 then
					local a = entry.aside * entry.aside * (3 - 2 * entry.aside)
					pose *= CFrame.new(ASIDE.X * entry.side * a, ASIDE.Y * a, 0) * CFrame.Angles(0, 0, LEAN * entry.side * a)
				end
				item:PivotTo(pose)
			end
		end
	end)
end

return AmbientController
