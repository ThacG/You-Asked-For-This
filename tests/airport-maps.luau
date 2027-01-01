--!strict
-- Whole airports, many of them: do the belts arrive, can everybody get everywhere without one, and is nothing in the way or on a belt
-- that should not be? from, to: the seeds of this part.
return function(modules: any, from: number, to: number): string
	local maze, Storeys, Grid, DepthMap = modules.maze, modules.Storeys, modules.Grid, modules.DepthMap
	local Belts, Airport, Furniture = modules.Belts, modules.Airport, modules.Furniture
	local checks, failed, kinds = 0, {} :: { string }, {} :: { [string]: number }
	local seed = 0
	local function check(rule: string, pass: boolean, more: string?)
		checks += 1
		if not pass then
			kinds[rule] = (kinds[rule] or 0) + 1
			if kinds[rule] <= 4 then
				table.insert(failed, `seed {seed}: {rule} {more or ""}`)
			end
		end
	end
	local function runs(): boolean
		return true
	end
	local function overlap(a: any, b: any): boolean
		return math.abs(a.x - b.x) * 2 < a.w + b.w - 0.01 and math.abs(a.z - b.z) * 2 < a.d + b.d - 0.01
	end
	local function with(plan: any, ...: { any }): any
		local new = table.clone(plan)
		new.walls = table.clone(plan.walls)
		for _, list in { ... } do
			for _, one in list do
				table.insert(new.walls, one)
			end
		end
		return new
	end
	local function walker(plan: any, body: number): (any, (number, number, number) -> boolean)
		local floor = Grid.new(maze, plan, body)
		local reach = Grid.search(floor, { x = 0, z = 10 }, math.huge)
		return floor, function(x: number, z: number, near: number): boolean
			local id = Grid.nearest(floor, x, z)
			if not id or not reach.cost[id] then
				return false
			end
			local p = Grid.at(floor, id)
			return (p.x - x) ^ 2 + (p.z - z) ^ 2 <= near ^ 2
		end
	end
	local signs = { same = 0, other = 0, above = 0 }
	local shortest, longest, merged, windows, pilots, slowest, slow, flat, controls = math.huge, 0, 0, 0, 0, 0, 0, 0, 0
	for now = from, to do
		seed = now
		local clock = os.clock()
		local ground = maze.plan(seed)
		local plan = Storeys.add(ground, maze, "Airport", seed)
		local took = os.clock() - clock
		slowest, slow = math.max(slowest, took), slow + took
		local net = plan.belts
		check("its own seed, no spare", ground.seed == seed)
		local upper = plan.storeys ~= nil and #plan.storeys == 2
		flat += if upper then 0 else 1
		if not net then
			check("has belts", false)
			continue
		end
		check("six belts", #net.belts == 6)
		local hall = plan.rooms[net.hall]
		check("the hall is 80 by 80", hall.kind == "Hall" and hall.box.w == 80 and hall.box.d == 80 and net.x == hall.box.x and net.z == hall.box.z)

		-- Every belt arrives.
		local sources = {}
		for i, belt in net.belts do
			check("numbered", belt.id == i)
			check("the sixth goes to the check-in", (belt.to == "CheckIn") == (i == 6))
			if i == 6 then
				continue
			end
			shortest, longest = math.min(shortest, belt.long), math.max(longest, belt.long)
			merged += if belt.to == "Belt" then 1 else 0
			check("from five different rooms, never the first or a small one", not sources[belt.from] and belt.from > 1 and belt.from ~= net.hall and plan.rooms[belt.from].wide)
			sources[belt.from] = true
			local a, b = belt.path[1], belt.path[2]
			local dx, dz = math.sign(b.x - a.x), math.sign(b.z - a.z)
			for _, aside in { -3.5, 0, 3.5 } do -- also from the edge of the rubber
				local ride = { x = a.x + dx * 0.5 + dz * aside, z = a.z + dz * 0.5 + dx * aside }
				local time, there = 0, false
				while time < 90 and not there do
					if not Belts.step(net, ride, 0.05, 1, runs, function()
						return 1
					end) then
						break
					end
					time += 0.05
					there = Belts.onRing(net, ride.x, ride.z)
				end
				check("a belt reaches the carousel", there, `belt {i} at {ride.x} {ride.z} aside {aside} to {belt.to} end {belt.path[#belt.path].x} {belt.path[#belt.path].z}`)
			end
		end
		local round_ = { x = net.x, z = net.z + Belts.Ring.mid }
		for _ = 1, 400 do
			if not Belts.step(net, round_, 0.05, 1, runs, function()
				return 1
			end) then
				break
			end
		end
		check("what nobody takes goes round", Belts.onRing(net, round_.x, round_.z))
		local on, time = true, 0
		while on and time < 120 do
			on = Belts.step(net, round_, 0.05, 1, runs, function()
				return 0
			end)
			time += 0.05
		end
		check("the sixth reaches the check-in", not on and (round_.x - net.landing.x) ^ 2 + (round_.z - net.landing.z) ^ 2 < 7 ^ 2, `{math.round(round_.x)} {math.round(round_.z)}`)
		check("it lands in the first room", Airport.within(plan.rooms[1].box, round_.x, round_.z))

		-- Nothing in front of the capsule doors.
		for _, list in { net.pieces, net.holes, { { x = net.landing.x, z = net.landing.z, w = 8, d = 8 } } } do
			for _, one in list do
				check("free in front of the doors", one.z - one.d / 2 > 40 or math.abs(one.x) - one.w / 2 >= (if one.kind == "Corner" then 19 else 20), `{one.belt} {one.kind} {one.x} {one.z} {one.w} {one.d}`)
				check("inside the map", math.abs(one.x) + one.w / 2 <= maze.Half and one.z - one.d / 2 >= 0 and one.z + one.d / 2 <= maze.Cell * maze.Grid)
			end
		end
		for _, thing in plan.things do
			if thing.room == 1 then
				check("no furniture before the doors", thing.z - thing.d / 2 > 30 or math.abs(thing.x) - thing.w / 2 >= 10)
			end
			for _, piece in net.pieces do
				check("no furniture on a belt", not overlap(thing, piece), `{thing.kind} {thing.x} {thing.z} {thing.w} {thing.d} room {thing.room} {plan.rooms[thing.room].kind} belt {piece.belt} {piece.kind} {piece.x} {piece.z} {piece.w} {piece.d}`)
			end
			check("no furniture on the carousel", thing.room ~= net.hall or Airport.within({ x = net.x, z = net.z, w = 0, d = 0 }, thing.x, thing.z, 12) or math.max(math.abs(thing.x - net.x) - thing.w / 2, math.abs(thing.z - net.z) - thing.d / 2) >= Belts.Ring.out - 0.01, thing.kind)
		end
		for _, wall in plan.walls do
			for _, piece in net.pieces do
				if overlap(wall, piece) then -- the box of a corner is bigger than its rubber
					local hit = piece.kind == "Straight"
					for x = wall.x - wall.w / 2 + 0.4, wall.x + wall.w / 2 - 0.4, 0.2 do
						for z = wall.z - wall.d / 2 + 0.4, wall.z + wall.d / 2 - 0.4, 0.2 do
							hit = hit or Belts.on(net, x, z)
						end
					end
					check("no wall across a belt", not hit, `{wall.x} {wall.z} {wall.w} {wall.d} belt {piece.belt} {piece.kind} {piece.x} {piece.z} {piece.w} {piece.d}`)
				end
			end
		end

		-- Everybody gets everywhere, with the belts and the gates in the way.
		local solid, gates = maze.solid(plan), Airport.gates(plan)
		check("four gates", #gates == 4)
		local closed = with(plan, solid, plan.locks)
		local _, player = walker(closed, 2)
		local _, two = walker(closed, 3) -- with something heavy in the arms
		local _, big = walker(closed, 6)
		local _, stepping = walker(with(plan, plan.locks), 2) -- and over the belts
		local _, opened = walker(with(plan, solid), 2)
		for i, room in plan.rooms do
			if room.kind == "Stairs" then
				continue
			end
			local foot, heavy, hunter, behind = false, false, false, false
			for dx = -room.box.w / 2 + 6, room.box.w / 2 - 6, 4 do
				for dz = -room.box.d / 2 + 6, room.box.d / 2 - 6, 4 do
					local x, z = room.box.x + dx, room.box.z + dz
					foot, heavy, hunter, behind = foot or player(x, z, 2), heavy or two(x, z, 2), hunter or big(x, z, 2), behind or opened(x, z, 2)
				end
			end
			if room.locked then
				check("a gate keeps its room shut", not foot and not hunter and not room.wide)
				check("open, it lets people in", behind)
			else
				check("every room on foot without a belt", foot, room.kind)
				check("with something heavy too", heavy or not room.wide, room.kind)
				check("a big monster gets into the wide ones and nowhere else", hunter == room.wide, room.kind)
			end
		end
		-- Nobody is caught anywhere: with the belts as floor, every free spot has a way home.
		local island = 0
		for _, list in { plan } do
			local floor = Grid.new(maze, list, 2)
			local reach = Grid.search(floor, { x = 0, z = 10 }, math.huge)
			for at, blocked in floor.blocked do
				island += if not blocked and not reach.cost[at] then 1 else 0
			end
		end
		check("nobody is locked in", island == 0, `{island} spots`)
		-- Curtains are for people and small monsters.
		local small, wide = Grid.new(maze, plan, 2), Grid.new(maze, plan, 6)
		for _, hole in net.holes do
			check("people fit through a curtain", Grid.open(small, hole.x, hole.z), `{hole.belt} {hole.x} {hole.z} {hole.along}`)
			check("big monsters do not", not Grid.open(wide, hole.x, hole.z))
		end

		-- What there is to find lies beside the belts.
		local _, seen = nil, 0
		for _, list in { plan.loot, plan.food, plan.hides, { plan.chicken, plan.hunter } } do
			for _, spot in list do
				seen += 1
				check("nothing lies on a belt", spot.z > 380 or not Belts.near(net, spot.x, spot.z, 0) or (spot.x - net.landing.x) ^ 2 + (spot.z - net.landing.z) ^ 2 < 25)
				check("found without a belt", opened(spot.x, spot.z, 2))
			end
		end
		check("the target is not behind a gate", not plan.rooms[plan.chicken.room].locked and not plan.rooms[plan.hunter.room].locked)
		local sites = DepthMap.new(maze, plan, {}, seed)
		check("enough places for tasks", #sites.spots >= 25, `{#sites.spots}`)
		for _, spot in sites.spots do
			check("no task on a belt", spot.z > 380 or not Belts.near(net, spot.x, spot.z, 2))
			check("no task behind a gate", not plan.rooms[spot.room].locked)
			check("a task can be brought home on foot", player(spot.x, spot.z, 3))
		end

		for _, link in plan.links do -- the names beside the doorways
			local side = Airport.beside(net, link, link.width / 2 + 3.4)
			signs[if side == 0 then "above" elseif side < 0 then "other" else "same"] += 1
			for _, hole in net.holes do
				local x, z = link.x + (if link.along == "X" then side else 0), link.z + (if link.along == "X" then 0 else side)
				check("no name hangs on a curtain", side == 0 or hole.along ~= link.along or math.abs(hole.x - x) + math.abs(hole.z - z) >= 8.7 or math.abs(if link.along == "X" then hole.z - z else hole.x - x) > 2)
			end
		end

		-- Its own things.
		local arches = Belts.arches(plan, seed)
		check("six arches", #arches == 6, `{#arches}`)
		for i, arch in arches do
			check("no arch at the first room", arch.a ~= 1 and arch.b ~= 1)
			check("the same arches again", Belts.arches(plan, seed)[i] == arch)
		end
		local lever = Airport.lever(plan)
		check("a lever", lever ~= nil)
		if lever then
			controls += if plan.things[lever.thing].kind == "ControlDesk" and lever.z > 380 then 1 else 0
			check("a hand reaches it", (if plan.things[lever.thing].kind == "BaggageTower" then stepping else player)(lever.x + lever.outX * 2.5, lever.z + lever.outZ * 2.5, 4))
		end
		local boards, towers = 0, 0
		for _, thing in plan.things do
			boards += if thing.kind == "FlapBoard" then 1 else 0
			towers += if thing.kind == "BaggageTower" and thing.x == net.x and thing.z == net.z then 1 else 0
			check("known furniture", Furniture.List[thing.kind] ~= nil)
		end
		check("one flap board", boards == 1, `{boards}`)
		check("the tower in the middle of the carousel", towers == 1)
		local pilot = Airport.pilot(plan)
		pilots += if pilot then 1 else 0
		if pilot then
			check("the pilot can be reached", player(pilot.x + pilot.outX * 4, pilot.z + pilot.outZ * 4, 5))
		end
		windows += if Airport.window(plan, maze.Half) then 1 else 0
		-- Luggage put down anywhere on the ground floor finds a belt.
		local nexts = Airport.slope(net, maze, maze.walk(plan, 2))
		for k = 1, math.min(6, #plan.loot) do
			local spot = plan.loot[k]
			if spot.z < 380 then
				local x, z = spot.x, spot.z
				local left = 200 * 10
				while x and z and not Belts.on(net, x, z) and left > 0 do
					x, z = Airport.roll(net, maze, nexts, x, z, 0.1)
					left -= 1
				end
				check("luggage rolls onto a belt", x ~= nil and left > 0)
			end
		end
	end
	check("nearly always a window and a pilot", windows >= (to - from + 1) * 0.8 and pilots >= (to - from + 1) * 0.95, `{windows} {pilots}`)
	check("nearly always an upper storey with the lever", flat <= (to - from + 1) * 0.06 and controls >= (to - from + 1) * 0.84, `{flat} flat, {controls} levers upstairs`)
	local count = to - from + 1
	local list = {}
	for rule, number in kinds do
		table.insert(list, `{number} x {rule}`)
	end
	return `airport maps {from} to {to}: {checks} checks, belts {math.round(shortest)} to {math.round(longest)} long, {merged} of {count * 5} join another, {windows} windows, {pilots} pilots, {flat} without an upper storey, {controls} levers upstairs, names beside {signs.same}, on the other side {signs.other}, above {signs.above}, {math.round(slow / count * 1000)} ms on average and {math.round(slowest * 1000)} ms at worst to plan, `
		.. (if #failed == 0 then "all pass" else `FAILED\n{table.concat(list, "\n")}\n{table.concat(failed, "\n")}`)
end
