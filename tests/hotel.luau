--!strict
-- The lift that never goes where you press, and the guest rooms with their keys. return function: true when all is well.
return function(Lift: any, Guests: any, Hotel: any, maze: any, Furniture: any, Grid: any): string
	local fine = 0
	local function check(what: string, ok: any)
		if not ok then
			error(`hotel: {what}`, 0)
		end
		fine += 1
	end
	local function ride(rules: any, blocked: boolean?, heavy: boolean?): ({ any }, number)
		local events, time = {}, 0
		repeat
			for _, event in Lift.step(rules, 0.1, blocked == true, heavy == true) do
				table.insert(events, event)
			end
			time += 0.1
		until (rules.mode == "Open" and rules.at == rules.goal) or time > 60
		return events, time
	end
	local function wait(rules: any, seconds: number)
		for _ = 1, seconds * 10 + 1 do
			Lift.step(rules, 0.1, false, false)
		end
	end

	-- A thousand rides: never where it was, every door comes up about as often
	local seen = { 0, 0, 0, 0 }
	local rules = Lift.new(4, 11)
	for _ = 1, 1000 do
		local from = rules.at
		assert(Lift.press(rules, from, true))
		ride(rules)
		if rules.at == from or rules.at < 1 or rules.at > 4 then
			error(`hotel: from {from} to {rules.at}`, 0)
		end
		seen[rules.at] += 1
		wait(rules, Lift.Rest)
	end
	for door, count in seen do
		check(`door {door} comes up`, count > 180 and count < 320)
	end

	-- What happens in which order, and how long it takes
	rules = Lift.new(4, 3)
	check("presses", Lift.press(rules, 1, true))
	check("not twice", not Lift.press(rules, 1, true))
	local events, time = ride(rules)
	check("four events", #events == 4 and events[1].kind == "Shut" and events[2].kind == "Gone" and events[3].kind == "Bell" and events[4].kind == "Here")
	check("the bell rings where it arrives", events[3].door == rules.at)
	check("as long as it says", math.abs(time - Lift.Shut - Lift.Ride) < 0.35)
	local ok, why = Lift.press(rules, rules.at, true)
	check("rests", not ok and why == "LiftRests")
	wait(rules, Lift.Rest)
	Lift.press(rules, rules.at, true)
	_, time = ride(rules, false, true)
	check("slower with a load", math.abs(time - Lift.Shut - Lift.Heavy) < 0.35)

	-- Called from outside it comes to that door
	wait(rules, Lift.Rest)
	local other = rules.at % 4 + 1
	ok, why = Lift.press(rules, rules.at, false)
	check("is here already", not ok and why == "LiftHere")
	check("no such door", not Lift.press(rules, 9, false) and not Lift.press(rules, 0, false))
	check("nobody presses inside from another door", not Lift.press(rules, other, true))
	ok, why = Lift.press(rules, other, false)
	ride(rules)
	check("comes when called", ok and why == "LiftComes" and rules.at == other)

	-- Somebody in the gate holds it, but not for ever
	wait(rules, Lift.Rest)
	Lift.press(rules, rules.at, true)
	_, time = ride(rules, true)
	check("holds the gate", time > Lift.Shut + Lift.Ride + Lift.Patience - 0.3 and time < Lift.Shut + Lift.Ride + Lift.Patience + 0.6)

	-- The floor that is not on the dial: once, not on the first ride, on the fourth at the latest, and it comes back by itself
	for seed = 1, 60 do
		rules = Lift.new(4, seed, true)
		local at, times = 0, 0
		for trip = 1, 12 do
			Lift.press(rules, rules.at, true)
			local list = ride(rules)
			if rules.at == 0 then
				at, times = trip, times + 1
				if list[#list].kind ~= "Extra" then
					error("hotel: no word about the extra floor", 0)
				end
				if Lift.press(rules, 0, true) then
					error("hotel: leaves the extra floor too early", 0)
				end
				wait(rules, Lift.Extra - 1)
				if rules.mode ~= "Open" then
					error("hotel: the extra floor is too short", 0)
				end
				wait(rules, 1.5)
				ride(rules)
				if rules.at < 1 then
					error("hotel: does not come back", 0)
				end
			end
			wait(rules, Lift.Rest)
		end
		if times ~= 1 or at < 2 or at > 4 then
			error(`hotel: seed {seed} went up {times} times, first on ride {at}`, 0)
		end
	end
	check("the extra floor", true)
	check("in the cabin", Lift.inside(0, 0) and Lift.inside(4, -4) and not Lift.inside(0, 6) and Lift.gate(0, 5.5) and not Lift.gate(5, 5.5) and not Lift.gate(0, 2))

	-- Rooms
	local lived, good, all = 0, 0, 0
	for seed = 1, 400 do
		local house = Guests.new(6, seed)
		local marks, guests = {}, 0
		for _, room in house.rooms do
			if marks[room.mark] then
				error("hotel: two rooms with one picture", 0)
			end
			marks[room.mark] = true
			guests += if room.taken then 1 else 0
			good += if room.rank >= 4 then 1 else 0
			all += 1
		end
		lived += guests
	end
	check("one room is lived in", lived == 400)
	check("one good thing out of three", math.abs(good / all - Guests.Good) < 0.04)
	check("a small house is empty", not Guests.new(2, 5).rooms[1].taken and not Guests.new(2, 5).rooms[2].taken)
	check("never more rooms than pictures", #Guests.new(9, 1).rooms == 6)

	local house = Guests.new(6, 7)
	local empty, full = 0, 0
	for i, room in house.rooms do
		if room.taken then
			full = i
		else
			empty = i
		end
	end
	check("locked", Guests.open(house, empty, 5) == "Locked" and Guests.open(house, empty, 0) == "Locked")
	check("a key is taken once", Guests.take(house, house.rooms[empty].mark, 5) and not Guests.take(house, house.rooms[empty].mark, 6))
	check("only the owner opens", Guests.open(house, empty, 6) == "Locked")
	check("silence", Guests.knock(house, empty) == "KnockQuiet")
	check("opens", Guests.open(house, empty, 5) == "Open" and house.rooms[empty].open)
	check("once", Guests.open(house, empty, 5) == "Already" and Guests.knock(house, empty) == nil)
	check("a cough", Guests.knock(house, full) == "KnockCough")
	Guests.take(house, house.rooms[full].mark, 5)
	check("a pillow", Guests.open(house, full, 5) == "Pillow" and not house.rooms[full].open)
	check("and no second one", Guests.open(house, full, 5) == "Locked" and not Guests.take(house, house.rooms[full].mark, 5))
	local other2 = if empty > 1 and empty - 1 ~= full then empty - 1 else (empty + 1) % 6 + 1
	local mark = house.rooms[other2].mark
	Guests.take(house, mark, 8)
	local fell = Guests.drop(house, 8)
	check("keys fall", #fell == 1 and fell[1] == mark and Guests.take(house, mark, 9))
	check("nothing to drop", #Guests.drop(house, 77) == 0)
	check("the minibar", Guests.snack(house, 1) and not Guests.snack(house, 1) and Guests.price(1) == 12 and Guests.price(5) > Guests.price(4))
	-- Whole hotels, many of them: every key, lift door and safe house can be reached with all the locked doors shut.
	local tightest = math.huge
	for seed = 1, 60 do
		local plan = maze.plan(seed)
		local what = `seed {seed}: `
		check(what .. "its own seed", plan.seed == seed)
		check(what .. "six locked rooms", #(plan.locks or {}) == 6)
		local shutWalls = table.clone(plan.walls)
		for _, lock in plan.locks do
			table.insert(shutWalls, lock)
		end
		local shut = table.clone(plan)
		shut.walls = shutWalls
		local function walk(floorPlan: any, body: number): (any, (number, number, number?) -> boolean)
			local floor = Grid.new(maze, floorPlan, body)
			local reach = Grid.search(floor, { x = 0, z = 10 }, math.huge)
			return floor, function(x: number, z: number, near: number?): boolean
				local id = Grid.nearest(floor, x, z)
				if not id or not reach.cost[id] then
					return false
				end
				local p = Grid.at(floor, id)
				return (p.x - x) ^ 2 + (p.z - z) ^ 2 <= (near or 6) ^ 2
			end
		end
		local _, player = walk(shut, 2)
		local _, opened = walk(plan, 2)
		local _, hunter = walk(shut, 6)
		local guests, linen, luggage, stairs = 0, 0, 0, 0
		for i, room in plan.rooms do
			local box = room.box
			if room.kind == "Guest" then
				guests += 1
				check(what .. "locked means locked", room.locked and room.wide == false)
			end
			linen += if room.kind == "Storage" then 1 else 0
			luggage += if room.kind == "Server" then 1 else 0
			local found, behind, big = false, false, false
			for dx = -14, 14, 4 do
				for dz = -14, 14, 4 do
					found = found or player(box.x + dx, box.z + dz, 3)
					behind = behind or opened(box.x + dx, box.z + dz, 3)
					big = big or hunter(box.x + dx, box.z + dz, 3)
				end
			end
			if room.kind == "Guest" then
				check(what .. `guest room {i} only with its key`, not found and behind)
			else
				check(what .. `room {i} {room.kind}`, found)
				check(what .. `hunters in the wide {room.kind} and nowhere narrow`, big == room.wide or room.id == 1)
			end
		end
		check(what .. "linen and luggage rooms", linen >= 1 and luggage >= 1 and guests == 6)
		for _, thing in plan.things do
			stairs += if thing.kind == "CurvedStairs" then 1 else 0
		end
		check(what .. "one pair of stairs", stairs == 1)
		local doors = Hotel.doors(plan)
		local c = {} for _, t in plan.things do c[t.kind] = (c[t.kind] or 0) + 1 end local list = {} for k, v in c do table.insert(list, k .. "=" .. v) end check(what .. "four doors " .. #doors .. " " .. table.concat(list, " "), #doors == 4 and doors[1].kind == "Hall" and doors[4].kind == "Door")
		for i, door in doors do
			local x, z = Hotel.toMap(door, 0, Hotel.Cabins[door.kind].front - 1)
			check(what .. `lift door {i} for players`, player(x, z))
			check(what .. `lift door {i} is not in a locked room`, opened(x, z))
			local lx, lz = Hotel.toDoor(door, x, z)
			check(what .. "there and back", math.abs(lx) < 0.01 and math.abs(lz - Hotel.Cabins[door.kind].front + 1) < 0.01)
			for j = i + 1, 4 do
				local apart = (door.x - doors[j].x) ^ 2 + (door.z - doors[j].z) ^ 2
				tightest = math.min(tightest, apart)
			end
		end
		local keys = Hotel.keys(plan, 6, seed)
		local marks, hung = {}, 0
		for _, key in keys do
			marks[key.mark] = true
			hung += if key.wall then 1 else 0
			local near = false -- within arm's length of a place where somebody can stand
			for dx = -6, 6, 2 do
				for dz = -6, 6, 2 do
					near = near or player(key.x + dx, key.z + dz, 2)
				end
			end
			local r = "?" for _, room in plan.rooms do if math.abs(key.x - room.box.x) < room.box.w / 2 and math.abs(key.z - room.box.z) < room.box.d / 2 then r = room.kind end end check(what .. `the {key.mark} key can be taken {key.x} {key.z} {r} {key.wall}`, near)
		end
		local count = 0
		for _ in marks do
			count += 1
		end
		check(what .. "six keys, three on the wall", #keys == 6 and count == 6 and hung == 3)
		local bars = 0
		for _, thing in plan.things do
			bars += if thing.kind == "MiniBar" then 1 else 0
		end
		check(what .. "a minibar somewhere", bars >= 1)
	end
	check(`doors far apart: {math.sqrt(tightest)}`, tightest >= 45 ^ 2)
	for _, mark in Guests.Marks do
		check(`a picture for {mark}`, Hotel.Pictures[mark] ~= nil and #Hotel.Pictures[mark] >= 3)
	end
	for _, kind in { "Hall", "Door" } do
		local cabin = Hotel.Cabins[kind]
		for x = -8, 8, 1 do
			for z = -6, 9, 1 do
				local px, pz = Hotel.place(kind, x, z)
				check("never put into a wall", math.abs(px) <= cabin.half - 1 and pz >= cabin.back and pz < cabin.gate and Hotel.where(kind, px, pz) == "Cabin")
				local qx, qz, inside = Hotel.push(kind, x, z)
				check("pushed in or out", Hotel.where(kind, qx, qz) == (if inside then "Cabin" else "Front") or not inside)
			end
		end
	end
	-- Wherever you can stand in a cabin, you ride along.
	for kind, model in { Hall = "BrassLift", Door = "LiftDoor" } do
		local cabin, body = Hotel.Cabins[kind], 0.9
		local left: string?
		for x = 1 - Furniture[model].w / 2, Furniture[model].w / 2 - 1, 0.25 do
			for z = cabin.back - 1, cabin.gate, 0.25 do
				local free = true
				for _, solid in Furniture[model].solids do
					local low = solid[2] - solid[5] / 2
					free = free and (low > 5 or math.abs(x - solid[1]) >= solid[4] / 2 + body or math.abs(z - solid[3]) >= solid[6] / 2 + body)
				end
				if free and Hotel.where(kind, x, z) ~= "Cabin" then
					left = `{x}, {z}`
				end
			end
		end
		check(`{model} takes everybody along, not at {left}`, left == nil)
	end
	for name, row in Furniture do
		if name == "LiftDoor" or name == "CurvedStairs" then
			check(`{name} is there for good`, row.class == "Fixed")
		end
	end
	return `hotel: {fine} checks`
end
