--!strict
-- The rules of Candyland: the chocolate river and its current, the wafer bridges, jelly, caramel, the gumball sweets and the cake. Pure,
-- in map space, so tests/candyland.luau can play them. CandyActs runs them on the server, CandyController only draws.
local Candy = {}

export type Point = { x: number, z: number }
export type Line = { Point } -- the river, from the factory to the landing. Every stretch runs along X or along Z.
export type Rect = { x: number, z: number, w: number, d: number }

Candy.Half = 6 -- the river is 12 studs wide
Candy.Speed = 9 -- studs a second
Candy.Swim = 0.5 -- how fast somebody swims, of their usual speed
Candy.Chocolate = 5 -- seconds of chocolate feet after climbing out
Candy.ChocolatePace = 0.8
Candy.People = 3 -- this many break a bridge
Candy.Big = 4 -- a body this wide breaks it alone, and squashes a jelly
Candy.Regrow = 40
Candy.High = 24 -- studs a jelly throws
Candy.Again = 0.8 -- seconds before the same one bounces again
Candy.Squashed = 10
Candy.CaramelPace = 1 / 3
Candy.Pull = 1 -- seconds somebody holds E
Candy.Stick = 3 -- seconds a monster sticks
Candy.Free = 8 -- and then this long before caramel holds it again
Candy.Rush, Candy.Crash = 8, 4
Candy.Gum = 60 -- seconds before the same machine gives the same person another
Candy.Candles, Candy.Window = 8, 12
Candy.Spring = { reach = 6, high = 30, rest = 6, glide = 4 }

-- Where the line is closest: how far off, and how far along it.
function Candy.near(line: Line, x: number, z: number): (number, number)
	local best, along, before = math.huge, 0, 0
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		local dx, dz = b.x - a.x, b.z - a.z
		local long = math.sqrt(dx * dx + dz * dz)
		local t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / (long * long), 0, 1)
		local far = (x - a.x - t * dx) ^ 2 + (z - a.z - t * dz) ^ 2
		if far < best then
			best, along = far, before + t * long
		end
		before += long
	end
	return math.sqrt(best), along
end

function Candy.length(line: Line): number
	local total = 0
	for i = 2, #line do
		total += math.sqrt((line[i].x - line[i - 1].x) ^ 2 + (line[i].z - line[i - 1].z) ^ 2)
	end
	return total
end

-- The point so far along, and which way the river runs there.
function Candy.at(line: Line, along: number): (number, number, number, number)
	local left = math.max(0, along)
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		local dx, dz = b.x - a.x, b.z - a.z
		local long = math.sqrt(dx * dx + dz * dz)
		if left <= long or i == #line then
			local t = math.min(1, left / long)
			return a.x + dx * t, a.z + dz * t, dx / long, dz / long
		end
		left -= long
	end
	return line[1].x, line[1].z, 0, 0
end

function Candy.wet(line: Line, x: number, z: number): boolean
	return (Candy.near(line, x, z)) < Candy.Half - 0.5
end

-- Which way the current pushes somebody, as a unit vector that also draws them to the middle. Nothing once they are at the landing.
function Candy.flow(line: Line, x: number, z: number): (number?, number?)
	local _, along = Candy.near(line, x, z)
	local total = Candy.length(line)
	if along >= total - 1 then
		return nil, nil
	end
	local tx, tz = Candy.at(line, math.min(total, along + 5))
	local dx, dz = tx - x, tz - z
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 0.01 then
		return nil, nil
	end
	return dx / long, dz / long
end

-- Where something that lies in the river is dt seconds later, and whether it has arrived.
function Candy.drift(line: Line, x: number, z: number, dt: number): (number, number, boolean)
	local _, along = Candy.near(line, x, z)
	local total = Candy.length(line)
	local far = math.min(total, along + Candy.Speed * dt)
	local ax, az = Candy.at(line, along)
	local bx, bz = Candy.at(line, far)
	local keep = math.max(0, 1 - 1.5 * dt)
	return bx + (x - ax) * keep, bz + (z - az) * keep, far >= total - 0.01
end

-- The landing: dry ground beside the end of the river, away from the capsule's own way. n spreads what arrives.
function Candy.landing(line: Line, n: number): (number, number)
	local last = line[#line]
	local side = if last.x < 0 then -1 else 1
	return last.x + side * (Candy.Half + 2 + n % 3 * 1.6), last.z + (n // 3 % 3 - 1) * 2.4
end

-- Whether a box reaches into the river, with margin studs to spare.
function Candy.touches(line: Line, box: Rect, margin: number): boolean
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		local reach = Candy.Half + margin
		if math.abs(box.x - (a.x + b.x) / 2) < (box.w + math.abs(b.x - a.x)) / 2 + reach and math.abs(box.z - (a.z + b.z) / 2) < (box.d + math.abs(b.z - a.z)) / 2 + reach then
			return true
		end
	end
	return false
end

-- The river as walls, with gaps where the bridges are. For plans that must not lead through the chocolate.
function Candy.walls(line: Line, bridges: { Rect }): { Rect }
	local list: { Rect } = {}
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		if a.z == b.z then
			local from, to = math.min(a.x, b.x) - Candy.Half, math.max(a.x, b.x) + Candy.Half
			local gaps = {}
			for _, deck in bridges do
				if math.abs(deck.z - a.z) < 1 and deck.x > from and deck.x < to then
					table.insert(gaps, deck)
				end
			end
			table.sort(gaps, function(one, two)
				return one.x < two.x
			end)
			for _, deck in gaps do
				table.insert(list, { x = (from + deck.x - deck.w / 2) / 2, z = a.z, w = deck.x - deck.w / 2 - from, d = Candy.Half * 2 })
				from = deck.x + deck.w / 2
			end
			table.insert(list, { x = (from + to) / 2, z = a.z, w = to - from, d = Candy.Half * 2 })
		else
			table.insert(list, { x = a.x, z = (a.z + b.z) / 2, w = Candy.Half * 2, d = math.abs(b.z - a.z) + Candy.Half * 2 })
		end
	end
	return list
end

function Candy.on(deck: Rect, x: number, z: number): boolean
	return math.abs(x - deck.x) <= deck.w / 2 and math.abs(z - deck.z) <= deck.d / 2
end

-- A bridge: gone until it has grown back.
export type Bridge = { back: number? }

function Candy.load(bridge: Bridge, people: number, big: boolean, now: number): string?
	if bridge.back then
		if now >= bridge.back then
			bridge.back = nil
			return "Grown"
		end
	elseif big or people >= Candy.People then
		bridge.back = now + Candy.Regrow
		return "Broke"
	end
	return nil
end

-- Jelly ---------------------------------------------------------------------------------------------------------

export type Blob = { x: number, z: number, r: number, high: number?, flat: number? } -- flat: squashed until then

-- The jelly somebody at x, z touches, feet studs above the ground. A squashed one does nothing.
function Candy.jelly(list: { Blob }, x: number, z: number, feet: number, now: number): number?
	for i, blob in list do
		if (not blob.flat or now >= blob.flat) and feet <= (blob.high or 6) + 1 and (x - blob.x) ^ 2 + (z - blob.z) ^ 2 < blob.r ^ 2 then
			return i
		end
	end
	return nil
end

-- The speed upwards that reaches so high.
function Candy.launch(gravity: number, high: number): number
	return math.sqrt(2 * gravity * high)
end

-- Caramel -------------------------------------------------------------------------------------------------------

export type Patch = { x: number, z: number, r: number }

function Candy.caught(list: { Patch }, x: number, z: number): number?
	for i, patch in list do
		if (x - patch.x) ^ 2 + (z - patch.z) ^ 2 < patch.r ^ 2 then
			return i
		end
	end
	return nil
end

-- Where somebody comes out when pulled: just outside the patch, on the side of whoever pulls.
function Candy.out(patch: Patch, fromX: number, fromZ: number): (number, number)
	local dx, dz = fromX - patch.x, fromZ - patch.z
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 0.01 then
		dx, dz, long = 0, -1, 1
	end
	return patch.x + dx / long * (patch.r + 1.5), patch.z + dz / long * (patch.r + 1.5)
end

-- Sugar ---------------------------------------------------------------------------------------------------------

-- given: by machine, when this person last got one. True when they get one now.
function Candy.sweet(given: { [number]: number }, machine: number, now: number): boolean
	if given[machine] and now - given[machine] < Candy.Gum then
		return false
	end
	given[machine] = now
	return true
end

-- What a sweet does, since seconds after it was eaten.
function Candy.rush(since: number): string?
	return if since < 0 then nil elseif since < Candy.Rush then "Rush" elseif since < Candy.Rush + Candy.Crash then "Crash" else nil
end

-- The cake ------------------------------------------------------------------------------------------------------

export type Cake = { out: { [number]: boolean }, since: number?, done: boolean? }

-- Where candle i stands, around a cake as wide as wide whose middle is at x, z.
function Candy.candle(x: number, z: number, wide: number, i: number): (number, number)
	local turn = i / Candy.Candles * math.pi * 2
	return x + math.sin(turn) * (wide / 2 + 0.6), z + math.cos(turn) * (wide / 2 + 0.6)
end

function Candy.cake(): Cake
	return { out = {} }
end

-- The candles that burn again because the time ran out.
function Candy.relight(cake: Cake, now: number): boolean
	if cake.since and not cake.done and now - cake.since > Candy.Window then
		table.clear(cake.out)
		cake.since = nil
		return true
	end
	return false
end

-- One candle blown out. True when that was the last of them in time.
function Candy.blow(cake: Cake, candle: number, now: number): boolean
	if cake.done or candle < 1 or candle > Candy.Candles or candle % 1 ~= 0 then
		return false
	end
	Candy.relight(cake, now)
	cake.out[candle] = true
	cake.since = cake.since or now
	for i = 1, Candy.Candles do
		if not cake.out[i] then
			return false
		end
	end
	cake.done = true
	return true
end

return Candy
