--!strict
-- Paper storm, see vfx/GearPaper/BRIEF.md. The times hang on the attributes PaperFrom and PaperUntil of the player, so whoever comes later
-- sees the flock too. The column is made of three pieces that turn for themselves, and birds fly round it on two orbits, all the same way.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxPaper = {}

local V, CF, A, S, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberRange.new
local UP = Vector3.yAxis
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll
local DUST, FORM, GLOW, BRIGHT, LINE = Color3.fromHex("CBAE80"), Color3.fromHex("F3E2C0"), Color3.fromHex("FFE3B4"), Color3.fromHex("FFEDCB"), Color3.fromHex("2A2028")
local BEGINS, STILL, FALLS, GONE = 0.6, 0.2, 0.22, 3.3 -- from the press to the hit, the pause at the end, the way down, all of it after the end
local STEP = 3.45 -- from one piece of the column to the next
local SHEETS, ARCS = 10, 4
local TURNS = 1.55 -- how fast the birds go round, in radians a second
-- The two orbits: how high, how wide, and how they lie
local ORBITS = { { high = 3.6, wide = 1.06, tilt = A(0.20, 0, 0.16) }, { high = 7.9, wide = 0.94, tilt = A(0.17, 0, 0.21) } }

GearFxPaper.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

type Storm = { player: Player, hit: number, stops: number, how: string, cast: Fx.Cast, hidden: { Instance }, names: any }
local storms: { [Player]: Storm } = {}

local function root(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- How far the soles are below the middle of a body, and how large it is against a plain one.
local function measure(player: Player): (number, number)
	local character, body = player.Character, root(player)
	local human, chest = character and character:FindFirstChildOfClass("Humanoid"), character and character:FindFirstChild("UpperTorso")
	if not body or not human or not chest then
		return 3, 1
	end
	local sole = body.Size.Y / 2 + (human.HipHeight or 2)
	return sole, math.clamp(sole / 3, 0.8, 1.9)
end

-- One finished model that keeps its own origin, because what turns has to turn round that. Plain for as long as the model is not there.
type Shape = { part: BasePart, size: Vector3, centre: Vector3 }
local PLAIN = {
	GearPaperCore = { V(4.6, 4.9, 4.6), FORM, V(0, 2.45, 0) }, GearPaperCoat = { V(5.2, 0.8, 5.2), FORM, V(0, 2, 0) }, GearPaperFlock = { V(5.6, 0.3, 0.9), FORM, V(0, 0, 4) }, GearPaperDust = { V(7.5, 0.7, 7.5), DUST, V(0, 0.35, 0) },
	GearPaperBird = { V(1.6, 0.25, 1.2), FORM, V(0, 0, 0) }, GearPaperSheet = { V(1.6, 2.1, 0.06), FORM, V(0, 0, 0) }, GearPaperLitter = { V(9, 0.15, 9), FORM, V(0, 0.08, 0) },
} :: { [string]: { any } }
local function shape(cast: Fx.Cast, name: string): Shape
	local model = Fx.model(cast, name)
	local part = if model then model.pieces[1].part else Fx.part(cast, name, PLAIN[name][1], PLAIN[name][2])
	part.Transparency = 1
	return { part = part, size = part.Size, centre = (if model then model.pieces[1].centre or Vector3.zero else PLAIN[name][3]) :: Vector3 }
end
local function put(one: Shape, at: CFrame, x: number, y: number, z: number, clear: number?)
	local scale = V(math.max(x, 0.02), math.max(y, 0.02), math.max(z, 0.02))
	one.part.Size, one.part.CFrame, one.part.Transparency = one.size * scale, at * CF(one.centre * scale), clear or 0
end
local function away(one: Shape)
	one.part.Transparency = 1
end

-- A picture that lies on the floor and is seen from above.
local function plate(cast: Fx.Cast, art: string): (BasePart, Decal)
	local part = Fx.part(cast, art, V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
	part.Transparency = 1
	return part, Fx.picture(part, art, Enum.NormalId.Top)
end

-- Paper has to be seen in the darkest hall, and may not burn out under a lamp. So part of its colour does not come from the lamps at all: the
-- engine mixes it in, with a line of ink round it. share: how much of it. The pieces go into a model of their own for that.
local function shines(cast: Fx.Cast, list: { Shape }, color: Color3, share: number, line: number)
	local home, glow = Instance.new("Model"), Instance.new("Highlight")
	home.Name, home.Parent = "Paper", cast.folder
	for _, one in list do
		one.part.Parent = home
	end
	glow.FillColor, glow.FillTransparency, glow.OutlineColor, glow.OutlineTransparency = color, 1 - share, LINE, 1 - line
	glow.DepthMode, glow.Adornee, glow.Parent = Enum.HighlightDepthMode.Occluded, home, home
end

local function floorAt(at: Vector3): (CFrame, boolean)
	local hit = Fx.ray(at + UP * 2.5, UP * -14)
	if not hit then
		return CF(at), false
	end
	local normal = hit.Normal
	local side = normal:Cross(Vector3.zAxis)
	if side.Magnitude < 0.05 or normal.Y > 0.999 then
		return CF(hit.Position), true
	end
	return CFrame.fromMatrix(hit.Position, side.Unit, normal), true
end

-- Whoever is inside is not drawn, and neither is the name. Everything comes back when it is over, also when it ends early.
local function veil(storm: Storm, on: boolean)
	local character = storm.player.Character
	if on and character then
		if #storm.hidden == 0 then
			for _, item in character:GetDescendants() do
				if item:IsA("BasePart") or item:IsA("Decal") then
					table.insert(storm.hidden, item)
				end
			end
			local human = character:FindFirstChildOfClass("Humanoid") :: any
			if human and storm.names == nil then
				storm.names = { human, human.DisplayDistanceType }
				human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
		for _, item in storm.hidden do
			(item :: any).LocalTransparencyModifier = 1
		end
	elseif not on and (#storm.hidden > 0 or storm.names) then
		for _, item in storm.hidden do
			(item :: any).LocalTransparencyModifier = 0
		end
		table.clear(storm.hidden)
		if storm.names then
			storm.names[1].DisplayDistanceType = storm.names[2]
			storm.names = nil
		end
	end
end

-- An arm before the face, for whoever stands beside it.
local SHIELD = {
	Root = A(-0.08, 0, 0), Waist = A(-0.16, 0.3, 0), Neck = A(-0.3, 0.45, 0),
	LeftHip = CFrame.identity, RightHip = CFrame.identity, LeftKnee = CFrame.identity, RightKnee = CFrame.identity, LeftAnkle = CFrame.identity, RightAnkle = CFrame.identity,
	LeftShoulder = A(-0.35, 0, -0.3), LeftElbow = A(0.3, 0, 0), RightShoulder = A(2.05, 0.2, -0.55), RightElbow = A(1.35, 0, 0),
} :: Poses.Pose
local function shield(cast: Fx.Cast, owner: Player, at: Vector3)
	local list: { Model }, began = {}, os.clock()
	for _, player in Players:GetPlayers() do
		local body = root(player)
		if player ~= owner and body and not Fx.own(player) and (body.Position - at).Magnitude < 8.5 and body.AssemblyLinearVelocity.Magnitude < 3 then
			table.insert(list, player.Character :: Model)
		end
	end
	if #list == 0 then
		return
	end
	local link: RBXScriptConnection
	link = RunService.Stepped:Connect(function()
		local share = keys(os.clock() - began, { 0, 0, 0.09, 0.9, 0.5, 0.85, 0.85, 0 })
		if os.clock() - began > 0.85 then
			link:Disconnect()
			return
		end
		for _, character in list do
			if character.Parent then
				Poses.apply(character, SHIELD, share)
			end
		end
	end)
	table.insert(cast.undo, function()
		link:Disconnect()
	end)
end

-- What whoever is inside sees: paper at both borders, and now and then one sheet that brushes past.
type Edge = { sides: { ImageLabel }, passes: ImageLabel, gui: ScreenGui }
local function border(cast: Fx.Cast, player: Player): Edge?
	local home = player == Players.LocalPlayer and player:FindFirstChild("PlayerGui")
	if not home then
		return nil
	end
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearPaper", true, 1, false
	local function image(art: string): ImageLabel
		local one = Instance.new("ImageLabel")
		one.BackgroundTransparency, one.Image, one.ImageTransparency, one.AnchorPoint, one.SizeConstraint = 1, Art.of(art), 1, Vector2.new(0.5, 0.5), Enum.SizeConstraint.RelativeYY
		one.Parent = gui
		return one
	end
	local sides = { image("FxPaperEdge.png"), image("FxPaperEdge.png") }
	local passes = image("FxPaperTurn.png")
	passes.ImageRectSize = Vector2.new(256, 256)
	gui.Parent = home
	table.insert(cast.undo, function()
		gui:Destroy()
	end)
	return { sides = sides, passes = passes, gui = gui }
end

local function start(player: Player, hit: number, stops: number)
	local calm = Fx.calm()
	local storm: Storm = { player = player, hit = hit, stops = stops, how = "Drop", cast = nil :: any, hidden = {}, names = nil }
	local cores: { Shape }, coats: { Shape }, rings: { Shape }, loose: { Shape }, sheets: { Shape }, birds: { Shape } = {}, {}, {}, {}, {}, {}
	local litter: Shape?, page: BasePart?, edge: Edge?
	local wind: BasePart, windArt: Decal, shade: BasePart, shadeArt: Decal
	local dust: Shape, tracks: { BasePart } = nil :: any, {}
	local lamp: PointLight?, lampAt: Attachment?
	local trail: ParticleEmitter?, orbit: Attachment?
	local lite = not calm and Fx.few(10) < 7 -- a phone draws fewer birds
	local at: Vector3?, lean = nil :: Vector3?, Vector3.zero
	local lies: CFrame? = nil -- where it all comes down
	local sole, large = 3, 1
	local heard = false
	local cast: Fx.Cast

	local function act(t: number, dt: number)
		local body = root(player)
		if not body and not lies then
			Fx.stop(cast.name)
			return
		end
		local L = storm.stops - storm.hit
		local own, me = Fx.own(player), player == Players.LocalPlayer
		local torn = storm.how == "Torn"
		local s = t - L -- seconds since the end
		if not at then
			sole, large = measure(player)
			at = (body :: BasePart).Position - UP * sole
			for _ = 1, 3 do
				table.insert(cores, shape(cast, "GearPaperCore"))
				table.insert(coats, shape(cast, "GearPaperCoat"))
			end
			if not calm then
				for i = 1, ARCS * 2 do
					table.insert(rings, shape(cast, "GearPaperFlock"))
				end
				for i = 1, 2 do -- the strokes along their way lie in the same plane, and can be seen from above and from below
					local track, art = plate(cast, "PaperOrbit")
					art.Transparency = 1
					Fx.picture(track, "PaperOrbit", Enum.NormalId.Bottom)
					tracks[i] = track
				end
				if not lite then
					table.insert(loose, shape(cast, "GearPaperBird"))
				end
				if t < 0 then
					for _ = 1, SHEETS do
						table.insert(sheets, shape(cast, "GearPaperSheet"))
						table.insert(birds, shape(cast, "GearPaperBird"))
					end
				end
			end
			dust = shape(cast, "GearPaperDust")
			local paper = table.move(coats, 1, #coats, #cores + 1, table.clone(cores))
			table.insert(paper, dust)
			shines(cast, paper, GLOW, 0.32, 0.6)
			if not calm then
				local flying = table.clone(rings)
				for _, more in { loose, sheets, birds } do
					table.move(more, 1, #more, #flying + 1, flying)
				end
				shines(cast, flying, BRIGHT, 0.6, 0.9)
			end
			if not lite then -- a little warm light goes with it, for the floor and whoever stands beside it
				lampAt = Fx.spot(cast, CF(at))
				lamp = Fx.light(cast, GLOW, 15)
				;(lamp :: PointLight).Parent = lampAt
			end
			wind, windArt = plate(cast, "PaperWind")
			shade, shadeArt = plate(cast, "PaperShadow")
			edge = border(cast, player)
		end
		if body and s < STILL then -- it follows a little late, and its top later still
			local goal = body.Position - UP * sole
			local was = at :: Vector3
			at = if (goal - was).Magnitude > 9 then goal else was:Lerp(goal, 1 - math.exp(-20 * dt))
			local speed = body.AssemblyLinearVelocity * V(1, 0, 1)
			if speed.Magnitude > 30 then
				speed = speed.Unit * 30
			end
			lean = lean:Lerp(speed * -0.011, 1 - math.exp(-6 * dt))
		end
		local foot = at :: Vector3
		local ground, solid = floorAt(foot)
		if s >= STILL and not lies then
			lies = ground
		end
		local floor = lies or ground
		local middle = foot + UP * 5 * large

		-- Thrown up, folded, still
		for i, sheet in sheets do
			local bird = birds[i]
			if t >= 0.17 then
				sheet.part:Destroy()
				bird.part:Destroy()
			else
				local turn, b = i * 2.399 + cast.seed, roll(cast.seed, i)
				local rises = out(span(t, -BEGINS + 0.012 * i, -BEGINS + 0.26 + 0.05 * b), 3)
				local front = (body :: BasePart).CFrame.LookVector
				local from = foot + UP * 3.2 * large + front * 1.3
				local ring = V(math.cos(turn), 0, math.sin(turn)) * (1.2 + 2.3 * math.sqrt(i / SHEETS))
				local to = foot + ring * large + UP * (6.6 + 2.6 * roll(cast.seed, i + 30)) * large
				if own then -- before the own eyes, or nobody who uses it would see them fold
					to += front * 7 * large - UP * 2.6 * large
				end
				local spot = from:Lerp(to, rises) + UP * 0.35 * math.sin(math.pi * rises)
				local folds = -0.25 + 0.016 * i -- one after the other
				local flat = 1 - span(t, folds - 0.06, folds)
				local circle = CFrame.lookAt(spot, spot + V(-math.sin(turn), 0, math.cos(turn)))
				if t < folds then
					put(sheet, circle * A(1.2 * (1 - rises) * 4 + 0.5 * b, rises * 3, 1.1 * (b - 0.5)), flat, 0.35 + 0.65 * flat, 1, if t < -BEGINS + 0.012 * i then 1 else 0)
					away(bird)
				else
					away(sheet)
					local pops = over(span(t, folds, folds + 0.12), 2.6)
					local dives = span(t, 0, 0.15) ^ 2
					local low = foot + V(math.cos(turn + 2.4 * dives), 0, math.sin(turn + 2.4 * dives)) * 3.2 * large + UP * (1.5 + 6 * b) * large
					local wings = 0.6 + 1.1 * soft(span(t, folds + 0.03, folds + 0.13)) - 1.2 * dives
					put(bird, CFrame.lookAt(spot:Lerp(low, dives), spot:Lerp(low, dives) + circle.LookVector - UP * 1.2 * dives), pops, pops * wings, pops)
				end
			end
		end

		if t >= 0.17 and #sheets > 0 then
			table.clear(sheets)
			table.clear(birds)
		end

		veil(storm, t >= 0.1 and s < (if torn then 0.02 else STILL) and not own)

		-- The column
		local m = math.min(t, L) -- at the end everything stops
		local falls = if torn then 0 else span(s, STILL, STILL + FALLS) ^ 2
		local bursts = if torn then out(span(s, 0, 0.2), 2) else 0
		local done = if torn then s >= 0.13 else s >= STILL + FALLS
		local seen = if t < 0 or done or own then 1 elseif calm then 1 - soft(span(t, 0, 0.3)) * (1 - soft(span(s, 0, STILL + FALLS))) else 0
		local quick = if calm then 0.5 else 1
		for j = 0, 2 do
			local comes = if calm then 1 else over(span(t, 0.03 * j, 0.03 * j + 0.13), 1.5)
			local y = STEP * j * large * (1 - falls) * (0.6 + 0.4 * math.min(comes, 1)) + 1.5 * bursts * j
			local sway = if calm then Vector3.zero else V(math.sin(m * 1.7 - j * 0.9), 0, math.cos(m * 1.3 - j * 0.8)) * 0.3 * (j + 0.4)
			local bow = (lean * y * 0.32 + V(0.21, 0, 0.07) * y) * (1 - falls) + sway * (1 - falls)
			local breath = if calm then 1 else 1 + 0.05 * math.sin(m * 4.83 - j * 1.2)
			local wide = large * breath * ({ 0.95, 1.0, 1.06 })[j + 1] * (1.9 - 0.9 * comes) * (1 + 0.3 * falls + 0.6 * bursts)
			local high = large * (0.15 + 0.85 * math.min(comes, 1.1)) * (1 - 0.95 * falls)
			local spin = quick * (({ 2.3, 2.9, 2.5 })[j + 1] * m + 5 * out(m / 0.5, 2)) + j * 2.1 + cast.seed
			local stands = CF(foot + bow + UP * y) * A(0.07 * (1 - falls), 0, -0.19 * (1 - falls)) * A(lean.Z * 0.2, 0, -lean.X * 0.2)
			if seen >= 1 then
				away(cores[j + 1])
				away(coats[j + 1])
			else
				put(cores[j + 1], stands * A(0, spin, 0), wide * (1 - 0.4 * bursts), high, wide * (1 - 0.4 * bursts), seen)
				local flares = 1.03 + (if calm then 0 else 0.05 * math.sin(m * 7.1 + j * 2)) + 0.35 * bursts
				put(coats[j + 1], stands * A(0, spin * 1.3 + 1, 0), wide * flares, high * (1 + 0.4 * bursts), wide * flares, seen)
			end
		end

		-- Two orbits of birds, every one of them behind the other, and all the same way as the column turns
		for i, arc in rings do
			local which = if i > ARCS then 2 else 1
			local k, way = (i - 1) % ARCS, ORBITS[which]
			if t < 0 or done then
				away(arc)
			else
				local dives = out(span(t, 0, 0.28 + 0.03 * k), 2)
				local spin = TURNS * m + 3 * out(m / 0.6, 2) + k * math.pi / 2 + which * 0.26 + cast.seed
				local high = ((if own then 9.4 else way.high) + 0.16 * math.sin(m * 1.9 + which * 2)) * large + 7 * (1 - dives)
				local wide = large * way.wide * (0.35 + 0.65 * dives) * (1 + 0.6 * bursts)
				-- The beat of the wings runs round the orbit
				local wings = if s >= 0 then 1.5 else 1.05 + 0.5 * math.sin(m * 13 - k * math.pi / 2)
				local y = high * (1 - falls) + 0.25 * falls + 2 * bursts
				local bow = (lean * y * 0.32 + V(0.21, 0, 0.07) * y) * (1 - falls)
				put(arc, CF(foot + bow + UP * y) * CFrame.identity:Lerp(way.tilt, 1 - falls) * A(0, spin, 0), wide, large * wings * (1 - 0.8 * falls), wide)
				if k == 0 then
					local track = tracks[which]
					track.Size = V(11.6 * wide, 0.05, 11.6 * wide)
					track.CFrame = CF(foot + bow + UP * (y + 0.1)) * way.tilt * A(0, spin * 1.25, 0)
				end
			end
		end
		for _, track in tracks do
			for _, art in track:GetChildren() do
				(art :: Decal).Transparency = if t < 0 or s >= 0 or own then 1 else 1 - 0.8 * soft(span(t, 0.1, 0.4))
			end
		end
		for i, bird in loose do -- single ones that leave the flock for a moment
			if t < 0.15 or done then
				away(bird)
			else
				local turn = (1.9 + 0.3 * i) * m + i * 2.1
				local far = (6.0 + 1.0 * math.sin(m * 1.7 + i * 2)) * large * (1 + 0.6 * bursts)
				local y = ((if own then 9 else 5.5) + 3.2 * math.sin(m * 1.3 + i * 2.2)) * large * (1 - falls) + 0.2
				local spot = foot + V(math.cos(turn) * far, y, -math.sin(turn) * far)
				local ahead = V(-math.sin(turn), 0.25 * math.cos(m * 1.3 + i), -math.cos(turn))
				local wings = if s >= 0 then 1.7 else 1 + 0.8 * math.sin(m * 21 + i * 2)
				put(bird, CFrame.lookAt(spot, spot + ahead) * A(0, 0, 0.35), 1.15, 1.15 * wings, 1.15)
			end
		end

		-- The floor answers
		local slap, lands = span(t, 0, 0.4), if torn then span(s, 0, 0.35) else span(s, STILL + FALLS, STILL + FALLS + 0.35)
		local plain = floor + floor.UpVector * 0.06
		if not solid and not lies then
			windArt.Transparency, shadeArt.Transparency = 1, 1
		else
			local wide = if s >= 0 then (6 + 13 * out(lands, 2)) else math.max(7 + 14 * out(slap, 2) * (1 - soft(span(t, 0.25, 0.5))), 15 * soft(span(t, 0.2, 0.5)))
			wind.Size, wind.CFrame = V(wide * large, 0.05, wide * large), plain * A(0, -(if calm then 0.6 else 3.4) * m, 0)
			windArt.Transparency = if t < 0 then 1 elseif s >= 0 then (if lands > 0 then 0.1 + 0.9 * soft(lands) else 0.35) elseif calm then 0.45 else 0.05 + 0.1 * span(t, 0.3, 0.7)
			shade.Size, shade.CFrame = V(14, 0.05, 14) * V(large, 1, large), plain * CF(0, 0.02, 0) * A(0, 2.5 * m * quick, 0)
			shadeArt.Transparency = if t < 0.1 then 1 - 0.3 * span(t, -0.2, 0.1) elseif done then 1 else 0.25
		end

		-- A collar of dust stands round its foot for as long as it turns. It is thrown out at the hit, and sinks when the wind stops
		local blows = if t < 0 or not solid then 0 elseif calm then soft(span(t, 0, 0.4)) else over(span(t, 0, 0.3), 1.6)
		local settles = if s < 0 then 0 else soft(span(s, 0, if torn then 0.3 else STILL + FALLS + 0.25))
		if blows <= 0 or settles >= 1 or (own and calm) then
			away(dust)
		else
			local across = large * (0.55 + 0.42 * blows + 0.45 * settles) * (if calm then 1 else 1 + 0.025 * math.sin(m * 5.3))
			local tall = large * (if own then 0.5 else 1) * (0.35 + 0.65 * blows) * (1 - settles) * (if calm then 1 else 1 + 0.10 * math.sin(m * 7.7))
			put(dust, floor * CF(0, -0.02, 0) * A(0, -(if calm then 0.3 else 1.9) * m, 0), across, tall, across, 0.05 + 0.6 * settles)
		end
		if lamp and lampAt then
			local camera = workspace.CurrentCamera
			local toward = if camera then (camera.CFrame.Position - foot) * V(1, 0, 1) else Vector3.zAxis
			toward = if toward.Magnitude > 1 then toward.Unit else Vector3.zAxis -- it stands on the side that is looked at
			lampAt.WorldCFrame = CF(foot + toward * 6.5 * large + UP * 6 * large)
			lamp.Brightness = if t < 0 then 0 else 0.55 * soft(span(t, 0, 0.3)) * (1 - soft(span(s, 0, 0.5)))
			lamp.Enabled = lamp.Brightness > 0.01
		end

		if t > -BEGINS and t < 0 and not calm then
			Fx.beat(cast, t, -BEGINS, "throw", function()
				GearFxPaper.Sound("PsThrow", foot, 0.55, 45)
				Fx.throw(Fx.spot(cast, CF(foot + UP * 4)), "PaperTurn", 7, { Lifetime = N(0.5, 0.8), Speed = N(13, 21), SpreadAngle = Vector2.new(32, 32), Drag = 3, Size = Fx.swell(0.7, 1.7, 0.5, 0.3), Acceleration = V(0, -14, 0) })
			end)
		elseif t <= 0 then
			Fx.beat(cast, t, -BEGINS, "throw", function()
				GearFxPaper.Sound("PsThrow", foot, 0.55, 45)
			end)
		end
		Fx.beat(cast, t, -0.25, "fold", function()
			GearFxPaper.Sound("PsFold", foot + UP * 6, 0.5, 45)
		end)
		Fx.beat(cast, t, 0, "hit", function()
			GearFxPaper.Sound("PsWrap", middle, 0.8, 70)
			if me and not calm then
				GearFxPaper.Step(1)
			end
			if Fx.far(foot) then
				return
			end
			shield(cast, player, foot)
			for i = 0, 5 do
				local turn = i * math.pi / 3
				local way = V(math.cos(turn), 0, math.sin(turn))
				local spot = Fx.spot(cast, CFrame.lookAt(foot + way * 2.6 + UP * 0.7, foot + way * 9 + UP * 1.4) * A(-math.pi / 2, 0, 0))
				Fx.throw(spot, "PaperPuff", if calm then 1 else 4, { Lifetime = N(0.4, 0.95), Speed = N(6, 19), SpreadAngle = Vector2.new(24, 8), Drag = 4.5, Size = Fx.swell(1.0, 2.3, 1.1, 0.8), Transparency = Fx.fade(0.05, 0.4), Rotation = N(-14, 14) })
				if not calm then
					Fx.throw(spot, "PaperTurn", 2, { Lifetime = N(0.7, 1.2), Speed = N(15, 27), SpreadAngle = Vector2.new(20, 9), Drag = 3, Size = Fx.swell(1.0, 1.3, 0.9, 0.2), Transparency = Fx.fade(0, 0.75), Acceleration = V(0, -9, 0) })
				end
			end
		end)
		if t >= 0 and s < 0 and not calm and not Fx.far(foot) then
			if not trail then
				orbit = Fx.spot(cast, CF(foot))
				trail = Fx.emitter(orbit :: Attachment, "PaperTurn", { Lifetime = N(0.8, 1.25), Speed = N(2, 6), SpreadAngle = Vector2.new(180, 180), Drag = 1, Size = Fx.swell(1.3, 1.9, 1.0, 0.3), Transparency = Fx.fade(0, 0.7), Acceleration = V(0, -2, 0) })
				Fx.emitter(orbit :: Attachment, "PaperPuff", { Name = "Dust", Lifetime = N(0.5, 0.8), Speed = N(2, 5), SpreadAngle = Vector2.new(50, 50), Drag = 2, Size = Fx.swell(0.6, 1.5, 1.0, 0.3), Transparency = Fx.fade(0.25, 0.4), Rotation = N(-14, 14) })
			end
			local each = Fx.few(10) / 10
			;(trail :: ParticleEmitter).Enabled, (trail :: ParticleEmitter).Rate = not own, 19 * each
			local turn = m * 5.2
			local spot = orbit :: Attachment
			spot.WorldCFrame = CF(foot + V(math.cos(turn) * 3.9, 1 + 4.5 * (1 + math.sin(m * 2.3)), -math.sin(turn) * 3.9) * large)
			local last = math.floor(m / 0.22)
			if cast.done.dust ~= last :: any and not own and solid then -- dust keeps coming up where the column walks
				(cast.done :: any).dust = last
				local dust = spot:FindFirstChild("Dust") :: ParticleEmitter?
				if dust then
					spot.WorldCFrame = CF(foot + V(math.cos(turn) * 2.9, 0.4, -math.sin(turn) * 2.9) * large)
					dust:Emit(1)
				end
			end
		elseif trail then
			trail.Enabled = false
		end
		if t >= 0.1 and s < 0 then -- a flutter that goes on
			local beat = math.floor((t - 0.1) / 1.35)
			if (cast.done :: any).flock ~= beat then
				(cast.done :: any).flock = beat
				GearFxPaper.Sound("PsFlock", middle, if me then 0.22 else 0.4, 50)
			end
		end

		-- Break time
		if s >= 0 and torn then
			if not heard then
				heard = true
				GearFxPaper.Sound("PsWrap", middle, 0.8, 70)
				if not Fx.far(foot) then
					Fx.throw(Fx.spot(cast, CF(middle)), "PaperTurn", 34, { Lifetime = N(0.7, 1.3), Speed = N(18, 38), SpreadAngle = Vector2.new(180, 180), Drag = 3.4, Size = Fx.swell(1.1, 1.5, 0.9, 0.3), Transparency = Fx.fade(0, 0.75), Acceleration = V(0, -12, 0) })
					Fx.throw(Fx.spot(cast, CF(foot + UP)), "PaperPuff", 9, { Lifetime = N(0.4, 0.8), Speed = N(8, 18), SpreadAngle = Vector2.new(85, 85), Drag = 4, Size = Fx.swell(1.2, 3, 2.2, 0.5), Transparency = Fx.fade(0.05, 0.5), Rotation = N(-14, 14) })
				end
			end
		elseif s >= STILL + FALLS - 0.03 then
			local place = lies or floor
			if not litter then
				litter = shape(cast, "GearPaperLitter")
				GearFxPaper.Sound("PsDrop", place.Position, 0.7, 60)
				if not calm and not Fx.far(foot) then
					for i = 0, 5 do
						local way = V(math.cos(i * math.pi / 3 + 0.5), 0, math.sin(i * math.pi / 3 + 0.5))
						Fx.throw(Fx.spot(cast, CFrame.lookAt(place.Position + way * 3 + UP * 0.5, place.Position + way * 9 + UP) * A(-math.pi / 2, 0, 0)), "PaperPuff", 2, { Lifetime = N(0.35, 0.65), Speed = N(6, 13), SpreadAngle = Vector2.new(14, 5), Drag = 4, Size = Fx.swell(1, 2.3, 1.7, 0.4), Transparency = Fx.fade(0.1, 0.5), Rotation = N(-14, 14) })
					end
				end
			end
			local lie = litter :: Shape
			local pats = over(span(s, STILL + FALLS - 0.03, STILL + FALLS + 0.16), 1.4)
			local goes = soft(span(s, 2.5, 3.1))
			local wide = 0.72 + 0.28 * pats - 0.12 * goes
			if solid or lies then
				put(lie, place * CF(0, 0.07, 0) * A(0, cast.seed, 0), wide, math.max(0.1, 2.2 - 1.2 * pats), wide, goes)
			end
		end
		if s >= STILL and not torn and not calm then -- the last page takes its time, and somebody has drawn on it
			local place = lies or floor
			if not page then
				page = Fx.part(cast, "Page", V(1.8, 2.4, 0.03), FORM, Enum.Material.Fabric)
				page.Transparency = 1
				Fx.picture(page, "PaperDoodle", Enum.NormalId.Front).Transparency = 0
				Fx.picture(page, "PaperDoodle", Enum.NormalId.Back).Transparency = 0
			end
			local leaf, u = page :: BasePart, span(s, STILL, 1.75)
			local swing = math.sin(u * 11) * (1 - u) * 2.2
			local camera = workspace.CurrentCamera
			local toward = if camera then (camera.CFrame.Position - place.Position) * V(1, 0, 1) else Vector3.zAxis
			toward = if toward.Magnitude > 0.5 then toward.Unit else Vector3.zAxis -- so that it can be read by whoever looks at it
			local right = UP:Cross(toward)
			local high = (if own then 5 else 9) * large * (1 - u) ^ 1.15 + 0.3
			local spot = place.Position + toward * (if me and own then 3.5 else 3.1) + right * (swing + 1.2) + UP * high
			local lie = soft(span(u, 0.55, 1))
			leaf.CFrame = CFrame.fromMatrix(spot, -right, UP, -toward) * A(0, 0, math.cos(u * 11) * (1 - u) * -0.5) * A(math.pi / 2 * (0.25 + 0.75 * lie) * (if u < 1 then 1 else 1), 0, 0)
			local goes = soft(span(s, 2.6, 3.1))
			for _, picture in leaf:GetChildren() do
				(picture :: Decal).Transparency = goes
			end
		end

		-- From inside
		if edge then
			local comes, goes = soft(span(t, -0.02, 0.2)), soft(span(s, 0, 0.35))
			local shows = if own and t > -0.02 and goes < 1 then 1 else 0
			for i, side in edge.sides do
				local left = if i == 1 then 0 else 1
				local flutter = if calm then 0 else math.sin(m * 7.3 + i * 2) * 0.006 + math.sin(m * 2.1 + i) * 0.008
				local inside = 0.055 + flutter - 0.24 * (1 - comes)
				side.ImageTransparency = if shows == 1 then (if calm then 0.25 else 0.05) else 1
				side.Size = UDim2.fromScale(0.6, 1.2)
				side.Position = UDim2.fromScale(if left == 0 then inside else 1 - inside, 0.5 + 0.9 * goes ^ 2)
				side.Rotation = (if left == 0 then 0 else 180) + (if calm then 0 else 1.4 * math.sin(m * 3.1 + i))
			end
			local each = m % 1.05 / 1.05
			local left = math.floor(m / 1.05) % 2 == 0
			local bow = math.sin(each * math.pi)
			edge.passes.ImageTransparency = if shows == 1 and not calm and t > 0.3 and s < 0 then 0 else 1
			edge.passes.Size = UDim2.fromScale(0.34, 0.34)
			edge.passes.Position = UDim2.fromScale(if left then -0.08 + 0.2 * bow else 1.08 - 0.2 * bow, 1.15 - 1.3 * each)
			local cell = math.floor(m * 16) % 16
			edge.passes.ImageRectOffset = Vector2.new(cell % 4 * 256, cell // 4 * 256)
		end
	end
	cast = Fx.start(`Paper {player.UserId}`, hit, stops - hit + GONE, act)
	storm.cast = cast
	storms[player] = storm
	table.insert(cast.undo, function()
		veil(storm, false)
		if storms[player] == storm then
			storms[player] = nil
		end
	end)
end

GearFxPaper.Step = function(_: number) end -- set by GearShow: a jolt of the own hands

function GearFxPaper.Cast(event: any)
	local player = Players:GetPlayerByUserId(event.who)
	if player then
		start(player, event.when, event.stops)
	end
end

local function finish(event: any, how: string)
	local player = Players:GetPlayerByUserId(event.who)
	local storm = player and storms[player]
	local clock = workspace:GetServerTimeNow()
	if not storm or clock >= storm.stops then
		return
	end
	if clock < storm.hit then -- nothing had closed yet
		Fx.stop(storm.cast.name)
		return
	end
	storm.how, storm.stops = how, if how == "Torn" then clock else clock - STILL + 0.02
	storm.cast.ends = storm.stops - storm.hit + GONE
end
function GearFxPaper.Torn(event: any)
	finish(event, "Torn")
end
function GearFxPaper.Off(event: any)
	finish(event, "Drop")
end

-- For whoever comes while it is going on.
function GearFxPaper.Watch(player: Player, clock: number)
	local from, till = player:GetAttribute("PaperFrom") :: number?, player:GetAttribute("PaperUntil") :: number?
	if from and till and clock > from + 0.3 and clock < till - 0.3 and not storms[player] and root(player) then
		start(player, from, till)
	end
end
function GearFxPaper.Gone(player: Player)
	Fx.stop(`Paper {player.UserId}`)
end

return GearFxPaper
