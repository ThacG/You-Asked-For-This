--!strict
-- The rules of the arctic: how fast somebody gets cold, what warms them, and the ice of the lake. Pure, so tests/arctic.luau can play them.
local Cold = {}

Cold.Full = 100
Cold.Lasts = 70 -- seconds in the open from full to nothing
Cold.Wet = 2 -- times as fast after a bath
Cold.Running = 0.5 -- for somebody alone, moving keeps them warm
Cold.Refill = 6 -- seconds at a warm place from nothing to full
Cold.Pair = 8 -- studs. closer than this two people lose nothing
Cold.Low = 30 -- below this the screen freezes over
Cold.Iced = 10 -- seconds as a block of ice
Cold.Thaw = 1.5 -- seconds a colleague holds E
Cold.Cost = 15 -- health, but never the last of it
Cold.Back = 45 -- warmth after the ice
Cold.Bath = 25 -- warmth after the lake
Cold.Cocoa = 40 -- seconds without cold
Cold.Fire = 12 -- studs around a basket or the campfire
Cold.Horn = 14 -- and around the snowcat while somebody holds its horn
Cold.Burns = 60 -- seconds a lit basket
Cold.Light = 1 -- seconds to light one
Cold.Web = 1.2 -- seconds from the white web to the hole
Cold.Refreeze = 45 -- seconds a hole stays open
Cold.Holes = 40 -- at once, so there is always ice left
Cold.Dunk = 6 -- seconds a hunter is out after a bath
Cold.Heard = 14 -- studs within which the cracking is heard and seen
Cold.Slow = 20 -- faster than this counts as running. Walking is 16, and what the server measures jumps by a stud or two

export type State = { warm: boolean?, wet: boolean?, cocoa: boolean?, paired: boolean?, running: boolean? }

-- One person, dt seconds later.
function Cold.step(warmth: number, dt: number, state: State): number
	if state.warm then
		return math.min(Cold.Full, warmth + Cold.Full / Cold.Refill * dt)
	elseif state.cocoa or state.paired then
		return warmth
	end
	local rate = Cold.Full / Cold.Lasts * (if state.wet then Cold.Wet else 1) * (if state.running then Cold.Running else 1)
	return math.max(0, warmth - rate * dt)
end

-- What freezing over costs.
function Cold.cost(health: number): number
	return math.max(0, math.min(Cold.Cost, health - Cold.Cost))
end

-- Who stands close enough to somebody else.
function Cold.pairs(list: { { x: number, z: number } }): { boolean }
	local out = table.create(#list, false)
	for i, one in list do
		for j = i + 1, #list do
			if (one.x - list[j].x) ^ 2 + (one.z - list[j].z) ^ 2 < Cold.Pair ^ 2 then
				out[i], out[j] = true, true
			end
		end
	end
	return out
end

-- Warm rooms: the inside of a building that shelters, in its own Studio directions, as { x from, x to, z from, z to }.
Cold.Rooms = { BigIgloo = { -11, 11, -13, 7 }, ParcelCabin = { -17, 17, -14, 14 }, PolarStation = { -10, 10, -10, 10 } } :: { [string]: { number } }

-- Is a point of the map inside one that stands at cx, cz, looking along angle, the way Field.boxes turns it?
function Cold.inside(kind: string, cx: number, cz: number, angle: number, x: number, z: number): boolean
	local room = Cold.Rooms[kind]
	if not room then
		return false
	end
	local sin, cos = math.sin(angle), math.cos(angle)
	local dx, dz = x - cx, z - cz
	local lx, lz = -dx * cos + dz * sin, dx * sin + dz * cos
	return lx >= room[1] and lx <= room[2] and lz >= room[3] and lz <= room[4]
end

-- The lake -----------------------------------------------------------------------------------------------------

export type Lake = { x: number, z: number, cell: number, n: number, mask: { [number]: boolean }, safe: { [number]: boolean } }
Cold.Cell = 10
Cold.Cells = 12

-- The ice: a square of cells with a ragged shore. safe: cells that never crack, such as the ones under the hut.
function Cold.lake(seed: number): Lake
	local random = Random.new(seed * 7 + 3)
	local lake: Lake = { x = -60, z = 80, cell = Cold.Cell, n = Cold.Cells, mask = {}, safe = {} }
	for i = 0, lake.n - 1 do
		for j = 0, lake.n - 1 do
			local rim = i == 0 or j == 0 or i == lake.n - 1 or j == lake.n - 1
			if not rim or random:NextNumber() < 0.6 then
				lake.mask[j * lake.n + i + 1] = true
			end
		end
	end
	return lake
end

function Cold.cell(lake: Lake, x: number, z: number): number?
	local i, j = math.floor((x - lake.x) / lake.cell), math.floor((z - lake.z) / lake.cell)
	if i < 0 or j < 0 or i >= lake.n or j >= lake.n then
		return nil
	end
	local index = j * lake.n + i + 1
	return if lake.mask[index] then index else nil
end

function Cold.centre(lake: Lake, index: number): (number, number)
	return lake.x + ((index - 1) % lake.n + 0.5) * lake.cell, lake.z + ((index - 1) // lake.n + 0.5) * lake.cell
end

-- Cells under something that stands on the ice, such as the hut.
function Cold.shelter(lake: Lake, x: number, z: number, w: number, d: number)
	for index in lake.mask do
		local cx, cz = Cold.centre(lake, index)
		if math.abs(cx - x) < (w + lake.cell) / 2 and math.abs(cz - z) < (d + lake.cell) / 2 then
			lake.safe[index] = true
		end
	end
end

export type Crack = { open: boolean, at: number }
export type Ice = { lake: Lake, cells: { [number]: Crack } }

function Cold.ice(lake: Lake): Ice
	return { lake = lake, cells = {} }
end

-- A white web appears. False when nothing happens there.
function Cold.crack(ice: Ice, index: number?, now: number): boolean
	if not index or not ice.lake.mask[index] or ice.lake.safe[index] or ice.cells[index] then
		return false
	end
	local count = 0
	for _ in ice.cells do
		count += 1
	end
	if count >= Cold.Holes then
		return false
	end
	ice.cells[index] = { open = false, at = now }
	return true
end

-- What happens by now: webs that give way, and holes that freeze over.
function Cold.tick(ice: Ice, now: number): ({ number }, { number })
	local opened, closed = {}, {}
	for index, crack in ice.cells do
		if not crack.open and now - crack.at >= Cold.Web then
			crack.open, crack.at = true, now
			table.insert(opened, index)
		elseif crack.open and now - crack.at >= Cold.Refreeze then
			ice.cells[index] = nil
			table.insert(closed, index)
		end
	end
	table.sort(opened)
	table.sort(closed)
	return opened, closed
end

function Cold.hole(ice: Ice, x: number, z: number): number?
	local index = Cold.cell(ice.lake, x, z)
	local crack = index and ice.cells[index]
	return if crack and crack.open then index else nil
end

-- The nearest spot to climb out to: the edge of a cell that has no hole, or the snow beyond the lake.
function Cold.bank(ice: Ice, x: number, z: number): (number, number)
	local lake, best, bx, bz = ice.lake, math.huge, x, z
	for i = -1, lake.n do
		for j = -1, lake.n do
			local cx, cz = lake.x + (i + 0.5) * lake.cell, lake.z + (j + 0.5) * lake.cell
			local index = Cold.cell(lake, cx, cz)
			if not (index and ice.cells[index]) then
				-- the point of that cell closest to them, a step inside it
				local px, pz = math.clamp(x, cx - 3, cx + 3), math.clamp(z, cz - 3, cz + 3)
				local far = (px - x) ^ 2 + (pz - z) ^ 2
				if far < best then
					best, bx, bz = far, px, pz
				end
			end
		end
	end
	return bx, bz
end

-- Whether something that hunts breaks the ice where it stands. Big ones with every step, small ones only when they charge.
function Cold.breaks(kind: { walls: boolean?, under: boolean?, body: number? }, power: number, charging: boolean): boolean
	if kind.walls or kind.under or (kind.body or 3) <= 2 then -- ghosts, what digs, and a swarm weigh nothing
		return false
	end
	return power >= 2 or (kind.body or 0) >= 4 or charging
end

return Cold
