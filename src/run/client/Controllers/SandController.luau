--!strict
-- Flying sand in the desert: the storm around you, and what a spade throws. The story, the colours and the beats are in vfx/DesertStorm.
-- OpenActs on the server decides when a storm comes and who digs. This only shows it, and nothing of it is seen indoors.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Weather = require(Client:WaitForChild("Weather"))

local SandController = {}

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local OCHRE, PALE, DAMP, GOLD, SCORPION = Color3.fromHex("DDA868"), Color3.fromHex("FBEBCD"), Color3.fromHex("8A5C36"), Color3.fromHex("FFC24A"), Color3.fromHex("4A1E16")
local WARN = 6 -- seconds of warning, see Places
local GUST = 4 -- seconds from one gust to the next
local SWING = 0.42 -- and from one throw of the spade to the next
local COMES, PASSES, WIDE = 4, 1.6, 170 -- the wall is seen this long before it hits, needs this long to roll over you, and is this wide
local UPWIND = 46 -- how far away the sand starts to fly
local N, S, K, V = NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new, Vector3.new
local random = Random.new()
local map: Instance?

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = { workspace.Terrain }
local function floorAt(x: number, y: number, z: number): (Vector3?, Vector3?)
	local hit = workspace:Raycast(V(x, y + 40, z), V(0, -110, 0), ground)
	return hit and hit.Position, hit and hit.Normal
end

local function few(): boolean -- phones and people who asked for less movement
	return Ui.calm() or UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function emitter(parent: Instance, art: string, props: { [string]: any }): ParticleEmitter
	local item = Instance.new("ParticleEmitter") :: any
	item.Texture, item.Rate, item.LightInfluence, item.EmissionDirection, item.Color = Art.of(`{art}.png`), 0, 0.35, Enum.NormalId.Front, ColorSequence.new(OCHRE)
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

-- Storm -----------------------------------------------------------------------------------------------------------

type Snake = { part: Part, decal: Decal, at: number, lasts: number, x: number, z: number, speed: number }
type Storm = { box: Part, low: Part, wall: Part, heaps: ParticleEmitter, filled: boolean, streaks: ParticleEmitter, banks: ParticleEmitter, papers: ParticleEmitter, front: ParticleEmitter, frontLeft: ParticleEmitter, pale: ParticleEmitter, snakes: { Snake }, loop: AudioPlayer, gust: number, roof: number, under: boolean, share: number }
local storm: Storm?

local function invisible(name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = name, size, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = workspace
	return part
end

local function rise(): Storm
	local box, low, wall = invisible("Sand", V(96, 20, 4)), invisible("SandLow", V(80, 3, 4)), invisible("SandWall", V(WIDE, 22, 12))
	-- Lit billows that turn over themselves, filmed in 3D. They are hardly turned, so the light always comes from the same side.
	local film = { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookStartRandom = true, FlipbookBlendFrames = true, FlipbookFramerate = N(9, 14), Rotation = N(-14, 14) }
	local function billow(parent: Instance, props: { [string]: any }): ParticleEmitter
		for key, value in film :: { [string]: any } do
			props[key] = value
		end
		local item = emitter(parent, "FxBillow", props)
		item.Texture = Art.either("FxBillow.png", "FxDustPuff.png")
		return item
	end
	local gust = { Size = S({ K(0, 9), K(0.3, 17, 3), K(1, 25, 4) }), Lifetime = N(1.3, 1.7), Speed = N(52, 60), Transparency = S({ K(0, 1), K(0.2, 0.25), K(0.65, 0.35), K(1, 1) }), Color = ColorSequence.new(PALE), Rotation = N(-8, 8), SpreadAngle = Vector2.new(2, 1) }
	local new: Storm = {
		box = box, low = low, wall = wall, filled = false,
		heaps = billow(wall, { Size = S(44, 9), Lifetime = N(COMES + PASSES + 0.4), Speed = N(0), LockedToPart = true, Transparency = S({ K(0, 1), K(0.16, 0.06), K(0.8, 0.12), K(1, 1) }), Squash = S(-0.15) }),
		streaks = emitter(box, "FxStreak", { Size = S({ K(0, 0.3, 0.15), K(1, 0.45, 0.2) }), Squash = S(-3), Orientation = Enum.ParticleOrientation.VelocityParallel, Lifetime = N(0.7, 1.1), Speed = N(88, 120), SpreadAngle = Vector2.new(3, 3), Transparency = S({ K(0, 1), K(0.15, 0.35), K(0.8, 0.45), K(1, 1) }), Color = ColorSequence.new(PALE, OCHRE) }),
		banks = billow(box, { Size = S({ K(0, 16, 4), K(1, 31, 6) }), Lifetime = N(2.4, 3.4), Speed = N(26, 38), SpreadAngle = Vector2.new(4, 2), Transparency = S({ K(0, 1), K(0.25, 0.5), K(0.7, 0.62), K(1, 1) }) }),
		papers = emitter(box, "SandPaper", { Size = S(1.1), Lifetime = N(2.2, 2.8), Speed = N(34, 46), SpreadAngle = Vector2.new(9, 9), Rotation = N(0, 360), RotSpeed = N(-420, 420), Color = ColorSequence.new(Color3.fromHex("F4E8D0")), LightInfluence = 0.8, Squash = S({ K(0, 0), K(0.2, -0.7), K(0.45, 0.3), K(0.7, -0.5), K(1, 0.2) }) }),
		front = emitter(low, "SandGust", gust), frontLeft = emitter(low, "SandGustLeft", gust),
		pale = emitter(low, "SandBank", { Size = S({ K(0, 8, 2), K(1, 18, 4) }), Lifetime = N(1.2, 1.7), Speed = N(48, 60), SpreadAngle = Vector2.new(3, 3), Rotation = N(-40, 40), Transparency = S({ K(0, 1), K(0.2, 0.45), K(0.6, 0.6), K(1, 1) }), Color = ColorSequence.new(PALE) }),
		snakes = {}, loop = Sfx.make("StormLoop", 0), gust = 0, roof = 0, under = false, share = 0,
	}
	for i = 1, if few() then 5 else 11 do
		local part = invisible("SandSnake", V(15, 0.05, 3.4))
		local decal = Instance.new("Decal")
		decal.Texture, decal.Face, decal.Transparency, decal.Color3, decal.Parent = Art.of("SandSnake.png"), Enum.NormalId.Top, 1, Color3.fromRGB(510, 380, 268), part -- brighter than white, or it is darker than the sand
		new.snakes[i] = { part = part, decal = decal, at = -1, lasts = 0, x = 0, z = 0, speed = 0 }
	end
	new.loop.Looping = true
	new.loop:Play()
	storm = new
	return new
end

local function settle()
	local old = storm
	if old then
		storm = nil
		for _, snake in old.snakes do
			snake.part:Destroy()
		end
		old.box:Destroy()
		old.low:Destroy()
		old.wall:Destroy()
		old.loop:Destroy()
	end
end

-- Thin snakes of sand run over the ground, up and down every dune.
local function creep(now: Storm, t: number, eye: Vector3, wind: Vector3, strong: number, dt: number)
	local side = V(-wind.Z, 0, wind.X)
	for _, snake in now.snakes do
		local age = t - snake.at
		if age > snake.lasts then
			if strong > 0.03 and random:NextNumber() < dt * 1.5 then
				local from = eye - wind * random:NextNumber(4, 34) + side * random:NextNumber(-30, 30)
				snake.at, snake.lasts, snake.x, snake.z, snake.speed = t, random:NextNumber(1.4, 2.4), from.X, from.Z, random:NextNumber(12, 18) + 16 * strong
			else
				snake.decal.Transparency = 1
			end
			continue
		end
		snake.x += wind.X * snake.speed * dt
		snake.z += wind.Z * snake.speed * dt
		local at, up = floorAt(snake.x, eye.Y, snake.z)
		if at and up then
			local along = wind - up * wind:Dot(up)
			snake.part.CFrame = CFrame.fromMatrix(at + up * 0.1 + side * math.sin(t * 5 + snake.speed) * 0.25, along.Unit, up) -- the picture runs along X
			local share = age / snake.lasts
			snake.decal.Transparency = 1 - 0.8 * math.min(1, share * 5, (1 - share) * 3) * math.clamp(0.35 + strong, 0, 1)
		end
	end
end

local function blow(dt: number)
	local here = map
	local starts = here and here:GetAttribute("StormAt") :: number?
	if not here or not starts then
		if storm then
			settle()
		end
		return
	end
	if not storm then
		Sfx.play("StormSiren", 0.5)
	end
	local now = storm or rise()
	local lasts = (here:GetAttribute("StormLasts") :: number?) or 20
	local t = workspace:GetServerTimeNow()
	local since = t - starts
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame.Position
	local wind = ((here:GetAttribute("StormWind") :: Vector3?) or V(1, 0, 0)).Unit
	if t >= now.roof then
		now.roof = t + 0.25
		local me = Players.LocalPlayer.Character
		local rules = RaycastParams.new()
		rules.FilterDescendantsInstances = if me then { me } else {}
		local over = workspace:Raycast(eye + V(0, 0.5, 0), V(0, 34, 0), rules)
		now.under = over ~= nil or Weather.Inside > 0.5 -- the roof of the tomb is higher than this looks
	end
	-- Buildup before it hits, the storm itself, and the way out of it.
	local build, full = math.clamp((since + WARN) / WARN, 0, 1), if since >= 0 then math.clamp((lasts - since) / 2.5, 0, 1) else 0
	now.share += ((if now.under then 0 else 1) - now.share) * math.min(1, dt * 6)
	local open, much = now.share, (if few() then 0.5 else 1) * Obey.look().particles
	local at = eye - wind * UPWIND
	now.box.CFrame = CFrame.lookAlong(at + V(0, 6, 0), wind)
	local low = floorAt(at.X, eye.Y, at.Z)
	now.low.CFrame = CFrame.lookAlong(V(at.X, (if low then low.Y else eye.Y - 6) + 6, at.Z), wind)
	now.streaks.Rate = 95 * full * open * much
	now.banks.Rate = (2.2 * build * build * (if full > 0 then 0 else 1) + 8 * full) * open * much
	-- The wall itself: it stands at the horizon four seconds before, comes straight at you and rolls over you as the storm hits.
	if since >= -COMES and since < PASSES then
		if not now.filled then
			now.filled = true
			now.heaps:Emit(math.max(14, math.ceil(26 * much)))
		end
		local away = UPWIND * 2.6 * math.clamp(-since / COMES, -PASSES / COMES, 1)
		local foot = eye - wind * away
		now.wall.CFrame = CFrame.lookAlong(V(foot.X, (if low then low.Y else eye.Y - 6) + 19, foot.Z), wind);
		(now.heaps :: any).LocalTransparencyModifier = 1 - open * math.clamp(0.4 + math.abs(away) / 34, 0, 1) -- thinner around your own eyes
	elseif since >= PASSES and now.filled then
		now.filled = false
		now.heaps:Clear()
	end
	now.papers.Rate = 1.6 * full * open * much
	creep(now, t, eye, wind, (if since < 0 then build * 0.8 else full) * open, dt)
	now.loop.Volume = (0.25 * build * (if since < 0 then 1 else 0) + 0.85 * full) * (0.3 + 0.7 * open)
	-- One pale front, once when it hits and then every few seconds.
	if since >= 0 and since < lasts - 3 and t >= now.gust and not Ui.calm() then
		local first = now.gust == 0
		now.gust = t + GUST * random:NextNumber(0.8, 1.3)
		if open > 0.5 then
			local curl = if wind:Dot(camera.CFrame.RightVector) >= 0 then now.front else now.frontLeft
			curl:Emit(if first then 5 else 3)
			now.pale:Emit(if first then 9 else 5)
		end
	end
end

-- Spade -----------------------------------------------------------------------------------------------------------

-- One throw. way: where the sand flies to. big: the last one is twice as much.
local function toss(at: Vector3, way: Vector3, big: number)
	local camera = workspace.CurrentCamera
	if (camera.CFrame.Position - at).Magnitude > 130 then
		return
	end
	local half = if Ui.calm() then 0.5 else 1
	local hold = Instance.new("Attachment")
	hold.Name, hold.Parent = "SandToss", workspace.Terrain
	hold.WorldCFrame = CFrame.lookAlong(at + V(0, 0.6, 0), (way + V(0, 1.15, 0)).Unit)
	local right = way:Dot(camera.CFrame.RightVector) >= 0
	emitter(hold, if right then "SandThrow" else "SandThrowLeft", { Size = S({ K(0, 2.4 * big), K(0.5, 6 * big), K(1, 7 * big) }), Lifetime = N(0.42, 0.5), Speed = N(9, 11), Drag = 2, Transparency = S({ K(0, 0.1), K(0.55, 0.25), K(1, 1) }), Color = ColorSequence.new(OCHRE), LightInfluence = 0.8, RotSpeed = if right then N(30, 50) else N(-50, -30) }):Emit(1)
	emitter(hold, "SandClod", { Size = S({ K(0, 0.55 * big, 0.3), K(1, 0.35, 0.15) }), Lifetime = N(0.7, 1), Speed = N(13, 24), SpreadAngle = Vector2.new(13, 13), Acceleration = V(0, -58, 0), Rotation = N(0, 360), RotSpeed = N(-300, 300), Color = ColorSequence.new(DAMP), LightInfluence = 1 }):Emit(math.ceil(9 * big * half))
	emitter(hold, "SandClod", { Size = S(0.14, 0.05), Lifetime = N(0.6, 0.95), Speed = N(12, 25), SpreadAngle = Vector2.new(20, 20), Acceleration = V(0, -52, 0), Color = ColorSequence.new(OCHRE), LightInfluence = 0.9 }):Emit(math.ceil(20 * big * half))
	Fx.Step(at, 0.25 * big)
	task.delay(1.4, hold.Destroy, hold)
end

local function aside(who: Player): Vector3
	local character = who.Character
	local root = character and character.PrimaryPart
	local look = if root then root.CFrame.LookVector else V(0, 0, 1)
	return (V(-look.Z, 0, look.X) - look * 0.35).Unit
end

local function dig(who: Player)
	local at = who:GetAttribute("Digging") :: Vector3?
	if not at then
		return
	end
	Sfx.at(at, "SandDig", 0.8, 90)
	while who.Parent and who:GetAttribute("Digging") == at do
		toss(at, aside(who), 1)
		task.wait(SWING)
	end
end

-- What was in the ground. Yellow only when something was found, dark dots that run off for scorpions.
local found: { [string]: (Vector3) -> () } = {}
local function glint(at: Vector3)
	local hold = Instance.new("Attachment")
	hold.Name, hold.Parent = "SandGlint", workspace.Terrain
	hold.WorldPosition = at + V(0, 0.4, 0)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = GOLD, 12, 3, false, hold
	emitter(hold, "FxStar", { EmissionDirection = Enum.NormalId.Top, Size = S({ K(0, 0), K(0.25, 1.3, 0.5), K(1, 0) }), Lifetime = N(0.5, 1), Speed = N(5, 10), SpreadAngle = Vector2.new(38, 38), Drag = 3, RotSpeed = N(-90, 90), LightEmission = 1, LightInfluence = 0, Brightness = 2, Color = ColorSequence.new(GOLD) }):Emit(7)
	game:GetService("TweenService"):Create(light, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Brightness = 0 }):Play()
	task.delay(1.3, hold.Destroy, hold)
end
found.Loot = glint
function found.Chest(at)
	glint(at)
	Sfx.at(at, "LootThud", 1, 110, 0.8)
end
function found.Nest(at)
	local hold = Instance.new("Attachment")
	hold.Name, hold.Parent = "SandNest", workspace.Terrain
	hold.WorldPosition = at + V(0, 0.5, 0)
	for turn = 0, 5 do
		local way = CFrame.Angles(0, turn * math.pi / 3 + random:NextNumber(-0.3, 0.3), 0)
		local leg = Instance.new("Attachment")
		leg.Parent, leg.WorldCFrame = workspace.Terrain, CFrame.new(hold.WorldPosition) * way
		emitter(leg, "SandClod", { Size = S({ K(0, 0.5), K(0.8, 0.45), K(1, 0) }), Lifetime = N(0.7, 1.1), Speed = N(9, 15), SpreadAngle = Vector2.new(9, 2), Color = ColorSequence.new(SCORPION), LightInfluence = 1 }):Emit(3)
		task.delay(1.4, leg.Destroy, leg)
	end
	task.delay(1.4, hold.Destroy, hold)
end

local function mound(part: Instance)
	if not part:IsA("BasePart") or part:GetAttribute("Gadget") ~= "Dig" then
		return
	end
	part:GetAttributeChangedSignal("Dug"):Connect(function()
		local what = part:GetAttribute("Dug") :: string?
		if what then
			toss(part.Position, V(random:NextNumber(-1, 1), 0, random:NextNumber(-1, 1)).Unit, 1.5)
			if found[what] then
				found[what](part.Position)
			end
		end
	end)
end

function SandController.Start()
	local function enter(item: Instance)
		if item.Name == "ContractMap" then
			map = item
		end
	end
	for _, item in workspace:GetChildren() do
		enter(item)
	end
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(item)
		if item == map then
			map = nil
			settle()
		end
	end)
	CollectionService:GetInstanceAddedSignal("PlaceGadget"):Connect(mound)
	for _, item in CollectionService:GetTagged("PlaceGadget") do
		mound(item)
	end
	local function meet(who: Player)
		who:GetAttributeChangedSignal("Digging"):Connect(function()
			dig(who)
		end)
	end
	Players.PlayerAdded:Connect(meet)
	for _, who in Players:GetPlayers() do
		meet(who)
	end
	RunService.PreRender:Connect(blow)
end

return SandController
