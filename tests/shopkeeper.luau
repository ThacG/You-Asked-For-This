--!strict
-- The office shop, game passes, settings, statistics and leaderboards: the rules, and the same things on a pretend server whose data
-- stores fail, answer too late or have no budget left. Run it with: sh scripts/luau/test.sh shopkeeper
return function(theatre: any, Shop: any, Settings: any, Passes: any, OfficeText: any): string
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
	local function near(got: number, want: number)
		if math.abs(got - want) > 0.0001 then
			error(`expected {want}, got {got}`, 2)
		end
	end
	local function profile(more: any?): any
		return Shop.fill(more)
	end
	local NONE = {}

	-- The catalogue -----------------------------------------------------------------------------------------------------------------
	test("every item is complete and has its own ID", function()
		local seen = {}
		for _, item in Shop.List do
			assert(not seen[item.id], item.id .. " is there twice")
			seen[item.id] = true
			assert(table.find(Shop.Sections, item.section), item.id .. " has no section")
			assert(#item.name > 0 and #item.name <= 26 and #item.text > 0 and #item.text <= 70, item.id .. " has odd words")
			assert(item.pass and Passes.get(item.pass) and #item.price == 0 or not item.pass and #item.price > 0, item.id .. " has no price")
			for level, price in item.price do
				assert(price > 0 and price % 1 == 0 and price > (item.price[level - 1] or 0), item.id .. " has an odd price")
			end
			assert(not item.perk or Shop.Perks[item.perk], item.id .. " helps with nothing")
			if item.section == "Gear" then
				assert(#item.by == #item.price and #item.levels == #item.price, item.id .. " has odd levels")
			end
			assert(not item.slot or table.find(Shop.Slots, item.slot), item.id .. " fits nowhere")
			assert(item.slot == nil or item.section == (if table.find(Shop.Cabin, item.slot) then "Capsule" else "Style"), item.id .. " is on the wrong shelf")
			for _, hex in { item.color, item.color2 } do
				assert(hex == "Rainbow" or string.match(hex, "^%x%x%x%x%x%x$"), item.id .. " has an odd colour")
			end
			assert(not item.needs or profile().stats[item.needs.stat], item.id .. " needs a record that does not exist")
			assert(item.perk or item.slot or table.find(Shop.Moments, item.id), item.id .. " does nothing")
		end
		for id in Shop.Waiting do
			assert(seen[id], id .. " waits but is not in the list")
		end
	end)
	test("the first thing is bought after one or two runs", function()
		local cheapest = math.huge
		for _, item in Shop.List do
			if item.section == "Gear" and not Shop.Waiting[item.id] then
				cheapest = math.min(cheapest, item.price[1])
			end
		end
		assert(cheapest <= 150, `the cheapest gear costs {cheapest}`)
	end)
	test("nobody gets a perk past its limit, whatever is stacked on it", function()
		local all, passes, pack = profile(), {}, { run = "r", items = {} }
		for _, item in Shop.List do
			if item.section == "Supplies" then
				pack.items[item.id] = 1
			else
				all.owned[item.id] = math.max(#item.price, 1)
			end
		end
		for _, pass in Passes.List do
			passes[pass.id] = true
		end
		local me = { profile = all, passes = passes, pack = pack }
		for perk, value in Shop.perks(me, { me, me, me, me }) do
			local row = Shop.Perks[perk]
			assert(value >= math.min(row.base, row.limit) and value <= math.max(row.base, row.limit), `{perk} is {value}`)
		end
		for perk, value in Shop.perks({ profile = profile(), passes = NONE }, {}) do
			eq(value, Shop.Perks[perk].base)
		end
	end)
	test("gear adds up, crew help counts once and reaches everybody", function()
		local ann = { profile = profile({ owned = { Trainers = 2, Headlamp = 1 } }), passes = NONE, pack = { run = "r", items = { Doughnuts = 1, Batteries = 0 } } }
		local bob = { profile = profile(), passes = NONE, pack = { run = "r", items = { Doughnuts = 1 } } }
		local a, b = Shop.perks(ann, { ann, bob }), Shop.perks(bob, { ann, bob })
		near(a.PerkSprint, 1.2); near(a.PerkTorch, 1.35); near(a.PerkRefill, 1.2)
		near(b.PerkRefill, 1.2); near(b.PerkSprint, 1); near(b.PerkTorch, 1)
	end)
	test("a pass that helps the crew helps the whole crew, once", function()
		for _, pass in Passes.List do
			if pass.perk then
				local owner, mate = { profile = profile(), passes = { [pass.id] = true } }, { profile = profile(), passes = { [pass.id] = true } }
				local want = Shop.Perks[pass.perk].base + pass.by
				near(Shop.perks({ profile = profile(), passes = NONE }, { owner, mate })[pass.perk], want)
			end
		end
	end)
	test("every reason the shop gives has words", function()
		for _, reason in { "Money", "Owned", "Full", "Locked", "Soon", "PassOnly", "Changed", "NotYours", "BagFull", "NoSuchItem", "Busy", "Failed", "Has", "Empty" } do
			assert(OfficeText.Reasons[reason], reason)
		end
	end)

	-- Buying, as pure rules -----------------------------------------------------------------------------------------------------------
	test("a purchase takes the money and gives the thing", function()
		local p = profile()
		eq(Shop.buy(p, 500, "Trainers", 0), nil)
		eq(p.spent, 120); eq(p.owned.Trainers, 1); eq(Shop.next(p, "Trainers"), 300)
	end)
	test("a refused purchase changes nothing", function()
		for id, case in {
			Trainers = { 119, 0, "Money" }, Nonsense = { 9999, 0, "NoSuchItem" }, MugDuck = { 9999, 0, "Soon" }, GoldTitle = { 9999, 0, "PassOnly" }, TooDeep = { 9999, 0, "Locked" }, Soles = { 9999, 1, "Changed" },
		} :: { [string]: { any } } do
			local p = profile()
			eq(Shop.buy(p, case[1], id, case[2]), case[3]); eq(p.spent, 0); eq(next(p.owned), nil); eq(next(p.supplies), nil)
		end
		for _, id in { 5, {}, false, 0 / 0 } :: { any } do
			eq(Shop.buy(profile(), 9999, id, 0), "NoSuchItem")
		end
		for _, have in { "0", {}, 0 / 0, 0.5 } :: { any } do
			eq(Shop.buy(profile(), 9999, "Trainers", have), "Changed")
		end
	end)
	test("a record opens what was locked", function()
		eq(Shop.buy(profile({ stats = { depth = 10 } }), 5000, "TooDeep", 0), nil)
	end)
	test("the last level and a full shelf end the shopping", function()
		eq(Shop.buy(profile({ owned = { Pocket = 1 } }), 99999, "Pocket", 1), "Owned")
		eq(Shop.buy(profile({ supplies = { Biscuit = Shop.Stack } }), 99999, "Biscuit", Shop.Stack), "Full")
	end)
	test("three kinds of supplies fit into the bag", function()
		local p = profile()
		for _, id in { "EnergyBar", "Batteries", "Biscuit", "WakeCall" } do
			eq(Shop.buy(p, 9999, id, 0), nil)
		end
		eq(Shop.bagged(p), 3); eq(Shop.setBag(p, "WakeCall", true), "BagFull")
		eq(Shop.setBag(p, "Biscuit", false), nil); eq(Shop.setBag(p, "WakeCall", true), nil)
		eq(Shop.setBag(p, "Doughnuts", true), "NotYours"); eq(Shop.setBag(p, "Trainers", true), "NoSuchItem"); eq(Shop.setBag(p, "Biscuit", "yes"), "NoSuchItem")
	end)
	test("the bag is packed once per run, whatever is asked", function()
		local p = profile({ supplies = { Biscuit = 1, Batteries = 3 }, bag = { Biscuit = true, Batteries = true } })
		Shop.pack(p, "one", NONE)
		eq(p.supplies.Biscuit, nil); eq(p.supplies.Batteries, 2)
		eq(Shop.use(p, "one", "Biscuit"), true); eq(Shop.use(p, "one", "Biscuit"), false)
		Shop.pack(p, "one", NONE)
		eq(p.supplies.Batteries, 2); eq(p.pack.items.Biscuit, 0); eq(Shop.use(p, "other", "Batteries"), false)
		Shop.pack(p, "two", NONE)
		eq(p.supplies.Batteries, 1); eq(p.pack.items.Biscuit, nil)
	end)
	test("a packed lunch does not eat the biscuits at home", function()
		local p = profile({ supplies = { Biscuit = 2 }, bag = { Biscuit = true } })
		Shop.pack(p, "one", { PackedLunch = true })
		eq(p.pack.items.Biscuit, 1); eq(p.supplies.Biscuit, 2)
	end)
	test("only what is yours can be worn, and a pass takes its things along when it ends", function()
		local p = profile({ owned = { Temp = 1 } })
		eq(Shop.equip(p, "Title", "Temp", NONE), nil); eq(Shop.equip(p, "Trail", "Temp", NONE), "NoSuchItem"); eq(Shop.equip(p, "Title", "Ducks", NONE), "NotYours")
		eq(Shop.equip(p, "Hat", "Temp", NONE), "NoSuchItem"); eq(Shop.equip(p, "Title", "GoldTitle", NONE), "NotYours"); eq(p.equipped.Title, "Temp")
		eq(Shop.equip(p, "Title", "GoldTitle", { GoldBadge = true }), nil)
		eq(Shop.worn(p, { GoldBadge = true }).Title, "GoldTitle"); eq(Shop.worn(p, NONE).Title, nil)
		eq(Shop.equip(p, "Title", false, NONE), nil); eq(p.equipped.Title, nil)
	end)
	test("an old or broken profile is filled in, never thrown away, never changed in place", function()
		for _, old in { false, 5, "x", {}, { spent = "lots", owned = 3, stats = { depth = "x" }, pack = { run = "r" } } } :: { any } do
			local p = profile(old)
			eq(p.spent, 0); eq(p.stats.depth, 0); eq(p.pack, nil); eq(Shop.buy(p, 200, "Trainers", 0), nil)
		end
		local old = { spent = 10, owned = { Trainers = 1 }, tomorrow = { new = true } }
		local p = profile(old)
		p.owned.Trainers = 5
		eq(old.owned.Trainers, 1); eq(p.tomorrow.new, true)
	end)

	-- Settings -----------------------------------------------------------------------------------------------------------------------
	test("every setting is complete and accepts its own default", function()
		local seen = {}
		for _, setting in Settings.List do
			assert(not seen[setting.id], setting.id); seen[setting.id] = true
			assert(table.find(Settings.Sections, setting.section), setting.id .. " has no section")
			assert(#setting.text > 0 and #setting.text <= 70, setting.id .. " has odd words")
			eq(Settings.clean(setting.id, setting.default), setting.default)
		end
	end)
	test("nonsense from a client is not a setting", function()
		for _, bad in { "loud", {}, 0 / 0, true } :: { any } do
			eq(Settings.clean("Music", bad), nil)
		end
		for _, bad in { "Yes", 1, {} } :: { any } do
			eq(Settings.clean("Calm", bad), nil)
		end
		eq(Settings.clean("Invites", "Everyone"), nil); eq(Settings.clean("Graphics", 3), nil); eq(Settings.clean("Rights", true), nil); eq(Settings.clean({}, true), nil)
		for _, number in { -5, 1e9, math.huge, -math.huge } do
			local good = Settings.clean("Field", number)
			assert(good == nil or (good >= 60 and good <= 100), `a field of view of {good}`)
		end
	end)

	-- On the pretend server ----------------------------------------------------------------------------------------------------------
	local MODULES = { "Vault", "Bank", "Records", "Profile", "Boards", "Ending", "PassDesk", "Perks" }
	-- A server. shared: another one that looks at the same data stores.
	local function server(shared: any?): any
		local here = theatre(false)
		if shared then
			here.stores = shared.stores
		end
		for _, name in MODULES do
			here[name] = here.load(`src/common/server/{name}.luau`)
		end
		return here
	end
	local function lobby(): any
		local here = server()
		local services = "src/lobby/server/Services"
		here.ShopService, here.BoardService = here.load(`{services}/ShopService.luau`), here.load(`{services}/BoardService.luau`)
		here.ShopService.Init(); here.BoardService.Init()
		here.ShopService.Start()
		local office = here.Perks.office()
		function here.shop(player: any, ...: any): any
			local args = table.pack(...)
			return here.play(function()
				return office.Shop.OnServerInvoke(player, table.unpack(args, 1, args.n))
			end)
		end
		function here.board(player: any, ...: any): any
			local args = table.pack(...)
			return here.play(function()
				return office.Boards.OnServerInvoke(player, table.unpack(args, 1, args.n))
			end)
		end
		return here
	end
	local function rich(here: any, userId: number, coins: number)
		here.stores.Players = here.stores.Players or {}
		here.stores.Players[`User_{userId}`] = { coins = coins, receipts = {} } -- as the published game has saved it until now
	end
	local function saved(here: any, userId: number): any
		return here.stores.Profiles and here.stores.Profiles[`User_{userId}`]
	end
	local function quiet(here: any)
		assert(#here.errors == 0, table.concat(here.errors, "\n"))
	end

	test("somebody who only has the old save sees their money and can shop", function()
		local here = lobby()
		rich(here, 1, 500)
		local ann = here.join(1, "Ann")
		here.run(2)
		eq(ann.leaderstats.Cash.Value, 500); eq(ann:GetAttribute("ProfileReady"), true)
		local result = here.shop(ann, "Buy", "Trainers", 0)
		eq(result.ok, true); eq(result.view.cash, 380); eq(result.view.earned, 500); eq(ann.leaderstats.Cash.Value, 380)
		near(ann:GetAttribute("PerkSprint"), 1.1)
		eq(here.stores.Players.User_1.coins, 500); eq(saved(here, 1).spent, 120)
		quiet(here)
	end)
	test("the published servers of today cannot undo a purchase", function()
		local here = server()
		rich(here, 1, 500)
		here.play(function()
			eq((here.Profile.buy(1, "Trainers", 0, "t1")), nil)
		end)
		here.stores.Players.User_1 = { coins = 560, receipts = { "x" }, stash = {}, next = 1 } -- old code writes its own fields only
		here.play(function()
			eq(here.Profile.purse(here.Profile.read(1), here.Bank.read(1).coins), 440)
		end)
	end)
	test("two purchases at once from one player buy once", function()
		local here = lobby()
		rich(here, 1, 1000)
		local ann = here.join(1, "Ann")
		here.run(2)
		local answers = {}
		for i = 1, 2 do
			coroutine.wrap(function()
				answers[i] = here.Perks.office().Shop.OnServerInvoke(ann, "Buy", "Trainers", 0)
			end)()
		end
		here.run(5)
		eq(answers[1].ok, true); eq(answers[2].ok, false); eq(answers[2].reason, "Busy"); eq(saved(here, 1).spent, 120)
		eq(here.shop(ann, "Buy", "Trainers", 0).reason, "Changed"); eq(saved(here, 1).spent, 120)
	end)
	test("two servers at once cannot spend the same money", function()
		local one = server()
		local two = server(one)
		rich(one, 1, 130)
		local first, second = "none", "none"
		coroutine.wrap(function()
			first = one.Profile.buy(1, "Trainers", 0, "a") or "bought"
		end)()
		coroutine.wrap(function()
			second = two.Profile.buy(1, "AlarmClock", 0, "b") or "bought"
		end)()
		one.run(0.03); two.run(0.03); one.run(3); two.run(3)
		eq(first, "bought"); eq(second, "Money"); eq(saved(one, 1).spent, 120)
	end)
	test("a save that fails takes nothing and says so", function()
		local here = lobby()
		rich(here, 1, 500)
		local ann = here.join(1, "Ann")
		here.run(2)
		here.fail = function(what, store)
			assert(what ~= "Update" or store ~= "Profiles", "pretend outage")
		end
		local result = here.shop(ann, "Buy", "Trainers", 0)
		eq(result.ok, false); eq(result.reason, "Failed"); eq(result.view.cash, 500); eq(saved(here, 1).owned.Trainers, nil); eq(saved(here, 1).spent, 0)
		here.fail = nil
		eq(here.shop(ann, "Buy", "Trainers", 0).ok, true); eq(saved(here, 1).spent, 120)
	end)
	test("a save that worked but whose answer got lost is not charged twice", function()
		local here = lobby()
		rich(here, 1, 500)
		local ann = here.join(1, "Ann")
		here.run(2)
		local lost = 0
		here.after = function(store)
			if store == "Profiles" and lost < 2 then
				lost += 1
				error("the answer got lost")
			end
		end
		local result = here.shop(ann, "Buy", "Biscuit", 0)
		eq(result.ok, true); eq(result.view.cash, 455); eq(result.view.supplies.Biscuit, 1); eq(saved(here, 1).spent, 45); assert(lost >= 1)
	end)
	test("a player who leaves while buying has paid once and gets the thing next time", function()
		local here = lobby()
		rich(here, 1, 500)
		local ann = here.join(1, "Ann")
		here.run(2)
		local result
		coroutine.wrap(function()
			result = here.Perks.office().Shop.OnServerInvoke(ann, "Buy", "Trainers", 0)
		end)()
		here.quit(ann)
		here.run(10)
		eq(result.ok, true); eq(saved(here, 1).spent, 120); eq(saved(here, 1).owned.Trainers, 1)
		local again = here.join(1, "Ann")
		here.run(2)
		near(again:GetAttribute("PerkSprint"), 1.1); eq(again.leaderstats.Cash.Value, 380)
		quiet(here)
	end)
	test("nonsense and hammering do nothing", function()
		local here = lobby()
		rich(here, 1, 500)
		local ann = here.join(1, "Ann")
		here.run(2)
		for _, args in { { 5 }, { "Grant", "Pocket" }, { "Buy" }, { "Buy", {}, {} }, { "Wear", "Trail", "TrailSun" }, { "Bag", "Biscuit", true }, { "Pass", {} } } :: { { any } } do
			eq(here.shop(ann, table.unpack(args)).ok, false)
		end
		here.run(6)
		local busy = 0
		for _ = 1, 15 do
			busy += if here.shop(ann, "Wear", "Trail", false).reason == "Busy" then 1 else 0
		end
		assert(busy >= 4, `only {busy} were held back`); eq(saved(here, 1) and saved(here, 1).spent or 0, 0)
	end)
	test("a trail follows the player and changes with the choice", function()
		local here = lobby()
		rich(here, 1, 5000)
		local ann = here.join(1, "Ann")
		here.run(2)
		here.shop(ann, "Buy", "TrailSun", 0)
		local root = ann.Character.HumanoidRootPart
		eq(ann:GetAttribute("EquipTrail"), "TrailSun"); assert(root:FindFirstChild("StyleTrail"):HasTag("StyleTrail"))
		here.shop(ann, "Buy", "TrailRainbow", 0)
		eq(ann:GetAttribute("EquipTrail"), "TrailSun"); eq(here.shop(ann, "Wear", "Trail", "TrailRainbow").ok, true)
		eq(root:FindFirstChild("StyleTrail"):GetAttribute("Item"), "TrailRainbow")
		here.shop(ann, "Wear", "Trail", false)
		eq(root:FindFirstChild("StyleTrail"), nil)
		quiet(here)
	end)

	-- Settings, saved
	test("settings are saved together, survive an outage and come along to the next place", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		here.run(2)
		local remote = here.Perks.office().Settings
		remote.OnServerEvent:Fire(ann, "Music", 40); remote.OnServerEvent:Fire(ann, "Music", 30); remote.OnServerEvent:Fire(ann, "Invites", "Nobody"); remote.OnServerEvent:Fire(ann, "Rights", true)
		eq(ann:GetAttribute("SetMusic"), 30)
		here.fail = function(what, store)
			assert(what ~= "Update" or store ~= "Profiles", "pretend outage")
		end
		here.run(20)
		eq(saved(here, 1), nil); eq(ann:GetAttribute("SetMusic"), 30)
		here.fail = nil
		here.play(function()
			here.Perks.flush({ ann })
		end)
		here.run(20)
		eq(saved(here, 1).settings.Music, 30); eq(saved(here, 1).settings.Invites, "Nobody"); eq(saved(here, 1).settings.Rights, nil)
		local run = server(here)
		run.Perks.start("Run")
		local there = run.join(1, "Ann")
		run.run(2)
		eq(there:GetAttribute("SetMusic"), 30); eq(there:GetAttribute("SetInvites"), "Nobody")
		quiet(here); quiet(run)
	end)
	test("two servers that save different settings keep both", function()
		local here = server()
		here.play(function()
			here.Profile.settings(1, { Music = 40 }); here.Profile.settings(1, { Calm = true }); here.Profile.settings(1, { Music = 100 })
		end)
		eq(saved(here, 1).settings.Music, nil); eq(saved(here, 1).settings.Calm, true)
	end)
	test("a setting chosen right before leaving is saved", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		here.run(2)
		here.Perks.office().Settings.OnServerEvent:Fire(ann, "Calm", true)
		here.quit(ann)
		here.run(5)
		eq(saved(here, 1).settings.Calm, true)
	end)

	-- On a run
	test("the bag comes along, the biscuit helps once, and coming back brings no second one", function()
		local here = server()
		here.stores.Profiles = { User_1 = { supplies = { Biscuit = 2, EnergyBar = 1 }, bag = { Biscuit = true, EnergyBar = true } } }
		here.Perks.start("Run")
		local ann = here.join(1, "Ann")
		here.play(function()
			here.Perks.pack(ann, "run-1"); here.Perks.pack(ann, "run-1")
		end)
		eq(ann:GetAttribute("BagBiscuit"), 1); near(ann:GetAttribute("PerkRefill"), 1.25); eq(saved(here, 1).supplies.Biscuit, 1)
		ann.Character.Humanoid.Health = 20
		eq(ann.Character.Humanoid.Health, 65); eq(ann:GetAttribute("BagBiscuit"), nil)
		ann.Character.Humanoid.Health = 20
		eq(ann.Character.Humanoid.Health, 20)
		here.run(2)
		here.quit(ann)
		local again = here.join(1, "Ann")
		here.play(function()
			here.Perks.pack(again, "run-1")
		end)
		eq(again:GetAttribute("BagBiscuit"), nil); near(again:GetAttribute("PerkRefill"), 1.25); eq(saved(here, 1).supplies.Biscuit, 1)
		quiet(here)
	end)
	test("a bag that cannot be packed during an outage is packed later, once", function()
		local here = server()
		here.stores.Profiles = { User_1 = { supplies = { Biscuit = 2 }, bag = { Biscuit = true } } }
		here.Perks.start("Run")
		local ann = here.join(1, "Ann")
		here.run(1)
		local lost = 0
		here.after = function(store)
			if store == "Profiles" and lost < 5 then
				lost += 1
				error("the answer got lost")
			end
		end
		here.play(function()
			here.Perks.pack(ann, "run-1")
		end)
		eq(ann:GetAttribute("BagBiscuit"), 1); eq(saved(here, 1).supplies.Biscuit, 1)
	end)

	-- The end of a run
	local function record(id: string, status: string, done: number, depth: number): any
		return { run = { id = id, capsule = "Clock", crew = { 1 }, depth = depth, done = done }, items = {}, status = status, at = 1 }
	end
	test("a finished run counts once, for statistics, pay and boards", function()
		local here = server()
		local goods = { { k = "Mug", v = 30, m = { "Golden" } } }
		local flown = record("r1", "Returned", 4, 4)
		flown.run.finds = { ["1"] = 310, ["2"] = 900 }
		local summary = here.Ending.summary(flown, 120, goods, 1)
		eq(summary.find, 310); eq(here.Ending.summary(record("r0", "Failed", 1, 2), 9, nil, 1).find, 0)
		eq(summary.value, 150); eq(summary.depth, 4)
		here.play(function()
			eq(here.Ending.settle(1, "r1", 120, goods, summary), true); eq(here.Ending.settle(1, "r1", 120, goods, summary), false)
		end)
		here.run(2)
		local stats = saved(here, 1).stats
		eq(stats.runs, 1); eq(stats.contracts, 4); eq(stats.wins, 1); eq(stats.bestRun, 150)
		eq(here.stores.Players.User_1.coins, 120); eq(here.stores.Players.User_1.stash[1].m[1], "Golden")
		eq(here.stores.TopDepth.User_1, 4); eq(here.stores.TopMoney.User_1, 120); eq(here.stores.TopContracts.User_1, 4)
		eq(stats.bestFind, 310); eq(here.stores.TopFind.User_1, 310)
	end)
	test("statistics that cannot be saved keep the pay open for the lobby, which pays in any case", function()
		local here = server()
		local summary = here.Ending.summary(record("r1", "Failed", 2, 3), 40, nil)
		eq(summary.depth, 2)
		here.fail = function(what, store)
			assert(what ~= "Update" or store ~= "Profiles", "pretend outage")
		end
		here.play(function()
			eq((pcall(here.Ending.settle, 1, "r1", 40, nil, summary)), false)
			eq(here.stores.Players and here.stores.Players.User_1, nil)
			eq(here.Ending.settle(1, "r1", 40, nil, summary, true), true)
		end)
		eq(here.stores.Players.User_1.coins, 40)
	end)
	test("statistics that were saved while the pay failed are not counted again", function()
		local here = server()
		local summary = here.Ending.summary(record("r1", "Returned", 2, 2), 40, nil)
		here.fail = function(what, store)
			assert(what ~= "Update" or store ~= "Players", "pretend outage")
		end
		here.play(function()
			eq((pcall(here.Ending.settle, 1, "r1", 40, nil, summary)), false)
		end)
		here.fail = nil
		here.play(function()
			eq(here.Ending.settle(1, "r1", 40, nil, summary, true), true)
		end)
		eq(saved(here, 1).stats.runs, 1); eq(saved(here, 1).stats.contracts, 2); eq(here.stores.Players.User_1.coins, 40)
	end)
	test("a better price for the buyer pays more, never more than double, and once", function()
		local here = server()
		here.play(function()
			here.Bank.pay(1, "r1", 0, { { k = "Mug", v = 100 }, { k = "Beans", v = 100 } })
			eq((here.Bank.sell(1, { 1 }, 1.1)), 110); eq((here.Bank.sell(1, { 1 }, 1.1)), 0); eq((here.Bank.sell(1, { 2 }, 50)), 200)
		end)
	end)

	-- Leaderboards
	test("a board without budget is left alone and written when the player comes back", function()
		local here = server()
		local stats = { depth = 6, contracts = 12 }
		here.budget = 0
		here.play(function()
			eq(next(here.Boards.post(1, stats, 900, {})), nil); eq(here.Boards.refresh("Depth", 1), false)
			eq(here.Boards.friends("Depth", 1, 6, { 2 }), nil)
		end)
		eq(here.stores.TopDepth and here.stores.TopDepth.User_1, nil)
		here.budget = 100
		here.stores.Players = { User_1 = { coins = 900, receipts = {} } }
		here.stores.Profiles = { User_1 = { stats = stats } }
		here.load("src/lobby/server/Services/BoardService.luau").Init()
		here.Perks.start("Lobby")
		here.join(1, "Ann")
		here.run(3)
		eq(here.stores.TopDepth.User_1, 6); eq(here.stores.TopMoney.User_1, 900); eq(saved(here, 1).posted.Contracts, 12)
	end)
	test("a board only goes up, and what is there already costs no request", function()
		local here = server()
		here.play(function()
			here.Boards.post(1, { depth = 6, contracts = 1 }, 10, {}); here.Boards.post(1, { depth = 4, contracts = 1 }, 10, {})
			eq(here.stores.TopDepth.User_1, 6)
			here.fail = function()
				error("nobody should ask")
			end
			eq(next(here.Boards.post(1, { depth = 6, contracts = 1 }, 10, { Depth = 6, Contracts = 1, Money = 10 })), nil)
		end)
	end)
	test("one board that fails does not stop the others", function()
		local here = server()
		here.fail = function(_, store)
			assert(store ~= "TopMoney", "pretend outage")
		end
		here.play(function()
			local done = here.Boards.post(1, { depth = 6, contracts = 3 }, 10, {})
			eq(done.Depth, 6); eq(done.Contracts, 3); eq(done.Money, nil)
		end)
	end)
	test("the lobby shows a list with names, reads it rarely, and keeps it through an outage", function()
		local here = lobby()
		here.stores.TopDepth = { User_1 = 3, User_2 = 9, User_3 = 9, ["User_-4"] = 1, Rubbish = 50 }
		coroutine.wrap(here.BoardService.Start)()
		local ann = here.join(1, "Ann")
		here.run(10)
		local answer = here.board(ann, "Depth", "Global")
		eq(answer.ok, true); eq(#answer.rows, 4)
		eq(answer.rows[1].id, 2); eq(answer.rows[1].rank, 1); eq(answer.rows[2].rank, 1); eq(answer.rows[3].rank, 3); eq(answer.rows[3].you, true); eq(answer.rows[3].name, "Ann"); eq(answer.rows[1].name, "Player 2")
		assert(string.find(here.Perks.office():GetAttribute("BoardDepth"), "Player 2"))
		for _ = 1, 20 do
			here.run(1)
			here.board(ann, "Depth", "Global")
		end
		eq(here.sorted.TopDepth, 1)
		here.fail = function(what)
			assert(what ~= "Sorted", "pretend outage")
		end
		here.run(400)
		eq(#here.board(ann, "Depth", "Global").rows, 4)
		here.fail, here.budget = nil, 0
		here.run(400)
		eq(#here.board(ann, "Depth", "Global").rows, 4); eq(here.sorted.TopDepth, 1)
		eq(here.board(ann, "Rubbish", "Global").ok, false); eq(here.board(ann, {}, "Global").ok, false)
		quiet(here)
	end)
	test("friends are looked up a hundred at a time and remembered for a while", function()
		local here = lobby()
		here.stores.TopDepth = { User_1 = 3, User_150 = 7, User_230 = 50 }
		for id = 2, 240 do
			table.insert(here.played, id)
		end
		here.stores.Players, here.stores.Profiles = { User_1 = { coins = 5, receipts = {} } }, { User_1 = { stats = { depth = 3 }, posted = { Depth = 3 } } }
		local ann = here.join(1, "Ann")
		here.run(3)
		local answer = here.board(ann, "Depth", "Friends")
		eq(answer.ok, true); eq(answer.rows[1].id, 150); eq(answer.rows[2].you, true); eq(#answer.rows, 2) -- the 230th friend is past the limit
		local before = here.asked
		here.board(ann, "Depth", "Friends")
		eq(here.asked, before)
		here.down.Friends = true
		here.run(700)
		eq(#here.board(ann, "Depth", "Friends").rows, 2)
		local bob = here.join(2, "Bob")
		here.run(3)
		eq(here.board(bob, "Depth", "Friends").reason, "Failed")
	end)
	test("without names from Roblox a board still shows", function()
		local here = server()
		here.stores.TopDepth = { User_2 = 9 }
		here.down.Names = true
		here.play(function()
			eq(here.Boards.refresh("Depth", 1), true)
		end)
		eq(here.Boards.global("Depth")[1].name, "A colleague")
	end)

	-- Game passes
	test("a pass without a number is on its way and asks nobody", function()
		local here = lobby()
		here.load("src/common/shared/Passes.luau").get("CrewCoffee").number = 0
		local ann = here.join(1, "Ann")
		here.run(2)
		eq(here.shop(ann, "Pass", "CrewCoffee").reason, "Soon"); eq(here.prompted, nil); eq(ann:GetAttribute("PassCrewCoffee"), nil)
	end)
	test("a pass counts when Roblox confirms it, stays through an outage and ends with a refund", function()
		local here = lobby()
		local coffee = here.load("src/common/shared/Passes.luau").get("CrewCoffee")
		coffee.number = 77
		local ann = here.join(1, "Ann")
		here.run(2)
		eq(here.shop(ann, "Pass", "CrewCoffee").ok, true); eq(here.prompted, 77)
		here.market.PromptGamePassPurchaseFinished:Fire(ann, 77, false)
		eq(ann:GetAttribute("PassCrewCoffee"), nil)
		here.market.PromptGamePassPurchaseFinished:Fire(ann, 78, true)
		eq(ann:GetAttribute("PassCrewCoffee"), nil)
		here.market.PromptGamePassPurchaseFinished:Fire(ann, 77, true) -- a made-up signal: Roblox knows of no purchase
		here.run(60)
		eq(ann:GetAttribute("PassCrewCoffee"), nil)
		here.market.PromptGamePassPurchaseFinished:Fire(ann, 77, true) -- a real one, and Roblox is a little late with its yes
		here.run(3)
		eq(ann:GetAttribute("PassCrewCoffee"), nil)
		here.passes["1/77"] = true
		here.run(5)
		eq(ann:GetAttribute("PassCrewCoffee"), true); eq(here.shop(ann, "Pass", "CrewCoffee").reason, "Has")
		here.run(200)
		here.down.Passes = true
		here.run(600)
		eq(ann:GetAttribute("PassCrewCoffee"), true)
		here.down.Passes = false
		here.passes["1/77"] = nil
		here.run(120)
		eq(ann:GetAttribute("PassCrewCoffee"), nil)
		quiet(here)
	end)
	test("a player whose data cannot be read is asked for again, and nothing is written over it", function()
		local here = lobby()
		rich(here, 1, 500)
		here.stores.Profiles = { User_1 = { spent = 100, owned = { Soles = 1 } } }
		here.fail = function()
			error("pretend outage")
		end
		local ann = here.join(1, "Ann")
		here.run(30)
		eq(ann:GetAttribute("ProfileReady"), nil); eq(here.shop(ann, "Buy", "Trainers", 0).ok, false)
		here.fail = nil
		here.run(30)
		eq(ann:GetAttribute("ProfileReady"), true); eq(ann.leaderstats.Cash.Value, 400); eq(saved(here, 1).owned.Soles, 1)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
