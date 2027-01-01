--!strict
-- What the big moments of the huge monsters share: the ground they tear up. Waves of earth, plates of floor that fold open like petals,
-- clods, earth that pours off something, low dust and the hole that stays. Everything has the colour of the ground that is really there.
-- The pictures are baked with Flare in vfx/HugeWorm, and each effect is a cast of GearFx, which also cleans up. Who uses it: HugeFxWorm,
-- HugeFxCyclops and HugeFxHouse, see the BRIEF.md of each in vfx. Only looks.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))

local HugeFx = {}

local V, S, K, N = Vector3.new, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, over, roll = GearFx.span, GearFx.soft, GearFx.over, GearFx.roll
HugeFx.FAR = 230 -- these are as big as houses, so they are drawn from farther away than anything else. Dust only as far as GearFx draws
-- A picture of a wave curls to one side. Seen from the other side it would curl inwards, so there is one for each. If Studio shows them the
-- wrong way round, this is the one place to turn them.
HugeFx.Turned = false

export type Cast = GearFx.Cast

function HugeFx.seen(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude < HugeFx.FAR
end
-- As many big pieces as this player's settings and device are good for.
function HugeFx.some(count: number): number
	return math.max(2, math.ceil(GearFx.few(count) * 0.5 + count * 0.5 - 0.01))
end

-- The ground ------------------------------------------------------------------------------------------------------------------------------------

-- top: what one walks on. light, mid, dark: what is under it, when it flies. dust: what stays in the air.
export type Soil = { top: Color3, material: Enum.Material, pictures: { Texture }, light: Color3, mid: Color3, dark: Color3, dust: Color3, loose: Enum.Material }
local EARTH, PLASTER, SNOW, WOOD = Color3.fromHex("A96C38"), Color3.fromHex("D9CCB4"), Color3.fromHex("F2F8FF"), Color3.fromHex("B98A58")
local CREAM = Color3.fromHex("FFF3DC")
local KINDS: { [string]: string } = {
	Grass = "Earth", LeafyGrass = "Earth", Mud = "Earth", Snow = "Snow", Glacier = "Snow", Ice = "Snow", Wood = "Wood", WoodPlanks = "Wood",
	Fabric = "Built", Carpet = "Built", SmoothPlastic = "Built", Plastic = "Built", Marble = "Built", Concrete = "Built", CeramicTiles = "Built", Metal = "Built", DiamondPlate = "Built", Granite = "Built", Plaster = "Built", Glass = "Built",
}

-- The colour of a place that is terrain. Its soils are slots, so the material alone does not say which one it is: Soils writes the colour of
-- each slot onto the terrain, and the voxel under the spot says its slot.
local function soilOf(at: Vector3, material: Enum.Material): Color3?
	local terrain = workspace.Terrain :: any
	local good, color = pcall(function(): Color3?
		local corner = V(math.floor(at.X / 4) * 4, math.floor((at.Y - 1) / 4) * 4, math.floor(at.Z / 4) * 4)
		local read = terrain:ReadVoxelChannels(Region3.new(corner, corner + Vector3.one * 4), 4, { "SolidMaterialIndex" })
		return terrain:GetAttribute(`Soil{read.SolidMaterialIndex[1][1][1]}`)
	end)
	if good and color then
		return color
	end
	local fine, tint = pcall(function(): Color3
		return terrain:GetMaterialColor(material)
	end)
	return if fine then tint else nil
end

function HugeFx.soil(at: Vector3): Soil
	local hit = GearFx.ray(at + UP * 3, UP * -12)
	local part, material = hit and hit.Instance, (hit and hit.Material or Enum.Material.Sand) :: Enum.Material
	local top, pictures = Color3.fromHex("D9A569"), {} :: { Texture }
	if part then
		top = (if part.ClassName == "Terrain" then soilOf(hit.Position, material) else part.Color) or top
		for _, item in part:GetChildren() do
			if item:IsA("Texture") and item.Face == Enum.NormalId.Top then
				table.insert(pictures, item)
			end
		end
	end
	local kind = KINDS[material.Name] or "Same"
	if kind == "Same" and top.G > top.R then -- ground that is green is overgrown
		kind = "Earth"
	end
	local hue, full, bright = top:ToHSV() -- in the air it is a little stronger than lying there, or it looks grey against the sky
	local rich = Color3.fromHSV(hue, math.min(1, full * 1.15), math.min(1, bright * 1.12))
	local mid = if kind == "Earth" then EARTH:Lerp(top, 0.12) elseif kind == "Snow" then SNOW:Lerp(top, 0.4) elseif kind == "Wood" then WOOD:Lerp(top, 0.4) elseif kind == "Built" then PLASTER:Lerp(top, 0.3) else rich
	local dark = if kind == "Snow" then mid:Lerp(Color3.fromHex("6F97C4"), 0.45) else mid:Lerp(Color3.fromHex("4A2A1E"), if kind == "Built" then 0.3 else 0.42)
	return {
		top = top, material = if material == Enum.Material.Glass then Enum.Material.SmoothPlastic else material, pictures = pictures,
		light = mid:Lerp(CREAM, 0.38), mid = mid, dark = dark, dust = mid:Lerp(CREAM, 0.42), loose = if kind == "Snow" then Enum.Material.Snow elseif kind == "Built" then Enum.Material.Concrete else Enum.Material.Ground,
	}
end

-- How high the ground is under a place, for something that falls there.
function HugeFx.floor(at: Vector3, deep: number?): number?
	local hit = GearFx.ray(at, UP * -(deep or 90))
	return hit and hit.Position.Y
end

-- Plates of floor -----------------------------------------------------------------------------------------------------------------------------------

-- One of the pieces a hole folds open into: what was the floor on top, earth below. It turns round its outer edge, so its inner one rises.
export type Plate = { cap: BasePart, block: BasePart, size: Vector3, turn: number, far: number, lean: number, roll: number, late: number, back: number }
function HugeFx.plates(cast: Cast, soil: Soil, count: number, half: number, square: boolean?): { Plate }
	local list = {}
	for i = 1, HugeFx.some(count) do
		local a, b, c = roll(cast.seed, i), roll(cast.seed, i + 30), roll(cast.seed, i + 60)
		local wide = half * ({ 0.82, 0.5, 0.95, 0.42, 0.7, 0.88, 0.55 })[(i - 1) % 7 + 1] * 7 / math.max(7, count)
		local size = V(wide, half * (0.24 + 0.14 * b), half * (0.5 + 0.3 * c))
		local turn = (i + a * 0.45) / HugeFx.some(count) * math.pi * 2
		local cap = GearFx.part(cast, "Plate", V(size.X * 1.03, math.max(0.3, size.Y * 0.24), size.Z * 1.03), soil.top, soil.material)
		local block = GearFx.part(cast, "Plate", V(size.X, size.Y, size.Z), soil.dark, soil.loose)
		cap.CastShadow = true
		for _, picture in soil.pictures do
			picture:Clone().Parent = cap
		end
		local reach = if square then half / math.max(math.abs(math.cos(turn)), math.abs(math.sin(turn))) else half * (0.96 + 0.14 * b)
		table.insert(list, { cap = cap, block = block, size = size, turn = turn, far = reach, lean = math.rad(24 + 34 * c), roll = (a - 0.5) * 0.5, late = a, back = b })
	end
	return list
end
-- up: how far each one is open, 0 is flat in the floor and 1 is open. Below 0 it sinks away.
function HugeFx.open(list: { Plate }, middle: CFrame, up: (Plate) -> number)
	for _, one in list do
		local out = up(one)
		local open, size = math.max(out, 0), one.size
		local frame = middle * CFrame.Angles(0, one.turn, 0) * CFrame.new(0, 0, one.far + size.Z * 0.5) * CFrame.Angles(one.lean * open, 0, one.roll * open)
			* CFrame.new(0, size.Y * (open * 0.55 - 0.5 + math.min(out, 0) * 1.6) - 0.06, -size.Z * 0.5)
		one.block.CFrame = frame
		one.cap.CFrame = frame * CFrame.new(0, size.Y * 0.5 + one.cap.Size.Y * 0.3, 0)
	end
end

-- Waves of earth -----------------------------------------------------------------------------------------------------------------------------------------

-- turn, from: where it stands. out: how far its tip gets. high, wide: in studs. late: when it starts. long: how long it stands.
export type Jet = { beam: Beam, root: Attachment, tip: Attachment, turn: number, from: number, out: number, high: number, wide: number, late: number, long: number }
function HugeFx.jet(cast: Cast, soil: Soil, turn: number, from: number, out: number, high: number, wide: number, late: number, long: number): Jet
	local root, tip = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
	local beam = GearFx.beam(cast, "HugeJet", root, tip, {
		Width0 = wide, Width1 = wide, Segments = 12, LightInfluence = 0.45, Brightness = 1.2, Enabled = false,
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, soil.dark:Lerp(soil.mid, 0.6)), ColorSequenceKeypoint.new(0.3, soil.mid), ColorSequenceKeypoint.new(1, soil.light) }),
	})
	return { beam = beam, root = root, tip = tip, turn = turn, from = from, out = out, high = high, wide = wide, late = late, long = long }
end
-- t: seconds since the break.
function HugeFx.spout(jet: Jet, middle: CFrame, t: number)
	local beam, age = jet.beam, t - jet.late
	local falls = math.max(0, age - jet.long)
	if age <= 0 or falls > 0.6 then
		beam.Enabled = false
		return
	end
	local rise = over(math.min(1, age / 0.16), 1.1) -- there, a bit too high, back
	local high = jet.high * (rise + 0.05 * math.sin(math.min(age, jet.long) * 5)) - 130 * falls * falls
	local way = (middle * CFrame.Angles(0, jet.turn, 0)):VectorToWorldSpace(Vector3.zAxis)
	local camera = workspace.CurrentCamera
	if camera then -- what stands between these eyes and the star of the show stays low
		local eyes = (camera.CFrame.Position - middle.Position) * FLAT
		high *= 1 - 0.5 * math.max(0, if eyes.Magnitude > 1 then eyes.Unit:Dot(way) else 0)
	end
	if falls > 0 and high < 2 then -- back in the ground
		beam.Enabled = false
		return
	end
	local out = jet.out * (0.35 + 0.65 * soft(age / 0.3)) + falls * 5
	local from = middle.Position + way * jet.from - UP * 1.2
	local to = from + way * out + UP * math.max(1, high)
	local side = way:Cross(UP)
	jet.root.WorldCFrame = CFrame.fromMatrix(from, (UP + way * 0.08).Unit, side)
	jet.tip.WorldCFrame = CFrame.fromMatrix(to, (way - UP * (0.35 + falls)).Unit, side)
	beam.CurveSize0, beam.CurveSize1 = math.max(1, high) * 0.62, out * 0.8
	beam.Width0, beam.Width1 = jet.wide * (1 - 0.7 * falls), jet.wide * (1 - 0.5 * falls) -- it comes down as it went up, it does not fade
	if age < 0.5 and camera then -- its tip has to curl away from the middle, whichever side it is seen from
		local right = camera.CFrame:VectorToObjectSpace(way).X > 0
		local name = if right ~= HugeFx.Turned then "HugeJet" else "HugeJetL"
		if beam.Name ~= name then
			beam.Name, beam.Texture = name, GearFx.art(name)
		end
	end
	beam.Enabled = true
end

-- Earth that pours off something: from one place down to another, and it runs. share: how much is left of it, 1 to 0.
export type Pour = { beam: Beam, top: Attachment, foot: Attachment, wide: number }
function HugeFx.pour(cast: Cast, soil: Soil, wide: number): Pour
	local top, foot = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
	return { top = top, foot = foot, wide = wide, beam = GearFx.beam(cast, "HugePour", top, foot, { Width0 = wide, Width1 = wide, Segments = 6, TextureMode = Enum.TextureMode.Static, TextureLength = wide * 2.4, TextureSpeed = -0.1, LightInfluence = 0.45, Color = ColorSequence.new(soil.light, soil.mid), Enabled = false }) }
end
function HugeFx.run(pour: Pour, top: Vector3, foot: Vector3, share: number, drift: Vector3?)
	local beam, long = pour.beam, (top - foot).Magnitude
	beam.Enabled = share > 0.02 and long > 0.5
	if beam.Enabled then
		pour.top.WorldCFrame = CFrame.fromMatrix(top, -UP, Vector3.xAxis)
		pour.foot.WorldCFrame = CFrame.fromMatrix(foot, (-UP + (drift or Vector3.zero)).Unit, Vector3.xAxis)
		beam.CurveSize0, beam.CurveSize1 = long * 0.3, long * 0.3
		beam.TextureSpeed = -26 / (pour.wide * 2.4) -- as fast as something falls
		beam.Width0, beam.Width1 = pour.wide * (0.45 + 0.55 * share), pour.wide * (0.3 + 0.9 * share)
		beam.Transparency = NumberSequence.new({ K(0, 0), K(0.6, 0.05), K(1, 0.75) })
	end
end

-- Clods --------------------------------------------------------------------------------------------------------------------------------------------------

-- Solid pieces that fly, bounce once and lie until they sink. Their way is worked out from the time alone, so it is the same on every screen.
export type Clod = { part: BasePart, from: Vector3, move: Vector3, size: number, spin: Vector3, floor: number, lands: number, hop: number, rest: CFrame, stays: number }
local FALL = 62 -- slower than the real thing, because what is big seems to fall slowly
function HugeFx.clod(cast: Cast, part: BasePart, from: Vector3, move: Vector3, floor: number, stays: number, which: number): Clod
	local size = part.Size
	local half = math.min(size.X, size.Y, size.Z) * 0.4
	local flat = if size.X <= size.Y and size.X <= size.Z then CFrame.Angles(0, 0, math.pi / 2) elseif size.Z < size.Y then CFrame.Angles(math.pi / 2, 0, 0) else CFrame.identity -- it ends on its broad side
	local drop = math.max(0, from.Y - floor - half)
	local lands = (move.Y + math.sqrt(move.Y * move.Y + 2 * FALL * drop)) / FALL
	return { part = part, from = from, move = move, size = half, spin = V(roll(cast.seed, which) - 0.5, roll(cast.seed, which + 9) - 0.5, roll(cast.seed, which + 18) - 0.5) * 16, floor = floor, lands = lands, hop = lands * 0.28, rest = CFrame.Angles(0, roll(cast.seed, which + 27) * 6.28, 0) * flat * CFrame.Angles(0.06, 0, 0.05), stays = stays }
end
function HugeFx.clods(cast: Cast, soil: Soil, count: number, at: Vector3, far: number, speed: number, lift: number, big: number, way: Vector3?): { Clod }
	local list = {}
	for i = 1, HugeFx.some(count) do
		local a, b, c = roll(cast.seed, i + 100), roll(cast.seed, i + 130), roll(cast.seed, i + 160)
		local size = big * ({ 1, 0.42, 0.62, 0.3, 0.8, 0.36, 0.5 })[(i - 1) % 7 + 1]
		local part = GearFx.part(cast, "Clod", V(size, size * (0.6 + 0.35 * b), size * (0.7 + 0.4 * c)), if i % 3 == 0 then soil.top else soil.dark:Lerp(soil.mid, b), if i % 3 == 0 then soil.material else soil.loose, if i % 2 == 0 then "WedgePart" else "Part")
		local turn = (i + a * 0.8) / count * math.pi * 2
		local out = V(math.sin(turn), 0, math.cos(turn))
		table.insert(list, HugeFx.clod(cast, part, at + out * far * (0.7 + 0.4 * b), out * speed * (0.35 + 0.8 * c) + (way or Vector3.zero) + UP * lift * (0.45 + 0.65 * a), at.Y, 1.1 + 1.4 * b, i))
	end
	return list
end
function HugeFx.fly(list: { Clod }, t: number)
	for _, one in list do
		local part = one.part
		if t < 0 then
			part.Transparency = 1
			continue
		end
		part.Transparency = 0
		local u, v = math.min(t, one.lands), math.clamp(t - one.lands, 0, one.hop * 2)
		local at = one.from + one.move * u - UP * (FALL * 0.5 * u * u) + one.move * FLAT * 0.3 * v + UP * (FALL * 0.5 * v * (one.hop * 2 - v) * 0.6)
		local sinks = math.max(0, t - one.lands - one.hop * 2 - one.stays)
		part.CFrame = CFrame.new(at - UP * sinks * one.size * 4) * CFrame.Angles(one.spin.X * u, one.spin.Y * u, one.spin.Z * u):Lerp(one.rest, soft(v / math.max(0.01, one.hop * 1.7)))
		if sinks > 0.8 then
			part.Transparency = 1
		end
	end
end

-- Dust and crumbs --------------------------------------------------------------------------------------------------------------------------------------------

-- A roll of low clouds round a spot, with gaps, that runs outwards. wide: of one cloud.
function HugeFx.dust(cast: Cast, soil: Soil, at: Vector3, far: number, count: number, wide: number, speed: number, square: boolean?)
	if GearFx.far(at) then
		return
	end
	local many = HugeFx.some(count)
	for i = 1, many do
		local a = roll(cast.seed, i + 200)
		if a > 0.16 then -- the gaps
			local turn = (i + a * 0.7) / many * math.pi * 2
			local way = V(math.sin(turn), 0, math.cos(turn))
			local reach = if square then far / math.max(math.abs(way.X), math.abs(way.Z)) else far
			local size = wide * (0.65 + 0.6 * roll(cast.seed, i + 230))
			GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(at + way * reach + UP * size * 0.24, way)), "HugeDust", 1, {
				EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(5, 2), Speed = N(speed * 0.8, speed * 1.2), Drag = 3.2, Lifetime = N(0.9, 1.5), Rotation = N(-4, 4), RotSpeed = N(0),
				Size = GearFx.swell(size * 0.7, size * 1.15, size * 1.5), Color = ColorSequence.new(soil.dust), LightInfluence = 0.5, ZOffset = 1.5,
			})
		end
	end
end
-- Drawn clods that are only specks: thrown up, out, or trickling.
function HugeFx.crumbs(cast: Cast, soil: Soil, at: CFrame, count: number, size: number, speed: number, wide: number, life: number)
	if not GearFx.far(at.Position) then
		GearFx.throw(GearFx.spot(cast, at), "HugeClods", count, {
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(wide, wide), Speed = N(speed * 0.35, speed), Acceleration = UP * -FALL, Lifetime = N(life * 0.5, life), Rotation = N(0, 360), RotSpeed = N(-260, 260),
			Size = S({ K(0, size, size * 0.6), K(0.85, size, size * 0.6), K(1, 0) }), Color = ColorSequence.new(soil.mid), LightInfluence = 0.75,
		})
	end
end

-- The hole that stays, on a thin plate on the floor.
function HugeFx.hole(cast: Cast, at: Vector3): (BasePart, Decal)
	local part = GearFx.part(cast, "Hole", V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
	part.Transparency, part.CFrame = 1, CFrame.new(at + UP * 0.09) * CFrame.Angles(0, roll(cast.seed, 77) * 6.28, 0)
	return part, GearFx.picture(part, "HugeHole", Enum.NormalId.Top)
end

-- Everything that stays ages the same way: how far plates are open, from the break on. hold: seconds until they begin to sink.
function HugeFx.settle(t: number, one: Plate, hold: number, calm: boolean): number
	local rise = if calm then soft(t / 0.25) else over(span(t, one.late * 0.04, one.late * 0.04 + 0.13), 2.2)
	local back = soft(span(t, hold + one.back * 0.7, hold + one.back * 0.7 + 1))
	return rise - back * 1.9
end

return HugeFx
