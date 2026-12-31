--!strict
-- The company "attention tests": where they lie in every place, that the crew meets as many as the number of the place says, that a
-- free way stays, and how the numbers rise.
return function(run: any, server: any, layouts: (string) -> any): string
	local Traps, Difficulty = require(run.Traps), require(run.Difficulty)
	local TrapPlan, Grid, DepthMap, Giant = require(server.TrapPlan), require(server.Creatures.Grid), require(server.DepthMap), require(server.Creatures.Giant)
	local Contract = require(server.Parent.Parent.shared.Contract)
	local failed: { string } = {}
	local checks = 0
	local function check(ok: any, what: string)
		checks += 1
		if not ok then
			table.insert(failed, what)
		end
	end

	-- The numbers.
	local before = 0
	for difficulty = 1, 10 do
		local meets = Traps.meets(difficulty)
		check(meets >= before, `fewer traps at {difficulty}`)
		before = meets
		for _, kind in Traps.kinds(difficulty) do
			check(difficulty >= Traps.From[kind], `{kind} at {difficulty}`)
		end
		check((#Traps.kinds(difficulty) == 0) == (difficulty < 4), `no kinds at {difficulty}`)
		check((Traps.every(difficulty) ~= nil) == (difficulty >= 8), `parcels at {difficulty}`)
	end
	check(Traps.meets(3) == 0 and Traps.meets(4) == 1 and Traps.meets(10) == 11, "the counts of the table")
	check(Traps.hold(5) == 1.5 and math.abs(Traps.hold(9) - 2.7) < 1e-6, "a clip holds longer")
	check(Traps.loud(6) == 120 and Traps.loud(8) == 160, "a bell is louder")
	check(Traps.every(8) == 14 and Traps.every(9) == 10, "parcels come more often")
	local seen = {} :: { [string]: number }
	for tick = 0, 430 do
		local part = Traps.dryer(tick / 100, 0)
		seen[part] = (seen[part] or 0) + 1
	end
	check(math.abs(seen.Hum - 100) < 3 and math.abs(seen.Blast - 80) < 3 and math.abs(seen.Rest - 250) < 3, "the rhythm of the dryer")
	for place in Difficulty.List.Place do
		local row = Traps.Puddle[place]
		check(row and #row[1] > 0 and #row[2] == 6, `{place} has no puddle`)
	end

	-- Every place.
	local notes = {}
	for index, place in Contract.places do
		local difficulty = Difficulty.of("Place", place)
		local layout = layouts(place)
		local most, sum, meanest, rounds = 0, 0, 0, 2
		for round = 1, rounds do
			local seed = 100 + index * 7 + round
			local plan = layout.plan(seed)
			local tasks = {}
			local sites = DepthMap.new(layout, plan, {}, seed)
			for i = 1, 3 do
				tasks[i] = sites.spots[i * 3]
			end
			local around = if round == 2 then tasks else nil
			local keep = {}
			for _, spot in tasks do
				table.insert(keep, { x = spot.x, z = spot.z, r = Traps.Clear + 2.5 })
			end
			local laid = TrapPlan.lay(layout, plan, { difficulty = difficulty, seed = seed, height = plan.height, keep = keep, around = around })
			local where = `{place}, seed {seed}`
			if difficulty < 4 then
				check(#laid.traps == 0, `{where}: traps in an easy place`)
				continue
			end
			most = math.max(most, #laid.traps)
			sum += #laid.traps
			meanest += laid.met
			local target = Traps.meets(difficulty)
			check(laid.met >= target * 0.8 and laid.met <= target * 1.5 + 1, `{where}: {laid.met} met instead of {target}, {#laid.traps} laid`)
			check(#laid.traps <= Traps.Most, `{where}: too many`)
			local open = Grid.new(layout, plan, 1)
			local solid = Grid.new(layout, plan, 1)
			for i, trap in laid.traps do
				check(Traps.From[trap.kind] <= difficulty, `{where}: a {trap.kind} too early`)
				check(trap.x ^ 2 + trap.z ^ 2 >= (Giant.Clear + Traps.Safe) ^ 2, `{where}: too close to the capsule`)
				check(Grid.open(open, trap.x, trap.z), `{where}: a {trap.kind} in a wall`)
				for j = 1, i - 1 do
					check((trap.x - laid.traps[j].x) ^ 2 + (trap.z - laid.traps[j].z) ^ 2 >= Traps.Apart ^ 2 - 0.01, `{where}: two too close`)
				end
				for _, spot in tasks do
					check((trap.x - spot.x) ^ 2 + (trap.z - spot.z) ^ 2 >= Traps.Clear ^ 2, `{where}: on a task spot`)
				end
				for _, link in plan.links or {} do
					check((trap.x - link.x) ^ 2 + (trap.z - link.z) ^ 2 >= Traps.Clear ^ 2, `{where}: in a doorway`)
				end
				if Traps.Solid[trap.kind] then -- a person cannot get past through it
					local half = 2.5 + 1
					for row = -3, 3 do
						for column = -3, 3 do
							local x, z = trap.x + column * 2, trap.z + row * 2
							if (column * 2) ^ 2 + (row * 2) ^ 2 < half ^ 2 and Grid.open(solid, x, z) then
								solid.blocked[math.round(z / solid.step) * solid.side + math.round((x + solid.half) / solid.step) + 1] = true
							end
						end
					end
				end
			end
			for _, trap in laid.traps do -- later jobs and rainbow ends use these
				for _, spot in if Traps.Solid[trap.kind] then sites.spots else {} do
					check((trap.x - spot.x) ^ 2 + (trap.z - spot.z) ^ 2 >= 4.5 ^ 2, `{where}: a {trap.kind} on a place a job may use`)
				end
			end
			local reach, without = Grid.search(solid, { x = 0, z = 0 }, math.huge), Grid.search(open, { x = 0, z = 0 }, math.huge)
			for _, spot in sites.spots do
				local id = Grid.nearest(open, spot.x, spot.z)
				if id and without.cost[id] then
					check(reach.cost[id], `{where}: a task spot is shut off`)
				end
			end
			local again = TrapPlan.lay(layout, plan, { difficulty = difficulty, seed = seed, height = plan.height, keep = keep, around = around })
			check(#again.traps == #laid.traps and (not again.traps[1] or again.traps[1].x == laid.traps[1].x), `{where}: the seed does not decide`)
		end
		if difficulty >= 4 then
			table.insert(notes, `{place} {difficulty}: {sum // rounds} laid, {math.floor(meanest / rounds * 10) / 10} met`)
		end
	end
	local shown = table.concat(failed, "\n", 1, math.min(#failed, 25))
	return `{table.concat(notes, "; ")}.\n{checks} checks, {if #failed == 0 then "0 failed" else `{#failed} FAILED\n{shown}`}`
end
