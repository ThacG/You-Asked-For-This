--!strict
-- The chicken: what it is like and what it does. It wants food and peace, and it cannot run for long.
local Brain = require(script.Parent.Brain)
local Prey = require(script.Parent.Prey)

local Chicken = {}

type Mind = Brain.Mind
type World = Brain.World

Chicken.Body = 2
Chicken.Senses = { sight = 62, crouched = 34, view = math.cos(math.rad(125)), close = 3 } -- it cannot see behind itself
Chicken.Walk, Chicken.Trot = 6, 10
Chicken.Fear = { Sprint = 44, Walk = 27, Sneak = 8, Still = 9 } -- how close someone may come, in studs
Chicken.Startle = 0.25 -- it jumps before it runs
Chicken.Natures = {
	Timid = { fear = 1.35, food = 0.8, run = 1.04, loud = 0.8, hide = 0.95 },
	Greedy = { fear = 0.9, food = 1.7, run = 1, loud = 1, hide = 0.6 },
	Chaotic = { fear = 1, food = 1, run = 1.05, loud = 1.5, dash = true, hide = 0.35 },
	Curious = { fear = 0.75, food = 1, run = 1, loud = 1, visit = true, hide = 0.6 },
	Lazy = { fear = 0.6, food = 1.2, run = 0.92, loud = 0.7, hide = 0.8 },
} :: { [string]: Prey.Nature }
Chicken.Order = { "Timid", "Greedy", "Chaotic", "Curious", "Lazy" }
Chicken.Says = {
	Calm = { kind = "Cluck", loud = 55, least = 5, most = 9 }, Run = { kind = "Squawk", loud = 90, wait = 2.6 }, Hide = { kind = "Peep", loud = 34, wait = 6 },
	Tired = { kind = "Pant", loud = 40 }, Startle = { kind = "Startle", loud = 60 },
}

-- A crew of one gets a slower chicken that tires sooner.
function Chicken.legs(crew: number): { run: number, stamina: number, rest: number }
	local more = math.clamp(crew, 1, 4) - 1
	return { run = 22 + more * 0.4, stamina = 8 + more, rest = 3 - more * 0.3 }
end

function Chicken.new(x: number, z: number, seed: number, nature: string?): Mind
	return Prey.new(Chicken :: any, x, z, seed, nature)
end

function Chicken.think(mind: Mind, world: World)
	Prey.think(Chicken :: any, mind, world)
end

function Chicken.move(mind: Mind, world: World, dt: number)
	Prey.move(Chicken :: any, mind, world, dt)
end

return Chicken
