--!strict
-- Found copies: in most contracts one item or ability from the shop lies somewhere far from the capsule. Whoever takes it may use it once,
-- and what is left goes when the run ends. Which one lies there is decided here, where it lies in GearFindService, and what becomes of it in
-- GearService. Nothing in here needs parts or players.
local Gear = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Gear")) :: any

local Finds = {}

Finds.Tag = "GearFind"
Finds.Share = 0.75 -- this many contracts have one
Finds.Legendary = 1 / 15 -- of all contracts, at the difficulty Middle. Twice as far above 1 is twice as often, within Least and Most
Finds.Middle, Finds.Least, Finds.Most = 4.85, 0.02, 0.13
-- The others share the rest: how often in an easy contract (2 and below) and in a hard one (8 and above). A Mythic is never found.
Finds.Weights = { Common = { 40, 12 }, Uncommon = { 32, 24 }, Rare = { 20, 36 }, Epic = { 8, 28 } } :: { [string]: { number } }
Finds.Order = { "Common", "Uncommon", "Rare", "Epic" }
Finds.Far = { Common = 0.5, Uncommon = 0.4, Rare = 0.25, Epic = 0.1, Legendary = 0 } :: { [string]: number } -- among which part of the spots, counted from the farthest
Finds.Stowed = 0.4 -- this many of them lie in a locker to hide in, on maps that have some. It changes the place and never how many there are
-- Heard by everybody close by when somebody takes one. All of them are sounds the game has already.
Finds.Sounds = { Common = "RewardPop1", Uncommon = "RewardPop2", Rare = "RewardPop3", Epic = "FindEpic", Legendary = "FindLegendary" } :: { [string]: string }
Finds.Linger = 8 -- seconds a used copy stays in its slot, for what it is still doing

function Finds.legendary(hard: number): number
	return math.clamp((hard - 1) / (Finds.Middle - 1) * Finds.Legendary, Finds.Least, Finds.Most)
end

-- Everything of this rarity that can lie around.
function Finds.of(rarity: string): { string }
	local list = {}
	for _, row in Gear.List do
		if row.ready and row.rarity == rarity and rarity ~= "Mythic" then
			table.insert(list, row.id)
		end
	end
	table.sort(list)
	return list
end

-- What lies in this contract, or nil, and how far down the list of spots it goes, from 0 for the farthest, and whether
-- it lies in a locker if there are any. The same for the same seed.
function Finds.roll(seed: number, hard: number): (string?, number, boolean)
	local dice = Random.new(seed + 3571)
	local luck, kind, which, where = dice:NextNumber(), dice:NextNumber(), dice:NextNumber(), dice:NextNumber()
	local stowed = dice:NextNumber() < Finds.Stowed
	if luck >= Finds.Share then
		return nil, 0, false
	end
	local rarity = "Legendary"
	if luck >= Finds.legendary(hard) then
		local way, sum = math.clamp((hard - 2) / 6, 0, 1), 0
		local weights = {}
		for i, name in Finds.Order do
			local ends = Finds.Weights[name]
			weights[i] = ends[1] + (ends[2] - ends[1]) * way
			sum += weights[i]
		end
		local left = kind * sum
		rarity = Finds.Order[#Finds.Order]
		for i, name in Finds.Order do
			left -= weights[i]
			if left < 0 then
				rarity = name
				break
			end
		end
	end
	local list = Finds.of(rarity)
	return list[math.min(#list, math.floor(which * #list) + 1)], where * Finds.Far[rarity], stowed
end

-- Loans: what somebody has found, by slot. spent: when it was used.
export type Loan = { id: string, spent: number? }

function Finds.holds(loans: { [string]: Loan }?, id: string): (Loan?, string?)
	for slot, loan in loans or {} :: { [string]: Loan } do
		if loan.id == id then
			return loan, slot
		end
	end
	return nil, nil
end

-- What was saved, and nothing that could be anything else.
function Finds.clean(saved: any): ({ [string]: number }, { [string]: Loan })
	local run, loans = {}, {}
	if type(saved) == "table" then
		for id, count in if type(saved.run) == "table" then saved.run else {} do
			if Gear.get(id) and type(count) == "number" and count > 0 then
				run[id] = math.floor(count)
			end
		end
		for slot, id in if type(saved.lent) == "table" then saved.lent else {} do
			local row = Gear.get(id)
			if row and row.ready and row.rarity ~= "Mythic" and (slot == "Item1" or slot == "Item2" or slot == "Skill1" or slot == "Skill2") and (string.sub(slot, 1, 4) == "Item") == (row.kind == "Item") then
				loans[slot] = { id = id }
			end
		end
	end
	return run, loans
end

return Finds
