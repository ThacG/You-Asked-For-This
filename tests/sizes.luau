--!strict
-- How big a monster is. Without a part: the rules of the dice, the desk and the numbers. With one: a few rounds against every monster
-- at one size. part: "small a", "big c" and so on, so that no run takes long.
return function(maps: { [string]: any }, creatures: any, Smash: any, Fit: any, hunters: any, part: string?): string
	local Sizes, Kinds = require(creatures.Sizes) :: any, require(creatures.Kinds) :: any
	local Huge = (require(game:GetService("ReplicatedStorage").Run.Huge) :: any).List
	local names = {}
	for name in Kinds.List do
		table.insert(names, name)
	end
	table.sort(names)
	-- The newest stand at the end, so that everybody else stays in the group and on the map they were tried on
	for _, new in { "Loafer", "Snowman", "Tiger", "Gingerbread", "Gnome", "Tornado", "Octopus", "Frog", "Grandma", "Crocodile", "Santa", "Rat", "Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob" } do
		table.remove(names, table.find(names, new))
		table.insert(names, new)
	end
	if part then
		local size, letter = string.match(part, "^(%a+) (%a)$")
		local group, share = {}, (string.byte(letter :: string) - 97)
		for i, name in names do
			if i % 4 == share then
				table.insert(group, name)
			end
		end
		local map = if share % 2 == 0 then maps.shop else maps.maze
		return hunters(map, creatures, Smash, nil, nil, if size == "small" then "Small" else "Big", group, 8)
	end
	local log, failed, passed = {}, 0, 0
	local function test(name: string, run: () -> ())
		local ok, err = pcall(run)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(log, `{name}: {err}`)
		end
	end
	test("the chances add up, and deeper down they are bigger", function()
		local before = 0
		for depth = 1, 40 do
			local chances, sum = Sizes.chances(depth), 0
			for _, name in Sizes.Order do
				assert(chances[name] > 0, `{name} at depth {depth}: {chances[name]}`)
				sum += chances[name]
			end
			assert(math.abs(sum - 100) < 1e-6, `depth {depth}: {sum}`)
			assert(chances.Huge + chances.Giant >= before, `depth {depth}: fewer huge ones`)
			before = chances.Huge + chances.Giant
		end
		local first = Sizes.chances(1)
		assert(first.Usual > 50 and first.Giant <= 2, "too much at the first depth")
	end)
	test("every size fits where it is, everywhere and for everybody", function()
		for place, here in Fit.Rows.Places do
			for id, body in Fit.Rows.Monsters do
				local base = Fit.monster(place, id)
				for _, want in Sizes.Order do
					for seed = 1, 6 do
						local one = Sizes.roll(base, place, 3, seed, want)
						local again = Sizes.roll(base, place, 3, seed, want)
						assert(one.scale == again.scale and one.size == again.size and one.build == again.build, "the same seed gives another size")
						assert(one.id == base.id and one.build > 0.85 and one.build < 1.2, `{id}: {one.build}`)
						assert(one.scale * body.high <= Sizes.Tallest + 0.5, `{id} is {one.scale * body.high} high`)
						if one.form == "Outside" then
							assert(Sizes.Walkers[id] or Huge[id], `{id} has no legs to stomp with`)
							assert(id == "Kaiju" or Huge[id] or one.scale >= 3, `{id} waits outside at {one.scale}`)
							assert(here.has.Roof, place)
						else
							assert(body.high * one.scale <= here.high + 0.01 and body.wide * one.scale <= here.wide + 0.01, `{want} {id} gets stuck in {place}`)
							assert(one.scale >= 0.5, `{id} is {one.scale}`)
						end
					end
				end
			end
		end
	end)
	test("all sizes come, and some are bigger than the kaiju", function()
		local seen, tallest, small = {}, 0, math.huge
		for seed = 1, 600 do
			local one = Sizes.roll(Fit.monster("Forest", names[seed % #names + 1]), "Forest", 6, seed)
			seen[one.size] = (seen[one.size] or 0) + 1
			local high = one.scale * Fit.Rows.Monsters[one.id].high
			tallest, small = math.max(tallest, high), math.min(small, high)
		end
		for _, name in Sizes.Order do
			assert((seen[name] or 0) >= 15, `{name} came {seen[name] or 0} times in 600`)
		end
		assert(tallest > Fit.Rows.Monsters.Kaiju.high and small < 4.5, `from {small} to {tallest}`)
	end)
	test("a wish is a wish", function()
		assert(Sizes.word("a GIANT zombie") == "Giant" and Sizes.word("tiny bear") == "Small" and Sizes.word("bear") == nil and Sizes.word(5) == nil, "words")
		assert(Sizes.roll(Fit.monster("Supermarket", "Zombie"), "Supermarket", 1, 9, "Giant").size == "Giant", "a giant zombie")
		assert(Sizes.roll(Fit.monster("Supermarket", "Ghost"), "Supermarket", 1, 9, "Giant").size == "Big", "a ghost cannot stomp")
	end)
	test("size changes what it can do, and never the shared row", function()
		for _, name in names do
			local row = Kinds.List[name]
			local run, warn = row.run, row.attack.warn
			local small, big = Sizes.row(row, 0.65), Sizes.row(row, 1.6)
			assert(row.run == run and row.attack.warn == warn, "the row changed")
			assert(small.run >= row.run and big.run < row.run and small.run <= math.max(row.run, 20.5), `{name} runs {small.run} and {big.run}`)
			assert(small.attack.warn >= math.min(0.4, warn) and big.attack.warn >= warn, `{name} warns {small.attack.warn}`)
			assert(small.body == row.body and big.body >= row.body and big.body <= 6, `{name} is {big.body} wide`)
			assert(small.attack.reach < row.attack.reach and big.attack.reach > row.attack.reach, name)
			local power = Fit.Rows.Monsters[name].power
			assert(Sizes.power(power, "Small") <= 1 and Sizes.power(power, "Giant") == 4 and Sizes.power(power, "Usual") == power, name)
			assert(Sizes.power(power, "Big") == (if power == 0 then 1 else 3), name)
		end
		assert(Sizes.hurt(0.6) < 1 and Sizes.hurt(1) == 1 and Sizes.hurt(1.6) > 1 and Sizes.hurt(10) <= 1.35, "damage")
	end)
	test("quiet steps do not carry as far", function()
		local Brain, Stimuli = require(creatures.Brain) :: any, require(creatures.Stimuli) :: any
		local function heard(quiet: number?): (boolean, boolean)
			local noises = Stimuli.new()
			Brain.footsteps({ now = 1, noises = noises, people = { { id = 1, x = 0, z = 0, speed = 21, crouched = false, quiet = quiet } } })
			local list = Stimuli.heard(noises, 40, 0, 0)
			local close = Stimuli.heard(noises, 10, 0, 0)
			return list[1] ~= nil, close[1] ~= nil and close[1].sprint == true
		end
		local far, sprint = heard(nil)
		assert(far and sprint, "a sprint is not heard")
		far, sprint = heard(0.6)
		assert(not far and sprint, "quiet soles are as loud as others, or no longer count as running")
	end)
	table.insert(log, `{passed} passed, {failed} failed`)
	return table.concat(log, "\n")
end
