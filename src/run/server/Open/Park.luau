--!strict
-- The zoo has a shape with room for chance: the entrance at the capsule, the aviary in the middle, ten yards of the same size around it and
-- the track of the little train around everything. The seed decides which side the land leans to, which animal lives where, where the kitchen
-- and the treasure are, where every gate is and which way the train goes. Field calls lay instead of laying zones, fixed for everything that
-- belongs to the plan, settle once the loot is laid, and height at the end. The numbers are in shared/Zoo.
local Run = game:GetService("ReplicatedStorage").Run
local Zoo = require(Run.Zoo)
local Ground = require(script.Parent.Ground)

local Park = {}

local CELL, HALF = 40, 180
Park.Near, Park.Far, Park.Side, Park.Round = 50, 306, 146, 16 -- where the track runs
Park.Rows = { 82, 146, 210, 274 } -- the middles of the yards on both sides: 48 wide with 16 between them
Park.Gate = 36 -- z of the entrance

-- The rooms, and where everything is. There are no safe buildings: every enclosure has a staff door that hunters do not fit through.
function Park.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local first = nil
	for c = 1, 9 do
		if board.at[key(c, 2)] == false then
			first = first or c
		end
	end
	if not first then
		return nil
	end
	local middle = (first - 1 + land.wide / 2) * CELL - HALF
	put(board, "Entrance", 4, 1, 3, 1, true)
	local row = random:NextInteger(4, 5)
	put(board, land.landmark, first + land.wide / 2 - 1, row, 2, 2, true)
	for r = 1, land.deep do
		for c = first, first + land.wide - 1 do
			if board.at[key(c, r)] == false then
				local u = math.abs((c - 0.5) * CELL - HALF - middle)
				put(board, if u < 80 and r <= 6 then "Plaza" else land.rest, c, r, 1, 1, true)
			end
		end
	end
	for _, room in board.rooms do
		room.full = true -- walls and the track run right through the squares
	end

	local aviary = { x = middle, z = row * CELL }
	local slots: { Zoo.Yard } = {}
	for _, side in { -1, 1 } do
		for _, z in Park.Rows do
			table.insert(slots, { kind = "", x = middle + side * 115, z = z, outX = -side, outZ = 0, off = 0, side = 1 })
		end
	end
	for _, side in { -1, 1 } do
		table.insert(slots, { kind = "", x = middle + side * 32, z = 276, outX = 0, outZ = -1, off = 0, side = 1 })
	end
	-- The treasure is far away, the kitchen is near.
	local far, near = { 3, 4, 7, 8, 9, 10 }, { 1, 2, 5, 6 }
	local vault, kitchen = far[random:NextInteger(1, #far)], near[random:NextInteger(1, #near)]
	local animals = table.clone(Zoo.Kinds)
	random:Shuffle(animals)
	local next_ = 1
	for i, yard in slots do
		yard.off, yard.side = random:NextInteger(-1, 1) * 8, random:NextInteger(0, 1) * 2 - 1
		if i == vault then
			yard.kind = "Vault"
		elseif i == kitchen then
			yard.kind, yard.off = "Kitchen", 0
		else
			yard.kind = animals[next_]
			next_ += 1
		end
		if yard.kind == "Giraffes" then -- the open side of the lookout looks at them
			yard.side = 1
		elseif yard.kind == "Lion" and yard.off * yard.side < 0 then -- he never sleeps in his own gate
			yard.side = -yard.side
		end
		if i ~= vault then
			yard.door = (random:NextInteger(0, 1) * 2 - 1) * 4
		end
	end
	local shifts = {}
	for i, yard in slots do
		if i ~= kitchen then
			table.insert(shifts, { wall = Zoo.gate(yard), link = 0 })
			yard.shift = #shifts
		end
	end

	local way = random:NextInteger(0, 1) * 2 - 1
	local track: Zoo.Ring = { x = middle, half = Park.Side, near = Park.Near, far = Park.Far, round = Park.Round, way = way }
	local park: Zoo.Park = {
		middle = middle, aviary = aviary, yards = slots, vault = vault, kitchen = kitchen, track = track,
		halt = -middle * way + 12 + Zoo.long(), crossings = {}, sprinklers = {}, doors = {},
		march = { x = middle, half = 84, near = 74, far = 243, round = 10, way = random:NextInteger(0, 1) * 2 - 1 },
	}
	-- Where people cross the track: in front of the capsule, and between the yards.
	local function cross(x: number, z: number)
		local s = Zoo.nearest(track, x, z)
		table.insert(park.crossings, { x = x, z = z, s = s })
	end
	cross(0, Park.Near)
	for i = 2, #Park.Rows do
		for _, side in { -1, 1 } do
			cross(middle + side * Park.Side, (Park.Rows[i] + Park.Rows[i - 1]) / 2)
		end
	end
	cross(middle, Park.Far)
	board.zoo, board.zooShifts = park, shifts
	return {}
end

-- Everything that belongs to the plan. add: puts a piece down without asking. doors: where nothing else may stand.
function Park.fixed(random: any, board: any, add: (string, number, number, number, number) -> (), doors: { any }, key: (number, number) -> number)
	local park: Zoo.Park = board.zoo
	local function room(x: number, z: number): number
		local there = board.at[key(math.floor((x + HALF) / CELL) + 1, math.clamp(math.floor(z / CELL) + 1, 1, 8))]
		return if there then there.id else 1
	end
	local function free(x: number, z: number, w: number, d: number)
		table.insert(doors, { x = x, z = z, w = w, d = d })
		table.insert(park.doors, { x = x, z = z, w = w, d = d })
	end

	add("ZooGate", 0, Park.Gate, math.pi, 1)
	for _, side in { -1, 1 } do
		add("StoneElephant", side * 20, Park.Gate, math.pi, 1)
	end
	local till = random:NextInteger(0, 1) * 2 - 1
	add("ZooBooth", till * 38, 30, math.pi, room(till * 38, 30))
	add("ZooAviary", park.aviary.x, park.aviary.z, math.pi, 2)
	free(park.aviary.x, park.aviary.z, 64, 64)
	free(park.aviary.x, park.aviary.z, 96, 18) -- its four openings
	free(park.aviary.x, park.aviary.z, 18, 96)

	for _, yard in park.yards do
		local angle = Zoo.turn(yard)
		for _, one in Zoo.walls(yard) do
			local x, z = Zoo.spot(yard, one[2], one[3])
			add(one[1], x, z, angle + (if one[4] then math.pi / 2 else 0), room(x, z))
		end
		for _, one in Zoo.Stands[yard.kind] do
			local x, z = Zoo.spot(yard, one[2], one[3])
			add(one[1], x, z, angle, room(x, z))
		end
		local box, gate = Zoo.box(yard), Zoo.gate(yard)
		free(box.x, box.z, box.w, box.d)
		free(gate.x + yard.outX * 12, gate.z + yard.outZ * 12, if yard.outX ~= 0 then 24 else 44, if yard.outX ~= 0 then 44 else 24)
	end

	-- The track, the way of the penguins and the gaps between the yards.
	local track, march = park.track, park.march
	for ring, wide in { [track] = 20, [march] = 10 } :: { [Zoo.Ring]: number } do
		for _, z in { ring.near, ring.far } do
			free(ring.x, z, ring.half * 2 + wide, wide)
		end
		for _, side in { -1, 1 } do
			free(ring.x + side * ring.half, (ring.near + ring.far) / 2, wide, ring.far - ring.near + wide)
		end
	end
	for i = 2, #Park.Rows do
		for _, side in { -1, 1 } do
			free(park.middle + side * 120, (Park.Rows[i] + Park.Rows[i - 1]) / 2, 70, 16)
		end
	end
	free(park.middle, 276, 16, 62)

	-- Three sprinklers on the lawn of the plaza.
	for _ = 1, 200 do
		if #park.sprinklers == 3 then
			break
		end
		local x, z = park.middle + random:NextNumber(-66, 66), random:NextNumber(86, 226)
		local fine = math.abs(x) > 16 and ((x - park.aviary.x) ^ 2 + (z - park.aviary.z) ^ 2 > 44 ^ 2)
		for _, other in park.sprinklers do
			fine = fine and (other.x - x) ^ 2 + (other.z - z) ^ 2 > 40 ^ 2
		end
		if fine then
			table.insert(park.sprinklers, { x = x, z = z })
		end
	end
end

-- May something lie here that only looks nice, or that nobody should trip over in a gate?
function Park.clear(park: Zoo.Park, box: any): boolean
	for _, door in park.doors do
		if math.abs(box.x - door.x) < (box.w + door.w) / 2 and math.abs(box.z - door.z) < (box.d + door.d) / 2 then
			return false
		end
	end
	return true
end

-- Takes away what would lie where nobody gets at it. Says what is wrong, if anything is.
function Park.settle(plan: any): string?
	local park: Zoo.Park = plan.zoo
	local function bad(x: number, z: number): boolean
		return Zoo.off(park, x, z, 1)
	end
	if bad(plan.chicken.x, plan.chicken.z) then
		return "a start behind the treasure gate or on the track"
	end
	for _, yard in park.yards do
		local box = Zoo.box(yard)
		if math.abs(plan.hunter.x - box.x) < box.w / 2 and math.abs(plan.hunter.z - box.z) < box.d / 2 then
			return "a hunter that begins in an enclosure"
		end
	end
	for _, spots in { plan.loot, plan.hides, plan.food } do
		for i = #spots, 1, -1 do
			if bad(spots[i].x, spots[i].z) then
				table.remove(spots, i)
			end
		end
	end
	return if #plan.hides < 6 or #plan.food < 4 then "too few hiding places or meals" else nil
end

-- The same plan with the gate of the treasure shut, for whoever works out ways before the contract begins.
function Park.solid(plan: any): any
	if not plan or not plan.zoo then
		return plan
	end
	local copy = table.clone(plan)
	copy.walls = table.clone(plan.walls)
	table.insert(copy.walls, plan.shifts[plan.zoo.yards[plan.zoo.vault].shift].wall)
	return copy
end

-- The ground: lawns with a little swing, level wherever something is built, rolls or marches.
function Park.height(seed: number, land: any, plan: any, flats: { any }): (number, number) -> number
	local park: Zoo.Park = plan.zoo
	local function flat(x: number, z: number, w: number, d: number, soft: number)
		table.insert(flats, { x = x, z = z, w = w, d = d, level = 0, soft = soft })
	end
	table.clear(flats)
	local track, march = park.track, park.march
	for _, side in { -1, 1 } do -- from the track to the gates of the yards, with the march in front of them
		flat(park.middle + side * 120, 180, 88, 400, 10)
	end
	for _, z in { { 25, 104 }, { 283, 96 } } do -- the entrance with the track, and the yards at the back
		flat(park.middle, z[1], 400, z[2], 10)
	end
	flat(park.middle, march.near, track.half * 2, 14, 8)
	flat(park.aviary.x, park.aviary.z, 70, 70, 10)
	return Ground.new(seed, land.ground, flats)
end

return Park
