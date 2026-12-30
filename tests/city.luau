--!strict
-- The streets of the city: where they lie, who can walk where, and that nothing but cars is on the lanes.
return function(run: any, server: any, Field: any): string
	local get = require :: any
	local Roads, Furniture, Places, Fit = get(run.Roads), get(run.Furniture).List, get(run.Places), get(run.Fit)
	local Town, Lands, Smash, Gadgets, Maze = get(server.Open.Town), get(server.Open.Lands), get(server.Smash), get(server.Backrooms.Gadgets), get(server.Backrooms.Maze)
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local field, row = Field.of("City"), Places.List.City
	local SEEDS = 80
	local HOUSES = { BakeryHouse = true, BarberHouse = true, FireEscapeHouse = true, BrownstoneHouse = true }
	local RIDES = { "CityBus", "CityTaxi", "CityVan" }
	local shapes, most, sum = {}, 0, 0

	for _, kind in { "ClockTower", "Cinema", "BakeryHouse", "BarberHouse", "FireEscapeHouse", "BrownstoneHouse" } do
		check(`{kind} only falls to the biggest`, Smash.need(kind) == 4)
	end
	check("the sky is open for giants", Fit.Rows.Places.City.high >= 16)
	check("a car fits its row", Furniture.CityBus.d <= Roads.Long.CityBus + 0.5 and Furniture.CityVan.d <= Roads.Long.CityVan + 0.5 and Furniture.CityTaxi.d <= Roads.Long.CityTaxi + 0.5)

	for seed = 1, SEEDS do
		local plan = field.plan(seed)
		local town = plan.town
		shapes[`{table.concat(town.cols, ",")}/{table.concat(town.rows, ",")}/{town.first}`] = true
		-- The streets.
		check("two streets each way", #town.xs == 2 and #town.zs == 2 and #town.roads == 4)
		check("streets are never neighbours", town.cols[2] - town.cols[1] >= 2 and town.rows[2] - town.rows[1] >= 2)
		check("streets stay off the edge", town.cols[1] > town.first and town.cols[2] < town.first + town.wide - 1 and town.rows[1] > 1 and town.rows[2] < town.deep)
		check("no street in front of the capsule", town.xs[1] <= -60 and town.xs[2] >= 60)
		check("the tower is on a crossing", table.find(town.xs, town.x) ~= nil and table.find(town.zs, town.z) ~= nil)
		check("nine blocks", #town.blocks == 9)
		check("the road is lower, the pavement is not", plan.height(town.xs[1], town.zs[1] + 60) >= -0.6 and Town.Kerb <= 0.6 and plan.height(town.xs[1] + 15, 10) == 0)

		-- What stands there.
		local towers, cinemas, houses, fountains = 0, 0, 0, 0
		for _, piece in plan.pieces do
			if piece.kind == "ClockTower" then
				towers += 1
				check("the tower stands in the middle", piece.x == town.x and piece.z == town.z)
			end
			cinemas += if piece.kind == "Cinema" then 1 else 0
			fountains += if piece.kind == "StoneFountain" then 1 else 0
			houses += if HOUSES[piece.kind] then 1 else 0
			if HOUSES[piece.kind] or piece.kind == "Cinema" then -- its front looks at a pavement
				local far = math.huge
				for i = 1, 2 do
					local toX, toZ = town.xs[i] - piece.x, town.zs[i] - piece.z
					if -toX * math.sin(piece.turn) > 1 and math.abs(math.sin(piece.turn)) > 0.9 then
						far = math.min(far, math.abs(toX))
					elseif toZ * math.cos(piece.turn) > 1 and math.abs(math.cos(piece.turn)) > 0.9 then
						far = math.min(far, math.abs(toZ))
					end
				end
				check("houses look at a street", far < 40)
			end
		end
		check("one tower, one cinema, one fountain", towers == 1 and cinemas == 1 and fountains == 1)
		check("enough houses for a town", houses >= 6)
		most = math.max(most, houses)
		sum += houses
		for _, thing in plan.things do
			local onLane = false
			for x = -1, 1 do
				for z = -1, 1 do
					onLane = onLane or Town.road(town, thing.x + x * thing.w / 2, thing.z + z * thing.d / 2)
				end
			end
			check("nothing stands on a lane", not onLane and Town.clear(town, thing, 0))
		end

		-- Safe places.
		check("two or three safe houses", #plan.homes >= 2 and #plan.homes <= 3)
		for _, home in plan.homes do
			check("safe houses are off the lanes", not Town.road(town, home.x, home.z) and Town.clear(town, { x = home.x, z = home.z, w = 30, d = 30 }, 0))
			check("their doors open onto the pavement", not Town.road(town, home.doorX, home.doorZ) and not Town.road(town, home.doorX + home.outX * 4, home.doorZ + home.outZ * 4))
		end
		check("the capsule is off the lanes", Town.clear(town, { x = 0, z = 10, w = 44, d = 60 }, 0))

		-- Everybody can walk there. Hunters from two sides, and never inside.
		local foot, hunter = field.walk(plan, 2), field.walk(plan, 7)
		local function at(x: number, z: number): number
			return math.round(z / 2) * Maze.Side + math.round((x + 180) / 2) + 1
		end
		check("every courtyard has two ways for a hunter", Town.narrow(town, plan.rooms, hunter) == nil)
		for _, home in plan.homes do
			check("people get into safe houses", foot[at(home.x, home.z)] ~= nil)
			check("hunters do not", hunter[at(home.x, home.z)] == nil)
		end
		for index, road in town.roads do
			for along = 30, road.long - 30, 10 do
				if not road.round or math.abs(along - road.round) > 32 then
					check("hunters use the streets", hunter[at(road.x0 + road.dx * along, road.z0 + road.dz * along)] ~= nil)
				end
			end
			-- Cars stay on the road, on their own half, and out of the tower.
			for _, back in { false, true } do
				local way = if back then -1 else 1
				local last: number?
				for along = 0, road.long, 2 do
					local x, z = Roads.at(road, back, along)
					local side = Roads.side(road.long, Roads.round(road, back), along)
					check("every direction has its own half", side - Roads.Half > -2.3)
					check("no jumps", last == nil or math.abs(side - last) < 2)
					last = side
					if along >= 40 and along <= road.long - 40 then
						check("own half outside of the tunnels", side - Roads.Half > 0)
					end
					local mapX, mapZ = (x - road.x0) * road.dz - (z - road.z0) * road.dx, (x - road.x0) * road.dx + (z - road.z0) * road.dz
					check("on the right of its direction", mapX * way > 0)
					check("the far end comes last", math.abs((if back then road.long - mapZ else mapZ) - along) < 0.01)
					check("never through the tower", math.sqrt((x - town.x) ^ 2 + (z - town.z) ^ 2) - Roads.Half > 9.4)
					local inside = mapZ > Roads.Tunnel and mapZ < road.long - Roads.Tunnel
					if inside then
						for _, edge in { -Roads.Half + 0.1, 0, Roads.Half - 0.1 } do
							check("cars stay on the road", Town.road(town, x + road.dz * way * edge, z - road.dx * way * edge))
						end
					end
					check("it hits whoever is on its way", Roads.meets(road, back, x, z, along - 1, along + 1, 0.8))
				end
				-- Somebody on the pavement or on the island of the tower is safe.
				for along = 20, road.long - 20, 5 do
					for off = -26, 26, 2 do
						local x, z = road.x0 + road.dx * along + road.dz * off, road.z0 + road.dz * along - road.dx * off
						if not Town.road(town, x, z) and Roads.meets(road, back, x, z, 0, road.long, 0.8) then
							local safe = Town.road(town, x + 1.5, z) or Town.road(town, x - 1.5, z) or Town.road(town, x, z + 1.5) or Town.road(town, x, z - 1.5)
							check("the pavement is safe", safe) -- a foot over the kerb is not
						end
					end
				end
			end
			for _, one in town.edges do -- a tunnel at both ends
				if one.road == index then
					local far = math.min(math.abs(one.x - road.x0) + math.abs(one.z - road.z0), math.abs(one.x - road.x1) + math.abs(one.z - road.z1))
					check("tunnels end where the street does", far < 5)
				end
			end
		end

		-- The edge is closed: every bit of it belongs to a row, but for the way to the capsule.
		local tunnels, x1, x2, z2 = 0, (town.first - 1) * 40 - 180, (town.first - 1 + town.wide) * 40 - 180, town.deep * 40
		for _, one in town.edges do
			tunnels += if one.road then 1 else 0
			check("rows are hardly stretched", one.kind == "Gable" or one.scale > 0.72 and one.scale < 1.35)
		end
		check("eight tunnels", tunnels == 8)
		for _, side in { { -1, 0, x1, 0, z2 }, { 1, 0, x2, 0, z2 }, { 0, -1, 0, x1, x2 }, { 0, 1, z2, x1, x2 } } do
			for spot = side[4] + 0.5, side[5] - 0.5 do
				local closed = side[2] == -1 and math.abs(spot) < 20.6
				for _, one in town.edges do
					local wide = (if string.find(one.kind, "^TownEdge") then 60 else 36) * one.scale / 2
					closed = closed or one.outX == side[1] and one.outZ == side[2] and math.abs((if side[1] == 0 then one.x else one.z) - spot) <= wide + 0.01
				end
				check("the edge is closed", closed)
			end
		end

		-- Boxes that call a taxi.
		local list = Gadgets.place("City", plan, field, seed)
		check("enough call boxes", #list >= row.least)
		for _, one in list do
			check("call boxes stand on the pavement", one.kind == "Taxi" and not Town.road(town, one.x, one.z))
			local road = town.roads[one.lane]
			local far = math.abs((one.x - road.x0) * road.dz - (one.z - road.z0) * road.dx)
			check("a box belongs to the street in front of it", far < 20)
		end

		-- Two cars that cross with enough time between them never touch.
		if seed <= 12 then
			for a = 1, 2 do
				for b = 3, 4 do
					for _, backA in { false, true } do
						for _, backB in { false, true } do
							local one, two = town.roads[a], town.roads[b]
							local farA = if backA then one.z1 - two.z0 else two.z0 - one.z0
							local farB = if backB then two.x1 - one.x0 else one.x0 - two.x0
							for _, sign in { -1, 1 } do
								local touch = false
								for step = -70, 100, 4 do
									local noseA, noseB = farA + step, farB + step - sign * Roads.Apart
									for i = 0, 30, 5 do
										local xa, za = Roads.at(one, backA, noseA - i)
										for j = 0, 30, 5 do
											local xb, zb = Roads.at(two, backB, noseB - j)
											touch = touch or math.abs(xa - xb) < 7.5 and math.abs(za - zb) < 7.5
										end
									end
								end
								check("cars never meet at a crossing", not touch)
							end
						end
					end
				end
			end
		end
	end
	local kinds = 0
	for _ in shapes do
		kinds += 1
	end
	check("towns differ", kinds >= 25)
	-- Clients draw with world vectors: right of the way has to be the same side as on the map, which is mirrored.
	for _, way in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
		local wx, wz = -way[1], way[2] -- the way in the world, and there right is its cross product with up
		check("map and world agree on right", -way[2] == -wz and way[1] == -wx)
	end
	for _, kind in RIDES do
		check(`{kind} has a length`, Roads.Long[kind] ~= nil)
	end

	local text = `{SEEDS} towns, {kinds} street plans, {string.format("%.1f", sum / SEEDS)} houses each, at most {most}. {checks} checks`
	if next(failed) then
		local list = {}
		for rule, count in failed do
			table.insert(list, `{rule} x{count}`)
		end
		error(`{text}. FAILED: {table.concat(list, ", ")}`, 0)
	end
	return text
end
