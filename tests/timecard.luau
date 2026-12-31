--!strict
-- The time clock: stamps, parcels and time played. The rules first, then on a pretend server with outages, midnight, two servers and sleepers.
return function(theatre: any, run: any, server: any, common: any): string
	local TimeCard, Shop, Levels, Daily, Tally = require(common.shared.TimeCard), require(common.shared.Shop), require(common.shared.Levels), require(common.shared.Daily), require(server.Tally)
	local passed, failed = 0, {}
	local function test(name: string, fn: () -> ())
		local good, problem = pcall(fn)
		if good then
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
	local function worth(reward: any): number
		local sum = reward.money
		for id, count in reward.supplies or {} do
			sum += (Shop.get(id) :: any).price[1] * count
		end
		return sum
	end

	-- Rules -----------------------------------------------------------------------------------------------------------------------------
	test("seven stamps fill a card, whenever they come, and the next one pays more", function()
		local state, day = TimeCard.clean(nil), 100
		for number = 1, 7 do
			day += number -- longer and longer breaks
			local view = TimeCard.view(state, day)
			eq(view.card.at, number - 1); eq(view.card.stamped, false)
			local reward = TimeCard.punch(state, day)
			eq(reward.money, TimeCard.Card[number].money); eq(reward.money, view.rewards[number].money)
			eq(select(2, TimeCard.punch(state, day)), "Stamped"); eq(select(2, TimeCard.punch(state, day - 1)), "Stamped")
		end
		local view = TimeCard.view(state, day)
		eq(view.card.at, 7); eq(view.card.full, 1); eq(view.card.stamped, true); eq(view.rewards[1].money, 50) -- still the old card
		view = TimeCard.view(state, day + 1)
		eq(view.card.at, 0); eq(view.rewards[1].money, 55)
		eq(TimeCard.punch(state, day + 1).money, 55); eq(state.at, 1); eq(state.full, 1)
		eq(TimeCard.stamp(1, 5).money, 75); eq(TimeCard.stamp(1, 500).money, 75)
	end)
	test("rewards grow, exist, work in the game already and are never sold", function()
		local last = 0
		for number = 1, 7 do
			local reward = TimeCard.stamp(number, 0)
			ok(worth(reward) > last, "it grows"); last = worth(reward)
			local pictures = (if reward.money > 0 then 1 else 0) + (if reward.item then 1 else 0)
			for id in reward.supplies or {} do
				ok((Shop.get(id) :: any).section == "Supplies" and not Shop.Waiting[id], id); pictures += 1
			end
			eq(pictures, if number == 7 then 2 else 1)
		end
		last = 0
		for _, parcel in TimeCard.Parcels do
			ok(worth(parcel.reward) > last and parcel.need <= 120); last = worth(parcel.reward)
			ok((parcel.reward.money > 0) ~= (parcel.reward.supplies ~= nil), "one picture")
			for id in parcel.reward.supplies or {} do
				ok((Shop.get(id) :: any).section == "Supplies" and not Shop.Waiting[id], id)
			end
		end
		eq(#TimeCard.Parcels, 8)
		for full, id in TimeCard.Gifts do
			local item: any = Shop.get(id)
			eq(item.earned, "Clock"); ok(not Shop.Waiting[id], id); eq(TimeCard.stamp(7, full - 1).item, id)
			eq(Shop.refuse(Shop.fill({}) :: any, 1e9, id, 0), "Earned")
		end
		eq(TimeCard.stamp(7, #TimeCard.Gifts).item, nil); eq(TimeCard.stamp(7, #TimeCard.Gifts).supplies.Doughnuts, 2)
	end)
	test("half an hour a day is about a fifth of the money", function()
		local card = 0
		for number = 1, 7 do
			card += worth(TimeCard.stamp(number, 0)) / 7
		end
		for _, parcel in TimeCard.Parcels do
			card += if parcel.need <= 30 then worth(parcel.reward) else 0
		end
		-- An estimate: 600 from runs (five contracts done, what fits into the pockets twice), the contract of the day, 650 experience
		-- around level 15 and a few new entries of the index.
		local daily = 0
		for _, reward in Daily.Rewards do
			daily += reward.money / 7
		end
		local others = 600 + daily + 650 * Levels.reward(15).money / (Levels.at(16) - Levels.at(15)) + 40
		local share = card / (card + others)
		print(string.format("    30 minutes a day: $%d from the clock, about $%d from everything else, %d%%", card, others, share * 100))
		ok(share > 0.17 and share < 0.23, `{share}`)
	end)
	test("time counts once, in any order, and never for a day that is over", function()
		local state = TimeCard.clean(nil)
		eq((TimeCard.put(state, 5, "a", 200)), true); eq((TimeCard.put(state, 5, "a", 200)), false); eq((TimeCard.put(state, 5, "b", 100)), true)
		eq((TimeCard.put(state, 5, "a", 150)), false); TimeCard.put(state, 5, "a", 250)
		eq(TimeCard.played(state, 5), 350); eq((TimeCard.put(state, 4, "c", 900)), false); eq(TimeCard.played(state, 6), 0)
		for _, bad in { 0 / 0, -5, "x", {} } :: { any } do
			eq((TimeCard.put(state, 5, "z", bad)), false)
		end
		for i = 1, 500 do
			TimeCard.put(state, 5, `v{i}`, 10)
		end
		eq(TimeCard.played(state, 5), 5350)
		local count = 0
		for _ in state.time do
			count += 1
		end
		ok(count <= 40, `{count} visits`)
		TimeCard.put(state, 5, "v500", 1e9); eq(TimeCard.played(state, 5), 86400)
	end)
	test("a parcel opens at its minute, once, and unopened ones come by themselves", function()
		local state = TimeCard.clean(nil)
		TimeCard.put(state, 5, "a", 299.9); eq(select(2, TimeCard.parcel(state, 5, 1)), "TooSoon")
		TimeCard.put(state, 5, "a", 1200); eq(TimeCard.parcel(state, 5, 1).money, 15); eq(select(2, TimeCard.parcel(state, 5, 1)), "Opened"); eq(TimeCard.parcel(state, 5, 3).supplies.Batteries, 1)
		for _, bad in { 0, 9, 1.5, "1", 0 / 0 } :: { any } do
			eq(select(2, TimeCard.parcel(state, 5, bad)), "Failed")
		end
		local count, left = TimeCard.waiting(state, 5)
		eq(count, 2); eq(left, 600) -- the stamp and parcel 2
		local view = TimeCard.view(state, 5)
		eq(view.parcels[1].state, "open"); eq(view.parcels[2].state, "ready"); eq(view.parcels[4].state, "wait"); eq(view.parcels[4].need, 1800); eq(view.played, 1200)
		eq(select(2, TimeCard.parcel(state, 6, 2)), "TooSoon")
		local _, late = TimeCard.put(state, 6, "a", 1)
		eq(#late, 1); eq(late[1].money, 25); eq(#state.open, 0); eq(TimeCard.view(state, 6).parcels[1].state, "wait")
	end)
	test("nonsense in a save becomes an empty card", function()
		for _, bad in { 5, "x", { at = "x", full = 0 / 0, time = 3, open = { 1, 1, 99, "x" }, ticket = {} }, { at = 99, time = { a = -5 } } } :: { any } do
			local state = TimeCard.clean(bad)
			TimeCard.view(state, 5); ok(TimeCard.punch(state, 5)); ok(#state.open <= 1)
		end
	end)

	-- On a server --------------------------------------------------------------------------------------------------------------------------
	local function lobby(shared: any?): any
		local here = theatre(false)
		if shared then
			here.stores, here.now = shared.stores, shared.now
		end
		here.stand("src/lobby/server/Services/ReturnService.luau", {})
		for _, name in { "Bank", "Clock", "Profile", "Boards", "Ending", "Perks" } do
			here[name] = here.load(`src/common/server/{name}.luau`)
		end
		here.CareerService = here.load("src/lobby/server/Services/CareerService.luau")
		here.CareerService.Init()
		here.Perks.start("Lobby")
		local office = here.Perks.office()
		function here.ask(player: any, ...: any): any
			local args = table.pack(...)
			return here.play(function()
				return office.Career.OnServerInvoke(player, table.unpack(args, 1, args.n))
			end)
		end
		function here.walk(player: any, seconds: number) -- a step every ten seconds
			local x = 0
			for _ = 1, seconds // 10 do
				x = 5 - x
				player.Character:PivotTo(here.CFrame.new(here.Vector3.new(x, 3, 0)))
				here.run(10)
			end
		end
		return here
	end
	local function saved(here: any): any
		return here.stores.Profiles and here.stores.Profiles.User_1
	end
	local START: number
	local function open(seconds: number, shared: any?): any
		local here = lobby(shared)
		-- The pretend clock starts at a fixed time. Find out where in the day that is, by looking for the next midnight.
		if not START then
			local low, high, today = 0, 86400, here.Clock.day()
			local from = here.now
			while high - low > 1 do
				local middle = (low + high) // 2
				here.now = from + middle
				if here.Clock.day() > today then
					high = middle
				else
					low = middle
				end
			end
			here.now = from
			START = 86400 - high - from
		end
		here.now += (seconds - START - here.now) % 86400
		return here
	end
	test("the button knows at once: a stamp, then every parcel at its minute", function()
		local here = open(3600)
		local ann = here.join(1, "Ann"); here.run(3)
		eq(ann:GetAttribute("ClockReady"), 1); eq(ann:GetAttribute("ClockPunch"), true)
		local next = ann:GetAttribute("ClockNext")
		ok(math.abs(next - here.workspace:GetServerTimeNow() - 297) < 3, `{next}`)
		local answer = here.ask(ann, "Punch")
		eq(answer.ok, true); eq(answer.reward.money, 50); eq(ann:GetAttribute("ClockPunch"), nil); eq(answer.clock.card.at, 1); eq(answer.clock.card.stamped, true); eq(ann:GetAttribute("ClockReady"), 0)
		eq(here.ask(ann, "Punch").reason, "Stamped"); eq(here.ask(ann, "Parcel", 1).reason, "TooSoon")
		here.walk(ann, 280)
		eq(ann:GetAttribute("ClockReady"), 0); ok(math.abs(ann:GetAttribute("ClockNext") - next) < 3, "the countdown stays")
		here.walk(ann, 30)
		eq(ann:GetAttribute("ClockReady"), 1)
		eq(saved(here).clock.time ~= nil, true) -- saved because something got ready
		answer = here.ask(ann, "Parcel", 1)
		eq(answer.ok, true); eq(answer.reward.money, 15); eq(answer.clock.parcels[1].state, "open"); eq(here.ask(ann, "Parcel", 1).reason, "Opened")
		eq(ann:GetAttribute("ClockReady"), 0); eq(saved(here).stats.stamps, 1); eq(saved(here).stats.parcels, 1); eq(saved(here).extra, 65); eq(saved(here).xp, 30)
		eq(here.Perks.view(ann).cash, 65); eq(#here.errors, 0)
		eq(saved(here).fresh, nil) -- the clock shows it itself
		local names = {}
		for _, event in here.events do
			names[event[3]] = true
		end
		ok(names.ClockPunch and names.ClockParcel, "analytics")
	end)
	test("nonsense and hurry get nothing", function()
		local here = open(3600)
		local ann = here.join(1, "Ann")
		eq(here.ask(ann, "Punch").reason, "Busy"); here.run(5)
		for _, bad in { "1", 0, 9, 1.5, {}, 0 / 0 } :: { any } do
			eq(here.ask(ann, "Parcel", bad).reason, "Failed"); here.run(3)
		end
		eq(here.ask(ann, "Parcel").reason, "Failed")
		eq(saved(here), nil)
	end)
	test("an answer that gets lost gives the reward once and still shows it", function()
		local here = open(3600)
		local ann = here.join(1, "Ann"); here.walk(ann, 320)
		for _, ask in { { "Punch" }, { "Parcel", 1 } } :: { any } do
			local lost = false
			here.after = function(store)
				if store == "Profiles" and not lost then
					lost = true
					error("the answer got lost")
				end
			end
			local answer = here.ask(ann, table.unpack(ask))
			eq(lost, true); eq(answer.ok, true); ok(answer.reward.money > 0)
		end
		eq(saved(here).extra, 65); eq(saved(here).stats.stamps, 1); eq(saved(here).stats.parcels, 1)
	end)
	test("nothing is given when the store is down", function()
		local here = open(3600)
		local ann = here.join(1, "Ann"); here.run(3)
		here.fail = function(what, store)
			assert(store ~= "Profiles" or what ~= "Update", "pretend outage")
		end
		eq(here.ask(ann, "Punch").reason, "Failed"); eq(saved(here), nil); eq(ann:GetAttribute("ClockReady"), 1)
		here.fail = nil; here.run(5)
		eq(here.ask(ann, "Punch").ok, true)
	end)
	test("two servers stamp the same card and open the same parcel", function()
		local one = open(3600)
		local a = one.join(1, "Ann"); one.walk(a, 320)
		local two = open(3600 + 320, one)
		local number = 0
		two.Perks.ticket = function() -- both pretend servers count their tickets from 1, real ones never have the same
			number += 1
			return `two-{number}`
		end
		local b = two.join(1, "Ann"); two.walk(b, 20)
		eq(one.ask(a, "Punch").ok, true); eq(two.ask(b, "Punch").reason, "Stamped"); eq(one.ask(a, "Parcel", 1).ok, true)
		two.run(3)
		eq(two.ask(b, "Parcel", 1).reason, "Opened"); eq(saved(one).extra, 65)
	end)
	test("somebody asleep stands still until they do something", function()
		local here = open(3600)
		local ann = here.join(1, "Ann"); here.walk(ann, 60)
		here.run(3000)
		local answer = here.ask(ann, "Clock")
		ok(answer.played >= 350 and answer.played <= 370, `{answer.played}`); ok(math.abs(ann:GetAttribute("ClockNext") - here.workspace:GetServerTimeNow() - (600 - answer.played)) <= 4, "the countdown stands still"); eq(answer.left > 0, true)
		here.ask(ann, "Clock"); here.run(60)
		ok(here.ask(ann, "Clock").played <= 370, "a screen that asks is no press")
		here.ask(ann, "Page", "General"); here.run(60)
		ok(here.ask(ann, "Clock").played >= 405, "a press is"); ok(ann:GetAttribute("ClockNext"))
	end)
	test("rejoining and a run in between keep the time", function()
		local here = open(3600)
		local ann = here.join(1, "Ann"); here.walk(ann, 200)
		here.quit(ann); here.run(5)
		local day = here.Clock.day()
		Tally.start(nil); Tally.busy(1, day, 700.4); Tally.busy(1, day - 1, 50)
		Tally.start(Tally.save())
		local career = Tally.close({ 1 })["1"]
		eq(career.clock[tostring(day)], 700); eq(career.n["Day" .. day], nil)
		local record = { run = { id = "r", capsule = "Clock", crew = { 1 }, depth = 1, done = 0 }, items = {}, status = "Returned", at = 1, career = { ["1"] = career } }
		here.play(function()
			for _ = 1, 3 do
				here.Ending.settle(1, "r", 0, {}, here.Ending.summary(record, 0, {}, 1))
			end
		end)
		ann = here.join(1, "Ann"); here.run(3)
		local played = here.ask(ann, "Clock").played
		ok(played >= 895 and played <= 915, `{played}`); eq(ann:GetAttribute("ClockReady"), 3) -- the stamp and two parcels
		eq(here.ask(ann, "Parcel", 2).ok, true)
	end)
	test("midnight: the time of each day counts for its own, and what was ready comes by itself", function()
		local here = open(86400 - 400)
		local ann = here.join(1, "Ann"); here.walk(ann, 380)
		eq(ann:GetAttribute("ClockReady"), 2); eq(here.ask(ann, "Punch").ok, true)
		here.walk(ann, 100)
		local clock = here.ask(ann, "Clock")
		ok(clock.played >= 60 and clock.played <= 100, `{clock.played}`); eq(clock.card.stamped, false); eq(clock.card.at, 1)
		eq(saved(here).extra, 65); eq(saved(here).stats.parcels, 1); eq(saved(here).fresh.money, 15) -- the stamp, and the parcel nobody opened
		eq(ann:GetAttribute("ClockReady"), 1); eq(ann:GetAttribute("ClockPunch"), true); eq(here.ask(ann, "Punch").reward.supplies.Batteries, 2); eq(saved(here).supplies.Batteries, 2)
	end)
	test("a run over midnight brings both days", function()
		local here = open(3600)
		local day = here.Clock.day()
		here.play(function()
			here.Profile.finish(1, "r", { depth = 1, contracts = 1, objectives = 1, value = 0, won = true, career = { xp = 0, clock = { [tostring(day)] = 60, [tostring(day - 1)] = 650 } } })
			here.Profile.finish(1, "q", { depth = 1, contracts = 1, objectives = 1, value = 0, won = true, career = { xp = 0, clock = { [tostring(day - 1)] = 9000, x = 5 } } }) -- too late
		end)
		eq(saved(here).extra, 40); eq(TimeCard.played(TimeCard.clean(saved(here).clock), day), 60)
	end)
	test("a full shelf pays money, a new level is news, and seven days fill the card", function()
		local here = open(3600)
		here.stores.Profiles = { User_1 = { xp = 40, supplies = { Batteries = 8 }, clock = { at = 1, day = 5, full = 0 } } }
		local ann = here.join(1, "Ann"); here.run(3)
		local answer = here.ask(ann, "Punch")
		eq(answer.reward.money, 0); eq(answer.instead, 30); eq(saved(here).supplies.Batteries, 9); eq(saved(here).rewarded, 2); eq(saved(here).fresh.xp, 40); eq(saved(here).fresh.money, Levels.reward(2).money)
		eq(saved(here).extra, 30 + Levels.reward(2).money)
		here.stores.Profiles.User_1.clock.at, here.stores.Profiles.User_1.clock.day = 6, 5
		here.play(function()
			here.Perks.refresh(ann)
		end)
		here.run(5)
		answer = here.ask(ann, "Punch")
		eq(answer.reward.item, "GlowClock"); eq(saved(here).owned.GlowClock, 1); eq(answer.clock.card.full, 1); eq(answer.clock.card.at, 7)
	end)
	test("the server falls over: at most ten minutes are lost", function()
		local here = open(3600)
		local ann = here.join(1, "Ann"); here.walk(ann, 1500)
		local state = TimeCard.clean(saved(here).clock)
		ok(TimeCard.played(state, here.Clock.day()) >= 900, "saved on the way")
	end)
	test("the card may be switched off", function()
		local Settings = require(common.shared.Settings)
		eq(Settings.all({}).ClockCard, true); eq(Settings.clean("ClockCard", false), false)
	end)

	return if #failed == 0 then `{passed} passed, 0 failed` else `{passed} passed, {#failed} failed\n` .. table.concat(failed, "\n")
end
