--!strict
-- The circus has a fixed shape with room for chance, as the arctic does: a gate and the midway in front, the big top in the middle, and the
-- carousel, the big wheel, the hall of mirrors and the caravans far from each other around it. Field calls this instead of laying zones.
local Fair = {}

local CELL = 40
local HALF = 180

Fair.Gate = 47 -- where the gate stands, and the fence beside it
Fair.Fence = { -44.6, -32.4, -20.2, 20.2, 32.4, 44.6 }
Fair.Ways = { { x = 0, z = 47, w = 15, d = 44 }, { x = 0, z = 94, w = 15, d = 50 } } -- from the capsule to the big top nothing is in the way
Fair.Lamps = { { -10.5, 57 }, { 10.5, 57 }, { -10.5, 106 }, { 10.5, 106 } } -- on both sides of the planks to the big top
Fair.Deck = 37 -- the square around the floor of the carousel
Fair.Round = 17 -- and how far out that floor goes

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

-- The zones. Returns the safe houses, or nothing when a bite took a square something needs.
function Fair.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local function free(c: number, r: number, w: number, h: number): boolean
		for x = c, c + w - 1 do
			for z = r, r + h - 1 do
				if board.at[key(x, z)] ~= false then
					return false
				end
			end
		end
		return true
	end
	local function place(kind: string, w: number, h: number, spots: { { number } }): any
		local open = {}
		for _, spot in spots do
			if free(spot[1], spot[2], w, h) then
				table.insert(open, spot)
			end
		end
		if #open == 0 then
			return nil
		end
		local at = open[random:NextInteger(1, #open)]
		put(board, kind, at[1], at[2], w, h, true)
		return board.rooms[#board.rooms]
	end
	-- Squares counted from one side or the other, so that every circus also exists the other way round.
	local side = random:NextInteger(0, 1) * 2 - 1
	local function flip(spots: { { number } }, w: number): { { number } }
		local list = {}
		for _, spot in spots do
			table.insert(list, { if side == -1 then spot[1] else 11 - w - spot[1], spot[2] })
		end
		return list
	end
	if not free(4, 1, 3, 1) or not free(4, 2, 3, 2) or not free(4, 4, 3, 2) then
		return nil
	end
	board.face = {}
	put(board, "Entrance", 4, 1, 3, 1, true)
	put(board, "Top", 4, 4, 3, 2, true)
	board.face[#board.rooms] = 2 -- its front looks at the gate
	board.rooms[#board.rooms].full = true
	put(board, "Midway", 4, 2, 3, 2, true)
	if not place("Carousel", 2, 2, flip({ { 2, 2 }, { 1, 3 }, { 2, 3 } }, 2)) then
		return nil
	end
	local mirrors = place("Mirrors", 2, 1, flip({ { 7, 3 }, { 8, 3 }, { 7, 4 }, { 8, 4 } }, 2))
	if not mirrors or not place("Wheel", 2, 2, flip({ { 6, 7 }, { 7, 7 }, { 7, 6 }, { 8, 6 } }, 2)) then
		return nil
	end
	mirrors.full = true
	-- The caravans stand around their fire, and both doors look at it.
	local camps = flip({ { 3, 6 }, { 2, 6 }, { 3, 7 }, { 2, 7 } }, 1)
	random:Shuffle(camps)
	local homes = {}
	for _, spot in camps do
		local c, r, door = spot[1], spot[2], spot[1] + side
		if free(c, r, 1, 2) and free(door, r, 1, 1) and free(door, r + 1, 1, 1) then
			put(board, "Camp", c, r, 1, 2, true)
			for i = 0, 1 do
				local x, z = middle(door, r + i)
				put(board, "Home", door, r + i, 1, 1, false)
				table.insert(homes, { c = door, r = r + i, x = x, z = z, outX = -side, outZ = 0, room = #board.rooms, kind = land.houses[i + 1] })
			end
			break
		end
	end
	if #homes == 0 then
		return nil
	end
	local spots = {}
	for c = 1, 9 do
		for r = 2, 8 do
			table.insert(spots, { c, r })
		end
	end
	for _, kind in { "Strength", "Parking", "Grove" } do
		local count = land.zones[kind].count
		for _ = 1, random:NextInteger(count[1], count[2]) do
			place(kind, 1, 1, spots)
		end
	end
	for r = 1, land.deep do
		for c = 1, 9 do
			if board.at[key(c, r)] == false then
				put(board, land.rest, c, r, 1, 1, true)
			end
		end
	end
	return homes
end

-- The planks: from the capsule through the gate to the big top, and from there to the carousel and the mirrors.
function Fair.paths(rooms: { any }, homes: { any }): { { number } }
	local list = { { 0, 4, 0, 118 } }
	for i, home in homes do -- around the big top to the caravans
		local side = if home.x < 0 then -66 else 66
		local x, z = home.x + home.outX * 22, home.z + home.outZ * 22
		if i == 1 then
			table.insert(list, { 0, 66, side, 112 })
			table.insert(list, { side, 112, side, 200 })
			table.insert(list, { side, 200, x, z })
		else
			table.insert(list, { homes[1].x + homes[1].outX * 22, homes[1].z + homes[1].outZ * 22, x, z })
		end
	end
	for _, room in rooms do
		if room.kind == "Carousel" or room.kind == "Mirrors" then
			table.insert(list, { 0, 66, room.box.x, room.box.z })
		end
	end
	return list
end

-- Whether somebody there would stand on the floor of the carousel.
function Fair.turns(pieces: { any }, x: number, z: number): boolean
	for _, piece in pieces do
		if piece.kind == "Carousel" and (piece.x - x) ^ 2 + (piece.z - z) ^ 2 < (Fair.Round + 2) ^ 2 then
			return true
		end
	end
	return false
end

return Fair
