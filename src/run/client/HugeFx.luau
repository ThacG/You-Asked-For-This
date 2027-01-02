--!strict
-- What the big moments of the huge monsters share: the ground they tear up. Waves of earth, plates of floor that fold open like petals,
-- clods, earth that pours off something, low dust and the hole that stays. Everything has the colour of the ground that is really there.
-- The pictures are baked with Flare in vfx/HugeWorm, and each effect is a cast of GearFx, which also cleans up. Who uses it: HugeFxWorm,
-- HugeFxCyclops, HugeFxHouse and those of the later ones, see the BRIEF.md of each in vfx. Only looks.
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
-- material: of what one walks on. Sand on a part has wavy lines like wood, so a piece of sand is made of fine concrete.
export type Soil = { top: Color3, material: Enum.Material, pictures: { Texture }, light: Color3, mid: Color3, dark: Color3, dust: Color3, loose: Enum.Material, runs: boolean? } -- runs: dry sand, which pours like water. Anything else breaks off in lumps
local EARTH, PLASTER, SNOW, WOOD = Color3.fromHex("A96C38"), Color3.fromHex("D9CCB4"), Color3.fromHex("F2F8FF"), Color3.fromHex("B98A58")
local CREAM = Color3.fromHex("FFF3DC")
local KINDS: { [string]: string } = {
	Grass = "Earth", LeafyGrass = "Earth", Mud = "Earth", Snow = "Snow", Glacier = "Snow", Ice = "Snow", Wood = "Wood", WoodPlanks = "Wood",
	Fabric = "Built", Carpet = "Built", SmoothPlastic = "Built", Plastic = "Built", Marble = "Built", Concrete = "Built", CeramicTiles = "Built", Metal = "Built", DiamondPlate = "Built", Granite = "Built", Plaster = "Built", Glass = "Built",
}
local PAVED: { [string]: boolean } = { Cobblestone = true, Sandstone = true, Pavement = true, Brick = true, Asphalt = true, Limestone = true, Slate = true }

-- The colour of a place that is terrain. Its soils are slots, so the material alone does not say which one it is: Soils writes the colour of
-- each slot onto the terrain, and the voxel under the spot says its slot.
local function soilOf(at: Vector3, material: Enum.Material): Color3?
	local terrain = workspace.Terrain :: any
	local good, color = pcall(function(): Color3?
		local corner = V(math.floor(at.X / 4) * 4, math.floor((at.Y - 1) / 4) * 4 - 4, math.floor(at.Z / 4) * 4)
		local read = terrain:ReadVoxelChannels(Region3.new(corner, corner + V(4, 12, 4)), 4, { "SolidMaterialIndex" })
		for _, y in { 2, 3, 1 } do -- its surface can be a voxel higher or lower than the spot
			local found = terrain:GetAttribute(`Soil{read.SolidMaterialIndex[1][y][1]}`)
			if found then
				return found
			end
		end
		return nil
	end)
	if good and color then
		return color
	end
	local fine, tint = pcall(function(): Color3
		return terrain:GetMaterialColor(material)
	end)
	-- without a slot the engine only knows its own pale sand, and its olive stones
	return if material == Enum.Material.Sand or material == Enum.Material.Sandstone then Color3.fromHex("DDA56A") else terrain:GetAttribute("SoilRest") or (if fine then tint else nil)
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
	local under = top -- what is below it. Under the stones of a road it is the ground of the whole place, see Soils
	local rest: Color3? = if PAVED[material.Name] and part and part.ClassName == "Terrain" then part:GetAttribute("SoilRest") :: any else nil
	if rest then
		under, kind = rest, KINDS[part:GetAttribute("SoilRestMaterial") or ""] or (if rest.G > rest.R then "Earth" else "Same")
	end
	local hue, full, bright = under:ToHSV()
	if kind == "Same" and bright <= 0.6 and hue > 0.03 and hue < 0.16 and full > 0.15 then -- the brown earth of a field is no sand
		kind = "Earth"
	end
	local sand = kind == "Same" and hue > 0.03 and hue < 0.16 and full > 0.15 -- warm sand and clay. In the air it is a deep orange, or it looks grey against the sky
	local rich = if sand then Color3.fromHSV(math.max(0.055, hue - 0.018), math.clamp(full * 1.5, 0.6, 0.78), math.min(0.95, bright * 1.05)) else Color3.fromHSV(hue, math.min(1, full * 1.2), math.min(1, bright * 1.1))
	local mid = if kind == "Earth" then EARTH:Lerp(under, 0.12) elseif kind == "Snow" then SNOW:Lerp(under, 0.4) elseif kind == "Wood" then WOOD:Lerp(under, 0.4) elseif kind == "Built" then PLASTER:Lerp(under, 0.3) else rich
	local dark = if kind == "Snow" then mid:Lerp(Color3.fromHex("6F97C4"), 0.45) elseif sand then mid:Lerp(Color3.fromHex("9A4A1C"), 0.55) else mid:Lerp(Color3.fromHex("4A2A1E"), if kind == "Built" then 0.3 else 0.34)
	if sand and under == top then
		top = top:Lerp(rich, 0.18)
	end
	return {
		top = top, material = if material == Enum.Material.Glass then Enum.Material.SmoothPlastic elseif material == Enum.Material.Sand or material == Enum.Material.Sandstone then Enum.Material.Concrete else material, pictures = pictures,
		light = mid:Lerp(if sand then Color3.fromHex("FFDFA0") else CREAM, if sand then 0.5 else 0.38), mid = mid, dark = dark, dust = mid:Lerp(CREAM, if sand then 0.58 else 0.34), loose = Enum.Material.SmoothPlastic, runs = sand,
	}
end

-- How high the ground is under a place, for something that falls there.
function HugeFx.floor(at: Vector3, deep: number?): number?
	local hit = GearFx.ray(at, UP * -(deep or 90))
	return hit and hit.Position.Y
end

-- The same spot, but lying on the ground. Dunes are higher in some places than the map says, and what is flat would be buried in them.
function HugeFx.level(at: Vector3): Vector3
	local hit = GearFx.ray(at + UP * 7, UP * -16)
	return if hit then V(at.X, hit.Position.Y, at.Z) else at
end
-- And how something wide lies there: over the middle and four spots round it, leaning with them.
function HugeFx.lay(at: Vector3, reach: number): CFrame
	local middle = HugeFx.level(at)
	local a, b = HugeFx.level(at + V(reach, 0, 0)), HugeFx.level(at - V(reach, 0, 0))
	local c, d = HugeFx.level(at + V(0, 0, reach)), HugeFx.level(at - V(0, 0, reach))
	local right, back = (a - b).Unit, (c - d).Unit
	return CFrame.fromMatrix(V(at.X, math.max(middle.Y, (a.Y + b.Y + c.Y + d.Y) / 4) + 0.13, at.Z), right, back:Cross(right).Unit)
end

-- Cracks ----------------------------------------------------------------------------------------------------------------------------------------------

-- They run out from a spot in bends, each piece lying on the ground where it is. Dark, and wide enough to be seen from far.
-- They may also run inwards, when near is farther out than reach. bend: how crooked they are.
export type Crack = { parts: { { part: BasePart, from: Vector3, to: Vector3, wide: number, begins: number } }, late: number }
function HugeFx.cracks(cast: Cast, soil: Soil, at: Vector3, count: number, near: number, reach: number, wide: number, bend: number?): { Crack }
	local list = {}
	local color = soil.dark:Lerp(Color3.fromHex("1E120E"), 0.72)
	for i = 1, HugeFx.some(count) do
		local a, b = roll(cast.seed, i + 500), roll(cast.seed, i + 530)
		local turn = (i + a * 0.6) / HugeFx.some(count) * math.pi * 2
		local long = reach * ({ 1, 0.66, 0.9, 0.55, 0.8 })[(i - 1) % 5 + 1]
		local crack: Crack = { parts = {}, late = 0.25 * b }
		local from = HugeFx.level(at + V(math.sin(turn), 0, math.cos(turn)) * near)
		for k = 1, 3 do
			turn += (if (k + i) % 2 == 0 then 1 else -1) * (0.16 + 0.2 * roll(cast.seed, i * 5 + k + 560)) * (bend or 1)
			local far = near + (long - near) * k / 3
			local to = HugeFx.level(at + V(math.sin(turn), 0, math.cos(turn)) * far)
			table.insert(crack.parts, { part = GearFx.part(cast, "Crack", Vector3.one * 0.1, color), from = from, to = to, wide = wide * ({ 1, 0.66, 0.36 })[k], begins = (k - 1) / 3 })
			from = to
		end
		table.insert(list, crack)
	end
	return list
end
-- share: how far they have run, 0 to 1. clear: how much of them has gone.
function HugeFx.split(list: { Crack }, share: number, clear: number?)
	for _, crack in list do
		local mine = math.clamp(share * (1 + crack.late) - crack.late, 0, 1)
		for _, one in crack.parts do
			local long = math.clamp((mine - one.begins) * 3, 0, 1)
			local way = (one.to - one.from) * long
			if long > 0.02 and way.Magnitude > 0.05 then
				one.part.Size = V(one.wide * (0.5 + 0.5 * long), 0.34, way.Magnitude + one.wide * 0.3)
				one.part.CFrame = CFrame.lookAt(one.from + way / 2 - UP * 0.04, one.from + way)
				one.part.Transparency = clear or 0
			else
				one.part.Transparency = 1
			end
		end
	end
end

-- Plates of floor -----------------------------------------------------------------------------------------------------------------------------------

-- One of the pieces a hole folds open into: what was the floor on top, earth below. It turns round its outer edge, so its inner one rises.
-- Its outline is broken: a slab, a slanted tooth at its inner end and on every other one a splinter at one side, no two alike. The earth under it is smaller, so
-- that it looks torn out, and the others have a crumb on their edge.
export type Plate = { pieces: { { part: BasePart, at: CFrame } }, size: Vector3, turn: number, far: number, lean: number, roll: number, late: number, back: number, high: number? }
function HugeFx.plates(cast: Cast, soil: Soil, count: number, half: number, square: boolean?): { Plate }
	local list = {}
	for i = 1, HugeFx.some(count) do
		local a, b, c = roll(cast.seed, i), roll(cast.seed, i + 30), roll(cast.seed, i + 60)
		local wide = half * ({ 0.82, 0.5, 0.95, 0.42, 0.7, 0.88, 0.55 })[(i - 1) % 7 + 1] * 7 / math.max(7, count)
		local size = V(wide, half * (0.24 + 0.14 * b), half * (0.5 + 0.3 * c))
		local turn = (i + a * 0.45) / HugeFx.some(count) * math.pi * 2
		local pieces = {}
		local function piece(what: string, big: Vector3, at: CFrame, color: Color3, material: Enum.Material, class: string?, face: Enum.NormalId?)
			local part = GearFx.part(cast, what, big, color, material, class)
			if face then
				part.CastShadow = true
				for _, picture in soil.pictures do
					local copy = picture:Clone()
					copy.Face, copy.Parent = face, part
				end
			end
			table.insert(pieces, { part = part, at = at })
		end
		local thick = math.max(0.35, size.Y * 0.36)
		local hand, other = if i % 2 == 0 then 1 else -1, if b > 0.5 then 1 else -1 -- to which side the tooth is long, and which side has the splinter
		local across, deep = size.X * (0.7 + 0.14 * c), size.Z * (0.56 + 0.16 * a)
		local x, y = -other * (size.X - across) / 2, size.Y / 2 - thick / 2 + 0.1
		local tooth, splinter = size.Z * 1.08 - deep, size.X - across
		piece("Plate", V(across, thick, deep), CFrame.new(x, y, (size.Z - deep) / 2), soil.top, soil.material, nil, Enum.NormalId.Top)
		piece("Plate", V(thick, tooth, across), CFrame.fromMatrix(V(x, y, size.Z / 2 - deep - tooth / 2), V(0, -hand, 0), V(0, 0, -1), V(hand, 0, 0)), soil.top, soil.material, "WedgePart", if hand > 0 then Enum.NormalId.Left else Enum.NormalId.Right)
		if i % 2 == 0 then
			piece("Plate", V(thick, splinter * 1.2, deep * (0.7 + 0.25 * b)), CFrame.fromMatrix(V(x + other * (across + splinter * 1.2) / 2, y, size.Z / 2 - deep / 2), V(0, -other * hand, 0), V(other, 0, 0), V(0, 0, hand)), soil.top:Lerp(soil.dark, 0.1), soil.material, "WedgePart", if other * hand > 0 then Enum.NormalId.Left else Enum.NormalId.Right)
		end
		-- the earth gets thinner towards the inner end, as it does when something is torn out
		piece("Earth", V(size.X * 0.76, size.Y - thick, size.Z * 0.86), CFrame.new(x * 0.5, -thick / 2 + 0.1, size.Z * 0.05) * CFrame.Angles(0, (a - 0.5) * 0.24, math.pi), soil.dark, soil.loose, "WedgePart")
		if i % 2 == 1 then
			local crumb = size.X * (0.16 + 0.1 * c)
			piece("Crumb", V(crumb, crumb * 0.7, crumb * 1.2), CFrame.new(x + (b - 0.5) * across * 0.7, size.Y / 2 + crumb * 0.3, -size.Z * 0.02) * CFrame.Angles(0.2, a * 6, 0.15), soil.mid, soil.loose)
		end
		local reach = if square then half / math.max(math.abs(math.cos(turn)), math.abs(math.sin(turn))) else half * (0.96 + 0.14 * b)
		table.insert(list, { pieces = pieces, size = size, turn = turn, far = reach, lean = math.rad(28 + 32 * c), roll = (a - 0.5) * 0.5, late = a, back = b })
	end
	return list
end
-- up: how far each one is open, 0 is flat in the floor and 1 is open. Below 0 it sinks away.
function HugeFx.open(list: { Plate }, middle: CFrame, up: (Plate) -> number)
	for _, one in list do
		local out = up(one)
		if not one.high then
			local foot = (middle * CFrame.Angles(0, one.turn, 0) * CFrame.new(0, 0, one.far + one.size.Z * 0.5)).Position
			one.high = HugeFx.level(foot).Y - foot.Y
		end
		local open, size = math.max(out, 0), one.size
		local frame = middle * CFrame.new(0, one.high :: number, 0) * CFrame.Angles(0, one.turn, 0) * CFrame.new(0, 0, one.far + size.Z * 0.5) * CFrame.Angles(one.lean * open, 0, one.roll * open)
			* CFrame.new(0, size.Y * (open * 0.95 - 0.5 + math.min(out, 0) * 1.6) - 0.06, -size.Z * 0.5)
		for _, piece in one.pieces do
			piece.part.CFrame = frame * piece.at
		end
	end
end

-- Waves of earth -----------------------------------------------------------------------------------------------------------------------------------------

-- turn, from: where it stands. out: how far its tip gets. high, wide: in studs. late: when it starts. long: how long it stands.
export type Jet = { beam: Beam, root: Attachment, tip: Attachment, turn: number, from: number, out: number, high: number, wide: number, late: number, long: number, art: string?, fan: number? } -- art: another picture than a wave of earth. fan: how much it leaves slantwise, 0 is straight up
function HugeFx.jet(cast: Cast, soil: Soil, turn: number, from: number, out: number, high: number, wide: number, late: number, long: number): Jet
	local root, tip = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
	local beam = GearFx.beam(cast, "HugeJet", root, tip, {
		Width0 = wide, Width1 = wide, Segments = 12, LightInfluence = 0.55, Enabled = false,
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, soil.dark:Lerp(soil.mid, 0.6)), ColorSequenceKeypoint.new(0.28, soil.mid), ColorSequenceKeypoint.new(0.72, soil.mid), ColorSequenceKeypoint.new(1, soil.light) }),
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
	jet.root.WorldCFrame = CFrame.fromMatrix(from, (UP + way * (jet.fan or 0.08)).Unit, side)
	jet.tip.WorldCFrame = CFrame.fromMatrix(to, (way - UP * (0.35 + falls)).Unit, side)
	beam.CurveSize0, beam.CurveSize1 = math.max(1, high) * 0.62, out * 0.8
	beam.Width0, beam.Width1 = jet.wide * (1 - 0.7 * falls), jet.wide * (1 - 0.5 * falls) -- it comes down as it went up, it does not fade
	if age < 0.5 and camera then -- its tip has to curl away from the middle, whichever side it is seen from
		local right = camera.CFrame:VectorToObjectSpace(way).X > 0
		local name = (jet.art or "HugeJet") .. (if right ~= HugeFx.Turned then "" else "L")
		if beam.Name ~= name then
			beam.Name, beam.Texture = name, GearFx.art(name)
		end
	end
	beam.Enabled = true
end

local FALL = 62 -- how fast lumps get faster, in studs
-- Earth that pours off something: from one place down to another, and it runs. share: how much is left of it, 1 to 0.
export type Pour = { beam: Beam?, lumps: { ParticleEmitter }, top: Attachment, foot: Attachment, wide: number, far: number }
function HugeFx.pour(cast: Cast, soil: Soil, wide: number): Pour
	local top, foot = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
	if not soil.runs then -- earth, snow and stones come down in lumps and crumbs, the drawn stream would look like bark
		local lumps = {}
		for i, row in { { wide * 0.16, wide * 0.3, 9, soil.mid }, { wide * 0.07, wide * 0.14, 22, soil.light } } do
			lumps[i] = GearFx.emitter(top, "HugeClods", { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(180, 180), Speed = N(wide * 0.3, wide * 0.9), Drag = 0.4, Acceleration = UP * -FALL, Rotation = N(0, 360), RotSpeed = N(-220, 220), LightInfluence = 0.6, ZOffset = 1, Color = ColorSequence.new(row[4]), Size = S({ K(0, row[1], 0), K(0.1, (row[1] + row[2]) / 2, (row[2] - row[1]) / 2), K(0.92, (row[1] + row[2]) / 2, (row[2] - row[1]) / 2), K(1, 0) }), Rate = GearFx.few(row[3]) })
		end
		return { top = top, foot = foot, wide = wide, lumps = lumps, far = 0 }
	end
	return { top = top, foot = foot, wide = wide, lumps = {}, far = 0, beam = GearFx.beam(cast, "HugePour", top, foot, { Width0 = wide, Width1 = wide, Segments = 6, TextureMode = Enum.TextureMode.Static, TextureLength = wide * 2.4, TextureSpeed = -0.1, LightInfluence = 0.45, Color = ColorSequence.new(soil.light, soil.mid), Enabled = false }) }
end
function HugeFx.run(pour: Pour, top: Vector3, foot: Vector3, share: number, drift: Vector3?)
	local beam, long = pour.beam, (top - foot).Magnitude
	if not beam then
		pour.top.WorldCFrame, pour.far = CFrame.new(top), math.max(pour.far, long)
		local lasts = math.sqrt(2 * math.max(2, pour.far) / FALL) * 1.05
		for i, item in pour.lumps do
			item.Enabled = share > (if i == 1 then 0.25 else 0.02) and not GearFx.far(top)
			item.Lifetime = N(lasts * 0.94, lasts)
		end
		return
	end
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
		local from, move = at + out * far * (0.7 + 0.4 * b), out * speed * (0.35 + 0.8 * c) + (way or Vector3.zero) + UP * lift * (0.45 + 0.65 * a)
		local spot = from + move * FLAT * (move.Y * 2.2 / FALL)
		local low = HugeFx.level(spot)
		if low == spot then -- it starts high above the ground, and flies longer
			spot += move * FLAT * 0.7
			low = V(spot.X, HugeFx.floor(spot) or spot.Y, spot.Z)
		end
		table.insert(list, HugeFx.clod(cast, part, from, move, low.Y, 1.1 + 1.4 * b, i))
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
		local a, b, c = roll(cast.seed, i + 200), roll(cast.seed, i + 230), roll(cast.seed, i + 260)
		if a > 0.16 then -- the gaps
			local turn = (i + a * 1.1) / many * math.pi * 2
			local way = V(math.sin(turn), 0, math.cos(turn))
			local reach = (if square then far / math.max(math.abs(way.X), math.abs(way.Z)) else far) * (0.86 + 0.3 * c)
			local size = wide * ({ 1.3, 0.75, 1.1, 0.6, 1.2, 0.9 })[(i - 1) % 6 + 1] * (0.85 + 0.35 * b) -- big and small ones side by side
			GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(HugeFx.level(at + way * reach) + UP * size * 0.27, way)), if c > 0.5 then "HugeDust" else "HugeDustB", 1, {
				EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(5, 2), Speed = N(speed * (0.5 + 0.9 * b)), Drag = 3.2, Lifetime = N(0.9 + 0.8 * a), Rotation = N(-7, 7), RotSpeed = N(0),
				Size = GearFx.swell(size * 0.75, size * 1.15, size * 1.35), Color = ColorSequence.new(soil.dust), LightInfluence = 0.5, ZOffset = 1.2 + 1.5 * c,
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

-- A few emitters that are used again and again, for what goes on for a long time.
export type Pool = { spots: { Attachment }, items: { ParticleEmitter }, next: number }
function HugeFx.pool(cast: Cast, count: number, arts: { string }, props: { [string]: any }): Pool
	local all: Pool = { spots = {}, items = {}, next = 0 }
	for i = 1, count do
		all.spots[i] = GearFx.spot(cast, CFrame.identity)
		all.items[i] = GearFx.emitter(all.spots[i], arts[(i - 1) % #arts + 1], props)
	end
	return all
end
function HugeFx.puff(all: Pool, at: CFrame, count: number?)
	if not GearFx.far(at.Position) then
		all.next = all.next % #all.spots + 1
		all.spots[all.next].WorldCFrame = at
		all.items[all.next]:Emit(count or 1)
	end
end

-- The hole that stays, on a thin plate on the floor.
function HugeFx.hole(cast: Cast, at: Vector3): (BasePart, Decal)
	local part = GearFx.part(cast, "Hole", V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
	part.Transparency, part.CFrame = 1, HugeFx.lay(at, 6) * CFrame.Angles(0, roll(cast.seed, 77) * 6.28, 0)
	return part, GearFx.picture(part, "HugeHole", Enum.NormalId.Top)
end

-- Signs in the air ---------------------------------------------------------------------------------------------------------------------------------------

-- A picture that always looks at the camera and keeps its size in studs, such as the star of a bump. cells: 2 when it has two by two pictures.
export type Sign = { gui: BillboardGui, image: ImageLabel, spot: Attachment, cells: number }
function HugeFx.sign(cast: Cast, art: string, cells: number?): Sign
	local gui, image, spot = Instance.new("BillboardGui"), Instance.new("ImageLabel"), GearFx.spot(cast, CFrame.identity)
	gui.Name, gui.Adornee, gui.LightInfluence, gui.MaxDistance, gui.Enabled = art, spot, 0.15, HugeFx.FAR, false
	image.BackgroundTransparency, image.Image, image.Size, image.AnchorPoint, image.Position = 1, GearFx.art(art), UDim2.fromScale(1, 1), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	image.Parent, gui.Parent = gui, cast.folder
	return { gui = gui, image = image, spot = spot, cells = cells or 1 }
end
-- size: in studs, and nothing is there at 0. cell: which of its pictures, from 0. They are 512 wide each.
function HugeFx.show(sign: Sign, at: Vector3, size: number, turn: number?, cell: number?)
	sign.gui.Enabled = size > 0.05
	if size > 0.05 then
		sign.gui.Size, sign.spot.WorldCFrame, sign.image.Rotation = UDim2.fromScale(size, size), CFrame.new(at), turn or 0
		if sign.cells > 1 then
			local k = (cell or 0) % (sign.cells * sign.cells)
			sign.image.ImageRectSize, sign.image.ImageRectOffset = Vector2.new(512, 512), Vector2.new(k % sign.cells * 512, math.floor(k / sign.cells) * 512)
		end
	end
end

-- Half a house or a wardrobe comes down -------------------------------------------------------------------------------------------------------------

export type Crash = { soil: Soil, low: Vector3, plates: { Plate }, clods: { Clod } }
-- t: seconds since it landed. state: what this gave back the last time.
function HugeFx.crash(cast: Cast, t: number, state: Crash?, at: Vector3, radius: number): Crash?
	if t < 0 then
		return nil
	end
	local now = state
	if not now then
		local soil, low = HugeFx.soil(at + V(0, 0, radius)), HugeFx.level(at)
		local planks: Soil = { top = WOOD, material = Enum.Material.WoodPlanks, pictures = {}, light = WOOD:Lerp(CREAM, 0.38), mid = WOOD, dark = WOOD:Lerp(Color3.fromHex("4A2A1E"), 0.3), dust = WOOD:Lerp(CREAM, 0.5), loose = Enum.Material.WoodPlanks }
		now = { soil = soil, low = low, plates = HugeFx.plates(cast, soil, 4, radius * 0.55), clods = HugeFx.clods(cast, planks, if radius > 10 then 10 else 5, low + UP * 2, radius * 0.4, 15, 27, radius * 0.3) }
		GearFx.beat(cast, t, 0, "Crash", function()
			HugeFx.dust(cast, soil, low, radius * 0.8, 11, radius * 0.42, 15)
			HugeFx.crumbs(cast, planks, CFrame.new(low + UP * 2), 9, 1, 38, 50, 1.3)
			if radius > 10 and not GearFx.far(low) then -- a whole house: its dust stands over it for a while
				GearFx.throw(GearFx.spot(cast, CFrame.new(low + UP * radius * 0.4)), "HugeCloud", 5, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(60, 60), Speed = N(radius * 0.8, radius * 1.3), Drag = 2.2, Lifetime = N(1.5, 2.3), RotSpeed = N(-12, 12), Size = GearFx.swell(radius * 0.4, radius * 0.95, 0, 0.15), Color = ColorSequence.new(planks.dust), LightInfluence = 0.5 })
			end
		end)
	end
	local all = now :: Crash
	HugeFx.open(all.plates, CFrame.new(all.low), function(one)
		return HugeFx.settle(t, one, 1.6, GearFx.calm())
	end)
	HugeFx.fly(all.clods, t)
	return all
end

-- Something big comes in through the wall of a building ------------------------------------------------------------------------------------------------

-- t: seconds since it is through. state: what this gave back the last time. way: into the room. It breaks out of the wall that is really there.
export type Breach = { soil: Soil, clods: { Clod } }
function HugeFx.breach(cast: Cast, t: number, state: Breach?, at: Vector3, way: Vector3, radius: number): Breach
	local low = HugeFx.level(at)
	local all = state
	if not all then
		local soil = table.clone(HugeFx.soil(at))
		local hit = GearFx.ray(low + UP * 6, way * -(radius + 8))
		if hit and hit.Instance:IsA("BasePart") then
			local color = hit.Instance.Color
			soil.top, soil.mid, soil.dark, soil.dust, soil.material, soil.pictures = color, color, color:Lerp(Color3.fromHex("4A2A1E"), 0.34), color:Lerp(CREAM, 0.42), hit.Material, {}
		end
		all = { soil = soil, clods = HugeFx.clods(cast, soil, 9, low - way * radius * 0.6 + UP * 7, radius * 0.75, 11, 20, 3.6, way * 15) }
	end
	local now = all :: Breach
	for i, when in { -1.5, -0.8 } do -- it pushes
		GearFx.beat(cast, t, when, "Push" .. i, function()
			HugeFx.crumbs(cast, now.soil, CFrame.new(low - way * radius * 0.5 + UP * 12), 3 + i * 2, 1, 11, 70, 1.1)
		end)
	end
	GearFx.beat(cast, t, 0, "Through", function()
		HugeFx.dust(cast, now.soil, low, radius * 0.95, 11, radius * 0.75, 14)
		HugeFx.crumbs(cast, now.soil, CFrame.lookAlong(low - way * radius * 0.4 + UP * 8, UP, way) * CFrame.Angles(-0.8, 0, 0), 10, 1.2, 32, 50, 1.3)
	end)
	HugeFx.fly(now.clods, t)
	return now
end

-- Stars that circle over a dizzy head -----------------------------------------------------------------------------------------------------------------

local DIZZY = { { 1, 0 }, { 0.68, 1.75 }, { 0.86, 3.1 }, { 0.6, 4.7 } } -- how big, and where on the ring: not evenly, or it is a carousel
export type Stars = { { sign: Sign, tail: Attachment, beam: Beam, size: number, turn: number } }
function HugeFx.stars(cast: Cast, count: number): Stars
	local list = {}
	for i = 1, count do
		local sign, tail = HugeFx.sign(cast, "HugeStar"), GearFx.spot(cast, CFrame.identity)
		list[i] = { sign = sign, tail = tail, size = DIZZY[i][1], turn = DIZZY[i][2], beam = GearFx.beam(cast, "HugeStreak", sign.spot, tail, { Segments = 8, LightInfluence = 0.15, Color = ColorSequence.new(CREAM), Enabled = false }) }
	end
	return list
end
-- far: how wide the ring is. size: of the biggest star. grow: 0 to 1 for each of them.
function HugeFx.circle(list: Stars, at: Vector3, far: number, size: number, t: number, grow: (number) -> number)
	local calm = GearFx.calm()
	local ring = CFrame.new(at) * CFrame.Angles(0.2 + 0.1 * math.sin(t * 1.3), 0, 0.14 * math.sin(t * 0.9 + 1))
	for i, one in list do
		local big = one.size * size * grow(i)
		local turn = one.turn + t * (if calm then 1.1 else 2.5) + 0.16 * math.sin(t * 2.1 + i * 2)
		local function on(a: number): Vector3
			return ring * V(math.sin(a) * far, math.sin(a * 2 + i) * far * 0.08, math.cos(a) * far)
		end
		HugeFx.show(one.sign, on(turn), big, 14 * math.sin(t * 5 + i * 1.7))
		one.beam.Enabled = big > 0.3 and not calm
		if one.beam.Enabled then
			local back = 0.62 * grow(i)
			local a, b = (on(turn - 0.05) - on(turn)).Unit, (on(turn - back - 0.05) - on(turn - back)).Unit
			one.sign.spot.WorldCFrame, one.tail.WorldCFrame = CFrame.fromMatrix(on(turn), a, a:Cross(UP).Unit), CFrame.fromMatrix(on(turn - back), b, b:Cross(UP).Unit)
			one.beam.Width0, one.beam.Width1 = big * 0.42, big * 0.2
			one.beam.CurveSize0, one.beam.CurveSize1 = far * back * 0.34, far * back * 0.34
		end
	end
end

-- The jagged star of a bump, behind what bumped ---------------------------------------------------------------------------------------------------------

-- t: seconds since the bump. size: in studs. back: how far behind the spot, seen from these eyes.
function HugeFx.bang(sign: Sign, t: number, at: Vector3, size: number, back: number)
	local hard, camera = GearFx.flashes(), workspace.CurrentCamera
	local way = if camera then (at - camera.CFrame.Position) * FLAT else Vector3.zero
	local grow = if t < 0 then 0 elseif hard then (if t < 0.13 then over(t / 0.13, 2.2) elseif t < 0.36 then 1 - 0.05 * math.sin(t * 50) elseif t < 0.54 then 1 - soft(span(t, 0.36, 0.54)) ^ 2 else 0) else 0.85 * math.sin(math.pi * span(t, 0, 0.9))
	sign.image.ImageTransparency = if hard then 0 else 0.35
	HugeFx.show(sign, at + (if way.Magnitude > 1 then way.Unit * back else Vector3.zero), size * grow, if hard then (if t < 0.07 then -9 elseif t < 0.2 then 6 else -2) else 0)
end

-- Everything that stays ages the same way: how far plates are open, from the break on. hold: seconds until they begin to sink.
function HugeFx.settle(t: number, one: Plate, hold: number, calm: boolean): number
	local rise = if calm then soft(t / 0.25) else over(span(t, one.late * 0.04, one.late * 0.04 + 0.13), 2.2)
	local back = soft(span(t, hold + one.back * 0.7, hold + one.back * 0.7 + 1))
	return rise - back * 1.9
end

return HugeFx
