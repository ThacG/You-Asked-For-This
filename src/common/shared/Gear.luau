--!strict
-- Active items and abilities: all thirty of them, with every number somebody might want to change. The plan is section 18 of
-- docs/plans/BIG_UPDATE.md. Bought once with game money and then owned, each can be improved twice. Never for Robux.
-- An item has uses, which are full again in the next contract, an ability has a waiting time. A strong ability has uses as well, and only
-- what is stronger than everything else has run: so many in a whole run. How rare something is says nothing about that (Thac, 2 January 2027).
-- Two items and one ability come along, a
-- second ability from level 20, see Shop.Fits. Shop sells them, src/run/server/Gears says what they do.
-- ready: it works, and everybody can see it. All others are only shown in Studio, as coming soon.
export type Grade = {
	price: number, level: number, -- of this grade: 1 is the thing itself, 2 and 3 are its improvements
	words: string, -- what this grade does, on one line
	uses: number?, -- for each contract
	run: number?, -- for the whole run
	wait: number?, -- abilities: seconds from one use to the next. Items: the short breath between two
	[string]: any, -- the numbers of its own rules
}
export type Row = { id: string, kind: "Item" | "Ability", name: string, text: string, color: string, rarity: string, ready: boolean, aims: boolean?, early: boolean?, grades: { Grade } }

local Gear = {}

Gear.Breath = 1 -- seconds between two uses of an item that says nothing else

-- One of Items.Rarities. It tells how special something is and how it is come by, never how often it can be used.
Gear.Rarity = {
	BubbleWrap = "Common", GlueBottle = "Common", GrapplingStapler = "Uncommon", DeskFan = "Uncommon", InflatableBoss = "Rare",
	LetterOpener = "Epic", EmergencySlide = "Rare", RevolvingDoors = "Epic", CompanyMagnet = "Epic", StaplerScroll = "Legendary",
	TripleEspresso = "Common", StaffEntrance = "Epic", ImmortalityClause = "Mythic", Termination = "Mythic", Overtime = "Common",
	Stamp = "Uncommon", PaperStorm = "Uncommon", SwapShift = "Rare", GoingUp = "Uncommon", FireDrill = "Rare",
	HundredHits = "Epic", CtrlZ = "Rare", FinalDeadline = "Legendary", LunchBreak = "Legendary", Promotion = "Mythic",
	PersonalSpace = "Rare", StickyNote = "Rare", FirmHandshake = "Epic", OutOfOffice = "Epic", ConflictOfInterest = "Legendary",
} :: { [string]: string }

local function item(id: string, name: string, text: string, color: string, grades: { Grade }, aims: boolean?): Row
	return { id = id, kind = "Item", name = name, text = text, color = color, rarity = Gear.Rarity[id], ready = true, aims = aims, grades = grades }
end
local function ability(id: string, name: string, text: string, color: string, grades: { Grade }, aims: boolean?): Row
	return { id = id, kind = "Ability", name = name, text = text, color = color, rarity = Gear.Rarity[id], ready = true, aims = aims, grades = grades }
end
-- Not built yet. Its levels and prices are a proposal: an improvement costs twice and four times as much, 8 and 20 levels later.
local function soon(kind: "Item" | "Ability", id: string, name: string, level: number, price: number, count: { number }, text: string, words: { string }, limit: { uses: { number }?, run: number? }?, numbers: { [string]: number | { number } }?): Row
	local grades: { Grade } = {}
	for i = 1, 3 do
		local grade: Grade = { price = price * 2 ^ (i - 1), level = level + ({ 0, 8, 20 })[i], words = words[i] }
		grade[if kind == "Item" then "uses" else "wait"] = count[i]
		if limit then
			grade.uses, grade.run = if limit.uses then limit.uses[i] else grade.uses, limit.run
		end
		for name, value in numbers or {} do
			grade[name] = if type(value) == "table" then value[i] else value
		end
		grades[i] = grade
	end
	return { id = id, kind = kind, name = name, text = text, color = "C9CDD2", rarity = Gear.Rarity[id], ready = false, grades = grades }
end

Gear.List = {
	-- reach: how far away a colleague may be. lasts: seconds the wrap holds. hits: how many blows it takes. near, flat: what stands this close to the pop is stunned for so long
	item("BubbleWrap", "Bubble wrap", "Wrap yourself or a colleague. The next hit only goes pop.", "BFE4FF", {
		{ price = 250, level = 2, uses = 2, words = "2 sheets, one hit each", reach = 12, lasts = 60, hits = 1, near = 9, flat = 1.5 },
		{ price = 700, level = 9, uses = 3, words = "3 sheets, lasts longer", reach = 16, lasts = 90, hits = 1, near = 10, flat = 2 },
		{ price = 2200, level = 21, uses = 3, words = "3 sheets, two hits each", reach = 20, lasts = 120, hits = 2, near = 12, flat = 2.5 },
	}, true),
	-- range: how far it flies. lands: seconds until it is there. radius: of the puddle. lasts: seconds it lies there. hold: seconds a small monster stands still, large ones less. mate: the same for people
	item("GlueBottle", "Glue bottle", "A puddle that holds whatever steps in.", "FFE3A6", {
		{ price = 600, level = 6, uses = 2, wait = 1.5, words = "2 puddles, 9 studs wide", range = 30, lands = 0.45, radius = 4.5, lasts = 25, hold = 4, mate = 1.2 },
		{ price = 1200, level = 14, uses = 3, wait = 1.5, words = "3 puddles, 12 studs wide", range = 34, lands = 0.45, radius = 6, lasts = 30, hold = 5, mate = 1.2 },
		{ price = 2400, level = 26, uses = 4, wait = 1.5, words = "4 puddles, 16 studs wide", range = 38, lands = 0.45, radius = 8, lasts = 35, hold = 6, mate = 1.2 },
	}, true),
	-- range: how far the chain flies. speed: studs a second on the way. trip: seconds a small monster stumbles when it is hit
	item("GrapplingStapler", "Grappling stapler", "Pulls you to a wall or a ledge, and light things to you.", "FF8A3C", {
		{ price = 1200, level = 10, uses = 5, wait = 1.5, words = "5 clips, 45 studs", range = 45, speed = 60, trip = 1.2 },
		{ price = 2600, level = 19, uses = 7, wait = 1.2, words = "7 clips, 60 studs", range = 60, speed = 68, trip = 1.6 },
		{ price = 5500, level = 31, uses = 9, wait = 1, words = "9 clips, 75 studs", range = 75, speed = 76, trip = 2 },
	}, true),
	-- range: how far away it can stand. begins: seconds from the press until it blows. lasts: seconds of wind. long: studs it reaches. wide: degrees to either side. push: studs a second right in front of it
	item("DeskFan", "Desk fan", "Blows light loot and small monsters away, and whoever jumps.", "FF8A3C", {
		{ price = 1700, level = 14, uses = 2, wait = 1.5, words = "2 fans, 24 studs of wind", range = 12, begins = 0.6, lasts = 10, long = 24, wide = 20, push = 13, radius = 2 },
		{ price = 3400, level = 22, uses = 3, wait = 1.5, words = "3 fans, 28 studs of wind", range = 12, begins = 0.6, lasts = 12, long = 28, wide = 20, push = 15, radius = 2 },
		{ price = 6800, level = 34, uses = 3, wait = 1.5, words = "3 fans, stronger wind", range = 12, begins = 0.6, lasts = 14, long = 34, wide = 20, push = 19, radius = 2 },
	}, true),
	-- range: how far away he can stand. begins: seconds until he is full size. lasts: seconds until he bursts, less when many talk to him. hears: who comes over. push: how far the bang reaches. daze: seconds a small monster lies there
	item("InflatableBoss", "Inflatable boss", "Monsters argue with him until he bursts.", "FF8A3C", {
		{ price = 2300, level = 18, uses = 1, wait = 2, words = "1 boss, heard for 34 studs", range = 20, begins = 0.95, lasts = 7, hears = 34, push = 16, daze = 2, radius = 6 },
		{ price = 4600, level = 26, uses = 2, wait = 2, words = "2 bosses, heard for 40 studs", range = 20, begins = 0.95, lasts = 7.5, hears = 40, push = 18, daze = 2.3, radius = 6 },
		{ price = 9200, level = 38, uses = 2, wait = 2, words = "2 bosses, louder bang", range = 20, begins = 0.95, lasts = 8.5, hears = 46, push = 22, daze = 2.8, radius = 6 },
	}, true),
	-- begins: seconds from the press to the swing. flies: seconds for the whole way. long, wide: studs. daze: seconds a small monster lies there
	item("LetterOpener", "Letter opener of legend", "One swing, and whatever is in its way opens like a letter.", "FFF1D2", {
		{ price = 3000, level = 20, uses = 1, wait = 3, words = "1 swing, 40 studs", begins = 0.35, flies = 0.5, long = 40, wide = 12, daze = 2.5 },
		{ price = 6000, level = 28, uses = 2, wait = 3, words = "2 swings, 44 studs", begins = 0.35, flies = 0.5, long = 44, wide = 12, daze = 2.5 },
		{ price = 12000, level = 40, uses = 3, wait = 3, words = "3 swings, 50 studs", begins = 0.35, flies = 0.5, long = 50, wide = 13, daze = 3 },
	}),
	-- range: how long it is at most. begins: seconds until it holds somebody. lasts: seconds it has air. slide: studs a second downhill. daze: seconds a small monster lies there that slips on it
	item("EmergencySlide", "Emergency slide", "A bridge, a ramp or a way down, 30 studs long.", "FF8A3C", {
		{ price = 3400, level = 24, uses = 2, wait = 2, words = "2 slides, 30 studs", range = 30, begins = 0.8, lasts = 20, slide = 36, daze = 1.8 },
		{ price = 6800, level = 32, uses = 3, wait = 2, words = "3 slides, 30 studs", range = 30, begins = 0.8, lasts = 25, slide = 36, daze = 1.8 },
		{ price = 13600, level = 44, uses = 3, wait = 2, words = "3 slides, 40 studs", range = 40, begins = 0.8, lasts = 30, slide = 40, daze = 2.2 },
	}, true),
	-- range: how far away the one may stand. begins: seconds until they turn. lasts: seconds they do. daze: seconds a monster is dizzy. after: from how far away those follow who are chasing somebody
	item("RevolvingDoors", "Revolving doors", "In through one wall, out of the other. Monsters too.", "8A5CF0", {
		{ price = 5000, level = 30, uses = 1, wait = 2, words = "1 pair, 60 studs", range = 60, begins = 0.72, lasts = 25, daze = 1.6, after = 40, radius = 3.7 },
		{ price = 10000, level = 38, uses = 2, wait = 2, words = "2 pairs, 70 studs", range = 70, begins = 0.72, lasts = 30, daze = 2, after = 40, radius = 3.7 },
		{ price = 20000, level = 50, uses = 3, wait = 2, words = "3 pairs, 80 studs", range = 80, begins = 0.72, lasts = 35, daze = 2.4, after = 40, radius = 3.7 },
	}, true),
	-- begins: seconds until it pulls. radius: how far, in the same room. daze: seconds a robot lies there that was dragged along
	item("CompanyMagnet", "Company magnet", "Calls all loot in the room, and every robot.", "E5392B", {
		{ price = 8000, level = 40, uses = 1, wait = 5, words = "1 pull, 45 studs", begins = 1, radius = 45, daze = 4 },
		{ price = 16000, level = 48, uses = 2, wait = 5, words = "2 pulls, 50 studs", begins = 1, radius = 50, daze = 4.5 },
		{ price = 32000, level = 60, uses = 3, wait = 5, words = "3 pulls, 60 studs", begins = 1, radius = 60, daze = 5 },
	}),
	-- begins: seconds until the staples come. radius: how far. hold: seconds a small monster is nailed down by its shadow, large ones half of that. staples: those that hold nobody
	item("StaplerScroll", "Forbidden stapler scroll", "Giant staples nail every shadow near you to the floor.", "FF7A1A", {
		{ price = 11000, level = 45, uses = 1, wait = 6, words = "1 scroll, holds 6 seconds", begins = 1.4, radius = 24, hold = 6, staples = 9 },
		{ price = 22000, level = 53, uses = 2, wait = 6, words = "2 scrolls, holds 6 seconds", begins = 1.4, radius = 24, hold = 6, staples = 9 },
		{ price = 44000, level = 65, uses = 2, wait = 6, words = "2 scrolls, wider, 7 seconds", begins = 1.4, radius = 32, hold = 7, staples = 13 },
	}),
	-- begins: seconds until the cup is empty. lasts, pants: seconds of running and of yawning. fast, slow: what that does to every speed
	item("TripleEspresso", "Triple espresso", "Fast and never out of breath. Then you yawn.", "C8741E", {
		{ price = 1400, level = 12, uses = 1, wait = 19, words = "1 cup, 15 seconds", begins = 0.9, lasts = 15, pants = 6, fast = 1.3, slow = 0.7 },
		{ price = 2800, level = 20, uses = 2, wait = 19, words = "2 cups, 15 seconds", begins = 0.9, lasts = 15, pants = 5, fast = 1.3, slow = 0.7 },
		{ price = 5600, level = 32, uses = 2, wait = 19, words = "2 cups, 18 seconds", begins = 0.9, lasts = 18, pants = 4, fast = 1.3, slow = 0.7 },
	}),
	-- begins: seconds until both doors open. lasts: how long they stay open. daze, after: for monsters, as for the revolving doors
	item("StaffEntrance", "Staff entrance", "A door right beside the capsule, for everybody. Everybody.", "9AA0A8", {
		{ price = 7000, level = 36, uses = 1, wait = 2, words = "1 door, 10 seconds", begins = 2, lasts = 10, daze = 1.2, after = 40 },
		{ price = 14000, level = 44, uses = 1, wait = 2, words = "1 door, 12 seconds", begins = 2, lasts = 12, daze = 1.6, after = 40 },
		{ price = 28000, level = 56, uses = 2, wait = 2, words = "2 doors, 14 seconds", begins = 2, lasts = 14, daze = 2, after = 40 },
	}),
	-- works by itself. begins: seconds everything stands still. lasts: of the wings. radius: who stumbles back
	item("ImmortalityClause", "Immortality clause", "Small print. When you go down, it puts you back up.", "FF8A1E", {
		{ price = 14000, level = 48, uses = 1, run = 1, words = "20 seconds of wings", begins = 1, lasts = 20, pants = 0, fast = 1.2, slow = 1, radius = 12 },
		{ price = 28000, level = 56, uses = 1, run = 1, words = "25 seconds of wings", begins = 1, lasts = 25, pants = 0, fast = 1.2, slow = 1, radius = 12 },
		{ price = 56000, level = 68, uses = 1, run = 1, words = "30 seconds of wings", begins = 1, lasts = 30, pants = 0, fast = 1.2, slow = 1, radius = 12 },
	}),
	-- lasts: seconds from the signature until somebody packs. form: seconds to write a name. pause: of those, from the end of the clock until it walks
	item("Termination", "Notice of termination", "Write a name on it. Soon after, somebody packs their desk.", "9A72FF", {
		{ price = 16000, level = 50, uses = 1, run = 1, words = "1 letter in a run, 40 seconds", lasts = 40, form = 15, pause = 3 },
		{ price = 32000, level = 58, uses = 1, run = 1, words = "It takes 34 seconds", lasts = 34, form = 15, pause = 3 },
		{ price = 64000, level = 70, uses = 1, run = 1, words = "It takes 28 seconds", lasts = 28, form = 15, pause = 3 },
	}),

	-- begins: seconds from the press until it starts. lasts, pants: seconds of running and of catching breath. fast, slow: what that does to every speed
	ability("Overtime", "Overtime", "Run like mad. Then pay it back, breathing heavily.", "FF8A3C", {
		{ price = 400, level = 3, wait = 45, words = "6 seconds of running", begins = 0.35, lasts = 6, pants = 4, fast = 1.6, slow = 0.55 },
		{ price = 1000, level = 11, wait = 40, words = "7 seconds, back sooner", begins = 0.35, lasts = 7, pants = 4, fast = 1.65, slow = 0.55 },
		{ price = 2800, level = 23, wait = 35, words = "8 seconds, less panting", begins = 0.35, lasts = 8, pants = 3, fast = 1.7, slow = 0.6 },
	}),
	-- range: how far away. radius: how wide. lands: seconds until it comes down. flat: seconds a monster lies there, and giant for how long the tall ones lose their step
	ability("Stamp", "Stamp of approval", "A house-sized stamp lands where you look. Approved.", "B08CFF", {
		{ price = 900, level = 8, wait = 50, words = "14 studs wide", range = 45, radius = 7, lands = 0.9, flat = 3.5, giant = 1 },
		{ price = 2000, level = 17, wait = 45, words = "16 studs wide, longer flat", range = 52, radius = 8, lands = 0.9, flat = 4.5, giant = 1.2 },
		{ price = 4500, level = 29, wait = 38, words = "19 studs wide, much longer", range = 60, radius = 9.5, lands = 0.9, flat = 5.5, giant = 1.5 },
	}, true),
	-- begins: seconds from the press until nobody sees them any more. lasts: seconds that stays so
	ability("PaperStorm", "Paper storm", "Paper whirls around you. Nobody sees who is inside.", "FFF1D2", {
		{ price = 1500, level = 12, wait = 55, words = "5 seconds hidden", begins = 0.6, lasts = 5 },
		{ price = 3000, level = 20, wait = 50, words = "6 seconds hidden", begins = 0.6, lasts = 6 },
		{ price = 6000, level = 32, wait = 45, words = "7 seconds hidden", begins = 0.6, lasts = 7 },
	}),
	-- range: how far away. begins: seconds from the press until they trade places. daze: seconds in which a monster has to find out where it is
	ability("SwapShift", "Swap shift", "You and whoever you look at trade places.", "8A5CF0", {
		{ price = 2000, level = 16, wait = 50, words = "40 studs", range = 40, begins = 0.45, daze = 1.2 },
		{ price = 4000, level = 24, wait = 45, words = "50 studs", range = 50, begins = 0.45, daze = 1.5 },
		{ price = 8000, level = 36, wait = 38, words = "60 studs, longer confusion", range = 60, begins = 0.45, daze = 2 },
	}),
	-- begins: seconds from the press until it comes out of the floor. lasts: seconds from there until it sinks. high: studs, less under a low ceiling
	ability("GoingUp", "Going up", "A lift shoots out of the floor under you.", "F7DDBA", {
		{ price = 3000, level = 22, wait = 55, words = "16 studs up", begins = 0.7, lasts = 6.3, high = 16 },
		{ price = 6000, level = 30, wait = 50, words = "20 studs up", begins = 0.7, lasts = 6.8, high = 20 },
		{ price = 12000, level = 42, wait = 45, words = "24 studs up", begins = 0.7, lasts = 7.3, high = 24 },
	}),
	-- begins: seconds from the press to the blow. radius: how far it is felt. daze: seconds a small monster lies there, and giant for how long the tall ones lose their step
	ability("PersonalSpace", "Personal space", "Lift a hand, and everything keeps its distance.", "9CCBF2", {
		{ price = 3800, level = 26, wait = 70, words = "26 studs", begins = 0.85, radius = 26, daze = 2, giant = 1.5 },
		{ price = 7600, level = 34, wait = 62, words = "30 studs", begins = 0.85, radius = 30, daze = 2, giant = 1.5 },
		{ price = 15200, level = 46, wait = 55, words = "34 studs", begins = 0.85, radius = 34, daze = 2.5, giant = 2 },
	}),
	-- begins: seconds until the bell. lasts: how long it rains and everything leaves. radius: of the rain
	ability("FireDrill", "Fire drill", "Every monster around leaves the building in good order.", "D9402E", {
		{ price = 4200, level = 28, wait = 90, words = "40 studs, 5 seconds", begins = 0.8, lasts = 5, radius = 40 },
		{ price = 8400, level = 36, wait = 80, words = "50 studs, 6 seconds", begins = 0.8, lasts = 6, radius = 50 },
		{ price = 16800, level = 48, wait = 70, words = "60 studs, 7 seconds", begins = 0.8, lasts = 7, radius = 60 },
	}),
	-- range: how far it reaches. count: how many places somebody is at. daze: how long what was hit lies there, giant: how long a giant reels
	ability("HundredHits", "Hundred-hit shift", "Everywhere at once. All the hits land at the end.", "6B3FD4", {
		{ price = 6000, level = 32, wait = 80, words = "4 monsters", begins = 2.45, range = 40, count = 4, daze = 3, giant = 2 },
		{ price = 12000, level = 40, wait = 72, words = "5 monsters", begins = 2.45, range = 40, count = 5, daze = 3.5, giant = 2 },
		{ price = 24000, level = 52, wait = 64, words = "6 monsters", begins = 2.45, range = 40, count = 6, daze = 4, giant = 2.5 },
	}),
	-- count: how many may hang at once. range: how far away a note may be. begins: seconds from the press to the jump. Only the jump has to wait, never a new note
	ability("StickyNote", "Sticky note", "Stick one somewhere. Press again, and there you are.", "FFD21F", {
		{ price = 6500, level = 34, wait = 24, words = "2 notes, 120 studs", count = 2, range = 120, begins = 0.4 },
		{ price = 13000, level = 42, wait = 22, words = "3 notes, 120 studs", count = 3, range = 120, begins = 0.4 },
		{ price = 26000, level = 54, wait = 20, words = "3 notes, back sooner", count = 3, range = 120, begins = 0.4 },
	}, true),
	-- back: so many seconds. Health comes back too, and what has fallen out of the pockets since
	ability("CtrlZ", "Ctrl+Z", "Back to where you were, with the health you had.", "4FA8F5", {
		{ price = 7000, level = 36, wait = 75, words = "5 seconds back", back = 5, begins = 0.6 },
		{ price = 14000, level = 44, wait = 68, words = "6 seconds back", back = 6, begins = 0.6 },
		{ price = 28000, level = 56, wait = 60, words = "8 seconds back", back = 8, begins = 0.6 },
	}),
	-- begins: seconds from the press to the punch. long, wide: studs of wind. daze: seconds the one lies there who took all of it, the others less. giant: as above
	ability("FirmHandshake", "Firm handshake", "One straight punch. The air does the rest.", "FFF1D2", {
		{ price = 8000, level = 38, wait = 95, words = "60 studs", begins = 0.95, long = 60, wide = 14, daze = 5, giant = 2 },
		{ price = 16000, level = 46, wait = 88, words = "80 studs", begins = 0.95, long = 80, wide = 14, daze = 5, giant = 2 },
		{ price = 32000, level = 56, wait = 80, words = "110 studs", begins = 0.95, long = 110, wide = 14, daze = 6, giant = 2.5 },
	}),
	-- steps: seconds of charging until each of the three sizes. width, throws: studs for each of them. giant: as above
	ability("FinalDeadline", "Final deadline", "Hold it, let go, and mind the wall.", "FF8A3C", {
		{ price = 10000, level = 42, wait = 100, uses = 2, words = "40 studs", range = 40, steps = { 0.6, 1.5, 2.5 }, width = { 4, 7, 10 }, throws = { 18, 26, 34 }, daze = 5, giant = 2.5 },
		{ price = 20000, level = 50, wait = 90, uses = 2, words = "60 studs", range = 60, steps = { 0.6, 1.5, 2.5 }, width = { 4, 7, 10 }, throws = { 18, 26, 34 }, daze = 5, giant = 2.5 },
		{ price = 40000, level = 62, wait = 80, uses = 3, words = "The whole map", range = 400, steps = { 0.6, 1.5, 2.5 }, width = { 4, 7, 10 }, throws = { 18, 26, 34 }, daze = 6, giant = 3 },
	}),
	-- lasts: seconds somebody is only light. range: from how far away one light thing comes along into the drawer
	ability("OutOfOffice", "Out of office", "Nothing can touch you. You cannot touch anything either.", "2A8CFF", {
		{ price = 11500, level = 44, wait = 85, words = "4 seconds, through walls", begins = 0.6, lasts = 4, range = 30 },
		{ price = 23000, level = 52, wait = 78, words = "5 seconds, through walls", begins = 0.6, lasts = 5, range = 30 },
		{ price = 46000, level = 64, wait = 70, words = "6 seconds, through walls", begins = 0.6, lasts = 6, range = 30 },
	}),
	ability("LunchBreak", "Lunch break", "Stop time within 32 studs. Shove somebody while they wait.", "E6B859", {
		{ price = 12500, level = 46, wait = 110, uses = 2, words = "4 seconds, twice", range = 32, begins = 1.5, lasts = 4 },
		{ price = 25000, level = 52, wait = 100, uses = 2, words = "5 seconds, twice", range = 32, begins = 1.5, lasts = 5 },
		{ price = 50000, level = 58, wait = 90, uses = 3, words = "6 seconds, three times", range = 32, begins = 1.5, lasts = 6 },
	}),
	-- begins: seconds until the ball rolls, still: from when on somebody stands, free: how long after that. lasts: seconds a monster is gone. giant: as above
	ability("ConflictOfInterest", "Conflict of interest", "Approved and declined at once. What it touches is gone.", "A03CFF", {
		{ price = 14000, level = 48, wait = 130, uses = 2, words = "9 studs wide", begins = 1.9, still = 1.4, free = 1.15, width = 9, range = 90, speed = 40, lasts = 20, giant = 6 },
		{ price = 28000, level = 56, wait = 120, uses = 2, words = "11 studs wide", begins = 1.9, still = 1.4, free = 1.15, width = 11, range = 90, speed = 40, lasts = 20, giant = 6 },
		{ price = 56000, level = 68, wait = 110, uses = 3, words = "13 studs wide, three times", begins = 1.9, still = 1.4, free = 1.15, width = 13, range = 90, speed = 40, lasts = 20, giant = 6 },
	}),
	-- size: how many times as tall, as far as the roof allows. stride: studs from one step to the next, for somebody of normal size
	ability("Promotion", "Promotion", "For a few seconds you are the big one.", "D9A441", {
		{ price = 15000, level = 50, wait = 120, uses = 1, words = "8 seconds", begins = 1, lasts = 8, shrink = 1.5, size = 6, stride = 2.8, flat = 3 },
		{ price = 30000, level = 58, wait = 110, uses = 2, words = "9 seconds, twice", begins = 1, lasts = 9, shrink = 1.5, size = 6, stride = 2.8, flat = 3 },
		{ price = 60000, level = 70, wait = 100, uses = 2, words = "10 seconds, twice", begins = 1, lasts = 10, shrink = 1.5, size = 6, stride = 2.8, flat = 3 },
	}),
} :: { Row }

Gear.Rows = {} :: { [string]: Row }
for _, row in Gear.List do
	Gear.Rows[row.id] = row
end

Gear.Rows.FinalDeadline.early = true -- the second press lets go
Gear.Rows.StickyNote.early = true -- a new note can go up while the jump still waits

function Gear.get(id: any): Row?
	return if type(id) == "string" then Gear.Rows[id] else nil
end

-- The numbers of a thing in this grade. More than there are is the best one, so a grade that is taken out again hurts nobody.
function Gear.grade(id: any, grade: number): Grade?
	local row = Gear.get(id)
	return if row and grade >= 1 then row.grades[math.min(math.floor(grade), #row.grades)] else nil
end

-- Seconds until it works again.
function Gear.wait(id: string, grade: number): number
	local now = Gear.grade(id, grade)
	return now and now.wait or Gear.Breath
end

return Gear
