--!strict
-- The rivers of the open places carry whatever is in them: people, loot, the thing to catch and small creatures. The server decides who is
-- in the water and says it in the attribute Current. A client moves only its own body, as in Candyland. What floats comes ashore at the end,
-- so nothing is ever lost. The rules are in shared/River, the river itself is plan.current. PlaceService and JungleActs run this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CarryService = require(script.Parent.Services.CarryService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Floor = require(script.Parent.Floor)
local River = require(ReplicatedStorage.Run.River)
local StorageService = require(script.Parent.Services.StorageService)

-- In somebody's hand, mouth or arms, or not on their own feet.
local BUSY = { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Hidden", "Sheltered", "Pillowed", "Turtle", "Ride", "Vine" }
local SWIMS = { Croc = true, Frog = true, Octopus = true } :: { [string]: boolean } -- at home in the water
local BIG = 4 -- a body this wide stands like a rock
local SURFACE = -0.04 -- how high the water is over the floor
local SUNK = 0.35 -- of its height lies under water, but never more than DEEP
local DEEP = 1.2
local TARGET, PERSON = 1.1, -0.3 -- how high they lie on the water

type Point = { x: number, z: number }
export type State = { afloat: { [number]: boolean }, landed: number, last: number?, rafts: { Point } } -- rafts: where somebody who is down, or the put down target, floated to last

local Currents = {}

function Currents.new(): State
	return { afloat = {}, landed = 0, rafts = {} }
end

-- Map space to the world, this high over the floor of the capsule.
local function at(now: any, x: number, z: number, high: number): Vector3
	local flat = now.map.place(Vector3.new(x, -0.1, z)).Position
	return Vector3.new(flat.X, (now.map.folder:GetAttribute("FloorY") :: number) + high, flat.Z)
end

local function dry(now: any, n: number): Vector3
	local x, z = River.bank(now.map.plan.current, n)
	return now.map.place(Vector3.new(x, -0.1, z)).Position
end

-- The water takes hold of somebody, or lets go. wet: do their feet stand in it?
function Currents.person(now: any, player: Player, wet: boolean)
	local bed: River.Bed? = now.map.plan.current
	local root, humanoid = Body.root(player), Body.humanoid(player)
	local way: Vector3? = nil
	if wet and bed and root and humanoid and humanoid.Health > 0 and humanoid.Sit ~= true and not root.Anchored and not root:FindFirstChild("Carried") then
		local free = true
		for _, name in BUSY do
			free = free and not player:GetAttribute(name)
		end
		local x, z = Floor.map(root.Position)
		local dx, dz = 0, 0
		if free then
			dx, dz = River.push(bed, x, z)
		end
		if dx ~= 0 or dz ~= 0 then
			local push = now.map.place(Vector3.new(x + dx, 0, z + dz)).Position - now.map.place(Vector3.new(x, 0, z)).Position
			way = Vector3.new(math.round(push.X * 4) / 4, 0, math.round(push.Z * 4) / 4) -- rounded, so that it is only sent when it matters
		end
	end
	if player:GetAttribute("Current") ~= way then
		player:SetAttribute("Current", way)
	end
end

-- Is this one of those a current moves?
function Currents.light(beast: any): boolean
	local kind = beast.hunter.mind and beast.hunter.mind.kind
	return not beast.walls and not beast.under and (beast.body or 3) < BIG and not (kind and SWIMS[kind.own])
end

-- They go on with whatever they do, and the water comes on top. way: what it does at a point, in studs a second
function Currents.creatures(way: (number, number) -> (number, number), dt: number)
	for _, beast in CreatureService.Hunters() do
		if Currents.light(beast) then
			local dx, dz = way(beast.x, beast.z)
			if dx ~= 0 or dz ~= 0 then
				CreatureService.Drift(beast.hunter, dx * dt, dz * dt)
			end
		end
	end
	local prey = CreatureService.Prey()
	if prey and (prey.mind.over or 0) <= 0 then
		local dx, dz = way(prey.mind.x, prey.mind.z)
		if dx ~= 0 or dz ~= 0 then
			CreatureService.Drift(prey, dx * dt, dz * dt)
		end
	end
end

local function loot(now: any, state: State, dt: number)
	local plan, bed = now.map.plan, now.map.plan.current :: River.Bed
	local floor = now.map.folder:GetAttribute("FloorY") :: number
	local here: { [number]: boolean } = {}
	for _, item in StorageService.Lying() do
		local x, z = Floor.map(item.position)
		-- A bridge only keeps dry what lies on it: whatever the river has already goes on underneath.
		if item.position.Y < floor + 4 and River.wet(bed, x, z) and (state.afloat[item.id] or plan.wading(x, z)) then
			here[item.id] = true
			local nx, nz, done = River.drift(bed.line, x, z, dt, bed.speed, bed.stop)
			if done then
				state.landed += 1
				here[item.id] = nil
				StorageService.Return(item.id, dry(now, state.landed))
			else
				StorageService.Float(item.id, at(now, nx, nz, SURFACE - math.min(DEEP, StorageService.High(item.id) * SUNK)))
			end
		end
	end
	state.afloat = here
end

-- Whoever is down, and the thing to catch once somebody has put it down. Nobody knows them by name here, only by where they floated to.
local function helpless(now: any, state: State, dt: number, tools: any)
	local plan, bed = now.map.plan, now.map.plan.current :: River.Bed
	local floor = now.map.folder:GetAttribute("FloorY") :: number
	local before = state.rafts
	state.rafts = {}
	local function way(high: number): (Vector3) -> (CFrame?, boolean?)
		return function(position: Vector3): (CFrame?, boolean?)
			local x, z = Floor.map(position)
			if position.Y > floor + 4 or not River.wet(bed, x, z) then
				return nil, nil
			end
			local afloat = plan.wading(x, z)
			for _, raft in before do
				afloat = afloat or (raft.x - x) ^ 2 + (raft.z - z) ^ 2 < 1
			end
			if not afloat then
				return nil, nil
			end
			local nx, nz, done = River.drift(bed.line, x, z, dt, bed.speed, bed.stop)
			if done then
				state.landed += 1
				return CFrame.new(dry(now, state.landed) + Vector3.yAxis), false
			end
			table.insert(state.rafts, { x = nx, z = nz })
			return CFrame.new(at(now, nx, nz, SURFACE + high)), true
		end
	end
	CarryService.Refloat(way(PERSON))
	if not CreatureService.Loose() then
		tools.refloat(way(TARGET))
	end
end

-- Everything but the people, for a river that runs on the level of the land. The gorge of the jungle has its own.
function Currents.step(now: any, state: State, clock: number, tools: any)
	local dt = math.clamp(clock - (state.last or clock), 0, 0.5)
	state.last = clock
	local bed: River.Bed? = now.map.plan.current
	if not bed or dt <= 0 then
		return
	end
	loot(now, state, dt)
	helpless(now, state, dt, tools)
	Currents.creatures(function(x: number, z: number): (number, number)
		if not now.map.plan.wading(x, z) then
			return 0, 0
		end
		return River.push(bed, x, z)
	end, dt)
end

function Currents.clear()
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Current", nil)
	end
end

return Currents
