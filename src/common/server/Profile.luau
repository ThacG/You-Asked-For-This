--!strict
-- What a player owns, wears, has set and has done. Everything here is one entry per player, and every change reads the newest state and
-- writes it in one step. So the lobby and a run may take turns in any order, and nothing is ever written back from an old copy.
-- Money: Bank's coins are all somebody ever earned on runs, extra is what they were given in here, for levels and the like, and spent is
-- what is gone. The rest is what they have. A purchase
-- changes this entry only, so the money goes and the thing comes together, or nothing happens. Bank's old code never sees any of it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Awards = require(ReplicatedStorage.Common.Awards)
local Bank = require(script.Parent.Bank)
local Chapters = require(script.Parent.Chapters)
local Daily = require(ReplicatedStorage.Common.Daily)
local Index = require(ReplicatedStorage.Common.Index)
local Levels = require(ReplicatedStorage.Common.Levels)
local Likes = require(ReplicatedStorage.Common.Likes)
local Quests = require(ReplicatedStorage.Common.Quests)
local Rows = require(ReplicatedStorage.Common.Rows)
local Settings = require(ReplicatedStorage.Common.Settings)
local Shop = require(ReplicatedStorage.Common.Shop)
local Stats = require(ReplicatedStorage.Common.Stats)
local TimeCard = require(ReplicatedStorage.Common.TimeCard)
local Vault = require(script.Parent.Vault)

local Profile = {}

export type Summary = { depth: number, contracts: number, objectives: number, value: number, won: boolean, career: any? } -- one run of one player. career: from Tally, see the run

Profile.Store = Vault.open("Profiles") :: Vault.Store

local KEPT = 30 -- runs whose receipts are remembered

local function key(userId: number): string
	return `User_{userId}`
end

-- Gifts: seconds a wish counts, seconds it keeps out a wish for somebody else, seconds nobody else can give the same, finished gifts that
-- are remembered
local OPEN, WAIT, HOLD, DONE = 3600, 300, 60, 50

-- What has run out names somebody else, so it goes with the next save, whatever that is about.
local function sweep(now: Shop.Profile)
	for list, most in { [now.giving :: any] = OPEN, [now.held :: any] = HOLD } do
		for pass, entry in table.clone(list) do
			if os.time() - (tonumber(entry.at) or 0) >= most then
				list[pass] = nil
			end
		end
	end
end

-- how gets a copy it may change, and returns whether it did. It can run several times, so it must not touch anything else.
local function change(userId: number, how: (Shop.Profile) -> boolean): Shop.Profile
	local now: Shop.Profile
	Profile.Store.change(key(userId), function(old)
		now = Shop.fill(old)
		local before = now.fresh
		if not how(now) then
			return nil
		end
		sweep(now)
		now.rev += 1
		if now.fresh and now.fresh ~= before then
			now.fresh.rev = now.rev
		end
		return now
	end, { userId })
	return Shop.fill(now)
end

function Profile.read(userId: number): Shop.Profile
	return Shop.fill(Profile.Store.read(key(userId)))
end

function Profile.purse(profile: Shop.Profile, coins: number): number
	return math.max(0, coins + profile.extra - profile.spent)
end

-- All the money they ever got.
function Profile.earned(profile: Shop.Profile, coins: number): number
	return coins + profile.extra
end

local function whole(number: any): number
	return if type(number) == "number" and number == number then math.clamp(math.floor(number), 0, 1e12) else 0
end

-- The way up ---------------------------------------------------------------------------------------------------------------------------
-- Everything below happens inside one change of one profile: the experience, the levels it brings and what they pay are saved together or
-- not at all. So nobody has to collect a reward, and no reward can come twice.

-- What was not shown to them yet. Screens clear it with Profile.seen.
local function news(now: Shop.Profile): any
	local fresh = if type(now.fresh) == "table" then table.clone(now.fresh) else { xp = now.xp or 0, money = 0 }
	for _, list in { "entries", "items", "awards", "quests" } do
		fresh[list] = if type(fresh[list]) == "table" then table.clone(fresh[list]) else {}
	end
	now.fresh = fresh
	return fresh
end

local function give(now: Shop.Profile, fresh: any, items: { string }?, supplies: { [string]: number }?, money: number)
	for _, id in items or {} do
		money += Shop.give(now, id)
		table.insert(fresh.items, id)
	end
	for id, count in supplies or {} do
		money += Shop.give(now, id, count)
	end
	now.extra += money
	fresh.money += money
end

-- Experience, and every level it is enough for.
local function climb(now: Shop.Profile, xp: number)
	local fresh = news(now)
	now.xp = (now.xp or 0) + xp
	for step = now.rewarded + 1, Levels.steps(now.xp) do
		local reward = Levels.reward(step)
		give(now, fresh, reward.items, reward.supplies, reward.money)
		now.rewarded = step
	end
end

-- Somebody who played before there were levels. Returns whether that was new.
local function wake(now: Shop.Profile): boolean
	if now.xp then
		return false
	end
	now.xp = 0
	local start = Levels.start(now.stats)
	if start > 0 then -- somebody new has no news
		climb(now, start)
	end
	now.index = Index.clean(now.index)
	return true
end

-- Entries of the index: how many and the best value of each. raise: they may have been counted before.
local function learn(now: Shop.Profile, entries: { [string]: { number } }, raise: boolean): boolean
	local fresh, day, xp, new = nil, Index.day(os.time()), 0, false
	for id, row in entries do
		local put = if raise then Index.raise else Index.add
		if type(row) == "table" and put(now.index, id, math.min(whole(row[1]), 1e6), whole(row[2]), day) then
			fresh = fresh or news(now)
			local prize = Index.prize(id)
			xp += prize.xp
			give(now, fresh, nil, nil, prize.money)
			table.insert(fresh.entries, id)
			new = true
		end
	end
	for _, id in Index.earned(now.index) do
		if (now.owned[id] or 0) == 0 then -- never paid out in money: whoever has it got it here
			give(now, news(now), { id }, nil, 0)
			new = true
		end
	end
	if xp > 0 then
		climb(now, xp)
	end
	return new
end

-- The reward of the time clock. The screen of the clock shows it, so it is no news. Returns what came in money because
-- there was no room for the thing itself.
local function earn(now: Shop.Profile, reward: TimeCard.Reward): number
	if not now.xp then
		wake(now)
	end
	local before = now.extra
	give(now, { items = {}, money = 0 }, if reward.item then { reward.item } else nil, reward.supplies, reward.money)
	return now.extra - before - reward.money
end

-- Time played, by day. visit: the stay in the lobby or the run. Parcels of a day that is over, ready but never opened, are handed over.
local function spend(now: Shop.Profile, state: TimeCard.State, visit: string, days: { [any]: number }): boolean
	local list, any = {}, false
	for day, seconds in days do
		local number = tonumber(day)
		if number and type(seconds) == "number" then
			table.insert(list, { number, seconds })
		end
	end
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	for _, one in list do
		local new, late = TimeCard.put(state, one[1], visit, one[2])
		any = any or new
		for _, reward in late do
			earn(now, reward)
			news(now).money += reward.money
			now.stats.parcels = whole(now.stats.parcels) + 1
		end
	end
	if any then
		now.clock = state
	end
	return any
end

-- One finished run on the way up. Only called for a run that is not in the receipts.
-- What there is to wear for every chapter of the story they finished. owed: only ask. Returns whether anything was missing. Also later, for
-- somebody whose run was settled by a server that did not know the chapters.
local function wardrobe(now: Shop.Profile, owed: boolean?): boolean
	local progress, any = Chapters.clean((now :: any).story), false
	for number, chapter in if next(progress.done) then Chapters.list() else {} do
		if Chapters.done(progress, number) > 0 and (now.owned[chapter.wear] or 0) == 0 and Rows.good(chapter.wear) then
			any = true
			if not owed then
				now.owned[chapter.wear] = 1
			end
		end
	end
	return any
end

local function career(now: Shop.Profile, one: any, runId: string)
	local stats = now.stats
	for what, count in if type(one.n) == "table" then one.n else {} do
		local id = Stats.Of[what]
		if id then
			stats[id] = whole(stats[id]) + math.min(whole(count), 1e7)
		end
	end
	local won, lost = whole(one.won), whole(one.lost)
	stats.lost = whole(stats.lost) + lost
	stats.row = whole(stats.row) + won
	stats.rowBest = math.max(whole(stats.rowBest), stats.row)
	stats.row = if lost > 0 then 0 else stats.row
	stats.home = whole(stats.home) + whole(one.home)
	local places = if type(stats.places) == "table" then table.clone(stats.places) else {}
	for place, count in if type(one.places) == "table" then one.places else {} do
		places[place] = whole(places[place]) + whole(count)
	end
	stats.places = places
	local best = one.best
	if type(best) == "table" and type(best.k) == "string" and whole(best.v) > (if now.best then now.best.v else 0) then
		now.best = { k = best.k, v = whole(best.v), m = best.m }
		stats.bestFind = math.max(stats.bestFind, whole(best.v))
	end
	local fresh = news(now)
	for _, id in if type(one.awards) == "table" then one.awards else {} do
		if Awards.Rows[id] then
			now.awards[id] = whole(now.awards[id]) + 1
			stats.awards = whole(stats.awards) + 1
			table.insert(fresh.awards, id)
			if #fresh.awards > 40 then
				table.remove(fresh.awards, 1)
			end
		end
	end
	local xp, daily = math.min(whole(one.xp), 50000), one.daily
	if type(daily) == "table" and type(daily.day) == "number" then
		local state = Daily.clean(now.daily)
		local reward = Daily.finish(state, whole(daily.day), whole(daily.score))
		now.daily = state :: any
		stats.streakBest = math.max(whole(stats.streakBest), state.streak)
		if reward then
			give(now, fresh, nil, reward.supplies, reward.money)
			fresh.daily = { day = state.day, streak = state.streak, money = reward.money, xp = reward.xp }
			xp += reward.xp
		end
	end
	if type(one.story) == "table" then
		(now :: any).story = Chapters.take(Chapters.clean((now :: any).story), one.story)
		wardrobe(now)
	end
	climb(now, xp)
	learn(now, if type(one.index) == "table" then one.index else {}, false)
	for _, id in Quests.count(now.quests, one, stats, now.index) do -- last: some count what was learned just now
		table.insert(news(now).quests, id)
	end
	if type(one.clock) == "table" then
		spend(now, TimeCard.clean(now.clock), runId, one.clock)
	end
end

-- Studio only: as if they had worked their way up to this level, with everything it brings. Never down.
function Profile.practice(userId: number, level: number): Shop.Profile
	assert(Vault.IsStandIn, "only for practice")
	return change(userId, function(now)
		wake(now)
		local missing = Levels.at(math.clamp(math.floor(level), 1, Levels.Most)) - (now.xp or 0)
		if missing <= 0 then
			return false
		end
		climb(now, missing)
		return true
	end)
end

-- Studio only: so far with a quest, in the unit of its card.
function Profile.practiceQuest(userId: number, id: string, count: number): Shop.Profile
	assert(Vault.IsStandIn, "only for practice")
	return change(userId, function(now)
		local row = Quests.Rows[id]
		if not row or count <= 0 then
			return false
		end
		now.quests[id] = math.min(count, row.need) * (row.per or 1)
		return true
	end)
end

-- What they own already belongs in the index, and whoever played before there were levels gets theirs. Safe to call every time they come:
-- it only writes when something is new. stash: from the Bank. known: the profile as it was just read.
function Profile.welcome(userId: number, stash: { Bank.Kept }, known: Shop.Profile): Shop.Profile
	local seen: { [string]: { number } } = {}
	for _, thing in stash do
		local entries = { Index.item(thing.k) or "" }
		for _, mutation in thing.m or {} do
			table.insert(entries, "M" .. mutation)
		end
		for _, id in entries do
			if Index.Rows[id] then
				local row = seen[id] or { 0, 0 }
				row[1], row[2] = row[1] + 1, math.max(row[2], thing.v)
				seen[id] = row
			end
		end
	end
	for id, grade in known.owned do
		local entry = if grade > 0 then Index.gear(id) else nil
		if entry then
			seen[entry] = { 1, 0 }
		end
	end
	local any = known.xp == nil and Levels.start(known.stats) > 0 -- somebody new has nothing to catch up on
	for id in seen do
		any = any or known.index[id] == nil
	end
	if not any and not wardrobe(known, true) then
		return known
	end
	return change(userId, function(now)
		local new, missing = wake(now), {}
		new = wardrobe(now) or new
		for id, row in seen do
			missing[id] = if now.index[id] then nil else row
		end
		return learn(now, missing, true) or new
	end)
end

-- They have seen what was new, as it stood at rev. Something that came later stays.
function Profile.seen(userId: number, rev: number): Shop.Profile
	return change(userId, function(now)
		if not now.fresh or now.fresh.rev ~= rev then
			return false
		end
		now.fresh = nil
		return true
	end)
end

-- Seconds in the lobby. visit: new for every visit, seconds: since it began, so writing it twice counts once. days: the seconds they were
-- busy, by UTC day, for the time clock.
function Profile.stayed(userId: number, visit: string, seconds: number, days: { [number]: number }?): Shop.Profile
	return change(userId, function(now)
		local ticked = spend(now, TimeCard.clean(now.clock), visit, days or {})
		local old = if type(now.visit) == "table" and now.visit.id == visit then whole(now.visit.s) else 0
		local more = math.min(whole(seconds), 7 * 86400) - old
		if more <= 0 then
			return ticked
		end
		now.visit = { id = visit, s = old + more }
		now.stats.lobbyTime = whole(now.stats.lobbyTime) + more
		return true
	end)
end

-- A button of the time clock. what: nil for the stamp of the day, or the number of a parcel. visit, days: the time that is not saved yet.
-- ticket: new for every press, so a lost answer neither pays twice nor loses the reward on the screen.
-- Returns the reward, or nil and why not, then the profile, and the money that came instead of things without room.
function Profile.clock(userId: number, what: number?, day: number, visit: string, days: { [number]: number }, ticket: string): (TimeCard.Reward?, string?, Shop.Profile, number)
	local reward: TimeCard.Reward?, why: string?, instead: number = nil, nil, 0
	local profile = change(userId, function(now)
		local state = TimeCard.clean(now.clock)
		if state.ticket == ticket then
			return false -- the first try was saved after all
		end
		local ticked = spend(now, state, visit, days)
		if what then
			reward, why = TimeCard.parcel(state, day, what)
		else
			reward, why = TimeCard.punch(state, day)
		end
		if not reward then
			return ticked
		end
		instead = earn(now, reward)
		local count = if what then "parcels" else "stamps"
		now.stats[count] = whole(now.stats[count]) + 1
		state.ticket = ticket
		now.clock = state
		return true
	end)
	return reward, why, profile, instead
end

Profile.Lesson = { money = 150 } -- for finishing the tutorial, once
local LESSONS = { offered = true, begun = true, done = true }

-- The tutorial writes this and nothing else. Returns whether it was new, and pays for "done" the first time.
function Profile.lesson(userId: number, step: string): (boolean, Shop.Profile)
	assert(LESSONS[step], "no such step")
	local new = false
	local profile = change(userId, function(now)
		new = now.tutorial[step] ~= true
		local room = now.tutorial.room
		if step == "done" then
			now.tutorial.room = nil -- the next tour starts at the door again
		end
		if not new then
			return step == "done" and room ~= nil
		end
		now.tutorial[step] = true
		if step == "done" and not now.tutorial.paid then
			now.tutorial.paid = true
			wake(now)
			give(now, news(now), nil, nil, Profile.Lesson.money)
		end
		return true
	end)
	return new, profile
end

-- How many rooms of the tutorial they have finished, so that they can go on there.
function Profile.lessonRoom(userId: number, room: number)
	change(userId, function(now)
		if now.tutorial.room == room then
			return false
		end
		now.tutorial.room = room
		return true
	end)
end

-- Returns why not, or nil when it is theirs now. ticket: new for every press of the button. When Roblox saved the purchase but the answer
-- got lost, the next try finds the ticket and does not charge again.
function Profile.buy(userId: number, id: any, have: any, ticket: string): (string?, Shop.Profile, number)
	local coins = Bank.read(userId).coins -- can only be too low, never too high
	local reason: string?
	local profile = change(userId, function(now)
		reason = nil
		if now.last == ticket then
			return false
		end
		reason = Shop.buy(now, Profile.purse(now, coins), id, have)
		if reason then
			return false
		end
		now.last = ticket
		local entry = Index.gear(id)
		if entry and not now.index[entry] then
			wake(now)
			learn(now, { [entry] = { 1, 0 } }, true)
		end
		return true
	end)
	return reason, profile, coins
end

function Profile.equip(userId: number, slot: any, id: any, passes: { [string]: boolean }): (string?, Shop.Profile)
	local reason: string?
	local profile = change(userId, function(now)
		reason = Shop.equip(now, slot, id, passes)
		return reason == nil
	end)
	return reason, profile
end

-- A thumbs up for somebody's office. Returns why not, or nil, and the profile of its owner. day: in UTC.
function Profile.like(ownerId: number, visitorId: number, day: number): (string?, Shop.Profile)
	local reason: string?
	local profile = change(ownerId, function(now)
		local likes, why = Likes.give(now.likes, ownerId, visitorId, day)
		reason = why
		now.likes = likes or now.likes
		return likes ~= nil
	end)
	return reason, profile
end

-- Remembers small things for the Extras: no money, no experience, and not part of the index. goods: rewards that only they know, see Rows.
-- Returns what was new of ids.
local MARKS = 80
function Profile.mark(userId: number, ids: { string }, day: number, goods: { string }?): ({ string }, Shop.Profile)
	local new: { string } = {}
	local profile = change(userId, function(now)
		new = {}
		local count, got = 0, false
		for _ in now.marks do
			count += 1
		end
		for _, id in ids do
			if not now.marks[id] and count < MARKS then
				now.marks[id] = day
				count += 1
				table.insert(new, id)
			end
		end
		for _, id in goods or {} do
			if Rows.good(id) and (now.owned[id] or 0) == 0 then
				now.owned[id], got = 1, true
			end
		end
		return #new > 0 or got
	end)
	return new, profile
end

-- slot: 1 or 2. id: an item, or false for nothing.
function Profile.item(userId: number, slot: any, id: any): (string?, Shop.Profile)
	local reason: string?
	local profile = change(userId, function(now)
		reason = Shop.setItem(now, slot, id)
		return reason == nil
	end)
	return reason, profile
end

-- The same for an ability.
function Profile.skill(userId: number, slot: any, id: any): (string?, Shop.Profile)
	local reason: string?
	local profile = change(userId, function(now)
		reason = Shop.setSkill(now, slot, id)
		return reason == nil
	end)
	return reason, profile
end

-- Only the settings that were changed, so two servers do not undo each other.
function Profile.settings(userId: number, list: { [string]: any }): Shop.Profile
	return change(userId, function(now)
		local any = false
		for id, value in list do
			local setting, good = Settings.get(id), Settings.clean(id, value)
			if setting and good ~= nil then
				local new: any = good
				if good == setting.default then
					new = nil
				end
				any = any or now.settings[id] ~= new
				now.settings[id] = new
			end
		end
		return any
	end)
end

-- The statistics of one finished run, once per run. Returns false when it is in there already.
function Profile.finish(userId: number, runId: string, summary: Summary): (boolean, Shop.Profile)
	local new = false
	local profile = change(userId, function(now)
		new = table.find(now.receipts, runId) == nil
		if not new then
			return false
		end
		wake(now) -- before the new numbers, so that this run does not count twice
		local stats = now.stats
		stats.depth = math.max(stats.depth, whole(summary.depth))
		stats.contracts += whole(summary.contracts)
		stats.objectives += whole(summary.objectives)
		stats.bestRun = math.max(stats.bestRun, whole(summary.value))
		stats.runs += 1
		stats.wins += if summary.won then 1 else 0
		if type(summary.career) == "table" then
			career(now, summary.career, runId)
		end
		table.insert(now.receipts, runId)
		while #now.receipts > KEPT do
			table.remove(now.receipts, 1)
		end
		return true
	end)
	return new, profile
end

-- Takes what is in the item slots along. The same run always gets the same pack, also on another server or after coming back.
function Profile.pack(userId: number, runId: string, passes: { [string]: boolean }): Shop.Profile
	local function count(pack: Shop.Pack?): number
		local kinds = 0
		for _ in if pack and pack.run == runId then pack.items else {} do
			kinds += 1
		end
		return kinds
	end
	return change(userId, function(now)
		local new, before = now.pack == nil or now.pack.run ~= runId, count(now.pack)
		return count(Shop.pack(now, runId, passes)) > before or new
	end)
end

function Profile.use(userId: number, runId: string, id: string): boolean
	local used = false
	change(userId, function(now)
		used = Shop.use(now, runId, id)
		return used
	end)
	return used
end

-- Gifts ------------------------------------------------------------------------------------------------------------------------------
-- A gift touches two profiles, which cannot be saved in one step. So each side decides once and remembers the ticket: the buyer who it is
-- for, the receiver whether they take it. Every step may be repeated, on any server. GiftDesk puts them in order.
-- pass: its number as text. ticket: the receipt of Roblox, or "credit:" and a number of ours.

-- The newest state. read may be a few seconds behind, because Roblox remembers what a server has read.
-- An excuse the crew wrote, under its short name, see Excuse. Only the last ones are kept.
function Profile.excuse(userId: number, short: string): Shop.Profile
	return change(userId, function(now)
		local list = { short }
		for _, old in (now :: any).excuses do
			if old ~= short and #list < 20 then
				table.insert(list, old)
			end
		end
		(now :: any).excuses = list
		return true
	end)
end

function Profile.look(userId: number): Shop.Profile
	return change(userId, function()
		return false
	end)
end

-- Keeps this pass of the receiver for one giver for a minute. Returns why not, or nil.
function Profile.hold(userId: number, pass: string, by: number): string?
	local reason: string?
	change(userId, function(now)
		reason = nil
		local held = now.held[pass]
		if now.gifts[pass] then
			reason = "GiftHas"
		elseif held and held.by ~= by and os.time() - held.at < HOLD then
			reason = "GiftBusy"
		else
			now.held[pass] = { by = by, at = os.time() }
		end
		return reason == nil
	end)
	return reason
end

function Profile.release(userId: number, pass: string, by: number)
	change(userId, function(now)
		local held = now.held[pass]
		if not held or held.by ~= by then
			return false
		end
		now.held[pass] = nil
		return true
	end)
end

-- Who the buyer is about to give this to. Saved before the window opens, because the receipt does not say it. A wish for somebody else that
-- is only a few minutes old may be paid already, with its receipt on the way, so it is not replaced. Returns why not, or nil.
function Profile.wish(userId: number, pass: string, to: number): string?
	local reason: string?
	change(userId, function(now)
		local old = now.giving[pass]
		reason = if old and old.to ~= to and os.time() - (tonumber(old.at) or 0) < WAIT then "GiftWait" else nil
		if reason then
			return false
		end
		now.giving[pass] = { to = to, at = os.time() }
		return true
	end)
	return reason
end

-- Nothing was bought. Only the wish for this person goes.
function Profile.unwish(userId: number, pass: string, to: number)
	change(userId, function(now)
		local old = now.giving[pass]
		if not old or old.to ~= to then
			return false
		end
		now.giving[pass] = nil
		return true
	end)
end

-- Forgets the oldest finished gifts. Never an open one, and never the one that was finished just now.
local function tidy(now: Shop.Profile, newest: string)
	local done = {}
	for ticket, order in now.orders do
		if order.state ~= "open" and ticket ~= newest then
			table.insert(done, ticket)
		end
	end
	table.sort(done, function(a, b)
		local x, y = now.orders[a].at, now.orders[b].at
		return if x == y then a < b else x < y
	end)
	for index = 1, #done - (DONE - 1) do
		now.orders[done[index]] = nil
	end
end

local function finished(now: Shop.Profile, ticket: string, pass: string, sent: boolean)
	now.orders[ticket] = { pass = pass, state = if sent then "sent" else "credit", at = os.time() }
	if not sent then
		now.credits[pass] = (now.credits[pass] or 0) + 1
	end
	tidy(now, ticket)
end

-- A paid receipt: turns the wish into an order, once. Without a wish it becomes a credit. Returns the order and whether it is new.
function Profile.claim(userId: number, ticket: string, pass: string): (Shop.Order, boolean, Shop.Profile)
	local new = false
	local profile = change(userId, function(now)
		if now.orders[ticket] then
			return false
		end
		new = true
		local wish = now.giving[pass]
		now.giving[pass] = nil
		if wish and type(wish.to) == "number" and os.time() - (tonumber(wish.at) or 0) < OPEN then
			now.orders[ticket] = { pass = pass, to = wish.to, state = "open", at = os.time() }
		else
			finished(now, ticket, pass, false)
		end
		return true
	end)
	return profile.orders[ticket], new, profile
end

-- Takes one credit and makes an order of it, in one step. Returns false when there is none.
function Profile.spend(userId: number, ticket: string, pass: string, to: number): (boolean, Shop.Profile)
	local good = false
	local profile = change(userId, function(now)
		local count = now.credits[pass] or 0
		good = now.orders[ticket] ~= nil or count > 0
		if now.orders[ticket] or count < 1 then
			return false
		end
		now.credits[pass] = if count > 1 then count - 1 else nil
		now.orders[ticket] = { pass = pass, to = to, state = "open", at = os.time() }
		return true
	end)
	return good, profile
end

-- The receiver's side. owns: whether they have the pass from Roblox, nil when Roblox did not say. Returns true when the gift is theirs,
-- false when they had the pass already, and nil when that cannot be told yet. What was said once about a ticket stays.
function Profile.receive(userId: number, ticket: string, pass: string, from: number, owns: boolean?): (boolean?, Shop.Profile)
	local answer: boolean?
	local profile = change(userId, function(now)
		local gift = now.gifts[pass]
		if gift and gift.ticket == ticket then
			answer = true
			return false
		elseif table.find(now.turned, ticket) then
			answer = false
			return false
		elseif not gift and owns == nil then
			answer = nil
			return false
		end
		answer = not gift and not owns
		if answer then
			now.gifts[pass] = { from = from, ticket = ticket, at = os.time(), seen = false }
		else
			table.insert(now.turned, ticket)
			while #now.turned > DONE do
				table.remove(now.turned, 1)
			end
		end
		if answer or (now.held[pass] and now.held[pass].by == from) then
			now.held[pass] = nil
		end
		return true
	end)
	return answer, profile
end

-- The buyer's side afterwards. A gift that was not taken comes back as a credit. Returns whether this was still open.
function Profile.close(userId: number, ticket: string, sent: boolean): (boolean, Shop.Profile)
	local new = false
	local profile = change(userId, function(now)
		local order = now.orders[ticket]
		if not order or order.state ~= "open" then
			return false
		end
		new = true
		finished(now, ticket, order.pass, sent)
		return true
	end)
	return new, profile
end

-- The gifts nobody has told them about, once. card: new for every look. When the save worked but its answer got lost, the next try finds it
-- and still returns those gifts.
function Profile.unwrap(userId: number, card: string): ({ { pass: string, from: number? } }, Shop.Profile)
	local list: { { pass: string, from: number? } } = {}
	local givers: { [string]: number? } = {}
	local profile = change(userId, function(now)
		local found, any = {}, false
		for pass, gift in now.gifts do
			if not gift.seen then
				givers[pass] = gift.from
				gift.seen, gift.from, gift.card, any = true, nil, card, true
			end
			if gift.card == card then
				table.insert(found, { pass = pass, from = givers[pass] })
			end
		end
		list = found
		return any
	end)
	return list, profile
end

-- What the leaderboards know now.
function Profile.posted(userId: number, scores: { [string]: number }): Shop.Profile
	return change(userId, function(now)
		local any = false
		for board, score in scores do
			local before = now.posted[board] or -1
			if before < score or (board == "Money" and before ~= score) then
				now.posted[board], any = score, true
			end
		end
		return any
	end)
end

return Profile
