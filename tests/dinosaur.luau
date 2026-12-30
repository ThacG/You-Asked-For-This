--!strict
-- Plays the dinosaur, alone and in whole contracts with bots and the chicken, without parts or players. Run it in Studio.
-- Pass the server's Shop Layout module and its Creatures folder. only: play the contracts with this word in their name, so parts can run side by side.
-- Smash: the server's module of that name. With it the bots' shops can be wrecked.
return function(Layout: any, creatures: any, count: number?, trace: { string }?, only: string?, Smash: any?): string
	local Grid, Stimuli = require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Brain, Chicken, Dinosaur = require(creatures.Brain) :: any, require(creatures.Chicken) :: any, require(creatures.Dinosaur) :: any
	local failed: { string } = {}
	local checks = 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local DT = 1 / 20
	local DOOR = { x = 0, z = 0 }

	local shops: { [number]: any } = {}
	local function shop(seed: number): any
		if not shops[seed] then
			local plan = Layout.plan(seed)
			local floor = Dinosaur.floor(Layout, plan)
			local rooms, spots = {}, {}
			for _, room in plan.rooms do
				local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
				if id then
					table.insert(rooms, Grid.at(floor, id))
				end
			end
			for _, list in { plan.loot, plan.food, plan.hides } do
				for _, spot in list do
					table.insert(spots, spot)
				end
			end
			shops[seed] = { plan = plan, big = floor, small = Grid.new(Layout, plan, 2), rooms = rooms, spots = spots }
		end
		return shops[seed]
	end
	local function world(seed: number, crew: number): any
		local here = shop(seed)
		return { floor = here.big, now = 0, people = {}, noises = Stimuli.new(), crew = crew, depth = 1, food = here.plan.food, hides = here.plan.hides, spots = here.spots, rooms = here.rooms, lures = {} }
	end
	local slowest, thinking, thoughts = 0, 0, 0
	local function think(w: any, mind: any)
		local start = os.clock()
		Dinosaur.think(mind, w)
		local took = os.clock() - start
		slowest, thinking, thoughts = math.max(slowest, took), thinking + took, thoughts + 1
	end
	local function play(w: any, mind: any, seconds: number, act: (number) -> boolean?): number?
		local nextThink, stop = w.now, w.now + seconds
		while w.now < stop do
			w.now += DT
			if act(w.now) then
				return w.now
			end
			if w.now >= nextThink then
				nextThink = w.now + 0.2
				Brain.footsteps(w)
				think(w, mind)
			end
			Dinosaur.move(mind, w, DT)
		end
		return nil
	end

	-- 1. Left alone it patrols the shop and stays away from the capsule.
	for i, nature in Dinosaur.Order do
		local w = world(i, 1)
		local plan = shop(i).plan
		local mind = Dinosaur.new(plan.hunter.x, plan.hunter.z, i, nature)
		local seen: { [any]: boolean }, rooms, near = {}, 0, 0
		play(w, mind, 240, function()
			for _, spot in w.rooms do
				if not seen[spot] and Brain.away(spot, mind) < 22 then
					seen[spot] = true
					rooms += 1
				end
			end
			near += if Brain.away(mind, DOOR) < Dinosaur.Door then DT else 0
			return nil
		end)
		check(`{nature} patrols, {rooms} rooms`, rooms >= (if nature == "Territorial" then 2 else 4))
		check(`{nature} is hardly ever at the capsule, {math.floor(near)} s`, near < 30)
	end

	-- An empty hall, to test one thing at a time. The dinosaur stands in the middle and looks along +Z.
	local function hall(nature: string?): (any, any)
		local w = world(3, 1)
		w.floor = { blocked = {}, tall = {}, low = {}, step = w.floor.step, side = w.floor.side, half = w.floor.half }
		local mind = Dinosaur.new(0, 180, 3, nature or "Hungry")
		mind.yaw, mind.mode, mind.until_ = 0, "Listen", 1e9
		return w, mind
	end

	-- 2. It hears, looks and forgets.
	do
		local w, mind = hall()
		Stimuli.add(w.noises, 0.1, "Clatter", 0, 110, 90)
		play(w, mind, 2, function() return nil end)
		check("a clatter makes it come and look", mind.mode == "Investigate")
		play(w, mind, 9, function() return mind.mode == "Search" end)
		check("it searches where the noise was", mind.mode == "Search" and Brain.away(mind, { x = 0, z = 110 }) < 12)
		play(w, mind, 30, function() return mind.mode == "Roam" end)
		check("and goes back to work", mind.mode == "Roam")
	end
	do
		local w, mind = hall()
		w.people = { { id = 1, x = 0, z = 120, speed = 8, crouched = true } }
		play(w, mind, 4, function() return nil end)
		check("sneaking behind it goes unnoticed", mind.mode ~= "Notice" and mind.mode ~= "Chase" and mind.mode ~= "Investigate")
		w.people = { { id = 1, x = 0, z = 240, speed = 0, crouched = true } }
		play(w, mind, 4, function() return nil end)
		check("someone crouching far away goes unseen", mind.mode ~= "Notice" and mind.mode ~= "Chase")
		w.people = { { id = 1, x = 0, z = 240, speed = 0, crouched = false } }
		mind.yaw = 0
		local at = play(w, mind, 4, function() return mind.mode == "Chase" end)
		check("someone standing there is seen", at ~= nil)
	end

	do
		local w, mind = hall()
		local person = { id = 1, x = 0, z = 250, speed = 0, crouched = false, lookX = 0, lookZ = 1 }
		w.people = { person }
		mind.chargeAt = 1e9
		local crept, said = 0, false
		play(w, mind, 9, function()
			crept += if mind.mode == "Stalk" then DT else 0
			said = said or #mind.events > 0
			return mind.mode == "Notice"
		end)
		check(`it creeps up on a turned back, {math.floor(crept)} s`, crept > 2.5 and Brain.away(mind, person) <= Dinosaur.Pounce + 2)
		w, mind = hall()
		w.people = { { id = 1, x = 0, z = 250, speed = 0, crouched = false, lookX = 0, lookZ = -1 } }
		mind.chargeAt = 1e9
		local moved = play(w, mind, 3, function() return mind.mode == "Notice" end)
		check("looking at it makes it stop, then scream", moved ~= nil and moved > 0.6 and Brain.away(mind, { x = 0, z = 180 }) < 4)
	end

	do -- a wall between them, and the choice between running on and going quiet
		for _, runs in { true, false } do
			local w, mind = hall()
			local person = { id = 1, x = 0, z = 205, speed = 0, crouched = false }
			w.people, mind.chargeAt = { person }, 1e9
			play(w, mind, 4, function() return mind.mode == "Chase" end)
			for x = 0, 118 do -- open on the side they run to
				for z = 100, 101 do
					w.floor.tall[z * w.floor.side + x + 1] = true
					w.floor.blocked[z * w.floor.side + x + 1] = true
				end
			end
			person.z = 235
			Brain.stop(mind) -- the way it had planned goes through the new wall
			local kept = 0
			play(w, mind, 3, function()
				person.speed = if runs then 21 else 6
				person.x += person.speed * DT
				kept += if mind.mode == "Chase" and #mind.way > 0 then DT else 0
				return nil
			end)
			check(if runs then "it follows running footsteps out of sight" else "going quiet behind a corner works", (mind.mode == "Chase") == runs)
		end
	end

	-- 3. Every attack announces itself. A charge goes where you are heading, so the way out is to turn back when it lets go.
	local function charge(how: string, wall: boolean?): (string?, number, string)
		local w, mind = hall()
		mind.chargeAt = 0
		local person = { id = 1, x = 0, z = 215, speed = 0, crouched = false }
		w.people = { person }
		if wall then
			for x = 0, w.floor.side - 1 do
				for z = 113, 116 do
					w.floor.blocked[z * w.floor.side + x + 1] = true
				end
			end
		end
		local roared, ran, hit = nil :: number?, nil :: number?, nil :: string?
		play(w, mind, 12, function(now)
			for _, event in mind.events do
				if event[1] == "Hit" then
					hit = event[3]
				end
			end
			table.clear(mind.events)
			if mind.mode == "Windup" then
				roared = roared or now
				person.x += if how == "still" then 0 else 16 * DT
			elseif mind.mode == "Charge" then
				ran = ran or now
				person.x += if how == "still" then 0 elseif how == "back" then -16 * DT else 16 * DT
			elseif mind.mode == "Stunned" or mind.mode == "Proud" or mind.mode == "Miss" then
				return true
			else
				person.z = math.max(person.z, mind.z + 30) -- keep the distance until it charges
			end
			return nil
		end)
		return hit, (ran or 0) - (roared or 0), mind.mode
	end
	local hit, warned = charge("still")
	check("a charge hits whoever stands still", hit == "Charge")
	check(`it roars first, {warned}`, warned >= 0.65)
	check("walking on in the same direction is not enough", (charge("on")) == "Charge")
	local missed, _, after = charge("back")
	check("turning back when it lets go is enough", missed == nil and after == "Miss")
	local _, _, crashed = charge("back", true)
	check("a wall behind you leaves it stunned", crashed == "Stunned")
	do
		local w, mind = hall()
		local person = { id = 1, x = 0, z = 192, speed = 0, crouched = false }
		w.people = { person }
		local snapped, bitten
		play(w, mind, 6, function(now)
			snapped = snapped or (if mind.mode == "Snap" then now else nil)
			for _, event in mind.events do
				bitten = bitten or (if event[1] == "Hit" then now else nil)
			end
			return bitten ~= nil
		end)
		check("the jaw opens before it bites", snapped ~= nil and bitten ~= nil and bitten - snapped >= 0.28)
		local again
		table.clear(mind.events)
		play(w, mind, 6, function(now)
			again = again or (if #mind.events > 0 and mind.events[#mind.events][1] == "Hit" then now else nil)
			return again ~= nil
		end)
		check("then it leaves time to run", again ~= nil and again - (bitten or 0) >= 2)
	end
	do
		local w, mind = hall()
		w.lures = { { id = 4, x = 20, z = 200 } }
		play(w, mind, 8, function() return mind.mode == "Eat" end)
		check("fish on the floor distracts it", mind.mode == "Eat")
	end

	-- Thac's playtest: whoever just kept moving was never hit. Each of these runs for half a minute in an empty hall.
	local function mover(how: string, slick: boolean?, depth: number?): (number, number?)
		local w, mind = hall()
		-- The hall has no hiding spots or patrol destinations from the last generated map.
		w.rooms, w.hides, w.food, w.spots = {}, {}, {}, {}
		w.depth = depth or 1
		if slick then -- as CreatureService sets it on slippery floors
			mind.push, mind.twist, mind.slick = 24, 2.8, true
		end
		mind.chargeAt = 0
		local person = { id = 1, x = 0, z = 215, speed = 0, crouched = false }
		w.people = { person }
		local way, turned, hits, first, energy, spent, was = math.pi / 2, 0, 0, nil :: number?, 4, false, ""
		play(w, mind, 30, function(now)
			local away = math.atan2(person.x - mind.x, person.z - mind.z)
			local pace = 16
			if how == "circles" then
				way += 0.8 * DT
			elseif how == "zigzag" and now - turned > 0.8 then
				way, turned = away + (if way > away then -0.9 else 0.9), now
			elseif how == "sprint" then
				way = away
				spent = energy <= 0 or (spent and energy < 1.5)
				pace = if spent then 16 else 21
				energy = math.clamp(energy + (if pace == 21 then -DT else DT / 2), 0, 4)
			elseif how == "dodge" and mind.mode ~= was and mind.mode == "Charge" then
				way += math.pi -- somebody who knows the trick turns back when it lets go
			elseif how == "dodge" and mind.mode ~= "Charge" and mind.mode ~= "Windup" then
				way = away + 0.5
			end
			was = mind.mode
			person.speed = pace
			person.x, person.z = person.x + math.sin(way) * pace * DT, person.z + math.cos(way) * pace * DT
			if math.abs(person.x) > 165 or math.abs(person.z - 180) > 165 then -- the hall goes on for ever
				local dx, dz = math.clamp(person.x, -100, 100) - person.x, math.clamp(person.z, 80, 280) - person.z
				person.x, person.z, mind.x, mind.z = person.x + dx, person.z + dz, mind.x + dx, mind.z + dz
				Brain.stop(mind)
				mind.planAt, mind.lost = 0, nil
			end
			for _, event in mind.events do
				if event[1] == "Hit" then
					hits += 1
					first = first or now
				end
			end
			table.clear(mind.events)
			return nil
		end)
		return hits, first
	end
	local moving = {}
	for _, how in { "circles", "zigzag", "sprint", "dodge" } do
		local hits, first = mover(how)
		table.insert(moving, `{how} {hits} hits{if first then string.format(", first after %.1f s", first) else ""}`)
		if how ~= "dodge" then
			check(`{how}: moving alone does not save anyone, {hits} hits`, hits >= 3)
		end
	end
	do -- on slippery floors it slides, but it is no joke
		local dry, wet, deep = 0, 0, 0
		for _, how in { "circles", "zigzag", "sprint" } do
			dry += mover(how)
			wet += mover(how, true)
			deep += mover(how, false, 3)
		end
		check(`slippery floors slow it down without saving anyone, {wet} hits against {dry}`, wet >= 3 and wet <= dry + 2)
		check(`at depth 3 it hits at least as often, {deep} against {dry}`, deep >= dry)
	end
	for _, lit in { true, false } do -- a blackout: a torch can be seen from far away
		local w, mind = hall()
		w.people = { { id = 1, x = 0, z = 240, speed = 0, crouched = false, unlit = not lit } }
		local at = play(w, mind, 4, function() return mind.mode == "Notice" or mind.mode == "Stalk" or mind.mode == "Chase" end)
		check(if lit then "your torch gives you away" else "without a torch you are hard to see", (at ~= nil) == lit)
	end
	if count == -1 then
		return table.concat(moving, " · ") .. "\n" .. table.concat(failed, " | ")
	end

	-- Safe spots found in play: on top of a crate, in a corner and flat against a wall.
	local function spot(how: string): (number, boolean)
		local w, mind = hall()
		local side, step, half = w.floor.side, w.floor.step, w.floor.half
		local boxes = { crate = { { -4, 4, 211, 219, false } }, corner = { { -30, 30, 216, 222, true }, { 1, 7, 180, 222, true } }, wall = { { -60, 60, 215.5, 222, true } } }
		for _, box in boxes[how] do
			for id = 1, side * side do
				local at = Grid.at(w.floor, id)
				local dx, dz = math.max(box[1] - at.x, at.x - box[2], 0), math.max(box[3] - at.z, at.z - box[4], 0)
				if dx * dx + dz * dz < Dinosaur.Body ^ 2 then
					w.floor.blocked[id] = true
				end
				if dx + dz == 0 then
					w.floor.low[id], w.floor.tall[id] = true, box[5] or nil
				end
			end
		end
		local person = { id = 1, x = if how == "corner" then -0.2 else 0, z = 215, speed = 0, crouched = false }
		w.people = { person }
		if how == "corner" then
			mind.x = -20
		end
		local hits, charged = 0, false
		play(w, mind, 15, function()
			charged = charged or mind.mode == "Charge"
			for _, event in mind.events do
				hits += if event[1] == "Hit" then 1 else 0
			end
			table.clear(mind.events)
			return nil
		end)
		return hits, charged
	end
	for _, how in { "crate", "corner", "wall" } do
		local hits, charged = spot(how)
		check(`{how} is no safe spot, {hits} hits`, hits >= 2)
		check(`{how}: it charges only where it has room`, charged == (how == "wall"))
	end

	-- 4. It gives up on what it cannot reach, and never camps the capsule.
	do
		local w, mind = hall()
		w.people = { { id = 1, x = 0, z = 215, speed = 0, crouched = false } }
		for x = 0, w.floor.side - 1 do -- a wall it can see over but not cross
			for z = 98, 104 do
				w.floor.blocked[z * w.floor.side + x + 1] = true
			end
		end
		mind.chargeAt = 1e9
		local at = play(w, mind, 14, function() return mind.mode == "Leave" end)
		check("it gives up on someone behind a counter", at ~= nil)
	end
	do
		local w = world(6, 1)
		local mind = Dinosaur.new(shop(6).plan.hunter.x, shop(6).plan.hunter.z, 6, "Aggressive")
		local id = Grid.nearest(w.floor, 0, 22)
		local at = Grid.at(w.floor, id)
		mind.x, mind.z, mind.yaw = at.x, at.z, math.pi
		local person = { id = 1, x = 0, z = 6, speed = 16, crouched = false }
		w.people = { person }
		mind.chargeAt = 1e9
		play(w, mind, 1.5, function() return nil end)
		w.people = {} -- stepped aboard
		local gone = play(w, mind, 40, function() return Brain.away(mind, DOOR) > Dinosaur.Door end)
		check("it leaves when everyone is aboard", gone ~= nil and gone < 14)
		local back = 0
		play(w, mind, 60, function()
			back += if Brain.away(mind, DOOR) < Dinosaur.Door then DT else 0
			return nil
		end)
		check(`and stays away, {math.floor(back)} s back`, back < 12)
	end

	-- 5. Whole contracts. Bots look for the chicken, carry it home and run from the dinosaur the way a careful player would.
	local BUSY = { Stalk = true, Notice = true, Chase = true, Snap = true, Windup = true, Charge = true, Miss = true, Proud = true }
	-- odd: "Rage" or "Double", the problems that change how it hunts.
	local wrecked, contracts = 0, 0
	local function contract(seed: number, crew: number, brave: boolean, odd: string?): any
		local w = world(seed, crew)
		local here = shop(seed)
		local plan = here.plan
		if Smash then -- its own copy of every floor, because this shop will not survive
			local function copy(floor: any): any
				return { blocked = table.clone(floor.blocked), tall = table.clone(floor.tall), low = table.clone(floor.low), step = floor.step, side = floor.side, half = floor.half }
			end
			here = table.clone(here)
			here.big, here.small = copy(here.big), copy(here.small)
			w.floor = here.big
			w.rough = Dinosaur.floor(Layout, Smash.without(plan, { Light = true }))
			w.hard = Dinosaur.floor(Layout, Smash.without(plan, { Light = true, Firm = true, Tall = true }))
			local state = Smash.new(plan, Layout, seed)
			Smash.watch(state, here.big, Dinosaur.Body, nil, true)
			Smash.watch(state, w.rough, Dinosaur.Body, { Light = true }, true)
			Smash.watch(state, w.hard, Dinosaur.Body, { Light = true, Firm = true, Tall = true }, true)
			Smash.watch(state, here.small, 2)
			contracts += 1
			w.smash = function(mind: any, x: number, z: number): boolean
				local free, fates = Smash.ram(state, mind, w.floor, x, z, Dinosaur.Body)
				for _, fate in fates do
					wrecked += 1
					Stimuli.add(w.noises, w.now, "Clatter", fate.landX, fate.landZ, 60, mind)
				end
				return free
			end
		end
		local coop = table.clone(w)
		coop.floor = here.small
		local dino, bird = Dinosaur.new(plan.hunter.x, plan.hunter.z, seed), Chicken.new(plan.chicken.x, plan.chicken.z, seed)
		local random = Random.new(seed)
		w.rage = odd == "Rage"
		local hunters = { { mind = dino, world = w } }
		if odd == "Double" then
			local at, best = here.rooms[1], -math.huge
			for _, room in here.rooms do
				local score = Brain.away(room, plan.hunter) - 4 * math.max(0, 120 - Brain.away(room, DOOR))
				if score > best then
					at, best = room, score
				end
			end
			hunters[2] = { mind = Dinosaur.new(at.x, at.z, seed + 101), world = table.clone(w) }
			hunters[1].mind.size, hunters[2].mind.size = 0.85, 0.85
		end
		local both = 0 -- times two of them went for the same person
		local bots = {}
		for i = 1, crew do
			bots[i] = { id = i, x = (i - 2) * 4, z = 8, speed = 0, crouched = false, health = 100, energy = 4, spent = false, way = {}, step = 1, hold = 0, planAt = 0, clue = nil :: any, scared = 0, spotted = -99, dinoAt = nil :: any, aboard = false, wary = 0, lookX = 0, lookZ = 1, pause = 0 }
		end
		local carrier: any, laid: any, caught = nil, nil, false -- carried, or put down here
		local visited: { [any]: boolean } = {}
		local nextThink, result, home = 0, "late", false
		local bites, charges, seenBy = 0, 0, 0
		local was = ""
		while w.now < plan.seconds do
			w.now += DT
			coop.now = w.now
			local up = {}
			for _, bot in bots do
				if bot.health > 0 and not bot.aboard then
					table.insert(up, bot)
				end
			end
			w.people = up
			coop.people = table.clone(up)
			for i, hunter in hunters do
				hunter.world.people, hunter.world.now, hunter.world.alarm = up, w.now, caught
				table.insert(coop.people, { id = `Dino{i}`, x = hunter.mind.x, z = hunter.mind.z, speed = hunter.mind.speed, crouched = false })
			end
			if trace and dino.mode ~= was then
				was = dino.mode
				table.insert(trace, string.format("%.0f %s %d,%d · bot %d,%d hp %d · bird %s", w.now, dino.mode, dino.x, dino.z, bots[1].x, bots[1].z, bots[1].health, if carrier then "carried" else bird.mode))
			end
			if w.now >= nextThink then
				nextThink = w.now + 0.2
				Brain.footsteps(w)
				for i, hunter in hunters do
					hunter.world.taken, hunter.world.ease = Brain.taken(hunters, i, BUSY), Brain.ease(crew, #hunters)
					think(hunter.world, hunter.mind)
				end
				local a, b = hunters[1].mind, hunters[2] and hunters[2].mind
				both += if b and a.mode == "Chase" and b.mode == "Chase" and a.target == b.target and Brain.away(a, a.lost or a) < 40 and Brain.away(b, b.lost or b) < 40 and a.sightAt == w.now and b.sightAt == w.now then 1 else 0
				if carrier then
					if math.floor(w.now * 5) % 27 == 0 then
						Stimuli.add(w.noises, w.now, "Squawk", carrier.x, carrier.z, 100)
					end
				elseif not caught then
					Chicken.think(bird, coop)
				end
			end
			for _, hunter in hunters do
				Dinosaur.move(hunter.mind, hunter.world, DT)
				seenBy += if hunter.mind.mode == "Chase" then DT else 0
				for _, event in hunter.mind.events do
					if event[1] == "Hit" then
						local bot = bots[event[2]]
						bot.health -= if event[3] == "Charge" then 45 else 35
						if event[3] == "Charge" then charges += 1 else bites += 1 end
						if bot.health <= 0 and carrier == bot then
							carrier, laid = nil, { x = bot.x, z = bot.z }
						end
					end
				end
				table.clear(hunter.mind.events)
			end
			local loud = 0
			if laid then
				bird.x, bird.z = laid.x, laid.z
			elseif carrier then
				bird.x, bird.z = carrier.x, carrier.z
			else
				Chicken.move(bird, coop, DT)
				for _, event in bird.events do
					loud = math.max(loud, ({ Squawk = 90, Cluck = 55, Startle = 60, Peep = 34, Pant = 40 } :: any)[event[1]] or 0)
				end
				table.clear(bird.events)
			end
			local alive, aboard = 0, 0
			for _, bot in bots do
				if bot.health <= 0 then
					continue
				end
				alive += 1
				if home and bot.z < 4 and math.abs(bot.x) < 10 then
					bot.aboard = true
				elseif carrier == bot and bot.z < 4 and math.abs(bot.x) < 10 then
					bot.aboard, home = true, true
				end
				if bot.aboard then
					aboard += 1
					continue
				end
				bot.health = math.min(100, bot.health + DT)
				local far = Brain.away(bot, bird)
				local sees = not carrier and far < 110 and (laid ~= nil or Grid.sees(here.small, bot, bird))
				if sees or (not carrier and far < loud) or laid then
					bot.clue = { x = bird.x, z = bird.z }
				end
				bot.hold = if not carrier and far < 7 then bot.hold + DT else 0
				if bot.hold >= 0.35 and w.now > bot.scared and not carrier then
					carrier, laid, caught = bot, nil, true
				end
				-- A bot only knows about the dinosaur what a player would: where it was last seen.
				local dino = dino
				if hunters[2] and Brain.away(bot, hunters[2].mind) < Brain.away(bot, dino) then
					dino = hunters[2].mind
				end
				local close = Brain.away(bot, dino)
				local facing = close < 0.1 or ((dino.x - bot.x) * bot.lookX + (dino.z - bot.z) * bot.lookZ) / close > 0.3
				if (facing and close < 130 and Grid.sees(here.small, bot, dino)) or close < (if dino.mode == "Stalk" then 12 else 30) then
					bot.spotted, bot.dinoAt = w.now, { x = dino.x, z = dino.z }
				end
				local aware = bot.dinoAt ~= nil and w.now - bot.spotted < 6
				local gap = if aware then Brain.away(bot, bot.dinoAt) else math.huge
				local hunted = aware and (dino.mode == "Chase" or dino.mode == "Notice" or dino.mode == "Windup" or dino.mode == "Snap") and gap < (if brave then 24 else 60) and Grid.sees(here.small, bot, dino)
				if not hunted then
					bot.wary = w.now
				elseif w.now - bot.wary > 0.6 and w.now > bot.scared then -- a person needs a moment to react
					bot.scared = w.now + 1.2
					bot.planAt = 0
					if carrier == bot then -- drop it and run
						carrier, laid = nil, { x = bot.x, z = bot.z }
					end
				end
				local pace = if carrier == bot then 12 else 16
				local running = w.now < bot.scared
				if (running or (sees and (bird.mode == "Run" or bird.mode == "Tired" or far < 30))) and not bot.spent and carrier ~= bot then
					pace = 21
				end
				bot.energy = math.clamp(bot.energy + (if pace == 21 then -DT else DT / 2), 0, 4)
				bot.spent = bot.energy == 0 or (bot.spent and bot.energy < 1.5)
				if w.now >= bot.planAt or bot.step > #bot.way then
					bot.planAt = w.now + (if running then 1.2 elseif sees then 0.4 else 1.5)
					bot.step = 1
					local danger = if aware then { { x = bot.dinoAt.x, z = bot.dinoAt.z, near = 45 } } else nil
					if carrier == bot or home then
						bot.way = Grid.path(here.small, bot, { x = 0, z = 2 }, if gap < 70 then danger else nil) or {}
					elseif running then
						local found = Grid.search(here.small, bot, 110, nil, danger)
						local best, score = nil, -1
						for i = 1, #found.reached, 15 do
							local at = Grid.at(here.small, found.reached[i])
							local value = Brain.away(at, dino) + (if Grid.sees(here.small, at, dino) then 0 else 30) + random:NextNumber(0, 15)
							if value > score then
								best, score = found.reached[i], value
							end
						end
						bot.way = if best then Grid.way(here.small, found, best, bot, danger) else {}
					else
						if bot.clue and Brain.away(bot, bot.clue) < 6 then
							bot.clue = nil
						end
						if carrier and Brain.away(bot, carrier) > 12 then -- stay with whoever carries it
							bot.clue = { x = carrier.x, z = carrier.z }
						end
						local to = bot.clue
						if not to then
							local near = math.huge
							for _, spot in here.spots do
								local score = Brain.away(bot, spot) + random:NextNumber(0, 60)
								if not visited[spot] and score < near and Brain.away(bot, spot) > 20 then
									to, near = spot, score
								end
							end
							if to then
								visited[to] = true
								bot.planAt = w.now + 5
							else
								table.clear(visited)
							end
						end
						bot.way = if to then Grid.path(here.small, bot, to) or {} else {}
					end
				end
				if bot.step > #bot.way and not running and not carrier and not sees and w.now > bot.pause + 4 then
					bot.pause = w.now + 1.5 -- people stop to take things
				end
				local left, moved = if w.now < bot.pause and not running then 0 else pace * DT, 0
				local wasX, wasZ = bot.x, bot.z
				while left > 0 and bot.way[bot.step] do
					local goal = bot.way[bot.step]
					local gone = Brain.away(bot, goal)
					if gone <= left then
						bot.x, bot.z = goal.x, goal.z
						bot.step += 1
						left -= gone
						moved += gone
					else
						bot.x += (goal.x - bot.x) / gone * left
						bot.z += (goal.z - bot.z) / gone * left
						moved += left
						left = 0
					end
				end
				bot.speed = moved / DT
				local gone = math.sqrt((bot.x - wasX) ^ 2 + (bot.z - wasZ) ^ 2)
				if gone > 0.05 then
					bot.lookX, bot.lookZ = (bot.x - wasX) / gone, (bot.z - wasZ) / gone
				end
			end
			if alive == 0 then
				result = "down"
				break
			elseif home and aboard == alive then
				result = "home"
				break
			end
		end
		local downs = 0
		for _, bot in bots do
			downs += if bot.health <= 0 then 1 else 0
		end
		return { result = result, time = w.now, bites = bites, charges = charges, downs = downs, chased = seenBy, both = both }
	end
	if count == 0 then
		contract(5, 1, false)
		return table.concat(trace or {}, "\n")
	end
	local lines, together = {}, 0
	for _, case in { { "solo, careful", 1, false }, { "solo, brave", 1, true }, { "two, careful", 2, false }, { "four, careful", 4, false }, { "solo, rage", 1, false, "Rage" }, { "two, rage", 2, false, "Rage" }, { "solo, double", 1, false, "Double" }, { "two, double", 2, false, "Double" }, { "four, double", 4, false, "Double" } } :: { { any } } do
		if only and not string.find(case[1], only) then
			continue
		end
		local total = count or 20
		local tally: { [string]: number } = { home = 0, down = 0, late = 0 }
		local bites, charges, downs, chased, times = 0, 0, 0, 0, {}
		for seed = 1, total do
			local r = contract(seed, case[2], case[3], case[4])
			together += r.both
			tally[r.result] += 1
			bites, charges, downs, chased = bites + r.bites, charges + r.charges, downs + r.downs, chased + r.chased
			table.insert(times, r.time)
			if seed % 5 == 0 then
				task.wait()
			end
		end
		table.sort(times)
		table.insert(lines, string.format("%s: home %d, all down %d, too late %d · per contract: bites %.1f, charges %.1f, downs %.1f, chased %.0f s · median %.0f s", case[1], tally.home, tally.down, tally.late, bites / total, charges / total, downs / total, chased / total, times[math.ceil(#times / 2)]))
	end
	if Smash then
		table.insert(lines, string.format("%.1f things broken per contract", wrecked / contracts))
	end
	check(`two hunters never chase one person, {together} times`, together == 0)
	check("thinking stays cheap", typeof(game) ~= "Instance" or slowest < 0.06) -- only Studio is a fair clock, elsewhere the suites share the processor
	return `{checks - #failed}/{checks} passed. Thinking {string.format("%.2f", thinking / thoughts * 1000)} ms on average, {string.format("%.1f", slowest * 1000)} at worst.\nAlways moving, 30 s: {table.concat(moving, " · ")}\n{table.concat(lines, "\n")}{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
