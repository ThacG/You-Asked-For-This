--!strict
-- The jungle has a shape with room for chance: the clearing with the capsule, a gorge right across the land, and the temple behind it. The
-- seed decides which end the water falls in from, where the bridges, the fallen trunk, the ladders and the vines over the gorge are, and
-- where the temple lets its stone out. Field calls lay instead of laying zones, fixed for what the place cannot do without, settle once the
-- loot is laid, and height at the end. The numbers are in shared/Jungle.
local Run = game:GetService("ReplicatedStorage").Run
local Jungle = require(Run.Jungle)
local Ground = require(script.Parent.Ground)

local Vale = {}

local CELL, HALF = 40, 180
local NEAR, FAR = Jungle.Middle - Jungle.Half, Jungle.Middle + Jungle.Half
Vale.Ladders, Vale.Slots = { -150, -90, -30, 30, 90, 150 }, { -60, 0, 60 } -- never more than 60 studs from one to the next
Vale.Trees = 4 -- big ones in the clearings, with two vines each

-- The zones, and what crosses the gorge where. Returns the safe buildings, and there are none: the platforms are safe.
function Vale.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	board.face = {}
	put(board, "Entrance", 4, 1, 3, 1, true)
	local c = random:NextInteger(3, 6)
	for x = c, c + 1 do
		for r = 7, 8 do
			if board.at[key(x, r)] ~= false then
				return nil
			end
		end
	end
	put(board, land.landmark, c, 7, 2, 2, true)
	local temple = board.rooms[#board.rooms]
	board.face[temple.id] = 2 -- its mouth looks at the capsule
	temple.full = true
	for x = 1, land.wide do
		for r = 4, 5 do
			put(board, "Bank", x, r, 1, 1, true)
			board.rooms[#board.rooms].full = true -- it may be all gorge
		end
	end
	local function zone(kind: string, from: number, to: number): boolean
		local spec, spots = land.zones[kind], {}
		for x = 1, land.wide - spec.w + 1 do
			for r = from, to - spec.h + 1 do
				local free = true
				for i = x, x + spec.w - 1 do
					for k = r, r + spec.h - 1 do
						free = free and board.at[key(i, k)] == false
					end
				end
				if free and not (r == 6 and x <= c + 1 and x + spec.w - 1 >= c) then -- the stone comes out there
					table.insert(spots, { x, r })
				end
			end
		end
		if #spots == 0 then
			return false
		end
		local at = spots[random:NextInteger(1, #spots)]
		put(board, kind, at[1], at[2], spec.w, spec.h, true)
		return true
	end
	if not (zone("Camp", 2, 3) and zone("Ruins", 6, 8) and zone("Jeep", 2, 3)) then
		return nil
	end
	for r = 1, land.deep do
		for x = 1, land.wide do
			if board.at[key(x, r)] == false then
				put(board, land.rest, x, r, 1, 1, true)
			end
		end
	end

	local lane = temple.box.x
	local off = if lane == 20 then random:NextInteger(4, 12) elseif lane == -20 then -random:NextInteger(4, 12) else random:NextInteger(-12, 12)
	local side = random:NextInteger(0, 1) * 2 - 1
	local v: Jungle.Vale = {
		side = side, lane = lane, temple = { x = lane, z = temple.box.z }, ladders = {}, crossings = {}, line = 0, pool = -side * 150 + off,
		vines = {}, nests = {}, plants = {}, flocks = {}, doors = {}, trees = {},
	}
	for _, x in Vale.Ladders do
		if math.abs(x + off - v.pool) > 30 then -- the slope beside the pool is the way out there
			table.insert(v.ladders, { x = x + off, z = NEAR, way = 1 })
		end
		table.insert(v.ladders, { x = x + off, z = FAR, way = -1 })
	end
	-- The trunk lies near the waterfall. The stone takes the slot in front of the temple, the vines and two bridges share the others.
	table.insert(v.crossings, { kind = "GorgeTrunk", x = side * 120 + off, z = Jungle.Middle, turn = 0, w = 16, d = Jungle.Half * 2 + 2 })
	local slots = {}
	for _, x in { -120, -60, 0, 60, 120 } do
		if math.abs(x + off - v.crossings[1].x) > 1 and math.abs(x + off - lane) > 20 then
			table.insert(slots, x + off)
		end
	end
	random:Shuffle(slots)
	if #slots < 3 then
		return nil
	end
	v.line = slots[1]
	for i = 2, 3 do
		table.insert(v.crossings, { kind = "RopeBridge", x = slots[i], z = Jungle.Middle, turn = 0, w = 7, d = Jungle.Half * 2 + 2 })
	end

	-- What stays free: both ends of everything that crosses, the tops of the ladders, the run-up to the vines and the way of the stone.
	local function free(x: number, z: number, w: number, d: number)
		table.insert(v.doors, { x = x, z = z, w = w, d = d })
	end
	for _, one in v.crossings do
		free(one.x, NEAR - 9, one.w + 4, 18)
		free(one.x, FAR + 9, one.w + 4, 18)
	end
	for _, one in v.ladders do
		free(one.x, one.z - one.way * 7, 9, 14)
	end
	free(v.line, NEAR - 13, 10, 26)
	free(v.line, FAR + 13, 10, 26)
	free(lane, (FAR + 250) / 2, Jungle.Stone * 2 + 6, 250 - FAR)
	board.vale, board.crossings = v, v.crossings
	return {}
end

-- May a thing stand here?
function Vale.clear(v: Jungle.Vale, box: any, loose: boolean?): boolean
	local more = if loose then 1 else 2
	if math.abs(box.z - Jungle.Middle) < Jungle.Half + more + box.d / 2 then
		return false
	end
	if math.abs(box.x - v.pool) < Jungle.Pool.w / 2 + 3 + box.w / 2 and box.z + box.d / 2 > Jungle.Pool.from - 3 and box.z < Jungle.Middle then
		return false
	end
	for _, door in v.doors do
		if math.abs(box.x - door.x) < (box.w + door.w) / 2 and math.abs(box.z - door.z) < (box.d + door.d) / 2 then
			return false
		end
	end
	return true
end

-- The trees with everything that hangs in them, and the plants. try: as in Field. pieces and things: the lists it adds to.
function Vale.fixed(random: any, board: any, pieces: { any }, things: { any }, try: (...any) -> boolean, key: (number, number) -> number): boolean
	local v: Jungle.Vale = board.vale
	local function room(x: number, z: number): number?
		local there = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
		return if there and there.wide and there.kind ~= "Temple" then there.id else nil
	end
	local function tree(x: number, z: number, gap: number?): number?
		local id = room(x, z)
		return if id and try("KapokTree", x, z, 0, id, nil, nil, gap) then #pieces else nil
	end
	local function hang(x: number, z: number, from: number, deck: number?, line: boolean?)
		table.insert(v.vines, { x = x, z = z, y = 0, tree = from, deck = deck, high = deck ~= nil, line = line })
		if not line then -- nobody swings off into a rock right beside it
			table.insert(v.doors, { x = x, z = z, w = 7, d = 7 })
		end
	end

	-- Two vines over the gorge, so that there is one to jump at from both sides. Each hangs from a tree on its bank.
	local lean = random:NextInteger(0, 1) * 32 - 16 -- their roots reach 12 studs, and the run-up stays free
	local one, two = tree(v.line + lean, NEAR - 12.5), tree(v.line - lean, FAR + 12.5)
	if not one or not two then
		return false
	end
	hang(v.line, NEAR + 7, one, nil, true)
	hang(v.line, FAR - 7, two, nil, true)

	-- Two nests: platforms in two trees with a bridge between them, one on each side of the gorge.
	for side = 1, 2 do
		local made = false
		for _ = 1, 160 do
			local x = random:NextInteger(-13, 13) * 10
			local z = if side == 1 then random:NextInteger(54, 104) else random:NextInteger(208, 286)
			local half = Jungle.Apart / 2
			if (side == 1 and math.abs(x) < 44) or (side == 2 and math.abs(x - v.lane) < 44) then
				continue
			end
			local a, b = room(x - half, z), room(x + half, z)
			if not a or not b then
				continue
			end
			local mark, own = #pieces, #things + 1 -- the two stand closer together than others
			if not try("KapokTree", x - half, z, math.pi / 4, a) then
				continue
			end
			if not try("KapokTree", x + half, z, math.pi / 4, b, own) then
				-- The first one may stay: a tree is a tree, and it gets vines below.
				table.insert(v.trees, { x = x - half, z = z, index = mark + 1 })
				continue
			end
			table.insert(v.nests, { x = x, z = z, y = 0, decks = { { x = x - half, z = z }, { x = x + half, z = z } }, trees = { mark + 1, mark + 2 } })
			for _, side_ in { -1, 1 } do -- the feet of the two ladders
				table.insert(v.doors, { x = x + side_ * (half + Jungle.Rung + 3), z = z, w = 8, d = 7 })
			end
			hang(x - half - 16, z, mark + 1, #v.nests)
			hang(x + half + 16, z, mark + 2, #v.nests)
			made = true
			break
		end
		if not made then
			return false
		end
	end

	-- Big trees in the clearings with two vines each.
	for _ = 1, 400 do
		if #v.trees >= Vale.Trees then
			break
		end
		local x, z = random:NextNumber(-158, 158), if #v.trees % 2 == 0 then random:NextNumber(50, 118) else random:NextNumber(204, 300)
		local index = tree(x, z)
		if index then
			table.insert(v.trees, { x = x, z = z, index = index })
		end
	end
	if #v.trees < Vale.Trees then
		return false
	end
	for _, at in v.trees do
		local turn = random:NextNumber(0, math.pi)
		for way = 0, 1 do
			local found = false
			for spin = 0, 11 do -- a place for the vine with a little room around it, over open ground
				local a = turn + way * math.pi + spin * math.pi / 12 * (if way == 0 then 1 else -1)
				local x, z = at.x + math.sin(a) * 16, at.z + math.cos(a) * 16
				if room(x, z) and math.abs(x) < 168 and z < 312 and Vale.clear(v, { x = x, z = z, w = 6, d = 6 }) and (x * x + z * z > 40 * 40) then
					hang(x, z, at.index)
					found = true
					break
				end
			end
			if not found then
				return false
			end
		end
	end

	-- Plants that snap, never where somebody has to walk.
	for _ = 1, 900 do
		if #v.plants >= Jungle.Plants then
			break
		end
		local x, z = random:NextNumber(-164, 164), if #v.plants % 2 == 0 then random:NextNumber(40, 124) else random:NextNumber(196, 304)
		local fine = room(x, z) ~= nil and x * x + z * z > 48 * 48 and math.abs(x) > 16 and Vale.clear(v, { x = x, z = z, w = 14, d = 14 })
		for way = 0, 3 do -- not at the edge of the land
			fine = fine and room(x + (way % 2 * 2 - 1) * 9, z + (way // 2 * 2 - 1) * 9) ~= nil
		end
		for _, other in v.plants do
			fine = fine and (other.x - x) ^ 2 + (other.z - z) ^ 2 > 34 ^ 2
		end
		for _, nest in v.nests do
			fine = fine and not (math.abs(nest.x - x) < 40 and math.abs(nest.z - z) < 15)
		end
		for _, thing in if fine then things else {} do
			fine = fine and (math.abs(thing.x - x) > thing.w / 2 + 6.5 or math.abs(thing.z - z) > thing.d / 2 + 6.5)
		end
		if fine then
			table.insert(v.plants, { x = x, z = z })
			table.insert(v.doors, { x = x, z = z, w = 13, d = 13 })
		end
	end
	return #v.plants == Jungle.Plants
end

-- Is this on a root of a big tree? The planner only knows the trunk, because everybody jumps over the rest.
function Vale.rooted(plan: any, x: number, z: number, more: number): boolean
	for _, piece in plan.pieces do
		if piece.kind == "KapokTree" and (piece.x - x) ^ 2 + (piece.z - z) ^ 2 < (14 + more) ^ 2 then
			local sin, cos = math.sin(piece.turn), math.cos(piece.turn)
			local a, b = math.abs((x - piece.x) * cos - (z - piece.z) * sin), math.abs((x - piece.x) * sin + (z - piece.z) * cos)
			if math.max(a, b) < 12 + more and math.min(a, b) < 4 + more then
				return true
			end
		end
	end
	return false
end

-- Takes away what would lie where nobody gets at it, and sends up the parrots. Says what is wrong, if anything is.
function Vale.settle(random: any, plan: any): string?
	local v: Jungle.Vale = plan.vale
	if Jungle.off(v, plan.chicken.x, plan.chicken.z, 2) or Jungle.off(v, plan.hunter.x, plan.hunter.z, 4) or Vale.rooted(plan, plan.chicken.x, plan.chicken.z, 2) then
		return "a start in the gorge, in the temple or in front of the stone"
	end
	for _, spots in { plan.loot, plan.hides, plan.food } do
		for i = #spots, 1, -1 do
			if Jungle.off(v, spots[i].x, spots[i].z) or Vale.rooted(plan, spots[i].x, spots[i].z, 1) then
				table.remove(spots, i)
			end
		end
	end
	if #plan.hides < 6 or #plan.food < 4 then
		return "too few hiding places or meals"
	end
	local spots = table.clone(plan.loot)
	random:Shuffle(spots)
	for _, apart in { 44, 30, 20 } do
		for _, spot in spots do
			local fine = #v.flocks < Jungle.Flocks and spot.x * spot.x + spot.z * spot.z > 45 * 45
			for _, other in v.flocks do
				fine = fine and (other.x - spot.x) ^ 2 + (other.z - spot.z) ^ 2 > apart * apart
			end
			if fine then
				table.insert(v.flocks, { x = spot.x + 4, z = spot.z })
			end
		end
	end
	return if #v.flocks < Jungle.Flocks then "too few parrots" else nil
end

-- The same plan with the gorge as walls, for whoever works out ways before the contract begins. At play it is a pit, so that everybody sees
-- across it. Every other place is given back as it is.
function Vale.solid(plan: any): any
	if not plan or not plan.vale then
		return plan
	end
	local copy = table.clone(plan)
	copy.walls = table.clone(plan.walls)
	for _, one in Jungle.gulf(plan.vale) do
		table.insert(copy.walls, one)
	end
	return copy
end

-- The ground: soft hills, flat where something long stands, and the gorge cut into it.
function Vale.height(seed: number, land: any, plan: any, flats: { any }): (number, number) -> number
	local v: Jungle.Vale = plan.vale
	table.insert(flats, { x = v.temple.x, z = v.temple.z, w = 82, d = 70, level = 0, soft = 16 })
	for _, nest in v.nests do
		table.insert(flats, { x = nest.x, z = nest.z, w = Jungle.Apart + 28, d = 20, soft = 12 })
	end
	table.insert(flats, { x = v.lane, z = 220, w = 18, d = 90, level = 0, soft = 10 })
	table.insert(flats, { x = 0, z = (Jungle.Pool.from + FAR + 14) / 2, w = 420, d = FAR + 14 - Jungle.Pool.from, level = 0, soft = 14 })
	table.insert(flats, flats[1])
	local hills = Ground.new(seed, land.ground, flats)
	local function height(x: number, z: number): number
		if z > Jungle.Pool.from - 1 and z < FAR then
			return hills(x, z) - Jungle.down(v, x, z)
		end
		return hills(x, z) + Jungle.ramp(v, x, z) -- the floor of the temple is part of its model, see earth in Maps/Outdoors
	end
	for _, nest in v.nests do
		nest.y = height(nest.x, nest.z)
	end
	for _, vine in v.vines do
		vine.y = if vine.deck then v.nests[vine.deck].y + Jungle.Up + 26 elseif vine.line then Jungle.Tied else height(vine.x, vine.z) + Jungle.Tied
	end
	-- From the waterfall to the pool. Behind the pool the water is calm.
	plan.current = { line = { { x = v.side * Jungle.Edge, z = Jungle.Middle }, { x = v.pool, z = Jungle.Middle } }, half = Jungle.Half - Jungle.Cliff, speed = Jungle.Flow, push = Jungle.Tow }
	plan.wading = function(x: number, z: number): boolean
		return Jungle.down(v, x, z) > Jungle.Deep - Jungle.Water + 0.2
	end
	return height
end

return Vale
