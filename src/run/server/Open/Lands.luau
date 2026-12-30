--!strict
-- What every open place is made of. No walls: ground with real hills, things that belong there and one landmark. Field plans it from a
-- seed, Ground shapes the earth, Maps/Outdoors builds it. Pure data, sizes come from shared/Furniture:
--   zones     parts of the land. w, h: squares of 40 studs. count: how often, at least and at most. sets: one is picked, each piece is
--             { kind, u, v, angle in degrees }, u along the longer side. fill: how full the rest of it gets, 1 is normal
--   cover     what somebody can hide behind, with odds. tall enough to block a view
--   clutter   smaller things that break or can be climbed on, with odds
--   litter    only looks, nobody can touch it, with odds. thick: how many in a square
--   houses    safe rooms, each a real building of one square with one narrow door
--   edge      what the land ends in: dunes that rise all around, rocks on some stretches of them, and foot, what lies along the rest.
--             rocks: how much of the edge they take. reach: how far they go out
local Lands = {}

export type Odds = { [string]: number }
export type Zone = { name: string, w: number, h: number, count: { number }, sets: { { { any } } }?, fill: number?, cover: Odds?, clutter: Odds? }
export type Land = {
	id: string, wide: number, deep: number, -- squares
	bites: { number }, -- how many squares are missing along the edge, so that no two outlines are the same
	landmark: string, houses: { string }, homes: { number },
	rest: string, -- the zone that takes whatever is left over
	spread: { { kind: string, count: number, least: number, apart: number, square: boolean? } }, -- what the place is about, evenly over all of it
	zones: { [string]: Zone }, cover: Odds, clutter: Odds, litter: Odds, thick: number, dense: { number }, -- dense: big and small things in a square
	edge: { string }, foot: { string }, rocks: number, reach: number,
	ground: Ground, shore: Shore?, hunt: Hunt,
}
-- swell: how high the hills are. long: how far from one to the next. ripple: small unevenness, seen but not felt
export type Ground = { swell: number, long: number, ripple: number, wave: number }
-- With so much room to run, hunters see further and move faster than in a building, or nobody would ever be caught.
export type Hunt = { sight: number, pace: number }
-- One side of the land is the sea. fall: how much lower the water's edge is than the land. sand: how many studs of slope
export type Shore = { fall: number, sand: number }

Lands.List = {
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
} :: { [string]: Land }

return Lands
