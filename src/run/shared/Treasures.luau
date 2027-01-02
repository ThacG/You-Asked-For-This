--!strict
-- What is awkward about the things that belong to one place. Names, sizes, values and rarities are in src/common/shared/Items.luau.
-- Traits: Fragile loses value when it is dropped, Loud makes noise, Heavy takes both arms, Roll does not stay where it was put,
-- Glow shines, Treasure is the mythic one and brings a catch of its own.
local Items = require(game:GetService("ReplicatedStorage").Common.Items)

local Treasures = {}
Treasures.Rows = {} :: { [string]: any }
Treasures.List = Items.Own -- by place, common to mythic
Treasures.Traits = { "Fragile", "Loud", "Heavy", "Roll", "Glow", "Treasure" }
Treasures.Hints = { Fragile = "Pick up gently", Loud = "Pick up, loudly", Heavy = "Lift", Roll = "Stop and pick up", Glow = "Pick up" } :: { [string]: string }
Treasures.Noise = 115
Treasures.Alarm = 300 -- how far the alarm of the museum carries
Treasures.Hold = { Checkout = 3, Exam = 5, Roots = 4, Dig = 6, Alarm = 1 } :: { [string]: number }
Treasures.Beats = { Echo = 2, Pulse = 5, Signal = 8, Encore = 3, Jingle = 6, Heat = 10, Melt = 7, Crack = 2, Watch = 4, Crown = 1, Fizz = 4, Spark = 8 } :: { [string]: number }
Treasures.Broken = 0.4 -- what is left of the value of something fragile

-- What happens to whoever takes the treasure of a place, and what the label says.
Treasures.Catches = {
	Supermarket = { "Checkout", "Scan it at the till first" },
	Backrooms = { "Echo", "Every footstep echoes" },
	School = { "Exam", "Stand still for the exam" },
	Hospital = { "Pulse", "A pager rings every five seconds" },
	Prison = { "Shackle", "A short ankle lock on pickup" },
	Mansion = { "Watch", "The portrait points you out" },
	Station = { "Signal", "Broadcasts a distress call" },
	Forest = { "Roots", "Pull the roots loose" },
	City = { "Fare", "Drop a fare at pickup" },
	Beach = { "Dig", "Dig it out of the sand" },
	Hotel = { "Jingle", "The keys jingle every six seconds" },
	Airport = { "Checked", "Rolls off to the nearest belt" },
	Museum = { "Alarm", "Sets off the gallery alarm" },
	Circus = { "Encore", "Laughs whenever you run" },
	Castle = { "Crown", "Hunters always see the wearer" },
	Candyland = { "Fizz", "Fizzes loudly when you stand still" },
	Moon = { "Feather", "It floats down slowly" },
	Volcano = { "Spark", "It pops like a firework now and then" },
	Underwater = { "Float", "It floats away when you let go" },
	Jungle = { "Bite", "Feed the plant something else" }, -- it lies in a plant that is asleep, see JungleActs
	Pool = { "Afloat", "It sits on a ring in the deep end" }, -- and the waves move the ring, see PoolActs
	Zoo = { "Twin", "Hold both levers at once" }, -- behind a gate of its own, see ZooActs
	ThemePark = { "Bell", "Everybody hits the bell at once" }, -- the main prize, see RideActs
	Cruise = { "Safe", "The safe opens on the brass mark" }, -- and only the swell moves it there, see CruiseActs
	Arctic = { "Melt", "Loses value in warm hands" },
	Desert = { "Heat", "Stop to cool it every ten seconds" },
	Farm = { "Crack", "Cracks a little when you sprint" },
	Graveyard = { "Haunt", "A ghost call follows each drop" },
	Cavern = { "Rumble", "The ceiling hears every step" },
} :: { [string]: { string } }

for place, list in Items.Own do
	local catch = Treasures.Catches[place] or { "Echo", "Every footstep echoes" }
	for _, kind in list do
		local row = Items.Rows[kind]
		local best = row.trait == "Treasure"
		Treasures.Rows[kind] = {
			name = row.name, place = place, trait = row.trait, value = row.value,
			catch = if best then catch[1] else nil,
			hint = if best then catch[2] else Treasures.Hints[row.trait :: string],
		}
	end
end

-- Tools, trophies and local things are no ordinary loot, so an offer or a job never asks for one.
function Treasures.special(kind: string): boolean
	return Treasures.Rows[kind] ~= nil or kind:sub(1, 6) == "Trophy" or kind:sub(1, 4) == "Tool"
end

function Treasures.drop(kind: string, value: number): number
	local row = Treasures.Rows[kind]
	return if row and row.trait == "Fragile" then math.max(1, math.floor(value * Treasures.Broken)) else value
end

return Treasures
