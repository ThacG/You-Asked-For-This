--!strict
-- Everything on the desk that moves while nobody is launching. One module, several small lives, chosen by the target's tag.
-- Presentation only. Pads read the room state that the server owns.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local POUR, RIPPLE, STEAM, HEART, CURTAIN = "flare://pour", "flare://ripple", "flare://steam", "flare://heart", "flare://curtain"
local PLUS, UP, ALERT = "flare://plus", "flare://up", "flare://alert"
local SPECK, DROP, SPARK, LEAVES = "flare://speck", "flare://drop", "flare://spark", "flare://leaves"
local CROWN, FLAKE, STAIN = "flare://crown", "flare://flake", "flare://stain"
local COG_BIG, COG_SMALL = "flare://cogbig", "flare://cogsmall"

task.spawn(function()
	local holders = {}
	for _, id in { POUR, RIPPLE, STEAM, HEART, CURTAIN, PLUS, UP, ALERT, SPECK, DROP, SPARK, LEAVES, CROWN, FLAKE, STAIN, COG_BIG, COG_SMALL } do
		local image = Instance.new("ImageLabel")
		image.Image = id
		table.insert(holders, image)
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, holders)
	for _, image in holders do
		image:Destroy()
	end
end)

local function curve(...: { number }): NumberSequence
	local keys = {}
	for _, k in { ... } do
		table.insert(keys, NumberSequenceKeypoint.new(k[1], k[2], k[3] or 0))
	end
	return NumberSequence.new(keys)
end

local function holder(folder: Instance, cf: CFrame, size: Vector3?): (Part, Attachment)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.CFrame = 1, size or Vector3.one * 0.2, cf
	p.Parent = folder
	local a = Instance.new("Attachment")
	a.Parent = p
	return p, a
end

local function emitter(parent: Instance, image: string, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Rate, e.Texture, e.LightInfluence = 0, image, 0
	if image == STEAM or image == HEART or image == CROWN then
		e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	elseif image == LEAVES then
		e.FlipbookLayout, e.FlipbookMode, e.FlipbookStartRandom, e.FlipbookFramerate = Enum.ParticleFlipbookLayout.Grid2x2, Enum.ParticleFlipbookMode.Loop, true, NumberRange.new(0)
	end
	for key, value in props do
		(e :: any)[key] = value
	end
	e.Parent = parent
	return e
end

type Life = (attach: any, home: CFrame, reduced: boolean) -> ((t: number, dt: number) -> ())?
local lives: { [string]: Life } = {}

-- Coffee from the mug's tap. The pool answers each glug only after it has fallen.
lives.Brew = function(attach, home, reduced)
	local folder = attach.folder
	local tap, pool = home * CFrame.new(-8.75, 11.6, 15.16), home * CFrame.new(-9.3, 0.66, 16.1)
	local down = CFrame.fromMatrix(Vector3.zero, -Vector3.yAxis, Vector3.xAxis)
	local top, a0 = holder(folder, tap * down)
	local _, a1 = holder(folder, pool * down)
	local streams = {}
	do
		local b = Instance.new("Beam")
		b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = POUR, Enum.TextureMode.Wrap, 13, 1.5
		b.Attachment0, b.Attachment1, b.FaceCamera, b.Segments = a0, a1, true, 6
		b.CurveSize0, b.CurveSize1 = 2, 3
		b.LightEmission, b.LightInfluence, b.Brightness = 0, 0.3, 0.9
		b.Transparency, b.Parent = NumberSequence.new(0), top
		streams[1] = { beam = b, w0 = 3, w1 = 3.7 }
	end
	local patch = holder(folder, pool * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, 0.7, 0), Vector3.new(11, 0.05, 9))
	local stain = Instance.new("Decal")
	stain.Texture, stain.Face, stain.Parent = STAIN, Enum.NormalId.Top, patch
	local _, splash = holder(folder, pool)
	local rings = emitter(splash, RIPPLE, {
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.02), SpreadAngle = Vector2.zero, Lifetime = NumberRange.new(1.5, 2.1),
		Size = curve({ 0, 2.4 }, { 0.4, 7.4, 0.6 }, { 1, 11.5 }), Rotation = NumberRange.new(0, 360), Color = ColorSequence.new(Color3.fromRGB(255, 208, 138), Color3.fromRGB(214, 140, 84)), LightEmission = 0.4, Transparency = curve({ 0, 0.15 }, { 0.5, 0.55 }, { 1, 1 }),
	})
	-- Every glug throws up a crown. It stands on the pool, so it keeps upright and faces the player.
	local _, foot = holder(folder, pool * CFrame.new(0, 3.2, 0))
	local crown = emitter(foot, CROWN, {
		Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Speed = NumberRange.new(0), Lifetime = NumberRange.new(0.62, 0.74), Size = NumberSequence.new(7.2, 8.4), LightInfluence = 0.3, Brightness = 1.1, ZOffset = 1.4,
	})
	local drops = emitter(splash, DROP, {
		Lifetime = NumberRange.new(0.45, 0.75), Speed = NumberRange.new(8, 14), SpreadAngle = Vector2.new(34, 34), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -44, 0),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Size = curve({ 0, 0.8, 0.3 }, { 1, 0.4 }), Brightness = 1.3,
	})
	emitter(splash, STEAM, { Rate = if reduced then 0.6 else 1.4, Lifetime = NumberRange.new(2.2, 3.4), Speed = NumberRange.new(1.2, 2.4), SpreadAngle = Vector2.new(20, 20), Size = curve({ 0, 2 }, { 1, 5 }), Rotation = NumberRange.new(-20, 20), Transparency = NumberSequence.new(0.62) })
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Parent = Color3.fromRGB(255, 176, 92), 13, 1.1, top
	-- crema islands turning slowly on the pool
	local _, middle = holder(folder, home * CFrame.new(-2, 0.62, 18.6))
	emitter(middle, RIPPLE, { Rate = 0.35, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Speed = NumberRange.new(0.02), SpreadAngle = Vector2.zero, Lifetime = NumberRange.new(5, 7), Size = curve({ 0, 2 }, { 1, 5 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-10, 10), Color = ColorSequence.new(Color3.fromRGB(230, 168, 104)), Transparency = curve({ 0, 1 }, { 0.3, 0.6 }, { 1, 1 }) })

	local rhythm, falls = { 0.46, 0.31, 0.62, 0.38, 0.9 }, {}
	local step, nextGlug, swell = 0, 0, -9
	return function(t)
		if t >= nextGlug then
			step = step % #rhythm + 1
			nextGlug, swell = t + rhythm[step], t
			if not reduced or step == 1 then
				table.insert(falls, { at = t + 0.36, power = rhythm[step] })
			end
		end
		while falls[1] and t >= falls[1].at do
			local fall = table.remove(falls, 1) :: any
			rings:Emit(1)
			drops:Emit(math.floor(2 + fall.power * 5))
			if fall.power > 0.35 then -- not the thinnest ones
				crown:Emit(1)
			end
			glow.Brightness = 1.7
		end
		glow.Brightness += (1.0 - glow.Brightness) * 0.08
		patch.Size = Vector3.new(11 + 0.5 * math.sin(t * 1.7), 0.05, 9 + 0.5 * math.sin(t * 1.3 + 1))
		local bulge = if reduced then 0 else math.clamp(1 - (t - swell) / 0.24, 0, 1)
		local foot = if reduced then 0 else math.clamp(1 - math.abs(t - swell - 0.34) / 0.16, 0, 1)
		for _, s in streams do
			s.beam.Width0, s.beam.Width1 = s.w0 * (0.86 + 0.3 * bulge), s.w1 * (0.84 + 0.4 * foot)
		end
	end
end

-- Steam from the rim, and a heart when the mug feels loved.
lives.Steam = function(attach, home, reduced)
	local rim = holder(attach.folder, home * CFrame.new(0, 33.4, 0), Vector3.new(15, 0.4, 15))
	emitter(rim, STEAM, {
		Rate = if reduced then 0.7 else 1.7, Lifetime = NumberRange.new(4.5, 7), Speed = NumberRange.new(2.4, 4.2), SpreadAngle = Vector2.new(8, 8), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0.35, 0.1, -0.15),
		Size = curve({ 0, 5, 1 }, { 0.5, 10, 2 }, { 1, 13, 2 }), Rotation = NumberRange.new(-14, 14), RotSpeed = NumberRange.new(-5, 5), Color = ColorSequence.new(Color3.fromRGB(255, 226, 196), Color3.fromRGB(202, 188, 240)), Transparency = curve({ 0, 0.5 }, { 0.5, 0.45 }, { 1, 0.9 }),
	})
	local _, chest = holder(attach.folder, home * CFrame.new(3, 51, 0))
	local heart = emitter(chest, HEART, { Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Lifetime = NumberRange.new(5.4), Speed = NumberRange.new(0.9), SpreadAngle = Vector2.zero, Size = curve({ 0, 15 }, { 1, 18 }), Rotation = NumberRange.new(-5, 5), LightEmission = 0.1, Transparency = NumberSequence.new(0.05), ZOffset = 4 })
	local rng, due = Random.new(attach.seed), 6
	return function(t)
		if t > due then
			due = t + rng:NextNumber(13, 20)
			if not reduced then
				heart:Emit(1)
			end
		end
	end
end

-- Boarding pad: invites, counts, warns, shuts.
local LOOKS: { [string]: { color: Color3, high: number, rate: number, sign: string? } } = {
	Open = { color = Color3.fromRGB(74, 245, 178), high = 2.8, rate = 2.2, sign = PLUS },
	Setup = { color = Color3.fromRGB(122, 172, 255), high = 3.4, rate = 2.4, sign = UP },
	Filling = { color = Color3.fromRGB(255, 196, 72), high = 4.6, rate = 3.4, sign = UP },
	Sealing = { color = Color3.fromRGB(255, 84, 70), high = 9, rate = 7, sign = ALERT },
	Launching = { color = Color3.fromRGB(96, 206, 255), high = 0, rate = 0 },
}
lives.Pad = function(attach, home, reduced)
	local folder, id = attach.folder, nil
	for k = 1, 5 do
		if CollectionService:HasTag(attach.target, "Room" .. k) then
			id = k
		end
	end
	local states = ReplicatedStorage:WaitForChild("RoomState", 20)
	local value = states and id and states:WaitForChild("Room" .. id, 5)
	if not value then
		return nil
	end
	local x, z = 6.35, 5.35
	local sides = {}
	for i, c in { { -x, z, x, z, 1 }, { x, z, x, -z, 1 }, { -x, -z, -x, z, 1 }, { x, -z, -x, -z, 0.4 } } do -- the door side stays low
		local from, to = home:PointToWorldSpace(Vector3.new(c[1], 0.4, c[2])), home:PointToWorldSpace(Vector3.new(c[3], 0.4, c[4]))
		local frame = CFrame.fromMatrix(Vector3.zero, (to - from).Unit, Vector3.yAxis)
		local part, a0 = holder(folder, frame + from)
		local _, a1 = holder(folder, frame + to)
		local b = Instance.new("Beam")
		b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = CURTAIN, Enum.TextureMode.Wrap, 14, if reduced then 0 else 0.03 + i * 0.012
		b.Attachment0, b.Attachment1, b.FaceCamera, b.Segments = a0, a1, false, 1
		b.LightEmission, b.LightInfluence, b.Brightness, b.Parent = 0.7, 0, 1.2, part
		sides[i] = { beam = b, a0 = a0, a1 = a1, low = c[5] }
	end
	local area = holder(folder, home * CFrame.new(0, 0.7, 0), Vector3.new(11, 0.2, 9))
	local signs = {}
	for state, look in LOOKS do
		if look.sign then
			signs[state] = emitter(area, look.sign, {
				Lifetime = NumberRange.new(1.3, 2.1), Speed = NumberRange.new(1.6, if state == "Sealing" then 6 else 3), SpreadAngle = Vector2.zero, EmissionDirection = Enum.NormalId.Top, LockedToPart = true,
				Size = curve({ 0, 0.3 }, { 0.2, 1.5, 0.6 }, { 0.8, 1.3, 0.4 }, { 1, 0 }), Color = ColorSequence.new(look.color), LightEmission = 0.5, Brightness = 1.3, Transparency = curve({ 0, 0.1 }, { 0.6, 0.25 }, { 1, 1 }),
			})
		end
	end
	local _, floor = holder(folder, home * CFrame.new(0, 0.5, 0))
	local pulse = emitter(floor, RIPPLE, { Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.02), SpreadAngle = Vector2.zero, Lifetime = NumberRange.new(0.7), Size = curve({ 0, 3 }, { 0.5, 15 }, { 1, 19 }), Rotation = NumberRange.new(0, 360), LightEmission = 0.6, Transparency = curve({ 0, 0 }, { 0.6, 0.4 }, { 1, 1 }) })
	local color, high, kick, last = LOOKS.Open.color, 0, 0, value:GetAttribute("Count") or 0
	local joined = value:GetAttributeChangedSignal("Count"):Connect(function()
		local n = value:GetAttribute("Count") or 0
		if n > last then -- someone joined
			kick = 1
			pulse.Color = ColorSequence.new(LOOKS.Filling.color)
			pulse:Emit(1)
		end
		last = n
	end)
	local changed = value:GetAttributeChangedSignal("State"):Connect(function()
		if value:GetAttribute("State") == "Launching" then
			color, high = LOOKS.Launching.color, 7 -- one blue flash, then dark until the replacement stands there
			pulse.Color = ColorSequence.new(color)
			pulse:Emit(2)
		end
	end)
	attach.onCleanup(function()
		joined:Disconnect()
		changed:Disconnect()
	end)
	return function(t, dt)
		local state = value:GetAttribute("State") or "Open"
		local look = LOOKS[state]
		local ease = 1 - math.exp(-dt * (if state == "Sealing" then 11 elseif state == "Launching" then 2.6 else 5))
		color, high = color:Lerp(look.color, ease), high + (look.high - high) * ease
		kick *= math.exp(-dt * 4)
		local breathe = if reduced then 0 elseif state == "Sealing" then 0.10 * math.sin(t * 19) else 0.09 * math.sin(t * 1.7)
		for i, s in sides do
			local h = high * (1 + breathe + 0.5 * kick) * s.low
			s.beam.Enabled = h > 0.05
			s.beam.Width0, s.beam.Width1 = h, h
			s.a0.Position, s.a1.Position = Vector3.new(0, h / 2, 0), Vector3.new(0, h / 2, 0)
			s.beam.Color = ColorSequence.new(color)
			s.beam.Transparency = NumberSequence.new(if state == "Open" then 0.28 + 0.03 * i else 0.05)
		end
		for name, e in signs do
			e.Rate = if name == state then look.rate * (if reduced then 0.5 else 1) else 0
		end
	end
end

lives.Globe = function(attach, home)
	local air = holder(attach.folder, home * CFrame.new(0, 19, -1), Vector3.new(12, 4, 11))
	local snow = emitter(air, SPECK, {
		Rate = 22, Lifetime = NumberRange.new(3.2, 4.4), Speed = NumberRange.new(1.2, 2.2), SpreadAngle = Vector2.new(34, 34), EmissionDirection = Enum.NormalId.Bottom, Size = curve({ 0, 0 }, { 0.15, 0.34, 0.12 }, { 0.8, 0.3, 0.1 }, { 1, 0 }), LightEmission = 0.5, Brightness = 1.4,
	})
	local big = emitter(air, FLAKE, {
		Rate = 5, Lifetime = NumberRange.new(3.4, 4.8), Speed = NumberRange.new(1.1, 1.9), SpreadAngle = Vector2.new(34, 34), EmissionDirection = Enum.NormalId.Bottom, Size = curve({ 0, 0 }, { 0.15, 1, 0.35 }, { 0.8, 0.9, 0.3 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), LightEmission = 0.2, Brightness = 1.2,
	})
	local states = ReplicatedStorage:WaitForChild("RoomState", 20)
	local value = states and states:WaitForChild("Room5", 5)
	return function(t)
		snow.Acceleration = Vector3.new(0.9 * math.sin(t * 0.7), 0, 0.9 * math.cos(t * 0.53))
		big.Acceleration = snow.Acceleration
		big.Enabled = not (value and value:GetAttribute("State") == "Launching")
		snow.Enabled = not (value and value:GetAttribute("State") == "Launching")
	end
end

lives.Park = function(attach, home, reduced)
	local folder = attach.folder
	local lawn = holder(folder, home * CFrame.new(2, 20, 0), Vector3.new(38, 6, 38))
	emitter(lawn, SPECK, { Rate = if reduced then 2 else 5, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(0.5, 1.6), SpreadAngle = Vector2.new(180, 180), Size = curve({ 0, 0 }, { 0.2, 1, 0.25 }, { 0.45, 0.2 }, { 0.65, 1.1, 0.2 }, { 1, 0 }), Color = ColorSequence.new(Color3.fromRGB(226, 255, 128), Color3.fromRGB(255, 214, 110)), LightEmission = 1, Brightness = 2.2 })
	local crown = holder(folder, home * CFrame.new(-7, 36, 0), Vector3.new(30, 2, 26))
	emitter(crown, LEAVES, { Rate = if reduced then 0.3 else 0.9, Lifetime = NumberRange.new(6, 8), Speed = NumberRange.new(2.2, 3), SpreadAngle = Vector2.new(22, 22), EmissionDirection = Enum.NormalId.Bottom, Acceleration = Vector3.new(0.6, 0, 0.25), Size = curve({ 0, 0 }, { 0.08, 1.7, 0.4 }, { 0.9, 1.6, 0.3 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-70, 70), LightInfluence = 0.5 })
	local _, pond = holder(folder, home * CFrame.new(15, 16.34, 11))
	local rings = emitter(pond, RIPPLE, { Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.02), SpreadAngle = Vector2.zero, Lifetime = NumberRange.new(1.8, 2.4), Size = curve({ 0, 0.8 }, { 1, 7.5 }), Rotation = NumberRange.new(0, 360), LightEmission = 0.4, Transparency = curve({ 0, 0.3 }, { 1, 1 }) })
	-- Now and then one leaf comes down over the pond. The water answers when it touches, and it floats for a while.
	local FALL = 3.4
	local _, high = holder(folder, home * CFrame.new(15, 16.6 + 2.6 * FALL, 11))
	local falling = emitter(high, LEAVES, { Lifetime = NumberRange.new(FALL), Speed = NumberRange.new(2.6), SpreadAngle = Vector2.zero, EmissionDirection = Enum.NormalId.Bottom, Size = curve({ 0, 0 }, { 0.1, 2.2 }, { 1, 2.2 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(50, 80), LightInfluence = 0.4, Brightness = 1.2 })
	local floating = emitter(pond, LEAVES, { Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.02), SpreadAngle = Vector2.zero, Lifetime = NumberRange.new(5), Size = curve({ 0, 2.2 }, { 0.8, 2.2 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-14, 14), LightInfluence = 0.4, Brightness = 1.2, ZOffset = 0.2 })
	local rng, due, touch, again = Random.new(attach.seed), 1, math.huge, math.huge
	return function(t)
		if t > due then
			due, touch = t + rng:NextNumber(7, 12), t + FALL - 0.1
			falling:Emit(1)
		end
		if t > touch then
			touch, again = math.huge, t + 0.45
			rings:Emit(1)
			floating:Emit(1)
		elseif t > again then
			again = math.huge
			rings:Emit(1)
		end
	end
end

-- Workshop: uneven welding bursts, and a hologram of the perfect sandwich over the table.
lives.Weld = function(attach, home, reduced)
	local folder = attach.folder
	local tipPart, tip = holder(folder, home * CFrame.new(8.9, 10.2, -7))
	local sparks = emitter(tip, SPARK, { Lifetime = NumberRange.new(0.35, 0.95), Speed = NumberRange.new(9, 26), SpreadAngle = Vector2.new(72, 72), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -46, 0), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = curve({ 0, 1.3, 0.5 }, { 1, 0.2 }), LightEmission = 1, Brightness = 3 })
	local flash = Instance.new("PointLight")
	flash.Color, flash.Range, flash.Brightness, flash.Parent = Color3.fromRGB(190, 224, 255), 14, 0, tipPart
	local table_ = home * CFrame.new(-3, 7.7, -1)
	local conePart, c0 = holder(folder, table_ * CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.xAxis))
	local _, c1 = holder(folder, table_ * CFrame.new(0, 6.4, 0) * CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.xAxis))
	local cone = Instance.new("Beam")
	cone.Attachment0, cone.Attachment1, cone.FaceCamera, cone.Width0, cone.Width1 = c0, c1, true, 3.6, 7
	cone.Color, cone.LightEmission, cone.LightInfluence, cone.Transparency, cone.Parent = ColorSequence.new(Color3.fromRGB(90, 214, 255)), 1, 0, NumberSequence.new(0.72, 1), conePart
	-- Two cogs of light that turn against each other. They always face the player, so nobody sees them edge-on as one blob.
	local floatPart = holder(folder, table_ * CFrame.new(0, 3.8, 0))
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.LightInfluence, gui.MaxDistance, gui.Adornee, gui.Active = "Cogs", UDim2.fromScale(8, 8), 0, 160, floatPart, false
	local cogs: { ImageLabel } = {}
	for i, c in { { COG_BIG, 2, -1.24, 0.62 }, { COG_SMALL, 1.333, 1.76, -1.1 } } :: { { any } } do -- picture, pitch radius, right, up
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency, image.Image, image.AnchorPoint = 1, c[1], Vector2.one * 0.5
		image.Size, image.Position = UDim2.fromScale(c[2] / 0.4 / 8, c[2] / 0.4 / 8), UDim2.fromScale(0.5 + c[3] / 8, 0.5 - c[4] / 8) -- the pitch circle is .40 of the picture
		image.Parent = gui
		cogs[i] = image
	end
	gui.Parent = floatPart
	local LINE = math.deg(math.atan2(1.72, 3)) -- the way from the big cog to the small one, clockwise from the right
	local _, middle = holder(folder, table_ * CFrame.new(0, 3.8, 0))
	emitter(middle, RIPPLE, { Rate = 0.8, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Speed = NumberRange.new(0), Lifetime = NumberRange.new(2.4, 3), Size = curve({ 0, 7.4 }, { 1, 8.4 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(if reduced then 0 else 40, if reduced then 0 else 70), Color = ColorSequence.new(Color3.fromRGB(110, 220, 255)), LightEmission = 1, Transparency = curve({ 0, 1 }, { 0.25, 0.35 }, { 0.75, 0.35 }, { 1, 1 }) })
	local rng = Random.new(attach.seed)
	local queue: { { at: number, n: number } } = {}
	local due = 2
	return function(t, dt)
		-- Teeth 12 and 8: the small one runs half as fast again, the other way, and starts with a gap where the big one has a tooth.
		local turn = if reduced then 0 else t * 26
		cogs[1].Rotation = LINE + turn
		cogs[2].Rotation = LINE + 180 + 22.5 - turn * 1.5
		floatPart.CFrame = table_ * CFrame.new(0, 3.8 + 0.25 * math.sin(t * 1.3), 0)
		if t > due and not reduced then
			due = t + rng:NextNumber(3, 7)
			local at = t
			for _, n in { 12, 6, 24 } do
				table.insert(queue, { at = at, n = n })
				at += rng:NextNumber(0.09, 0.3)
			end
		end
		while queue[1] and t >= queue[1].at do
			sparks:Emit((table.remove(queue, 1) :: any).n)
			flash.Brightness = 3
		end
		flash.Brightness *= math.exp(-dt * 14)
	end
end

lives.Dust = function(attach, _, reduced)
	local air = holder(attach.folder, CFrame.new(4, 27, 0), Vector3.new(76, 46, 76))
	emitter(air, SPECK, { Rate = if reduced then 3 else 9, Lifetime = NumberRange.new(7, 10), Speed = NumberRange.new(0.2, 0.9), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0.05, 0.03, 0.04), Size = curve({ 0, 0 }, { 0.3, 0.24, 0.1 }, { 0.7, 0.24, 0.1 }, { 1, 0 }), Color = ColorSequence.new(Color3.fromRGB(255, 220, 160)), LightEmission = 1, Brightness = 1.3, Transparency = NumberSequence.new(0.35) })
	return nil
end

return function(attach)
	local target = attach.target
	local home = if target:IsA("PVInstance") then target:GetPivot() else attach.part.CFrame
	local me = Players.LocalPlayer -- its settings are attributes, see src/common/shared/Settings.luau
	local reduced = GuiService.ReducedMotionEnabled or me:GetAttribute("SetCalm") == true
	for tag, life in lives do
		if CollectionService:HasTag(target, "Life" .. tag) then
			local step = life(attach, home, reduced)
			if step and attach.folder.Parent then
				local start, last = attach.now(), attach.now()
				local link = RunService.PreRender:Connect(function()
					local now = attach.now()
					step(now - start, math.min(now - last, 0.1))
					last = now
				end)
				attach.onCleanup(function()
					link:Disconnect()
				end)
			end
		end
	end
end
