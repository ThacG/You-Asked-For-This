--!strict
-- Builds the crew's capsule and answers questions about it: who is inside, where a seat or shelf is.
-- The capsule never moves in the run server. Contract maps are placed in front of its door.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local Capsules = require(ReplicatedStorage.Common.Capsules)

local CapsuleService = {}

local ROOM = Capsules.Room
local HALF = ROOM.Size / 2
local WALL = ROOM.Wall
local SEAT_AWAY = 3.2 -- studs from a seat's middle, so that getting up does not sit you down again
local ORIGIN = CFrame.new(0, 20, 0) -- middle of the floor. The door faces +Z.
local COLORS = {
	wall = Color3.fromHex("EADFC8"), floor = Color3.fromHex("5B6472"), dark = Color3.fromHex("262B33"), metal = Color3.fromHex("8A93A0"),
	seat = Color3.fromHex("49525D"), locker = Color3.fromHex("65F5BE"), cargo = Color3.fromHex("FFC93A"), red = Color3.fromHex("E0483E"),
	mint = Color3.fromHex("4FD6A0"), screen = Color3.fromHex("14202B"),
	open = Color3.fromHex("3A8C6E"), shut = Color3.fromHex("B8281E"), -- neon shines brighter than its colour
}

export type Shelf = { part: BasePart, prompt: ProximityPrompt }
type Built = {
	model: Model, seats: { Seat }, lockers: { Shelf }, cargo: { Shelf }, slots: { CFrame }, doors: { { part: BasePart, shut: CFrame, open: CFrame } },
	choices: { [string]: ProximityPrompt }, perch: CFrame,
}
local built: Built

CapsuleService.Origin = ORIGIN
CapsuleService.Threshold = ORIGIN * CFrame.new(0, 0, HALF.Z + WALL) -- where a map's ground begins, looking back into the room

-- Everything with a face players can see stays solid, however thin. The camera only stops at solid parts, and behind a panel it sees black.
local function part(parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?): Part
	local item = Instance.new("Part")
	item.Name, item.Size, item.CFrame, item.Color = name, size, ORIGIN * at, color
	item.Anchored = true
	item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	item.Material = Enum.Material.SmoothPlastic
	for key, value in props or {} :: { [string]: any } do
		(item :: any)[key] = value
	end
	item.Parent = parent
	return item
end

-- Modelled pieces are MeshParts in ReplicatedStorage.CapsulePieces, one per surface, all named after their piece. They cover the plain
-- parts, which stay inside as solid cores. Without them the plain capsule is the capsule. on: a moving part to stick to.
local function dress(parent: Instance, piece: string, at: CFrame, on: BasePart?): boolean
	local folder = ReplicatedStorage:FindFirstChild("CapsulePieces")
	local found = false
	for _, ready in if folder then folder:GetChildren() else {} do
		if ready.Name == piece and ready:IsA("BasePart") then
			local skin = ready:Clone()
			skin.CFrame = ORIGIN * at * CFrame.new(skin:GetAttribute("Centre"))
			skin.CanCollide, skin.CanTouch, skin.CanQuery = false, false, false
			if on then
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = on, skin, skin
				skin.Anchored, skin.Massless = false, true
			end
			skin.Parent = parent
			found = true
		end
	end
	return found
end

local function label(on: BasePart, face: Enum.NormalId, text: string, color: Color3): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode = "Label", face, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence, gui.MaxDistance = 0.2, 60
	local words = Instance.new("TextLabel")
	words.Name, words.Size, words.BackgroundTransparency = "Words", UDim2.fromScale(1, 1), 1
	words.Text, words.TextColor3, words.TextScaled = text, color, true
	words.FontFace = Font.new("rbxasset://fonts/families/LuckiestGuy.json") -- as on the screen
	words.Parent, gui.Parent = gui, on
	local inset = Instance.new("UIPadding")
	inset.PaddingLeft, inset.PaddingRight, inset.PaddingTop, inset.PaddingBottom = UDim.new(0.06, 0), UDim.new(0.06, 0), UDim.new(0.08, 0), UDim.new(0.08, 0)
	inset.Parent = words
	return words
end

local function prompt(on: Instance, name: string, object: string, action: string, reach: number): ProximityPrompt
	local item = Instance.new("ProximityPrompt")
	item.Name, item.ObjectText, item.ActionText = name, object, action
	item.MaxActivationDistance, item.HoldDuration, item.RequiresLineOfSight = reach, 0, false
	item.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	item.Parent = on
	return item
end

local function room(model: Model)
	local shell = Instance.new("Folder")
	shell.Name, shell.Parent = "Room", model
	local w, h, d = ROOM.Size.X, ROOM.Size.Y, ROOM.Size.Z
	local door = ROOM.Door
	local side = (w - door.X) / 2
	part(shell, "Floor", Vector3.new(w + WALL * 2, 1, d + WALL * 2), CFrame.new(0, -0.5, 0), COLORS.floor)
	part(shell, "Ceiling", Vector3.new(w + WALL * 2, 1, d + WALL * 2), CFrame.new(0, h + 0.5, 0), COLORS.wall)
	-- The back wall leaves a hole for the window.
	local view = ROOM.Window
	local rim, back = (w + WALL * 2 - view.Width) / 2, -HALF.Z - WALL / 2
	local low, high = view.Y - view.Height / 2, view.Y + view.Height / 2
	part(shell, "Back", Vector3.new(view.Width, low, WALL), CFrame.new(0, low / 2, back), COLORS.wall)
	part(shell, "Back", Vector3.new(view.Width, h - high, WALL), CFrame.new(0, (h + high) / 2, back), COLORS.wall)
	for _, piece in { "CapFloor", "CapBack", "CapSideL", "CapSideR", "CapFront", "CapCeiling" } do
		dress(shell, piece, CFrame.identity)
	end
	for x, words in { [-8.35] = "0 DAYS\nWITHOUT\nINCIDENT", [8.35] = "YOU\nASKED FOR\nTHIS" } do -- in the frames above the cargo
		label(part(shell, "Poster", Vector3.new(4, 2.8, 0.1), CFrame.new(x, 8.75, HALF.Z - 0.2), if x < 0 then COLORS.cargo else COLORS.red), Enum.NormalId.Front, words, if x < 0 then COLORS.dark else COLORS.wall)
	end
	for _, x in { -1, 1 } do
		part(shell, "Back", Vector3.new(rim, h, WALL), CFrame.new(x * (view.Width + rim) / 2, h / 2, back), COLORS.wall)
		part(shell, "Side", Vector3.new(WALL, h, d), CFrame.new(x * (HALF.X + WALL / 2), h / 2, 0), COLORS.wall)
		part(shell, "Front", Vector3.new(side + WALL, h, WALL), CFrame.new(x * (door.X / 2 + (side + WALL) / 2), h / 2, HALF.Z + WALL / 2), COLORS.wall)
		local lamp = part(shell, "Lamp", Vector3.new(7, 0.3, 1), CFrame.new(x * 5, h - 0.15, 0), Color3.fromHex("FFF1CF"), { Material = Enum.Material.Neon })
		local light = Instance.new("SurfaceLight")
		light.Face, light.Range, light.Brightness, light.Angle, light.Color, light.Shadows = Enum.NormalId.Bottom, 18, 0.9, 150, Color3.fromHex("FFE9C4"), false
		light.Parent = lamp
	end
	part(shell, "Lintel", Vector3.new(door.X, h - door.Y, WALL), CFrame.new(0, door.Y + (h - door.Y) / 2, HALF.Z + WALL / 2), COLORS.dark)
end

-- Two panels that slide into the front wall. They sit just inside it.
local function doors(model: Model)
	local list = {}
	local door = ROOM.Door
	for _, x in { -1, 1 } do
		local shut = CFrame.new(x * door.X / 4, door.Y / 2, HALF.Z + WALL / 2)
		local panel = part(model, "Door", Vector3.new(door.X / 2, door.Y, WALL * 0.6), shut, COLORS.metal, { Material = Enum.Material.Metal })
		dress(model, "CapDoor", CFrame.new(x * door.X / 4, 0, HALF.Z + WALL / 2), panel)
		CollectionService:AddTag(panel, "Glide")
		table.insert(list, { part = panel, shut = ORIGIN * shut, open = ORIGIN * shut * CFrame.new(x * (door.X / 2 - 0.1), 0, 0) })
	end
	return list
end

local function seats(model: Model)
	local list = {}
	for index, spot in ROOM.Seats do
		local x, z = spot[1], spot[2]
		local face = CFrame.new(x, 0, z) * CFrame.Angles(0, if x < 0 then -math.pi / 2 else math.pi / 2, 0) -- looking at the middle
		part(model, "SeatBase", Vector3.new(2.6, 1.5, 2.4), face * CFrame.new(0, 0.75, 0.1), COLORS.dark)
		part(model, "SeatBack", Vector3.new(2.6, 4.4, 0.6), face * CFrame.new(0, 3.7, 1.15), COLORS.seat)
		local dressed = dress(model, "CapSeat", face * CFrame.Angles(0, math.pi, 0))
		local seat = Instance.new("Seat")
		seat.Name, seat.Size, seat.CFrame, seat.Color = `Seat{index}`, Vector3.new(2.4, 0.4, 2), ORIGIN * face * CFrame.new(0, 1.7, -0.1), COLORS.red
		seat.Anchored, seat.TopSurface, seat.Material = true, Enum.SurfaceType.Smooth, Enum.Material.Fabric
		seat.Transparency = if dressed then 1 else 0
		seat.CanTouch = false -- its own touch also counts for whoever just got up
		seat.Parent = model
		-- Walking onto it sits you down, jumping gets you up. It reaches a little over the front, and whoever got up has to step away before it takes them again.
		local cushion = part(model, "SeatTouch", Vector3.new(2, 1.6, 2.4), face * CFrame.new(0, 2.6, -0.4), COLORS.seat, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local last: Humanoid? = nil
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			if seat.Occupant then
				last = seat.Occupant
				return
			end
			local gone = last
			while gone and gone == last and not seat.Occupant do
				local root = gone.RootPart
				if not root or ((root.Position - seat.Position) * Vector3.new(1, 0, 1)).Magnitude > SEAT_AWAY then
					last = nil
				end
				task.wait(0.15)
			end
		end)
		cushion.Touched:Connect(function(limb)
			local humanoid = limb.Parent and limb.Parent:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and not humanoid.Sit and not humanoid.PlatformStand and not seat.Occupant
				and Players:GetPlayerFromCharacter(limb.Parent) and humanoid ~= last then
				seat:Sit(humanoid)
			end
		end)
		list[index] = seat
	end
	return list
end

local function lockers(model: Model): { Shelf }
	local list = {}
	for index, spot in ROOM.Lockers do
		local inward = if spot[1] < 0 then 1 else -1
		local body = part(model, `Locker{index}`, Vector3.new(spot[3], 7.6, spot[4]), CFrame.new(spot[1], 3.8, spot[2]), COLORS.locker)
		if not dress(model, "CapLocker", CFrame.new(spot[1], 0, spot[2]) * CFrame.Angles(0, inward * math.pi / 2, 0)) then
			part(model, "LockerHandle", Vector3.new(0.2, 1.2, 0.3), CFrame.new(spot[1] + inward * (spot[3] / 2 + 0.1), 3.6, spot[2] + 0.7), COLORS.dark)
		end
		local plate = part(model, `Plate{index}`, Vector3.new(0.4, 1, spot[4] - 0.3), CFrame.new(spot[1] + inward * (spot[3] / 2 - 0.1), 6.2, spot[2]), COLORS.dark)
		label(plate, if inward > 0 then Enum.NormalId.Right else Enum.NormalId.Left, `LOCKER {index}`, Color3.new(1, 1, 1))
		list[index] = { part = body, prompt = prompt(body, "Use", "Locker", "Open", 6) }
	end
	return list
end

local function cargo(model: Model): ({ Shelf }, { CFrame })
	local shelves: { Shelf }, slots: { CFrame } = {}, {}
	for index, spot in ROOM.Cargo do
		local x, z, w, d = spot[1], spot[2], spot[3], spot[4]
		dress(model, "CapCargo", CFrame.new(x, 0, z) * CFrame.Angles(0, math.pi, 0))
		local back = part(model, `Cargo{index}`, Vector3.new(w, 6, 0.3), CFrame.new(x, 3, z + d / 2 - 0.15), COLORS.cargo)
		for _, y in { 0.7, 3.5 } do
			part(model, "Board", Vector3.new(w, 0.3, d), CFrame.new(x, y, z), COLORS.cargo)
			for column = -1, 1 do
				part(model, "Slot", Vector3.new(1.5, 0.06, 1.5), CFrame.new(x + column * 1.75, y + 0.18, z - 0.1), COLORS.dark)
				table.insert(slots, ORIGIN * CFrame.new(x + column * 1.75, y + 0.2, z - 0.1) * CFrame.Angles(0, math.pi, 0))
			end
		end
		label(part(model, "CargoSign", Vector3.new(w, 1, 0.2), CFrame.new(x, 6.6, z + d / 2 - 0.2), COLORS.dark), Enum.NormalId.Front, "CREW CARGO", COLORS.cargo)
		shelves[index] = { part = back, prompt = prompt(back, "Use", "Crew cargo", "Open", 6.5) }
	end
	return shelves, slots
end

-- Contract board, window and status screen. The client draws what is on them.
local function backWall(model: Model): { [string]: ProximityPrompt }
	local z = -HALF.Z + 0.1
	local function screen(name: string, x: number, width: number, height: number, y: number)
		part(model, name .. "Frame", Vector3.new(width + 0.4, height + 0.4, 0.4), CFrame.new(x, y, z - 0.1), COLORS.dark)
		part(model, name, Vector3.new(width, height, 0.4), CFrame.new(x, y, z - 0.03) * CFrame.Angles(0, math.pi, 0), COLORS.screen) -- deep, because the camera sinks a little into whatever stops it
	end
	screen("ContractBoard", ROOM.Boards.Contracts[1], ROOM.Boards.Contracts[2], 5, 6)
	screen("StatusScreen", ROOM.Boards.Status[1], ROOM.Boards.Status[2], 5, 6)
	-- What lies behind the pane is drawn by each client, see SceneryController. Not the Glass material: that hides pictures and rain.
	local view = ROOM.Window
	part(model, "Window", Vector3.new(view.Width, view.Height, 0.15), CFrame.new(0, view.Y, z - 0.35), Color3.fromHex("BFE3F2"), { Transparency = 0.94, CastShadow = false })
	dress(model, "CapConsole", CFrame.identity)

	local spot = ROOM.Control
	part(model, "Control", Vector3.new(spot[3], 2.6, spot[4]), CFrame.new(spot[1], 1.3, spot[2]), COLORS.dark)
	local choices = {}
	for _, choice in { { "Return", "RETURN", -1, COLORS.mint }, { "Deeper", "GO DEEPER", 1, COLORS.red } } :: { any } do
		local x = spot[1] + choice[3] * spot[3] / 4
		local button = part(model, `{choice[1]}Button`, Vector3.new(spot[4] - 0.7, 0.6, spot[3] / 2 - 0.5), CFrame.new(x, 2.8, spot[2]) * CFrame.Angles(0, -math.pi / 2, 0), choice[4])
		label(button, Enum.NormalId.Top, choice[2], COLORS.dark)
		local sign = part(model, `{choice[1]}Sign`, Vector3.new(spot[3] / 2 - 0.3, 1.1, 0.1), CFrame.new(x, 1.5, spot[2] + spot[4] / 2 + 0.05) * CFrame.Angles(0, math.pi, 0), COLORS.dark)
		label(sign, Enum.NormalId.Front, choice[2], choice[4])
		choices[choice[1]] = prompt(button, "Press", "", choice[2], 7)
		choices[choice[1]].Enabled = false
	end
	return choices
end

-- What the crew sees from the shop. Models cover it when they are there: one airlock for all, tanks and a top per capsule. The plain
-- parts stay as solid cores. Without models the Stapler has its own shape and the others are boxes in their colour.
local function outside(model: Model, capsule: Capsules.Capsule)
	local shell = Instance.new("Folder")
	shell.Name, shell.Parent = "Outside", model
	local front, back = HALF.Z + WALL, -15.5
	local deep, middle = front - back, (front + back) / 2
	local inner = HALF.X + WALL
	for _, x in { -1, 1 } do
		part(shell, "Flank", Vector3.new(7.5, 13, deep), CFrame.new(x * (inner + 3.75), 5.5, middle), capsule.paint)
		part(shell, "Foot", Vector3.new(8, 1.6, deep + 1), CFrame.new(x * (inner + 3.8), 0, middle), COLORS.dark)
	end
	if capsule.id == "Stapler" then
		part(shell, "Jaw", Vector3.new(36, 1.4, 12), CFrame.new(1, 12.9, -3.5), capsule.trim, { Material = Enum.Material.Metal })
		part(shell, "Magazine", Vector3.new(34, 2.4, 8), CFrame.new(2, 14.6, -3.5) * CFrame.Angles(0, 0, math.rad(4)), capsule.trim, { Material = Enum.Material.Metal })
		part(shell, "Arm", Vector3.new(36, 5, 13), CFrame.new(0.5, 19.5, -3.5) * CFrame.Angles(0, 0, math.rad(9)), capsule.paint)
		part(shell, "Nose", Vector3.new(5, 5, 13), CFrame.new(18.3, 22.3, -3.5) * CFrame.Angles(0, 0, math.rad(9)), capsule.trim, { Material = Enum.Material.Metal })
		part(shell, "Hinge", Vector3.new(13.4, 5, 5), CFrame.new(-17, 15, -3.5) * CFrame.Angles(0, math.pi / 2, 0), COLORS.dark, { Shape = Enum.PartType.Cylinder })
	else
		part(shell, "Lid", Vector3.new(37, 6, deep), CFrame.new(0, 15, middle), capsule.paint)
	end
	local dressed = dress(shell, "HullDoor", CFrame.identity)
	if dressed then
		for _, core in shell:GetChildren() do
			if core:IsA("BasePart") and not core:GetAttribute("Surface") then
				core.Transparency, core.CastShadow = 1, false
			end
		end
		dress(shell, `Hull{capsule.id}`, CFrame.identity)
		dress(shell, `Top{capsule.id}`, CFrame.identity)
		for _, x in { -13, 13 } do -- floodlights for the top, so the way back can be seen from far away. No shadows, so the beam stays above the ceiling of the room.
			local flood = part(shell, "Flood", Vector3.one, CFrame.lookAt(Vector3.new(x, 13.5, front + 7), Vector3.new(x * 0.4, 25, front - 2)), COLORS.dark, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("SpotLight")
			light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Shadows = Enum.NormalId.Front, 84, 34, 2.2, Color3.fromHex("DDEBFF"), false
			light.Parent = flood
		end
	end
	local plate = part(shell, "NamePlate", Vector3.new(16, 2, 0.4), CFrame.new(0, 11.4, front + if dressed then 0.75 else 0.2) * CFrame.Angles(0, math.pi, 0), COLORS.dark)
	label(plate, Enum.NormalId.Front, capsule.name, COLORS.cargo)
end

function CapsuleService.Build(capsuleId: string)
	local capsule = Capsules.get(capsuleId) or Capsules.List[1]
	if built then
		built.model:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "Capsule"
	model:SetAttribute("Capsule", capsule.id)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	room(model)
	outside(model, capsule)
	local shelves, slots = cargo(model)
	built = { model = model, seats = seats(model), lockers = lockers(model), cargo = shelves, slots = slots, doors = doors(model), choices = backWall(model), perch = ORIGIN }
	model:SetAttribute("Open", false)
	model.Parent = workspace
end

function CapsuleService.Parts(): Built
	return built
end

function CapsuleService.SetDoors(open: boolean)
	if built.model:GetAttribute("Open") == open then
		return
	end
	built.model:SetAttribute("Open", open)
	for _, side in { "Room", "Outside" } do
		for _, lamp in (built.model :: any)[side]:GetChildren() do
			if lamp:GetAttribute("Surface") == "Glow_state" then
				lamp.Color = if open then COLORS.open else COLORS.shut
			end
		end
	end
	for _, door in built.doors do
		TweenService:Create(door.part, TweenInfo.new(0.9, Enum.EasingStyle.Quad, if open then Enum.EasingDirection.Out else Enum.EasingDirection.In), { CFrame = if open then door.open else door.shut }):Play()
	end
end

-- Inside means past the doors, so standing in the doorway does not count.
function CapsuleService.Contains(position: Vector3): boolean
	local at = ORIGIN:PointToObjectSpace(position)
	return math.abs(at.X) <= HALF.X and math.abs(at.Z) <= HALF.Z and at.Y >= -1 and at.Y <= ROOM.Size.Y
end

-- Inside, in the doorway or right in front of it. Nothing may whisk anybody away from here: the server sees a runner a little late,
-- so somebody who is already in on their own screen can still be a few steps outside on this side.
function CapsuleService.Home(position: Vector3): boolean
	local at = ORIGIN:PointToObjectSpace(position)
	return CapsuleService.Contains(position) or (math.abs(at.X) <= HALF.X + 4 and at.Z > -HALF.Z and at.Z <= HALF.Z + WALL + 16 and at.Y >= -4 and at.Y <= ROOM.Size.Y + 4)
end

-- The free floor in front of a seat, facing the middle of the room.
function CapsuleService.Beside(seat: number): CFrame
	local spot = ROOM.Seats[seat]
	local x = spot[1] - math.sign(spot[1]) * 3.4
	return ORIGIN * CFrame.lookAt(Vector3.new(x, 3, spot[2]), Vector3.new(0, 3, spot[2]))
end

function CapsuleService.SetName(seat: number, name: string)
	local plate = built.model:FindFirstChild(`Plate{seat}`) :: any
	if plate then
		plate.Label.Words.Text = name
	end
end

return CapsuleService
