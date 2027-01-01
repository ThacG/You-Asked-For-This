--!strict
-- Wave seven, the things to bring home: trophy, turtle, treasure map and robot dog. Pure rules on real maps without parts. What the
-- server does with them is in wave7-tales.
return function(Layout: any, creatures: any, shared: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local Tales, Toys, Tricks = shared.Tales, shared.Toys, shared.Tricks.List
	local Grid = require(creatures.Grid) :: any
	local NAMES = { "Trophy", "Turtle", "TreasureMap", "RobotDog" }

	-- Everywhere the game has to know them
	for _, name in NAMES do
		check(`{name} is a target`, table.find(shared.Contract.targets, name))
		check(`{name} has a size that fits two arms`, shared.Fit.Rows.Targets[name] and shared.Fit.Rows.Targets[name].high <= 4.5 and shared.Fit.Rows.Targets[name].wide <= 4.5)
		check(`{name} has tips`, shared.RunText.TargetTips[name] and #shared.RunText.TargetTips[name] == 4)
		check(`{name} can talk`, shared.RunText.Pets[name] and shared.RunText.Pets[name].Talk)
		check(`{name} has a trick`, Tricks[name])
		check(`{name} waits for its model`, table.find(shared.Unfinished.Target, name))
	end
	for word, id in { trophy = "Trophy", cup = "Trophy", medal = "Trophy", winner = "Trophy", goldmedal = "Trophy", ["gold medal"] = "Trophy", turtle = "Turtle", tortoise = "Turtle", slow = "Turtle",
		map = "TreasureMap", chest = "TreasureMap", ["treasure map"] = "TreasureMap", xmark = "TreasureMap", treasure = "TreasureMap",
		robodog = "RobotDog", robotpet = "RobotDog", ["toy robot"] = "RobotDog", ["robot dog"] = "RobotDog" } do
		local got = shared.Blanks.match("Target", word)
		check(`{word} means {id}, not {tostring(type(got) == "table" and got.id or got)}`, (if type(got) == "table" then got.id else got) == id)
	end

	local function points(list: { any }): { any }
		local spots = {}
		for _, spot in list do
			table.insert(spots, { x = spot.x, z = spot.z })
		end
		return spots
	end
	local function far(a: any, b: any): number
		return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	end

	-- The race can be run by one person, in every shape of the map
	local short, crosses = 0, 0
	for seed = 1, 25 do
		local plan = Layout.plan(seed)
		local floor, spots = Grid.new(Layout, plan, 1), points(plan.loot)
		local from = spots[seed % #spots + 1]
		local flags = Tales.flags(floor, from, spots, Random.new(seed))
		short += if #flags < 5 then 1 else 0
		check(`seed {seed}: at least three flags`, #flags >= 3)
		local at = from
		for i, flag in flags do
			check(`seed {seed}: flag {i} stands on open ground`, Grid.open(floor, flag.x, flag.z))
			check(`seed {seed}: flag {i} is away from the capsule`, far(flag, { x = 0, z = 0 }) > 30)
			check(`seed {seed}: flag {i} can be reached in time by one person`, (Tales.walk(floor, at, flag) or 999) / 16 < flag.time)
			check(`seed {seed}: flag {i} is not for free`, far(at, flag) > 6)
			for j = 1, i - 1 do
				check(`seed {seed}: flags {i} and {j} apart`, far(flag, flags[j]) > Tricks.Trophy.apart)
			end
			at = flag
		end
		local cross = Tales.cross(floor, from, spots, Random.new(seed))
		crosses += if cross then 1 else 0
		if cross then
			local way = Tales.walk(floor, from, cross) or 0
			check(`seed {seed}: the cross is a walk away`, way > 25 and way < 260)
			local now = cross
			for i = 1, 10 do
				local moved = Tales.drift(floor, now, Random.new(seed * 20 + i))
				check(`seed {seed}: the cross moves only a little`, far(moved, now) <= Tricks.TreasureMap.drift + 0.01)
				check(`seed {seed}: and stays where somebody can dig`, Grid.open(floor, moved.x, moved.z) and Tales.walk(floor, from, moved) ~= nil and far(moved, { x = 0, z = 0 }) > 29)
				now = moved
			end
		end
	end
	check(`five flags nearly everywhere, {short} of 25 had fewer`, short <= 2)
	check("a cross in every map", crosses == 25)

	-- The trophy
	do
		local flags = {}
		for i = 1, 5 do
			flags[i] = { x = i * 30, z = 60, time = 6 }
		end
		local race = Tales.race()
		check("no flag is lit before the bell", Tales.run(race, flags, { { id = 1, x = 30, z = 60 } }, 0.1) == nil and race.at == 0)
		check("the bell starts it", Tales.ring(race, flags) and race.at == 1)
		check("nobody rings twice", not Tales.ring(race, flags))
		check("the wrong flag does not count", Tales.run(race, flags, { { id = 1, x = 60, z = 60 } }, 0.1) == nil)
		-- four people, each at a flag of their own
		local crew = {}
		for i = 1, 5 do
			crew[i] = { id = i, x = i * 30, z = 60 }
		end
		local said, winner = {}, nil
		for _ = 1, 5 do
			local event, who = Tales.run(race, flags, crew, 0.1)
			table.insert(said, event)
			winner = who
		end
		check("a crew that split up is through at once", table.concat(said, " ") == "Flag Flag Flag Flag Won" and race.won)
		check("the last one wins", winner == 5)
		check("it is won only once", Tales.run(race, flags, crew, 0.1) == nil and not Tales.ring(race, flags))

		race = Tales.race()
		Tales.ring(race, flags)
		local late, time = nil, 0
		while not late and time < 60 do
			time += 0.1
			late = Tales.run(race, flags, {}, 0.1)
		end
		check("too slow", late == "Late" and math.abs(time - 6 - Tricks.Trophy.start) < 0.3)
		check("the bell needs a moment", not Tales.ring(race, flags))
		Tales.run(race, flags, {}, Tricks.Trophy.rest + 0.1)
		check("then once more from the first flag", Tales.ring(race, flags) and race.at == 1)
	end

	-- The turtle
	do
		local state = Tales.turtle()
		check("it walks slowly", Tales.plod(state, false, 0.1) == Tricks.Turtle.pace)
		local pace, event = Tales.plod(state, true, 0.1)
		check("head in", pace == 0 and event == "Hide")
		local hidden, peeks = 0, 0
		for _ = 1, 100 do
			local go, said = Tales.plod(state, true, 0.1)
			hidden += if go == 0 then 0.1 else 0
			peeks += if said == "Peek" then 1 else 0
		end
		check(`for six seconds, not {hidden}`, math.abs(hidden - 6) < 0.3 and peeks == 1)
		-- with something scary beside it all the time it still gets on
		local way = 0
		for _ = 1, 600 do
			way += Tales.plod(state, true, 0.1) * 0.1
		end
		check(`a monster that stays cannot stop it for good, {way} studs a minute`, way > 80)
		state = Tales.turtle()
		state.fast = 20
		check("a salad makes it faster", Tales.plod(state, false, 0.1) > Tricks.Turtle.pace * 1.5)
		for _ = 1, 210 do
			Tales.plod(state, false, 0.1)
		end
		check("for a while", Tales.plod(state, false, 0.1) == Tricks.Turtle.pace)
	end
	for seed = 1, 12 do -- it always finds home
		local plan = Layout.plan(seed)
		local floor = Grid.new(Layout, plan, 1)
		local start = plan.loot[seed % #plan.loot + 1]
		local led, state, time = Toys.led(start.x, start.z), Tales.turtle(), 0
		while led.z > -3 and time < 400 do
			time += 0.1
			Toys.home(led, floor, { x = 0, z = -6 }, Tales.plod(state, false, 0.1), time, 0.1)
		end
		check(`seed {seed}: the turtle is home after {math.floor(time)} s`, time < 150)
	end

	-- The map
	check("folded it shows nothing", not Tales.reads(false, 0, 3))
	check("with somebody to lead them it shows the cross", Tales.reads(true, 16, 1))
	check("alone it does not while walking", not Tales.reads(true, 8, 0))
	check("alone it does while standing still", Tales.reads(true, 0, 0))

	-- The robot dog
	do
		local state = Tales.spring()
		check("without a key it fetches nothing", not Tales.fetches(state))
		Tales.wind(state)
		check("wound up it does", Tales.fetches(state))
		state.rest = Tricks.RobotDog.every
		check("one thing at a time", not Tales.fetches(state))
		local said, time = {}, 0
		for _ = 1, 900 do
			time += 0.1
			local event = Tales.unwind(state, 0.1)
			if event then
				table.insert(said, `{event} {math.round(time)}`)
			end
		end
		check(`it warns before it stops: {table.concat(said, ", ")}`, table.concat(said, ", ") == `Low {Tricks.RobotDog.winds - Tricks.RobotDog.low}, Stop {Tricks.RobotDog.winds}`)
		check("out of spring", not Tales.fetches(state))
		Tales.wind(state)
		check("and it can be wound again", Tales.fetches(state))
	end

	for _, rule in failed do
		print(`failed: {rule}`)
	end
	return `{checks - #failed} passed, {#failed} failed`
end
