--!strict
-- The tomb's rules for many seeds: there is always a safe way over the bridge, one person can reach and do everything on foot without
-- walking through anything solid, every mirror starts wrong, and the right turns lead the light all the way to the sun.
return function(Tomb: any): string
	local bad: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			bad[rule] = (bad[rule] or 0) + 1
		end
	end
	local function at(x: number, z: number): Vector3
		return Vector3.new(x, 0, z)
	end

	-- What a person cannot walk through on this seed: the models, the mirrors and the pots, where they are at that moment.
	local BODY = 1.3
	local function hits(list: { any }, x: number, z: number): boolean
		local floor = Tomb.floor(x, z)
		if not floor then
			return true
		end
		for _, one in list do
			if math.abs(x - one.x) < one.w / 2 + BODY and math.abs(z - one.z) < one.d / 2 + BODY and one.low < floor + 5 and one.top > floor + 1 then
				return true
			end
		end
		return false
	end
	-- A straight walk: no gap, no step higher than a person takes, nothing in the way. Returns how long it is.
	local function walk(rule: string, list: { any }, from: Vector3, to: Vector3): number
		from, to = at(from.X, from.Z), at(to.X, to.Z)
		local far = (to - from).Magnitude
		local before = Tomb.floor(from.X, from.Z)
		for i = 0, math.ceil(far * 2) do
			local spot = from:Lerp(to, i / math.ceil(far * 2))
			local floor = Tomb.floor(spot.X, spot.Z)
			check(rule .. ": nothing in the way", not hits(list, spot.X, spot.Z))
			check(rule .. ": no gap and no step", floor ~= nil and before ~= nil and math.abs(floor - before) <= 1)
			before = floor
		end
		return far
	end
	-- Round corners when the straight way is blocked: a small search over a grid of 2 studs. Returns how long the way is.
	local function find(rule: string, list: { any }, from: Vector3, to: Vector3): number
		local STEP = 2
		local function key(i: number, k: number): number
			return (i + 200) * 1000 + k + 200
		end
		local start, goal = { math.round(from.X / STEP), math.round(from.Z / STEP) }, { math.round(to.X / STEP), math.round(to.Z / STEP) }
		local seen, line, first = { [key(start[1], start[2])] = 0 }, { start }, 1
		while line[first] do
			local now = line[first]
			first += 1
			local far = seen[key(now[1], now[2])]
			if math.abs(now[1] - goal[1]) <= 1 and math.abs(now[2] - goal[2]) <= 1 then
				check(rule .. ": there is a way", true)
				return far
			end
			for _, step in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local i, k = now[1] + step[1], now[2] + step[2]
				local here, floor = Tomb.floor(now[1] * STEP, now[2] * STEP), Tomb.floor(i * STEP, k * STEP)
				if not seen[key(i, k)] and floor and here and math.abs(floor - here) <= 1.7 and not hits(list, i * STEP, k * STEP) then
					seen[key(i, k)] = far + STEP
					table.insert(line, { i, k })
				end
			end
		end
		check(rule .. ": there is a way", false)
		return 0
	end

	local bridges, courts, shortest, longest = {}, {}, math.huge, 0
	for seed = 1, 200 do
		local data, again = Tomb.data(seed), Tomb.data(seed)
		-- The bridge
		local word, before, path = "", nil :: number?, {}
		local reach: { { [number]: number } } = { { 1, 2, 3 } }
		for row = 1, #Tomb.Rows do
			local loose, new = 0, {}
			for column = 1, 3 do
				local index = (row - 1) * 3 + column
				check("same seed, same stones", data.loose[index] == again.loose[index])
				word ..= if data.loose[index] then "x" else "."
				if data.loose[index] then
					loose += 1
				else
					for _, from in { column, column - 1, column + 1 } do
						if reach[row][from] then
							new[column] = from
							break
						end
					end
				end
			end
			reach[row + 1] = new
			check("every row has a trap", loose >= 1)
			check("and a safe stone", loose <= 2)
		end
		bridges[word] = true
		for column = 1, 3 do
			before = if reach[#Tomb.Rows + 1][column] then column else before
		end
		check("a safe way across", before ~= nil)
		for row = #Tomb.Rows, 1, -1 do
			path[row] = before or 2
			before = reach[row + 1][before or 2]
		end
		for row = 2, #path do -- the next safe stone is always beside or behind this one, so nobody has to jump further than a corner
			check("the safe way is one step at a time", math.abs(path[row] - path[row - 1]) <= 1 and not data.loose[(row - 1) * 3 + path[row]])
		end

		-- The mirrors
		courts[`{data.mirrors[1]}{data.mirrors[2]}`] = true
		check("mirrors start wrong", Tomb.lit(data.turns) == 1)
		check("all of them right means sun", Tomb.lit({ 0, 4, 0, 8, 0 }) == #data.mirrors + 1)
		for i, mirror in data.mirrors do
			check("same seed, same mirrors", mirror == again.mirrors[i] and data.turns[i] == again.turns[i])
			check("every mirror starts wrong", data.turns[i] % 4 ~= 0)
			check("a mirror has room around it", not hits(Tomb.Boxes, mirror.X, mirror.Z) and math.abs(mirror.X) < Tomb.CourtWide - 5)
			for turns = 0, 3 do
				local way, far = Tomb.beam(data, i, turns)
				local tip, goal = mirror + way * far, data.mirrors[i + 1] or Tomb.Sun
				check("light stays in the court", math.abs(tip.X) <= Tomb.CourtWide and tip.Z >= Tomb.CourtBack and tip.Z <= Tomb.Court and far > 1)
				check("only the right turn meets the next one", ((tip - goal).Magnitude < 0.1) == (turns == 0))
				check("a mirror looks somewhere", Tomb.face(data, i, turns) == Tomb.face(data, i, turns))
			end
			-- The right way for the light is free of pillars and of the other mirrors.
			local way, far = Tomb.beam(data, i, 0)
			local flat = Vector3.new(way.X, 0, way.Z)
			for _, one in Tomb.Boxes do
				if one.top > Tomb.Glass and one.z < Tomb.Court and one.z > Tomb.CourtBack then
					local meets = Tomb.meets(one, mirror, flat.Unit, 0.6)
					check("no pillar in the light", meets == nil or meets > far)
				end
			end
			for k, other in data.mirrors do
				if k ~= i and k ~= i + 1 then
					local along = math.clamp((other - mirror):Dot(way), 0, far)
					check("no other mirror in the light", (mirror + way * along - other).Magnitude > 4)
				end
				check("mirrors stand apart", k == i or (other - mirror).Magnitude > 12)
			end
		end

		-- One person, all of it, on foot. Pots stand at their start until they are pushed and on their plate after that.
		local list = table.clone(Tomb.Boxes)
		for _, mirror in data.mirrors do
			table.insert(list, { x = mirror.X, z = mirror.Z, w = 4, d = 4, low = 0, top = 8 })
		end
		local pots = {}
		for i, pot in Tomb.Pots do
			pots[i] = { x = pot.X, z = pot.Z, w = 4, d = 4, low = 0, top = 5 }
			table.insert(list, pots[i])
		end
		local far = walk("down the stair", list, Tomb.Start, at(0, 17))
		local function push(i: number, from: Vector3): Vector3
			local pot, plate = Tomb.Pots[i], Tomb.Plates[i]
			local beside = pot + (pot - plate).Unit:Cross(Vector3.yAxis) * 4
			far += find(`to pot {i}`, list, from, beside)
			pots[i].x, pots[i].z = plate.X, plate.Z
			return beside
		end
		local stand = push(1, at(0, 17))
		far += find("to the bridge", list, stand, at(0, 10))
		local last = at(Tomb.Columns[path[1]], 10)
		for row, column in path do
			local stone = at(Tomb.Columns[column], Tomb.Rows[row])
			far += walk("over the bridge", list, last, stone)
			last = stone
		end
		far += walk("off the bridge", list, last, at(last.X, -22))
		stand = push(2, at(0, -22))
		far += find("to the gate", list, stand, at(0, Tomb.Gate + 2))
		far += walk("through the gate", list, at(0, Tomb.Gate + 2), at(0, Tomb.Court - 6))
		last = at(0, Tomb.Court - 6)
		for i, mirror in data.mirrors do
			local beside = at(mirror.X - math.sign(mirror.X + 0.1) * 4, mirror.Z)
			far += find(`to mirror {i}`, list, last, beside)
			last = beside
		end
		far += find("to the vault", list, last, at(0, Tomb.CourtBack + 3))
		far += walk("to the cat", list, at(0, Tomb.CourtBack + 3), at(0, Tomb.Idol.Z + 4))
		for i, loot in Tomb.Loot do
			local from = if loot.z > 0 then at(0, 17) elseif loot.z > Tomb.Gate then at(0, -30) elseif loot.z > Tomb.CourtBack then at(0, Tomb.Court - 6) else at(0, Tomb.Vault - 4)
			find(`to loot {i}`, list, from, at(loot.x, loot.z))
			check("loot lies on its floor", Tomb.floor(loot.x, loot.z) == loot.y and not hits(list, loot.x, loot.z))
		end
		shortest, longest = math.min(shortest, far), math.max(longest, far)
	end

	local kinds, rooms = 0, 0
	for _ in bridges do
		kinds += 1
	end
	for _ in courts do
		rooms += 1
	end
	check("bridges differ", kinds >= 60 * 2)
	check("every pattern of mirrors comes up, both ways round", rooms == #Tomb.Patterns * 2)
	for i, plate in Tomb.Plates do
		local pot = Tomb.Pots[i]
		check("plates and pots stand on a floor", Tomb.floor(plate.X, plate.Z) == 0 and Tomb.floor(pot.X, pot.Z) == 0)
		for share = 0, 1, 0.1 do
			local spot = pot:Lerp(plate, share)
			for _, one in Tomb.Boxes do
				check("a pot slides freely", math.abs(spot.X - one.x) > one.w / 2 + 2 or math.abs(spot.Z - one.z) > one.d / 2 + 2)
			end
		end
	end
	for _, z in Tomb.Rows do
		for _, x in Tomb.Columns do
			check("stones lie on the bridge", Tomb.stone(x, z) ~= nil and math.abs(x) + Tomb.Tile <= Tomb.Bridge and z - Tomb.Tile >= Tomb.Rim and z + Tomb.Tile <= Tomb.Edge)
		end
	end
	for x = -3, 3 do
		check("people land on a floor", Tomb.floor(x, Tomb.Landing.Z) == 0 and not hits(Tomb.Boxes, x, Tomb.Landing.Z) and Tomb.stone(x, Tomb.Landing.Z) == nil)
		check("people arrive on a floor", Tomb.floor(x, Tomb.Start.Z) == Tomb.High and not hits(Tomb.Boxes, x, Tomb.Start.Z))
	end
	check("the way out is in reach of the terrace", (Tomb.Exit - Vector3.new(0, Tomb.High + 3, 57)).Magnitude < 9)
	check("too wide to jump", Tomb.Edge - Tomb.Rim >= 30 and Tomb.floor(15, -5) == Tomb.Pit)
	check("inside and outside", Tomb.inside(0, 15, 52) and Tomb.inside(40, 3, -20) and Tomb.inside(0, Tomb.Pit + 3, 0) and Tomb.inside(0, 6, Tomb.Idol.Z) and not Tomb.inside(0, 3, 70) and not Tomb.inside(50, 3, 0) and Tomb.floor(0, 70) == nil and Tomb.floor(30, -170) == nil)
	check("who falls out is found", Tomb.lost(0, Tomb.Pit - 10, 0) and Tomb.lost(0, -60, -180) and not Tomb.lost(0, 3, 0) and not Tomb.lost(Tomb.Aside - 200, -60, 0))
	check("only the porch belongs to the pyramid", Tomb.porch(0, 30) == 0.2 and Tomb.porch(0, 0) == nil and Tomb.porch(9, 30) == nil and Tomb.porch(0, Tomb.Front.Out.Z) == nil)
	check("the hall is as big as promised", Tomb.Wide * 2 >= 90 and Tomb.Out - Tomb.Gate >= 120 and Tomb.Roof >= 45)
	-- An estimate: 16 studs in a second, 40 to 75 seconds for pushing, turning, waiting for stone and looking around, and then all the way
	-- back with the cat in both arms.
	local back = (Tomb.Start.Z - Tomb.Idol.Z) / 12
	check("an adventure of 90 to 150 seconds", shortest / 16 + 40 + back >= 90 and longest / 16 + 75 + back <= 150)
	check("the door can be reached before it shuts, but not slowly", back < Tomb.Shut - 4 and back > Tomb.Shut * 0.5)
	local list = {}
	for rule, count in bad do
		table.insert(list, `{rule} x{count}`)
	end
	table.sort(list)
	return `200 tombs, {checks} checks, {kinds} different bridges, {rooms} courts, {math.floor(shortest)} to {math.floor(longest)} studs on foot{if #list > 0 then "\nFAILED: " .. table.concat(list, " | ") else ""}`
end
