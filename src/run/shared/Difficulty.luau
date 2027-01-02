--!strict
-- How hard every word of a contract is, from 1 to 10, and what that does to the pay. A rule of the game: nothing goes in without its
-- number here, and the suite "difficulty" fails when one is missing. Only the server works out the pay, clients just print it.
--   1 to 3 easy, 4 to 6 fair, 7 to 8 hard, 9 to 10 brutal. Judge it for one person with nothing bought.
local Meets = require(script.Parent.Meets)
local Difficulty = {}

export type Blank = "Target" | "Place" | "Monster" | "Twist" | "Task"

Difficulty.List = {
	-- How far one has to walk, how well one sees and what the place itself does.
	Place = {
		Beach = 2,
		Supermarket = 3, School = 3, Candyland = 3,
		Forest = 4, Museum = 4, Circus = 4, Farm = 4, Hospital = 4,
		Hotel = 5, Desert = 5, City = 5, Castle = 5, Prison = 5, Station = 5, Airport = 5, Pool = 5,
		Mansion = 6, Graveyard = 6, Backrooms = 6,
		Cavern = 7, Arctic = 7, Moon = 7,
		Underwater = 8, Volcano = 9,
		Jungle = 6,
		Zoo = 4,
		Cruise = 6,
		ThemePark = 5,
	},
	-- How hard it is to get away from, and what being caught costs. In its usual size.
	Monster = {
		Loafer = 1,
		Goose = 2, Gnome = 2, Santa = 2, Noob = 2,
		Zombie = 3, Slime = 3, Teacher = 3, Gingerbread = 3, Rat = 3, Grandma = 3,
		Skeleton = 4, Mummy = 4, Pirate = 4, Scarecrow = 4, Frog = 4, Baby = 4,
		Dinosaur = 5, Ghost = 5, Clown = 5, Spider = 5, Robot = 5, Bear = 5, Bees = 5, Brainrot = 5, Snowman = 5, Tiger = 5, Troll = 5, GiantCrab = 5, Bat = 5,
		Shark = 6, Vampire = 6, Alien = 6, Witch = 6, Gorilla = 6, Snake = 6, Doppelganger = 6, Octopus = 6, Crocodile = 6, Elephant = 6, Nutcracker = 6,
		Statue = 7, Werewolf = 7, Wizard = 7, Yeti = 7, Tornado = 7,
		Ninja = 8, Dragon = 8, Devil = 8,
		HauntedHouse = 8, Colossus = 8, Flytrap = 8, Jellyfish = 8, Centipede = 8, SkyWhale = 8,
		Hydra = 9, WalkingVolcano = 9,
		Sandworm = 9, Cyclops = 9,
		Kaiju = 10,
	},
	Twist = {
		GiantHeads = 1, Birthday = 1,
		Gold = 2, Bubbles = 2, LowGravity = 2,
		Speed = 3, Hiccups = 3, Sneeze = 3, Sticky = 3, Quiz = 3,
		Slippery = 4, Overtime = 4, Wind = 4, Swap = 4, Dance = 4, Friendship = 4, Tiny = 4, Snow = 4, Meeting = 4,
		Echoes = 5, Fog = 5, Sleepy = 5, Tag = 5, Flood = 5, TrafficLight = 5, Loudspeaker = 5,
		Freeze = 6, Earthquake = 6, Lag = 6, Backwards = 6,
		Blackout = 7, Rage = 7, Meteors = 7,
		Double = 8, Invisible = 8,
		Lava = 9,
	},
	-- What has to be done with the thing, see Objectives.
	Task = {
		Photo = 3, Feed = 3, Pinata = 3,
		Catch = 4, Deliver = 4, Wake = 4,
		Collect = 5, Guard = 5, Find = 5, Rainbow = 5,
		Escort = 6, Swap = 6,
		Assemble = 7,
	},
	Target = {
		Cake = 1, Coffee = 1,
		Capybara = 2, Dog = 2, Pig = 2, Umbrella = 2, Teddy = 2,
		Chicken = 3, Cow = 3, Banana = 3, Pumpkin = 3, Fish = 3, Donut = 3, Star = 3, Magnet = 3,
		Cat = 4, Balloon = 4, Duck = 4, Penguin = 4, Burger = 4, IceCream = 4, Taco = 4, Unicorn = 4, Crown = 4, Turtle = 4, RobotDog = 4,
		Rabbit = 5, Monkey = 5, Pizza = 5, Phone = 5, Toilet = 5, Train = 5, Potato = 5, ToyCar = 5, LuckyBlock = 5, Money = 5, Homework = 5, Trophy = 5, TreasureMap = 5,
		Cheese = 6, Diamond = 6, Football = 6,
		Sock = 7, Piano = 7, NestEgg = 7,
	},
} :: { [Blank]: { [string]: number } }

-- How much each of them counts. The thing itself matters less than what one has to do with it.
Difficulty.Weight = { Place = 1, Monster = 1.25, Twist = 1, Task = 1, Target = 0.5 } :: { [Blank]: number }
Difficulty.Size = { Small = -1, Usual = 0, Big = 1, Huge = 2, Giant = 3 } :: { [string]: number } -- what the size of a monster adds
Difficulty.Middle = 4.5 -- a contract like this pays the usual
Difficulty.Double = 2 -- and this much harder pays twice that
Difficulty.Least = 0.6
Difficulty.Extra = 0.015 -- for each point of everything head office adds. The depth pays for most of that already.
Difficulty.Words = { { 3.5, "EASY" }, { 6.5, "FAIR" }, { 8.5, "HARD" }, { 11, "BRUTAL" } }

export type Sum = { of: number, pay: number }

function Difficulty.of(blank: Blank, id: string, size: string?): number
	local row = Difficulty.List[blank][id]
	assert(row, `{blank} {id} has no difficulty`)
	return math.clamp(row + (if size then Difficulty.Size[size] or 0 else 0), 1, 10)
end

function Difficulty.problem(place: string, id: string): number
	local row = Meets.get(id, place)
	return math.clamp(Difficulty.of("Twist", id) + (if row then row.change else 0), 1, 10)
end

function Difficulty.word(of: number): string
	for _, row in Difficulty.Words do
		if of < (row[1] :: number) then
			return row[2] :: string
		end
	end
	return "BRUTAL"
end

-- The whole contract. real: the id behind every blank. extra: how hard everything is that head office added.
function Difficulty.sum(real: { [Blank]: string }, size: string?, extra: { number }?): Sum
	local total, weights = 0, 0
	for blank, weight in Difficulty.Weight do
		total += (if blank == "Twist" then Difficulty.problem(real.Place, real.Twist) else Difficulty.of(blank, real[blank], if blank == "Monster" then size else nil)) * weight
		weights += weight
	end
	local of = math.round(total / weights * 10) / 10
	local pay = math.max(Difficulty.Least, 2 ^ ((of - Difficulty.Middle) / Difficulty.Double))
	for _, one in extra or {} do
		pay *= 1 + one * Difficulty.Extra
	end
	return { of = of, pay = pay }
end

return Difficulty
