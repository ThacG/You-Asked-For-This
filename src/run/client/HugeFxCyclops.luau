--!strict
-- The cyclops: what he tears out of the ground, the streak behind what he throws, how it comes apart where it lands, and the stars when
-- somebody shone into his eye. The story and its times are in vfx/HugeCyclops/BRIEF.md. HugeController says what he does, the server decides
-- everything else. What he throws is a rock, a bathtub (Thing) or a garden shed (House), see Concept_Huge_Throws_Sheet.png.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxCyclops = {}

local V, NEW, TURN = Vector3.new, CFrame.new, CFrame.Angles
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, out, over, roll = GearFx.span, GearFx.soft, GearFx.out, GearFx.over, GearFx.roll
local STAYS = 3.4 -- seconds after it landed until nothing is left
local TAIL = 0.95 -- seconds of its way that the streak behind something in the air is long
local WIDE = { Rock = 1, Thing = 0.95, House = 1.25 } :: { [string]: number }
local hex = Color3.fromHex
local STONE, STONE2, MOSS = hex("8E8C93"), hex("77757E"), hex("7E9A3C")
local STONE3, STONE4 = hex("B4B0B2"), hex("CBC6C4") -- where it broke
local TUB, BRASS, FOAM, DUCK, BILL = hex("F1E6CF"), hex("B98B3E"), hex("FFFFFF"), hex("FFD42E"), hex("FF7F2A")
local RED, RED2, TIMBER, RUST, RUST2, DOOR, DOOR2 = hex("A8433A"), hex("8C342F"), hex("C2A277"), hex("B9562F"), hex("94664F"), hex("6C9455"), hex("557A44")
local CREAM = hex("FFF3DC")
local WOOD, SMOOTH, METAL = Enum.Material.WoodPlanks, Enum.Material.SmoothPlastic, Enum.Material.Metal

local function name(now: any, what: string): string
	return `HugeCyclops{now.part:GetAttribute("Index") or 0}{what}`
end

-- The pick -----------------------------------------------------------------------------------------------------------------------------------------------

-- His hand is down and closes. at: the spot on the ground. held: where the thing is right now, or nothing once it has left his hand.
function HugeFxCyclops.pick(now: any, at: Vector3, held: () -> Vector3?)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local scale, calm = now.scale, GearFx.calm()
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at)
	local middle = NEW(at)
	local half = 8 * scale
	local plates, clods, hole, torn, pour
	local crumbled = 0
	cast = GearFx.start(name(now, "Pick"), workspace:GetServerTimeNow(), 5, function(t)
		if not plates then
			plates = HugeFx.plates(cast, soil, 7, half)
			clods = HugeFx.clods(cast, soil, 9, at + UP, half * 0.6, 15, 34 * scale, 2 * scale)
			hole, torn = HugeFx.hole(cast, at)
			pour = HugeFx.pour(cast, soil, 7 * scale)
			HugeFx.dust(cast, soil, at, half * 1.35, 7, 6 * scale, 14)
			HugeFx.crumbs(cast, soil, NEW(at + UP * 2), 14, 1 * scale, 44, 50, 1.3)
		end
		local size = half * 2.9 * over(math.min(1, t / 0.12), 1)
		hole.Size, torn.Transparency = V(size, 0.05, size), soft(span(t, 3.6, 4.7))
		HugeFx.open(plates, middle, function(one)
			return HugeFx.settle(t, one, 2.6, calm)
		end)
		HugeFx.fly(clods, t)
		-- what was attached to it pours back while the arm goes up
		local thing = held()
		if thing and t < 1.5 then
			local top = thing - UP * 3 * scale
			local high = top.Y - at.Y
			local share = span(t, 0.12, 0.3) * (1 - span(t, 0.8, 1.45))
			local foot = V(top.X, at.Y + 0.3, top.Z):Lerp(V(at.X, at.Y + 0.3, at.Z), 0.5)
			HugeFx.run(pour, top, if high > 1 then foot else top, if high > 2 then share else 0)
			if share > 0.25 and t > crumbled then
				crumbled = t + 0.2
				HugeFx.crumbs(cast, soil, NEW(top), 2, 1.1 * scale, 9, 120, 1.2)
			end
		else
			pour.beam.Enabled = false
		end
	end)
end

-- Its pieces --------------------------------------------------------------------------------------------------------------------------------------------------

type Piece = { part: BasePart, at: CFrame }
local function set(list: { Piece }, frame: CFrame, clear: number?)
	for _, one in list do
		one.part.CFrame = frame * one.at
		one.part.Transparency = clear or 0
	end
end
local function piece(cast: GearFx.Cast, size: Vector3, at: CFrame, color: Color3, material: Enum.Material?, shape: string?): Piece
	local part = GearFx.part(cast, "Piece", size, color, material or SMOOTH, if shape == "Wedge" then "WedgePart" else "Part")
	if shape and shape ~= "Wedge" then
		(part :: Part).Shape = (Enum.PartType :: any)[shape]
	end
	part.CastShadow = true
	return { part = part, at = at }
end

-- The door of the shed in its frame. It stands on 0 and falls round its lower edge.
local function door(cast: GearFx.Cast, k: number): { Piece }
	local list = {
		piece(cast, V(4.4, 8.4, 0.55) * k, NEW(0, 4.2 * k, 0), DOOR, WOOD),
		piece(cast, V(4.3, 0.8, 0.9) * k, NEW(0, 6.6 * k, 0), DOOR2), piece(cast, V(4.3, 0.8, 0.9) * k, NEW(0, 1.9 * k, 0), DOOR2),
		piece(cast, V(0.9, 9.4, 1.2) * k, NEW(-2.65 * k, 4.7 * k, 0), TIMBER, WOOD), piece(cast, V(0.9, 9.4, 1.2) * k, NEW(2.65 * k, 4.7 * k, 0), TIMBER, WOOD),
		piece(cast, V(7.2, 1, 1.5) * k, NEW(0, 9.5 * k, 0), TIMBER, WOOD),
		piece(cast, Vector3.one * 0.9 * k, NEW(1.5 * k, 4.2 * k, -0.6 * k), BRASS, METAL, "Ball"), piece(cast, Vector3.one * 0.9 * k, NEW(1.5 * k, 4.2 * k, 0.6 * k), BRASS, METAL, "Ball"),
	}
	return list
end
-- The duck of the bathtub. It looks to -Z.
local function duck(cast: GearFx.Cast, k: number): { Piece }
	return {
		piece(cast, V(2.6, 2.6, 2.6) * k, NEW(0, 1.2 * k, 0), DUCK, SMOOTH, "Ball"), piece(cast, V(1.9, 1.9, 1.9) * k, NEW(0, 2.9 * k, -0.75 * k), DUCK, SMOOTH, "Ball"),
		piece(cast, V(1.1, 0.4, 1) * k, NEW(0, 2.75 * k, -1.9 * k), BILL), piece(cast, V(1.4, 1.1, 1.5) * k, NEW(0, 1.9 * k, 1.35 * k) * TURN(0.5, 0, 0), DUCK, SMOOTH, "Wedge"),
		piece(cast, V(0.35, 0.35, 0.35) * k, NEW(-0.55 * k, 3.25 * k, -1.5 * k), GearFx.INK, SMOOTH, "Ball"), piece(cast, V(0.35, 0.35, 0.35) * k, NEW(0.55 * k, 3.25 * k, -1.5 * k), GearFx.INK, SMOOTH, "Ball"),
	}
end
-- A piece of the real rock, if its model is here. share: how much of it, each way. k: how big the whole one was in the air. bit: which of its broken pieces.
local function chip(cast: GearFx.Cast, share: Vector3, k: number, bit: string?): BasePart?
	local set = game:GetService("ReplicatedStorage"):FindFirstChild("CreaturePieces")
	local ready = set and set:FindFirstChild(if bit then "CyclopsRock" .. bit else "CyclopsRock")
	if not ready or not ready:IsA("BasePart") then
		return nil
	end
	local part = ready:Clone() :: BasePart
	part.Name, part.Size = "Shard", ready.Size * share * k
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, true
	part.Parent = cast.folder
	return part
end
-- One half of the rock: its old skin outside, and inside the clean light side where it broke. hand: which half.
local function half(cast: GearFx.Cast, k: number, hand: number): { Piece }
	local turn = TURN(0, if hand > 0 then -math.pi / 2 else math.pi / 2, 0) -- the high side of a wedge looks to its back
	local skin = chip(cast, V(0.62, 0.95, 0.95), 1.15 * k)
	local list: { Piece } = if skin then { { part = skin, at = NEW(hand * 2.7 * k, 3.9 * k, 0) } } else {
		piece(cast, V(7, 4.6, 3.8) * k, NEW(hand * 2 * k, 4.4 * k, 0) * turn, STONE, Enum.Material.Slate, "Wedge"), piece(cast, V(4.2, 2.3, 7.4) * k, NEW(hand * 2.2 * k, 1.1 * k, 0), STONE2, Enum.Material.Slate),
		piece(cast, V(5, 3, 2.6) * k, NEW(hand * 1.5 * k, 5.9 * k, 0.4 * k) * turn, MOSS, Enum.Material.Grass, "Wedge"),
	}
	for _, row in { { V(5.4, 4.2, 1.7), 5.1, 0.3 }, { V(7.2, 3.4, 2.3), 1.9, -0.2 }, { V(3, 2.6, 2.6), 4.3, 2.4 } } :: { { any } } do -- the break, in three facets
		table.insert(list, piece(cast, row[1] * k, NEW(hand * 0.5 * k, row[2] * k, row[3] * k) * turn * TURN(0, math.pi, 0), if row[3] > 1 then STONE3 else STONE4, SMOOTH, "Wedge"))
	end
	return list
end

local SHARDS = { -- what flies apart: how big, its colour, what it is made of
	Rock = { -- one of its three broken models and how big, and what stands in for it while that is not loaded. Between them two splinters
		{ V(3.4, 3, 2.8), STONE, SMOOTH, V(1.15, 1.15, 1.15), "WedgePart", "BitA" }, { V(3, 2.4, 3.2), STONE4, SMOOTH, V(1, 1, 1), "CornerWedgePart", "BitC" }, { V(1.1, 4.2, 1.5), STONE3, SMOOTH, nil, "WedgePart" }, { V(2, 1.7, 2), STONE2, SMOOTH, V(0.75, 0.75, 0.75), "WedgePart", "BitB" },
		{ V(2.6, 2, 3.4), STONE4, SMOOTH, V(1.1, 1.1, 1.1), "WedgePart", "BitB" }, { V(2.5, 2.1, 2.2), STONE, SMOOTH, V(0.75, 0.75, 0.75), "CornerWedgePart", "BitA" }, { V(2, 1.6, 1.4), STONE3, SMOOTH, V(0.7, 0.7, 0.7), "CornerWedgePart", "BitC" }, { V(0.8, 2.8, 1.1), STONE4, SMOOTH, nil, "WedgePart" },
	},
	Thing = { { V(4.4, 0.55, 3.2), TUB, SMOOTH }, { V(0.7, 5.2, 0.7), BRASS, METAL }, { V(3.2, 0.55, 2.6), TUB, SMOOTH }, { V(1.5, 1.9, 1.5), BRASS, METAL }, { V(3.8, 0.55, 2), TUB, SMOOTH }, { V(2, 0.55, 2.2), TUB, SMOOTH }, { V(0.6, 2.8, 0.6), BRASS, METAL }, { V(1.5, 1.9, 1.5), BRASS, METAL }, { V(2.8, 0.55, 1.6), TUB, SMOOTH } },
	House = { { V(1, 7.5, 0.9), TIMBER, WOOD }, { V(4.6, 0.4, 3.4), RUST, METAL }, { V(1.7, 5.8, 0.5), RED, WOOD }, { V(3.4, 0.4, 2.8), RUST2, METAL }, { V(1.6, 4.4, 0.5), RED2, WOOD }, { V(0.9, 5.4, 0.9), TIMBER, WOOD }, { V(1.7, 3.2, 0.5), RED, WOOD }, { V(3.9, 0.4, 2.2), RUST, METAL }, { V(1.5, 1.5, 1.5), RUST, SMOOTH }, { V(1.6, 5, 0.5), RED, WOOD }, { V(0.8, 3, 0.8), TIMBER, WOOD } },
} :: { [string]: { { any } } }

local WAVES = { { 2.7, 10, 17, 11, 0, 0.3 }, { -1.3, 12, 13, 10, 0.02, 0.26 }, { 1.2, 12, 15, 10, 0.03, 0.28 }, { -2.5, 9, 11, 9, 0.05, 0.22 }, { 0.2, 11, 8, 8, 0.05, 0.18 } } -- of the ground, as in HugeFxWorm

-- The throw ------------------------------------------------------------------------------------------------------------------------------------------------------

-- From the swing until the last piece is gone. one: the throw of HugeController. where: its place at a share of its way.
local count = 0
function HugeFxCyclops.throw(now: any, one: any, what: string, radius: number, where: (number) -> Vector3): string
	count += 1
	local id = name(now, `Throw{count}`)
	if not GearFx.on() or not (HugeFx.seen(one.to) or HugeFx.seen(one.from)) then
		return id
	end
	local calm = GearFx.calm()
	local list, k = SHARDS[what] or SHARDS.Rock, math.clamp(radius / 9, 0.6, 1.3) * (WIDE[what] or 1)
	local way = (one.to - one.from) * FLAT
	way = if way.Magnitude > 1 then way.Unit else Vector3.zAxis
	local at: Vector3, lasts = HugeFx.level(one.to), one.lands - one.start
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at)
	local front, back = nil :: Attachment?, nil :: Attachment?
	local streak: Beam?
	local dropped = -99
	local hole, torn, plates, clods, halves, star
	local waves = {}
	local face = CFrame.lookAlong(at, -way)
	cast = GearFx.start(id, one.lands, STAYS, function(t)
		if t < 0 then -- in the air, and the streak behind it
			local share = 1 + t / lasts
			if not streak then
				front, back = GearFx.spot(cast, NEW(one.from)), GearFx.spot(cast, NEW(one.from))
				streak = GearFx.beam(cast, "HugeStreak", front :: Attachment, back :: Attachment, { Width0 = 15 * k, Width1 = 10 * k, Segments = 10, LightInfluence = 0.3, Color = ColorSequence.new(CREAM) })
			end
			local beam = streak :: Beam
			beam.Enabled = share > 0.01
			if share > 0.01 then
				local head, tail = where(share), where(math.max(0, share - TAIL / lasts))
				local ahead = where(math.min(1, share + 0.01)) - head
				local a, b = -ahead.Unit, tail - where(math.max(0, share - TAIL / lasts) + 0.01)
				local side = if math.abs(a.Y) > 0.98 then Vector3.xAxis else UP
				local long = (head - tail).Magnitude;
				(front :: Attachment).WorldCFrame = CFrame.fromMatrix(head, a, side:Cross(a).Unit)
				;(back :: Attachment).WorldCFrame = CFrame.fromMatrix(tail, if b.Magnitude > 0.001 then b.Unit else a, side:Cross(a).Unit)
				beam.CurveSize0, beam.CurveSize1 = long * 0.3, long * 0.3
				beam.Transparency = NumberSequence.new(0.05)
				if t - dropped > 0.17 and share < 0.9 then
					dropped = t
					HugeFx.crumbs(cast, soil, NEW(head - UP * 2), 2, 1.1 * k, 6, 180, 1.3)
				end
			end
			return
		end
		if not clods then
			if streak then
				streak:Destroy()
			end
			plates = HugeFx.plates(cast, soil, 8, radius * 0.72)
			hole, torn = HugeFx.hole(cast, at)
			clods = {}
			for i = 1, HugeFx.some(#WAVES) do
				local row = WAVES[i]
				waves[i] = HugeFx.jet(cast, soil, row[1], radius * 0.55, row[2] * k, row[3] * k, row[4] * k, row[5], row[6])
			end
			local camera = workspace.CurrentCamera
			local eyes = if camera then (camera.CFrame.Position - at) * FLAT else Vector3.zero
			for i = 1, HugeFx.some(#list) do
				local row = list[i]
				local a, b, c = roll(cast.seed, i + 400), roll(cast.seed, i + 420), roll(cast.seed, i + 440)
				local part = (if row[4] then chip(cast, row[4], 1.25 * k, row[6]) else nil) or GearFx.part(cast, "Shard", row[1] * k * (if what == "Rock" then 1.2 else 1), row[2], row[3], row[5] or "Part")
				part.CastShadow = true
				local turn = (i + a * 0.7) / #list * math.pi * 2
				local side = V(math.sin(turn), 0, math.cos(turn))
				table.insert(clods, HugeFx.clod(cast, part, at + side * radius * 0.25 + UP * 2 * k, (side * (11 + 15 * b) + way * 7) * (if eyes.Magnitude > 1 and eyes.Unit:Dot(side) > 0.55 then 0.3 else 1) + UP * (26 + 26 * c), at.Y, 0.8 + 0.7 * a, i))
			end
			if what == "House" then
				star = door(cast, k * 1.05)
			elseif what == "Thing" then
				star = duck(cast, k * 2)
			else
				halves = { half(cast, k * 1.45, -1), half(cast, k * 1.45, 1) }
			end
		end
		GearFx.beat(cast, t, 0, "Crash", function()
			HugeFx.dust(cast, soil, at, radius * 1.1, 7, 5.5 * k, 24)
			HugeFx.dust(cast, soil, at + way * radius * 0.7, radius * 0.45, 3, 7.5 * k, 7) -- and a pile that stays a moment behind what is left
			if what == "Thing" then -- and all of its bubbles
				local foam = table.clone(soil)
				foam.dust = FOAM
				HugeFx.dust(cast, foam, at + UP * 4 * k, radius * 0.35, 6, 6 * k, 15)
			end
			HugeFx.crumbs(cast, soil, NEW(at + UP * 2), 18, 1.1 * k, 62, 52, 1.5)
		end)
		local size = radius * 2.9 * over(math.min(1, t / 0.12), 1)
		hole.Size, torn.Transparency = V(size, 0.05, size), soft(span(t, STAYS - 1.1, STAYS - 0.2))
		HugeFx.open(plates, NEW(at), function(one_)
			return 0.62 * HugeFx.settle(t, one_, 1.9, calm)
		end)
		HugeFx.fly(clods, t)
		for _, wave in waves do
			HugeFx.spout(wave, face, t)
		end
		local sinks = soft(span(t, 2.5, 3.3))
		if halves then -- they fall apart and rock until they lie still
			for i, list_ in halves do
				local hand = if i == 1 then -1 else 1
				local lean = if calm then 0.5 else 0.5 * out(t / 0.18) + 0.34 * math.exp(-2.6 * t) * math.sin(t * 10 + hand * 0.6)
				set(list_, face * NEW(hand * (0.6 + 1.9 * out(t / 0.25)) * k, -7 * k * sinks - 0.3, 0) * TURN(0, hand * 0.25, -hand * lean), if sinks >= 1 then 1 else 0)
			end
		elseif what == "House" and star then -- the door did not get the message. It thinks about it, and falls over
			local lean = if calm then 1.5 else 0.05 * math.sin(t * 13) * math.exp(-4 * t) + 0.09 * soft(span(t, 0.62, 0.78)) * (1 - soft(span(t, 0.82, 0.98))) - 1.5 * span(t, 1.1, 1.62) ^ 2.4
			if t > 1.62 and not calm then -- flat, with one small hop
				lean = -1.5 + 0.13 * math.abs(math.sin((t - 1.62) * 11)) * math.exp(-6 * (t - 1.62))
			end
			set(star, face * NEW(0, 0.2 - 2 * sinks, 0) * TURN(if calm then -1.5 else lean, 0, 0), if sinks >= 1 then 1 else 0)
			if not calm then
				GearFx.beat(cast, t, 1.62, "Flat", function()
					HugeFx.dust(cast, soil, at - way * 5 * k, 4.5 * k, 6, 4.5 * k, 14)
				end)
			end
		elseif star then -- the duck comes down last, sits where the tub was, looks to both sides, and hops once
			local fall = span(t, 0.1, 0.72)
			local high = if calm then 0 elseif t < 0.72 then 15 * k * 4 * fall * (1 - fall) + 1.5 * (1 - fall) else 1.6 * k * math.max(0, math.sin(span(t, 0.72, 0.94) * math.pi)) + 3.2 * k * math.max(0, math.sin(span(t, 1.5, 1.85) * math.pi))
			local look = if calm then 0 elseif t < 0.72 then (0.72 - t) * 9 else 0.7 * (soft(span(t, 1, 1.1)) - 2 * soft(span(t, 1.28, 1.38)) + soft(span(t, 1.5, 1.7)))
			set(star, face * NEW(0, high - 4 * k * sinks, 0) * TURN(0, look, if calm or t > 0.72 then 0 else (0.72 - t) * 5), if sinks >= 1 then 1 else 0)
			if not calm then
				GearFx.beat(cast, t, 0.72, "Duck", function()
					HugeFx.dust(cast, soil, at, 1.8 * k, 4, 3 * k, 8)
				end)
			end
		end
	end)
	return id
end

-- The eye ---------------------------------------------------------------------------------------------------------------------------------------------------------

local function board(cast: GearFx.Cast, art: string): (BillboardGui, ImageLabel, Attachment)
	local gui, image, spot = Instance.new("BillboardGui"), Instance.new("ImageLabel"), GearFx.spot(cast, CFrame.identity)
	gui.Name, gui.Adornee, gui.LightInfluence, gui.MaxDistance, gui.Enabled = art, spot, 0.15, HugeFx.FAR, false
	image.BackgroundTransparency, image.Image, image.Size, image.AnchorPoint, image.Position = 1, GearFx.art(art), UDim2.fromScale(1, 1), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	image.Parent, gui.Parent = gui, cast.folder
	return gui, image, spot
end

local DIZZY = { { 11, 0, 1 }, { 6.4, 1.15, 0.96 }, { 8.6, 2.5, 1.04 }, { 5.6, 3.55, 0.98 }, { 9.6, 4.9, 1.02 } } -- how big, where on the ring, how far out

-- since: when he was blinded, over: when he sees again. head: where his head is right now.
function HugeFxCyclops.blind(now: any, since: number, ends: number, head: () -> CFrame)
	if not GearFx.on() or not HugeFx.seen(head().Position) then
		return
	end
	local scale, calm, hard = now.scale, GearFx.calm(), GearFx.flashes()
	local cast: GearFx.Cast
	local long = math.max(1, ends - since)
	local burst, burstPic, burstAt
	local stars = {}
	cast = GearFx.start(name(now, "Blind"), since, long, function(t)
		local middle = head()
		if not burst then
			burst, burstPic, burstAt = board(cast, "HugeOuch")
			burstPic.ImageTransparency = if hard then 0 else 0.35
			for i, row in DIZZY do
				local gui, image, spot = board(cast, "HugeStar")
				local tail = GearFx.spot(cast, CFrame.identity)
				stars[i] = { gui = gui, image = image, spot = spot, tail = tail, row = row, beam = GearFx.beam(cast, "HugeStreak", spot, tail, { Width0 = row[1] * 0.42, Width1 = row[1] * 0.2, Segments = 10, LightInfluence = 0.15, Color = ColorSequence.new(CREAM), Enabled = false }) }
			end
		end
		-- the star behind his head: there at once, one shake, gone. Without flashes it swells and sinks
		local size = if hard then 46 * (if t < 0.14 then over(t / 0.14, 2.4) elseif t < 0.34 then 1 - 0.06 * math.sin(t * 60) else 1 - soft(span(t, 0.34, 0.5)) ^ 2) else 38 * math.sin(math.pi * span(t, 0, 0.9))
		burst.Enabled = t >= 0 and t < (if hard then 0.5 else 0.9)
		burst.Size, burstAt.WorldCFrame = UDim2.fromScale(size * scale, size * scale), middle * NEW(0, 6 * scale, 0)
		burstPic.Rotation = if hard then (if t < 0.07 then -9 elseif t < 0.2 then 5 else -2) else 0
		-- and the ones that go round it, tilted like a hat
		local ring = NEW(middle.Position + UP * 19 * scale) * TURN(0.2 + 0.1 * math.sin(t * 1.3), 0, 0.14 * math.sin(t * 0.9 + 1))
		for i, one in stars do
			local row = one.row
			local goes = long - 1 + (i * 3 % 5) * 0.18 -- one after another in the last second
			local grow = (if calm then soft(span(t, 0.2, 0.6)) else over(span(t, 0.16 + i * 0.05, 0.46 + i * 0.05), 2.2)) * (1 - soft(span(t, goes, goes + 0.16)))
			local pace = if calm then 1.1 else 2.5
			local turn = row[2] + t * pace + 0.16 * math.sin(t * 2.1 + i * 2)
			local far = 19 * row[3] * scale
			local function on(a: number): Vector3
				return ring * V(math.sin(a) * far, math.sin(a * 2 + i) * 1.6 * scale, math.cos(a) * far)
			end
			one.spot.WorldCFrame = NEW(on(turn))
			one.gui.Enabled = grow > 0.03 and t >= 0
			one.gui.Size = UDim2.fromScale(row[1] * grow * scale, row[1] * grow * scale)
			one.image.Rotation = 14 * math.sin(t * 5 + i * 1.7)
			one.beam.Enabled = one.gui.Enabled and not calm
			if one.beam.Enabled then
				local back = 0.62 * grow
				local a, b = (on(turn - 0.05) - on(turn)).Unit, (on(turn - back - 0.05) - on(turn - back)).Unit
				one.spot.WorldCFrame, one.tail.WorldCFrame = CFrame.fromMatrix(on(turn), a, a:Cross(UP).Unit), CFrame.fromMatrix(on(turn - back), b, b:Cross(UP).Unit)
				one.beam.CurveSize0, one.beam.CurveSize1 = far * back * 0.34, far * back * 0.34
			end
		end
	end)
end
function HugeFxCyclops.sees(now: any)
	GearFx.stop(name(now, "Blind"))
end

function HugeFxCyclops.gone(now: any)
	GearFx.stop(name(now, "Pick"))
	GearFx.stop(name(now, "Blind"))
end

return HugeFxCyclops
