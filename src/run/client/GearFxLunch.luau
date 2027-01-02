--!strict
-- The lunch break, see vfx/GearLunch/BRIEF.md. Moment 0 is when time stops. What lasts hangs on one unseen part in workspace.GearWorld, so that
-- whoever comes later sees the same. Everything inside the ball turns steel blue, and nothing outside it, see Still. Whoever stopped the time
-- keeps its colours, and so does the clock.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))
local Rules = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("LunchRules"))
local Still = require(Client:WaitForChild("Still"))

local GearFxLunch = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local BRASS, IVORY, STEEL, SLATE, CREAM = Color3.fromHex("B98232"), Color3.fromHex("FFF1CF"), Color3.fromHex("2F567C"), Color3.fromHex("3B3937"), Color3.fromHex("FFF1D2")
local GOLD, UMBER, INK, BLUE = Color3.fromHex("FFC24D"), Color3.fromHex("7A4512"), Color3.fromHex("2A1F17"), Color3.fromHex("9CCBF2")
local AMBER, EMBER = Color3.fromHex("E07A12"), Color3.fromHex("DB6A0A") -- neon comes out brighter and yellower than these
local NIGHT = Color3.fromHex("17325E")
local BEGINS = Rules.Hit -- seconds between the press and the stop
local STILL = -0.25 -- nothing moves any more, not even the light
local WAVE = 0.25 -- the wall of light from the middle to its edge
local SPLITS, GONE = 1, 1.1 -- seconds before the end in which the glass gives way, and after it until all is put away
local RISE = 0.14 -- until the dial stands
local EATS = 2
local REACH = Rules.Reach -- of the ball
local BACK = 0.24 -- seconds until the ball has shrunk away, then the glass bursts
local HIGH = 5.2 -- the middle of the dial over the floor as it was built, 11 wide. Its foot stands in the ground
local TOWER = 2.1 -- and so many times larger where there is room
local RINGS = { -- the three clock rings round the ball: how they lie, how large, which way they run
	{ lie = A(0.30, 0, 0.16), size = 1.0, way = 1 }, { lie = A(1.18, 0.5, 0.2), size = 1.018, way = -1 }, { lie = A(-0.5, 0.9, 1.02), size = 1.036, way = 1 },
}
local CLOSE = -0.9 -- until then the film shows the clockwork
local LOCKS = 0.42 -- until the rings stand still
local FILM = 0.75 -- seconds after the moment in which whoever did it still sees it from outside
-- The works at the foot of the dial: which wheel, where on the dial, how large, which way
local WORKS = { { "GearLunchWheelA", -5.3, -4.1, 2.1, 1 }, { "GearLunchWheelB", -7.9, -4.9, 2.3, -1.6 }, { "GearLunchWheelA", 5.9, -4.5, 1.7, -1 }, { "GearLunchWheelB", 4.0, -5.2, 2.6, 1.3 } } :: { { any } }
-- Bent over the watch, and then it is held up
local WINDS = {
	Root = CF(0, -0.35, 0) * A(-0.10, 0.25, 0), Waist = A(-0.35, 0.2, 0), Neck = A(-0.25, -0.35, 0),
	LeftHip = A(0.55, 0, -0.16), RightHip = A(0.25, 0, 0.18), LeftKnee = A(-0.8, 0, 0), RightKnee = A(-0.75, 0, 0), LeftAnkle = A(0.3, 0, 0.1), RightAnkle = A(0.4, 0, -0.1),
	LeftShoulder = A(0.9, 0, 0.35), RightShoulder = A(1.05, 0, -0.3), LeftElbow = A(1.1, 0, 0), RightElbow = A(1.25, 0, 0),
} :: Poses.Pose
local HOLDS = {
	Root = CF(0, -0.45, 0) * A(0.06, -0.35, 0), Waist = A(0.16, 0.25, 0.05), Neck = A(0.1, 0.1, 0),
	LeftHip = A(0.75, 0, -0.30), RightHip = A(-0.25, 0, 0.34), LeftKnee = A(-0.95, 0, 0), RightKnee = A(-0.45, 0, 0), LeftAnkle = A(0.2, 0, 0.25), RightAnkle = A(0.5, 0, -0.3),
	LeftShoulder = A(-0.55, 0, -0.55), RightShoulder = A(2.95, 0, 0.12), LeftElbow = A(1.3, 0, 0), RightElbow = A(0.12, 0, 0),
} :: Poses.Pose
local EMITTERS, STEPS = 90, 14
local span, soft, out, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.keys, Fx.roll

-- The pieces of the glass: where the middle of each lies on the dial. Three turns of these four fill it. From scripts/blender/gear/lunch.py
local GLASS = { A = Vector2.new(1.065, 0.629), B = Vector2.new(1.152, 3.193), C = Vector2.new(2.901, 1.669), D = Vector2.new(3.283, -0.662) }

GearFxLunch.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxLunch.Eat = function(_: Player, _: number) end -- half a sandwich for the hand, set by GearShow

type Shard = { model: Fx.Model, home: Vector2, turn: number, seed: number }
type Break = {
	cast: Fx.Cast, name: string, by: number, at: Vector3, face: Vector3, begins: number, stops: number, reach: number, part: BasePart?,
	over: number?, whole: boolean, caught: { [Instance]: boolean }, ate: boolean,
}
local breaks: { [string]: Break } = {}

-- What stands still while it lasts -----------------------------------------------------------------------------------------------------------

-- Flames, smoke and rain near by. Looked for early, because that takes longer than the moment itself may.
local function burning(middle: Vector3, reach: number): { ParticleEmitter }
	local list: { ParticleEmitter } = {}
	for _, item in workspace:GetDescendants() do
		if #list >= EMITTERS then
			break
		elseif item:IsA("ParticleEmitter") and item.Enabled and item.TimeScale > 0 then
			local on = item.Parent
			local at = if on and on:IsA("BasePart") then on.Position elseif on and on:IsA("Attachment") then on.WorldPosition else nil
			if at and (at - middle).Magnitude <= reach then
				table.insert(list, item)
			end
		end
	end
	return list
end
-- They hang in the air. Gives back how to let them go.
local function hold(list: { ParticleEmitter }): () -> ()
	local held: { { item: ParticleEmitter, was: number, color: ColorSequence } } = {}
	for _, item in list do
		if item.Parent then
			table.insert(held, { item = item, was = item.TimeScale, color = item.Color })
			item.TimeScale, item.Color = 0, ColorSequence.new(BLUE)
		end
	end
	return function()
		for _, one in held do
			if one.item.Parent then
				one.item.TimeScale, one.item.Color = one.was, one.color
			end
		end
	end
end

-- In the middle of a step.
local function pause(character: Model): () -> ()
	local held: { { track: AnimationTrack, was: number } } = {}
	local human = character:FindFirstChildOfClass("Humanoid")
	local mover = human and human:FindFirstChildOfClass("Animator")
	for _, track in if mover then mover:GetPlayingAnimationTracks() else {} do
		table.insert(held, { track = track, was = track.Speed })
		track:AdjustSpeed(0)
	end
	return function()
		for _, one in held do
			one.track:AdjustSpeed(one.was)
		end
	end
end

-- Nobody can give clothes another picture, so people get the blue laid over them.
local function steel(character: Model): () -> ()
	local glow = Instance.new("Highlight")
	glow.Name, glow.FillColor, glow.FillTransparency, glow.OutlineColor, glow.OutlineTransparency = "GearLunch", STEEL, 0.3, CREAM, 0.4
	glow.DepthMode, glow.Adornee, glow.Parent = Enum.HighlightDepthMode.Occluded, character, character
	return function()
		glow:Destroy()
	end
end

-- From where a picture of the film is taken: the first direction with enough room and nobody in front of the lens, or the one with the most.
local AROUND = { -0.45, 0.45, -1, 1, -1.7, 1.7, 2.6, -2.6, 0 }
type Side = { way: Vector3, far: number }
local function side(from: Vector3, face: Vector3, far: number, high: number): Side
	local best: Side = { way = face, far = 2 }
	local map = workspace:FindFirstChild("ContractMap")
	for _, turn in AROUND do
		local way = CFrame.Angles(0, turn, 0):VectorToWorldSpace(face)
		local hit = Fx.ray(from, way * far + UP * high)
		local free = if hit then math.max(2, hit.Distance - 2) else far
		for _, body in if map then map:GetChildren() else {} do
			if body:IsA("Model") and body:GetAttribute("Creature") then
				local gap = (body:GetPivot().Position - from) * FLAT
				local along = gap:Dot(way)
				if along > 2 and along < far + 4 and (gap - way * along).Magnitude < 4.5 then
					free = math.min(free, far * 0.45)
				end
			end
		end
		if free > best.far + 0.5 then
			best = { way = way, far = free }
		end
		if free >= far then
			break
		end
	end
	return best
end

-- The short film for whoever does it: the works of the watch, the body among the rings, and the whole ball from outside, or from the far end of
-- the room. sides: where the last two are taken from, chosen once. roof: how high the room is.
local function film(t: number, root: BasePart, face: Vector3, eyes: CFrame?, sides: { Side }, roof: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local at, look, field = root.Position, root.Position, 60
	if t < CLOSE then
		at = root.Position + UP * 1.6 + face -- the clock itself hangs before this view, see below
		look, field = at + face * 3 - UP * 0.5 + face:Cross(UP) * 0.8, 40
	elseif t >= FILM and eyes then -- already in the own eyes, while Roblox still moves the view there
		camera.CFrame, camera.FieldOfView, camera.Focus = eyes, field, eyes * CF(0, 0, -2)
		return
	elseif t < 0 then
		sides[1] = sides[1] or side(root.Position, face, 12.5, -1.6)
		local one = sides[1]
		at, look, field = root.Position + one.way * (one.far - 2.5 * soft(span(t, CLOSE, 0)) * math.min(1, one.far / 12)) - UP * 1.6, root.Position + UP * 2.6, 62
	else
		local far, high = 54, 18
		if roof < 34 then -- indoors something always hangs in the way from further off
			far, high = 17, math.min(4, roof - 5)
		end
		sides[2] = sides[2] or side(root.Position, face, far, high)
		local one = sides[2]
		local back = if far < 20 then 0.88 + 0.12 * out(span(t, 0, FILM), 2) else 0.3 + 0.7 * soft(span(t, 0.16, 0.5)) -- near the blow, and then it runs away from the growing ball
		at, look, field = root.Position + (one.way * one.far + UP * high * one.far / far) * back, root.Position + UP * math.min(8, roof * 0.25), if one.far < 40 then 84 else 68
	end
	camera.CameraType, camera.CFrame, camera.FieldOfView = Enum.CameraType.Scriptable, CFrame.lookAt(at, look), field
	camera.Focus = CFrame.new(look)
end

local function key(by: number): string
	return `Lunch {by}`
end

local function start(given: { at: Vector3, by: number, face: Vector3, pressed: number, begins: number, stops: number, reach: number, part: BasePart?, fixed: boolean? }): Break
	local calm, heard = Fx.calm(), GearFxLunch.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local name, by = key(given.by), Players:GetPlayerByUserId(given.by)
	local me = Players.LocalPlayer
	local mine = me ~= nil and given.by == me.UserId
	local pace = math.max(0.3, given.begins - given.pressed) / BEGINS
	local now: Break = nil :: any
	local cast: Fx.Cast
	local lit: Model
	local undo: { () -> () } = {} -- what has to run again
	local stopped = false
	local flames: { ParticleEmitter } = {}

	-- Shines on its own, and stays ivory where everything is blue
	local function glowing(color: Color3, share: number, line: Color3?): Model
		local home, glow = Instance.new("Model"), Instance.new("Highlight")
		home.Name, home.Parent = "Lit", cast.folder
		glow.FillColor, glow.FillTransparency, glow.OutlineTransparency, glow.DepthMode, glow.Adornee, glow.Parent = color, 1 - share, if line then 0.15 else 1, Enum.HighlightDepthMode.Occluded, home, home
		glow.OutlineColor = line or color
		return home
	end
	local function bring(model: string, size: Vector3, color: Color3, home: Instance?): Fx.Model
		local new = Fx.model(cast, model) or Fx.plain(cast, { { "Bit", size, Vector3.zero, color } }, size)
		for _, piece in new.pieces do
			piece.centre = piece.centre or Vector3.zero
			piece.part.Parent = home or cast.folder
		end
		Fx.hide(new)
		return new
	end

	local function burns(model: Fx.Model, color: Color3) -- a Highlight does not show through the ball, so this glows by itself
		for _, piece in model.pieces do
			local part = piece.part
			if part:IsA("MeshPart") then
				part.TextureID = ""
			end
			part.Color, part.Material = color, Enum.Material.Neon
		end
	end

	local sweeps: { Fx.Model } = {}
	local figures: Fx.Model, wall: Fx.Model, dome: Part, shade: Part
	local hoops: { Fx.Model }, panes: { Fx.Model }, steps: { { model: Fx.Model, at: number, lies: CFrame } } = {}, {}, {}
	local leads: Fx.Model, crown: Fx.Model, clods: Fx.Model, seam: Fx.Model, bolt: Fx.Model, star: Fx.Model, pointer: Fx.Model
	local gold: Model, hot: Model
	local filming, shown = false, false -- the film is on, it has been on
	local eyes: CFrame?, controls: any = nil, nil
	local hidden: { ScreenGui } = {}
	local sides: { Side } = {}
	local trod: Vector3?, foot = nil, 1
	local warm: Attachment, lamp: PointLight
	local field: Still.Field?
	local floors: { Fx.Model } = {}
	local dial: Fx.Model, long: Fx.Model, short: Fx.Model
	local wheels: { { model: Fx.Model, at: Vector2, size: number, way: number, deep: number } } = {}
	local shards: { Shard } = {}
	local knock: PointLight
	local ground = Fx.ground(given.at).color
	local room: { high: number, behind: number }? = nil

	local function build()
		flames = if calm then {} else burning(given.at, given.reach)
		lit, gold = glowing(IVORY, 0.9), glowing(GOLD, 0.55, UMBER)
		hot = glowing(Color3.fromHex("FFA51F"), 0.34, Color3.fromHex("4A2A0C"))
		figures = bring("GearLunchFigures", V(15, 0.05, 15), GOLD, gold)
		pointer = bring("GearLunchLong", V(0.5, 4.4, 0.2), GOLD, gold)
		burns(figures, AMBER)
		burns(pointer, AMBER)
		for i = 1, if calm then 0 elseif lite then 2 else 3 do
			sweeps[i] = bring("GearLunchSweep", V(8, 1.2, 13), GOLD, gold) -- with a dark edge, or light cannot be seen on bright sand
		end
		if not calm then
			wall, seam = bring("GearLunchWall", V(21, 6.7, 21), IVORY), bring("GearLunchWall", V(21, 6.7, 21), GOLD)
			burns(wall, AMBER)
			burns(seam, EMBER)
			star, bolt = bring("GearLunchStar", V(15, 14, 0.1), IVORY, lit), bring("GearLunchBolt", V(8.5, 10, 0.05), IVORY, lit)
			crown, clods = bring("GearLunchCrown", V(21, 1.3, 21), SLATE), bring("GearLunchClods", V(0.1, 0.1, 0.1), SLATE)
			leads = bring("GearLunchLeads", V(18, 6.3, 18), BRASS, hot)
			for i = 1, 8 do
				steps[i] = { model = bring("GearLunchStep", V(0.6, 0.05, 1.5), GOLD, gold), at = -math.huge, lies = CFrame.identity }
				burns(steps[i].model, AMBER)
			end
			for i, letter in { "A", "B", "C" } do
				panes[i] = bring("GearLunchPane" .. letter, V(0.1, 0.1, 0.1), NIGHT)
				floors[i + 3] = bring("GearLunchFloor" .. letter, V(16, 0.9, 16), SLATE)
				floors[i] = bring("GearLunchFloor" .. letter, V(16, 0.9, 16), SLATE)
				for _, piece in floors[i].pieces do
					piece.part.Color = piece.part.Color:Lerp(ground, 0.25)
				end
			end
		end
		for i = 1, if calm then 1 else 3 do
			hoops[i] = bring("GearLunchHoop", V(20.3, 1.3, 20.3), BRASS, hot)
		end
		shade = Instance.new("Part") -- seen only from outside: it is darker in there
		shade.Name, shade.Shape, shade.Material, shade.Color, shade.Anchored, shade.CanCollide, shade.CanQuery, shade.CanTouch, shade.CastShadow = "Shade", Enum.PartType.Ball, Enum.Material.SmoothPlastic, NIGHT, true, false, false, false, false
		shade.Transparency, shade.Parent = 1, cast.folder
		dome = Instance.new("Part")
		dome.Name, dome.Shape, dome.Material, dome.Color, dome.Anchored, dome.CanCollide, dome.CanQuery, dome.CanTouch, dome.CastShadow = "Dome", Enum.PartType.Ball, Enum.Material.ForceField, BLUE, true, false, false, false, false
		dome.Transparency, dome.Parent = 1, cast.folder
		dial = bring("GearLunchDial", V(11, 11, 1), BRASS)
		long, short = bring("GearLunchLong", V(0.5, 4.4, 0.2), BRASS), bring("GearLunchShort", V(0.7, 3.2, 0.2), BRASS)
		for _, hand in { long, short } do -- brass on an old brass clock cannot be read
			for _, piece in hand.pieces do
				local part = piece.part
				if part:IsA("MeshPart") then
					part.TextureID = ""
				end
				part.Color = INK
			end
		end
		for i, row in { { "GearLunchWheelA", -0.95, 0.75, 1, 1 }, { "GearLunchWheelB", 1.02, 1.28, 1, -1.77 }, { "GearLunchWheelA", 0.98, -0.72, 0.86, -1 }, { "GearLunchWheelB", -0.9, -1.35, 0.9, 1.6 } } :: { { any } } do
			if not lite or i <= 2 then
				table.insert(wheels, { model = bring(row[1], V(2, 2, 0.4), BRASS), at = Vector2.new(row[2], row[3]), size = row[4], way = row[5], deep = 0.25 })
			end
		end
		for i, row in WORKS do
			if not calm and (not lite or i % 2 == 1) then
				table.insert(wheels, { model = bring(row[1], V(2, 2, 0.4), BRASS), at = Vector2.new(row[2], row[3]), size = row[4], way = row[5] * 0.5, deep = -0.5 - 0.5 * (i % 2) })
			end
		end
		for turn = 0, if calm then -1 else 2 do
			for i, letter in { "A", "B", "C", "D" } do
				local shard = bring("GearLunchGlass" .. letter, V(2, 2.5, 0.2), CREAM)
				local a, home = math.rad(-120 * turn), (GLASS :: any)[letter] :: Vector2
				table.insert(shards, { model = shard, home = Vector2.new(home.X * math.cos(a) - home.Y * math.sin(a), home.X * math.sin(a) + home.Y * math.cos(a)), turn = -a, seed = turn * 4 + i })
			end
		end
		knock = Fx.light(cast, IVORY, 46)
		warm, lamp = Fx.spot(cast, CF(given.at)), Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = GOLD, 18, 0, false, warm
	end

	-- Everything that was running stops, for whoever sees it from inside or from outside.
	local function halt()
		stopped = true
		if field then
			Still.centre(field, now.at)
		end
		table.insert(undo, hold(flames))
	end
	local function go()
		for _, act in undo do
			act()
		end
		table.clear(undo)
		for body in now.caught do
			if body:IsA("Model") then
				Fx.Shown[body] = nil
			end
		end
	end

	-- The short film for whoever does it. Whatever ends it, the camera, the controls and the look go back to them.
	local function cut()
		if not filming then
			return
		end
		filming = false
		local camera = workspace.CurrentCamera
		if camera then
			camera.CameraType = Enum.CameraType.Custom
			camera.CFrame = eyes or camera.CFrame
		end
		if me then
			me:SetAttribute("GearFilm", nil)
		end
		for _, gui in hidden do
			gui.Enabled = true
		end
		table.clear(hidden)
		if controls then
			controls:Enable()
			controls = nil
		end
	end
	local function shoot(p: number, root: BasePart)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		if not shown then
			shown = true
			if p > -BEGINS * 0.6 or camera.CameraType == Enum.CameraType.Scriptable or me:GetAttribute("InCinematic") then -- too late, or something else has the camera
				return
			end
			filming, eyes = true, camera.CFrame
			local screens = me:FindFirstChildOfClass("PlayerGui")
			for _, gui in if screens then screens:GetChildren() else {} do
				if gui:IsA("ScreenGui") and gui.Enabled then
					gui.Enabled = false
					table.insert(hidden, gui)
				end
			end
			me:SetAttribute("GearFilm", true)
			pcall(function()
				controls = (require :: any)((me :: any).PlayerScripts:FindFirstChild("PlayerModule")):GetControls()
				controls:Disable()
			end)
		end
		if filming then
			film(p, root, now.face, eyes, sides, if room then room.high else 43)
			if p >= FILM then
				me:SetAttribute("GearFilm", nil)
			end
			for _, part in (root.Parent :: Instance):GetDescendants() do -- the own body is hidden from the own eyes
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = if p < CLOSE or p >= FILM then 1 else 0
				end
			end
		end
	end

	cast = Fx.start(name, given.begins, given.stops - given.begins + GONE, function(t)
		if not figures then
			build()
		end
		if not field and t >= -0.55 * pace and t < given.stops - given.begins then
			field = Still.field(now.at, given.reach, cast.folder)
		end
		local camera = workspace.CurrentCamera
		local root = by and by.Character and by.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if t < 0 and root then -- it goes along until it happens
			now.at, now.face = root.Position, if (root.CFrame.LookVector * FLAT).Magnitude > 0.1 and not given.fixed then (root.CFrame.LookVector * FLAT).Unit else now.face
		end
		local floor = now.at - UP * 2.95
		local hit = Fx.ray(now.at, UP * -9)
		if hit then
			floor = hit.Position
		end
		local stops = (now.over or now.stops) - now.begins
		local p = if t < 0 then t / pace else t
		local left = stops - t
		if mine and not calm and pace > 0.6 and root and p < FILM + 0.3 and not now.over then
			shoot(p, root)
		elseif filming then
			cut()
		end
		local own = Fx.own(by) and not filming
		local eye = if camera then camera.CFrame.Position else now.at
		local inside = mine or (eye - now.at).Magnitude <= now.reach

		-- How far the ball reaches. Inside it there are no colours
		local ball = (if calm then soft(span(p, 0, 0.35)) else keys(p, { 0, 0.05, WAVE, 1 })) * (1 - soft(span(t, stops, stops + BACK)))
		local wide = now.reach * ball
		if field then
			Still.to(field, if p < 0 then 0 else wide)
		end
		local thin = if p < 0 or ball <= 0.02 then 1 else keys(p, { 0, 0, WAVE, 0.2, WAVE + 0.4, 0.55 }) - 0.35 * span(-left, -0.5, 0)
		dome.Transparency = if inside and not calm then math.max(thin, 0.5) else thin
		dome.Size, dome.CFrame = Vector3.one * math.max(0.1, wide * 2), CF(now.at)
		shade.Transparency = if calm or p < 0 or ball <= 0.02 then 1 else keys(p, { 0, 0.35, WAVE, 0.6, WAVE + 0.5, 0.83 })
		shade.Size, shade.CFrame = Vector3.one * math.max(0.1, wide * 1.985), CF(now.at)
		local second = math.floor(t)
		local jump = (second + Fx.over(span(t - second, 0, 0.12), 2)) - 1 -- everything that still goes, goes once a second
		local ended = soft(span(t, stops, stops + BACK))

		-- Three rings with numbers turn round the body, stand still, shoot out with the wave and lock
		for i, hoop in hoops do
			local row = RINGS[i]
			local size = now.reach / 10
			local across = keys(p, { -1.2, 0.02, -0.95, 0.16, -0.6, 0.44, STILL, 0.27, 0, 0.27, 0.03, 0.4, WAVE, size * 1.05, LOCKS - 0.06, size * 0.985, LOCKS, size }) * row.size * (1 - 0.985 * ended)
			local tumble = keys(p, { -1.2, -1.4, -0.7, -0.5, STILL, 0 }) * math.pi * 2
			local runs = keys(p, { -1.2, 0, -0.6, 1.4, STILL, 5, 0, 5, LOCKS - 0.06, 6.06, LOCKS, 6 }) + (if t > 1 then jump / 60 * 2 else 0) + 3 * ended
			local shakes = if left < SPLITS and left > 0 then 0.006 * math.sin(t * 61 + i) else 0
			Fx.set(hoop, CF(now.at) * A(tumble * (if i == 2 then 0 else 1), 0, tumble * (if i == 2 then 1 else 0) + shakes) * row.lie * A(0, row.way * runs * math.pi * 2, 0), Vector3.one * across, if p < -1.2 or ended >= 1 then 1 else 0)
		end
		-- The glass vault falls into its leads, piece after piece
		if leads then
			local size = wide / 10
			for i, pane in panes do
				local late = 0.17 + 0.07 * i
				local falls = span(p, late, late + 0.11)
				local after = t - stops - BACK
				if now.whole and after > 0 then -- drawn in with everything else, and then it bursts out of the middle
					local flies = 0.4 + (3.1 + 0.5 * i) * out(after / 0.85, 2.6)
					Fx.set(pane, CF(now.at - UP * (3 * flies + 9 * after ^ 2)) * A(0.25 * after * (i - 2), (i - 2) * 0.9 * after, 0.3 * after), Vector3.one * flies, if after > 0.85 then 1 else 0.1 + 0.9 * span(after, 0.3, 0.85) ^ 2)
				else
					Fx.set(pane, CF(now.at + UP * 9 * (1 - falls) ^ 2), Vector3.one * size * 0.99, if p < late or ended >= 1 then 1 else 0.14 + 0.6 * (1 - falls))
				end
			end
			Fx.set(leads, CF(now.at), Vector3.one * size, if p < WAVE * 0.7 or ended >= 1 then 1 else 0)
			-- The edge burns, and the ground has broken open along it
			local pops = keys(p, { 0.18, 0, 0.27, 1.5, 0.36, 0.85, 0.42, 1 }) * (1 - soft(span(t, stops + 0.2, stops + 0.6)))
			Fx.set(crown, CF(floor + UP * (-1.6 + 1.6 * pops)), V(now.reach / 10, math.max(0.05, 2.2 * pops), now.reach / 10), if p < 0.18 or pops <= 0.02 then 1 else 0)
			Fx.set(seam, CF(floor - UP * 0.3) * A(0, -p * 0.25, 0), V(wide / 10, keys(p, { 0, 0.3, WAVE, 1.1, WAVE + 0.35, 0.6 }) * (1 + 0.14 * math.sin(t * 9)), wide / 10), if p < 0.02 or ended >= 1 then 1 else math.max(0.06, 0.9 * (1 - span(math.abs(((eye - now.at) * FLAT).Magnitude - wide), 2, 8))))
			-- Stones hang where the blow has thrown them
			local lifts = keys(p, { 0.03, -4, 0.2, 1.4, 0.34, 0.2, 0.4, 0 })
			Fx.set(clods, CF(floor + UP * (lifts - 26 * math.max(0, t - stops) ^ 2)) * CFrame.lookAlong(Vector3.zero, now.face).Rotation, Vector3.one, if p < 0.03 or t > stops + 0.7 then 1 else 0)
			-- One torn star, for five frames
			local burst = keys(p, { 0, 0.3, 0.03, 1.1, 0.13, 1.7 })
			local again = span(t, stops + BACK, stops + BACK + 0.14)
			local sharp = if p >= 0 and p < 0.13 then burst elseif now.whole and again > 0 and again < 1 then 0.5 + 1.3 * again else 0
			Fx.set(star, if sharp > 0 then CFrame.lookAt(now.at, eye) * A(0, 0, cast.seed) else CF(now.at), Vector3.one * sharp, if sharp == 0 or own and (eye - now.at).Magnitude < 3 then 1 else 0)
			-- Whoever did it walks on, and every step stays golden for a moment
			if root and stopped then
				if not trod or ((root.Position - trod) * FLAT).Magnitude > 2.6 then
					local way = if trod then (root.Position - trod) * FLAT else now.face
					trod, foot = root.Position, foot % #steps + 1
					local under = Fx.ray(root.Position, UP * -6)
					if under and way.Magnitude > 0.1 then
						steps[foot].at, steps[foot].lies = t, CFrame.lookAlong(under.Position + UP * 0.04, way.Unit) * CF(if foot % 2 == 0 then 0.55 else -0.55, 0, 0)
					end
				end
			end
			for _, step in steps do
				local old = t - step.at
				Fx.set(step.model, step.lies, V(1.5, 1, 1.5), if old > 1.8 or t > stops + 0.3 then 1 else span(old, 1, 1.8))
			end
		end
		if root then
			warm.WorldPosition = root.Position + UP * 2
		end
		lamp.Brightness = (keys(p, { -1.1, 0, STILL, 2.2, 0, 2.2, 0.1, 1.4 }) * (1 - ended)) * Fx.dim()

		-- Hands of light run backwards round the body, faster and faster, and then they do not
		local wound = keys(p, { -1, 0, -0.7, 0.45, -0.4, 1.7, STILL, 4.1 }) * math.pi * 2
		for i, sweep in sweeps do
			local seen = span(p, -1 + 0.14 * (i - 1), -0.8 + 0.14 * (i - 1)) * (1 - span(p, 0, 0.12))
			local round = keys(p, { -1, 1.25, STILL, 0.62 - 0.08 * i, 0, 0.6, 0.12, 2.2 })
			local high = ({ 0.5, 2.9, 1.7 })[i]
			Fx.set(sweep, CF(floor + UP * high) * A(0, wound * (1 - 0.16 * i) + i * 2.3, 0) * A(({ 0.06, -0.16, 0.24 })[i], 0, 0), V(round, 1, round), 1 - seen)
		end

		-- The rim of the clock grows on the floor, burns when it strikes, and cools
		local outer = soft(span(p, 0.16, 0.34))
		local grows = if p < 0 then 0.08 + 0.55 * out(span(p, -0.9, STILL), 2) else keys(p, { 0, 0.63, 0.09, 1.08, 0.16, 1 }) + 1.28 * outer
		local rests = 1 - soft(span(t, stops + 0.05, stops + 0.35))
		local faded = (if p < 0 then 0.55 * span(p, -0.95, -0.7) else keys(p, { 0, 1, 1.2, 1, 2.2, 0.86 })) * rests
		Fx.set(figures, CF(floor + UP * (0.02 + (if calm then 0.02 else 0.05 * span(p, 0.08, 0.16)))) * CFrame.lookAlong(Vector3.zero, now.face).Rotation * A(0, math.pi + (if p < 0 then -wound * 0.25 else 0), 0), V(grows, 1, grows), 1 - faded)
		-- Its longest hand is made of light and lies on the ground. It counts what is left
		local done = if t < 0.3 then 0 else math.clamp(jump / math.max(1, stops), 0, 1)
		local lays = if p < 0 then 0 else out(span(p, 0.12, 0.3), 2)
		Fx.set(pointer, CF(floor + UP * 0.1) * CFrame.lookAlong(Vector3.zero, now.face).Rotation * A(0, -done * math.pi * 2, 0) * A(-math.pi / 2, 0, 0), V(2.4, 3.5 * lays, 2), if lays <= 0.02 then 1 else 1 - rests * 0.9)
		for i, ring in floors do
			local far = i > 3 -- the second, large ring
			local late = (if far then 0.24 else 0.10) + 0.035 * ((i - 1) % 3)
			local up = keys(p, { late, 0, late + 0.06, 1.35, late + 0.13, 0.9, late + 0.19, 1 }) * (1 - soft(span(t, stops + 0.1, stops + 0.5)))
			Fx.set(ring, CF(floor + UP * (-0.55 + 0.55 * up)) * CFrame.lookAlong(Vector3.zero, now.face).Rotation, if far then V(2.28, 1.5, 2.28) else V(1, 1, 1), if p < late or up <= 0.01 then 1 else 0)
		end
		if wall then
			local veil = keys(p, { 0, 0.05, WAVE, 0.15, WAVE + 0.25, 0.7, 3, 0.9 })
			veil = math.max(veil, span(p, WAVE + 0.3, WAVE + 0.7), 0.9 * (1 - span(math.abs(((eye - now.at) * FLAT).Magnitude - wide), 4, 14))) -- thin where it passes the eye
			Fx.set(wall, CF(floor) * A(0, p * 0.4, 0), V(wide / 10, keys(p, { 0, 0.5, 0.08, 1.5, WAVE, 1, WAVE + 0.3, 0.16 }), wide / 10), if p < 0 or ball <= 0.03 then 1 else veil)
		end

		-- The dial. A tower behind whoever did it, as high as the room allows
		local way = now.face
		if room == nil and p >= -0.3 * (if mine then 3 else 1) then
			local over = Fx.ray(now.at, UP * 40)
			local behind = Fx.ray(now.at + UP * 2, way * -18)
			room = { high = if over then over.Distance + 2.95 else 43, behind = if behind then math.max(2.5, behind.Distance - 1) else 15 }
		end
		local to = room or { high = 43, behind = 15 }
		local scale = math.clamp(to.high / 11.5, 0.6, TOWER)
		local middle = now.at - way * math.min(to.behind, 4 + 4.5 * scale)
		local up = if calm then 1 else keys(p, { 0, -0.2, RISE * 0.6, 1.08, RISE, 0.975, RISE + 0.08, 1 })
		local stands = CFrame.lookAlong(V(middle.X, floor.Y + HIGH * scale - 13 * scale * (1 - up), middle.Z), way)
		if not calm and left < SPLITS and left > 0 then -- it trembles
			stands *= CF(0.05 * math.sin(t * 71), 0, 0) * A(0, 0, 0.008 * math.sin(t * 53))
		end
		local close = filming and p < CLOSE and workspace.CurrentCamera -- the film begins with the works of the watch, as large as the view
		if close then
			scale = 0.084 -- so small and near that no hand of a monster comes in between
			stands = close.CFrame * CF(0.08, -0.03, -1.37 + 0.47 * soft(span(p, -BEGINS, CLOSE))) * A(0.12, math.pi + 0.3 - 0.35 * span(p, -BEGINS, CLOSE), 0.14)
		end
		local still = stands -- the glass does not turn along
		local folds = scale * keys(t - stops, { 0, 1, 0.08, 1.08, BACK, 0.05, BACK + 0.04, 0 }) -- in the end it turns away into its own middle, together with the ball
		stands *= A(0, 0, -2.6 * span(t, stops + 0.05, stops + BACK) ^ 2)
		local seen = if close then 1 elseif p < 0 or t > stops + 1.2 then 0 else 1
		local veil = if folds <= 0.02 then 1 else 1 - seen
		Fx.set(dial, stands, V(folds, folds, folds), veil)
		for _, wheel in wheels do
			Fx.set(wheel.model, stands * CF(wheel.at.X * folds, wheel.at.Y * folds, wheel.deep * folds) * A(0, 0, wheel.way * (keys(p, { -BEGINS, -14, CLOSE, 0, 0, 0, 0.18, 9, 0.24, 8.8, 0.3, 9 }) + (if t > stops then (t - stops) * 14 else 0))), V(wheel.size * folds, wheel.size * folds, folds), veil)
		end
		-- Both snap to twelve. Then the long one counts too
		local spin = if close then -7 * span(p, -BEGINS, CLOSE) ^ 1.6 * math.pi * 2 else keys(p, { 0, -2.6, 0.2, 0.1, 0.27, -0.03, 0.33, 0 }) * math.pi * 2
		Fx.set(short, stands * CF(0, 0, -0.62 * folds) * A(0, 0, spin * 0.6), V(folds, folds, folds), veil)
		Fx.set(long, stands * CF(0, 0, -0.8 * folds) * A(0, 0, spin + done * math.pi * 2), V(folds, folds, folds), veil)
		if bolt then -- the blow has torn it like lightning
			local glows = keys(p, { 0.1, 0, 0.12, 1, 0.17, 0.2, 0.2, 1, 0.5, 0.75, 1, 0.6 }) * seen * (1 - 0.35 * span(math.sin(t * 5) + math.sin(t * 13), 1, 2)) + 0.5 * span(-left, -SPLITS, -SPLITS + 0.1)
			Fx.set(bolt, stands * CF(0, 0, 0), Vector3.one * folds * (1 + 0.12 * span(-left, -SPLITS, 0)), if p < 0.1 or folds <= 0.02 then 1 else 1 - math.clamp(glows, 0, 1))
		end
		-- One crack from the blow. It opens with every second. In the end the glass is drawn in with the ball, and bursts from its middle
		local ends = t - stops
		local clears = keys(-left, { -math.max(1.01, stops), 0.82, -SPLITS, 0.7, 0, 0.35, 0.8, 0.45, 1.05, 1 })
		for _, shard in shards do
			local a, b = roll(shard.seed, 3), roll(shard.seed, 7)
			local gap = if p < 0.2 then 0 else 0.012 + 0.018 * math.min(4, math.floor(t)) + (if left < SPLITS then 0.07 * out(span(-left, -SPLITS, -SPLITS + 0.15), 2) + 0.05 * span(-left, -0.5, 0) else 0)
			local flies = out(span(ends, BACK - 0.04, 1.05), 2.6)
			local away = (1 + gap * (1 + a)) * (1 - 0.75 * soft(span(ends, 0.04, BACK - 0.04)) * (1 - flies)) + flies * (1.6 + 2.2 * a)
			local flat = shard.home * away * scale
			local falls = -11 * math.max(0, ends - BACK) ^ 2
			local goes = still * CF(-flat.X, flat.Y, -0.9 * scale - gap * 6 * b - flies * (2 + 7 * b)) * A(flies * 5 * (a - 0.5), flies * 6 * (b - 0.5), shard.turn + flies * 4 * (a - b) + gap * (a - 0.5) * 2) + UP * falls
			Fx.set(shard.model, goes, Vector3.one * scale * (1 - 0.45 * span(ends, 0.5, 1.05)), if p < 0.02 and not close or ends >= 1.05 then 1 else 1 - (1 - clears) * seen)
		end

		-- And everybody else
		if p >= 0 and not stopped and t < stops then
			halt()
		end
		if stopped and t < stops then
			for _, other in Players:GetPlayers() do
				local character = other.Character
				if character and other:GetAttribute("LunchBy") == now.by and not now.caught[other] then
					now.caught[other] = true
					table.insert(undo, pause(character))
					table.insert(undo, steel(character))
				end
			end
			local map = workspace:FindFirstChild("ContractMap")
			for _, body in if map then map:GetChildren() else {} do -- the word of the server may come after the moment
				if body:IsA("Model") and not now.caught[body] and body:GetAttribute("LunchBy") == now.by then
					now.caught[body] = true
				end
			end
			for body in now.caught do
				if body:IsA("Model") and body.Parent then
					Fx.Shown[body] = { fill = STEEL, share = 0.1, line = if calm then 0.3 else 0.6, hide = false, still = true }
				end
			end
		elseif stopped and t >= stops then
			stopped = false
			go()
		end

		-- Once each
		local here = now.at
		Fx.beat(cast, t, -BEGINS * pace, "tick", function()
			heard("LbTick", here, 0.7, 40)
		end)
		Fx.beat(cast, t, -1 * pace, "wind", function()
			heard("LbWind", here, 0.8, 70)
			if not calm then -- dust and scraps are drawn in
				for i = 1, if lite then 6 else 12 do
					local a = i / (if lite then 6 else 12) * math.pi * 2
					local from = floor + V(math.cos(a) * 11, 0.5 + 3 * roll(i, cast.seed), math.sin(a) * 11)
					Fx.throw(Fx.spot(cast, CFrame.lookAt(from, here)), if i % 3 == 0 then "PaperTurn" else "FanLine", 1, { LightInfluence = 0.3, EmissionDirection = Enum.NormalId.Front, Speed = N(13, 17), Drag = -0.6, Lifetime = N(0.5, 0.65), Size = S({ K(0, 0.2), K(0.3, 1.3), K(1, 0.1) }) })
				end
			end
		end)
		Fx.beat(cast, t, 0, "stop", function()
			heard("LbGong", here, 1, 160)
			if not calm then
				for i = 1, if lite then 8 else STEPS do -- scraps hang where they were
					local a, b, c = roll(i, cast.seed) * math.pi * 2, roll(i, 31), roll(i, 57)
					local spot = Fx.spot(cast, CF(here + V(math.cos(a) * (4 + 13 * b), -1.6 + 6 * c, math.sin(a) * (4 + 13 * b))))
					local bits = Fx.emitter(spot, if i % 3 == 0 then "GearScrap" else "PaperTurn", { LightInfluence = 0.2, LightEmission = 0.2, Lifetime = N(stops + 0.6, stops + 1.2), Size = S({ K(0, 0.9, 0.4), K(0.9, 0.9, 0.4), K(1, 0) }), FlipbookFramerate = N(0, 0), RotSpeed = N(-3, 3), Speed = N(0, 0.08), SpreadAngle = Vector2.new(180, 180) })
					bits:Emit(if lite then 1 else 2)
				end
			end
		end)
		Fx.beat(cast, t, 0.1, "freeze", function()
			heard("LbFreeze", here, 0.9, 120)
		end)
		for i = 1, math.max(0, math.floor(stops - 0.4)) do
			Fx.beat(cast, t, i, `tick{i}`, function()
				heard("LbTick", here, if i >= stops - 2 then 0.8 else 0.5, 60)
			end)
		end
		Fx.beat(cast, t, 0.5, "hum", function()
			heard("LbHum", here, 0.5, 60)
		end)
		if now.whole then
			Fx.beat(cast, t, stops - SPLITS, "crack", function()
				heard("LbCrack", here, 0.9, 90)
			end)
		end
		Fx.beat(cast, t, stops, "burst", function()
			heard("LbBurst", here, 1, 130)
		end)
		if t >= stops and not now.ate then
			now.ate = true
			for who in now.caught do
				if who:IsA("Player") and who.Parent then
					GearFxLunch.Eat(who, EATS)
				end
			end
			if next(now.caught) then
				heard("LbMunch", here, 0.6, 50)
			end
		end
		Fx.knock(knock, p, if to.high < 34 then { 0, 2.6, 0.05, 1, 0.1, 1.6, 0.16, 0.6, 0.3, 0 } else { 0, 7, 0.05, 2.4, 0.1, 4, 0.16, 1.2, 0.3, 0 }) -- between walls it is bright enough
		cast.anchor.CFrame = CF(here)
		if mine and not calm and not filming then -- the view draws a breath, holds it, and is knocked back
			Fx.push(keys(p, { -1, 0, STILL, -5, 0, -5, 0.05, 6, 0.4, 0 }) + keys(t - stops, { 0, 0, 0.08, -4, 0.35, 0 }), 0)
		end
	end)
	local poses = RunService.Stepped:Connect(function() -- everybody sees it done
		local p = cast.last / (if cast.last < 0 then pace else 1)
		local character = by and by.Character
		if character and p > -BEGINS and p < 0.75 and not now.over then
			if p < -0.7 then
				Poses.apply(character, WINDS, soft(span(p, -BEGINS, -BEGINS + 0.25)))
			else
				Poses.apply(character, HOLDS, soft(span(p, 0.75, 0.5)) * out(span(p, -0.7, -0.45), 3), if p < -0.4 then WINDS else nil)
			end
		end
	end)
	now = { cast = cast, name = name, by = given.by, at = given.at, face = given.face, begins = given.begins, stops = given.stops, reach = given.reach, part = given.part, over = nil, whole = true, caught = {}, ate = false }
	breaks[name] = now
	table.insert(cast.undo, function()
		poses:Disconnect()
		if breaks[name] == now then
			breaks[name] = nil
		end
		cut()
		go()
		if field then
			Still.free(field)
			field = nil
		end
	end)
	return now
end

local function looks(by: number): Vector3
	local player = Players:GetPlayerByUserId(by)
	local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local way = if root then root.CFrame.LookVector * FLAT else Vector3.zAxis
	return if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
end

function GearFxLunch.Cast(event: any)
	if Fx.far(event.at) then
		return
	end
	start({ at = event.at, by = event.by, face = event.face or looks(event.by), fixed = event.face ~= nil, pressed = event.from or event.when - BEGINS, begins = event.when, stops = event.ends or event.when + 4, reach = REACH, part = nil })
end

-- Over, in time or before it. Before it even began nothing stays.
function GearFxLunch.Off(event: any)
	local now = breaks[key(event.by)]
	if not now then
		return
	end
	local clock = workspace:GetServerTimeNow()
	if clock < now.begins then
		Fx.stop(now.name)
	elseif clock < now.stops then
		now.over, now.whole = clock, false
		now.cast.ends = clock - now.begins + GONE
	end
end

-- What lies in the world, for whoever was not there when it began.
function GearFxLunch.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for _, part in if world then world:GetChildren() else {} do
		local by, ends = part:GetAttribute("By"), part:GetAttribute("Until")
		if part.Name == "LunchBreak" and part:IsA("BasePart") and by and ends and ends > clock and not breaks[key(by)] and not Fx.far(part.Position) then
			local begins = part:GetAttribute("Begins") or clock
			start({ at = part.Position, by = by, face = looks(by), pressed = part:GetAttribute("From") or begins - BEGINS, begins = begins, stops = ends, reach = part:GetAttribute("Reach") or REACH, part = part })
		end
	end
end

return GearFxLunch
