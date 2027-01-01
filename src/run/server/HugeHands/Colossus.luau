--!strict
-- The stone colossus on the real map: its ladder, its guests, the scratching, and a hill that one can bump into while it sits.
-- What it does is decided in Creatures/Huge/Colossus, and HugeService calls this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Colossus = require(script.Parent.Parent.Creatures.Huge.Colossus)
local Common = require(script.Parent.Parent.Creatures.Huge.Common)
local Body = require(script.Parent.Parent.Body)
local Floor = require(script.Parent.Parent.Floor)
local Huge = require(ReplicatedStorage.Run.Huge)
local StateService = require(script.Parent.Parent.Services.StateService)

local Hand = { rules = Colossus, first = 6, took = "HillUp", out = "HillDown", most = 75 }

function Hand.more(map: any): any
	return if map.plan.chicken then { map.plan.chicken } else nil
end

local function left(): number?
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local ends = if state then state:GetAttribute("EndsAt") :: number? else nil
	return if ends then ends - workspace:GetServerTimeNow() else nil
end

local function clear(beast: any)
	if beast.own.hill then
		beast.own.hill:Destroy()
		beast.own.hill = nil
	end
end

-- Round enough to walk around. Every screen draws the real one over it. Whoever stands in there is pushed out first.
local function build(now: any, beast: any, host: any)
	local mind, half = beast.mind, Huge.Stone.half
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and not root.Anchored then
			local x, z = Floor.map(root.Position)
			if Common.far(mind, { x = x, z = z }) < half + 1.5 then
				local spot = Common.landing(now.field, mind.random, mind, half + 3, half + 16) or Common.anywhere(now.field, mind, half + 3)
				if spot then
					local at = host.ground(now, spot.x, spot.z)
					local humanoid = Body.humanoid(player)
					local high = Floor.at(at + Vector3.yAxis * 3) + (if humanoid then humanoid.HipHeight + root.Size.Y / 2 else 3)
					Body.unseat(player.Character :: Model);
					(player.Character :: Model):PivotTo(CFrame.new(at.X, high + 0.1, at.Z) * root.CFrame.Rotation)
				end
			end
		end
	end
	local model = Instance.new("Model")
	model.Name = "HugeHill"
	local at = host.ground(now, mind.x, mind.z)
	for i = 0, 2 do
		local part = Instance.new("Part")
		part.Name, part.Size = "Hill", Vector3.new(half * 1.96, 22, half * 0.82)
		part.CFrame = CFrame.new(at + Vector3.yAxis * 11) * CFrame.Angles(0, i * math.pi / 3, 0)
		part.Anchored, part.Transparency, part.CanTouch, part.CastShadow = true, 1, false, false
		part.Parent = model
	end
	model.Parent = now.map.folder
	beast.own.hill = model
end

function Hand.start(now: any, beast: any, host: any)
	local part, mind, own = beast.part, beast.mind, beast.own
	own.climb = host.button(part, Vector3.new(0, 4, Huge.Stone.half + 1.5), "Climb", "Rope ladder", 0.5, function(player: Player)
		local foot = Colossus.ladder(mind)
		if host.current(now, beast) and host.near(player, foot.x, foot.z, 14) then
			Colossus.climb(mind, player.UserId, left())
		end
	end)
	local up = Vector3.new(0, Huge.Stone.top + 3, 0)
	own.ear = host.button(part, up, "Scratch", "Its ear", 0.6, function(player: Player)
		local hold, clock = host.of(player), workspace:GetServerTimeNow()
		if not host.current(now, beast) or not hold or hold.beast ~= beast or hold.flyAt or clock < (own.scratched or 0) then
			return
		end
		own.scratched = clock + 0.4
		local more = Colossus.scratch(mind, clock)
		if more then
			part:SetAttribute("Knock", clock) -- for the sound
			if more > 0 then
				StateService.Tell(player, "HillEar", more)
			elseif mind.mode == "Walk" then
				StateService.Tell(player, "HillDrowsy")
			end
		end
	end)
	own.down = host.button(part, up, "Climb down", "Ladder", 0, function(player: Player)
		local hold = host.of(player)
		if host.current(now, beast) and hold and hold.beast == beast and not hold.flyAt then
			Colossus.off(mind, player.UserId)
		end
	end, true)
	own.ear.MaxActivationDistance, own.down.MaxActivationDistance = 16, 16
end

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local part, mind, own = beast.part, beast.mind, beast.own
	for i, leg in mind.legs do
		part:SetAttribute("Leg" .. i, host.ground(now, leg.x, leg.z))
	end
	local foot = Colossus.ladder(mind)
	part:SetAttribute("Ladder", host.ground(now, foot.x, foot.z))
	local rises = mind.mode == "Walk"
	own.climb.Parent.WorldPosition = host.ground(now, foot.x, foot.z) + Vector3.yAxis * 4
	-- Both lie in front of whoever sits on the bench: the ear where its head begins, the way down where the ladder ends.
	local up, size = Huge.Stone.top + 2 + (if rises then Huge.Stone.legs else 0), part:GetAttribute("Scale") or 1
	own.ear.Parent.WorldPosition = part.CFrame:PointToWorldSpace(Vector3.new(7.5, up, 4.5) * size)
	own.down.Parent.WorldPosition = part.CFrame:PointToWorldSpace(Vector3.new(0, up, 11) * size)
	local sits = mind.mode == "Still" or mind.mode == "Sleep"
	own.climb.Enabled = sits or mind.mode == "Walk" or mind.mode == "Hand"
	local ride = next(mind.riders) ~= nil
	own.ear.Enabled, own.down.Enabled = ride and mind.mode ~= "Sleep" and not mind.drowsy, ride
	if not changed then
		return
	elseif mind.mode == "Wake" then
		host.around(now, mind.x, mind.z, 60, "HillWakes")
	elseif mind.mode == "Sleep" then
		local at = if mind.side then { x = mind.side.x - mind.side.outX * 12, z = mind.side.z - mind.side.outZ * 12 } else mind
		host.gifts(now, beast, 3, at, if mind.side then 0 else 17, if mind.side then 20 else 28)
		host.reward(now, beast, "HillSleeps")
	end
	if mind.field.open and sits and not own.hill then
		build(now, beast, host)
	elseif not sits and mind.mode ~= "Wake" then
		clear(beast)
	end
end

-- On the bench up there. Their own screen does it smoothly, see HugeBodies.
function Hand.hold(_: any, player: Player, hold: any, clock: number)
	if clock >= hold.placed then
		hold.placed = clock + 0.3
		local mode = hold.beast.mind.mode
		local size = hold.beast.part:GetAttribute("Scale") or 1
		local high = (Huge.Stone.bench + (if mode == "Walk" then Huge.Stone.legs else 0)) * size + 1.7
		local seat = player.UserId % Huge.Stone.seats;
		(player.Character :: Model):PivotTo(hold.beast.part.CFrame * CFrame.new((1.5 - seat) * Huge.Stone.apart * size, high, 1.6 * size) * CFrame.Angles(0, math.pi, 0))
	end
end

function Hand.from(_: any, beast: any): Vector3
	return beast.part.Position + Vector3.yAxis * (Huge.Stone.top + (if beast.mind.mode == "Walk" then Huge.Stone.legs else 0) + 3)
end

function Hand.stop(_: any, beast: any)
	clear(beast)
end

return Hand
