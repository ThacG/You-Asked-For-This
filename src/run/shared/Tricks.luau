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

return Tricks
