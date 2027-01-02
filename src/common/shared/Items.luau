--!strict
-- Every item somebody can bring home, and how rare it is. Balance the finds here and nowhere else, docs/plans/ITEMS.md explains it.
-- General items appear anywhere. Every place has six of its own, one of each rarity. Pure rules, shared by runs and the lobby.
local Rows = require(script.Parent.Rows)

local Items = {}
local hex = Color3.fromHex

export type Rarity = { id: string, rank: number, color: Color3, weight: number, own: number, least: number, most: number }
export type Item = { name: string, rarity: string, value: number, size: Vector3, color: Color3, shape: string?, food: boolean?, meat: boolean?, heavy: boolean?, trait: string?, alone: boolean? }

-- From plain to unheard of. rank: also the number of pips beside a name, so nobody needs to tell the colours apart.
-- weight: out of 100 general finds. own: out of 100 finds that belong to the place. least, most: what one is worth on the first depth.
Items.Rarities = {
	{ id = "Common", rank = 1, color = hex("C9CDD2"), weight = 50, own = 42, least = 5, most = 14 },
	{ id = "Uncommon", rank = 2, color = hex("8BD65C"), weight = 29, own = 27, least = 15, most = 30 },
	{ id = "Rare", rank = 3, color = hex("5CB4FF"), weight = 14, own = 17, least = 31, most = 55 },
	{ id = "Epic", rank = 4, color = hex("C795FF"), weight = 5, own = 9, least = 56, most = 110 },
	{ id = "Legendary", rank = 5, color = hex("FFA04A"), weight = 1.6, own = 4, least = 111, most = 199 },
	{ id = "Mythic", rank = 6, color = hex("FF7DBB"), weight = 0.4, own = 1, least = 200, most = 400 },
} :: { Rarity }

-- share: how many finds belong to the place. sure: this find of every contract always does. step: for each depth after the first, the chance
-- that a find is one rarity better, up to best. shout: from this rank on the whole crew hears about it.
Items.Finds = { share = 0.18, sure = 3, step = 0.03, best = 0.3, shout = 5 }

Items.General = {
	Coupons = { name = "Expired coupons", rarity = "Common", value = 6, shape = "Block", size = Vector3.new(1.3, 0.4, 0.9), color = hex("F2C14E") },
	Stapler = { name = "Loyal stapler", rarity = "Common", value = 7, shape = "Block", size = Vector3.new(0.5, 0.7, 1.5), color = hex("C8372D") },
	Beans = { name = "Dented beans", rarity = "Common", value = 8, shape = "Cylinder", size = Vector3.new(1.4, 1, 1), color = hex("D8653A"), food = true },
	Mug = { name = "Company mug", rarity = "Common", value = 10, shape = "Cylinder", size = Vector3.new(1.1, 0.9, 0.9), color = hex("F4EFE2") },
	Fish = { name = "Suspicious fish", rarity = "Common", value = 14, shape = "Block", size = Vector3.new(1.8, 0.7, 0.5), color = hex("7FB3C8"), food = true, meat = true },
	Pizza = { name = "Frozen pizza", rarity = "Uncommon", value = 16, shape = "Block", size = Vector3.new(1.6, 0.3, 1.6), color = hex("E8B04A"), food = true },
	Plant = { name = "Thirsty desk plant", rarity = "Uncommon", value = 18, shape = "Block", size = Vector3.new(1.1, 1.6, 1.1), color = hex("5B8F45") },
	Cheese = { name = "Fancy cheese", rarity = "Uncommon", value = 20, shape = "Wedge", size = Vector3.new(1, 1, 1.5), color = hex("FFD84D"), food = true },
	WetSign = { name = "Wet floor sign", rarity = "Uncommon", value = 22, shape = "Block", size = Vector3.new(1.1, 1.7, 0.9), color = hex("FFCA38") },
	Plush = { name = "Squid plush", rarity = "Uncommon", value = 26, shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = hex("C96BC9") },
	Poster = { name = "Framed motivation", rarity = "Rare", value = 32, shape = "Block", size = Vector3.new(1.7, 1.3, 0.25), color = hex("3C5A78") },
	LavaLamp = { name = "Meeting survivor lamp", rarity = "Rare", value = 36, shape = "Cylinder", size = Vector3.new(0.8, 1.7, 0.8), color = hex("E0607E") },
	Pineapple = { name = "Frozen pineapple", rarity = "Rare", value = 40, shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = hex("8FE0D0"), food = true },
	ReplyAll = { name = "Reply-all button", rarity = "Rare", value = 44, shape = "Cylinder", size = Vector3.new(1.4, 0.9, 1.4), color = hex("D63B32") },
	Cake = { name = "Emergency cake", rarity = "Rare", value = 48, shape = "Block", size = Vector3.new(1.4, 1.5, 1.4), color = hex("F3B6C4"), food = true },
	Briefcase = { name = "Squeaking briefcase", rarity = "Epic", value = 60, shape = "Block", size = Vector3.new(1.6, 1.1, 0.5), color = hex("6B4630") },
	Suggestions = { name = "Unread suggestion box", rarity = "Epic", value = 68, shape = "Block", size = Vector3.new(1.4, 1.6, 1.1), color = hex("4B7A9C") },
	Meat = { name = "Mystery meat crate", rarity = "Epic", value = 75, shape = "Block", size = Vector3.new(2.4, 1.6, 1.8), color = hex("A8483E"), food = true, meat = true, heavy = true },
	Register = { name = "Cash register", rarity = "Epic", value = 95, shape = "Block", size = Vector3.new(2.2, 1.8, 1.9), color = hex("8C9AA3"), heavy = true },
	Coffee = { name = "Bottomless coffee pot", rarity = "Legendary", value = 115, shape = "Cylinder", size = Vector3.new(1.5, 1.6, 1.2), color = hex("3A2A22") },
	Parachute = { name = "Golden parachute", rarity = "Legendary", value = 130, shape = "Block", size = Vector3.new(1.6, 1.7, 1), color = hex("E9B23B") },
	Parking = { name = "The boss's parking spot", rarity = "Legendary", value = 160, shape = "Block", size = Vector3.new(2.6, 1.2, 2), color = hex("54595E"), heavy = true },
	Printer = { name = "A printer that works", rarity = "Mythic", value = 260, shape = "Block", size = Vector3.new(2.2, 1.7, 1.9), color = hex("E9ECEF"), heavy = true },
	Weekend = { name = "Weekend in a jar", rarity = "Mythic", value = 320, shape = "Cylinder", size = Vector3.new(1.3, 1.6, 1.3), color = hex("7FD6F2") },
} :: { [string]: Item }

-- These come from one thing that happens, never from a shelf. alone: they never mutate.
Items.Special = {
	Parcel = { name = "Special delivery", rarity = "Epic", value = 110, shape = "Block", size = Vector3.new(2.2, 1.8, 2.2), color = hex("C08A4E"), heavy = true, alone = true }, -- never on a shelf, see Surprises
	CatIdol = { name = "Golden cat", rarity = "Legendary", value = 190, shape = "Block", size = Vector3.new(2, 3.2, 2.3), color = hex("E8A81E"), heavy = true, alone = true }, -- only in the pyramid, see Tomb
	Egg = { name = "Stress egg", rarity = "Common", value = 14, shape = "Ball", size = Vector3.new(0.9, 1.1, 0.9), color = hex("FFF1D6"), food = true, alone = true }, -- only from a frightened chicken
	WarmEgg = { name = "Warm stone egg", rarity = "Mythic", value = 320, shape = "Ball", size = Vector3.new(1.4, 1.8, 1.4), color = hex("FFB46A"), alone = true }, -- only from the warm nest of the volcano
	MoonCrystal = { name = "Moon crystal", rarity = "Rare", value = 35, shape = "Block", size = Vector3.new(0.9, 1.4, 0.9), color = hex("8FE0F0"), alone = true }, -- only where a meteor has landed
	Cash = { name = "Runaway cash", rarity = "Common", value = 7, shape = "Block", size = Vector3.new(1.3, 0.5, 0.8), color = hex("4E9A57"), alone = true }, -- only from money on the run
} :: { [string]: Item }

-- In the order of the rarities. trait: what is awkward about it, see Treasures. A new place needs its six here, the suite "items" insists on it.
Items.Places = {
	Supermarket = {
		{ trait = "Roll", name = "Runaway melon", value = 13, size = Vector3.new(1.3, 1.2, 1.5), color = hex("5E9E3E"), food = true },
		{ trait = "Loud", name = "Manager bell", value = 26, size = Vector3.new(1.2, 0.9, 1.2), color = hex("C9CFD4") },
		{ trait = "Glow", name = "Exit alphabet soup", value = 48, size = Vector3.new(1, 1.3, 1), color = hex("E9573F"), food = true },
		{ trait = "Heavy", name = "Tinned ham pallet", value = 88, size = Vector3.new(2.5, 1.9, 2), color = hex("B9574F"), food = true, meat = true },
		{ trait = "Fragile", name = "Last free sample", value = 160, size = Vector3.new(1.1, 1.4, 1.1), color = hex("F0D9A8"), food = true },
		{ trait = "Treasure", name = "Golden cart token", value = 340, size = Vector3.new(1.4, 1.4, 0.5), color = hex("FFCA38") },
	},
	Backrooms = {
		{ trait = "Fragile", name = "Wet ceiling tile", value = 12, size = Vector3.new(1.6, 0.3, 1.6), color = hex("DAD3B4") },
		{ trait = "Loud", name = "Buzzing ballast", value = 25, size = Vector3.new(1.7, 0.6, 0.6), color = hex("8E98A0") },
		{ trait = "Glow", name = "Exit arrow", value = 46, size = Vector3.new(1.7, 0.9, 0.4), color = hex("4FD6A0") },
		{ trait = "Heavy", name = "Archive copier", value = 90, size = Vector3.new(2.5, 1.9, 2), color = hex("C7C2AE") },
		{ trait = "Roll", name = "Infinite tape roll", value = 165, size = Vector3.new(1.4, 1.4, 0.7), color = hex("D9B36A") },
		{ trait = "Treasure", name = "The missing floor", value = 350, size = Vector3.new(1.5, 1.5, 0.5), color = hex("E2C044") },
	},
	School = {
		{ trait = "Glow", name = "Glow chalk", value = 12, size = Vector3.new(1.3, 0.6, 0.9), color = hex("9BE8D0") },
		{ trait = "Loud", name = "Recess horn", value = 24, size = Vector3.new(0.8, 1.3, 1), color = hex("D8432F") },
		{ trait = "Roll", name = "Detention globe", value = 48, size = Vector3.new(1.4, 1.6, 1.4), color = hex("4A86B8") },
		{ trait = "Heavy", name = "Teacher desk", value = 86, size = Vector3.new(2.5, 1.9, 2), color = hex("9A6A3E") },
		{ trait = "Fragile", name = "Perfect attendance egg", value = 170, size = Vector3.new(1, 1.5, 1), color = hex("F6E7C6"), food = true },
		{ trait = "Treasure", name = "Answer key", value = 345, size = Vector3.new(0.7, 1.7, 0.4), color = hex("FFCA38") },
	},
	Hospital = {
		{ trait = "Fragile", name = "Glass thermometer", value = 13, size = Vector3.new(0.5, 1.7, 0.5), color = hex("DCEBF0") },
		{ trait = "Loud", name = "Call pager", value = 26, size = Vector3.new(1.2, 0.8, 0.6), color = hex("3F4A55") },
		{ trait = "Glow", name = "Night stethoscope", value = 50, size = Vector3.new(1.4, 1.2, 0.5), color = hex("5FC7D8") },
		{ trait = "Heavy", name = "Portable X-ray", value = 92, size = Vector3.new(2.5, 1.9, 2), color = hex("D9E2E6") },
		{ trait = "Roll", name = "Spare kneecap", value = 155, size = Vector3.new(1.2, 1, 1.2), color = hex("E8E2D0") },
		{ trait = "Treasure", name = "Head surgeon badge", value = 350, size = Vector3.new(1.1, 1.5, 0.4), color = hex("FFCA38") },
	},
	Prison = {
		{ trait = "Roll", name = "Exercise ball", value = 12, size = Vector3.new(1.4, 1.4, 1.4), color = hex("6E7780") },
		{ trait = "Glow", name = "Night watch torch", value = 26, size = Vector3.new(0.6, 0.6, 1.7), color = hex("3B4249") },
		{ trait = "Fragile", name = "Ceramic file", value = 46, size = Vector3.new(0.5, 0.5, 1.7), color = hex("F1EFE8") },
		{ trait = "Heavy", name = "Laundry trolley", value = 88, size = Vector3.new(2.5, 1.9, 2), color = hex("8FA3B0") },
		{ trait = "Loud", name = "Chain of command", value = 165, size = Vector3.new(1.7, 1.1, 0.8), color = hex("B8A05A") },
		{ trait = "Treasure", name = "Master key ring", value = 340, size = Vector3.new(1.6, 1.6, 0.5), color = hex("FFCA38") },
	},
	Mansion = {
		{ trait = "Roll", name = "Croquet ball", value = 13, size = Vector3.new(1.2, 1.2, 1.2), color = hex("B5382E") },
		{ trait = "Loud", name = "Dinner gong", value = 28, size = Vector3.new(1.6, 1.7, 0.6), color = hex("C08A3A") },
		{ trait = "Glow", name = "Séance candle", value = 50, size = Vector3.new(0.9, 1.5, 0.9), color = hex("D9CDE8") },
		{ trait = "Heavy", name = "Marble bust", value = 95, size = Vector3.new(2.2, 2.2, 1.8), color = hex("E6E3DA") },
		{ trait = "Fragile", name = "Porcelain moustache", value = 170, size = Vector3.new(1.7, 0.7, 0.6), color = hex("F7F4EC") },
		{ trait = "Treasure", name = "Family portrait", value = 360, size = Vector3.new(1.5, 1.7, 0.3), color = hex("C99A2E") },
	},
	Station = {
		{ trait = "Glow", name = "Plasma biscuit", value = 13, size = Vector3.new(1.2, 0.5, 1.2), color = hex("7FD8F5"), food = true },
		{ trait = "Loud", name = "Launch buzzer", value = 27, size = Vector3.new(1.3, 1, 1.3), color = hex("D8432F") },
		{ trait = "Roll", name = "Orbit gyroscope", value = 50, size = Vector3.new(1.4, 1.4, 1.4), color = hex("9FB2C4") },
		{ trait = "Heavy", name = "Spare airlock", value = 94, size = Vector3.new(2.5, 1.9, 1), color = hex("8995A0") },
		{ trait = "Fragile", name = "Moon rock vial", value = 175, size = Vector3.new(0.8, 1.6, 0.8), color = hex("C9C6BE") },
		{ trait = "Treasure", name = "Black box", value = 380, size = Vector3.new(1.6, 1.1, 1.1), color = hex("E8742A") },
	},
	Forest = {
		{ trait = "Roll", name = "Roundest pine cone", value = 12, size = Vector3.new(1.2, 1.2, 1.2), color = hex("8A5A34") },
		{ trait = "Loud", name = "Hollow woodpecker", value = 26, size = Vector3.new(1, 1.7, 1), color = hex("B8452E") },
		{ trait = "Glow", name = "Firefly flask", value = 50, size = Vector3.new(1, 1.6, 1), color = hex("C9E86A") },
		{ trait = "Heavy", name = "Picnic stump", value = 88, size = Vector3.new(2.4, 1.9, 2.4), color = hex("9C7448") },
		{ trait = "Fragile", name = "Glass morel", value = 165, size = Vector3.new(1, 1.5, 1), color = hex("E3C48F") },
		{ trait = "Treasure", name = "Oldest acorn", value = 345, size = Vector3.new(1.2, 1.5, 1.2), color = hex("C9973A") },
	},
	City = {
		{ trait = "Roll", name = "Loose hubcap", value = 13, size = Vector3.new(1.6, 1.6, 0.4), color = hex("C5CCD1") },
		{ trait = "Fragile", name = "Taxi mirror", value = 26, size = Vector3.new(1.5, 0.8, 0.5), color = hex("E9B92E") },
		{ trait = "Loud", name = "Rush hour horn", value = 48, size = Vector3.new(1.1, 0.9, 1.6), color = hex("D9A441") },
		{ trait = "Heavy", name = "Parking meter", value = 92, size = Vector3.new(1.4, 2.4, 1.4), color = hex("6F7C86") },
		{ trait = "Glow", name = "Neon noodle", value = 170, size = Vector3.new(1.5, 1.5, 0.7), color = hex("FF5FA2") },
		{ trait = "Treasure", name = "Key to the city", value = 360, size = Vector3.new(0.7, 1.8, 0.5), color = hex("FFCA38") },
	},
	Beach = {
		{ trait = "Roll", name = "Stray coconut", value = 12, size = Vector3.new(1.2, 1.2, 1.2), color = hex("7A5233"), food = true },
		{ trait = "Loud", name = "Lifeguard whistle", value = 25, size = Vector3.new(1.4, 0.9, 0.6), color = hex("E2562F") },
		{ trait = "Glow", name = "Luminous shell", value = 50, size = Vector3.new(1.4, 1.2, 1.1), color = hex("8FE6E0") },
		{ trait = "Heavy", name = "Concrete flip-flop", value = 90, size = Vector3.new(1.8, 0.9, 2.5), color = hex("A9AAA5") },
		{ trait = "Fragile", name = "Glass sandcastle", value = 165, size = Vector3.new(1.5, 1.6, 1.5), color = hex("BFE8F2") },
		{ trait = "Treasure", name = "Pirate pension", value = 350, size = Vector3.new(1.6, 1.3, 1.1), color = hex("C88B33") },
	},
	Museum = {
		{ trait = "Fragile", name = "Replica vase", value = 13, size = Vector3.new(1, 1.5, 1), color = hex("C96F43") },
		{ trait = "Loud", name = "Audio tour brick", value = 25, size = Vector3.new(0.9, 1.6, 0.6), color = hex("3E6F8E") },
		{ trait = "Roll", name = "Fossil marble", value = 50, size = Vector3.new(1.2, 1.2, 1.2), color = hex("B9A98A") },
		{ trait = "Heavy", name = "Stone tablet", value = 92, size = Vector3.new(2, 2.3, 0.9), color = hex("A79F8E") },
		{ trait = "Glow", name = "Pharaoh bulb", value = 170, size = Vector3.new(1, 1.7, 1), color = hex("F2C75B") },
		{ trait = "Treasure", name = "Original forgery", value = 360, size = Vector3.new(1.6, 1.4, 0.3), color = hex("C99A2E") },
	},
	Hotel = {
		{ trait = "Roll", name = "Lost collar stud", value = 11, size = Vector3.new(0.7, 0.7, 0.7), color = hex("D9B048") },
		{ trait = "Loud", name = "Reception bell", value = 24, size = Vector3.new(1.2, 1.1, 1.2), color = hex("B68A47") },
		{ trait = "Glow", name = "Night porter's lantern", value = 48, size = Vector3.new(1.1, 1.8, 1.1), color = hex("FFC86B") },
		{ trait = "Heavy", name = "Trunk of somebody famous", value = 90, size = Vector3.new(2.6, 1.7, 1.6), color = hex("7A4A30") },
		{ trait = "Fragile", name = "Crystal drop", value = 165, size = Vector3.new(1, 1.6, 1), color = hex("CFEFF7") },
		{ trait = "Treasure", name = "Master key", value = 360, size = Vector3.new(0.6, 1.7, 0.3), color = hex("E5C04A") },
	},
	Airport = {
		{ trait = "Roll", name = "Neck pillow", value = 12, size = Vector3.new(1.4, 0.6, 1.4), color = hex("3E6FA8") },
		{ trait = "Loud", name = "Gate gong", value = 25, size = Vector3.new(1.3, 1.5, 0.6), color = hex("B9BEC4") },
		{ trait = "Glow", name = "Runway lamp", value = 46, size = Vector3.new(1, 1.1, 1), color = hex("5CB4FF") },
		{ trait = "Heavy", name = "Overweight trunk", value = 94, size = Vector3.new(2.6, 1.8, 1.7), color = hex("8A4B32") },
		{ trait = "Fragile", name = "Snow globe from nowhere", value = 168, size = Vector3.new(1.2, 1.4, 1.2), color = hex("CDE6F2") },
		{ trait = "Treasure", name = "First class ticket", value = 365, size = Vector3.new(1.7, 0.9, 0.15), color = hex("E5C04A") },
	},
	Circus = {
		{ trait = "Roll", name = "Clown wheel", value = 12, size = Vector3.new(1.4, 1.6, 0.6), color = hex("3F8FD0") },
		{ trait = "Glow", name = "Glow baton", value = 26, size = Vector3.new(0.5, 1.7, 0.5), color = hex("FF8A3C") },
		{ trait = "Heavy", name = "Tent ballast", value = 46, size = Vector3.new(2.3, 1.7, 1.9), color = hex("B5423A") },
		{ trait = "Loud", name = "Applause machine", value = 90, size = Vector3.new(1.5, 1.6, 1.2), color = hex("D9B048") },
		{ trait = "Fragile", name = "Crystal nose", value = 170, size = Vector3.new(1.1, 1.1, 1.1), color = hex("E8364A") },
		{ trait = "Treasure", name = "Last laugh", value = 355, size = Vector3.new(1.4, 1.5, 1.2), color = hex("7A4FB0") },
	},
	Volcano = {
		{ trait = "Roll", name = "Hopping lava stone", value = 12, size = Vector3.new(1.2, 1.2, 1.2), color = hex("E8602C") },
		{ trait = "Loud", name = "Quake bell", value = 27, size = Vector3.new(1.3, 1.5, 1.3), color = hex("B07A3A") },
		{ trait = "Glow", name = "Ember in a jar", value = 48, size = Vector3.new(1, 1.6, 1), color = hex("FF9A32") },
		{ trait = "Heavy", name = "Basalt block", value = 92, size = Vector3.new(2.4, 1.8, 1.8), color = hex("45404A") },
		{ trait = "Fragile", name = "Obsidian mirror", value = 168, size = Vector3.new(1.5, 1.7, 0.4), color = hex("241E30") },
		{ trait = "Treasure", name = "Fire opal", value = 375, size = Vector3.new(1.3, 1.2, 1.3), color = hex("FF5E6E") },
	},
	Underwater = {
		{ trait = "Roll", name = "Rolling sea urchin", value = 12, size = Vector3.new(1.2, 1.1, 1.2), color = hex("5A3A6A") },
		{ trait = "Loud", name = "Ship's horn", value = 27, size = Vector3.new(1.6, 1.2, 1), color = hex("B07A3A") },
		{ trait = "Glow", name = "Lamp fish jar", value = 48, size = Vector3.new(1, 1.6, 1), color = hex("7CF0D8") },
		{ trait = "Heavy", name = "Barnacled safe", value = 92, size = Vector3.new(2.2, 2.2, 2), color = hex("4A5A60") },
		{ trait = "Fragile", name = "Glass conch", value = 168, size = Vector3.new(1.5, 1.2, 1.1), color = hex("BEE8F4") },
		{ trait = "Treasure", name = "Bubble crown", value = 375, size = Vector3.new(1.4, 1.2, 1.4), color = hex("8FD8FF") },
	},
	Moon = {
		{ trait = "Roll", name = "Certified moon cheese", value = 12, size = Vector3.new(1.4, 1.1, 1.4), color = hex("F4D35E"), food = true },
		{ trait = "Loud", name = "Chatty walkie-talkie", value = 26, size = Vector3.new(0.8, 1.7, 0.6), color = hex("E06A2C") },
		{ trait = "Glow", name = "Glow-in-the-dark sock", value = 48, size = Vector3.new(0.8, 1.5, 1.1), color = hex("9CFF8A") },
		{ trait = "Heavy", name = "Weightless anvil", value = 92, size = Vector3.new(2.4, 1.7, 1.3), color = hex("596070") },
		{ trait = "Fragile", name = "Jar of pure silence", value = 170, size = Vector3.new(1.2, 1.8, 1.2), color = hex("CBE6F2") },
		{ trait = "Treasure", name = "The Moon's spare key", value = 370, size = Vector3.new(0.6, 1.9, 1.1), color = hex("D9D4FF") },
	},
	Jungle = {
		{ trait = "Roll", name = "Helmet coconut", value = 12, size = Vector3.new(1.3, 1.3, 1.3), color = hex("7A4E2C"), food = true },
		{ trait = "Loud", name = "Frog whistle", value = 26, size = Vector3.new(0.9, 1, 1.5), color = hex("6FB04A") },
		{ trait = "Glow", name = "Beetle lantern", value = 48, size = Vector3.new(1, 1.6, 1), color = hex("B8E04A") },
		{ trait = "Heavy", name = "Temple doorstop", value = 93, size = Vector3.new(2.2, 2, 2), color = hex("B9A57E") },
		{ trait = "Fragile", name = "Orchid under glass", value = 170, size = Vector3.new(1.2, 1.9, 1.2), color = hex("D9A8E8") },
		{ trait = "Treasure", name = "The golden sloth", value = 375, size = Vector3.new(1.2, 1.8, 1.1), color = hex("FFC933") },
	},
	Pool = {
		{ trait = "Roll", name = "Flowery swim cap", value = 12, size = Vector3.new(1.3, 1.2, 1.3), color = hex("F0685A") },
		{ trait = "Loud", name = "Whistle of the head lifeguard", value = 26, size = Vector3.new(1.8, 0.8, 1.1), color = hex("C9CDD0") },
		{ trait = "Glow", name = "Pool lamp", value = 48, size = Vector3.new(1.3, 1.4, 0.8), color = hex("6FE3C0") },
		{ trait = "Heavy", name = "Brass drain cover", value = 93, size = Vector3.new(2.2, 0.6, 2.2), color = hex("B08030") },
		{ trait = "Fragile", name = "Ice sculpture of a swan", value = 170, size = Vector3.new(1.6, 1.6, 1.5), color = hex("BFE4F8") },
		{ trait = "Treasure", name = "The golden bath duck", value = 372, size = Vector3.new(1.3, 1.9, 1.6), color = hex("FFC933") },
	},
	Arctic = {
		{ trait = "Roll", name = "Perfect snowball", value = 12, size = Vector3.new(1.3, 1.3, 1.3), color = hex("EAF4FA") },
		{ trait = "Loud", name = "Icebreaker bell", value = 27, size = Vector3.new(1.2, 1.5, 1.2), color = hex("B8893C") },
		{ trait = "Glow", name = "Bottled northern light", value = 48, size = Vector3.new(0.9, 1.7, 0.9), color = hex("5FE0B0") },
		{ trait = "Heavy", name = "Fish in an ice block", value = 92, size = Vector3.new(2.4, 1.8, 1.8), color = hex("8FC6E4") },
		{ trait = "Fragile", name = "Unmelted snowflake", value = 165, size = Vector3.new(1.6, 1.6, 0.4), color = hex("D6EEFF") },
		{ trait = "Treasure", name = "Undelivered present", value = 370, size = Vector3.new(1.5, 1.5, 1.5), color = hex("C2362E") },
	},
	Candyland = {
		{ trait = "Roll", name = "Jawbreaker", value = 12, size = Vector3.new(1.3, 1.3, 1.3), color = hex("E8475C") },
		{ trait = "Loud", name = "Shaken lemonade", value = 26, size = Vector3.new(0.9, 1.8, 0.9), color = hex("F4DA4A") },
		{ trait = "Glow", name = "Glowing gummy worm", value = 49, size = Vector3.new(0.6, 0.7, 1.9), color = hex("7CF56A") },
		{ trait = "Heavy", name = "Chocolate anvil", value = 93, size = Vector3.new(2.4, 1.7, 1.3), color = hex("5A3018") },
		{ trait = "Fragile", name = "Spun sugar swan", value = 170, size = Vector3.new(1, 1.7, 1.5), color = hex("FFF0F6") },
		{ trait = "Treasure", name = "Rock candy crown", value = 370, size = Vector3.new(1.6, 1.2, 1.6), color = hex("B79CFF") },
	},
	Castle = {
		{ trait = "Roll", name = "Cannonball", value = 13, size = Vector3.new(1.3, 1.3, 1.3), color = hex("3D4247") },
		{ trait = "Loud", name = "Royal trumpet", value = 28, size = Vector3.new(0.8, 1, 1.7), color = hex("D9A93B") },
		{ trait = "Fragile", name = "Dragon teacup", value = 50, size = Vector3.new(1.4, 1.1, 1.2), color = hex("3F8F7A") },
		{ trait = "Heavy", name = "Drawbridge winch", value = 94, size = Vector3.new(2.5, 1.9, 2), color = hex("7A5B3C") },
		{ trait = "Glow", name = "Knight light", value = 170, size = Vector3.new(1.1, 1.7, 1), color = hex("BFC8CE") },
		{ trait = "Treasure", name = "Crown of overtime", value = 380, size = Vector3.new(1.5, 1.3, 1.5), color = hex("FFCA38") },
	},
	Desert = {
		{ trait = "Roll", name = "Polished tumbleweed", value = 12, size = Vector3.new(1.4, 1.4, 1.4), color = hex("C79A5B") },
		{ trait = "Loud", name = "Rattling canteen", value = 25, size = Vector3.new(1.3, 1.5, 0.7), color = hex("6F7B4E") },
		{ trait = "Fragile", name = "Bottled mirage", value = 50, size = Vector3.new(0.9, 1.6, 0.9), color = hex("9FD9E8") },
		{ trait = "Heavy", name = "Stone camel", value = 95, size = Vector3.new(2.5, 2.2, 1.4), color = hex("D2B07A") },
		{ trait = "Glow", name = "Sun shard", value = 170, size = Vector3.new(1, 1.7, 0.8), color = hex("FFB347") },
		{ trait = "Treasure", name = "Rain receipt", value = 365, size = Vector3.new(1.1, 1.6, 0.6), color = hex("E8DDB8") },
	},
	Farm = {
		{ trait = "Fragile", name = "Unlaid egg", value = 13, size = Vector3.new(1, 1.3, 1), color = hex("F6E3C0"), food = true },
		{ trait = "Loud", name = "Dinner triangle", value = 25, size = Vector3.new(1.5, 1.5, 0.4), color = hex("A9B1B7") },
		{ trait = "Roll", name = "Prize pumpkin", value = 50, size = Vector3.new(1.6, 1.4, 1.6), color = hex("E07B28"), food = true },
		{ trait = "Heavy", name = "Champion hay bale", value = 88, size = Vector3.new(2.5, 1.7, 1.8), color = hex("D9B45A") },
		{ trait = "Glow", name = "Midnight turnip", value = 165, size = Vector3.new(1.2, 1.5, 1.2), color = hex("8E6BD0"), food = true },
		{ trait = "Treasure", name = "Blue ribbon butter", value = 350, size = Vector3.new(1.5, 1.2, 1.1), color = hex("FFE08A"), food = true },
	},
	Cavern = {
		{ trait = "Roll", name = "Round pebble", value = 12, size = Vector3.new(1.2, 1.1, 1.2), color = hex("9A8F86") },
		{ trait = "Loud", name = "Canary whistle", value = 25, size = Vector3.new(0.8, 1.2, 1.4), color = hex("F2C230") },
		{ trait = "Glow", name = "Glowcap mushroom", value = 48, size = Vector3.new(1.3, 1.6, 1.3), color = hex("6FF0C0") },
		{ trait = "Heavy", name = "Lucky lunch boulder", value = 96, size = Vector3.new(2.4, 2, 2), color = hex("8A7A6A") },
		{ trait = "Fragile", name = "Singing crystal", value = 175, size = Vector3.new(1, 1.9, 1), color = hex("B79CFF") },
		{ trait = "Treasure", name = "Unopened geode", value = 380, size = Vector3.new(1.6, 1.4, 1.5), color = hex("7A5BC4") },
	},
	Graveyard = {
		{ trait = "Roll", name = "Marble eyeball", value = 13, size = Vector3.new(1.1, 1.1, 1.1), color = hex("E9EEF0") },
		{ trait = "Loud", name = "Ghost chimes", value = 26, size = Vector3.new(1.1, 1.7, 1.1), color = hex("9FB0BC") },
		{ trait = "Glow", name = "Will-o-wisp jar", value = 50, size = Vector3.new(1, 1.5, 1), color = hex("7FF0D8") },
		{ trait = "Heavy", name = "Stone angel", value = 94, size = Vector3.new(2.2, 2.3, 1.5), color = hex("B9BDB8") },
		{ trait = "Fragile", name = "China skull", value = 170, size = Vector3.new(1.2, 1.2, 1.4), color = hex("F4F1E8") },
		{ trait = "Treasure", name = "Final payslip", value = 400, size = Vector3.new(1.4, 1.6, 0.4), color = hex("D9C27A") },
	},
	Zoo = {
		{ trait = "Roll", name = "Feeding schedule", value = 12, size = Vector3.new(1.8, 0.7, 0.7), color = hex("E8D9B0") },
		{ trait = "Loud", name = "Recording of a peacock", value = 26, size = Vector3.new(1.3, 1, 0.5), color = hex("2F7FA8") },
		{ trait = "Glow", name = "Firefly jar", value = 48, size = Vector3.new(0.9, 1.5, 0.9), color = hex("E8F06A") },
		{ trait = "Heavy", name = "Stone elephant, small", value = 93, size = Vector3.new(1.8, 2.1, 2.2), color = hex("9A968C") },
		{ trait = "Fragile", name = "Ostrich egg", value = 170, size = Vector3.new(1.2, 1.5, 1.2), color = hex("F2E8D0") },
		{ trait = "Treasure", name = "The golden giraffe", value = 375, size = Vector3.new(0.9, 2, 1.1), color = hex("FFC933") },
	},
	ThemePark = {
		{ trait = "Roll", name = "Coconut that never fell", value = 13, size = Vector3.new(1.3, 1.3, 1.3), color = hex("7A4E2E") },
		{ trait = "Loud", name = "Little fairground organ", value = 27, size = Vector3.new(1.7, 1.7, 1), color = hex("B5342C") },
		{ trait = "Glow", name = "Bulb star from the big wheel", value = 50, size = Vector3.new(1.7, 1.7, 0.6), color = hex("FFD36A") },
		{ trait = "Heavy", name = "Bumper of a coaster car", value = 95, size = Vector3.new(2.6, 1.2, 1.3), color = hex("3F8FB5") },
		{ trait = "Fragile", name = "Sugar glass carousel", value = 174, size = Vector3.new(1.5, 2, 1.5), color = hex("F0B4CC") },
		{ trait = "Treasure", name = "The golden season ticket", value = 385, size = Vector3.new(1.8, 1.1, 0.3), color = hex("FFC933") },
	},
	Cruise = {
		{ trait = "Roll", name = "Paper napkin swan", value = 14, size = Vector3.new(1.1, 1.3, 1.3), color = hex("F4F1E8") },
		{ trait = "Loud", name = "Ship's dinner gong", value = 28, size = Vector3.new(1.6, 1.7, 0.6), color = hex("C99B3A") },
		{ trait = "Glow", name = "Port lantern", value = 52, size = Vector3.new(1, 1.7, 1), color = hex("E0483A") },
		{ trait = "Heavy", name = "Anchor, hand luggage size", value = 98, size = Vector3.new(2, 2.4, 0.8), color = hex("3E4A57") },
		{ trait = "Fragile", name = "Ship in a bottle", value = 178, size = Vector3.new(2, 1, 1), color = hex("BFE3EE") },
		{ trait = "Treasure", name = "The captain's golden compass", value = 395, size = Vector3.new(1.5, 0.7, 1.5), color = hex("FFC933") },
	},
} :: { [string]: { any } }

Items.ByRarity = {} :: { [string]: { string } } -- the general ones, sorted, so that every server rolls the same
Items.Own = {} :: { [string]: { string } } -- the six of each place, by rank
Items.Rows = {} :: { [string]: Item } -- all of them by kind
Items.Home = {} :: { [string]: string } -- which place a kind belongs to

local byId: { [string]: Rarity } = {}
for _, rarity in Items.Rarities do
	byId[rarity.id] = rarity
	Items.ByRarity[rarity.id] = {}
end
for kind, row in Items.General do
	Items.Rows[kind] = row
	table.insert(Items.ByRarity[row.rarity], kind)
end
for _, list in Items.ByRarity do
	table.sort(list)
end
for kind, row in Items.Special do
	Items.Rows[kind] = row
end
for place, rows in Items.Places do
	Items.Own[place] = {}
	for rank, row in rows do
		local kind = place .. row.trait
		row.rarity, row.shape = Items.Rarities[rank].id, if row.trait == "Roll" then "Ball" else "Block"
		row.heavy = if row.trait == "Heavy" then true else nil
		Items.Rows[kind], Items.Home[kind], Items.Own[place][rank] = row, place, kind
	end
end

setmetatable(Items.Rows, Rows.meta) -- answers for things that are in no list of ours, see Rows

-- Nil for tools and whatever else has no rarity.
function Items.rarity(kind: string): Rarity?
	local row = Items.Rows[kind]
	return if row then byId[row.rarity] elseif string.sub(kind, 1, 6) == "Trophy" then byId.Epic else nil
end

function Items.rank(kind: string): number
	local rarity = Items.rarity(kind)
	return if rarity then rarity.rank else 0
end

-- How often a general item is found, relative to the others. Those of one rarity share its weight.
function Items.odds(kind: string): number
	local row = Items.General[kind]
	return if row then byId[row.rarity].weight / #Items.ByRarity[row.rarity] else 0
end

-- The chance that a find is one rarity better this deep.
function Items.luck(depth: number): number
	return math.clamp(Items.Finds.step * (depth - 1), 0, Items.Finds.best)
end

local function weighed(random: any, field: string): number
	local total = 0
	for _, rarity in Items.Rarities do
		total += (rarity :: any)[field]
	end
	local roll = random:NextNumber(0, total)
	for rank, rarity in Items.Rarities do
		roll -= (rarity :: any)[field]
		if roll < 0 then
			return rank
		end
	end
	return 1
end

local function light(kind: string): boolean
	return not Items.Rows[kind].heavy
end

-- What really lies there. A caller picked the general item kind. Sometimes it belongs to the place instead, and deeper down it is
-- sometimes one better. index: which find of the contract this is. arms: false when it has to fit into one hand, like the item it replaces.
-- ready: which kinds have a model. Without one a thing never appears, and the next lower one takes its turn.
-- luck: more of that chance, for a crew that knows the place by heart, see Index.
function Items.find(random: any, kind: string, place: string?, depth: number, index: number, arms: boolean, ready: ((string) -> boolean)?, luck: number?): string
	local own = random:NextNumber() < Items.Finds.share or index == Items.Finds.sure
	local better = random:NextNumber() < Items.luck(depth) + (luck or 0)
	local ownRank, pick = weighed(random, "own"), random:NextNumber()
	local row = Items.General[kind]
	if not row then
		return kind
	end
	local function fits(one: string): boolean
		return (arms or light(one)) and (ready == nil or ready(one))
	end
	if own and place and Items.Own[place] then
		for rank = math.min(#Items.Rarities, ownRank + (if better then 1 else 0)), 1, -1 do
			local one = Items.Own[place][rank]
			if fits(one) then
				return one
			end
		end
	end
	local rank = byId[row.rarity].rank
	if not better and fits(kind) then
		return kind
	end
	for at = math.min(#Items.Rarities, rank + (if better then 1 else 0)), 1, -1 do
		local list = {}
		for _, one in Items.ByRarity[Items.Rarities[at].id] do
			if fits(one) then
				table.insert(list, one)
			end
		end
		if #list > 0 then
			return list[math.min(#list, 1 + math.floor(pick * #list))]
		end
	end
	return kind
end

local function light255(share: number): number
	return if share <= 0.03928 then share / 12.92 else ((share + 0.055) / 1.055) ^ 2.4
end

-- How well two colours can be told apart, 1 to 21. Text needs 4.5.
function Items.contrast(a: Color3, b: Color3): number
	local function bright(color: Color3): number
		return 0.2126 * light255(color.R) + 0.7152 * light255(color.G) + 0.0722 * light255(color.B)
	end
	local x, y = bright(a), bright(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end

local PAPER = hex("EFE6D2")
local inks: { [string]: Color3 } = {}

-- The same colour, dark enough to be read on company paper.
function Items.ink(color: Color3): Color3
	local key = color:ToHex()
	if not inks[key] then
		local ink = color
		for _ = 1, 40 do
			if Items.contrast(ink, PAPER) >= 4.6 then
				break
			end
			ink = ink:Lerp(Color3.new(), 0.06)
		end
		inks[key] = ink
	end
	return inks[key]
end

return Items
