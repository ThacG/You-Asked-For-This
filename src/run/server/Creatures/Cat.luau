--!strict
-- The office cat. People bore it, so it lets them come closer than the chicken does, but it hates being stared at. It walks up to
-- whoever turns their back on it. It naps, it pushes small things over, and when it runs it is fast and soon out of breath.
local Brain = require(script.Parent.Brain)
local Prey = require(script.Parent.Prey)

local Cat = {}

type Mind = Brain.Mind
type World = Brain.World

Cat.Body = 2
Cat.Senses = { sight = 62, crouched = 34, view = math.cos(math.rad(125)), close = 3 }
Cat.Walk, Cat.Trot = 6, 11
Cat.Fear = { Sprint = 38, Walk = 21, Sneak = 7.5, Still = 6 }
Cat.Startle = 0.3
Cat.Rub = 4.5 -- how close it comes to somebody who ignores it. Arms reach 8 studs.
Cat.Natures = { -- nap, toys and rub: how much it likes that
	Grumpy = { fear = 1.15, food = 0.8, run = 1, loud = 1.5, hide = 0.6, nap = 1, toys = 1, rub = 0.8 },
	Lazy = { fear = 0.75, food = 1.2, run = 0.92, loud = 0.7, hide = 0.5, nap = 1.9, toys = 0.6, rub = 1 },
	Clingy = { fear = 0.9, food = 1, run = 1, loud = 1.2, hide = 0.4, nap = 0.8, toys = 0.8, rub = 2 },
	Menace = { fear = 1, food = 1, run = 1.05, loud = 1, hide = 0.5, nap = 0.5, toys = 2.2, rub = 1 },
	Posh = { fear = 1.25, food = 0.5, run = 1.02, loud = 0.7, hide = 0.9, nap = 1.2, toys = 0.8, rub = 0.7 },
} :: { [string]: Prey.Nature }
Cat.Order = { "Grumpy", "Lazy", "Clingy", "Menace", "Posh" }
Cat.Says = {
	Calm = { kind = "Meow", loud = 55, least = 6, most = 10 }, Run = { kind = "Yowl", loud = 90, wait = 3 }, Hide = { kind = "Peep", loud = 34, wait = 7 },
	Loaf = { kind = "Purr", loud = 42, least = 5, most = 7 }, Visit = { kind = "Purr", loud = 42, least = 3, most = 5 },
	Tired = { kind = "Pant", loud = 40 }, Startle = { kind = "Hiss", loud = 60 },
}
Cat.calm = { Loaf = 0.55, Visit = 0.7 } -- half asleep, or busy with somebody's legs

function Cat.legs(crew: number): { run: number, stamina: number, rest: number }
	local more = math.clamp(crew, 1, 4) - 1
	return { run = 25 + more * 0.4, stamina = 5 + more * 0.7, rest = 3.6 - more * 0.3 }
end

-- mind.follows: it also comes after people who walk away, like the dog.
-- Staring makes it nervous. A back does not. Somebody who runs is always bad news.
function Cat.nerve(known: Brain.Known): number
	local look = known.look
	return if known.gait == "Sprint" or not look then 1 elseif look > 0.6 then 1.15 elseif look < 0 then 0.35 else 0.8
end

local function ignored(mind: Mind, now: number): Brain.Known?
	local best, near = nil, 50
	for _, known in mind.known do
		local far = Brain.away(mind, known)
		if known.seen and now - known.at < 1 and (known.look or 1) < -0.2 and (known.gait == "Still" or known.gait == "Sneak" or (mind.follows and known.gait == "Walk")) and far < near then
			best, near = known, far
		end
	end
	return best
end

function Cat.wants(mind: Mind, world: World, option: (string, number) -> (), around: Prey.Around)
	local now, nature = world.now, around.nature
	mind.friend = if now >= (mind.rubAt or 0) then ignored(mind, now) else nil
	if mind.friend then
		option("Visit", 60 + 5 * nature.rub)
	end
	mind.napAt = mind.napAt or mind.random:NextNumber(12, 30) / nature.nap
	if mind.mode == "Loaf" and now < mind.until_ then
		option("Loaf", 48) -- people who only stand around are not worth getting up for
	elseif now >= mind.napAt then
		option("Loaf", 42)
	end
	mind.toyAt = mind.toyAt or mind.random:NextNumber(8, 20) / nature.toys
	if mind.mode == "Knock" and mind.toy then
		option("Knock", 48)
	elseif now >= mind.toyAt and mind.mode ~= "Knock" then
		mind.toy = Prey.closest(mind, world.toys or {}, 60, function()
			return true
		end)
		mind.toyAt = if mind.toy then mind.toyAt else now + 8
		if mind.toy then
			option("Knock", 46)
		end
	end
end

Cat.acts = {
	Visit = function(mind: Mind, world: World, changed: boolean)
		local friend, now = mind.friend, world.now
		if changed then
			mind.rubTill = nil
		end
		if Brain.away(mind, friend) <= Cat.Rub + 0.5 then
			Brain.stop(mind)
			mind.face = math.atan2(friend.x - mind.x, friend.z - mind.z)
			mind.rubTill = mind.rubTill or now + 7
			if now >= mind.rubTill then
				mind.rubAt = now + 14 -- enough affection for now
			end
		elseif changed or now >= mind.planAt then
			local gap = Brain.away(mind, friend)
			local short = 1 - Cat.Rub / gap
			Prey.go(mind, world, { x = mind.x + (friend.x - mind.x) * short, z = mind.z + (friend.z - mind.z) * short }, if mind.follows then math.clamp(gap * 1.5, 7, 17) else Cat.Walk + 1) -- a dog keeps up
			mind.planAt = now + (if mind.follows then 0.4 else 1)
		end
	end,
	Loaf = function(mind: Mind, world: World, changed: boolean, around: Prey.Around)
		if changed then
			Brain.stop(mind)
			mind.face = nil
			mind.until_ = world.now + mind.random:NextNumber(9, 15) * math.min(1.3, around.nature.nap)
			mind.napAt = mind.until_ + mind.random:NextNumber(18, 34) / around.nature.nap
		end
	end,
	Knock = function(mind: Mind, world: World, changed: boolean, around: Prey.Around)
		local toy, now = mind.toy, world.now
		if changed then
			mind.pawAt = nil
			Prey.go(mind, world, toy, Cat.Walk + 2)
		elseif Brain.arrived(mind) and not mind.pawAt then -- it looks at it first. That is the best part.
			mind.face = math.atan2(toy.x - mind.x, toy.z - mind.z)
			mind.pawAt = now + 1.4
		elseif mind.pawAt and now >= mind.pawAt then
			if Brain.away(mind, toy) < 16 then
				table.insert(mind.events, { "Knock", toy.index })
			end
			mind.toy, mind.toyAt = nil, now + mind.random:NextNumber(16, 30) / around.nature.toys
		end
	end,
} :: { [string]: any }

function Cat.new(x: number, z: number, seed: number, nature: string?): Mind
	return Prey.new(Cat :: any, x, z, seed, nature)
end

function Cat.think(mind: Mind, world: World)
	Prey.think(Cat :: any, mind, world)
end

function Cat.move(mind: Mind, world: World, dt: number)
	Prey.move(Cat :: any, mind, world, dt)
end

-- What a paw can push over, from the plan of a map. broken: things that are gone already.
function Cat.toys(plan: any, class: { [string]: string }, broken: { [number]: boolean }?): { { index: number, x: number, z: number } }
	local list = {}
	for i, thing in plan.things do
		if class[thing.kind] == "Light" and not (broken and broken[i]) then
			table.insert(list, { index = i, x = thing.x, z = thing.z })
		end
	end
	return list
end

return Cat
