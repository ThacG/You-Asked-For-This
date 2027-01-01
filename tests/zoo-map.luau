--!strict
-- The map of the zoo, over many seeds: what every one of them has to promise, whatever the dice say. from, to: the seeds of this run.
return function(run: any, server: any, Field: any, from: number, to: number): string
	local passed, failed = 0, {}
	local function check(rule: string, pass: any)
		if pass then
			passed += 1
		elseif #failed < 20 and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local Zoo = require(run.Zoo)
	local Furniture = require(run.Furniture)
	local Smash = require(server.Smash)
	local Maze = require(server.Backrooms.Maze)
	local Park = require(server.Open.Park)
	local of = Field.of("Zoo")
	local SIDE, tries, worst = Maze.Side, 0, 0
	local function id(x: number, z: number): number
		return math.round(z / 2) * SIDE + math.round((x + 180) / 2) + 1
	end
	local function close(steps: { [number]: number }, x: number, z: number, far: number): boolean -- does somebody get this close?
		for dx = -far, far, 2 do
			for dz = -far, far, 2 do
				if dx * dx + dz * dz <= far * far and steps[id(x + dx, z + dz)] then
					return true
				end
			end
		end
		return false
	end
	local places: { [string]: { [number]: boolean } } = {} -- where each animal has lived
	for seed = from, to do
		local plan = of.plan(seed)
		local park = plan.zoo
		tries += plan.tries
		worst = math.max(worst, plan.tries)
		local function say(rule: string): string
			return `seed {seed}: {rule}`
		end

		-- The doors of the capsule and the entrance.
		for _, thing in plan.things do
			check(say(`{thing.kind} stands in front of the capsule`), not (math.abs(thing.x) < thing.w / 2 + 10 and thing.z - thing.d / 2 < 60) and not (math.abs(thing.x) < thing.w / 2 + 17 and thing.z - thing.d / 2 < 32))
			check(say(`{thing.kind} stands on the track`), (function()
				for _, x in { thing.x - thing.w / 2, thing.x, thing.x + thing.w / 2 } do
					for _, z in { thing.z - thing.d / 2, thing.z, thing.z + thing.d / 2 } do
						local _, far = Zoo.nearest(park.track, x, z)
						if far < 4.5 then
							return false
						end
					end
				end
				return true
			end)())
		end

		-- Nothing stands in anything else.
		for i, a in plan.things do
			for k = i + 1, #plan.things do
				local b = plan.things[k]
				if a.piece ~= b.piece and math.abs(a.x - b.x) < (a.w + b.w) / 2 - 0.05 and math.abs(a.z - b.z) < (a.d + b.d) / 2 - 0.05 then
					check(say(`{a.kind} stands in {b.kind}`), false)
				end
			end
		end

		-- Ten yards, every animal once, and each gate is one of the walls that move.
		local seen = {}
		for i, yard in park.yards do
			check(say(`{yard.kind} only once`), not seen[yard.kind])
			seen[yard.kind] = i
			places[yard.kind] = places[yard.kind] or {}
			places[yard.kind][i] = true
			check(say("a gate for everybody but the kitchen"), (yard.shift ~= nil) == (yard.kind ~= "Kitchen"))
			check(say("a staff door for everybody but the treasure"), (yard.door ~= nil) == (yard.kind ~= "Vault"))
			local u, v = Zoo.locally(yard, Zoo.spot(yard, 7, 13))
			check(say("there and back"), math.abs(u - 7) < 1e-6 and math.abs(v - 13) < 1e-6)
		end
		check(say("eight animals, a kitchen and a treasure"), #park.yards == 10 and seen.Kitchen and seen.Vault)
		check(say("nine gates"), #plan.shifts == 9)

		-- Ways. Open: a person and a hunter of normal size get to everything. foot: with the gate of the treasure shut.
		local foot, steps, hunter = Maze.walk(Park.solid(plan), 2), Maze.walk(plan, 2), Maze.walk(plan, 7)
		for body, list in { [2] = steps, [7] = hunter } :: { [number]: any } do
			local all, reached = 0, 0
			for cell, solid in Maze.blocked(plan, body) do
				if not solid then
					all += 1
					reached += if list[cell] then 1 else 0
				end
			end
			check(say(`body {body} gets everywhere: {reached} of {all}`), reached >= all * (if body == 2 then 0.9999 else 0.95))
		end
		for i, yard in park.yards do
			local x, z = Zoo.spot(yard, yard.off * yard.side, 7)
			check(say(`a person gets into {yard.kind}`), steps[id(x, z)] ~= nil)
			check(say(`and a hunter, {yard.kind}`), hunter[id(x, z)] ~= nil or hunter[id(x + yard.outX, z + yard.outZ)] ~= nil or close(hunter, x, z, 3))
			x, z = Zoo.spot(yard, yard.off * yard.side, -5)
			check(say(`and to its lever, {yard.kind}`), close(foot, x, z, 3))
			check(say(`on level ground, {yard.kind}`), math.abs(plan.height(x, z)) < 0.2 and math.abs(plan.height(yard.x, yard.z)) < 0.2)
			if i == park.vault then
				check(say("nobody gets at the treasure while its gate is shut"), not close(foot, yard.x, yard.z, 18))
			end
		end
		-- With every gate shut nobody is locked in, and no hunter gets out.
		local shut = table.clone(plan)
		shut.walls = table.clone(plan.walls)
		for _, shift in plan.shifts do
			table.insert(shut.walls, shift.wall)
		end
		local out, caged = Maze.walk(shut, 2), Maze.walk(shut, 6)
		for _, yard in park.yards do
			for u = -18, 18, 6 do
				for v = 6, 38, 4 do
					local x, z = Zoo.spot(yard, u, v)
					local at = id(x, z)
					if yard.kind ~= "Vault" and steps[at] then
						check(say(`nobody is locked in with {yard.kind}`), out[at] ~= nil)
					end
					if yard.shift then
						check(say(`no hunter leaves {yard.kind}`), caged[at] == nil)
					end
				end
			end
		end
		-- Inside each of them.
		local function at(kind: string, u: number, v: number): (number, number)
			return Zoo.spot(park.yards[seen[kind]], u, v)
		end
		for _, bin in Zoo.Bins do
			local x, z = at("Kitchen", bin[2], bin[3] - 4)
			check(say("every bucket can be reached"), close(foot, x, z, 2))
		end
		for name, spot in { Hippo = { 0, Zoo.Mouth.v - 8 }, Giraffes = { Zoo.Head.from[1], Zoo.Head.from[2] }, Flamingos = { 0, 24 }, Reptiles = { 0, 32 }, Monkeys = { Zoo.Tyre.u, Zoo.Tyre.v }, Meerkats = { 0, 12 }, Penguins = { Zoo.Pool.u, Zoo.Pool.v }, Lion = { 6, 10 } } do
			local x, z = at(name, spot[1], spot[2])
			check(say(`{name}: the spot that matters can be reached`), close(foot, x, z, 2))
		end
		local gx, gz = at("Vault", Zoo.Plinth[1], Zoo.Plinth[2])
		check(say("the golden giraffe can be reached once its gate is open"), close(steps, gx, gz, 4))
		check(say("nothing is hidden behind it or on the track"), Zoo.off(park, gx, gz) and Zoo.off(park, 0, Park.Near) and not Zoo.off(park, 0, 20))

		-- The aviary: in the middle of its room, which comes second, and open on four sides.
		check(say("the landmark is the second room"), plan.rooms[2].kind == "Aviary" and plan.rooms[2].box.x == park.aviary.x and plan.rooms[2].box.z == park.aviary.z)
		for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			check(say("a hunter gets through every opening of the aviary"), hunter[id(park.aviary.x + way[1] * 30, park.aviary.z + way[2] * 30)] ~= nil)
		end
		check(say("and around the tree"), hunter[id(park.aviary.x + 14, park.aviary.z + 14)] ~= nil)

		-- The train and the march.
		for s = 0, Zoo.length(park.track), 4 do
			local x, z, dx, dz = Zoo.along(park.track, s)
			check(say("the track lies on the land and level"), x > park.middle - 156 and x < park.middle + 156 and z > 44 and z < 314 and math.abs(plan.height(x, z)) < 0.1)
			check(say("and has a direction"), math.abs(dx * dx + dz * dz - 1) < 1e-6)
			check(say("nobody is trapped on it"), steps[id(x, z)] ~= nil)
		end
		for s = 0, Zoo.length(park.march), 4 do
			local x, z = Zoo.along(park.march, s)
			check(say("the penguins walk over free ground"), steps[id(x, z)] ~= nil and hunter[id(x, z)] ~= nil and math.abs(plan.height(x, z)) < 0.2)
			check(say("and through no enclosure"), not (function()
				for _, yard in park.yards do
					if Zoo.inside(yard, x, z, -3) then
						return true
					end
				end
				return false
			end)())
		end
		for i, one in park.crossings do
			local x, z = Zoo.along(park.track, one.s)
			check(say(`crossing {i} is on the track`), (x - one.x) ^ 2 + (z - one.z) ^ 2 < 9)
			check(say(`crossing {i} can be walked over`), foot[id(one.x, one.z)] ~= nil)
		end
		check(say("the train does not wait in the way"), (function()
			for back = 0, Zoo.long(), 2 do
				if math.abs((Zoo.along(park.track, park.halt - back))) < 11 then
					return false
				end
			end
			return true
		end)())
		check(say("three sprinklers"), #park.sprinklers == 3)

		-- Where things lie.
		for name, list in { loot = plan.loot, hides = plan.hides, food = plan.food, start = { plan.chicken, plan.hunter } } do
			for _, spot in list do
				check(say(`{name} lies where anybody gets at it`), not Zoo.off(park, spot.x, spot.z) and foot[id(spot.x, spot.z)] ~= nil)
			end
		end
		check(say(`there is enough to find: {#plan.loot}`), #plan.loot >= 40)
		check(say("the time fits"), plan.seconds >= 240 and plan.seconds <= 360)

		-- Slopes.
		local steep = 0
		for x = park.middle - 156, park.middle + 156, 6 do
			for z = 2, 316, 6 do
				steep = math.max(steep, math.abs(plan.height(x + 2, z) - plan.height(x, z)) / 2, math.abs(plan.height(x, z + 2) - plan.height(x, z)) / 2)
			end
		end
		check(say(`every slope is easy to walk: {steep}`), steep < 0.5)
	end
	for _, kind in { "Hippo", "ZooGiraffe", "SleepingLion" } do
		check(`{kind} is never hurt`, Smash.Never[kind])
	end
	for _, kind in { "ZooWall", "ZooWallHalf", "ZooStaffDoor", "ZooAviary", "LionCave", "MonkeyHut", "ZooBooth", "ZooGate", "StoneElephant" } do
		check(`{kind} can break`, not Smash.Never[kind] and Smash.need(kind) <= 4 and Furniture.List[kind] ~= nil)
	end
	if to - from >= 50 then
		for _, kind in Zoo.Kinds do
			local count = 0
			for _ in places[kind] do
				count += 1
			end
			check(`{kind} has lived in {count} different yards`, count >= 7)
		end
	end
	print(`{to - from + 1} zoos, {tries} tries, at most {worst} for one`)
	return if #failed == 0 then `PASS zoo-map ({passed} checks)` else `{#failed} failed. FAILED {table.concat(failed, "; ")}`
end
