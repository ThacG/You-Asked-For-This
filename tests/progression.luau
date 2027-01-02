--!strict
-- Levels, the index, numbers, awards and the contract of the day: the rules alone, without a server.
return function(run: any, common: any): string
	local Levels, Index, Stats, Awards, Daily = require(common.shared.Levels), require(common.shared.Index), require(common.shared.Stats), require(common.shared.Awards), require(common.shared.Daily)
	local Items, Mutations, Shop = require(common.shared.Items), require(common.shared.Mutations), require(common.shared.Shop)
	local TimeCard, Gear = require(common.shared.TimeCard), require(common.shared.Gear)
	local Difficulty, Fit, Unfinished, Blanks = require(run.Difficulty), require(run.Fit), require(run.Unfinished), require(run.Blanks)
	local passed = 0
	local function eq(got: any, want: any, what: string)
		assert(got == want, `{what}: got {got}, expected {want}`)
		passed += 1
	end
	local function ok(fine: any, what: string)
		assert(fine, what)
		passed += 1
	end

	-- A line for every item, short enough for the page
	local jokes: { [string]: string } = require(common.shared.Jokes)
	for id, entry in Index.Rows do
		if entry.kind == "I" then
			ok(jokes[entry.of] and #jokes[entry.of] <= 42, `a short line for {entry.of}`)
		end
	end
	for kind in jokes do
		ok(Items.Rows[kind], `{kind} is an item`)
	end

	-- Levels
	eq(Levels.at(1), 0, "level 1 is free")
	for level = 2, 130 do
		ok(Levels.at(level) > Levels.at(level - 1), `level {level} costs something`)
		eq(Levels.steps(Levels.at(level)), level, `exactly at {level}`)
		eq(Levels.steps(Levels.at(level) - 1), level - 1, `just below {level}`)
	end
	eq(Levels.state(Levels.contract(1, 1, true)).level, 2, "even the easiest first contract brings level 2")
	eq(Levels.state(Levels.contract(4.5, 1, false)).level, 1, "a failed one does not")
	eq(Levels.contract(4.5, 1, true), 100, "the usual contract")
	ok(math.abs(Levels.contract(4.5, 1, false) - 33) <= 1, "a third for a failed one")
	ok(Levels.contract(8, 1, true) > 2 * Levels.contract(4.5, 1, true), "hard ones bring more")
	ok(Levels.contract(5, 9, true) > 2 * Levels.contract(5, 1, true), "and so do deep ones")
	for _, bad in { 0 / 0, -5, math.huge } do
		local state = Levels.state(bad)
		ok(state.level >= 1 and state.level <= 100 and state.need > 0 and state.into >= 0, "nonsense in, a level out")
	end
	local top = Levels.state(Levels.at(100) + 2 * Levels.Star + 5)
	eq(top.level, 100, "stars come after 100")
	eq(top.stars, 2, "two stars")
	eq(top.into, 5, "on the way to the third")
	eq(top.need, Levels.Star, "what a star costs")
	eq(Levels.Ranks[Levels.rank(100)].name, "The Boss", "the top")
	eq(Levels.Ranks[Levels.rank(9)].name, "Intern", "the bottom")
	eq(#Levels.Ranks, 11, "eleven ranks")
	local given = {}
	for step = 2, 100 do
		local reward = Levels.reward(step)
		ok(reward.money > 0, `money at {step}`)
		ok(step % 5 ~= 0 or reward.supplies or reward.items, `something special at {step}`)
		for _, id in reward.items or {} do
			local item = Shop.get(id)
			ok(item and item.section ~= "Supplies" and not given[id], `{id} at {step}`)
			given[id] = true
			ok(step % 10 ~= 0 or item.earned == "Level" and Levels.shown(id), `{id} works already`)
		end
		for id in reward.supplies or {} do
			local item = Shop.get(id)
			ok(item and item.section == "Supplies" and not Shop.Waiting[id], id)
		end
	end
	eq(Levels.stands(1), 6, "an intern shows six")
	eq(Levels.stands(100), 24, "the boss shows 24")
	eq(Levels.start({}), 0, "somebody new")
	local old = Levels.state(Levels.start({ contracts = 40, runs = 30, wins = 20, depth = 6 }))
	ok(old.level >= 10 and old.level < 30, "somebody who has played already")
	ok(Levels.state(Levels.start({ contracts = 1e9 })).level <= 50, "and never all the way up")

	-- What only comes with a level or the index
	local profile = Shop.fill(nil)
	for _, item in Shop.List do
		if item.earned then
			eq(Shop.refuse(profile, 1e9, item.id, 0), if Shop.Waiting[item.id] then "Soon" else "Earned", `{item.id} is not for sale`)
			local found = given[item.id]
			for _, step in Index.Milestones do
				found = found or table.find(step.items, item.id) ~= nil
			end
			found = found or table.find(TimeCard.Gifts, item.id) ~= nil
			ok(found, `{item.id} can be earned`)
		end
	end
	eq(Shop.give(profile, "RankBoss"), 0, "given")
	eq(Shop.give(profile, "RankBoss"), 0, "it was never for sale, so there is nothing to pay out")
	eq(Shop.equip(profile, "Title", "RankBoss", {}), nil, "and it can be worn")
	eq(Shop.worn(profile, {}).Title, "RankBoss", "and it shows")
	profile.owned.PosterDuck = 1
	eq(Shop.give(profile, "PosterDuck"), 400, "bought before, so the money comes instead")
	profile.supplies.Biscuit = 8
	eq(Shop.give(profile, "Biscuit", 3), 90, "two of them have no room")
	eq(profile.supplies.Biscuit, Shop.Stack, "and the stack is full")

	-- The index
	local general, sum = Index.page("General"), 0
	eq(#general.entries, 24, "24 general items")
	eq(#Index.page("Mutations").entries, #Mutations.List, "all mutations")
	eq(#Index.page("Trophies").entries > 30, true, "a page for the trophies")
	for _, page in Index.Pages do
		sum += #page.entries
		ok(#page.entries > 0, page.id)
		ok(page.group ~= "Places" or #page.entries == 6, `six of {page.id}`)
	end
	eq(sum, Index.Count, "every entry is on one page")
	for id, entry in Index.Rows do
		ok(entry.rank >= 1 and entry.rank <= 6 and entry.name ~= "", id)
	end
	for blank, letter in { Monster = "B", Objective = "O", Twist = "P", Item = "I" } do
		for _, id in Unfinished[blank] or {} do
			eq(Index.Rows[letter .. id], nil, `{id} is not ready`)
		end
	end
	for _, blank in { "Monster", "Twist" } do
		for _, thing in Blanks.Things[blank] do
			ok(table.find(Unfinished[blank] or {}, thing.id) or Index.Rows[(if blank == "Monster" then "B" else "P") .. thing.id], `{thing.id} is in the index`)
		end
	end
	for _, place in Unfinished.Place do
		eq(Index.page(place), nil, `{place} is closed`)
	end
	eq(Index.item("ToolNet"), nil, "tools are not collected")
	local gears = 0
	for _, row in Gear.List do
		gears += if row.ready then 1 else 0
		eq(Index.gear(row.id), if row.ready then "G" .. row.id else nil, `{row.id} has a card once it is ready`)
		ok(not row.ready or Index.Rows["G" .. row.id].rarity == row.rarity, `{row.id} is as rare on its card`)
	end
	eq(#Index.page("Gear").entries, gears, "one card for each")
	eq(Index.gear("Trainers"), nil, "and none for the rest of the shop")
	local book = {}
	eq(Index.add(book, "Inonsense", 1, 1, 1), false, "no such thing")
	eq(next(book), nil, "and nothing is written")
	local first = general.entries[1]
	eq(Index.add(book, first, 2, 10, 100), true, "new")
	eq(Index.add(book, first, 1, 5, 200), false, "not any more")
	eq(table.concat(book[first], " "), "3 10 100", "how many, best, first day")
	Index.raise(book, first, 3, 8, 300)
	eq(table.concat(book[first], " "), "3 10 100", "looking twice changes nothing")
	Index.raise(book, first, 7, 80, 300)
	eq(table.concat(book[first], " "), "7 80 100", "more than was known")
	local view = Index.view(book, "General")
	eq(#view.open, 1, "one open")
	eq(#view.locked, 23, "23 locked")
	for _, locked in view.locked do
		eq(type(locked), "number", "only the rarity, never which one")
	end
	eq(Index.view(book, "Nowhere"), nil, "no such page")
	eq(Index.bonus(book).sell, 0, "no full page")
	eq(Index.known(book, nil, "General"), true, "pages that are no place are always there")
	eq(Index.known(book, nil, "Desert"), false, "a place nobody has been to")
	eq(Index.known(book, { Beach = 2, Desert = 0 }, "Desert"), false, "been elsewhere")
	eq(Index.known(book, { Desert = 1 }, "Desert"), true, "been there")
	eq(Index.known({ [Index.page("Desert").entries[1]] = { 1, 1, 1 } }, nil, "Desert"), true, "has something from there")
	eq(Index.known(book, { Nowhere = 1 }, "Nowhere"), false, "no such page")
	for _, page in Index.Pages do
		ok(not page.place or Difficulty.List.Place[page.place], `{page.id} counts under the same name as its contracts`)
	end
	for _, entry in general.entries do
		Index.add(book, entry, 1, 1, 1)
	end
	eq(Index.bonus(book).sell, 0.02, "a full page")
	for _, entry in Index.page("Desert").entries do
		Index.add(book, entry, 1, 1, 1)
	end
	eq(Index.bonus(book).luck.Desert, 0.1, "at home in the desert")
	eq(Index.bonus(book).sell, 0.04, "two pages")
	local n = 0
	for _, entry in Index.page("Mutations").entries do
		n += 1
		Index.add(book, entry, 1, 1, 1)
		eq(Index.bonus(book).mutation, if n >= 32 then 0.25 elseif n >= 24 then 0.18 elseif n >= 16 then 0.12 elseif n >= 8 then 0.06 else 0, `{n} mutations`)
	end
	local all = {}
	for id in Index.Rows do
		Index.add(all, id, 1, 1, 1)
	end
	eq(Index.share(all), 1, "everything")
	eq(Index.bonus(all).sell, 0.3, "never more than 30%")
	eq(#Index.earned(all), 6, "every prize")
	eq(#Index.earned({}), 0, "none")
	local crew = Index.crew({ Index.bonus(book), Index.bonus({}), Index.bonus(book) })
	eq(crew.mutation, 0.25, "the best one counts, once")
	eq(crew.luck.Desert, 0.1, "the same for a place")
	local dirty = Index.clean({ [first] = { "4", 0 / 0 }, X = 5, [7] = {}, BFuture = { 2, 3, 4 } })
	eq(table.concat(dirty[first], " "), "4 0 0", "repaired")
	eq(dirty.X, nil, "nonsense is gone")
	ok(dirty.BFuture, "what a newer server wrote stays")
	eq(Index.count(dirty), 1, "but is not counted here")

	-- Numbers
	local filled = Shop.fill({ stats = { contracts = 12, runTime = 7300, places = { Desert = 3, Beach = 5, Gone = 9 } }, spent = 100 })
	filled.index = book
	local seen = Stats.view(filled, 1500)
	eq(seen.money, 1400, "money")
	eq(seen.place, "Beach", "favourite place")
	eq(seen.mutation ~= nil, true, "rarest mutation")
	eq(seen.objective, nil, "none yet")
	for _, row in Stats.List do
		ok(row.kind == "Item" or #Stats.text(row.id, seen[row.id]) > 0, row.id)
	end
	eq(Stats.text("earned", 1234567), "$1,234,567", "money in words")
	eq(Stats.text("time", 7300), "2 h 1 min", "time in words")
	eq(Stats.text("walked", 10000), "2.8 km", "distance in words")
	eq(Stats.text("walked", 100), "28 m", "a short one")

	-- Awards
	ok(#Awards.List >= 30, "about thirty")
	local ids = {}
	for _, list in { Awards.List, Awards.Kind } do
		for _, row in list do
			ok(not ids[row.id] and #row.name <= 32 and #row.line <= 60, row.id)
			ids[row.id] = true
		end
	end
	local random = Random.new(5)
	for try = 1, 400 do
		local size = (try - 1) % 4 + 1
		local people = {}
		for i = 1, size do
			local n = { Time = random:NextInteger(0, 600) }
			if try % 7 ~= 0 then -- and now and then nobody did anything
				for _, key in { "Walk", "Down", "Rescue", "Break", "Photo", "Tool", "Grab", "Cargo", "Value", "Best", "Drop", "Eat", "Job", "Far", "Aboard", "Hurt", "Jump", "Near", "Alone", "Still" } do
					n[key] = random:NextInteger(0, 9) ^ 2 * (if i == 1 then 20 else 1) -- the first one is better at everything
				end
			end
			people[`P{i}`] = n
		end
		local list, used, total = Awards.give(people, try), {}, 0
		for i = 1, size do
			local own = list[`P{i}`]
			ok(#own >= 1, "everybody gets one")
			ok(#own <= (if size == 1 then 3 else 2), "nobody gets all of them")
			for _, id in own do
				ok(Awards.Rows[id] and not used[id], `{id} once`)
				used[id] = true
				total += 1
			end
		end
		local again = Awards.give(people, try)
		eq(table.concat(again.P1, ","), table.concat(list.P1, ","), "the same run, the same awards")
	end
	local two = Awards.give({ A = { Time = 300, Rescue = 3 }, B = { Time = 300, Down = 4 } }, 1)
	eq(table.find(two.A, "Rescuer") ~= nil, true, "helping")
	eq(table.find(two.B, "Napper") ~= nil, true, "napping")

	-- The contract of the day
	local before = Daily.sheet(20000)
	local seenPlaces, monsters = {}, {}
	for day = 20001, 20800 do
		local sheet = Daily.sheet(day)
		ok(sheet.place ~= before.place, `the same place twice on {day}`)
		ok(sheet.task ~= before.task, `the same task twice on {day}`)
		for blank, id in { Place = sheet.place, Monster = sheet.monster, Target = sheet.target, Twist = sheet.twist, Task = sheet.task } do
			ok(Difficulty.List[blank][id] and not table.find(Unfinished[if blank == "Task" then "Objective" else blank] or {}, id), `{id} is ready`)
		end
		ok(Fit.monster(sheet.place, sheet.monster).id == sheet.monster and Fit.target(sheet.place, sheet.target).id == sheet.target and Fit.problem(sheet.place, sheet.twist, {}), `{day} fits`)
		seenPlaces[sheet.place], monsters[sheet.monster] = true, true
		before = sheet
	end
	local count = 0
	for _ in seenPlaces do
		count += 1
	end
	eq(count, #Blanks.Things.Place - #Unfinished.Place, "every open place comes")
	eq(Daily.sheet(20500).monster, Daily.sheet(20500).monster, "the same everywhere")
	local midnight = 20500 * 86400
	eq(Daily.day(midnight), 20500, "a day begins at midnight")
	eq(Daily.day(midnight - 1), 20499, "and not before")
	eq(Daily.open(20500, midnight), true, "today")
	eq(Daily.open(20499, midnight + 60), true, "begun before midnight")
	eq(Daily.open(20499, midnight + Daily.Grace), false, "too late")
	eq(Daily.open(20501, midnight), false, "not tomorrow's")
	eq(Daily.open("20500", midnight), false, "nonsense")
	local state = Daily.clean(nil)
	eq(Daily.finish(state, 100, 0).money, Daily.Rewards[1].money, "a lost try counts too")
	eq(Daily.finish(state, 100, 1700), nil, "but only one reward a day")
	eq(Daily.finish(state, 100, 1200), nil, "however often")
	eq(state.best, 1700, "the best one counts")
	eq(state.tries, 3, "three tries")
	for day = 101, 108 do
		eq(Daily.finish(state, day, 0).money, Daily.Rewards[math.min(7, day - 99)].money, `day {day}`)
	end
	eq(state.streak, 9, "nine days")
	eq(state.best, 0, "a new day, a new best")
	Daily.finish(state, 110, 0)
	eq(state.streak, 8, "one missed day costs one")
	eq(Daily.finish(state, 109, 999), nil, "a late message about an earlier day")
	eq(state.best, 0, "changes nothing")
	Daily.finish(state, 200, 0)
	eq(state.streak, 1, "a long holiday")
	eq(Daily.score(false, 100, 100), 0, "no score without the contract")
	eq(Daily.score(true, 1e9, 1e9), 4000, "the most there is")
	ok(Daily.score(true, 100, 50) > Daily.score(true, 90, 50), "faster is better")
	return `{passed} passed, 0 failed`
end
