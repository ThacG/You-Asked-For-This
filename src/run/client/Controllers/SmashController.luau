--!strict
-- Acts out what SmashService says broke: shelves tip over, small things fly, goods roll across the floor and a flat wreck stays.
-- Only looks, and only on this screen: nothing in here can be bumped into, so it never holds anybody up.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Furniture = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Furniture"))
local Fx = require(Client:WaitForChild("Fx"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local SmashController = {}

-- wreck: what stays. size: how big that model is. bits: what jumps out of it, on top of the goods that stood there.
type Look = { wreck: string?, size: Vector3?, bits: { string }, sound: string, lies: boolean?, flat: boolean?, rain: number? } -- lies: once it has fallen, it stays there. flat: it is stamped into the ground
local METAL, WOOD = { "ChunkPanel", "ChunkPost", "ChunkBoard" }, { "ChunkPlank", "ChunkPlank", "ChunkCrate" }
local LOOKS = {
	Shelf = { wreck = "WreckShelf", size = Vector3.new(18, 1, 8), bits = { "ChunkBoard", "ChunkPost", "ChunkBoard" }, sound = "SmashShelf" },
	Rack = { wreck = "WreckRack", size = Vector3.new(20, 1, 9), bits = { "ChunkPost", "ChunkBox", "ChunkBox", "ChunkPlank" }, sound = "SmashShelf" },
	Freezer = { wreck = "WreckFreezer", size = Vector3.new(18, 1, 6), bits = { "ChunkGlass", "ChunkGlass", "ChunkGlass", "ChunkPanel", "OneFish" }, sound = "SmashGlass" },
	Fridge = { wreck = "WreckFridge", size = Vector3.new(8, 1, 7), bits = { "ChunkGlass", "ChunkGlass", "ChunkPanel", "OneMilk", "OneBottle", "OneMilk" }, sound = "SmashGlass" },
	Oven = { wreck = "WreckFridge", size = Vector3.new(8, 1, 7), bits = { "ChunkPanel", "ChunkPanel", "ChunkGlass", "OneBread", "OneBread" }, sound = "SmashShelf" },
	Till = { wreck = "WreckTill", size = Vector3.new(10, 1, 5), bits = { "ChunkScreen", "ChunkPanel", "ChunkPost", "OneCan", "OneCereal" }, sound = "SmashShelf" },
	Counter = { wreck = "WreckCounter", size = Vector3.new(16, 1, 5), bits = { "ChunkGlass", "ChunkPlank", "ChunkPanel", "OneBread", "OneFish" }, sound = "SmashGlass" },
	Crate = { wreck = "WreckCrate", size = Vector3.new(6, 1, 6), bits = { "ChunkPlank", "ChunkCrate", "OneApple", "OneApple", "OneApple", "OneCabbage", "OneCabbage" }, sound = "SmashWood" },
	Pallet = { wreck = "WreckPallet", size = Vector3.new(6, 1, 6), bits = { "ChunkPlank", "ChunkBox", "ChunkBox", "ChunkBox" }, sound = "SmashWood" },
	Desk = { wreck = "WreckDesk", size = Vector3.new(9, 1, 6), bits = { "ChunkPlank", "ChunkScreen", "ChunkPlank" }, sound = "SmashWood" },
	Table = { wreck = "WreckDesk", size = Vector3.new(9, 1, 6), bits = WOOD, sound = "SmashWood" },
	Locker = { wreck = "WreckLocker", size = Vector3.new(5, 1, 6), bits = METAL, sound = "SmashShelf" },
	Cabinet = { wreck = "WreckLocker", size = Vector3.new(5, 1, 6), bits = METAL, sound = "SmashShelf" },
	CabinetRow = { wreck = "WreckLocker", size = Vector3.new(5, 1, 6), bits = METAL, sound = "SmashShelf" },
	ServerRack = { wreck = "WreckLocker", size = Vector3.new(5, 1, 6), bits = { "ChunkScreen", "ChunkPanel", "ChunkPost" }, sound = "SmashShelf" },
	Copier = { bits = { "ChunkPanel", "ChunkScreen", "ChunkBox" }, sound = "SmashGlass" },
	Cubicle = { bits = { "ChunkPanel", "ChunkPlank" }, sound = "SmashWood" },
	Display = { wreck = "WreckDisplay", size = Vector3.new(4, 1, 4), bits = { "OneCan", "OneCan2", "OneCan", "OneCan2", "OneCan", "ChunkBox" }, sound = "SmashCans" },
	Boxes = { bits = { "ChunkBox", "ChunkBox", "ChunkBox" }, sound = "SmashWood" },
	Trolleys = { bits = { "ChunkPost", "ChunkPost", "ChunkPost" }, sound = "SmashShelf" },
	Basket = { bits = { "ChunkPost" }, sound = "SmashCans" },
} :: { [string]: Look }
-- The same things look different in the back office.
local PAPERS = { "OnePaper", "OneFolder", "OnePaper", "OneBinder", "OnePaper", "OneFolder", "OnePaper" }
local OFFICE = {
	Desk = { wreck = "WreckOfficeDesk", size = Vector3.new(9, 1, 6), bits = { "ChunkPlank", "OneKeyboard", "OneMug", "OnePaper", "OneStapler", "OnePaper" }, sound = "SmashWood" },
	Table = { wreck = "WreckTable", size = Vector3.new(14, 1, 7), bits = { "ChunkPlank", "OneMug", "OneMug", "OnePaper", "OnePaper", "OneFolder" }, sound = "SmashWood" },
	Cabinet = { wreck = "WreckCabinet", size = Vector3.new(5, 1, 6), bits = PAPERS, sound = "SmashShelf" },
	CabinetRow = { wreck = "WreckFiling", size = Vector3.new(18, 1, 7), bits = { "OnePaper", "OneFolder", "OnePaper", "OneBinder", "OnePaper", "OneFolder", "OnePaper", "OneBinder", "OneFolder", "OnePaper", "OnePaper", "ChunkPanel" }, sound = "SmashShelf" },
	ServerRack = { wreck = "WreckRackIT", size = Vector3.new(5, 1, 7), bits = { "ChunkScreen", "ChunkPanel", "ChunkPost" }, sound = "SmashShelf" },
	Copier = { wreck = "WreckCopier", size = Vector3.new(5, 1, 5), bits = { "ChunkPanel", "ChunkScreen", "OnePaper", "OnePaper", "OnePaper", "OnePaper", "OnePaper" }, sound = "SmashGlass" },
	Cubicle = { wreck = "WreckCubicle", size = Vector3.new(10, 1, 5), bits = { "ChunkPanel", "OnePaper" }, sound = "SmashWood" },
	HalfWall = { wreck = "WreckCubicle", size = Vector3.new(10, 1, 5), bits = { "ChunkPanel", "ChunkPlank" }, sound = "SmashWood" },
	Boxes = { wreck = "WreckBoxes", size = Vector3.new(5, 1, 5), bits = PAPERS, sound = "SmashWood" },
	Counter = { wreck = "WreckOfficeCounter", size = Vector3.new(14, 1, 5), bits = { "ChunkPlank", "OneMug", "OneMug", "ChunkPanel" }, sound = "SmashWood" },
} :: { [string]: Look }
-- What stands on the walls where there is no roof.
local LEAVES: Look = { bits = { "ChunkPlank", "ChunkPlank", "ChunkPlank", "ChunkPlank" }, sound = "SmashWood" }
local STONES: Look = { wreck = "WreckRubble", size = Vector3.new(12, 1, 7), bits = { "ChunkWallA", "ChunkWallB", "ChunkWallC", "ChunkWallB", "ChunkWallA", "ChunkWallC" }, sound = "SmashWall" }
local TENT: Look = { bits = { "ChunkPlank", "ChunkPost", "ChunkPlank", "ChunkPost" }, sound = "SmashWood" }
local PANES = {}
for i = 1, 20 do
	PANES[i] = if i % 4 == 0 then "ChunkPost" else "ChunkGlass"
end
local TOPS = {
	HallRoof = { bits = PANES, sound = "SmashGlass", rain = 44 }, -- the glass over the great hall comes down in panes
	Chandelier = { bits = PANES, sound = "SmashGlass" }, -- crystal and a few brass arms
	TreeTop = LEAVES, PineTop = LEAVES, PalmTop = LEAVES, DuneTop = LEAVES, TowerA = STONES, TowerB = STONES, TowerC = STONES, Battlement = STONES, TurretTop = STONES,
	BigTop = TENT, FlagTop = TENT, WheelTop = { bits = { "ChunkPanel", "ChunkPost", "ChunkPost", "ChunkPanel" }, sound = "SmashShelf" },
} :: { [string]: Look }
local PLAIN: Look = { bits = METAL, sound = "SmashShelf" }
-- Everything else breaks like what it is made of, see Furniture.
local MADE = {
	Metal = { wreck = "WreckLocker", size = Vector3.new(5, 1, 6), bits = { "ChunkPanel", "ChunkPost", "ChunkPanel", "ChunkPost" }, sound = "SmashShelf" },
	Wood = { wreck = "WreckDesk", size = Vector3.new(9, 1, 6), bits = { "ChunkPlank", "ChunkPlank", "ChunkCrate", "ChunkPlank" }, sound = "SmashWood" },
	Glass = { wreck = "WreckFridge", size = Vector3.new(8, 1, 7), bits = { "ChunkGlass", "ChunkGlass", "ChunkPanel", "ChunkGlass", "ChunkGlass" }, sound = "SmashGlass" },
	Cloth = { bits = { "ChunkPlank", "ChunkBox", "ChunkPost" }, sound = "SmashWood" },
	Stone = { wreck = "WreckRubble", size = Vector3.new(12, 1, 7), bits = { "ChunkWallA", "ChunkWallB", "ChunkWallC", "ChunkWallB", "ChunkWallA" }, sound = "SmashWall" },
	Plant = { bits = { "ChunkPlank", "ChunkPlank" }, sound = "SmashWood" },
	Paper = { wreck = "WreckBoxes", size = Vector3.new(5, 1, 5), bits = PAPERS, sound = "SmashWood" },
} :: { [string]: Look }

-- Things in the open. They have nothing of a shop in them, so they leave their own pieces behind.
local PLANKS = { "ChunkPlank", "ChunkPlank", "ChunkPlank", "ChunkPlank" }
local STALL: Look = { wreck = "WreckStall", size = Vector3.new(13, 1, 8.6), bits = { "ChunkPlank", "ChunkShardA", "ChunkPlank", "ChunkShardC", "ChunkShardB", "OneApple", "OneApple", "ChunkPlank" }, sound = "SmashWood" }
local CART: Look = { wreck = "WreckCart", size = Vector3.new(10.6, 1, 7.4), bits = PLANKS, sound = "SmashWood" }
local CACTUS: Look = { bits = { "ChunkCactusA", "ChunkCactusB", "ChunkCactusB" }, sound = "SmashCactus" }
local TIMBER: Look = { bits = PLANKS, sound = "SmashWood" }
local OPEN = {
	BeachOffice = OFFICE.Desk, MossOffice = OFFICE.Desk, TikiBar = TIMBER, TikiFlame = TIMBER,
	PalmTall = TIMBER, PalmTwin = TIMBER, OldRowboat = TIMBER, Driftwood = TIMBER, VolleyballNet = MADE.Cloth,
	LoungeSet = MADE.Cloth, CoolBox = PLAIN, SandBucket = PLAIN, FishingGear = TIMBER, LifeRing = MADE.Cloth,
	DuneGrass = MADE.Plant, ShellHeap = { bits = { "ChunkShardA", "ChunkShardB" }, sound = "SmashPots" },
	SilverBirch = TIMBER, WoodShed = TIMBER, AxeStump = TIMBER, LanternPost = TIMBER, PicnicTable = TIMBER,
	RidgeTent = MADE.Cloth, LeanTo = TIMBER, DomeTent = MADE.Cloth, RedToadstools = MADE.Plant,
	BerryBush = MADE.Plant, FernPatch = MADE.Plant, ForestLitter = MADE.Plant,
	ClayPots = { wreck = "WreckPots", size = Vector3.new(7.2, 1, 5), bits = { "ChunkShardA", "ChunkShardB", "ChunkShardC", "ChunkShardB", "ChunkShardC", "ChunkShardA", "ChunkShardC" }, sound = "SmashPots" },
	MarketStallDesert = STALL, MarketStallBlue = STALL, WoodCart = CART, TreasureChest = CART, TreasureChestOpen = CART,
	DesertTent = { wreck = "WreckTent", size = Vector3.new(17.2, 1, 13), bits = { "ChunkPlank", "ChunkPlank" }, sound = "SmashWood" },
	OilDrums = { wreck = "WreckDrums", size = Vector3.new(7, 1, 6.2), bits = { "ChunkPanel", "ChunkPanel" }, sound = "SmashShelf" },
	SandOffice = OFFICE.Desk, SandCooler = MADE.Metal,
	BarrelCactus = CACTUS, PricklyPear = CACTUS, Saguaro = CACTUS, SaguaroSmall = CACTUS,
	RuinColumn = { bits = { "ChunkCarvedA", "ChunkCarvedB", "ChunkCarvedB", "ChunkCarvedA", "ChunkCarvedB" }, sound = "SmashWall" },
	DesertSign = { bits = PLANKS, sound = "SmashWood" }, CowSkullPost = { bits = PLANKS, sound = "SmashWood" }, DeadTree = { bits = PLANKS, sound = "SmashWood" }, TelegraphPole = { bits = PLANKS, sound = "SmashWood" },
	Tumbleweed = { bits = {}, sound = "SmashWood" },
} :: { [string]: Look }

-- A single one of what stands on a shelf.
local ONE = { GoodsCereal = { "OneCereal", "OneCereal2" }, GoodsCans = { "OneCan", "OneCan2" }, GoodsBottles = { "OneBottle" }, GoodsJars = { "OneJar" }, GoodsBags = { "OneBag" }, GoodsMilk = { "OneMilk" }, GoodsRolls = { "OneRoll" }, GoodsSoap = { "OneSoap" }, GoodsDucks = { "OneDuck" }, GoodsBread = { "OneBread" }, Load = { "ChunkBox" } } :: { [string]: { string } }

local TOUCH = UserInputService.PreferredInput == Enum.PreferredInput.Touch
local MOST = if TOUCH then 70 else 180 -- single pieces lying about. The oldest ones go first.
local FAR = 190 -- nobody sees goods fly further away than this
local DROP = 95
local HELD = 4.5 -- how high a gorilla lifts it
local random = Random.new()
local art: Folder
local office = false

local pieces: { [string]: { BasePart } }?
local function find(name: string): { BasePart }
	local ready = pieces
	if not ready then
		local list: { [string]: { BasePart } } = {}
		for _, set in { "SmashPieces", "OfficePieces", "DesertPieces", "CavernPieces", "GraveyardPieces", "TownPieces", "FarmPieces", "KeepPieces", "ArcticPieces", "CandyPieces", "FairPieces", "HotelPieces", "VolcanoPieces", "UnderwaterPieces", "MoonPieces", "AirportPieces", "JunglePieces", "PoolPieces", "ZooPieces", "CruisePieces", "ThemeParkPieces" } do -- wrecks, chunks and single goods
			local folder = ReplicatedStorage:FindFirstChild(set)
			for _, part in if folder then folder:GetChildren() else {} do
				if part:IsA("BasePart") then
					list[part.Name] = list[part.Name] or {}
					table.insert(list[part.Name], part)
				end
			end
		end
		pieces, ready = list, list
	end
	return (ready :: any)[name] or {}
end

type Piece = { part: BasePart, at: CFrame }
local function make(name: string, scale: Vector3): { Piece }
	local list: { Piece } = {}
	for _, ready in find(name) do
		local part = ready:Clone()
		part.Size *= scale
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		table.insert(list, { part = part, at = CFrame.new((ready:GetAttribute("Centre") :: Vector3) * scale) })
	end
	if #list == 0 then -- a stand-in when the modelled pieces are not in the place
		local part = Instance.new("Part")
		part.Size = if string.find(name, "^Wreck") then Vector3.new(6, 0.5, 5) * scale else Vector3.new(0.9, 0.9, 0.9)
		part.Color, part.Material = if string.find(name, "^One") then Color3.fromHSV(random:NextNumber(), 0.6, 0.9) else Color3.fromHex("6E7784"), Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		table.insert(list, { part = part :: BasePart, at = CFrame.identity })
	end
	for _, piece in list do
		piece.part.Parent = art
	end
	return list
end

-- Loose pieces ------------------------------------------------------------------------------------------------

type Bit = { pieces: { Piece }, at: Vector3, move: Vector3, turn: CFrame, spin: Vector3, half: number, floor: number, wall: Vector3?, normal: Vector3, age: number, rest: boolean, asked: Vector3? } -- asked: where it last looked for the ground
local bits: { Bit } = {}
local heaps: { { Piece } } = {} -- rubble of walls and roofs
local parts: { BasePart }, frames: { CFrame } = {}, {}

local walls = RaycastParams.new()
walls.RespectCanCollide = true

local function toss(name: string, at: Vector3, move: Vector3, floor: number)
	if #bits >= MOST then
		for _, piece in (table.remove(bits, 1) :: Bit).pieces do
			piece.part:Destroy()
		end
	end
	local list = make(name, Vector3.one)
	local low = math.huge
	for _, piece in list do
		low = math.min(low, piece.part.Size.X, piece.part.Size.Y, piece.part.Size.Z)
	end
	local flat = move * Vector3.new(1, 0, 1)
	local hit = if flat.Magnitude > 1 then workspace:Raycast(at, flat.Unit * 40, walls) else nil
	table.insert(bits, {
		pieces = list, at = at, move = move, turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0), spin = random:NextUnitVector() * random:NextNumber(5, 14),
		half = math.max(0.12, low / 2), floor = floor, wall = hit and hit.Position, normal = if hit then hit.Normal else Vector3.zero, age = 0, rest = false,
	})
end

-- The ground where this piece is now. It broke somewhere else, and on a slope that is higher or lower.
local solid = RaycastParams.new()
solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Include, true
local function ground(bit: Bit)
	local asked = bit.asked
	if asked and ((bit.at - asked) * Vector3.new(1, 0, 1)).Magnitude < 1 then
		return
	end
	bit.asked = bit.at
	local map = workspace:FindFirstChild("ContractMap")
	solid.FilterDescendantsInstances = if map then { map, workspace.Terrain } else { workspace.Terrain }
	local hit = workspace:Raycast(Vector3.new(bit.at.X, math.max(bit.at.Y, bit.floor) + 1.5, bit.at.Z), Vector3.yAxis * -80, solid)
	if hit then
		bit.floor = hit.Position.Y
	end
end

local function roll(dt: number)
	for _, bit in bits do
		if bit.rest then
			continue
		end
		bit.age += dt
		bit.move -= Vector3.yAxis * DROP * dt
		bit.at += bit.move * dt
		if bit.wall and (bit.at - bit.wall):Dot(bit.normal) < 0.5 and bit.move:Dot(bit.normal) < 0 then
			bit.move -= bit.normal * bit.move:Dot(bit.normal) * 1.5
		end
		if bit.at.Y < bit.floor + bit.half then
			ground(bit)
		end
		local low = bit.floor + bit.half
		if bit.at.Y < low then
			bit.at = Vector3.new(bit.at.X, low, bit.at.Z)
			local up = if bit.move.Y < -9 then -bit.move.Y * 0.34 else 0
			bit.move = Vector3.new(bit.move.X * 0.68, up, bit.move.Z * 0.68)
			bit.spin *= 0.62
			bit.rest = up == 0 and bit.move.Magnitude < 1.5 or bit.age > 5
		end
		if bit.spin.Magnitude > 0.01 then
			bit.turn = CFrame.fromAxisAngle(bit.spin.Unit, bit.spin.Magnitude * dt) * bit.turn
		end
		local at = CFrame.new(bit.at) * bit.turn.Rotation
		for _, piece in bit.pieces do
			table.insert(parts, piece.part)
			table.insert(frames, at * piece.at)
		end
	end
end

-- What a thing does -------------------------------------------------------------------------------------------

type Job = { home: Instance, look: Look, how: string, starts: number, lasts: number, at: Vector3, land: Vector3, way: Vector3, size: Vector3, pieces: { Piece }, goods: { string }, axis: Vector3, alongX: boolean, held: number, done: boolean }
local jobs: { Job } = {}

local function near(at: Vector3): number
	return (workspace.CurrentCamera.CFrame.Position - at).Magnitude
end

local function toppled(job: Job, t: number): CFrame
	local deep, high = job.size.Z, job.size.Y
	local slide = (job.land - job.at).Magnitude - deep / 2 - high / 2
	local edge = CFrame.lookAlong(job.at + job.way * deep / 2, job.way)
	return edge * CFrame.new(0, 0, -slide * t) * CFrame.Angles(-math.pi / 2 * t ^ 2.2, 0, 0) * edge:Inverse()
end

-- The goods jump out along the way it fell, the wreck stays.
local function land(job: Job, late: boolean)
	job.done = true
	local look, floor = job.look, job.land.Y
	local lies = look.lies and job.how == "Topple"
	local flat = look.flat and not lies and not look.rain
	local press = math.clamp(1.8 / job.size.Y, 0.08, 0.4)
	local lean = CFrame.new(job.land) * CFrame.Angles(random:NextNumber(-0.04, 0.04), random:NextNumber(-0.05, 0.05), random:NextNumber(-0.04, 0.04))
	for _, piece in job.pieces do
		if flat then -- a big model stays what it was, only stamped into the ground
			local at, size = piece.at, piece.part.Size
			local up = Vector3.new(math.abs(at.RightVector.Y), math.abs(at.UpVector.Y), math.abs(at.LookVector.Y))
			local axis = if up.Y >= up.X and up.Y >= up.Z then Vector3.yAxis elseif up.X >= up.Z then Vector3.xAxis else Vector3.zAxis
			piece.part.Size = size * (Vector3.one - axis * (1 - press))
			local offset = at.Position - job.land
			piece.part.CFrame = lean * CFrame.new(offset * Vector3.new(1, press, 1)) * at.Rotation
		elseif lies then
			piece.part.CFrame = toppled(job, 1) * piece.at
		else
			piece.part:Destroy()
		end
	end
	local side = job.way:Cross(Vector3.yAxis)
	if look.wreck and look.size and not lies and not flat then
		local long, deep = job.size.X, if job.how == "Topple" then job.size.Y else job.size.Z
		local turn = if job.how == "Throw" then CFrame.Angles(0, random:NextNumber(0, 6), 0) elseif job.how == "Topple" then CFrame.lookAlong(Vector3.zero, -job.way) else CFrame.lookAlong(Vector3.zero, if job.alongX then Vector3.zAxis else Vector3.xAxis)
		local at = CFrame.new(job.land + Vector3.yAxis * 0.02) * turn
		local heaps = math.clamp(math.round(long / look.size.X), 1, 4) -- a plane leaves several heaps, not one long one
		for heap = 1, heaps do
			local spot = at * CFrame.new(((heap - 0.5) / heaps - 0.5) * long, 0, 0) * (if heaps > 1 then CFrame.Angles(0, random:NextNumber(-0.7, 0.7), 0) else CFrame.identity)
			for _, piece in make(look.wreck, Vector3.new(math.min(long / heaps / look.size.X, 1.8), 1, math.min(deep / look.size.Z, 1.4))) do
				piece.part.CFrame = spot * piece.at
			end
		end
	end
	local far = near(job.land)
	if late or far > FAR then
		return
	end
	local calm = Ui.calm()
	local list = table.clone(look.bits)
	for _, name in job.goods do
		table.insert(list, name)
	end
	local count = math.min(#list, if calm or TOUCH or far > 110 then 8 else 20)
	local speed = if job.how == "Topple" then 15 elseif job.how == "Throw" then 13 else 18
	for i = 1, if look.rain then count else 0 do
		local across, deep = random:NextNumber(-0.45, 0.45) * job.size.X, random:NextNumber(-0.45, 0.45) * job.size.Z
		local over = if job.alongX then Vector3.new(across, look.rain :: number, deep) else Vector3.new(deep, look.rain :: number, across)
		toss(list[i], job.land + over, Vector3.new(random:NextNumber(-4, 4), random:NextNumber(-12, 0), random:NextNumber(-4, 4)), floor)
	end
	for i = 1, if look.rain then 0 else count do
		local along = if job.how == "Topple" then random:NextNumber(-0.45, 0.45) * job.size.X else random:NextNumber(-0.3, 0.3) * job.size.X
		local up = random:NextNumber(0.5, if job.how == "Topple" then 2.5 else math.max(1, job.size.Y * 0.7))
		local push = job.way * random:NextNumber(0.2, 1.3) + side * random:NextNumber(-0.7, 0.7)
		toss(list[i], job.land + side * along + Vector3.yAxis * up, push * speed + Vector3.yAxis * random:NextNumber(9, 25), floor)
	end
	Fx.Step(job.land, if job.how == "Throw" then 0.4 else 1)
	if job.how ~= "Throw" then
		Fx.Chips(job.land + Vector3.yAxis, Vector3.yAxis)
		if not calm then
			MoodController.Thump(math.clamp(0.9 - far / 60, 0, 1))
		end
	end
	Sfx.at(job.land, look.sound, if job.how == "Throw" then 0.75 else 1, if job.how == "Throw" then 90 else 150, random:NextNumber(0.88, 1.12))
end

local function draw(now: number, dt: number)
	table.clear(parts)
	table.clear(frames)
	for i = #jobs, 1, -1 do
		local job = jobs[i]
		local t = (now - job.starts) / math.max(job.lasts, 0.01)
		if t >= 1 then
			table.remove(jobs, i)
			land(job, now - job.starts > job.lasts + 1.5)
		elseif t > 0 or job.held > 0 then
			local move: CFrame
			if t <= 0 then -- somebody strong is lifting it
				local up = math.clamp(1 + (now - job.starts) / math.min(job.held, 0.8), 0, 1)
				move = CFrame.new(job.at + Vector3.new(math.sin(now * 41) * 0.12 * up, HELD * up * up, math.cos(now * 37) * 0.12 * up)) * CFrame.Angles(0, 0, math.sin(now * 23) * 0.05 * up) * CFrame.new(-job.at)
			elseif job.how == "Topple" then
				move = toppled(job, t)
			else
				local high = 6 * 4 * t * (1 - t) + (if job.held > 0 then HELD * (1 - t) else 0)
				local middle = CFrame.new(job.at + Vector3.yAxis * job.size.Y / 2)
				move = CFrame.new(job.at:Lerp(job.land, t) + Vector3.yAxis * (job.size.Y / 2 + high)) * CFrame.fromAxisAngle(job.axis, t * 5) * middle:Inverse()
			end
			for _, piece in job.pieces do
				table.insert(parts, piece.part)
				table.insert(frames, move * piece.at)
			end
		end
	end
	roll(dt)
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function broken(home: Instance)
	local starts = home:GetAttribute("Broken") :: number?
	if not starts then
		return
	end
	local kind, how = home:GetAttribute("Kind") :: string, home:GetAttribute("How") :: string
	local at, spot, way, size = home:GetAttribute("At") :: Vector3, home:GetAttribute("Land") :: Vector3, home:GetAttribute("Way") :: Vector3, home:GetAttribute("Size") :: Vector3
	-- Our own copies, because the server clears its own away before everything has come to rest here.
	local list: { Piece }, goods: { string } = {}, {}
	local core = home:FindFirstChild(kind) :: BasePart?
	for _, item in home:GetChildren() do
		if not item:IsA("BasePart") then
			continue
		elseif item.Transparency < 1 then
			for name, ones in ONE do
				if string.find(item.Name, `^{name}`) and random:NextNumber() < 0.5 then
					table.insert(goods, ones[random:NextInteger(1, #ones)])
				end
			end
			local copy = item:Clone()
			copy.CanCollide, copy.CanTouch, copy.CanQuery = false, false, false
			for _, tag in copy:GetTags() do
				copy:RemoveTag(tag)
			end
			copy.Parent = art
			table.insert(list, { part = copy, at = item.CFrame })
		end
		item:Destroy()
	end
	home.ChildAdded:Connect(function(late) -- streamed in after it broke
		task.defer(late.Destroy, late)
	end)
	local row = Furniture.List[kind]
	local look: Look = TOPS[kind] or OPEN[kind] or (office and OFFICE[kind]) or (row and kind ~= "Pillar" and MADE[row.made]) or LOOKS[kind] or PLAIN
	if row and kind ~= "Pillar" and not look.rain and ((row.solids and row.class == "Tall") or row.class == "Fixed") then -- a tree or a cactus lies where it fell
		look = table.clone(look)
		look.lies = true
	end
	if row and row.solids and row.class == "Fixed" and row.made ~= "Stone" and not look.rain then
		look = table.clone(look)
		look.flat = true
	end
	table.insert(jobs, {
		home = home, look = look, how = how, starts = starts, lasts = if how == "Topple" then 0.55 elseif how == "Throw" then 0.6 else 0, at = at, land = spot, way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis,
		size = size, pieces = list, goods = goods, axis = random:NextUnitVector(), alongX = core == nil or core.Size.X >= core.Size.Z, held = (home:GetAttribute("Held") or 0) :: number, done = false,
	})
end

local function clear()
	for _, job in jobs do
		for _, piece in job.pieces do
			piece.part:Destroy()
		end
	end
	table.clear(jobs)
	table.clear(bits)
	table.clear(heaps)
	art:ClearAllChildren()
end

-- Walls and roofs ---------------------------------------------------------------------------------------------

local HEAPS = if TOUCH then 14 else 34 -- the oldest pile of rubble goes first
local WALL_BITS, ROOF_BITS = { "ChunkWallA", "ChunkWallB", "ChunkWallC", "ChunkWallB" }, { "ChunkSheet", "ChunkWallB", "ChunkBeam", "ChunkSheet", "ChunkWallA" }

local function heap(at: CFrame, long: number)
	if #heaps >= HEAPS then
		for _, piece in table.remove(heaps, 1) :: { Piece } do
			piece.part:Destroy()
		end
	end
	local list = make("WreckRubble", Vector3.new(long / 12, 1, 1))
	for _, piece in list do
		piece.part.CFrame = at * piece.at
	end
	table.insert(heaps, list)
end

local function burst(mark: Instance)
	local kind, at, size, way = mark:GetAttribute("Kind") :: string, mark:GetAttribute("At") :: Vector3, mark:GetAttribute("Size") :: Vector3, mark:GetAttribute("Way") :: Vector3
	local far = near(at)
	local calm = Ui.calm()
	local count = if far > FAR then 0 elseif calm or TOUCH or far > 110 then 4 else 10
	if kind == "Wall" then
		local side = way:Cross(Vector3.yAxis)
		heap(CFrame.lookAlong(at + way * 1.5 + Vector3.yAxis * 0.02, way), math.max(6, size.X))
		for i = 1, count do
			local from = at + side * random:NextNumber(-0.5, 0.5) * size.X + Vector3.yAxis * random:NextNumber(1, size.Y)
			toss(WALL_BITS[i % #WALL_BITS + 1], from + way, way * random:NextNumber(10, 34) + side * random:NextNumber(-8, 8) + Vector3.yAxis * random:NextNumber(2, 20), at.Y)
			if i % 3 == 0 then
				Fx.Step(from, 1.4)
			end
		end
		Sfx.at(at, "SmashWall", 1, 200, random:NextNumber(0.85, 1.1))
	else
		local floor = at.Y - size.Y
		for i = 1, count do
			local from = at + Vector3.new(random:NextNumber(-0.5, 0.5) * size.X, -0.5, random:NextNumber(-0.5, 0.5) * size.Z)
			toss(ROOF_BITS[i % #ROOF_BITS + 1], from, Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-20, 4), random:NextNumber(-9, 9)), floor)
			if i % 3 == 0 then
				Fx.Step(from - Vector3.yAxis * 4, 1.6)
			end
		end
		if far < FAR then
			heap(CFrame.new(at.X + random:NextNumber(-4, 4), floor + 0.02, at.Z + random:NextNumber(-4, 4)) * CFrame.Angles(0, random:NextNumber(0, 6), 0), 10)
		end
		Sfx.at(at, "SmashWall", 1, 220, random:NextNumber(0.6, 0.8))
	end
	if not calm then
		MoodController.Thump(math.clamp(1 - far / 90, 0, 1))
	end
end

function SmashController.Start()
	art = Instance.new("Folder")
	art.Name, art.Parent = "Wreckage", workspace
	local function look(item: Instance)
		if item.Name == "Burst" and item:IsA("Configuration") then
			burst(item)
			return
		end
		if item.Name == "Thing" and (item:IsA("Folder") or item:IsA("Model")) then
			if item:GetAttribute("Broken") then
				broken(item)
			else
				item:GetAttributeChangedSignal("Broken"):Once(function()
					broken(item)
				end)
			end
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			clear()
			office = folder:GetAttribute("Mood") == "Office"
			folder:GetAttributeChangedSignal("Shifts"):Connect(function() -- a wall moved somewhere
				local at = folder:GetAttribute("ShiftAt") :: Vector3?
				if at then
					Sfx.at(at, "OfficeShift", 0.9, 130, random:NextNumber(0.85, 1.1))
				end
			end)
			for _, item in folder:GetDescendants() do
				look(item)
			end
			folder.DescendantAdded:Connect(look)
		end
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	workspace.ChildRemoved:Connect(function(folder)
		if folder.Name == "ContractMap" then
			clear()
		end
	end)
	RunService.PreRender:Connect(function(dt)
		draw(workspace:GetServerTimeNow(), math.min(dt, 1 / 20))
	end)
end

return SmashController
