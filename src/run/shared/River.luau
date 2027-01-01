--!strict
-- The rules of everything that runs downhill: where a river is, which way it goes there, what it does to what floats in it and where that
-- comes ashore. Pure, in map space, so tests/rivers.luau can play them. Candy uses them for the chocolate, Currents for the water.
local River = {}

export type Point = { x: number, z: number }
export type Line = { Point } -- from the source to the end
-- half: half its width. speed: of what floats. push: of somebody who stands in the middle of it, in studs a second.
-- stop: how far along everything comes ashore, or nothing for the very end.
export type Bed = { line: Line, half: number, speed: number, push: number, stop: number? }

River.Slack = 0.2 -- at the banks the water goes this much of its speed, so that everybody gets out

-- Where the line is closest: how far off, and how far along it.
function River.near(line: Line, x: number, z: number): (number, number)
	local best, along, before = math.huge, 0, 0
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		local dx, dz = b.x - a.x, b.z - a.z
		local long = math.sqrt(dx * dx + dz * dz)
		local t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / (long * long), 0, 1)
		local far = (x - a.x - t * dx) ^ 2 + (z - a.z - t * dz) ^ 2
		if far < best then
			best, along = far, before + t * long
		end
		before += long
	end
	return math.sqrt(best), along
end

function River.length(line: Line): number
	local total = 0
	for i = 2, #line do
		total += math.sqrt((line[i].x - line[i - 1].x) ^ 2 + (line[i].z - line[i - 1].z) ^ 2)
	end
	return total
end

-- The point so far along, and which way the river runs there.
function River.at(line: Line, along: number): (number, number, number, number)
	local left = math.max(0, along)
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		local dx, dz = b.x - a.x, b.z - a.z
		local long = math.sqrt(dx * dx + dz * dz)
		if left <= long or i == #line then
			local t = math.min(1, left / long)
			return a.x + dx * t, a.z + dz * t, dx / long, dz / long
		end
		left -= long
	end
	return line[1].x, line[1].z, 0, 0
end

-- Where something that floats is dt seconds later, and whether it has arrived. It is drawn to the middle on its way.
function River.drift(line: Line, x: number, z: number, dt: number, speed: number, stop: number?): (number, number, boolean)
	local _, along = River.near(line, x, z)
	local total = stop or River.length(line)
	if along > total + 0.01 then
		return x, z, true
	end
	local far = math.min(total, along + speed * dt)
	local ax, az = River.at(line, along)
	local bx, bz = River.at(line, far)
	local keep = math.max(0, 1 - 1.5 * dt)
	return bx + (x - ax) * keep, bz + (z - az) * keep, far >= total - 0.01
end

function River.wet(bed: Bed, x: number, z: number): boolean
	return (River.near(bed.line, x, z)) < bed.half
end

-- What the water does to somebody who stands or walks here, in studs a second. Nothing outside it and where it ends.
function River.push(bed: Bed, x: number, z: number): (number, number)
	local off, along = River.near(bed.line, x, z)
	if off >= bed.half or along >= (bed.stop or River.length(bed.line)) - 1 then
		return 0, 0
	end
	local _, _, dx, dz = River.at(bed.line, along)
	local speed = bed.push * math.max(River.Slack, 1 - (off / bed.half) ^ 2)
	return dx * speed, dz * speed
end

-- The dry ground beside the end, on the capsule's side. n spreads what arrives.
function River.bank(bed: Bed, n: number): (number, number)
	local x, z, dx, dz = River.at(bed.line, (bed.stop or River.length(bed.line)) - n // 3 % 4 * 2.4)
	local side = if dx > 0 then 1 else -1 -- the capsule is where z is small
	local out = bed.half + 1.6 + n % 3 * 0.5
	return x + dz * side * out, z - dx * side * out
end

return River
