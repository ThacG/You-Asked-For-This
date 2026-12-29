--!strict
-- Each player's saved money. Every payment carries the run ID as a receipt, so paying twice changes nothing.
local Vault = require(script.Parent.Vault)

local Bank = {}

export type Account = { coins: number, receipts: { string }, run: string? }

Bank.Store = Vault.open("Players") :: Vault.Store

local KEPT = 30 -- receipts per player

local function key(userId: number): string
	return `User_{userId}`
end

local function fill(old: any): Account
	return { coins = if old then old.coins else 0, receipts = if old then old.receipts else {}, run = if old then old.run else nil }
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
function Bank.pay(userId: number, runId: string, amount: number): boolean
	local paid = false
	Bank.Store.change(key(userId), function(old)
		local account = fill(old)
		paid = table.find(account.receipts, runId) == nil
		if not paid then
			return nil
		end
		account.coins += math.max(0, math.floor(amount))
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

return Bank
