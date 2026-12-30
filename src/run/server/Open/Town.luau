--!strict
-- The city on the board of the open places. Streets come first: two from north to south and two from west to east, never next to each
-- other. One crossing is the round square with the clock tower. Between the streets lie blocks: houses along the pavement, courtyards
-- behind them, and at least two ways into every courtyard that the biggest hunter fits through. Pure rules in map space.
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Maze = require(script.Parent.Parent.Backrooms.Maze)
local Roads = require(game:GetService("ReplicatedStorage").Run.Roads)

local CELL, GRID, HALF, STEP, SIDE = Maze.Cell, Maze.Grid, Maze.Half, Maze.Step, Maze.Side
local Town = {}

export type Block = { c: number, r: number, w: number, h: number } -- in squares
export type Edge = { kind: string, x: number, z: number, outX: number, outZ: number, scale: number, road: number? } -- scale: along its row. road: a street leaves through it
export type Town = {
	first: number, wide: number, deep: number, cols: { number }, rows: { number }, -- the squares of the streets
	xs: { number }, zs: { number }, x: number, z: number, -- the middles of the streets, and the tower
	blocks: { Block }, roads: { Roads.Road }, edges: { Edge },
}
type Rect = { x: number, z: number, w: number, d: number, h: number? }
type House = { kind: string, x: number, z: number, outX: number, outZ: number, box: Rect, block: number }

Town.Road = 11 -- half of it
Town.Walk = 20 -- where the pavement ends
Town.Kerb = 0.5 -- how much lower the road is
Town.Island, Town.Ring = 14, 28 -- the round square: the island of the tower, and where the road around it ends
Town.Gap = 16.4 -- between two rows of houses. The biggest hunter needs 14
local FREE = 36 -- no house is closer to the tower
local BACK = 8.4 -- the middle of a house, from the pavement
local WIDE = 36.2 -- a house
local HOUSES = { "BakeryHouse", "BarberHouse", "FireEscapeHouse", "BrownstoneHouse" }
-- Safe houses stand a little nearer to the street than the middle of their square. The door of the diner is not in the middle.
local NEAR = 6
Town.Doors = { Diner = { side = 7.6, out = 7.7 }, LaunderetteHouse = { side = 0, out = 7.4 } } :: { [string]: { side: number, out: number } }

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

local function apart(a: Rect, b: Rect, gap: number): boolean
	return math.abs(a.x - b.x) >= (a.w + b.w) / 2 + gap or math.abs(a.z - b.z) >= (a.d + b.d) / 2 + gap
end

-- How far a box is from the tower.
local function toTower(town: Town, box: Rect): number
	return math.sqrt(math.max(0, math.abs(box.x - town.x) - box.w / 2) ^ 2 + math.max(0, math.abs(box.z - town.z) - box.d / 2) ^ 2)
end

-- Fills a stretch of the edge with whole houses, a little wider or narrower than they are.
local function row(random: any, list: { Edge }, from: number, to: number, line: number, outX: number, outZ: number)
	local long = to - from
	if long < 24 then -- too narrow for a house: a bare brick wall, see Streets
		local at = (from + to) / 2
		table.insert(list, { kind = "Gable", x = if outX == 0 then at else line + outX * BACK, z = if outX == 0 then line + outZ * BACK else at, outX = outX, outZ = outZ, scale = long / 36 })
		return
	end
	local big, small, best = 0, 1, math.huge
	for a = 0, math.ceil(long / 60) do
		for b = 0, math.min(3, math.ceil(long / 36)) do
			local off = if a + b > 0 then math.abs(math.log(long / (a * 60 + b * 36))) + b * 0.02 else math.huge
			if off < best then
				big, small, best = a, b, off
			end
		end
	end
	local kinds, scale = {}, long / (big * 60 + small * 36)
	for i = 1, big + small do
		kinds[i] = if i <= big then "TownEdgeA" else HOUSES[random:NextInteger(2, 4)]
	end
	random:Shuffle(kinds)
	for _, kind in kinds do
		local half = (if kind == "TownEdgeA" then 60 else 36) * scale / 2
		local at = from + half
		table.insert(list, { kind = kind, x = if outX == 0 then at else line + outX * BACK, z = if outX == 0 then line + outZ * BACK else at, outX = outX, outZ = outZ, scale = scale })
		from += half * 2
	end
end

function Town.new(random: any, first: number, wide: number, deep: number): Town
	local left, right = {}, {} -- the capsule stands in front of squares 4 to 6
	for c = first + 1, first + wide - 2 do
		if c < 4 then
			table.insert(left, c)
		elseif c > 6 then
			table.insert(right, c)
		end
	end
	local cols = { left[random:NextInteger(1, #left)], right[random:NextInteger(1, #right)] }
	local top = random:NextInteger(2, deep - 3)
	local rows = { top, random:NextInteger(top + 2, deep - 1) }
	local xs, zs = { (middle(cols[1], 1)), (middle(cols[2], 1)) }, { (rows[1] - 0.5) * CELL, (rows[2] - 0.5) * CELL }
	local x1, x2, z2 = (first - 1) * CELL - HALF, (first - 1 + wide) * CELL - HALF, deep * CELL
	local town: Town = { first = first, wide = wide, deep = deep, cols = cols, rows = rows, xs = xs, zs = zs, x = xs[random:NextInteger(1, 2)], z = zs[random:NextInteger(1, 2)], blocks = {}, roads = {}, edges = {} }
	local across, down = { { first, cols[1] - 1 }, { cols[1] + 1, cols[2] - 1 }, { cols[2] + 1, first + wide - 1 } }, { { 1, rows[1] - 1 }, { rows[1] + 1, rows[2] - 1 }, { rows[2] + 1, deep } }
	for _, r in down do
		for _, c in across do
			table.insert(town.blocks, { c = c[1], r = r[1], w = c[2] - c[1] + 1, h = r[2] - r[1] + 1 })
		end
	end
	local out = Roads.Tunnel
	for _, x in xs do
		table.insert(town.roads, { x0 = x, z0 = -out, x1 = x, z1 = z2 + out, dx = 0, dz = 1, long = z2 + out * 2, round = if x == town.x then town.z + out else nil })
	end
	for _, z in zs do
		table.insert(town.roads, { x0 = x1 - out, z0 = z, x1 = x2 + out, z1 = z, dx = 1, dz = 0, long = x2 - x1 + out * 2, round = if z == town.z then town.x - x1 + out else nil })
	end
	-- The rows of houses all around, with a tunnel for each end of a street. The capsule comes in through a gap in the first one.
	for _, side in { { -1, 0, x1, 0, z2, zs, 2 }, { 1, 0, x2, 0, z2, zs, 2 }, { 0, 1, z2, x1 - 8, x2 + 8, xs, 0 }, { 0, -1, 0, x1 - 8, -20, xs, 0 }, { 0, -1, 0, 20, x2 + 8, xs, 0 } } :: { { any } } do
		local outX, outZ, line, from, to = side[1], side[2], side[3], side[4], side[5]
		for i, at in side[6] do
			if at > from and at < to then
				row(random, town.edges, from, at - 30, line, outX, outZ)
				table.insert(town.edges, { kind = "TownEdgeB", x = if outX == 0 then at else line + outX * BACK, z = if outX == 0 then line + outZ * BACK else at, outX = outX, outZ = outZ, scale = 1, road = side[7] + i })
				from = at + 30
			end
		end
		row(random, town.edges, from, to, line, outX, outZ)
	end
	return town
end

-- Where the cars are.
function Town.road(town: Town, x: number, z: number): boolean
	local far = math.sqrt((x - town.x) ^ 2 + (z - town.z) ^ 2)
	if far <= Town.Ring then
		return far > Town.Island
	end
	for i = 1, 2 do
		if math.abs(x - town.xs[i]) < Town.Road or math.abs(z - town.zs[i]) < Town.Road then
			return true
		end
	end
	return false
end

function Town.height(town: Town, x: number, z: number): number
	return if Town.road(town, x, z) then -Town.Kerb else 0
end

-- Does a box leave the road free?
function Town.clear(town: Town, box: Rect, margin: number?): boolean
	local edge = margin or 0.6
	for i = 1, 2 do
		if math.abs(box.x - town.xs[i]) < box.w / 2 + Town.Road + edge or math.abs(box.z - town.zs[i]) < box.d / 2 + Town.Road + edge then
			return math.sqrt((math.abs(box.x - town.x) + box.w / 2) ^ 2 + (math.abs(box.z - town.z) + box.d / 2) ^ 2) < Town.Island -- on the island
		end
	end
	return toTower(town, box) >= Town.Ring + edge
end

-- Gives every square its room. put, key and at belong to the board of Field. Returns the safe houses.
function Town.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local town: Town = board.town
	local function free(c: number, r: number): boolean
		return board.at[key(c, r)] == false
	end
	local function room(kind: string, c: number, r: number, w: number, h: number, full: boolean)
		put(board, kind, c, r, w, h, true)
		board.rooms[#board.rooms].full = full or nil
	end
	put(board, "Entrance", 4, 1, 3, 1, true)
	for _, c in town.cols do
		for _, r in town.rows do
			local x, z = middle(c, r)
			local round = x == town.x and z == town.z
			room(if round then "Round" else "Crossing", c, r, 1, 1, round)
		end
	end
	for _, c in town.cols do
		for _, span in { { 1, town.rows[1] - 1 }, { town.rows[1] + 1, town.rows[2] - 1 }, { town.rows[2] + 1, town.deep } } do
			room("Street", c, span[1], 1, span[2] - span[1] + 1, false)
		end
	end
	for _, r in town.rows do
		for _, span in { { town.first, town.cols[1] - 1 }, { town.cols[1] + 1, town.cols[2] - 1 }, { town.cols[2] + 1, town.first + town.wide - 1 } } do
			room("Street", span[1], r, span[2] - span[1] + 1, 1, false)
		end
	end
	local function corner(c: number, r: number): boolean -- touches the round square
		local x, z = middle(c, r)
		return math.abs(x - town.x) < CELL * 1.5 and math.abs(z - town.z) < CELL * 1.5
	end
	local function streets(c: number, r: number): { { number } }
		local list = {}
		for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
			local there = board.at[key(c + way[1], r + way[2])]
			if there and there.kind == "Street" then
				table.insert(list, way)
			end
		end
		return list
	end

	-- The cinema, two squares wide. With a courtyard behind it if there is one to be had.
	local best, spots = 0, {}
	for c = 1, GRID do
		for r = 1, GRID do
			for _, way in if free(c, r) and not corner(c, r) then streets(c, r) else {} do
				local c2, r2 = c + math.abs(way[2]), r + math.abs(way[1])
				if free(c2, r2) and not corner(c2, r2) then
					local score = 1 + (if free(c - way[1], r - way[2]) then 1 else 0) + (if free(c2 - way[1], r2 - way[2]) then 1 else 0)
					if score > best then
						best, spots = score, {}
					end
					if score == best then
						table.insert(spots, { c, r, way[1], way[2] })
					end
				end
			end
		end
	end
	if #spots == 0 then
		return nil
	end
	local at = spots[random:NextInteger(1, #spots)]
	room("Cinema", at[1], at[2], 1 + math.abs(at[4]), 1 + math.abs(at[3]), true)
	board.rooms[#board.rooms].way = { at[3], at[4] }

	local homes, tries = {}, 0
	local want, turn = random:NextInteger(land.homes[1], land.homes[2]), random:NextInteger(0, 1)
	while #homes < want and tries < 200 do
		tries += 1
		local c, r = random:NextInteger(1, GRID), random:NextInteger(1, GRID)
		if not free(c, r) or corner(c, r) then
			continue
		end
		local ways, fine = streets(c, r), true
		for _, home in homes do
			fine = fine and math.max(math.abs(home.c - c), math.abs(home.r - r)) >= 3
		end
		if not fine or #ways == 0 then
			continue
		end
		local way = ways[random:NextInteger(1, #ways)]
		local x, z = middle(c, r)
		put(board, "Home", c, r, 1, 1, false)
		board.rooms[#board.rooms].full = true -- hunters may walk round it, but not in
		local kind = land.houses[(#homes + turn) % #land.houses + 1]
		local door = Town.Doors[kind]
		x, z = x + way[1] * NEAR, z + way[2] * NEAR
		table.insert(homes, {
			c = c, r = r, x = x, z = z, outX = way[1], outZ = way[2], room = #board.rooms, kind = kind,
			doorX = x + way[1] * door.out - way[2] * door.side, doorZ = z + way[2] * door.out + way[1] * door.side,
		})
	end
	if #homes < land.homes[1] then
		return nil
	end

	local squares = {}
	for c = 1, GRID do
		for r = 1, GRID do
			if free(c, r) and not corner(c, r) and #streets(c, r) > 0 then
				table.insert(squares, { c, r })
			end
		end
	end
	if #squares == 0 then
		return nil
	end
	local square = squares[random:NextInteger(1, #squares)]
	room("Fountain", square[1], square[2], 1, 1, true)
	for r = 1, GRID do
		for c = 1, GRID do
			if free(c, r) then
				room(land.rest, c, r, 1, 1, false)
			end
		end
	end
	return homes
end

-- The first block with a courtyard that a hunter cannot get into, or that has only one way in. steps: what a hunter can reach.
function Town.narrow(town: Town, rooms: { any }, steps: { [number]: number }): number?
	local yards = {}
	for _, room in rooms do
		if room.kind == "Yard" then
			yards[room.r * 100 + room.c] = true
		end
	end
	for index, block in town.blocks do
		local c1, c2 = (block.c - 1) * CELL / STEP, (block.c - 1 + block.w) * CELL / STEP
		local r1, r2 = (block.r - 1) * CELL / STEP, (block.r - 1 + block.h) * CELL / STEP
		for c = block.c, block.c + block.w - 1 do
			for r = block.r, block.r + block.h - 1 do
				local found = not yards[r * 100 + c]
				for x = (c - 1) * CELL / STEP + 3, if found then 0 else (c - 1) * CELL / STEP + 17 do
					for z = (r - 1) * CELL / STEP + 3, (r - 1) * CELL / STEP + 17 do
						found = found or steps[z * SIDE + x + 1] ~= nil
					end
				end
				if not found then
					return index
				end
			end
		end
		local seen: { [number]: boolean } = {}
		for row = r1, r2 do
			for column = c1, c2 do
				local start = row * SIDE + column + 1
				if seen[start] or not steps[start] then
					continue
				end
				local queue, head, touched = { start }, 1, {} :: { [number]: boolean }
				seen[start] = true
				while head <= #queue do
					local id = queue[head]
					head += 1
					local x, z = (id - 1) % SIDE, (id - 1) // SIDE
					touched[id] = true
					for i = 1, 4 do
						local nx, nz = x + (if i == 1 then 1 elseif i == 2 then -1 else 0), z + (if i == 3 then 1 elseif i == 4 then -1 else 0)
						local to = nz * SIDE + nx + 1
						if nx >= c1 and nx <= c2 and nz >= r1 and nz <= r2 and steps[to] and not seen[to] then
							seen[to] = true
							table.insert(queue, to)
						end
					end
				end
				if #queue < 40 then -- a strip in front of a house is no courtyard
					continue
				end
				local ways = 0
				for _, side in { { true, c1, r1, r2 }, { true, c2, r1, r2 }, { false, r1, c1, c2 }, { false, r2, c1, c2 } } :: { { any } } do
					local last = false
					for i = side[3], side[4] do
						local open = touched[if side[1] then i * SIDE + side[2] + 1 else side[2] * SIDE + i + 1] == true
						ways += if open and not last then 1 else 0
						last = open
					end
				end
				if ways < 2 then
					return index
				end
			end
		end
	end
	return nil
end

local function boxOf(kind: string, x: number, z: number, outX: number, outZ: number): Rect
	local solid = Furniture.List[kind].block :: { number }
	local flat = outX ~= 0
	return { x = x + outX * solid[3], z = z + outZ * solid[3], w = if flat then solid[6] else solid[4], d = if flat then solid[4] else solid[6], h = solid[5] }
end

-- Rows of houses along the pavements. taken: what stands already. look: what a hunter can reach with these boxes in the way.
local function houses(random: any, town: Town, board: any, homes: { any }, taken: { Rect }, look: ({ any }) -> { [number]: number }): { House }?
	local list: { House } = {}
	local x1, x2, z2 = (town.first - 1) * CELL - HALF, (town.first - 1 + town.wide) * CELL - HALF, town.deep * CELL
	local sides = {}
	for index, block in town.blocks do
		local left, top = (block.c - 1) * CELL - HALF, (block.r - 1) * CELL
		for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
			local c, r = if way[1] > 0 then block.c + block.w else block.c - 1, if way[2] > 0 then block.r + block.h else block.r - 1
			if (way[1] ~= 0 and table.find(town.cols, c)) or (way[2] ~= 0 and table.find(town.rows, r)) then
				table.insert(sides, { block = index, outX = way[1], outZ = way[2], from = if way[1] == 0 then left else top, long = (if way[1] == 0 then block.w else block.h) * CELL,
					line = if way[1] == 0 then top + (if way[2] > 0 then block.h * CELL else 0) else left + (if way[1] > 0 then block.w * CELL else 0) })
			end
		end
	end
	random:Shuffle(sides)
	local function fits(house: House, mates: { House }): boolean
		local box = house.box
		if box.x - box.w / 2 < x1 + 4.6 or box.x + box.w / 2 > x2 - 4.6 or box.z - box.d / 2 < 4.6 or box.z + box.d / 2 > z2 - 4.6 or toTower(town, box) < FREE then
			return false
		end
		if not apart(box, { x = 0, z = CELL / 2, w = CELL * 3, d = CELL }, 0) then -- the capsule opens to a free square
			return false
		end
		for _, home in homes do
			local x, z = middle(home.c, home.r)
			if not apart(box, { x = x, z = z, w = CELL, d = CELL }, 3) then
				return false
			end
		end
		for _, other in taken do
			if not apart(box, other, Town.Gap) then
				return false
			end
		end
		for _, other in list do
			if not apart(box, other.box, if table.find(mates, other) then 0.2 else Town.Gap) then
				return false
			end
		end
		return true
	end
	local last = ""
	for _, side in sides do
		local at, mates = random:NextNumber(0.2, 6), {} :: { House }
		local most = random:NextInteger(1, 3)
		while at + WIDE <= side.long do
			local kind = last
			while kind == last do
				kind = HOUSES[random:NextInteger(1, #HOUSES)]
			end
			local along = side.from + at + WIDE / 2
			local x, z = if side.outX == 0 then along else side.line - side.outX * BACK, if side.outX == 0 then side.line - side.outZ * BACK else along
			local house: House = { kind = kind, x = x, z = z, outX = side.outX, outZ = side.outZ, box = boxOf(kind, x, z, side.outX, side.outZ), block = side.block }
			if fits(house, mates) then
				table.insert(list, house)
				table.insert(mates, house)
				last = kind
				at += WIDE
				if #mates >= most then
					at += Town.Gap + random:NextNumber(0, 8)
					mates, most = {}, random:NextInteger(1, 3)
				end
			else
				at += if #mates > 0 then Town.Gap else 4
				mates = {}
			end
		end
	end
	-- Houses go again until every courtyard can be reached from two sides.
	while true do
		local boxes = table.clone(taken) :: { any }
		for _, house in list do
			table.insert(boxes, house.box)
		end
		local bad = Town.narrow(town, board.rooms, look(boxes))
		if not bad then
			return list
		end
		local there = {}
		for i, house in list do
			if house.block == bad then
				table.insert(there, i)
			end
		end
		if #there == 0 then
			return nil
		end
		table.remove(list, there[random:NextInteger(1, #there)])
	end
end

export type Try = (kind: string, x: number, z: number, angle: number, room: number, first: number?, host: number?, gap: number?) -> boolean

-- Everything that belongs to the streets, before Field fills the courtyards.
function Town.furnish(random: any, board: any, homes: { any }, key: (number, number) -> number, try: Try, look: ({ any }) -> { [number]: number }): boolean
	local town: Town = board.town
	local function roomAt(x: number, z: number): any
		return board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
	end
	local taken: { Rect } = {}
	for _, room in board.rooms do
		local kind, x, z, outX, outZ = nil :: string?, room.box.x, room.box.z, 0, 1
		if room.kind == "Round" then
			kind = "ClockTower"
		elseif room.kind == "Fountain" then
			kind = "StoneFountain"
		elseif room.kind == "Cinema" then
			kind, outX, outZ = "Cinema", room.way[1], room.way[2]
			x, z = x + outX * 4.4, z + outZ * 4.4 -- its steps end at the pavement
		end
		if kind then
			if not try(kind, x, z, math.atan2(outX, outZ), room.id) then
				return false
			end
			table.insert(taken, boxOf(kind, x, z, outX, outZ))
		end
	end
	local list = houses(random, town, board, homes, taken, look)
	if not list then
		return false
	end
	for _, house in list do
		if not try(house.kind, house.x, house.z, math.atan2(house.outX, house.outZ), roomAt(house.x, house.z).id, 1) then
			return false
		end
	end

	-- What stands on the pavement keeps the gaps between the houses open: right in front of a house, or far from all of them.
	local function put(kind: string, x: number, z: number, outX: number, outZ: number): boolean
		local solid = Furniture.List[kind].block :: { number }
		local box = { x = x, z = z, w = if outX == 0 then solid[4] else solid[6], d = if outX == 0 then solid[6] else solid[4] }
		local front = false
		for _, house in list do
			if not apart(box, house.box, 15.4) then
				local off, half = if house.outX == 0 then math.abs(x - house.x) else math.abs(z - house.z), if house.outX == 0 then box.w / 2 else box.d / 2
				if off + half > 17 or (x - house.x) * house.outX + (z - house.z) * house.outZ < 0 then
					return false
				end
				front = true
			end
		end
		local room = roomAt(x, z)
		return room ~= nil and room ~= false and try(kind, x, z, math.atan2(outX, outZ), room.id, nil, nil, if front then 4 else nil)
	end
	-- off: from the middle of the street. side: 1 or -1. It looks at the road.
	local function beside(kind: string, road: Roads.Road, side: number, along: number, off: number): boolean
		local rx, rz = road.dz * side, -road.dx * side
		return put(kind, road.x0 + road.dx * along + rx * off, road.z0 + road.dz * along + rz * off, -rx, -rz)
	end
	local boxes = 0
	for _, road in town.roads do -- a box to call a taxi on both sides of every street
		local count = 0
		for _, side in { 1, -1 } do
			for _ = 1, 40 do
				if beside("CallBox", road, side, random:NextNumber(30, road.long - 30), 17.4) then
					count += 1
					break
				end
			end
		end
		boxes += count
		if count == 0 then
			return false
		end
	end
	if boxes < 7 then
		return false
	end
	for _, one in { { "SubwayStairs", 8 }, { "PaperKiosk", 7 }, { "SubwayStairs", 8 }, { "PaperKiosk", 7 } } :: { { any } } do -- on free corners
		for _ = 1, 24 do
			if beside(one[1], town.roads[random:NextInteger(1, 4)], random:NextInteger(0, 1) * 2 - 1, random:NextNumber(30, 300), Town.Walk + one[2]) then
				break
			end
		end
	end
	for _, x in town.xs do
		for _, z in town.zs do
			local round = x == town.x and z == town.z
			local far = if round then 21.8 else 12.9
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					if round or sx == sz then
						put(if round then "OldStreetLamp" else "TrafficLight", x + sx * far, z + sz * far, 0, -sz)
					end
				end
			end
		end
	end
	for _ = 1, 3 do
		for _ = 1, 30 do
			if beside("BusShelter", town.roads[random:NextInteger(1, 4)], random:NextInteger(0, 1) * 2 - 1, random:NextNumber(40, 290), 15) then
				break
			end
		end
	end
	for _, road in town.roads do
		for _, side in { 1, -1 } do
			for along = 30 + side * 5, road.long - 24, 36 do
				for _, slide in { 0, 6, -6 } do
					if beside("OldStreetLamp", road, side, along + slide, 12.7) then
						break
					end
				end
				local roll = random:NextNumber()
				if roll < 0.75 then
					beside(if roll < 0.5 then "PavementTree" else "RedHydrant", road, side, along + 18, if roll < 0.5 then 14.6 else 13)
				end
			end
		end
	end
	return true
end

return Town
