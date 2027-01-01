--!strict
-- Floors upstairs inside one building: that the steps can be walked from the door to every floor with room over the head, that what lies
-- up there can be reached, that nobody gets stuck, and that the plan of every castle, town and supermarket still works.
return function(Decks: any, Furniture: any, Field: any, Layout: any, Walker: any): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local inside, top, close, free, walk, reaches, CELL = Walker.inside, Walker.top, Walker.close, Walker.free, Walker.walk, Walker.reaches, Walker.CELL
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
		check(`{kind}: one flight for every floor`, steps(kind, table.move(solids, 1, Furniture.List[kind].shown or #solids, 1, {})) == #row.floors)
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
