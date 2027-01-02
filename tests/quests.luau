--!strict
-- Quests: the list keeps the rules Thac gave, the shop opens with them, a run counts them on the server, and every run is saved once.
return function(theatre: any, Shop: any, Gear: any, Quests: any, Ladder: any, Tally: any): string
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
	local function at(level: number, more: any?): any
		local p = Shop.fill(more)
		p.xp = Ladder.at(level)
		return p
	end

	-- The list ------------------------------------------------------------------------------------------------------------------------
	test("Common and Uncommon have a level, Rare and Epic both ways, Legendary and Mythic a quest and no level", function()
		for _, row in Gear.List do
			local item, easy = Shop.get(row.id), row.rarity == "Common" or row.rarity == "Uncommon"
			local hard = row.rarity == "Legendary" or row.rarity == "Mythic"
			eq(Quests.Rows[row.id] ~= nil, not easy)
			eq(item.quest, Quests.Rows[row.id])
			eq(item.level == nil, hard); eq(item.better == nil, hard)
			assert(#item.price == 3 and item.price[1] > 0, row.id .. " is for game money")
		end
		for _, row in Quests.List do
			assert(Gear.get(row.id), row.id .. " opens nothing")
			assert(#row.ask <= 48, row.ask .. " is too long for the card")
			assert(row.need >= 3 and (next(row.by or {}) ~= nil or row.places or row.met), row.id .. " cannot be done")
		end
	end)
	test("no quest wants friends, money, Robux or a visit every day", function()
		for _, row in Quests.List do
			for _, word in { "friend", "%$", "money", "robux", "buy", "daily", "every day", "invite" } do
				assert(not string.find(string.lower(row.ask), word), `{row.id} asks for {word}`)
			end
		end
	end)

	-- The shop ------------------------------------------------------------------------------------------------------------------------
	test("Legendary and Mythic: the quest first, then the money, at any level", function()
		for _, id in { "LunchBreak", "Promotion" } do
			local price, need = Gear.get(id).grades[1].price, Quests.Rows[id].need
			eq(Shop.buy(at(100), 1e6, id, 0), "Quest"); eq(Shop.buy(at(100, { quests = { [id] = need - 1 } }), 1e6, id, 0), "Quest")
			local p = at(1, { quests = { [id] = need } })
			eq(Shop.buy(p, price - 1, id, 0), "Money"); eq(Shop.buy(p, price, id, 0), nil); eq(p.owned[id], 1)
			eq(Shop.buy(p, 1e6, id, 1), nil); eq(Shop.buy(p, 1e6, id, 2), nil); eq(p.owned[id], 3)
		end
	end)
	test("Rare and Epic: the level or the quest, whichever comes first, and the quest opens the improvements too", function()
		local p = at(17)
		eq(Shop.buy(p, 1e6, "InflatableBoss", 0), "Level")
		p.xp = Ladder.at(18)
		eq(Shop.buy(p, 1e6, "InflatableBoss", 0), nil); eq(Shop.buy(p, 1e6, "InflatableBoss", 1), "Level")
		p = at(1, { quests = { InflatableBoss = 10 } })
		eq(Shop.buy(p, 1e6, "InflatableBoss", 0), nil); eq(Shop.buy(p, 1e6, "InflatableBoss", 1), nil); eq(p.owned.InflatableBoss, 2)
	end)
	test("what somebody owns stays theirs, and can be improved without the quest", function()
		local p = at(1, { owned = { LunchBreak = 1 }, skills = { ["1"] = "LunchBreak" } })
		eq(Shop.loadout(p).Skill1.id, "LunchBreak"); eq(Shop.buy(p, 1e6, "LunchBreak", 1), nil); eq(Shop.loadout(p).Skill1.grade, 2)
	end)
	test("nonsense in a save counts for nothing", function()
		for _, odd in { 5, "x", { LunchBreak = "a" }, { LunchBreak = {} }, { LunchBreak = -4 } } :: { any } do
			local p = at(50, { quests = odd })
			eq(Shop.buy(p, 1e6, "LunchBreak", 0), "Quest"); eq(Quests.text(p.quests, "LunchBreak"), "0 OF 3")
		end
		eq(Quests.text({ OutOfOffice = 125 }, "OutOfOffice"), "2 OF 50 MIN")
		eq(Quests.done({ EmergencySlide = 5000 / 0.28 }, "EmergencySlide"), true); eq(Quests.done({}, "BubbleWrap"), false)
	end)

	-- In a run ------------------------------------------------------------------------------------------------------------------------
	local clock = 0
	local function look(z: number, more: any?): any
		local one: any = { x = 0, y = 3, z = z, inside = z < 0, air = false, health = 100, heavy = false, task = false }
		for name, value in more or {} do
			one[name] = value
		end
		return one
	end
	-- People walk about for so many seconds. who: key -> where they begin, and what else there is to see.
	local function walk(seconds: number, who: { [string]: any })
		for _ = 1, seconds do
			clock -= 1
			local looks = {}
			for key, one in who do
				looks[key] = look(one[1] + (if one[1] > 0 and not one.still then clock % 2 * 5 else 0), one[2])
			end
			Tally.watch(looks, 1, clock)
		end
	end
	local SHEET = { depth = 1, hard = 4, twists = {} }
	local function of(who: string, what: string): number
		return Tally.of(who, what)
	end
	test("alone: last in, early, without a scratch", function()
		Tally.start(nil); Tally.doors()
		clock = 200
		walk(2, { ["1"] = { -5 } }); walk(30, { ["1"] = { 60 } }); walk(3, { ["1"] = { -5 } })
		Tally.feats({ 1 }, SHEET)
		for what, count in { QHome = 1, QLast = 1, QEarly = 1, QClean = 1, QLate = 0, QSore = 0, QDeep = 0, QHard = 0, QTwo = 0, QBoth = 0 } do
			assert(of("1", what) == count, what)
		end
		assert(of("1", "QOut") >= 25)
	end)
	test("the second contract begins at nothing again", function()
		Tally.doors()
		clock = 40
		walk(2, { ["1"] = { -5 } }); walk(25, { ["1"] = { 60, { health = 30 } } }); walk(6, { ["1"] = { 60, { health = 30 } } }); walk(3, { ["1"] = { -5, { health = 30 } } })
		Tally.add(1, "Job")
		Tally.feats({ 1 }, { depth = 4, hard = 7, twists = { "Slippery", "Rage" } })
		for what, count in { QHome = 2, QClean = 1, QEarly = 1, QLate = 1, QSore = 1, QDeep = 1, QHard = 1, QTwo = 1, QBoth = 1 } do
			assert(of("1", what) == count, `{what} {of("1", what)}`)
		end
		Tally.doors()
		clock = 200
		Tally.feats({ 1 }, SHEET)
		eq(of("1", "QHome"), 2)
	end)
	test("nobody gets it for sitting in the capsule, standing outside, hopping through the door or being left there", function()
		Tally.start(nil); Tally.doors()
		clock = 60
		walk(1, { ["1"] = { -5 }, ["2"] = { -5 }, ["3"] = { -5 }, ["4"] = { -5 } })
		walk(50, { ["1"] = { -5 }, ["2"] = { 60, still = true }, ["3"] = { 60 }, ["4"] = { 60 } })
		walk(2, { ["1"] = { 5 }, ["2"] = { -5 }, ["3"] = { -5 }, ["4"] = { 60 } })
		walk(3, { ["1"] = { -5 }, ["2"] = { -5 }, ["3"] = { -5 }, ["4"] = { 60 } })
		Tally.feats({ 1, 2, 3, 4 }, SHEET)
		eq(of("1", "QHome"), 0); eq(of("2", "QHome"), 0); eq(of("3", "QHome"), 1); eq(of("4", "QHome"), 0); eq(of("3", "QLate"), 1)
	end)
	test("of two only the last one is the last one, and who left or went down gets nothing", function()
		Tally.start(nil); Tally.doors()
		clock = 200
		walk(1, { ["1"] = { -5 }, ["2"] = { -5 }, ["3"] = { -5 } }); walk(20, { ["1"] = { 60 }, ["2"] = { 90 }, ["3"] = { 90 } })
		walk(2, { ["1"] = { -5 }, ["2"] = { 90 } }); walk(2, { ["1"] = { -5 }, ["2"] = { -5 } })
		Tally.feats({ 1, 2, 3 }, SHEET)
		eq(of("1", "QLast"), 0); eq(of("2", "QLast"), 1); eq(of("3", "QHome"), 0)
	end)
	test("a close call counts only for somebody who is alone with it", function()
		Tally.start(nil); Tally.doors()
		walk(1, { ["1"] = { 60 } }); walk(2, { ["1"] = { 60, { health = 15 } } }); walk(2, { ["1"] = { 60, { health = 60 } } })
		eq(of("1", "QBack"), 0)
		walk(3, { ["1"] = { 60, { health = 75 } } })
		eq(of("1", "QBack"), 1)
		walk(2, { ["1"] = { 60, { health = 15 } }, ["2"] = { 60 } }); walk(2, { ["1"] = { 60 }, ["2"] = { 60 } })
		eq(of("1", "QBack"), 1)
		walk(2, { ["1"] = { 60, { health = 15 } } }); walk(1, { ["2"] = { 60 } }); walk(2, { ["1"] = { 60 } }) -- went down in between
		eq(of("1", "QBack"), 1)
	end)
	test("what was counted survives a server that stops", function()
		Tally.start(nil); Tally.add(1, "QHome", 3)
		Tally.start(Tally.save())
		eq(Tally.close({ 1 }, nil)["1"].n.QHome, 3)
	end)

	-- In the profile ------------------------------------------------------------------------------------------------------------------
	local function run(n: any, more: any?): any
		local career: any = { n = n, xp = 0, won = 1, lost = 0, places = {}, index = {}, home = 0, clock = {} }
		for name, value in more or {} do
			career[name] = value
		end
		return { depth = 1, contracts = 1, objectives = 1, value = 0, won = true, career = career }
	end
	test("counts over several runs, each of them once, and tells them when it is done", function()
		local here = theatre(false)
		local Profile = here.load("src/common/server/Profile.luau")
		local function saved(): any
			return here.stores.Profiles.User_1
		end
		here.play(function()
			Profile.finish(1, "a", run({ QLate = 1, Rescue = 3, QBack = 1 }))
			Profile.finish(1, "a", run({ QLate = 1, Rescue = 3, QBack = 1 })) -- the lobby delivers it once more
		end)
		eq(saved().quests.LunchBreak, 1); eq(saved().quests.ImmortalityClause, 5); eq(#saved().fresh.quests, 0)
		here.play(function()
			eq((Profile.buy(1, "LunchBreak", 0, "t1")), "Quest")
			Profile.finish(1, "b", run({ QLate = 5 }))
			Profile.finish(1, "c", run({ QLate = 1 }))
		end)
		eq(saved().quests.LunchBreak, 3); eq(#saved().fresh.quests, 1); eq(saved().fresh.quests[1], "LunchBreak")
		here.play(function()
			eq((Profile.buy(1, "LunchBreak", 0, "t2")), "Money")
		end)
	end)
	test("different places, different monsters and what came home", function()
		local here = theatre(false)
		local Profile = here.load("src/common/server/Profile.luau")
		local function saved(): any
			return here.stores.Profiles.User_1
		end
		here.play(function()
			Profile.finish(1, "a", run({}, { places = { Beach = 2, Desert = 1 }, index = { BZombie = { 2, 0 }, BDragon = { 1, 0 }, ODig = { 1, 0 } }, home = 7 }))
			Profile.finish(1, "b", run({}, { places = { Beach = 1 }, index = { BZombie = { 1, 0 } }, home = 7 }))
		end)
		eq(saved().quests.SwapShift, 2); eq(saved().quests.Termination, 2); eq(saved().quests.CompanyMagnet, 14)
	end)
	test("odd numbers from a run break nothing, and progress never goes down", function()
		local quests: any = { LunchBreak = 2 }
		eq(#Quests.count(quests, { n = { QLate = 0 / 0, Rescue = "x", Job = -3 } }, {}, {}), 0)
		eq(quests.LunchBreak, 2); eq(quests.ImmortalityClause, nil); eq(quests.InflatableBoss, nil)
		eq(#Quests.count(quests, {}, { places = 5 }, {}), 0)
	end)

	assert(#failed == 0, `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`)
	return `{passed} passed, 0 failed`
end
