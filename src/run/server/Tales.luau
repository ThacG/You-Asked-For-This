--!strict
-- The four targets that are not simply caught: a trophy that wants a race, a turtle that walks home by itself, a map that only one of you
-- can read, and a robot dog with a key in its back. Pure rules in map space. TaleService does it, numbers in Tricks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Grid = require(script.Parent.Creatures.Grid)
local Tricks = require(ReplicatedStorage.Run.Tricks)

local Tales = {}
type Point = { x: number, z: number }

local function away(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- How far it is on foot. Nil when there is no way.
function Tales.walk(floor: Grid.Floor, a: Point, b: Point): number?
	local way = Grid.path(floor, a, b)
	if not way or #way == 0 then
		return nil
	end
	local far, at = 0, a
	for _, point in way do
		if Grid.Storey(point.z) ~= Grid.Storey(at.z) then
			return nil -- up the stairs is no place for a race or for a turtle's treasure
		end
		far += away(at, point)
		at = point
	end
	return far
end

-- Spots of this map, in a mixed order, where somebody can stand and that are far enough from the capsule.
local function places(floor: Grid.Floor, near: Point, spots: { Point }, random: any): { Point }
	local list = {}
	for _, spot in spots do
		local id = Grid.nearest(floor, spot.x, spot.z)
		local at = if id then Grid.at(floor, id) else nil
		if at and at.z > 0 and away(at, { x = 0, z = 0 }) > 30 and Grid.Storey(at.z) == Grid.Storey(near.z) then
			table.insert(list, at)
		end
	end
	random:Shuffle(list)
	return list
end

-- The trophy --------------------------------------------------------------------------------------------------------------------------
export type Flag = { x: number, z: number, time: number } -- time: seconds from the flag before, or from the bell
export type Race = { at: number, left: number, rest: number, won: boolean } -- at: which flag is lit, 0 for none

-- The round of flags. Each one a fair run from the one before, so that a single person can do it, and never twice the same corner.
function Tales.flags(floor: Grid.Floor, from: Point, spots: { Point }, random: any): { Flag }
	local row = Tricks.List.Trophy
	local pool, list = places(floor, from, spots, random), {} :: { Flag }
	local last = from
	for _ = 1, row.flags do
		local best, score, long = nil, math.huge, 0
		for i, spot in pool do
			local straight = away(last, spot)
			if straight < row.least * 0.6 or straight > row.most then
				continue
			end
			local free = away(spot, from) > 8
			for _, flag in list do
				free = free and away(flag, spot) > row.apart
			end
			local far = if free then Tales.walk(floor, last, spot) else nil
			if far then
				local miss = if far < row.least then row.least - far elseif far > row.most then far - row.most else 0
				if miss < score then
					best, score, long = i, miss, far
				end
				if miss == 0 then
					break
				end
			end
		end
		if not best then
			break
		end
		local spot = table.remove(pool, best) :: Point
		table.insert(list, { x = spot.x, z = spot.z, time = long / row.pace + row.grace })
		last = spot
	end
	return list
end

function Tales.race(): Race
	return { at = 0, left = 0, rest = 0, won = false }
end

-- Somebody rings the bell. False while it is still ringing, or during a race.
function Tales.ring(race: Race, flags: { Flag }): boolean
	if race.won or race.at > 0 or race.rest > 0 or #flags == 0 then
		return false
	end
	race.at, race.left = 1, flags[1].time + Tricks.List.Trophy.start
	return true
end

-- One step of the race. people: everybody who is on their feet out there. "Flag", "Late" or "Won", and who touched it.
function Tales.run(race: Race, flags: { Flag }, people: { { id: any, x: number, z: number } }, dt: number): (string?, any)
	race.rest = math.max(0, race.rest - dt)
	local flag = flags[race.at]
	if race.won or not flag then
		return nil, nil
	end
	for _, one in people do
		if away(one, flag) <= Tricks.List.Trophy.touch then
			if race.at == #flags then
				race.won, race.at = true, 0
				return "Won", one.id
			end
			race.at += 1
			race.left = flags[race.at].time
			return "Flag", one.id
		end
	end
	race.left -= dt
	if race.left <= 0 then
		race.at, race.rest = 0, Tricks.List.Trophy.rest
		return "Late", nil
	end
	return nil, nil
end

-- The turtle --------------------------------------------------------------------------------------------------------------------------
export type Turtle = { hides: number, brave: number, fast: number } -- seconds each: head in, not to be scared again, quicker after a salad

function Tales.turtle(): Turtle
	return { hides = 0, brave = 0, fast = 0 }
end

-- How fast it walks now, and "Hide" or "Peek" when its head goes in or comes out.
function Tales.plod(state: Turtle, scared: boolean, dt: number): (number, string?)
	local row = Tricks.List.Turtle
	state.fast = math.max(0, state.fast - dt)
	if state.hides > 0 then
		state.hides -= dt
		if state.hides <= 0 then
			state.hides, state.brave = 0, row.brave
			return 0, "Peek"
		end
		return 0, nil
	end
	state.brave = math.max(0, state.brave - dt)
	if scared and state.brave <= 0 then
		state.hides = row.hides
		return 0, "Hide"
	end
	return row.pace * (if state.fast > 0 then row.salad else 1), nil
end

-- The map -----------------------------------------------------------------------------------------------------------------------------
-- The cross: a good walk from where the map lies, and where somebody can stand.
function Tales.cross(floor: Grid.Floor, from: Point, spots: { Point }, random: any): Point?
	local row = Tricks.List.TreasureMap
	local best, score = nil, math.huge
	for _, spot in places(floor, from, spots, random) do
		local far = if away(from, spot) > row.least * 0.7 then Tales.walk(floor, from, spot) else nil
		if far then
			local miss = math.abs(math.clamp(far, row.least, row.most) - far)
			if miss < score then
				best, score = spot, miss
			end
			if miss == 0 then
				break
			end
		end
	end
	return best
end

-- Folded up, the cross does not stay quite where it was. It never ends up in a wall, or anywhere that cannot be reached from there.
function Tales.drift(floor: Grid.Floor, cross: Point, random: any): Point
	local row = Tricks.List.TreasureMap
	for _ = 1, 12 do
		local turn, far = random:NextNumber(0, 6.28), random:NextNumber(row.drift * 0.4, row.drift)
		local at = { x = cross.x + math.sin(turn) * far, z = cross.z + math.cos(turn) * far }
		if Grid.open(floor, at.x, at.z) and Grid.clear(floor, cross, at) and away(at, { x = 0, z = 0 }) > 30 then
			return at
		end
	end
	return cross
end

-- May the reader see the cross now? With nobody there to lead them, only while they stand still.
function Tales.reads(open: boolean, speed: number, others: number): boolean
	return open and (others > 0 or speed < Tricks.List.TreasureMap.still)
end

-- The robot dog ----------------------------------------------------------------------------------------------------------------------
export type Spring = { left: number, rest: number, barked: number } -- seconds: until it stops, until it may fetch again, since it barked

function Tales.spring(): Spring
	return { left = 0, rest = 0, barked = 0 }
end

function Tales.wind(state: Spring)
	state.left = Tricks.List.RobotDog.winds
end

-- "Stop" when the key has run down, "Low" when it soon will.
function Tales.unwind(state: Spring, dt: number): string?
	local row = Tricks.List.RobotDog
	local was = state.left
	state.rest, state.barked = math.max(0, state.rest - dt), math.max(0, state.barked - dt)
	state.left = math.max(0, was - dt)
	return if was > 0 and state.left == 0 then "Stop" elseif was > row.low and state.left <= row.low then "Low" else nil
end

-- May it be sent for another thing?
function Tales.fetches(state: Spring): boolean
	return state.left > 0 and state.rest <= 0
end

return Tales
