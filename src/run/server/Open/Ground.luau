--!strict
-- The shape of the earth in an open place: soft hills between the things that stand on it. Pure rules in map space. Everything asks the
-- same function, so what stands, lies or walks there is always on the ground.
local Ground = {}

export type Flat = { x: number, z: number, w: number, d: number, level: number?, soft: number } -- level: nothing for the height of the hill in its middle
export type Shape = { swell: number, long: number, ripple: number, wave: number }
export type Shore = { side: number, line: number, fall: number, sand: number } -- side: 1 or -1 along X. line: where the land ends

export type Point = { x: number, z: number }
Ground.Bank = 5
Ground.Bed = 1.6

function Ground.distance(line: { Point }, x: number, z: number): number
	local best = math.huge
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		local dx, dz = b.x - a.x, b.z - a.z
		local t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / (dx * dx + dz * dz), 0, 1)
		best = math.min(best, (x - a.x - t * dx) ^ 2 + (z - a.z - t * dz) ^ 2)
	end
	return math.sqrt(best)
end

local function ease(share: number): number
	local t = math.clamp(share, 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far a point is outside a rectangle.
local function outside(flat: Flat, x: number, z: number): number
	local dx, dz = math.max(0, math.abs(x - flat.x) - flat.w / 2), math.max(0, math.abs(z - flat.z) - flat.d / 2)
	return math.sqrt(dx * dx + dz * dz)
end

function Ground.new(seed: number, shape: Shape, flats: { Flat }, shore: Shore?, stream: { Point }?): (number, number) -> number
	local offX, offZ = (seed * 7.31) % 211 + 0.37, (seed * 3.77) % 173 + 0.61
	local tilt = (seed % 7 - 3) * 0.12 -- ripples run another way every time
	local function hill(x: number, z: number): number
		local u, v = x / shape.long, z / shape.long
		local broad = math.noise(u + offX, v + offZ, 0.5) * 1.5 + math.noise(u * 2.3 + offZ, v * 2.3 + offX, 7.5) * 0.45
		local ripple = math.sin((x * tilt + z) / shape.wave * math.pi * 2 + math.noise(x / 31, z / 31, offX) * 5)
		local height = math.clamp(broad, -1, 1) * shape.swell + ripple * shape.ripple * math.clamp(0.6 + broad, 0, 1)
		if shore then
			local inland = shore.line - x * shore.side
			height = height * ease((inland - shore.sand) / 110) - shore.fall * math.max(0, 1 - inland / shore.sand)
		end
		return height
	end
	local levels = {}
	for i, flat in flats do
		levels[i] = flat.level or hill(flat.x, flat.z)
	end
	return function(x: number, z: number): number
		local height = hill(x, z)
		for i, flat in flats do
			local far = outside(flat, x, z)
			if far < flat.soft then
				height += (levels[i] - height) * (1 - ease(far / flat.soft))
			end
		end
		if stream then
			local dist = Ground.distance(stream, x, z)
			height = height * ease((dist - 12) / 26) - Ground.Bed * (1 - ease((dist - 1) / Ground.Bank))
		end
		return height
	end
end

return Ground
