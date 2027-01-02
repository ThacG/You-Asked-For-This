# Game rules

What is true in the game today, on one page. The numbers come from the code, and the last table names the file behind each one. Something marked **in work** is decided but not in the game yet. Everything from 2 January 2027 is built but not online: the modes besides Endless, the red pen, items and abilities, the compass, driving, rivers that carry, monsters upstairs, the habits of loot, quests and found copies, the new training, the zoo, the cruise ship, the theme park and the ten huge monsters.

## Modes

The leader picks the mode when creating a party. Everyone can see it above the pad. The crew stays in that mode after a disconnect or another shift. Levels, money, items, abilities and the index carry across modes. Endless is the usual run and the default for older tickets. The contract of the day stays a separate choice on the Endless form. Monster shift and [Story](#story) are previews in Studio only.

**Quick shift** is one contract for one to four people. Head office offers three finished contracts in different places. Vote for easy, medium or hard within 10 seconds. You may change your vote. Only votes from people still aboard count. A tie goes to the easier choice and no votes means easy. There is no writing and no vote to go deeper.

- The three slips show the job, place, monster, problems, difficulty out of 10, pay, clock and crew votes. They use the ordinary contract rules at depths 1, 2 and 3 respectively, including experience and the extra problem at depth 3.
- The small maps are one-floor outdoor layouts up to eight by eight squares of 40 studs. The finished places that qualify are Beach, Forest, Desert, Graveyard, Farm, Moon, Underwater and Volcano. The clock uses the generated route to the farthest point and back with one minute for the task and any lock. It runs for five to six minutes. Even an extension stops at six minutes from opening. Overtime is left off these slips.
- From the first seat allow up to six seconds to board, ten to vote, two to show the winning slip and three to travel. The opening target is within 30 seconds, including map building. The whole shift aims for five to eight minutes. At the end each player chooses ANOTHER SHIFT for a new ballot with those staying, or LOBBY.

### The training

One real contract of about two minutes for somebody new, alone, in the place Tutorial. It is the real run: the same capsule, form, maps, loot, monster and button. The card in the lobby and a row in the settings lead there, as often as somebody likes.

- **The form** has three blanks, and a word stands in each already. Possible are the school, the supermarket and the hospital, the zombie, and targets up to difficulty 5 that need no lesson of their own. Any other word is struck out with a joke.
- **The map** is a normal one with a fixed seed. The target lies about 62 steps from the door, up to eight pieces of loot 14 to 64 steps. There are no traps, side jobs, problems or heavy things, and supplies of the player are not used.
- **The monster** comes when the first loot is at home, when the target was touched, or after 40 seconds. Whoever is caught loses nothing and sits in the capsule three seconds later. After the third time it goes home.
- **Six hints**, each at most eight words, and each only when somebody did not do the thing by themselves. After 22 more seconds it comes again, with a marker.
- **Nobody fails.** The clock shows but gets more time before it runs out, and the target is less wary the longer somebody tries. As everywhere, LEAVE works once the target is aboard.
- **SKIP** works at any time, with two presses. Key K, View or Share on a controller, or a tap.
- The first time pays $150. Nothing else is saved: no experience, loot, index, awards or record of a run.

The rules live in `Training.luau` and `TrainingService.luau`, suite `training`. In Studio, set the Workspace attribute `DevMode` to `Training` in the place of the capsule run.

### Monster shift (Studio only, awaiting play)

Two to four players take one turn each as the monster in seeded order. In Studio set Workspace.DevMode to Monster and DevCrew to 2, 3 or 4. The same party, contract, gear, index, loot and pay services are used. Each round is a four-minute catch contract for a duck. For testing, the supermarket and beach alternate. There is no vote to go deeper.

- The hunter has ten seconds to choose one of three different monsters. In the first round the clock waits until everybody has loaded. The first is selected to start. The crew sees the three files and the choice, too. The crew gets twenty seconds from opening before the hunter can move or attack. Move with WASD, the left stick or a drag on the left. Look with the mouse, right stick or a drag on the right. Click or RT attacks. Q or LT uses the special. Both actions have touch buttons.
- Dinosaur bites and charges (12 seconds to recharge). Ghost chills and vanishes (14). Clown honks in a circle (10). Werewolf claws and howls to slow nearby runners (15). Zombie grabs and lunges (8). Zombie is the existing hunter the word list gives for chef.
- A clean attack catches one person. Cover, safe areas, gear and the usual hit protection count. Get up back aboard after 15 seconds or sooner if carried home. In a duel the first aid intern brings this down to eight seconds. Everybody down at once does not end the round.
- No catch within 30 studs of the door. After five seconds inside that line, or immediately within 12 studs of a fallen colleague, the hunter is moved away. Noise rings follow the existing hearing rules, including running, doors and dropped objects. Standing still or sneaking hides a character beyond 13 studs on the hunter's screen. Roblox still replicates these characters. A modified client can read their positions.
- The monster gets 45 points per catch and one per second the duck is off the capsule. Deliver and leave to win as crew. Each crew member earns 360 minus those seconds for a win, prorated for time present. Highest score wins MONSTER OF THE MONTH. Seeded order breaks ties. A six-second score break separates turns.
- Both sides earn the depth-one contract rate for their time playing together. Five minutes earn one full share of that contract's pay and one full contract's experience. The final receipt rounds once and includes ordinary loot. This rate needs a playtest against Quick shift.
- A disconnected hunter stops until they return. The clock continues. Returning players keep their role and scores. Absent turns move behind present players, and late practice arrivals take the next unused seat and join the end of the order. If fewer than two remain between rounds, the capsule waits a boarding interval before settling. ANOTHER SHIFT starts a fresh order and score.

The rules live in `MonsterShift.luau`, with `Run.luau` advancing the same run and `MonsterDriver.luau` driving the hunter. The screens are in `MonsterDesk.luau` and follow `assets/previews/Concept_MonsterShift_A.png`: three files to pick from, the sign with the bar that shows the line in front of the door, two round buttons, and the plaque with the points between rounds and at the end. Existing attack sounds are DinosaurSnap, GhostWail, ClownHonk, WolfClaws and ZombieGrab. A separate Chef would need its own attack and special sounds. MsPick and MsSwap start a round, MsSaved says that somebody is back up.

### Story

Story is played in chapters. They are not in this repository: they are added when the game is packed, and without them the mode does not exist. Until they are finished it is only offered in Studio.

- A chapter always has the same map and printed contract, the same monster if it has one, one goal, one rule of its own and a short film before and after, which everybody can skip.
- Chapters open one after another. The leader picks from those the leader has opened, and everybody who is there at the end has finished it, also whoever joined late. Every chapter can be played again.
- There is no clock and nobody loses anything. Whoever goes down gets up at the last checkpoint after 6 seconds. When everybody is down the chapter goes on from the last checkpoint after 3 seconds, and the monster comes back from far away.
- Progress is saved per player at every checkpoint. Whoever comes back to a running chapter stands where the crew is.
- Money and experience follow the time played, like a contract of that length and difficulty, and only for stretches that were finished. Waiting earns nothing, and a chapter that somebody has finished before pays a third. A chapter without danger may still pay more than its difficulty says.
- Each chapter gives something to wear that exists nowhere else. It changes nothing but the looks.

## A run

These steps describe Endless.

1. One to four players board a capsule. The mouse stays locked until everybody is ready.
2. The crew fills in a contract in 20 seconds: a thing, a place, a monster and a problem. Words the game does not know become the closest thing it has.
3. Head office picks a random task for the thing: catch, photograph, rescue, feed, round up, assemble, deliver, guard, wake up, replace, find the real one, throw a party or make a rainbow. The pinata of a party has to be bonked until it bursts, and then every sweet that rolled out counts, picked up by walking over it. A rainbow has two ends far apart, and both have to be lit at once: an end stays lit while somebody stands there and a little longer, for one person alone long enough to run to the other.
4. The sheet in the capsule names the place, every monster and every problem, also the ones head office adds. Right outside, every place has a map of itself with its rooms, its safe houses and what lies on the other floors. One minute before the end each place gives its own sign, only the supermarket has its closing announcement.
5. Finish the task and be back in the capsule before the doors shut. Signs lead there on foot, and a [compass](#finding-the-way) from the shop shows which way it is.
6. Vote: end the run and get paid, or go deeper. Then choose within 30 seconds: another run or the lobby.

Whoever is down watches the others. The bar at the bottom shows whose eyes they follow, and its arrows (or A and D, or the shoulder buttons) switch to somebody else. When the one they watch goes down too, it moves on by itself. Carried home, they get their own view back.

## The red pen

One red pen lies in every contract, as far from the capsule as things can lie. It glints red from a distance and takes one of the four slots. It can be handed on, dropped and stolen like any item. It stays in the contract when the capsule leaves.

- Press the button of the pen and the contract unfolds in your hand. Nothing stops around you. Pick a line, cross it out and write a word within 20 seconds. The pen writes once and is then gone.
- It is not used up when the time runs out, when the word is refused, when the line cannot be changed or when somebody else was faster. Words are filtered and matched as on the contract form.
- **Monster:** the old one is gone at once and lets go of everybody, gives back what it holds and takes its curses with it. The new one comes 10 seconds later, at least 60 studs from everybody. When nowhere is that far it waits up to 8 more seconds and then takes the farthest place. Monsters that head office added or a surprise brought stay.
- **Problem:** the old one stops at once, the new one starts 5 seconds later. Problems that head office added go on.
- **Target:** it turns into the new thing where it stands. Not while somebody carries it, once it is aboard or while it is locked away.
- **Place:** cannot be changed. Head office answers "WE ALREADY PAID THE RENT."
- The pay follows the difficulty of the new word, up and down. More is only paid once the new word is really there, so leaving before it arrives pays for the old one. What was found before keeps its value.
- Everybody sees and hears it: the contract with the red line, the new word and who wrote it. Nobody is asked before.
- Not in the last 60 seconds and not once the capsule is leaving. There is no pen in the contract of the day. There is none in a quick shift either, because those contracts are checked beforehand, have no writing and run on a hard limit of 6 minutes.
- A giant that cannot fit into a building with several floors comes in its usual size. One that only exists as a giant is refused there, and the pen stays full.

## Tools of the task

A tool for the task stands on the rack in the capsule: a net for catching, an instant camera for photographs, a whistle for rescues, a lunchbox, a basket, a wrench, a cosy that quiets a parcel, an air horn, a winding key, a detector, a party stick or a prism. A crew of three or four mostly gets two. [The list](plans/OBJECTIVES.md#tools) says what each one does.

- One each. It takes up one of your four pockets: it is in your hand while that pocket is in use, and hangs from your belt otherwise. With full pockets you cannot borrow one.
- G puts it down. Lost ones are on the rack again after 20 seconds, and so are the cardboard copy and the parcels, which wait in the capsule too.
- Only a photograph needs its tool. Everything else also works with bare hands.
- They are borrowed: never sold, never a find, never taken home, gone with the contract.
- The best photograph of a contract hangs in the capsule.

## Side jobs, trouble and locks

Head office adds something to every contract, and more of it the harder the contract is. It is rolled from the seed. Half a point of difficulty is added for every depth after the first. Nothing of it is needed to finish a contract, except opening a lock.

| Contract | Side jobs | Troubles | Target locked away | Cabinets with a tool |
| --- | --- | --- | --- | --- |
| EASY, under 3.5 | none or 1 (80%) | none or 1 (50%) | never | 1 |
| FAIR, under 6.5 | 1, a second one 50% | up to 2 (80%, then 30%) | 25% | 2 |
| HARD, under 8.5 | 2, a third one 50% | 1 to 3 (70%, then 30%) | 40% | 2 |
| BRUTAL | 3 | 2 to 4 (70%, then 40%) | 50% | 3 |

- **Side jobs:** photograph the angry monster, lead the lost intern home, fix machines, crack the safe, walk a glass parcel to its desk, find company ducks, plant the flag, nobody goes down, all aboard with a minute left, feed the monster. They stand on the small print on the right wall of the capsule and on the screen. Only what fits the place, the monster and the crew comes up, and never what the task asks for anyway.
- **Pay:** a side job is worth 10 to 13% of the contract's pay. Doing all of them brings another 10%, if there were at least two. A contract that fails pays none.
- **Troubles** strike one after the other: hunters are 7% faster and see 15% further, a third of the lamps fails, a shutter closes one doorway, one more monster that fits in comes along (from FAIR), the target gets a beeper that hunters hear every 4 seconds (from HARD). Time, noise, a treasure and an open crate bring them closer, catching the target or the last 25 seconds bring all that are left. A shutter never cuts anything off, never comes down on anybody, and its emergency exit opens after holding it for 3 seconds.
- **Locks** only come when the target has to be caught, and not for what moves in a way of its own, such as the football, the train or the toy car. Keycards, generators, a code, a scale or bait: 1 to 3 pieces, by the size of the crew. The crate shows red, then yellow, then mint. The contract gets at least 18 seconds more, and never less than 1.5 times what one person needs.
- **Tools against trouble** lie in yellow cabinets and in the machine in the capsule, which sells them for 3 to 5 of the crew's pay until the doors open. They take a pocket and are gone after the contract: evidence camera, paper jam, staple trap, motivator, party crackers, squeaky duck. The spare tool from the shop is used up when the doors open and a pocket is free.
- **Nerve:** traps, falling things and tools wear a monster down. At zero it lies flat for 14 seconds and leaves its trophy, worth 55 to 75 times the depth's reward. The second time it is 40% of that, then nothing. One thing counts double for each monster, and about one it only laughs.
- Loot keeps its price and its rules. Trophies go home and are sold like everything else, and have a page in the index.
- The first old shop, a contract that only the Extras know and a map that needed four tries to build have none of this.

## Getting a crew together

Every pad in the lobby has invisible walls. Whoever touches them from outside joins and is put inside, whoever is not let in stays outside. Walking or jumping out does not work: only LEAVE lets somebody go. The host picks how many are going with − and +, and who may join with three keys: anyone, friends or invite only.

The money board shows what everybody owns right now, so spending moves you down. Best find is the most expensive single thing that came home, mutations included, and it shows what it was. It belongs to whoever picked it up first, no matter who carried it, or whether it lay in the crew cargo or in somebody's locker. Tools and trophies are no finds.

What somebody brought home stays in their stash until they sell it, without a limit. A thing can be locked or put on a stand in their office, and then it cannot be sold.

**Offices** (built, not online yet): a hall with sixteen offices behind the workshop door in the drawer of the desk. Everybody in the lobby has one from the moment they arrive until they leave, and gets the same one back when they return to that server and it is still free. It shows their finds with name and price on 6 stands for an intern, up to 24 for the boss. The door in the drawer and MY OFFICE in MY STUFF lead to one's own, VISIT in somebody's staff file to theirs. Nobody can go while they are in a crew, at a capsule or on a chair. Every visitor can like each office once a day, never their own, and the plate over the door counts the likes for good. Wallpaper, floor, desk and lamp come from the shop for game money. None of it helps on a run.

## Getting better

Nothing in here can be bought. The numbers are in [progression](plans/PROGRESSION.md).

- **Experience** comes from contracts, more for harder and deeper ones. A failed one still brings a third. Side jobs, new entries of the index and the contract of the day bring some, too. Nothing else does: the time clock and the tutorial pay money and things, never experience.
- **100 levels**, from Intern to The Boss, and golden stars after that. Every level pays money. Some bring supplies, titles, lamps, decorations and more stands for the office. Rewards come by themselves.
- **Index:** items, mutations, monsters, objectives, problems, clashes, secrets, and the items and abilities with a key. The card of such an item or ability opens when somebody buys or first uses it, and counts every use. An entry stays hidden until they brought it home, met it or did it, and then it pays once. The page MAPS has one card for every place. It stays "???" until they worked there, or own something from there. Then it shows the name, how often they worked there and how much they found, and opens the items of that place. A thing counts for whoever has it in their hands or locker at the end, out of the cargo for whoever picked it up first.
- **Strange pairs:** certain two words on one contract change each other. Head office circles them in red and stamps "HEAD OFFICE ADVISED AGAINST THIS." The page STRANGE PAIRS has 12 dark cards. A found pair shows itself there and gives experience like any new entry. Nothing tells which ones exist. It does not matter who wrote the words, the red pen included. At most one a contract, none in the contract of the day or in quick shifts.
- **Full pages help:** each one makes everything sell for 2% more, up to 30%. A full page of a place makes better finds there likelier. Collecting mutations makes mutations likelier. Of a crew, the best bonus counts for everybody.
- **Crew awards:** after a run everybody gets one or more friendly titles for what they did.

**Time clock:** one stamp a day for coming to the lobby, and every seventh one brings something special. A missed day costs nothing. On top there are eight parcels for the time played that day, after 5 minutes to 2 hours, in the lobby and on runs. Time only counts while somebody does something. Parcels nobody opened are handed over on the next day they play. A day begins at midnight UTC.

**Contract of the day:** the same for everybody in the world, new at midnight UTC. One contract on the first level, then the capsule goes home. As many tries as they like, and the best one counts for the board. The first one that is played to its end gives a reward, done or missed. Coming back day after day makes the reward grow for seven days, and a missed day costs only one step.

## Going deeper

There is no last level.

| Level | Pay | Time | Lamps that work | Problems added by head office | Extra monsters |
| --- | --- | --- | --- | --- | --- |
| 1 | × 1 | 100% | 100% | 0 | 0 |
| 2 | × 1.5 | 95% | 80% | 0 | 0 |
| 3 | × 2 | 90% | 60% | 1 | 0 |
| 4 | × 2.6 | 90% | 50% | 1 | 1 |
| 5 | × 3.2 | 88% | 40% | 2 | 1 |
| Every one after | + 0.6 | down to 80% | down to 10% | up to 4 | up to 3 |

Monsters also get faster, and hits get harder, up to twice as hard.

**Failing** costs what this contract brought. What was aboard when its doors opened stays with its owners, what the crew had earned is shared out, and everybody gets at least 10, or more from deeper levels.

**The excuse** (built, not online yet): once in a run a failed contract does not end it at once. The boss wants to know why, and the crew fills in WE FAILED BECAUSE OF ___ AND ___, up to three words in each blank, in 20 seconds. Two of them write one half each without seeing the other, somebody alone writes both and has 30 seconds, and when a writer leaves, their half goes to somebody else. Then his stamps fall, and four of five are enough:

| Sticky note (ability) | 34, 42, 54 | $6,500, 13,000, 26,000 | every 24, 22, 20 s, sticking and taking back are free | Two, three or three notes that stick where you look, up to 16 studs away: walls, floors, loot, monsters, colleagues, vehicles. They go along with what they stick to. Look at one from afar and press, also through walls and up to 120 studs away, and after 0.4 s you stand beside it. Close up you take it back. Not with something in your arms and not where there is no room. |
| Stamp | When |
| --- | --- |
| Both blanks | There is something in both, and not the same twice |
| It fits | Something in it has to do with this contract: its thing, place, monster, problem or task, or what really happened |
| It is new | Nobody aboard had it among their last 20. Small words and the order do not make it new |
| Funny, very funny | An AI gives 0, 1 or 2 points and knows nothing else. No answer within 3 seconds counts as 1. The same excuse always gets the same points. Orders to the AI get 0 |

Accepted, the crew votes as after any contract and keeps what is aboard. Only the pay of that contract is gone. Refused, the run ends as described above. There is no form for the contract of the day. What was typed goes through Roblox's text filter first and never into the word lists.

**After a run**, passed or failed, everybody chooses: another run on the spot with whoever wants to go on, or the lobby. Each run is saved and paid before the next one begins. Whoever says nothing for 30 seconds goes to the lobby.

**Leaving:** whoever drops out may come back as long as somebody of the crew is still in the run. When the last one leaves, the run is over at once. It counts as failed, there is no way back and no second try.

**The review** (built, not online yet): once a contract is won, whatever was brought home rates the crew with one to five stars. No AI, the server counts what really happened to it.

| | Stars |
| --- | --- |
| Begins with | 3 |
| Brought home without being dropped once | +1 |
| Its own wish fulfilled | +1 |
| Dropped or thrown three times or more | -1 |
| Hit by a monster, a trap or a colleague while carried | -1 |

- Put down gently, standing still, is not dropped. What wriggles free or hurts somebody by itself is its own fault. The potato likes being thrown.
- **Every target has one wish,** and no two have the same: the cat wants somebody to sneak with it, the ice cream no jumping, the piano no needless stairs. Nobody says so before, but it grumbles or cheers on the way, three times at most. Once a wish is found out, its card in the index tells it for good.
- **The tip** is 0, 0, 5, 10 or 20% of the pay for one to five stars. There is never a fine.
- With nothing to carry, the customer writes the review, by time left, damage and noise. An escort rates like something that is carried.
- It stands over the vote, the tip on the receipt, and the last one on the end screen. The profile shows the average.

## Floors and time

A map can have more than one floor, upwards or downwards. How many is decided for every new place by what makes sense for the real one.

| Place | Floors | What they are |
| --- | ---: | --- |
| Hospital, prison, hotel | 3 | Ground floor and two whole floors of rooms above it |
| Castle | 3 | The keep: hall, chamber, roof |
| Mansion, school, museum | 2 | Ground floor and one whole floor of rooms above it |
| Station | 2 | The deck and a lower deck |
| Airport | 2 | The terminal and a floor with the control room and the cafe. About 1 in 70 has no upper floor |
| Cavern | 2 | The cave and a lower mine, down a ramp |
| City | 2 | The houses you can walk into have an upstairs |
| Supermarket | 2 | A staff floor above the store rooms |
| Jungle | 2 | The ground, and platforms in the trees with bridges between them |
| Swimming pool | 2 | The halls with the water, and a floor above them where the slides begin |
| Cruise ship | 3 | The hold and the engine room below, the cabins and the ballroom in the middle, the open sun deck on top |
| Backrooms, forest, beach, circus, desert, graveyard, farm, arctic, Candyland, volcano, underwater, moon, zoo, theme park | 1 | Endless on one level, or open land |

- The halls of the prison, station, school, hospital, mansion and hotel also have a gallery you can climb to.
- Wide staircases join the floors. The signs say UPSTAIRS and DOWNSTAIRS. Monsters use them too, except the ones that stay outside.
- Monsters of a person's size or a little more also use the doors, stairs and roofs of single buildings: the keep, the houses of the city, the loft, towers and huts. Two at most come up at once, slower than on the flat, and you hear every step. After a catch they leave.
- **A safe house is only safe from what is too big for its door.** Since monsters use doors and stairs, those of a person's size walk into most of them, and somewhat larger ones into a few. The dinosaur and everything big stay outside. Places that say nothing that hunts gets in, such as the guest rooms of the hotel, keep that.
- Monsters that are too big for the door or the stairs wait a few steps away from it, or walk round the building. After 8 to 15 seconds they lose interest, and come back later. Nobody is bitten through a floor.
- Loot, traps, special finds and jobs lie on every floor. What you have to fetch is on another floor in about one of three contracts for each extra floor.
- When a giant or another very strong monster is written, the place has only its ground floor, because giants knock holes in roofs.
- The clock starts with the way to the farthest corner and back, with slack: 240 to 360 seconds. Every extra floor adds 12%.
- Depth takes some of it away again, see the table above.

## Difficulty and pay

Every word has a difficulty from 1 to 10, and together they set what the contract pays. Nothing new goes into the game without its number.

| | Place | Monster | Problem | Objective | Thing |
| --- | --- | --- | --- | --- | --- |
| **1** | – | loafer | giant heads, birthday | – | cake, coffee |
| **2** | beach | goose, gnome, santa, new colleague | gold, bubbles, low gravity | – | capybara, dog, pig, umbrella, teddy |
| **3** | supermarket, school, candyland | zombie, slime, teacher, gingerbread, rat, grandma | speed, hiccups, sneeze, sticky, quiz | photo, feed, pinata | chicken, cow, banana, pumpkin, fish, donut, star, magnet |
| **4** | forest, museum, circus, farm, hospital, zoo | skeleton, mummy, pirate, scarecrow, frog, baby | slippery, overtime, wind, swap, dance, friendship, tiny, snow, meeting | catch, deliver, wake | cat, duck, balloon, penguin, burger, ice cream, taco, unicorn, crown, turtle, robot dog |
| **5** | hotel, desert, city, castle, prison, station, airport, swimming pool, theme park | dinosaur, ghost, clown, spider, robot, bear, bees, brainrot, snowman, tiger, troll, giant crab, bat | echoes, fog, sleepy, tag, flood, traffic light, loudspeaker | collect, guard, find, rainbow | rabbit, monkey, pizza, phone, toilet, train, potato, toy car, lucky block, money, homework, trophy, treasure map |
| **6** | mansion, graveyard, backrooms, jungle, cruise ship | shark, vampire, alien, witch, gorilla, snake, doppelganger, octopus, crocodile, elephant, nutcracker | freeze, earthquake, lag, backwards | escort, swap | cheese, diamond, football |
| **7** | cavern, arctic, moon | statue, werewolf, wizard, yeti, tornado | blackout, rage, meteors | assemble | sock, piano, nest egg |
| **8** | underwater | ninja, dragon, devil, haunted house, stone colossus, hungry plant, sky jellyfish, giant centipede, sky whale | double, invisible | – | – |
| **9** | volcano | sandworm, cyclops, hydra, walking volcano | lava | – | – |
| **10** | – | kaiju | – | – | – |

- 1 to 3 is easy, 4 to 6 fair, 7 to 8 hard, 9 to 10 brutal. The printed contract shows it behind every word and for the whole contract.
- The contract has the average of its five words. The monster counts a little more, the thing half as much. A small monster is one point easier, a big one 1 harder, a huge one 2 and a giant 3.
- An average contract (4.5) pays the usual. Every 2 points more double it: the easiest pays × 0.6, the hardest about × 4.
- The depth multiplies that again, and each problem or monster that head office adds pays a little extra.
- What you find and sell is not touched by it. The dice write contracts of every difficulty.

## Places and problems that clash

A place never vetoes a problem. Two problems can still rule each other out. The extra line on the paper describes the combination. Add the change below to that problem's difficulty, within 1 to 10, before working out pay. Head office's extra problems use the same adjustment. Everyone still on the crew at closing records each clash in CLASHES, even on a missed contract. Unseen entries read ??? and places still held back follow the other Index pages.

| Problem | Place | Change | What the crew gets |
| --- | --- | --- | --- |
| Flood | Volcano | +1 | Knee-deep water on each surviving terrace runs over the rim. Only wet steps splash, carry 1.3 times as far and slow to 82%. A hiss gives one second before steam hides both sides without hurting anyone. At most four clouds, 9 to 12 studs across. Every 12 seconds one piece per remaining stream hardens for 8 seconds. It cracks for the last two. |
| Flood | Moon | -1 | Six to eight floating balls of radius 4 to 7, clear of the first 34 studs. People and monsters move at 55% inside and loose loot follows. Wet boots drip and carry steps 1.3 times as far for six more seconds, even outside. Air stays the same. |
| Flood | Underwater | +1 | One current replaces the ordinary lanes at 30% of walking speed. A warning two seconds before each turn, every 20 seconds. Solid cover upstream shelters you. Loose loot drifts. |
| Flood | Desert | -2 | Ten to fourteen mud holes with flowers, radius 5 to 8, at least 30 studs from the door. Room to walk round each. People and monsters move at 60% inside. |
| Snow | Volcano | -1 | Grey ash makes paths and balls like snow. Streams, glowing terraces and lost terraces stay bare. |
| Snow | Desert, Beach | -2 | Only the capsule side and cells with cover within 12 studs towards the sun hold snow. The survey stays fixed for the contract. |
| The floor is lava | Underwater, Pool, Cruise | -2 | Four hot seconds instead of eleven, then three seconds of safe black stone. Bubbles in water, a hiss on the ship. |
| The floor is lava | Arctic | +1 | Each spent puddle leaves cold water. Half speed and the lake's wet chill. The oldest hole freezes over when a thirteenth opens. |
| Wind | Moon, Underwater, Backrooms, Supermarket, Hospital, School, Prison, Mansion, Hotel, Museum, Station, Airport, Pool | 0 | The paper explains the local source of the gusts. The same cover works. |
| Fog | Moon, Underwater | 0 | Lunar dust or plankton cut sight on both sides. |
| Meteors | Underwater | 0 | The office calls them sinking rocks. The impact circles still count. |
| Meteors | Moon | +1 | The extra strikes can fall during the Moon's own showers. |

## Traps and hard things

The number of a word is true in play: hard places are hard to move around in, hard things make their job hard. Easy ones stay easy.

**Company "attention tests"** lie around in hard places. Head office left them there. Every one can be seen and avoided, gives a warning, and none closes the only way. They never lie near the capsule, a door, a ladder or a find, nor on stairs or water, and nothing but a puddle lies near a task spot. A new contract clears them all.

| Trap | From | What it does | How to get past |
| --- | --- | --- | --- |
| Puddle (mud, slush, jam, tar, ectoplasm, after the place) | 4 | walking through it is slow (pace 0.55) | walk around or jump over |
| Giant binder clip | 5 | holds 1.5 s, 0.3 s more for each point over 5. A colleague opens it at once | sneak over it |
| Reception bell | 6 | rings, and hunters hear it, the further the harder the place | sneak over it |
| Giant hand dryer | 7 | hums and glows 1 s, blows 0.8 s (throws and hurts 5), rests 2.5 s | cross while it rests |
| Parcel delivery | 8 | a ringed shadow grows for 1.3 s, then the parcel lands: stunned 1.2 s, 12 damage. Every 14 s per person, every 10 s from 9 | step aside |

On the way from the capsule to a far task spot a crew meets about this many, whatever the depth:

| Place | 1 to 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Traps met | 0 | 1 | 2 | 3 | 5 | 7 | 9 | 11 |

Small or narrow maps have room for fewer. Monsters with a body get caught by clips too, once each, and what is strong enough smashes traps.

**The thing that was written** changes its own job:

| Difficulty of the thing | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| How fast, how far it sees, how long it keeps running | × 0.85 | × 0.9 | × 0.95 | 1 | 1 | × 1.09 | × 1.18 | × 1.24 | × 1.3 | × 1.35 |
| Speed of whoever carries it | 1 | 1 | 1 | 1 | 1 | 0.95 | 0.9 | 0.87 | 0.83 | 0.8 |
| Slips out of the same arms after | – | – | – | – | – | 18 s | 13 s | 13 s | 13 s | 13 s |
| More to collect, find, feed or guard | – | – | – | – | – | 1 more | 1 more | 2 more | 2 more | 2 more |

- Before it slips out it wriggles for 2 s. Stand still, hand it over or put it down, or it jumps. Things with a trick that already does this (fish, potato, pizza, football and the like) do not do it twice.
- Counting tasks stop at what the task can have. Guarding takes 10 s longer for each one more instead.
- From 6 the task spots lie further out, with traps around them where the place has traps. For 1 and 2 they lie close.

## Monsters and breaking things

- Every attack is announced. Attacks cost health, nothing takes all of it at once.
- Nothing dangerous comes near the capsule, and nobody is moved away from it.
- **Whatever hunts and trips falls over.** It lies there with stars above its head, 2.4 seconds unless the thing it tripped over says otherwise, and then gets up. Meanwhile it hunts nobody, lets go of whoever it held, and has lost some nerve. Long animals fall on their side. Anything taller than 17 studs only staggers, but stops just as long. What crawls on walls or lives under the floor does not trip.
- Everything on a map can break: props, walls, roofs, pillars, rocks, houses. Only the ground, the edge of the map, 26 studs around the capsule, the pyramid and the puzzles in the tomb stay. The strength needed grows from light things over furniture, inner walls and trees to roofs, houses and outer walls.
- Some places have a special find, each with its own chance: a treasure chest under the sand (1%), a picnic that heals, a secret way back to the capsule, a crystal ball that shows everything, a quiet room that makes hunters see less. The pyramid is always in the desert. The full list is in docs/plans/FINDS.md.
- The brainrot (also typed as meme) is half croissant and half trainer. While it hunts it sings, and whoever hears it within 34 studs can only walk on the beat. On every beat it stomps on the spot where you are standing, so keep moving. It stops singing to catch its breath after each chorus.
- The doppelganger (also typed as skinwalker or impostor) wears the avatar of somebody in the crew. It strolls along behind you, comes a little closer all the time and only attacks when you are within about 10 studs. That takes it about twenty seconds at depth 1 and less the deeper you are, so notice it in time and walk away. It has no name above its head and copies a jump half a second late. Whoever it hits has no face for 8 seconds.
- The goose (also typed as swan or thief) nips you and takes what you hold in your hand. Pockets are safe, and so are bought things and the weights of a lock. It runs off honking, and every monster hears that. Corner it within 6 studs and it lets go, otherwise it is bored after 24 seconds and drops the thing where it stands.
- The teacher (also typed as principal, mom, grandma or lunch lady) only minds whoever runs or makes a racket where it can see or hear them. Walk or sneak and nothing happens. Whoever it catches is not hurt: they sit in a chalk circle far from the capsule until a colleague signs them out, or for 25 seconds, 12 if nobody can come. In the last 20 seconds before closing nobody is kept any more.
- The scarecrow (also typed as crows or raven) only moves while its crows are in the air. Running close, breaking or dropping things and the tractor send them up for 7 seconds, then it stops wherever it is, also in the middle of a chase.
- The snowman (also typed as frosty or snowperson) rolls after you and grows while it does, up to 1.7 times. Bigger snow hits a bigger spot and rolls a little faster. Look at it and it stands there as a harmless snowman. It brings three warm lamps: under one of them, or by a campfire, it melts into a puddle for 14 seconds, looked at or not, and comes back small.
- Friendship (also typed as love or friends) is a problem: a ribbon ties the crew two and two, and whoever is further than 20 studs from their partner is pulled back, a little weaker than their own legs. The pairs stay the same for the whole round: whoever loses their partner walks alone. If a tiger or a teacher takes one of them further than 60 studs away, the ribbon lets go until they are close again. Somebody left over, or playing alone, is tied to the thing they carry: after putting it down the ribbon holds them near that spot for 10 seconds. Nobody is pulled out of the capsule.
- Tag makes one of the crew "it", with a sign over the head. Monsters notice that one from further away and like them best. Coming close to a friend passes it on, and it cannot go on again for 3 seconds. Alone, it comes and goes: 12 seconds with it, 18 without.
- The big capybara (also typed as capybara, sloth or lazy) does nothing at all. It lies down on the way to where somebody has to go: the thing, a marker of the task, or home. It is solid and low, so hop over it or go round. Food that is put down gets it up and keeps it where the food was. Other monsters that come close to it calm down.
- The tiger (also typed as lion, cat, big cat or cat monster) plays with whoever it catches. It carries them off in its mouth, puts them down after a few seconds, gives a head start and comes again. After three catches it is bored and leaves. Something shiny, which is any loot somebody drops near it, is better than people: it lets go and plays with that. Nobody is carried closer to the capsule than where they were caught.
- **City:** an open town on a rainy evening with streets, a square and a clock tower. Pavements and the island of the tower are safe, the road is not. Cars honk, the lights on their side turn red, and they never brake: 35 health, and monsters are stunned for 4 seconds. A red call box orders a taxi down its street, then all boxes of that street rest for 12 seconds. The diner and the launderette are safe houses. Only the biggest monsters break houses and the tower. The tower clock shows the time left, and both hands at twelve mean closing.
- **Cavern:** the ceiling listens. Running, breaking things, loud landings and big monsters fill a meter, sneaking and walking do not, unless somebody carries the treasure that rumbles. When it is full, dust and red rings show where stones come down 1.8 seconds later. A stone costs 22 health, stuns monsters too, and stays as rubble.
- **Graveyard:** six stones trade once each. Lay down one thing that fits in a hand, and 3 seconds later something else lies there: half the time one rarity better, otherwise just as good, never worth less. Its mutations stay on it. The price is the bell, which every monster hears.
- **Museum:** laser gates hang in the doorways. The tall ones blink on and off, the low ones stay on and can be jumped. Touching one costs 8 health and every monster hears the alarm. A yellow fuse box on the wall switches all of them off for 16 seconds, then it rests for 34. In the great hall a lever at the wall lets go of the whale's rope: whoever stands under it loses 30 health, and monsters stay down for 7 seconds. The glass roof breaks like any other.
- **Hotel:** a high lobby with a brass lift, stairs to a gallery, corridors, six locked guest rooms, a linen room and a luggage room. The two rooms have one narrow door, so nothing that hunts gets in. The lift has four doors, one in the lobby and three far apart in the corridors, always lit mint. Whoever is inside goes along, and it never goes where they pressed. The dial shows where it goes once the gate is shut. A ride takes 5 seconds, 8 with the target or heavy loot aboard, its bell is heard 60 studs away, then it rests for 10. Pressing outside calls it. A monster with its nose in the gate rides along and is dizzy for 3 seconds, big ones do not fit. The lift does not break. Three keys hang on the wall behind the reception and three lie around. Each has a picture (bird, fish, moon, star, tree, crown), opens the door with the same picture once and stays in it. Whoever leaves or is put down leaves their keys behind. Every guest room holds one good thing, epic or better one time in three. One room is occupied: knocking takes 1 second, silence means empty, a cough means somebody. Opening the occupied one gets a pillow in the face, you lie there for 2 seconds and the guest shouts as far as 130 studs. A minibar heals 30 once and its price comes out of the crew's pay for this contract, more on deeper levels. Its button says so before you press it. The chandelier in the lobby falls when something big breaks a wall of the lobby or somebody cuts its rope on the gallery: whoever stands under it loses 30 health, and monsters stay down for 14 seconds. Rare: in 12 of 100 hotels one ride ends on floor 13, which has no button, with a case to open. The lift comes back after 25 seconds and takes everybody along. In 8 of 100 there is a good piano: whoever sits and plays keeps every monster within 60 studs swaying for up to 15 seconds, once.
- **Rivers:** water that runs carries what is in it, and water that stands does not. The stream of the forest, the gorge of the jungle and the chocolate river of Candyland run all the time, the currents under water and the canals of the pool have their own rules. People are pushed and can always walk against it, except in the chocolate. Loot and whatever somebody put down float to one place at the end and lie on dry ground there, so nothing is lost. Small monsters and the loose target go on with what they do and are pushed on top of it. Big ones, ghosts, the crocodile, the frog and the octopus are not.
- **Forest:** its stream runs right across the land from the waterfall, 10 studs wide. It pushes people at up to 5 studs a second in the middle and hardly at the banks. What floats goes 6 studs a second, underneath the trunk and the bridges, and comes ashore on the capsule's side 16 studs before the edge of the land. Somebody who is down floats there, too.
- **Castle:** open land at dusk behind a ring wall. The bridge over the moat and the gate are the short way in, a hole somewhere in the front wall is the long one, through the water, which slows you down. A moat is still water and carries nothing. The gate stays open for 45 to 75 seconds, creaks for 3 and comes down by itself. If a monster stands under it, the gate lands on its head: the monster is stunned for about 2 seconds and the gate stays up. A lever on each side of the wall opens it or drops it on purpose. Six to eight catapults throw what you carry home to the capsule, one thing each time. It lands loudly, and monsters come to look. The chapel and the kitchen are safe houses, and the hall of the keep has two ways out. The biggest monsters break the wall, and then the gate is gone for good.
- **Airport**: a terminal round a high baggage hall with a carousel. Belts run from far rooms through curtains in the walls to the carousel, and a sixth runs from there to the check-in desks by the capsule. They move at 14 studs a second and carry whatever stands or lies on them: people, loot, the target, colleagues who are down and hunters. Nothing on a belt hurts anybody, and nothing has to go by belt, because every room can be reached on foot. One in three things that pass the sixth belt goes along with it, the rest goes round again. A monster too wide for a curtain does not get through, and a very big one steps over the belts. Something heavy in a curtain stops that belt for 6 seconds. The lever in the control room rings for 2 seconds, then all belts run the other way for 30, then it rests for 20. Without an upper floor the lever is on the tower in the baggage hall. Four gates have a picture each: plane, cloud, sun, umbrella. The board shows one of them, and that one is open for 60 seconds. From inside a gate always opens. Behind it lies something rare, and epic in one of four. Metal arches ring when somebody has more than one thing in hand and pockets, and hunters hear it 130 studs away. They ring for a hunter too, which only warns the crew, and a big one knocks the arch over. Two more stand in every security room, where the way round them is free. Two finds: a ringing suitcase on the carousel (hold for 2 seconds), and a late pilot asleep in a lounge, who points at the best thing still lying about for 20 seconds if you put food or something that shines beside him. Belts and the control desk do not break
- **Arctic:** open land at night under northern lights, with a frozen lake in the middle and the research station behind it. Everybody has warmth: in the open it lasts 70 seconds, twice as fast when wet. Two people closer than 8 studs lose nothing, and somebody alone loses half as fast while running. A lit fire basket within 12 studs, the village campfire, the two big igloos, the workshop, the room under the station and the capsule fill it up in 6 seconds. At nothing you are a block of ice for 10 seconds, or until a colleague holds E for 1.5: it costs 15 health, never the last 15, and you come out with 45 warmth. Monsters take no interest in ice. Ten fire baskets stand along the paths, half of them burning; lighting one takes a second and it burns for a minute, and a gust blows one out. The ice carries whoever walks or sneaks. Running makes a white web, and 1.2 seconds later there is a hole: whoever falls in climbs out at the edge, wet, with 25 warmth, and loses nothing. Heavy monsters break it with every step, small ones when they charge, and they lie in the water for 6 seconds. Holes freeze over after 45 seconds. The workshop pours one hot chocolate per person and contract: 40 seconds without cold. The horn of the snowcat wakes everything and keeps you warm for as long as it is held. Rarely there is a mammoth in ice (a fire beside it thaws it in 25 seconds) or the end of the northern lights (stand in it and stay warm).
- **Candyland**: open land at golden hour with the gingerbread factory at the far end. A chocolate river, 12 studs wide, runs from the factory in bends to the landing beside the capsule at 9 studs a second. Loot, people, monsters and the thing to catch, as long as nobody has caught it yet, swim down to the landing when they fall in, underneath the bridges. People can swim, at half speed, but drop anything heavy; who climbs out is 20% slower for 5 seconds. Two wafer bridges cross it: each breaks under a third person or a big monster and grows back after 40 seconds. Jelly throws whoever touches it 24 studs high and on the way they were going; no fall here costs health. Loot and small monsters bounce too, big monsters squash a jelly flat for 10 seconds. Caramel holds: a third of the speed and no jumping, a colleague pulls you out by holding E for 1 second, monsters stick for 3 seconds. A gumball machine gives each person one sweet a minute: 8 seconds of sprinting without tiring, then 4 seconds of only walking, and running is heard twice as far. Two gingerbread houses with one door each are safe. Rarely there is a layer cake (eight candles to blow out within 12 seconds, then a treasure) or a lemonade spring that lifts whoever steps in 30 studs and lets them glide where they look.
- **Volcano:** open land at dusk inside an old crater: four terraces, each 7 studs lower, the capsule on the highest, a lake of lava behind the lowest. The lava climbs with the clock of the contract and takes the lowest terrace at 35% of the time, the next at 60% and the third at 85%. The top stays dry. The ground glows and the mine's horn blows 10 seconds before. Most loot lies low and is worth more the lower it lies (up to 1.6 times); what the lava reaches sinks, except what a task needs. Lava costs 14 health a second for as long as somebody stands in it, double where it is over 3 studs deep, and they wade at 60% of their pace. Nobody is moved out of it. Somebody who is down floats on a black slab to the shore. The target walks uphill ahead of the lava. A monster it catches is black stone for 8 seconds, big ones wade through. Three pumps on the middle terraces: hold 4 seconds, the climb stops for 25, each once and loud. Two streams run to the lake with a rope bridge each; a cooling barrel makes a crust that holds 30 seconds. Steam vents blow every 12 seconds and lift people and monsters one terrace. The mine lift takes two people, or one person and one heavy thing, from the bottom to the top in 6 seconds, until the lava has its foot. Safe houses: two research huts. Rarely there is a ticklish stone head (hold 2 seconds, it sneezes everything loose in front one terrace up and leaves a treasure) or a warm stone egg in a nest on the lowest terrace (worth a mythic item, monsters see its carrier 1.6 times as far).
- **Underwater:** open land on the floor of the sea: pale sand, a sunken ship in two halves, kelp, coral, clams, a temple, a diver camp, vents, whale bones, an office and two glass domes as safe houses. Everybody has 60 seconds of air, drawn as six bubbles. Eight diving bells (within 7 studs), the domes and the capsule fill it in 4 seconds; a vent's column, every 15 seconds, gives 15 seconds; a friend within 8 studs gives 5 a second to whoever has less. Low air (15 seconds) blinks, sounds and says so. At nothing a sea turtle takes them to the nearest bell in 3 seconds and sets them down with 30 seconds; what they held stays behind, and it costs no health. A bell never breaks. Walking is a fifth slower, a jump goes twice as high and comes down at 12 studs a second. Two currents 14 wide push 12 studs a second and turn every 40 seconds, 5 seconds after a warning. They push small monsters and the loose target, too, and loot that somebody let go of in one slides along the floor at half that speed, always where people can walk. What a task needs stays where it was put. Monsters are a fifth slower, except the crocodile, the octopus and the frog. Sound carries twice as far. Kelp hides like the corn of the farm, and nothing flattens it. The treasure of the place floats 8 studs up for 6 seconds when it is dropped or thrown and drifts with the water. Finds: a giant clam with a pearl (12%) that is open 4 seconds in 10, and holds a late hand for 3 seconds; a passing whale (6%) whose song fills everybody's air and drifts loot under its shadow (60 studs) 40 studs towards the capsule.
- **Moon**: open land of pale dust under a black sky, with the freight rocket as its landmark. Low gravity: a jump goes 14 studs high and about 25 far, no fall costs health, heavy loot can be carried at full speed, dropped things float down (the mythic in 4 seconds), monsters bound along. Outdoors there is no air: no noise there is heard by anything, and everybody hears the world at a quarter. In the domes, the base tunnel and its airlock noise carries as usual. Whoever walks on dust leaves a print every 5 studs (10 when sneaking) for 90 seconds, at most 240, the oldest first. A monster with nothing better to do that comes within 14 studs of a print younger than 60 seconds follows the trail towards the newer prints, and loses it where the next is more than 30 studs away. Stone, rims, floors, plates, ramps, jumps and the rover leave none. The rover has two seats (E, jump to get off), does 34 studs a second, scrapes along stones, stops at the capsule's yard, see [driving](#driving), wipes prints within 5 studs, pushes people aside and tumbles small monsters. Meteor showers: every 80 seconds for 10, the lamps turn red 5 seconds before. Under a roof, dish or panel it is safe; a hit costs 15 health, never the last 10, and one crater in four holds a crystal (8 at most). Two dome houses are safe. Rarely there is a shy alien (it runs from whoever faces it, and gives a rare thing to whoever turns their back within 12 studs for 3 seconds) or a golden golf ball (E sends it 120 studs away from you; by the flag it pays well).
- **Jungle**: open land in golden daylight, 380 by 340 studs. In front the clearing with the capsule, then a gorge 34 wide and 20 deep with a stream, behind it the temple of the stone sloth. At least 14 vines hang from the big trees. Jump takes the one that lights up, jump again lets go, holding forward or back makes the swing wider or smaller. A good swing carries about 45 studs, a perfect one about 60, and one vine carries you right over the gorge. Whoever swings into a monster knocks it over for 4 seconds. Nobody can hold on with the target or something heavy, and after 25 seconds your arms are tired. Whoever swings past a teammate who stands still takes along what they hold. Two rope bridges lose a plank with every crossing, three with a heavy load. After eight, or at once under a big monster, they hang down as ladders. The monster falls in and climbs out after 12 seconds. The fallen trunk never breaks and carries everything. Falling costs nothing: ladders and the slope at the pool lead out. The stream pulls whoever stands in it towards the pool at up to 6 studs a second, hardly at all at the sides, where the ladders are. Loot and the put down target float to the slope at 9, and small monsters drift along while they look for a way out. Behind the pool the water is calm. On the plate in the hall of the temple lies something epic or better. Take it, and after two seconds of rumbling the stone rolls out in a straight line to the gorge: 25 health, never the last 10, monsters lie flat for 8 seconds, and it breaks what is in its way. If something of the same weight (light or heavy) lies beside it first, nothing happens until that is taken, too. The niches beside the ramp and the two bays of the hall are always safe. Nine plants hold whoever steps in for 6 seconds, small monsters for 9, and a teammate frees you at once. Throw them something: after 20 seconds it comes back polished and worth a quarter more, once for each thing, never what a task needs. The mythic sleeps inside one of them and comes out when you feed it something else. Twelve flocks of parrots rise when somebody runs or walks past, which is heard 130 studs away. Sneaking passes, and monsters make them rise, too. The platforms are out of reach for everything that walks. After 40 seconds one sinks to the ground for a while, with a creak 5 seconds before. Trees can be broken: their vines go with them, and one on the bank falls across the gorge.
- **Swimming pool**: tiled halls from a seed round a high hall with the deep basin, 70 by 50 studs and 14 deep, and its diving tower. Every room can be reached without swimming or sliding. Canals, knee-deep, run through the halls to the floor beside the capsule's door. In them everybody is a third slower, monsters too, and walking or sneaking is heard no further than 20 studs. In the basin people swim, and only the shark, crocodile, octopus, frog, giant crab, goose, snake, slime and rat follow. Nobody drowns: after 25 seconds under water you come up coughing. Whoever comes out of the water leaves prints for 12 seconds that hunters follow. A towel from a rail dries you at once.
  - **Floating:** everything floats. Walk against something heavy, and one person moves it along the canals at walking pace, without being slowed by the water. At the end of the last canal it is set down on the floor by the capsule. With something heavy in your hands you cannot swim: it is let go and floats.
  - **Slides:** three, from upstairs to different halls, 45 studs a second and only down. Loot, mates who are down, the caught target and hunters slide as well. Hunters arrive on their bottom and need 3 seconds. Whoever sprints in flies 20 studs at the end.
  - **Wave machine:** 40 seconds after the doors open and then every 70, the red bell rings for 4 seconds and waves run for 8. They push whatever is loose in the water towards the capsule. Jump beside a ladder or a column to hold on, jump again to let go. There are no waves while the basin is empty.
  - **Plug:** at the bottom of the basin. Two people need 3 seconds, one needs 8. For 50 seconds basin and canals are dry and the pump room is open, with one very good thing in it. Three good ones lie at the bottom. Then it fills for 20 seconds. Whoever is still in the pump room when its door closes is rinsed out onto the edge. 45 seconds later it can be pulled again.
  - **Whistle:** sit on the lifeguard's chair and blow it. Everything in the water stops for 4 seconds, hunters, waves and the duck too. Once every 40 seconds, heard 130 studs away, and everybody reads who it was.
  - **Sauna and duck:** 20 seconds in the sauna make you a fifth faster for a minute. Water on the stones makes steam for 15 seconds, in which nobody sees further than 15 studs, hunters neither. The giant duck drifts through the halls with room for three, and hunters in the water do not see who sits there. Jump beside it to get on.
  - Where a wall breaks beside a canal, the floor gets ankle-deep: 15% slower, and wet feet.
- **Zoo** (held back until its models are uploaded): open lawns with the glass aviary in the middle, ten yards of the same size around it and a little train round everything. Every yard has an iron gate with a yellow lever outside. A gate takes 2 seconds and is heard 90 studs away. A hunter who stands inside when it shuts stays there for 25 seconds, each yard holds the same one only once, and something very strong tears the gate. Players get out through the staff door, which is too small for hunters. Buckets of fruit, fish and leaves from the kitchen earn a favour for 60 seconds: the hippo opens its mouth with two to four things in it, a giraffe lifts you to the lookout, twelve penguins march and nothing steps over them, flamingos and the chameleon hide whoever stands still, meerkats point at the nearest hunter, the lion sleeps on. Without food the monkeys take a light thing out of a pocket, and the lion roars once when somebody is loud beside him. The train goes round in 80 seconds, whistles before every crossing and does not brake. A treasure to catch stands behind two levers that have to be held at once, alone a bucket holds one.
- **Cruise ship** (held back until its models are uploaded): three decks from a seed, with a ballroom of 80 by 80 studs that goes through all of them. Its grand stairs lead up to the gallery and down into the hold, for people only. Hunters take the stairwells. After 45 seconds, and then every 45 seconds, the ship leans to one side for 7 seconds, and everybody gets 5 seconds of warning: a horn, trembling jelly and arrows in the floor that run to the lower side. What lies on the floor slides there at 14 studs a second, heavy things at 18: loot, the thing to catch, whoever is down, hunters and you. Crouching holds you, and so does a rail, a pillar or a door frame within 3 studs. Nothing slides down stairs, over a railing or within 26 studs of the capsule. Steel doors on the lower side fall shut until it is over, never on somebody and not at the very end. The wheel on the bridge turns the next swell to the other side. The horn on the sun deck drowns every other noise for 10 seconds and calls the hunters to the funnels, once in 90 seconds. The chandelier swings with the ship: jump on it from the gallery, up to four people, and nothing that hunts looks up. After 3 minutes the lowest deck is ankle-deep in water, after 6 knee-deep, never more. There everybody is a third slower, and one person alone pushes what is heavy. Two pumps with 8 seconds each keep it dry for 2 minutes. Each silver dome in the buffet hides something once: faster or quieter for 30 seconds, something good, or something loud. Whoever crouches within 6 studs of the towel swans is not noticed. A heavy thing that slides against the hull, or something strong, breaks a porthole, and the floor in front of it is slippery. The dumb waiter carries what you hold between the hold and the buffet. The safe rolls with the swell and only opens on its brass mark, with the treasure of the ship or something good in it. Two finds: the band that never stopped, and the guest in 217 who still waits for his breakfast.
- **Theme park** (held back until its models are uploaded): open, paved ground at night with a street of prize stalls from the gate to the big wheel, and five more rides in an order from the seed. A yellow lever wakes a ride for 40 seconds, and hunters within 100 studs hear its music. There is power for two: a third lever switches the oldest off. Whoever is up there or in the dark still finishes the ride safely, and a jump always gets you off. **Rollercoaster:** 15 seconds to the other side of the park, 5 seconds at each station. Crouch at HEADS DOWN or lose the light thing in your hand, it falls to the ground below. Its camera stuns hunters within 34 studs for 4 seconds. **Big wheel:** once round in 40 seconds, and from the top you see the target and every hunter. A second pull holds it for 20 seconds. **Bumper cars:** hunters fly 20 studs, people are put beside the floor. **Log flume:** four people, full arms too, and four loose things from its dock go to the gate. The splash is slippery for 10 seconds. **Teacups:** hunters walk in curls for 8 seconds, people are dizzy for 3. **Ghost train:** nothing finds you in there, and one ghost gives something. In front of the coaster, wheel, cars, cups and ghosts a queue is fenced off. Hunters walk all of it, about 13 seconds, and then have 20 seconds of peace from queues. People crouch under the ribbons or jump over them. Running through tears one, and so does anything huge, and then that queue is none any more. The wooden bear offends hunters under 5 studs for 6 seconds, and people that a problem made small may not ride. A stall gives three balls: two hits win a snack (a fifth faster for 20 seconds), a balloon (one jump of 24 studs) or a plush bear that hunters go for once, for 7 seconds. Each stall wins twice. The main prize comes out when everybody outside the capsule hits the bell within 3 seconds, alone while the light is at the top. A ride that something strong breaks is out of order for good.
- **Circus:** open land at night behind a gate, with the big top in the middle, two ways through it and a ring inside. The carousel, the big wheel and the hall of mirrors stand far from each other. The floor of the carousel turns whoever stands on it. At least six cannons belong together in pairs: climb in and it fires you to the other one, over everything. Whoever lands on a monster stuns it. It is loud. The hall of mirrors has a way through that is too narrow for big monsters. Two of the caravans, the red one and the green one, are safe houses with a mint door.
- **Farm:** open land on a warm evening, half of it corn. Nobody in the corn or behind it is seen from more than 12 studs away, and that goes for you and for the monsters. The tops shake where something moves, twice as far when it runs. One tractor carries the whole crew, one at the wheel and three on the trailer. The driver has gas, brake and reverse, see [driving](#driving). It flattens corn for the rest of the contract, breaks fences and bales, stuns monsters for 4 seconds, stops for people on foot, and cannot pass trees, houses and the barn. Every monster hears it. The tank lasts 40 seconds, and each of the three yellow cans adds 40 more, one can per person. The driver cannot carry the target, but the trailer takes you with it. The farmhouse and the feed store are safe houses.
- The gingerbread man (also typed as cookie or biscuit) stops, draws a red line on the ground for 1.2 seconds and then runs along it faster than anybody. He cannot turn, so step aside. A wall or big furniture breaks him into crumbs that crawl together again in 12 seconds. A flooded floor makes him slow. Running you over costs 30 health.
- The gnome (also typed as dwarf, elf or leprechaun) is knee high, comes from behind and ties your shoelaces: you can only hop until a colleague holds E for 2 seconds, or for 6 seconds if nobody can (30 at most). No damage. Look at it and it giggles and runs. Nobody is tied near the capsule.
- The tornado (also typed as hurricane, storm or twister) hunts nobody. It wanders, straight through walls, never through rock. Three seconds after the doors open a siren sounds and the sky gets dark, and 4 seconds later it touches the ground. Outdoors it is 60 to 90 studs high (the size word decides), about 10 wide at the foot and 40 at the top. Indoors it is 30 to 38 high and opens the ceiling and the inner walls on its way.
  - **Pull:** within 45 studs, indoors 22, it draws in people, loot, small and middle monsters and the thing to catch, harder the closer they are. A sprint straight away always beats it. A walk does from about 10 studs, full arms from about 16. Behind something solid only a seventh of the pull is left, and nothing is drawn through a wall. Loose furniture jumps towards it.
  - **Flight:** whoever gets within 7 studs, indoors 4.5, circles up around it for 2.5 seconds and is thrown 26 to 52 studs, indoors 11 to 28. The landing is always free ground that could have been reached on foot from there, outside the capsule area and at most 30 studs further from the capsule. It costs 18 health, more in the depths, never over 35, and 10 always stay. The thing to catch, a colleague and heavy loot are put down before the flight, parts of a job stay in the bag. A monster lies there for 2 seconds. Nothing is taken again for 12 seconds. Big monsters, weights of a lock and whoever sits in something are not taken.
  - **Damage:** it breaks walls, houses, trees, stalls and parked cars on its way, one thing every 0.4 seconds. Nothing within 45 studs of the capsule is pulled, taken or broken.
- The octopus (also typed as squid, kraken or tentacle) sits in a room and reaches 26 studs, around corners too. It takes what you carry, never you, up to six things; each takes an arm. The thing of the contract it only knocks out of your arms. A loud noise within 18 studs makes it drop everything and change the room.
- The frog (also typed as toad or tadpole) hops, puffs its cheeks for a second and shoots its tongue 24 studs straight. Furniture in the way breaks instead of you. Caught, you are put down behind it, slow for a moment, 10 health. In water it is twice as fast.
- Grandma (also typed as granny, nana, old lady or grandpa) asks for your arm. Hold E for a second and walk her to a seat, or 60 studs until she unfolds her own. She knits for 60 seconds, a biscuit heals 25, and once a contract she hands back a find. Ignore her three times, or run past, and the handbag throws you (6 health).
- Monsters come in five sizes: Small, Usual, Big, Huge and Giant, up to 96 studs high. Huge and Giant need open sky. Deeper contracts bring bigger ones, and words such as "giant bear" ask for one. The bigger, the more they break.
- A huge or giant one on two legs never stands at one edge. In open places it walks through the whole map between two attacks, slowly, and now and then towards a noise. Every step is shown 1.9 seconds before it lands and never chosen where somebody is. It steps on something at most every 8 seconds, and stays out of the capsule area. The next attack starts wherever it is. In a building it comes in from another side every time. Sneaking and standing still hide you from it.

Some huge ones break the map in a way of their own. Their models and effects are built, but they stay in Studio until everything is uploaded. None of them kills somebody with full health, comes near the capsule, or eats the last house.

- **Sandworm:** a hill of earth follows footsteps. Running is heard from 150 studs, walking from 85, standing still not at all. Two seconds after the ring shows it bursts out, arcs over and dives in 42 to 60 studs away. Whoever it swallows is spat out there (40 health). Fool it three times for its trophy. Inside a building it only comes through the ground floor.
- **Cyclops:** sees 130 studs, but only ahead. It throws rocks and now and then a house at whoever it sees, with a shadow on the ground for 1.9 seconds (38 health). A torch in the eye for 1.5 seconds or a camera flash blinds it for 9 seconds. Then it throws at the loudest noise. Inside it looks through a hole in the roof.
- **Haunted house:** looks like any other house. Stay inside for 7 seconds or 5 on the doormat, and it gets up, walks off with you and throws you out with its furniture. Its feet do 30 health. Knock three times within 8 seconds and it sleeps for 40, with loot inside. In a building it leans in through the wall and moves in for a while.
- **Stone colossus:** a hill with a camp on top and a rope ladder at the back. Now and then, or 3.5 seconds after somebody climbs up, it gets up and looks for a nicer place, straight through everything. A foot does 36 health. With every other step a rock rolls off it, 52 studs down a red lane towards whoever is in front of it (32 health). Nothing rolls behind it, and with guests it rolls none. Up to four sit on its back, where nothing reaches them, and climb down when they like. Scratch its ear three times within 10 seconds and it lies down for 45: three things out of its chest and the trophy. In a building its hand comes through the wall, palm up, and lifts you out.
- **Hungry plant:** its pot never moves, its vines do. They grow through the whole map, a piece every few seconds, and crack what is in the way (12 health for whoever stands there). Every other piece has a flower that sees 19 studs. After about a second a red ring appears under whoever it sees, later when they sneak or stand still, and a vine picks them up (12 health). Five jumps or five seconds later it throws them somewhere else. Close to the pot the head bites (34 health), and now and then vines squeeze an empty house until it breaks. Close a flower with your hand and it sleeps for 45 seconds. Three closed at once put the whole plant to sleep for 35, with three things and the trophy falling out of its mouth, and half of the vines wither. In the dark every flower sleeps until a torch shines on it. In a building the pot stands outside and the vines come in through the wall.
- **Hydra:** a round body that slides through the whole map on its belly, towards whatever it hears (30 health for whoever is in the big ring), and five heads on necks of 46 studs. Each head pecks for itself (28 health): red and yellow aim ahead of you, orange loves anything that rattles, purple pecks where you were, and blue sleeps until somebody is loud. Two heads that want the same spot bump into each other, quarrel for 5 seconds and are tied in a knot for 24. So stand still until there are two rings on you and step out, stand close together, or make a noise. Two knots at once or a third quarrel, and all of it sulks for 30 seconds: three things and the trophy. Every half a minute two heads pull a piece of furniture or an empty house apart and throw both halves (34 health where they pull, 26 where a half lands). In a building it puts its heads through the outer wall.
- **Jellyfish of the sky:** hangs over the map like a lamp and drifts on, every other time towards somebody. Touch one of its six threads and it lifts you 38 studs up. That costs nothing, and from up there the whole crew sees where the thing to catch is. After 11 seconds, or when you let go, you come down again. Every 14 to 19 seconds it flickers for 2.8, then a spark runs down every thread (26 health in the rings, 15 for whoever still hangs there, never the last of it). Its threads also pick up furniture and empty houses, and drop them, rather on somebody (34 health). To beat it, ride up after a spark and take the cord out of its middle. It cannot drift away any more, and the next spark runs down the cord into the ground: stand back 10 studs. Its light is out for 35 seconds, and there are three things and the trophy. In a building it lifts the roof off and lets its threads in.
- **Giant centipede:** 120 studs long, and everything behind its head takes exactly the way of the head, over furniture, up a wall, across a roof and down again. Red rings show 1.9 seconds ahead where it will run, and they stay until its last shoe is past (20 health for whoever is under it, again every moment until they step out). A house it runs over a second time comes down (34 health, never the last house). Every 13 to 20 seconds it has to catch its breath for 14, and rather in a circle around somebody, with a gap to walk out. Then it is a wall, its feet tap (22 health, shown 1.7 seconds before), and three of its shoes have loose laces. Hold E at three of them, in one rest or in several. It trips over itself and lies in a knot for 40 seconds, and there are three things and the trophy. In a building it comes in through one outer wall, rests near somebody and leaves through another one.
- **Sky whale:** swims through the air over the whole map, more often than not towards somebody. Where a ring swirls on the ground it breathes in 2.5 seconds later: furniture, an empty house (never the last one), or people (10 health). Nobody is eaten. Whoever goes up sits in an armchair in a room with everything it ate, and after 15 seconds, or when they get off, they come down again. Tiles fall off its belly onto whoever is within 34 studs under it (26 health, shown 1.8 seconds before), and every 19 to 27 seconds it blows up to four pieces of what it ate out of its chimney (34 health in the rings). To beat it, go up as a guest and turn the pepper mill three times, with no more than 9 seconds between two turns. It sneezes, everything and everybody comes out, nobody where something lands, and it has the hiccups for 36 seconds. There are three things and the trophy. Four guests fit in, and nobody is taken in during the last 25 seconds. In a building it lifts the roof off and puts its mouth to the hole for 44 seconds.
- **Walking volcano:** a mountain on two legs with an upset stomach. A foot does 32 health, shown 1.8 seconds before, and every step leaves a lake of lava that stays for 12 seconds and hurts again and again for as long as somebody stands in it (12 health each time, a jump helps). Every 4.5 to 7 seconds it burps at whoever is within 52 studs (24 health in the ring, and another lake). After 20 to 28 seconds its cheeks are full: it holds its belly for 2.6 seconds, throws up six times around itself, and then has to sit down for 14 seconds, in which it hurts nobody. It looks at whoever is nearest. To beat it, run one whole round around it, best while it sits. Its eyes spin, it falls over and sleeps for 36 seconds, and there are three things and the trophy. Turning back undoes it, and after 26 seconds without a whole round it looks somewhere else and walks on. In a building it looks in through an outer wall with one foot inside, and running to and fro before its nose does the same.

- **Lava** (problem): every 5 seconds orange circles light up on the floor, 7 to 13 studs wide. After 1.7 seconds they are lava for 11. It takes 18 health again and again for as long as somebody stands in it, with the usual short protection after a hit, and moves nobody. Step out, jump or stand on something. The lava of the [volcano](#monsters-and-breaking-things) has its own numbers.
- **Low gravity:** everybody jumps 15 studs high and comes down slowly. Loot lies on the floor and on shelves as always. Dropped, thrown or knocked about, it falls slowly in an arc.
- **Giant heads:** every head grows by a quarter per minute of the contract, up to 2.2 times. From 1.6 times it only passes a narrow door when you sneak. Getting out always works. Whoever stands upright is seen a little further.
- **Hiccups:** every 6 to 11 seconds you hop and squeak, after half a second of warning, and it is as loud as a hard landing. Standing still for 3 seconds stops them for 20.
- **Sticky:** office litter sticks to whoever walks over it, up to 4 pieces. Each makes you 6% slower and your steps 12% easier to hear. A jump shakes them all off.

## Driving

The moon has a rover and the farm a tractor. Both drive the same way, and the server decides where they are.

- E gets on. The first seat drives, the others ride along. Jump gets off.
- Forwards, backwards and steering are on the walking keys or the left stick. On a controller RT is gas and LT brakes and reverses. Phones get pedals and steering buttons. The second action (F, or Y on a controller) honks.
- They speed up, roll out and brake like something heavy. They never turn on the spot and turn wider the faster they are. Against the way it rolls, a vehicle brakes before it reverses.
- Something in front of one corner only is scraped along, and it slows down. Something right ahead stops it.

| | Rover | Tractor |
| --- | --- | --- |
| Seats | 2 | 4, three of them on the trailer |
| Forwards, backwards | 34 and 12 studs a second | 20 and 9 |
| Fuel | None needed | 40 seconds of driving. Standing costs nothing. Each of three cans adds 40 |
| People on foot | Pushed aside | It stops for them |
| Monsters | Small ones tumble for 3 seconds, big ones stop it | Lie there for 4 seconds |

## Things to fetch that are different

- **Balloon:** whoever holds it jumps higher and falls slowly. A hit or a knock-down pops it loudly, and the next one floats up far away.
- **Football:** nobody can carry it. Kick it with the button or by walking into it, all the way into the capsule. Monsters hear the kicks, and a ball with no way home returns to its start.
- **Magnet:** loose metal loot slides towards whoever holds it, and light metal furniture rattles. Nobody is ever pushed or trapped.

- **Pumpkin:** while its candle burns, hunters stay out of a circle 14 studs wide. Sprinting with it blows it out. A fire, a warm lamp or 4 seconds of standing still lights it.
- **Piano:** a note with every few steps, which monsters hear. With two of the crew within 8 studs it plays softly. Put down on a slope it rolls downhill.
- **Toy train:** nobody carries it. Whistle and it drives after you at walking speed, in a straight line. It bumps into walls and waits for the next whistle. It counts once it is in the capsule.
- **Hot potato:** 7 seconds in one pair of hands. Put down while somebody of the crew stands in front of you, it is thrown to them. Dropped, it cools for 4 seconds; water cools it at once, fire keeps it hot.
- **Egg:** running into a wall, falling or being hit cracks it. The third crack scrambles it and a new one waits in the furthest nest. 90 seconds in arms without a crack and it hatches: the chick follows by itself and the pay grows by a quarter.
- **Unicorn:** nobody carries it. Walk up with empty hands and it comes along; run or pick something up and it lets go. It leaves a rainbow for 20 seconds, and monsters hear the way.
- **Teddy:** left on the floor it cries after 5 seconds, heard 90 studs away. Whoever carries it loses the teddy instead of health to a monster (once every 30 seconds for each).
- **Toy car:** drives laps and honks at corners. Stand in its way and it turns; somebody (or something heavy) at both ends holds it, three turns make it dizzy, and every 40 seconds its spring runs down. Only a standing car can be caught. Its carrier drives 1.5 times as fast and turns wide.
- **Earthquake** (problem): every 45 seconds, after 3 of rumbling, 5 of shaking. Crouch or stand in a doorway, or you fall. Loose things slide, a tall piece of furniture topples, and the first time a wall cracks open.
- **Gold** (problem): loot you hold is worth half more, and each golden piece slows you. The first monster to touch you stands as a statue for 4 seconds.
- **Dance** (problem): a song of 9 seconds about every 40. Everybody dances and no monster hunts. Stand still in the last second and a spotlight gives you away.
- **Bubbles** (problem): big soap bubbles drift. Step into one and it lifts you up to 12 studs for 5 seconds, along with the wind. Jump to pop it. Loot and monsters go up too. Most come out of three horns that stand on the map. None within 34 studs of the capsule.
- **Birthday** (problem): a candle on every head with 40 seconds of wax. A colleague within 6 studs refills it. A fire, a lamp or 5 seconds of standing still do too. When it goes out everybody is told, hunters hear it over 130 studs, and it relights after 8 seconds.

## Five tall halls

The prison, the school, the space station, the hospital and the mansion each have one hall of 80 by 80 studs, 44 high, in every contract there. It has a gallery 12 up along the back wall with two stairs down, a thing that falls when its rope or lever is pulled (or a wall of the hall breaks), and whoever stands under it is hurt and hunters under it are knocked over. Outside Studio a hall stays the old room until all its models are published.

- **Prison, searchlight:** it walks a circle round the watch tower. A second in the light sounds the horn, heard 130 studs. The lever at the foot of the tower switches it off for 30 seconds. It goes out for good when its lamp is cut down or the tower falls. A hunter the light passes over is blinded for 2 seconds.
- **School, break bell:** balls lie in the gym. A ball thrown through a basket rings the bell, and hunters leave the gym for 8 seconds. Once a minute.
- **Station, grip bars:** the hall loses its gravity every second time. Then the grip bars pull people up to the gallery and along the glass.
- **Hospital, pneumatic post:** the small thing in your hand, sent through the tube, lies in the cargo rack of the ship. One every 20 seconds for the whole crew.
- **Mansion, bell pull:** beside the clock on the landing of the double staircase. Once a minute for everybody, all candles are lit for 20 seconds, hunters walk out of the hall by the nearest way and stay out (for them it counts as a fire) and the eyes of the portraits turn to the nearest loot outside the ship. When anything in the hall is broken, the candles go out for 20 seconds instead and the bell does nothing meanwhile. The moonlight stays. The chandelier comes down after three knocks on its rope on the gallery, stuns hunters under it for 6 seconds and leaves the staircase standing.

## Wave six

- **Crocodile** (monster): lies still on a dry floor or in water and never moves while everybody stays 6 studs away. Closer than that it snaps after a short warning (28 health, slow). On land it is quick for 3 seconds and then lies down for 6. Jumping over it is safe.
- **Santa** (monster): walks to whoever carries the most, looks into their bags for 1.5 seconds and puts one of their things into his sack. Bought things and things of a lock are never taken, and never the thing of the contract. Empty hands get one present a contract: something from the sack, or else a little money. The sack bursts when something is dropped or thrown within 8 studs, when a tool or anything else hits him and when he is tripped. Each thing also falls out by itself after 75 seconds.
- **Rats** (monster): twelve small ones that never hurt. They drag loot that lies on the floor, one piece each, to one nest far from the capsule, where it stays and can be picked up. Heavy things and whatever lies near the capsule are left alone. Running steps, loud noises and, in the dark, a torch scatter them, and they let go.
- **Lucky block**: costs nothing and is never sold. After the first pick-up it does something every 25 seconds, half of it good: sweets heal, everybody near gets light, a wall breaks open, it hops out of the arms, it calls the monsters, or it glues the feet for 3 seconds. At the capsule it opens and adds 5, 10 or 15% to the pay. It never takes anything.
- **Umbrella**: F opens and closes it. Open, its holder falls slowly and nothing from above (meteors, falling rubble, shelves) hurts them, but every 11 seconds a draught pushes them, and in a doorway indoors they can hardly move until it is closed.
- **Star**: lies glowing and goes out 40 seconds after the last touch. Every 60 seconds it falls anew, far away, with a beam everybody sees. While somebody holds it, it lights the room and nothing happens to it.
- **Crown**: it stays 30 seconds on one head, then falls off (a short pause on the floor only takes off the time it lies there), and somebody else has to wear it. Alone, or when everybody else is down, a rest of 6 seconds does. Small monsters within 12 studs of the king bow for 4 seconds, once in 14. Big ones notice him from 90 studs. Locked hotel doors open for him.
- **Nobody loses the way home to a teleport.** No problem and no monster puts anybody down elsewhere who is within 45 studs of the capsule or being carried by a colleague. The problems, the alien and the teacher also leave alone whoever carries the thing to catch, heavy loot, parts of the job or a colleague. A tiger, a snake and a frog may still take those further out, and the thing to catch stays where it was. Their bite hurts all the same, and the notice says that it lets go. The rule is in Homeward.luau.
- **Swap** (problem): about every 34 seconds, after a warning of 3 seconds, everybody who may be moved trades places. With nobody to trade with it is a hop of 8 to 25 studs to a free spot, never further from the capsule than before, neither in a straight line nor on foot. Without such a spot nothing happens.
- **Lag** (problem): every 35 seconds, after a stutter of 1 second, everybody who may be moved and every monster stands where they were 4 seconds before. Nothing on the floor moves. Nobody in the capsule, sitting, held or hidden is moved, and nobody is moved into a wall or the capsule.
- **Traffic light** (problem): green for 12 to 20 seconds, yellow for 2, red for 4. Monsters stop in red. Whoever moves in red on their own legs is honked at, heard 130 studs, and slips. It never comes together with wind, slippery floors, lava, meteors or swapped controls.
- **Sneeze** (problem): everybody in turn, every 28 to 40 seconds, sooner beside a plant, after a tickle of 2 seconds. Loose loot in front flies 6 studs (never into a wall or towards the capsule), small monsters in front tumble, colleagues in front are blown back, and the sneezer slides backwards.

## Wave seven

Held back outside Studio until the models are there. Until then the words mean what they meant before.

- **Baby** (monster): sleeps in the biggest room and only hears. Three noises of more than 90 studs wake it. It warns for 1.5 seconds, cries (heard 120 studs), crawls to whoever was loudest and hugs them for 5 seconds. Crouching beside it three times in a calm rhythm sings it to sleep, two people are twice as fast. With nobody around, it falls asleep by itself after 40 seconds.
- **Elephant** (monster): follows the first person it sees carrying something, at a walk, all contract long, straight through walls after leaning on them for 1.2 seconds. Food on the floor makes the nearest person its friend. The friend may load one heavy thing, and it takes it to the capsule.
- **Troll** (monster): sits where most ways lead through. One thing that anybody gives lets everybody pass for 60 seconds. Whoever squeezes past is thrown back, and then it costs two. Somebody with nothing stands still before him for 6 seconds and passes free. Other monsters have to pay as well. What he took lies on the floor when he is gone.
- **Giant crab** (monster): only quick sideways. It needs 3 seconds to turn before it runs, and everybody sees it. Right in front of its nose is safe. Beside it, it snips one pocket open. The thing falls down and can be picked up.
- **Bat** (monster): a ring of light runs 60 studs over the floor every 4 seconds. Whoever moves when it passes is found, whoever stands still is furniture. Crouching does not count, standing still does.
- **Nutcracker** (monster): marches on a beat and turns only on the beat. Crouch twice in front of him, and he serves you for 40 seconds and cracks one lock, or one piece of furniture with a little money in it. Whoever runs where he can see them sets off his alarm, heard 150 studs, and he runs after them for 9 seconds.
- **New colleague** (monster, words such as noob and beginner): hurts nobody. Say hello or crouch to him, and he follows. He carries small loot, one time in two to the capsule, and knocks things over. Point at a thing and he brings it, or the one beside it.
- **Trophy**: ring the bell and run through five flags in time, each by anybody. Late means ring again after 4 seconds. Then it is carried like anything else, and the winner stands in a light for 60 seconds.
- **Turtle**: walks to the capsule by itself and cannot be lifted. It hides for 6 seconds from hunters and from noises of 60 studs or more within 30 studs, and is brave for 7 seconds afterwards. Food beside it makes it almost twice as fast for 20 seconds.
- **Treasure map**: whoever opens it (F, Y or the button) sees the plan, the cross and everybody on it, and nothing else. Alone, the cross shows only while standing still. On the cross anybody digs for 3 seconds, and the chest is what has to go home. Folding it moves the cross a little, 10 studs at most.
- **Robot dog**: runs until its battery is empty. Turn its key for 2 seconds, and it follows you for 75. Point at loose loot and it brings it, one thing every 12 seconds. It barks at hunters. It has to be in the capsule in the end.
- **Snow** (problem): everybody gets 5% slower every 20 seconds, monsters too, 35% at most. Where feet have gone twice is a path with full speed. Crouch and stand still for a snowball. It stops a monster for 2 seconds, each one at most every 7.
- **Loudspeaker** (problem): every 30 seconds it says what somebody is doing and where, also in writing, and hunters go there. Turn one of the horns around, and the next one is about the opposite corner.
- **Quiz** (problem): every 50 seconds a picture question for 8 seconds. Stand left or right, and most people decide. Right gives 15 seconds more, for everything in the contract. Wrong, or nobody, is a buzzer heard 150 studs.
- **Meeting** (problem): every 45 seconds a phone rings, four times, louder each time. Standing still takes the call. Press "Mm-hm" three times when it lights up. Hunters nearby wait politely meanwhile. Three slips or hanging up, and every phone rings.
- **Keys:** R points (right on the cross of a controller). Q throws the snowball and says "Mm-hm" (right on the cross), X hangs up (left on the cross). All of them are buttons on the screen too. These are the keys everybody starts with. In the settings every key and every button of a controller can be changed, and on a touch screen sprint, sneak, drop, torch, point and use can be moved and made smaller or larger. On every device the clock, messages, crew, pockets, settings button and torch key can be moved, sized and made see-through, and crew, torch key and tips hidden, see [move the screen](art/UI_STYLE.md#move-the-screen).

## Moving and breath

- **Sprint** is fast and loud, **walking** is quiet, **sneaking** is slow and silent. Full arms slow you down and leave no sprint.
- A full breath lasts 4 seconds of sprinting and comes back in 8. Whoever runs dry cannot sprint again before 35% is back. Gear from the office shop improves both.
- A **stamina bar** stands right above the pockets, only while it is not full. Below 40% it turns yellow and you hear yourself pant, faster and louder the less is left. Empty it is red. Colleagues who are out of breath are heard up to 32 studs away. Monsters do not hear the panting.

## Items

| Rarity | Colour of the name | Out of 100 general finds | Worth on level 1 |
| --- | --- | --- | --- |
| Common | Grey | 50 | 5 to 14 |
| Uncommon | Green | 29 | 15 to 30 |
| Rare | Blue | 14 | 31 to 55 |
| Epic | Violet | 5 | 56 to 110 |
| Legendary | Orange | 1.6 | 111 to 199 |
| Mythic | Pink | 0.4 | 200 to 400 |

- General items appear everywhere and have several of each rarity. Every place has six of its own, one of each rarity. About one find in five belongs to the place.
- Each level after the first adds 3% to the chance that a find is one rarity better, up to 30%.
- **Mutations** roll on their own, so 5% and 10% together are 0.5%. They change the size, the surface or both and multiply the value. A bad one makes it cheaper, such as Rusty (2.5%, × 0.5), the rarest is Boss's Own (0.015%, × 40). Several on one item multiply each other in full, so × 10 and × 20 are × 200. Some are five times as likely where they fit, such as Frozen with a yeti.

### Loot that does something

Every general item and every thing of a place has one habit, except the mythic ones and one collar stud. Those with a button use the one tools have: click, the right trigger or the round button. It says what it does, how often in this contract, and what it takes off the price. A press that costs $25 or more asks once more, and one that would do nothing costs nothing. Uses do not come back by dropping or storing. Nothing of this costs anybody health. All numbers are in [LootLife.luau](../src/run/shared/LootLife.luau), the reasons in [the plan](plans/LOOT.md).

| General item | What it does | Price |
| --- | --- | --- |
| Coupons | Scatter them, and whoever hunts you loses sight of you | Gone |
| Stapler | Left behind, it hops after whoever dropped it, three times | |
| Beans | All your breath back, and a loud burp 6 s later | Gone |
| Mug | Three sips, half your breath each | 25% each |
| Fish | Throw it up to 24 studs as bait, three times | 15% each |
| Pizza | Four slices: 40% breath for everybody within 8 studs | 20% each |
| Plant | Stand still, and monsters do not see you for 6 s, three times | 10% each |
| Cheese | Worth 5% more for every 12 s in your hand out there, ten times, and heard 40 studs each time | |
| Wet floor sign | Put it up: a puddle for 20 s. The first monster falls, colleagues slide. Three times | 10% each |
| Plush | A hug gives 10 health and squeaks, three times | 10% each |
| Poster | Everybody within 20 studs can run again, you by half. Three times | 10% each |
| Lava lamp | Shines further the longer you hold it, up to 26 studs after 30 s | |
| Pineapple | Bowl it 24 studs, the first monster in its way falls. Three times | 20% each |
| Reply all | Rings 45 studs in front of you, and 5 s later where you are. Four times | 10% each |
| Cake | Four pieces: 15 health for everybody within 8 studs | 20% each |
| Briefcase | Squeaks every 3 s while you walk, not while you sneak | |
| Suggestions | Marks the most valuable thing within 70 studs, three times | 10% each |
| Meat | Growls when a monster is within 45 studs. Only people hear it | |
| Cash register | Worth 4% more for each thing found within 14 studs of it, ten times | |
| Coffee machine | Everybody within 10 studs can run again, every 25 s | |
| Parachute | You fall slowly while you hold it | |
| Parking space | Put down, it stops a monster in front of it for 2.5 s, four times in a contract | |
| Printer | Prints 3% more value, ten times in its life, heard 110 studs | |
| Weekend | Open it once: every monster within 30 studs rests for 6 s | 50% |

| Epic piece of | What it does | Price |
| --- | --- | --- |
| Supermarket | Roll a tin 26 studs, the first monster falls. Four times | 8% each |
| Backrooms | Copies noise: a loud one where you stood, 6 s later. Four times | 5% each |
| School | Slam it, and monsters within 16 studs are quiet for 2.5 s. Three times | 10% each |
| Hospital | Shows the best thing and the monsters within 60 studs through walls, every 18 s | |
| Prison | Rolls at a normal walk, but rattles 80 studs far unless you sneak | |
| Mansion | Coughs when a monster is within 50 studs | |
| Station | Blows monsters within 16 studs away, three times | 10% each |
| Forest | Put down, everybody within 8 studs gets their breath back faster | |
| City | Monsters within 16 studs wait for 3 s, four times | 8% each |
| Beach | No wave and no water slows you | |
| Museum | Marks the most valuable thing within 70 studs, three times | 5% each |
| Hotel | Put down, it calls monsters for 20 s, heard 120 studs. Then it rests for the remainder of 45 s | |
| Airport | Unpack: 9% faster each time, up to a normal walk. Four times | 10% each |
| Circus | Everybody within 24 studs can run again, heard 150 studs. Four times | 5% each |
| Volcano | Stomp: monsters within 9 studs fall. Three times | 10% each |
| Underwater | 20 s of air, three times, only under water | 10% each |
| Moon | Heavy only on the label: you walk normally | |
| Jungle | Put down, a monster that comes near falls over it, three times in a contract | |
| Pool | Slides 26 studs, the first monster falls, and the floor is wet where it stops. Four times | 5% each |
| Arctic | Push it 34 studs, the first monster falls. Five times | 4% each |
| Candyland | A bite: everybody within 6 studs can run again. Four times | 10% each |
| Castle | Winds up to three small loose things within 30 studs over to you. Four times | 4% each |
| Desert | Spits a puddle 10 studs ahead. Three times | 8% each |
| Farm | Stand still, and monsters do not see you for 8 s. Four times | 5% each |
| Cavern | 20 health for everybody within 8 studs, three times | 10% each |
| Graveyard | Put down, it stops a monster in front of it for 2.5 s, four times in a contract | |
| Zoo | Trumpets 50 studs in front of you, heard 160 studs. Four times | 5% each |
| Theme park | Bumps monsters within 11 studs away, four times | 8% each |
| Cruise ship | You stand firm when the ship leans. The sliding safe still pushes you | |

The other things of each place, from common to legendary. What grows dearer does so ten times in its life at most, and only in your hand out there. The mythic one has its [catch](../src/run/shared/Treasures.luau) instead. Fragile things still lose 60% when they are dropped, loud ones still ring when they are picked up, and round ones still roll off. Throwing with the button breaks nothing.

| Place | Thing | What it does |
| --- | --- | --- |
| Supermarket | Runaway melon | Rolled 24 studs away, hungry monsters follow it (3 times, 15% each) |
|  | Manager bell | Rung, monsters within 14 studs wait 2.5 s for the manager. Heard 150 studs (3 times, 10% each) |
|  | Exit alphabet soup | Shows the way to the capsule, every 20 s |
|  | Last free sample | 5% dearer for every 5 s with a monster within 30 studs |
| Backrooms | Wet ceiling tile | Wrung out it makes a puddle for 15 s (3 times, 10% each) |
|  | Buzzing ballast | Buzzes when a monster is within 45 studs |
|  | Exit arrow | Shows the way to the capsule, every 15 s |
|  | Infinite tape roll | Tapes monsters within 12 studs to the spot for 3 s (5 times, 4% each) |
| School | Glow chalk | A cloud of chalk, and hunters lose sight of you (2 times, 20% each) |
|  | Recess horn | Recess: everybody within 20 studs can run again. Heard 150 studs (3 times, 12% each) |
|  | Detention globe | Spun, it marks the most valuable thing within 70 studs (3 times, 8% each) |
|  | Perfect attendance egg | 5% dearer for every 12 s of walking without running |
| Hospital | Glass thermometer | Turns red when a monster is within 45 studs |
|  | Call pager | Beeps 40 studs in front of you (4 times, 8% each) |
|  | Night stethoscope | Shows every monster within 60 studs, every 18 s |
|  | Spare kneecap | Your breath comes back faster while you hold it |
| Prison | Exercise ball | 8% dearer for every 3 s of running |
|  | Night watch torch | Dazzles monsters in front of you for 2 s (3 times, 10% each) |
|  | Ceramic file | Your steps are heard half as far |
|  | Chain of command | Pushes monsters within 14 studs away. Heard 140 studs (4 times, 6% each) |
| Mansion | Croquet ball | Struck 26 studs, the first monster falls (3 times, 15% each) |
|  | Dinner gong | Rings once more in the same spot 5 s later, heard 150 studs (3 times, 10% each) |
|  | Séance candle | Burns red when a monster is within 50 studs |
|  | Porcelain moustache | A disguise: monsters do not see you for 8 s as long as you do not run (3 times, 8% each) |
| Space station | Plasma biscuit | A bite gives all your breath back (2 times, 25% each) |
|  | Launch buzzer | Counts down and rings where it was set 3 s later, heard 160 studs (3 times, 10% each) |
|  | Orbit gyroscope | You fall slowly while you hold it |
|  | Moon rock vial | 4% dearer for every 4 s in the air, so hop or float |
| Forest | Roundest pine cone | Thrown 28 studs, it cracks loudly where it lands (4 times, 10% each) |
|  | Hollow woodpecker | Knocks when a monster is within 45 studs |
|  | Firefly flask | The fireflies mark the most valuable thing within 70 studs (3 times, 8% each) |
|  | Glass morel | 5% dearer for every 8 s of standing still |
| City | Loose hubcap | Rolled 30 studs, the first monster falls (3 times, 15% each) |
|  | Taxi mirror | Turns red when a monster is within 40 studs |
|  | Rush hour horn | Pushes monsters within 14 studs away. Heard 160 studs (4 times, 8% each) |
|  | Neon noodle | Put down, it stops a monster in front of it for 3 s, four times in a contract |
| Beach | Stray coconut | A sip gives 10 health (2 times, 25% each) |
|  | Lifeguard whistle | Everybody within 24 studs can run again. Heard 140 studs (3 times, 12% each) |
|  | Luminous shell | 6% dearer for every 3 s in the waves |
|  | Glass sandcastle | 5% dearer for every 10 s beside a colleague. Alone on the job: for standing still |
| Museum | Replica vase | Stand still as an exhibit, and monsters do not see you for 7 s (2 times, 20% each) |
|  | Audio tour brick | Bores monsters within 12 studs to sleep for 3 s (3 times, 10% each) |
|  | Fossil marble | Rolled 30 studs, the first monster falls (4 times, 8% each) |
|  | Pharaoh bulb | In your hand it stops a monster within 7 studs for 2.5 s by itself, four times in a contract |
| Hotel | Lost collar stud | Nothing else. It is tiny, and looking for it is the joke |
|  | Reception bell | Room service: 10 health for everybody within 8 studs (3 times, 12% each) |
|  | Night porter's lantern | Your steps are heard half as far |
|  | Crystal drop | Tinkles when a monster is within 60 studs. Only people hear it |
| Airport | Neck pillow | Your breath comes back much faster while you stand still |
|  | Gate gong | Everybody within 22 studs can run again. Heard 140 studs (3 times, 12% each) |
|  | Runway lamp | Shows the way to the capsule, every 15 s |
|  | Snow globe from nowhere | 5% dearer for every 2 s on a belt |
| Circus | Clown wheel | You are a tenth faster, but it honks every 3 s, heard 70 studs |
|  | Glow baton | Monsters within 12 studs watch for 2.5 s (3 times, 10% each) |
|  | Tent ballast | Put down, a monster that comes near falls over it, three times in a contract |
|  | Crystal nose | Marks the most valuable thing within 80 studs (4 times, 5% each) |
| Volcano | Hopping lava stone | Left behind, it hops after you, four times |
|  | Quake bell | Monsters within 8 studs fall. Heard 140 studs (2 times, 15% each) |
|  | Ember in a jar | 5% dearer for every 5 s on the ground just over the lava, never in it |
|  | Obsidian mirror | Pushes monsters within 13 studs away (4 times, 5% each) |
| Underwater | Rolling sea urchin | Put down, a monster that comes near falls over it, twice in a contract |
|  | Ship's horn | Pushes monsters within 15 studs away. Heard 150 studs (3 times, 10% each) |
|  | Lamp fish jar | Turns red when a monster is within 50 studs |
|  | Glass conch | 5% dearer for every 3 s in a current |
| Moon | Certified moon cheese | A nibble gives 60% of your breath back (3 times, 20% each) |
|  | Chatty walkie-talkie | Talks 45 studs in front of you (4 times, 8% each) |
|  | Glow-in-the-dark sock | You leave no footprints |
|  | Jar of pure silence | Your steps are heard a quarter as far |
| Jungle | Helmet coconut | Thrown 26 studs as bait, for monsters and for the plants (3 times, 15% each) |
|  | Frog whistle | Croaks 42 studs in front of you (4 times, 8% each) |
|  | Beetle lantern | Turns red when a monster is within 50 studs |
|  | Orchid under glass | 5% dearer for every 1.5 s on a vine |
| Swimming pool | Flowery swim cap | Water does not slow you |
|  | Whistle of the head lifeguard | Monsters within 16 studs stand still for 2.5 s. Heard 140 studs (3 times, 10% each) |
|  | Pool lamp | Shines 40 studs far in the water, 12 outside |
|  | Ice sculpture of a swan | 5% dearer for every 4 s in the water |
| Arctic | Perfect snowball | 8% dearer for every 3 s of running |
|  | Icebreaker bell | Monsters within 8 studs fall. Heard 150 studs (2 times, 15% each) |
|  | Bottled northern light | You lose warmth four times as slowly |
|  | Unmelted snowflake | 5% dearer for every 4 s while your warmth is under 50 |
| Candyland | Jawbreaker | Rolled 26 studs, the first monster falls (4 times, 10% each) |
|  | Shaken lemonade | Pushes monsters within 13 studs away and leaves a puddle (2 times, 25% each) |
|  | Glowing gummy worm | Pulls one small loose thing within 26 studs over to you (4 times, 6% each) |
|  | Spun sugar swan | 5% dearer for every 1.5 s of a sugar rush |
| Castle | Cannonball | Rolled 34 studs, the first monster falls (3 times, 15% each) |
|  | Royal trumpet | Monsters within 16 studs bow for 3 s. Heard 150 studs (3 times, 10% each) |
|  | Dragon teacup | 15 health for everybody within 6 studs (3 times, 8% each) |
|  | Knight light | Put down, it stops a monster in front of it for 3 s, five times in a contract |
| Desert | Polished tumbleweed | Let go, it is heard where it lands, up to 38 studs away (4 times, 10% each) |
|  | Rattling canteen | Everybody within 7 studs can run again (4 times, 15% each) |
|  | Bottled mirage | Hunters lose sight of you, and something calls them 45 studs away (2 times, 15% each) |
|  | Sun shard | Dazzles monsters in front of you for 3 s (4 times, 5% each) |
| Farm | Unlaid egg | 10% dearer for every 5 s of standing still |
|  | Dinner triangle | 10 health for everybody within 14 studs. Heard 140 studs (3 times, 12% each) |
|  | Prize pumpkin | 4% dearer for every 15 s in your hand |
|  | Midnight turnip | 5% dearer for every 6 s of sneaking |
| Cavern | Round pebble | Tossed, it is heard 32 studs in front of you (5 times, 8% each) |
|  | Canary whistle | Sings when a monster is within 50 studs |
|  | Glowcap mushroom | Your steps are heard half as far by monsters |
|  | Singing crystal | Everybody within 14 studs gets their breath back faster |
| Graveyard | Marble eyeball | Shows every monster within 50 studs (3 times, 10% each) |
|  | Ghost chimes | Chimes when a monster is within 50 studs |
|  | Will-o-wisp jar | Put down, it calls monsters for 20 s, heard 100 studs |
|  | China skull | A disguise: monsters do not see you for 8 s as long as you do not run (3 times, 8% each) |
| Zoo | Feeding schedule | Shows every monster within 60 studs (3 times, 10% each) |
|  | Recording of a peacock | Screams 42 studs in front of you (4 times, 8% each) |
|  | Firefly jar | Turns red when a monster is within 50 studs |
|  | Ostrich egg | 5% dearer for every 3 s on the train or with the giraffe |
| Theme park | Coconut that never fell | Thrown 24 studs, the first monster falls (4 times, 12% each) |
|  | Little fairground organ | Monsters within 16 studs sway for 3 s. Heard 130 studs (3 times, 10% each) |
|  | Bulb star from the big wheel | 6% dearer for every 3 s on a ride |
|  | Sugar glass carousel | Monsters within 14 studs cannot leave their spot for 3 s (4 times, 5% each) |
| Cruise ship | Paper napkin swan | Stand still, and monsters do not see you for 7 s (2 times, 20% each) |
|  | Ship's dinner gong | Rings once more in the same spot 5 s later, heard 150 studs (3 times, 10% each) |
|  | Port lantern | Shows the way to the capsule, every 15 s |
|  | Ship in a bottle | 5% dearer for every 1.5 s of a swell |

## Finding the way

**The compass is bought in the office shop. Nobody has one at the start** (Thac, 2 January 2027). It is a strip below the clock that turns with the camera, and each of its four levels shows more: the way home ($150), the crew ($400), the task ($900), side jobs ($1,600). Each player sees what their own compass can do. Whatever is out of view waits at its end behind an arrow, and a small arrow says above or below. It can be switched off in the settings.

| On the strip | From level | When |
| --- | --- | --- |
| The capsule, a mint house with its distance in metres | 1 | Always, except aboard |
| The thing of the contract, a yellow diamond | 3 | Once somebody of the crew has seen it: within 40 studs on the same floor, or in a clear line up to 140 studs (60 in the dark). A find that shows everything counts too. It stays where it was last seen, with a question mark, until somebody gets there and it has gone |
| A wide yellow zone with a question mark | 3 | After 60 seconds without finding it, and never narrower than 35 degrees to either side. It is made from a circle of 70 studs the thing is somewhere in, and it is off by a little for everybody. The true place never leaves the server |
| Where a task goes on | 3 | As before, from the start of that step |
| Colleagues, a lamp in their colour with their first letter | 2 | While they are outside. Who is down is red with an exclamation mark, and that is on every compass |
| What somebody pointed out, a blue lamp | 2 | 8 seconds for POINT, 20 for the switches of a locked crate |
| The nearest side job that is still open, a yellow lamp | 4 | Up to 150 studs away |

While copies of the thing run about, nobody can tell which one it is, so none of them is shown.

**Signs** are there for everybody. In every building a sign with somebody running hangs over the opening that leads back, in every room, and a second one beside it where there is a choice. They follow the shortest walk, also over stairs, never through a wall that can move and through a staff room only when there is no other way. They light themselves, so they work in a blackout, and they fall with the wall they hang on. The mansion and the cavern have wooden ones. Outdoors a lamp and a column of mint light stand over the capsule, signs with CAPSULE point straight there, and at the crossings of the city road signs follow the streets.

## Money

- Money from runs buys things in the office shop.
- Robux only buys gamepasses, which help or look good and never win a run. Nothing that is bought is random.
- Gear has levels and always helps. Supplies are used up. Two things, supplies or active items, come along on a run and lie in two slots of their own that take no room from loot. Another slot is for an ability, a second one opens at level 20. All of it is chosen in the inventory. Something new goes into a free slot by itself. Looks only look good, for the capsule, the office and oneself.
- **Looks open by level.** All but the first few ask for a level, from 2 to 99, and so do items, abilities and their improvements. The shop shows them from the beginning with LEVEL n. The server checks the level when somebody buys. What somebody owns stays theirs and can be worn, whatever their level.
- **Footprints** stay on the floor for 4 seconds, too short to find the way by them. **Confetti** flies when its owner arrives in the lobby and, in a run, after every finished contract. "Trails of others" in the settings hides both on other players.
- **The compass** is gear in four levels, see [finding the way](#finding-the-way).
- The five passes say SOON until they exist on Roblox.

## Active items and abilities

Bought once with game money and then owned, never for Robux. Two items and one ability come along, a second ability from level 20. Each asks for a level or a [quest](#quests) and can be improved twice, which asks for a higher level. What somebody owns stays theirs. All numbers are in [Gear.luau](../src/common/shared/Gear.luau). Nothing that they do or tip over hurts a colleague.

| Thing | Level | Price | Limit | What it does |
| --- | --- | --- | --- | --- |
| Bubble wrap (item) | 2, 9, 21 | $250, 700, 2,200 | 2, 3, 3 in a contract | Around yourself or a colleague you look at, up to 12 studs away, for 60 s. The next hit costs no health. It pops, throws them back, stuns small monsters beside them for 1.5 s and is heard 45 studs away. |
| Triple espresso (item) | 12, 20, 32 | $1,400, 2,800, 5,600 | 1, 2, 2 in a contract | After 0.9 s of drinking 15, 15 or 18 s at 1.3 times the speed without getting tired. Then 6, 5 or 4 s of yawning at 0.7, without running. Together with Overtime the faster one counts. |
| Ctrl+Z (ability) | 36, 44, 56 | $7,000, 14,000, 28,000 | every 75, 68, 60 s | After 0.6 s you stand where you were 5, 6 or 8 s ago, with the health you had then if it was more. What fell out of your pockets since and still lies there comes back, what you found stays. The undone place is heard 30 studs away. Not with the target in your arms. |
| Desk fan (item) | 14, 22, 34 | $1,700, 3,400, 6,800 | 2, 3, 3 in a contract | Stands where you look, up to 12 studs away, and blows that way for 10, 12 or 14 s, 24, 28 or 34 studs far. It pushes small monsters away, slows middle ones, moves light loot along, and carries whoever jumps into it. |
| Emergency slide (item) | 24, 32, 44 | $3,400, 6,800, 13,600 | 2, 3, 3 in a contract | A slide of up to 30, 30 or 40 studs from your feet to where you look: over a gap, up to an edge or down from one. It holds everybody for 20, 25 or 30 s. Downhill people slide, small monsters slip on it once and lie for about 2 s. |
| Going up (ability) | 22, 30, 42 | $3,000, 6,000, 12,000 | every 55, 50, 45 s | After 0.7 s a lift comes out of the floor under you, 16, 20 or 24 studs up, less under a low ceiling. It stands for 6.3 to 7.3 s and sinks in 1 s. Everybody and all loot on the 9 studs of its deck ride along. Monsters on the spot are pushed off and wait beside it. Large monsters and giants shake it for 1.6 s and then bring it down |
| Firm handshake (ability) | 38, 46, 56 | $8,000, 16,000, 32,000 | every 95, 88, 80 s | One punch after 0.95 s. Wind 60, 80 or 110 studs long and 14 wide. The first monster in front of the fist flies to its end and lies for 5 to 6 s, the others are blown aside. Walls, furniture and loot in its way go too, colleagues fly without harm. Not towards the capsule, and no monster flies closer than 16 studs to its door. |
| Company magnet (item) | 40, 48, 60 | $8,000, 16,000, 32,000 | 1, 2, 3 in a contract | After 1 s of humming it pulls up to 24 pieces of loot out of the same room, 45, 50 or 60 studs around, and they lie in a ring at your feet. Something for two comes half the way. Robots slide up to 7 studs before you and are dizzy for 4, 4.5 or 5 s, whoever has some metal about them for half of that. Suits of armour and light metal furniture come too, colleagues within 18 studs hop towards you. It is loud. |
| Glue bottle (item) | 6, 14, 26 | $600, 1,200, 2,400 | 2, 3, 4 in a contract | A puddle 9, 12 or 16 studs wide where you look, up to 30 studs away, for 25 to 35 s. Whoever walks in with feet on the floor is stuck: small monsters 4 to 6 s, large ones 2 s, colleagues and you 1.2 s. |
| Forbidden stapler scroll (item) | Quest | $11,000, 22,000, 44,000 | 1, 2, 2 in a contract | After 1.4 s giant staples nail the shadow of every monster in the same room to the floor, 24, 24 or 32 studs around. Small ones cannot leave for 6, 6 or 7 s, large ones for half of that, the target for 3 s, giants flinch for 2 s. They still see, shoot and grab. Light furniture under a staple is knocked over. Nobody is hurt, and it is very loud. |
| Fire drill (ability) | 28, 36, 48 | $4,200, 8,400, 16,800 | every 90, 80, 70 s | After 0.8 s a bell rings and it rains for 5, 6 or 7 s. Every monster within 40, 50 or 60 studs walks out of the circle and hunts nobody on the way, large ones only for 60% of that time. The target stays, giants only lose their step for 1.5 s, and a colleague who plays a monster is not affected. Fires go out and furniture that was burning is saved. The floor stays wet for 7 s, and a small monster that chases somebody over it slips once and lies for 1.3 s. |
| Hundred-hit shift (ability) | 32, 40, 52 | $6,000, 12,000, 24,000 | every 80, 72, 64 s | Needs a monster in sight within 40 studs. 4, 5 or 6 strokes go to the nearest ones in turn, and some get two when there are fewer. They only stare from the first moment on. After 1.8 s whoever uses it stands behind the last one, if there is room and a way home, otherwise where they were. After 2.45 s all hits land: monsters lie for 3, 3.5 or 4 s, large ones shorter, giants lose their step, what stands within 5 studs breaks and loose loot within 7 studs flies. Nothing can touch whoever uses it until 0.9 s after the hits, and they cannot walk. The target is not hit. Not with full arms. |
| Final deadline (ability) | Quest | $10,000, 20,000, 40,000 | 2, 2, 3 in a contract, every 100, 90, 80 s | Hold and let go, or press twice. After 0.6, 1.5 and 2.5 s the beam gets 4, 7 and 10 studs wide, and after 3.25 s it goes by itself. Whoever holds it walks at half their pace. 0.45 s after letting go it stands for 1.2 s and reaches 40 or 60 studs, at the best grade the whole map. It goes through walls, furniture, monsters and colleagues. Monsters fly 18, 26 or 34 studs and lie for 5 to 6 s, giants lose their step, loose loot is swept along, nobody is hurt. Nothing can touch whoever uses it until 0.5 s after the beam. Beside the capsule it goes out and does not count. |
| Grappling stapler (item) | 10, 19, 31 | $1,200, 2,600, 5,500 | 5, 7, 9 in a contract | 45 studs. Pulls you to a wall or onto a ledge, pulls a colleague or light loot to you, or makes a small monster stumble. |
| Inflatable boss (item) | 18, 26, 38 | $2,300, 4,600, 9,200 | 1, 2, 2 in a contract | Stands where you look, up to 20 studs away, for 7, 7.5 or 8.5 s. Hunters within 34, 40 or 46 studs leave what they do and argue with him. Then he bursts and pushes everybody within 16, 18 or 22 studs away. |
| Letter opener of legend (item) | 20, 28, 40 | $3,000, 6,000, 12,000 | 1, 2, 3 in a contract | One swing straight on, 40, 44 or 50 studs far and 12 or 13 wide. Inner walls and furniture in its way open, small monsters are blown over for 2.5 or 3 s, colleagues are pushed aside. |
| Overtime (ability) | 3, 11, 23 | $400, 1,000, 2,800 | every 45, 40, 35 s | 6 s at 1.6 times the speed without getting tired, then 4 s of panting at 0.55. |
| Paper storm (ability) | 12, 20, 32 | $1,500, 3,000, 6,000 | every 55, 50, 45 s | A flock of paper closes around you 0.6 s after the throw and hides you from every hunter and giant for 5, 6 or 7 s. |
| Personal space (ability) | 26, 34, 46 | $3,800, 7,600, 15,200 | every 70, 62, 55 s | After 0.85 s everybody within 26, 30 or 34 studs flies out of the circle. Small monsters lie for 2 to 2.5 s, large ones slide a third of the way. Loose loot flies, furniture and thin walls close by break, colleagues fly without harm. No monster flies closer than 16 studs to the door of the capsule. |
| Promotion (ability) | Quest | $15,000, 30,000, 60,000 | 1, 2, 2 in a contract, every 120, 110, 100 s | After 1 s you are six times as tall for 8, 9 or 10 s, indoors only as far as the roof allows, and then shrink for 1.5 s. Until 1.3 s after growing you stand still and nothing can touch you. Every step breaks what is under it, walls included, lays small monsters flat for 3 s, makes giants and kaijus stumble and lets loot, colleagues and the target jump without harm. Not within 30 studs of the capsule, and not where the roof leaves less than 1.8 times your height. As long as you are big there is no swapping places, no jump to a note, no Ctrl+Z and no grappling stapler for you. |
| Revolving doors (item) | 30, 38, 50 | $5,000, 10,000, 20,000 | 1, 2, 3 in a contract | One door where you look, up to 60, 70 or 80 studs away, the other in the nearest wall beside you, for 25, 30 or 35 s. Whoever walks into one comes out of the other. Small monsters come out dizzy for 1.6, 2 or 2.4 s. Loot that is blown or thrown in comes out as well. |
| Staff entrance (item) | 36, 44, 56 | $7,000, 14,000, 28,000 | 1, 1, 2 in a contract | After 2 s a door stands in front of you and another one right beside the capsule, for 10, 12 or 14 s and never longer than 5 s before closing. Everybody can go through, in both directions, loot that is blown in too. Small monsters follow and come out dizzy for 1.2, 1.6 or 2 s. When the target goes through, the door locks itself behind it. Not in the last 20 s and not within 30 studs of the capsule. |
| Immortality clause (item) | Quest | $14,000, 28,000, 56,000 | once in a run, by itself | When you would go down, everything within 12 studs stands still for a second. Then you are back up with full health, and monsters near you stumble back. Three pairs of white wings make you 20% faster for 20, 25 or 30 s, you never run out of breath and blows take half. Nothing can hurt you until you stand again. |
| Notice of termination (item) | Quest | $16,000, 32,000, 64,000 | once in a run | A form asks who has to go. Pick a kind of monster that is on duty or write its name, within 15 s. The nearest of that kind leaves after 40, 34 or 28 s and does not come back in this contract. Until then it is as dangerous as ever, and everybody sees its time over its head. Big and huge monsters and a monster somebody plays cannot be let go. A wrong name, or none, costs nothing. Nothing can hurt you while you sign. |
| Out of office (ability) | 44, 52, 64 | $11,500, 23,000, 46,000 | every 85, 78, 70 s | After 0.6 s you are only light for 4, 5 or 6 s. Nothing can hurt or hold you, monsters lose sight of you, and you walk through walls, furniture and monsters. You cannot pick up, carry or use anything, and not start it with the target, a colleague or something heavy in your arms. One light piece of loot up to 30 studs away that you look at goes along into the drawer and lies in front of you again with the next use, or where you last stood if you leave the game. Whoever stands inside something at the end is put beside it. The edge of the map and the capsule stay closed. |
| Conflict of interest (ability) | 48, 56, 68 | $14,000, 28,000, 56,000 | 2, 2, 3 in a contract, every 130, 120, 110 s | After 1.9 s a ball 9, 11 or 13 studs wide leaves your hands and rolls up to 90 studs straight on, 40 studs a second. Props, walls, roofs and loot in its way are gone, and lost loot is lost pay. Monsters are sent to the far end of the map and need 20 s to get going again, giants flinch for 6 s. Colleagues and the target are only thrown aside, without harm. Nothing can hurt you until you see with your own eyes again. It ends before the capsule and at the edge of the map. |
| Stamp of approval (ability) | 8, 17, 29 | $900, 2,000, 4,500 | every 50, 45, 38 s | Lands where you look, up to 45 studs away, 0.9 s after its shadow. Monsters lie flat for 3.5 s, colleagues bounce, loose things break. |
| Lunch break (ability) | Quest | $12,500, 25,000, 50,000 | 2, 2, 3 in a contract, every 110, 100, 90 s | After 1.5 s, colleagues, monsters and moving dangers within 32 studs of you stop for 4, 5 or 6 s. Giants and huge monsters move at a quarter of their pace. You can walk, carry and give each one a shove within 7 studs. They all land together at the end and hurt nobody. Whoever comes in later stays free. The contract clock keeps ticking. No breaks within 16 studs of the door, in the last 20 s or where two breaks would overlap. |
| Swap shift (ability) | 16, 24, 36 | $2,000, 4,000, 8,000 | every 50, 45, 38 s | You trade places with the colleague, the monster or the target you look at, up to 40, 50 or 60 studs away, 0.45 s after both are marked. The monster is dizzy for 1.2, 1.5 or 2 s, a large one half as long. |

- Uses are full again in the next contract. Leaving and coming back fills nothing up.
- **Rarity:** each has one of the six of the finds, Common to Mythic, shown with a word, a colour and one to six points. It says how special a thing is, never how often it can be used. Most abilities only have a waiting time. A strong one also has uses in each contract, and only what is far stronger than everything else counts for the whole run (Thac, 2 January 2027).
- Nothing works in the capsule, on a seat, while somebody is down, or while something else holds them. Full arms hold no item, abilities still work.
- Colleagues can be hit by all of it and it never costs them health.
- Large monsters are stunned for about a third of the time. Giants only lose their step for a second, never an attack that was announced, and not again for 6 seconds. The target lies flat for 2 seconds at most.
- The way home stays free: no stamp within 14 studs of the door, nobody is pulled away from the capsule near it or in the last 20 seconds, and every landing has room for a body and a way home on foot.
- Glue holds each of them once, until they have been out of it for 3 seconds. Ghosts, whatever flies, tunnels or walks on walls, and vehicles do not stick. A giant carries the whole puddle away on its shoe. A staple pulls a colleague out. No wind moves what lies in it, and nobody sticks in the last 20 seconds.
- The wind of a fan moves people only while they are in the air. Loot never slides into a wall, into the capsule or to where nobody can fetch it, and what lies in glue stays. A large monster that comes close kicks the fan over, a giant treads it flat. It keeps blowing when whoever put it there goes down.
- The inflatable boss needs room: he is 15, 11 or 8 studs high, as the ceiling allows, and never stands within 14 studs of the door. Up to six hunters come over, large ones for half the time. Whoever holds somebody, sleeps, flies or digs does not, nor does a colleague who plays the monster. Each of them makes him burst half a second sooner, after 3 seconds at the earliest. Giants do not talk to him, they tread on him. A stamp, the letter opener and the bang of another boss burst him at once.
- The letter opener opens three inner walls at most and stops at outer walls, rocks, the edge of the map and 14 studs from the door. What it has opened comes apart half a second after the swing. Towards the door nobody can swing it, and that costs nothing.
- The emergency slide is at least 8 studs long, needs room for a body all along, is never steeper than about 49 degrees, and both ends have a way home. It stays when whoever kicked it goes down. Large monsters with claws and giants let its air out.
- The revolving doors stand in front of walls, or on their own where there is none. Nobody comes out at the capsule or without a way home, and if the other side is blocked the door does not take them. A monster that is chasing somebody runs after them through the door. Large ones do not fit in, a giant treads both flat, and a new pair takes the place of your old one. The same one can go through again after 1.2 seconds.
- In a paper storm nobody is seen, but noise is still heard, and whatever comes down on a whole area still hits. A colleague who plays the monster sees the paper and can strike it apart. It also ends in the capsule and when something takes hold of you.
- A swap needs a free view, room for both where the other one stands, and a way home from there. Nobody brings a monster to within 16 studs of the door, and no colleague is moved away from the capsule near it or in the last 20 seconds. Giants, ghosts, whatever lives below the floor or on walls and a target behind a lock cannot be swapped. When it does not fit any more at the last moment, nobody moves and the ability is ready again at once.
- A use that is refused costs nothing.

### Quests

Common and Uncommon things open by level. Rare and Epic ones open by level or by their quest, whichever comes first, and a finished quest takes the place of the level of their improvements too. Legendary and Mythic ones have a quest and no level. All of them still cost their money, and so do improvements. The rules are in [Quests.luau](../src/common/shared/Quests.luau).

| Thing | Rarity | Quest |
| --- | --- | --- |
| Inflatable boss | Rare | Get 10 side jobs done |
| Emergency slide | Rare | Walk 5,000 metres to work |
| Swap shift | Rare | Work in 6 different places |
| Fire drill | Rare | Be home a minute early, 8 times |
| Ctrl+Z | Rare | Get hurt badly, get home, 6 times |
| Personal space | Rare | Get home without a scratch, 6 times |
| Sticky note | Rare | Write 15 words on contracts |
| Letter opener of legend | Epic | Be there when 50 things break |
| Revolving doors | Epic | Out and home again, 15 contracts |
| Company magnet | Epic | Bring home 40 finds |
| Staff entrance | Epic | Be the last one in, 10 times |
| Hundred-hit shift | Epic | Pick up 100 new finds. We count. |
| Firm handshake | Epic | Earn 40 stars from customers |
| Out of office | Epic | Be out and about for 50 minutes |
| Forbidden stapler scroll | Legendary | Get home from depth 4 or deeper, 8 times |
| Final deadline | Legendary | Contract and a side job in one go, 12 times |
| Lunch break | Legendary | Get home with under 10 seconds left, 3 times |
| Conflict of interest | Legendary | Two problems at once, and home, 8 times |
| Immortality clause | Mythic | Help 10 colleagues up. Alone: 5 close calls |
| Notice of termination | Mythic | Meet 15 different monsters. Learn their names |
| Promotion | Mythic | Get 12 HARD contracts done |

- The card in the shop shows how far somebody is. Progress counts over all runs, also lost ones, and is saved when a run ends. Each run counts once. A memo in the lobby says when one is done.
- "Home" means: on their feet outside for at least 15 seconds, back in the capsule on their own feet after a trip of at least 10 seconds, and the contract done. Sitting in the capsule or standing outside counts for nothing.
- Under 10 seconds and a minute early mean the clock of the contract when somebody comes in. Badly hurt is 50 health lost in one contract. A close call is 20 health or less and back to 70 with nobody else standing. HARD contracts begin at 6.5, BRUTAL ones count too. Somebody alone is always the last one in.
- The Extras and the story count for no quest about coming home, nor does a contract in which somebody plays the monster themselves.

### Found copies

In about three of four contracts one item or ability lies somewhere far from the capsule, rarer ones farther away. Hold the button to take it, and everybody close by hears it. The rules are in [GearFinds.luau](../src/run/shared/GearFinds.luau).

- It needs a free slot: an item slot with nothing of yours in it, or an ability slot that is open at your level. Otherwise it stays there for a colleague. Nobody can carry the same thing twice.
- In a place with lockers to hide in, which is the school, about two of five lie in one. Its light shines out, and the button of the locker says what is in it. Getting in takes it, and hides you as always. Whoever has no free slot only hides. A locker that is smashed drops it on the floor. There are not more finds because of that, only more places.
- It works once, in any contract of this run, at the grade you own or else the first. Then the slot is free again. Whatever is left goes when the run ends.
- Harder contracts have rarer ones. A Legendary one lies in about one contract of fifteen, a Mythic one never.
- It fills the page of the index, and it counts like any other use, also for what has a limit for the whole run.
- Leaving and coming back fills nothing up, and a contract that starts again has no second one. There are none in the story and in the Monster shift.

## For everybody

The game is for all ages. No blood, no gore, no gambling, no alcohol, no scares without a warning. The full list is in [all ages](ALL_AGES.md).

## Where each rule comes from

| Rule | File |
| --- | --- |
| The red pen | [Pen.luau](../src/run/shared/Pen.luau), [Rewrite.luau](../src/run/server/Rewrite.luau), [PenService.luau](../src/run/server/Services/PenService.luau), [RewriteService.luau](../src/run/server/Services/RewriteService.luau) |
| The excuse | [Excuse.luau](../src/run/shared/Excuse.luau), [ExcuseService.luau](../src/run/server/Services/ExcuseService.luau) |
| The review | [Wishes.luau](../src/run/shared/Wishes.luau), [Care.luau](../src/run/server/Care.luau), [Reviews.luau](../src/run/shared/Reviews.luau), [CareService.luau](../src/run/server/Services/CareService.luau) |
| Difficulty of every word | [Difficulty.luau](../src/run/shared/Difficulty.luau) |
| Traps | [Traps.luau](../src/run/shared/Traps.luau), [TrapPlan.luau](../src/run/server/TrapPlan.luau) |
| What a hard thing does to its job | [Toughness.luau](../src/run/shared/Toughness.luau) |
| Time, pay, levels, speed | [RunConfig.luau](../src/run/shared/RunConfig.luau) |
| Breath, and how it is heard | [GaitService.luau](../src/run/server/Services/GaitService.luau), [Breath.luau](../src/run/shared/Breath.luau) |
| Tasks | [Objectives](plans/OBJECTIVES.md) |
| Tools of the tasks | [Tools.luau](../src/run/shared/Tools.luau) |
| Driving | [Vehicles.luau](../src/run/shared/Vehicles.luau), [Tractor.luau](../src/run/shared/Tractor.luau), [Moon.luau](../src/run/shared/Moon.luau) |
| Rivers | [River.luau](../src/run/shared/River.luau), [Currents.luau](../src/run/server/Currents.luau) |
| Lava of the volcano, and of the problem | [Volcano.luau](../src/run/shared/Volcano.luau), [Problems.luau](../src/run/shared/Problems.luau) |
| Monsters on stairs and roofs | [Upstairs.luau](../src/run/server/Upstairs.luau), [Siege.luau](../src/run/server/Creatures/Siege.luau), [upper floors](plans/DECKS.md) |
| Training | [Training.luau](../src/run/shared/Training.luau), [TrainingService.luau](../src/run/server/Services/TrainingService.luau) |
| Modes | [Modes.luau](../src/common/shared/Modes.luau), [Quick.luau](../src/run/server/Quick.luau), [MonsterShift.luau](../src/run/shared/MonsterShift.luau) |
| The compass, and what the crew may know | [Compass.luau](../src/run/shared/Compass.luau), [Seeking.luau](../src/run/server/Seeking.luau), [Pings.luau](../src/run/server/Pings.luau) |
| Signs on the way back | [Signs.luau](../src/run/server/Signs.luau) |
| Side jobs, trouble, locks: how often | [Workload.luau](../src/run/shared/Workload.luau) |
| Side jobs: what they are and pay | [Jobs.luau](../src/run/shared/Jobs.luau), [SmallPrint.luau](../src/run/server/SmallPrint.luau) |
| Trouble and its shutter, locks | [Trouble.luau](../src/run/server/Trouble.luau), [Lock.luau](../src/run/server/Lock.luau) |
| Nerve and trophies | [Nerve.luau](../src/run/shared/Nerve.luau) |
| Items and all mutations | [Items.luau](../src/common/shared/Items.luau), [Mutations.luau](../src/common/shared/Mutations.luau) |
| What loot does | [LootLife.luau](../src/run/shared/LootLife.luau), [LootLifeService.luau](../src/run/server/Services/LootLifeService.luau) |
| Looks and their levels, footprints, confetti | [Shop.luau](../src/common/shared/Shop.luau) (`Shop.From`), [Flair.luau](../src/common/shared/Flair.luau) |
| Shop, passes, leaderboards, settings | [Lobby system](plans/LOBBY_SYSTEM.md) |
| Active items and abilities | [Gear.luau](../src/common/shared/Gear.luau), [GearRules.luau](../src/run/shared/GearRules.luau), [Gears](../src/run/server/Gears) |
| Quests, found copies | [Quests.luau](../src/common/shared/Quests.luau), [GearFinds.luau](../src/run/shared/GearFinds.luau) |
| What fits into which place | [Fit.luau](../src/run/shared/Fit.luau) |
| Places and problems that clash | [Meets.luau](../src/run/shared/Meets.luau) |
| Rides of the theme park | [Rides.luau](../src/run/shared/Rides.luau) |
| Who trips, and how it looks | `CreatureService.Trip` in [CreatureService.luau](../src/run/server/Services/CreatureService.luau), [Flop.luau](../src/run/client/Flop.luau) |
| What breaks | [Smash.luau](../src/run/server/Smash.luau) |
| Monsters that are huge by nature | [Huge.luau](../src/run/shared/Huge.luau), [Huge](../src/run/server/Creatures/Huge), [HugeHands](../src/run/server/HugeHands), [HugeService.luau](../src/run/server/Services/HugeService.luau) |
| Why something was decided | [Decisions](ai/DECISIONS.md) |
| Rules for the agents who build the game | [AGENTS.md](../AGENTS.md) |
| How good something has to be | [Quality gate](QUALITY_GATE.md), marks in [ratings](RATINGS.md) |
