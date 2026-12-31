--!strict
-- The great hall of the museum: is it in every museum, with everything that makes it what it is?
return function(maze: any, Furniture: any, seeds: number): string
	local failed: { string }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local tries, worst, pieces = 0, 0, {} :: { [string]: number }
	for seed = 1, seeds do
		local plan = maze.plan(seed)
		check("its own seed, not the spare one", plan.seed == seed)
		tries += plan.tries
		worst = math.max(worst, plan.tries)
		local hall
		for _, room in plan.rooms do
			if room.kind == "Hall" then
				hall = room
			else
				check("only one great hall", room.great == nil)
			end
		end
		check("a great hall", hall ~= nil and hall.great ~= nil and hall.box.w == 80 and hall.box.d == 80)
		local count: { [string]: number } = {}
		local stairs
		for _, thing in plan.things do
			if thing.room == hall.id then
				count[thing.kind] = (count[thing.kind] or 0) + 1
				pieces[thing.kind] = (pieces[thing.kind] or 0) + 1
				stairs = if thing.kind == "GrandStairs" then thing else stairs
			end
		end
		check("stairs, dinosaur and four pillars", count.GrandStairs == 1 and count.RexSkeleton == 1 and count.PillarTall == 4)
		if stairs then -- nobody walks out of a door into the back of the stairs
			for _, link in plan.links do
				check("no opening behind the stairs", math.abs(link.x - stairs.x) > stairs.w / 2 + 1 or math.abs(link.z - stairs.z) > stairs.d / 2 + 1)
			end
			local way = ({ [0] = { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } })[hall.great]
			check("their back is at the wall", math.abs((stairs.x - hall.box.x) + way[1] * 26.35) < 0.1 and math.abs((stairs.z - hall.box.z) + way[2] * 26.35) < 0.1)
		end
	end
	local notes = {}
	for kind, many in pieces do
		check(`{kind} is on the list`, Furniture.List[kind] ~= nil)
		table.insert(notes, `{kind} {string.format("%.1f", many / seeds)}`)
	end
	table.sort(notes)
	return `{checks - #failed}/{checks} passed{if #failed > 0 then `\nFAILED: {table.concat(failed, ", ", 1, math.min(#failed, 12))}` else ""}\n{string.format("%.1f", tries / seeds)} tries for a plan, at most {worst}\nin the hall: {table.concat(notes, ", ")}`
end
