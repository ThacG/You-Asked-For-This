--!strict
-- What passes the capsule's window: deep space on the way, and the shop's car park on a small moon while docked.
-- The far view is a real sky, so there is no edge to look past. The planet the crew is heading for grows as they come closer.
-- Stars, rocks and lost shopping are real objects that fly past. Every client draws its own. Reduced motion takes out the rush.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Capsules = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Capsules"))
local Fx = require(script.Parent.Parent:WaitForChild("Fx"))
local State = require(script.Parent.Parent:WaitForChild("State"))

local SceneryController = {}

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local EDGE = -(Capsules.Room.Size.Z / 2 + Capsules.Room.Wall) -- the outside begins here, in room space
local LAND = 2.1 -- seconds before the doors open the car park appears
local FAR = 500 -- how far away the planet hangs

-- planet: the picture, where it is parked in the sky (right and up of straight ahead, per stud of depth) and how wide it gets.
-- The painted faces called FtParked in vfx/SpaceSky/assets.py use the same numbers.
type View = { planet: string, at: Vector2, wide: number, star: Color3, white: Color3, light: Color3, bright: number, room: number, fails: boolean? }
local VIEWS: { [string]: View } = {
	Teal = { planet = "Giant", at = Vector2.new(-0.16, 0.36), wide = 0.62, star = Color3.fromHex("BFF6FF"), white = Color3.fromHex("BDEFF0"), light = Color3.fromHex("7FD3E6"), bright = 1.3, room = 0.8 },
	Violet = { planet = "Ice", at = Vector2.new(0.34, 0.3), wide = 0.34, star = Color3.fromHex("E3CCFF"), white = Color3.fromHex("CDB4F0"), light = Color3.fromHex("B98CFF"), bright = 1.2, room = 0.6 },
	Hole = { planet = "Lava", at = Vector2.new(-0.42, 0.2), wide = 0.3, star = Color3.fromHex("FFD9B0"), white = Color3.fromHex("8A4A30"), light = Color3.fromHex("FF8A48"), bright = 1.1, room = 0.4, fails = true },
}
-- room is how bright the lamps inside are. The deeper the crew goes, the darker it gets, and at the black hole they fail.
local BY_DEPTH = { "Teal", "Violet", "Hole" }

type Drift = { part: BasePart, at: Vector3, turn: CFrame, spin: Vector3, pace: number }
local home: CFrame? -- middle of the capsule's floor
local glass: BasePart?
local skies: { [string]: Sky } = {}
local planet: Part
local ball: BillboardGui
local picture: ImageLabel
local near = 0.3 -- 0 to 1: how close the planet is
local mist: Frame
local daylight: SurfaceLight
local streaks: { Part } = {}
local lanes: { Vector3 } = {}
local drifting: { Drift } = {}
local bulbs: { Light } = {}
local glow = 0.8
local lot: Model
local shown: string? -- a view, or the same with Parked behind it
local open = false -- a place with a sky of its own is outside
local night: Sky? = nil -- a building with an open roof brings its sky along
local white, rush = 1, 0
local dip, nextDip = 0, 0
local random = Random.new()

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class) :: any
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function block(parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?): Part
	local item = make("Part", { Name = name, Size = size, CFrame = at, Color = color, Material = Enum.Material.SmoothPlastic, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false })
	for key, value in props or {} :: { [string]: any } do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function piece(parent: Instance, name: string, at: CFrame)
	local folder = ReplicatedStorage:FindFirstChild("WindowPieces")
	for _, ready in if folder then folder:GetChildren() else {} do
		if ready.Name == name then
			local part = ready:Clone() :: BasePart
			part.CFrame, part.CastShadow, part.Parent = at * CFrame.new(part:GetAttribute("Centre")), false, parent
		end
	end
end

-- The car park, in room space: a square of asphalt on a small moon, further out with every stud of -Z.
local function buildLot(): Model
	local model = make("Model", { Name = "CarPark" })
	local ground = -1.4
	piece(model, "LotMoon", CFrame.new(0, ground, EDGE))
	block(model, "Ground", Vector3.new(118, 1, 62), CFrame.new(0, ground - 0.4, EDGE - 31), Color3.fromHex("23272D"), { Material = Enum.Material.Asphalt })
	block(model, "Kerb", Vector3.new(118, 0.7, 1.2), CFrame.new(0, ground + 0.35, EDGE - 62), Color3.fromHex("8B8F92"), { Material = Enum.Material.Concrete })
	for i = -6, 6 do
		block(model, "Line", Vector3.new(0.35, 0.06, 17), CFrame.new(i * 9.5, ground + 0.13, EDGE - 26), Color3.fromHex("B9BDB8"), { Material = Enum.Material.Concrete })
	end
	for _, spot in { { "LotCarA", 14.2, -27, 180 }, { "LotCarB", -23.7, -27, 0 }, { "LotCarA", 33.2, -30, 4 }, { "LotTrolleys", -12, -46, 78 }, { "LotLamp", -4.8, -45, 90 }, { "LotLamp", 42, -45, 90 }, { "LotLamp", -52, -45, 90 } } :: { any } do
		piece(model, spot[1], CFrame.new(spot[2], ground, EDGE + spot[3]) * CFrame.Angles(0, math.rad(spot[4]), 0))
		if spot[1] == "LotLamp" then
			local bulb = block(model, "Bulb", Vector3.one, CFrame.new(spot[2], ground + 21.6, EDGE + spot[3]), Color3.fromHex("FFD79A"), { Transparency = 1 })
			make("SpotLight", { Face = Enum.NormalId.Bottom, Angle = 110, Range = 46, Brightness = 5, Color = Color3.fromHex("FFC27A"), Shadows = false }, bulb)
			make("PointLight", { Range = 10, Brightness = 1.5, Color = Color3.fromHex("FFC27A"), Shadows = false }, bulb)
		end
	end
	model.WorldPivot = CFrame.identity
	return model
end

-- A fresh place far ahead, never on a line that hits the capsule.
local function lane(z: number): Vector3
	local turn, wide = random:NextNumber(0, math.pi * 2), random:NextNumber(12, 95)
	return Vector3.new(math.cos(turn) * wide, math.sin(turn) * wide * 0.7 + 5, z)
end

local function build()
	local folder = make("Folder", { Name = "WindowView" }, workspace)
	for _, name in BY_DEPTH do
		for _, parked in { false, true } do
			local sky = make("Sky", { Name = if parked then name .. "Parked" else name, CelestialBodiesShown = false })
			for _, face in { "Ft", "Bk", "Lf", "Rt", "Up", "Dn" } do
				sky[`Skybox{face}`] = Art.of(`Sky{name}{face}{if parked and face == "Ft" then "Parked" else ""}.png`)
			end
			skies[sky.Name] = sky
		end
	end
	planet = block(folder, "Planet", Vector3.one, CFrame.new(0, -500, 0), Color3.new(), { Transparency = 1 })
	ball = make("BillboardGui", { Size = UDim2.fromScale(1, 1), LightInfluence = 0 }, planet)
	picture = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, ball)
	for i = 1, 60 do
		streaks[i] = block(folder, "Star", Vector3.new(0.12, 0.12, 1), CFrame.new(0, -500, 0), Color3.new(1, 1, 1), { Material = Enum.Material.Neon })
		lanes[i] = lane(random:NextNumber(-320, -10))
	end
	local flotsam: { { any } } = { { "RockA", 2.5, 6 }, { "RockB", 1.5, 4 }, { "RockC", 2, 5 }, { "RockA", 0.6, 1.5 }, { "RockC", 0.6, 1.5 }, { "RockB", 0.7, 2 }, { "SpaceCart", 1.6, 1.8 } }
	for _, kind in flotsam do
		local ready = ReplicatedStorage:FindFirstChild("WindowPieces") and ReplicatedStorage.WindowPieces:FindFirstChild(kind[1]) :: BasePart?
		if ready then
			local part = ready:Clone()
			part.Size *= random:NextNumber(kind[2], kind[3])
			part.CastShadow, part.Parent = false, folder
			local spin = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1)) * 0.5
			table.insert(drifting, { part = part, at = lane(random:NextNumber(-260, -30)), turn = CFrame.identity, spin = spin, pace = random:NextNumber(0.25, 0.5) })
		end
	end
	lot = buildLot()
	lot.Parent = folder
	task.spawn(function() -- so the first look out of the window is not a blank one
		local all = {}
		for _, sky in skies do
			table.insert(all, sky)
		end
		ContentProvider:PreloadAsync(all)
	end)
end

-- The pane itself. Its mist hides the change from one place to the next.
local function glaze(pane: BasePart)
	glass = pane
	local gui = make("SurfaceGui", { Name = "Pane", Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, MaxDistance = 120 }, pane)
	mist = make("Frame", { Name = "Mist", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, gui)
	daylight = make("SurfaceLight", { Face = Enum.NormalId.Back, Range = 20, Angle = 100, Shadows = Obey.look().lamps == "All" }, pane)
end

-- A parked sky has its planet painted in. The film shows its own, so it gets the sky without one.
local function wanted(): string
	local phase = State.get("Phase")
	local left = State.left()
	local name = BY_DEPTH[math.clamp(State.get("Depth") or 1, 1, #BY_DEPTH)]
	local landed = State.get("Depth") == 1 and (phase == "Write" or phase == "Reveal" or phase == "Travel") -- the film ends on the ground
	if Players.LocalPlayer:GetAttribute("InCinematic") then
		return name
	end
	return if phase == "Contract" or landed or (phase == "Travel" and (left == nil or left < LAND)) then name .. "Parked" else name
end

local function parked(): boolean
	return shown ~= nil and string.find(shown, "Parked", 1, true) ~= nil
end

local function show(name: string)
	local before = shown and string.gsub(shown, "Parked", "")
	shown = name
	local plain = string.gsub(name, "Parked", "")
	local view = VIEWS[plain]
	for key, sky in skies do
		sky.Parent = if key == name and not open and not night then Lighting else nil
	end
	near = if before == plain then 1 else 0.05 -- it leaves the planet behind, or comes out somewhere new
	picture.Image = Art.of(`Planet{view.planet}.png`)
	ball.Enabled = not parked() and not Players.LocalPlayer:GetAttribute("InCinematic")
	mist.BackgroundColor3, daylight.Color = view.white, view.light
	lot:PivotTo(if parked() and home and not open then home else CFrame.new(0, -900, 0))
	for i, star in streaks do
		star.Color = view.star:Lerp(Color3.new(1, 1, 1), i % 4 / 4)
	end
	if parked() then
		local away = CFrame.new(0, -500, 0)
		for _, star in streaks do
			star.CFrame = away
		end
		for _, thing in drifting do
			thing.part.CFrame = away
		end
	end
end

-- The middle of the capsule's floor. The window looks towards its -Z, and outside begins at SceneryController.Edge.
SceneryController.Edge = EDGE
function SceneryController.Home(): CFrame?
	return home
end

-- In an open place there is no car park and no space sky, see Weather.
function SceneryController.Open(new: boolean)
	if new ~= open then
		open = new
		if shown then
			show(shown)
		end
	end
end

-- The sky over a building that has an open deck. name: a painted one, see Weather.
function SceneryController.Night(name: string?)
	if (if night then night.Name else nil) == name then
		return
	end
	if night then
		night:Destroy()
		night = nil
	end
	if name then
		local new = make("Sky", { Name = name, CelestialBodiesShown = false })
		for _, face in { "Ft", "Bk", "Lf", "Rt", "Up", "Dn" } do
			new[`Skybox{face}`] = Art.of(`Sky{name}{face}.png`)
		end
		new.Parent = Lighting
		night = new
	end
	if shown then
		show(shown)
	end
end

-- True once the car park is outside. Until then the shop's darkness has to wait.
function SceneryController.Docked(): boolean
	return home == nil or shown == nil or parked()
end

local function draw(dt: number)
	local base, pane = home, glass
	if not base or not pane or not pane.Parent then
		return
	end
	local want = wanted()
	if shown == nil then
		show(want)
	end
	white += math.clamp((if want ~= shown then 1 else 0) - white, -dt / 0.9, dt / 0.45)
	if white >= 1 and want ~= shown then
		show(want)
	end
	mist.BackgroundTransparency = 1 - math.min(1, white * 1.1)

	local calm = Ui.calm()
	local view = VIEWS[(string.gsub(shown :: string, "Parked", ""))]
	local travelling = State.get("Phase") == "Travel"
	rush += ((if travelling and not calm then 1 else 0) - rush) * (1 - math.exp(-1.6 * dt))
	dip *= math.exp(-5 * dt)
	local now = os.clock()
	if view.fails and not calm and now > nextDip then
		dip, nextDip = 1, now + random:NextNumber(4, 10)
	end
	daylight.Brightness = view.bright * (1 - 0.5 * white)
	glow += (view.room - glow) * (1 - math.exp(-2 * dt))
	for _, bulb in bulbs do
		bulb.Brightness = glow * (1 - 0.7 * dip)
	end

	local extras = Obey.look().extras
	for _, rock in drifting do
		rock.part.LocalTransparencyModifier = if extras then 0 else 1
	end

	local eye = workspace.CurrentCamera.CFrame.Position
	if parked() or base:PointToObjectSpace(eye).Magnitude > 90 then
		return -- nothing flies past, or nobody can see it from here
	end
	near += ((if travelling then 1 else 0.3) - near) * (1 - math.exp(-(if travelling then 0.5 else 0.12) * dt))
	local close = near * near
	local at = view.at * (0.35 + 0.65 * close)
	planet.CFrame = CFrame.new(eye) * base.Rotation * CFrame.new(at.X * FAR, at.Y * FAR, -FAR)
	ball.Size = UDim2.fromScale(2 * view.wide * FAR * (0.1 + 0.9 * close), 2 * view.wide * FAR * (0.1 + 0.9 * close))
	skies[shown :: string].SkyboxOrientation = Vector3.new(0, 5 * rush * math.sin(now * 0.7), 4 * rush * math.sin(now * 0.9)) -- the capsule sways, the crew does not

	local speed = 2 + 330 * rush
	local long = math.max(0.3, speed * 0.075)
	local frames = table.create(#streaks)
	for i in streaks do
		local spot = lanes[i] + Vector3.new(0, 0, speed * (0.7 + i % 5 * 0.12) * dt)
		if spot.Z > -8 then
			spot = lane(-320)
		end
		lanes[i] = spot
		frames[i] = base * CFrame.new(spot.X, spot.Y, EDGE + spot.Z - long / 2)
		streaks[i].Size = Vector3.new(0.12, 0.12, long)
		streaks[i].Transparency = 1 - math.clamp((spot.Z + 320) / 90, 0, 1) * (0.35 + 0.5 * rush)
	end
	workspace:BulkMoveTo(streaks, frames, Enum.BulkMoveMode.FireCFrameChanged)
	for _, thing in drifting do
		thing.at += Vector3.new(0, 0, (4 + 200 * rush) * thing.pace * dt)
		if thing.at.Z > -8 then
			thing.at = lane(-320)
		end
		local spin = thing.spin * dt
		thing.turn *= CFrame.Angles(spin.X, spin.Y, spin.Z)
		thing.part.CFrame = base * CFrame.new(thing.at + Vector3.new(0, 0, EDGE)) * thing.turn
	end
end

-- The shop's plan has a wall right behind the capsule. Nobody can stand there, so the window may look through it.
local function clear(map: Instance)
	if map.Name ~= "ContractMap" then
		return
	end
	local shell = map:WaitForChild("Shell", 10)
	local function look(part: Instance)
		if home and part:IsA("BasePart") then
			local at = home:PointToObjectSpace(part.Position)
			if at.Z < EDGE - 2 and math.abs(at.X) < 12 and part.Size.Y > 6 and part.Size.Y < 60 then
				part.LocalTransparencyModifier, part.CastShadow = 1, false
				local function strip(skin: Instance)
					if skin:IsA("Decal") then -- pictures on a part do not disappear with it
						skin.LocalTransparencyModifier = 1
					end
				end
				part.ChildAdded:Connect(strip)
				for _, skin in part:GetChildren() do
					strip(skin)
				end
			end
		end
	end
	if shell then
		shell.ChildAdded:Connect(look)
		for _, part in shell:GetChildren() do
			look(part)
		end
	end
end

function SceneryController.Start()
	build()
	local function attach(model: Instance)
		if model.Name == "Capsule" then
			local floor = model:WaitForChild("Room"):WaitForChild("Floor") :: BasePart
			home = floor.CFrame * CFrame.new(0, floor.Size.Y / 2, 0)
			glaze(model:WaitForChild("Window") :: BasePart)
			shown = nil
			table.clear(bulbs)
			for _, lamp in floor.Parent:GetChildren() do
				local light = lamp.Name == "Lamp" and lamp:WaitForChild("SurfaceLight", 5)
				if light then
					table.insert(bulbs, light :: Light)
				end
			end
			model:GetAttributeChangedSignal("Open"):Connect(function() -- steam on both sides of the doorway
				local door, here = Capsules.Room.Door, home :: CFrame
				Fx.Doors(here * CFrame.new(0, 0, -EDGE) * CFrame.Angles(0, math.pi, 0), door.X / 2, door.Y)
				Fx.Doors(here * CFrame.new(0, 0, -EDGE - 1.2), door.X / 2, door.Y)
			end)
		else
			clear(model)
		end
	end
	Players.LocalPlayer:GetAttributeChangedSignal("InCinematic"):Connect(function() -- the film's cuts hide the change
		if home then
			show(wanted())
		end
	end)
	workspace.ChildAdded:Connect(attach)
	for _, item in workspace:GetChildren() do
		task.spawn(attach, item)
	end
	State.on({ "Target" }, function()
		local map = workspace:FindFirstChild("ContractMap")
		local sheet = State.list("Sheet") :: any
		local bird = map and sheet and map:FindFirstChild(sheet.spec.target) :: Model?
		if State.get("Target") == "Aboard" and bird and home then
			local at = bird:GetPivot().Position
			Fx.Aboard(Vector3.new(at.X, home.Position.Y, at.Z))
		end
	end)
	RunService:BindToRenderStep("WindowView", Enum.RenderPriority.Camera.Value + 2, draw)
end

return SceneryController
