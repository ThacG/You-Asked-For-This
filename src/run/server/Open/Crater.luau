--!strict
-- The volcano has a fixed shape with room for chance, as the arctic does: four terraces from the capsule down to a lake of lava, two
-- streams with a rope bridge each, and ramps in every stretch between them. Field calls this instead of laying zones. Map space.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Volcano = require(ReplicatedStorage.Run.Volcano)

local Crater = {}

local CELL, HALF = 40, 180
local RIM = 1 -- half as thick as the wall under a terrace

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

-- The stretches between the streams, left to right.
local function strips(land: any): { { number } }
	local a, b = land.streams[1].x, land.streams[2].x
	return { { land.left, a - 5 }, { a + 5, b - 5 }, { b + 5, land.right } }
end

-- The rooms, the streams and the ramps. Returns the safe houses. first: the leftmost column of the land.
function Crater.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local first = 0
	for c = 1, 9 do
		if board.at[key(c, 1)] == false then
			first = c
			break
		end
	end
	local left = (first - 1) * CELL - HALF
	local spread = random:NextInteger(76, 84)
	local mid = left + land.wide * CELL / 2 -- the streams keep the middle of the land, so no stretch gets too narrow
	local v: any = {
		left = left, right = left + land.wide * CELL, streams = { { x = mid - spread, z0 = 80 }, { x = mid + spread, z0 = 80 } },
		ramps = {}, bridges = {}, vents = {}, pumps = {}, barrels = {}, lift = nil,
	}
	board.volcano = v
	-- One bridge over each, on the second and on the third terrace.
	v.bridges = {
		{ x = v.streams[1].x, z = 124, w = Volcano.Deck.w, d = Volcano.Deck.d },
		{ x = v.streams[2].x, z = 200, w = Volcano.Deck.w, d = Volcano.Deck.d },
	}

	-- The top: the doors, the drill in one corner and the hut in the other.
	put(board, "Entrance", 4, 1, 3, 1, true)
	local side = random:NextInteger(0, 1)
	put(board, land.landmark, if side == 0 then first else first + land.wide - 2, 1, 2, 2, true)
	local homes = {}
	local function home(c: number, r: number, outX: number)
		local x, z = middle(c, r)
		put(board, "Home", c, r, 1, 1, false)
		table.insert(homes, { c = c, r = r, x = x, z = z, outX = outX, outZ = 0, room = #board.rooms, kind = land.houses[1] })
	end
	local hut = if side == 0 then first + land.wide - 1 else first
	home(hut, 2, if side == 0 then -1 else 1)
	local shed = first + 3 + random:NextInteger(0, 1)
	home(shed, 4, if shed == first + 3 then 1 else -1) -- the tool shed, one below

	-- Every stretch of every rim has a ramp, clear of the buildings above and beside it. (Else a stream would shut it in.)
	for i, rim in Volcano.Rims do
		for _, strip in strips(v) do
			local low, high = strip[1] + 13, strip[2] - 13
			if high < low then
				return nil
			end
			local x = nil
			for _ = 1, 24 do
				local at = random:NextNumber(low, high)
				local free = true
				for _, one in homes do
					local row = one.r * CELL
					if (math.abs(row - rim) < 1 or math.abs(row - CELL - rim) < 1 or (i == 1 and one.r == 2)) and math.abs(at - one.x) < 31 then
						free = false
					end
				end
				if free then
					x = at
					break
				end
			end
			if not x then
				return nil -- every stretch has its own way down, or the streams shut it in
			end
			table.insert(v.ramps, { rim = rim, x = x })
		end
	end

	-- The zones of each terrace, two squares each where there is room.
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
	for _, one in { { "Pumps", 3, 2, 1 }, { "Rails", 4, 2, 1 }, { "Ash", 5, 2, 2 }, { "Heads", 6, 2, 1 }, { "Steps", 7, 2, 1 }, { "Steam", 8, 2, 1 } } do
		local spots = {}
		for c = first, first + land.wide - one[3] do
			if free(c, one[2], one[3], one[4]) then
				table.insert(spots, c)
			end
		end
		if #spots > 0 then
			put(board, one[1], spots[random:NextInteger(1, #spots)], one[2], one[3], one[4], true)
		end
	end
	for r = 1, land.deep do
		for c = first, first + land.wide - 1 do
			if board.at[key(c, r)] == false then
				put(board, land.rest, c, r, 1, 1, true)
			end
		end
	end
	return homes
end

-- The faces of the terraces and the sides of the ramps. Nothing breaks them.
function Crater.walls(land: any, walls: { any })
	local function wall(x: number, z: number, w: number, d: number)
		table.insert(walls, { x = x, z = z, w = w, d = d, firm = true })
	end
	for _, rim in Volcano.Rims do
		local gaps = {}
		for _, ramp in land.ramps do
			if ramp.rim == rim then
				table.insert(gaps, ramp.x)
			end
		end
		table.sort(gaps)
		local from = land.left
		for _, x in gaps do
			local to = x - Volcano.Ramp.w / 2
			if to > from then
				wall((from + to) / 2, rim, to - from, RIM * 2)
			end
			from = x + Volcano.Ramp.w / 2
			for _, side in { -1, 1 } do
				wall(x + side * (Volcano.Ramp.w / 2 + 0.5), rim + Volcano.Ramp.long / 2, 1, Volcano.Ramp.long)
			end
		end
		if land.right > from then
			wall((from + land.right) / 2, rim, land.right - from, RIM * 2)
		end
	end
end

-- The streams as walls, for the planner only: at play they are pits, so that a crust can cover them, see VolcanoActs.
function Crater.streams(land: any): { any }
	local list = {}
	for _, cell in Volcano.cells(land) do
		table.insert(list, { x = cell.x, z = cell.z, w = cell.w, d = cell.d })
	end
	return list
end

-- May a thing stand here? Never on a ramp or its way up, a rim, a stream or what a vent and a bridge need.
function Crater.clear(land: any, box: any, loose: boolean?): boolean
	local hw, hd = box.w / 2, box.d / 2
	if box.x - hw < land.left + 5 or box.x + hw > land.right - 5 or box.z + hd > Volcano.Back - 2 then
		return false
	end
	for _, rim in Volcano.Rims do
		if math.abs(box.z - rim) < hd + 6 then
			return false
		end
	end
	for _, ramp in land.ramps do
		if math.abs(box.x - ramp.x) < hw + Volcano.Ramp.w / 2 + (if loose then 2 else 7) and box.z + hd > ramp.rim - 18 and box.z - hd < ramp.rim + Volcano.Ramp.long + (if loose then 8 else 24) then
			return false
		end
	end
	for _, stream in land.streams do
		if box.z + hd > stream.z0 - 4 and math.abs(box.x - stream.x) < hw + Volcano.Stream / 2 + (if loose then 1 else 5) then
			return false
		end
	end
	for _, list in if loose then {} else { land.bridges } do
		for _, one in list do
			if math.abs(box.x - one.x) < hw + one.w / 2 + 6 and math.abs(box.z - one.z) < hd + one.d / 2 + 6 then
				return false
			end
		end
	end
	for _, spot in land.vents do
		if math.abs(box.x - spot.x) < hw + 6 and math.abs(box.z - spot.z) < hd + 6 then
			return false
		end
		-- and where it sets you down
		local k = Volcano.terrace(spot.z)
		if k > 1 and math.abs(box.x - spot.x) < hw + 5 and math.abs(box.z - (Volcano.Rims[k - 1] - 10)) < hd + 5 then
			return false
		end
	end
	if land.lift and math.abs(box.x - land.lift.topX) < hw + 7 and math.abs(box.z - land.lift.topZ) < hd + 7 then
		return false
	end
	return true
end

-- What the place cannot do without: the lift, three pumps, the barrels, the vents. try: as in Field.
function Crater.fixed(random: any, board: any, things: { any }, try: (...any) -> boolean, key: (number, number) -> number): boolean
	local v = board.volcano
	local function room(x: number, z: number): number?
		local there = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
		return if there and there.wide then there.id else nil
	end
	local list = strips(v)
	local function somewhere(strip: { number }, z1: number, z2: number, kind: string, angle: number, more: number?): (number?, number?)
		for _ = 1, 60 do
			local x, z = random:NextNumber(strip[1] + (more or 7), strip[2] - (more or 7)), random:NextNumber(z1, z2)
			local id = room(x, z)
			if id and try(kind, x, z, angle, id, nil, nil, 4.6) then
				return x, z
			end
		end
		return nil, nil
	end

	-- Two vents on every terrace below the top, at the foot of the rim.
	for k = 2, 4 do
		local made = 0
		for _ = 1, 80 do
			local strip = list[random:NextInteger(1, 3)]
			local x, z = random:NextNumber(strip[1] + 7, strip[2] - 7), Volcano.Rims[k - 1] + random:NextNumber(9, 16)
			local free = Crater.clear(v, { x = x, z = z, w = 8, d = 8 }) and Crater.clear(v, { x = x, z = Volcano.Rims[k - 1] - 10, w = 5, d = 5 })
			for _, other in v.vents do
				free = free and (other.x - x) ^ 2 + (other.z - z) ^ 2 > 26 ^ 2
			end
			local id = room(x, z)
			-- A vent is flat and walked over, so it is no thing. Nothing may stand on it already, and Crater.clear keeps it free later.
			for _, thing in if free then things else {} do
				free = free and (math.abs(thing.x - x) >= thing.w / 2 + 5 or math.abs(thing.z - z) >= thing.d / 2 + 5)
			end
			if free and id then
				table.insert(v.vents, { x = x, z = z })
				made += 1
				if made == 2 then
					break
				end
			end
		end
		if made == 0 then
			return false
		end
	end

	-- The lift: its cage at the bottom, its landing on the top, both in the middle stretch.
	for _ = 1, 40 do
		local x = random:NextNumber(list[2][1] + 10, list[2][2] - 10)
		local top = { x = x, z = 64 }
		local id = room(x, 296)
		if id and Crater.clear(v, { x = top.x, z = top.z, w = 10, d = 10 }) then
			v.lift = { x = x, z = 296, topX = top.x, topZ = top.z }
			if try("MineLift", x, 296, 0, id, nil, nil, 4.6) then
				break
			end
			v.lift = nil
		end
	end
	if not v.lift then
		return false
	end

	-- Three pumps on the second and third terrace.
	for i = 1, Volcano.Pumps do
		local k = if i == 2 then 3 elseif i == 3 then random:NextInteger(2, 3) else 2
		local x, z = somewhere(list[(i - 1) % 3 + 1], Volcano.Rims[k - 1] + 10, Volcano.Rims[k] - 10, "LavaPump", 0, 8)
		if not x then
			x, z = somewhere(list[2], Volcano.Rims[k - 1] + 10, Volcano.Rims[k] - 10, "LavaPump", 0, 8)
		end
		if not x then
			return false
		end
		table.insert(v.pumps, { x = x :: number, z = z :: number })
	end

	-- Two barrels on the bank of each stream, ready to be pushed in.
	local cells = Volcano.cells(v)
	for i, stream in v.streams do
		local inner = if stream.x < 0 then 1 else -1
		local open = {}
		for _, cell in cells do
			if cell.x == stream.x and cell.d >= 9 and cell.z > 90 and cell.z < Volcano.Back - 10 then
				table.insert(open, cell)
			end
		end
		random:Shuffle(open)
		local made = 0
		for _, cell in open do
			local x = stream.x + inner * 13
			local id = room(x, cell.z)
			local free = id ~= nil
			for _, other in v.barrels do
				free = free and (other.x - x) ^ 2 + (other.z - cell.z) ^ 2 > 50 ^ 2
			end
			if free and try("CoolingBarrel", x, cell.z, 0, id, nil, nil, 4.6) then
				table.insert(v.barrels, { x = x, z = cell.z, stream = i })
				made += 1
				if made == 2 then
					break
				end
			end
		end
		if made == 0 then
			return false
		end
	end

	-- What only looks the part.
	for _, one in { { "RailPiece", 8 }, { "OreCart", 3 }, { "SensorMast", 4 }, { "WarningLamp", 10 }, { "SupplyCrate", 6 }, { "HeatShield", 5 } } do
		for _ = 1, one[2] do
			local r = random:NextInteger(1, 4)
			local z1 = if r == 1 then 34 else Volcano.Rims[r - 1] + 6
			somewhere(list[random:NextInteger(1, 3)], z1, (Volcano.Rims[r] or Volcano.Back) - 6, one[1], random:NextInteger(0, 3) * math.pi / 2)
		end
	end
	return true
end

return Crater
