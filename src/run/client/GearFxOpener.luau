--!strict
-- The letter opener of legend, see vfx/GearOpener/BRIEF.md. Moment 0 is the swing. The server says at once who draws it, and at the swing how far
-- the crescent gets and what it opens on its way. Until that word is there the blade stays behind the shoulder, so nobody sees a swing without
-- a crescent. What was opened only comes apart when the blade is back in its sheath. Everything here opens paper and walls, and hurts nobody.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxOpener = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local CREAM, LIGHT, VIOLET, SAND = Color3.fromHex("FFF1D2"), Color3.fromHex("FFD79A"), Color3.fromHex("9048EC"), Color3.fromHex("DCC49A")
local BEGINS = 0.35 -- seconds between the press and the swing
local WAITS = 0.7 -- seconds after it in which the word of the server may still come
local STANDS = 0.05 -- the crescent is there at its full size for this long before it leaves
local CLICK, SLIDES, APART = 0.47, 0.5, 0.05 -- after the swing of the server: the sheath, and when the first wall slides
local ENDS = 3.1
local DEEP, BROAD = 6.78, 12.4 -- of the crescent as it was modelled: from its tips to its front, and from tip to tip
local HOLE = 8 -- as wide as the server opens a wall
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxOpener.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

type Cut = { at: Vector3, far: number, wall: boolean }
type Swing = { at: number, late: number, long: number, wide: number, lasts: number, full: number, cuts: { Cut } }
type Opener = { cast: Fx.Cast, swing: Swing? }
local openers: { [number]: Opener } = {}

-- How they stand ------------------------------------------------------------------------------------------------------------------------------

local DRAWS = { -- the hand at the sheath on the other hip
	Root = CF(0, -0.15, 0) * A(-0.12, 0.35, 0), Waist = A(-0.12, 0.35, 0), Neck = A(0.05, -0.55, 0), LeftHip = A(0.25, 0, -0.1), RightHip = A(-0.25, 0, 0.12), LeftKnee = A(-0.35, 0, 0), RightKnee = A(-0.2, 0, 0),
	LeftShoulder = A(0.25, 0, -0.25), RightShoulder = A(0.95, 0, -1.0), LeftElbow = A(0.9, 0, 0), RightElbow = A(0.9, 0, 0), LeftAnkle = A(0.1, 0, 0), RightAnkle = A(0.15, 0, 0),
} :: Poses.Pose
local WAITING = { -- turned away like a spring, the blade behind the shoulder
	Root = CF(0, -0.55, 0) * A(-0.1, -0.75, 0), Waist = A(-0.1, -0.55, 0), Neck = A(0.08, 1.15, 0), LeftHip = A(1.0, 0, -0.25), RightHip = A(-0.55, 0, 0.3), LeftKnee = A(-1.1, 0, 0), RightKnee = A(-0.5, 0, 0),
	LeftShoulder = A(1.35, 0, 0.55), RightShoulder = A(1.45, 0, 1.55), LeftElbow = A(0.5, 0, 0), RightElbow = A(0.75, 0, 0), LeftAnkle = A(0.1, 0, 0), RightAnkle = A(0.35, 0, 0),
} :: Poses.Pose
local SWUNG = { -- down on one knee, the arm stretched out to where the blade has gone
	Root = CF(0, -1.05, 0) * A(-0.22, 0.45, 0), Waist = A(-0.1, 0.5, 0), Neck = A(0.15, -0.55, 0), LeftHip = A(1.55, 0, -0.2), RightHip = A(-0.35, 0, 0.15), LeftKnee = A(-1.45, 0, 0), RightKnee = A(-1.35, 0, 0),
	LeftShoulder = A(-0.7, 0, -0.75), RightShoulder = A(1.55, 0, -0.35), LeftElbow = A(0.35, 0, 0), RightElbow = A(0.1, 0, 0), LeftAnkle = A(0.1, 0, 0), RightAnkle = A(-0.5, 0, 0),
} :: Poses.Pose

-- Paper keeps its colour where no lamp reaches, see GearFxSwap
local function lit(cast: Fx.Cast, color: Color3, share: number, line: Color3?): (Fx.Model) -> ()
	local home, glow = Instance.new("Model"), Instance.new("Highlight")
	home.Name, home.Parent = "Lit", cast.folder
	glow.FillColor, glow.FillTransparency, glow.OutlineTransparency, glow.DepthMode, glow.Adornee, glow.Parent = color, 1 - share, if line then 0.2 else 1, Enum.HighlightDepthMode.Occluded, home, home
	glow.OutlineColor = line or color
	return function(model)
		for _, piece in model.pieces do
			piece.part.Parent = home
		end
	end
end
local function bring(cast: Fx.Cast, name: string, size: Vector3, middle: Vector3, color: Color3): Fx.Model
	local one = Fx.model(cast, name) or Fx.plain(cast, { { "Bit", size, middle, color } }, size)
	if not one.pieces[1].centre then
		one.pieces[1].centre = middle
	end
	Fx.hide(one)
	return one
end
local function lying(at: Vector3, normal: Vector3, way: Vector3): CFrame
	local right = normal:Cross(-way)
	return CFrame.fromMatrix(at, if right.Magnitude > 0.05 then right.Unit else Vector3.xAxis, normal)
end
local function puffs(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, size: number, wide: number, high: number)
	Fx.throw(Fx.spot(cast, at), "PaperPuff", count, { Color = SAND, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, high), Speed = speed, Lifetime = N(0.35, 0.75), Size = Fx.swell(0.3 * size, size, 1.4 * size, 0.3), Transparency = Fx.fade(0.12, 0.45), Drag = 2 })
end

type Plate = { part: BasePart, glow: BasePart, art: Texture, from: number, long: number, at: Vector3, normal: Vector3 }
type Tile = { part: BasePart, far: number, side: number, lean: number, high: number, turn: number, foot: Vector3 }
type Half = { part: BasePart, place: CFrame, upper: boolean }
type Slice = { cut: Cut, beam: Beam, left: Attachment, right: Attachment, halves: { Half }, when: number, side: number }

local function start(event: any): Opener
	local at, face = event.at :: Vector3, ((event.face or Vector3.zAxis) :: Vector3)
	local calm, heard = Fx.calm(), GearFxOpener.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local player = Players:GetPlayerByUserId(event.by)
	local me = Players.LocalPlayer
	local mine = me ~= nil and event.by == me.UserId
	local pace = math.max(0.15, event.when - (event.from or event.when - BEGINS)) / BEGINS
	local side = face:Cross(UP)
	local stand = CFrame.lookAlong(at, face)
	local opener: Opener = nil :: any
	local cast: Fx.Cast
	local crescent: Fx.Model, edge: Fx.Model, sheath: Fx.Model
	local letters: { Fx.Model } = {}
	local stroke: BasePart?, strokes: { Decal } = nil, {}
	local plates: { Plate }, tiles: { Tile }, slices: { Slice } = {}, {}, {}
	local lamp: PointLight, lampAt: Attachment
	local thrown = 0

	local function build()
		local glows = lit(cast, LIGHT, 0.14)
		crescent = bring(cast, "GearOpenerCrescent", V(BROAD, 0.4, 5), V(0, 0, -4), VIOLET)
		edge = bring(cast, "GearOpenerEdge", V(BROAD * 0.7, 0.3, 0.5), V(0, 0.3, -6.5), CREAM)
		glows(crescent)
		for _, piece in edge.pieces do -- the one thing in it that is light itself
			piece.part.Material, piece.part.Color = Enum.Material.Neon, Color3.fromHex("FFF6E0")
			if piece.part:IsA("MeshPart") then
				piece.part.TextureID = ""
			end
		end
		sheath = bring(cast, "GearOpenerSheath", V(0.75, 0.4, 2.3), V(0, 0, -1), Color3.fromHex("45349A"))
		for i = 1, if lite then 1 else 3 do
			letters[i] = bring(cast, "GearOpenerLetter", V(1.6, 1.6, 0.1), V(0, 0.2, 0), CREAM)
			glows(letters[i])
		end
		if not calm then
			local part = Fx.part(cast, "Stroke", V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
			part.Transparency = 1
			stroke, strokes = part, { Fx.picture(part, "OpenSwing", Enum.NormalId.Top) }
		end
		lampAt = Fx.spot(cast, CF(at))
		lamp = Fx.light(cast, LIGHT, 34)
		lamp.Parent = lampAt
	end

	-- Once the way is known: the floor that opens, and what stands in it
	local function lay(swing: Swing)
		local feet = at - UP * 2
		local count = math.max(1, math.ceil(swing.long / (if lite then 24 else 14)))
		for i = 1, count do
			local long = swing.long / count
			local from = (i - 1) * long
			local there = feet + face * (from + long / 2)
			local hit = Fx.ray(there + UP * 2.5, UP * -6)
			local part = Fx.part(cast, "Seam", V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
			part.Transparency = 1
			local art = Instance.new("Texture")
			art.Name, art.Texture, art.Face, art.Transparency, art.Parent = "OpenSeam", Fx.art("OpenSeam"), Enum.NormalId.Top, 1, part
			art.StudsPerTileU, art.StudsPerTileV = 5.2, 10.4
			local glow = Fx.part(cast, "Glow", V(0.2, 0.05, 1), Color3.fromHex("FFE9BC"), Enum.Material.Neon)
			glow.Transparency = 1
			plates[i] = { part = part, glow = glow, art = art, from = from, long = long, at = if hit then hit.Position else there, normal = if hit then hit.Normal else UP }
		end
		local number = if calm then 0 elseif lite then 4 else 9
		for i = 1, number do
			local far = 4.5 + (swing.long - 6.5) * (i - 0.5) / number
			local left = if i % 2 == 0 then 1 else -1
			local there = feet + face * far
			local hit = Fx.ray(there + UP * 2.5, UP * -6)
			local foot = if hit then hit.Position else there
			local ground = Fx.ground(foot + UP * 0.5)
			local a, b = roll(i, 3), roll(i, 8)
			local size = V(1.5 + 1.3 * a, 0.34, 1.9 + 1.5 * b)
			local part = Fx.part(cast, "Tile", size, ground.color, ground.material)
			part.CastShadow, part.Transparency = true, 1
			for _, picture in ground.pictures do
				picture:Clone().Parent = part
			end
			tiles[i] = { part = part, far = far, side = left, lean = 0.36 + 0.32 * b, high = 0.1 + 0.25 * a, turn = (a - 0.5) * 0.7, foot = foot }
		end
		for i, cut in swing.cuts do
			local hit = Fx.ray(cut.at - face * 1.5, face * 3)
			local normal = if hit and math.abs(hit.Normal.Y) < 0.4 then (hit.Normal * FLAT).Unit else -face
			local along = UP:Cross(normal)
			local spot = (if hit then hit.Position else cut.at) + normal * 0.07
			local half = if cut.wall then HOLE / 2 + 1.4 else 3
			local left, right = Fx.spot(cast, CFrame.fromMatrix(spot - along * half, along, normal)), Fx.spot(cast, CFrame.fromMatrix(spot + along * half, along, normal))
			local beam = Fx.beam(cast, "OpenCut", left, right, { LightInfluence = 0, LightEmission = 0.3, Segments = 1, CurveSize0 = 0, CurveSize1 = 0 })
			beam.Enabled = false
			local slice: Slice = { cut = cut, beam = beam, left = left, right = right, halves = {}, when = SLIDES + APART * (i - 1), side = if i % 2 == 0 then -1 else 1 }
			local wall = hit and hit.Instance
			if cut.wall and not calm and i <= (if lite then 1 else 3) then
				local base = (Fx.ray(spot + normal, UP * -8) or { Position = spot - UP * 3 }).Position.Y
				local top = spot.Y + 9
				for _, h in { 3, 6, 9, 12 } do -- how high this wall is
					if not Fx.ray(V(spot.X, spot.Y + h, spot.Z) + normal * 1.5, normal * -3) then
						local edge = Fx.ray(V(spot.X, spot.Y + h, spot.Z) - normal * 0.5, UP * -3.2)
						top = if edge then edge.Position.Y else spot.Y + h - 1
						break
					end
				end
				for _, upper in { false, true } do
					local low, high = if upper then spot.Y else base, if upper then top else spot.Y
					local part = Fx.part(cast, "Half", V(HOLE, math.max(0.5, high - low), 1.05), if wall then wall.Color else SAND, if wall then wall.Material else Enum.Material.Concrete)
					part.CastShadow, part.Transparency = true, 1
					for _, item in if wall then wall:GetChildren() else {} do
						if item:IsA("Texture") and (item.Face == Enum.NormalId.Front or item.Face == Enum.NormalId.Back or item.Face == Enum.NormalId.Left or item.Face == Enum.NormalId.Right) and not part:FindFirstChild("Face" .. item.ZIndex) then
							for _, where in { Enum.NormalId.Front, Enum.NormalId.Back } do
								local copy = item:Clone()
								copy.Name, copy.Face, copy.Parent = "Face" .. item.ZIndex, where, part
							end
						end
					end
					table.insert(slice.halves, { part = part, upper = upper, place = CFrame.lookAlong(V(spot.X, (low + high) / 2, spot.Z) - normal * 0.56, normal) })
				end
			end
			slices[i] = slice
		end
	end

	local function flies(c: number, swing: Swing, dt: number)
		-- It stands there, and it is gone
		local lasts = swing.lasts * swing.long / swing.full
		local v = span(c, STANDS, STANDS + math.max(0.08, lasts - 0.04))
		local first = math.min(8.4, swing.long)
		local front = first + (swing.long - first) * v
		local after = c - STANDS - lasts -- it is over
		local goes = if after < 0 then 0 else span(after, 0, 0.16)
		local grows = (swing.wide / 12) * (if calm then 1 else keys(c, { 0, 1.34, 0.035, 1.12, 0.08, 1.16, STANDS + lasts, 1.2 }))
		local thin = (1 - 0.45 * v) * (1 - goes)
		local tail = math.clamp((front - 1.5) / (DEEP * 0.86 * grows), 1, 1.9) -- at first its tail still hangs on the blade
		local long = if calm then 1 else tail + (1.2 - tail) * soft(span(v, 0.3, 0.75))
		-- It leans back, so that whoever has swung it sees all of its paper and not only an edge
		local place = CFrame.lookAlong(at - UP * 0.9 + face * (front - DEEP * 0.86 * grows * long), face) * A(0, 0, 0.42 + (if calm then 0 else 0.10 * math.sin(c * 21))) * A(0.52, 0, 0)
		if goes >= 1 then
			Fx.hide(crescent)
			Fx.hide(edge)
		else
			Fx.set(crescent, place, V(grows, (1.25 - 0.5 * v) * (1 - goes * 0.8), long * (1 - 0.5 * goes)), if calm then goes else goes ^ 2)
			Fx.set(edge, place, V(grows, math.max(0.15, 1.5 * thin), long * (1 - 0.5 * goes)), goes)
		end
		lampAt.WorldCFrame = CF(at + face * (front - 3) + UP)
		Fx.knock(lamp, c, { 0, 4.2, 0.05, 3, STANDS + lasts, 1.4, STANDS + lasts + 0.08, 0.5, STANDS + lasts + 0.2, 0 })

		-- The stroke of the blade
		if stroke then
			local wide = 11.5 * (0.92 + 0.16 * out(c / 0.12))
			stroke.Size, stroke.CFrame = V(wide, 0.05, wide), CFrame.lookAlong(at + UP * 0.35, face) * A(0.05, 0, 0.16) * A(0, math.pi + 0.5 * out(c / 0.14, 2) - 0.1, 0) -- on a top side the upper edge of a picture is at +Z
			local clear = if c > 0.24 then 1 else soft(span(c, 0.07, 0.24))
			for _, art in strokes do
				art.Transparency = clear
			end
		end

		-- The floor behind it
		local leaves = 1 - soft(span(c, 1.5, 2.5))
		for i, one in plates do
			local shown = math.clamp(front - 1 - one.from, 0, one.long)
			if shown < 0.2 or leaves <= 0 then
				one.art.Transparency, one.glow.Transparency = 1, 1
			else
				local snaps = if calm then 1 else keys(c - (one.from / swing.full) * swing.lasts, { 0, 1.35, 0.2, 1.05, 0.4, 1 })
				one.part.Size = V(5.2 * snaps, 0.05, shown)
				one.part.CFrame = lying(one.at + one.normal * (0.04 + 0.003 * i), one.normal, face) * CF(0, 0, one.long / 2 - shown / 2)
				local burns = keys(c - (one.from / swing.full) * swing.lasts, { 0, 0.75, 0.15, 0.42, 0.7, 0.26, 2.2, 0.1 })
				one.glow.Size, one.glow.CFrame = V(burns, 0.06, shown), one.part.CFrame + one.normal * 0.05
				one.glow.Transparency = 1 - leaves
				one.art.StudsPerTileU = 5.2 * snaps
				one.art.OffsetStudsV = one.from % 10.4 -- counted from its near end
				one.art.Transparency = 1 - leaves * (0.72 + 0.28 * (1 - soft(span(c, 0.2, 0.9))))
			end
		end
		for _, one in tiles do
			local since = c - STANDS - math.max(0, one.far - first) / math.max(1, swing.full) * swing.lasts
			if since < 0 or c > 2.7 then
				one.part.Transparency = 1
			else
				local rises = keys(since, { 0, 0, 0.05, 1.5, 0.13, 0.8, 0.2, 1.08, 0.27, 1 }) * (1 - soft(span(c, 1.9, 2.5)))
				one.part.Transparency = 0
				one.part.CFrame = lying(one.foot, UP, face) * CF(one.side * 0.55, 0, 0) * A(0, one.turn * rises, 0) * A(0, 0, one.side * one.lean * rises) * CF(one.side * (one.part.Size.X / 2 - 0.1), one.high * rises - 0.12, 0)
			end
		end

		-- Opened letters whirl after it. One of them has time
		for i, one in letters do
			local last = i == 1
			local back = ({ 9, 6, 12 })[i]
			local off = ({ -2.5, 3.5, 1 })[i]
			local age = c - STANDS
			if age < 0.02 then
				continue
			end
			local d = math.min(front - back * 0.55, swing.long * 0.8)
			local spot = at + face * math.max(3, d) + side * (off + 1.4 * math.sin(c * 6 + i * 2)) + UP * (0.5 + 2.2 * math.abs(math.sin(c * 4 + i)) * math.exp(-c * 0.7))
			local turned = CFrame.lookAlong(spot, -face) * A(c * (11 + 3 * i) * math.exp(-c * 0.8), c * 7, c * 5)
			local size = soft(span(age, 0.02, 0.12)) * 1.15
			if last and c > 0.9 then -- it sails back down in front of whoever opened it, turns over, and there is nothing in it
				local w = span(c, 0.9, 2.15)
				local low = at + face * math.min(6.5, swing.long * 0.5) + side * -1.2
				local sways = if calm then 0 else math.sin(c * 5.2) * (1 - w ^ 2)
				local here = low + UP * (5.2 * (1 - w) ^ 1.1 - 0.9) + side * 1.5 * sways
				local flips = math.pi * keys(c, { 1.9, 0, 2.02, 0, 2.14, 1.12, 2.2, 0.94, 2.26, 1 })
				local shakes = if c > 2.3 and c < 2.62 and not calm then 0.16 * math.sin(c * 60) else 0
				local eye = (workspace.CurrentCamera.CFrame.Position - here) * FLAT -- everybody is to see that it is empty
				turned = turned:Lerp(CFrame.lookAlong(here + UP * shakes, if eye.Magnitude > 1 then eye.Unit else -face) * A(0.15 * sways, 0, 0.35 * sways) * A(0, 0, flips), soft(span(c, 0.9, 1.25)))
				size = (1.15 + 0.45 * soft(span(c, 0.9, 1.3))) * (1 - soft(span(c, ENDS - 0.25, ENDS - 0.05)))
			elseif not last then
				size *= 1 - soft(span(c, 0.75, 1))
			end
			if size < 0.03 then
				Fx.hide(one)
			else
				Fx.set(one, turned, Vector3.one * size, 0)
			end
		end
		-- And slivers of paper all along
		if not calm and v < 1 then
			local now = math.floor(front / 5)
			if now > thrown then
				thrown = now
				local spot = at + face * (front - 6)
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(spot, (face + UP * 0.5).Unit)), "OpenSliver", 3, { LightInfluence = 0.3, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(70, 50), Speed = N(9, 26), Lifetime = N(0.55, 1.2), Acceleration = UP * -11, Drag = 1.6, Size = S({ K(0, 0.5, 0.2), K(0.15, 2, 0.7), K(0.75, 1.5, 0.5), K(1, 0) }), Rotation = N(0, 360), RotSpeed = N(-260, 260) })
				if now % 2 == 0 then
					Fx.throw(Fx.spot(cast, CFrame.lookAlong(spot, (face + UP * 0.8).Unit)), "OpenLetter", 1, { LightInfluence = 0.3, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(80, 40), Speed = N(8, 20), Lifetime = N(0.7, 1.2), Acceleration = UP * -12, Drag = 1.4, Size = S({ K(0, 0.3), K(0.15, 1.5, 0.3), K(0.8, 1.3, 0.3), K(1, 0) }), Rotation = N(0, 360), RotSpeed = N(-200, 200) })
				end
				puffs(cast, CFrame.lookAlong(at - UP * 2.3 + face * (front - 3), face), 3, N(6, 14), 1.3, 85, 20)
			end
		end
		Fx.beat(cast, c, STANDS + lasts, "over", function()
			if not calm then
				local spot = at + face * swing.long
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(spot, -face)), "OpenSliver", 7, { LightInfluence = 0.3, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(85, 60), Speed = N(8, 24), Lifetime = N(0.6, 1.3), Acceleration = UP * -12, Drag = 1.5, Size = S({ K(0, 0.6), K(0.12, 2.1, 0.7), K(0.75, 1.5, 0.5), K(1, 0) }), Rotation = N(0, 360), RotSpeed = N(-260, 260) })
				if swing.long < swing.full - 1 then
					puffs(cast, CFrame.lookAlong(spot - face, -face), 7, N(8, 18), 2, 80, 50)
				end
			end
		end)

		-- What it has opened: first only a line of light
		local clock = c + swing.late -- seconds since the swing of the server, which opens the walls by that
		for i, one in slices do
			local passed = c - STANDS - math.max(0, one.cut.far - first) / swing.full * swing.lasts
			local opens = clock - one.when
			local draws = if calm then 1 else out(passed / 0.09, 2)
			local line = if passed < 0 then 0 elseif opens < 0 then 1 else 1 - soft(span(opens, 0.1, 0.4))
			one.beam.Enabled = line > 0.02
			if line > 0.02 then
				local thick = if calm then 0.8 else keys(passed, { 0, 2.6, 0.07, 0.9, 0.3, 0.7 }) + 1.2 * math.exp(-math.abs(opens) * 22)
				one.beam.Width0, one.beam.Width1, one.beam.Transparency = thick, thick, S(1 - line * draws)
			end
			for _, half in one.halves do
				if opens < -0.06 or opens > 0.85 then
					half.part.Transparency = 1
				elseif half.upper then -- slides off along the line, slowly, and then all at once
					local far = 0.9 * soft(opens / 0.12) + 9 * math.max(0, opens - 0.1) ^ 1.8
					local falls = 30 * math.max(0, opens - 0.36) ^ 2
					half.part.CFrame = half.place * CF(one.side * far, -falls - far * 0.05, 0) * A(0.25 * math.max(0, opens - 0.36), 0, -one.side * 1.5 * math.max(0, opens - 0.34) ^ 1.4)
					half.part.Transparency = soft(span(opens, 0.62, 0.82))
				else
					local sinks = 26 * math.max(0, opens - 0.3) ^ 2
					half.part.CFrame = half.place * CF(0, -sinks, 0) * A(-0.3 * math.max(0, opens - 0.3), 0, 0)
					half.part.Transparency = soft(span(opens, 0.5, 0.75))
				end
			end
			Fx.beat(cast, clock, one.when, `slides{i}`, function()
				if one.cut.wall then
					heard("LoSlide", one.cut.at, 0.8, 80)
				end
				if not calm then
					for k = -1, 1 do
						puffs(cast, CFrame.lookAlong(one.cut.at - face * 0.5 + side * k * 2.6, (-face - UP * 0.4).Unit), 2, N(2, 6), 1.1, 50, 20)
					end
				end
			end)
			Fx.beat(cast, clock, one.when + 0.42, `falls{i}`, function()
				heard("LoCrash", one.cut.at, 0.8, 100)
				if not calm then
					puffs(cast, CFrame.lookAlong(one.cut.at - UP * 2, -face), if one.cut.wall then 8 else 4, N(8, 20), 2.3, 85, 25)
				end
			end)
		end
		Fx.beat(cast, clock, CLICK, "click", function()
			heard("LoClick", at, 0.7, 50)
		end)
		Fx.beat(cast, c, 2.34, "nothing", function() -- but one puff of dust
			if not calm then
				puffs(cast, CF(at + face * math.min(6.5, swing.long * 0.5) - side * 1.2 - UP * 1.7) * A(-math.pi / 2, 0, 0), 2, N(1, 2), 0.7, 20, 20)
			end
		end)
		if (mine or (at - workspace.CurrentCamera.CFrame.Position).Magnitude < 20) and c < 0.5 then
			Fx.push(keys(c, { 0, -6, 0.03, 6, 0.16, 3, 0.5, 0 }), keys(c, { 0, 0, 0.04, 0.45, 0.2, 0 }))
		end
	end

	cast = Fx.start(`Opener {event.by}`, event.when, WAITS, function(t, dt)
		if not crescent then
			build()
		end
		local swing = opener.swing
		local character = player and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local worn = soft(span(t, -BEGINS, -BEGINS + 0.06)) * (1 - soft(span(t, 1, 1.25)))
		if root and worn > 0.02 and not (mine and player and Fx.own(player)) then -- it hangs on the left hip for as long as it is needed
			Fx.set(sheath, root.CFrame * CF(-1.1, -0.95, -0.2) * A(-0.55, 0, 0), Vector3.one * worn, 0)
		else
			Fx.hide(sheath)
		end
		if swing then
			local c = t - swing.at
			if #plates == 0 then
				lay(swing)
				heard("LoSwing", at, 1, 120)
				if mine then
					Fx.ink(cast, at + face * 12)
				end
			end
			flies(c, swing, dt)
			return
		end
		local p = t / pace
		Fx.beat(cast, p, -BEGINS, "draws", function()
			heard("LoDraw", at, 0.7, 60)
		end)
		Fx.beat(cast, p, -0.30, "glint", function()
			Fx.throw(Fx.spot(cast, CF(at + side * 1.6 + UP * 1.3 + face * 0.4)), "HugeGlint", 1, { LightInfluence = 0, Speed = 0, Lifetime = N(0.16), ZOffset = 2, Size = S({ K(0, 0.2), K(0.35, 3.4), K(1, 0.1) }), Rotation = N(10, 30) })
		end)
		Fx.beat(cast, p, -0.22, "inward", function() -- what lies about is drawn to the blade
			if not calm then
				local middle = at + side * 1.8 + UP * 0.8
				for i = 0, 5 do
					local turn = i * math.pi / 3
					local from = middle + (face * math.cos(turn) + side * math.sin(turn)) * 7 - UP * 1.6
					Fx.throw(Fx.spot(cast, CFrame.lookAt(from, middle)), if i % 2 == 0 then "OpenSliver" else "PaperPuff", 2, { Color = if i % 2 == 0 then Color3.new(1, 1, 1) else SAND, LightInfluence = 0.4, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(9, 9), Speed = N(44, 56), Lifetime = N(0.1, 0.13), Size = S({ K(0, 1.1, 0.3), K(1, 0.2) }), Rotation = N(0, 360) })
				end
			end
		end)
		lamp.Enabled = false
		if mine then
			Fx.push(keys(p, { -0.3, 0, -0.1, -6 }), 0)
		end
	end)
	opener = { cast = cast, swing = nil }
	openers[event.by] = opener
	table.insert(cast.undo, function()
		if openers[event.by] == opener then
			openers[event.by] = nil
		end
	end)
	if player and not calm then
		local link = RunService.Stepped:Connect(function()
			local character = player.Character
			if not character or not character.Parent or Fx.own(player) then
				return
			end
			local t = workspace:GetServerTimeNow() - event.when
			local swing = opener.swing
			if not swing then
				local p = t / pace
				Poses.apply(character, DRAWS, soft(span(p, -BEGINS, -BEGINS + 0.06)))
				Poses.apply(character, WAITING, out(span(p, -0.24, -0.12)) * (1 - soft(span(t, 0.35, WAITS))))
				return
			end
			local c = t - swing.at
			if c < 1.05 then
				Poses.apply(character, WAITING, if c < 0.05 then 1 else 0)
				Poses.apply(character, SWUNG, out(span(c, -0.02, 0.05), 2) * (1 - soft(span(c, 0.36, 0.46))))
				Poses.apply(character, DRAWS, soft(span(c, 0.36, 0.45)) * (1 - soft(span(c, 0.75, 1.05))))
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
	return opener
end

function GearFxOpener.Cast(event: any)
	if not Fx.far(event.at) then
		start(event)
	end
end

function GearFxOpener.Swing(event: any)
	local opener = openers[event.by]
	if not opener or opener.swing then
		if Fx.far(event.at) then
			return
		end
		opener = start({ at = event.at, face = event.face, when = event.when, from = event.when - BEGINS, by = event.by })
	end
	local full = math.max(8, event.full or 40)
	local t = workspace:GetServerTimeNow() - opener.cast.when
	opener.swing = { at = t, late = math.clamp(t, 0, 0.4), long = math.clamp(event.long or full, 4, full), wide = event.wide or 12, lasts = event.flies or 0.5, full = full, cuts = event.cuts or {} }
	opener.cast.ends = t + ENDS
end

function GearFxOpener.Off(event: any)
	local opener = openers[event.by]
	if opener and not opener.swing then
		Fx.stop(opener.cast.name)
	end
end

-- Its wind under a monster: a small one is lifted off its feet, turns over once and lands on its own two again. A large one leans back.
function GearFxOpener.Blow(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or Fx.far(event.at) then
		return
	end
	local calm = Fx.calm()
	local face = (event.face or Vector3.zAxis) :: Vector3
	local axis = UP:Cross(face).Unit
	local tall = root.Size.Y
	local heavy = tall > 11
	local above = Fx.ray(root.Position, UP * 20)
	local rises = math.clamp(tall * 0.85, 1.5, math.max(1.5, math.min(7.5, if above then (above.Position.Y - root.Position.Y) - tall * 0.6 else 7.5)))
	local cast: Fx.Cast
	local when = workspace:GetServerTimeNow()
	cast = Fx.start(`Blown over {Fx.id(body)}`, when, 1.5, function(t)
		if not body.Parent then
			Fx.stop(cast.name)
			return
		end
		if calm or heavy then
			Fx.Tugs[body] = CFrame.fromAxisAngle(axis, keys(t, { 0, 0, 0.1, if calm then 0.12 else 0.32, 0.5, 0.05, 0.8, 0 }))
		else
			local high = keys(t, { 0, 0, 0.9, 0 }) + math.max(0, 1 - ((t - 0.42) / 0.42) ^ 2) * rises + (if t > 0.84 then math.abs(math.sin((t - 0.84) * 13)) * 0.8 * (1 - span(t, 0.84, 1.3)) else 0)
			local turn = math.pi * 2 * soft(span(t, 0.02, 0.8))
			-- it turns round its own middle
			local spin = CFrame.fromAxisAngle(axis, turn) * CFrame.fromAxisAngle(face, 0.3 * math.sin(t * 9) * (1 - span(t, 0.6, 1)))
			local middle = UP * tall * 0.45
			Fx.Tugs[body] = CF(UP * high + middle - spin * middle) * spin
		end
		Fx.beat(cast, t, 0.84, "lands", function()
			if not calm and not heavy then
				puffs(cast, CF(root.Position - UP * tall * 0.45), 5, N(6, 13), 1.6, 180, 8)
			end
		end)
	end)
	table.insert(cast.undo, function()
		Fx.Tugs[body] = nil
	end)
	if not calm then
		Fx.throw(Fx.spot(cast, CFrame.lookAlong(root.Position, (face + UP).Unit)), "OpenSliver", 5, { LightInfluence = 0.3, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(60, 60), Speed = N(10, 24), Lifetime = N(0.5, 1), Acceleration = UP * -12, Drag = 1.5, Size = S({ K(0, 0.5), K(0.15, 1.9, 0.6), K(0.75, 1.3, 0.4), K(1, 0) }), Rotation = N(0, 360), RotSpeed = N(-260, 260) })
	end
end

return GearFxOpener
