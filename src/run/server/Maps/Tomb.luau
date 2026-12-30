--!strict
-- Builds the room inside the desert's pyramid. Sizes and what the seed decides are in shared/Tomb, the models come from
-- scripts/blender/shop/pyramid.py. Everything that moves sits in a folder of its own, so that clients can slide it, see PyramidController.
local CollectionService = game:GetService("CollectionService")

local ShopDress = require(script.Parent.ShopDress)
local Plan = require(game:GetService("ReplicatedStorage").Run.Tomb)

local Tomb = {}

export type Site = { at: CFrame, folder: Folder, data: Plan.Data, door: Part, bars: Part, cage: Part, pots: { Part }, hooks: { [string]: Attachment } }

local V = Vector3.new
local STONE, DEEP, LIGHT = Color3.fromHex("C08A55"), Color3.fromHex("7C5632"), Color3.fromHex("FFB45E")
local FRONT = Color3.fromHex("A8774A")
local SUN = Color3.fromHex("FFE3A0")
local PANELS = { "TombWallA", "TombWallB", "TombWallC" }

function Tomb.Build(home: Instance, at: CFrame, seed: number): Site
	local data = Plan.data(seed)
	local folder = Instance.new("Folder")
	folder.Name = "Tomb"
	folder:SetAttribute("At", at)
	folder:SetAttribute("Seed", seed)
	for i, turns in data.turns do
		folder:SetAttribute(`Turn{i}`, turns)
	end

	local function group(name: string): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, folder
		return item
	end
	local room = group("Room")
	local function solid(parent: Instance, name: string, from: Vector3, to: Vector3, color: Color3?): Part -- between two corners
		local part = Instance.new("Part")
		part.Name, part.Size = name, V(math.abs(to.X - from.X), math.abs(to.Y - from.Y), math.abs(to.Z - from.Z))
		part.CFrame, part.Anchored, part.CanTouch = at * CFrame.new((from + to) / 2), true, false
		part.Material, part.Color, part.Transparency, part.CastShadow = Enum.Material.Sandstone, color or STONE, if color then 0 else 1, false
		part.Parent = parent
		return part
	end
	local function model(parent: Instance, name: string, x: number, y: number, z: number, turn: number?, scale: Vector3?)
		ShopDress.Put(parent, name, at * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0), scale)
	end
	local wide, back, front, floor, high, pit = Plan.Wide, Plan.Back, Plan.Front, Plan.Floor, Plan.High, Plan.Pit

	-- What people stand on, all the way down into the pit. The seen floor lies on top of it.
	solid(room, "Pit", V(-wide, pit - 1.4, front), V(wide, pit, back), DEEP)
	solid(room, "Floor", V(-4.2, -1.6, Plan.Out), V(4.2, floor - 0.1, front), FRONT)
	solid(room, "Floor", V(-wide, pit, front), V(wide, floor - 0.1, Plan.Edge), DEEP)
	for _, side in { -1, 1 } do
		solid(room, "Pit", V(side * (wide - 0.3), pit, Plan.Shelf), V(side * (wide + 2), floor - 0.1, Plan.Rim), DEEP)
		solid(room, "Floor", V(side * Plan.Side, pit, Plan.Edge), V(side * wide, floor - 0.1, Plan.Shelf), DEEP)
		solid(room, "Floor", V(side * Plan.Bridge, pit, Plan.Rim), V(side * wide, high - 0.1, back), FRONT)
	end
	solid(room, "Floor", V(-Plan.Bridge, pit, Plan.Rim - 5), V(Plan.Bridge, high - 0.1, back), DEEP)
	solid(room, "Floor", V(-Plan.Bridge, -1.6, Plan.Edge), V(Plan.Bridge, floor - 0.1, Plan.Rim - 0.1), DEEP)
	local ramp = Instance.new("WedgePart")
	ramp.Name, ramp.Size, ramp.CFrame = "Floor", V(Plan.Bridge * 2, high - floor, 5), at * CFrame.new(0, (high + floor) / 2, Plan.Rim - 2.5) * CFrame.Angles(0, math.pi, 0)
	ramp.Anchored, ramp.Transparency, ramp.CastShadow, ramp.Parent = true, 1, false, room

	model(room, "TombFloor", 0, floor - 2, 29.3, 90)
	model(room, "TombFloor", 0, floor - 2.02, 20.6)
	for i = -2, 2 do
		model(room, "TombFloor", i * 9, floor - 2, 13.5, i % 2 * 90)
	end
	for _, side in { -1, 1 } do
		model(room, "TombFloor", side * 13.4, floor - 2.02, 4.4, 90, V(1.02, 1, 1.18))
		model(room, "TombFloor", side * 20.4, floor - 2, 4.4, 0, V(0.6, 1, 1.18))
		for i = 1, 2 do
			model(room, "TombFloor", side * 9, high - 2, -14.8 - (i - 1) * 8.9, i * 90)
			model(room, "TombFloor", side * 18, high - 2.02, -14.8 - (i - 1) * 8.9, 90 - i * 90)
		end
	end
	model(room, "TombFloor", 0, high - 2.03, -19)
	model(room, "TombFloor", 0, high - 2, -23, 90)
	model(room, "TombStair", 0, floor - 0.2, Plan.Rim - 2.5)
	model(room, "TombFloor", 0, floor - 2.02, 4.9, 0, V(1, 1, 0.93))
	-- The three rows of single stones. A loose one is a little crooked and a little darker. Good eyes find the way.
	for row, z in Plan.Rows do
		for column, x in Plan.Columns do
			local index = (row - 1) * 3 + column
			local loose, tile = data.loose[index], group(`Stone{index}`)
			local lean = CFrame.Angles(math.rad(if loose then 3.2 * data.tilt[index] + 1 else 0), 0, math.rad(if loose then 2.6 else 0))
			ShopDress.Put(tile, "TombStone", at * CFrame.new(x, floor - 2 + (if loose then 0.07 else 0), z) * lean * CFrame.Angles(0, (row + column) * math.pi / 2, 0))
			for _, part in tile:GetChildren() do
				(part :: BasePart).Color = if loose then Color3.fromHex("B9977C") else Color3.new(1, 1, 1)
			end
		end
	end
	for _, side in { -1, 1 } do
		model(room, "TombSpikes", side * 16.8, pit, -5.2, side * 40)
		model(room, "TombSpikes", side * 9, pit, -5.4, side * 130, V(0.95, 0.9, 0.95))
		model(room, "TombSpikes", side * 6.8, pit, 4, side * 70, V(0.62, 0.8, 1))
	end

	-- A little warm light from below, so that people see the spikes before they jump.
	for _, side in { -1, 1 } do
		local low = solid(room, "PitLight", V(side * 10 - 0.2, -4, -4), V(side * 10 + 0.2, -3.6, -3.6))
		low.CanCollide, low.CanQuery = false, false
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = LIGHT, 15, 0.7, false, low
	end

	-- Walls. Three kinds of pictures, never the same order twice.
	local count = 0
	local function panel(x: number, z: number, turn: number, scale: Vector3?)
		count += 1
		model(room, PANELS[data.walls[count]], x, 0.05, z, turn, scale)
	end
	for _, z in { 12.5, 1.5, -9.5, -20.5 } do
		panel(-wide + 0.6, z, 90)
		panel(wide - 0.6, z, -90)
	end
	for _, side in { -1, 1 } do
		panel(side * 16.5, back + 0.6, 0)
		panel(side * 5.5, back + 0.6, 0)
		panel(side * 16.5, front - 0.6, 180)
		panel(side * 7.6, front - 0.6, 180, V(0.618, 1, 1))
		model(room, "TombPillar", side * 12.6, 0, 11.4)
		model(room, "TombPillar", side * 13.6, 0, -11.8)
		model(room, "TombDarts", side * (wide - 1.4), floor, -5.2, side * -90)
		for _, spot in { { 7.2, 6, 14.4 }, { 20.4, 6, -14.4 }, { 20.4, 6, 9.4 } } do
			local wall = spot[1] == 7.2
			local x, y, z = side * spot[1], spot[2], if wall then front - 1.4 else spot[3]
			local turn = if wall then 180 else side * -90
			model(room, "TombSconce", x, y, z, turn)
			local flame = Instance.new("Attachment")
			flame.Name, flame.Parent = "Flame", folder
			local hold = solid(room, "Fire", V(x - 0.2, y, z - 0.2), V(x + 0.2, y + 0.4, z + 0.2))
			hold.CanCollide, hold.CanQuery = false, false
			hold.CFrame = at * CFrame.new(x, y + 3.4, z) * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, 0, 1.5)
			flame.Parent = hold
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = LIGHT, 21, 0.75, false, hold
			CollectionService:AddTag(hold, "TombFire")
		end
		local bowl = solid(room, "Fire", V(side * 9.6 - 0.2, 4.4, 32.6), V(side * 9.6 + 0.2, 4.6, 33))
		bowl.CanCollide, bowl.CanQuery = false, false
		bowl:SetAttribute("Big", true)
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = LIGHT, 24, 1.3, false, bowl
		CollectionService:AddTag(bowl, "TombFire")
	end
	model(room, "TombSun", 0, 4.6, back + 1.5)
	model(room, "TombHoardA", -14.6, high, -20.4, 24, V(0.95, 0.95, 0.95))
	model(room, "TombHoardB", 12.6, high, -21, -14, V(0.86, 0.86, 0.86))
	model(room, "TombBase", Plan.Idol.X, high, Plan.Idol.Z)
	solid(room, "Base", V(-2, high, Plan.Idol.Z - 2), V(2, high + 4.25, Plan.Idol.Z + 2))
	solid(room, "Hoard", V(-19, high, -24), V(-10, high + 3, -17.6))
	solid(room, "Hoard", V(9.6, high, -23), V(19.8, high + 3, -19))
	local shaft = solid(room, "Shaft", Plan.Shaft - V(2.7, 0.1, 2.7), Plan.Shaft + V(2.7, 0.1, 2.7), SUN)
	model(room, "TombRoof", Plan.Shaft.X, 12.8, Plan.Shaft.Z)
	shaft.Material, shaft.CanCollide, shaft.CanQuery = Enum.Material.Neon, false, false
	local lamp = solid(room, "Daylight", Plan.Upper - V(0.2, 0.9, 0.2), Plan.Upper + V(0.2, -0.6, 0.2)) -- under the mirror, or its shadow would cover the bridge
	lamp.CanCollide, lamp.CanQuery = false, false
	local day = Instance.new("SpotLight")
	day.Face, day.Angle, day.Range, day.Brightness, day.Color, day.Shadows, day.Parent = Enum.NormalId.Bottom, 110, 26, 2.2, SUN, true, lamp

	-- What moves. The solid part tells the server's truth, the models follow it on every client.
	local door = solid(folder, "DoorBlock", V(-4.2, 0, Plan.Door.Z - 0.7), V(4.2, 11.4, Plan.Door.Z + 0.7))
	model(group("Door"), "TombDoor", 0, 0.1, Plan.Door.Z)
	for _, side in { -1, 1 } do
		for i = 1, 2 do
			model(room, "TombBars", side * (i * 8.75 + 0.2), high, Plan.Rim - 0.5)
		end
		solid(room, "Bars", V(side * Plan.Bridge, high, Plan.Rim - 0.8), V(side * wide, Plan.Roof, Plan.Rim - 0.2))
	end
	local bars = solid(folder, "BarsBlock", V(-Plan.Bridge, floor, Plan.Rim - 0.7), V(Plan.Bridge, 12.6, Plan.Rim - 0.1))
	model(group("Bars"), "TombBars", 0, floor, Plan.Rim - 0.4, 0, V(1, 1.36, 1))
	local cage = solid(folder, "CageBlock", Plan.Idol - V(2.7, 0, 2.7), Plan.Idol + V(2.7, 8.6, 2.7))
	for i = 0, 3 do
		ShopDress.Put(folder:FindFirstChild("Cage") or group("Cage"), "TombBars", at * CFrame.new(Plan.Idol) * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, 2.6), V(0.6, 0.86, 0.6))
	end
	local pots = {}
	for i, spot in Plan.Pots do
		model(room, "TombPlate", Plan.Plates[i].X, floor - 0.06, Plan.Plates[i].Z)
		model(group(`Pot{i}`), "TombPot", spot.X, floor, spot.Z)
		pots[i] = solid(folder, "PotBlock", spot - V(1.7, 0, 1.7), spot + V(1.7, 4.8, 1.7))
	end
	for i, spot in Plan.Mirrors do
		model(group(`Mirror{i}`), "TombMirror", spot.X, high, spot.Z)
		solid(folder, "MirrorBlock", V(spot.X - 1.3, high, spot.Z - 1.3), V(spot.X + 1.3, high + 5.6, spot.Z + 1.3))
	end

	-- Where people press, push and turn.
	local hooks: { [string]: Attachment } = {}
	local function hook(name: string, spot: Vector3)
		local point = Instance.new("Attachment")
		point.Name, point.Parent = name, door
		point.WorldPosition = at * spot
		hooks[name] = point
	end
	hook("Door", Plan.Door - V(0, 0.6, 0))
	for i in Plan.Pots do
		hook(`Pot{i}`, Plan.Pots[i] + V(0, 3, 0))
		hook(`Mirror{i}`, Plan.Mirrors[i])
	end
	folder.Parent = home
	CollectionService:AddTag(folder, "Tomb")
	return { at = at, folder = folder, data = data, door = door, bars = bars, cage = cage, pots = pots, hooks = hooks }
end

return Tomb
