--!strict
local Treasures = {}
Treasures.Rows = {} :: { [string]: any }
Treasures.List = {} :: { [string]: { string } }
Treasures.Traits = { "Fragile", "Loud", "Heavy", "Roll", "Glow", "Treasure" }
Treasures.Prices = { 22, 28, 46, 19, 16, 40 }
Treasures.Colors = { "A7DFF1", "F27049", "998971", "7CB875", "65F5BE", "FFCA38" }
Treasures.Sizes = { { 1, 1.5, 1 }, { 1.4, 1, 1 }, { 2.5, 1.9, 2 }, { 1.3, 1.3, 1.3 }, { 0.8, 1.6, 0.8 }, { 1.7, 1.4, 1.3 } }
Treasures.Noise = 115
Treasures.Hold = { Checkout = 3, Exam = 5, Roots = 4, Dig = 6, Alarm = 1 } :: { [string]: number }
Treasures.Beats = { Echo = 2, Pulse = 5, Signal = 8, Encore = 3, Heat = 10, Melt = 7, Watch = 4, Crown = 1 } :: { [string]: number }

local function add(place: string, names: { string }, catch: string, hint: string)
	local list = {}
	for i, name in names do
		local kind = place .. Treasures.Traits[i]
		Treasures.Rows[kind] = {
			name = name,
			place = place,
			trait = Treasures.Traits[i],
			index = i,
			value = Treasures.Prices[i],
			catch = if i == 6 then catch else nil,
			hint = if i == 6 then hint else Treasures.Traits[i],
		}
		table.insert(list, kind)
	end
	Treasures.List[place] = list
end
add(
	"Supermarket",
	{ "Last free sample", "Manager bell", "Tinned ham pallet", "Runaway melon", "Exit alphabet soup", "Golden cart token" },
	"Checkout",
	"Scan it at the till first"
)
add(
	"Backrooms",
	{ "Wet ceiling tile", "Buzzing ballast", "Archive copier", "Infinite tape roll", "Exit arrow", "The missing floor" },
	"Echo",
	"Every footstep echoes"
)
add("School", { "Perfect attendance egg", "Recess horn", "Teacher desk", "Detention globe", "Glow chalk", "Answer key" }, "Exam", "Stand still for the exam")
add(
	"Hospital",
	{ "Glass thermometer", "Call pager", "Portable X-ray", "Spare kneecap", "Night stethoscope", "Head surgeon badge" },
	"Pulse",
	"A pager rings every five seconds"
)
add(
	"Prison",
	{ "Ceramic file", "Chain of command", "Laundry trolley", "Exercise ball", "Night watch torch", "Master key ring" },
	"Shackle",
	"A short ankle lock on pickup"
)
add(
	"Mansion",
	{ "Porcelain moustache", "Dinner gong", "Marble bust", "Croquet ball", "Séance candle", "Family portrait" },
	"Watch",
	"The portrait points you out"
)
add("Station", { "Moon rock vial", "Launch buzzer", "Spare airlock", "Orbit gyroscope", "Plasma biscuit", "Black box" }, "Signal", "Broadcasts a distress call")
add("Forest", { "Glass morel", "Hollow woodpecker", "Picnic stump", "Roundest pine cone", "Firefly flask", "Oldest acorn" }, "Roots", "Pull the roots loose")
add("City", { "Taxi mirror", "Rush hour horn", "Parking meter", "Loose hubcap", "Neon noodle", "Key to the city" }, "Fare", "Drop a fare at pickup")
add(
	"Beach",
	{ "Glass sandcastle", "Lifeguard whistle", "Concrete flip-flop", "Stray coconut", "Luminous shell", "Pirate pension" },
	"Dig",
	"Dig it out of the sand"
)
add(
	"Museum",
	{ "Replica vase", "Audio tour brick", "Stone tablet", "Fossil marble", "Pharaoh bulb", "Original forgery" },
	"Alarm",
	"Sets off the gallery alarm"
)
add("Circus", { "Crystal nose", "Applause machine", "Tent ballast", "Clown wheel", "Glow baton", "Last laugh" }, "Encore", "Laughs whenever you run")
add(
	"Castle",
	{ "Dragon teacup", "Royal trumpet", "Drawbridge winch", "Cannonball", "Holy nightlight", "Crown of overtime" },
	"Crown",
	"Hunters always see the wearer"
)
add(
	"Desert",
	{ "Bottled mirage", "Rattling canteen", "Stone camel", "Polished tumbleweed", "Sun shard", "Rain receipt" },
	"Heat",
	"Stop to cool it every ten seconds"
)
add(
	"Farm",
	{ "Unlaid egg", "Dinner triangle", "Champion hay bale", "Prize pumpkin", "Radioactive turnip", "Blue ribbon butter" },
	"Melt",
	"Loses value in warm hands"
)
add(
	"Graveyard",
	{ "China skull", "Ghost chimes", "Stone angel", "Marble eyeball", "Will-o-wisp jar", "Final payslip" },
	"Haunt",
	"A ghost call follows each drop"
)

function Treasures.roll(place: string, seed: number, count: number): { string }
	local list = table.clone(Treasures.List[place] or {})
	table.remove(list, 6)
	Random.new(seed + 43):Shuffle(list)
	while #list > math.max(0, math.min(5, math.ceil(count / 2))) do
		table.remove(list)
	end
	return list
end

-- Tools, trophies and local loot have models of their own in DepthPieces.
function Treasures.special(kind: string): boolean
	return Treasures.Rows[kind] ~= nil or kind:sub(1, 6) == "Trophy" or kind:sub(1, 4) == "Tool"
end

function Treasures.drop(kind: string, value: number): number
	local row = Treasures.Rows[kind]
	return if row and row.trait == "Fragile" then math.floor(value * 0.4) else value
end
return Treasures
