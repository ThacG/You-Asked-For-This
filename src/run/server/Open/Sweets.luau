--!strict
-- Candyland has a shape with room for chance: the sweet factory far from the capsule, and a chocolate river that runs from it in bends to
-- the landing beside the capsule, with two wafer bridges over it. Field calls lay instead of laying zones, and settle once the things
-- stand: jellies and caramel go where there is a way round them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Candy = require(ReplicatedStorage.Run.Candy)
local Maze = require(script.Parent.Parent.Backrooms.Maze)

local Sweets = {}

local CELL, HALF, STEP, SIDE = 40, 180, Maze.Step, Maze.Side

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

-- The zones and the river. Returns the safe houses, or nothing when a bite took a square something needs.
function Sweets.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local function free(c: number, r: number, w: number, h: number): boolean
		for x = c, c + w - 1 do
			for z = r, r + h - 1 do
				if x < 1 or x > land.wide or z > land.deep or board.at[key(x, z)] ~= false then
					return false
				end
			end
		end
		return true
	end
	board.face = {}
	put(board, "Entrance", 4, 1, 3, 1, true)
	local c = random:NextInteger(4, 5)
	if not free(c, 7, 2, 2) then
		return nil
	end
	put(board, "Factory", c, 7, 2, 2, true)
	local factory = board.rooms[#board.rooms]
	board.face[factory.id] = 2 -- its gate looks at the capsule
	factory.full = true

	local side = random:NextInteger(0, 1) * 2 - 1
	local from = factory.box.x + side * 22
	local far, near = random:NextNumber(188, 198), random:NextNumber(100, 112)
	local out, back = random:NextNumber(58, 70), random:NextNumber(36, 46)
	local river: Candy.Line = {
		{ x = from, z = 244 }, { x = from, z = far }, { x = -side * out, z = far }, { x = -side * out, z = near }, { x = side * back, z = near }, { x = side * back, z = 28 },
	}
	for along = 0, Candy.length(river), 6 do
		local x, z = Candy.at(river, along)
		for _, step in { -Candy.Half - 2, Candy.Half + 2 } do
			if board.at[key(math.floor((x + step + HALF) / CELL) + 1, math.floor(z / CELL) + 1)] == nil then
				return nil -- it would run over the edge
			end
		end
	end
	board.river = river
	board.crossings = {
		{ kind = "WaferBridge", x = -side * random:NextNumber(12, 30), z = far, turn = 0, w = 9, d = 18 },
		{ kind = "WaferBridge", x = random:NextNumber(-8, 8), z = near, turn = 0, w = 9, d = 18 },
	}

	local function wet(x: number, z: number, w: number, d: number): boolean
		return Candy.touches(river, { x = x, z = z, w = w, d = d }, 1)
	end
	local homes = {}
	local squares = {}
	for x = 1, land.wide do
		for z = 2, land.deep do
			table.insert(squares, { x, z })
		end
	end
	random:Shuffle(squares)
	for _, square in squares do
		local hc, hr = square[1], square[2]
		local x, z = middle(hc, hr)
		local apart = free(hc, hr, 1, 1) and not wet(x, z, 40, 40)
		for _, home in homes do
			apart = apart and math.max(math.abs(home.c - hc), math.abs(home.r - hr)) >= 3
		end
		if not apart then
			continue
		end
		local ways = {}
		for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
			if board.at[key(hc + way[1], hr + way[2])] ~= nil and hc + way[1] >= 1 and hc + way[1] <= land.wide and hr + way[2] <= land.deep and not wet(x + way[1] * 28, z + way[2] * 28, 20, 20) then
				table.insert(ways, way)
			end
		end
		if #ways == 0 then
			continue
		end
		local way = ways[random:NextInteger(1, #ways)]
		put(board, "Home", hc, hr, 1, 1, false)
		table.insert(homes, { c = hc, r = hr, x = x, z = z, outX = way[1], outZ = way[2], room = #board.rooms, kind = land.houses[1] })
		if #homes == land.homes[2] then
			break
		end
	end
	if #homes < land.homes[1] then
		return nil
	end

	local names = { "Lollipops", "Cotton", "Gumballs", "Arches", "Market" }
	random:Shuffle(names)
	table.insert(names, 1, "JellyHills")
	table.insert(names, 2, "Marsh")
	for n, name in names do
		local spots = {}
		for x = 1, land.wide - 1 do
			for z = 2, land.deep - 1 do
				if free(x, z, 2, 2) then
					table.insert(spots, { x, z })
				end
			end
		end
		if #spots > 0 then
			local at = spots[random:NextInteger(1, #spots)]
			put(board, name, at[1], at[2], 2, 2, true)
		elseif n <= 2 then
			return nil -- no jelly or no caramel would not be Candyland
		end
	end
	for r = 1, land.deep do
		for x = 1, land.wide do
			if board.at[key(x, r)] == false then
				put(board, land.rest, x, r, 1, 1, true)
			end
		end
	end
	return homes
end

local function square(x: number, z: number, r: number): any
	return { x = x, z = z, w = r * 2, d = r * 2 }
end

local function apart(a: any, b: any, gap: number): boolean
	return math.abs(a.x - b.x) >= (a.w + b.w) / 2 + gap or math.abs(a.z - b.z) >= (a.d + b.d) / 2 + gap
end

-- Clears what would start in the river, checks that both banks are joined by the bridges, and lays jellies and caramel where there is a
-- way round each of them. Returns why the land will not do, or nothing.
function Sweets.settle(random: any, plan: any, walk: ({ boolean }) -> ({ [number]: number }, number)): string?
	local river: Candy.Line, bridges = plan.river, plan.bridges
	local function wet(spot: any): boolean
		return (Candy.near(river, spot.x, spot.z)) < Candy.Half + 2
	end
	if wet(plan.chicken) or wet(plan.hunter) then
		return "wet start"
	end
	for _, spots in { plan.loot, plan.hides, plan.food } do
		for i = #spots, 1, -1 do
			if wet(spots[i]) then
				table.remove(spots, i)
			end
		end
	end
	if #plan.hides < 6 or #plan.food < 4 then
		return "too few hiding places or meals"
	end

	local dry = table.clone(plan)
	dry.walls = table.move(Candy.walls(river, bridges), 1, #Candy.walls(river, bridges), #plan.walls + 1, table.clone(plan.walls))
	local must: { number } = {}
	local function need(foot: any, x: number, z: number): boolean -- whether somebody gets close to it
		local col, row = math.round((x + HALF) / STEP), math.round(z / STEP)
		for dx = -2, 2 do
			for dz = -2, 2 do
				if foot[(row + dz) * SIDE + col + dx + 1] then
					table.insert(must, (row + dz) * SIDE + col + dx + 1)
					return true
				end
			end
		end
		return false
	end
	local foot = walk(Maze.blocked(dry, Maze.Body.Player))
	for _, list in { plan.loot, plan.hides, plan.food } do
		for _, spot in list do
			if not need(foot, spot.x, spot.z) then
				return "a bank without a bridge"
			end
		end
	end
	for _, home in plan.homes do
		if not need(foot, home.x + home.outX * 22, home.z + home.outZ * 22) then
			return "a house behind the river"
		end
	end

	local machines = {}
	for _, piece in plan.pieces do
		if piece.kind == "GumballMachine" then
			table.insert(machines, piece)
		end
	end
	plan.jellies, plan.caramel = {}, {}
	local patches: { any } = {}
	local function fits(x: number, z: number, r: number): boolean
		local box = square(x, z, r)
		if not apart(box, { x = 0, z = 26, w = 52, d = 52 }, 0) or Candy.touches(river, box, 2) then
			return false
		end
		for _, list in { plan.things, plan.walls } do
			for _, other in list do
				if not apart(box, other, 1.5) then
					return false
				end
			end
		end
		for _, list in { plan.loot, plan.hides, plan.food, { plan.chicken, plan.hunter } } do
			for _, spot in list do
				if (spot.x - x) ^ 2 + (spot.z - z) ^ 2 < (r + 5) ^ 2 then
					return false
				end
			end
		end
		for _, home in plan.homes do
			if (home.x + home.outX * 24 - x) ^ 2 + (home.z + home.outZ * 24 - z) ^ 2 < (r + 14) ^ 2 then
				return false
			end
		end
		for _, piece in machines do
			if (piece.x - x) ^ 2 + (piece.z - z) ^ 2 < (r + 10) ^ 2 then
				return false
			end
		end
		for _, deck in bridges do
			if (deck.x - x) ^ 2 + (deck.z - z) ^ 2 < (r + 14) ^ 2 then
				return false
			end
		end
		for _, other in patches do
			if not apart(box, other, 3) then
				return false
			end
		end
		return true
	end
	local function lay(want: number, zone: string?, r0: number, r1: number, add: (number, number, number, number) -> ())
		local rooms = {}
		for _, room in plan.rooms do
			if room.wide and room.id > 1 and (not zone or room.kind == zone) then
				table.insert(rooms, room)
			end
		end
		local laid, tries = 0, 0
		while #rooms > 0 and laid < want and tries < 80 do
			tries += 1
			local room = rooms[random:NextInteger(1, #rooms)]
			local r = random:NextNumber(r0, r1)
			local x = room.box.x + random:NextNumber(-room.box.w / 2 + r, room.box.w / 2 - r)
			local z = room.box.z + random:NextNumber(-room.box.d / 2 + r, room.box.d / 2 - r)
			if not fits(x, z, r) then
				continue
			end
			local try = table.clone(dry)
			try.walls = table.clone(dry.walls)
			table.insert(try.walls, square(x, z, r))
			local round = walk(Maze.blocked(try, Maze.Body.Player))
			local open = true
			for _, id in must do
				open = open and round[id] ~= nil
			end
			if open then
				dry = try
				table.insert(patches, square(x, z, r))
				add(x, z, r, room.id)
				laid += 1
			end
		end
	end
	local function jelly(kind: string, r: number, high: number): (number, number, number, number) -> ()
		return function(x, z, _, room)
			table.insert(plan.jellies, { kind = kind, x = x, z = z, r = r, high = high, room = room })
		end
	end
	local function toffee(x: number, z: number, r: number, room: number)
		table.insert(plan.caramel, { x = x, z = z, r = r, room = room })
	end
	lay(2, "JellyHills", 11, 11, jelly("JellyHill", 10, 11))
	lay(4, "JellyHills", 3.5, 3.5, jelly("JellyCube", 4, 6))
	lay(3, nil, 3.5, 3.5, jelly("JellyCube", 4, 6))
	lay(4, "Marsh", 5.5, 8, toffee)
	lay(2, nil, 4.5, 6, toffee)
	if #plan.jellies < 3 or #plan.caramel < 2 then
		return "no room for jelly or caramel"
	end
	return nil
end

return Sweets
