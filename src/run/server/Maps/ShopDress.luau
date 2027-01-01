--!strict
-- Dresses a planned shop with the modelled pieces from ReplicatedStorage.ShopPieces: goods, tills, pillars, ducts, posters, litter.
-- Only looks. Nothing in here can be touched or bumped into, so the rules in Layout stay true whatever the seed picks.
-- Models stand on the floor in the middle of their thing and look along +Z. Pieces are built by scripts/blender/shop.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(script.Parent.Parent.Shop.Layout)

local ShopDress = {}

export type Site = {
	plan: Layout.Plan, places: { Instance }, homes: { Instance }, shell: Instance, threshold: CFrame,
	random: Random, roof: number, floor: number, -- floor: where things stand, a hair below zero
}

local CELL = Layout.Cell
local HALF_TURN = math.pi

local pieces: { [string]: { BasePart } } = {}
function ShopDress.Load(): boolean
	table.clear(pieces)
	for _, set in { "ShopPieces", "OfficePieces", "SchoolPieces", "HospitalPieces", "PrisonPieces", "MansionPieces", "StationPieces", "ForestPieces", "BeachPieces", "MuseumPieces", "CircusPieces", "CastlePieces", "DesertPieces", "CavernPieces", "GraveyardPieces", "TownPieces", "FarmPieces", "KeepPieces", "ArcticPieces", "CandyPieces", "FairPieces", "HotelPieces", "FindPieces", "VolcanoPieces", "UnderwaterPieces", "MoonPieces", "AirportPieces", "JunglePieces", "PoolPieces", "ZooPieces", "PrisonHallPieces", "StationHallPieces", "SchoolHallPieces", "HospitalHallPieces", "ManorPieces", "FlightsPieces" } do
		local folder = ReplicatedStorage:FindFirstChild(set)
		local seen: { [string]: boolean } = {} -- a later set that has a model of the same name replaces it, never both at once
		for _, part in if folder then folder:GetChildren() else {} do
			if part:IsA("BasePart") then
				if not seen[part.Name] then
					seen[part.Name], pieces[part.Name] = true, {}
				end
				table.insert(pieces[part.Name], part)
			end
		end
	end
	return ReplicatedStorage:FindFirstChild("ShopPieces") ~= nil
end

function ShopDress.Has(name: string, surface: string?): boolean -- surface: and whether it has one like that
	for _, part in pieces[name] or {} :: { BasePart } do
		if not surface or part:GetAttribute("Surface") == surface then
			return true
		end
	end
	return false
end

-- Places one model. Returns its glowing parts, which shine in the wet floor too.
local function put(parent: Instance, name: string, at: CFrame, scale: Vector3?, quiet: boolean?): { [string]: BasePart }
	local size, glows = scale or Vector3.one, {} :: { [string]: BasePart }
	for _, ready in pieces[name] or {} :: { BasePart } do
		local part = ready:Clone()
		part.Size *= size
		part.CFrame = at * CFrame.new(ready:GetAttribute("Centre") :: Vector3 * size)
		part.CastShadow = not quiet and part.CastShadow
		local surface = ready:GetAttribute("Surface") :: string
		if string.find(surface, "^Glow_") then
			glows[surface] = part
			CollectionService:AddTag(part, "ShopGlow")
		end
		part.Parent = parent
	end
	return glows
end
ShopDress.Put = put

-- The same for a model that moves. Answers with its parts, which lie in a folder of their own.
function ShopDress.Parts(parent: Instance, name: string, at: CFrame, scale: Vector3?): { BasePart }
	local home = Instance.new("Folder")
	home.Name, home.Parent = name, parent
	put(home, name, at, scale, true)
	return home:GetChildren() :: any
end

local function pick(random: Random, list: { any }): any
	return list[random:NextInteger(1, #list)]
end

-- What stands in the rooms ------------------------------------------------------------------------------------

local GOODS = { "GoodsCerealA", "GoodsCerealB", "GoodsCerealC", "GoodsCansA", "GoodsCansB", "GoodsBottlesA", "GoodsBottlesB", "GoodsBottlesC", "GoodsJarsA", "GoodsJarsB", "GoodsBagsA", "GoodsBagsB", "GoodsMilkA", "GoodsMilkB", "GoodsRolls", "GoodsSoapA", "GoodsSoapB", "GoodsDucks", "GoodsBread" }
local LOADS = { "LoadBoxes", "LoadBoxes", "LoadWrap", "LoadDrums", "LoadCrates", "LoadSacks" }
local CABINETS = { Security = { "ServerRack", "Lockers" }, Electrical = { "Switchgear", "Switchgear" }, Manager = { "Filing", "Safe" }, Break = { "Vending", "StaffFridge" }, Toilets = { "Cubicle", "Cubicle" }, Corridor = { "Lockers", "Lockers" } } :: { [string]: { string } }
local DESKS = { Security = "DeskSecurity", Manager = "DeskManager", Break = "TableBreak", Toilets = "Sinks", Electrical = "Generator" } :: { [string]: string }

type Thing = { kind: string, room: number, long: number, deep: number, h: number, at: CFrame, out: number, first: boolean }
local dress: { [string]: (Site, Instance, Thing, Random) -> () } = {}

function dress.Shelf(_, home, thing, random)
	local tall = thing.h > 6
	put(home, if not tall then "ShelfLow" elseif random:NextNumber() < 0.2 then "ShelfBroken" else "Shelf", thing.at)
	for _, side in { -1, 1 } do
		local theme = { pick(random, GOODS), pick(random, GOODS), pick(random, GOODS) } -- a side sells three things, mostly
		for level, y in if tall then { 0.7, 3.35, 6 } else { 0.7, 3 } do
			for bay = -1, 1 do
				local roll = random:NextNumber()
				local goods = if roll < 0.1 then "GoodsGap" elseif roll < 0.17 then "GoodsMess" elseif roll < 0.8 then theme[level] else pick(random, GOODS)
				if roll > 0.03 then
					put(home, goods, thing.at * CFrame.new(bay * 5.9, y, side * 1.32) * CFrame.Angles(0, if side > 0 then 0 else HALF_TURN, 0), if not tall and level == 2 then Vector3.new(1, 0.72, 1) else nil, true)
				end
			end
		end
	end
end
function dress.Freezer(_, home, thing, random)
	put(home, pick(random, { "FreezerPeas", "FreezerPizza" }), thing.at)
end
function dress.Crate(_, home, thing, random)
	put(home, pick(random, { "StandApples", "StandOranges", "StandBananas", "StandCabbages", "StandCarrots", "StandPumpkins" }), thing.at * CFrame.Angles(0, random:NextInteger(0, 1) * math.pi / 2, 0))
end
function dress.Till(_, home, thing)
	put(home, "Till", thing.at)
	put(home, if thing.first then "LaneOpen" else "LaneShut", thing.at * CFrame.new(4.3, 3.3, -1.4) * CFrame.Angles(0, math.pi / 2, 0))
end
function dress.Counter(site, home, thing)
	put(home, if site.plan.rooms[thing.room].kind == "Bakery" then "CounterBread" else "CounterFish", thing.at * CFrame.Angles(0, thing.out, 0))
end
function dress.Oven(_, home, thing)
	put(home, "Oven", thing.at)
end
function dress.Fridge(_, home, thing, random)
	put(home, pick(random, { "FridgeDrinks", "FridgeMeat", "FridgeMeat" }), thing.at)
end
function dress.Rack(_, home, thing, random)
	if thing.h < 10 then
		put(home, "ColdRack", thing.at)
		return
	end
	put(home, "Rack", thing.at)
	for level, y in { 0.02, 4.82, 9.16 } do
		for _, x in { -4.9, 4.9 } do
			if random:NextNumber() < (if level == 1 then 0.9 else 0.72) then
				put(home, pick(random, LOADS), thing.at * CFrame.new(x, y, 0) * CFrame.Angles(0, random:NextInteger(0, 1) * HALF_TURN, 0), nil, true)
			end
		end
	end
end
function dress.Pallet(_, home, thing, random)
	put(home, pick(random, { "PalletBoxes", "PalletWrap" }), thing.at, Vector3.new(thing.long / 6, thing.h / 4, thing.deep / 6))
end
function dress.Locker(site, home, thing)
	local kinds = CABINETS[site.plan.rooms[thing.room].kind] or CABINETS.Corridor
	put(home, kinds[if thing.first then 1 else 2], thing.at * CFrame.Angles(0, thing.out, 0), Vector3.new(thing.long / 5, 1, thing.deep / 5))
end
function dress.Desk(site, home, thing)
	put(home, DESKS[site.plan.rooms[thing.room].kind] or "DeskManager", thing.at)
end
function dress.Trolleys(_, home, thing)
	put(home, "Trolleys", thing.at)
end
function dress.Basket(_, home, thing)
	put(home, "Baskets", thing.at)
end
function dress.Display(_, home, thing, random)
	put(home, pick(random, { "DisplayCans", "DisplayBin", "DisplayBoxes" }), thing.at * CFrame.Angles(0, random:NextInteger(0, 3) * math.pi / 2, 0))
end

local function furniture(site: Site)
	local seen: { [string]: boolean } = {}
	for i, thing in site.plan.things do
		local room = site.plan.rooms[thing.room]
		local across, key = thing.d > thing.w, `{thing.room}{thing.kind}`
		-- Which of its two long sides looks at the middle of the room. Counters look away from their ovens instead.
		local toMiddle = if across then room.box.x - thing.x else room.box.z - thing.z
		if thing.kind == "Counter" then
			toMiddle = 1
		end
		if across then
			toMiddle = -toMiddle -- the map runs mirrored along X
		end
		local maker = dress[thing.kind]
		if maker then
			maker(site, site.homes[i], {
				kind = thing.kind, room = thing.room, long = math.max(thing.w, thing.d), deep = math.min(thing.w, thing.d), h = thing.h,
				at = site.threshold * CFrame.new(-thing.x, site.floor, thing.z) * CFrame.Angles(0, if across then math.pi / 2 else 0, 0),
				out = if toMiddle < 0 then HALF_TURN else 0, first = not seen[key],
			}, site.random)
		end
		seen[key] = true
	end
end

-- Walls and what hangs on them --------------------------------------------------------------------------------

local SHOP_WALL = { "WallPosterSale", "WallPosterQuiet", "WallPosterStaff", "WallExtinguisher", "WallHose", "WallGrille", "WallPipes", "WallClock", "WallPosterSale", "WallCamera" }
local STAFF_WALL = { "WallBoard", "WallBoard", "WallClock", "WallFuses", "WallPhone", "WallCamera", "WallPosterStaff", "WallPosterQuiet", "WallExtinguisher", "WallPipes", "WallGrille" }
-- What only this kind of room has on its walls, on about every second free stretch.
local OWN = {
	Butcher = { "WallKnives", "WallKnives", "WallThermo" }, Freezers = { "WallThermo", "WallSweets" }, WalkIn = { "WallThermo" }, Produce = { "WallCrates" }, Bakery = { "WallBread" },
	Aisles = { "WallSweets", "WallDays" }, Checkouts = { "WallSweets", "WallDays" }, Entrance = { "WallDays", "WallSweets" }, Warehouse = { "WallTools", "WallDays" }, Dock = { "WallTools" }, Electrical = { "WallTools" }, Break = { "WallDays" },
} :: { [string]: { string } }
local NARROW = { "WallExtinguisher", "WallPhone", "WallPipes", "WallFuses", "WallCamera" }

local function roomAt(plan: Layout.Plan, x: number, z: number): Layout.Room?
	for _, room in plan.rooms do
		if math.abs(x - room.box.x) < room.box.w / 2 and math.abs(z - room.box.z) < room.box.d / 2 then
			return room
		end
	end
	return nil
end

-- Turns a model so that it looks from a wall into the room. The way into the room is given in map space.
local function facing(site: Site, x: number, y: number, z: number, intoX: number, intoZ: number): CFrame
	return site.threshold * CFrame.new(-x, y, z) * CFrame.Angles(0, math.atan2(-intoX, intoZ), 0)
end

local function walls(site: Site)
	local plan = site.plan
	for _, wall in plan.walls do
		local alongX = wall.w > wall.d
		local long = math.max(wall.w, wall.d)
		local inside = 0
		for _, side in { -1, 1 } do
			local intoX, intoZ = if alongX then 0 else side, if alongX then side else 0
			local seen = false
			for step = -long / 2 + 2, long / 2 - 2, 4 do
				seen = seen or roomAt(plan, wall.x + (if alongX then step else intoX * 2), wall.z + (if alongX then intoZ * 2 else step)) ~= nil
			end
			if seen then
				inside += 1
				put(site.shell, "WallTrim", facing(site, wall.x + intoX * 0.5, site.floor, wall.z + intoZ * 0.5, intoX, intoZ), Vector3.new(long / 10, 1, 1), true)
			end
		end
		if inside == 1 then -- an outer wall ends in high windows
			local count = math.max(1, math.round(long / 10))
			for i = 1, count do
				local along = -long / 2 + (i - 0.5) * long / count
				put(site.shell, "HighWindow", site.threshold * CFrame.new(-(wall.x + (if alongX then along else 0)), 15.9, wall.z + (if alongX then 0 else along)) * CFrame.Angles(0, if alongX then 0 else math.pi / 2, 0), Vector3.new(long / count / 10, 1, 1), true)
			end
		end
	end
end

local function openings(site: Site, exits: { [number]: any })
	local plan = site.plan
	for _, link in plan.links do
		if link.kind == "Open" then
			continue
		end
		local a, b = plan.rooms[link.a], plan.rooms[link.b]
		local staff = if a.wide then b else a
		local alongX = link.along == "X"
		local toX, toZ = if alongX then 0 else math.sign(staff.box.x - link.x), if alongX then math.sign(staff.box.z - link.z) else 0
		put(site.shell, if link.kind == "Wide" then "FrameWide" else "FrameDoor", facing(site, link.x, site.floor, link.z, toX, toZ))
	end
	for id, link in exits do
		local room, alongX = plan.rooms[id], link.along == "X"
		local toX, toZ = if alongX then 0 else math.sign(room.box.x - link.x), if alongX then math.sign(room.box.z - link.z) else 0
		if link.kind ~= "Open" then
			put(site.places[id], if link.kind == "Wide" then "ExitWide" else "ExitDoor", facing(site, link.x + toX * 0.5, site.floor, link.z + toZ * 0.5, toX, toZ))
		end
		if link.kind == "Door" then
			put(site.places[id], "Arrow", facing(site, link.x + toX * 1.1, 11.6, link.z + toZ * 1.1, toX, toZ))
		elseif link.kind == "Open" then
			put(site.places[id], "Arrow", facing(site, link.x, 14, link.z, toX, toZ), Vector3.new(1.5, 1.5, 1))
		end
	end
end

-- Goes round every room square by square. Free stretches of wall get posters, hoses and pipes.
local function decor(site: Site)
	local plan, random = site.plan, site.random
	local gaps: { [string]: string } = {}
	for _, link in plan.links do
		gaps[`{link.x},{link.z}`] = link.kind
	end
	local gate = false
	for _, room in plan.rooms do
		local box, last = room.box, ""
		for _, side in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
			local intoX, intoZ = -side[1], -side[2]
			local alongX = side[1] == 0
			for i = 0.5, (if alongX then room.w else room.h) - 0.5 do
				local x = if alongX then box.x - box.w / 2 + i * CELL else box.x + side[1] * box.w / 2
				local z = if alongX then box.z + side[2] * box.d / 2 else box.z - box.d / 2 + i * CELL
				local gap = gaps[`{x},{z}`]
				if gap == "Open" or (room.kind == "Entrance" and (side[2] == -1 and math.abs(x) < 1 or side[2] == 1 and math.abs(x - 20) < 21)) then
					continue -- the capsule stands on one side and the map hangs on the other
				end
				if room.kind == "Dock" and not gap and not gate then
					gate = true
					put(site.places[room.id], "DockGate", facing(site, x + intoX * 0.5, site.floor, z + intoZ * 0.5, intoX, intoZ))
					continue
				end
				for _, along in if gap == "Wide" then { -17, 17 } elseif gap == "Door" then { -13, 13 } else { -12, 0, 12 } do
					if random:NextNumber() < (if gap == "Wide" then 0.35 else 0.6) then
						local own = OWN[room.kind]
							local name = pick(random, if gap == "Wide" then NARROW elseif own and not gap and random:NextNumber() < 0.5 then own elseif room.wide then SHOP_WALL else STAFF_WALL)
						if name ~= last then
							last = name
							put(site.places[room.id], name, facing(site, x + intoX * 0.5 + (if alongX then along else 0), site.floor, z + intoZ * 0.5 + (if alongX then 0 else along), intoX, intoZ), nil, true)
						end
					end
				end
			end
		end
	end
end

-- Pillars at the corners of the big squares, a red lamp on some of them.
local function pillars(site: Site)
	local plan = site.plan
	local done: { [string]: boolean } = {}
	for _, wall in plan.walls do
		local alongX = wall.w > wall.d
		local long = math.max(wall.w, wall.d) - 1
		for step = -long / 2, long / 2 do
			local x, z = wall.x + (if alongX then step else 0), wall.z + (if alongX then 0 else step)
			if x % CELL == 20 and z % CELL == 0 and z >= 0 and not done[`{x},{z}`] and not (x == 20 and z == CELL) then
				done[`{x},{z}`] = true
				local wide = false
				for _, d in { { 3, 3 }, { -3, 3 }, { 3, -3 }, { -3, -3 } } do
					local room = roomAt(plan, x + d[1], z + d[2])
					wide = wide or (room ~= nil and room.wide)
				end
				if wide then
					put(site.shell, "Pillar", site.threshold * CFrame.new(-x, site.floor, z) * CFrame.Angles(0, site.random:NextInteger(0, 3) * math.pi / 2, 0))
				end
			end
		end
	end
	for _, room in plan.rooms do
		local box, spots = room.box, {}
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				table.insert(spots, { x, z })
			end
		end
		for i = 1, if room.w * room.h >= 3 then 2 else 1 do
			local corner = if i == 1 then spots[site.random:NextInteger(1, 2)] else spots[site.random:NextInteger(3, 4)]
			local x, z = box.x + corner[1] * (box.w / 2 - 0.9), box.z + corner[2] * (box.d / 2 - 1.3)
			local glow = put(site.places[room.id], "Siren", facing(site, x, 10.5, z, 0, -corner[2])).Glow_red
			if glow then
				local light = Instance.new("PointLight")
				light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 26, 0.5, Color3.fromHex("FF2A1F"), false, glow
				CollectionService:AddTag(glow, "ShopAlarm")
			end
		end
	end
end

-- Roof steel, ducts and signs ---------------------------------------------------------------------------------

local HANGS = { -- under the roof in the middle of a square, high above every head
	Butcher = { "HangMeat" }, WalkIn = { "HangMeat" }, Produce = { "BannerFresh", "Bunting" }, Bakery = { "Bunting" }, Entrance = { "BannerSale", "BannerRun", "Bunting" },
	Aisles = { "BannerSale", "BannerRun" }, Checkouts = { "BannerRun", "Bunting" },
} :: { [string]: { string } }

local function overhead(site: Site)
	local plan, roof = site.plan, site.roof
	for _, room in plan.rooms do
		local home, odd = site.places[room.id], plan.seed % 2
		for column = room.c, room.c + room.w - 1 do
			for row = room.r, room.r + room.h - 1 do
				local x, z = (column - 0.5) * CELL - Layout.Half, (row - 0.5) * CELL
				local function hang(name: string, dx: number, dz: number, turn: number)
					put(home, name, site.threshold * CFrame.new(-(x + dx), roof, z + dz) * CFrame.Angles(0, turn, 0), nil, true)
				end
				hang("Truss", 0, 10, 0)
				if room.wide then
					hang("Truss", 0, -10, 0)
					hang(if (column + odd) % 2 == 0 then "Duct" else "Tray", 12, 0, math.pi / 2)
				else
					hang("Tray", 9, 0, math.pi / 2)
				end
				local above = HANGS[room.kind]
				if above and not (room.kind == "Entrance" and x == 0) then -- nothing hangs in front of the capsule
					hang(pick(site.random, above), 0, -5.5, 0) -- between the lamp and the truss
				end
				if room.kind == "Freezers" or room.kind == "Butcher" or room.kind == "WalkIn" then
					hang("Cooler", -11, 5, if x > 0 then math.pi / 2 else -math.pi / 2)
				end
			end
		end
		if room.wide and room.kind ~= "Entrance" then
			local middle = site.threshold * CFrame.new(-room.box.x, 13, room.box.z)
			put(home, "SignFrame", middle, nil, true)
			for _, side in { -10.5, 10.5 } do
				put(home, `Icon{room.kind}`, middle * CFrame.new(side, 0, 0), nil, true)
			end
		end
	end
end

-- Litter ------------------------------------------------------------------------------------------------------

local FLAT = { "Litter", "Litter", "WetSign", "Cone", "Spill", "Litter", "CanSpill", "GlassBits", "Bones", "Basket", "CanSpill" } -- things nobody minds walking through
local PILES = { "Cartons", "TrashBags", "Bin", "Mop", "LostTrolley", "Cartons", "Bin" } -- these lean on a wall

local function clutter(site: Site)
	local plan, random = site.plan, site.random
	local function free(x: number, z: number, room: Layout.Room, gap: number): boolean
		for _, thing in plan.things do
			if math.abs(x - thing.x) < thing.w / 2 + gap and math.abs(z - thing.z) < thing.d / 2 + gap then
				return false
			end
		end
		for _, list in { plan.loot, plan.food, plan.hides, { plan.chicken } } :: { { Layout.Spot } } do
			for _, spot in list do
				if math.abs(x - spot.x) < 5 and math.abs(z - spot.z) < 5 then
					return false
				end
			end
		end
		for _, link in plan.links do
			if math.abs(x - link.x) < link.width / 2 + 2 and math.abs(z - link.z) < link.width / 2 + 2 and (math.abs(x - link.x) < 8 or math.abs(z - link.z) < 8) then
				return false
			end
		end
		return math.abs(x - room.box.x) < room.box.w / 2 - 2 and math.abs(z - room.box.z) < room.box.d / 2 - 2
	end
	for _, room in plan.rooms do
		local box, home = room.box, site.places[room.id]
		local squares = room.w * room.h
		if room.kind == "Butcher" or room.kind == "Freezers" or room.kind == "WalkIn" or room.kind == "Toilets" or room.kind == "Produce" then
			put(home, "Drain", site.threshold * CFrame.new(-box.x, site.floor, box.z), nil, true)
		elseif room.kind == "Warehouse" or room.kind == "Dock" then
			for step = -box.w / 2 + 8, box.w / 2 - 8, 12.4 do
				put(home, "FloorLine", site.threshold * CFrame.new(-(box.x + step), site.floor, box.z - box.d / 2 + 7), nil, true)
			end
			for _ = 1, 6 do -- one jack, wherever there is room for it
				local x, z = box.x + random:NextNumber(-0.4, 0.4) * box.w, box.z + random:NextNumber(-0.4, 0.4) * box.d
				if free(x, z, room, 5) then
					put(home, "PalletJack", site.threshold * CFrame.new(-x, site.floor, z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0))
					break
				end
			end
		end
		for _ = 1, squares * 2 do
			local x, z = box.x + random:NextNumber(-0.45, 0.45) * box.w, box.z + random:NextNumber(-0.45, 0.45) * box.d
			if free(x, z, room, 3) and random:NextNumber() < 0.8 then
				put(home, pick(random, FLAT), site.threshold * CFrame.new(-x, site.floor, z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), nil, true)
			end
		end
		for _ = 1, squares do
			local side = random:NextInteger(1, 4)
			local x = if side == 1 then box.x - box.w / 2 + 3 elseif side == 2 then box.x + box.w / 2 - 3 else box.x + random:NextNumber(-0.4, 0.4) * box.w
			local z = if side == 3 then box.z - box.d / 2 + 3 elseif side == 4 then box.z + box.d / 2 - 3 else box.z + random:NextNumber(-0.4, 0.4) * box.d
			if room.kind ~= "Entrance" and free(x, z, room, 3) then
				put(home, pick(random, PILES), facing(site, x, site.floor, z, if side == 1 then 1 elseif side == 2 then -1 else 0, if side == 3 then 1 elseif side == 4 then -1 else 0))
			end
		end
		-- It was here. Seven steps, then it must have jumped.
		if room.wide and squares >= 3 and random:NextNumber() < 0.7 then
			local turn, x, z = random:NextInteger(0, 3) * math.pi / 2 + random:NextNumber(-0.2, 0.2), box.x + random:NextNumber(-0.2, 0.2) * box.w, box.z + random:NextNumber(-0.2, 0.2) * box.d
			for step = 1, 7 do
				local at = CFrame.new(-x, 0, z) * CFrame.Angles(0, turn, 0) * CFrame.new(if step % 2 == 0 then 1.7 else -1.7, 0, step * 5)
				if free(-at.X, at.Z, room, 1) then
					put(home, "Footprint", site.threshold * CFrame.new(0, site.floor + 0.02, 0) * at, nil, true)
				end
			end
		end
	end
end

-- Where the chicken likes to eat, and cold air over the floor of the cold rooms.
local function feed(site: Site)
	for _, spot in site.plan.food do
		put(site.places[spot.room], "Feed", site.threshold * CFrame.new(-spot.x, site.floor, spot.z) * CFrame.Angles(0, site.random:NextNumber(0, 6.28), 0))
	end
	for _, room in site.plan.rooms do
		if room.kind == "Freezers" or room.kind == "WalkIn" or room.kind == "Butcher" then
			local cold = Instance.new("Part")
			cold.Name, cold.Transparency, cold.Anchored, cold.CanCollide, cold.CanTouch, cold.CanQuery, cold.CastShadow = "Cold", 1, true, false, false, false, false
			cold.Size, cold.CFrame = Vector3.new(room.box.w - 8, 0.4, room.box.d - 8), site.threshold * CFrame.new(-room.box.x, 0.6, room.box.z)
			CollectionService:AddTag(cold, "ShopMist") -- the client draws it
			cold.Parent = site.places[room.id]
		end
	end
end

function ShopDress.Build(site: Site, exits: { [number]: any })
	furniture(site)
	walls(site)
	openings(site, exits)
	decor(site)
	pillars(site)
	overhead(site)
	clutter(site)
	feed(site)
end

return ShopDress
