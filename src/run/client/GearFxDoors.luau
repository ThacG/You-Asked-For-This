--!strict
-- The revolving doors, see vfx/GearDoors/BRIEF.md. Both hang on one unseen part in workspace.GearWorld, so whoever comes later sees them turn as
-- well. Moment 0 is when they open. Both do everything at the same time, because that says better than any word that they belong together. Who
-- goes through only the server says, and GearController turns the view of whoever comes out.
local Players = game:GetService("Players")

local Client = script.Parent
local Boss = require(Client:WaitForChild("GearFxBoss"))
local Fx = require(Client:WaitForChild("GearFx"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxDoors = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local WOOD, BRASS, BLUE, VIOLET, LILAC, SHADOW = Color3.fromHex("5A2E22"), Color3.fromHex("C9953A"), Color3.fromHex("1FA4FF"), Color3.fromHex("7B36D9"), Color3.fromHex("B98CFF"), Color3.fromHex("35186B")
local GLOW = Color3.fromHex("0E56E8") -- shining things come out brighter and greener than their colour, and mint is the way home
local BEGINS = 0.72 -- seconds between the press and doors that turn
local LANDS, BUILDS, BREATH = -0.6, -0.56, -0.12
local RISES = 7.4 -- where the canopy begins, as it was modelled
local CRUISE = 1.5 -- how fast they turn when nobody goes through, in radians a second
local SLOW = 1.5 -- the last seconds
local GONE = 2.5 -- seconds after their time until the shoe is gone
local OUT = 5.6 -- from the middle of a door to where somebody comes out
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxDoors.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxDoors.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

type Chunk = { part: BasePart, from: Vector3, to: Vector3, turn: number }
type Door = {
	at: Vector3, face: Vector3, stands: CFrame, wall: CFrame?, rubble: Fx.Model?, foot: Fx.Model, canopy: Fx.Model, sides: { Fx.Model }, panes: { Fx.Model }, wings: { Fx.Model }, seam: Fx.Model, hub: Fx.Model, whirls: { Fx.Model },
	glass: { BasePart }, blur: BasePart, blurred: Decal, slabs: { Fx.Slab }, chunks: { Chunk }, light: PointLight, mouth: Attachment, turn: number, fast: number, laid: boolean, still: boolean,
}
type Pair = { cast: Fx.Cast, name: string, at: Vector3, to: Vector3, begins: number, stops: number, part: BasePart?, doors: { Door }, over: { at: number, flat: boolean }? }
local pairs_: { [string]: Pair } = {}

local function key(at: Vector3): string
	return `Doors {math.round(at.X)} {math.round(at.Y)} {math.round(at.Z)}`
end

local function papers(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, wide: number, life: NumberRange, falls: number)
	Fx.throw(Fx.spot(cast, at), "PaperTurn", count, { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, wide * 0.7), Speed = speed, Drag = if falls > 0 then 1.6 else 0, Acceleration = UP * -falls, Lifetime = life, Size = S({ K(0, 0.5), K(0.2, 1.5, 0.35), K(0.8, 1.2, 0.3), K(1, 0.1) }) })
end
local function strokes(cast: Fx.Cast, at: CFrame, count: number, art: string, speed: NumberRange, wide: number, size: number)
	Fx.throw(Fx.spot(cast, at), art, count, { LightInfluence = 0.15, EmissionDirection = Enum.NormalId.Front, Orientation = Enum.ParticleOrientation.VelocityParallel, SpreadAngle = Vector2.new(wide, wide), Speed = speed, Lifetime = N(0.16, 0.28), Size = Fx.swell(size * 0.4, size, size * 0.7, 0.4), ZOffset = 1.5, Transparency = Fx.fade(0, 0.6) })
end

-- What is drawn in from the floor in front of a door, and what comes out of the other one.
local function sucks(cast: Fx.Cast, door: Door, count: number)
	local middle = door.stands * V(0, 3.8, 0)
	for i = 1, count do
		local turn = (i / count - 0.5) * 2.2
		local from = door.stands * CF(5.4 * math.sin(turn), 0.9 + 4.6 * roll(i, cast.seed), -6.5 * math.cos(turn))
		local goes = CFrame.lookAt(from.Position, middle)
		papers(cast, goes, 1, N(24, 30), 4, N(0.22, 0.28), 0)
		if i % 2 == 0 then
			strokes(cast, goes, 1, "SlideBend", N(20, 26), 6, 2.6)
		end
	end
end
local function spits(cast: Fx.Cast, door: Door, count: number)
	local mouth = door.stands * CF(0, 4, -2.4) * A(0.12, 0, 0)
	papers(cast, mouth, count, N(13, 34), 26, N(0.9, 1.7), 15)
	strokes(cast, mouth, math.ceil(count / 2), "SlideStroke", N(22, 32), 24, 2.8)
end

local function start(name: string, given: { at: Vector3, face: Vector3, to: Vector3, turn: Vector3, pressed: number, begins: number, stops: number, by: number, part: BasePart? }): Pair
	local calm, heard = Fx.calm(), GearFxDoors.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local pace = math.max(0.2, given.begins - given.pressed) / BEGINS
	local me = Players.LocalPlayer
	local mine = me ~= nil and given.by == me.UserId
	local pair: Pair = nil :: any
	local cast: Fx.Cast
	local home: Model
	local hand: Vector3? = nil
	local shoe: Fx.Model

	local function bring(model: string, size: Vector3, middle: Vector3, color: Color3, apart: boolean?): Fx.Model
		local new = Fx.model(cast, model) or Fx.plain(cast, { { "Bit", size, middle, color } }, size)
		if #new.pieces == 1 and not new.pieces[1].centre then -- a stand-in hangs round the same origin
			new.pieces[1].centre = middle
		end
		for _, piece in new.pieces do
			piece.part.CastShadow = not apart
			if not apart then
				piece.part.Parent = home
			end
		end
		Fx.hide(new)
		return new
	end

	-- The wall that it stands in has given way round it.
	local function broken(stands: CFrame, face: Vector3): ({ Chunk }, CFrame?)
		local hit = Fx.ray(stands * V(0, 5, 0), -face * 4.5)
		local list: { Chunk } = {}
		local wall = hit and hit.Instance
		if not hit or not wall or math.abs(hit.Normal.Y) > 0.35 then
			return list, nil
		end
		local color, material = (wall :: any).Color or Color3.fromHex("CDBFA6"), hit.Material or Enum.Material.Concrete
		if wall.ClassName == "Terrain" then
			color = workspace.Terrain:GetMaterialColor(hit.Material)
		end
		local plane = CFrame.lookAlong(stands.Position - face * ((stands.Position - hit.Position):Dot(face)), face)
		for i = 1, if lite then 0 else 5 do -- pieces of it that jump out when the doors jerk, and stay on the floor
			local a, b = roll(i, 3 + stands.X), roll(i, 11 + stands.Z)
			local side = if i % 2 == 0 then 1 else -1
			local part = Fx.part(cast, "Chunk", V(0.7 + 0.7 * a, 0.5 + 0.4 * b, 0.6 + 0.5 * b), color:Lerp(Color3.new(1, 1, 1), 0.08), material, if i % 2 == 0 then "WedgePart" else "Part")
			part.CastShadow, part.Transparency, part.Parent = true, 1, home
			table.insert(list, { part = part, from = plane * V(side * (3.6 + a), 4 + 6 * b, -0.8), to = stands * V(side * (4.5 + 2 * a), 0.25, -0.4 - 3.4 * b), turn = 8 * a })
		end
		return list, plane
	end

	local function raise(at: Vector3, face: Vector3): Door
		local stands = CFrame.lookAlong(at, face)
		local chunks, wall = broken(stands, face)
		local door: Door = { at = at, face = face, stands = stands, turn = math.pi / 4, fast = 0, laid = false, still = false, glass = {}, slabs = {}, chunks = chunks, wall = wall } :: any
		if wall then
			door.rubble = bring("GearDoorsRubble", V(10.4, 11.6, 0.8), V(0, 5.8, -0.4), Color3.fromHex("CDBFA6"))
		end
		door.foot = bring("GearDoorsFoot", V(7.6, 0.4, 7.6), V(0, 0.2, 0), BRASS)
		door.canopy = bring("GearDoorsCanopy", V(8, 1.6, 8), V(0, 8.2, 0), WOOD)
		door.sides = { bring("GearDoorsSide", V(1, 7, 5), V(-3.2, 3.9, 0), WOOD), bring("GearDoorsSide", V(1, 7, 5), V(-3.2, 3.9, 0), WOOD) }
		door.wings = { bring("GearDoorsWings", V(6.2, 7, 0.3), V(0, 3.9, 0), WOOD), bring("GearDoorsWings", V(6.2, 7, 0.3), V(0, 3.9, 0), WOOD) }
		door.hub = bring("GearDoorsHub", V(2, 0.6, 2), V(0, 0.3, 0), BRASS)
		door.seam = bring("GearDoorsSeam", V(7.6, 0.1, 7.6), V(0, 0.35, 0), BLUE, true)
		for _, piece in door.seam.pieces do
			piece.part.Material, piece.part.Color = Enum.Material.Neon, GLOW
			if piece.part:IsA("MeshPart") then
				(piece.part :: any).TextureID = "" -- or it would glow in the colours of its picture
			end
		end
		door.whirls, door.panes = {}, {}
		for i = 1, if door.wall then 1 else 2 do
			door.whirls[i] = bring("GearDoorsWhirl", V(5.9, 6.6, 0.3), Vector3.zero, VIOLET, true)
		end
		for i = 1, if lite then 0 else 2 do
			door.panes[i] = bring("GearDoorsPane", V(0.1, 4.5, 4.8), V(-3.5, 4.8, 0), Color3.fromHex("D8D2F0"), true)
		end
		for i = 1, if lite then 0 else 4 do
			local glass = Fx.part(cast, "Glass", V(2.1, 5.5, 0.1), Color3.fromHex("CFC4F0"), Enum.Material.SmoothPlastic)
			glass.Transparency = 1
			door.glass[i] = glass
		end
		door.blur = Fx.part(cast, "Blur", V(6.5, 6.5, 0.05), Color3.new(1, 1, 1), Enum.Material.Fabric)
		door.blur.Transparency = 1
		door.blurred = Fx.picture(door.blur, "DoorsSpin", Enum.NormalId.Front)
		door.mouth = Fx.spot(cast, stands * CF(0, 4.5, -4.6))
		door.light = Fx.light(cast, LILAC, 26)
		door.light.Parent = door.mouth
		if not calm then
			door.slabs = Fx.slabs(cast, Fx.ground(at + face * 5), if lite then 5 else 9, 3.55, math.atan2(-face.X, -face.Z))
			for _, slab in door.slabs do
				slab.high *= 0.6
				slab.part.Size *= V(1, 0.6, 1)
			end
		end
		return door
	end

	-- One door for this frame. u: until they open, at their own pace. s: until their time is over, below 0. o: since then
	local function draw(door: Door, i: number, t: number, dt: number, u: number, s: number, o: number, flat: boolean)
		local stands = door.stands
		-- Its hub: the one flies from the hand, the other falls from nowhere, and both spin like coins
		if u < BUILDS + 0.1 then
			local v = span(u, -BEGINS, LANDS)
			hand = hand or GearFxDoors.Hand(given.by) or door.at + UP * 4
			local from = if i == 1 then hand :: Vector3 else door.at + UP * 9
			local rest = span(u, LANDS - 0.05, BUILDS + 0.06)
			local tilt = if calm then 0 else 1.25 * (1 - rest) ^ 0.7
			local place = from:Lerp(door.at, v) + UP * ((if i == 1 then 7 * v * (1 - v) else 0) + math.sin(tilt) * 0.9)
			Fx.set(door.hub, CF(place) * A(0, u * 46, 0) * A(tilt, 0, 0), Vector3.one * (0.55 + 0.45 * v), 0)
		elseif u < 0 then
			Fx.hide(door.hub)
		end
		if u < BUILDS and o < 0 then
			return
		end
		-- The screw that it rises on, and goes back down on
		local x = o - (if flat then 0.14 else 0.1)
		local up = if o >= 0 then 1 - soft(span(x, 0.18, 0.42)) elseif calm then soft(span(u, BUILDS, -0.15)) else over(span(u, BUILDS, -0.2), 1.3)
		local squash = if o >= 0 and flat then 1 - 0.55 * out(o / 0.09) else 1
		up = math.max(0.02, up * squash)
		local twist = if calm then 0 elseif o >= 0 then 5 * span(x, 0.16, 0.44) ^ 2 else 7 * (1 - out(span(u, BUILDS, -0.2), 2))
		local wide = if o >= 0 then 1 - soft(span(x, 0.34, 0.5)) elseif calm then soft(span(u, BUILDS, -0.3)) else 0.25 + 0.75 * over(span(u, BUILDS, BUILDS + 0.14), 2)
		local there = wide > 0.02
		local jolt = if calm then 0 else 0.09 * math.exp(-math.max(0, t) * 9) * math.sin(t * 60) * (if t >= 0 then 1 else 0)
		local base = stands * A(0, 0, 0.35 * jolt)
		local moves = t < 1.2 or o >= 0 or not door.laid -- what stands still is not touched in every frame
		door.laid = true
		if moves then
			Fx.set(door.foot, base * A(0, twist, 0), V(wide, 1, wide), if there then 0 else 1)
			Fx.set(door.seam, base * A(0, -twist, 0), V(wide, math.max(0.05, up), wide), if there then 0 else 1)
			local top = base * CF(0, RISES * (up - 1), 0)
			if door.canopy.pieces[1] then
				local lid = math.clamp(wide * 1.15, 0, 1)
				Fx.set(door.canopy, top * CF(0, RISES * (1 - (if flat and o >= 0 then squash else 1)), 0) * A(0, twist, 0), V(lid, if flat and o >= 0 then squash else 1, lid), if there then 0 else 1)
			end
			for j, side in door.sides do
				local when = -0.44 + 0.08 * j
				local grows = if o >= 0 then 1 - soft(span(x, 0.02 + 0.05 * j, 0.2 + 0.05 * j)) elseif calm then up else over(span(u, when, when + 0.16), 1.6)
				local clear = if grows < 0.03 then 1 else 0
				local place = base * A(0, if j == 1 then 0 else math.pi, 0)
				grows = math.min(grows, if o >= 0 then up + 0.02 else 2)
				Fx.set(side, place, V(1, math.max(0.02, grows), 1), clear)
				local pane = door.panes[j]
				if pane then
					Fx.set(pane, place, V(1, math.max(0.02, grows), 1), if clear == 1 then 1 else 0.66)
				end
			end
		end
		-- The wings: folded into one, then a cross, still for a breath, and then they turn
		local slows = if calm then 1 else 1 - soft(span(s, -SLOW, -0.1))
		local cruise = (if calm then 0.5 else CRUISE) * slows
		if t >= 0 and o < 0 then
			door.fast += (cruise - door.fast) * (1 - math.exp(-2.6 * dt))
			door.turn += door.fast * dt
		end
		local fans = if o >= 0 then 1 - soft(span(x, -0.04, 0.1)) elseif calm then 1 else over(span(u, -0.27, BREATH), 2.2)
		local reach = if o >= 0 then 1 - 0.9 * soft(span(x, 0.06, 0.2)) elseif calm then wide else 0.12 + 0.88 * over(span(u, -0.36, -0.2), 1.8)
		local seen = there and (calm or u > -0.42)
		for j, wing in door.wings do
			local a = door.turn + twist + (if j == 2 then math.pi / 2 * fans else 0)
			local place = base * A(0, a, 0)
			Fx.set(wing, place, V(reach, up, if reach < 0.5 then 0.7 else 1), if seen then 0 else 1)
			for side = 0, 1 do
				local glass = door.glass[j * 2 - 1 + side]
				if glass then
					glass.Size = V(2.1 * reach, 5.5 * up, 0.1)
					glass.CFrame = place * CF((if side == 0 then 1.69 else -1.69) * reach, 3.91 * up, 0)
					-- Dark while it holds its breath, then only a hint
					glass.Color = Color3.fromHex("CFC4F0"):Lerp(Color3.fromHex("1A1330"), if t < 0 then soft(span(u, -0.2, BREATH)) else 1 - soft(t / 0.12))
					glass.Transparency = if seen then (if t < 0 then 0.78 - 0.55 * soft(span(u, -0.2, BREATH)) else 0.23 + 0.55 * soft(t / 0.12)) else 1
				end
			end
		end
		-- The shadow that is wound up between them
		local wound = if t < 0 then 0 elseif o >= 0 then 1 - soft(span(o, 0, 0.14)) elseif calm then soft(t / 0.3) else over(span(t, 0, 0.17), 3.2)
		wound *= 0.62 + 0.38 * slows
		local pulse = if calm then 1 else 1 + 0.06 * math.clamp(door.fast / 8, 0, 1) + 0.014 * math.sin(t * 5)
		for j, whirl in door.whirls do
			local place = base * CF(0, 3.95 * math.min(1, up), 0) * A(0, if j == 2 then math.pi else 0, 0) * CF(0, 0, if door.wall then 0.9 else 0.1) * A(0, 0, -(door.turn * 1.5))
			Fx.set(whirl, place, V(wound * pulse * 0.98, wound * pulse * 0.98, math.min(1.1, wound)), if wound < 0.03 then 1 else 0)
		end
		local quick = math.clamp((door.fast - 2.5) / 9, 0, 1)
		door.blur.CFrame = base * CF(0, 3.95, -1.9) * A(0, 0, -door.turn * 1.3)
		door.blurred.Transparency = if calm or o >= 0 then 1 else 1 - 0.85 * quick
		-- Floor and wall give way. Once they have come to rest nobody has to move them
		if moves then
			local falls = if o >= 0 then 1 - soft(span(x, 0.3, 0.48)) else 1
			Fx.heave(door.slabs, CF(door.at), function(slab)
				return (if t < 0 then 0 else keys(t - slab.late, { 0, 0, 0.06, 1.15, 0.2, 0.62, 0.3, 0.7, 0.42, 0.66 })) * falls
			end, 0)
			if door.rubble then -- it is pushed out of the wall while the door rises, and jumps when it jerks
				local w = span(u, -0.5, -0.24)
				local comes = (if calm then soft(w) else over(w, 2.2)) * falls
				local kick = if calm or t < 0 then 0 else 0.35 * keys(t, { 0, 0, 0.05, 1, 0.16, 0.2, 0.24, 0 })
				Fx.set(door.rubble, (door.wall :: CFrame) * CF(0, 0, -kick), V(0.8 + 0.2 * comes, (0.8 + 0.2 * comes) * (if o >= 0 then falls else 1), math.max(0.02, comes)), if comes < 0.03 then 1 else 0)
			end
			for _, chunk in door.chunks do
				local v = span(t, 0, 0.42 + 0.03 * chunk.turn)
				local there_ = chunk.from:Lerp(chunk.to, v)
				chunk.part.Transparency = if t < 0 or falls < 0.03 then 1 else 0
				chunk.part.CFrame = CF(V(there_.X, chunk.from.Y + (chunk.to.Y - chunk.from.Y) * v * v + 5 * v * (1 - v) - (1 - falls) * 0.9, there_.Z)) * A(chunk.turn * v, chunk.turn, 6 * v * (1 - v))
			end
		end
		-- Its light
		local hit = if Fx.flashes() then keys(t, { 0, 3.4, 0.06, 2.2, 0.2, 1.1, 0.4, 0 }) else 0
		door.light.Brightness = if t < 0 then 0.5 * up else (0.6 * Fx.dim() + hit + 0.9 * quick * Fx.dim()) * slows * (if o >= 0 then 1 - span(o, 0, 0.3) else 1)
		door.light.Enabled = not calm and (not lite or i == 1) and door.light.Brightness > 0.02
	end

	cast = Fx.start(name, given.begins, given.stops - given.begins + 2, function(t, dt)
		if not home then
			home = Instance.new("Model")
			home.Name, home.Parent = "Doors", cast.folder
			local line = Instance.new("Highlight") -- drawn in ink
			line.FillColor, line.FillTransparency, line.OutlineColor, line.OutlineTransparency = Color3.fromHex("FFC890"), 0.94, Color3.fromHex("1A1114"), 0.15
			line.DepthMode, line.Adornee, line.Parent = Enum.HighlightDepthMode.Occluded, home, home
			shoe = bring("GearDoorsShoe", V(1, 0.8, 2), V(0, 0.4, 0), WOOD)
			pair.doors = { raise(given.at, given.face), raise(given.to, given.turn) }
		end
		local u = if t < 0 then t / pace else t
		local ends = pair.over
		local o = if ends then t - ends.at else -1
		local s = if ends then 0 else t - (pair.stops - pair.begins)
		local x = o - (if ends and ends.flat then 0.14 else 0.1)
		Fx.beat(cast, u, -0.66, "clink", function()
			heard("DoClink", given.at, 0.7, 55)
			heard("DoClink", given.to, 0.5, 45)
		end)
		Fx.beat(cast, u, BUILDS, "builds", function()
			heard("DoBuild", given.at, 0.8, 70)
			heard("DoBuild", given.to, 0.6, 60)
		end)
		for i, when in { -0.5, -0.33 } do
			Fx.beat(cast, u, when, `dust{i}`, function()
				for _, door in if calm then {} else pair.doors do
					for side = -1, 1, 2 do
						Fx.throw(Fx.spot(cast, door.stands * CF(3.6 * side, 0.7, -2) * A(0, -side * 1.1, 0)), "SlidePuff", if lite then 1 else 2, { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(30, 8), Speed = N(6, 13), Drag = 3, Lifetime = N(0.35, 0.65), Size = Fx.swell(0.6, 2.2, 1.7, 0.3), Transparency = Fx.fade(0, 0.6) })
					end
				end
			end)
		end
		Fx.beat(cast, t, 0, "opens", function()
			heard("DoOpen", given.at, 1, 95)
			heard("DoOpen", given.to, 0.8, 80)
			for i, door in pair.doors do
				door.fast = if calm then 0.5 else 17
				if not calm then
					if i == 1 then
						sucks(cast, door, if lite then 3 else 8)
					else
						spits(cast, door, if lite then 4 else 10)
					end
				end
			end
		end)
		if t >= 0 and t < 0.3 and (mine or (given.at - workspace.CurrentCamera.CFrame.Position).Magnitude < 30) then
			Fx.push(-4 * (1 - t / 0.3), 0)
		end
		if t > 0.6 and s < -SLOW and not lite then -- now and then the draught takes a sheet through
			local n = math.floor(t / 1.3)
			Fx.beat(cast, t, n * 1.3, `sheet{n}`, function()
				sucks(cast, pair.doors[n % 2 + 1], 1)
				spits(cast, pair.doors[2 - n % 2], 1)
			end)
		end
		Fx.beat(cast, s, -SLOW, "slows", function()
			heard("DoSlow", given.at, 0.7, 60)
			heard("DoSlow", given.to, 0.5, 50)
		end)
		for i, door in pair.doors do
			if not door.still then
				draw(door, i, t, dt, u, s, o, ends ~= nil and ends.flat)
				door.still = x > 0.6 -- all of it is gone
			end
		end
		if not ends then
			return
		end
		Fx.beat(cast, o, 0, "folds", function()
			heard("DoFold", given.at, 0.8, 65)
			heard("DoFold", given.to, 0.6, 55)
		end)
		Fx.beat(cast, x, 0.46, "shuts", function()
			for _, door in if calm then {} else pair.doors do
				Fx.throw(Fx.spot(cast, CF(door.at + UP * 0.6)), "SlidePuff", if lite then 2 else 5, { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(180, 6), Speed = N(7, 14), Drag = 3, Lifetime = N(0.35, 0.6), Size = Fx.swell(0.6, 2.1, 1.6, 0.3), Transparency = Fx.fade(0, 0.55) })
			end
		end)
		-- It has kept something: one shoe, and it lands on its sole
		local w = x - 0.48
		if w < 0 then
			Fx.hide(shoe)
			return
		end
		local stands = pair.doors[1].stands
		local flies = span(w, 0, 0.52)
		local goes = 1 - soft(span(w, 1.6, 1.85))
		local high = if calm then 0 else 17 * flies * (1 - flies) + keys(w, { 0.52, 0, 0.6, 0.5, 0.68, 0 })
		local lands = if calm then 1 else keys(w, { 0.5, 1, 0.54, 0.62, 0.62, 1.15, 0.7, 0.9, 0.78, 1 })
		local wobble = if calm or w < 0.52 then 0 else 0.3 * math.exp(-(w - 0.52) * 6) * math.sin((w - 0.52) * 26)
		local size = 1.5 * goes * (if calm then soft(w / 0.2) else over(span(w, 0, 0.14), 2))
		local spot = stands * CF(0.9 * flies, 0.02 + high, -4.2 * flies) * A(0, 2.4, 0) * A(if calm then 0 else (1 - flies) * -12, 0, wobble)
		Fx.set(shoe, spot, V(2 - lands, lands, 2 - lands) * math.max(0.01, size), if size < 0.03 then 1 else 0)
		Fx.beat(cast, w, 0, "spits", function()
			heard("DoSpit", given.at, 0.7, 55)
		end)
		Fx.beat(cast, w, 0.52, "shoe", function()
			heard("DoShoe", given.at, 0.7, 50)
			if not calm then
				Fx.throw(Fx.spot(cast, CF(spot.Position + UP * 0.3)), "SlidePuff", 3, { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(180, 6), Speed = N(3, 6), Lifetime = N(0.3, 0.45), Size = Fx.swell(0.3, 0.95, 0.7, 0.2), Transparency = Fx.fade(0, 0.5) })
			end
		end)
	end)
	pair = { cast = cast, name = name, at = given.at, to = given.to, begins = given.begins, stops = given.stops, part = given.part, doors = {}, over = nil }
	pairs_[name] = pair
	table.insert(cast.undo, function()
		if pairs_[name] == pair then
			pairs_[name] = nil
		end
	end)
	return pair
end

local function flat(way: any, other: Vector3): Vector3
	local level = (way or other) * FLAT
	return if level.Magnitude > 0.05 then level.Unit else other
end

function GearFxDoors.Cast(event: any)
	local at, to = event.at :: Vector3, event.to :: Vector3?
	if not to or Fx.far(at) and Fx.far(to) or pairs_[key(at)] then
		return
	end
	start(key(at), { at = at, face = flat(event.face, Vector3.zAxis), to = to, turn = flat(event.turn, Vector3.zAxis), pressed = event.from or event.when - BEGINS, begins = event.when, stops = event.stops or event.when + 25, by = event.by })
end

local finished: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function GearFxDoors.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for name, pair in pairs_ do
		local part = pair.part
		if part and not part.Parent and not pair.over then
			pair.part = nil
			task.delay(0.4, function() -- the word that it is over may come a moment after the part is gone
				if pairs_[name] == pair and not pair.over then
					Fx.stop(name)
				end
			end)
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		local till, to = part:GetAttribute("Until") :: number?, part:GetAttribute("To") :: Vector3?
		if part.Name == "Doors" and till and to and not finished[part :: BasePart] then
			local at = (part :: BasePart).CFrame
			local pair = pairs_[key(at.Position)]
			if pair then
				pair.part = part :: BasePart
			elseif till > clock and not (Fx.far(at.Position) and Fx.far(to)) then
				start(key(at.Position), { at = at.Position, face = flat(at.LookVector, Vector3.zAxis), to = to, turn = flat(part:GetAttribute("Turn"), Vector3.zAxis), pressed = part:GetAttribute("From") or clock, begins = part:GetAttribute("Begins") or clock, stops = till, by = part:GetAttribute("By") or 0, part = part :: BasePart })
			end
		end
	end
end

function GearFxDoors.Off(event: any)
	local pair = pairs_[key(event.at)]
	if not pair or pair.over then
		return
	end
	if pair.part then
		finished[pair.part] = true
	end
	local t = workspace:GetServerTimeNow() - pair.begins
	if t < 0 or #pair.doors == 0 then -- it never stood there
		Fx.stop(pair.name)
		return
	end
	pair.over = { at = t, flat = event.flat == true }
	pair.cast.ends = t + GONE
end

-- Somebody goes through --------------------------------------------------------------------------------------------------------------------------------

function GearFxDoors.Through(event: any)
	GearFxDoors.Pass(event, "DoGo", "DoOut")
end

-- Also for the staff entrance, which has sounds of its own.
function GearFxDoors.Pass(event: any, goes: string, comes: string)
	local from, to = event.at :: Vector3, event.to :: Vector3?
	if not to or Fx.far(from) and Fx.far(to) then
		return
	end
	local calm = Fx.calm()
	local pair = pairs_[key(from)] or pairs_[key(to)]
	local enters, leaves = CFrame.lookAlong(from, flat(event.face, Vector3.zAxis)), CFrame.lookAlong(to, flat(event.turn, Vector3.zAxis))
	for _, door in if pair and not calm then pair.doors else {} do -- both whirl as fast as they can
		door.fast = math.max(door.fast, 19)
	end
	local heard = GearFxDoors.Sound
	heard(goes, from, 0.9, 70)
	heard(comes, to, 0.9, 70)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	local me = Players.LocalPlayer
	local mine = event.who ~= nil and me ~= nil and me.UserId == event.who
	local big = if root then math.clamp(root.Size.Y / 5.5, 0.6, 1.6) else 1
	local cut: Fx.Model?
	local covers = nil :: ((number) -> ())?
	local cast: Fx.Cast
	cast = Fx.start(`Through {if event.who then event.who elseif body then Fx.id(body) else `thing {event.thing or 0}`}`, event.when, 1.2, function(t)
		if covers then
			covers(t)
		end
		if cut then -- what is left of them for a moment: a long shadow that the door swallows
			local v = span(t, 0, 0.2)
			Fx.set(cut, enters * CF(0, 1.1 + 1.8 * v, -4.2 * (1 - v)) * CF(0, 2.2, 0) * A(1.35 * out(v), 0, 1.3 * v * v) * CF(0, -2.6 * big, 0), V(1 - 0.75 * v, 1.1 - 0.55 * v, 1 - 0.5 * v) * big, if v >= 1 then 1 else 0)
		end
		if body and not calm and body.Parent then -- and a monster does not know where it is
			local axis = leaves.LookVector
			local dizzy = soft(span(t, 0, 0.15)) * (1 - soft(span(t, 0.9, 1.2)))
			Fx.Tugs[body] = CF(UP * 0.5 * math.abs(math.sin(t * 9)) * dizzy) * CFrame.fromAxisAngle(axis, 0.26 * dizzy * math.sin(t * 8)) * CFrame.fromAxisAngle(UP, 1.1 * dizzy * math.sin(t * 4.5))
		end
	end)
	if body then
		table.insert(cast.undo, function()
			Fx.Tugs[body] = nil
		end)
	end
	if mine then
		covers = Swap.Wipe(cast)
	end
	if calm then
		return
	end
	if not mine and not event.thing then
		cut = Fx.plain(cast, { -- a shadow of somebody, in blocks like everybody here
			{ "Head", V(1.2, 1.2, 1.2), V(0, 4.6, 0), SHADOW }, { "Body", V(2, 2, 1), V(0, 3, 0), SHADOW },
			{ "Arm", V(0.9, 2, 0.9), V(-1.45, 4.4, 0), SHADOW }, { "Arm", V(0.9, 2, 0.9), V(1.45, 4.4, 0), SHADOW },
			{ "Leg", V(0.95, 2, 0.95), V(-0.5, 1, 0), SHADOW }, { "Leg", V(0.95, 2, 0.95), V(0.5, 1, 0), SHADOW },
		}, V(3.8, 5.2, 1))
	end
	local lite = Fx.few(10) < 7 or event.thing ~= nil
	sucks(cast, { stands = enters } :: any, if lite then 2 else 6)
	spits(cast, { stands = leaves } :: any, if mine then 2 elseif lite then 3 else 8) -- not all of it into the own eyes
	for side = -1, 1, 2 do
		strokes(cast, leaves * CF(2.4 * side, 4, -3) * A(0, -0.5 * side, 0), 2, "SlideBend", N(10, 16), 16, 3)
	end
	Fx.throw(Fx.spot(cast, leaves * CF(0, 0.8, -OUT + 1)), "SlidePuff", if lite then 2 else 5, { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(60, 8), Speed = N(9, 18), Drag = 3, Lifetime = N(0.35, 0.6), Size = Fx.swell(0.6, 2.2, 1.7, 0.3), Transparency = Fx.fade(0, 0.55) })
	if event.who and event.push and not mine then
		Boss.Bounce({ who = event.who, at = event.stands or to })
	end
	if body then
		local size = if root then math.clamp(root.Size.Y * 0.4, 2.2, 4.5) else 3
		local head = leaves * V(0, 0, -OUT) + UP * ((if root then root.Size.Y else 5) + 0.9)
		Fx.throw(Fx.spot(cast, CF(head)), "DoorsDizzy", 1, { LightInfluence = 0.15, Lifetime = N(1.15), RotSpeed = N(330), ZOffset = 2, Squash = S(-0.9), Size = S({ K(0, 0.3), K(0.12, size * 1.2), K(0.2, size), K(0.9, size), K(1, 0.3) }) })
	end
end

return GearFxDoors
