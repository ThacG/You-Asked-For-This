--!strict
-- Plans a supermarket from a seed. Pure rules: no parts, no players, so a hundred shops can be checked in a test.
-- Map space is the same as every contract map: X runs left to right, Z runs away from the capsule door at 0,0.
-- The shop is a 9 x 9 grid of 40 stud squares. Rooms are packed against each other and the rest of the grid stays empty.
export type Rect = { x: number, z: number, w: number, d: number } -- the middle, then the size along X and Z
export type Kind = { name: string, w: number, h: number, wide: boolean, color: string, sign: string? }
export type Room = { id: number, kind: string, wide: boolean, full: boolean?, c: number, r: number, w: number, h: number, box: Rect }
export type Link = { a: number, b: number, kind: "Open" | "Wide" | "Door", x: number, z: number, along: "X" | "Z", width: number }
export type Thing = { kind: string, room: number, x: number, z: number, w: number, d: number, h: number, turn: number? } -- turn: which way it looks, where that is fixed by the plan
export type Spot = { room: number, x: number, z: number, walk: number } -- walk: steps on foot from the capsule, in studs
export type Plan = {
	seed: number, tries: number, rooms: { Room }, links: { Link }, walls: { Rect }, things: { Thing },
	loot: { Spot }, hides: { Spot }, food: { Spot }, chicken: Spot, hunter: Spot, farthest: number, seconds: number,
}

local Layout = {}

local CELL, GRID = 40, 9
local HALF = CELL * GRID / 2
local WALL = 1
Layout.Cell, Layout.Grid, Layout.Half, Layout.Wall = CELL, GRID, HALF, WALL
Layout.Width = { Open = CELL, Wide = 26, Door = 6 } -- the dinosaur needs 14, so staff doors keep it out
Layout.Niche = { w = 40, d = 24.5 } -- the capsule stands in here, in front of the entrance
Layout.Body = { Player = 2, Hunter = 6 } -- how much room a body needs on each side
Layout.Safe = 120 -- nothing dangerous starts closer than this to the capsule, or to the chicken
Layout.Speed = 16
Layout.Slack = 2.5 -- the clock is at least this many times the longest walk there and back
Layout.Seconds = { 240, 360 }
Layout.MaxTries = 8
Layout.SpareSeed = 7 -- a shop that is known to pass, checked by the tests

-- Wide rooms are for everyone. The others have staff doors the dinosaur cannot use.
Layout.Kinds = {
	Entrance = { name = "ENTRANCE", w = 3, h = 1, wide = true, color = "9FD8C0" },
	Checkouts = { name = "CHECKOUTS", w = 3, h = 1, wide = true, color = "B9C7D6" },
	Aisles = { name = "AISLE", w = 2, h = 2, wide = true, color = "A7C4CF" },
	Produce = { name = "FRUIT AND VEG", w = 2, h = 2, wide = true, color = "A9CF9B" },
	Freezers = { name = "FROZEN", w = 2, h = 2, wide = true, color = "BFE3F2" },
	Bakery = { name = "BAKERY", w = 2, h = 1, wide = true, color = "E8C795" },
	Butcher = { name = "MEAT AND FISH", w = 2, h = 1, wide = true, color = "E3A9A3" },
	Warehouse = { name = "WAREHOUSE", w = 3, h = 2, wide = true, color = "A39C91" },
	Dock = { name = "LOADING DOCK", w = 2, h = 1, wide = true, color = "8F8B86" },
	WalkIn = { name = "WALK-IN FREEZER", w = 1, h = 1, wide = false, color = "D6F0FA" },
	Security = { name = "SECURITY", w = 1, h = 1, wide = false, color = "8D93B8" },
	Electrical = { name = "ELECTRICAL", w = 1, h = 1, wide = false, color = "C9BB62" },
	Manager = { name = "MANAGER", w = 1, h = 1, wide = false, color = "B88F6D" },
	Break = { name = "BREAK ROOM", w = 1, h = 1, wide = false, color = "C6A6C9" },
	Toilets = { name = "TOILETS", w = 1, h = 1, wide = false, color = "C8DCDC" },
	Corridor = { name = "STAFF ONLY", w = 1, h = 1, wide = false, color = "77808C" },
} :: { [string]: Kind }

type Random = any

local function boxOf(c: number, r: number, w: number, h: number): Rect
	return { x = (c - 1 + w / 2) * CELL - HALF, z = (r - 1 + h / 2) * CELL, w = w * CELL, d = h * CELL }
end

local function shuffle(random: Random, list: { any }): { any }
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- Step 1 and 2: which rooms, and where ------------------------------------------------------------------------

type Board = { rooms: { Room }, at: { [number]: number } }

local function key(c: number, r: number): number
	return (r - 1) * GRID + c
end

local function roomAt(board: Board, c: number, r: number): Room?
	if c < 1 or r < 1 or c > GRID or r > GRID then
		return nil
	end
	local id = board.at[key(c, r)]
	return if id then board.rooms[id] else nil
end

local function put(board: Board, kind: string, c: number, r: number, w: number, h: number): Room
	local room: Room = { id = #board.rooms + 1, kind = kind, wide = Layout.Kinds[kind].wide, c = c, r = r, w = w, h = h, box = boxOf(c, r, w, h) }
	table.insert(board.rooms, room)
	for x = c, c + w - 1 do
		for z = r, r + h - 1 do
			board.at[key(x, z)] = room.id
		end
	end
	return room
end

-- The rooms along the edge of a block of squares, counted once for every square of shared wall.
local function around(board: Board, c: number, r: number, w: number, h: number): { [Room]: number }
	local found: { [Room]: number } = {}
	local function look(x: number, z: number)
		local room = roomAt(board, x, z)
		if room then
			found[room] = (found[room] or 0) + 1
		end
	end
	for x = c, c + w - 1 do
		look(x, r - 1)
		look(x, r + h)
	end
	for z = r, r + h - 1 do
		look(c - 1, z)
		look(c + w, z)
	end
	return found
end

-- Puts a room in the free place with the best score. False when nothing fits.
local function fit(board: Board, random: Random, kind: string, score: ({ [Room]: number }, number, number) -> number?): boolean
	local spec = Layout.Kinds[kind]
	local best, bestScore = nil, -math.huge
	for _, turned in if spec.w == spec.h then { false } else { false, true } do
		local w, h = if turned then spec.h else spec.w, if turned then spec.w else spec.h
		for c = 1, GRID - w + 1 do
			for r = 1, GRID - h + 1 do
				local free = true
				for x = c, c + w - 1 do
					for z = r, r + h - 1 do
						free = free and board.at[key(x, z)] == nil
					end
				end
				if free then
					local value = score(around(board, c, r, w, h), c + (w - 1) / 2, r + (h - 1) / 2)
					if value then
						value += random:NextNumber(0, 4)
						if value > bestScore then
							best, bestScore = { c, r, w, h }, value
						end
					end
				end
			end
		end
	end
	if best then
		put(board, kind, best[1], best[2], best[3], best[4])
	end
	return best ~= nil
end

local function placeRooms(random: Random): Board?
	local board: Board = { rooms = {}, at = {} }
	put(board, "Entrance", 4, 1, 3, 1)
	put(board, "Checkouts", 4, 2, 3, 1)

	-- Departments want two or more wide neighbours, so a chase always has another way out.
	local function department(near: { [Room]: number }): number?
		local sides, wide = 0, 0
		for room, count in near do
			if room.wide and room.kind ~= "Entrance" then
				wide += 1
				sides += count
			end
		end
		return if wide == 0 then nil else math.min(wide, 3) * 1.6 + math.min(sides, 4) * 0.5
	end
	local list = { "Produce", "Aisles", "Aisles" }
	for _ = 1, random:NextInteger(0, 2) do
		table.insert(list, "Aisles")
	end
	for _, maybe in { { "Freezers", 0.75 }, { "Bakery", 0.85 }, { "Butcher", 0.85 } } :: { { any } } do
		if random:NextNumber() < maybe[2] then
			table.insert(list, maybe[1])
		end
	end
	for _, kind in shuffle(random, list) do
		if not fit(board, random, kind, department) then
			return nil
		end
	end
	if not fit(board, random, "Warehouse", function(near, _c, r)
		local base = department(near)
		return if base and r >= 4 then base + r * 0.5 else nil
	end) then
		return nil
	end
	if random:NextNumber() < 0.75 then
		fit(board, random, "Dock", function(near)
			local wide, store = 0, false
			for room in near do
				wide += if room.wide then 1 else 0
				store = store or room.kind == "Warehouse"
			end
			return if store and wide >= 2 then wide else nil
		end)
	end

	local function staff(near: { [Room]: number }): number?
		local wide = 0
		for room in near do
			if room.kind == "Entrance" then
				return nil -- keep the front clear
			end
			wide += if room.wide then 1 else 0
		end
		return if wide == 0 then nil else wide * 1.2
	end
	local small = { "Electrical" }
	local offices = shuffle(random, { "Manager", "Break", "Toilets" })
	for i = 1, random:NextInteger(1, 2) do
		table.insert(small, offices[i])
	end
	if random:NextNumber() < 0.6 then
		table.insert(small, "Security")
	end
	if random:NextNumber() < 0.7 then
		table.insert(small, "WalkIn")
	end
	for _, kind in small do
		if not fit(board, random, kind, staff) and kind == "Electrical" then
			return nil
		end
	end
	-- Shortcuts: empty squares that touch rooms which are otherwise not next to each other.
	for _ = 1, random:NextInteger(2, 4) do
		fit(board, random, "Corridor", function(near)
			local rooms: { Room } = {}
			for room in near do
				if room.kind == "Entrance" then
					return nil
				elseif room.kind ~= "WalkIn" then
					table.insert(rooms, room)
				end
			end
			if #rooms < 2 then
				return nil
			end
			local apart = 0
			for i, a in rooms do
				for j = i + 1, #rooms do
					if not around(board, a.c, a.r, a.w, a.h)[rooms[j]] then
						apart += 1
					end
				end
			end
			return if apart == 0 then nil else apart * 1.5
		end)
	end
	return board
end

-- Step 3: how rooms connect ------------------------------------------------------------------------------------

type Side = { x: number, z: number, along: "X" | "Z" }

local function link(board: Board, random: Random): { Link }
	local shared: { [number]: { a: Room, b: Room, sides: { Side } } } = {}
	local order: { number } = {}
	local function touch(a: Room?, b: Room?, x: number, z: number, along: "X" | "Z")
		if a and b and a ~= b then
			local low, high = if a.id < b.id then a else b, if a.id < b.id then b else a
			local id = low.id * 100 + high.id
			if not shared[id] then
				shared[id] = { a = low, b = high, sides = {} }
				table.insert(order, id)
			end
			table.insert(shared[id].sides, { x = x, z = z, along = along })
		end
	end
	for c = 1, GRID do
		for r = 1, GRID do
			touch(roomAt(board, c, r), roomAt(board, c + 1, r), c * CELL - HALF, (r - 0.5) * CELL, "Z")
			touch(roomAt(board, c, r), roomAt(board, c, r + 1), (c - 0.5) * CELL - HALF, r * CELL, "X")
		end
	end
	local links: { Link } = {}
	local doors: { [number]: number } = {}
	local exits: { [number]: number } = {}
	local spares: { { any } } = {} -- departments that touch but were left apart
	local function open(a: Room, b: Room, kind: any, side: Side)
		table.insert(links, { a = a.id, b = b.id, kind = kind, x = side.x, z = side.z, along = side.along, width = (Layout.Width :: any)[kind] })
	end
	for _, id in shuffle(random, order) do
		local a, b, sides = shared[id].a, shared[id].b, shuffle(random, shared[id].sides)
		local count, kind = 0, "Wide" :: any
		if a.wide and b.wide then
			if a.kind == "Entrance" or b.kind == "Entrance" then
				count = #sides
			elseif a.kind == b.kind then
				count, kind = #sides, "Open" -- two aisle blocks run into each other
			elseif random:NextNumber() < 0.85 then
				count = if random:NextNumber() < 0.5 then #sides else 1
			end
		else
			kind = "Door"
			local limit = if a.kind == "WalkIn" or b.kind == "WalkIn" then 1 else 3
			local most = math.max(doors[a.id] or 0, doors[b.id] or 0)
			local small = if a.wide then b else a
			local plain = a.kind ~= "Entrance" and b.kind ~= "Entrance"
			count = if plain and (doors[small.id] or 0) < limit and (limit > 1 or most < 9) then 1 else 0
			if count > 0 then
				doors[small.id] = (doors[small.id] or 0) + 1
			end
		end
		for i = 1, count do
			open(a, b, kind, sides[i])
		end
		if a.wide and b.wide then
			if count > 0 then
				exits[a.id], exits[b.id] = (exits[a.id] or 0) + 1, (exits[b.id] or 0) + 1
			else
				table.insert(spares, { a, b, sides[1] })
			end
		end
	end
	for _, spare in spares do -- nobody is left with a single way out if there is a wall to open
		local a, b = spare[1], spare[2]
		if (exits[a.id] or 0) < 2 or (exits[b.id] or 0) < 2 then
			open(a, b, "Wide", spare[3])
			exits[a.id], exits[b.id] = (exits[a.id] or 0) + 1, (exits[b.id] or 0) + 1
		end
	end
	return links
end

-- Walls stand on every edge between two different squares, less the openings. Straight runs become one wall.
local function buildWalls(board: Board, links: { Link }): { Rect }
	local gaps: { [string]: Link } = {}
	for _, item in links do
		gaps[`{item.along}{item.x},{item.z}`] = item
	end
	local walls: { Rect } = {}
	local function line(along: "X" | "Z", fixed: number, first: (number) -> Room?, second: (number) -> Room?)
		local from: number? = nil
		local function close(at: number)
			if from and at - from > 0.01 then
				local middle, long = (from + at) / 2, at - from
				table.insert(walls, if along == "X" then { x = middle, z = fixed, w = long + WALL, d = WALL } else { x = fixed, z = middle, w = WALL, d = long + WALL })
			end
			from = nil
		end
		local base = if along == "X" then -HALF else 0
		for i = 1, GRID do
			local start = base + (i - 1) * CELL
			local a, b = first(i), second(i)
			local mid = start + CELL / 2
			local gap = gaps[if along == "X" then `X{mid},{fixed}` else `Z{fixed},{mid}`]
			local front = along == "X" and fixed == 0 and math.abs(mid) < 1 -- the capsule stands here
			if a == b or front then
				close(start)
			else
				from = from or start
				if gap then
					close(mid - gap.width / 2)
					from = mid + gap.width / 2
				end
			end
		end
		close(base + GRID * CELL)
	end
	for i = 0, GRID do
		line("Z", i * CELL - HALF, function(r)
			return roomAt(board, i, r)
		end, function(r)
			return roomAt(board, i + 1, r)
		end)
		line("X", i * CELL, function(c)
			return roomAt(board, c, i)
		end, function(c)
			return roomAt(board, c, i + 1)
		end)
	end
	local niche = Layout.Niche
	for _, side in { -1, 1 } do
		table.insert(walls, { x = side * niche.w / 2, z = -niche.d / 2, w = WALL, d = niche.d + WALL })
	end
	table.insert(walls, { x = 0, z = -niche.d, w = niche.w + WALL, d = WALL })
	return walls
end

-- Step 4 and 5: what stands in each room -----------------------------------------------------------------------

local function furnish(random: Random, rooms: { Room }): { Thing }
	local things: { Thing } = {}
	for _, room in rooms do
		-- Furniture is planned along the long side of the room, then turned if the room stands the other way.
		local box = room.box
		local turned = if box.w == box.d then random:NextInteger(0, 1) == 1 else box.d > box.w
		local long, deep = math.max(box.w, box.d), math.min(box.w, box.d)
		local function add(kind: string, u: number, v: number, w: number, d: number, h: number)
			table.insert(things, if turned
				then { kind = kind, room = room.id, x = box.x + v, z = box.z + u, w = d, d = w, h = h }
				else { kind = kind, room = room.id, x = box.x + u, z = box.z + v, w = w, d = d, h = h })
		end
		local kind = room.kind
		if kind == "Entrance" then
			for _, side in { -1, 1 } do
				add("Trolleys", side * 51, -14, 12, 4, 4)
				add("Basket", side * 34, -15, 3, 3, 3)
			end
		elseif kind == "Checkouts" then
			for i = -2, 2 do
				if i ~= 0 or random:NextNumber() < 0.5 then
					if turned then
						add("Till", i * 20, 0, 10, 4, 4)
					else
						add("Till", i * 20, 0, 4, 10, 4)
					end
				end
			end
		elseif kind == "Aisles" or kind == "Freezers" then
			local name = if kind == "Aisles" then "Shelf" else "Freezer"
			local missing = random:NextInteger(1, 6) -- one shelf is left out, so no two blocks feel the same
			local index = 0
			for row = -1, 1 do
				for _, side in { -1, 1 } do
					index += 1
					if index ~= missing then
						add(name, side * 16, row * 19, 18, 5, if kind == "Freezers" then 4 elseif random:NextNumber() < 0.25 then 4.5 else 9)
					end
				end
			end
		elseif kind == "Produce" then
			for _, u in { -20, 0, 20 } do
				for _, v in { -20, 0, 20 } do
					if random:NextNumber() < 0.8 then
						add("Crate", u, v, 6, 6, 3)
					end
				end
			end
		elseif kind == "Bakery" or kind == "Butcher" then
			add("Counter", -17, 2, 16, 4, 4)
			add("Counter", 17, 2, 16, 4, 4)
			add(if kind == "Bakery" then "Oven" else "Fridge", if random:NextInteger(0, 1) == 1 then 34 else -34, -15, 8, 6, 9)
		elseif kind == "Warehouse" then
			for _, u in { -38, 0, 38 } do
				for _, v in { -13, 13 } do
					if random:NextNumber() < 0.9 then
						add("Rack", u, v, 20, 6, 14)
					end
				end
			end
			add("Pallet", random:NextInteger(-1, 1) * 19, 0, 5, 5, 3)
		elseif kind == "Dock" then
			add("Pallet", -22, -11, 7, 7, 5)
			add("Pallet", 24, 11, 6, 6, 4)
		elseif kind == "Corridor" then
			add("Locker", random:NextInteger(0, 1) * 26 - 13, -13, 6, 4, 8)
		elseif kind == "WalkIn" then
			add("Rack", -14, -12, 5, 12, 9)
			add("Rack", 14, 12, 5, 12, 9)
		else -- offices
			add("Desk", random:NextInteger(-1, 1) * 3, 0, 9, 5, 3.4)
			add("Locker", -13, -13, 5, 5, 8)
			add("Locker", 13, 13, 5, 5, 8)
		end
		-- A few loose displays by the walls of the big rooms. Low, so they can be hidden behind and seen over.
		if room.wide and long * deep >= CELL * CELL * 3 and kind ~= "Entrance" and kind ~= "Checkouts" then
			for _, side in { -1, 1 } do
				if random:NextNumber() < 0.6 then
					add("Display", side * (long / 2 - 4), random:NextInteger(0, 1) * (deep - 8) - (deep / 2 - 4), 4, 4, 3.5)
				end
			end
		end
	end
	return things
end

-- Step 7, the check: walk the whole shop on a grid of points 2 studs apart ----------------------------------------

local STEP = 2
local SIDE = GRID * CELL / STEP + 1
Layout.Step, Layout.Side = STEP, SIDE

local function pointAt(x: number, z: number): number
	return math.round(z / STEP) * SIDE + math.round((x + HALF) / STEP) + 1
end

type Shop = { rooms: { Room }, walls: { Rect }, things: { Thing }, rows: number?, portals: { any }? } -- rows: more than the usual ones where a building has several storeys, portals: the stairs between them, see Storeys

-- Which points a body of this size cannot stand on. Things lower than `from` are ignored, which gives what blocks a view.
function Layout.blocked(plan: Shop, body: number, from: number?): { boolean }
	local rows = plan.rows or SIDE
	local blocked = table.create(SIDE * rows, true) :: { boolean }
	local function paint(x: number, z: number, w: number, d: number, value: boolean)
		local x1, x2 = math.max(0, math.ceil((x - w / 2 + HALF) / STEP)), math.min(SIDE - 1, math.floor((x + w / 2 + HALF) / STEP))
		local z1, z2 = math.max(0, math.ceil((z - d / 2) / STEP)), math.min(rows - 1, math.floor((z + d / 2) / STEP))
		for row = z1, z2 do
			for column = x1, x2 do
				blocked[row * SIDE + column + 1] = value
			end
		end
	end
	for _, room in plan.rooms do
		paint(room.box.x, room.box.z, room.box.w, room.box.d, false)
	end
	local edge = body * 2 - 0.02 -- touching is fine
	for _, item in plan.walls do
		paint(item.x, item.z, item.w + edge, item.d + edge, true)
	end
	for _, item in plan.things do
		if item.h >= (from or 0) then
			paint(item.x, item.z, item.w + edge, item.d + edge, true)
		end
	end
	for _, item in if body == 0 then (plan :: any).curtains or {} else {} do -- one walks through a curtain, but nobody sees through it
		paint(item.x, item.z, item.w, item.d, true)
	end
	return blocked
end

-- Where stairs lead: from a point at the end of a stairwell to the one behind the wall, on the next storey, and back.
function Layout.portals(plan: any, blocked: { boolean }): { [number]: number }?
	if not plan.portals or #plan.portals == 0 then
		return nil
	end
	local list: { [number]: number } = {}
	for _, one in plan.portals do
		local a, b = pointAt(one.ax, one.az), pointAt(one.bx, one.bz)
		if not blocked[a] and not blocked[b] then
			list[a], list[b] = b, a
		end
	end
	return list
end

-- Steps from the capsule door to every point a body of this size can reach, in studs. Unreachable points are missing.
function Layout.walk(plan: Shop, body: number): { [number]: number }
	local blocked = Layout.blocked(plan, body)
	local steps: { [number]: number } = {}
	local first = pointAt(0, 8)
	if blocked[first] then
		return steps
	end
	steps[first] = 8
	local portals = Layout.portals(plan, blocked) or {}
	local queue, head = { first }, 1
	while head <= #queue do
		local at = queue[head]
		head += 1
		local column = (at - 1) % SIDE
		local far = steps[at] + STEP
		for i = 1, 4 do
			local to = if i == 1 then at - SIDE elseif i == 2 then at + SIDE elseif i == 3 then at - 1 else at + 1
			local inside = if i == 3 then column > 0 elseif i == 4 then column < SIDE - 1 else to >= 1 and to <= #blocked
			if inside and not blocked[to] and not steps[to] then
				steps[to] = far
				table.insert(queue, to)
			end
		end
		local beyond = portals[at]
		if beyond and not steps[beyond] then
			steps[beyond] = far + 14
			table.insert(queue, beyond)
		end
	end
	return steps
end

local function flat(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- One attempt. Returns the plan, or the rule it broke.
function Layout.attempt(seed: number, try: number): (Plan?, string?)
	local random = Random.new(seed * 16 + try)
	local board = placeRooms(random)
	if not board then
		return nil, "a room did not fit"
	end
	local rooms = board.rooms
	local links = link(board, random)
	local plan = { seed = seed, tries = try, rooms = rooms, links = links, walls = buildWalls(board, links), things = furnish(random, rooms) } :: any

	-- Two ways out of every main department, and at least two loops between them.
	local exits: { [number]: { [number]: boolean } } = {}
	local pairsSeen, wideLinks, wideRooms = {}, 0, 0
	for _, item in links do
		if item.kind ~= "Door" then
			exits[item.a], exits[item.b] = exits[item.a] or {}, exits[item.b] or {}
			exits[item.a][item.b], exits[item.b][item.a] = true, true
			local pair = item.a * 100 + item.b
			if not pairsSeen[pair] then
				pairsSeen[pair] = true
				wideLinks += 1
			end
		end
	end
	for _, room in rooms do
		if room.wide then
			wideRooms += 1
			local count = 0
			for _ in exits[room.id] or {} do
				count += 1
			end
			if count < (if room.kind == "Entrance" then 1 else 2) then
				return nil, `{room.kind} has {count} way out`
			end
		end
	end
	if wideLinks - wideRooms + 1 < 2 then
		return nil, "fewer than two loops"
	end

	local onFoot, asHunter = Layout.walk(plan, Layout.Body.Player), Layout.walk(plan, Layout.Body.Hunter)
	-- Up to three quiet spots in every square, far from each other.
	local spots: { Spot } = {}
	local farthest = 0
	for _, room in rooms do
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local here: { Spot } = {}
				for _ = 1, 24 do
					local x, z = (c - 1) * CELL - HALF + random:NextInteger(2, 18) * STEP, (r - 1) * CELL + random:NextInteger(2, 18) * STEP
					local walk = onFoot[pointAt(x, z)]
					local clear = walk ~= nil
					for _, other in here do
						clear = clear and flat(x, z, other.x, other.z) >= 13
					end
					if clear and #here < 3 then
						table.insert(here, { room = room.id, x = x, z = z, walk = walk })
						farthest = math.max(farthest, walk)
					end
				end
				if #here == 0 then
					return nil, `nothing to find in {room.kind}`
				end
				for _, spot in here do
					table.insert(spots, spot)
				end
			end
		end
	end
	for _, room in rooms do
		if room.wide then
			local seen = false
			for x = room.box.x - room.box.w / 2, room.box.x + room.box.w / 2, STEP do
				for z = room.box.z - room.box.d / 2 + 6, room.box.z + room.box.d / 2 - 6, STEP do
					seen = seen or (math.abs(x - room.box.x) < room.box.w / 2 - 5 and asHunter[pointAt(x, z)] ~= nil)
				end
			end
			if not seen then
				return nil, `the dinosaur cannot enter {room.kind}`
			end
		end
	end

	-- Who starts where. The chicken lives in a department, the dinosaur far from both the chicken and the capsule.
	local homes, dens = {}, {}
	for _, spot in shuffle(random, table.clone(spots)) do
		local room = rooms[spot.room]
		local away = flat(spot.x, spot.z, 0, 0)
		if room.wide and away >= 160 then
			table.insert(homes, spot)
		end
		if room.wide and away >= Layout.Safe and asHunter[pointAt(spot.x, spot.z)] then
			table.insert(dens, spot)
		end
	end
	local chicken, hunter
	for _, home in homes do
		for _, den in dens do
			if not chicken and flat(home.x, home.z, den.x, den.z) >= Layout.Safe then
				chicken, hunter = home, den
			end
		end
	end
	if not chicken then
		return nil, "no safe start"
	end
	plan.chicken, plan.hunter = chicken, hunter

	-- Food and hiding places by room, everything else is for loot.
	plan.loot, plan.hides, plan.food = {}, {}, {}
	local fed: { [number]: number } = {}
	for _, spot in shuffle(random, spots) do
		local room = rooms[spot.room]
		local eats = (room.kind == "Produce" or room.kind == "Bakery" or room.kind == "Butcher") and (fed[room.id] or 0) < 2
		if spot == chicken or spot == hunter then
			continue
		elseif eats then
			fed[room.id] = (fed[room.id] or 0) + 1
			table.insert(plan.food, spot)
		elseif room.kind ~= "Entrance" and #plan.hides < 10 and random:NextNumber() < 0.15 then
			table.insert(plan.hides, spot)
		else
			table.insert(plan.loot, spot)
		end
	end
	plan.farthest = farthest
	plan.seconds = math.ceil(math.clamp(Layout.Slack * 2 * farthest / Layout.Speed, Layout.Seconds[1], Layout.Seconds[2]) / 10) * 10
	if plan.seconds < Layout.Slack * 2 * farthest / Layout.Speed then
		return nil, "too far for the clock"
	end
	return plan :: Plan, nil
end

-- The shop for a seed. The same seed always gives the same shop.
function Layout.plan(seed: number): Plan
	for try = 1, Layout.MaxTries do
		local plan = Layout.attempt(seed, try)
		if plan then
			return plan
		end
	end
	for try = 1, Layout.MaxTries do
		local spare = Layout.attempt(Layout.SpareSeed, try)
		if spare then
			return spare
		end
	end
	error("the spare shop is broken")
end

return Layout
