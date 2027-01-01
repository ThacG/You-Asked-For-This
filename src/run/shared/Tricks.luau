--!strict
-- What makes every target its own job. Numbers only: how it moves is in Creatures/Pets, what the trick does is in TrickService, and how
-- it looks is in TrickController. Every target needs a trick that no other one has, and the tests insist on it.
local Tricks = {}

export type Trick = { trick: string, [string]: any }

Tricks.List = {
	Chicken = { trick = "Eggs", most = 3, value = 14 }, -- every fright costs it an egg, and you may keep the egg
	Cat = { trick = "Ignore" }, -- comes to whoever turns their back, pushes things over
	Dog = { trick = "Guard", near = 48, every = 5 }, -- barks when something that hunts comes close, even in your arms
	Pig = { trick = "Eats" }, -- any loot on the floor is bait, and it is gone afterwards
	Cow = { trick = "Kick", hurts = 12 }, -- never from behind
	Rabbit = { trick = "Hops" }, -- jumps over furniture when it runs
	Monkey = { trick = "Steals", near = 7, every = 22 }, -- takes what is in your hand, and drops it when it is tired or caught
	Capybara = { trick = "Calm", near = 16, pace = 0.66 }, -- nothing hunts anybody beside it, but it is heavy
	Duck = { trick = "Voice", every = 6 }, -- quacks from where it is not
	Penguin = { trick = "Ice", every = 6, radius = 3.6, lasts = 14 }, -- slides on its belly and leaves ice
	Pizza = { trick = "Hot", holds = 7, rest = 3, hurts = 5 }, -- burns your hands, so pass it on
	Burger = { trick = "Layers", layers = 2 }, -- the first grabs only get you the bun
	Donut = { trick = "Rolls" }, -- straight ahead until it hits something, then it is dizzy
	Banana = { trick = "Peels", every = 15, radius = 1.9, lasts = 30 }, -- you know what happens
	Taco = { trick = "Spicy", every = 7, radius = 2.4, lasts = 4, hurts = 8 }, -- leaves fire behind it
	Cake = { trick = "Party", near = 13, heals = 3 }, -- the crew gets better around it
	IceCream = { trick = "Melts", over = 16, least = 0.55, every = 9, radius = 2.4, lasts = 18, sticky = 0.55 }, -- smaller with every second it runs, and sticky
	Cheese = { trick = "Slices", fakes = 2 }, -- three run away, one is real
	Coffee = { trick = "Buzz", near = 14, pace = 1.3 }, -- everybody near it is faster
	Phone = { trick = "Rings" }, -- loud, unless whoever holds it sneaks
	Toilet = { trick = "Flush", near = 9, every = 7 }, -- washes everybody away, then it has to fill up
	Money = { trick = "Cash", every = 2.4, most = 7, value = 7 }, -- loses notes that you may keep
	Diamond = { trick = "Flash", near = 26, every = 9 }, -- blinds whoever looks at it
	Sock = { trick = "Vanishes", every = 15 }, -- is somewhere else as soon as nobody looks
	Homework = { trick = "Boring", near = 14, pace = 0.72, held = 0.88 }, -- follows you around and makes you slow
	Fish = { trick = "Flops", holds = 8 }, -- jumps out of your arms, to where you look
	Balloon = { trick = "Lifts" }, -- higher jumps and slow falling until it pops, see Lifting
	Football = { trick = "Ball" }, -- nobody can carry it, so kick it home, see Rolling
	Magnet = { trick = "Pulls" }, -- metal comes to whoever holds it, see Pulling
	Pumpkin = { trick = "Candle", wide = 7 }, -- its light keeps hunters out while the candle burns, see Candles
	Piano = { trick = "Notes", step = 3.5, soft = 8, loud = 120, quiet = 12, roll = 10, most = 6 }, -- a note with every step, and wheels
	Train = { trick = "Follow" }, -- comes after whoever whistled, see Train
	-- holds: seconds in one pair of hands. cools: seconds on the floor afterwards. throw: how far it flies to a colleague.
	Potato = { trick = "Heat", holds = 7, cools = 4, throw = 30 },
	-- cracks: knocks until it is scrambled. hatches: seconds carried without one. bumps: share of the carrying speed that hurts it at a wall, at a sprint, drop: studs fallen.
	NestEgg = { trick = "Shell", cracks = 3, hatches = 90, rest = 1.5, bumps = 0.6, drop = 4.5, chick = 0.25, pace = 17 },
	-- after: seconds on the floor until it cries, again: between two cries. shield: seconds until it can take another hit for you.
	Teddy = { trick = "Comfort", after = 5, again = 4, loud = 90, shield = 30 },
	-- pace: led by the hand. trail: studs between two rainbow spots, lasts: seconds they shine. calls: seconds between what monsters hear of it.
	Unicorn = { trick = "Trust", pace = 15, trail = 4, lasts = 20, calls = 3, loud = 45, reach = 10 },
	-- speed: faster than anybody sprints. stops: a blocker this close ahead turns it. dizzy turns within that many seconds, and it spins.
	-- winds: seconds until its spring runs down. drive: how much faster it makes whoever holds it, turn: how far round in a second.
	ToyCar = { trick = "Race", speed = 26, sees = 8, stops = 5, honks = 8, dizzy = 3, within = 25, spins = 4, winds = 40, rest = 5, drive = 1.5, turn = 1.8, lap = 120, home = 30 },
	-- every: seconds between two surprises. reach: who gets the sweets. light: seconds of low weight. slow: seconds of glue.
	LuckyBlock = { trick = "Lucky", every = 25, reach = 14, heals = 15, light = 8, slow = 3, loud = 400, breach = 14, gap = 8 },
	-- wait: seconds between two clicks. draught: seconds between two gusts. stuck: share of the pace in a doorway while open.
	Umbrella = { trick = "Brolly", wait = 0.6, draught = 11, stuck = 0.08 },
	-- every: a new one falls. glows: seconds on the ground until it goes out. light: studs it lights.
	Star = { trick = "Falls", every = 60, glows = 40, light = 40, far = 40 },
	-- reigns: seconds on one head. rest: before a lone wearer may again. bow: how close a small one bows, for bows seconds, once in again
	-- seconds. wants: how far a big one notices the king.
	Crown = { trick = "Reign", reigns = 30, rest = 6, bow = 12, bows = 4, again = 14, wants = 90 },
	-- flags: in one round. least, most: studs on foot between two. apart: no two closer than this. pace: how fast somebody has to run.
	-- start, grace: seconds on top, once and for every flag. touch: how close counts. rest: until the bell works again. shines: the spotlight.
	Trophy = { trick = "Podium", flags = 5, least = 22, most = 58, apart = 16, pace = 13, start = 4, grace = 2.5, touch = 6, rest = 4, shines = 60, loud = 90 },
	-- pace: studs a second. scared: how close something loud or something with teeth is. hides: seconds with its head in, brave: seconds
	-- until it is scared again. salad: how much quicker food makes it, for fast seconds, from eats studs away.
	Turtle = { trick = "Slow", pace = 3.8, scared = 30, loud = 60, hides = 6, brave = 7, salad = 1.9, fast = 20, eats = 9 },
	-- least, most: studs on foot from the map to the cross. drift: how far the cross moves when it is folded. still: what counts as standing.
	TreasureMap = { trick = "Cross", least = 55, most = 130, drift = 10, still = 1.5, digs = 3, near = 9 },
	-- winds: seconds on one key. low: when it starts to stumble. every: seconds between two things it fetches. barks: how far it smells
	-- what hunts, bark: seconds between two warnings.
	RobotDog = { trick = "Key", winds = 75, low = 15, turns = 2, pace = 17, every = 12, barks = 75, bark = 6, longest = 30 },
} :: { [string]: Trick }

-- Does somebody at x, z stand behind a body that looks along yaw?
function Tricks.behind(yaw: number, x: number, z: number): boolean
	local far = math.sqrt(x * x + z * z)
	return far > 0.1 and (x * math.sin(yaw) + z * math.cos(yaw)) / far < -0.15
end

-- How big something is that melts, after this many seconds of running.
function Tricks.melted(row: Trick, ran: number): number
	return 1 - (1 - row.least) * math.clamp(ran / row.over, 0, 1)
end

-- Which way is down from here, and only where there is a real slope. height: of the ground at a spot, in studs.
function Tricks.downhill(height: (number, number) -> number, x: number, z: number): (number?, number?)
	local here, most = height(x, z), 0.35 -- less than this in three studs is flat
	local bx: number?, bz: number? = nil, nil
	for i = 0, 7 do
		local turn = i * math.pi / 4
		local dx, dz = math.sin(turn), math.cos(turn)
		local drop = here - height(x + dx * 3, z + dz * 3)
		if drop > most then
			bx, bz, most = dx, dz, drop
		end
	end
	return bx, bz
end

return Tricks
