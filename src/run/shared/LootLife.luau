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
	lull: { reach: number, lasts: number, ahead: number? }?, push: number?, -- hunters wait, or are driven back. ahead: only those in front of you
	stick: { reach: number, lasts: number }?, -- hunters stay where they are, but still see and hear
	home: boolean?, hears: number?, -- shows the way to the capsule, or every hunter within so many studs
	walks: boolean?, -- with hide: a disguise, so you may walk, only not run
	lands: boolean?, -- with far and loud: the noise is where it lands
	shows: number?, hunters: boolean?, -- the best thing within so many studs sparkles, and whatever hunts there
	reel: { reach: number, count: number }?, -- loose things come to you
	grows: number?, -- share of its value that it gains
	lighter: number?, -- so much faster with it in your arms, for each use
	sound: string, show: string?, -- what everybody near hears and sees: Confetti, Sparkle, Heal, Punch
}
-- What has to be so. Hunted: something that hunts is near. Together: a colleague is near, or you are alone on the job and stand still.
-- Wades: in water. Hot: on the ground just over the lava. Leans: the ship does. The rest is what it says.
export type When = "Hunted" | "Together" | "Still" | "Walks" | "Runs" | "Sneaks" | "Floats" | "Wades" | "Stream" | "Belt" | "Rides" | "Vine" | "Cold" | "Hot" | "Rush" | "Leans"
export type Row = {
	line: string, -- for the index
	hint: string?, -- on the prompt, for whatever has a habit without a button
	use: Use?,
	squeak: { every: number, loud: number, sound: string }?, -- with every few steps, unless you sneak
	warm: { most: number, after: number, every: number, sound: string }?, -- shines further the longer somebody holds it, and bubbles quietly
	ages: { every: number, share: number, loud: number }?, -- worth more the longer somebody carries it, and it smells
	near: { reach: number, every: number, sound: string }?, -- says when something hunts nearby
	rings: { reach: number, share: number, loud: number, sound: string }?, -- worth more for everything that is picked up near it
	follows: { after: number, far: number, most: number, sound: string }?, -- left behind, it comes after you
	gains: { when: string, every: number, share: number }?, -- worth more for every so many seconds of this in your hand
	tells: number?, -- its light turns red while something hunts within so many studs
	light: { when: string, range: number }?, -- shines this far meanwhile
	breath: { energy: number, when: string? }?, -- more breath a second for whoever holds it
	cheers: { reach: number, energy: number }?, -- and for everybody near
	hush: number?, soft: boolean?, warms: boolean?, -- steps are heard this share as far, leave no prints, and the cold comes slowly
	pace: number?, glides: boolean?, wade: boolean?, anchor: boolean?, -- what it does to your legs
	opens: { sound: string }?, -- heard when it starts to slow a fall
	rest: { reach: number, energy: number }?, -- put down: colleagues get their breath back beside it
	guard: { reach: number, lasts: number, again: number, most: number, held: boolean? }?, -- put down: whatever hunts stops in front of it. held: in your hand instead
	stumble: { reach: number, lasts: number, again: number, most: number }?, -- put down: whatever hunts falls over it
	decoy: { loud: number, every: number, lasts: number, again: number, sound: string }?, -- put down: it calls them over
}

LootLife.Most = 10 -- how often in its life a thing can gain value by itself
LootLife.Apart = 0.4 -- seconds between two presses of anybody
LootLife.Dear = 25 -- a press that costs this much asks once more, see ToolController

LootLife.Rows = {
	-- Found anywhere
	Coupons = { line = "Throw them, and nobody finds you.", use = { word = "SCATTER", uses = 1, wait = 1, cost = 1, gone = true, lose = true, loud = 40, sound = "PageFlip1", show = "Confetti" } },
	Stapler = { line = "Leave it behind. It hops after you.", hint = "Pick up, it gets attached", follows = { after = 6, far = 12, most = 3, sound = "LtHop" } },
	Beans = { line = "Lunch now. Burp later, loudly.", use = { word = "EAT", uses = 1, wait = 1, cost = 1, gone = true, energy = 1, later = { after = 6, loud = 90, sound = "PeakBurp" }, sound = "SnackCrunch" } },
	Mug = { line = "Three sips. Every sip costs.", use = { word = "SIP", uses = 3, wait = 2, cost = 0.25, energy = 0.5, sound = "WhaleSlurp" } },
	Fish = { line = "Throw it. Hungry things follow.", use = { word = "THROW", uses = 3, wait = 1, cost = 0.15, far = 24, bait = true, loud = 60, sound = "SlimeSplat" } },
	Pizza = { line = "Four slices, for everybody near.", use = { word = "SHARE", uses = 4, wait = 2, cost = 0.2, energy = 0.4, reach = 8, sound = "SnackCrunch" } },
	Plant = { line = "Stand still and be a plant.", use = { word = "HIDE", uses = 3, wait = 12, cost = 0.1, lose = true, hide = 6, sound = "PlantGrow" } },
	Cheese = { line = "Older is better. And smellier.", hint = "Pick up, it ripens", ages = { every = 12, share = 0.05, loud = 40 } },
	WetSign = { line = "Now the floor is wet, too.", use = { word = "PUT UP", uses = 3, wait = 2, cost = 0.1, far = 4, slick = { far = 4, radius = 5, lasts = 20 }, sound = "LtSign" } },
	Plush = { line = "A hug helps. It squeaks.", use = { word = "HUG", uses = 3, wait = 4, cost = 0.1, heal = 10, loud = 70, sound = "LtHug", show = "Heal" } },
	Poster = { line = "Hold it up. Colleagues run again.", use = { word = "INSPIRE", uses = 3, wait = 6, cost = 0.1, energy = 1, self = 0.5, reach = 20, loud = 50, sound = "CheerPop", show = "Sparkle" } },
	LavaLamp = { line = "Shines further the longer you hold it.", hint = "Pick up and warm up", warm = { most = 26, after = 30, every = 7, sound = "LtLava" } },
	Pineapple = { line = "Nine pins, one monster.", use = { word = "BOWL", uses = 3, wait = 1, cost = 0.2, far = 24, bowl = 24, loud = 60, sound = "LtPine" } },
	ReplyAll = { line = "It rings over there. Then here.", use = { word = "PRESS", uses = 4, wait = 8, cost = 0.1, loud = 135, ahead = 45, later = { after = 5, loud = 110, sound = "OfferChime" }, sound = "OfferChime" } },
	Cake = { line = "Four pieces. Good for bruises.", use = { word = "SHARE", uses = 4, wait = 2, cost = 0.2, heal = 15, reach = 8, sound = "SnackCrunch", show = "Heal" } },
	Briefcase = { line = "Only quiet when you sneak.", hint = "Pick up, it squeaks", squeak = { every = 3, loud = 45, sound = "RabbitSqueak" } },
	Suggestions = { line = "One note says where the good stuff is.", use = { word = "READ", uses = 3, wait = 5, cost = 0.1, shows = 70, sound = "PageFlip2" } },
	Meat = { line = "Growls when something is near.", hint = "Lift, it may growl", near = { reach = 45, every = 6, sound = "DogWhine" } },
	Register = { line = "Cha-ching for every find beside it.", hint = "Lift, it likes company", rings = { reach = 14, share = 0.04, loud = 60, sound = "LtTill" } },
	Coffee = { line = "A round for everybody. Smells far.", use = { word = "POUR", uses = 0, wait = 25, cost = 0, energy = 1, reach = 10, loud = 60, sound = "PeakSteam" } },
	Parachute = { line = "Hold it and fall slowly.", hint = "Pick up, fall slowly", glides = true, opens = { sound = "LtChute" } },
	Parking = { line = "Put it down. Monsters read the sign.", hint = "Lift, or park it", guard = { reach = 7, lasts = 2.5, again = 8, most = 4 } },
	Printer = { line = "Prints money. Everybody hears it.", use = { word = "PRINT", uses = 10, wait = 3, cost = 0, grows = 0.03, loud = 110, sound = "PhotoPrint" } },
	Weekend = { line = "Open it, and monsters take time off.", use = { word = "OPEN", uses = 1, wait = 1, cost = 0.5, lull = { reach = 30, lasts = 6 }, sound = "WhaleAhh", show = "Confetti" } },

	-- The epic one of each place
	SupermarketHeavy = { line = "Roll a tin down the aisle.", use = { word = "ROLL", uses = 4, wait = 2, cost = 0.08, bowl = 26, loud = 70, sound = "LtTin" } },
	BackroomsHeavy = { line = "Copies noises. Be gone by then.", use = { word = "COPY", uses = 4, wait = 8, cost = 0.05, later = { after = 6, loud = 135, stays = true, sound = "PhotoPrint" }, sound = "PhotoPrint" } },
	SchoolHeavy = { line = "Slam it, and the class is quiet.", use = { word = "QUIET", uses = 3, wait = 10, cost = 0.1, lull = { reach = 16, lasts = 2.5 }, loud = 120, sound = "StSlam" } },
	HospitalHeavy = { line = "Shows loot and monsters through walls.", use = { word = "X-RAY", uses = 0, wait = 18, cost = 0, shows = 60, hunters = true, loud = 50, sound = "RobotScan" } },
	PrisonHeavy = { line = "Rolls fast. Rattles faster.", hint = "Push, it rattles", pace = 1.33, squeak = { every = 2.5, loud = 80, sound = "LtTrolley" } },
	MansionHeavy = { line = "Coughs politely when monsters come.", hint = "Lift, he keeps a lookout", near = { reach = 50, every = 6, sound = "GuestCough" } },
	StationHeavy = { line = "Open it, and the air pushes them off.", use = { word = "OPEN", uses = 3, wait = 6, cost = 0.1, push = 16, loud = 80, sound = "PassageWhoosh", show = "Punch" } },
	ForestHeavy = { line = "Put it down and take a break.", hint = "Lift, or have a picnic", rest = { reach = 8, energy = 0.1 } },
	CityHeavy = { line = "Pay, and the monsters are parked.", use = { word = "PAY", uses = 4, wait = 8, cost = 0.08, lull = { reach = 16, lasts = 3 }, sound = "CoinJingle" } },
	BeachHeavy = { line = "No wave slows you down with it.", hint = "Lift, waves give up", wade = true },
	MuseumHeavy = { line = "It lists the best loot around.", use = { word = "READ", uses = 3, wait = 6, cost = 0.05, shows = 70, sound = "StatueScrape" } },
	HotelHeavy = { line = "Put it down. Its fans come running.", hint = "Lift, or leave it to its fans", decoy = { loud = 120, every = 4, lasts = 20, again = 45, sound = "CameraShutter" } },
	AirportHeavy = { line = "Unpack a little, walk faster.", use = { word = "UNPACK", uses = 4, wait = 2, cost = 0.1, lighter = 0.09, sound = "ParcelOpen" } },
	CircusLoud = { line = "Applause! Everybody runs again.", use = { word = "CLAP", uses = 4, wait = 8, cost = 0.05, energy = 1, reach = 24, loud = 150, sound = "LtApplause", show = "Confetti" } },
	VolcanoHeavy = { line = "Stomp it, and the ground shakes.", use = { word = "STOMP", uses = 3, wait = 6, cost = 0.1, trip = 9, loud = 110, sound = "BoulderLand", show = "Punch" } },
	UnderwaterHeavy = { line = "Somebody locked some air in there.", use = { word = "BREATHE", uses = 3, wait = 4, cost = 0.1, air = 20, sound = "WhaleBubble" } },
	MoonHeavy = { line = "Heavy on the label only.", hint = "Lift with one finger", pace = 1.33 },
	JungleHeavy = { line = "Put it down. Monsters stub their toes.", hint = "Lift, or leave it in the way", stumble = { reach = 4, lasts = 2, again = 15, most = 3 } },
	PoolHeavy = { line = "Slides over tiles and leaves them wet.", use = { word = "SLIDE", uses = 4, wait = 1, cost = 0.05, far = 26, bowl = 26, slick = { far = 26, radius = 4, lasts = 12 }, loud = 80, sound = "GateBonk" } },
	ArcticHeavy = { line = "Curling, with a fish.", use = { word = "PUSH", uses = 5, wait = 1, cost = 0.04, far = 34, bowl = 34, loud = 50, sound = "LtCurl" } },
	CandylandHeavy = { line = "Bite off a piece. Share the rest.", use = { word = "BITE", uses = 4, wait = 2, cost = 0.1, energy = 1, reach = 6, sound = "SnackCrunch" } },
	CastleHeavy = { line = "Winds loose loot over to you.", use = { word = "WIND UP", uses = 4, wait = 6, cost = 0.04, reel = { reach = 30, count = 3 }, loud = 90, sound = "LtWinch" } },
	DesertHeavy = { line = "It spits. Mind the puddle.", use = { word = "SPIT", uses = 3, wait = 4, cost = 0.08, slick = { far = 10, radius = 5, lasts = 15 }, sound = "LtCamel" } },
	FarmHeavy = { line = "Stand still, and you are hay.", use = { word = "HIDE", uses = 4, wait = 12, cost = 0.05, lose = true, hide = 8, sound = "PlantGrow" } },
	CavernHeavy = { line = "There is still lunch in it.", use = { word = "LUNCH", uses = 3, wait = 3, cost = 0.1, heal = 20, reach = 8, sound = "SnackCrunch", show = "Heal" } },
	GraveyardHeavy = { line = "Put it down. Monsters stop and stare.", hint = "Lift, or let it stand guard", guard = { reach = 7, lasts = 2.5, again = 8, most = 4 } },
	ZooHeavy = { line = "Trumpets. Over there, not here.", use = { word = "TRUMPET", uses = 4, wait = 8, cost = 0.05, loud = 160, ahead = 50, sound = "ElephantTrumpet" } },
	ThemeParkHeavy = { line = "Bumps whoever comes too close.", use = { word = "BUMP", uses = 4, wait = 3, cost = 0.08, push = 11, loud = 70, sound = "CarBump", show = "Punch" } },
	CruiseHeavy = { line = "The ship leans. You do not.", hint = "Lift, and stand firm", anchor = true },

	-- What else belongs to a place: common, uncommon, rare, legendary. The mythic one has its catch.
	SupermarketRoll = { line = "Roll it. Whoever is hungry goes along.", use = { word = "ROLL", uses = 3, wait = 1, cost = 0.15, far = 24, bait = true, loud = 60, sound = "SnowRoll" } },
	SupermarketLoud = { line = "They all want to see the manager now.", use = { word = "RING", uses = 3, wait = 8, cost = 0.1, lull = { reach = 14, lasts = 2.5 }, loud = 150, sound = "CallBell" } },
	SupermarketGlow = { line = "The letters spell the way out.", use = { word = "SPELL", uses = 0, wait = 20, cost = 0, home = true, sound = "SurpriseChime" } },
	SupermarketFragile = { line = "Worth more while something is after it.", hint = "Gently! Everybody wants it", gains = { when = "Hunted", every = 5, share = 0.05 } },
	BackroomsFragile = { line = "Wring it out. Mind the puddle.", use = { word = "WRING", uses = 3, wait = 2, cost = 0.1, slick = { far = 4, radius = 4, lasts = 15 }, sound = "ProblemSplash" } },
	BackroomsLoud = { line = "Buzzes when you are not alone.", hint = "Pick up, loudly. It buzzes", near = { reach = 45, every = 6, sound = "BeesBuzz" } },
	BackroomsGlow = { line = "It says EXIT, and it means it.", use = { word = "WHERE?", uses = 0, wait = 15, cost = 0, home = true, sound = "SurpriseChime" } },
	BackroomsRoll = { line = "Tape them down. There is more tape.", use = { word = "TAPE", uses = 5, wait = 4, cost = 0.04, stick = { reach = 12, lasts = 3 }, sound = "LtTape" } },
	SchoolGlow = { line = "A cloud of chalk. Class dismissed.", use = { word = "DUST", uses = 2, wait = 5, cost = 0.2, lose = true, sound = "LtChalk", show = "Smell" } },
	SchoolLoud = { line = "Recess! Everybody runs again.", use = { word = "RECESS", uses = 3, wait = 8, cost = 0.12, energy = 1, reach = 20, loud = 150, sound = "AirHorn", show = "Confetti" } },
	SchoolRoll = { line = "Spin it. Your finger lands on loot.", use = { word = "SPIN", uses = 3, wait = 5, cost = 0.08, shows = 70, sound = "RobotRoll" } },
	SchoolFragile = { line = "Worth more while you walk, not run.", hint = "Gently! No running with it", gains = { when = "Walks", every = 12, share = 0.05 } },
	HospitalFragile = { line = "Turns red when something is near.", hint = "Gently! Watch its colour", tells = 45 },
	HospitalLoud = { line = "Somebody is wanted. Over there.", use = { word = "PAGE", uses = 4, wait = 6, cost = 0.08, loud = 130, ahead = 40, sound = "DetectorBeep" } },
	HospitalGlow = { line = "Hears every heartbeat but yours.", use = { word = "LISTEN", uses = 0, wait = 18, cost = 0, hears = 60, sound = "RobotScan" } },
	HospitalRoll = { line = "Good knees. You are never long tired.", hint = "Stop it, good for the legs", breath = { energy = 0.06 } },
	PrisonRoll = { line = "Gets better with exercise. Run!", hint = "Stop it and run with it", gains = { when = "Runs", every = 3, share = 0.08 } },
	PrisonGlow = { line = "Dazzles whoever stands before you.", use = { word = "DAZZLE", uses = 3, wait = 6, cost = 0.1, lull = { reach = 9, lasts = 2, ahead = 10 }, sound = "CameraShutter", show = "Sparkle" } },
	PrisonFragile = { line = "For quiet work. Your steps agree.", hint = "Gently! Quiet steps with it", hush = 0.5 },
	PrisonLoud = { line = "Rattle it. Monsters step back.", use = { word = "ORDER", uses = 4, wait = 5, cost = 0.06, push = 14, loud = 140, sound = "SkeletonRattle", show = "Punch" } },
	MansionRoll = { line = "Through the hoop, or through a ghost.", use = { word = "STRIKE", uses = 3, wait = 1, cost = 0.15, far = 26, bowl = 26, loud = 70, sound = "CarBump" } },
	MansionLoud = { line = "Dinner in 5 seconds. Do not attend.", use = { word = "GONG", uses = 3, wait = 8, cost = 0.1, later = { after = 5, loud = 150, stays = true, sound = "LtGongHouse" }, sound = "LtGongHouse" } },
	MansionGlow = { line = "Burns red when you have company.", hint = "Pick up, watch the flame", tells = 50 },
	MansionFragile = { line = "Nobody knows you with that on.", use = { word = "WEAR", uses = 3, wait = 15, cost = 0.08, lose = true, hide = 8, walks = true, sound = "GuestCough" } },
	StationGlow = { line = "Two bites. Tastes of electricity.", use = { word = "BITE", uses = 2, wait = 2, cost = 0.25, energy = 1, sound = "SnackCrunch" } },
	StationLoud = { line = "3, 2, 1. Be somewhere else at 0.", use = { word = "LAUNCH", uses = 3, wait = 8, cost = 0.1, later = { after = 3, loud = 160, stays = true, sound = "RaceBell" }, sound = "DetectorBeep" } },
	StationRoll = { line = "Keeps you upright. Falls take longer.", hint = "Stop it, it steadies you", glides = true },
	StationFragile = { line = "Worth more in the air. So hop.", hint = "Gently! It likes to float", gains = { when = "Floats", every = 4, share = 0.04 } },
	ForestRoll = { line = "Throw it. Something over there cracks.", use = { word = "THROW", uses = 4, wait = 1, cost = 0.1, far = 28, loud = 100, lands = true, sound = "StoneFall" } },
	ForestLoud = { line = "Knocks when something walks nearby.", hint = "Pick up, loudly. It knocks", near = { reach = 45, every = 6, sound = "DoorKnock" } },
	ForestGlow = { line = "Fireflies know where the good things are.", use = { word = "LET FLY", uses = 3, wait = 6, cost = 0.08, shows = 70, sound = "MutationSparkle" } },
	ForestFragile = { line = "Grows when you stand still. So stand.", hint = "Gently! Grows when you rest", gains = { when = "Still", every = 8, share = 0.05 } },
	CityRoll = { line = "Roll it down the road. Strike!", use = { word = "ROLL", uses = 3, wait = 1, cost = 0.15, far = 30, bowl = 30, loud = 80, sound = "GateBonk" } },
	CityFragile = { line = "Things in it are closer than they seem.", hint = "Gently! Red means behind you", tells = 40 },
	CityLoud = { line = "Honk, and the lane is free.", use = { word = "HONK", uses = 4, wait = 5, cost = 0.08, push = 14, loud = 160, sound = "TaxiHorn", show = "Punch" } },
	CityGlow = { line = "Put it down. Monsters stand in line.", hint = "Pick up, or open a diner", guard = { reach = 8, lasts = 3, again = 8, most = 4 } },
	BeachRoll = { line = "Two sips. Shaken by the sea.", use = { word = "SIP", uses = 2, wait = 2, cost = 0.25, heal = 10, sound = "WhaleSlurp", show = "Heal" } },
	BeachLoud = { line = "Everybody out of the water, and fast!", use = { word = "WHISTLE", uses = 3, wait = 8, cost = 0.12, energy = 1, reach = 24, loud = 140, sound = "Whistle" } },
	BeachGlow = { line = "Take it through the waves. It shines up.", hint = "Pick up, it misses the waves", gains = { when = "Wades", every = 3, share = 0.06 } },
	BeachFragile = { line = "Worth more with somebody beside it.", hint = "Gently! Better together", gains = { when = "Together", every = 10, share = 0.05 } },
	MuseumFragile = { line = "Hold still. You are an exhibit now.", use = { word = "POSE", uses = 2, wait = 12, cost = 0.2, lose = true, hide = 7, sound = "StatueScrape" } },
	MuseumLoud = { line = "So boring that monsters doze off.", use = { word = "PLAY", uses = 3, wait = 10, cost = 0.1, lull = { reach = 12, lasts = 3 }, loud = 80, sound = "ThingMumble" } },
	MuseumRoll = { line = "65 million years old, still rolls.", use = { word = "ROLL", uses = 4, wait = 1, cost = 0.08, far = 30, bowl = 30, loud = 60, sound = "SnowRoll" } },
	MuseumGlow = { line = "The curse is real. It works four times.", hint = "Pick up, cursed but useful", guard = { reach = 7, lasts = 2.5, again = 15, most = 4, held = true } },
	HotelLoud = { line = "Room service for whoever is hurt.", use = { word = "DING", uses = 3, wait = 6, cost = 0.12, heal = 10, reach = 8, loud = 100, sound = "CallBell", show = "Heal" } },
	HotelGlow = { line = "The porter never wakes a guest.", hint = "Pick up and walk softly", hush = 0.5 },
	HotelFragile = { line = "Tinkles when something big walks by.", hint = "Gently! It tinkles in time", near = { reach = 60, every = 6, sound = "ShipGlasses" } },
	AirportRoll = { line = "Stand still and nap. Two breaths do.", hint = "Stop it, good for a nap", breath = { energy = 0.12, when = "Still" } },
	AirportLoud = { line = "Last call! Everybody runs again.", use = { word = "CALL", uses = 3, wait = 8, cost = 0.12, energy = 1, reach = 22, loud = 140, sound = "LbGong" } },
	AirportGlow = { line = "Shows where you have to land.", use = { word = "LAND", uses = 0, wait = 15, cost = 0, home = true, sound = "SurpriseBeep" } },
	AirportFragile = { line = "Let it travel. Belts make it dearer.", hint = "Gently! It loves the belts", gains = { when = "Belt", every = 2, share = 0.05 } },
	CircusRoll = { line = "You are faster. And you honk.", hint = "Stop it, it honks and rolls", pace = 1.1, squeak = { every = 3, loud = 70, sound = "ClownHonk" } },
	CircusGlow = { line = "Twirl it. The audience is spellbound.", use = { word = "TWIRL", uses = 3, wait = 8, cost = 0.1, lull = { reach = 12, lasts = 2.5 }, sound = "MutationSparkle", show = "Sparkle" } },
	CircusHeavy = { line = "Put it down. Somebody always trips.", hint = "Lift, or leave it in the ring", stumble = { reach = 4, lasts = 2, again = 15, most = 3 } },
	CircusFragile = { line = "A nose for expensive things.", use = { word = "SNIFF", uses = 4, wait = 6, cost = 0.05, shows = 80, sound = "WolfSniff" } },
	VolcanoRoll = { line = "Left alone it hops after you.", hint = "Stop it, if it lets you", follows = { after = 5, far = 12, most = 4, sound = "StoneFall" } },
	VolcanoLoud = { line = "Small bell, large tremor.", use = { word = "QUAKE", uses = 2, wait = 8, cost = 0.15, trip = 8, loud = 140, sound = "GraveBell", show = "Punch" } },
	VolcanoGlow = { line = "Glows up near the lava. Not in it.", hint = "Pick up, it likes it hot", gains = { when = "Hot", every = 5, share = 0.05 } },
	VolcanoFragile = { line = "Monsters see themselves and step back.", use = { word = "HOLD UP", uses = 4, wait = 6, cost = 0.05, push = 13, sound = "MutationSparkle", show = "Sparkle" } },
	UnderwaterRoll = { line = "Put it down. Nobody steps on it twice.", hint = "Stop it, or leave it for feet", stumble = { reach = 4, lasts = 2, again = 12, most = 2 } },
	UnderwaterLoud = { line = "Ships make way. So do monsters.", use = { word = "BLOW", uses = 3, wait = 6, cost = 0.1, push = 15, loud = 150, sound = "ShipHorn", show = "Punch" } },
	UnderwaterGlow = { line = "The fish blushes when it is afraid.", hint = "Pick up, watch the fish", tells = 50 },
	UnderwaterFragile = { line = "Let the current sing in it.", hint = "Gently! Loves the currents", gains = { when = "Stream", every = 3, share = 0.05 } },
	MoonRoll = { line = "Certified. Nibbled. Still certified.", use = { word = "NIBBLE", uses = 3, wait = 2, cost = 0.2, energy = 0.6, sound = "SnackCrunch" } },
	MoonLoud = { line = "It talks over there, not here.", use = { word = "CHAT", uses = 4, wait = 6, cost = 0.08, loud = 130, ahead = 45, sound = "RobotBeep" } },
	MoonGlow = { line = "Over the boot. No footprints.", hint = "Pick up, leaves no prints", soft = true },
	MoonFragile = { line = "Nobody hears your steps with it.", hint = "Gently! Silence inside", hush = 0.25 },
	JungleRoll = { line = "Throw it to whatever is hungry.", use = { word = "FEED", uses = 3, wait = 1, cost = 0.15, far = 26, bait = true, loud = 60, sound = "SlimeSplat" } },
	JungleLoud = { line = "The frog answers from over there.", use = { word = "CROAK", uses = 4, wait = 6, cost = 0.08, loud = 130, ahead = 42, sound = "FrogRibbit" } },
	JungleGlow = { line = "The beetle turns red before you do.", hint = "Pick up, ask the beetle", tells = 50 },
	JungleFragile = { line = "Blooms on the vines. Hold on tight.", hint = "Gently! Swing with it", gains = { when = "Vine", every = 1.5, share = 0.05 } },
	PoolRoll = { line = "Water no longer slows your head, or you.", hint = "Stop it and put it on", wade = true },
	PoolLoud = { line = "No running! Monsters obey, too.", use = { word = "WHISTLE", uses = 3, wait = 10, cost = 0.1, lull = { reach = 16, lasts = 2.5 }, loud = 140, sound = "TeacherWhistle" } },
	PoolGlow = { line = "Under water it lights the whole pool.", hint = "Pick up, brightest in water", light = { when = "Wades", range = 40 } },
	PoolFragile = { line = "Feels at home in the water. Keep it cool.", hint = "Gently! Loves cold water", gains = { when = "Wades", every = 4, share = 0.05 } },
	ArcticRoll = { line = "Grows while you run with it.", hint = "Stop it, or roll it larger", gains = { when = "Runs", every = 3, share = 0.08 } },
	ArcticLoud = { line = "The ice cracks, and monsters sit down.", use = { word = "RING", uses = 2, wait = 8, cost = 0.15, trip = 8, loud = 150, sound = "GraveBell", show = "Punch" } },
	ArcticGlow = { line = "Warm to hold. The cold takes its time.", hint = "Pick up, it keeps you warm", warms = true },
	ArcticFragile = { line = "The colder you are, the finer it gets.", hint = "Gently! Keep it cold", gains = { when = "Cold", every = 4, share = 0.05 } },
	CandylandRoll = { line = "Breaks teeth, and ankles.", use = { word = "ROLL", uses = 4, wait = 1, cost = 0.1, far = 26, bowl = 26, loud = 60, sound = "SnowRoll" } },
	CandylandLoud = { line = "Shaken, not opened. Until now.", use = { word = "OPEN", uses = 2, wait = 3, cost = 0.25, push = 13, slick = { far = 5, radius = 4, lasts = 12 }, loud = 100, sound = "WhaleSpit", show = "Punch" } },
	CandylandGlow = { line = "It stretches, grabs and comes back.", use = { word = "SNAP", uses = 4, wait = 5, cost = 0.06, reel = { reach = 26, count = 1 }, sound = "SlimeBlorp" } },
	CandylandFragile = { line = "Worth more during a sugar rush.", hint = "Gently! Loves a sugar rush", gains = { when = "Rush", every = 1.5, share = 0.05 } },
	CastleRoll = { line = "No cannon needed. Just aim.", use = { word = "ROLL", uses = 3, wait = 1, cost = 0.15, far = 34, bowl = 34, loud = 90, sound = "BoulderLand" } },
	CastleLoud = { line = "Monsters bow. Nobody told them why.", use = { word = "FANFARE", uses = 3, wait = 10, cost = 0.1, lull = { reach = 16, lasts = 3 }, loud = 150, sound = "WinnerFanfare" } },
	CastleFragile = { line = "Three cups of tea. Dragon strength.", use = { word = "POUR", uses = 3, wait = 3, cost = 0.08, heal = 15, reach = 6, sound = "WhaleSlurp", show = "Heal" } },
	CastleGlow = { line = "Put it down. He stands watch, politely.", hint = "Pick up, or post a guard", guard = { reach = 9, lasts = 3, again = 8, most = 5 } },
	DesertRoll = { line = "Goes where you throw it, noisily.", use = { word = "LET GO", uses = 4, wait = 1, cost = 0.1, far = 38, loud = 100, lands = true, sound = "PassageWhoosh" } },
	DesertLoud = { line = "Warm water. Everybody gets a gulp.", use = { word = "DRINK", uses = 4, wait = 2, cost = 0.15, energy = 1, reach = 7, loud = 60, sound = "WhaleSlurp" } },
	DesertFragile = { line = "They run after you. Over there.", use = { word = "MIRAGE", uses = 2, wait = 8, cost = 0.15, lose = true, loud = 130, ahead = 45, sound = "SurpriseChime" } },
	DesertGlow = { line = "A piece of noon. Nobody looks into it.", use = { word = "DAZZLE", uses = 4, wait = 8, cost = 0.05, lull = { reach = 12, lasts = 3, ahead = 12 }, sound = "MutationSparkle", show = "Sparkle" } },
	FarmFragile = { line = "Sit on it, or stand. It is growing.", hint = "Gently! Stand still and hatch", gains = { when = "Still", every = 5, share = 0.1 } },
	FarmLoud = { line = "Dinner! Everybody feels better.", use = { word = "DINNER", uses = 3, wait = 6, cost = 0.12, heal = 10, reach = 14, loud = 140, sound = "CallBell", show = "Heal" } },
	FarmRoll = { line = "It grows. It has always grown.", hint = "Stop it, it is still growing", ages = { every = 15, share = 0.04, loud = 20 } },
	FarmGlow = { line = "Grows at midnight, or on tiptoe.", hint = "Pick up, sneak and it grows", gains = { when = "Sneaks", every = 6, share = 0.05 } },
	CavernRoll = { line = "A pebble falls. Somebody goes to look.", use = { word = "TOSS", uses = 5, wait = 1, cost = 0.08, loud = 90, ahead = 32, sound = "StoneFall" } },
	CavernLoud = { line = "The canary sings when it is time to go.", hint = "Pick up, loudly. It warns", near = { reach = 50, every = 6, sound = "LtCanary" } },
	CavernGlow = { line = "Soft as moss. So are your steps.", hint = "Pick up, steps like on moss", hush = 0.5 },
	CavernFragile = { line = "It hums. Everybody near breathes again.", hint = "Gently! Its song refreshes", cheers = { reach = 14, energy = 0.08 } },
	GraveyardRoll = { line = "It looks around for you. All around.", use = { word = "LOOK", uses = 3, wait = 6, cost = 0.1, hears = 50, sound = "SlimeBlorp" } },
	GraveyardLoud = { line = "Chimes before they come, not after.", hint = "Pick up, loudly. It chimes", near = { reach = 50, every = 6, sound = "SurpriseChime" } },
	GraveyardGlow = { line = "Put it down. Lost souls follow it.", hint = "Pick up, or let it mislead", decoy = { loud = 100, every = 4, lasts = 20, again = 45, sound = "MutationSparkle" } },
	GraveyardFragile = { line = "Hold it up. You are one of them now.", use = { word = "GRIN", uses = 3, wait = 15, cost = 0.08, lose = true, hide = 8, walks = true, sound = "SkeletonRattle" } },
	ZooRoll = { line = "Says who is hungry, and where.", use = { word = "READ", uses = 3, wait = 6, cost = 0.1, hears = 60, sound = "PageFlip1" } },
	ZooLoud = { line = "A peacock, somewhere else, offended.", use = { word = "PLAY", uses = 4, wait = 6, cost = 0.08, loud = 140, ahead = 42, sound = "LtPeacock" } },
	ZooGlow = { line = "They glow red when something prowls.", hint = "Pick up, watch the fireflies", tells = 50 },
	ZooFragile = { line = "Take it on the train. It hatches ideas.", hint = "Gently! Loves the little train", gains = { when = "Rides", every = 3, share = 0.05 } },
	ThemeParkRoll = { line = "Today it falls. On somebody.", use = { word = "THROW", uses = 4, wait = 1, cost = 0.12, far = 24, bowl = 24, loud = 70, sound = "CarBump" } },
	ThemeParkLoud = { line = "One tune, and monsters sway along.", use = { word = "PLAY", uses = 3, wait = 12, cost = 0.1, lull = { reach = 16, lasts = 3 }, loud = 130, sound = "LtOrgan" } },
	ThemeParkGlow = { line = "Shines up with every ride you take.", hint = "Pick up, take it on a ride", gains = { when = "Rides", every = 3, share = 0.06 } },
	ThemeParkFragile = { line = "Spin it, and they only walk in circles.", use = { word = "SPIN", uses = 4, wait = 8, cost = 0.05, stick = { reach = 14, lasts = 3 }, sound = "MutationSparkle", show = "Sparkle" } },
	CruiseRoll = { line = "Stand still and be folded.", use = { word = "FOLD", uses = 2, wait = 12, cost = 0.2, lose = true, hide = 7, sound = "PageFlip2" } },
	CruiseLoud = { line = "Dinner is served where you just were.", use = { word = "GONG", uses = 3, wait = 8, cost = 0.1, later = { after = 5, loud = 150, stays = true, sound = "LtGongShip" }, sound = "LtGongShip" } },
	CruiseGlow = { line = "The light that leads you home.", use = { word = "HOME", uses = 0, wait = 15, cost = 0, home = true, sound = "LiftBell" } },
	CruiseFragile = { line = "Needs a swell. Hold on and hold it.", hint = "Gently! It loves a swell", gains = { when = "Leans", every = 1.5, share = 0.05 } },
} :: { [string]: Row }

-- Kinds that do nothing, and why. Every mythic one is left out as well, because it has its catch, see Treasures.
LootLife.Plain = {
	HotelRoll = "It is tiny and rolls away when it is put down, and looking for it is the joke.",
} :: { [string]: string }

-- What a press leaves of its value. base: what it was worth before the first one.
function LootLife.after(use: Use, value: number, base: number): number
	return math.max(1, value - math.floor(base * use.cost + 0.5))
end

function LootLife.more(base: number, share: number): number
	return math.max(1, math.floor(base * share + 0.5))
end

return LootLife
