--!strict
-- What stands in the airport, in the form of OpenPieces. Written by hand while the models are being made: names and sizes are those of the
-- table in docs/plans/MORE_WORDS.md, so a model that is built to them drops in without a change here. Once scripts/open_pieces.py
-- knows a piece, its row there wins. Sizes in studs: w wide, d deep, h high, the front looks along +Z.
-- solids: middle x, y, z and size x, y, z. They stop people, and until there is a model they are what one sees.
-- Belts, carousel, hatches, gates and arches are no furniture, Maps/BaggageHall builds them with the sizes in Airport.
return {
	-- The landmark. Its foot is an octagon, so that the carousel goes round it without a corner in the way.
	BaggageTower = { w = 24, d = 24, h = 34, class = "Fixed", made = "Metal", color = "B9843A", solids = {
		{ 0, 3, 0, 24, 6, 10 }, { 0, 3, 0, 10, 6, 24 }, { 0, 3, 0, 18, 6, 18 }, { 0, 14, 0, 13, 16, 13 }, { 0, 11, 0, 18, 1.2, 18 }, { 0, 17, 0, 18, 1.2, 18 }, { 0, 25, 0, 20, 6, 20 }, { 0, 31, 0, 12, 6, 12 },
	} },
	CheckInDesk = { w = 13, d = 6, h = 7, class = "Firm", made = "Metal", color = "2E7F86", solids = { { -1.5, 2.1, 1, 10, 4.2, 3.4 }, { 5, 0.7, 0, 3, 1.4, 6 }, { -1.5, 5.6, -2.4, 9, 2.8, 0.8 } } },
	FlapBoard = { w = 26, d = 2.5, h = 12, class = "Tall", made = "Metal", color = "26323F", solids = { { 0, 7.5, 0, 26, 9, 2.5 }, { -11, 1.5, 0, 1.4, 3, 1.6 }, { 11, 1.5, 0, 1.4, 3, 1.6 } } },
	ScannerTunnel = { w = 9, d = 15, h = 8, class = "Firm", made = "Metal", color = "8C98A6", solids = { { 0, 1.5, 0, 6, 3, 15 }, { -3.9, 4, 0, 1.2, 8, 7 }, { 3.9, 4, 0, 1.2, 8, 7 }, { 0, 7.5, 0, 9, 1, 7 } } },
	GateSeats = { w = 13, d = 4, h = 5, class = "Firm", made = "Cloth", color = "1F5F73", solids = { { 0, 1.3, 0.4, 13, 2.2, 3.2 }, { 0, 3.6, -1.5, 13, 2.8, 1 } } },
	BoardingBridge = { w = 12, d = 26, h = 12, class = "Fixed", made = "Metal", color = "C9CED2", solids = { { -5.6, 6, 0, 0.8, 12, 26 }, { 5.6, 6, 0, 0.8, 12, 26 }, { 0, 11.6, 0, 12, 0.8, 26 } } },
	OldAirliner = { w = 74, d = 60, h = 24, class = "Fixed", made = "Metal", color = "D8DCDD", solids = { { 0, 9, 0, 11, 11, 60 }, { 0, 8, 4, 74, 1.6, 13 }, { 0, 18, -26, 1.6, 12, 8 }, { 0, 14, -27, 26, 1, 6 } } },
	BaggageTug = { w = 7, d = 11, h = 7, class = "Firm", made = "Metal", color = "D9A52E", solids = { { 0, 2, 0, 7, 3, 11 }, { 0, 5, -2.5, 6, 3.6, 5 } } },
	BaggageCart = { w = 6, d = 10, h = 5, class = "Light", made = "Metal", color = "5B7C84", solids = { { 0, 1.4, 0, 6, 1, 10 }, { 0, 3.3, 0, 5, 3, 8 } } },
	StairTruck = { w = 8, d = 20, h = 15, class = "Tall", made = "Metal", color = "E0DCCB", solids = { { 0, 2.2, 0, 8, 3.4, 20 }, { 0, 5.4, 7, 7, 3.6, 5 }, { 0, 6.5, -1, 5, 5, 8 }, { 0, 10, -7, 5, 10, 6 } } },
	-- Called LuggagePile on the sheet, but the desert has a piece of that name and pieces are found by name.
	TerminalBags = { w = 9, d = 6, h = 7, class = "Light", made = "Cloth", color = "9A5A3C", solids = { { 0, 1.5, 0, 9, 3, 6 }, { -0.8, 4.2, 0, 6.5, 2.6, 4.6 }, { 0.6, 6.2, 0, 3.6, 1.6, 3 } } },
	LuggageCart = { w = 5, d = 9, h = 7, class = "Light", made = "Metal", color = "B68A47", solids = { { 0, 0.9, 0, 5, 0.8, 9 }, { 0, 2.8, 0.6, 4.4, 3, 6.4 }, { 0, 4, -4.1, 5, 6, 0.6 } } },
	SweetsCabinet = { w = 12, d = 4, h = 10, class = "Tall", made = "Glass", color = "E58FA8", solids = { { 0, 5, 0, 12, 10, 4 } } },
	RopePosts = { w = 9, d = 1.5, h = 4.5, class = "Light", made = "Metal", color = "C99B3A", solids = { { -4, 2.2, 0, 0.9, 4.4, 0.9 }, { 4, 2.2, 0, 0.9, 4.4, 0.9 }, { 0, 3.3, 0, 7.4, 0.5, 0.3 } } },
	ControlDesk = { w = 13, d = 7, h = 7, class = "Fixed", made = "Metal", color = "3E6670", solids = { { 0, 2, 0.4, 13, 4, 5.4 }, { 0, 5.4, -2.8, 13, 3.2, 1.2 } } },
} :: { [string]: any }
