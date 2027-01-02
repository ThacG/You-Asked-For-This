--!strict
-- Draws creatures. The server only moves an invisible body, this file puts the animal on it, moves its legs and plays its voice.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Run = ReplicatedStorage:WaitForChild("Run")
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local CreatureArt = require(Run:WaitForChild("CreatureArt"))

local LootArt = require(Run:WaitForChild("LootArt"))
local DepthPieces = require(Run:WaitForChild("DepthPieces"))

local Doubles = require(script.Parent.Parent:WaitForChild("Doubles"))
local Songs = require(script.Parent.Parent:WaitForChild("Songs"))
local Flop = require(script.Parent.Parent:WaitForChild("Flop"))
local Fx = require(script.Parent.Parent:WaitForChild("Fx"))
local GearFx = require(script.Parent.Parent:WaitForChild("GearFx"))
local HandsController = require(script.Parent:WaitForChild("HandsController"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Rigs = require(script.Parent.Parent:WaitForChild("Rigs"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))
local SnowCover = require(script.Parent.Parent:WaitForChild("SnowCover"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Still = require(script.Parent.Parent:WaitForChild("Still"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))

local CreatureController = {}

type Piece = { part: BasePart, joint: string, offset: CFrame, size: Vector3 }
type Pose = { [string]: number } -- angles in radians, distances in studs
type Reach = { low: Vector3, size: Vector3, trunk: number, turn: CFrame }
type Animal = { climb: boolean?, gold: { [BasePart]: Color3 }?, trace: Model?, over: number?, dim: boolean?, wide: number?,
	scale: number, rage: boolean, model: Model, body: BasePart, kind: string, art: any, shimmer: number?, warning: BasePart?, torch: Torch?, stars: Fx.Stars?, steps: number, breath: number, pieces: { Piece }, at: CFrame, phase: number, clock: number, pose: Pose, since: number, mode: string, say: number, feather: Vector3, voice: AudioEmitter,
	seed: number, near: number, freeze: number, heldAt: number, rig: Rigs.Rig?, tall: number, first: number, fade: number, -- for the rigs
	run: AudioPlayer?, -- a long sound that stops when it stops
	haul: BasePart?, hauls: string?, -- what it stole
	flock: { CFrame }, -- where they are right now
	crows: { { Piece } }?, -- the birds of a scarecrow
	net: Model?, -- hangs over it after a good shot
	still: boolean?,
	fell: number?, shape: Flop.Shape?, -- how far it has gone over after it tripped
	off: Vector3?, -- how far from its body it is still drawn
	ink: Highlight?, -- as a cut-out of paper, see GearFx.Shown
	reach: Reach?, -- how much room it takes in your own arms
}
local animals: { [Model]: Animal } = {}
local art: Folder
local random = Random.new()

local function dress(kind: string, scale: number): ({ Piece }, any)
	local look = CreatureArt.Kinds[kind]
	local pieces: { Piece } = {}
	for _, joint in look.order do
		for _, item in CreatureArt.pieces(kind, joint) do
			local part = item.part
			part.Size *= scale
			part.Name, part.Parent = joint, art
			table.insert(pieces, { part = part, joint = joint, offset = item.at, size = part.Size })
		end
	end
	return pieces, look
end

-- Is there a model of it lying there in pieces?
local function broken(animal: any): boolean
	return animal.kind == "Gingerbread" and animal.pieces[#animal.pieces].joint == "Pieces"
end

-- The torch on its helmet shows where it looks. Warm while it searches, red once it is after somebody.
local WARM, ANGRY = Color3.fromHex("FFE2A0"), Color3.fromHex("FF3B2A")
local ATTACKS = { Notice = true, Chase = true, Snap = true, Windup = true, Charge = true, Miss = true, Rest = true, Won = true } :: { [string]: boolean }
type Torch = { lens: BasePart, eyes: BasePart?, light: SpotLight, cone: Beam, spill: PointLight }
local function torch(pieces: { Piece }, lamp: any): Torch?
	local lens: BasePart?, eyes: BasePart? = nil, nil
	for _, piece in pieces do
		local surface = piece.part:GetAttribute("Surface")
		if surface == "Glow_torch" then
			lens = piece.part
		elseif surface == "Glow_warm" then
			eyes = piece.part
		end
	end
	if not lens then
		return nil
	end
	local light = Instance.new("SpotLight")
	light.Face, light.Range, light.Angle, light.Brightness = Enum.NormalId.Back, if lamp then lamp.range else 58, if lamp then lamp.angle else 46, 5
	light.Shadows, light.Parent = Obey.look().lamps == "All" and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch, lens
	local from, to = Instance.new("Attachment"), Instance.new("Attachment")
	from.Position, to.Position = Vector3.new(0, 0, 0.1), Vector3.new(0, -3, 24)
	from.Parent, to.Parent = lens, lens
	local cone = Instance.new("Beam") -- the light you see in the air
	cone.Attachment0, cone.Attachment1, cone.Width0, cone.Width1, cone.FaceCamera, cone.Segments = from, to, 0.9, 13, true, 1
	cone.Texture, cone.TextureMode = Art.of("FxCone.png"), Enum.TextureMode.Stretch
	cone.LightEmission, cone.LightInfluence, cone.Brightness, cone.Transparency = 1, 0, 1.6, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.35, 0.72), NumberSequenceKeypoint.new(1, 1) })
	cone.Parent = lens
	local spill = Instance.new("PointLight") -- what falls back on its own face, or nobody would see it in the dark
	spill.Range, spill.Brightness, spill.Color, spill.Shadows, spill.Parent = 15, 1.1, Color3.fromHex("FFB08A"), false, lens
	return { lens = lens, eyes = eyes, light = light, cone = cone, spill = spill }
end

local function shine(lamp: Torch, mode: string, clock: number, dt: number, rage: boolean, leaves: boolean)
	local dizzy = mode == "Stunned" and math.noise(clock * 9, 3) > -0.1
	local goal = if ATTACKS[mode] or rage then ANGRY elseif mode == "Scan" and clock % 0.24 < 0.12 then ANGRY else WARM -- not sure yet
	local color = lamp.light.Color:Lerp(goal, 1 - math.exp(-12 * dt))
	local film = Players.LocalPlayer:GetAttribute("GearFilm") == true or leaves -- the film of an ability has its own light, and whoever is let go hands in its torch
	lamp.light.Color, lamp.light.Brightness, lamp.cone.Enabled = color, if dizzy or film then 0 else 5, not dizzy and not film
	lamp.spill.Enabled = not film
	lamp.cone.Color, lamp.lens.Color = ColorSequence.new(color), if dizzy then Color3.fromHex("3A342A") else color
	if lamp.eyes then
		lamp.eyes.Color = color
	end
end

-- Feathers, or whatever else falls off: a trail to follow after a chase. They fall, lie there for a while and are used again.
local feathers: { BasePart } = {}
local nextFeather = 0
local WHITE = Color3.fromHex("FFFDF6")
local function feather(at: Vector3, ground: number, color: Color3?)
	nextFeather = nextFeather % 40 + 1
	local part = feathers[nextFeather]
	if not part then
		local new = Instance.new("Part")
		new.Name, new.Size, new.Color, new.Material = "Feather", Vector3.new(0.34, 0.06, 1), WHITE, Enum.Material.SmoothPlastic
		new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = true, false, false, false, false
		part = new
		feathers[nextFeather] = new
	end
	part.Transparency, part.Color = 0, color or WHITE
	part.Size = if color then Vector3.new(0.5, 0.1, 0.5) else Vector3.new(0.34, 0.06, 1) -- crumbs, notes, lettuce
	part.CFrame = CFrame.new(at) * CFrame.Angles(math.random(), math.random() * 6, 1)
	part.Parent = art
	local rest = Vector3.new(at.X + math.random(-12, 12) / 10, ground + 0.05 + math.random() * 0.05, at.Z + math.random(-12, 12) / 10)
	TweenService:Create(part, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = CFrame.new(rest) * CFrame.Angles(0, math.random() * 6, 0) }):Play()
	TweenService:Create(part, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 26), { Transparency = 1 }):Play()
end

-- The sound in words, for whoever cannot hear it well: who, what and from which side.
local heard: { [string]: string } = { Step = "footsteps", Breath = "breathing", Run = "moving", Snore = "snoring", Roar = "roar" }
local words: TextLabel?
local saidAt = 0
local QUIET = { Step = true, Breath = true, Run = true, Snore = true } :: { [string]: boolean } -- what comes from the feet or the chest and moves no mouth
local function caption(animal: Animal, kind: string, far: number, echo: boolean?)
	local me, now = Players.LocalPlayer, os.clock()
	if echo or not Settings.of(me, "Captions") or now - saidAt < (if QUIET[kind] then 2.5 else 0.6) then
		return
	end
	local camera = workspace.CurrentCamera
	local way = camera.CFrame:PointToObjectSpace(animal.body.Position)
	if way.Magnitude > far then
		return
	end
	saidAt = now
	local label = words
	if not label then
		local gui = Kit.gui("RunCaptions", 3)
		label = Ui.make("TextLabel", { Name = "Caption", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.74, 0), Size = UDim2.fromOffset(340, 30), BackgroundTransparency = 1, TextColor3 = Kit.WHITE, FontFace = Kit.PLAIN, TextSize = 17 * Ui.text() }, gui) :: TextLabel
		Sticker.loud(label :: TextLabel)
		words = label
	end
	local side = if math.abs(way.X) < -way.Z then "ahead" elseif math.abs(way.X) < way.Z then "behind you" elseif way.X > 0 then "to the right" else "to the left"
	local who = tostring(animal.body.Parent and animal.body.Parent.Name or "Something")
	local shown = label :: TextLabel
	shown.Text, shown.Visible = `[{who}: {heard[kind] or string.lower(kind)}, {side}]`, true
	shown.TextSize = 17 * Ui.text()
	task.delay(2.2, function()
		if saidAt == now then
			shown.Visible = false
		end
	end)
end

local function speak(animal: Animal, kind: string, soft: number?, echo: boolean?): AudioPlayer?
	local sound = animal.art.sounds[kind]
	if not QUIET[kind] then
		animal.say = animal.clock
	end
	if not sound then
		return nil
	end
	animal.voice:SetDistanceAttenuation({ [0] = 1, [sound[3] * 0.2] = 0.75, [sound[3]] = 0 })
	local player = Instance.new("AudioPlayer")
	local take = sound[4] and math.random(sound[4]) or 1 -- some have several files: Name, Name2, or Name1, Name2
	caption(animal, kind, sound[3], echo)
	player.Volume, player.PlaybackSpeed = sound[2] * (soft or 1) * Settings.of(Players.LocalPlayer, "Creatures") / 100 * Sfx.heard(), (0.94 + math.random() * 0.14) * (if sound[5] then 1 else animal.art.pitch or 1) / math.sqrt(animal.scale) -- small ones have small voices
	Art.hear(player, if take > 1 then `{string.gsub(sound[1], "1$", "")}{take}` else sound[1])
	local wire = Instance.new("Wire")
	wire.SourceInstance, wire.TargetInstance, wire.Parent = player, animal.voice, player
	player.Parent = animal.voice
	player.Ended:Once(function()
		player:Destroy()
	end)
	player:Play()
	local map = animal.model.Parent
	if map and map:GetAttribute("Echoes") == true and kind ~= "Breath" and kind ~= "Run" and not echo then
		task.delay(0.32, function()
			if animal.body.Parent then
				speak(animal, kind, (soft or 1) * 0.45, true)
			end
		end)
	end
	return player
end

-- A scarecrow's crows. In the air they circle over it, which says that it can move. On its arms and hat they say that it cannot.
local PERCHES = { Vector3.new(2.1, 5.5, 0), Vector3.new(-2.3, 5.5, 0), Vector3.new(0, 7.2, 0) }
local function birds(animal: Animal, feet: CFrame, scale: number, dt: number)
	local mine = animal.crows
	if not mine then
		mine = {}
		for i = 1, #PERCHES do
			mine[i] = dress("Crow", 1)
		end
		animal.crows = mine
	end
	local up = animal.model:GetAttribute("Crows") == true
	for i, perch in PERCHES do
		local turn = animal.clock * (2.4 + i * 0.3) + i * 2.1
		local goal = if up
			then CFrame.new((feet * CFrame.new(math.cos(turn) * 3.4 * scale, (9 + i * 0.7 + math.sin(turn * 2) * 0.4) * scale, math.sin(turn) * 3.4 * scale)).Position) * CFrame.Angles(0, -turn + math.pi, 0)
			else feet * CFrame.new(perch * scale)
		local was = animal.flock[i] or goal
		local at = if (was.Position - goal.Position).Magnitude > 30 then goal else was:Lerp(goal, 1 - math.exp(-(if up then 7 else 4) * dt))
		animal.flock[i] = at
		local beat = if up then math.sin(animal.clock * 18 + i) * 0.75 + 0.15 else -1.25 -- folded down along the body while it sits
		local placed = CreatureArt.solve("Crow", { WingL = CFrame.Angles(0, 0, beat), WingR = CFrame.Angles(0, 0, -beat) })
		for _, piece in mine[i] do
			piece.part.CFrame = at * CFrame.new(0, -0.29, 0) * CFrame.Angles(0, math.pi, 0) * placed[piece.joint] * piece.offset
		end
	end
end

local function add(model: Model)
	local body = model:WaitForChild("Body", 10) :: BasePart?
	if not body or not model.Parent or animals[model] then
		return
	end
	local kind = model:GetAttribute("Creature") :: string
	if kind == "Tornado" then -- StormController draws it
		return
	end
	local scale = model:GetAttribute("Scale") or 1
	local pieces, look = dress(kind, scale)
	local voice = Instance.new("AudioEmitter")
	voice.Parent = body
	local animal: Animal = {
		flock = {}, scale = scale, rage = model:GetAttribute("Rage") == true, model = model, body = body, kind = kind, art = look, shimmer = nil, warning = nil, torch = torch(pieces, look.lamp), stars = nil, steps = 0, breath = 0, pieces = pieces, at = body.CFrame, phase = 0, clock = 0, since = 0, mode = "", say = -9, feather = body.Position, voice = voice,
		pose = {}, seed = random:NextNumber(0, 60), near = 999, freeze = 0, heldAt = 0, rig = if look.rig then Rigs.All[look.rig] else nil, tall = if model:GetAttribute("Build") then 0 else 1, first = scale, fade = 0,
	}
	animals[model] = animal
	if kind == "Brainrot" then
		Songs.Watch(model, body)
	end
	if look.glow then -- or nobody would see it in the dark
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex(look.glow), 13, 0.7, false, body
	end
	local function stage() -- the map is a chest from now on
		local new = model:GetAttribute("Stage")
		if type(new) == "string" and CreatureArt.Kinds[new] and animal.kind ~= new and animals[model] == animal then
			for _, piece in animal.pieces do
				piece.part:Destroy()
			end
			animal.kind = new
			animal.pieces, animal.art = dress(new, scale)
		end
	end
	model:GetAttributeChangedSignal("Stage"):Connect(stage)
	stage()
	model:GetAttributeChangedSignal("Say"):Connect(function()
		local said = (model:GetAttribute("Say") :: string):match("^%a+") :: string
		speak(animal, said)
		if (kind == "Chicken" or look.trail) and (said == "Startle" or said == "Gasp" or said == "Caught") then
			if look.moves ~= "Thing" then
				Fx.Feathers(body.Position + Vector3.yAxis, if said == "Caught" then 26 else 14)
			end
			for _ = 1, 6 do
				feather(body.Position + Vector3.new(math.random(-10, 10) / 10, 1.5, math.random(-10, 10) / 10), body.Position.Y - 1.5, look.trail and Color3.fromHex(look.trail))
			end
		end
	end)
end

local function remove(model: Model)
	Doubles.Remove(model)
	Songs.Remove(model)
	local animal = animals[model]
	if animal then
		animals[model] = nil
		if animal.haul then
			animal.haul:Destroy()
		end
		if animal.net then
			animal.net:Destroy()
		end
		for _, bird in animal.crows or {} do
			for _, piece in bird do
				piece.part:Destroy()
			end
		end
		for _, piece in animal.pieces do
			piece.part:Destroy()
		end
		if animal.trace then
			animal.trace:Destroy()
		end
		if animal.ink then
			(animal.ink.Parent :: Instance):Destroy()
		end
		if animal.warning then
			animal.warning:Destroy()
		end
		if animal.stars then
			animal.stars.done()
		end
		if not animal.model:GetAttribute("Hunter") and not animal.model:GetAttribute("Fake") then
			for _, part in feathers do
				part.Parent = nil
			end
		end
	end
end

-- The net out of a cabinet lies over the head of whoever it caught, as wide as they are at that moment.
local function catch(animal: Animal, feet: CFrame)
	local now = ((animal.model:GetAttribute("Netted") or 0) :: number) > workspace:GetServerTimeNow() and not animal.dim
	if now and not animal.net then
		local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, piece in animal.pieces do
			local at, half = feet:ToObjectSpace(piece.part.CFrame), piece.part.Size / 2
			local reach = Vector3.zero -- of a turned box along each axis
			for _, side in { at.RightVector * half.X, at.UpVector * half.Y, at.LookVector * half.Z } do
				reach += side:Abs()
			end
			low, high = low:Min(at.Position - reach), high:Max(at.Position + reach)
		end
		local size, middle = high - low, (high + low) / 2
		local wide = math.max(size.X, size.Z, 2) * 1.05
		local tall = math.min(size.Y * 0.45, wide * 0.26) -- or its rope gets as thick as a barrel
		local net, cast = Instance.new("Model"), DepthPieces.make("ToolNetCast", Vector3.new(wide, tall, wide), Color3.fromHex("65F5BE"))
		net:SetAttribute("At", Vector3.new(middle.X, high.Y - math.max(tall * 0.47, size.Y * 0.17), middle.Z))
		cast.Parent, net.PrimaryPart = net, cast
		net.Name, net.Parent, animal.net = "Net", art, net
	elseif not now and animal.net then
		animal.net:Destroy()
		animal.net = nil
	end
	if animal.net then -- it fights it
		animal.net:PivotTo(feet * CFrame.new(animal.net:GetAttribute("At") :: Vector3) * CFrame.Angles(math.sin(animal.clock * 9) * 0.05, 0, math.cos(animal.clock * 11) * 0.06))
	end
end

-- What each animal looks like in each mood, and how that turns its joints.
local poses: { [string]: (Animal, number) -> Pose } = {}
local turns: { [string]: (Animal, Pose) -> { [string]: CFrame } } = {}

function poses.Chicken(animal: Animal, speed: number): Pose
	local mode, t, s, sin = animal.mode, animal.clock, animal.clock - animal.since, math.sin
	local step = animal.phase
	local talk = math.max(0, 1 - (t - animal.say) / 0.45)
	local pose: Pose = { lift = 0, lean = 0, roll = 0, head = 0, tilt = 0, jaw = talk * (0.45 + 0.25 * sin(t * 30)), wings = 0, flap = 0, stride = 0, slide = 0, lids = if t % 3.4 < 0.14 then 0.9 else 0 }
	if speed > 1 then
		pose.stride = math.clamp(0.35 + speed / 28, 0, 1.05)
		pose.lift = math.abs(sin(step)) * (0.06 + speed * 0.012)
		pose.roll = sin(step) * 0.11
		pose.head = -sin(step * 2) * 0.12
	end
	if mode == "Startle" then
		pose.lift, pose.wings, pose.flap, pose.jaw, pose.head = math.max(0, sin(math.min(s / 0.3, 1) * math.pi)) * 1.3, 1.5, 0.3, 0.7, -0.25
	elseif mode == "Run" then
		pose.lean, pose.wings, pose.flap, pose.head = 0.3, 1.25, 0.55, -0.25
		pose.jaw = math.max(pose.jaw, 0.25)
		if animal.art.slides then
			pose.slide, pose.stride = 1, 0
		end
	elseif mode == "Eat" then
		local peck = math.max(0, sin(t * 7)) * (if sin(t * 1.3) > -0.4 then 1 else 0)
		pose.lean, pose.head, pose.jaw = 0.5 + peck * 0.25, 0.5 + peck * 0.55, math.max(pose.jaw, (1 - peck) * 0.2)
	elseif mode == "Watch" or mode == "Visit" then
		pose.head, pose.tilt = pose.head - 0.12, if sin(t * 1.1) > 0 then 0.3 else -0.25
	elseif mode == "Hide" then
		pose.lift, pose.lean, pose.head, pose.wings, pose.roll = -0.62, 0.12, 0.35, 0.25, sin(t * 38) * 0.012
	elseif mode == "Tired" then
		pose.lift, pose.lean, pose.head, pose.wings = -0.7 + sin(t * 9) * 0.05, 0.35 + sin(t * 9) * 0.06, 0.35, 0.55
		pose.jaw = 0.35 + 0.2 * sin(t * 9)
	elseif mode == "Carried" then
		pose.wings, pose.flap, pose.roll, pose.stride = 1.1, if sin(t * 0.9) > -0.3 then 0.5 else 0.1, sin(t * 5) * 0.1, 0.55
		pose.head = sin(t * 3) * 0.15
	else
		pose.tilt = if sin(t * 0.7) > 0.6 then 0.25 else 0
	end
	if mode == "Startle" or mode == "Run" or mode == "Carried" then
		pose.lids = -1.35 -- wide awake
	elseif mode == "Tired" or mode == "Eat" then
		pose.lids = 0.4
	end
	return pose
end

function turns.Chicken(animal: Animal, pose: Pose): { [string]: CFrame }
	local swing = math.sin(animal.phase) * pose.stride
	local beat = pose.wings + math.sin(animal.clock * 34) * pose.flap
	local flight = math.max(0, pose.lift - 0.35) -- in a jump the feet leave the ground too
	if animal.art.slides and pose.slide and pose.slide > 0.02 then -- on its belly, wings back, feet in the air
		local on, wag = pose.slide, math.sin(animal.clock * 11) * 0.06
		local foot = CFrame.new(0, 0.35 * on, -1.5 * on) * CFrame.Angles(1.5 * on, 0, 0)
		return {
			Body = CFrame.new(0, pose.lift - 0.62 * on, 0.2 * on) * CFrame.Angles(pose.lean + 1.12 * on, 0, wag), Head = CFrame.Angles(pose.head - 0.95 * on, 0, 0), Jaw = CFrame.Angles(pose.jaw, 0, 0),
			Lids = CFrame.Angles(pose.lids - (animal.art.awake or 0), 0, 0), WingL = CFrame.Angles(0.5 * on, 0, 0.5 + wag * 3), WingR = CFrame.Angles(0.5 * on, 0, -0.5 + wag * 3), LegL = foot, LegR = foot,
		}
	end
	return {
		Body = CFrame.new(0, pose.lift, 0) * CFrame.Angles(pose.lean, 0, pose.roll),
		Head = CFrame.Angles(pose.head, 0, pose.tilt),
		Jaw = CFrame.Angles(pose.jaw, 0, 0),
		Lids = CFrame.Angles(pose.lids - (animal.art.awake or 0), 0, 0),
		WingL = CFrame.Angles(0, 0, beat),
		WingR = CFrame.Angles(0, 0, -beat),
		LegL = CFrame.new(0, flight + math.max(0, math.cos(animal.phase)) * 0.35 * pose.stride, 0) * CFrame.Angles(-swing, 0, 0),
		LegR = CFrame.new(0, flight + math.max(0, -math.cos(animal.phase)) * 0.35 * pose.stride, 0) * CFrame.Angles(swing, 0, 0),
	}
end

function poses.Cat(animal: Animal, speed: number): Pose
	local mode, t, s, sin = animal.mode, animal.clock, animal.clock - animal.since, math.sin
	local step = animal.phase
	local pose: Pose = { lift = sin(t * 2) * 0.015, lean = 0, roll = 0, turn = 0, head = 0, look = 0, tilt = 0, lids = if t % 4.2 < 0.16 then 0.5 else 0, tail = 0, sway = sin(t * 1.4) * 0.22, curl = sin(t * 1.4 - 1) * 0.3, walk = 0, bound = 0, tuck = 0, paw = 0, limp = 0, arch = 0 }
	if speed > 1 then
		pose.walk = math.clamp(0.3 + speed / 26, 0, 0.62)
		pose.lift, pose.roll, pose.head = math.abs(sin(step)) * 0.07, sin(step) * 0.05, sin(step * 2) * 0.04
	end
	if animal.art.wag then
		pose.sway, pose.tail = sin(t * 13) * 0.5, 0.1
	end
	pose.shell = 0
	if animal.art.hop and speed > 1 then
		pose.walk, pose.bound, pose.lift, pose.lean = 0, 0.6, math.max(0, sin(step)) * (0.25 + speed * 0.02), math.cos(step) * 0.12
	end
	if mode == "Startle" then -- the classic: straight up, back arched, tail like a brush
		pose.lift, pose.arch, pose.lids, pose.tail, pose.head = math.max(0, sin(math.min(s / 0.32, 1) * math.pi)) * 1.6 + 0.1, 1, -0.7, 0.5, -0.2
	elseif mode == "Run" then -- both pairs of legs reach out and gather again
		pose.walk, pose.bound, pose.lids, pose.head, pose.tail, pose.sway = 0, 1, -0.7, -0.1, -0.95, 0
		pose.lift, pose.lean = 0.1 + math.max(0, sin(step)) * 0.5, math.cos(step) * 0.16
	elseif mode == "Loaf" then -- a loaf of bread with a face
		pose.lift, pose.tuck, pose.lids, pose.head, pose.tilt = -0.72 + sin(t * 1.5) * 0.03, 1, 0.42, 0.1 + sin(t * 1.5) * 0.02, 0.06
		pose.tail, pose.sway, pose.curl = -1.25, 0.6, if sin(t * 0.8) > 0.7 then sin(t * 7) * 0.25 else 0.7
	elseif mode == "Visit" and speed < 1 then -- it leans against your legs
		pose.turn, pose.roll, pose.lids, pose.tilt, pose.tail = sin(t * 1.6) * 0.5, sin(t * 1.6) * 0.12, 0.4, sin(t * 1.6) * 0.25, 0.15
	elseif mode == "Knock" and speed < 1 then
		local push = math.clamp((s - 0.25) % 1.4 / 0.5, 0, 1)
		pose.paw, pose.look, pose.lids, pose.head, pose.sway = sin(push * math.pi) * 1.15, sin(t * 2) * 0.12, 0.12, 0.12, sin(t * 6) * 0.35
	elseif mode == "Eat" then
		pose.lean, pose.head, pose.lids = 0.16, 0.42 + sin(t * 8) * 0.07, 0.35
	elseif mode == "Hide" then
		pose.lift, pose.tuck, pose.head, pose.tail, pose.roll, pose.lids = -0.6, 0.85, 0.15, -1.1, sin(t * 38) * 0.01, -0.5
		if animal.art.shell then
			pose.shell = 1
		end
	elseif mode == "Tired" then
		pose.lift, pose.tuck, pose.head, pose.tail, pose.lids = -0.66 + sin(t * 9) * 0.06, 0.8, 0.3 + sin(t * 9) * 0.05, -1.15, 0.45
	elseif mode == "Carried" then -- every cat owner knows this one
		pose.limp, pose.head, pose.lids, pose.tail, pose.roll = 1, 0.3 + sin(t * 1.7) * 0.05, 0.25, -1.7, sin(t * 2.3) * 0.05
		pose.sway, pose.curl = sin(t * 2.3) * 0.2, sin(t * 2.3 - 0.8) * 0.3
	elseif mode == "Watch" then
		pose.tilt, pose.sway = if sin(t * 0.9) > 0 then 0.18 else -0.12, sin(t * 5) * 0.3
	end
	return pose
end

function turns.Cat(animal: Animal, pose: Pose): { [string]: CFrame }
	local step, sin = animal.phase, math.sin
	local reach, gather = sin(step) * pose.bound, sin(step - 0.6) * pose.bound
	-- Turns a leg forward. Tucked in they fold under the body, limp they hang and swing.
	local function leg(side: number, front: boolean, beat: number): CFrame
		local swing = -sin(step + beat) * pose.walk - (if front then reach else -gather) * 0.95
		local limp = pose.limp * (0.12 + sin(animal.clock * 2.3 + beat) * 0.12)
		local lift = math.max(0, math.cos(step + beat)) * 0.32 * pose.walk
		return CFrame.new(0, lift + pose.tuck * 0.5 - pose.limp * 0.35 - pose.arch * 0.1, 0) * CFrame.Angles(swing + limp + pose.tuck * (if front then -1.1 else 0.5) * 0.6 + (if front then -0.18 else 0.18) * pose.arch, 0, side * pose.tuck * -0.12)
	end
	return {
		Body = CFrame.new(0, pose.lift, 0) * CFrame.Angles(pose.lean, pose.turn, pose.roll),
		Head = CFrame.new(0, 0, -1.7 * (pose.shell or 0)) * CFrame.Angles(pose.head - pose.lean * 0.6, pose.look, pose.tilt), -- shell: right in
		Lids = CFrame.Angles(pose.lids - (animal.art.awake or 0), 0, 0),
		Tail = CFrame.Angles(pose.tail, 0, pose.sway),
		TailTip = CFrame.Angles(pose.tail * 0.35, 0, pose.curl),
		PawFL = leg(1, true, 0),
		PawFR = leg(-1, true, math.pi) * CFrame.Angles(-pose.paw, 0, 0),
		PawBL = leg(1, false, math.pi),
		PawBR = leg(-1, false, 0),
	}
end

-- Lunch, phones and money. They have no head, so the whole body nods, and long arms to panic with.
function poses.Thing(animal: Animal, speed: number): Pose
	local pose, mode, t = poses.Chicken(animal, speed), animal.mode, animal.clock
	pose.wheel = if animal.art.rolls and mode == "Run" then 1 else 0
	pose.tall = 1 + math.sin(t * 2.4) * 0.02 + math.abs(math.sin(animal.phase)) * 0.05 * pose.stride
	if mode == "Startle" then
		pose.tall = 1.16
	elseif mode == "Hide" then
		pose.tall, pose.lift = 0.82, -0.35
	elseif mode == "Tired" then
		pose.tall, pose.lift = 0.88 + math.sin(t * 9) * 0.04, -0.35
	end
	return pose
end

function turns.Thing(animal: Animal, pose: Pose): { [string]: CFrame }
	local bend = turns.Chicken(animal, pose)
	local swing, panic = math.sin(animal.phase) * pose.stride, math.clamp(pose.wings, 0, 1.5) * 1.5
	local wave = math.sin(animal.clock * 21) * pose.flap * 0.8
	bend.Body = CFrame.new(0, pose.lift, 0) * CFrame.Angles(pose.lean + pose.head * 0.3, 0, pose.roll + pose.tilt * 0.4)
	bend.Lids = CFrame.Angles(math.min(pose.lids, 0.9) * 0.8 - 1.05, 0, 0) -- modelled half shut
	bend.WingL = CFrame.Angles(swing * 0.8, 0, panic + wave)
	bend.WingR = CFrame.Angles(-swing * 0.8, 0, -panic + wave)
	local hub = animal.art.rolls -- how high its middle is above the body's joint
	if hub and pose.wheel and pose.wheel > 0.02 then -- on its edge, like a wheel
		local on = pose.wheel
		bend.Body = CFrame.new(0, hub - 0.7 * on, 0) * CFrame.Angles(0, math.pi / 2 * on, 0) * CFrame.Angles(0, 0, animal.phase * 0.5 * on) * CFrame.new(0, -hub, 0)
		local up = CFrame.new(0, 1.4 * on, 0)
		bend.LegL, bend.LegR = up, up
	end
	return bend
end

function poses.Dinosaur(animal: Animal, speed: number): Pose
	local mode, t, s, sin = animal.mode, animal.clock, animal.clock - animal.since, math.sin
	local step = animal.phase
	local talk = math.max(0, 1 - (t - animal.say) / 0.6)
	local pose: Pose = { lift = sin(t * 1.7) * 0.05, lean = 0, roll = 0, head = 0, look = 0, tilt = 0, jaw = 0.16 + talk * 0.3, arms = sin(t * 2.1) * 0.06, tail = sin(t * 1.3) * 0.14, stride = 0 }
	if speed > 1 then
		pose.stride = 0.42 + speed * 0.008
		pose.lift = -0.1 + math.abs(math.cos(step)) * (0.1 + speed * 0.008)
		pose.roll, pose.tail = sin(step) * 0.05, sin(step) * 0.2
		pose.head, pose.arms = sin(step * 2) * 0.05, sin(step) * 0.2
	end
	if mode == "Listen" then
		pose.head, pose.look, pose.tilt = -0.12, sin(t * 1.2) * 0.45, sin(t * 1.2) * 0.15
	elseif mode == "Investigate" or mode == "Search" then -- nose to the floor
		pose.lean, pose.head, pose.look, pose.jaw = 0.22, 0.28 + sin(t * 9) * 0.03, sin(t * 2.2) * 0.35, 0.03
	elseif mode == "Stalk" then -- low, long and perfectly still from the neck up
		pose.lift, pose.lean, pose.jaw, pose.arms, pose.tail = -0.55 + pose.lift * 0.3, 0.42, 0, 0.5, pose.tail * 0.3
		pose.head, pose.roll = -0.05, pose.roll * 0.5
		if speed < 1 then
			pose.tilt = 0.32 -- caught in the act, it tilts its head and stares
		end
	elseif mode == "Notice" then
		pose.lift, pose.lean, pose.head, pose.jaw, pose.arms = sin(math.min(s / 0.35, 1) * math.pi) * 0.7, -0.14, -0.1, 0.25, -0.7
	elseif mode == "Chase" then
		pose.lean, pose.head, pose.jaw, pose.arms = 0.22, -0.12 + pose.head, 0.22 + 0.12 * sin(step * 2), -0.5 + sin(step) * 0.35
	elseif mode == "Snap" then
		if s < 0.2 then -- the jaw opens first, that is the warning. The legs keep running.
			pose.lean, pose.head, pose.jaw, pose.arms = 0.3, -0.42, 0.85, -0.6
		else
			pose.lean, pose.head, pose.jaw = 0.62, 0.22, 0
		end
	elseif mode == "Windup" then
		pose.lean, pose.head, pose.jaw, pose.arms, pose.roll = -0.08, -0.42, 0.7 + sin(t * 40) * 0.05, -0.8, sin(t * 45) * 0.012
		pose.tail = sin(t * 14) * 0.25
	elseif mode == "Charge" then
		pose.lean, pose.head, pose.jaw, pose.arms, pose.stride = 0.5, -0.2, 0.3, 0.7, 0.72
	elseif mode == "Stunned" then
		pose.lift, pose.lean, pose.roll, pose.head, pose.look, pose.tilt, pose.jaw = -0.45, 0.16 + sin(t * 3) * 0.06, sin(t * 3.4) * 0.09, 0.2, sin(t * 5) * 0.3, math.cos(t * 5) * 0.3, 0.32
	elseif mode == "Miss" then -- it slides on and shakes its head
		pose.lift, pose.lean, pose.look, pose.tilt, pose.arms = -0.3, -0.12, sin(s * 16) * 0.3, sin(s * 16) * 0.12, -0.5
	elseif mode == "Proud" then
		pose.lean, pose.head, pose.jaw, pose.arms = -0.1, -0.2, math.max(0, sin(t * 11)) * 0.22, -0.4
	elseif mode == "Eat" then
		pose.lift, pose.lean, pose.head, pose.jaw = -0.5, 0.72, 0.45 + sin(t * 8) * 0.06, math.max(0, sin(t * 8)) * 0.4
	end
	return pose
end

function turns.Dinosaur(animal: Animal, pose: Pose): { [string]: CFrame }
	local swing, lead = math.sin(animal.phase) * pose.stride, math.cos(animal.phase) * math.min(1, pose.stride * 2)
	return {
		Body = CFrame.new(0, pose.lift, 0) * CFrame.Angles(pose.lean, 0, pose.roll),
		Head = CFrame.Angles(pose.head - pose.lean * 0.55, pose.look, pose.tilt), -- leaning forward, it still looks ahead
		Jaw = CFrame.Angles(pose.jaw, 0, 0),
		Tail = CFrame.Angles(-pose.lean * 0.5, pose.tail, 0),
		TailTip = CFrame.Angles(0, pose.tail * 1.5, 0),
		ArmL = CFrame.Angles(pose.arms, 0, 0),
		ArmR = CFrame.Angles(pose.arms, 0, 0),
		LegL = CFrame.Angles(-swing, 0, 0),
		LegR = CFrame.Angles(swing, 0, 0),
		ShinL = CFrame.Angles(math.max(0, lead) * 0.75, 0, 0),
		ShinR = CFrame.Angles(math.max(0, -lead) * 0.75, 0, 0),
	}
end

-- A red strip on the floor shows where a charge will go, for as long as the roar lasts.
local LONG = 66
local function warn(animal: Animal, feet: CFrame)
	local charging = animal.mode == "Windup" or (animal.mode == "Charge" and animal.clock - animal.since < 0.25)
	local strip = animal.warning
	if not charging then
		if strip then
			strip.Parent = nil
		end
		return
	elseif not strip then
		local new = Instance.new("Part")
		new.Name, new.Size, new.Color, new.Material = "Warning", Vector3.new(9, 0.08, LONG), Color3.fromHex("E03A30"), Enum.Material.Neon
		new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = true, false, false, false, false
		animal.warning, strip = new, new
	end
	if animal.mode == "Windup" then
		local part = strip :: BasePart
		part.CFrame = feet * CFrame.new(0, 0.12 + SnowCover.rise(), LONG / 2 + 3)
		part.Transparency = 0.85 - 0.4 * math.min(1, animal.clock - animal.since)
		part.Parent = art
	end
end

-- Dust, breath, a crash into the wall and the stars after it.
local function shake(animal: Animal, before: string, head: CFrame, feet: CFrame)
	local mode, ground = animal.mode, feet.Position.Y
	if before ~= mode then
		if mode == "Windup" then
			Fx.Roar(head * CFrame.new(0, 0.6, 3.4) * CFrame.Angles(0, math.pi, 0), ground)
			Fx.Step((feet * CFrame.new(1.5, 0, -1.5)).Position, 0.5)
			Fx.Step((feet * CFrame.new(-1.5, 0, -2.5)).Position, 0.35)
		elseif mode == "Stunned" and before == "Charge" then
			Fx.Crash(CFrame.lookAlong((feet * CFrame.new(0, 6, 4.6)).Position, feet.LookVector * -1), ground)
			MoodController.Thump(math.clamp(1.3 - (workspace.CurrentCamera.CFrame.Position - feet.Position).Magnitude / 60, 0, 1))
		end
	end
	local flat = (animal.fell or 0) > 0.8
	local dizzy = flat or mode == "Stunned" and animal.clock - animal.since > 0.35
	if dizzy then
		local stars = animal.stars or Fx.Stars()
		animal.stars = stars
		stars.turn(if flat then CFrame.new(head.Position + Vector3.yAxis * 1.7) else head * CFrame.new(0, 1, 1.4), animal.clock)
	elseif animal.stars then
		animal.stars.done()
		animal.stars = nil
	end
end

-- A statue holds still for whoever looks at it, at once and not only when the server has heard about it.
local function seen(animal: Animal): boolean
	local camera = workspace.CurrentCamera
	local _, on = camera:WorldToViewportPoint(animal.at.Position + Vector3.yAxis * 2)
	return on
end

-- What belongs to a kind and not to its joints: steps, dust, a jingle from a present.
local function live(animal: Animal, before: string, feet: CFrame, speed: number)
	local mode, kind = animal.mode, animal.kind
	local steps = math.floor(animal.phase / math.pi)
	if steps ~= animal.steps then
		animal.steps = steps
		if speed > 1 and mode ~= "Air" then
			local size = if animal.model:GetAttribute("Size") then animal.scale else 1 -- how big it is can be heard from afar
			speak(animal, "Step", (if mode == "Chase" then 1 else 0.6) * math.clamp(size, 0.7, 1.6) * (if animal.climb then 1.6 else 1))
			if animal.climb then -- on the stairs everybody hears it coming, also whoever else walks without a sound
				Sfx.at(feet.Position, "ZombieStep", 0.5, 70, 0.8, "Creatures")
			end
			local heavy = (animal.art.heavy or (if size > 1.2 then 0.35 else 0)) * math.clamp(size, 0.5, 1.6)
			if heavy > 0 then -- you feel it before you see it
				MoodController.Thump(math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - feet.Position).Magnitude / (45 * math.max(1, size)), 0, 1) * heavy)
			end
			if kind == "Shark" then -- it pushes the floor up in front of itself
				Fx.Step((feet * CFrame.new(random:NextNumber(-1, 1), 0, 3)).Position, 0.3)
			end
		end
	end
	if kind == "Bees" and animal.clock > animal.breath then
		animal.breath = animal.clock + 2.8
		speak(animal, "Hum")
	elseif kind == "Baby" or animal.art.sounds.Run then -- a snore for as long as it sleeps, and wheels, claws and many feet for as long as they move
		local on = if kind == "Baby" then mode == "Sleep" else speed > 1 and mode ~= "Air"
		if on and not (animal.run and animal.run.Parent) then
			animal.run = speak(animal, if kind == "Baby" then "Snore" else "Run", if kind == "Baby" or mode == "Chase" then 1 else 0.6)
		elseif not on and animal.run then
			animal.run:Destroy()
			animal.run = nil
		end
	end
	if before == mode then
		if mode == "Box" and animal.clock > animal.breath then
			animal.breath = animal.clock + random:NextNumber(3.2, 5)
			speak(animal, "Jingle")
		elseif mode == "Windup" and kind == "Shark" and animal.clock > animal.breath then
			animal.breath = animal.clock + 0.12
			Fx.Step((feet * CFrame.new(random:NextNumber(-4, 4), 0, random:NextNumber(-4, 4))).Position, 0.35)
		end
		return
	end
	if mode == "Box" then
		animal.breath = animal.clock + 0.4
	elseif mode == "Vanish" or mode == "Pop" or (before == "Pop" and mode == "Chase") then
		for i = 1, 3 do
			Fx.Step(feet.Position + Vector3.new(math.sin(i * 2.1), 0.6 * i, math.cos(i * 2.1)), 0.7, i == 1 and mode == "Pop")
		end
	elseif mode == "Smoke" or before == "Smoke" or before == "Air" and kind == "Vampire" then
		if mode == "Smoke" then
			speak(animal, "Smoke")
		end
		for i = 1, 4 do
			Fx.Step(feet.Position + Vector3.new(math.sin(i * 1.9), 0.7 * i, math.cos(i * 1.9)), 0.9)
		end
	elseif before == "Air" and kind == "Spider" then
		Fx.Step(feet.Position, 0.8)
	end
end

-- What you carry yourself lies in the arms of HandsController, turned so that you see its face. Everybody else sees it at your chest.
local function whisper(animal: Animal, near: boolean) -- what it says is written for a whole hall and would cover your eyes
	local bubble = animal.body:FindFirstChild("Bubble") :: BillboardGui?
	if bubble then
		bubble.Adornee = if near then animal.pieces[1].part else nil
		bubble.Size, bubble.StudsOffset = if near then UDim2.fromScale(0.72, 0.11) else UDim2.fromScale(16, 2.4), if near then Vector3.new(0, 0.44, 0) else Vector3.new(0, 4, 0)
	end
end
local function measure(animal: Animal, turn: CFrame): Reach -- how large it is when it is turned like that
	local low, high, trunk = Vector3.one * math.huge, -Vector3.one * math.huge, 0
	local placed = CreatureArt.solve(animal.kind, {})
	for _, piece in animal.pieces do
		local at, half = turn * placed[piece.joint] * piece.offset, piece.size / animal.first / 2
		local out = (at.RightVector * half.X):Abs() + (at.UpVector * half.Y):Abs() + (at.LookVector * half.Z):Abs()
		low, high = low:Min(at.Position - out), high:Max(at.Position + out)
		if piece.joint == "Body" then
			trunk = math.max(trunk, out.X * 2)
		end
	end
	return { low = low, size = high - low, trunk = if trunk > 0 then trunk else (high - low).X * 0.7, turn = turn }
end

local function inMyArms(animal: Animal, scale: number): (CFrame?, number)
	local hold = (animal.body:FindFirstChild("Hold") or animal.body:FindFirstChild("Ride")) :: WeldConstraint?
	local character = Players.LocalPlayer.Character
	if not hold or not character or not hold.Part0 or not hold.Part0:IsDescendantOf(character) or not HandsController.On() then
		if animal.reach then
			animal.reach = nil
			whisper(animal, false)
		end
		return nil, 1
	end
	local reach = animal.reach or measure(animal, CFrame.Angles(0, math.rad(-62), 0))
	if not animal.reach then
		local flat = measure(animal, CFrame.identity)
		if flat.size.Z < flat.size.X * 0.62 then -- a pizza or a phone from the side is only an edge
			reach = measure(animal, CFrame.Angles(0, math.rad(-20), 0))
		end
		animal.reach = reach
		whisper(animal, true)
	end
	local size = reach.size
	local ground, small = HandsController.Cradle(size * scale, math.min(animal.art.grip or reach.trunk, size.X) * scale, if hold.Name == "Ride" then animal.body:GetAttribute("Place") :: number? else nil)
	local middle = reach.low + size / 2
	return ground * CFrame.new(-Vector3.new(middle.X, reach.low.Y, middle.Z) * scale * small) * reach.turn, small
end

-- What a goose has taken hangs from its beak, for everybody to see.
local function haul(animal: Animal, world: (CFrame) -> CFrame, placed: { [string]: CFrame })
	local kind = animal.model:GetAttribute("Haul") :: string?
	if kind ~= animal.hauls then
		if animal.haul then
			animal.haul:Destroy()
		end
		animal.hauls, animal.haul = kind, nil
		if kind then
			local look = animal.model:GetAttribute("HaulLook") :: string?
			local part = LootArt.make(kind, if look then string.split(look, ",") else nil)
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
			part.Parent = art
			animal.haul = part
		end
	end
	if animal.haul then
		animal.haul.CFrame = world(placed.Beak * CFrame.new(animal.art.beak)) * CFrame.new(0, -animal.haul.Size.Y * 0.35, 0)
	end
end

-- Where the gingerbread man is about to run, drawn on the floor from its feet to where the run ends.
local function runLine(animal: Animal, feet: CFrame)
	local to = animal.model:GetAttribute("Line") :: Vector3?
	local strip = animal.model:FindFirstChild("RunLine") :: BasePart?
	if not to then
		if strip then
			strip:Destroy()
		end
		return
	end
	local from = feet.Position
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if flat.Magnitude < 0.5 then
		return
	end
	if not strip then
		local part = Instance.new("Part")
		part.Name, part.Color, part.Material, part.Transparency = "RunLine", Color3.fromHex("E03A30"), Enum.Material.Neon, 0.45
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part.Parent, strip = animal.model, part
	end
	local high = from.Y + 0.15 + SnowCover.rise()
	local start = Vector3.new(from.X, high, from.Z)
	local line = strip :: BasePart
	line.Size = Vector3.new(2.4, 0.08, flat.Magnitude)
	line.CFrame = CFrame.lookAt(start + flat / 2, start + flat)
end

-- The ring of a bat's squeak: light that runs over the floor, and through walls. The server says when it began, see Kinds.Bat.
local RING = { pace = 40, far = 60 }
local function ringOf(animal: Animal, feet: CFrame)
	local began = animal.model:GetAttribute("Ring") :: number?
	local wide = if began then (workspace:GetServerTimeNow() - began) * RING.pace else 0
	local ring = animal.model:FindFirstChild("Ring") :: CylinderHandleAdornment?
	if not began or wide <= 0 or wide > RING.far then
		if ring then
			ring:Destroy()
		end
		return
	end
	if not ring then
		local new = Instance.new("CylinderHandleAdornment")
		new.Name, new.Color3, new.Height, new.Adornee = "Ring", Color3.fromHex("BFE9FF"), 1.6, workspace.Terrain
		new.Parent, ring = animal.model, new
	end
	local one = ring :: CylinderHandleAdornment
	one.Radius, one.InnerRadius = wide, math.max(0, wide - 1.4)
	one.Transparency = 0.25 + 0.6 * wide / RING.far
	one.CFrame = CFrame.new(feet.Position + Vector3.yAxis * 0.6) * CFrame.Angles(math.pi / 2, 0, 0)
end

local MonsterView = require(script.Parent.Parent:WaitForChild("MonsterView"))
local specials: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
-- In stopped time it wears the blue pictures, see Still.
local function dress(animal: Animal, cut: any)
	local still = cut ~= nil and cut.still == true
	if still ~= (animal.still == true) then
		animal.still = still
		for _, piece in animal.pieces do
			Still.dress(piece.part, still)
		end
	end
end
local function draw(animal: Animal, dt: number)
	if animal.still and animal.mode ~= "" and animal.model:GetAttribute("LunchBy") and GearFx.Shown[animal.model] then -- it keeps its pose and its clock. Drawn once before, so that one that has just arrived is there at all
		return
	end
	local last = animal.mode
	local mode = animal.model:GetAttribute("Mode") :: string
	local rig = animal.rig
	animal.clock += dt
	local goal, before = animal.body.CFrame, animal.at
	local special = animal.model:GetAttribute("SpecialAt") :: number?
	if special and specials[animal.model] ~= special then
		specials[animal.model] = special
		speak(animal, if animal.kind == "Dinosaur" then "Roar" else "Spot")
	end
	local driven
	goal, mode, driven = MonsterView.pose(animal.model, goal, mode)
	if animal.model:GetAttribute("Driver") and mode ~= last and (mode == "Snap" or mode == "Windup") then
		speak(animal, if mode == "Snap" then "Snap" else "Attack")
	end
	local riding = animal.body:FindFirstChild("Ride") ~= nil -- one of several small ones in somebody's arms
	local still = false
	if animal.art.shy then
		if mode ~= "Won" and seen(animal) then
			if animal.heldAt == 0 then
				animal.heldAt = animal.clock
			end
			still = animal.model:GetAttribute("Still") == true or animal.clock - animal.heldAt < 0.5
		else
			animal.heldAt = 0
			if animal.near < 999 then
				animal.freeze += 1 -- and a new pose for next time
			end
		end
		animal.near = (workspace.CurrentCamera.CFrame.Position - animal.at.Position).Magnitude
		if still and last ~= "" then
			mode, goal = last, before
		end
	end
	if mode ~= animal.mode then
		animal.mode, animal.since = mode, animal.clock
	end
	-- The body goes evenly by itself, see GlideController. Only what it was away from it, as a statue or in somebody's hands, fades out.
	if driven or mode == "Carried" or riding or (goal.Position - before.Position).Magnitude > 15 then
		animal.at = goal
	else
		local left = math.exp(-14 * dt)
		animal.at = before:Lerp(goal, 1 - left).Rotation + (if still then before.Position else goal.Position + (animal.off or Vector3.zero) * left)
	end
	animal.off = animal.at.Position - animal.body.Position
	local gone = animal.at.Position - before.Position
	local speed = if mode == "Carried" or riding then 0 else (if rig then Vector3.new(gone.X, 0, gone.Z) else gone).Magnitude / math.max(dt, 1e-3)
	animal.phase += if mode == "Carried" then dt * 13 else speed * dt * animal.art.pace / (if animal.model:GetAttribute("Size") then animal.scale else 1) -- long legs take slow steps
	animal.climb = math.abs(gone.Y) > math.max(2 * dt, Vector3.new(gone.X, 0, gone.Z).Magnitude * 0.2) and mode ~= "Air" and mode ~= "Carried" and not riding
	local pose = animal.pose
	local ease = 1 - math.exp(-(if mode == "Startle" or mode == "Snap" then 40 elseif rig and (mode == "Windup" or mode == "Air" or mode == "Pop") then 26 else 16) * dt)
	if not still or next(pose) == nil then -- a statue that arrives while somebody looks still needs its first pose
		local goals = if rig then rig.pose(animal, speed) else poses[animal.art.moves or animal.kind](animal, speed)
		if mode == "Perch" then -- arms out on the cross piece, and not a twitch
			for key, value in { armL = 0, armR = 0, wideL = 1.5, wideR = 1.5, foreL = 0, foreR = 0, lean = 0, roll = 0, twist = 0, lift = 0, stride = 0, head = 0.1, look = 0, tilt = 0.35, jaw = 0.05 } do
				goals[key] = value
			end
		end
		if mode == "Melted" or mode == "Crumbs" then -- a puddle with a hat in it, or a heap of crumbs
			goals.tall = if broken(animal) then 1 else 0.22
		end
		for key, value in goals do
			local now = pose[key] or value
			pose[key] = if animal.art.shy then value else now + (value - now) * ease
		end
	end

	local feet = animal.at * CFrame.new(0, -animal.body.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0)
	if animal.model:GetAttribute("Wriggle") and not Ui.calm() then -- it wants down, see Toughness
		feet *= CFrame.new(math.sin(animal.clock * 34) * 0.22, 0, 0) * CFrame.Angles(0, 0, math.sin(animal.clock * 27) * 0.14)
	end
	local tug = GearFx.Tugs[animal.model] -- it pulls at the glue it stands in
	if tug then
		feet = tug.Rotation * feet.Rotation + feet.Position + tug.Position
	end
	local bend, hidden
	if rig then
		bend, hidden = rig.turns(animal, pose)
	else
		bend = turns[animal.art.moves or animal.kind](animal, pose)
	end
	if animal.kind == "Snowman" then
		bend.Ball = CFrame.Angles(animal.phase, 0, 0)
	elseif animal.kind == "Gingerbread" and mode == "Crumbs" then -- in pieces, which creep back together
		local apart = math.clamp((12 - (animal.clock - animal.since)) / (if broken(animal) then 2 else 10), 0, 1) * 2.5
		for i, joint in { "Head", "ArmL", "ArmR", "LegL", "LegR" } do
			bend[joint] = CFrame.new(math.sin(i * 2.4) * apart, 0, math.cos(i * 2.4) * apart)
		end
	end
	if animal.kind == "Gingerbread" then
		local lies = mode == "Crumbs" and broken(animal) and animal.clock - animal.since < 10
		hidden = hidden or {}
		for _, joint in animal.art.order do
			hidden[joint] = (joint == "Pieces") ~= lies
		end
	end
	local placed = CreatureArt.solve(animal.kind, bend)
	local scale = (animal.model:GetAttribute("Scale") or 1) :: number -- it is posed at its full size and shrinks afterwards
	if mode == "Carried" or riding then
		local mine, small = inMyArms(animal, scale)
		feet, scale = mine or feet, scale * small
	elseif animal.reach then
		animal.reach = nil
		whisper(animal, false)
	end
	if animal.model:GetAttribute("Over") then -- it came upside down, and lives with it
		if not animal.over then
			local top = 0
			for _, piece in animal.pieces do
				top = math.max(top, (placed[piece.joint] * piece.offset).Y + piece.size.Y / animal.first / 2)
			end
			animal.over = top
		end
		feet *= CFrame.new(0, animal.over * scale, 0) * CFrame.Angles(0, 0, math.pi)
	else -- it tripped, and lies there
		local lies = (mode == "Rest" or mode == "Stunned") and not riding
		local was = animal.fell or 0
		local down = if lies then Flop.down(animal.model:GetAttribute("FlatFrom") :: number?, animal.model:GetAttribute("FlatUntil") :: number?, workspace:GetServerTimeNow(), Ui.calm()) else 0
		down = math.max(down, was - dt * 4) -- whoever is called away gets up first
		if down > 0 then
			if not animal.shape then
				local parts = {}
				for _, piece in animal.pieces do
					table.insert(parts, { at = placed[piece.joint] * piece.offset, size = piece.size / animal.first })
				end
				animal.shape = Flop.shape(parts, scale)
			end
			local shape = animal.shape :: Flop.Shape
			local floor = feet
			feet = Flop.lay(feet, shape, down, scale, animal.clock)
			if was < 0.9 and down >= 0.9 and was < down and shape.most > 1 then -- it hits the floor
				Fx.Step((floor * CFrame.new(1, 0, -shape.top * scale * 0.5)).Position, 0.9)
				Fx.Step((floor * CFrame.new(-1, 0, -shape.top * scale * 0.2)).Position, 0.7)
				Sfx.at(floor.Position, "ZombieStep", 0.9, 80, 0.7, "Creatures")
			end
			animal.fell = down
		else
			animal.fell, animal.shape = nil, nil
		end
	end
	local tall = pose.tall or 1
	local wide = (animal.model:GetAttribute("Build") or 1) :: number / math.sqrt(tall)
	local function world(at: CFrame): CFrame
		return feet * (at.Rotation + at.Position * Vector3.new(wide, tall, wide) * scale)
	end
	local resize = math.abs(tall - animal.tall) > 0.004 or scale ~= animal.scale or wide ~= (animal.wide or wide)
	animal.wide = wide
	if resize then
		for _, piece in animal.pieces do
			piece.part.Size = piece.size * Vector3.new(wide, tall, wide) * scale / animal.first
		end
		animal.tall, animal.scale = tall, scale
	end
	local fade = pose.fade or 0
	local unseen = animal.model:GetAttribute("Hunter") == true and (animal.model.Parent :: Instance):GetAttribute("Invisible") == true
	if unseen then -- a shimmer, and a little more of it in the moment it strikes
		animal.shimmer = (animal.shimmer or 0.97) + ((if ATTACKS[mode] then 0.72 else 0.97) - (animal.shimmer or 0.97)) * (1 - math.exp(-8 * dt))
		fade = math.max(fade, animal.shimmer)
		if speed > 1 and (animal.at.Position - animal.feather).Magnitude > 3.5 then
			animal.feather = animal.at.Position
			Fx.Step(feet.Position, 0.35)
		end
	end
	local bare = animal.model:GetAttribute("Bare") == true -- nothing to see, whatever it is. For a while only its outline
	local trace = bare and ((animal.model:GetAttribute("Trace") or 0) :: number) > workspace:GetServerTimeNow()
	if trace ~= (animal.trace ~= nil) then
		if trace then
			local home, line = Instance.new("Model"), Instance.new("Highlight")
			home.Name, home.Parent = "Trace", art
			line.FillColor, line.OutlineColor, line.FillTransparency, line.DepthMode = Color3.fromHex("FDFCF7"), Color3.fromHex("3B3550"), 0.15, Enum.HighlightDepthMode.Occluded
			line.Parent = home
			for _, piece in animal.pieces do
				piece.part.Parent = home
			end
			animal.trace = home
		else
			for _, piece in animal.pieces do
				piece.part.Parent = art
			end
			(animal.trace :: Model):Destroy()
			animal.trace = nil
		end
	end
	local cut = if trace or bare then nil else GearFx.Shown[animal.model] -- a swap shift makes a paper figure of it for a moment
	local ink = animal.ink
	if cut and not cut.hide and not ink then
		local home, line = Instance.new("Model"), Instance.new("Highlight")
		home.Name, home.Parent = "Cut", art
		line.OutlineColor, line.DepthMode, line.Parent = Color3.fromHex("FFF1D4"), Enum.HighlightDepthMode.Occluded, home
		for _, piece in animal.pieces do
			piece.part.Parent = home
		end
		animal.ink = line
		ink = line
	elseif ink and (not cut or cut.hide) then
		for _, piece in animal.pieces do
			piece.part.Parent = animal.trace or art
		end
		(ink.Parent :: Instance):Destroy()
		animal.ink = nil
	end
	dress(animal, cut)
	if cut and ink and animal.ink then
		ink.FillColor, ink.FillTransparency, ink.OutlineTransparency = cut.fill, 1 - cut.share, 1 - cut.line
	end
	local dim = (cut ~= nil and cut.hide) or (not driven and animal.model:GetAttribute("Vanished") == true) or animal.model:GetAttribute("Dim") == true or (bare and not trace) -- or a star that went out
	if dim then
		fade = 1
	end
	local fades = rig ~= nil or unseen or dim or animal.dim == true
	animal.dim = dim
	for _, piece in animal.pieces do
		piece.part.CFrame = world(placed[piece.joint] * piece.offset)
		if fades then
			local clear = if hidden and hidden[piece.joint] then 1 else fade
			if piece.part.LocalTransparencyModifier ~= clear then
				piece.part.LocalTransparencyModifier = clear
				local lamp = piece.part:FindFirstChildWhichIsA("Light")
				if lamp then
					lamp.Enabled = clear < 1 or unseen -- its light still gives it away
				end
			end
		end
	end
	if animal.art.beak then
		haul(animal, world, placed)
	end
	if animal.kind == "Gingerbread" or animal.kind == "Frog" or animal.kind == "GiantCrab" then
		runLine(animal, feet)
	elseif animal.kind == "Bat" then
		ringOf(animal, feet)
	end
	local gold = ((animal.model:GetAttribute("Gilded") or 0) :: number) > workspace:GetServerTimeNow()
	if gold ~= (animal.gold ~= nil) then -- a golden statue for a moment
		if gold then
			local was = {}
			for _, piece in animal.pieces do
				was[piece.part] = piece.part.Color
				piece.part.Color = Color3.fromHex("FFC933")
			end
			animal.gold = was
		else
			for part, colour in animal.gold :: { [BasePart]: Color3 } do
				part.Color = colour
			end
			animal.gold = nil
		end
	end
	catch(animal, feet)
	if animal.kind == "Scarecrow" then
		birds(animal, feet * CFrame.Angles(0, math.pi, 0), scale, dt)
	end
	if animal.art.double then
		local worn = Doubles.Draw(animal.model, feet * CFrame.Angles(0, math.pi, 0), scale, speed, mode, if unseen then fade else 0, dt)
		for _, piece in if worn then animal.pieces else {} do
			piece.part.LocalTransparencyModifier = 1
		end
	end

	if rig then
		if animal.torch then
			shine(animal.torch, mode, animal.clock, dt, animal.rage, animal.model:GetAttribute("Leaving") == true)
		end
		live(animal, last, feet, speed)
		return
	end
	if animal.kind == "Dinosaur" then
		warn(animal, feet)
		if animal.torch then
			shine(animal.torch, mode, animal.clock, dt, animal.rage, animal.model:GetAttribute("Leaving") == true)
		end
		shake(animal, last, world(placed.Head * CFrame.new(animal.art.joints.Head.at)), feet)
		if mode == "Stalk" and animal.clock > animal.breath then
			animal.breath = animal.clock + 9
			speak(animal, "Breath")
		end
		local steps = math.floor((animal.phase - math.pi / 2) / math.pi)
		if steps ~= animal.steps then
			animal.steps = steps
			local sneaks = mode == "Stalk"
			speak(animal, "Step", if sneaks then 0.22 else 1)
			if mode == "Charge" or mode == "Chase" then
				Fx.Step((feet * CFrame.new(if steps % 2 == 0 then 2 else -2, 0, 0.6)).Position, if mode == "Charge" then random:NextNumber(0.6, 1) else 0.25, mode == "Charge" and steps % 2 == 0)
			end
			local far = (workspace.CurrentCamera.CFrame.Position - animal.at.Position).Magnitude
			MoodController.Thump(math.clamp(1 - far / 60, 0, 1) * (if sneaks then 0.15 elseif mode == "Charge" then 1 else 0.6) * animal.scale)
		end
	elseif animal.kind == "Cat" or animal.art.moves == "Cat" then
		if mode == "Run" and (animal.at.Position - animal.feather).Magnitude > 7 then -- dust where the chicken has feathers
			animal.feather = animal.at.Position
			Fx.Step(feet.Position, 0.12)
		end
	elseif mode == "Run" and (animal.at.Position - animal.feather).Magnitude > 8 then
		animal.feather = animal.at.Position
		feather(animal.at.Position + Vector3.yAxis, feet.Position.Y, animal.art.trail and Color3.fromHex(animal.art.trail))
	end
end

-- A charge throws you. The server took the health already, the push is only for the feeling.
local THROWS = { Charge = 1, Kicked = 1, Flushed = 0.95, Slipped = 0.6, RunOver = 1.35, Quaked = 0.7, Hurled = 0.8, Handbagged = 1.3, Draught = 0.45, Sneezed = 0.5, Blown = 0.45, HandDried = 0.85, Tolled = 1.35, Trampled = 0.7, Drummed = 0.6 } :: { [string]: number }
local function thrown(away: Vector3, force: number)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end
	humanoid.PlatformStand = true
	root.AssemblyLinearVelocity = (away * 34 + Vector3.yAxis * 28) * force
	root.AssemblyAngularVelocity = Vector3.new(0, 1, 0):Cross(away) * 5 * (if force < 0.8 then -1.6 else 1) -- feet first on a banana
	task.delay(0.9, function()
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end)
end

-- A bandage pulls you over the floor to whoever threw it.
local function pulled(way: Vector3)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local far = (way * Vector3.new(1, 0, 1)).Magnitude - 5
	if not root or not humanoid or humanoid.Health <= 0 or far < 1 then
		return
	end
	humanoid.PlatformStand = true
	root.AssemblyLinearVelocity = (way * Vector3.new(1, 0, 1)).Unit * math.min(far / 0.36, 80) + Vector3.yAxis * 14
	task.delay(0.5, function()
		root.AssemblyLinearVelocity *= Vector3.new(0.1, 1, 0.1)
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end)
end

-- A place can bring its own listener, but scripts may not read that setting. So look for one and add it if it is missing.
local function ears()
	local character = Players.LocalPlayer.Character
	if workspace.CurrentCamera:FindFirstChildOfClass("AudioListener") or (character and character:FindFirstChildWhichIsA("AudioListener", true)) then
		return
	end
	local listener, out, wire = Instance.new("AudioListener"), Instance.new("AudioDeviceOutput"), Instance.new("Wire")
	wire.SourceInstance, wire.TargetInstance, wire.Parent = listener, out, listener
	out.Name, out.Parent = "RunOutput", SoundService
	listener.Parent = workspace.CurrentCamera
end

GearFx.Measure = function(model)
	local animal = animals[model]
	if not animal then
		return nil, nil
	end
	local middle, high, wide = animal.body.Position, -math.huge, 0
	for _, piece in animal.pieces do
		if piece.part.Transparency < 1 then
			local at, half = piece.part.CFrame, piece.part.Size / 2
			local out = (at.RightVector * half.X):Abs() + (at.UpVector * half.Y):Abs() + (at.LookVector * half.Z):Abs()
			high = math.max(high, at.Position.Y + out.Y)
			wide = math.max(wide, math.abs(at.Position.X - middle.X) + out.X, math.abs(at.Position.Z - middle.Z) + out.Z)
		end
	end
	if high < middle.Y then
		return nil, nil
	end
	return high - middle.Y + animal.body.Size.Y / 2, wide * 2
end

function CreatureController.Start()
	Doubles.Start()
	Songs.Start()
	task.delay(3, ears)
	State.Notice.OnClientEvent:Connect(function(reason: string, away: any)
		if THROWS[reason] and typeof(away) == "Vector3" then
			thrown(away, THROWS[reason])
		elseif reason == "Lassoed" and typeof(away) == "Vector3" then
			pulled(away)
		end
	end)
	art = Instance.new("Folder")
	art.Name, art.Parent = "CreatureArt", workspace
	local function look(item: Instance)
		if item:IsA("Model") and item:GetAttribute("Creature") then
			task.spawn(add, item)
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				look(item)
			end
			folder.ChildAdded:Connect(look)
			folder.ChildRemoved:Connect(function(item)
				remove(item :: Model)
			end)
		end
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	workspace.ChildRemoved:Connect(function(folder)
		for model in animals do
			if model:IsDescendantOf(folder) then
				remove(model)
			end
		end
	end)
	RunService.PreRender:Connect(function(dt)
		for model, animal in animals do
			if animal.body.Parent then
				draw(animal, dt)
			else
				remove(model)
			end
		end
	end)
end

return CreatureController
