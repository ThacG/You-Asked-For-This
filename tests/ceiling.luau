--!strict
-- The ceiling of the cavern: who it hears, when it comes down, and that a stone never closes the way.
return function(run: any, server: any, _: any, maze: any): string
	local C = require(run.Ceiling)
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass and #failed < 20 then
			table.insert(failed, rule)
		end
	end
	local function near(a: number, b: number): boolean
		return math.abs(a - b) < 1e-6
	end

	-- Noise and quiet
	local ears = C.new()
	for _ = 1, 300 do
		check("silence stays silent", not C.step(ears, 0.1) and ears.level == 0)
	end
	local function run1(crew: number): number -- how long one person can run
		local state, seconds = C.new(), 0
		while seconds < 100 do
			seconds += 0.1
			C.hear(state, "A", 0, 60, C.Gain.Sprint * 0.1 * C.share(crew))
			if C.step(state, 0.1) then
				break
			end
		end
		return seconds
	end
	check(`{run1(1)} s of running alone`, run1(1) > 6 and run1(1) < 12)
	check("one of four can run longer", run1(4) > run1(1) * 1.8)
	local bursts, most = C.new(), 0
	for i = 1, 1200 do -- three seconds of running, five of walking, for two minutes
		if i % 80 < 30 then
			C.hear(bursts, "A", 0, 60, C.Gain.Sprint * 0.1)
		end
		check("short runs are fine", not C.step(bursts, 0.1))
		most = math.max(most, bursts.level)
	end
	check("but they are heard", most > 30)
	C.hear(ears, "A", 0, 60, 50)
	check("restless at 50", C.stage(ears.level) == 2 and C.stage(0) == 1 and C.stage(75) == 3 and C.stage(100) == 3)
	for _ = 1, 100 do
		C.step(ears, 0.1)
	end
	check("quiet empties it", ears.level < 1)
	check("jumping is not heard", C.landing(7.2) == 0 and C.landing(8.5) == 0)
	check("a deep fall is", C.landing(16) > 10 and C.landing(300) == 24)
	C.hear(ears, "A", 0, 60, 0)
	check("nothing is nothing", ears.heard > 0)

	-- The loudest
	local state = C.new()
	C.hear(state, "A", 0, 60, 5)
	C.hear(state, "B", 40, 90, 12)
	check("the loudest first", C.loudest(state)[1].x == 40 and #C.loudest(state) == 2)
	C.hear(state, "A", 0, 61, 9)
	check("it adds up, and follows them", C.loudest(state)[1].z == 61)
	local quick = C.new()
	for _ = 1, 600 do -- a fast server counts in very small steps
		C.hear(quick, "A", 0, 60, 0.05)
		C.step(quick, 1 / 60)
	end
	check("small steps are remembered, too", #C.loudest(quick) == 1)
	C.fell(state)
	check("afterwards it starts low, and has forgotten who it was", state.level == C.Left and state.falls == 1 and #C.loudest(state) == 0)
	check("deeper means more stones", C.stones(1) == 2 and C.stones(5) == 4 and C.stones(99) == 7)
	for depth = 1, 30 do
		check("never fewer", C.stones(depth + 1) >= C.stones(depth))
	end
	check("time to step aside", C.Warn >= 1.6 and C.Hurts < 50)

	-- Where stones fall
	for seed = 1, 400 do
		local random = Random.new(seed)
		local x, z = random:NextNumber(-150, 150), random:NextNumber(0, 300)
		local spots = C.spots({ { x = x, z = z, loud = 9 }, { x = 0, z = 100, loud = 2 } }, 5, random, function()
			return true
		end)
		check("there are stones", #spots == 5 or #spots > 2)
		check("on the loudest who is not safe", if C.safe(x, z) then spots[1].x == x and spots[1].z == z else spots[1].z == 100)
		for i, one in spots do
			check("never at the capsule", one.x ^ 2 + one.z ^ 2 >= 30 ^ 2)
			for j = 1, i - 1 do
				check("room between them", (one.x - spots[j].x) ^ 2 + (one.z - spots[j].z) ^ 2 >= 64)
			end
		end
	end
	check("nobody outside, no stones", #C.spots({ { x = 0, z = 5, loud = 9 } }, 5, Random.new(1), function()
		return true
	end) == 0 and #C.spots({}, 5, Random.new(1), function()
		return true
	end) == 0)

	-- Rubble in real caverns: everything that could be reached still can, pile after pile.
	local layout, piles, refused = require(server.Backrooms.Maze).of("Cavern"), 0, 0
	local block = C.Block
	for seed = 1, 12 do
		local plan, random = layout.plan(seed), Random.new(seed)
		local body, step, side, half = layout.Body.Player, layout.Step, layout.Side, layout.Half
		local before, count = layout.walk(plan, body), 0
		local ids = {}
		for id in before do
			table.insert(ids, id)
		end
		table.sort(ids)
		local laid = {}
		for _ = 1, 60 do
			if count >= C.Most then
				break
			end
			local id = ids[random:NextInteger(1, #ids)]
			local x, z = ((id - 1) % side) * step - half, (id - 1) // side * step
			local solid, free = {}, C.safe(x, z)
			for _, list in { plan.walls, plan.things } do
				for _, one in list do
					if math.abs(one.x - x) < one.w / 2 + 20 and math.abs(one.z - z) < one.d / 2 + 20 then
						table.insert(solid, one)
						free = free and not (math.abs(one.x - x) < (one.w + block.w) / 2 - 0.5 and math.abs(one.z - z) < (one.d + block.d) / 2 - 0.5)
					end
				end
			end
			if not free then
				continue
			elseif not C.stays(x, z, solid, body) then
				refused += 1
				continue
			end
			count += 1
			local thing = { kind = "StoneRubble", room = 1, x = x, z = z, w = block.w, d = block.d, h = block.h, turn = 0 }
			table.insert(plan.things, thing)
			table.insert(laid, thing)
		end
		piles += count
		local after, lost = layout.walk(plan, body), 0
		for _, id in ids do
			if not after[id] then
				local x, z = ((id - 1) % side) * step - half, (id - 1) // side * step
				local under = false
				for _, one in laid do
					under = under or (math.abs(one.x - x) <= one.w / 2 + body and math.abs(one.z - z) <= one.d / 2 + body)
				end
				lost += if under then 0 else 1
			end
		end
		check(`cavern {seed}: {lost} places cut off`, lost == 0)
	end
	check(`{piles} piles, {refused} refused`, piles > 60 and refused > 5)
	-- A doorway is never closed.
	local door = { { x = -20, z = 0, w = 31.5, d = 1 }, { x = 20, z = 0, w = 31.5, d = 1 } }
	check("a doorway stays open", not C.stays(0, 0, door, 2) and not C.stays(1, 2, door, 2) and C.stays(0, 12, door, 2))
	return `{checks - #failed}/{checks} passed, {piles} piles of rubble laid, {refused} refused{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
