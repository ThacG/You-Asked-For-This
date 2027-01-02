--!strict
-- What is to be seen where a place and a problem clash: water over the terraces of the volcano with its falls, steam and black stones, balls of
-- water on the Moon, mud holes, holes in the ice, cooled lava and the current under the sea. MeetController says what there is, this draws it.
-- The story and the pictures are in vfx/Meet/BRIEF.md.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))

local MeetFx = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local hex = Color3.fromHex
local UP = Vector3.yAxis
local span, soft, over = GearFx.span, GearFx.soft, GearFx.over
local WATER, DEEP, PALE, WHITE, HOT, GLOW, NIGHT = hex("1CC4CE"), hex("07566E"), hex("B8FFF6"), Color3.new(1, 1, 1), hex("F0560F"), hex("FF8A1E"), hex("0C4A80")
local EMBER = hex("DB6A0A") -- neon comes out yellower than it is written
local GRID = Enum.ParticleFlipbookLayout.Grid2x2
local NEAR = 130 -- studs. Further away small things are left out

export type Stage = { folder: Folder, anchor: BasePart }
export type Thing = { stage: any, t: number, left: number?, lasts: number, draw: ((any) -> ())?, go: ((any, number) -> ())?, [string]: any }

-- A folder of its own, so that everything can go at once. GearFx builds into anything that looks like one of its casts.
local function stage(into: Instance): any
	local folder, anchor = Instance.new("Folder"), Instance.new("Part")
	anchor.Name, anchor.Size, anchor.Transparency, anchor.CFrame = "Anchor", V(0.2, 0.2, 0.2), 1, NEW()
	anchor.Anchored, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery, anchor.CastShadow = true, false, false, false, false
	anchor.Parent, folder.Parent = folder, into
	return { folder = folder, anchor = anchor }
end

-- draw(thing) every frame, with thing.t seconds since it came. go(thing, t) for `lasts` seconds after it was wanted for the last time.
function MeetFx.thing(into: Instance, lasts: number?): Thing
	return { stage = stage(into), t = 0, lasts = lasts or 0 }
end

-- One frame. False when it is gone.
function MeetFx.step(thing: Thing, dt: number, wanted: boolean): boolean
	thing.t += dt
	if wanted then
		thing.left = nil
		if thing.draw then
			thing.draw(thing)
		end
		return true
	end
	thing.left = (thing.left or 0) + dt
	if thing.left >= thing.lasts then
		thing.stage.folder:Destroy()
		return false
	end
	if thing.go then
		thing.go(thing, thing.left)
	end
	return true
end

local function near(at: Vector3, far: number?): boolean
	local camera = workspace.CurrentCamera
	return camera == nil or (camera.CFrame.Position - at).Magnitude < (far or NEAR)
end
local function rate(count: number): number
	return GearFx.few(count)
end

-- A picture that repeats over one side of a part and can run.
local function layer(on: BasePart, art: string, face: Enum.NormalId, u: number, v: number, color: Color3, clear: number): Texture
	local new = Instance.new("Texture")
	new.Name, new.Texture, new.Face, new.StudsPerTileU, new.StudsPerTileV = art, GearFx.art(art), face, u, v
	new.Color3, new.Transparency, new.ZIndex, new.Parent = color, clear, #on:GetChildren() + 1, on
	return new
end
local function run(one: Texture, u: number, v: number)
	one.OffsetStudsU, one.OffsetStudsV = u % one.StudsPerTileU, v % one.StudsPerTileV
end

-- The volcano -----------------------------------------------------------------------------------------------------------------------------------------

-- A sheet of water. The net of light runs one way, its shadow on the ground the other.
function MeetFx.sheet(into: Instance): Thing
	local one = MeetFx.thing(into)
	local part = GearFx.part(one.stage, "Water", V(1, 0.12, 1), WATER)
	part.Transparency, part.Reflectance = 0.3, 0
	local shade, net = layer(part, "MeetNet", Enum.NormalId.Top, 25, 25, DEEP, 0.5), layer(part, "MeetNet", Enum.NormalId.Top, 15, 15, PALE, 0.42)
	one.draw = function()
		local t = one.t
		run(shade, -t * 0.9, t * 1.3 + math.sin(t * 0.6))
		run(net, t * 1.5 + math.sin(t * 0.7) * 0.8, t * 1.1)
	end
	one.place = function(at: CFrame, size: Vector3)
		if part.Size ~= size then
			part.Size = size
		end
		part.CFrame = at
	end
	return one
end

-- Water that falls over an edge: the curtain, its thin parts where the rock shows through and thick ones in front of it, a fat lip of foam above and below, and spray that stays near you. at: the middle of the edge on the
-- surface above, looking down the slope. high: how far it falls.
function MeetFx.fall(into: Instance): Thing
	local one = MeetFx.thing(into)
	local curtain = GearFx.part(one.stage, "Fall", V(1, 1, 0.5), WATER)
	curtain.Transparency = 1
	local sides = {}
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		table.insert(sides, layer(curtain, "MeetFall", face, 15, 24, WHITE, 0.62))
	end
	local thick: { { part: BasePart, x: number } } = {}
	local foams = {}
	for _ = 1, 2 do
		local part = GearFx.part(one.stage, "Lip", V(1, 0.1, 1), WHITE)
		part.Transparency = 1
		table.insert(foams, { part = part, art = layer(part, "Foam", Enum.NormalId.Top, 5, 20, WHITE, 0) })
	end
	local box = GearFx.part(one.stage, "Spray", V(40, 1, 1), WHITE)
	box.Transparency = 1
	local foam = GearFx.emitter(box, "MeetFoam", {
		FlipbookLayout = GRID, FlipbookMode = Enum.ParticleFlipbookMode.Random, Size = S({ K(0, 0.8), K(0.25, 2.1, 0.6), K(1, 0.5) }), Lifetime = N(0.5, 1), Speed = N(2, 5),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(35, 35), Acceleration = UP * -9, Rotation = N(-40, 40), Transparency = S({ K(0, 0.05), K(0.7, 0.1), K(1, 1) }),
	})
	foam.Enabled = true
	local mist = GearFx.emitter(box, "MeetFoam", {
		FlipbookLayout = GRID, FlipbookMode = Enum.ParticleFlipbookMode.Random, Size = S({ K(0, 3), K(1, 8, 2) }), Lifetime = N(1.6, 2.6), Speed = N(1, 2.5), Color = ColorSequence.new(hex("BFEFF3")),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(30, 30), Rotation = N(-180, 180), Transparency = S({ K(0, 1), K(0.25, 0.82), K(1, 1) }),
	})
	mist.Enabled = true
	one.place = function(at: CFrame, wide: number, high: number)
		local size = V(wide, high, 0.5)
		if curtain.Size ~= size then
			curtain.Size = size
			for _, foot in foams do
				foot.part.Size = V(3.4, 0.1, wide)
			end
			for _, old in thick do
				old.part:Destroy()
			end
			table.clear(thick)
			local x, i = -wide / 2, math.round(wide)
			while x < wide / 2 - 5 do
				i += 1
				local w = math.min(11 + 9 * math.abs(math.sin(i * 2.3)), wide / 2 - x)
				for k = 1, 2 do -- a broad one, and a narrow one that leaps further
					local part = GearFx.part(one.stage, "Fall", V(if k == 1 then w else w * 0.46, high, 0.9), WATER)
					part.Transparency = 1
					for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
						layer(part, "MeetFall", face, 9 + 2 * k, 20, WHITE, 0.03)
					end
					table.insert(thick, { part = part, x = x + w / 2 + (k - 1) * w * 0.12 * math.sin(i) })
				end
				x += w + 5 + 9 * math.abs(math.cos(i * 1.7))
			end
		end
		curtain.CFrame = at * NEW(0, -high / 2, 0)
		for i, fall in thick do
			fall.part.CFrame = at * NEW(fall.x, -high / 2 + 0.12, if i % 2 == 1 then -0.5 else -1)
		end
		for i, foot in foams do
			foot.part.CFrame = at * NEW(0, if i == 1 then 0.1 else 0.12 - high, if i == 1 then 0.9 else -2.2) * TURN(0, if i == 1 then -math.pi / 2 else math.pi / 2, 0)
		end
		local camera = workspace.CurrentCamera
		local eye = if camera then at:PointToObjectSpace(camera.CFrame.Position) else Vector3.zero
		local long = math.min(wide, 64)
		box.Size = V(long, 0.6, 1.2)
		box.CFrame = at * NEW(math.clamp(eye.X, -(wide - long) / 2, (wide - long) / 2), 0.2 - high, -1.5)
		local close = math.abs(eye.Z) < NEAR and math.abs(eye.X) < wide / 2 + 60
		foam.Rate, mist.Rate = if close then rate(long * 0.9) else 0, if close then rate(long * 0.14) else 0
	end
	one.draw = function()
		for _, side in sides do
			run(side, 0, -one.t * 15)
		end
		for i, fall in thick do
			for _, side in fall.part:GetChildren() do
				run(side :: Texture, i * 3.7, -one.t * (17 + i % 3 * 2) + i * 5)
			end
		end
		for i, foot in foams do
			run(foot.art, 0.5 * math.sin(one.t * 1.1 + i), one.t * 0.7 * (if i == 1 then 1 else -1))
		end
	end
	return one
end

-- Foam along a bank. wide: across, long: along.
function MeetFx.bank(into: Instance): Thing
	local one = MeetFx.thing(into)
	local part = GearFx.part(one.stage, "Bank", V(2, 0.08, 1), WHITE)
	part.Transparency = 1
	local art = layer(part, "Foam", Enum.NormalId.Top, 4, 18, WHITE, 0.05)
	one.place = function(at: CFrame, long: number)
		part.Size, part.CFrame = V(3.2, 0.08, long), at
	end
	one.draw = function()
		run(art, 0.35 * math.sin(one.t * 1.4), one.t * 0.5)
	end
	return one
end

-- Water meets lava. stage 0 a second of hissing and glow, 1 the cloud that hides whoever stands in it. Afterwards what is left drifts off.
function MeetFx.steam(into: Instance, at: CFrame, r: number): Thing
	local one = MeetFx.thing(into, 3)
	local spot = GearFx.spot(one.stage, at)
	local wide = GearFx.part(one.stage, "Cloud", V(r * 1.3, 2, r * 1.3), WHITE)
	wide.Transparency, wide.CFrame = 1, at + UP
	local common = { FlipbookLayout = GRID, FlipbookMode = Enum.ParticleFlipbookMode.Random, EmissionDirection = Enum.NormalId.Top, Rotation = N(-22, 22), RotSpeed = N(-10, 10), LightInfluence = 0.55 }
	local function cloud(props: { [string]: any }): ParticleEmitter
		for key, value in common do
			props[key] = value
		end
		return GearFx.emitter(wide, "MeetSteam", props)
	end
	local low = cloud({ Size = S({ K(0, r * 0.35), K(0.3, r * 1.15, r * 0.2), K(1, r * 1.5, r * 0.25) }), Lifetime = N(1.5, 2.2), Speed = N(2, 4.5), SpreadAngle = Vector2.new(28, 28), Transparency = S({ K(0, 0.15), K(0.15, 0), K(0.62, 0.05), K(1, 1) }) })
	local high = cloud({ Size = S({ K(0, r * 0.5), K(1, r * 2.3, r * 0.3) }), Lifetime = N(2.4, 3.4), Speed = N(6, 9), SpreadAngle = Vector2.new(12, 12), Color = ColorSequence.new(hex("E9E4EA")), Transparency = S({ K(0, 0.35), K(0.3, 0.2), K(1, 1) }) })
	local wisp = cloud({ Size = S({ K(0, 0.6), K(1, 3, 0.6) }), Lifetime = N(0.7, 1.1), Speed = N(5, 9), SpreadAngle = Vector2.new(25, 25), Transparency = S({ K(0, 0.1), K(1, 1) }) })
	local drops = GearFx.emitter(wide, "HugeEmber", { Size = S({ K(0, 0.55, 0.2), K(1, 0) }), Lifetime = N(0.5, 0.9), Speed = N(14, 26), SpreadAngle = Vector2.new(38, 38), EmissionDirection = Enum.NormalId.Top, Acceleration = UP * -52 })
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = GLOW, math.min(60, r * 3.2), 0, false, spot
	local was = -1
	one.say = function(stage_: number)
		if stage_ ~= was then
			if stage_ == 1 then
				low:Emit(GearFx.few(9))
				high:Emit(GearFx.few(3))
				drops:Emit(GearFx.few(16))
			end
			was, one.since = stage_, one.t
		end
		local close = near(at.Position, 220)
		wisp.Rate, low.Rate, high.Rate = if stage_ == 0 and close then rate(20) else 0, if stage_ == 1 and close then rate(11) else 0, if stage_ == 1 and close then rate(4) else 0
		drops.Rate = if stage_ ~= 1 and close then rate(9) else 0
		wisp.Enabled, low.Enabled, high.Enabled, drops.Enabled = stage_ == 0, stage_ == 1, stage_ == 1, stage_ == 0
		light.Brightness = GearFx.dim() * (if stage_ == 0 then 1.2 + 0.5 * math.sin(one.t * 23) elseif stage_ == 1 then 2.4 * over(one.t - one.since, 0.5, 3.5, 0.7) + 0.6 else 0)
	end
	one.go = function()
		wisp.Enabled, low.Enabled, high.Enabled, drops.Enabled, light.Brightness = false, false, false, false, 0
	end
	return one
end

-- Black stones over a stream. They come up one row after the other, tremble when their time is nearly over, and sink.
function MeetFx.stones(into: Instance, size: Vector3): Thing
	local one = MeetFx.thing(into, 0.9)
	local rows = {}
	local count = math.max(1, math.round(size.Z / 3.2))
	local long, wide = size.Z / count / 3.2, size.X / 11.2
	for _ = 1, count do
		local model = GearFx.model(one.stage, "GearMeetRow")
		if model then
			table.insert(rows, model)
		end
	end
	local glow = GearFx.part(one.stage, "Glow", V(size.X * 0.94, 0.2, size.Z * 0.96), HOT, Enum.Material.Neon)
	local at, shake = NEW(), 0
	local function put(sunk: number, t: number)
		for i, model in rows do
			local up = span(t, (i - 1) * 0.09, (i - 1) * 0.09 + 0.34)
			local jump = (1 - up) * -2 + math.sin(up * math.pi) * 0.45
			local lean = if shake > 0 then TURN(math.noise(one.t * 9, i) * 0.05 * shake, 0, math.noise(one.t * 9, i + 40) * 0.05 * shake) else NEW()
			GearFx.set(model, at * NEW(0, 0.3 + jump - 2.2 * span(sunk, (i - 1) * 0.06, (i - 1) * 0.06 + 0.5) ^ 2, (i - 0.5) * 3.2 * long - size.Z / 2) * lean * TURN(0, if i % 2 == 0 then math.pi else 0, 0), V(wide, 1, long))
		end
		glow.CFrame = at * NEW(0, 0.02 - (1 - span(t, 0, 0.3)) * 1.5 - sunk * 2, 0)
		glow.Color = if shake > 0 then EMBER:Lerp(hex("FFB040"), 0.5 + 0.5 * math.sin(one.t * 16)) else EMBER:Lerp(hex("B8400A"), 0.5 + 0.5 * math.sin(one.t * 2.4))
		glow.Transparency = if t < count * 0.09 + 0.16 then 1 else 0
	end
	one.place = function(now: CFrame, cracks: boolean)
		at, shake = now, if cracks then math.min(1, shake + 0.05) else 0
		put(0, one.t)
	end
	one.go = function(_, t: number)
		put(t, 99)
	end
	return one
end

-- Balls of water on the Moon ----------------------------------------------------------------------------------------------------------------------------------

function MeetFx.ball(into: Instance, r: number, seed: number): Thing
	local one = MeetFx.thing(into)
	local model = GearFx.model(one.stage, "GearMeetDrop") or GearFx.plain(one.stage, { { "Ball", V(10, 10, 10), Vector3.zero, WATER, Enum.PartType.Ball } }, V(10, 10, 10))
	local small = {}
	for i = 1, 4 do
		table.insert(small, { model = GearFx.model(one.stage, "GearMeetDrop"), far = 1.16 + 0.16 * (i % 3), size = r * (0.016 + 0.008 * (i % 3)), turn = i * 1.9 + seed, high = math.sin(i * 2.4) * 0.55, pace = 0.5 + 0.17 * i })
	end
	local pool = GearFx.part(one.stage, "Light", V(0.06, r * 1.7, r * 1.7), WATER, nil) :: any
	pool.Shape, pool.Transparency = Enum.PartType.Cylinder, 0.62
	local net = layer(pool, "MeetNet", Enum.NormalId.Right, 9, 9, PALE, 0.3)
	local drip = GearFx.emitter(model.pieces[1].part, "MeetBall", { Size = S({ K(0, 0.25), K(0.2, 0.5, 0.15), K(1, 0.4) }), Lifetime = N(1, 1.5), Speed = N(0, 0.4), Acceleration = UP * -5, Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward })
	drip.Enabled = true
	one.place = function(at: Vector3, ground: number)
		local t, k = one.t + seed, r / 5
		local wide = 1 + 0.06 * math.sin(t * 2.1)
		GearFx.set(model, NEW(at) * TURN(math.sin(t * 0.5) * 0.22, seed + math.sin(t * 0.33) * 0.5, math.sin(t * 0.41) * 0.2), V(k * wide, k * (1 + 0.07 * math.sin(t * 2.1 + 2.2)), k * (1 + 0.06 * math.sin(t * 2.1 + 4.1))), 0.14)
		local close = near(at)
		drip.Rate = if close then rate(2.5) else 0
		for _, one_ in small do
			if one_.model then
				local turn = one_.turn + t * one_.pace
				GearFx.set(one_.model :: any, NEW(at + V(math.cos(turn) * one_.far, one_.high + 0.1 * math.sin(t + turn), math.sin(turn) * one_.far) * r) * TURN(turn, t, 0), V(1, 1.35, 1) * one_.size, if close then 0.1 else 1)
			end
		end
		pool.CFrame = NEW(at.X, ground + 0.07, at.Z) * TURN(0, 0, math.pi / 2)
		run(net, t * 0.8, math.sin(t * 0.6) * 1.5)
	end
	return one
end

-- Mud in the desert ---------------------------------------------------------------------------------------------------------------------------------------------

function MeetFx.mud(into: Instance, at: CFrame, r: number, seed: number): Thing
	local one = MeetFx.thing(into)
	local k = r / 5
	local model = GearFx.model(one.stage, "GearMeetMud") or GearFx.plain(one.stage, { { "Mud", V(0.3, 10, 10), Vector3.zero, hex("6B4023"), Enum.PartType.Cylinder } }, V(10, 0.3, 10))
	GearFx.set(model, at * TURN(0, seed, 0), V(k, math.sqrt(k) * 1.15, k))
	local count = math.round(r * 1.5) + 2
	for i = 1, count do
		local flower = GearFx.model(one.stage, if i % 2 == 0 then "GearMeetFlowerA" else "GearMeetFlowerB")
		if flower then
			local turn, size = seed + (i + 0.3 * math.sin(i * 7 + seed)) * 2 * math.pi / count, 1.15 + 0.35 * math.sin(i * 5 + seed)
			GearFx.set(flower, at * NEW(math.cos(turn) * r * 1.16, -0.15, math.sin(turn) * r * 1.16) * TURN(math.sin(i * 3) * 0.14, i * 2.1, math.cos(i * 4) * 0.14), V(size, size, size))
		end
	end
	local bubbles = {}
	for _ = 1, 4 do
		local part = GearFx.part(one.stage, "Bubble", V(1, 1, 1), hex("7C4C2B")) :: any
		part.Shape, part.Reflectance = Enum.PartType.Ball, 0.08
		table.insert(bubbles, { part = part, last = 9 })
	end
	local pop = GearFx.emitter(one.stage.anchor, "GearDrops", { Color = ColorSequence.new(hex("7C4C2B")), Size = S({ K(0, 0.3), K(1, 0.1) }), Lifetime = N(0.3, 0.5) })
	pop.Enabled = false
	one.draw = function()
		local close = near(at.Position)
		for i, bubble in bubbles do
			local long = 2.2 + 0.5 * i
			local t = (one.t + i * 1.3 + seed) % long
			local round = math.floor((one.t + i * 1.3 + seed) / long)
			local turn, far = round * 2.4 + i * 1.7, r * (0.15 + 0.42 * (math.sin(round * 5.1 + i * 3) * 0.5 + 0.5))
			local size = r * 0.34 * (0.7 + 0.3 * math.sin(round * 3 + i)) * soft(span(t, 0, long * 0.82))
			local gone = t > long * 0.82
			bubble.part.Transparency = if gone or not close then 1 else 0
			bubble.part.Size = Vector3.one * math.max(0.05, size)
			bubble.part.CFrame = at * NEW(math.cos(turn) * far, 0.12 + size * 0.1, math.sin(turn) * far)
		end
	end
	return one
end

-- A hole in the ice, and lava that has just gone cold ------------------------------------------------------------------------------------------------------------------

function MeetFx.hole(into: Instance, at: CFrame, r: number, seed: number): Thing
	local one = MeetFx.thing(into, 0.6)
	local k = r / 4.1
	local rim = GearFx.model(one.stage, "GearMeetHole")
	local water = GearFx.part(one.stage, "Cold", V(0.12, r * 2.1, r * 2.1), NIGHT) :: any
	water.Shape, water.CFrame, water.Reflectance = Enum.PartType.Cylinder, at * NEW(0, 0.06, 0) * TURN(0, 0, math.pi / 2), 0.05
	local shade, net = layer(water, "MeetNet", Enum.NormalId.Right, 11, 11, hex("062C55"), 0.35), layer(water, "MeetNet", Enum.NormalId.Right, 7.5, 7.5, hex("5FD6EC"), 0.25)
	local floes = {}
	for _ = 1, 2 do
		table.insert(floes, GearFx.model(one.stage, "GearMeetFloe") or false)
	end
	local box = GearFx.part(one.stage, "Cold", V(r, 0.4, r), WHITE)
	box.Transparency, box.CFrame = 1, at + UP * 0.4
	local mist = GearFx.emitter(box, "MeetFoam", {
		FlipbookLayout = GRID, FlipbookMode = Enum.ParticleFlipbookMode.Random, Size = S({ K(0, r * 0.3), K(1, r * 1.1) }), Lifetime = N(2, 3.2), Speed = N(0.7, 1.6), Color = ColorSequence.new(hex("D5EEFA")),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(20, 20), Rotation = N(-180, 180), Transparency = S({ K(0, 1), K(0.3, 0.72), K(1, 1) }),
	})
	mist.Enabled = true
	one.draw = function()
		local t, up = one.t, GearFx.out(span(one.t, 0, 0.45))
		if rim then
			GearFx.set(rim, at * NEW(0, (1 - up) * -0.8, 0) * TURN(0, seed, 0), V(k, 1, k))
		end
		for i, floe in floes do
			if floe then
				local turn, size = seed + i * 2.6 + t * 0.12, k * (0.75 + 0.2 * i)
				GearFx.set(floe :: any, at * NEW(math.cos(turn) * r * 0.45, 0.06 + 0.07 * math.sin(t * 1.3 + i * 2), math.sin(turn) * r * 0.45) * TURN(0.06 * math.sin(t * 1.1 + i), turn * 1.5, 0.05 * math.cos(t * 0.9 + i)), V(size, size, size))
			end
		end
		run(shade, -t * 0.4, t * 0.5)
		run(net, t * 0.6, math.sin(t * 0.7) * 0.8)
		mist.Rate = if near(at.Position) then rate(2.2) else 0
	end
	return one
end

-- bubbles: it lies under water, so what rises are bubbles. Otherwise it is steam.
function MeetFx.crust(into: Instance, at: CFrame, r: number, seed: number, bubbles: boolean): Thing
	local one = MeetFx.thing(into, 1.4)
	local k = r / 5
	local model = GearFx.model(one.stage, "GearMeetCrust") or GearFx.plain(one.stage, { { "Crust", V(0.4, 10, 10), Vector3.zero, hex("2B2832"), Enum.PartType.Cylinder } }, V(10, 0.4, 10))
	local glow = GearFx.part(one.stage, "Glow", V(0.1, r * 1.92, r * 1.92), GLOW, Enum.Material.Neon) :: any
	glow.Shape = Enum.PartType.Cylinder
	local box = GearFx.part(one.stage, "Rise", V(r, 0.3, r), WHITE)
	box.Transparency, box.CFrame = 1, at + UP * 0.5
	local steam = GearFx.emitter(box, "MeetSteam", {
		FlipbookLayout = GRID, FlipbookMode = Enum.ParticleFlipbookMode.Random, Size = S({ K(0, r * 0.3), K(0.4, r * 0.9, r * 0.2), K(1, r * 1.2) }), Lifetime = N(0.9, 1.5), Speed = N(4, 8),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(22, 22), Rotation = N(-30, 30), Transparency = S({ K(0, 0.1), K(0.4, 0.25), K(1, 1) }),
	})
	local balls = GearFx.emitter(box, "MeetBall", { Size = S({ K(0, 0.3), K(0.2, 1, 0.5), K(1, 1.3, 0.6) }), Lifetime = N(1, 1.9), Speed = N(4, 8), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(9, 9), LightInfluence = 0.3 })
	steam:Emit(GearFx.few(if bubbles then 4 else 9))
	steam.Enabled, steam.Rate = true, rate(if bubbles then 1.5 else 4)
	balls.Enabled, balls.Rate = bubbles, rate(9)
	local function put(sunk: number)
		local up = GearFx.out(span(one.t, 0, 0.3))
		GearFx.set(model, at * NEW(0, (1 - up) * -0.5 - sunk * 0.8, 0) * TURN(0, seed, 0), V(k, 1, k), if sunk > 0.98 then 1 else 0)
		glow.CFrame = at * NEW(0, 0.1 - sunk * 0.8, 0) * TURN(0, 0, math.pi / 2)
		glow.Color = EMBER:Lerp(hex("8E2C0A"), span(one.t, 0.2, 2.2))
		glow.Transparency = if sunk > 0.98 then 1 else 0
	end
	one.draw = function()
		put(0)
	end
	one.go = function(_, t: number)
		steam.Enabled, balls.Enabled = false, false
		put(soft(span(t, 0, 0.5)))
	end
	return one
end

-- The current under the sea ---------------------------------------------------------------------------------------------------------------------------------------

local LANE, LONG = 15, 46 -- studs between two ribbons, and between two pieces of one
-- Ribbons stand still in the world and the water runs through them, so you see that it moves and not that they follow you.
function MeetFx.current(into: Instance): Thing
	local one = MeetFx.thing(into, 1)
	local lanes: { [string]: any } = {}
	local box = GearFx.part(one.stage, "Drift", V(46, 13, 2), WHITE)
	box.Transparency = 1
	local common = { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(4, 4), Lifetime = N(2.2, 3.4) }
	local balls = GearFx.emitter(box, "MeetBall", { Size = S({ K(0, 0), K(0.15, 0.45, 0.25), K(1, 0.4, 0.2) }), Speed = N(13, 19), LightInfluence = 0.3 })
	local leaves = GearFx.emitter(box, "MeetGrass", { Size = S({ K(0, 0), K(0.15, 1.3, 0.5), K(0.85, 1.3, 0.5), K(1, 0) }), Speed = N(11, 16), Rotation = N(0, 360), RotSpeed = N(-60, 60) })
	for key, value in common do
		(balls :: any)[key], (leaves :: any)[key] = value, value
	end
	balls.Enabled, leaves.Enabled = true, true
	local function fade(lane: any, want: number, dt: number)
		lane.seen += math.clamp(want - lane.seen, -dt * 1.6, dt * 1.6)
		local clear = 1 - lane.seen * lane.strong
		lane.beam.Transparency = S({ K(0, 1), K(0.22, clear), K(0.78, clear), K(1, 1) })
	end
	local last = 0
	-- way: where it flows. turning: in a moment it will flow this way, so it is yellow and thin.
	one.place = function(at: Vector3, way: Vector3, turning: boolean)
		local dt = math.clamp(one.t - last, 0, 0.1)
		last = one.t
		local side = way:Cross(UP)
		local across, along = math.round(at:Dot(side) / LANE), math.round(at:Dot(way) / LONG)
		local wanted = {}
		for i = across - 2, across + 2 do
			for k = along - 1, along + 1 do
				local key = `{math.round(way.X * 10)}/{math.round(way.Z * 10)}/{i}/{k}`
				wanted[key] = true
				if not lanes[key] then
					local odd = math.noise(i * 1.37, k * 0.71, 3.3)
					local function hang(far: number, lean: number): Attachment
						local middle = side * (i * LANE + odd * 7) + way * (k * LONG + far) + UP * (at.Y + 4 + 3.6 * math.sin(i * 2.1) + lean)
						return GearFx.spot(one.stage, CFrame.lookAlong(middle, way) * TURN(0, math.pi / 2, 0)) -- a beam leaves along X of its attachment
					end
					local beam = GearFx.beam(one.stage, "MeetFlow", hang(-LONG * 0.72, 0), hang(LONG * 0.72, odd * 5), {
						TextureMode = Enum.TextureMode.Wrap, TextureLength = 34, TextureSpeed = 0.62 + 0.2 * odd, Width0 = 5, Width1 = 6.5, CurveSize0 = 16 * (1 + odd), CurveSize1 = 16 * (1 - odd),
						LightInfluence = 0.25, LightEmission = 0.15, FaceCamera = true, Segments = 18,
					})
					lanes[key] = { beam = beam, seen = 0, strong = 0.5 + 0.3 * math.abs(odd), way = way }
				end
			end
		end
		for key, lane in lanes do
			fade(lane, if not wanted[key] then 0 elseif turning then 0.75 else 1, dt)
			lane.beam.Color = ColorSequence.new(if turning and wanted[key] then hex("FFD45A") else hex("E6FCFF"))
			if lane.seen <= 0 and not wanted[key] then
				lane.beam.Attachment0:Destroy()
				lane.beam.Attachment1:Destroy()
				lane.beam:Destroy()
				lanes[key] = nil
			end
		end
		box.CFrame = CFrame.lookAlong(at - way * 26 + UP * 3, way)
		balls.Rate, leaves.Rate = rate(if turning then 6 else 15), rate(if turning then 1 else 4)
	end
	return one
end

-- Drops from boots that stay wet.
function MeetFx.wet(into: Instance): Thing
	local one = MeetFx.thing(into, 1)
	local spot = GearFx.spot(one.stage, NEW())
	local drops = GearFx.emitter(spot, "MeetBall", { Size = S({ K(0, 0.2), K(1, 0.34) }), Lifetime = N(0.5, 0.9), Speed = N(0.5, 2), SpreadAngle = Vector2.new(180, 180), Acceleration = UP * -6, ZOffset = 0 })
	drops.Enabled, drops.Rate = true, rate(7)
	one.place = function(at: Vector3)
		spot.WorldPosition = at
	end
	one.go = function()
		drops.Enabled = false
	end
	return one
end

return MeetFx
