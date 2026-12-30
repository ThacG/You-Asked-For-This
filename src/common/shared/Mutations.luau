--!strict
-- What can be odd about an item. Every mutation has its own roll, so two of them meet as often as their chances multiplied: 5% and 10% give
-- 0.5%. That goes for the sizes too, so a tiny huge mug exists and is worth the trouble. Pure rules, shared by runs and the lobby.
-- How one looks is in src/common/client/MutationLook.luau, docs/plans/ITEMS.md explains the numbers.
local Items = require(script.Parent.Items)

local Mutations = {}
local hex = Color3.fromHex

-- chance: out of 1. times: what it does to the value. size: what it does to the size. skin: it replaces the whole surface, and only the
-- rarest skin shows. tag: something out there makes it more likely, see Causes. joke: one line for the catalogue.
export type Mutation = { id: string, name: string, rarity: string, chance: number, times: number, color: Color3, size: number?, skin: boolean?, tag: string?, joke: string }

-- The order is the order in names, and the order of the rolls. New ones go to the end of their rarity.
Mutations.List = {
	{ id = "Tiny", name = "Tiny", rarity = "Common", chance = 0.03, times = 1.3, color = hex("A9C7D9"), size = 0.6, joke = "Travel size. It has never travelled." },
	{ id = "Big", name = "Big", rarity = "Common", chance = 0.04, times = 1.4, color = hex("D9B38C"), size = 1.3, joke = "Same item, more of it." },
	{ id = "Huge", name = "Huge", rarity = "Rare", chance = 0.008, times = 2.2, color = hex("F08A4B"), size = 1.65, joke = "Purchasing confused inches with feet." },
	{ id = "Colossal", name = "Colossal", rarity = "Legendary", chance = 0.001, times = 5, color = hex("FF6A3D"), size = 2.2, joke = "Has its own postcode." },

	{ id = "Wet", name = "Wet", rarity = "Common", chance = 0.025, times = 1.2, color = hex("5AA9E6"), tag = "Water", joke = "Do not ask what it is wet with. It is water." },
	{ id = "Rusty", name = "Rusty", rarity = "Common", chance = 0.025, times = 1.2, color = hex("C2703D"), skin = true, joke = "Vintage, says the catalogue." },

	{ id = "Golden", name = "Golden", rarity = "Uncommon", chance = 0.012, times = 2, color = hex("FFC93A"), skin = true, joke = "Paid for with somebody's bonus." },
	{ id = "Paper", name = "Paper", rarity = "Uncommon", chance = 0.012, times = 1.5, color = hex("F2EDE0"), skin = true, joke = "Printed on both sides to save paper." },
	{ id = "Bubbly", name = "Bubbly", rarity = "Uncommon", chance = 0.012, times = 1.5, color = hex("9BE3F5"), joke = "Very positive. HR is looking into it." },
	{ id = "Frozen", name = "Frozen", rarity = "Uncommon", chance = 0.01, times = 1.7, color = hex("9ADCF7"), skin = true, tag = "Cold", joke = "Like the pay rise." },
	{ id = "Overdue", name = "Overdue", rarity = "Uncommon", chance = 0.012, times = 1.6, color = hex("E0574C"), joke = "Final reminder number eleven." },
	{ id = "Cuddly", name = "Cuddly", rarity = "Uncommon", chance = 0.01, times = 1.6, color = hex("F0A8C0"), skin = true, joke = "Stuffed with old job applications." },

	{ id = "Chrome", name = "Chrome", rarity = "Rare", chance = 0.006, times = 2.5, color = hex("C8D4DE"), skin = true, joke = "You can see yourself working late in it." },
	{ id = "Chocolate", name = "Chocolate", rarity = "Rare", chance = 0.006, times = 2.3, color = hex("A5673F"), skin = true, joke = "Edible, according to the intern." },
	{ id = "Slimy", name = "Slimy", rarity = "Rare", chance = 0.006, times = 2.2, color = hex("86D94A"), skin = true, tag = "Slime", joke = "It left a mark on the shelf, and on us." },
	{ id = "Toasted", name = "Toasted", rarity = "Rare", chance = 0.006, times = 2.1, color = hex("D98A4E"), tag = "Fire", joke = "Well done. That is not a compliment." },
	{ id = "Neon", name = "Neon", rarity = "Rare", chance = 0.005, times = 2.6, color = hex("FF5FD2"), skin = true, joke = "Open all night." },
	{ id = "Weightless", name = "Weightless", rarity = "Rare", chance = 0.005, times = 2.4, color = hex("B6B4FF"), tag = "Space", joke = "Upside down, and proud of it." },
	{ id = "Marble", name = "Marble", rarity = "Rare", chance = 0.005, times = 2.3, color = hex("DAD6CC"), skin = true, joke = "Carved by a colleague with too much time." },

	{ id = "Electric", name = "Electric", rarity = "Epic", chance = 0.0025, times = 3.5, color = hex("FFE75A"), tag = "Power", joke = "Charged to the company account." },
	{ id = "Glass", name = "Glass", rarity = "Epic", chance = 0.0025, times = 3.5, color = hex("BDE9F2"), skin = true, joke = "Complete transparency, for once." },
	{ id = "Ghostly", name = "Ghostly", rarity = "Epic", chance = 0.0025, times = 3.6, color = hex("B9D6E8"), skin = true, tag = "Spooky", joke = "Left the company in 1987. Still comes in." },
	{ id = "Radioactive", name = "Radioactive", rarity = "Epic", chance = 0.002, times = 4, color = hex("A6F03C"), skin = true, joke = "Saves on lamps." },
	{ id = "Confetti", name = "Confetti", rarity = "Epic", chance = 0.002, times = 3.6, color = hex("FF8FA8"), tag = "Party", joke = "Celebrates everything, also Mondays." },
	{ id = "Shadow", name = "Shadow", rarity = "Epic", chance = 0.002, times = 4, color = hex("8D86A8"), skin = true, tag = "Dark", joke = "Works the night shift." },

	{ id = "Employee", name = "Employee of the Month", rarity = "Legendary", chance = 0.001, times = 6, color = hex("F5B83D"), joke = "It beat the whole department." },
	{ id = "Lava", name = "Lava", rarity = "Legendary", chance = 0.0008, times = 6.5, color = hex("FF7A2E"), skin = true, tag = "Fire", joke = "Handle with somebody else's care." },
	{ id = "Disco", name = "Disco", rarity = "Legendary", chance = 0.0008, times = 6, color = hex("E59CFF"), skin = true, tag = "Party", joke = "The office party never found an end." },
	{ id = "Diamond", name = "Diamond", rarity = "Legendary", chance = 0.001, times = 7, color = hex("A8F0FF"), skin = true, joke = "Cut from the budget." },

	{ id = "Galaxy", name = "Galaxy", rarity = "Mythic", chance = 0.0003, times = 14, color = hex("9A7BFF"), skin = true, tag = "Space", joke = "Contains everything, also the missing invoice." },
	{ id = "Rainbow", name = "Rainbow", rarity = "Mythic", chance = 0.0002, times = 18, color = hex("FF6FB0"), skin = true, joke = "Every colour the printer is out of." },
	{ id = "Boss", name = "Boss's Own", rarity = "Mythic", chance = 0.00015, times = 22, color = hex("D9A2FF"), joke = "You never saw it. Neither did the boss." },
} :: { Mutation }

Mutations.Boost = 5 -- how much more likely something becomes when its tag is about
Mutations.Most = 0.35 -- no chance ever rises above this
Mutations.Deeper = { step = 0.05, most = 1.5 } -- every chance grows by this share for each depth after the first
Mutations.Full = 3 -- this many count in full, the strongest first. Every further one counts its square root.
Mutations.Cap = 60 -- and together they never multiply the value by more
Mutations.Sizes = { least = 0.55, most = 2.4, longest = 4.2 } -- all size changes together, and the longest side in studs, so that nothing sticks through a wall
Mutations.Shout = 4 -- from this rank on (Epic) a mutation is news for the whole crew

-- What makes a tag likely: the place, the monster, the target and the problems of a contract, by their ids.
Mutations.Causes = {
	Water = { "Beach", "Flood", "Shark", "Slippery" },
	Cold = { "Yeti", "Freeze", "Penguin", "IceCream" },
	Fire = { "Dragon", "Lava", "Meteors", "Devil" },
	Slime = { "Slime", "Snake" },
	Spooky = { "Ghost", "Graveyard", "Mansion", "Witch" },
	Space = { "Station", "LowGravity", "Alien" },
	Power = { "Robot", "City", "Phone" },
	Party = { "Circus", "Clown", "Cake" },
	Dark = { "Blackout", "Vampire", "Ninja", "Backrooms" },
} :: { [string]: { string } }

Mutations.Rows = {} :: { [string]: Mutation }
local place: { [string]: number } = {}
local rankOf: { [string]: number } = {}
for _, rarity in Items.Rarities do
	rankOf[rarity.id] = rarity.rank
end
for i, row in Mutations.List do
	Mutations.Rows[row.id], place[row.id] = row, i
end

function Mutations.rank(id: string): number
	local row = Mutations.Rows[id]
	return if row then rankOf[row.rarity] else 0
end

function Mutations.tags(words: { string }): { [string]: boolean }
	local about: { [string]: boolean } = {}
	for tag, causes in Mutations.Causes do
		for _, word in words do
			if table.find(causes, word) then
				about[tag] = true
			end
		end
	end
	return about
end

function Mutations.chance(id: string, tags: { [string]: boolean }?, depth: number?): number
	local row = Mutations.Rows[id]
	local deeper = math.min(Mutations.Deeper.most, 1 + Mutations.Deeper.step * ((depth or 1) - 1))
	return math.min(Mutations.Most, row.chance * deeper * (if row.tag and tags and tags[row.tag] then Mutations.Boost else 1))
end

-- One roll for each, always all of them, so no result has anything to do with another one.
function Mutations.roll(random: any, tags: { [string]: boolean }?, depth: number?): { string }
	local list = {}
	for _, row in Mutations.List do
		if random:NextNumber() < Mutations.chance(row.id, tags, depth) then
			table.insert(list, row.id)
		end
	end
	return list
end

-- The chance that something has at least one of them.
function Mutations.any(tags: { [string]: boolean }?, depth: number?): number
	local none = 1
	for _, row in Mutations.List do
		none *= 1 - Mutations.chance(row.id, tags, depth)
	end
	return 1 - none
end

-- Whatever a save, an attribute or an older version of the game says: known ones only, each once, in the right order.
function Mutations.clean(list: any): { string }
	local out = {}
	if type(list) == "string" then
		list = string.split(list, ",")
	end
	if type(list) == "table" then
		for _, one in list do
			local id = if type(one) == "string" then string.match(one, "^%s*(.-)%s*$") else nil
			if id and Mutations.Rows[id] and not table.find(out, id) then
				table.insert(out, id)
			end
		end
	end
	table.sort(out, function(a, b)
		return place[a] < place[b]
	end)
	return out
end

-- How many times its price something is worth.
function Mutations.factor(list: { string }?): number
	local all = {}
	for _, id in list or {} do
		table.insert(all, Mutations.Rows[id].times)
	end
	table.sort(all, function(a, b)
		return a > b
	end)
	local factor = 1
	for i, times in all do
		factor *= if i <= Mutations.Full then times else math.sqrt(times)
	end
	return math.min(factor, Mutations.Cap)
end

function Mutations.value(value: number, list: { string }?): number
	return if list and #list > 0 then math.max(1, math.floor(value * Mutations.factor(list) + 0.5)) else value
end

-- How many times its size. longest: its longest side in studs, which keeps large things from growing into the walls.
function Mutations.scale(list: { string }?, longest: number?): number
	local scale = 1
	for _, id in list or {} do
		scale *= Mutations.Rows[id].size or 1
	end
	scale = math.clamp(scale, Mutations.Sizes.least, Mutations.Sizes.most)
	return if scale > 1 and longest then math.max(1, math.min(scale, Mutations.Sizes.longest / longest)) else scale
end

-- Without what makes it larger, for a spot that is too narrow.
function Mutations.slim(list: { string }): { string }
	local out = {}
	for _, id in list do
		if (Mutations.Rows[id].size or 1) <= 1 then
			table.insert(out, id)
		end
	end
	return out
end

-- The one whose surface shows: the rarest, then the one that is worth more.
function Mutations.skin(list: { string }?): string?
	local best: Mutation? = nil
	for _, id in list or {} do
		local row = Mutations.Rows[id]
		if row.skin and (not best or rankOf[row.rarity] > rankOf[(best :: Mutation).rarity] or (row.rarity == (best :: Mutation).rarity and row.times > (best :: Mutation).times)) then
			best = row
		end
	end
	return if best then (best :: Mutation).id else nil
end

-- Is this worth telling everybody?
function Mutations.news(kind: string, list: { string }?): boolean
	local rank = Items.rank(kind)
	local news = rank >= Items.Finds.shout and not string.find(kind, "^Trophy")
	for _, id in list or {} do
		news = news or Mutations.rank(id) >= Mutations.Shout
	end
	return news
end

-- The ones a name has room for, the rarest win, and how many are left out.
local SHOWN = 3
local function shown(list: { string }): ({ string }, number)
	if #list <= SHOWN then
		return list, 0
	end
	local best = table.clone(list)
	table.sort(best, function(a, b)
		local x, y = Mutations.Rows[a], Mutations.Rows[b]
		return if x.times ~= y.times then x.times > y.times else place[a] < place[b]
	end)
	return Mutations.clean(table.move(best, 1, SHOWN, 1, {})), #list - SHOWN
end

-- "HUGE GOLDEN Company mug"
function Mutations.title(name: string, list: { string }?): string
	local some, rest = shown(list or {})
	local words = {}
	for _, id in some do
		table.insert(words, string.upper(Mutations.Rows[id].name))
	end
	if rest > 0 then
		table.insert(words, `+{rest}`)
	end
	table.insert(words, name)
	return table.concat(words, " ")
end

local function escape(words: string): string
	return (string.gsub(words, "[&<>]", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" }))
end

local function paint(words: string, color: Color3): string
	return `<font color="#{color:ToHex()}">{escape(words)}</font>`
end

local BOW = { hex("FF6B6B"), hex("FFB14A"), hex("FFE35A"), hex("7BE07A"), hex("6CB8FF"), hex("C48CFF") }

-- The same in colours, for labels with RichText. The name has the colour of its rarity. paper: on a light ground.
function Mutations.rich(name: string, kind: string, list: { string }?, paper: boolean?): string
	local function ink(color: Color3): Color3
		return if paper then Items.ink(color) else color
	end
	local some, rest = shown(list or {})
	local words = {}
	for _, id in some do
		local row = Mutations.Rows[id]
		if id == "Rainbow" then
			local letters = {}
			for i = 1, #row.name do
				table.insert(letters, paint(string.upper(string.sub(row.name, i, i)), ink(BOW[(i - 1) % #BOW + 1])))
			end
			table.insert(words, table.concat(letters))
		else
			table.insert(words, paint(string.upper(row.name), ink(row.color)))
		end
	end
	local rarity = Items.rarity(kind)
	if rest > 0 then
		table.insert(words, `+{rest}`)
	end
	table.insert(words, if rarity then paint(name, ink(rarity.color)) else escape(name))
	return table.concat(words, " ")
end

return Mutations
