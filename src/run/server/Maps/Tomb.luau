--!strict
-- Builds the tomb far beside the desert, and the door of the pyramid that leads to it. Sizes and what the seed decides are in shared/Tomb,
-- the models come from scripts/blender/shop/pyramid.py. Everything that moves sits in a folder of its own and knows where it stood, so
-- that clients can slide it whenever its parts arrive, see PyramidController.
local CollectionService = game:GetService("CollectionService")

local ShopDress = require(script.Parent.ShopDress)
local Plan = require(game:GetService("ReplicatedStorage").Run.Tomb)

local Tomb = {}

-- at: the middle of the great hall. front: the middle of the pyramid outside. hooks: where people press, push and turn.
export type Site = { at: CFrame, front: CFrame, folder: Folder, data: Plan.Data, gate: Part, vault: Part, pots: { Part }, hooks: { [string]: Part }, loose: { Loose } }
-- What can fall over in there: a folder with everything that belongs to it, as SmashController expects one. light: a push is enough.
export type Loose = { home: Folder, kind: string, spot: Vector3, size: Vector3, light: boolean }

local V = Vector3.new
local STONE, DEEP, NIGHT = Color3.fromHex("A8774A"), Color3.fromHex("7C5632"), Color3.fromHex("0B0908")
local LIGHT, SUN = Color3.fromHex("FFB45E"), Color3.fromHex("FFE3A0")
local PANELS = { "TombWallA", "TombWallB", "TombWallC" }
local WIDE, HIGH, TILE = 11, 17, 9 -- a panel of the wall and a piece of the floor, as they were modelled
-- What may fall, and how big it is in the model: width, height, depth.
local LOOSE = {
	StoneHead = V(12, 14, 9), Sarcophagus = V(5, 5, 11), DesertTent = V(17, 9, 13), LuggagePile = V(6, 4, 4), OilDrums = V(7, 5, 6),
} :: { [string]: Vector3 }
local THICK = 2 -- of the stone behind the pictures

function Tomb.Build(home: Instance, front: CFrame, at: CFrame, seed: number): Site
	local data = Plan.data(seed)
	local folder = Instance.new("Folder")
	folder.Name = "Tomb"
	folder:SetAttribute("At", at)
	folder:SetAttribute("Front", front)
	folder:SetAttribute("Seed", seed)
	for i, turns in data.turns do
		folder:SetAttribute(`Turn{i}`, turns)
	end

	local function group(name: string): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, folder
		return item
	end
	local room, porch = group("Room"), group("Porch")
	-- Solid between two corners. Without a colour nobody sees it, because a model covers it.
	local function solid(parent: Instance, name: string, from: Vector3, to: Vector3, color: Color3?, base: CFrame?): Part
		local part = Instance.new("Part")
		part.Name, part.Size = name, V(math.abs(to.X - from.X), math.abs(to.Y - from.Y), math.abs(to.Z - from.Z))
		part.CFrame, part.Anchored, part.CanTouch = (base or at) * CFrame.new((from + to) / 2), true, false
		part.Material, part.Color, part.Transparency, part.CastShadow = Enum.Material.Sandstone, color or STONE, if color then 0 else 1, false
		part.Parent = parent
		return part
	end
	local function ghost(parent: Instance, name: string, spot: Vector3, base: CFrame?): Part -- only a place for a light or a prompt
		local part = solid(parent, name, spot - Vector3.one * 0.2, spot + Vector3.one * 0.2, nil, base)
		part.CanCollide, part.CanQuery = false, false
		return part
	end
	local function model(parent: Instance, name: string, x: number, y: number, z: number, turn: number?, scale: Vector3?)
		ShopDress.Put(parent, name, at * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0), scale, true)
	end
	-- A piece that moves. Its parts say where they stood, because a client may see them for the first time long after it moved them.
	local function mover(name: string, kind: string, place: CFrame, scale: Vector3?): Folder
		local item = group(name)
		ShopDress.Put(item, kind, place, scale)
		for _, part in item:GetChildren() do
			part:SetAttribute("Rest", (part :: BasePart).CFrame)
		end
		return item
	end

	-- Floors and walls ------------------------------------------------------------------------------------------------

	local function tiles(x1: number, x2: number, z1: number, z2: number, y: number)
		local wide, deep = x2 - x1, z2 - z1
		local columns, rows = math.max(1, math.floor(wide / 13.2 + 0.4)), math.max(1, math.floor(deep / 13.2 + 0.4))
		local w, d = wide / columns, deep / rows
		for i = 1, columns do
			for j = 1, rows do
				local turned = (i + j) % 2 == 1
				model(room, "TombFloor", x1 + (i - 0.5) * w, y - 2, z1 + (j - 0.5) * d, if turned then 90 else 0, if turned then V(d / TILE, 1, w / TILE) else V(w / TILE, 1, d / TILE))
			end
		end
	end
	local count = 0
	-- A wall of pictures between two points, looking along turn, in rows on top of each other. Never the same order twice.
	local function panels(x1: number, z1: number, x2: number, z2: number, turn: number, low: number, top: number, rows: number)
		local long = math.abs(x2 - x1) + math.abs(z2 - z1)
		local columns = math.max(1, math.floor(long / 13.4 + 0.7))
		local scale = V(long / columns / WIDE, (top - low) / rows / HIGH, 1)
		local out = V(math.sin(math.rad(turn)), 0, math.cos(math.rad(turn))) * 0.6
		for i = 1, columns do
			local share = (i - 0.5) / columns
			for row = 1, rows do
				count += 1
				model(room, PANELS[data.walls[(count * 7 + row) % #data.walls + 1]], x1 + (x2 - x1) * share + out.X, low + (row - 1) * (top - low) / rows, z1 + (z2 - z1) * share + out.Z, turn, scale)
			end
		end
	end
	-- Between two rooms: solid stone with a hole for a door. wide: half of the hole. sides: half the width of the rooms on both sides.
	local function divide(z: number, back: number, half: number, wide: number, tall: number, floor: number, roof: number)
		for _, side in { -1, 1 } do
			solid(room, "Wall", V(side * wide, floor, z), V(side * half, roof, back), DEEP)
		end
		solid(room, "Wall", V(-wide, floor + tall, z), V(wide, roof, back), DEEP)
	end
	local function opened(z: number, turn: number, half: number, wide: number, tall: number, floor: number, roof: number, rows: number)
		panels(-half, z, -wide, z, turn, floor, roof, rows)
		panels(wide, z, half, z, turn, floor, roof, rows)
		panels(-wide, z, wide, z, turn, floor + tall, roof, if roof - floor - tall > 25 then 2 else 1)
	end
	local wide, roof, pit = Plan.Wide, Plan.Roof, Plan.Pit
	local under = pit - 2

	-- The great hall. What people stand on goes all the way down, so the chasm has sides.
	solid(room, "Pit", V(-wide - THICK, under, Plan.Edge), V(wide + THICK, pit, Plan.Rim), DEEP)
	solid(room, "Floor", V(-wide - THICK, under, Plan.Out + THICK), V(wide + THICK, -0.1, Plan.Edge), DEEP)
	solid(room, "Floor", V(-wide - THICK, under, Plan.Rim), V(wide + THICK, -0.1, Plan.Court), DEEP)
	solid(room, "Floor", V(-wide - THICK, -0.1, Plan.Out + THICK), V(wide + THICK, Plan.High - 0.1, Plan.Terrace), DEEP)
	tiles(-wide, wide, Plan.Edge, Plan.Terrace, 0)
	tiles(-wide, wide, Plan.Gate, Plan.Rim, 0)
	tiles(-wide, wide, Plan.Terrace, Plan.Out, Plan.High)
	tiles(-Plan.GateWide, Plan.GateWide, Plan.Court, Plan.Gate, 0)
	for _, side in { -1, 1 } do
		solid(room, "Wall", V(side * wide, under, Plan.Out + THICK), V(side * (wide + THICK), roof, Plan.Court), DEEP)
		panels(side * wide, Plan.Out, side * wide, Plan.Gate, side * -90, 0, roof, 2)
		panels(side * wide, Plan.Edge, side * wide, Plan.Rim, side * -90, -17.6, -0.6, 1)
	end
	panels(-wide, Plan.Edge, wide, Plan.Edge, 180, -17.6, -0.6, 1)
	panels(-wide, Plan.Rim, wide, Plan.Rim, 0, -17.6, -0.6, 1)
	panels(-wide, Plan.Terrace, wide, Plan.Terrace, 180, 0, Plan.High - 0.3, 1)
	local top = solid(room, "Roof", V(-wide - THICK, roof, Plan.Out + THICK), V(wide + THICK, roof + THICK, Plan.Court), DEEP)
	top.CastShadow = true -- no sun in here
	divide(Plan.Gate, Plan.Court, wide + THICK, Plan.GateWide, Plan.GateHigh, 0, roof)
	opened(Plan.Gate, 0, wide, Plan.GateWide, Plan.GateHigh, 0, roof, 2)
	-- The stair to the terrace: four flights in a row, a slope to walk on, and a rail on both sides
	for i = 0, 3 do
		model(room, "TombStair", 0, i * 3 - 0.2, Plan.Foot + 2.5 + i * 5, 180, V(1.6, 1, 1))
	end
	local function slope(x: number, width: number, z: number, low: number, tall: number, deep: number, up: number)
		local part = Instance.new("WedgePart")
		part.Name, part.Size = "Slope", V(width, tall, deep)
		part.CFrame = at * CFrame.new(x, low + tall / 2, z) * CFrame.Angles(0, if up > 0 then 0 else math.pi, 0)
		part.Anchored, part.CanTouch, part.Transparency, part.CastShadow, part.Parent = true, false, 1, false, room
	end
	local middle, deep = (Plan.Foot + Plan.Terrace) / 2, Plan.Terrace - Plan.Foot
	slope(0, Plan.Stair * 2, middle, -0.1, Plan.High, deep, 1)
	for _, side in { -1, 1 } do
		slope(side * (Plan.Stair + 1), 2, middle, 1.6, Plan.High, deep, 1)
		solid(room, "Rail", V(side * Plan.Stair, 0, Plan.Foot), V(side * (Plan.Stair + 2), 1.6, Plan.Terrace))
	end

	-- The bridge: solid at both ends, single stones between. What holds people is level, the seen core lies a little lower.
	local first, last = Plan.Rows[1] + Plan.Tile, Plan.Rows[#Plan.Rows] - Plan.Tile
	solid(room, "Floor", V(-Plan.Bridge, -2, Plan.Edge), V(Plan.Bridge, -0.1, Plan.Rim))
	solid(room, "Bridge", V(-Plan.Bridge + 0.1, -2.1, Plan.Edge), V(Plan.Bridge - 0.1, -0.7, Plan.Rim), DEEP).CanCollide = false
	tiles(-Plan.Bridge, Plan.Bridge, first, Plan.Edge, 0)
	tiles(-Plan.Bridge, Plan.Bridge, Plan.Rim, last, 0)
	-- A loose stone is a little crooked and a little darker. Good eyes find the way.
	for row, z in Plan.Rows do
		for column, x in Plan.Columns do
			local index = (row - 1) * 3 + column
			local loose, tilt = data.loose[index], data.tilt[index]
			local lean = CFrame.Angles(math.rad(if loose then 3.2 * tilt + 1 else 0), 0, math.rad(if loose then 2.6 else 0))
			local tile = mover(`Stone{index}`, "TombStone", at * CFrame.new(x, -2 + (if loose then 0.07 else 0), z) * lean * CFrame.Angles(0, (row + column) * math.pi / 2, 0), V(1.3, 1, 1.3))
			for _, part in tile:GetChildren() do
				(part :: BasePart).Color = if loose then Color3.fromHex("B9977C") else Color3.new(1, 1, 1)
			end
		end
	end
	for _, side in { -1, 1 } do
		for i, x in { 13, 27, 40 } do
			model(room, "TombSpikes", side * x, pit, (i % 2) * -10 + 2, side * i * 50, Vector3.one * 1.6)
			model(room, "TombSpikes", side * (x - 6), pit, (i % 2) * 10 - 14, side * i * 80, V(1.4, 1.2, 1.5))
		end
		for i, z in { Plan.Rows[2] + Plan.Tile, Plan.Rows[4] + Plan.Tile, Plan.Rows[6] + Plan.Tile } do
			model(room, "TombDarts", side * (wide - 1.4), -0.4 + i * 0.02, z, side * -90, Vector3.one * 1.3)
		end
	end

	-- The court of mirrors
	local court, back = Plan.CourtWide, Plan.CourtBack
	solid(room, "Floor", V(-court - THICK, -3, Plan.Court), V(court + THICK, -0.1, Plan.Vault), DEEP)
	tiles(-court, court, back, Plan.Court, 0)
	tiles(-Plan.DoorWide, Plan.DoorWide, Plan.Vault, back, 0)
	opened(Plan.Court, 180, court, Plan.GateWide, Plan.GateHigh, 0, Plan.CourtRoof, 2)
	for _, side in { -1, 1 } do
		solid(room, "Wall", V(side * court, 0, Plan.Court), V(side * (court + THICK), Plan.CourtRoof, Plan.Vault), DEEP)
		panels(side * court, Plan.Court, side * court, back, side * -90, 0, Plan.CourtRoof, 2)
	end
	solid(room, "Roof", V(-court - THICK, Plan.CourtRoof, Plan.Court), V(court + THICK, Plan.CourtRoof + THICK, Plan.Vault), DEEP).CastShadow = true
	divide(back, Plan.Vault, court + THICK, Plan.DoorWide, Plan.DoorHigh, 0, Plan.CourtRoof)
	opened(back, 0, court, Plan.DoorWide, Plan.DoorHigh, 0, Plan.CourtRoof, 2)
	model(room, "TombSun", 0, Plan.Sun.Y - 7.03, back + 1.5, 0, V(0.95, 0.95, 1))
	model(room, "TombRoof", Plan.Upper.X, Plan.CourtRoof - 6.4, Plan.Upper.Z, 0, Vector3.one * 1.6)
	local shaft = solid(room, "Shaft", Plan.Shaft - V(4.2, 0.1, 4.2), Plan.Shaft + V(4.2, 0.1, 4.2), SUN)
	shaft.Material, shaft.CanCollide, shaft.CanQuery = Enum.Material.Neon, false, false
	local lamp = ghost(room, "Daylight", Plan.Upper - V(0, 1.4, 0)) -- under the mirror, or its shadow would cover the floor
	local day = Instance.new("SpotLight")
	day.Face, day.Angle, day.Range, day.Brightness, day.Color, day.Shadows, day.Parent = Enum.NormalId.Bottom, 120, 40, 2.2, SUN, true, lamp

	-- The vault. The steps to the treasure are as wide as the room.
	local vault = Plan.VaultWide
	solid(room, "Floor", V(-vault - THICK, -3, Plan.Vault), V(vault + THICK, -0.1, Plan.Back - THICK), DEEP)
	solid(room, "Floor", V(-vault, -0.1, Plan.Dais), V(vault, Plan.Top - 0.1, Plan.Back), DEEP)
	slope(0, vault * 2, (Plan.Step + Plan.Dais) / 2, -0.1, Plan.Top, Plan.Step - Plan.Dais, -1)
	for i = -1, 1 do
		model(room, "TombStair", i * 16, -0.2, (Plan.Step + Plan.Dais) / 2, 0, V(16 / 10.6, 1, 1))
	end
	for _, side in { -1, 1 } do -- where two of them meet stand their rails
		slope(side * 8, 4, (Plan.Step + Plan.Dais) / 2, 1.2, Plan.Top, Plan.Step - Plan.Dais, -1)
		solid(room, "Rail", V(side * 6, -0.1, Plan.Step), V(side * 10, 1.2, Plan.Dais))
		solid(room, "Wall", V(side * vault, 0, Plan.Vault), V(side * (vault + THICK), Plan.VaultRoof, Plan.Back - THICK), DEEP)
		panels(side * vault, Plan.Vault, side * vault, Plan.Back, side * -90, 0, Plan.VaultRoof, 1)
	end
	tiles(-vault, vault, Plan.Step, Plan.Vault, 0)
	tiles(-vault, vault, Plan.Back, Plan.Dais, Plan.Top)
	opened(Plan.Vault, 180, vault, Plan.DoorWide, Plan.DoorHigh, 0, Plan.VaultRoof, 1)
	solid(room, "Wall", V(-vault - THICK, 0, Plan.Back), V(vault + THICK, Plan.VaultRoof, Plan.Back - THICK), DEEP)
	panels(-vault, Plan.Back, vault, Plan.Back, 0, 0, Plan.VaultRoof, 1)
	solid(room, "Roof", V(-vault - THICK, Plan.VaultRoof, Plan.Vault), V(vault + THICK, Plan.VaultRoof + THICK, Plan.Back - THICK), DEEP).CastShadow = true

	-- Beams of stone under the roofs, pillars that lie down
	for _, beam in { { 28, wide, roof - 3, 4 }, { -20.5, wide, roof - 3, 4 }, { -99, court, Plan.CourtRoof - 2.2, 3 }, { -120, court, Plan.CourtRoof - 2.2, 3 } } do
		local long = beam[2] * 2 / beam[4]
		for i = 1, beam[4] do
			ShopDress.Put(room, "TombPillar", at * CFrame.new(beam[2] - (i - 1) * long, beam[3], beam[1]) * CFrame.Angles(0, 0, math.pi / 2), V(0.8, long / HIGH, 0.8), true)
		end
	end

	-- What stands around ----------------------------------------------------------------------------------------------

	-- Nothing the puzzle needs is in here: not the cat's stand, the mirrors, the pots for the plates, the gates or the pillars under the roof.
	local loose: { Loose } = {}
	local function stands(kind: string, spot: Vector3, size: Vector3, light: boolean): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = "Thing", room
		table.insert(loose, { home = item, kind = kind, spot = spot, size = size, light = light })
		return item
	end
	for _, one in Plan.Things do -- these and what moves are all that throws a shadow
		local size = LOOSE[one.kind]
		local home = if size then stands(one.kind, V(one.x, one.y, one.z), size * one.scale, one.kind == "LuggagePile" or one.kind == "OilDrums") else room
		ShopDress.Put(home, one.kind, at * CFrame.new(one.x, one.y, one.z) * CFrame.Angles(0, math.rad(one.turn), 0), one.scale)
	end
	for _, one in Plan.Fires do
		if not one.turn then
			stands("IronBrazier", V(one.x, one.y, one.z), V(3.6, 8, 3.6), true)
		end
	end
	for _, one in Plan.Boxes do
		local home: Instance = room
		for _, item in loose do -- the solid part goes with what it belongs to
			if math.abs(item.spot.X - one.x) < 4 and math.abs(item.spot.Z - one.z) < 4 and math.abs(item.spot.Y - one.low) < 3 then
				home = item.home
			end
		end
		solid(home, "Block", V(one.x - one.w / 2, one.low, one.z - one.d / 2), V(one.x + one.w / 2, one.top, one.z + one.d / 2))
	end
	local function burn(part: Part, range: number, bright: number)
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = LIGHT, range, bright * 0.72, false, part
		CollectionService:AddTag(part, "TombFire")
	end
	local basket = ShopDress.Has("IronBrazier")
	for _, one in Plan.Fires do
		local part
		if one.turn then
			local turn = math.rad(one.turn)
			model(room, "TombSconce", one.x, one.y, one.z, one.turn, Vector3.one * 1.5)
			part = ghost(room, "Fire", V(one.x + math.sin(turn) * 2.25, one.y + 5, one.z + math.cos(turn) * 2.25))
		else
			local home: Instance = room
			for _, item in loose do
				home = if item.kind == "IronBrazier" and (item.spot - V(one.x, one.y, one.z)).Magnitude < 1 then item.home else home
			end
			model(home, if basket then "IronBrazier" else "TombBase", one.x, one.y, one.z, 0, if basket then Vector3.one * 1.5 else V(0.7, 1.5, 0.7))
			part = ghost(home, "Fire", V(one.x, one.y + (if basket then 7.9 else 6.7), one.z))
			part:SetAttribute("Big", true)
		end
		burn(part, one.range, one.bright)
	end
	for _, side in { -1, 1 } do -- a little warm light from below, so that people see the spikes before they jump
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = LIGHT, 38, 0.9, false, ghost(room, "PitLight", V(side * 15, pit + 9, -6))
	end

	-- What moves. The solid part tells the server's truth, the models follow it on every client. -------------------------

	local gate = solid(folder, "GateBlock", V(-Plan.GateWide, 0, Plan.Gate - 2), V(Plan.GateWide, Plan.GateHigh, Plan.Gate - 3))
	mover("Bars", "TombBars", at * CFrame.new(0, 0, Plan.Gate - 2.5), V(1.36, 1.36, 1))
	local seal = solid(folder, "VaultBlock", V(-Plan.DoorWide, 0, back - 1.7), V(Plan.DoorWide, Plan.DoorHigh, back - 3.3))
	mover("Vault", "TombDoor", at * CFrame.new(0, 0, back - 2.5), V(1.3, 1.3, 1.3))
	local pots = {}
	for i, spot in Plan.Pots do
		model(room, "TombPlate", Plan.Plates[i].X, -0.06, Plan.Plates[i].Z, 0, V(1.15, 1, 1.15))
		mover(`Pot{i}`, "TombPot", at * CFrame.new(spot), Vector3.one * 1.1)
		pots[i] = solid(folder, "PotBlock", spot - V(1.9, 0, 1.9), spot + V(1.9, 5.2, 1.9))
	end
	for i, spot in data.mirrors do
		mover(`Mirror{i}`, "TombMirror", at * CFrame.new(spot.X, 0, spot.Z), Vector3.one * 1.5)
		solid(folder, "MirrorBlock", V(spot.X - 1.9, 0, spot.Z - 1.9), V(spot.X + 1.9, 9.6, spot.Z + 1.9))
	end

	-- The way out: daylight behind a slab that sinks into the floor. People go through by holding, so it is always solid.
	divide(Plan.Out, Plan.Out + THICK, wide + THICK, Plan.DoorWide, Plan.DoorHigh, Plan.High, roof)
	opened(Plan.Out, 180, wide, Plan.DoorWide, Plan.DoorHigh, Plan.High, roof, 2)
	local glare = solid(room, "Glare", V(-Plan.DoorWide - 1, Plan.High - 1, Plan.Out + THICK), V(Plan.DoorWide + 1, Plan.High + Plan.DoorHigh + 1, Plan.Out + THICK + 0.4), SUN)
	glare.Material = Enum.Material.Neon
	solid(folder, "ExitBlock", V(-Plan.DoorWide, Plan.High, Plan.Out + 0.2), V(Plan.DoorWide, Plan.High + Plan.DoorHigh, Plan.Out + 1.4))
	mover("Exit", "TombDoor", at * CFrame.new(0, Plan.High, Plan.Out + 1) * CFrame.Angles(0, math.pi, 0), V(1.3, 1.3, 1.1))

	-- The pyramid's own door: always solid, and nothing but darkness behind it
	solid(folder, "DoorBlock", V(-4.2, 0, 29.3), V(4.2, 11.4, 30.7), nil, front)
	solid(porch, "Dark", V(-4.4, -0.5, 27.6), V(4.4, 12, 28.4), NIGHT, front).Material = Enum.Material.SmoothPlastic
	solid(porch, "Floor", V(-4.2, -1.6, 35), V(4.2, 0.1, 24.8), STONE, front)
	ShopDress.Put(porch, "TombFloor", front * CFrame.new(0, -1.8, 29.3) * CFrame.Angles(0, math.pi / 2, 0))
	mover("Door", "TombDoor", front * CFrame.new(0, 0.1, 30))
	for _, side in { -1, 1 } do
		local bowl = ghost(porch, "Fire", V(side * 9.6, 4.5, 32.8), front)
		bowl:SetAttribute("Big", true)
		burn(bowl, 24, 1.3)
	end

	-- Where people press, push and turn. Every one is a part of its own, because a prompt only arrives together with its part.
	local hooks: { [string]: Part } = {
		Door = ghost(folder, "Hook", Plan.Front.Door, front), Out = ghost(folder, "Hook", Plan.Exit),
	}
	for i, spot in Plan.Pots do
		hooks[`Pot{i}`] = ghost(folder, "Hook", spot + V(0, 3.4, 0))
	end
	for i, spot in data.mirrors do
		hooks[`Mirror{i}`] = ghost(folder, "Hook", spot - V(0, 1.5, 0))
	end
	folder.Parent = home
	CollectionService:AddTag(folder, "Tomb")
	return { at = at, front = front, folder = folder, data = data, gate = gate, vault = seal, pots = pots, hooks = hooks, loose = loose }
end

return Tomb
