--!strict
-- What the arctic looks like: frost at the edge of the screen, breath, a small thermometer, the web and the hole in the ice, the flames
-- of the fire baskets, the northern lights and the mammoth that walks off. Only looks: every number and every hole is the server's.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Cold = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Cold"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Sticker = require(Client:WaitForChild("Sticker"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local WHITE, DARK = Color3.fromHex("F2FBFF"), Color3.fromHex("0E2C46")
local TILE = 40 -- studs of the lake that one picture covers
local GREEN, VIOLET = Color3.fromHex("6FFFC0"), Color3.fromHex("9A8CFF")

local FrostController = {}

type Screen = { gui: ScreenGui, ice: ScreenGui, rim: { Frame }, fill: Frame, word: TextLabel, edge: UIStroke, base: Frame }
local map: Instance?
local screen: Screen?
local links: { RBXScriptConnection } = {}
local made: { Instance } = {} -- everything of this map that is only on this client
local marks: { [BasePart]: Instance } = {} -- the web or the rim on a slab of ice
local fires: { [Instance]: { Instance } } = {}
local lights: { { beam: Beam, phase: number } } = {}
local breath, honk, last = 0, 0, 30

local function keep(item: Instance): Instance
	table.insert(made, item)
	return item
end

local function thin(size: Vector3, at: CFrame, color: Color3, clear: number): Part
	local part = Props.plain(size, color)
	part.CFrame, part.Transparency = at, clear
	return part
end

-- The white web before it breaks, then dark water with a pale rim.
local function crack(slab: BasePart)
	local old = marks[slab]
	if old then
		old:Destroy()
		marks[slab] = nil
	end
	local state = slab:GetAttribute("State")
	local picture = slab:FindFirstChildOfClass("Texture")
	if picture then
		picture.Transparency = if state and state ~= "Web" then 1 else 0
	end
	if not state then
		return
	end
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	local top = slab.CFrame * CFrame.new(0, slab.Size.Y / 2 + 0.05, 0)
	local random = Random.new(((slab:GetAttribute("Cell") :: number?) or 0) + 5)
	if state == "Web" then
		thin(Vector3.new(slab.Size.X - 0.2, 0.04, slab.Size.Z - 0.2), top, WHITE, 0.55).Parent = folder -- the ice turns pale before it gives way
		for i = 1, 9 do
			local turn, long = i * 0.7 + random:NextNumber(0, 0.4), random:NextNumber(2.5, 5)
			thin(Vector3.new(0.16, 0.06, long), top * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -long / 2), WHITE, 0.1).Parent = folder
			thin(Vector3.new(long * 0.6, 0.06, 0.12), top * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -long * 0.7) * CFrame.Angles(0, 0.3, 0), WHITE, 0.25).Parent = folder
		end
	else
		for i = 0, 3 do
			local side = top * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, -slab.Size.X / 2 + 0.3)
			thin(Vector3.new(slab.Size.X, 0.14, 0.5), side, WHITE, 0.15).Parent = folder
		end
		thin(Vector3.new(slab.Size.X - 1, 0.1, slab.Size.Z - 1), top * CFrame.new(0, -2.1, 0), DARK, 0.3).Parent = folder
	end
	marks[slab] = folder
	local me = Players.LocalPlayer.Character
	if me and (me:GetPivot().Position - slab.Position).Magnitude < Cold.Heard + 4 then
		Sfx.at(slab.Position, if state == "Web" then "CeilingCreak" else "IceBreak", 0.8, 60, if state == "Web" then 1.5 else 1)
	end
end

local function ice(slab: Instance)
	if slab:IsA("BasePart") then
		-- One picture over four squares, so the cracks run on from slab to slab.
		local index = ((slab:GetAttribute("Cell") :: number?) or 1) - 1
		local picture = Instance.new("Texture")
		picture.Texture, picture.Face, picture.StudsPerTileU, picture.StudsPerTileV = Art.of("PlaceSurfaceArcticIce.png"), Enum.NormalId.Top, TILE, TILE
		picture.OffsetStudsU, picture.OffsetStudsV, picture.Parent = index % Cold.Cells * Cold.Cell % TILE, -(index // Cold.Cells * Cold.Cell) % TILE, slab
		keep(picture)
		table.insert(links, slab:GetAttributeChangedSignal("State"):Connect(function()
			crack(slab)
		end))
		crack(slab)
	end
end

local function douse(part: Instance)
	for _, item in fires[part] or {} do
		item:Destroy()
	end
	fires[part] = nil
end

local function burning(part: BasePart, at: Vector3, size: number, range: number)
	local hook = Instance.new("Attachment")
	hook.Parent = workspace.Terrain
	hook.WorldPosition = at
	local flame = Props.flames(hook, size, if Ui.calm() then 3 else 7)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FF9A4A"), range, 1.6, false, hook
	fires[part] = { hook, flame }
end

-- A lit basket burns until the time the server gave.
local function basket(part: Instance)
	if not part:IsA("BasePart") or part:GetAttribute("Gadget") ~= "Brazier" then
		return
	end
	local function look()
		douse(part)
		if (part:GetAttribute("Burns") or 0) > workspace:GetServerTimeNow() then
			burning(part, part.Position + Vector3.yAxis * (part.Size.Y / 2 + 0.6), 2.4, 18)
		end
	end
	table.insert(links, part:GetAttributeChangedSignal("Burns"):Connect(look))
	look()
end

-- A soft upright curtain of light. The ones in the sky are painted, see vfx/PolarSky.
local function curtain(from: Vector3, to: Vector3, wide: number, color: Color3, clear: number, parent: Instance)
	local low, high = Instance.new("Attachment"), Instance.new("Attachment")
	low.Parent, high.Parent = workspace.Terrain, workspace.Terrain
	low.WorldPosition, high.WorldPosition = from, to
	low.Axis, high.Axis = Vector3.yAxis, Vector3.yAxis
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.Segments, beam.FaceCamera = low, high, wide, wide * 0.6, 12, true
	beam.Color, beam.LightEmission, beam.LightInfluence = ColorSequence.new(color, VIOLET), 1, 0
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, clear), NumberSequenceKeypoint.new(0.7, clear + 0.06), NumberSequenceKeypoint.new(1, 1) })
	beam.CurveSize0, beam.CurveSize1, beam.Parent = 40, -40, parent
	keep(low)
	keep(high)
	keep(beam)
	table.insert(lights, { beam = beam, phase = #lights * 1.7 })
end

-- The end of the northern lights comes down to the ground.
local function find(part: Instance)
	if not part:IsA("BasePart") then
		return
	end
	if part:GetAttribute("Find") == "AuroraEnd" then
		for i = 0, 3 do
			local at = part.Position + Vector3.new(math.sin(i * 1.6) * 5, 0, math.cos(i * 1.6) * 5)
			curtain(at, at + Vector3.new(0, 150, 0), 9, if i % 2 == 0 then GREEN else VIOLET, 0.7, workspace)
		end
	elseif part:GetAttribute("Find") == "MammothIce" then
		local function walk()
			local started = part:GetAttribute("Thawed") :: number?
			local folder = map
			if not started or not folder then
				return
			end
			local parts = {}
			for _, item in folder:GetDescendants() do
				if item:IsA("BasePart") and item.Name == "Mammoth" and (item.Position - part.Position).Magnitude < 24 then
					table.insert(parts, { part = item, at = item.CFrame })
				end
			end
			Sfx.at(part.Position, "IceBreak", 0.9, 90)
			local connection: RBXScriptConnection
			connection = RunService.RenderStepped:Connect(function()
				local t = workspace:GetServerTimeNow() - started
				for _, one in parts do
					local step = one.at * CFrame.new(0, math.abs(math.sin(t * 4)) * 0.35, t * 5) -- it looks along +Z
					one.part.CFrame = step
					one.part.LocalTransparencyModifier = math.clamp((t - 6) / 2, 0, 1)
				end
				if t > 8 then
					connection:Disconnect()
				end
			end)
			table.insert(links, connection)
		end
		table.insert(links, part:GetAttributeChangedSignal("Thawed"):Connect(walk))
		walk()
	end
end

local function hang(): Screen
	local gui = Kit.gui("RunFrost", 3)
	local ice = Ui.make("ScreenGui", { Name = "RunFrostRim", DisplayOrder = 2, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None }, gui.Parent) :: ScreenGui -- up to the edge of the glass
	local rim = {}
	for i, side in { { 0, 0, 1, 0.22, 90 }, { 0, 0.78, 1, 0.22, 270 }, { 0, 0, 0.16, 1, 0 }, { 0.84, 0, 0.16, 1, 180 } } do
		local frame = Ui.make("Frame", { Name = "Frost", Position = UDim2.fromScale(side[1], side[2]), Size = UDim2.fromScale(side[3], side[4]), BackgroundColor3 = WHITE, BorderSizePixel = 0, Visible = false, Active = false }, ice)
		Ui.make("UIGradient", { Rotation = side[5], Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }, frame)
		rim[i] = frame
	end
	local base = Ui.make("Frame", { Name = "Warmth", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.63, 0), Size = UDim2.fromOffset(168, 50), BackgroundTransparency = 1 }, gui)
	Kit.fit(gui, base)
	local plate, edge = Hardware.pane(base, 0, 0, 168, 50)
	local word = Sticker.loud(Kit.text(plate, "", 12, 5, 146, 22, 18, Kit.MINT)) -- readable on snow too
	local well = Kit.box(plate, 12, 31, 144, 10, Hardware.INK, 5)
	local fill = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.MINT }, well)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 5) }, fill)
	Ui.make("Frame", { Position = UDim2.fromScale(Cold.Low / Cold.Full, 0), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = Kit.IVORY, ZIndex = 3 }, well)
	return { gui = gui, ice = ice, rim = rim, fill = fill, word = word, edge = edge, base = base }
end

local function leave()
	map = nil
	for _, link in links do
		link:Disconnect()
	end
	for _, item in made do
		item:Destroy()
	end
	for _, item in marks do
		item:Destroy()
	end
	for part in table.clone(fires) do
		douse(part)
	end
	table.clear(links)
	table.clear(made)
	table.clear(marks)
	table.clear(lights)
	if screen then
		screen.gui:Destroy()
		screen.ice:Destroy()
		screen = nil
	end
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map or new:GetAttribute("Place") ~= "Arctic" then
		return
	end
	leave()
	map, last = new, 100
	for tag, meet in { ArcticIce = ice, PlaceGadget = basket, Find = find } :: { [string]: (Instance) -> () } do
		table.insert(links, CollectionService:GetInstanceAddedSignal(tag):Connect(meet))
		for _, item in CollectionService:GetTagged(tag) do
			task.spawn(meet, item)
		end
	end
	local camp = new:GetAttribute("Campfire") :: Vector3?
	if camp then
		local part = Props.plain(Vector3.one, WHITE)
		part.Transparency = 1
		keep(part)
		burning(part, camp + Vector3.yAxis * 1.8, 4, 30)
	end
end

local function frame(dt: number)
	local folder = map
	if not folder then
		return
	end
	local me, t = Players.LocalPlayer, os.clock()
	local calm = Ui.calm()
	for _, one in lights do
		if not calm then
			one.beam.CurveSize0, one.beam.CurveSize1 = 40 * math.sin(t * 0.13 + one.phase), -40 * math.cos(t * 0.11 + one.phase)
		end
	end
	local character = me.Character
	-- A block of ice does not break itself out.
	local own = character and character:FindFirstChild("Thaw", true)
	local prompt = own and own:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Enabled = false
	end
	local horn = folder:GetAttribute("Horn") :: Vector3?
	if horn and t >= honk then
		honk = t + 1.6
		Sfx.at(horn, "TaxiHorn", 0.9, 260, 0.6)
		Props.puffs(horn + Vector3.yAxis * 3, 2, 1.4)
	end
	local warmth = me:GetAttribute("Warmth") :: number?
	if not warmth then
		if screen then
			Kit.show(screen.gui, false)
			screen.ice.Enabled = false
		end
		return
	end
	local now = screen or hang()
	screen = now
	Kit.show(now.gui, true)
	now.ice.Enabled = true
	now.fill.Size = UDim2.fromScale(math.clamp(warmth / Cold.Full, 0, 1), 1)
	local tone = if warmth < Cold.Low then Color3.fromHex("8FD4FF") elseif warmth < 60 then Kit.YELLOW else Kit.MINT
	local word = if (me:GetAttribute("Cocoa") or 0) > workspace:GetServerTimeNow() then "COCOA WARM" elseif me:GetAttribute("Warmed") then "LIT UP" elseif warmth < Cold.Low then "FREEZING" elseif me:GetAttribute("Wet") then "WET AND COLD" else "WARMTH"
	now.word.Text, now.word.TextColor3, now.edge.Color, now.fill.BackgroundColor3 = word, tone, tone, tone
	now.base.Rotation = if warmth < 15 and not calm then math.sin(t * 24) else 0
	local thick = math.clamp((Cold.Low - warmth) / Cold.Low, 0, 1)
	local pulse = if calm or thick == 0 then 0 else 0.04 * math.sin(t * 3)
	for _, side in now.rim do
		side.Visible = thick > 0
		side.BackgroundTransparency = math.clamp(0.75 - thick * 0.6 + pulse + (if calm then 0.12 else 0), 0, 1)
	end
	if warmth < Cold.Low and last >= Cold.Low then
		Sfx.play("IceFreeze", 0.5, 1.3)
	end
	last = warmth
	breath -= dt
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if head and breath <= 0 and warmth < 90 then
		breath = if warmth < Cold.Low then 1.1 else 2.6
		Props.puffs(head.CFrame * Vector3.new(0, -0.3, -1.1), if warmth < Cold.Low and not calm then 2 else 1, if warmth < Cold.Low then 0.7 else 0.4)
	end
end

function FrostController.Start()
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

return FrostController
