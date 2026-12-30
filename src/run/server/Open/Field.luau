--!strict
-- Places without walls, in map space: open ground on the same board of 40 stud squares as the buildings, so whatever hunts, hides and
-- counts there needs nothing new. The seed decides the outline, where everything is and which way it lies. See Lands for what is in it.
--   things   what blocks the way, as boxes along the axes. One model can be several of them, piece says which
--   pieces   the models, each with the numbers of its things
--   litter   only looks. border: what stands around the land. homes: the safe buildings
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Ground = require(script.Parent.Ground)
local Lands = require(script.Parent.Lands)
local Maze = require(script.Parent.Parent.Backrooms.Maze)

export type Rect = Maze.Rect
export type Piece = { kind: string, room: number, x: number, z: number, turn: number, things: { number }, scale: number? }
export type Plan = Maze.Plan & { pieces: { Piece }, litter: { any }, border: { any }, homes: { any }, height: (number, number) -> number, land: Lands.Land }

local Field = {}
local CELL, GRID, HALF, STEP, SIDE = Maze.Cell, Maze.Grid, Maze.Half, Maze.Step, Maze.Side
Field.Gap = 15.4 -- between big things, so that the biggest hunter fits
Field.Pass = 4.6 -- and a person along the border and past buildings
Field.Hug = 1.8 -- small things lean against big ones, so that they never close a way
Field.Overhead = 8 -- whatever hangs this high is in nobody's way
Field.Clear = { w = 34, d = 32 } -- nothing stands right in front of the doors
Field.Cover = 26 -- from nearly everywhere there is something to hide behind within this many studs
Field.MaxTries = 48
Field.SpareSeed = 7

type Random = any
type Zone = Lands.Zone
type Box = { x: number, z: number, w: number, d: number, h: number }

local function key(c: number, r: number): number
	return r * (GRID + 2) + c
end

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

local function pick(random: Random, odds: Lands.Odds): string
	local names, total = {}, 0
	for name, share in odds do
		table.insert(names, name)
		total += share
	end
	table.sort(names)
	local roll = random:NextNumber(0, total)
	for _, name in names do
		roll -= odds[name]
		if roll <= 0 then
			return name
		end
	end
	return names[#names]
end

-- What a model blocks when it looks along angle, as boxes along the axes. Slanted ones are cut up, so that they do not grow.
function Field.boxes(kind: string, x: number, z: number, angle: number): { Box }
	local row = Furniture.List[kind]
	local sin, cos = math.sin(angle), math.cos(angle)
	local straight = math.abs(sin * cos) < 0.01
	local list: { Box } = {}
	for _, solid in if row.block then { row.block } else row.solids or { { 0, row.h / 2, 0, row.w, row.h, row.d } } do
		local sx, sy, sz, w, h, d = solid[1], solid[2], solid[3], solid[4], solid[5], solid[6]
		if sy - h / 2 >= Field.Overhead then
			continue
		end
		local across, along = if straight then 1 else math.max(1, math.ceil(w / 5)), if straight then 1 else math.max(1, math.ceil(d / 5))
		for i = 1, across do
			for j = 1, along do
				local lx, lz = sx + ((i - 0.5) / across - 0.5) * w, sz + ((j - 0.5) / along - 0.5) * d
				local pw, pd = w / across, d / along
				table.insert(list, {
					x = x - lx * cos + lz * sin, z = z + lx * sin + lz * cos,
					w = math.abs(pw * cos) + math.abs(pd * sin), d = math.abs(pw * sin) + math.abs(pd * cos), h = sy + h / 2,
				})
			end
		end
	end
	return list
end

-- The rooms and the outline -----------------------------------------------------------------------------------

type Board = { rooms: { Maze.Room }, at: { [number]: Maze.Room | false }, turned: { [number]: boolean } } -- at: false for land nobody uses yet

local function outline(random: Random, land: Lands.Land): Board
	local board: Board = { rooms = {}, at = {}, turned = {} }
	local first = if land.wide >= GRID then 1 else random:NextInteger(math.max(1, 6 - land.wide + 1), math.min(4, GRID - land.wide + 1))
	for c = first, first + land.wide - 1 do
		for r = 1, land.deep do
			board.at[key(c, r)] = false
		end
	end
	for _ = 1, random:NextInteger(land.bites[1], land.bites[2]) do
		local corners = {}
		for c = first, first + land.wide - 1 do
			for r = 1, land.deep do
				if board.at[key(c, r)] == false and not (r <= 2 and c >= 3 and c <= 7) then
					local open = 0
					for _, other in { key(c - 1, r), key(c + 1, r), key(c, r - 1), key(c, r + 1) } do
						open += if board.at[other] == nil then 1 else 0
					end
					if open >= 2 then
						table.insert(corners, { c, r })
					end
				end
			end
		end
		if #corners == 0 then
			break
		end
		local gone = corners[random:NextInteger(1, #corners)]
		board.at[key(gone[1], gone[2])] = nil
	end
	return board
end

local function put(board: Board, kind: string, c: number, r: number, w: number, h: number, wide: boolean, turned: boolean?)
	local room: Maze.Room = {
		id = #board.rooms + 1, kind = kind, wide = wide, c = c, r = r, w = w, h = h,
		box = { x = (c - 1 + w / 2) * CELL - HALF, z = (r - 1 + h / 2) * CELL, w = w * CELL, d = h * CELL },
	}
	table.insert(board.rooms, room)
	board.turned[room.id] = turned == true
	for x = c, c + w - 1 do
		for z = r, r + h - 1 do
			board.at[key(x, z)] = room
		end
	end
end

local function zones(random: Random, land: Lands.Land, board: Board): { any }?
	local function full(kind: string): boolean -- one building takes all of it
		local sets = land.zones[kind].sets
		return sets ~= nil and Furniture.List[sets[1][1][1]].square == true
	end
	put(board, "Entrance", 4, 1, 3, 1, true)
	local function find(kind: string, from: number): boolean
		local spec, spots = land.zones[kind], {}
		for _, turned in if spec.w == spec.h then { false } else { false, true } do
			local w, h = if turned then spec.h else spec.w, if turned then spec.w else spec.h
			for c = 1, GRID - w + 1 do
				for r = from, GRID - h + 1 do
					local free = true
					for x = c, c + w - 1 do
						for z = r, r + h - 1 do
							free = free and board.at[key(x, z)] == false
						end
					end
					if free and full(kind) then -- its door needs land in front of it, on one side at least
						local ways = 0
						for i, side in { { c, r - 1, c + 1, r - 1 }, { c, r + h, c + 1, r + h }, { c - 1, r, c - 1, r + 1 }, { c + w, r, c + w, r + 1 } } do
							ways += if board.at[key(side[1], side[2])] ~= nil and board.at[key(side[3], side[4])] ~= nil then 1 else 0
						end
						free = ways >= 2
					end
					if free then
						table.insert(spots, { c, r, w, h, turned })
					end
				end
			end
		end
		if #spots == 0 then
			return false
		end
		local at = spots[random:NextInteger(1, #spots)]
		put(board, kind, at[1], at[2], at[3], at[4], true, at[5])
		board.rooms[#board.rooms].full = full(kind) or nil
		return true
	end
	if not find(land.landmark, 4) then
		return nil
	end
	local names, extra = {}, {}
	for kind, spec in land.zones do
		if kind ~= "Entrance" and kind ~= land.landmark and kind ~= land.rest then
			for i = 1, random:NextInteger(spec.count[1], spec.count[2]) do
				table.insert(if i <= spec.count[1] then names else extra, kind)
			end
		end
	end
	local function bigFirst(a: string, b: string): boolean
		local one, two = land.zones[a], land.zones[b]
		return if one.w * one.h ~= two.w * two.h then one.w * one.h > two.w * two.h else a < b
	end
	table.sort(names, bigFirst)
	for _, kind in names do
		if not find(kind, 2) then
			return nil
		end
	end

	-- Safe buildings, spread out, each with its door towards open ground.
	local homes, tries = {}, 0
	local want = random:NextInteger(land.homes[1], land.homes[2])
	while #homes < want and tries < 200 do
		tries += 1
		local c, r = random:NextInteger(1, GRID), random:NextInteger(3, GRID)
		if board.at[key(c, r)] ~= false then
			continue
		end
		local apart = true
		for _, home in homes do
			apart = apart and math.max(math.abs(home.c - c), math.abs(home.r - r)) >= 3
		end
		local ways = {}
		for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
			if board.at[key(c + way[1], r + way[2])] ~= nil then
				table.insert(ways, way)
			end
		end
		if not apart or #ways < 2 then
			continue
		end
		local way = ways[random:NextInteger(1, #ways)]
		local x, z = middle(c, r)
		put(board, "Home", c, r, 1, 1, false)
		table.insert(homes, { c = c, r = r, x = x, z = z, outX = way[1], outZ = way[2], room = #board.rooms, kind = land.houses[(#homes + (random:NextInteger(0, 1))) % #land.houses + 1] })
	end
	if #homes < land.homes[1] then
		return nil
	end
	table.sort(extra, bigFirst)
	for _, kind in extra do
		find(kind, 2)
	end
	for r = 1, GRID do
		for c = 1, GRID do
			if board.at[key(c, r)] == false then
				put(board, land.rest, c, r, 1, 1, true)
			end
		end
	end
	return homes
end

local function along(x: number, z: number, axis: "X" | "Z", length: number): Rect
	return if axis == "X" then { x = x, z = z, w = length, d = 1 } else { x = x, z = z, w = 1, d = length }
end

-- What nobody passes: the border, the sides of the capsule and the walls of the safe buildings.
local function borders(board: Board, homes: { any }): ({ Maze.Link }, { Rect }, { any })
	local links: { Maze.Link }, walls: { Rect }, border = {}, {}, {}
	for c = 1, GRID do
		for r = 1, GRID do
			local here = board.at[key(c, r)] :: Maze.Room?
			if not here then
				continue
			end
			local x, z = middle(c, r)
			for _, way in { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } } do
				local there = board.at[key(c + way[1], r + way[2])] :: Maze.Room?
				local ex, ez, axis: "X" | "Z" = x + way[1] * CELL / 2, z + way[2] * CELL / 2, if way[1] == 0 then "X" else "Z"
				if not there then
					if ex ~= 0 or ez ~= 0 then
						table.insert(walls, along(ex, ez, axis, CELL))
						table.insert(border, { x = ex, z = ez, outX = way[1], outZ = way[2], c = c, r = r })
					end
				elseif way[1] + way[2] > 0 and there ~= here and here.wide and there.wide then
					table.insert(links, { a = math.min(here.id, there.id), b = math.max(here.id, there.id), kind = "Open", x = ex, z = ez, along = axis, width = CELL })
				end
			end
		end
	end
	for _, home in homes do
		-- The walls are the ones of the model. Its front stands back a little, behind a porch.
		for _, box in Field.boxes(home.kind, home.x, home.z, math.atan2(home.outX, home.outZ)) do
			if box.h > 1 then
				local wall = { x = box.x, z = box.z, w = box.w, d = box.d, firm = true } -- nothing breaks these, see Smash.breach
				table.insert(walls, wall :: any)
			end
		end
		local front = board.at[key(home.c + home.outX, home.r + home.outZ)] :: Maze.Room
		table.insert(links, {
			a = math.min(front.id, home.room), b = math.max(front.id, home.room), kind = "Door", x = home.x + home.outX * CELL / 2, z = home.z + home.outZ * CELL / 2,
			along = if home.outX == 0 then "X" else "Z", width = Maze.Width.Door,
		})
	end
	local niche = Maze.Niche
	for _, side in { -1, 1 } do
		table.insert(walls, along(side * niche.w / 2, -niche.d / 2, "Z", niche.d + 1))
	end
	table.insert(walls, along(0, -niche.d, "X", niche.w + 1))
	return links, walls, border
end

-- What stands there -------------------------------------------------------------------------------------------

local function apart(a: Rect, b: Rect, gap: number): boolean
	return math.abs(a.x - b.x) >= (a.w + b.w) / 2 + gap or math.abs(a.z - b.z) >= (a.d + b.d) / 2 + gap
end

type Yard = { things: { Maze.Thing }, pieces: { Piece }, host: { [number]: number } } -- host: the thing it leans against, or itself

local function furnish(random: Random, land: Lands.Land, board: Board, homes: { any }): Yard?
	local yard: Yard = { things = {}, pieces = {}, host = {} }
	local start: Rect = { x = 0, z = Field.Clear.d / 2, w = Field.Clear.w, d = Field.Clear.d }
	local doors: { Rect } = {}
	for _, home in homes do
		table.insert(doors, { x = home.x + home.outX * 28, z = home.z + home.outZ * 28, w = if home.outX ~= 0 then 20 else 9, d = if home.outZ ~= 0 then 20 else 9 })
	end
	local function inside(box: Rect): boolean -- on open land, a step away from its border and from buildings
		for _, sx in { -1, 0, 1 } do
			for _, sz in { -1, 0, 1 } do
				local x, z = box.x + sx * (box.w / 2 + Field.Pass), box.z + sz * (box.d / 2 + Field.Pass)
				local room = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
				if not room or (not room.wide and math.abs(x - room.box.x) < 19 and math.abs(z - room.box.z) < 19) then
					return false
				end
			end
		end
		return true
	end
	-- first: the number of the first thing that belongs together with this one, those may stand closer. host: what it leans against.
	local function try(kind: string, x: number, z: number, angle: number, room: number, first: number?, host: number?): boolean
		local boxes = Field.boxes(kind, x, z, angle)
		for _, box in boxes do
			if not inside(box) or not apart(box, start, 0) then
				return false
			end
			for _, door in doors do
				if not apart(box, door, 0) then
					return false
				end
			end
			for i, thing in yard.things do
				local mate = (first ~= nil and i >= first) or (host ~= nil and yard.host[i] == host)
				if not apart(box, thing :: any, if mate then 0.2 else Field.Gap) then
					return false
				end
			end
		end
		local piece: Piece = { kind = kind, room = room, x = x, z = z, turn = -angle, things = {} }
		for _, box in boxes do
			table.insert(yard.things, { kind = kind, room = room, x = box.x, z = box.z, w = box.w, d = box.d, h = box.h, turn = -angle, piece = #yard.pieces + 1 } :: any)
			table.insert(piece.things, #yard.things)
			yard.host[#yard.things] = host or piece.things[1]
		end
		table.insert(yard.pieces, piece)
		return true
	end
	local function angleOf(kind: string): number
		local row = Furniture.List[kind]
		if row.class == "Fixed" or math.abs(row.w - row.d) < 0.6 then
			return random:NextNumber(0, math.pi * 2)
		end
		return random:NextInteger(0, 3) * math.pi / 2 + random:NextNumber(-0.12, 0.12)
	end

	-- First what makes a zone what it is.
	local order = table.clone(board.rooms)
	table.sort(order, function(a, b)
		return if (a.full == true) ~= (b.full == true) then a.full == true else a.id < b.id
	end)
	for _, room in order do
		local spec = if room.wide then land.zones[room.kind] else nil
		if not spec or not spec.sets then
			continue
		end
		local done, entry = false, Furniture.List[spec.sets[1][1][1]]
		if entry.square then -- a building with a door: in the middle, and the door looks at open land
			local first = random:NextInteger(0, 3)
			for turn = first, first + 3 do
				local outX, outZ = math.round(math.sin(turn * math.pi / 2)), math.round(math.cos(turn * math.pi / 2))
				local free = true
				for _, side in { -20, 20 } do
					local x, z = room.box.x + outX * (room.box.w / 2 + 12) + outZ * side, room.box.z + outZ * (room.box.d / 2 + 12) + outX * side
					local there = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
					free = free and there ~= nil and there ~= false and there.wide
				end
				if free and try(spec.sets[1][1][1], room.box.x, room.box.z, turn * math.pi / 2, room.id) then
					table.insert(doors, { x = room.box.x + outX * 50, z = room.box.z + outZ * 50, w = if outX ~= 0 then 24 else 12, d = if outZ ~= 0 then 24 else 12 })
					done = true
					break
				end
			end
		end
		for _ = 1, if entry.square then 0 else 6 do
			local set, flip, mark = spec.sets[random:NextInteger(1, #spec.sets)], random:NextInteger(0, 1) == 1, #yard.things + 1
			for i, one in set do
				local u, v, angle = one[2], one[3], math.rad(one[4])
				if flip then
					u, v, angle = -u, -v, angle + math.pi
				end
				if board.turned[room.id] then
					u, v, angle = v, u, math.pi / 2 - angle
				end
				local row = Furniture.List[one[1]]
				angle += if row.class == "Fixed" and row.w < 20 then random:NextNumber(-0.14, 0.14) else random:NextNumber(-0.05, 0.05)
				local fine = try(one[1], room.box.x + u + random:NextNumber(-1.5, 1.5), room.box.z + v + random:NextNumber(-1.5, 1.5), angle, room.id, mark)
				if i == 1 then
					done = fine
					if not fine then
						break
					end
				end
			end
			if done then
				break
			end
		end
		if not done then
			return nil
		end
	end

	-- What the whole place is about, spread over all of it.
	for _, wish in land.spread do
		local cells, spots, tries = {}, {}, 0
		for _, room in board.rooms do
			if room.wide and room.id > 1 then
				for c = room.c, room.c + room.w - 1 do
					for r = room.r, room.r + room.h - 1 do
						table.insert(cells, { c, r, room.id })
					end
				end
			end
		end
		while #spots < wish.count and tries < 600 do
			tries += 1
			local cell = cells[random:NextInteger(1, #cells)]
			local x, z = middle(cell[1], cell[2])
			x, z = x + random:NextNumber(-15, 15), z + random:NextNumber(-15, 15)
			local far = x * x + z * z > 50 ^ 2
			for _, other in spots do
				far = far and (other[1] - x) ^ 2 + (other[2] - z) ^ 2 >= wish.apart ^ 2
			end
			if far and try(wish.kind, x, z, if wish.square then random:NextInteger(0, 3) * math.pi / 2 else angleOf(wish.kind), cell[3]) then
				table.insert(spots, { x, z })
			end
		end
		if #spots < wish.least then
			return nil
		end
	end

	-- Then something to hide behind, and something to trip over.
	for _, big in { true, false } do
		for _, room in board.rooms do
			local spec = if room.wide then land.zones[room.kind] else nil
			for c = room.c, if spec then room.c + room.w - 1 else 0 do
				for r = room.r, room.r + room.h - 1 do
					local odds = if big then (spec :: Zone).cover or land.cover else (spec :: Zone).clutter or land.clutter
					local want = ((spec :: Zone).fill or 1) * (if big then land.dense[1] else land.dense[2])
					local count = math.floor(want + random:NextNumber())
					local x, z = middle(c, r)
					for _ = 1, count do
						for _ = 1, 10 do
							local kind = pick(random, odds)
							local angle = angleOf(kind)
							local px, pz, host = x + random:NextNumber(-18, 18), z + random:NextNumber(-18, 18), nil :: number?
							if not big and random:NextNumber() < 0.75 then
								local near = {}
								for i, thing in yard.things do
									if yard.host[i] == i and math.abs(thing.x - x) < 22 and math.abs(thing.z - z) < 22 then
										table.insert(near, i)
									end
								end
								if #near > 0 then
									host = near[random:NextInteger(1, #near)]
									local at, box = yard.things[host :: number], Field.boxes(kind, 0, 0, angle)[1]
									local w, d = (at.w + box.w) / 2 + random:NextNumber(0.3, Field.Hug), (at.d + box.d) / 2 + random:NextNumber(0.3, Field.Hug)
									local side, slide = random:NextInteger(0, 1) * 2 - 1, random:NextNumber(-0.8, 0.8)
									if random:NextInteger(0, 1) == 1 then
										px, pz = at.x + side * w, at.z + slide * at.d / 2
									else
										px, pz = at.x + slide * at.w / 2, at.z + side * d
									end
								end
							end
							if try(kind, px, pz, angle, room.id, nil, host) then
								break
							end
						end
					end
				end
			end
		end
	end
	return yard
end

local function litter(random: Random, land: Lands.Land, board: Board, yard: Yard): { any }
	local list = {}
	for _, room in board.rooms do
		for c = room.c, if room.wide then room.c + room.w - 1 else 0 do
			for r = room.r, room.r + room.h - 1 do
				local x, z = middle(c, r)
				for _ = 1, land.thick do
					local px, pz = x + random:NextNumber(-20, 20), z + random:NextNumber(-20, 20)
					local kind, turn, scale = pick(random, land.litter), random:NextNumber(0, math.pi * 2), random:NextNumber(0.7, 1.3)
					local clear = math.abs(px) > 9 or pz > 20
					for _, thing in yard.things do
						clear = clear and not (math.abs(thing.x - px) < thing.w / 2 + 0.6 and math.abs(thing.z - pz) < thing.d / 2 + 0.6)
					end
					if clear then
						table.insert(list, { kind = kind, room = room.id, x = px, z = pz, turn = turn, scale = scale })
					end
				end
			end
		end
	end
	return list
end

-- Share of all spots with something as high as a person close by.
function Field.covered(plan: any): number
	local walk, near = Maze.blocked(plan, Maze.Body.Player), table.create(SIDE * SIDE, false) :: { boolean }
	for _, thing in plan.things do
		if thing.h >= 5.5 then
			local x1, x2 = math.max(0, math.ceil((thing.x - thing.w / 2 - Field.Cover + HALF) / STEP)), math.min(SIDE - 1, math.floor((thing.x + thing.w / 2 + Field.Cover + HALF) / STEP))
			local z1, z2 = math.max(0, math.ceil((thing.z - thing.d / 2 - Field.Cover) / STEP)), math.min(SIDE - 1, math.floor((thing.z + thing.d / 2 + Field.Cover) / STEP))
			for row = z1, z2 do
				for column = x1, x2 do
					near[row * SIDE + column + 1] = true
				end
			end
		end
	end
	local all, good = 0, 0
	for id, solid in walk do
		if not solid then
			all += 1
			good += if near[id] then 1 else 0
		end
	end
	return good / math.max(1, all)
end

function Field.attempt(seed: number, try: number, land: Lands.Land): (Plan?, string?)
	local random = Random.new(seed * 64 + try)
	local board = outline(random, land)
	local homes = zones(random, land, board)
	if not homes then
		return nil, "the zones did not fit"
	end
	local links, walls, border = borders(board, homes)
	local yard = furnish(random, land, board, homes)
	if not yard then
		return nil, "something important did not fit"
	end
	local plan: Plan = {
		seed = seed, tries = try, rooms = board.rooms, links = links, walls = walls, things = yard.things, shifts = {}, loot = {}, food = {}, hides = {},
		pieces = yard.pieces, border = border, homes = homes, land = land,
	} :: any
	local why = Maze.populate(plan, random, Maze.walk(plan, Maze.Body.Player))
	if why then
		return nil, why
	end
	-- Whatever hunts has to get nearly everywhere.
	local reached, open = 0, 0
	for _ in Maze.walk(plan, 7) do
		reached += 1
	end
	for _, solid in Maze.blocked(plan, 7) do
		open += if solid then 0 else 1
	end
	for _, home in homes do -- nobody that big stands inside a building
		open -= math.floor((CELL - 3 - 14) / STEP + 1) ^ 2
	end
	if reached < open * 0.95 then
		return nil, "a corner the hunter cannot reach"
	end
	if Field.covered(plan) < 0.8 then
		return nil, "too open"
	end
	plan.litter = litter(random, land, board, yard)
	local flats: { Ground.Flat } = { { x = 0, z = -4, w = 44, d = 30, level = 0, soft = 26 } }
	for _, home in homes do
		table.insert(flats, { x = home.x + home.outX * 2, z = home.z + home.outZ * 2, w = 42, d = 42, soft = 9 })
	end
	for _, piece in yard.pieces do
		local row = Furniture.List[piece.kind]
		if row.square then
			table.insert(flats, { x = piece.x, z = piece.z, w = 80, d = 80, soft = 16 })
		elseif math.max(row.w, row.d) >= 14 then -- long things would hang in the air on a hill
			local wide = math.max(row.w, row.d) * 0.8
			table.insert(flats, { x = piece.x, z = piece.z, w = wide, d = wide, soft = 12 })
		end
	end
	plan.height = Ground.new(seed + try * 13, land.ground, flats)
	return plan, nil
end

function Field.plan(seed: number, land: Lands.Land): Plan
	local reasons = {}
	for _, start in { seed, Field.SpareSeed } do
		for try = 1, Field.MaxTries do
			local plan, why = Field.attempt(start, try, land)
			if plan then
				return plan
			end
			reasons[why or "?"] = (reasons[why or "?"] or 0) + 1
		end
	end
	local list = {}
	for why, count in reasons do
		table.insert(list, `{why}: {count}`)
	end
	error(`no land for {land.id}: {table.concat(list, ", ")}`)
end

-- Behaves like Maze.of: the same rules for one place, wherever only a seed is passed on.
function Field.of(id: string): any
	local land = Lands.List[id]
	return setmetatable({ Land = land, Hunt = land.hunt, plan = function(seed: number): Plan
		return Field.plan(seed, land)
	end }, { __index = Maze })
end

return Field
