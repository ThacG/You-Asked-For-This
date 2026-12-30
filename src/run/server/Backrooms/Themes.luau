--!strict
-- What the rooms of each place are called, and what stands in them. The floor plan comes from Maze, sizes from Furniture. Pure data:
--   inner    walls inside the room: "Grid", "Corner", "Split", "Stub" or "Blank", see Maze.inner
--   sets     one of these is picked: { kind, u, v, quarter turns, force? }. u runs along the longer side. force: may stand in the walkway
--   sides    one of these stands along every wall without an opening: { kind, along, quarter turns?, away from the wall? }
--   corners  these fill corners that are still free, with this chance
-- A quarter turn of 0 looks along v, or into the room for a side. Whatever does not fit is left out.
-- A room with a hide in it needs nothing here: a piece called SchoolLocker is one, see PlaceService.
local Themes = {}

export type Piece = { any }
export type Room = { name: string, inner: string?, sets: { { Piece } }?, sides: { { Piece } }?, corners: { string }?, chance: number? }
export type Theme = { id: string, rooms: { [string]: Room }, levers: boolean? }

-- The same piece several times along u.
local function rows(kind: string, turn: number, v: number, ...: number): { Piece }
	local list = {}
	for _, u in { ... } do
		table.insert(list, { kind, u, v, turn, true })
	end
	return list
end
local function join(...: { Piece }): { Piece }
	local list = {}
	for _, part in { ... } do
		for _, piece in part do
			table.insert(list, piece)
		end
	end
	return list
end
local function double(kind: string, deep: number, ...: number): { Piece } -- two rows, back to back
	return join(rows(kind, 2, -deep / 2, ...), rows(kind, 0, deep / 2, ...))
end
local COLUMNS = { { "Pillar", -20, -20, 0, true }, { "Pillar", 20, -20, 0, true }, { "Pillar", -20, 20, 0, true }, { "Pillar", 20, 20, 0, true } } :: { Piece }

Themes.List = {
	School = { id = "School", rooms = {
		Entrance = { name = "MAIN ENTRANCE", sets = { { { "Pillar", -20, 2, 0, true }, { "Pillar", 20, 2, 0, true }, { "TeacherDesk", 39, -14, 0 }, { "SchoolChair", 39, -17.6, 0 }, { "TrophyCase", -33, -17, 0 }, { "TrophyCase", -39, -17, 0 } } }, sides = { { { "SchoolLockers", 0 } } }, corners = { "SchoolLocker", "Globe" }, chance = 0.8 },
		Corridor = { name = "HALLWAY", sides = { { { "SchoolLockers", -9.8 }, { "SchoolLocker", 2.6 }, { "SchoolLocker", 8 }, { "TrophyCase", 14 } }, { { "SchoolLocker", -14 }, { "SchoolLockers", 0 }, { "SchoolLocker", 14 } }, { { "SchoolLockers", 9.8 }, { "SchoolLocker", -3 }, { "ChalkBoard", -12 } } } },
		Hall = { name = "LIBRARY", inner = "Corner", sets = { join(double("BookShelf", 4, 0), { { "BookShelf", 0, -32, 0 }, { "BookShelf", 0, 32, 2 }, { "Globe", 9.5, 0, 1 } }), join(double("BookShelf", 4, 0), { { "BookShelf", -32, 0, 1 }, { "BookShelf", 32, 0, 3 }, { "Globe", -9.5, 0, 3 } }) }, sides = { { { "BookShelf", -8 }, { "SchoolLocker", 5 } }, { { "BookShelf", 0 } } }, corners = { "Globe", "SchoolLocker" }, chance = 0.6 },
		Waiting = { name = "GYM", sets = { join(COLUMNS, { { "BallCart", -4, 0, 0 }, { "BallCart", 5, 3, 0 }, { "ChalkBoard", 0, -9, 0 } }) }, sides = { { { "SchoolLocker", -10 }, { "SchoolLocker", -4 }, { "BallCart", 8 } }, { { "SchoolLockers", 0 } } }, corners = { "BallCart", "SchoolLocker" }, chance = 0.7 },
		Office = { name = "CLASSROOMS", inner = "Grid" },
		Cubicles = { name = "CLASSROOM", sets = { join(rows("PupilDesk", 1, -2.2, -14, -7, 0, 7, 14), rows("PupilDesk", 1, 2.2, -14, -7, 0, 7, 14)) }, sides = { { { "ChalkBoard", 0 }, { "Globe", 9 } }, { { "SchoolLockers", 0 } }, { { "BookShelf", -5 }, { "SchoolLocker", 8 } } }, corners = { "SchoolLocker", "Skeleton" }, chance = 0.5 },
		Archive = { name = "LOCKER ROOM", sets = { double("SchoolLockers", 4, -9.1, 9.1) }, corners = { "SchoolLocker" }, chance = 0.8 },
		Meeting = { name = "SCIENCE LAB", sets = { rows("LabTable", 0, 0, -9, 9) }, sides = { { { "ChalkBoard", -4 }, { "Skeleton", 6 } }, { { "TrophyCase", -8 }, { "TrophyCase", 0 }, { "Skeleton", 7 } } }, corners = { "Skeleton", "SchoolLocker" }, chance = 0.7 },
		Kitchen = { name = "CANTEEN", sides = { { { "CanteenCounter", 0 } }, { { "CanteenTable", 0 } } }, corners = { "SchoolChair", "BallCart" }, chance = 0.6 },
		Copy = { name = "STAFF ROOM", sets = { { { "TeacherDesk", 0, 0, 0, true } } }, sides = { { { "BookShelf", 0 } }, { { "SchoolLocker", -6 }, { "TrophyCase", 0 } } }, corners = { "SchoolChair", "SchoolLocker", "Globe" }, chance = 0.8 },
		Payroll = { name = "PRINCIPAL", sets = { { { "TeacherDesk", 0, 1, 0, true }, { "SchoolChair", 0, -3.6, 0, true } } }, sides = { { { "TrophyCase", -6 }, { "TrophyCase", 0 }, { "Globe", 6 } } }, corners = { "TrophyCase", "Globe" }, chance = 0.8 },
		Annex = { name = "DETENTION", inner = "Stub", corners = { "PupilDesk", "SchoolLocker" }, chance = 0.9 },
		Partition = { name = "ART ROOM", inner = "Split", sides = { { { "ChalkBoard", 0 } }, { { "SchoolLocker", -8 }, { "TrophyCase", 0 } } }, corners = { "PupilDesk", "SchoolLocker", "Globe" }, chance = 0.8 },
		Storage = { name = "SPORTS STORE", sides = { { { "BallCart", -7 }, { "BallCart", 0 }, { "BallCart", 7 } } }, corners = { "BallCart" }, chance = 1 },
		Server = { name = "BOILER ROOM", sides = { { { "SchoolLockers", 0 } } }, corners = { "SchoolLocker" }, chance = 1 },
		Access = { name = "JANITOR", inner = "Blank", corners = { "SchoolLocker" }, chance = 0.4 },
	} },
	Hospital = { id = "Hospital", rooms = {
		Entrance = { name = "RECEPTION", sets = { { { "Pillar", -20, 2, 0, true }, { "Pillar", 20, 2, 0, true }, { "ClinicCounter", 40, -13, 0 }, { "SchoolChair", 40, -17.5, 0 }, { "WaitingBench", -34, -17, 0 }, { "WaitingBench", -45, -17, 0 } } }, sides = { { { "WaitingBench", -5 }, { "WaitingBench", 5 } } }, corners = { "PlantCast", "Wheelchair" }, chance = 0.9 },
		Corridor = { name = "CORRIDOR", sides = { { { "MedShelf", -9.8 }, { "DripStand", 2 }, { "Wheelchair", 6 }, { "MedCabinet", 13 } }, { { "WaitingBench", -13 }, { "MedCabinet", -5 }, { "MedCabinet", 1 }, { "WaitingBench", 12 } }, { { "MedShelf", 9.8 }, { "InstrumentCart", -3 }, { "DripStand", -8 }, { "MedCabinet", -14 } } } },
		Hall = { name = "WARD", inner = "Corner", sets = { join(double("MedShelf", 4, 0), { { "WardCurtain", 0, -32, 1 }, { "WardCurtain", 0, 32, 1 }, { "WardBed", -4, -34, 0 }, { "WardBed", 4, 34, 2 } }), join(double("MedShelf", 4, 0), { { "WardCurtain", -32, 0, 0 }, { "WardCurtain", 32, 0, 0 }, { "WardBed", -34, 4, 1 }, { "WardBed", 34, -4, 3 } }) }, sides = { { { "WardBed", -12 }, { "WardCurtain", -7.5, 1 }, { "WardBed", -3 }, { "WardCurtain", 1.5, 1 }, { "WardBed", 6 } } }, corners = { "DripStand", "MedCabinet" }, chance = 0.6 },
		Waiting = { name = "WAITING ROOM", sets = { join(COLUMNS, double("WaitingBench", 3, -5, 5), { { "ClinicCounter", 0, -32, 0 }, { "PlantCast", 0, 32, 2 } }) }, sides = { { { "WaitingBench", -6 }, { "WaitingBench", 6 } }, { { "MedShelf", 0 } } }, corners = { "PlantCast", "MedCabinet" }, chance = 0.7 },
		Office = { name = "CONSULTING", inner = "Grid" },
		Cubicles = { name = "EXAMINATION", sets = { join(rows("WardCurtain", 0, -3.3, -15, 0, 15), rows("ClinicDesk", 0, 0.7, -15, 0, 15)) }, sides = { { { "MedCabinet", -4 }, { "DripStand", 1 }, { "MedCabinet", 6 } }, { { "WardBed", -4 }, { "WardCurtain", 1, 1 }, { "WardBed", 6 } } }, corners = { "Wheelchair", "MedCabinet" }, chance = 0.5 },
		Archive = { name = "PHARMACY", sets = { double("MedShelf", 4, -9.1, 9.1) }, corners = { "MedCabinet", "InstrumentCart" }, chance = 0.7 },
		Meeting = { name = "RADIOLOGY", sets = { { { "Scanner", 0, 0, 0, true }, { "InstrumentCart", 11, 0, 1, true }, { "DripStand", -10, 0, 3, true } } }, sides = { { { "MedShelf", 0 } }, { { "ClinicDesk", 0 } } }, corners = { "MedCabinet", "SurgeryLamp" }, chance = 0.6 },
		Kitchen = { name = "SURGERY", sets = { { { "SurgeryTable", 0, 0, 0, true } } }, sides = { { { "MedCabinet", -3 }, { "MedCabinet", 3 } } }, corners = { "SurgeryLamp", "InstrumentCart", "DripStand" }, chance = 0.9 },
		Copy = { name = "NURSES", sets = { { { "ClinicDesk", 0, 0, 0, true } } }, sides = { { { "MedShelf", 0 } }, { { "MedCabinet", 0 }, { "Wheelchair", 6 } } }, corners = { "MedCabinet", "PlantCast" }, chance = 0.8 },
		Payroll = { name = "DOCTOR", sets = { { { "ClinicDesk", 0, 1, 0, true }, { "SchoolChair", 0, -3.6, 0, true } } }, sides = { { { "WardBed", 0 } } }, corners = { "PlantCast", "MedCabinet" }, chance = 0.8 },
		Annex = { name = "LINEN", inner = "Stub", corners = { "MedCabinet", "Wheelchair", "DripStand" }, chance = 0.9 },
		Partition = { name = "ISOLATION", inner = "Split", sides = { { { "WardBed", -6 }, { "DripStand", -1 }, { "WardBed", 4 } } }, corners = { "MedCabinet", "DripStand" }, chance = 0.6 },
		Storage = { name = "SUPPLIES", sides = { { { "MedShelf", 0 } } }, corners = { "MedCabinet", "InstrumentCart" }, chance = 1 },
		Server = { name = "BLOOD BANK", sides = { { { "MedCabinet", -6 }, { "MedCabinet", 0 }, { "MedCabinet", 6 } } }, corners = { "MedCabinet" }, chance = 1 },
		Access = { name = "COLD ROOM", inner = "Blank", corners = { "MedCabinet" }, chance = 0.4 },
	} },
	Prison = { id = "Prison", levers = true, rooms = {
		Entrance = { name = "INTAKE", sets = { { { "Pillar", -20, 2, 0, true }, { "Pillar", 20, 2, 0, true }, { "GuardDesk", 39, -13, 0 }, { "StoolBolted", 39, -17.5, 0 }, { "PrisonLockers", -38, -17, 0 } } }, sides = { { { "PrisonLockers", 0 } }, { { "Barrier", 0 } } }, corners = { "SearchLight", "PrisonLocker" }, chance = 0.8 },
		Corridor = { name = "CELL ROW", sides = { { { "BunkBed", -13, 1 }, { "CellToilet", -6 }, { "PrisonLocker", -1 }, { "CellToilet", 4 }, { "BunkBed", 11, 1 } }, { { "PrisonLockers", -9.8 }, { "Barrier", 5.5 }, { "PrisonLocker", 14 } }, { { "PrisonLocker", -14 }, { "Barrier", -5.5 }, { "PrisonLockers", 9.8 } } } },
		Hall = { name = "CELL BLOCK", inner = "Corner", sets = { join(double("BunkBed", 9.4, -8.6, -2.9, 2.9, 8.6), { { "CellToilet", 0, -34, 0 }, { "Barrier", 0, 32, 2 } }) }, sides = { { { "BunkBed", -11 }, { "CellToilet", -6 }, { "BunkBed", -1 }, { "CellToilet", 4 }, { "BunkBed", 9 } } }, corners = { "PrisonLocker", "SearchLight" }, chance = 0.6 },
		Waiting = { name = "MESS HALL", sets = { join(COLUMNS, { { "MessTable", 0, -4.5, 0 }, { "MessTable", 0, 4.5, 0 }, { "StoolBolted", -4, -9.6, 0 }, { "StoolBolted", 4, -9.6, 0 }, { "StoolBolted", -4, 9.6, 2 }, { "StoolBolted", 4, 9.6, 2 }, { "MessCounter", 0, -33, 0 } }) }, sides = { { { "PrisonLockers", 0 } }, { { "Barrier", -6 }, { "Barrier", 6 } } }, corners = { "SearchLight", "LaundryCart" }, chance = 0.7 },
		Office = { name = "SOLITARY", inner = "Grid" },
		Cubicles = { name = "VISITORS", sets = { join(rows("VisitBooth", 0, 0, -14, 0, 14), rows("StoolBolted", 0, -3.4, -14, 0, 14), rows("StoolBolted", 2, 3.4, -14, 0, 14)) }, sides = { { { "PrisonLockers", 0 } }, { { "Barrier", 0 } } }, corners = { "PrisonLocker", "SearchLight" }, chance = 0.5 },
		Archive = { name = "LAUNDRY", sets = { double("LaundryMachine", 4, -15, -9.8, -4.6, 4.6, 9.8, 15) }, sides = { { { "PrisonLockers", 0 } } }, corners = { "LaundryCart", "PrisonLocker" }, chance = 0.8 },
		Meeting = { name = "YARD GYM", sets = { rows("WeightBench", 0, 0, -11, 0, 11) }, sides = { { { "Barrier", -6 }, { "PrisonLocker", 3 } } }, corners = { "WarehouseCrates", "PrisonLocker" }, chance = 0.7 },
		Kitchen = { name = "CANTEEN", sides = { { { "MessCounter", 0 } }, { { "MessTable", 0 } } }, corners = { "StoolBolted", "WarehouseCrates" }, chance = 0.7 },
		Copy = { name = "GUARD ROOM", sets = { { { "GuardDesk", 0, 0, 0, true } } }, sides = { { { "PrisonLockers", 0 } }, { { "Barrier", 0 } } }, corners = { "PrisonLocker", "SearchLight" }, chance = 0.8 },
		Payroll = { name = "WARDEN", sets = { { { "GuardDesk", 0, 1, 0, true }, { "StoolBolted", 0, -3.6, 0, true } } }, sides = { { { "PrisonLocker", -3 }, { "PrisonLocker", 3 } } }, corners = { "SearchLight", "PrisonLocker" }, chance = 0.8 },
		Annex = { name = "HOLDING", inner = "Stub", sides = { { { "BunkBed", -5 }, { "CellToilet", 1 } } }, corners = { "CellToilet", "PrisonLocker" }, chance = 0.7 },
		Partition = { name = "CELLS", inner = "Split", sides = { { { "BunkBed", -8 }, { "CellToilet", -3 }, { "BunkBed", 4 } } }, corners = { "CellToilet", "PrisonLocker" }, chance = 0.7 },
		Storage = { name = "EVIDENCE", sides = { { { "WarehouseCrates", -7 }, { "WarehouseCrates", 0 }, { "WarehouseCrates", 7 } } }, corners = { "WarehouseCrates" }, chance = 1 },
		Server = { name = "ARMOURY", sides = { { { "PrisonLockers", 0 } } }, corners = { "PrisonLocker" }, chance = 1 },
		Access = { name = "TUNNEL", inner = "Blank", corners = { "WarehouseCrates" }, chance = 0.4 },
	} },
	Mansion = { id = "Mansion", rooms = {
		Entrance = { name = "FOYER", sets = { { { "Pillar", -20, 2, 0, true }, { "Pillar", 20, 2, 0, true }, { "Armour", 32, -17, 0 }, { "Grandfather", 40, -17, 0 }, { "Armour", 48, -17, 0 }, { "VelvetSofa", -40, -16.5, 0 }, { "FernStand", -32, -17, 0 }, { "FernStand", -48, -17, 0 } } }, sides = { { { "SideTable", -4 }, { "Armour", 3 } } }, corners = { "Armour", "FernStand" }, chance = 0.9 },
		Corridor = { name = "GALLERY", sides = { { { "Armour", -15 }, { "SideTable", -9 }, { "Grandfather", -3 }, { "GreatBookcase", 9.5 } }, { { "GreatBookcase", -9.5 }, { "CandleStand", 2 }, { "Armour", 6 }, { "Bookcase", 13 } }, { { "Bookcase", -14 }, { "Armour", -8 }, { "Fireplace", 0 }, { "Armour", 8 }, { "Bookcase", 14 } } } },
		Hall = { name = "LIBRARY", inner = "Corner", sets = { join(double("GreatBookcase", 4, 0), { { "GreatBookcase", 0, -33, 0 }, { "Armchair", -5, 32, 2 }, { "Armchair", 5, 32, 2 }, { "CandleStand", 0, 32, 2 } }), join(double("GreatBookcase", 4, 0), { { "GreatBookcase", 33, 0, 3 }, { "Armchair", -32, -5, 1 }, { "Armchair", -32, 5, 1 }, { "FernStand", -32, 0, 1 } }) }, sides = { { { "GreatBookcase", 0 } }, { { "Bookcase", -6 }, { "Fireplace", 3 } } }, corners = { "Armchair", "Bookcase" }, chance = 0.6 },
		Waiting = { name = "BALLROOM", sets = { join(COLUMNS, { { "PianoGrand", 0, 0, 0 }, { "VelvetSofa", 0, -33, 0 }, { "VelvetSofa", 0, 33, 2 }, { "FoldingScreen", 0, 8.5, 0 } }) }, sides = { { { "VelvetSofa", -4 }, { "CandleStand", 4 } }, { { "Fireplace", 0 }, { "Armour", -8 }, { "Armour", 8 } } }, corners = { "Armour", "CandleStand", "FernStand" }, chance = 0.8 },
		Office = { name = "PRIVATE ROOMS", inner = "Grid" },
		Cubicles = { name = "DRESSING ROOM", sets = { join(rows("FoldingScreen", 0, -2.6, -15, 0, 15), rows("SideTable", 0, 0.2, -15, 0, 15)) }, sides = { { { "Bookcase", -5 }, { "VelvetSofa", 3 } }, { { "Fireplace", 0 } } }, corners = { "Coffer", "Armchair" }, chance = 0.7 },
		Archive = { name = "WINE CELLAR", sets = { double("WineRack", 4, -15, -9.8, -4.6, 4.6, 9.8, 15) }, corners = { "Coffer", "WineRack" }, chance = 0.7 },
		Meeting = { name = "DINING ROOM", sets = { rows("LongTable", 0, 0, -7.2, 7.2) }, sides = { { { "Fireplace", 0 }, { "Grandfather", 9 } }, { { "SideTable", -6 }, { "Armour", 0 }, { "SideTable", 6 } } }, corners = { "Armour", "CandleStand" }, chance = 0.7 },
		Kitchen = { name = "KITCHEN", sides = { { { "SideTable", -7 }, { "WineRack", 0 }, { "SideTable", 7 } }, { { "Fireplace", 0 } } }, corners = { "Coffer", "WineRack" }, chance = 0.7 },
		Copy = { name = "MUSIC ROOM", sets = { { { "PianoGrand", 0, 0, 0, true } } }, sides = { { { "GreatBookcase", 0 } } }, corners = { "Armchair", "CandleStand" }, chance = 0.8 },
		Payroll = { name = "STUDY", sets = { { { "LongTable", 0, 0, 0 }, { "SideTable", 0, 1, 0, true }, { "Armchair", 0, -3.4, 0, true } } }, sides = { { { "GreatBookcase", 0 } }, { { "Fireplace", 0 } } }, corners = { "Bookcase", "FernStand" }, chance = 0.9 },
		Annex = { name = "PARLOUR", inner = "Stub", sides = { { { "VelvetSofa", 0 } } }, corners = { "Armchair", "Grandfather", "CandleStand" }, chance = 0.9 },
		Partition = { name = "BEDROOMS", inner = "Split", sides = { { { "FourPoster", 0 }, { "SideTable", 8 } }, { { "Bookcase", -6 }, { "FourPoster", 4 } } }, corners = { "Coffer", "Armour" }, chance = 0.7 },
		Storage = { name = "TREASURY", sides = { { { "Coffer", -7 }, { "Coffer", 0 }, { "Coffer", 7 } } }, corners = { "Coffer" }, chance = 1 },
		Server = { name = "TROPHY ROOM", sides = { { { "Armour", -6 }, { "Bookcase", 0 }, { "Armour", 6 } } }, corners = { "Armour" }, chance = 1 },
		Access = { name = "SERVANTS", inner = "Blank", corners = { "Coffer" }, chance = 0.4 },
	} },
	Station = { id = "Station", rooms = {
		Entrance = { name = "AIRLOCK", sets = { { { "Pillar", -20, 2, 0, true }, { "Pillar", 20, 2, 0, true }, { "StationConsole", 39, -14, 0 }, { "SuitLocker", -34, -17, 0 }, { "SuitLocker", -40, -17, 0 }, { "SuitLocker", -46, -17, 0 } } }, sides = { { { "SuitLocker", -6 }, { "SuitLocker", 0 }, { "CargoCrate", 7 } } }, corners = { "CargoCrate", "LabTank" }, chance = 0.8 },
		Corridor = { name = "TUNNEL", sides = { { { "PipeBank", -9.8 }, { "LabTank", 3 }, { "SuitLocker", 9 }, { "CargoCrate", 15 } }, { { "SuitLocker", -14 }, { "PipeBank", 0 }, { "SuitLocker", 14 } }, { { "CargoCrate", -15 }, { "LabTank", -9 }, { "CargoCrate", -3 }, { "PipeBank", 9.8 } } } },
		Hall = { name = "REACTOR", inner = "Corner", sets = { { { "Reactor", 0, 0, 0 }, { "LabTank", -8, -8, 0 }, { "LabTank", 8, 8, 0 }, { "LabTank", 8, -8, 0 }, { "LabTank", -8, 8, 0 }, { "PipeBank", 0, -33, 0 }, { "StationConsole", 0, 33, 2 } } }, sides = { { { "PipeBank", 0 } }, { { "StationConsole", 0 } } }, corners = { "LabTank", "CargoCrate" }, chance = 0.7 },
		Waiting = { name = "BRIDGE", sets = { join(COLUMNS, { { "HoloTable", 0, 0, 0 }, { "StationConsole", 0, -33, 2 }, { "StationConsole", 0, 33, 0 }, { "StationStool", 0, 7, 2 }, { "StationStool", 0, -7, 0 } }) }, sides = { { { "StationConsole", -6 }, { "StationConsole", 6 } }, { { "PipeBank", 0 } } }, corners = { "LabTank", "SuitLocker" }, chance = 0.7 },
		Office = { name = "CREW DECK", inner = "Grid" },
		Cubicles = { name = "LABORATORY", sets = { join(rows("LabTank", 0, 0, -18, -9, 0, 9, 18), rows("StationStool", 0, 0, -13.5, 13.5)) }, sides = { { { "StationConsole", 0 } }, { { "LabTank", -6 }, { "LabTank", 0 }, { "LabTank", 6 } } }, corners = { "CargoCrate", "LabTank" }, chance = 0.5 },
		Archive = { name = "GREENHOUSE", sets = { double("PlantRack", 4, -14.2, 0, 14.2) }, corners = { "CargoCrate", "LabTank" }, chance = 0.6 },
		Meeting = { name = "BRIEFING", sets = { { { "HoloTable", 0, 0, 0, true }, { "StationStool", -7, 0, 1, true }, { "StationStool", 7, 0, 3, true } } }, sides = { { { "PipeBank", 0 } }, { { "StationConsole", 0 } } }, corners = { "SuitLocker", "LabTank" }, chance = 0.8 },
		Kitchen = { name = "GALLEY", sides = { { { "GalleyUnit", 0 } } }, corners = { "StationStool", "CargoCrate" }, chance = 0.8 },
		Copy = { name = "MED BAY", sets = { { { "HoloTable", 0, 0, 0, true } } }, sides = { { { "CryoPod", -6 }, { "CryoPod", 0 }, { "CryoPod", 6 } } }, corners = { "LabTank", "CryoPod" }, chance = 0.8 },
		Payroll = { name = "CAPTAIN", sets = { { { "StationConsole", 0, 1, 0, true }, { "StationStool", 0, -3.6, 0, true } } }, sides = { { { "SleepPod", 0 } } }, corners = { "SuitLocker", "LabTank" }, chance = 0.8 },
		Annex = { name = "OBSERVATORY", inner = "Stub", sides = { { { "StationConsole", 0 } } }, corners = { "StationStool", "LabTank", "SuitLocker" }, chance = 0.9 },
		Partition = { name = "CRYO SLEEP", inner = "Split", sides = { { { "CryoPod", -9 }, { "CryoPod", -3 }, { "CryoPod", 3 }, { "CryoPod", 9 } }, { { "SleepPod", -5 }, { "SleepPod", 5 } } }, corners = { "CryoPod", "SuitLocker" }, chance = 0.7 },
		Storage = { name = "CARGO", sides = { { { "CargoCrate", -7 }, { "CargoCrate", 0 }, { "CargoCrate", 7 } } }, corners = { "CargoCrate" }, chance = 1 },
		Server = { name = "CORE", sides = { { { "PipeBank", 0 } } }, corners = { "LabTank" }, chance = 1 },
		Access = { name = "DUCT", inner = "Blank", corners = { "CargoCrate" }, chance = 0.4 },
	} },
	Forest = { id = "Forest", rooms = {
		Entrance = { name = "TRAIL HEAD", sets = { { { "OldTree", -20, 2, 0, true }, { "OldTree", 20, 2, 0, true }, { "TrailPost", 32, -16, 0 }, { "PicnicTable", 42, -13, 0 }, { "LanternPost", -30, -17, 0 }, { "BeeHives", -40, -16, 0 } } }, sides = { { { "WildHedge", -5 }, { "BirchTree", 5 } } }, corners = { "BerryBush", "MushroomRing" }, chance = 0.9 },
		Corridor = { name = "TRAIL", sides = { { { "BirchTree", -15 }, { "WildHedge", -7 }, { "TreeStump", 2 }, { "BerryBush", 7 }, { "BirchTree", 14 } }, { { "LogPile", -11 }, { "MushroomRing", -2 }, { "OldTree", 4 }, { "BerryBush", 11 } }, { { "FallenLog", -7 }, { "TrailPost", 4 }, { "BirchTree", 9 }, { "MushroomRing", 14 } } } },
		Hall = { name = "CAMPSITE", inner = "Corner", sets = { { { "CampFire", 0, 0, 0 }, { "CampChair", -6, 1, 1 }, { "CampChair", 6, -1, 3 }, { "CampTent", 0, -31, 0 }, { "CampTentB", 0, 31, 2 }, { "CoolBox", 9, 28, 0 } }, { { "CampFire", 0, 0, 0 }, { "FallenLog", 0, 8, 0 }, { "CampTent", -31, 0, 1 }, { "CampTentB", 31, 0, 3 }, { "CoolBox", -28, 9, 0 } } }, sides = { { { "CampTent", -5 }, { "LanternPost", 4 }, { "BerryBush", 10 } }, { { "WildHedge", -6 }, { "OldTree", 4 } } }, corners = { "MossBoulder", "BirchTree", "CoolBox" }, chance = 0.7 },
		Waiting = { name = "CLEARING", sets = { { { "OldTree", -20, -20, 0, true }, { "OldTree", 20, -20, 0, true }, { "OldTree", -20, 20, 0, true }, { "OldTree", 20, 20, 0, true }, { "MossBoulder", 0, 0, 0 }, { "CampFire", 0, -14, 0 }, { "MushroomRing", 6, 3, 0 }, { "FallenLog", 0, 31, 0 } } }, sides = { { { "BerryBush", -10 }, { "WildHedge", 0 }, { "BirchTree", 9 } }, { { "MossBoulder", -5 }, { "TreeStump", 6 } } }, corners = { "BirchTree", "MossBoulder" }, chance = 0.8 },
		Office = { name = "OLD GROWTH", inner = "Grid" },
		Cubicles = { name = "TENT ROW", sets = { { { "CampTent", -16, 0, 0, true }, { "CampFire", -5, 0, 0, true }, { "CampTentB", 5, 0, 2, true }, { "CampTent", 17, 0, 0, true } } }, sides = { { { "WildHedge", 0 }, { "CoolBox", 9 } }, { { "LogPile", -5 }, { "LanternPost", 4 } } }, corners = { "CampChair", "BirchTree" }, chance = 0.6 },
		Archive = { name = "LUMBER YARD", sets = { double("WoodShed", 4, -9.1, 9.1) }, corners = { "TreeStump", "CampFire" }, chance = 0.7 },
		Meeting = { name = "PICNIC AREA", sets = { { { "PicnicTable", -11, 0, 0, true }, { "CampFire", 0, 0, 0, true }, { "PicnicTable", 11, 0, 0, true } } }, sides = { { { "CoolBox", -5 }, { "BerryBush", 2 } }, { { "TrailCanoe", 0 } } }, corners = { "BirchTree", "BeeHives" }, chance = 0.7 },
		Kitchen = { name = "BARBECUE", sets = { { { "CampFire", 0, 0, 0, true } } }, sides = { { { "CampChair", -6 }, { "CoolBox", 0 }, { "CampChair", 6 } }, { { "LogPile", 0 } } }, corners = { "CoolBox", "BerryBush" }, chance = 0.8 },
		Copy = { name = "RANGER POST", sets = { { { "PicnicTable", 0, 0, 0, true } } }, sides = { { { "OutHouse", -4 }, { "TrailPost", 3 } }, { { "TrailCanoe", 0 } } }, corners = { "LanternPost", "BirchTree" }, chance = 0.8 },
		Payroll = { name = "HERMIT", sets = { { { "CampFire", 0, 2, 0, true }, { "CampChair", 0, -4.4, 0, true } } }, sides = { { { "OutHouse", -6 }, { "WoodShed", 5 } } }, corners = { "MushroomRing", "TreeStump" }, chance = 0.9 },
		Annex = { name = "THICKET", inner = "Stub", corners = { "WildHedge", "BirchTree", "CampFire", "MossBoulder" }, chance = 0.9 },
		Partition = { name = "UNDERGROWTH", inner = "Split", sides = { { { "WildHedge", -5 }, { "BerryBush", 4 } }, { { "FallenLog", 0 } } }, corners = { "OldTree", "MushroomRing", "CampFire" }, chance = 0.8 },
		Storage = { name = "WOOD STORE", sides = { { { "WoodShed", 0 } } }, corners = { "LogPile", "CampFire" }, chance = 1 },
		Server = { name = "BEEHIVES", sides = { { { "BeeHives", -7 }, { "BeeHives", 0 }, { "BeeHives", 7 } } }, corners = { "BeeHives" }, chance = 1 },
		Access = { name = "ANIMAL TRAIL", inner = "Blank", corners = { "BerryBush" }, chance = 0.4 },
	} },
	-- Roads run through the middle of squares, so furniture keeps to the kerb, 9 studs or more from the middle of a wall.
	City = { id = "City", rooms = {
		Entrance = { name = "CAR PARK", sets = { { { "StreetLamp", -20, 2, 0, true }, { "StreetLamp", 20, 2, 0, true }, { "PhoneBooth", 34, -16, 0 }, { "BusStop", -34, -16, 0 }, { "ParkedCar", 50, -2, 1 }, { "ParkedCarB", -50, 0, 3 } } }, corners = { "TrashCans", "TrafficCone" }, chance = 0.7 },
		Corridor = { name = "STREET", sides = { { { "ParkedCar", -14 }, { "StreetLamp", 11 }, { "FireHydrant", 15 } }, { { "TrashCans", -12 }, { "ParkedCarB", 14 } }, { { "StreetLamp", -11 }, { "MailBox", -15 }, { "ParkBench", 13 } } }, corners = { "TrafficCone" }, chance = 0.4 },
		Hall = { name = "FOUNDER SQUARE", sets = { { { "FounderStatue", 0, 0, 0 }, { "ParkBench", -9, 0, 1 }, { "ParkBench", 9, 0, 3 }, { "StreetTree", 0, -9, 0 }, { "StreetTree", 0, 9, 0 } }, { { "FounderStatue", 0, 0, 0 }, { "HotDogCart", -9, 0, 1 }, { "NewsStand", 9, 0, 3 }, { "CafeTable", 0, 9, 0 }, { "CafeTable", 0, -9, 0 } } }, sides = { { { "NewsStand", -14 }, { "StreetLamp", 11 } }, { { "BusStop", 14 }, { "TrashCans", -12 } }, { { "ParkedCar", 14 }, { "MailBox", -11 } } }, corners = { "StreetLamp", "PhoneBooth", "StreetTree" }, chance = 0.7 },
		Waiting = { name = "FOOD MARKET", sets = { { { "HotDogCart", -6, -5, 0 }, { "HotDogCart", 6, 5, 2 }, { "CafeTable", 6, -5, 0 }, { "CafeTable", -6, 5, 0 }, { "StreetLamp", 0, 0, 0 } }, { { "NewsStand", 0, -4, 0 }, { "HotDogCart", 0, 5, 2 }, { "CafeTable", -9, 0, 0 }, { "CafeTable", 9, 0, 0 } } }, sides = { { { "CafeTable", -12 }, { "CafeTable", 13 } }, { { "HotDogCart", 13 }, { "StreetTree", -12 } }, { { "NewsStand", -14 }, { "TrashCans", 13 } } }, corners = { "PhoneBooth", "TrashCans", "StreetLamp" }, chance = 0.7 },
		Office = { name = "PARKING LOT", sets = { { { "ParkedCar", -6, -5, 0 }, { "ParkedCarB", 6, 5, 2 }, { "StreetLamp", 0, 0, 0 }, { "TrafficCone", -9, 6, 0 }, { "TrafficCone", 9, -6, 0 } } }, sides = { { { "ParkedCar", -14 }, { "ParkedCarB", 14 } }, { { "ParkedCarB", 14 }, { "StreetLamp", -11 } }, { { "RoadBarrier", 14 }, { "ParkedCar", -14 } } }, corners = { "StreetLamp", "TrafficCone" }, chance = 0.6 },
		Cubicles = { name = "MARKET STREET", sides = { { { "NewsStand", -14 }, { "HotDogCart", 13 } }, { { "CafeTable", -12 }, { "StreetTree", 12 } }, { { "BusStop", -14 }, { "FireHydrant", 11 } } }, corners = { "MailBox", "TrashCans" }, chance = 0.5 },
		Archive = { name = "BACK ALLEY", sides = { { { "Dumpster", -13 }, { "TrashCans", 12 } }, { { "Scaffold", 14 }, { "TrashCans", -12 } }, { { "Dumpster", 13 }, { "Dumpster", -14 } } }, corners = { "TrashCans", "StreetLamp" }, chance = 0.7 },
		Meeting = { name = "CAFE CORNER", sides = { { { "CafeTable", -12 }, { "CafeTable", 12 } }, { { "StreetTree", -12 }, { "CafeTable", 12 } }, { { "ParkBench", 14 }, { "StreetLamp", -11 } } }, corners = { "StreetTree", "MailBox" }, chance = 0.7 },
		Kitchen = { name = "HOT DOG CORNER", sides = { { { "HotDogCart", -13 }, { "TrashCans", 13 } }, { { "CafeTable", 12 }, { "HotDogCart", -13 } } }, corners = { "TrashCans", "StreetLamp" }, chance = 0.7 },
		Copy = { name = "NEWS CORNER", sides = { { { "NewsStand", -14 }, { "MailBox", 11 } }, { { "NewsStand", 14 }, { "PhoneBooth", -12 } } }, corners = { "MailBox", "PhoneBooth" }, chance = 0.7 },
		Payroll = { name = "BUS STOP", sides = { { { "BusStop", 14 }, { "TrashCans", -12 } }, { { "BusStop", -14 }, { "StreetLamp", 11 } } }, corners = { "MailBox", "StreetTree" }, chance = 0.7 },
		Annex = { name = "BACK YARD", inner = "Stub", sides = { { { "Dumpster", 13 }, { "TrashCans", -12 } }, { { "ParkBench", -13 }, { "StreetTree", 12 } } }, corners = { "TrashCans", "TrafficCone", "PhoneBooth" }, chance = 0.7 },
		Partition = { name = "BUILDING SITE", inner = "Split", sides = { { { "Scaffold", 14 }, { "RoadBarrier", -14 } }, { { "RoadBarrier", 14 }, { "TrafficCone", -10 }, { "TrafficCone", -13 } } }, corners = { "TrafficCone", "Dumpster" }, chance = 0.8 },
		Storage = { name = "DEPOT", sides = { { { "Dumpster", 0 } }, { { "Scaffold", 0 } } }, corners = { "TrafficCone", "TrashCans" }, chance = 1 },
		Server = { name = "SEWER OFFICE", sides = { { { "TrashCans", -6 }, { "MailBox", 0 }, { "TrashCans", 7 } } }, corners = { "PhoneBooth" }, chance = 1 },
		Access = { name = "SIDE ALLEY", inner = "Blank", corners = { "TrashCans" }, chance = 0.5 },
	} },
} :: { [string]: Theme }

return Themes
