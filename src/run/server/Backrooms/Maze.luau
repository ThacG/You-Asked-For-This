--!strict
-- Buildings full of rooms, in map space: the empty offices, and every place in Themes. The permanent routes still work on the worst
-- day, when every moving wall shuts.
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Canals = require(script.Parent.Canals)
local Conveyors = require(script.Parent.Conveyors)
local Layout = require(script.Parent.Parent.Shop.Layout)
local Pool = require(game:GetService("ReplicatedStorage").Run.Pool)
local Rides = require(game:GetService("ReplicatedStorage").Run.Rides)
local Zoo = require(game:GetService("ReplicatedStorage").Run.Zoo)
local Themes = require(script.Parent.Themes)

export type Rect = Layout.Rect
export type Kind = Layout.Kind
export type Room = Layout.Room
export type Link = Layout.Link
export type Thing = Layout.Thing
export type Spot = Layout.Spot
export type Shift = { wall: Rect, link: number }
export type Plan = Layout.Plan & { shifts: { Shift } }

local Maze = {}
local CELL, GRID, HALF = Layout.Cell, Layout.Grid, Layout.Half
local STEP, SIDE = Layout.Step, Layout.Side
Maze.Cell, Maze.Grid, Maze.Half, Maze.Wall = CELL, GRID, HALF, Layout.Wall
Maze.Step, Maze.Side = STEP, SIDE
Maze.Width, Maze.Niche, Maze.Body, Maze.Safe = Layout.Width, Layout.Niche, Layout.Body, Layout.Safe
Maze.Speed, Maze.Slack, Maze.Seconds = Layout.Speed, Layout.Slack, Layout.Seconds
Maze.blocked, Maze.walk, Maze.portals = Layout.blocked, Layout.walk, Layout.portals
Maze.MaxTries, Maze.SpareSeed = 32, 7

Maze.Kinds = {
	Entrance = { name = "RECEPTION", w = 3, h = 1, wide = true, color = "B6C6BA" },
	Corridor = { name = "PASSAGE", w = 1, h = 1, wide = true, color = "C7C3B8" },
	Hall = { name = "MAIN HALL", w = 2, h = 2, wide = true, color = "BFBCAC" },
	Waiting = { name = "WAITING AREA", w = 2, h = 2, wide = true, color = "C6BDAE" },
	Office = { name = "ADMIN", w = 2, h = 2, wide = true, color = "B1B7B3" },
	Cubicles = { name = "ACCOUNTS", w = 2, h = 1, wide = true, color = "A6B3B9" },
	Archive = { name = "RECORDS", w = 2, h = 1, wide = true, color = "ADA9A3" },
	Meeting = { name = "MEETING", w = 2, h = 1, wide = true, color = "C6B7AA" },
	Kitchen = { name = "KITCHEN", w = 1, h = 1, wide = true, color = "BDC6BD" },
	Copy = { name = "COPY ROOM", w = 1, h = 1, wide = true, color = "C0C3C4" },
	Payroll = { name = "PAYROLL", w = 1, h = 1, wide = true, color = "BCB8B1" },
	Annex = { name = "ANNEX", w = 1, h = 1, wide = true, color = "B8B3AA" },
	Partition = { name = "PERSONNEL", w = 2, h = 1, wide = true, color = "BBB9B2" },
	Storage = { name = "SUPPLIES", w = 1, h = 1, wide = false, color = "B8ADA0" },
	Server = { name = "IT", w = 1, h = 1, wide = false, color = "9AA7AC" },
	Access = { name = "ACCESS", w = 1, h = 1, wide = false, color = "B6B4A9" },
	Guest = { name = "GUEST", w = 1, h = 1, wide = false, color = "A8B9B4" }, -- the locked rooms of the hotel
	Gate = { name = "GATE", w = 1, h = 1, wide = false, color = "9DB7C4" }, -- behind the gates of the airport
	-- The other decks of the ship, see decks in Themes
	Hold = { name = "HOLD", w = 2, h = 2, wide = true, color = "9A8C78" }, Engine = { name = "ENGINE ROOM", w = 2, h = 2, wide = true, color = "7F9485" },
	Gallery = { name = "GALLERY", w = 2, h = 2, wide = false, color = "B59A78" }, Sundeck = { name = "SUN DECK", w = 2, h = 2, wide = true, color = "C7B48E" },
	Bridge = { name = "BRIDGE", w = 2, h = 1, wide = true, color = "A9B8BE" }, Boats = { name = "LIFEBOATS", w = 2, h = 1, wide = true, color = "C9A98A" },
	Funnels = { name = "FUNNEL DECK", w = 2, h = 1, wide = true, color = "C29A92" },
} :: { [string]: Kind }

type Random = any
type Board = { rooms: { Room }, at: { [number]: Room } }

local function shuffle<T>(random: Random, list: { T }): { T }
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- Leave a blank column between rows so a neighbour never wraps around.
local function key(c: number, r: number): number
	return r * (GRID + 1) + c
end

local function put(board: Board, kind: string, c: number, r: number, turned: boolean?, size: number?)
	local spec = Maze.Kinds[kind]
	local w, h = if turned then spec.h else size or spec.w, if turned then spec.w else spec.h
	local box = { x = (c - 1 + w / 2) * CELL - HALF, z = (r - 1 + h / 2) * CELL, w = w * CELL, d = h * CELL }
	local room: Room = { id = #board.rooms + 1, kind = kind, wide = spec.wide, c = c, r = r, w = w, h = h, box = box }
	table.insert(board.rooms, room)
	for x = c, c + w - 1 do
		for z = r, r + h - 1 do
			board.at[key(x, z)] = room
		end
	end
end

-- Stagger the wings. Two straight runs of doorways are the only reliable landmarks on the way back.
-- basin: the hall is three cells wide and in the middle of the building, see shared/Pool.
local function placeRooms(random: Random, extra: { string }?, basin: boolean?): Board?
	local board: Board = { rooms = {}, at = {} }
	put(board, "Entrance", 4, 1)
	local halls = shuffle(random, { "Hall", "Office", "Waiting" })
	if basin then
		local at = table.find(halls, "Hall") :: number
		halls[1], halls[at] = halls[at], halls[1]
	end
	local pairs = { "Partition", "Cubicles" }
	for _, kind in shuffle(random, { "Archive", "Cubicles", "Meeting" }) do
		table.insert(pairs, kind)
	end
	local singles = shuffle(random, { "Kitchen", "Copy", "Annex" })
	local left, right, r, area = GRID, 1, 2, 3
	local function small(c: number, row: number)
		put(board, table.remove(singles) or (if random:NextInteger(1, 4) == 1 then "Payroll" else "Annex"), c, row)
	end
	local function pair(c: number, row: number, turned: boolean)
		put(board, table.remove(pairs) or "Partition", c, row, turned)
	end
	local runs = shuffle(random, { "Corridor", "Corridor", halls[3] })
	table.insert(runs, 2, halls[1])
	table.insert(runs, 4, halls[2])
	local starts, widths = {}, {}
	for i, kind in runs do
		if kind == "Corridor" then
			continue
		end
		widths[i] = random:NextInteger(5, 6)
		starts[i] = random:NextInteger(1, GRID - widths[i] + 1)
	end
	for i, kind in runs do
		local corridor = kind == "Corridor"
		local c, w = starts[i], widths[i]
		if corridor then
			w = random:NextInteger(4, 5)
			local a, b = math.max(2, i - 1), math.min(4, i + 1)
			local first = math.min(starts[a], starts[b])
			local last = math.max(starts[a] + widths[a], starts[b] + widths[b])
			c = random:NextInteger(first, last - w)
		end
		left, right = math.min(left, c), math.max(right, c + w - 1)
		if corridor then
			for x = c, c + w - 1 do
				put(board, kind, x, r)
			end
			r, area = r + 1, area + w
		else
			local size = if basin and kind == "Hall" then Pool.Hall.w else 2
			local hall = random:NextInteger(c, c + w - size)
			put(board, kind, hall, r, false, size)
			local x = c
			while x < c + w do
				if x == hall then
					x += size
				elseif x + 1 < c + w and x + 1 ~= hall and random:NextInteger(0, 1) == 1 then
					pair(x, r, false)
					small(x, r + 1)
					small(x + 1, r + 1)
					x += 2
				elseif x == c or x == c + w - 1 or (#singles > 0 and random:NextInteger(1, 3) == 1) then
					small(x, r)
					small(x, r + 1)
					x += 1
				else
					pair(x, r, true)
					x += 1
				end
			end
			r, area = r + 2, area + w * 2
		end
	end
	if right - left < 6 or #singles > 0 or #pairs > 2 then
		return nil
	end

	-- Tuck the safe rooms into corners first. Two doors make a shortcut for the crew alone.
	local corners, edges = {}, {}
	for c = 1, GRID do
		for row = 3, GRID do
			local id = key(c, row)
			if not board.at[id] then
				local count = 0
				for _, delta in { 1, -1, GRID + 1, -GRID - 1 } do
					if board.at[id + delta] then
						count += 1
					end
				end
				if count > 0 then
					table.insert(if count > 1 then corners else edges, { c, row })
				end
			end
		end
	end
	shuffle(random, corners)
	shuffle(random, edges)
	for i, kind in { "Access", "Server", "Storage", "Storage", "Server" } do
		if i > 3 and (area >= 52 or #corners == 0 or random:NextInteger(1, 3) == 1) then
			break
		end
		local spot = table.remove(if i == 1 then edges else corners) or table.remove(edges)
		if not spot then
			return nil
		end
		put(board, kind, spot[1], spot[2])
		area += 1
	end
	if area > 52 then
		return nil
	end
	-- Rooms a place has on top: each beside a room with a wide way, so that there is a door into it.
	if extra then
		local free = {}
		for c = 1, GRID do
			for row = 2, GRID do
				local id = key(c, row)
				if not board.at[id] then
					for _, delta in { 1, -1, GRID + 1, -GRID - 1 } do
						local near = board.at[id + delta]
						if near and near.wide and near.id > 1 then
							table.insert(free, { c, row })
							break
						end
					end
				end
			end
		end
		if #free < #extra then
			return nil
		end
		shuffle(random, free)
		for i, kind in extra do
			put(board, kind, free[i][1], free[i][2])
		end
	end
	return board
end

-- Count neighbours, not openings. A pair of doors in one wall is still only one way out.
local function routes(rooms: { Room }, links: { Link }): boolean
	local ways: { { number } } = {}
	local loops, wide = 1, 0
	for i, room in rooms do
		ways[i] = {}
		if room.wide then
			wide += 1
		end
	end
	for _, link in links do
		if link.kind ~= "Door" then
			table.insert(ways[link.a], link.b)
			table.insert(ways[link.b], link.a)
			loops += 1
		else
			table.insert(ways[link.b], link.a) -- safe rooms go down last
		end
	end
	if loops - wide < 5 then
		return false
	end
	for i, room in rooms do
		if room.wide and #ways[i] < (if i == 1 then 1 else 2) then
			return false
		end
	end

	-- Lose one room at a time. A narrow shortcut cannot rescue a stranded hunter.
	local function reached(skip: number): (number, number)
		local queue, seen = { 1 }, { [1] = true, [skip] = true }
		local head = 1
		while head <= #queue do
			for _, to in ways[queue[head]] do
				if not seen[to] then
					seen[to] = true
					table.insert(queue, to)
				end
			end
			head += 1
		end
		local safe = 0
		for _, room in rooms do
			if not room.wide then
				for _, near in ways[room.id] do
					if near ~= skip and seen[near] then
						safe += 1
						break
					end
				end
			end
		end
		return #queue, #queue + safe
	end
	local connected, total = reached(0)
	if connected ~= wide or total ~= #rooms then
		return false
	end
	for i, room in rooms do
		if i > 1 and room.wide and not (#ways[1] == 1 and ways[1][1] == i) then
			local hunters, people = reached(i)
			if wide - 1 - hunters > wide / 4 or #rooms - 1 - people > #rooms / 4 then
				return false
			end
		end
	end
	return true
end

local function along(x: number, z: number, axis: "X" | "Z", length: number): Rect
	return if axis == "X" then { x = x, z = z, w = length, d = 1 } else { x = x, z = z, w = 1, d = length }
end

-- Try closing shared walls in random order. Only redundant openings may move.
-- taken: how wide an opening beside a belt may be, see Conveyors. probe: only asks whether these rooms can work at all.
local function connect(board: Board, random: Random, theme: Themes.Theme?, taken: { [number]: number }?, probe: boolean?): ({ Link }?, { Shift }?)
	local all: { Link } = {}
	local function touch(a: Room?, b: Room?, x: number, z: number, axis: "X" | "Z")
		if a and b and a ~= b and (a.wide or b.wide) and not (taken and taken[z * 400 + x] == 0) then
			local wide = a.wide and b.wide
			table.insert(all, {
				a = math.min(a.id, b.id), b = math.max(a.id, b.id), kind = if wide then "Wide" else "Door",
				x = x, z = z, along = axis, width = if not wide then Maze.Width.Door else taken and taken[z * 400 + x] or Maze.Width.Wide,
			})
		end
	end
	for c = 1, GRID do
		for r = 1, GRID do
			local a = board.at[key(c, r)]
			touch(a, board.at[key(c + 1, r)], c * CELL - HALF, r * CELL - 20, "Z")
			touch(a, board.at[key(c, r + 1)], c * CELL - HALF - 20, r * CELL, "X")
		end
	end
	local links: { Link }, spare: { Link }, seen: { [number]: boolean } = {}, {}, {}
	for _, link in shuffle(random, all) do
		local id = link.a * 100 + link.b
		table.insert(if seen[id] then spare else links, link)
		seen[id] = true
	end
	local rooms = board.rooms
	-- A room that has one door only: the first one towards a passage, else the first one at all.
	local single = theme and theme.single
	if single then
		local keep: { [number]: Link } = {}
		local best: { [number]: number } = {}
		for _, link in links do
			for _, id in { link.a, link.b } do
				local other = rooms[if link.a == id then link.b else link.a]
				local rank = if other.kind == "Corridor" then 3 elseif other.wide then 2 else 1
				if single[rooms[id].kind] and rank > (best[id] or 0) then
					keep[id], best[id] = link, rank
				end
			end
		end
		for i = #links, 1, -1 do
			local link = links[i]
			for _, id in { link.a, link.b } do
				if single[rooms[id].kind] and keep[id] ~= link then
					table.remove(links, i)
					break
				end
			end
		end
	end
	-- A hall that is wide against its back wall may not have an opening there or in the two walls beside it, see "clear" in Themes.
	for _, room in if theme then rooms else {} do
		local role = (theme :: Themes.Theme).rooms[room.kind]
		if not role or not role.clear then
			continue
		end
		local box, found = room.box, false
		for _, quarter in shuffle(random, { 0, 1, 2, 3 }) do
			local way = ({ [0] = { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } })[quarter]
			local shut: { [number]: boolean } = {}
			for _, at in { { -20, -40 }, { 20, -40 }, { -40, -20 }, { 40, -20 } } do -- u along the back wall, v from the middle
				local u, v = at[1], at[2]
				shut[(box.z + way[2] * v + way[1] * u) * 400 + box.x + way[1] * v + way[2] * u] = true
			end
			local function free(list: { Link }): { Link }
				local left = {}
				for _, link in list do
					if not shut[link.z * 400 + link.x] then
						table.insert(left, link)
					end
				end
				return left
			end
			local try, others = free(links), free(spare)
			local have: { [number]: boolean } = {}
			for _, link in try do
				have[link.a * 100 + link.b] = true
			end
			for i = #others, 1, -1 do -- two rooms that lost their opening may have a second wall
				local link = others[i]
				if not have[link.a * 100 + link.b] then
					have[link.a * 100 + link.b] = true
					table.insert(try, table.remove(others, i) :: Link)
				end
			end
			if routes(rooms, try) then
				links, spare, found = try, others, true
				;(room :: any).great = quarter
				break
			end
		end
		if not found then
			return nil, nil
		end
	end
	if not routes(rooms, links) then
		return nil, nil
	elseif probe then
		return links, {}
	end
	for i = #links, 1, -1 do
		local link = links[i]
		if link.a == 1 or link.kind == "Door" or (rooms[link.a].kind == "Corridor" and rooms[link.b].kind == "Corridor") then
			continue
		end
		table.remove(links, i)
		if routes(rooms, links) then
			table.insert(spare, link)
		else
			table.insert(links, i, link)
		end
	end

	-- With rooms that have one door, no single room may be in the way to too many others.
	if theme and theme.single then
		local next: { { number } } = {}
		for i = 1, #rooms do
			next[i] = {}
		end
		for _, link in links do
			table.insert(next[link.a], link.b)
			table.insert(next[link.b], link.a)
		end
		local wide = 0
		for _, room in rooms do
			wide += if room.wide then 1 else 0
		end
		for i = 2, #rooms do
			if not rooms[i].wide or (#next[1] == 1 and next[1][1] == i) then
				continue
			end
			for _, hunter in { false, true } do
				local seen, stack, reached = { [1] = true }, { 1 }, 0
				while #stack > 0 do
					local from = table.remove(stack) :: number
					reached += 1
					for _, to in next[from] do
						if not seen[to] and to ~= i and (not hunter or rooms[to].wide) then
							seen[to] = true
							table.insert(stack, to)
						end
					end
				end
				local total = if hunter then wide else #rooms
				if total - 1 - reached > total / 4 then
					return nil, nil
				end
			end
		end
	end
	local shifts: { Shift } = {}
	local want = random:NextInteger(5, 9)
	for _, link in shuffle(random, spare) do
		if link.z < 80 then
			continue
		end
		local apart = true
		for _, shift in shifts do
			apart = apart and (link.x - shift.wall.x) ^ 2 + (link.z - shift.wall.z) ^ 2 >= 72 ^ 2
		end
		if apart then
			table.insert(links, link)
			table.insert(shifts, { wall = along(link.x, link.z, link.along, link.width), link = #links })
			if #shifts == want then
				break
			end
		end
	end
	return links, shifts
end

-- Each edge belongs to just one square, including edges facing unused space.
-- ahead: another storey that far along Z. It has no niche for the capsule.
local function shell(board: Board, links: { Link }, ahead: number?): { Rect }
	local walls: { Rect }, gaps: { [number]: number } = {}, {}
	local function id(x: number, z: number): number
		return z * 400 + x
	end
	for _, link in links do
		gaps[id(link.x, link.z - (ahead or 0))] = link.width
	end
	local function edge(a: Room?, b: Room?, x: number, z: number, axis: "X" | "Z")
		if a == b or (x == 0 and z == 0) then
			return
		end
		local gap = gaps[id(x, z)]
		if gap then
			local offset = (CELL + gap) / 4
			for _, side in { -offset, offset } do
				table.insert(walls, along(if axis == "X" then x + side else x, if axis == "Z" then z + side else z, axis, (CELL - gap) / 2))
			end
		else
			table.insert(walls, along(x, z, axis, CELL))
		end
	end
	for c = 0, GRID do
		for r = 0, GRID do
			local a = board.at[key(c, r)]
			if r > 0 then
				edge(a, board.at[key(c + 1, r)], c * CELL - HALF, r * CELL - 20, "Z")
			end
			if c > 0 then
				edge(a, board.at[key(c, r + 1)], c * CELL - HALF - 20, r * CELL, "X")
			end
		end
	end
	if ahead then
		for _, wall in walls do
			wall.z += ahead
		end
		return walls
	end
	local niche = Maze.Niche
	for _, side in { -1, 1 } do
		table.insert(walls, along(side * niche.w / 2, -niche.d / 2, "Z", niche.d + 1))
	end
	table.insert(walls, along(0, -niche.d, "X", niche.w + 1))
	return walls
end
Maze.shell = shell

-- Grow a crooked wall on the 20 stud lattice. Joining only new points leaves a way around every branch.
local function partitions(random: Random, walls: { Rect }, box: Rect)
	local points = { { 0, 0 } }
	local used = { [0] = true }
	local want = random:NextInteger(6, 8)
	while #points <= want do
		local choices = {}
		for _, point in points do
			for _, step in { { -20, 0 }, { 20, 0 }, { 0, 20 }, { 0, -20 } } do
				local x, z = point[1] + step[1], point[2] + step[2]
				if math.abs(x) <= 20 and math.abs(z) <= 20 and not used[x * 100 + z] then
					table.insert(choices, { x, z, step[1], step[2] })
				end
			end
		end
		local pick = choices[random:NextInteger(1, #choices)]
		local x, z = pick[1], pick[2]
		table.insert(walls, along(box.x + x - pick[3] / 2, box.z + z - pick[4] / 2, if pick[3] == 0 then "Z" else "X", 20))
		table.insert(points, { x, z })
		used[x * 100 + z] = true
	end
end

local function furnish(random: Random, rooms: { Room }, links: { Link }, walls: { Rect }): { Thing }
	local things: { Thing } = {}
	for _, room in rooms do
		local kind, box = room.kind, room.box
		local turned = box.d > box.w or (box.d == box.w and kind ~= "Corridor" and kind ~= "Hall" and random:NextInteger(0, 1) == 1)
		local function add(name: string, u: number, v: number, w: number, d: number, h: number)
			table.insert(things, if turned
				then { kind = name, room = room.id, x = box.x + v, z = box.z + u, w = d, d = w, h = h }
				else { kind = name, room = room.id, x = box.x + u, z = box.z + v, w = w, d = d, h = h })
		end
		local side = if random:NextInteger(0, 1) == 1 then 1 else -1
		if kind == "Entrance" then
			add("Desk", side * 39, -15, 9, 5, 3.4)
			add("Chair", side * 39, -10, 3, 3, 3.5)
			add("Plant", -side * 54, -16, 3, 3, 5)
			for _, x in { -20, 20 } do
				add("Pillar", x, 2, 4, 4, 12)
			end
		elseif kind == "Corridor" then
			-- The jambs line up for the length of the passage. Files fill the blind bays.
			for _, sign in { -1, 1 } do
				local open = false
				for _, link in links do
					if link.x == box.x and link.z == box.z + sign * 20 then
						open = true
						break
					end
				end
				if not open then
					for _, x in { -9, 9 } do
						add("CabinetRow", x, sign * 17.5, 18, 4, 7)
					end
					for _, x in { -12, 12 } do
						add("Cabinet", x, sign * 14, 5, 3, 7)
					end
				end
			end
		elseif kind == "Waiting" then
			-- One chair among the pillars. Half a wall hides a crouching person and nothing else.
			add("Chair", side * 13, -7, 3, 3, 3.5)
			for _, x in { -20, 20 } do
				for _, z in { -20, 20 } do
					add("Pillar", x, z, 4, 4, 12)
				end
			end
			add("HalfWall", -side * 6, 20, 14, 1, 5)
			add("HalfWall", side * 6, -20, 14, 1, 5)
		elseif kind == "Hall" then
			-- One corner of the old office still stands among the columns.
			local corner = if random:NextInteger(0, 1) == 1 then 20 else -20
			table.insert(walls, along(box.x + side * 10, box.z + corner, "X", 20))
			table.insert(walls, along(box.x + side * 20, box.z + corner / 2, "Z", 20))
			for _, x in { -20, 0, 20 } do
				for _, z in { -20, 0, 20 } do
					if (x == side * 20 and z ~= -corner) or (x == 0 and z == corner) then
						continue
					end
					if x == -side * 20 or random:NextInteger(1, 3) ~= 1 then
						add("Pillar", x + random:NextInteger(-1, 1), z + random:NextInteger(-1, 1), 4, 4, 12)
					end
				end
			end
		elseif kind == "Office" then
			partitions(random, walls, box)
		elseif kind == "Partition" then
			table.insert(walls, along(box.x, box.z, if turned then "Z" else "X", random:NextInteger(1, 4) * 8))
		elseif kind == "Annex" then
			table.insert(walls, along(box.x, box.z, if turned then "Z" else "X", 8))
		elseif kind == "Access" then
			-- The one door opens onto a blank wall. Only the crew fits round the ends.
			for _, link in links do
				if link.b == room.id then
					table.insert(walls, along(box.x, box.z, link.along, 24))
				end
			end
		elseif kind == "Cubicles" then
			for _, x in { -16, 0, 16 } do
				add("Cubicle", x, side * 3.5, 10, 1, 5)
				add("Desk", x, side * 0.5, 9, 5, 3.4)
				add("Chair", x, -side * 3.5, 3, 3, 3.5)
				side = -side
			end
		elseif kind == "Archive" then
			for _, x in { -9, 9 } do
				for _, z in { -2, 2 } do
					add("CabinetRow", x, z, 18, 4, 7)
				end
			end
		elseif kind == "Meeting" then
			add("Table", 0, 0, 14, 6, 3.2)
			for _, x in { -9, 9 } do
				for _, z in { -2, 2 } do
					add("Chair", x, z, 3, 3, 3.5)
				end
			end
		elseif kind == "Kitchen" then
			add("Counter", 0, 0, 14, 4, 4)
			add("Cooler", side * 16, -17, 2.5, 2.5, 5)
		elseif kind == "Payroll" then
			add("Desk", 0, side, 9, 5, 3.4)
			add("Chair", 0, -side * 3.5, 3, 3, 3.5)
			add("Plant", side * 17, 17, 3, 3, 5)
		elseif kind == "Copy" then
			add("Copier", side * 16, 16, 5, 4, 4)
			add("Cabinet", side * 16, -17, 5, 3, 7)
			add("Boxes", -side * 16, 16, 5, 5, 4)
		elseif kind == "Storage" or kind == "Server" then
			for _, x in { -15, 15 } do
				for _, z in { -15, 15 } do
					if kind == "Server" then
						add("ServerRack", x, z, 5, 4, 8)
					else
						add("Boxes", x, z, 5, 5, 4)
					end
				end
			end
		end
	end
	return things
end

-- Walls inside a room of a themed place, the same shapes as in the offices.
local function inner(random: Random, room: Room, turned: boolean, shape: string, links: { Link }, walls: { Rect })
	local box = room.box
	if shape == "Grid" then
		partitions(random, walls, box)
	elseif shape == "Corner" then
		local side = if random:NextInteger(0, 1) == 1 then 30 else -30 -- a spur between two openings
		table.insert(walls, if random:NextInteger(0, 1) == 1 then along(box.x + side, box.z, "X", 20) else along(box.x, box.z + side, "Z", 20))
	elseif shape == "Split" then
		table.insert(walls, along(box.x, box.z, if turned then "Z" else "X", random:NextInteger(1, 4) * 8))
	elseif shape == "Stub" then
		table.insert(walls, along(box.x, box.z, if turned then "Z" else "X", 8))
	elseif shape == "Blank" then
		for _, link in links do
			if link.b == room.id then
				table.insert(walls, along(box.x, box.z, link.along, 24))
			end
		end
	end
end

type Wish = { thing: Thing, force: boolean }
local GAP = 0.65 -- from the middle of a wall to the back of what stands against it
local LANE = 7.6 -- half of what the biggest hunter needs to pass

-- Watches one room while it is furnished, for a body of this size: can it still get from every opening to every other one? And for
-- people: is there any spot they could not walk out of?
type Guard = { paint: (Rect) -> (), fine: () -> boolean, keep: () -> { boolean }, back: ({ boolean }) -> () }
local function guard(room: Room, links: { Link }, walls: { Rect }, body: number, all: boolean): Guard
	local box = room.box
	local left, top = box.x - box.w / 2, box.z - box.d / 2
	local wide, deep = box.w / STEP + 1, box.d / STEP + 1
	local size = wide * deep
	local solid, edge = table.create(size, false) :: { boolean }, body - 0.01
	local function paint(item: Rect)
		local x1, x2 = math.max(0, math.ceil((item.x - item.w / 2 - edge - left) / STEP)), math.min(wide - 1, math.floor((item.x + item.w / 2 + edge - left) / STEP))
		local z1, z2 = math.max(0, math.ceil((item.z - item.d / 2 - edge - top) / STEP)), math.min(deep - 1, math.floor((item.z + item.d / 2 + edge - top) / STEP))
		for z = z1, z2 do
			for id = z * wide + x1 + 1, z * wide + x2 + 1 do
				solid[id] = true
			end
		end
	end
	for _, wall in walls do
		if math.abs(wall.x - box.x) < (wall.w + box.w) / 2 + edge and math.abs(wall.z - box.z) < (wall.d + box.d) / 2 + edge then
			paint(wall)
		end
	end
	local doors = {}
	for _, link in links do
		if (all or link.kind == "Wide") and (link.a == room.id or link.b == room.id) then
			table.insert(doors, (link.z - top) / STEP * wide + (link.x - left) / STEP + 1)
		end
	end
	local queue = table.create(size, 0) :: { number }
	local function flood(): (number, number) -- openings connected to the first one, and spots that are not
		local seen = table.clone(solid)
		local tail = 0
		if doors[1] then
			queue[1], seen[doors[1]], tail = doors[1], true, 1
			local head = 1
			while head <= tail do
				local id = queue[head]
				head += 1
				local column = (id - 1) % wide
				if column > 0 and not seen[id - 1] then
					seen[id - 1] = true
					tail += 1
					queue[tail] = id - 1
				end
				if column < wide - 1 and not seen[id + 1] then
					seen[id + 1] = true
					tail += 1
					queue[tail] = id + 1
				end
				if id > wide and not seen[id - wide] then
					seen[id - wide] = true
					tail += 1
					queue[tail] = id - wide
				end
				if id + wide <= size and not seen[id + wide] then
					seen[id + wide] = true
					tail += 1
					queue[tail] = id + wide
				end
			end
		end
		local count = 0
		for _, id in doors do
			count += if seen[id] and not solid[id] then 1 else 0
		end
		return count, if all and table.find(seen, false) then 1 else 0
	end
	local most = flood()
	return {
		paint = paint,
		fine = function(): boolean
			local ways, lost = flood()
			return ways == most and lost == 0
		end,
		keep = function(): { boolean }
			return table.clone(solid)
		end,
		back = function(old)
			solid = old
		end,
	}
end

-- Puts the furniture of a theme into the rooms. A piece that would block a way, a lever or another piece is left out.
local function dress(random: Random, rooms: { Room }, links: { Link }, walls: { Rect }, moving: number, theme: Themes.Theme, net: any?, pool: Pool.Net?): { Thing }?
	local things: { Thing } = {}
	local belts = if net then Conveyors.solid(net) else {} -- nothing stands on them, and no way may need them
	local water = if pool then table.clone(pool.canals) :: { any } else {} -- nothing stands in it, but everybody walks through it
	if pool and pool.spread then
		table.insert(water, pool.spread)
	end
	-- Lift doors on corridor walls without an opening, far apart. They come first, so that the furniture makes room.
	local lifts: { [number]: { { number } } } = {}
	if theme.lifts then
		local found: { { number } } = {}
		local lobby = { x = 0, z = 0 }
		for _, room in rooms do
			if room.kind == "Hall" then
				lobby = room.box
			end
		end
		for _, room in rooms do
			if room.kind ~= "Corridor" then
				continue
			end
			local box, open = room.box, {}
			for _, link in links do
				if link.a == room.id or link.b == room.id then
					open[link.z * 400 + link.x] = true
				end
			end
			for _, way in { { 0, 1 }, { 0, -1 } } do -- the long walls, the middle of the corridor stays free
				local ex, ez = box.x - way[1] * box.w / 2, box.z - way[2] * box.d / 2
				if not open[ez * 400 + ex] and not (ex == 0 and ez == 0) and (ex - lobby.x) ^ 2 + (ez - lobby.z) ^ 2 >= 70 ^ 2 then
					table.insert(found, { room.id, ex, ez, way[1], way[2] })
				end
			end
		end
		shuffle(random, found)
		local picked: { { number } } = {}
		for _, apart in { 120, 80 } do
			for _, one in found do
				local fine = #picked < theme.lifts and not table.find(picked, one)
				for _, other in picked do
					fine = fine and (one[2] - other[2]) ^ 2 + (one[3] - other[3]) ^ 2 >= apart ^ 2
				end
				if fine then
					table.insert(picked, one)
				end
			end
		end
		if #picked < theme.lifts then
			return nil
		end
		for _, one in picked do
			lifts[one[1]] = lifts[one[1]] or {}
			table.insert(lifts[one[1]], one)
		end
	end
	for _, room in rooms do
		local role, box = theme.rooms[room.kind], room.box
		local corridor = room.kind == "Corridor"
		local turned = not corridor and (box.d > box.w or (box.d == box.w and random:NextInteger(0, 1) == 1))
		if role.inner then
			local first = #walls + 1
			inner(random, room, turned, role.inner, links, walls)
			for i = #walls, first, -1 do -- none of them across a belt or a canal
				for _, belt in if pool then water else belts do
					if math.abs(walls[i].x - belt.x) < (walls[i].w + belt.w) / 2 and math.abs(walls[i].z - belt.z) < (walls[i].d + belt.d) / 2 then
						table.remove(walls, i)
						break
					end
				end
			end
		end
		local ways: { Rect }, solid: { Rect } = {}, {}
		local open: { [number]: boolean } = {} -- the cell edges with an opening
		for i, link in links do
			if link.a == room.id or link.b == room.id then
				open[link.z * 400 + link.x] = true
				local x, z = math.clamp(link.x, box.x - box.w / 2 + 20, box.x + box.w / 2 - 20), math.clamp(link.z, box.z - box.d / 2 + 20, box.z + box.d / 2 - 20)
				local half = if link.kind == "Door" then 4 else LANE
				table.insert(ways, if link.along == "X" then { x = link.x, z = (link.z + z) / 2, w = half * 2, d = 20 } else { x = (link.x + x) / 2, z = link.z, w = 20, d = half * 2 })
				table.insert(ways, { x = x, z = z, w = half * 2, d = half * 2 })
				if theme.levers and i > #links - moving then -- a lever on both sides of a gate
					for _, side in { -16.5, 16.5 } do
						table.insert(solid, if link.along == "X" then { x = link.x + side, z = link.z, w = 4, d = 10 } else { x = link.x, z = link.z + side, w = 10, d = 4 })
					end
				end
			end
		end
		if room.id == 1 then -- straight ahead when the doors open
			table.insert(solid, { x = 0, z = 14, w = 34, d = 28 })
		end
		if role.track then -- the safe of the ship rolls across the middle
			table.insert(solid, { x = box.x, z = box.z, w = (if box.w > CELL then 23 else 19.5) * 2, d = 9 })
		end
		for _, wall in walls do
			if math.abs(wall.x - box.x) < (wall.w + box.w) / 2 - 1 and math.abs(wall.z - box.z) < (wall.d + box.d) / 2 - 1 then
				table.insert(solid, wall)
			end
		end
		for _, one in water do
			if math.abs(one.x - box.x) < (one.w + box.w) / 2 and math.abs(one.z - box.z) < (one.d + box.d) / 2 then
				table.insert(solid, { x = one.x, z = one.z, w = one.w + 1, d = one.d + 1 })
			end
		end
		local firm = walls
		if #belts > 0 then
			firm = table.move(belts, 1, #belts, #walls + 1, table.clone(walls))
			for _, belt in belts do
				if math.abs(belt.x - box.x) < (belt.w + box.w) / 2 and math.abs(belt.z - box.z) < (belt.d + box.d) / 2 then -- a long piece runs through several rooms
					table.insert(solid, belt)
				end
			end
		end
		local guards = { guard(room, links, walls, Maze.Body.Player, true) } -- people step over a belt, so none of them is a trap
		if room.wide then
			table.insert(guards, guard(room, links, firm, Maze.Body.Hunter + 1, false))
		end
		local wishes: { Wish } = {}
		local function add(kind: string, x: number, z: number, faceX: number, faceZ: number, force: boolean?)
			local size = Furniture.List[kind]
			local w, d = if faceX == 0 then size.w else size.d, if faceX == 0 then size.d else size.w
			if math.abs(x - box.x) + w / 2 <= box.w / 2 - 0.6 and math.abs(z - box.z) + d / 2 <= box.d / 2 - 0.6 then
				table.insert(wishes, { force = force == true, thing = { kind = kind, room = room.id, x = x, z = z, w = w, d = d, h = size.h, turn = math.atan2(-faceX, faceZ) } })
			end
		end
		local DIRS = { [0] = { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }
		for _, one in lifts[room.id] or {} do
			local ex, ez, way = one[2], one[3], { one[4], one[5] }
			local deep = GAP + Furniture.List.LiftDoor.d / 2
			add("LiftDoor", ex + way[1] * deep, ez + way[2] * deep, way[1], way[2], true)
			local front = GAP + Furniture.List.LiftDoor.d + 4.3 -- and nothing stands in front of its gate
			table.insert(solid, { x = ex + way[1] * front, z = ez + way[2] * front, w = if way[1] == 0 then 12 else 8, d = if way[1] == 0 then 8 else 12 })
		end
		if net and room.id == 1 then -- the board hangs on the side wall across from the belt
			local side = if net.landing.x > 0 then -1 else 1
			add("FlapBoard", side * (box.w / 2 - GAP - Furniture.List.FlapBoard.d / 2), box.z, -side, 0, true)
		end
		if theme.basin and room.kind == "Copy" then -- open in front, so its back stands at a wall without an opening
			local deep, placed = 20 - GAP - Furniture.List.SaunaHut.d / 2, false
			for _, quarter in shuffle(random, { 0, 1, 2, 3 }) do
				local way = DIRS[quarter]
				if not open[(box.z - way[2] * 20) * 400 + box.x - way[1] * 20] then
					add("SaunaHut", box.x - way[1] * deep, box.z - way[2] * deep, way[1], way[2], true)
					table.insert(solid, { x = box.x + way[1] * 3, z = box.z + way[2] * 3, w = 12, d = 12 }) -- and the way in stays free
					placed = true
					break
				end
			end
			if not placed and pool then
				return nil
			end
		end
		if theme.upstairs and room.kind == "Payroll" then -- the lever is on this desk, so it comes first, at a wall without an opening
			local placed, deep, aside = false, 20 - GAP - Furniture.List.ControlDesk.d / 2, 20 - GAP - Furniture.List.ControlDesk.w / 2
			for _, quarter in shuffle(random, { 0, 1, 2, 3 }) do
				local way = DIRS[quarter]
				if not placed and not open[(box.z - way[2] * 20) * 400 + box.x - way[1] * 20] then
					placed = true
					add("ControlDesk", box.x - way[1] * deep, box.z - way[2] * deep, way[1], way[2], true)
				end
			end
			if not placed then -- a way through every wall, so into a corner
				local side = if random:NextInteger(0, 1) == 1 then 1 else -1
				add("ControlDesk", box.x + side * aside, box.z - deep, 0, 1, true)
			end
		end
		if net and role.great then
			(room :: any).great = 0 -- round the carousel every side is the front
		end
		if pool and room.id == pool.hall then -- the basin, the tower with its boards over the water, and the chair across from it
			(room :: any).great = 0
			local b, side = pool.basin, pool.tower
			add("PoolBasin", b.x, b.z, 0, 1, true)
			add("DivingTower", b.x + side * (b.w / 2 + 1), b.z, -side, 0, true)
			add("LifeguardChair", b.x - side * (b.w / 2 + 4.5), b.z, side, 0, true)
		end
		if role.great then
			local turns, back = shuffle(random, { 0, 1, 2, 3 }), (room :: any).great :: number?
			for _, quarter in turns do
				local way, free = DIRS[quarter], true
				for _, u in { -20, 20 } do
					free = free and not open[(box.z - way[2] * 40 + way[1] * u) * 400 + box.x - way[1] * 40 + way[2] * u]
				end
				back = back or (if free then quarter else nil)
			end
			if not back then
				return nil
			end
			(room :: any).great = back -- the way its back wall looks, see Great
			local way = DIRS[back]
			for _, piece in role.great :: { any } do
				local u, v, face = piece[2], piece[3] - 40, DIRS[(back + (piece[4] or 0)) % 4]
				if (role.clear or role.low) and way[1] ~= 0 then
					u = -u -- so that a piece turned towards the middle stays turned there, whichever wall is the back
				end
				add(piece[1], box.x + way[1] * v + way[2] * u, box.z + way[2] * v + way[1] * u, face[1], face[2], not piece[5])
			end
			if role.low then -- only its furniture is a hall's
				(room :: any).great, (room :: any).back = nil, back
			end
		end
		if role.sets then
			for _, piece in role.sets[random:NextInteger(1, #role.sets)] do
				local way = DIRS[piece[4] % 4]
				if turned then
					add(piece[1], box.x + piece[3], box.z + piece[2], way[2], way[1], piece[5])
				else
					add(piece[1], box.x + piece[2], box.z + piece[3], way[1], way[2], piece[5])
				end
			end
		end
		for _, one in if pool and room.id ~= pool.hall and room.id > 1 then water else {} do -- columns to hold on to when the waves come
			if one.dx and math.abs(one.x - box.x) < (one.w + box.w) / 2 - 6 and math.abs(one.z - box.z) < (one.d + box.d) / 2 - 6 then
				local aside, off = (if random:NextInteger(0, 1) == 1 then 1 else -1) * (Pool.Canal.wide / 2 + 2.8), random:NextInteger(-5, 5)
				if one.dx ~= 0 then
					add("TiledColumn", math.clamp(one.x, box.x - box.w / 2 + 14, box.x + box.w / 2 - 14) + off, one.z + aside, 0, 1, true)
				else
					add("TiledColumn", one.x + aside, math.clamp(one.z, box.z - box.d / 2 + 14, box.z + box.d / 2 - 14) + off, 0, 1, true)
				end
			end
		end
		if role.sides then
			for c = room.c, room.c + room.w - 1 do
				for r = room.r, room.r + room.h - 1 do
					local x, z = (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
					for quarter = 0, 3 do
						local way = DIRS[quarter]
						local ex, ez = x - way[1] * 20, z - way[2] * 20
						local outer = math.abs(math.abs(ex - box.x) - box.w / 2) < 1 and way[1] ~= 0 or math.abs(math.abs(ez - box.z) - box.d / 2) < 1 and way[2] ~= 0
						if not outer or open[ez * 400 + ex] or (corridor and way[1] ~= 0) or (ex == 0 and ez == 0) then
							continue
						end
						for _, piece in role.sides[random:NextInteger(1, #role.sides)] do
							local face = DIRS[(quarter + (piece[3] or 0)) % 4]
							local size = Furniture.List[piece[1]]
							local deep = GAP + (piece[4] or 0) + (if (piece[3] or 0) % 2 == 0 then size.d else size.w) / 2
							add(piece[1], ex + way[1] * deep + way[2] * piece[2], ez + way[2] * deep + way[1] * piece[2], face[1], face[2])
						end
					end
				end
			end
		end
		if role.corners then
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					if random:NextNumber() < (role.chance or 0.5) then
						local kind = role.corners[random:NextInteger(1, #role.corners)]
						local size, flat = Furniture.List[kind], random:NextInteger(0, 1) == 1 -- its back to one of the two walls
						local w, d = if flat then size.w else size.d, if flat then size.d else size.w
						add(kind, box.x + sx * (box.w / 2 - GAP - w / 2), box.z + sz * (box.d / 2 - GAP - d / 2), if flat then 0 else -sx, if flat then -sz else 0)
					end
				end
			end
		end

		-- Nearly always everything fits. Only if somebody would be stuck, start again and ask after every piece.
		local empty = {}
		for i, watch in guards do
			empty[i] = watch.keep()
		end
		for _, careful in { false, true } do
			local mine: { Thing } = {}
			for _, wish in wishes do
				local thing, clear = wish.thing, true
				if thing.kind == "PoolBasin" then -- it comes first, and the canals end at it
					table.insert(mine, thing)
					for _, watch in guards do
						watch.paint(thing)
					end
					continue
				end
				for _, list in { mine, solid, if wish.force then {} else ways } :: { { any } } do
					for _, item in list do
						if math.abs(item.x - thing.x) < (item.w + thing.w) / 2 + 0.1 and math.abs(item.z - thing.z) < (item.d + thing.d) / 2 + 0.1 and not (thing.kind == "Pillar" and room.id == 1) and not (thing.kind == "BaggageTower" and item.w == item.d) and not (thing.kind == "DivingTower" and item.kind == "PoolBasin") then -- the tower stands inside the carousel, the other one over the water
							clear = false
							break
						end
					end
				end
				if clear then
					local before = {}
					for i, watch in guards do
						before[i] = if careful then watch.keep() else {}
						watch.paint(thing)
						clear = clear and (not careful or watch.fine())
					end
					if clear then
						table.insert(mine, thing)
					else
						for i, watch in guards do
							watch.back(before[i])
						end
					end
				end
			end
			local fine = true
			for i, watch in guards do
				fine = fine and (careful or watch.fine())
			end
			if fine or role.fixed then -- a tall hall keeps its plan as drawn, the suite "halls" walks it
				table.move(mine, 1, #mine, #things + 1, things)
				break
			end
			for i, watch in guards do
				watch.back(empty[i])
			end
		end
	end
	return things
end
Maze.dress = dress

local function point(x: number, z: number): number
	return z / STEP * SIDE + (x + HALF) / STEP + 1
end

local function distance(a: Spot, b: Spot): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- A standing view lasts 60 studs if 30 grid steps in a row are clear. Count both ends of each such run.
-- Count good viewpoints on the closed floor against ALL possible viewpoints on the open one.
local function sheltered(plan: Plan, closed: { [number]: number }): boolean
	local eye, blocked = Maze.blocked(plan, 0, 6), Maze.blocked(plan, Maze.Body.Player)
	local views = table.create(SIDE * SIDE, 0) :: { number }
	local span = 60 / STEP
	for _, stride in { 1, SIDE } do
		for line = 0, SIDE - 1 do
			local start = if stride == 1 then line * SIDE + 1 else line + 1
			local run = 0
			for id = start, start + (SIDE - 1) * stride, stride do
				run = if eye[id] then 0 else run + 1
				if run > span then
					views[id] += 1
					views[id - span * stride] += 1
				end
			end
		end
	end
	local here, short = 0, 0
	for id, solid in blocked do
		if id > SIDE * SIDE then -- only the ground, the other storeys are small
			break
		elseif not solid then
			here += 1
			if closed[id] and views[id] < 2 then
				short += 1
			end
		end
	end
	return short * 2 > here
end
Maze.sheltered = sheltered

-- Choose on the closed floor. Opening a wall can only shorten these walks.
local function populate(plan: Plan, random: Random, foot: { [number]: number }, firm: Plan?): string?
	local hunter = Maze.walk(firm or plan, 7) -- allow a stud each side of the hunter. firm: with the belts in the way
	for i = 1, #plan.links - #plan.shifts do
		local link = plan.links[i]
		if link.kind == "Wide" and not hunter[point(link.x, link.z)] then
			return "an opening is too tight"
		elseif firm and not foot[point(link.x, link.z)] then
			return "a door is behind a belt"
		end
	end
	local anywhere = if firm then Maze.walk(plan, Maze.Body.Player) else foot
	for id, blocked in Maze.blocked(plan, Maze.Body.Player) do
		if not blocked and not anywhere[id] then
			return "a pocket has no way out"
		end
	end
	local zoo = (plan :: any).zoo :: Zoo.Park?
	local fun = (plan :: any).rides :: Rides.Plan?
	local spots: { Spot } = {}
	local farthest = 0
	for _, room in plan.rooms do
		local entered = false
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local left, top = (c - 1) * CELL - HALF, (r - 1) * CELL
				for x = left + 6, left + 34, STEP do
					for z = top + 6, top + 34, STEP do
						if hunter[point(x, z)] then
							entered = true
							break
						end
					end
					if entered then
						break
					end
				end
				local here: { Spot } = {}
				for _ = 1, if firm then 120 else 24 do -- belts leave less free floor
					local x, z = left + random:NextInteger(2, 18) * STEP, top + random:NextInteger(2, 18) * STEP
					local walk = foot[point(x, z)]
					if not walk or (plan.corn and plan.corn.at(x, z)) or ((plan :: any).pool and Pool.near((plan :: any).pool, x, z, 2)) or (zoo and Zoo.off(zoo, x, z, 1)) or (fun and Rides.off(fun, x, z, 1)) then -- nobody would find it in there, or a train would
						continue
					end
					local spot = { x = x, z = z, room = room.id, walk = walk }
					local clear = true
					for _, other in here do
						clear = clear and distance(spot, other) >= 13
					end
					if clear then
						table.insert(here, spot)
						table.insert(spots, spot)
						farthest = math.max(farthest, walk)
						if #here == 3 then
							break
						end
					end
				end
				if #here == 0 and not room.full then
					return `nothing to find in {room.kind}`
				end
			end
		end
		if entered ~= room.wide and not room.full and not (plan :: any).volcano then -- its terraces cut corners off, Field checks the share
			return `wrong hunter access to {room.kind}`
		end
	end

	local dens: { Spot }, homes: { Spot } = {}, {}
	for _, spot in shuffle(random, spots) do
		local away = math.sqrt(spot.x ^ 2 + spot.z ^ 2)
		if plan.rooms[spot.room].wide and away >= 160 then
			table.insert(homes, spot)
		end
		if hunter[point(spot.x, spot.z)] and away >= Maze.Safe and not (zoo and Zoo.pen(zoo, spot.x, spot.z)) and not (fun and Rides.off(fun, spot.x, spot.z, 4)) then
			table.insert(dens, spot)
		end
	end
	for _, home in homes do
		for _, den in dens do
			if distance(home, den) >= Maze.Safe then
				plan.chicken, plan.hunter = home, den
				break
			end
		end
		if plan.chicken then
			break
		end
	end
	if not plan.chicken then
		return "no safe start"
	end

	-- Lunch gets left all over the office. Keep something to find in every cul-de-sac.
	local fed: { [number]: boolean }, hidden: { [number]: boolean } = {}, {}
	local want = random:NextInteger(6, 10)
	for _, spot in shuffle(random, spots) do
		local room = plan.rooms[spot.room]
		if spot == plan.chicken or spot == plan.hunter then
			continue
		elseif room.wide and not fed[room.id] and (room.kind == "Kitchen" or room.kind == "Meeting" or (room.r > 2 and #plan.food < 7)) then
			fed[room.id] = true
			table.insert(plan.food, spot)
		elseif room.id > 1 and not hidden[room.id] and #plan.hides < want then
			hidden[room.id] = true
			table.insert(plan.hides, spot)
		else
			table.insert(plan.loot, spot)
		end
	end
	if #plan.hides < 6 or #plan.food < 4 then
		return "too few hiding places or meals"
	end
	plan.farthest = farthest
	local need = Maze.Slack * 2 * farthest / Maze.Speed
	plan.seconds = math.ceil(math.max(need, Maze.Seconds[1]) / 10) * 10
	return if plan.seconds > Maze.Seconds[2] then "too far for the clock" else nil
end
Maze.populate = populate

function Maze.attempt(seed: number, try: number, theme: Themes.Theme?): (Plan?, string?)
	local random = Random.new(seed * 64 + try)
	local board = placeRooms(random, if theme then theme.extra else nil, theme ~= nil and theme.basin)
	if not board then
		return nil, "the wings did not fit"
	end
	for _, room in if theme and theme.upstairs then board.rooms else {} do -- the real ones are upstairs
		if room.kind == "Payroll" then
			room.kind = "Annex"
		elseif room.kind == "Kitchen" then
			(room :: any).name = "SNACK BAR"
		end
	end
	local net, taken = nil :: any, nil :: { [number]: number }?
	local links: { Link }?, shifts: { Shift }?
	if theme and theme.belts then
		if not connect(board, random, theme, nil, true) then -- no use without belts either
			return nil, "too few ways through"
		end
		for _ = 1, Conveyors.Tries do -- the rooms are good, so look for other ways between them
			net, taken = Conveyors.lay(random, board.rooms)
			if net then
				links, shifts = connect(board, random, theme, taken)
				if links and shifts and #shifts >= 4 then
					break
				end
			end
		end
		if not net then
			return nil, "no way for the belts"
		end
	else
		links, shifts = connect(board, random, theme)
	end
	if not links or not shifts or #shifts < 4 then
		return nil, "too few ways through"
	end
	local pool = nil :: Pool.Net?
	if theme and theme.basin then
		for _, room in board.rooms do -- the sauna needs a wall at its back. Asked here, because the furniture takes the time
			local open = 0
			for _, link in links do
				open += if room.kind == "Copy" and (link.a == room.id or link.b == room.id) then 1 else 0
			end
			if open > 3 then
				return nil, "no wall for the sauna"
			end
		end
		local why: string?
		pool, why = Canals.lay(random, board.rooms, links, #links - #shifts)
		if not pool then
			return nil, why
		end
	end
	local walls = shell(board, links)
	if net then
		Conveyors.cut(walls, net.holes)
		-- The belts alone may not cut anybody off. Asked before the furniture, because that takes the time.
		local bare = { rooms = board.rooms, walls = walls, things = Conveyors.solid(net) } :: any
		local big = Maze.walk(bare, Maze.Body.Hunter + 1)
		for i, link in links do
			if link.kind == "Wide" and i <= #links - #shifts and not big[(link.z / STEP) * SIDE + (link.x + HALF) / STEP + 1] then
				return nil, "the belts cut a room off"
			end
		end
		local small = Maze.walk(bare, Maze.Body.Player)
		for _, off in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do -- and there is floor on all sides of the carousel
			local found = 0
			for u = 4, 36, 4 do
				for v = 4, 36, 4 do
					found += if small[(net.z + off[2] * v) / STEP * SIDE + (net.x + off[1] * u + HALF) / STEP + 1] then 1 else 0
				end
			end
			if found < 6 then
				return nil, "the belts cut the hall in pieces"
			end
		end
	end
	local things = if theme then dress(random, board.rooms, links, walls, #shifts, theme, net, pool) else furnish(random, board.rooms, links, walls)
	if not things then
		return nil, "no wall for the great hall"
	end
	local plan: Plan = {
		seed = seed, tries = try, rooms = board.rooms, links = links, walls = walls, things = things,
		shifts = shifts, loot = {}, food = {}, hides = {},
	} :: any
	for _, shift in shifts do
		table.insert(walls, shift.wall)
	end
	local firm: Plan? = nil
	if pool then
		for _, kind in { "PoolBasin", "DivingTower", "LifeguardChair", "WaveMachine", "SaunaHut", "TowelRail", "TiledColumn" } do -- without these it is no pool
			local found = false
			for _, thing in things do
				found = found or thing.kind == kind
			end
			if not found then
				return nil, `no {kind}`
			end
		end
		local net: Pool.Net = pool
		;(plan :: any).pool = net
		;(plan :: any).wading = function(x: number, z: number): boolean
			return Pool.depth(net, x, z) > 0
		end
	end
	if net then
		(plan :: any).belts, (plan :: any).curtains = net, net.holes
		local solid = table.clone(plan)
		solid.things = table.move(Conveyors.solid(net) :: any, 1, #net.pieces + 1, #things + 1, table.clone(things))
		firm = solid
	end
	local foot = Maze.walk(firm or plan, Maze.Body.Player)
	local why = populate(plan, random, foot, firm)
	if why then
		return nil, why
	end
	for _ = 1, #shifts do
		table.remove(walls)
	end
	if not sheltered(plan, if net then Maze.walk(plan, Maze.Body.Player) else foot) then
		return nil, "too many long views"
	end
	-- Which openings are locked doors. Added at the end, so the walks above count the rooms behind them.
	if theme and theme.locked then
		local locks = {}
		for _, link in links do
			for _, id in { link.a, link.b } do
				if plan.rooms[id].kind == theme.locked then
					local alongX = link.along == "X"
					;(plan.rooms[id] :: any).locked = true
					table.insert(locks, { room = id, x = link.x, z = link.z, along = link.along, w = if alongX then link.width else 1, d = if alongX then 1 else link.width })
				end
			end
		end
		;(plan :: any).locks = locks
	end
	return plan, nil
end

function Maze.plan(seed: number, theme: Themes.Theme?): Plan
	for _, start in { seed, Maze.SpareSeed } do
		for try = 1, theme and theme.tries or Maze.MaxTries do
			local plan = Maze.attempt(start, try, theme)
			if plan then
				return plan
			end
		end
	end
	error("the spare offices are broken")
end

-- What the belts of a plan cover, as if nobody could step onto them.
function Maze.solid(plan: any): { any }
	return if plan.belts then Conveyors.solid(plan.belts) else {}
end

-- The same generator for one place, wherever only a seed is passed on.
-- plain: with the old room where the place has a tall hall, see Themes.plain.
function Maze.of(id: string, plain: boolean?): any
	local theme = if plain then Themes.plain(id) else Themes.List[id]
	return setmetatable({ Theme = theme, plan = function(seed: number): Plan
		return Maze.plan(seed, theme)
	end }, { __index = Maze })
end

return Maze
