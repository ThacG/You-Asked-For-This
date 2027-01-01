--!strict
-- Everything else that can be caught. Each one is a chicken or a cat with other numbers and one habit of its own, so that catching a
-- phone is a different job from catching a cow. Sounds are called the same for all of them, see PetArt.
local Brain = require(script.Parent.Brain)
local Cat = require(script.Parent.Cat)
local Chicken = require(script.Parent.Chicken)
local Grid = require(script.Parent.Grid)
local Prey = require(script.Parent.Prey)

-- run: studs per second, for one player. stamina, rest: seconds. fear: how much earlier it gets scared. nature: factors for all natures.
-- loud, wait: how far its calls carry and how often they come. fears: distances of its own.
type Pet = { like: any, run: number, stamina: number, rest: number, fear: number, nature: { [string]: any }?, loud: number?, wait: { number }?, yell: number?, fears: { [string]: number }?, walk: number?, startle: number?, follows: boolean?,
	hops: boolean?, rolls: boolean?, cry: number?, floats: boolean?, nerve: ((any) -> number)? } -- hops, rolls: how it runs. cry: how far it is heard in somebody's arms, 100 is normal
-- floats: it hangs in the air.

-- Something round goes where it looks: straight on, as far as it can, until it hits something. Then the world keeps turning for a while.
local function roll(mind: any, world: any, near: { Grid.Danger }, pace: number)
	local best, most = nil, -math.huge
	local first = mind.random:NextNumber(0, 6.28)
	for i = 1, 16 do
		local turn = first + i * math.pi / 8
		local x, z, far = math.sin(turn), math.cos(turn), 0
		while far < 90 and Grid.open(world.floor, mind.x + x * (far + 1), mind.z + z * (far + 1)) do
			far += 1
		end
		local score = math.min(far, 60)
		for _, danger in near do
			local dx, dz = danger.x - mind.x, danger.z - mind.z
			score -= 45 * math.max(0, (dx * x + dz * z) / math.max(1, math.sqrt(dx * dx + dz * dz)))
		end
		if far > 3 and score > most then
			best, most = { x = mind.x + x * (far - 1), z = mind.z + z * (far - 1) }, score
		end
	end
	mind.planAt, mind.fledAt = world.now + 60, world.now -- no steering
	Brain.follow(mind, if best then { best } else nil, pace)
	mind.rolling = true
end

local function make(pet: Pet): any
	local base = pet.like
	local kind = table.clone(base)
	kind.Walk, kind.Trot, kind.Startle = pet.walk or base.Walk, (pet.walk or base.Walk) * 1.7, pet.startle or base.Startle
	kind.Fear, kind.Natures = {}, {}
	for gait, far in pet.fears or base.Fear do
		kind.Fear[gait] = far * pet.fear
	end
	for name, nature in base.Natures do
		local own = table.clone(nature)
		for key, factor in pet.nature or {} do
			own[key] = if type(factor) == "number" then (own[key] or 1) * factor else factor
		end
		own.hide = math.min(own.hide, 1)
		kind.Natures[name] = own
	end
	local wait, loud, yell = pet.wait or { 5, 9 }, pet.loud or 55, pet.yell or 90
	kind.Says = {
		Calm = { kind = "Talk", loud = loud, least = wait[1], most = wait[2] }, Run = { kind = "Yell", loud = yell, wait = 2.8 }, Hide = { kind = "Peep", loud = 34, wait = 6 },
		Tired = { kind = "Pant", loud = 40 }, Startle = { kind = "Gasp", loud = 60 },
	}
	function kind.legs(crew: number): { run: number, stamina: number, rest: number }
		local more = math.clamp(crew, 1, 4) - 1
		return { run = pet.run + more * 0.4, stamina = pet.stamina * (1 + more * 0.12), rest = pet.rest - more * 0.3 }
	end
	function kind.new(x: number, z: number, seed: number, nature: string?): any
		local mind = Prey.new(kind, x, z, seed, nature)
		mind.follows = pet.follows
		return mind
	end
	kind.nerve = pet.nerve or base.nerve
	kind.hops, kind.rolls, kind.cry = pet.hops, if pet.rolls then roll else nil, pet.cry
	function kind.think(mind: any, world: any)
		if mind.rolling and Brain.arrived(mind) then
			mind.rolling = false
			if mind.mode == "Run" then
				mind.until_ = world.now + 2.2
				Brain.become(mind, world.now, "Tired")
				Brain.say(mind, "Bonk", 60, world)
			end
		end
		Prey.think(kind, mind, world)
	end
	function kind.move(mind: any, world: any, dt: number)
		Prey.move(kind, mind, world, dt)
		if pet.floats then
			mind.high = 1.4 + math.sin(world.now * 1.7) * 0.5
		end
	end
	return kind
end

return {
	-- Animals
	Dog = make({ like = Cat, run = 24, stamina = 7, rest = 3, fear = 0.85, follows = true, loud = 85, wait = { 4, 7 }, yell = 110, nature = { nap = 0.5, toys = 0.5, rub = 1.6 } }), -- follows whoever walks away from it
	Pig = make({ like = Chicken, run = 20, stamina = 9, rest = 3.4, fear = 0.85, loud = 70, yell = 120, nature = { food = 1.7, hide = 0.5 } }), -- food first
	Cow = make({ like = Cat, run = 18, stamina = 11, rest = 3.4, fear = 0.72, walk = 5, loud = 115, wait = { 8, 13 }, yell = 120, startle = 0.5, nature = { nap = 1.3, toys = 0.3 } }), -- slow, hard to scare, and everybody hears it
	Rabbit = make({ like = Chicken, run = 29, stamina = 2.6, rest = 2.4, fear = 1.05, loud = 40, yell = 60, startle = 0.15, nature = { hide = 1.5 }, hops = true }), -- short sprints
	Monkey = make({ like = Cat, run = 24.5, stamina = 5.5, rest = 3.2, fear = 0.95, loud = 70, yell = 110, nature = { toys = 3, nap = 0.35, rub = 0.8 } }), -- leaves a mess
	Capybara = make({ like = Cat, run = 20, stamina = 5, rest = 3.5, fear = 1, fears = { Sprint = 34, Walk = 8, Sneak = 5, Still = 4 }, walk = 4, loud = 40, wait = { 9, 14 }, yell = 60, startle = 0.6, nature = { nap = 1.8, toys = 0.2, rub = 1.5 }, cry = 0 }), -- only running bothers it
	Duck = make({ like = Chicken, run = 22, stamina = 7, rest = 3, fear = 0.95, loud = 75, wait = { 4, 7 }, yell = 110 }),
	Penguin = make({ like = Chicken, run = 18.5, stamina = 14, rest = 3.6, fear = 0.9, walk = 4.5, loud = 65, yell = 100, nature = { hide = 0.6 } }), -- slow, and it does not give up
	-- Lunch
	Pizza = make({ like = Chicken, run = 22, stamina = 7, rest = 3, fear = 1 }),
	Burger = make({ like = Chicken, run = 20, stamina = 7, rest = 3.6, fear = 0.8, loud = 65, nature = { hide = 0.6 } }),
	Donut = make({ like = Chicken, run = 29, stamina = 9, rest = 3, fear = 1, nature = { dash = true }, rolls = true }), -- all over the place
	Banana = make({ like = Chicken, run = 23.5, stamina = 6, rest = 3, fear = 1.05, nature = { hide = 1.2 } }),
	Taco = make({ like = Chicken, run = 23, stamina = 5.5, rest = 3, fear = 1.1, loud = 60 }),
	Cake = make({ like = Chicken, run = 19.5, stamina = 6, rest = 3.5, fear = 0.75, walk = 5, nature = { visit = true } }), -- would like to be noticed
	IceCream = make({ like = Chicken, run = 22.5, stamina = 4.5, rest = 3.8, fear = 1 }), -- melts when it runs
	Cheese = make({ like = Chicken, run = 21.5, stamina = 6.5, rest = 3, fear = 1, loud = 45, nature = { hide = 1.3 } }),
	Coffee = make({ like = Chicken, run = 27, stamina = 4, rest = 3.2, fear = 1.1, walk = 9, startle = 0.12, wait = { 3, 5 }, nature = { dash = true, hide = 0.5 } }), -- cannot sit still
	Fish = make({ like = Chicken, run = 22, stamina = 3.4, rest = 4, fear = 1.05, loud = 45 }), -- short of water
	-- Office supplies
	Phone = make({ like = Chicken, run = 23, stamina = 7, rest = 3, fear = 1.1, loud = 130, wait = { 7, 12 }, yell = 120, nature = { hide = 1.3 }, cry = 150 }), -- rings, and whatever hunts you hears it
	Toilet = make({ like = Chicken, run = 17.5, stamina = 10, rest = 3.6, fear = 0.8, walk = 4.5, loud = 105, wait = { 8, 13 }, yell = 125, startle = 0.5, nature = { hide = 0.4 } }),
	Money = make({ like = Chicken, run = 24.5, stamina = 6, rest = 3, fear = 1.2, loud = 60, nature = { hide = 1.2 } }), -- never stays with anyone
	Diamond = make({ like = Chicken, run = 23, stamina = 5.5, rest = 3, fear = 1.3, loud = 38, yell = 60, nature = { hide = 1.6 } }), -- quiet and shy, but it glows
	Sock = make({ like = Chicken, run = 23, stamina = 5, rest = 3, fear = 1.05, loud = 32, wait = { 7, 11 }, yell = 55, nature = { hide = 1.7 }, cry = 45 }), -- hides, as socks do
	Homework = make({ like = Chicken, run = 21, stamina = 6, rest = 3.4, fear = 0.7, nature = { visit = true, hide = 0.4 } }), -- it finds you
	-- Toys
	Balloon = make({ like = Chicken, run = 13, stamina = 12, rest = 3.8, fear = 0.75, walk = 3.5, loud = 40, wait = { 7, 11 }, yell = 55, startle = 0.6, nature = { hide = 0.4 }, floats = true }), -- drifts, and is slow to get away
	Football = make({ like = Chicken, run = 20, stamina = 7, rest = 3, fear = 1 }), -- in a contract it never runs: ContractService holds it, and it only rolls
	Magnet = make({ like = Chicken, run = 19, stamina = 8, rest = 3.2, fear = 0.9, loud = 60, nature = { hide = 0.8 } }),
	Pumpkin = make({ like = Chicken, run = 19, stamina = 6, rest = 3.6, fear = 0.8, loud = 45, nature = { hide = 0.8 } }),
	Piano = make({ like = Chicken, run = 17, stamina = 6, rest = 4, fear = 0.8, walk = 4.5, loud = 120, nature = { hide = 0.4 } }),
	Potato = make({ like = Chicken, run = 21, stamina = 6, rest = 3, fear = 1 }),
	NestEgg = make({ like = Chicken, run = 13, stamina = 4, rest = 4, fear = 0.6, walk = 3, loud = 30, nature = { hide = 1.4 } }),
	Unicorn = make({ like = Cat, run = 25, stamina = 9, rest = 3, fear = 1.1, walk = 5, loud = 50, nature = { nap = 0.3, toys = 0.3 }, nerve = function(known: any): number
		return if known.holds or known.gait == "Sprint" then 1.8 else 0.2 -- it trusts empty hands
	end }),
	Trophy = make({ like = Chicken, run = 18, stamina = 5, rest = 4, fear = 0.5, walk = 4, loud = 60 }), -- never runs: see TaleService
	Turtle = make({ like = Chicken, run = 15, stamina = 5, rest = 4, fear = 0.8, walk = 3, loud = 40, nature = { hide = 0 } }), -- a short panic, see TaleService for the way home
	TreasureMap = make({ like = Chicken, run = 18, stamina = 5, rest = 4, fear = 0.5, walk = 4, loud = 40 }),
	RobotDog = make({ like = Chicken, run = 27, stamina = 9, rest = 9, fear = 1.1, loud = 70, yell = 100, nature = { hide = 0, dash = true } }), -- until its battery is flat
	LuckyBlock = make({ like = Chicken, run = 17, stamina = 5, rest = 4, fear = 0.8, walk = 4, loud = 60 }),
	Umbrella = make({ like = Chicken, run = 18, stamina = 9, rest = 3.2, fear = 0.85, loud = 45, floats = true }),
	Star = make({ like = Chicken, run = 20, stamina = 5, rest = 3, fear = 1 }), -- in a contract it never flees: it falls and glows
	Crown = make({ like = Cat, run = 22, stamina = 7, rest = 3.2, fear = 1.1, loud = 70 }),
	Teddy = make({ like = Chicken, run = 14, stamina = 5, rest = 4, fear = 0.7, walk = 3.5, loud = 50, nature = { hide = 1.3, visit = true } }),
	ToyCar = make({ like = Chicken, run = 26, stamina = 8, rest = 3, fear = 1 }), -- in a contract it never flees: it drives its lap
	Train = make({ like = Chicken, run = 16, stamina = 6, rest = 3, fear = 1 }), -- in a contract it never flees: ContractService drives it after whoever whistled
} :: { [string]: any }
