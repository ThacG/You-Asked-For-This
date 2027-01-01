--!strict
-- The map of the jungle, over many seeds: what every one of them has to promise, whatever the dice say. from, to: the seeds of this run.
return function(run: any, server: any, Field: any, from: number, to: number)
	local passed, failed = 0, {}
	local function check(rule: string, pass: any)
		if pass then
			passed += 1
		elseif #failed < 20 then
			table.insert(failed, rule)
		end
	end
	local Jungle = require(run.Jungle)
	local Furniture = require(run.Furniture)
	local Maze = require(server.Backrooms.Maze)
	local Vale = require(server.Open.Vale)
	local of = Field.of("Jungle")
	local SIDE, tries, worst, lines = Maze.Side, 0, 0, 0
	local function near(a: any, b: any): number
		return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	end
	local function id(x: number, z: number): number
		return math.round(z / 2) * SIDE + math.round((x + 180) / 2) + 1
	end
	for seed = from, to do
		local plan = of.plan(seed)
		local v = plan.vale
		tries += plan.tries
		worst = math.max(worst, plan.tries)
		local function say(rule: string): string
			return `seed {seed}: {rule}`
		end

		-- The doors.
		local blocked = false
		for _, thing in plan.things do
			blocked = blocked or (math.abs(thing.x) < thing.w / 2 + 17 and thing.z - thing.d / 2 < 32) or (math.abs(thing.x) < thing.w / 2 + 10 and thing.z - thing.d / 2 < 60)
		end
		check(say("nothing stands in front of the capsule"), not blocked)
		check(say("the ground at the doors is level"), math.abs(plan.height(0, 4)) < 0.3 and math.abs(plan.height(9, 9)) < 0.5)
		for _, list in { v.plants, v.vines, v.trees } do
			for _, one in list do
				check(say("plants, vines and trees keep away from the doors"), one.x ^ 2 + one.z ^ 2 > 36 ^ 2)
			end
		end

		-- Ways over the gorge.
		local trunk, bridges = nil, 0
		for _, one in plan.crossings do
			if one.kind == "GorgeTrunk" then
				trunk = one
			else
				bridges += 1
				check(say("a bridge lies well away from the stone"), math.abs(one.x - v.lane) > 20)
			end
			for _, other in plan.crossings do
				check(say("the ways over the gorge lie apart"), one == other or math.abs(one.x - other.x) > 30)
			end
			check(say("a way over the gorge lies well away from the pool"), math.abs(one.x - v.pool) > one.w / 2 + Jungle.Pool.w / 2 + 3)
			check(say("both ends of it are level with the banks"), math.abs(plan.height(one.x, 142)) < 0.3 and math.abs(plan.height(one.x, 178)) < 0.3)
		end
		check(say("one trunk and two rope bridges"), trunk ~= nil and bridges == 2)
		check(say("the trunk is wide enough for everything that walks"), trunk.w >= 14)
		for _, thing in plan.things do
			check(say("the trunk is no thing, so nothing breaks it"), thing.kind ~= "GorgeTrunk")
			check(say("nothing stands in the gorge"), math.abs(thing.z - 160) >= 17 + thing.d / 2)
		end

		-- With both bridges gone: a person and the biggest hunter still get nearly everywhere, over the trunk.
		local alone = table.clone(plan)
		alone.walls = table.clone(plan.walls)
		local torn = { crossings = { trunk }, pool = v.pool }
		for _, wall in Jungle.gulf(torn :: any) do
			table.insert(alone.walls, wall)
		end
		for _, body in { 2, 7 } do
			local steps, all, reached = Maze.walk(alone, body), 0, 0
			for cell, solid in Maze.blocked(alone, body) do
				if not solid then
					all += 1
					reached += if steps[cell] then 1 else 0
				end
			end
			check(say(`body {body} gets everywhere over the trunk, {reached} of {all}`), reached >= all * (if body == 2 then 0.999 else 0.94))
			check(say(`body {body} gets in front of the temple`), steps[id(v.lane, 230)] ~= nil)
		end
		local foot = Maze.walk(alone, 2)
		check(say("the idol can be reached on foot"), foot[id(v.temple.x + 8, v.temple.z - 4)] ~= nil)
		local slim = Maze.walk(alone, 1) -- a niche is 5 studs wide, somebody fits and the grid of the planner is coarse
		for _, side in { -1, 1 } do
			for _, niche in Jungle.Niches do
				local z = v.temple.z - (niche.from + niche.to) / 2
				check(say(`the niches of the temple are open, {side} {niche.from}`), slim[id(v.temple.x + side * 10, z)] ~= nil)
				for t = 0, 6, 0.1 do
					check(say("and safe"), not Jungle.hit(v, t, v.temple.x + side * 8.5, z, niche.up, 2))
				end
			end
			for t = 0, 6, 0.1 do
				check(say("so are the bays of the hall"), not Jungle.hit(v, t, v.temple.x + side * 8.5, v.temple.z + Jungle.Stand.z, Jungle.Hall.up, 2))
			end
		end

		-- Out of the gorge.
		for _, way in { 1, -1 } do
			local list = {}
			for _, one in v.ladders do
				if one.way == way then
					table.insert(list, one.x)
				end
			end
			if way == 1 then
				table.insert(list, v.pool)
			end
			table.sort(list)
			check(say("no corner of the gorge is far from a way out"), list[1] < -180 + 62 and list[#list] > 180 - 62)
			for i = 2, #list do
				check(say("a way out at least every 60 studs"), list[i] - list[i - 1] <= 60)
			end
		end
		for _, one in v.ladders do
			for _, over in plan.crossings do
				check(say("no ladder ends under a bridge"), math.abs(one.x - over.x) > over.w / 2 + 2.5)
			end
			check(say("nor where the stone comes down"), one.way == 1 or math.abs(one.x - v.lane) > Jungle.Stone + 4)
			check(say("the top of a ladder is free"), foot[id(one.x, one.z - one.way * 8)] ~= nil)
			check(say("and its foot stands on the ground below"), math.abs(plan.height(one.x, one.z + one.way * 6) + Jungle.Deep) < 0.6)
		end
		local last = 0
		for z = 120, 150, 1 do -- the slope beside the pool is no wall
			local now = plan.height(v.pool, z)
			check(say("the slope of the pool can be walked"), math.abs(now - last) < 1.3)
			last = now
		end

		-- What floats comes to the pool.
		for x = -175, 175, 50 do
			local fx, fz, done = Jungle.float(v, x, 166, 45)
			check(say("what falls in reaches the pool"), done and math.abs(fx - v.pool) < 0.1 and math.abs(plan.height(fx, fz) + Jungle.Deep) < 1.5)
		end
		check(say("the pool is on the other side of the waterfall"), v.pool * v.side < 0)

		-- Where things lie.
		for name, list in { loot = plan.loot, hides = plan.hides, food = plan.food, start = { plan.chicken, plan.hunter } } do
			for _, spot in list do
				check(say(`{name} lies where anybody gets at it`), not Jungle.off(v, spot.x, spot.z) and (name == "start" or not Vale.rooted(plan, spot.x, spot.z, 1)) and foot[id(spot.x, spot.z)] ~= nil)
			end
		end
		check(say("there is enough to find"), #plan.loot >= 40)

		-- Vines, plants, platforms and parrots.
		check(say("at least 14 vines"), #v.vines >= 14)
		local over = 0
		for _, vine in v.vines do
			over += if vine.line then 1 else 0
			check(say("every vine hangs from a tree that stands"), plan.pieces[vine.tree].kind == "KapokTree" and near(plan.pieces[vine.tree], vine) < 26)
			local ground = plan.height(vine.x, vine.z)
			check(say("its end is within reach"), vine.line or vine.deck or math.abs(vine.y - Jungle.Hang - ground - 5) < 0.1)
			if not vine.line then
				for _, thing in plan.things do
					check(say("no vine hangs in something"), math.abs(thing.x - vine.x) > thing.w / 2 + 1 or math.abs(thing.z - vine.z) > thing.d / 2 + 1)
				end
			end
		end
		check(say("two vines over the gorge"), over == 2)
		lines += over / 2
		check(say("nine plants, twelve flocks, two nests"), #v.plants == 9 and #v.flocks == 12 and #v.nests == 2)
		for _, plant in v.plants do
			check(say("a plant stands where somebody walks"), foot[id(plant.x, plant.z)] ~= nil)
		end
		for _, nest in v.nests do
			for _, deck in nest.decks do
				check(say("a platform is level"), math.abs(plan.height(deck.x, deck.z) - nest.y) < 0.6)
				for _, thing in plan.things do
					if thing.kind ~= "KapokTree" then
						check(say("nothing is high enough to touch a platform"), thing.h < 17 or math.abs(thing.x - deck.x) > 9 + thing.w / 2 or math.abs(thing.z - deck.z) > 9 + thing.d / 2)
					end
				end
			end
		end

		-- The way of the stone.
		for t = 0, 9, 0.1 do
			local x, y, z, _, still = Jungle.roll(v, t)
			check(say("the stone never comes near the capsule"), z >= 165)
			if not still and z > 183 then -- it touches what is under it, and never sinks in
				local gap = math.huge
				for off = -6, 6, 0.1 do
					gap = math.min(gap, y - plan.height(x, z + off) - math.sqrt(math.max(0, 36 - off * off)))
				end
				check(say(`it rolls on the ground, {gap}`), math.abs(gap) < 0.25)
			end
			for _, thing in if z > 178 and z < 290 then plan.things else {} do
				check(say(`nothing is in its way, {thing.kind}`), math.abs(thing.x - x) > thing.w / 2 + 5.9 or math.abs(thing.z - z) > thing.d / 2 + 5.9)
			end
		end
		check(say("and comes to rest"), select(5, Jungle.roll(v, 9)))
		check(say("the numbers are those of the model"), Furniture.List.SlothTemple.d / 2 == Jungle.Front and Vale.Trees == 4)
		-- The floor somebody walks on in the temple is the top of its solid boxes, everywhere.
		for dx = -11.5, 11.5, 0.5 do
			for dz = -31.5, 26, 0.5 do
				local rules = Jungle.ramp(v, v.temple.x + dx, v.temple.z + dz)
				if seed == from and rules > 0 then
					local top, covered = 0, false
					for i, s in Furniture.List.SlothTemple.solids :: any do
						local tilt = math.rad(s[7] or 0)
						local z = -dz -- its mouth looks at the capsule
						if math.abs(dx - s[1]) <= s[4] / 2 and math.abs(z - s[3]) <= s[6] / 2 * math.cos(tilt) + s[5] / 2 * math.sin(tilt) then
							local high = if s[7] then s[2] + s[5] / 2 / math.cos(tilt) - (z - s[3]) * math.tan(tilt) else s[2] + s[5] / 2
							if table.find(Furniture.List.SlothTemple.floor :: any, i) then
								top = math.max(top, math.min(high, 10.4))
							elseif s[2] - s[5] / 2 < rules + 5 then
								covered = true -- a wall
							end
						end
					end
					check(`the floor of the temple at {dx} {dz} is {top}, not {rules}`, covered or math.abs(top - rules) < 0.3)
				end
			end
		end
		check(say("the clock fits"), plan.seconds >= 200)
	end
	return `{passed + #failed} checks, {#failed} failed. Seeds {from} to {to}, {math.round(tries / (to - from + 1) * 10) / 10} tries each, at most {worst}` .. (if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else "")
end
