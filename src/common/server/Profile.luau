--!strict
-- What a player owns, wears, has set and has done. Everything here is one entry per player, and every change reads the newest state and
-- writes it in one step. So the lobby and a run may take turns in any order, and nothing is ever written back from an old copy.
-- Money: Bank's coins are all somebody ever earned, this profile knows what they spent. The difference is what they have. A purchase
-- changes this entry only, so the money goes and the thing comes together, or nothing happens. Bank's old code never sees any of it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bank = require(script.Parent.Bank)
local Settings = require(ReplicatedStorage.Common.Settings)
local Shop = require(ReplicatedStorage.Common.Shop)
local Vault = require(script.Parent.Vault)

local Profile = {}

export type Summary = { depth: number, contracts: number, objectives: number, value: number, won: boolean, find: number? } -- one run of one player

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
		if not how(now) then
			return nil
		end
		sweep(now)
		now.rev += 1
		return now
	end, { userId })
	return Shop.fill(now)
end

function Profile.read(userId: number): Shop.Profile
	return Shop.fill(Profile.Store.read(key(userId)))
end

function Profile.purse(profile: Shop.Profile, coins: number): number
	return math.max(0, coins - profile.spent)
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

function Profile.bag(userId: number, id: any, on: any): (string?, Shop.Profile)
	local reason: string?
	local profile = change(userId, function(now)
		reason = Shop.setBag(now, id, on)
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

local function whole(number: any): number
	return if type(number) == "number" and number == number then math.clamp(math.floor(number), 0, 1e12) else 0
end

-- The statistics of one finished run, once per run. Returns false when it is in there already.
function Profile.finish(userId: number, runId: string, summary: Summary): (boolean, Shop.Profile)
	local new = false
	local profile = change(userId, function(now)
		new = table.find(now.receipts, runId) == nil
		if not new then
			return false
		end
		local stats = now.stats
		stats.depth = math.max(stats.depth, whole(summary.depth))
		stats.contracts += whole(summary.contracts)
		stats.objectives += whole(summary.objectives)
		stats.bestRun = math.max(stats.bestRun, whole(summary.value))
		stats.bestFind = math.max(stats.bestFind, whole(summary.find))
		stats.runs += 1
		stats.wins += if summary.won then 1 else 0
		table.insert(now.receipts, runId)
		while #now.receipts > KEPT do
			table.remove(now.receipts, 1)
		end
		return true
	end)
	return new, profile
end

-- Takes the bagged supplies along. The same run always gets the same pack, also on another server or after coming back.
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

-- Something they have turned out to be worth more than their best find so far.
function Profile.found(userId: number, value: number): Shop.Profile
	return change(userId, function(now)
		local better = whole(value) > now.stats.bestFind
		if better then
			now.stats.bestFind = whole(value)
		end
		return better
	end)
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
