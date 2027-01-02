--!strict
-- What the office shop sells for money earned in runs, and the pure rules around it. No Robux here, those are in Passes.
-- Prices: a run brings one player about 150 to 250 at first and much more deeper down. The first thing is bought after a run or two,
-- the best ones after many hours. Helps stay small: every perk has a limit, whatever is stacked on it.
-- Which file reads which attribute stands in docs/plans/LOBBY_SYSTEM.md.
local RunService = game:GetService("RunService") :: any

local Gear = require(script.Parent.Gear)
local Ladder = require(script.Parent.Ladder)
local Passes = require(script.Parent.Passes)
local Quests = require(script.Parent.Quests)
local Rows = require(script.Parent.Rows)

export type Item = {
	id: string, section: string, name: string, text: string,
	price: { number }, -- one number per level. Supplies: the price of one. Empty: comes with a pass.
	levels: { string }?, -- what each level does, in words
	perk: string?, by: { number }?, -- adds by[level] to this perk
	crew: boolean?, -- for everybody in the capsule, not only for the owner
	slot: string?, -- looks: only one per slot is worn, as the attribute "Equip" .. slot
	color: string?, color2: string?, words: string?, -- looks: hex colours, and what a title says
	picture: string?, material: string?, -- looks of an office: a picture that is laid over the surface, or else a material of Roblox in color
	needs: { stat: string, at: number }?, -- a record that has to be reached first
	rarity: string?, -- items and abilities, see Gear.Rarity
	level: number?, -- from this level on. What somebody owns already stays theirs
	quest: Quests.Row?, -- what opens it as well, or alone when it has no level. Done, it takes the place of every level of this thing
	better: { number }?, -- the level each further step of price asks for
	pass: string?, -- free for as long as somebody has this pass
	earned: string?, -- never for sale: it comes with a level ("Level"), with the index ("Index") or with the time clock ("Clock"). Show it only to those who own it.
}
export type Pack = { run: string, items: { [string]: number } }
export type Order = { pass: string, to: number?, state: string, at: number } -- a paid gift: "open", "sent", or "credit" when it was kept
export type Gift = { from: number?, ticket: string, at: number, seen: boolean, card: string? } -- card: which look at it has shown it
export type Stats = { depth: number, contracts: number, objectives: number, bestRun: number, bestFind: number, runs: number, wins: number, [string]: any } -- all of them are listed in Stats
export type Profile = {
	v: number,
	rev: number, -- goes up with every change, so that a late answer can be told from a new one
	spent: number, -- all money ever spent. What is left is Bank's coins minus this.
	owned: { [string]: number }, -- level, or 1
	equipped: { [string]: string }, -- slot -> item
	supplies: { [string]: number }, -- how many are left at home
	kit: { [string]: string }, -- item slot, "1" or "2" -> what comes along on the next run, a supply or an item of Gear. Chosen in the inventory, never in the shop
	skills: { [string]: string }, -- ability slot, "1" or "2" -> ability
	pack: Pack?, -- what came along on the last run, and what of it is left
	settings: { [string]: any }, -- only what was changed
	stats: Stats,
	posted: { [string]: number }, -- what the leaderboards know already
	story: any, -- the chapters they have finished and the one they are in, see Chapters
	receipts: { string }, -- runs that are in the statistics
	last: string?, -- ticket of the last purchase
	-- Gifts, by the number of the pass as text. GiftDesk uses them.
	giving: { [string]: { to: number, at: number } }, -- who the gift is for while Roblox's window is open
	orders: { [string]: Order }, -- by receipt
	credits: { [string]: number }, -- paid gifts that nobody has got yet
	gifts: { [string]: Gift }, -- what somebody else has given
	held: { [string]: { by: number, at: number } }, -- who is about to give this to them
	turned: { string }, -- tickets of gifts that came when they had the pass already
	-- The way up, see docs/plans/PROGRESSION.md. Older servers do not know these fields and hand them on as they are.
	marks: { [string]: number }, -- small things the Extras remember, and the day each of them happened. Worth nothing
	clock: any, -- the time clock, see TimeCard.State
	extra: number, -- money that was given in here and not by the Bank: for levels, the index, the contract of the day, the time clock
	xp: number?, -- nil: never counted yet
	strip: boolean?, -- their compass has been counted in levels, see fill
	rewarded: number, -- every level and star up to this one has been paid
	index: { [string]: { number } }, -- see Index
	awards: { [string]: number }, -- how often they got each of them
	best: { k: string, v: number, m: { string }? }?, -- the best thing they picked up first that came home
	daily: { [string]: number }, -- see Daily
	quests: { [string]: number }, -- how far they are with each of them, see Quests
	fresh: any?, -- what they have not been shown yet
	tutorial: { [string]: any },
	[string]: any,
}
-- The part of a profile that is enough to look at prices. What a client gets is one of these.
export type Seen = { owned: { [string]: number }, supplies: { [string]: number }, stats: Stats, [string]: any }

local Shop = {}

Shop.Sections = { "Items", "Abilities", "Gear", "Supplies", "Capsule", "Style", "Office" }
Shop.Tabs = { Items = "Gear", Abilities = "Gear" } :: { [string]: string } -- sections that stand on the page of another one
Shop.Slots = { "Title", "Trail", "Torch", "Steps", "Cheer", "Mug", "Glow", "Desk", "Wall", "OfficeWall", "OfficeFloor", "OfficeDesk", "OfficeLamp" }
Shop.Cabin = { "Glow", "Desk", "Wall" } -- slots that dress the capsule for the whole crew
Shop.Room = { "OfficeWall", "OfficeFloor", "OfficeDesk", "OfficeLamp" } -- slots that dress the own office in the lobby
Shop.Stack = 9 -- of one kind of supply
Shop.Fits = { Items = 2, Skills = { 1, 20 } } -- what fits into a run beside the loot: items, and the level at which each ability slot opens
Shop.Strip = { Home = 1, Crew = 2, Task = 3, Jobs = 4 } -- from which level of the compass on that is on the strip
Shop.Moments = { "Biscuit", "WakeCall", "SpareTool" } -- supplies that wait for their moment, as the attribute "Bag" .. id

-- base: without any help. limit: never better than this. Up or down, whichever way is better.
Shop.Perks = {
	PerkSprint = { base = 1, limit = 1.5 }, -- how much longer a sprint lasts
	PerkRefill = { base = 1, limit = 1.5 }, -- how much faster the breath comes back
	PerkQuiet = { base = 1, limit = 0.8 }, -- how far footsteps carry
	PerkTorch = { base = 1, limit = 1.5 }, -- how far the headlamp shines
	PerkWake = { base = 1, limit = 0.6 }, -- how long a downed player stays down
	PerkCarry = { base = 1, limit = 1.15 }, -- walking speed with full arms
	PerkHands = { base = 0, limit = 1 }, -- extra pockets
	PerkHaggle = { base = 1, limit = 1.1 }, -- what the buyer pays
	PerkCompass = { base = 0, limit = 4 }, -- what the strip below the clock shows, see Shop.Strip. 0: there is none
} :: { [string]: { base: number, limit: number } }

-- Shown as COMING SOON and not for sale, because nothing in the game shows or uses them yet. Take an ID out as soon as it works.
Shop.Waiting = {
	MugBoss = true, MugDuck = true, BobbleBoss = true, BobbleDuck = true, LavaLamp = true, DeskPlant = true, PosterDuck = true, PosterCalm = true, CuckooClock = true, FilingCabinet = true, -- need a model
} :: { [string]: boolean }

local function gear(id: string, name: string, text: string, perk: string, price: { number }, by: { number }, levels: { string }): Item
	return { id = id, section = "Gear", name = name, text = text, price = price, perk = perk, by = by, levels = levels }
end
local function supply(id: string, name: string, text: string, price: number, perk: string?, by: number?, crew: boolean?): Item
	return { id = id, section = "Supplies", name = name, text = text, price = { price }, perk = perk, by = if by then { by } else nil, crew = crew }
end
local function title(id: string, words: string, text: string, price: number, color: string, stat: string?, at: number?): Item
	return { id = id, section = "Style", name = words, words = words, text = text, price = { price }, slot = "Title", color = color, needs = if stat then { stat = stat, at = at :: number } else nil }
end
local function look(section: string, slot: string, id: string, name: string, text: string, price: number, color: string?, color2: string?): Item
	return { id = id, section = section, name = name, text = text, price = { price }, slot = slot, color = color, color2 = color2 }
end
local function room(slot: string, id: string, name: string, text: string, price: number, color: string, material: string?, picture: string?): Item
	return { id = id, section = "Office", name = name, text = text, price = { price }, slot = slot, color = color, material = material, picture = picture }
end
local function prize(from: string, slot: string, id: string, name: string, text: string, color: string?, color2: string?): Item
	return {
		id = id, section = if table.find(Shop.Cabin, slot) then "Capsule" else "Style", name = name, words = if slot == "Title" then name else nil,
		text = text, price = {}, slot = slot, color = color, color2 = color2, earned = from,
	}
end

-- Items and abilities that are used with a key. Their numbers are in Gear. What is not finished is only there in Studio.
local function active(): { Item }
	local list = {}
	local studio = RunService.IsStudio ~= nil and RunService:IsStudio()
	for _, row in Gear.List do
		if row.ready or studio then
			local price, words, better = {}, {}, {}
			for i, grade in row.grades do
				price[i], words[i] = grade.price, grade.words
				if i > 1 and grade.level then
					better[i - 1] = grade.level
				end
			end
			table.insert(list, { id = row.id, section = if row.kind == "Item" then "Items" else "Abilities", name = row.name, text = row.text, price = price, levels = words, color = row.color, rarity = row.rarity, level = row.grades[1].level, quest = Quests.Rows[row.id], better = if #better > 0 then better else nil })
			Shop.Waiting[row.id] = if row.ready then nil else true
		end
	end
	table.sort(list, function(a, b) -- what has only a quest stands at the end, the dearest last
		local x, y = a.level or math.huge, b.level or math.huge
		return if x == y then a.price[1] < b.price[1] else x < y
	end)
	return list
end

Shop.List = {
	-- Gear: bought once per level, works on every run
	gear("Trainers", "Running trainers", "You can sprint for longer.", "PerkSprint", { 120, 300, 700, 1600, 3500 }, { 0.1, 0.2, 0.3, 0.4, 0.5 }, { "+10% sprint", "+20% sprint", "+30% sprint", "+40% sprint", "+50% sprint" }),
	gear("Soles", "Felt soles", "Your steps cannot be heard from as far away.", "PerkQuiet", { 150, 500, 1500, 4000 }, { -0.05, -0.1, -0.15, -0.2 }, { "5% quieter", "10% quieter", "15% quieter", "20% quieter" }),
	gear("Headlamp", "Bright headlamp", "Your lamp shines further into the dark.", "PerkTorch", { 100, 350, 1200 }, { 0.1, 0.2, 0.3 }, { "+10% light", "+20% light", "+30% light" }),
	gear("AlarmClock", "Loud alarm clock", "You wake up sooner after you went down.", "PerkWake", { 140, 450, 1400 }, { -0.1, -0.2, -0.3 }, { "10% sooner", "20% sooner", "30% sooner" }),
	gear("Gloves", "Moving gloves", "Heavy things slow you down less.", "PerkCarry", { 250, 900, 2500 }, { 0.05, 0.1, 0.15 }, { "5% faster", "10% faster", "15% faster" }),
	gear("Manners", "Good manners", "The buyer pays a little more for what you bring home.", "PerkHaggle", { 300, 900, 2400, 5000, 9000 }, { 0.02, 0.04, 0.06, 0.08, 0.1 }, { "+2% pay", "+4% pay", "+6% pay", "+8% pay", "+10% pay" }),
	gear("Pocket", "Extra pocket", "You can carry one more thing.", "PerkHands", { 7500 }, { 1 }, { "+1 pocket" }),
	gear("Compass", "Compass", "A strip below the clock that shows you the way. Better ones know more.", "PerkCompass", { 150, 400, 900, 1600 }, { 1, 2, 3, 4 }, { "The way home", "+ your crew", "+ the task", "+ side jobs" }), -- without it there are the signs on the walls

	-- Supplies: used up on the run they come along to
	supply("EnergyBar", "Energy bar", "You catch your breath 25% faster for a whole run.", 35, "PerkRefill", 0.25),
	supply("Batteries", "Fresh batteries", "Your headlamp shines 25% further for a whole run.", 30, "PerkTorch", 0.25),
	supply("Biscuit", "Emergency biscuit", "Eats itself when you are badly bruised, once. You feel better at once.", 45),
	supply("WakeCall", "Wake-up call", "The first time you go down on a run, you are back after 4 seconds.", 40),
	supply("Doughnuts", "Box of doughnuts", "The whole crew catches its breath 20% faster for a whole run.", 90, "PerkRefill", 0.2, true),
	supply("SpareTool", "Spare tool", "You start your first contract with a tool in your hand.", 60),

	-- Capsule: the crew flies with what its members brought. The lowest seat with something for a spot decides.
	look("Capsule", "Glow", "GlowMint", "Mint lamps", "Calm light for nervous people.", 500, "8FF0C8"),
	look("Capsule", "Glow", "GlowMovie", "Movie night", "Deep blue lamps. Bring popcorn.", 900, "8FA8FF"),
	look("Capsule", "Glow", "GlowSunset", "Golden hour", "It is always half past six in here.", 900, "FFB070"),
	look("Capsule", "Glow", "GlowParty", "Office party", "Pink lamps. Nobody planned anything.", 1800, "FF9AD8"),
	look("Capsule", "Glow", "GlowFridge", "Fridge light", "Somebody has left the door open.", 600, "D6F1FF"),
	look("Capsule", "Glow", "GlowTide", "Slow tide", "Two blues that take turns. Very polite.", 4500, "5CC8FF", "5C7CFF"),
	look("Capsule", "Glow", "GlowNorth", "Northern lamps", "Green, violet, green. No coat needed.", 7500, "6BF0B0", "B08CFF"),
	look("Capsule", "Glow", "GlowDisco", "Disco capsule", "Every colour, one after the other. Seat belts on.", 10000, "Rainbow"),
	look("Capsule", "Desk", "BobbleBoss", "Bobblehead of the boss", "Agrees with everything you do.", 700),
	look("Capsule", "Desk", "BobbleDuck", "Bobblehead duck", "Agrees with nothing.", 1200),
	look("Capsule", "Desk", "LavaLamp", "Lava lamp", "Safe lava. The only kind in this job.", 1500),
	look("Capsule", "Desk", "DeskPlant", "Desk plant", "Has survived more runs than anybody.", 600),
	look("Capsule", "Wall", "PosterDuck", "Duck of the month", "The same duck every month.", 400),
	look("Capsule", "Wall", "PosterCalm", "Hang in there", "A cat on a stapler. Very moving.", 400),
	look("Capsule", "Wall", "CuckooClock", "Cuckoo clock", "Always late. Always loud.", 2500),

	-- Style: titles over the head, trails, colours for the headlamp
	title("Temp", "Temp Worker", "Everybody starts somewhere.", 80, "D9DCE0"),
	title("Coffee", "Coffee Runner", "The most important job in the building.", 150, "D9A066"),
	title("Minute", "Employee of the Minute", "It was a good minute.", 300, "FFD84D"),
	title("Snacks", "Snack Inspector", "Every snack is suspicious.", 500, "8FE0D0"),
	title("PaperJam", "Paper Jam Survivor", "You do not talk about it.", 500, "F4EFE2"),
	title("Whisperer", "Chicken Whisperer", "They still run away.", 900, "FFF1D6", "objectives", 25),
	title("Panic", "Professional Panicker", "Loud, fast, and somehow useful.", 1200, "FF8A5C"),
	title("DeepEnd", "Deep End Swimmer", "Went down further than the elevator does.", 1500, "5FC8FF", "depth", 5),
	title("NightShift", "Night Shift Legend", "Knows every flickering lamp by name.", 1800, "9AA8FF", "contracts", 50),
	title("Manager", "Regional Manager", "Of which region? Yes.", 4000, "65F5BE"),
	title("TooDeep", "Way Too Deep", "Head office has lost your number.", 5000, "B08CFF", "depth", 10),
	title("Ducks", "Vice President of Ducks", "The ducks voted. It was close.", 8000, "FFCA38"),
	title("Stapler", "Owns the Stapler", "Nobody else may touch it.", 15000, "FF6A5C"),
	title("Meeting", "Meeting Survivor", "It could have been a memo.", 350, "BFD8C8"),
	title("Password", "Forgot the Password", "It was the name of the duck.", 900, "FFC9A0"),
	title("ReplyAll", "Replied to All", "Everybody knows now. Everybody.", 2200, "8FD0FF"),
	title("Corner", "Has a Corner Office", "All four corners, in fact.", 3500, "FFC46B"),
	title("Printer", "Speaks Fluent Printer", "Mostly beeping. Some begging.", 5000, "9FE8E0"),
	title("Lunch", "Undefeated at Lunch", "Three helpings. One tray.", 6500, "FFB0A0"),
	title("LiftLegend", "Legend of the Lift", "Knows all three buttons.", 9000, "D0B4FF"),
	title("Exit", "Knows the Exit", "And still comes in every morning.", 20000, "7DFFC4"),
	look("Style", "Trail", "TrailMint", "Mint trail", "A fresh breeze behind you.", 400, "65F5BE", "2E9C78"),
	look("Style", "Trail", "TrailSun", "Sunny trail", "Leaves a bit of sunshine.", 400, "FFE27A", "FF9A3C"),
	look("Style", "Trail", "TrailOcean", "Ocean trail", "Slightly wet.", 700, "7AD8FF", "2E62D8"),
	look("Style", "Trail", "TrailGum", "Bubblegum trail", "Please do not stick it under the desk.", 700, "FFA8DC", "C95CE0"),
	look("Style", "Trail", "TrailInk", "Printer ink trail", "Cartridge almost empty.", 1500, "5CF0FF", "FF5CC8"),
	look("Style", "Trail", "TrailRainbow", "Rainbow trail", "All colours. No meetings.", 3500, "Rainbow"),
	look("Style", "Trail", "TrailCoffee", "Spilled coffee trail", "Somebody should put up a sign.", 3500, "7A4A2A", "E8C79A"),
	look("Style", "Trail", "TrailNight", "Overtime trail", "The colour of the window at ten to nine.", 6000, "4A4FC0", "9A7BFF"),
	look("Style", "Trail", "TrailGossip", "Office gossip trail", "Everybody behind you has heard it already.", 8000, "FF5C8A", "FFD84D"),
	look("Style", "Torch", "LampMint", "Mint light", "A headlamp with a hint of toothpaste.", 250, "B8FFE2"),
	look("Style", "Torch", "LampSky", "Sky light", "A headlamp for daydreamers.", 250, "BFE4FF"),
	look("Style", "Torch", "LampRose", "Rose light", "Makes every monster look friendlier. It is not.", 250, "FFC9DC"),
	look("Style", "Torch", "LampViolet", "Violet light", "A headlamp for mysterious people.", 450, "D6C2FF"),
	look("Style", "Torch", "LampCopier", "Copier light", "Please hold still and look at the glass.", 400, "C4F7D0"),
	look("Style", "Torch", "LampDisco", "Disco headlamp", "All colours, slowly. The monsters are confused.", 5500, "Rainbow"),
	look("Style", "Torch", "LampSun", "Pocket sun", "Warm, golden, and fits into a drawer.", 7500, "FFC46B"),

	-- Footprints, and what flies into the air when they arrive and after every finished contract. Their shapes are in Flair
	look("Style", "Steps", "StepsMud", "Muddy shoes", "The cleaners send their regards.", 200, "7A5638"),
	look("Style", "Steps", "StepsDuck", "Duck feet", "Nobody will ever know it was you.", 900, "FF9A3C"),
	look("Style", "Steps", "StepsNotes", "Sticky note steps", "A reminder of where you have just been.", 2000, "FFE45C"),
	look("Style", "Steps", "StepsPaw", "Office cat", "We do not have an office cat.", 2500, "5A5266"),
	look("Style", "Steps", "StepsRings", "Coffee rings", "Please use a coaster. Any coaster.", 4500, "8A5A34"),
	look("Style", "Steps", "StepsDino", "Tiny dinosaur", "Extinct. Except on Mondays.", 7000, "6BB84A"),
	look("Style", "Steps", "StepsStar", "Walk of fame", "A star for every step. You earned at least one.", 9000, "FFD24A"),
	look("Style", "Cheer", "CheerPaper", "Paper confetti", "Made of old contracts. Mostly.", 300, "FF8AA8", "65D8F5"),
	look("Style", "Cheer", "CheerStars", "Gold star", "You did it! Whatever it was.", 1500, "FFD24A"),
	look("Style", "Cheer", "CheerBubbles", "Soap bubbles", "From the cleaning cupboard, with love.", 3000, "D8F4FF"),
	look("Style", "Cheer", "CheerCoins", "Payday", "Chocolate coins. Accounting has checked.", 6000, "F2BE3A"),
	look("Style", "Cheer", "CheerSnow", "Snow day", "Nobody has to come in. You came in.", 7500, "FFFFFF"),
	look("Style", "Cheer", "CheerRocket", "Desk firework", "Approved for indoor use by nobody.", 14000, "FF7AC8", "7AE0FF"),
	look("Style", "Mug", "MugBoss", "World's okayest boss mug", "Carried around the lobby with pride.", 350),
	look("Style", "Mug", "MugDuck", "Duck mug", "It looks back at you.", 900),

	-- Office: one's own room in the lobby. Nothing chosen: what the room came with
	room("OfficeWall", "PaperPlum", "Plum wallpaper", "Hides jam very well.", 500, "83487A", "Fabric", "OfficeWallPlum.png"),
	room("OfficeWall", "PaperTeal", "Dotted wallpaper", "Nobody has ever counted the dots.", 500, "3F7F86", "Fabric", "OfficeWallTeal.png"),
	room("OfficeWall", "PaperStripe", "Striped wallpaper", "Makes you look taller in meetings.", 800, "7A4D9A", "Fabric", "OfficeWallStripe.png"),
	room("OfficeWall", "WallBoxes", "Moving boxes", "For people who never quite unpacked.", 1000, "C79A62", "Cardboard", "OfficeWallBoxes.png"),
	room("OfficeWall", "WallBrick", "Brick wall", "Talks back about as much as the boss.", 1800, "B4674A", "Brick", "OfficeWallBrick.png"),
	room("OfficeWall", "WallMarble", "Marble wall", "Cold, shiny and very important.", 4500, "EFE6E0", "Marble", "OfficeWallMarble.png"),
	room("OfficeWall", "WallPadded", "Padded wall", "For very loud phone calls.", 2500, "A8584A", "Leather", "OfficeWallPadded.png"),
	room("OfficeWall", "WallLogs", "Log cabin wall", "The forest is two floors down.", 5500, "9A6238", "WoodPlanks", "OfficeWallLogs.png"),
	room("OfficeWall", "WallIce", "Glacier wall", "Meetings in here are wonderfully short.", 8000, "BFE8F5", "Glacier", "OfficeWallIce.png"),
	room("OfficeFloor", "FloorOak", "Oak floor", "Creaks when you have a good idea.", 500, "B9773F", "WoodPlanks", "OfficeFloorOak.png"),
	room("OfficeFloor", "FloorPlum", "Plum carpet", "Your feet will say thank you.", 500, "7E4E8C", "Carpet", "OfficeFloorPlum.png"),
	room("OfficeFloor", "FloorCheck", "Checked floor", "Your move.", 900, "C4A6AE", "CeramicTiles", "OfficeFloorCheck.png"),
	room("OfficeFloor", "FloorLawn", "Office lawn", "Please water it before the weekend.", 1500, "6FAE4E", "Grass", "OfficeFloorLawn.png"),
	room("OfficeFloor", "FloorPool", "Pool tiles", "The water is still in the post.", 2000, "7CCBD8", "CeramicTiles", "OfficeFloorPool.png"),
	room("OfficeFloor", "FloorMarble", "Marble floor", "Good for sliding in socks.", 5000, "E6DEE4", "Marble", "OfficeFloorMarble.png"),
	room("OfficeFloor", "FloorSand", "Beach floor", "Please empty your shoes before you leave.", 4000, "EBCF94", "Sand", "OfficeFloorSand.png"),
	room("OfficeFloor", "FloorSteel", "Steel floor", "Every step sounds like a decision.", 6500, "A9B2BA", "DiamondPlate", "OfficeFloorSteel.png"),
	room("OfficeFloor", "FloorLava", "The floor is lava", "Not really. Everybody jumps anyway.", 12000, "FF7A3C", "CrackedLava", "OfficeFloorLava.png"),
	room("OfficeDesk", "DeskPine", "Pine desk", "Smells like a forest with deadlines.", 600, "D9A668", "Wood"),
	room("OfficeDesk", "DeskMint", "Mint desk", "Fresh. Do not lick it.", 900, "8FDCC0", "SmoothPlastic"),
	room("OfficeDesk", "DeskNight", "Midnight desk", "For very late ideas.", 1600, "3B3557", "Wood"),
	room("OfficeDesk", "DeskStone", "Stone desk", "It took nine people and a lunch break.", 3200, "9AA0A8", "Slate"),
	room("OfficeDesk", "DeskGold", "Golden desk", "Your pens feel underdressed.", 12000, "E8B23A", "Metal"),
	room("OfficeDesk", "DeskIce", "Ice desk", "Keeps lunch fresh. Elbows, too.", 5000, "C4ECFA", "Ice"),
	room("OfficeDesk", "DeskLava", "Volcano desk", "For hot topics only.", 8000, "E8683A", "CrackedLava"),
	room("OfficeLamp", "LightMint", "Mint office light", "Everybody looks a little healthier.", 300, "B4FFE0"),
	room("OfficeLamp", "LightSky", "Sky office light", "Like a window, without the pigeons.", 300, "B8DCFF"),
	room("OfficeLamp", "LightRose", "Rose office light", "Even the bills look pretty.", 600, "FFB4CE"),
	room("OfficeLamp", "LightViolet", "Violet office light", "Makes every drawer mysterious.", 600, "C8A8FF"),
	room("OfficeLamp", "LightGold", "Golden office light", "It is always payday in here.", 1500, "FFD064"),

	room("OfficeLamp", "LightTank", "Fish tank light", "The fish is on holiday.", 2000, "6FE0DC"),

	-- With the golden badge
	{ id = "GoldTitle", section = "Style", name = "Golden Employee", words = "Golden Employee", text = "Comes with the golden badge.", price = {}, slot = "Title", color = "FFD24A", pass = "GoldBadge" },
	{ id = "GoldTrail", section = "Style", name = "Golden trail", text = "Comes with the golden badge.", price = {}, slot = "Trail", color = "FFE58A", color2 = "E8A81E", pass = "GoldBadge" },
	{ id = "GlowGold", section = "Capsule", name = "Golden lamps", text = "Comes with the golden badge.", price = {}, slot = "Glow", color = "FFD98A", pass = "GoldBadge" },

	-- With a level, see Levels
	prize("Level", "Title", "RankTrainee", "Trainee", "Knows where the coffee is.", "B8E6C8"),
	prize("Level", "Title", "RankJunior", "Junior", "Has a chair now. It squeaks.", "8BD65C"),
	prize("Level", "Title", "RankEmployee", "Employee", "It says so on the badge.", "65F5BE"),
	prize("Level", "Title", "RankSenior", "Senior", "Sighs in a very experienced way.", "5CB4FF"),
	prize("Level", "Title", "RankLeader", "Team leader", "Points at things. Things happen.", "8FA8FF"),
	prize("Level", "Title", "RankManager", "Manager", "Schedules meetings about meetings.", "C795FF"),
	prize("Level", "Title", "RankDirector", "Director", "Nobody is sure what this one does.", "FF9AD8"),
	prize("Level", "Title", "RankVice", "Vice president", "The big chair is one floor up.", "FFA04A"),
	prize("Level", "Title", "RankPartner", "Partner", "Owns a small piece of the ceiling.", "FF7A5C"),
	prize("Level", "Title", "RankBoss", "The Boss", "Please knock.", "FFD24A"),
	prize("Level", "Glow", "GlowTrainee", "Trainee lamps", "The first lamps with your name on them.", "C6F0D4"),
	prize("Level", "Glow", "GlowJunior", "Junior lamps", "Fresh green. Smells of new carpet.", "A8E886"),
	prize("Level", "Glow", "GlowEmployee", "Employee lamps", "Full time light.", "7FF5CB"),
	prize("Level", "Glow", "GlowSenior", "Senior lamps", "Has seen darker places.", "7CC4FF"),
	prize("Level", "Glow", "GlowLeader", "Team lamps", "Shines on everybody the same.", "A4B8FF"),
	prize("Level", "Glow", "GlowManager", "Manager lamps", "Approved in three meetings.", "D4B0FF"),
	prize("Level", "Glow", "GlowDirector", "Director lamps", "Soft light for hard decisions.", "FFB4E2"),
	prize("Level", "Glow", "GlowVice", "Vice lamps", "Nearly the good ones.", "FFBA7A"),
	prize("Level", "Glow", "GlowPartner", "Partner lamps", "Half of them are yours.", "FF9C84"),
	prize("Level", "Glow", "GlowBoss", "The boss's lamps", "He wants them back on Monday.", "FFE08A"),

	-- With the index, see Index
	prize("Index", "Title", "IndexCurious", "Curious Colleague", "Opens every drawer.", "BFE4FF"),
	prize("Index", "Title", "IndexWalking", "Walking Catalogue", "Ask for page 32.", "8FE0D0"),
	prize("Index", "Glow", "GlowArchive", "Archive lamps", "Warm light for old paper.", "FFE2B0"),
	prize("Index", "Desk", "FilingCabinet", "Tiny filing cabinet", "Everything is in there. It is just very small."),
	prize("Index", "Title", "IndexAll", "Knows Everything", "And brings it up at lunch.", "FFD24A"),
	prize("Index", "Trail", "TrailPaper", "Paper trail", "Every step in three copies.", "FFFFFF", "C9D6E2"),

	-- With the time clock, see TimeCard
	prize("Clock", "Glow", "GlowClock", "Morning lamps", "The office before anybody else is there.", "FFE9C4"),
	prize("Clock", "Title", "ClockTitle", "Clocked In", "The clock says so.", "F2C98A"),
	prize("Clock", "Torch", "LampLunch", "Lunch break light", "A headlamp the colour of soup.", "FFD9A0"),
	prize("Clock", "Trail", "TrailStamp", "Ink stamp trail", "Approved, approved, approved.", "FF8A7A", "7A3FC8"),
	prize("Clock", "Title", "ClockLegend", "Part of the Furniture", "The chairs say hello.", "D9A066"),
} :: { Item }

local used = active()
table.move(Shop.List, 1, #Shop.List, #used + 1)
table.move(used, 1, #used, 1, Shop.List)

-- The level at which each look can be bought, so that nearly every level from 2 to 99 has something new. Items and abilities have theirs in
-- Gear, ranks and prizes in Levels. Without a number: from the start.
Shop.From = {
	LampSky = 2, Minute = 3, TrailMint = 4, LampRose = 5, MugBoss = 5, LightSky = 6, Snacks = 6, GlowMint = 7, PosterCalm = 7, PaperPlum = 8, TrailSun = 9, FloorOak = 10,
	LampViolet = 11, PaperTeal = 12, PaperJam = 13, PosterDuck = 13, FloorPlum = 14, DeskPine = 15, LightRose = 16, DeskPlant = 16, TrailOcean = 17, LightViolet = 18, TrailGum = 19, PaperStripe = 20, BobbleBoss = 20,
	Whisperer = 21, DeskMint = 22, GlowMovie = 24, MugDuck = 24, GlowSunset = 25, FloorCheck = 26, WallBoxes = 27, Panic = 28, BobbleDuck = 30,
	LightGold = 32, TrailInk = 33, FloorLawn = 34, LavaLamp = 34, DeepEnd = 35, DeskNight = 36, WallBrick = 37, GlowParty = 38, NightShift = 39, CuckooClock = 40,
	FloorPool = 41, DeskStone = 42, TrailRainbow = 43, Manager = 44, WallMarble = 45, FloorMarble = 46, TooDeep = 47, Ducks = 48, DeskGold = 49, Stapler = 50,
	-- What came later, in the gaps and above level 50. Never two levels in a row without anything, see the suite looks
	StepsMud = 4, CheerPaper = 6, GlowFridge = 8, Meeting = 10, LampCopier = 12, StepsDuck = 16, Password = 18, CheerStars = 23, StepsNotes = 29, ReplyAll = 31,
	LightTank = 51, StepsPaw = 52, WallPadded = 54, CheerBubbles = 56, Corner = 57, TrailCoffee = 59, GlowTide = 61, FloorSand = 63, StepsRings = 65, DeskIce = 66, Printer = 67, LampDisco = 69,
	CheerCoins = 71, WallLogs = 72, TrailNight = 74, StepsDino = 76, GlowNorth = 77, Lunch = 79, FloorSteel = 81, CheerSnow = 83, DeskLava = 85, TrailGossip = 86, WallIce = 87, StepsStar = 89,
	GlowDisco = 91, LampSun = 92, LiftLegend = 94, FloorLava = 96, CheerRocket = 97, Exit = 99,
} :: { [string]: number }

local byId: { [string]: Item } = {}
for _, item in Shop.List do
	item.level = Shop.From[item.id] or item.level
	byId[item.id] = item
end
setmetatable(byId, { __index = function(_, id): Item?
	return Rows.good(id) -- a reward that is in no list, see Rows
end } :: any)

function Shop.get(id: any): Item?
	return if type(id) == "string" then byId[id] else nil
end

-- An empty profile, or a saved one with everything filled in that it was saved without. Unknown fields stay, so that a server with older
-- code never throws away what a newer one has written. Never changes what it was given.
function Shop.fill(old: any): Profile
	local now: any = if type(old) == "table" then table.clone(old) else {}
	now.v = tonumber(now.v) or 1
	now.rev = tonumber(now.rev) or 0
	now.spent = math.max(0, tonumber(now.spent) or 0)
	now.extra = math.max(0, tonumber(now.extra) or 0)
	now.rewarded = math.max(1, tonumber(now.rewarded) or 1)
	now.xp = tonumber(now.xp)
	now.best = if type(now.best) == "table" and type(now.best.k) == "string" and type(now.best.v) == "number" then now.best else nil
	now.fresh = if type(now.fresh) == "table" then now.fresh else nil
	for _, key in { "owned", "equipped", "supplies", "settings", "stats", "posted", "receipts", "index", "awards", "daily", "tutorial", "clock", "marks", "excuses", "story", "quests" } do
		now[key] = if type(now[key]) == "table" then table.clone(now[key]) else {}
	end
	if type(now.kit) ~= "table" then -- from before the slots: the first things of their bag
		now.kit = {}
		local at = 0
		for _, item in Shop.List do
			if item.section == "Supplies" and type(now.bag) == "table" and now.bag[item.id] == true and (now.supplies[item.id] or 0) > 0 and at < Shop.Fits.Items then
				at += 1
				now.kit[tostring(at)] = item.id
			end
		end
	else
		now.kit = table.clone(now.kit)
	end
	if now.strip ~= true then -- until January 2027 there was one compass, for 600, and it knew everything. Who bought that one keeps all of it
		now.owned.Compass = if now.owned.Compass == 1 then 4 else now.owned.Compass
		now.strip = true
	end
	now.skills = if type(now.skills) == "table" then table.clone(now.skills) else {}
	for id, row in table.clone(now.index) do
		if type(row) ~= "table" or type(row[1]) ~= "number" then
			now.index[id] = nil
		end
	end
	for _, key in { "giving", "orders", "gifts", "held" } do
		local list = {}
		for id, entry in if type(now[key]) == "table" then now[key] else {} do
			if type(entry) == "table" then
				list[id] = table.clone(entry)
			end
		end
		now[key] = list
	end
	for _, key in { "credits", "turned" } do
		now[key] = if type(now[key]) == "table" then table.clone(now[key]) else {}
	end
	if type(now.pack) == "table" and type(now.pack.items) == "table" then
		now.pack = { run = now.pack.run, items = table.clone(now.pack.items) }
	else
		now.pack = nil
	end
	for _, key in { "depth", "contracts", "objectives", "bestRun", "bestFind", "runs", "wins" } do
		now.stats[key] = tonumber(now.stats[key]) or 0
	end
	now.stats.places = if type(now.stats.places) == "table" then now.stats.places else nil
	return now
end

-- How many or which level somebody has.
function Shop.has(seen: Seen, id: string): number
	local item = byId[id]
	return if item and item.section == "Supplies" then seen.supplies[id] or 0 else seen.owned[id] or 0
end

-- The price of the next level or piece. nil when there is nothing more to buy.
function Shop.next(seen: Seen, id: string): number?
	local item = byId[id]
	if not item then
		return nil
	end
	return if item.section == "Supplies" then item.price[1] else item.price[(seen.owned[id] or 0) + 1]
end

-- Everybody's own level. What a client gets has it as a number, a profile has the experience.
function Shop.level(seen: Seen): number
	return tonumber(seen.level) or Ladder.level(tonumber(seen.xp) or 0)
end

-- Has its quest been done? Then no step of this thing asks for a level any more.
function Shop.quested(seen: Seen, item: Item): boolean
	return item.quest ~= nil and Quests.done(seen.quests, item.id)
end

-- The level that the next step of this thing asks for. 1 when it asks for none.
function Shop.from(item: Item, have: number, seen: Seen?): number
	if seen and Shop.quested(seen, item) then
		return 1
	end
	return (if have > 0 then item.better and item.better[have] else item.level) or 1
end

-- What the next levels bring: the first things that are still closed, the nearest first. Only what can be bought then.
function Shop.ahead(seen: Seen, most: number): { { item: Item, level: number } }
	local list, mine = {}, Shop.level(seen)
	for _, item in Shop.List do
		local have = Shop.has(seen, item.id)
		local at = Shop.from(item, have, seen)
		if at > mine and Shop.next(seen, item.id) and not Shop.Waiting[item.id] and not item.earned and not item.pass then
			table.insert(list, { item = item, level = at, order = #list })
		end
	end
	table.sort(list, function(a, b)
		return if a.level == b.level then a.order < b.order else a.level < b.level
	end)
	return table.move(list, 1, math.min(most, #list), 1, {})
end

-- Why this cannot be bought right now, or nil. have: what the buyer saw when they pressed, so that a second press or a repeated message
-- cannot buy twice.
function Shop.refuse(seen: Seen, purse: number, id: any, have: any): string?
	local item = Shop.get(id)
	if not item then
		return "NoSuchItem"
	elseif Shop.Waiting[item.id] then
		return "Soon"
	elseif item.pass then
		return "PassOnly"
	elseif item.earned then
		return "Earned"
	end
	local count, price = Shop.has(seen, item.id), Shop.next(seen, item.id)
	if have ~= count then
		return "Changed"
	elseif item.section == "Supplies" and count >= Shop.Stack then
		return "Full"
	elseif not price then
		return "Owned"
	elseif Shop.level(seen) < Shop.from(item, count, seen) then
		return "Level"
	elseif item.quest and not item.level and count < 1 and not Shop.quested(seen, item) then
		return "Quest"
	elseif item.needs and ((seen.stats :: any)[item.needs.stat] or 0) < item.needs.at then
		return "Locked"
	elseif purse < price then
		return "Money"
	end
	return nil
end

-- Takes the money and gives the thing, both in the same profile, so they are saved together or not at all. Returns why not, or nil.
function Shop.buy(profile: Profile, purse: number, id: any, have: any): string?
	local problem = Shop.refuse(profile, purse, id, have)
	if problem then
		return problem
	end
	local item = byId[id]
	profile.spent += Shop.next(profile, id) :: number
	if item.section == "Supplies" then
		profile.supplies[id] = (profile.supplies[id] or 0) + 1
	else
		profile.owned[id] = (profile.owned[id] or 0) + 1
		if item.slot and not profile.equipped[item.slot] then
			profile.equipped[item.slot] = id
		end
		for slot = 1, if profile.owned[id] > 1 then 0 elseif item.section == "Items" then Shop.Fits.Items elseif item.section == "Abilities" then #Shop.Fits.Skills else 0 do -- new and room for it: it comes along
			local list = if item.section == "Items" then profile.kit else profile.skills
			if Shop.get(list[tostring(slot)]) == nil and (item.section == "Items" or Shop.level(profile) >= Shop.Fits.Skills[slot]) then
				list[tostring(slot)] = id
				break
			end
		end
	end
	return nil
end

local function put(list: { [string]: string }, key: string, id: string)
	for other, there in list do
		if there == id and other ~= key then
			list[other] = list[key]
		end
	end
	list[key] = id
end

-- Puts an item into a slot for the next run, or false for nothing. What lay there goes home, and an item is never in two slots: it swaps.
function Shop.setItem(profile: Profile, slot: any, id: any): string?
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > Shop.Fits.Items then
		return "NoSuchItem"
	end
	local key = tostring(slot)
	if id == false then
		profile.kit[key] = nil
		return nil
	end
	local item = Shop.get(id)
	if not item or (item.section ~= "Supplies" and item.section ~= "Items") or Shop.Waiting[item.id] then
		return "NoSuchItem"
	elseif Shop.has(profile, item.id) < 1 then
		return "NotYours"
	end
	put(profile.kit, key, item.id)
	return nil
end

-- The same for an ability. The second slot opens with a level.
function Shop.setSkill(profile: Profile, slot: any, id: any): string?
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > #Shop.Fits.Skills then
		return "NoSuchItem"
	end
	local key, item = tostring(slot), Shop.get(id)
	if id == false then
		profile.skills[key] = nil
		return nil
	elseif not item or item.section ~= "Abilities" or Shop.Waiting[item.id] then
		return "NoSuchItem"
	elseif (profile.owned[item.id] or 0) < 1 then
		return "NotYours"
	elseif Shop.level(profile) < Shop.Fits.Skills[slot] then
		return "Level"
	end
	put(profile.skills, key, item.id)
	return nil
end

-- What of Gear comes along, by slot: "Item1", "Item2", "Skill1", "Skill2". Only what is theirs, works, and has an open slot.
function Shop.loadout(profile: Profile): { [string]: { id: string, grade: number } }
	local list = {}
	local function take(name: string, id: any, section: string)
		local item = Shop.get(id)
		local have = if item and item.section == section and not Shop.Waiting[item.id] then profile.owned[item.id] or 0 else 0
		if item and have > 0 then
			list[name] = { id = item.id, grade = math.min(have, #item.price) }
		end
	end
	for slot = 1, Shop.Fits.Items do
		take(`Item{slot}`, profile.kit[tostring(slot)], "Items")
	end
	for slot, opens in Shop.Fits.Skills do
		if Shop.level(profile) >= opens then
			take(`Skill{slot}`, profile.skills[tostring(slot)], "Abilities")
		end
	end
	return list
end

local function mine(profile: Profile, item: Item, passes: { [string]: boolean }): boolean
	return if item.pass then passes[item.pass] == true else (profile.owned[item.id] or 0) > 0
end

-- id: an item, or false for nothing in this slot.
function Shop.equip(profile: Profile, slot: any, id: any, passes: { [string]: boolean }): string?
	if type(slot) ~= "string" or not table.find(Shop.Slots, slot) then
		return "NoSuchItem"
	elseif id == false then
		profile.equipped[slot] = nil
		return nil
	end
	local item = Shop.get(id)
	if not item or item.slot ~= slot then
		return "NoSuchItem"
	elseif not mine(profile, item, passes) then
		return "NotYours"
	end
	profile.equipped[slot] = item.id
	return nil
end

-- What is really worn. Things of a pass that has run out, and things that were taken out of the shop, do not show.
function Shop.worn(profile: Profile, passes: { [string]: boolean }): { [string]: string }
	local list = {}
	for _, slot in Shop.Slots do
		local item = Shop.get(profile.equipped[slot])
		if item and item.slot == slot and mine(profile, item, passes) then
			list[slot] = item.id
		end
	end
	return list
end

-- Which passes they have as a gift, by our name.
function Shop.gifted(profile: Profile): { [string]: boolean }
	local list = {}
	for _, pass in Passes.List do
		if profile.gifts[Passes.key(pass)] then
			list[pass.id] = true
		end
	end
	return list
end

-- Takes one of each item in the slots along on this run. Asking again for the same run gives the same pack, whatever happened in between.
-- Only a pass that is new since then still adds its supply. A supply that comes with a pass is not taken from home.
function Shop.pack(profile: Profile, runId: string, passes: { [string]: boolean }): Pack
	local now, gifts = profile.pack, Shop.gifted(profile)
	local same = now ~= nil and now.run == runId
	local pack: Pack = if now and same then now else { run = runId, items = {} }
	for _, pass in Passes.List do
		if pass.supply and (passes[pass.id] or gifts[pass.id]) and pack.items[pass.supply] == nil then
			pack.items[pass.supply] = 1
		end
	end
	if same then
		return pack
	end
	for slot = 1, Shop.Fits.Items do
		local item = Shop.get(profile.kit[tostring(slot)])
		local left = if item then profile.supplies[item.id] or 0 else 0
		if item and item.section == "Supplies" and left > 0 and not Shop.Waiting[item.id] and not pack.items[item.id] then
			pack.items[item.id] = 1
			profile.supplies[item.id] = if left > 1 then left - 1 else nil
		end
	end
	profile.pack = pack
	return pack
end

-- Uses up something from the pack of this run. false when it is gone already.
function Shop.use(profile: Profile, runId: string, id: string): boolean
	local pack = profile.pack
	if not pack or pack.run ~= runId or (pack.items[id] or 0) < 1 then
		return false
	end
	pack.items[id] = 0 -- not nil, so that it can still be seen that it came along
	return true
end

-- What an item was worth in the shop, for a prize that somebody bought before.
function Shop.worth(id: string): number
	local item = byId[id]
	return if item and item.section ~= "Supplies" then item.price[1] or 0 else 0
end

-- Hands over something that is not bought. Returns the money that comes instead, when they own it already or have no room for it.
function Shop.give(profile: Profile, id: string, count: number?): number
	local item = byId[id]
	if not item then
		return 0
	elseif item.section == "Supplies" then
		local had = profile.supplies[id] or 0
		local fits = math.clamp(Shop.Stack - had, 0, count or 1)
		profile.supplies[id] = had + fits
		return ((count or 1) - fits) * item.price[1]
	elseif (profile.owned[id] or 0) > 0 then
		return Shop.worth(id)
	end
	profile.owned[id] = 1
	return 0
end

-- One player as a source of help. pack: only in a run.
export type Source = { profile: Profile, pack: Pack?, passes: { [string]: boolean } }

-- All perks of one player. crew: everybody aboard, this player included. Help for the crew counts once, however many bring it.
function Shop.perks(me: Source, crew: { Source }): { [string]: number }
	local sums: { [string]: number } = {}
	local shared: { [string]: { perk: string, by: number } } = {}
	local function packed(source: Source, id: string): boolean
		return source.pack ~= nil and source.pack.items[id] ~= nil
	end
	for _, item in Shop.List do
		if item.perk and item.by and not Shop.Waiting[item.id] then
			local level = if item.section == "Gear" then math.min(me.profile.owned[item.id] or 0, #item.by) else 0
			if item.section == "Supplies" and not item.crew and packed(me, item.id) then
				level = 1
			end
			if level > 0 then
				sums[item.perk] = (sums[item.perk] or 0) + item.by[level]
			end
			for _, mate in if item.crew then crew else {} do
				if packed(mate, item.id) then
					shared[item.id] = { perk = item.perk, by = item.by[1] }
				end
			end
		end
	end
	for _, pass in Passes.List do
		for _, mate in if pass.perk and pass.by then crew else {} do
			if mate.passes[pass.id] then
				shared["Pass" .. pass.id] = { perk = pass.perk :: string, by = pass.by :: number }
			end
		end
	end
	for _, help in shared do
		sums[help.perk] = (sums[help.perk] or 0) + help.by
	end
	local list = {}
	for perk, row in Shop.Perks do
		local value = row.base + (sums[perk] or 0)
		value = if row.limit >= row.base then math.min(value, row.limit) else math.max(value, row.limit)
		list[perk] = math.round(value * 1000) / 1000
	end
	return list
end

return Shop
