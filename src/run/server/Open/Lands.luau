--!strict
-- What every open place is made of. No walls: ground with real hills, things that belong there and one landmark. Field plans it from a
-- seed, Ground shapes the earth, Maps/Outdoors builds it. Pure data, sizes come from shared/Furniture:
--   zones     parts of the land. w, h: squares of 40 studs. count: how often, at least and at most. sets: one is picked, each piece is
--             { kind, u, v, angle in degrees }, u along the longer side. fill: how full the rest of it gets, 1 is normal
--   cover     what somebody can hide behind, with odds. tall enough to block a view
--   clutter   smaller things that break or can be climbed on, with odds
--   litter    only looks, nobody can touch it, with odds. thick: how many in a square
--   houses    safe rooms, each a real building of one square with one narrow door
--   town      streets and blocks instead of zones, see Town
--   walled    a ring wall with a gate and a moat in front of it. The zone called Bank is what lies outside, the rest is inside
--   fair      a big top in the middle, a gate and a fence in front of it, and rides far from each other, see Fair
--   lake      a frozen lake in the middle with a village and a station around it, see Frozen
--   candy     a chocolate river from the factory to the landing, with two bridges, jellies and caramel, see Candy
--   corn      the zones called Corn and Maze grow it, see Corn, and a tractor is parked somewhere
--   moon      low gravity, silence and footprints, see Lunar and shared/Moon
--   volcano   four terraces down to a lake of lava, with streams and ramps, see Crater and shared/Volcano
--   kelp      the zones called Kelp grow it: blocks like corn that nothing flattens, see Corn
--   tide      two currents between the far corners and the capsule, see shared/Deep
--   zoo       ten yards around an aviary, a gate for each of them and a track around everything, see Park and shared/Zoo
--   rides     a main street, six rides, a rollercoaster around the back half and a log flume along one side, see Funland and shared/Rides
--   edge      what the land ends in: dunes that rise all around, rocks on some stretches of them, and foot, what lies along the rest.
--             rocks: how much of the edge they take. reach: how far they go out
local Lands = {}

export type Odds = { [string]: number }
export type Zone = { shore: boolean?, name: string, w: number, h: number, count: { number }, sets: { { { any } } }?, fill: number?, cover: Odds?, clutter: Odds? }
export type Land = {
	id: string, wide: number, deep: number, -- squares
	bites: { number }, -- how many squares are missing along the edge, so that no two outlines are the same
	landmark: string, houses: { string }, homes: { number },
	rest: string, -- the zone that takes whatever is left over
	spread: { { kind: string, count: number, least: number, apart: number, square: boolean? } }, -- what the place is about, evenly over all of it
	zones: { [string]: Zone }, cover: Odds, clutter: Odds, litter: Odds, thick: number, dense: { number }, -- dense: big and small things in a square
	rows: number?, stream: boolean?, walled: boolean?, lake: boolean?, candy: boolean?, fair: boolean?, town: boolean?, corn: boolean?, volcano: boolean?, kelp: boolean?, tide: boolean?, moon: boolean?, jungle: boolean?, zoo: boolean?, rides: boolean?, edge: { string }, foot: { string }, rocks: number, reach: number,
	ground: Ground, shore: Shore?, hunt: Hunt,
	lamp: string?, -- the colour of windows and lanterns, where it is night
}
-- swell: how high the hills are. long: how far from one to the next. ripple: small unevenness, seen but not felt
export type Ground = { swell: number, long: number, ripple: number, wave: number }
-- With so much room to run, hunters see further and move faster than in a building, or nobody would ever be caught.
-- echo: sounds carry this many times as far
export type Hunt = { sight: number, pace: number, echo: number? }
-- One side of the land is the sea. fall: how much lower the water's edge is than the land. sand: how many studs of slope
export type Shore = { fall: number, sand: number }

local function zone(name: string, w: number, h: number, set: { { any } }?, most: number?, shore: boolean?): Zone
	return { name = name, w = w, h = h, count = { 1, most or 1 }, sets = if set then { set } else nil, shore = shore }
end

Lands.List = {
	Beach = {
		id = "Beach", wide = 8, deep = 8, bites = { 2, 4 }, landmark = "Headland", rest = "Sand",
		houses = { "SurfShack", "LifeguardStation" }, homes = { 3, 4 }, shore = { fall = 3, sand = 40 },
		spread = { { kind = "BoardStand", count = 10, least = 8, apart = 46, square = true } },
		zones = {
			Entrance = zone("BOARDWALK", 3, 1),
			Headland = zone("HEADLAND", 2, 2, { { "Lighthouse", 0, 0, 180 } }, 1, true),
			Wreck = zone("SHIPWRECK", 2, 1, { { "ShipWreck", 0, 0, 0 }, { "FishingGear", -29, 5, 0 }, { "OldRowboat", 29, -5, 90 }, { "Driftwood", -12, -11, 0 } }, 1, true),
			Castle = zone("SANDCASTLE", 1, 1, { { "GiantSandcastle", 0, 0, 0 }, { "SandBucket", 10, 12, 0 } }),
			Tiki = zone("TIKI BAR", 1, 1, { { "TikiBar", 0, -4, 0 }, { "TikiFlame", 14, -5, 0 }, { "BoardStand", 9, 9, 180 } }),
			Huts = zone("BEACH HUTS", 2, 1, { { "StiltHut", 0, 2, 0 }, { "StiltHutB", -23, -2, 0 }, { "StiltHutC", 23, 0, 0 }, { "LifeRing", 12, 9, 0 } }),
			Volley = zone("VOLLEYBALL", 1, 1, { { "VolleyballNet", 0, 0, 0 }, { "LoungeSet", -5, 12, 180 }, { "CoolBox", 10, 10, 0 } }),
			Pools = zone("TIDE POOLS", 2, 1, { { "TidePool", -11, 0, 0 }, { "SeaweedRock", 13, 0, 0 } }, 2, true),
			Office = zone("OUT OF OFFICE", 1, 1, { { "BeachOffice", 0, 0, 0 } }, 2),
			Palms = zone("PALM GROVE", 2, 1, { { "PalmTall", -13, 0, 0 }, { "PalmTwin", 13, 0, 0 } }, 3),
			Sand = zone("SAND", 1, 1),
		},
		cover = { SeaweedRock = 5, PalmTall = 6, PalmTwin = 4, OldRowboat = 1, Driftwood = 1, StiltHut = 0.2, StiltHutB = 0.2, StiltHutC = 0.2, StiltHutD = 0.4 },
		clutter = { LoungeSet = 1, CoolBox = 2, SandBucket = 2, FishingGear = 1, LifeRing = 1, TikiFlame = 2 },
		litter = { DuneGrass = 1, ShellHeap = 1 }, thick = 5, dense = { 1.6, 1 },
		edge = { "SeaCliffA", "SeaCliffB" }, foot = { "DuneGrass", "PalmTall", "SeaweedRock" }, rocks = 0.38, reach = 20,
		ground = { swell = 2, long = 110, ripple = 0.08, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	Forest = {
		id = "Forest", lamp = "D8681E", wide = 8, deep = 8, bites = { 3, 6 }, landmark = "Hollow", rest = "Woods",
		houses = { "LogCabin", "RangerHut" }, homes = { 3, 4 }, stream = true,
		spread = { { kind = "CampfireRing", count = 10, least = 8, apart = 46, square = true } },
		zones = {
			Entrance = zone("TRAILHEAD", 3, 1),
			Hollow = zone("HOLLOW", 2, 2, { { "HollowTree", 0, 0, 180 } }),
			Tower = zone("RANGER TOWER", 1, 1, { { "RangerTower", 0, 7, 0 } }),
			Camp = zone("CAMP SITE", 2, 2, { { "CampfireRing", 0, 0, 0 }, { "RidgeTent", -18, -16, 40 }, { "LeanTo", 18, -16, -40 }, { "DomeTent", -18, 16, 140 }, { "PicnicTable", 18, 16, 0 } }),
			Stones = zone("THE BOARD MEETING", 2, 2),
			Bus = zone("FIELD TRIP", 2, 1, { { "OldBus", 0, 0, 90 } }),
			Office = zone("REMOTE WORK", 1, 1, { { "MossOffice", 0, 0, 0 } }, 2),
			Grove = zone("OLD GROVE", 2, 1, { { "GnarledOak", -14, 0, 0 }, { "FallenTrunk", 14, 0, 0 } }, 3),
			Birches = zone("BIRCH WOOD", 1, 1, { { "SilverBirch", 0, 0, 0 } }, 3),
			Woods = zone("WOODS", 1, 1),
		},
		cover = { TallPine = 9, MossBoulder = 4, GnarledOak = 3, SilverBirch = 4, FallenTrunk = 1, WoodShed = 0.5 },
		clutter = { AxeStump = 2, RedToadstools = 3, BerryBush = 3, LanternPost = 1, PicnicTable = 0.4 },
		litter = { FernPatch = 3, ForestLitter = 2 }, thick = 9, dense = { 1.8, 1 },
		edge = { "ForestCliffA", "ForestCliffB" }, foot = { "TallPine", "GnarledOak", "SilverBirch" }, rows = 3, rocks = 0.32, reach = 20,
		ground = { swell = 1.8, long = 110, ripple = 0.08, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	Desert = {
		id = "Desert", wide = 8, deep = 8, bites = { 3, 6 }, landmark = "Crash", rest = "Dunes", houses = { "DesertTemple", "TradingPost" }, homes = { 3, 4 },
		spread = { { kind = "DigMound", count = 12, least = 9, apart = 46, square = true } },
		zones = {
			Entrance = { name = "LANDING SITE", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, clutter = { OilDrums = 1, LuggagePile = 1 } },
			Crash = { name = "CRASH SITE", w = 3, h = 2, count = { 1, 1 }, fill = 0.4, sets = {
				{ { "PlaneFront", -30, -6, 25 }, { "PlaneTail", 28, 8, -30 }, { "PlaneWing", -2, 26, 12 }, { "LuggagePile", 0, -14, 30 }, { "LuggagePile", 6, -26, -50 } },
				{ { "PlaneFront", 28, 6, 200 }, { "PlaneTail", -30, -8, 155 }, { "PlaneWing", 0, -26, -10 }, { "LuggagePile", -2, 16, 100 }, { "LuggagePile", 6, 28, 10 } },
			}, clutter = { OilDrums = 2, LuggagePile = 3, CowSkullPost = 1 } },
			Ruins = { name = "OLD RUINS", w = 2, h = 2, count = { 1, 2 }, sets = {
				{ { "StoneHead", 0, 0, 0 }, { "RuinColumn", -26, -24, 0 }, { "RuinColumn", 26, -24, 0 }, { "RuinColumnLow", -27, 22, 30 }, { "RuinStairs", 22, 26, 180 } },
				{ { "RuinStairs", 0, -4, 0 }, { "RuinColumn", -27, -8, 0 }, { "RuinColumn", 27, -8, 0 }, { "RuinWall", 0, 26, 180 }, { "RuinColumnLow", -26, 24, 90 }, { "RuinColumn", 27, 22, 0 } },
			}, cover = { RuinColumn = 2, RuinWall = 1, DesertSlab = 1 }, clutter = { ClayPots = 2, RuinColumnLow = 1 } },
			Pyramid = { name = "THE PYRAMID", w = 2, h = 2, count = { 1, 1 }, fill = 0, sets = { { { "Pyramid", 0, 0, 0 } } } }, -- people can go in, see shared/Tomb
			Bones = { name = "SOMETHING HUGE", w = 2, h = 1, count = { 1, 1 }, fill = 0.5, sets = { { { "DinoSkull", -24, 0, -80 }, { "GiantRibs", 14, 0, 90 } } }, clutter = { CowSkullPost = 1, Tumbleweed = 1 } },
			Market = { name = "MARKET", w = 2, h = 2, count = { 1, 1 }, sets = {
				{ { "DesertWell", 0, 0, 0 }, { "MarketStallDesert", -19, -15, 25 }, { "MarketStallBlue", 19, -15, -25 }, { "DesertTent", -19, 19, 155 }, { "MarketStallDesert", 19, 18, 205 } },
				{ { "DesertWell", 0, 0, 0 }, { "MarketStallDesert", -20, 0, 90 }, { "MarketStallBlue", 20, 0, -90 }, { "DesertTent", 0, 22, 180 }, { "WoodCart", 4, -20, 10 } },
			}, clutter = { ClayPots = 3, WoodCart = 1, LuggagePile = 1 } },
			Oasis = { name = "WIND PUMP", w = 1, h = 1, count = { 1, 1 }, sets = { { { "WindPump", 0, 0, 20 } }, { { "WindPump", 0, 0, 200 } } }, fill = 0.4, clutter = { PricklyPear = 2, ClayPots = 1, SaguaroSmall = 1 } },
			Office = { name = "BRANCH OFFICE", w = 1, h = 1, count = { 1, 2 }, sets = { { { "SandOffice", -5, 2, 25 }, { "SandCooler", 13, -11, 0 } }, { { "SandOffice", 6, -3, -150 }, { "SandCooler", -13, 11, 0 } } }, fill = 0.5 },
			Cacti = { name = "CACTUS FIELD", w = 2, h = 1, count = { 1, 3 }, fill = 1.3, cover = { Saguaro = 5, DesertRock = 1 }, clutter = { SaguaroSmall = 3, PricklyPear = 3, BarrelCactus = 2 } },
			Canyon = { name = "RED ROCKS", w = 2, h = 2, count = { 1, 2 }, sets = { { { "RockArch", 0, 0, 0 }, { "Hoodoo", -26, 26, 0 }, { "DesertSlab", 24, -26, 0 } }, { { "Hoodoo", -20, -16, 0 }, { "Hoodoo", 18, 16, 60 }, { "DesertSlab", 18, -24, 90 }, { "DesertRock", -20, 22, 40 } } }, cover = { Hoodoo = 2, DesertSlab = 2, DesertRock = 2 } },
			Dunes = { name = "DUNES", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { DesertRock = 4, DesertSlab = 2, Saguaro = 3, Hoodoo = 1, DeadTree = 2, Jeep = 1, TelegraphPole = 1 },
		clutter = { PricklyPear = 3, SaguaroSmall = 2, BarrelCactus = 2, Tumbleweed = 3, OilDrums = 1, CowSkullPost = 1, WoodCart = 1 },
		litter = { DryGrass = 5, Pebbles = 4 }, thick = 5, dense = { 1.25, 1.3 },
		edge = { "MesaEdgeA", "MesaEdgeB" }, foot = { "DesertRock", "DesertSlab", "Hoodoo", "Saguaro", "DesertRock", "DeadTree", "PricklyPear" }, rocks = 0.4, reach = 20,
		ground = { swell = 4, long = 120, ripple = 0.16, wave = 7 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- Dusk. The stones stand in rows, because somebody was paid by the row. The names on them are in shared/Trades, and none is a real one.
	Graveyard = {
		id = "Graveyard", lamp = "C87028", wide = 8, deep = 8, bites = { 3, 6 }, landmark = "Chapel", rest = "Lawn",
		houses = { "Mausoleum", "KeepersShed" }, homes = { 3, 4 },
		spread = { { kind = "OfferingStone", count = 6, least = 6, apart = 52, square = true } },
		zones = {
			Entrance = { name = "MAIN GATE", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, clutter = { StoneUrn = 1, LeafHeap = 1 } },
			Chapel = { name = "THE CHAPEL", w = 2, h = 2, count = { 1, 1 }, fill = 0, sets = { { { "Chapel", 0, 0, 0 } } } },
			Rows = { name = "THE QUIET ROWS", w = 2, h = 2, count = { 1, 2 }, fill = 0.4, sets = {
				{ { "StoneAngelStatue", 0, 0, 0 }, { "GraveRound", -24, -22, 0 }, { "GraveDouble", -14, -22, 0 }, { "GraveLeaning", 16, -22, 0 }, { "GraveRound", 25, -22, 0 }, { "GraveBroken", -25, 22, 0 }, { "GraveRound", -16, 22, 0 }, { "GraveDouble", 15, 22, 0 }, { "GraveLeaning", 26, 22, 0 } },
				{ { "GraveObelisk", 0, 0, 0 }, { "GraveDouble", -24, -22, 0 }, { "GraveRound", -14, -22, 0 }, { "GraveBroken", 15, -22, 0 }, { "GraveDouble", 25, -22, 0 }, { "GraveLeaning", -26, 22, 0 }, { "GraveDouble", -16, 22, 0 }, { "GraveRound", 16, 22, 0 }, { "GraveRound", 25, 22, 0 } },
			} },
			Family = { name = "FAMILY PLOT", w = 2, h = 1, count = { 1, 2 }, fill = 0.5, sets = {
				{ { "GraveDouble", 0, -3, 0 }, { "GraveRound", -11, -3, 0 }, { "GraveRound", 11, -3, 0 }, { "GraveFence", -29, 9, 90 }, { "GraveFence", 29, 9, 90 }, { "GraveFlowers", 0, 1.6, 0 } },
			} },
			Plot = { name = "OPEN POSITION", w = 1, h = 1, count = { 1, 2 }, fill = 0.4, sets = { { { "DugHole", 0, 0, 0 }, { "GraveBroken", 0, -11, 0 }, { "KeepersBarrow", 12, 5, 0 } } } },
			Angels = { name = "ANGEL WALK", w = 2, h = 1, count = { 1, 1 }, fill = 0.5, sets = { { { "StoneAngelStatue", -20, 0, 90 }, { "StoneAngelStatue", 20, 0, -90 }, { "GraveLantern", 0, 12, 0 } } } },
			Yews = { name = "THE YEWS", w = 2, h = 1, count = { 1, 2 }, fill = 1.2, cover = { CypressTree = 4, BareTree = 1 } },
			Oak = { name = "THE OLD OAK", w = 1, h = 1, count = { 1, 1 }, fill = 0.3, sets = { { { "GnarledOak", 0, 0, 0 } } } },
			Lawn = { name = "THE LAWN", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { GraveDouble = 4, GraveRound = 3, GraveLeaning = 2, BareTree = 3, CypressTree = 2, GraveLantern = 3, GraveFence = 3, StoneAngelStatue = 1, GraveObelisk = 1 },
		clutter = { GraveBroken = 2, GraveFlowers = 3, LeafHeap = 2, StoneUrn = 2, KeepersBarrow = 1 },
		litter = { HeatherPatch = 3, FallenLeaves = 4, DryGrass = 3 }, thick = 6, dense = { 1.7, 1.2 },
		edge = { "GraveHillA", "GraveHillB" }, foot = { "CypressTree", "BareTree", "GraveFence", "CypressTree", "GraveObelisk" }, rocks = 0.34, reach = 20,
		ground = { swell = 2.4, long = 115, ripple = 0.1, wave = 8 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- A warm evening. Half of it is corn, and something walks through the corn next to you.
	Farm = {
		id = "Farm", corn = true, lamp = "C0762A", wide = 8, deep = 8, bites = { 3, 5 }, landmark = "Barn", rest = "Corn",
		houses = { "FarmHouse", "FeedStore" }, homes = { 3, 4 }, spread = {},
		zones = {
			Entrance = { name = "FARM GATE", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, clutter = { HayBale = 1, WoodCart = 1 } },
			Barn = { name = "THE RED BARN", w = 2, h = 2, count = { 1, 1 }, fill = 0, sets = { { { "RedBarn", 0, 6, 0 }, { "GrainSilo", -20, -27, 0 } } } },
			Maze = { name = "CORN MAZE", w = 2, h = 2, count = { 2, 3 }, fill = 0 },
			Orchard = { name = "THE ORCHARD", w = 2, h = 1, count = { 1, 1 }, fill = 0.2, sets = { { { "AppleTree", -20, 0, 0 }, { "AppleTree", 14, 0, 0 } } } },
			Pumpkins = { name = "PUMPKIN PATCH", w = 2, h = 1, count = { 1, 1 }, fill = 0.7, sets = { { { "StrawScarecrow", 0, 0, 0 }, { "PumpkinPatch", -11, 0, 0 }, { "PumpkinPatch", 11, 0, 90 }, { "PumpkinPatch", -28, 3, 0 }, { "PumpkinPatch", 28, -3, 90 } } }, clutter = { PumpkinPatch = 1 } },
			Hay = { name = "THE HAY FIELD", w = 2, h = 1, count = { 1, 1 }, fill = 0.8, sets = { { { "BigHayBale", -13, 0, 0 }, { "BigHayBale", 13, 0, 90 } } }, cover = { BigHayBale = 1 }, clutter = { HayBale = 3, WoodCart = 1 } },
			Pigs = { name = "THE PIG PEN", w = 1, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "PigTrough", 0, 0, 0 }, { "RailFence", 0, -9, 0 }, { "RailFence", 0, 9, 0 }, { "RailFenceLantern", 12, 0, 90 } } }, clutter = { SupplySacks = 1 } },
			Coops = { name = "THE CHICKEN YARD", w = 1, h = 1, count = { 1, 1 }, fill = 0.3, sets = { { { "ChickenCoop", -4, -7, 0 }, { "FarmWell", 6, 9, 0 } } }, clutter = { SupplySacks = 1 } },
			Pump = { name = "THE WIND PUMP", w = 1, h = 1, count = { 1, 1 }, fill = 0.2, sets = { { { "WindMill", -9, -2, 0 }, { "WaterTank", 5, 3, 0 } } } },
			Office = { name = "FIELD OFFICE", w = 1, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "MossOffice", 0, 0, 0 } } }, cover = { BigHayBale = 1 }, clutter = { HayBale = 1 } },
			Meadow = { name = "THE MEADOW", w = 1, h = 1, count = { 5, 7 } },
			Corn = { name = "THE CORN", w = 1, h = 1, count = { 0, 0 }, fill = 0.25, cover = { StrawScarecrow = 2, RailFence = 1 }, clutter = { PumpkinPatch = 1, SupplySacks = 1 } },
		},
		cover = { AppleTree = 3, BigHayBale = 3, RailFence = 2, RailFenceLantern = 1, StrawScarecrow = 1 },
		clutter = { HayBale = 4, PumpkinPatch = 3, SupplySacks = 2, WoodCart = 1 },
		litter = { DryGrass = 1 }, thick = 4, dense = { 1.5, 1 },
		edge = { "FarmHillA", "FarmHillB" }, foot = { "AppleTree", "RailFence", "CornBlock", "CornBlock" }, rocks = 0.5, reach = 20,
		ground = { swell = 2, long = 130, ripple = 0.08, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- Sunset behind the keep. You got in easily, which should have made you think.
	Castle = {
		id = "Castle", walled = true, lamp = "C87028", wide = 9, deep = 8, bites = { 0, 0 }, landmark = "Keep", rest = "Ward",
		houses = { "ChapelSmall", "CastleKitchen" }, homes = { 3, 4 },
		spread = { { kind = "BigCatapult", count = 8, least = 6, apart = 54, square = true } },
		zones = {
			Entrance = { name = "VISITOR PARKING", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, cover = { MossBoulder = 1 }, clutter = { StackedBarrels = 1, HayWagon = 1 } },
			Bank = { name = "THE MOAT", w = 1, h = 1, count = { 0, 0 }, cover = { MossBoulder = 3, TallPine = 4 }, clutter = { AxeStump = 1, BerryBush = 2 } },
			Keep = { name = "THE KEEP", w = 3, h = 2, count = { 1, 1 }, fill = 0.2, sets = { { { "Keep", 0, 0, 0 } } }, cover = { HayWagon = 1 }, clutter = { FireBasket = 1, CastleBanner = 1 } },
			Market = { name = "MARKET SQUARE", w = 2, h = 2, count = { 1, 1 }, fill = 0.4, sets = {
				{ { "CourtWell", 0, 0, 0 }, { "CastleStall", -20, -16, 25 }, { "CastleStall", 20, -16, -25 }, { "CastleStall", -20, 18, 155 }, { "CastleStall", 20, 18, 205 } },
				{ { "CourtWell", 0, 0, 0 }, { "CastleStall", -21, 0, 90 }, { "CastleStall", 21, 0, -90 }, { "CastleStall", 0, 23, 180 }, { "HayWagon", 0, -23, 0 } },
			}, clutter = { StackedBarrels = 3, SupplySacks = 2 } },
			Stable = { name = "THE STABLES", w = 2, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "StableRow", -6, -2, 0 }, { "WaterTrough", 22, 2, 90 }, { "HayBale", 30, -8, 0 } } }, clutter = { HayBale = 3 } },
			Forge = { name = "THE BLACKSMITH", w = 1, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "BlacksmithHouse", 0, -4, 0 } } }, clutter = { ShieldRack = 1, StackedBarrels = 1 } },
			Yard = { name = "TRAINING GROUND", w = 2, h = 1, count = { 1, 2 }, fill = 0.5, sets = {
				{ { "ShieldRack", 0, 0, 0 }, { "StrawDummy", -20, -6, 20 }, { "StrawDummy", -28, 6, -15 }, { "StrawDummy", 20, 6, 170 }, { "StrawDummy", 28, -6, 200 } },
			}, clutter = { StrawDummy = 2, HayBale = 1, ShieldRack = 1 } },
			Office = { name = "ROYAL PAPERWORK", w = 1, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "MossOffice", 0, 0, 0 } } }, clutter = { FireBasket = 1, StackedBarrels = 1 } },
			Ward = { name = "THE COURTYARD", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { HayWagon = 4, CastleStall = 3, ShieldRack = 2, CourtWell = 1, MossBoulder = 1 },
		clutter = { StackedBarrels = 4, FireBasket = 4, CastleBanner = 2, HayBale = 3, StrawDummy = 1, WaterTrough = 1, SupplySacks = 1 },
		litter = { DryGrass = 3, Pebbles = 1 }, thick = 3, dense = { 1.7, 1.2 },
		edge = { "ForestCliffA", "ForestCliffB" }, foot = { "TallPine", "TallPine", "GnarledOak" }, rows = 2, rocks = 0.5, reach = 20,
		ground = { swell = 1.2, long = 110, ripple = 0.06, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- Dusk in a friendly old town without brakes. Its streets and houses are planned in Town, only the courtyards are filled from here.
	City = {
		id = "City", town = true, lamp = "C87028", wide = 8, deep = 8, bites = { 0, 0 }, landmark = "Round", rest = "Yard",
		houses = { "Diner", "LaunderetteHouse" }, homes = { 2, 3 },
		spread = {},
		zones = {
			Entrance = { name = "TOWN GATE", w = 3, h = 1, count = { 1, 1 }, fill = 0.5, cover = { PavementTree = 1 }, clutter = { RedHydrant = 1 } },
			Round = { name = "CLOCK SQUARE", w = 1, h = 1, count = { 1, 1 }, fill = 0 },
			Street = { name = "HIGH STREET", w = 1, h = 1, count = { 1, 1 }, fill = 0 },
			Crossing = { name = "CROSSROADS", w = 1, h = 1, count = { 1, 1 }, fill = 0 },
			Cinema = { name = "THE CINEMA", w = 2, h = 1, count = { 1, 1 }, fill = 0 },
			Fountain = { name = "FOUNTAIN SQUARE", w = 1, h = 1, count = { 1, 1 }, fill = 0 },
			Yard = { name = "COURTYARD", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { WasteContainer = 4, PavementTree = 3, CityVan = 1.5, CityTaxi = 1 },
		clutter = { WasteContainer = 3, RedHydrant = 1, ClayPots = 5, LuggagePile = 2 },
		litter = {}, thick = 0, dense = { 1.4, 0.6 },
		edge = { "TownEdgeA", "TownEdgeB" }, foot = {}, rocks = 1, reach = 17,
		ground = { swell = 0, long = 110, ripple = 0, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- The show is over and nobody switched it off. See Fair for where the zones go.
	Circus = {
		id = "Circus", fair = true, lamp = "FFC36A", wide = 9, deep = 8, bites = { 2, 4 }, landmark = "Top", rest = "Green",
		houses = { "CaravanRed", "CaravanGreen" }, homes = { 2, 2 },
		spread = {
			{ kind = "StarCannon", count = 8, least = 6, apart = 54, square = true }, { kind = "LightPost", count = 10, least = 4, apart = 34 },
			{ kind = "CircusLantern", count = 8, least = 3, apart = 40 },
		},
		zones = {
			Entrance = { name = "GUEST PARKING", w = 3, h = 1, count = { 1, 1 }, fill = 0.3, cover = { BalloonCrate = 1 }, clutter = { BalloonCrate = 1, StarDrum = 1 } },
			Top = { name = "THE BIG TOP", w = 3, h = 2, count = { 1, 1 }, fill = 0, sets = { {
				{ "CircusTent", 0, 0, 0 }, { "CircusRing", 0, 0, 0 }, { "StandSection", -35.4, 11, 90 }, { "StandSection", -35.4, -11, 90 }, { "StandSection", 35.4, 11, -90 }, { "StandSection", 35.4, -11, -90 },
				{ "TrapezeTower", -34.6, -28.6, 0 }, { "TrapezeTower", 34.6, -28.6, 0 }, { "StarDrum", -37, 28, 0 }, { "JugglingPile", 37, 28, 0 },
			} } },
			Midway = { name = "THE MIDWAY", w = 3, h = 2, count = { 1, 1 }, fill = 0.2, sets = {
				{ { "CanStall", -23, 6, 90 }, { "BearStall", 23, 2, -90 }, { "PopcornWagon", -24, -9, 80 }, { "CandyFlossCart", 24, -13, -80 }, { "BalloonCrate", -22, 19, 0 }, { "CircusLantern", 21, 17, 0 } },
				{ { "BearStall", -23, 2, 90 }, { "CanStall", 23, 6, -90 }, { "CandyFlossCart", -24, -13, 80 }, { "PopcornWagon", 24, -9, -80 }, { "CircusLantern", -21, 17, 0 }, { "BalloonCrate", 22, 19, 0 } },
			}, cover = { StripedFence = 1 }, clutter = { BalloonCrate = 1, JugglingPile = 1 } },
			Carousel = { name = "THE CAROUSEL", w = 2, h = 2, count = { 1, 1 }, fill = 0.3, sets = { { { "Carousel", 0, 0, 0 } } }, clutter = { StarDrum = 1, BalloonCrate = 1 } },
			Wheel = { name = "THE BIG WHEEL", w = 2, h = 2, count = { 1, 1 }, fill = 0.4, sets = { { { "FerrisWheel", 0, 0, 0 } } }, clutter = { BalloonCrate = 1, StarDrum = 1 } },
			Mirrors = { name = "HALL OF MIRRORS", w = 2, h = 1, count = { 1, 1 }, fill = 0.2, sets = { { { "MirrorHall", 0, 0, 0 } } }, clutter = { StarDrum = 1 } },
			Camp = { name = "THE CARAVANS", w = 1, h = 2, count = { 1, 1 }, fill = 0.3, sets = { { { "CampfireRing", 0, 0, 0 }, { "CaravanBlue", 0, 28, 0 } } }, cover = { StarDrum = 1 }, clutter = { JugglingPile = 1, StarDrum = 1 } },
			Parking = { name = "CLOWN PARKING", w = 1, h = 1, count = { 1, 2 }, fill = 0.4, sets = { { { "SpottedCar", 0, 0, 0 } } }, clutter = { JugglingPile = 1, BalloonCrate = 1 } },
			Strength = { name = "TEST YOUR STRENGTH", w = 1, h = 1, count = { 1, 1 }, fill = 0.3, sets = { { { "StrengthTower", 0, 0, 0 }, { "StarDrum", 9, 4, 0 } } }, clutter = { StarDrum = 1 } },
			Grove = { name = "THE FIRS", w = 1, h = 1, count = { 2, 3 }, cover = { TallPine = 1 }, clutter = { MossBoulder = 1, BerryBush = 2 } },
			Green = { name = "THE GREEN", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { StripedFence = 4, SpottedCar = 1, PopcornWagon = 2, CandyFlossCart = 1, TallPine = 2 },
		clutter = { BalloonCrate = 3, StarDrum = 3, JugglingPile = 3, BerryBush = 1 },
		litter = { FernPatch = 1 }, thick = 2, dense = { 1.6, 1.1 },
		edge = { "ForestCliffA", "ForestCliffB" }, foot = { "TallPine", "StripedFence", "TallPine" }, rows = 2, rocks = 0.25, reach = 18,
		ground = { swell = 1, long = 110, ripple = 0.05, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- A quiet night under northern lights. It wants you to stop moving. See Frozen for where the zones go.
	Arctic = {
		id = "Arctic", lake = true, lamp = "FFC36A", wide = 9, deep = 8, bites = { 3, 5 }, landmark = "Station", rest = "Snowfield",
		houses = { "BigIgloo" }, homes = { 2, 2 },
		spread = {
			{ kind = "StripedPole", count = 8, least = 4, apart = 50 }, { kind = "RopeFence", count = 8, least = 4, apart = 34 },
			{ kind = "IceBerg", count = 3, least = 1, apart = 80 }, { kind = "RadioMast", count = 1, least = 1, apart = 60 },
		},
		zones = {
			Entrance = { name = "BASE CAMP PARKING", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, cover = { SnowRock = 1 }, clutter = { ParcelStack = 1, FurSledge = 1 } },
			Lake = { name = "THE FROZEN LAKE", w = 3, h = 3, count = { 1, 1 }, fill = 0, sets = { { { "IceHut", -28, -28, 0 }, { "IceFloe", 28, 30, 20 }, { "IceFloe", 30, -22, -35 } } } },
			Village = { name = "IGLOO VILLAGE", w = 1, h = 2, count = { 1, 1 }, fill = 0.2, sets = { { { "CampRing", 0, 0, 0 }, { "FurSledge", 0, -32, 0 }, { "StripedPole", 4, 33, 0 } } }, clutter = { SnowRock = 1, FurSledge = 1 } },
			Station = { name = "RESEARCH STATION", w = 2, h = 2, count = { 1, 1 }, fill = 0.2, sets = { { { "PolarStation", 1, -1, 0 } } }, cover = { SnowRock = 1 }, clutter = { ParcelStack = 1, StripedPole = 1 } },
			Workshop = { name = "PARCEL WORKSHOP", w = 2, h = 2, count = { 1, 1 }, fill = 0.3, sets = { { { "ParcelCabin", 0, 0, 0 }, { "ParcelBelt", 29, 8, 0 }, { "ParcelStack", -29, 10, 0 }, { "StripedPole", -27, -20, 0 } } }, clutter = { ParcelStack = 1 } },
			Yard = { name = "SNOWCAT YARD", w = 2, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "SnowCat", 0, 0, 90 }, { "ParcelStack", 22, 6, 0 }, { "FurSledge", -22, -4, 90 } } }, clutter = { ParcelStack = 1 } },
			Wood = { name = "THE FIR WOOD", w = 2, h = 2, count = { 1, 1 }, fill = 1.3, cover = { SnowFir = 5, FestiveFir = 1 }, clutter = { SnowRock = 1 } },
			Cliffs = { name = "ICE CLIFFS", w = 2, h = 1, count = { 0, 1 }, fill = 0.6, sets = { { { "IceCliff", 0, 0, 0 } } }, cover = { SnowRock = 1, IceBerg = 1 }, clutter = { SnowRock = 1 } },
			Grove = { name = "SNOWY GROVE", w = 1, h = 1, count = { 2, 3 }, cover = { SnowFir = 1 }, clutter = { SnowRock = 1 } },
			Snowfield = { name = "SNOWFIELD", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { SnowRock = 4, SnowFir = 4, ParcelStack = 1 },
		clutter = { SnowRock = 2, ParcelStack = 2, RopeFence = 1, FurSledge = 1, StripedPole = 1 },
		litter = { Pebbles = 1 }, thick = 1, dense = { 1.6, 1.1 },
		edge = { "IceCliff", "IceBerg" }, foot = { "SnowRock", "SnowFir", "SnowRock" }, rows = 2, rocks = 0.6, reach = 18,
		ground = { swell = 1, long = 100, ripple = 0.05, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- A golden evening in a child's dream. Everything is sweet and nothing stands still. See Open/Candy for where the zones and the river go.
	Candyland = {
		id = "Candyland", candy = true, lamp = "FFC36A", wide = 9, deep = 8, bites = { 2, 4 }, landmark = "Factory", rest = "Meadow",
		houses = { "GingerHouse" }, homes = { 2, 2 },
		spread = {
			{ kind = "GumballMachine", count = 8, least = 4, apart = 50, square = true }, { kind = "ChocolateFountain", count = 2, least = 1, apart = 90 },
			{ kind = "CaneLamp", count = 8, least = 4, apart = 44 },
		},
		zones = {
			Entrance = { name = "VISITOR PARKING", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, cover = { CookieRock = 1 }, clutter = { SweetJar = 1, MarshmallowBench = 1 } },
			Factory = { name = "THE SWEET FACTORY", w = 2, h = 2, count = { 1, 1 }, fill = 0, sets = { { { "SweetFactory", 0, 0, 0 }, { "LiquoriceWheel", 33, 0, 90 } } } },
			JellyHills = { name = "JELLY HILLS", w = 2, h = 2, count = { 1, 1 }, fill = 0.3, clutter = { SugarCrystal = 1 } },
			Marsh = { name = "CARAMEL MARSH", w = 2, h = 2, count = { 1, 1 }, fill = 0.5, cover = { CookieRock = 1 }, clutter = { WaferStack = 1 } },
			Lollipops = { name = "LOLLIPOP WOOD", w = 2, h = 2, count = { 1, 1 }, fill = 1.2, cover = { LollipopTree = 1 } },
			Cotton = { name = "COTTON CANDY GROVE", w = 2, h = 2, count = { 1, 1 }, cover = { CottonTree = 1 }, clutter = { SugarCrystal = 1 } },
			Gumballs = { name = "GUMBALL SQUARE", w = 2, h = 2, count = { 1, 1 }, fill = 0.7, cover = { CupcakeStand = 1, LollipopTree = 1 }, clutter = { SweetJar = 3, MarshmallowBench = 2 } },
			Arches = { name = "DOUGHNUT ARCHES", w = 2, h = 2, count = { 1, 1 }, cover = { DoughnutArch = 3, CookieRock = 1 }, clutter = { CaneFence = 2, SweetJar = 1 } },
			Market = { name = "CUPCAKE MARKET", w = 2, h = 2, count = { 1, 1 }, cover = { CupcakeStand = 3, WaferStack = 1 }, clutter = { MarshmallowBench = 2, WaferStack = 2, SweetJar = 1 } },
			Meadow = { name = "SUGAR MEADOW", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { LollipopTree = 4, CottonTree = 2, CookieRock = 3, SugarCrystal = 1, CupcakeStand = 0.5 },
		clutter = { SweetJar = 2, MarshmallowBench = 2, WaferStack = 2, CaneFence = 2, SugarCrystal = 1 },
		litter = {}, thick = 0, dense = { 1.6, 1 },
		edge = { "IceCreamMountain" }, foot = { "CookieRock", "LollipopTree", "CottonTree" }, rows = 2, rocks = 0.6, reach = 22,
		ground = { swell = 2.2, long = 100, ripple = 0.05, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- The floor of the sea. Pale sand, a wreck in two halves, and air is what it is about, see shared/Deep and DeepActs.
	Underwater = {
		id = "Underwater", kelp = true, tide = true, lamp = "D9782C", wide = 8, deep = 8, bites = { 2, 4 }, landmark = "Ship", rest = "Sand",
		houses = { "SeaDome" }, homes = { 2, 2 },
		spread = { { kind = "DivingBell", count = 8, least = 8, apart = 46, square = true }, { kind = "BubbleVent", count = 4, least = 3, apart = 60 } },
		zones = {
			Entrance = zone("THE ANCHORAGE", 3, 1),
			Ship = zone("THE SUNKEN SHIP", 3, 2, { { "SunkenShip", -22, 0, 90 }, { "ShipStern", 34, 0, -90 } }),
			Kelp = { name = "KELP FOREST", w = 2, h = 2, count = { 2, 3 }, fill = 0.3, cover = { SeaRock = 1 } },
			Coral = { name = "CORAL GARDEN", w = 2, h = 2, count = { 1, 2 }, sets = { { { "CoralArch", 0, 0, 0 } } }, cover = { CoralTubes = 3, CoralFan = 3 }, clutter = { CoralFan = 1, CoralTubes = 1 } },
			Clams = zone("CLAM BEDS", 2, 1, { { "GiantClam", -22, 0, 20 }, { "GiantClam", 2, 9, -30 }, { "GiantClam", 24, -7, 60 } }),
			Temple = zone("LOST TEMPLE", 2, 2, { { "TempleGate", 0, -14, 0 }, { "TempleColumn", -18, 8, 0 }, { "TempleColumn", 18, 8, 0 }, { "TempleColumn", -18, 26, 0 }, { "TempleColumn", 18, 26, 0 } }),
			Camp = zone("DIVER CAMP", 2, 1, { { "TreasureCrate", -12, 0, 0 }, { "DiverLamp", -2, 8, 0 }, { "TreasureCrate", 4, -6, 90 }, { "DiverLamp", 16, 6, 0 }, { "Anchor", 24, -8, 0 } }),
			Vents = zone("VENT FIELD", 2, 1, { { "BubbleVent", -20, 0, 0 }, { "BubbleVent", 2, 8, 0 }, { "BubbleVent", 22, -5, 0 } }),
			Bones = zone("WHALE BONES", 2, 1, { { "WhaleBones", 0, 0, 0 } }),
			Office = zone("SUNKEN OFFICE", 1, 1, { { "BeachOffice", 0, 0, 0 } }, 2),
			Sand = zone("SAND FLATS", 1, 1),
		},
		cover = { SeaRock = 5, ReefShelf = 3, CoralFan = 4, CoralTubes = 4 },
		clutter = { TreasureCrate = 2, CoralFan = 2, DiverLamp = 1, Anchor = 1 },
		litter = { CoralFan = 3, CoralTubes = 2 }, thick = 2, dense = { 1.6, 1 },
		edge = { "ReefShelf" }, foot = { "SeaRock", "CoralTubes", "KelpBlock" }, rocks = 0.5, reach = 22,
		ground = { swell = 1.6, long = 110, ripple = 0.1, wave = 8 }, hunt = { sight = 1.5, pace = 1.15, echo = 2 },
	},
	-- Dusk inside an old crater, and the bottom of it is filling up. See Crater for where the zones go.
	Volcano = {
		id = "Volcano", volcano = true, lamp = "FFA85C", wide = 8, deep = 8, bites = { 0, 0 }, landmark = "Drill", rest = "Slope",
		houses = { "ResearchHut" }, homes = { 2, 2 }, spread = {},
		zones = {
			Entrance = { name = "LANDING LEDGE", w = 3, h = 1, count = { 1, 1 }, fill = 0.4, clutter = { SupplyCrate = 1 } },
			Drill = { name = "THE CRATER DRILL", w = 2, h = 2, count = { 1, 1 }, fill = 0.2, sets = { { { "CraterDrill", 0, 0, 0 } } }, clutter = { SupplyCrate = 1 } },
			Pumps = { name = "PUMPING STATION", w = 2, h = 1, count = { 1, 1 }, fill = 0.8, cover = { HeatShield = 1, SensorMast = 1 }, clutter = { SupplyCrate = 2, CoolingBarrel = 1 } },
			Rails = { name = "RAIL YARD", w = 2, h = 1, count = { 1, 1 }, fill = 0.8, cover = { OreCart = 3, HeatShield = 1 }, clutter = { SupplyCrate = 1 } },
			Ash = { name = "ASH WOOD", w = 2, h = 2, count = { 1, 1 }, fill = 1.3, cover = { AshTree = 1 }, clutter = { ObsidianSpike = 1 } },
			Heads = { name = "STONE HEADS", w = 2, h = 1, count = { 1, 1 }, fill = 0.7, cover = { TickleHead = 1 }, clutter = { ObsidianSpike = 1 } },
			Steps = { name = "BASALT STEPS", w = 2, h = 1, count = { 1, 1 }, cover = { BlackBoulder = 2, ObsidianSpike = 1 }, clutter = { ObsidianSpike = 1 } },
			Steam = { name = "STEAM FIELD", w = 2, h = 1, count = { 1, 1 }, cover = { BlackBoulder = 1 }, clutter = { CoolingBarrel = 1 } },
			Slope = { name = "THE SLOPE", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { BlackBoulder = 5, ObsidianSpike = 3, AshTree = 3, HeatShield = 1, OreCart = 1 },
		clutter = { SupplyCrate = 2, ObsidianSpike = 1, WarningLamp = 1 },
		litter = { Pebbles = 3, VolcanoFern = 1 }, thick = 3, dense = { 1.9, 1.1 },
		edge = { "BasaltColumns" }, foot = { "BlackBoulder", "ObsidianSpike", "AshTree" }, rocks = 0.8, reach = 18,
		ground = { swell = 0, long = 100, ripple = 0, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- Grey dust that remembers feet, and a rocket that has not left yet.
	Moon = {
		id = "Moon", moon = true, lamp = "CC7229", wide = 8, deep = 8, bites = { 3, 6 }, landmark = "Rocket", rest = "Plain",
		houses = { "BaseDome" }, homes = { 2, 2 }, spread = {},
		zones = {
			Entrance = { name = "LANDING PAD", w = 3, h = 1, count = { 1, 1 }, fill = 0.3, clutter = { StrapCrate = 1, LandingLamp = 1 } },
			Rocket = { name = "THE FREIGHT ROCKET", w = 2, h = 2, count = { 1, 1 }, fill = 0.2, sets = { { { "FreightRocket", 0, 0, 180 } } }, clutter = { StrapCrate = 1 } },
			Base = { name = "MOON BASE", w = 2, h = 2, count = { 1, 1 }, fill = 0.4, sets = { { { "GlassTunnel", 0, 0, 0 }, { "AirLock", 0, -19, 0 }, { "StrapCrate", 20, 6, 0 }, { "OxygenTank", -20, 8, 0 } } }, clutter = { LandingLamp = 1, OxygenTank = 1 } },
			Solar = { name = "SOLAR FIELD", w = 2, h = 1, count = { 1, 1 }, fill = 0, sets = { { { "SolarPanel", -27, 0, 0 }, { "SolarPanel", -9, 0, 0 }, { "SolarPanel", 9, 0, 0 }, { "SolarPanel", 27, 0, 0 } } } },
			Radar = { name = "RADAR DISH", w = 1, h = 1, count = { 1, 1 }, fill = 0, sets = { { { "RadarDish", 0, 0, 0 } } } },
			Drill = { name = "DRILL SITE", w = 1, h = 1, count = { 1, 1 }, fill = 0, sets = { { { "MoonDrill", 0, 0, 0 }, { "StrapCrate", 13, 8, 0 }, { "OxygenTank", -13, -8, 0 } } } },
			Crystal = { name = "CRYSTAL CRATER", w = 2, h = 2, count = { 1, 1 }, fill = 0.3, sets = { { { "CraterRim", 0, 22, 180 }, { "CraterRim", 0, -22, 0 }, { "MoonCrystals", 0, 0, 0 } } }, clutter = { MoonCrystals = 1 } },
			Lander = { name = "THE FIRST VISITOR", w = 2, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "LunarLander", -8, 0, 0 }, { "BlankFlag", 10, 0, 0 } } } },
			Garage = { name = "ROVER GARAGE", w = 1, h = 1, count = { 1, 1 }, fill = 0 },
			Office = { name = "BRANCH OFFICE", w = 2, h = 2, count = { 1, 1 }, fill = 0.2, sets = { { { "BaseDome", 0, 0, 0 } } }, clutter = { StrapCrate = 1, LandingLamp = 1 } },
			Plain = { name = "DARK PLAIN", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { MoonRockA = 3, MoonRockB = 4, CraterRim = 3 },
		clutter = { MoonRockB = 2, OxygenTank = 1, StrapCrate = 2, LandingLamp = 1, MoonCrystals = 0.5 },
		litter = { Pebbles = 1 }, thick = 4, dense = { 2, 1.1 },
		edge = { "MoonRockA" }, foot = { "MoonRockB", "MoonRockB", "MoonCrystals" }, rocks = 0.6, reach = 20,
		ground = { swell = 1.2, long = 90, ripple = 0.03, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- Golden light, a gorge and a temple with a stone in its mouth. See Vale for where everything goes.
	Jungle = {
		id = "Jungle", jungle = true, lamp = "FFC36A", wide = 9, deep = 8, bites = { 1, 3 }, landmark = "Temple", rest = "Thicket",
		houses = {}, homes = { 0, 0 }, spread = {}, -- the platforms in the trees are the safe places
		zones = {
			Entrance = { name = "VISITOR CLEARING", w = 3, h = 1, count = { 1, 1 }, fill = 0.3, cover = { FernRock = 1 }, clutter = { FernRock = 1 } },
			Temple = { name = "THE SLOTH TEMPLE", w = 2, h = 2, count = { 1, 1 }, fill = 0, sets = { { { "SlothTemple", 0, 0, 0 } } } },
			Bank = { name = "THE GORGE", w = 1, h = 1, count = { 0, 0 }, fill = 0.6, cover = { BananaPlant = 2, FernRock = 1 }, clutter = { FernRock = 1 } },
			Camp = { name = "FACILITY SURVEY CAMP", w = 1, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "HammockCamp", 0, 0, 0 } } } },
			Jeep = { name = "FUTURE PARKING SPACES", w = 1, h = 1, count = { 1, 1 }, fill = 0.4, sets = { { { "LostJeep", 0, 0, 20 } } } },
			Ruins = { name = "OLD RUINS", w = 1, h = 1, count = { 1, 1 }, fill = 1, cover = { BrokenColumn = 2, TempleWall = 1 }, clutter = { FlameBowl = 1, BrokenColumn = 1 } },
			Thicket = { name = "THE THICKET", w = 1, h = 1, count = { 0, 0 } },
		},
		cover = { CanopyTree = 7, BananaPlant = 6, FernRock = 4, BrokenColumn = 2, TempleWall = 1.5 },
		clutter = { FernRock = 3, FlameBowl = 2, BananaPlant = 2 },
		litter = { GiantLeaves = 1, FernPatch = 2 }, thick = 6, dense = { 1.8, 1 },
		edge = { "FernRock", "TempleWall" }, foot = { "CanopyTree", "CanopyTree", "BananaPlant", "GiantLeaves" }, rows = 2, rocks = 0.12, reach = 20,
		ground = { swell = 1.8, long = 100, ripple = 0.05, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- The visitors are gone and the animals are awake. See Park for where everything goes.
	Zoo = {
		id = "Zoo", zoo = true, lamp = "FFC36A", wide = 8, deep = 8, bites = { 0, 0 }, landmark = "Aviary", rest = "Yards",
		houses = {}, homes = { 0, 0 }, -- every enclosure has a staff door that no hunter fits through
		spread = { { kind = "OldStreetLamp", count = 9, least = 5, apart = 34 }, { kind = "LeatherBench", count = 6, least = 3, apart = 34 }, { kind = "PaperKiosk", count = 2, least = 1, apart = 70, square = true } },
		zones = {
			Entrance = { name = "ZOO ENTRANCE", w = 3, h = 1, count = { 1, 1 }, fill = 0 },
			Aviary = { name = "THE GREAT AVIARY", w = 2, h = 2, count = { 1, 1 }, fill = 0 },
			Plaza = { name = "VISITOR PLAZA", w = 1, h = 1, count = { 0, 0 } },
			Yards = { name = "THE ENCLOSURES", w = 1, h = 1, count = { 0, 0 }, fill = 0.6 },
		},
		cover = { PavementTree = 4, BerryBush = 4, FlowerTub = 1 },
		clutter = { FlowerTub = 3, BerryBush = 2, BalloonCrate = 1 },
		litter = { FernPatch = 3 }, thick = 3, dense = { 1.6, 1 },
		edge = { "FernRock", "MossBoulder" }, foot = { "BerryBush", "PavementTree" }, rows = 2, rocks = 0.35, reach = 20,
		ground = { swell = 0.9, long = 90, ripple = 0.03, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
	-- Closing time was years ago, and nobody told the rides. See Funland for where everything goes.
	ThemePark = {
		id = "ThemePark", rides = true, lamp = "FFC36A", wide = 8, deep = 8, bites = { 0, 0 }, landmark = "Wheel", rest = "Rides",
		houses = {}, homes = { 0, 0 }, -- a queue is as good as a door
		spread = { { kind = "BulbLamp", count = 14, least = 9, apart = 30 }, { kind = "PavementTree", count = 12, least = 7, apart = 32 }, { kind = "SnackCart", count = 3, least = 2, apart = 60, square = true }, { kind = "LeatherBench", count = 7, least = 4, apart = 30 } },
		zones = {
			Entrance = { name = "MAIN ENTRANCE", w = 3, h = 1, count = { 1, 1 }, fill = 0 },
			Wheel = { name = "THE BIG WHEEL", w = 1, h = 2, count = { 1, 1 }, fill = 0 },
			Street = { name = "MAIN STREET", w = 1, h = 1, count = { 0, 0 }, fill = 0.7 },
			Back = { name = "BEHIND THE COASTER", w = 1, h = 1, count = { 0, 0 } },
			Rides = { name = "THE RIDES", w = 1, h = 1, count = { 0, 0 }, fill = 0.8 },
		},
		cover = { PavementTree = 3, BerryBush = 4, FlowerTub = 1 },
		clutter = { FlowerTub = 3, BerryBush = 3, BalloonCrate = 2, LeatherBench = 1 },
		litter = { FernPatch = 1 }, thick = 1, dense = { 1.8, 1.3 },
		edge = { "MossBoulder" }, foot = { "BerryBush", "PavementTree", "PavementTree" }, rows = 2, rocks = 0.2, reach = 20,
		ground = { swell = 0.6, long = 90, ripple = 0.01, wave = 9 }, hunt = { sight = 1.5, pace = 1.15 },
	},
} :: { [string]: Land }

return Lands
