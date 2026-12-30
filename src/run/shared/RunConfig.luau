--!strict
-- Every number for a run: time, depth, storage and pay. Change balance here and nowhere else.
export type Loot = { name: string, value: number, odds: number, shape: string, size: Vector3, color: Color3, food: boolean?, meat: boolean?, heavy: boolean? }
export type Depth = { reward: number, time: number, threats: number, twists: number, lamps: number, harder: { string } }

local RunConfig = {
	MaxCrew = 4,

	-- Seconds
	BoardWait = 40, -- how long the run waits for late players
	EmptyWait = 600, -- how long it waits at the last safe room when everyone is gone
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
	VoteTime = 30,
	SettleTime = 3, -- once everyone has voted, this long to change their mind
	ResultTime = 10,
	LeaveTime = 10, -- from pressing LEAVE until the doors shut
	LeaveTogether = 3, -- the same when the whole crew is already aboard
	DownTime = 12, -- a downed player wakes up in their seat after this
	ContractTime = 75,
	DepthOn = false, -- locks, tools, small print, local loot and trouble. Off until their models have passed.
	LockPieces = { Keycards = { 1, 2, 2, 2 }, Generators = { 1, 2, 2, 3 }, Code = { 2, 3, 3, 3 }, Weight = { 1, 2, 2, 3 }, Bait = { 1, 1, 2, 3 } } :: { [string]: { number } },
	StartGenerator = 4,
	ScaleUnit = 12,
	DepthTime = 240,
	Trouble = { Loud = 65, Gap = 3, Noise = 0.025, MaxNoise = 0.24, Open = 0.15, Stolen = 0.22, Levels = { 0.18, 0.42, 0.72 }, Last = 25, Pace = 1.07, Sight = 1.15, Beacon = 4 },
	LockBuffer = 18,
	MinTime = 0.8, -- all the time cuts together never leave less than this share
	FairTime = 1.5, -- a contract needs at least this many times its measured solo time
	SoloTime = { Supermarket = 15, Backrooms = 15, School = 15, Hospital = 15, Prison = 15, Mansion = 15, Station = 15, Forest = 15, City = 15, Beach = 15, Museum = 15, Circus = 15, Castle = 15, Desert = 15 }, -- one player, objective only. Measured at 11 on foot, plus time to wait for threats.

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
	TargetShare = 0.6,
	Salvage = { Loot = 7, Treasure = 8, Trophies = 9 } :: { [string]: number },
	Exchange = { Loot = 0.095, Treasure = 0.2, Trophies = 0.08 } :: { [string]: number },
	LeftBehind = 0.2, -- share of a contract's pay lost for every downed teammate left outside
	OvertimePay = 1.25,
	OvertimeTime = 0.85,
	Consolation = 10, -- plus this much for every depth after the first
	ConsolationStep = 5,

	-- Loot on the shop floor: this many, plus this many for each crew member and each threat. Odds are relative.
	LootBase = 5,
	LootPerPlayer = 4,
	LootPerThreat = 2, -- danger is worth something
	Loot = {
		Beans = { name = "Dented beans", value = 8, odds = 5, shape = "Cylinder", size = Vector3.new(1.4, 1, 1), color = Color3.fromHex("D8653A"), food = true },
		Mug = { name = "Company mug", value = 10, odds = 5, shape = "Cylinder", size = Vector3.new(1.1, 0.9, 0.9), color = Color3.fromHex("F4EFE2") },
		Fish = { name = "Suspicious fish", value = 14, odds = 4, shape = "Block", size = Vector3.new(1.8, 0.7, 0.5), color = Color3.fromHex("7FB3C8"), food = true, meat = true },
		Pizza = { name = "Frozen pizza", value = 16, odds = 4, shape = "Block", size = Vector3.new(1.6, 0.3, 1.6), color = Color3.fromHex("E8B04A"), food = true },
		Cheese = { name = "Fancy cheese", value = 20, odds = 3, shape = "Wedge", size = Vector3.new(1, 1, 1.5), color = Color3.fromHex("FFD84D"), food = true },
		Plush = { name = "Squid plush", value = 26, odds = 3, shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = Color3.fromHex("C96BC9") },
		Pineapple = { name = "Frozen pineapple", value = 40, odds = 2, shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = Color3.fromHex("8FE0D0"), food = true },
		Briefcase = { name = "Squeaking briefcase", value = 60, odds = 1, shape = "Block", size = Vector3.new(1.6, 1.1, 0.5), color = Color3.fromHex("6B4630") },
		Meat = { name = "Mystery meat crate", value = 75, odds = 1, shape = "Block", size = Vector3.new(2.4, 1.6, 1.8), color = Color3.fromHex("A8483E"), food = true, meat = true, heavy = true },
		Register = { name = "Cash register", value = 95, odds = 1, shape = "Block", size = Vector3.new(2.2, 1.8, 1.9), color = Color3.fromHex("8C9AA3"), heavy = true },
		Parcel = { name = "Special delivery", value = 110, odds = 0, shape = "Block", size = Vector3.new(2.2, 1.8, 2.2), color = Color3.fromHex("C08A4E"), heavy = true }, -- never on a shelf, see Surprises
		CatIdol = { name = "Golden cat", value = 190, odds = 0, shape = "Block", size = Vector3.new(2, 3.2, 2.3), color = Color3.fromHex("E8A81E"), heavy = true }, -- only in the pyramid, see Tomb
		Egg = { name = "Stress egg", value = 14, odds = 0, shape = "Ball", size = Vector3.new(0.9, 1.1, 0.9), color = Color3.fromHex("FFF1D6"), food = true }, -- only from a frightened chicken
		Cash = { name = "Runaway cash", value = 7, odds = 0, shape = "Block", size = Vector3.new(1.3, 0.5, 0.8), color = Color3.fromHex("4E9A57") }, -- only from money on the run
	} :: { [string]: Loot },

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
	Slip = { Grip = 1.5, Glide = 1.1 }, -- slippery floors: how quickly you get going, and how quickly you stop. Lower is worse.
	LowGravity = 55,
	LowGravityJump = 15,
	FloatHeight = 13, -- how far loot drifts up in low gravity. Too high to reach without a jump.

	-- What gets harder the deeper you go. twists: problems head office adds to the one the crew wrote. lamps: share that still works.
	-- Monsters get faster and busier with every depth too, see Creatures. Surprises come more often, see Surprises. threats only count in the old shop.
	-- Depths past DepthLimit are designed but not built. The crew can only return from there.
	DepthLimit = 3,
	Depths = {
		{ reward = 1, time = 1, threats = 0, twists = 0, lamps = 1, harder = { "Only what you wrote" } },
		{ reward = 1.5, time = 0.9, threats = 1, twists = 0, lamps = 0.8, harder = { "Everything hunts harder", "More surprises", "Less light, 10% less time" } },
		{ reward = 2, time = 0.9, threats = 1, twists = 1, lamps = 0.6, harder = { "Head office adds a problem", "Nothing out there rests", "Hardly any light" } },
		{ reward = 3, time = 0.9, threats = 1, twists = 1, lamps = 0.6, harder = { "Three surprises", "One of the targets is fake" } },
		{ reward = 3.25, time = 0.9, threats = 1, twists = 2, lamps = 0.4, harder = { "Two problems from head office", "Something big might show up" } },
	} :: { Depth },
	RewardStep = 0.25, -- for each depth after the last row
	RewardCap = 4.5,
}

local Treasures = require(script.Parent.Treasures)
for kind, row in Treasures.Rows do
	local size = Treasures.Sizes[row.index]
	RunConfig.Loot[kind] =
		{ name = row.name, value = row.value, odds = 0, shape = if row.trait == "Roll" then "Ball" else "Block", size = Vector3.new(size[1], size[2], size[3]), color = Color3.fromHex(Treasures.Colors[row.index]), heavy = row.trait
			== "Heavy" }
end

local Tools = require(script.Parent.Tools)
for id, row in Tools.List do
	RunConfig.Loot["Tool" .. id] = { name = row.name, value = 0, odds = 0, shape = "Block", size = Vector3.new(1.1, 0.85, 1.45), color = Color3.fromHex("FFCA38") }
end

local Nerve = require(script.Parent.Nerve)
for name, row in Nerve.List do
	RunConfig.Loot["Trophy" .. name] = { name = row.trophy.name, value = row.trophy.value, odds = 0, shape = "Block", size = Vector3.new(1.2, 1.6, 1.2), color = Color3.fromHex("FFCA38") }
end

function RunConfig.lockTime(base: number, route: number): number
	return math.max(RunConfig.DepthTime, base + RunConfig.LockBuffer, math.ceil(route * RunConfig.FairTime) + RunConfig.LockBuffer)
end

function RunConfig.depth(depth: number): Depth
	local rows = RunConfig.Depths
	local row = rows[math.min(depth, #rows)]
	if depth <= #rows then
		return row
	end
	local deeper = table.clone(row)
	deeper.reward = math.min(RunConfig.RewardCap, row.reward + RunConfig.RewardStep * (depth - #rows))
	return deeper
end

function RunConfig.consolation(depth: number): number
	return RunConfig.Consolation + RunConfig.ConsolationStep * (depth - 1)
end

return RunConfig
