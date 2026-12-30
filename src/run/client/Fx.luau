--!strict
-- Short effects for moments the server decides: dust, sparks, steam, feathers and stars. The textures are baked with Flare, see
-- vfx/CapsuleRun. Only looks. Every effect cleans up after itself, nothing is drawn far away, and reduced motion halves it.
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Fx = {}

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(script.Parent:WaitForChild("Obey"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Players = game:GetService("Players")
local Ui = require(script.Parent:WaitForChild("Ui"))
local FAR, MOST = 130, 14
local MINT, WARM = Color3.fromHex("4FD6A0"), Color3.fromHex("FFC24A")
local V, S, N = Vector3.new, NumberSequence.new, NumberRange.new
local alive = 0
local random = Random.new()

local function seen(at: Vector3): boolean
	return alive < MOST and (workspace.CurrentCamera.CFrame.Position - at).Magnitude < FAR
end

-- An invisible part that carries emitters for a few seconds.
local function stand(at: CFrame, seconds: number): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency, part.CFrame = "Fx", V(0.2, 0.2, 0.2), 1, at
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = workspace
	alive += 1
	part.Destroying:Once(function()
		alive -= 1
	end)
	Debris:AddItem(part, seconds)
	return part
end

local function emit(on: Instance, art: string, count: number, props: { [string]: any })
	local item = Instance.new("ParticleEmitter") :: any
	item.Texture, item.Enabled, item.Rate = Art.of(`Fx{art}.png`), false, 0
	for key, value in props do
		item[key] = value
	end
	item.Parent = on
	item:Emit(math.ceil((if Ui.calm() then count / 2 else count) * Obey.look().particles))
end

-- One film of rolling gas. Its picture fills about half of each frame, so the size is twice what you see.
local function gas(on: Instance, art: string, count: number, size: number, life: number, props: { [string]: any }?)
	local all: { [string]: any } = {
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 1.1), NumberSequenceKeypoint.new(1, size * 2.2, size * 0.3) }),
		Lifetime = N(life * 0.8, life), Speed = N(0.5, 2), SpreadAngle = Vector2.new(30, 30), Rotation = N(-25, 25), RotSpeed = N(-14, 14),
		LightInfluence = 0.55, Drag = 2, Transparency = S(0.12), ZOffset = 1.5, -- in front of the floor it rolls over
	}
	for key, value in props or {} :: { [string]: any } do
		all[key] = value
	end
	emit(on, art, count, all)
end

local function sparks(on: Instance, count: number, speed: number, props: { [string]: any }?)
	local all: { [string]: any } = {
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7, 0.35), NumberSequenceKeypoint.new(1, 0.1) }), Squash = S(-1.4), Lifetime = N(0.25, 0.9), Speed = N(speed * 0.35, speed),
		SpreadAngle = Vector2.new(75, 75), Acceleration = V(0, -60, 0), Drag = 1.5, Orientation = Enum.ParticleOrientation.VelocityParallel,
		LightEmission = 1, LightInfluence = 0, Brightness = 3, Color = ColorSequence.new(Color3.fromHex("FFF3C4"), Color3.fromHex("FF8A2A")),
	}
	for key, value in props or {} :: { [string]: any } do
		all[key] = value
	end
	emit(on, "Streak", count, all) -- Studio lays the width of a picture along the flight, so the picture lies on its side
end

-- Something this heavy leaves dust where it steps. strength is 0 to 1.
function Fx.Step(at: Vector3, strength: number, claws: boolean?)
	if not seen(at) then
		return
	end
	local part = stand(CFrame.new(at + Vector3.yAxis * (0.6 + 1.6 * strength)), 1.6)
	gas(part, "DustPuff", 1, 2 + 5 * strength, 0.6 + 0.6 * strength, { Transparency = S(0.75 - 0.5 * strength) })
	if claws then
		sparks(part, random:NextInteger(5, 9), 26, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(60, 60) })
	end
end

-- Warm breath from an open mouth. mouth looks where the breath goes.
function Fx.Roar(mouth: CFrame, ground: number)
	if not seen(mouth.Position) then
		return
	end
	local part = stand(mouth, 2)
	for i, size in { 4.5, 2.6, 3.4 } do
		task.delay((i - 1) * 0.12, function()
			if part.Parent then
				gas(part, "Steam", 1, size, 0.7, { EmissionDirection = Enum.NormalId.Front, Speed = N(13, 19), SpreadAngle = Vector2.new(9 * i, 9 * i), Transparency = S(0.45), Drag = 3 })
			end
		end)
	end
	local floor = CFrame.new(mouth.X, ground, mouth.Z)
	for _ = 1, 5 do
		local spot = Instance.new("Attachment")
		spot.Parent = part
		spot.WorldPosition = (floor * CFrame.Angles(0, random:NextNumber(0, 6.28), 0) * CFrame.new(0, 0.3, random:NextNumber(3, 12))).Position
		gas(spot, "DustPuff", 1, random:NextNumber(1, 2.8), 0.8, { Transparency = S(0.55) })
	end
end

-- Pieces that break off and jump away.
function Fx.Chips(at: Vector3, back: Vector3)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FxChips", workspace
	Debris:AddItem(folder, 3.5)
	for _ = 1, if Ui.calm() then 7 else 16 do
		local chip = Instance.new("Part")
		local size = random:NextNumber(0.3, 1.1)
		chip.Size, chip.Color, chip.Material = V(size, size * random:NextNumber(0.3, 0.8), size * random:NextNumber(0.5, 1)), Color3.fromHex("C9D0D2"):Lerp(Color3.fromHex("7C8286"), random:NextNumber()), Enum.Material.Concrete
		chip.CFrame = CFrame.new(at + random:NextUnitVector() * 1.5) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		chip.CanTouch, chip.CanQuery, chip.CastShadow, chip.CollisionGroup = false, false, false, "Default"
		chip.CustomPhysicalProperties = PhysicalProperties.new(0.2, 0.6, 0.25)
		chip.Parent = folder
		local way = (back + random:NextUnitVector() * 0.7 + Vector3.yAxis * 0.35).Unit
		chip.AssemblyLinearVelocity, chip.AssemblyAngularVelocity = way * random:NextNumber(24, 52), random:NextUnitVector() * 14
		TweenService:Create(chip, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, random:NextNumber(1.8, 2.8)), { Size = V(0.05, 0.05, 0.05) }):Play()
	end
end

-- Head first into a wall. nose looks at the wall, ground is the height of the floor.
function Fx.Crash(nose: CFrame, ground: number)
	local at = nose.Position
	if not seen(at) then
		return
	end
	local part = stand(nose, 2.4)
	if not Ui.calm() and not Settings.of(Players.LocalPlayer, "NoFlash") then
		emit(part, "Flash", 1, { Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 9), NumberSequenceKeypoint.new(1, 13) }), Lifetime = N(0.09), Speed = N(0), Rotation = N(0, 360), LightEmission = 1, LightInfluence = 0, Brightness = 2, Color = ColorSequence.new(Color3.fromHex("FFE9B8")) })
	end
	gas(part, "DustBurst", 1, 13, 1.2, { Transparency = S(0.05) })
	sparks(part, 18, 48, { EmissionDirection = Enum.NormalId.Back })
	for i, size in { 8, 6 } do
		task.delay(0.06 * i, function()
			if part.Parent then
				local spot = Instance.new("Attachment")
				spot.Parent = part
				spot.WorldPosition = V(at.X, ground + 2, at.Z) + nose.RightVector * (if i == 1 then -5 else 6.5) - nose.LookVector * (1 + i)
				gas(spot, "DustBurst", 1, size, 1.1)
			end
		end)
	end
	Fx.Chips(at - nose.LookVector * 1.2, -nose.LookVector)
	local crack = Instance.new("Part")
	crack.Name, crack.Size, crack.Transparency = "Fx", V(15, 0.05, 15), 1
	crack.CFrame = CFrame.new(at.X, ground + 0.06, at.Z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0)
	crack.Anchored, crack.CanCollide, crack.CanTouch, crack.CanQuery, crack.CastShadow = true, false, false, false, false
	local picture = Instance.new("Decal")
	picture.Texture, picture.Face, picture.Transparency, picture.Parent = Art.of("FxCracks.png"), Enum.NormalId.Top, 0.1, crack
	crack.Parent = workspace
	Debris:AddItem(crack, 7.6)
	TweenService:Create(picture, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 6), { Transparency = 1 }):Play()
end

-- Feathers burst out, brake in the air and sink.
function Fx.Feathers(at: Vector3, count: number)
	if seen(at) then
		emit(stand(CFrame.new(at), 4), "Feather", count, {
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0.4), NumberSequenceKeypoint.new(1, 0.8, 0.3) }), Lifetime = N(1.4, 3), Speed = N(9, 26), SpreadAngle = Vector2.new(180, 180), Drag = 6,
			Acceleration = V(0, -13, 0), Rotation = N(0, 360), RotSpeed = N(-150, 150), LightInfluence = 0.7, Color = ColorSequence.new(Color3.fromHex("FFFBF0")),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }),
		})
	end
end

-- Cold air that creeps over the floor of a cold room for as long as the room is there.
function Fx.Mist(room: BasePart)
	if room:FindFirstChildOfClass("ParticleEmitter") then
		return
	end
	local mist = Instance.new("ParticleEmitter")
	mist.Texture, mist.Rate = Art.of("FxDustPuff.png"), math.clamp(room.Size.X * room.Size.Z / 420, 2, 14) * Obey.look().particles * (if Ui.calm() then 0.5 else 1)
	mist.FlipbookLayout, mist.FlipbookMode, mist.FlipbookFramerate = Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.Loop, N(6)
	mist.FlipbookStartRandom = true
	mist.Size, mist.Lifetime, mist.Speed, mist.SpreadAngle = S(15, 24), N(5, 8), N(0.4, 1.2), Vector2.new(85, 85)
	mist.Squash = S(-0.9) -- flat, like something that lies on the floor
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.9), NumberSequenceKeypoint.new(0.7, 0.91), NumberSequenceKeypoint.new(1, 1) })
	mist.Color, mist.LightInfluence, mist.LightEmission, mist.Rotation = ColorSequence.new(Color3.fromHex("BFE4FF")), 0.7, 0.1, N(-12, 12)
	mist.Parent = room
end

-- Knee deep in water, one step.
function Fx.Splash(at: Vector3)
	if seen(at) then
		sparks(stand(CFrame.new(at), 1), 7, 15, {
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(50, 50), Lifetime = N(0.25, 0.55), Drag = 0, LightEmission = 0, LightInfluence = 0.6, Brightness = 1,
			Color = ColorSequence.new(Color3.fromHex("D6F6FA")), Squash = S(0.4),
		})
	end
end

-- A gem that catches the light.
function Fx.Sparkle(at: Vector3)
	if seen(at) then
		local part = stand(CFrame.new(at), 1.5)
		emit(part, "Star", 9, { Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6, 0.2), NumberSequenceKeypoint.new(0.4, 1.6, 0.6), NumberSequenceKeypoint.new(1, 0) }), Lifetime = N(0.4, 0.9), Speed = N(10, 22), SpreadAngle = Vector2.new(180, 180), Drag = 4, Rotation = N(-30, 30), RotSpeed = N(-90, 90), LightInfluence = 0, LightEmission = 0.8, Color = ColorSequence.new(Color3.fromHex("BFF6FF")) })
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("BFF6FF"), 34, 5, false, part
		TweenService:Create(light, TweenInfo.new(0.9), { Brightness = 0 }):Play()
	end
end

-- Somebody feels better.
function Fx.Heal(at: Vector3)
	if seen(at) then
		emit(stand(CFrame.new(at), 2), "Star", 4, { Size = S(0.7, 0.2), Lifetime = N(0.8, 1.4), Speed = N(3, 6), SpreadAngle = Vector2.new(60, 60), EmissionDirection = Enum.NormalId.Top, Rotation = N(-30, 30), LightInfluence = 0, LightEmission = 0.3, Color = ColorSequence.new(MINT) })
	end
end

-- Steam from something that is too hot to hold. heat is 0 to 1.
function Fx.Hot(at: Vector3, heat: number)
	if seen(at) then
		gas(stand(CFrame.new(at), 1.6), "Steam", 1, 1.6 + 2.2 * heat, 0.8, { EmissionDirection = Enum.NormalId.Top, Speed = N(4, 7), Transparency = S(0.75 - 0.35 * heat) })
	end
end

-- Dust that flies through a box, the way the box looks. The caller sets how much.
function Fx.Wind(box: BasePart): ParticleEmitter
	local lines = Instance.new("ParticleEmitter")
	lines.Texture, lines.Rate, lines.EmissionDirection = Art.of("FxStreak.png"), 0, Enum.NormalId.Front
	lines.Size, lines.Squash, lines.Orientation = S(0.5, 0.25), S(-2.6), Enum.ParticleOrientation.VelocityParallel
	lines.Speed, lines.Lifetime, lines.SpreadAngle = N(58, 90), N(0.5, 0.8), Vector2.new(4, 4)
	lines.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(1, 1) })
	lines.Color, lines.LightInfluence, lines.LightEmission = ColorSequence.new(Color3.fromHex("E8F0F2")), 0.3, 0.2
	lines.Parent = box
	return lines
end

-- A lamp gives up, always at one end of the tube.
function Fx.Lamp(lamp: BasePart)
	local at = lamp.CFrame * CFrame.new(lamp.Size.X * 0.42 * (if random:NextNumber() < 0.5 then -1 else 1), -0.4, 0)
	if (workspace.CurrentCamera.CFrame.Position - at.Position).Magnitude > FAR then
		return
	end
	local part = stand(at, 1.8)
	sparks(part, random:NextInteger(10, 18), 20, { EmissionDirection = Enum.NormalId.Bottom, Lifetime = N(0.4, 1.1), SpreadAngle = Vector2.new(88, 88) })
	if not Ui.calm() then
		emit(part, "Flash", 1, { Size = S(4), Lifetime = N(0.08), Speed = N(0), Rotation = N(0, 360), LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(Color3.fromHex("CFE6FF")) })
	end
end

-- Steam from both door posts. frame stands on the floor in the middle of the doorway and looks out of it.
function Fx.Doors(frame: CFrame, half: number, high: number)
	if not seen(frame.Position) then
		return
	end
	local part = stand(frame, 2.6)
	for i, spot in { { -1, 0.6, 4.6 }, { 1, 0.8, 4 }, { 1, high - 0.8, 2.6 }, { -1, high - 0.6, 2.2 } } do
		task.delay((i - 1) * 0.08, function()
			if part.Parent then
				local jet = Instance.new("Attachment")
				jet.CFrame = CFrame.lookAt(V(spot[1] * half, spot[2], -0.6), V(spot[1] * half * 0.4, spot[2] + 0.6, -5))
				jet.Parent = part
				gas(jet, "Steam", 2, spot[3], 1.1, { EmissionDirection = Enum.NormalId.Front, Speed = N(5, 12), SpreadAngle = Vector2.new(14, 14), Transparency = S(0.35), Acceleration = V(0, 3, 0) })
			end
		end)
	end
end

-- The job is done: one ring of light across the floor and a few stars.
function Fx.Aboard(at: Vector3)
	local part = stand(CFrame.new(at), 2.4)
	emit(part, "Star", 8, { Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0.2), NumberSequenceKeypoint.new(0.3, 1, 0.4), NumberSequenceKeypoint.new(1, 0) }), Lifetime = N(0.7, 1.4), Speed = N(9, 17), SpreadAngle = Vector2.new(48, 48), Acceleration = V(0, -22, 0), Drag = 1, Rotation = N(-30, 30), RotSpeed = N(-120, 120), LightInfluence = 0, LightEmission = 0.3 })
	local plate = Instance.new("Part")
	plate.Name, plate.Size, plate.Transparency, plate.CFrame = "Fx", V(1, 0.05, 1), 1, CFrame.new(at.X, at.Y + 0.15, at.Z)
	plate.Anchored, plate.CanCollide, plate.CanTouch, plate.CanQuery, plate.CastShadow = true, false, false, false, false
	local gui, ring, corner, line = Instance.new("SurfaceGui"), Instance.new("Frame"), Instance.new("UICorner"), Instance.new("UIStroke")
	gui.Face, gui.SizingMode, gui.CanvasSize, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(512, 512), 0
	ring.Size, ring.Position, ring.BackgroundColor3, ring.BackgroundTransparency = UDim2.fromScale(0.86, 0.86), UDim2.fromScale(0.07, 0.07), MINT, 0.85
	corner.CornerRadius, line.Color, line.Thickness = UDim.new(1, 0), MINT, 22
	corner.Parent, line.Parent, ring.Parent, gui.Parent, plate.Parent = ring, ring, gui, plate, workspace
	Debris:AddItem(plate, 1)
	TweenService:Create(plate, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = V(17, 0.05, 17) }):Play()
	TweenService:Create(line, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1, Thickness = 3 }):Play()
	TweenService:Create(ring, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
end

-- Five uneven stars that circle a dizzy head. Call turn every frame, and done when it is over.
export type Stars = { turn: (CFrame, number) -> (), done: () -> () }
function Fx.Stars(): Stars
	local list: { { part: Part, size: number, pace: number, lift: number } } = {}
	for i, size in { 1.7, 1, 1.35, 0.85, 1.2 } do
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "FxStar", V(0.1, 0.1, 0.1), 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		local gui, picture = Instance.new("BillboardGui"), Instance.new("ImageLabel")
		gui.Size, gui.LightInfluence, gui.MaxDistance = UDim2.fromScale(size, size), 0, FAR
		picture.Size, picture.BackgroundTransparency, picture.Image, picture.ImageColor3 = UDim2.fromScale(1, 1), 1, Art.of("FxStar.png"), if i == 4 then WARM else Color3.new(1, 1, 1)
		picture.Parent, gui.Parent, part.Parent = gui, part, workspace
		list[i] = { part = part, size = size, pace = i * 1.31, lift = (i % 3 - 1) * 0.35 }
	end
	return {
		turn = function(head: CFrame, clock: number)
			for i, star in list do
				local angle = clock * 4.2 + star.pace
				star.part.CFrame = CFrame.new(head.Position + V(math.cos(angle) * 2.4, 2.1 + star.lift + math.sin(clock * 6 + i) * 0.2, math.sin(angle) * 2.4))
			end
		end,
		done = function()
			for _, star in list do
				star.part:Destroy()
			end
		end,
	}
end

return Fx
