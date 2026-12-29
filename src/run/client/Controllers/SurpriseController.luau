--!strict
-- What head office's surprises look and sound like on this screen: shadows on the floor and what falls into them, a shaking building,
-- a beeping parcel. The server only says what lands where and when, so everybody sees the same thing at the same moment.
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))
local LootArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("LootArt"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))

local SurpriseController = {}

type Fall = { zone: BasePart, kind: string, at: Vector3, radius: number, from: number, lands: number, disc: BasePart, ring: UIStroke, glow: PointLight?, thing: { { part: BasePart, at: CFrame } }, down: boolean }
local falls: { [Instance]: Fall } = {}
local RED = Color3.fromHex("E03A30")
local HIGH = { Rubble = 21, Parcel = 60, Foot = 46, Club = 46 } :: { [string]: number }
local FALL = { Rubble = 0.45, Parcel = 1.6, Foot = 0.5, Club = 0.32 } :: { [string]: number } -- the last part of the wait, in which it can be seen coming down

local BIG = 4.5 -- the whole kaiju, see Fit
local BLUE = Color3.fromHex("38B0FF")

local function plain(name: string, size: Vector3, color: Color3): BasePart
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = name, size, color, Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	return part
end

-- A disc that fills up and a ring that shows how far it reaches.
local function circle(at: Vector3, radius: number): (BasePart, UIStroke)
	local part = plain("Shadow", Vector3.new(radius * 2, 0.05, radius * 2), RED)
	part.Transparency, part.CastShadow, part.CFrame = 1, false, CFrame.new(at + Vector3.yAxis * 0.12)
	local gui, ring, corner, line, fill = Instance.new("SurfaceGui"), Instance.new("Frame"), Instance.new("UICorner"), Instance.new("UIStroke"), Instance.new("Frame")
	gui.Face, gui.SizingMode, gui.CanvasSize, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(256, 256), 0
	ring.Size, ring.Position, ring.BackgroundColor3, ring.BackgroundTransparency = UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.03, 0.03), Color3.new(), 0.45
	corner.CornerRadius, line.Color, line.Thickness = UDim.new(1, 0), RED, 9
	fill.Name, fill.AnchorPoint, fill.Position, fill.Size = "Fill", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.1, 0.1)
	fill.BackgroundColor3, fill.BackgroundTransparency, fill.BorderSizePixel = RED, 0.5, 0
	corner:Clone().Parent = fill
	corner.Parent, line.Parent, fill.Parent, ring.Parent, gui.Parent = ring, ring, ring, gui, part
	return part, line
end

-- What comes down, built around the spot where it ends up.
local function build(kind: string, radius: number, spot: Vector3): { { part: BasePart, at: CFrame } }
	local list = {}
	if kind == "Parcel" then
		table.insert(list, { part = LootArt.make("Parcel"), at = CFrame.new(0, LootArt.height("Parcel") / 2, 0) })
	elseif kind == "Rubble" then
		local rocks = ReplicatedStorage:FindFirstChild("WindowPieces")
		local ready = rocks and rocks:FindFirstChild("RockC") :: BasePart?
		local rock = if ready then ready:Clone() else plain("Rubble", Vector3.new(4, 2.4, 3), Color3.fromHex("7C8286"))
		rock.Size *= radius / 4
		table.insert(list, { part = rock, at = CFrame.new(0, rock.Size.Y * 0.4, 0) * CFrame.Angles(0, math.random() * 6, 0.2) })
	else -- a leg, or the end of the tail hanging down, of something that is 54 studs tall
		local club = kind == "Club"
		local eye = workspace.CurrentCamera.CFrame.Position - spot -- the toes, or the crystals, point more or less at whoever is looking
		local turn = CFrame.Angles(0, math.atan2(eye.X, eye.Z) + math.random() * 1.2 - 0.6 + (if club then math.pi else 0), 0)
		local middle = if club then CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, -2.2, 12.3) else CFrame.new(-2.4, 0, -0.1)
		for _, joint in if club then { "TailTip" } else { "ShinL", "LegL" } do
			for _, item in CreatureArt.pieces("Kaiju", joint) do
				local at = middle * item.at
				item.part.Size *= BIG
				if #list == 0 then -- its own glow, so it is not a black shape in the dark
					local light = Instance.new("PointLight")
					light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = BLUE, 30, 1.6, false, item.part
				end
				table.insert(list, { part = item.part, at = turn * CFrame.new(at.Position * BIG) * at.Rotation })
			end
		end
	end
	return list
end

local function add(zone: Instance)
	if zone.Name ~= "Zone" or not zone:IsA("BasePart") or falls[zone] then
		return
	end
	local kind, radius, lands = zone:GetAttribute("Kind") :: string, zone:GetAttribute("Radius") :: number, zone:GetAttribute("Lands") :: number
	if not kind or not radius or not lands then
		return
	end
	local disc, ring = circle(zone.Position, radius)
	disc.Parent = workspace
	local glow: PointLight?
	if kind == "Foot" or kind == "Club" then -- its crystals light up first, and that comes through every crack
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = BLUE, radius * 4, 0, false, disc
		glow = light
		Sfx.at(zone.Position + Vector3.yAxis * 30, "KaijuStep", 0.45, 260, 0.8)
	end
	falls[zone] = { zone = zone, kind = kind, at = zone.Position, radius = radius, from = workspace:GetServerTimeNow(), lands = lands, disc = disc, ring = ring, glow = glow, thing = build(kind, radius, zone.Position), down = false }
end

local function remove(zone: Instance)
	local fall = falls[zone]
	if fall then
		falls[zone] = nil
		fall.disc:Destroy()
		for _, piece in fall.thing do
			piece.part:Destroy()
		end
	end
end

local function crash(fall: Fall)
	fall.down = true
	fall.disc:Destroy()
	local foot = fall.kind == "Foot" or fall.kind == "Club"
	Fx.Step(fall.at, 1, true)
	if fall.kind ~= "Parcel" then
		Fx.Chips(fall.at + Vector3.yAxis, Vector3.yAxis)
	end
	Sfx.at(fall.at, "SurpriseCrash", if foot then 1 else 0.8, if foot then 260 else 120, if foot then 0.6 else 0.9 + math.random() * 0.25)
	if foot then
		Sfx.at(fall.at, "KaijuStep", 1, 420)
	end
	MoodController.Thump(math.clamp(1.2 - (workspace.CurrentCamera.CFrame.Position - fall.at).Magnitude / (if foot then 150 else 60), 0, 1))
	if fall.kind == "Parcel" then -- from here on it is loot like any other
		for _, piece in fall.thing do
			piece.part:Destroy()
		end
	end
end

local function draw(now: number)
	for zone, fall in falls do
		local left = fall.lands - now
		if not fall.down then
			local done = math.clamp(1 - left / math.max(0.1, fall.lands - fall.from), 0, 1)
			local fill = (fall.ring.Parent :: Instance):FindFirstChild("Fill") :: Frame
			fill.Size = UDim2.fromScale(done, done)
			if fall.glow then
				fall.glow.Brightness = 5 * done * (0.75 + 0.25 * math.noise(now * 14, fall.at.X))
			end
		end
		if left <= 0 and not fall.down then
			crash(fall)
		end
		-- A foot stays a moment and leaves again. Rubble sinks into the floor. Reduced motion keeps all of it, because it is a warning.
		local high = HIGH[fall.kind] * math.clamp(left / FALL[fall.kind], 0, 1) ^ 0.8
		if left < -1 then
			local gone = math.clamp((-left - 1) / 1.4, 0, 1)
			high = if fall.kind == "Foot" or fall.kind == "Club" then HIGH.Foot * gone ^ 2 else -4 * gone
		end
		for _, piece in fall.thing do
			if left < FALL[fall.kind] and not (fall.down and fall.kind == "Parcel") then
				piece.part.CFrame = CFrame.new(fall.at + Vector3.yAxis * high) * piece.at
				if not piece.part.Parent then
					piece.part.Parent = workspace
				end
			end
		end
		if not zone.Parent then
			remove(zone)
		end
	end
end

-- The parcel wants to be found, by everyone.
local function beep()
	local at = State.get("Beep")
	if typeof(at) == "Vector3" then
		Sfx.at(at, "SurpriseBeep", 1, 170)
		local flash = plain("Beep", Vector3.new(0.2, 0.2, 0.2), RED)
		flash.Transparency, flash.CFrame = 1, CFrame.new(at + Vector3.yAxis * 1.5)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Parent = Color3.fromHex("FF5A3C"), 18, 3, flash
		flash.Parent = workspace
		Debris:AddItem(flash, 0.35)
	end
end

local rumble: AudioPlayer?
local function changed()
	local now = State.list("Surprise")
	local quake = now ~= nil and now.id == "Quake"
	if quake and not rumble then
		rumble = Sfx.make("SurpriseRumble", 0.9);
		(rumble :: AudioPlayer):Play()
	elseif not quake and rumble then
		rumble:Destroy()
		rumble = nil
	end
	if now and now.id == "Jam" and now.step == "on" then
		Sfx.play("SurpriseJam", 0.9)
	end
end

function SurpriseController.Start()
	State.on({ "Surprise" }, changed)
	State.on({ "Beep" }, beep)
	State.Notice.OnClientEvent:Connect(function(reason: string)
		if reason == "Surprise" then
			Sfx.play("SurpriseChime", 0.55)
		end
	end)
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				add(item)
			end
			folder.ChildAdded:Connect(add)
			folder.ChildRemoved:Connect(remove)
		end
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	workspace.ChildRemoved:Connect(function(folder)
		if folder.Name == "ContractMap" then
			for zone in falls do
				remove(zone)
			end
		end
	end)
	RunService.PreRender:Connect(function()
		draw(workspace:GetServerTimeNow())
		if rumble and not GuiService.ReducedMotionEnabled then
			MoodController.Thump(0.16 + 0.12 * math.noise(os.clock() * 4, 7))
		end
	end)
end

return SurpriseController
