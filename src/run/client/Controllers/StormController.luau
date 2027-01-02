--!strict
-- The tornado on this screen: the siren and the dark sky, the funnel with everything that flies around it, its pull on your own legs, and the
-- way of everybody it has taken. StormService decides whom it takes and where they land, Whirling has the numbers for both.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Run = ReplicatedStorage:WaitForChild("Run")
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local CreatureArt = require(Run:WaitForChild("CreatureArt"))
local Fx = require(Client:WaitForChild("Fx"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Obey = require(Client:WaitForChild("Obey"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))
local StormFace = require(Client:WaitForChild("StormFace"))
local Ui = require(Client:WaitForChild("Ui"))
local Whirling = require(Run:WaitForChild("Whirling"))

local StormController = {}

local FLAT = Vector3.new(1, 0, 1)
local FAR, GONE = 260, 700 -- from here on only the funnel moves, and every fourth frame. Then nothing does
local GROW = 1.6 -- seconds from the clouds to the ground
local CLEAR = 0.32 -- how much shines through the body inside the dust, where there is little dust. In thick dust the body is not needed
local COVER = 2 -- seconds after the landing until the dust is thick
local LIVES = 4 -- seconds that a billow circles
local HEAPS, FEWER = 7, 5 -- billows round each band, and on a phone
local DUST = { Color3.fromHex("E8BE8A"), Color3.fromHex("C4AC98"), Color3.fromHex("8E94A0") } -- at the foot, in the middle and under the clouds
local PLAIN = { Color3.fromHex("8A6B4A"), Color3.fromHex("9AA7AE"), Color3.fromHex("5E6A70") } -- what flies there before it has taken anything
local AWAY = CFrame.new(0, -500, 0)

type Storm = {
	model: Model, body: BasePart, shape: Whirling.Shape, lands: number, number: number, eye: Vector3, folder: Folder,
	parts: { BasePart }, frames: { CFrame }, rings: number, bits: number, face: StormFace.Face, -- parts: rings first, then what flies around, then the face
	billows: { ParticleEmitter }, heaps: number, thin: number, map: Instance?, -- billows: one for each band. thin: how see-through they are right now
	dust: ParticleEmitter, clods: ParticleEmitter, foot: BasePart, wind: ParticleEmitter, box: BasePart, loop: AudioPlayer, sky: ColorCorrectionEffect,
	siren: boolean, seen: number, solid: number, swayAt: number, tookAt: number, frame: number, covered: boolean, lookAt: number, watchAt: number, watches: BasePart?, links: { RBXScriptConnection },
}
type Flight = { over: number, from: Vector3, to: CFrame, seed: number, by: number, release: Vector3?, flung: boolean }
local storms: { [Model]: Storm } = {}
local flights: { [Player]: Flight } = {}
local me = Players.LocalPlayer
local rested = 0 -- until then it leaves you alone
local random = Random.new()
local cover = RaycastParams.new()
cover.FilterType, cover.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

local function few(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch or not Obey.look().extras
end

local function quiet(part: BasePart, folder: Instance)
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = true, false, false, false, false, true
	part.CFrame, part.Parent = AWAY, folder
end

local function unseen(name: string, size: Vector3, folder: Instance): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = name, size, 1
	quiet(part, folder)
	return part
end

-- One band of the funnel, from the model that this height belongs to.
local function band(joint: string, folder: Instance): BasePart
	local all = CreatureArt.pieces("Tornado", joint)
	for i = 2, #all do
		all[i].part:Destroy()
	end
	quiet(all[1].part, folder)
	return all[1].part
end

local function paint(storm: Storm)
	local words = storm.model:GetAttribute("Took") :: string?
	local colors = if words then string.split(words, ",") else {}
	for i = 1, storm.bits do
		local color = colors[(i - 1) % math.max(#colors, 1) + 1]
		storm.parts[storm.rings + i].Color = if color and i % 4 ~= 0 then Color3.fromHex(color) else PLAIN[i % #PLAIN + 1]
	end
end

-- What the wind picks up has the colour of the ground, but always light enough to show its lit side.
local function soil(at: Vector3): Color3
	local rules = RaycastParams.new()
	rules.FilterType, rules.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain, workspace:FindFirstChild("ContractMap") or workspace.Terrain }
	local hit = workspace:Raycast(at + Vector3.yAxis * 2, Vector3.yAxis * -24, rules)
	if not hit then
		return DUST[1]
	end
	local color = if hit.Instance == workspace.Terrain and hit.Material ~= Enum.Material.Air then workspace.Terrain:GetMaterialColor(hit.Material) else hit.Instance.Color
	local h, s = color:ToHSV()
	return DUST[1]:Lerp(Color3.fromHSV(h, math.min(s, 0.34), 0.9), 0.5)
end

-- Big heaps of lit dust on the rim of a band. They are locked to it, so they circle with it.
local function billow(band: BasePart, wide: number, tall: number, color: Color3): ParticleEmitter
	local item = Instance.new("ParticleEmitter")
	local size = wide * 0.6 + tall * 0.95
	item.Texture, item.Rate, item.EmissionDirection = Art.either("FxBillow.png", "FxDustPuff.png"), 0, Enum.NormalId.Top
	item.Shape, item.ShapeStyle, item.ShapePartial = Enum.ParticleEmitterShape.Disc, Enum.ParticleEmitterShapeStyle.Volume, 0.72 -- only the outer rim
	item.LockedToPart, item.Speed, item.Lifetime = true, NumberRange.new(0), NumberRange.new(LIVES * 0.85, LIVES)
	item.FlipbookLayout, item.FlipbookMode, item.FlipbookFramerate = Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.Loop, NumberRange.new(12, 16)
	item.FlipbookStartRandom, item.FlipbookBlendFrames = true, true
	item.Size, item.Squash = NumberSequence.new(size, size * 0.15), NumberSequence.new(-0.3) -- wider than high, and all leaning the same way: that makes the spiral
	item.Rotation, item.RotSpeed = NumberRange.new(2, 22), NumberRange.new(0)
	item.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.08), NumberSequenceKeypoint.new(0.8, 0.08), NumberSequenceKeypoint.new(1, 1) })
	item.Color, item.LightInfluence = ColorSequence.new(color), 0.75
	item.ZOffset = -wide / 2 -- as far back as the middle, so that the dust never hides the face in front of it
	item.Parent = band
	return item
end

local function drop(storm: Storm)
	storms[storm.model] = nil
	for _, link in storm.links do
		link:Disconnect()
	end
	local map = storm.map
	if map and map:IsDescendantOf(workspace) and storm.seen < 1 then -- it only lost its breath: the dust hangs there and thins out
		for _, item in storm.folder:GetDescendants() do
			if item:IsA("ParticleEmitter") then
				item.Rate = 0
			elseif item:IsA("BasePart") then
				item.Transparency = 1
			end
		end
		Debris:AddItem(storm.folder, LIVES)
	else
		storm.folder:Destroy()
	end
	storm.loop:Destroy()
	storm.sky:Destroy()
end

local function make(model: Model, body: BasePart)
	local function get(name: string, usual: number): number
		return (model:GetAttribute(name) :: number?) or usual
	end
	local shape: Whirling.Shape = { high = get("High", 70), base = get("Base", 10), top = get("Top", 40), pull = get("Pull", 45), core = get("Core", 7), small = model:GetAttribute("Small") == true }
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Storm", workspace
	local rings, bits = if few() then 6 else 9, if few() then 8 else 17
	local parts, frames = table.create(rings + bits) :: { BasePart }, table.create(rings + bits, AWAY)
	local tall = shape.high / rings
	local ground, billows = soil(body.Position), {}
	for i = 1, rings do
		local share = (i - 0.5) / rings
		local part = band(if share < 0.3 then "Low" elseif share < 0.75 then "Waist" else "Chest", folder)
		local wide = Whirling.wide(shape, share) * (if i % 2 == 0 then 1.12 else 1)
		part.Size = Vector3.new(wide, tall * 1.7, wide) -- they overlap, so no light falls through between them
		part.Transparency = 1
		parts[i] = part
		billows[i] = billow(part, wide, tall, if share < 0.5 then ground:Lerp(DUST[2], share * 2) else DUST[2]:Lerp(DUST[3], share * 2 - 1))
	end
	for i = 1, bits do
		local part = Instance.new("Part")
		part.Size = if i % 3 == 0 then Vector3.new(0.3, 1.2, 1.9) elseif i % 3 == 1 then Vector3.new(0.5, 0.5, 2.8) else Vector3.new(1.1, 0.9, 1)
		part.Material = Enum.Material.SmoothPlastic
		quiet(part, folder)
		parts[rings + i] = part
	end
	local face = StormFace.make(shape.high, shape.small, few(), function(height: number): number
		return Whirling.wide(shape, height / shape.high) / 2 * 1.12
	end, function(part: BasePart)
		quiet(part, folder)
	end)
	StormFace.Shout(face, (model:GetAttribute("Lands") :: number) + GROW) -- his entrance
	table.move(face.parts, 1, #face.parts, #parts + 1, parts)
	for i = #frames + 1, #parts do
		frames[i] = AWAY
	end
	local foot, box = unseen("Foot", Vector3.new(shape.base * 2.4, 1, shape.base * 2.4), folder), unseen("Streaks", Vector3.new(4, 14, 1), folder)
	-- The skirt: dust that jumps up where it touches the ground and rolls away to all sides.
	local wide = math.clamp(shape.base, 4, 16)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture, dust.Rate, dust.EmissionDirection = Art.either("FxPuff.png", "FxDustPuff.png"), 0, Enum.NormalId.Top
	dust.Shape, dust.ShapeStyle, dust.ShapePartial = Enum.ParticleEmitterShape.Disc, Enum.ParticleEmitterShapeStyle.Volume, 0.3 -- twice as wide as the funnel
	dust.FlipbookLayout, dust.FlipbookMode, dust.FlipbookBlendFrames = Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.OneShot, true
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, wide * 0.75, wide * 0.12), NumberSequenceKeypoint.new(0.3, wide * 1.4, wide * 0.25), NumberSequenceKeypoint.new(1, wide * 2, wide * 0.4) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.08, 0.1), NumberSequenceKeypoint.new(0.6, 0.25), NumberSequenceKeypoint.new(1, 1) })
	dust.Color, dust.LightInfluence = ColorSequence.new(ground), 0.75
	dust.Speed, dust.Lifetime, dust.SpreadAngle, dust.Drag = NumberRange.new(wide * 0.6, wide * 1.5), NumberRange.new(1.7, 2.4), Vector2.new(84, 84), 1.6
	dust.Rotation, dust.Parent = NumberRange.new(-16, 16), foot -- hardly turned, or the lit side would be anywhere
	local clods = Instance.new("ParticleEmitter")
	clods.Texture, clods.Rate, clods.EmissionDirection = Art.of("SandClod.png"), 0, Enum.NormalId.Top
	clods.Size, clods.Color, clods.LightInfluence = NumberSequence.new(0.7, 0.4), ColorSequence.new(ground:Lerp(Color3.fromHex("3A2A20"), 0.6)), 1
	clods.Speed, clods.Lifetime, clods.SpreadAngle = NumberRange.new(24, 44), NumberRange.new(0.9, 1.5), Vector2.new(42, 42)
	clods.Acceleration, clods.Rotation, clods.RotSpeed, clods.Parent = Vector3.yAxis * -58, NumberRange.new(0, 360), NumberRange.new(-260, 260), foot
	local sky = Instance.new("ColorCorrectionEffect")
	sky.Name, sky.Parent = "StormSky", Lighting
	local loop = Sfx.make("TornadoLoop", 0)
	loop.Looping = true
	local storm: Storm = {
		model = model, body = body, shape = shape, lands = model:GetAttribute("Lands") :: number, number = get("Storm", 1), eye = body.Position - Vector3.yAxis * 1.5, folder = folder,
		parts = parts, frames = frames, rings = rings, bits = bits, face = face, billows = billows, heaps = if few() then FEWER else HEAPS, thin = 0, map = model.Parent, dust = dust, clods = clods, foot = foot, wind = Fx.Wind(box), box = box, loop = loop, sky = sky,
		siren = false, seen = -1, solid = -1, swayAt = 0, tookAt = 0, frame = 0, covered = false, lookAt = 0, watchAt = 0, watches = nil, links = {},
	}
	storms[model] = storm
	paint(storm)
	table.insert(storm.links, model:GetAttributeChangedSignal("Took"):Connect(function()
		paint(storm)
		local words = model:GetAttribute("Took") :: string?
		StormFace.Took(face, workspace:GetServerTimeNow(), if words and words ~= "" then string.split(words, ",")[1] else nil)
		if os.clock() - storm.tookAt > 0.8 then
			storm.tookAt = os.clock()
			Sfx.at(storm.eye + Vector3.yAxis * 5, "TornadoLift", 0.5, 120, random:NextNumber(0.95, 1.15))
		end
	end))
	table.insert(storm.links, model:GetAttributeChangedSignal("Tore"):Connect(function()
		Sfx.at(storm.eye + Vector3.yAxis * 6, "HouseTear", 0.9, 180, random:NextNumber(0.9, 1.1))
	end))
end

-- Whom his eyes follow: somebody who circles around him, or else whoever is closest.
local function watch(storm: Storm): Vector3?
	local body = storm.watches
	if os.clock() > storm.watchAt then
		storm.watchAt = os.clock() + 0.3
		local best = FAR
		body = nil
		for _, who in Players:GetPlayers() do
			local root = who.Character and who.Character.PrimaryPart
			if root then
				local away = if who:GetAttribute("Whirled") and who:GetAttribute("WhirlBy") == storm.number then 0 else (root.Position - storm.eye).Magnitude
				if away < best then
					best, body = away, root
				end
			end
		end
		storm.watches = body
	end
	return if body then body.Position else nil
end

local function draw(storm: Storm, dt: number)
	local shape, now = storm.shape, workspace:GetServerTimeNow()
	local since = now - storm.lands
	if since < -Whirling.Warn then
		return
	end
	local foot = storm.body.Position - Vector3.yAxis * 1.5
	storm.eye = if (foot - storm.eye).Magnitude > 40 then foot else storm.eye:Lerp(foot, 1 - math.exp(-16 * dt))
	local eye, away = storm.eye, ((workspace.CurrentCamera.CFrame.Position - storm.eye) * FLAT).Magnitude
	local down, calm = storm.model:GetAttribute("DownUntil") ~= nil, Ui.calm()
	local near = math.clamp(1 - away / 220, 0, 1)
	if not storm.siren then
		storm.siren = true
		if since < 0 then -- not for somebody who joins later
			Sfx.play("TornadoSiren", 0.8)
		end
		storm.loop:Play()
	end
	-- Darker from the first second of the siren, and darkest close to it. In a tomb there is no sky.
	local dim = if me:GetAttribute("Sheltered") then 0 else math.clamp((since + Whirling.Warn) / Whirling.Warn, 0, 1) * (0.55 + 0.45 * near)
	storm.sky.Brightness, storm.sky.Saturation, storm.sky.Contrast = -0.1 * dim, -0.3 * dim, 0.06 * dim
	storm.loop.Volume = if since < 0 or down then 0 else near * near * 0.9
	if since < 0 or away > GONE then
		storm.dust.Rate, storm.clods.Rate, storm.wind.Rate = 0, 0, 0
		for _, item in storm.billows do
			item.Rate = 0
		end
		return
	end

	storm.frame += 1
	local close = away < FAR
	if not close and storm.frame % 4 ~= 0 then
		return
	end
	local grown = math.clamp(since / GROW, 0, 1)
	grown = grown * grown * (3 - 2 * grown)
	local hidden = (storm.model.Parent :: Instance):GetAttribute("Invisible") == true
	local part = Obey.look().particles * (if calm then 0.6 else 1)
	-- Whoever stands in it sees through the dust, or nobody would find the way out.
	local thin = 0.68 * math.clamp(1 - (away - shape.base) / 22, 0, 1)
	if math.abs(thin - storm.thin) > 0.02 then
		storm.thin = thin
		for _, item in storm.billows do
			(item :: any).LocalTransparencyModifier = thin
		end
	end
	local thick = storm.heaps == HEAPS and part >= 1 and not down
	local bare = if thick then CLEAR + (1 - CLEAR) * math.clamp((since - GROW) / COVER, 0, 1) else CLEAR
	local clear = if hidden then 1 else 1 - (1 - bare) * grown * (if down then 0.4 else 1) * (1 - thin * 1.2)
	if math.abs(clear - storm.seen) > 0.01 then
		storm.seen = clear
		for i = 1, storm.rings do -- where the head is, the funnel leaves room for it
			storm.parts[i].Transparency = if StormFace.covers(storm.face.scale, shape.high * (i - 0.5) / storm.rings) then 1 else clear
		end
	end
	local solid = if hidden then 1 else 1 - grown
	if storm.solid ~= solid then
		storm.solid = solid
		for _, piece in storm.face.parts do
			piece.Transparency = solid
		end
	end
	for i, item in storm.billows do
		local share = (i - 0.5) / storm.rings
		local rate = if hidden or since < GROW * 0.75 * (1 - share) then 0 else storm.heaps / LIVES * part * (if down then 0.35 else 1)
		if rate > 0 and item.Rate == 0 and not down then -- there at once, from the top to the foot, and not only after a whole life
			item:Emit(math.ceil(storm.heaps * part * 0.6))
		end
		if math.abs(item.Rate - rate) > 0.02 then
			item.Rate = rate
		end
	end
	local spin = now % 3600 * (if calm then 1.2 elseif down then 2 else 5)
	local lean = if calm then 0.02 else 0.055
	local above = (1 - grown) * shape.high -- it comes down from the clouds
	for i = 1, storm.rings do
		local share = (i - 0.5) / storm.rings
		local bend = math.sin(now % 3600 * 0.8 + share * 2.6) * share * shape.high * lean
		local side = math.cos(now % 3600 * 0.6 + share * 2) * share * shape.high * lean
		local turn = spin * (1.6 - share) * (if i % 2 == 0 then 0.4 else 0.55) -- all the same way round, because the dust goes with them
		storm.frames[i] = CFrame.new(eye.X + bend, eye.Y + shape.high * share + above, eye.Z + side) * CFrame.Angles(0, turn % 6.2832, 0)
	end
	for i = 1, storm.bits do
		if close and grown > 0.5 then
			local share = 0.04 + 0.62 * ((i * 0.381) % 1)
			local turn = spin * (0.75 - share * 0.4) + i * 2.4
			local far = Whirling.wide(shape, share) / 2 + 1 + i % 4 * 0.9
			storm.frames[storm.rings + i] = CFrame.new(eye.X + math.sin(turn) * far, eye.Y + shape.high * share + math.sin(turn * 1.7) * 1.5, eye.Z + math.cos(turn) * far) * CFrame.Angles(turn * 1.3 % 6.2832, turn % 6.2832, i)
		else
			storm.frames[storm.rings + i] = AWAY
		end
	end
	local bend = 0.6 * shape.high * lean -- as much as the funnel bends at the height of the face
	StormFace.draw(storm.face, {
		eye = eye + Vector3.yAxis * above, lean = Vector3.new(math.sin(now % 3600 * 0.8 + 1.56) * bend, 0, math.cos(now % 3600 * 0.6 + 1.2) * bend), look = storm.body.CFrame.LookVector,
		target = watch(storm), now = now, dt = if close then dt else dt * 4, spin = spin, down = down, calm = calm,
	}, storm.frames, storm.rings + storm.bits)
	workspace:BulkMoveTo(storm.parts, storm.frames, Enum.BulkMoveMode.FireCFrameChanged)
	local share = if hidden then 0 elseif grown > 0.6 then part * (if down then 0.3 else 1) else 0 -- the skirt only starts when it touches the ground
	if share > 0 and storm.dust.Rate == 0 and not down and away < GONE and not calm then
		storm.dust:Emit(math.ceil(10 * share)) -- the moment it lands
	end
	storm.dust.Rate, storm.clods.Rate, storm.wind.Rate = 11 * share, if close then 9 * share else 0, if close then 14 * share else 0
	storm.foot.CFrame = CFrame.new(eye + Vector3.yAxis * (shape.base * 0.16))
	storm.box.CFrame = CFrame.new(eye + Vector3.yAxis * 8) * CFrame.Angles(0, spin % 6.2832, 0) * CFrame.new(shape.base, 0, 0)
	if close and near > 0.6 and not down and os.clock() > storm.swayAt then -- a light sway, which obeys the settings for movement
		storm.swayAt = os.clock() + 0.5
		MoodController.Thump(0.35 * (near - 0.6) / 0.4)
	end
end

-- Everybody it has taken. The server holds them, so every screen has to move them, the own body too.
local function carry(now: number)
	for _, who in Players:GetPlayers() do
		local over, flight, character = who:GetAttribute("Whirled") :: number?, flights[who], who.Character
		if not over or not character or not character.PrimaryPart then
			flights[who] = nil
			continue
		end
		if not flight or flight.over ~= over then
			flight = { over = over, from = who:GetAttribute("WhirlFrom") :: Vector3, to = who:GetAttribute("WhirlTo") :: CFrame, seed = (who:GetAttribute("WhirlSeed") or 0) :: number, by = (who:GetAttribute("WhirlBy") or 1) :: number, flung = false }
			flights[who] = flight
			Sfx.at(flight.from, "TornadoLift", 1, 140)
			for _, one in storms do
				if one.number == flight.by then
					StormFace.Took(one.face, now)
				end
			end
			if who == me then
				rested = over + 12
			end
		end
		local storm: Storm?
		for _, one in storms do
			storm = if one.number == flight.by then one else storm
		end
		local since = now - (over - Whirling.Lasts)
		if not storm or since >= Whirling.Lasts then
			character:PivotTo(flight.to)
			continue
		end
		local calm = Ui.calm() and who == me
		local at = Whirling.at(storm.shape, flight.from, storm.eye, flight.to.Position, since, flight.seed, flight.release, calm)
		if since >= Whirling.Circles and not flight.flung then
			flight.flung, flight.release = true, at
			StormFace.Shout(storm.face, now)
			Sfx.at(at, "TornadoFling", 1, 160)
		end
		-- Others tumble. Your own body does not, because your eyes are in it.
		character:PivotTo(CFrame.new(at) * flight.to.Rotation * (if who == me then CFrame.identity else CFrame.Angles(0, since * 9, 0)))
	end
end

local function pose()
	local now = workspace:GetServerTimeNow()
	for who, flight in flights do
		local character, left = who.Character, flight.over - now
		if character and left > 0 then
			if left > 0.4 then
				Poses.apply(character, Poses.Hero, math.clamp((Whirling.Lasts - left) * 4, 0, 1))
			else
				Poses.apply(character, Poses.Ball, 1 - left / 0.4, Poses.Hero)
			end
		end
	end
end

local SAFE = { "Whirled", "Sheltered", "Hidden", "Bubble", "Turtle", "Passage", "Flight" }
-- How it draws you in, as a share of how fast you walk, or nothing. ProblemController adds it to where you want to go.
function StormController.Pull(root: BasePart, legs: number): Vector3?
	local now = workspace:GetServerTimeNow()
	if next(storms) == nil or now < rested then
		return nil
	end
	for _, name in SAFE do
		if me:GetAttribute(name) then
			return nil
		end
	end
	local sum: Vector3? = nil
	for _, storm in storms do
		local way = (storm.eye - root.Position) * FLAT
		local away, up = way.Magnitude, root.Position.Y - storm.eye.Y
		if now < storm.lands + GROW / 2 or away >= storm.shape.pull or away < 0.5 or up < -8 or up > (if storm.shape.small then 11 else 30) or storm.model:GetAttribute("DownUntil") then
			continue
		end
		local door = (storm.model.Parent :: Instance):GetAttribute("Turn") :: CFrame?
		if door and ((root.Position - door.Position) * FLAT).Magnitude < Whirling.Home then
			continue
		end
		if os.clock() > storm.lookAt then -- a few times a second is enough to know whether something solid is in between
			storm.lookAt = os.clock() + 0.15
			cover.FilterDescendantsInstances = { me.Character :: Instance }
			storm.covered = workspace:Raycast(root.Position, way * math.max(0, 1 - 3 / away), cover) ~= nil
		end
		sum = (sum or Vector3.zero) + way.Unit * Whirling.pull(away, storm.shape.pull, storm.covered) / math.max(legs, 1)
	end
	return sum
end

function StormController.Start()
	local function look(item: Instance)
		if item:IsA("Model") and item:GetAttribute("Creature") == "Tornado" then
			local body = item:WaitForChild("Body", 10) :: BasePart?
			while body and item.Parent and not item:GetAttribute("Lands") do -- it is only told once the doors are open
				item:GetAttributeChangedSignal("Lands"):Wait()
			end
			if body and item.Parent and not storms[item] then
				make(item, body)
			end
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				task.spawn(look, item)
			end
			folder.ChildAdded:Connect(look)
		end
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	RunService.Stepped:Connect(pose)
	RunService:BindToRenderStep("Storms", Enum.RenderPriority.Camera.Value - 5, function(dt) -- whoever it whirls is there before the camera looks at them
		for model, storm in storms do
			if model:IsDescendantOf(workspace) and storm.body.Parent then
				draw(storm, dt)
			else
				drop(storm)
			end
		end
		if next(storms) or next(flights) then
			carry(workspace:GetServerTimeNow())
		end
	end)
end

return StormController
