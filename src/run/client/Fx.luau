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

-- The clouds that were filmed in 3D, and what stands in for them in a live game until they are uploaded. Both have 8 by 8 frames.
local OLD = { Puff = "DustPuff", Billow = "DustPuff" } :: { [string]: string }
local function picture(art: string): string
	if art == "Jet" then -- the same puff, but it is steam, so the older steam stands in for it
		return Art.either("FxPuff.png", "FxSteam.png")
	end
	return if OLD[art] then Art.either(`Fx{art}.png`, `Fx{OLD[art]}.png`) else Art.of(`Fx{art}.png`)
end

local function emit(on: Instance, art: string, count: number, props: { [string]: any })
	local item = Instance.new("ParticleEmitter") :: any
	item.Texture, item.Enabled, item.Rate = picture(art), false, 0
	for key, value in props do
		item[key] = value
	end
	item.Parent = on
	item:Emit(math.ceil((if Ui.calm() then count / 2 else count) * Obey.look().particles))
end

-- The wet floor is see-through for its reflections (MirrorController), and Roblox draws a see-through floor over every cloud on it.
-- So it dries for as long as something lies on it, then the reflections fade back in.
local dry: { [BasePart]: { till: number } } = {}
local wet: { [BasePart]: number } = setmetatable({}, { __mode = "k" }) :: any -- how clear each floor was before
local function matt(at: Vector3, seconds: number)
	for _, floor in workspace:GetPartBoundsInBox(CFrame.new(at), V(26, 3, 26)) do
		local till = os.clock() + seconds
		local now = dry[floor]
		if now then
			now.till = math.max(now.till, till)
		elseif floor.Name == "Floor" and floor.Transparency > 0 and floor.Transparency < 1 then
			local entry = { till = till }
			wet[floor] = wet[floor] or floor.Transparency
			dry[floor] = entry
			TweenService:Create(floor, TweenInfo.new(0.1), { Transparency = 0 }):Play()
			task.spawn(function()
				while os.clock() < entry.till do
					task.wait(entry.till - os.clock())
				end
				dry[floor] = nil
				TweenService:Create(floor, TweenInfo.new(0.5), { Transparency = wet[floor] }):Play()
			end)
		end
	end
end

-- One painted cloud that swells and thins out. Its picture fills about two thirds of each frame.
local function gas(on: Instance, art: string, count: number, size: number, life: number, props: { [string]: any }?)
	local all: { [string]: any } = {
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.8), NumberSequenceKeypoint.new(0.3, size * 1.4, size * 0.2), NumberSequenceKeypoint.new(1, size * 1.85, size * 0.3) }),
		Lifetime = N(life * 0.8, life), Speed = N(0.5, 2), SpreadAngle = Vector2.new(30, 30), Rotation = N(-25, 25), RotSpeed = N(-14, 14),
		LightInfluence = 0.4, Drag = 2, Transparency = S(0.05), ZOffset = 1.5, -- in front of the floor it rolls over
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
	gas(part, "DustPuff", if strength > 0.55 then 2 else 1, 1.4 + 2.6 * strength, 0.5 + 0.5 * strength, { Transparency = S(math.max(0.2, 0.6 - 0.45 * strength)), Speed = N(0.5, 2 + 3 * strength), SpreadAngle = Vector2.new(70, 70) })
	if claws then -- low and wide, like steel over a stone floor
		local low = Instance.new("Attachment")
		low.Position, low.Parent = V(0, -0.4 - 1.5 * strength, 0), part
		sparks(low, random:NextInteger(9, 14), 30, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(82, 82), Acceleration = V(0, -36, 0) })
	end
end

-- Warm breath from an open mouth. mouth looks where the breath goes.
function Fx.Roar(mouth: CFrame, ground: number)
	if not seen(mouth.Position) then
		return
	end
	local part = stand(mouth, 2)
	if Art.known("FxCurl.png") then -- a snort first: one curl from each nostril
		for i, turn in { -26, 30 } do
			local hole = Instance.new("Attachment")
			hole.CFrame, hole.Parent = CFrame.new(turn / 34, 0.5, 0) * CFrame.Angles(math.rad(-8), math.rad(-turn), 0), part
			emit(hole, "Curl", 1, { EmissionDirection = Enum.NormalId.Front, Speed = N(6 + i), Drag = 3.5, SpreadAngle = Vector2.zero, Lifetime = N(0.8 + 0.12 * i), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.35, 2.6 + 0.5 * i), NumberSequenceKeypoint.new(1, 3.4 + 0.5 * i) }),
				Rotation = N(turn), RotSpeed = N(-turn * 1.4), LightInfluence = 0.3, ZOffset = 1.5, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.6, 0.2), NumberSequenceKeypoint.new(1, 1) }) })
		end
	end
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

-- Pieces that break off and jump away. lumps: how many of them are real lumps of wall.
function Fx.Chips(at: Vector3, back: Vector3, lumps: number?)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FxChips", workspace
	Debris:AddItem(folder, 3.5)
	for i = 1, if Ui.calm() then 7 else 16 do
		local chip = Instance.new("Part")
		local lump = i <= (lumps or 0)
		local size = if lump then random:NextNumber(1.3, 2.3) else random:NextNumber(0.3, 1.1)
		if i % 3 ~= 0 then
			chip.Shape = if i % 3 == 1 then Enum.PartType.CornerWedge else Enum.PartType.Wedge
		end
		chip.Size, chip.Color, chip.Material = V(size, size * random:NextNumber(0.3, 0.8), size * random:NextNumber(0.5, 1)), Color3.fromHex("C9D0D2"):Lerp(Color3.fromHex("7C8286"), random:NextNumber()), Enum.Material.Concrete
		chip.CFrame = CFrame.new(at + random:NextUnitVector() * 1.5) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		chip.CanTouch, chip.CanQuery, chip.CastShadow, chip.CollisionGroup = false, false, false, "Default"
		chip.CustomPhysicalProperties = PhysicalProperties.new(0.2, 0.6, 0.25)
		chip.Parent = folder
		local way = (back + random:NextUnitVector() * 0.7 + Vector3.yAxis * 0.35).Unit
		chip.AssemblyLinearVelocity, chip.AssemblyAngularVelocity = way * (if lump then random:NextNumber(14, 26) else random:NextNumber(24, 52)), random:NextUnitVector() * 14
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
	matt(V(at.X, ground, at.Z), 1.7)
	if not Ui.calm() and not Settings.of(Players.LocalPlayer, "NoFlash") then
		emit(part, "Flash", 1, { Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 9), NumberSequenceKeypoint.new(1, 13) }), Lifetime = N(0.09), Speed = N(0), Rotation = N(0, 360), LightEmission = 1, LightInfluence = 0, Brightness = 2, Color = ColorSequence.new(Color3.fromHex("FFE9B8")) })
	end
	if Art.known("FxImpact.png") then -- the hit you can read from across the shop. Softer for whoever wants fewer flashes.
		local soft = Ui.calm() or Settings.of(Players.LocalPlayer, "NoFlash")
		emit(part, "Impact", 1, { Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(0.25, 13), NumberSequenceKeypoint.new(1, 14) }), Lifetime = N(0.26), Speed = N(0), Rotation = N(-14, 14), LightInfluence = if soft then 0.6 else 0, Brightness = if soft then 1 else 1.4, ZOffset = 3,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, if soft then 0.35 else 0), NumberSequenceKeypoint.new(0.7, if soft then 0.35 else 0), NumberSequenceKeypoint.new(1, 1) }) })
	end
	sparks(part, 18, 48, { EmissionDirection = Enum.NormalId.Back })
	-- Several clouds that roll away over the floor, to both sides and back. They stay low, so the star, the face and the rubble can be seen.
	local rolls = Art.known("FxDustRoll.png")
	local few = Ui.calm() or Obey.look().particles < 0.6
	local function roll(side: number, along: number, size: number, life: number, clear: number)
		if part.Parent then
			local spot = Instance.new("Attachment")
			spot.Parent = part
			local place = V(at.X, ground + size * 0.42, at.Z) + nose.RightVector * side - nose.LookVector * along
			spot.WorldCFrame = CFrame.lookAlong(place, nose.RightVector * math.sign(side) - nose.LookVector * 0.45)
			gas(spot, if rolls then "DustRoll" else "DustBurst", 1, size, life, {
				FlipbookLayout = if rolls then Enum.ParticleFlipbookLayout.Grid4x4 else Enum.ParticleFlipbookLayout.Grid8x8, EmissionDirection = Enum.NormalId.Front,
				Speed = N(11, 17), Drag = 4.5, SpreadAngle = Vector2.new(6, 4), Rotation = N(-10, 10), Transparency = S(clear), ZOffset = 0,
			})
		end
	end
	for i, c in { { 3.6, 2.5, 2.2, 0 }, { 5.4, 6.5, 2.9, 0.04 }, { 3.4, 11, 3.9, 0.09 }, { 7.6, 9.5, 2.6, 0.15 } } do -- side, back from the wall, size, start
		if not (few and i > 2) then
			for side = -1, 1, 2 do
				task.delay(c[4] + (if side == 1 then 0.03 else 0), roll, side * c[1] * random:NextNumber(0.85, 1.15), c[2] + (if side == 1 then 0.8 else 0), c[3] * random:NextNumber(0.88, 1.12), 1.25, 0.12)
			end
		end
	end
	Fx.Chips(at - nose.LookVector * 1.2, -nose.LookVector, 5)
	task.delay(0.45, function() -- what is left creeps on over the floor
		for i = 1, if few then 1 else 3 do
			roll((i - 2) * 5 + 1.5, 5 + 2.5 * i, 2.6 + 0.5 * i, 1.7, 0.45)
		end
	end)
	local crack = Instance.new("Part")
	crack.Name, crack.Size, crack.Transparency = "Fx", V(15, 0.05, 15), 1
	crack.CFrame = CFrame.new(at.X, ground + 0.06, at.Z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0)
	crack.Anchored, crack.CanCollide, crack.CanTouch, crack.CanQuery, crack.CastShadow = true, false, false, false, false
	local picture = Instance.new("Decal")
	picture.Texture, picture.Face, picture.Transparency, picture.Parent = Art.of("FxCracks.png"), Enum.NormalId.Top, 0.1, crack
	local plates = { crack }
	local wall = workspace:Raycast(at - nose.LookVector * 4, nose.LookVector * 12)
	if wall and wall.Instance.Anchored and wall.Normal:Dot(nose.LookVector) < -0.7 then -- and the wall remembers the head
		local other = crack:Clone()
		other.Size, other.CFrame = V(11, 0.05, 11), CFrame.fromMatrix(wall.Position + wall.Normal * 0.06, wall.Normal:Cross(Vector3.yAxis).Unit, wall.Normal) * CFrame.Angles(0, 2.4, 0)
		table.insert(plates, other)
	end
	for _, plate in plates do
		plate.Parent = workspace
		Debris:AddItem(plate, 7.6)
		TweenService:Create(plate:FindFirstChildOfClass("Decal") :: any, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 6), { Transparency = 1 }):Play()
	end
end

-- Feathers burst out, brake in the air and sink.
function Fx.Feathers(at: Vector3, count: number)
	if seen(at) then
		local part = stand(CFrame.new(at), 7.5)
		local floor = workspace:Raycast(at, Vector3.yAxis * -14)
		if floor then -- it kicks off the floor, and a few feathers stay lying there
			local spot = Instance.new("Attachment")
			spot.Parent = part
			spot.WorldPosition = floor.Position + Vector3.yAxis * 0.7
			gas(spot, "DustPuff", 1, 2.6, 0.8, { Transparency = S(0.25) })
			task.delay(1.7, function()
				if part.Parent then
					for _ = 1, 3 do
						local rest = Instance.new("Attachment")
						rest.Parent = part
						rest.WorldPosition = floor.Position + V(random:NextNumber(-4, 4), 0.08, random:NextNumber(-4, 4))
						emit(rest, "Feather", 1, { Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = N(0.01), SpreadAngle = Vector2.zero, Lifetime = N(4, 5.4), Size = S(1.3), Rotation = N(0, 360), LightInfluence = 0.6,
							Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.08, 0), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) }) })
					end
				end
			end)
		end
		emit(part, "Feather", count, {
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5, 0.5), NumberSequenceKeypoint.new(1, 1.2, 0.4) }), Lifetime = N(1.4, 3), Speed = N(9, 26), SpreadAngle = Vector2.new(180, 180), Drag = 6,
			Acceleration = V(0, -13, 0), Rotation = N(0, 360), RotSpeed = N(-150, 150), LightInfluence = 0.25, ZOffset = 0.5,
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

-- Where a waterfall meets the water: white spray that is thrown up, and haze that drifts away from it. Returns the part they come from.
function Fx.Fall(fall: BasePart): BasePart
	local foot = Instance.new("Part")
	foot.Name, foot.Anchored, foot.CanCollide, foot.CanQuery, foot.CanTouch, foot.Transparency = "FallFoot", true, false, false, false, 1
	foot.Size, foot.CFrame = Vector3.new(fall.Size.X + 2, 1, 4), fall.CFrame * CFrame.new(0, 2.3 - fall.Size.Y / 2, 2.4) -- its back side faces the gorge
	local less = Obey.look().particles * (if Ui.calm() then 0.5 else 1)
	for _, kind in { "Spray", "Haze" } do
		local puff, spray = Instance.new("ParticleEmitter"), kind == "Spray"
		puff.Name, puff.Texture, puff.Rate = kind, Art.of("FxDustPuff.png"), (if spray then 22 else 5) * less
		puff.FlipbookLayout, puff.FlipbookMode, puff.FlipbookFramerate, puff.FlipbookStartRandom = Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.Loop, N(if spray then 20 else 7), true
		puff.Size, puff.Lifetime, puff.Speed = if spray then S(2.2, 4.5) else S(7, 15), if spray then N(0.6, 1.1) else N(4, 7), if spray then N(4, 9) else N(1, 2.5)
		puff.SpreadAngle, puff.Acceleration, puff.Rotation, puff.RotSpeed = Vector2.new(38, 38), if spray then V(0, -9, 0) else Vector3.zero, N(0, 360), N(-20, 20)
		puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, if spray then 0.35 else 0.84), NumberSequenceKeypoint.new(1, 1) })
		puff.Color, puff.LightInfluence, puff.LightEmission, puff.Parent = ColorSequence.new(Color3.fromHex("F2FFFC")), 0.25, 0.35, foot
	end
	foot.Parent = workspace
	return foot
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

-- The boxing glove of the Motivator hits something, or only the air.
function Fx.Punch(at: Vector3, hit: boolean)
	if seen(at) then
		local part = stand(CFrame.new(at), 1)
		emit(part, "Impact", 1, { Size = S(if hit then 2.2 else 1, if hit then 5 else 1.8), Lifetime = N(0.16), Speed = N(0), Rotation = N(0, 360), LightInfluence = 0, LightEmission = 0.6, Transparency = S(if hit then 0 else 0.45, 1), Color = ColorSequence.new(Color3.fromHex("FFE08A")) })
		if hit then
			emit(part, "Star", 6, { Size = S(0.9, 0), Lifetime = N(0.35, 0.6), Speed = N(9, 16), SpreadAngle = Vector2.new(180, 180), Drag = 4, Rotation = N(-30, 30), LightInfluence = 0, LightEmission = 0.5, Color = ColorSequence.new(WARM) })
		end
	end
end

-- Party crackers: one flash and a cone of paper squares that flutter down.
function Fx.Confetti(at: Vector3, way: Vector3)
	if not seen(at) then
		return
	end
	local part = stand(CFrame.lookAt(at, at + way), 3.4)
	emit(part, "Impact", 1, { Size = S(1.4, 5), Lifetime = N(0.16), Speed = N(0), LightInfluence = 0, LightEmission = 1, Transparency = S(0, 1), Color = ColorSequence.new(Color3.fromHex("FFF0C0")) })
	for _, color in { "FF4F72", "FFC21F", "3F9DF2", "4FD6A0" } do
		emit(part, "Star", 13, {
			Texture = "rbxasset://textures/ui/InGameMenu/WhiteSquare.png", EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(34, 34), Speed = N(14, 44), Drag = 4.5, Acceleration = V(0, -11, 0), Lifetime = N(1.4, 3),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28, 0.08), NumberSequenceKeypoint.new(0.85, 0.28, 0.08), NumberSequenceKeypoint.new(1, 0) }),
			Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.2, -0.7), NumberSequenceKeypoint.new(0.4, 0.6), NumberSequenceKeypoint.new(0.6, -0.7), NumberSequenceKeypoint.new(0.8, 0.6), NumberSequenceKeypoint.new(1, -0.7) }),
			Rotation = N(0, 360), RotSpeed = N(-260, 260), LightInfluence = 0.35, Color = ColorSequence.new(Color3.fromHex(color)),
		})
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

-- Steam out of a crack in the ground. strength 1 is a sigh, 3 is the blow itself.
function Fx.Vent(at: Vector3, strength: number)
	if seen(at) then
		gas(stand(CFrame.new(at), 1.4), "Puff", if strength > 2 then 3 else 1, 1.5 * strength, 1.1, {
			EmissionDirection = Enum.NormalId.Top, Speed = N(6 * strength, 9 * strength), SpreadAngle = Vector2.new(7, 7), Drag = 2.2, Rotation = N(-20, 20), RotSpeed = N(0), LightInfluence = 0.5, ZOffset = 0,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.1, 0.1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
		})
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
	local part = stand(at, 3.6)
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = Color3.fromHex("FFB45A"), 16, 0, false, part
	local floor = workspace:Raycast(at.Position, Vector3.yAxis * -30)
	local drop = if floor then at.Position.Y - floor.Position.Y else 0
	local art = if Art.known("FxEmber.png") then "Ember" else "Streak"
	local function embers(on: Instance, props: { [string]: any }): ParticleEmitter
		local item = Instance.new("ParticleEmitter") :: any
		item.Texture, item.Enabled, item.Rate = picture(art), false, 0
		item.Orientation, item.LightInfluence, item.LightEmission, item.Brightness = Enum.ParticleOrientation.VelocityParallel, 0, 0.35, 1.7
		item.Color = ColorSequence.new(Color3.new(1, 1, 1), if art == "Ember" then Color3.fromHex("FFB27A") else Color3.fromHex("FF8A2A"))
		for key, value in props do
			item[key] = value
		end
		item.Parent = on
		return item
	end
	local less = (if Ui.calm() then 0.5 else 1) * Obey.look().particles
	local fall = math.sqrt(math.max(drop, 1) / 21) -- how long they need to the floor
	local pour = embers(part, { EmissionDirection = Enum.NormalId.Bottom, Speed = N(4, 13), SpreadAngle = Vector2.new(68, 68), Acceleration = V(0, -42, 0), Lifetime = N(fall * 0.72, fall), Squash = S(-1.1),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.15, 0.45), NumberSequenceKeypoint.new(0.8, 0.8, 0.3), NumberSequenceKeypoint.new(1, 0.2) }) })
	local hop
	if floor then
		matt(floor.Position, 2.4)
		local field = Instance.new("Part") -- they land all over a circle below the lamp, not on one point
		field.Name, field.Size, field.Transparency, field.Shape = "Fx", V(0.2, 6.5, 6.5), 1, Enum.PartType.Cylinder
		field.CFrame = CFrame.new(floor.Position + Vector3.yAxis * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
		field.Anchored, field.CanCollide, field.CanTouch, field.CanQuery, field.CastShadow = true, false, false, false, false
		field.Parent = part
		hop = embers(field, { EmissionDirection = Enum.NormalId.Right, Speed = N(7, 19), SpreadAngle = Vector2.new(78, 78), Acceleration = V(0, -46, 0), Lifetime = N(0.3, 0.75), Squash = S(-0.9),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85, 0.35), NumberSequenceKeypoint.new(1, 0.1) }) })
	end
	for i, burst in { { 0, 130, 0.55 }, { 0.8, 80, 0.3 }, { 1.4, 50, 0.15 } } do -- a big spill, then two that get weaker: start, sparks a second, how long
		task.delay(burst[1], function()
			if not part.Parent then
				return
			end
			pour.Rate, pour.Enabled = burst[2] * less, true
			if not Settings.of(Players.LocalPlayer, "NoFlash") then
				glow.Brightness = 2.6 / i
				TweenService:Create(glow, TweenInfo.new(0.5), { Brightness = 0 }):Play()
			end
			task.wait(burst[3])
			pour.Enabled = false
		end)
		if hop then
			task.delay(burst[1] + fall * 0.85, function() -- and a spray hops across the floor where they land
				if part.Parent then
					hop.Rate, hop.Enabled = burst[2] * 0.8 * less, true
					task.wait(burst[3])
					hop.Enabled = false
				end
			end)
		end
	end
	if not Ui.calm() and not Settings.of(Players.LocalPlayer, "NoFlash") then
		emit(part, "Flash", 1, { Size = S(4), Lifetime = N(0.08), Speed = N(0), Rotation = N(0, 360), LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(Color3.fromHex("CFE6FF")) })
	end
end

-- Steam from both door posts. frame stands on the floor in the middle of the doorway and looks out of it.
function Fx.Doors(frame: CFrame, half: number, high: number)
	if not seen(frame.Position) then
		return
	end
	local part = stand(frame, 2.6)
	for i, spot in { { -1, high * 0.34, 5 }, { 1, high * 0.42, 4.4 }, { 1, 0.8, 3.6 }, { -1, 0.6, 3.2 } } do
		task.delay((i - 1) * 0.08, function()
			if part.Parent then
				local jet = Instance.new("Attachment")
				jet.CFrame = CFrame.lookAt(V(spot[1] * half, spot[2], -0.6), V(spot[1] * half * 1.45, spot[2] + 0.8, -5))
				jet.Parent = part
				local wide = spot[3]
				gas(jet, "Jet", 3, wide, 1.5, { Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, wide * 0.45), NumberSequenceKeypoint.new(0.3, wide * 1.3, wide * 0.15), NumberSequenceKeypoint.new(1, wide * 2, wide * 0.3) }), FlipbookBlendFrames = true, EmissionDirection = Enum.NormalId.Front, Speed = N(5, 18), SpreadAngle = Vector2.new(8, 8), Rotation = N(-16, 16), RotSpeed = N(0), Color = ColorSequence.new(Color3.fromHex("F1F4F4")), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 1) }), Acceleration = V(0, 3, 0), Drag = 2.6 })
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
	local trails: { Trail }, turns = {}, 0
	for i, size in { 2, 1.2, 1.65, 1, 1.4 } do
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "FxStar", V(0.1, 0.1, 0.1), 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		local gui, picture = Instance.new("BillboardGui"), Instance.new("ImageLabel")
		gui.Size, gui.LightInfluence, gui.MaxDistance = UDim2.fromScale(size, size), 0, FAR
		picture.Size, picture.BackgroundTransparency, picture.Image, picture.ImageColor3 = UDim2.fromScale(1, 1), 1, Art.of("FxStar.png"), if i == 4 then WARM else Color3.new(1, 1, 1)
		picture.Parent, gui.Parent, part.Parent = gui, part, workspace
		if i % 2 == 1 and i < 5 and not Ui.calm() then -- two of them draw their orbit
			local a, b, trail = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
			a.Position, b.Position, a.Parent, b.Parent = V(0, 0.16, 0), V(0, -0.16, 0), part, part
			trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.FaceCamera, trail.LightInfluence, trail.LightEmission = a, b, 0.34, true, 0, 0.3
			trail.Color, trail.Transparency, trail.WidthScale, trail.Parent = ColorSequence.new(WARM), NumberSequence.new(0.15, 1), NumberSequence.new(1, 0), part
			trail.Enabled = false -- until the star has reached the head, or it draws the way there
			table.insert(trails, trail)
		end
		list[i] = { part = part, size = size, pace = i * 1.31, lift = (i % 3 - 1) * 0.35 }
	end
	return {
		turn = function(head: CFrame, clock: number)
			turns += 1
			if turns == 3 then
				for _, trail in trails do
					trail.Enabled = true
				end
			end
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
