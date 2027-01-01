--!strict
-- Every word players read during a run, except names from RunConfig and Capsules.
local RunText = {}

function RunText.money(amount: number): string
	return `${amount}`
end

function RunText.clock(seconds: number): string
	local left = math.max(0, math.ceil(seconds))
	return if left >= 60 then string.format("%d:%02d", left // 60, left % 60) else `{left}s`
end

-- What things are called on screens and paper, when that is not their id.
RunText.Names = { Backrooms = "Back office", Station = "Space station", IceCream = "Ice cream", NestEgg = "Egg", ToyCar = "Toy car", LuckyBlock = "Lucky block", TrafficLight = "Traffic light", GiantCrab = "Giant crab", TreasureMap = "Treasure map", RobotDog = "Robot dog" } :: { [string]: string }
RunText.Other = nil :: { [string]: string }? -- what this one contract calls them instead, from sheet.extra
function RunText.name(id: string): string
	return (RunText.Other and RunText.Other[id]) or RunText.Names[id] or id
end

-- Puts something into a sentence that says "a %s".
local SOME = { Money = true, Cheese = true, Homework = true } :: { [string]: boolean }
function RunText.with(line: string, id: string): string
	local name = RunText.name(id):lower()
	if SOME[id] then
		line = line:gsub("A %%s", "Some %%s"):gsub(" a %%s", " some %%s")
	elseif name:find("^[aeiou]") then
		line = line:gsub("A %%s", "An %%s"):gsub(" a %%s", " an %%s")
	end
	return string.format(line, name)
end

RunText.Twists = { -- short is for the line under the clock, which holds about 36 characters
	LowGravity = { name = "LOW GRAVITY", tip = "High jumps. Whatever you drop falls slowly.", short = "Jump high, land softly." },
	Slippery = { name = "SLIPPERY FLOORS", tip = "Brake early. Everything else slides too.", short = "Brake early." },
	Blackout = { name = "BLACKOUT", tip = "Your torch gives you away. Switch it off to hide.", short = "Torch off to hide." },
	Overtime = { name = "OVERTIME", tip = "15% less time, 25% more pay.", short = "Hurry up." },
	Echoes = { name = "ECHOES", tip = "Every sound carries much further. Yours too.", short = "Walk softly." },
	Rage = { name = "RAGE", tip = "Everything that hunts you is faster and angrier.", short = "Do not get seen.", giant = "It hardly ever leaves." },
	Double = { name = "DOUBLE TROUBLE", tip = "Twice the hunters.", short = "Count them, then add one.", giant = "Two are coming." },
	Fog = { name = "FOG", tip = "You see less. So does everything else.", short = "Stay together. Listen." },
	Flood = { name = "FLOOD", tip = "Knee deep. Slow, and every step splashes.", short = "Sneaking does not splash." },
	Lava = { name = "THE FLOOR IS LAVA", tip = "Not all of it. Leave the orange circles.", short = "Leave the circles." },
	Meteors = { name = "METEORS", tip = "They come through the roof. Leave the red circles.", short = "Leave the red circles." },
	Tiny = { name = "TINY", tip = "You are half as big. Harder to see, slower to flee.", short = "Small is hard to see." },
	Speed = { name = "TOO MUCH SUGAR", tip = "Everybody is faster. Everybody.", short = "They are faster, too." },
	Sleepy = { name = "SLEEPY", tip = "Everybody is slower. The clock is not.", short = "The clock is not tired." },
	Backwards = { name = "BACKWARDS", tip = "Now and then your legs do the opposite.", short = "Watch for the flip." },
	Wind = { name = "STORM", tip = "Gusts push you away. Get behind something solid.", short = "Hide behind something solid." },
	Invisible = { name = "INVISIBLE", tip = "You cannot see what hunts you. Watch for dust and listen.", short = "Watch the dust. Listen." },
	Freeze = { name = "FREEZE", tip = "When the music stops, stand still.", short = "Music stops? Stand still." },
	Swap = { name = "SWAP", tip = "You trade places. Not with your arms full.", short = "Full arms are never swapped." },
	GiantHeads = { name = "GIANT HEADS", tip = "Heads grow. Later, sneak through narrow doors.", short = "Duck in narrow doors." },
	Hiccups = { name = "HICCUPS", tip = "You hop and squeak. Stand still to stop it.", short = "Stand still to stop them." },
	Sticky = { name = "STICKY", tip = "Litter sticks to you. Jump to shake it off.", short = "Jump to shake it off." },
	Friendship = { name = "FRIENDSHIP", tip = "A ribbon ties you to a friend. Stay close.", short = "Stay close to your friend." },
	Tag = { name = "TAG", tip = "One of you is it. Monsters like it. Touch!", short = "Touch a friend to pass it on." },
	Bubbles = { name = "BUBBLES", tip = "Bubbles carry you up. Jump to pop one.", short = "Jump to pop your bubble." },
	Birthday = { name = "BIRTHDAY", tip = "Keep your candle lit. Friends relight it.", short = "Stay near a friend or a fire." },
	Earthquake = { name = "EARTHQUAKE", tip = "Rumbling? Crouch or stand in a doorway.", short = "Crouch when it rumbles." },
	Gold = { name = "GOLD TOUCH", tip = "Gold is worth more. And it is heavy.", short = "Gold loot slows you down." },
	Dance = { name = "DANCE", tip = "When the song plays, keep on moving.", short = "Do not stop dancing." },
	Lag = { name = "LAG", tip = "A stutter puts you 4 seconds back.", short = "Not with your arms full." },
	TrafficLight = { name = "TRAFFIC LIGHT", tip = "Red means stand still. Yellow warns.", short = "Red means stop." },
	Sneeze = { name = "SNEEZE", tip = "Feel a tickle? Turn away from the crew.", short = "Turn away to sneeze." },
	Snow = { name = "SNOW", tip = "It gets deeper. Walk where others walked.", short = "Stay on the trodden paths." },
	Loudspeaker = { name = "LOUDSPEAKER", tip = "It tells on you. Stand still, hands empty.", short = "Turn the horn the other way." },
	Quiz = { name = "QUIZ", tip = "Step to the side of the right answer.", short = "Step to the right answer." },
	Meeting = { name = "MEETING", tip = "Phone rings? Stand still and say Mm-hm.", short = "Stand still. Say Mm-hm." },
}

-- The sign while something happens to your own body.
RunText.Ailments = { Hiccup = "HIC! HERE IT COMES", Door = "DUCK! SNEAK THROUGH" }

-- A sign in the middle of the screen while a problem comes and goes. Two or three words, read in passing.
RunText.Signals = {
	Backwards = { Warn = "LEGS FLIP SOON", On = "LEGS ARE BACKWARDS" },
	Wind = { Warn = "GUST COMING", On = "GET BEHIND SOMETHING" },
	Freeze = { Warn = "GET READY TO FREEZE", On = "DO NOT MOVE" },
	Swap = { Warn = "TRADING PLACES", On = "SWAP" },
	Earthquake = { Warn = "IT RUMBLES. CROUCH.", On = "EARTHQUAKE" },
	Dance = { Warn = "A SONG IS COMING", On = "KEEP MOVING" },
	Lag = { Warn = "IT STUTTERS", On = "LAG" },
	TrafficLight = { Warn = "YELLOW. SLOW DOWN.", On = "RED. STAND STILL." },
	Loudspeaker = { Warn = "ATTENTION. LOOK IDLE.", On = "THEY HEARD THAT" },
	Quiz = { Warn = "QUIZ TIME", On = "STEP TO THE ANSWER" },
} :: { [string]: { [string]: string } }

-- When something had to be made to fit the place. Outside keeps its full size.
RunText.Fits = {
	Smaller = "Travel size, or it would not get through the door.",
	Outside = "Too big for the building. It is coming in anyway.",
	Swap = "Does not fit in there. You get a %s.",
}

-- What head office springs on you. line stays under the clock while it lasts, so it holds about 36 characters.
RunText.Surprises = {
	PowerCut = { title = "POWER CUT", warn = "Somebody forgot to pay the bill.", line = "Restart the generator." },
	Quake = { title = "EARTHQUAKE", warn = "Get out of the red circles.", line = "Stay out of the red circles." },
	Jam = { title = "THE DOOR IS JAMMING", warn = "Hold the capsule door to force it open.", line = "Force the capsule door open." },
	Parcel = { title = "SPECIAL DELIVERY", warn = "Valuable, heavy, and it beeps. Everything hears it.", line = "Get the parcel. It beeps." },
	Bonus = { title = "HEAD OFFICE CALLING", warn = "Bring extra loot for 30% more pay.", line = "Extra loot %s of %s for +30%%" },
} :: { [string]: { title: string, warn: string, line: string } }

-- Head office is out of whatever the crew asked for. The second word is what they get.
RunText.Substitutes = { "Out of stock. You get a %s.", "Never heard of it. A %s will do.", "Too expensive. Enjoy the %s.", "Recalled. Replaced by a %s." }
-- The word is not on our list, but this is the closest thing we have.
RunText.Near = { "Close enough. You get a %s.", "Filed under: %s.", "Our nearest match is a %s." }
RunText.NoSuchProblem = "Not a listed problem, so:"
RunText.NoSuchPlace = "Cannot happen there, so:"

-- What the loudspeaker says. # is the thing, %s the corner of the map.
RunText.Loud = {
	Carry = "Somebody is carrying # in the %s.", Hold = "Somebody is holding # in the %s.", Run = "Somebody is running in the %s.",
	Walk = "Somebody is taking a walk in the %s.", Sneak = "Somebody is sneaking in the %s. Nicely done.",
	Praise = "Excellent work in the %s. Keep it up.", Nobody = "Nobody is doing anything. Thank you.",
	Where = { North = "north", South = "south", East = "east", West = "west", Middle = "middle" },
} :: any
-- The boss on the phone, one line after the other.
RunText.Call = { "So, about the numbers.", "Can you hear me?", "Let us circle back.", "I will be quick.", "As I said last time.", "One more small thing.", "This could be a letter." }

RunText.Phases = {
	Boarding = "WAITING FOR THE CREW",
	Write = "WRITE YOUR CONTRACT",
	Reveal = "THE CONTRACT",
	Travel = "ON THE WAY",
	Contract = "ON THE JOB",
	Excuse = "EXPLAIN YOURSELF",
	Vote = "END THE RUN OR GO DEEPER?",
	Ended = "RUN OVER",
}

RunText.Capsule = "CAPSULE" -- on every sign outdoors that points there

-- The plate that drops down when the doors are about to shut. Left: with the name of whoever pressed the button.
RunText.Closing = {
	Left = "%s IS LEAVING", Last = "DOORS CLOSING", Half = "30 SECONDS LEFT", Minute = "ONE MINUTE LEFT",
	Run = "Run to the capsule!", Back = "Time to head back.", Aboard = "You are aboard.",
}

-- What is locked away has to be opened first. What to do, and below it how.
RunText.LockGoals = { Code = "FIND THE CODE", Keycards = "FIND THE KEYCARDS", Generators = "START THE GENERATORS", Weight = "FILL THE SCALE", Bait = "FIND THE BAIT" } :: { [string]: string }
RunText.LockSigns = { Code = "Locked • needs a code", Keycards = "Locked • needs keycards", Generators = "Locked • needs power", Weight = "Locked • needs weight" } :: { [string]: string }

-- One line per notice: title, body, and which signal colour to use.
RunText.Locks = {
	Code = "Read the signs. Start with the star.",
	Keycards = "Find cards. A hunter may carry one.",
	Generators = "Find the red machine. Hold to start.",
	Weight = "Loan loot to the scale. Get it back.",
	Bait = "Find the food and lay it on the tray.",
} :: { [string]: string }

-- Stamped on the picture that comes out of the camera, and what was wrong with it.
RunText.Photos = {
	Good = { "LOVELY", "Marketing wants a poster." },
	Far = { "WHAT IS THAT?", "Too far away. Go closer." },
	Off = { "ARTISTIC", "It is not in the picture." },
	Blurred = { "BLURRED", "It was running. Let it calm down." },
	SamePose = { "SEEN IT", "Wait for a new pose or another spot." },
	NoView = { "NICE WALL", "Something is in the way." },
} :: { [string]: { string } }

-- On the slots and beside the aim of an item or ability. Wait and the rest of the reasons are in Notices.
RunText.Ballot = { Title = "PICK A CONTRACT", Levels = { "EASY", "MEDIUM", "HARD" }, Vote = "VOTE", Mine = "YOUR VOTE", Wait = "..." }
RunText.Shift = {
	Pick = "PICK YOUR MONSTER", Other = "%s IS PICKING", Traits = { "SPEED", "REACH", "ATTACK" }, Attack = "ATTACK",
	TipMine = "You get the green one when the clock ends.", Tip = "Get the duck home and leave. You have a 20 second head start.",
	Job = "CATCH THE CREW", Start = "CREW HEAD START %d", Back = "AWAY FROM THE DOOR %d", Points = '%d<font color="#FFFFFF" size="17"> PTS</font>',
	Round = "ROUND %d OF %d", Home = "CREW HOME", Late = "TIME UP", Title = "MONSTER OF THE MONTH", Leads = "IN THE LEAD", Wins = "%s is the monster of the month.", Away = "Away",
	Moves = { Charge = "CHARGE", Vanish = "VANISH", Honk = "HONK", Howl = "HOWL", Lunge = "LUNGE" },
}
RunText.Gear = { Yourself = "YOURSELF", Here = "HERE", Hold = "HOLD ON HERE", GearFar = "TOO FAR", GearHome = "TOO CLOSE TO THE DOOR", GearClose = "TOO CLOSE", Cancel = "LET GO TO USE IT" }

RunText.Notices = {
	GearEmpty = { "ALL USED UP", "It is full again in the next contract.", "info" },
	GearNot = { "NOT NOW", "Get free first.", "info" },
	GearInside = { "NOT IN HERE", "The boss has just cleaned the capsule.", "info" },
	GearArms = { "ARMS FULL", "Put it down first.", "warn" },
	GearWrapped = { "WRAPPED UP", "This one is well packed already.", "info" },
	GearFar = { "TOO FAR", "There is nothing to hold on to.", "info" },
	GearClose = { "TOO CLOSE", "Two steps back.", "info" },
	GearRoom = { "NO ROOM", "Nobody could land there.", "info" },
	GearHome = { "NOT THERE", "The way home stays free.", "warn" },
	GearBig = { "TOO BIG", "It did not even notice the staple.", "warn" },
	Clipped = { "CLIPPED", "An attention test. A friend can open it.", "warn" },
	Unclipped = { "FREE", "A colleague opened it.", "good" },
	HornTurned = { "HORN TURNED", "Next time it praises the wrong corner.", "good" },
	SnowHit = { "SNOWBALL", "Somebody got you. Get them back.", "info" },
	SnowThrown = { "GOT THEM", "%s has snow down the neck.", "info" },
	SnowStopped = { "RIGHT ON THE NOSE", "It shakes its head. Two seconds.", "good" },
	SnowUsed = { "NOT AGAIN", "It saw that one coming.", "info" },
	QuizRight = { "CORRECT", "%s more seconds on the clock.", "good" },
	QuizWrong = { "WRONG", "Everything nearby heard the buzzer.", "danger" },
	QuizNobody = { "NO ANSWER", "Step to one side, all of you.", "warn" },
	CallRings = { "YOUR PHONE", "Stand still to answer it.", "warn" },
	CallHello = { "HELLO? ANYBODY?", "Stand still. Mm-hm when he pauses.", "warn" },
	CallDone = { "GOOD TALK", "He feels heard. Carry on.", "good" },
	BossAngry = { "HE CALLS EVERYBODY", "All phones ring. Move.", "danger" },
	BellRung = { "DING", "That was loud. Sneak over bells.", "warn" },
	HandDried = { "WHOOSH", "Listen for the hum, or jump over it.", "warn" },
	Delivery = { "DELIVERY", "Signed for with your head. Watch shadows.", "warn" },
	Wriggling = { "IT WRIGGLES", "Stand still, or hand it to a friend.", "warn" },
	Settled = { "IT SETTLED", "Keep going.", "good" },
	JumpedDown = { "IT JUMPED DOWN", "Pick it up again.", "warn" },
	BigHead = { "BIG HEAD", "Sneak to get through narrow doors.", "warn" },
	Hiccups = { "HICCUPS", "Stand still for a moment to stop them.", "warn" },
	Ribbon = { "TIED TOGETHER", "Stay close. The ribbon pulls.", "warn" },
	YouAreIt = { "YOU ARE IT", "Monsters like you best. Touch a friend.", "danger" },
	NotIt = { "NOT IT ANY MORE", "Somebody else has that job now.", "good" },
	HiccupsGone = { "BETTER", "No hiccups for a while.", "good" },
	Clung = { "STUCK TO YOU", "Jump to shake it off.", "info" },
	Reinforcements = { "EXTRA STAFF", "%s has clocked in. Mind the new shift.", "danger" },
	TroubleHurry = { "SHIFT CHANGE", "Everything that hunts is a little faster now.", "warn" },
	TroubleDark = { "POWER SAVING", "Head office switched some lamps off.", "warn" },
	TroubleShutter = { "DETOUR", "A shutter came down. Hold its emergency exit.", "warn" },
	TroubleBeacon = { "TRACKING ON", "Your target has a beeper. Hunters hear it.", "danger" },
	Treasure = { "VALUABLE PROBLEM", "%s", "warn" },
	CratePower = { "NO POWER", "Start the red machine. It is marked now, also behind walls.", "info" },
	CrateCards = { "LOCKED", "It wants keycards. They are marked for a moment.", "info" },
	NeedBait = { "EMPTY TRAY", "Find all the bait first.", "info" },
	SneakCard = { "CAUGHT LOOKING", "Sneak behind it or knock it down.", "info" },
	ScaleEmpty = { "NO WEIGHT", "Hold loot to put it on the scale.", "info" },
	ScaleOld = { "NOT FROM HERE", "Only loot from this stop counts.", "info" },
	Unlocked = { "OFF THE LEASH", "Catch the target before it gets away.", "good" },
	WrongCode = { "WRONG NUMBER", "The alarm works. Start with Star again.", "warn" },
	Clue = { "FILE COPY", "%s", "info" },
	Glass = { "FRAGILE", "Walk to the parcel desk. No jumping or hits.", "info" },
	FeedNow = { "SNACK DUTY", "Carry it right up to the hunter.", "info" },
	InternPanic = { "INTERN SCREAMED", "Your position has been shared with management.", "warn" },
	ToolShort = { "NO CREDIT", "Earn more contract pay first.", "warn" },
	ToolCaught = { "PAPERWORK", "Please remain on file for one second.", "info" },
	ToolPush = { "PROMOTED", "You have been moved to another department.", "info" },
	Trophy = { "OFF DUTY", "%s dropped. Grab it before break ends!", "good" },
	HandsFull = { "POCKETS FULL", "You can carry four things. Drop one or go back.", "info" },
	ArmsFull = { "BOTH ARMS FULL", "Put that down first.", "info" },
	Full = { "FULL", "No room left. You still carry the rest.", "warn" },
	KitOne = { "ONE EACH", "Head office counted. Put yours back first.", "info" },
	NoCamera = { "NICE POSE", "A camera would help. It is on the rack.", "info" },
	Netted = { "NETTED", "It slows down for a moment. Hurry.", "good" },
	NetMissed = { "NICE THROW", "You caught some air. Get closer.", "info" },
	HornMissed = { "HONK", "Nobody there to impress. Point it at one.", "info" },
	WhistleFar = { "NO ANSWER", "It cannot hear you from here.", "info" },
	WhistlePanic = { "NOT NOW", "It is busy panicking. Try again shortly.", "warn" },
	CoverWorn = { "COSY WORN OUT", "The parcel hums again. Walk faster.", "warn" },
	CopyBack = { "RETURNED TO SENDER", "What you left behind is in the capsule.", "info" },
	ToolStays = { "BORROWED", "Head office wants its tools back. They stay with you.", "info" },
	NotYours = { "NOT YOUR LOCKER", "Only its owner can open it.", "warn" },
	Gone = { "GONE", "Somebody was faster.", "info" },
	DropInside = { "NO LITTERING", "Put it in your locker or on a cargo shelf.", "info" },
	Hit = { "OUCH", "Watch the painted lanes.", "danger" },
	HitDropped = { "OUCH", "You dropped what was in your hand.", "danger" },
	Down = { "YOU ARE DOWN", "You will wake up in your seat.", "danger" },
	DownCarry = { "YOU ARE DOWN", "A teammate can carry you to the capsule.", "danger" },
	MateDown = { "TEAMMATE DOWN", "Carry %s to the capsule.", "danger" },
	PickedUp = { "GOING FOR A RIDE", "A teammate is carrying you.", "info" },
	Saved = { "SAVED", "You wake up when the doors shut.", "good" },
	SavedMate = { "CREW SAVED", "They wake up when the doors shut.", "good" },
	CrewLeft = { "CREW LEFT BEHIND", "Head office takes %d%% off the contract pay.", "warn" },
	Bite = { "BITTEN", "Running is not enough. Hide, or use a staff door.", "danger" },
	Charge = { "RAMMED", "It runs where you are heading. Turn back as it lets go.", "danger" },
	LeftOutside = { "LEFT OUTSIDE", "You woke up in your seat, empty-handed.", "warn" },
	JobDone = { "CAUGHT", "Carry it to the capsule. It will not shut up.", "warn" },
	TargetDown = { "IT IS ON THE FLOOR", "Somebody pick it up. It is worth your pay.", "warn" },
	KickedOff = { "IT ROLLS", "Now kick it all the way into the capsule.", "warn" },
	Delivered = { "JOB DONE", "It is aboard. Leave with the green button, or get more loot.", "good" },
	TaskStep = { "WELL DONE", "That makes %s. Head office ticks a box.", "good" },
	BringFirst = { "EMPTY HANDS", "Bring something. The marker shows where.", "info" },
	BagFull = { "HANDS FULL", "Deliver what you carry first.", "info" },
	Find = { "WHAT A FIND", "%s", "good" },
	Watched = { "SOMEBODY IS WATCHING", "Lure the monster away first.", "warn" },
	Blurred = { "BLURRED", "It was running. Give it a moment to calm down.", "warn" },
	SamePose = { "SAME PICTURE AGAIN", "Wait for a new pose, or for another spot.", "info" },
	NoView = { "NICE WALL", "Something is in the way.", "info" },
	HoppedOff = { "IT HOPPED OFF", "Sneak up on the small ones.", "warn" },
	ItHides = { "IT PANICKED", "It ran off and hides. Fetch it.", "warn" },
	ItLostYou = { "IT LOST YOU", "It waits where it saw you last. Slow down.", "warn" },
	ItWandered = { "IT GOT DISTRACTED", "Say hello again, and it comes along.", "info" },
	TheyNoticed = { "THE ALARM GOES OFF", "They found the cardboard. Run.", "danger" },
	Cardboard = { "THAT ONE WAS FAKE", "The real one is about %s steps from there.", "info" },
	PinataBroke = { "IT BURST", "Sweets everywhere. Walk over every one.", "good" },
	Crumbed = { "RUN OVER BY A BISCUIT", "It only runs straight. Step aside.", "danger" },
	Laced = { "TIED TOGETHER", "You can only hop. A friend holds E to untie you.", "warn" },
	Untied = { "UNTIED", "Both shoes are your own again.", "good" },
	StormComes = { "SIREN", "A tornado lands in 4 seconds. Get behind something solid.", "danger" },
	Whirled = { "WHEEE", "It is going to throw you. Look where you land.", "danger" },
	SetDown = { "HARD LANDING", "It leaves you alone for 12 seconds.", "warn" },
	HappyBirthday = { "HAPPY BIRTHDAY", "Somebody sings for %s. Monsters hear it.", "warn" },
	Tentacled = { "IT TOOK IT", "A loud noise beside it gets it back.", "warn" },
	Tongued = { "SLURP", "Furniture between you stops the tongue.", "danger" },
	Snapped = { "SNAP", "That was not a log.", "danger" },
	Listed = { "ON THE LIST", "He is checking it twice.", "info" },
	Nibbled = { "NIBBLED", "Something ran over your shoe.", "info" },
	RaceStarted = { "RUN!", "Five flags. The first one is lit.", "warn" },
	FlagDone = { "NEXT FLAG", "Flag %s is lit. Run.", "good" },
	RaceLate = { "TOO SLOW", "Ring the bell and try again.", "warn" },
	RaceRest = { "STILL RINGING", "Give the bell a moment.", "info" },
	TrophyWon = { "WINNER", "It comes along now. Carry it home.", "good" },
	TurtleGoes = { "OFF IT GOES", "It knows the way. Keep it calm.", "good" },
	TurtleHeavy = { "IT WALKS ITSELF", "Nobody lifts a turtle.", "info" },
	TurtleHides = { "HEAD IN", "Something scared it. Six seconds.", "warn" },
	TurtleSalad = { "SALAD", "It walks a little faster now.", "good" },
	MapHeld = { "YOU HAVE THE MAP", "Press OPEN to read it.", "info" },
	MapAlone = { "STAND STILL", "Then the map shows you the cross.", "info" },
	MapHelp = { "FOLLOW A DOT", "The dots are your crew. Let one lead you.", "info" },
	MapLead = { "LEAD THE WAY", "%s sees only the map. Walk ahead.", "info" },
	ChestUp = { "FOUND IT", "A whole chest. Carry it home.", "good" },
	DogRuns = { "TOO FAST", "Wait until its battery is flat.", "info" },
	DogWound = { "WOUND UP", "It is yours until the key stops.", "good" },
	DogLow = { "KEY RUNS DOWN", "Wind it up again soon.", "warn" },
	DogStopped = { "OUT OF SPRING", "It stands there. Wind it up.", "warn" },
	DogBusy = { "ONE AT A TIME", "It is still fetching or resting.", "info" },
	Hugged = { "GROUP HUG", "It lets go in five seconds.", "warn" },
	Trampled = { "EXCUSE ME", "The elephant did not look.", "danger" },
	Tolled = { "NO TICKET", "You owe him two things now.", "danger" },
	Snipped = { "SNIP", "It only reaches sideways.", "danger" },
	Echoed = { "FOUND YOU", "Stand still when the ring comes.", "danger" },
	Drummed = { "NO RUNNING", "He takes it very seriously.", "danger" },
	Helped = { "HELPED", "He meant well.", "info" },
	BabyAsleep = { "SHHH", "It is asleep again.", "good" },
	ElephantFriend = { "FRIEND", "It carries one heavy thing for you.", "good" },
	ElephantHeavy = { "TOO LIGHT", "Only heavy things go on its back.", "info" },
	ElephantStranger = { "WHO ARE YOU?", "Feed it first.", "info" },
	ElephantLoaded = { "LOADED", "It walks to the capsule now.", "good" },
	ElephantUnloaded = { "DELIVERED", "It is lying by the capsule door.", "good" },
	TollEmpty = { "NOTHING TO GIVE", "Stand still in front of him.", "info" },
	TollPaid = { "TOLL PAID", "Everybody may pass for a minute.", "good" },
	TollMore = { "ONE MORE", "You still owe him something.", "warn" },
	TollMercy = { "GO ON THEN", "The way is free, but not for long.", "good" },
	PocketOpen = { "POCKET OPEN", "Your thing fell on the floor.", "warn" },
	BatFound = { "IT HEARD YOU MOVE", "Stand still. Now.", "danger" },
	BatFurniture = { "YOU ARE A CHAIR", "Well done. Keep it up.", "good" },
	Saluted = { "AT EASE", "He marches behind you. Find a lock.", "good" },
	NotYourGuard = { "NOT YOUR GUARD", "Duck twice in front of him.", "info" },
	NutCracked = { "CRACKED", "The nutcracker opened it.", "good" },
	NothingToCrack = { "NO NUT HERE", "Take him to a lock or a crate.", "info" },
	NoobFriend = { "NEW COLLEAGUE", "Look at a thing and press POINT.", "good" },
	PointedAt = { "ON IT", "Let us see what comes back.", "good" },
	PointedNowhere = { "WHICH ONE?", "Look at something light on the floor.", "info" },
	Naughty = { "NAUGHTY LIST", "Santa took it. Hit his sack.", "warn" },
	Present = { "A PRESENT", "Empty hands are nice hands.", "good" },
	SackOpen = { "THE SACK BURST", "Everything rolled out.", "good" },
	Handbagged = { "THE HANDBAG", "She only wanted some company.", "danger" },
	OnMyArm = { "SUCH A NICE HELPER", "Walk her to any seat.", "good" },
	Biscuit = { "A BISCUIT", "She sits and knits. You feel better.", "good" },
	LuckySweets = { "SWEETS", "It rains. You feel better.", "good" },
	LuckyLight = { "LIGHT AS AIR", "Jump.", "good" },
	LuckyDoor = { "A NEW DOOR", "Something broke open nearby.", "good" },
	LuckyHop = { "IT HOPPED", "Right out of your arms.", "warn" },
	LuckyCall = { "IT CALLS", "Everything heard that.", "danger" },
	LuckyGlue = { "STICKY", "Your feet are glued for a moment.", "warn" },
	LuckyOpen = { "IT OPENS", "A little something on top.", "good" },
	Lagged = { "LAG", "Where were you just now?", "warn" },
	RedHonk = { "HONK", "That was a red light.", "danger" },
	Tickle = { "AH... AH...", "Turn away from the crew.", "warn" },
	Sneezed = { "CHOO", "Bless you.", "info" },
	Blown = { "SNEEZED AT", "Right in front of it.", "info" },
	Stuck = { "IT WILL NOT FIT", "Close the umbrella at the door.", "warn" },
	Draught = { "A DRAUGHT", "The umbrella pulls.", "info" },
	Shaded = { "BOINK", "The umbrella took it.", "good" },
	StarOut = { "IT WENT OUT", "Watch for the next one.", "warn" },
	StarFell = { "A STAR FELL", "Look for the beam.", "info" },
	CrownSlip = { "IT SLIPPED OFF", "Give it a moment, then put it back on.", "warn" }, -- alone
	CrownRest = { "NOT YET", "The crown is still catching its breath.", "info" },
	CrownFell = { "IT SLIPPED OFF", "Somebody else has a go.", "warn" },
	HotPotato = { "TOO HOT", "Throw it sooner, or let it cool.", "warn" },
	Cracked = { "CRACK", "Three cracks and it is scrambled.", "warn" },
	Scrambled = { "SCRAMBLED", "The hen laid a new one, far away.", "danger" },
	Hatched = { "IT HATCHED", "The chick follows you. It is worth more.", "good" },
	Braver = { "THE TEDDY TOOK IT", "It fell. You did not get hurt.", "good" },
	Shy = { "IT IS SHY", "Empty hands, and no running.", "warn" },
	TooFast = { "TOO FAST", "Stand in its way, or block it in.", "info" },
	Shaken = { "DOWN YOU GO", "Crouch, or stand in a doorway.", "warn" },
	Golden = { "SOLID GOLD", "Worth more, and heavier.", "good" },
	Statued = { "A GOLDEN STATUE", "That was your one. Run.", "good" },
	Spotlit = { "IN THE SPOTLIGHT", "Everybody heard that. Keep moving.", "danger" },
	TaskDropped = { "SOMETHING FELL DOWN", "A teammate dropped it. The marker shows where.", "warn" },
	Rubble = { "MIND YOUR HEAD", "A shadow on the floor means something is falling.", "danger" },
	Shelf = { "TIMBER", "Shelves fall over when something runs into them.", "danger" },
	Stomp = { "STEPPED ON", "It aims where you are heading. Change direction.", "danger" },
	Club = { "FLATTENED", "The tail passes over your head close to its feet.", "danger" },
	Bitten = { "EATEN, BRIEFLY", "It spat you out. It only sees what moves.", "danger" },
	Beam = { "TOASTED", "Step off the red line, sideways.", "danger" },
	Burn = { "HOT CRYSTALS", "Do not stand in them.", "danger" },
	Grabbed = { "GRABBED", "They are slow. Keep moving and do not get cornered.", "danger" },
	Chilled = { "BRRR", "It went right through you. You are slower for a moment.", "danger" },
	Statue = { "IT MOVED", "Keep looking at it while you back away.", "danger" },
	Honked = { "HONK", "Stay away from presents.", "danger" },
	Webbed = { "CAUGHT IN A WEB", "It jumps into the red circle. You are slower for a moment.", "danger" },
	Jaws = { "SHARK", "Stand on something, or stand still. It hears your steps.", "danger" },
	Zapped = { "ZAPPED", "Step off the red line, sideways.", "danger" },
	Slimed = { "SLIMED", "Leave the red circle. You are slower for a moment.", "danger" },
	Boned = { "BONED", "The arm comes back. Step aside twice.", "danger" },
	Drained = { "BITTEN BY BATS", "Leave the red lane. After a bite it is faster.", "danger" },
	LetGo = { "IT LETS GO", "Not this close to the capsule, or with full arms.", "info" },
	Abducted = { "ABDUCTED", "Run from the light, then leave the circle.", "danger" },
	Howled = { "WEAK KNEES", "Its howl slows everybody who is near.", "warn" },
	Clawed = { "CLAWED", "It swings three times. Keep running.", "danger" },
	Lassoed = { "COME HERE", "Step off the red line, sideways.", "danger" },
	Frogged = { "YOU ARE A FROG", "Frogs are small, hard to see and have no pockets.", "danger" },
	Unfrogged = { "RIBBIT NO MORE", "You are yourself again.", "good" },
	FrogHands = { "RIBBIT?", "Frogs cannot pick anything up. It passes.", "warn" },
	Cannon = { "BOOM", "They walk towards you. Go sideways.", "danger" },
	Torched = { "WELL DONE", "Leave the red lane, sideways.", "danger" },
	Scorched = { "HOT HOT HOT", "Burning things hurt. They burn out soon.", "danger" },
	Quaked = { "SHAKEN", "Jump over the wave.", "danger" },
	Hurled = { "SPECIAL DELIVERY", "It throws furniture. Leave the red circle.", "danger" },
	Swallowed = { "SWALLOWED", "Jump again and again to get out!", "danger" },
	SpatOut = { "PTOOEY", "You are out. A bit sticky.", "good" },
	Stung = { "STUNG", "Stand still and they lose interest.", "danger" },
	Orbed = { "ZAPPED BY MAGIC", "Lead the ball into a wall, or into him.", "danger" },
	Caged = { "BURNED", "The ring has one gap. Run through it.", "danger" },
	Frozen = { "FROZEN", "A colleague can break the ice. It melts soon.", "danger" },
	Stomped = { "STOMPED", "Every beat lands where you just stood.", "danger" },
	Nipped = { "NIPPED", "Geese do not need a reason.", "danger" },
	Snatched = { "MINE NOW", "It took your %s. Follow the honking and corner it.", "danger" },
	Detained = { "DETENTION", "A friend can sign you out. Or wait.", "warn" },
	SignedOut = { "SIGNED OUT", "Off you go. Walking.", "good" },
	Released = { "DETENTION IS OVER", "Off you go. Walking.", "good" },
	Pecked = { "FULL OF STRAW", "Stay quiet and it cannot move.", "danger" },
	Snowballed = { "SNOW ALL OVER", "Warm lamps melt it. Looking stops it.", "danger" },
	Loafed = { "IT DID NOTHING", "As usual.", "warn" },
	Pawed = { "CAUGHT TO PLAY WITH", "Drop something shiny. Or wait.", "danger" },
	PutDown = { "PUT DOWN", "You have a head start. Go!", "good" },
	Copied = { "COPIED", "It wears your face now. Yours comes back soon.", "danger" },
	Thawed = { "ICE BROKEN", "Thank your colleague.", "good" },
	NoHands = { "NO HANDS FREE", "Not right now.", "warn" },
	Shadowed = { "BEHIND YOU", "Smoke? Leave the red circle at once.", "danger" },
	Starred = { "OUCH, STATIONERY", "The stars fly in a fan. Stand between two.", "danger" },
	Lava = { "HOT FLOOR", "Leave the orange circles. Jumping helps.", "danger" },
	Meteor = { "METEOR", "It lands in the red circle. Keep moving.", "danger" },
	Moved = { "YOU MOVED", "When the music stops, stand still. Everything heard you.", "danger" },
	Swapped = { "SWAPPED", "You are somewhere else now.", "info" },
	-- What a target does to you, see Tricks
	Kicked = { "KICKED", "Never from behind. Walk round to the front.", "danger" },
	Slipped = { "WHOOPS", "Banana peel. Sneak over it, or let a hunter find it.", "danger" },
	Flushed = { "FLUSHED", "Now it has to fill up. Grab it, quick!", "warn" },
	TooHot = { "TOO HOT", "Let a teammate hold it, or put it down until your hands cool.", "danger" },
	CrownTurn = { "NOT YOU AGAIN", "Somebody else has to wear the crown first.", "info" },
	StillHot = { "OW, STILL HOT", "Your hands need a moment.", "info" },
	Spicy = { "SPICY", "Do not run right behind it.", "danger" },
	Layer = { "ONLY A LAYER", "You got the outside. Grab the rest.", "warn" },
	Fake = { "JUST CRUMBS", "That slice was a fake. Get the others.", "warn" },
	Stolen = { "HEY! THIEF!", "It took what was in your hand. Catch it or tire it out.", "warn" },
	Flopped = { "FLOP", "It jumps where you look. Aim at the capsule.", "info" },
	Popped = { "POP", "The next balloon floats up somewhere else.", "warn" },
	-- What only one place does, see Places
	Offer = { "SPECIAL OFFER", "%s pays double. Grab it while it glows!", "good" },
	Dragged = { "FOUND YOU", "It saw you climb in. Hide before it looks.", "danger" },
	Stuffy = { "GYM SOCKS", "Nobody can stay in there for longer.", "info" },
	-- Candyland, see CandyActs
	CandyStuck = { "STUCK IN CARAMEL", "A colleague can pull you out. Or wade.", "warn" },
	CandyPulled = { "UNSTUCK", "Somebody owes somebody a favour.", "good" },
	CandySweet = { "SUGAR RUSH", "Run! It will not last.", "good" },
	CandyNoSweet = { "ONE A MINUTE", "This machine has given you yours.", "info" },
	CandyBridge = { "CRUNCH", "The wafer broke. It grows back.", "warn" },
	CandySank = { "TOO HEAVY TO SWIM", "You let go of it. It floats home.", "warn" },
	CakeLit = { "BLOW!", "All eight, before they light again.", "info" },
	CakeOpen = { "MAKE A WISH", "The cake opens.", "good" },
	CakeRelit = { "THEY ARE BACK", "Those candles are stubborn.", "info" },
	-- Under water, see DeepActs
	DeepTurtle = { "TURTLE TAXI", "Off to the nearest bell. Your hand is empty.", "info" },
	DeepLow = { "AIR IS LOW", "Find a bell, a vent, a dome or a friend.", "danger" },
	DeepSong = { "WHALE SONG", "Everybody is full of air again.", "good" },
	-- The jungle, see JungleActs
	VineFull = { "ARMS FULL", "You cannot hang on with something this heavy.", "warn" },
	VineTired = { "TIRED ARMS", "You had to let go.", "info" },
	VineBack = { "BACK YOU GO", "That jump did not count.", "info" },
	VineTook = { "TAKEN ALONG", "Somebody on a vine took it with them.", "info" },
	VineGot = { "GOT IT", "You took it along in full swing.", "good" },
	BridgeWorn = { "CREAK", "Two planks left on this bridge.", "warn" },
	BridgeTorn = { "SNAP", "The bridge hangs down. It is a ladder now.", "warn" },
	PlantHeld = { "IT TICKLES", "The plant likes you. A friend can free you.", "warn" },
	PlantFed = { "NOM NOM", "It chews for a while. It comes back polished.", "good" },
	PlantDone = { "PTUI", "Polished, and worth a quarter more.", "good" },
	PlantWoke = { "IT WOKE UP", "It spat out something golden.", "good" },
	StoneSoon = { "RUMBLE", "Get out of the way. Or into a niche.", "danger" },
	StoneFair = { "A FAIR SWAP", "The plate did not notice. Well done.", "good" },
	StoneHit = { "FLAT", "You are fine. Mostly.", "danger" },
	PerchCreak = { "THE ROPES CREAK", "This platform is about to come down.", "warn" },
	-- The swimming pool, see PoolActs
	PoolBell = { "WAVES IN FOUR SECONDS", "Hold on to a ladder or a column.", "danger" },
	PoolWhistle = { "TWEEEET!", "blew the whistle. Nothing in the water moves.", "info" },
	PoolSoon = { "OUT OF BREATH", "The whistle needs a moment. So does he.", "info" },
	PoolPlug = { "THE PLUG IS OUT", "50 seconds of dry pool. There is a door.", "good" },
	PoolFill = { "WATER IS BACK", "Out of the basin. Nicely, in a line.", "danger" },
	PoolOut = { "RINSED OUT", "The water set you down on the edge.", "info" },
	PoolCough = { "COUGH, COUGH", "You were down there for very long.", "warn" },
	PoolWarm = { "WELL DONE", "A fifth faster for a minute.", "good" },
	PoolSteam = { "STEAM", "Nobody sees further than 15 studs.", "info" },
	PoolFloats = { "IT FLOATS", "Too heavy to swim with. Push it instead.", "info" },
	PoolDry = { "DRY AGAIN", "No more prints.", "good" },
	PoolHome = { "WASHED HOME", "It floated all the way to the capsule.", "good" },
	PoolDiver = { "NEW RECORD", "Yellow: the best thing under water.", "good" },
	PoolKey = { "NUMBER 74", "One locker in this building fits.", "good" },
	PoolLocker = { "STILL PACKED", "Somebody left in a hurry in 1974.", "good" },
	-- The zoo, see ZooActs
	ZooHands = { "HANDS FULL", "A bucket takes both of them.", "warn" },
	ZooBucketFruit = { "A BUCKET OF FRUIT", "For the hippo, the meerkats or the monkeys.", "info" },
	ZooBucketFish = { "A BUCKET OF FISH", "For the penguins, the flamingos or the lion.", "info" },
	ZooBucketLeaves = { "A BUCKET OF LEAVES", "The giraffes have been waiting all day.", "info" },
	ZooPutDown = { "BUCKET GONE", "You needed your hands. The kitchen has more.", "info" },
	ZooHungry = { "FEEDING TIME", "Buckets stand in the kitchen.", "info" },
	ZooWrong = { "NO THANK YOU", "They eat something else. Look at the trough.", "warn" },
	ZooFull = { "STILL CHEWING", "They do what they can already.", "info" },
	ZooAway = { "NOBODY HOME", "They have gone for a walk.", "info" },
	ZooHippo = { "SAY AAAH", "The hippo keeps its mouth open for a minute.", "good" },
	ZooGiraffes = { "HEAD DOWN", "Stand on it. It goes up to the lookout.", "good" },
	ZooPenguins = { "THE MARCH", "Twelve penguins. Nothing steps over them.", "good" },
	ZooFlamingos = { "ONE OF US", "Stand still in the pond. You are a flamingo.", "good" },
	ZooMeerkats = { "ON GUARD", "They point at the nearest hunter.", "good" },
	ZooLion = { "SOUND ASLEEP", "Nothing wakes the lion for a minute.", "good" },
	ZooMonkeys = { "FRIENDS NOW", "The monkeys have something for you.", "good" },
	ZooSpat = { "PTUI", "The hippo is done. You are wet.", "info" },
	ZooStole = { "HEY!", "A monkey has it. Look in the tyre.", "warn" },
	ZooRoar = { "ROAR!", "The lion is awake. Every hunter near it runs.", "good" },
	ZooHidesFlamingo = { "ON ONE LEG", "Nobody can tell you apart. Do not move.", "good" },
	ZooHidesChameleon = { "PART OF THE WALL", "Nobody sees you while you stand still.", "good" },
	ZooHidesParrots = { "FEATHERS EVERYWHERE", "Nobody sees you. Everybody heard you.", "good" },
	ZooCaged = { "CAGE SWAPPED", "It sits behind bars. For 25 seconds.", "good" },
	ZooAgain = { "IT KNOWS THIS ONE", "That gate does not hold it twice.", "warn" },
	ZooTorn = { "GATE BROKEN", "This one never shuts again.", "warn" },
	ZooView = { "WHAT A VIEW", "Red: whatever hunts. Yellow: the objective.", "info" },
	ZooLicked = { "TIME TO GO", "A giraffe has put you back down.", "info" },
	ZooTwins = { "TWO LEVERS", "Hold both at once. A bucket is heavy, too.", "info" },
	ZooHung = { "THAT HOLDS", "Now the other lever.", "good" },
	ZooGold = { "THE GATE IS OPEN", "Something golden stands in there.", "good" },
	ZooTrain = { "ALL ABOARD", "Once round in 80 seconds. Jump to get off.", "info" },
	ZooHeavy = { "LAST WAGON", "Heavy things ride at the very back.", "info" },
	ZooSeats = { "FULL", "Two in every wagon.", "info" },
	ZooNose = { "FREE RIDE", "The train takes you to the next bend.", "info" },
	ZooWhistled = { "TWEET", "Every gate in the zoo shuts.", "good" },
	ZooHabitat = { "YOUR HABITS", "Stay, and listen to what it says about you.", "info" },
	-- The moon, see MoonActs
	MeteorWarn = { "METEOR SHOWER", "The lamps are red. Get under something.", "danger" },
	MeteorHit = { "OUCH, A SPACE PEBBLE", "A roof would have helped.", "info" },
	RoverOn = { "YOU ARE DRIVING", "It sweeps your footprints away. Jump to get off.", "info" },
	RoverSeat = { "PASSENGER", "Jump to get off.", "info" },
	-- The volcano, see VolcanoActs
	LavaWarn = { "THE GROUND GLOWS", "The lava is coming. Get one step up.", "danger" },
	LavaHop = { "HOT FEET", "Your trousers are smoking.", "danger" },
	LavaSlab = { "BLACK SLAB", "Whoever lies there floats to the shore.", "info" },
	Pumped = { "PUMPING", "The lava stands still for a while.", "good" },
	Crusted = { "IT HOLDS", "Cross the crust before it melts.", "good" },
	Vented = { "WHOOSH", "The steam put you one step up.", "good" },
	Lifted = { "GOING UP", "Hold on to your lunch.", "info" },
	-- The arctic, see ArcticActs
	IceCold = { "FROZEN STIFF", "A colleague can break you out. Or wait.", "danger" },
	Dunked = { "SPLASH", "Wet is twice as cold. Get to a fire.", "danger" },
	Kindled = { "FIRE LIT", "Stand close. It burns for a minute.", "good" },
	GustOut = { "A GUST", "The wind blew a fire out.", "warn" },
	Cocoa = { "HOT CHOCOLATE", "The cold cannot touch you for a while.", "good" },
	CocoaGone = { "ONE EACH", "You have had your cup.", "info" },
	AuroraWarm = { "THE LIGHTS LIKE YOU", "No more cold for you on this job.", "good" },
	MammothThawed = { "HE SAYS THANKS", "The mammoth left you something.", "good" },
	Lit = { "YOU MADE FIRE", "Nothing comes near it. For 20 seconds.", "good" },
	RunOver = { "RUN OVER", "Get off the road when it honks.", "danger" },
	Cab = { "TAXI!", "Stand clear. It does not stop for anybody.", "good" },
	StormSoon = { "SANDSTORM!", "Get into a safe building, or hold on to your hat.", "warn" },
	StormOver = { "CLEAR SKIES", "You can see again. So can they.", "info" },
	StormBuried = { "CLEAR SKIES", "The storm buried something new. Look for spades.", "good" },
	Chest = { "TREASURE!", "%s dug up a chest. Carry it home, all of it.", "good" },
	DugLoot = { "BURIED LOOT", "Somebody hid this from the taxman.", "good" },
	DugBones = { "OLD BONES", "Employee of the month, 1974.", "info" },
	Scorpions = { "SCORPIONS!", "You dug up their living room. It was loud, too.", "warn" },
	TombBars = { "CLUNK!", "The bars are up. Turn the mirrors to the sun.", "good" },
	TombFree = { "LET THERE BE LIGHT", "The cat is free. It has been waiting for you.", "good" },
	TombWakes = { "IT NOTICED!", "The door shuts in 30 seconds. Run!", "danger" },
	TombShut = { "SHUT", "Push the door from inside. It takes longer now.", "warn" },
	Darts = { "DARTS!", "Mind the loose stones. They sit a little crooked.", "danger" },
	Spikes = { "MIND THE GAP", "Back to the start. Try the bridge.", "danger" },
	LiftGoes = { "DOORS CLOSING", "Nobody knows where. Not even the lift.", "info" },
	LiftComes = { "LIFT COMING", "From wherever it was.", "info" },
	LiftMoves = { "LIFT BUSY", "It is on its way somewhere.", "info" },
	LiftRests = { "LIFT RESTING", "It needs a moment. So would you.", "info" },
	LiftHere = { "ALREADY HERE", "The gate is open. Step in.", "info" },
	LiftBell = { "DING!", "This is your floor now.", "info" },
	Thirteen = { "FLOOR 13", "That button does not exist.", "good" },
	ThirteenOver = { "GOING BACK", "The lift has other plans.", "warn" },
	KeyTaken = { "A KEY", "Find the door with the same picture.", "good" },
	KeyLeft = { "KEY DOWN", "A key was left behind.", "info" },
	NoKey = { "LOCKED", "Find the key with the same picture.", "info" },
	KnockQuiet = { "SILENCE", "Nobody is home. Probably.", "good" },
	KnockCough = { "*COUGH*", "Somebody is in there.", "warn" },
	Pillow = { "PILLOW!", "The guest would like some quiet.", "danger" },
	Snack = { "TASTY", "It goes on the crew's bill.", "good" },
	NotHungry = { "NOT HUNGRY", "You are fine. Save the money.", "info" },
	RopeCut = { "TIMBER!", "The chandelier takes the stairs down.", "good" },
	Bonked = { "BONK", "That one was expensive.", "danger" },
	PianoOn = { "ENCORE!", "Nobody can stop listening. Keep playing.", "good" },
	BeltsTurn = { "MIND YOUR FEET", "All belts turn round for 30 seconds.", "warn" },
	BeltsBack = { "AS YOU WERE", "The belts run to the carousel again.", "info" },
	BeltsWait = { "NOT YET", "The belts need a little rest.", "info" },
	BeltJam = { "BELT STUCK", "Something heavy lies in a curtain.", "info" },
	GateFound = { "NOW BOARDING", "Somebody left a thing in here. Take it.", "good" },
	ArchRings = { "BEEP BEEP!", "One thing each, or the arch tells everybody.", "danger" },
	ArchDown = { "NOTHING TO DECLARE", "That arch will never beep again.", "good" },
	FlapsDown = { "ALL FLIGHTS LATE", "The big board has come down.", "info" },
	CaseRings = { "RING RING!", "It was an alarm clock. Look what it sat in.", "good" },
	PilotUp = { "GOOD MORNING!", "The pilot points at the best thing in here.", "good" },
	TideSoon = { "THE HORN!", "The sea comes in. Get a board or climb up.", "warn" },
	Gifts = { "WASHED UP", "The sea left something in the sand.", "good" },
	Surfing = { "SURF'S UP", "Stay on water to keep your speed.", "good" },
	NoWaves = { "NO WAVES", "Stand in water to take a board.", "info" },
	Alarmed = { "ALARM!", "Everything heard that. Jump, or wait.", "danger" },
	WhaleGo = { "WHALE GOING DOWN", "Whoever stands under it should not.", "good" },
	Whaled = { "WHALED", "Head office counts that as a workplace accident.", "danger" },
	Fused = { "BEAMS OFF", "For 16 seconds the museum is yours.", "good" },
	-- The tall halls, see HallActs
	Horn = { "SEEN", "The searchlight found %s. Everything heard the horn.", "danger" },
	LightOff = { "LIGHT OFF", "The searchlight rests for 30 seconds.", "good" },
	BreakBell = { "BREAK TIME", "The bell rings. They all go to the yard.", "good" },
	Basket = { "BASKET", "%s scores. The bell needs a minute.", "good" },
	Heavy = { "TOO HEAVY", "The bars help when the hall floats.", "info" },
	Posted = { "SENT", "It lies in the cargo rack of your ship.", "good" },
	TooBig = { "TOO BIG", "Only small things fit in the tube.", "info" },
	NothingToPost = { "NOTHING TO SEND", "Hold a small thing, then send it.", "info" },
	CandlesLit = { "GOOD MANNERS", "All candles are lit, and the portraits look where the loot is.", "good" },
	CandlesOut = { "HOW RUDE", "Something broke. The house put its candles out.", "info" },
	Knocked = { "KNOCK KNOCK", "The rope holds. %s more to go.", "info" },
	HallFalls = { "HEADS UP", "Something big is coming down.", "danger" },
	Loaded = { "KEEP YOUR ARMS IN", "Three, two, one ...", "info" },
	Landed = { "PERFECT LANDING", "It broke your fall.", "good" },
	CannonFull = { "TOO HEAVY", "The cannon takes one person at a time.", "info" },
	Flung = { "THERE IT GOES", "Look for it in front of the capsule.", "good" },
	NoAmmo = { "NOTHING TO THROW", "Hold some loot first.", "info" },
	Echo1 = { "SHHH", "The ceiling is listening. Sneak to calm it.", "warn" },
	Echo2 = { "IT CREAKS", "One more loud noise and stones come down.", "danger" },
	Echo3 = { "IT COMES DOWN!", "Dust and a ring show where. Step aside.", "danger" },
	TradeEmpty = { "NOTHING TO TRADE", "Hold some loot, then lay it on the stone.", "info" },
	TradeHeavy = { "TOO BIG FOR IT", "The stone only takes what fits in one hand.", "info" },
	TradeNo = { "NO, THANKS", "The grave does not want that one.", "info" },
	TradeTook = { "UNDER REVIEW", "The grave thinks about it for 3 seconds.", "info" },
	TradeUp = { "GOOD DEAL", "%s. One rarity better.", "good" },
	TradeSame = { "FAIR ENOUGH", "%s. Just as good as yours.", "info" },
	Fare = { "DIRECT HIT", "It did not look left and right.", "good" },
	TractorDrive = { "KEEP ROLLING", "You have the wheel. Keep off the trees.", "info" },
	TractorEmpty = { "OUT OF FUEL", "Look for a yellow can. It holds 40 seconds.", "warn" },
	TractorFull = { "FILLED UP", "40 more seconds of very loud driving.", "good" },
	TractorCan = { "SMELLS LIKE WORK", "Take the can to the tractor.", "info" },
	TractorOneCan = { "ONE CAN EACH", "Head office counts your arms.", "info" },
	TractorArms = { "BOTH ARMS FULL", "The driver needs two hands. Take the trailer.", "info" },
	TractorLost = { "ON FOOT AGAIN", "The can is back where it was.", "info" },
	Rang = { "IT RINGS FAR AWAY", "In %s. Whatever listens goes there now.", "good" },
	Blocked = { "SOMEBODY IS IN THE WAY", "Head office cares about fingers.", "info" },
	Jammed = { "RIGHT ON THE HEAD", "It is stunned, and the gate is jammed.", "good" },
	Peek = { "IT IS LOOKING IN", "Do not move a muscle.", "warn" },
	Repaired = { "LIGHTS ON", "Nobody has to pay the bill now.", "good" },
	PaidBill = { "LIGHTS ON", "Head office paid the bill. Reluctantly.", "info" },
	Forced = { "DOOR OPEN", "That will leave a mark.", "good" },
	BonusReady = { "BONUS SAFE", "That is enough extra loot. Now bring it home.", "good" },
	BonusPaid = { "BONUS PAID", "Head office liked the extra loot.", "good" },
	NotDone = { "NOT YET", "Finish the objective first.", "info" },
	Late = { "WELCOME BACK", "Your seat and locker are where you left them.", "good" },
	ExcuseCensored = { "HEAD OFFICE SAID NO", "Some of your words are not on the form.", "info" },
	Censored = { "HEAD OFFICE SAID NO", "Your word was not printed. The dice picked one.", "info" },
	SaveFailed = { "PAY IS LATE", "It is safe and arrives in the lobby.", "warn" },
} :: { [string]: { string } }

RunText.Awards = { Title = "STAFF AWARDS", Level = "LEVEL", Up = "LEVEL UP!", Promoted = "NOW %s!", Fine = "NICE!" }

RunText.After = { Again = "ANOTHER RUN", Lobby = "LOBBY", Ask = "What now? Lobby in %d s.", Wait = "Waiting for the crew: %d s.", Flying = "Flying back to the lobby.", Next = "The next run is on its way." }
RunText.Endings = {
	Returned = { "SHIFT OVER", "Everything aboard is banked." },
	Missed = { "CONTRACT MISSED", "What you found in this one is gone. Everything from before is yours." },
	Closed = { "SERVER CLOSING", "Not your fault. Everything aboard is banked." },
	Down = { "THE WHOLE CREW IS DOWN", "What you found in this one is gone. Everything from before is yours." },
	LeftBehind = { "THE CAPSULE LEFT EMPTY", "What you found in this one is gone. Everything from before is yours." },
	Abandoned = { "RUN ABANDONED", "What you found in this one is gone. Everything from before is yours." },
}

-- What the chicken's bubble says. The sound carries the feeling, the words are for anyone who cannot hear it.
RunText.Chicken = {
	Cluck = { "Bok.", "Bok bok.", "Buk-buk-buk." },
	Startle = { "BOK?!" },
	Squawk = { "BOK BOK BOK!", "BAWK!" },
	Peep = { "...bk." },
	Pant = { "*huff* *huff*", "*wheeze*" },
	Caught = { "BA-GAWK!" },
	Carried = { "HELP! POULTRY THEFT!", "BOK! UNION REP! BOK!", "THIS IS NOT IN MY CONTRACT!", "PUT ME DOWN, INTERN!" },
} :: { [string]: { string } }
-- The cat has opinions.
RunText.Cat = {
	Meow = { "Meow.", "Mrrp.", "Meh." },
	Purr = { "prrrrrr", "prrrr..." },
	Hiss = { "HSSS!" },
	Yowl = { "MRRROWW!", "REEEOW!" },
	Peep = { "...mew." },
	Pant = { "*wheeze*", "Too... fat..." },
	Knock = { "Oops.", "It was in my way.", "Gravity test: passed." },
	Caught = { "HOW DARE YOU." },
	Carried = { "PUT ME DOWN, PEASANT!", "I WANT TO SPEAK TO MY LAWYER!", "MIND THE TIE!", "I WAS NAPPING!" },
} :: { [string]: { string } }
-- Everybody else. Any: for whoever has nothing of their own to say about it. The sounds are the same for all, see PetArt.
RunText.Pets = {
	Trophy = { Talk = { "Only for winners.", "Ring the bell." }, Yell = { "AND THEY ARE OFF!" }, Carried = { "WE ARE THE CHAMPIONS!", "WAVE TO THE CROWD!" } },
	Turtle = { Talk = { "No hurry.", "I know the way." }, Yell = { "OH DEAR." }, Peep = { "...is it gone?" }, Carried = { "NEARLY THERE!", "ONE FOOT. THEN THE OTHER." }, Salad = { "Ooh. Lettuce." } },
	TreasureMap = { Talk = { "X marks the spot.", "Fold me nicely." }, Yell = { "I AM TEARING!" }, Carried = { "LEFT! NO, YOUR LEFT!", "ARR, PAPERWORK!" } },
	RobotDog = { Talk = { "BEEP.", "WOOF.EXE" }, Yell = { "ZOOMIES: ON" }, Pant = { "BATTERY: 1 PERCENT" }, Carried = { "GOOD HUMAN." }, Warn = { "BARK! MONSTER NEAR!" }, Low = { "KEY... PLEASE..." }, Fetch = { "FETCHING." } },
	LuckyBlock = { Talk = { "Something is in here.", "Shake me?" }, Yell = { "NOT YET!" }, Carried = { "SURPRISE SOON!" } },
	Umbrella = { Talk = { "Looks like rain.", "Open me." }, Yell = { "TOO WINDY!" }, Carried = { "MIND THE DOOR!", "UP WE GO!" } },
	Star = { Talk = { "Make a wish.", "Twinkle." }, Yell = { "I FELL!" }, Carried = { "I AM SHINING!" } },
	Crown = { Talk = { "Kneel.", "Who is next?" }, Yell = { "UNHAND ME!" }, Carried = { "LONG LIVE YOU!", "BOW, PLEASE!" } },
	Any = {
		Talk = { "Hm-hm-hm.", "La la la.", "Nobody saw me." }, Gasp = { "!!!", "EEK!" }, Yell = { "AAAAH!", "NOPE NOPE NOPE!" }, Peep = { "...", "shhh." },
		Pant = { "*huff* *huff*", "*wheeze*" }, Caught = { "OH COME ON!" }, Carried = { "PUT ME DOWN!", "THIS IS A KIDNAPPING!", "I HAVE A LAWYER!" }, Knock = { "Oops.", "Was like that already." }, Bonk = { "Bonk." },
	},
	Dog = { Talk = { "Woof!", "Play?", "Friend?" }, Gasp = { "Arf?!" }, Yell = { "WOOF WOOF!", "BEST GAME EVER!" }, Peep = { "...boof." }, Caught = { "YOU GOT ME! AGAIN!" }, Carried = { "ARE WE GOING FOR A WALK?!", "WOOF! WOOF! WOOF!", "I LOVE THIS JOB!" }, Warn = { "GRRR! SOMETHING IS CLOSE!", "WOOF! BEHIND US!", "GRRR! I SMELL TROUBLE!" } },
	Pig = { Talk = { "Oink.", "Snack?" }, Gasp = { "Oink?!" }, Yell = { "SQUEEEEE!" }, Peep = { "...oink." }, Caught = { "I WAS EATING!" }, Carried = { "SQUEEE! NOT THE CANTEEN!", "I AM NOT BACON!", "IS THERE FOOD THERE?!" } },
	Cow = { Talk = { "Moo.", "Moo?", "Mmmmeeting." }, Gasp = { "Moo?!" }, Yell = { "MOOOOOVE!" }, Peep = { "...mm." }, Caught = { "HOW ARE YOU LIFTING ME?" }, Carried = { "MOOOO!", "MIND YOUR BACK!", "THIS IS UDDER NONSENSE!" } },
	Rabbit = { Talk = { "*sniff*", "Late, late, late." }, Gasp = { "!!" }, Yell = { "MEETING! MEETING!", "SO LATE!" }, Peep = { "*sniff*" }, Caught = { "I HAVE A SCHEDULE!" }, Carried = { "I HAVE NINE MEETINGS!", "MY EARS! MIND MY EARS!", "WALK FASTER THEN!" } },
	Monkey = { Talk = { "Ook?", "Ooh. Shiny." }, Gasp = { "OOK?!" }, Yell = { "OOK OOK AAH!" }, Peep = { "...ook." }, Knock = { "Hihi.", "Ook. Broke.", "Ten points!" }, Caught = { "EEEK!" }, Carried = { "OOK! THAT IS MY SPOT!", "GIVE BANANA! NOW!", "AAH! AAH! AAH!" }, Mine = { "MINE NOW!", "OOK! FINDERS KEEPERS!" } },
	Capybara = { Talk = { "It is fine.", "No rush.", "Ahh." }, Gasp = { "Oh." }, Yell = { "I suppose I should run." }, Peep = { "Still fine." }, Pant = { "That was enough." }, Caught = { "Okay." }, Carried = { "This is fine.", "NICE BREEZE UP HERE.", "NO RUSH, REALLY." } },
	Duck = { Talk = { "Quack.", "Quack?" }, Gasp = { "QUACK?!" }, Yell = { "QUACK QUACK QUACK!" }, Peep = { "...quack." }, Caught = { "QUAAACK!" }, Carried = { "QUACK! LIFEGUARD!", "I CAN'T SWIM! HELP!", "QUACK! MIND THE RING!" } },
	Penguin = { Talk = { "Honk.", "Noot." }, Gasp = { "HONK?!" }, Yell = { "NOT THE TUXEDO!" }, Peep = { "...honk." }, Caught = { "UNDIGNIFIED!" }, Carried = { "I HAVE A GALA AT EIGHT!", "HONK! HONK! HONK!", "MIND THE BOW TIE!" } },
	Pizza = { Talk = { "Thirty minutes or free.", "Extra me, please." }, Yell = { "NOT DELIVERY!", "I AM STILL HOT!" }, Carried = { "DO NOT TILT ME!", "HANDS OFF MY CRUST!", "WHO ORDERED THIS?!" }, Hot = { "I AM GETTING HOTTER!", "OVEN MITTS! NOW!" } },
	Burger = { Talk = { "Mmm. Me.", "Want fries?" }, Yell = { "NOT ON THE MENU!" }, Carried = { "I COME WITH NO SAUCE!", "WATCH THE LETTUCE!", "I WANT THE MANAGER!" }, Layer = { "THAT WAS ONLY MY BUN!", "TAKE THE LETTUCE!" } },
	Donut = { Talk = { "Wheee.", "Round and round." }, Yell = { "YOU CAN'T CATCH A CIRCLE!" }, Carried = { "FINGERS OUT OF THE HOLE!", "I AM ON A BREAK!", "SPRINKLES! I'M LOSING SPRINKLES!" }, Bonk = { "BONK. So dizzy...", "Who put that wall there?" } },
	Banana = { Talk = { "Appealing, no?", "I split." }, Yell = { "LET'S SPLIT!" }, Carried = { "DON'T PEEL ME!", "I BRUISE EASILY!", "NOT NEAR THE MONKEY!" } },
	Taco = { Talk = { "Let's taco 'bout it.", "Crunch." }, Yell = { "I'M SPILLING!" }, Carried = { "HOLD ME LEVEL!", "I'M FALLING APART!", "IT'S NOT EVEN TUESDAY!" } },
	Cake = { Talk = { "Is it my birthday?", "Make a wish." }, Yell = { "NOBODY SANG!" }, Carried = { "MIND THE ICING!", "BLOW THE CANDLE OUT FIRST!", "NOBODY SANG FOR ME!" } },
	IceCream = { Talk = { "Brr. Nice.", "Drip." }, Yell = { "I'M MELTING!" }, Carried = { "YOUR HANDS ARE WARM!", "HURRY! I'M MELTING!", "DON'T YOU DARE LICK!" } },
	Cheese = { Talk = { "Say me.", "I'm grate." }, Yell = { "NO CRACKERS!" }, Carried = { "THIS STINKS!", "THAT WAS NOT VERY GOUDA!", "NOT THE FRIDGE!" } },
	Coffee = { Talk = { "HiHiHi!", "MoreMoreMore." }, Yell = { "GOGOGOGO!" }, Carried = { "CAREFUL! CONTENTS HOT!", "I HAVEN'T SLEPT IN DAYS!", "WHY ARE YOU SO SLOW?!" } },
	Phone = { Talk = { "RING RING!", "41 missed calls." }, Yell = { "1% BATTERY!" }, Peep = { "bzzt." }, Carried = { "RING RING! IT'S YOUR MUM!", "PLEASE HOLD THE LINE!", "WE'VE BEEN TRYING TO REACH YOU!" } },
	Toilet = { Talk = { "Occupied.", "*flush*" }, Yell = { "I NEED TO GO!" }, Carried = { "WASH YOUR HANDS!", "OCCUPIED! OCCUPIED!", "THIS JOB STINKS!" }, Flush = { "FLUSH!", "STAND CLEAR!" } },
	Money = { Talk = { "Ka-ching.", "Time is me." }, Yell = { "I'M OUT OF HERE!" }, Carried = { "YOU CAN'T AFFORD THIS!", "I WAS JUST GETTING INTEREST!", "THAT'S TAXABLE!" } },
	Diamond = { Talk = { "*sparkle*", "Shine on." }, Yell = { "DON'T TOUCH! SMUDGES!" }, Carried = { "FINGERPRINTS! EVERYWHERE!", "UNDER PRESSURE AGAIN!", "GLOVES! WEAR GLOVES!" }, Flash = { "SMILE!", "BLING!" } },
	Sock = { Talk = { "Alone again.", "Where's Gary?" }, Yell = { "NOT THE WASHING MACHINE!" }, Carried = { "I'M MISSING GARY!", "THAT'S NOT YOUR SIZE!", "I SMELL FEAR. NO, THAT'S ME." } },
	Homework = { Talk = { "Remember me?", "Due tomorrow." }, Yell = { "THE DOG ATE ME!" }, Carried = { "YOU CAN'T HIDE FROM ME!", "SHOW YOUR WORKING!", "I'M DUE IN FIVE MINUTES!" } },
	Fish = { Talk = { "Blub.", "Who are you again?" }, Yell = { "BLUB BLUB BLUB!" }, Carried = { "WATER! WATER!", "BLUB! WHO ARE YOU?!", "WHERE ARE WE GOING? WHERE?" }, Flop = { "I FEEL A JUMP COMING!", "HERE I GO!" } },
	Balloon = { Talk = { "Up we go.", "Wheee." }, Yell = { "NO PINS!" }, Carried = { "NOT SO HIGH!", "MIND THE CEILING!", "I AM FULL OF HOT AIR!" } },
	Football = { Talk = { "Kick me. Gently.", "Nil nil." }, Yell = { "FOUL!" }, Carried = { "HANDBALL!" } },
	Pumpkin = { Talk = { "Keep my candle lit.", "Glow, glow." }, Yell = { "NOT THE SOUP!" }, Carried = { "DO NOT RUN, IT BLOWS OUT!", "MIND MY STALK!" } },
	Piano = { Talk = { "Plink.", "Plonk." }, Yell = { "WRONG NOTE!" }, Carried = { "LIFT WITH YOUR KNEES!", "I AM GRAND!" } },
	Train = { Talk = { "Toot.", "All aboard." }, Yell = { "DERAILED!" }, Carried = { "I RUN ON TIME!" } },
	Potato = { Talk = { "I am piping hot.", "Hot stuff." }, Yell = { "MASHED!" }, Carried = { "PASS ME ON!", "TOO LONG!" } },
	NestEgg = { Talk = { "Gently.", "Something in here is ticking." }, Yell = { "CAREFUL!" }, Carried = { "WALK, DO NOT RUN!", "MIND THE WALL!" } },
	Unicorn = { Talk = { "Neigh.", "I like empty hands." }, Yell = { "NO RUNNING!" }, Carried = { "BY THE HAND, PLEASE!" } },
	Teddy = { Talk = { "It is dark.", "Cuddle?" }, Yell = { "DO NOT LEAVE ME!" }, Carried = { "I FEEL SAFE.", "I WILL GUARD YOU!" } },
	ToyCar = { Talk = { "Vroom.", "Beep beep." }, Yell = { "OUT OF THE WAY!" }, Carried = { "I AM DRIVING!", "WIDE TURN!" } },
	Magnet = { Talk = { "Come here.", "You look attractive. Metal?" }, Yell = { "OPPOSITES, HELP!" }, Carried = { "I AM STUCK ON YOU NOW!", "MIND THE FRIDGE!", "PUT ME DOWN, IRON MAN!" } },
} :: { [string]: { [string]: { string } } }
-- What loss prevention has to say. One line for every sound it makes.
RunText.Dinosaur = {
	Spot = { "!" },
	Sniff = { "?" },
	Roar = { "SHOPLIFTER!!", "STOP RIGHT THERE!", "RECEIPT! NOW!" },
	Snap = { "CHOMP!" },
	Snort = { "Next time, scan it." },
	Crash = { "...ow.", "Wet floor. Noted." },
	Grumble = { "False alarm. Probably.", "I will be writing this up." },
	Munch = { "Evidence. Delicious." },
} :: { [string]: { string } }

-- The others say less.
RunText.Zombie = { Spot = { "BRAAAINS?", "OVERTIIIME...", "MEEETING..." }, Attack = { "GRRAB!" }, Idle = { "Uuuh.", "Is it Friday?", "Cofffeee..." }, Sniff = { "Hmm?" } }
RunText.Ghost = { Spot = { "Boo.", "BOO!" }, Attack = { "WOOOOO!" }, Idle = { "Ooooh...", "I died in a meeting." }, Sniff = { "Who's there?" } }
RunText.Statue = {}
RunText.Clown = { Spot = { "SURPRISE!", "HAPPY BIRTHDAY!" }, Attack = { "HONK!" }, Giggle = { "Hihihi!", "Again! Again!" } }
RunText.Spider = { Spot = { "SKREE!" }, Attack = { "TSSS!" }, Idle = { "Tk tk tk." } }
RunText.Shark = {}
RunText.Robot = { Scan = { "SCANNING..." }, Spot = { "NO BADGE FOUND.", "INTRUDER." }, Attack = { "ZAP." }, Idle = { "Beep.", "All clear." }, Sniff = { "NOISE DETECTED." } }
RunText.Slime = { Spot = { "BLORP!" }, Attack = { "BLLL..." }, Land = { "SPLAT!" }, Split = { "Blip!" }, Idle = { "Blub." } }
RunText.Skeleton = { Spot = { "BONE APPETIT!", "CLACK!" }, Attack = { "FETCH!" }, Fall = { "Clatter." }, Idle = { "I'm all bones today.", "Clack." }, Sniff = { "Hm?" } }
RunText.Vampire = { Spot = { "Good evening.", "Ah. Fresh interns." }, Attack = { "Bleh!" }, Fed = { "Delicious!" }, Idle = { "I only work nights." }, Sniff = { "Who is there?" } }
RunText.Alien = { Spot = { "SPECIMEN!", "TAKE ME TO YOUR MANAGER." }, Attack = { "Beam up!" }, Idle = { "Blip blorp.", "I am a visitor." }, Sniff = { "Bzzp?" } }
RunText.Werewolf = { Spot = { "AWOOOOO!" }, Attack = { "GRRRAH!" }, Sniff = { "Sniff. Sniff." }, Idle = { "Grrr.", "Is it a full moon?" } }
RunText.Mummy = { Spot = { "MMMMF!" }, Attack = { "MMF! MMF!" }, Idle = { "Mmmf.", "Unwrap me later." }, Sniff = { "Mmf?" } }
RunText.Witch = { Spot = { "HIHIHI!", "My pretty interns!" }, Attack = { "Ribbit!" }, Idle = { "Eye of newt...", "Stir, stir." }, Sniff = { "Who tickles my nose?" } }
RunText.Pirate = { Spot = { "ARRR!", "INTRUDERS AHOY!" }, Attack = { "FIRE!" }, Loot = { "Mine!", "Finders keepers!" }, Idle = { "Yo ho hum.", "Where be the printer?" }, Sniff = { "Who goes there?" } }
RunText.Dragon = { Spot = { "FRESH TOAST!", "WHO TOUCHED MY HOARD?" }, Attack = { "FWOOOSH!" }, Idle = { "Is it cold in here?", "Hff. Coffee break." }, Sniff = { "I smell interns." } }
RunText.Bear = { Spot = { "RAAAWR!", "THAT IS MY AISLE!" }, Attack = { "BOOM!" }, Munch = { "Nom nom.", "Mine. Yum." }, Sniff = { "Snacks?", "I smell snacks." }, Idle = { "Hungry.", "Is it winter yet?" } }
RunText.Gorilla = { Spot = { "OOH! OOH!", "ME BIG BOSS!" }, Attack = { "HEADS UP!", "CATCH!" }, Idle = { "Hoo.", "Where banana?" }, Sniff = { "Hoo?" } }
RunText.Snake = { Spot = { "HISSS!", "SSSNACK!" }, Attack = { "SSSAY AAAH!" }, Idle = { "Sss.", "So sssleepy." }, Sniff = { "Isss sssomebody there?" } }
RunText.Bees = { Spot = { "BZZZZ!" }, Attack = { "BZZT!" }, Idle = { "Bzz.", "Busy, busy." } }
RunText.Wizard = { Spot = { "YOU SHALL NOT SHOP!", "Behold!" }, Attack = { "ABRACA... BOOM!" }, Own = { "NOT ME!", "Who cast that?" }, Idle = { "Where is my hat?", "Hocus... what was it?" }, Sniff = { "Who disturbs me?" } }
RunText.Devil = { Spot = { "SIGN HERE, PLEASE.", "HOT DAY, ISN'T IT?" }, Attack = { "NO EXIT!" }, Idle = { "I only want your lunch break.", "Too cold in here." }, Sniff = { "A visitor?" } }
RunText.Yeti = { Spot = { "BRRRAAAH!", "SNOW DAY!" }, Attack = { "STRIKE!" }, Idle = { "Brr. Nice.", "Who turned up the heat?" }, Sniff = { "Hrm?" } }
RunText.OnTheBeat = "WALK ON THE BEAT"
RunText.Brainrot = { Spot = { "CROISSANTINO!", "THIS IS MY SONG!" }, Attack = { "BAGUETTI! SPAGHETTI!", "AND ONE, AND TWO!" }, Idle = { "Croi, croi, croissantino.", "Butter side up, bestie.", "Nobody asked. I sing anyway.", "Left shoe. Other left shoe." } }
RunText.Goose = { Spot = { "HONK.", "MINE. ALL OF IT." }, Attack = { "GIVE.", "HONK!" }, Idle = { "Honk.", "This is my office now.", "Peace was never offered.", "Bread. Now." }, Honk = { "HONK! HONK!", "MINE NOW!", "FINDERS KEEPERS!" }, Hiss = { "Hssss. Fine.", "It was heavy anyway." } }
RunText.Doppelganger = { Spot = { "I AM YOU NOW.", "NICE FACE. MINE." }, Attack = { "TAG!", "SAME HERE!" }, Idle = { "Hello, fellow colleague.", "I also enjoy work.", "I have the usual number of legs.", "What a normal day.", "We are all people here." } }
RunText.Teacher = { Spot = { "NO RUNNING!", "WALK, PLEASE!" }, Attack = { "DETENTION!" }, Idle = { "Inside voices.", "Lovely walking, everyone.", "I can wait.", "Did you all sign in?" }, Sniff = { "Who was that?" } }
RunText.Scarecrow = { Spot = { "WHO MADE THAT RACKET?" }, Attack = { "STRAW HUG!" }, Caw = { "CAW! CAW!" }, Idle = { "Howdy.", "Only standing here.", "Nice field." } }
RunText.Gingerbread = { Attack = { "CATCH ME!" }, Crumble = { "Oh, crumbs." }, Whole = { "Good as baked." }, Idle = { "Run, run.", "Freshly baked." } }
RunText.Gnome = { Giggle = { "Hee hee!" }, Rustle = { "rustle..." } }
RunText.Tornado = { Idle = { "Whoooo." } }
RunText.Octopus = { Attack = { "YOINK!" }, Startle = { "Too loud!" }, Idle = { "Blub.", "What is in your pocket?" } }
RunText.Frog = { Attack = { "RIBBIT!" }, Idle = { "Croak.", "Hop." } }
RunText.Crocodile = { Attack = { "SNAP!" }, Idle = { "...", "Just a log." } }
RunText.Santa = { Attack = { "Let me look in your bags." }, Idle = { "Ho ho ho.", "Who has been naughty?" } }
RunText.Rat = { Idle = { "Squeak." } }
RunText.Baby = { Stir = { "Mmh?", "Nnn." }, Attack = { "WAAAH!" }, Cry = { "WAAAH!", "UP! UP!" }, Lullaby = { "Mmm." }, Drowsy = { "*yawn*" }, Asleep = { "Zzz." } }
RunText.Elephant = { Spot = { "Oh. Shopping?" }, Attack = { "Excuse me, wall." }, Friend = { "I will remember this." }, Done = { "There you go." }, Idle = { "Hmm, peanuts." } }
RunText.Troll = { Ask = { "TOLL!", "ONE THING." }, Attack = { "NO TICKET!" }, Paid = { "PLEASURE DOING BUSINESS." }, More = { "AND ANOTHER." }, Sigh = { "Oh, go on then." } }
RunText.GiantCrab = { Attack = { "ROUND WE GO!", "SIDEWAYS!" }, Idle = { "Mind the drawers." } }
RunText.Bat = { Ping = { "eek?" }, Attack = { "THAT MOVED!" }, Furniture = { "Oh. A chair." } }
RunText.Nutcracker = { Salute = { "SIR!", "MADAM!" }, Attack = { "NO RUNNING!" }, Crack = { "CRACK!" }, Dismissed = { "Back to my round." } }
RunText.Noob = { Friend = { "Hi! First day!", "Are you my boss?" }, Attack = { "What does this do?", "Oops!" }, PickUp = { "Found one!" }, Done = { "Is this right?", "Delivery!" }, Wrong = { "It looked like this." }, Nod = { "On it!" }, Huh = { "Which one?" }, Idle = { "Where is the toilet?" } }
RunText.Grandma = { Ask = { "Give me your arm, dear?" }, Tut = { "Tut. Young people." }, Attack = { "MIND YOUR MANNERS!" }, Idle = { "Lovely weather.", "Where did I put my glasses?" } }
RunText.Snowman = { Spot = { "SNOW TIME!" }, Attack = { "SNOWBALL!" }, Melt = { "Oh. Puddle." }, Idle = { "Just a snowman.", "Lovely and cold.", "Nothing to see here." } }
RunText.Loafer = { Idle = { "Mm.", "This is my spot.", "No rush." }, Sniff = { "Snack?" }, Munch = { "Munch. Munch." } }
RunText.Tiger = { Spot = { "PLAYTIME!" }, Attack = { "GOT YOU!" }, Purr = { "Purrr. Run along!", "Ooh, shiny!" }, Idle = { "Who wants to play?", "Mrrrow." }, Sniff = { "Hide and seek!" } }
RunText.Ninja = { Attack = { "..." }, Land = { "Behind you.", "HYA!" }, Idle = { "You did not see me." } }

-- Tips for whatever has to be caught, and for what is after the crew. The clock takes them in turns.
RunText.TargetTips = {
	LuckyBlock = { "Every 25 seconds it does something.", "Half of what it does is good.", "Put it down to lose the glue.", "At the capsule it opens." },
	Umbrella = { "F opens it. Then you fall slowly.", "Open, it stops meteors and rubble.", "Close it for narrow doors.", "Draughts pull whoever holds it." },
	Star = { "Follow the beam of light.", "On the floor it goes out after 40 seconds.", "A new one falls every minute.", "Held, it lights the whole room." },
	Crown = { "Small monsters bow to the king.", "Big ones want the crown.", "It stays 30 seconds on one head.", "Then somebody else wears it." },
	Chicken = { "Every scare costs it an egg. Eggs sell.", "Listen for clucks, follow feathers.", "Sneak up behind it, slowly.", "Drop food near it and wait." },
	Cat = { "Do not stare at it. Turn your back.", "Ignore the cat and it comes to you.", "Something fell over? Cat.", "It is fast, but soon out of breath.", "A napping cat hears less." },
	Dog = { "It growls when a hunter is near.", "Walk away from it. It follows.", "It is an alarm. Keep it close.", "Drop food near it and wait." },
	Pig = { "It eats anything. Even a briefcase.", "Drop loot as bait, then sneak up.", "It is slow. Just keep going.", "Pick your loot up before it does." },
	Cow = { "It kicks. Never grab it from behind.", "Walk round to its face, then grab.", "It is slow, but it runs for long.", "Everybody hears it. Hunters, too." },
	Rabbit = { "It hops right over the shelves.", "Do not follow it. Go round.", "Fast, but only for three seconds.", "Sneak up behind it, slowly." },
	Monkey = { "It steals what is in your hand.", "Keep your hand empty around it.", "Tire it out and it drops your things.", "Something fell over? Monkey." },
	Capybara = { "Nothing hunts you next to it.", "It is heavy. Walk home together.", "Do not run. It minds nothing else.", "Stay close to whoever carries it." },
	Duck = { "It throws its voice. Trust your eyes.", "Two quacks at once? One is a lie.", "Carry it: hunters follow the false quack.", "A long chase tires the duck." },
	Penguin = { "It leaves ice. Run beside it, not behind.", "On ice you slide. Start turning early.", "It is slow, but it never gives up.", "Two of you? Cut off its way." },
	Pizza = { "It burns after seven seconds. Pass it on.", "Alone? Put it down before it burns.", "Follow the yellow drops.", "Hands cool down when they are empty." },
	Burger = { "It takes three grabs. Bun, lettuce, burger.", "It shrinks each time. Keep going.", "Stay close after the first grab.", "Sneak up behind it, slowly." },
	Donut = { "It only rolls straight ahead.", "When it hits a wall it is dizzy. Grab it.", "Do not stand in its way.", "Follow the pink crumbs." },
	Banana = { "Peels! Sneak over them.", "Hunters slip on peels, too.", "It likes to hide. Check corners.", "Lead whatever hunts you over a peel." },
	Taco = { "It leaves fire behind it. Go round.", "Wait until its trail goes out.", "It is shy. Sneak from far away.", "Soon out of breath." },
	Cake = { "Standing near it heals you.", "Hurt? Stay close to the cake.", "It wants to be noticed. Wait.", "It is slow. A sprint is enough." },
	IceCream = { "It melts when it runs. Small is hard to see.", "The puddles are sticky. Go round.", "Follow the drops.", "It rests for long. Do not wait." },
	Cheese = { "Scared, it splits. Two slices are fake.", "Grabbed crumbs? Try the next one.", "It keeps quiet and hides.", "Catch it calm and it stays in one piece." },
	Coffee = { "Near it, everybody is faster.", "Carry it in the middle of the crew.", "Very fast for four seconds.", "It cannot sit still. Wait for it." },
	Phone = { "Sneak while you carry it and it hushes.", "It rings. Hunters hear it from far away.", "Wait for the next call.", "Sneak up behind it, slowly." },
	Toilet = { "It flushes you away. Then it must refill.", "Let it flush first, then grab it.", "Seven seconds between two flushes.", "It is slow, but it runs for long." },
	Money = { "Chase it and it loses cash. Keep it.", "Catch it soon, or make it pay first.", "It is very shy. Sneak early.", "Two of you? Cut off its way." },
	Diamond = { "Look away when it sees you. It flashes.", "One flash, then nine quiet seconds.", "It glows. Look for blue light.", "It is very shy. Sneak early." },
	Sock = { "Look away and it is somewhere else.", "One of you keeps eyes on it.", "It hides and says nothing.", "Soon out of breath." },
	Homework = { "It finds you. Then it slows you down.", "Near it everybody gets tired and slow.", "One carries, the others keep away.", "Stand still and it comes closer." },
	Fish = { "Every 8 seconds it jumps where you look.", "Look at the capsule and it jumps in.", "Chase it once, then grab it.", "It rests for long. Take your time." },
	Balloon = { "Holding it, you jump high and fall slowly.", "Anything that hits you pops it.", "Let go of it and it waits for you.", "A new one floats up far away after a pop." },
	Football = { "Nobody can carry it. Kick it home.", "Walk into it or press the button.", "Stuck in a corner? Wait, then kick again.", "Monsters hear every kick." },
	Magnet = { "Metal loot slides towards whoever holds it.", "Metal chairs rattle. That is loud.", "Pick up what it brings you.", "Soon out of breath." },
	Pumpkin = { "Its light keeps hunters out. Stay inside.", "Sprinting blows the candle out.", "Stand still 4 seconds and it lights again.", "A fire or a warm lamp lights it at once." },
	Piano = { "Every step plays a note. Monsters listen.", "Two of you close by make it play softly.", "Put it down on a slope and it rolls.", "Carry it on its way. It wants to practise." },
	Potato = { "Hold it 7 seconds at most.", "Put down while holding throws it on.", "Water cools it at once.", "Fire keeps it hot." },
	NestEgg = { "Walk. Running into things cracks it.", "No jumping down with it.", "Three cracks and it starts again.", "90 seconds safe and it hatches." },
	Unicorn = { "Empty your hands, then walk up.", "Running frightens it.", "Its rainbow shows the way for a while.", "Monsters follow rainbows too." },
	Teddy = { "On the floor in the dark it cries.", "In your arms it keeps quiet.", "It takes one hit for you.", "Do not put it down for long." },
	ToyCar = { "Stand in its way and it turns round.", "Two people at both ends trap it.", "Alone? Put something heavy across.", "It drives you while you hold it." },
	Train = { "Blow its whistle and it follows you.", "It does not turn corners by itself.", "Stuck on a wall? Whistle from the side.", "Lead it into the capsule." },
	Trophy = { "Nobody can lift it yet. Ring the bell.", "Touch all five flags in time.", "Split up. One waits at every flag.", "Then it comes along by itself. Almost." },
	Turtle = { "It walks home by itself. Slowly.", "Keep noise and monsters away from it.", "Food on the floor makes it faster.", "Nobody lifts it. Nobody." },
	TreasureMap = { "Unfold it and you see only the map.", "The dots on it are your crew. Follow one.", "Alone? Stand still to see the cross.", "Folding it moves the cross a little." },
	RobotDog = { "Let it run until the battery is flat.", "Wind it up. Two seconds.", "Look at a thing and press POINT.", "It barks before you see a monster." },
} :: { [string]: { string } }
RunText.MonsterTips = {
	Dinosaur = { "Nothing that hunts fits a staff door.", "It hears running and falling things.", "It loves fish.", "Dodge its charge at the last moment.", "Drop what you carry and run." },
	Kaiju = { "It hears running. Sneak and it loses you.", "It aims ahead of you. Turn.", "Head through the roof? Freeze.", "Tail coming? Run to its feet.", "Under a hole in the roof it sees you." },
	Zombie = { "They are slow. Do not get cornered.", "Break one's sight and it forgets you.", "They call each other. Move on.", "Lead them away, then double back." },
	Ghost = { "Walls do not stop it. Distance does.", "Sneak and it hardly sees you.", "It is slower than your sprint.", "It gives up. Just keep moving." },
	Statue = { "It only moves while nobody looks.", "Back away and keep your eyes on it.", "One watches, one works.", "It needs light to be watched." },
	Clown = { "Never go near a present.", "It runs out of breath in seconds.", "Hear the jingle? Look around.", "Shelves between you and it help." },
	Spider = { "Shelves are no obstacle for it.", "It jumps into the red circle.", "It stops to listen. Run then.", "A web slows you down." },
	Shark = { "Stand on something. It cannot reach.", "It hears steps. Sneak or stand still.", "The fin shows where it is.", "Red circle? Get out of it." },
	Robot = { "Its lamp shows where it looks.", "Leave its light before it is sure.", "Step off the red line, sideways.", "It turns slowly. Get behind it." },
	Skeleton = { "The arm it throws comes back.", "A heap of bones? Sneak past it.", "There are always at least two.", "Doors and corners stop the arm." },
	Vampire = { "Leave the red lane. It ends behind you.", "One bite makes it faster for a while.", "Put a shelf between you and the bats.", "It rests after every flight. Go then." },
	Alien = { "Sprint from the light until it stops.", "When the light stops, leave the circle.", "It beams you away, never the loot home.", "Stay out of its sight. It walks slowly." },
	Werewolf = { "It smells where you walked. Sneak.", "Three claws, then it needs a break.", "Its howl calls the others.", "Break its sight, then stop running." },
	Mummy = { "It never gives up. Never. Walk on.", "Step off the red line, sideways.", "It pulls you in. Run right after.", "One leads it round, the others work." },
	Witch = { "Her flasks turn you into a frog.", "Frogs are hard to see. Use it.", "Two circles? Go between them.", "Frogs cannot pick anything up." },
	Pirate = { "His chest is full of loot. Rob him.", "Cannonballs come in a row. Go sideways.", "Near him he cannot fire.", "He collects while nobody bothers him." },
	Ninja = { "Smoke? Leave the circle at once.", "Three stars. Stand between two.", "First the stars, then the smoke.", "It hits hard, then it needs a break." },
	Dragon = { "Its fire jumps from shelf to shelf.", "Step out of the red lane, sideways.", "Fire burns out. Wait, or go round.", "In a flood nothing burns for long." },
	Bear = { "Drop loot. It stops to eat it.", "Paws up? Jump over the wave.", "Loot in its belly is gone. Use cheap loot.", "It cannot hit you while it eats." },
	Gorilla = { "It throws what stands next to it.", "Where nothing stands, it throws little.", "Leave the red circle. Then run in.", "It climbs over every shelf." },
	Snake = { "Swallowed? Jump, jump, jump!", "Step off the red line, sideways.", "It cannot hunt with a full belly.", "It needs a clear line. Use shelves." },
	Bees = { "Stand still. They think you are a flower.", "They only sting whoever moves.", "One runs, the others work in peace.", "Shelves do not stop them." },
	Wizard = { "His ball follows you. Lead it into a wall.", "Lead his ball back to him. Go on.", "It cannot turn sharply. You can.", "He casts one ball at a time." },
	Devil = { "Ring of fire? There is one gap. Run there.", "Look for the gap first, then run.", "He keeps away from you. Corners help.", "He needs a break after every ring." },
	Yeti = { "A snowball grows. Dodge it early.", "Frozen? A colleague can break the ice.", "Step aside. It only rolls straight.", "Close to him the snowball is small." },
	Brainrot = { "Its song makes you walk on the beat.", "Red circles? Never stop walking.", "Get out of earshot and your legs are free.", "It rests after every chorus. Run!" },
	Goose = { "It takes what you hold in your hand.", "Pockets are safe. Put things away.", "Corner it, and it lets go.", "Follow the honking. Monsters do, too." },
	Doppelganger = { "No name above its head? Not a colleague.", "It only attacks when you come close.", "It copies a jump, half a second late.", "Two circles? Step sideways." },
	Teacher = { "Walk or sneak past. Never run.", "No racket. Nothing breaks, nothing drops.", "Detention? A friend can sign you out.", "Ran already? Keep your distance, walk." },
	Snowman = { "Look at it. It is only a snowman.", "Lead it under a warm lamp. It melts.", "It grows while it rolls. Stop it early.", "Small snow hits a small spot." },
	Octopus = { "It wants your things, not you.", "A loud noise makes it drop all of them.", "With six things it only watches.", "Walls do not stop its arms." },
	Frog = { "Puffed cheeks mean the tongue comes.", "Hide behind furniture.", "Step off the line.", "It is twice as fast in water." },
	Crocodile = { "A log with eyes is no log.", "Stay six steps away.", "Jump over it.", "On land it soon lies down." },
	Santa = { "He takes from the fullest bags.", "Empty hands get a present.", "Drop something beside his sack.", "A tool hit empties it too." },
	Rat = { "They carry loot to their nest.", "Run, and they scatter.", "Follow one to find the pile.", "A torch scares them in the dark." },
	Baby = { "It sleeps. Loud noises wake it.", "Three loud noises and it crawls.", "Duck beside it, slowly, three times.", "A hug lasts five seconds. Then run." },
	Elephant = { "It follows whoever carries things.", "It walks through walls. Mind your head.", "Put food down and it is your friend.", "A friend carries one heavy thing home." },
	Troll = { "Any one thing pays for the whole crew.", "Do not squeeze past. That costs two.", "Nothing to give? Stand still and wait.", "Monsters have to pay too." },
	GiantCrab = { "It only runs sideways.", "Stand right in front of its nose.", "It turns for three seconds first.", "A snip opens one pocket." },
	Bat = { "Stand still when the ring comes past.", "It cannot see you, or your torch.", "A ring comes every four seconds.", "Found? Freeze and it thinks again." },
	Nutcracker = { "Never run where he can see you.", "Duck twice in front of him. He salutes.", "He opens one lock for you.", "He only turns on the beat." },
	Noob = { "Duck or say hello and he follows you.", "Point at a thing and he fetches it.", "He brings things home. Sometimes.", "He is loud. He means well." },
	Grandma = { "Give her your arm and wait for her.", "Walk her to a seat. She pays in biscuits.", "Do not run past her.", "Three times ignored: the handbag." },
	Gingerbread = { "A line on the floor? Step off it sideways.", "It cannot turn while it runs.", "Make it hit a wall. It falls to crumbs.", "Wet floor makes it slow." },
	Gnome = { "Turn round. It runs when you look at it.", "It goes for your shoelaces from behind.", "A friend holds E to untie you.", "Alone, you are free after 6 seconds." },
	Tornado = { "It hunts nobody, but it breaks everything.", "Sprint straight away from its pull.", "Behind something solid it hardly pulls.", "Full arms are slow. Keep your distance.", "It never comes near the capsule." },
	Loafer = { "It does nothing. It is just in the way.", "Food gets it up. Drop some far from here.", "Hop over it, or go round.", "Other monsters calm down beside it." },
	Tiger = { "Drop something shiny. It plays with that.", "Caught? Wait. It puts you down.", "Run when it lets go. It counts to three.", "After three catches it gets bored." },
	Scarecrow = { "Quiet? It cannot move at all.", "A noise sends the crows up. Then it moves.", "Crows landing? It stops where it stands.", "Walk past. Running close wakes it." },
	Slime = { "It is slow, but it never stops.", "Each jump can split it.", "Leave the red circle, then pass it.", "Do not get stuck between them." },
} :: { [string]: { string } }

RunText.PlaceTips = {
	Supermarket = { "Offers pay double. Look for the glow.", "Listen to the loudspeaker.", "Offers end quickly. Grab it first." },
	Backrooms = { "Walls move when nobody is near them.", "Trust the mint signs. They lead home.", "Mint door frame? Hunters do not fit." },
	School = { "Step into a yellow locker. Nothing sees you.", "Do not hide while it is watching you.", "A locker is stuffy. You cannot stay long.", "Throw a ball through a basket in the gym." },
	Hospital = { "Orange buttons ring a bell far away.", "Ring the bell, then walk the other way.", "Every button has one partner.", "The tube in the atrium sends loot home." },
	Prison = { "Levers drop the gates. Cut it off!", "Drop a gate on its head and it is stunned.", "Locked out? The lever opens it, too.", "Stay out of the searchlight." },
	Mansion = { "Some paintings are doors, for you only.", "Red eyes? Something waits behind it.", "Every painting leads to one other.", "Ring the bell in the hall. Break nothing." },
	Station = { "Violet floor: no gravity. Jump and float.", "Hunters lose their grip in violet rooms.", "It blinks first. Get in, or get out.", "When the deck floats, use the grip bars." },
	City = { "It honks? Get off the road.", "Use a red call box. The taxi hits anybody.", "Monsters do not look left and right either." },
	Beach = { "When the horn blows, the sea comes in.", "Take a board when the water reaches the stand.", "The sea leaves presents. Look in the sand.", "Climb on something and your feet stay dry." },
	Airport = { "Belts carry you and your loot to the hall.", "Only the gate on the board is open.", "One thing each, or the arches ring.", "The lever upstairs turns all belts round.", "Big monsters do not fit through a curtain.", "Gates always open from inside.", "Put things on a belt. They go ahead." },
	Hotel = { "The lift never goes where you press.", "The dial shows where the lift goes.", "Match the picture on a key to a door.", "Knock first. A cough means somebody.", "The minibar heals. The crew pays.", "Linen and luggage rooms keep you safe." },
	Museum = { "Jump over low beams. Wait for tall ones.", "A beam rings the alarm. Everything hears it.", "Yellow fuse boxes switch the beams off.", "The great hall has a whale and a rope." },
	Circus = { "Climb into a cannon. It fires you far away.", "Land on a monster and it sees stars.", "Rings on the ground show where you land.", "The carousel turns whoever is on it.", "Two caravans have a mint door. Safe inside." },
	Castle = { "Catapults throw your loot to the capsule.", "It lands loudly. Somebody will come.", "The gate creaks before it drops. Run!", "A lever by the gate opens it, on both sides.", "Gate shut? There is a hole in the wall.", "The moat slows you down. Use the bridge." },
	Candyland = { "The chocolate carries all of it home.", "Jelly throws you high. Nobody gets hurt.", "Stuck in caramel? A friend can pull: E.", "A gumball: eight seconds of running.", "Two on a wafer bridge. Never three." },
	Underwater = { "Keep one eye on your bubbles.", "Diving bells and both domes give air.", "Stand close to share your air.", "Nobody sees you deep in the kelp.", "Vents blow a column of air. Stand in it." },
	Pool = { "Push heavy things into the water. They float.", "All canals lead to the capsule.", "Red bell? Jump against a column. Hold on.", "Wet feet leave prints. Towels dry them.", "Run into a slide and you fly at the end.", "Two people pull the plug in three seconds.", "The whistle stops everything in the water.", "Twenty seconds of sauna make you quick.", "Nobody in the water sees who rides the duck." },
	Jungle = { "Jump at a vine. Jump again to let go.", "Hold forward on a vine. You fly further.", "Eight planks, eight crossings. Count them.", "The fallen trunk never breaks.", "Platforms in the trees are safe. For a while.", "Lay something as heavy on the temple plate.", "Throw the plant a snack. It polishes.", "Sneak past the parrots." },
	Zoo = { "Shut a gate behind a hunter. It is caught.", "Every enclosure has a door for staff.", "Feed the animals. They return the favour.", "The train stops for nobody.", "Meerkats point at what hunts you.", "Stand on the giraffe. Look around.", "The lion sleeps. Be loud only once.", "Two levers? Hang a bucket on one." },
	Moon = { "Monsters follow your footprints.", "Outside, no monster can hear you.", "Sneak: your prints are far apart.", "A big jump leaves a gap in the trail.", "The rover sweeps prints away.", "Red lamps? Get under a roof." },
	Volcano = { "The lava climbs with the clock.", "The best things lie at the bottom.", "Turn a pump: the lava waits a while.", "Tip a barrel into a stream to cross it.", "Steam vents lift you one step up.", "The lift takes two, or one heavy thing." },
	Arctic = { "Stand still and you freeze. Find a fire.", "Two close together stay warm.", "Below 30 warmth, the screen ices over.", "Walk on the lake. Running cracks it.", "Break a friend out of the ice with your hands.", "Cocoa at the workshop. One cup each." },
	Desert = { "Dig where a spade stands. Or do not.", "Digging is loud. Listen while you dig.", "Storm coming? Hide in a safe building.", "A storm uncovers new things to dig up.", "The pyramid has a door. Push the golden hand.", "Crooked stones on a bridge? Step over them." },
	Cavern = { "The ceiling listens. Sneak, and it sleeps.", "Three bars full? Something comes loose.", "Stones fall on whoever was loudest.", "Dust and a ring on the floor? Step aside.", "A loud hunter gets the stone instead of you." },
	Graveyard = { "Lay loot on a stone with a mint candle.", "A grave trades once and never gives less.", "The bell after a trade wakes the neighbours.", "Heavy loot does not fit on the stone." },
	Farm = { "Corn hides you. It hides them just as well.", "The tractor seats four. Everything hears it.", "Out of fuel? Three yellow cans lie about.", "Tractors do not brake for monsters.", "Flat corn stays flat. Mow with care." },
	Forest = { "Light a campfire. Hunters stay away from it.", "A fire burns for 20 seconds. Stay close to it.", "Fire does not stop what they throw.", "Take the bridge. The stream slows you down." },
} :: { [string]: { string } }

RunText.Chatter = {
	Lure = { "OVER HERE! THEY'RE OVER HERE!", "HELLO? YES, THEY'RE NEAR THE SHELVES!", "I CAN SEE THEM! LOUDLY!", "WARMER. WARMER. RIGHT THERE!", "THIS ONE IS SNEAKING. BADLY." },
	Idle = { "NICE STAPLER.", "IS THIS A PROMOTION?", "I KNOW MY RIGHTS.", "WHO CHOSE THIS CARPET?" },
}

return RunText
