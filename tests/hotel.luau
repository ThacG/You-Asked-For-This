--!strict
-- The lift that never goes where you press, and the guest rooms with their keys. return function: true when all is well.
return function(Lift: any, Guests: any): string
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
	return `hotel: {fine} checks`
end
