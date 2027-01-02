--!strict
-- Rare things that a map sometimes has, and what they do. One row each, nothing else to add for a new one: Secrets puts it into the plan,
-- FindService makes it work, FindController shows it. Rows for places that do not exist yet do no harm. Pure data and dice.
--   chance   on the first depth, 0 to 1. grow: more for every depth after it, up to most
--   act      what it does, see Acts. name: on the sign beside the door. tip: what head office says about it
--   main     the piece that is used. set: what stands around it. Both have to be in Furniture, or in Finds.Sizes for shop and offices
--   rank     for a chest: the rarity of the things in it, as in Items. gifts: how many
--   built    the generator of the place puts it there itself
-- In Studio the Workspace attribute DevFind forces one by its id. docs/plans/FINDS.md has the list and the models still to make.
local Items = require(game:GetService("ReplicatedStorage").Common.Items)

local Finds = {}

export type Find = {
	id: string, place: string, name: string, tip: string, chance: number, grow: number, most: number, act: string,
	main: string?, set: { string }?, rank: number?, gifts: number?, built: boolean?,
}

-- hold: seconds. uses: for the whole crew. each: once for everybody. rest: seconds in between. near: how close somebody comes before the
-- crew hears about it. Nothing here pays money, and nothing takes anything away.
Finds.Acts = {
	Chest = { action = "Open", hold = 1.2, uses = 1, near = 20 },
	Dig = { action = "Dig", hold = 2.4, uses = 1, near = 9 }, -- until then it is a glint on the ground
	Feast = { action = "Help yourself", hold = 0.6, each = true, near = 20, heal = 60, reach = 16 },
	Way = { action = "Go through", hold = 1, each = true, near = 20 }, -- one way, to the capsule, and never with the objective
	Fortune = { action = "Take a look", hold = 1, uses = 2, rest = 45, lasts = 20, near = 20 }, -- where the objective and the hunters are
	Hush = { action = "Ask for silence", hold = 1, uses = 2, rest = 45, lasts = 20, sight = 0.4, near = 20 }, -- hunters notice only this much
	Lift = { near = 16, wide = 11, high = 7 }, -- nobody presses anything: whoever stands in it floats a little, see FarmController
	Landmark = { near = 0 }, -- somebody else runs it
	Floor13 = { action = "Open the case", hold = 1, uses = 1, near = 12 }, -- on the floor the lift does not have, see HotelActs
	Piano = { action = "Sit and play", hold = 0.5, uses = 1, lasts = 15, reach = 60, near = 7 }, -- hunters stop and sway while somebody plays
	Thaw = { near = 20, fire = 18, lasts = 25 }, -- a lit basket beside it melts the ice, see FindService
	Cake = { near = 26 }, -- eight candles blown out in time, and it opens, see Candy and FindService
	Geyser = { near = 16 }, -- whoever steps in is lifted, see FindService
	Aurora = { near = 20, reach = 9 }, -- whoever stands in it stays warm for the rest of the contract
	Ring = { action = "Stop it", hold = 2, uses = 1, near = 20 }, -- it goes round on the carousel, see AirportActs
	Pilot = { near = 14, reach = 7, lasts = 20 }, -- something to eat or a light beside him wakes him up, see AirportActs
	Sneeze = { action = "Tickle", hold = 2, uses = 1, near = 16, reach = 24 }, -- everything loose in front flies a terrace up, see FindService
	Nest = { near = 16 }, -- the warm egg lies in it from the start
	Clam = { action = "Reach in", hold = 0.3, near = 16 }, -- open now and then, see shared/Deep and FindService
	Whale = { near = 0 }, -- nobody presses anything: it passes once, after a while
	Shy = { near = 16 }, -- it runs from whoever looks, and gives to whoever turns their back, see FindService
	Listen = { action = "Listen", hold = 0.4, uses = 2, rest = 40, lasts = 20, near = 14 }, -- a joke, and then where the most valuable thing lies, see FindService
	Linger = { near = 16, wait = 20, reach = 7 }, -- stand still beside it for so many seconds, see FindService
	Breath = { near = 18, lasts = 20 }, -- hold your breath beside him as long as he says, see PoolActs
	Keyring = { action = "Reach for the key", hold = 0.6, uses = 1, near = 14 }, -- it floats, and one locker fits, see PoolActs
	Whistle = { action = "Blow", hold = 0.5, uses = 1, near = 14 }, -- shuts every gate of the zoo, see ZooActs
	Lost = { action = "Report here", hold = 0.5, near = 0 }, -- a voice asks for the smallest of the crew, see FindService
	Shove = { action = "Push", hold = 1.5, near = 16, needs = 3 }, -- so many pushes, and two people push twice as fast. See RideActs for where it goes
	Habitat = { action = "Press the button", hold = 0.3, near = 18, wait = 12, reach = 9 }, -- a voice explains whoever stands there. Who listens to the end gets something
	Encore = { action = "Play along", hold = 12, uses = 1, near = 18 }, -- and every hunter on that deck sways, see CruiseActs
	Breakfast = { action = "Knock with the tray", hold = 0.8, uses = 1, near = 16 }, -- the tray waits in the buffet, see CruiseActs
	Golf = { action = "Hit it", hold = 0.3, near = 12 }, -- it flies, and pays when it comes down by the flag
} :: { [string]: { [string]: any } }

local function find(id: string, place: string, percent: number, act: string, name: string, tip: string, more: { [string]: any }?): Find
	local chance = percent / 100
	local row: any = { id = id, place = place, name = name, tip = tip, chance = chance, grow = chance * 0.06, most = math.min(1, chance * 1.6), act = act }
	for key, value in more or {} :: { [string]: any } do
		row[key] = value
	end
	return row
end

-- City and School have none on purpose: cars and lockers are enough to look for.
Finds.List = {
	find("Pyramid", "Desert", 100, "Landmark", "THE PYRAMID", "Too heavy to be left out of any desert.", { built = true }),
	find("Caravan", "Desert", 12, "Chest", "LOST CARAVAN", "The delivery is only 3,000 years late.", { main = "TreasureChest", set = { "WoodCart", "ClayPots", "LuggagePile" }, rank = 3, gifts = 3 }),
	find("ReturnsDesk", "Supermarket", 15, "Chest", "LOST RETURNS", "Nobody kept the receipt. Lucky you.", { main = "Pallet", set = { "Locker", "Display" }, rank = 3, gifts = 2 }),
	find("FreeSamples", "Supermarket", 10, "Feast", "FREE SAMPLES", "One each. We are counting.", { main = "Display", set = { "Display", "Display", "Display" } }),
	find("ActualExit", "Backrooms", 6, "Way", "ACTUAL EXIT", "Please do not tell the others.", { main = "Cabinet", set = { "Plant", "Plant" } }),
	find("OfficeParty", "Backrooms", 18, "Feast", "OFFICE PARTY", "The cake is on time. Nobody else was.", { main = "Desk", set = { "Chair", "Cooler", "Plant", "Boxes" } }),
	find("VitaminBar", "Hospital", 20, "Feast", "VITAMIN BAR", "Tastes like getting better.", { main = "ClinicCounter", set = { "PlantCast", "PlantCast", "InstrumentCart" } }),
	find("LaundryChute", "Hospital", 6, "Way", "LAUNDRY CHUTE", "Mind the pillows at the bottom.", { main = "MedCabinet", set = { "WardCurtain", "Wheelchair" } }),
	find("SpoonTunnel", "Prison", 8, "Way", "NOT A TUNNEL", "Dug with a spoon. Took nine years.", { main = "PrisonLocker", set = { "BunkBed", "StoolBolted" } }),
	find("Confiscated", "Prison", 14, "Chest", "CONFISCATED", "Property of whoever opens it first.", { main = "WarehouseCrates", set = { "PrisonLocker", "WarehouseCrates", "StoolBolted" }, rank = 3, gifts = 2 }),
	find("SecretVault", "Mansion", 4, "Chest", "SECRET VAULT", "It is not on the floor plan. Neither are you.", { main = "Coffer", set = { "Armour", "Armour", "CandleStand", "Coffer" }, rank = 4, gifts = 3 }),
	find("TeaLeaves", "Mansion", 15, "Fortune", "TEA PARLOUR", "The tea leaves know where everybody is.", { main = "SideTable", set = { "Armchair", "Armchair", "CandleStand" } }),
	find("StarRadar", "Station", 20, "Fortune", "STAR RADAR", "It sees everything except the coffee.", { main = "StationConsole", set = { "StationStool", "LabTank" } }),
	find("MoonParcel", "Station", 5, "Chest", "MOON PARCELS", "Return to sender. The sender is a moon.", { main = "CargoCrate", set = { "CargoCrate", "SuitLocker" }, rank = 4, gifts = 2 }),
	find("ForestPicnic", "Forest", 25, "Feast", "TEDDY PICNIC", "The bears are running a little late.", { main = "PicnicTable", set = { "CoolBox", "RedToadstools" } }),
	find("AcornBank", "Forest", 8, "Dig", "ACORN BANK", "A squirrel forgot this account.", { rank = 3, gifts = 2 }),
	find("PirateChest", "Beach", 1, "Dig", "PIRATE CHEST", "X marks the spot. Somebody lost the X.", { rank = 5, gifts = 4 }),
	find("BeachPicnic", "Beach", 20, "Feast", "BEACH LUNCH", "Contains sand. All of it does.", { main = "CoolBox", set = { "LoungeSet", "SandBucket", "LifeRing" } }),
	find("NewArrivals", "Museum", 10, "Chest", "NEW ARRIVALS", "Not insured yet. Please open carefully.", { main = "ArtCrates", set = { "RopeBarrier", "RopeBarrier", "ArtCrates" }, rank = 4, gifts = 2 }),
	find("QuietRoom", "Museum", 15, "Hush", "QUIET ROOM", "Shh. Even the monsters respect the sign.", { main = "LeatherBench", set = { "MarbleBust", "MarbleBust", "PalmPot" } }),
	find("CrystalBall", "Circus", 20, "Fortune", "MADAME MAYBE", "She sees you. And everybody else.", { main = "TicketBooth", set = { "BalloonCrate", "StarDrum" } }),
	find("LionLullaby", "Circus", 8, "Hush", "NAP TIME", "Even lions have a break in their contract.", { main = "CarouselHorse", set = { "StarDrum", "JugglingPile" } }),
	find("RoyalSavings", "Castle", 5, "Chest", "ROYAL SAVINGS", "The king said for a rainy day.", { main = "SupplySacks", set = { "CastleBanner", "CastleBanner", "StackedBarrels" }, rank = 4, gifts = 3 }),
	find("SecretStair", "Castle", 8, "Way", "SECRET STAIR", "For guests who hate long goodbyes.", { main = "ShieldRack", set = { "FireBasket", "CastleBanner" } }),
	find("Thirteenth", "Hotel", 12, "Floor13", "FLOOR 13", "One ride ends where no button goes.", { built = true, rank = 5, gifts = 1 }),
	find("GhostPiano", "Hotel", 8, "Piano", "THE GOOD PIANO", "Play it and even monsters sway.", { main = "HotelPiano", set = { "VelvetChair" } }),
	find("RingingCase", "Airport", 12, "Ring", "RINGING SUITCASE", "It goes round and round. Somebody answer it.", { built = true, rank = 4, gifts = 1 }),
	find("SleepyPilot", "Airport", 6, "Pilot", "LATE PILOT", "He overslept. Breakfast might help.", { built = true }),
	-- Places that come later. Their pieces are stand-ins, see the plan.
	find("CavernHoard", "Cavern", 20, "Chest", "TREASURE ROOM", "Somebody has been saving up.", { main = "TreasureChest", set = { "TreasureChest", "WarehouseCrates", "LanternPost" }, rank = 4, gifts = 3 }),
	find("UnderTheOak", "Graveyard", 5, "Dig", "BURIED BOX", "Labelled: do not open until Monday.", { rank = 3, gifts = 2 }),
	find("GoldenEgg", "Farm", 15, "Chest", "THE GOLDEN EGG", "The hen has asked for a pay rise.", { main = "ChickenCoop", set = { "HayBale", "SupplySacks", "HayBale" }, rank = 4, gifts = 2 }),
	find("CropCircle", "Farm", 8, "Lift", "CROP CIRCLE", "It hums. Stand in it and look over the corn."),
	find("FirstPayslip", "Graveyard", 1, "Dig", "FIRST WAGES", "Buried by our very first employee.", { rank = 5, gifts = 3 }),
	find("MammothIce", "Arctic", 15, "Thaw", "MAMMOTH ON ICE", "Somebody forgot to defrost a delivery.", { main = "MammothBlock", set = { "SnowBrazier" }, rank = 5, gifts = 1 }),
	find("AuroraEnd", "Arctic", 6, "Aurora", "END OF THE LIGHTS", "Stand in it and the cold looks away."),
	find("LayerCake", "Candyland", 12, "Cake", "HAPPY SOMEBODY", "Eight candles. Twelve seconds. Big breath.", { main = "CandyCake", rank = 5, gifts = 1 }),
	find("LemonadeSpring", "Candyland", 6, "Geyser", "LEMONADE SPRING", "Step in. Land somewhere you like."),
	find("TickleHead", "Volcano", 12, "Sneeze", "TICKLISH HEAD", "There is a tickle under that nose.", { main = "TickleHead", rank = 4, gifts = 1 }),
	find("ShyAlien", "Moon", 10, "Shy", "SHY ALIEN", "Turn your back. It is working up courage.", { rank = 3, gifts = 1 }),
	find("GoldenBall", "Moon", 5, "Golf", "GOLDEN BALL", "Somebody left a ball. The hole has a flag.", { rank = 5, gifts = 1 }),
	find("TieParrot", "Jungle", 12, "Listen", "PARROT WITH A TIE", "It repeats everything. Also secrets."),
	find("BreakSloth", "Jungle", 6, "Linger", "SLOTH ON A BREAK", "Keep it company. It is worth the wait.", { rank = 5, gifts = 1 }),
	find("PoolDiver", "Pool", 10, "Breath", "RECORD ATTEMPT", "Down there since opening day. Join him.", { built = true }),
	find("LostKey", "Pool", 8, "Keyring", "LOST LOCKER KEY", "Number 74. It has been floating for a while.", { built = true, rank = 4, gifts = 2 }),
	find("WarmNest", "Volcano", 6, "Nest", "WARM NEST", "Somebody left an egg on the heating."),
	find("BigPearl", "Underwater", 12, "Clam", "THE BIG PEARL", "It opens for a moment. Do not dawdle.", { main = "GiantClam", rank = 4, gifts = 1 }),
	find("KeeperWhistle", "Zoo", 10, "Whistle", "KEEPER'S WHISTLE", "Forgotten under a bench. It is very strict.", { main = "LeatherBench" }),
	find("EmptyEnclosure", "Zoo", 7, "Habitat", "EMPTY ENCLOSURE", "The sign says who lives here. It is you.", { main = "HabitatSign", set = { "ZooWallHalf", "ZooWallHalf" }, rank = 4, gifts = 3 }),
	find("LostChild", "ThemePark", 9, "Lost", "THE LOST CHILD", "The smallest of you is being asked for.", { main = "InfoDesk", rank = 3, gifts = 1 }),
	find("ThirteenthCar", "ThemePark", 6, "Shove", "THIRTEENTH CAR", "It never ran. Nobody wrote down why.", { main = "CoasterTrain", rank = 5, gifts = 1 }),
	find("LastBand", "Cruise", 9, "Encore", "THE LAST BAND", "Nobody told them to stop. One is missing.", { built = true }),
	find("LateGuest", "Cruise", 7, "Breakfast", "GUEST IN 217", "He never checked out. He is still hungry.", { built = true, rank = 5, gifts = 2 }),
	find("PassingWhale", "Underwater", 6, "Whale", "PASSING WHALE", "It sings, and everybody breathes again."),
} :: { Find }

-- Finds that have a model of their own. Until it is there they use the piece named in their row. The server says which ones are there.
Finds.Art = {} :: { [string]: string }
for _, id in { "CrystalBall", "LaundryChute", "SpoonTunnel", "ActualExit", "SecretStair", "StarRadar", "TeaLeaves", "QuietRoom", "LionLullaby", "OfficeParty", "CavernHoard" } do
	Finds.Art[id] = `Find{id}`
end
function Finds.Ready(_kind: string): boolean
	return false
end
function Finds.main(row: Find): string
	local own = Finds.Art[row.id]
	return if own and Finds.Ready(own) then own else row.main :: string
end

-- What is not in Furniture: the pieces of the shop and of the offices, as wide, deep and high as there.
Finds.Sizes = {
	Pallet = { w = 5, d = 5, h = 3 }, Display = { w = 4, d = 4, h = 3.5 }, Locker = { w = 5, d = 5, h = 8 },
	Cabinet = { w = 5, d = 3, h = 7 }, Desk = { w = 9, d = 5, h = 3.4 }, Chair = { w = 3, d = 3, h = 3.5 }, Plant = { w = 3, d = 3, h = 5 }, Cooler = { w = 2.5, d = 2.5, h = 5 }, Boxes = { w = 5, d = 5, h = 4 },
} :: { [string]: { w: number, d: number, h: number } }

-- What the crew reads, on the usual slip of paper. Each find brings its own first one, called Find and its id.
Finds.Notices = {
	FindHoleInOne = { "HOLE IN ONE", "The flag paid up.", "good" },
	FindOpened = { "FINDERS KEEPERS", "Whatever was in there is yours now.", "good" },
	FindFed = { "BREAK TIME", "You feel much better.", "good" },
	FindFull = { "NOTHING FOR YOU", "One each, and only for whoever is hurt.", "info" },
	FindWay = { "SHORT CUT", "Back at the capsule. That worked only once.", "good" },
	FindWayUsed = { "ONE WAY, ONE TIME", "You have been through here already.", "info" },
	FindSeen = { "ALL IS REVEALED", "Yellow: the objective. Red: whatever hunts.", "info" },
	FindHush = { "SHHH", "Hunters notice much less for 20 seconds.", "good" },
	FindParrot = { "SQUAWK", "Yellow: the most valuable thing out here.", "info" },
	FindSloth = { "FINALLY", "It has handed you something. Slowly.", "good" },
	FindSneeze = { "BLESS YOU", "Everything went one step up the hill.", "good" },
	FindEmptyEnclosureEnd = { "VERY ACCURATE", "It thanks you for listening.", "good" },
	FindClamShut = { "CLOSED FOR LUNCH", "Wait until the clam opens.", "info" },
	FindClamHeld = { "GOTCHA", "The clam holds your hand and giggles.", "info" },
} :: { [string]: { string } }

Finds.Rows = {} :: { [string]: Find }
for _, row in Finds.List do
	Finds.Rows[row.id] = row
	Finds.Notices["Find" .. row.id] = { row.name, row.tip, "info" }
end

function Finds.chance(row: Find, depth: number): number
	return math.min(row.most, row.chance + row.grow * math.max(0, depth - 1))
end

-- Dice that belong to this find alone, so a new row changes nothing for the others, and nothing else in the game shares them.
function Finds.dice(id: string, seed: number): Random
	local sum = 0
	for i = 1, #id do
		sum = (sum * 31 + string.byte(id, i)) % 1000003
	end
	return Random.new(seed * 977 + sum)
end

-- Which finds this map has. forced: this one for sure, if it belongs to the place.
function Finds.roll(place: string, depth: number, seed: number, forced: string?): { string }
	local list = {}
	for _, row in Finds.List do
		if row.place == place and (Finds.dice(row.id, seed):NextNumber() < Finds.chance(row, depth) or row.id == forced) then
			table.insert(list, row.id)
		end
	end
	return list
end

-- What lies in a chest: things of this rarity and one below, the first one from the place itself. Nothing that takes two arms.
-- ready: which kinds have a model.
function Finds.gifts(row: Find, random: Random, ready: ((string) -> boolean)?): { string }
	local list: { string } = {}
	for i = 1, row.gifts or 1 do
		local top = math.max(1, (row.rank or 3) - (if i > 1 and i % 2 == 0 then 1 else 0))
		local own = if i == 1 and Items.Own[row.place] then Items.Own[row.place][top] else nil
		if own and not Items.Rows[own].heavy and (not ready or ready(own)) then
			table.insert(list, own)
			continue
		end
		for rank = top, 1, -1 do -- a rarity without a model gives way to the next one
			local kinds = {}
			for _, kind in Items.ByRarity[Items.Rarities[rank].id] do
				if not Items.Rows[kind].heavy and not table.find(list, kind) and (not ready or ready(kind)) then
					table.insert(kinds, kind)
				end
			end
			if #kinds > 0 then
				table.insert(list, kinds[random:NextInteger(1, #kinds)])
				break
			end
		end
	end
	return list
end

return Finds
