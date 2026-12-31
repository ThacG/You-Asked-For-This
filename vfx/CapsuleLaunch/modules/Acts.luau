--!strict
-- One small performance per capsule. Each act returns three callbacks:
--   act(t)          extra movement and squash before ignition (0 to 2.7 seconds)
--   climb(u, full)  height and twist on the way up
--   step(t, dt, cf) thrown pieces, trails and leftovers for the whole cast
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type Kit = {
	base: CFrame, span: Vector3, art: { [string]: string }, rng: Random, reduced: boolean, density: number,
	anchor: (Instance, CFrame) -> (Part, Attachment), emitter: (Instance, string, { [string]: any }) -> ParticleEmitter, curve: (...{ number }) -> NumberSequence,
}
type Stage = { act: (number) -> (CFrame, number), climb: (number, number) -> (number, number), step: (number, number, CFrame) -> () }

local Acts = {}
local HOLD, IGNITION, LIFT, VANISH, DROP, LAND = 2.3, 2.7, 2.85, 6.2, 9.6, 10.5
local WHITE = Color3.new(1, 1, 1)
local CLEAR = Color3.fromRGB(206, 200, 188) -- tape is milky, not a lamp

local function rise(u: number, full: number): (number, number)
	return 260 * (u / full) ^ 3 + 1.2 * math.min(u / 0.4, 1), math.rad(25) * (u / full) ^ 2
end

local function crouch(t: number, from: number, deep: number): number
	return deep * math.clamp((t - from) / (HOLD - from), 0, 1) ^ 1.4
end

function Acts.new(cast: any, source: Instance, kit: Kit): Stage
	local folder, base, art, rng, curve = cast.folder, kit.base, kit.art, kit.rng, kit.curve
	local pieces = ReplicatedStorage:FindFirstChild("BossDeskPieces")
	local fired: { [string]: boolean } = {}
	local function once(name: string, at: number, t: number, fn: () -> ())
		if t >= at and not fired[name] then
			fired[name] = true
			if t < at + 0.5 then
				fn()
			end
		end
	end
	local function count(n: number): number
		return math.max(1, math.floor(n * kit.density + 0.5))
	end

	-- A solid thrown piece that follows a planned arc with two bounces, rests and shrinks away.
	type Toss = { model: Model, size: number, from: Vector3, to: Vector3, start: number, air: number, peak: number, spin: Vector3, gone: number, floor: number, stick: boolean? }
	local tosses: { Toss } = {}
	local function toss(name: string, scale: number, from: Vector3, to: Vector3, start: number, air: number, peak: number, gone: number): Toss?
		local prefab = pieces and pieces:FindFirstChild(name)
		if not (prefab and prefab:IsA("Model")) then
			return nil
		end
		local model = prefab:Clone()
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			end
		end
		model:ScaleTo(scale)
		model:PivotTo(CFrame.new(0, -900, 0))
		model.Parent = folder
		local item: Toss = { model = model, size = scale, from = from, to = to, start = start, air = air, peak = peak, spin = Vector3.new(rng:NextNumber(4, 9), rng:NextNumber(-3, 3), rng:NextNumber(-8, 8)), gone = gone, floor = 0.7 * scale }
		table.insert(tosses, item)
		return item
	end
	local function fly(t: number)
		for _, s in tosses do
			local u = t - s.start
			if u < 0 or t > s.gone + 0.5 then
				if s.model.Parent then
					s.model:PivotTo(CFrame.new(0, -900, 0))
				end
				continue
			end
			local a = math.clamp(u / s.air, 0, 1)
			local at = s.from:Lerp(s.to, a) + Vector3.yAxis * (s.peak * 4 * a * (1 - a))
			local out = (s.to - s.from) * Vector3.new(1, 0, 1)
			local turn = CFrame.Angles(s.spin.X * u, s.spin.Y * u, s.spin.Z * u)
			if s.stick then -- comes down upright, bites into the desk and rings
				local v = math.max(u - s.air, 0)
				local ring = 0.16 * math.exp(-v * 5) * math.sin(v * 38) * (if a >= 1 then 1 else 0)
				turn = CFrame.Angles(s.spin.X * 1.3 * (1 - a), s.spin.Y * 0.4, s.spin.Z * (1 - a) + ring)
			elseif a >= 1 then
				local v = u - s.air
				local skid = 1 - math.exp(-v * 4)
				local hop = if v < 0.34 then 1.8 * 4 * (v / 0.34) * (1 - v / 0.34) elseif v < 0.54 then 0.5 * 4 * ((v - 0.34) / 0.2) * (1 - (v - 0.34) / 0.2) else 0
				at = s.to + out * 0.12 * skid + Vector3.yAxis * hop
				local rest = CFrame.Angles(s.spin.X * s.air, s.spin.Y * (s.air + 0.4), s.spin.Z * s.air)
				local flat = CFrame.Angles(math.rad(90), s.spin.Y * (s.air + 0.4), 0)
				turn = rest:Lerp(flat, math.clamp(v / 0.5, 0, 1))
			end
			local size = s.size * math.clamp((s.gone + 0.4 - t) / 0.4, 0.02, 1)
			if math.abs(s.model:GetScale() - size) > 0.01 then
				s.model:ScaleTo(size)
			end
			s.model:PivotTo(base * CFrame.new(at + Vector3.yAxis * s.floor) * turn)
		end
	end

	-- A sheet of four drawings. Every particle keeps the drawing it was born with.
	local function bits(parent: Instance, image: string, props: { [string]: any }): ParticleEmitter
		local e = kit.emitter(parent, image, props)
		e.FlipbookLayout, e.FlipbookMode, e.FlipbookStartRandom, e.FlipbookFramerate = Enum.ParticleFlipbookLayout.Grid2x2, Enum.ParticleFlipbookMode.Loop, true, NumberRange.new(0)
		return e
	end
	local function puff(at: CFrame, tint: Color3, size: number, speed: number): ParticleEmitter
		local _, point = kit.anchor(folder, base * at)
		return kit.emitter(point, art.smoke, {
			Color = ColorSequence.new(tint), Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(speed * 0.5, speed), SpreadAngle = Vector2.new(35, 35), Drag = 4,
			EmissionDirection = Enum.NormalId.Back, Size = curve({ 0, size * 0.4 }, { 0.4, size, size * 0.3 }, { 1, size * 1.2 }), Rotation = NumberRange.new(-60, 60), Transparency = curve({ 0, 0.1 }, { 0.5, 0.45 }, { 1, 1 }),
		})
	end

	local room = 0
	for id = 1, 5 do
		if CollectionService:HasTag(source, "Room" .. id) then
			room = id
		end
	end
	local calm = if kit.reduced then 0 else 1
	local top = kit.span.Y
	local stage: Stage = {
		act = function(t)
			return CFrame.identity, crouch(t, 1.45, 0.055)
		end,
		climb = rise,
		step = function(t)
			fly(t)
		end,
	}

	if room == 1 then -- the stapler chomps faster and faster, then springs. Its hinge is on the right, so the left side opens.
		local bites = { 0.22, 0.62, 0.94, 1.18, 1.36, 1.5 }
		local spray = {}
		for i, at in bites do
			toss("FxStaple", if i % 3 == 0 then 1.1 else 0.8, Vector3.new(-11, 4.5, 4), Vector3.new(-(14 + (i % 3) * 4.6), 0, 1 + i * 3), at, 0.55 + 0.05 * (i % 3), 4 + (i % 4) * 1.6, 3.9 + i * 0.1) -- the smoke takes these away, so that only the three big ones are left
			spray[i] = puff(CFrame.new(-11, 1.4, 5) * CFrame.Angles(0, math.rad(-60), 0), Color3.fromRGB(250, 236, 224), 4, 17)
		end
		-- Three big ones come down again and stay stuck in the desk. That is what the launch leaves behind.
		local params = RaycastParams.new()
		params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { folder, source }
		local stuck = {}
		for i, s in { { -17, 8, 4.35, 2.3 }, { 16, 14, 4.75, 1.8 }, { -11.5, 20, 5.1, 1.6 } } do
			local above = (base * CFrame.new(s[1], 14, s[2])).Position
			local ground = workspace:Raycast(above, -Vector3.yAxis * 24, params)
			local y = if ground then base:PointToObjectSpace(ground.Position).Y else 0
			local item = toss("FxStaple", s[4], Vector3.new(s[1] * 0.4, 62, s[2] * 0.3), Vector3.new(s[1], y, s[2]), s[3] - 0.95, 0.95, 5, 9.3 + i * 0.1)
			if item then
				item.stick, item.floor = true, 0.85 * s[4]
			end
			local _, point = kit.anchor(folder, base * CFrame.new(s[1], y + 0.5, s[2]))
			stuck[i] = { at = s[3], dust = puff(CFrame.new(s[1], y + 0.6, s[2]), Color3.fromRGB(240, 206, 170), 2.4 * s[4], 9), chips = bits(point, art.splinters, {
				Lifetime = NumberRange.new(0.7, 1.3), Speed = NumberRange.new(12, 30), SpreadAngle = Vector2.new(52, 52), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -62, 0),
				Size = curve({ 0, 1, 0.3 }, { 0.8, 1.7, 0.7 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-380, 380), LightInfluence = 0.3, Brightness = 1.15,
			}) }
		end
		local shedAt, shedPoint = kit.anchor(folder, base)
		local shed = bits(shedPoint, art.staples, {
			Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(6, 16), SpreadAngle = Vector2.new(60, 60), EmissionDirection = Enum.NormalId.Bottom, Acceleration = Vector3.new(0, -34, 0), Drag = 0.6,
			Size = curve({ 0, 1.5, 0.5 }, { 0.85, 1.4, 0.4 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-420, 420), LightInfluence = 0.4, Brightness = 1.2,
		})
		stage.act = function(t)
			local hit, open = 0, 0
			for i, at in bites do
				local u = t - at
				local wait = math.min(0.2, if i == 1 then 0.2 else (at - bites[i - 1]) * 0.7)
				if u >= -wait and u < 0 then -- rears up on its hinge, a little higher every time, and snaps shut
					local v = 1 + u / wait
					open = math.rad(11 + 1.4 * i) * math.sin(math.min(v * 1.5, 1) * math.pi * 0.5) * (1 - math.max(0, v - 0.8) * 5)
				elseif u >= 0 and u < 0.34 then
					hit += 0.17 * math.exp(-u * 15)
				end
			end
			local hinge = 11
			return CFrame.new(hinge, 0, 0) * CFrame.Angles(0, 0, -open * (if kit.reduced then 0.4 else 1)) * CFrame.new(-hinge, 0, 0), hit + crouch(t, 1.6, 0.26)
		end
		stage.climb = function(u, full)
			local h, twist = rise(u, full)
			return h + 15 * (1 - math.exp(-u * 7)), twist * 0.4 -- the spring lets go before the engines catch up
		end
		stage.step = function(t, _, cf)
			fly(t)
			for i, at in bites do
				once("bite" .. i, at, t, function()
					spray[i]:Emit(count(4))
				end)
			end
			for i, s in stuck do
				once("stuck" .. i, s.at, t, function()
					s.dust:Emit(count(4))
					s.chips:Emit(count(9))
				end)
			end
			shedAt.CFrame = cf * CFrame.new(0, 2, 0)
			shed.Enabled, shed.Rate = t > LIFT and t < 4.6, 26 * kit.density
		end
	elseif room == 2 then -- the alarm clock rings and panics
		local rings = {}
		for i, s in { 1, -1 } do
			local at = base * CFrame.new(s * 7, top - 6, 2) * CFrame.Angles(0, if s > 0 then 0 else math.pi, math.rad(24))
			local _, point = kit.anchor(folder, at)
			rings[i] = kit.emitter(point, art.ring, {
				Lifetime = NumberRange.new(0.32, 0.42), Speed = NumberRange.new(16, 20), SpreadAngle = Vector2.new(4, 9), EmissionDirection = Enum.NormalId.Right, Drag = 2,
				Size = curve({ 0, 3 }, { 0.3, if s > 0 then 9 else 6.5 }, { 1, if s > 0 then 11 else 8 }), Rotation = NumberRange.new(if s > 0 then -30 else 150, if s > 0 then -18 else 162), LightEmission = 0.4, Brightness = 1.5, Transparency = curve({ 0, 0.1 }, { 0.5, 0.25 }, { 1, 1 }),
			})
		end
		local sweatAt, sweatPoint = kit.anchor(folder, base)
		local sweat = kit.emitter(sweatPoint, art.smoke, {
			Color = ColorSequence.new(Color3.fromRGB(190, 228, 255)), Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(14, 22), SpreadAngle = Vector2.new(40, 40), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -50, 0),
			Size = curve({ 0, 0.9, 0.3 }, { 1, 0.3 }), Transparency = curve({ 0, 0.05 }, { 1, 0.6 }),
		})
		local loseAt, losePoint = kit.anchor(folder, base)
		local lose = bits(losePoint, art.numbers, {
			Lifetime = NumberRange.new(1.8, 2.8), Speed = NumberRange.new(18, 40), SpreadAngle = Vector2.new(180, 24), EmissionDirection = Enum.NormalId.Right, Acceleration = Vector3.new(0, -30, 0), Drag = 1.1,
			Size = curve({ 0, 1.6 }, { 0.12, 4.2, 1.1 }, { 0.85, 3.6, 0.8 }, { 1, 0 }), Rotation = NumberRange.new(-30, 30), RotSpeed = NumberRange.new(-160, 160), Brightness = 1.25,
		})
		toss("FxBell", 1.5, Vector3.new(6, top - 5, 3), Vector3.new(15, 0, 13), 2.78, 1.3, 7, 9.3)
		stage.act = function(t)
			local loud = if t < 1.5 then math.clamp(t / 0.12, 0, 1) * (if t > 0.62 and t < 0.74 then 0.15 else 1) else math.clamp(1.7 - t, 0, 0.2) * 5
			local run = if t < 1.55 then math.sin(t * 7.4) * math.clamp(t * 2, 0, 1) * math.clamp((1.55 - t) * 4, 0, 1) else 0
			local buzz = math.sin(t * 74) * loud * calm
			return CFrame.new(2.4 * run, 0.55 * math.abs(math.sin(t * 14.8)) * math.abs(run), 0) * CFrame.Angles(0, math.rad(6) * run, math.rad(3.2) * buzz - math.rad(5) * run), crouch(t, 1.7, 0.1)
		end
		stage.climb = function(u, full)
			local h = rise(u, full)
			return h, math.pi * 5 * (u / full) ^ 1.7
		end
		stage.step = function(t, _, cf)
			fly(t)
			for k = 0, 10 do
				local at = 0.06 + k * 0.13
				once("ringA" .. k, at, t, function()
					rings[1]:Emit(1)
				end)
				once("ringB" .. k, at + 0.07, t, function()
					rings[2]:Emit(1)
				end)
			end
			sweatAt.CFrame = cf * CFrame.new(0, top * 0.72, 5)
			for k, at in { 0.3, 0.8, 1.2, 1.62 } do
				once("sweat" .. k, at, t, function()
					sweat:Emit(count(5))
				end)
			end
			loseAt.CFrame = cf * CFrame.new(0, 11, 6)
			for k, at in { LIFT + 0.12, 3.35, 3.8, 4.2 } do
				once("lose" .. k, at, t, function()
					lose:Emit(count(({ 7, 5, 4, 3 })[k]))
				end)
			end
		end
	elseif room == 3 then -- the lunchbox hiccups and nearly loses its lunch
		local mouthAt, mouth = kit.anchor(folder, base)
		local snack = bits(mouth, art.food, {
			Lifetime = NumberRange.new(1.1, 2), Speed = NumberRange.new(16, 34), SpreadAngle = Vector2.new(38, 38), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -52, 0), Drag = 0.5,
			Size = curve({ 0, 0.8 }, { 0.15, 2.3, 0.8 }, { 0.85, 2.1, 0.6 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-300, 300), Brightness = 1.2,
		})
		local burp = puff(CFrame.new(0, top - 2, 6), Color3.fromRGB(198, 240, 168), 4.5, 14)
		toss("FxSandwich", 1.5, Vector3.new(0, top * 0.8, 4), Vector3.new(-12.5, 0, 13), 2.74, 1.5, 15, 9.35)
		local gulp = toss("FxSandwich", 1.5, Vector3.new(0, top * 0.75, 2), Vector3.new(0, top * 0.72, 2), 0.86, 0.62, 9, 1.48) -- pops out, falls straight back in
		if gulp then
			gulp.floor = 0
		end
		local hics = { 0.24, 0.82, 1.5 }
		stage.act = function(t)
			local squash, hop, tip = 0, 0, 0
			for i, at in hics do
				local u, power = t - at, 0.75 + i * 0.12
				if u > -0.16 and u < 0 then
					squash = 0.1 * power * (1 + u / 0.16)
				elseif u >= 0 and u < 0.5 then
					squash -= 0.15 * power * math.exp(-u * 8) * math.cos(u * 17)
					hop = math.max(hop, 2.1 * power * 4 * math.clamp(u / 0.34, 0, 1) * (1 - math.clamp(u / 0.34, 0, 1)))
					tip = math.rad(if i == 2 then -5 else 4) * math.exp(-u * 6) * calm
				end
			end
			return CFrame.new(0, hop, 0) * CFrame.Angles(tip, 0, tip * 0.6), squash + crouch(t, 1.9, 0.13)
		end
		stage.step = function(t, _, cf)
			fly(t)
			mouthAt.CFrame = cf * CFrame.new(0, top * 0.72, 2)
			once("hic1", hics[1], t, function()
				snack:Emit(count(3))
			end)
			once("hic2", hics[2], t, function()
				snack:Emit(count(7))
				burp:Emit(count(5))
			end)
			once("hic3", hics[3], t, function()
				burp:Emit(count(2))
				snack:Emit(1)
			end)
			once("fountain", LIFT, t, function()
				snack:Emit(count(16))
			end)
			snack.Enabled, snack.Rate = t > 3 and t < 4.5, 20 * kit.density
		end
	elseif room == 4 then -- the tape dispenser charges, is yanked back by its own tape and rips free
		local tailPart, tail = kit.anchor(folder, base * CFrame.new(0, 0.6, 12) * CFrame.Angles(0, 0, math.rad(90)))
		local _, head = kit.anchor(folder, base)
		local strip = Instance.new("Beam")
		strip.Texture, strip.TextureMode, strip.TextureLength, strip.TextureSpeed = art.ribbon, Enum.TextureMode.Wrap, 26, 0
		strip.Attachment0, strip.Attachment1, strip.FaceCamera, strip.Segments = tail, head, false, 14
		strip.Width0, strip.Width1, strip.LightEmission, strip.LightInfluence, strip.Brightness, strip.Enabled = 7, 7, 0, 0.9, 0.75, false
		strip.Transparency, strip.Parent = NumberSequence.new(0.05), tailPart
		local flutter, f0 = kit.anchor(folder, base)
		local f1 = Instance.new("Attachment")
		f0.Position, f1.Position, f1.Parent = Vector3.new(3.4, 0, 0), Vector3.new(-3.4, 0, 0), flutter
		local ribbon = Instance.new("Trail")
		ribbon.Texture, ribbon.TextureMode, ribbon.TextureLength = art.ribbon, Enum.TextureMode.Wrap, 26
		ribbon.Attachment0, ribbon.Attachment1, ribbon.Lifetime, ribbon.MinLength, ribbon.Enabled = f0, f1, 3.6, 0.6, false
		ribbon.Transparency, ribbon.WidthScale = curve({ 0, 0.05 }, { 0.6, 0.2 }, { 1, 1 }), curve({ 0, 1 }, { 0.7, 0.85 }, { 1, 0.2 })
		ribbon.LightEmission, ribbon.LightInfluence, ribbon.Brightness, ribbon.Color, ribbon.Parent = 0, 0.9, 0.75, ColorSequence.new(CLEAR), flutter
		local ripAt, ripPoint = kit.anchor(folder, base)
		local scraps = bits(ripPoint, art.curls, {
			Lifetime = NumberRange.new(2.6, 4.4), Speed = NumberRange.new(8, 22), SpreadAngle = Vector2.new(80, 80), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(1.5, -9, 0), Drag = 1.8,
			Size = curve({ 0, 0.6 }, { 0.1, 2.4, 0.8 }, { 0.85, 2.2, 0.6 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-130, 130), LightInfluence = 0.9, Brightness = 0.75, Color = ColorSequence.new(CLEAR),
		})
		local screech = puff(CFrame.new(0, 1, 9), Color3.fromRGB(236, 226, 206), 3, 18)
		toss("FxRoll", 1.4, Vector3.new(5, 14, 4), Vector3.new(14, 0, 14), 3.62, 1.1, 5, 9.4)
		local RIP = 3.6
		stage.act = function(t)
			-- leans back, creeps, then lunges and is stopped short
			local back = math.clamp(t / 0.7, 0, 1) - math.clamp((t - 1.05) / 0.12, 0, 1)
			local lunge = if t > 1.05 then math.exp(-(t - 1.05) * 6) * math.sin(math.clamp((t - 1.05) / 0.16, 0, 1) * math.pi * 0.5) else 0
			local wobble = if t > 1.2 then math.exp(-(t - 1.2) * 5) * math.sin((t - 1.2) * 26) else 0
			return CFrame.new(0, 0.9 * lunge, -2.2 * back + 2.6 * lunge) * CFrame.Angles(math.rad(-9) * back + math.rad(7) * lunge + math.rad(3) * wobble * calm, 0, 0), crouch(t, 1.7, 0.12) + 0.05 * wobble
		end
		stage.climb = function(u, full)
			local h, twist = rise(u, full)
			local free = RIP - LIFT
			if u < free then -- up 17 studs, stretched, dragged back to 9
				local v = u / free
				return 17 * math.sin(math.min(v * 1.7, 1) * math.pi * 0.5) - 8 * math.clamp((v - 0.6) / 0.4, 0, 1) ^ 2, 0
			end
			local v = (u - free) / (full - free)
			return 9 + 26 * math.min(v * 3, 1) + h * v, twist * 3
		end
		stage.step = function(t, _, cf)
			fly(t)
			head.WorldCFrame = cf * CFrame.new(0, 11.5, 7.6) * CFrame.Angles(0, 0, math.rad(90))
			local tight = t > 1.02 and t < RIP
			strip.Enabled = tight
			local pull = math.clamp((t - LIFT) / 0.5, 0, 1)
			strip.CurveSize0, strip.CurveSize1 = 6 * (1 - pull), 5 * (1 - pull)
			strip.Width1 = 7 - 2.6 * pull -- stretched thin just before it rips
			strip.Color = ColorSequence.new(CLEAR:Lerp(Color3.fromRGB(255, 176, 150), pull * 0.7))
			flutter.CFrame = cf * CFrame.new(0, 3, 7) * CFrame.Angles(0, 0, 0.5 * math.sin(t * 3.4))
			ribbon.Enabled = t > RIP and t < VANISH - 0.4
			ripAt.CFrame = base * CFrame.new(0, 8, 9)
			once("lunge", 1.06, t, function()
				screech:Emit(count(8))
			end)
			once("rip", RIP, t, function()
				scraps:Emit(count(16))
			end)
		end
	elseif room == 5 then -- the snow globe is shaken into a blizzard, and leaves a snowman
		local heart = base * CFrame.new(0, 11, 0)
		local swirl = {}
		for i, s in { { 7.4, 1.5, 0.5 }, { 5.2, -2.1, 3.5 }, { 8.2, 1.1, -3 } } do
			local part, point = kit.anchor(folder, heart)
			swirl[i] = { part = part, r = s[1], speed = s[2], y = s[3], e = bits(point, art.flakes, {
				Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0.5, 2), SpreadAngle = Vector2.new(180, 180), Size = curve({ 0, 0.2 }, { 0.3, 1.1, 0.4 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120), LightEmission = 0.3,
			}) }
		end
		local _, core = kit.anchor(folder, base * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.rad(-8)))
		local blizzard = bits(core, art.flakes, {
			Lifetime = NumberRange.new(1.4, 2.8), Speed = NumberRange.new(20, 48), SpreadAngle = Vector2.new(30, 55), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(4, -9, 0), Drag = 1.6,
			Size = curve({ 0, 0.6 }, { 0.2, 2, 0.9 }, { 0.8, 1.6, 0.5 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-160, 160), LightEmission = 0.35, Brightness = 1.3,
		})
		local skyPart = kit.anchor(folder, base * CFrame.new(0, 34, 6))
		skyPart.Size = Vector3.new(38, 1, 34)
		local fall = bits(skyPart, art.flakes, {
			Lifetime = NumberRange.new(4, 5.5), Speed = NumberRange.new(5, 8), SpreadAngle = Vector2.new(14, 14), EmissionDirection = Enum.NormalId.Bottom, Acceleration = Vector3.new(0.5, 0, 0.3),
			Size = curve({ 0, 0 }, { 0.1, 1.1, 0.5 }, { 0.85, 1, 0.4 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-70, 70), LightEmission = 0.25,
		})
		local trails = {}
		for i, tint in { Color3.fromRGB(150, 226, 255), Color3.fromRGB(226, 246, 255) } do
			local part, a0 = kit.anchor(folder, base)
			local a1 = Instance.new("Attachment")
			a0.Position, a1.Position, a1.Parent = Vector3.new(0, 1.6, 0), Vector3.new(0, -1.6, 0), part
			local trail = Instance.new("Trail")
			trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.Enabled, trail.FaceCamera = a0, a1, 1.5, false, true
			trail.Color, trail.Transparency, trail.WidthScale = ColorSequence.new(tint, Color3.fromRGB(110, 150, 255)), curve({ 0, 0.15 }, { 0.5, 0.5 }, { 1, 1 }), curve({ 0, 0.4 }, { 0.3, 1.3 }, { 1, 2.2 })
			trail.LightEmission, trail.LightInfluence, trail.Parent = 0.55, 0, part
			trails[i] = { part = part, trail = trail, phase = if i == 1 then 0 else 2.5, r = if i == 1 then 12 else 9 }
		end
		local prefab = pieces and pieces:FindFirstChild("FxSnowman")
		local snowman: Model? = if prefab and prefab:IsA("Model") then prefab:Clone() else nil
		if snowman then
			for _, p in snowman:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
				end
			end
			snowman:PivotTo(CFrame.new(0, -900, 0))
			snowman.Parent = folder
		end
		local poof = puff(CFrame.new(0, 2, 0), WHITE, 6, 16)
		stage.act = function(t)
			local a = 0
			for i, at in { 0.12, 0.62, 1.12 } do -- three slow tips, like a hand turning it over
				local u = math.clamp((t - at) / 0.48, 0, 1)
				a += (if i % 2 == 0 then -1 else 1) * math.sin(u * math.pi) * (9 + i * 2)
			end
			return CFrame.new(-a * 0.09, math.abs(a) * 0.13, 0) * CFrame.Angles(math.rad(a) * 0.35, 0, math.rad(a)), crouch(t, 1.7, 0.09)
		end
		stage.climb = function(u, full)
			local h, twist = rise(u, full)
			return h, twist * 4
		end
		stage.step = function(t, _, cf)
			fly(t)
			local power = math.clamp(t / 1.2, 0, 1)
			for i, s in swirl do
				local a = t * s.speed * (3 + 5 * power) + i * 2.1
				s.part.CFrame = cf * CFrame.new(s.r * math.cos(a), 11 + s.y + math.sin(a * 0.6) * 2, s.r * math.sin(a))
				s.e.Enabled, s.e.Rate = t < 4.4, (14 + 34 * power) * kit.density
			end
			once("blizzard", IGNITION, t, function()
				blizzard:Emit(count(46))
			end)
			blizzard.Enabled, blizzard.Rate = t > IGNITION and t < 3.7, 60 * kit.density
			fall.Enabled, fall.Rate = t > 3.4 and t < 9.2, 22 * kit.density
			for _, s in trails do
				local a = t * 5.2 + s.phase
				s.part.CFrame = cf * CFrame.new(s.r * math.cos(a), 8, s.r * math.sin(a))
				s.trail.Enabled = t > LIFT + 0.2 and t < VANISH - 0.3
			end
			if snowman then
				local up = math.clamp((t - 6.7) / 0.5, 0, 1)
				local bounce = if up > 0 then 1 + 0.35 * math.exp(-(t - 6.7) * 5) * math.sin((t - 6.7) * 17) else 0
				if t > 6.7 and t < LAND - 0.02 then
					local look = math.clamp((t - DROP) / 0.35, 0, 1) -- notices the shadow, looks up
					snowman:ScaleTo(math.max(2.1 * up * bounce, 0.05))
					snowman:PivotTo(base * CFrame.new(0, 2.2 * up, 3) * CFrame.Angles(math.rad(-26) * look, 0, math.rad(9) * math.sin(t * 7) * (1 - look) * calm))
				else
					snowman:PivotTo(CFrame.new(0, -900, 0))
				end
				once("hello", 6.7, t, function()
					poof:Emit(count(7))
				end)
				once("goodbye", LAND, t, function()
					poof:Emit(count(16))
				end)
			end
		end
	end
	return stage
end

return Acts
