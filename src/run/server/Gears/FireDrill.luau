--!strict
-- It is only a drill, but nobody told the monsters. The bell rings, the sprinklers open, and everything that hunts nearby leaves the building in
-- good order: it walks out of the circle and hunts nobody meanwhile. Whatever comes in while it rains has to leave, too. The rain puts out
-- fires, and the furniture that was burning is saved. Afterwards the floor is wet for a while, and small monsters that run in slip on it once.
-- The target has not read the notice and stays. Giants are too tall to hear a bell, they only lose their step.
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local CurseService = require(script.Parent.Parent.Services.CurseService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Reach = require(script.Parent.Reach)
local StrikeService = require(script.Parent.Parent.Services.StrikeService)

local FireDrill = {}

local FLAT = Vector3.new(1, 0, 1)
local HIGH = 14 -- so far above and below it rains
local OUT = 20 -- studs outside of the circle, where they wait for the head count
local STRAY = 10 -- and how far from there it may be
local TURNS = { 0, 30, -30, 60, -60, 95, -95 } -- degrees: which way out, the nearest first
local BIG = 0.6 -- the large ones are in a hurry to get back to work
local WET, SLIP = 7, 1.3 -- seconds after the rain, and how long one lies there
-- What it does may be left at once. Whoever sleeps, flies, digs, or has somebody in its arms or its belly does not hear the bell
local FREE = { Roam = true, Wander = true, Chase = true, Follow = true, Investigate = true, Search = true, Listen = true, Notice = true, Stalk = true, Track = true, March = true, Creep = true, Lure = true, Leave = true } :: { [string]: boolean }

type Row = { try: number, till: number, x: number?, z: number?, told: boolean }
type Drill = { player: Player, at: Vector3, hit: number, stops: number, grade: any, level: number, rang: boolean, last: number, rows: { [any]: Row }, slipped: { [any]: boolean } }
local drills: { Drill } = {}

function FireDrill.use(ask: Reach.Ask): string?
	local at = Reach.ground(ask.root.Position, 12)
	if not at then
		return "GearNot"
	end
	local hit = ask.now + ask.grade.begins
	local stops = hit + ask.grade.lasts
	table.insert(drills, { player = ask.player, at = at, hit = hit, stops = stops, grade = ask.grade, level = ask.level, rang = false, last = hit, rows = {}, slipped = {} })
	Reach.tell("FireDrill", "Cast", ask.player, at, hit, ask.level, { from = ask.now, stops = stops, radius = ask.grade.radius, high = Reach.high(at) })
	return nil
end

local function inside(one: Drill, at: Vector3): boolean
	return ((at - one.at) * FLAT).Magnitude <= one.grade.radius and math.abs(at.Y - one.at.Y) < HIGH
end

local function hears(beast: any): boolean
	local mind = beast.beast.mind
	local kind = mind.kind
	return not beast.prey and FREE[mind.mode or "Roam"] == true and not mind.haul and not mind.full and (mind.over or 0) <= 1
		and not beast.beast.model:GetAttribute("Driver") -- a colleague plays it and knows that it is a drill
		and not (type(kind) == "table" and (kind.walls or kind.under or kind.own == "Whirl" or kind.lies))
end

-- Somewhere outside of the circle, as straight out as the building allows. nil: there is nothing that way.
local function exit(one: Drill, beast: any, try: number): (number?, number?)
	local away = (beast.at - one.at) * FLAT
	local way = CFrame.Angles(0, math.rad(TURNS[try]), 0) * (if away.Magnitude > 0.5 then away.Unit else Vector3.zAxis)
	local x, z = Floor.map(one.at + way * (one.grade.radius + OUT))
	local floor = beast.beast.world and beast.beast.world.floor
	local id = if floor then Grid.nearest(floor, x, z) else nil
	local spot = if id then Grid.at(floor, id) else nil
	if not spot then
		return nil, nil
	end
	-- Where the map ends before that, the edge of it will do, as long as it is outside
	local cx, cz = Floor.map(one.at)
	local far = math.sqrt((spot.x - cx) ^ 2 + (spot.z - cz) ^ 2)
	if Grid.Storey(spot.z) ~= Grid.Storey(cz) then -- behind the last wall of one storey the next one begins on the map
		return nil, nil
	elseif (spot.x - x) ^ 2 + (spot.z - z) ^ 2 > STRAY ^ 2 and far < one.grade.radius * 0.8 then
		return nil, nil
	end
	return spot.x, spot.z
end

local function leave(one: Drill, now: number, dt: number)
	for _, beast in Reach.beasts() do
		local row = one.rows[beast.beast]
		if not row then
			if not inside(one, beast.at) or not hears(beast) then
				continue
			end
			row = { try = 1, till = if beast.power >= 3 then now + one.grade.lasts * BIG else math.huge, told = false }
			one.rows[beast.beast] = row
		end
		if now >= row.till or not FREE[beast.beast.mind.mode or "Roam"] then
			continue
		end
		while not row.x and TURNS[row.try] do
			row.x, row.z = exit(one, beast, row.try)
			if not row.x then
				row.try += 1
			end
		end
		if row.x and row.z then
			if CreatureService.Call(beast.beast, row.x, row.z, 3, dt) == nil then -- no way there, so it asks for the next door
				row.x, row.z = nil, nil
				row.try += 1
			elseif not row.told then
				row.told = true
				Reach.tell("FireDrill", "Leave", one.player, beast.at, now, one.level, { body = beast.beast.model, stops = math.min(row.till, one.stops) })
			end
		end
	end
end

local function slips(one: Drill, now: number)
	for _, beast in Reach.beasts() do
		local mind = beast.beast.mind
		if not one.slipped[beast.beast] and not beast.prey and beast.power < 3 and mind.mode == "Chase" and inside(one, beast.at) and hears(beast) then
			one.slipped[beast.beast] = true
			Reach.stun(beast, one.player, "FireDrill", SLIP)
			Reach.tell("FireDrill", "Slip", one.player, beast.at, now, one.level, { body = beast.beast.model, stops = now + SLIP })
		end
	end
end

function FireDrill.step(now: number)
	for i = #drills, 1, -1 do
		local one = drills[i]
		if now < one.hit then
			local root = one.player.Character and one.player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			one.at = (if root then Reach.ground(root.Position, 12) else nil) or one.at -- it happens where they are then
			continue
		end
		local x, z = Floor.map(one.at)
		if not one.rang then
			one.rang, one.last = true, now
			GiantService.Flinch(x, z, one.grade.radius, 1.5)
			Reach.tell("FireDrill", "Ring", one.player, one.at, one.hit, one.level, { stops = one.stops, radius = one.grade.radius })
		end
		local dt = math.clamp(now - one.last, 0, 0.25)
		one.last = now
		if now < one.stops then
			leave(one, now, dt)
			if now >= one.hit + 0.5 then -- the first drops are down
				CurseService.Quench(x, z, one.grade.radius)
				StrikeService.Quench(x, z, one.grade.radius, now)
			end
		elseif now < one.stops + WET then
			slips(one, now)
		else
			table.remove(drills, i)
		end
	end
end

-- Once it rings it goes on without them.
function FireDrill.drop(player: Player, now: number)
	for i = #drills, 1, -1 do
		local one = drills[i]
		if one.player == player and now < one.hit then
			table.remove(drills, i)
			Reach.tell("FireDrill", "Off", player, one.at, now, one.level)
		end
	end
end

function FireDrill.clear()
	table.clear(drills)
end

return FireDrill
