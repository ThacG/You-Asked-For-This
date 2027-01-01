--!strict
-- The rules of the volcano: four terraces, the lava that climbs with the clock, pumps, vents, the lift and where somebody who was
-- caught lands. Pure, so tests/volcano.luau can play them. Everything is in map space: z grows away from the capsule, y is height.
local Volcano = {}

Volcano.Drop = 7 -- each terrace lies this much lower than the one before
Volcano.Rims = { 80, 160, 240 } -- where one ends and the next begins
Volcano.Back = 320 -- the lake lies behind this line
Volcano.Low = -25 -- where the lava stands when the job begins
Volcano.Gone = { [4] = 0.35, [3] = 0.6, [2] = 0.85 } :: { [number]: number } -- share of the clock at which a terrace is lost
Volcano.Warn = 10 -- seconds of glow and crackle before that
Volcano.Pause = 25 -- what one pump buys
Volcano.Turn = 4 -- seconds at its wheel
Volcano.Pumps = 3
Volcano.Loud = 260 -- how far a pump carries
Volcano.Hurt = 14 -- what a second in the lava costs, for as long as somebody stands in it
Volcano.Bite = 0.25 -- seconds between two bites of it
Volcano.Deep = 3 -- over this many studs of it cost double, so nobody walks along the bottom
Volcano.Pace = 0.6 -- how fast people wade
Volcano.Stone = 8 -- seconds a monster stands as black stone
Volcano.Big = 5 -- a body this large wades through
Volcano.Vent = 12 -- seconds between two blows
Volcano.VentWide = 5
Volcano.Crust = 30 -- seconds a barrel holds
Volcano.Lift = 6 -- seconds from the bottom to the top
Volcano.Riders = 2
Volcano.Basket = 6 -- studs around the basket that count as inside
Volcano.Stream = 10 -- wide
Volcano.Ramp = { w = 24, long = 20 }
Volcano.Deck = { w = 18, d = 7 } -- the walking part of a rope bridge
Volcano.Egg = 1.6 -- times as far a hunter sees whoever carries the warm egg
Volcano.Worth = { 1, 1.15, 1.35, 1.6 } :: { number } -- loot is worth more the lower it lies

export type Stream = { x: number, z0: number }
export type Ramp = { rim: number, x: number }
export type Spot = { x: number, z: number }
export type Rect = { x: number, z: number, w: number, d: number, wades: number? } -- wades: from this size on a monster walks through
export type Land = {
	left: number, right: number, streams: { Stream }, ramps: { Ramp }, bridges: { Rect }, vents: { Spot }, pumps: { Spot }, barrels: { Spot },
	lift: { x: number, z: number, topX: number, topZ: number },
}

function Volcano.terrace(z: number): number
	return 1 + (if z > Volcano.Rims[1] then 1 else 0) + (if z > Volcano.Rims[2] then 1 else 0) + (if z > Volcano.Rims[3] then 1 else 0)
end

function Volcano.floor(terrace: number): number
	return -(terrace - 1) * Volcano.Drop
end

-- The ground. Ramps lie on the lower terrace and climb towards the rim.
function Volcano.height(land: Land, x: number, z: number): number
	if z > Volcano.Back then
		return Volcano.floor(4) - 8 -- the bed of the lake
	end
	local k = Volcano.terrace(z)
	local height = Volcano.floor(k)
	if k > 1 then
		local rim = Volcano.Rims[k - 1]
		if z - rim < Volcano.Ramp.long then
			for _, ramp in land.ramps do
				if ramp.rim == rim and math.abs(x - ramp.x) <= Volcano.Ramp.w / 2 then
					return height + Volcano.Drop * (1 - (z - rim) / Volcano.Ramp.long)
				end
			end
		end
	end
	return height
end

-- The height of the lava at a share of the clock. It reaches each terrace exactly when that one is lost.
function Volcano.level(share: number): number
	local from, level = 0, Volcano.Low
	for _, k in { 4, 3, 2 } do
		local to, top = Volcano.Gone[k], Volcano.floor(k) + 0.6
		if share < to then
			return level + (top - level) * math.max(0, share - from) / (to - from)
		end
		from, level = to, top
	end
	return level
end

function Volcano.flooded(terrace: number, share: number): boolean
	local at = Volcano.Gone[terrace]
	return at ~= nil and share >= at
end

-- The clock of the lava. It stands still while a pump holds it.
export type Clock = { total: number, spent: number, held: number, last: number?, used: number }

function Volcano.clock(total: number): Clock
	return { total = math.max(1, total), spent = 0, held = 0, used = 0 }
end

function Volcano.tick(clock: Clock, now: number)
	local last = clock.last or now
	clock.last = now
	local free = math.max(0, now - math.max(last, clock.held))
	clock.spent += free
end

function Volcano.share(clock: Clock): number
	return clock.spent / clock.total
end

function Volcano.pump(clock: Clock, now: number)
	clock.held = math.max(clock.held, now) + Volcano.Pause
	clock.used += 1
end

-- Seconds until a terrace is lost, pumps included. 0 when it is gone.
function Volcano.left(clock: Clock, terrace: number, now: number): number
	local rest = Volcano.Gone[terrace] * clock.total - clock.spent
	return if rest <= 0 then 0 else rest + math.max(0, clock.held - now)
end

-- The terrace that glows now, and for how much longer.
function Volcano.warning(clock: Clock, now: number): (number?, number?)
	for _, k in { 4, 3, 2 } do
		local seconds = Volcano.left(clock, k, now)
		if seconds > 0 then
			if seconds <= Volcano.Warn then
				return k, seconds
			end
			return nil, nil
		end
	end
	return nil, nil
end

-- Streams ------------------------------------------------------------------------------------------------------

-- The pieces a stream is made of, so that a crust or a bridge can leave one of them out. One starts at the first rim.
function Volcano.cells(land: Land): { Rect }
	local list = {}
	for i, stream in land.streams do
		local z = stream.z0
		local bridge = land.bridges[i]
		while z < Volcano.Back do
			local long = math.min(Volcano.Stream, Volcano.Back - z)
			if bridge and z < bridge.z - bridge.d / 2 and z + long > bridge.z - bridge.d / 2 then
				long = bridge.z - bridge.d / 2 - z
			elseif bridge and z >= bridge.z - bridge.d / 2 - 0.01 and z < bridge.z + bridge.d / 2 then
				z = bridge.z + bridge.d / 2
				continue
			end
			table.insert(list, { x = stream.x, z = z + long / 2, w = Volcano.Stream, d = long })
			z += long
		end
	end
	return list
end

local function within(rect: Rect, x: number, z: number, more: number?): boolean
	return math.abs(x - rect.x) <= rect.w / 2 + (more or 0) and math.abs(z - rect.z) <= rect.d / 2 + (more or 0)
end
Volcano.within = within

-- Is this a stream, with no bridge over it? crusts: cooled pieces that hold.
function Volcano.stream(land: Land, x: number, z: number, crusts: { Rect }?): boolean
	for _, bridge in land.bridges do
		if within(bridge, x, z) then
			return false
		end
	end
	for _, crust in crusts or {} do
		if within(crust, x, z) then
			return false
		end
	end
	for _, stream in land.streams do
		if z >= stream.z0 and z <= Volcano.Back and math.abs(x - stream.x) < Volcano.Stream / 2 then
			return true
		end
	end
	return false
end

-- Is there lava at this place? y: the height of somebody's feet, nothing for what lies on the ground.
function Volcano.burns(land: Land, share: number, x: number, z: number, y: number?, crusts: { Rect }?): boolean
	if z < 0 then
		return false
	end
	local ground = Volcano.height(land, x, z)
	local level = Volcano.level(share)
	if ground <= level - 0.1 and Volcano.flooded(Volcano.terrace(z), share) then
		return y == nil or y <= level + 0.6
	end
	return Volcano.stream(land, x, z, crusts) and (y == nil or y <= ground + 0.8)
end

-- The highest terrace that the lava has not taken is always the first.
function Volcano.lowestDry(share: number): number
	for _, k in { 4, 3, 2 } do
		if not Volcano.flooded(k, share) then
			return k
		end
	end
	return 1
end

-- Where somebody who was caught comes down: uphill, on the nearest dry ground.
function Volcano.shore(land: Land, share: number, x: number, z: number): (number, number)
	local k = Volcano.terrace(math.max(0, z))
	if Volcano.flooded(k, share) then
		k = Volcano.lowestDry(share)
		z = (Volcano.Rims[k] or Volcano.Back) - 10
	end
	x = math.clamp(x, land.left + 5, land.right - 5)
	z = math.clamp(z, 4, Volcano.Back - 4)
	for _, stream in land.streams do
		if z >= stream.z0 - 3 and math.abs(x - stream.x) < Volcano.Stream / 2 + 3 then
			x = stream.x + (if x < stream.x then -1 else 1) * (Volcano.Stream / 2 + 4)
		end
	end
	return x, z
end

-- One terrace up from here, or nothing from the top. Vents and the sneeze use it.
function Volcano.up(land: Land, x: number, z: number): (number?, number?)
	local k = Volcano.terrace(math.max(0, z))
	if k <= 1 or z > Volcano.Back then
		return nil, nil
	end
	z = Volcano.Rims[k - 1] - 10
	for _, stream in land.streams do
		if z >= stream.z0 - 3 and math.abs(x - stream.x) < Volcano.Stream / 2 + 3 then
			x = stream.x + (if x < stream.x then -1 else 1) * (Volcano.Stream / 2 + 4)
		end
	end
	return math.clamp(x, land.left + 5, land.right - 5), z
end

-- The ramp up to a rim that can be reached from here without crossing a stream, the nearest one. If there is none, the nearest of all.
function Volcano.way(land: Land, rim: number, x: number, z: number): number?
	local best: number?, dry = nil, false
	for _, ramp in land.ramps do
		if ramp.rim == rim then
			local free = true
			for _, stream in land.streams do
				if stream.z0 < z and (ramp.x < stream.x) ~= (x < stream.x) then
					free = false
				end
			end
			if not best or (free and not dry) or (free == dry and math.abs(ramp.x - x) < math.abs(best - x)) then
				best, dry = ramp.x, free
			end
		end
	end
	return best
end

-- What one bite costs, with so many studs of lava above the feet.
function Volcano.cost(deep: number): number
	return Volcano.Hurt * Volcano.Bite * (if deep > Volcano.Deep then 2 else 1)
end

-- Vents blow together: how often by now, and how long until the next one.
function Volcano.blows(since: number): (number, number)
	local n = math.floor(math.max(0, since) / Volcano.Vent)
	return n, (n + 1) * Volcano.Vent - since
end

return Volcano
