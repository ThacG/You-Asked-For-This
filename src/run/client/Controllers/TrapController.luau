--!strict
-- Draws the company "attention tests" and makes their noises. TrapService decides everything, the numbers are in shared/Traps. The models
-- are in FindPieces, each with its foot in the middle of its bottom and its front towards -Z; until they are there, plain blocks stand in.
-- Yellow waits, red acts. Less motion: nothing spins, shakes or breaks into bits.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Sfx = require(Client:WaitForChild("Sfx"))
local Traps = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Traps"))
local Ui = require(Client:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local TrapController = {}

local YELLOW, RED, INK = Color3.fromHex("FFCA38"), Color3.fromHex("FF3B2E"), Color3.fromHex("20262D")
local STEEL, WOOD, BLACK = Color3.fromHex("9AA2A8"), Color3.fromHex("C98F4E"), Color3.fromHex("0E0E12")
local NEAR = 140 -- further away than this nothing moves
local HINGE = Vector3.new(0, 0.6, 1.6)

type Piece = { parts: { { part: BasePart, off: CFrame } } } -- off: from the middle of its foot
type View = { kind: string, foot: CFrame, moving: Piece?, plate: BasePart?, ring: BasePart?, chute: Piece?, was: string, rung: number?, angle: number, landed: boolean }
local views: { [BasePart]: View } = {}

local function plain(on: Instance, size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = "TrapArt", size, color, Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = on
	return part
end

local function move(piece: Piece, at: CFrame)
	for _, one in piece.parts do
		one.part.CFrame = at * one.off
	end
end

-- A flat round thing lying on the floor, or floating a hair above it.
local function disc(on: Instance, foot: CFrame, radius: number, high: number, up: number, color: Color3, clear: number?): Part
	local part = plain(on, Vector3.new(high, radius * 2, radius * 2), color, Enum.PartType.Cylinder)
	part.CFrame, part.Transparency = foot * CFrame.new(0, up + high / 2, 0) * CFrame.Angles(0, 0, math.pi / 2), clear or 0
	return part
end

-- The modelled piece of this name. Nil while it is not uploaded.
local function model(on: Instance, name: string): Piece?
	local folder = ReplicatedStorage:FindFirstChild("FindPieces")
	local list = {}
	for _, source in if folder then folder:GetChildren() else {} do
		if source.Name == name and source:IsA("BasePart") then
			local part = source:Clone()
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
			part.Parent = on
			table.insert(list, { part = part, off = CFrame.new((source:GetAttribute("Centre") :: Vector3?) or Vector3.new(0, part.Size.Y / 2, 0)) })
		end
	end
	return if #list > 0 then { parts = list } else nil
end

local function block(on: Instance, size: Vector3, color: Color3, off: CFrame, shape: Enum.PartType?): Piece
	return { parts = { { part = plain(on, size, color, shape), off = off } } }
end

local function put(on: Instance, name: string, foot: CFrame, stand: () -> ())
	local art = model(on, name)
	if art then
		move(art, foot)
	else
		stand()
	end
end

local function label(on: BasePart, words: string, color: Color3)
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.StudsOffset, gui.MaxDistance, gui.LightInfluence = "Label", UDim2.fromScale(6, 1.1), Vector3.new(0, 2, 0), 28, 0
	local text = Instance.new("TextLabel")
	text.Size, text.BackgroundTransparency, text.Text, text.TextColor3, text.TextScaled = UDim2.fromScale(1, 1), 1, words, color:Lerp(Color3.new(1, 1, 1), 0.55), true
	text.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	text.Parent, gui.Parent = gui, on
	Sticker.plain(text, text.TextColor3)
end

local build: { [string]: (BasePart, View) -> () } = {}

function build.Glue(zone, view)
	local color = (zone:GetAttribute("Colour") :: Color3?) or BLACK
	local half = Traps.Glue.wide / 2
	disc(zone, view.foot, half, 0.04, 0.02, color, 0.45) -- the soft edge
	disc(zone, view.foot, half * 0.82, 0.05, 0.03, color, 0.12)
	for i = 1, 5 do
		local turn, far = i * 1.26 + zone.Position.X, half * (0.6 + i % 3 * 0.11)
		disc(zone, view.foot * CFrame.new(math.sin(turn) * far, 0, math.cos(turn) * far), half * (0.18 + i % 2 * 0.09), 0.05, 0.035 + i * 0.003, color, 0.2)
	end
	disc(zone, view.foot * CFrame.new(half * 0.25, 0, -half * 0.2), half * 0.22, 0.04, 0.09, color:Lerp(Color3.new(1, 1, 1), 0.35), 0.35).Reflectance = 0.15
	label(zone, (zone:GetAttribute("Label") :: string?) or "PUDDLE", color)
end

function build.Clip(zone, view)
	put(zone, "TrapClip", view.foot, function()
		move(block(zone, Vector3.new(5, 0.5, 5), INK, CFrame.new(0, 0.25, 0)), view.foot)
		local plate = block(zone, Vector3.new(3.6, 0.2, 2.6), YELLOW, CFrame.new(0, 0.6, -0.3))
		move(plate, view.foot)
		view.plate = plate.parts[1].part
		move(block(zone, Vector3.new(4.6, 0.7, 0.7), STEEL, CFrame.new(HINGE), Enum.PartType.Cylinder), view.foot)
	end)
	view.moving = model(zone, "TrapClipJaw") or block(zone, Vector3.new(4.4, 3, 0.6), INK, CFrame.new(0, 1.5, 0))
	view.angle = math.rad(25)
	move(view.moving :: Piece, view.foot * CFrame.new(HINGE) * CFrame.Angles(view.angle, 0, 0))
end

function build.Bell(zone, view)
	put(zone, "TrapBell", view.foot, function()
		disc(zone, view.foot, 2, 0.4, 0, INK)
		disc(zone, view.foot, 1.6, 0.8, 0.4, YELLOW)
		disc(zone, view.foot, 1.1, 0.6, 1.2, YELLOW)
	end)
	view.moving = model(zone, "TrapBellButton") or block(zone, Vector3.new(0.8, 1.3, 1.3), STEEL, CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
	move(view.moving :: Piece, view.foot * CFrame.new(0, 1.85, 0))
end

function build.Dryer(zone, view)
	put(zone, "TrapDryer", view.foot, function()
		for _, x in { -2.2, 2.2 } do
			move(block(zone, Vector3.new(0.6, 1.4, 5), STEEL, CFrame.new(x, 0.7, 0)), view.foot)
		end
		for i = -2, 2 do -- the grille
			move(block(zone, Vector3.new(3.8, 0.15, 0.25), INK, CFrame.new(0, 1.25, i * 0.8)), view.foot)
		end
	end)
	view.moving = model(zone, "TrapDryerFan") or { parts = {
		{ part = plain(zone, Vector3.new(3.2, 0.2, 0.6), BLACK), off = CFrame.new(0, 0.15, 0) },
		{ part = plain(zone, Vector3.new(0.6, 0.2, 3.2), BLACK), off = CFrame.new(0, 0.15, 0) },
	} }
	move(view.moving :: Piece, view.foot * CFrame.new(0, 0.35, 0))
	view.ring = disc(zone, view.foot, Traps.Dryer.reach, 0.05, 0.02, YELLOW, 0.75)
end

function build.Crate(zone, view)
	view.ring = disc(zone, view.foot, 0.4, 0.05, 0.05, BLACK, 0.45)
	view.plate = disc(zone, view.foot, 0.6, 0.04, 0.02, YELLOW, 0.5)
end

local function parcel(zone: BasePart, view: View)
	view.moving = model(zone, "TrapCrate") or { parts = {
		{ part = plain(zone, Vector3.new(4, 4, 4), WOOD), off = CFrame.new(0, 2, 0) },
		{ part = plain(zone, Vector3.new(4.1, 0.8, 4.1), RED), off = CFrame.new(0, 2, 0) },
	} }
	view.chute = model(zone, "TrapChute") or { parts = {
		{ part = plain(zone, Vector3.new(6, 1.2, 6), RED), off = CFrame.new(0, 4, 0) },
		{ part = plain(zone, Vector3.new(2, 1.3, 6.1), Color3.new(1, 1, 1)), off = CFrame.new(0, 4, 0) },
	} }
end

local function add(zone: Instance)
	if not zone:IsA("BasePart") or views[zone] or not zone:IsDescendantOf(workspace) then
		return
	end
	local kind = zone:GetAttribute("Kind") :: string?
	if not kind or not build[kind] then
		return
	end
	local view: View = { kind = kind, foot = zone.CFrame, was = "Armed", angle = 0, landed = false }
	views[zone] = view
	build[kind](zone, view)
end

local function broken(zone: BasePart, view: View)
	for _, part in zone:GetChildren() do
		if part:IsA("BasePart") then
			part:Destroy()
		end
	end
	view.moving, view.plate, view.ring = nil, nil, nil
	for i = 1, if Ui.calm() then 2 else 6 do
		local bit = plain(zone, Vector3.new(1.4, 0.25, 0.7), if i % 2 == 0 then YELLOW else INK)
		bit.CFrame = view.foot * CFrame.new(math.sin(i * 2.4) * (1 + i % 3 * 0.5), 0.13, math.cos(i * 2.4) * (1 + i % 3 * 0.5)) * CFrame.Angles(0, i, 0)
	end
end

local draw: { [string]: (BasePart, View, number, number, boolean) -> () } = {}

function draw.Clip(_, view, _, dt, calm)
	local jaw = view.moving
	if not jaw then
		return
	end
	local shut = view.was == "Shut"
	local want = math.rad(if shut then -85 else 25)
	local angle = if calm then want else view.angle + (want - view.angle) * math.min(1, dt * (if shut then 30 else 5))
	if math.abs(angle - view.angle) > 0.001 then
		view.angle = angle
		move(jaw, view.foot * CFrame.new(HINGE) * CFrame.Angles(angle, 0, 0))
	end
	if view.plate then
		view.plate.Color = if shut then RED else YELLOW
	end
end

function draw.Bell(zone, view, now)
	local rung = zone:GetAttribute("Rung") :: number?
	if rung ~= view.rung then
		view.rung = rung
		Sfx.at(zone.Position, "CallBell", 1, 120)
	end
	if view.moving then
		move(view.moving, view.foot * CFrame.new(0, if rung and now - rung < 0.4 then 1.5 else 1.85, 0))
	end
end

function draw.Dryer(zone, view, now, _, calm)
	local doing = Traps.dryer(now, (zone:GetAttribute("Phase") :: number?) or 0)
	if doing ~= view.was then
		view.was = doing
		if doing == "Hum" then
			Sfx.at(zone.Position, "MachineWake", 0.5, 55, 1.5)
		elseif doing == "Blast" then
			Sfx.at(zone.Position, "PassageWhoosh", 0.9, 70)
		end
		local ring = view.ring
		if ring then
			ring.Color = if doing == "Blast" then RED else YELLOW
			ring.Material = if doing == "Rest" then Enum.Material.SmoothPlastic else Enum.Material.Neon
			ring.Transparency = if doing == "Rest" then 0.75 else 0.45
		end
	end
	if view.moving and not calm then
		view.angle = (view.angle + (if doing == "Blast" then 0.9 elseif doing == "Hum" then 0.35 else 0.02)) % (math.pi * 2)
		move(view.moving, view.foot * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, view.angle, 0))
	end
end

function draw.Crate(zone, view, now, _, calm)
	local lands = zone:GetAttribute("Lands") :: number?
	if not lands then
		return
	end
	local left = lands - now
	local share = math.clamp(1 - left / Traps.Crate.warn, 0, 1)
	local shadow, ring = view.ring, view.plate
	if shadow and ring then
		local wide = 1 + share * (Traps.Crate.reach - 1)
		shadow.Size, ring.Size = Vector3.new(0.05, wide * 2, wide * 2), Vector3.new(0.04, wide * 2 + 0.7, wide * 2 + 0.7)
		ring.Color = if left < 0.45 then RED else YELLOW
	end
	if left > 0.55 then
		return
	end
	if not view.moving then
		parcel(zone, view)
	end
	local high = math.clamp(left / 0.55, 0, 1) * 8
	move(view.moving :: Piece, view.foot * CFrame.new(0, high, 0))
	local chute = view.chute
	if chute then
		local open = if left > 0 then 1 else math.clamp(1 + left / 0.35, 0, 1)
		if open <= 0.02 then
			for _, one in chute.parts do
				one.part:Destroy()
			end
			view.chute = nil
		else
			move(chute, view.foot * CFrame.new(0, high + Traps.Crate.high - 4 * (1 - open), 0))
			for _, one in chute.parts do
				one.part.Transparency = 1 - open
			end
		end
	end
	if left <= 0 and not view.landed then
		view.landed = true
		Sfx.at(zone.Position, "LootThud", 1, 90, 0.75)
		for i = 1, if calm then 0 else 5 do
			local bit = plain(zone, Vector3.new(1.2, 0.2, 0.45), WOOD)
			bit.CFrame = view.foot * CFrame.new(math.sin(i * 1.7) * 3, 0.1, math.cos(i * 1.7) * 3) * CFrame.Angles(0, i * 0.9, 0)
		end
	end
end

local function step(dt: number)
	local camera = workspace.CurrentCamera
	local now, calm = workspace:GetServerTimeNow(), Ui.calm()
	for zone, view in views do
		if not zone.Parent then
			views[zone] = nil
			continue
		elseif camera and (camera.CFrame.Position - zone.Position).Magnitude > NEAR then
			continue
		end
		if view.kind == "Clip" or view.kind == "Bell" or view.kind == "Glue" then
			local state = (zone:GetAttribute("State") :: string?) or "Armed"
			if state == "Broken" and view.was ~= "Broken" then
				broken(zone, view)
				view.was = "Broken"
			elseif view.was ~= "Broken" then
				if view.kind == "Clip" and state == "Shut" and view.was ~= "Shut" then
					Sfx.at(zone.Position, "GateSlam", 0.7, 60, 1.7)
				end
				view.was = state
			end
		elseif view.kind == "Dryer" and zone:GetAttribute("State") == "Broken" then
			if view.was ~= "Broken" then
				broken(zone, view)
				view.was = "Broken"
			end
		end
		if view.was ~= "Broken" and draw[view.kind] then
			draw[view.kind](zone, view, now, dt, calm)
		end
	end
end

function TrapController.Start()
	CollectionService:GetInstanceAddedSignal("CompanyTrap"):Connect(function(zone)
		task.defer(add, zone)
	end)
	for _, zone in CollectionService:GetTagged("CompanyTrap") do
		add(zone)
	end
	RunService.RenderStepped:Connect(step)
	-- The tag can arrive before the part is in the world.
	task.spawn(function()
		while true do
			task.wait(1)
			for _, zone in CollectionService:GetTagged("CompanyTrap") do
				add(zone)
			end
		end
	end)
end

return TrapController
