--!strict
-- Every number for a run: time, depth, storage and pay. Change balance here and nowhere else.
export type Loot = { name: string, value: number, odds: number, shape: string, size: Vector3, color: Color3, food: boolean?, meat: boolean?, heavy: boolean?, rarity: string? }
export type Depth = { reward: number, time: number, threats: number, twists: number, lamps: number, hurt: number, company: number, harder: { string } }

local RunConfig = {
	MaxCrew = 4,

	-- Seconds
	BoardWait = 40, -- how long the run waits for late players
	TravelTime = 6,
	FirstTravel = 3, -- the film has already landed, so this is only a breath before the doors open
	LoadWait = 45, -- nobody writes until everybody has loaded and seen the film, but it never waits longer than this
	WriteTime = 20, -- to fill in the blanks
	WriteGrace = 3.2, -- words sent at the last moment may arrive this late, and the AI may still be looking for the closest thing
	GuessTime = 2.6, -- how long it may look
	WriteAgain = 60, -- Roblox allows one unknown text per player in this time
	Words = { Url = "https://doubleg.cc/.netlify/functions/words", Secret = "WordsKey", Every = 45 }, -- where words the game does not know are counted
	RevealStep = 1.1, -- for every line of the finished contract
	RevealRest = 2.2, -- to read all of it
	RevealSkip = 3, -- the same after a skip, when every line appears at once
	-- The excuse after a failed contract, see Excuse
	ExcuseWait = 1.6, -- the doors shut and everybody is back in their seat
	ExcuseTime = 20,
	ExcuseAlone = 30, -- for somebody who writes both blanks
	ExcuseGrace = 1.5, -- words sent at the last moment may arrive this late
	ExcuseMore = 10, -- somebody who takes over a blank gets at least this long
	ExcuseThink = 3, -- how long the AI may take to laugh
	ExcuseStep = 0.8, -- from one stamp to the next
	ExcuseRest = 4.5, -- to read the answer
	ExcuseMost = 150, -- after this it is refused, whatever went wrong
	VoteTime = 30,
	SettleTime = 3, -- once everyone has voted, this long to change their mind
	AfterTime = 30, -- to choose between another run and the lobby. Whoever says nothing goes to the lobby
	SlipTime = 5, -- the pay slip alone, before the awards
	AwardTime = 14, -- then they make room for the choice by themselves
	LeaveTime = 10, -- from pressing LEAVE until the doors shut
	LeaveTogether = 3, -- the same when the whole crew is already aboard
	DownTime = 12, -- a downed player wakes up in their seat after this
	ContractTime = 75,
	DepthOn = true, -- side jobs, tools against trouble, locks, trophies and trouble. How often each comes up is in Workload. When off, SpareTool goes into Shop.Waiting too.
	LockPieces = { Keycards = { 1, 2, 2, 2 }, Generators = { 1, 2, 2, 3 }, Code = { 2, 3, 3, 3 }, Weight = { 1, 2, 2, 3 }, Bait = { 1, 1, 2, 3 } } :: { [string]: { number } },
	StartGenerator = 4,
	ScaleUnit = 12,
	Trouble = { Loud = 65, Gap = 3, Noise = 0.025, MaxNoise = 0.24, Open = 0.15, Stolen = 0.22, Levels = { 0.18, 0.42, 0.72 }, Last = 25, Pace = 1.07, Sight = 1.15, Beacon = 4 },
	LockBuffer = 18,
	MinTime = 0.8, -- all the time cuts together never leave less than this share
	FairTime = 1.5, -- a contract needs at least this many times its measured solo time
	SoloTime = { Supermarket = 15, Backrooms = 15, School = 15, Hospital = 15, Prison = 15, Mansion = 15, Station = 15, Forest = 15, City = 15, Beach = 15, Museum = 15, Circus = 15, Castle = 15, Desert = 15, Cavern = 15, Graveyard = 15, Farm = 15, Arctic = 15, Hotel = 15, Candyland = 15, Volcano = 15, Underwater = 15, Moon = 15, Airport = 15, Jungle = 15, Pool = 15, Zoo = 15, Cruise = 15, ThemePark = 15 }, -- one player, objective only. Measured at 11 on foot, plus time to wait for threats.

	-- Places without music of their own play the song of a place that feels alike.
	BorrowedSong = { Hotel = "Museum", Candyland = "Circus", Cavern = "Station", Graveyard = "Mansion", Farm = "Forest", Arctic = "Forest", Volcano = "Desert", Underwater = "Beach", Moon = "Station", Airport = "Station", Jungle = "Forest", Pool = "Beach", Zoo = "Circus", Cruise = "Museum", ThemePark = "Circus" } :: { [string]: string },

	-- Moving. Sprinting is loud, walking is quiet and sneaking is silent.
	Speed = { Walk = 16, Sprint = 21, Sneak = 8, Carry = 12 }, -- Carry: with both arms full, such as a teammate, the chicken or heavy loot
	Energy = { Lasts = 4, Back = 8, Again = 0.35 }, -- seconds of sprint, seconds to refill, share needed after running dry

	-- Through your own eyes. Field: how wide you see, in degrees, Rush: how much wider while sprinting, Bob: how many studs a step moves the view.
	View = { Field = 78, Rush = 6, Bob = 0.07, Crouch = 1.1, Lean = 1.9 }, -- Lean: how far forward the eyes are in a seat, past the lockers beside it

	-- Words that float in the world: how far away they can be read, in studs. Walls hide them.
	LabelReach = { Speech = 60, Marker = 70, Work = 45, Loot = 42, Offer = 70 }, -- Loot: the outline around things to take, Offer: when somebody pays extra for them

	-- Storage
	HandSlots = 4,
	LockerSlots = 16,
	CargoSlots = 12,

	-- Pay
	ContractPay = 40,
	TrophyShare = 0.5, -- of the value in Nerve: what a monster that was knocked out leaves behind, times the depth's reward
	LeftBehind = 0.2, -- share of a contract's pay lost for every downed teammate left outside
	OvertimePay = 1.25,
	OvertimeTime = 0.85,
	Consolation = 10, -- the least anybody gets for a failed run, plus this much for every depth after the first
	ConsolationStep = 5,

	-- Loot on the shop floor: this many, plus this many for each crew member and each threat.
	LootBase = 5,
	LootPerPlayer = 4,
	LootPerThreat = 2, -- danger is worth something
	Loot = {} :: { [string]: Loot }, -- filled below from Items, where names, rarities, values and odds are

	-- Threats
	HitDamage = 35, -- a hit also knocks the item in your hand loose and sends you back
	Bite = 35, -- creature attacks cost health and nothing else
	Charge = 45, -- plus a push, because it ran into you
	HitRest = 1.5, -- seconds before the same player can be hit again
	TalkEvery = 7, -- old shop: how often an echo gives someone away
	Echo = 1.7, -- every sound carries this many times as far
	Rage = 1.35, -- old shop: how much faster threats run when they are angry
	Twin = 0.85, -- two monsters are a little smaller than one
	Rubble = 25, -- a piece of ceiling. Always announced by a shadow on the floor.
	Shelf = 20, -- a shelf that tips over. It leans for half a second first.
	BonusPay = 0.3, -- on top of a contract's pay for bringing the extra loot
	BonusLoot = { Base = 40, Mate = 20 }, -- how much extra, times the depth's reward
	Song = { beat = 0.6, go = 0.42, far = 34, grace = 1.2, loop = 9.6 }, -- a brainrot sings. go: the part of each beat in which you can walk. grace: seconds before it starts to matter. loop: how long the music is
	Slip = { Grip = 1.5, Glide = 1.1 }, -- slippery floors: how quickly you get going, and how quickly you stop. Lower is worse.
	LowGravity = 55,
	LowGravityJump = 15,

	-- What gets harder the deeper you go. twists: problems head office adds to the one the crew wrote. lamps: share that still works.
	-- Monsters get faster and busier with every depth too, see Creatures. Surprises come more often, see Surprises. threats only count in the old shop.
	-- hurt: how much harder every hit is. company: how many other monsters come along with the one the crew wrote.
	-- There is no last depth. After the last row RunConfig.depth goes on by itself, always a little worse and always paid a little better.
	Depths = {
		{ reward = 1, time = 1, threats = 0, twists = 0, lamps = 1, hurt = 1, company = 0, harder = { "Only what you wrote" } },
		{ reward = 1.5, time = 0.95, threats = 1, twists = 0, lamps = 0.8, hurt = 1, company = 0, harder = { "Everything hunts harder", "More surprises", "Less light, less time" } },
		{ reward = 2, time = 0.9, threats = 1, twists = 1, lamps = 0.6, hurt = 1.1, company = 0, harder = { "An extra problem", "Nothing out there rests", "Hardly any light" } },
		{ reward = 2.6, time = 0.9, threats = 1, twists = 1, lamps = 0.5, hurt = 1.15, company = 1, harder = { "A second monster", "Every hit is harder", "Even less light" } },
		{ reward = 3.2, time = 0.88, threats = 1, twists = 2, lamps = 0.4, hurt = 1.2, company = 1, harder = { "Two extra problems", "Still a second monster", "Less time" } },
	} :: { Depth },
	RewardStep = 0.6, -- for each depth after the last row
	TwistEvery = 4, -- one more problem after this many depths, up to MostTwists
	MostTwists = 4,
	CompanyEvery = 4, -- and one more monster, up to MostCompany
	MostCompany = 3,
	HurtStep = 0.06, -- a hit never costs more than MostHurt times as much, so that nothing ever takes all of your health at once
	MostHurt = 2,
}

-- Everything that can be carried. odds are for the general things only, all others are 0 and come from somewhere special.
local Items = require(game:GetService("ReplicatedStorage").Common.Items)
for kind, row in Items.Rows do
	RunConfig.Loot[kind] = {
		name = row.name, value = row.value, odds = Items.odds(kind), shape = row.shape :: string, size = row.size, color = row.color, rarity = row.rarity,
		food = row.food, meat = row.meat, heavy = row.heavy,
	}
end

setmetatable(RunConfig.Loot, require(game:GetService("ReplicatedStorage").Common.Rows).meta) -- and whatever is in no list, see Rows

local Tools = require(script.Parent.Tools)
for id, row in Tools.List do
	RunConfig.Loot["Tool" .. id] = { name = row.name, value = 0, odds = 0, shape = "Block", size = row.size or Vector3.new(1.1, 0.85, 1.45), color = Color3.fromHex(row.color or "FFCA38") }
end

local Nerve = require(script.Parent.Nerve)
for name, row in Nerve.List do
	RunConfig.Loot["Trophy" .. name] = { name = row.trophy.name, value = row.trophy.value, odds = 0, shape = "Block", size = Vector3.new(1.2, 1.6, 1.2), color = Color3.fromHex("FFCA38") }
end

function RunConfig.lockTime(base: number, route: number): number
	return math.max(base + RunConfig.LockBuffer, math.ceil(route * RunConfig.FairTime) + RunConfig.LockBuffer)
end

local made: { [number]: Depth } = {}

-- The row for any depth. Past the table every number keeps creeping up, and the lines say what is new compared with one depth above.
function RunConfig.depth(depth: number): Depth
	local rows = RunConfig.Depths
	if depth <= #rows then
		return rows[math.max(1, depth)]
	elseif made[depth] then
		return made[depth]
	end
	local last, more = rows[#rows], depth - #rows
	local row = table.clone(last)
	row.reward = last.reward + RunConfig.RewardStep * more
	row.time = math.max(RunConfig.MinTime, last.time - 0.01 * more)
	row.lamps = math.max(0.1, last.lamps - 0.04 * more)
	row.hurt = math.min(RunConfig.MostHurt, last.hurt + RunConfig.HurtStep * more)
	row.twists = math.min(RunConfig.MostTwists, last.twists + more // RunConfig.TwistEvery)
	row.company = math.min(RunConfig.MostCompany, last.company + (more + 2) // RunConfig.CompanyEvery) -- never in the same step as a problem
	local before, lines = RunConfig.depth(depth - 1), {}
	if row.company > before.company then
		table.insert(lines, `{row.company + 1} monsters`)
	end
	if row.twists > before.twists then
		table.insert(lines, `{row.twists} problems from head office`)
	end
	for _, line in { "Everything out there is faster", if row.hurt > before.hurt then "Every hit is harder" else "Nobody has ever come back", if row.lamps > before.lamps - 0.001 then "It is dark" else "Even less light" } do
		if #lines < 3 then
			table.insert(lines, line)
		end
	end
	row.harder = lines
	made[depth] = row
	return row
end

-- The least anybody gets for a failed run.
function RunConfig.consolation(depth: number): number
	return RunConfig.Consolation + RunConfig.ConsolationStep * (math.min(depth, 10) - 1)
end

-- The money each of a crew takes home at least from a failed run. What they had aboard before that contract is theirs, too.
function RunConfig.failed(depth: number, pot: number, crew: number): number
	return math.max(RunConfig.consolation(depth), pot // math.max(1, crew))
end

return RunConfig
