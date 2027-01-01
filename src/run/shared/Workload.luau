--!strict
-- How much head office adds on top of a contract: side jobs, trouble, a lock on the target and cabinets with tools. Pure and seeded.
-- It follows the difficulty of the contract, and half a point more for every depth after the first. Change how often things come up here.
local Workload = {}

export type Row = {
	below: number, -- for contracts under this level
	jobs: { number }, -- the chance of every side job, one after the other, so there are never more than listed here
	troubles: { number }, -- the same for trouble
	lock: number, -- the chance of a locked target, only when it has to be caught
	cabinets: number,
}
export type Load = { jobs: number, troubles: number, lock: boolean, cabinets: number }

-- The levels are those of the words on the contract, see Difficulty.Words: EASY, FAIR, HARD and BRUTAL.
Workload.Rows = {
	{ below = 3.5, jobs = { 0.8 }, troubles = { 0.5 }, lock = 0, cabinets = 1 },
	{ below = 6.5, jobs = { 1, 0.5 }, troubles = { 0.8, 0.3 }, lock = 0.25, cabinets = 2 },
	{ below = 8.5, jobs = { 1, 1, 0.5 }, troubles = { 1, 0.7, 0.3 }, lock = 0.4, cabinets = 2 },
	{ below = math.huge, jobs = { 1, 1, 1 }, troubles = { 1, 1, 0.7, 0.4 }, lock = 0.5, cabinets = 3 },
} :: { Row }
Workload.Deeper = 0.5

-- Every kind of trouble, mild to bad, and from which row on it may come. They strike in this order too.
Workload.Troubles = { "Hurry", "Dark", "Shutter", "Help", "Beacon" }
Workload.From = { Hurry = 1, Dark = 1, Shutter = 1, Help = 2, Beacon = 3 } :: { [string]: number }
-- At which of the four alarm levels the first, second and so on strikes, by how many there are.
Workload.Strikes = { { 2 }, { 1, 3 }, { 1, 2, 3 }, { 1, 2, 3, 4 } }

function Workload.level(hard: number?, depth: number): number
	return (hard or 5) + (depth - 1) * Workload.Deeper
end

function Workload.row(level: number): number
	for i, row in Workload.Rows do
		if level < row.below then
			return i
		end
	end
	return #Workload.Rows
end

function Workload.plan(level: number, seed: number): Load
	local row, random = Workload.Rows[Workload.row(level)], Random.new(seed + 4021)
	local function count(chances: { number }): number
		for i, chance in chances do
			if random:NextNumber() >= chance then
				return i - 1
			end
		end
		return #chances
	end
	return { jobs = count(row.jobs), troubles = count(row.troubles), lock = random:NextNumber() < row.lock, cabinets = row.cabinets }
end

-- Which troubles it will be, in the order they strike. can: what is possible on this map.
function Workload.pick(level: number, seed: number, count: number, can: { [string]: boolean }): { string }
	local pool, picks, here = {}, {}, Workload.row(level)
	for _, id in Workload.Troubles do
		if can[id] and Workload.From[id] <= here then
			table.insert(pool, id)
		end
	end
	Random.new(seed + 4057):Shuffle(pool)
	for _, id in Workload.Troubles do
		local at = table.find(pool, id)
		if at and at <= count then
			table.insert(picks, id)
		end
	end
	return picks
end

-- How many of this many have struck at an alarm level.
function Workload.struck(count: number, alarm: number): number
	local done = 0
	for _, at in Workload.Strikes[count] or {} do
		if alarm >= at then
			done += 1
		end
	end
	return done
end

return Workload
