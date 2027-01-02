--!strict
-- What head office's surprises look and sound like on this screen: shadows on the floor and what falls into them, a shaking building,
-- a beeping parcel, and everything the monster outside does to the floor. KaijuController draws the animal. The server only says what lands where and when, so everybody sees the same thing at the same moment.
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local LootArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("LootArt"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Players = game:GetService("Players")
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local SurpriseController = {}

type Fall = { zone: BasePart, kind: string, at: Vector3, radius: number, from: number, lands: number, over: number, marks: { BasePart }, ring: UIStroke?, glow: PointLight?, thing: { { part: BasePart, at: CFrame } }, down: boolean, sound: any? }
local falls: { [Instance]: Fall } = {}
local RED = Color3.fromHex("E03A30")
local HIGH = { Rubble = 21, Parcel = 60, Meteor = 75 } :: { [string]: number }
local FALL = { Rubble = 0.45, Parcel = 1.6, Meteor = 0.8 } :: { [string]: number } -- the last part of the wait, in which it can be seen coming down
local HEAVY = { Step = true, Bite = true } :: { [string]: boolean }

local VOICE = { Squash = "PeakStep", Spew = "PeakSplat", Inhale = "WhaleSlurp", Crumb = "WhaleCrumb", Spout = "WhaleSpout", Tap = "LongTap", Flop = "LongTrip", Crash = "HouseTear", Erupt = "WormBurst", Dive = "WormDive", Boulder = "BoulderLand", Tread = "HouseStep", Sit = "HouseSit", Lean = "HouseSit", Stomp = "ColossusStep", Shock = "JellyShock", Hoist = "JellyHoist", Cargo = "BoulderLand", Peck = "HydraPeck", Belly = "HydraShuffle", Tear = "HydraTear", Scrap = "BoulderLand", Sprout = "PlantGrow", Snatch = "PlantWhip", Snap = "PlantSnap", Squeeze = "PlantSqueeze" } :: { [string]: string } -- those of HugeController

local DRAWN = { Erupt = true, Dive = true, Boulder = true, Tread = true, Sit = true, Lean = true, Stomp = true, Sprout = true, Snatch = true, Snap = true, Squeeze = true, Peck = true, Belly = true, Tear = true, Scrap = true, Shock = true, Hoist = true, Cargo = true, Tap = true, Flop = true, Crash = true, Squash = true, Spew = true, Inhale = true, Crumb = true, Spout = true } :: { [string]: boolean } -- HugeFxWorm, HugeFxCyclops, HugeFxHouse, HugeFxColossus, HugeFxFlytrap, HugeFxHydra, HugeFxJellyfish, HugeFxCentipede, HugeFxVolcano and HugeFxWhale show what happens there

local LANES = { Roll = true, Beam = true, Zap = true, Bone = true, Bats = true, Star = true, Wrap = true, Breath = true, Snowball = true, Gulp = true } :: { [string]: boolean } -- marked as a strip
local QUIET = { Abduct = true, Brew = true, Ball = true, Ambush = true, Hurl = true, Ring = true } :: { [string]: boolean } -- what happens there is drawn by CurseController
local OWN = { Burn = true, Cage = true, Blaze = true } :: { [string]: boolean } -- no circle, they look dangerous enough

local SOFT = { Tread = true, Sprout = true, Snatch = true, Peck = true, Belly = true, Shock = true, Hoist = true, Tap = true, Inhale = true, Crumb = true, Spew = true } :: { [string]: boolean } -- a huge one does it, and still the whole map does not shake

local BLUE = Color3.fromHex("38B0FF")
local HOT = Color3.fromHex("FF7A1F")

local function plain(name: string, size: Vector3, color: Color3): BasePart
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = name, size, color, Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	return part
end

-- A disc that fills up and a ring that shows how far it reaches.
local function circle(at: Vector3, radius: number, color: Color3): (BasePart, UIStroke)
	local part = plain("Shadow", Vector3.new(radius * 2, 0.05, radius * 2), color)
	part.Transparency, part.CastShadow, part.CFrame = 1, false, CFrame.new(at + Vector3.yAxis * 0.12)
	local gui, ring, corner, line, fill = Instance.new("SurfaceGui"), Instance.new("Frame"), Instance.new("UICorner"), Instance.new("UIStroke"), Instance.new("Frame")
	gui.Face, gui.SizingMode, gui.CanvasSize, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(256, 256), 0
	ring.Size, ring.Position, ring.BackgroundColor3, ring.BackgroundTransparency = UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.03, 0.03), Color3.new(), 0.45
	corner.CornerRadius, line.Color, line.Thickness = UDim.new(1, 0), color, 9
	fill.Name, fill.AnchorPoint, fill.Position, fill.Size = "Fill", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.1, 0.1)
	fill.BackgroundColor3, fill.BackgroundTransparency, fill.BorderSizePixel = color, 0.5, 0
	corner:Clone().Parent = fill
	corner.Parent, line.Parent, fill.Parent, ring.Parent, gui.Parent = ring, ring, ring, gui, part
	return part, line
end

-- What comes down, built around the spot where it ends up.
local function build(kind: string, radius: number): { { part: BasePart, at: CFrame } }
	local list = {}
	if kind == "Parcel" then
		table.insert(list, { part = LootArt.make("Parcel"), at = CFrame.new(0, LootArt.height("Parcel") / 2, 0) })
	elseif kind == "Rubble" or kind == "Meteor" then
		local rocks = ReplicatedStorage:FindFirstChild("WindowPieces")
		local ready = rocks and rocks:FindFirstChild("RockC") :: BasePart?
		local rock = if ready then ready:Clone() else plain("Rubble", Vector3.new(4, 2.4, 3), Color3.fromHex("7C8286"))
		rock.Size *= radius / 4
		if kind == "Meteor" then -- the same rock, on fire
			rock.Size *= 0.75
			rock.Color = Color3.fromHex("5A3226")
			local light, fire = Instance.new("PointLight"), Instance.new("Fire")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = HOT, 44, 5, false, rock
			fire.Size, fire.Heat, fire.Color, fire.SecondaryColor, fire.Parent = 15, 22, HOT, Color3.fromHex("FFD23F"), rock
		end
		table.insert(list, { part = rock, at = CFrame.new(0, rock.Size.Y * 0.4, 0) * CFrame.Angles(0, math.random() * 6, 0.2) })
	end
	return list
end

-- A flat piece of the floor that is about to be hit, brighter towards its edges.
local function strip(frame: CFrame, wide: number, long: number, glow: boolean?): BasePart
	local part = plain("Shadow", Vector3.new(wide, 0.05, long), RED)
	part.CastShadow, part.CFrame, part.Transparency = false, frame, if glow then 0.1 else 0.75
	part.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Parent = workspace
	return part
end

local WEDGES = 14
-- The part of the floor that the tail passes over: a piece of a ring around its feet.
local function sweep(zone: BasePart): { BasePart }
	local mid, half, inner, outer, way = zone:GetAttribute("Mid") :: Vector3, zone:GetAttribute("Half") :: number, zone:GetAttribute("Inner") :: number, zone:GetAttribute("Outer") :: number, zone:GetAttribute("Way") :: number
	local list, middle = {}, CFrame.lookAlong(zone.Position + Vector3.yAxis * 0.12, mid)
	local slice = half * 2 / WEDGES
	for i = 1, WEDGES do -- in the order in which it is hit
		local turn = middle * CFrame.Angles(0, way * (-half + (i - 0.5) * slice), 0)
		for ring = 0, 2 do
			local deep = (outer - inner) / 3
			local at = inner + (ring + 0.5) * deep
			table.insert(list, strip(turn * CFrame.new(0, 0, -at), 2 * math.tan(slice / 2) * at, deep))
		end
		table.insert(list, strip(turn * CFrame.new(0, 0.01, -outer), 2 * math.tan(slice / 2) * outer, 0.5, true))
	end
	return list
end

local function lane(zone: BasePart, radius: number): { BasePart }
	local to = zone:GetAttribute("To") :: Vector3
	local way = to - zone.Position
	local frame = CFrame.lookAlong(zone.Position + way / 2 + Vector3.yAxis * 0.12, way.Unit)
	return {
		strip(frame, radius * 2, way.Magnitude + radius * 2), strip(frame * CFrame.new(radius, 0.01, 0), 0.4, way.Magnitude + radius * 2, true),
		strip(frame * CFrame.new(-radius, 0.01, 0), 0.4, way.Magnitude + radius * 2, true),
	}
end

-- A puddle that nobody wants to stand in: glowing lava with a dark crust around it and a few bright bubbles.
local function puddle(at: Vector3, radius: number): { BasePart }
	local list = {}
	local function disc(size: number, high: number, x: number, z: number, color: string, material: Enum.Material)
		local part = plain("Lava", Vector3.new(high, radius * 2 * size, radius * 2 * size), Color3.fromHex(color)) :: Part
		part.Shape, part.Material, part.CastShadow = Enum.PartType.Cylinder, material, false
		part.CFrame, part.Parent = CFrame.new(at + Vector3.new(x * radius, high / 2, z * radius)) * CFrame.Angles(0, 0, math.pi / 2), workspace
		table.insert(list, part)
	end
	disc(1, 0.1, 0, 0, "4A2219", Enum.Material.Slate)
	disc(0.9, 0.17, 0, 0, "FF6A1E", Enum.Material.CrackedLava)
	for i = 1, 5 do
		local turn = i * 2.4 + at.X
		disc(0.05 + i % 3 * 0.03, 0.24 + i * 0.02, math.sin(turn) * (0.2 + i * 0.1), math.cos(turn) * (0.2 + i * 0.1), if i % 2 == 0 then "FFC23A" else "FF7A1A", Enum.Material.Neon)
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = HOT, 12 + radius * 2.4, 2.4, false, list[2]
	return list
end

-- Crystals that the beam leaves behind. They are hot for as long as they glow.
local function embers(at: Vector3, radius: number): { BasePart }
	local list = {}
	for i = 1, 5 do
		local high = 1.2 + math.random() * 2.2
		local shard = Instance.new("WedgePart")
		shard.Name, shard.Size, shard.Color, shard.Material = "Ember", Vector3.new(0.5, high, 0.9), BLUE:Lerp(Color3.new(1, 1, 1), math.random() * 0.4), Enum.Material.Neon
		shard.Anchored, shard.CanCollide, shard.CanTouch, shard.CanQuery, shard.CastShadow = true, false, false, false, false
		shard.CFrame = CFrame.new(at) * CFrame.Angles(0, i * 1.26 + math.random(), 0) * CFrame.new(0, high / 2 - 0.2, radius * math.random() * 0.7) * CFrame.Angles(math.random() * 0.5, math.random() * 6, 0)
		shard.Parent = workspace
		table.insert(list, shard)
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = BLUE, 16, 1.6, false, list[1]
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
	local marks: { BasePart }, ring: UIStroke?, glow: PointLight? = {}, nil, nil
	if kind == "Sweep" then
		marks = sweep(zone)
	elseif LANES[kind] then
		marks = lane(zone, radius)
	elseif not OWN[kind] then
		local disc
		disc, ring = circle(zone.Position, radius, if kind == "Peek" then BLUE elseif kind == "Lava" then HOT else RED)
		disc.Parent = workspace
		marks = { disc }
		if HEAVY[kind] or kind == "Peek" then -- its crystals shine through every crack before it comes
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = BLUE, radius * 4, 0, false, disc
			glow = light
		end
	end
	falls[zone] = {
		zone = zone, kind = kind, at = zone.Position, radius = radius, from = workspace:GetServerTimeNow(), lands = lands, over = lands + (zone:GetAttribute("Lasts") or 0) :: number,
		marks = marks, ring = ring, glow = glow, thing = if HIGH[kind] then build(kind, radius) else {}, down = false,
	}
end

local function remove(zone: Instance)
	local fall = falls[zone]
	if fall then
		falls[zone] = nil
		for _, mark in fall.marks do
			mark:Destroy()
		end
		for _, piece in fall.thing do
			piece.part:Destroy()
		end
	end
end

local function near(at: Vector3): number
	return (workspace.CurrentCamera.CFrame.Position - at).Magnitude
end

-- The centipede falls on its whole length, up to eight rings at the same moment. Only the one nearest to these ears is loud, the others follow
-- quietly, one shell after the other.
local function echoes(fall: Fall): boolean
	if fall.kind ~= "Flop" then
		return false
	end
	local mine, giant = near(fall.at), fall.zone:GetAttribute("Giant")
	for _, other in falls do
		if other ~= fall and other.kind == "Flop" and other.lands == fall.lands and other.zone:GetAttribute("Giant") == giant and near(other.at) < mine then
			return true
		end
	end
	return false
end

local function crash(fall: Fall)
	fall.down = true
	if fall.kind == "Sweep" then
		Sfx.at(fall.at, "KaijuTail", 1, 260)
		MoodController.Thump(math.clamp(1.1 - near(fall.at) / 120, 0, 1))
		return
	elseif fall.kind == "Beam" or (LANES[fall.kind] and fall.kind ~= "Zap") then
		return
	elseif QUIET[fall.kind] then
		for _, mark in fall.marks do
			mark:Destroy()
		end
		return
	elseif fall.kind == "Zap" then -- a flash along the line
		local from, to = fall.at + Vector3.yAxis * 2.6, (fall.zone:GetAttribute("To") :: Vector3) + Vector3.yAxis * 2.6
		local bolt = plain("Bolt", Vector3.new(0.5, 0.5, (to - from).Magnitude), RED)
		bolt.Material, bolt.CastShadow, bolt.CFrame = Enum.Material.Neon, false, CFrame.lookAt((from + to) / 2, to)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Parent = RED, 22, if Settings.of(Players.LocalPlayer, "NoFlash") then 0.8 else 4, bolt
		bolt.Parent = workspace
		Debris:AddItem(bolt, 0.13)
		Sfx.at(from, "RobotZap", 1, 170, 0.95 + math.random() * 0.1)
		Fx.Step(to - Vector3.yAxis * 2.4, 0.4, true)
		return
	elseif fall.kind == "Burn" then
		fall.marks = embers(fall.at, fall.radius)
		return
	elseif OWN[fall.kind] then
		return
	elseif fall.kind == "Peek" or fall.kind == "Lava" then
		for _, mark in fall.marks do
			mark:Destroy()
		end
		if fall.kind == "Lava" then
			fall.marks, fall.ring = puddle(fall.at, fall.radius), nil
			Sfx.at(fall.at, "ProblemLava", 0.8, 80, 0.9 + math.random() * 0.2)
			Fx.Step(fall.at, 0.4, true)
		end
		return
	end
	for _, mark in fall.marks do
		mark:Destroy()
	end
	if fall.kind == "March" then -- its body shows that it is there
		return
	elseif fall.kind == "Pounce" then
		Fx.Step(fall.at, 0.9)
		MoodController.Thump(math.clamp(0.8 - near(fall.at) / 45, 0, 1))
		return
	end
	local heavy = HEAVY[fall.kind] == true or fall.kind == "Meteor" or (VOICE[fall.kind] ~= nil and not SOFT[fall.kind])
	if not DRAWN[fall.kind] then
		Fx.Step(fall.at, 1, true)
		if fall.kind ~= "Parcel" then
			Fx.Chips(fall.at + Vector3.yAxis, Vector3.yAxis)
		end
	end
	if heavy and not DRAWN[fall.kind] then -- dust all around
		for i = 1, 6 do
			Fx.Step(fall.at + CFrame.Angles(0, i * 1.05, 0).LookVector * fall.radius, 1.3)
		end
	end
	if echoes(fall) then
		task.delay(0.08 + (fall.zone:GetAttribute("Foot") or 1) * 0.03, Sfx.at, fall.at, "SurpriseCrash", 0.15, 90, 0.8 + math.random() * 0.25)
		return
	elseif fall.zone:GetAttribute("Hush") then -- the volcano falls over: PeakFall tells it, this is only the weight below it
		Sfx.at(fall.at, "SurpriseCrash", 0.2, 120, 0.6)
		MoodController.Thump(math.clamp(1.2 - near(fall.at) / 170, 0, 1))
		return
	end
	Sfx.at(fall.at, "SurpriseCrash", if heavy then 1 else 0.7, if heavy then 260 else 110, if heavy then 0.6 else 0.9 + math.random() * 0.25)
	if HEAVY[fall.kind] then
		Sfx.at(fall.at, if fall.kind == "Bite" then "KaijuBite" else "KaijuStep", 1, 420)
	end
	if VOICE[fall.kind] then
		Sfx.at(fall.at, VOICE[fall.kind], 1, if fall.kind == "Tread" then 140 elseif fall.kind == "Sprout" or fall.kind == "Snatch" then 90 elseif fall.kind == "Tap" or fall.kind == "Inhale" or fall.kind == "Crumb" or fall.kind == "Spew" or fall.kind == "Peck" or fall.kind == "Belly" or fall.kind == "Shock" or fall.kind == "Hoist" then 130 else 320, if fall.kind == "Erupt" then 0.7 else 0.85, "Creatures")
	end
	MoodController.Thump(math.clamp(1.2 - near(fall.at) / (if heavy then 170 else 45), 0, 1))
	if fall.kind == "Parcel" then -- from here on it is loot like any other
		for _, piece in fall.thing do
			piece.part:Destroy()
		end
	end
end

local function draw(now: number)
	for zone, fall in falls do
		local left = fall.lands - now
		local done = math.clamp(1 - left / math.max(0.1, fall.lands - fall.from), 0, 1)
		if fall.kind == "Sweep" or LANES[fall.kind] then -- fades in, then goes out where it has passed
			local passed = math.clamp(-left / math.max(0.1, fall.over - fall.lands), 0, 1)
			local blink = if left > 0 then 0.8 - 0.35 * done - (if left < 0.4 then 0.2 else 0) else 0.45
			for i, mark in fall.marks do
				local glows = mark.Material == Enum.Material.Neon
				local gone = if fall.kind == "Sweep" then math.ceil(i / 4) / WEDGES < passed else passed >= 1
				mark.Transparency = if gone then 1 elseif glows then 1 - done else blink
			end
		elseif fall.kind == "Lava" and fall.down then
			local glow = 0.85 + 0.15 * math.sin(now * 3 + fall.at.X)
			for i, mark in fall.marks do -- it cools down at the end
				local cold = math.clamp((now - fall.over + 1.2) / 1.2, 0, 1)
				if i > 1 then
					mark.Color = Color3.fromHex(if i == 2 then "FF5A12" else "FFC23A"):Lerp(Color3.fromHex("5B2A1C"), 1 - glow * (1 - cold))
				end
				mark.Transparency = if now > fall.over then math.clamp((now - fall.over) / 0.8, 0, 1) else 0
			end
		elseif fall.kind == "Burn" then
			if fall.down and now > fall.over - 0.6 then
				for _, mark in fall.marks do
					mark.Transparency = math.clamp((now - fall.over + 0.6) / 0.6, 0, 1)
				end
			end
		elseif not fall.down and fall.ring then
			local fill = (fall.ring.Parent :: Instance):FindFirstChild("Fill") :: Frame
			fill.Size = UDim2.fromScale(done, done)
			if fall.glow then
				fall.glow.Brightness = 5 * done * (0.75 + 0.25 * math.noise(now * 14, fall.at.X))
			end
		end
		if fall.kind == "Meteor" and left < 1.9 and not fall.sound then
			fall.sound = true
			Sfx.at(fall.at, "ProblemMeteor", 0.8, 150, 1.1)
		end
		if left <= 0 and not fall.down then
			crash(fall)
		end
		-- Rubble sinks into the floor. Reduced motion keeps all of it, because it is a warning.
		if #fall.thing > 0 then
			local high = HIGH[fall.kind] * math.clamp(left / FALL[fall.kind], 0, 1) ^ 0.8
			if left < -1 then
				high = -4 * math.clamp((-left - 1) / 1.4, 0, 1)
			end
			for _, piece in fall.thing do
				if left < FALL[fall.kind] and not (fall.down and fall.kind == "Parcel") then
					piece.part.CFrame = CFrame.new(fall.at + (if fall.kind == "Meteor" and high > 0 then Vector3.new(high * 0.6, high, high * 0.25) else Vector3.yAxis * high)) * piece.at
					if not piece.part.Parent then
						piece.part.Parent = workspace
					end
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
		light.Color, light.Range, light.Brightness, light.Parent = Color3.fromHex("FF5A3C"), 18, if Settings.of(Players.LocalPlayer, "NoFlash") then 0 else 3, flash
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
		if rumble and not Ui.calm() then
			MoodController.Thump(0.16 + 0.12 * math.noise(os.clock() * 4, 7))
		end
	end)
end

return SurpriseController
