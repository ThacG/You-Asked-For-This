--!strict
-- The tomb under the desert's pyramid, seen from the door people come in by: +Z is the way out, heights count from the floor of the great
-- hall. It stands far beside the map, see Maps/Outdoors. Maps/Tomb builds it, PyramidService runs it, PyramidController shows it.
-- The way through, about two minutes for one: a terrace over the great hall, a pot for the first plate, the bridge of loose stones over
-- the chasm, a pot for the second plate, and the gate lifts. Behind it light falls from the roof. Turn five mirrors until it meets the sun
-- over the vault, and the vault opens. Taking the golden cat wakes the place up: darts, sand, and a door that shuts. It can always be
-- pushed open again from inside.
local Tomb = {}

Tomb.Aside = 1300 -- how far the tomb is from the middle of the map, further than anything is streamed

-- The great hall. Sizes from the middle, or places along Z.
Tomb.Wide, Tomb.Roof, Tomb.Pit = 46, 45, -34
Tomb.Out = 60 -- the wall with the door
Tomb.Terrace, Tomb.High = 40, 12 -- where the terrace at the door ends, and how high it is
Tomb.Foot, Tomb.Stair = 20, 6.2 -- where its stair ends, half its width
Tomb.Edge, Tomb.Rim = 12, -24 -- both sides of the chasm
Tomb.Bridge = 6.2 -- half its width
Tomb.Gate, Tomb.GateWide, Tomb.GateHigh = -60, 6, 14
Tomb.Wall = 5 -- how thick the walls between the rooms are
-- The court of mirrors
Tomb.Court, Tomb.CourtWide, Tomb.CourtRoof, Tomb.CourtBack = -65, 32, 27, -145
Tomb.DoorWide, Tomb.DoorHigh = 5.3, 14.6 -- half as wide as the vault's door and the way out are
-- The vault
Tomb.Vault, Tomb.VaultWide, Tomb.VaultRoof, Tomb.Back = -150, 24, 22, -190
Tomb.Step, Tomb.Dais, Tomb.Top = -167, -172, 3 -- where the steps to the treasure start and end, and how high it lies

Tomb.Front = { Door = Vector3.new(0, 5, 30.8), Out = Vector3.new(0, 0, 37.4) } -- the pyramid's own door, from the middle of the pyramid
Tomb.Exit = Vector3.new(0, 16.6, 59.4)
Tomb.Start = Vector3.new(0, 12, 52) -- where people come in, looking along -Z
Tomb.Landing = Vector3.new(0, 0, 16) -- where people end up who fell
Tomb.Idol = Vector3.new(0, 3, -180)
Tomb.Plates = { Vector3.new(-32, 0, 20), Vector3.new(24, 0, -29) }
Tomb.Pots = { Vector3.new(-32, 0, 34), Vector3.new(38, 0, -29) }

-- The bridge has rows of three stones. Some are loose, but there is always a way across.
Tomb.Rows = { 4.05, 0.15, -3.75, -7.65, -11.55, -15.45 }
Tomb.Columns = { -3.9, 0, 3.9 }
Tomb.Tile = 1.95 -- half a stone

-- Light falls in here, hits a mirror that hangs there for good, and goes on from one to the next.
Tomb.Shaft = Vector3.new(0, 26.7, -76)
Tomb.Upper = Vector3.new(0, 22.84, -76)
Tomb.Sun = Vector3.new(0, 21.4, -142.9)
Tomb.Glass = 7.05 -- how high the middle of a mirror is
Tomb.Patterns = {
	{ { 20, -84 }, { -20, -93 }, { 20, -105 }, { -20, -117 }, { 9, -129 } }, -- to and fro
	{ { 20, -86 }, { 20, -129 }, { -20, -129 }, { -20, -86 }, { 0, -111 } }, -- once around
	{ { 20, -105 }, { -20, -84 }, { -20, -127 }, { 14, -92 }, { 9, -126 } }, -- across and back
}

Tomb.Hurts = { Pit = 25, Dart = 15 }
Tomb.Fuse = 0.75 -- seconds between the click of a stone and the darts
Tomb.Again = 4 -- and until it is armed again
Tomb.Slide = 2.2 -- how long a pot takes to its plate
Tomb.Lift, Tomb.Sink = 1.3, 1.7 -- how long the gate and the vault take to open. Nobody gets through before that.
Tomb.Shut = 30 -- seconds from taking the cat until the door is closed
Tomb.Volley = 2.4 -- darts across one row of the bridge, this often after that
Tomb.Wade = 0.8 -- how fast people walk in the vault while the sand comes down
Tomb.Loud = 70 -- the pyramid's door. Whatever happens inside is not heard outside.

-- What stands around, model by model. Boxes are solid: x, z, width, depth, bottom, top. The rest is only to look at.
export type Thing = { kind: string, x: number, y: number, z: number, turn: number, scale: Vector3 }
export type Box = { x: number, z: number, w: number, d: number, low: number, top: number }
Tomb.Things = {} :: { Thing }
Tomb.Boxes = {} :: { Box }
Tomb.Loot = {} :: { { kind: string, x: number, y: number, z: number } }
local function thing(kind: string, x: number, y: number, z: number, turn: number, scale: number | Vector3)
	table.insert(Tomb.Things, { kind = kind, x = x, y = y, z = z, turn = turn, scale = if type(scale) == "number" then Vector3.one * scale else scale })
end
local function box(x: number, z: number, w: number, d: number, low: number, top: number)
	table.insert(Tomb.Boxes, { x = x, z = z, w = w, d = d, low = low, top = top })
end

local TIER = Tomb.Roof / 2 -- a column is two pillars on top of each other
for _, side in { -1, 1 } do
	for y = 0, TIER, TIER do
		thing("TombPillar", side * 20, y, 28, 0, Vector3.new(1.6, TIER / 17, 1.6))
	end
	box(side * 20, 28, 6.4, 6.4, 0, Tomb.Roof)
	for y = -2 * TIER, TIER, TIER do -- these come all the way up from the chasm
		thing("TombPillar", side * 26, y, -20.5, 0, Vector3.new(1.6, TIER / 17, 1.6))
	end
	box(side * 26, -20.5, 6.4, 6.4, Tomb.Pit, Tomb.Roof)
	for y = -2 - 2 * TIER, -2 - TIER, TIER do -- under the bridge
		thing("TombPillar", side * 3.4, y, -5.7, 0, Vector3.new(1.3, TIER / 17, 1.6))
	end
	thing("StoneHead", side * 28, -0.4, -47, 0, 1.6) -- as high as a house, left and right of the gate
	box(side * 28, -49.4, 23, 24, 0, 28)
	for _, z in { -78, -99, -120, -138 } do
		thing("TombPillar", side * 28, 0, z, 0, Vector3.new(1.2, Tomb.CourtRoof / 17, 1.2))
		box(side * 28, z, 4.8, 4.8, 0, Tomb.CourtRoof)
	end
	thing("Sarcophagus", side * 18.5, 0, -160, side * 12, 1.4)
	box(side * 18.5, -160, 8, 13, 0, 6)
end
-- Somebody was here before you, and left in a hurry.
thing("DesertTent", 35, 0, 32, 0, 1)
box(35, 32, 17, 11, 0, 8)
thing("LuggagePile", 31, 0, 18.6, 30, 1)
box(31, 18.6, 6, 5, 0, 4)
thing("OilDrums", 40.5, 0, 18, 70, 1)
box(40.5, 18, 6.4, 6.4, 0, 4.4)
thing("TombHoardA", -14.4, Tomb.Top, -181, 24, 1.15)
box(-14.4, -181, 12, 8, Tomb.Top, 6.5)
thing("TombHoardB", 12.8, Tomb.Top, -182, -14, 1)
box(14.6, -182, 13, 6, Tomb.Top, 8)
thing("TombBase", Tomb.Idol.X, Tomb.Top, Tomb.Idol.Z, 0, 1)
box(Tomb.Idol.X, Tomb.Idol.Z, 4, 4, Tomb.Top, Tomb.Top + 4.25)

-- Fires. On a wall they hang on a bracket that looks along turn, on the floor they burn in a basket. range: how far their light reaches.
export type Fire = { x: number, y: number, z: number, turn: number?, range: number, bright: number }
Tomb.Fires = {} :: { Fire }
local function fire(x: number, y: number, z: number, turn: number?, range: number, bright: number)
	table.insert(Tomb.Fires, { x = x, y = y, z = z, turn = turn, range = range, bright = bright })
	if not turn then
		box(x, z, 3.6, 3.6, y, y + 8)
	end
end
for _, side in { -1, 1 } do
	fire(side * 10.5, Tomb.High, 43, nil, 46, 1.5)
	fire(side * 9.6, 0, 14.6, nil, 40, 1.3)
	fire(side * 9.6, 0, -26.8, nil, 40, 1.3)
	fire(side * 15.5, 0, -34.6, nil, 46, 1.7) -- right under the faces
	for _, z in { 28, -44 } do
		fire(side * (Tomb.Wide - 1.2), 9, z, side * -90, 46, 1.4)
	end
	fire(side * 8.6, 6, Tomb.Gate + 1.2, 0, 28, 1.1)
	for _, z in { -88.5, -109.5, -129 } do
		fire(side * (Tomb.CourtWide - 1.2), 7, z, side * -90, 32, 1)
	end
	fire(side * 9, 6, Tomb.CourtBack + 1.2, 0, 26, 1)
	for _, z in { -156, -181 } do
		fire(side * (Tomb.VaultWide - 1.2), 8, z, side * -90, 32, 1.2)
	end
end

for _, one in { { "Mug", 24.4, 0, 20.6 }, { "Pineapple", -37, 0, -29 }, { "Plush", -27, 0, -108.5 }, { "Briefcase", 7.6, Tomb.Top, -175.4 } } :: { { any } } do
	table.insert(Tomb.Loot, { kind = one[1], x = one[2], y = one[3], z = one[4] })
end

export type Data = { loose: { [number]: boolean }, turns: { number }, mirrors: { Vector3 }, walls: { number }, tilt: { number } }

-- turns: how many quarter turns each mirror is away from the right way. walls: which of the three pictures hangs where.
function Tomb.data(seed: number): Data
	local random = Random.new(seed + 911)
	local loose: { [number]: boolean }, walls, tilt, mirrors, turns = {}, {}, {}, {}, {}
	local safe = random:NextInteger(1, 3)
	for row = 1, #Tomb.Rows do
		if row > 1 then
			safe = math.clamp(safe + random:NextInteger(-1, 1), 1, 3)
		end
		local spare = random:NextInteger(1, 3) -- half of the time this one holds as well
		local kind = random:NextInteger(1, 2)
		for column = 1, #Tomb.Columns do
			if column ~= safe and not (kind == 1 and column == spare) then
				loose[(row - 1) * 3 + column] = true
			end
		end
	end
	local pattern, flip = Tomb.Patterns[random:NextInteger(1, #Tomb.Patterns)], random:NextInteger(0, 1) * 2 - 1
	for i, spot in pattern do
		mirrors[i] = Vector3.new(spot[1] * flip, Tomb.Glass, spot[2])
		turns[i] = random:NextInteger(1, 3)
	end
	for i = 1, 40 do
		walls[i] = random:NextInteger(1, 3)
		tilt[i] = random:NextNumber(-1, 1)
	end
	return { loose = loose, turns = turns, mirrors = mirrors, walls = walls, tilt = tilt }
end

-- Which stone of the bridge is under this spot. Nothing for the solid part.
function Tomb.stone(x: number, z: number): number?
	for row, at in Tomb.Rows do
		if math.abs(z - at) <= Tomb.Tile then
			for column, side in Tomb.Columns do
				if math.abs(x - side) <= Tomb.Tile then
					return (row - 1) * 3 + column
				end
			end
		end
	end
	return nil
end

-- Anywhere in the tomb, also in the chasm. Nothing else is near it, so this may be generous.
function Tomb.inside(x: number, y: number, z: number): boolean
	return math.abs(x) < Tomb.Wide + 2 and y > Tomb.Pit - 3 and y < Tomb.Roof + 4 and z < Tomb.Out + 2 and z > Tomb.Back - 2
end

-- Somebody who fell through the world here, because the floor had not arrived on their computer.
function Tomb.lost(x: number, y: number, z: number): boolean
	return math.abs(x) < 90 and y <= Tomb.Pit - 3 and z < Tomb.Out + 40 and z > Tomb.Back - 40
end

-- How high the floor is here, nothing outside.
function Tomb.floor(x: number, z: number): number?
	local side = math.abs(x)
	if z > Tomb.Out or z < Tomb.Back then
		return nil
	elseif z >= Tomb.Gate then
		if side > Tomb.Wide then
			return nil
		elseif z >= Tomb.Terrace then
			return Tomb.High
		elseif z > Tomb.Foot and side <= Tomb.Stair then
			return Tomb.High * (z - Tomb.Foot) / (Tomb.Terrace - Tomb.Foot)
		elseif z < Tomb.Edge and z > Tomb.Rim and side > Tomb.Bridge then
			return Tomb.Pit
		end
		return 0
	elseif z > Tomb.Court then
		return if side <= Tomb.GateWide then 0 else nil
	elseif z >= Tomb.CourtBack then
		return if side <= Tomb.CourtWide then 0 else nil
	elseif z > Tomb.Vault then
		return if side <= Tomb.DoorWide then 0 else nil
	elseif side > Tomb.VaultWide then
		return nil
	end
	return Tomb.Top * math.clamp((Tomb.Step - z) / (Tomb.Step - Tomb.Dais), 0, 1)
end

-- The floor in front of the pyramid's door, from the middle of the pyramid. Nothing anywhere else.
function Tomb.porch(x: number, z: number): number?
	return if math.abs(x) < 4.2 and z > 24.8 and z < 35 then 0.2 else nil
end

local function way(data: Data, mirror: number): Vector3 -- to where the light has to go from here
	return (data.mirrors[mirror + 1] or Tomb.Sun) - data.mirrors[mirror]
end

-- Where the light goes from a mirror that is this many quarter turns off: the direction, and how far until something stops it.
function Tomb.beam(data: Data, mirror: number, turns: number): (Vector3, number)
	local from, right = data.mirrors[mirror], way(data, mirror)
	if turns % 4 == 0 then
		return right.Unit, right.Magnitude
	end
	local angle = turns % 4 * math.pi / 2
	local flat = Vector3.new(right.X * math.cos(angle) + right.Z * math.sin(angle), 0, right.Z * math.cos(angle) - right.X * math.sin(angle)).Unit
	local far = 120
	local side = Tomb.CourtWide - 1.2
	for _, plane in { { flat.X, from.X, side }, { -flat.X, -from.X, side }, { flat.Z, from.Z, Tomb.Court - 1.2 }, { -flat.Z, -from.Z, -Tomb.CourtBack - 1.2 } } do
		if plane[1] > 0.01 then
			far = math.min(far, (plane[3] - plane[2]) / plane[1])
		end
	end
	for _, one in Tomb.Boxes do
		if one.top > from.Y and one.low < from.Y then
			far = math.min(far, Tomb.meets(one, from, flat) or far)
		end
	end
	return flat, far
end

-- How far it is from here to this box along a flat direction. Nothing when it misses. more: how much wider the box counts
function Tomb.meets(one: Box, from: Vector3, flat: Vector3, more: number?): number?
	local near, far = 0, math.huge
	for _, axis in { { from.X - one.x, flat.X, one.w / 2 + (more or 0) }, { from.Z - one.z, flat.Z, one.d / 2 + (more or 0) } } do
		if math.abs(axis[2]) < 1e-4 then
			if math.abs(axis[1]) > axis[3] then
				return nil
			end
		else
			local a, b = (-axis[3] - axis[1]) / axis[2], (axis[3] - axis[1]) / axis[2]
			near, far = math.max(near, math.min(a, b)), math.min(far, math.max(a, b))
		end
	end
	return if near < far then near else nil
end

-- How a mirror stands. The right way is halfway between where the light comes from and where it goes, and a turn is a quarter.
function Tomb.face(data: Data, mirror: number, turns: number): number
	local from = data.mirrors[mirror]
	local half = ((data.mirrors[mirror - 1] or Tomb.Upper) - from).Unit + way(data, mirror).Unit
	return math.atan2(half.X, half.Z) + turns % 4 * math.pi / 2
end

-- How many mirrors have light on them. One more than there are means that it reaches the sun.
function Tomb.lit(turns: { number }): number
	for i, one in turns do
		if one % 4 ~= 0 then
			return i
		end
	end
	return #turns + 1
end

return Tomb
