--!strict
-- What the tornado does to the world: it draws loose things and creatures in, carries whatever gets too close round and round, flings it
-- away, and breaks what is on its way. Players are drawn in by their own screens, see StormController, but only this service takes them.
-- Who, where to and how much is decided by Creatures/Whirl. The way through the air is in Whirling, the numbers are in Kinds.Whirl.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local Whirling = require(ReplicatedStorage.Run.Whirling)

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Whirl = require(script.Parent.Parent.Creatures.Whirl)

local StormService = {}

StormService.Drop = nil :: ((Player) -> ())? -- set by ContractService: lets go of the target or a colleague
StormService.Hurt = nil :: ((Player, number) -> ())? -- set by ContractService: a landing, and how much it costs before the depth

type Storm = { model: Model, mind: any, shape: Whirling.Shape, lands: number, told: boolean, rips: Whirl.Rips, took: { string }, knockAt: number, drawn: { { id: number, x: number, z: number, y: number } } }
type Flight = { paused: boolean?,
	what: "Player" | "Loot" | "Prey" | "Beast", storm: Storm, starts: number, seed: number, from: Vector3, to: Vector3, spot: Grid.Point, release: Vector3?,
	turn: CFrame, animal: any, root: BasePart?, landed: number?, -- landed: they lie there already, and the next moment they may walk again
}

local map: any
local floor: Grid.Floor? -- where a person can stand
local storms: { [any]: Storm } = {} -- by the hunter's mind
local flights: { [any]: Flight } = {} -- by player, item or animal
local again: { [any]: number } = {} -- when it may take the same one again
local looked, drew, seeds = 0, 0, 0
local STAND = 0.15 -- the new place has to reach their own screen before they are let go, or they would snap back

local function busy(player: Player, root: BasePart): boolean
	for _, name in { "Sheltered", "Passage", "Flight", "Hidden", "Bubble", "Swallowed", "Frozen", "Detention", "Pawed", "Turtle", "Pillowed", "Ride" } do
		if player:GetAttribute(name) then
			return true
		end
	end
	return root.Anchored or root:FindFirstChild("Carried") ~= nil
end

function StormService.Flying(player: Player): boolean
	return flights[player] ~= nil
end

-- The foot of the funnel.
local function eye(storm: Storm): Vector3
	local body = storm.model.PrimaryPart
	return if body then body.Position - Vector3.yAxis * 1.5 else Vector3.zero
end

local function ground(spot: Grid.Point): Vector3
	local at = map.place(Vector3.new(spot.x, 0, spot.z)).Position
	return Vector3.new(at.X, Floor.at(at + Vector3.yAxis * 3), at.Z)
end

-- From the air to the map, on the storey the storm is on. Floor.map would take somebody high up for a guest of the floor above.
local function under(storm: Storm, at: Vector3): (number, number)
	local flat = CapsuleService.Threshold:PointToObjectSpace(at)
	return -flat.X, flat.Z + Grid.Storey(storm.mind.z) * 400
end

local function lift(flight: Flight, at: Vector3)
	local x, z = under(flight.storm, at)
	CreatureService.Lift(flight.animal, x, z, math.max(0, at.Y - ground({ x = x, z = z }).Y))
end

-- What it carries shows in what flies around it: the last few colours.
local function took(storm: Storm, color: string)
	table.insert(storm.took, 1, color)
	storm.took[9] = nil
	storm.model:SetAttribute("Took", table.concat(storm.took, ","))
end

local function start(storm: Storm, key: any, what: any, from: Vector3, to: Vector3, spot: Grid.Point, now: number, more: { [string]: any }): Flight
	seeds += 1
	local flight: Flight = { what = what, storm = storm, starts = now, seed = seeds % 12, from = from, to = to, spot = spot, turn = CFrame.identity }
	for name, value in more do
		(flight :: any)[name] = value
	end
	flights[key] = flight
	return flight
end

-- They stand again. early: it all ends, so they stay where they were taken.
local function free(player: Player, flight: Flight)
	flights[player] = nil
	again[player] = workspace:GetServerTimeNow() + Kinds.Whirl.safe
	for _, name in { "Whirled", "WhirlFrom", "WhirlTo", "WhirlSeed", "WhirlBy" } do
		player:SetAttribute(name, nil)
	end
	local root = flight.root
	if root and root.Parent then -- also of somebody who went down up there
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function finish(key: any, flight: Flight, now: number)
	if flight.what == "Player" then
		local player = key :: Player
		if flight.landed then
			if now >= flight.landed + STAND then
				free(player, flight)
			end
			return
		end
		flight.landed = now
		;(player.Character :: Model):PivotTo(CFrame.new(flight.to) * flight.turn)
		if StormService.Hurt then
			StormService.Hurt(player, Kinds.Whirl.hurts)
		end
		StateService.Tell(player, "SetDown")
		return
	end
	flights[key] = nil
	again[key] = now + Kinds.Whirl.safe
	if flight.what == "Loot" then
		StorageService.Return(key, flight.to)
	elseif flight.what == "Prey" then
		CreatureService.Lift(flight.animal, flight.spot.x, flight.spot.z, 0)
		CreatureService.Move(flight.spot.x, flight.spot.z)
	else
		CreatureService.Lift(flight.animal, flight.spot.x, flight.spot.z, 0)
		CreatureService.Dunk(flight.animal, flight.spot.x, flight.spot.z, Kinds.Whirl.dizzy)
	end
end

-- Every frame, only while something is in the air. Players are drawn by the screens, so here only their end counts.
local Stop = require(script.Parent.Parent.LunchClock)
Stop.watch(function(inside)
	local caught = {}
	for key, flight in flights do
		local at = if flight.what == "Loot" then StorageService.At(key)
			elseif flight.root then flight.root.Position
			elseif flight.animal then flight.animal.model:GetPivot().Position else nil
		if at and inside(at) then
			flight.paused = true
			table.insert(caught, flight)
		end
	end
	return function(dt)
		for _, flight in caught do
			flight.paused = nil
			flight.starts += dt
			if flight.landed then flight.landed += dt end
		end
	end
end)

local function fly()
	local now = workspace:GetServerTimeNow()
	for key, flight in flights do
		if flight.paused then continue end
		local since = now - flight.starts
		if flight.what == "Player" and (not Body.root(key) or not key.Parent) then
			free(key, flight)
		elseif flight.what == "Prey" and CreatureService.Prey() ~= flight.animal then -- somebody caught it, high up or not
			flights[key] = nil
			flight.animal.mind.over = 0
		elseif since >= Whirling.Lasts then
			finish(key, flight, now)
		elseif flight.what ~= "Player" then
			local at = Whirling.at(flight.storm.shape, flight.from, eye(flight.storm), flight.to, since, flight.seed, flight.release)
			if since >= Whirling.Circles and not flight.release then
				flight.release = at
			end
			if flight.what == "Loot" then
				StorageService.Float(key, at)
			else
				lift(flight, at)
			end
		end
	end
end

local function rests(key: any, now: number): boolean -- it flew a moment ago, or is still at it
	return flights[key] ~= nil or now < (again[key] or 0)
end

local function blows(storm: Storm, now: number): boolean
	return not storm.model:GetAttribute("LunchBy") and floor ~= nil and now >= storm.lands and storm.model.Parent ~= nil and not storm.model:GetAttribute("DownUntil")
end

local function count(what: string): number
	local n = 0
	for _, flight in flights do
		n += if flight.what == what then 1 else 0
	end
	return n
end

local function take(storm: Storm, player: Player, root: BasePart, humanoid: Humanoid, spot: Grid.Point, now: number)
	if StormService.Drop then -- nobody flies with the thing to catch or a colleague
		StormService.Drop(player)
	end
	local held = StorageService.Held(player)
	if held and RunConfig.Loot[held.kind] and RunConfig.Loot[held.kind].heavy then
		StorageService.Lose(player.UserId, root.CFrame, held.slot)
	end
	Body.unseat(player.Character :: Model)
	local to = ground(spot) + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2)
	local flight = start(storm, player, "Player", root.Position, to, spot, now, { root = root, turn = root.CFrame.Rotation })
	root.AssemblyLinearVelocity = Vector3.zero
	root.Anchored = true
	player:SetAttribute("WhirlFrom", root.Position)
	player:SetAttribute("WhirlTo", CFrame.new(to) * flight.turn)
	player:SetAttribute("WhirlSeed", flight.seed)
	player:SetAttribute("WhirlBy", storm.model:GetAttribute("Storm"))
	player:SetAttribute("Whirled", now + Whirling.Lasts) -- last, because screens wait for it
	StateService.Tell(player, "Whirled")
end

-- Is it within this distance, on the same floor, and is nothing solid in between?
local function reaches(storm: Storm, x: number, z: number, far: number): boolean
	local mind = storm.mind
	local away = math.sqrt((x - mind.x) ^ 2 + (z - mind.z) ^ 2)
	return away < far and Whirl.takes({ x = x, z = z }) and (away < 3 or Grid.sees(floor :: Grid.Floor, mind, { x = x, z = z }))
end

local function players(storm: Storm, now: number)
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.exposed(player), Body.humanoid(player)
		if not root or not humanoid or player:GetAttribute("LunchBy") or rests(player, now) or humanoid.SeatPart or busy(player, root) or CapsuleService.Home(root.Position) then
			continue
		end
		local x, z = CreatureService.Map(root.Position)
		if reaches(storm, x, z, storm.shape.core) then
			local spot = Whirl.land(floor :: Grid.Floor, { x = x, z = z }, storm.mind.random, storm.shape.small)
			if spot then
				take(storm, player, root, humanoid, spot, now)
			end
		end
	end
end

local function loot(storm: Storm, now: number)
	local shape = storm.shape
	local flying = count("Loot")
	table.clear(storm.drawn)
	for _, lying in StorageService.Lying() do -- heavy things too: that is what the taxi is for
		if rests(lying.id, now) or StorageService.Weight(lying.id) then
			continue
		end
		local x, z = CreatureService.Map(lying.position)
		if lying.position.Y - Floor.at(lying.position) > 6 or not reaches(storm, x, z, shape.pull) then -- not from an upper floor
			continue
		end
		if math.sqrt((x - storm.mind.x) ^ 2 + (z - storm.mind.z) ^ 2) < shape.core then
			local spot = if flying < Kinds.Whirl.things then Whirl.land(floor :: Grid.Floor, { x = x, z = z }, storm.mind.random, shape.small) else nil
			if spot then
				flying += 1
				start(storm, lying.id, "Loot", lying.position, ground(spot), spot, now, {})
				took(storm, "F5C451")
			end
		elseif #storm.drawn < 12 then
			table.insert(storm.drawn, { id = lying.id, x = x, z = z, y = lying.position.Y - Floor.at(lying.position) })
		end
	end
end

-- What the wind can move: small and middle ones with their feet on the ground. The big ones only lean into it.
local UP = { Gone = true, Air = true, Vanish = true, Smoke = true, Pile = true, Box = true, Melted = true }
local function light(other: any, now: number): boolean
	local own = other.hunter.mind
	return not (storms[own] or other.walls or other.under or own.big or other.power > 2 or UP[own.mode] or rests(other.hunter, now))
end

local function beasts(storm: Storm, now: number)
	local shape, mind = storm.shape, storm.mind
	local function whirl(what: string, animal: any)
		local own = animal.mind
		local spot = Whirl.land(animal.world.floor, own, mind.random, shape.small)
		if spot then
			start(storm, animal, what, ground(own), ground(spot), spot, now, { animal = animal })
			took(storm, "E8F0F2")
		end
	end
	local flying = count("Beast")
	for _, other in CreatureService.Hunters() do
		if flying < Kinds.Whirl.beasts and light(other, now) and reaches(storm, other.x, other.z, shape.core) then
			flying += 1
			whirl("Beast", other.hunter)
		end
	end
	local prey = CreatureService.Prey()
	if prey and not rests(prey, now) and reaches(storm, prey.mind.x, prey.mind.z, shape.core) then
		whirl("Prey", prey)
	end
end

-- Between two looks: whatever is within its pull comes closer, over the floor and never through anything.
local function draw(storm: Storm, now: number, dt: number)
	local shape, mind = storm.shape, storm.mind
	local function step(x: number, z: number, share: number): (number, number)
		local dx, dz = mind.x - x, mind.z - z
		local away = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
		local go = math.min(Whirling.pull(away, shape.pull) * share * dt, away)
		return dx / away * go, dz / away * go
	end
	for _, one in storm.drawn do
		local dx, dz = step(one.x, one.z, 0.7)
		local x, z = one.x + dx, one.z + dz
		if not flights[one.id] and dx * dx + dz * dz > 0.02 ^ 2 and Grid.open(floor :: Grid.Floor, x, z) and Whirl.takes({ x = x, z = z }) then
			one.x, one.z = x, z
			StorageService.Float(one.id, ground(one))
		end
	end
	for _, other in CreatureService.Hunters() do
		local own = other.hunter.mind
		if light(other, now) and reaches(storm, own.x, own.z, shape.pull) then
			CreatureService.Drift(other.hunter, step(own.x, own.z, 0.45))
		end
	end
	local prey = CreatureService.Prey()
	if prey and not rests(prey, now) and reaches(storm, prey.mind.x, prey.mind.z, shape.pull) then
		CreatureService.Drift(prey, step(prey.mind.x, prey.mind.z, 0.45))
	end
end

-- Loose furniture jumps towards it, and what stands on its way breaks.
local function wreck(storm: Storm, now: number)
	local shape, mind = storm.shape, storm.mind
	if now >= storm.knockAt then
		storm.knockAt = now + 0.6
		local look = SmashService.Look()
		for _, thing in if look then SmashService.Near(mind.x, mind.z, shape.pull * 0.45) else {} do
			local plan = look.state.plan.things[thing.index]
			if plan and SmashService.Light(plan.kind) and reaches(storm, thing.x, thing.z, shape.pull) then
				SmashService.Knock(thing.index, mind.x - thing.x, mind.z - thing.z, mind)
				local row = (Furniture.List :: any)[plan.kind]
				took(storm, if row then row.color else "8A6B4A")
				break
			end
		end
	end
	local what = Whirl.rip(storm.rips, mind, now)
	if what == "Walls" then
		if SmashService.Breach(mind.x, mind.z, shape.base + 4, if shape.small then 3 else 4) > 0 then
			storm.model:SetAttribute("Tore", ((storm.model:GetAttribute("Tore") or 0) :: number) + 1) -- for the sound
		end
	elseif what == "Things" then
		SmashService.Crush(mind.x, mind.z, shape.base / 2 + 3, 3)
	elseif what == "Roof" and shape.small then -- so that it is seen from everywhere
		SmashService.Roof(mind.x, mind.z, 20)
	end
end

local function meet(hunter: any, now: number): Storm
	local mind, model = hunter.mind, hunter.model :: Model
	local lands = now + Kinds.Whirl.first + Whirling.Warn
	local storm: Storm = { model = model, mind = mind, shape = Whirl.shape(mind.small == true, model:GetAttribute("Size") :: string?, mind.random), lands = lands, told = false, rips = { next = 0, turn = 0 }, took = {}, knockAt = 0, drawn = {} }
	storms[mind] = storm
	mind.lands = CreatureService.Clock() + lands - now
	local number = 0
	for _ in storms do
		number += 1
	end
	for name, value in { High = storm.shape.high, Base = storm.shape.base, Top = storm.shape.top, Pull = storm.shape.pull, Core = storm.shape.core, Small = storm.shape.small, Storm = number } :: { [string]: any } do
		model:SetAttribute(name, value)
	end
	model:SetAttribute("Lands", lands) -- last: screens wait for it
	return storm
end

function StormService.Step(now: number)
	if not map or now - looked < 0.2 then
		return
	end
	looked = now
	for _, one in CreatureService.Hunters() do
		local mind = one.hunter.mind
		if not (mind.kind and mind.kind.own == "Whirl") then
			continue
		end
		local storm = storms[mind] or meet(one.hunter, now)
		if not storm.told and now >= storm.lands - Whirling.Warn then
			storm.told = true
			for _, player in Players:GetPlayers() do
				StateService.Tell(player, "StormComes")
			end
		end
		if not blows(storm, now) then
			table.clear(storm.drawn)
			continue
		end
		players(storm, now)
		loot(storm, now)
		beasts(storm, now)
		wreck(storm, now)
	end
end

-- Down again at once: the doors are shut and they are about to be sat down.
function StormService.Settle(player: Player)
	local flight = flights[player]
	if flight then
		free(player, flight)
	end
end

function StormService.Forget(player: Player)
	StormService.Settle(player)
	again[player] = nil
end

function StormService.Unload()
	for _, player in Players:GetPlayers() do
		StormService.Settle(player) -- the map they would come down on is about to go
	end
	table.clear(flights)
	table.clear(storms)
	table.clear(again)
	map, floor, looked = nil, nil, 0
end

-- The tornado was crossed out: whatever is in the air is down again where it was going.
function StormService.Calm()
	for key, flight in table.clone(flights) do
		if flight.what ~= "Player" then
			finish(key, flight, workspace:GetServerTimeNow())
		end
	end
	StormService.Unload()
end

-- After the creatures, because whoever else came along may be one.
function StormService.Load(new: any)
	StormService.Unload()
	map = new
	for _, one in if new.plan and new.layout then CreatureService.Hunters() else {} do
		local kind = one.hunter.mind.kind
		if kind and kind.own == "Whirl" and not floor then
			floor = Grid.new(new.layout, new.plan, 1)
			SmashService.Watch(floor, 1)
		end
	end
end

function StormService.Beat(dt: number)
	if next(flights) then
		fly()
	end
	drew += dt
	if drew >= 0.1 then -- ten times a second is smooth enough for something that slides
		local now = workspace:GetServerTimeNow()
		for _, storm in storms do
			if blows(storm, now) then
				draw(storm, now, drew)
			end
		end
		drew = 0
	end
end

return StormService
