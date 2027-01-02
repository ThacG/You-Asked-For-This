--!strict
-- The map of the theme park, over many seeds: what every one of them has to promise, whatever the dice say. from, to: the seeds of this run.
return function(run: any, server: any, Field: any, from: number, to: number): string
	local passed, failed = 0, {}
	local function check(rule: string, pass: any)
		if pass then
			passed += 1
		elseif #failed < 20 and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local Furniture, Rides, Zoo = require(run.Furniture), require(run.Rides), require(run.Zoo)
	local Smash, Maze, Gadgets = require(server.Smash), require(server.Backrooms.Maze), require(server.Backrooms.Gadgets)
	local of = Field.of("ThemePark")
	local SIDE, tries, worst = Maze.Side, 0, 0
	local function id(x: number, z: number): number
		return math.round(z / 2) * SIDE + math.round((x + 180) / 2) + 1
	end
	local function close(steps: { [number]: number }, x: number, z: number, far: number): boolean
		for dx = -far, far, 2 do
			for dz = -far, far, 2 do
				if dx * dx + dz * dz <= far * far and steps[id(x + dx, z + dz)] then
					return true
				end
			end
		end
		return false
	end
	local shapes, shape = {}, 0
	for seed = from, to do
		local plan = of.plan(seed)
		local park = plan.rides
		tries += plan.tries
		worst = math.max(worst, plan.tries)
		local function say(rule: string): string
			return `seed {seed}: {rule}`
		end
		local name = `{park.middle} {park.side} {park.track.ring.way} {Rides.find(park, "Bumpers").outX} {park.vault.x > park.track.ring.x}`
		if not shapes[name] then
			shapes[name] = true
			shape += 1
		end

		-- The doors of the capsule, and nothing stands in anything else.
		for i, a in plan.things do
			check(say(`{a.kind} stands in front of the capsule`), not (math.abs(a.x) < a.w / 2 + 10 and a.z - a.d / 2 < 60) and not (math.abs(a.x) < a.w / 2 + 17 and a.z - a.d / 2 < 32))
			check(say(`{a.kind} stands on the land`), math.abs(a.x - park.middle) + a.w / 2 <= 160.1 and a.z + a.d / 2 < 320)
			for k = i + 1, #plan.things do
				local b = plan.things[k]
				if a.piece ~= b.piece and math.abs(a.x - b.x) < (a.w + b.w) / 2 - 0.05 and math.abs(a.z - b.z) < (a.d + b.d) / 2 - 0.05 then
					check(say(`{a.kind} stands in {b.kind}`), false)
				end
			end
		end

		-- Wherever somebody gets off, there is ground beside it from where they can walk away.
		do
			local foot = Maze.walk(plan, 2)
			local function lands(rule: string, x: number, z: number, most: number)
				local px, pz = Rides.near(park, function(ax, az)
					return foot[id(ax, az)] ~= nil
				end, x, z)
				local far = math.sqrt((px - x) ^ 2 + (pz - z) ^ 2)
				check(say(`{rule}, {math.round(far)} studs away`), foot[id(px, pz)] and far <= most)
			end
			for t = 0, park.track.long, 12 do
				local x, _, z = Rides.track(park.track, t)
				lands("off the rollercoaster", x, z, 30)
			end
			for far = 0, Rides.Flume.long, 12 do
				lands("off the log", park.flume.x, Rides.Flume.from - far, 30)
			end
			for around = 0, 6, 0.4 do
				local x, z = Rides.spot(Rides.find(park, "Wheel"), (Rides.sways(around)), 0)
				lands("off the wheel", x, z, 20)
			end
			for t = 0, Rides.tunnel(), 6 do
				local u, v = Rides.haunt(t)
				local x, z = Rides.spot(Rides.find(park, "Ghost"), u, v)
				lands("off the ghost train", x, z, 36)
			end
			for u = -20, 20, 10 do
				for v = -14, 14, 7 do
					local x, z = Rides.spot(Rides.find(park, "Bumpers"), u, v)
					lands("off a bumper car", x, z, 30)
				end
			end
			for cup = 1, 4 do
				local u, v = Rides.cup(cup)
				local x, z = Rides.spot(Rides.find(park, "Cups"), u, v)
				lands("out of a cup", x, z, 20)
			end
			for _, stall in { park.vault } do
				local x, z = Rides.spot(stall, 4, 14)
				lands("the main prize", x, z, 10)
			end
		end

		-- Ways: a person gets everywhere, a hunter nearly everywhere, and there is always more than one way round a ride.
		local foot, hunter = Maze.walk(plan, 2), Maze.walk(plan, 7)
		for body, list in { [2] = foot, [7] = hunter } :: { [number]: any } do
			local all, reached = 0, 0
			for cell, solid in Maze.blocked(plan, body) do
				if not solid then
					all += 1
					reached += if list[cell] then 1 else 0
				end
			end
			check(say(`body {body} gets everywhere: {reached} of {all}`), reached >= all * (if body == 2 then 0.9999 else 0.95))
		end
		check(say("six rides"), #park.rides == 6)
		for _, ride in park.rides do
			local u, v = Rides.locally(ride, Rides.spot(ride, 7, 13))
			check(say("there and back"), math.abs(u - 7) < 1e-6 and math.abs(v - 13) < 1e-6)
			local x, z = Rides.spot(ride, ride.lever[1], ride.lever[2] + 3)
			check(say(`a person gets to the lever of {ride.kind}`), close(foot, x, z, 2))
			check(say(`and a hunter to whoever stands there, {ride.kind}`), close(hunter, x, z, 6))
			check(say("it stands on level ground"), math.abs(plan.height(x, z)) < 0.1)
			if ride.queue then
				for seconds = 0, 12 do
					local qu, qv = Rides.waits(seconds)
					if qu and qv then
						local qx, qz = Rides.spot(ride, qu + ride.queue[1], qv + ride.queue[2])
						check(say(`the queue of {ride.kind} is free`), hunter[id(qx, qz)] ~= nil or close(hunter, qx, qz, 6))
						check(say(`and a person walks through it, {ride.kind}`), foot[id(qx, qz)] ~= nil)
					end
				end
			end
		end
		for _, stall in park.stalls do
			local x, z = Rides.spot(stall, 0, 10)
			check(say("a person gets to every stall"), close(foot, x, z, 2))
		end
		local bx, bz = Rides.spot(park.vault, 19, 9)
		check(say("and to the bell"), close(foot, bx, bz, 2))
		check(say("the main prize is far away"), park.vault.z > 240)
		local kinds: { [string]: number } = {}
		for _, one in Gadgets.place("ThemePark", plan, Maze, seed) do
			kinds[one.kind] = (kinds[one.kind] or 0) + 1
		end
		check(say("seven levers, three stalls and a bell"), kinds.ParkLever == 7 and kinds.ParkStall == 3 and kinds.ParkBell == 1)

		-- The dark tunnel has two ends, and a hunter goes through all of it.
		local ghost = Rides.find(park, "Ghost")
		for t = 0, Rides.tunnel(), 3 do
			local u, v = Rides.haunt(t)
			local x, z = Rides.spot(ghost, u, v)
			check(say("nothing stands on the rails of the ghost train"), foot[id(x, z)] ~= nil)
			check(say(`and hunters get through the tunnel at {t}: {u} {v}`), close(hunter, x, z, if v > 20 then 5 else 3))
		end
		-- The metal floor is open on all four sides.
		local hall = Rides.find(park, "Bumpers")
		for _, way in { { 0, 26 }, { 0, -26 }, { 31, 0 }, { -31, 0 }, { 0, 0 } } do
			local x, z = Rides.spot(hall, way[1], way[2])
			check(say("hunters walk in and out of the bumper hall"), close(hunter, x, z, 3))
		end

		-- The track: on the land, and high enough wherever somebody can walk below it.
		local posted = 0
		for t = 0, park.track.long, 4 do
			local x, y, z, dx, dz = Rides.track(park.track, t)
			check(say("the track stays over the land"), math.abs(x - park.middle) < 155 and z > 170 and z < 312)
			check(say("and has a direction"), math.abs(dx * dx + dz * dz - 1) < 1e-6)
			local half = park.track.long / 2
			local off = math.min(t % half, half - t % half)
			if off > 32 then
				check(say(`it is high enough to walk below, {t}: {y}`), y > 10)
			end
			for _, thing in plan.things do
				if thing.h > y - 0.2 and thing.kind ~= "RideStation" and thing.kind ~= "CoasterPost" and thing.kind ~= "CoasterSkirt" and math.abs(thing.x - x) < thing.w / 2 + 4 and math.abs(thing.z - z) < thing.d / 2 + 4 then
					check(say(`the train runs into {thing.kind} at {t}`), false)
				end
			end
		end
		posted = #park.posts
		check(say(`posts hold it: {posted}`), posted >= 24)
		check(say("the two stations are on opposite sides"), (function()
			local ax, _, az = Rides.track(park.track, 0)
			local cx, _, cz = Rides.track(park.track, park.track.long / 2)
			return (ax - cx) ^ 2 + (az - cz) ^ 2 > 150 ^ 2
		end)())
		-- The timber between the posts is over everybody's head and under the train, and goes round most of the loop.
		local timbers, joined = Rides.timbers(park.track, park.posts), {}
		for _, one in timbers do
			joined[one.post] = true
			for share = 0, 1, 0.1 do
				local y = one.from[2] + (one.to[2] - one.from[2]) * share
				local rail = Rides.rail(one.spans[1] + (one.spans[2] - one.spans[1]) * share, park.track.long / 2)
				check(say(`timber is higher than 9 studs: {y}`), y - Rides.Timber.thick / 2 > 9)
				check(say(`and under the track: {y} of {rail}`), if one.spans[1] == one.spans[2] then y < rail - 2.7 else y + Rides.Timber.thick / 2 <= rail - 3)
			end
		end
		local held = 0
		for _ in joined do
			held += 1
		end
		check(say(`most posts are tied together: {held} of {posted}, {#timbers} timbers`), held >= posted * 0.7 and #timbers < 220)
		-- Puddles are flat and in nobody's way.
		check(say(`a handful of puddles: {#park.puddles}`), #park.puddles >= 5 and #park.puddles <= 9)
		for _, one in park.puddles do
			check(say("no puddle on a ride or in a queue"), not Rides.off(park, one.x, one.z, 5))
			check(say("and the ground is level"), math.abs(plan.height(one.x, one.z)) < 0.05 and math.abs(plan.height(one.x + 5, one.z + 5)) < 0.05)
			for _, spots in { plan.loot, plan.food, plan.hides } do
				for _, spot in spots do
					check(say("nothing to find lies in a puddle"), (spot.x - one.x) ^ 2 + (spot.z - one.z) ^ 2 > 36)
				end
			end
		end
		local hedges = 0
		for _, piece in plan.pieces do
			hedges += if piece.kind == "ParkHedge" then 1 else 0
		end
		check(say(`hedges: {hedges}`), hedges == 12)
		-- Nobody gets lost behind the flume.
		for z = 84, 270, 8 do
			check(say("nothing behind the flume"), foot[id(park.middle + park.side * 158, z)] == nil)
		end

		-- Where things lie.
		for list, spots in { loot = plan.loot, hides = plan.hides, food = plan.food, start = { plan.chicken, plan.hunter } } do
			for _, spot in spots do
				check(say(`{list} lies where anybody gets at it`), not Rides.off(park, spot.x, spot.z) and foot[id(spot.x, spot.z)] ~= nil)
			end
		end
		check(say(`there is enough to find: {#plan.loot}`), #plan.loot >= 40)
		check(say(`the time fits: {plan.seconds}`), plan.seconds >= 240 and plan.seconds <= 360)
		check(say("the landmark is the second room"), plan.rooms[2].kind == "Wheel" and plan.rooms[2].box.x == 0)
		for _, room in plan.rooms do
			for dx = -1, 1 do
				for dz = -1, 1 do
					check(say(`{room.kind} is level where it is paved`), math.abs(plan.height(room.box.x + dx * room.box.w / 2, room.box.z + dz * room.box.d / 2)) < 0.1)
				end
			end
		end
		check(say("the park is level"), math.abs(plan.height(park.middle - 100, 100)) < 0.1 and math.abs(plan.height(park.middle + 100, 250)) < 0.1)
	end
	-- The hills around it are grass, paving and boards only lie where the park is level.
	local Soils = require(server.Open.Soils)
	local paved = { TownSquare = true, FairPath = true, Paving = true }
	for out = 1.5, 90, 0.5 do
		check(`nobody paves a slope, {out} studs out`, Soils.Beyond("ThemePark", out) ~= nil and not paved[Soils.Beyond("ThemePark", out) :: string])
	end
	check("the park itself is paved", Soils.Beyond("ThemePark", 0) == nil and paved[Soils.Land.ThemePark.rest])
	for land, soil in Soils.Land do -- everywhere else it stays as it was
		check(`{land} has its soil further out`, soil.hills ~= nil or (Soils.Beyond(land, 14) == nil and Soils.Beyond(land, 15) == soil.rest))
	end
	for _, kind in { "PrizeStall", "CoasterPost", "TeacupRide", "BulbLamp", "SnackCart", "HeightBear", "BigWheel", "RideStation" } do
		check(`{kind} can break`, not Smash.Never[kind] and Smash.need(kind) <= 4 and Furniture.List[kind] ~= nil)
	end
	if to - from >= 50 then
		check(`{shape} different parks`, shape >= 20)
	end
	local _ = Zoo
	print(`{to - from + 1} parks, {tries} tries, at most {worst} for one`)
	return if #failed == 0 then `PASS themepark-map ({passed} checks)` else `{#failed} failed. FAILED {table.concat(failed, "; ")}`
end
