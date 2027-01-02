--!strict
-- The triple espresso, see vfx/GearEspresso/BRIEF.md. Three gulps are an event. Running and yawning hang on the attributes EspFrom, EspUntil
-- and YawnUntil of the player, so that whoever comes later sees the rest of it. Moment 0 is when the cup is empty. Only looks.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxEspresso = {}

local V, CF, A, N, S, K = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local COFFEE, CREAM, LAMP = Color3.fromHex("4A230E"), Color3.fromHex("FFF1D6"), Color3.fromHex("FF9A3C")
local AFTER = 1.2 -- seconds after the last yawn until everything has gone
local LONG, PIECE = 8, 5.5 -- a piece of the river as modelled, and how far somebody runs until the next one begins
local RIVER = 7
local LEGS = { LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, ["Left Leg"] = true, ["Right Leg"] = true }
local span, soft, over, keys, roll = Fx.span, Fx.soft, Fx.over, Fx.keys, Fx.roll

GearFxEspresso.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxEspresso.Step = function(_: number) end -- the hand of the own eyes pumps along, set by GearShow

local function root(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function headOf(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("Head") :: BasePart?
end
-- Somebody who looks through their own eyes. At this speed the camera lags behind, so its distance says nothing, see Fx.own.
local function within(player: Player): boolean
	local camera = workspace.CurrentCamera
	return Fx.own(player) or (player == Players.LocalPlayer and camera ~= nil and camera.CameraType ~= Enum.CameraType.Scriptable and player.CameraMode == Enum.CameraMode.LockFirstPerson)
end
local function title(player: Player): string
	return `Espresso {player.UserId}`
end

local DRINKS = {
	Root = A(0.06, 0, 0), Waist = A(0.22, 0, 0), Neck = A(0.55, 0, 0), RightShoulder = A(2.15, 0, -0.35), RightElbow = A(1.35, 0, 0), RightWrist = A(0.25, 0, 0),
	LeftShoulder = A(-0.25, 0, -0.7), LeftElbow = A(1.5, 0, 0),
} :: Poses.Pose
local WAKES = { -- a cat that has seen a cucumber
	Root = CF(0, 0.7, 0), Waist = A(0.2, 0, 0), Neck = A(0.25, 0, 0), LeftHip = A(0.1, 0, -0.5), RightHip = A(0.1, 0, 0.5), LeftKnee = A(-0.1, 0, 0), RightKnee = A(-0.1, 0, 0),
	LeftShoulder = A(1.2, 0, -1.7), RightShoulder = A(1.2, 0, 1.7), LeftElbow = A(0.2, 0, 0), RightElbow = A(0.2, 0, 0), LeftAnkle = A(-0.7, 0, 0), RightAnkle = A(-0.7, 0, 0),
} :: Poses.Pose
local RUNS = { -- the upper half leans into it, both arms trail behind
	Root = A(0.08, 0, 0), Waist = A(-0.34, 0, 0), Neck = A(0.5, 0, 0), LeftShoulder = A(-1.05, 0, -0.45), RightShoulder = A(-1.05, 0, 0.45), LeftElbow = A(0.25, 0, 0), RightElbow = A(0.25, 0, 0),
} :: Poses.Pose
local YAWNS = {
	Waist = A(0.38, 0.12, 0), Neck = A(0.6, 0, 0.1), LeftShoulder = A(2.75, 0, -0.55), RightShoulder = A(2.5, 0, 0.35), LeftElbow = A(0.9, 0, 0), RightElbow = A(1.5, 0, 0),
} :: Poses.Pose
local SLUMPS = {
	Waist = A(-0.32, 0, 0.08), Neck = A(-0.25, 0, 0.2), LeftShoulder = A(0.5, 0, 0.05), RightShoulder = A(0.5, 0, -0.05), LeftElbow = A(0.05, 0, 0), RightElbow = A(0.05, 0, 0),
} :: Poses.Pose

-- Three gulps --------------------------------------------------------------------------------------------------------------------------------

local GULPS = { -0.62, -0.42, -0.22 }
function GearFxEspresso.Cast(event: any)
	local player = Players:GetPlayerByUserId(event.who or event.by)
	local body = player and root(player)
	if not player or not body or Fx.far(body.Position) then
		return
	end
	local pace = math.max(0.1, event.when - (event.from or event.when - 0.9)) / 0.9
	local calm, own, heard = Fx.calm(), Fx.own(player), GearFxEspresso.Sound
	local cup: Fx.Model
	local drips: ParticleEmitter
	local cast: Fx.Cast
	local thrown: CFrame? = nil
	local share = 0
	cast = Fx.start(`Cup {player.UserId}`, event.when, 0.9, function(t)
		local u = if t < 0 then t / pace else t
		local now, head, camera = root(player), headOf(player), workspace.CurrentCamera
		if not now or not head then
			Fx.stop(cast.name)
			return
		end
		if not cup then
			cup = Fx.model(cast, "GearEspressoCup") or Fx.plain(cast, { { "Cup", V(0.8, 1.1, 0.8), V(0, 0.55, 0), CREAM, nil } }, V(0.8, 1.1, 0.8))
			drips = Fx.emitter(Fx.spot(cast, head.CFrame), "GearDrops", { Color = COFFEE, EmissionDirection = Enum.NormalId.Top, Speed = N(4, 11), SpreadAngle = Vector2.new(60, 60), Acceleration = UP * -40, Lifetime = N(0.3, 0.55), Size = S({ K(0, 0.3, 0.12), K(1, 0.1) }) })
		end
		-- Each gulp throws the head back a little farther, and the cup with it
		local tip, jolt = 0, 0
		for i, at in GULPS do
			tip = math.max(tip, soft(span(u, at - 0.1, at)) * (0.55 + 0.35 * i) * (1 - 0.35 * soft(span(u, at + 0.05, at + 0.12))))
			jolt += keys(u, { at - 0.02, 0, at + 0.02, 1, at + 0.12, 0 })
			Fx.beat(cast, u, at, `gulp {i}`, function()
				heard("EsGulp", head.Position, 0.5 + 0.1 * i, 35)
				if not calm then
					(drips.Parent :: Attachment).WorldCFrame = CF(head.Position) * now.CFrame.Rotation * CF(0, -0.1, -head.Size.Z * 0.8)
					drips:Emit(Fx.few(3))
				end
			end)
		end
		share = soft(span(u, -0.9, -0.66)) * (1 - soft(span(u, 0, 0.08)))
		if u < 0.02 then
			local place: CFrame
			if own and camera then -- up from the right hand to the mouth, which is just below the view
				local up = soft(span(u, -0.9, -0.68))
				place = camera.CFrame * CF(0.9 - 0.9 * up, -1.5 + 0.72 * up + 0.16 * tip + 0.04 * jolt, -1.75 + 0.3 * up) * A(0.55 * tip, 0, 0.12 * (1 - up))
				Fx.push(-3 * soft(span(u, -0.7, -0.1)) + 1.2 * jolt, 0)
			else
				local mouth = CF(head.Position) * now.CFrame.Rotation * CF(0, -head.Size.Y * 0.12, -head.Size.Z * 0.55 - 0.45)
				place = mouth * A(0.9 * tip, 0, 0) * CF(0, 0.05 - 0.4, 0)
				if u < -0.66 then
					place = (now.CFrame * CF(1.3, 0.2, -1)):Lerp(place, soft(span(u, -0.9, -0.68)))
				end
			end
			Fx.pose(cup, place * CF(0, -0.45, 0), 1, 1)
			thrown = place
		elseif thrown then -- crushed and thrown over the shoulder
			local s = u - 0.02
			local back = -now.CFrame.LookVector * FLAT
			local at = thrown.Position + (back * 13 + UP * 15 + now.CFrame.RightVector * 4) * s - UP * 32 * s * s
			local squash = keys(u, { 0.02, 1, 0.08, 0.55 })
			Fx.pose(cup, CF(at) * A(s * 13, s * 4, s * 7) * CF(0, -0.4, 0), if squash < 1 then 1.12 else 1, squash, if s > 0.75 or (own and s < 0.1) then 1 else 0)
		end
	end)
	if not calm then
		local link = RunService.Stepped:Connect(function()
			local character = player.Character
			if character and character.Parent and share > 0.02 and not Fx.own(player) then
				Poses.apply(character, DRINKS, share)
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
end

-- The run, and the yawn ------------------------------------------------------------------------------------------------------------------------

type Piece = { model: Fx.Model, a: Vector3, b: Vector3, born: number, live: boolean, wide: number }

local function run(player: Player, from: number, till: number, paid: number)
	local cast: Fx.Cast
	local last, ends = till - from, paid - from
	local calm, heard = Fx.calm(), GearFxEspresso.Sound
	local wheels: { Fx.Model }, eyes: { Fx.Model }, splash: { { model: Fx.Model, at: CFrame, born: number, size: number } } = {}, {}, {}
	local river: { Piece }, live: Piece?, next_ = {}, nil :: Piece?, 0
	local beans: { { model: Fx.Model, v: Vector3 } } = {}
	local trails: { { trail: Trail, a: Attachment, b: Attachment } } = {}
	local ears: { { spot: Attachment, steam: ParticleEmitter } } = {}
	local stain: BasePart?, stained: Decal?
	local bubble: BasePart?
	local light: PointLight
	local lines: ImageLabel?
	local lids: { Frame } = {}
	local start: Vector3? = nil
	local seen: Vector3? = nil
	local spin, stepped, foot, fast, hid = 0, 0, 1, 0, false
	local pose: { Poses.Pose }, much = { RUNS }, 0
	local built = false

	local function legs(hide: boolean)
		if hid ~= hide then
			hid = hide
		elseif not hide then
			return
		end
		for _, part in if player.Character then player.Character:GetChildren() else {} do
			if LEGS[part.Name] and part:IsA("BasePart") then
				part.LocalTransparencyModifier = if hide then 1 else 0
			end
		end
	end

	local function build(body: BasePart)
		built = true
		for i = 1, 2 do
			eyes[i] = Fx.model(cast, "GearEspressoEye") or Fx.plain(cast, { { "Eye", V(1, 1, 1), V(0, 0.5, 0), CREAM, Enum.PartType.Ball } }, V(1, 1, 1))
			Fx.hide(eyes[i])
			local spot = Fx.spot(cast, body.CFrame)
			ears[i] = { spot = spot, steam = Fx.emitter(spot, "PaperPuff", { Color = Color3.fromHex("FFFBF2"), EmissionDirection = Enum.NormalId.Front, Speed = N(7, 11), Drag = 4, SpreadAngle = Vector2.new(9, 9), Acceleration = UP * 5, Lifetime = N(0.35, 0.6), Size = Fx.swell(0.2, 0.7, 0.95, 0.2), Transparency = Fx.fade(0.08, 0.4), LightInfluence = 0.5 }) }
		end
		light = Fx.light(cast, LAMP, 15)
		local home = player == Players.LocalPlayer and player:FindFirstChild("PlayerGui")
		if home then
			local gui = Instance.new("ScreenGui")
			gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearCoffee", true, 1, false
			if not calm then
				local image = Instance.new("ImageLabel")
				image.BackgroundTransparency, image.Image, image.ImageTransparency, image.Size, image.Position, image.AnchorPoint = 1, Art.of("FxGearLines.png"), 1, UDim2.fromScale(1.12, 1.12), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
				image.ImageRectSize, image.ImageColor3, image.Parent = Vector2.new(512, 512), Color3.fromHex("FFB765"), gui
				lines = image
			end
			for i = 1, 2 do -- the own eyelids
				local lid, corner = Instance.new("Frame"), Instance.new("UICorner")
				lid.BackgroundColor3, lid.BorderSizePixel, lid.AnchorPoint, lid.Size, lid.Visible = Color3.fromHex("1A0D08"), 0, Vector2.new(0.5, if i == 1 then 1 else 0), UDim2.fromScale(1.7, 1.2), false
				corner.CornerRadius, corner.Parent, lid.Parent = UDim.new(0.5, 0), lid, gui
				lids[i] = lid
			end
			gui.Parent = home
			table.insert(cast.undo, function()
				gui:Destroy()
			end)
		end
		local plate = Fx.part(cast, "Stain", V(6, 0.05, 6), Color3.new(1, 1, 1))
		plate.Transparency = 1
		stain, stained = plate, Fx.picture(plate, "EspStain", Enum.NormalId.Top)
		if calm then
			return
		end
		for i = 1, 2 do
			wheels[i] = Fx.model(cast, "GearEspressoWheel") or Fx.plain(cast, { { "Wheel", V(0.5, 3, 3), V(0, 0, 0), COFFEE, Enum.PartType.Cylinder } }, V(0.5, 3, 3))
			Fx.hide(wheels[i])
			local a, b = Fx.spot(cast, body.CFrame), Fx.spot(cast, body.CFrame)
			local trail = Instance.new("Trail")
			trail.Texture, trail.TextureMode, trail.Attachment0, trail.Attachment1 = Art.of("FxEspFlow.png"), Enum.TextureMode.Stretch, a, b
			trail.Lifetime, trail.MinLength, trail.LightInfluence, trail.LightEmission, trail.FaceCamera, trail.Enabled = if i == 1 then 0.5 else 0.38, 0.05, 0.25, 0, false, false
			trail.WidthScale, trail.Transparency, trail.Parent = S({ K(0, 0.55), K(0.25, 1), K(1, 0.35) }), S(0), cast.folder
			trails[i] = { trail = trail, a = a, b = b }
		end
		for i = 1, RIVER do
			river[i] = { model = Fx.model(cast, "GearEspressoWave") or Fx.plain(cast, { { "Wave", V(3, 0.3, LONG), V(0, 0, -LONG / 2), COFFEE } }, V(3, 0.3, LONG)), a = Vector3.zero, b = Vector3.zero, born = -99, live = false, wide = 0.82 + 0.14 * roll(from, i) }
			Fx.hide(river[i].model)
		end
		for i = 1, 4 do
			splash[i] = { model = Fx.model(cast, "GearEspressoCrown") or Fx.plain(cast, { { "Crown", V(5, 2, 5), V(0, 1, 0), COFFEE } }, V(5, 2, 5)), at = CF(), born = -99, size = 0 }
			Fx.hide(splash[i].model)
		end
		for i = 1, 11 do
			local a = i * 2.4 + roll(from, i)
			beans[i] = { model = Fx.model(cast, if i % 2 == 0 then "GearEspressoDrop" else "GearEspressoBean") or Fx.plain(cast, { { "Bean", V(0.6, 0.5, 0.9), V(0, 0, 0), COFFEE, Enum.PartType.Ball } }, V(0.6, 0.5, 0.9)), v = V(math.cos(a), 0, math.sin(a)) * (7 + 9 * roll(from, i + 20)) + UP * (16 + 13 * roll(from, i + 40)) }
			Fx.hide(beans[i].model)
		end
	end

	cast = Fx.start(title(player), from, ends + AFTER, function(t, dt)
		local body, head = root(player), headOf(player)
		if not body or not head or (player:GetAttribute("EspFrom") == nil and player:GetAttribute("YawnUntil") == nil and t < ends) then
			Fx.stop(cast.name)
			return
		end
		if t < 0 then
			return
		end
		if not built then
			build(body)
		end
		local own, at = within(player), body.CFrame
		local moved = if seen then (body.Position - seen) * FLAT else Vector3.zero
		seen = body.Position
		local speed = if dt > 0 then math.min(70, moved.Magnitude / dt) else 0
		fast += (speed - fast) * math.min(1, dt * 12)
		local way = if moved.Magnitude > 0.03 then moved.Unit else at.LookVector * FLAT
		local feet = body.Position - UP * 2.9
		local hidden, runs, left = Fx.far(body.Position), t < last, last - t
		local lands = math.abs(body.AssemblyLinearVelocity.Y) < 9
		local fuel = if runs then 1 - 0.55 * soft(span(t, last - 2.5, last)) * (0.6 + 0.4 * math.sin(t * 17)) else 0 -- it sputters before it is empty
		local strong = (if runs and t > 0.22 then math.clamp((fast - 7) / 9, 0, 1) else 0) * fuel
		start = start or feet
		local where = start :: Vector3

		-- The moment it arrives
		Fx.beat(cast, t, 0, "go", function()
			heard("EsGo", body.Position, 0.7, 70)
			heard("EsSteam", body.Position, 0.55, 45)
			if splash[4] then
				splash[4].at, splash[4].born, splash[4].size = CF(where) * A(0, from % 6, 0), t, 1.15
			end
			if stain then
				local hit = Fx.ray(body.Position, UP * -7)
				stain.CFrame = CF(if hit then hit.Position + UP * 0.04 else where) * A(0, from % 6, 0)
			end
			if not calm then
				Fx.throw(Fx.spot(cast, CF(where + UP * 0.5)), "GearDrops", 14, { Color = COFFEE, EmissionDirection = Enum.NormalId.Top, Speed = N(12, 30), SpreadAngle = Vector2.new(55, 55), Acceleration = UP * -60, Lifetime = N(0.45, 0.8), Size = S({ K(0, 0.6, 0.25), K(1, 0.15) }) })
			end
		end)
		if stained and stain then
			stained.Transparency = if t < 0.06 then 1 else 0.08 + 0.92 * soft(span(t, 7, 9))
			local wide = 6 * keys(t, { 0.04, 0.4, 0.16, 1.1, 0.26, 1 })
			stain.Size = V(wide, 0.05, wide)
		end
		for i, one in beans do
			local clear = t > 1.1 or (own and t < 0.06)
			if clear and i <= 6 and strong > 0.35 and not own and not hidden then -- a few come along, hopping down the river
				local hop, side = (t * 1.9 + i * 0.37) % 1, (i % 2 * 2 - 1) * (0.5 + 0.28 * i)
				local p = feet - way * (2.2 + i * 1.5) + way:Cross(UP) * side + UP * (0.5 + 7.2 * hop * (1 - hop))
				Fx.set(one.model, CF(p) * A(t * 8 + i, i, t * 6), Vector3.one * (if i % 2 == 0 then 0.42 else 0.6) * math.min(1, strong * 1.3), 0)
			elseif clear then
				Fx.hide(one.model)
			else
				local p = where + UP * 0.8 + one.v * t - UP * 34 * t * t
				local v = one.v - UP * 68 * t
				Fx.set(one.model, if i % 2 == 0 then CFrame.lookAlong(p, v) else CF(p) * A(t * (7 + i), i, t * 5), Vector3.one * (0.75 + 0.5 * roll(from, i + 60)) * (1 - soft(span(t, 0.9, 1.1))), 0)
			end
		end
		for _, one in splash do
			local age = t - one.born
			if age > 0.62 or one.size == 0 then
				Fx.hide(one.model)
			else -- up out of the floor, a breath, and it falls back into itself
				local high, wide = keys(age, { 0, 0.05, 0.08, 1.25, 0.16, 1, 0.3, 0.8, 0.5, 0.1, 0.62, 0.02 }), keys(age, { 0, 0.45, 0.1, 0.95, 0.3, 1.12, 0.62, 1.3 })
				Fx.set(one.model, one.at, V(wide, high, wide) * one.size, if age > 0.56 then 1 else 0)
			end
		end

		-- Eyes as large as eggs, and steam out of both ears
		local stare = if t < 0.9 then keys(t, { 0, 0, 0.06, 1.75, 0.13, 1.25, 0.2, 1.5, 0.3, 1.35, 0.75, 1.3, 0.9, 1 }) elseif runs then 1 + (if left < 1.4 then -0.35 * math.abs(math.sin(t * 9)) else 0.18 * math.max(0, math.sin(t * 1.3)) ^ 12) else 1 - over(span(t - last, 0, 0.22), 1.2)
		local wide = head.Size.Y * 0.52 * math.max(0, stare)
		local jitter = if calm or not runs then 0 else 0.025
		for i, eye in eyes do
			if own or hidden or wide < 0.03 then
				Fx.hide(eye)
			else
				local side = if i == 1 then -1 else 1
				local out_ = head.Size.Z * 0.5 + 0.06 + 0.35 * math.max(0, stare - 1)
				Fx.set(eye, head.CFrame * CF(side * (0.24 * head.Size.X + 0.06 * wide) + math.sin(t * 61 + i * 2) * jitter, 0.1 * head.Size.Y + math.sin(t * 53 + i) * jitter, -out_) * A(0, side * -0.06, side * 0.05), V(wide, wide * (if i == 1 then 1 else 0.88), wide * 0.55), 0)
			end
		end
		for i, one in ears do
			local side = if i == 1 then -1 else 1
			if own then -- for the own eyes it blows past at the edge of the view
				local camera = workspace.CurrentCamera
				one.spot.WorldCFrame = camera.CFrame * CF(side * 2.5, -0.6, -2.2) * A(0.3, side * -2.2, 0)
			else
				one.spot.WorldCFrame = CFrame.lookAlong((head.CFrame * CF(side * (head.Size.X * 0.5 + 0.1), 0.12, 0)).Position, (head.CFrame.RightVector * side - way * 0.55 * strong + UP * 0.18).Unit)
			end
			one.steam.Enabled = not calm and not hidden and runs
			one.steam.Rate = (if own then 5 elseif t < 0.9 then 34 else 11 + 4 * strong) * Fx.few(4) / 4 * (if left < 2 then (if math.sin(t * 14) > 0 then 1 else 0.1) else 1)
		end

		-- Legs that are a wheel, coffee that twists round the body, and the river that it runs on
		spin += dt * (13 + 11 * strong)
		for i, wheel in wheels do
			local side = if i == 1 then -1 else 1
			if strong < 0.15 or own or hidden then
				Fx.hide(wheel)
			else
				local bounce = if lands then 0.1 * math.abs(math.sin(spin * 1.5)) else 0
				Fx.set(wheel, CFrame.lookAlong(feet + UP * (1.48 + bounce), way) * CF(0.48 * side, 0, 0) * A(-spin - i, 0, 0), V(1, 0.94, 0.94), 0)
			end
		end
		legs(strong >= 0.15 and not own and not hidden and #wheels > 0)
		for i, one in trails do
			local turn, r = t * 11 + i * math.pi, 1.5 + 0.25 * math.sin(t * 5 + i)
			local centre = CFrame.lookAlong(feet + UP * 2.1 - way * 0.6, way)
			local place = centre * A(0, 0, turn)
			if own then -- round the edge of the view, and past it
				local ring = workspace.CurrentCamera.CFrame * CF(4.3 * math.cos(turn), 2.35 * math.sin(turn) - 0.1, -4.6)
				one.a.WorldCFrame, one.b.WorldCFrame = ring, ring * CF(0.75 * math.cos(turn), 0.5 * math.sin(turn), 0.3)
				one.trail.Lifetime = 0.16
			else
				one.a.WorldCFrame, one.b.WorldCFrame = place * CF(0, r, 0), place * CF(0, r + 1.1, 0.5)
			end
			one.trail.Enabled = strong > 0.3 and not hidden
		end
		local on = live
		if strong > 0.25 and lands and not hidden then
			if not on or not on.live then
				next_ = next_ % RIVER + 1
				on = river[next_]
				if on then
					on.a, on.b, on.born, on.live = feet - way * 0.5, feet, t, true
					live = on
				end
			end
			if on then
				on.b = feet + UP * 0.02
				if (on.b - on.a).Magnitude > PIECE then
					on.live = false
				end
			end
		elseif on then
			on.live = false
		end
		for _, one in river do
			local age = t - one.born
			local long = (one.b - one.a).Magnitude
			if age > 1.5 or long < 0.3 then
				Fx.hide(one.model)
			else
				local sinks = soft(span(age, 0.75, 1.45))
				local high = keys(age, { 0, 0.1, 0.1, 1.5, 0.22, 1 }) * (1 - 0.92 * sinks)
				local place = CFrame.lookAt(one.a, one.b)
				Fx.set(one.model, place * CF(0, 0.03 - 0.12 * sinks, 0.35), V(one.wide * (1 + 0.25 * sinks), high * 1.15, (long + 0.9) / LONG), if age > 1.45 then 1 else soft(span(age, 1.1, 1.45)) * 0.9)
			end
		end
		stepped += moved.Magnitude
		if runs and lands and strong > 0.2 and stepped > 6.5 and not hidden then
			stepped, foot = 0, -foot
			if #splash > 0 then
				local one = splash[if foot > 0 then 1 elseif (t * 10) % 2 < 1 then 2 else 3]
				if own then -- it splashes up in front, where one can see it
					one.at, one.born, one.size = CF(feet + way * 8.5 + way:Cross(UP) * 2.9 * foot) * A(0, t * 3, 0), t, 0.42
				else
					one.at, one.born, one.size = CF(feet + way:Cross(UP) * 0.8 * foot - way * 0.6) * A(0, t * 3, 0), t, 0.34
				end
			end
			heard("EsStep", feet, 0.22, 24)
			if player == Players.LocalPlayer then
				GearFxEspresso.Step(0.5)
			end
		end
		cast.anchor.CFrame = CF(feet + UP * 2.2)
		if t < 0.45 and not calm then
			Fx.knock(light, t, { 0, 3.4, 0.08, 2, 0.2, 1.1, 0.35, 0.6 })
		else
			light.Brightness = 1.1 * strong * (0.85 + 0.15 * math.sin(t * 23)) * Fx.dim()
			light.Enabled = light.Brightness > 0.02
		end

		-- Empty. The eyes fall shut, everything in the body wants to lie down
		local since = t - last
		Fx.beat(cast, t, last, "dry", function()
			heard("EsDry", body.Position, 0.4, 35)
			if not calm and not own then
				for _, one in ears do -- what was left in there
					Fx.throw(one.spot, "PaperPuff", 2, { Color = Color3.fromHex("B9AEA0"), EmissionDirection = Enum.NormalId.Top, Speed = N(1, 3), SpreadAngle = Vector2.new(30, 30), Lifetime = N(0.7, 1), Size = Fx.swell(0.3, 0.9, 1.3, 0.2), Transparency = Fx.fade(0.2, 0.3) })
				end
			end
		end)
		local wake = ends - last
		for i = 0, 1 do
			Fx.beat(cast, since, 0.35 + i * math.max(2.2, wake * 0.5), `yawn {i}`, function()
				heard("EsYawn", head.Position, 0.5, 45)
			end)
		end
		local second = 0.35 + math.max(2.2, wake * 0.5)
		local gape = math.max(keys(since, { 0.1, 0, 0.6, 1, 1.3, 1, 1.75, 0 }), if wake > 4.5 then 0.8 * keys(since, { second, 0, second + 0.4, 1, second + 0.9, 1, second + 1.3, 0 }) else 0)
		if since > 0 and not own and not hidden and since < wake then -- a bubble of sleep, which grows with every breath and bursts when it is over
			local one = bubble
			if not one then
				one = Fx.part(cast, "Bubble", V(0.1, 0.1, 0.1), Color3.fromHex("4A9CC4"), Enum.Material.Neon)
				;(one :: any).Shape = Enum.PartType.Ball
				bubble = one
			end
			local breath = (1 - math.cos(since * 2.6)) / 2
			local size = head.Size.Y * soft(span(since, 1.2, 2)) * (0.45 + 0.85 * breath)
			local b = one :: BasePart
			b.Size, b.Transparency = Vector3.one * math.max(0.05, size), if size < 0.06 then 1 else 0.42
			b.CFrame = head.CFrame * CF(0.2 * head.Size.X, -0.1, -head.Size.Z / 2 - size * 0.45)
		end
		Fx.beat(cast, since, wake, "pop", function()
			local b = bubble
			if b and not hidden then
				heard("EsPop", b.Position, 0.4, 30)
				Fx.throw(Fx.spot(cast, b.CFrame), "GearPop", 1, { Speed = 0, Lifetime = 0.16, Size = 1.6 })
			end
		end)
		if bubble and since >= wake then
			bubble.Transparency = 1
		end
		-- The pose that Stepped gives the body
		if t < 0.5 then
			pose, much = { WAKES }, keys(t, { 0, 1, 0.16, 1, 0.42, 0 })
		elseif runs then
			pose, much = { RUNS }, strong
		else
			pose, much = { SLUMPS, YAWNS }, gape
		end

		-- The own eyes: wide at once, a hum in the picture, and later two lids that are far too heavy
		if player == Players.LocalPlayer then
			if lines then
				local power = if runs then math.min(1, 0.25 + 0.6 * strong) * fuel else 0
				power = math.max(power, if t < 0.07 and Fx.flashes() then 1 else 0)
				lines.ImageTransparency = 1 - power * 0.95
				local which = if Fx.flashes() then math.floor(t * 12) % 4 else 0
				lines.ImageRectOffset = Vector2.new(which % 2 * 512, which // 2 * 512)
				local size = 1.14 + 0.05 * math.sin(t * 15) + (if t < 0.2 then 0.35 * (1 - span(t, 0, 0.2)) else 0)
				lines.Size = UDim2.fromScale(size, size)
			end
			if runs then
				Fx.push(if t < 0.5 then keys(t, { 0, -3, 0.06, 6, 0.5, 3 }) else 3 * strong + 0.7 * math.max(0, math.sin(t * 9)) ^ 6, 0)
			end
			local shut = if since < 0 then 0 else math.max(keys(since, { 0, 0, 0.25, 0.5, 0.35, 0.3, 0.9, 0.78, 1.15, 0.82, 1.4, 0.12, 1.8, 0.24 }) * (1 - soft(span(since, wake - 0.5, wake))), if wake > 4.5 then 0.62 * keys(since, { second, 0, second + 0.5, 1, second + 0.8, 1, second + 1, 0 }) else 0)
			for i, lid in lids do
				lid.Visible = shut > 0.01
				lid.Position = UDim2.fromScale(0.5, if i == 1 then -0.16 + 0.66 * shut else 1.16 - 0.66 * shut)
			end
		end
	end)
	if not calm then
		local link = RunService.Stepped:Connect(function()
			local character = player.Character
			if not character or not character.Parent or Fx.own(player) then
				return
			end
			if #pose == 2 then -- slumped, and a yawn goes through it
				local awake = workspace:GetServerTimeNow() - from
				local slack = soft(span(awake, last, last + 0.4)) * (1 - soft(span(awake, ends - 0.4, ends)))
				Poses.apply(character, pose[1], slack * 0.85)
				if much > 0.02 then
					Poses.apply(character, pose[2], much)
				end
			elseif much > 0.02 then
				Poses.apply(character, pose[1], much)
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
	table.insert(cast.undo, function()
		hid = true
		legs(false)
	end)
end

-- Called a few times each second for everybody, as for Overtime.
local known: { [Player]: number } = {}
function GearFxEspresso.Watch(player: Player, clock: number)
	local from, till = player:GetAttribute("EspFrom") :: number?, player:GetAttribute("EspUntil") :: number?
	if not from or not till then
		known[player] = nil
		return
	end
	local paid = (player:GetAttribute("YawnUntil") or till) :: number
	if known[player] ~= from and clock < paid and root(player) then
		known[player] = from
		run(player, from, till, paid)
	end
end

function GearFxEspresso.Off(event: any)
	local player = Players:GetPlayerByUserId(event.who or event.by)
	if player then
		Fx.stop(title(player))
		Fx.stop(`Cup {player.UserId}`)
	end
end

function GearFxEspresso.Gone(player: Player)
	known[player] = nil
	Fx.stop(title(player))
	Fx.stop(`Cup {player.UserId}`)
end

return GearFxEspresso
