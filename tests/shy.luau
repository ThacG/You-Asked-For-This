--!strict
-- The bell of the mansion and of the school gym: every hunter in the hall is outside soon, and none goes through a wall.
return function(Maze: any, Halls: any, Grid: any, Shy: any): string
	local STEP = 1 / 20
	local text, failed = {}, 0
	for _, place in { "Mansion", "School" } do
		local layout = Maze.of(place)
		local wide = Halls.List[place].ward
		local starts, inside, through, worst, slowest, spent, searches = 0, 0, 0, 0, 0, 0, 0
		for seed = 1, 10 do
			local plan = layout.plan(seed)
			local floor = Grid.new(layout, plan, layout.Body.Hunter)
			local hall: any
			for _, room in plan.rooms do
				hall = if room.great then room else hall
			end
			local cx, cz = Halls.point(hall.box, hall.great, 0, 40)
			local ward = { x = cx, z = cz, wide = wide }
			for u = -36, 36, 12 do
				for v = 14, 76, 12 do
					local x, z = Halls.point(hall.box, hall.great, u, v)
					local mx0, mz0 = Halls.point(hall.box, hall.great, 0, 50)
					if not Grid.open(floor, x, z) or not Grid.path(floor, { x = mx0, z = mz0 }, { x = x, z = z }) then
						continue -- no hunter can stand there, or ever get there
					end
					starts += 1
					local mind: any = { x = x, z = z }
					local bx, bz = Halls.point(hall.box, hall.great, 5, 14)
					local wall = false
					local done = 0
					for step = 1, 400 do
						local ax, az = mind.x, mind.z
						local mx, mz = bx - ax, bz - az -- it would rather go to whoever rang
						local far = math.max(0.1, math.sqrt(mx * mx + mz * mz))
						local tx, tz = ax + mx / far * 16 * STEP, az + mz / far * 16 * STEP
						if Grid.open(floor, tx, tz) then
							mind.x, mind.z = tx, tz
						end
						local began = os.clock()
						Shy.step(mind, { ward }, floor, STEP, step * STEP)
						local took = os.clock() - began
						spent += took
						searches = math.max(searches, took)
						local jump = math.sqrt((mind.x - ax) ^ 2 + (mind.z - az) ^ 2)
						worst = math.max(worst, jump)
						local spot = if Grid.open(floor, mind.x, mind.z) then nil else Grid.nearest(floor, mind.x, mind.z)
						local free = if spot then Grid.at(floor, spot) else mind
						wall = wall or (free.x - mind.x) ^ 2 + (free.z - mind.z) ^ 2 > 2.9 ^ 2 -- the floor is known in points 2 studs apart
						if done == 0 and (mind.x - cx) ^ 2 + (mind.z - cz) ^ 2 >= (wide - 1) ^ 2 then
							done = step * STEP
						end
					end
					slowest = math.max(slowest, done)
					if (mind.x - cx) ^ 2 + (mind.z - cz) ^ 2 < (wide - 3) ^ 2 then
						inside += 1
					end
					through += if wall then 1 else 0
				end
			end
		end
		local good = inside == 0 and through == 0 and worst <= 4
		failed += if good then 0 else 1
		table.insert(text, `{if good then "ok" else "FAILED"} {place}: {starts} hunters, {inside} still inside after 20 s, {through} in a wall, longest step {math.round(worst * 10) / 10} studs, the last one is out after {math.round(slowest * 10) / 10} s, worst step {math.round(searches * 1e4) / 10} ms`)
	end
	-- Two circles that overlap, and a carried light that is a new circle with every step.
	do
		local layout = Maze.of("Mansion")
		local plan = layout.plan(3)
		local floor = Grid.new(layout, plan, layout.Body.Hunter)
		local hall: any
		for _, room in plan.rooms do
			hall = if room.great then room else hall
		end
		local count, search = 0, Grid.search
		Grid.search = function(...)
			count += 1
			return search(...)
		end
		for _, case in { "two circles", "a carried light" } do
			local left, slowest, most = 0, 0, 0
			for v = 30, 54, 4 do
				local x, z = Halls.point(hall.box, hall.great, 0, v)
				if not Grid.open(floor, x, z) then
					continue
				end
				local mind: any = { x = x, z = z }
				count = 0
				local out = 0
				for step = 1, 400 do
					local wards = {}
					for _, side in if case == "two circles" then { 34, 50 } else { 40 + step * 0.01 } do
						local cx, cz = Halls.point(hall.box, hall.great, 0, side)
						table.insert(wards, { x = cx, z = cz, wide = 14 })
					end
					Shy.step(mind, wards, floor, STEP, step * STEP)
					local free = true
					for _, ward in wards do
						free = free and (mind.x - ward.x) ^ 2 + (mind.z - ward.z) ^ 2 >= (ward.wide - 1) ^ 2
					end
					out = if free then (if out == 0 then step * STEP else out) else 0
				end
				left += if out == 0 then 1 else 0
				slowest, most = math.max(slowest, out), math.max(most, count)
			end
			local good = left == 0 and most <= 21 and slowest <= 6 -- one search a second at most
			failed += if good then 0 else 1
			table.insert(text, `{if good then "ok" else "FAILED"} {case}: {left} still inside, the last one is out after {math.round(slowest * 10) / 10} s, {most} searches at most`)
		end
		Grid.search = search
	end
	return table.concat(text, "\n") .. `\n{failed} failed`
end
