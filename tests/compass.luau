--!strict
-- The strip on top of the run screen: the sums, what the crew may know about the target, and what somebody pointed out.
return function(Compass: any, Seeking: any, Pings: any): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local function turn(a: number, b: number): number
		return math.abs(Compass.turn(a, b))
	end

	-- The sums. Ahead of the door is north, and who looks there has east, -X in the world, on the right hand.
	check("north", Compass.bearing(0, 10) == 0)
	check("east", math.abs(Compass.bearing(-10, 0) - 90) < 1e-6)
	check("south", math.abs(Compass.bearing(0, -10) - 180) < 1e-6)
	check("west", math.abs(Compass.bearing(10, 0) - 270) < 1e-6)
	check("turns the short way", Compass.turn(350, 10) == 20 and Compass.turn(10, 350) == -20)
	for angle = -180, 180, 5 do
		local x, side = Compass.spot(angle)
		check("marks stay on the strip", x >= -1 and x <= 1)
		check("out of view waits at the right end", if math.abs(angle) <= Compass.View then side == 0 else side == (if angle < 0 then -1 else 1) and x == side)
		for half = 35, 175, 10 do
			local from, to, wait = Compass.zone(angle, half)
			if from and to then
				check("a zone stays on the strip", from >= -1 and to <= 1 and to > from and wait == 0)
			else
				check("a zone out of view waits", wait ~= 0 and math.abs(angle) - half >= Compass.View - 1e-6)
			end
		end
	end
	check("all around", select(2, Compass.zone(100, 180)) == 1)
	check("floors", Compass.level(18) == 1 and Compass.level(-18) == -1 and Compass.level(5) == 0)
	check("whole metres", Compass.far(41.9) == "41 m")
	local random = Random.new(5)
	for _ = 1, 400 do
		local marks = {}
		for i = 1, random:NextInteger(1, 9) do -- capsule, task, three colleagues, four pings
			marks[i] = { at = random:NextNumber(0, 464), wide = if i <= 2 then 62 else 26 }
			if random:NextNumber() < 0.4 then
				marks[i].at = if random:NextNumber() < 0.5 then 0 else 464
			end
		end
		Compass.spread(marks, 464, 3)
		for i, a in marks do
			check("on the strip", a.at - a.wide / 2 >= -1e-6 and a.at + a.wide / 2 <= 464 + 1e-6)
			for j = i + 1, #marks do
				check("no mark covers another", math.abs(a.at - marks[j].at) >= (a.wide + marks[j].wide) / 2 - 1e-6)
			end
		end
	end
	local calm = { { at = 100, wide = 30 }, { at = 200, wide = 30 } }
	Compass.spread(calm, 464, 3)
	check("marks with room stay where they are", calm[1].at == 100 and calm[2].at == 200)

	-- What the crew knows.
	local function mate(x: number, z: number, sees: boolean?, y: number?): any
		return { x = x, y = y or 0, z = z, sees = sees == true }
	end
	for seed = 1, 300 do
		local dice = Random.new(seed)
		local target = { x = dice:NextNumber(-170, 170), y = 0, z = dice:NextNumber(60, 340) }
		local hunt = Seeking.new(dice, 100)
		local far = mate(target.x + 150 * (if target.x > 0 then -1 else 1), target.z)
		for now = 100, 159, 1 do
			Seeking.step(hunt, now, target, { far }, 140)
			check("nothing in the first minute", hunt.known == nil and hunt.circle == nil and Seeking.zone(hunt, 1, far) == nil)
		end
		Seeking.step(hunt, 160, target, { far }, 140)
		check("still not known", hunt.known == nil)
		local circle = hunt.circle
		check("the target is in the circle", circle ~= nil and math.sqrt((circle.x - target.x) ^ 2 + (circle.z - target.z) ^ 2) <= Seeking.Round)
		for id = 1, 4 do
			local from = { x = dice:NextNumber(-180, 180), y = 0, z = dice:NextNumber(0, 360) }
			local zone = Seeking.zone(hunt, id, from)
			check("a hint after a minute", zone ~= nil)
			check("never a narrow one", zone.half >= 35 and zone.way % 5 == 0 and zone.half % 5 == 0)
			check("it is the right way", zone.half == 180 or turn(zone.way, Compass.bearing(target.x - from.x, target.z - from.z)) <= zone.half + 1e-6)
			local fields = 0
			for key in zone do
				fields += 1
				check("nothing else leaves", key == "way" or key == "half" or key == "level")
			end
			check("three numbers", fields == 3)
			-- Wherever in the circle it is, the same message. So nobody can work out more than the circle.
			local moved = { x = circle.x + 20, y = 0, z = circle.z - 30 }
			Seeking.step(hunt, 161, moved, { far }, 140)
			local again = Seeking.zone(hunt, id, from)
			if hunt.circle == circle and hunt.known == nil then
				check("it says nothing about the target itself", again.way == zone.way and again.half == zone.half and again.level == zone.level)
			end
			Seeking.step(hunt, 161, target, { far }, 140)
		end
	end
	-- The circle alone never says where: over many hunts the target is as often in its outer half as it should be.
	local outer, all = 0, 0
	for seed = 1, 2000 do
		local hunt = Seeking.new(Random.new(seed), 0)
		Seeking.step(hunt, 60, { x = 0, y = 0, z = 200 }, { mate(0, 0) }, 140)
		local gap = math.sqrt(hunt.circle.x ^ 2 + (hunt.circle.z - 200) ^ 2)
		all += 1
		outer += if gap > 40 then 1 else 0
	end
	check("the middle of the circle is no hint", outer / all > 0.55)

	local target = { x = 0, y = 0, z = 200 }
	local hunt = Seeking.new(Random.new(1), 0)
	Seeking.step(hunt, 1, target, { mate(0, 50) }, 140)
	check("far away it is unknown", hunt.known == nil)
	Seeking.step(hunt, 2, target, { mate(0, 50), mate(0, 165) }, 140)
	check("one of them close by is enough", hunt.known ~= nil and hunt.fresh)
	hunt = Seeking.new(Random.new(1), 0)
	Seeking.step(hunt, 1, target, { mate(0, 100, true) }, 140)
	check("seen from afar", hunt.known ~= nil)
	hunt = Seeking.new(Random.new(1), 0)
	Seeking.step(hunt, 1, target, { mate(0, 100, true) }, 60)
	check("not in the dark", hunt.known == nil)
	Seeking.step(hunt, 2, target, { mate(0, 190, false, 18) }, 140)
	check("not through the ceiling", hunt.known == nil)
	Seeking.step(hunt, 3, target, { mate(0, 190, true) }, 140, true)
	check("not while there are doubles", hunt.known == nil)
	Seeking.step(hunt, 4, target, { mate(0, 190) }, 140)
	Seeking.step(hunt, 5, { x = 90, y = 0, z = 300 }, { mate(0, 150) }, 140)
	check("remembered where it was, not where it is", hunt.known.x == 0 and hunt.known.z == 200 and not hunt.fresh)
	check("no hint while something is known", Seeking.zone(hunt, 1, mate(0, 0)) == nil)
	Seeking.step(hunt, 6, { x = 90, y = 0, z = 300 }, { mate(0, 192) }, 140)
	check("gone when somebody gets there", hunt.known == nil and hunt.circle == nil)
	Seeking.step(hunt, 50, { x = 90, y = 0, z = 300 }, { mate(0, 0) }, 140)
	check("then the minute begins again", hunt.circle == nil)
	Seeking.step(hunt, 67, { x = 90, y = 0, z = 300 }, { mate(0, 0) }, 140)
	check("and the hint comes back", hunt.circle ~= nil)
	local was = hunt.circle
	Seeking.step(hunt, 68, { x = -150, y = 0, z = 100 }, { mate(0, 0) }, 140)
	check("a new circle when it has run away", hunt.circle ~= was and math.abs(hunt.circle.x + 150) <= Seeking.Round)
	Seeking.reveal(hunt, { x = 5, y = 6, z = 7 })
	check("a clue tells", hunt.known.x == 5 and hunt.circle == nil)
	Seeking.step(hunt, 69, nil, { mate(0, 0) }, 140)
	check("nothing to look for", hunt.known == nil and hunt.circle == nil and hunt.since == 69)
	Seeking.step(hunt, 70, target, {}, 140) -- everybody has left
	check("nobody there", hunt.known == nil)
	for round_ = 1, 5 do -- the next contract knows nothing of the one before
		local fresh = Seeking.new(Random.new(round_), 1000)
		check("a new contract starts blank", fresh.known == nil and fresh.circle == nil and next(fresh.skews) == nil and Seeking.zone(fresh, 1, mate(0, 0)) == nil)
		Seeking.step(fresh, 1060, target, { mate(0, 0) }, 140)
		check("and works again", Seeking.zone(fresh, 1, mate(0, 0)) ~= nil)
	end

	-- Pings.
	local function at(x: number): any
		return { X = x, Y = 0, Z = 0 }
	end
	Pings.clear()
	Pings.add("a", at(1), 10)
	Pings.add("a", at(2), 12)
	check("one for one thing", #Pings.live(0) == 1 and Pings.live(0)[1].x == 2)
	check("they end", #Pings.live(12) == 0 and #Pings.live(0) == 0)
	for i = 1, 9 do
		Pings.add(i, at(i), 20)
	end
	check("not too many", #Pings.live(0) == Pings.Most and Pings.live(0)[Pings.Most].x == 9)
	Pings.clear()
	Pings.thing("who", 7, { { id = 6, position = at(6) }, { id = 7, position = at(7) } }, 100)
	check("a thing somebody points at", #Pings.live(100) == 1 and Pings.live(100)[1].x == 7 and Pings.live(100)[1].till == 100 + Pings.Lasts)
	Pings.clear()
	check("gone with the contract", #Pings.live(0) == 0)

	local broken = {}
	for rule, n in failed do
		table.insert(broken, `{rule} ({n})`)
	end
	return `{checks} checks, {#broken} failed {table.concat(broken, ", ")}`
end
