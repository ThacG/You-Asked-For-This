--!strict
-- Are the special things of every place where people can use them? ids: the places to look at. of: the generator of a place.
return function(ids: { string }, of: (string) -> any, Gadgets: any, Places: any, Contract: any, RunText: any, Fit: any, Smash: any, Furniture: any): string
	local failed: { string }, checks, notes = {}, 0, {}
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local seen, first = {}, {}
	for _, id in Contract.places do
		local row, tips = Places.List[id], RunText.PlaceTips[id]
		check(`{id} has something of its own`, row ~= nil and not seen[row.only])
		seen[row.only] = true
		check(`{id} explains it`, tips ~= nil and #tips >= 3 and not first[tips[1]])
		first[tips[1]] = true
		for _, tip in tips do
			check(`{id} short tips`, #tip <= 48)
		end
		check(`{id} has a size`, Fit.Rows.Places[id] ~= nil)
		local floors = Places.Floors[id]
		check(`{id} says how many floors it has`, type(floors) == "number" and floors >= 1 and floors % 1 == 0)
		check(`{id} has more time with more floors`, if floors == 1 then Places.time(id, 300) == 300 else Places.time(id, 300) >= 300 * (1 + 0.1 * (floors - 1)))
	end
	for kind, row in Furniture.List do
		check(`{kind} breaks like itself`, Smash.Class[kind] == row.class)
	end
	for _, id in ids do
		local maze, row = of(id), Places.List[id]
		local fewest, most, near = math.huge, 0, math.huge
		for seed = 1, if maze.Land then 120 else 25 do
			local plan = maze.plan(seed)
			local list = Gadgets.place(id, plan, maze, seed)
			fewest, most = math.min(fewest, #list), math.max(most, #list)
			local again = Gadgets.place(id, plan, maze, seed)
			local foot = maze.walk(plan, 2)
			for i, one in list do
				check(`{id} same again`, again[i].x == one.x and again[i].z == one.z)
				local x, z = one.x + one.outX * 3, one.z + one.outZ * 3
				check(`{id} can be reached`, foot[math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1] ~= nil)
				local box = plan.rooms[one.room].box
				check(`{id} is in its room{if maze.Land and maze.Land.walled then " " .. one.kind .. " by " .. math.ceil(math.max(math.abs(x - box.x) - box.w / 2, math.abs(z - box.z) - box.d / 2)) else ""}`, math.abs(x - box.x) <= box.w / 2 and math.abs(z - box.z) <= box.d / 2)
				if one.pair then
					local other = list[one.pair]
					local far = math.sqrt((one.x - other.x) ^ 2 + (one.z - other.z) ^ 2)
					check(`{id} pairs`, (other.pair == i or row.only == "Cannons") and one.pair ~= i)
					near = math.min(near, far)
				end
			end
			check(`{id} partners are far apart`, near >= 60)
			if row.only == "Gates" then
				local levers = {}
				for _, one in list do
					levers[one.shift] = (levers[one.shift] or 0) + 1
				end
				for i in plan.shifts do
					check(`a lever on both sides of gate`, levers[i] == 2)
				end
			elseif row.only == "Hides" or row.only == "Fires" or row.only == "Traffic" or row.only == "Tide" or row.only == "Cannons" or row.only == "Siege" or row.only == "Dig" or row.only == "Trades" or row.only == "Cold" or row.only == "Sugar" or row.only == "Lava" or row.only == "Air" then
				check(`{#list} of {row.least} in {id}`, #list >= row.least)
				if row.only == "Dig" then
					local hoards, count = Gadgets.hoards(#list, seed, row), {}
					for i, what in hoards do
						count[what] = (count[what] or 0) + 1
						check("the same hoards again", Gadgets.hoards(#list, seed, row)[i] == what)
					end
					check("one chest, some loot, some nests", count.Chest == 1 and count.Loot == row.loot and count.Nest == row.nests)
				end
			elseif row.only == "Lift" or row.only == "Belts" or row.only == "Slides" or row.only == "Swell" then
				check(`{id} has no gadgets of its own`, #list == 0)
			elseif row.only == "Lasers" then
				check(`{#list} of {row.count} in {id}`, #list >= row.count - 1)
				local beams, low = Gadgets.beams(plan, seed, row.share), 0
				check("enough beams", #beams >= 12)
				for i, beam in beams do
					local link = plan.links[beam.link]
					low += if beam.low then 1 else 0
					check("the first room is free", link.a ~= 1 and link.b ~= 1)
					check("same beams again", Gadgets.beams(plan, seed, row.share)[i].link == beam.link)
				end
				check("both kinds", low >= 3 and #beams - low >= 3)
			elseif row.only == "Tractor" then
				check("every can can be reached", #list == row.least)
			elseif row.only == "Vines" then
				check("the jungle needs no gadgets", #list == 0)
			elseif row.only == "Cages" then
				local count: { [string]: number } = {}
				for _, one in list do
					count[one.kind] = (count[one.kind] or 0) + 1
				end
				check("a lever for every animal, a trough for all but one, three buckets and two levers for the treasure", #list == row.least and count.ZooLever == 8 and count.ZooFeeder == 7 and count.ZooBin == 3 and count.ZooTwin == 2)
			elseif row.only == "Rides" then
				local count: { [string]: number } = {}
				for _, one in list do
					count[one.kind] = (count[one.kind] or 0) + 1
				end
				check("a lever for every ride and one at the other station, three stalls and the bell", count.ParkLever == 7 and count.ParkStall == 3 and count.ParkBell == 1)
			elseif row.only == "Prints" then
				check("the moon needs no gadgets", #list == 0)
			elseif row.only == "Ceiling" then
				check("the ceiling needs no gadgets", #list == 0)
			elseif row.only == "Weightless" then
				local before = {}
				for round = 0, 1 do
					local rooms = Gadgets.weightless(plan, seed, round, row.share)
					check("some rooms", #rooms >= 8 and #rooms < #plan.rooms / 2)
					for _, room in rooms do
						check("not in front of the capsule", room ~= 1 and plan.rooms[room].wide)
						before[room] = true
					end
				end
				for round = 2, 4 do
					Gadgets.weightless(plan, seed, round, row.share)
				end
			else
				check(`{#list} of {row.count} in {id}`, #list >= row.count - 2)
			end
		end
		table.insert(notes, `{id}: {fewest} to {most} gadgets{if near < math.huge then `, partners at least {math.floor(near)} studs apart` else ""}`)
	end
	return `{checks - #failed}/{checks} passed\n{table.concat(notes, "\n")}{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ", 1, math.min(20, #failed)) else ""}`
end
