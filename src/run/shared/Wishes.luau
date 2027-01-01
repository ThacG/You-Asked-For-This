--!strict
-- What every target wishes for on the way home, and what it says about it. One wish each, and no two targets want the same thing.
-- measure: what the server counts, see Care. least or most: how much of it. Before the review nobody is told, but it grumbles and cheers.
--   hint: what it grumbles while the wish is open, glad: what it cheers once it is fulfilled. Both stand on a note, so they are short.
--   good, bad: its own sentence in the review. index: what the index says once the wish was found.
local Wishes = {}

export type Wish = { measure: string, least: number?, most: number?, before: boolean?, hint: string, glad: string, good: string, bad: string, index: string } -- before: it has to happen before somebody picks it up

local function row(measure: string, least: number?, most: number?, hint: string, glad: string, good: string, bad: string, index: string, before: boolean?): Wish
	return { measure = measure, least = least, most = most, hint = hint, glad = glad, good = good, bad = bad, index = index, before = before }
end

Wishes.List = {
	Chicken = row("Hurry", nil, 2, "Must we run? I have short legs.", "A lovely calm walk.", "Nobody ran. My feathers still sit.", "I was jogged home. I do not jog.", "It hates running. Carry it without hurrying."),
	Cat = row("Sneak", 10, nil, "Could you walk more quietly?", "Finally, soft paws.", "You sneak almost as well as me.", "You walk like a wardrobe.", "It likes soft steps. Sneak with it for a while."),
	Dog = row("Stops", 4, nil, "Wait! I want to smell that!", "So many smells! Best day!", "We stopped everywhere. I smelled all of it.", "We never stopped once. I missed every smell.", "It wants to stop and sniff. Pause four times on the way."),
	Pig = row("Nap", 8, nil, "Is there a break in this job?", "That was a very good break.", "We had a proper break. True professionals.", "No break. I will tell the union.", "It wants one long break. Stand still with it for a while."),
	Cow = row("Floor", 6, nil, "Put me down. I want to graze.", "Crunchy floor. Thank you.", "I was put down to graze. Very thoughtful.", "My hooves never touched the floor.", "It wants to graze. Set it down gently for a moment."),
	Rabbit = row("Jump", 6, nil, "Why are we not hopping?", "Hop! You are one of us now.", "You hop well for somebody with small ears.", "You walked. All the way. How sad.", "It wants to hop. Jump six times with it."),
	Monkey = row("Greet", 3, nil, "That is not how we say hello.", "Good dance! Hello to you too.", "You danced hello. We are family now.", "Grabbed without a hello. Rude.", "It wants a greeting. Jump three times near it before you grab it.", true),
	Capybara = row("Home", 60, nil, "Slowly, slowly. What is the rush?", "Now we are both relaxed.", "We took our time. Perfect.", "So much hurry. I nearly woke up.", "It is never in a hurry. Take a whole minute to bring it home."),
	Duck = row("Ducks", 3, nil, "DUCK! No, I mean you. Duck!", "You ducked! I love this game.", "Every time I said duck, you ducked.", "I said duck. Nobody ducked.", "It wants you to duck. Crouch three times with it."),
	Penguin = row("Side", 6, nil, "We walk from side to side.", "That is how one waddles!", "You waddled. Sideways, like a gentleman.", "You walk so straight. It looked strange.", "It wants to waddle. Walk sideways with it."),
	Pizza = row("Home", nil, 60, "I am getting cold here.", "Still warm!", "Delivered hot. That is how it is done.", "I arrived cold. So was my heart.", "It wants to be home within a minute, before it is cold."),
	Burger = row("Taken", nil, 90, "Is anybody hungry out there?", "That was fast food!", "Picked up quickly. Fast food, as promised.", "I waited so long that my lettuce gave up.", "It is fast food. Pick it up within 90 seconds.", true),
	Donut = row("Line", 45, nil, "All these corners make me dizzy.", "Straight ahead! Wonderful.", "One long straight line. I felt like a wheel.", "Corner after corner. I have no corners myself.", "It likes to roll straight ahead. Walk 45 studs without a turn."),
	Banana = row("SneakIn", 1, nil, "Careful at the door. People slip.", "Nobody slipped at the door!", "You crept in. Nobody slipped. My proudest day.", "You stormed through the door. Near a banana!", "It wants a careful arrival. Sneak into the capsule."),
	Taco = row("Hurry", 10, nil, "Faster! I am spicy, not patient!", "That is the speed I like!", "You ran until you were red. Like me.", "So slow. I nearly became mild.", "It wants speed. Keep trying to run with it."),
	Cake = row("Loud", 3, nil, "A party should be louder.", "Now that is a party!", "So much noise! Was it my birthday?", "Quiet as a library. Who wants cake in a library?", "It wants a party. Make noise around it three times, for example by dropping loot."),
	IceCream = row("Jump", nil, 0, "No jumping! My scoops are loose!", "Both scoops still on top.", "Not a single jump. My scoops say thank you.", "You jumped. One scoop has moved out.", "Its scoops are loose. Never jump with it."),
	Cheese = row("Taken", 75, nil, "I am not ripe yet. Come back later.", "Now I am ripe.", "You let me ripen. A person of taste.", "Picked too young. I had no time to smell.", "It has to ripen. Leave it alone for the first 75 seconds.", true),
	Coffee = row("Still", nil, 4, "Keep moving. I am getting cold.", "Still hot and awake.", "You never stood still. That is my effect.", "You stood around while I went cold.", "It gets cold. Hardly ever stand still with it."),
	Phone = row("Left", 60, nil, "I have a call in a minute.", "Right on time for my call.", "Home with a minute to spare. I made my call.", "I missed my call. It was my mother.", "It has an appointment. Be back with a minute on the clock."),
	Toilet = row("BackIn", 1, nil, "One sits down backwards, you know.", "Well parked!", "Brought in backwards, as it should be.", "Nobody ever thinks of turning around.", "It wants to be parked properly. Walk into the capsule backwards."),
	Money = row("Pockets", 3, nil, "Money likes company.", "So many rich friends in here!", "Your pockets were full. I felt at home.", "Empty pockets. I was the only money there.", "It likes company. Come home with three things in your pockets."),
	Diamond = row("Look", 4, nil, "Is nobody going to look at me?", "Yes. Look. Keep looking.", "You stood there and stared. Correct.", "I sparkled and nobody stopped to look.", "It wants to be admired. Stand still and look at it while it lies there."),
	Sock = row("Back", 5, nil, "I want to see where we came from.", "I can see the other sock waving!", "You walked backwards so I could wave. Thank you.", "I never got to look back at the other one.", "It misses the other sock. Walk backwards with it."),
	Homework = row("Loud", nil, 1, "Quiet, please. I am difficult.", "Silence. I can hear myself think.", "Peace and quiet. I nearly solved myself.", "So loud! Now question three is wrong.", "It needs quiet. No more than one loud noise around it."),
	Fish = row("JumpIn", 1, nil, "In my family we arrive with a jump.", "What a splash!", "You jumped in like a salmon. Ten points.", "You walked in. On legs. How dry.", "It wants a leap home. Jump into the capsule."),
	Balloon = row("Pockets", nil, 0, "Your pockets are pulling me down.", "Light as air!", "Nothing in your pockets. We floated home.", "You were so heavy. I am a balloon, not a crane.", "It loves light people. Come home with empty pockets."),
	Football = row("Shot", 20, nil, "Shoot! Why does nobody shoot?", "GOAL!", "A real shot, straight in. The crowd went wild.", "I rolled in like a potato. No goal, no cheering.", "It wants a goal. Shoot it into the capsule at full speed."),
	Magnet = row("Door", 5, nil, "Oh! What a big steel door that is.", "I said goodbye to the door.", "We stopped at the big door. We are still in touch.", "Rushed past the nicest door of my life.", "It likes the steel door. Wait with it in front of the capsule."),
	Pumpkin = row("Danger", 5, nil, "Take me to the monster. I want to scare it.", "Did you see its face? Boo!", "We scared the monster. It pretends we did not.", "Never got to scare anybody. All dressed up, too.", "It wants to scare somebody. Stay near a monster with it."),
	Piano = row("Climb", nil, 6, "Not the stairs. Please not the stairs.", "No stairs. Bless your backs.", "No stairs. My legs are the same length again.", "Stairs. Why are there always stairs?", "It hates stairs. Do not carry it up more than you must."),
	Train = row("Stops", nil, 2, "We do not stop between stations.", "Right on schedule.", "No stops on the way. The timetable wept with joy.", "More stops than stations. I will be late for years.", "It has a timetable. Lead it home with hardly a stop."),
	Potato = row("Rest", 12, nil, "Too much walking. Is there a sofa?", "Ahh. Doing nothing.", "We did a lot of nothing together. My best shift.", "Work, work, work. I am a couch potato.", "It is a couch potato. Do nothing beside it for a while."),
	NestEgg = row("Held", 45, nil, "Brr. I am still cold.", "Warm all the way through.", "You kept me warm. I may call you mum.", "Never long enough in your arms to get warm.", "It wants to be warm. Hold it for 45 seconds."),
	Teddy = row("Danger", nil, 4, "There is something big. Hold me.", "No monsters in sight.", "No monster came close. I slept a little.", "Monsters, so close. I need my own teddy now.", "It is afraid. Keep away from monsters with it."),
	Unicorn = row("Round", 1, nil, "Walk around me once. I sparkle on all sides.", "You saw all my sides!", "You walked around me once. Somebody with manners.", "You only ever saw my left side.", "It wants to be seen from all sides. Walk around it once."),
	ToyCar = row("Walk", 250, nil, "Brumm! Once more around the block!", "What a trip! I am nearly out of road.", "A long drive with a view. Brumm!", "So short. I had packed sandwiches.", "It wants a long drive. Carry it the scenic way."),
	LuckyBlock = row("Shakes", 8, nil, "Shake me. You know you want to.", "Something moved in here!", "You shook me. Now neither of us knows what is inside.", "Nobody even shook me. Were you not curious?", "It wants to be shaken. Turn left and right with it."),
	Umbrella = row("Spin", 3, nil, "Have you never sung in the rain?", "Round and round! What a show!", "We twirled. I expect a musical.", "Not one twirl. I am not just for the weather.", "It wants to twirl. Turn around three times with it."),
	Star = row("Wait", 4, nil, "First you wish for something. Everybody knows that.", "Wish noted. I will see what I can do.", "You made a wish first. It is being processed.", "Picked up without a wish. What am I for?", "It wants a wish. Stand still beside it before you pick it up.", true),
	Crown = row("Bow", 3, nil, "One bows before one touches me.", "You may rise.", "You bowed before you touched me. Well trained.", "Touched without a bow. In my palace!", "It wants a bow. Crouch before it, then pick it up.", true),
	Trophy = row("Cheer", 3, nil, "Winners jump. Just saying.", "And the crowd goes wild!", "You jumped for joy with me. Gold for that.", "You came home with a trophy and did not even jump.", "It wants a party at the finish. Jump three times near the capsule."),
	Turtle = row("Away", nil, 8, "Hello? Do not leave me behind.", "We stayed together. I like that.", "You waited for me. Nobody ever waits.", "You were always so far ahead. I saw your back.", "It hates being alone. Stay close to it."),
	TreasureMap = row("Farther", 30, nil, "An adventure never goes straight home.", "Now this is an adventure!", "A proper adventure, with a detour.", "Straight home. That was a walk, not an adventure.", "It wants an adventure. Go further away before you go home."),
	RobotDog = row("Pat", 5, nil, "Patting slot is empty. Please pat.", "Patting complete. Tail at 100 percent.", "I was patted. Error: too happy.", "No pats received. Tail switched off.", "It wants to be patted. Crouch beside it for a while."),
} :: { [string]: Wish }

function Wishes.of(target: any): Wish?
	return if type(target) == "string" then Wishes.List[target] else nil
end

-- Was it fulfilled with this much of it?
function Wishes.met(wish: Wish, have: number): boolean
	return have >= (wish.least or -math.huge) and have <= (wish.most or math.huge)
end

return Wishes
