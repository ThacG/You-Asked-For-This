--!strict
-- The houses of every place are looked over before its map is built: none is missing from the list, no slice takes long, and what comes
-- out in slices is the same as all at once.
return function(load: (any) -> any, maze: string): string
	local SERVER = "src/run/server"
	local Ahead, Turns, Upstairs = load(`{SERVER}/Ahead.luau`), load(`{SERVER}/Turns.luau`), load(`{SERVER}/Upstairs.luau`)
	local Lands, Field, Maze = load(`{SERVER}/Open/Lands.luau`), load(`{SERVER}/Open/Field.luau`), load(maze)
	local failed: { string }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local slices, slow, longest, all = 0, 0, 0, 0
	for id in Lands.List do
		local job = Turns.new(function()
			Ahead.work(id)
		end)
		local done, rounds = false, 0
		while not done do
			local clock = os.clock()
			done = Turns.go(job, os.clock() + 0.006)
			clock = os.clock() - clock
			rounds += 1
			slices, all, slow, longest = slices + 1, all + clock, slow + (if clock > 0.01 then 1 else 0), math.max(longest, clock)
		end
		check(`{id} is done in {rounds} slices`, rounds < 600)
	end
	check(`{slow} of {slices} slices took longer than 10 ms, the longest {math.round(longest * 1e4) / 10}`, slow <= 2 + slices / 100) -- the computer may be busy
	local real, late = Upstairs.model, {}
	local known: { [string]: boolean } = {}
	for _, id in { "School", "Mansion", "Museum", "Airport", "Pool" } do
		check(`{id} has no houses`, #Ahead.list(id) == 0)
	end
	for id in Lands.List do
		table.clear(known)
		for _, one in Ahead.list(id) do
			known[one.kind .. tostring(one.house)] = true
		end
		for seed = 1, 6 do
			local plan = Field.of(id).plan(seed)
			Upstairs.model = function(kind: string, house: boolean?): any
				local found = real(kind, house)
				if found and not known[kind .. tostring(house == true)] then
					late[`{id}: {kind}{if house then " as a house" else ""}`] = true
				end
				return found
			end
			Upstairs.homes(plan)
			Upstairs.model = real
		end
	end
	for name in late do
		check(`{name} is missing from the list`, false)
	end
	for _, kind in { "Diner", "LifeguardStation" } do
		local once = real(kind, true)
		local solids = load("src/run/shared/Furniture.luau").List[kind]
		local again = Upstairs.probe(solids.solids, { w = solids.w, d = solids.d })
		check(`{kind} is the same in slices`, #once.x == #again.x and table.concat(once.y, " ") == table.concat(again.y, " ") and table.concat(once.room, " ") == table.concat(again.room, " "))
	end
	return `{slices} slices, {math.round(all * 1000)} ms in all, the longest {math.round(longest * 1e4) / 10} ms\n{checks - #failed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
