--!strict
-- Saved runs, pay and teleport retries, with memory instead of data stores and pretend teleports.
-- Run it in Studio in edit mode: call the returned function with the modules named below.
return function(M: { Bank: any, Records: any, Flight: any }): string
	local Bank, Records, Flight = M.Bank, M.Records, M.Flight
	local passed, failed = 0, {}
	local count = 0
	local function test(name: string, fn: (string) -> ())
		count += 1
		local ok, problem = pcall(fn, `test-run-{count}`)
		if ok then
			passed += 1
		else
			table.insert(failed, `{name}: {problem}`)
		end
	end
	local function eq(got: any, want: any)
		if got ~= want then
			error(`expected {want}, got {got}`, 2)
		end
	end
	local function full(id: string, status: string, at: number, extra: { [string]: any }): any
		local record: any = { run = { id = id, capsule = "Clock", crew = { 11, 12 } }, items = {}, status = status, at = at }
		for key, value in extra do
			record[key] = value
		end
		return record
	end

	-- Tickets
	test("a ticket holds the capsule, the crew in seat order and a seed", function(id)
		Records.open(id, "Clock", { 11, 12 }, 5, 100)
		local run = Records.read(id).run
		eq(run.fresh, true); eq(run.capsule, "Clock"); eq(run.crew[2], 12); eq(run.seed, 5)
		eq(Records.judge(Records.read(id), 100), "play")
	end)
	test("a run ID is written once", function(id)
		Records.open(id, "Clock", { 11 }, 5, 100); Records.open(id, "Tape", { 99 }, 6, 101)
		eq(Records.read(id).run.capsule, "Clock")
	end)
	test("a cancelled ticket pays nothing and cannot be played", function(id)
		Records.open(id, "Clock", { 11 }, 5, 100); Records.cancel(id)
		eq((Records.settle(id, 101)), "pay"); eq(next(Records.read(id).pay), nil)
	end)
	test("a run that began cannot be cancelled", function(id)
		Records.open(id, "Clock", { 11, 12 }, 5, 100); Records.save(id, full(id, "Running", 110, {})); Records.cancel(id)
		eq(Records.read(id).status, "Running")
	end)

	-- Settling
	test("a running run is left alone", function(id)
		Records.save(id, full(id, "Running", 100, { ifCrashed = { ["11"] = 50 } }))
		eq((Records.settle(id, 200)), "play"); eq(Records.read(id).status, "Running")
	end)
	test("a crashed run pays the last safe room", function(id)
		Records.save(id, full(id, "Running", 100, { ifCrashed = { ["11"] = 50 }, ifLost = { ["11"] = 10 } }))
		eq((Records.settle(id, 300)), "crashed"); eq(Records.read(id).status, "Closed"); eq(Records.read(id).pay["11"], 50)
		eq((Records.settle(id, 301)), "pay")
	end)
	test("a crew that never came back gets the consolation", function(id)
		Records.save(id, full(id, "Waiting", 100, { waitUntil = 700, ifCrashed = { ["11"] = 50 }, ifLost = { ["11"] = 10 } }))
		eq((Records.settle(id, 699)), "play"); eq((Records.settle(id, 700)), "expired"); eq(Records.read(id).pay["11"], 10)
	end)
	test("a server that wakes up late cannot reopen a settled run", function(id)
		Records.save(id, full(id, "Running", 100, {})); Records.settle(id, 300)
		eq(Records.save(id, full(id, "Running", 301, {})), false); eq(Records.read(id).status, "Closed")
	end)
	test("an unknown run is gone", function(id)
		eq((Records.settle(id, 1)), "gone")
	end)

	-- Money
	test("pay arrives once per run and clears the way back", function(id)
		local who = 9000 + count
		Bank.enlist(who, id)
		eq(Bank.read(who).run, id); eq(Bank.pay(who, id, 40), true); eq(Bank.pay(who, id, 40), false)
		eq(Bank.read(who).coins, 40); eq(Bank.read(who).run, nil)
	end)
	test("late pay for an old run keeps the new run", function(id)
		local who = 9000 + count
		Bank.enlist(who, "older"); Bank.enlist(who, id)
		eq(Bank.pay(who, "older", 5), true); eq(Bank.read(who).run, id)
	end)
	test("pay is never negative or broken", function(id)
		local who = 9000 + count
		Bank.pay(who, id, -50); eq(Bank.read(who).coins, 0)
		Bank.pay(who, id .. "b", 7.9); eq(Bank.read(who).coins, 7)
	end)

	-- Flights. A pretend player is a folder inside Players, and flying away removes it.
	local Players = game:GetService("Players")
	local launch, tries, patience = Flight.launch, Flight.Tries, Flight.Patience
	Flight.Tries, Flight.Patience = 3, 0.5
	local function people(n: number): { any }
		local list = {}
		for i = 1, n do
			list[i] = Instance.new("Folder")
			list[i].Name, list[i].Parent = "Pretend", Players
		end
		return list
	end
	local function away(list: { any })
		for _, item in list do
			item.Parent = nil
		end
	end
	test("everyone leaves together, in the server of their run", function(id)
		local group, calls = people(4), {}
		Flight.launch = function(place, list, options)
			table.insert(calls, { place = place, n = #list, server = options.ReservedServerId })
			away(list)
		end
		eq(#Flight.send(77, group, id), 0); eq(#calls, 1); eq(calls[1].n, 4); eq(calls[1].place, 77); eq(calls[1].server, id)
	end)
	test("an error is retried", function()
		local group, calls = people(2), 0
		Flight.launch = function(_, list)
			calls += 1
			if calls < 3 then
				error("pretend outage")
			end
			away(list)
		end
		eq(#Flight.send(77, group), 0); eq(calls, 3)
	end)
	test("only the ones left behind are tried again", function()
		local group, sizes = people(3), {}
		Flight.launch = function(_, list)
			table.insert(sizes, #list)
			away({ list[1] })
		end
		eq(#Flight.send(77, group), 0); eq(table.concat(sizes, ","), "3,2,1")
	end)
	test("after the last try the group is handed back", function()
		local group, calls = people(2), 0
		Flight.launch = function()
			calls += 1
			error("pretend outage")
		end
		eq(#Flight.send(77, group), 2); eq(calls, 3)
		away(group)
	end)
	Flight.launch, Flight.Tries, Flight.Patience = launch, tries, patience

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
