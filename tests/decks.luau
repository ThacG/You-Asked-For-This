--!strict
-- Floors upstairs inside one building: that the steps can be walked from the door to every floor with room over the head, that what lies
-- up there can be reached, that nobody gets stuck, and that the plan of every castle, town and supermarket still works.
return function(Decks: any, Furniture: any, Field: any, Layout: any): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local CELL, STEP, RADIUS, TALL = 0.5, 1.1, 0.95, 7

	-- Is this point inside a box? Boxes tilt around X or around Z.
	local function inside(solid: { number }, x: number, y: number, z: number): boolean
		local dx, dy, dz = x - solid[1], y - solid[2], z - solid[3]
		local a, b = math.rad(solid[7] or 0), math.rad(solid[8] or 0)
		dy, dz = dy * math.cos(a) + dz * math.sin(a), dz * math.cos(a) - dy * math.sin(a)
		dx, dy = dx * math.cos(b) + dy * math.sin(b), dy * math.cos(b) - dx * math.sin(b)
		return math.abs(dx) < solid[4] / 2 - 0.01 and math.abs(dy) < solid[5] / 2 - 0.01 and math.abs(dz) < solid[6] / 2 - 0.01
	end
	-- How high the top of a box is here, or nil beside it.
	local function top(solid: { number }, x: number, z: number): number?
		local a, b = math.rad(solid[7] or 0), math.rad(solid[8] or 0)
		local half = solid[5] / 2
		if a ~= 0 then -- turned around X, the far end along Z goes down
			local s = (z - solid[3] - half * math.sin(a)) / math.cos(a)
			return if math.abs(s) <= solid[6] / 2 + 0.05 and math.abs(x - solid[1]) <= solid[4] / 2 then solid[2] - s * math.sin(a) + half * math.cos(a) else nil
		elseif b ~= 0 then
			local s = (x - solid[1] + half * math.sin(b)) / math.cos(b)
			return if math.abs(s) <= solid[4] / 2 + 0.05 and math.abs(z - solid[3]) <= solid[6] / 2 then solid[2] + s * math.sin(b) + half * math.cos(b) else nil
		end
		return if math.abs(x - solid[1]) <= solid[4] / 2 and math.abs(z - solid[3]) <= solid[6] / 2 then solid[2] + half else nil
	end
	-- Boxes whose surroundings do not reach this column are left out, so whole maps can be walked quickly.
	local function close(solids: { { number } }, x: number, z: number): { { number } }
		local list = {}
		for _, solid in solids do
			local tall = if solid[7] or solid[8] then solid[5] / 2 else 0
			if math.abs(x - solid[1]) < solid[4] / 2 + tall + RADIUS + 0.1 and math.abs(z - solid[3]) < solid[6] / 2 + tall + RADIUS + 0.1 then
				table.insert(list, solid)
			end
		end
		return list
	end
	local function free(solids: { { number } }, x: number, y: number, z: number, tall: number): boolean
		for _, solid in solids do
			if not (solid[7] or solid[8]) and (solid[2] + solid[5] / 2 < y + 1.4 or solid[2] - solid[5] / 2 > y + tall) then
				continue
			end
			for _, off in { { 0, 0 }, { RADIUS, 0 }, { -RADIUS, 0 }, { 0, RADIUS }, { 0, -RADIUS } } do
				for up = 1.4, tall, 0.4 do
					if inside(solid, x + off[1], y + up, z + off[2]) then
						return false
					end
				end
			end
		end
		return true
	end

	type Node = { x: number, y: number, z: number }
	-- Everywhere somebody can walk to from here, without a jump.
	local function walk(solids: { { number } }, x: number, z: number, box: { number }): { [string]: Node }
		local found: { [string]: Node }, queue = {}, { { x = x, y = 0, z = z } } :: { Node }
		local cache: { [string]: { number } } = {}
		local function floors(px: number, pz: number): { number }
			local id = `{px},{pz}`
			if not cache[id] then
				local list, good, here = { 0 }, {}, close(solids, px, pz)
				for _, solid in here do
					local y = top(solid, px, pz)
					if y and y > 0 then
						table.insert(list, y)
					end
				end
				for _, y in list do
					if free(here, px, y, pz, TALL) then
						table.insert(good, y)
					end
				end
				cache[id] = good
			end
			return cache[id]
		end
		local head = 1
		while head <= #queue do
			local at = queue[head]
			head += 1
			for _, way in { { CELL, 0 }, { -CELL, 0 }, { 0, CELL }, { 0, -CELL } } do
				local px, pz = at.x + way[1], at.z + way[2]
				if px < box[1] or px > box[2] or pz < box[3] or pz > box[4] then
					continue
				end
				for _, y in floors(px, pz) do
					local id = `{px},{pz},{math.round(y * 2)}`
					if math.abs(y - at.y) <= STEP and not found[id] then
						found[id] = { x = px, y = y, z = pz }
						table.insert(queue, found[id])
					end
				end
			end
		end
		return found
	end
	local function reaches(found: { [string]: Node }, x: number, y: number, z: number, near: number): boolean
		for _, node in found do
			if math.abs(node.y - y) < 0.7 and (node.x - x) ^ 2 + (node.z - z) ^ 2 < near * near then
				return true
			end
		end
		return false
	end
	local function steps(name: string, solids: { { number } }): number
		local count = 0
		for _, solid in solids do
			local a, b = math.abs(solid[7] or 0), math.abs(solid[8] or 0)
			if a + b > 0 then
				count += 1
				check(`{name}: steps no steeper than 45 degrees`, a + b <= 45)
				check(`{name}: steps are 5 wide`, (if a > 0 then solid[4] else solid[6]) >= 5)
			end
		end
		return count
	end

	-- The three buildings with their solids, each on its own.
	local DOORS = { Keep = { 0, 24 }, Diner = { 7.5, 11 }, LaunderetteHouse = { 0, 11 } }
	local FLOORS = { Keep = 3, Diner = 2, LaunderetteHouse = 2 }
	local ROOM = { Keep = { -21, 21, -18, 14 }, Diner = { -14, 14, -9, 6 }, LaunderetteHouse = { -15, 15, -9, 5 } }
	for kind in DOORS do -- not the lookout of the zoo yet, whose stairs are narrower. Nobody has walked those by test
		local row = Decks.Rows[kind]
		local solids = Furniture.List[kind].solids
		local found = walk(solids, DOORS[kind][1], DOORS[kind][2], { -27, 27, -27, 27 })
		check(`{kind}: {FLOORS[kind]} floors`, #row.floors + 1 == FLOORS[kind])
		check(`{kind}: one flight for every floor`, steps(kind, solids) == #row.floors)
		for i, floor in row.floors do
			local nodes, wide = 0, (floor.x2 - floor.x1) * (floor.z2 - floor.z1) / CELL ^ 2
			for _, node in found do
				nodes += if math.abs(node.y - floor.y) < 0.6 then 1 else 0
			end
			check(`{kind}: floor {i + 1} can be walked on`, nodes > wide * 0.35)
		end
		for i, spot in row.loot do
			local y, held = row.floors[spot[3]].y, false
			for _, solid in solids do
				held = held or math.abs((top(solid, spot[1], spot[2]) or 0) - y) < 0.05
			end
			check(`{kind}: loot {i} lies on its floor`, held)
			check(`{kind}: loot {i} can be reached`, reaches(found, spot[1], y, spot[2], 1.2))
		end
		local room = ROOM[kind]
		for x = room[1], room[2] do -- room to stand on the ground, but no way there
			for z = room[3], room[4] do
				check(`{kind}: nowhere to get stuck`, not free(close(solids, x, z), x, 0.3, z, 5.5) or reaches(found, x, 0.3, z, 1.6))
			end
		end
	end

	-- The loft of the supermarket, with the wall of the shop behind it.
	do
		local solids = { { 0, 8, -0.5, 80, 16, 1 } } :: { { number } }
		for _, list in { Decks.Loft.solids, Decks.Loft.flight } do
			for _, solid in list do
				table.insert(solids, solid)
			end
		end
		local found = walk(solids, -18, 3, { -22, 22, 0, 20 })
		check("Loft: one flight", steps("Loft", solids) == 1)
		for i, spot in Decks.Loft.loot do
			check(`Loft: loot {i} can be reached`, reaches(found, spot[1], Decks.Loft.top, spot[2], 1.2))
		end
		check("Loft: nobody jumps from it over the walls of the shop", Decks.Loft.top + 7.2 < 15.9)
	end

	-- Whole maps.
	local SEEDS, lofts, upper = 40, 0, 0
	for id, kinds in { Castle = { "Keep" }, City = { "Diner", "LaunderetteHouse" } } do
		local field = Field.of(id)
		for seed = 1, SEEDS do
			local plan = field.plan(seed)
			local before = #plan.loot
			Decks.clear(plan)
			check(`{id}: most loot stays`, #plan.loot >= before * 0.9)
			local seen: { [string]: boolean } = {}
			for _, at in Decks.places(plan) do
				seen[at.kind] = true
				local x, z = Decks.into(at, Decks.out(at, 3, -7))
				check("there and back again", math.abs(x - 3) < 0.001 and math.abs(z + 7) < 0.001)
				local frontX, frontZ = Decks.out(at, 0, 10)
				for _, home in plan.homes do
					if home.x == at.x and home.z == at.z then
						check(`{id}: the door looks out`, (frontX - at.x) * home.outX + (frontZ - at.z) * home.outZ > 9.9)
					end
				end
			end
			for _, kind in kinds do
				check(`{id}: there is a {kind}`, seen[kind] == true)
			end
			for _, at in Decks.upper(plan) do
				upper += 1
				local ground = plan.height(at.X, at.Z)
				local level = Decks.level(plan, at.X, at.Z, ground + at.Y + 2) or 0
				check(`{id}: loot lies on a floor upstairs`, math.abs(level - (ground + at.Y - 1.1)) < 0.05)
				check(`{id}: nobody on the ground is upstairs`, Decks.level(plan, at.X, at.Z, ground + 3) == nil)
				check(`{id}: higher is worth more`, Decks.worth(at) > 1)
			end
		end
	end
	check("the ground is worth what it was", Decks.worth(Vector3.new(0, 1.1, 0)) == 1)
	local SHOPS = 120
	for seed = 1, SHOPS do
		local plan = Layout.plan(seed)
		local things, walls = #plan.things, #plan.walls
		local loft = Decks.loft(plan, Layout, seed)
		if not loft then
			check("a shop without a loft is as it was", #plan.things == things)
			continue
		end
		lofts += 1
		check("two things more and the same walls", #plan.things == things + 2 and #plan.walls == walls)
		check("it stands in the warehouse", plan.rooms[loft.room].kind == "Warehouse")
		check("its things are the right ones", plan.things[loft.things[1]].kind == "Loft" and plan.things[loft.things[2]].kind == "LoftStairs")
		local foot = Layout.walk(plan, Layout.Body.Player)
		local function near(x: number, z: number): boolean
			return foot[math.round(z / Layout.Step) * Layout.Side + math.round((x + Layout.Half) / Layout.Step) + 1] ~= nil
		end
		check("its steps can be reached", near(Decks.fromLoft(loft, Decks.Loft.from - 3, 3)))
		for _, spots in { plan.loot, plan.food, plan.hides, { plan.chicken } } do
			for _, spot in spots do
				check("everything can still be reached", near(spot.x, spot.z))
			end
		end
		for _, at in Decks.loftLoot(loft) do
			local x, z = Decks.inLoft(loft, at.X, at.Z)
			check("loot lies in the office", x > -1.6 and x < 13.6 and z > 0.3 and z < 10.6)
			check("the loft knows its floor", Decks.level(plan, at.X, at.Z, at.Y + 2) == Decks.Loft.top)
		end
	end
	check(`nearly every shop has a loft, not {lofts} of {SHOPS}`, lofts >= SHOPS * 0.9)

	local list = {}
	for rule, count in failed do
		table.insert(list, `{rule} ({count})`)
	end
	table.sort(list)
	assert(#list == 0, "\n" .. table.concat(list, "\n"))
	return `{checks} checks, {lofts} of {SHOPS} shops with a loft, {upper} places for loot upstairs in {SEEDS} castles and towns`
end
