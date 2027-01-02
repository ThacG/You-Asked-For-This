--!strict
-- What the ground of every open place is made of. Each soil is a material slot of the terrain: a base material, the photo material that
-- replaces it once its picture is uploaded (see scripts/materials/grounds.py), and until then plain and color. tint warms the photo in the low sun. Slots 2 to 22 stay free for anything made by hand.
local MaterialService = game:GetService("MaterialService")

local Soils = {}

export type Soil = { slot: number, base: Enum.Material, variant: string, plain: Enum.Material, color: string, tint: string }
Soils.List = {
	BeachSand = { slot = 28, base = Enum.Material.Sand, variant = "BeachSand", plain = Enum.Material.Sand, color = "D8A768", tint = "FFFFFF" },
	WetSand = { slot = 29, base = Enum.Material.Ground, variant = "WetSand", plain = Enum.Material.Ground, color = "A67C50", tint = "FFFFFF" },
	DuneSand = { slot = 30, base = Enum.Material.Sand, variant = "DuneSand", plain = Enum.Material.Sand, color = "CF9C60", tint = "FFFFFF" },
	Boardwalk = { slot = 31, base = Enum.Material.Mud, variant = "Boardwalk", plain = Enum.Material.Sand, color = "BC8850", tint = "FFFFFF" },
	Rock = { slot = 32, base = Enum.Material.Rock, variant = "Rock", plain = Enum.Material.Rock, color = "8E8A86", tint = "FFFFFF" },
	ForestFloor = { slot = 33, base = Enum.Material.Ground, variant = "ForestFloor", plain = Enum.Material.Ground, color = "858A52", tint = "FFFFFF" },
	Moss = { slot = 34, base = Enum.Material.Grass, variant = "Moss", plain = Enum.Material.Grass, color = "8FB45C", tint = "FFFFFF" },
	Trail = { slot = 35, base = Enum.Material.Mud, variant = "Trail", plain = Enum.Material.Ground, color = "C79A6C", tint = "FFFFFF" },
	Leaves = { slot = 36, base = Enum.Material.LeafyGrass, variant = "Leaves", plain = Enum.Material.Ground, color = "C98A46", tint = "FFFFFF" },
	Stream = { slot = 37, base = Enum.Material.Cobblestone, variant = "Stream", plain = Enum.Material.Cobblestone, color = "455959", tint = "FFFFFF" },
	Dune = { slot = 23, base = Enum.Material.Sand, variant = "Dune", plain = Enum.Material.Sand, color = "DDA56A", tint = "FFE8BE" },
	RedSand = { slot = 24, base = Enum.Material.Ground, variant = "RedSand", plain = Enum.Material.Ground, color = "D4874E", tint = "FFE6CC" },
	Track = { slot = 25, base = Enum.Material.Mud, variant = "Track", plain = Enum.Material.Sand, color = "B9804E", tint = "FFE8C2" },
	Paving = { slot = 26, base = Enum.Material.Sandstone, variant = "Paving", plain = Enum.Material.Cobblestone, color = "D2AC7C", tint = "FFEED2" },
	Clay = { slot = 27, base = Enum.Material.Salt, variant = "Clay", plain = Enum.Material.Sand, color = "CF9A6C", tint = "FFEACA" },
	ChurchLawn = { slot = 38, base = Enum.Material.Grass, variant = "ChurchLawn", plain = Enum.Material.Grass, color = "94874A", tint = "FFFFFF" },
	DryLawn = { slot = 39, base = Enum.Material.LeafyGrass, variant = "DryLawn", plain = Enum.Material.Ground, color = "B08C4C", tint = "FFFFFF" },
	GravePath = { slot = 40, base = Enum.Material.Pavement, variant = "GravePath", plain = Enum.Material.Cobblestone, color = "A09A92", tint = "FFFFFF" },
	GraveEarth = { slot = 41, base = Enum.Material.Mud, variant = "GraveEarth", plain = Enum.Material.Ground, color = "6A5240", tint = "FFFFFF" },
	Courtyard = { slot = 42, base = Enum.Material.Cobblestone, variant = "Courtyard", plain = Enum.Material.Cobblestone, color = "7C746E", tint = "FFFFFF" },
	TownSquare = { slot = 43, base = Enum.Material.Pavement, variant = "TownSquare", plain = Enum.Material.Pavement, color = "8A817C", tint = "FFFFFF" },
	CastleYard = { slot = 49, base = Enum.Material.Mud, variant = "CastleYard", plain = Enum.Material.Ground, color = "8A7258", tint = "FFFFFF" },
	CastlePaving = { slot = 50, base = Enum.Material.Cobblestone, variant = "CastlePaving", plain = Enum.Material.Cobblestone, color = "8E857A", tint = "FFFFFF" },
	CaveRock = { slot = 44, base = Enum.Material.Rock, variant = "CaveRock", plain = Enum.Material.Rock, color = "8C6C56", tint = "FFFFFF" },
	Flowstone = { slot = 45, base = Enum.Material.Rock, variant = "Flowstone", plain = Enum.Material.Rock, color = "B8895F", tint = "FFFFFF" },
	FarmMeadow = { slot = 46, base = Enum.Material.Grass, variant = "FarmMeadow", plain = Enum.Material.Grass, color = "8C9A4A", tint = "FFFFFF" },
	CornEarth = { slot = 47, base = Enum.Material.Ground, variant = "CornEarth", plain = Enum.Material.Ground, color = "8A6A42", tint = "FFFFFF" },
	FarmTrack = { slot = 48, base = Enum.Material.Mud, variant = "FarmTrack", plain = Enum.Material.Ground, color = "A8814F", tint = "FFFFFF" },
	Snowfield = { slot = 51, base = Enum.Material.Snow, variant = "Snowfield", plain = Enum.Material.Snow, color = "DCE9F4", tint = "FFFFFF" },
	PackedSnow = { slot = 52, base = Enum.Material.Glacier, variant = "PackedSnow", plain = Enum.Material.Snow, color = "B8CBDD", tint = "FFFFFF" },
	FairGrass = { slot = 54, base = Enum.Material.LeafyGrass, variant = "FairGrass", plain = Enum.Material.LeafyGrass, color = "7C9A4E", tint = "FFFFFF" }, -- mown, so nothing stands up in it
	FairPath = { slot = 55, base = Enum.Material.WoodPlanks, variant = "FairPath", plain = Enum.Material.WoodPlanks, color = "A87950", tint = "FFFFFF" },
	Sawdust = { slot = 56, base = Enum.Material.Ground, variant = "Sawdust", plain = Enum.Material.Ground, color = "D0A266", tint = "FFFFFF" },
	LakeBed = { slot = 53, base = Enum.Material.Rock, variant = "LakeBed", plain = Enum.Material.Rock, color = "24405A", tint = "FFFFFF" },
	SugarGrass = { slot = 23, base = Enum.Material.LeafyGrass, variant = "SugarGrass", plain = Enum.Material.LeafyGrass, color = "A8D88C", tint = "FFFFFF" }, -- short, so the chocolate river can be seen from afar
	BiscuitPath = { slot = 24, base = Enum.Material.Sandstone, variant = "BiscuitPath", plain = Enum.Material.Sandstone, color = "D8A862", tint = "FFFFFF" },
	Toffee = { slot = 25, base = Enum.Material.Mud, variant = "Toffee", plain = Enum.Material.Ground, color = "C2853A", tint = "FFFFFF" },
	PinkSugar = { slot = 26, base = Enum.Material.Salt, variant = "PinkSugar", plain = Enum.Material.Sand, color = "F0B4CC", tint = "FFFFFF" },
	ChocolateBed = { slot = 27, base = Enum.Material.Ground, variant = "ChocolateBed", plain = Enum.Material.Ground, color = "4A2814", tint = "FFFFFF" },
	SeaSand = { slot = 57, base = Enum.Material.Sand, variant = "SeaSand", plain = Enum.Material.Sand, color = "BC8C5E", tint = "FFFFFF" },
	ReefRock = { slot = 58, base = Enum.Material.Rock, variant = "ReefRock", plain = Enum.Material.Rock, color = "6E7E86", tint = "FFFFFF" },
	SeaDeep = { slot = 59, base = Enum.Material.Mud, variant = "SeaDeep", plain = Enum.Material.Mud, color = "1E3A4A", tint = "FFFFFF" },
	AshGround = { slot = 60, base = Enum.Material.Basalt, variant = "AshGround", plain = Enum.Material.Basalt, color = "5A4C4A", tint = "FFFFFF" },
	BasaltStep = { slot = 61, base = Enum.Material.Slate, variant = "BasaltStep", plain = Enum.Material.Slate, color = "7A6A66", tint = "FFFFFF" },
	CinderTrack = { slot = 62, base = Enum.Material.Pebble, variant = "CinderTrack", plain = Enum.Material.Ground, color = "8A6450", tint = "FFFFFF" },
	MoonDust = { slot = 28, base = Enum.Material.Sand, variant = "MoonDust", plain = Enum.Material.Sand, color = "B6B5BC", tint = "FFFFFF" },
	MoonDark = { slot = 29, base = Enum.Material.Ground, variant = "MoonDark", plain = Enum.Material.Ground, color = "6E6D77", tint = "FFFFFF" },
	MoonTrack = { slot = 30, base = Enum.Material.Pebble, variant = "MoonTrack", plain = Enum.Material.Ground, color = "9A99A3", tint = "FFFFFF" },
} :: { [string]: Soil }

-- Which soil lies where. rest: everywhere else. zones: by the kind of room. path: the worn way from the capsule to the safe buildings.
-- edge: along the border. hills: where the land rises behind its border, if rest is paved, because nobody paves a slope. bare: nothing grows inside the safe buildings. How long grass grows is a setting of the place, scripts may not change it.
Soils.Land = {
	Beach = { rest = "BeachSand", zones = { Headland = "Rock" }, path = "Boardwalk", edge = "DuneSand", water = "WetSand" },
	Forest = { rest = "ForestFloor", bare = true, zones = { Grove = "Moss", Hollow = "Moss", Stones = "Moss", Birches = "Leaves", Camp = "Leaves" }, path = "Trail", edge = "Rock", water = "Stream" },
	Desert = { rest = "Dune", zones = { Canyon = "RedSand", Ruins = "Paving", Market = "Paving", Oasis = "Clay", Bones = "Clay", Cacti = "Clay" }, path = "Track", edge = "RedSand" },
	Graveyard = { rest = "ChurchLawn", bare = true, zones = { Rows = "DryLawn", Family = "DryLawn", Chapel = "GravePath", Plot = "GraveEarth", Angels = "GravePath" }, path = "GravePath", edge = "DryLawn" },
	Arctic = { rest = "Snowfield", bare = true, zones = { Village = "PackedSnow", Workshop = "PackedSnow", Yard = "PackedSnow", Station = "PackedSnow", Lake = "LakeBed" }, path = "PackedSnow", edge = "Snowfield" },
	Candyland = { rest = "SugarGrass", bare = true, zones = { Marsh = "Toffee", Cotton = "PinkSugar", Market = "BiscuitPath" }, path = "BiscuitPath", edge = "SugarGrass", water = "ChocolateBed" },
	Circus = { rest = "FairGrass", bare = true, zones = { Top = "Sawdust", Camp = "Trail", Parking = "Trail" }, path = "FairPath", edge = "FairGrass" },
	Farm = { rest = "FarmMeadow", bare = true, zones = { Corn = "CornEarth", Maze = "CornEarth", Pigs = "CornEarth", Pumpkins = "CornEarth", Barn = "FarmTrack" }, path = "FarmTrack", edge = "FarmMeadow" },
	Castle = { rest = "CastleYard", bare = true, zones = { Entrance = "Moss", Bank = "Moss", Keep = "CastlePaving", Market = "CastlePaving", Forge = "CastlePaving" }, path = "CastlePaving", edge = "Moss", water = "Stream" },
	City = { rest = "Courtyard", zones = { Entrance = "TownSquare", Fountain = "TownSquare", Cinema = "TownSquare" }, path = "TownSquare", edge = "Courtyard" }, -- the streets are parts, see Maps/Streets
	Cavern = { rest = "CaveRock", zones = { Flow = "Flowstone" }, path = "Stream", edge = "CaveRock" }, -- walls and roof, see Maps/Rock
	Underwater = { rest = "SeaSand", bare = true, zones = { Coral = "ReefRock", Temple = "ReefRock", Office = "ReefRock", Clams = "SeaSand" }, path = "SeaSand", edge = "SeaDeep" },
	Jungle = { rest = "FairGrass", zones = { Temple = "ForestFloor", Ruins = "ForestFloor", Camp = "Leaves", Jeep = "Leaves" }, path = "Trail", edge = "Rock", water = "Stream", bare = true },
	Volcano = { rest = "AshGround", zones = { Steps = "BasaltStep", Heads = "BasaltStep", Pumps = "CinderTrack", Rails = "CinderTrack", Entrance = "CinderTrack" }, path = "CinderTrack", edge = "AshGround", bare = true },
	Moon = { rest = "MoonDust", zones = { Plain = "MoonDark", Crystal = "MoonDark", Garage = "MoonTrack", Entrance = "MoonTrack" }, path = "MoonTrack", edge = "MoonDark", bare = true },
	Zoo = { rest = "FairGrass", zones = { Aviary = "TownSquare", Entrance = "TownSquare", Lawns = "Paving", Lion = "Sawdust" }, path = "TownSquare", edge = "FairGrass", water = "Trail", bare = true }, -- see Zoo.soil
	ThemePark = { rest = "TownSquare", zones = { Entrance = "FairPath", Wheel = "FairPath", Street = "TownSquare", Back = "FairGrass" }, path = "FairPath", edge = "FairGrass", hills = "FairGrass", bare = true },
} :: { [string]: { rest: string, zones: { [string]: string }, path: string, edge: string, hills: string?, water: string?, bare: boolean? } }

-- What lies outside the land, out studs behind its border. Nil: whatever lies inside goes on.
function Soils.Beyond(land: string, out: number): string?
	local soil = Soils.Land[land]
	if soil.hills then
		return if out > 1 then soil.hills else nil -- the land rises from the first stud on, see rise in Maps/Outdoors
	end
	return if out > 14 then soil.rest else nil
end

function Soils.Load(land: string)
	local want = Soils.Land[land]
	local names = { want.rest, want.path, want.edge }
	if want.water then
		table.insert(names, want.water)
	end
	if want.hills then
		table.insert(names, want.hills)
	end
	for _, name in want.zones do
		table.insert(names, name)
	end
	for _, name in names do
		local soil = Soils.List[name]
		local ready = MaterialService:FindFirstChild(soil.variant) :: MaterialVariant?
		-- Studio cannot show local pictures on the ground, so the photo material only counts once its picture is uploaded. Scripts may not
		-- read which picture a material has, so scripts/publish/release.luau marks the uploaded ones.
		local real = ready ~= nil and ready.BaseMaterial == soil.base and ready:GetAttribute("Uploaded") == true
		workspace.Terrain:SetMaterialSlot(soil.slot, if real then soil.base else soil.plain, if real then soil.variant else "", Color3.fromHex(if real then soil.tint else soil.color))
		workspace.Terrain:SetAttribute("Soil" .. soil.slot, Color3.fromHex(soil.color)) -- for the screens, which throw it about, see HugeFx
	end
	workspace.Terrain:SetAttribute("SoilRest", Color3.fromHex(Soils.List[want.rest].color)) -- what lies under its roads
	workspace.Terrain:SetAttribute("SoilRestMaterial", Soils.List[want.rest].plain.Name)
	-- The colours of the slots only show once the terrain has looked at its colours again.
	workspace.Terrain:SetMaterialColor(Enum.Material.Asphalt, workspace.Terrain:GetMaterialColor(Enum.Material.Asphalt))
end

return Soils
