--!strict
-- The company "attention tests" that lie around in hard places. Numbers and pure rules: TrapPlan lays them, TrapService decides what
-- happens, TrapController draws them. The number of the place says how many and which kinds, see Difficulty. Depth adds nothing.
local Traps = {}

Traps.From = { Glue = 4, Clip = 5, Bell = 6, Dryer = 7, Crate = 8 } :: { [string]: number }
-- How many of them somebody meets on average on the way from the capsule to a far task spot.
Traps.Meets = { [4] = 1, [5] = 2, [6] = 3, [7] = 5, [8] = 7, [9] = 9, [10] = 11 } :: { [number]: number }

Traps.Apart = 9 -- studs between two of them
Traps.Met = 7 -- this close to somebody's way it counts as met
Traps.Most = 80 -- never more than this on one map
Traps.Safe = 14 -- on top of the capsule's safe circle, Giant.Clear
Traps.Clear = 6 -- free studs around doors, task spots, gadgets and finds
Traps.Path = 2.5 -- half the width of the way that stays free past a solid one

Traps.Glue = { wide = 7, pace = 0.55 }
Traps.Clip = { wide = 5, deep = 5, high = 1.2, reach = 2.6, hold = 1.5, more = 0.3, open = 0.4, monster = 2, again = 6 }
Traps.Bell = { wide = 4, deep = 4, high = 2, reach = 2.2, loud = 120, more = 20, again = 3 }
Traps.Dryer = { wide = 5, deep = 5, high = 2, reach = 3.2, up = 4, hum = 1, blast = 0.8, rest = 2.5, hurts = 5 }
Traps.Crate = { wide = 4, deep = 4, high = 4, reach = 3.2, warn = 1.3, stun = 1.2, hurts = 12, every = 14, often = 10, headroom = 12, stays = 3 }

Traps.Solid = { Clip = true, Bell = true, Dryer = true } :: { [string]: boolean } -- what a free way has to lead past

-- What the puddle is in every place: its name and its colour.
Traps.Puddle = {
	Beach = { "WET SAND", "B8955E" }, Supermarket = { "SPILT JAM", "A82E4A" }, School = { "PAINT", "3C6FD1" }, Candyland = { "TREACLE", "8A4B1E" },
	Forest = { "MUD", "5C4128" }, Museum = { "FLOOR WAX", "C9B46A" }, Circus = { "CANDY FLOSS", "F08CB8" }, Farm = { "MUCK", "4F3B22" }, Hospital = { "GOO", "7FBF4A" },
	Hotel = { "CUSTARD", "E8C650" }, Desert = { "OIL", "2E2A26" }, City = { "WET TAR", "26262B" }, Castle = { "PORRIDGE", "C9B489" }, Prison = { "GRUEL", "8F8A6A" }, Station = { "COOLANT", "3FBFA8" },
	Airport = { "SPILT COFFEE", "5A3A22" }, Mansion = { "CANDLE WAX", "E3D3A8" }, Graveyard = { "ECTOPLASM", "8CE6B0" }, Backrooms = { "DAMP CARPET", "8A7A34" },
	Cavern = { "CAVE MUD", "46423E" }, Arctic = { "SLUSH", "B7CEDA" }, Moon = { "SOFT DUST", "8D8F96" },
	Underwater = { "SEAWEED", "2F6B44" }, Volcano = { "HOT TAR", "3A2620" },
	Jungle = { "MUD HOLE", "5A3E22" }, Pool = { "WET TILES", "8FD3D6" },
	Zoo = { "BANANA SKINS", "E8C83C" },
	ThemePark = { "LOOSE RIBBONS", "C0392B" },
	Cruise = { "LOOSE CARPET", "7A2436" },
} :: { [string]: { string } }

function Traps.meets(difficulty: number): number
	return Traps.Meets[math.clamp(math.floor(difficulty), 1, 10)] or 0
end

-- The kinds that lie on the floor at this number. A puddle twice, so that there are more of the harmless ones.
function Traps.kinds(difficulty: number): { string }
	local list = {}
	for _, kind in { "Glue", "Clip", "Bell", "Glue", "Dryer" } do
		if difficulty >= Traps.From[kind] then
			table.insert(list, kind)
		end
	end
	return list
end

-- Seconds a clip holds somebody.
function Traps.hold(difficulty: number): number
	return Traps.Clip.hold + Traps.Clip.more * math.max(0, difficulty - Traps.From.Clip)
end

function Traps.loud(difficulty: number): number
	return Traps.Bell.loud + Traps.Bell.more * math.max(0, difficulty - Traps.From.Bell)
end

-- Seconds between two parcels for one person. Nil: none here.
function Traps.every(difficulty: number): number?
	return if difficulty < Traps.From.Crate then nil elseif difficulty >= 9 then Traps.Crate.often else Traps.Crate.every
end

Traps.Cycle = Traps.Dryer.hum + Traps.Dryer.blast + Traps.Dryer.rest

-- What a dryer does at this time of the server's clock: "Hum", "Blast" or "Rest", which turn it is, and seconds into that part.
function Traps.dryer(time: number, phase: number): (string, number, number)
	local turn, into = (time + phase) // Traps.Cycle, (time + phase) % Traps.Cycle
	local row = Traps.Dryer
	if into < row.hum then
		return "Hum", turn, into
	elseif into < row.hum + row.blast then
		return "Blast", turn, into - row.hum
	end
	return "Rest", turn, into - row.hum - row.blast
end

return Traps
