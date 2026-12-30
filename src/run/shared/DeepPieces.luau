--!strict
-- What stands in the cavern and in the graveyard. Written by hand while the models are still being made: the names and the sizes are final,
-- so a model that is built to them drops in without a change here. The pieces of the graveyard have the same form as in OpenPieces, and once
-- scripts/open_pieces.py knows them, its rows win. Sizes in studs: w wide, d deep, h high, the front looks along +Z.
local SHELL = 17 -- how high the walls of a safe building are

-- A building of one square with a narrow door, as in every open place. more: what else is solid about it.
local function house(w: number, d: number, h: number, made: string, color: string, more: { { number } }): any
	local solids = {
		{ 0, -0.15, 0, 38, 0.5, 38 }, { 0, SHELL / 2, -18.5, 38, SHELL, 1 }, { 0, SHELL + 0.3, 0, 38, 0.6, 38 },
		{ -18.5, SHELL / 2, -2.5, 1, SHELL, 31 }, { 18.5, SHELL / 2, -2.5, 1, SHELL, 31 },
		{ -11, SHELL / 2, 13.5, 16, SHELL, 1 }, { 11, SHELL / 2, 13.5, 16, SHELL, 1 }, { 0, 12.8, 13.5, 6, 8.4, 1 },
	}
	for _, box in more do
		table.insert(solids, box)
	end
	return { w = w, d = d, h = h, class = "Fixed", made = made, color = color, solids = solids }
end

-- One solid box, a little smaller than the model.
local function open(w: number, d: number, h: number, class: string, made: string, color: string, core: { number }?): any
	return { w = w, d = d, h = h, class = class, made = made, color = color, solids = { core or { 0, h * 0.48, 0, w * 0.88, h * 0.96, d * 0.84 } } }
end

local function room(w: number, d: number, h: number, class: string, made: string, color: string): any
	return { w = w, d = d, h = h, class = class, made = made, color = color }
end

return {
	-- Cavern: visitors
	CaveTicketHut = room(9, 7, 11, "Tall", "Wood", "B0683A"), CaveHelmetRack = room(8, 3, 7, "Tall", "Wood", "E0A63A"), CaveRopeFence = room(10, 1.6, 4, "Light", "Wood", "8A5C42"),
	CaveWorkLamp = room(3.4, 3.4, 8, "Light", "Metal", "E0A63A"), CaveSignpost = room(3, 3, 8.5, "Light", "Wood", "7A5236"), CaveSouvenirs = room(14, 4, 8, "Tall", "Wood", "9C6237"),
	-- Cavern: what grew there
	DripColumn = room(6, 6, 14, "Fixed", "Stone", "A08874"), StalagmiteGroup = room(6, 6, 7.5, "Firm", "Stone", "A08874"), StalagmiteTall = room(4, 4, 10, "Tall", "Stone", "94806E"),
	FlowstoneShelf = room(14, 4, 9, "Firm", "Stone", "B39A80"), CaveBoulder = room(7, 6, 5, "Firm", "Stone", "7E746C"), StoneRubble = room(6, 5, 3.4, "Light", "Stone", "8A7E74"),
	MintMushrooms = room(5, 5, 4.6, "Light", "Plant", "5FE0B0"), GiantMushroom = room(7, 7, 11, "Tall", "Plant", "4FC79C"),
	CrystalCluster = room(6, 5, 6.5, "Firm", "Glass", "9C7BE8"), CrystalGiant = room(8, 7, 13, "Fixed", "Glass", "8A6BE0"),
	-- Cavern: the lake. The water is ankle deep and only ever as large as its room allows.
	LakeWater = room(18, 12, 0.8, "Fixed", "Stone", "1F8F97"), LakeJetty = room(14, 5, 4.6, "Firm", "Wood", "8A5C42"),
	-- Cavern: the mine
	MineCart = room(6, 9, 5.6, "Firm", "Metal", "6B6F76"), MineRails = room(6, 16, 0.6, "Fixed", "Metal", "6E5238"), MineFrame = room(14, 3, 12, "Tall", "Wood", "7A5236"),
	PickRack = room(9, 3, 7, "Tall", "Wood", "8A5C42"), MineLift = room(8, 8, 13, "Fixed", "Metal", "C9962E"), PowderCrates = room(6, 5, 5, "Light", "Wood", "B0683A"),

	-- Graveyard: buildings
	Chapel = { w = 40, d = 58, h = 56, class = "Fixed", made = "Stone", color = "8E8B92", solids = {
		{ -15.5, 10, -3, 3, 20, 44 }, { 15.5, 10, -3, 3, 20, 44 }, { 0, 10, -26.5, 34, 20, 3 }, -- the nave
		{ -13, 10, 20.5, 8, 20, 3 }, { 13, 10, 20.5, 8, 20, 3 }, { 0, 18.5, 20.5, 18, 5, 3 }, -- its front, with a gate that monsters fit through
		{ 0, 25, -3, 34, 10, 46 }, { 0, 38, 14, 13, 36, 13 }, -- the roof and the bell tower
	}, square = true },
	Mausoleum = house(44, 44, 34, "Stone", "A7A39B", { { -10.8, 6.5, 18.4, 4, 13, 4 }, { 10.8, 6.5, 18.4, 4, 13, 4 } }),
	KeepersShed = house(42, 41, 27, "Wood", "7A6048", { { -12, 2, 16.4, 8, 4, 4 } }),
	-- Graveyard: stones
	OfferingStone = open(8, 5, 4.6, "Fixed", "Stone", "9A988F", { 0, 1.7, 0, 7, 3.4, 3.8 }),
	GraveRound = open(5, 2.6, 6.2, "Firm", "Stone", "A5A39C"), GraveBroken = open(5, 3.4, 4, "Firm", "Stone", "96948D"), GraveLeaning = open(5, 3.4, 6, "Firm", "Stone", "8F9189"),
	GraveDouble = open(9, 2.8, 6.4, "Firm", "Stone", "A09D96"), StoneAngelStatue = open(7, 6, 13, "Fixed", "Stone", "B2B0A8", { 0, 6, 0, 5, 12, 4.4 }), GraveObelisk = open(5, 5, 15, "Fixed", "Stone", "8E9096", { 0, 7, 0, 4, 14, 4 }),
	-- Graveyard: the rest
	DugHole = { w = 14, d = 12, h = 7.5, class = "Fixed", made = "Paper", color = "5E4A3A", solids = { { -5, 1, 0, 3, 2, 10 }, { 5, 1, 0, 3, 2, 10 }, { 0, 1, -4.4, 8, 2, 2.4 }, { 0, 0.3, 0, 7, 0.6, 7 } } }, -- a rim of earth around a hole with a ladder in it
	GraveFence = open(13.8, 1.6, 6.6, "Tall", "Metal", "33363C", { 0, 3.1, 0, 13.2, 6.2, 0.9 }), GraveLantern = open(3.4, 3.4, 9, "Tall", "Stone", "8A8C8E", { 0, 4.3, 0, 2.2, 8.6, 2.2 }),
	BareTree = open(13.8, 12, 24, "Fixed", "Wood", "4E4038", { 0, 7, 0, 3.6, 14, 3.4 }), CypressTree = open(8, 8, 25, "Fixed", "Wood", "2F4A3C", { 0, 9, 0, 4.4, 18, 4.4 }),
	KeepersBarrow = open(5, 8, 4.2, "Light", "Wood", "7A5236"), GraveFlowers = open(3.6, 3.4, 3, "Light", "Plant", "C77BB0"), LeafHeap = open(7, 6, 2.8, "Light", "Plant", "C8763A"), StoneUrn = open(3.2, 3.2, 5, "Light", "Stone", "A7A39B"),
	-- Graveyard: only to look at
	HeatherPatch = { w = 5, d = 5, h = 1.8, class = "Light", made = "Plant", color = "8A5F8E", solids = {} }, FallenLeaves = { w = 5, d = 5, h = 0.3, class = "Light", made = "Plant", color = "C8763A", solids = {} },
	GraveHillA = { w = 44, d = 20, h = 20, class = "Fixed", made = "Stone", color = "6B6E72", solids = {} }, GraveHillB = { w = 42, d = 20, h = 16, class = "Fixed", made = "Stone", color = "74706E", solids = {} },
} :: { [string]: any }
