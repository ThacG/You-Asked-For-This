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

-- how gets a copy it may change, and returns whether it did. It can run several times, so it must not touch anything else.
local function change(userId: number, how: (Shop.Profile) -> boolean): Shop.Profile
	local now: Shop.Profile
	Profile.Store.change(key(userId), function(old)
		now = Shop.fill(old)
		if not how(now) then
			return nil
		end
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
	return change(userId, function(now)
		if now.pack and now.pack.run == runId then
			return false
		end
		Shop.pack(now, runId, passes)
		return true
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

-- What the leaderboards know now.
function Profile.posted(userId: number, scores: { [string]: number }): Shop.Profile
	return change(userId, function(now)
		local any = false
		for board, score in scores do
			if (now.posted[board] or -1) < score then
				now.posted[board], any = score, true
			end
		end
		return any
	end)
end

return Profile
