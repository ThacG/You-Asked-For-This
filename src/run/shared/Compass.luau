--!strict
-- The strip at the top of the screen that turns with the camera. Only the sums: where a mark stands on it, which marks wait at its ends,
-- and how they make room for each other. Angles are degrees, clockwise, and 0 is straight away from the capsule's door.
local Compass = {}

Compass.View = 75 -- degrees to either side that fit on the strip
Compass.Floor = 9 -- studs up or down that count as another floor
Compass.Names = { [0] = "N", [90] = "E", [180] = "S", [270] = "W" } :: { [number]: string }

-- Which way something lies, from its distance along X and Z in the world.
function Compass.bearing(dx: number, dz: number): number
	return math.deg(math.atan2(-dx, dz)) % 360
end

-- From where the camera looks: -180 to 180, negative is to the left.
function Compass.turn(facing: number, bearing: number): number
	return (bearing - facing + 180) % 360 - 180
end

-- Where on the strip, from -1 to 1. The second answer says at which end something waits that is out of view: -1, 0 or 1.
function Compass.spot(turn: number): (number, number)
	if math.abs(turn) <= Compass.View then
		return turn / Compass.View, 0
	end
	local side = if turn < 0 then -1 else 1
	return side, side
end

-- The part of a wide zone that shows. Nil and the end it waits at when none of it does. half: degrees to either side of its middle.
function Compass.zone(turn: number, half: number): (number?, number?, number)
	if half >= 180 then
		return -1, 1, 0
	end
	local from, to = turn - half, turn + half
	for _, round in { 0, 360, -360 } do -- a wide one may come in at the other end
		local low, high = math.max(from + round, -Compass.View), math.min(to + round, Compass.View)
		if high > low then
			return low / Compass.View, high / Compass.View, 0
		end
	end
	return nil, nil, if turn < 0 then -1 else 1
end

-- 1 above, -1 below, 0 on the same floor.
function Compass.level(dy: number): number
	return if dy > Compass.Floor then 1 elseif dy < -Compass.Floor then -1 else 0
end

-- Metres, as on the plate of the closing doors.
function Compass.far(studs: number): string
	return `{math.floor(studs)} m`
end

-- Moves marks apart so that none covers another, and keeps all of them on the strip. at: the middle, wide: its width, both in pixels.
-- Marks that are already side by side stay where they are.
function Compass.spread(marks: { { at: number, wide: number } }, long: number, gap: number)
	local order = table.clone(marks)
	table.sort(order, function(a, b)
		return a.at < b.at
	end)
	local free = 0
	for _, mark in order do
		mark.at = math.max(mark.at, free + mark.wide / 2)
		free = mark.at + mark.wide / 2 + gap
	end
	local last = long
	for i = #order, 1, -1 do
		local mark = order[i]
		mark.at = math.min(mark.at, last - mark.wide / 2)
		last = mark.at - mark.wide / 2 - gap
	end
end

return Compass
