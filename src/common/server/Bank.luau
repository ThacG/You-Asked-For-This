--!strict
-- Each player's saved money and stash. Coins are all the money somebody ever got and never go down: what they spent stands in
-- Profile, and what is left is the difference. Every payment carries the run ID as a receipt, so paying twice changes nothing.
-- The stash is what somebody brought home in their hands and their locker. It stays there until they sell it in the lobby.
local Vault = require(script.Parent.Vault)

local Bank = {}

export type Goods = { { k: string, v: number, m: { string }? } } -- kind, value and mutations. The value has the mutations in it already.
export type Kept = { i: number, k: string, v: number, m: { string }? } -- i: its number in this stash, never used twice
export type Account = { coins: number, receipts: { string }, run: string?, stash: { Kept }, next: number }

Bank.Store = Vault.open("Players") :: Vault.Store
Bank.Shelf = 60 -- things a stash holds. The oldest ones are sold when more arrive.

local KEPT = 30 -- receipts per player

local function key(userId: number): string
	return `User_{userId}`
end

local function fill(old: any): Account
	old = old or {}
	return { coins = old.coins or 0, receipts = old.receipts or {}, run = old.run, stash = old.stash or {}, next = old.next or 1 }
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

-- Pays once per run. Returns false when this run was already paid.
function Bank.pay(userId: number, runId: string, amount: number, goods: Goods?): boolean
	local paid = false
	Bank.Store.change(key(userId), function(old)
		local account = fill(old)
		paid = table.find(account.receipts, runId) == nil
		if not paid then
			return nil
		end
		account.coins += math.max(0, math.floor(amount))
		for _, thing in goods or {} do
			table.insert(account.stash, { i = account.next, k = thing.k, v = math.max(0, math.floor(thing.v)), m = thing.m })
			account.next += 1
		end
		while #account.stash > Bank.Shelf do
			account.coins += (table.remove(account.stash, 1) :: Kept).v
		end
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

-- Sells what has these numbers. Numbers that are not in the stash are ignored, so selling twice pays once. factor: a better price.
-- Returns what it brought in, how many things went, and the account afterwards.
function Bank.sell(userId: number, numbers: { number }, factor: number?): (number, number, Account)
	local wanted: { [number]: boolean } = {}
	for _, number in numbers do
		wanted[number] = true
	end
	local earned, count = 0, 0
	local seen: Account
	Bank.Store.change(key(userId), function(old)
		earned, count = 0, 0
		local now = fill(old)
		seen = now
		local left = {}
		for _, thing in now.stash do
			if wanted[thing.i] then
				earned += thing.v
				count += 1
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
	return earned, count, seen
end

return Bank
