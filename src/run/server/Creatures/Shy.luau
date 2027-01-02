--!strict
-- Out of a safe circle: a campfire, the school bell, the candles of the mansion. Whoever is inside when it is lit walks out by the
-- shortest way there is, through doors and never through walls. Whoever comes to its edge stops there. Pure rules in map space.
local Grid = require(script.Parent.Grid)

local Shy = {}

export type Ward = { x: number, z: number, wide: number }
type Out = { way: { Grid.Point }, x: number, z: number, tryAt: number }

Shy.Pace, Shy.Edge = 34, 2.5 -- studs a second, and how close to the edge somebody is only pushed back
local AGAIN = 1 -- seconds until it looks for another way, because a search is not free

-- How far inside a circle a spot is, and which circle that is. Below zero or zero is outside of all of them.
local function deepest(wards: { Ward }, x: number, z: number): (number, Ward?)
	local deep, most = 0, nil :: Ward?
	for _, ward in wards do
		local inside = ward.wide - math.sqrt((x - ward.x) ^ 2 + (z - ward.z) ^ 2)
		if inside > deep then
			deep, most = inside, ward
		end
	end
	return deep, most
end

-- The nearest place by foot that is outside of every circle, and the way there. Nil when there is none.
function Shy.way(floor: Grid.Floor, wards: { Ward }, from: Grid.Point): { Grid.Point }?
	local wide = 0
	for _, ward in wards do
		wide = math.max(wide, ward.wide)
	end
	local function outside(x: number, z: number): boolean
		for _, ward in wards do
			if (x - ward.x) ^ 2 + (z - ward.z) ^ 2 < (ward.wide + 1) ^ 2 then
				return false
			end
		end
		return true
	end
	local search = Grid.search(floor, from, wide * 8, nil, nil, outside)
	local last = search.reached[#search.reached]
	local at = if last then Grid.at(floor, last) else nil
	return if at and outside(at.x, at.z) then Grid.way(floor, search, last, from) else nil
end

-- One step. mind.out remembers the way, so what a monster would rather do does not pull it back in. All circles count together: with one
-- way for each, two that overlap would pull somebody back and forth. A circle may move or be made anew at any time, like the light of a
-- carried pumpkin, so the way is only looked for again when it ends inside of one, and at most once a second.
function Shy.step(mind: any, wards: { Ward }, floor: Grid.Floor, dt: number, now: number)
	local deep, ward = deepest(wards, mind.x, mind.z)
	if not ward then
		mind.out = nil
		return
	end
	local out = mind.out :: Out?
	local gap = ward.wide - deep
	if not out and deep < Shy.Edge and gap > 0.1 then -- it only leaned in
		local x, z = ward.x + (mind.x - ward.x) / gap * (ward.wide + 0.05), ward.z + (mind.z - ward.z) / gap * (ward.wide + 0.05)
		if not select(2, deepest(wards, x, z)) and Grid.clear(floor, mind, { x = x, z = z }) then
			mind.x, mind.z = x, z
			return
		end
	end
	local goal = if out then out.way[#out.way] else nil
	local stale = not goal or deepest(wards, goal.x, goal.z) > 0
	if not out or (out.x - mind.x) ^ 2 + (out.z - mind.z) ^ 2 > 36 or (stale and now >= out.tryAt) then
		out = { way = Shy.way(floor, wards, mind) or {}, x = mind.x, z = mind.z, tryAt = now + AGAIN }
		mind.out = out
	end
	local trip = out :: Out
	local x, z, left = trip.x, trip.z, Shy.Pace * dt
	while left > 0 and trip.way[1] do
		local to = trip.way[1]
		local far = math.sqrt((to.x - x) ^ 2 + (to.z - z) ^ 2)
		if far <= left then
			x, z, mind.up = to.x, to.z, to.up
			left -= far
			table.remove(trip.way, 1)
		else
			x, z = x + (to.x - x) / far * left, z + (to.z - z) / far * left
			if mind.up or to.up then
				mind.up = (mind.up or 0) + ((to.up or 0) - (mind.up or 0)) * left / far
			end
			left = 0
		end
	end
	mind.x, mind.z, trip.x, trip.z = x, z, x, z
end

return Shy
