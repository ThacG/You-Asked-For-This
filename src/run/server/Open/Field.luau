--!strict
-- Places without walls, in map space: open ground on the same board of 40 stud squares as the buildings, so whatever hunts, hides and
-- counts there needs nothing new. The seed decides the outline, where everything is and which way it lies. See Lands for what is in it.
--   things   what blocks the way, as boxes along the axes. One model can be several of them, piece says which
--   pieces   the models, each with the numbers of its things
--   litter   only looks. border: what stands around the land. homes: the safe buildings
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Cold = require(game:GetService("ReplicatedStorage").Run.Cold)
local Volcano = require(game:GetService("ReplicatedStorage").Run.Volcano)
local Deep = require(game:GetService("ReplicatedStorage").Run.Deep)
local Crater = require(script.Parent.Crater)
local Lunar = require(script.Parent.Lunar)
local Places = require(game:GetService("ReplicatedStorage").Run.Places)
local Corn = require(script.Parent.Corn)
local Ground = require(script.Parent.Ground)
local Lands = require(script.Parent.Lands)
local Maze = require(script.Parent.Parent.Backrooms.Maze)
local Fair = require(script.Parent.Fair)
local Frozen = require(script.Parent.Frozen)
local Sweets = require(script.Parent.Sweets)
local Candy = require(game:GetService("ReplicatedStorage").Run.Candy)
local River = require(game:GetService("ReplicatedStorage").Run.River)
local Town = require(script.Parent.Town)
local Vale = require(script.Parent.Vale)
local Jungle = require(game:GetService("ReplicatedStorage").Run.Jungle)
local Funland = require(script.Parent.Funland)
local Park = require(script.Parent.Park)
local Zoo = require(game:GetService("ReplicatedStorage").Run.Zoo)

export type Rect = Maze.Rect
export type Piece = { kind: string, room: number, x: number, z: number, turn: number, things: { number }, scale: number? }
export type Tractor = { x: number, z: number, turn: number, cans: { any } } -- where it is parked, and where its fuel lies
export type Plan = Maze.Plan & { current: River.Bed?, river: Candy.Line?, bridges: { Rect }?, jellies: { any }?, caramel: { any }?, corn: Corn.Corn?, tractor: Tractor?, wading: ((number, number) -> boolean)?, shore: Ground.Shore?, stream: { Ground.Point }?, crossings: { any }?, town: Town.Town?, breach: { x: number, z: number }?, scenery: { any }?, volcano: any?, vale: Jungle.Vale?, zoo: Zoo.Park?, moon: Lunar.Ground?, pieces: { Piece }, litter: { any }, border: { any }, homes: { any }, height: (number, number) -> number, land: Lands.Land }

local Field = { distance = Ground.distance, Bank = Ground.Bank } :: any
local CELL, GRID, HALF, STEP, SIDE = Maze.Cell, Maze.Grid, Maze.Half, Maze.Step, Maze.Side
Field.Gap = 15.4 -- between big things, so that the biggest hunter fits
Field.Pass = 4.6 -- and a person along the border and past buildings
Field.Hug = 1.8 -- small things lean against big ones, so that they never close a way
Field.Overhead = 8 -- whatever hangs this high is in nobody's way
Field.Clear = { w = 34, d = 32 } -- nothing stands right in front of the doors
Field.Lane = { w = 20, d = 60 } -- nor in the way that leads up to them, so they are seen from afar
Field.Cover = 26 -- from nearly everywhere there is something to hide behind within this many studs
Field.MaxTries = 48
Field.SpareSeed = 7
Field.Moat, Field.Ring, Field.GateWide = 60, 80, 16 -- where the water of a castle runs, where its front wall stands, and how wide the gate in it is

type Random = any
type Zone = Lands.Zone
type Box = { x: number, z: number, w: number, d: number, h: number }

local function key(c: number, r: number): number
	return r * (GRID + 2) + c
end

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

local rolls: { [Lands.Odds]: { names: { string }, total: number } } = {}
local function pick(random: Random, odds: Lands.Odds): string
	local cached = rolls[odds]
	if not cached then
		local names, total = {}, 0
		for name, share in odds do
			table.insert(names, name)
			total += share
		end
		table.sort(names)
		cached = { names = names, total = total }
		rolls[odds] = cached
	end
	local names, total = cached.names, cached.total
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
	local overhead = Field.Overhead + (if row.floor then 5 else 0) -- whoever stands on a raised floor is higher up
	for i, solid in if row.block then { row.block } else row.solids or { { 0, row.h / 2, 0, row.w, row.h, row.d } } do
		local sx, sy, sz, w, h, d = solid[1], solid[2], solid[3], solid[4], solid[5], solid[6]
		if sy - h / 2 >= overhead or sy + h / 2 < 0.3 or (row.floor and table.find(row.floor, i)) then -- and a floor is there to be walked on
			continue
		end
		w, d = w * math.cos(math.rad(solid[8] or 0)) + h * math.abs(math.sin(math.rad(solid[8] or 0))), d * math.cos(math.rad(solid[7] or 0)) + h * math.abs(math.sin(math.rad(solid[7] or 0))) -- what leans covers less ground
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

type Board = { river: Candy.Line?, volcano: any?, vale: any?, zoo: any?, rides: any?, zooShifts: { any }?, face: { [number]: number }?, shore: Ground.Shore?, stream: { Ground.Point }?, town: Town.Town?, crossings: { any }, breach: any?, rooms: { Maze.Room }, at: { [number]: Maze.Room | false }, turned: { [number]: boolean } } -- at: false for land nobody uses yet

local function outline(random: Random, land: Lands.Land): Board
	local board: Board = { rooms = {}, at = {}, turned = {}, crossings = {} }
	local first = if land.wide >= GRID then 1 else random:NextInteger(math.max(1, 6 - land.wide + 1), math.min(4, GRID - land.wide + 1))
	if land.town then
		board.town = Town.new(random, first, land.wide, land.deep)
	end
	if land.shore then
		local side = random:NextInteger(0, 1) * 2 - 1
		board.shore = { side = side, line = if side == 1 then (first + land.wide - 1) * CELL - HALF else HALF - (first - 1) * CELL, sand = land.shore.sand, fall = land.shore.fall }
	elseif land.walled then -- a moat along the front of the ring wall, and one bridge
		local line, phase = {}, random:NextNumber(0, 6.28)
		for i = 0, 18 do
			local x = i * 20 - HALF
			table.insert(line, { x = x, z = Field.Moat + 1.4 * math.sin(x / 47 + phase) * math.min(1, math.abs(x) / 40) })
		end
		local deck = assert(Furniture.List.DrawBridge.solids)[1]
		board.stream = line
		board.crossings = { { kind = "DrawBridge", x = 0, z = Field.Moat, turn = math.pi, w = deck[4], d = deck[6] } }
	elseif land.stream then
		local line, phase = {}, random:NextNumber(0, 6.28)
		for i = 0, land.wide * 2 do
			local x = (first - 1 + i / 2) * CELL - HALF
			local z = 4 * CELL + 8 * math.sin(x / 39 + phase)
			table.insert(line, { x = x, z = z })
			if i == 8 or i == 3 then
				local kind = if i == 8 then "FootBridge" else "FallenTrunk"
				local deck = assert(Furniture.List[kind].solids)[1] -- what somebody walks on, without rails and branches
				table.insert(board.crossings, { kind = kind, x = x, z = z, turn = if i == 8 then 0 else math.pi / 2,
					w = if i == 8 then deck[4] else deck[6], d = if i == 8 then deck[6] else deck[4] })
			end
		end
		board.stream = line
	end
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
					if board.shore and (c == (if board.shore.side == 1 then first + land.wide - 1 else first)) then
						continue
					end
					if board.stream and (r == 4 or r == 5) then
						continue
					end
					if land.lake and (c >= 3 and c <= 7 or r <= 5 and c >= 2 and c <= 8) then -- the lake, its shore and the way behind it
						continue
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

local function coastal(board: Board, c: number, w: number): boolean
	local s = board.shore
	return s ~= nil and ((c - 1 + w / 2) * CELL - HALF) * s.side + w * CELL / 2 == s.line
end

local function zones(random: Random, land: Lands.Land, board: Board): { any }?
	local function full(kind: string): boolean -- one building takes all of it
		local sets = land.zones[kind].sets
		return sets ~= nil and Furniture.List[sets[1][1][1]].square == true
	end
	put(board, "Entrance", 4, 1, 3, 1, true)
	local brook = if land.walled then nil else board.stream
	if land.walled then -- the keep looks at the gate, from the middle of the far side. The bank of the moat is outside the wall
		put(board, land.landmark, 4, random:NextInteger(6, 7), 3, 2, true)
		board.rooms[2].full = true
		for c = 1, GRID do
			for r = 1, 2 do
				if board.at[key(c, r)] == false then
					put(board, "Bank", c, r, 1, 1, true)
				end
			end
		end
	end
	local function find(kind: string, from: number): boolean
		local spec, spots = land.zones[kind], {}
		for _, turned in if spec.w == spec.h then { false } else { false, true } do
			local w, h = if turned then spec.h else spec.w, if turned then spec.w else spec.h
			for c = 1, GRID - w + 1 do
				for r = if spec.shore and kind ~= land.landmark then 1 else from, GRID - h + 1 do
					if board.shore and (coastal(board, c, w) ~= (spec.shore == true) or (spec.shore and w > h) or (kind == land.landmark and r + h - 1 ~= land.deep)) then
						continue
					end
					if brook and ((r <= 4 and r + h > 5) or (kind == "Tower" and (r == 4 or r == 5)) or (kind == "Stones" and (r == 5 or r + h == 5))) then
						continue
					end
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
	if not land.walled and not find(land.landmark, if brook then 5 else 4) then
		return nil
	end
	local names, extra = {}, {}
	for kind, spec in land.zones do
		if kind ~= "Entrance" and kind ~= "Bank" and kind ~= land.landmark and kind ~= land.rest then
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
		if board.at[key(c, r)] ~= false or coastal(board, c, 1) or (brook and (r == 4 or r == 5)) or (land.walled and (r == 3 or c == 5)) then -- there is always a way along the inside of the ring wall, and the keep is seen from the gate
			continue
		end
		local apart = true
		for _, home in homes do
			apart = apart and math.max(math.abs(home.c - c), math.abs(home.r - r)) >= 3
		end
		local barn = board.rooms[2]
		if (land.corn or land.walled) and c >= barn.c - 1 and c <= barn.c + barn.w and r >= barn.r - 1 and r <= barn.r + barn.h then
			continue -- its hill comes down there
		end
		local ways = {}
		for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
			if board.at[key(c + way[1], r + way[2])] ~= nil and not (land.walled and r + way[2] < 3) then -- no door looks at the ring wall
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
local function borders(board: Board, homes: { any }, land: Lands.Land): ({ Maze.Link }, { Rect }, { any })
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
				elseif land.walled and way[2] == 1 and r == 2 then -- the ring wall, and the gate in it
					if c == 5 then
						table.insert(links, { a = math.min(here.id, there.id), b = math.max(here.id, there.id), kind = "Open", x = ex, z = ez, along = axis, width = Field.GateWide })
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

type Yard = { doors: { Rect }, nearby: { [number]: { number } }, things: { Maze.Thing }, pieces: { Piece }, host: { [number]: number } } -- host: the thing it leans against, or itself

-- Index the clearance around each solid once. A proposed box only visits the cells it touches.
local function span(x: number, w: number): (number, number)
	return math.floor((x - w / 2) / CELL), math.floor((x + w / 2) / CELL)
end

local function furnish(random: Random, land: Lands.Land, board: Board, homes: { any }, walls: { Rect }): Yard?
	local doors: { Rect } = {}
	local yard: Yard = { doors = doors, nearby = {}, things = {}, pieces = {}, host = {} }
	local start: Rect = { x = 0, z = Field.Clear.d / 2, w = Field.Clear.w, d = Field.Clear.d }
	for _, home in homes do
		table.insert(doors, { x = home.x + home.outX * 28, z = home.z + home.outZ * 28, w = if home.outX ~= 0 then 20 else 9, d = if home.outZ ~= 0 then 20 else 9 })
	end
	if board.town then -- a wider square, because not every door is in the middle
		for i, home in homes do
			doors[i] = { x = home.x + home.outX * 21, z = home.z + home.outZ * 21, w = 26, d = 26 }
		end
	end
	if not board.town then -- its streets have a plan of their own
		table.insert(doors, { x = 0, z = Field.Lane.d / 2, w = Field.Lane.w, d = Field.Lane.d })
	end
	if board.river then -- what the river carries home lands here, so nothing stands there
		local x, z = Candy.landing(board.river, 1)
		table.insert(doors, { x = x, z = z, w = 10, d = 12 })
	end
	local function inside(box: Rect): boolean -- on open land, a step away from its border and from buildings
		for sx = -1, 1 do
			for sz = -1, 1 do
				local x, z = box.x + sx * (box.w / 2 + Field.Pass), box.z + sz * (box.d / 2 + Field.Pass)
				local room = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
				if not room or (not room.wide and math.abs(x - room.box.x) < 19 and math.abs(z - room.box.z) < 19) then
					return false
				end
			end
		end
		return true
	end
	local function add(kind: string, x: number, z: number, angle: number, room: number, host: number?, known: { Box }?)
		local boxes = known or Field.boxes(kind, x, z, angle)
		local piece: Piece = { kind = kind, room = room, x = x, z = z, turn = -angle, things = {} }
		for _, box in boxes do
			table.insert(yard.things, { kind = kind, room = room, x = box.x, z = box.z, w = box.w, d = box.d, h = box.h, turn = -angle, piece = #yard.pieces + 1 } :: any)
			table.insert(piece.things, #yard.things)
			yard.host[#yard.things] = host or piece.things[1]
			local x1, x2 = span(box.x, box.w + Field.Gap * 2)
			local z1, z2 = span(box.z, box.d + Field.Gap * 2)
			for c = x1, x2 do
				for r = z1, z2 do
					local id = key(c, r)
					yard.nearby[id] = yard.nearby[id] or {}
					table.insert(yard.nearby[id], #yard.things)
				end
			end
		end
		table.insert(yard.pieces, piece)
	end
	-- first: the number of the first thing that belongs together with this one, those may stand closer. host: what it leans against.
	-- gap: to everything else, if it may be narrower.
	local function try(kind: string, x: number, z: number, angle: number, room: number, first: number?, host: number?, gap: number?): boolean
		local boxes = Field.boxes(kind, x, z, angle)
		for _, box in boxes do
			if board.town and not Town.clear(board.town, box) then
				return false
			end
			if board.volcano and not Crater.clear(board.volcano, box) then
				return false
			end
			if board.vale and kind ~= "SlothTemple" and not Vale.clear(board.vale, box) then
				return false
			end
			if land.lake and not Frozen.Stands[kind] and Frozen.wet(box.x, box.z, box.w, box.d) then
				return false
			end
			if board.river and kind ~= "SweetFactory" then
				if Candy.touches(board.river, box, if kind == "GumballMachine" then 9 else 2.5) then
					return false
				end
				for _, crossing in board.crossings do
					if not apart(box, crossing, 4) then
						return false
					end
				end
			end
			if board.stream then
				if math.abs(box.z - (if land.walled then Field.Moat else 160)) < 25 + box.d / 2 and Ground.distance(board.stream, box.x, box.z) < Ground.Bank + 3 + math.sqrt(box.w ^ 2 + box.d ^ 2) / 2 then
					return false
				end
				for _, crossing in board.crossings do
					if not apart(box, crossing, 4) then
						return false
					end
				end
			end
			if not inside(box) or not apart(box, start, 0) then
				return false
			end
			for _, door in doors do
				if not apart(box, door, 0) then
					return false
				end
			end
			local x1, x2 = span(box.x, box.w)
			local z1, z2 = span(box.z, box.d)
			for c = x1, x2 do
				for r = z1, z2 do
					local near = yard.nearby[key(c, r)]
					if near then
						for _, i in near do
							local mate = (first ~= nil and i >= first) or (host ~= nil and yard.host[i] == host)
							if not apart(box, yard.things[i] :: any, if mate then 0.2 else gap or Field.Gap) then
								return false
							end
						end
					end
				end
			end
		end
		add(kind, x, z, angle, room, host, boxes)
		return true
	end
	if land.walled then -- the front of the ring wall, with the gate in the middle and a hole somewhere else
		local gap, side = random:NextInteger(2, 3), random:NextInteger(0, 1) * 2 - 1
		board.breach = { x = side * gap * CELL, z = Field.Ring }
		for c = 1, GRID do
			local x = middle(c, 2)
			if c ~= 5 then
				add(if x == board.breach.x then "RingWallBroken" else "RingWall", x, Field.Ring, 0, (board.at[key(c, 2)] :: Maze.Room).id)
			end
		end
		add("GateHouse", 0, Field.Ring, math.pi, (board.at[key(5, 2)] :: Maze.Room).id)
		for _, way in { -1, 1 } do
			add("CornerTower", way * (HALF - 6), Field.Ring, 0, (board.at[key(if way == 1 then GRID else 1, 2)] :: Maze.Room).id)
		end
		table.insert(doors, { x = 0, z = Field.Ring + 6, w = 36, d = 66 })
		table.insert(doors, { x = board.breach.x, z = Field.Ring, w = 18, d = 58 })
	end
	if board.zoo then
		Park.fixed(random, board, add, doors, key)
	end
	if board.rides then
		Funland.fixed(random, board, add, doors, key)
	end
	if land.fair then -- the gate, and the fence on both sides of it
		local room = (board.at[key(5, 2)] :: Maze.Room).id
		add("CircusGate", 0, Fair.Gate, math.pi, room)
		for _, x in Fair.Fence do
			add("StripedFence", x, Fair.Gate, 0, room)
		end
		for _, lamp in Fair.Lamps do
			add("LightPost", lamp[1], lamp[2], 0, room)
		end
		for _, way in Fair.Ways do
			table.insert(doors, way)
		end
	end
	local function angleOf(kind: string): number
		local row = Furniture.List[kind]
		if board.town then
			return random:NextInteger(0, 3) * math.pi / 2
		end
		if row.class == "Fixed" or math.abs(row.w - row.d) < 0.6 then
			return random:NextNumber(0, math.pi * 2)
		end
		return random:NextInteger(0, 3) * math.pi / 2 + random:NextNumber(-0.12, 0.12)
	end

	-- First what makes a zone what it is.
	local order = if board.town then {} else table.clone(board.rooms)
	if board.town and not Town.furnish(random, board, homes, key, try, function(things: { any }): { [number]: number }
		return (Field.walk(Maze.blocked({ rooms = board.rooms, walls = walls, things = things } :: any, 7)))
	end) then
		return nil
	end
	table.sort(order, function(a, b)
		return if (a.full == true) ~= (b.full == true) then a.full == true else a.id < b.id
	end)
	for _, room in order do
		local spec = if room.wide then land.zones[room.kind] else nil
		if room.kind == "Stones" then
			local n, startAngle, mark = random:NextInteger(5, 7), random:NextNumber(0, 6.28), #yard.things + 1
			for i = 1, n do
				local a = startAngle + i * math.pi * 2 / n
				if not try("SmileStone", room.box.x - 23 * math.sin(a), room.box.z - 23 * math.cos(a), a, room.id, mark) then
					return nil
				end
			end
			continue
		end
		if not spec or not spec.sets then
			continue
		end
		local done, entry = false, Furniture.List[spec.sets[1][1][1]]
		if entry.square then -- a building with a door: in the middle, and the door looks at open land
			local set = board.face and board.face[room.id] or (if land.walled then 2 else nil) -- a keep looks at its gate
			local first = set or random:NextInteger(0, 3)
			for turn = first, first + (if set then 0 else 3) do
				local outX, outZ = math.round(math.sin(turn * math.pi / 2)), math.round(math.cos(turn * math.pi / 2))
				local free = true
				for _, side in { -20, 20 } do
					local x, z = room.box.x + outX * (room.box.w / 2 + 12) + outZ * side, room.box.z + outZ * (room.box.d / 2 + 12) + outX * side
					local there = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
					free = free and there ~= nil and there ~= false and there.wide
				end
				local mark, fits = #yard.things + 1, free
				for _, one in spec.sets[1] do -- what belongs to it turns with it. u: along its front, v: out of its door
					fits = fits and try(one[1], room.box.x + one[2] * outZ + one[3] * outX, room.box.z - one[2] * outX + one[3] * outZ, turn * math.pi / 2 + math.rad(one[4]), room.id, mark)
				end
				if fits then
					table.insert(doors, { x = room.box.x + outX * 50, z = room.box.z + outZ * 50, w = if outX ~= 0 then 24 else 12, d = if outZ ~= 0 then 24 else 12 })
					done = true
					break
				elseif #yard.things >= mark then
					return nil -- half of it stands already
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
				if land.stream or land.shore then
					if board.stream and (room.r == 4 or room.r == 5) and room.h == 1 then
						v += if room.r == 4 then -8 else 8
					end
					angle = math.round(angle / (math.pi / 2)) * math.pi / 2
				end
				local fine = try(one[1], room.box.x + u + random:NextNumber(-1.5, 1.5), room.box.z + v + random:NextNumber(-1.5, 1.5), angle, room.id, mark)
				if not fine and i > 1 and (land.shore or land.stream or land.tide or land.moon) then -- the wreck has two halves and the lander its flag, always
					-- Move a companion within its own zone before giving up the arrangement.
					for _, offset in { { 0, 0 }, { 4, 0 }, { -4, 0 }, { 0, 4 }, { 0, -4 }, { 6, 6 }, { -6, -6 }, { 6, -6 }, { -6, 6 }, { 0, 10 }, { 0, -10 } } do
						local dx, dz = u + offset[1], v + offset[2]
						if math.abs(dx) < room.box.w / 2 and math.abs(dz) < room.box.d / 2 and try(one[1], room.box.x + dx, room.box.z + dz, angle, room.id, mark) then
							fine = true
							break
						end
					end
					if not fine then
						return nil
					end
				end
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

	if land.fair then -- nothing stands on the floor that turns
		for _, piece in yard.pieces do
			if piece.kind == "Carousel" then
				table.insert(doors, { x = piece.x, z = piece.z, w = Fair.Deck, d = Fair.Deck })
			end
		end
	end
	if land.lake and not Frozen.fires(random, board, try, key) then
		return nil
	end
	if board.volcano and not Crater.fixed(random, board, yard.things, try, key) then
		return nil
	end

	if board.vale and not Vale.fixed(random, board, yard.pieces, yard.things, try, key) then
		return nil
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
			local off = if land.walled then 11 else 15 -- a catapult is long, and stays in its square
			x, z = x + random:NextNumber(-off, off), z + random:NextNumber(-off, off)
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
						for _ = 1, if land.shore or land.stream then 4 else 10 do
							local kind = pick(random, odds)
							local angle = angleOf(kind)
							local px, pz, host = x + random:NextNumber(-18, 18), z + random:NextNumber(-18, 18), nil :: number?
							if not big and random:NextNumber() < 0.75 then
								local near = {}
								for i, thing in yard.things do
									if yard.host[i] == i and thing.kind ~= "SnowBrazier" and math.abs(thing.x - x) < 22 and math.abs(thing.z - z) < 22 then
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

-- Under the capsule, a few steps around it and before its doors. Nothing grows here, or grass would come up through its floor.
function Field.bare(x: number, z: number): boolean
	return (z < 8 and math.abs(x) < 28) or (z < 36 and math.abs(x) < 11)
end

-- roofs: what stands hollow on the ground, where nothing grows.
local function litter(random: Random, land: Lands.Land, board: Board, yard: Yard, homes: { any }): { any }
	local list, roofs = {}, {}
	for _, home in homes do
		table.insert(roofs, { x = home.x, z = home.z, w = 40, d = 40 })
	end
	for _, piece in yard.pieces do
		if piece.kind == "Chapel" or piece.kind == "Keep" or piece.kind == "CircusTent" or piece.kind == "SlothTemple" then
			local row = Furniture.List[piece.kind]
			local turned = math.abs(math.sin(piece.turn)) > 0.5
			table.insert(roofs, { x = piece.x, z = piece.z, w = if turned then row.d else row.w, d = if turned then row.w else row.d })
		end
	end
	for _, room in board.rooms do
		for c = room.c, if room.wide then room.c + room.w - 1 else 0 do
			for r = room.r, room.r + room.h - 1 do
				local x, z = middle(c, r)
				for _ = 1, land.thick do
					local px, pz = x + random:NextNumber(-20, 20), z + random:NextNumber(-20, 20)
					local kind, turn, scale = pick(random, land.litter), random:NextNumber(0, math.pi * 2), random:NextNumber(0.7, 1.3)
					if board.shore then
						kind = if random:NextNumber() < math.clamp(1 - (board.shore.line - px * board.shore.side) / 170, 0.12, 0.92) then "ShellHeap" else "DuneGrass"
					end
					if board.stream and Ground.distance(board.stream, px, pz) < Ground.Bank + 3 + scale * math.max(Furniture.List[kind].w, Furniture.List[kind].d) / 2 then
						continue
					end
					if board.volcano and not Crater.clear(board.volcano, { x = px, z = pz, w = 2, d = 2 }, true) then
						continue
					end
					if board.vale and not Vale.clear(board.vale, { x = px, z = pz, w = 2, d = 2 }, true) then
						continue
					end
					if board.zoo and not Park.clear(board.zoo, { x = px, z = pz, w = 2, d = 2 }) then
						continue
					end
					if board.rides and not Funland.clear(board.rides, { x = px, z = pz, w = 2, d = 2 }) then
						continue
					end
					local clear = not Field.bare(px, pz)
					for _, i in yard.nearby[key(math.floor(px / CELL), math.floor(pz / CELL))] or {} do
						local thing = yard.things[i]
						clear = clear and not (math.abs(thing.x - px) < thing.w / 2 + 0.6 and math.abs(thing.z - pz) < thing.d / 2 + 0.6)
					end
					for _, roof in roofs do
						clear = clear and not (math.abs(roof.x - px) < roof.w / 2 + 1 and math.abs(roof.z - pz) < roof.d / 2 + 1)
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
	for i, block in if plan.corn then plan.corn.blocks else {} do
		if not plan.corn.down[i] then
			local reach = Field.Cover + Corn.Size / 2
			for row = math.max(0, math.ceil((block.z - reach) / STEP)), math.min(SIDE - 1, math.floor((block.z + reach) / STEP)) do
				for column = math.max(0, math.ceil((block.x - reach + HALF) / STEP)), math.min(SIDE - 1, math.floor((block.x + reach + HALF) / STEP)) do
					near[row * SIDE + column + 1] = true
				end
			end
		end
	end
	local all, good = 0, 0
	for id, solid in walk do
		if not solid and not (plan.lake and Cold.cell(plan.lake, (id - 1) % SIDE * STEP - HALF, (id - 1) // SIDE * STEP)) and not (plan.river and Candy.wet(plan.river, (id - 1) % SIDE * STEP - HALF, (id - 1) // SIDE * STEP)) then -- the lake is meant to be open
			all += 1
			good += if near[id] then 1 else 0
		end
	end
	return good / math.max(1, all)
end

-- Same four neighbours as Layout.walk. The solid rim lets the flood run without bounds checks.
local function walk(blocked: { boolean }): ({ [number]: number }, number)
	local steps = table.create(SIDE * SIDE) :: { [number]: number }
	local first = 8 / STEP * SIDE + HALF / STEP + 1
	local queue = table.create(SIDE * SIDE)
	queue[1], steps[first] = first, 8
	local head, tail = 1, 1
	while head <= tail do
		local at = queue[head]
		head += 1
		local far = steps[at] + STEP
		local to = at - SIDE
		if blocked[to] == false and not steps[to] then
			tail += 1
			queue[tail], steps[to] = to, far
		end
		to = at + SIDE
		if blocked[to] == false and not steps[to] then
			tail += 1
			queue[tail], steps[to] = to, far
		end
		to = at - 1
		if blocked[to] == false and not steps[to] then
			tail += 1
			queue[tail], steps[to] = to, far
		end
		to = at + 1
		if blocked[to] == false and not steps[to] then
			tail += 1
			queue[tail], steps[to] = to, far
		end
	end
	return steps, tail
end
Field.walk = walk

function Field.onDeck(crossings: { any }, x: number, z: number): boolean
	for _, deck in crossings do
		if not deck.gone and math.abs(x - deck.x) <= deck.w / 2 and math.abs(z - deck.z) <= deck.d / 2 then
			return true
		end
	end
	return false
end

-- Where the tractor waits: straight, on open ground, as close to the door of its barn as there is room for it and its trailer.
Field.Rig = { w = 13, d = 38 }
local function park(plan: any): Tractor?
	local best: Tractor?, near = nil, math.huge
	local start: Rect = { x = 0, z = 26, w = 60, d = 52 }
	local barn = plan.rooms[2].box
	for x = -HALF + 20, HALF - 20, 8 do
		for z = 60, HALF * 2 - 20, 8 do
			local far = math.sqrt((x - barn.x) ^ 2 + (z - barn.z) ^ 2)
			if far >= near then
				continue
			end
			for quarter = 0, 3 do
				local box: Rect = if quarter % 2 == 0 then { x = x, z = z, w = Field.Rig.w, d = Field.Rig.d } else { x = x, z = z, w = Field.Rig.d, d = Field.Rig.w }
				local clear = apart(box, start, 0)
				for _, corner in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 }, { 0, 0 } } do
					local cx, cz, inside = x + corner[1] * (box.w / 2 + 3), z + corner[2] * (box.d / 2 + 3), false
					for _, room in plan.rooms do
						inside = inside or (room.wide and math.abs(cx - room.box.x) <= room.box.w / 2 and math.abs(cz - room.box.z) <= room.box.d / 2)
					end
					clear = clear and inside
				end
				for _, list in if clear then { plan.things, plan.walls } else {} do
					for _, other in list do
						clear = clear and apart(box, other, 1.5)
					end
				end
				for _, block in if clear then plan.corn.blocks else {} do
					clear = clear and apart(box, { x = block.x, z = block.z, w = Corn.Size, d = Corn.Size }, 0)
				end
				-- And it can get away from there: nothing that stops it for a while ahead. Fences and corn do not.
				local outX, outZ = math.round(math.sin(quarter * math.pi / 2)), math.round(math.cos(quarter * math.pi / 2))
				local ahead: Rect = { x = x + outX * 44, z = z + outZ * 44, w = if outX ~= 0 then 52 else 12, d = if outZ ~= 0 then 52 else 12 }
				clear = clear and apart(ahead, start, -12)
				for _, wall in if clear then plan.walls else {} do
					clear = clear and apart(ahead, wall, 0)
				end
				for _, thing in if clear then plan.things else {} do
					clear = clear and (Furniture.List[thing.kind].class ~= "Fixed" or apart(ahead, thing, 0))
				end
				if clear then
					best, near = { x = x, z = z, turn = quarter * math.pi / 2, cans = {} }, far
					break
				end
			end
		end
	end
	if best then -- the middle of the tractor is in front of the middle of the two
		best.x, best.z = best.x + math.sin(best.turn) * 7.5, best.z + math.cos(best.turn) * 7.5
	end
	return best
end

-- Three of the places where loot would lie, far from the tractor and from each other.
local function cans(plan: any, rig: Tractor): boolean
	for _, apart_ in { 90, 70, 50 } do
		local picked = { { x = rig.x, z = rig.z } } :: { any }
		for _, spot in plan.loot do
			local fine = #picked < 4
			for _, other in picked do
				fine = fine and (spot.x - other.x) ^ 2 + (spot.z - other.z) ^ 2 >= apart_ * apart_
			end
			if fine then
				table.insert(picked, spot)
			end
		end
		if #picked == 4 then
			table.remove(picked, 1)
			for _, spot in picked do
				table.remove(plan.loot, table.find(plan.loot, spot))
			end
			rig.cans = picked
			return true
		end
	end
	return false
end

function Field.attempt(seed: number, try: number, land: Lands.Land): (Plan?, string?)
	local random = Random.new(seed * 64 + try)
	local board = outline(random, land)
	local homes = if board.town then Town.lay(random, land, board, put, key) elseif land.lake then Frozen.lay(random, land, board, put, key) elseif land.fair then Fair.lay(random, land, board, put, key) elseif land.candy then Sweets.lay(random, land, board, put, key) elseif land.volcano then Crater.lay(random, land, board, put, key) elseif land.jungle then Vale.lay(random, land, board, put, key) elseif land.zoo then Park.lay(random, land, board, put, key) elseif land.rides then Funland.lay(random, land, board, put, key) else zones(random, land, board)
	if not homes then
		return nil, "the zones did not fit"
	end
	local links, walls, border = borders(board, homes, land)
	if board.volcano then
		Crater.walls(board.volcano, walls)
	end
	local yard = furnish(random, land, board, homes, walls)
	if not yard then
		return nil, "something important did not fit"
	end
	local plan: Plan = {
		seed = seed, tries = try, rooms = board.rooms, links = links, walls = walls, things = yard.things, breach = board.breach,
		-- The gate counts as a wall that moves. It starts open.
		shifts = if land.walled then { { wall = { x = 0, z = Field.Ring, w = Field.GateWide, d = 1.4 }, link = 0 } } else board.zooShifts or {}, loot = {}, food = {}, hides = {},
		shore = board.shore, stream = board.stream, town = board.town, fair = land.fair, crossings = if board.stream or board.river or board.vale then board.crossings else nil,
		river = board.river, bridges = if board.river then board.crossings else nil,
		pieces = yard.pieces, border = border, homes = homes, land = land, volcano = board.volcano, vale = board.vale, zoo = board.zoo, rides = board.rides,
	} :: any
	if land.corn then
		plan.corn = Corn.lay(random, board.rooms, yard.things, table.move(yard.doors, 1, #yard.doors, 2, { { x = 0, z = 26, w = 44, d = 52 } }))
	end
	if land.kelp then -- it hides like corn, and lies nowhere near the capsule
		plan.corn = Corn.lay(random, board.rooms, yard.things, table.move(yard.doors, 1, #yard.doors, 2, { { x = 0, z = 26, w = 44, d = 52 } }))
	end
	if land.tide then
		plan.tide = Deep.lanes(random)
	end
	if land.lake then
		plan.lake = Frozen.lake(seed, yard.things)
	end
	-- The streams count as walls while the plan is checked, and no longer: at play they are pits.
	local solid = #walls
	if board.volcano then
		for _, one in Crater.streams(board.volcano) do
			table.insert(walls, one)
		end
	end
	if board.vale then -- and so does the gorge
		for _, one in Jungle.gulf(board.vale) do
			table.insert(walls, one)
		end
	end
	local foot = walk(Maze.blocked(plan, Maze.Body.Player))
	local why = Maze.populate(plan, random, foot)
	if why then
		return nil, why
	end
	if land.corn then
		local rig = park(plan)
		if not rig then
			return nil, "nowhere to park"
		end
		plan.tractor = rig
		for _, spots in { plan.loot, plan.hides, plan.food } do -- nothing lies under it
			for i = #spots, 1, -1 do
				if math.abs(spots[i].x - rig.x) < 21 and math.abs(spots[i].z - rig.z) < 21 then
					table.remove(spots, i)
				end
			end
		end
		if #plan.hides < 6 or #plan.food < 4 or not cans(plan, rig) then
			return nil, "no room for the fuel"
		end
	end
	if board.stream or board.shore then
		local function unsafe(spot: any): boolean
			local s = board.shore
			if s then
				return s.line - spot.x * s.side <= s.sand * (1 + Places.List.Beach.sea / s.fall) + 1
			end
			return Ground.distance(board.stream :: { Ground.Point }, spot.x, spot.z) < Ground.Bank + 2
		end
		if unsafe(plan.chicken) or unsafe(plan.hunter) then
			return nil, "wet start"
		end
		for _, spots in { plan.loot, plan.hides, plan.food } do
			for i = #spots, 1, -1 do
				if unsafe(spots[i]) then
					table.remove(spots, i)
				end
			end
		end
	end
	if board.vale then
		local why_ = Vale.settle(random, plan)
		if why_ then
			return nil, why_
		end
	end
	if plan.river then -- nothing anybody needs starts in the chocolate, and every bank is reached over a bridge
		local why_ = Sweets.settle(random, plan, Field.walk)
		if why_ then
			return nil, why_
		end
	end
	if plan.lake then -- nothing anybody needs starts on ice that can give way
		local lake = plan.lake
		if Cold.cell(lake, plan.chicken.x, plan.chicken.z) or Cold.cell(lake, plan.hunter.x, plan.hunter.z) then
			return nil, "on thin ice"
		end
		for _, spots in { plan.hides, plan.food } do
			for i = #spots, 1, -1 do
				if Cold.cell(lake, spots[i].x, spots[i].z) then
					table.remove(spots, i)
				end
			end
		end
		if #plan.hides < 6 or #plan.food < 4 then
			return nil, "too few hiding places or meals"
		end
		local dry = table.clone(plan)
		dry.walls = table.clone(plan.walls)
		for index in lake.mask do
			local x, z = Cold.centre(lake, index)
			table.insert(dry.walls, { x = x, z = z, w = Cold.Cell, d = Cold.Cell })
		end
		local whole, round = walk(Maze.blocked(plan, Maze.Body.Player)), walk(Maze.blocked(dry, Maze.Body.Player))
		local lost, all = 0, 0
		for id in whole do
			if not Cold.cell(lake, (id - 1) % 181 * 2 - 180, (id - 1) // 181 * 2) then
				all += 1
				lost += if round[id] then 0 else 1
			end
		end
		if lost > all * 0.009 and try <= Field.MaxTries - 8 then -- some lakes always cut off a little corner
			return nil, "a corner behind the ice"
		end
	end
	if land.fair then -- and nothing lies on it
		for _, spots in { plan.loot, plan.hides, plan.food } do
			for i = #spots, 1, -1 do
				if Fair.turns(plan.pieces, spots[i].x, spots[i].z) then
					table.remove(spots, i)
				end
			end
		end
		if Fair.turns(plan.pieces, plan.chicken.x, plan.chicken.z) or Fair.turns(plan.pieces, plan.hunter.x, plan.hunter.z) then
			return nil, "a start on the carousel"
		end
	end
	-- Whatever hunts has to get nearly everywhere.
	local blocked, open = Maze.blocked(plan, 7), 0
	local steps, reached = walk(blocked)
	for _, solid in blocked do
		open += if solid then 0 else 1
	end
	for _, home in homes do -- nobody that big stands inside a building
		open -= if board.town then 0 else math.floor((CELL - 3 - 14) / STEP + 1) ^ 2
	end
	if board.town and Town.narrow(board.town, board.rooms, steps) then
		return nil, "a courtyard with one way in"
	end
	if reached < open * (if board.volcano then 0.9 else 0.95) then
		return nil, "a corner the hunter cannot reach"
	end
	if Field.covered(plan) < (if board.volcano then 0.7 else 0.8) then
		return nil, "too open"
	end
	while #walls > solid do
		table.remove(walls)
	end
	local land_ = board.volcano
	if land_ then -- most of what is worth taking lies low
		local kept = {}
		for i, spot in plan.loot do
			local k = Volcano.terrace(spot.z)
			if not Volcano.stream(land_, spot.x, spot.z) and (k >= 3 or (k == 2 and i % 2 == 0) or i % 3 == 0) then
				table.insert(kept, spot)
			end
		end
		plan.loot = kept
		for _, spots in { plan.hides, plan.food } do
			for i = #spots, 1, -1 do
				if Volcano.stream(land_, spots[i].x, spots[i].z) then
					table.remove(spots, i)
				end
			end
		end
		plan.height = function(x: number, z: number): number
			return Volcano.height(land_, x, z)
		end
		plan.litter = litter(random, land, board, yard, homes)
		return plan, nil
	end
	plan.litter = litter(random, land, board, yard, homes)
	local flats: { Ground.Flat } = { { x = 0, z = -4, w = 44, d = 30, level = 0, soft = 26 } }
	for _, home in homes do
		table.insert(flats, { x = home.x + home.outX * 2, z = home.z + home.outZ * 2, w = 42, d = 42, soft = if board.shore then 21 elseif land.walled then 15 else 9, level = if board.shore then Places.List.Beach.deep + 0.4 else nil })
	end
	if land.lake then -- ice is flat
		table.insert(flats, { x = 0, z = 140, w = 140, d = 140, level = 0, soft = 18 })
	end
	if land.walled then
		local keep = board.rooms[2].box
		table.insert(flats, 2, { x = keep.x, z = keep.z, w = 62, d = 58, level = 4, soft = 26 }) -- on a hill of its own
		table.insert(flats, 3, { x = 0, z = Field.Ring, w = HALF * 2 + 40, d = 20, level = 0, soft = 12 })
	end
	for _, piece in yard.pieces do
		local row = Furniture.List[piece.kind]
		if land.walled then
			if piece.z > Field.Ring + 1 and piece.kind ~= land.landmark and math.max(row.w, row.d) >= 12 then
				local turned = math.abs(math.sin(piece.turn)) > 0.5
				table.insert(flats, { x = piece.x, z = piece.z, w = if turned then row.d else row.w, d = if turned then row.w else row.d, soft = 14 })
			end
		elseif land.corn and math.max(row.w, row.d) >= 14 then
			if piece.kind == "RedBarn" then -- on the highest hill, with the silo behind it. It comes first, see below
				table.insert(flats, 2, { x = piece.x, z = piece.z, w = 66, d = 66, level = 6, soft = 38 })
			elseif row.class == "Firm" then
				table.insert(flats, { x = piece.x, z = piece.z, w = 14, d = 14, soft = 12 })
			end
		elseif land.fair and (piece.kind == "CircusTent" or piece.kind == "Carousel") then
			table.insert(flats, { x = piece.x, z = piece.z, w = row.w + 8, d = row.d + 8, soft = 14 })
		elseif row.square then
			table.insert(flats, { x = piece.x, z = piece.z, w = if land.lake then 66 else 80, d = if land.lake then 66 else 80, soft = 16 })
		elseif piece.kind == "RangerTower" then
			table.insert(flats, { x = piece.x, z = piece.z, w = row.w, d = row.d, level = 6, soft = 31 })
		elseif piece.kind == "Lighthouse" then
			table.insert(flats, { x = piece.x, z = piece.z, w = row.w, d = row.d, level = Places.List.Beach.deep + 0.8, soft = 20 })
		elseif piece.kind == "HollowTree" or piece.kind == "OldBus" then
			local turned = math.abs(math.sin(piece.turn)) > 0.5
			table.insert(flats, { x = piece.x, z = piece.z, w = if turned then row.d else row.w, d = if turned then row.w else row.d, soft = 15 })
		elseif not board.shore and not board.stream and math.max(row.w, row.d) >= 14 then -- long things would hang in the air on a hill
			local wide = math.max(row.w, row.d) * 0.8
			table.insert(flats, { x = piece.x, z = piece.z, w = wide, d = wide, soft = 12 })
		end
	end
	if land.tide or land.moon or not (land.corn or land.walled or land.lake or land.fair or board.shore or board.stream or board.river) then -- a reef shelf, a crater rim or a long rock may lie close to the capsule, and the ground in front of the door stays level
		table.insert(flats, flats[1])
	end
	if land.corn or land.walled then -- whatever stands on the slope of the barn's or the keep's hill is level with that slope
		local slope = Ground.new(seed + try * 13, land.ground, { flats[1], flats[2] })
		for i = 3, #flats do
			flats[i].level = flats[i].level or slope(flats[i].x, flats[i].z)
		end
	end
	if board.shore then
		local s = board.shore
		plan.scenery = { { kind = "PierWheel", x = s.side * (s.line + Furniture.List.PierWheel.w / 2 + 1), z = random:NextNumber(55, 185), turn = if s.side == 1 then math.pi else 0, y = Places.List.Beach.sea } }
	elseif board.stream then
		local stream = board.stream
		plan.wading = function(x: number, z: number): boolean
			return not Field.onDeck(board.crossings, x, z) and Ground.distance(stream, x, z) < Ground.Bank
		end
		local start = stream[1]
		if not land.walled then -- a moat stands still. The stream ends at the edge of the land, and what floats comes ashore before that
			plan.current = { line = stream, half = Ground.Bank, speed = 6, push = 5, stop = River.length(stream) - 16 }
		end
		plan.scenery = if land.walled then nil else { { kind = "Waterfall", x = start.x - Furniture.List.Waterfall.d / 2, z = start.z, turn = -math.pi / 2, y = -Ground.Bed } }
	end
	if board.vale then
		plan.height = Vale.height(seed + try * 13, land, plan, flats)
		return plan, nil
	end
	if board.zoo then
		plan.height = Park.height(seed + try * 13, land, plan, flats)
		return plan, nil
	end
	if board.rides then
		plan.height = Funland.height(seed + try * 13, land, flats)
		Funland.puddles(seed, plan)
		return plan, nil
	end
	local town = board.town
	if town then
		plan.height = function(x: number, z: number): number
			return Town.height(town, x, z)
		end
		return plan, nil
	end
	if land.moon then
		Lunar.finish(plan)
	end
	plan.height = Ground.new(seed + try * 13, land.ground, flats, board.shore, board.stream or board.river)
	return plan, nil
end

-- Trace the shortest walks back to the capsule. Only the painted trail has to use the bridge.
function Field.paths(plan: Plan): { { number } }
	local route = table.clone(plan)
	route.walls = table.clone(plan.walls)
	if plan.stream and plan.crossings then
		local bridge = plan.crossings[2] or plan.crossings[1]
		for i = 2, #plan.stream do
			local a, b = plan.stream[i - 1], plan.stream[i]
			local left = if a.x == bridge.x then a.x + bridge.w / 2 else a.x
			local right = if b.x == bridge.x then b.x - bridge.w / 2 else b.x
			table.insert(route.walls, { x = (left + right) / 2, z = (a.z + b.z) / 2, w = right - left, d = math.abs(a.z - b.z) + Ground.Bank * 2 })
		end
	end
	if plan.river then -- the biscuit path goes over the bridges
		for _, wall in Candy.walls(plan.river, plan.bridges :: any) do
			table.insert(route.walls, wall)
		end
	end
	if plan.vale then -- the trail goes over whatever crosses the gorge
		for _, wall in Jungle.gulf(plan.vale) do
			table.insert(route.walls, wall)
		end
	end
	local foot, paths, used = Maze.walk(route, Maze.Body.Player), {}, {}
	local function trace(x: number, z: number)
		local at, best = 0, math.huge
		for r = math.round(z / STEP) - 15, math.round(z / STEP) + 15 do
			for c = math.round((x + HALF) / STEP) - 15, math.round((x + HALF) / STEP) + 15 do
				local id = r * SIDE + c + 1
				local distance = (r * STEP - z) ^ 2 + (c * STEP - HALF - x) ^ 2
				if distance < best and c >= 0 and c < SIDE and foot[id] then
					at, best = id, distance
				end
			end
		end
		local last, line = 0, {} :: { number }
		while foot[at] and not used[at] do
			used[at] = true
			local px, pz = (at - 1) % SIDE * STEP - HALF, (at - 1) // SIDE * STEP
			local step = 0
			for _, delta in { last, SIDE, -SIDE, 1, -1 } do
				if foot[at + delta] and foot[at + delta] < foot[at] then
					step = delta
					break
				end
			end
			if step == 0 then
				break
			end
			if step ~= last then
				line = { px, pz, px, pz }
				table.insert(paths, line)
			end
			at, last = at + step, step
			line[3], line[4] = (at - 1) % SIDE * STEP - HALF, (at - 1) // SIDE * STEP
		end
	end
	local mark = plan.rooms[2].box
	trace(mark.x, mark.z)
	for _, home in plan.homes do
		trace(home.x + home.outX * 20, home.z + home.outZ * 20)
	end
	table.insert(paths, { 0, 0, 0, 8 })
	return paths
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
