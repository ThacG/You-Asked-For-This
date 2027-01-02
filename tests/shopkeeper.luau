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
			assert(item.pass and Passes.get(item.pass) and #item.price == 0 or item.earned and #item.price == 0 or not item.pass and not item.earned and #item.price > 0, item.id .. " has no price")
			for level, price in item.price do
				assert(price > 0 and price % 1 == 0 and price > (item.price[level - 1] or 0), item.id .. " has an odd price")
			end
			assert(not item.perk or Shop.Perks[item.perk], item.id .. " helps with nothing")
			if item.section == "Gear" then
				assert(#item.by == #item.price and #item.levels == #item.price, item.id .. " has odd levels")
			end
			assert(not item.slot or table.find(Shop.Slots, item.slot), item.id .. " fits nowhere")
			assert(item.slot == nil or item.section == (if table.find(Shop.Cabin, item.slot) then "Capsule" elseif table.find(Shop.Room, item.slot) then "Office" else "Style"), item.id .. " is on the wrong shelf")
			for _, hex in { item.color, item.color2 } do
				assert(hex == "Rainbow" or string.match(hex, "^%x%x%x%x%x%x$"), item.id .. " has an odd colour")
			end
			assert(not item.needs or profile().stats[item.needs.stat], item.id .. " needs a record that does not exist")
			assert(item.perk or item.slot or table.find(Shop.Moments, item.id) or item.section == "Items" or item.section == "Abilities", item.id .. " does nothing")
			assert(not item.level or item.level >= 2 and item.level <= 100 and item.level % 1 == 0, item.id .. " has an odd level")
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
		for _, reason in { "Money", "Owned", "Full", "Locked", "Soon", "PassOnly", "Changed", "NotYours", "NoSuchItem", "Level", "Busy", "Failed", "Has", "Empty" } do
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
			Trainers = { 119, 0, "Money" }, Nonsense = { 9999, 0, "NoSuchItem" }, MugDuck = { 9999, 0, "Soon" }, GoldTitle = { 9999, 0, "PassOnly" }, TooDeep = { 9999, 0, "Locked" }, Overtime = { 399, 0, "Money" }, Soles = { 9999, 1, "Changed" },
		} :: { [string]: { any } } do
			local p = profile({ xp = 1e6 })
			eq(Shop.buy(p, case[1], id, case[2]), case[3]); eq(p.spent, 0); eq(next(p.owned), nil); eq(next(p.supplies), nil)
		end
		eq(Shop.buy(profile(), 99999, "Overtime", 0), "Level"); eq(Shop.buy(profile(), 99999, "TooDeep", 0), "Level")
		for _, id in { 5, {}, false, 0 / 0 } :: { any } do
			eq(Shop.buy(profile(), 9999, id, 0), "NoSuchItem")
		end
		for _, have in { "0", {}, 0 / 0, 0.5 } :: { any } do
			eq(Shop.buy(profile(), 9999, "Trainers", have), "Changed")
		end
	end)
	test("a record opens what was locked", function()
		eq(Shop.buy(profile({ stats = { depth = 10 }, xp = 1e6 }), 5000, "TooDeep", 0), nil)
	end)
	test("the last level and a full shelf end the shopping", function()
		eq(Shop.buy(profile({ owned = { Pocket = 1 } }), 99999, "Pocket", 1), "Owned")
		eq(Shop.buy(profile({ supplies = { Biscuit = Shop.Stack } }), 99999, "Biscuit", Shop.Stack), "Full")
	end)
	test("two items come along, chosen in the inventory and never by buying", function()
		local p = profile()
		for _, id in { "EnergyBar", "Batteries", "Biscuit", "WakeCall" } do
			eq(Shop.buy(p, 9999, id, 0), nil)
		end
		eq(next(p.kit), nil); eq(Shop.setItem(p, 1, "Biscuit"), nil); eq(Shop.setItem(p, 2, "WakeCall"), nil)
		eq(Shop.setItem(p, 1, "WakeCall"), nil); eq(p.kit["1"], "WakeCall"); eq(p.kit["2"], "Biscuit") -- never twice: they swap
		eq(Shop.setItem(p, 2, false), nil); eq(p.kit["2"], nil); eq(Shop.setItem(p, 2, "WakeCall"), nil); eq(p.kit["1"], nil)
		eq(Shop.setItem(p, 1, "Doughnuts"), "NotYours"); eq(Shop.setItem(p, 1, "Trainers"), "NoSuchItem")
		for _, slot in { 0, 3, 1.5, "1", {}, 0 / 0 } :: { any } do
			eq(Shop.setItem(p, slot, "Biscuit"), "NoSuchItem")
		end
		eq(Shop.setItem(p, 1, {}), "NoSuchItem"); eq(Shop.setItem(p, 1, nil), "NoSuchItem")
	end)
	test("an old bag becomes the two slots, once", function()
		local p = profile({ supplies = { Biscuit = 1, Batteries = 3, EnergyBar = 1 }, bag = { Biscuit = true, Batteries = true, EnergyBar = true, WakeCall = true } })
		eq(p.kit["1"], "EnergyBar"); eq(p.kit["2"], "Batteries"); eq(p.kit["3"], nil)
		p.kit = {}
		eq(next(Shop.fill(p).kit), nil); eq(type(Shop.fill({ kit = 5, skills = "x" }).kit), "table"); eq(type(Shop.fill({ kit = 5, skills = "x" }).skills), "table")
	end)
	test("the bag is packed once per run, whatever is asked", function()
		local p = profile({ supplies = { Biscuit = 1, Batteries = 3 }, kit = { ["1"] = "Biscuit", ["2"] = "Batteries" } })
		Shop.pack(p, "one", NONE)
		eq(p.supplies.Biscuit, nil); eq(p.supplies.Batteries, 2)
		eq(Shop.use(p, "one", "Biscuit"), true); eq(Shop.use(p, "one", "Biscuit"), false)
		Shop.pack(p, "one", NONE)
		eq(p.supplies.Batteries, 2); eq(p.pack.items.Biscuit, 0); eq(Shop.use(p, "other", "Batteries"), false)
		Shop.pack(p, "two", NONE)
		eq(p.supplies.Batteries, 1); eq(p.pack.items.Biscuit, nil)
	end)
	test("a packed lunch does not eat the biscuits at home", function()
		local p = profile({ supplies = { Biscuit = 2 }, kit = { ["1"] = "Biscuit" } })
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
	test("keys: no two start alike, none belongs to Roblox, and nonsense is refused", function()
		local at, count = {}, 0
		for _, setting in Settings.List do
			if setting.kind == "Key" then
				count += 1
				assert(not at[setting.default], `{setting.id} and {at[setting.default]} start with the same key`)
				at[setting.default] = setting.id
			end
		end
		eq(count, 20)
		local buttons, choices = {}, 0
		for _, setting in Settings.List do
			if setting.kind == "Pad" then
				assert(not buttons[setting.default], setting.id)
				buttons[setting.default] = setting.id
				eq(Settings.clean(setting.id, "ButtonA"), nil); eq(Settings.clean(setting.id, "E"), nil); eq(Settings.clean(setting.id, "ButtonR2"), "ButtonR2")
			end
		end
		for name in Settings.Buttons do
			choices += 1
			assert(buttons[name], name .. " does nothing, so nobody could give it back")
		end
		eq(choices, 13)
		for _, bad in { "W", "Space", "I", "Slash", "Escape", "Tab", "F9", "ButtonA", "e", "", 5, true, {} } :: { any } do
			eq(Settings.clean("KeyUse", bad), nil)
		end
		eq(Settings.clean("KeyUse", "V"), "V"); eq(Settings.all({ KeyUse = "V", KeyDrop = "Space" }).KeyUse, "V"); eq(Settings.all({ KeyDrop = "Space" }).KeyDrop, "G")
		local all = Settings.all({ KeyUse = "V" })
		local function read(id: string): any
			return all[id]
		end
		eq(Settings.holder(read, "V"), "KeyUse"); eq(Settings.holder(read, "E"), nil); eq(Settings.holder(read, "G"), "KeyDrop"); eq(Settings.holder(read, "High"), nil)
	end)
	test("thumb buttons: a place on the screen, a size a thumb can hit, and no nonsense", function()
		eq(Settings.clean("SpotSprint", ""), ""); eq(Settings.clean("SpotSprint", "850,420,100"), "850,420,100"); eq(Settings.clean("SpotSprint", "5000,0,999"), "1000,0,160"); eq(Settings.clean("SpotSprint", "1,2,3"), "1,2,70")
		for _, bad in { "x", "1,2", "-1,2,100", "1.5,2,100", "1,2,100,4", " 1,2,100", string.rep("9", 400) .. ",1,100", 5, {}, true } :: { any } do
			eq(Settings.clean("SpotSprint", bad), nil)
		end
		eq(Settings.spot(""), nil); eq(Settings.all({ SpotDrop = "100,900,120" }).SpotDrop, "100,900,120")
		assert(#Settings.List <= 80, "the server takes 80 changes at once, and RESET ALL sends them all")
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
	local MODULES = { "Vault", "Bank", "Records", "Profile", "Boards", "Ending", "PassDesk", "GiftDesk", "Perks" }
	-- A server. shared: another one that looks at the same data stores.
	local function server(shared: any?): any
		local here = theatre(false)
		if shared then
			here.stores, here.bus = shared.stores, shared.bus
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
	test("an item or an ability opens its card in the index, once, and older ones are caught up on", function()
		local here = server()
		rich(here, 1, 5000)
		local first = 0
		here.play(function()
			local _, level = here.Profile.buy(1, "BubbleWrap", 0, "t0")
			eq(level.index.GBubbleWrap, nil) -- refused, so nothing is written
			here.stores.Profiles = { User_1 = { xp = 3000 } }
			local why, now = here.Profile.buy(1, "BubbleWrap", 0, "t1")
			eq(why, nil); eq(now.index.GBubbleWrap[1], 1); eq(table.find(now.fresh.entries, "GBubbleWrap") ~= nil, true)
			first = now.extra
			why, now = here.Profile.buy(1, "BubbleWrap", 0, "t1")
			eq(now.index.GBubbleWrap[1], 1); eq(now.extra, first) -- the same press again
			now = here.Profile.welcome(1, {}, now)
			eq(now.index.GBubbleWrap[1], 1); eq(now.extra, first)
			here.Profile.finish(1, "r2", { depth = 1, contracts = 1, objectives = 1, value = 0, won = true, career = { n = {}, xp = 0, won = 1, lost = 0, places = {}, index = { GBubbleWrap = { 3, 0 } }, home = 0 } })
			now = here.Profile.read(1)
			eq(now.index.GBubbleWrap[1], 4) -- owned, and used three times
		end)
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
		for _, args in { { 5 }, { "Grant", "Pocket" }, { "Buy" }, { "Buy", {}, {} }, { "Wear", "Trail", "TrailSun" }, { "Item", 1, "Biscuit" }, { "Pass", {} } } :: { { any } } do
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
		here.stores.Profiles = { User_1 = { xp = 1e6 } } -- trails ask for a level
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
		eq(ann:GetAttribute("Item1"), "EnergyBar"); eq(ann:GetAttribute("ItemLeft1"), 1); eq(ann:GetAttribute("Item2"), "Biscuit"); eq(ann:GetAttribute("ItemLeft2"), 1)
		ann.Character.Humanoid.Health = 20
		eq(ann.Character.Humanoid.Health, 65); eq(ann:GetAttribute("BagBiscuit"), nil); eq(ann:GetAttribute("ItemLeft2"), 0)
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
		flown.career = { ["1"] = { xp = 400, won = 4, lost = 0, n = {}, index = {}, home = 1, places = {}, best = { k = "Trophy", v = 310, m = { "Golden" } } } }
		local summary = here.Ending.summary(flown, 120, goods, 1)
		eq(here.Ending.summary(record("r0", "Failed", 1, 2), 9, nil, 1).career.won, 1)
		eq(summary.value, 150); eq(summary.depth, 4)
		here.play(function()
			eq(here.Ending.settle(1, "r1", 120, goods, summary), true); eq(here.Ending.settle(1, "r1", 120, goods, summary), false)
		end)
		here.run(2)
		local stats = saved(here, 1).stats
		eq(stats.runs, 1); eq(stats.contracts, 4); eq(stats.wins, 1); eq(stats.bestRun, 150)
		eq(here.stores.Players.User_1.coins, 120); eq(here.stores.Players.User_1.stash[1].m[1], "Golden")
		eq(here.stores.TopDepth.User_1, 4); eq(here.stores.TopMoney.User_1, 120 + saved(here, 1).extra); eq(here.stores.TopContracts.User_1, 4)
		eq(stats.bestFind, 310); eq(here.stores.TopFind2.User_1, 310); eq(here.stores.TopFind, nil)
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
		local mine = { stats = stats }
		here.budget = 0
		here.play(function()
			eq(next(here.Boards.post(1, mine, 900, {})), nil); eq(here.Boards.refresh("Depth", 1), false)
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
		eq(here.stores.TopDepth.User_1, 6); eq(here.stores.TopMoney.User_1, 900 + saved(here, 1).extra); eq(saved(here, 1).posted.Contracts, 12)
	end)
	test("a board only goes up, and what is there already costs no request", function()
		local here = server()
		here.play(function()
			here.Boards.post(1, { stats = { depth = 6, contracts = 1 } }, 10, {}); here.Boards.post(1, { stats = { depth = 4, contracts = 1 } }, 10, {})
			eq(here.stores.TopDepth.User_1, 6)
			here.fail = function()
				error("nobody should ask")
			end
			eq(next(here.Boards.post(1, { stats = { depth = 6, contracts = 1 } }, 10, { Depth = 6, Contracts = 1, Money = 10 })), nil)
		end)
	end)
	test("the money board shows what somebody owns now, up and down", function()
		local here = lobby()
		rich(here, 1, 500)
		here.stores.TopMoney = { User_1 = 500, User_2 = 450 }
		here.stores.Profiles = { User_1 = { stats = {}, posted = { Money = 500 } } }
		coroutine.wrap(here.BoardService.Start)()
		local ann = here.join(1, "Ann")
		here.run(10)
		eq(here.board(ann, "Money", "Global").rows[1].id, 1)
		eq(here.shop(ann, "Buy", "Trainers", 0).ok, true)
		here.run(20)
		eq(here.stores.TopMoney.User_1, 380); eq(saved(here, 1).posted.Money, 380)
		local answer = here.board(ann, "Money", "Global")
		eq(answer.me, 380); eq(answer.rows[1].id, 2); eq(answer.rows[2].id, 1); eq(answer.rows[2].score, 380)
		eq(here.shop(ann, "Buy", "Biscuit", 0).ok, true)
		here.quit(ann)
		here.run(2)
		eq(here.stores.TopMoney.User_1, 335)
		quiet(here)
	end)
	test("a run posts the money that is left after spending", function()
		local here = server()
		rich(here, 1, 500)
		here.stores.Profiles = { User_1 = { stats = {}, spent = 480 } }
		here.play(function()
			here.Ending.settle(1, "r1", 30, {}, here.Ending.summary(record("r1", "Returned", 1, 1), 30, {}, 1))
		end)
		here.run(2)
		eq(here.stores.TopMoney.User_1, 50 + saved(here, 1).extra)
	end)
	test("what lay in a stash before opens the index, but is nobody's best find", function()
		local here = lobby()
		here.stores.Players = { User_1 = { coins = 5, receipts = {}, stash = { { i = 1, k = "Mug", v = 640 }, { i = 2, k = "Mug", v = 20 } }, next = 3 } }
		local ann = here.join(1, "Ann")
		here.run(3)
		eq(saved(here, 1).stats.bestFind, 0); eq(here.stores.TopFind2 and here.stores.TopFind2.User_1, nil)
		eq(saved(here, 1).index.IMug[1], 2); eq(saved(here, 1).index.IMug[2], 640); eq(here.Perks.career(ann).index.have, 1)
		quiet(here)
	end)
	test("one board that fails does not stop the others", function()
		local here = server()
		here.fail = function(_, store)
			assert(store ~= "TopMoney", "pretend outage")
		end
		here.play(function()
			local done = here.Boards.post(1, { stats = { depth = 6, contracts = 3 } }, 10, {})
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

	-- Gifts --------------------------------------------------------------------------------------------------------------------------
	local COFFEE, LUNCH = Passes.get("CrewCoffee"), Passes.get("PackedLunch")
	local C, L = Passes.key(COFFEE), Passes.key(LUNCH)
	local function count(list: any): number
		local n = 0
		for _ in list do
			n += 1
		end
		return n
	end
	local function receipt(here: any, id: string, product: number?, giver: number?): string -- what Roblox hears back
		return here.play(function()
			return here.market.ProcessReceipt({ PurchaseId = id, PlayerId = giver or 1, ProductId = product or COFFEE.gift })
		end, 300).Name
	end
	local function closed(here: any, bought: boolean, product: number?, giver: number?)
		here.market.PromptProductPurchaseFinished:Fire(giver or 1, product or COFFEE.gift, bought)
		here.run(1)
	end
	local function event(here: any, player: any, what: string): any -- the newest news of this kind since the last look
		local found
		for _, letter in here.post(player, "News") do
			if letter[1] == what then
				found = letter[2]
			end
		end
		return found
	end
	local function pair(): (any, any, any)
		local here = lobby()
		here.stores.Profiles = {}
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.run(2)
		here.post(ann, "News"); here.post(bob, "News")
		return here, ann, bob
	end
	local function credited(here: any, userId: number, key: string): number
		return saved(here, userId).credits[key] or 0
	end

	test("every pass has its own gift product, and every gift reason has words", function()
		local seen = {}
		for _, pass in Passes.List do
			assert(pass.gift > 0 and not seen[pass.gift] and pass.gift ~= pass.number, pass.id)
			seen[pass.gift] = true
			eq(Passes.byGift(pass.gift), pass); eq(tonumber(Passes.key(pass)), pass.number)
		end
		eq(Passes.byGift(0), nil); eq(Passes.byGift({}), nil)
		for _, reason in { "GiftSelf", "GiftHas", "GiftNobody", "GiftAsk", "GiftBusy", "GiftShut", "GiftName", "GiftWait", "GiftMaybe" } do
			assert(OfficeText.Reasons[reason], reason)
		end
	end)
	test("a gift to somebody here: paid, saved, counted at once, both hear of it", function()
		local here, ann, bob = pair()
		eq(here.shop(ann, "Gift", COFFEE.number, 2).ok, true); eq(here.offered, COFFEE.gift)
		eq(saved(here, 1).giving[C].to, 2) -- before anything was paid
		eq(bob:GetAttribute("PassCrewCoffee"), nil)
		eq(receipt(here, "p1"), "PurchaseGranted")
		closed(here, true)
		eq(bob:GetAttribute("PassCrewCoffee"), true); near(bob:GetAttribute("PerkRefill"), 1.2); eq(ann:GetAttribute("PassCrewCoffee"), nil)
		local card = event(here, bob, "Gift")
		eq(card.pass, COFFEE.number); eq(card.from, "Ann")
		local thanks = event(here, ann, "Gifted")
		eq(thanks.pass, COFFEE.number); eq(thanks.to, "Bob")
		eq(saved(here, 1).orders.p1.state, "sent"); eq(saved(here, 1).orders.p1.to, nil); eq(saved(here, 1).giving[C], nil)
		eq(saved(here, 2).gifts[C].seen, true); eq(saved(here, 2).gifts[C].from, nil); eq(saved(here, 2).held[C], nil)
		eq(here.shop(bob, "Pass", "CrewCoffee").reason, "Has"); eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "GiftHas")
		eq(here.shop(bob, "Open").view.passes.CrewCoffee, true)
		here.run(700)
		eq(bob:GetAttribute("PassCrewCoffee"), true) -- Roblox knows of no pass, and it stays all the same
		here.quit(bob)
		bob = here.join(2, "Bob")
		here.run(3)
		eq(bob:GetAttribute("PassCrewCoffee"), true); eq(event(here, bob, "Gift"), nil)
		quiet(here)
	end)
	test("nobody gives to themselves, or what somebody has already, and nothing is offered", function()
		local here, ann, bob = pair()
		eq(here.shop(ann, "Gift", COFFEE.number, 1).reason, "GiftSelf"); eq(here.shop(ann, "GiftFind", "ann").reason, "GiftSelf"); eq(here.shop(ann, "GiftFind", "1").reason, "GiftSelf")
		here.passes[`2/{COFFEE.number}`], here.passes[`7/{COFFEE.number}`] = true, true
		here.stores.Profiles.User_8 = { gifts = { [C] = { ticket = "x", at = 1, seen = true } } }
		for _, id in { 2, 7, 8 } do
			eq(here.shop(ann, "Gift", COFFEE.number, id).reason, "GiftHas")
		end
		here.run(70)
		local list = here.shop(ann, "GiftList").people
		eq(#list, 1); eq(list[1].id, 2); eq(list[1].name, "Bob"); eq(list[1].has[C], true); eq(list[1].has[L], nil)
		for _, id in { "7", "8" } do
			local person = here.shop(ann, "GiftFind", id).person
			eq(person.has[C], true); eq(person.has[L], nil)
		end
		eq(here.offered, nil); eq(bob.Parent ~= nil, true); quiet(here)
	end)
	test("somebody is found by name, @name and number, and the names come from Roblox", function()
		local here, ann = pair()
		here.accounts.some_one = 50
		for _, text in { "some_one", "@Some_One", "  SOME_ONE ", "50" } do
			local answer = here.shop(ann, "GiftFind", text)
			eq(answer.ok, true); eq(answer.person.id, 50); eq(answer.person.name, "User_50"); eq(answer.person.display, "Player 50"); eq(count(answer.person.has), 0)
		end
		local near_ = here.shop(ann, "GiftFind", "@bob")
		eq(near_.person.id, 2); eq(near_.person.display, "Bob")
		quiet(here)
	end)
	test("an unknown name, an outage and nonsense are three different answers", function()
		local here, ann = pair()
		here.nobody[999] = true
		eq(here.shop(ann, "GiftFind", "nobody_here").reason, "GiftNobody"); eq(here.shop(ann, "GiftFind", "999").reason, "GiftNobody")
		here.down.Names = true
		eq(here.shop(ann, "GiftFind", "nobody_here").reason, "GiftAsk"); eq(here.shop(ann, "GiftFind", "50").reason, "GiftAsk")
		here.down.Names, here.down.Passes = false, true
		eq(here.shop(ann, "GiftFind", "50").reason, "GiftAsk")
		here.down.Passes = false
		for _, text in { "", "ab", "a b c", "<b>hello</b>", "0", "99999999999999999999", string.rep("a", 21), string.rep("a", 5000), 5, {}, true, "@", "na%me" } :: { any } do
			here.run(61)
			eq(here.shop(ann, "GiftFind", text).reason, "GiftName")
		end
		here.run(61)
		eq(here.shop(ann, "GiftFind").reason, "GiftName")
		quiet(here)
	end)
	test("malformed gifts are refused and leave no trace", function()
		local here, ann = pair()
		here.nobody[999] = true
		for _, case in { { nil, 2, "NoSuchItem" }, { "CrewCoffee", 2, "NoSuchItem" }, { C, 2, "NoSuchItem" }, { 5, 2, "NoSuchItem" }, { {}, 2, "NoSuchItem" }, { 0 / 0, 2, "NoSuchItem" },
			{ COFFEE.gift, 2, "NoSuchItem" }, { COFFEE.number, nil, "GiftNobody" }, { COFFEE.number, "2", "GiftNobody" }, { COFFEE.number, 2.5, "GiftNobody" }, { COFFEE.number, 0 / 0, "GiftNobody" },
			{ COFFEE.number, math.huge, "GiftNobody" }, { COFFEE.number, -5, "GiftNobody" }, { COFFEE.number, 0, "GiftNobody" }, { COFFEE.number, {}, "GiftNobody" }, { COFFEE.number, 999, "GiftNobody" } } :: { { any } } do
			here.run(7)
			eq(here.shop(ann, "Gift", case[1], case[2]).reason, case[3])
		end
		eq(here.offered, nil); eq(here.stores.Profiles.User_999, nil); eq(here.stores.Profiles.User_2, nil); eq(here.stores.Profiles.User_1, nil)
		quiet(here)
	end)
	test("when Roblox does not say who has what, nothing is offered", function()
		local here, ann = pair()
		here.down.Passes = true
		eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "GiftAsk"); eq(here.shop(ann, "Gift", COFFEE.number, 50).reason, "GiftAsk")
		here.down.Passes, here.down.Names = false, true
		eq(here.shop(ann, "Gift", COFFEE.number, 50).reason, "GiftAsk")
		here.down.Names, here.down.Sale = false, true
		here.run(60)
		eq(here.shop(ann, "Gift", COFFEE.number, 50).reason, "GiftAsk")
		here.down.Sale = false
		here.fail = function(what, store)
			assert(what ~= "Update" or store ~= "Profiles", "pretend outage")
		end
		eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "Failed")
		eq(here.offered, nil)
		here.fail, here.down.Prompt = nil, true
		eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "Failed"); eq(saved(here, 1).giving[C], nil); eq(saved(here, 2).held[C], nil)
		here.down.Prompt = false
		eq(here.shop(ann, "Gift", COFFEE.number, 2).ok, true); quiet(here)
	end)
	test("a gift that is off sale is refused, and noticed again within a minute when it opens", function()
		local here, ann = pair()
		here.shut[COFFEE.gift] = true
		eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "GiftShut"); eq(here.offered, nil)
		here.shut[COFFEE.gift] = nil
		here.run(60)
		eq(here.shop(ann, "Gift", COFFEE.number, 2).ok, true); eq(here.offered, COFFEE.gift)
		quiet(here)
	end)
	test("a cancelled window leaves nothing behind, and a receipt after a made-up no is a credit", function()
		local here, ann = pair()
		here.shop(ann, "Gift", COFFEE.number, 2)
		eq(here.shop(ann, "Gift", LUNCH.number, 2).reason, "Busy") -- one window at a time
		closed(here, false)
		eq(saved(here, 1).giving[C], nil); eq(saved(here, 2).held[C], nil); eq(count(saved(here, 1).orders), 0)
		eq(receipt(here, "p1"), "PurchaseGranted")
		eq(credited(here, 1, C), 1); eq(event(here, ann, "GiftKept").pass, COFFEE.number); eq(here.shop(ann, "Open").view.credits[C], 1)
		quiet(here)
	end)
	test("the same receipt twice gives once, also on two servers at the same moment", function()
		local here, ann, bob = pair()
		here.shop(ann, "Gift", COFFEE.number, 2)
		eq(receipt(here, "p1"), "PurchaseGranted"); eq(receipt(here, "p1"), "PurchaseGranted")
		eq(credited(here, 1, C), 0); eq(count(saved(here, 1).orders), 1)
		here.shop(ann, "Gift", LUNCH.number, 2)
		local other = server(here)
		other.Perks.start("Run")
		local answers = {}
		for index, place in { here, other } do
			coroutine.wrap(function()
				answers[index] = place.market.ProcessReceipt({ PurchaseId = "p2", PlayerId = 1, ProductId = LUNCH.gift }).Name
			end)()
		end
		for _ = 1, 200 do
			here.run(0.01); other.run(0.01)
		end
		eq(answers[1], "PurchaseGranted"); eq(answers[2], "PurchaseGranted")
		eq(saved(here, 1).orders.p2.state, "sent"); eq(credited(here, 1, L), 0); eq(saved(here, 2).gifts[L].ticket, "p2")
		eq(bob:GetAttribute("PassPackedLunch"), true); quiet(here); quiet(other)
	end)
	for steps = 0, 3 do
		for _, resent in { true, false } do -- without the receipt the open order alone has to be enough, once there is one
			if resent or steps > 0 then
				test(`a server that dies after {steps} of the 3 saves loses nothing (receipt again: {resent})`, function()
					local here, ann = pair()
					here.shop(ann, "Gift", COFFEE.number, 50)
					local writes, dead = 0, steps == 0
					here.after = function(store)
						writes += if store == "Profiles" then 1 else 0
						if writes >= steps then
							dead = true
							error("the server is gone")
						end
					end
					here.fail = function()
						assert(not dead, "the server is gone")
					end
					local answer
					coroutine.wrap(function()
						answer = here.market.ProcessReceipt({ PurchaseId = "p1", PlayerId = 1, ProductId = COFFEE.gift })
					end)()
					here.run(5) -- and never again
					eq(answer, nil); eq(writes, steps)
					local other = server(here)
					other.Perks.start(if steps % 2 == 0 then "Lobby" else "Run")
					other.join(1, "Ann")
					if resent then
						eq(receipt(other, "p1"), "PurchaseGranted")
					end
					other.run(5)
					eq(saved(here, 1).orders.p1.state, "sent"); eq(saved(here, 1).orders.p1.to, nil); eq(credited(here, 1, C), 0)
					eq(saved(here, 50).gifts[C].ticket, "p1")
					quiet(other)
				end)
			end
		end
	end
	test("an outage after paying is answered with not yet, and the gift arrives later without the giver", function()
		local here, ann = pair()
		here.shop(ann, "Gift", COFFEE.number, 50)
		here.down.Passes = true
		eq(receipt(here, "p1"), "NotProcessedYet"); eq(saved(here, 1).orders.p1.state, "open"); eq(saved(here, 1).orders.p1.to, 50)
		here.quit(ann)
		here.down.Passes = false
		here.run(130)
		eq(saved(here, 1).orders.p1.state, "sent"); eq(saved(here, 50).gifts[C].ticket, "p1"); eq(receipt(here, "p1"), "PurchaseGranted")
		quiet(here)
	end)
	test("answers that get lost on the way neither repeat nor lose anything", function()
		local here, ann = pair()
		here.shop(ann, "Gift", COFFEE.number, 50)
		local last
		here.after = function(store, key) -- every save works, and every second one is not confirmed
			last = not last
			assert(store ~= "Profiles" or not last, "the answer got lost")
		end
		eq(receipt(here, "p1"), "PurchaseGranted")
		here.after = nil
		eq(credited(here, 1, C), 0); eq(count(saved(here, 1).orders), 1); eq(saved(here, 50).gifts[C].ticket, "p1"); eq(count(saved(here, 50).turned), 0)
	end)
	test("the receiver got it meanwhile: a credit, which goes to somebody else for free, once", function()
		local here, ann, bob = pair()
		here.shop(ann, "Gift", COFFEE.number, 2)
		here.passes[`2/{COFFEE.number}`] = true
		eq(receipt(here, "p1"), "PurchaseGranted"); eq(receipt(here, "p1"), "PurchaseGranted")
		eq(credited(here, 1, C), 1); eq(saved(here, 2).gifts[C], nil); eq(event(here, ann, "GiftKept").pass, COFFEE.number); eq(event(here, bob, "Gift"), nil)
		here.offered = nil
		here.shut[COFFEE.gift] = true -- a credit is paid already
		eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "GiftHas"); eq(credited(here, 1, C), 1)
		local cid = here.join(3, "Cid")
		here.run(2)
		local answer = here.shop(ann, "Gift", COFFEE.number, 3)
		eq(answer.ok, true); eq(answer.view.credits[C], nil); eq(here.offered, nil)
		here.run(1)
		eq(cid:GetAttribute("PassCrewCoffee"), true); eq(event(here, ann, "Gifted").to, "Cid"); eq(event(here, cid, "Gift").from, "Ann")
		here.run(60)
		eq(here.shop(ann, "Gift", COFFEE.number, 50).reason, "GiftShut"); eq(saved(here, 50), nil)
		quiet(here)
	end)
	test("a credit whose sending stops halfway is on its way, and one that is not taken comes back", function()
		local here, ann = pair()
		here.stores.Profiles.User_1 = { credits = { [C] = 2 } }
		here.fail = function(what, _, key)
			assert(what ~= "Update" or key ~= "User_50" or not (saved(here, 1).orders and next(saved(here, 1).orders)), "pretend outage")
		end
		local answer = here.shop(ann, "Gift", COFFEE.number, 50)
		eq(answer.ok, true); eq(answer.view.credits[C], 1); eq(saved(here, 50).gifts and saved(here, 50).gifts[C], nil)
		here.passes[`50/{COFFEE.number}`] = true -- bought in the meantime
		here.fail = nil
		here.run(70)
		eq(credited(here, 1, C), 2); eq(saved(here, 50).gifts[C], nil); eq(count(saved(here, 1).orders), 1)
		quiet(here)
	end)
	test("two givers at once: the second waits a minute, and if both pay, one keeps a credit", function()
		local here, ann, bob = pair()
		local other = server(here)
		other.Perks.start("Lobby")
		here.shop(ann, "Gift", COFFEE.number, 50)
		eq(here.shop(bob, "Gift", COFFEE.number, 50).reason, "GiftBusy"); eq(here.shop(bob, "Gift", LUNCH.number, 50).ok, true)
		closed(here, false, LUNCH.gift, 2)
		here.run(61)
		eq(here.shop(bob, "Gift", COFFEE.number, 50).ok, true)
		eq(receipt(here, "p2", nil, 2), "PurchaseGranted"); eq(receipt(here, "p1", nil, 1), "PurchaseGranted")
		eq(saved(here, 50).gifts[C].ticket, "p2"); eq(credited(here, 1, C), 1); eq(credited(here, 2, C), 0)
		quiet(here); quiet(other)
	end)
	test("a server that decided differently about the same receipt changes nothing any more", function()
		local here = server()
		here.play(function()
			local P = here.Profile
			P.wish(1, C, 2); P.claim(1, "p1", C)
			eq((P.receive(2, "p1", C, 1, nil)), nil)
			eq((P.receive(2, "p1", C, 1, true)), false); eq((P.receive(2, "p1", C, 1, false)), false) -- refused once is refused for good
			eq((P.close(1, "p1", false)), true); eq((P.close(1, "p1", false)), false); eq((P.close(1, "p1", true)), false)
			P.wish(1, C, 3); P.claim(1, "p2", C)
			eq((P.receive(3, "p2", C, 1, false)), true); eq((P.receive(3, "p2", C, 1, true)), true)
		end)
		eq(credited(here, 1, C), 1); eq(saved(here, 2).gifts[C], nil); eq(saved(here, 3).gifts[C].ticket, "p2")
	end)
	test("an unknown product is not granted, an old wish and a receipt without one become credits", function()
		local here, ann = pair()
		eq(receipt(here, "x", 12345), "NotProcessedYet"); eq(saved(here, 1), nil)
		eq(receipt(here, "store"), "PurchaseGranted"); eq(credited(here, 1, C), 1) -- bought on the store page of the game
		here.shop(ann, "Gift", LUNCH.number, 2)
		here.run(3700)
		eq(receipt(here, "late", LUNCH.gift), "PurchaseGranted"); eq(credited(here, 1, L), 1); eq(saved(here, 2).gifts[L], nil)
		quiet(here)
	end)
	test("fifty finished gifts are remembered, open ones always", function()
		local here = server()
		here.stores.Profiles = { User_1 = { orders = { old = { pass = C, to = 5, state = "open", at = 1 } } } }
		here.play(function()
			for index = 1, 60 do
				here.Profile.claim(1, `p{index}`, C)
				here.run(1)
			end
		end)
		local orders = saved(here, 1).orders
		eq(count(orders), 51); eq(orders.old.to, 5); eq(orders.p10, nil); eq(orders.p60.state, "credit"); eq(credited(here, 1, C), 60)
	end)
	test("a receiver in another server hears of it, in a run without a card, which waits for the lobby", function()
		local here, ann = pair()
		here.stores.Profiles.User_9 = { supplies = { Biscuit = 1 } }
		local run = server(here)
		run.Perks.start("Run")
		local eve, mate = run.join(9, "Eve"), run.join(10, "Fay")
		run.play(function()
			run.Perks.pack(eve, "r1"); run.Perks.pack(mate, "r1")
		end)
		run.post(eve, "News")
		for index, pass in { COFFEE, LUNCH } do
			eq(here.shop(ann, "Gift", pass.number, 9).ok, true); eq(receipt(here, `p{index}`, pass.gift), "PurchaseGranted")
			here.run(1); run.run(2)
		end
		eq(eve:GetAttribute("PassCrewCoffee"), true); near(eve:GetAttribute("PerkRefill"), 1.2); near(mate:GetAttribute("PerkRefill"), 1.2)
		eq(eve:GetAttribute("BagBiscuit"), 1); eq(mate:GetAttribute("BagBiscuit"), nil); eq(saved(here, 9).supplies.Biscuit, 1)
		eve.Character.Humanoid.Health = 20
		run.run(3)
		eq(eve:GetAttribute("BagBiscuit"), nil); eq(event(run, eve, "Gift"), nil); eq(saved(here, 9).gifts[C].seen, false)
		run.play(function()
			run.Profile.pack(9, "r1", {}) -- asked again: no second lunch
		end)
		eq(saved(here, 9).pack.items.Biscuit, 0)
		here.down.Mail, run.down.Mail = true, true
		local home = here.join(9, "Eve")
		here.run(3)
		local cards = 0
		for _, letter in here.post(home, "News") do
			if letter[1] == "Gift" then
				eq(letter[2].from, "Ann")
				cards += 1
			end
		end
		eq(cards, 2)
		quiet(here); quiet(run)
	end)
	test("lost messages do not matter: the gift is there at the next visit", function()
		local here, ann = pair()
		here.down.Mail = true
		here.shop(ann, "Gift", COFFEE.number, 50)
		eq(receipt(here, "p1"), "PurchaseGranted")
		here.quit(ann)
		local guest = here.join(50, "Zoe")
		here.run(3)
		eq(guest:GetAttribute("PassCrewCoffee"), true); eq(event(here, guest, "Gift").from, "Player 1")
		quiet(here)
	end)
	test("a gift counts in the pack of a run, whoever asks", function()
		local p = profile({ gifts = { [L] = { ticket = "x", at = 1, seen = true } } })
		eq(Shop.pack(p, "one", NONE).items.Biscuit, 1); eq(Shop.use(p, "one", "Biscuit"), true); eq(Shop.pack(p, "one", NONE).items.Biscuit, 0); eq(Shop.pack(p, "two", NONE).items.Biscuit, 1)
	end)
	test("profiles without the new tables, with broken ones, and old code all get along", function()
		for _, old in { {}, { giving = 5, orders = { a = 1 }, credits = "x", gifts = { 3 }, held = false, turned = 1 } } :: { any } do
			local p = profile(old)
			for _, key in { "giving", "orders", "credits", "gifts", "held", "turned" } do
				eq(type(p[key]), "table"); eq(next(p[key]), nil)
			end
		end
		local old = { gifts = { [C] = { ticket = "x", at = 1, seen = false } } }
		local p = profile(old)
		p.gifts[C].seen = true
		eq(old.gifts[C].seen, false)
		local here, ann = pair()
		here.stores.Profiles.User_1 = { v = 1, rev = 7, spent = 20, owned = { Soles = 1 }, tomorrow = { new = true } }
		eq(here.shop(ann, "Gift", COFFEE.number, 2).ok, true); receipt(here, "p1")
		local now = saved(here, 1)
		eq(now.spent, 20); eq(now.owned.Soles, 1); eq(now.tomorrow.new, true); eq(now.orders.p1.state, "sent")
	end)
	test("looking for people and giving have their own limits", function()
		local here, ann = pair()
		local free, busy = 0, 0
		for _ = 1, 9 do
			here.run(1)
			local reason = here.shop(ann, "GiftFind", "50").reason
			free += if reason == nil then 1 else 0
			busy += if reason == "Busy" then 1 else 0
		end
		eq(free, 6); eq(busy, 3)
		local held = 0
		for _ = 1, 14 do
			here.run(1)
			held += if here.shop(ann, "Gift", COFFEE.number, 1).reason == "Busy" then 1 else 0
		end
		eq(held, 4)
		here.run(61)
		eq(here.shop(ann, "GiftFind", "50").ok, true); eq(here.shop(ann, "Gift", COFFEE.number, 2).ok, true)
	end)
	test("in Studio a gift is a stand-in: nothing is offered, also while it is off sale", function()
		local here = theatre(true)
		for _, name in MODULES do
			here[name] = here.load(`src/common/server/{name}.luau`)
		end
		local desk = here.load("src/lobby/server/Services/ShopService.luau")
		desk.Init(); desk.Start()
		local ann, bob = here.join(-1, "Player1"), here.join(-2, "Player2")
		here.run(2)
		here.shut[COFFEE.gift], here.down.Passes = true, true
		eq(here.play(function()
			return here.Perks.office().Shop.OnServerInvoke(ann, "Gift", COFFEE.number, -2)
		end).ok, true)
		here.run(2)
		eq(bob:GetAttribute("PassCrewCoffee"), true); eq(event(here, bob, "Gift").from, "Player1"); eq(here.offered, nil)
		assert(string.find(table.concat(here.warned, "\n"), "STAND-IN", 1, true))
		quiet(here)
	end)
	test("all five passes: bought in the middle of a visit, they work at once here and later on a run", function()
		for _, pass in Passes.List do
			local here, ann = pair()
			eq(here.shop(ann, "Pass", pass.id).ok, true); eq(here.prompted, pass.number)
			here.passes[`1/{pass.number}`] = true
			here.market.PromptGamePassPurchaseFinished:Fire(ann, pass.number, true)
			here.run(1)
			eq(ann:GetAttribute("Pass" .. pass.id), true); eq(event(here, ann, "Pass"), pass.id)
			local run = server(here)
			run.passes = here.passes
			run.Perks.start("Run")
			local there, mate = run.join(1, "Ann"), run.join(2, "Bob")
			run.play(function()
				run.Perks.pack(there, "r"); run.Perks.pack(mate, "r")
			end)
			eq(there:GetAttribute("Pass" .. pass.id), true)
			if pass.perk then
				near(mate:GetAttribute(pass.perk), Shop.Perks[pass.perk].base + pass.by); near(ann:GetAttribute(pass.perk), Shop.Perks[pass.perk].base + pass.by)
			elseif pass.supply then
				eq(there:GetAttribute("Bag" .. pass.supply), 1); eq(mate:GetAttribute("Bag" .. pass.supply), nil)
			else
				eq(here.shop(ann, "Wear", "Title", "GoldTitle").ok, true); eq(here.shop(ann, "Wear", "Glow", "GlowGold").ok, true); eq(ann:GetAttribute("EquipTitle"), "GoldTitle")
				local later = server(here)
				later.passes = here.passes
				later.Perks.start("Run")
				eq(later.join(1, "Ann") ~= nil, true)
				later.run(2)
				eq(later.Perks.office():GetAttribute("CabinGlow"), "GlowGold")
			end
			quiet(here); quiet(run)
		end
	end)
	test("a pass bought elsewhere during a run is seen within a minute, and brings its lunch", function()
		local run = server()
		run.Perks.start("Run")
		local ann = run.join(1, "Ann")
		run.play(function()
			run.Perks.pack(ann, "r")
		end)
		eq(ann:GetAttribute("BagBiscuit"), nil)
		run.passes[`1/{LUNCH.number}`], run.passes[`1/{COFFEE.number}`] = true, true
		run.run(65)
		eq(ann:GetAttribute("BagBiscuit"), 1); near(ann:GetAttribute("PerkRefill"), 1.2)
		quiet(run)
	end)
	test("nobody can buy a pass before their gifts are known", function()
		local here = lobby()
		here.stores.Profiles = { User_1 = { gifts = { [C] = { ticket = "x", at = 1, seen = true } } } }
		here.fail = function()
			error("pretend outage")
		end
		local ann = here.join(1, "Ann")
		here.run(3)
		eq(here.shop(ann, "Pass", "CrewCoffee").reason, "Failed"); eq(here.prompted, nil)
		here.fail = nil
		here.run(30)
		eq(here.shop(ann, "Pass", "CrewCoffee").reason, "Has")
	end)

	-- Found by the review of 1 January 2027
	test("nobody pays twice for one person while the first gift is still on its way", function()
		local here, ann = pair()
		here.shop(ann, "Gift", COFFEE.number, 50)
		local down = true
		here.fail = function(what, _, key)
			assert(not down or what ~= "Update" or key ~= "User_50", "pretend outage")
		end
		coroutine.wrap(function()
			here.market.ProcessReceipt({ PurchaseId = "p1", PlayerId = 1, ProductId = COFFEE.gift })
		end)()
		here.run(16) -- claimed, and the first try at the receiver has failed
		eq(saved(here, 1).orders.p1.state, "open")
		down, here.offered = false, nil
		eq(here.shop(ann, "Gift", COFFEE.number, 50).reason, "Busy"); eq(here.offered, nil)
		eq(here.shop(ann, "Gift", COFFEE.number, 2).ok, true) -- somebody else is another gift
		here.run(130)
		eq(saved(here, 1).orders.p1.state, "sent"); eq(saved(here, 50).gifts[C].ticket, "p1")
	end)
	test("a gift whose message got lost is seen before the same pass is sold, and no answer sells nothing", function()
		local here, _, bob = pair()
		here.stores.Profiles.User_2 = { rev = 4, gifts = { [C] = { from = 1, ticket = "x", at = 1, seen = false } } }
		eq(bob:GetAttribute("PassCrewCoffee"), nil)
		eq(here.shop(bob, "Pass", "CrewCoffee").reason, "Has"); eq(here.prompted, nil); eq(bob:GetAttribute("PassCrewCoffee"), true)
		here.fail = function(_, store)
			assert(store ~= "Profiles", "pretend outage")
		end
		eq(here.shop(bob, "Pass", "NightShift").reason, "Failed"); eq(here.prompted, nil)
	end)
	test("a wish that may be paid is not replaced by one for somebody else, also after coming back", function()
		local here, ann = pair()
		here.shop(ann, "Gift", COFFEE.number, 50)
		here.quit(ann)
		ann = here.join(1, "Ann")
		here.run(2)
		here.offered = nil
		local answer = here.shop(ann, "Gift", COFFEE.number, 60)
		eq(answer.reason, "GiftWait"); assert(OfficeText.Reasons.GiftWait); eq(here.offered, nil)
		eq(saved(here, 1).giving[C].to, 50); eq(saved(here, 60).held[C], nil)
		eq(here.shop(ann, "Gift", LUNCH.number, 60).ok, true) -- another pass has its own wish
		closed(here, false, LUNCH.gift)
		eq(receipt(here, "p1"), "PurchaseGranted"); eq(saved(here, 50).gifts[C].ticket, "p1")
		eq(here.shop(ann, "Gift", COFFEE.number, 60).ok, true)
		here.quit(ann)
		ann = here.join(1, "Ann")
		here.run(301)
		eq(here.shop(ann, "Gift", COFFEE.number, 70).ok, true); eq(saved(here, 1).giving[C].to, 70)
		quiet(here)
	end)
	test("a cancelled window only takes back its own wish", function()
		local here, ann = pair()
		here.shop(ann, "Gift", COFFEE.number, 50)
		here.stores.Profiles.User_1.giving[C].to = 60 -- another server has written since
		closed(here, false)
		eq(saved(here, 1).giving[C].to, 60)
		quiet(here)
	end)
	test("a message that comes during an outage is read again soon", function()
		local here, ann = pair()
		local run = server(here)
		run.Perks.start("Run")
		local eve = run.join(9, "Eve")
		run.run(2)
		run.fail = function()
			error("pretend outage")
		end
		here.shop(ann, "Gift", COFFEE.number, 9)
		receipt(here, "p1")
		here.run(1)
		run.run(9) -- the first try has failed
		eq(eve:GetAttribute("PassCrewCoffee"), nil)
		run.fail = nil
		run.run(20)
		eq(eve:GetAttribute("PassCrewCoffee"), true)
		quiet(run)
	end)
	test("a lost message costs a few minutes, and reading again costs little", function()
		local here, ann = pair()
		local run = server(here)
		run.Perks.start("Run")
		local eve = run.join(9, "Eve")
		run.run(61)
		here.down.Mail = true
		here.shop(ann, "Gift", COFFEE.number, 9)
		receipt(here, "p1")
		local reads, writes = 0, 0
		run.fail = function(what, store)
			reads += if what == "Get" and store == "Profiles" then 1 else 0
			writes += if what == "Update" and store == "Profiles" then 1 else 0
		end
		run.run(361)
		eq(eve:GetAttribute("PassCrewCoffee"), true); near(eve:GetAttribute("PerkRefill"), 1.2)
		run.run(1240)
		assert(reads >= 4 and reads <= 6, `{reads} reads in 27 minutes`); eq(writes, 0)
		quiet(run)
	end)
	test("one gift is one card, also when Roblox runs the change twice or its answer gets lost", function()
		local here = server()
		local first = { gifts = { [C] = { from = 1, ticket = "x", at = 1, seen = false } } }
		local change = here.Profile.Store.change
		here.Profile.Store.change = function(key, how, ids)
			return change(key, function(old)
				how(first) -- a run that Roblox throws away, because somebody else was faster
				return how(old)
			end, ids)
		end
		here.stores.Profiles = { User_2 = first }
		here.play(function()
			local list = here.Profile.unwrap(2, "a")
			eq(#list, 1); eq(list[1].from, 1); eq(#here.Profile.unwrap(2, "b"), 0)
		end)
		here.stores.Profiles.User_2 = { gifts = { [C] = { ticket = "x", at = 1, seen = true, card = "other" } } } -- the faster one has shown it
		here.play(function()
			eq(#here.Profile.unwrap(2, "c"), 0)
		end)
		here.Profile.Store.change = change
		here.stores.Profiles.User_2 = first
		local lost = false
		here.after = function()
			if not lost then
				lost = true
				error("the answer got lost")
			end
		end
		here.play(function()
			local list = here.Profile.unwrap(2, "d")
			eq(#list, 1); eq(list[1].from, 1)
		end)
		eq(saved(here, 2).gifts[C].from, nil)
	end)
	test("what has run out goes with the next save, whatever that is about", function()
		local here = server()
		local now = here.load("src/common/server/Profile.luau") and here.time()
		here.stores.Profiles = { User_1 = {
			giving = { [C] = { to = 5, at = now - 3700 }, [L] = { to = 6, at = now - 600 }, odd = { to = 7 } },
			held = { [C] = { by = 8, at = now - 100 }, [L] = { by = 9, at = now } },
		} }
		here.play(function()
			here.Profile.settings(1, { Music = 40 })
		end)
		local p = saved(here, 1)
		eq(p.giving[C], nil); eq(p.giving.odd, nil); eq(p.giving[L].to, 6); eq(p.held[C], nil); eq(p.held[L].by, 9)
	end)
	test("a credit that was saved without an answer says that it may still arrive, and it does", function()
		local here, ann = pair()
		here.stores.Profiles.User_1 = { credits = { [C] = 1 } }
		local gone = false
		here.after = function(_, key)
			if key == "User_1" then
				gone = true
				error("the answer got lost")
			end
		end
		here.fail = function(_, store)
			assert(not gone or store ~= "Profiles", "pretend outage")
		end
		local answer = here.shop(ann, "Gift", COFFEE.number, 50)
		eq(answer.ok, false); eq(answer.reason, "GiftMaybe"); assert(OfficeText.Reasons.GiftMaybe)
		here.after, here.fail = nil, nil
		here.run(70)
		eq(saved(here, 50).gifts[C] ~= nil, true); eq(credited(here, 1, C), 0); eq(here.shop(ann, "Open").view.credits[C], nil)
		quiet(here)
	end)
	test("the window may close as paid before the receipt comes", function()
		local here, ann, bob = pair()
		here.shop(ann, "Gift", COFFEE.number, 2)
		closed(here, true)
		eq(bob:GetAttribute("PassCrewCoffee"), nil); eq(saved(here, 1).giving[C].to, 2)
		eq(here.shop(ann, "Gift", COFFEE.number, 2).reason, "Busy"); eq(here.shop(ann, "Gift", LUNCH.number, 2).reason, "Busy")
		here.run(20)
		eq(receipt(here, "p1"), "PurchaseGranted")
		eq(bob:GetAttribute("PassCrewCoffee"), true); eq(credited(here, 1, C), 0); eq(here.shop(ann, "Gift", LUNCH.number, 2).ok, true)
		quiet(here)
	end)
	test("a giver may renew their own hold, and that keeps the others out for another minute", function()
		local here = server()
		here.play(function()
			local P = here.Profile
			eq(P.hold(2, C, 1), nil)
			here.run(50)
			eq(P.hold(2, C, 1), nil); eq(P.hold(2, C, 3), "GiftBusy")
			here.run(50)
			eq(P.hold(2, C, 3), "GiftBusy")
			P.release(2, C, 3); eq(P.hold(2, C, 3), "GiftBusy") -- only their own
			here.run(15)
			eq(P.hold(2, C, 3), nil)
		end)
	end)
	test("a slow search does not replace somebody who was picked meanwhile, and nothing is sent before it is clear", function()
		local here = theatre(false)
		local presses: { [string]: any } = {}
		local function thing(): any -- a screen object that accepts everything and remembers what was written
			local own: { [any]: any } = {}
			return setmetatable({}, { __index = function(_, key)
				if key == "GetPropertyChangedSignal" then
					return function()
						return { Connect = function() end }
					end
				elseif key == "Destroy" or key == "ClearAllChildren" or key == "ReleaseFocus" then
					return function() end
				elseif own[key] == nil then
					own[key] = if key == "Activated" or key == "FocusLost" then { Connect = function(self, act)
						self.act = act
					end } else thing()
				end
				return own[key]
			end, __newindex = function(_, key, value)
				own[key] = value
			end })
		end
		local function make(_: string, props: any): any
			local item = thing()
			for key, value in props do
				item[key] = value
			end
			if props.Name then
				presses[props.Name] = item
			end
			return item
		end
		local gives: { [string]: any } = {}
		here.stand("src/lobby/client/Ui.luau", { make = make })
		here.stand("src/lobby/client/Icons.luau", { sign = thing, pass = function() end })
		here.stand("src/lobby/client/Kit.luau", {
			CUT = thing(), box = thing, text = thing, marker = function()
				return thing(), thing()
			end, piece = thing, art = thing, halo = thing,
			press = function(_, words, _, _, _, _, _, _, _, act)
				local key = { key = thing(), face = thing(), base = thing(), act = act }
				key.set = function(on)
					key.on = on
				end
				if words == "" then
					gives.last = key -- the last key without words is GIVE
				end
				return key
			end,
		})
		local page = here.load("src/lobby/client/GiftPage.luau")
		local sent: any
		local view = page.new(thing(), { find = function() end, back = function() end, again = function() end, send = function(_, person)
			sent = person.id
		end })
		local give = gives.last
		local function somebody(id: number): any
			return { id = id, name = `User_{id}`, display = `Player {id}`, has = {} }
		end
		view.open("CrewCoffee")
		view.people({ somebody(1), somebody(2) }, nil)
		view.finding()
		presses.Person1.Activated.act()
		eq(view.chosen().id, 1); eq(give.on, true)
		view.found(somebody(50), nil)
		eq(view.chosen().id, 1)
		view.finding()
		eq(give.on, false)
		give.act()
		eq(sent, nil)
		view.found(somebody(50), nil)
		eq(view.chosen().id, 50); eq(give.on, true) -- without a tap the search still chooses
		give.act()
		eq(sent, 50)
		view.finding(); presses.Person2.Activated.act(); view.open("CrewCoffee"); view.finding(); view.found(somebody(60), nil)
		eq(view.chosen().id, 60)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
