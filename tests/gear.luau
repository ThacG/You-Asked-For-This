--!strict
-- Active items and abilities without a server: the catalogue, buying, what comes along, old profiles, and the rules of using them.
return function(theatre: any, Shop: any, Gear: any, Ladder: any, Rules: any, Giant: any): string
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
	local V = theatre(true).Vector3
	local function at(level: number, more: any?): any
		local p = Shop.fill(more)
		p.xp = Ladder.at(level)
		return p
	end

	-- The catalogue -----------------------------------------------------------------------------------------------------------------
	test("fourteen items and sixteen abilities, each with two improvements", function()
		local count, seen = { Item = 0, Ability = 0 }, {}
		for _, row in Gear.List do
			assert(not seen[row.id], row.id)
			seen[row.id] = true
			count[row.kind] += 1
			eq(#row.grades, 3)
			assert(#row.name <= 26 and #row.text <= 70, row.id .. " has long words")
			for i, grade in row.grades do
				local old = row.grades[i - 1]
				assert(grade.price % 1 == 0 and grade.price > (if old then old.price else 0), row.id .. " price")
				if row.rarity == "Legendary" or row.rarity == "Mythic" then
					assert(grade.level == nil, row.id .. " has a level beside its quest")
				else
					assert(grade.level >= 2 and grade.level <= Ladder.Most and grade.level > (if old then old.level else 0), row.id .. " level")
				end
				assert(if row.kind == "Item" then grade.uses >= 1 else grade.wait >= 20, row.id .. " has no limit")
				assert(not grade.run or row.rarity == "Mythic" or row.rarity == "Legendary", row.id .. " counts for a whole run without being that strong")
				assert(not old or (grade.uses or 0) >= (old.uses or 0) and (grade.wait or 0) <= (old.wait or 0), row.id .. " gets worse")
				assert(#grade.words <= 32, row.id .. " long grade")
			end
		end
		eq(count.Item, 14); eq(count.Ability, 16)
		for _, id in { "BubbleWrap", "DeskFan", "GlueBottle", "GrapplingStapler", "InflatableBoss", "LetterOpener", "Overtime", "PaperStorm", "Stamp", "SwapShift", "LunchBreak" } do
			eq(Gear.get(id).ready, true)
		end
	end)
	test("everything has a rarity, and abilities of every rarity can do with a waiting time alone", function()
		local ranks = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6 }
		for _, row in Gear.List do
			assert(ranks[row.rarity], `{row.id} has no rarity`)
			local item = Shop.get(row.id)
			assert(not item or item.rarity == row.rarity, row.id)
		end
		for id in Gear.Rarity do
			assert(Gear.get(id), `{id} has a rarity and nothing else`)
		end
		eq(Gear.get("LunchBreak").grades[1].uses, 2); eq(Gear.get("Stamp").grades[1].uses, nil)
	end)
	test("only the finished ones are on sale, also where the others can be seen", function()
		for _, row in Gear.List do
			local item = Shop.get(row.id)
			if row.ready then
				assert(item and not Shop.Waiting[row.id], row.id)
			elseif item then
				eq(Shop.buy(at(100), 1e6, row.id, 0), "Soon")
			end
			assert(not item or not item.pass and not item.needs, row.id .. " must be for game money")
		end
	end)
	test("the first item is there within the first hour", function()
		assert(Gear.get("BubbleWrap").grades[1].price <= 300 and Ladder.at(2) <= 100)
	end)
	test("there is something new at every level from 2 to 50", function()
		local news = { [20] = true } -- the second ability slot
		for _, item in Shop.List do
			if not Shop.Waiting[item.id] then
				news[item.level or 1] = true
				for _, level in item.better or {} do
					news[level] = true
				end
			end
		end
		local ranks = { [30] = true, [40] = true }
		for level = 2, 50 do
			assert(news[level] or ranks[level], `nothing at level {level}`)
		end
	end)

	-- Buying and choosing -----------------------------------------------------------------------------------------------------------
	test("level first, then money, and each improvement asks for its own", function()
		eq(Shop.buy(at(1), 9999, "BubbleWrap", 0), "Level"); eq(Shop.buy(at(2), 249, "BubbleWrap", 0), "Money")
		local p = at(2)
		eq(Shop.buy(p, 250, "BubbleWrap", 0), nil); eq(p.spent, 250); eq(p.owned.BubbleWrap, 1); eq(p.kit["1"], "BubbleWrap")
		eq(Shop.buy(p, 9999, "BubbleWrap", 0), "Changed"); eq(Shop.buy(p, 9999, "BubbleWrap", 1), "Level")
		p.xp = Ladder.at(21)
		eq(Shop.buy(p, 9999, "BubbleWrap", 1), nil); eq(Shop.buy(p, 9999, "BubbleWrap", 2), nil); eq(Shop.buy(p, 9999, "BubbleWrap", 3), "Owned")
		eq(Shop.loadout(p).Item1.grade, 3)
	end)
	test("what somebody owns stays theirs, whatever their level is", function()
		local p = at(1, { owned = { TrailRainbow = 1, BubbleWrap = 1 }, equipped = { Trail = "TrailRainbow" }, kit = { ["1"] = "BubbleWrap" } })
		eq(Shop.worn(p, {}).Trail, "TrailRainbow"); eq(Shop.loadout(p).Item1.id, "BubbleWrap")
	end)
	test("two items, one ability, a second one from level 20", function()
		local p = at(19, { owned = { BubbleWrap = 1, GrapplingStapler = 2, Overtime = 1, Stamp = 1 } })
		eq(Shop.setItem(p, 1, "BubbleWrap"), nil); eq(Shop.setItem(p, 2, "GrapplingStapler"), nil); eq(Shop.setItem(p, 1, "Overtime"), "NoSuchItem")
		eq(Shop.setSkill(p, 1, "Overtime"), nil); eq(Shop.setSkill(p, 2, "Stamp"), "Level"); eq(Shop.setSkill(p, 1, "BubbleWrap"), "NoSuchItem")
		p.skills["2"] = "Stamp" -- written into the save by hand
		eq(Shop.loadout(p).Skill2, nil)
		p.skills["2"] = nil
		p.xp = Ladder.at(20)
		eq(Shop.setSkill(p, 2, "Stamp"), nil); eq(Shop.setSkill(p, 2, "Overtime"), nil)
		eq(p.skills["1"], "Stamp"); eq(p.skills["2"], "Overtime") -- never twice: they swap
		local along = Shop.loadout(p)
		eq(along.Item2.grade, 2); eq(along.Skill2.id, "Overtime")
		for _, slot in { 0, 3, 1.5, "1", {}, 0 / 0 } :: { any } do
			eq(Shop.setSkill(p, slot, "Stamp"), "NoSuchItem")
		end
		eq(Shop.setSkill(at(50), 1, "Stamp"), "NotYours"); eq(Shop.setSkill(p, 1, false), nil); eq(p.skills["1"], nil)
	end)
	test("a save without the new fields, and one with nonsense in them, still works", function()
		local old = Shop.fill({ owned = { Trainers = 2 }, supplies = { Biscuit = 1 }, kit = { ["1"] = "Biscuit" } })
		eq(next(Shop.loadout(old)), nil); eq(old.owned.Trainers, 2); eq(Shop.level(old), 1); eq(next(old.skills), nil)
		for _, odd in { { skills = 5, kit = "x" }, { skills = { ["1"] = 7 }, kit = { ["1"] = {} } }, { skills = { ["1"] = "Nonsense" }, kit = { ["1"] = "Stamp" }, owned = { Stamp = 1 } } } :: { any } do
			eq(next(Shop.loadout(Shop.fill(odd))), nil)
		end
	end)
	test("who bought the one compass there was before the levels keeps all of it, once", function()
		local old = Shop.fill({ owned = { Compass = 1 } })
		eq(old.owned.Compass, 4); eq(Shop.fill(old).owned.Compass, 4)
		local new = Shop.fill(nil)
		eq(new.owned.Compass, nil)
		new.owned.Compass = 1 -- bought today: the first level
		eq(Shop.fill(new).owned.Compass, 1)
	end)
	test("the next thing to come is the nearest one that can be bought", function()
		local ahead = Shop.ahead({ owned = {}, supplies = {}, stats = {}, level = 1 }, 3)
		eq(#ahead, 3); eq(ahead[1].level, 2); eq(ahead[1].item.id, "BubbleWrap")
		assert(ahead[2].level >= 2 and ahead[3].level >= ahead[2].level)
	end)
	test("choosing is saved, and buying counts the level of the one who buys", function()
		local here = theatre(false)
		local Profile = here.load("src/common/server/Profile.luau")
		here.stores.Profiles = { User_2 = { owned = { Stamp = 1 } } }
		here.play(function()
			eq((Profile.skill(1, 1, "Stamp")), "NotYours")
			eq((Profile.skill(2, 1, "Stamp")), nil)
		end)
		eq(here.stores.Profiles.User_2.skills["1"], "Stamp")
	end)

	-- Using them ----------------------------------------------------------------------------------------------------------------------
	test("uses run out, and the waiting time has to go by", function()
		local hand = Rules.hand()
		eq(Rules.left(hand, "BubbleWrap", 1), 2); eq(Rules.left(hand, "Stamp", 1), nil)
		Rules.spend(hand, "BubbleWrap", 1, 10)
		eq(Rules.refuse(hand, "BubbleWrap", 1, 10.5), "GearWait"); eq(Rules.refuse(hand, "BubbleWrap", 1, 11.1), nil)
		Rules.spend(hand, "BubbleWrap", 1, 12)
		eq(Rules.refuse(hand, "BubbleWrap", 1, 100), "GearEmpty")
		Rules.spend(hand, "Stamp", 1, 0)
		eq(Rules.refuse(hand, "Stamp", 1, 49), "GearWait"); eq(Rules.refuse(hand, "Stamp", 1, 50), nil)
	end)
	test("a strong ability runs out as well, and is full again in the next contract", function()
		local hand = Rules.hand()
		Rules.spend(hand, "LunchBreak", 1, 0); Rules.spend(hand, "LunchBreak", 1, 200)
		eq(Rules.refuse(hand, "LunchBreak", 1, 900), "GearEmpty"); eq(Rules.left(hand, "LunchBreak", 3), 1)
		hand = Rules.refill(hand)
		eq(Rules.left(hand, "LunchBreak", 1), 2); eq(Rules.refuse(hand, "LunchBreak", 1, 900), nil)
	end)
	test("what counts for a whole run stays used in the next contract", function()
		local hand = Rules.hand()
		eq(Rules.left(hand, "ImmortalityClause", 1), 1)
		Rules.spend(hand, "ImmortalityClause", 1, 0)
		eq(Rules.refuse(hand, "ImmortalityClause", 3, 900), "GearOver")
		eq(Rules.refuse(Rules.refill(hand), "ImmortalityClause", 3, 900), "GearOver"); eq(Rules.refuse(Rules.hand(), "ImmortalityClause", 1, 900), nil)
	end)
	test("the name of what is left, for every slot", function()
		for slot, want in { Item1 = "ItemLeft1", Item2 = "ItemLeft2", Skill1 = "SkillLeft1", Skill2 = "SkillLeft2" } do
			eq(Rules.leftName(slot), want)
		end
	end)
	test("only angles are angles, and both ways of writing one agree", function()
		for _, odd in { { "1", 0 }, { 0 / 0, 0 }, { 0, 0 / 0 }, { math.huge, 0 }, { 4, 0 }, { 0, 2 }, { nil, 0 }, { {}, 0 } } :: { any } do
			eq(Rules.way(odd[1], odd[2]), nil)
		end
		for _, way in { V.new(1, 0, 0), V.new(0, 0, -1), V.new(0.3, -0.8, 0.5).Unit, V.new(0, 1, 0) } do
			local yaw, pitch = Rules.angles(way)
			assert((Rules.way(yaw, pitch) - way).Magnitude < 0.001)
		end
	end)
	test("aiming takes what is looked at, and what is hidden does not count", function()
		local near, side, back = { at = V.new(0, 0, 10) }, { at = V.new(3, 0, 20) }, { at = V.new(0, 0, -5) }
		local from, way = V.new(0, 0, 0), V.new(0, 0, 1)
		eq(Rules.pick({ side, back, near }, from, way, 30, 9), near)
		eq(Rules.pick({ side, back, near }, from, way, 30, 9, function(one)
			return one ~= near
		end), side)
		eq(Rules.pick({ back }, from, way, 30, 9), nil); eq(Rules.pick({ near }, from, way, 8, 9), nil)
	end)
	test("a flight goes along its points and ends at the last one", function()
		local points = { V.new(0, 0, 0), V.new(0, 10, 0), V.new(0, 10, 10) }
		eq(Rules.long(points), 20); eq((Rules.along(points, 0.5) - V.new(0, 10, 0)).Magnitude, 0); eq((Rules.along(points, 2) - points[3]).Magnitude, 0)
		eq(Rules.flight(points, 40), 0.5); eq(Rules.flight(points, 4000), 0.25)
	end)
	test("the wind of a fan: a cone that gets weaker, and nothing beside or behind it", function()
		local from, face = V.new(0, 0, 0), V.new(0, 0, 1)
		local function at(x: number, y: number, z: number): number
			return Rules.blown(from, face, 24, 20, V.new(x, y, z))
		end
		assert(at(0, 3, 3) > at(0, 3, 12) and at(0, 3, 12) > at(0, 3, 23) and at(0, 3, 23) > 0.3)
		for _, off in { { 0, 3, -2 }, { 0, 3, 25 }, { 6, 3, 5 }, { -6, 3, 5 }, { 0, 12, 5 }, { 0, -4, 5 } } do
			eq(at(off[1], off[2], off[3]), 0)
		end
		assert(at(6, 3, 20) > 0 and at(0, 10, 20) > 0)
	end)
	test("overtime: fast, then slow, then as before", function()
		local list: { [string]: any } = { OverFrom = 10, OverUntil = 16, PantUntil = 20, OverFast = 1.6, OverSlow = 0.55 }
		local player = { GetAttribute = function(_, name)
			return list[name]
		end }
		for clock, want in { [9] = 1, [10] = 1.6, [15] = 1.6, [16] = 0.55, [19] = 0.55, [20] = 1 } do
			eq(Rules.legs(player, clock), want)
		end
		eq(Rules.running(player, 12), true); eq(Rules.running(player, 17), false)
	end)
	test("coffee: the faster one counts, no bill while something still runs, and afterwards nobody runs", function()
		local list: { [string]: any } = { EspFrom = 10, EspUntil = 25, YawnUntil = 31, EspFast = 1.3, EspSlow = 0.7 }
		local player = { GetAttribute = function(_, name)
			return list[name]
		end }
		for clock, want in { [9] = 1, [10] = 1.3, [24] = 1.3, [25] = 0.7, [30] = 0.7, [31] = 1 } do
			eq(Rules.legs(player, clock), want)
			eq(Rules.drowsy(player, clock), want == 0.7)
		end
		eq(Rules.running(player, 20), true)
		for name, value in { OverFrom = 12, OverUntil = 18, PantUntil = 22, OverFast = 1.6, OverSlow = 0.55 } do
			list[name] = value
		end
		eq(Rules.legs(player, 14), 1.6); eq(Rules.legs(player, 20), 1.3); eq(Rules.legs(player, 27), 0.7)
		list.OverFrom, list.OverUntil, list.PantUntil = 24, 30, 34
		eq(Rules.legs(player, 27), 1.6); eq(Rules.drowsy(player, 27), false); eq(Rules.legs(player, 30.5), 0.55); eq(Rules.drowsy(player, 30.5), true)
	end)
	test("the client knows how far from the door the server allows it", function()
		eq(Rules.Door, Giant.Clear)
	end)
	test("a giant only loses its step, and not again and again", function()
		local mind = Giant.new({ rooms = { { box = { x = 0, z = 50, w = 80, d = 80 } } } }, 1, 0)
		eq(Giant.flinch(mind, 0, mind.x, mind.z, 7, 1), false) -- it is not there yet
		mind.mode, mind.x, mind.z, mind.feet = "March", 0, 60, { [1] = { x = 9, z = 60 }, [-1] = { x = -9, z = 60 } }
		eq(Giant.flinch(mind, 1, 60, 60, 7, 1), false)
		eq(Giant.flinch(mind, 1, 12, 60, 7, 1), true); eq(mind.still, 2); eq(Giant.flinch(mind, 2.5, 12, 60, 7, 1), false)
		eq(Giant.flinch(mind, 9, 12, 60, 7, 1), true)
	end)

	assert(#failed == 0, `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`)
	return `{passed} passed, 0 failed`
end
