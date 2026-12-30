--!strict
-- How a car drives along a street of the city: on its own half, around the clock tower if that stands in the way, and through the middle
-- of the tunnels, which are narrower than the road. The server hits people with this and clients draw it, so both always agree.
local Roads = {}

-- x0, z0 and x1, z1: the dark ends of both tunnels, in map space. dx, dz: from the first to the second one. round: how far along the tower is.
export type Road = { x0: number, z0: number, x1: number, z1: number, dx: number, dz: number, long: number, round: number? }

Roads.Half = 4.4 -- of a car, across
Roads.Lane = 5 -- from the middle of the road to the middle of a car
Roads.Apart = 72 -- studs between two cars that reach a crossing. They do not brake for each other either
Roads.Tunnel = 13 -- a car starts this far outside of the town
Roads.Long = { CityBus = 30, CityVan = 17, CityTaxi = 15 } :: { [string]: number }
local MOUTH = 2.2 -- how far from the middle in a tunnel, so that a bus fits
local CIRCLE, SWING = 21, 31 -- how far around the tower, and how far before it a car begins to turn

local function ease(share: number): number
	local t = math.clamp(share, 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far to the right of the middle a car is. along: from where it started, round too.
function Roads.side(long: number, round: number?, along: number): number
	local side = MOUTH + (Roads.Lane - MOUTH) * ease((math.min(along, long - along) - Roads.Tunnel - 3) / 22)
	local off = if round then math.abs(along - round) else SWING
	if off < SWING then
		side += (CIRCLE - side) * math.cos(math.pi / 2 * off / SWING) ^ 2
	end
	return side
end

-- The same as seen by a car that comes from the other end.
function Roads.round(road: Road, back: boolean): number?
	return if road.round and back then road.long - road.round else road.round
end

-- Where a car is in map space. There, right of a direction is dz, -dx.
function Roads.at(road: Road, back: boolean, along: number): (number, number)
	local way = if back then -1 else 1
	local dx, dz = road.dx * way, road.dz * way
	local side = Roads.side(road.long, Roads.round(road, back), along)
	return (if back then road.x1 else road.x0) + dx * along + dz * side, (if back then road.z1 else road.z0) + dz * along - dx * side
end

-- Is somebody in the way of a car whose nose moved from here to there? body: how thick they are.
function Roads.meets(road: Road, back: boolean, x: number, z: number, from: number, to: number, body: number): boolean
	local way = if back then -1 else 1
	local dx, dz = road.dx * way, road.dz * way
	local px, pz = x - (if back then road.x1 else road.x0), z - (if back then road.z1 else road.z0)
	local along, right = px * dx + pz * dz, px * dz - pz * dx
	if along <= from - body or along >= to + body then
		return false
	end
	local round = Roads.round(road, back)
	local slope = (Roads.side(road.long, round, along + 0.5) - Roads.side(road.long, round, along - 0.5))
	return math.abs(right - Roads.side(road.long, round, along)) < (Roads.Half + body) * math.sqrt(1 + slope * slope)
end

return Roads
