--!strict
-- Every piece of furniture in the themed places: how big it is in studs, how it breaks and what it is made of. The server plans with the
-- sizes, Smash with the class, and clients with the material. The older places have their own lists in Layout, Maze and Smash.
local Furniture = {}

export type Class = "Light" | "Firm" | "Tall" | "Fixed"
export type Made = "Metal" | "Wood" | "Glass" | "Cloth" | "Paper"
export type Row = { w: number, d: number, h: number, class: Class, made: Made, color: string }

local function row(w: number, d: number, h: number, class: Class, made: Made, color: string): Row
	return { w = w, d = d, h = h, class = class, made = made, color = color }
end

Furniture.List = {
	Pillar = row(4, 4, 12, "Fixed", "Metal", "B8B4A8"),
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
	FourPoster = row(8, 10, 8.5, "Tall", "Cloth", "5C1F33"), Coffer = row(5, 4, 4, "Light", "Wood", "8A5A2B"), WineRack = row(5, 4, 7.5, "Tall", "Glass", "5E3A22"),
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
	-- City
	ParkedCar = row(10, 6, 4.5, "Firm", "Metal", "17A398"), ParkedCarB = row(10, 6, 4.5, "Firm", "Metal", "F5772A"), StreetLamp = row(2.5, 3, 10, "Tall", "Metal", "55616F"), FireHydrant = row(2.5, 2.5, 3.2, "Light", "Metal", "E03A30"),
	NewsStand = row(8, 4, 8, "Tall", "Paper", "14663D"), HotDogCart = row(6, 4, 4.5, "Firm", "Food", "A9B1B8"), BusStop = row(11, 5, 7.2, "Tall", "Glass", "2F7FF2"), MailBox = row(2.6, 2.6, 4.3, "Light", "Paper", "2F7FF2"),
	ParkBench = row(7, 2.4, 3.6, "Firm", "Wood", "D09A60"), TrashCans = row(5, 2.8, 4, "Light", "Metal", "A9B1B8"), TrafficCone = row(1.8, 1.8, 2.7, "Light", "Paper", "F5772A"), PhoneBooth = row(4, 4, 8.9, "Tall", "Glass", "E03A30"),
	StreetTree = row(3.6, 3.6, 9, "Tall", "Wood", "35884D"), CafeTable = row(4.4, 6, 5, "Light", "Wood", "17A398"), RoadBarrier = row(7.6, 2.4, 4.7, "Light", "Wood", "E03A30"), Dumpster = row(8, 4.2, 5, "Firm", "Metal", "14663D"),
	FounderStatue = row(7, 7, 14, "Fixed", "Metal", "CF7A4A"), Scaffold = row(10.4, 4, 9.2, "Tall", "Wood", "FFC933"),
} :: { [string]: Row }

-- Pieces that give light: colour, how far, how bright. It goes out when they break.
Furniture.Glows = {
	Fireplace = { "FF9A4A", 30, 1.6 }, CandleStand = { "FFC26B", 18, 1 }, LongTable = { "FFC26B", 16, 0.8 }, SearchLight = { "FFF0C8", 22, 1.2 }, SurgeryLamp = { "E8FFF8", 20, 1.2 },
	StreetLamp = { "FFD08A", 30, 1.3 }, PhoneBooth = { "FFE7C2", 14, 0.7 }, NewsStand = { "FFD58A", 14, 0.6 }, BusStop = { "FFF0D0", 18, 0.8 },
	LanternPost = { "FFC56B", 22, 1.2 }, MushroomRing = { "7CF5C4", 10, 0.6 },
	StationConsole = { "5FD0FF", 14, 0.8 }, HoloTable = { "5FD0FF", 18, 1 }, Reactor = { "6FFFC8", 28, 1.6 }, PlantRack = { "B07CFF", 18, 1 }, CryoPod = { "A8ECFF", 12, 0.7 },
} :: { [string]: { any } }

return Furniture
