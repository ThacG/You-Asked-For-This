--!strict
-- Every monster that Hunter can play, as numbers. A new one is a row in here, a row in Fit, its words in Blanks and RunText, and its
-- joints in CreatureArt. For comparison: a player sneaks at 8, carries at 12, walks at 16 and sprints at 21 for four seconds.
local Kinds = {}

export type Attack = {
	way: string, -- Swipe: at arm's length. Leap: onto a marked spot. Burst: up through the floor. Line: a shot along a marked line
	reach: number, warn: number, jaw: number, rest: number, -- from how far it starts, how long it is announced, how far it hits, how long it needs afterwards
	why: string, -- the row in Hurts
	near: number?, air: number?, shots: number?, step: number?, -- Leap: not closer than near, and seconds in the air. Line: shots in a row. Swipe: how fast it still moves
}
export type Kind = {
	body: number, sight: number, crouched: number, view: number, close: number, -- view: half of what it sees, in degrees
	roam: number, run: number, notice: number, patience: number, peace: number, -- patience: seconds of chase, peace: seconds of quiet afterwards
	push: number?, twist: number?, attack: Attack,
	count: ((number, number) -> number)?, -- from crew and depth. Nil: one
	horde: boolean?, -- they may all go after the same person, and call each other
	walls: boolean?, -- walks through everything
	under: boolean?, -- swims under the floor. It only hears, and nobody is in danger who stands on something
	climbs: boolean?, -- furniture is no obstacle
	shy: boolean?, -- moves only while nobody looks
	pops: boolean?, -- waits in a present, jumps out, and is gone again
	scans: number?, -- has to look at somebody for this long before it is sure
	bursts: { number }?, -- runs this long, waits this long
	splits: number?, -- up to this many
	deaf: boolean?,
}

Kinds.List = {
	Zombie = {
		body = 3, sight = 38, crouched = 14, view = 60, close = 4, roam = 5, run = 11.2, notice = 0.6, patience = 18, peace = 5, twist = 4,
		horde = true, count = function(crew, depth)
			return math.min(8, 1 + depth + crew)
		end,
		attack = { way = "Swipe", reach = 4.6, warn = 0.65, jaw = 5, rest = 2.6, why = "Grabbed", step = 5 },
	},
	Ghost = {
		body = 3, sight = 62, crouched = 16, view = 180, close = 6, roam = 9, run = 13.5, notice = 0.9, patience = 30, peace = 6, push = 14, twist = 4,
		walls = true, count = function(crew, depth)
			return if crew >= 3 or depth >= 3 then 2 else 1
		end,
		attack = { way = "Swipe", reach = 5, warn = 0.7, jaw = 6, rest = 2.4, why = "Chilled", step = 9 },
	},
	Statue = {
		body = 3, sight = 120, crouched = 90, view = 180, close = 20, roam = 12, run = 27, notice = 0, patience = 60, peace = 12, push = 300, twist = 60,
		shy = true, count = function(crew, depth)
			return if crew >= 3 then 2 else 1
		end,
		attack = { way = "Swipe", reach = 5.5, warn = 0.4, jaw = 6, rest = 1.2, why = "Statue", step = 22 },
	},
	Clown = {
		body = 3, sight = 60, crouched = 40, view = 120, close = 12, roam = 10, run = 22.4, notice = 0.55, patience = 6, peace = 7, twist = 9,
		pops = true, count = function(crew, depth)
			return if crew >= 3 then 2 else 1
		end,
		attack = { way = "Swipe", reach = 6, warn = 0.42, jaw = 6, rest = 1.4, why = "Honked", step = 16 },
	},
	Spider = {
		body = 4, sight = 60, crouched = 26, view = 120, close = 9, roam = 9, run = 20, notice = 0.45, patience = 26, peace = 6, push = 160, twist = 10,
		climbs = true, bursts = { 1.8, 0.8 },
		attack = { way = "Leap", reach = 26, near = 5, warn = 0.8, air = 0.4, jaw = 5.5, rest = 1.8, why = "Webbed" },
	},
	Shark = {
		body = 3, sight = 0, crouched = 0, view = 180, close = 0, roam = 11, run = 19.5, notice = 0.5, patience = 22, peace = 7, push = 40, twist = 4,
		under = true, attack = { way = "Burst", reach = 9, warn = 0.85, air = 0.9, jaw = 6, rest = 3, why = "Jaws" },
	},
	Robot = {
		body = 4, sight = 78, crouched = 62, view = 32, close = 7, roam = 9, run = 13, notice = 0, patience = 22, peace = 7, twist = 3.2,
		scans = 1, deaf = false, attack = { way = "Line", reach = 60, warn = 0.75, jaw = 2.4, rest = 1.1, why = "Zapped", shots = 3 },
	},
	Slime = {
		body = 4, sight = 70, crouched = 45, view = 180, close = 12, roam = 7, run = 10.8, notice = 0.4, patience = 45, peace = 5, twist = 6,
		splits = 3, attack = { way = "Leap", reach = 15, near = 0, warn = 0.85, air = 0.55, jaw = 6, rest = 2.6, why = "Slimed" },
	},
} :: { [string]: Kind }

-- What a hit costs. slow: seconds in which you are slower.
Kinds.Hurts = {
	Bite = { 35 }, Charge = { 45 },
	Grabbed = { 16, slow = 1 }, Chilled = { 25, slow = 3 }, Statue = { 45 }, Honked = { 35 }, Webbed = { 25, slow = 2.5 }, Jaws = { 45 }, Zapped = { 22 }, Slimed = { 20, slow = 2.5 },
} :: { [string]: { [any]: number } }
Kinds.Slow = 0.6 -- of your usual speed

return Kinds
