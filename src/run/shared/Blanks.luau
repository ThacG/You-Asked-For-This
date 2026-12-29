--!strict
-- The blanks of a contract: who fills which, what counts as one word, and which real thing a word means.
-- Pure rules. The client uses them while typing, the server checks everything again.
local Blanks = {}

export type Thing = { id: string, words: { string }, also: { string }? } -- words: what the dice may offer. also: understood, but not offered.
export type Answer = { word: string, id: string? } -- no id: nothing in the warehouse goes by that name

Blanks.Order = { "Target", "Place", "Monster", "Twist" }
Blanks.Longest = 14

-- Every id has to be real: something in Contract.catalog, Contract.twists or the creatures of the shop.
Blanks.Things = {
	Target = {
		{ id = "Chicken", words = { "chicken", "rooster", "hen", "poultry", "nugget", "drumstick", "cockerel", "fowl", "omelette" }, also = { "bird", "chick", "duck", "goose", "turkey", "egg", "wings" } },
		{ id = "Cat", words = { "cat", "kitten", "tabby", "feline", "kitty", "tomcat", "furball" }, also = { "meow", "paws", "whiskers", "tiger", "lion", "pet", "fluffy", "mouser" } },
	},
	Place = {
		{ id = "Supermarket", words = { "supermarket", "store", "shop", "grocery", "market", "minimart", "warehouse", "hypermarket" }, also = { "mall", "megastore", "bakery", "freezer", "checkout" } },
		{ id = "Backrooms", words = { "backroom", "office", "maze", "labyrinth", "hallway", "basement", "corridor", "cubicle" }, also = { "backrooms", "liminal", "workplace", "headquarters", "wallpaper", "nowhere", "limbo", "endless", "lobby", "storeroom", "attic" } },
	},
	Monster = {
		{ id = "Dinosaur", words = { "dinosaur", "raptor", "lizard", "reptile", "fossil", "tyrannosaur", "carnivore", "predator" }, also = { "security", "dino", "trex", "rex", "guard", "tyrannosaurus", "dragon", "crocodile", "velociraptor" } },
		{ id = "Kaiju", words = { "kaiju", "giant", "titan", "colossus", "behemoth", "golem", "leviathan" }, also = { "huge", "gigantic", "monster", "mountain", "volcano", "earthquake", "crystal", "rock", "skyscraper", "boss" } },
	},
	Twist = {
		{ id = "LowGravity", words = { "gravity", "moon", "floating", "weightless", "balloons", "bouncing", "helium" }, also = { "float", "bouncy", "bounce", "jumping", "jump", "space", "astronaut", "flying", "levitation", "antigravity" } },
		{ id = "Slippery", words = { "slippery", "ice", "soap", "butter", "banana", "grease", "skating", "wax" }, also = { "slip", "slide", "sliding", "oil", "wet", "water", "floor", "floors", "mop", "frost", "puddle" } },
		{ id = "Blackout", words = { "darkness", "blackout", "night", "electricity", "lightbulbs", "midnight", "shadows" }, also = { "dark", "power", "light", "lights", "lamp", "outage", "blind", "torch", "flashlight", "nightmare" } },
		{ id = "Overtime", words = { "deadline", "overtime", "hurry", "lateness", "stopwatch", "monday", "traffic" }, also = { "time", "clock", "rush", "late", "timer", "speed", "schedule", "boss" } },
		{ id = "Echoes", words = { "echo", "noise", "karaoke", "screaming", "megaphone", "opera", "gossip" }, also = { "loud", "sound", "talking", "singing", "shouting", "music", "alarm", "scream", "secret", "voice", "snitch" } },
		{ id = "Rage", words = { "rage", "anger", "fury", "tantrum", "caffeine", "grumpy", "hangry" }, also = { "angry", "mad", "furious", "coffee", "berserk", "aggressive", "fast", "faster", "monsters", "stress" } },
		{ id = "Double", words = { "twins", "double", "clones", "twice", "copies", "duplicate" }, also = { "two", "pair", "clone", "copy", "couple", "friends", "more", "family", "second", "triplets" } },
	},
} :: { [string]: { Thing } }

-- How a contract reads: CATCH a ___ / in a ___ / hunted by a ___ / Today's problem: ___
Blanks.Say = {
	Target = { lead = "CATCH", ask = "SOMETHING TO CATCH", article = true },
	Place = { lead = "IN", ask = "A PLACE", article = true },
	Monster = { lead = "HUNTED BY", ask = "SOMETHING SCARY", article = true },
	Twist = { lead = "TODAY'S PROBLEM:", ask = "A PROBLEM", article = false },
} :: { [string]: { lead: string, ask: string, article: boolean } }

function Blanks.lead(blank: string, word: string): string
	local say = Blanks.Say[blank]
	if not say.article then
		return say.lead
	end
	return say.lead .. (if string.find(word, "^[aeiouAEIOU]") then " AN" else " A")
end

-- Spaces that do not look like spaces.
local GAPS = { "\u{A0}", "\u{1680}", "\u{180E}", "\u{2028}", "\u{2029}", "\u{202F}", "\u{205F}", "\u{3000}", "\u{FEFF}" }
for point = 0x2000, 0x200F do
	table.insert(GAPS, utf8.char(point))
end

-- One word: the first one, whatever else was typed or pasted. "gravity is low" becomes "gravity".
function Blanks.clean(text: any): string
	if type(text) ~= "string" or #text > 400 or not utf8.len(text) then
		return ""
	end
	for _, gap in GAPS do
		text = string.gsub(text, gap, " ")
	end
	text = string.gsub(string.gsub(text, "['’`]", ""), "^[%s%p%d%c]+", "")
	text = string.gsub(text, "^(%a)[%-_%.](%a)", "%1%2") -- T-Rex is one word
	local word = string.match(text, "^[^%s%p%d%c]+") or ""
	local cut = utf8.offset(word, Blanks.Longest + 1)
	return if cut then string.sub(word, 1, cut - 1) else word
end

-- One letter wrong, missing or extra.
local function almost(a: string, b: string): boolean
	if math.abs(#a - #b) > 1 or a == b then
		return a == b
	end
	local i = 1
	while string.byte(a, i) == string.byte(b, i) do
		i += 1
	end
	return string.sub(a, i + 1) == string.sub(b, i + 1) or string.sub(a, i) == string.sub(b, i + 1) or string.sub(a, i + 1) == string.sub(b, i)
		or (string.sub(a, i, i + 1) == string.reverse(string.sub(b, i, i + 1)) and string.sub(a, i + 2) == string.sub(b, i + 2)) -- two letters swapped
end

local TESTS: { (string, string) -> boolean } = {
	function(word, known)
		return word == known
	end,
	function(word, known) -- one or many
		return word == known .. "s" or word .. "s" == known or word == known .. "es"
	end,
	function(word, known) -- slipperiness, gravitational
		local most = math.min(#word, #known)
		return most >= 5 and string.sub(word, 1, most - 1) == string.sub(known, 1, most - 1)
	end,
	function(word, known)
		return #known >= 6 and almost(word, known)
	end,
}

-- The real thing a word stands for in this blank, and how we spell it. Nil when the game has nothing like it.
function Blanks.match(blank: string, text: string): (string?, string?)
	local word = string.lower(text)
	for _, fits in TESTS do
		for _, thing in Blanks.Things[blank] do
			for _, list in { thing.words, thing.also or {} } do
				for _, known in list do
					if fits(word, known) then
						return thing.id, known
					end
				end
			end
		end
	end
	return nil, nil
end

-- A throw of the dice: always something that works, and never the word that is already there.
function Blanks.dice(blank: string, random: Random, before: string?): (string, string)
	local things = Blanks.Things[blank]
	local thing, word
	repeat
		thing = things[random:NextInteger(1, #things)]
		word = thing.words[random:NextInteger(1, #thing.words)]
	until word ~= string.lower(before or "")
	return word, thing.id
end

-- Who fills which blank. With turn going up by one each contract, everybody gets every blank in the end.
function Blanks.deal(crew: { any }, turn: number): { [string]: any }
	local asks = {}
	for i, blank in Blanks.Order do
		asks[blank] = crew[(i - 1 + turn) % #crew + 1]
	end
	return asks
end

return Blanks
