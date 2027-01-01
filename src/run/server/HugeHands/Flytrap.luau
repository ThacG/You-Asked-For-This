--!strict
-- The hungry plant on the real map: one part for every piece of its vines, which is all that clients need to draw it, a button on every
-- flower, and whoever dangles from one. What it does is decided in Creatures/Huge/Flytrap, and HugeService calls this.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = require(script.Parent.Parent.Creatures.Huge.Common)
local Body = require(script.Parent.Parent.Body)
local Floor = require(script.Parent.Parent.Floor)
local Flytrap = require(script.Parent.Parent.Creatures.Huge.Flytrap)
local Huge = require(ReplicatedStorage.Run.Huge)
local StateService = require(script.Parent.Parent.Services.StateService)

local Hand = { rules = Flytrap, first = 7, took = "PlantTook", out = "PlantOut", most = 12 }

function Hand.more(map: any): any
	return if map.plan.chicken then { map.plan.chicken } else nil
end

local function left(): number?
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local ends = if state then state:GetAttribute("EndsAt") :: number? else nil
	return if ends then ends - workspace:GetServerTimeNow() else nil
end

local function spot(mind: any): Common.Point -- where its mouth is for the crew
	local side = mind.side
	return if side then { x = side.x - side.outX * 8, z = side.z - side.outZ * 8 } else mind
end

function Hand.start(_: any, beast: any)
	beast.own.vines = {} :: { [number]: any }
end

local function plant(now: any, beast: any, vine: any, host: any): any
	local mind = beast.mind
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "HugeVine", Vector3.one, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.CFrame = CFrame.new(host.ground(now, vine.x, vine.z))
	part:SetAttribute("Index", beast.index)
	part:SetAttribute("Vine", vine.id)
	part:SetAttribute("From", host.ground(now, vine.fromX, vine.fromZ))
	part:SetAttribute("Grown", vine.rest - (if vine.rest > 1.5 then 1.5 else 0))
	part:SetAttribute("Flower", vine.flower)
	local prompt: ProximityPrompt? = nil
	if vine.flower then
		prompt = host.button(part, Vector3.new(0, 3, 0), "Close", "Flower", 0.5, function(player: Player)
			if not host.current(now, beast) or not host.near(player, vine.x, vine.z, 12) then
				return
			end
			local count = Flytrap.cover(mind, workspace:GetServerTimeNow(), vine.id)
			if count and mind.mode ~= "Droop" then
				StateService.Tell(player, "PlantShut", math.max(1, Huge.Plant.need - count))
			end
		end)
		;(prompt :: ProximityPrompt).MaxActivationDistance = 9
	end
	part.Parent = now.map.folder
	return { part = part, prompt = prompt }
end

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local mind, clock, seen = beast.mind, workspace:GetServerTimeNow(), {}
	local own = beast.own.vines
	for _, vine in mind.vines do
		local one = own[vine.id]
		if not one then
			one = plant(now, beast, vine, host)
			own[vine.id] = one
		end
		seen[vine.id] = true
		if vine.flower then
			one.part:SetAttribute("Awake", vine.open)
			one.part:SetAttribute("Holds", vine.holds ~= nil)
			one.prompt.Enabled = mind.mode ~= "Droop" and clock >= vine.asleep
			if vine.open then
				host.around(now, vine.x, vine.z, Flytrap.See, "PlantWakes")
			end
		end
	end
	for id, one in own do
		if not seen[id] then
			one.part:Destroy()
			own[id] = nil
		end
	end
	beast.part:SetAttribute("Look", host.way(mind.look))
	if changed and mind.mode == "Droop" then
		host.gifts(now, beast, 3, spot(mind), if mind.side then 0 else 9, if mind.side then 20 else 24)
		host.reward(now, beast, "PlantSleeps")
	end
end

-- A vine got hold of somebody, see CurseService.Struck.
function Hand.grab(now: any, player: Player, _: string, host: any)
	local root = Body.root(player)
	if not root then
		return
	end
	local x, z = Floor.map(root.Position)
	for _, beast in now.beasts do
		local vine = Flytrap.grab(beast.mind, workspace:GetServerTimeNow(), player.UserId, x, z, left())
		if vine then
			player:SetAttribute("HugeVine", vine.id)
			if not host.take(now, player, beast) then
				vine.holds = nil
				player:SetAttribute("HugeVine", nil)
			end
			return
		end
	end
end

local function hook(beast: any, player: Player): Vector3?
	local one = beast.own.vines[player:GetAttribute("HugeVine") :: number]
	return if one and one.part.Parent then one.part.Position + Vector3.yAxis * Huge.Plant.hang else nil
end

-- Their own screen does it smoothly, see HugeBodies.
function Hand.hold(_: any, player: Player, hold: any, clock: number)
	local at = hook(hold.beast, player)
	if at and clock >= hold.placed then
		hold.placed = clock + 0.5;
		(player.Character :: Model):PivotTo(CFrame.new(at) * hold.back.Rotation)
	end
end

function Hand.wriggle(_: any, player: Player, hold: any)
	hold.kicks = (hold.kicks or 0) + 1
	if hold.kicks >= Flytrap.Kicks then
		Flytrap.free(hold.beast.mind, workspace:GetServerTimeNow(), player.UserId)
	end
end

function Hand.from(_: any, beast: any, player: Player): Vector3
	return hook(beast, player) or beast.part.Position + Vector3.yAxis * Huge.Plant.hang
end

function Hand.stop(_: any, beast: any)
	for _, one in beast.own.vines do
		one.part:Destroy()
	end
	beast.own.vines = {}
end

return Hand
