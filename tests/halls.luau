--!strict
-- The tall halls of the prison, school, station and hospital: is each in every seed with all its pieces, can it be walked, and do the
-- small rules do what the plan says?
return function(maze: any, Halls: any, Furniture: any, Gadgets: any, seeds: number): string
	local failed: { string }, seen, checks = {}, {} :: { [string]: boolean }, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass and not seen[rule] then
			seen[rule] = true
			table.insert(failed, rule)
		end
	end
	local notes = {}
	for _, id in { "Prison", "School", "Station", "Hospital" } do
		local row, layout = Halls.List[id], maze.of(id)
		local want: { [string]: number } = {}
		for _, piece in row.pieces do
			want[piece[1]] = (want[piece[1]] or 0) + 1
			check(`{id}: {piece[1]} is on the furniture list`, Furniture.List[piece[1]] ~= nil)
		end
		check(`{id}: the landmark is one of the pieces`, want[row.landmark] == 1)
		local stairs = if id == "Prison" then "YardStair" elseif id == "Station" then "DeckStair" else "HallStair"
		check(`{id}: two ways down`, want[stairs] == 2)
		local tries = 0
		for seed = 1, seeds do
			local plan = layout.plan(seed)
			check(`{id}: its own seed`, plan.seed == seed)
			tries += plan.tries
			local hall
			for _, room in plan.rooms do
				if room.kind == "Hall" then
					hall = room
				else
					check(`{id}: only one hall`, room.great == nil)
				end
			end
			check(`{id}: a hall of 80 by 80`, hall ~= nil and hall.great ~= nil and hall.box.w == 80 and hall.box.d == 80)
			if not hall or not hall.great then
				continue
			end
			local box, back = hall.box, hall.great
			local have: { [string]: number } = {}
			local down = {}
			for _, thing in plan.things do
				if thing.room == hall.id then
					have[thing.kind] = (have[thing.kind] or 0) + 1
					local u, v = Halls.from(box, back, thing.x, thing.z)
					if thing.kind == stairs then
						table.insert(down, u)
						check(`{id}: a stair starts at the gallery`, math.abs(v - (Halls.Front + Halls.Run / 2)) < 0.1 and math.abs(math.abs(u) - Halls.StairAt) < 0.1)
					end
				end
			end
			for kind, many in want do
				check(`{id}: every {kind} is placed`, (have[kind] or 0) >= many)
			end
			check(`{id}: the stairs are on both sides`, #down == 2 and down[1] * down[2] < 0)
			-- nobody walks out of a door into the back wall
			for _, link in plan.links do
				if link.a == hall.id or link.b == hall.id then
					local u, v = Halls.from(box, back, link.x, link.z)
					check(`{id}: no opening behind the gallery or the stairs`, not (v < 1 or (v < 32 and math.abs(u) > 39)))
				end
			end
			-- on foot from the ship, people and hunters
			for name, body in { people = layout.Body.Player, hunters = layout.Body.Hunter } do
				local foot = layout.walk(plan, body)
				local function reach(u: number, v: number): boolean
					local x, z = Halls.point(box, back, u, v)
					for dx = -4, 4, 2 do
						for dz = -4, 4, 2 do
							if foot[math.round((z + dz) / maze.Step) * maze.Side + math.round((x + dx + maze.Half) / maze.Step) + 1] then
								return true
							end
						end
					end
					return false
				end
				for _, link in plan.links do
					if (link.a == hall.id or link.b == hall.id) and (name == "people" or link.kind == "Wide") then
						local u, v = Halls.from(box, back, link.x, link.z)
						u, v = math.clamp(u, -37, 37), math.clamp(v, 3, 77)
						check(`{id}: every opening of the hall can be walked through ({name})`, reach(u, v))
					end
				end
				if name == "people" then
					check(`{id}: the foot of the left stair can be reached`, reach(-Halls.StairAt, 34))
					check(`{id}: the foot of the right stair can be reached`, reach(Halls.StairAt, 34))
				else
					check(`{id}: hunters come into the hall`, reach(0, 56) or reach(20, 56) or reach(-20, 56) or reach(20, 26) or reach(-20, 26))
				end
			end
		end
		table.insert(notes, `{id} {string.format("%.1f", tries / seeds)}`)

		-- the old room stays for a game without the models
		local plain = maze.of(id, true).plan(3)
		for _, room in plain.rooms do
			check(`{id}: without its models it is the old room`, room.great == nil)
		end
		check(`{id}: ready only with every model`, Halls.ready(id, function()
			return true
		end) and not Halls.ready(id, function(name: string)
			return name ~= row.landmark
		end))
		local fall = row.fall
		check(`{id}: the thing that falls has a lever in the hall`, math.abs(fall.lever[1]) < 39 and fall.lever[2] < 78 and fall.u == 0 and fall.drop <= fall.high)
	end

	-- The floor of the hall
	check("the gallery is 12 up", Halls.height(10, 4) == 12 and Halls.height(-38, 1) == 12)
	check("the stage is as high as the gallery", Halls.height(0, 16, "School") == 12 and Halls.height(0, 16, "Prison") == 0)
	for _, u in { -Halls.StairAt, Halls.StairAt } do
		local last = 12
		for v = 9.9, 33, 0.5 do
			local high = Halls.height(u, v)
			check("a stair goes down one stud at a time", high <= last and last - high <= 1)
			last = high
		end
		check("a stair ends on the floor", last == 0)
	end
	for _, back in { 0, 1, 2, 3 } do
		local x, z = Halls.point({ x = 40, z = 120 }, back, 13, 22)
		local u, v = Halls.from({ x = 40, z = 120 }, back, x, z)
		check("from undoes point", math.abs(u - 13) < 0.01 and math.abs(v - 22) < 0.01)
	end

	-- Who may press
	local fine = { alive = true, busy = false, distance = 5 }
	check("a press close by counts", Halls.may(fine, 9, 10, 10))
	check("too far away does not", not Halls.may({ alive = true, busy = false, distance = 13 }, 9, 10, 0))
	check("the dead press nothing", not Halls.may({ alive = false, busy = false, distance = 1 }, 9, 10, 0))
	check("nor the swallowed", not Halls.may({ alive = true, busy = true, distance = 1 }, 9, 10, 0))
	check("not before the cooldown is over", not Halls.may(fine, 9, 10, 10.1))

	-- The searchlight
	local prison = Halls.List.Prison
	local function under(time: number): { number }
		local u, v = Halls.spot(prison, time)
		return { u, v, 0 }
	end
	local watch = Halls.watch()
	check("no horn at once", Halls.search(prison, watch, 0, { A = under(0) }) == nil)
	check("no horn before a second", Halls.search(prison, watch, 0.5, { A = under(0.5) }) == nil)
	check("the horn after a second", Halls.search(prison, watch, 1.05, { A = under(1.05) }) == "A")
	check("the horn rests", Halls.search(prison, watch, 1.2, { A = under(1.2) }) == nil)
	check("it sounds again after its rest", Halls.search(prison, watch, 1.05 + prison.rest, { A = under(1.05 + prison.rest) }) == "A")
	watch = Halls.watch()
	Halls.search(prison, watch, 0, { A = under(0) })
	Halls.search(prison, watch, 0.6, { A = { 39, 78, 0 } })
	check("stepping out starts the second again", Halls.search(prison, watch, 1.2, { A = under(1.2) }) == nil)
	watch = Halls.watch()
	for _, time in { 0, 1.5 } do
		local high = under(time)
		high[3] = 12
		check("whoever is up high is not seen", Halls.search(prison, watch, time, { A = high }) == nil)
	end
	watch.off = 30
	for _, time in { 5, 7 } do
		check("switched off it sees nobody", Halls.search(prison, watch, time, { A = under(time) }) == nil)
	end
	check("the lever is for 30 seconds, hunters are blind for 2", prison.off == 30 and prison.blind == 2 and prison.loud == 130)

	-- The baskets
	local school = Halls.List.School
	local hoop = school.hoops[2]
	check("a ball aimed at the hoop goes in", Halls.shot(school, 10, 47, hoop[1] - 10, hoop[2] - 47) == 2)
	check("aimed elsewhere it does not", Halls.shot(school, 10, 47, 0, 1) == nil)
	check("from too close it does not", Halls.shot(school, hoop[1] - 3, hoop[2], 1, 0) == nil)
	check("from too far it does not", Halls.shot(school, -8, 47, 1, 0) == nil)
	check("no direction, no shot", Halls.shot(school, 10, 47, 0, 0) == nil)
	check("the bell once a minute, hunters gone 8 seconds", school.bell == 60 and school.gone == 8)
	for _, spot in school.balls do
		local can = false
		for _, one in school.hoops do
			can = can or Halls.shot(school, spot[1], spot[2], one[1] - spot[1], one[2] - spot[2]) ~= nil
		end
		check("every ball can be thrown into a basket", can)
	end

	-- The tube, and the floating deck
	check("one small thing every 20 seconds", Halls.List.Hospital.send == 20)
	local plan = maze.of("Station").plan(5)
	local hall
	for _, room in plan.rooms do
		hall = if room.great then room.id else hall
	end
	for round = 0, 5 do
		local off = Gadgets.weightless(plan, 5, round, 0.34)
		check("the deck floats every second time", (table.find(off, hall) ~= nil) == (round % 2 == 0))
	end

	return `{if #failed == 0 then "PASS" else "FAILED"} {checks} checks{if #failed > 0 then `\n{table.concat(failed, "\n", 1, math.min(#failed, 15))}` else ""}\ntries per plan: {table.concat(notes, ", ")}`
end
