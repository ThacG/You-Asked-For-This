--!strict
-- Every piece of furniture in the themed places: how big it is in studs, how it breaks and what it is made of. The server plans with the
-- sizes, Smash with the class, and clients with the material. The older places have their own lists in Layout, Maze and Smash.
local DeepPieces = require(script.Parent.DeepPieces)
local OpenPieces = require(script.Parent.OpenPieces)
local ShipPieces = require(script.Parent.ShipPieces)

local Furniture = {}

export type Class = "Light" | "Firm" | "Tall" | "Fixed"
export type Made = "Metal" | "Wood" | "Glass" | "Cloth" | "Paper" | "Food" | "Stone" | "Plant"
export type Row = { w: number, d: number, h: number, class: Class, made: Made, color: string, solids: { { number } }?, block: { number }?, square: boolean?, floor: { number }?, moving: { { any } }?, stand: boolean?, shown: number?, built: boolean? } -- built: only a place in the plan, somebody else builds it. shown: how many of the solids a camera may stop at, the ones after it only carry people. floor: the numbers of the solids somebody walks on, they stay when the rest breaks. stand: the stand-in of a tall hall is drawn from its solids. The four before it only in the open places: what stops people, one box for the planner if they can walk in, only quarter turns, and parts that clients turn

local function row(w: number, d: number, h: number, class: Class, made: Made, color: string): Row
	return { w = w, d = d, h = h, class = class, made = made, color = color }
end

Furniture.List = {
	Pillar = row(4, 4, 12, "Fixed", "Metal", "B8B4A8"),
	-- Special finds with a model of their own, in every kind of place. See Finds.
	FindCrystalBall = row(8, 6, 9, "Firm", "Wood", "6A3FA0"),
	FindLaundryChute = row(5, 3, 7.5, "Fixed", "Metal", "B8C4C8"),
	FindSpoonTunnel = row(5, 3, 7, "Fixed", "Stone", "8A8580"),
	FindActualExit = row(6, 2, 8, "Fixed", "Metal", "5E8C6A"),
	FindSecretStair = row(7, 4, 8, "Fixed", "Stone", "7E8590"),
	FindStarRadar = row(8, 5, 8, "Firm", "Metal", "3E5A8C"),
	FindTeaLeaves = row(5, 5, 4, "Light", "Wood", "8A4B32"),
	FindQuietRoom = row(5, 5, 8, "Fixed", "Stone", "B9B4A8"),
	FindLionLullaby = row(6, 5, 4.05, "Firm", "Wood", "D9A24A"),
	FindOfficeParty = row(9, 5, 5, "Firm", "Wood", "C98F5A"),
	FindCavernHoard = row(12, 8, 6, "Firm", "Wood", "D9A238"),
	-- The layer cake of Candyland, a find. As big as a house.
	CandyCake = row(20, 20, 18, "Fixed", "Food", "E88FB0"),
	-- The deep basin of the swimming pool. Only its place in the plan, PoolHall builds it.
	PoolBasin = row(70, 50, 0.1, "Fixed", "Stone", "7FC7C0"),
	-- School
	SchoolLockers = row(18, 4, 7.5, "Tall", "Metal", "3E8FA8"), SchoolLocker = row(5, 3, 7.5, "Tall", "Metal", "E0A63A"),
	PupilDesk = row(4, 5, 3, "Light", "Wood", "D9A55C"), TeacherDesk = row(9, 5, 3.4, "Firm", "Wood", "A8693A"), ChalkBoard = row(10, 1.5, 7, "Tall", "Wood", "2F6B4A"),
	LabTable = row(14, 6, 3.6, "Firm", "Wood", "4C5560"), BookShelf = row(14, 4, 7.5, "Tall", "Paper", "9C6237"), CanteenTable = row(14, 6, 3.2, "Firm", "Wood", "DE6B48"),
	CanteenCounter = row(14, 4, 4, "Firm", "Metal", "AEB8BC"), BallCart = row(5, 5, 4, "Light", "Metal", "E07B39"), SchoolChair = row(3, 3, 3.6, "Light", "Metal", "D94F3D"),
	Globe = row(3, 3, 5, "Light", "Wood", "3C7FC0"), TrophyCase = row(5, 4, 7, "Tall", "Glass", "C79A3C"), Skeleton = row(3, 3, 6.5, "Light", "Wood", "EDE6D0"),
	-- Hospital
	WardBed = row(5, 9, 4.5, "Firm", "Cloth", "E8EEF0"), WardCurtain = row(10, 1.5, 8, "Tall", "Cloth", "6FB9B4"), ClinicDesk = row(9, 5, 3.8, "Firm", "Wood", "C9D6D8"),
	WaitingBench = row(9, 3, 3.5, "Firm", "Metal", "3F93A6"), MedCabinet = row(5, 3, 7.5, "Tall", "Glass", "DDE6E6"), MedShelf = row(18, 4, 7.5, "Tall", "Paper", "C4D0D2"),
	Scanner = row(14, 8, 9, "Firm", "Metal", "E4EAEA"), SurgeryTable = row(5, 8, 4, "Firm", "Metal", "7FA9A8"), SurgeryLamp = row(4, 4, 8, "Tall", "Metal", "DDE3E0"),
	DripStand = row(2.5, 2.5, 6.5, "Light", "Metal", "B9C6CA"), Wheelchair = row(3, 3.5, 3.8, "Light", "Metal", "44606C"), InstrumentCart = row(5, 3, 3.8, "Light", "Metal", "B4C2C4"),
	ClinicCounter = row(14, 4, 4, "Firm", "Wood", "8FC3BC"), PlantCast = row(3, 3, 5, "Light", "Wood", "5E9A5A"),
	Loft = row(16, 11, 17.2, "Fixed", "Metal", "7C8796"), LoftStairs = row(12, 6, 8.2, "Fixed", "Metal", "8A93A0"), -- the staff loft of the supermarket, see Shop/Decks
	-- Prison
	BunkBed = row(5, 9, 6.5, "Tall", "Metal", "6B7378"), CellToilet = row(3, 3.5, 4, "Firm", "Metal", "A9B0B2"), GuardDesk = row(9, 5, 4, "Firm", "Wood", "5E5648"),
	PrisonLockers = row(18, 4, 7.5, "Tall", "Metal", "55626B"), PrisonLocker = row(5, 3, 7.5, "Tall", "Metal", "55626B"), MessTable = row(14, 6, 3.2, "Firm", "Metal", "8C9598"),
	MessCounter = row(14, 4, 4, "Firm", "Metal", "7D868A"), WeightBench = row(6, 5, 4.5, "Firm", "Metal", "3C4246"), LaundryMachine = row(5, 4, 5, "Firm", "Metal", "C5CBCB"),
	LaundryCart = row(5, 4, 4, "Light", "Cloth", "D98A3D"), Barrier = row(10, 1.5, 6.5, "Tall", "Metal", "D9A93A"), WarehouseCrates = row(5, 5, 6, "Light", "Wood", "8A6B45"),
	VisitBooth = row(10, 4, 7, "Tall", "Glass", "6E7F84"), StoolBolted = row(2.5, 2.5, 2.6, "Light", "Metal", "7C8487"), SearchLight = row(4, 4, 7, "Tall", "Metal", "4B5257"),
	-- Mansion
	VelvetSofa = row(9, 4, 4.2, "Firm", "Cloth", "7A2436"), Armchair = row(4, 4, 4.8, "Light", "Cloth", "2F5D50"), LongTable = row(14, 6, 3.4, "Firm", "Wood", "5A3420"),
	GreatBookcase = row(18, 4, 9, "Tall", "Paper", "4A2B1B"), Bookcase = row(5, 3, 8.5, "Tall", "Paper", "4A2B1B"), Fireplace = row(10, 3.5, 8, "Tall", "Wood", "6E6A64"),
	Grandfather = row(3, 3, 9.5, "Tall", "Wood", "5B3419"), Armour = row(3, 3, 7.5, "Tall", "Metal", "9AA2A8"), PianoGrand = row(9, 8, 5, "Firm", "Wood", "1F1B1D"),
	FourPoster = row(8, 10, 8.5, "Tall", "Cloth", "5C1F33"), Coffer = row(5, 4, 4, "Light", "Wood", "8A5A2B"),
	FernStand = row(3, 3, 5.5, "Light", "Wood", "4D7A44"), CandleStand = row(2.5, 2.5, 6.5, "Light", "Metal", "C99B3A"), SideTable = row(6, 3, 3.6, "Light", "Wood", "6B4226"),
	FoldingScreen = row(10, 1.5, 7.5, "Tall", "Cloth", "A8763E"),
	-- Space station
	StationConsole = row(9, 5, 4.5, "Firm", "Glass", "4C6C8C"), CryoPod = row(5, 5, 8, "Tall", "Glass", "8FD0E0"), CargoCrate = row(5, 5, 5, "Light", "Metal", "D88A34"),
	PlantRack = row(14, 4, 7.5, "Tall", "Glass", "6FA860"), PipeBank = row(18, 4, 7.5, "Tall", "Metal", "8793A0"), LabTank = row(4, 4, 8, "Tall", "Glass", "6FC7B8"),
	HoloTable = row(8, 8, 3.5, "Firm", "Glass", "3E5A8C"), Reactor = row(8, 8, 10, "Fixed", "Metal", "C8D2DC"), StationStool = row(2.5, 2.5, 2.6, "Light", "Metal", "C9D3DB"),
	SuitLocker = row(5, 3, 7.5, "Tall", "Metal", "E6E9EC"), GalleyUnit = row(14, 4, 4, "Firm", "Metal", "C2CCD4"), SleepPod = row(5, 9, 6.5, "Tall", "Metal", "DDE3E8"),
	-- Forest
	CampFire = row(5, 5, 2, "Fixed", "Wood", "6A4732"), OldTree = row(5, 5, 12, "Fixed", "Wood", "6A4732"), BirchTree = row(3, 3, 12, "Fixed", "Wood", "E6E3DB"), MossBoulder = row(7, 6, 5, "Fixed", "Metal", "8B93A3"),
	TreeStump = row(3.5, 3.5, 3, "Firm", "Wood", "8A5C42"), FallenLog = row(14, 4, 3.8, "Firm", "Wood", "6A4732"), CampTent = row(10, 8, 7, "Firm", "Cloth", "F5772A"), CampTentB = row(10, 8, 7, "Firm", "Cloth", "17A398"),
	PicnicTable = row(9, 6, 3.6, "Firm", "Wood", "D09A60"), CampChair = row(3, 3, 3.6, "Light", "Cloth", "22A05A"), CoolBox = row(4, 3, 2.6, "Light", "Metal", "2F7FF2"), MushroomRing = row(4, 4, 3.2, "Light", "Paper", "E03A30"),
	BerryBush = row(4, 4, 4, "Light", "Paper", "35884D"), WildHedge = row(9, 4, 5, "Firm", "Paper", "23714F"), LogPile = row(9, 4, 4, "Firm", "Wood", "6E442A"), WoodShed = row(14, 4, 7.5, "Tall", "Wood", "A66B3D"),
	BeeHives = row(5, 4, 4, "Light", "Wood", "FFC933"), OutHouse = row(5, 5, 8.5, "Tall", "Wood", "A66B3D"), TrailCanoe = row(14, 4, 4, "Firm", "Wood", "E03A30"), TrailPost = row(3, 3, 7, "Light", "Wood", "D09A60"),
	LanternPost = row(2.5, 2.5, 7, "Light", "Wood", "6E442A"),
	-- Beach
	SurfRack = row(10, 3, 8, "Fixed", "Wood", "D09A60"), LifeguardTower = row(8, 8, 11.5, "Fixed", "Wood", "E03A30"), PalmTree = row(4, 4, 13, "Fixed", "Wood", "A66B3D"), BeachRock = row(7, 6, 5, "Fixed", "Metal", "8B93A3"),
	DeckChair = row(4, 6, 3.6, "Light", "Cloth", "2F7FF2"), Parasol = row(5, 5, 8.2, "Tall", "Cloth", "E03A30"), SandCastle = row(6, 6, 4.8, "Light", "Paper", "E2C184"), BeachHut = row(10, 6, 9.5, "Tall", "Wood", "17A398"),
	IceCreamCart = row(6, 4, 7, "Firm", "Metal", "FF8FB8"), RowBoat = row(14, 5, 4, "Firm", "Wood", "2F7FF2"), TikiBar = row(14, 5, 9, "Tall", "Wood", "D09A60"), BarStool = row(2.6, 2.6, 3, "Light", "Wood", "A66B3D"),
	BeachBall = row(3, 3, 3, "Light", "Cloth", "FFC933"), VolleyNet = row(14, 1.6, 7.5, "Tall", "Cloth", "F4EFE2"), CrabPots = row(5, 4, 4.4, "Light", "Wood", "A66B3D"), TikiTorch = row(2.2, 2.2, 7, "Light", "Wood", "6E442A"),
	PirateBarrels = row(6, 4, 5.4, "Light", "Wood", "8A5C42"), BeachShower = row(3.4, 3.4, 9, "Tall", "Metal", "17A398"), ShellPile = row(4, 4, 2.6, "Light", "Glass", "FFD9C7"),
	-- Museum
	GlassCase = row(5, 5, 6.8, "Tall", "Glass", "BFE3EE"), LongCase = row(10, 4, 5, "Firm", "Glass", "BFE3EE"), DinoBones = row(14, 7, 10.5, "Tall", "Wood", "EADFC4"), BustPlinth = row(3.2, 3.2, 7, "Light", "Metal", "DDD6C8"),
	VelvetRope = row(8, 1.6, 3.4, "Light", "Metal", "C99B3A"), MuseumBench = row(8, 3, 2.6, "Firm", "Cloth", "7A2436"), Sarcophagus = row(5, 9, 4.6, "Firm", "Wood", "E0A63A"), TotemPole = row(4, 4, 11.5, "Tall", "Wood", "E03A30"),
	VaseStand = row(3, 3, 6, "Light", "Glass", "2F6FE0"), PictureWall = row(14, 3, 8.8, "Tall", "Cloth", "7A2436"), MammothModel = row(12, 7, 9, "Firm", "Cloth", "8A5A3A"), MeteorStand = row(5, 5, 5.6, "Firm", "Metal", "59606E"),
	TicketDesk = row(9, 5, 4.8, "Firm", "Wood", "5A3420"), GiftShelf = row(14, 4, 7.9, "Tall", "Paper", "17A398"), GreatGlobe = row(6, 6, 8, "Tall", "Wood", "3C7FC0"), InfoStand = row(3, 3, 5, "Light", "Metal", "2F3A4F"),
	ArtCrates = row(6, 5, 6, "Light", "Wood", "B98A55"), RocketModel = row(5, 5, 11, "Tall", "Metal", "E8EEF0"), StoneIdol = row(6, 6, 9.5, "Fixed", "Metal", "8B93A3"),
	-- Circus
	CircusCannon = row(6, 9, 6.4, "Fixed", "Metal", "E03A30"), TightropePole = row(4, 4, 14, "Fixed", "Wood", "E03A30"), RingBlock = row(8, 2.6, 2.4, "Firm", "Wood", "E03A30"), HighStriker = row(4, 4, 12.5, "Tall", "Wood", "FFC933"),
	PopcornCart = row(6, 4, 7.4, "Firm", "Glass", "E03A30"), BalloonStand = row(4, 4, 9.5, "Light", "Cloth", "2F7FF2"), LionCage = row(9, 6, 8, "Tall", "Metal", "FFC933"), ElephantStool = row(4, 4, 3, "Light", "Wood", "2F7FF2"),
	FireHoop = row(7, 2.4, 8, "Tall", "Metal", "FFC933"), TicketBooth = row(6, 5, 9.5, "Tall", "Wood", "E03A30"), Bleachers = row(14, 6, 7.2, "Firm", "Wood", "D09A60"), CarouselHorse = row(3.4, 6, 7, "Light", "Wood", "FF8FB8"),
	PropTrunk = row(5, 4, 4.4, "Light", "Wood", "7A4BC0"), ClownCar = row(6, 9, 5.6, "Firm", "Metal", "17A398"), BallPyramid = row(5, 5, 4.4, "Light", "Cloth", "E03A30"), CandyCart = row(6, 4, 6.8, "Firm", "Cloth", "FF8FB8"),
	RingLight = row(4, 4, 7.6, "Tall", "Metal", "55616F"), FunMirror = row(5, 2.2, 8.2, "Tall", "Glass", "C9B8FF"), GameStall = row(12, 5, 9.4, "Tall", "Cloth", "E03A30"),
	-- Castle
	Catapult = row(7, 10, 8, "Fixed", "Wood", "A66B3D"), StoneWell = row(6, 6, 8.6, "Fixed", "Metal", "8B93A3"), KingStatue = row(6, 6, 12.5, "Fixed", "Metal", "8B93A3"), HayCart = row(9, 6, 7.6, "Firm", "Wood", "E2C184"),
	TrainingDummy = row(3.4, 3, 6.6, "Light", "Cloth", "D09A60"), WeaponRack = row(9, 3, 7, "Tall", "Wood", "6E442A"), ArcheryTarget = row(5, 3.4, 6.2, "Light", "Wood", "E03A30"), BarrelStack = row(6, 4, 5.4, "Light", "Wood", "8A5C42"),
	MarketStall = row(10, 5, 9, "Tall", "Cloth", "7A4BC0"), SmithForge = row(9, 5, 8.4, "Tall", "Metal", "59606E"), FeastTable = row(14, 6, 5, "Firm", "Wood", "8A5C42"), ThroneSeat = row(5, 5, 9.6, "Tall", "Wood", "FFC933"),
	BannerStand = row(3, 3, 9.6, "Light", "Cloth", "E03A30"), IronBrazier = row(3, 3, 5.6, "Light", "Metal", "2A313B"), Mantlet = row(8, 3, 6.8, "Tall", "Wood", "A66B3D"), HayBale = row(5, 4, 3.8, "Light", "Paper", "E2C184"),
	Stocks = row(7, 3, 6, "Firm", "Wood", "8A5C42"), SupplySacks = row(6, 4, 4, "Light", "Cloth", "D9B98A"), CannonBalls = row(4, 4, 3.2, "Light", "Metal", "2A313B"),
} :: { [string]: Row }

for _, list in { DeepPieces, ShipPieces, OpenPieces } do -- a piece that has its model wins
	for kind, one in list do
		Furniture.List[kind] = one
	end
end

-- Pieces that give light: colour, how far, how bright, and in open places how high and how far in front. It goes out when they break.
Furniture.Glows = {
	TikiFlame = { "FF993B", 10, 0.8 }, Lighthouse = { "FFE9BC", 22, 1.1 }, CampfireRing = { "FFA85C", 18, 1.4 },
	LeanTo = { "FFC56B", 12, 0.7 }, OldBus = { "FFD89B", 14, 0.6 }, HollowTree = { "FFA85C", 16, 1 },
	Fireplace = { "FF9A4A", 30, 1.6 }, BigFireplace = { "FF9A4A", 40, 1.6 }, CandleStand = { "FFC26B", 18, 1 }, LongTable = { "FFC26B", 16, 0.8 }, SearchLight = { "FFF0C8", 22, 1.2 }, SurgeryLamp = { "E8FFF8", 20, 1.2 },
	BulbLamp = { "FFC86E", 28, 1.4, 13.4 }, SnackCart = { "FFD58A", 14, 0.8 }, InfoDesk = { "FFE0B0", 16, 0.8 }, PrizeStall = { "FFD58A", 20, 1, 9, 7 }, GrandStall = { "FFD58A", 26, 1.2, 10, 8 },
	OldStreetLamp = { "FFC26E", 26, 1.3, 10.7 }, CallBox = { "FFE0B0", 12, 0.7 }, BusShelter = { "FFE0B0", 16, 0.8 }, PaperKiosk = { "FFD08A", 14, 0.7, 8, 5 }, SubwayStairs = { "FFD08A", 18, 1 }, ClockTower = { "FFDFA0", 40, 1.2, 44, 12 },
	BakeryHouse = { "FFC98A", 20, 0.9, 7, 9 }, BarberHouse = { "FFC98A", 18, 0.8, 7, 9 }, Cinema = { "FFC98A", 36, 1.4, 12, 17 },
	TikiTorch = { "FFA85C", 22, 1.2 }, TikiBar = { "FFC56B", 16, 0.7 }, LongCase = { "DDF4FF", 14, 0.8 }, GlassCase = { "DDF4FF", 12, 0.8 }, RingLight = { "FFF0C8", 26, 1.4 }, PopcornCart = { "FFD58A", 14, 0.8 }, TicketBooth = { "FFD58A", 14, 0.7 },
	GameStall = { "FFE0A0", 16, 0.8 }, IronBrazier = { "FF9A4A", 24, 1.3 }, SmithForge = { "FF7A3A", 20, 1.2 },
	CaveTicketHut = { "FFC98A", 20, 1 }, CaveWorkLamp = { "FFD9A0", 26, 1.4 }, CaveSignpost = { "FFC98A", 14, 0.8 }, MintMushrooms = { "5FFFC4", 16, 1 }, GiantMushroom = { "5FFFC4", 24, 1.3 },
	CrystalCluster = { "B79CFF", 14, 0.9 }, CrystalGiant = { "B79CFF", 24, 1.2 }, LakeWater = { "3FD0D0", 16, 0.6 },
	GraveLantern = { "FFB765", 24, 1.3 }, OfferingStone = { "6FF0C0", 12, 0.9 }, Chapel = { "FFC27A", 30, 1 },
	RailFenceLantern = { "FFB765", 20, 1.1, 5 }, RedBarn = { "FFC27A", 34, 1.1, 12 }, ChickenCoop = { "FFC98A", 14, 0.7, 4, 5 },
	FireBasket = { "FF9A4A", 26, 1.4, 7 }, Keep = { "FFC27A", 36, 1.2, 12 }, GateHouse = { "FF9A4A", 30, 1.2, 12, -11 }, BlacksmithHouse = { "FF7A3A", 24, 1.4, 6, 6 }, StableRow = { "FFC27A", 20, 0.9, 9, 9 }, CastleStall = { "FFC98A", 14, 0.7, 7, 2 },
	LanternPost = { "FFC56B", 12, 0.8 }, MushroomRing = { "7CF5C4", 10, 0.6 },
	DesertTent = { "FFC98A", 20, 1.1 }, MarketStallDesert = { "FFC98A", 18, 0.9 }, MarketStallBlue = { "FFC98A", 18, 0.9 }, PlaneFront = { "FFB870", 26, 1.2 }, PlaneTail = { "FFB870", 20, 0.9 },
	GemCaseBlue = { "6FC8FF", 14, 1 }, GemCaseRed = { "FF7F8C", 14, 1 }, GemCluster = { "A56BFF", 16, 1.1 }, RocketExhibit = { "FFD9A0", 12, 0.7 }, RingedGlobe = { "9CC4FF", 12, 0.7 }, GoldCoffin = { "FFC56B", 14, 0.8 },
	ShipBridge = { "FFD9A0", 14, 0.8 }, ShowStage = { "FFD08A", 24, 1.2 }, BuffetTable = { "FFD9A0", 14, 0.7 }, ShipEngine = { "FFB060", 18, 0.8 }, ShipGauges = { "FFC98A", 12, 0.8 },
	StationConsole = { "5FD0FF", 14, 0.8 }, HoloTable = { "5FD0FF", 18, 1 }, Reactor = { "6FFFC8", 28, 1.6 }, PlantRack = { "B07CFF", 18, 1 }, CryoPod = { "A8ECFF", 12, 0.7 },
	CircusTent = { "FFD08A", 52, 1.5, 21 }, Carousel = { "FFD08A", 34, 1.4, 14 }, FerrisWheel = { "FFD08A", 40, 1.2, 28, 6 }, MirrorHall = { "C9B2FF", 26, 1.1, 9 }, CircusGate = { "FFD08A", 26, 1.2, 15, 3 }, CanStall = { "FFD08A", 16, 0.9, 7, 3 }, BearStall = { "FFD08A", 16, 0.9, 7, 3 },
	PopcornWagon = { "FFD58A", 14, 0.9, 7, 0 }, CandyFlossCart = { "FFC0D8", 14, 0.8, 7, 0 }, LightPost = { "FFD08A", 22, 1.1, 11 }, CircusLantern = { "FFB765", 20, 1.1, 9 }, StrengthTower = { "FFD08A", 16, 0.9, 12, 3 }, CaravanBlue = { "FFC27A", 16, 0.8, 8, 7 },
	NightTable = { "FFD9A0", 14, 0.8, 5 }, MarbleHearth = { "FF9A4A", 28, 1.4, 3, 3 }, ReceptionLong = { "FFDDA6", 20, 0.9, 7.5 },
	CaneLamp = { "FFC9D8", 26, 1.3, 12 }, GumballMachine = { "FFE0A0", 12, 0.8, 8 }, SweetFactory = { "FFC36A", 40, 1.3, 10, 26 }, CandyCake = { "FFD58A", 30, 1, 20 },
	PolarStation = { "FFC36A", 40, 1.2, 8, 13 }, ParcelCabin = { "FFC98A", 24, 1, 10, 6 }, CampRing = { "FFA85C", 30, 1.6, 3, 0 }, RadioMast = { "FF6A5A", 14, 0.8, 56, 0 },
	LandingLamp = { "FFF0C8", 16, 0.9, 4, 0 }, MoonCrystals = { "9FEBFF", 16, 1 }, FreightRocket = { "FFD9A0", 28, 1, 9, 6 }, BaseDome = { "FFD9A0", 30, 1, 10, 0 },
	WarningLamp = { "FFA040", 14, 0.9, 10, 0 }, CraterDrill = { "FFB060", 40, 1.1, 18, 10 }, ResearchHut = { "FFC98A", 26, 1, 8, 13 },
	BaggageTower = { "FFC98A", 46, 1.2, 24 }, FlapBoard = { "FFD9A0", 26, 1.2, 9, 5 }, SweetsCabinet = { "FFD0B0", 14, 0.8 }, CheckInDesk = { "FFDDA6", 14, 0.7, 7 }, ScannerTunnel = { "8FE6FF", 12, 0.6 }, ControlDesk = { "7FE0D0", 16, 0.9 },
	SeaDome = { "B8F0FF", 28, 1, 10, 17 }, DiverLamp = { "FFE8A0", 18, 1.1, 8 }, DivingBell = { "8FF0CC", 16, 1, 5 },
} :: { [string]: { any } }

-- What stands inside a safe building of the open places: piece, to the side, to the back, turned by. All of it along the walls.
Furniture.Inside = {
	ChapelSmall = { { "CastleBanner", -11, -15.5, 0 }, { "CastleBanner", 11, -15.5, 0 }, { "FireBasket", -10.5, 14, 0 } },
	CastleKitchen = { { "StackedBarrels", -12, -14.5, 0 }, { "SupplySacks", 13, -15, 0 }, { "StackedBarrels", 14, 12, 90 } },
	KeepersShed = { { "KeepersBarrow", -14, -11, 25 }, { "GraveLantern", 15, -15, 0 }, { "StoneUrn", 15, -9, 0 }, { "StoneUrn", 11, -15.5, 0 }, { "LeafHeap", -13, 4, 90 } },
	CaravanRed = { { "StarDrum", -8, -2.4, 0 }, { "JugglingPile", 8, -3, 0 } },
	CaravanGreen = { { "StarDrum", 8, -2.4, 0 }, { "BalloonCrate", -8.6, -3.4, 0 } },
	BaseDome = { { "OxygenTank", -12, -11.5, 0 }, { "StrapCrate", 12, -11.5, 0 }, { "Telescope", -11.5, 8.5, 0 }, { "LandingLamp", 14, 3, 0 }, { "StrapCrate", 11.5, 10.5, 90 } },
	GingerHouse = { { "MarshmallowBench", -11, -15, 0 }, { "SweetJar", 14, -14, 0 }, { "WaferStack", 14, 10, 90 } },
	BigIgloo = { { "FurSledge", -7.5, -4, 0 }, { "ParcelStack", 7, -9, 0 } },
	SeaDome = { { "TreasureCrate", -14, -14, 0 }, { "DiverLamp", 15, -15, 0 }, { "TreasureCrate", 14, 8, 90 } },
	Mausoleum = { { "OfferingStone", 0, -14.5, 0 }, { "StoneUrn", -8, -15, 0 }, { "StoneUrn", 8, -15, 0 }, { "GraveFlowers", -14.5, -3, 90 }, { "GraveFlowers", 14.5, -3, -90 } },
} :: { [string]: { { any } } }

-- The pieces of the tall halls that no other place has, see shared/Halls: width, depth, height. Their stand-ins are drawn from the solids,
-- x, y, z, size. The front of a piece is +Z.
local function stand(kind: string, w: number, d: number, h: number, class: Class, made: Made, color: string, solids: { { number } }?)
	local new = row(w, d, h, class, made, color)
	new.solids, new.stand = solids or { { 0, h / 2, 0, w, h, d } }, true
	Furniture.List[kind] = new
end

for _, kind in { "YardStair", "DeckStair", "ManorStair", "GymStair", "WardStair" } do -- twelve steps up towards the back
	local steps = {}
	for i = 1, 12 do
		local high = 13 - i
		table.insert(steps, { 0, high / 2, -11 + (i - 0.5) * 22 / 12, 9, high, 22 / 12 })
	end
	stand(kind, 9, 22, 12, "Firm", "Metal", "7C8894", steps)
end
stand("CellInside", 13, 9, 12, "Firm", "Stone", "9AA0A6")
stand("HallBay", 13, 9, 12, "Firm", "Metal", "B8BCC0")
stand("SchoolBay", 17, 9, 12, "Firm", "Wood", "B58A5C")
stand("GuardTower", 22, 22, 34, "Firm", "Stone", "8C9598", { { 0, 0.45, 0, 20, 0.9, 20 }, { 0, 9.1, 0, 12, 16.4, 12 }, { 0, 19.65, 0, 20, 4.7, 20 }, { 0, 25.2, 0, 18, 6.4, 18 }, { 0, 29.75, 0, 22, 2.8, 22 } })
stand("ReactorColumn", 18, 18, 44, "Firm", "Metal", "3FBF78", { { 0, 2, 0, 18, 4, 18 }, { 0, 22, 0, 9, 36, 9 }, { 0, 42, 0, 18, 4, 18 } })
stand("PilotDesk", 14, 6, 7, "Firm", "Metal", "55616F")
stand("GreenShelf", 9, 4, 11, "Tall", "Plant", "4F9D5B")
stand("GymStage", 44, 18, 32, "Firm", "Wood", "8A5C42", { { 0, 6, 0, 44, 12, 18 }, { 0, 22, -8, 44, 20, 2 }, { -17.25, 22, -6, 9.5, 20, 2 }, { 17.25, 22, -6, 9.5, 20, 2 }, { 0, 31, -6, 25, 2, 2 }, { 0, 6, 9.6, 26, 12, 1.2 } })
stand("BasketHoop", 8, 8, 16, "Tall", "Metal", "E07B39", { { 0, 8, -3.5, 1, 16, 1 }, { 0, 13.5, -2.7, 8, 5, 0.6 }, { 0, 11, -0.6, 3, 0.4, 3.6 } })
stand("WallBars", 12, 1.5, 14, "Tall", "Wood", "D9A55C")
stand("ClimbRope", 4, 4, 24, "Light", "Cloth", "E8D7A8", { { 0, 12, 0, 0.6, 24, 0.6 } })
stand("VaultingBox", 7, 4, 5, "Firm", "Wood", "C98F5A")
stand("GymMat", 9, 5, 1, "Light", "Cloth", "3E6FC0")
stand("GymLocker", 9, 3, 10, "Tall", "Metal", "3E8FA8")
do -- four rows of seats to climb, the highest at the back
	local rows = {}
	for i = 1, 4 do
		local high = 2.25 * i
		table.insert(rows, { 0, high / 2, 5 - (i - 0.5) * 2.5, 24, high, 2.5 })
	end
	stand("GymBleachers", 24, 10, 9, "Firm", "Wood", "D09A60", rows)
end
stand("RoundReception", 26, 26, 6, "Firm", "Wood", "D9B98A", { { 0, 3, 0, 26, 6, 14 }, { 0, 3, 0, 14, 6, 26 } })
stand("TubeStation", 6, 4, 11, "Firm", "Metal", "77E6B6")
stand("WaitingSofa", 14, 5, 5, "Firm", "Cloth", "77E6B6", { { 0, 1.25, 0, 14, 2.5, 5 }, { 0, 3.5, -2, 14, 3, 1 } })
stand("RoundPlanter", 10, 10, 14, "Tall", "Plant", "4F9D5B", { { 0, 2, 0, 10, 4, 10 }, { 0, 9, 0, 6, 10, 6 } })
stand("WheelBed", 5, 11, 6, "Firm", "Cloth", "E8EEF0", { { 0, 2.5, 0, 5, 1.5, 11 }, { 0, 4, -5, 5, 4, 1 } })
stand("FloorSign", 8, 1, 10, "Light", "Wood", "F3EBC8")

do -- the double staircase of the mansion, see Halls.Grand. Its middle lies 22.85 from the back wall.
	-- the landing, wide in front so that people can turn, and its two wings, where the clock and the bell pull stand
	local steps = { { 0, 3, -2.85, 34, 6, 4 }, { -12, 3, -8.925, 10, 6, 8.15 }, { 12, 3, -8.925, 10, 6, 8.15 } }
	for i = 1, 6 do
		local high, deep, up = 7 - i, 13.85 / 6, 6 + i
		for _, side in { -1, 1 } do -- up from the floor, one on each side, swinging outwards in the middle, see Halls.sway
			table.insert(steps, { side * (10.75 + 2.5 * math.sin(math.pi * (i - 0.5) / 6)), high / 2, -0.85 + (i - 0.5) * deep, 7.5, high, deep })
		end
		table.insert(steps, { 0, up / 2, -4.85 - (i - 0.5) * 8.15 / 6, 14, up, 8.15 / 6 }) -- on up the middle to the gallery
	end
	stand("GrandStair", 34, 26, 14, "Fixed", "Wood", "6B4226", steps) -- Fixed: nothing small that falls on it breaks it
end
stand("BigFireplace", 16, 5, 16, "Firm", "Stone", "8D8378")
stand("ArmourStand", 4, 4, 9, "Tall", "Metal", "9AA2A8")
stand("PipeOrgan", 18, 8, 20, "Firm", "Wood", "5B3419", { { 0, 3, 0, 18, 6, 8 }, { 0, 13, -2, 18, 14, 4 } })

return Furniture
