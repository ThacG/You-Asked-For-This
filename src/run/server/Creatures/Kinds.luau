--!strict
-- Every monster that Hunter can play, as numbers. A new one is a row in here, a row in Fit, its words in Blanks and RunText, and its
-- joints in CreatureArt. For comparison: a player sneaks at 8, carries at 12, walks at 16 and sprints at 21 for four seconds.
local Kinds = {}

export type Attack = {
	way: string, -- Swipe: at arm's length. Leap: onto a marked spot. Burst: up through the floor. Line: a shot along a marked line. The others: see Moves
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
	naps: boolean?, -- lies around as a heap until somebody comes too close
	howls: boolean?, -- everybody near it goes weak at the knees, and everything else that hunts comes to see
	smells: boolean?, -- follows the way you took, unless you sneaked
	knows: boolean?, -- once it has seen you it always knows where you are
	loots: boolean?, -- carries loot to its chest while it finds nobody
	keeps: number?, -- likes to stay this far away
	eats: boolean?, -- drops everything for loot that somebody put down
	fakes: number?, -- pretends to be one of the crew, and only goes for whoever comes this close
	sings: boolean?, -- whoever hears it while it hunts can only walk on the beat, see the client's Songs
	snatches: boolean?, -- takes what you hold and runs away with it
	calm: boolean?, -- has no interest in anybody who stands still
	strict: boolean?, -- only minds whoever runs or makes a racket, see Kinds.Strict
	crows: boolean?, -- moves only while its crows are in the air, see Kinds.Crows
	rolls: boolean?, -- grows while it rolls and melts in the warm, see Snow
	lies: boolean?, -- does nothing but lie in the way, see Loaf
	toyed: boolean?, -- plays with whoever it catches, see Tease
	own: string?, -- has rules of its own in place of hunting: see OWN in Hunter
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
	Skeleton = {
		body = 3, sight = 62, crouched = 30, view = 70, close = 5, roam = 8, run = 14.5, notice = 0.7, patience = 20, peace = 6, twist = 6,
		naps = true, keeps = 12, count = function(crew, depth)
			return if crew >= 3 or depth >= 3 then 3 else 2
		end,
		attack = { way = "Boomerang", reach = 32, near = 0, warn = 0.7, jaw = 2.6, rest = 2.4, why = "Boned" },
	},
	Vampire = {
		body = 3, sight = 70, crouched = 34, view = 95, close = 8, roam = 8, run = 15.6, notice = 0.6, patience = 24, peace = 7, push = 90, twist = 7,
		attack = { way = "Dash", reach = 24, near = 0, warn = 0.8, jaw = 3.2, rest = 3.1, why = "Drained" },
	},
	Alien = {
		body = 3, sight = 74, crouched = 46, view = 110, close = 8, roam = 9, run = 13, notice = 0.6, patience = 26, peace = 7, twist = 6,
		keeps = 24, attack = { way = "Abduct", reach = 46, near = 0, warn = 2.1, jaw = 4.6, rest = 2, why = "Abducted" },
	},
	Werewolf = {
		body = 4, sight = 66, crouched = 30, view = 100, close = 9, roam = 10, run = 18.4, notice = 1, patience = 26, peace = 8, push = 70, twist = 5,
		howls = true, smells = true, attack = { way = "Flurry", reach = 6.5, warn = 0.5, jaw = 5.6, rest = 2.6, why = "Clawed", step = 13 },
	},
	Mummy = {
		body = 3, sight = 56, crouched = 26, view = 75, close = 6, roam = 6, run = 10.4, notice = 0.8, patience = 60, peace = 5, twist = 4,
		knows = true, attack = { way = "Lasso", reach = 27, near = 0, warn = 0.85, jaw = 2, rest = 3, why = "Lassoed" },
	},
	Witch = {
		body = 3, sight = 70, crouched = 40, view = 100, close = 7, roam = 8, run = 13.6, notice = 0.6, patience = 24, peace = 7, twist = 6,
		keeps = 17, attack = { way = "Brew", reach = 36, near = 0, warn = 1.05, jaw = 4.8, rest = 3.2, why = "Frogged" },
	},
	Pirate = {
		body = 4, sight = 82, crouched = 52, view = 75, close = 7, roam = 8, run = 12.4, notice = 0.7, patience = 24, peace = 8, twist = 4,
		keeps = 26, loots = true, attack = { way = "Volley", reach = 62, near = 9, warn = 1.05, jaw = 4.4, rest = 3.4, why = "Cannon" },
	},
	Ninja = {
		body = 3, sight = 74, crouched = 36, view = 120, close = 10, roam = 11, run = 16.5, notice = 0.35, patience = 20, peace = 9, push = 160, twist = 12,
		keeps = 18, attack = { way = "Sly", reach = 36, near = 0, warn = 1, jaw = 5, rest = 2.2, why = "Shadowed" },
	},
	Dragon = {
		body = 5, sight = 84, crouched = 48, view = 70, close = 9, roam = 8, run = 14.4, notice = 1, patience = 24, peace = 8, push = 50, twist = 3,
		keeps = 20, attack = { way = "Breath", reach = 40, near = 0, warn = 1.15, jaw = 3.6, rest = 4.4, why = "Torched" },
	},
	Bear = {
		body = 4, sight = 62, crouched = 28, view = 90, close = 8, roam = 8, run = 17.4, notice = 0.9, patience = 24, peace = 8, push = 60, twist = 4,
		eats = true, attack = { way = "Quake", reach = 11, near = 0, warn = 0.85, jaw = 17, rest = 2.8, why = "Quaked" },
	},
	Gorilla = {
		body = 4, sight = 72, crouched = 38, view = 105, close = 8, roam = 9, run = 16.2, notice = 0.7, patience = 26, peace = 7, push = 90, twist = 6,
		climbs = true, keeps = 20, attack = { way = "Hurl", reach = 50, near = 0, warn = 1.1, air = 0.6, jaw = 5, rest = 2.4, why = "Hurled" },
	},
	Snake = {
		body = 3, sight = 58, crouched = 24, view = 100, close = 8, roam = 9, run = 17, notice = 0.7, patience = 26, peace = 9, push = 110, twist = 6,
		attack = { way = "Gulp", reach = 13, near = 0, warn = 0.7, jaw = 2.6, rest = 3, why = "Swallowed" },
	},
	Bees = {
		body = 2, sight = 66, crouched = 40, view = 180, close = 6, roam = 10, run = 18.6, notice = 0.6, patience = 22, peace = 6, push = 120, twist = 14,
		climbs = true, calm = true, count = function(crew, _)
			return math.clamp(crew, 1, 3)
		end,
		attack = { way = "Swarm", reach = 5, warn = 0.6, jaw = 5, rest = 0.9, why = "Stung", step = 14 },
	},
	Wizard = {
		body = 3, sight = 76, crouched = 42, view = 95, close = 7, roam = 7, run = 12.6, notice = 0.7, patience = 26, peace = 8, twist = 6,
		keeps = 24, attack = { way = "Orb", reach = 46, near = 0, warn = 0.9, jaw = 2.6, rest = 3.4, why = "Orbed" },
	},
	Devil = {
		body = 3, sight = 72, crouched = 36, view = 100, close = 8, roam = 8, run = 14.8, notice = 0.7, patience = 24, peace = 8, twist = 6,
		keeps = 15, attack = { way = "Cage", reach = 38, near = 0, warn = 0.75, jaw = 11, rest = 4, why = "Caged" },
	},
	Yeti = {
		body = 4, sight = 70, crouched = 34, view = 95, close = 8, roam = 7, run = 14, notice = 0.8, patience = 24, peace = 8, push = 70, twist = 4.5,
		keeps = 18, attack = { way = "Snowball", reach = 46, near = 0, warn = 1, jaw = 4.6, rest = 3.4, why = "Frozen" },
	},
	Doppelganger = {
		body = 3, sight = 60, crouched = 40, view = 180, close = 6, roam = 13, run = 18.6, notice = 0.8, patience = 11, peace = 16, push = 120, twist = 10,
		fakes = 10, deaf = true, count = function(crew, depth)
			return if crew >= 3 or depth >= 4 then 2 else 1
		end,
		attack = { way = "Mirror", reach = 13, near = 0, warn = 0.8, air = 0.45, jaw = 4.6, rest = 2.6, why = "Copied" },
	},
	Brainrot = {
		body = 4, sight = 64, crouched = 34, view = 110, close = 8, roam = 8, run = 13.8, notice = 0.8, patience = 26, peace = 8, push = 70, twist = 6,
		sings = true, keeps = 12, attack = { way = "Chorus", reach = 34, near = 0, warn = 1.8, jaw = 4.4, rest = 3.2, why = "Stomped" },
	},
	Goose = {
		body = 3, sight = 64, crouched = 34, view = 125, close = 9, roam = 9, run = 17, notice = 0.75, patience = 15, peace = 11, push = 70, twist = 9, snatches = true,
		count = function(crew, depth)
			return if crew >= 3 or depth >= 5 then 2 else 1
		end,
		attack = { way = "Swipe", reach = 7, warn = 0.55, jaw = 6.5, rest = 1.8, why = "Nipped", step = 13 },
	},
	Teacher = {
		body = 3, sight = 66, crouched = 30, view = 110, close = 7, roam = 8, run = 18, notice = 0.6, patience = 16, peace = 6, push = 100, twist = 7,
		strict = true, attack = { way = "Detention", reach = 6, warn = 0.7, jaw = 6, rest = 2, why = "Detained", step = 12 },
	},
	Scarecrow = {
		body = 3, sight = 70, crouched = 40, view = 180, close = 8, roam = 9, run = 18.5, notice = 0.35, patience = 30, peace = 6, push = 120, twist = 8,
		crows = true, count = function(crew, depth)
			return if crew >= 3 or depth >= 4 then 2 else 1
		end,
		attack = { way = "Flap", reach = 5.5, warn = 0.6, jaw = 6, rest = 2.4, why = "Pecked", step = 9 },
	},
	Snowman = {
		body = 4, sight = 68, crouched = 38, view = 180, close = 8, roam = 8, run = 14.6, notice = 0.5, patience = 30, peace = 7, push = 60, twist = 5,
		shy = true, rolls = true, attack = { way = "Tumble", reach = 6, warn = 0.65, jaw = 5.5, rest = 2.4, why = "Snowballed", step = 11 },
	},
	Loafer = { -- the big capybara. It never attacks: the row's attack is there because every monster has one
		body = 4, sight = 40, crouched = 20, view = 90, close = 6, roam = 6, run = 7, notice = 1, patience = 1, peace = 1, push = 30, twist = 3,
		lies = true, deaf = true, attack = { way = "Nap", reach = 1, warn = 1, jaw = 1, rest = 1, why = "Loafed" },
	},
	Tiger = {
		body = 4, sight = 66, crouched = 32, view = 115, close = 8, roam = 9, run = 17.4, notice = 0.9, patience = 26, peace = 10, push = 90, twist = 7,
		toyed = true, attack = { way = "Paw", reach = 6.5, warn = 0.7, jaw = 6.5, rest = 1.2, why = "Pawed", step = 14 },
	},
	Gingerbread = {
		body = 3, sight = 66, crouched = 34, view = 110, close = 8, roam = 8, run = 34, notice = 0, patience = 1, peace = 4, push = 200, twist = 6,
		own = "Ginger", attack = { way = "Sprint", reach = 90, warn = 1.2, jaw = 3, rest = 2, why = "Crumbed" },
	},
	Gnome = {
		body = 2, sight = 60, crouched = 34, view = 180, close = 8, roam = 9, run = 19, notice = 0, patience = 1, peace = 18, push = 120, twist = 12,
		own = "Gnome", deaf = true, attack = { way = "Laces", reach = 4, warn = 0.9, jaw = 4, rest = 2, why = "Laced" },
	},
	Tornado = { -- it never attacks: the row's attack is there because every monster has one
		body = 4, sight = 30, crouched = 20, view = 180, close = 6, roam = 10, run = 10, notice = 1, patience = 1, peace = 1, push = 40, twist = 3,
		own = "Whirl", deaf = true, attack = { way = "Whirl", reach = 1, warn = 1, jaw = 1, rest = 1, why = "Whirled" },
	},
	Octopus = {
		body = 4, sight = 40, crouched = 26, view = 180, close = 8, roam = 7, run = 9, notice = 0, patience = 1, peace = 1, push = 40, twist = 3,
		own = "Octopus", attack = { way = "Reach", reach = 26, warn = 0.9, jaw = 1, rest = 2, why = "Tentacled" },
	},
	Frog = {
		body = 3, sight = 60, crouched = 34, view = 130, close = 8, roam = 9, run = 17, notice = 0, patience = 1, peace = 1, push = 120, twist = 9,
		own = "Frog", attack = { way = "Tongue", reach = 24, warn = 1, jaw = 2.2, rest = 3.5, why = "Tongued" },
	},
	Grandma = {
		body = 3, sight = 50, crouched = 30, view = 180, close = 8, roam = 5, run = 8.5, notice = 1, patience = 1, peace = 1, push = 30, twist = 3,
		own = "Granny", deaf = true, attack = { way = "Handbag", reach = 7, warn = 1, jaw = 4, rest = 2, why = "Handbagged" },
	},
	Crocodile = { -- a log until somebody comes close, see Croc
		body = 3, sight = 30, crouched = 20, view = 180, close = 6, roam = 4, run = 22, notice = 0, patience = 3, peace = 8, push = 160, twist = 8,
		count = function(crew, depth)
			return if crew >= 3 or depth >= 4 then 2 else 1
		end,
		own = "Croc", deaf = true, attack = { way = "Snap", reach = 6, warn = 0.45, jaw = 5.5, rest = 1.6, why = "Snapped" },
	},
	Santa = {
		body = 3, sight = 70, crouched = 40, view = 180, close = 8, roam = 9, run = 14, notice = 0.6, patience = 30, peace = 6, push = 90, twist = 6,
		own = "Santa", deaf = true, attack = { way = "List", reach = 7, warn = 1.5, jaw = 5, rest = 3, why = "Listed" },
	},
	Rat = { -- twelve of them, and none of them bites
		body = 2, sight = 40, crouched = 20, view = 180, close = 6, roam = 11, run = 19, notice = 0.3, patience = 10, peace = 4, push = 140, twist = 14,
		climbs = true, count = function(_, _)
			return 12
		end,
		own = "Rat", attack = { way = "Nibble", reach = 1, warn = 1, jaw = 1, rest = 1, why = "Nibbled" },
	},
	Baby = { -- asleep until somebody is loud
		body = 4, sight = 60, crouched = 40, view = 180, close = 8, roam = 8, run = 13, notice = 0, patience = 1, peace = 12, push = 40, twist = 3,
		own = "Baby", attack = { way = "Hug", reach = 5, warn = 1.5, jaw = 5, rest = 5, why = "Hugged" },
	},
	Elephant = {
		body = 4, sight = 70, crouched = 45, view = 150, close = 12, roam = 7, run = 11.5, notice = 0, patience = 1, peace = 1, push = 20, twist = 1.8,
		own = "Trunk", attack = { way = "Parade", reach = 6, warn = 1, jaw = 5, rest = 3, why = "Trampled" },
	},
	Troll = { -- he never comes after anybody
		body = 4, sight = 40, crouched = 40, view = 180, close = 12, roam = 6, run = 6, notice = 0, patience = 1, peace = 1, push = 30, twist = 4,
		own = "Troll", attack = { way = "Toll", reach = 5, warn = 1, jaw = 5, rest = 2, why = "Tolled" },
	},
	GiantCrab = {
		body = 4, sight = 60, crouched = 34, view = 180, close = 10, roam = 8, run = 36, notice = 0, patience = 1, peace = 3, push = 90, twist = 5,
		own = "Crab", attack = { way = "Pinch", reach = 46, warn = 3, jaw = 6, rest = 2.5, why = "Snipped" },
	},
	Bat = { -- blind: it only finds what moves while its ring comes past
		body = 2, sight = 1, crouched = 1, view = 180, close = 0, roam = 15, run = 24, notice = 0, patience = 1, peace = 4, push = 120, twist = 8,
		climbs = true, own = "Bat", deaf = true, attack = { way = "Echo", reach = 60, warn = 0.8, jaw = 4.5, rest = 2, why = "Echoed" },
	},
	Nutcracker = {
		body = 3, sight = 64, crouched = 64, view = 50, close = 0, roam = 9, run = 17, notice = 0, patience = 1, peace = 6, push = 90, twist = 6,
		own = "Drummer", deaf = true, attack = { way = "Drum", reach = 64, warn = 1.2, jaw = 4.5, rest = 3, why = "Drummed" },
	},
	Noob = { -- on your side, as far as he understands it
		body = 2, sight = 60, crouched = 60, view = 180, close = 8, roam = 9, run = 17, notice = 0, patience = 1, peace = 1, push = 90, twist = 8,
		own = "Noob", deaf = true, attack = { way = "Help", reach = 1, warn = 1, jaw = 1, rest = 1, why = "Helped" },
	},
} :: { [string]: Kind }

-- What a hit costs. slow: seconds in which you are slower.
Kinds.Hurts = {
	Bite = { 35 }, Charge = { 45 },
	Grabbed = { 16, slow = 1 }, Chilled = { 25, slow = 3 }, Statue = { 45 }, Honked = { 35 }, Webbed = { 25, slow = 2.5 }, Jaws = { 45 }, Zapped = { 22 }, Slimed = { 20, slow = 2.5 },
	Boned = { 20 }, Drained = { 24 }, Abducted = { 18 }, Howled = { 0, slow = 1.6 }, Clawed = { 30 }, Lassoed = { 16, slow = 1.2 }, Frogged = { 12 }, Cannon = { 32 }, Shadowed = { 28 }, Starred = { 14 },
	Torched = { 28 }, Scorched = { 8 }, Quaked = { 28, slow = 1 }, Hurled = { 30 }, Swallowed = { 12 }, Stung = { 9 }, Orbed = { 26 }, Caged = { 30 }, Frozen = { 14 }, Copied = { 42 }, Stomped = { 16 }, Nipped = { 14 },
	Detained = { 0 }, Pecked = { 22, slow = 1.5 }, -- detention costs time, not health
	Snowballed = { 24, slow = 1.5 }, Loafed = { 0 }, Pawed = { 8 },
	Crumbed = { 30 }, Laced = { 0 }, Whirled = { 0 }, -- laces cost time, not health
	Tentacled = { 0 }, Tongued = { 10, slow = 2.5 }, Handbagged = { 6 },
	Snapped = { 28, slow = 1.5 }, Listed = { 0 }, Nibbled = { 0 },
	Hugged = { 0 }, Trampled = { 8, slow = 1 }, Tolled = { 0 }, Snipped = { 6, slow = 1 }, Echoed = { 16 }, Drummed = { 20 }, Helped = { 0 },
} :: { [string]: { [any]: number } }
Kinds.Slow = 0.6 -- of your usual speed
Kinds.Frog = { lasts = 7, size = 0.5, legs = 0.9 } -- what a flask turns you into
Kinds.Fed = { lasts = 12, legs = 1.14 } -- how a vampire feels after a bite
Kinds.Chest = { most = 8, near = 12 } -- how much fits into a pirate's chest, and how close to it he leaves things alone
Kinds.Meal = { near = 48, takes = 4.5 } -- how far a bear smells loot on the floor, and how long it is busy with it
-- A teacher. running: studs a second that count as running, whatever the legs are told. grudge: seconds of walking nicely until you are
-- forgiven. blame: how close to a racket somebody has to be to get the blame for it.
Kinds.Strict = { running = 26, grudge = 6, blame = 10 }
Kinds.Crows = { lasts = 7, near = 40 } -- seconds in the air after a noise, and how close running has to be to scare them up
-- A snowman. most: how big it gets, as a share. grows, melts: of that share a second. puddle: this small, and it is water for gone seconds.
-- lamps: how many warm lamps come with it, warm: how far each one reaches.
Kinds.Snow = { most = 1.7, grows = 0.07, melts = 1.5, puddle = 0.55, gone = 14, lamps = 3, warm = 9 }
-- The big capybara. smells: food this close gets it up. short: how far before your goal it lies down. home: never closer to the capsule.
-- calm: nothing gets excited this close to it. watched: it does not get up with somebody this close.
Kinds.Loaf = { walk = 7, smells = 60, takes = 4, full = 30, stays = 25, short = 12, home = 30, calm = 15, watched = 22 }
-- A tiger's game. carries, head: seconds in its mouth and seconds of head start. catches: goes before it is bored. shiny: how far off it
-- notices loot somebody dropped, and plays: seconds with it.
Kinds.Toy = { carries = 4.5, head = 2.6, catches = 3, bored = 25, pace = 11, home = 30, shiny = 40, plays = 9 }
Kinds.It = { sight = 1.4, draw = 0.35 } -- the problem Tag: whoever is "it" shows further, and counts as this much closer
-- The gingerbread man. warn: the same whatever his size, so a step aside is always possible. wet: of his speed in water. stop: never closer
-- to the capsule. door: where he does not wander. crumbs: seconds until he is whole again, at most 15.
Kinds.Ginger = { warn = 1.2, speed = 34, wet = 0.35, crumbs = 12, longest = 240, near = 6, far = 90, stop = 15, door = 34 }
-- The gnome. look: cosine of how straight somebody has to look at it. behind: where it wants to stand. tie: seconds for the knot.
Kinds.Gnome = { look = math.cos(math.rad(22)), seen = 40, behind = 3, reach = 4, tie = 0.9, flee = 6, creep = 11, door = 34 }
-- Tied shoelaces. help: seconds a colleague holds E. alone: seconds until the knot gives way with nobody else there. most: at the latest.
-- door: this close to the capsule they come undone, so they never keep anybody out.
Kinds.Lace = { help = 2, reach = 7, alone = 6, most = 30, door = 30 }
-- The tornado, see Whirl and StormService.
-- home: nothing around the capsule is touched. keeps: its middle stays this far away. extra: how much further from the capsule anything may
-- land. safe: seconds until it takes the same one again. pull and core: how far it draws things in, and from where it has them. throws: how
-- far they fly. In: under a roof. hurts, most and least: what a landing costs, the most it ever does, and the health that always stays.
-- dizzy: how long a monster lies there. rips: seconds between two things it breaks. things and beasts: how many of them fly at once.
Kinds.Whirl = {
	home = 45, keeps = 57, extra = 30, safe = 12, first = 3, -- first: seconds from the doors to the siren
	pull = 45, core = 7, throws = { 26, 52 },
	pullIn = 22, coreIn = 4.5, throwsIn = { 11, 28 },
	hurts = 18, most = 35, least = 10, dizzy = 2, rips = 0.4, things = 6, beasts = 2,
}
-- The octopus. arms: things it can hold. loud, startle: a noise this loud, this close, makes it drop everything. again: seconds until the same
-- person is robbed again. door: nothing is taken this close to the capsule.
Kinds.Octopus = { arms = 6, loud = 50, startle = 18, sulk = 8, rest = 2, again = 6, door = 34 }
-- The frog's tongue and hops. beat: seconds from hop to hop, air: share of it in the air. wet: how much faster in water.
Kinds.Tongue = { beat = 1.1, air = 0.5, high = 3, wet = 2, door = 34 }
-- Grandma. asking: how close she asks, far: how far away counts as walking off, running: studs a second that count as running past.
-- arm: her pace on an arm. seat: how close to a seat. stool: after this many studs she unfolds her own. patience: times she is ignored.
Kinds.Granny = { asking = 7, asks = 5, far = 13, running = 18, lost = 22, arm = 10, seat = 5, stool = 60, knits = 60, heals = 25, patience = 3, sulk = 5, door = 34 }
-- The crocodile. near: closer than this it snaps. quick: seconds on land, then it lies for lies seconds. over: feet higher than this jump over it.
Kinds.Croc = { near = 6, quick = 3, lies = 6, chases = 24, over = 1.5, door = 34 }
-- Santa. again: seconds until the same person is looked at again. sack: a thing dropped or thrown this close empties it. keeps: seconds until
-- a thing falls out by itself, so nothing is gone for good. present: what an empty-handed person gets when the sack is empty.
Kinds.Santa = { again = 25, sack = 8, keeps = 75, present = 30, door = 34 }
-- The rats. scatter, loud: a noise this loud or running steps this close send one off. grabs, stash: reach of a paw. pile: what lies this close
-- to the nest stays. door: nothing is taken this close to the capsule.
Kinds.Rats = { scatter = 12, loud = 60, running = 18, flees = 20, hides = 4, grabs = 3, stash = 3.5, pile = 7, door = 34, far = 70 }
-- The baby. sleep: how many noises it sleeps through, loud: how far a noise has to carry to count, again: seconds until the next one counts,
-- beat: the shortest and longest pause between two bows of the lullaby, verses: how many bows, tired: how long it sits around alone.
Kinds.Baby = { sleep = 3, loud = 90, again = 1.5, warn = 1.5, cry = 120, cries = 1.6, hugs = 5, peace = 14, reach = 5, beside = 13, beat = { 0.5, 2.6 }, verses = 3, tired = 40, door = 34 }
-- The elephant. gap: how close it follows, smells: from how far it finds food, thanks: who stood this close brought it, unload: how far from
-- the capsule it puts its load down, leans: how long it pushes before the wall goes, waits: for somebody who is gone, body: how far its head reaches.
Kinds.Trunk = { gap = 9, smells = 34, mouth = 5, thanks = 24, chews = 2.5, unload = 17, leans = 1.2, detour = 6, waits = 12, body = 2, door = 34 }
-- The troll. asks and stops: how close to his door he asks and how close is too close, fine: what it costs then, passes: how long the way is
-- free, sighs: how long somebody with nothing has to stand there, mercy: how long he looks away for that, throw: studs.
Kinds.Toll = { asks = 15, stops = 6, fine = 2, passes = 60, sighs = 6, mercy = 15, throw = 20, door = 40 }
-- The giant crab. turns: how long it turns before it runs, locks: the end of that, in which it has made up its mind, turn: how fast, far: how
-- far it runs in one go, nose: what still counts as beside it, as a cosine.
Kinds.Crab = { turns = 3, locks = 0.7, turn = 1.1, far = 52, nose = 0.72, door = 42 }
-- The bat. every: seconds between two rings, pace and ring: how fast and how far one runs, still: slower than this is furniture, moves: rings
-- on one spot, ceiling: how high it hangs.
Kinds.Bat = { every = 4, pace = 40, ring = 60, still = 1.5, moves = 3, ceiling = 9, door = 34 }
-- The nutcracker. near: how close to bow, twice: seconds for both bows, serves: how long he marches behind you, alarm: how far the drum
-- carries, angry: how long he marches after a runner, view: a cosine.
Kinds.Drum = { beat = 0.6, near = 15, twice = 3, view = 0.64, salutes = 1.1, serves = 40, behind = 6, waits = 8, sulk = 5, alarm = 150, angry = 9, running = 18, locks = 14, door = 34 }
-- The new colleague. wrong: how often he brings something else, home: how often he carries his own finds to the capsule, greets: how close to
-- bow, breaks: seconds between two ideas, step: where he puts things down at the capsule.
Kinds.Noob = { wrong = 0.5, home = 0.5, greets = 14, gap = 7, grabs = 3, gives = 5, looks = 70, breaks = 12, longest = 40, waits = 15, loud = 80, step = 14, door = 34 }
Kinds.Point = { far = 70, view = 0.9, rest = 1.2 } -- pointing at a thing, for him and for the robot dog. view: a cosine
Kinds.Still = 4 -- slower than this, and bees think you are a flower
Kinds.Orb = { pace = 14.6, deeper = 0.5, turn = 1.5, lasts = 5.5, daze = 5 } -- the wizard's ball of magic. daze: how long he is out when it comes back to him
Kinds.Cage = { half = 0.6, closes = 2.3, room = 5 } -- half: of the gap in the ring, as an angle. room: how much free ground has to be behind the gap
Kinds.Belly = { lasts = 6, squeeze = 2.5, wriggles = 7 } -- squeeze: health a second. wriggles: jumps until a snake gives up
Kinds.Ice = { lasts = 3, touch = 5, after = 1.5 } -- touch: a colleague this close breaks it. after: seconds in which nobody freezes again
-- A goose with something in its beak. keeps: seconds until it is bored with it. corner: this close, and it lets go, but not in the first seconds
-- (grace). Its pace lies between your walk and your sprint, so two people or a short cut are better than running after it.
Kinds.Beak = { keeps = 24, pace = 17.6, corner = 6, grace = 2.4, honks = 2.4, loud = 80 }
Kinds.Fake = { far = 20, near = 7, creeps = 0.45, blank = 8 } -- how far behind somebody a doppelganger strolls, and how much closer it gets every second, so it dares to attack after about twenty seconds behind the same person. blank: seconds without a face for whoever it copied
Kinds.Chorus = { beat = 0.6, falls = 0.95, most = 6 } -- a stomp on every beat of RunConfig.Song, and how long each one is announced
Kinds.Fire = { lasts = 10, hurts = 8, spreads = 2.6, far = 7, most = 12, wet = 0.3, floor = 4.5 } -- burning furniture. far: the gap it jumps to the next thing. most: things per fire. wet: how much of the time is left in a flood

return Kinds
