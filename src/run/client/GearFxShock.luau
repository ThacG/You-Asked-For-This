--!strict
-- What a blow does to the floor and to bodies, shared by Personal space and Firm handshake: plates that stand up out of the ground, a wall of
-- dust that rolls out as a ring, and everybody who flies away. Everything takes the colour of the floor it comes from.
local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))

local GearFxShock = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP = Vector3.yAxis
local WHITE = Color3.new(1, 1, 1)
local PLATES = { "GearShockSlabA", "GearShockSlabB", "GearShockSlabC", "GearShockSlabD" }
local DEEP = 3.6 -- a plate this far under its place cannot be seen
local span, soft, over, keys, roll = Fx.span, Fx.soft, Fx.over, Fx.keys, Fx.roll

GearFxShock.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

function GearFxShock.bring(cast: Fx.Cast, name: string, size: Vector3, color: Color3, tint: Color3?): Fx.Model
	local new = Fx.model(cast, name) or Fx.plain(cast, { { "Bit", size, Vector3.zero, color } }, size)
	for _, piece in new.pieces do
		piece.centre = piece.centre or Vector3.zero
	end
	if tint then
		Fx.tint(new, tint)
	end
	Fx.hide(new)
	return new
end

-- What most of the floor round here looks like. One look alone may fall on a white line of the road.
function GearFxShock.floor(at: Vector3, wide: number): Color3
	local seen = {}
	for i = 0, 6 do
		local turn = i * 2.4
		table.insert(seen, Fx.ground(at + V(math.sin(turn), 0, math.cos(turn)) * wide * i / 6 + UP).color)
	end
	table.sort(seen, function(a, b)
		return a.R + a.G + a.B < b.R + b.G + b.B
	end)
	return seen[4]
end

-- Dust and crumbs that burst out of the ground here. much: 1 is a good handful.
function GearFxShock.burst(cast: Fx.Cast, at: CFrame, tint: Color3, much: number, size: number)
	local spot = Fx.spot(cast, at)
	local dust = tint:Lerp(WHITE, 0.45)
	for _, art in { "HugeDust", "HugeDustB" } do
		Fx.throw(spot, art, math.ceil(much), { Color = dust, EmissionDirection = Enum.NormalId.Front, Speed = N(10, 30), Drag = 3.2, SpreadAngle = Vector2.new(38, 16), Lifetime = N(0.9, 1.7), Size = Fx.swell(size * 0.5, size * 1.5, size * 1.8, 0.3) })
	end
	Fx.throw(spot, "HugeClods", math.ceil(much * 2), { Color = tint:Lerp(WHITE, 0.12), EmissionDirection = Enum.NormalId.Front, Speed = N(22, 50), SpreadAngle = Vector2.new(36, 34), Acceleration = UP * -80, RotSpeed = N(-260, 260), Lifetime = N(0.5, 1), Size = Fx.swell(0.35, 0.75, 0.5, 0.3) })
end

-- Shines by itself and has no picture.
function GearFxShock.plain(model: Fx.Model, color: Color3, material: Enum.Material?)
	for _, piece in model.pieces do
		local part = piece.part
		if part:IsA("MeshPart") then
			part.TextureID = ""
		end
		part.Color, part.Material = color, material or Enum.Material.SmoothPlastic
	end
end

export type Plate = { model: Fx.Model, at: CFrame, size: Vector3, late: number, tilt: number }

-- One plate that will stand here. out: away from the blow. late: seconds after the blow.
function GearFxShock.plate(cast: Fx.Cast, at: Vector3, out: Vector3, size: number, late: number, which: number, tint: Color3): Plate
	local name = PLATES[1 + math.floor(roll(cast.seed, which) * 3.999)]
	local model = GearFxShock.bring(cast, name, V(3, 3, 3), tint, tint)
	for _, piece in model.pieces do
		piece.part.CastShadow = true
	end
	local foot = Fx.ray(at + UP * 4, UP * -12)
	local stands = V(at.X, if foot then foot.Position.Y else at.Y, at.Z)
	local way = CFrame.lookAlong(stands, out) * A(0, (roll(cast.seed, which + 50) - 0.5) * 0.45, 0)
	return { model = model, at = way, size = V(size * (0.9 + 0.35 * roll(cast.seed, which + 70)), size * (0.8 + 0.5 * roll(cast.seed, which + 90)), size), late = late, tilt = (roll(cast.seed, which + 110) - 0.5) * 0.24 }
end

-- t: seconds after the blow. down: when they sink back.
function GearFxShock.stand(list: { Plate }, t: number, down: number, calm: boolean)
	for _, one in list do
		local u = t - one.late
		local sinks = down + one.tilt * 2
		if u <= 0 or u > sinks + 0.7 then
			Fx.hide(one.model)
		else
			local comes = if calm then soft(span(u, 0, 0.3)) else over(span(u, 0, 0.15), 2.6)
			local out = comes * (1 - soft(span(u, sinks, sinks + 0.65)) * 1.15)
			local shiver = if u > 0.15 and u < 0.5 and not calm then 0.06 * math.sin(u * 62 + one.tilt * 40) * (1 - span(u, 0.15, 0.5)) else 0
			Fx.set(one.model, one.at * CF(0, (out - 1) * DEEP * one.size.Y + shiver, 0) * A(-0.5 * (1 - math.min(comes, 1.2)), 0, one.tilt), one.size, 0)
		end
	end
end

-- Plates all round, tilted outwards, with stones at their feet.
function GearFxShock.ring(cast: Fx.Cast, at: Vector3, radius: number, count: number, tint: Color3): { Plate }
	local list = {}
	for i = 1, count do
		local turn = (i + 0.35 * (roll(cast.seed, i + 30) - 0.5)) / count * math.pi * 2
		local out = V(math.sin(turn), 0, math.cos(turn))
		local size = radius * math.pi * 2 / count / 3.05
		list[i] = GearFxShock.plate(cast, at + out * radius * (1 + 0.05 * (roll(cast.seed, i + 60) - 0.5)), out, size, 0.03 + 0.05 * roll(cast.seed, i + 80), i, tint)
	end
	return list
end

-- A wall of dust in a ring. Gives back how to draw it: how wide, how high, how clear, and how far it has turned.
function GearFxShock.dust(cast: Fx.Cast, at: Vector3, tint: Color3, lite: boolean): (number, number, number, number) -> ()
	local parts = {}
	for i = 1, 6 do
		parts[i] = GearFxShock.bring(cast, if i % 2 == 0 or lite then "GearShockPuffsA" else "GearShockPuffsB", V(10, 3, 3), tint, tint:Lerp(WHITE, 0.6))
	end
	return function(radius, high, clear, turn)
		for i, part in parts do
			if clear >= 1 or radius < 0.3 then
				Fx.hide(part)
			else
				Fx.set(part, CF(at) * A(0, turn + i * math.pi / 3, 0), V(radius / 10, high * (0.9 + 0.2 * roll(cast.seed, i + 5)), radius / 10), clear)
			end
		end
	end
end

-- Somebody flies away: up in an arc, head over heels, down, and once more a little. Large ones are only pushed back and plough up dust.
function GearFxShock.Fly(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or Fx.far(event.at) then
		return
	end
	local calm, heard = Fx.calm(), GearFxShock.Sound
	local way, flies = event.way :: Vector3, event.flies :: number
	local axis = UP:Cross(way).Unit
	local tall, heavy = root.Size.Y, event.heavy == true
	local puff = event.puff or 1 -- smaller where a film stands close to it
	local above = Fx.ray(root.Position, UP * 30)
	local room = if above then (above.Position.Y - root.Position.Y) - tall * 0.6 else 30
	local high = math.clamp(event.far * (if event.all then 0.16 else 0.3), 1.5, math.max(1.5, math.min(11, room)))
	local turns = if event.all then 2 elseif event.far > 14 then 1 else 1
	local cast: Fx.Cast
	local tint = Fx.ground(root.Position - UP * tall * 0.4).color:Lerp(WHITE, 0.35)
	cast = Fx.start(`Thrown {Fx.id(body)}`, workspace:GetServerTimeNow(), flies + 0.9, function(t)
		if not body.Parent then
			Fx.stop(cast.name)
			return
		end
		if heavy or calm then
			Fx.Tugs[body] = CFrame.fromAxisAngle(axis, -keys(t, { 0, 0, 0.08, if calm then 0.12 else 0.34, flies, 0.2, flies + 0.3, -0.08, flies + 0.6, 0 }))
			Fx.beat(cast, t, 0.1, "plough", function()
				if heavy then
					local feet = Fx.spot(cast, CFrame.lookAlong(root.Position - UP * tall * 0.45, (way + UP * 0.4).Unit))
					Fx.throw(feet, "HugeDust", 7, { Color = tint, EmissionDirection = Enum.NormalId.Front, Speed = N(8, 24), SpreadAngle = Vector2.new(50, 24), Drag = 3, Lifetime = N(0.7, 1.3), Size = Fx.swell(1.5, 4.5, 5.5, 0.3) })
				end
			end)
			return
		end
		local u = t / flies
		local hop = if u < 1 then 4 * u * (1 - u) * high elseif t < flies + 0.32 then math.sin((t - flies) / 0.32 * math.pi) * high * 0.14 else 0
		local spin = CFrame.fromAxisAngle(axis, math.pi * 2 * turns * (1 - (1 - math.min(u, 1)) ^ 1.5)) * CFrame.fromAxisAngle(way, 0.35 * math.sin(t * 8) * (1 - span(u, 0.6, 1)))
		local middle = UP * tall * 0.45 -- it turns round its own middle
		Fx.Tugs[body] = CF(UP * hop + middle - spin * middle) * spin
		for i = 1, 3 do
			Fx.beat(cast, t, ({ flies, flies + 0.32, 0.05 })[i], `puff{i}`, function()
				local at = Fx.spot(cast, CF(root.Position - UP * tall * 0.45 + UP * 0.4))
				Fx.throw(at, "HugeDust", if puff > 0 then ({ 5, 2, 3 })[i] else 0, { Color = tint, EmissionDirection = Enum.NormalId.Top, Speed = N(6, 15), SpreadAngle = Vector2.new(85, 85), Drag = 4, Lifetime = N(0.5, 0.95), Size = Fx.swell(0.8 * puff, 2.2 * puff, 2.6 * puff, 0.3) })
				if i == 1 then
					heard("SpThud", root.Position, 0.6, 60)
				end
			end)
		end
	end)
	table.insert(cast.undo, function()
		Fx.Tugs[body] = nil
	end)
end

return GearFxShock
