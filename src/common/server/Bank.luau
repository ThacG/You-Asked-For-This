--!strict
-- Each player's saved money and stash. Coins are all the money somebody ever got and never go down: what they spent stands in
-- Profile, and what is left is the difference. Every payment carries the run ID as a receipt, so paying twice changes nothing.
-- The stash is what somebody brought home in their hands and their locker. It stays there until they sell it in the lobby, without a limit.
-- It is one entry in the store, so a sale is one step: the thing goes and the money comes, or nothing happens. An entry holds 4 MB. That is
-- about 70,000 things, and before it is full the cheapest ones are sold, see Bank.Room.
local Vault = require(script.Parent.Vault)

local Bank = {}

export type Goods = { { k: string, v: number, m: { string }? } } -- kind, value and mutations. The value has the mutations in it already.
export type Kept = { i: number, k: string, v: number, m: { string }?, lock: boolean?, s: number? } -- i: its number in this stash, never used twice. lock: its owner wants to keep it. s: the stand in their office it is on. Both keep it from being sold.
export type Account = { coins: number, receipts: { string }, run: string?, stash: { Kept }, next: number }

Bank.Store = Vault.open("Players") :: Vault.Store
Bank.Room = 3.4e6 -- letters a stash may take in the store, of the 4,194,304 that Roblox allows for everything
Bank.Batch = 5000 -- things in one request to sell or to lock
Bank.Page = 1000 -- things in one answer

local KEPT = 30 -- receipts per player

local function key(userId: number): string
	return `User_{userId}`
end

local function fill(old: any): Account
	local now: any = if type(old) == "table" then table.clone(old) else {} -- what this version does not know stays
	now.coins, now.receipts, now.stash, now.next = now.coins or 0, now.receipts or {}, now.stash or {}, now.next or 1
	return now
end

function Bank.read(userId: number): Account
	return fill(Bank.Store.read(key(userId)))
end

-- Which run this player belongs to, so the lobby can find it after a crash.
function Bank.enlist(userId: number, runId: string)
	Bank.Store.change(key(userId), function(old)
		local account = fill(old)
		account.run = runId
		return account
	end, { userId })
end

-- About how many letters a thing takes in the store.
local function size(thing: Kept): number
	local letters = 26 + #thing.k + #tostring(thing.i) + #tostring(thing.v) + (if thing.lock then 12 else 0) + (if thing.s then 8 else 0)
	for _, mutation in thing.m or {} do
		letters += #mutation + 3
	end
	return letters + (if thing.m then 7 else 0)
end

local function kept(thing: Kept): boolean
	return thing.lock == true or thing.s ~= nil
end

-- Makes room before the entry gets too large: sells the cheapest things, and what its owner wants to keep only when nothing else is left.
local function tidy(account: Account)
	local letters = 0
	for _, thing in if #account.stash > 5000 then account.stash else {} do
		letters += size(thing)
	end
	if letters <= Bank.Room then
		return
	end
	local order = table.clone(account.stash)
	table.sort(order, function(a, b)
		local x, y = kept(a), kept(b)
		return if x ~= y then y elseif a.v ~= b.v then a.v < b.v else a.i < b.i
	end)
	local gone: { [number]: boolean } = {}
	for _, thing in order do
		if letters <= Bank.Room * 0.95 then -- a little more, so that this does not happen every time
			break
		end
		letters -= size(thing)
		account.coins += thing.v
		gone[thing.i] = true
	end
	local left = {}
	for _, thing in account.stash do
		if not gone[thing.i] then
			table.insert(left, thing)
		end
	end
	account.stash = left
end

-- Pays once per run. Returns false when this run was already paid.
function Bank.pay(userId: number, runId: string, amount: number, goods: Goods?): boolean
	local paid = false
	Bank.Store.change(key(userId), function(old)
		local account = fill(old)
		account.stash, account.receipts = table.clone(account.stash), table.clone(account.receipts)
		paid = table.find(account.receipts, runId) == nil
		if not paid then
			return nil
		end
		account.coins += math.max(0, math.floor(amount))
		for _, thing in goods or {} do
			table.insert(account.stash, { i = account.next, k = thing.k, v = math.max(0, math.floor(thing.v)), m = thing.m })
			account.next += 1
		end
		tidy(account)
		table.insert(account.receipts, runId)
		while #account.receipts > KEPT do
			table.remove(account.receipts, 1)
		end
		if account.run == runId then
			account.run = nil
		end
		return account
	end, { userId })
	return paid
end

-- Sells what has these numbers. Numbers that are not in the stash are ignored, so selling twice pays once. So are things that are locked or
-- stand in the office. factor: a better price.
-- Returns what it brought in, how many things went, and the account afterwards.
function Bank.sell(userId: number, numbers: { number }, factor: number?): (number, number, Account, { Kept })
	local wanted: { [number]: boolean } = {}
	for _, number in numbers do
		wanted[number] = true
	end
	local earned, count = 0, 0
	local gone: { Kept } = {}
	local seen: Account
	Bank.Store.change(key(userId), function(old)
		earned, count, gone = 0, 0, {}
		local now = fill(old)
		seen = now
		local left = {}
		for _, thing in now.stash do
			if wanted[thing.i] and not kept(thing) then
				earned += thing.v
				count += 1
				table.insert(gone, thing)
			else
				table.insert(left, thing)
			end
		end
		if count == 0 then
			return nil
		end
		earned = math.floor(earned * math.clamp(factor or 1, 1, 2) + 0.5)
		now.stash = left
		now.coins += earned
		return now
	end, { userId })
	return earned, count, seen, gone
end

-- Changes marks on things in this stash. how: gets a copy of each thing, and returns whether it changed something.
local function mark(userId: number, how: (Kept) -> boolean, check: ((Account) -> string?)?): (string?, Account)
	local why: string?
	local seen: Account
	Bank.Store.change(key(userId), function(old)
		local now, any = fill(old), false
		seen, why = now, if check then check(now) else nil
		if why then
			return nil
		end
		local list = table.create(#now.stash)
		for index, thing in now.stash do
			local copy = table.clone(thing)
			local new = how(copy)
			any = any or new
			list[index] = if new then copy else thing
		end
		now.stash = list
		return if any then now else nil
	end, { userId })
	return why, seen
end

-- Locked things cannot be sold until they are unlocked. Numbers that are not in the stash are ignored.
function Bank.lock(userId: number, numbers: { number }, on: boolean): Account
	local wanted: { [number]: boolean } = {}
	for _, number in numbers do
		wanted[number] = true
	end
	return (select(2, mark(userId, function(thing)
		local change = wanted[thing.i] == true and (thing.lock == true) ~= on
		if change then
			thing.lock = if on then true else nil
		end
		return change
	end)))
end

-- Puts a thing of theirs on a stand in their office, or takes it away. What stood there goes back into the stash. Returns why not, or nil.
function Bank.show(userId: number, number: number, stand: number?): (string?, Account)
	return mark(userId, function(thing)
		local before = thing.s
		if thing.i == number then
			thing.s = stand
		elseif stand and thing.s == stand then
			thing.s = nil
		end
		return thing.s ~= before
	end, function(account)
		for _, thing in account.stash do
			if thing.i == number then
				return nil
			end
		end
		return "NotYours"
	end)
end

-- What stands in the office, by stand. stands: how many they have.
function Bank.shown(account: Account, stands: number): { { s: number, k: string, v: number, m: { string }? } }
	local list = {}
	for _, thing in account.stash do
		if thing.s and thing.s <= stands then
			table.insert(list, { s = thing.s, k = thing.k, v = thing.v, m = thing.m })
		end
	end
	table.sort(list, function(a, b)
		return a.s < b.s
	end)
	return list
end

-- One part of the stash, newest first. from: the number to go on from. Returns the things and where the next part begins, nil at the end.
-- Numbers stay the same when something is sold in between, so nothing is left out.
function Bank.page(account: Account, from: number?): ({ Kept }, number?)
	local list = {}
	for index = #account.stash, 1, -1 do
		local thing = account.stash[index]
		if not from or thing.i <= from then
			if #list == Bank.Page then
				return list, thing.i
			end
			table.insert(list, thing)
		end
	end
	return list, nil
end

return Bank
