--!strict
-- The way up on a pretend server whose data stores fail, answer too late or are used by two servers at once: experience, levels, the index,
-- the stash without a limit, best finds, the contract of the day, the tutorial and what a run hands over.
return function(theatre: any, run: any, server: any, common: any, Party: any, RoomConfig: any): string
	local Tally, Ledger, Run, Desk = require(server.Tally), require(server.Ledger), require(server.Run), require(server.Desk)
	local Index, Levels, Daily, Items = require(common.shared.Index), require(common.shared.Levels), require(common.shared.Daily), require(common.shared.Items)
	local Config, Blanks, Fit = require(run.RunConfig), require(run.Blanks), require(run.Fit)
	local Contract = require(game:GetService("ReplicatedStorage").Contracts.Contract) :: any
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
	local function ok(fine: any, what: string?)
		if not fine then
			error(what or "not true", 2)
		end
	end

	local MODULES = { "Vault", "Bank", "Records", "Profile", "Boards", "Ending", "Career", "Watcher", "Lesson", "Atlas", "PassDesk", "GiftDesk", "Perks" }
	local BEFORE = "d6e5b9d" -- the last version without the way up, as it runs on servers that were not restarted yet
	local function world(shared: any?): any
		local here = theatre(false)
		if shared then
			here.stores = shared.stores
		end
		for _, name in MODULES do
			here[name] = here.load(`src/common/server/{name}.luau`)
		end
		return here
	end
	local function lobby(shared: any?): any
		local here = world(shared)
		here.stand("src/lobby/server/Services/ReturnService.luau", {})
		here.CareerService, here.BoardService = here.load("src/lobby/server/Services/CareerService.luau"), here.load("src/lobby/server/Services/BoardService.luau")
		here.StallService = here.load("src/lobby/server/Services/StallService.luau")
		here.CareerService.Init(); here.BoardService.Init(); here.StallService.Init()
		here.Perks.start("Lobby")
		coroutine.wrap(here.CareerService.Start)()
		local office = here.Perks.office()
		function here.ask(player: any, ...: any): any
			local args = table.pack(...)
			return here.play(function()
				return office.Career.OnServerInvoke(player, table.unpack(args, 1, args.n))
			end)
		end
		return here
	end
	local function profile(here: any, id: number): any
		return here.stores.Profiles and here.stores.Profiles[`User_{id}`]
	end
	local function bank(here: any, id: number): any
		return here.stores.Players and here.stores.Players[`User_{id}`]
	end
	local function quiet(here: any)
		assert(#here.errors == 0, table.concat(here.errors, "\n"))
	end
	local function career(more: any?): any
		local one = { xp = 300, won = 2, lost = 1, n = { Walk = 1000, Rescue = 2, Time = 600 }, places = { Desert = 3 }, index = { IMug = { 1, 9 }, MGolden = { 1, 90 }, BZombie = { 2, 0 } }, home = 1, best = { k = "Mug", v = 90, m = { "Golden" } }, awards = { "Rescuer" } }
		for key, value in more or {} do
			(one :: any)[key] = value
		end
		return one
	end
	local function record(more: any?): any
		return { run = { id = "r", capsule = "Clock", crew = { 1 }, depth = 2, done = 2 }, items = {}, status = "Returned", at = 1, career = { ["1"] = career(more) } }
	end

	-- What a run counts ----------------------------------------------------------------------------------------------------------------
	local A, B = 11, 22
	local function sheet(more: any?): any
		local one = { depth = 1, hard = 4.5, spec = { location = "Desert", target = "Duck" }, monster = { id = "Zombie" }, company = { "Ghost", "Zombie" }, task = "Photo", twists = { "Fog", "Wind" } }
		for key, value in more or {} do
			(one :: any)[key] = value
		end
		return one
	end
	test("a contract gives experience and opens what was met and done", function()
		Tally.start(nil)
		Tally.contract({ A, B }, sheet(), true)
		Tally.contract({ A }, sheet({ monster = { id = "Bear" } }), false)
		local out = Tally.close({ A, B })
		eq(out["11"].xp, 133); eq(out["22"].xp, 100)
		eq(out["11"].won, 1); eq(out["11"].lost, 1); eq(out["11"].places.Desert, 2)
		eq(out["11"].index.BZombie[1], 2); eq(out["11"].index.BBear[1], 1); eq(out["22"].index.BBear, nil)
		eq(out["11"].index.OPhoto[1], 1); eq(out["11"].index.CDuck[1], 1); eq(out["11"].index.PFog[1], 1); eq(out["11"].index.PWind[1], 1)
	end)
	test("a best find belongs to whoever picked it up first, wherever it lies at the end", function()
		Tally.start(nil)
		local ledger = Ledger.new(Config)
		local function thing(kind: string, value: number, place: any, owner: any, first: any, m: any?): any
			local item = Ledger.add(ledger, kind, value, m)
			item.place, item.owner, item.slot, item.first = place, owner, 1, first
			return item
		end
		thing("Mug", 500, "Locker", B, A, { "Golden", "Tiny" }) -- found by A, in the locker of B
		thing("Beans", 20, "Cargo", nil, B)
		thing("Cheese", 900, "Lost", nil, B) -- never came home
		thing("ToolNet", 0, "Hand", A, A)
		thing("TrophyGhost", 9000, "Hand", B, B) -- no find
		local out = Tally.close({ A, B }, ledger.items, 7)
		eq(out["11"].best.v, 500); eq(out["11"].best.m[1], "Golden"); eq(out["22"].best.v, 20)
		eq(out["22"].index.IMug[1], 1); eq(out["22"].index.MTiny[2], 500); eq(out["11"].index.IMug, nil) -- the index goes with the thing
		eq(out["22"].index.IBeans[1], 1) -- out of the cargo for the first finder
		eq(out["22"].home, 3); eq(out["11"].home, 0)
		ok(#out["11"].awards >= 1 and #out["22"].awards >= 1, "awards")
		eq(Tally.close({ A, B }, nil)["11"].best, nil) -- a failed run
	end)
	test("the first finder stays through saving, dropping and other hands", function()
		local ledger = Ledger.new(Config)
		local item = Ledger.add(ledger, "Mug", 5)
		item.first = A
		Ledger.grab(ledger, 1, A); Ledger.drop(ledger, A, 1); Ledger.grab(ledger, 1, B)
		local again = Ledger.load(Config, Ledger.save(ledger))
		eq(again.items[1].first, A); eq(again.items[1].owner, B)
		eq((Ledger.bank(again, { A, B }, 0)[B].goods[1] :: any).first, nil)
	end)
	test("a tally survives a new server", function()
		Tally.start(nil)
		Tally.add(A, "Rescue"); Tally.add({ UserId = A }, "Rescue", 2); Tally.add(A, "Walk", 0 / 0); Tally.add(A, "Walk", -5); Tally.contract({ A }, sheet(), true)
		local saved = Tally.save()
		Tally.start(nil)
		eq(Tally.of(A, "Rescue"), 0)
		Tally.start(saved)
		eq(Tally.of(A, "Rescue"), 3); eq(Tally.of(A, "Walk"), 0); eq(Tally.close({ A })["11"].xp, 100)
		Tally.start({ people = { ["11"] = { n = { Walk = "x" }, xp = "y" } } }); eq(Tally.close({ A })["11"].xp, 0)
	end)
	test("walking, waiting, going out first and coming back last", function()
		Tally.start(nil)
		Tally.doors()
		local function at(x: number, z: number, inside: boolean, more: any?): any
			local look = { x = x, y = 3, z = z, inside = inside, air = false, health = 100, heavy = false, task = false }
			for key, value in more or {} do
				(look :: any)[key] = value
			end
			return look
		end
		Tally.watch({ ["11"] = at(0, -5, true), ["22"] = at(0, -5, true) }, 1)
		Tally.watch({ ["11"] = at(0, 5, false), ["22"] = at(0, -5, true) }, 1)
		Tally.watch({ ["11"] = at(0, 15, false, { health = 70 }), ["22"] = at(0, 5, false) }, 1)
		Tally.broke(0, 14); Tally.broke(500, 500)
		Tally.watch({ ["11"] = at(0, 900, false), ["22"] = at(0, 6, false) }, 1) -- moved by the game
		Tally.watch({ ["11"] = at(0, -5, true), ["22"] = at(0, 6, false) }, 1)
		Tally.watch({ ["11"] = at(0, -5, true), ["22"] = at(0, -4, true) }, 1)
		Tally.shut()
		eq(Tally.of(A, "Walk"), 20); eq(Tally.of(A, "FirstOut"), 1); eq(Tally.of(B, "FirstOut"), 0); eq(Tally.of(B, "LastIn"), 1); eq(Tally.of(A, "LastIn"), 0)
		eq(Tally.of(A, "Hurt"), 30); eq(Tally.of(A, "Break"), 1); eq(Tally.of(A, "Alone"), 1); eq(Tally.of(A, "Far"), 900); eq(Tally.of(B, "Still"), 1)
	end)
	test("side jobs and secrets", function()
		Tally.start(nil)
		Tally.jobs({ A, B }, { { have = 2, need = 2, failed = false }, { have = 1, need = 2, failed = false }, { have = 1, need = 1, failed = true } })
		Tally.secret({ A }, "FindCaravan"); Tally.secret({ A }, "FindSneeze"); Tally.secret({ A }, "Down")
		local out = Tally.close({ A, B })
		eq(out["11"].xp, Levels.Job); eq(out["11"].n.Job, 1); eq(out["11"].index.FCaravan[1], 1); eq(out["11"].n.Find, 1); eq(out["22"].index.FCaravan, nil)
	end)

	-- The contract of the day in a run ----------------------------------------------------------------------------------------------------
	test("a contract of the day skips the writing, is the same for everybody and ends the run", function()
		local desk = Desk.new(Contract, Config, Blanks, Fit)
		for day = 20819, 20880 do
			local of, one, two = Daily.sheet(day), desk.daily(day, 2), desk.daily(day, 2)
			eq(one.spec.location, of.place); eq(one.spec.target, of.target); eq(one.monster.id, of.monster); eq(one.task, of.task); eq(one.twists[1], of.twist)
			eq(one.seed, two.seed); eq(one.pay, two.pay)
			for _, line in one.lines do
				eq(line.swap, nil); eq(line.fit == "Swap", false)
			end
		end
		local new = Run.new(Config, desk, "d", "Clock", { A, B }, 5, 0, 20820)
		Run.arrive(new, A, 0); Run.arrive(new, B, 0)
		eq(Run.tick(new, 1), "reveal"); eq(new.sheet.daily, 20820)
		local again = Run.load(Config, desk, Run.save(new), 1)
		eq(again.daily, 20820); Run.arrive(again, A, 1); Run.arrive(again, B, 1); eq(Run.tick(again, 2), "travel")
		new.phase = "Contract"
		Run.settleContract(new, "won", false, 10)
		eq(new.phase, "Ended"); eq(new.outcome, "Returned"); eq(new.done, 1)
	end)

	-- Saving ------------------------------------------------------------------------------------------------------------------------------
	test("a run brings experience, levels, entries, awards and statistics, once", function()
		local here = world()
		local summary = here.Ending.summary(record(), 100, {}, 1)
		here.play(function()
			eq((here.Ending.settle(1, "r", 100, {}, summary)), true); eq((here.Ending.settle(1, "r", 100, {}, summary)), false)
		end)
		here.run(2)
		local now = profile(here, 1)
		local xp = 300 + Index.prize("IMug").xp + Index.prize("MGolden").xp + Index.prize("BZombie").xp
		eq(now.xp, xp); eq(now.rewarded, Levels.steps(xp))
		local money = Index.prize("IMug").money + Index.prize("MGolden").money + Index.prize("BZombie").money
		for step = 2, now.rewarded do
			money += Levels.reward(step).money
		end
		eq(now.extra, money); eq(now.fresh.money, money); eq(#now.fresh.entries, 3); eq(now.fresh.xp, 0)
		eq(now.awards.Rescuer, 1); eq(now.stats.awards, 1); eq(now.stats.walked, 1000); eq(now.stats.rescues, 2); eq(now.stats.runTime, 600)
		eq(now.stats.lost, 1); eq(now.stats.rowBest, 2); eq(now.stats.row, 0); eq(now.stats.places.Desert, 3); eq(now.best.v, 90)
		eq(here.stores.TopFind2.User_1, 90); eq(bank(here, 1).coins, 100)
		quiet(here)
	end)
	test("the answer of the store gets lost, and still nothing comes twice", function()
		local here = world()
		local lost = 0
		here.after = function(store)
			if store == "Profiles" and lost < 3 then
				lost += 1
				error("the answer got lost")
			end
		end
		here.play(function()
			here.Ending.settle(1, "r", 100, {}, here.Ending.summary(record(), 100, {}, 1))
		end)
		eq(profile(here, 1).stats.runs, 1); eq(profile(here, 1).awards.Rescuer, 1)
	end)
	test("two servers deliver the same ending at once", function()
		local one = world()
		local two = world(one)
		one.play(function()
			one.Ending.settle(1, "r", 100, { { k = "Mug", v = 5 } }, one.Ending.summary(record(), 100, {}, 1))
		end)
		two.play(function()
			two.Ending.settle(1, "r", 100, { { k = "Mug", v = 5 } }, two.Ending.summary(record(), 100, {}, 1))
		end)
		eq(profile(one, 1).stats.runs, 1); eq(#bank(one, 1).stash, 1); eq(bank(one, 1).coins, 100)
	end)
	test("a crashed run and one nobody came back to both pay what was safe", function()
		local here = world()
		local items = { { id = 1, kind = "Mug", value = 70, place = "Hand", owner = 1, slot = 1, first = 1 } }
		Tally.start(nil); Tally.contract({ 1 }, sheet(), true)
		local safe = Tally.close({ 1 }, items)
		here.play(function()
			for index, status in { "Running", "Waiting" } do
				here.Records.save(`c{index}`, { run = { crew = { 1 }, depth = 2, done = 1, capsule = "Clock" }, items = items, status = status, at = 0, waitUntil = 5, ifLost = { ["1"] = 10 }, ifCrashed = { ["1"] = 20 }, crashGoods = { ["1"] = { { k = "Mug", v = 70 } } }, crashCareer = safe })
			end
			local verdict, crashed = here.Records.settle("c1", 9999)
			eq(verdict, "crashed"); eq(here.Ending.summary(crashed, 0, nil, 1).career.best.v, 70)
			local other, expired = here.Records.settle("c2", 9999)
			eq(other, "expired")
			local career = here.Ending.summary(expired, 0, nil, 1).career
			eq(career.best.v, 70); assert(career.index.IMug, "the mug is theirs"); eq(career.index.BZombie[1], 1); eq(career.xp, 100)
			eq(safe["1"].best.v, 70)
		end)
	end)
	test("a missed contract is no run that came home, and its depth does not count", function()
		local here = world()
		local one = record()
		one.run.missed, one.run.done, one.run.depth = true, 2, 3
		local summary = here.Ending.summary(one, 0, nil, 1)
		eq(summary.won, false); eq(summary.depth, 2)
	end)
	test("a record of an older run server gives a fair guess", function()
		local here = world()
		local one = record()
		one.career = nil
		eq(here.Ending.summary(one, 0, nil, 1).career.xp, Levels.contract(4.5, 1, true) + Levels.contract(4.5, 2, true))
	end)

	local function many(count: number): { any }
		local list = {}
		for i = 1, count do
			list[i] = { k = "Mug", v = i }
		end
		return list
	end
	-- Old saves and old servers ------------------------------------------------------------------------------------------------------------
	test("somebody who has played before gets their level and index when they arrive, once", function()
		local here = lobby()
		here.stores.Players = { User_1 = { coins = 700, receipts = { "a" }, stash = { { i = 4, k = "Mug", v = 9 }, { i = 5, k = "Mug", v = 99, m = { "Golden" } }, { i = 6, k = "GoneThing", v = 1 } }, next = 7 } }
		here.stores.Profiles = { User_1 = { v = 1, rev = 9, spent = 200, owned = { Trainers = 1 }, stats = { contracts = 20, runs = 12, wins = 6, depth = 4, bestFind = 77 }, receipts = { "a" } } }
		local ann = here.join(1, "Ann")
		here.run(3)
		local now = profile(here, 1)
		local start = Levels.start({ contracts = 20, runs = 12, wins = 6, depth = 4 })
		ok(now.xp > start, "with the index"); eq(ann:GetAttribute("Level"), Levels.state(now.xp).level); ok(ann:GetAttribute("Rank"), "rank")
		eq(now.index.IMug[1], 2); eq(now.index.IMug[2], 99); eq(now.stats.bestFind, 77); eq(now.owned.Trainers, 1)
		eq(here.Perks.view(ann).cash, 700 + now.extra - 200)
		here.quit(ann); here.run(3)
		local extra, xp = now.extra, now.xp
		here.join(1, "Ann"); here.run(3)
		eq(profile(here, 1).extra, extra); eq(profile(here, 1).xp, xp)
		quiet(here)
	end)
	test("somebody new costs no write and starts at level 1", function()
		local here = lobby()
		local ann = here.join(1, "Ann"); here.run(3)
		eq(profile(here, 1), nil); eq(ann:GetAttribute("Level"), 1); eq(ann:GetAttribute("Rank"), "Intern")
	end)
	test("a server from before the update keeps everything that is new", function()
		local here = world()
		here.play(function()
			here.Ending.settle(1, "r", 100, { { k = "Mug", v = 5 }, { k = "Beans", v = 6 } }, here.Ending.summary(record(), 100, {}, 1))
			here.Bank.lock(1, { 1 }, true); here.Bank.show(1, 2, 3)
		end)
		local before = profile(here, 1)
		-- What the old Profile and the old Bank do to an entry: the first fills in what it knows and keeps the rest, the second builds the
		-- entry anew out of five fields and hands the things on as they are.
		local stash = bank(here, 1)
		here.stores.Players.User_1 = { coins = stash.coins + 5, receipts = stash.receipts, run = stash.run, stash = stash.stash, next = stash.next }
		here.stores.Profiles.User_1.spent = 10
		here.play(function()
			local account, now = here.Bank.read(1), here.Profile.read(1)
			eq(account.stash[1].lock, true); eq(account.stash[2].s, 3); eq(account.coins, 105)
			eq(now.xp, before.xp); eq(now.index.IMug[1], 1); eq(now.extra, before.extra); eq(now.best.v, 90)
		end)
	end)
	test("the old code itself settles, sells, buys and posts beside the new one, and nothing new is lost", function()
		local new = world()
		local old = theatre(false)
		old.stores = new.stores
		for _, name in { "Bank", "Records", "Profile", "Boards", "Ending" } do
			old[name] = old.load(`src/common/server/{name}.luau`, BEFORE)
		end
		new.play(function()
			new.Ending.settle(1, "r", 100, many(5), new.Ending.summary(record(), 100, {}, 1))
			new.Bank.lock(1, { 1 }, true); new.Bank.show(1, 2, 3)
		end)
		local before = profile(new, 1)
		old.play(function()
			eq(old.Profile.read(1).spent, 0)
			eq((old.Ending.settle(1, "r", 100, many(1), { depth = 1, contracts = 1, objectives = 1, value = 1, won = true })), false) -- a run the new one has paid
			eq((old.Ending.settle(1, "o", 7, many(1), { depth = 9, contracts = 1, objectives = 1, value = 1, won = true })), true)
			old.Bank.sell(1, { 3 })
			eq(old.Profile.buy(1, "Biscuit", 0, "t"), nil)
		end)
		new.play(function()
			local account, now = new.Bank.read(1), new.Profile.read(1)
			eq(#account.stash, 5); eq(account.stash[1].lock, true); eq(account.stash[2].s, 3); eq(account.coins, 110)
			eq(now.xp, before.xp); eq(now.extra, before.extra); eq(now.rewarded, before.rewarded); eq(now.index.MGolden[2], 90); eq(now.awards.Rescuer, 1); eq(now.best.k, "Mug")
			eq(now.fresh.xp, before.fresh.xp); eq(now.stats.depth, 9); eq(now.stats.walked, 1000); eq(now.stats.runs, 2)
			eq((new.Ending.settle(1, "o", 7, many(1), new.Ending.summary(record(), 7, {}, 1))), false)
			eq(new.Profile.read(1).stats.runs, 2)
		end)
		eq(#old.errors, 0)
	end)
	test("the largest entry stays far below what Roblox allows", function()
		local here = world()
		local full: any = {}
		for id in Index.Rows do
			full[id] = { 1000000, 1000000, 20819 }
		end
		local n, places, awards = {}, {}, {}
		for what in require(common.shared.Stats).Of do
			n[what] = 9999999
		end
		for i = 1, 60 do
			places[`Somewhere{i}`] = 1000
		end
		for id in require(common.shared.Awards).Rows do
			table.insert(awards, id)
		end
		here.play(function()
			for i = 1, 35 do
				here.Ending.settle(1, `long-run-number-{i}-0123456789abcdef`, 1, {}, here.Ending.summary(record({ xp = 50000, index = full, n = n, places = places, awards = awards }), 1, {}, 1))
			end
		end)
		local size = here.size(profile(here, 1))
		ok(size < 40000, `{size} letters`)
		print(`    the largest profile: {size} letters`)
	end)
	test("somebody comes back after a crash: paid late, with the experience, once", function()
		local here = world()
		local gone = {}
		here.stand("src/lobby/server/Services/TravelService.luau", {})
		local back = here.load("src/lobby/server/Services/ReturnService.luau")
		local state = here.make("Folder", "RoomState", here.replicated)
		here.make("RemoteEvent", "Notice", state)
		back.Paid = function(player)
			table.insert(gone, player.UserId)
		end
		Tally.start(nil); Tally.contract({ 1 }, sheet(), true)
		here.play(function()
			here.Bank.enlist(1, "lost")
			here.Records.save("lost", { run = { crew = { 1 }, depth = 2, done = 1, capsule = "Clock" }, items = {}, status = "Running", at = -9999, ifLost = { ["1"] = 10 }, ifCrashed = { ["1"] = 20 }, crashGoods = { ["1"] = { { k = "Mug", v = 70 } } }, crashCareer = Tally.close({ 1 }) })
		end)
		here.workspace.GetServerTimeNow = function()
			return 99999
		end
		local ann = here.join(1, "Ann")
		here.play(function()
			back.Check(ann); back.Check(ann)
		end)
		eq(#here.warned, 0); eq(#gone, 1); eq(bank(here, 1).coins, 20); eq(profile(here, 1).stats.runs, 1); ok(profile(here, 1).xp >= 100, "experience")
		quiet(here)
	end)
	test("a broken save does not break anybody", function()
		local here = lobby()
		here.stores.Profiles = { User_1 = { xp = "many", index = { IMug = 5, MGolden = { "x" } }, awards = 3, daily = { day = "x" }, fresh = 7, tutorial = 1, stats = { places = 4, contracts = "9" } } }
		local ann = here.join(1, "Ann"); here.run(3)
		for _, ask in { "Mine", "Profile", "Daily" } do
			local answer = here.ask(ann, ask, 1)
			ok(answer.ok, `{ask}: {answer.reason} {table.concat(here.warned, "; ")}`)
		end
		here.play(function()
			here.Ending.settle(1, "r", 1, {}, here.Ending.summary(record(), 1, {}, 1))
		end)
		eq(profile(here, 1).stats.runs, 1)
		quiet(here)
	end)

	-- The stash ----------------------------------------------------------------------------------------------------------------------------
	test("5,000 things arrive, are read in parts and sold once", function()
		local here = lobby()
		here.play(function()
			here.Bank.pay(1, "r", 0, many(5000))
		end)
		local ann = here.join(1, "Ann"); here.run(3)
		local seen, from, parts, count = {}, nil, 0, 0
		repeat
			local answer = here.ask(ann, "Stash", from)
			eq(answer.ok, true)
			if not from then
				eq(answer.total, 5000); eq(answer.value, 5000 * 5001 / 2); eq(answer.items[1].i, 5000)
			end
			for _, thing in answer.items do
				ok(not seen[thing.i], "twice"); seen[thing.i] = true; count += 1
			end
			from, parts = answer.next, parts + 1
		until not from
		eq(count, 5000); eq(parts, 5)
		here.play(function()
			local numbers = {}
			for i = 1, 4000 do
				numbers[i] = i
			end
			local earned, sold = here.Bank.sell(1, numbers)
			eq(sold, 4000); eq(earned, 4000 * 4001 / 2); eq(select(2, here.Bank.sell(1, numbers)), 0)
		end)
		eq(#bank(here, 1).stash, 1000)
	end)
	test("two servers sell the same thing at the same time", function()
		local one = world()
		local two = world(one)
		one.play(function()
			one.Bank.pay(1, "r", 0, many(3))
		end)
		local sums = { one.play(function()
			return (one.Bank.sell(1, { 2, 3 }))
		end), two.play(function()
			return (two.Bank.sell(1, { 2, 3 }))
		end) }
		eq(sums[1] + sums[2], 5); eq(bank(one, 1).coins, 5)
	end)
	test("an entry never gets too large: the cheapest things go, kept ones stay, and the money comes", function()
		local here = world()
		local list = many(3000)
		here.Bank.Room = 100000
		here.play(function()
			here.Bank.pay(1, "a", 0, { { k = "Mug", v = 1 }, { k = "Mug", v = 2 } })
			here.Bank.lock(1, { 1 }, true); here.Bank.show(1, 2, 1)
			here.Bank.pay(1, "b", 0, list); here.Bank.pay(1, "c", 0, list)
		end)
		local now, total = bank(here, 1), 0
		for _, thing in now.stash do
			total += thing.v
		end
		eq(total + now.coins, 3 + 2 * 3000 * 3001 / 2)
		ok(#now.stash > 1000 and #now.stash < 4000, "some are left"); eq(now.stash[1].i, 1); eq(now.stash[2].i, 2)
	end)
	test("locked and shown things cannot be sold, and only the owner can touch them", function()
		local here = lobby()
		here.play(function()
			here.Bank.pay(1, "r", 0, many(4))
		end)
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob"); here.run(3)
		eq(here.ask(ann, "Lock", { 1, 99 }, true).ok, true); eq(here.ask(ann, "Show", 2, 6).ok, true)
		eq(here.ask(ann, "Show", 3, 7).reason, "NoStand"); eq(here.ask(ann, "Show", 77, 1).reason, "NotYours"); eq(here.ask(bob, "Show", 2, 1).reason, "NotYours")
		here.run(5)
		for _, bad in { { "x" }, {}, 5, { 1.5 }, { 0 / 0 } } :: { any } do
			eq(here.ask(ann, "Lock", bad, true).reason, "Failed"); here.run(3)
		end
		ok(string.find(ann:GetAttribute("Shown"), '"s":6'), "it shows")
		here.play(function()
			local earned, sold = here.Bank.sell(1, { 1, 2, 3 })
			eq(sold, 1); eq(earned, 3)
		end)
		here.run(5)
		eq(here.ask(ann, "Show", 4, 6).ok, true) -- takes its place
		local now = bank(here, 1).stash
		eq(now[2].s, nil); eq(now[3].s, 6)
		eq(here.ask(ann, "Show", 4, false).ok, true); eq(ann:GetAttribute("Shown"), nil); eq(here.ask(ann, "Lock", { 1 }, false).ok, true)
		here.play(function()
			eq(select(2, here.Bank.sell(1, { 1, 2, 3, 4 })), 3)
		end)
		quiet(here)
	end)

	test("the buyer pays more for full pages, shows the newest and refuses nonsense", function()
		local here = lobby()
		local page: any
		for _, one in Index.Pages do
			page = page or (one.id == "General" and one)
		end
		local book = {}
		for id, row in Index.Rows do
			if row.page == page.id then
				book[id] = { 1, 1, 1 }
			end
		end
		here.stores.Profiles = { User_1 = { xp = 0, index = book } }
		here.play(function()
			here.Bank.pay(1, "r", 0, { { k = "Mug", v = 1000 }, { k = "Mug", v = 500 } })
		end)
		here.make("Folder", "Terrain", here.workspace)
		here.make("RemoteEvent", "Notice", here.make("Folder", "RoomState", here.replicated))
		local stand = here.make("Model", "Stand", here.workspace)
		here.make("Part", "HumanoidRootPart", stand):PivotTo(here.CFrame.new(here.Vector3.new(0, 0, 0)))
		here.tag(stand, "BuyerStand")
		coroutine.wrap(here.StallService.Start)()
		local ann = here.join(1, "Ann", here.Vector3.new(0, 4, 8)); here.run(3)
		local remote = here.replicated.Stall
		for _, bad in { 5, {}, { "1" }, { 0 / 0 } } :: { any } do
			remote.OnServerEvent:Fire(ann, "Sell", bad); here.run(1)
		end
		eq(bank(here, 1).coins, 0)
		remote.OnServerEvent:Fire(ann, "Sell", { 1 }); here.run(2)
		remote.OnServerEvent:Fire(ann, "Sell", { 1 }); here.run(2)
		eq(bank(here, 1).coins, 1000 * (1 + Index.PageSell)); eq(#bank(here, 1).stash, 1)
		quiet(here)
	end)

	-- The remote ----------------------------------------------------------------------------------------------------------------------------
	test("pages tell nothing about what is locked, and nonsense gets no answer", function()
		local here = lobby()
		here.stores.Profiles = { User_1 = { xp = 5, index = { IMug = { 1, 5, 9 } } } }
		local ann = here.join(1, "Ann"); here.run(3)
		local page = here.ask(ann, "Page", "General").page
		eq(#page.open, 1); eq(page.open[1].id, "IMug"); eq(#page.locked, 23)
		for _, one in page.locked do
			eq(type(one), "number")
		end
		eq(here.ask(ann, "Page", "Nowhere").reason, "NoPage"); eq(here.ask(ann, "Page", {}).reason, "NoPage"); eq(here.ask(ann, 5).reason, "Failed"); eq(here.ask(ann, "GiveMeAll").reason, "Failed")
		here.run(10)
		local refused = 0
		for _ = 1, 20 do
			refused += if here.ask(ann, "Mine").reason == "Busy" then 1 else 0
		end
		ok(refused >= 7, "too many questions")
		quiet(here)
	end)
	test("the index names no place they have not been to", function()
		local here = lobby()
		here.stores.Profiles = { User_1 = { xp = 5, stats = { places = { Beach = 1 } }, index = { [Index.page("Castle").entries[1]] = { 1, 5, 9 } } } }
		local ann = here.join(1, "Ann"); here.run(3)
		local index = here.ask(ann, "Mine").career.index
		local places = 0
		for _, one in Index.Pages do
			places += if one.place then 1 else 0
		end
		eq(index.more, places - 2); eq(index.pages.Beach.times, 1); eq(index.pages.Beach.face, nil); eq(index.pages.Castle.times, 0); eq(index.pages.Castle.face, Index.page("Castle").entries[1]); eq(index.pages.General.times, nil)
		for _, one in Index.Pages do
			eq(index.pages[one.id] ~= nil, one.place == nil or one.id == "Beach" or one.id == "Castle", one.id)
		end
		ok(here.ask(ann, "Page", "Beach").page, "been there"); ok(here.ask(ann, "Page", "Castle").page, "has something from there")
		eq(here.ask(ann, "Page", "Desert").reason, "NoPage"); eq(here.ask(ann, "Page", "Desert").page, nil)
		quiet(here)
	end)
	test("what is new stays until it was seen, and what came later stays, too", function()
		local here = lobby()
		here.play(function()
			here.Ending.settle(1, "r", 1, {}, here.Ending.summary(record(), 1, {}, 1))
		end)
		local ann = here.join(1, "Ann"); here.run(3)
		local rev = here.ask(ann, "Mine").career.fresh.rev
		here.play(function()
			here.Ending.settle(1, "r2", 1, {}, here.Ending.summary(record({ index = { IBeans = { 1, 2 } } }), 1, {}, 1))
		end)
		eq(here.ask(ann, "Seen", rev).ok, true); ok(profile(here, 1).fresh, "the second one is still new"); eq(#profile(here, 1).fresh.awards, 2)
		eq(here.ask(ann, "Seen", profile(here, 1).fresh.rev).career.fresh, nil); eq(profile(here, 1).fresh, nil)
	end)
	test("a profile shows what others may know, and only if its owner wants it", function()
		local here = lobby()
		here.stores.Profiles = { User_2 = { xp = 400, spent = 5, settings = { Profile = "Nobody" }, receipts = { "secret" }, stats = { runs = 3 } }, User_3 = { xp = 9, settings = { Profile = "Friends" } } }
		local ann = here.join(1, "Ann"); here.join(2, "Bob"); here.join(3, "Cid"); here.run(3)
		eq(here.ask(ann, "Profile", 2).reason, "Private"); eq(here.ask(ann, "Profile", 3).reason, "Private"); eq(here.ask(ann, "Profile", 999).reason, "Gone"); eq(here.ask(ann, "Profile", "2").reason, "Gone")
		here.friends = { [3] = true }
		eq(here.ask(ann, "Profile", 3).ok, true)
		here.run(10)
		local mine = here.ask(here.players:GetPlayerByUserId(2), "Profile", 2).profile
		eq(mine.stats.runs, 3); eq(mine.receipts, nil); eq(mine.settings, nil); eq(mine.level, 4)
	end)
	test("the board of finds says what it was", function()
		local here = lobby()
		here.stores.TopFind = { User_9 = 9999 } -- the old board
		here.stores.TopFind2 = { User_7 = 90 }
		here.stores.Profiles = { User_7 = { best = { k = "Mug", v = 90, m = { "Golden" } } } }
		here.play(function()
			eq(here.Boards.refresh("Find", 1), true)
		end)
		local rows = here.Boards.global("Find")
		eq(#rows, 1); eq(rows[1].item.k, "Mug"); eq(rows[1].item.m[1], "Golden")
	end)
	test("time in the lobby counts once for every visit", function()
		local here = lobby()
		local ann = here.join(1, "Ann"); here.run(100)
		local lost = false
		here.after = function(store)
			if store == "Profiles" and not lost then
				lost = true
				error("the answer got lost")
			end
		end
		here.quit(ann); here.run(10)
		local time = profile(here, 1).stats.lobbyTime
		ok(time >= 98 and time <= 101, `{time}`)
	end)

	-- The contract of the day ----------------------------------------------------------------------------------------------------------------
	test("as many tries as they like, one reward a day, and the best one on the board of its day", function()
		local here = lobby()
		local day = Daily.day(here.Boards.time() )
		local base = day * 86400 -- the pretend clock may stand anywhere in the day
		here.Boards.time = function()
			return base + 100
		end
		local function try(id: string, on: number, score: number)
			here.play(function()
				here.Ending.settle(1, id, 0, {}, here.Ending.summary(record({ xp = 0, index = {}, awards = {}, daily = { day = on, score = score } }), 0, {}, 1))
			end)
			here.run(2)
		end
		try("a", day, 0)
		eq(profile(here, 1).fresh.daily.streak, 1)
		local after = profile(here, 1).extra
		try("b", day, 1500); try("c", day, 1200); try("b", day, 1500)
		eq(profile(here, 1).extra, after); eq(profile(here, 1).daily.tries, 3); eq(profile(here, 1).daily.best, 1500)
		eq(here.stores[`TopDaily{day % 2}`].User_1, day * 10000 + 1500)
		here.stores[`TopDaily{day % 2}`].User_5 = (day - 2) * 10000 + 3000 -- left over from the day before yesterday
		here.play(function()
			eq(here.Boards.refresh("Daily", 1), true); eq(here.Boards.refresh("DailyBefore", 1), true)
		end)
		eq(#here.Boards.global("Daily"), 1); eq(here.Boards.global("Daily")[1].score, 1500); eq(#here.Boards.global("DailyBefore"), 0)
		here.Boards.time = function()
			return base + 86400 + 100
		end
		eq(here.Boards.global("Daily"), nil) -- never the list of another day
		here.play(function()
			here.Boards.refresh("DailyBefore", 1)
		end)
		eq(here.Boards.global("DailyBefore")[1].score, 1500)
		try("d", day + 1, 1100)
		eq(profile(here, 1).daily.streak, 2); eq(here.stores[`TopDaily{(day + 1) % 2}`].User_1, (day + 1) * 10000 + 1100)
		local ann = here.join(1, "Ann"); here.run(3)
		local answer = here.ask(ann, "Daily")
		eq(answer.day, day + 1); eq(answer.done, true); eq(answer.best, 1100); eq(answer.streak, 2); eq(answer.next.money, Daily.Rewards[3].money); eq(answer.sheet.place, Daily.sheet(day + 1).place)
		quiet(here)
	end)

	test("the form starts it for one party only, and the server writes the date", function()
		local party = Party.new(RoomConfig)
		Party.enter(party, "ann", 0)
		eq(Party.create(party, "ann", 4, "Public", 0, true), true); eq(party.daily, true)
		Party.leave(party, "ann", 1); eq(party.daily, false)
		Party.enter(party, "bob", 2)
		eq(Party.create(party, "bob", 4, "Public", 2, "yes"), true); eq(party.daily, false)
		local here, sent = lobby(), nil
		here.stand("src/common/server/Flight.luau", { send = function(_, _, runId)
			sent = runId
			return {}
		end })
		local travel = here.load("src/lobby/server/Services/TravelService.luau")
		travel.RunPlace, travel.IsStub = 5, false
		local ann = here.join(1, "Ann"); here.run(3)
		for _, daily in { true, false } do
			here.play(function()
				travel.Send({ ann }, 1, daily)
				eq(here.Records.read(sent).run.daily, if daily then Daily.day(here.workspace:GetServerTimeNow()) else nil)
			end)
		end
	end)
	test("level and rank stand over the head in a run, too", function()
		local here = world()
		here.stores.Profiles = { User_1 = { xp = 2700 } }
		here.Perks.start("Run")
		local ann = here.join(1, "Ann"); here.run(3)
		eq(ann:GetAttribute("Level"), 10); eq(ann:GetAttribute("Rank"), "Trainee")
	end)

	-- The tutorial and the analytics ----------------------------------------------------------------------------------------------------------
	test("the tutorial pays once and touches nothing else", function()
		local here = world()
		here.stores.Profiles = { User_1 = { spent = 5, owned = { Trainers = 2 }, xp = 10, stats = { runs = 2 } } }
		here.play(function()
			eq(here.Lesson.offer(1), true); eq(here.Lesson.offer(1), false); eq(here.Lesson.begin(1), true)
			eq(here.Lesson.finish(1), true); eq(here.Lesson.finish(1), false)
			eq(here.Lesson.read(1).paid, true)
		end)
		local now = profile(here, 1)
		eq(now.xp, 10); eq(now.extra, 150); eq(now.owned.Trainers, 2); eq(now.stats.runs, 2)
	end)
	test("the tutorial is never taken for the lobby", function()
		local here = world()
		here.market = nil
		eq(here.Atlas.Tutorial, "Tutorial"); eq(here.Atlas.Run, "Capsule Run")
	end)
	test("analytics never stop the game and stay below the limit", function()
		local here = world()
		local ann = here.join(1, "Ann")
		here.Watcher.join(ann, "Joined"); here.Watcher.join(1, "Joined"); here.Watcher.join(ann, "Nonsense")
		eq(#here.events, 1); eq(here.events[1][1], "LogOnboardingFunnelStepEvent"); eq(here.events[1][3], 1)
		here.Watcher.money(ann, -50, 10, "Shop", "Trainers"); eq(here.events[2][1], "LogEconomyEvent"); eq(here.events[2][5], 50)
		here.Watcher.result(ann, { place = "Desert", monster = "Bear", objective = "Photo", problem = "Fog", depth = 3, difficulty = 4.5, seconds = 80, result = "won" })
		eq(#here.events, 6)
		here.down.Analytics = true
		here.Watcher.contract(ann, "r-1", "Dealt")
		here.down.Analytics = nil
		for _ = 1, 500 do
			here.Watcher.contract(ann, "r-1", "Dealt")
		end
		ok(#here.events <= 115, `{#here.events} events`)
		quiet(here)
	end)

	return if #failed == 0 then `{passed} passed, 0 failed` else `{passed} passed, {#failed} failed\n` .. table.concat(failed, "\n")
end
