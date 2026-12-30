--!strict
-- The room inside the desert's pyramid, seen from its middle: +Z is the way out, heights count from the sand outside. Maps/Tomb builds it,
-- PyramidService runs it, PyramidController shows it. The way in: press the hand at the door, cross the bridge without the loose stones,
-- weigh down both plates so that the bars lift, and turn the two mirrors until the light meets the sun on the wall. Then the cat is free.
-- Taking it wakes the place up: darts, sand, and a door that shuts. It can always be pushed open again from inside.
local Tomb = {}

Tomb.Floor = 0.2 -- of everything on the level of the door
Tomb.Pit = -9
Tomb.High = 3.2 -- the platform with the treasure
Tomb.Roof = 17
Tomb.Wide = 22 -- from the middle to the walls
Tomb.Back, Tomb.Front, Tomb.Out = -26, 18, 35 -- along Z: the wall behind the treasure, the wall with the door, the end of the way in
Tomb.Edge, Tomb.Shelf, Tomb.Rim = 9, -1, -9.5 -- where the pit starts, where the two sides with the plates end, where the platform starts
Tomb.Bridge = 4.5 -- half its width
Tomb.Side = 9 -- where the sides with the plates start, from the middle
Tomb.Door = Vector3.new(0, 5.6, 30)
Tomb.Landing = Vector3.new(0, 0.2, 13.5) -- where people end up who fell
Tomb.Idol = Vector3.new(0, 3.2, -18.5)
Tomb.Shaft = Vector3.new(0, 16.6, -4)
Tomb.Upper = Vector3.new(0, 14.3, -4) -- the mirror under the hole in the roof, it hangs there for good
Tomb.Mirrors = { Vector3.new(-9, 7.9, -15), Vector3.new(9, 7.9, -15) } -- the middle of their glass
Tomb.Sun = Vector3.new(0, 12.1, -23.9)
Tomb.Plates = { Vector3.new(-15.5, 0.2, 4), Vector3.new(15.5, 0.2, 4) }
Tomb.Pots = { Vector3.new(-15.5, 0.2, 13), Vector3.new(15.5, 0.2, 13) }

-- The end of the bridge is three rows of three stones. Some are loose, but there is always a way across.
Tomb.Rows = { -2, -5, -8 }
Tomb.Columns = { -3, 0, 3 }

Tomb.Hurts = { Pit = 25, Dart = 15 }
Tomb.Fuse = 0.75 -- seconds between the click of a stone and the darts
Tomb.Again = 4 -- and until it is armed again
Tomb.Slide = 1.6 -- how long a pot takes to its plate
Tomb.Shut = 22 -- seconds from taking the cat until the door is closed
Tomb.Volley = 2.4 -- darts across one row of the bridge, this often after that
Tomb.Wade = 0.8 -- how fast people walk while the sand comes down
Tomb.Loud = { Door = 70, Pot = 50, Dart = 40, Fall = 260 }

export type Data = { loose: { [number]: boolean }, turns: { number }, walls: { number }, tilt: { number } }

-- turns: how many quarter turns each mirror is away from the right way. walls: which of the three pictures hangs where.
function Tomb.data(seed: number): Data
	local random = Random.new(seed + 911)
	local loose: { [number]: boolean }, walls, tilt = {}, {}, {}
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
	for i = 1, 16 do
		walls[i] = random:NextInteger(1, 3)
		tilt[i] = random:NextNumber(-1, 1)
	end
	return { loose = loose, turns = { random:NextInteger(1, 3), random:NextInteger(1, 3) }, walls = walls, tilt = tilt }
end

-- Which stone of the bridge is under this spot. Nothing for the solid part.
function Tomb.stone(x: number, z: number): number?
	for row, at in Tomb.Rows do
		if math.abs(z - at) <= 1.5 then
			for column, side in Tomb.Columns do
				if math.abs(x - side) <= 1.5 then
					return (row - 1) * 3 + column
				end
			end
		end
	end
	return nil
end

function Tomb.inside(x: number, y: number, z: number): boolean -- behind the door
	return y > Tomb.Pit - 3 and y < Tomb.Roof + 6 and z < Tomb.Door.Z and z > Tomb.Back and math.abs(x) < (if z > Tomb.Front then 4.4 else Tomb.Wide)
end

-- How high the floor is here, nothing outside.
function Tomb.floor(x: number, z: number): number?
	if z > Tomb.Out or z < Tomb.Back or math.abs(x) > (if z > Tomb.Front then 4.2 else Tomb.Wide) then
		return nil
	elseif z < Tomb.Rim - 5 or (z < Tomb.Rim and math.abs(x) > Tomb.Bridge) then
		return Tomb.High
	elseif z < Tomb.Rim then
		return Tomb.Floor + (Tomb.High - Tomb.Floor) * (Tomb.Rim - z) / 5
	elseif z >= Tomb.Edge or math.abs(x) <= Tomb.Bridge or (z >= Tomb.Shelf and math.abs(x) >= Tomb.Side) then
		return Tomb.Floor
	end
	return Tomb.Pit
end

-- Where the light goes from a mirror that is this many quarter turns off: the direction, and how far until it meets a wall.
function Tomb.beam(mirror: number, turns: number): (Vector3, number)
	local from = Tomb.Mirrors[mirror]
	local way = Tomb.Sun - from
	if turns % 4 == 0 then
		return way.Unit, way.Magnitude
	end
	local angle = turns % 4 * math.pi / 2
	local flat = Vector3.new(way.X * math.cos(angle) + way.Z * math.sin(angle), 0, way.Z * math.cos(angle) - way.X * math.sin(angle)).Unit
	local far = 60
	for _, plane in { { flat.X, from.X, Tomb.Wide - 1.2 }, { -flat.X, -from.X, Tomb.Wide - 1.2 }, { flat.Z, from.Z, Tomb.Front - 1.2 }, { -flat.Z, -from.Z, -Tomb.Back - 1.2 } } do
		if plane[1] > 0.01 then
			far = math.min(far, (plane[3] - plane[2]) / plane[1])
		end
	end
	return flat, far
end

return Tomb
