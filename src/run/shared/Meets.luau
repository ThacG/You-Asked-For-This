--!strict
-- Map space. Only the initial ground survey and changes to the floor need replicating.
local Volcano = require(script.Parent.Volcano)
local Meets = {}

export type Row = { line: string, change: number, [string]: any }
Meets.Rows = {
	Flood = {
		Volcano = {
			line = "Steam hides you. Black bridges expire in 8 seconds.",
			change = 1,
			pace = 0.82,
			loud = 1.3,
			every = 12,
			lasts = 8,
			crack = 2,
			warn = 1,
			depth = 1.35,
			clouds = 4,
			steam = 4,
			small = 9,
			big = 12,
		},
		Moon = {
			line = "Water floats in balls. Wet boots report your steps.",
			change = -1,
			least = 6,
			most = 8,
			small = 4,
			big = 7,
			clear = 34,
			pace = 0.55,
			wet = 6,
			loud = 1.3,
			travel = 6,
			lift = 1.8,
			speed = 0.24,
		},
		Underwater = { line = "Extra water declined. Current turns every 20 seconds.", change = 1, every = 20, warn = 2, push = 0.3, shelter = 11 },
		Desert = {
			line = "Sand drank the flood. Avoid mud near the flowers.",
			change = -2,
			least = 10,
			most = 14,
			small = 5,
			big = 8,
			clear = 30,
			pace = 0.6,
		},
	},
	Snow = {
		Volcano = { line = "Ash counts as snow. Glowing ground cancels it.", change = -1, margin = 4 },
		Desert = { line = "Snow is on shade duty. Try the capsule side too.", change = -2, shade = 12 },
		Beach = { line = "Snow took the shade. More by the capsule.", change = -2, shade = 12 },
	},
	Lava = {
		Underwater = { line = "Lava cools in 4 seconds. Bubbles confirm receipt.", change = -2, lasts = 4, stone = 3, bubbles = true },
		Pool = { line = "Lava gets a 4-second swim. Bubbles mean safe.", change = -2, lasts = 4, stone = 3, bubbles = true },
		Cruise = { line = "Lava hardens in 4 seconds. Wait for the hiss.", change = -2, lasts = 4, stone = 3 },
		Arctic = { line = "Lava leaves cold holes. Half speed. No towels.", change = 1, limit = 12, pace = 0.5 },
	},
	Wind = {
		Backrooms = { line = "The vents work. Nobody found the off switch.", change = 0 },
		Supermarket = { line = "The freezer aisle now serves the whole shop.", change = 0 },
		Hospital = { line = "Air conditioning set to emergency.", change = 0 },
		School = { line = "The fans passed their final exam. Take cover.", change = 0 },
		Prison = { line = "The air escaped. Stand behind something solid.", change = 0 },
		Mansion = { line = "The draft is included in the rent.", change = 0 },
		Hotel = { line = "Complimentary drafts on every floor.", change = 0 },
		Museum = { line = "The wind tunnel exhibit has spread.", change = 0 },
		Station = { line = "Express draft arriving on all platforms.", change = 0 },
		Airport = { line = "Jet blast has cleared security.", change = 0 },
		Pool = { line = "The hand dryers now cover the entire pool.", change = 0 },
		Moon = { line = "No atmosphere. Head office supplied the gusts.", change = 0 },
		Underwater = { line = "Wind filed as a sudden crosscurrent. Seek cover.", change = 0 },
	},
	Fog = {
		Moon = { line = "Lunar dust has been promoted to fog.", change = 0 },
		Underwater = { line = "Visibility reduced by unpaid plankton.", change = 0 },
	},
	Meteors = {
		Moon = { line = "Extra meteors approved. Even during lunar showers.", change = 1 },
		Underwater = { line = "Sinking rocks. The red circles still apply.", change = 0 },
	},
} :: { [string]: { [string]: Row } }

function Meets.get(problem: string, place: string): Row?
	local rows = Meets.Rows[problem]
	return if rows then rows[place] else nil
end

function Meets.id(problem: string, place: string): string
	return "X" .. problem .. "_" .. place
end

function Meets.current(seed: number, since: number): (number, number, boolean)
	local row = Meets.Rows.Flood.Underwater
	local turn = (seed + math.floor(since / row.every) * 3) % 8 * math.pi / 4
	return math.sin(turn), math.cos(turn), since % row.every >= row.every - row.warn
end

export type Spot = { x: number, z: number, y: number, r: number, heights: { number }?, paused: number?, delay: number? }
-- Require a clear apron around each patch. Even a narrow route can go around it.
function Meets.spots(row: Row, seed: number, free: (number, number, number) -> boolean, height: (number, number) -> number): { Spot }
	local random, list = Random.new(seed + 781), {} :: { Spot }
	local count = random:NextInteger(row.least, row.most)
	for _ = 1, 2400 do
		local x, z, r = random:NextInteger(-156, 156), random:NextInteger(38, 314), random:NextInteger(row.small, row.big)
		local edge = r + (row.travel or 0)
		if x * x + z * z < (row.clear + edge) ^ 2 or not free(x, z, edge + (if row.travel then 0 else 5)) then
			continue
		end
		local apart = true
		for _, other in list do
			if (x - other.x) ^ 2 + (z - other.z) ^ 2 < (edge + other.r + 12) ^ 2 then
				apart = false
				break
			end
		end
		if apart then
			local spot: Spot = { x = x, z = z, r = r, y = height(x, z) }
			if row.travel then
				local samples = {}
				for i = 0, 15 do
					local angle = i * math.pi / 8
					table.insert(samples, height(x + row.travel * math.cos(angle), z + row.travel * math.sin(angle)))
				end
				spot.heights = samples
			end
			table.insert(list, spot)
			if #list == count then
				break
			end
		end
	end
	return list
end

function Meets.ball(spot: Spot, since: number): (number, number, number)
	local row = Meets.Rows.Flood.Moon
	local t = ((spot.paused or since) - (spot.delay or 0)) * row.speed + spot.x
	local y = spot.y
	local samples = spot.heights
	if samples then
		local at = (t * 8 / math.pi) % 16
		local i = math.floor(at)
		y = samples[i + 1] + (samples[(i + 1) % 16 + 1] - samples[i + 1]) * (at - i)
	end
	return spot.x + row.travel * math.cos(t), spot.z + row.travel * math.sin(t), y + spot.r + row.lift
end

function Meets.dry(level: number, k: number): boolean
	return level < Volcano.floor(k) + 0.6
end

function Meets.crosses(a: any, b: any, x: number, z: number, r: number): boolean
	local dx, dz = b.x - a.x, b.z - a.z
	local t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / math.max(0.001, dx * dx + dz * dz), 0, 1)
	return (a.x + t * dx - x) ^ 2 + (a.z + t * dz - z) ^ 2 <= r * r
end

-- One byte per five-stud snow cell, in the same order on every machine.
function Meets.survey(shade: number?, solid: (number, number) -> boolean, sunX: number?, sunZ: number?): string
	local cells = {}
	for z = 0, 71 do
		for x = -36, 35 do
			local cx, cz = 5 * x + 2.5, 5 * z + 2.5
			local lies = shade ~= nil and z < 3
			if shade then
				for d = 1, shade do
					if solid(cx + d * (sunX or 1), cz + d * (sunZ or 0)) then
						lies = true
						break
					end
				end
			else
				lies = cz <= Volcano.Back and not solid(cx, cz)
			end
			table.insert(cells, if lies then "1" else "0")
		end
	end
	return table.concat(cells)
end

function Meets.snow(mask: string?, x: number, z: number, level: number?, glow: number?): boolean
	if not mask then
		return true
	end
	local i, j = math.floor(x / 5), math.floor(z / 5)
	if i < -36 or i >= 36 or j < 0 or j >= 72 or string.byte(mask, j * 72 + i + 37) ~= 49 then
		return false
	end
	local k = Volcano.terrace(j * 5 + 2.5)
	return not level or (k ~= glow and Meets.dry(level, k))
end

return Meets
