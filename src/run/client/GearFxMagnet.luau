--!strict
-- The company magnet, see vfx/GearMagnet/BRIEF.md. Somebody holds up a horseshoe that is as large as they are. Iron filings stand up on the
-- floor and grow out of its poles as great bristly arches, everything loose trembles, and then it comes. Cutlery from nowhere sticks to
-- the poles. At the end somebody switches it off, and everything falls. Only looks: the server moves loot, robots and colleagues.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Rules = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("GearRules"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxMagnet = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local DARK, LAMP = Color3.fromHex("26252C"), Color3.fromHex("FFB27A")
local OFF, AWAY, TING = 1.9, 2.35, 2.75 -- seconds after the pull: switched off, put away, and the teaspoon
local POLE = V(2.53, 5.56, 0) -- of the magnet as it was built
local REACH = 10.2 -- an arch comes to the floor this far under its pole
local HIPS = 3
local span, soft, over, keys, roll = Fx.span, Fx.soft, Fx.over, Fx.keys, Fx.roll

GearFxMagnet.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

local LIFTS = { -- braced, with something far too heavy overhead
	Root = CF(0, -0.28, 0), Waist = A(0.06, 0, 0), Neck = A(0.12, 0, 0), LeftShoulder = A(3.0, 0, 0.16), RightShoulder = A(3.0, 0, -0.16), LeftElbow = A(0.12, 0, 0), RightElbow = A(0.12, 0, 0),
	LeftHip = A(0.12, 0, -0.5), RightHip = A(0.12, 0, 0.5), LeftKnee = A(-0.28, 0, 0.1), RightKnee = A(-0.28, 0, -0.1), LeftAnkle = A(0.12, 0, 0.3), RightAnkle = A(0.12, 0, -0.3),
} :: Poses.Pose
local DUCKS = { Waist = A(-0.35, 0, 0.1), Neck = A(-0.45, 0, 0.16), LeftShoulder = A(0.4, 0, -0.5), RightShoulder = A(2.5, 0, 0.2), RightElbow = A(1.5, 0, 0), LeftElbow = A(0.4, 0, 0) } :: Poses.Pose -- a hand on the helmet

-- Lines of the field above the poles, one inside the other, and the ones that come down to the floor
local LOBES = { { size = 1, turn = 0.1 }, { size = 0.8, turn = -0.1 }, { size = 0.62, turn = 0.06 }, { size = 0.46, turn = -0.14 }, { size = 0.3, turn = 0 } }
local ARCHES = { { size = 1, turn = 0 }, { size = 0.62, turn = 0.16 }, { size = 0.88, turn = 0.72 }, { size = 0.88, turn = -0.72 }, { size = 0.56, turn = -1.2 } }

local pulls: { [number]: any } = {}

-- Both hands under the bow, in the first person.
local function grips(when: number, begins: number)
	Hands.Sign = function()
		local t = workspace:GetServerTimeNow() - when
		if t < begins or t > AWAY + 0.25 then
			return nil
		end
		local p = if t < 0 then t / -begins else t
		local up = soft(span(p, -0.98, -0.8)) * (1 - soft(span(p, AWAY, AWAY + 0.25)))
		local calm = Fx.calm()
		local shakes = if calm or t > OFF then 0 else 0.02 * span(p, -0.7, 0)
		local y = -2.6 + 2.28 * up + shakes * math.sin(t * 67) - (if t > OFF and t < OFF + 0.2 then 0.1 * math.sin((t - OFF) / 0.2 * math.pi) else 0)
		local x = shakes * math.sin(t * 59)
		return { V(0.68 + x, y, -2.4), V(-0.3, 1, -0.5), V(-1, -0.3, 0.1) }, { V(-0.68 + x, y, -2.4), V(0.3, 1, -0.5), V(1, -0.3, 0.1) }
	end
end

local function rootOf(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- What lies about here and will soon come. It shakes on this screen only.
type Loose = { part: BasePart, at: CFrame }
local function loose(at: Vector3, radius: number): { Loose }
	local list = {}
	local map = workspace:FindFirstChild("ContractMap")
	for _, part in if map then map:GetChildren() else {} do
		if #list < 20 and part:IsA("BasePart") and part:GetAttribute("Item") and ((part.Position - at) * FLAT).Magnitude < radius then
			table.insert(list, { part = part, at = part.CFrame })
		end
	end
	return list
end
local function still(list: { Loose })
	for _, one in list do
		if one.part.Parent then
			one.part.CFrame = one.at
		end
	end
	table.clear(list)
end

type Comb = { model: Fx.Model, turn: number, far: number, size: Vector3, late: number }
-- Furrows of filings on the floor, in rings, each bent round whoever stands in the middle.
local function furrows(cast: Fx.Cast): { Comb }
	local list = {}
	for ring, row in { { 4, 4.6, 0.62 }, { 6, 8.2, 0.86 }, { 8, 12.2, 1.05 } } do
		local count = Fx.few(row[1])
		for i = 1, count do
			local seed = ring * 20 + i
			table.insert(list, {
				model = Shock.bring(cast, "GearMagnetFurrow", V(7, 0.8, 1), DARK),
				turn = (i + 0.3 * (roll(cast.seed, seed) - 0.5) + ring * 0.5) / count * 6.283, far = row[2] * (0.94 + 0.12 * roll(cast.seed, seed + 7)),
				size = V(row[3], 0.85 + 0.5 * roll(cast.seed, seed + 13), 1) * (0.85 + 0.25 * roll(cast.seed, seed + 17)), late = (ring - 1) * 0.16 + 0.08 * roll(cast.seed, seed + 19),
			})
		end
	end
	return list
end

-- Cutlery out of nowhere. It comes along a curve, hits a pole and stays there until the magnet is switched off.
type Thing = { model: Fx.Model, tail: Fx.Model, from: Vector3, side: number, starts: number, sticks: number, right: boolean, at: CFrame, fell: Vector3?, turn: number, size: number }
local KINDS = { "Fork", "Spoon", "Can", "Pan", "Fork", "Can", "Spoon", "Fork", "Can" }
local function things(cast: Fx.Cast, count: number): { Thing }
	local list = {}
	for i = 1, count do
		local a, b, c, d = roll(cast.seed, i + 100), roll(cast.seed, i + 120), roll(cast.seed, i + 140), roll(cast.seed, i + 160)
		local turn = (i + a * 0.7) / count * 6.283
		local starts = 0.05 + 0.75 * (i - 1) / count
		table.insert(list, {
			model = Shock.bring(cast, `GearMagnet{KINDS[(i - 1) % #KINDS + 1]}`, V(0.5, 1.5, 0.3), Color3.fromHex("C4C6CA")), tail = Shock.bring(cast, "GearMagnetTail", V(0.6, 0.6, 3.6), DARK),
			from = V(math.sin(turn), 0, math.cos(turn)) * (13 + 8 * b) + UP * (0.4 + 3 * c), side = (if d > 0.5 then 1 else -1) * (3 + 3 * a), starts = starts, sticks = starts + 0.34 + 0.16 * b,
			right = math.sin(turn) > 0, at = CF(V(0.5 - c, 0.1 + 0.7 * d, 0.9 * (b - 0.5)) * 1.3) * A(a * 6, b * 6, c * 6), fell = nil, turn = a * 6.28, size = 1.15 + 0.25 * d,
		})
	end
	return list
end

-- The trail behind loot that the server moves, along the same way: see Rules.pulled.
type Trail = { tail: Fx.Model, row: any }
local function trails(cast: Fx.Cast, rows: { any }): { Trail }
	local list = {}
	for i, row in rows do
		if i <= Fx.few(16) then
			table.insert(list, { tail = Shock.bring(cast, "GearMagnetTail", V(0.6, 0.6, 3.6), DARK), row = row })
		end
	end
	return list
end

function GearFxMagnet.Cast(event: any)
	local player = Players:GetPlayerByUserId(event.by)
	local body = player and rootOf(player)
	if not player or not body or Fx.far(body.Position) then
		return
	end
	pulls[event.by] = nil
	local calm, heard = Fx.calm(), GearFxMagnet.Sound
	local mine = player == Players.LocalPlayer
	local begins = (event.from or event.when - 1) - event.when
	local yaw = CFrame.lookAlong(Vector3.zero, body.CFrame.LookVector * FLAT).Rotation
	local magnet: Fx.Model
	local tufts: { Fx.Model }, lobes: { { model: Fx.Model, right: boolean, size: number, turn: number, late: number } } = {}, {}
	local arches: { { model: Fx.Model, right: boolean, size: number, turn: number, late: number } } = {}
	local combs: { Comb }, items: { Thing }, flies: { Trail }? = {}, {}, nil
	local shakes: { Loose } = {}
	local spoon: Fx.Model
	local plate: BasePart, field: Decal
	local lamp: PointLight
	local shell: BasePart, rush: ParticleEmitter?
	local dust: ((number, number, number, number) -> ())?
	local built, floorAt, asked, flat = false, 0, -9, true
	local scale, share, nods = 1, 0, 0
	local cast: Fx.Cast
	cast = Fx.start(`Magnet {event.by}`, event.when, 3.5, function(t)
		local root = rootOf(player)
		if not root then
			return
		end
		local own = Fx.own(player)
		if not built then
			built = true
			local foot = Fx.ray(root.Position, UP * -12)
			floorAt = if foot then foot.Position.Y else root.Position.Y - HIPS
			local top = Fx.ray(root.Position, UP * 40)
			scale = math.clamp(((if top then top.Position.Y - floorAt else 40) - 6.4) / 11.6, 0.42, 1)
			local low, high = math.huge, -math.huge -- the picture on the floor only where the floor is flat
			for i = 0, 7 do
				local turn = i * 0.785
				local hit = Fx.ray(V(root.Position.X, floorAt + 2, root.Position.Z) + V(math.sin(turn), 0, math.cos(turn)) * 7, UP * -6)
				low, high = math.min(low, if hit then hit.Position.Y else -99), math.max(high, if hit then hit.Position.Y else low)
			end
			flat = high - low < 0.5
			magnet = Shock.bring(cast, "GearMagnet", V(6, 5.6, 1.4), Color3.fromHex("D2241A"))
			for i = 1, 2 do
				tufts[i] = Shock.bring(cast, "GearMagnetTuft", V(2.6, 1.6, 2.6), DARK)
			end
			for i = 1, if calm then 2 else Fx.few(#LOBES) do
				for _, right in { true, false } do
					table.insert(lobes, { model = Shock.bring(cast, "GearMagnetLobe", V(1, 1, 1), DARK), right = right, size = LOBES[i].size, turn = LOBES[i].turn, late = 0.045 * (i - 1) })
				end
			end
			for i = 1, if calm then 1 else Fx.few(#ARCHES) do
				for _, right in { true, false } do
					table.insert(arches, { model = Shock.bring(cast, "GearMagnetArch", V(1, 1, 1), DARK), right = right, size = ARCHES[i].size, turn = ARCHES[i].turn * (if right then 1 else -1), late = 0.04 * (i - 1) })
				end
			end
			combs = furrows(cast)
			items = things(cast, if calm then 4 else Fx.few(11))
			spoon = Shock.bring(cast, "GearMagnetSpoon", V(0.6, 2.3, 0.2), Color3.fromHex("C4C6CA"))
			plate = Fx.part(cast, "Field", V(33, 0.05, 33), Color3.new(1, 1, 1))
			plate.Transparency, field = 1, Fx.picture(plate, "MagnetField", Enum.NormalId.Top)
			shell = Fx.part(cast, "Shell", V(28, 20, 28), DARK)
			shell.Transparency = 1
			if not calm then -- loose filings race inwards with every pull
				rush = Fx.emitter(shell, "Spark", {
					Color = ColorSequence.new(Color3.fromHex("FFC8A0"), Color3.fromHex("8A3A24")), Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
					Orientation = Enum.ParticleOrientation.VelocityParallel, Speed = N(26, 44), Lifetime = N(0.2, 0.32), Size = Fx.swell(0.4, 1.7, 0.4, 0.3), Rotation = N(90), Transparency = Fx.fade(0.1, 0.7), LightInfluence = 0.2,
				})
			end
			lamp = Fx.light(cast, LAMP, 24)
			lamp.Parent = Fx.spot(cast, root.CFrame)
			dust = if calm then nil else Shock.dust(cast, V(root.Position.X, floorAt, root.Position.Z), Shock.floor(root.Position, 8), true)
			shakes = if calm then {} else loose(root.Position, event.radius or 45)
		end
		if t - asked > 0.15 then
			asked = t
			local foot = Fx.ray(root.Position, UP * -12)
			floorAt = if foot then foot.Position.Y else floorAt
		end
		if not flies and pulls[event.by] then
			flies = trails(cast, pulls[event.by].loot or {})
		end

		-- The magnet itself: it pops out of the pocket far too large, hums, jerks at every clank, and goes back small
		local p = if begins < 0 then t / -begins else t -- -1 to 0
		local size = if t < 0 then keys(p, { -1, 0.02, -0.86, 1.22, -0.78, 0.94, -0.72, 1 }) else keys(t, { 0, 1, 0.05, 1.12, 0.16, 1, AWAY - 0.1, 1, AWAY, 1.15, AWAY + 0.1, 0.01 })
		local hums = if t < 0 then span(p, -0.7, 0) ^ 2 else 1 - span(t, OFF - 0.1, OFF)
		local trembles = if calm then 0 else 0.07 * hums
		local jolt = 0
		for _, one in items do
			if t > one.sticks and t < one.sticks + 0.14 and not calm then
				jolt += (if one.right then 1 else -1) * 0.07 * (1 - (t - one.sticks) / 0.14)
			end
		end
		local shake = CF(math.sin(t * 61) * trembles, math.sin(t * 73 + 1) * trembles, math.sin(t * 67 + 2) * trembles) * A(0, 0, jolt + math.sin(t * 47) * trembles * 0.3)
		local camera = workspace.CurrentCamera
		local hold: CFrame, much: number = CFrame.identity, scale
		if own and camera then -- held up before the own eyes, the poles ahead
			hold, much = camera.CFrame * CF(0, -2 + 1.75 * soft(span(p, -0.98, -0.8)), -3.15) * shake * A(-0.6, 0, 0), 0.34
		else
			hold = CF(root.Position + UP * 2.45) * yaw * shake
		end
		if size > 0.03 and t < AWAY + 0.12 then
			Fx.set(magnet, hold, Vector3.one * much * size, 0)
		else
			Fx.hide(magnet)
		end
		share = if t < 0 then soft(span(p, -1, -0.85)) else 1 - soft(span(t, AWAY - 0.05, AWAY + 0.2))
		nods = keys(t, { TING, 0, TING + 0.05, 1, TING + 0.3, 0.8, TING + 0.6, 0 })

		local falls = span(t, OFF, OFF + 0.3) -- switched off
		local gone = span(t, OFF + 0.35, OFF + 0.7)
		local pulse = 0 -- three pulls at the rope
		if t >= 0 and t < OFF and not calm then
			pulse = math.max(0, math.sin((t % 0.62) / 0.62 * math.pi)) ^ 3
		end
		local function pole(right: boolean): CFrame
			return hold * CF(V(if right then POLE.X else -POLE.X, POLE.Y, 0) * much * size) * (if right then CFrame.identity else A(0, math.pi, 0))
		end
		local grown = function(late: number): number
			return if t < 0 then over(span(p, -0.62 + late, -0.3 + late), 1.6) else 1
		end
		for i, tuft in tufts do
			local u = grown(-0.12)
			if u <= 0.01 or falls >= 1 then
				Fx.hide(tuft)
			else
				Fx.set(tuft, pole(i == 1) * CF(0, -0.04, 0) * A(0, t * 2, 0), V(1, 1.1 + 0.4 * pulse, 1) * (u * (1 - falls) * much * (0.8 + 0.05 * math.sin(t * 40))), 0)
			end
		end
		for _, one in lobes do
			local u = grown(one.late + 0.05)
			if u <= 0.01 or gone >= 1 then
				Fx.hide(one.model)
			elseif own then
				Fx.set(one.model, pole(one.right) * A(0, one.turn, 0), V(1.15 - 0.15 * pulse, 1 + 0.12 * pulse, 1) * (one.size * u * much * (1 - falls) * 1.25), if falls >= 1 then 1 else 0)
			else
				local sways = one.turn + 0.05 * math.sin(t * 7 + one.size * 9)
				local drop = falls ^ 2 * (POLE.Y * much + 2.6)
				Fx.set(one.model, CF(UP * -drop) * pole(one.right) * A(0, sways, 0), V(1 + 0.05 * pulse, 1 - 0.9 * falls - 0.10 * pulse, 1 - gone) * (one.size * u * much), 0)
			end
		end
		for _, one in arches do
			local u = grown(one.late + 0.14)
			if own or u <= 0.01 or gone >= 1 then
				Fx.hide(one.model)
			else
				local from = pole(one.right)
				local tall = (from.Position.Y - floorAt) / REACH
				local drop = falls ^ 2 * (from.Position.Y - floorAt) * 0.96
				Fx.set(one.model, CF(UP * -drop) * from * A(0, one.turn + 0.04 * math.sin(t * 6 + one.turn * 5), 0), V((0.45 + 0.55 * u) * one.size * (1 - 0.12 * pulse) * (0.6 + 0.4 * much), u * tall * (1 - 0.95 * falls), (1 - gone) * (0.8 + 0.2 * u)), 0)
			end
		end

		-- The floor
		local base = V(root.Position.X, floorAt, root.Position.Z)
		for _, one in combs do
			local u = if t < 0 then over(span(p, -0.72 + one.late, -0.5 + one.late), 2) else 1 - falls * 0.92
			if u <= 0.01 or gone >= 1 then
				Fx.hide(one.model)
			else
				local inwards = if t < 0 then 0 else 0.9 * keys((t + one.far * 0.02) % 0.62, { 0, 0, 0.1, 1, 0.62, 0 }) * (1 - falls) -- they jump towards it, ring after ring
				local lean = 0.10 * math.sin(t * 31 + one.turn * 7) * hums
				local stands = CF(base) * yaw * A(0, one.turn, 0) * CF(0, 0, one.far - inwards) * A(lean, 0, 0)
				Fx.set(one.model, stands, V(one.size.X, one.size.Y * u * (1 + 0.35 * pulse), one.size.Z * (1 - gone)), 0)
			end
		end
		plate.CFrame = CF(base + UP * 0.04) * yaw * A(0, math.pi, 0)
		field.Transparency = if not flat then 1 elseif t < 0 then 1 - 0.95 * soft(span(p, -0.66, -0.2)) else 0.05 + 0.95 * soft(span(t, OFF + 0.2, OFF + 0.9))
		if dust then
			local u = span(t, 0, 0.55) -- the air goes the same way as everything else
			dust((1 - u) ^ 0.8 * 15 + 2, 0.5 + 0.35 * u, if t < 0 then 1 else 0.25 + 0.75 * u, t)
		end

		-- Loot trembles before it flies
		if t < 0 then
			for i, one in shakes do
				if one.part.Parent then
					local w = span(p, -0.7, 0) ^ 1.5
					one.part.CFrame = one.at * CF(0, 0.06 * w * math.abs(math.sin(t * 37 + i)), 0) * A(0.10 * w * math.sin(t * 58 + i), 0.05 * w * math.sin(t * 41 + i * 2), 0.10 * w * math.sin(t * 63 + i * 3))
				end
			end
		elseif #shakes > 0 then
			still(shakes)
		end
		local clock = workspace:GetServerTimeNow()
		for _, one in flies or {} do
			local row = one.row
			local u = (clock - row.at) / (row.ends - row.at)
			if u <= 0.02 or u >= 1 then
				Fx.hide(one.tail)
			else
				local here, before = Rules.pulled(row.from, row.to, row.side, row.high, u), Rules.pulled(row.from, row.to, row.side, row.high, math.max(0, u - 0.05))
				local way = here - before
				if way.Magnitude > 0.05 then
					Fx.set(one.tail, CFrame.lookAlong(here + UP * 0.6, way.Unit), V(1.5, 1.5, 0.5 + math.min(1.3, way.Magnitude * 0.6)), 0)
				end
			end
		end

		-- Cutlery
		for i, one in items do
			local there = pole(one.right) * CF(one.at.Position * much) * one.at.Rotation
			local big = one.size * (if own then 0.42 else 1)
			if t < one.starts or t > OFF + 1.3 then
				Fx.hide(one.model)
				Fx.hide(one.tail)
			elseif t < one.sticks then
				local u = span(t, one.starts, one.sticks)
				local from = base + yaw * one.from
				local function spot(v: number): Vector3
					local w = v ^ 1.6
					local line = there.Position - from
					return from + line * w + UP:Cross(if (line * FLAT).Magnitude > 0.1 then (line * FLAT).Unit else Vector3.xAxis) * one.side * math.sin(w * math.pi) + UP * 2.4 * math.sin(w * math.pi)
				end
				local here = spot(u)
				local way = here - spot(math.max(0, u - 0.06))
				local grows = math.min(1, u * 5)
				Fx.set(one.model, CF(here) * A(t * 17 + i, t * 11, t * 13), Vector3.one * (big * grows * (if own then 1 + 1.2 * (1 - u) else 1)), 0)
				if way.Magnitude > 0.02 then
					Fx.set(one.tail, CFrame.lookAlong(here, way.Unit), V(1.1, 1.1, 0.5 + math.min(1.4, way.Magnitude * 0.5)) * grows * (if own then 0.7 else 1), 0)
				end
			elseif t < OFF then
				Fx.hide(one.tail)
				Fx.beat(cast, t, one.sticks, `clank {i}`, function()
					heard("MgClank", there.Position, 0.5 + 0.2 * one.size, 60)
					if not calm and not own then
						Fx.throw(Fx.spot(cast, CF(there.Position)), "HugeStar", 2, { Color = Color3.fromHex("FFD9A0"), EmissionDirection = Enum.NormalId.Top, Speed = N(8, 16), SpreadAngle = Vector2.new(180, 180), Drag = 3, Lifetime = N(0.16, 0.28), Size = Fx.swell(0.3, 0.9, 0.1, 0.3) })
					end
				end)
				local rings = math.sin((t - one.sticks) * 90) * 0.3 * (1 - span(t, one.sticks, one.sticks + 0.22))
				Fx.set(one.model, there * A(rings, 0, rings * 0.6), Vector3.one * big, 0)
				one.fell = there.Position
			else -- and down it goes, with one hop
				Fx.hide(one.tail)
				local s, from = t - OFF, one.fell or there.Position
				local high = math.max(0.1, from.Y - floorAt - 0.25)
				local lands = math.sqrt(2 * high / 70)
				local after = s - lands
				local y = if after < 0 then from.Y - 35 * s * s else floorAt + 0.25 + math.max(0, 7 * after - 35 * after * after)
				local out = V(math.cos(one.turn), 0, math.sin(one.turn)) * (math.min(s, lands + 0.24) * 6)
				Fx.beat(cast, t, OFF + lands, `drop {i}`, function()
					if i % 3 == 1 then
						heard("MgDrop", from, 0.45, 50)
					end
				end)
				local clears = span(t, OFF + 0.95, OFF + 1.25)
				Fx.set(one.model, CF(V(from.X, y, from.Z) + out) * one.at.Rotation * A(math.min(s, lands + 0.24) * 14, 0, math.min(s, lands + 0.24) * 9), Vector3.one * big * (1 - clears), if clears >= 1 then 1 else 0)
			end
		end

		-- One teaspoon has all the time in the world
		local head = if own and camera then camera.CFrame.Position + UP * 0.9 else root.Position + UP * 3.0
		local starts = head + yaw * V(-17, -2.4, -9)
		if t > 0.5 and t < TING then
			local u = span(t, 0.5, TING)
			Fx.set(spoon, CF(starts:Lerp(head, u) + UP * (1.4 * math.sin(u * math.pi) + 0.25 * math.sin(t * 5))) * A(0, t * 2.2, 1.35 + 0.3 * math.sin(t * 4)), Vector3.one * (if own then 0.5 else 1.3) * math.min(1, u * 6), 0)
		elseif t >= TING and t < TING + 0.6 then
			local s = t - TING
			Fx.set(spoon, CF(head + yaw * V(5, 0, 2) * s + UP * (9 * s - 32 * s * s)) * A(0, s * 9, 1.3 + s * 16), Vector3.one * (if own then 0.5 else 1.3), 0)
		else
			Fx.hide(spoon)
		end

		shell.CFrame = CF(base + UP * 8)
		for i = 0, 3 do
			Fx.beat(cast, t, i * 0.62, `rush {i}`, function()
				if rush and t < OFF then
					rush:Emit(Fx.few(if own then 14 else 34))
				end
			end)
		end
		lamp.Brightness = (if t < 0 then 2 * span(p, -0.75, 0) else 2 + 1.5 * pulse * (if Fx.flashes() then 1 else 0)) * (1 - falls) * (if own then 0.3 else 1)
		lamp.Enabled = lamp.Brightness > 0.02
		;(lamp.Parent :: Attachment).WorldPosition = hold * (V(0, 2.2, -5) * much) -- in front of it, or its face would be black
		Fx.beat(cast, p, -0.95, "pops", function()
			heard("MgPop", root.Position, 0.6, 50)
		end)
		Fx.beat(cast, p, -0.72, "hums", function()
			heard("MgHum", root.Position, 0.8, 80)
		end)
		Fx.beat(cast, t, 0, "pulls", function()
			heard("MgPull", root.Position, 0.9, 110)
			if mine then
				Fx.ink(cast, hold.Position)
			end
		end)
		Fx.beat(cast, t, OFF, "off", function()
			heard("MgOff", root.Position, 0.8, 80)
		end)
		Fx.beat(cast, t, TING, "ting", function()
			heard("MgTing", head, 0.7, 50)
		end)
		if mine then
			Fx.push(if calm then 0 else keys(t, { -0.7, 0, -0.05, 4, 0, 6, 0.1, -6, 0.6, -3, OFF, -2, OFF + 0.1, 3, OFF + 0.4, 0 }), 0)
		end
	end)
	if mine then
		grips(event.when, begins)
	end
	local link = RunService.Stepped:Connect(function()
		local character = player.Character
		if character and character.Parent and not Fx.own(player) then
			if share > 0.02 then
				Poses.apply(character, LIFTS, share)
			elseif nods > 0.02 then
				Poses.apply(character, DUCKS, nods)
			end
		end
	end)
	table.insert(cast.undo, function()
		link:Disconnect()
		if mine then
			Hands.Sign = nil
		end
		still(shakes)
		pulls[event.by] = nil
	end)
end

function GearFxMagnet.Pull(event: any)
	pulls[event.by] = event
end

-- Dragged along on the heels, leaning back against it, with a bow wave of dust. What is made of iron through and through comes all the way.
function GearFxMagnet.Drag(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or not event.way or Fx.far(event.at) then
		return
	end
	local way, takes = event.way :: Vector3, event.takes or 1.1
	local axis, calm, tall = UP:Cross(way).Unit, Fx.calm(), root.Size.Y
	local tint = Shock.floor(root.Position - UP * tall * 0.4, 2):Lerp(Color3.new(1, 1, 1), 0.45)
	local turns = (if roll(event.at.X, 3) > 0.5 then 1 else -1) * 0.35
	local cast: Fx.Cast
	cast = Fx.start(`Dragged {Fx.id(body)}`, workspace:GetServerTimeNow(), takes + 0.6, function(t)
		if not body.Parent then
			Fx.stop(cast.name)
			return
		end
		local lean = keys(t, { 0, 0, 0.1, if calm then 0.2 else 0.72, takes - 0.12, if calm then 0.2 else 0.6, takes + 0.06, -0.3, takes + 0.4, 0 })
		local rattle = if calm then 0 else 0.05 * math.sin(t * 55) * (1 - span(t, takes - 0.1, takes))
		Fx.Tugs[body] = CFrame.fromAxisAngle(axis, -lean + rattle) * A(0, turns * math.sin(t * 5) * (1 - span(t, takes - 0.2, takes)), 0)
		for i = 0, if calm then 1 else 7 do
			local at = 0.08 + i * (takes - 0.15) / 7
			Fx.beat(cast, t, at, `plough {i}`, function()
				local feet = Fx.spot(cast, CFrame.lookAlong(root.Position - UP * tall * 0.46 + way * tall * 0.2, (way + UP * 0.5).Unit))
				Fx.throw(feet, if i % 2 == 0 then "HugeDust" else "HugeDustB", 2, { Color = tint, EmissionDirection = Enum.NormalId.Front, Speed = N(5, 15), SpreadAngle = Vector2.new(60, 22), Drag = 3, Lifetime = N(0.5, 1), Size = Fx.swell(0.8, 2.6, 3.2, 0.3) })
				if i % 3 == 0 then
					GearFxMagnet.Sound("MgDrag", root.Position, 0.5, 60)
				end
			end)
		end
	end)
	table.insert(cast.undo, function()
		Fx.Tugs[body] = nil
	end)
end

function GearFxMagnet.Off(event: any)
	Fx.stop(`Magnet {event.by}`)
end

return GearFxMagnet
