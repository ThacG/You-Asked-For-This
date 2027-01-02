--!strict
-- What the beach, the museum, the circus and the castle look and sound like while their special thing happens: the sea that comes in and
-- people on boards, beams in doorways, flights out of cannons, loot that sails over the walls. Also the ceiling of the cavern that listens
-- and the graves that trade. PlaceActs and OpenActs on the server decide.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Sticker = require(Client:WaitForChild("Sticker"))
local Kit = require(Client:WaitForChild("Kit"))
local Ceiling = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Ceiling"))
local Fx = require(Client:WaitForChild("Fx"))
local Places = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Places"))
local Poses = require(Client:WaitForChild("Poses"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))

local SightsController = {}

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local RED, MINT, AMBER, SEA = Color3.fromHex("FF3B2E"), Color3.fromHex("4FD6A0"), Color3.fromHex("FFC24A"), Color3.fromHex("1FA0AE")
local player = Players.LocalPlayer
local map: Instance?

local function calm(): boolean
	return Ui.calm()
end

local function rootOf(who: Player): BasePart?
	local character = who.Character
	return character and character.PrimaryPart
end

local function floorY(): number
	local spot = map and map:GetAttribute("FloorY")
	return if type(spot) == "number" then spot else 0
end

-- The sea ---------------------------------------------------------------------------------------------------------

type Band = { knots: { Attachment }, beams: { Beam } } -- a line of foam
type Sea = { sheet: Part, far: Part, foam: Band, ends: { Part }, surf: { Texture }, coast: CFrame, shore: Vector3, length: number, profile: string, level: number?, edge: { number }, waves: { Texture }, loop: AudioPlayer?, horn: number?, came: boolean, left: boolean }
local sea: Sea?
local STEP = 20 -- studs between two knots of the foam line
local SLOPE = 0.075 -- how steep the sand is at the water
local boards: { [Player]: { board: Props.Prop, spray: BasePart, lean: number, yaw: number, lift: number } } = {}

-- The foam at the edge lies on the wet sand. On the water it would vanish, because see-through things are drawn by how near they are, and the water is always near. So the breakers are a picture on the water itself.
local function band(home: BasePart, length: number, wide: number): Band
	local new: Band = { knots = {}, beams = {} }
	for i = 0, length / STEP do
		local knot = Instance.new("Attachment")
		knot.Parent = home
		new.knots[i + 1] = knot
		if i > 0 then
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = new.knots[i], knot, wide, wide
			beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = Art.of("FxFoam.png"), Enum.TextureMode.Stretch, 1, 0
			beam.FaceCamera, beam.Segments, beam.ZOffset, beam.LightInfluence = false, 6, 0.3, 0.7
			beam.CurveSize0, beam.CurveSize1, beam.Transparency = STEP / 3, STEP / 3, NumberSequence.new(1)
			beam.Parent = home
			new.beams[i] = beam
		end
	end
	return new
end

-- out: how far inland each knot is, nil where there is no water line. high: how far above the coast it lies there. seen: how clear the band is.
local function lay(water: Sea, line: Band, out: (number) -> number?, high: number, seen: number, wide: number)
	local side, before = math.sign(water.shore.X), nil :: number?
	for i, knot in line.knots do
		local z, here, after = (i - 1) * STEP - water.length / 2, out(i), out(math.min(i + 1, #line.knots))
		if here then
			local lean = ((after or here) - (before or here)) / STEP / (if before and after and i > 1 and i < #line.knots then 2 else 1)
			local along = Vector3.new(side * lean, 0, 1).Unit
			local inland = Vector3.new(side, SLOPE, -lean).Unit
			knot.WorldCFrame = water.coast * CFrame.fromMatrix(Vector3.new(side * (here - math.abs(water.shore.X)), high + SLOPE * (here - water.edge[i]), z), along, inland)
		end
		local beam = line.beams[i - 1]
		if beam then
			local whole = here ~= nil and before ~= nil and math.abs(here - before) < STEP * 0.8
			beam.Transparency, beam.Width0, beam.Width1 = NumberSequence.new(if whole then 1 - seen else 1), wide, wide
		end
		before = here
	end
end

local function pour(site: Instance): Sea
	local old = sea
	if old then
		return old
	end
	local shore = site:GetAttribute("Shore") :: Vector3
	local length = site:GetAttribute("Length") :: number
	local sheet = Props.plain(Vector3.new(length + 72, 0.2, length), SEA)
	sheet.Name, sheet.Transparency = "Sea", 0.3
	local far = Props.plain(Vector3.new(1600, 0.2, 2000), Color3.fromHex("198DA2"))
	far.Name, far.Transparency, far.Parent = "Deep", 0.04, sheet
	local ends = {}
	for _ = 1, 2 do -- the shallow water goes on past both ends of the beach
		local part = Props.plain(Vector3.new(96, 0.2, 420), SEA)
		part.Name, part.Transparency, part.Parent = "Sea", 0.3, sheet
		table.insert(ends, part)
	end
	local home = Props.plain(Vector3.one, SEA)
	home.Name, home.Transparency, home.CFrame, home.Parent = "Foam", 1, site:GetAttribute("Coast") :: CFrame, sheet
	local foam = band(home, length, 10)
	local waves, surf = {}, {}
	for _, part in { sheet, far, ends[1], ends[2] } do
		for i, wide in { 34, 55 } do -- two layers that drift apart
			local art = Instance.new("Texture")
			art.Texture, art.Face, art.StudsPerTileU, art.StudsPerTileV, art.Transparency = Art.of("PlaceSurfaceTideWater.png"), Enum.NormalId.Top, wide, wide, if i == 1 then 0.66 else 0.78
			art.ZIndex, art.Parent = i, part
			table.insert(waves, art)
		end
	end
	for _, part in { sheet, ends[1], ends[2] } do
		for i = 1, if calm() then 1 else 2 do
			local art = Instance.new("Texture")
			art.Texture, art.Face, art.StudsPerTileU, art.StudsPerTileV, art.Transparency = Art.of("FxSurf.png"), Enum.NormalId.Top, if i == 1 then 62 else 97, if i == 1 then 120 else 171, if i == 1 then 0.1 else 0.45
			art.ZIndex, art.Parent = 2 + i, part
			table.insert(surf, art)
		end
	end
	local new: Sea = { sheet = sheet, far = far, foam = foam, ends = ends, surf = surf, coast = site:GetAttribute("Coast") :: CFrame, shore = shore, length = length,
		profile = site:GetAttribute("Profile") :: string, waves = waves, edge = {}, came = false, left = false }
	sea = new
	return new
end

local function drain()
	local old = sea
	sea = nil
	if old then
		old.sheet:Destroy()
		if old.loop then
			old.loop:Destroy()
		end
	end
end

-- White lines come in on the water, and every wave runs up the sand a little and back.
local function roll(water: Sea, t: number)
	local slow = calm()
	for i, art in water.surf do
		art.OffsetStudsU = -t * (if slow then 2 else 4.5 - i % 2) % art.StudsPerTileU
	end
	lay(water, water.foam, function(i)
		local edge = water.edge[i]
		return if edge then edge + 1.2 + math.sin(t * (if slow then 0.4 else 0.9) + i * 0.55) * 1.8 else nil
	end, (water.level or 0) + 0.16, 0.95, 9)
end

local function tide(t: number)
	local site = map
	if not site or (not sea and not site:GetAttribute("Shore")) then
		return
	end
	local water = pour(site)
	local side = math.sign(water.shore.X)
	for i, wave in water.waves do
		wave.OffsetStudsU = -t * (if i % 2 == 1 then 1.6 else 1.1) % wave.StudsPerTileU
		wave.OffsetStudsV = t * (if i % 2 == 1 then 0.24 else -0.17) % wave.StudsPerTileV
	end
	local at = site:GetAttribute("TideAt") :: number?
	if not at and water.horn then
		if water.loop then
			water.loop:Destroy()
		end
		water.loop, water.horn, water.came, water.left = nil, nil, false, false
	elseif not at and water.level ~= nil then
		roll(water, t)
		return
	end
	local row, since = Places.List.Beach, if at then t - at else -1
	if at and not water.horn then
		water.horn = t
		Sfx.play("TideHorn", 0.8)
	end
	local level = Places.tide(row, since)
	if not water.came and since > 0 then
		water.came = true
		Sfx.play("TideRush", 0.7)
		local loop = Sfx.make("TideLoop", 0)
		loop.Looping = true
		loop:Play()
		water.loop = loop
	elseif not water.left and since > row.rise + row.lasts then
		water.left = true
		Sfx.play("TideRush", 0.45, 0.8)
	end
	if water.loop then
		water.loop.Volume = 0.35 * level
	end
	local bob = if calm() then 0 else math.sin(t * 1.3) * 0.12 * level
	local y = Places.level(since) + bob
	if water.level == y then
		roll(water, t)
		return
	end
	local edge = math.abs(water.shore.X)
	local atSea = water.coast * CFrame.new(-side * edge, y - 0.1, 0)
	local turn = CFrame.Angles(0, if side == -1 then 0 else math.pi, 0) -- the pictures on the water run towards the land
	water.sheet.CFrame = atSea * CFrame.new(side * (water.length - 72) / 2, 0, 0) * turn
	water.far.CFrame = atSea * CFrame.new(-side * (72 + water.far.Size.X / 2), 0, 0) * turn
	for i, part in water.ends do
		part.CFrame = atSea * CFrame.new(-side * 24, 0, (if i == 1 then -1 else 1) * (water.length / 2 + part.Size.Z / 2)) * turn
	end
	-- The first dry sample inland from the sea is the moving water line.
	for i in water.foam.knots do
		local base = math.clamp(math.round((i - 1) * STEP / 10), 0, water.length / 10 - 1) * (water.length / 4)
		local previous, inland = -water.shore.Z, nil :: number?
		for j = 1, water.length / 4 do
			local ground = (string.byte(water.profile, base + j) - 78) / 15
			if ground > y then
				inland = (j - 2 + (y - previous) / (ground - previous)) * 4
				break
			end
			previous = ground
		end
		water.edge[i] = inland :: any
	end
	water.level = y
	roll(water, t)
end

local splashAt: { [Player]: number } = {}
local function surf(t: number, dt: number)
	if not sea and not next(boards) and (not map or map:GetAttribute("Place") ~= "Forest") then
		return
	end
	local surface = if sea then sea.sheet.Position.Y + 0.1 else floorY()
	for _, who in Players:GetPlayers() do
		local root, mine = rootOf(who), boards[who]
		if not who:GetAttribute("Surf") or not root then
			if mine then
				Props.drop(mine.board)
				mine.spray:Destroy()
				boards[who] = nil
			end
			if root and who:GetAttribute("Wade") and t > (splashAt[who] or 0) and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 4 then
				splashAt[who] = t + 0.28
				Fx.Splash(Vector3.new(root.Position.X, surface, root.Position.Z))
				Sfx.at(root.Position, "WadeStep", 0.45, 50, 0.9 + math.random() * 0.25)
			end
			continue
		end
		if not mine then
			local spray = Props.plain(Vector3.new(1.2, 0.2, 0.6), SEA)
			spray.Transparency = 1
			local drops = Instance.new("ParticleEmitter")
			drops.Texture, drops.Rate, drops.EmissionDirection = Art.of("FxSpark.png"), 0, Enum.NormalId.Back
			drops.Size, drops.Lifetime, drops.Speed, drops.SpreadAngle = NumberSequence.new(0.5, 0.1), NumberRange.new(0.3, 0.6), NumberRange.new(9, 15), Vector2.new(28, 28)
			drops.Color, drops.Acceleration, drops.LightInfluence, drops.Parent = ColorSequence.new(Color3.fromHex("E6FBFF")), Vector3.new(0, -26, 0), 0.4, spray
			mine = { board = Props.make("SurfBoard", 1, Color3.fromHex("FFC933")), spray = spray, lean = 0, yaw = 0, lift = 0 }
			boards[who] = mine
			Sfx.at(root.Position, "LeverPull", 0.6, 60, 1.3)
		end
		local humanoid = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
		local feet = root.Position.Y - root.Size.Y / 2 - (if humanoid then humanoid.HipHeight else 2)
		local _, yaw = root.CFrame:ToOrientation()
		local turn = (yaw - mine.yaw + math.pi) % (2 * math.pi) - math.pi
		mine.yaw = yaw
		mine.lean += (math.clamp(turn / math.max(dt, 0.001) * 0.14, -0.5, 0.5) - mine.lean) * math.min(1, dt * 8)
		local pace = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		-- They really wade on the sand, but everybody sees them on top of the water.
		mine.lift = Places.depth(surface, feet)
		local at = CFrame.new(root.Position.X, feet + mine.lift, root.Position.Z) * CFrame.Angles(0, yaw, 0)
		Props.put(mine.board, at * CFrame.Angles(math.clamp(pace / 27, 0, 1) * 0.12, 0, mine.lean) * CFrame.Angles(0, math.pi, 0))
		mine.spray.CFrame = at * CFrame.new(0, 0.2, 3.6)
		local drops = mine.spray:FindFirstChildOfClass("ParticleEmitter")
		if drops then
			drops.Rate = if pace > 5 then pace * (if calm() then 1 else 2.6) * Obey.look().particles else 0
		end
	end
end

-- Beams -----------------------------------------------------------------------------------------------------------

type Beam = { mark: Instance, lines: { Part }, lamp: PointLight, at: CFrame, low: boolean, phase: number, on: boolean?, near: number, buzz: AudioPlayer? }
local beams: { [Instance]: Beam } = {}
local offBefore = false

local function stretch(mark: Instance)
	local at, wide = mark:GetAttribute("At") :: CFrame?, mark:GetAttribute("Width") :: number?
	if mark.Name ~= "Beam" or not at or not wide then
		return
	end
	local low = mark:GetAttribute("Low") == true
	local lines, half = {}, wide / 2 - 0.4
	for _, y in if low then { 0.75, 1.6 } else { 1, 2.8, 4.6, 6.4, 8.2 } do
		local line = Props.plain(Vector3.new(0.16, half * 2, 0.16), RED, Enum.PartType.Cylinder)
		line.Size = Vector3.new(half * 2, if low then 0.24 else 0.16, if low then 0.24 else 0.16)
		line.Material, line.CFrame = Enum.Material.Neon, at * CFrame.new(0, y, 0)
		table.insert(lines, line)
	end
	for _, side in { -1, 1 } do
		local post = Props.make(if low then "LaserPostLow" else "LaserPost", 1, Color3.fromHex("2A313B"))
		Props.put(post, at * CFrame.new(side * (half + 0.1), 0, 0) * CFrame.Angles(0, -side * math.pi / 2, 0))
		for _, piece in post.pieces do
			table.insert(lines, piece.part :: any)
			piece.part:SetAttribute("Post", true)
		end
	end
	beams[mark] = { mark = mark, lines = lines, lamp = Props.lamp(lines[1], RED, 12, 0.6), at = at, low = low, phase = mark:GetAttribute("Phase") :: number, near = 0 }
	mark:GetAttributeChangedSignal("Rest"):Connect(function()
		Sfx.at(at.Position + Vector3.yAxis * 4, "LaserAlarm", 1, 200)
		local flash = Props.plain(Vector3.one, RED)
		flash.Transparency, flash.CFrame = 1, at * CFrame.new(0, 7, 0)
		local light = Props.lamp(flash, RED, 46, 5)
		TweenService:Create(light, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, if calm() or Settings.of(Players.LocalPlayer, "NoFlash") then 0 else 4, true), { Brightness = 0.4 }):Play()
		Debris:AddItem(flash, 3.4)
	end)
end

local function cut(mark: Instance)
	local beam = beams[mark]
	if beam then
		beams[mark] = nil
		for _, line in beam.lines do
			line:Destroy()
		end
	end
end

local function guard(t: number)
	if not next(beams) or not map then
		return
	end
	local row = Places.List.Museum
	local off = t < ((map:GetAttribute("BeamsOff") or 0) :: number)
	if off ~= offBefore then
		offBefore = off
		Sfx.play(if off then "ShopPowerCut" else "GravityOn", 0.5)
	end
	for _, beam in beams do
		local rest = t < ((beam.mark:GetAttribute("Rest") or 0) :: number)
		local on = not off and not rest and (beam.low or Places.beam(row, t, beam.phase) > 0)
		-- Dotted for a moment before it lights up again.
		local soon = not on and not off and not rest and not beam.low and Places.beam(row, t + 0.45, beam.phase) > 0
		if on ~= beam.on then
			beam.on, beam.lamp.Enabled = on, on
			if on and not beam.low and Props.near(beam.at.Position, 50) > 0 then
				Sfx.at(beam.at.Position + Vector3.yAxis * 3, "LaserOn", 0.35, 50)
			end
		end
		local clear = if on then (if calm() then 0.05 else 0.05 + 0.12 * math.abs(math.sin(t * 9 + beam.phase))) elseif soon then 0.72 else 1
		for _, line in beam.lines do
			if not line:GetAttribute("Post") then
				line.Transparency = clear
			end
		end
	end
end

-- Flights ---------------------------------------------------------------------------------------------------------

type Flight = { starts: number, from: Vector3, to: CFrame, fired: boolean, ring: Part, landed: boolean }
local flights: { [Player]: Flight } = {}

local function arc(a: Vector3, b: Vector3, high: number, share: number): Vector3
	return a:Lerp(b, share) + Vector3.yAxis * high * 4 * share * (1 - share)
end

local function circle(at: Vector3, wide: number, color: Color3): Part
	local ring = Props.plain(Vector3.new(0.06, wide * 2, wide * 2), color, Enum.PartType.Cylinder)
	ring.Material, ring.Transparency = Enum.Material.Neon, 0.55
	ring.CFrame = CFrame.new(at.X, floorY() + 0.14, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
	return ring
end

local function fly(t: number)
	local row = Places.List.Circus
	for _, who in Players:GetPlayers() do
		local starts, flight = who:GetAttribute("Flight") :: number?, flights[who]
		local character, root = who.Character, rootOf(who)
		if not starts or not character or not root then
			if flight then
				flight.ring:Destroy()
				flights[who] = nil
			end
			continue
		end
		if not flight then
			local from, to = who:GetAttribute("FlyFrom") :: Vector3, who:GetAttribute("FlyTo") :: CFrame
			flight = { starts = starts, from = from, to = to, fired = false, landed = false, ring = circle(to.Position, 3.4, if who == player then MINT else AMBER) }
			flights[who] = flight
		end
		local share = (t - flight.starts) / row.flight
		local flat = (flight.to.Position - flight.from) * Vector3.new(1, 0, 1)
		local face = CFrame.lookAlong(Vector3.zero, if flat.Magnitude > 1 then flat else flight.to.LookVector)
		if share < 0 then -- in the barrel, and it shakes
			local shake = if calm() then 0 else math.sin(t * 60) * 0.06
			character:PivotTo(face + flight.from + Vector3.new(shake, 0.6, 0))
		elseif share < 1 then
			if not flight.fired then
				flight.fired = true
				Sfx.at(flight.from, "CannonFire", 1, 220)
				Props.puffs(flight.from + face.LookVector * 3, 5, 1)
				Props.burst(flight.from + Vector3.yAxis * 2, AMBER, 14, 7)
				if who == player then
					Sfx.play("CannonFly", 0.7)
				end
			end
			character:PivotTo(face + arc(flight.from, flight.to.Position, row.high - 6, share))
		else
			character:PivotTo(flight.to)
			if not flight.landed then
				flight.landed = true
				local ground = Vector3.new(flight.to.X, floorY(), flight.to.Z)
				Sfx.at(ground, "BearSlam", 0.8, 120, 1.2)
				Fx.Step(ground, 1)
				Props.burst(ground, AMBER, 10, 5)
			end
		end
		flight.ring.Transparency = 0.5 + (if calm() then 0 else 0.2 * math.sin(t * 8))
	end
end

local function pose()
	local t = workspace:GetServerTimeNow()
	for who, flight in flights do
		local character = who.Character
		if character then
			local share = (t - flight.starts) / Places.List.Circus.flight
			if share < 0 then
				Poses.apply(character, Poses.Ball, 1)
			elseif share < 0.85 then
				Poses.apply(character, Poses.Hero, math.clamp(share * 7, 0, 1), Poses.Ball)
			else
				Poses.apply(character, Poses.Ball, math.clamp((share - 0.85) * 12, 0, 1), Poses.Hero)
			end
		end
	end
	for who, board in boards do
		local character = who.Character
		if character then
			Poses.apply(character, Poses.Surf, 1, nil, board.lift)
		end
	end
end

-- Thrown loot -----------------------------------------------------------------------------------------------------

type Shot = { mark: Instance, body: BasePart?, home: CFrame, from: Vector3, starts: number, ring: Part?, over: boolean }
local shots: { [Instance]: Shot } = {}

local function throw(mark: Instance)
	if mark.Name == "Shot" then
		shots[mark] = { mark = mark, home = CFrame.identity, from = mark:GetAttribute("From") :: Vector3, starts = mark:GetAttribute("Starts") :: number, over = false }
	end
end

local function sail(t: number)
	local row = Places.List.Castle
	for mark, shot in shots do
		if not shot.body and map and not shot.over then
			for _, item in map:GetChildren() do
				if item:IsA("BasePart") and item:GetAttribute("Item") == mark:GetAttribute("Item") then
					shot.body, shot.home = item, item.CFrame
					shot.ring = circle(item.Position, 2.4, AMBER)
				end
			end
		end
		local body = shot.body
		if not body then
			continue
		end
		local share = (t - shot.starts) / row.flight
		if share >= 1 or not body.Parent then
			if not shot.over then
				shot.over = true
				if body.Parent then
					body.CFrame = shot.home
					Fx.Step(shot.home.Position, 0.8)
					Sfx.at(shot.home.Position, "LootThud", 1, 110)
				end
				if shot.ring then
					shot.ring:Destroy()
				end
				shots[mark] = nil
			end
			continue
		end
		share = math.max(0, share)
		body.CFrame = CFrame.new(arc(shot.from, shot.home.Position, row.high, share)) * CFrame.Angles(share * 14, share * 5, 0)
	end
end

-- The ceiling that listens ---------------------------------------------------------------------------------------

-- How loud it is, in words, in teeth that light up one after the other, in colour, and in how far the bar is.
type Meter = { gui: ScreenGui, word: TextLabel, fill: Frame, teeth: { TextLabel }, edge: UIStroke, base: Frame, stage: number, falls: number, shown: number }
local meter: Meter?
local TONES, UNLIT = { Kit.MINT, Kit.YELLOW, Color3.fromHex("FF6A5A") }, Color3.fromHex("8A8FB0")

local function hang(): Meter
	local gui = Kit.gui("RunCeiling", 4)
	local base = Ui.make("Frame", { Name = "Ceiling", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.63, 0), Size = UDim2.fromOffset(168, 62), BackgroundTransparency = 1 }, gui)
	Kit.fit(gui, base)
	local plate, edge = Hardware.pane(base, 0, 0, 168, 62)
	local word = Sticker.loud(Kit.text(plate, "", 10, 4, 98, 22, 18, Kit.MINT))
	Sticker.loud(Kit.text(plate, "CEILING", 10, 23, 98, 16, 13, Kit.IVORY, nil, Kit.BOLD), 1.5)
	local teeth = {}
	for i = 1, #Ceiling.Stages do -- stones that hang down, one more for every stage
		teeth[i] = Sticker.loud(Kit.text(plate, "▼", 100 + (i - 1) * 21, 3, 21, 30, 16 + i * 3, UNLIT, Enum.TextXAlignment.Center), 2)
	end
	local well = Kit.box(plate, 10, 43, 148, 10, Hardware.INK, 5)
	local fill = Ui.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Kit.MINT }, well)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 5) }, fill)
	for i = 2, #Ceiling.Stages do
		Ui.make("Frame", { Position = UDim2.fromScale(Ceiling.Stages[i].from / Ceiling.Full, 0), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = Kit.IVORY, ZIndex = 3 }, well)
	end
	return { gui = gui, word = word, fill = fill, teeth = teeth, edge = edge, base = base, stage = 0, falls = 0, shown = 0 }
end

local function unhang()
	local old = meter
	meter = nil
	if old then
		old.gui:Destroy()
	end
end

local lake: { Texture }? -- its waves

local function drift(dt: number)
	local water = map and map:FindFirstChild("Water", true)
	if not lake and water then
		local new: { Texture } = {}
		for _, art in water:GetChildren() do
			table.insert(new, art :: Texture)
		end
		lake = new
	end
	for i, art in lake or {} do
		art.OffsetStudsU += dt * (if i == 1 then 0.9 else -0.6)
		art.OffsetStudsV += dt * (if i == 1 then 0.5 else 0.8)
	end
end

local function hearken(t: number, dt: number)
	local loud = map and map:GetAttribute("Loud") :: number?
	if not loud then
		unhang()
		return
	end
	drift(dt)
	local now = meter or hang()
	meter = now
	now.shown += (loud - now.shown) * math.min(1, dt * 8)
	now.fill.Size = UDim2.fromScale(math.clamp(now.shown / Ceiling.Full, 0, 1), 1)
	local stage = Ceiling.stage(loud)
	if stage ~= now.stage then
		if stage > now.stage and now.stage > 0 then
			Sfx.play("CeilingCreak", if stage == 2 then 0.45 else 0.75, if stage == 2 then 1.15 else 0.9)
		end
		now.stage = stage
		now.word.Text = Ceiling.Stages[stage].name
		now.word.TextColor3, now.edge.Color, now.fill.BackgroundColor3 = TONES[stage], TONES[stage], TONES[stage]
		for i, tooth in now.teeth do
			tooth.TextColor3 = if i <= stage then TONES[stage] else UNLIT
		end
	end
	now.base.Rotation = if stage == 3 and not calm() then math.sin(t * 28) * 1.2 else 0
	local falls = ((map :: Instance):GetAttribute("Falls") or 0) :: number
	if falls > now.falls then
		Sfx.play("CeilingRumble", 0.8)
	end
	now.falls = falls
end

-- Fine dust trickles down where a stone is about to fall. The ring on the ground and the stone itself are in SurpriseController.
local TOP = 15
local function dust(zone: Instance)
	if zone.Name ~= "Zone" or not zone:IsA("BasePart") or not map or map:GetAttribute("Place") ~= "Cavern" or zone:GetAttribute("Kind") ~= "Rubble" then
		return
	end
	local left = ((zone:GetAttribute("Lands") or 0) :: number) - workspace:GetServerTimeNow()
	if left <= 0.1 then
		return
	end
	local from = Props.plain(Vector3.new(4, 0.2, 4), Color3.fromHex("C9B59A"))
	from.Transparency, from.CFrame = 1, CFrame.new(zone.Position + Vector3.yAxis * TOP)
	local grains = Instance.new("ParticleEmitter")
	grains.Texture, grains.Rate, grains.EmissionDirection = "rbxasset://textures/particles/smoke_main.dds", (if calm() then 14 else 34) * Obey.look().particles, Enum.NormalId.Bottom
	grains.Size, grains.Lifetime = NumberSequence.new(0.5, 1.5), NumberRange.new(0.9, 1.2)
	grains.Speed, grains.Acceleration, grains.SpreadAngle = NumberRange.new(5, 8), Vector3.new(0, -9, 0), Vector2.new(6, 6)
	grains.Color, grains.Transparency = ColorSequence.new(Color3.fromHex("D8C6AA")), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	grains.Parent = from
	Sfx.at(zone.Position + Vector3.yAxis * 8, "CeilingCreak", 0.35, 60)
	task.delay(left, function()
		grains.Enabled = false
		if zone.Parent then
			Sfx.at(zone.Position, "StoneFall", 1, 120)
			Props.puffs(zone.Position, if calm() then 2 else 4, 1.6)
		end
	end)
	Debris:AddItem(from, left + 1.4)
end

-- The things people use -------------------------------------------------------------------------------------------

-- Lit while it can be used, dark while it rests.
local function ready(part: BasePart, color: Color3, range: number, act: ((boolean) -> ())?)
	local light, again = Props.lamp(part, color, range, 0.9), 0
	local function look()
		local rest = ((part:GetAttribute("Rest") or 0) :: number) - workspace:GetServerTimeNow()
		light.Enabled = rest <= 0
		if act then
			act(rest <= 0)
		end
		if rest > 0 then
			again += 1
			local mine = again
			task.delay(rest + 0.05, function()
				if mine == again and part.Parent then
					look()
				end
			end)
		end
	end
	part:GetAttributeChangedSignal("Rest"):Connect(look)
	look()
end

local gadgets: { [string]: (BasePart) -> () } = {}

function gadgets.Fuse(part)
	ready(part, AMBER, 11, function(on)
		for _, item in part:GetDescendants() do
			if item:IsA("BasePart") and string.find(item:GetAttribute("Surface") or "", "^Glow_") then
				item.Color, item.Material = if on then AMBER else Color3.fromHex("4A3A22"), if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end
	end)
end

function gadgets.Cannon(part)
	ready(part, AMBER, 12)
	part:GetAttributeChangedSignal("Fires"):Connect(function()
		local fires = part:GetAttribute("Fires") :: number
		local thing = part.Parent
		local fuse = Props.plain(Vector3.one * 0.3, AMBER, Enum.PartType.Ball)
		fuse.Material, fuse.CFrame = Enum.Material.Neon, part.CFrame * CFrame.new(0, 1.2, -part.Size.Z * 0.42)
		local sparks = Instance.new("ParticleEmitter")
		sparks.Texture, sparks.Rate, sparks.Size, sparks.Lifetime, sparks.Speed, sparks.SpreadAngle = Art.of("FxSpark.png"), 60, NumberSequence.new(0.45, 0.05), NumberRange.new(0.2, 0.45), NumberRange.new(5, 11), Vector2.new(180, 180)
		sparks.Color, sparks.LightEmission, sparks.Parent = ColorSequence.new(AMBER), 1, fuse
		Sfx.at(fuse.Position, "FuseHiss", 0.8, 80)
		task.wait(math.max(0, fires - workspace:GetServerTimeNow()))
		fuse:Destroy()
		for _, item in if thing then thing:GetChildren() else {} do -- it jumps back and settles
			if item:IsA("BasePart") and item.Transparency < 1 then
				local home = item.CFrame
				item.CFrame = part.CFrame * CFrame.new(0, 0, -0.9) * part.CFrame:ToObjectSpace(home)
				TweenService:Create(item, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = home }):Play()
			end
		end
	end)
end

-- Its arm is a loose piece, so it can swing.
local REST, UP = math.rad(-28), math.rad(62)
function gadgets.Catapult(part)
	ready(part, AMBER, 12)
	local big = part.Parent ~= nil and (part.Parent :: Instance).Name == "BigCatapult" or part.Name == "BigCatapult" -- the one of the castle, twice as large
	local arm = Props.make(if big then "BigCatapultArm" else "CatapultArm", 1, Color3.fromHex("A66B3D"))
	local ground = part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0)
	local axle = if big then CFrame.new(0, 6.5, -1.5) else CFrame.new(0, 4.4, 0.4)
	local function set(turn: number)
		Props.put(arm, ground * axle * CFrame.Angles(turn, 0, 0))
	end
	set(REST)
	part.Destroying:Once(function()
		Props.drop(arm)
	end)
	part:GetAttributeChangedSignal("Fires"):Connect(function()
		local fires = part:GetAttribute("Fires") :: number
		task.wait(math.max(0, fires - workspace:GetServerTimeNow() - 0.12))
		Sfx.at(part.Position, "CatapultThrow", 1, 130)
		local t = 0
		while t < 1.6 and part.Parent do
			t += task.wait()
			set(if t < 0.14 then REST + (UP - REST) * (t / 0.14) ^ 2 elseif t < 0.5 then UP + math.sin((t - 0.14) * 30) * 0.1 * (0.5 - t) / 0.36 else UP + (REST - UP) * math.clamp((t - 0.5) / 1, 0, 1))
		end
		if part.Parent then
			set(REST)
		end
	end)
end

function gadgets.Surf(part)
	local light = Props.lamp(part, SEA, 14, 0.4)
	local function look() -- brighter while boards are worth taking
		if part.Parent and map then
			light.Brightness = if map:GetAttribute("TideAt") then 2 else 0.4
		end
	end
	look()
	local change = map and map:GetAttributeChangedSignal("TideAt"):Connect(look)
	part.Destroying:Once(function()
		if change then
			change:Disconnect()
		end
	end)
end

-- A grave that trades: its candle burns mint until somebody has traded here.
local GOOD, BAD = Color3.fromHex("FFD45C"), Color3.fromHex("8C8AA0")
function gadgets.Trade(part)
	local candle, modelled = Props.plain(Vector3.new(0.7, 1.1, 0.7), Color3.fromHex("E8F5E4"), Enum.PartType.Block), false
	for _, item in if part.Parent then part.Parent:GetDescendants() else {} do
		modelled = modelled or item:GetAttribute("Surface") == "Glow_mint"
	end
	candle.CFrame, candle.Transparency = part.CFrame * CFrame.new(2.6, part.Size.Y / 2 + 0.55, 0), if modelled then 1 else 0
	local tip = Instance.new("Attachment")
	tip.Position, tip.Parent = Vector3.new(0, 0.8, 0), candle
	local flame = Props.flames(tip, 1.1, if calm() then 2 else 4, nil, MINT)
	ready(part, MINT, 14, function(on)
		flame.Enabled = on
	end)
	part:GetAttributeChangedSignal("Trade"):Connect(function()
		local due = part:GetAttribute("Trade") :: number?
		if due then
			Sfx.at(part.Position, "GraveThinks", 0.9, 70)
			flame.Enabled = true -- it flares up while it thinks
			flame.Rate *= 2
			local shine = Props.lamp(candle, MINT, 20, 2.4)
			Debris:AddItem(shine, math.max(0.1, due - workspace:GetServerTimeNow()))
		end
	end)
	part:GetAttributeChangedSignal("Traded"):Connect(function()
		local outcome = part:GetAttribute("Traded")
		flame.Enabled = false
		Props.burst(part.Position + Vector3.yAxis * 2.4, if outcome == "Up" or outcome == "Same" then GOOD else BAD, if calm() then 5 else 12, 4)
		Sfx.at(part.Position, "GraveBell", 1, 260, if outcome == "Up" or outcome == "Same" then 1.1 else 0.85)
	end)
	part.Destroying:Once(function()
		candle:Destroy()
	end)
end

local function gadget(part: Instance)
	local kind = part:GetAttribute("Gadget")
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) and type(kind) == "string" and gadgets[kind] then
		gadgets[kind](part)
	end
end

-- Torches and fire baskets: real flames instead of the glowing lump they were modelled with.
local FIRES = { IronBrazier = 3.4, WallTorch = 1.9, TikiTorch = 2.4, FireBasket = 3.4, TikiFlame = 2.6 } :: { [string]: number }
local function burn(part: Instance)
	local size = FIRES[part.Name]
	if size and part:IsA("BasePart") and part:IsDescendantOf(workspace) then
		part.Transparency = 1
		if part:GetAttribute("Surface") == "Glow_warm" then
			local bowl = Instance.new("Attachment") -- one point, so no flame hangs below the bowl
			bowl.Position, bowl.Parent = Vector3.new(0, size * 0.36, 0), part
			local flame = Props.flames(bowl, size, if calm() then 1.2 else 2, NumberRange.new(1.6, 2.2)) -- long lives, so the film is seen to move
			flame.LockedToPart, flame.Speed = true, NumberRange.new(0.1)
		end
	end
end

-- The whale of the museum: its ropes groan, then it falls. When it lands, SmashController has it.
type Whale = { starts: number, drop: number, parts: { BasePart }, frames: { CFrame }, fell: boolean, bounce: boolean }
local whales: { [Instance]: Whale } = {}
local GROAN, PULL = 0.8, 65
local function whale(home: Instance)
	local function falls()
		local starts, list, frames = home:GetAttribute("Falls") :: number?, {}, {}
		if not starts or whales[home] then
			return
		end
		for _, part in home:GetChildren() do
			if part:IsA("BasePart") then
				table.insert(list, part)
				table.insert(frames, part.CFrame)
			end
		end
		if list[1] then
			whales[home] = { starts = starts, drop = (home:GetAttribute("Drop") or 26) :: number, parts = list, frames = frames, fell = false, bounce = home:GetAttribute("Bounce") == true }
			Sfx.at(frames[1].Position, "CeilingCreak", 1, 160)
		end
	end
	home:GetAttributeChangedSignal("Falls"):Connect(falls)
	falls()
end
local function drops(t: number)
	for home, one in whales do
		local since = t - one.starts - GROAN
		if since > (if one.bounce then 3.4 else 1.4) or not home.Parent or not one.parts[1].Parent then
			whales[home] = nil
			continue
		end
		local down = if since > 0 then math.min(one.drop, PULL / 2 * since * since) else 0
		local hit = math.sqrt(2 * one.drop / PULL) -- when it first touches the ground
		if one.bounce and since > hit then -- smaller and smaller hops, then it rests
			local left = since - hit
			down = one.drop - math.abs(math.sin(left * 5)) * math.max(0, 7 - left * 4)
		end
		local tilt = if one.bounce then 0 elseif since > 0 then math.min(since, 0.9) * 0.16 elseif calm() then 0 else math.sin(t * 22) * 0.012
		local middle = one.frames[1]
		local move = CFrame.new(0, -down, 0) * middle * CFrame.Angles(tilt, 0, tilt * 0.5) * middle:Inverse()
		for i, part in one.parts do
			part.CFrame = move * one.frames[i]
		end
		if down >= one.drop and not one.fell then
			one.fell = true
			local ground = Vector3.new(middle.X, floorY(), middle.Z)
			Sfx.at(ground, "DinosaurCrash", 1, 260, 0.8)
			for i = 1, 6 do
				local turn = i * math.pi / 3
				Props.puffs(ground + Vector3.new(math.cos(turn) * 9, 1, math.sin(turn) * 9), 4, 2)
			end
		end
	end
end

-- The portraits of the mansion's hall: while the server says where the loot is, their eyes slide that way.
local eyes: { [BasePart]: CFrame } = {}
local function watching(part: Instance)
	if part:IsA("BasePart") and not eyes[part] then
		eyes[part] = part.CFrame
	end
end
local function glance(dt: number)
	for part, home in eyes do
		if not part:IsDescendantOf(workspace) then
			eyes[part] = nil
			continue
		end
		local at, goal = part:GetAttribute("LookAt") :: Vector3?, home.Position
		if at then -- across the picture only, never out of it or into it. The picture's face is flat in X or Z.
			local way = (at - home.Position).Unit * 0.45
			local flat = math.abs(home.LookVector.X) > math.abs(home.LookVector.Z)
			goal += Vector3.new(if flat then 0 else way.X, way.Y, if flat then way.Z else 0)
		end
		part.CFrame = part.CFrame:Lerp(home.Rotation + goal, if calm() then 1 else math.min(1, dt * 4))
	end
end

-- The raised gate of the castle shivers and groans before it comes down by itself.
local function creak(new: Instance)
	local falls, raised = new:GetAttribute("GateFalls") :: number?, new:FindFirstChild("GateRaised")
	if not falls or not raised then
		return
	end
	local bars: { [BasePart]: CFrame } = {}
	local where: Vector3?
	for _, item in raised:GetDescendants() do
		if item:IsA("BasePart") then
			bars[item], where = item.CFrame, where or item.Position
		end
	end
	if where then
		Sfx.at(where, "CeilingCreak", 1, 150)
	end
	while new == map and new:GetAttribute("GateFalls") == falls and workspace:GetServerTimeNow() < falls do
		local t = workspace:GetServerTimeNow()
		local down = 1.2 * math.clamp(1 - (falls - t) / 3, 0, 1) -- the spikes already come lower
		for part, home in bars do
			part.CFrame = home + Vector3.new(0, math.sin(t * 34) * 0.08 - down, 0)
		end
		task.wait()
	end
	for part, home in bars do
		if part.Parent then
			part.CFrame = home
		end
	end
end

local function enter(new: Instance)
	if new.Name == "ContractMap" and new ~= map then
		drain()
		map = new
		for _, item in new:GetChildren() do
			stretch(item)
			throw(item)
			dust(item)
		end
		new.ChildAdded:Connect(function(item)
			stretch(item)
			throw(item)
			dust(item)
		end)
		new.ChildRemoved:Connect(cut)
		new:GetAttributeChangedSignal("GateFalls"):Connect(function()
			creak(new)
		end)
	end
end

function SightsController.Start()
	CollectionService:GetInstanceAddedSignal("ShopGlow"):Connect(burn)
	for _, part in CollectionService:GetTagged("ShopGlow") do
		burn(part)
	end
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			map = nil
			for mark in table.clone(beams) do
				cut(mark)
			end
			for _, shot in shots do
				if shot.ring then
					shot.ring:Destroy()
				end
			end
			table.clear(shots)
			drain()
			unhang()
			lake = nil
		end
	end)
	CollectionService:GetInstanceAddedSignal("PortraitEyes"):Connect(watching)
	for _, item in CollectionService:GetTagged("PortraitEyes") do
		watching(item)
	end
	CollectionService:GetInstanceAddedSignal("HangingWhale"):Connect(whale)
	for _, item in CollectionService:GetTagged("HangingWhale") do
		whale(item)
	end
	CollectionService:GetInstanceAddedSignal("PlaceGadget"):Connect(gadget)
	for _, item in CollectionService:GetTagged("PlaceGadget") do
		task.spawn(gadget, item)
	end
	Players.PlayerRemoving:Connect(function(who)
		local mine, flight = boards[who], flights[who]
		if mine then
			Props.drop(mine.board)
			mine.spray:Destroy()
		end
		if flight then
			flight.ring:Destroy()
		end
		boards[who], flights[who], splashAt[who] = nil, nil, nil
	end)
	RunService.Stepped:Connect(pose)
	RunService:BindToRenderStep("CannonFlight", Enum.RenderPriority.Camera.Value - 5, function() -- whoever flies is there before the camera looks at them
		fly(workspace:GetServerTimeNow())
	end)
	RunService.PreRender:Connect(function(dt)
		local t = workspace:GetServerTimeNow()
		tide(t)
		surf(t, dt)
		glance(dt)
		guard(t)
		sail(t)
		hearken(t, dt)
		drops(t)
	end)
end

return SightsController
