--!strict
-- Does everything the crew asked for fit together? Every new map, monster, target or problem gets one row in here, and the tests try
-- all combinations. What does not fit is never refused. The first of these that works is what the crew gets:
--   Whole     it fits as it is
--   Smaller   it shrinks until it passes the doors, but never below the size at which it is still itself
--   Outside   too big for that, so it stays outside at full size and reaches in: a foot through the roof, a tail through the wall
--   Swap      head office sends the nearest thing that does work here
-- Pure rules, sizes in studs.
local Fit = {}

export type Place = { high: number, wide: number, has: { [string]: boolean } } -- high, wide: the smallest opening a monster has to pass
export type Body = { high: number, wide: number, least: number, needs: string?, outside: string?, power: number? } -- least: smallest scale. outside: how it reaches in. power: what it can break, 1 to 4, see Smash.Force
export type Problem = { needs: string?, clash: { string }? } -- clash: together they would be no fun
export type Result = { id: string, form: string, scale: number }
export type Rows = { Places: { [string]: Place }, Monsters: { [string]: Body }, Targets: { [string]: Body }, Problems: { [string]: Problem } }

Fit.Arms = 4.5 -- the biggest thing two arms can carry
Fit.Rows = {
	-- has: what a creature or a problem can count on. Ground to walk on, Lamps to fail, Roof to come through, Sky when there is no roof at all, Air to fly in, Water to swim in.
	Places = {
		Supermarket = { high = 12, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Backrooms = { high = 10.5, wide = 12, has = { Ground = true, Lamps = true, Roof = true } }, -- low ceilings: even the dinosaur has to duck
		School = { high = 12, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Hospital = { high = 12, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Prison = { high = 12, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Mansion = { high = 13, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Station = { high = 12, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		City = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Forest = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Beach = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Hotel = { high = 13, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Museum = { high = 13, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Airport = { high = 13, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Cruise = { high = 13, wide = 12, has = { Ground = true, Lamps = true, Roof = true } }, -- the sun deck is open, the two decks under it are not
		Pool = { high = 13, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		Circus = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Candyland = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Underwater = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Volcano = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Jungle = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Moon = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Arctic = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		ThemePark = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Zoo = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Castle = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Cavern = { high = 14, wide = 12, has = { Ground = true, Lamps = true, Roof = true } },
		-- Under the open sky. The lamp is the sun, and what is too big for a building walks about at full size.
		Desert = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Graveyard = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
		Farm = { high = 16, wide = 12, has = { Ground = true, Lamps = true, Roof = true, Sky = true } },
	},
	Monsters = {
		Dinosaur = { high = 12, wide = 6, least = 0.6, needs = "Ground", power = 2 },
		Kaiju = { high = 54, wide = 30, least = 0.8, needs = "Ground", outside = "Roof", power = 4 }, -- a small one would only be a lizard
		Sandworm = { high = 40, wide = 20, least = 0.8, needs = "Ground", outside = "Roof", power = 4 }, -- these are huge at every size, see Huge
		Cyclops = { high = 54, wide = 28, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		HauntedHouse = { high = 44, wide = 20, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		Colossus = { high = 44, wide = 28, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		Jellyfish = { high = 70, wide = 34, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		Centipede = { high = 40, wide = 20, least = 0.8, needs = "Ground", outside = "Roof", power = 4 }, -- with its front up a wall, and 120 long
		SkyWhale = { high = 64, wide = 34, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		WalkingVolcano = { high = 52, wide = 32, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		Hydra = { high = 42, wide = 26, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		Flytrap = { high = 42, wide = 20, least = 0.8, needs = "Ground", outside = "Roof", power = 4 },
		Zombie = { high = 6.4, wide = 3, least = 0.6, needs = "Ground", power = 1 },
		Ghost = { high = 7.5, wide = 4, least = 0.6, power = 0 },
		Statue = { high = 7.2, wide = 3, least = 0.6, needs = "Ground", power = 2 },
		Clown = { high = 7, wide = 3, least = 0.6, needs = "Ground", power = 1 },
		Spider = { high = 5, wide = 8, least = 0.5, needs = "Ground", power = 1 },
		Shark = { high = 8, wide = 5, least = 0.6, needs = "Ground", power = 2 },
		Robot = { high = 7, wide = 4.5, least = 0.6, needs = "Ground", power = 2 },
		Slime = { high = 6, wide = 6, least = 0.5, needs = "Ground", power = 1 },
		Skeleton = { high = 6.4, wide = 3, least = 0.6, needs = "Ground", power = 1 },
		Vampire = { high = 6.4, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Alien = { high = 7.2, wide = 3, least = 0.6, needs = "Ground", power = 0 },
		Werewolf = { high = 6.6, wide = 4, least = 0.6, needs = "Ground", power = 2 },
		Mummy = { high = 6.4, wide = 3, least = 0.6, needs = "Ground", power = 1 },
		Witch = { high = 7.8, wide = 3.4, least = 0.6, needs = "Ground", power = 1 },
		Pirate = { high = 7.2, wide = 4, least = 0.6, needs = "Ground", power = 2 },
		Ninja = { high = 6.3, wide = 3, least = 0.6, needs = "Ground", power = 0 },
		Dragon = { high = 10, wide = 7, least = 0.6, needs = "Ground", power = 2 },
		Bear = { high = 7.6, wide = 4.6, least = 0.6, needs = "Ground", power = 2 },
		Gorilla = { high = 7.4, wide = 5, least = 0.6, needs = "Ground", power = 2 },
		Snake = { high = 6, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Bees = { high = 8, wide = 6, least = 0.6, power = 0 },
		Wizard = { high = 8, wide = 3.4, least = 0.6, needs = "Ground", power = 0 },
		Devil = { high = 7.4, wide = 3.4, least = 0.6, needs = "Ground", power = 1 },
		Yeti = { high = 7.8, wide = 5, least = 0.6, needs = "Ground", power = 2 },
		Brainrot = { high = 6.8, wide = 4.4, least = 0.6, needs = "Ground", power = 1 },
		Goose = { high = 9.6, wide = 5, least = 0.6, needs = "Ground", power = 1 },
		Doppelganger = { high = 6, wide = 3, least = 0.6, needs = "Ground", power = 1 },
		Teacher = { high = 6.8, wide = 3, least = 0.6, needs = "Ground", power = 1 },
		Scarecrow = { high = 7.4, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Snowman = { high = 7.4, wide = 4.6, least = 0.6, needs = "Ground", power = 2 },
		Loafer = { high = 5.4, wide = 5, least = 0.6, needs = "Ground", power = 1 },
		Tiger = { high = 6, wide = 5, least = 0.6, needs = "Ground", power = 2 },
		Gingerbread = { high = 7, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Gnome = { high = 2.8, wide = 2, least = 0.6, needs = "Ground", power = 0 },
		Tornado = { high = 9, wide = 6, least = 0.6, power = 3 },
		Octopus = { high = 5.5, wide = 5, least = 0.6, needs = "Ground", power = 1 },
		Frog = { high = 4, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Grandma = { high = 5.5, wide = 3, least = 0.6, needs = "Ground", power = 0 },
		Crocodile = { high = 2.5, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Santa = { high = 7, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Rat = { high = 1.5, wide = 1.5, least = 0.6, needs = "Ground", power = 0 },
		Baby = { high = 10, wide = 8, least = 0.6, needs = "Ground", power = 1 },
		Elephant = { high = 9, wide = 6, least = 0.6, needs = "Ground", power = 4 },
		Troll = { high = 8, wide = 6, least = 0.6, needs = "Ground", power = 2 },
		GiantCrab = { high = 7, wide = 8, least = 0.6, needs = "Ground", power = 2 },
		Bat = { high = 5, wide = 5, least = 0.6, power = 0 },
		Nutcracker = { high = 8, wide = 4, least = 0.6, needs = "Ground", power = 1 },
		Noob = { high = 5, wide = 4, least = 0.6, needs = "Ground", power = 0 },
	},
	Targets = {
		Chicken = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Cat = { high = 4.4, wide = 3.3, least = 0.6, needs = "Ground" },
		Duck = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Dog = { high = 4.4, wide = 3.2, least = 0.6, needs = "Ground" },
		Pig = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Cow = { high = 4.4, wide = 3.6, least = 0.6, needs = "Ground" },
		Rabbit = { high = 4, wide = 3.1, least = 0.6, needs = "Ground" },
		Monkey = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Capybara = { high = 4.2, wide = 3.1, least = 0.6, needs = "Ground" },
		Penguin = { high = 4.4, wide = 2.8, least = 0.6, needs = "Ground" },
		Pizza = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Burger = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Donut = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Banana = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Taco = { high = 3.1, wide = 3.6, least = 0.6, needs = "Ground" },
		Cake = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		IceCream = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Cheese = { high = 3.3, wide = 2.8, least = 0.6, needs = "Ground" },
		Coffee = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Phone = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Toilet = { high = 4.2, wide = 2.6, least = 0.6, needs = "Ground" },
		Money = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Diamond = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Sock = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Homework = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Fish = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Balloon = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Football = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Magnet = { high = 4.4, wide = 3, least = 0.6, needs = "Ground" },
		Pumpkin = { high = 3.6, wide = 3.2, least = 0.6, needs = "Ground" },
		Piano = { high = 4.4, wide = 3.6, least = 0.6, needs = "Ground" },
		Train = { high = 3.6, wide = 3, least = 0.6, needs = "Ground" },
		Potato = { high = 3, wide = 2.6, least = 0.6, needs = "Ground" },
		NestEgg = { high = 3, wide = 2.4, least = 0.6, needs = "Ground" },
		Unicorn = { high = 5, wide = 3.6, least = 0.6, needs = "Ground" },
		Teddy = { high = 3.6, wide = 2.8, least = 0.6, needs = "Ground" },
		ToyCar = { high = 3, wide = 3.4, least = 0.6, needs = "Ground" },
		LuckyBlock = { high = 3, wide = 3, least = 0.6, needs = "Ground" },
		Trophy = { high = 3.6, wide = 2.6, least = 0.6, needs = "Ground" },
		Turtle = { high = 3, wide = 4, least = 0.6, needs = "Ground" },
		TreasureMap = { high = 3, wide = 3, least = 0.6, needs = "Ground" },
		RobotDog = { high = 3.4, wide = 2.6, least = 0.6, needs = "Ground" },
		Umbrella = { high = 4, wide = 3.6, least = 0.6, needs = "Ground" },
		Star = { high = 2.6, wide = 2.6, least = 0.6, needs = "Ground" },
		Crown = { high = 2.4, wide = 2.6, least = 0.6, needs = "Ground" },
	},
	Problems = {
		LowGravity = {},
		Slippery = { needs = "Ground" },
		Blackout = { needs = "Lamps" },
		Overtime = {},
		Echoes = {},
		Rage = { clash = { "Double" } },
		Double = { clash = { "Rage" } },
		Fog = { clash = { "Blackout" } },
		Flood = { needs = "Ground", clash = { "Slippery" } },
		Lava = { needs = "Ground", clash = { "Flood", "Meteors", "Slippery" } },
		Meteors = {},
		Tiny = {},
		Speed = { clash = { "Rage", "Sleepy" } },
		Sleepy = { clash = { "Overtime" } },
		Backwards = { clash = { "Slippery", "Lava" } },
		Wind = { clash = { "Slippery", "Backwards" } },
		Invisible = { clash = { "Blackout", "Fog", "Double", "Rage" } },
		Freeze = { clash = { "Slippery", "Wind", "Lava", "Meteors", "Backwards" } }, -- standing still has to be possible, and safe
		Swap = { clash = { "Backwards" } },
		GiantHeads = { clash = { "Tiny" } },
		Hiccups = {},
		Sticky = { needs = "Ground", clash = { "Slippery", "Flood" } },
		Friendship = { clash = { "Freeze", "Slippery", "Swap" } },
		Tag = { clash = { "Freeze" } },
		Bubbles = { needs = "Ground", clash = { "Freeze", "Slippery" } },
		Birthday = {},
		Earthquake = { needs = "Ground" },
		Gold = {},
		Dance = { clash = { "Freeze" } },
		Lag = { clash = { "Swap" } },
		TrafficLight = { clash = { "Freeze", "Dance", "Slippery", "Wind", "Lava", "Meteors", "Backwards" } }, -- one of them says stop at a time, and standing still has to be possible
		Sneeze = {},
		Snow = { needs = "Ground", clash = { "Flood", "Lava", "Slippery", "Sleepy" } },
		Loudspeaker = {},
		Quiz = { clash = { "Freeze", "TrafficLight", "Dance", "Backwards", "Meeting" } }, -- one of them wants a step to the side, the others something else
		Meeting = { clash = { "Dance", "Wind", "Lava", "Meteors", "Quiz" } }, -- standing still has to be possible
	},
} :: Rows

-- One body and one opening. Nil when there is no way at all.
function Fit.size(place: Place, body: Body): (string?, number)
	if body.needs and not place.has[body.needs] then
		return nil, 0
	end
	local scale = math.min(1, place.high / body.high, place.wide / body.wide)
	if scale >= 1 then
		return "Whole", 1
	elseif scale >= body.least then
		return "Smaller", scale
	elseif body.outside and place.has[body.outside] then
		return "Outside", 1
	end
	return nil, 0
end

local function sorted(list: { [string]: any }): { string }
	local names = {}
	for name in list do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

-- What the crew really gets. Ends with an error when nothing at all fits a place, so a test finds it and never a player.
function Fit.monster(place: string, id: string, rows: Rows?): Result
	local all = rows or Fit.Rows
	local here = all.Places[place]
	local form, scale = Fit.size(here, all.Monsters[id])
	if form then
		return { id = id, form = form, scale = scale }
	end
	for _, other in sorted(all.Monsters) do
		local instead, size = Fit.size(here, all.Monsters[other])
		if instead then
			return { id = other, form = "Swap", scale = size }
		end
	end
	error(`no monster fits into {place}`)
end

-- Who else comes along, deeper down. Only what fits as it is, nobody twice, and no packs: one of those is enough for anybody.
Fit.Packs = { Zombie = true, Skeleton = true, Bees = true, Rat = true } :: { [string]: boolean }
local held: { [string]: boolean } = {}
function Fit.hold(ids: { string }) -- the live game leaves out monsters that are not ready, see Unfinished
	for _, id in ids do
		held[id] = true
	end
end

function Fit.company(place: string, monster: string, count: number, seed: number, rows: Rows?): { string }
	local all = rows or Fit.Rows
	local pool, list, random = {}, {}, Random.new(seed * 13 + 5)
	for _, id in if count > 0 then sorted(all.Monsters) else {} do
		if id ~= monster and not Fit.Packs[id] and not held[id] and Fit.size(all.Places[place], all.Monsters[id]) == "Whole" then
			table.insert(pool, id)
		end
	end
	for _ = 1, math.min(count, #pool) do
		table.insert(list, table.remove(pool, random:NextInteger(1, #pool)) :: string)
	end
	return list
end

-- A target has to be able to live there, and somebody has to be able to carry it home.
function Fit.target(place: string, id: string, rows: Rows?): Result
	local all = rows or Fit.Rows
	local here = all.Places[place]
	local arms: Place = { high = math.min(here.high, Fit.Arms), wide = math.min(here.wide, Fit.Arms), has = here.has }
	local form, scale = Fit.size(arms, all.Targets[id])
	if form then
		return { id = id, form = form, scale = scale }
	end
	for _, other in sorted(all.Targets) do
		local instead, size = Fit.size(arms, all.Targets[other])
		if instead then
			return { id = other, form = "Swap", scale = size }
		end
	end
	error(`no target fits into {place}`)
end

-- May this problem join the ones that are already on the contract?
function Fit.problem(place: string, id: string, others: { string }, rows: Rows?): boolean
	local all = rows or Fit.Rows
	local row = all.Problems[id]
	if row.needs and not all.Places[place].has[row.needs] then
		return false
	end
	for _, other in others do
		if other == id or table.find(row.clash or {}, other) or table.find(all.Problems[other].clash or {}, id) then
			return false
		end
	end
	return true
end

return Fit
