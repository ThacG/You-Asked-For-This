--!strict
-- The rules of the cruise ship: the swell and what it does with whatever is loose, the wheel, the horn, the chandelier, the leak with its
-- two pumps, the silver domes, the towel swans, the safe on wheels, the doors that fall shut, and the two finds. Pure, so the suite
-- "cruise" can play them. Everything is in map space: X runs across the ship, Z grows away from the capsule, and every deck lies 400
-- further along Z than the one before it, see Storeys. Backrooms/Ship finds the places on a map, Maps/ShipHall builds the ballroom,
-- CruiseActs runs it all on the server, and CruiseController draws it and moves the own body at once.
-- The ship leans, but it never sinks, and nobody ever goes over the railing.
local Cruise = {}

export type Point = { x: number, z: number }
export type Rect = { x: number, z: number, w: number, d: number }
export type Use = Point & { turn: number, thing: number?, room: number? } -- something with a front. turn: as the pieces of the plan
-- What a ship has besides its rooms. decks: how high the floor of each storey is. great: the way the back wall of the ballroom looks.
export type Net = {
	hall: Rect, great: number, flat: boolean?,
	lower: number?, upper: number?, -- which storey lies below and which on top, 0 is the ground
	shut: { Rect }, -- where nothing that slides may go: stairwells, the hatch, the middle of the ballroom
	holds: { Point }, doors: { Rect & { shift: number } },
	safe: { x: number, z: number, room: number, mark: number, run: number }?, -- the middle of its track. mark: -1 or 1, the end with the brass mark. run: from the middle to either end
	domes: { Use }, swans: { Use }, portholes: { Use }, stage: Use?, guest: Use?, -- guest: his cabin door, which stands at a wall
	pumps: { Use }, wheel: Use?, rope: Use?, lift: { Use }?,
}

Cruise.Deck = 400 -- from one storey to the next in map space
Cruise.Lift = 19 -- from one deck to the next in the world
Cruise.Hall = 80 -- the ballroom is as wide as it is deep
Cruise.Tall = 46
Cruise.Ring = 10 -- how wide the gallery is
-- The grand stairs: two flights that swing out and back in again. foot and arm: from the middle to the middle of one flight, down here and where
-- its top touches the gallery. bend: how hard it swings out. across: how wide a flight is, measured straight across it.
Cruise.Stairs = { wide = 54, deep = 30, foot = 15.6, arm = 16, bend = 18.39, across = 12 }

-- Where a flight runs so far in front of its top: its middle, and half its width along the steps. The steps are straight, so its height only
-- follows from how far.
function Cruise.flight(far: number): (number, number)
	local row = Cruise.Stairs
	local t, back = 1 - math.clamp(far / row.deep, 0, 1), row.bend - (row.arm - row.foot)
	local slant = (row.bend - 2 * back * t) / row.deep
	return row.foot + row.bend * t - back * t * t, row.across / 2 * math.sqrt(1 + slant * slant)
end

Cruise.Hatch = { w = 12, from = 12, to = 38 } -- v from the back wall. The way down starts at `to` and ends at `from`

-- The swell ------------------------------------------------------------------------------------------------------------

-- Every so many seconds the ship leans to one side. warn: before it. speed: studs a second for what weighs as much as a person. hold: this
-- close to a rail, a pillar or a frame. clear: nothing moves this close to the capsule. edge: kept to stairs and holes.
Cruise.Swell = { every = 45, warn = 5, lasts = 7, speed = 14, heavy = 18, hold = 3, clear = 26, edge = 2.5, tilt = 2, quiet = 30, loud = 160 }

-- since: seconds after the doors opened. What the ship does, how long it has, and the number of the swell, 1 for the first.
function Cruise.now(since: number): (string?, number, number)
	local row = Cruise.Swell
	local into, round = since % row.every, math.floor(since / row.every)
	if since < 0 then
		return nil, 0, 0
	elseif round >= 1 and into < row.lasts then
		return "Lean", into, round
	elseif into >= row.every - row.warn then
		return "Warn", into - (row.every - row.warn), round + 1
	end
	return nil, 0, round + 1
end

-- To which side the ship leans if nobody turns the wheel: 1 or -1 along X. Never more than twice in a row to the same one.
function Cruise.side(seed: number, round: number): number
	local random = Random.new(seed * 31 + 7)
	local last, same = 0, 0
	for _ = 1, round do
		local new = if random:NextInteger(0, 1) == 1 then 1 else -1
		if new == last and same >= 2 then
			new = -last
		end
		same = if new == last then same + 1 else 1
		last = new
	end
	return if last == 0 then 1 else last
end

-- How much of its lean the ship has: 0 to 1, for cameras, lamps and the water in the glasses.
function Cruise.lean(since: number): number
	local what, into = Cruise.now(since)
	if what ~= "Lean" then
		return 0
	end
	local share = math.clamp(math.min(into / 1.2, (Cruise.Swell.lasts - into) / 1.2), 0, 1)
	return share * share * (3 - 2 * share)
end

local function within(rect: Rect, x: number, z: number, gap: number): boolean
	return math.abs(x - rect.x) <= rect.w / 2 + gap and math.abs(z - rect.z) <= rect.d / 2 + gap
end
Cruise.within = within

-- May something lie here while the ship leans? Not in front of the capsule, on stairs or over a hole.
function Cruise.free(net: Net, x: number, z: number): boolean
	if x * x + z * z < Cruise.Swell.clear ^ 2 then
		return false
	end
	for _, rect in net.shut do
		if within(rect, x, z, Cruise.Swell.edge) then
			return false
		end
	end
	return true
end

-- One step to the lower side, at most this far. solid: is there something in the way? What is stopped stays where it is.
function Cruise.slide(net: Net, x: number, z: number, step: number, solid: (number, number) -> boolean): number
	if not Cruise.free(net, x, z) then
		return x
	end
	local way, left = math.sign(step), math.abs(step)
	while left > 0 do
		local go = math.min(left, 1)
		if solid(x + way * go, z) or not Cruise.free(net, x + way * go, z) then
			return x
		end
		x += way * go
		left -= go
	end
	return x
end

-- The closest thing to hold on to. Its number, or nil.
function Cruise.hold(holds: { Point }, x: number, z: number, reach: number): number?
	local best, near = nil :: number?, reach * reach
	for i, one in holds do
		local away = (one.x - x) ^ 2 + (one.z - z) ^ 2
		if away <= near then
			best, near = i, away
		end
	end
	return best
end

-- Doors on the lower side fall shut for as long as the ship leans. Never at the very end, when everybody runs home.
function Cruise.falls(door: Rect, side: number, left: number?): boolean
	return door.x * side > 1 and (left == nil or left > Cruise.Swell.quiet + Cruise.Swell.lasts)
end

-- The wheel -----------------------------------------------------------------------------------------------------------

Cruise.Wheel = { hold = 1, reach = 8 }

-- The side of the swell with this number. turned: what somebody at the wheel chose, { [number of the swell] = side }.
function Cruise.course(seed: number, round: number, turned: { [number]: number }): number
	return turned[round] or Cruise.side(seed, round)
end

-- Which swell a turn of the wheel is for: the next one whose side is still open.
function Cruise.aims(since: number): number
	local what, _, round = Cruise.now(since)
	return if what then round + 1 else round
end

-- The horn ------------------------------------------------------------------------------------------------------------

Cruise.Horn = { hold = 0.8, reach = 8, lasts = 10, again = 90, loud = 1400, other = 0.03, every = 2.5 } -- other: how far any other noise carries meanwhile

-- The chandelier ------------------------------------------------------------------------------------------------------

-- It hangs from the top of the ballroom and swings across the ship. wide: how far out. ring: where people stand, from its middle. floor:
-- how high the ring is over the ballroom. hangs: from the ring up to the top of the model. period: seconds there and back. fade: until it hangs nearly still again.
Cruise.Light = { wide = 21, rest = 1.5, ring = 8, floor = 22.5, hangs = 7.4, period = 6, fade = 16, seats = 4, reach = 11, hurl = 24, again = 1, late = 1.5 }

-- How far across it is. since: as for Cruise.now. side: of the last swell, whose number Cruise.now gives while it leans.
function Cruise.swing(since: number, side: number): number
	local row, swell = Cruise.Light, Cruise.Swell
	local round = math.floor(since / swell.every)
	local into = since - round * swell.every
	if since < 0 or round < 1 then
		return math.sin(since * math.pi * 2 / row.period) * row.rest * math.clamp(since / 3, 0, 1)
	end
	local wide = row.wide * math.min(1, into / 2) * (if into < swell.lasts then 1 else math.max(0, 1 - (into - swell.lasts) / row.fade))
	return math.sin(into * math.pi * 2 / row.period) * side * math.max(wide, row.rest)
end

-- Where seat 1 to 4 is, seen from the middle: out to both sides, and along the ship. Across, along and how high over the ballroom.
function Cruise.seat(offset: number, seat: number): (number, number, number)
	local turn = (seat - 1) * math.pi / 2
	local hang = Cruise.Tall - Cruise.Light.floor
	local low = hang - math.sqrt(math.max(0, hang * hang - offset * offset)) -- it goes up a little on both sides, as everything that hangs
	return offset + math.cos(turn) * Cruise.Light.ring, math.sin(turn) * Cruise.Light.ring, Cruise.Light.floor + low
end

-- The leak ------------------------------------------------------------------------------------------------------------

Cruise.Leak = { ankle = 180, knee = 360, low = 0.9, deep = 2.2, rises = 12, pace = 0.67, hold = 8, reach = 8, dry = 120, push = 9, near = 5 }

-- How deep the water stands in the lowest deck. since: seconds after the doors opened. pumped: seconds since both pumps were done.
function Cruise.water(since: number, pumped: number?): number
	local row = Cruise.Leak
	local goal = math.clamp((since - row.ankle) / row.rises, 0, 1) * row.low + math.clamp((since - row.knee) / row.rises, 0, 1) * (row.deep - row.low)
	if pumped and pumped < row.dry then
		return goal * math.clamp(1 - pumped / 4, 0, 1)
	elseif pumped and pumped < row.dry + row.rises then
		return goal * (pumped - row.dry) / row.rises
	end
	return goal
end

-- The buffet ------------------------------------------------------------------------------------------------------------

Cruise.Dome = { hold = 0.5, reach = 7, lasts = 30, pace = 1.25, hush = 0.4, loud = 90 }
Cruise.Dishes = { { "Fast", 32 }, { "Quiet", 30 }, { "Good", 18 }, { "Asleep", 20 } } :: { { any } }

-- What is under a dome. roll: 0 to 1.
function Cruise.dish(roll: number): string
	local sum = 0
	for _, row in Cruise.Dishes do
		sum += row[2]
		if roll * 100 < sum then
			return row[1]
		end
	end
	return "Fast"
end

Cruise.Swans = { reach = 6 } -- crouch this close to them
Cruise.Spray = { reach = 7, push = 9, trip = 1.2, again = 10 } -- in front of a broken porthole

-- The safe ------------------------------------------------------------------------------------------------------------

Cruise.Safe = { w = 7, d = 6, h = 8, long = 18, short = 15, speed = 12, near = 1, reach = 8, hold = 1.2 } -- from the middle of its track to either end, in a room along the swell or across it

-- at: where it stands on its track, from the middle. side: to which the ship leans. Where it is after so many seconds.
function Cruise.roll(at: number, side: number, dt: number, run: number): number
	return math.clamp(at + side * Cruise.Safe.speed * dt, -run, run)
end

function Cruise.opens(at: number, mark: number, run: number): boolean
	return math.abs(at - mark * run) <= Cruise.Safe.near
end

-- The finds ----------------------------------------------------------------------------------------------------------

Cruise.Band = { holds = 12, reach = 9, sway = 15 }
Cruise.Guest = { reach = 8, hold = 0.8 }

-- The little lift between the hold and the buffet: how long a thing takes, and how soon the next one may go.
Cruise.Waiter = { hold = 0.5, reach = 7, takes = 4, again = 6 }

return Cruise
