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
RunText.Names = { Backrooms = "Back office", IceCream = "Ice cream" } :: { [string]: string }
function RunText.name(id: string): string
	return RunText.Names[id] or id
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
	LowGravity = { name = "LOW GRAVITY", tip = "Loot floats. Jump for it.", short = "Jump for the loot." },
	Slippery = { name = "SLIPPERY FLOORS", tip = "Brake early. Everything else slides too.", short = "Brake early." },
	Blackout = { name = "BLACKOUT", tip = "Your torch gives you away. Switch it off to hide.", short = "Torch off to hide." },
	Overtime = { name = "OVERTIME", tip = "15% less time, 25% more pay.", short = "Hurry up." },
	Echoes = { name = "ECHOES", tip = "Every sound carries much further. Yours too.", short = "Walk softly." },
	Rage = { name = "RAGE", tip = "Everything that hunts you is faster and angrier.", short = "Do not get seen.", giant = "It hardly ever leaves." },
	Double = { name = "DOUBLE TROUBLE", tip = "Twice the hunters.", short = "One more than you can see.", giant = "Two are coming." },
	Fog = { name = "FOG", tip = "You see less. So does everything else.", short = "Stay together. Listen." },
	Flood = { name = "FLOOD", tip = "Knee deep. Slow, and every step splashes.", short = "Sneaking does not splash." },
	Lava = { name = "THE FLOOR IS LAVA", tip = "Not all of it. Leave the orange circles.", short = "Leave the orange circles." },
	Meteors = { name = "METEORS", tip = "They come through the roof. Leave the red circles.", short = "Leave the red circles." },
	Tiny = { name = "TINY", tip = "You are half as big. Harder to see, slower to flee.", short = "Small is hard to see." },
	Speed = { name = "TOO MUCH SUGAR", tip = "Everybody is faster. Everybody.", short = "They are faster, too." },
	Sleepy = { name = "SLEEPY", tip = "Everybody is slower. The clock is not.", short = "The clock is not tired." },
	Backwards = { name = "BACKWARDS", tip = "Now and then your legs do the opposite.", short = "Watch for the flip." },
	Wind = { name = "STORM", tip = "Gusts push you away. Get behind something solid.", short = "Hide behind something solid." },
	Invisible = { name = "INVISIBLE", tip = "You cannot see what hunts you. Watch for dust and listen.", short = "Watch the dust. Listen." },
	Freeze = { name = "FREEZE", tip = "When the music stops, stand still.", short = "Music stops? Stand still." },
	Swap = { name = "SWAP", tip = "Every now and then you trade places.", short = "You will trade places." },
}

-- A sign in the middle of the screen while a problem comes and goes. Two or three words, read in passing.
RunText.Signals = {
	Backwards = { Warn = "LEGS FLIP SOON", On = "LEGS ARE BACKWARDS" },
	Wind = { Warn = "GUST COMING", On = "GET BEHIND SOMETHING" },
	Freeze = { Warn = "GET READY TO FREEZE", On = "DO NOT MOVE" },
	Swap = { Warn = "TRADING PLACES", On = "SWAP" },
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

RunText.Phases = {
	Boarding = "WAITING FOR THE CREW",
	Write = "WRITE YOUR CONTRACT",
	Reveal = "THE CONTRACT",
	Travel = "ON THE WAY",
	Contract = "ON THE JOB",
	Vote = "RETURN OR GO DEEPER?",
	Ended = "RUN OVER",
}

-- One line per notice: title, body, and which signal colour to use.
RunText.Notices = {
	HandsFull = { "POCKETS FULL", "You can carry four things. Drop one or go back.", "info" },
	ArmsFull = { "BOTH ARMS FULL", "Put that down first.", "info" },
	Full = { "FULL", "No room left. You still carry the rest.", "warn" },
	Taken = { "TAKEN", "Something is already there.", "warn" },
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
	Delivered = { "JOB DONE", "It is aboard. Press LEAVE, or go back for more loot.", "good" },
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
	Lava = { "HOT FLOOR", "Leave the orange circles. Jumping helps.", "danger" },
	Meteor = { "METEOR", "It lands in the red circle. Keep moving.", "danger" },
	Moved = { "YOU MOVED", "When the music stops, stand still. Everything heard you.", "danger" },
	Swapped = { "SWAPPED", "You are somewhere else now.", "info" },
	Peek = { "IT IS LOOKING IN", "Do not move a muscle.", "warn" },
	Repaired = { "LIGHTS ON", "Nobody has to pay the bill now.", "good" },
	PaidBill = { "LIGHTS ON", "Head office paid the bill. Reluctantly.", "info" },
	Forced = { "DOOR OPEN", "That will leave a mark.", "good" },
	BonusReady = { "BONUS SAFE", "That is enough extra loot. Now bring it home.", "good" },
	BonusPaid = { "BONUS PAID", "Head office liked the extra loot.", "good" },
	Leaving = { "DOORS CLOSING", "Get aboard now.", "danger" },
	NotDone = { "NOT YET", "Bring it aboard first.", "info" },
	Late = { "WELCOME BACK", "Your seat and locker are where you left them.", "good" },
	Censored = { "HEAD OFFICE SAID NO", "Your word was not printed. The dice picked one.", "info" },
	SaveFailed = { "PAY IS LATE", "It is safe and arrives in the lobby.", "warn" },
} :: { [string]: { string } }

RunText.Endings = {
	Returned = { "SHIFT OVER", "Everything aboard is banked." },
	Missed = { "CONTRACT MISSED", "Head office wants you back. Your loot is banked, but there is no contract pay." },
	Closed = { "SERVER CLOSING", "Not your fault. Everything aboard is banked." },
	Down = { "THE WHOLE CREW IS DOWN", "The loot is lost. Head office sends its regards." },
	LeftBehind = { "THE CAPSULE LEFT EMPTY", "Nobody was aboard. The loot is lost." },
	Abandoned = { "RUN ABANDONED", "Nobody came back in time. The loot is lost." },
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
	Any = {
		Talk = { "Hm-hm-hm.", "La la la.", "Nobody saw me." }, Gasp = { "!!!", "EEK!" }, Yell = { "AAAAH!", "NOPE NOPE NOPE!" }, Peep = { "...", "shhh." },
		Pant = { "*huff* *huff*", "*wheeze*" }, Caught = { "OH COME ON!" }, Carried = { "PUT ME DOWN!", "THIS IS A KIDNAPPING!", "I HAVE A LAWYER!" }, Knock = { "Oops.", "Was like that already." },
	},
	Dog = { Talk = { "Woof!", "Play?", "Friend?" }, Gasp = { "Arf?!" }, Yell = { "WOOF WOOF!", "BEST GAME EVER!" }, Peep = { "...boof." }, Caught = { "YOU GOT ME! AGAIN!" }, Carried = { "ARE WE GOING FOR A WALK?!", "WOOF! WOOF! WOOF!", "I LOVE THIS JOB!" } },
	Pig = { Talk = { "Oink.", "Snack?" }, Gasp = { "Oink?!" }, Yell = { "SQUEEEEE!" }, Peep = { "...oink." }, Caught = { "I WAS EATING!" }, Carried = { "SQUEEE! NOT THE CANTEEN!", "I AM NOT BACON!", "IS THERE FOOD THERE?!" } },
	Cow = { Talk = { "Moo.", "Moo?", "Mmmmeeting." }, Gasp = { "Moo?!" }, Yell = { "MOOOOOVE!" }, Peep = { "...mm." }, Caught = { "HOW ARE YOU LIFTING ME?" }, Carried = { "MOOOO!", "MIND YOUR BACK!", "THIS IS UDDER NONSENSE!" } },
	Rabbit = { Talk = { "*sniff*", "Late, late, late." }, Gasp = { "!!" }, Yell = { "MEETING! MEETING!", "SO LATE!" }, Peep = { "*sniff*" }, Caught = { "I HAVE A SCHEDULE!" }, Carried = { "I HAVE NINE MEETINGS!", "MY EARS! MIND MY EARS!", "WALK FASTER THEN!" } },
	Monkey = { Talk = { "Ook?", "Ooh. Shiny." }, Gasp = { "OOK?!" }, Yell = { "OOK OOK AAH!" }, Peep = { "...ook." }, Knock = { "Hihi.", "Ook. Broke.", "Ten points!" }, Caught = { "EEEK!" }, Carried = { "OOK! THAT IS MY SPOT!", "GIVE BANANA! NOW!", "AAH! AAH! AAH!" } },
	Capybara = { Talk = { "It is fine.", "No rush.", "Ahh." }, Gasp = { "Oh." }, Yell = { "I suppose I should run." }, Peep = { "Still fine." }, Pant = { "That was enough." }, Caught = { "Okay." }, Carried = { "This is fine.", "NICE BREEZE UP HERE.", "NO RUSH, REALLY." } },
	Duck = { Talk = { "Quack.", "Quack?" }, Gasp = { "QUACK?!" }, Yell = { "QUACK QUACK QUACK!" }, Peep = { "...quack." }, Caught = { "QUAAACK!" }, Carried = { "QUACK! LIFEGUARD!", "I CAN'T SWIM! HELP!", "QUACK! MIND THE RING!" } },
	Penguin = { Talk = { "Honk.", "Noot." }, Gasp = { "HONK?!" }, Yell = { "NOT THE TUXEDO!" }, Peep = { "...honk." }, Caught = { "UNDIGNIFIED!" }, Carried = { "I HAVE A GALA AT EIGHT!", "HONK! HONK! HONK!", "MIND THE BOW TIE!" } },
	Pizza = { Talk = { "Thirty minutes or free.", "Extra me, please." }, Yell = { "NOT DELIVERY!", "I AM STILL HOT!" }, Carried = { "DO NOT TILT ME!", "HANDS OFF MY CRUST!", "WHO ORDERED THIS?!" } },
	Burger = { Talk = { "Mmm. Me.", "Want fries?" }, Yell = { "NOT ON THE MENU!" }, Carried = { "I COME WITH NO SAUCE!", "WATCH THE LETTUCE!", "I WANT THE MANAGER!" } },
	Donut = { Talk = { "Wheee.", "Round and round." }, Yell = { "YOU CAN'T CATCH A CIRCLE!" }, Carried = { "FINGERS OUT OF THE HOLE!", "I AM ON A BREAK!", "SPRINKLES! I'M LOSING SPRINKLES!" } },
	Banana = { Talk = { "Appealing, no?", "I split." }, Yell = { "LET'S SPLIT!" }, Carried = { "DON'T PEEL ME!", "I BRUISE EASILY!", "NOT NEAR THE MONKEY!" } },
	Taco = { Talk = { "Let's taco 'bout it.", "Crunch." }, Yell = { "I'M SPILLING!" }, Carried = { "HOLD ME LEVEL!", "I'M FALLING APART!", "IT'S NOT EVEN TUESDAY!" } },
	Cake = { Talk = { "Is it my birthday?", "Make a wish." }, Yell = { "NOBODY SANG!" }, Carried = { "MIND THE ICING!", "BLOW THE CANDLE OUT FIRST!", "NOBODY SANG FOR ME!" } },
	IceCream = { Talk = { "Brr. Nice.", "Drip." }, Yell = { "I'M MELTING!" }, Carried = { "YOUR HANDS ARE WARM!", "HURRY! I'M MELTING!", "DON'T YOU DARE LICK!" } },
	Cheese = { Talk = { "Say me.", "I'm grate." }, Yell = { "NO CRACKERS!" }, Carried = { "THIS STINKS!", "THAT WAS NOT VERY GOUDA!", "NOT THE FRIDGE!" } },
	Coffee = { Talk = { "HiHiHi!", "MoreMoreMore." }, Yell = { "GOGOGOGO!" }, Carried = { "CAREFUL! CONTENTS HOT!", "I HAVEN'T SLEPT IN DAYS!", "WHY ARE YOU SO SLOW?!" } },
	Phone = { Talk = { "RING RING!", "41 missed calls." }, Yell = { "1% BATTERY!" }, Peep = { "bzzt." }, Carried = { "RING RING! IT'S YOUR MUM!", "PLEASE HOLD THE LINE!", "WE'VE BEEN TRYING TO REACH YOU!" } },
	Toilet = { Talk = { "Occupied.", "*flush*" }, Yell = { "I NEED TO GO!" }, Carried = { "WASH YOUR HANDS!", "OCCUPIED! OCCUPIED!", "THIS JOB STINKS!" } },
	Money = { Talk = { "Ka-ching.", "Time is me." }, Yell = { "I'M OUT OF HERE!" }, Carried = { "YOU CAN'T AFFORD THIS!", "I WAS JUST GETTING INTEREST!", "THAT'S TAXABLE!" } },
	Diamond = { Talk = { "*sparkle*", "Shine on." }, Yell = { "DON'T TOUCH! SMUDGES!" }, Carried = { "FINGERPRINTS! EVERYWHERE!", "UNDER PRESSURE AGAIN!", "GLOVES! WEAR GLOVES!" } },
	Sock = { Talk = { "Alone again.", "Where's Gary?" }, Yell = { "NOT THE WASHING MACHINE!" }, Carried = { "I'M MISSING GARY!", "THAT'S NOT YOUR SIZE!", "I SMELL FEAR. NO, THAT'S ME." } },
	Homework = { Talk = { "Remember me?", "Due tomorrow." }, Yell = { "THE DOG ATE ME!" }, Carried = { "YOU CAN'T HIDE FROM ME!", "SHOW YOUR WORKING!", "I'M DUE IN FIVE MINUTES!" } },
	Fish = { Talk = { "Blub.", "Who are you again?" }, Yell = { "BLUB BLUB BLUB!" }, Carried = { "WATER! WATER!", "BLUB! WHO ARE YOU?!", "WHERE ARE WE GOING? WHERE?" } },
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

-- Tips for whatever has to be caught, and for what is after the crew. The clock takes them in turns.
RunText.TargetTips = {
	Chicken = { "Listen for clucks, follow feathers.", "Sneak up behind it, slowly.", "A long chase tires the chicken.", "Drop food near it and wait." },
	Cat = { "Do not stare at it. Turn your back.", "Ignore the cat and it comes to you.", "Something fell over? Cat.", "It is fast, but soon out of breath.", "A napping cat hears less." },
	Dog = { "Walk away from it. It follows.", "Turn round and it plays catch.", "It barks a lot. Follow the noise.", "Drop food near it and wait." },
	Pig = { "It cannot resist food. Drop some.", "It is slow. Just keep going.", "Follow the oinks.", "While it eats, sneak up." },
	Cow = { "Everybody hears it. Hunters, too.", "It is slow, but it runs for long.", "Walk, do not run. It hardly cares.", "A napping cow hears less." },
	Rabbit = { "Fast, but only for three seconds.", "It hides. Look behind shelves.", "Chase it twice, then grab it.", "Sneak up behind it, slowly." },
	Monkey = { "Something fell over? Monkey.", "Turn your back and it gets curious.", "It is fast, but soon out of breath.", "Drop food near it and wait." },
	Capybara = { "Do not run. It minds nothing else.", "Walk slowly and pick it up.", "It naps a lot.", "Turn your back and it comes to you." },
	Duck = { "Listen for quacks.", "Sneak up behind it, slowly.", "A long chase tires the duck.", "Drop food near it and wait." },
	Penguin = { "It is slow, but it never gives up.", "Two of you? Cut off its way.", "Sneak up behind it, slowly.", "Drop food near it and wait." },
	Pizza = { "Follow the yellow drops.", "Sneak up behind it, slowly.", "A long chase tires it." },
	Burger = { "It is slow and not very shy.", "Lost lettuce shows where it went.", "Sneak up behind it, slowly." },
	Donut = { "It dashes about. Wait for it.", "Fast, but soon out of breath.", "Follow the pink crumbs." },
	Banana = { "It likes to hide. Check corners.", "Sneak up behind it, slowly.", "A long chase tires it." },
	Taco = { "It loses salad when it runs.", "It is shy. Sneak from far away.", "Soon out of breath." },
	Cake = { "It wants to be noticed. Wait.", "It is slow. A sprint is enough.", "Stand still and it comes closer." },
	IceCream = { "Running melts it. Make it run.", "Follow the drops.", "It rests for long. Do not wait." },
	Cheese = { "It keeps quiet and hides.", "Look for crumbs.", "Sneak up behind it, slowly." },
	Coffee = { "Very fast for four seconds.", "It cannot sit still. Wait for it.", "Chase it once, then grab it." },
	Phone = { "It rings. Hunters hear it, too.", "Wait for the next call.", "Get it aboard before it rings.", "Sneak up behind it, slowly." },
	Toilet = { "Follow the flush.", "It is slow, but it runs for long.", "Hunters hear it, too." },
	Money = { "It never stays with anyone.", "Follow the lost notes.", "It is very shy. Sneak early.", "Two of you? Cut off its way." },
	Diamond = { "It glows. Look for blue light.", "It hides and keeps quiet.", "It is very shy. Sneak early." },
	Sock = { "It hides and says nothing.", "Look behind and between things.", "Soon out of breath." },
	Homework = { "Stop looking. It finds you.", "Stand still and it comes closer.", "It is slow. A sprint is enough." },
	Fish = { "It needs water. Three seconds.", "Chase it once, then grab it.", "It rests for long. Take your time." },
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
	Slime = { "It is slow, but it never stops.", "Each jump can split it.", "Leave the red circle, then pass it.", "Do not get stuck between them." },
} :: { [string]: { string } }

RunText.Chatter = {
	Lure = { "OVER HERE! THEY'RE OVER HERE!", "HELLO? YES, THEY'RE NEAR THE SHELVES!", "I CAN SEE THEM! LOUDLY!", "WARMER. WARMER. RIGHT THERE!", "THIS ONE IS SNEAKING. BADLY." },
	Idle = { "NICE STAPLER.", "IS THIS A PROMOTION?", "I KNOW MY RIGHTS.", "WHO CHOSE THIS CARPET?" },
}

return RunText
