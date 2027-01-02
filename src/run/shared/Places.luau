--!strict
-- What makes every place its own. Numbers only: PlaceService does it, PlaceController shows it, Gadgets finds the spots. Every place needs
-- something that no other one has, and the tests insist on it.
local Places = {}

export type Place = { only: string, [string]: any }

Places.List = {
	Supermarket = { only = "Offers", first = 25, every = 45, lasts = 25, times = 2 }, -- a loudspeaker doubles the price of one kind of loot
	Backrooms = { only = "Shifts" }, -- walls move while nobody looks, see Shifts
	School = { only = "Hides", least = 8, lasts = 14, rest = 8, near = 18, drag = 0.9, hurts = 20 }, -- step into a locker and nothing sees you
	Hospital = { only = "Calls", count = 12, apart = 36, rings = 4, every = 1.3, loud = 150, rest = 14 }, -- a button here rings a bell far away
	Prison = { only = "Gates", rest = 3, loud = 55, reach = 9, stun = 8 }, -- levers drop cell doors, also onto monsters
	Mansion = { only = "Passages", count = 8, apart = 34, rest = 6, warns = 48 }, -- paintings lead to other paintings
	Station = { only = "Weightless", first = 12, warn = 3, lasts = 15, every = 24, share = 0.34, pull = 66, drag = 0.45 }, -- rooms lose their gravity
	Forest = { only = "Fires", wade = 0.8, least = 8, lasts = 20, rest = 18, wide = 14 }, -- campfires to light. Nothing that hunts comes closer than wide
	City = { only = "Traffic", least = 6, first = 14, every = 8, warn = 2.4, quick = 1.1, rest = 12, speed = 80, hurts = 35, stun = 4, near = 45, loud = 60 }, -- cars, and boxes that call a taxi
	-- The sea comes in: everybody wades, a board makes you quick, and it leaves something behind. deep: studs. gifts: things in the sand.
	Beach = { only = "Tide", sea = -2, least = 8, first = 24, warn = 4, rise = 3, lasts = 12, every = 46, deep = 2.4, wade = 0.6, ride = 1.7, drag = 0.55, gifts = 2 },
	-- Beams in doorways. Low ones to jump over, tall ones that blink. reach: how close to a beam counts. off: how long a fuse box helps.
	Museum = { only = "Lasers", count = 6, apart = 44, share = 0.6, low = 1.7, blink = 3.2, on = 1.7, reach = 0.7, hurts = 8, loud = 130, again = 4, off = 16, rest = 34, whale = 30, flat = 7 }, -- whale: what it does to whoever stands under it. flat: how long a hunter stays down
	-- Four doors and one lift that never goes where it is told. The numbers of the lift and the rooms are in shared/Lift and shared/Guests.
	Hotel = { only = "Lift" },
	-- Sticky and bouncy. The numbers of the river, jelly, caramel and sweets are in shared/Candy. least: gumball machines
	Candyland = { only = "Sugar", least = 4, rest = 1 },
	-- Get in, and it fires you over the walls to another one. high: the top of the way. squash: whoever stands this close to where you land is stunned.
	Circus = { only = "Cannons", least = 6, apart = 40, fuse = 1.2, flight = 2.3, high = 40, rest = 9, squash = 7, stun = 5, loud = 70, spin = 0.32 },
	-- Throws what you hold to the capsule doors. It lands loudly.
	-- Mounds to dig up: one chest, some loot, and nests nobody should have opened. A storm blinds everybody and covers some of them again.
	-- blind: how far hunters see in it. slow: how you walk against it. fills: how many mounds it covers. blows: seconds between things that fly.
	Desert = { only = "Dig", least = 9, hold = 2.2, loud = 60, loot = 5, nests = 2, sting = 10, first = 75, warn = 6, lasts = 20, every = 95, blind = 0.45, slow = 0.82, fills = 4, blows = 1.6 },
	-- The ceiling listens. How loud, how it falls and what each number means is in shared/Ceiling.
	Cavern = { only = "Ceiling", stun = 3, ward = 11, scared = 3.5 }, -- stun: hunters under a stone. scared, ward: for how long they stay away from it, and how far
	-- Lay something on the stone and get something else. The odds are in shared/Trades. loud: how far the bell carries that rings afterwards.
	Graveyard = { only = "Trades", least = 6, hold = 0.6, takes = 3, loud = 200 },
	-- One tractor for the whole crew. The numbers of the drive are in shared/Tractor. least: the cans of fuel.
	Farm = { only = "Tractor", least = 3, hold = 0.5, loud = 400 },
	-- Catapults that throw loot to the capsule, and a gate that falls shut. open: seconds until it does. warn: how long it creaks first. stun: studs around it
	Castle = { only = "Siege", least = 6, open = { 45, 75 }, warn = 3, stun = 6, wade = 0.7, flight = 2.8, high = 46, rest = 3, loud = 60, near = 9, far = 15, wide = 9 },
	-- It wants you to stop moving. The numbers of the cold and the ice are in shared/Cold. least: fire baskets. loud: the horn of the snowcat
	Arctic = { only = "Cold", least = 10, rest = 1, loud = 260, hold = 600 },
	-- The lava climbs with the clock. The numbers are in shared/Volcano. least: pumps, barrels and the lift together.
	-- Air is what it is about. The numbers are in shared/Deep. least: diving bells.
	Underwater = { only = "Air", least = 6, rest = 1 },
	Volcano = { only = "Lava", least = 6, rest = 1, loud = 260, hold = 4 },
	-- Low gravity, silence outside, footprints, a rover and meteors. The numbers are in shared/Moon.
	Moon = { only = "Prints", least = 0 },
	-- Belts that carry whoever stands on them, gates that open in turn, arches that hear what you have. The numbers are in shared/Belts.
	Airport = { only = "Belts" },
	-- Vines, a gorge, a temple and platforms in the trees. The numbers are in shared/Jungle. wade: how quick people are in the stream.
	Jungle = { only = "Vines", least = 0, rest = 1, wade = 0.75 },
	-- Water to wade, swim, float and slide in, with a wave now and then and a plug at the bottom. The numbers are in shared/Pool.
	Pool = { only = "Slides" },
	-- Gates that shut behind hunters, animals that do something for a bucket, and a train. The numbers are in shared/Zoo. stun: how far from
	-- a gate a hunter keeps it from shutting. whistle: how far the train can be heard. shuts: what a lever says
	Zoo = { only = "Cages", least = 20, rest = 3, loud = 90, stun = 3, whistle = 70, shuts = "Shut gate" },
	-- Six rides with a lever each, queues that hunters respect, prize stalls and a bell for everybody. The numbers are in shared/Rides.
	-- rest: seconds until a lever can be pulled again. loud: how far its clank is heard
	ThemePark = { only = "Rides", least = 6, rest = 2, loud = 60 },
	-- A ship that leans to one side now and then, and everything slides. The numbers are in shared/Cruise. rest: the doors that fall shut
	Cruise = { only = "Swell", rest = 1, loud = 45, stun = 3 },
} :: { [string]: Place }

-- On how many floors people can walk in a place, see "Floors and time" in docs/GAME_RULES.md. A gallery with stairs counts. Terraces of open land do not, and neither does a roof nobody can reach.
-- Every new place needs a number that makes sense for it. The clock of a contract grows with it.
Places.Floors = {
	School = 2, Hospital = 3, Prison = 3, Mansion = 2, Station = 2, Hotel = 3, Museum = 2, Cavern = 2, Airport = 2, Pool = 2,
	Castle = 3, City = 2, Supermarket = 2, -- inside the keep, two houses and over a store room, see Shop/Decks
	Backrooms = 1, Forest = 1, Beach = 1, Circus = 1, Desert = 1, Graveyard = 1, Farm = 1, Arctic = 1,
	Candyland = 1, Underwater = 1, Moon = 1, Volcano = 1,
	Jungle = 2, -- the platforms in the trees and the bridges between them
	Zoo = 1,
	ThemePark = 1,
	Cruise = 3, -- the hold, the cabins and the sun deck
} :: { [string]: number }
Places.PerFloor = 0.12 -- so much longer for every floor above the first. The way to the farthest corner is in the seconds of the map already.

-- The clock for a place. seconds: what its generator says for the distances on this map. floors: when a contract leaves some of them out.
function Places.time(id: string, seconds: number, floors: number?): number
	return math.ceil(seconds * (1 + Places.PerFloor * ((floors or Places.Floors[id] or 1) - 1)) / 5) * 5
end

-- How high the sea stands, 0 to 1. since: seconds after it began to rise.
function Places.tide(row: Place, since: number): number
	local up, down = since / row.rise, (row.rise * 2 + row.lasts - since) / row.rise
	local share = math.clamp(math.min(up, down), 0, 1)
	return share * share * (3 - 2 * share)
end

-- Feet and water use the same datum as the capsule floor.
function Places.level(since: number): number
	local row = Places.List.Beach
	return row.sea + (row.deep - row.sea) * Places.tide(row, since)
end

function Places.depth(level: number, ground: number, feet: number?): number
	return math.max(0, level - math.max(ground, feet or ground))
end

-- For how many seconds a tall beam has been on. 0 while it is off. time: the server's clock, which every client knows.
function Places.beam(row: Place, time: number, phase: number): number
	local into = (time + phase) % row.blink
	return if into < row.on then math.max(into, 0.001) else 0
end

return Places
