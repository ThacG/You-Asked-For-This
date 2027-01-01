--!strict
-- How big the monster of a contract is. Every contract rolls it from its seed: from half a person up to something that looks down on the
-- kaiju. Small ones are quick and weak. Big ones are slow, loud and strong, and break more. Huge ones and giants do not fit through a
-- door, so they walk like the kaiju, see Giant. Everything stays announced and can be beaten. Pure rules, sizes in studs.
local Fit = require(game:GetService("ReplicatedStorage").Run.Fit)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Sizes = {}

export type Size = { id: string, form: string, scale: number, size: string?, build: number? } -- as from Fit. build: how much wider or slimmer it is than usual

Sizes.Order = { "Small", "Usual", "Big", "Huge", "Giant" }
Sizes.Range = { Small = { 0.6, 0.8 }, Big = { 1.25, 1.6 }, Huge = { 3, 5 }, Giant = { 6, 10 } } :: { [string]: { number } }
Sizes.Kaiju = { Small = { 0.8, 0.9 }, Big = { 1.1, 1.25 }, Huge = { 1.25, 1.45 }, Giant = { 1.45, 1.75 } } :: { [string]: { number } } -- it is one already
Sizes.Tallest = 96 -- nothing is higher than this
Sizes.Walkers = { -- they have two legs to stomp with. Everybody else is Big at most.
	Dinosaur = true, Zombie = true, Clown = true, Skeleton = true, Vampire = true, Alien = true, Werewolf = true, Mummy = true, Witch = true, Pirate = true,
	Ninja = true, Bear = true, Gorilla = true, Wizard = true, Devil = true, Yeti = true, Kaiju = true,
} :: { [string]: boolean }
Sizes.Swimmers = { -- deep water does not stop them, see the swimming pool. Everybody else goes round it.
	Shark = true, Crocodile = true, Octopus = true, Frog = true, GiantCrab = true, Goose = true, Snake = true, Slime = true, Rat = true,
} :: { [string]: boolean }
Sizes.Words = require(game:GetService("ReplicatedStorage").Run.Blanks).Sizes

-- Out of 100, before what does not fit is taken out.
function Sizes.chances(depth: number): { [string]: number }
	local down = math.max(depth - 1, 0)
	local usual, small, huge, giant = math.max(24, 52 - 5 * down), math.max(10, 18 - down), math.min(22, 8 + 3 * down), math.min(14, 2 + 2 * down)
	return { Small = small, Usual = usual, Huge = huge, Giant = giant, Big = 100 - usual - small - huge - giant }
end

-- The biggest scale at which it still gets through every opening here.
function Sizes.most(place: string, id: string): number
	local here, body = Fit.Rows.Places[place], Fit.Rows.Monsters[id]
	return math.min(here.high / body.high, here.wide / body.wide)
end

-- Did they ask for a size? "giant zombie" is a zombie, and a giant one.
function Sizes.word(raw: any): string?
	if type(raw) == "string" then
		for word in string.gmatch(string.lower(string.sub(raw, 1, 60)), "%a+") do
			if Sizes.Words[word] then
				return Sizes.Words[word]
			end
		end
	end
	return nil
end

-- What this monster can be here. Biggest first where it matters, so a wish that does not fit becomes the next smaller one.
function Sizes.fits(place: string, id: string, size: string): boolean
	if id == "Kaiju" or Huge.List[id] or size == "Usual" or size == "Small" then
		return true
	elseif size == "Big" then
		return Sizes.most(place, id) >= Sizes.Range.Big[1]
	end
	return Sizes.Walkers[id] == true and Fit.Rows.Places[place].has.Roof == true and Fit.Rows.Monsters[id].high * Sizes.Range[size][1] <= Sizes.Tallest
end

function Sizes.make(base: Size, place: string, size: string, random: Random): Size
	local build = 1 + random:NextNumber(-0.12, 0.16)
	local share = random:NextNumber()
	while not Sizes.fits(place, base.id, size) do
		size = if size == "Giant" then "Huge" elseif size == "Huge" then "Big" else "Usual"
	end
	if size == "Usual" then
		return { id = base.id, form = base.form, scale = base.scale, size = size, build = build }
	end
	local range = (if base.id == "Kaiju" then Sizes.Kaiju elseif Huge.List[base.id] then Huge.Scale else Sizes.Range)[size]
	local from, to = range[1], range[2]
	local form = base.form
	if base.id == "Kaiju" or Huge.List[base.id] then
		form = "Outside"
	elseif size == "Big" then
		to = math.min(to, Sizes.most(place, base.id))
	elseif size == "Small" then
		to = math.min(to, base.scale)
	else
		to, form = math.min(to, Sizes.Tallest / Fit.Rows.Monsters[base.id].high), "Outside"
	end
	return { id = base.id, form = form, scale = math.floor((from + (to - from) * share) * 100) / 100, size = size, build = build }
end

-- wish: what they wrote. Uses dice of its own, so nothing else about the contract changes.
function Sizes.roll(base: Size, place: string, depth: number, seed: number, wish: string?): Size
	local random = Random.new(seed * 17 + depth * 7 + 5)
	local pick = random:NextNumber()
	local size = wish or "Usual"
	if not wish then
		local chances, here = Sizes.chances(depth), Fit.Rows.Places[place]
		if Sizes.most(place, base.id) >= 1.6 then -- more room, more big ones
			chances.Big *= 1.2
		end
		if here.has.Sky then
			chances.Huge *= 1.3
			chances.Giant *= 1.3
		end
		local sum = 0
		for _, name in Sizes.Order do
			chances[name] = if Sizes.fits(place, base.id, name) then chances[name] else 0
			sum += chances[name]
		end
		pick *= sum
		for _, name in Sizes.Order do
			pick -= chances[name]
			if pick < 0 then
				size = name
				break
			end
		end
	end
	return Sizes.make(base, place, size, random)
end

function Sizes.name(scale: number): string
	return if scale < 0.85 then "Small" elseif scale < 1.2 then "Usual" elseif scale < 2 then "Big" elseif scale < 5.5 then "Huge" else "Giant"
end

-- The numbers of a hunter for its size. Only for those that walk in here, so up to Big. Never changes the shared row.
function Sizes.row(row: any, scale: number): any
	if math.abs(scale - 1) < 0.1 then
		return row
	end
	local new, attack = table.clone(row), table.clone(row.attack)
	new.attack = attack
	new.body = math.clamp(row.body * scale, row.body, math.max(row.body, 5.5)) -- a small one still stays out of the staff rooms
	new.roam = row.roam * scale ^ -0.2
	new.run = math.min(row.run * scale ^ -0.2, math.max(row.run, 20.5)) -- nobody outruns 21
	new.sight, new.crouched = row.sight * scale ^ 0.25, row.crouched * scale ^ 0.25
	new.notice = row.notice * scale ^ 0.3
	attack.reach = row.attack.reach * scale ^ 0.5
	attack.jaw = row.attack.jaw * scale ^ (if row.attack.reach > 20 then 0.25 else 0.5) -- what flies or comes from afar leaves the same way out
	attack.warn = math.max(row.attack.warn * scale ^ 0.4, math.min(row.attack.warn, 0.42))
	attack.rest = row.attack.rest * scale ^ 0.3
	return new
end

-- How much of its usual damage a hit does.
function Sizes.hurt(scale: number): number
	return if math.abs(scale - 1) < 0.1 then 1 else math.clamp(scale ^ 0.6, 0.7, 1.35)
end

-- What it can break, see Smash.Force. usual: from Fit.
function Sizes.power(usual: number, size: string?): number
	return if size == "Small" then math.min(1, usual) elseif size == "Big" then (if usual == 0 then 1 else 3) elseif size == "Huge" or size == "Giant" then 4 else usual
end

-- Small ones come in greater numbers, big ones have room for fewer.
function Sizes.count(count: number, size: string?): number
	return if count <= 1 then count elseif size == "Small" then math.min(8, math.ceil(count * 1.3)) elseif size == "Big" then math.max(1, math.floor(count * 0.6 + 0.5)) else count
end

return Sizes
