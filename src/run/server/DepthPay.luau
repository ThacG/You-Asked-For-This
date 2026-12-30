--!strict
local Run = game:GetService("ReplicatedStorage").Run
local Config = require(Run.RunConfig)
local Treasures = require(Run.Treasures)
local Pay = {}
local function category(kind: string): string
	local data = Treasures.Rows[kind]
	if data and data.catch then
		return "Treasure"
	end
	return if kind:sub(1, 6) == "Trophy" then "Trophies" else "Loot"
end

-- Quotes are appraisal points. Only this contract's new items share its salvage allowance.
function Pay.settle(items: { any }, old: { [number]: boolean }, depth: number, jobs: number, base: number): any
	local rate = Config.depth(depth).reward
	local report = { Target = base, Jobs = math.round(jobs * rate), Loot = 0, Treasure = 0, Trophies = 0 }
	local totals = { Loot = 0, Treasure = 0, Trophies = 0 } :: { [string]: number }
	local fresh = {}
	for _, item in items do
		if not old[item.id] and (item.place == "Cargo" or item.place == "Hand" or item.place == "Locker") then
			local group = category(item.kind)
			totals[group] += item.value
			table.insert(fresh, item)
		end
	end
	local sums = { Loot = 0, Treasure = 0, Trophies = 0 } :: { [string]: number }
	for _, item in fresh do
		local key = category(item.kind)
		local cap = Config.Salvage[key] * rate
		local share = math.min(Config.Exchange[key], cap / math.max(1, totals[key]))
		local before = math.round(sums[key])
		sums[key] += share * item.value
		item.value = math.round(sums[key]) - before
		report[key] = math.round(sums[key])
	end
	return report
end
return Pay
