--!strict
-- What the airport looks like: rubber that runs, curtains that swing, the lever, the red lamps, the flap board and the pictures on the
-- gates, arches that ring and fall over, rain on the glass, the suitcase that rings, luggage that rides along and the late pilot. Only looks and sounds, and the
-- speed of the belts for this player's own body. What is open, what moves and what rings is the server's, see AirportActs.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Airport = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Airport"))
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Belts = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Belts"))
local Obey = require(Client:WaitForChild("Obey"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local GOLD, INK, NAVY = Color3.fromHex("FFE9A8"), Color3.fromHex("141B24"), Color3.fromHex("2F4A6B")
local OPEN, SHUT = Color3.fromHex("3A8C6E"), Color3.fromHex("4A4F58") -- neon burns brighter than its colour
local RED, DIM = Color3.fromHex("FF5A4D"), Color3.fromHex("6E2A26")
local NEAR = 110 -- curtains further away than this hang still
local DROPS = 14 -- on the glass
local OPENED = math.rad(85) -- how far the wings of a gate swing, into the room behind it
local REPEAT = 4 -- studs of belt in one picture
-- On the models the picture lies along their own coordinates, so one tile is one picture of the mesh. Look at this once in Studio: if
-- the picture is too small or runs against the belt, these two numbers are the only ones to change.
local MESH_TILE, MESH_WAY = 1, 1
local FLAPS, BLACK, MINT = Color3.fromHex("1B1C1E"), Color3.fromHex("08090A"), Color3.fromHex("77E6B6")
local CASES = { Color3.fromHex("8C3B2E"), Color3.fromHex("36597A"), Color3.fromHex("9A7646"), Color3.fromHex("4D6B48") } -- while BeltCase1 to 4 have no model

local AirportController = {}

type Strip = { part: BasePart, home: CFrame, out: Vector3, swing: number, phase: number }
type Wing = { looks: { Props.Prop }, foot: CFrame, part: BasePart, angle: number }
type Runner = { art: Texture, belt: number, flow: number }
type Rubber = { part: BasePart, way: Vector3, belt: number, art: Texture? }
local map: Instance?
local mark: Instance? -- the folder with what the server says
local made: { Instance } = {} -- everything of this map that is only on this client
local links: { RBXScriptConnection } = {}
local rubber: { [Instance]: Rubber } = {}
local strips: { [Instance]: Strip } = {}
local runners: { [Instance]: Runner } = {}
local wings: { Wing } = {}
local warnings: { [Instance]: BasePart } = {}
local lamps: { [Instance]: BasePart } = {}
local boards: { { frame: Frame, shown: string? } } = {}
local looks: { Props.Prop } = {}
local drops: { { part: BasePart, pane: BasePart, along: number, y: number, speed: number } } = {}
local case: BasePart?
local caseLook: Props.Prop?
local traffic: Airport.Traffic? -- luggage that only rides along for the looks, every screen has its own
local base: CFrame? -- where the middle of the map space is
local cases: { { look: Props.Prop, face: Vector3 } } = {}
local checked = 0 -- when the graphics level was last asked for
local pilot: BasePart?
local ticks, snores, blink, run = 0, 0, false, 0

local function keep<T>(item: T): T
	table.insert(made, item :: any)
	return item
end

local function follow(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

local function picture(on: GuiObject, name: string?, color: Color3?)
	on:ClearAllChildren()
	for _, one in if name then Airport.Pictures[name] or {} else {} do
		local shape = Instance.new("Frame")
		shape.AnchorPoint, shape.Position, shape.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(one[1], one[2]), UDim2.fromScale(one[3], one[4])
		shape.BackgroundColor3, shape.BorderSizePixel, shape.Rotation, shape.Parent = color or GOLD, 0, one[6], on
		if one[5] == 1 then
			local round = Instance.new("UICorner")
			round.CornerRadius, round.Parent = UDim.new(1, 0), shape
		end
	end
end

-- A dark square on one side of a part, for a picture.
local function panel(part: BasePart, face: Enum.NormalId, share: number, high: number): Frame
	local gui = keep(Instance.new("SurfaceGui"))
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.MaxDistance, gui.Adornee = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30, 0.2, 140, part
	local plate = Instance.new("Frame")
	plate.AnchorPoint, plate.Position, plate.Size, plate.BackgroundColor3, plate.BorderSizePixel = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, high), UDim2.fromScale(share, share), INK, 0
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = plate
	local field = Instance.new("Frame") -- the shapes, so that the square keeps its ratio when they change
	field.Size, field.BackgroundTransparency, field.Parent = UDim2.fromScale(1, 1), 1, plate
	plate.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return field
end

-- The belts ---------------------------------------------------------------------------------------------------------

local function back(): number
	return if mark and mark:GetAttribute("Back") == -1 then -1 else 1
end

local function runs(belt: number): boolean
	local jam = mark and mark:GetAttribute("Jam") :: string?
	return not (jam and table.find(string.split(jam, ","), tostring(belt)))
end

-- This player's body is moved by this player's device, so the speed has to be right here, whatever arrives from the server.
local function speed()
	local way = back()
	for _, one in rubber do
		one.part.AssemblyLinearVelocity = one.way * (if runs(one.belt) then Belts.Speed * way else 0)
	end
end

local function addRubber(part: Instance)
	if not (part:IsA("BasePart") and map and part:IsDescendantOf(map)) then
		return
	end
	local art: Texture? = nil
	if part.Transparency < 1 then
		local new = keep(Instance.new("Texture"))
		new.Texture, new.Face, new.StudsPerTileU, new.StudsPerTileV = Art.of("ShopSurfacePanel.png"), Enum.NormalId.Top, 8, 4
		new.Transparency, new.Parent = 0.35, part
		art = new
	end
	local belt = part:GetAttribute("Belt") :: number
	rubber[part] = { part = part, way = part:GetAttribute("Way") :: Vector3, belt = belt, art = art }
	part.AssemblyLinearVelocity = (part:GetAttribute("Way") :: Vector3) * (if runs(belt) then Belts.Speed * back() else 0)
end

-- The rubber of a model shows its own picture once more, on a layer that can run.
local function addRunner(part: Instance)
	if not (part:IsA("MeshPart") and map and part:IsDescendantOf(map)) then
		return
	end
	local skin = part:FindFirstChildOfClass("SurfaceAppearance")
	local file = if part.TextureID ~= "" then part.TextureID elseif skin then skin.ColorMap else ""
	if file == "" then
		return
	end
	local art = keep(Instance.new("Texture"))
	art.Texture, art.StudsPerTileU, art.StudsPerTileV, art.Parent = file, MESH_TILE, MESH_TILE, part
	runners[part] = { art = art, belt = part:GetAttribute("Belt") :: number, flow = (part:GetAttribute("Flow") :: number?) or 1 }
end

local function addStrip(part: Instance)
	if part:IsA("BasePart") and map and part:IsDescendantOf(map) then
		strips[part] = { part = part, home = part.CFrame, out = part:GetAttribute("Out") :: Vector3, swing = 0, phase = part.Position.X + part.Position.Z }
	end
end

local function addWarning(part: Instance)
	if part:IsA("BasePart") and map and part:IsDescendantOf(map) then
		part.Color = DIM
		warnings[part] = part
	end
end

local function lever(part: Instance)
	if not (part:IsA("BasePart") and map and part:IsDescendantOf(map)) then
		return
	end
	local foot = part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0) -- the axis it turns round
	local home = foot
	local look = if Props.has("ControlLever") then Props.make("ControlLever", 1, RED) else nil
	if look then
		table.insert(looks, look)
		part.LocalTransparencyModifier = 1
	end
	local function lean()
		local mode = mark and mark:GetAttribute("Lever")
		local goal = foot * CFrame.Angles(if mode == "Warn" or mode == "Back" then 0.8 else -0.5, 0, 0) -- towards whoever pulls it
		part.CFrame = goal * CFrame.new(0, part.Size.Y / 2, 0)
		if look then
			Props.put(look, goal)
		end
	end
	lean()
	if mark then
		follow(mark:GetAttributeChangedSignal("Lever"), function()
			lean()
			local mode = mark and mark:GetAttribute("Lever")
			if mode == "Warn" then
				Sfx.at(home.Position, "LeverPull", 0.9, 70)
				Sfx.play("CallBell", 0.35, 0.8) -- everywhere, because everybody may stand on a belt
			end
		end)
	end
end

-- Gates and the board --------------------------------------------------------------------------------------------------

local function light(lamp: BasePart)
	local open = mark and mark:GetAttribute("Shown") == Belts.Marks[lamp:GetAttribute("Gate") :: number]
	lamp.Color, lamp.Material = if open then OPEN else SHUT, if open then Enum.Material.Neon else Enum.Material.SmoothPlastic
	local glow = lamp:FindFirstChildOfClass("SpotLight")
	if glow then
		glow.Enabled = open == true
	end
end

local function addLamp(part: Instance)
	if part:IsA("BasePart") and map and part:IsDescendantOf(map) then
		local glow = keep(Instance.new("SpotLight"))  -- downwards, or the ceiling gets a green glare
		glow.Face, glow.Angle, glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = Enum.NormalId.Bottom, 130, Color3.fromHex("77E6B6"), 18, 2, false, part
		lamps[part] = part
		light(part)
	end
end

local function swing(one: Wing)
	local there = one.part:IsDescendantOf(workspace)
	for i, look in one.looks do
		local side = if i == 1 then -1 else 1
		Props.put(look, if there then one.foot * CFrame.new(side * Airport.Gate.hinge, 0, Airport.Gate.deep) * CFrame.Angles(0, if i == 1 then one.angle else math.pi - one.angle, 0) else nil)
	end
end

local function gate(part: Instance)
	if not (part:IsA("BasePart") and map and part:IsDescendantOf(map)) then
		return
	end
	local shut = part.CFrame
	local wide = part.Size.X >= part.Size.Z
	local modelled = Props.has("GateLeaf")
	if modelled then -- two wings that swing, both the same model
		local wing: Wing = { looks = { Props.make("GateLeaf", 1, NAVY), Props.make("GateLeaf", 1, NAVY) }, part = part, angle = if part:GetAttribute("Open") then OPENED else 0,
			foot = CFrame.lookAlong(shut.Position - Vector3.yAxis * 4.5, -(part:GetAttribute("Out") :: Vector3)) * CFrame.new(0, 0, Airport.Gate.out) }
		table.move(wing.looks, 1, 2, #looks + 1, looks)
		table.insert(wings, wing)
		swing(wing)
	end
	for _, face in if modelled then {} elseif wide then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right } do
		picture(panel(part, face, 0.7, 0.35), part:GetAttribute("Mark") :: string)
	end
	-- And once more above the door, where it stays while the leaf is away.
	local out = part:GetAttribute("Out") :: Vector3
	local name = part:GetAttribute("Mark") :: string
	local sign = keep(Instance.new("Part"))
	sign.Size, sign.Color, sign.Anchored, sign.CanCollide, sign.CanQuery, sign.CastShadow = if modelled then Vector3.new(8, 1.8, 0.05) else Vector3.new(8, 3.4, 0.2), INK, true, false, false, false
	sign.CFrame = CFrame.lookAlong(shut.Position + (if modelled then Vector3.yAxis * (Airport.Gate.field.Y - 4.5) + out * (Airport.Gate.out + Airport.Gate.field.Z) else Vector3.yAxis * 7 + out * 0.9), out) -- the dark field over the door
	sign.Parent = workspace
	local field = panel(sign, Enum.NormalId.Front, 0.86, 0.5)
	local edge = Instance.new("Frame") -- a line of light round the whole plate
	edge.AnchorPoint, edge.Position, edge.Size, edge.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, -12, 1, -12), 1
	local line = Instance.new("UIStroke")
	line.Thickness, line.Color, line.Parent = 4, MINT, edge
	edge.Parent = (field.Parent :: Instance).Parent
	local shine = Instance.new("SurfaceLight") -- forwards only, so the ceiling shows no spot
	shine.Face, shine.Angle, shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Enum.NormalId.Front, 95, MINT, 18, 1.8, false, sign
	local function glow()
		local open = part:GetAttribute("Open") == true
		picture(field, name, if open then MINT else nil)
		line.Enabled, shine.Enabled = open, open
	end
	glow()
	local function stand(first: boolean)
		local open = part:GetAttribute("Open") == true
		local goal = shut + Vector3.yAxis * (if open then 8.6 else 0) -- up into the wall, so that nothing swings at anybody
		if not first then
			Sfx.at(shut.Position, "LockerDoor", 0.6, 60, if open then 1.1 else 0.7)
		end
		if modelled then
			return -- the wings swing, see frame
		elseif first or Ui.calm() then
			part.CFrame = goal
		else
			TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { CFrame = goal }):Play()
		end
	end
	if part:GetAttribute("Open") then
		stand(true)
	end
	follow(part:GetAttributeChangedSignal("Open"), function()
		glow()
		stand(false)
	end)
end

local function flap(one: { frame: Frame, shown: string? })
	local name = mark and mark:GetAttribute("Shown") :: string?
	if one.shown == name then
		return
	end
	local first = one.shown == nil
	one.shown = name
	task.spawn(function() -- it rattles through the others first
		for i = 1, if first or Ui.calm() then 0 else 7 do
			if not one.frame.Parent or one.shown ~= name then
				return
			end
			picture(one.frame, Belts.Marks[i % #Belts.Marks + 1])
			task.wait(0.09)
		end
		if one.frame.Parent and one.shown == name then
			picture(one.frame, name)
		end
	end)
end

local function board(home: Instance)
	if not (map and home:IsDescendantOf(map)) then
		return
	end
	local at, face = home:GetAttribute("At") :: Vector3?, home:GetAttribute("Face") :: Vector3?
	if not at or not face then
		return
	end
	-- Two flaps wide and four high, flat on the left end of the model's own rows. The others stay as they are.
	local shape = Airport.Flaps
	local sheet = keep(Instance.new("Part"))
	sheet.Size, sheet.Color, sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CastShadow = Vector3.new(shape.wide, shape.high, 0.04), BLACK, true, false, false, false
	sheet.CFrame = CFrame.lookAlong(at, -face) * CFrame.new(shape.x, shape.y, if Props.has("FlapBoard") then shape.out else shape.plain) * CFrame.Angles(0, math.pi, 0)
	sheet.Parent = workspace
	local one = { frame = panel(sheet, Enum.NormalId.Front, 0.92, 0.5), shown = nil :: string? }
	local plate = one.frame.Parent :: Frame
	local gui = plate.Parent :: SurfaceGui
	plate.BackgroundTransparency, plate.ZIndex = 1, 2
	for column = 0, 1 do
		for row = 0, 7 do -- two halves each
			local leaf = Instance.new("Frame")
			leaf.Position, leaf.Size = UDim2.new(column / 2, 3, row / 8, if row % 2 == 0 then 4 else 1), UDim2.new(1 / 2, -6, 1 / 8, -5)
			leaf.BackgroundColor3, leaf.BorderSizePixel, leaf.ZIndex, leaf.Parent = FLAPS, 0, 1, gui
			if column == 0 then -- the gap goes through the picture too, because the picture is painted on the flaps
				local gap = Instance.new("Frame")
				gap.AnchorPoint, gap.Position, gap.Size = Vector2.new(0, 0.5), UDim2.fromScale(0, row / 8), UDim2.new(1, 0, 0, if row % 2 == 0 then 5 else 2)
				gap.BackgroundColor3, gap.BorderSizePixel, gap.ZIndex, gap.Parent = BLACK, 0, 3, gui
			end
		end
	end
	local seam = Instance.new("Frame")
	seam.AnchorPoint, seam.Position, seam.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0), UDim2.new(0, 4, 1, 0)
	seam.BackgroundColor3, seam.BorderSizePixel, seam.ZIndex, seam.Parent = BLACK, 0, 3, gui
	table.insert(boards, one)
	flap(one)
	local function fell()
		if home:GetAttribute("Broken") then
			sheet:Destroy()
			Sfx.at(at, "SmashWood", 0.8, 110)
		end
	end
	follow(home:GetAttributeChangedSignal("Broken"), fell)
	fell()
end

-- Arches ---------------------------------------------------------------------------------------------------------------

local function arch(home: Instance)
	if not (map and home:IsDescendantOf(map)) then
		return
	end
	local at = home:GetAttribute("At") :: Vector3
	local function fall(first: boolean)
		if not home:GetAttribute("Down") then
			return
		end
		local foot = at - Vector3.yAxis * 6.1
		local lying = CFrame.fromAxisAngle(home:GetAttribute("Axis") :: Vector3, math.pi / 2) -- onto its side, about its feet
		for _, part in home:GetDescendants() do
			if part:IsA("BasePart") then
				local goal = CFrame.new(foot + Vector3.yAxis * 1.5) * lying * (part.CFrame - foot)
				if first or Ui.calm() then
					part.CFrame = goal
				else
					TweenService:Create(part, TweenInfo.new(0.7, Enum.EasingStyle.Bounce), { CFrame = goal }):Play()
				end
			end
		end
		if not first then
			Sfx.at(at, "GateBonk", 0.8, 90)
		end
	end
	fall(true)
	follow(home:GetAttributeChangedSignal("Down"), function()
		fall(false)
	end)
	follow(home:GetAttributeChangedSignal("Rang"), function()
		for i = 0, 3 do
			task.delay(i * 0.25, Sfx.at, at, "DetectorBeep", 0.8, Belts.Loud, if home:GetAttribute("By") == "Hunter" then 0.8 else 1.1)
		end
		for _, part in home:GetDescendants() do
			local surface = part:GetAttribute("Surface") :: string?
			if part:IsA("BasePart") and part.Name == "ArchLamp" and part.Color ~= RED and (not surface or string.find(surface, "^Glow_")) then
				local before = part.Color
				part.Color = RED
				task.delay(1.2, function()
					part.Color = before
				end)
			end
		end
	end)
end

-- The rest ---------------------------------------------------------------------------------------------------------------

local function glass(pane: Instance)
	if not (pane:IsA("BasePart") and map and pane:IsDescendantOf(map)) or Ui.calm() then
		return
	end
	local random = Random.new()
	for _ = 1, DROPS do
		local drop = keep(Props.plain(Vector3.new(0.08, random:NextNumber(0.5, 1.1), 0.08), Color3.fromHex("CFE3F2")))
		drop.Transparency = 0.45
		table.insert(drops, { part = drop, pane = pane, along = random:NextNumber(-0.48, 0.48), y = random:NextNumber(0, 1), speed = random:NextNumber(0.15, 0.5) })
	end
end

local TAGS = {
	AirportRubber = addRubber, AirportRunner = addRunner, AirportStrip = addStrip, AirportWarning = addWarning, AirportLever = lever, AirportGate = gate, AirportGateLamp = addLamp,
	AirportBoard = board, AirportArch = arch, AirportPane = glass,
	AirportCase = function(part: Instance)
		if part:IsA("BasePart") and map and part:IsDescendantOf(map) then
			case = part
			if Props.has("RingingCase") then
				caseLook = Props.make("RingingCase", 1, RED)
				part.LocalTransparencyModifier = 1
			end
		end
	end,
	AirportPilot = function(part: Instance)
		if not (part:IsA("BasePart") and map and part:IsDescendantOf(map)) then
			return
		end
		pilot = part
		follow(part:GetAttributeChangedSignal("Awake"), function()
			if part:GetAttribute("Awake") then
				Sfx.play("OfferChime", 0.5, 1.2) -- over the loudspeaker
			end
		end)
	end,
} :: { [string]: (Instance) -> () }

local function leave()
	map, mark, case, pilot, traffic, base = nil, nil, nil, nil, nil, nil
	if caseLook then
		Props.drop(caseLook)
		caseLook = nil
	end
	for _, one in cases do
		Props.drop(one.look)
	end
	for _, link in links do
		link:Disconnect()
	end
	for _, item in made do
		item:Destroy()
	end
	for _, look in looks do
		Props.drop(look)
	end
	for _, list in { links, made, looks, rubber, runners, wings, strips, warnings, lamps, boards, drops, cases } :: { any } do
		table.clear(list)
	end
end

-- A case as it lies on the belt: three studs wide, two deep, its middle on the rubber.
local function plainCase(color: Color3): Props.Prop
	local pieces = { { part = Props.plain(Vector3.new(3, 1.2, 2), color), at = CFrame.new(0, 0.6, 0) } }
	for _, side in { -0.85, 0.85 } do
		table.insert(pieces, { part = Props.plain(Vector3.new(0.3, 1.26, 2.06), color:Lerp(INK, 0.6)), at = CFrame.new(side, 0.6, 0) })
	end
	table.insert(pieces, { part = Props.plain(Vector3.new(0.8, 0.2, 0.2), INK), at = CFrame.new(0, 0.7, 1.1) })
	return { pieces = pieces, scale = 1 }
end

-- On the lowest graphics level nothing rides along.
local function luggage()
	checked = os.clock()
	local look = Obey.look()
	local want = if traffic and look.extras then math.min(#traffic.rides, if look.mirror then 24 else 12) else 0
	while #cases > want do
		Props.drop((table.remove(cases) :: any).look)
	end
	while #cases < want do
		local kind = #cases % #CASES + 1
		table.insert(cases, { look = if Props.has(`BeltCase{kind}`) then Props.make(`BeltCase{kind}`, 1, CASES[kind]) else plainCase(CASES[kind]), face = Vector3.zero })
	end
end

local function ride(dt: number)
	if os.clock() - checked > 1 then
		luggage()
	end
	if not traffic or not base or #cases == 0 then
		return
	end
	Airport.ride(traffic, math.min(dt, 0.25), back(), runs)
	for i, one in cases do
		local at = traffic.rides[i]
		local way = (base :: CFrame):VectorToWorldSpace(Vector3.new(-at.dx, 0, at.dz))
		local face = one.face + way * math.min(1, dt * 6)
		one.face = if one.face.Magnitude < 0.5 or face.Magnitude < 0.1 then way else face.Unit
		if one.face.Magnitude > 0.5 then
			Props.put(one.look, CFrame.lookAlong((base :: CFrame) * Vector3.new(-at.x, Belts.High - 0.05, at.z), one.face) * CFrame.Angles(0, at.turn, 0))
		end
		for _, piece in one.look.pieces do
			piece.part.LocalTransparencyModifier = 1 - at.seen
		end
	end
end

local function begin(folder: Instance) -- the server's folder is there, and with it everything else of the place
	if not map or mark or not folder:IsDescendantOf(map) then
		return
	end
	mark = folder
	task.spawn(function()
		local net = folder:WaitForChild("Net", 20)
		if net and mark == folder then
			base = folder:GetAttribute("Base") :: CFrame
			traffic = Airport.traffic(HttpService:JSONDecode((net :: StringValue).Value), 12, Random.new())
			luggage()
		end
	end)
	for tag, take in TAGS do
		follow(CollectionService:GetInstanceAddedSignal(tag), take)
		for _, item in CollectionService:GetTagged(tag) do
			take(item)
		end
	end
	follow(CollectionService:GetInstanceRemovedSignal("AirportRubber"), function(part) -- streamed out
		rubber[part] = nil
	end)
	follow(CollectionService:GetInstanceRemovedSignal("AirportRunner"), function(part)
		runners[part] = nil
	end)
	follow(CollectionService:GetInstanceRemovedSignal("AirportStrip"), function(part)
		strips[part] = nil
	end)
	follow(CollectionService:GetInstanceRemovedSignal("AirportWarning"), function(part)
		warnings[part] = nil
	end)
	follow(CollectionService:GetInstanceRemovedSignal("AirportGateLamp"), function(part)
		lamps[part] = nil
	end)
	follow(folder:GetAttributeChangedSignal("Back"), speed)
	follow(folder:GetAttributeChangedSignal("Jam"), speed)
	follow(folder:GetAttributeChangedSignal("Shown"), function()
		for _, one in boards do
			flap(one)
		end
		for _, lamp in lamps do
			light(lamp)
		end
	end)
	follow(folder:GetAttributeChangedSignal("Flaps"), function()
		Sfx.play("SkeletonRattle", 0.16, 1.5) -- softly, everywhere
	end)
	speed()
end

local function enter(folder: Instance)
	if folder.Name ~= "ContractMap" or folder:GetAttribute("Place") ~= "Airport" then
		return
	end
	leave()
	map = folder
	follow(CollectionService:GetInstanceAddedSignal("Airport"), begin)
	for _, item in CollectionService:GetTagged("Airport") do
		begin(item)
	end
end

local function frame(dt: number)
	if not map or not mark then
		return
	end
	local calm, now = Ui.calm(), os.clock()
	-- The picture on the rubber runs as fast as the rubber.
	run = (run + dt * Belts.Speed * back()) % REPEAT
	for _, one in rubber do
		if one.art and runs(one.belt) then
			one.art.OffsetStudsV = run
		end
	end
	for _, one in runners do
		if runs(one.belt) then
			one.art.OffsetStudsV = (run * one.flow * MESH_WAY / REPEAT * MESH_TILE) % MESH_TILE
		end
	end
	for _, one in wings do
		local goal = if one.part:GetAttribute("Open") or not one.part:IsDescendantOf(workspace) then OPENED else 0
		if one.angle ~= goal then
			local step = if calm then OPENED else dt * 3.2
			one.angle += math.clamp(goal - one.angle, -step, step)
			swing(one)
		end
	end
	local red = mark:GetAttribute("Lever") == "Warn" and (calm or now % 0.5 < 0.25)
	if red ~= blink then
		blink = red
		for _, lamp in warnings do
			lamp.Color, lamp.Material = if red then RED else DIM, if red then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	-- Whoever comes through a curtain pushes it ahead.
	local eye = workspace.CurrentCamera.CFrame.Position
	local bodies: { BasePart } = {}
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character.PrimaryPart
		if root and (root.Position - eye).Magnitude < NEAR then
			table.insert(bodies, root)
		end
	end
	ride(dt)
	for _, one in strips do
		if (one.home.Position - eye).Magnitude > NEAR then
			continue
		end
		local goal = if calm then 0 else math.sin(now * 1.7 + one.phase) * 0.05
		for _, item in cases do
			local off = item.look.pieces[1].part.Position - one.home.Position
			if off.Magnitude < 6.5 and math.abs(off:Dot(one.out)) < 3 then
				goal = (if item.face:Dot(one.out) >= 0 then 1 else -1) * (3 - math.abs(off:Dot(one.out))) * 0.25
			end
		end
		for _, root in bodies do
			local off = root.Position - one.home.Position
			if math.abs(off.Y) < 7 and off.Magnitude < 5.5 then
				local through = off:Dot(one.out)
				goal = math.clamp((if root.AssemblyLinearVelocity:Dot(one.out) >= 0 then 1 else -1) * (3 - math.abs(through)) * 0.4, -1.1, 1.1)
			end
		end
		one.swing += (goal - one.swing) * math.min(1, dt * 9)
		local axis = Vector3.yAxis:Cross(one.out)
		local top = one.home.Position + Vector3.yAxis * one.part.Size.Y / 2
		one.part.CFrame = CFrame.new(top) * CFrame.fromAxisAngle(axis, -one.swing) * CFrame.new(0, -one.part.Size.Y / 2, 0) * one.home.Rotation
	end
	for _, one in drops do
		one.y -= dt * one.speed
		if one.y < 0 then
			one.y, one.along = 1, math.random() * 0.96 - 0.48
		end
		local size = one.pane.Size
		one.part.CFrame = one.pane.CFrame * CFrame.new(-0.25, (one.y - 0.5) * (size.Y - 1), one.along * size.Z)
	end
	if caseLook and case and case.Parent then
		Props.put(caseLook, if case:GetAttribute("Stopped") then nil else case.CFrame * CFrame.new(0, -case.Size.Y / 2, 0))
	end
	if case and case.Parent and not case:GetAttribute("Stopped") and now >= ticks then
		ticks = now + 1
		Sfx.at(case.Position, "Clock", 0.5, 45, 1.2)
	elseif case and case:GetAttribute("Stopped") then
		Sfx.at(case.Position, "PhoneRing", 0.6, 70, 1.3)
		Props.puffs(case.Position, 3, 1.2)
		case = nil
	end
	if pilot and pilot.Parent and not pilot:GetAttribute("Awake") and now >= snores then
		snores = now + 5
		Sfx.at(pilot.Position, "ProblemYawn", 0.4, 40, 0.7)
	end
end

function AirportController.Start()
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	RunService.RenderStepped:Connect(frame)
end

return AirportController
