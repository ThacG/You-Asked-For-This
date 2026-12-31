--!strict
-- Out of a safe circle: a campfire, the school bell, the candles of the mansion. Whoever is inside when it is lit walks out by the
-- shortest way there is, through doors and never through walls. Whoever comes to its edge stops there. Pure rules in map space.
local Grid = require(script.Parent.Grid)

local Shy = {}

export type Ward = { x: number, z: number, wide: number }
type Out = { ward: Ward, way: { Grid.Point }, x: number, z: number, tryAt: number }

Shy.Pace, Shy.Edge = 34, 2.5 -- studs a second, and how close to the edge somebody is only pushed back
local AGAIN = 1 -- seconds until it looks for another way, because a search is not free

local function away(ward: Ward, x: number, z: number): number
	return math.sqrt((x - ward.x) ^ 2 + (z - ward.z) ^ 2)
end

-- The nearest place outside by foot, and the way there. Nil when there is none.
function Shy.way(floor: Grid.Floor, ward: Ward, from: Grid.Point): { Grid.Point }?
	local function outside(x: number, z: number): boolean
		return away(ward, x, z) >= ward.wide + 1
	end
	local search = Grid.search(floor, from, ward.wide * 8, nil, nil, outside)
	local last = search.reached[#search.reached]
	local at = if last then Grid.at(floor, last) else nil
	return if at and outside(at.x, at.z) then Grid.way(floor, search, last, from) else nil
end

-- One step. mind.out remembers the way, so what a monster would rather do does not pull it back in.
function Shy.step(mind: any, ward: Ward, floor: Grid.Floor, dt: number, now: number)
	local gap = away(ward, mind.x, mind.z)
	local out = mind.out :: Out?
	if gap >= ward.wide then
		if out and out.ward == ward then
			mind.out = nil
		end
		return
	end
	if not (out and out.ward == ward) and gap > ward.wide - Shy.Edge and gap > 0.1 then -- it only leaned in
		local x, z = ward.x + (mind.x - ward.x) / gap * ward.wide, ward.z + (mind.z - ward.z) / gap * ward.wide
		if Grid.clear(floor, mind, { x = x, z = z }) then
			mind.x, mind.z = x, z
			return
		end
	end
	if not out or out.ward ~= ward or (out.x - mind.x) ^ 2 + (out.z - mind.z) ^ 2 > 36 or (#out.way == 0 and now >= out.tryAt) then
		out = { ward = ward, way = Shy.way(floor, ward, mind) or {}, x = mind.x, z = mind.z, tryAt = now + AGAIN }
		mind.out = out
	end
	local trip = out :: Out
	local x, z, left = trip.x, trip.z, Shy.Pace * dt
	while left > 0 and trip.way[1] do
		local to = trip.way[1]
		local far = math.sqrt((to.x - x) ^ 2 + (to.z - z) ^ 2)
		if far <= left then
			x, z = to.x, to.z
			left -= far
			table.remove(trip.way, 1)
		else
			x, z = x + (to.x - x) / far * left, z + (to.z - z) / far * left
			left = 0
		end
	end
	mind.x, mind.z, trip.x, trip.z = x, z, x, z
end

return Shy
