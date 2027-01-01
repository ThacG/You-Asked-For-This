--!strict
-- The receipt of a contract: what the work paid, and what the things it brought are worth. Their prices stay what they are, because the
-- buyer pays for them once they are home. Only the side jobs add money of their own.
local Run = game:GetService("ReplicatedStorage").Run
local Jobs = require(Run.Jobs)
local Treasures = require(Run.Treasures)
local Pay = {}

local function category(kind: string): string
	local data = Treasures.Rows[kind]
	return if data and data.catch then "Treasure" elseif kind:sub(1, 6) == "Trophy" then "Trophies" else "Loot"
end

-- points: of the side jobs, see Jobs. full: what the whole contract is worth.
function Pay.jobs(points: number, full: number): number
	return math.floor(points * Jobs.Share * full + 0.5)
end

-- old: the items that were there before this contract. base: what it paid.
function Pay.receipt(items: { any }, old: { [number]: boolean }, points: number, full: number, base: number): { [string]: number }
	local report = { Target = base, Jobs = Pay.jobs(points, full), Loot = 0, Treasure = 0, Trophies = 0 } :: { [string]: number }
	for _, item in items do
		if not old[item.id] and (item.place == "Cargo" or item.place == "Hand" or item.place == "Locker") then
			report[category(item.kind)] += item.value
		end
	end
	return report
end

return Pay
