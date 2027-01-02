--!strict
-- The tall halls of the prison, school, station, hospital and mansion: is each in every seed with all its pieces, can it be walked, and do the
-- small rules do what the plan says?
return function(maze: any, Halls: any, Furniture: any, Gadgets: any, seeds: number, theatre: any): string
	local failed: { string }, seen, checks = {}, {} :: { [string]: boolean }, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass and not seen[rule] then
			seen[rule] = true
			table.insert(failed, rule)
		end
	end
	local notes = {}
	for _, id in { "Prison", "School", "Station", "Hospital", "Mansion" } do
		local row, layout = Halls.List[id], maze.of(id)
		local want: { [string]: number } = {}
		for _, piece in row.pieces do
			want[piece[1]] = (want[piece[1]] or 0) + 1
			check(`{id}: {piece[1]} is on the furniture list`, Furniture.List[piece[1]] ~= nil)
		end
		check(`{id}: the landmark is one of the pieces`, want[row.landmark] == 1)
		local stairs = if id == "Prison" then "YardStair" elseif id == "Station" then "DeckStair" elseif id == "School" then "GymStair" elseif id == "Mansion" then "ManorStair" else "WardStair"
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
					if id == "Mansion" then
						check("Mansion: the foot of the double staircase can be reached", reach(10.75, Halls.Grand.front + 3))
					end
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

	-- The double staircase of the mansion: the solids people climb are where the rules say the floor is
	local grand = Furniture.List.GrandStair
	check("the grand stair is 34 wide and 26 deep", grand.w == 34 and grand.d == 26)
	local middle = Halls.Front + 13
	for _, solid in grand.solids do
		local u, v = solid[1], middle + solid[3]
		check("the grand stair: its steps are the floor", math.abs(Halls.height(u, v, "Mansion") - solid[5]) < 0.01 and math.abs(solid[2] - solid[5] / 2) < 0.01)
	end
	for _, u in { 0, -12.5, 12.5 } do
		local last: number? = nil
		for v = Halls.Front + 0.1, Halls.Grand.front + 1, 0.5 do
			local high = Halls.height(u, v, "Mansion")
			check("the grand stair goes down one stud at a time", not last or (high <= last and (last - high <= 1 or (u == 0 and high == 0))))
			last = high
		end
		check("the grand stair goes from the gallery over the landing to the floor", last == 0)
	end
	check("the upper flight starts a step above the landing", Halls.height(6, Halls.Grand.turn - 0.1, "Mansion") - Halls.height(8, Halls.Grand.turn - 0.1, "Mansion") == 1)
	check("the landing is wide enough in front to turn", Halls.height(12, Halls.Grand.turn + 0.1, "Mansion") == 6 and Halls.height(12, Halls.Grand.split - 0.1, "Mansion") == 6 and Halls.Grand.split - Halls.Grand.turn >= 4)
	check("the other halls have no grand stair", Halls.height(0, 20, "Hospital") == 0 and Halls.height(0, 20) == 0)

	-- The chandelier lands over the stair and breaks nothing of it
	local mansion = Halls.List.Mansion
	local chandelier = mansion.fall
	check("the chandelier is 20 wide", chandelier.w == 20 and chandelier.d == 20)
	local overlaps = chandelier.v - chandelier.d / 2 < Halls.Grand.front and math.abs(chandelier.u) < Halls.Grand.wide / 2 + chandelier.w / 2
	check("it hangs over the stair, so it crushes nothing", overlaps and chandelier.crush == 0)
	check("nothing small that falls breaks the stair", grand.class == "Fixed")
	check("three knocks, six seconds", chandelier.knocks == 3 and chandelier.stun == 6 and chandelier.lever[2] <= Halls.Front)
	local count, last = 0, false
	for knock = 1, 3 do
		count, last = Halls.knock(count, chandelier.knocks)
		check("only the third knock brings it down", last == (knock == 3))
	end

	-- The manners of the house
	check("once a minute, 20 seconds lit, 20 dark, the ward covers the hall", mansion.wait == 60 and mansion.lit == 20 and mansion.dark == 20 and mansion.ward >= math.sqrt(2) * Halls.Size / 2)
	local house = Halls.manners()
	check("the candles burn as usual", Halls.candles(house, 10) == "Normal")
	check("the bell lights them", Halls.pull(mansion, house, 10) and Halls.candles(house, 10) == "Lit" and Halls.candles(house, 29.9) == "Lit")
	check("for 20 seconds", Halls.candles(house, 30) == "Normal")
	check("the bell rests for everybody", not Halls.pull(mansion, house, 69.9))
	check("after a minute it rings again", Halls.pull(mansion, house, 70))
	check("breaking puts them out", Halls.broke(mansion, house, 75) and Halls.candles(house, 75) == "Dark" and Halls.candles(house, 94.9) == "Dark")
	check("said once while it is dark", not Halls.broke(mansion, house, 80) and Halls.candles(house, 99) == "Dark")
	check("then they burn as usual, not lit", Halls.candles(house, 100) == "Normal")
	house = Halls.manners()
	Halls.broke(mansion, house, 0)
	check("the bell does nothing while they are out", not Halls.pull(mansion, house, 10) and Halls.candles(house, 10) == "Dark" and house.ready == 0)
	check("and works again after", Halls.pull(mansion, house, 20))
	local box = { x = 40, z = 120, w = 80, d = 80 }
	check("its walls belong to the hall", Halls.inside(box, 40, 120) and Halls.inside(box, 80, 160) and not Halls.inside(box, 83, 120) and not Halls.inside(box, 40, 70))

	-- The mansion's rule on a pretend server
	do
		local here = theatre(true)
		local base = "src/run/server/"
		local V, CF = here.Vector3, here.CFrame
		local told, trips = {} :: { string }, {} :: { number }
		local wards: { any }, lying: { any }, falls = {}, {}, 0
		local folder = here.make("Folder", "ContractMap", here.workspace)
		local heap = here.make("Folder", "Thing", folder)
		local smash: any = {}
		smash.Whale = function()
			falls += 1
			heap:SetAttribute("Falls", 1)
			return falls == 1
		end
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
			return at.Y < -50
		end })
		here.stand(base .. "Floor.luau", { at = function()
			return 0
		end, map = function(position)
			return -position.X, position.Z
		end })
		here.stand(base .. "Services/CreatureService.luau", { Wards = wards, Trip = function(_, _, _, seconds)
			table.insert(trips, seconds)
		end })
		here.stand(base .. "Services/SmashService.luau", smash)
		here.stand(base .. "Services/StateService.luau", { Tell = function(_, why)
			table.insert(told, why)
		end })
		here.stand(base .. "Services/StorageService.luau", { Lying = function()
			return lying
		end })
		local Acts = here.load(base .. "HallActs.luau")
		local light = here.make("PointLight", "PointLight")
		light.Brightness, light.Range = 1, 30
		local eye = here.make("Part", "Eyes", folder)
		eye.Position = V.new(30, 12, 10)
		local stair = here.make("Folder", "Thing", folder)
		local lever = here.make("Part", "FallLever", folder)
		lever.Position = V.new(26, 13, 7)
		local hall = {
			row = mansion, box = { x = 0, z = 40, w = 80, d = 80 }, back = 0, room = 2, stair = stair, candles = { { light = light } }, eyes = { eye },
			has = function()
				return false
			end,
			at = function(u, y, v)
				return V.new(u, y, v)
			end,
		}
		local map = { folder = folder, hall = hall, place = function(at)
			return CF.new(at.X, at.Y, at.Z)
		end, whale = { home = heap, lever = lever } }
		local tools = { everybody = function(why)
			table.insert(told, why)
		end, hit = function() end }
		local function times(why: string): number
			local n = 0
			for _, one in told do
				n += if one == why then 1 else 0
			end
			return n
		end
		local player = here.join(1, "Ann", V.new(5, 9, 12))
		local root = player.Character.PrimaryPart
		root.Size = V.new(2, 2, 1)
		Acts.load(map, tools)
		Acts.open(100)
		local bell = folder:FindFirstChild("BellPull"):GetChildren()[1]
		local rope = lever:GetChildren()[1]
		check("the rope can be knocked", rope.HoldDuration == 0.5)
		rope.Enabled = true -- a real prompt starts that way
		local function at(t: number)
			Acts.step(t)
		end
		lying = { { id = 1, position = V.new(20, 1, 30) }, { id = 2, position = V.new(-30, 1, 70) }, { id = 3, position = V.new(30, -60, 10) } }
		at(100)
		check("the portraits look nowhere before the bell", eye:GetAttribute("LookAt") == nil)
		bell.Triggered:Fire(player)
		check("the bell lights the candles", light.Brightness > 1 and times("CandlesLit") == 1)
		check("and keeps hunters out", #wards == 1 and wards[1].wide == mansion.ward and wards[1].z == 40)
		check("the eyes look at the nearest loot outside the ship", eye:GetAttribute("LookAt") == lying[1].position)
		check("the bell rests", bell.Enabled == false)
		at(121)
		check("after 20 seconds all is as before", light.Brightness == 1 and #wards == 0 and eye:GetAttribute("LookAt") == nil and bell.Enabled == false)
		at(161)
		check("after a minute the bell is ready", bell.Enabled == true)
		bell.Triggered:Fire(player)
		smash.Broke(200, 200)
		check("breaking elsewhere changes nothing", light.Brightness > 1 and #wards == 1)
		smash.Broke(10, 50)
		smash.Broke(12, 50)
		check("breaking in the hall puts the candles out, told once", light.Brightness == 0 and #wards == 0 and times("CandlesOut") == 1 and bell.Enabled == false)
		at(230) -- the bell itself is rested again here, but the candles are still out
		smash.Broke(10, 50)
		at(240)
		check("the bell does nothing while they are out", bell.Enabled == false and light.Brightness == 0)
		bell.Triggered:Fire(player)
		check("not even when somebody presses it", light.Brightness == 0 and times("CandlesLit") == 2)
		at(260)
		check("then the candles burn again", light.Brightness == 1 and bell.Enabled == true)

		root.CFrame = CF.new(26, 13, 7)
		for knock = 1, 3 do
			at(260 + knock)
			check("it still hangs", falls == 0)
			rope.Triggered:Fire(player)
		end
		check("the third knock brings the chandelier down, said once", falls == 1 and times("HallFalls") == 1 and times("Knocked") == 2 and rope.Enabled == false)
		at(270)
		rope.Triggered:Fire(player)
		check("it falls only once", falls == 1)
		smash.Landed(0, 42, 10)
		check("it stuns for 6 seconds", trips[1] == 6)
		stair:SetAttribute("Broken", 1)
		at(280)
		check("the bell goes with the stair", bell.Parent == nil or bell.Parent.Parent == nil)
		stair:SetAttribute("Broken", nil)
		root.CFrame = CF.new(5, 9, 12)
		Acts.unload()
		Acts.load(map, tools)
		Acts.open(300)
		at(300)
		folder:FindFirstChild("BellPull"):GetChildren()[1].Triggered:Fire(player)
		check("a new round starts with a bell that works", #wards == 1)
		Acts.unload()
		check("unload leaves nothing behind", #wards == 0 and smash.Broke == nil and smash.Landed == nil)
		-- The grip bar of the station pulls in steps. Every screen can draw the way in between, and nothing stays behind.
		do
			local Trip, station = here.load("src/run/shared/Trip.luau"), Halls.List.Station
			hall.row, hall.way = station, V.new(0, 0, 1)
			local rooms = here.make("Model", "Room", folder)
			rooms:SetAttribute("Gravity", "Off")
			map.rooms = { [2] = rooms }
			Acts.load(map, tools)
			Acts.open(400)
			for round = 1, 2 do
				local starts = 400 + round * 10
				root.Anchored, root.CFrame = false, CF.new(24, 5, 9.6)
				Acts.step(starts)
				for _, bar in folder:GetChildren() do
					if bar.Name == "GripBar" and bar.Position.X == 24 and bar.Position.Y == 5 then
						bar:GetChildren()[1].Triggered:Fire(player)
					end
				end
				check("the bar pulls", root.Anchored == true and root:HasTag("Trip"))
				for part = 1, 5 do
					local t = starts + station.pull * part / 6
					Acts.step(t)
					local drawn = Trip.of(root, t)
					check("every screen can draw the pull", drawn ~= nil and (drawn.Position - root.CFrame.Position).Magnitude < 0.01)
				end
				Acts.step(starts + station.pull + 0.1)
				check("and lets go again", root.Anchored == false and root:GetAttribute("Trip") == nil and not root:HasTag("Trip"))
			end
			Acts.unload()
		end
		check(`no errors: {here.errors[1]}`, #here.errors == 0)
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
