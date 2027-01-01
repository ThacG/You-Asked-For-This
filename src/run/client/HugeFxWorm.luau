--!strict
-- The sandworm and the ground: the bow wave round its hill, the fountain it comes up in, what pours off it in the air, and the splash when it
-- dives. The story and its times are in vfx/HugeWorm/BRIEF.md. HugeController says what the worm does, the server decides everything else.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Huge"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxWorm = {}

local V, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, out, over, roll = GearFx.span, GearFx.soft, GearFx.out, GearFx.over, GearFx.roll
local WARN, LAST = Huge.Worm.warn, 4.6 -- seconds before the break, and after the splash until nothing is left
local KNOCKS = { -1.75, -1.3, -0.92, -0.6, -0.36 } -- seconds before the break, when it knocks from below
local WAKE, STEP = 11, 4.6 -- so many plates stand in its wake, and one rises every so many studs

local function name(now: any, what: string): string
	return `HugeWorm{now.part:GetAttribute("Index") or 0}{what}`
end

-- The bow wave ---------------------------------------------------------------------------------------------------------------------------------------

type Wake = { cast: GearFx.Cast, plates: { { pieces: { { part: BasePart, at: CFrame } }, at: CFrame, from: number, size: Vector3 } }, next: number, last: Vector3?, soil: HugeFx.Soil, puff: number, seen: number, bow: { HugeFx.Jet }, tip: CFrame }

-- While it is under there. push: how hard it goes, 0 to 1. nose: where the hill begins, in front of its middle.
function HugeFxWorm.dig(now: any, push: number, nose: number)
	local own = now.own
	local wake = own.wake :: Wake?
	if not wake or wake.cast.gone then
		if not GearFx.on() or not HugeFx.seen(now.at) then
			return
		end
		local cast = GearFx.start(name(now, "Wake"), workspace:GetServerTimeNow(), 1e6, function() end)
		local new: Wake = { cast = cast, plates = {}, next = 0, last = nil, soil = HugeFx.soil(now.at), puff = 0, seen = 0, bow = {}, tip = CFrame.identity }
		for i = 1, HugeFx.some(WAKE) do
			local size = V(2.2, 4 + 2.4 * roll(3, i), 4.6 + 3 * roll(5, i)) * now.scale
			local pieces, back = {}, if i % 4 < 2 then CFrame.identity else CFrame.Angles(0, math.pi, 0)
			local function piece(big: Vector3, at: CFrame, class: string?)
				table.insert(pieces, { part = GearFx.part(cast, "Wake", big, new.soil.top, new.soil.material, class), at = back * at })
			end
			local high, long = size.Y * (0.42 + 0.2 * roll(7, i)), size.Z * 0.72 -- a slab with a slanted upper edge, a corner that broke off, and earth on its back
			piece(V(size.X * 0.6, high, long), CFrame.new(0, (high - size.Y) / 2, 0))
			piece(V(size.X * 0.6, size.Y - high, long * (0.75 + 0.25 * roll(9, i))), CFrame.new(0, high / 2, long * 0.125 * (1 - roll(9, i))), "WedgePart")
			if i % 2 == 1 then
				piece(V(size.X * 0.6, high * 0.8, size.Z * 0.28), CFrame.new(0, high * 0.4 - size.Y / 2, -(long + size.Z * 0.28) / 2), "WedgePart")
			else
				piece(V(size.X * 0.7, size.Y * 0.62, long * 0.8), back:Inverse() * CFrame.new(-size.X * 0.55, -size.Y * 0.16, 0) * CFrame.Angles(0, math.pi * (i % 4) / 2, 0), "WedgePart")
			end
			new.plates[i] = { pieces = pieces, at = CFrame.new(0, -500, 0), from = -99, size = size }
		end
		for i, hand in { -1, 1 } do -- the wave itself, one curl to each side of its nose and not the same twice
			new.bow[i] = HugeFx.jet(cast, new.soil, hand * 1.15, 6.5 * now.scale, (if i == 1 then 9 else 7.5) * now.scale, 1, (if i == 1 then 10 else 8.5) * now.scale, 1e6, 0.1)
		end
		cast.draw = function(t)
			for _, jet in new.bow do
				HugeFx.spout(jet, new.tip, t)
			end
			if t - new.seen > 3.5 then -- it is somewhere else by now, and all of it has sunk
				GearFx.stop(name(now, "Wake"))
				return
			end
			for _, one in new.plates do
				local age = t - one.from
				local high = if age > 3 then -1.2 else out(span(age, 0, 0.16)) * (1 + 0.12 * math.sin(age * 9) * math.max(0, 1 - age)) - soft(span(age, 0.7, 2.2)) * 2.2
				local frame = one.at * CFrame.Angles(0, 0, -0.35 - 0.35 * math.max(0, high)) * CFrame.new(0, one.size.Y * (high * 0.62 - 0.55), 0)
				for _, piece in one.pieces do
					piece.part.CFrame = frame * piece.at
				end
			end
		end
		own.wake, wake = new, new
	end
	local one = wake :: Wake
	local way = V(math.sin(now.yaw), 0, math.cos(now.yaw))
	local tip, t = now.at + way * nose, workspace:GetServerTimeNow() - one.cast.when
	one.seen = t
	one.tip = CFrame.fromMatrix(tip - way * 5 * now.scale, UP:Cross(way), UP)
	for i, jet in one.bow do
		if t - jet.late > jet.long + 0.3 or jet.late > 1e5 then
			jet.late = t
		end
		jet.long = t - jet.late + 0.1 -- it stands for as long as somebody pushes it
		jet.high = (5.5 + 5 * push + 0.9 * math.sin(t * 4.3 + i * 2)) * now.scale
	end
	if one.last and (one.last - tip).Magnitude < STEP * (1.25 - 0.45 * push) then
		return
	end
	local moved = one.last ~= nil
	one.last = tip
	if not moved or not HugeFx.seen(tip) then
		return
	end
	local side = UP:Cross(way)
	for _, hand in { -1, 1 } do -- left and right of its nose, and never in step
		one.next = one.next % #one.plates + 1
		local plate = one.plates[one.next]
		local a = roll(one.next, math.floor(t * 7))
		if one.next <= 2 then
			one.soil = HugeFx.soil(tip)
		end
		for i, piece in plate.pieces do
			local back = i == 3 and one.next % 2 == 0 -- the earth on it
			piece.part.Color, piece.part.Material = if back then one.soil.dark else one.soil.top:Lerp(one.soil.dark, if a > 0.3 then 0 else 0.14), if back then one.soil.loose else one.soil.material
		end
		local at = tip + side * hand * (10.5 + 2.6 * a) * now.scale - way * (9 + 4 * roll(one.next, 4)) * now.scale
		plate.at, plate.from = CFrame.fromMatrix(HugeFx.level(at), side * hand, UP) * CFrame.Angles(0, (a - 0.5) * 0.9 - 0.35, 0), t + 0.05 * a
	end
	one.puff += 1
	if one.puff % (if push > 0.7 then 2 else 3) == 0 and not GearFx.far(tip) then -- a little dust that is pushed out to one side
		local hand = if one.puff % 4 < 2 then -1 else 1
		local size = (4.5 + 3 * push) * now.scale
		local spot = one.cast.anchor:FindFirstChild("Puff") :: Attachment? or GearFx.spot(one.cast, CFrame.identity)
		spot.Name = "Puff"
		spot.WorldCFrame = CFrame.lookAlong(HugeFx.level(tip + side * hand * 12 * now.scale) + UP * size * 0.27, side * hand) -- as the big clouds: on the ground, in front of it, and lighter than it
		local puff = spot:FindFirstChildOfClass("ParticleEmitter") or GearFx.emitter(spot, "HugeDust", { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(4, 7), Drag = 2.5, Lifetime = NumberRange.new(0.9, 1.3), Rotation = NumberRange.new(-7, 7), RotSpeed = NumberRange.new(0), Size = GearFx.swell(size * 0.75, size * 1.15, size * 1.35), LightInfluence = 0.5, ZOffset = 2.4 })
		puff.Color = ColorSequence.new(one.soil.dust)
		puff:Emit(1)
	end
end

-- Out, over and under --------------------------------------------------------------------------------------------------------------------------------------

local JETS = { -- turn from the way it flies, how far its tip leans out, how high, how wide, when, how long. No two alike
	{ 2.75, 15, 36, 15, 0.02, 0.62 }, { -2.35, 21, 25, 13, 0.05, 0.5 }, { 1.65, 20, 29, 14, 0, 0.5 }, { -1.5, 15, 40, 15, 0.03, 0.66 }, { 0.75, 21, 17, 11, 0.07, 0.38 }, { -0.5, 18, 21, 11, 0.09, 0.42 }, { 3.5, 23, 15, 11, 0.1, 0.34 },
}
local CROWN = { { 0.25, 21, 30, 16, 0, 0.5 }, { -0.85, 21, 23, 14, 0.03, 0.44 }, { 1.4, 20, 26, 15, 0.02, 0.48 }, { -1.95, 18, 19, 13, 0.05, 0.4 }, { 2.4, 17, 21, 13, 0.06, 0.42 }, { 3.4, 15, 15, 12, 0.08, 0.34 } }
local POURS = { { "Petal3", 0, 6.5 }, { "Petal4", 0.06, 5.5 }, { "Seg2", 0.1, 8 }, { "Seg4", 0.16, 7 }, { "Seg7", 0.22, 6 } } -- from which joint, how much later, how wide

local function jets(cast: GearFx.Cast, soil: HugeFx.Soil, list: { { number } }, from: number, scale: number): { HugeFx.Jet }
	local all = {}
	for i = 1, HugeFx.some(#list) do
		local row = list[i]
		all[i] = HugeFx.jet(cast, soil, row[1], from, row[2] * scale, row[3] * scale, row[4] * scale, row[5], row[6])
	end
	return all
end

-- It has chosen where it comes up and where it goes down. arc: from, to, and at, the moment of the break.
function HugeFxWorm.leap(now: any, arc: any)
	if not GearFx.on() or not HugeFx.seen(arc.from:Lerp(arc.to, 0.5)) then
		return
	end
	local scale, long = now.scale, Huge.Worm.arc
	local calm = GearFx.calm()
	local way = (arc.to - arc.from) * FLAT
	way = if way.Magnitude > 1 then way.Unit else Vector3.zAxis
	local rig = now.rig
	local low, far = HugeFx.level(arc.from), HugeFx.level(arc.to)
	local here, there = CFrame.fromMatrix(low, UP:Cross(way), UP), CFrame.fromMatrix(far, UP:Cross(way), UP) -- both look where it flies
	local cast: GearFx.Cast
	local soil, land = HugeFx.soil(arc.from), HugeFx.soil(arc.to)
	local hole, torn, plates, waves, clods, pours, cracks
	local pit, pitted, wall, crown, thrown, pebble
	local gulp, dive = Huge.Worm.gulp, Huge.Worm.dive
	local hops = {}
	local pattered = {} :: { number }
	cast = GearFx.start(name(now, "Leap"), arc.at, long + LAST, function(t)
		-- The warning. Cracks that run out under the red ring, and clods that cannot lie still
		if not hole and t < long then
			hole, torn = HugeFx.hole(cast, low)
			torn.Transparency = 1
			cracks = HugeFx.cracks(cast, soil, low, 9, 1.5 * scale, gulp * 1.45, 1.9 * scale)
			plates = HugeFx.plates(cast, soil, 8, gulp * 0.86)
			for i = 1, HugeFx.some(9) do -- three big ones, and smaller ones between them
				local a, b = roll(cast.seed, i + 300), roll(cast.seed, i + 320)
				local size = (if i % 3 == 0 then 2.5 else 1.3 + 0.8 * b) * scale
				local part = GearFx.part(cast, "Hop", V(size, size * 0.8, size * 1.1), if i % 2 == 0 then soil.mid:Lerp(soil.top, 0.4) else soil.dark, soil.loose, if i % 2 == 0 then "WedgePart" else "Part")
				part.CastShadow = true
				local at = low + V(math.sin(i * 2.05), 0, math.cos(i * 2.05)) * gulp * (0.5 + 0.45 * a)
				table.insert(hops, { part = part, at = HugeFx.level(at), size = size, turn = a * 6 })
			end
		end
		if cracks then -- as soon as the red ring is there they run out under it
			local run = math.clamp((t + WARN) / (WARN - 0.3), 0, 1)
			HugeFx.split(cracks, if t < 0 then 0.25 * soft(run / 0.15) + 0.75 * run ^ 1.3 else 1, if t < 0 then 0 else soft(span(t, long + 2, long + LAST - 0.4)))
			local size = gulp * 3.3 * over(math.clamp(t / 0.1, 0, 1), 1)
			hole.Size = V(math.max(0.1, size), 0.05, math.max(0.1, size))
			torn.Transparency = if t < 0 then 1 else soft(span(t, long + 2, long + LAST - 0.4))
		end
		-- It knocks from below, sooner and harder each time, and everything on top of it is thrown up. Then it holds its breath
		local knock, lift, hard = 0, 0, 0
		for i, when in KNOCKS do
			local next_ = KNOCKS[i + 1] or -0.22
			if t >= when and t < next_ then
				knock, hard = (t - when) / (next_ - when), i / #KNOCKS
				lift = math.sin(knock * math.pi)
			end
		end
		for i, one in hops do
			if t >= 0 then
				one.part.Transparency = 1
			else
				local high = if calm then 0.3 * lift * hard else lift * (1.2 + 6.2 * hard * hard) * (0.4 + 0.6 * (i * 3 % 5) / 4) * scale
				one.part.CFrame = CFrame.new(one.at + UP * (one.size * 0.3 + high)) * CFrame.Angles(high * 0.35, one.turn + high * 0.2, high * 0.2)
				one.part.Transparency = if t < KNOCKS[1] then 1 else 0
			end
		end
		if plates and t < 0 then -- still in the floor: nothing may stand between anybody and the ring
			HugeFx.open(plates, here, function()
				return -0.8
			end)
		end
		for i, when in KNOCKS do
			GearFx.beat(cast, t, when, "Knock" .. i, function()
				HugeFx.crumbs(cast, soil, CFrame.new(low + UP), 3 + i * 2, 0.9 * scale, 18 + 6 * i, 55, 1)
				if i > 2 then
					HugeFx.dust(cast, soil, low, gulp * 0.95, 5, (2.6 + 0.5 * i) * scale, 6)
				end
			end)
		end
		-- The break
		if t >= 0 and not waves and t < long then
			waves = jets(cast, soil, JETS, gulp * 0.62, scale)
			clods = HugeFx.clods(cast, soil, 14, low + UP, gulp * 0.5, 30, 62 * scale, 3.1 * scale, way * 4)
			pours = {}
			for i = 1, HugeFx.some(#POURS) do
				pours[i] = HugeFx.pour(cast, soil, POURS[i][3] * scale)
				pattered[i] = 0
			end
		end
		GearFx.beat(cast, t, 0, "Up", function()
			HugeFx.dust(cast, soil, low, gulp * 1.15, 12, 9.5 * scale, 26)
			HugeFx.crumbs(cast, soil, CFrame.new(low + UP * 2), 26, 1.1 * scale, 74, 34, 2)
		end)
		if waves then
			HugeFx.open(plates, here, function(one)
				return HugeFx.settle(t, one, long + 1.6, calm)
			end)
			for _, jet in waves do
				HugeFx.spout(jet, here, t)
			end
			HugeFx.fly(clods, t)
			for i, pour in pours do -- it runs off whatever is up there right now
				local row = POURS[i]
				local joint = rig.joints[row[1]]
				local at = joint and joint.frame.Position or arc.from
				local age = t - row[2]
				local floor = arc.from.Y + (arc.to.Y - arc.from.Y) * span(t, 0, long)
				local top = at - UP * (if i < 3 then 2 else 7) * scale
				local high = top.Y - floor
				local share = span(age, 0.1, 0.24) * (1 - span(age, 0.9, long - 0.1)) * (if joint and high > 3 and at.Y > -400 then 1 else 0)
				local foot = V(top.X, floor + math.max(0.2, high * 0.18 * span(age, 1, long)), top.Z) - way * math.min(high * 0.22, 6)
				foot = top:Lerp(foot, out(span(age, 0.1, 0.5), 2))
				HugeFx.run(pour, top, foot, share, -way * 0.2)
				if share > 0.3 and age > 0.45 and t > pattered[i] then
					pattered[i] = t + 0.26
					HugeFx.crumbs(cast, soil, CFrame.new(foot + UP * 0.4), 2, 0.8 * scale, 20, 50, 0.6)
				end
			end
		end
		-- The splash
		if t >= long and not wall then
			pit, pitted = HugeFx.hole(cast, far)
			wall = HugeFx.plates(cast, land, 6, dive * 0.9)
			crown = jets(cast, land, CROWN, dive * 0.85, scale)
			thrown = HugeFx.clods(cast, land, 9, far + UP, dive * 0.6, 26, 40 * scale, 2.3 * scale, way * 12)
		end
		GearFx.beat(cast, t, long, "Down", function()
			HugeFx.dust(cast, land, arc.to + way * 2, dive * 1.2, 11, 8.5 * scale, 24)
			HugeFx.crumbs(cast, land, CFrame.new(arc.to + UP * 2), 18, 0.9 * scale, 52, 46, 1.5)
		end)
		if wall then
			local u = t - long
			local size = dive * 3.1 * over(math.min(1, u / 0.12), 1)
			pit.Size, pitted.Transparency = V(size, 0.05, size), soft(span(u, LAST - 1.8, LAST - 0.3))
			HugeFx.open(wall, there, function(one)
				return 0.8 * HugeFx.settle(u, one, 2.4, calm)
			end)
			for _, jet in crown do
				HugeFx.spout(jet, there, u)
			end
			HugeFx.fly(thrown, u)
			if u > 2.1 and not pebble then -- one came down last
				local part = GearFx.part(cast, "Pebble", Vector3.one * 1.3 * scale, land.dark, land.loose, "WedgePart")
				pebble = { HugeFx.clod(cast, part, arc.to + way * dive * 1.05 + UP * 26, V(0, 0, 0) + UP:Cross(way) * 1.5, arc.to.Y, 0.9, 3) }
			end
			if pebble then
				HugeFx.fly(pebble, u - 2.1)
				GearFx.beat(cast, u, 2.1 + pebble[1].lands, "Plop", function()
					local at = arc.to + way * dive * 1.05
					HugeFx.dust(cast, land, at, 0.6, 3, 2.4 * scale, 5)
				end)
			end
		end
	end)
end

function HugeFxWorm.gone(now: any)
	GearFx.stop(name(now, "Wake"))
	GearFx.stop(name(now, "Leap"))
	now.own.wake = nil
end

return HugeFxWorm
