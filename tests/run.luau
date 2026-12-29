--!strict
-- Rules for a capsule run, without players, places or waiting.
-- Run it in Studio: call the returned function with the modules named below.
return function(M: { Run: any, Ledger: any, Contract: any, RunConfig: any, Capsules: any }): string
	local Run, Ledger, Contract, Config, Capsules = M.Run, M.Ledger, M.Contract, M.RunConfig, M.Capsules
	local passed, failed = 0, {}
	local function test(name: string, fn: () -> ())
		local ok, problem = pcall(fn)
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
	local function deal(seed: number, depth: number, crew: number, count: number)
		return Contract.deal(Config, seed, depth, crew, count)
	end
	local function start(...: string): any
		local crew = { ... }
		local run = Run.new(Config, deal, "run-1", "Stapler", crew, 7, 0)
		for _, id in crew do
			Run.arrive(run, id, 0)
		end
		return run
	end
	-- Takes a run to the vote after its current contract, starting at time now.
	local function toVote(run: any, now: number): number
		eq(Run.tick(run, now), "travel")
		Run.ready(run)
		eq(Run.tick(run, now + math.max(Config.FirstTravel, Config.TravelTime)), "open")
		eq(Run.settleContract(run, "won", false, now + 50), true)
		eq(run.phase, "Vote")
		return now + 50
	end

	-- Boarding
	test("a full crew leaves at once", function()
		eq(Run.tick(start("ann", "bob"), 0), "travel")
	end)
	test("the first doors wait for whoever is still loading", function()
		local run = start("ann", "bob")
		eq(Run.tick(run, 0), "travel")
		local late = Config.FirstTravel + 9
		eq(Run.tick(run, late), nil)
		Run.ready(run, late)
		eq(Run.tick(run, late + 1), nil) -- a moment before they open
		eq(Run.tick(run, late + 2), "open")
	end)
	test("a missing player is waited for, then the run starts without them", function()
		local run = Run.new(Config, deal, "r", "Stapler", { "ann", "bob" }, 7, 0)
		eq(Run.arrive(run, "ann", 5), 1)
		eq(Run.tick(run, 39.9), nil); eq(Run.tick(run, 40), "travel")
		eq(Run.arrive(run, "bob", 60), 2)
	end)
	test("strangers get no seat", function()
		eq(Run.arrive(start("ann"), "eve", 1), nil)
	end)
	test("a run nobody reaches fails", function()
		local run = Run.new(Config, deal, "r", "Stapler", { "ann" }, 7, 0)
		eq(Run.tick(run, 40), "failed"); eq(run.outcome, "Failed")
	end)
	test("travel waits for the map", function()
		local run = start("ann")
		Run.tick(run, 0); eq(Run.tick(run, 100), nil)
		Run.ready(run); eq(Run.tick(run, 101), "open")
	end)

	-- Votes
	test("a tie means return", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Return", now + 1)
		eq(Run.tick(run, now + 3.9), nil); eq(Run.tick(run, now + 4), "returned"); eq(run.outcome, "Returned")
	end)
	test("no votes means return after the full time", function()
		local run = start("ann")
		local now = toVote(run, 0)
		eq(Run.tick(run, now + 29.9), nil); eq(Run.tick(run, now + 30), "returned")
	end)
	test("the majority goes deeper", function()
		local run = start("ann", "bob", "cat")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Return", now); Run.vote(run, "cat", "Deeper", now)
		eq(Run.tick(run, now + 3), "offer"); eq(run.depth, 2); eq(#run.offers, 3)
	end)
	test("a vote can be changed, which restarts the settling time", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "ann", "Return", now + 2)
		eq(Run.tick(run, now + 4), nil); eq(Run.tick(run, now + 5), "returned")
	end)
	test("changing forever cannot outlast the clock", function()
		local run = start("ann")
		local now = toVote(run, 0)
		for i = 1, 29 do
			Run.vote(run, "ann", if i % 2 == 0 then "Return" else "Deeper", now + i)
		end
		eq(Run.tick(run, now + 30), "offer")
	end)
	test("repeating the same vote changes nothing", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Return", now); Run.vote(run, "ann", "Return", now + 2)
		eq(Run.tick(run, now + 3), "returned")
	end)
	test("a player who leaves no longer counts", function()
		local run = start("ann", "bob", "cat")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Return", now); Run.leave(run, "bob", now + 1)
		eq(run.settleAt, nil) -- cat has not voted
		Run.vote(run, "cat", "Deeper", now + 2)
		eq(Run.tick(run, now + 5), "offer")
	end)
	test("the last undecided player leaving ends the vote", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.leave(run, "bob", now + 1)
		eq(Run.tick(run, now + 4), "offer")
	end)
	test("a returning player is waited for again", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		Run.leave(run, "bob", now); Run.vote(run, "ann", "Deeper", now); Run.arrive(run, "bob", now + 1)
		eq(Run.tick(run, now + 10), nil); eq(Run.tick(run, now + 30), "offer")
	end)
	test("bad votes are refused", function()
		local run = start("ann")
		eq(Run.vote(run, "ann", "Return", 0), false) -- wrong phase
		local now = toVote(run, 0)
		for _, choice in { "Up", 1, 0 / 0, {}, true, "" } :: { any } do
			eq(Run.vote(run, "ann", choice, now), false)
		end
		eq(Run.vote(run, "ann", nil, now), false); eq(Run.vote(run, "eve", "Deeper", now), false)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3)
		for _, choice in { 0, 4, 1.5, 0 / 0, math.huge, "1", {}, "Return" } :: { any } do
			eq(Run.vote(run, "ann", choice, now + 4), false)
		end
	end)

	-- Going deeper
	test("the crew picks one of three jobs", function()
		local run = start("ann", "bob", "cat")
		local now = toVote(run, 0)
		for _, id in { "ann", "bob", "cat" } do Run.vote(run, id, "Deeper", now) end
		Run.tick(run, now + 3)
		local second = run.offers[2]
		Run.vote(run, "ann", 2, now + 4); Run.vote(run, "bob", 2, now + 4); Run.vote(run, "cat", 3, now + 4)
		eq(Run.tick(run, now + 7), "travel"); eq(run.sheet, second); eq(#run.offers, 0)
	end)
	test("no pick takes the first job", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3)
		local first = run.offers[1]
		eq(Run.tick(run, now + 23), "travel"); eq(run.sheet, first)
	end)
	test("nobody goes past the built depth", function()
		local run = start("ann")
		local now = 0
		for _ = 2, Config.DepthLimit do
			now = toVote(run, now)
			Run.vote(run, "ann", "Deeper", now); eq(Run.tick(run, now + 3), "offer"); now += 23
			Run.vote(run, "ann", 1, now - 5)
		end
		now = toVote(run, now)
		eq(run.depth, Config.DepthLimit); eq(Run.vote(run, "ann", "Deeper", now), false)
		eq(Run.vote(run, "ann", "Return", now), true); eq(Run.tick(run, now + 3), "returned")
	end)
	test("contract pay adds up and is not banked yet", function()
		local run = start("ann")
		local now = toVote(run, 0)
		local first = run.pot
		eq(first > 0, true); eq(run.done, 1)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3); toVote(run, now + 23)
		eq(run.pot > first * 2, true)
	end)
	test("missing a contract sends the crew home with their loot", function()
		local run = start("ann")
		Run.tick(run, 0); Run.ready(run); Run.tick(run, Config.FirstTravel)
		Run.settleContract(run, "missed", true, 96)
		eq(run.outcome, "Returned"); eq(run.missed, true); eq(run.pot, 0); eq(run.damage, 1)
	end)
	test("teammates left behind cost a share of this contract's pay, and only this one", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		local before = run.pot
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Deeper", now); Run.tick(run, now + 3)
		local pick = run.offers[1].pay
		Run.vote(run, "ann", 1, now + 3); Run.vote(run, "bob", 1, now + 3)
		eq(Run.tick(run, now + 3 + Config.OfferTime), "travel"); Run.ready(run)
		eq(Run.tick(run, now + 3 + Config.OfferTime + Config.TravelTime), "open")
		eq(Run.settleContract(run, "won", false, now + 60, 1 - Config.LeftBehind), true)
		eq(run.pot, before + math.floor(pick * (1 - Config.LeftBehind) + 0.5))
	end)
	test("ruined food is gone, and only from the floor", function()
		local ledger = Ledger.new(Config)
		local fish, mug = Ledger.add(ledger, "Fish", 10), Ledger.add(ledger, "Mug", 5)
		Ledger.grab(ledger, mug.id, "ann")
		eq(Ledger.ruin(ledger, fish.id), fish); eq(fish.place, "Lost")
		eq(Ledger.ruin(ledger, fish.id), nil); eq(Ledger.ruin(ledger, mug.id), nil); eq(mug.place, "Hand")
	end)
	test("a wiped crew fails, once", function()
		local run = start("ann")
		Run.tick(run, 0); Run.ready(run); Run.tick(run, Config.FirstTravel)
		eq(Run.settleContract(run, "wiped", false, 20), true); eq(run.outcome, "Failed")
		eq(Run.settleContract(run, "won", false, 21), false); eq(run.outcome, "Failed")
		eq(Run.arrive(run, "ann", 22), nil)
	end)

	-- Quitting, crashing and coming back
	test("the last player leaving a contract rewinds to the safe room", function()
		local run = start("ann", "bob")
		Run.tick(run, 0); Run.ready(run); Run.tick(run, Config.FirstTravel)
		eq(Run.leave(run, "ann", 10), false); eq(Run.leave(run, "bob", 11), true)
		eq(run.phase, "Boarding"); eq(run.resume, "Travel")
		eq(Run.arrive(run, "bob", 300), 2); eq(Run.tick(run, 339), nil); eq(Run.tick(run, 340), "travel")
	end)
	test("an abandoned run fails after ten minutes", function()
		local run = start("ann")
		Run.tick(run, 0); Run.leave(run, "ann", 5)
		eq(Run.tick(run, 604), nil); eq(Run.tick(run, 605), "failed")
	end)
	test("leaving twice is harmless", function()
		local run = start("ann", "bob")
		eq(Run.leave(run, "ann", 1), false); eq(Run.leave(run, "ann", 1), false); eq(#Run.here(run), 1)
	end)
	test("a saved run comes back the same", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		local saved = Run.save(run)
		local again = Run.load(Config, deal, saved, now)
		eq(again.id, "run-1"); eq(again.capsule, "Stapler"); eq(again.pot, run.pot); eq(again.depth, 1); eq(again.done, 1)
		eq(Run.arrive(again, "bob", now), 2); eq(Run.arrive(again, "ann", now), 1)
		eq(Run.tick(again, now), "vote")
	end)
	test("a save made in a contract points at the start of that contract", function()
		local run = start("ann")
		Run.tick(run, 0); Run.ready(run); Run.tick(run, Config.FirstTravel)
		eq(Run.save(run).resume, "Travel"); eq(Run.save(run).sheet, run.sheet)
	end)
	test("offers survive a restart", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3)
		local again = Run.load(Config, deal, Run.save(run), now + 4)
		Run.arrive(again, "ann", now + 5)
		eq(Run.tick(again, now + 5), "offer"); eq(#again.offers, 3); eq(again.depth, 2)
	end)
	test("a server shutdown is not a failure", function()
		local run = start("ann")
		Run.close(run); eq(run.outcome, "Closed"); eq(Run.tick(run, 999), nil)
	end)

	-- Items
	local function stocked(): (any, any, any)
		local ledger = Ledger.new(Config)
		return ledger, Ledger.add(ledger, "Cheese", 20), Ledger.add(ledger, "Beans", 11)
	end
	test("four slots hold four items", function()
		local l = Ledger.new(Config)
		for i = 1, 5 do
			local ok, why = Ledger.grab(l, Ledger.add(l, "Beans", 1).id, "ann")
			eq(ok, i <= 4); eq(why, if ok then nil else "HandsFull")
		end
		eq(#Ledger.carried(l, "ann"), 4)
		for i, item in Ledger.carried(l, "ann") do
			eq(item.slot, i)
		end
	end)
	test("a new item goes into the slot in use when that is free", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann", 3); eq(cheese.slot, 3)
		Ledger.grab(l, beans.id, "ann", 3); eq(beans.slot, 1)
		eq(Ledger.drop(l, "ann", 2), nil); eq(Ledger.drop(l, "ann", 3), cheese)
	end)
	test("heavy loot takes both arms", function()
		local l, cheese, beans = stocked()
		local register = Ledger.add(l, "Register", 95)
		Ledger.grab(l, cheese.id, "ann"); eq(Ledger.heavy(l, "ann"), nil)
		eq(Ledger.grab(l, register.id, "ann"), true); eq(Ledger.heavy(l, "ann"), register)
		eq(select(2, Ledger.grab(l, beans.id, "ann")), "ArmsFull")
		Ledger.drop(l, "ann", register.slot); eq(Ledger.grab(l, beans.id, "ann"), true)
	end)
	test("two players cannot grab the same item", function()
		local l, cheese = stocked()
		eq(Ledger.grab(l, cheese.id, "ann"), true); eq(select(2, Ledger.grab(l, cheese.id, "bob")), "Gone")
	end)
	test("bad item numbers are refused", function()
		local l = stocked()
		for _, id in { 0, 99, -1, 1.5, 0 / 0, "1", {}, true } :: { any } do
			eq(Ledger.grab(l, id, "ann"), false); eq(Ledger.take(l, id, "ann"), false)
		end
	end)
	test("lockers open only for their owner", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); eq(Ledger.store(l, "ann", 1, "Locker"), true)
		eq(select(2, Ledger.take(l, cheese.id, "bob")), "NotYours")
		eq(Ledger.take(l, cheese.id, "ann"), true); eq(cheese.place, "Hand")
	end)
	test("anyone may take cargo, once", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.store(l, "ann", 1, "Cargo")
		eq(Ledger.take(l, cheese.id, "bob"), true); eq(select(2, Ledger.take(l, cheese.id, "ann")), "Gone")
	end)
	test("a full locker leaves the item in the hand", function()
		local l = Ledger.new(Config)
		for i = 1, Config.LockerSlots + 1 do
			Ledger.grab(l, Ledger.add(l, "Beans", 1).id, "ann")
			local ok, why = Ledger.store(l, "ann", 1, "Locker")
			eq(ok, i <= Config.LockerSlots); eq(why, if ok then nil else "Full")
		end
		eq(Ledger.carried(l, "ann")[1].id, Config.LockerSlots + 1)
		eq(Ledger.store(l, "ann", 1, "Cargo"), true)
	end)
	test("cargo holds twelve", function()
		local l = Ledger.new(Config)
		for i = 1, 13 do
			Ledger.grab(l, Ledger.add(l, "Beans", 1).id, i)
			eq(Ledger.store(l, i, 1, "Cargo"), i <= 12)
		end
	end)
	test("a chosen slot must be free and real", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); eq(Ledger.store(l, "ann", 1, "Cargo", 5), true); eq(cheese.slot, 5)
		Ledger.grab(l, beans.id, "bob"); eq(select(2, Ledger.store(l, "bob", 1, "Cargo", 5)), "Taken")
		for _, slot in { 0, 13, 1.5, -2, 0 / 0, "2", {} } :: { any } do
			eq(select(2, Ledger.store(l, "bob", 1, "Cargo", slot)), "NoSuchShelf")
		end
		eq(select(2, Ledger.store(l, "bob", 1, "Banked")), "NoSuchShelf"); eq(beans.place, "Hand")
	end)
	test("nothing can be stored twice", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.store(l, "ann", 1, "Cargo")
		eq(select(2, Ledger.store(l, "ann", 1, "Locker")), "NothingHeld")
	end)
	test("a dropped item can be picked up again", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); eq(Ledger.drop(l, "ann", 1), cheese); eq(Ledger.drop(l, "ann", 1), nil)
		eq(Ledger.grab(l, cheese.id, "bob"), true)
	end)
	test("closing the doors loses only what is outside", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.store(l, "ann", 1, "Cargo")
		eq(Ledger.sweep(l), 1); eq(beans.place, "Lost"); eq(Ledger.risk(l), 20)
	end)
	test("cargo and contract pay are split to the last coin", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.store(l, "ann", 1, "Cargo")
		Ledger.grab(l, beans.id, "bob"); Ledger.store(l, "bob", 1, "Locker")
		local pay = Ledger.bank(l, { "ann", "bob", "cat" }, 40)
		eq(pay.ann.total + pay.bob.total + pay.cat.total, 71)
		eq(pay.ann.own, 0); eq(pay.bob.own, 11); eq(pay.cat.share, 20)
	end)
	test("banking twice pays once", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann")
		eq(Ledger.bank(l, { "ann" }, 0).ann.total, 20); eq(Ledger.bank(l, { "ann" }, 0).ann.total, 0)
	end)
	test("an absent owner still gets their locker", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.store(l, "ann", 1, "Locker")
		local pay = Ledger.bank(l, { "bob" }, 10)
		eq(pay.ann.total, 20); eq(pay.bob.total, 10)
	end)
	test("failing never touches banked items", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.bank(l, { "ann" }, 0); Ledger.lose(l)
		eq(cheese.place, "Banked"); eq(beans.place, "Lost"); eq(Ledger.risk(l), 0)
	end)
	test("rewinding cannot copy an item", function()
		local l, cheese = stocked()
		local safe = Ledger.save(l)
		Ledger.grab(l, cheese.id, "ann"); Ledger.store(l, "ann", 1, "Cargo")
		local again = Ledger.load(Config, safe)
		eq(#again.items, 2); eq(Ledger.risk(again), 0); eq(again.items[1].place, "World")
		Ledger.grab(again, 1, "ann"); eq(safe[1].place, "World") -- the save itself is untouched
	end)
	test("random play never copies or misplaces an item", function()
		local random = Random.new(4)
		local l = Ledger.new(Config)
		for _ = 1, 30 do Ledger.add(l, "Beans", 1) end
		local who = { "ann", "bob", "cat", "dan" }
		for _ = 1, 4000 do
			local p, id, slot = who[random:NextInteger(1, 4)], random:NextInteger(1, 32), random:NextInteger(1, 4)
			local act = random:NextInteger(1, 5)
			if act == 1 then Ledger.grab(l, id, p, slot)
			elseif act == 2 then Ledger.drop(l, p, slot)
			elseif act == 3 then Ledger.store(l, p, slot, "Locker")
			elseif act == 4 then Ledger.store(l, p, slot, "Cargo", random:NextInteger(1, 13))
			else Ledger.take(l, id, p, slot) end
			local spots = {}
			for _, item in l.items do
				if item.place ~= "World" then
					local spot = `{item.place}/{item.owner}/{item.slot}`
					assert(not spots[spot], "two items in one slot"); spots[spot] = true
				end
			end
		end
		eq(#l.items, 30)
	end)

	-- Contracts
	test("every depth deals three different fair jobs", function()
		for depth = 1, 9 do
			for seed = 1, 40 do
				local jobs = deal(seed, depth, 1, 3)
				eq(#jobs, 3)
				for _, job in jobs do
					assert(job.seconds >= Config.ContractTime * Config.MinTime - 0.5, "too much time cut")
					assert(job.seconds >= Config.FairTime * Config.SoloTime.Supermarket, "not fair for one player")
				end
			end
		end
	end)
	test("the same seed deals the same jobs", function()
		local a, b = deal(9, 3, 2, 3), deal(9, 3, 2, 3)
		for i = 1, 3 do eq(a[i].seed, b[i].seed) end
	end)
	test("both twists appear at depth 3 and none before", function()
		local seen = {}
		for seed = 1, 60 do
			for _, job in deal(seed, 3, 1, 3) do
				eq(#job.twists, 1); seen[job.twists[1]] = true
			end
			eq(#deal(seed, 2, 1, 1)[1].twists, 0)
		end
		eq(seen.LowGravity, true); eq(seen.Talker, true)
	end)
	test("two twists are never the same", function()
		for seed = 1, 60 do
			local t = deal(seed, 5, 1, 1)[1].twists
			eq(#t, 2); eq(t[1] ~= t[2], true)
		end
	end)
	test("rewards grow slowly up to the cap", function()
		for depth, want in { 1, 1.5, 2, 3, 3.25, 3.5, 3.75, 4, 4.25, 4.5, 4.5 } do
			eq(Config.depth(depth).reward, want)
		end
		eq(Config.depth(500).reward, 4.5)
	end)
	local function job(): any
		return Contract.begin(deal(1, 1, 1, 1)[1].spec, 0, 90)
	end
	test("leaving needs the job done and someone aboard", function()
		local r = job()
		eq(Contract.leave(Config, r, 5, { alive = 2, aboard = 2 }), false)
		Contract.step(r, 10, "catch", true); eq(r.phase, "returning")
		eq(Contract.leave(Config, r, 11, { alive = 2, aboard = 0 }), false)
		eq(Contract.leave(Config, r, 12, { alive = 2, aboard = 1 }), true); eq(r.leaveAt, 22)
		eq(Contract.leave(Config, r, 13, { alive = 2, aboard = 2 }), true); eq(r.leaveAt, 16)
		eq(Contract.watch(r, 15.9, { alive = 2, aboard = 2 }), "returning"); eq(Contract.watch(r, 16, { alive = 2, aboard = 2 }), "won")
		eq(r.forced, false)
	end)
	test("stepping out stops an empty capsule from leaving", function()
		local r = job()
		Contract.step(r, 10, "catch", true); Contract.leave(Config, r, 12, { alive = 1, aboard = 1 })
		eq(Contract.watch(r, 13, { alive = 1, aboard = 0 }), "returning"); eq(Contract.watch(r, 16, { alive = 1, aboard = 1 }), "returning")
	end)
	test("time running out", function()
		local r = job(); eq(Contract.watch(r, 90, { alive = 1, aboard = 1 }), "missed"); eq(r.forced, true)
		r = job(); eq(Contract.watch(r, 90, { alive = 2, aboard = 0 }), "wiped"); eq(r.why, "LeftBehind")
		r = job(); Contract.step(r, 5, "catch", true); eq(Contract.watch(r, 90, { alive = 2, aboard = 1 }), "won")
		r = job(); Contract.step(r, 5, "catch", true); eq(Contract.watch(r, 90, { alive = 2, aboard = 1, delivered = false }), "missed")
		r = job(); Contract.step(r, 5, "catch", true); eq(Contract.leave(Config, r, 6, { alive = 1, aboard = 1, delivered = false }), false)
	end)
	test("everyone down fails at once", function()
		local r = job(); eq(Contract.watch(r, 5, { alive = 0, aboard = 0 }), "wiped"); eq(r.why, "Down")
		eq(Contract.watch(r, 6, { alive = 1, aboard = 1 }), "wiped")
	end)

	-- Capsules
	test("capsules have their own ID and the same room", function()
		local ids = {}
		for _, c in Capsules.List do
			eq(ids[c.id], nil); ids[c.id] = true; eq(Capsules.get(c.id), c)
		end
		eq(#Capsules.List, 5); eq(Capsules.get("Toaster"), nil); eq(Capsules.get(nil), nil)
		eq(#Capsules.Room.Seats, Config.MaxCrew); eq(#Capsules.Room.Lockers, Config.MaxCrew)
	end)
	test("nothing in the room overlaps or sticks out", function()
		local room, spots = Capsules.Room, {}
		for _, group in { room.Seats, room.Lockers, room.Cargo, { room.Control } } do
			for _, s in group do table.insert(spots, s) end
		end
		for i, a in spots do
			assert(math.abs(a[1]) + a[3] / 2 <= room.Size.X / 2 + 0.01 and math.abs(a[2]) + a[4] / 2 <= room.Size.Z / 2 + 0.01, `spot {i} sticks out`)
			for j = i + 1, #spots do
				local b = spots[j]
				assert(math.abs(a[1] - b[1]) >= (a[3] + b[3]) / 2 - 0.01 or math.abs(a[2] - b[2]) >= (a[4] + b[4]) / 2 - 0.01, `spots {i} and {j} overlap`)
			end
		end
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
