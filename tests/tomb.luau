--!strict
-- The pyramid's rules for many seeds: there is always a safe way over the bridge, both mirrors start wrong and can be put right, and the
-- floor is where people stand.
return function(Tomb: any): string
	local bad: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			bad[rule] = (bad[rule] or 0) + 1
		end
	end
	local different = {}
	for seed = 1, 400 do
		local data, again = Tomb.data(seed), Tomb.data(seed)
		local word, reach = "", { true, true, true }
		for row = 1, 3 do
			local loose, new = 0, { false, false, false }
			for column = 1, 3 do
				local index = (row - 1) * 3 + column
				check("same seed, same stones", data.loose[index] == again.loose[index])
				word ..= if data.loose[index] then "x" else "."
				if data.loose[index] then
					loose += 1
				else
					new[column] = reach[column] or reach[column - 1] or reach[column + 1] or false
				end
			end
			reach = new
			check("every row has a trap", loose >= 1)
			check("and a safe stone", loose <= 2)
		end
		check("a safe way across", reach[1] or reach[2] or reach[3])
		different[word] = true
		for i = 1, 2 do
			check("mirrors start wrong", data.turns[i] % 4 ~= 0)
		end
	end
	local kinds = 0
	for _ in different do
		kinds += 1
	end
	check("bridges differ", kinds >= 20)
	for i = 1, 2 do
		for turns = 0, 3 do
			local way, far = Tomb.beam(i, turns)
			local tip = Tomb.Mirrors[i] + way * far
			check("light stays in the room", math.abs(tip.X) <= Tomb.Wide and tip.Z >= Tomb.Back and tip.Z <= Tomb.Front and far > 1)
			check("only the right turn meets the sun", ((tip - Tomb.Sun).Magnitude < 0.1) == (turns == 0))
		end
		local plate, pot = Tomb.Plates[i], Tomb.Pots[i]
		check("plates stand on a floor", Tomb.floor(plate.X, plate.Z) == Tomb.Floor and Tomb.floor(pot.X, pot.Z) == Tomb.Floor)
		check("mirrors stand on the platform", Tomb.floor(Tomb.Mirrors[i].X, Tomb.Mirrors[i].Z) == Tomb.High)
	end
	for z = Tomb.Out, Tomb.Rim, -1 do
		check("a floor all the way", Tomb.floor(0, z) == Tomb.Floor)
	end
	for _, z in Tomb.Rows do
		for _, x in Tomb.Columns do
			check("stones lie on the bridge", Tomb.stone(x, z) ~= nil and math.abs(x) + 1.5 <= Tomb.Bridge and z - 1.5 >= Tomb.Rim and z + 1.5 <= Tomb.Edge)
		end
	end
	check("people land on a floor", Tomb.floor(Tomb.Landing.X, Tomb.Landing.Z) == Tomb.Floor)
	check("too wide to jump", Tomb.Shelf - Tomb.Rim >= 8 and Tomb.floor(15, -5) == Tomb.Pit)
	check("inside and outside", Tomb.inside(0, 3, 25) and Tomb.inside(20, 5, -20) and not Tomb.inside(0, 3, 33) and not Tomb.inside(27, 3, 0) and Tomb.floor(0, 40) == nil)
	local list = {}
	for rule, count in bad do
		table.insert(list, `{rule} x{count}`)
	end
	return `400 pyramids, {checks} checks, {kinds} different bridges{if #list > 0 then "\nFAILED: " .. table.concat(list, " | ") else ""}`
end
