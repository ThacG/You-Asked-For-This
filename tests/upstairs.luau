--!strict
-- What hunters do on the stairs and upper floors of single buildings, besides getting there (that is in routes): coming down again, losing
-- somebody, a building that breaks, how many come up, what they do about somebody they cannot reach, and the guard against getting stuck.
return function(load: (any) -> any): string
	local SERVER = "src/run/server"
	local C = `{SERVER}/Creatures`
	local Grid, Brain, Stimuli, Hunter = load(`{C}/Grid.luau`), load(`{C}/Brain.luau`), load(`{C}/Stimuli.luau`), load(`{C}/Hunter.luau`)
	local Siege, Kinds, Upstairs, Dinosaur = load(`{C}/Siege.luau`), load(`{C}/Kinds.luau`), load(`{SERVER}/Upstairs.luau`), load(`{C}/Dinosaur.luau`)
	local Field, Fit, Shift = load(`{SERVER}/Open/Field.luau`), load("src/run/shared/Fit.luau"), load("src/run/shared/MonsterShift.luau")
	local Decks = load(`{SERVER}/Shop/Decks.luau`)
	local DT = 1 / 20
	local failed: { string }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local function scene(place: string, seed: number, name: string): any
		local Layout = Field.of(place)
		local plan = Layout.plan(seed)
		local feet = Grid.new(Layout, plan, 1)
		Grid.raise(feet, plan, 1, Upstairs.Tall)
		local row, tall = Kinds.List[name], Fit.Rows.Monsters[name].high
		local floor = if row then Hunter.floor(Layout, plan, row.body, tall) else Dinosaur.floor(Layout, plan, tall)
		local rooms = {}
		for _, room in plan.rooms do
			local at = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			if at then
				table.insert(rooms, Grid.at(floor, at))
			end
		end
		return { plan = plan, feet = feet, floor = floor, rooms = rooms, noises = Stimuli.new(), pace = (Layout.Hunt or { pace = 1 }).pace, sight = (Layout.Hunt or { sight = 1 }).sight }
	end
	local function world(now: any): any
		return { floor = now.floor, feet = now.feet, now = 0, people = {}, noises = now.noises, crew = 1, depth = 1, food = {}, hides = {}, spots = {}, rooms = now.rooms, lures = {}, sight = now.sight, ease = 1 }
	end
	local function man(at: any): any
		return { id = 1, x = at.x, z = at.z, up = at.up, speed = 0, crouched = false, high = 0, lookX = 0, lookZ = 1 }
	end
	local function after(mind: any, me: any)
		mind.target, mind.chasing = 1, 0
		mind.known[1] = { id = 1, x = me.x, z = me.z, up = me.up, at = 0, seen = true, gait = "Walk" }
		mind.lost = { x = me.x, z = me.z, up = me.up, at = 0, dx = 0, dz = 0 }
		Brain.become(mind, 0, "Chase")
	end
	local function top(floor: any, kind: string): (any, any) -- the middle one of its highest spots, and the building
		for _, home in floor.upper.homes do
			if home.kind == kind then
				local best, list = 0, {}
				for i, one in floor.upper.home do
					best = math.max(best, if one == home then floor.upper.up[i] else 0)
				end
				for i, one in floor.upper.home do
					if one == home and floor.upper.up[i] > best - 1 then
						table.insert(list, i)
					end
				end
				local i = list[#list // 2 + 1]
				return { x = floor.upper.x[i], z = floor.upper.z[i], up = floor.upper.up[i] }, home
			end
		end
		return nil, nil
	end
	-- Plays all of them until the time is up or stop says so. Returns the longest jump in height, and how long one was without a floor.
	local function play(minds: { any }, place: any, me: any?, seconds: number, each: ((number, any) -> boolean?)?): (number, number)
		local jump, air, worlds, thinkAt = 0, 0, {}, 0
		for i in minds do
			worlds[i] = world(place)
		end
		local now = 0
		while now < seconds do
			now += DT
			if me and now >= thinkAt then
				Stimuli.add(place.noises, now, "Steps", me.x, me.z, 45, 1, false, me.up)
			end
			for i, mind in minds do
				local w = worlds[i]
				w.now = now
				if now >= thinkAt then
					w.people = if me then { me } else {}
					Siege.think(if mind.kind then Hunter else Dinosaur, mind, w)
				end
				local before = mind.up or 0
				;(if mind.kind then Hunter else Dinosaur).move(mind, w, DT * place.pace)
				Siege.step(mind, w, DT)
				jump = math.max(jump, math.abs((mind.up or 0) - before))
				if (mind.up or 0) > 1.3 and not Upstairs.near(place.floor.upper, mind.x, mind.z, mind.up, 1, 1.6) then
					air += DT
				end
			end
			if now >= thinkAt then
				thinkAt = now + 0.2
			end
			if each and each(now, worlds) then
				break
			end
			for _, mind in minds do
				table.clear(mind.events)
				table.clear(mind.strikes or {})
			end
		end
		return jump, air
	end

	for _, one in { { "City", "Diner" }, { "Castle", "Keep" }, { "Beach", "LifeguardStation" }, { "Arctic", "PolarStation" }, { "Forest", "RangerTower" }, { "Zoo", "LookoutTower" } } do
		local place = scene(one[1], 1, "Zombie")
		local high = top(place.floor, one[2])
		check(`{one[2]}: a zombie fits on its stairs`, high ~= nil and high.up > 10)
		if not high then
			continue
		end
		-- Down again, after somebody on the ground.
		local out = nil
		for _, room in place.rooms do
			if Brain.away(room, { x = high.x, z = high.z }) > 30 and Brain.away(room, { x = 0, z = 0 }) > 45 and (not out or Brain.away(room, { x = high.x, z = high.z }) < Brain.away(out, { x = high.x, z = high.z })) then
				out = room
			end
		end
		local mind = Hunter.new("Zombie", high.x, high.z, 5)
		mind.up = high.up
		local me = man(out)
		after(mind, me)
		local down = nil
		local jump, air = play({ mind }, place, me, 60, function(now): boolean?
			if not mind.up then
				down = now
			end
			return down ~= nil and Brain.away(mind, me) < 8
		end)
		check(`{one[2]}: it comes down again, {down}`, down ~= nil and Brain.away(mind, me) < 40)
		check(`{one[2]}: never in the air, {air} s, {jump} studs in one step`, air < 0.2 and jump < 1.7)
		-- Nobody there any more: it does not stay upstairs for good.
		mind = Hunter.new("Zombie", high.x, high.z, 6)
		mind.up, down = high.up, nil
		after(mind, man(high))
		play({ mind }, place, nil, 90, function(now): boolean?
			down = if not mind.up then now else nil
			return down ~= nil
		end)
		check(`{one[2]}: having lost somebody it comes down, {down}`, down ~= nil)
		-- It lost them while they ran up there: it looks all the way up, and only then its time begins.
		mind = Hunter.new("Zombie", out.x, out.z, 6)
		after(mind, man(high))
		local there, over, began = nil, nil, nil
		play({ mind }, place, nil, 70, function(now): boolean?
			if mind.mode == "Search" then
				began = began or now
			elseif began and not over then
				over = now
			end
			there = there or (if Brain.away(mind, high) < 4 and math.abs((mind.up or 0) - high.up) < 1.5 then now else nil)
			return over ~= nil
		end)
		check(`{one[2]}: it follows to the top, {there}, search {began} to {over}`, there ~= nil and over ~= nil and over - there > 1)
		check(`{one[2]}: but for no longer than that, search {began} to {over}`, began ~= nil and over ~= nil and over - began < 9 + Siege.Climb + 1)
		mind = Hunter.new("Zombie", out.x, out.z, 6) -- and one that hardly gets forward gives up in the end
		mind.until_, mind.checks, place.noises = 9, 0, Stimuli.new()
		Brain.become(mind, 0, "Search")
		Brain.follow(mind, Grid.path(place.floor, mind, high), 1.5)
		over = nil
		play({ mind }, place, nil, 40, function(now): boolean?
			over = if mind.mode ~= "Search" then now else nil
			return over ~= nil
		end)
		check(`{one[2]}: nobody is looked for for ever, {over}`, over ~= nil and over > 15 and over < 26)
		-- It catches somebody in the dead end, and then leaves them a way out.
		mind = Hunter.new("Zombie", high.x, high.z, 7)
		local way = Grid.path(place.floor, out, high)
		local from = way[#way // 2]
		mind.x, mind.z, mind.up = from.x, from.z, from.up
		me = man(high)
		after(mind, me)
		local hit, free, seen = nil, nil, 0
		play({ mind }, place, me, 50, function(now): boolean?
			for _, event in mind.events do
				hit = hit or (if event[1] == "Hit" then now else nil)
			end
			seen = if hit then seen else now
			if hit and now > hit + 1 and Brain.away(mind, me) > 20 then
				free = now - hit
			end
			return free ~= nil
		end)
		check(`{one[2]}: it catches somebody up there, {hit}`, hit ~= nil)
		check(`{one[2]}: and lets them get away, after {free}`, hit == nil or free ~= nil and free < 12)
		-- The house breaks under it.
		local broken = scene(one[1], 1, "Zombie")
		local roof, home = top(broken.floor, one[2])
		mind = Hunter.new("Zombie", roof.x, roof.z, 8)
		mind.up = roof.up
		Upstairs.fall(broken.plan, home.x, home.z)
		local landed = nil
		play({ mind }, broken, nil, 3, function(now): boolean?
			landed = landed or (if not mind.up then now else nil)
			return false
		end)
		check(`{one[2]}: it falls with the building, {landed}`, landed ~= nil and landed < 1.2 and Grid.open(broken.floor, mind.x, mind.z))
		check(`{one[2]}: nobody climbs what is gone`, Grid.nearest(broken.floor, roof.x, roof.z, roof.up) == nil or Grid.at(broken.floor, Grid.nearest(broken.floor, roof.x, roof.z, roof.up)).up == nil)
		check(`{one[2]}: and the next round has it back`, top(scene(one[1], 1, "Zombie").floor, one[2]) ~= nil and next(scene(one[1], 1, "Zombie").plan.fallen) == nil)
		-- Never more than two at once.
		local minds, most = {}, 0
		for i = 1, 5 do
			local other = Hunter.new("Zombie", out.x + i, out.z, 20 + i)
			after(other, me)
			table.insert(minds, other)
		end
		play(minds, place, me, 45, function(): boolean?
			local count = 0
			for _, other in minds do
				count += if (other.up or 0) > Upstairs.High + 1 then 1 else 0
			end
			most = math.max(most, count)
			return false
		end)
		check(`{one[2]}: {most} come up at once`, most >= 1 and most <= Upstairs.Crowd + 1) -- two can step on the stairs in the same moment
		-- A player who is the monster walks up the same stairs.
		local walker: any = { x = out.x, z = out.z }
		local path = Grid.path(place.floor, out, high)
		for _, point in path do
			for _ = 1, 400 do
				local dx, dz = point.x - walker.x, point.z - walker.z
				local far = math.sqrt(dx * dx + dz * dz)
				if far < 0.3 then
					break
				end
				Shift.walk(Grid, place.floor, walker, dx / far, dz / far, math.min(0.6, far))
			end
		end
		check(`{one[2]}: a player who is the monster gets up, {walker.up}`, (walker.up or 0) > high.up - 2)
	end

	-- Somebody it can never reach: it waits, gives up, and comes back.
	for _, name in { "Dinosaur", "Goose", "Zombie" } do
		local place = scene("Castle", 2, name)
		local spot = if name == "Zombie" then nil else top(place.feet, "Keep")
		if not spot then -- the roof of the chapel has no way up
			for _, home in Decks.houses(place.plan) do
				spot = if home.kind == "ChapelSmall" then { x = home.x, z = home.z, up = 20 } else spot
			end
		end
		local room = nil
		for _, one in place.rooms do
			if Brain.away(one, { x = spot.x, z = spot.z }) > 30 and Brain.away(one, { x = spot.x, z = spot.z }) < 90 and Brain.away(one, { x = 0, z = 0 }) > 45 then
				room = one
			end
		end
		local mind = if name == "Dinosaur" then Dinosaur.new(room.x, room.z, 3) else Hunter.new(name, room.x, room.z, 3)
		local me = man(spot)
		after(mind, me)
		local begins, was, still, mark, gone = 0, false, 0, { x = mind.x, z = mind.z }, 0
		play({ mind }, place, me, 240, function(): boolean?
			if mind.siege and not was then
				begins += 1
			end
			was = mind.siege ~= nil
			if Brain.away(mark, { x = mind.x, z = mind.z }) > 1 then
				mark, still = { x = mind.x, z = mind.z }, 0
			elseif mind.mode == "Chase" and not mind.siege then
				still += DT
			end
			gone = math.max(gone, still)
			return false
		end)
		check(`{name}: waits for somebody on a roof, {begins} times in four minutes`, begins >= 3 and begins <= 12)
		check(`{name}: is never pressed against the wall for long, {gone} s`, gone < 2.6)
	end

	-- Everything that hunts, with somebody upstairs and with somebody on a roof without a way up. Nobody stands with its nose to the wall.
	do
		local cached: { [string]: any } = {}
		for name, row in Kinds.List do
			if row.lies or row.crows or row.strict or not Fit.Rows.Monsters[name] then -- these leave people alone until they are wronged
				continue
			end
			local key = `{row.body} {Fit.Rows.Monsters[name].high}`
			local place = cached[key] or scene("City", 1, name)
			cached[key] = place
			local spots = { (top(place.feet, "Diner")) }
			for _, one in place.plan.pieces do
				if #spots < 2 and one.kind == "TaxiCab" or one.kind == "BusStop" then
					table.insert(spots, { x = one.x, z = one.z, up = 12 })
				end
			end
			for n, spot in spots do
				local room = nil
				for _, one in place.rooms do
					if Brain.away(one, { x = spot.x, z = spot.z }) > 30 and Brain.away(one, { x = 0, z = 0 }) > 45 and (not room or Brain.away(one, { x = spot.x, z = spot.z }) < Brain.away(room, { x = spot.x, z = spot.z })) then
						room = one
					end
				end
				local mind = Hunter.new(name, room.x, room.z, 4)
				local me = man(spot)
				after(mind, me)
				local still, longest, mark, mode = 0, 0, { x = mind.x, z = mind.z, up = 0 }, ""
				local fine, why = pcall(play, { mind }, place, me, 40, function(): boolean?
					local moved = Brain.away(mark, { x = mind.x, z = mind.z }) > 1 or math.abs((mind.up or 0) - mark.up) > 1
					if moved or mind.mode ~= "Chase" or mind.siege or mind.still then
						mark, still = { x = mind.x, z = mind.z, up = mind.up or 0 }, 0
					else
						still += DT
						if still > longest then
							longest, mode = still, `{math.round(mind.x)}, {math.round(mind.z)}, up {math.round(mind.up or 0)}`
						end
					end
					return false
				end)
				check(`{name}, spot {n}: {if fine then "" else why}`, fine)
				check(`{name}, spot {n}: pressed against something for {longest} s at {mode}`, longest < 4.5)
			end
		end
	end

	-- Hands do not go through floors.
	do
		local place = scene("City", 1, "Zombie")
		local high = top(place.floor, "Diner")
		local below = { x = high.x, z = high.z }
		check("not through the ceiling", not Siege.touches(place.floor, below, high, 1) and not Siege.touches(place.floor, high, below, 1))
		check("not through the ceiling when it is big", not Siege.touches(place.floor, below, high, 1.45))
		check("but on the same floor", Siege.touches(place.floor, { x = high.x, z = high.z, up = high.up }, high, 1))
		check("and on the ground as ever", Siege.touches(place.floor, below, { x = high.x + 1, z = high.z }, 1))
		check("somebody on a crate is no safer than before", Siege.touches(place.floor, below, { x = high.x, z = high.z, up = 2 }, 1))
		check("a jump is not another floor", Grid.height(place.feet, place.rooms[1].x, place.rooms[1].z, 6) == nil)
		check("nor a hop upstairs", math.abs((Grid.height(place.feet, high.x, high.z, high.up + 3) or 0) - high.up) < 1)
	end

	-- Two seconds without getting anywhere, and it tries another way.
	do
		local place = scene("City", 1, "Zombie")
		local a, b = place.rooms[1], nil
		for _, room in place.rooms do
			if Brain.away(room, a) > 60 and Brain.away(room, a) < 140 then
				b = room
			end
		end
		local mind, w = Hunter.new("Zombie", a.x, a.z, 9), world(place)
		Brain.become(mind, 0, "Chase")
		Brain.follow(mind, Grid.path(place.floor, mind, b), 11)
		local goal, asked = mind.way[1], nil
		for i = 1, 60 do
			w.now = i * DT
			mind.x, mind.z = a.x, a.z -- something holds it
			Siege.step(mind, w, DT)
			if mind.shun and not asked then
				asked = w.now
			end
		end
		check(`it notices that it is stuck, after {asked}`, asked ~= nil and asked >= 2 and asked < 2.4)
		local other = Grid.path(place.floor, mind, b)
		check("and takes another way", other ~= nil and mind.shun ~= nil and goal ~= nil)
		local mode = Hunter.new("Zombie", a.x, a.z, 9)
		Brain.become(mode, 0, "Rest")
		for i = 1, 100 do
			w.now = i * DT
			Siege.step(mode, w, DT)
		end
		check("who rests is not stuck", mode.shun == nil and mode.siege == nil)
	end
	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
