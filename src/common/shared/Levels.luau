--!strict
-- Experience, levels, ranks and what a level brings. All balance of the way up is here, docs/plans/PROGRESSION.md has the table.
-- Nothing in here can be bought. Pure rules, shared by runs and the lobby.
local Shop = require(script.Parent.Shop)

local Levels = {}

export type Rank = { id: string, name: string, from: number, color: string, title: string?, glow: string? } -- title, glow: items of the shop that come with it
export type Reward = { money: number, supplies: { [string]: number }?, items: { string }?, stands: number? } -- stands: how many things the office shows from now on
export type State = { level: number, stars: number, rank: number, into: number, need: number, xp: number } -- into, need: how far on the way to the next level or star

Levels.Most = 100 -- after that every further step is a golden star, without an end
Levels.Step, Levels.Bend = 50, 1.8 -- level n begins at Step * (n - 1) ^ Bend
Levels.Star = 3600 -- experience for each star

Levels.Ranks = {
	{ id = "Intern", name = "Intern", from = 1, color = "D9DCE0" },
	{ id = "Trainee", name = "Trainee", from = 10, color = "B8E6C8", title = "RankTrainee", glow = "GlowTrainee" },
	{ id = "Junior", name = "Junior", from = 20, color = "8BD65C", title = "RankJunior", glow = "GlowJunior" },
	{ id = "Employee", name = "Employee", from = 30, color = "65F5BE", title = "RankEmployee", glow = "GlowEmployee" },
	{ id = "Senior", name = "Senior", from = 40, color = "5CB4FF", title = "RankSenior", glow = "GlowSenior" },
	{ id = "Leader", name = "Team leader", from = 50, color = "8FA8FF", title = "RankLeader", glow = "GlowLeader" },
	{ id = "Manager", name = "Manager", from = 60, color = "C795FF", title = "RankManager", glow = "GlowManager" },
	{ id = "Director", name = "Director", from = 70, color = "FF9AD8", title = "RankDirector", glow = "GlowDirector" },
	{ id = "Vice", name = "Vice president", from = 80, color = "FFA04A", title = "RankVice", glow = "GlowVice" },
	{ id = "Partner", name = "Partner", from = 90, color = "FF7A5C", title = "RankPartner", glow = "GlowPartner" },
	{ id = "Boss", name = "The Boss", from = 100, color = "FFD24A", title = "RankBoss", glow = "GlowBoss" },
} :: { Rank }

-- Every fifth level that brings no rank. Decorations come out of the shop's list, supplies too.
Levels.Extras = {
	[5] = { supplies = { Biscuit = 1, WakeCall = 1 } },
	[15] = { supplies = { EnergyBar = 2, Batteries = 2 } },
	[25] = { items = { "PosterDuck" } },
	[35] = { supplies = { Doughnuts = 2, Biscuit = 1 } },
	[45] = { items = { "BobbleDuck" } },
	[55] = { supplies = { Doughnuts = 2, WakeCall = 2 } },
	[65] = { items = { "MugDuck" } },
	[75] = { supplies = { Doughnuts = 3, Biscuit = 3 } },
	[85] = { items = { "BobbleBoss" } },
	[95] = { supplies = { Doughnuts = 3, Biscuit = 3, WakeCall = 3 } },
} :: { [number]: { supplies: { [string]: number }?, items: { string }? } }

-- What experience comes from.
Levels.Contract = 100 -- a contract of the usual difficulty on the first depth
Levels.Middle, Levels.Double = 4.5, 3 -- this difficulty is the usual one, and this much more brings twice as much
Levels.Depth, Levels.Deepest = 0.15, 3 -- more for each depth after the first, up to this many times
Levels.Least = 60 -- for a finished contract, so that the first one always brings level 2
Levels.Lost = 1 / 3 -- of it for a failed one
Levels.Job = 30 -- each side job

-- The experience at which a level begins. After level 100: the stars.
function Levels.at(level: number): number
	if level <= 1 then
		return 0
	elseif level > Levels.Most then
		return Levels.at(Levels.Most) + (level - Levels.Most) * Levels.Star
	end
	return math.floor(Levels.Step * (level - 1) ^ Levels.Bend / 10 + 0.5) * 10
end

-- How many steps somebody has made: 1 to 100 are levels, everything above is a star.
function Levels.steps(xp: number): number
	xp = if xp == xp then math.clamp(xp, 0, 1e12) else 0
	local top = Levels.at(Levels.Most)
	if xp >= top then
		return Levels.Most + (xp - top) // Levels.Star
	end
	local level = math.clamp(math.floor((xp / Levels.Step) ^ (1 / Levels.Bend)) + 1, 1, Levels.Most)
	while level < Levels.Most and xp >= Levels.at(level + 1) do -- the rounding above is off by one at most
		level += 1
	end
	while xp < Levels.at(level) do
		level -= 1
	end
	return level
end

function Levels.rank(level: number): number
	local at = 1
	for index, rank in Levels.Ranks do
		if level >= rank.from then
			at = index
		end
	end
	return at
end

function Levels.state(xp: number): State
	xp = if xp == xp then math.clamp(xp, 0, 1e12) else 0
	local steps = Levels.steps(xp)
	local level, from = math.min(steps, Levels.Most), Levels.at(steps)
	return { level = level, stars = steps - level, rank = Levels.rank(level), into = xp - from, need = Levels.at(steps + 1) - from, xp = xp }
end

-- How many things an office shows: 6 for an intern, 24 for the boss.
function Levels.stands(level: number): number
	return 6 + math.floor(1.8 * (Levels.rank(level) - 1) + 0.5)
end

-- What reaching this step brings. step: a level, or 100 and the number of a star.
function Levels.reward(step: number): Reward
	if step <= 1 then
		return { money = 0 }
	elseif step > Levels.Most then
		return { money = 500, supplies = { Biscuit = 1 } }
	end
	local reward: Reward = { money = 50 + 5 * step }
	local rank = Levels.Ranks[Levels.rank(step)]
	if rank.from == step then
		reward.items, reward.stands = { rank.title :: string, rank.glow :: string }, Levels.stands(step)
	elseif Levels.Extras[step] then
		reward.supplies, reward.items = Levels.Extras[step].supplies, Levels.Extras[step].items
	end
	return reward
end

-- hard: the difficulty of the whole contract, 1 to 10 and a little more, see Difficulty in the run.
function Levels.contract(hard: number, depth: number, won: boolean): number
	local xp = Levels.Contract * 2 ^ ((math.clamp(hard, 1, 13) - Levels.Middle) / Levels.Double)
	xp = math.max(Levels.Least, xp * math.min(Levels.Deepest, 1 + Levels.Depth * (math.max(1, depth) - 1)))
	return math.floor(xp * (if won then 1 else Levels.Lost) + 0.5)
end

-- What somebody begins with who played before there were levels. Once, from the numbers that were saved.
function Levels.start(stats: { [string]: any }): number
	local function of(id: string): number
		return math.max(0, tonumber(stats[id]) or 0)
	end
	local xp = of("contracts") * Levels.Contract + math.max(0, of("runs") - of("wins")) * 30 + math.max(0, of("depth") - 1) * 50
	return math.min(math.floor(xp), Levels.at(50)) -- the upper half is still ahead of everybody
end

-- Whether something that comes with a level can be seen in the game already.
function Levels.shown(id: string): boolean
	return Shop.get(id) ~= nil and not Shop.Waiting[id]
end

return Levels
