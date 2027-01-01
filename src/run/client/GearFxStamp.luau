--!strict
-- The stamp of approval, see vfx/GearStamp/BRIEF.md. Moment 0 is the hit the server has decided, and everything before it is counted
-- backwards from there. Also what the stamp does to colleagues, monsters and giants.
local Players = game:GetService("Players")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))

local GearFxStamp = {}

local V = Vector3.new
local UP = Vector3.yAxis
local WOOD, DARK, BRASS, RUBBER = Color3.fromHex("8C3A22"), Color3.fromHex("5E2A1E"), Color3.fromHex("C8952F"), Color3.fromHex("2A2238")
local RED = Color3.fromHex("FF4A3D")
local WAIT = 0.9 -- seconds from the press to the hit, which all times before the hit are made for
local LIFT, AWAY, ENDS = 0.65, 1.32, 6 -- it begins to peel off, it is gone, the last of the print is gone
local span, soft, out, over, keys = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys

GearFxStamp.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

local function shape(cast: Fx.Cast): Fx.Model -- 14 wide and 20 high, until the real one is there
	local block, round, ball = nil, Enum.PartType.Cylinder, Enum.PartType.Ball
	return Fx.model(cast, "GearStampGiant") or Fx.plain(cast, {
		{ "Rubber", V(13.6, 1.5, 13.6), V(0, 0.75, 0), RUBBER, block },
		{ "Block", V(14, 3.6, 14), V(0, 3.3, 0), DARK, block, Enum.Material.Wood },
		{ "Ring", V(1.3, 9.4, 9.4), V(0, 5.7, 0), BRASS, round, Enum.Material.Metal },
		{ "Neck", V(6.4, 6, 6), V(0, 9.4, 0), WOOD, round, Enum.Material.Wood },
		{ "Knob", V(8.6, 8.6, 8.6), V(0, 15.7, 0), WOOD, ball, Enum.Material.Wood },
	}, V(14, 20, 14))
end

local function flat(cast: Fx.Cast, name: string, wide: number, middle: CFrame, over_: number): BasePart
	local plate = Fx.part(cast, name, V(wide, 0.05, wide), Color3.new(1, 1, 1), Enum.Material.Fabric) -- anything smoother mirrors the sky from the side
	plate.Transparency, plate.CFrame = 1, middle * CFrame.new(0, over_, 0)
	return plate
end

-- Monsters that lie under it. Each gets its tick.
local function approved(at: Vector3, radius: number): { Vector3 }
	local list, map = {}, workspace:FindFirstChild("ContractMap")
	for _, item in if map then map:GetChildren() else {} do
		if item:GetAttribute("Mode") == "Stunned" and item:IsA("Model") then
			local spot = item:GetPivot().Position
			if ((spot - at) * V(1, 0, 1)).Magnitude < radius + 3 then
				table.insert(list, spot)
			end
		end
	end
	return list
end

function GearFxStamp.Cast(event: any)
	local at, radius = event.at :: Vector3, event.radius :: number
	if Fx.far(at) then
		return
	end
	local me = Players.LocalPlayer
	local mine = me ~= nil and event.by == me.UserId
	local caster = Players:GetPlayerByUserId(event.by)
	local root = caster and caster.Character and caster.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local way = if root then (at - root.Position) * V(1, 0, 1) else UP * 0
	way = if way.Magnitude > 0.5 then way.Unit else V(0, 0, 1)
	local pace = math.max(0.2, event.when - (event.from or event.when - WAIT)) / WAIT -- when the server gives it more or less time
	local name = `Stamp {event.by} {math.round(at.X)} {math.round(at.Z)}`
	local big = radius / 7
	local full = 20 * big
	local top = math.max(5, math.min((event.high or 60) - 0.25, 11 * big + full)) -- the blot it comes out of: in the air, or on the ceiling
	local hung = math.min(full, math.max(2.6, top - 11 * big)) -- how much of it has come out while it hangs
	local middle = CFrame.lookAlong(at, way) -- its front looks away from whoever did it, so they can read the print
	local calm, heard = Fx.calm(), GearFxStamp.Sound

	local cast: Fx.Cast
	local stamp: Fx.Model, slabs: { Fx.Slab }, ground: Fx.Ground
	local plate: BasePart, frame: Decal, shade: Decal, print_: Decal, old: Decal
	local hole: BasePart, cracks: Decal
	local blot: BasePart, blots: { Texture }
	local splash: BasePart?, splashed: Texture?, splashSize = nil :: BasePart?, nil :: Texture?, 0
	local light: PointLight
	local jets: { { beam: Beam, from: Attachment, to: Attachment, out: Vector3, long: number, high: number, wide: number, late: number } } = {}
	local leans: { ParticleEmitter } = {}
	local ticks: { { at: number, draw: (number) -> () } } = {}

	local function strings(t: number, bottom: number) -- the same four beams: ink that shoots out, and later ink that holds on
		for i, jet in jets do
			local beam = jet.beam
			if t < 0.03 + jet.late or t > 1.35 or (t > 0.62 and t < LIFT + 0.04) then
				beam.Enabled = false
			elseif t < 0.62 then
				local u = t - jet.late - 0.02
				u = if u < 0.05 then u elseif u < 0.10 then 0.05 else u - 0.05 -- it freezes for three frames, so that the eye can take it in
				local g, falls = out(u / 0.11, 2.4), math.max(0, u - 0.10)
				local tip = at + jet.out * (radius * 0.92 + jet.long * g * (1 + 0.5 * falls)) + UP * math.max(0.25, jet.high * g - 46 * falls * falls)
				local foot = at + jet.out * radius * 0.86 + UP * (0.5 + 0.4 * big)
				jet.from.WorldCFrame = CFrame.fromMatrix(foot, (jet.out + UP * (0.25 + jet.high * 0.10)).Unit, UP)
				jet.to.WorldCFrame = CFrame.fromMatrix(tip, (jet.out - UP * (0.05 + falls * 4)).Unit, UP)
				beam.CurveSize0, beam.CurveSize1 = jet.long * 0.36 * g, jet.long * 0.30 * g
				local thin = 1 - soft((u - 0.22) / 0.34)
				beam.Width0, beam.Width1 = jet.wide * (0.55 + 0.25 * thin) * (0.3 + 0.7 * thin), jet.wide * (0.75 + 0.45 * g) * (0.35 + 0.65 * thin)
				beam.Transparency = NumberSequence.new(soft((u - 0.44) / 0.1))
				beam.Enabled = true
			else -- strings between the rubber and the floor. Each snaps at its own time and jumps back up
				local snaps = LIFT + 0.24 + 0.085 * i
				local up = t > snaps
				local u = span(t, snaps, snaps + 0.10)
				local spot = at + jet.out * radius * (0.30 + 0.16 * i)
				local head = spot + UP * (bottom + 0.2)
				local long = math.max(0.3, bottom) * (if up then 1 - out(u, 2) else 1)
				jet.from.WorldCFrame = CFrame.fromMatrix(head, -UP, jet.out)
				jet.to.WorldCFrame = CFrame.fromMatrix(head - UP * long, -UP, jet.out)
				beam.CurveSize0, beam.CurveSize1 = 0, 0
				beam.Width0 = math.clamp(3.4 * big / (1 + bottom * 0.5), 0.5, 3)
				beam.Width1 = beam.Width0 * 0.8
				beam.Transparency = NumberSequence.new(0)
				beam.Enabled = u < 1 and bottom > 0.15
			end
		end
	end

	local function build()
		ground = Fx.ground(at)
		hole = flat(cast, "Hole", radius * 2 / 0.49, middle, 0.05)
		cracks = Fx.picture(hole, "GearCracks", Enum.NormalId.Top)
		plate = flat(cast, "Print", radius * 2 / 0.9, middle * CFrame.Angles(0, math.pi, 0), 0.09) -- a picture on a top face has its upper edge at the back
		frame, shade = Fx.picture(plate, "GearFrame", Enum.NormalId.Top, RED), Fx.picture(plate, "GearShade", Enum.NormalId.Top)
		print_, old = Fx.picture(plate, "GearPrint", Enum.NormalId.Top), Fx.picture(plate, "GearPrintDry", Enum.NormalId.Top)
		blot = flat(cast, "Blot", radius * 2, CFrame.new(at) * CFrame.Angles(0, 1.1, 0), top)
		blots = { Fx.mark(blot, "Splash", Enum.NormalId.Bottom, 1, 1, Color3.fromHex("6A5A88")), Fx.mark(blot, "Splash", Enum.NormalId.Top, 1, 1, Color3.fromHex("6A5A88")) }
		stamp = shape(cast)
		slabs = Fx.slabs(cast, ground, 8, radius, math.pi)
		light = Fx.light(cast, Fx.IVORY, radius * 4.5)
		local turn = math.atan2(way.X, way.Z)
		for i, row in { { 0.5, 2.7, 13, 14, 0 }, { -0.85, 2.2, 5, 12, 0.012 }, { 1.75, 1.6, 8.5, 8.5, 0.02 }, { -2.3, 1.0, 3.5, 6.5, 0.006 } } do
			local away = turn + row[1]
			local dir = V(math.sin(away), 0, math.cos(away))
			local a, b = Fx.spot(cast, CFrame.new(at)), Fx.spot(cast, CFrame.new(at))
			local side = 1 / math.max(math.abs(dir:Dot(way)), math.abs(dir:Dot(way:Cross(UP)))) -- out of a square
			jets[i] = { beam = Fx.beam(cast, "GearJet", a, b, { Enabled = false, LightInfluence = 0.15, ZOffset = 0.5 }), from = a, to = b, out = dir * math.min(side, 1.25), long = radius * row[2], high = row[3] * big, wide = row[4] * big, late = row[5] }
		end
		cast.anchor.Size = V(radius * 2.05, 0.3, radius * 2.05)
		cast.anchor.Color = Fx.IVORY
		cast.anchor.CFrame = middle * CFrame.new(0, 0.3, 0)
	end

	local function gather() -- dust and scraps round the place begin to lean in
		for i = 0, 5 do
			local turn = i * math.pi / 3 + Fx.roll(cast.seed, i) * 0.8
			local dir = V(math.sin(turn), 0, math.cos(turn))
			local spot = Fx.spot(cast, CFrame.lookAlong(at + dir * radius * (1.25 + 0.3 * Fx.roll(cast.seed, i + 9)) + UP * 0.5, -dir))
			table.insert(leans, Fx.throw(spot, "GearToner", 2, { Color = ground.color:Lerp(Color3.new(1, 1, 1), 0.35), EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(3, 8), SpreadAngle = Vector2.new(24, 4), Lifetime = NumberRange.new(0.8, 1.1), Size = Fx.swell(0.7, 1.9, 2.3, 0.2) }))
			if i % 2 == 0 then
				table.insert(leans, Fx.throw(spot, "GearScrap", 1, { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(30, 14), Lifetime = NumberRange.new(1, 1.3), Size = 0.9 }))
			end
		end
	end

	local function hit()
		for _, item in leans do
			item.TimeScale = 1
		end
		if mine then
			Fx.ink(cast, at + UP * 3 * big)
		end
		local dust = ground.color:Lerp(Color3.fromHex("FFF4DC"), 0.45)
		for i = 0, 7 do -- it rolls away over the floor, most of it ahead
			local turn = i * math.pi / 4 + 0.3
			local dir = V(math.sin(turn), 0, math.cos(turn))
			local ahead = 0.55 + 0.45 * dir:Dot(way)
			local spot = Fx.spot(cast, CFrame.lookAlong(at + dir * radius * 1.08 + UP * 0.9, dir))
			Fx.throw(spot, "GearToner", if ahead > 0.5 then 3 else 1, { Color = dust, EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(10 + 12 * ahead, 20 + 22 * ahead), Drag = 4.5, SpreadAngle = Vector2.new(20, 5), Lifetime = NumberRange.new(0.7, 1.25), Size = Fx.swell(1.6 * big, (3 + 2.2 * ahead) * big, (3.4 + 2.6 * ahead) * big, 0.25) })
			if i % 2 == 1 then -- crumbs of the floor
				Fx.throw(spot, "GearToner", 4, { Color = ground.color, EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(18, 40), SpreadAngle = Vector2.new(34, 40), Acceleration = UP * -90, Lifetime = NumberRange.new(0.45, 0.8), Size = Fx.swell(0.35, 0.7, 0.3, 0.4) })
				Fx.throw(spot, "GearScrap", 2, { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(14, 34), Drag = 2.6, SpreadAngle = Vector2.new(40, 50), Acceleration = UP * -9, Lifetime = NumberRange.new(1.1, 2), Size = NumberSequence.new(1.15, 0.9) })
			end
		end
		for i, jet in jets do -- drops in three sizes, torn from the ends of the jets
			local spot = Fx.spot(cast, CFrame.lookAlong(at + jet.out * radius * 1.0 + UP * 1.2, (jet.out * 1.1 + UP * (0.5 + jet.high * 0.06)).Unit))
			for _, row in { { 2, 1.9, 24, 40 }, { 4, 1.0, 28, 58 }, { 6, 0.45, 30, 74 } } do
				Fx.throw(spot, "GearDrops", if i < 3 then row[1] else math.ceil(row[1] / 2), { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(row[3], row[4]), Drag = 1.1, SpreadAngle = Vector2.new(20, 20), Acceleration = UP * -80, Lifetime = NumberRange.new(0.5, 0.95), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, row[2] * big, row[2] * 0.3), NumberSequenceKeypoint.new(0.8, row[2] * big * 0.9), NumberSequenceKeypoint.new(1, 0) }), LightInfluence = 0.15 })
			end
		end
		local wall = Fx.wall(at + UP * 3, radius * 2.6)
		if wall then -- the closer it stands, the higher the splash
			local near = 1 - math.clamp(((wall.Position - at).Magnitude - radius) / (radius * 1.6), 0, 1)
			local size = (4 + 6 * near) * big
			local new = Fx.part(cast, "Splash", V(size, size, 0.05), Color3.new(1, 1, 1))
			new.Transparency, new.CFrame = 1, CFrame.lookAlong(wall.Position + wall.Normal * 0.04 + UP * (1 + 3 * near) * big, wall.Normal)
			splash, splashSize = new, size
			splashed = Fx.mark(new, "Splash", Enum.NormalId.Front, size, size)
		end
	end

	cast = Fx.start(name, event.when, ENDS, function(t)
		-- Before the hit the clock runs as fast as the server's wait, so that the still moment always comes right before it
		local u = if t < 0 then t / pace else t
		if not plate then
			build()
		end
		Fx.beat(cast, u, -WAIT, "up", function()
			heard("StUp", at, 0.6, 90)
		end)
		Fx.beat(cast, u, -0.65, "gather", function()
			heard("StCreak", at, 0.6, 90)
			gather()
		end)
		if u >= -0.18 and u < 0 then
			for _, item in leans do -- the held breath: dust and scraps stand in the air
				item.TimeScale = 0
			end
		end
		Fx.beat(cast, u, 0, "slam", function()
			heard("StSlam", at, 1, 170)
			hit()
		end)
		Fx.beat(cast, u, 0.25, "grind", function()
			heard("StGrind", at, 0.7, 90)
			for _, dir in { way, -way } do
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(at + dir * radius * 1.15 + UP * 0.6, dir)), "GearToner", 3, { Color = ground.color:Lerp(Color3.new(1, 1, 1), 0.3), EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(70, 10), Lifetime = NumberRange.new(0.5, 0.8), Size = Fx.swell(0.8, 2.2, 2.6, 0.3) })
			end
		end)
		Fx.beat(cast, u, LIFT, "peel", function()
			heard("StPeel", at, 0.6, 90)
		end)
		Fx.beat(cast, u, 0.95, "snap", function()
			heard("StSnap", at, 0.5, 60)
			Fx.throw(Fx.spot(cast, CFrame.new(at + UP * 3)), "GearDrops", 10, { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(2, 11), SpreadAngle = Vector2.new(80, 80), Acceleration = UP * -70, Lifetime = NumberRange.new(0.35, 0.6), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = NumberSequence.new(0.8 * big, 0.2), LightInfluence = 0.15 })
		end)
		Fx.beat(cast, u, 1.5, "tick", function()
			heard("StTick", at, 0.45, 50)
			local list = approved(at, radius)
			if #list == 0 then
				list = { at }
			end
			for i, spot in list do
				if i <= 4 then
					table.insert(ticks, { at = 1.5 + 0.12 * (i - 1), draw = Fx.tick(cast, spot + UP * (if #list == 1 and spot == at then 1.6 else 3.4)) })
				end
			end
		end)

		-- On the floor: the frame, the shadow, the dent, the print wet and old
		frame.Transparency = if u < 0 then 1 - 0.95 * span(u, -WAIT, -0.84) else 1
		local snap = if u < 0 then 1 + 0.22 * (1 - over(span(u, -WAIT, -0.72), 2.4)) else 1
		plate.Size = V(radius * 2 / 0.9 * snap, 0.05, radius * 2 / 0.9 * snap)
		shade.Transparency = if u < 0 then 1 - 0.88 * soft(span(u, -0.66, -0.18)) elseif u < AWAY then 0.3 + 0.7 * soft(span(u, 0.7, AWAY)) else 1
		cracks.Transparency = if u < 0 then 1 else soft(span(u, 2.5, 3.5))
		local dent = radius * 2 / 0.49 * (if calm then 1 else 0.72 + 0.28 * out(span(u, 0, 0.09)))
		hole.Size = V(dent, 0.05, dent)
		local dries = soft(span(u, 2.3, 3.4))
		print_.Transparency = if u < 0.05 then 1 else dries
		old.Transparency = if u < 1.5 then 1 else 1 - 0.95 * soft(span(u, 1.5, 1.9)) * (1 - soft(span(u, 4.6, ENDS)))
		Fx.beat(cast, u, 2.3, "flakes", function()
			Fx.throw(Fx.spot(cast, CFrame.new(at + UP * 0.3)), "GearScrap", 7, { Color = Color3.fromHex("6A5A9A"), EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Box, Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(70, 70), Drag = 1, Lifetime = NumberRange.new(0.8, 1.4), Size = NumberSequence.new(0.45, 0.1) })
		end)

		-- The stamp: pushed out of its blot, still, down in four frames, squashed, sure of itself, off again
		local bottom, high, wide, twist, tips = 0, 0, 1, 0, 0
		if u < -0.06 then
			local comes = over(span(u, -0.62, -0.20), 1.1)
			high = hung * comes
			bottom = top - high
		elseif u < 0 then
			local falls = span(u, -0.06, 0) ^ 1.7
			bottom = (top - hung) * (1 - falls)
			high = math.min(top - bottom, math.max(hung, full * (0.85 + 0.45 * falls)))
		elseif u < LIFT then
			local rest = math.min(full, top)
			local squash = if calm then keys(u, { 0, 1, 0.07, 0.9, 0.3, 1 }) else keys(u, { 0, 1.18, 0.035, 0.70, 0.11, 0.70, 0.19, 1.09, 0.27, 0.975, 0.33, 1 })
			high = math.min(rest * squash, top)
			wide = math.clamp((rest / math.max(high, 0.1)) ^ 0.4, 0.94, 1.14)
			twist = math.rad(keys(u, { 0.25, 0, 0.31, 7, 0.34, 6, 0.40, 6, 0.46, -7, 0.49, -6, 0.55, -6, 0.60, 0 }))
			bottom = -0.35 * soft(u / 0.04)
			tips = if calm then 0 else keys(u, { 0, 0.07, 0.05, 0.06, 0.12, 0.05, 0.20, -0.035, 0.28, 0.01, 0.33, 0 }) -- it lands on one edge, and then on all of it
		else
			local held = span(u, LIFT, AWAY)
			local rises = if held < 0.42 then 1.5 * big * out(held / 0.42, 2) else 1.5 * big + (top - 1.5 * big) * ((held - 0.42) / 0.58) ^ 2.2
			bottom = math.min(rises, top)
			high = math.min(math.min(full, top) * (1 + 0.10 * math.sin(math.min(held / 0.42, 1) * math.pi)), top - bottom)
		end
		local shown = u > -0.62 and u < AWAY and high > 0.15
		for _, piece in stamp.pieces do
			piece.part.Parent = if shown then cast.folder else nil
		end
		if shown then
			Fx.pose(stamp, middle * CFrame.new(0, bottom, 0) * CFrame.Angles(tips, twist, tips * 0.6), 14 / stamp.size.X * big * wide, high / stamp.size.Y)
		end
		local open = if u < 0 then over(span(u, -0.66, -0.36), 1.6) elseif u < AWAY then 1 - soft(span(u, 0.06, 0.2)) + soft(span(u, 0.85, 1.05)) else 1 - soft(span(u, AWAY, AWAY + 0.16))
		local ink = radius * 2.7 * math.clamp(open, 0, 1.2)
		blot.Size = V(math.max(ink, 0.05), 0.05, math.max(ink, 0.05))
		for _, one in blots do
			one.StudsPerTileU, one.StudsPerTileV = ink * 2, ink * 2
			one.Transparency = if ink > 0.2 then 0 else 1
		end

		-- One drop stands in the air, and then there is no time left for it
		Fx.beat(cast, u, -0.30, "drop", function()
			table.insert(leans, Fx.throw(Fx.spot(cast, CFrame.new(at + way:Cross(UP) * radius * 0.4 + UP * (top - hung - 0.4))), "GearDrops", 2, { EmissionDirection = Enum.NormalId.Bottom, Speed = 16, Lifetime = 0.5, Size = 1.3, Orientation = Enum.ParticleOrientation.VelocityParallel, FlipbookStartRandom = false }))
		end)

		-- The floor
		Fx.heave(slabs, middle, function(one)
			if u < one.late then
				return -0.2
			end
			local comes = if calm then soft(span(u, 0, 0.25)) else over(span(u, one.late, one.late + 0.13), 3.2)
			local sinks = 2.0 + 0.75 * one.back
			return comes * (1 - 1.2 * soft(span(u, sinks, sinks + 0.5))) + (if u > 0.25 and u < 0.6 then 0.05 * math.sin(u * 70 + one.turn) else 0)
		end, twist * 0.55)
		strings(u, bottom)

		-- Light runs along the floor under its rim, and the wall answers
		Fx.knock(light, u, { 0, 9, 0.05, 6.5, 0.13, 3.4, 0.23, 1.5, 0.36, 0 })
		cast.anchor.Transparency = if Fx.flashes() then keys(u, { -0.01, 1, 0, 0, 0.06, 0.1, 0.14, 0.45, 0.24, 0.75, 0.38, 1 }) else 1
		if splashed then
			splashed.Transparency = if u < 0.07 then 1 else soft(span(u, 2.6, 3.6))
			local part = splash :: BasePart
			local wet = 0.4 + 0.6 * over(span(u, 0.07, 0.2), 1.8)
			part.Size = V(splashSize * wet, splashSize * wet, 0.05)
			splashed.StudsPerTileU, splashed.StudsPerTileV = splashSize * wet * 2, splashSize * wet * 2
		end
		for _, tick in ticks do
			tick.draw(u - tick.at)
		end
		if mine and u > 0 and u < 0.3 then -- one push, forward and back
			local push = keys(u, { 0, 0, 0.04, 1, 0.2, 0 })
			Fx.push(5 * push, 0.22 * push)
		end
	end)
end

function GearFxStamp.Off(event: any)
	Fx.stop(`Stamp {event.by} {math.round(event.at.X)} {math.round(event.at.Z)}`)
end

-- A springy ring of ink under whoever stood there, which throws them up.
function GearFxStamp.Bounce(event: any)
	local feet = (event.at :: Vector3) - UP * 2.9
	if Fx.far(feet) then
		return
	end
	local plate: BasePart, splash: Texture
	local cast: Fx.Cast
	cast = Fx.start(`Bounce {event.who}`, event.when, 1.3, function(t)
		if not plate then
			plate = Fx.part(cast, "Ring", V(1, 0.05, 1), Color3.new(1, 1, 1))
			plate.Transparency = 1
			splash = Fx.mark(plate, "Splash", Enum.NormalId.Top, 1, 1)
		end
		Fx.beat(cast, t, 0, "spring", function()
			GearFxStamp.Sound("StBounce", feet, 0.6, 60)
			Fx.throw(Fx.spot(cast, CFrame.new(feet + UP * 0.4)), "GearDrops", 9, { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(14, 34), SpreadAngle = Vector2.new(32, 32), Acceleration = UP * -90, Lifetime = NumberRange.new(0.35, 0.65), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = NumberSequence.new(0.9, 0.3), LightInfluence = 0.15 })
		end)
		local size = 7 * keys(t, { 0, 0.3, 0.05, 1.2, 0.12, 0.72, 0.2, 1.08, 0.28, 0.95, 0.36, 1 })
		plate.Size, plate.CFrame = V(size, 0.05, size), CFrame.new(feet + UP * 0.14) * CFrame.Angles(0, event.who, 0)
		splash.StudsPerTileU, splash.StudsPerTileV = size * 2, size * 2
		splash.Transparency = soft(span(t, 0.8, 1.3))
	end)
end

-- Dust where a giant catches itself, and ink that runs down its shin. The body itself is turned by KaijuController, see Fx.stagger.
local flinches = 0
function GearFxStamp.Giant(part: BasePart, inked: boolean) -- inked: it was the stamp, not glue
	flinches += 1
	local till = part:GetAttribute("Flinch") :: number
	local from, cast = workspace:GetServerTimeNow(), nil :: any
	local high = (part:GetAttribute("High") or 54) :: number
	local big = math.clamp(high / 54, 0.5, 1.8)
	cast = Fx.start(`Flinch {flinches}`, from, math.max(0.9, till - from) + 0.8, function(t)
		for i, side in { "FootR", "FootL", "FootR" } do
			Fx.beat(cast, t, ({ 0.1, 0.45, 0.68 })[i] * (till - from), `step{i}`, function()
				local foot = (part:GetAttribute(side) or part.Position) :: Vector3
				local spot = Fx.spot(cast, CFrame.new(foot + UP * 1.2))
				local strong = ({ 1, 0.65, 0.4 })[i]
				Fx.throw(spot, "GearToner", math.ceil(8 * strong), { Color = Fx.ground(foot).color:Lerp(Color3.new(1, 1, 1), 0.3), EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(14, 30), SpreadAngle = Vector2.new(84, 84), Drag = 4, Lifetime = NumberRange.new(0.7, 1.2), Size = Fx.swell(2 * big, 7 * big * strong, 8 * big * strong, 0.3) })
				if i == 1 and inked then
					Fx.throw(spot, "GearDrops", 12, { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(24, 60), SpreadAngle = Vector2.new(50, 50), Acceleration = UP * -90, Lifetime = NumberRange.new(0.5, 1), Orientation = Enum.ParticleOrientation.VelocityParallel, Size = NumberSequence.new(1.8 * big, 0.4), LightInfluence = 0.15 })
				end
			end)
		end
	end)
end

return GearFxStamp
