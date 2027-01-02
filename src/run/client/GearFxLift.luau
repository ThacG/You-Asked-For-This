--!strict
-- Going up, see vfx/GearLift/BRIEF.md. It hangs on the unseen part in workspace.GearWorld, so whoever comes later finds it standing there.
-- Moment 0 is when it comes out of the floor. How high the deck is at any moment is told by GearRules.lift, the same sum that carries the
-- bodies and the loot. Everything else hangs on that height: first the cabin comes up under the deck, then the scissors open between them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Kit = require(Client:WaitForChild("Kit"))
local Rules = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("GearRules"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxLift = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP = Vector3.yAxis
local WHITE, WARM, SPARK, GLOW = Color3.new(1, 1, 1), Color3.fromHex("FFB45E"), Color3.fromHex("FF9A3A"), Color3.fromHex("DB6A0A")
local BRASS, IVORY, INK, YELLOW = Color3.fromHex("C9953A"), Color3.fromHex("E9D2AC"), Color3.fromHex("2A282C"), Color3.fromHex("E9A21C")
local BUMPS, LATE = { -0.5, -0.28, -0.2 }, 0.12 -- in the last moment before the hit nothing moves
local BELLY, CABIN, FOLD, ARM = 1.75, 7.75, 1.1, 6.9 -- how deep the deck is, how high the cabin, how high the folded scissors, and from pin to pin
local STAGE = 3.6 -- about how high one pair of arms stands
local TILE = V(2.9, 0.22, 2.58)
local GONE = 1.9 -- seconds after it is down until the last tile is gone
local RISE, SINK, FALLS = Rules.Lift.Rise, Rules.Lift.Sink, Rules.Lift.Falls
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxLift.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

type Lift = { cast: Fx.Cast, at: CFrame, begins: number, part: BasePart?, down: { at: number, quick: boolean }?, shake: number? }
local lifts: { [string]: Lift } = {}
local finished: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function key(at: Vector3): string
	return `Lift {math.round(at.X * 2)} {math.round(at.Y)} {math.round(at.Z * 2)}`
end

-- Is the own body on this deck? Others are seen a little later than they are, so for them the deck waits for a moment as well.
local function aboard(at: CFrame, half: number): boolean
	local me = Players.LocalPlayer
	local middle = me and me.Character and me.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local off = if middle then at:PointToObjectSpace(middle.Position) else Vector3.one * 99
	return math.abs(off.X) < half + 0.5 and math.abs(off.Z) < half + 0.5
end

-- The little number over the dial, for whoever rides along.
local function counter(cast: Fx.Cast): (CFrame, string, number) -> ()
	local gui, text = Instance.new("BillboardGui"), Instance.new("TextLabel")
	gui.Name, gui.Size, gui.LightInfluence, gui.MaxDistance = "Floor", UDim2.fromScale(1.5, 1.1), 0, 60
	text.BackgroundTransparency, text.Size, text.TextScaled, text.TextColor3, text.TextStrokeTransparency, text.TextStrokeColor3 = 1, UDim2.fromScale(1, 1), true, WARM, 0.2, INK
	text.FontFace = Kit.COMIC
	text.Parent = gui
	local spot = Fx.spot(cast, CFrame.identity)
	gui.Adornee, gui.Parent = spot, cast.folder
	return function(at, word, clear)
		gui.Enabled = clear < 1
		spot.WorldCFrame = at
		text.Text, text.TextTransparency, text.TextStrokeTransparency = word, clear, 0.2 + 0.8 * clear
	end
end

local function start(name: string, at: CFrame, begins: number, stops: number, high: number, size: number): Lift
	local calm = Fx.calm()
	local seed = begins % 97
	local foot, heard = at.Position, GearFxLift.Sound
	local one: Lift
	local cast: Fx.Cast
	local ground = Fx.ground(foot + UP)
	local tint: Color3
	local lag = if aboard(at, Rules.Lift.Half * size) then 0 else 0.1
	local ends = stops - begins
	local up = V(size, size, size)

	local bring = Shock.bring
	local button, frame, deck, arrow, cabin, lamp, cable
	local gates: { Fx.Model }, arms: { { Fx.Model } }, tiles: { { part: BasePart, x: number, z: number, n: number } } = {}, {}, {}
	local plates, dust, light, floorLight, roofLight, write
	local stages = math.clamp(math.round((high / size - BELLY - CABIN) / STAGE), 1, 4)
	local ceiling = nil :: Vector3?
	local sparks: ParticleEmitter?

	cast = Fx.start(name, begins, ends + SINK + GONE, function(real)
		local t = real - (if real > 0 then lag else 0)
		local down = one.down
		local sinks = if down then t - down.at elseif t > ends then t - ends else 0
		local quick = down ~= nil and down.quick
		local lasts = if quick then FALLS else SINK
		local level = Rules.lift(t, high, if sinks > 0 then sinks else nil, quick)
		local stands = t > RISE and sinks <= 0

		-- The button under a foot, the yellow frame, and three knocks from below
		local pops = if calm then soft(span(t, -0.68, -0.5)) else over(span(t, -0.69, -0.55), 2)
		if t < 0.05 then
			local pressed_ = keys(t, { -0.56, 1, -0.5, 0.45, -0.4, 0.6 })
			Fx.set(button, at * CF(0, (pops - 1) * 0.8, -1.9 * size), V(0.75, 0.75 * pressed_, 0.75), 0)
			Fx.set(frame, at * CF(0, 0.02, 0), up * V(1, 1, 1) * (0.6 + 0.4 * pops), if pops > 0.05 then 0 else 1)
		else
			Fx.hide(button)
			Fx.hide(frame)
		end
		Fx.beat(cast, t, -0.66, "ding", function()
			heard("GuDing", foot, 0.9, 60)
		end)
		local jump = 0
		for i, when in if calm then { BUMPS[1] } else BUMPS do
			local high_ = ({ 0.35, 0.65, 1.1 })[i]
			local u = span(t, when, when + LATE)
			jump = math.max(jump, high_ * math.sin(u * math.pi))
			Fx.beat(cast, t, when, `bump{i}`, function()
				heard("GuBump", foot, 0.6 + 0.15 * i, 80)
				if not calm then
					for side = 0, 3 do
						local edge = at * A(0, side * math.pi / 2, 0) * CF(0, 0.2, -4.2 * size)
						Shock.burst(cast, edge * A(0.9, 0, 0), tint, 0.4 + 0.5 * i, 0.7 + 0.35 * i)
					end
					Fx.push(-0.6 * i, 0)
				end
			end)
		end

		-- The deck with the floor on its back. The tiles slide off to one side, one after the other, and lie there until it goes down again
		local sway = if stands and not calm then 0.012 * math.sin(t * 1.7) * math.min(1, t - RISE) else 0
		local since = if one.shake then t - one.shake else -1
		if since > 0 and sinks <= 0 then -- something large leans on it
			sway += 0.05 * math.sin(since * 23) * (if calm then 0.3 else 1) * math.min(1, 0.4 + since)
		end
		local lean = A(0, 0, sway)
		local top = at * CF(0, level - 0.1, 0)
		local seen = if t > 0 and not (sinks > lasts) then 0 else 1
		Fx.set(deck, at * lean * CF(0, level - 0.1, 0), up, seen)
		Fx.set(arrow, at * lean * CF(0, level + 0.1 * size, -4.3 * size), up, seen)
		for _, tile in tiles do
			local home = CF(tile.x * size, 0, tile.z * size)
			local last, leaves = tile.n == 1, 0.34 + 0.075 * tile.n + 0.1 * roll(seed, tile.n)
			local clear = 0
			if t <= 0 then
				local lift = jump * (0.5 + 0.8 * roll(seed, tile.n + 30))
				tile.part.CFrame = at * home * CF(0, lift - 0.08, 0) * A((roll(seed, tile.n + 40) - 0.5) * lift * 0.5, 0, (roll(seed, tile.n + 50) - 0.5) * lift * 0.5)
				clear = if t < BUMPS[1] or jump < 0.02 then 1 else 0
			elseif last and sinks > 0 then -- the last one is pushed back on, and it is crooked
				local u = sinks - lasts
				if u < 0 then
					clear = 1
				else
					tile.part.CFrame = at * CF(0.5 * (1 - out(span(u, 0, 0.3))) + 0.3, 0.1 + 1.6 * (1 - soft(span(u, 0, 0.18))), 0.2) * A(0.05, 0.35 * soft(span(u, 0.05, 0.3)), -0.06)
					clear = soft(span(u, 1.2, 1.7))
				end
			elseif t < leaves then
				tile.part.CFrame = at * CF(0, level, 0) * home
			else -- over the right edge, down in an arc, and it lies there
				local u = t - leaves
				local rim = 4.6 * size
				local go = rim - tile.x * size
				local slides = 0.28
				if u < slides then
					tile.part.CFrame = at * CF(0, level + 0.05, 0) * home * CF(go * (u / slides) ^ 1.7, 0, 0) * A(0, 0, -0.5 * (u / slides) ^ 2)
				else
					local fall = u - slides
					local high_ = Rules.lift(leaves + slides, high)
					local far = rim + 1.2 + 3.2 * roll(seed, tile.n + 60)
					local lands = math.sqrt(2 * math.max(high_, 0.5) / 75)
					local f = math.min(1, fall / lands)
					local lies = at * CF(far + (roll(seed, tile.n + 61) - 0.5), 0.1 + 0.16 * (tile.n % 3), tile.z * size * 1.15) * A((roll(seed, tile.n + 62) - 0.5) * 0.5, roll(seed, tile.n + 63) * 3, (roll(seed, tile.n + 64) - 0.5) * 0.7)
					local flies = at * CF(rim + (far - rim) * f, high_ * (1 - f * f) + 0.1, tile.z * size * 1.15) * A(f * 3 * (roll(seed, tile.n + 65) - 0.3), 0, -0.5 - f * 4.5)
					tile.part.CFrame = if f < 1 then flies else lies
					Fx.beat(cast, t, leaves + slides + lands, `land{tile.n}`, function()
						if tile.n % 3 == 1 then
							heard("GuTile", lies.Position, 0.5, 60)
						end
						if not calm then
							Fx.throw(Fx.spot(cast, lies), "HugeDust", 2, { Color = tint:Lerp(WHITE, 0.45), EmissionDirection = Enum.NormalId.Top, Speed = N(4, 10), SpreadAngle = Vector2.new(70, 70), Drag = 4, Lifetime = N(0.5, 0.9), Size = Fx.swell(0.8, 2.2, 2.7, 0.3) })
						end
					end)
				end
				clear = soft(span(sinks, lasts * 0.4, lasts + 0.3))
			end
			tile.part.Transparency = clear
			for _, item in tile.part:GetChildren() do
				(item :: Texture).Transparency = clear
			end
		end

		-- Under it the cabin and the scissors
		local room = level - (BELLY + CABIN) * size
		local base = math.min(0, room - FOLD * size) -- the cabin comes up until it stands
		local wide = room - base
		local inside = at * CF(0, base, 0)
		Fx.set(cabin, inside, up, seen)
		local rattle = if calm or t < RISE then 0 else 0.09 * math.sin(t * 55) * (1 - span(t, RISE + 0.1, RISE + 0.7))
		local opens = keys(t, { RISE + 0.1, 1.33, RISE + 0.3, 1.0, RISE + 0.42, 1.08, RISE + 0.75, 0.66 }) + rattle + 0.6 * soft(span(sinks, 0, 0.3))
		for i, gate in gates do -- two in front, two at the back. Each hangs on its pillar
			local front, left = i <= 2, i % 2 == 1
			local place = inside * A(0, if front then 0 else math.pi, 0) * CF(if left then 2.58 * size else -2.58 * size, 0.42 * size, -2.95 * size)
			Fx.set(gate, if left then place else place * A(0, math.pi, 0), V(math.min(1.34, opens) * size, size, size), seen)
		end
		local swing = if calm or t < 0 then 0 else 0.16 * math.sin((t - RISE) * 4.2) * math.exp(-math.max(0, t - RISE) * 0.55)
		Fx.set(lamp, inside, up, seen)
		local each = wide / stages
		local turn = math.asin(math.clamp(each / size / ARM, 0, 0.98))
		for i, pair in arms do
			local middle = at * CF(0, base + CABIN * size + (i - 0.5) * each, 0) * A(0, 0, sway * 0.6)
			Fx.set(pair[1], middle * A(0, 0, turn), up, seen)
			Fx.set(pair[2], middle * A(0, 0, -turn), up, seen)
		end
		Fx.set(cable, at * CF(0, base + CABIN * size + wide / 2, 0.3), V(size, math.max(0.05, wide / 10), size), if wide < 1.5 then 1 else seen)

		-- What it does to the room
		Fx.beat(cast, t, 0, "hit", function()
			heard("GuBurst", foot, 1, 130)
			heard("GuMusic", foot, 0.5, 60)
			if not calm then
				for side = 0, 7 do
					local edge = at * A(0, side * math.pi / 4, 0) * CF(0, 0.3, -4.8 * size)
					Shock.burst(cast, edge * A(0.75, 0, 0), tint, 1.5, 2.1)
				end
			end
		end)
		Shock.stand(plates, t, ends + 0.3, calm)
		dust(keys(t, { 0, 3.5, 0.15, 6.5, 0.6, 9.5, 1.3, 11.5 }) * size, keys(t, { 0, 0.4, 0.15, 1.5, 0.7, 1.2, 1.4, 0.7 }), if t < 0 or calm then 1 else 0.1 + 0.9 * soft(span(t, 0.45, 1.35)), t * 0.12)
		if sparks then
			sparks.Enabled = not calm and t > 0.1 and t < RISE and level > 9;
			(sparks.Parent :: Attachment).WorldCFrame = at * CF(0, level - 3, 0)
		end
		if t > 0 and t < 0.5 and lag == 0 then
			Fx.push(5 * (1 - span(t, 0, 0.45)), 0)
		end
		Fx.beat(cast, t, RISE, "stop", function()
			heard("GuStop", (at * CF(0, high, 0)).Position, 1, 100)
			if not calm then
				for side = -1, 1, 2 do
					Fx.throw(Fx.spot(cast, at * CF(side * 4.9 * size, high + 0.4, 0)), "SlideOh", 1, { LightInfluence = 0.1, Lifetime = N(0.45), ZOffset = 2, Transparency = Fx.fade(0, 0.7), Size = Fx.swell(0.6, 3, 2.6) })
				end
				Shock.burst(cast, at * CF(0, high - 2, 0), tint, 2, 1.1)
			end
		end)
		if one.shake then
			Fx.beat(cast, t, one.shake, "creak", function()
				heard("GuBump", foot, 0.9, 90)
			end)
		end

		-- The lamp, and the pattern of the gate on the floor and under the ceiling
		local glow = if t < 0 then 0 elseif calm then soft(span(t, 0.3, 1)) else keys(t, { 0.25, 0, 0.3, 1, 0.38, 0.35, 0.5, 1 })
		glow *= 1 - soft(span(sinks, 0, lasts * 0.7))
		light.Brightness, light.Enabled = 2.2 * glow * Fx.dim(), glow > 0.02
		cast.anchor.CFrame = inside * CF(0, 5.6 * size, 0) -- the light hangs on it
		local pattern = soft(span(t, RISE - 0.1, RISE + 0.35)) * (1 - soft(span(sinks, 0, lasts * 0.5))) * (0.35 + 0.65 * Fx.dim())
		floorLight.part.CFrame = at * CF(swing * 5, 0.07, 0) * A(0, swing * 0.5, 0)
		floorLight.decal.Transparency = 1 - 0.85 * pattern
		if roofLight and ceiling then
			roofLight.part.CFrame = CF(ceiling - UP * 0.1) * at.Rotation * CF(-swing * 9, 0, 0) * A(0, -swing * 0.5, 0)
			roofLight.decal.Transparency = 1 - 0.5 * pattern
		end

		-- The floor it is on, for whoever rides
		if write then
			local word = if t < RISE then tostring(1 + math.floor(level / 4)) elseif t < RISE + 0.5 then tostring(1 + math.floor(high / 4)) .. "!" else "^"
			write(top * CF(0, 2.2, -4.4 * size), if word == "^" then "" else word, if t < 0.05 then 1 else soft(span(t, RISE + 0.35, RISE + 0.5)))
		end

		-- Down again
		if sinks > 0 then
			Fx.beat(cast, sinks, 0, "sinks", function()
				heard(if quick then "GuBurst" else "GuDown", foot, 0.85, 90)
			end)
			Fx.beat(cast, sinks, lasts, "down", function()
				heard("GuTile", foot, 0.9, 80)
				if not calm then
					for side = 0, 3 do
						Shock.burst(cast, at * A(0, side * math.pi / 2, 0) * CF(0, 0.2, -4.6 * size) * A(0.5, 0, 0), tint, if quick then 2.4 else 0.9, if quick then 2.4 else 1.2)
					end
				end
			end)
		end
	end)
	cast.seed = seed
	tint = Shock.floor(foot, 6)

	button, frame = bring(cast, "GearLiftButton", V(2.2, 0.8, 2.2), BRASS), bring(cast, "GearLiftFrame", V(9.3, 0.1, 8.8), YELLOW)
	deck, arrow = bring(cast, "GearLiftDeck", V(9, 1, 8), INK), bring(cast, "GearLiftArrow", V(0.8, 0.9, 0.1), WARM)
	cabin, lamp, cable = bring(cast, "GearLiftCabin", V(6.6, 7.7, 6), IVORY), bring(cast, "GearLiftLamp", V(1, 1, 1), WARM), bring(cast, "GearLiftCable", V(0.8, 10, 0.3), INK)
	for _, shines in { arrow, lamp } do
		Shock.plain(shines, GLOW, Enum.Material.Neon)
	end
	for i = 1, 4 do
		gates[i] = bring(cast, "GearLiftGate", V(1.9, 5.5, 0.2), BRASS)
	end
	for i = 1, stages do
		arms[i] = { bring(cast, "GearLiftArmA", V(7.9, 1, 5.2), IVORY), bring(cast, "GearLiftArmB", V(7.9, 1, 4.1), IVORY) }
	end
	for _, model in { deck, cabin } do
		for _, piece in model.pieces do
			piece.part.CastShadow = true
		end
	end
	local n = 0
	for x = 1, -1, -1 do -- the ones at the right edge go first
		for z = -1, 1 do
			n += 1
			local part = Fx.part(cast, "Tile", TILE * V(size, 1, size) - V(0.08, 0, 0.08), ground.color, ground.material)
			part.Transparency, part.CastShadow = 1, true
			for _, picture in ground.pictures do
				local copy = picture:Clone()
				copy.Transparency, copy.Parent = 1, part
			end
			table.insert(tiles, { part = part, x = x * 2.95, z = z * 2.62, n = n })
		end
	end
	plates = {}
	for i = 1, if calm then 0 else 9 do -- broken pieces at its foot, low, so that they do not fence in the cabin, and none in front of the gates
		local turn = math.rad(({ 32, 52, 90, 118, 148, 212, 238, 270, 322 })[i] + 8 * (roll(seed, i + 90) - 0.5))
		local way = at:VectorToWorldSpace(V(math.sin(turn), 0, -math.cos(turn)))
		plates[i] = Shock.plate(cast, foot + way * (6 + 0.7 * roll(seed, i + 100)) * size, way, (0.42 + 0.42 * roll(seed, i + 110)) * size, 0.02 + 0.06 * roll(seed, i + 120), i, tint)
	end
	dust = Shock.dust(cast, foot, tint, true)
	light = Fx.light(cast, WARM, 30)
	sparks = Fx.emitter(Fx.spot(cast, at), "HugeEmber", { Color = SPARK, LightEmission = 0.7, LightInfluence = 0, Rate = Fx.few(46), Speed = N(9, 22), SpreadAngle = Vector2.new(180, 180), Acceleration = UP * -60, Lifetime = N(0.35, 0.7), Size = Fx.swell(0.35, 0.28, 0.05, 0.2) })
	local function pattern(size_: number, face: Enum.NormalId)
		local part = Fx.part(cast, "Light", V(size_, 0.05, size_), WHITE)
		part.Transparency = 1
		local decal = Fx.picture(part, "LiftLight", face)
		return { part = part, decal = decal }
	end
	floorLight = pattern(44 * size, Enum.NormalId.Top)
	local hit = Fx.ray(foot + UP * (high + 1), UP * 24)
	if hit and hit.Normal.Y < -0.7 then
		ceiling = V(foot.X, hit.Position.Y, foot.Z)
		roofLight = pattern(58 * size, Enum.NormalId.Bottom)
	end
	if lag == 0 then
		write = counter(cast)
	end
	one = { cast = cast, at = at, begins = begins, part = nil, down = nil, shake = nil }
	lifts[name] = one
	table.insert(cast.undo, function()
		if lifts[name] == one then
			lifts[name] = nil
		end
	end)
	return one
end

-- The marks in the world. The word that it was called comes at the same time, but only the mark has all of its sizes.
function GearFxLift.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for name, one in lifts do
		local part = one.part
		if part and not part.Parent and not one.down then
			one.part = nil
			task.delay(0.4, function() -- the word that it goes down may come a moment after the part is gone
				if lifts[name] == one and not one.down then
					Fx.stop(name)
				end
			end)
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		local till, high = part:GetAttribute("Until") :: number?, part:GetAttribute("High") :: number?
		if part.Name == "Lift" and till and high and not finished[part :: BasePart] then
			local at = (part :: BasePart).CFrame
			local one = lifts[key(at.Position)]
			if one then
				one.part = part :: BasePart
			elseif till > clock and not Fx.far(at.Position) then
				one = start(key(at.Position), at, part:GetAttribute("Begins") or clock, till, high, part:GetAttribute("Size") or 1)
				one.part = part :: BasePart
			end
		end
	end
end

function GearFxLift.Cast(_: any)
	GearFxLift.Watch(workspace:GetServerTimeNow())
end

function GearFxLift.Shake(event: any)
	local one = lifts[key(event.at)]
	if one then
		one.shake = event.when - one.begins
	end
end

function GearFxLift.Down(event: any)
	local one = lifts[key(event.at)]
	if one and not one.down then
		one.down = { at = event.when - one.begins, quick = event.quick == true }
		one.cast.ends = event.when - one.begins + SINK + GONE
		if one.part then
			finished[one.part] = true
		end
	end
end

-- It turned round before it came.
function GearFxLift.Off(event: any)
	Fx.stop(key(event.at))
end

return GearFxLift
