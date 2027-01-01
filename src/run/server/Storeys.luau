--!strict
-- More floors for a building made of rooms. A finished plan gets stairwells beside its rooms, and another storey for each of them: above for
-- a school, below for a mine. In map space a storey is the same grid again, 400 studs further along Z, so every rule in two dimensions
-- keeps working and nothing hears or sees through a ceiling. Stairs join them: a body walks into the wall at the end of a stairwell and
-- comes out of the same wall on the next storey, see portals. Where that is in the world only Floor knows.
-- Pure rules: no parts, no players.
local Layout = require(script.Parent.Shop.Layout)
local Maze = require(script.Parent.Backrooms.Maze)
local Ship = require(script.Parent.Backrooms.Ship)
local Slides = require(script.Parent.Backrooms.Slides)

export type Stair = { room: number, x: number, z: number, dx: number, dz: number, from: number, to: number, solid: boolean } -- the middle of the stairwell on its lower number of storey, the way it leads, and the two storeys. solid: no other wall closes its far end
export type Portal = { ax: number, az: number, bx: number, bz: number } -- from here straight on to there, the same way back

local Storeys = {}

local CELL, GRID, HALF, STEP, SIDE = Layout.Cell, Layout.Grid, Layout.Half, Layout.Step, Layout.Side
Storeys.Shift = 400 -- from one storey to the next in map space: the grid and an empty row, so that nothing touches
local ROWS = Storeys.Shift // CELL -- in cells
Storeys.Wide = 17 -- between the walls of a stairwell
Storeys.Flat = 4 -- this much level ground at both ends of the stairs
Storeys.Gate = 8 -- how far from the wall at the end a body leaves one storey and arrives on the next
Storeys.Tries = 40
Storeys.Spares = 8 -- this many other grounds a place may try that needs its upper storey
Storeys.Longest = 480 -- seconds, before Places.time
local WAYS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

-- Which storeys a place has besides the ground: 1 is above, -1 below. Places.Floors has the number of all of them.
Storeys.Levels = {
	School = { 1 }, Mansion = { 1 }, Museum = { 1 },
	Hospital = { 1, 2 }, Prison = { 1, 2 }, Hotel = { 1, 2 }, Airport = { 1 }, Pool = { 1 },
	Station = { -1 }, Cavern = { -1 }, Cruise = { -1, 1 },
} :: { [string]: { number } }

-- What lies on the other storeys: long rooms and small ones. Every theme knows them.
local PAIRS = { "Cubicles", "Partition", "Archive", "Meeting" }
local SINGLES = { "Kitchen", "Copy", "Annex", "Payroll" }

local function key(c: number, r: number): number
	return r * (GRID + 1) + c
end

local function shuffle<T>(random: Random, list: { T }): { T }
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- Which storey a point in map space belongs to, 0 for the ground.
function Storeys.of(z: number): number
	return math.max(0, math.floor((z + 20) / Storeys.Shift))
end

local function centre(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

local function overlap(a: any, x: number, z: number, w: number, d: number): boolean
	return math.abs(a.x - x) < (a.w + w) / 2 and math.abs(a.z - z) < (a.d + d) / 2
end

type Host = { at: { [number]: any }, taken: { [number]: boolean }, offset: number, index: number }
type Spot = { c: number, r: number, dx: number, dz: number, bc: number, br: number }

-- Cells beside a room of the storey below where a stairwell fits: nothing stands there, and the other end leads onto free ground.
local function spots(plan: any, host: Host, banned: { [number]: boolean }): { Spot }
	local list: { Spot } = {}
	for c = 1, GRID do
		for r = 2, GRID do
			if host.at[key(c, r)] or host.taken[key(c, r)] then
				continue
			end
			for _, way in WAYS do
				local room = host.at[key(c - way[1], r - way[2])]
				local bc, br = c + way[1], r + way[2]
				if not room or not room.wide or room.great or room.id == 1 or room.kind == "Stairs" or bc < 1 or bc > GRID or br < 2 or br > GRID or banned[key(bc, br)] then
					continue
				end
				local x, z = centre(c, r + host.offset)
				-- Whatever stands in front of the opening makes room, but a lift, a pillar or something fixed stays.
				local fits = true
				for _, thing in plan.things do
					if overlap(thing, x - way[1] * 27, z - way[2] * 27, if way[1] == 0 then Storeys.Wide + 1 else 16, if way[1] == 0 then 16 else Storeys.Wide + 1) and (thing.kind == "LiftDoor" or thing.kind == "Pillar" or thing.w * thing.d > 90) then
						fits = false
						break
					end
				end
				for _, piece in if plan.belts and host.index == 0 then plan.belts.pieces else {} do
					fits = fits and not overlap(piece, x - way[1] * 27, z - way[2] * 27, if way[1] == 0 then Storeys.Wide + 1 else 16, if way[1] == 0 then 16 else Storeys.Wide + 1)
				end
				if fits then
					table.insert(list, { c = c, r = r, dx = way[1], dz = way[2], bc = bc, br = br })
				end
			end
		end
	end
	return list
end

-- One more storey on top of (or under) the plan. Nil when it did not work out. easy: 0 for two stairwells far apart, 1 for two, 2 for one.
local function storey(plan: any, theme: any, random: Random, hostIndex: number, index: number, up: boolean, easy: number, wells: { [number]: { [number]: boolean } }, deck: any?): any?
	local host: Host = { at = {}, taken = wells[hostIndex] or {}, offset = hostIndex * ROWS, index = hostIndex }
	for _, room in plan.rooms do
		if room.r // ROWS == hostIndex and room.kind ~= "Stairs" then
			for c = room.c, room.c + room.w - 1 do
				for r = room.r, room.r + room.h - 1 do
					host.at[key(c, r - host.offset)] = room
				end
			end
		end
	end
	-- No floor through a tall hall or its roof, and none under a lake.
	local banned: { [number]: boolean } = {}
	for _, room in plan.rooms do
		local lake = false
		for _, thing in if not up then plan.things else {} do
			lake = lake or (thing.room == room.id and thing.kind == "LakeWater")
		end
		if room.r < ROWS and (((up or deck) and room.great) or lake) then
			for c = room.c, room.c + room.w - 1 do
				for r = room.r, room.r + room.h - 1 do
					banned[key(c, r)] = true
				end
			end
		end
	end
	local list = shuffle(random, spots(plan, host, banned))
	local picked: { Spot } = {}
	for _, spot in list do
		local fine = true
		for _, other in picked do
			fine = fine and math.abs(spot.c - other.c) + math.abs(spot.r - other.r) >= (if easy > 0 then 2 else 4) and not (spot.bc == other.c and spot.br == other.r) and not (other.bc == spot.c and other.br == spot.r) and not (spot.bc == other.bc and spot.br == other.br)
		end
		if fine then
			table.insert(picked, spot)
			if #picked == 2 then
				break
			end
		end
	end
	if #picked < (if easy > 1 then 1 else 2) then
		return nil
	end
	for _, spot in picked do
		banned[key(spot.c, spot.r)] = true
	end

	-- A passage from one stairwell to the other, and rooms around it.
	local function free(c: number, r: number): boolean
		return c >= 1 and c <= GRID and r >= 2 and r <= GRID and not banned[key(c, r)]
	end
	local other = picked[2] or picked[1] -- with only one stairwell the rooms lie around its end
	local start, goal = key(picked[1].bc, picked[1].br), key(other.bc, other.br)
	local from: { [number]: number }, queue, head = { [start] = start }, { { picked[1].bc, picked[1].br } }, 1
	while head <= #queue and not from[goal] do
		local c, r = queue[head][1], queue[head][2]
		head += 1
		for _, way in shuffle(random, table.clone(WAYS)) do
			local nc, nr = c + way[1], r + way[2]
			if free(nc, nr) and not from[key(nc, nr)] then
				from[key(nc, nr)] = key(c, r)
				table.insert(queue, { nc, nr })
			end
		end
	end
	if not from[goal] then
		return nil
	end
	local used: { [number]: string }, cells = {}, {} :: { { number } }
	local function take(id: number, what: string)
		used[id] = what
		table.insert(cells, { id % (GRID + 1), id // (GRID + 1) })
	end
	local id = goal
	while true do
		take(id, "Path")
		if id == start then
			break
		end
		id = from[id]
	end
	if (#cells < 3 and #picked > 1) or #cells > 13 then
		return nil
	end
	-- The large rooms of a deck: one that lies over or under the hall, with a passage to it, and the others beside what is there.
	local large: { { any } } = {}
	if deck then
		local over = nil :: any
		for _, room in plan.rooms do
			over = if room.r < ROWS and room.great then room else over
		end
		local function claim(kind: string, c: number, r: number, w: number, h: number)
			table.insert(large, { kind, c, r, w, h })
			for x = c, c + w - 1 do
				for z = r, r + h - 1 do
					take(key(x, z), "Large")
				end
			end
		end
		local reach: { [number]: number }, line, at = {}, {}, 1
		for c = over.c, over.c + over.w - 1 do
			for r = over.r, over.r + over.h - 1 do
				table.insert(line, { c, r })
				reach[key(c, r)] = -1
			end
		end
		local met = nil :: number?
		while at <= #line and not met do
			local c, r = line[at][1], line[at][2]
			at += 1
			for _, way in shuffle(random, table.clone(WAYS)) do
				local nc, nr = c + way[1], r + way[2]
				if free(nc, nr) and not reach[key(nc, nr)] and not met then
					reach[key(nc, nr)] = key(c, r)
					if used[key(nc, nr)] then
						met = key(nc, nr)
					end
					table.insert(line, { nc, nr })
				end
			end
		end
		if not met then
			return nil
		end
		local back = reach[met :: number]
		while not (back % (GRID + 1) >= over.c and back % (GRID + 1) < over.c + over.w and back // (GRID + 1) >= over.r and back // (GRID + 1) < over.r + over.h) do
			take(back, "Path")
			back = reach[back]
		end
		claim(deck.over, over.c, over.r, over.w, over.h)
		for _, pin in deck.pins do
			local fits = {}
			for _, turned in if pin[2] == pin[3] then { false } else { false, true } do
				local w, h = if turned then pin[3] else pin[2], if turned then pin[2] else pin[3]
				for c = 1, GRID - w + 1 do
					for r = 2, GRID - h + 1 do
						local clear, near = true, 0
						for x = c, c + w - 1 do
							for z = r, r + h - 1 do
								clear = clear and free(x, z) and not used[key(x, z)]
								for _, way in WAYS do
									near += if used[key(x + way[1], z + way[2])] and key(x + way[1], z + way[2]) ~= 0 then 1 else 0
								end
							end
						end
						if clear and near >= 2 then
							table.insert(fits, { c, r, w, h })
						end
					end
				end
			end
			if #fits == 0 then
				return nil
			end
			local one = fits[random:NextInteger(1, #fits)]
			claim(pin[1], one[1], one[2], one[3], one[4])
		end
	end
	local want = if deck then #cells + random:NextInteger(5, 8) else math.max(#cells + 5, random:NextInteger(13, 17)) + (if theme.basin then 6 else 0) -- the slides need something over every large room
	while #cells < want do
		local edge, best = {}, 0
		for _, cell in cells do
			for _, way in WAYS do
				local c, r = cell[1] + way[1], cell[2] + way[2]
				if free(c, r) and not used[key(c, r)] then
					local near = 0
					for _, other in WAYS do
						near += if used[key(c + other[1], r + other[2])] then 1 else 0
					end
					if near > best then
						best, edge = near, {}
					end
					if near == best then
						table.insert(edge, key(c, r))
					end
				end
			end
		end
		if #edge == 0 then
			break
		end
		take(edge[random:NextInteger(1, #edge)], "Room")
	end
	if #cells < 10 then
		return nil
	end

	local board = { rooms = {} :: { any }, at = {} :: { [number]: any } }
	local base = #plan.rooms + #picked -- the stairwells come first
	local function put(kind: string, c: number, r: number, w: number, h: number)
		local spec = Maze.Kinds[kind]
		local room = {
			id = base + #board.rooms + 1, kind = kind, wide = spec.wide, c = c, r = r + index * ROWS, w = w, h = h, storey = index,
			box = { x = (c - 1 + w / 2) * CELL - HALF, z = (r - 1 + h / 2) * CELL + index * Storeys.Shift, w = w * CELL, d = h * CELL },
		}
		table.insert(board.rooms, room)
		for x = c, c + w - 1 do
			for z = r, r + h - 1 do
				board.at[key(x, z)] = room
			end
		end
	end
	for _, one in large do
		put(one[1], one[2], one[3], one[4], one[5])
	end
	local long, small = if deck then deck.long else PAIRS, if deck then deck.small else SINGLES
	local pairs, singles = {}, {}
	local first = table.clone(theme.upstairs or {}) :: { string } -- small rooms this storey has to have
	local function deal(bag: { string }, all: { string }): string
		if all == small and #first > 0 then
			return table.remove(first) :: string
		elseif all == small and theme.upstairs then
			all = { "Copy", "Annex" } -- one of each is enough
		end
		if #bag == 0 then
			table.move(shuffle(random, table.clone(all)), 1, #all, 1, bag)
		end
		return table.remove(bag) :: string
	end
	shuffle(random, cells)
	local safe = nil :: { number }?
	for _, cell in cells do -- a small safe room where nobody has to pass
		local near = 0
		for _, way in WAYS do
			near += if used[key(cell[1] + way[1], cell[2] + way[2])] then 1 else 0
		end
		if used[key(cell[1], cell[2])] == "Room" and near >= 1 and near <= 3 then
			safe = cell
			break
		end
	end
	if safe then
		put("Storage", safe[1], safe[2], 1, 1)
	end
	for _, cell in cells do
		local c, r = cell[1], cell[2]
		if board.at[key(c, r)] then
			continue
		elseif used[key(c, r)] == "Path" then
			put("Corridor", c, r, 1, 1)
			continue
		end
		local two = nil :: { number }?
		for _, way in shuffle(random, { { 1, 0 }, { 0, 1 } }) do
			local other = key(c + way[1], r + way[2])
			if used[other] == "Room" and not board.at[other] then
				two = way
				break
			end
		end
		if two and #first == 0 and random:NextInteger(1, 4) > 1 then
			put(deal(pairs, long), c, r, 1 + two[1], 1 + two[2])
		else
			put(deal(singles, small), c, r, 1, 1)
		end
	end

	if #first > 0 then
		return nil
	end

	-- Openings: every room keeps two ways where it can, some of the others are walled up again.
	local links: { any }, seen: { [number]: boolean } = {}, {}
	local function touch(a: any, b: any, x: number, z: number, axis: "X" | "Z")
		if a and b and a ~= b and (a.wide or b.wide) and not seen[math.min(a.id, b.id) * 1000 + math.max(a.id, b.id)] then
			seen[math.min(a.id, b.id) * 1000 + math.max(a.id, b.id)] = true
			local wide = a.wide and b.wide
			table.insert(links, { a = math.min(a.id, b.id), b = math.max(a.id, b.id), kind = if wide then "Wide" else "Door", x = x, z = z + index * Storeys.Shift, along = axis, width = if wide then Layout.Width.Wide else Layout.Width.Door })
		end
	end
	for c = 1, GRID do
		for r = 1, GRID do
			local a = board.at[key(c, r)]
			touch(a, board.at[key(c + 1, r)], c * CELL - HALF, r * CELL - 20, "Z")
			touch(a, board.at[key(c, r + 1)], c * CELL - HALF - 20, r * CELL, "X")
		end
	end
	local function whole(list: { any }, strict: boolean): boolean
		local next: { [number]: { number } } = {}
		for _, room in board.rooms do
			next[room.id] = {}
		end
		for _, link in list do
			table.insert(next[link.a], link.b)
			table.insert(next[link.b], link.a)
		end
		local stack, reached, count = { board.rooms[#board.rooms].id }, {} :: { [number]: boolean }, 0
		for _, room in board.rooms do
			if room.wide then
				stack[1] = room.id
			end
		end
		reached[stack[1]] = true
		while #stack > 0 do
			local at = table.remove(stack) :: number
			count += 1
			for _, to in if board.rooms[at - base].wide then next[at] else {} do -- nobody has to go through a safe room
				if not reached[to] then
					reached[to] = true
					table.insert(stack, to)
				end
			end
		end
		if count < #board.rooms then
			return false
		end
		for _, room in if strict then board.rooms else {} do
			if room.wide and #next[room.id] < 2 then
				return false
			end
		end
		return true
	end
	if not whole(links, false) then
		return nil
	end
	shuffle(random, links)
	for i = #links, 1, -1 do
		local link = links[i]
		if random:NextInteger(1, 3) > 1 and not (deck and (board.rooms[link.a - base].kind == deck.over or board.rooms[link.b - base].kind == deck.over)) then
			table.remove(links, i)
			if not whole(links, true) then
				table.insert(links, i, link)
			end
		end
	end

	-- The stairwells themselves, one end in the storey they start from and one in the new one.
	local new = table.clone(plan)
	for _, name in { "rooms", "links", "walls", "things", "loot", "food", "hides", "stairs", "portals" } do
		new[name] = table.clone(plan[name] or {})
	end
	local gates = {}
	for i, spot in picked do
		local x, z = centre(spot.c, spot.r + host.offset)
		local alongX = spot.dx == 0 -- its openings lie along X
		local well: any = {
			id = #plan.rooms + i, kind = "Stairs", name = "STAIRS", wide = true, c = spot.c, r = spot.r + host.offset, w = 1, h = 1, storey = hostIndex,
			box = { x = x, z = z, w = if alongX then Storeys.Wide else CELL, d = if alongX then CELL else Storeys.Wide },
		}
		table.insert(new.rooms, well)
		local before = host.at[key(spot.c - spot.dx, spot.r - spot.dz)]
		local inX, inZ, outX, outZ = x - spot.dx * 20, z - spot.dz * 20, x + spot.dx * 20, z + spot.dz * 20
		table.insert(new.links, { a = before.id, b = well.id, kind = "Wide", x = inX, z = inZ, along = if alongX then "X" else "Z", width = Storeys.Wide })
		local gate = { a = well.id, b = board.at[key(spot.bc, spot.br)].id, kind = "Wide", x = outX, z = outZ + (index - hostIndex) * Storeys.Shift, along = if alongX then "X" else "Z", width = Storeys.Wide }
		table.insert(gates, gate)
		-- The wall at the way in opens, the one at the other end never does.
		local open, shut = false, false
		for w = #new.walls, 1, -1 do
			local wall = new.walls[w]
			if math.abs(wall.x - inX) < 0.1 and math.abs(wall.z - inZ) < 0.1 and math.max(wall.w, wall.d) == CELL then
				open = true
				table.remove(new.walls, w)
				local long, off = (CELL - Storeys.Wide) / 2, (CELL + Storeys.Wide) / 4
				for _, side in { -off, off } do
					table.insert(new.walls, { x = inX + (if alongX then side else 0), z = inZ + (if alongX then 0 else side), w = if alongX then long else 1, d = if alongX then 1 else long, firm = true })
				end
			elseif math.abs(wall.x - outX) < 0.1 and math.abs(wall.z - outZ) < 0.1 and math.max(wall.w, wall.d) == CELL then
				shut = true
				new.walls[w] = { x = wall.x, z = wall.z, w = wall.w, d = wall.d, firm = true }
			end
		end
		if not open then
			return nil
		end
		if not shut then
			if host.at[key(spot.bc, spot.br)] then -- a wall in pieces, somebody opened a way there
				return nil
			end
			table.insert(new.walls, { x = outX, z = outZ, w = if alongX then Storeys.Wide + 2 else 1, d = if alongX then 1 else Storeys.Wide + 2, firm = true, well = true })
		end
		for _, side in { -(Storeys.Wide + 1) / 2, (Storeys.Wide + 1) / 2 } do
			table.insert(new.walls, { x = x + (if alongX then side else 0), z = z + (if alongX then 0 else side), w = if alongX then 1 else CELL - 1, d = if alongX then CELL - 1 else 1, firm = true, well = true })
		end
		table.insert(new.stairs, { room = well.id, x = x, z = z, dx = spot.dx, dz = spot.dz, from = hostIndex, to = index, solid = not shut })
		for off = -6, 6, STEP do
			table.insert(new.portals, {
				ax = outX - spot.dx * Storeys.Gate + math.abs(spot.dz) * off, az = outZ - spot.dz * Storeys.Gate + math.abs(spot.dx) * off,
				bx = outX + spot.dx * Storeys.Gate + math.abs(spot.dz) * off, bz = outZ + spot.dz * Storeys.Gate + math.abs(spot.dx) * off + (index - hostIndex) * Storeys.Shift,
			})
		end
		-- Nothing stands in front of it. Rooms full of rows, as in the airport, need more room to turn.
		local deep = if plan.belts then 24 else 14
		for t = #new.things, 1, -1 do
			if overlap(new.things[t], inX - spot.dx * deep / 2, inZ - spot.dz * deep / 2, if alongX then Storeys.Wide + 1 else deep, if alongX then deep else Storeys.Wide + 1) then
				table.remove(new.things, t)
			end
		end
	end

	-- Walls and furniture, by the same rules as downstairs. Maze.shell counts from the first row.
	local flat = table.clone(links)
	table.move(gates, 1, #gates, #flat + 1, flat)
	local walls = Maze.shell(board, flat, index * Storeys.Shift)
	local quiet = table.clone(theme)
	quiet.lifts, quiet.levers = nil, nil
	if deck then
		quiet.rooms = table.clone(theme.rooms)
		for kind, role in deck.rooms do
			quiet.rooms[kind] = role
		end
		for _, room in board.rooms do
			(room :: any).name = quiet.rooms[room.kind].name
			if room.kind == deck.over then -- its stairs run the same way as those of the hall
				for _, other in plan.rooms do
					(room :: any).great = if other.r < ROWS and other.great then other.great else (room :: any).great
				end
			end
		end
	end
	local things = Maze.dress(random, board.rooms, flat, walls, 0, quiet)
	if not things then
		return nil
	end
	table.move(board.rooms, 1, #board.rooms, #new.rooms + 1, new.rooms)
	table.move(walls, 1, #walls, #new.walls + 1, new.walls)
	table.move(things, 1, #things, #new.things + 1, new.things)
	table.move(flat, 1, #flat, #new.links + 1, new.links)
	new.rows = SIDE + index * Storeys.Shift // STEP
	new.storeys = table.clone(plan.storeys or { 0 })
	local below = new.storeys[hostIndex + 1]
	table.insert(new.storeys, if up then below + 1 else below - 1)

	-- Can everybody get everywhere, and is there something to find?
	local foot, hunter = Layout.walk(new, Layout.Body.Player), Layout.walk(new, Layout.Body.Hunter + 1)
	local function point(x: number, z: number): number
		return math.round(z / STEP) * SIDE + math.round((x + HALF) / STEP) + 1
	end
	for at, blocked in Layout.blocked(new, Layout.Body.Player) do
		if not blocked and not foot[at] then
			return nil
		end
	end
	for _, link in flat do
		if link.kind == "Wide" and not hunter[point(link.x, link.z)] then
			return nil
		end
	end
	for _, list in { plan.loot, plan.food, plan.hides, { plan.chicken } } do
		for _, spot in list do
			if not foot[point(spot.x, spot.z)] then
				return nil
			end
		end
	end
	if not hunter[point(plan.hunter.x, plan.hunter.z)] and Layout.walk(plan, Layout.Body.Hunter + 1)[point(plan.hunter.x, plan.hunter.z)] then
		return nil
	end
	local found: { any } = {}
	for _, room in board.rooms do
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local here = {}
				for _ = 1, 24 do
					local x, z = (c - 1) * CELL - HALF + random:NextInteger(2, 18) * STEP, (r - 1) * CELL + random:NextInteger(2, 18) * STEP
					local walk, clear = foot[point(x, z)], true
					for _, other in here do
						clear = clear and (other.x - x) ^ 2 + (other.z - z) ^ 2 >= 169
					end
					if walk and clear then
						local spot = { x = x, z = z, room = room.id, walk = walk }
						table.insert(here, spot)
						table.insert(found, spot)
						new.farthest = math.max(new.farthest, walk)
						if #here == 3 then
							break
						end
					end
				end
				if #here == 0 then
					return nil
				end
			end
		end
	end
	shuffle(random, found)
	local hides, food, hidden = 0, 0, {} :: { [number]: boolean }
	for _, spot in found do
		local room = new.rooms[spot.room]
		if hides < 3 and not hidden[spot.room] and room.kind ~= "Corridor" then
			hides += 1
			hidden[spot.room] = true
			table.insert(new.hides, spot)
		elseif food < 2 and room.wide and not hidden[spot.room] then
			food += 1
			hidden[spot.room] = true
			table.insert(new.food, spot)
		else
			table.insert(new.loot, spot)
		end
	end
	local need = Layout.Slack * 2 * new.farthest / Layout.Speed
	new.seconds = math.clamp(math.ceil(need / 10) * 10, plan.seconds, Storeys.Longest)
	wells[hostIndex] = wells[hostIndex] or {}
	wells[index] = wells[index] or {}
	for _, spot in picked do
		wells[hostIndex][key(spot.c, spot.r)] = true
		wells[index][key(spot.c, spot.r)] = true
	end
	return new, found
end

-- The plan with every storey its place should have. flat: only the ground, for something that needs the sky or is too big for a ceiling.
function Storeys.add(plan: any, layout: any, id: string, seed: number, flat: boolean?, spare: number?): any
	local levels, theme = Storeys.Levels[id], layout.Theme
	if flat or not levels or not theme then
		return if theme and theme.decks then Ship.lay(plan, seed) or Storeys.add(layout.plan(seed + ((spare or 0) + 1) * 15485863), layout, id, seed, flat, (spare or 0) + 1) else plan
	end
	local whole = theme.basin or theme.decks -- a pool without its slides is none, and neither is a ship without its decks
	local wells: { [number]: { [number]: boolean } } = {}
	local top = plan
	for index, level in levels do
		local up = level > 0
		local made, found = nil :: any, nil :: any
		for try = 1, (if whole then 16 else Storeys.Tries) do
			local random = Random.new(seed * 97 + index * 1009 + try * 7)
			local before = if theme.basin then { [0] = table.clone(wells[index - 1] or {}), table.clone(wells[index] or {}) } else nil
			made, found = storey(top, theme, random, if theme.decks then 0 else index - 1, index, up, if try <= 10 then 0 elseif try <= 24 then 1 else 2, wells, if theme.decks then theme.decks[level] else nil) -- far apart if possible, and one stairwell is better than no storey
			if made and before then -- a storey the slides do not fit into is none
				made = Slides.lay(made, random)
				if not made then
					wells[index - 1], wells[index] = before[0], before[1]
				end
			end
			if made then
				break
			end
		end
		if not made and whole and (spare or 0) < Storeys.Spares then -- so another ground
			local again = (spare or 0) + 1
			return Storeys.add(layout.plan(seed + again * 15485863), layout, id, seed, flat, again)
		elseif not made then
			break
		end
		-- Sometimes what the crew came for is not on the ground.
		local random = Random.new(seed * 7919 + index * 104729)
		random:NextNumber()
		if random:NextNumber() < 0.35 then
			local hunter = Layout.walk(made, Layout.Body.Hunter + 1)
			for _, spot in found do
				if made.rooms[spot.room].wide and made.rooms[spot.room].kind ~= "Corridor" and hunter[math.round(spot.z / STEP) * SIDE + math.round((spot.x + HALF) / STEP) + 1] and table.find(made.loot, spot) then
					table.remove(made.loot, table.find(made.loot, spot))
					table.insert(made.loot, made.chicken)
					made.chicken = spot
					break
				end
			end
		end
		top = made
	end
	if theme.decks then
		return Ship.lay(top, seed) or Storeys.add(layout.plan(seed + ((spare or 0) + 1) * 15485863), layout, id, seed, flat, (spare or 0) + 1)
	end
	return top
end

-- How high the ground of a stairwell is at a point, as a share of the way from the storey it starts at to the one it leads to.
function Storeys.rise(stair: Stair, x: number, z: number): number?
	local dx, dz = x - stair.x, z - stair.z
	local along, aside = dx * stair.dx + dz * stair.dz, math.abs(dx * stair.dz + dz * stair.dx)
	if math.abs(along) > CELL / 2 + 0.01 or aside > Storeys.Wide / 2 + 1 then
		return nil
	end
	return math.clamp((along + CELL / 2 - Storeys.Flat) / (CELL - Storeys.Flat * 2), 0, 1)
end

return Storeys
