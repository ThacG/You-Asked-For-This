--!strict
-- What loot does besides being worth something: one row for every kind, with its habit in numbers and words. LootLifeService runs them all,
-- LootLifeController shows them, ToolController has the button. docs/plans/LOOT.md says why. A new kind needs nothing but a row here.
-- Everything a use costs is written here, and the price on the label follows. Nothing here hurts a player or takes everything at once.
local LootLife = {}

export type Use = {
	word: string, -- on the button
	uses: number, wait: number, -- uses: 0 is without end. wait: seconds until the next one
	cost: number, -- share of its value that each use takes away
	gone: boolean?, -- nothing is left after the last one
	loud: number?, ahead: number?, -- how far it is heard, and how many studs in front of you that is
	later: { after: number, loud: number, stays: boolean?, sound: string }?, -- and once more: where you are then, or where it was when it stays
	energy: number?, self: number?, heal: number?, reach: number?, -- for you and everybody this near. self: your own share of the energy
	air: number?, -- seconds under water
	lose: boolean?, hide: number?, -- whoever hunts you forgets you. hide: and does not see you for so long, as long as you stand still
	far: number?, bait: boolean?, -- it leaves your hands and lies so far ahead
	bowl: number?, trip: number?, -- what hunts stumbles: the first one in a straight line this long, or everybody within trip
	slick: { far: number, radius: number, lasts: number }?, -- a slippery floor: the first hunter falls, colleagues slide
	lull: { reach: number, lasts: number }?, push: number?, -- hunters wait, or are driven back
	shows: number?, hunters: boolean?, -- the best thing within so many studs sparkles, and whatever hunts there
	reel: { reach: number, count: number }?, -- loose things come to you
	grows: number?, -- share of its value that it gains
	lighter: number?, -- so much faster with it in your arms, for each use
	sound: string, show: string?, -- what everybody near hears and sees: Confetti, Sparkle, Heal, Punch
}
export type Row = {
	line: string, -- for the index
	hint: string?, -- on the prompt, for whatever has a habit without a button
	use: Use?,
	squeak: { every: number, loud: number, sound: string }?, -- with every few steps, unless you sneak
	warm: { most: number, after: number }?, -- shines further the longer somebody holds it
	ages: { every: number, share: number, loud: number }?, -- worth more the longer somebody carries it, and it smells
	near: { reach: number, every: number, sound: string }?, -- says when something hunts nearby
	rings: { reach: number, share: number, loud: number }?, -- worth more for everything that is picked up near it
	follows: { after: number, far: number, most: number }?, -- left behind, it comes after you
	pace: number?, glides: boolean?, wade: boolean?, anchor: boolean?, -- what it does to your legs
	rest: { reach: number, energy: number }?, -- put down: colleagues get their breath back beside it
	guard: { reach: number, lasts: number, again: number, most: number }?, -- put down: whatever hunts stops in front of it
	stumble: { reach: number, lasts: number, again: number, most: number }?, -- put down: whatever hunts falls over it
	decoy: { loud: number, every: number, lasts: number, again: number, sound: string }?, -- put down: it calls them over
}

LootLife.Most = 10 -- how often in its life a thing can gain value by itself
LootLife.Apart = 0.4 -- seconds between two presses of anybody
LootLife.Dear = 25 -- a press that costs this much asks once more, see ToolController

LootLife.Rows = {
	-- Found anywhere
	Coupons = { line = "Throw them, and nobody finds you.", use = { word = "SCATTER", uses = 1, wait = 1, cost = 1, gone = true, lose = true, loud = 40, sound = "PageFlip1", show = "Confetti" } },
	Stapler = { line = "Leave it behind. It hops after you.", hint = "Pick up, it gets attached", follows = { after = 6, far = 12, most = 3 } },
	Beans = { line = "Lunch now. Burp later, loudly.", use = { word = "EAT", uses = 1, wait = 1, cost = 1, gone = true, energy = 1, later = { after = 6, loud = 90, sound = "PeakBurp" }, sound = "SnackCrunch" } },
	Mug = { line = "Three sips. Every sip costs.", use = { word = "SIP", uses = 3, wait = 2, cost = 0.25, energy = 0.5, sound = "WhaleSlurp" } },
	Fish = { line = "Throw it. Hungry things follow.", use = { word = "THROW", uses = 3, wait = 1, cost = 0.15, far = 24, bait = true, loud = 60, sound = "SlimeSplat" } },
	Pizza = { line = "Four slices, for everybody near.", use = { word = "SHARE", uses = 4, wait = 2, cost = 0.2, energy = 0.4, reach = 8, sound = "SnackCrunch" } },
	Plant = { line = "Stand still and be a plant.", use = { word = "HIDE", uses = 3, wait = 12, cost = 0.1, lose = true, hide = 6, sound = "PlantGrow" } },
	Cheese = { line = "Older is better. And smellier.", hint = "Pick up, it ripens", ages = { every = 12, share = 0.05, loud = 40 } },
	WetSign = { line = "Now the floor is wet, too.", use = { word = "PUT UP", uses = 3, wait = 2, cost = 0.1, far = 4, slick = { far = 4, radius = 5, lasts = 20 }, sound = "ProblemSplash" } },
	Plush = { line = "A hug helps. It squeaks.", use = { word = "HUG", uses = 3, wait = 4, cost = 0.1, heal = 10, loud = 70, sound = "RabbitSqueak", show = "Heal" } },
	Poster = { line = "Hold it up. Colleagues run again.", use = { word = "INSPIRE", uses = 3, wait = 6, cost = 0.1, energy = 1, self = 0.5, reach = 20, loud = 50, sound = "CheerPop", show = "Sparkle" } },
	LavaLamp = { line = "Shines further the longer you hold it.", hint = "Pick up and warm up", warm = { most = 26, after = 30 } },
	Pineapple = { line = "Nine pins, one monster.", use = { word = "BOWL", uses = 3, wait = 1, cost = 0.2, far = 24, bowl = 24, loud = 60, sound = "SnowRoll" } },
	ReplyAll = { line = "It rings over there. Then here.", use = { word = "PRESS", uses = 4, wait = 8, cost = 0.1, loud = 135, ahead = 45, later = { after = 5, loud = 110, sound = "OfferChime" }, sound = "OfferChime" } },
	Cake = { line = "Four pieces. Good for bruises.", use = { word = "SHARE", uses = 4, wait = 2, cost = 0.2, heal = 15, reach = 8, sound = "SnackCrunch", show = "Heal" } },
	Briefcase = { line = "Only quiet when you sneak.", hint = "Pick up, it squeaks", squeak = { every = 3, loud = 45, sound = "RabbitSqueak" } },
	Suggestions = { line = "One note says where the good stuff is.", use = { word = "READ", uses = 3, wait = 5, cost = 0.1, shows = 70, sound = "PageFlip2" } },
	Meat = { line = "Growls when something is near.", hint = "Lift, it may growl", near = { reach = 45, every = 6, sound = "DogWhine" } },
	Register = { line = "Cha-ching for every find beside it.", hint = "Lift, it likes company", rings = { reach = 14, share = 0.04, loud = 60 } },
	Coffee = { line = "A round for everybody. Smells far.", use = { word = "POUR", uses = 0, wait = 25, cost = 0, energy = 1, reach = 10, loud = 60, sound = "PeakSteam" } },
	Parachute = { line = "Hold it and fall slowly.", hint = "Pick up, fall slowly", glides = true },
	Parking = { line = "Put it down. Monsters read the sign.", hint = "Lift, or park it", guard = { reach = 7, lasts = 2.5, again = 8, most = 4 } },
	Printer = { line = "Prints money. Everybody hears it.", use = { word = "PRINT", uses = 10, wait = 3, cost = 0, grows = 0.03, loud = 110, sound = "PhotoPrint" } },
	Weekend = { line = "Open it, and monsters take time off.", use = { word = "OPEN", uses = 1, wait = 1, cost = 0.5, lull = { reach = 30, lasts = 6 }, sound = "WhaleAhh", show = "Confetti" } },

	-- The epic one of each place
	SupermarketHeavy = { line = "Roll a tin down the aisle.", use = { word = "ROLL", uses = 4, wait = 2, cost = 0.08, bowl = 26, loud = 70, sound = "SmashCans" } },
	BackroomsHeavy = { line = "Copies noises. Be gone by then.", use = { word = "COPY", uses = 4, wait = 8, cost = 0.05, later = { after = 6, loud = 135, stays = true, sound = "PhotoPrint" }, sound = "PhotoPrint" } },
	SchoolHeavy = { line = "Slam it, and the class is quiet.", use = { word = "QUIET", uses = 3, wait = 10, cost = 0.1, lull = { reach = 16, lasts = 2.5 }, loud = 120, sound = "StSlam" } },
	HospitalHeavy = { line = "Shows loot and monsters through walls.", use = { word = "X-RAY", uses = 0, wait = 18, cost = 0, shows = 60, hunters = true, loud = 50, sound = "RobotScan" } },
	PrisonHeavy = { line = "Rolls fast. Rattles faster.", hint = "Push, it rattles", pace = 1.33, squeak = { every = 2.5, loud = 80, sound = "SkeletonRattle" } },
	MansionHeavy = { line = "Coughs politely when monsters come.", hint = "Lift, he keeps a lookout", near = { reach = 50, every = 6, sound = "GuestCough" } },
	StationHeavy = { line = "Open it, and the air pushes them off.", use = { word = "OPEN", uses = 3, wait = 6, cost = 0.1, push = 16, loud = 80, sound = "PassageWhoosh", show = "Punch" } },
	ForestHeavy = { line = "Put it down and take a break.", hint = "Lift, or have a picnic", rest = { reach = 8, energy = 0.1 } },
	CityHeavy = { line = "Pay, and the monsters are parked.", use = { word = "PAY", uses = 4, wait = 8, cost = 0.08, lull = { reach = 16, lasts = 3 }, sound = "CoinJingle" } },
	BeachHeavy = { line = "No wave slows you down with it.", hint = "Lift, waves give up", wade = true },
	MuseumHeavy = { line = "It lists the best loot around.", use = { word = "READ", uses = 3, wait = 6, cost = 0.05, shows = 70, sound = "StatueScrape" } },
	HotelHeavy = { line = "Put it down. Its fans come running.", hint = "Lift, or leave it to its fans", decoy = { loud = 120, every = 4, lasts = 20, again = 45, sound = "CameraShutter" } },
	AirportHeavy = { line = "Unpack a little, walk faster.", use = { word = "UNPACK", uses = 4, wait = 2, cost = 0.1, lighter = 0.09, sound = "ParcelOpen" } },
	CircusLoud = { line = "Applause! Everybody runs again.", use = { word = "CLAP", uses = 4, wait = 8, cost = 0.05, energy = 1, reach = 24, loud = 150, sound = "WinnerFanfare", show = "Confetti" } },
	VolcanoHeavy = { line = "Stomp it, and the ground shakes.", use = { word = "STOMP", uses = 3, wait = 6, cost = 0.1, trip = 9, loud = 110, sound = "BoulderLand", show = "Punch" } },
	UnderwaterHeavy = { line = "Somebody locked some air in there.", use = { word = "BREATHE", uses = 3, wait = 4, cost = 0.1, air = 20, sound = "WhaleBubble" } },
	MoonHeavy = { line = "Heavy on the label only.", hint = "Lift with one finger", pace = 1.33 },
	JungleHeavy = { line = "Put it down. Monsters stub their toes.", hint = "Lift, or leave it in the way", stumble = { reach = 4, lasts = 2, again = 15, most = 3 } },
	PoolHeavy = { line = "Slides over tiles and leaves them wet.", use = { word = "SLIDE", uses = 4, wait = 1, cost = 0.05, far = 26, bowl = 26, slick = { far = 26, radius = 4, lasts = 12 }, loud = 80, sound = "GateBonk" } },
	ArcticHeavy = { line = "Curling, with a fish.", use = { word = "PUSH", uses = 5, wait = 1, cost = 0.04, far = 34, bowl = 34, loud = 50, sound = "SnowRoll" } },
	CandylandHeavy = { line = "Bite off a piece. Share the rest.", use = { word = "BITE", uses = 4, wait = 2, cost = 0.1, energy = 1, reach = 6, sound = "SnackCrunch" } },
	CastleHeavy = { line = "Winds loose loot over to you.", use = { word = "WIND UP", uses = 4, wait = 6, cost = 0.04, reel = { reach = 30, count = 3 }, loud = 90, sound = "WrenchTurn" } },
	DesertHeavy = { line = "It spits. Mind the puddle.", use = { word = "SPIT", uses = 3, wait = 4, cost = 0.08, slick = { far = 10, radius = 5, lasts = 15 }, sound = "WhaleSpit" } },
	FarmHeavy = { line = "Stand still, and you are hay.", use = { word = "HIDE", uses = 4, wait = 12, cost = 0.05, lose = true, hide = 8, sound = "PlantGrow" } },
	CavernHeavy = { line = "There is still lunch in it.", use = { word = "LUNCH", uses = 3, wait = 3, cost = 0.1, heal = 20, reach = 8, sound = "SnackCrunch", show = "Heal" } },
	GraveyardHeavy = { line = "Put it down. Monsters stop and stare.", hint = "Lift, or let it stand guard", guard = { reach = 7, lasts = 2.5, again = 8, most = 4 } },
	ZooHeavy = { line = "Trumpets. Over there, not here.", use = { word = "TRUMPET", uses = 4, wait = 8, cost = 0.05, loud = 160, ahead = 50, sound = "ElephantTrumpet" } },
	ThemeParkHeavy = { line = "Bumps whoever comes too close.", use = { word = "BUMP", uses = 4, wait = 3, cost = 0.08, push = 11, loud = 70, sound = "CarBump", show = "Punch" } },
	CruiseHeavy = { line = "The ship leans. You do not.", hint = "Lift, and stand firm", anchor = true },
} :: { [string]: Row }

-- What a press leaves of its value. base: what it was worth before the first one.
function LootLife.after(use: Use, value: number, base: number): number
	return math.max(1, value - math.floor(base * use.cost + 0.5))
end

function LootLife.more(base: number, share: number): number
	return math.max(1, math.floor(base * share + 0.5))
end

return LootLife
