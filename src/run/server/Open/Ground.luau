--!strict
-- The shape of the earth in an open place: soft hills between the things that stand on it. Pure rules in map space. Everything asks the
-- same function, so what stands, lies or walks there is always on the ground.
local Ground = {}

export type Flat = { x: number, z: number, w: number, d: number, level: number?, soft: number } -- level: nothing for the height of the hill in its middle
export type Shape = { swell: number, long: number, ripple: number, wave: number }
export type Shore = { side: number, line: number, fall: number, sand: number } -- side: 1 or -1 along X. line: where the land ends

local function ease(share: number): number
	local t = math.clamp(share, 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far a point is outside a rectangle.
local function outside(flat: Flat, x: number, z: number): number
	local dx, dz = math.max(0, math.abs(x - flat.x) - flat.w / 2), math.max(0, math.abs(z - flat.z) - flat.d / 2)
	return math.sqrt(dx * dx + dz * dz)
end

function Ground.new(seed: number, shape: Shape, flats: { Flat }, shore: Shore?): (number, number) -> number
	local offX, offZ = (seed * 7.31) % 211 + 0.37, (seed * 3.77) % 173 + 0.61
	local tilt = (seed % 7 - 3) * 0.12 -- ripples run another way every time
	local function hill(x: number, z: number): number
		local u, v = x / shape.long, z / shape.long
		local broad = math.noise(u + offX, v + offZ, 0.5) * 1.5 + math.noise(u * 2.3 + offZ, v * 2.3 + offX, 7.5) * 0.45
		local ripple = math.sin((x * tilt + z) / shape.wave * math.pi * 2 + math.noise(x / 31, z / 31, offX) * 5)
		local height = math.clamp(broad, -1, 1) * shape.swell + ripple * shape.ripple * math.clamp(0.6 + broad, 0, 1)
		if shore then
			height -= ease((x * shore.side - (shore.line - shore.sand)) / shore.sand) * shore.fall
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
		return height
	end
end

return Ground
