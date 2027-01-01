--!strict
-- What the rooms of each place are called, and what stands in them. The floor plan comes from Maze, sizes from Furniture. Pure data:
--   inner    walls inside the room: "Grid", "Corner", "Split", "Stub" or "Blank", see Maze.inner
--   sets     one of these is picked: { kind, u, v, quarter turns, force? }. u runs along the longer side. force: may stand in the walkway
--   sides    one of these stands along every wall without an opening: { kind, along, quarter turns?, away from the wall? }
--   great    a hall that looks the same every time, turned so that its back is a wall without an opening: { kind, u, v from that wall, quarter turns?, may be left out? }
--   corners  these fill corners that are still free, with this chance
-- A quarter turn of 0 looks along v, or into the room for a side. Whatever does not fit is left out.
-- A room with a hide in it needs nothing here: a piece called SchoolLocker is one, see PlaceService.
local Halls = require(game:GetService("ReplicatedStorage").Run.Halls)

local Themes = {}

export type Piece = { any }
export type Room = { name: string, inner: string?, sets: { { Piece } }?, sides: { { Piece } }?, great: { Piece }?, corners: { string }?, chance: number?, clear: boolean?, fixed: boolean?, low: boolean?, track: boolean? }
-- low: a great room under an ordinary ceiling. track: a strip across the middle stays free.
-- clear: a hall wide against its back wall. lifts: doors on corridor walls. single: rooms with one door. extra: rooms on top. locked: that
-- kind starts shut. standIn: its solids are shown while there is no model. belts: see Conveyors. basin: see Canals, with slides from upstairs. tries: at most 64. upstairs: small rooms the storey above
-- has to have, and that are somewhere else only under another name.
-- decks: another storey that is no second helping of the ground, by its level. rooms: what they are there instead. over: the room that lies
-- over or under the hall. pins: large rooms it has to have. small, long: what else there may be, see Storeys.
export type Deck = { rooms: { [string]: Room }, over: string, pins: { { any } }, long: { string }, small: { string } }
export type Theme = { id: string, rooms: { [string]: Room }, levers: boolean?, lifts: number?, single: { [string]: boolean }?, extra: { string }?, locked: string?, standIn: boolean?, belts: boolean?, basin: boolean?, tries: number?, upstairs: { string }?, decks: { [number]: Deck }? }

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
		Server = { name = "BANDAGES", sides = { { { "MedCabinet", -6 }, { "MedCabinet", 0 }, { "MedCabinet", 6 } } }, corners = { "MedCabinet" }, chance = 1 },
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
		Archive = { name = "OLD RECORDS", sets = { double("Bookcase", 4, -15, -9.8, -4.6, 4.6, 9.8, 15) }, corners = { "Coffer", "Bookcase" }, chance = 0.7 },
		Meeting = { name = "DINING ROOM", sets = { rows("LongTable", 0, 0, -7.2, 7.2) }, sides = { { { "Fireplace", 0 }, { "Grandfather", 9 } }, { { "SideTable", -6 }, { "Armour", 0 }, { "SideTable", 6 } } }, corners = { "Armour", "CandleStand" }, chance = 0.7 },
		Kitchen = { name = "KITCHEN", sides = { { { "SideTable", -7 }, { "Bookcase", 0 }, { "SideTable", 7 } }, { { "Fireplace", 0 } } }, corners = { "Coffer", "Bookcase" }, chance = 0.7 },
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
	-- A piece called SurfRack hands out boards, see PlaceService. Tall furniture is where people stand while the sea is in.
	Beach = { id = "Beach", rooms = {
		Entrance = { name = "BOARDWALK", sets = { { { "PalmTree", -20, 2, 0, true }, { "PalmTree", 20, 2, 0, true }, { "IceCreamCart", 34, -16, 0 }, { "SurfRack", -36, -17, 0 }, { "TikiTorch", 28, -17, 0 }, { "BeachShower", -46, -16, 0 } } }, sides = { { { "DeckChair", -4 }, { "Parasol", 3 } } }, corners = { "SandCastle", "ShellPile" }, chance = 0.8 },
		Corridor = { name = "SHORELINE", sides = { { { "SurfRack", -10 }, { "ShellPile", 2 }, { "DeckChair", 8 }, { "Parasol", 14 } }, { { "PalmTree", -14 }, { "RowBoat", -2 }, { "TikiTorch", 9 }, { "CrabPots", 14 } }, { { "BeachRock", -12 }, { "SandCastle", -3 }, { "PirateBarrels", 5 }, { "PalmTree", 13 } } } },
		Hall = { name = "MAIN BEACH", inner = "Corner", sets = { { { "LifeguardTower", 0, 0, 0 }, { "DeckChair", -9, 2, 0 }, { "Parasol", 9, 0, 0 }, { "SurfRack", 0, -33, 0 }, { "SandCastle", 0, 31, 2 }, { "BeachBall", 7, 29, 0 } }, { { "LifeguardTower", 0, 0, 0 }, { "BeachRock", 0, 11, 0 }, { "SurfRack", -33, 0, 1 }, { "TikiBar", 32, 0, 3 }, { "BeachBall", -28, 9, 0 } } }, sides = { { { "SurfRack", -5 }, { "TikiTorch", 4 }, { "PalmTree", 10 } }, { { "BeachHut", -6 }, { "PalmTree", 4 } } }, corners = { "BeachRock", "PalmTree", "PirateBarrels" }, chance = 0.7 },
		Waiting = { name = "VOLLEYBALL", sets = { { { "PalmTree", -20, -20, 0, true }, { "PalmTree", 20, -20, 0, true }, { "PalmTree", -20, 20, 0, true }, { "PalmTree", 20, 20, 0, true }, { "VolleyNet", 0, 0, 0 }, { "BeachBall", 5, 7, 0 }, { "SurfRack", 0, -33, 0 }, { "Bleachers", 0, 32, 2 } } }, sides = { { { "BeachHut", -8 }, { "SurfRack", 5 } }, { { "TikiBar", 0 }, { "PalmTree", 11 } } }, corners = { "BeachRock", "BeachBall" }, chance = 0.8 },
		Office = { name = "BEACH HUTS", inner = "Grid" },
		Cubicles = { name = "SUN LOUNGERS", sets = { join(rows("DeckChair", 0, 0, -18, -9, 9, 18), rows("Parasol", 0, 0, -13.5, 13.5), { { "LifeguardTower", 0, 0, 0, true } }) }, sides = { { { "SurfRack", 0 } }, { { "IceCreamCart", -5 }, { "BeachShower", 3 } } }, corners = { "SandCastle", "PalmTree" }, chance = 0.6 },
		Archive = { name = "BOAT YARD", sets = { double("RowBoat", 5.4, -9.4, 9.4) }, corners = { "CrabPots", "PirateBarrels" }, chance = 0.7 },
		Meeting = { name = "SMOOTHIE BAR", sets = { join({ { "TikiBar", 0, 0, 0, true } }, rows("BarStool", 0, -4.4, -4.5, 0, 4.5)) }, sides = { { { "SurfRack", 0 } }, { { "PirateBarrels", -5 }, { "TikiTorch", 2 } } }, corners = { "PalmTree", "TikiTorch" }, chance = 0.7 },
		Kitchen = { name = "ICE CREAM", sets = { { { "IceCreamCart", 0, 0, 0, true } } }, sides = { { { "SurfRack", -4 }, { "DeckChair", 5 } }, { { "BeachHut", 0 } } }, corners = { "Parasol", "BeachBall" }, chance = 0.8 },
		Copy = { name = "SURF SCHOOL", sets = { { { "SurfRack", 0, 0, 0, true } } }, sides = { { { "BeachHut", -4 }, { "BeachShower", 4 } }, { { "SurfRack", 0 } } }, corners = { "PalmTree", "BeachRock" }, chance = 0.8 },
		Payroll = { name = "SAND CASTLES", sets = { { { "SandCastle", -4, 0, 0, true }, { "SandCastle", 5, 2, 0, true } } }, sides = { { { "SurfRack", -5 }, { "DeckChair", 5 } } }, corners = { "ShellPile", "SandCastle" }, chance = 0.9 },
		Annex = { name = "COVE", inner = "Stub", sides = { { { "SurfRack", 0 } } }, corners = { "BeachRock", "PalmTree", "PirateBarrels" }, chance = 0.9 },
		Partition = { name = "ROCK POOLS", inner = "Split", sides = { { { "BeachRock", -5 }, { "CrabPots", 4 } }, { { "RowBoat", 0 } } }, corners = { "BeachRock", "ShellPile" }, chance = 0.8 },
		Storage = { name = "TREASURE COVE", sides = { { { "PirateBarrels", -7 }, { "PirateBarrels", 0 }, { "PirateBarrels", 7 } } }, corners = { "CrabPots" }, chance = 1 },
		Server = { name = "FISHING HUT", sides = { { { "CrabPots", -6 }, { "CrabPots", 0 }, { "CrabPots", 6 } } }, corners = { "BeachBall" }, chance = 1 },
		Access = { name = "DUNE PATH", inner = "Blank", corners = { "ShellPile" }, chance = 0.4 },
	} },
	-- Beams go into its doorways, see Gadgets.beams, so nothing heavy stands right beside them.
	Museum = { id = "Museum", rooms = {
		Entrance = { name = "TICKET HALL", sets = { { { "MarbleColumn", -20, 2, 0, true }, { "MarbleColumn", 20, 2, 0, true }, { "ReceptionDesk", 38, -9, 0 }, { "PalmPot", 26, -16, 0 }, { "LeatherBench", -36, -17.5, 0 }, { "PalmPot", -28, -16, 0 }, { "CoatRack", -47, -17.5, 0 } } }, sides = { { { "RopeBarrier", -4 }, { "MarbleBust", 3 } }, { { "CoatRack", -4 }, { "PalmPot", 4 } } }, corners = { "PalmPot", "MarbleBust" }, chance = 0.9 },
		Corridor = { name = "LONG GALLERY", sides = { { { "MarbleBust", -14 }, { "LeatherBench", -6 }, { "MarbleBust", 2 }, { "PalmPot", 11 } }, { { "GemCaseBlue", -12 }, { "TuskStand", -3 }, { "GemCaseRed", 8 } }, { { "PictureWall", -8 }, { "LeatherBench", 6 }, { "MarbleBust", 14 } } } },
		Hall = { name = "GREAT HALL", great = {
			{ "GrandStairs", 0, 13.65 }, { "RexSkeleton", 0, 49 }, { "PillarTall", -35.6, 4.4 }, { "PillarTall", 35.6, 4.4 }, { "PillarTall", -35.6, 75.6 }, { "PillarTall", 35.6, 75.6 },
			{ "RopeBarrier", -8.4, 59.5, 0, true }, { "RopeBarrier", 0, 59.5, 0, true }, { "RopeBarrier", 8.4, 59.5, 0, true }, { "PalmPot", -26, 25, 0, true }, { "PalmPot", 26, 25, 0, true },
			{ "LeatherBench", -37.6, 40, 1, true }, { "LeatherBench", 37.6, 40, 3, true }, { "GiantAmmonite", 0, 77.4, 2, true }, { "PalmPot", -28, 75.6, 0, true }, { "PalmPot", 28, 75.6, 0, true },
		} },
		Waiting = { name = "SPACE HALL", sets = { { { "MarbleColumn", -20, -20, 0, true }, { "MarbleColumn", 20, -20, 0, true }, { "MarbleColumn", -20, 20, 0, true }, { "MarbleColumn", 20, 20, 0, true }, { "RocketExhibit", 0, 0, 0 }, { "RingedGlobe", -9, 0, 0 }, { "GiantAmmonite", 9, 0, 0 }, { "RopeBarrier", 0, 6, 0 }, { "LeatherBench", 0, -33, 0 }, { "GemCluster", 0, 33, 2 } } }, sides = { { { "GemCluster", -6 }, { "RingedGlobe", 6 } }, { { "RocketExhibit", -5 }, { "MarbleBust", 3 } } }, corners = { "RingedGlobe", "GemCaseBlue", "PalmPot" }, chance = 0.8 },
		Office = { name = "CLOSED WING", inner = "Grid" },
		Cubicles = { name = "PAINTINGS", sets = { join(rows("PictureWall", 0, 0, -15, 15), { { "LeatherBench", 0, 0, 1, true } }) }, sides = { { { "LeatherBench", 0 } }, { { "MarbleBust", -8 }, { "MarbleBust", 8 } } }, corners = { "PalmPot", "MarbleBust" }, chance = 0.7 },
		Archive = { name = "THE ARCHIVE", sets = { double("ArtCrates", 5.6, -15, -8, 8, 15) }, corners = { "ArtCrates", "TuskStand" }, chance = 0.7 },
		Meeting = { name = "EGYPT", sets = { { { "GoldCoffin", 0, 0, 0, true }, { "JackalStatue", -9, 0, 0, true }, { "JackalStatue", 9, 0, 0, true } } }, sides = { { { "JackalStatue", -5 }, { "JackalStatue", 5 } }, { { "GoldCoffin", -5 }, { "PalmPot", 1.5 }, { "JackalStatue", 7 } } }, corners = { "PalmPot", "JackalStatue" }, chance = 0.7 },
		Kitchen = { name = "MUSEUM CAFE", sets = { { { "ReceptionDesk", 0, 0, 0, true } } }, sides = { { { "LeatherBench", 0 } }, { { "PostcardRack", -5 }, { "PalmPot", 4 } } }, corners = { "PalmPot", "PostcardRack" }, chance = 0.8 },
		Copy = { name = "GIFT SHOP", sets = { { { "PostcardRack", -4, 0, 0, true }, { "PostcardRack", 4, 0, 0, true } } }, sides = { { { "ToyShelf", -4 }, { "ToyShelf", 4 } } }, corners = { "RingedGlobe", "PostcardRack" }, chance = 0.8 },
		Payroll = { name = "THE CURATOR", sets = { { { "TuskStand", 0, 0, 0, true } } }, sides = { { { "ToyShelf", 0 } }, { { "PictureWall", 0 } } }, corners = { "MarbleBust", "GemCaseRed" }, chance = 0.9 },
		Annex = { name = "SIDE GALLERY", inner = "Stub", sides = { { { "PlateKnight", -7 }, { "PlateKnight", 0 }, { "PlateKnight", 7 } }, { { "TuskStand", -6 }, { "MarbleBust", 0 }, { "GiantAmmonite", 6 } }, { { "GemCaseRed", -7 }, { "GemCluster", 0 }, { "GemCaseBlue", 7 } }, { { "LeatherBench", 0 } }, { { "RingedGlobe", -5 }, { "RocketExhibit", 5 } } }, corners = { "PalmPot", "MarbleBust", "PlateKnight" }, chance = 0.9 },
		Partition = { name = "ROMAN ROOMS", inner = "Split", sides = { { { "MarbleBust", -9 }, { "MarbleColumn", -2 }, { "MarbleBust", 5 } }, { { "TuskStand", -4 }, { "MarbleBust", 5 } } }, corners = { "MarbleBust", "PalmPot" }, chance = 0.7 },
		Storage = { name = "THE VAULT", sides = { { { "GemCaseBlue", -7 }, { "GemCluster", 0 }, { "GemCaseRed", 7 } } }, corners = { "GemCaseBlue", "GemCaseRed" }, chance = 1 },
		Server = { name = "RESTORATION", sides = { { { "GiantAmmonite", -6 }, { "ArtCrates", 4 } } }, corners = { "ArtCrates" }, chance = 1 },
		Access = { name = "STAFF ONLY", inner = "Blank", corners = { "ArtCrates" }, chance = 0.4 },
	} },
	-- A piece called CircusCannon is one end of a flight, see Gadgets.
	Circus = { id = "Circus", rooms = {
		Entrance = { name = "MAIN GATE", sets = { { { "TightropePole", -20, 2, 0, true }, { "TightropePole", 20, 2, 0, true }, { "TicketBooth", 34, -15, 0 }, { "BalloonStand", 28, -17, 0 }, { "PopcornCart", -34, -16, 0 }, { "FunMirror", -44, -17, 0 } } }, sides = { { { "BalloonStand", -4 }, { "PropTrunk", 3 } } }, corners = { "BallPyramid", "ElephantStool" }, chance = 0.9 },
		Corridor = { name = "MIDWAY", sides = { { { "GameStall", -9 }, { "BalloonStand", 2 }, { "HighStriker", 9 } }, { { "FunMirror", -14 }, { "FunMirror", -8 }, { "CandyCart", 1 }, { "RingLight", 10 } }, { { "PopcornCart", -12 }, { "PropTrunk", -4 }, { "GameStall", 9 } } } },
		Hall = { name = "THE RING", inner = "Corner", sets = { { { "CircusCannon", 0, 0, 0 }, { "RingBlock", 0, -9, 0 }, { "RingBlock", 0, 10, 0 }, { "RingBlock", -10, 0, 1 }, { "RingBlock", 10, 0, 1 }, { "Bleachers", 0, -31, 0 }, { "Bleachers", 0, 31, 2 } }, { { "CircusCannon", 0, 0, 0 }, { "FireHoop", 0, -10, 0 }, { "ElephantStool", -8, 4, 0 }, { "ElephantStool", 8, 4, 0 }, { "Bleachers", -31, 0, 1 }, { "Bleachers", 31, 0, 3 } } }, sides = { { { "Bleachers", 0 } }, { { "LionCage", -5 }, { "RingLight", 4 } } }, corners = { "RingLight", "BallPyramid", "PropTrunk" }, chance = 0.7 },
		Waiting = { name = "CAROUSEL", sets = { { { "TightropePole", -20, -20, 0, true }, { "TightropePole", 20, -20, 0, true }, { "TightropePole", -20, 20, 0, true }, { "TightropePole", 20, 20, 0, true }, { "CarouselHorse", -5, -4, 0 }, { "CarouselHorse", 5, -4, 0 }, { "CarouselHorse", -5, 5, 0 }, { "CarouselHorse", 5, 5, 0 }, { "CircusCannon", 0, -31, 0 } } }, sides = { { { "GameStall", -6 }, { "CandyCart", 6 } }, { { "TicketBooth", -6 }, { "FunMirror", 1 }, { "FunMirror", 7 } } }, corners = { "BalloonStand", "RingLight" }, chance = 0.8 },
		Office = { name = "CARAVANS", inner = "Grid" },
		Cubicles = { name = "REHEARSAL", sets = { { { "FireHoop", -15, 0, 1, true }, { "CircusCannon", 0, 0, 0, true }, { "BallPyramid", 14, 0, 0, true } } }, sides = { { { "PropTrunk", -5 }, { "RingLight", 2 } }, { { "FunMirror", -7 }, { "FunMirror", 0 }, { "FunMirror", 7 } } }, corners = { "ElephantStool", "RingLight" }, chance = 0.6 },
		Archive = { name = "PROP STORE", sets = { double("PropTrunk", 4.4, -15, -9, -3, 3, 9, 15) }, corners = { "BallPyramid", "CircusCannon" }, chance = 0.7 },
		Meeting = { name = "CLOWN GARAGE", sets = { { { "ClownCar", -9, 0, 0, true }, { "CircusCannon", 9, 0, 0, true } } }, sides = { { { "PropTrunk", -5 }, { "BalloonStand", 2 } }, { { "FunMirror", -4 }, { "BallPyramid", 4 } } }, corners = { "BallPyramid", "RingLight" }, chance = 0.7 },
		Kitchen = { name = "POPCORN", sets = { { { "PopcornCart", -5, 0, 0, true }, { "CandyCart", 5, 0, 0, true } } }, sides = { { { "GameStall", 0 } } }, corners = { "CircusCannon", "BalloonStand" }, chance = 0.8 },
		Copy = { name = "MIRROR MAZE", sets = { { { "FunMirror", -7, 0, 0, true }, { "FunMirror", 0, 0, 0, true }, { "FunMirror", 7, 0, 0, true } } }, sides = { { { "FunMirror", -6 }, { "FunMirror", 0 }, { "FunMirror", 6 } } }, corners = { "CircusCannon", "RingLight" }, chance = 0.8 },
		Payroll = { name = "RINGMASTER", sets = { { { "CircusCannon", 0, 0, 0, true } } }, sides = { { { "PropTrunk", -4 }, { "TicketBooth", 4 } } }, corners = { "PropTrunk", "RingLight" }, chance = 0.9 },
		Annex = { name = "SIDE SHOW", inner = "Stub", sides = { { { "GameStall", 0 } } }, corners = { "CircusCannon", "HighStriker", "BallPyramid" }, chance = 0.9 },
		Partition = { name = "BACKSTAGE", inner = "Split", sides = { { { "FunMirror", -8 }, { "PropTrunk", -1 }, { "RingLight", 6 } }, { { "CarouselHorse", -6 }, { "CarouselHorse", 0 }, { "PropTrunk", 7 } } }, corners = { "CircusCannon", "BallPyramid" }, chance = 0.8 },
		Storage = { name = "GUNPOWDER", sides = { { { "PropTrunk", -7 }, { "PropTrunk", 0 }, { "PropTrunk", 7 } } }, corners = { "BallPyramid" }, chance = 1 },
		Server = { name = "LION HOUSE", sides = { { { "LionCage", 0 } } }, corners = { "ElephantStool" }, chance = 1 },
		Access = { name = "TENT GAP", inner = "Blank", corners = { "BallPyramid" }, chance = 0.4 },
	} },
	-- A piece called Catapult throws loot, see PlaceService.
	Castle = { id = "Castle", rooms = {
		Entrance = { name = "GATEHOUSE", sets = { { { "KingStatue", -20, 2, 0, true }, { "KingStatue", 20, 2, 0, true }, { "WeaponRack", 36, -17, 0 }, { "IronBrazier", 28, -17, 0 }, { "HayCart", -36, -15, 0 }, { "Stocks", -46, -17, 0 } } }, sides = { { { "BarrelStack", -4 }, { "IronBrazier", 3 } } }, corners = { "CannonBalls", "BannerStand" }, chance = 0.9 },
		Corridor = { name = "CASTLE WALK", sides = { { { "WeaponRack", -10 }, { "BannerStand", -2 }, { "BarrelStack", 4 }, { "HayBale", 12 } }, { { "MarketStall", -9 }, { "IronBrazier", 0 }, { "SupplySacks", 7 }, { "BannerStand", 14 } }, { { "HayCart", -10 }, { "Stocks", 0 }, { "Mantlet", 10 } } } },
		Hall = { name = "COURTYARD", inner = "Corner", sets = { { { "StoneWell", 0, 0, 0 }, { "HayBale", -8, 2, 0 }, { "HayBale", 8, -2, 1 }, { "Catapult", 0, -30, 0 }, { "MarketStall", 0, 32, 2 } }, { { "KingStatue", 0, 0, 0 }, { "CannonBalls", -8, 0, 0 }, { "BannerStand", 8, 0, 0 }, { "Catapult", -30, 0, 1 }, { "MarketStall", 32, 0, 3 } } }, sides = { { { "MarketStall", -6 }, { "BarrelStack", 4 } }, { { "HayCart", -5 }, { "IronBrazier", 4 } } }, corners = { "HayBale", "BannerStand", "BarrelStack" }, chance = 0.7 },
		Waiting = { name = "TILTYARD", sets = { { { "BannerStand", -20, -20, 0, true }, { "BannerStand", 20, -20, 0, true }, { "BannerStand", -20, 20, 0, true }, { "BannerStand", 20, 20, 0, true }, { "Mantlet", -5, 0, 0 }, { "Mantlet", 5, 0, 0 }, { "Catapult", 0, 30, 2 }, { "ArcheryTarget", 0, -33, 0 }, { "ArcheryTarget", 7, -33, 0 }, { "ArcheryTarget", -7, -33, 0 } } }, sides = { { { "TrainingDummy", -8 }, { "TrainingDummy", -2 }, { "WeaponRack", 7 } }, { { "HayCart", 0 } } }, corners = { "HayBale", "IronBrazier" }, chance = 0.8 },
		Office = { name = "BARRACKS", inner = "Grid" },
		Cubicles = { name = "SIEGE YARD", sets = { { { "Catapult", -12, 0, 0, true }, { "CannonBalls", 0, 0, 0, true }, { "Catapult", 12, 0, 0, true } } }, sides = { { { "Mantlet", -5 }, { "CannonBalls", 4 } }, { { "WeaponRack", 0 } } }, corners = { "HayBale", "BannerStand" }, chance = 0.6 },
		Archive = { name = "STABLES", sets = { double("HayCart", 6.4, -15, 0, 15) }, corners = { "HayBale", "SupplySacks" }, chance = 0.7 },
		Meeting = { name = "THE FEAST", sets = { rows("FeastTable", 0, 0, -8, 8) }, sides = { { { "ThroneSeat", 0 }, { "BannerStand", -5 }, { "BannerStand", 5 } }, { { "BarrelStack", -4 }, { "BarrelStack", 4 } } }, corners = { "IronBrazier", "Catapult" }, chance = 0.7 },
		Kitchen = { name = "BARREL ROOM", sets = { { { "BarrelStack", -4, 0, 0, true }, { "BarrelStack", 4, 0, 2, true } } }, sides = { { { "SmithForge", 0 } }, { { "SupplySacks", -4 }, { "BarrelStack", 4 } } }, corners = { "Catapult", "BarrelStack" }, chance = 0.8 },
		Copy = { name = "BLACKSMITH", sets = { { { "CannonBalls", 0, 0, 0, true } } }, sides = { { { "SmithForge", 0 } }, { { "WeaponRack", 0 } } }, corners = { "Catapult", "CannonBalls" }, chance = 0.8 },
		Payroll = { name = "THRONE ROOM", sets = { { { "ThroneSeat", 0, -2, 0, true } } }, sides = { { { "KingStatue", 0 } }, { { "BannerStand", -6 }, { "IronBrazier", 0 }, { "BannerStand", 6 } } }, corners = { "BannerStand", "Catapult" }, chance = 0.9 },
		Annex = { name = "BASTION", inner = "Stub", sides = { { { "Mantlet", -4 }, { "CannonBalls", 4 } } }, corners = { "Catapult", "HayBale", "SupplySacks" }, chance = 0.9 },
		Partition = { name = "OUTER WARD", inner = "Split", sides = { { { "ArcheryTarget", -6 }, { "TrainingDummy", 0 }, { "HayBale", 6 } }, { { "Stocks", -5 }, { "BarrelStack", 4 } } }, corners = { "Catapult", "SupplySacks" }, chance = 0.8 },
		Storage = { name = "GRANARY", sides = { { { "SupplySacks", -7 }, { "SupplySacks", 0 }, { "SupplySacks", 7 } } }, corners = { "BarrelStack" }, chance = 1 },
		Server = { name = "DUNGEON", sides = { { { "Stocks", 0 } } }, corners = { "BarrelStack" }, chance = 1 },
		Access = { name = "POSTERN", inner = "Blank", corners = { "SupplySacks" }, chance = 0.4 },
	} },
	-- The ceiling listens here, see PlaceActs. Nothing in the rooms does anything, it all just breaks loudly.
	Cavern = { id = "Cavern", rooms = {
		Entrance = { name = "VISITOR ENTRANCE", sets = { { { "DripColumn", -21, 3, 0, true }, { "DripColumn", 21, 3, 0, true }, { "CaveTicketHut", 34, -15, 0 }, { "CaveSignpost", 26, -16, 0 }, { "CaveHelmetRack", -32, -17.4, 0 }, { "CaveSouvenirs", -46, -17, 0 }, { "CaveWorkLamp", 45, -16, 0 } } }, sides = { { { "CaveRopeFence", -5 }, { "CaveWorkLamp", 4 } } }, corners = { "StalagmiteGroup", "MintMushrooms" }, chance = 0.8 },
		Corridor = { name = "MINE TUNNEL", sides = { { { "MineFrame", -8 }, { "PowderCrates", 4 }, { "CaveWorkLamp", 12 } }, { { "PickRack", -10 }, { "CaveWorkLamp", 0 }, { "MineCart", 10, 1 } }, { { "StalagmiteGroup", -12 }, { "MineFrame", 0 }, { "MintMushrooms", 12 } } } },
		Hall = { name = "THE LAKE", inner = "Corner", sets = { { { "LakeWater", 0, 0, 1 }, { "LakeJetty", 0, -26, 0 }, { "OldRowboat", 0, 21, 0 }, { "CaveSignpost", 9, -30, 0 }, { "MintMushrooms", -10, 0, 0 } }, { { "LakeWater", 0, 0, 0 }, { "LakeJetty", -26, 0, 1 }, { "OldRowboat", 21, 0, 1 }, { "CaveWorkLamp", -31, 10, 0 }, { "StalagmiteGroup", 0, 10.5, 0 } } }, sides = { { { "FlowstoneShelf", -5 }, { "MintMushrooms", 6 } }, { { "CaveBoulder", -6 }, { "StalagmiteGroup", 3 }, { "CaveRopeFence", 12 } } }, corners = { "StalagmiteTall", "MintMushrooms", "CaveBoulder" }, chance = 0.7 },
		Waiting = { name = "DRIPSTONE HALL", sets = { { { "DripColumn", -20, -20, 0, true }, { "DripColumn", 20, -20, 0, true }, { "DripColumn", -20, 20, 0, true }, { "DripColumn", 20, 20, 0, true }, { "StalagmiteGroup", -4.5, 0, 0 }, { "StalagmiteGroup", 4.5, 1, 1 }, { "StalagmiteTall", 0, -32, 0 }, { "StalagmiteTall", 0, 32, 0 } } }, sides = { { { "FlowstoneShelf", 0 } }, { { "StalagmiteGroup", -8 }, { "CaveWorkLamp", 0 }, { "StalagmiteTall", 8 } } }, corners = { "StalagmiteGroup", "StalagmiteTall", "CaveBoulder" }, chance = 0.8 },
		Office = { name = "THE NARROWS", inner = "Grid" },
		Cubicles = { name = "CART YARD", sets = { { { "MineCart", -13, 0, 1, true }, { "MineRails", 0, 0, 1, true }, { "MineCart", 13, 0, 1, true } } }, sides = { { { "PowderCrates", -5 }, { "PickRack", 5 } }, { { "MineFrame", 0 } } }, corners = { "CaveWorkLamp", "PowderCrates" }, chance = 0.7 },
		Archive = { name = "CRYSTAL CHAMBER", sets = { { { "CrystalGiant", 0, 0, 0, true }, { "CrystalCluster", -13, 0, 1, true }, { "CrystalCluster", 13, 0, 3, true } } }, sides = { { { "CrystalCluster", -7 }, { "CrystalCluster", 5 } }, { { "FlowstoneShelf", 0 } } }, corners = { "CrystalCluster", "StalagmiteTall" }, chance = 0.8 },
		Meeting = { name = "MUSHROOM GROTTO", sets = { { { "GiantMushroom", -9, 0, 0, true }, { "MintMushrooms", 0, 1, 0, true }, { "GiantMushroom", 9, 0, 1, true } } }, sides = { { { "MintMushrooms", -8 }, { "GiantMushroom", 0 }, { "MintMushrooms", 8 } }, { { "MintMushrooms", -5 }, { "CaveBoulder", 5 } } }, corners = { "MintMushrooms", "GiantMushroom" }, chance = 0.8 },
		Kitchen = { name = "PICNIC CAVE", sets = { { { "CaveBoulder", 0, 0, 0, true } } }, sides = { { { "CaveSouvenirs", 0 } }, { { "LogPile", -5 }, { "PowderCrates", 5 } } }, corners = { "MintMushrooms", "CaveWorkLamp" }, chance = 0.8 },
		Copy = { name = "ECHO CHAMBER", sets = { { { "StalagmiteTall", -4, 0, 0, true }, { "StalagmiteTall", 4, 0, 0, true } } }, sides = { { { "FlowstoneShelf", 0 } } }, corners = { "StalagmiteGroup", "MintMushrooms" }, chance = 0.8 },
		Payroll = { name = "GOLD VEIN", sets = { { { "MineCart", 0, 0, 0, true } } }, sides = { { { "PickRack", -5 }, { "CrystalCluster", 5 } }, { { "FlowstoneShelf", 0 } } }, corners = { "CaveWorkLamp", "CaveBoulder" }, chance = 0.9 },
		Annex = { name = "DEAD END", inner = "Stub", sides = { { { "StalagmiteGroup", -6 }, { "CaveBoulder", 4 } } }, corners = { "MintMushrooms", "StalagmiteTall", "PowderCrates" }, chance = 0.9 },
		Partition = { name = "LIFT SHAFT", inner = "Split", sides = { { { "MineLift", -6 }, { "CaveWorkLamp", 3 } }, { { "MineFrame", 0 } } }, corners = { "PowderCrates", "StalagmiteGroup" }, chance = 0.8 },
		Storage = { name = "TOOL STORE", sides = { { { "PowderCrates", -8 }, { "PickRack", 0 }, { "PowderCrates", 8 } } }, corners = { "PowderCrates" }, chance = 1 },
		Server = { name = "PUMP ROOM", sides = { { { "CaveHelmetRack", -6 }, { "PowderCrates", 4 } } }, corners = { "CaveWorkLamp" }, chance = 1 },
		Access = { name = "CRAWLWAY", inner = "Blank", corners = { "MintMushrooms" }, chance = 0.5 },
	} },
	-- Four lift doors and six locked rooms, see HotelActs.
	Hotel = { id = "Hotel", lifts = 3, single = { Guest = true, Storage = true, Server = true }, extra = { "Guest", "Guest", "Guest", "Guest", "Guest", "Guest" }, locked = "Guest", standIn = true, rooms = {
		Entrance = { name = "FRONT DOOR", sets = { { { "RevolvingDoor", -30, -12, 1 }, { "LuggageTrolley", 32, -16, 0 }, { "BrassPalm", -22, -16, 0 }, { "BrassPalm", 22, -16, 0 }, { "SuitcaseStack", 44, -16, 0 } } }, sides = { { { "VelvetChair", -4 }, { "BrassPalm", 4 } } }, corners = { "BrassPalm", "SuitcaseStack" }, chance = 0.9 },
		Corridor = { name = "CORRIDOR", sides = { { { "BrassPalm", -12 }, { "NightTable", -4 }, { "CleaningCart", 8 } }, { { "SilverTrolley", -9 }, { "BrassPalm", 10 } }, { { "LuggageTrolley", -10 }, { "VelvetChair", 0 }, { "NightTable", 8 } } } },
		Hall = { name = "THE LOBBY", clear = true, great = {
			{ "CurvedStairs", 0, 13.65 }, { "KeyWall", -38.35, 45, 1 }, { "ReceptionLong", -28.5, 45, 1 }, { "HotelPiano", 28, 46, 3, true }, { "MarbleHearth", 37, 68, 3, true },
			{ "VelvetChair", 27, 64, 1, true }, { "VelvetChair", 27, 73, 1, true }, { "BrassPalm", -36, 76, 0, true }, { "BrassPalm", 36, 77, 0, true }, { "FlowerTub", -36, 30, 0, true }, { "FlowerTub", 36, 30, 0, true },
			{ "LuggageTrolley", -28, 70, 1, true }, { "SuitcaseStack", -37, 66, 0, true }, { "SilverTrolley", -30, 57, 0, true }, { "NightTable", -34, 33.5, 0, true },
		} },
		Waiting = { name = "LOUNGE", sets = { { { "VelvetChair", -6, -5, 0 }, { "VelvetChair", 6, -5, 0 }, { "VelvetChair", -6, 6, 2 }, { "VelvetChair", 6, 6, 2 }, { "SilverTrolley", 0, 0, 0 }, { "MarbleHearth", 0, -33, 0 }, { "HotelPiano", 0, 30, 2 } } }, sides = { { { "BrassPalm", -6 }, { "NightTable", 4 } }, { { "MiniBar", -5 }, { "VelvetChair", 3 } } }, corners = { "BrassPalm", "SuitcaseStack" }, chance = 0.8 },
		Office = { name = "OFFICES", inner = "Grid" },
		Cubicles = { name = "DINING ROOM", sets = { { { "SilverTrolley", -13, 0, 0, true }, { "VelvetChair", -4, -4, 0, true }, { "VelvetChair", 4, -4, 0, true }, { "SilverTrolley", 13, 0, 0, true } } }, sides = { { { "NightTable", -4 }, { "BrassPalm", 5 } }, { { "VelvetChair", 0 } } }, corners = { "BrassPalm", "NightTable" }, chance = 0.7 },
		Archive = { name = "LOST PROPERTY", sets = { double("SuitcaseStack", 5, -15, -8, 8, 15) }, corners = { "SuitcaseStack", "TallWardrobe" }, chance = 0.7 },
		Meeting = { name = "BALLROOM", sets = { { { "HotelPiano", 0, -8, 0, true }, { "VelvetChair", -10, 8, 0 }, { "VelvetChair", 10, 8, 0 } } }, sides = { { { "VelvetChair", -5 }, { "VelvetChair", 5 } }, { { "BrassPalm", -6 }, { "NightTable", 0 }, { "BrassPalm", 6 } } }, corners = { "BrassPalm", "VelvetChair" }, chance = 0.8 },
		Kitchen = { name = "KITCHEN", sets = { { { "SilverTrolley", -5, 0, 0, true }, { "SilverTrolley", 5, 0, 0, true } } }, sides = { { { "MiniBar", -5 }, { "TallWardrobe", 5 } }, { { "TallWardrobe", -4 }, { "TallWardrobe", 5 } }, { { "SilverTrolley", 0 } } }, corners = { "CleaningCart" }, chance = 0.8 },
		Copy = { name = "LAUNDRY", sets = { { { "CleaningCart", -7, 0, 0, true }, { "CleaningCart", 7, 0, 2, true } } }, sides = { { { "TallWardrobe", 0 } } }, corners = { "SuitcaseStack" }, chance = 0.8 },
		Payroll = { name = "THE MANAGER", sets = { { { "ReceptionLong", 0, 0, 0, true } } }, sides = { { { "KeyWall", 0 } }, { { "MarbleHearth", 0 } } }, corners = { "BrassPalm", "VelvetChair" }, chance = 0.9 },
		Annex = { name = "BREAKFAST", inner = "Stub", sides = { { { "SilverTrolley", -5 }, { "VelvetChair", 3 } } }, corners = { "BrassPalm", "NightTable" }, chance = 0.9 },
		Partition = { name = "SUITES", inner = "Split", sides = { { { "QuiltBed", -6 }, { "TallWardrobe", 6 } }, { { "VelvetChair", -5 }, { "MarbleHearth", 5 } } }, corners = { "BrassPalm", "SuitcaseStack" }, chance = 0.8 },
		Storage = { name = "LINEN ROOM", sides = { { { "CleaningCart", -7 }, { "TallWardrobe", 3 } } }, corners = { "SuitcaseStack" }, chance = 1 },
		Server = { name = "LUGGAGE ROOM", sides = { { { "LuggageTrolley", -6 }, { "SuitcaseStack", 4 } } }, corners = { "SuitcaseStack" }, chance = 1 },
		Access = { name = "STAFF STAIRS", inner = "Blank", corners = { "CleaningCart" }, chance = 0.4 },
		Guest = { name = "GUEST ROOM", sets = { { { "QuiltBed", 0, 0, 0, true }, { "NightTable", 8, -4, 0 }, { "MiniBar", -8, -4, 0 } } }, sides = { { { "VelvetChair", -6 }, { "TallWardrobe", 5 } }, { { "TallWardrobe", -5 }, { "SuitcaseStack", 6 } } }, corners = { "BrassPalm", "SuitcaseStack" }, chance = 1 },
	} },
	Airport = { id = "Airport", belts = true, tries = 128, upstairs = { "Payroll", "Kitchen" }, single = { Gate = true, Storage = true, Server = true }, extra = { "Gate", "Gate", "Gate", "Gate" }, locked = "Gate", standIn = true, rooms = {
		Entrance = { name = "CHECK-IN", sets = { { { "RopePosts", -32, 1.5, 0 }, { "RopePosts", 32, 1.5, 0 }, { "RopePosts", -32, -3, 0 }, { "RopePosts", 32, -3, 0 }, { "BrassPalm", -22, 12, 0 }, { "BrassPalm", 22, 12, 0 } } }, sides = { { { "CheckInDesk", -7 }, { "CheckInDesk", 7 }, { "RopePosts", -7, 0, 10 }, { "RopePosts", 7, 0, 10 } }, { { "CheckInDesk", -7 }, { "CheckInDesk", 7 }, { "RopePosts", 0, 0, 10 } } }, corners = { "LuggageTrolley", "TerminalBags", "BrassPalm" }, chance = 0.9 },
		Corridor = { name = "WALKWAY", sides = { { { "GateSeats", -6 }, { "BrassPalm", 4 }, { "NightTable", 9 } }, { { "LuggageCart", -10, 1 }, { "GateSeats", 4 }, { "BrassPalm", 14 } }, { { "TerminalBags", -8 }, { "RopePosts", 6 } }, { { "PostcardRack", -8 }, { "GateSeats", 2 }, { "LuggageTrolley", 13 } } } },
		Hall = { name = "BAGGAGE HALL", great = { { "BaggageTower", 0, 40 }, { "BaggageTug", -33, 30, 0, true }, { "BaggageCart", -33, 43, 0, true }, { "TerminalBags", 33, 74, 2, true }, { "TerminalBags", -33, 74, 2, true }, { "LuggageCart", 34, 7, 0, true }, { "BaggageCart", -34, 7, 0, true }, { "TerminalBags", 34, 50, 1, true }, { "SuitcaseStack", -6, 76, 2, true }, { "LuggageTrolley", 6, 76, 2, true }, { "SuitcaseStack", 6, 5, 0, true }, { "LuggageCart", -34, 56, 0, true }, { "BaggageTug", 33, 36, 0, true } } },
		Waiting = { name = "GATE LOUNGE", sets = { join(rows("GateSeats", 0, -18, -7.5, 7.5), rows("GateSeats", 0, -9, -7.5, 7.5), rows("GateSeats", 0, 0, -7.5, 7.5), rows("GateSeats", 0, 9, -7.5, 7.5), rows("GateSeats", 0, 18, -7.5, 7.5), { { "NightTable", -16.5, -9, 0 }, { "NightTable", 16.5, 0, 0 }, { "NightTable", -16.5, 9, 0 }, { "BrassPalm", 0, -25, 0 }, { "BrassPalm", 0, 25, 0 } }) }, sides = { { { "GateSeats", -4 }, { "NightTable", 5 }, { "BrassPalm", 10 } }, { { "PostcardRack", -11 }, { "GateSeats", 0 }, { "BrassPalm", 10 } }, { { "LuggageCart", -6 }, { "GateSeats", 6 } } }, corners = { "TerminalBags", "LuggageCart", "BrassPalm" }, chance = 0.9 },
		Office = { name = "SECURITY", inner = "Corner", sets = { { { "ScannerTunnel", 0, 0, 0, true }, { "MetalArch", -9.6, 0, 0, true }, { "MetalArch", 9.6, 0, 0, true }, { "RopePosts", -19, 0, 0, true }, { "RopePosts", 19, 0, 0, true }, { "RopePosts", -14.5, 7, 1 }, { "RopePosts", 14.5, 7, 1 }, { "CheckInDesk", 0, 13, 0 }, { "ScannerTunnel", 0, -24, 0 }, { "SideTable", -8, -12, 0 }, { "SideTable", 8, -12, 0 }, { "BrassPalm", 0, 31, 0 } } }, sides = { { { "RopePosts", -6, 0, 3 }, { "CheckInDesk", 7 } }, { { "TerminalBags", -8 }, { "GateSeats", 5 } }, { { "LuggageTrolley", -8 }, { "CheckInDesk", 4 } } }, corners = { "TerminalBags", "LuggageCart", "BrassPalm" }, chance = 0.9 },
		Cubicles = { name = "SWEETS AND TOYS", sets = { join(double("SweetsCabinet", 4, -14, 0, 14), { { "PostcardRack", -24, 0, 0, true }, { "PostcardRack", 24, 0, 0, true } }) }, sides = { { { "SweetsCabinet", -6 }, { "ToyShelf", 5 } }, { { "ToyShelf", -8 }, { "GiftShelf", 4 } }, { { "GiftShelf", -5 }, { "PostcardRack", 6 } } }, corners = { "LuggageCart", "BrassPalm", "BalloonCrate" }, chance = 0.7 },
		Archive = { name = "CUSTOMS", sets = { { { "CheckInDesk", -15, 0, 0, true }, { "ScannerTunnel", 0, 0, 1, true }, { "CheckInDesk", 15, 0, 0, true }, { "RopePosts", -15, 7, 0 }, { "RopePosts", 15, 7, 0 } } }, sides = { { { "TerminalBags", -6 }, { "RopePosts", 4 }, { "SuitcaseStack", 12 } }, { { "SuitcaseStack", -8 }, { "SuitcaseStack", -2 }, { "TerminalBags", 7 } }, { { "GateSeats", -4 }, { "LuggageTrolley", 7 } } }, corners = { "TerminalBags", "SuitcaseStack", "BrassPalm" }, chance = 0.9 },
		Meeting = { name = "LONG LOUNGE", sets = { join(rows("GateSeats", 2, -4.2, -14, 0, 14), rows("GateSeats", 0, 4.2, -14, 0, 14), { { "NightTable", -23, 0, 0, true }, { "NightTable", 23, 0, 0, true }, { "BrassPalm", -14, 0, 0 } }) }, sides = { { { "GateSeats", -4 }, { "BrassPalm", 6 } }, { { "LuggageCart", -4 }, { "NightTable", 4 }, { "BrassPalm", 9 } } }, corners = { "TerminalBags", "LuggageCart", "BrassPalm" }, chance = 0.9 },
		Kitchen = { name = "CAFE", sets = { join(rows("SideTable", 0, -10, -11, 11), rows("SideTable", 0, 10, -11, 11), rows("SchoolChair", 0, -13.3, -11, 11), rows("SchoolChair", 2, 13.3, -11, 11), rows("SchoolChair", 1, 10, -15.8), rows("SchoolChair", 3, 10, 15.8), rows("SchoolChair", 1, -10, -15.8), rows("SchoolChair", 3, -10, 15.8)) }, sides = { { { "SweetsCabinet", 0 } }, { { "CanteenCounter", 0 } }, { { "NightTable", -3 }, { "BrassPalm", 3 } } }, corners = { "SweetsCabinet", "SweetsCabinet", "BrassPalm", "NightTable" }, chance = 0.9 },
		Copy = { name = "HAT SHOP", sets = { { { "PostcardRack", -11, -10, 0, true }, { "PostcardRack", 11, 10, 2, true }, { "RopePosts", 11, -10, 0, true }, { "SuitcaseStack", -11, 10, 0, true } } }, sides = { { { "CoatRack", -6 }, { "GiftShelf", 5 } }, { { "SweetsCabinet", -4 }, { "CoatRack", 7 } } }, corners = { "LuggageCart", "TerminalBags", "BrassPalm" }, chance = 0.8 },
		Payroll = { name = "CONTROL ROOM", sides = { { { "StationConsole", -6 }, { "StationConsole", 4 }, { "NightTable", 12 } }, { { "GateSeats", -4 }, { "CoatRack", 7 } } }, corners = { "TerminalBags", "BrassPalm", "NightTable" }, chance = 0.8 },
		Annex = { name = "TRANSIT", inner = "Stub", sides = { { { "GateSeats", -5 }, { "NightTable", 4 }, { "BrassPalm", 9 } }, { { "LuggageCart", -6 }, { "TerminalBags", 6 } }, { { "SuitcaseStack", -8 }, { "GateSeats", 2 } } }, corners = { "TerminalBags", "BrassPalm" }, chance = 0.9 },
		Partition = { name = "CARGO", inner = "Split", sides = { { { "BaggageCart", -7, 1 }, { "TerminalBags", 5 }, { "SuitcaseStack", 13 } }, { { "BaggageTug", -5, 1 }, { "ArtCrates", 6 }, { "SuitcaseStack", 13 } }, { { "TerminalBags", -7 }, { "TerminalBags", 7 } } }, corners = { "BaggageCart", "ArtCrates" }, chance = 0.9 },
		Storage = { name = "LOST PROPERTY", sides = { { { "TerminalBags", -9 }, { "SuitcaseStack", 0 }, { "LuggageCart", 8 } }, { { "SuitcaseStack", -8 }, { "TerminalBags", 1 }, { "CoatRack", 11 } } }, corners = { "TerminalBags", "SuitcaseStack" }, chance = 1 },
		Server = { name = "STAFF ROOM", sets = { { { "SideTable", 0, 0, 0, true }, { "SchoolChair", 0, 3.3, 2, true }, { "SchoolChair", 0, -3.3, 0, true } } }, sides = { { { "GateSeats", -4 }, { "NightTable", 6 } }, { { "SchoolLockers", 0 } }, { { "SweetsCabinet", -4 }, { "CoatRack", 7 } } }, corners = { "LuggageCart", "BrassPalm" }, chance = 0.9 },
		Access = { name = "SERVICE WAY", inner = "Blank", corners = { "TerminalBags" }, chance = 0.5 },
		Gate = { name = "BOARDING ROOM", sets = { { { "GateSeats", -9, -9, 0, true }, { "GateSeats", 9, -9, 0, true }, { "GateSeats", -9, 0, 0, true }, { "GateSeats", 9, 0, 0, true }, { "GateSeats", -9, 9, 0, true }, { "GateSeats", 9, 9, 0, true } } }, sides = { { { "NightTable", -4 }, { "BrassPalm", 4 } }, { { "PostcardRack", -6 }, { "LuggageCart", 6 } }, { { "TerminalBags", -4 }, { "NightTable", 6 } } }, corners = { "NightTable", "BrassPalm", "TerminalBags" }, chance = 0.9 },
	} },
	-- Its deep basin, tower and chair stand where Maze puts them, the sauna at a wall without an opening. Canals run through the middle of the rooms.
	Pool = { id = "Pool", basin = true, tries = 128, single = { Storage = true }, standIn = true, rooms = {
		Entrance = { name = "TICKET HALL", sets = { { { "TubPalm", -52, -12, 0 }, { "TubPalm", 52, -12, 0 }, { "PoolBench", -44, 17.5, 2 }, { "PoolBench", 44, 17.5, 2 }, { "TowelRail", -33, -17.5, 0 }, { "TowelRail", 33, -17.5, 0 } } }, sides = { { { "PoolLockers", -6 }, { "PoolBench", 6 } }, { { "PoolLockers", 0 } } }, corners = { "SwimRing", "TubPalm" }, chance = 0.6 },
		Corridor = { name = "TILED PASSAGE", sides = { { { "PoolBench", -8 }, { "TowelRail", 6 } }, { { "ShowerColumn", -10 }, { "ShowerColumn", 0 }, { "ShowerColumn", 10 } }, { { "PoolLockers", -5 }, { "PoolBench", 8 } }, { { "SwimRing", -11 }, { "TowelRail", -3 }, { "PoolBench", 8 } } } },
		Hall = { name = "DEEP BASIN", fixed = true },
		Waiting = { name = "WAVE HALL", sets = { { { "WaveMachine", 0, -34.8, 0, true } }, { { "WaveMachine", 0, 34.8, 2, true } } }, sides = { { { "PoolBench", -9 }, { "TubPalm", 8 } }, { { "TowelRail", -8 }, { "PoolBench", 5 } }, { { "PoolBench", 0 }, { "SwimRing", 10 } } }, corners = { "TubPalm", "SwimRing" }, chance = 0.8 },
		Office = { name = "SHOWER HALL", inner = "Corner", sets = { { { "ShowerColumn", -9, -9, 0 }, { "ShowerColumn", 9, -9, 0 }, { "ShowerColumn", -9, 9, 0 }, { "ShowerColumn", 9, 9, 0 }, { "ShowerColumn", -9, -28, 0 }, { "ShowerColumn", 9, -28, 0 }, { "ShowerColumn", -9, 28, 0 }, { "ShowerColumn", 9, 28, 0 } } }, sides = { { { "ShowerColumn", -9 }, { "ShowerColumn", 9 } }, { { "TowelRail", -6 }, { "PoolBench", 6 } }, { { "PoolLockers", 0 } } }, corners = { "TubPalm", "TowelRail" }, chance = 0.7 },
		Cubicles = { name = "TOWEL ROOM", sides = { { { "TowelRail", -8 }, { "TowelRail", 2 }, { "SwimRing", 11 } }, { { "PoolBench", -6 }, { "TowelRail", 6 } } }, corners = { "TubPalm", "SwimRing" }, chance = 0.8 },
		Archive = { name = "LOCKER ROOM", sides = { { { "PoolLockers", -6 }, { "PoolLockers", 6 } }, { { "PoolLockers", -6 }, { "PoolBench", 8 } } }, corners = { "TowelRail", "SwimRing" }, chance = 0.8 },
		Meeting = { name = "PALM HALL", sides = { { { "TubPalm", -10 }, { "PoolBench", 3 } }, { { "TubPalm", 9 }, { "PoolBench", -4 } } }, corners = { "TubPalm" }, chance = 1 },
		Kitchen = { name = "ICE CREAM", sides = { { { "IceKiosk", 0 } }, { { "PoolBench", -6 }, { "TubPalm", 7 } } }, corners = { "TubPalm", "SwimRing" }, chance = 0.7 },
		Copy = { name = "SAUNA", sides = { { { "PoolBench", -6 }, { "TowelRail", 6 } }, { { "TowelRail", 0 } } }, corners = { "TowelRail" }, chance = 0.6 },
		Payroll = { name = "FIRST AID", sides = { { { "PoolBench", -5 }, { "PoolLockers", 7 } }, { { "TowelRail", -6 }, { "PoolBench", 5 } } }, corners = { "TubPalm", "SwimRing" }, chance = 0.8 },
		Annex = { name = "FOOT BATH", inner = "Stub", sides = { { { "PoolBench", -6 }, { "ShowerColumn", 6 } }, { { "TowelRail", -5 }, { "TubPalm", 7 } } }, corners = { "SwimRing", "TubPalm" }, chance = 0.8 },
		Partition = { name = "SWIMMING CLUB", inner = "Split", sides = { { { "PoolLockers", -7 }, { "PoolBench", 6 } }, { { "PoolBench", -7 }, { "TubPalm", 7 } }, { { "SwimRing", -7 }, { "SwimRing", 0 }, { "TowelRail", 8 } } }, corners = { "TubPalm", "SwimRing" }, chance = 0.8 },
		Storage = { name = "RING STORE", sides = { { { "SwimRing", -8 }, { "SwimRing", 0 }, { "SwimRing", 8 } }, { { "PoolLockers", 0 } } }, corners = { "SwimRing" }, chance = 1 },
		Server = { name = "FILTER ROOM", sides = { { { "PoolLockers", -6 }, { "TowelRail", 6 } } }, corners = { "SwimRing", "TowelRail" }, chance = 1 },
		Access = { name = "STAFF WAY", inner = "Blank", corners = { "SwimRing" }, chance = 0.5 },
	} },
	-- Three decks. The ballroom goes through all of them: the gallery lies over it and the hold under it, see Backrooms/Ship.
	Cruise = { id = "Cruise", tries = 128, standIn = true, rooms = {
		Entrance = { name = "GANGWAY HALL", sets = { { { "SuitcasePair", -44, 14, 0 }, { "SuitcasePair", 46, 12, 1 }, { "LuggageTrolley", 42, -14, 0 }, { "BrassPalm", -54, -14, 0 } } }, sides = { { { "BrassRail", -6 }, { "VelvetChair", 7 } }, { { "LuggageTrolley", -7 }, { "BrassRail", 6 } } }, corners = { "BrassPalm", "SuitcaseStack" }, chance = 0.7 },
		Corridor = { name = "CABIN DECK", sides = { { { "BrassRail", 0 } }, { { "BrassRail", -7 }, { "NightTable", 7 } }, { { "SuitcasePair", -12 }, { "BrassRail", 2 } }, { { "BrassRail", 5 }, { "CleaningCart", -10 } } } },
		Hall = { name = "BALLROOM", clear = true, fixed = true, great = { { "GrandStairs", 0, 25 }, { "ShipColumn", -31, 8 }, { "ShipColumn", 31, 8 }, { "ShipColumn", -32, 73 }, { "ShipColumn", 32, 73 }, { "HotelPiano", 0, 74, 2 }, { "VelvetChair", -37, 42, 1, true }, { "VelvetChair", 37, 42, 3, true }, { "BrassPalm", -37, 35, 1, true }, { "BrassPalm", 37, 35, 3, true }, { "SilverTrolley", -36.5, 27, 1, true }, { "VelvetChair", 37, 28, 3, true } } },
		Waiting = { name = "SHOW STAGE", low = true, great = { { "ShowStage", 0, 8.8 }, { "ShipColumn", -30, 30, 0, true }, { "ShipColumn", 30, 30, 0, true }, { "VelvetChair", -10, 34, 2, true }, { "VelvetChair", 0, 34, 2, true }, { "VelvetChair", 10, 34, 2, true }, { "VelvetChair", -10, 43, 2, true }, { "VelvetChair", 0, 43, 2, true }, { "VelvetChair", 10, 43, 2, true } }, sides = { { { "BrassRail", 0 } }, { { "VelvetChair", -6 }, { "NightTable", 0 }, { "VelvetChair", 6 } } }, corners = { "BrassPalm" }, chance = 0.7 },
		Office = { name = "BUFFET", sets = { { { "BuffetTable", 0, -13, 0, true }, { "BuffetTable", 0, 13, 2, true }, { "DumbWaiter", 0, -37.6, 0, true }, { "ShipColumn", -30, 0, 0 }, { "ShipColumn", 30, 0, 0 }, { "SilverTrolley", 0, 0, 1 } } }, sides = { { { "BrassRail", 0 } }, { { "SideTable", -6 }, { "VelvetChair", 3 } }, { { "SilverTrolley", -7 }, { "MiniBar", 6 } } }, corners = { "BrassPalm", "SilverTrolley" }, chance = 0.7 },
		Cubicles = { name = "CABINS", sets = { { { "QuiltBed", -15, 0, 0, true }, { "QuiltBed", 15, 0, 0, true }, { "NightTable", -6, -3, 0 }, { "NightTable", 6, -3, 0 } } }, sides = { { { "TallWardrobe", -5 }, { "SuitcasePair", 5 } }, { { "BrassRail", 0 } }, { { "VelvetChair", -6 }, { "MiniBar", 5 } } }, corners = { "SuitcaseStack", "TowelSwans" }, chance = 0.8 },
		Archive = { name = "FIRST CLASS", sets = { { { "QuiltBed", 0, 0, 0, true }, { "NightTable", -8, -3, 0 }, { "NightTable", 8, -3, 0 }, { "VelvetChair", -17, 0, 1 }, { "VelvetChair", 17, 0, 3 } } }, sides = { { { "TallWardrobe", -7 }, { "MiniBar", 6 } }, { { "BrassRail", 0 } } }, corners = { "BrassPalm", "TowelSwans", "SuitcaseStack" }, chance = 0.9 },
		Meeting = { name = "PURSER", track = true, sides = { { { "BrassRail", 0 } }, { { "TallWardrobe", -7 }, { "NightTable", 2 } }, { { "VelvetChair", 0 } } }, corners = { "SuitcasePair", "NightTable" }, chance = 0.5 },
		Kitchen = { name = "GALLEY", sets = { { { "CanteenCounter", 0, 0, 0, true } } }, sides = { { { "SilverTrolley", -7 }, { "MiniBar", 5 } }, { { "ShipWasher", -5 }, { "SilverTrolley", 6 } } }, corners = { "ShipCrate", "SilverTrolley" }, chance = 0.7 },
		Copy = { name = "LAUNDRY", sets = { { { "TowelSwans", -11, 0, 0, true }, { "TowelSwans", 11, 0, 0, true } } }, sides = { { { "ShipWasher", -7 }, { "ShipWasher", 0 }, { "ShipWasher", 7 } }, { { "CleaningCart", -6 }, { "ShipWasher", 6 } } }, corners = { "CleaningCart", "TowelSwans" }, chance = 0.6 },
		Payroll = { name = "SICK BAY", sets = { { { "QuiltBed", 0, 0, 0, true }, { "NightTable", 8, -3, 0 } } }, sides = { { { "BrassRail", 0 } }, { { "TallWardrobe", -5 }, { "VelvetChair", 5 } } }, corners = { "NightTable", "BrassPalm" }, chance = 0.8 },
		Annex = { name = "CABIN", inner = "Stub", sides = { { { "QuiltBed", -4 }, { "NightTable", 5 } }, { { "TallWardrobe", -5 }, { "SuitcasePair", 5 } }, { { "BrassRail", 0 } } }, corners = { "TowelSwans", "SuitcaseStack" }, chance = 0.7 },
		Partition = { name = "SECOND CLASS", inner = "Split", sides = { { { "QuiltBed", -5 }, { "NightTable", 4 } }, { { "TallWardrobe", -4 }, { "SuitcaseStack", 6 } }, { { "BrassRail", 0 } } }, corners = { "SuitcasePair", "TowelSwans" }, chance = 0.8 },
		Storage = { name = "LINEN", sides = { { { "ShipWasher", -8 }, { "TowelSwans", 2 } }, { { "CleaningCart", -5 }, { "TallWardrobe", 6 } } }, corners = { "TowelSwans", "CleaningCart" }, chance = 1 },
		Server = { name = "SHIP'S LOCKER", sides = { { { "ShipCrate", -7 }, { "SuitcasePair", 4 } }, { { "ShipCrate", 0 } } }, corners = { "ShipCrate", "SuitcaseStack" }, chance = 1 },
		Access = { name = "CREW ONLY", inner = "Blank", corners = { "CleaningCart" }, chance = 0.5 },
	}, decks = {
		[-1] = { over = "Hold", pins = { { "Engine", 2, 2 } }, long = { "Cubicles", "Partition", "Archive" }, small = { "Kitchen", "Copy", "Annex" }, rooms = {
			Corridor = { name = "PIPE PASSAGE", sides = { { { "ShipGauges", 0 } }, { { "BrassRail", 0 } }, { { "ShipCrate", -9 }, { "BrassRail", 5 } } } },
			Hold = { name = "HOLD", low = true, fixed = true, great = { { "ShipHatch", 0, 25 }, { "ShipPump", 0, 77, 2 }, { "DumbWaiter", -37.6, 40, 1 }, { "ShipCrate", -30, 8, 0 }, { "ShipCrate", 30, 8, 1 }, { "ShipCrate", 30, 72, 0, true }, { "SuitcaseStack", -33, 73, 2, true }, { "ShipColumn", -14, 46, 0 }, { "ShipColumn", 14, 46, 0 }, { "SuitcasePair", 36, 40, 3, true } } },
			Engine = { name = "ENGINE ROOM", sets = { { { "ShipEngine", 0, -11, 2, true }, { "ShipEngine", 0, 11, 0, true }, { "ShipPump", 0, -37.2, 0, true }, { "ShipGauges", 0, 37.6, 2, true }, { "ShipGauges", -37.6, 0, 1, true }, { "ShipGauges", 37.6, 0, 3, true } } }, corners = { "ShipCrate" }, chance = 0.4 },
			Cubicles = { name = "CREW BUNKS", sets = { { { "QuiltBed", -15, 0, 0, true }, { "QuiltBed", 15, 0, 0, true } } }, sides = { { { "TallWardrobe", -5 }, { "SuitcasePair", 5 } }, { { "BrassRail", 0 } } }, corners = { "ShipCrate", "SuitcaseStack" }, chance = 0.7 },
			Archive = { name = "FREIGHT", sets = { { { "ShipCrate", -12, 0, 0, true }, { "ShipCrate", 12, 0, 1, true } } }, sides = { { { "ShipCrate", -7 }, { "SuitcaseStack", 4 } }, { { "BrassRail", 0 } } }, corners = { "ShipCrate", "SuitcaseStack" }, chance = 0.7 },
			Partition = { name = "COAL STORE", inner = "Split", sides = { { { "ShipCrate", -8 }, { "ShipCrate", 6 } }, { { "ShipGauges", 0 } } }, corners = { "ShipCrate" }, chance = 0.6 },
			Kitchen = { name = "POTATO ROOM", sides = { { { "ShipCrate", -6 }, { "ShipCrate", 6 } }, { { "BrassRail", 0 } } }, corners = { "ShipCrate", "SilverTrolley" }, chance = 0.7 },
			Copy = { name = "BOILER ROOM", sides = { { { "ShipGauges", 0 } }, { { "ShipWasher", -5 }, { "BrassRail", 6 } } }, corners = { "ShipCrate" }, chance = 0.6 },
			Annex = { name = "MAIL ROOM", inner = "Stub", sides = { { { "SuitcaseStack", -7 }, { "SuitcasePair", 0 }, { "SuitcaseStack", 7 } }, { { "BrassRail", 0 } } }, corners = { "SuitcaseStack", "ShipCrate" }, chance = 0.8 },
			Storage = { name = "LIFE JACKETS", sides = { { { "ShipCrate", -6 }, { "TallWardrobe", 5 } } }, corners = { "ShipCrate", "SuitcaseStack" }, chance = 1 },
		} },
		[1] = { over = "Gallery", pins = { { "Sundeck", 2, 2 }, { "Bridge", 2, 1 }, { "Funnels", 2, 1 }, { "Boats", 2, 1 } }, long = { "Cubicles", "Archive" }, small = { "Copy", "Annex" }, rooms = {
			Corridor = { name = "PROMENADE", sides = { { { "ShipDeckChair", -5 }, { "ShipDeckChair", 1 } }, { { "BrassRail", 0 } }, {} } },
			Gallery = { name = "GALLERY", low = true, fixed = true, great = { { "ShipVoid", 0, 40 } } },
			Sundeck = { name = "SUN DECK", sets = { { { "SunPool", 0, 0, 0, true }, { "ShipDeckChair", -9, -21, 0 }, { "ShipDeckChair", -3, -21, 0 }, { "ShipDeckChair", 3, -21, 0 }, { "ShipDeckChair", 9, -21, 0 }, { "ShipDeckChair", -9, 21, 2 }, { "ShipDeckChair", -3, 21, 2 }, { "ShipDeckChair", 3, 21, 2 }, { "ShipDeckChair", 9, 21, 2 } } }, corners = { "BrassPalm" }, chance = 0.9 },
			Bridge = { name = "BRIDGE", sets = { { { "ShipBridge", 0, 0, 0, true } } } },
			Boats = { name = "LIFEBOATS", sets = { { { "Lifeboat", 0, 0, 0, true } } }, corners = { "ShipCrate" }, chance = 0.4 },
			Funnels = { name = "FUNNEL DECK", sets = { { { "ShipFunnel", 0, -10, 0, true } } } },
			Cubicles = { name = "GAMES DECK", sides = { { { "ShipDeckChair", -5 }, { "ShipDeckChair", 1 } }, { { "BrassRail", 0 } } }, corners = { "ShipCrate", "BrassPalm" }, chance = 0.6 },
			Archive = { name = "TERRACE", sets = { { { "SideTable", -12, 0, 0 }, { "SideTable", 12, 0, 0 } } }, sides = { { { "ShipDeckChair", -4 }, { "ShipDeckChair", 4 } }, { { "BrassRail", 0 } } }, corners = { "BrassPalm" }, chance = 0.8 },
			Copy = { name = "TOWEL DECK", sides = { { { "ShipDeckChair", -6 }, { "TowelSwans", 3 } }, { { "BrassRail", 0 } } }, corners = { "TowelSwans", "ShipCrate" }, chance = 0.7 },
			Annex = { name = "LOOKOUT", sides = { { { "ShipDeckChair", 0 } }, { { "BrassRail", 0 } } }, corners = { "BrassPalm" }, chance = 0.6 },
			Storage = { name = "DECK STORE", sides = { { { "ShipCrate", -5 }, { "ShipCrate", 5 } } }, corners = { "ShipCrate", "TowelSwans" }, chance = 1 },
		} },
	} },
} :: { [string]: Theme }

-- The tall halls, see shared/Halls. They take the place of the old big room, which stays for the game outside Studio while the models of
-- a hall are missing.
local old: { [string]: Room } = {}
for id in Halls.List do
	old[id] = Themes.List[id].rooms.Hall
	Themes.List[id].rooms.Hall = Halls.role(id)
end

function Themes.plain(id: string): Theme
	local theme = Themes.List[id]
	if not old[id] then
		return theme
	end
	local copy, rooms = table.clone(theme), table.clone(theme.rooms)
	rooms.Hall = old[id]
	copy.rooms = rooms
	return copy
end

return Themes
