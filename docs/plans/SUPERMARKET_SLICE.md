# Procedural supermarket plan

**Status: phases 1 to 3 passed Thac's playtest on 30 December 2026. Writing the contract, the surprises, the back office, the kaiju, the cat and breaking furniture are built and tested in Studio with one and two players. They wait for Thac to play them.** Written from Thac's playtest and the gameplay vision that Codex wrote for Thac.

## Seventh round, many words, 30 December 2026

Thac wants whatever people are most likely to type to exist, and nothing may feel like a copy. What the game knows now:

| Blank | Known |
| --- | --- |
| Something to catch, 26 | Chicken, cat, 8 more animals, 8 kinds of food and 8 office things. Each has a trick, listed in Creatures/Tricks. |
| Monster, 26 | Dinosaur, kaiju, zombies, ghost, statue, clown, spider, shark, robot, slime, and the sixteen below |
| Problem, 19 | The first seven, and fog, flood, lava, meteors, tiny, speed, sleepy, backwards, wind, invisible, freeze and swap |
| Place, 13 | Supermarket, back office, school, hospital, prison, mansion, space station, forest, city, beach, museum, circus, castle |

A word nobody listed goes to Roblox's text AI, which picks the closest thing in the list. If it takes too long, the dice decides.

| Monster | Only this one |
| --- | --- |
| Skeleton | Throws its own arm, which comes back. Falls into a heap of bones to rest. |
| Vampire | Turns into bats and crosses the room along a lane. Every bite makes it faster. |
| Alien | A saucer's light follows you. Whoever is in it when it stops wakes up somewhere else. |
| Werewolf | Three claws in a row, follows your scent and howls, which slows everybody near. |
| Mummy | A bandage pulls you over the floor to it |
| Witch | Her flasks turn you into a small frog without hands for seven seconds |
| Pirate | Three cannonballs in a row. He collects loose loot in a chest that the crew can empty. |
| Ninja | A fan of throwing stars, and every second time smoke. Then it stands behind you. |
| Dragon | Breathes fire along a lane. The furniture in it keeps burning, and the fire jumps to the next piece. |
| Bear | Slams the floor. A wave runs outwards that you have to jump over. It drops everything to eat loot somebody put down. |
| Gorilla | Picks up a real piece of furniture and throws it at you |
| Snake | Swallows you whole. Your crew sees the bulge. Seven jumps and you are out. |
| Bees | A swarm that draws signs in the air. It leaves people alone who stand still. |
| Wizard | A magic ball that follows you around corners until it runs out |
| Devil | A closing ring of fire with one gap, marked with arrows |
| Yeti | A snowball that freezes you in a block of ice. A colleague can break it. |

| Place | Only this one |
| --- | --- |
| Supermarket | A new layout every time, with shutters and shelves to climb |
| Back office | Walls that move |
| School | Lockers to hide in, for a short while |
| Hospital | Buttons that ring a bell somewhere else and send the monster there |
| Prison | Levers that drop gates, also on a monster's head |
| Mansion | Paintings that are secret doors |
| Station | Rooms without gravity that blink first |
| City | Traffic. Cars honk, then race from tunnel to tunnel and hit players and monsters. A button calls a taxi. |
| Forest | Campfires to light. Hunters stay out of the circle for 20 seconds, but what they throw still hits. |
| Beach | A horn blows and the sea comes in. Everybody wades slowly, unless they take a surfboard. When the water goes, it leaves new loot behind. |
| Museum | Laser beams in the doorways. Jump over the low ones, wait until the tall ones blink. Touching one rings the alarm, and every hunter hears it. A fuse box turns all of them off for 16 seconds. |
| Circus | Cannons for people. You fly over the tents to the partner cannon and land on whatever stands there. |
| Castle | Catapults that throw the loot in your hand back to the capsule |

![Beach, museum, circus and castle](../../assets/previews/Run_Places_Four.jpg)

**Results.** All rule suites pass, among them a fair-fight check for every monster in the shop and in the narrow corridors. In Studio with one player: 25 checks on skeleton to ninja, 26 on dragon to yeti, 31 on storage, winning three times and going deeper. With two simulated players: cat and kaiju in the back office, and 15 checks on what the places up to the station do. Beach, museum, circus and castle: 24 checks with one player, 60 fps in the castle. Not tested yet: dragon to yeti and the four newest places with two players, phones and controllers.

## Sixth round, a second place, a kaiju, a cat and furniture that breaks

**To play it:** open `assets/.local/CapsuleRun/CapsuleRun_Work.rbxlx` and press Play. Write `backrooms` as the place, `kaiju` as the monster and `cat` as the thing to catch. Every mix with the supermarket, the dinosaur and the chicken works too.

![The kaiju walks past the window](../../assets/previews/Run_Kaiju_Window.jpg)

![The cat after the job](../../assets/previews/Run_Cat_Aboard.jpg)

| New | What it does | What the crew can do |
| --- | --- | --- |
| Kaiju | Too big for any building, so it stays outside. It walks past the window, stops to look in and roars. Inside, its foot (45 health) or its tail (35) comes through the roof every 12 to 20 seconds. | The lamps turn blue and a red circle fills up first. Nothing lands within 23 studs of the capsule door. |
| Cat | Hates being stared at and runs from it, fast but only for five seconds. Turn your back and it walks up to you. It naps, and it pushes things over. Five characters: grumpy, lazy, clingy, menace and posh. | Ignore it, let it come, then turn around and grab it |
| Back office | A new maze of empty yellow offices every time. Some walls move while nobody looks. | Follow the way-out signs. The way home always stays open, and the walls stop moving once somebody has the target. |
| Furniture that breaks | Whatever the dinosaur runs into flies, tips over or bursts. Shelves fall onto the next one. A falling shelf hurts. | Lure it into a big shelf. The crash dazes it for a moment. |

The kaiju is our own monster, picture J with Thac's crystal back. Godzilla belongs to Toho, so that name is not in the word list. Written, it counts as a word the game does not know.

A hunter never belongs to a place. The written word decides, and every monster works in every place through the fit rules.

### Results, 30 December 2026

| Check | Result |
| --- | --- |
| Rule tests | Every suite passes, in about 40 seconds. 58 cat rules and 34 chicken rules, in the shop and in the offices. |
| Simulated hunts, 30 for each crew | The cat was caught every time in both places. A sneaking player alone needs about 34 seconds in the shop. |
| Cat and kaiju in Play | Running from a stare, coming to a turned back, pushing things over, foot, tail, being carried and lying on the desk all work |
| Back office in Play | Blackout, slippery floors, low gravity, earthquake, parcel and stomps through the low ceiling work. The other three surprises were only tried in the shop. |
| Two simulated players | 16 checks with cat, kaiju and back office pass, 60 fps on both |
| One player, old monsters | Storage, winning, three depths, rage, double trouble and the limit pass |

**Not proven:** phones, a real controller, and more than two players. The seven new sounds need Thac's ear.

**More test switches on Workspace:** DevPlace, DevTarget and DevMonster choose for the test driver only, for example `Backrooms`, `Cat` and `Kaiju`. DevGiant with 6 brings the kaiju in a normal contract.

## Fifth round, surprises that work on any map

**To play it:** open `assets/.local/CapsuleRun/CapsuleRun_Work.rbxlx` and press Play. Surprises come by themselves, one or two at depth 1 and 2, two or three below.

![The ground shakes and red circles show where rocks land](../../assets/previews/Surprise_Quake.jpg)

![A parcel that beeps](../../assets/previews/Surprise_Parcel.jpg)

| Surprise | What happens | What the crew can do |
| --- | --- | --- |
| Power cut | All lamps go out for 45 seconds | Find the generator and hold the button for two seconds |
| Earthquake | Rocks fall three times where people stand. Each hit costs 25 health. | Step out of the red circles |
| Jammed door | The capsule shuts for 25 seconds. From depth 2 only, and never during a hunt. | Hold the door for three seconds |
| Special delivery | A heavy parcel worth $110 at depth 1 lands and beeps every four seconds. Everything hears it. | Carry it home or leave it |
| Bonus | Head office wants extra loot | Bring that much and the job pays 30% more |

Every surprise is announced, only one runs at a time, there are 45 quiet seconds after each, and none comes in the last minute. They use only what every map has: free floor, the clock and the capsule.

### Problems for any map

Loud chicken is gone, because it needed a chicken. Low gravity, slippery floors, blackout and overtime stay. New are:

| Problem | Words that give it, for example | What changes |
| --- | --- | --- |
| Echoes | echo, noise, opera | Every sound carries 1.7 times as far |
| Rage | rage, tantrum, hangry | Everything that hunts is faster and angrier |
| Double trouble | twins, clones, twice | Two hunters, each a bit smaller. They never go for the same person while there is a choice. |

### When something does not fit

Each place says how high and wide it is and what it has, such as water. Each monster and target says how big it is, how small it may get and what it needs. The rows are in `src/run/shared/Fit.luau`. In this order:

1. **It fits.** It comes at full size.
2. **A little too big.** It shrinks until it fits the doors and the ceiling, but never below the size at which it still looks right.
3. **Far too big**, such as a kaiju in the supermarket. It stays outside at full size and stomps through the roof. A shadow warns for two seconds, a hit costs 45 health.
4. **It cannot be there at all**, such as a shark without water. Head office crosses it out, sends something else and says so.

Two problems that spoil each other never come together. A test tries every monster, target and problem in every place, with invented ones too, so a new row that fits nowhere is noticed.

![A monster that is too big stomps through the roof](../../assets/previews/Fit_Stomp.jpg)

The kaiju from the sixth round now uses the third rule. The picture shows the older plain foot.

### Skipping

When more than half the crew skips, the whole contract appears at once for three seconds and then closes.

### Words the game does not know

The game counts them and sends the totals to the studio. Only words that passed Roblox's text filter count, once per player and contract, without names or IDs. Founders see them with `/words` in Discord or on the Words tab in Mission Control, most written first, with the last seven days. **Plan** makes a normal ticket. The public Lab page shows only what a founder marked as planned or built. If the website does not answer, the words wait and go out later, also from the next server.

The website and bot parts are on the branch `game-words` in both repositories and are not live yet.

### Results, 30 December 2026

| Check | Result |
| --- | --- |
| Rule tests | 86 run, 46 dinosaur and 38 chicken checks pass. 60 shops, none broken. |
| Simulated contracts, 20 of each | One careful player gets home in 14 without a problem, 11 with rage and 15 with two hunters. Four players with two hunters get home in 19. |
| Each surprise in Play | Announced, started, answered and ended as planned, with real button presses for generator, door and parcel. The bonus paid 52 instead of 40. |
| Fit in Play | A dinosaur 1.4 times as big shrank to fit. One 6 times as big stayed outside and stomped. |
| One player, both shops | All storage, slot, winning, depth and losing checks pass |
| Two simulated players | 67 writing and rescue checks, 51 old-shop checks and three left-behind rounds pass |
| Speed on the workstation | 60 fps with two dinosaurs |
| Words | The game's own batch went through the website and bot code on this computer: 4 counted, 0 when sent again, a wrong key refused. 148 bot tests and 34 website tests pass. |

**Not proven:** the last step from a Roblox server to the website, because Studio may not call this computer. Phone sizes were not looked at again, since the new texts use the same panels. The five new sounds need Thac's ear.

**Test switches on Workspace:** DevSurprise is Off or a list such as `Jam Quake`. DevGiant is a size as a multiple of the real dinosaur, such as 6 or 1.4.

## Fourth round, players write the contract

**To play it:** open `assets/.local/CapsuleRun/CapsuleRun_Work.rbxlx` and press Play. The form opens after the film.

![The form on a phone](../../assets/previews/Write_Form_Phone.jpg)

![The contract is read out at depth 3](../../assets/previews/Write_Reveal.jpg)

1. Each player secretly fills blanks: something to catch, a place, something scary and a problem. Alone you fill all four, two players take two each, and so on.
2. **One word per blank.** "Gravity is low" becomes GRAVITY. Typing GRAVITY gives low gravity.
3. The **dice** beside each blank fills in a random word that fits, a different one on every click.
4. You have 20 seconds. The dice fills whatever is still empty.
5. The contract is read out line by line with everyone's name. More than half the crew can skip.
6. A word the game does not know is still printed, crossed out and replaced: "SPOON. Never heard of it. A chicken will do."

| Problem | Words that give it, for example | What changes |
| --- | --- | --- |
| Low gravity | gravity, moon, helium | Jumps reach about 15 studs and loot floats |
| Slippery floors | ice, soap, wax | You need about three seconds to stop. The animals slide too. |
| Blackout | dark, night, midnight | Only the way out stays lit. Your torch helps you see and gives you away. T, D-pad up or the TORCH button turns it off. |
| Overtime | late, hurry | 15% less time, 25% more pay |
| Loud chicken | noise, scream | Replaced by Echoes in the fifth round |

Only one thing to catch, one place and one monster exist so far, so those three blanks change the words and not yet the game. More of them come in step 3 below.

### What gets harder with depth

Chosen by Claude Code because Thac asked it to decide. The numbers are in RunConfig.

| Depth | Pay | Harder | State |
| --- | --- | --- | --- |
| 1 | x1 | Only what the crew wrote | Built |
| 2 | x1.5 | The dinosaur hunts harder, about a fifth more lamps are broken, 10% less time | Built |
| 3 | x2 | Head office adds a second problem, the dinosaur never rests, hardly any light | Built |
| 4 | x3 | A second hunter, and two chickens of which one is fake | Designed |
| 5 | x3.25 | Two problems from head office, and sometimes something big | Designed |

Depth 3 stays the last one until 4 and 5 are built.

### Results, 30 December 2026

| Check | Result |
| --- | --- |
| Rule tests | 75 run, 45 dinosaur and 38 chicken checks pass. 60 shops, none broken. |
| One player, big shop | Storage, slots, winning, going down to depth 3, running out of time, going down and being left outside all pass |
| One player, old shop | Storage, winning and depths 1 to 3 pass |
| Two simulated players | 67 writing and rescue checks, 51 old-shop checks and three left-behind rounds pass |
| Speed on the workstation | 59 to 60 fps in overtime, blackout and slippery contracts |
| Phone and tablet sizes | Form, contract, torch and other buttons fit without overlapping |

Fixed on the way: two floodlights outside the capsule shone through its hull, SPRINT covered part of the jump button on tablets, and several hints were cut off.

**Not proven:** the on-screen keyboard, a real controller, and Roblox's text filter with a word it refuses. Studio does not filter text, so that needs a published private test. The form moves up when a keyboard covers it.

### Next steps

1. Done: writing the contract, with the five problems.
2. Done: surprises during a contract, on any map.
3. **Started:** more things to catch, more monsters and more places. Two of each exist, see the sixth round.

## Third round, after the concept pick

**To play it:** open `assets/.local/CapsuleRun/CapsuleRun_Work.rbxlx` and press Play. L replays the film.

![The checkouts](../../assets/previews/Shop_Checkouts.jpg)

![The dinosaur before a charge](../../assets/previews/Dinosaur_Guard.jpg)

| Thac asked for | What is there |
| --- | --- |
| Shop B, as detailed as possible, still generated | 133 models in 190 parts, from pipes and tills to stocked shelves and staff posters. The seed picks and places them, so every shop still differs. Wet floors reflect the lamps, except on phones. |
| Dinosaur B | Riot helmet, armour plates, tie and badge. Its head torch turns red when it attacks. |
| Chicken C | A proud rooster with a medal and half-closed eyes that blink |
| Attacks that hit moving players | It bites while running and charges at where you are heading. **Turn back as it lets go.** |
| A full sky, outer space | Real stars all round: a nebula, a galaxy at depth 2, a black hole at depth 3. The shop stands on a moon. |
| Models for everything | The capsule's outside too: a shared airlock, and on top the stapler, alarm clock, lunchbox, tape roll or snow globe it was made from. Its door lights turn green when open. |
| A finished film, clear of the doors | [Seven shots](LOADING_SEQUENCE.md), 11.4 seconds, with sound |

| Check, 29 December 2026 | Result |
| --- | --- |
| Rules | 61 run tests, 60 generated shops, 38 chicken and 41 dinosaur checks pass |
| A player who never stops moving, by the rules | Hit 4 to 6 times in 30 seconds. Before the change it was never. |
| The same in play, running in circles | 5 hits in 36 seconds, down after about 26 |
| One player, whole runs | Slots, storage, winning, three depths, missed, down and left outside all pass |
| Two simulated players | 60 rescue checks pass, a teammate left behind wakes up aboard three times out of three, and the old shop passes |
| iPhone 13 size in the simulator | Nothing overlaps, and every button is at least 57 px. Floor reflections are off. |
| Speed on Thac's PC | 60 fps, worst frame 20 ms, up to 239,000 triangles and 225 draw calls |

A bug found on the way: the dinosaur could stop behind a crate and snap at the air forever. It now goes to the nearest spot on its own side and keeps watching you.

![The capsule docked at the shop](../../assets/previews/Capsule_Docked.jpg)

![After the power cut](../../assets/previews/Shop_PowerCut.jpg)

**Not checked:** three or four players, real phones and controllers, and sounds by ear.

## Second round, after the first playtest

![The cabin at depth 3](../../assets/previews/Capsule_Storm.jpg)

| Thac's verdict | What changed |
| --- | --- |
| Not really fun, the place looks plain | The capsule has a modelled interior, and real things to pick up. The shop is dark, with broken lamps, and loses power near the end. The shop itself was still plain parts. |
| Outside the windows should look real | One big window with a moving view. Its clouds and storm were replaced by space in round three. The cabin gets darker with depth. |
| Dinosaur not scary, easy to avoid | It creeps up while you look away, freezes when you stare, screams before it runs, and follows a fresh trail. It is faster than running, so hiding is what works. |
| Carry four items, like Lethal Company | Four slots at the bottom. |
| Heavy things slow you and fill your hands | The chicken, a downed teammate, a meat crate and a cash register. Speed 12 instead of 16, no sprinting, and the slots cannot be used until you put it down. |
| Cool effects with Flare | Roar breath, charge dust, a crash with cracks and dizzy stars, feathers, lamp sparks, door steam, and a ring when the job is done |
| Chicken is alright, and the reason for a hit is always clear | Kept |

| Slots | Keyboard | Gamepad | Phone |
| --- | --- | --- | --- |
| Choose, or put it away with the slot in use | 1 to 4 | L1 and R1, which also pass through empty hands | Tap a slot |
| Drop | G | D-pad down | DROP beside the slots |

**The concepts Thac picked from:** ![Nine concepts](../../assets/previews/Concept_Sheet.jpg)

| Check, 29 December 2026 | Result |
| --- | --- |
| Rules | 60 run tests, 60 generated shops, 38 chicken and 31 dinosaur checks pass |
| One player in play | Storage, slots, winning, three depths, time running out, left outside and going down all pass |
| Two simulated players | Rescues 60 of 60 in the new shop, 51 of 51 in the old one |
| Practice bots with the harder dinosaur | 61 of 64 got home. They react at once, so people will find it harder. |
| Speed | 60 fps on Thac's PC, worst frame 27 ms during repeated charges |
| Phone size | Slots, dropping and carrying work in the simulator. No real phone yet. |

**Not checked:** sounds by ear, real phones and controllers, and three or four players. Claude Code reviewed the effects itself, without Flare's separate critic rounds.

## Phases 2 and 3, first version

These are the results before the changes above.

![Loss prevention, just before a charge](../../assets/previews/Dinosaur_Roar.jpg)

| To do | Keyboard | Gamepad | Phone |
| --- | --- | --- | --- |
| Sprint, loud | Hold Shift | Press the left stick | SPRINT |
| Sneak, silent | Hold Ctrl or C | B | SNEAK |
| Catch, pick up | E | X | Tap the prompt |
| Carry a downed teammate | Hold F | Hold Y | Hold the prompt |
| Put down | G | D-pad down | DROP |

**Questions for the playtest**

- Is it fun, and would you play it five times in a row?
- Is the dinosaur frightening enough, or too much?
- Is the chicken fun to catch alone, and with friends?
- Do you always know why you were hit?

| Check | Result |
| --- | --- |
| Chicken rules, 30 shops | 38 of 38. Practice bots caught it every time, in about 30 seconds and one or two chases. |
| Dinosaur rules, 20 shops | 27 of 27: it hears, looks, searches, gives up, warns before every attack and never camps the capsule |
| Whole contracts with bots | 79 of 80 got home, one ran out of time. Bots almost never get hit, because they react at once and never stop for loot. **Real danger has to be judged by people.** |
| Attacks in play | A bite takes 35 health after half a second of warning. A charge takes 45 and throws you, after a one second roar and a red strip on the floor. Standing still, three bites put you down. |
| Rescue, two simulated players | 34 of 34 |
| Left behind | The teammate still wakes up aboard, three contracts in a row. The contract paid 48 instead of 60. |
| Old shop | Every solo check still passes |
| Cost | 60 fps on Thac's PC. A thought takes 0.2 ms at most on average, with rare ones of 15 to 35 ms. |

**Decided while building:** each teammate left behind costs 20% of that contract's pay. The dinosaur is slightly faster than sprinting and resting on average, so breaking its view matters more than running. A dropped item makes a noise it comes to check. It ignores everything but fish on the floor.

**Not tested:** real phones and controllers, three or four players, sounds by ear, and the rare slow thoughts on a Roblox server. The dinosaur does not break shelves or wait round corners yet.

**Test switches on Workspace:** DevSeed repeats a shop, DevNature sets the chicken's personality, DevDinosaur sets the dinosaur's or turns it off with Off.

## Phase 1 result

Thac approved the size and finding the way on 29 December 2026. Every contract opens a new shop. Untick the Workspace attribute BigShop to get the old shop back. Set DevSeed to a number to get the same shop every time.

![A generated shop from above](../../assets/previews/BigShop_Above.jpg)

| Check | Result |
| --- | --- |
| 200 seeds | Every rule holds, every shop is different, 196 were right at the first attempt, none needed the spare shop |
| Same seed | Same shop |
| Time to make one | About 8 ms to plan (18 at worst) and 16 ms to build (29 at worst) on Thac's PC. Too short to need spreading over frames. |
| Size | 10 to 20 rooms and up to about 500 parts in 20 built shops |
| Roblox pathfinding in one real shop | A player reached all 55 tested spots. A dinosaur-sized body reached every department and no staff room. |
| Whole contract with one player | Walked to the bird in 24 seconds. A test script then caught it, took loot and voted to go deeper, which opened a different shop. |
| Old shop | Still works |

The clock is 4 to 6 minutes, by distance. The shop holds 2.5 times the old amount of loot.

## Why

Thac played the capsule run and did not enjoy it, for two reasons: **the map is too small, and the threats follow a fixed path.** The goal of this plan is one contract that is fun to play five times in a row, because it goes differently each time.

> The players choose what happens. The game decides how. The players deal with the consequences.

## What stays, what goes

| Keep | Replace | Retire when the new shop works |
| --- | --- | --- |
| Capsule, seats, lockers, cargo, votes, depth, pay, saving, rejoining | One fixed 78 × 108 stud room, with a generated shop about 360 studs across | Lanes, trolleys and the microwave on rails |
| Party of 1 to 4, one LEAVE for the crew | A bird that waits to be collected, with one that lives there | The 75 second clock |
| Contract seeds and rule tests | Three ready-made offers, with blanks the crew fills in | |

Two points in the vision are older than Thac's decisions, so the newer decision wins: **4 players, not 6**, and **the capsule, not an elevator**.

## A contract, start to finish

1. **Write it.** In the capsule, each player secretly fills in blanks: *Catch a chicken in a supermarket while hunted by a dinosaur, but gravity is low.* Solo fills all of them. With four players, one takes two and the rest take one, and the extra blank rotates. Anything missing after 20 seconds is filled at random.
2. **Reveal it.** The board prints one part at a time, about 6 seconds, with a skip vote.
3. **Search.** The doors open on a shop nobody has seen before. Follow clues: clucking, feathers, a knocked-over display.
4. **Catch.** Corner it, tempt it with food, or tire it out. The dinosaur has opinions about all three.
5. **Escape.** Carry it back while the dinosaur, the shop and your crew make that difficult.
6. **Vote** to return or go deeper, as now.

A contract lasts about 4 to 6 minutes. A run of three is 15 to 20.

## The shop

**Size:** about 360 × 360 studs. Walking straight across takes about 23 seconds, against 5 today.

**How one is built.** The server follows these steps in order, from one seed:

1. Lay a 9 × 9 grid of 40 stud squares. Put the capsule at the middle of one edge.
2. Place the big departments first, then staff rooms around the edges.
3. Connect everything, then add extra links until there are **at least two loops**, so a chase never ends in a forced dead end.
4. Build the walls, shelves and doors from ready-made room pieces.
5. Scatter props, loot, hiding places, food and vents.
6. Pick where the chicken and the dinosaur start, far apart and far from the capsule.
7. **Check it.** Every rule below must hold. If not, try again, up to 8 times. After that, use a spare shop that is known to pass.

| Check | Rule |
| --- | --- |
| Reach | Every place the chicken can be connects to the capsule on foot |
| Dinosaur | It can walk through every main department and never fits in staff rooms |
| Width | Main routes at least 14 studs, staff doors 6 |
| Two ways out | Every main department has at least two exits |
| Safe start | No threat within 120 studs of the capsule when the doors open |
| Time | The clock allows at least 2.5 times the walk there and back |

### Rooms

| Room | Size in squares | What it is for | Always there |
| --- | --- | --- | --- |
| Entrance and trolleys | 3 × 1 | Start, landmark, map board | Yes |
| Checkouts | 3 × 1 | Landmark, noisy tills | Yes |
| Aisles, 2 to 4 blocks | 2 × 2 each | Chases, gaps to peek through | Yes |
| Fruit and vegetables | 2 × 2 | Open and risky, chicken food | Yes |
| Freezer aisles | 2 × 2 | Slippery floor | |
| Bakery | 2 × 1 | Chicken favourite, low counters to hide behind | |
| Butcher and fish counter | 2 × 1 | Meat to distract the dinosaur | |
| Warehouse | 3 × 2 | Tall racks, best loot | Yes |
| Loading dock | 2 × 1 | Second way round the back | |
| Walk-in freezer | 1 × 1 | Dead end with good loot | |
| Security office | 1 × 1 | Cameras, alarm switch | |
| Electrical room | 1 × 1 | Restores power | Yes |
| Manager's office, break room, toilets | 1 × 1 | Hiding, jokes, loot | One or two |
| Staff corridors | 1 wide | Shortcuts the dinosaur cannot use | Yes |

Hanging signs and floor colours per department keep it readable. The capsule's mint light is visible from the main aisle.

## Creatures

Both run on the same small brain with different settings: **sense, remember, choose, move.** They think about 5 times a second and never know anything they have not seen or heard.

- **Sight:** a cone, blocked by shelves. Crouching behind something works. Darkness shortens it.
- **Hearing:** every noise has a loudness. Sprinting is loud, walking is quiet, crouching is silent. Doors, tills, falling stock, alarms and clucking all count.
- **Memory:** the last place something was seen or heard, fading over 20 seconds, plus rooms already searched.
- **Choice:** each option gets a score from what it knows and its personality. The best one wins, and it sticks with it for a moment so it never dithers.
- **Movement:** our own walking grid of the shop, with the creature's real size, instead of Roblox pathfinding. It gives up on places it cannot reach.

### Chicken

| It does | When |
| --- | --- |
| Wander and peck | Nothing is wrong. Prefers food and quiet rooms. |
| Watch you | You are near but slow |
| Run | You sprint at it, or anything is loud |
| Hide | It was scared and lost sight of you |
| Tire | After about 8 seconds of running. It must rest for 4. This is the solo player's way in. |
| Struggle | While carried. It clucks, which the dinosaur can hear. |

Personalities: **timid** runs early, **greedy** cannot resist food, **chaotic** is loud and turns at random, **curious** comes to look at you, **lazy** barely moves until it does.

### Dinosaur

| It does | When |
| --- | --- |
| Roam | Visits departments it has not seen lately |
| Investigate | It heard something. It goes to the sound, not to you. |
| Chase | It can see you |
| Search | It lost you. It checks the last spot and nearby hiding places for about 15 seconds. |
| Charge | You are in a straight line. **It stops and roars for 1 second first.** A miss leaves it stunned for 3. |
| Eat | Meat or a chicken distracts it |
| Give up | The search ends, or it has waited near the capsule for 10 seconds |

Personalities: **hungry** follows food, **aggressive** chases longer and breaks weak shelves, **curious** checks every noise, **territorial** guards one department, **cautious** waits round corners.

**They affect each other.** A roar scares the chicken, clucking brings the dinosaur, a dropped can distracts both. None of this is scripted per pair: both react to the same list of noises and sights.

## Events and twists

A director watches how tense things are and picks its moment. It waits at least 45 seconds between events, always warns first and never blocks the last way back.

- **First three events:** blackout (fix it in the electrical room), shutters closing on one route, collapsing shelves that open one route and close another.
- **First three twists:** low gravity, slippery floors, blackout for the whole contract, with a torch for everyone.
- **Amendments,** the idea from Thac's screenshot: sometimes, halfway through, head office changes the contract and raises the pay. "There are now two chickens. Only one is genuine. Compensation increased by 35%." The capsule moving elsewhere is left out for now, because it is also the safe room.

## Build order

> The order changed on 30 December 2026: writing the contract and its twists came first. See [next steps](#next-steps).

Each phase ends in something Thac can play or see. **Phases 1 to 3 decide whether this is fun, so nothing else starts before them.**

| Phase | Result | Done when |
| --- | --- | --- |
| 1. The shop | Walk around generated shops in plain parts | 100 seeds pass every check, the same seed gives the same shop, build time is measured |
| 2. The chicken | Find and catch it, solo and with friends | It reaches every department, reacts, tires and can be caught alone |
| 3. The dinosaur | **Playtest: is it fun?** | It investigates noise, loses hidden players and never camps the capsule |
| 4. Events and twists | The same contract feels different five times | Three events, three twists, no impossible round in 100 simulated ones |
| 5. Writing the contract | Secret blanks and the reveal | Works for 1 to 4 players, including someone leaving |
| 6. Amendments, deeper depths | Reasons to go deeper | Balance playtest |

New code sits beside the current run code, and the current shop stays playable until phase 3 passes.

| New part | Job |
| --- | --- |
| Shop layout | Pure rules: seed in, plan out. Testable without Studio. |
| Shop builder | Turns a plan into parts, spread over several frames |
| Senses, Brain, Mover | Shared by all creatures |
| Chicken, Dinosaur | Settings and choices only |
| Stimuli | The one list of noises and sights |
| Director | Events and pacing |

## Risks

| Risk | Plan |
| --- | --- |
| Big map runs badly on phones | Few parts per room, streaming on, and measure on a real phone after phase 1 |
| Creatures get stuck | Stuck check every second: replan, then step to the nearest open spot out of sight |
| Too much pathfinding | One shared queue with a limit, and reuse of paths that still work |
| Big and empty | Something worth finding in every 40 stud square, checked by the generator |
| Unfair deaths | Every attack has a warning, and a normal hit costs only health |
| Solo is too hard | Slower dinosaur, sleepier chicken and more time for one player |

## Art

The chicken and the dinosaur are modelled in Blender, in moving pieces, by `scripts/blender/creatures`. They have 3,490 and 3,498 triangles, against a limit of 3,500. Their sounds come from ElevenLabs. Models and sounds only show on Thac's PC until uploads are approved. The rest of this list comes after the playtest.

Concept images: shop overview, chicken, dinosaur. Models: dinosaur (hero, rigged), chicken (rigged), shelves in two forms, freezer, till, trolley, door and shutter. Everything is plain parts until then, and nothing is generated or uploaded without approval.

## Thac's answers

| # | Question | Answer |
| --- | --- | --- |
| 1 | Is 4 to 6 minutes per contract right? | Yes, for now |
| 2 | Should the first test always be chicken, supermarket and dinosaur? | Yes, first. Later, contracts are random with blanks the players fill in. |
| 3 | What should a hit do? | Lose health. Keep what you carry, and no knockback unless the hit deserves it, such as the dinosaur's charge. |
| 4 | Can crews revive each other? | No. A teammate who is down can be **carried back to the capsule** and recovers when the round ends. |
| 5 | What happens to a downed teammate nobody carries back? | They still recover in the capsule, but the crew loses part of the pay |
