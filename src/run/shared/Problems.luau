--!strict
-- Problems that change how a contract plays, on any map with any monster. The older ones (gravity, ice, darkness, noise, time, rage,
-- two hunters) live in ContractService and CreatureService. A row here can do two things:
--   factors   change a number for the whole contract: legs, beasts, sight, loud, size
--   a wave    comes, goes and comes back, always announced. Server and clients work out the same moments from the seed and the clock.
-- Pure rules, the caller supplies the clock.
local Problems = {}

export type Wave = { first: number, every: number, warn: number, lasts: number, shaky: number } -- seconds. shaky: how much later it may come, so nobody can count along
export type Kind = { legs: number?, beasts: number?, sight: number?, loud: number?, size: number?, wave: Wave? }
export type Now = { step: "Calm" | "Warn" | "On", index: number, left: number } -- left: seconds until the next step

Problems.Kinds = {
	Fog = { sight = 0.55 }, -- for them as well
	Flood = { legs = 0.82, loud = 1.3 }, -- knee deep, and it splashes
	Speed = { legs = 1.3, beasts = 1.25 },
	Sleepy = { legs = 0.78, beasts = 0.72 },
	Tiny = { legs = 0.88, sight = 0.75, size = 0.5 },
	Invisible = {}, -- clients draw it, see CreatureController
	Backwards = { wave = { first = 10, every = 22, warn = 3, lasts = 8, shaky = 5 } },
	Wind = { wave = { first = 9, every = 15, warn = 2, lasts = 3.6, shaky = 5 } },
	Freeze = { wave = { first = 16, every = 24, warn = 1.6, lasts = 3, shaky = 9 } },
	Swap = { wave = { first = 22, every = 34, warn = 3, lasts = 0.6, shaky = 8 } },
	Lava = { wave = { first = 6, every = 5, warn = 0.2, lasts = 0.4, shaky = 1.5 } }, -- each puddle has its own warning
	Meteors = { wave = { first = 12, every = 11, warn = 0.2, lasts = 0.4, shaky = 4 } },
	GiantHeads = {}, -- these three are in Ailments
	Hiccups = {},
	Sticky = {},
	Friendship = {}, -- these two are in Bonds
	Tag = {},
	Bubbles = {}, -- soap bubbles that carry you off
	Birthday = {}, -- a candle on every head, see Candles
	Earthquake = { wave = { first = 20, every = 45, warn = 3, lasts = 5, shaky = 3 } },
	Gold = {}, -- what you touch turns to gold
	Dance = { wave = { first = 14, every = 40, warn = 2, lasts = 9, shaky = 4 } },
} :: { [string]: Kind }

-- Soap bubbles. most: how many float about. lives: seconds until an empty one bursts by itself. reach: how close counts as stepping in.
-- lifts: seconds in one. high: studs up, or as far as the ceiling allows. drift: studs a second. rest: seconds until the same one is
-- taken again. home: never this close to the capsule.
Problems.Bubble = { most = 5, lives = 30, reach = 3.5, lifts = 5, high = 12, drift = 5, rest = 3, home = 34 }

-- How high a bubble takes somebody with this much room over their head. Nil: not worth it.
function Problems.rise(room: number): number?
	local high = math.min(Problems.Bubble.high, room - 4)
	return if high >= 3 then high else nil
end

-- falls: seconds on the floor, up: seconds before the same person falls again. slow: share of the usual pace while down. door: studs
-- to either side that make a doorway. home: never this close to the capsule.
Problems.Shake = { falls = 1.8, up = 3, slow = 0.1, door = 5, slide = 4, home = 30, topples = 40 }
Problems.Golden = { more = 1.5, slower = 0.07, least = 0.6, statue = 4 } -- value and pace for every golden thing somebody carries
Problems.Song = { still = 1, holds = 1, loud = 2000 } -- the last second, and the speed that counts as standing still

-- A doorway: walls close by on both sides, and a way through along the other direction.
function Problems.doorway(open: (number, number) -> boolean, x: number, z: number): boolean
	local far = Problems.Shake.door
	for _, side in { { 1, 0 }, { 0, 1 } } do
		local dx, dz = side[1], side[2]
		if not open(x + dx * far, z + dz * far) and not open(x - dx * far, z - dz * far) and open(x + dz * far, z + dx * far) and open(x - dz * far, z - dx * far) then
			return true
		end
	end
	return false
end

Problems.Lava = { warn = 1.7, lasts = 11, hurts = 18, least = 3.5, most = 6.5, high = 1.1 } -- high: whoever stands or jumps higher than this is safe
Problems.Meteor = { warn = 2.1, radius = 6.5, hurts = 40 }
Problems.Move = 3.2 -- faster than this counts as moving while everybody has to stand still
Problems.Grace = 0.45 -- nobody stops at once
Problems.Caught = 15 -- health
Problems.Shout = 130 -- and how far everybody hears it
Problems.Gust = 0.85 -- how hard the wind pushes, as a share of your own speed
Problems.Shelter = 11 -- something solid this close on the windy side and you feel nothing

-- One number for everything on the contract together, such as legs: how fast everybody walks.
function Problems.factor(twists: { string }, what: string): number
	local all = 1
	for _, id in twists do
		local kind: any = Problems.Kinds[id]
		all *= if kind and kind[what] then kind[what] else 1
	end
	return all
end

local function late(id: string, seed: number, index: number, most: number): number
	return Random.new(seed * 131 + index * 17 + #id):NextNumber(0, most)
end

-- What a wave is doing this many seconds after the doors opened.
function Problems.wave(id: string, seed: number, since: number): Now
	local wave = (Problems.Kinds[id] or {} :: any).wave :: Wave?
	if not wave then
		return { step = "Calm", index = 0, left = math.huge }
	end
	local index = math.max(0, math.floor((since - wave.first) / wave.every))
	while true do
		local warn = wave.first + index * wave.every + late(id, seed, index, wave.shaky)
		if since < warn then
			return { step = "Calm", index = index, left = warn - since }
		elseif since < warn + wave.warn then
			return { step = "Warn", index = index, left = warn + wave.warn - since }
		elseif since < warn + wave.warn + wave.lasts then
			return { step = "On", index = index, left = warn + wave.warn + wave.lasts - since }
		end
		index += 1
	end
end

-- Where a gust blows to: an angle, the same for everybody.
function Problems.gust(seed: number, index: number): number
	return Random.new(seed * 37 + index * 101):NextNumber(0, math.pi * 2)
end

-- Everybody takes the place of the next one. Alone there is nobody to swap with.
function Problems.swap(count: number): { number }
	local list = {}
	for i = 1, count do
		list[i] = i % count + 1
	end
	return list
end

return Problems
