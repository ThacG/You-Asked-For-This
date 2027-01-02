--!strict
-- The Hundred-hit shift, see vfx/GearHits/BRIEF.md. Moment 0 is when all the hits land. Whoever uses it is gone from the first line on and only
-- stands there again when the server says where: behind everything, with the back to it. Only looks.
local Lighting: Lighting? = nil
pcall(function() -- not on the pretend client of the tests
	Lighting = game:GetService("Lighting")
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxHits = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local SMOKE = Color3.fromHex("1E1530") -- clouds of ink instead of dust
local INK, PAPER, VIOLET, WHITE = Color3.fromHex("15131C"), Color3.fromHex("F2E6CB"), Color3.fromHex("A06BFF"), Color3.new(1, 1, 1)
local BEGINS = 2.45
local RESTS = -0.62 -- from here on nothing moves until the cap is on
local CLICK = -0.02
local STAYS, TEARS, ENDS = 0.56, 1.4, 4
local BACK = 1.15 -- the film is over
local MEN = { "GearHitsManA", "GearHitsManB", "GearHitsManC", "GearHitsManD" }
local HIGH = 12.2 -- of a stroke as it was modelled
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxHits.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- The pen upright before the chest, one hand on the barrel and one on the cap
local HOLDS = {
	Root = CF(0, -0.08, 0), Waist = A(-0.04, 0, 0), Neck = A(-0.28, 0, 0), LeftHip = A(0.06, 0, -0.1), RightHip = A(0.02, 0, 0.1), LeftKnee = A(-0.1, 0, 0), RightKnee = A(-0.06, 0, 0), LeftAnkle = A(0.04, 0, 0.08), RightAnkle = A(0.04, 0, -0.08),
	LeftShoulder = A(0.72, 0, 0.42), RightShoulder = A(1.1, 0, -0.45), LeftElbow = A(1.1, 0, 0), RightElbow = A(1.15, 0, 0),
} :: Poses.Pose

type Hit = { body: Model?, at: Vector3, to: Vector3, t: number, large: boolean, size: number, flip: boolean, lean: number, turn: number, lies: CFrame, man: Fx.Model?, stroke: Fx.Model, torn: Fx.Model, rim: Fx.Model, splat: BasePart, sign: Decal, plates: { Shock.Plate }, drops: { { model: Fx.Model, go: Vector3, size: number } }, tint: Color3, tugs: Vector3? }
type Show = { cast: Fx.Cast, hits: { Hit }, place: Vector3?, face: Vector3, middle: Vector3, stays: boolean, path: ((Vector3) -> ())? }
local shows: { [number]: Show } = {}

local function name(by: number): string
	return `Hits {by}`
end

-- Upright and across the view of whoever looks.
local function across(at: Vector3): CFrame
	local camera = workspace.CurrentCamera
	local look = if camera then (at - camera.CFrame.Position) * FLAT else Vector3.zAxis
	return CFrame.lookAlong(at, if look.Magnitude > 0.2 then look.Unit else Vector3.zAxis)
end

-- A stroke of ink on the floor from place to place, as soft as if somebody had drawn it in one go. bends: the ways through each place.
type Line = { beam: Beam, a: Attachment, b: Attachment, t: number, wide: number }
local function line(cast: Fx.Cast, from: Vector3, to: Vector3, before: Vector3, after: Vector3, t: number): Line
	local function tangent(p: Vector3, q: Vector3, mid: Vector3): CFrame
		local way = q - p
		local flat = way * V(1, 0.6, 1)
		return CF(mid + UP * 0.09) * CFrame.lookAlong(Vector3.zero, if flat.Magnitude > 0.2 then flat.Unit else Vector3.zAxis) * A(0, math.pi / 2, 0) * A(-math.pi / 2, 0, 0)
	end
	local a, b = Fx.spot(cast, tangent(before, to, from)), Fx.spot(cast, tangent(from, after, to))
	local long = (to - from).Magnitude
	local beam = Fx.beam(cast, "HitsPath", a, b, { LightInfluence = 1, Segments = 14, Width0 = 0, Width1 = 0, FaceCamera = false, TextureMode = Enum.TextureMode.Wrap, TextureLength = 9, CurveSize0 = long * 0.36, CurveSize1 = long * 0.36, ZOffset = 0.05 })
	return { beam = beam, a = a, b = b, t = t, wide = 3.1 }
end

function GearFxHits.Cast(event: any)
	local list = event.hits :: { any }
	if Fx.far(event.at) or not list or #list == 0 then
		return
	end
	local calm, heard = Fx.calm(), GearFxHits.Sound
	local lite = calm or Fx.few(10) < 7
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = by ~= nil and by == me
	local who = Swap.Find(event.by, nil)
	local key = name(event.by)
	local pace = math.max(0.3, event.when - (event.from or event.when - BEGINS)) / BEGINS
	local cast: Fx.Cast
	local show: Show
	local lines: { Line } = {}
	local hits: { Hit } = {}
	local pen: Fx.Model, cap: Fx.Model, bill: Fx.Model
	local lamps: { PointLight } = {}
	local grade: ColorCorrectionEffect?
	local built, filmed, tried = false, false, false
	local first = event.at - UP * 3
	local seat: Vector3? = nil
	local nearSide: Film.Side? = nil
	local stand: { from: Vector3, far: number }?, sought = nil, false

	local function build()
		built = true
		local had: { [any]: number } = {}
		local foot = Fx.ray(event.at, UP * -14)
		first = if foot then foot.Position else first
		for i, row in list do
			local tall = 5
			if row.body then
				local high = Fx.Measure(row.body)
				tall = high or 5
			end
			local size = math.clamp(tall * 2.05, 9.5, 28) / HIGH
			local ceiling = Fx.ray(row.to + UP * 2, UP * 40)
			if ceiling then
				size = math.min(size, math.max(5, ceiling.Position.Y - row.to.Y - 0.3) / HIGH)
			end
			local nth = (had[row.body or i] or 0) + 1 -- the second one on the same monster goes across the first
			had[row.body or i] = nth
			if nth > 1 then
				size *= 0.86
			end
			local tint = Shock.floor(row.to, 4)
			local splat = Fx.part(cast, "Splat", V(1, 0.05, 1), WHITE)
			splat.Transparency = 1
			local sign = Fx.picture(splat, "HitsSplat", Enum.NormalId.Top)
			local one: Hit = {
				body = row.body, at = row.at, to = row.to, t = (row.when - event.when) / pace, large = row.large == true, size = size * (0.94 + 0.12 * roll(cast.seed, i)),
				flip = i % 2 == 0, lean = if nth > 1 then 0.85 - 0.5 * (nth % 2) else (roll(cast.seed, i + 10) - 0.5) * 0.5, turn = if nth > 1 then (if nth % 2 == 0 then 0.9 else -0.9) else 0, lies = CF(row.to), man = nil,
				stroke = Shock.bring(cast, "GearHitsStroke", V(3, 12, 1), INK), torn = Shock.bring(cast, "GearHitsTorn", V(3, 12, 1), INK), rim = Shock.bring(cast, "GearHitsEdge", V(0.2, 12, 0.2), INK),
				splat = splat, sign = sign, plates = {}, drops = {}, tint = tint,
			}
			Shock.plain(one.rim, INK)
			if not (lite and i > 4) then
				one.man = Shock.bring(cast, MEN[(i - 1) % 4 + 1], V(3, 5.5, 0.2), PAPER)
			end
			if not calm then
				for k = 1, if lite then 2 else 5 do
					local turn, far = k * 2.4 + i, 0.5 + 0.5 * roll(cast.seed, i * 20 + k)
					one.drops[k] = { model = Shock.bring(cast, "GearHitsDrop", V(0.5, 0.5, 1), INK), go = V(math.sin(turn) * 11 * far, 13 + 11 * roll(cast.seed, i * 20 + k + 7), math.cos(turn) * 11 * far), size = 0.55 + 0.7 * roll(cast.seed, i * 20 + k + 13) }
				end
			end
			hits[i] = one
		end
		-- The way from one to the next. Its last piece comes with the word of the server
		local places = { first }
		for _, one in hits do
			table.insert(places, one.at)
		end
		for i = 2, #places do
			lines[i - 1] = line(cast, places[i - 1], places[i], places[i - 2] or places[i - 1], places[i + 1] or places[i], hits[i - 1].t - 0.09)
		end
		show.path = function(to)
			table.insert(lines, line(cast, places[#places], to, places[#places - 1], to + (to - places[#places]), RESTS - 0.05))
		end
		pen = Shock.bring(cast, "GearHitsPen", V(0.36, 1.8, 0.36), INK)
		cap = Shock.bring(cast, "GearHitsCap", V(0.4, 0.9, 0.4), INK)
		bill = Shock.bring(cast, "GearHitsReceipt", V(1.5, 4, 0.1), PAPER)
		for i = 1, 2 do
			lamps[i] = Fx.light(cast, VIOLET, 34)
			lamps[i].Parent = Fx.spot(cast, CF(event.at))
		end
		if mine and not calm then
			local new = Instance.new("ColorCorrectionEffect")
			new.Name, new.Parent, grade = "GearHits", Lighting, new
		end
	end

	-- Does a monster stand on this way, or right before the lens?
	local function blocked(from: Vector3, to: Vector3): boolean
		local map = workspace:FindFirstChild("ContractMap")
		local way = (to - from) * FLAT
		for _, body in if map then map:GetChildren() else {} do
			if body:IsA("Model") and body:GetAttribute("Creature") then
				local gap = (body:GetPivot().Position - from) * FLAT
				if gap.Magnitude < 6 or (gap - way * math.clamp(gap:Dot(way) / math.max(0.01, way:Dot(way)), 0, 1)).Magnitude < 3.5 then
					return true
				end
			end
		end
		return false
	end

	-- From where most of the monsters and of the doubles beside them can be seen at once.
	local function survey(): Vector3
		local wide, middle = 5, show.middle + UP * 2.6
		for _, one in hits do
			wide = math.max(wide, ((one.to - show.middle) * FLAT).Magnitude + 3, one.size * HIGH * 0.55)
		end
		local away = (first - show.middle) * FLAT
		away = if away.Magnitude > 1 then away.Unit else Vector3.zAxis
		local best, most = middle + away * 5 + UP * 3, 0
		for _, turn in { 0.35, -0.35, 0, 0.8, -0.8, 1.3, -1.3, 2, -2, 2.6, -2.6, math.pi } do
			local way = CFrame.Angles(0, turn, 0):VectorToWorldSpace(away)
			for _, share in { 1, 0.75, 0.5 } do
				local from = middle + (way + UP * 0.42) * (wide * 1.35 + 3) * share
				if not Fx.ray(middle, (from - middle) * 1.08) then
					local marks = share
					for _, one in hits do -- nobody right before the lens
						marks -= if ((one.at - from) * FLAT).Magnitude < 8 then 1.5 elseif ((one.to - from) * FLAT).Magnitude < 5 + 5 * one.size then 1 else 0
						marks += (if Fx.ray(from, one.to + UP * 4 - from) then 0 else 1) + if Fx.ray(from, one.at + UP * 2.5 - from) then 0 else 0.6
					end
					if marks > most + 0.05 then
						best, most = from, marks
					end
					break
				end
			end
		end
		return best
	end

	-- From where the calm one can be seen whole, with the monsters behind. nil: too much stands about here
	local function seek(here: Vector3)
		local face = show.face
		local side = face:Cross(UP)
		local best = 0
		for _, far in { 7, 5.6, 4.4 } do
			for _, off in { 3.4, -3.4, 5, -5, 2.2, -2.2, 0.8, -0.8 } do
				local from = here + face * far + side * off * far / 7 - UP * 0.9
				local good = not blocked(from, here)
				for _, to in { here + UP * 1.4, here + side * 1.4, here - side * 1.4, here - UP * 1.5 } do
					good = good and Fx.ray(from, to - from) == nil
				end
				if good then
					local marks = 1
					for _, one in hits do -- seen, and not behind the back of the calm one
						local to = one.to + UP * 5
						if not Fx.ray(from, (to - from) * 0.9) then
							local away = ((here - from) * FLAT).Unit:Angle(((to - from) * FLAT).Unit)
							marks += 0.3 + math.min(away, 0.45) * 3 - math.max(0, away - 0.8) * 2
						end
					end
					if marks > best then
						best, stand = marks, { from = from, far = far }
					end
				end
			end
		end
	end

	-- Three pictures: the cap comes off. Somebody is everywhere. And the calm one in front, while behind them nothing has happened yet
	local function shoot(p: number, root: BasePart)
		if not tried then
			tried = true
			filmed = p < -BEGINS * 0.75 and Film.begin(key)
		end
		if not filmed or not Film.on(key) then
			return
		end
		local here = root.Position
		if p >= BACK - 0.3 then
			Film.wake(key, here + UP * 1.5, show.middle + UP * 2.5)
			Film.home()
			return
		end
		Film.body(true)
		if p >= RESTS and show.place and not sought then
			sought = true
			seek(here)
		end
		if p < hits[1].t - 0.04 then
			local face = root.CFrame.LookVector * FLAT
			nearSide = nearSide or Film.side(here + UP, face, 5, 0.2, { 0.75, -0.75, 1.1, -1.1, 0.4, -0.4, 1.7, -1.7, 2.3, -2.3, 2.9 })
			local way = (nearSide :: Film.Side).way
			local near = math.min((nearSide :: Film.Side).far, 5) * (1 - 0.14 * soft(span(p, -BEGINS, hits[1].t)))
			-- It flies out of the own eyes and turns round, since Roblox needs a third of a second to draw the own body again
			local lands = CFrame.lookAt(here + way * near + UP * 0.5, here + UP * 0.9)
			local flies = soft(span(p, -BEGINS, -BEGINS + 0.34))
			local cf = CFrame.lookAlong(here + UP * 1.5, face):Lerp(lands, flies)
			Film.to(cf.Position, cf.Position + cf.LookVector, 60 - 14 * flies)
		elseif not stand then
			seat = seat or survey()
			Film.to((seat :: Vector3):Lerp(show.middle + UP * 2.6, 0.12 * span(p, hits[1].t, RESTS)), show.middle + UP * 2.6, 52)
		else
			local face = show.face
			local far = stand.far
			local kick = keys(p, { 0, 0, 0.05, 1, 0.45, 0.3, BACK, 0 })
			local shake = if p > 0 then (V(roll(1, math.floor(p * 30)), roll(2, math.floor(p * 30)), 0) - V(0.5, 0.5, 0)) * 0.45 * (1 - span(p, 0, 0.4)) else Vector3.zero
			local from = stand.from - face * far * 0.12 * soft(span(p, RESTS, 0)) + face * 0.6 * kick
			local look = here - face * 9 + UP * (2.6 + 1.1 * kick)
			Film.to(from + shake, look, 56 + 12 * kick)
		end
	end

	cast = Fx.start(key, event.when, ENDS, function(t)
		local p = if t < 0 then t / pace else t
		if not built then
			build()
		end
		local part = who and Swap.Root(who)
		if mine and not calm and part and p < BACK then
			shoot(p, part)
		else
			Film.cut(key)
		end
		local own = mine and not Film.on(key)
		local there = p < hits[1].t - 0.02 or show.place ~= nil and p >= RESTS or p > -0.3
		if who then
			Swap.Veil(who, not there and not own)
		end

		-- Pen and cap
		local opens = keys(p, { -BEGINS + 0.44, 0, -BEGINS + 0.58, 1, hits[1].t, 1.25, RESTS, 1.05, -0.16, 0.86, CLICK, 0 })
		local shown = there and p < 1.9
		if shown and part then
			local camera = workspace.CurrentCamera
			local size = (if own then 0.9 else 1.05) * soft(span(p, -BEGINS + (if own then 0 else 0.24), -BEGINS + (if own then 0.16 else 0.36))) * (1 - soft(span(p, 1.65, 1.9)))
			local base = if own and camera then camera.CFrame * CF(0.02, -0.72, -2.5) * A(-0.12, 0, 0.16) else part.CFrame * CF(0.08, 0.3, -1.3) * A(-0.1, 0, 0.2)
			local nods = if p > 0 and p < 0.2 then 0.05 * math.sin(p / 0.2 * math.pi) else 0
			base *= CF(0, -nods, 0)
			Fx.set(pen, base, Vector3.one * math.max(0.02, size), if size < 0.03 then 1 else 0)
			Fx.set(cap, base * CF(0.3 * opens * (if p < RESTS then 1 else 0.3), 1.05 * opens * size, 0) * A(0, 0, -0.5 * opens * (if p < RESTS then 1 else 0.25)), Vector3.one * math.max(0.02, size), if size < 0.03 then 1 else 0)
			Fx.beat(cast, p, CLICK, "click", function()
				heard("HhClick", part.Position, 0.9, 60)
				if not calm then
					Fx.throw(Fx.spot(cast, base * CF(0, 0.2, 0)), "HugeGlint", 1, { Color = VIOLET:Lerp(WHITE, 0.35), Speed = N(0), Lifetime = N(0.22), Size = Fx.swell(0.4, 2.6, 0.2), LightEmission = 1, LightInfluence = 0, ZOffset = 1 })
				end
			end)
		else
			Fx.hide(pen)
			Fx.hide(cap)
		end
		Fx.beat(cast, p, -BEGINS + 0.42, "cap", function()
			heard("HhCap", event.at, 0.7, 50)
		end)

		-- The colours step back while everybody waits
		if grade then
			local held = keys(p, { -BEGINS, 0, hits[1].t, 0.45, RESTS, 0.55, -0.3, 1, -0.01, 1, 0.02, 0.15, 0.5, 0 })
			grade.Saturation, grade.Brightness, grade.Contrast = -0.72 * held, -0.05 * held, 0.08 * held
		end

		for i, one in hits do
			local u = p - one.t
			local late = 0.12 * (#hits - i) / math.max(1, #hits - 1)
			local h = p - late
			-- Somebody was here
			local man = one.man
			if man then
				if u < 0 or h > 1.1 or stand and mine and ((one.at - stand.from) * FLAT).Magnitude < 13 and Film.on(key) then -- not right before the lens
					Fx.hide(man)
				else
					local comes = if calm then 1 else over(span(u, 0, 0.07), 3)
					local melts = soft(span(h, 0.25, 1.0))
					local lies = across(one.at)
					local faces = (one.to - one.at):Dot(lies.RightVector) < 0 -- the pen points at the monster
					local stands = lies * (if faces then A(0, math.pi, 0) else CFrame.identity)
					local shiver = if h > 0 and h < 0.25 then 0.05 * math.sin(h * 90) else 0
					Fx.set(man, stands * A(0, 0, shiver) * CF(0, 0.05, 0), V((0.5 + 0.5 * comes) * (1 + 0.5 * melts), comes * (1 - 0.97 * melts), 1) * 0.95, if melts >= 0.99 then 1 else 0)
				end
			end
			Fx.beat(cast, p, one.t, `dash {i}`, function()
				heard("HhDash", one.at, 0.4 + 0.07 * i, 70)
				if not calm then
					Fx.throw(Fx.spot(cast, CF(one.at + UP * 2.4)), "GearDrops", 4, { EmissionDirection = Enum.NormalId.Top, Speed = N(6, 15), SpreadAngle = Vector2.new(70, 70), Acceleration = UP * -60, Lifetime = N(0.25, 0.45), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = Fx.swell(0.5, 0.8, 0.1, 0.2), LightInfluence = 0.5 })
				end
			end)

			-- First only a thin line. Then all of it
			local size = one.size
			if h < 0 then
				local body = one.body
				local feet = if body and body.Parent then body:GetPivot().Position * FLAT + UP * one.to.Y else one.to
				one.lies = across(feet) * A(0, (if one.flip then math.pi else 0) + one.turn, one.lean)
			end
			local turns = if h < 0 then 0 else 0.10 * out(span(h, 0, 0.5)) + 0.10 * span(h, 0.3, TEARS)
			local stands = one.lies * CF(-2.5 * size, 0, 0) * CF(0, 5 * size, 0) * A(0, 0, -turns) * CF(0, -5 * size, 0)
			if u < 0 or h > 0.34 then
				Fx.hide(one.rim)
			elseif h < 0 then
				local draws = if calm then 1 else soft(span(u, 0, 0.1))
				Fx.set(one.rim, stands, V(1, draws, 1) * size, 0)
			else
				Fx.beat(cast, h, 0, `lit {i}`, function()
					Shock.plain(one.rim, VIOLET, Enum.Material.Neon)
				end)
				local thin = 1 - soft(span(h, 0.16, 0.34))
				Fx.set(one.rim, stands * CF(0.25 * size, 0, 0), V(1.0 + 0.1 * thin, 1, 1.6 + 2 * thin) * size, 1 - thin)
			end
			if h >= 0 then
				local grows = if calm then soft(span(h, 0, 0.2)) else keys(h, { 0, 0.35, 0.045, 1.16, 0.1, 0.97, 0.17, 1.02, 0.25, 1 })
				if h < STAYS then
					Fx.set(one.stroke, stands * A(0, 0, if calm then 0 else 0.5 * (1 - out(span(h, 0, 0.07)))), V(grows, grows, grows) * size, 0)
					Fx.hide(one.torn)
				elseif h < TEARS then
					local sags = span(h, STAYS, TEARS)
					Fx.hide(one.stroke)
					Fx.set(one.torn, stands * CF(0, -1.6 * size * sags ^ 2, 0), V(1, 1 - 0.34 * sags ^ 2, 1 - 0.5 * sags) * size, soft(span(sags, 0.72, 1)))
				else
					Fx.hide(one.stroke)
					Fx.hide(one.torn)
				end
				Fx.beat(cast, h, 0, `burst {i}`, function()
					if i == #hits then
						heard("HhBurst", one.to, 1, 180)
						Fx.ink(cast, one.to + UP * 4)
					elseif i % 2 == 1 then
						heard("HhBurst", one.to, 0.45, 120)
					end
					one.tugs = (one.lies.RightVector * FLAT).Unit
					local way = one.lies.RightVector
					for k = 1, if calm then 3 elseif lite then 4 else 7 do -- the floor opens along the stroke
						local off = (k - (if lite then 2.5 else 4)) * 1.5 * size
						local spot = one.to + way * off + one.lies.LookVector * (if k % 2 == 0 then 1.1 else -1.1) * size
						one.plates[k] = Shock.plate(cast, spot, (one.lies.LookVector * (if k % 2 == 0 then 1 else -1) + way * off * 0.15).Unit, (0.55 + 0.35 * roll(cast.seed, i * 9 + k)) * size, 0.01 * k, i * 9 + k, one.tint)
					end
					one.splat.CFrame = CF(one.to + UP * (0.06 + 0.004 * i)) * A(0, i * 1.9, 0)
					if not calm then
						local spot = Fx.spot(cast, CF(one.to + UP * 0.6))
						for _, art in { "HugeDust", "HugeDustB" } do
							Fx.throw(spot, art, 1, { Color = SMOKE, EmissionDirection = Enum.NormalId.Top, Speed = N(8, 26), Drag = 3.2, SpreadAngle = Vector2.new(50, 50), Lifetime = N(0.7, 1.3), Size = Fx.swell(0.7 * size, 1.9 * size, 2.3 * size, 0.3) })
						end
						Fx.throw(spot, "HugeClods", 4, { Color = one.tint:Lerp(WHITE, 0.12), EmissionDirection = Enum.NormalId.Top, Speed = N(22, 50), SpreadAngle = Vector2.new(40, 40), Acceleration = UP * -80, RotSpeed = N(-260, 260), Lifetime = N(0.5, 1), Size = Fx.swell(0.35, 0.75, 0.5, 0.3) })
						for k = 0, if lite then 1 else 3 do
							local from = stands * CF(({ -2.4, -1.4, 1.5, 4.5 })[k + 1] * size, ({ 3.2, 8, 10.6, 11 })[k + 1] * size, 0)
							Fx.throw(Fx.spot(cast, from), "GearDrops", 5, { EmissionDirection = Enum.NormalId.Top, Speed = N(10, 30), SpreadAngle = Vector2.new(75, 75), Acceleration = UP * -75, Drag = 0.8, Lifetime = N(0.5, 0.95), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = Fx.swell(0.6, 1.3, 0.2, 0.4), LightInfluence = 0.5 })
						end
						Fx.throw(spot, "GearScrap", 6, { Color = PAPER, EmissionDirection = Enum.NormalId.Top, Speed = N(14, 34), SpreadAngle = Vector2.new(60, 60), Acceleration = UP * -26, Drag = 1.8, Lifetime = N(1, 1.9), Size = Fx.swell(0.35, 0.9, 0.7, 0.3) })
					end
				end)
				Fx.beat(cast, h, 0.45, `rain {i}`, function()
					if i == #hits then
						heard("HhRain", show.middle, 0.7, 90)
					end
					if not calm then
						Fx.throw(Fx.spot(cast, stands * CF(1.5 * size, 9 * size, 0)), "GearDrops", 9, { Shape = Enum.ParticleEmitterShape.Box, EmissionDirection = Enum.NormalId.Bottom, Speed = N(2, 12), SpreadAngle = Vector2.new(60, 60), Acceleration = UP * -60, Lifetime = N(0.45, 0.75), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = Fx.swell(0.4, 0.8, 0.5, 0.3), LightInfluence = 0.5 })
					end
				end)
				Shock.stand(one.plates, h, 2.3, calm)
				local wide = 8.5 * size * out(span(h, 0.03, 0.2)) * (1 + 0.12 * span(h, 0.5, 1.4))
				one.splat.Size = V(math.max(0.05, wide), 0.05, math.max(0.05, wide))
				one.sign.Transparency = if h < 0.03 then 1 else soft(span(h, 2.9, 3.8))
				for _, drop in one.drops do
					local from = one.to + UP * 5 * size
					local way = drop.go - UP * 62 * h
					local at = from + drop.go * h - UP * 31 * h * h
					if at.Y < one.to.Y + 0.1 or h > 1.6 then
						Fx.hide(drop.model)
					else
						Fx.set(drop.model, CFrame.lookAlong(at, way), V(1, 1, 1 + way.Magnitude / 40) * drop.size * size, 0)
					end
				end
				local body = one.body
				if body and body.Parent and one.tugs and not calm then -- it is lifted off its feet
					if h < 0.55 then
						local axis = UP:Cross(one.tugs :: Vector3).Unit
						local heavy = if one.large then 0.35 else 1
						Fx.Tugs[body] = CF(UP * 2.4 * heavy * math.sin(math.pi * span(h, 0, 0.5))) * CFrame.fromAxisAngle(axis, keys(h, { 0, 0, 0.06, 0.55, 0.3, 0.35, 0.55, 0 }) * heavy)
					else
						Fx.Tugs[body] = nil
						one.tugs = nil
					end
				end
			end
		end

		for i, one in lines do -- it dries from its beginning to its end
			local comes, goes = soft(span(p, one.t, one.t + 0.09)), soft(span(p, 1.5 + 0.16 * i, 2.3 + 0.16 * i))
			one.beam.Enabled = comes > 0 and goes < 1
			one.beam.Width0, one.beam.Width1 = one.wide * comes * (1 - goes), one.wide * (0.25 + 0.75 * comes) * comes * (1 - goes)
		end

		-- Two lamps for all of it: one where the first stroke stands, one in the middle
		if p > -0.05 then
			local last = hits[#hits]
			for i, lamp in lamps do
				local spot = lamp.Parent :: Attachment
				spot.WorldPosition = (if i == 1 then last.to else show.middle) + UP * 4.5 + (if show.place then show.face * 2.5 else Vector3.zero)
				Fx.knock(lamp, p, { 0, if own then 1.4 else 2.6, 0.07, 1.7, 0.2, 1, 0.42, 0.45, 0.8, 0 })
			end
		end

		-- And the bill for it
		local u = p - 0.75
		if u > 0 and show.place and not calm then
			local from = (show.place :: Vector3) - show.face * 4.5 + show.face:Cross(UP) * 2.2
			local high = math.max(0.12, 6.5 - 2.5 * u)
			local lies = high <= 0.12
			local sways = if lies then 0 else math.sin(u * 3.4)
			local eye = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or from
			local at = from + UP * high + show.face:Cross(UP) * sways * 0.9
			local clear = math.max(soft(span(u, 2.7, 3.1)), 1 - span(u, 0, 0.2))
			Fx.set(bill, (if lies then CFrame.lookAlong(at, show.face) * A(math.pi / 2, 0, 0) else across(at) * A(0.5 * sways, math.pi, 0.45 * sways)), Vector3.one * 0.62, if (at - eye).Magnitude < 3 then 1 else clear)
		else
			Fx.hide(bill)
		end

		if own and not calm then
			Fx.push(keys(p, { -BEGINS, 0, RESTS, -3, CLICK, -5, 0.05, 6, 0.5, 0 }), 0)
		end
	end)
	local middle = Vector3.zero
	for _, row in list do
		middle += row.to / #list
	end
	show = { cast = cast, hits = hits, place = nil, face = Vector3.zAxis, middle = middle, stays = true, path = nil }
	shows[event.by] = show

	local poses = RunService.Stepped:Connect(function()
		local p = cast.last / (if cast.last < 0 then pace else 1)
		local character = by and by.Character
		if character and character.Parent and p > -BEGINS and p < 2 and not (mine and not Film.on(key)) then
			Poses.apply(character, HOLDS, soft(span(p, -BEGINS, -BEGINS + 0.18)) * (1 - soft(span(p, 1.6, 2))))
		end
	end)
	if mine then
		Hands.Sign = function()
			local t = workspace:GetServerTimeNow() - event.when
			local p = if t < 0 then t / pace else t
			if p < -BEGINS or p > 1.9 then
				return nil
			end
			local up = soft(span(p, -BEGINS, -BEGINS + 0.18)) * (1 - soft(span(p, 1.6, 1.9)))
			local opens = keys(p, { -BEGINS + 0.44, 0, -BEGINS + 0.58, 1, RESTS, 1, CLICK, 0 })
			return { V(0.3 + 0.3 * opens, -2.2 + 1.95 * up + 0.7 * opens * up, -2.45), V(-0.55, 0.5, -0.65), V(-0.3, 1, 0.2) }, { V(-0.25, -2.4 + 1.3 * up, -2.45), V(0.55, 0.45, -0.7), V(0.3, 1, 0.2) }
		end
	end
	table.insert(cast.undo, function()
		poses:Disconnect()
		if mine then
			Hands.Sign = nil
		end
		if grade then
			grade:Destroy()
		end
		if who then
			Swap.Veil(who, false)
		end
		for _, one in hits do
			if one.body and one.tugs then
				Fx.Tugs[one.body] = nil
			end
		end
		if shows[event.by] == show then
			shows[event.by] = nil
		end
		Film.cut(key)
	end)
end

-- There they stand, and nothing has happened yet.
function GearFxHits.Arrive(event: any)
	local show = shows[event.by]
	if show then
		show.place, show.face, show.stays = event.at, event.face or show.face, event.stays == true
		if show.path and not show.stays then
			show.path(event.at)
		end
	end
end

function GearFxHits.Off(event: any)
	Fx.stop(name(event.by))
end

return GearFxHits
