--!strict
-- How each building made of rooms looks. Rooms builds them all from these rows.
-- Surfaces: the picture under textures/doubleg_run, how many studs it covers sideways, and up when that is not the height of the wall.
local Styles = {}

export type Surface = { art: string, wide: number, high: number?, color: string, older: Surface? } -- older: shown as long as the picture is not uploaded
export type Style = {
	mood: string, high: number, open: { Wide: number, Door: number }, -- high: the ceiling. open: how high the openings are
	wall: Surface, floor: Surface, ceiling: Surface, edge: string, trim: string, -- edge: bare ends of a wall
	glow: string, lamp: Vector3, -- colour and size of the lamps
	exit: string, names: boolean?, -- what the mint signs say. names: signs with the names of the rooms
	map: string, -- over the floor plan opposite the capsule
	space: number?, -- how high the rooms are where gravity fails: a jump goes 21 studs up there, see pull in Places
	puddles: number?, soft: boolean?, wobble: boolean?, -- soft: carpet. wobble: shift the pictures, so nobody sees the same stain in every room
	panels: number?, off: string?, -- panels: how many of the lamps beside the one that counts still glow, as light on the ceiling only. off: the colour of a dead one
	brass: boolean?, full: number?, -- brass: one small lamp in a brass ring instead of four panels. full: the share of long walls with something on them
	hung: number?, -- one lamp with a dark shade for every 40 studs, this far under the ceiling. It lights a pool on the floor and leaves the corners dark
	round: boolean?, -- those lamps are balls of milky glass under a brass cap
	bulb: string?, -- the lamps themselves, where the colour of their light burns out to white
	rugs: { [string]: Surface }?, -- a carpet with a brass edge in the rooms of these kinds
	stone: string?, matt: boolean?, -- stone: posts and a cornice round wide openings, in this colour. matt: walls that lamps leave no white spots on
	rock: boolean?, -- a cave: terrain grows over the walls, see Rock
	tops: { string }?, -- outdoors: no ceiling, the lamps hang on wires, and these models stand on the walls
	below: { wall: Surface, floor: Surface, ceiling: Surface? }?, above: { wall: Surface, floor: Surface }?, -- other walls and floors on a deck under the ground or over it
	hang: { string }, at: { [string]: number }, -- what hangs on long walls, and how high
}

local LOUNGE: Surface = { art = "PlaceSurfaceAirportCarpet", wide = 10, high = 10, color = "2C3E63" }
local SALON: Surface = { art = "PlaceSurfaceAirportCarpetRed", wide = 10, high = 10, color = "6E2A2C" }
local CAFE: Surface = { art = "PlaceSurfaceAirportCarpetRed", wide = 10, high = 10, color = "6E2A2C" }

Styles.List = {
	Backrooms = {
		mood = "Office", high = 12, open = { Wide = 10.5, Door = 8.5 }, puddles = 0.4, soft = true, wobble = true,
		wall = { art = "PlaceSurfaceOfficeWall", wide = 12, color = "CBC688", older = { art = "OfficeSurfacePaper", wide = 12, color = "CBC688" } }, floor = { art = "PlaceSurfaceOfficeFloor", wide = 20, high = 20, color = "958B5E", older = { art = "OfficeSurfaceCarpet", wide = 40, color = "958B5E" } }, ceiling = { art = "PlaceSurfaceOfficeCeiling", wide = 16, color = "A8A47C", older = { art = "OfficeSurfaceTiles", wide = 16, color = "A8A47C" } },
		panels = 0.7, off = "6B674E", edge = "9D9865", trim = "6B6742", glow = "E6E89A", lamp = Vector3.new(8, 0.2, 4), exit = "WAY OUT", map = "FLOOR PLAN",
		hang = { "WallClock", "WallPhone", "WallNotice", "WallSocket", "WallSocket", "WallVent", "WallNotice" }, at = { WallClock = 8.4, WallPhone = 5, WallNotice = 5.6, WallSocket = 1.5, WallVent = 10 },
	},
	School = {
		mood = "School", high = 14, open = { Wide = 12, Door = 8.5 }, names = true,
		wall = { art = "PlaceSurfaceSchoolWall", wide = 14, color = "F3E3BC" }, floor = { art = "PlaceSurfaceSchoolFloor", wide = 16, high = 16, color = "D8B98C" }, ceiling = { art = "OfficeSurfaceTiles", wide = 16, color = "CFC8B4" },
		edge = "C9B98F", trim = "7A3B2E", glow = "FFE7B0", lamp = Vector3.new(9, 0.2, 2.4), exit = "HOME TIME", map = "FIND YOUR CLASS",
		hang = { "SchoolClock", "PaperStars", "PaperStars", "FireAlarm", "CoatHooks", "HallPoster", "SchoolBell" }, at = { SchoolClock = 9, PaperStars = 6.4, FireAlarm = 5, CoatHooks = 5, HallPoster = 5.4, SchoolBell = 9.6 },
	},
	Hospital = {
		mood = "Hospital", high = 13, open = { Wide = 12, Door = 8.5 }, names = true,
		wall = { art = "PlaceSurfaceHospitalWall", wide = 13, color = "DDEDEA" }, floor = { art = "PlaceSurfaceHospitalFloor", wide = 20, high = 20, color = "B9CFCC" }, ceiling = { art = "OfficeSurfaceTiles", wide = 16, color = "C5D0CF" },
		edge = "B4C8C5", trim = "3E8F8B", glow = "E2FFF8", lamp = Vector3.new(8, 0.2, 4), exit = "DISCHARGE", map = "YOU ARE A PATIENT",
		hang = { "EyeChart", "GloveBoxes", "WallMonitor", "SoapBox", "ClinicPoster", "WallMonitor" }, at = { EyeChart = 5.6, GloveBoxes = 5, WallMonitor = 6.4, SoapBox = 4.4, ClinicPoster = 5.6 },
	},
	Prison = {
		mood = "Prison", high = 15, open = { Wide = 12, Door = 8.5 }, names = true, puddles = 0.2,
		wall = { art = "PlaceSurfacePrisonWall", wide = 15, color = "A9AFAE" }, floor = { art = "ShopSurfaceConcrete", wide = 24, high = 24, color = "7E8482" }, ceiling = { art = "ShopSurfaceConcrete", wide = 24, high = 24, color = "6E7473" },
		edge = "8A9190", trim = "D07A2C", glow = "FFF1CF", lamp = Vector3.new(6, 0.3, 2), exit = "PAROLE", map = "NO WAY OUT",
		hang = { "SirenLight", "WallCamera", "TallyMarks", "TallyMarks", "RulesBoard", "HeightChart" }, at = { SirenLight = 10.4, WallCamera = 10.6, TallyMarks = 5, RulesBoard = 6, HeightChart = 4.2 },
	},
	Mansion = {
		mood = "Mansion", high = 17, open = { Wide = 13, Door = 9 }, names = true,
		wall = { art = "PlaceSurfaceMansionWall", wide = 17, color = "8E4A58" }, floor = { art = "PlaceSurfaceMansionFloor", wide = 18, high = 18, color = "9C6A42" }, ceiling = { art = "PlaceSurfaceMansionCeiling", wide = 20, high = 20, color = "6F5546" },
		edge = "5A3420", trim = "4A2B1B", glow = "FFC67A", lamp = Vector3.new(4, 0.5, 4), exit = "FRONT DOOR", map = "FAMILY SEAT",
		hang = { "Portrait", "Portrait", "OvalMirror", "WallCandle", "WallCandle", "Antlers", "Tapestry" }, at = { Portrait = 7, OvalMirror = 6.6, WallCandle = 6.4, Antlers = 9.6, Tapestry = 7 },
	},
	Station = {
		mood = "Station", high = 13, space = 28, open = { Wide = 12, Door = 8.5 }, names = true,
		wall = { art = "PlaceSurfaceStationWall", wide = 13, color = "BFC9D6" }, floor = { art = "PlaceSurfaceStationFloor", wide = 10, high = 10, color = "7F8DA0" }, ceiling = { art = "PlaceSurfaceStationFloor", wide = 10, high = 10, color = "59657A" },
		edge = "8E9AAA", trim = "E08A34", glow = "D6ECFF", lamp = Vector3.new(10, 0.2, 1.4), exit = "AIRLOCK", map = "DECK PLAN",
		hang = { "StationScreen", "StationVent", "StationSign", "StationPort", "StationPort", "StationKit" }, at = { StationScreen = 6.2, StationVent = 9.6, StationSign = 6, StationPort = 6.6, StationKit = 5 },
	},
	Forest = {
		mood = "Forest", high = 15, open = { Wide = 12, Door = 8.5 }, names = true, puddles = 0.3, tops = { "TreeTop", "TreeTop", "PineTop" },
		wall = { art = "PlaceSurfaceForestWall", wide = 15, color = "3E6B3B" }, floor = { art = "PlaceSurfaceForestFloor", wide = 32, high = 32, color = "5C8A41" }, ceiling = { art = "", wide = 16, color = "10202A" },
		edge = "2B4A38", trim = "5A3F2C", glow = "FFD58A", lamp = Vector3.new(1.1, 1.1, 1.1), exit = "CAR PARK", map = "YOU ARE LOST",
		hang = { "NestBox", "ShelfFungus", "TreeCarving", "TrailSign", "NightEyes", "NightEyes", "HangingVines" }, at = { NestBox = 7, ShelfFungus = 4.4, TreeCarving = 5.4, TrailSign = 5.6, NightEyes = 7.4, HangingVines = 9 },
	},
	Beach = {
		mood = "Beach", high = 15, open = { Wide = 12, Door = 8.5 }, names = true, puddles = 0.3, tops = { "PalmTop", "PalmTop", "DuneTop" },
		wall = { art = "PlaceSurfaceBeachWall", wide = 15, color = "D9A066" }, floor = { art = "PlaceSurfaceBeachFloor", wide = 28, high = 28, color = "E2C184" }, ceiling = { art = "", wide = 16, color = "1B2440" },
		edge = "8A5C42", trim = "17A398", glow = "FFD08A", lamp = Vector3.new(1.1, 1.1, 1.1), exit = "BOARDWALK", map = "WISH YOU WERE HERE",
		hang = { "LifeRing", "FishNet", "Snorkels", "WoodenFish", "AnchorSign", "StringLights" }, at = { LifeRing = 6, FishNet = 8, Snorkels = 5.4, WoodenFish = 7, AnchorSign = 6.4, StringLights = 9.6 },
	},
	Museum = {
		mood = "Museum", high = 17, open = { Wide = 13, Door = 9 }, names = true,
		stone = "D8CDBC", matt = true,
		wall = { art = "PlaceSurfaceMuseumStone", wide = 17, color = "B9AC9A" }, floor = { art = "PlaceSurfaceMuseumFloor", wide = 16, high = 16, color = "C9BFAE" }, ceiling = { art = "PlaceSurfaceMansionCeiling", wide = 20, high = 20, color = "8C8474" },
		edge = "C8BCA4", trim = "B08D45", glow = "FFE2B0", lamp = Vector3.new(3, 0.5, 3), brass = true, full = 0.9, exit = "GIFT SHOP", map = "PLEASE DO NOT TOUCH",
		hang = { "PaintingLarge", "BrassWallLamp", "PaintingSmall", "BrassWallLamp", "PaintingLarge" }, at = { PaintingLarge = 5.6, PaintingSmall = 6, BrassWallLamp = 8.4 },
	},
	Hotel = {
		mood = "Hotel", high = 17, open = { Wide = 13, Door = 9 }, names = true,
		stone = "6E3F28", matt = true,
		wall = { art = "PlaceSurfaceHotelWall", wide = 17, color = "24605A" }, floor = { art = "PlaceSurfaceMuseumFloor", wide = 16, high = 16, color = "D9CFC0" }, ceiling = { art = "PlaceSurfaceHotelCeiling", wide = 20, high = 20, color = "8A6A4A" },
		edge = "6E3F28", trim = "B68A47", glow = "FFCF92", lamp = Vector3.new(3, 0.5, 3), brass = true, full = 0.8, exit = "CHECK OUT", map = "PLEASE PAY AT THE DESK",
		hang = { "PaintingLarge", "FabricLamp", "PaintingSmall", "FabricLamp", "PaintingLarge" }, at = { PaintingLarge = 5.6, PaintingSmall = 6, FabricLamp = 5.9 },
	},
	Airport = {
		mood = "Airport", high = 17, open = { Wide = 13, Door = 9 }, names = true,
		stone = "8E887E", matt = true, hung = 4.5,
		rugs = { Gate = LOUNGE, Waiting = LOUNGE, Meeting = LOUNGE, Kitchen = CAFE, Cubicles = CAFE, Copy = CAFE },
		wall = { art = "PlaceSurfaceAirportWall", wide = 17, color = "8F887C", older = { art = "PlaceSurfacePrisonWall", wide = 15, color = "8F887C" } }, floor = { art = "PlaceSurfaceAirportFloor", wide = 16, high = 16, color = "A39A8C", older = { art = "PlaceSurfaceMuseumFloor", wide = 16, high = 16, color = "A39A8C" } }, ceiling = { art = "PlaceSurfaceAirportCeiling", wide = 20, high = 20, color = "55545A", older = { art = "ShopSurfaceConcrete", wide = 24, high = 24, color = "55545A" } },
		edge = "857F76", trim = "3A3F45", glow = "FFC98A", lamp = Vector3.new(1.7, 0.6, 1.7), full = 0.8, exit = "ARRIVALS", map = "ALL FLIGHTS LATE",
		hang = { "WallClock", "WallNotice", "WallClock", "WallNotice" }, at = { WallClock = 9, WallNotice = 6 },
	},
	-- Cream and turquoise tiles of 1974, warm lamps. Upstairs is as high as the slides begin, see Pool.Slide.top.
	Pool = {
		mood = "Pool", high = 17, open = { Wide = 13, Door = 9 }, names = true, puddles = 0.5,
		stone = "D9D2BE", matt = true,
		wall = { art = "PlaceSurfacePoolWall", wide = 17, color = "8FBDB4", older = { art = "PlaceSurfaceHospitalWall", wide = 15, color = "B9D2C6" } }, floor = { art = "PlaceSurfacePoolFloor", wide = 16, high = 16, color = "CFC9B4", older = { art = "PlaceSurfaceHospitalFloor", wide = 16, high = 16, color = "CFC9B4" } }, ceiling = { art = "PlaceSurfacePoolCeiling", wide = 20, high = 20, color = "8C9A94", older = { art = "PlaceSurfaceMansionCeiling", wide = 20, high = 20, color = "8C9A94" } },
		edge = "D9D2BE", trim = "6FA697", glow = "FFD9A0", lamp = Vector3.new(2, 2, 2), hung = 2, round = true, off = "8C8672", full = 0.85, exit = "DRY LAND", map = "NO RUNNING",
		hang = { "LifeRing", "WallClock", "LifeRing", "WallNotice" }, at = { LifeRing = 6, WallClock = 9, WallNotice = 6 },
	},
	-- White above, mahogany and teal inside, warm lamps in brass. The sun deck has no ceiling, see ShipHall.
	Cruise = {
		mood = "Cruise", high = 17, open = { Wide = 13, Door = 9 }, names = true, puddles = 0.15,
		stone = "6B3A26", matt = true,
		wall = { art = "PlaceSurfaceCruiseWall", wide = 17, color = "2E6E73", older = { art = "PlaceSurfaceHotelWall", wide = 17, color = "2E6E73" } }, floor = { art = "PlaceSurfaceCruiseFloor", wide = 18, high = 18, color = "A8703F", older = { art = "PlaceSurfaceMansionFloor", wide = 18, high = 18, color = "A8703F" } }, ceiling = { art = "PlaceSurfaceCruiseCeiling", wide = 20, high = 20, color = "D8CDB4", older = { art = "PlaceSurfaceHotelCeiling", wide = 20, high = 20, color = "D8CDB4" } },
		edge = "E9E2D0", trim = "C99B3A", glow = "FFCF92", bulb = "E0B080", lamp = Vector3.new(2, 2, 2), hung = 2, round = true, off = "8C8672", full = 1, exit = "GANGWAY", map = "ALL ABOARD, MOSTLY",
		rugs = { Waiting = SALON, Office = SALON, Archive = SALON },
		below = { -- riveted steel under pipes
			wall = { art = "PlaceSurfaceCruiseHull", wide = 17, color = "8E9A8C", older = { art = "PlaceSurfacePrisonWall", wide = 15, color = "6F7F78" } },
			floor = { art = "PlaceSurfaceCruisePlate", wide = 16, high = 16, color = "5C6664", older = { art = "ShopSurfaceConcrete", wide = 24, high = 24, color = "5E6864" } },
			ceiling = { art = "PlaceSurfaceCruiseBeams", wide = 20, high = 20, color = "6F7A74", older = { art = "PlaceSurfaceHotelCeiling", wide = 20, high = 20, color = "8A949C" } },
		},
		above = { wall = { art = "PlaceSurfaceStationWall", wide = 13, high = 17, color = "F4F1E8" }, floor = { art = "PlaceSurfaceMansionFloor", wide = 18, high = 18, color = "D2A66E" } },
		hang = { "BrassWallLamp", "PaintingSmall", "BrassWallLamp", "LifeRing", "BrassWallLamp", "PaintingLarge", "WallClock" }, at = { BrassWallLamp = 9.6, LifeRing = 9, PaintingSmall = 9.4, PaintingLarge = 9.2, WallClock = 10 }, -- over the panels
	},
	Circus = {
		mood = "Circus", high = 15, open = { Wide = 12, Door = 8.5 }, names = true, puddles = 0.2, tops = { "BigTop", "FlagTop", "WheelTop" },
		wall = { art = "PlaceSurfaceCircusWall", wide = 15, color = "B8403A" }, floor = { art = "PlaceSurfaceCircusFloor", wide = 24, high = 24, color = "B08A5C" }, ceiling = { art = "", wide = 16, color = "1A1430" },
		edge = "F2E2C0", trim = "FFC933", glow = "FFDE9A", lamp = Vector3.new(1.1, 1.1, 1.1), exit = "THE END", map = "NO REFUNDS",
		hang = { "ShowPoster", "ShowPosterB", "BulbStar", "BulbArrow", "MaskPair", "Pennants" }, at = { ShowPoster = 5.6, ShowPosterB = 5.6, BulbStar = 9, BulbArrow = 8.4, MaskPair = 7, Pennants = 11 },
	},
	Castle = {
		mood = "Castle", high = 15, open = { Wide = 12, Door = 8.5 }, names = true, puddles = 0.5, tops = { "Battlement", "Battlement", "TurretTop" },
		wall = { art = "PlaceSurfaceCastleWall", wide = 15, color = "7D8494" }, floor = { art = "PlaceSurfaceCastleFloor", wide = 20, high = 20, color = "787566" }, ceiling = { art = "", wide = 16, color = "141A2C" },
		edge = "5E6574", trim = "6E442A", glow = "FFB765", lamp = Vector3.new(1.1, 1.1, 1.1), exit = "DRAWBRIDGE", map = "HERE BE HEAD OFFICE",
		hang = { "WallTorch", "WallTorch", "KnightShield", "RoyalBanner", "ArrowSlit", "ChainHook" }, at = { WallTorch = 7, KnightShield = 7.4, RoyalBanner = 8, ArrowSlit = 8.4, ChainHook = 6 },
	},
	-- High enough for the biggest hunter that comes inside and for a jump without gravity. The lamps hang down from the rock.
	Cavern = {
		mood = "Cavern", high = 16, space = 29, open = { Wide = 14, Door = 8.5 }, names = true, puddles = 0.6, wobble = true, rock = true,
		wall = { art = "PlaceSurfaceCavernWall", wide = 22, high = 22, color = "8A6E58" }, floor = { art = "PlaceSurfaceCavernFloor", wide = 26, high = 26, color = "6E5646" }, ceiling = { art = "ShopSurfaceConcrete", wide = 30, high = 30, color = "5B4F49" },
		edge = "8A6E58", trim = "5A4334", glow = "CC7430", lamp = Vector3.new(1.3, 1.6, 1.3), exit = "DAYLIGHT", map = "MIND YOUR HEAD",
		hang = { "CaveLantern", "CaveLantern", "RockLedge", "HangingRoots", "CaveMapBoard", "BatRow" }, at = { CaveLantern = 7.4, RockLedge = 8, HangingRoots = 11, CaveMapBoard = 6, BatRow = 12 },
	},
} :: { [string]: Style }

return Styles
