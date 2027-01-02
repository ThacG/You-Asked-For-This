# The big update

Thac's list of 2 January 2027, after playing the newest version. It replaces the list of 1 January, which is in the Git history.

**State: running since 02 January 2027, 01:35, started with /start.** It ends with `/stop`. Everything keeps to [AGENTS.md](../../AGENTS.md).

**Order:** what players said (31 to 34), then bugs, smoother and changes (1 to 13, 21 to 25 and 28), items, abilities, levels and the shop (18, 26), Quick shift and Monster shift (27), excuse form and review (16, 17), red pen and word pairs (14, 15), huge monsters (19), the story (27), then [new words without an end](#20-new-words-without-an-end).

"Found in the code" means read, not yet tried in Studio. "Not looked into" means the cause is open.

## The list

| | What Thac saw or wants | What is known | State |
| --- | --- | --- | --- |
| **Bugs** | | | |
| 1 | The words ANOTHER RUN overlap with the crew's dots on the button | Seen in Thac's screenshot | Done, seen in Studio. Lamps for a crew of four only reckoned |
| 2 | An item in the hand disappears at once, together with the hand. Seen in the swimming pool with the alarm clocks | Not looked into | Done, seen in Studio |
| 3 | The capsule cannot be entered or left walking backwards | Not looked into | Done, both ways walked in Studio |
| 4 | The intern of the side job is invisible, only the label shows | Likely cause found in the code: the screen copies the intern before all of its parts have arrived and hides the original (walk in JobController) | Done, seen in Studio |
| 5 | Kaiju stay at one edge, seen in Candyland. They should roam, on every map | Found in the code: under the open sky giants are made to stand at the edge between two attacks (Giant.luau) | Done, seen in Studio with the kaiju, rule tests on every open map |
| 6 | Generators: no clue what to do | Found in the code: the yellow label "Target • Generators" hangs on the locked crate, which has nothing to press. The generator is a separate machine somewhere else, and nothing says so. Whether starting it works has to be played | Done, played in Studio. The marker through walls not yet seen |
| **Smoother** | | | |
| 7 | Low gravity: items should fall slowly, not hang in the air | Not looked into | Done, measured in Studio on the moon |
| 8 | Items drifting in the river or falling from the sky move in jerks | Not looked into | Done, measured on a recording: even steps, no leaps |
| 9 | Vehicles such as the moon rover: smooth driving, wheels that turn and steer, and a proper screen while driving. Look at how other games do it first | Not looked into | Done on the rover and the tractor: smooth driving, turning wheels, the screen with gas, brake, reverse and fuel, getting out. Motor sounds come with the next sound pack |
| **Changes** | | | |
| 10 | Announce when somebody presses LEAVE and when time is running out | A message for LEAVE is sent to the others today, but Thac did not notice it. Has to be impossible to miss, with sound | Done, countdown seen in Studio. The plate for LEAVE with a name not yet seen |
| 11 | Items of the objective use one of the four slots. The party stick uses none today | No bug: on 1 January tools were kept out of the slots on purpose. Thac has changed that for all of them. What needs both hands stays in both hands | Done, seen in Studio |
| 12 | The torch can always be switched on and off, not only in the dark | Found in the code: the button only exists during a blackout (MoodController) | Done, seen in Studio |
| 13 | One change to the extras | Details in the private folder on Thac's computer | Done, tried in Studio with the mouse, rule tests pass. Needs a new Capsule Run file |
| **Added on 2 January** | | | |
| 21 | The tornado looks like a problem, not like a monster. Give it an identity, such as a face | It has a small face on a band (StormController), which nobody notices. Needs a new picture, rated, before anything is built | Done: new character with a face, seen in Studio. Its index picture has to be drawn again |
| 22 | The chocolate river of Candyland carries players and items. The rivers of all other maps do nothing | Every place with flowing water or lava has to be looked at one by one. Still water stays still | Done: forest, jungle and underwater currents carry people and items. Forest and jungle seen in Studio, underwater not yet |
| 23 | Things you walk or fall through: the stairs to the second storey of a house, roofs of some houses. Forest, jungle or moon, Thac is not sure. Check collisions thoroughly, on every map | Not looked into. Needs a check that goes over every model of every place, so that it cannot come back | Done by test: every place compares models with solid parts and walks the stairs, and hunters have to reach or wait for somebody on every floor. Stairs of ranger tower, lifeguard station and research hut rebuilt. Some houses still have to be walked in Studio |
| 24 | Lava hurts for as long as somebody stands in it. It no longer moves them away. Seen in the volcano | Found in the code: 20 health and a jump to the shore (VolcanoActs). Everything else that puts people somewhere else when they touch something has to be looked at too | Done, measured in Studio: 14 health a second, nobody is moved |
| 25 | Thac gets lost a lot. Finding the way has to be easier | A compass strip below the clock, signs along the way home in every building and at the crossings of the city, a soft light over the capsule outdoors. See [game rules](../GAME_RULES.md#finding-the-way) | The signs and the light are done and seen in Studio. The compass is bought in the shop in four levels, because Thac does not want it as something everybody has |
| 28 | Monsters find a way to whoever they hunt, instead of pressing against a wall | On floors joined by stairs they did. In single houses, towers and on roofs they were planned on the ground only and waited below, see [upper floors](DECKS.md) | Done, rule tests in every place. Doors, stairs, upper floors and roofs, two at most at once. Tall ones wait outside or walk round. Searches pause and share 3 ms a step of the server. A zombie followed up the stairs and onto a roof in Studio. Big groups in Studio and two players still open. Houses are no longer safe from monsters of a person's size |
| **New** | | | |
| 14 | [The red pen](#14-the-red-pen) | Picked by Thac, designed by Claude Code | Done, written with in Studio by one player, looked at on a phone. Model and sounds finished |
| 15 | [Secret word pairs](#15-secret-word-pairs) | Picked by Thac, designed by Claude Code | Rules and code done, rule tests. All twelve pictures drawn and rated, not uploaded. None played in Studio |
| 16 | [The excuse form](#16-the-excuse-form) | Picked by Thac, who set the rules: one for the crew, once per run, a good one lets them go on | Done, played in Studio with an answer from the AI, sounds made |
| 17 | [The target writes a review](#17-the-target-writes-a-review) | Picked by Thac, designed by Claude Code. Numbers are proposals | Done, seen in Studio, sounds made |
| 18 | [Items, abilities and what levels unlock](#18-items-abilities-and-levels) | Asked for by Thac, designed by Claude Code. Numbers are proposals | All 30 built with rules, tests, models and effects, all seen in Studio, effects rated 8.6 to 9.1. The newest are Going up (8.9), Sticky note (9.0), Triple espresso (8.9), Ctrl+Z (8.9), the Company magnet (8.9), the Forbidden stapler scroll (9.0), the Staff entrance (9.0), the Fire drill (9.1), the Hundred-hit shift (9.1), the Final deadline (9.1), the Promotion (9.1), the Immortality clause (9.1), the Notice of termination (9.1), Out of office (9.1) and Conflict of interest (9.1). Overtime was made again (9.1). Tested against each other, twelve faults fixed. Icons are done, sounds are in with packs 15 and 16. Open: a round with two players, a look on a phone |
| 26 | More in the shop, and cosmetics that unlock by level like items and abilities | Asked for by Thac, see [section 18](#18-items-abilities-and-levels) | 40 looks by level, a better compass and ten decorations built with their models. Shop, compass levels, decorations, mugs, footprints and a cheer seen in Studio with one player. Waits for the upload of its models |
| 19 | [Huge monsters](#19-huge-monsters) | Asked for by Thac: the kaiju is nearly alone | All ten have rules, tests, models (9.0 or 9.1) and effects (8.8 to 9.0). Held back until the models are uploaded. Frame rate on a phone, two players and indoors still have to be measured |
| 27 | [More modes](#27-more-modes): Quick shift, Monster shift and Story | Picked by Thac on 2 January, designed by Claude Code | Quick shift and Monster shift done with one player, both need two. Story: all ten chapters built and played by one player, not rated yet |
| 29 | [Places and problems that clash](#29-places-and-problems-that-clash) | Asked by Thac on 2 January, designed by Claude Code. Two problems that spoil each other are never picked together, but a place and a problem are not compared: flood lays one flat sheet of water over the whole crater of the volcano | Built and tested: all 1,044 pairs reviewed, 28 have rules of their own, each has a line on the contract, a difficulty and an entry in the index. Own models and effects, rated 8.6 and 8.8. Seen with one player: volcano, moon, desert, sea and Arctic with their clashes. Not seen: snow in the shade of desert and beach, two players, a phone |
| 30 | [Rarity, limits, quests and finds](#30-rarity-limits-quests-and-finds) | Asked by Thac on 2 January, designed by Claude Code. Levels alone unlock items and abilities, and the strongest have no limit that fits their strength | Rarity, limits and the index page built, tested and seen in the lobby with one player. Quests and finds built and tested without Studio, not seen there yet |
| **Added on 2 January, late evening, from players** | | | |
| 31 | The screen during a run looks too basic. Redesign it | It is the old steel look from 29 December. The lobby already has the newer one: stickers, paper, thick outlines. Starts with a picture and the vault note about interface art | Built: clock, goal, crew, pockets, gear, stamina bar with breathing, all seen on five devices. The forms, the vote and the pay slip have the same look now. Rated: run screen 9.1, vote and pay slip 9.0, excuse form 8.9 |
| 32 | The tutorial is too long, boring and hardly like the real game | Replaced by [the training](../GAME_RULES.md#the-training): one real contract of about two minutes in the code of the run, with at most six short hints, a real monster and SKIP at any time. The six cardboard rooms are gone | Done, played through in Studio with one player. Phone and controller not tried. The place Tutorial needs a new file, made from the one of Capsule Run |
| 33 | The words that float over monsters and things, such as the nerves, are plain text on grey | Every floating sign draws its own box in code. They get one shared look | Built with one shared look (Sticker). Being checked in Studio, not rated yet |
| 34 | The prompts to press a key have to be translucent, like Roblox's own | They are solid ivory tags | Done: a see-through lens with ticks that light up while holding, after assets/previews/Concept_Prompt_Lens_A.png (8.8). Seen with keyboard, phone and the controller layout |
| 35 | Players on a computer or console can move and size the parts of the screen, as phone players can with their buttons | Only the thumb buttons can be moved today, and the size of text be chosen | Built: MOVE THE SCREEN in the settings, for touch, mouse and controller. Moving, size, see-through and DONE seen in Studio with the mouse, its look on a phone and with a controller too |
| 36 | Loot with interactions of its own, general loot and loot of a place, after a study of R.E.P.O., Lethal Company and Deadly Delivery | Loot of a place has one habit, the best piece of each place a catch of its own. General loot has nothing | Built: every general kind and almost every thing of a place has a habit, rule tests against a real monster and a real button. Its look is being checked in Studio. Own sounds wait as Pack18. See [loot](LOOT.md) |
| 20 | [New words](#20-new-words-without-an-end) | When nothing else is open, until `/stop`. After the theme park only while Thac is away (Thac, 2 January, 23:30) | Zoo finished, map 8.7. Cruise ship finished, map 8.8. Both held back, they wait for their uploads and were played by one player. Theme park finished, map 9.0, every ride ridden by one player, waits for its uploads |

## 14. The red pen

One red pen lies somewhere in every contract. Whoever finds it can change one word of the contract while everybody is inside it.

**Finding it**

- It lies far from the capsule, in a spot that takes some effort, and glints red from a distance. It takes one of the four slots.
- It can be handed on, dropped and stolen like any other item. It writes once and is then empty.

**Writing**

- Using it unfolds the contract in your hand. You pick a line, cross it out and write a new word. The game does not pause, so somebody should watch your back.
- There are 20 seconds. If they run out, the pen is not used up.
- It goes through the same text filter and the same search for the closest word as the form. A refused word does not use up the pen.

| Line | What happens |
| --- | --- |
| Monster | The old one is crossed out in red and gone. The new one arrives 10 seconds later, at least 60 studs from everybody |
| Problem | The old one stops at once, the new one starts 5 seconds later |
| What the contract is about | It turns into the new thing where it stands. Not while somebody carries it or while it is locked away |
| Place | Cannot be changed. Head office answers "WE ALREADY PAID THE RENT.", and the pen is not used up |

**Rules**

- The pay follows the difficulty of the new word, up and down. So an easy monster is possible, but it costs money.
- Everybody sees and hears it: the contract appears with the red line, the new word and the name of who wrote it.
- Nobody is asked before. That somebody writes KAIJU is the point.
- Not in the last 60 seconds, not in the contract of the day, because that is the same for everybody, and not in the contracts of the extras.
- It can complete a secret word pair.

**Done when** every line was changed in Studio on an indoor and an open map, alone and with two players, also with a monster that was just attacking, and nothing of the old word is left behind.

## 15. Secret word pairs

Certain two words in one contract belong together and change how the contract is played. Not a bonus on top: the rules of the two words really change.

- **12 to begin with.** Each has one new rule that can be understood without a text, and one joke.
- **Secret.** The pairs are not in this public repository. They are in the private folder on Thac's computer, are only known to the server and are added when the game is packed, like the extras.
- **The moment:** the contract is printed as usual, then the two words are circled in red and stamped "HEAD OFFICE ADVISED AGAINST THIS."
- **Collecting:** the index gets a page "STRANGE PAIRS" with 12 dark cards. A found pair shows its two words and a picture, and gives experience like any other new entry. Nothing tells players which pairs exist.
- It does not matter whether the crew, the dice or the red pen wrote the words. At most one pair works in a contract. Not in the contract of the day.
- The pay stays what the difficulty of the words says, so nobody who does not know a pair earns less.
- Every pair keeps to [all ages](../ALL_AGES.md) and gets its picture, its rating and its own test.

**Done when** all 12 were played to the end in Studio, and a contract with only one of the two words is unchanged.

## 16. The excuse form

After a failed contract the crew writes "WE FAILED BECAUSE OF ___ AND ___." If the boss accepts it, the run does not end.

| | What happens |
| --- | --- |
| **Accepted** | The crew chooses as after any contract: deeper, or back to the lobby. They keep everything they found. Only the pay of the failed contract is gone |
| **Refused** | The run ends as it does today |

- **One excuse for the whole crew, once per run** (Thac). There is no daily limit. The second failure of a run ends it without a form.
- **Writing:** 20 seconds, up to three words in each blank. Two people of the crew write half each and do not see the other half. Alone you write both. The text filter goes first.

**What counts as good:** up to five stamps. Four are needed, and the boss shows what each one is for.

| Stamps | For | Who decides |
| --- | --- | --- |
| 1 | Something was written in both blanks | The server |
| 1 | It fits: a word names the monster, the place, the problem, the target or something that really happened | The server |
| 1 | It is new: nobody aboard has used it in their last 20 excuses | The server |
| 0 to 2 | It is funny: absurd, and the two halves go together | The AI |

- **No dice.** The same excuse always gets the same answer, so a great one never fails by bad luck. So every accepted excuse is at least a little funny. One that does not fit, or is not new, has to be very funny.
- **The AI only gives 0, 1 or 2** and never writes a word that players see. The boss answers with lines we wrote. If it does not answer within 3 seconds, it counts as 1.
- An empty form or a refused word gets no stamp for that blank. Typing orders to the AI cannot touch the other three stamps.

**Done when** 50 test excuses, good, lazy and cheating ones, are judged as a person would, it works without the AI, and a crew of two went deeper after an accepted one without losing an item.

## 17. The target writes a review

Once the contract is won, whatever was brought home rates the crew with one to five stars. It stands on the receipt with one or two sentences.

**No AI.** The server counts what really happened, so players can learn what it likes.

| | Stars |
| --- | --- |
| Begins with | 3 |
| Carried home without being dropped once | +1 |
| Its own wish fulfilled | +1 |
| Dropped or thrown three times or more | -1 |
| Hit by a monster, a trap or a colleague while carried | -1 |

- It never goes below 1 or above 5.
- **Every target has one wish** that fits it: the chicken hates running, the pizza wants to be home before it is cold, the piano wants no stairs, the diamond wants to be looked at. The wish is not told before, but it grumbles or cheers on the way, so attentive players find out. Once found, it stands in the index.
- **The tip** is 0, 0, 5, 10 or 20% of the pay. There is never a fine.
- **The text** is put together from lines we wrote, after the best and the worst moment: "Two stars. Was dropped in a river. Twice. The one with the hat apologised."
- Contracts without something to carry get their review from the customer, by time, damage and noise.
- The profile shows the average, and the funniest reviews can hang in the office.

**Done when** every target has its wish and lines, and a careful and a careless round give clearly different reviews.

## 18. Items, abilities and levels

Everything here works in a run, on monsters, loot, the map and colleagues. Friendly fire is allowed and never costs health, as [decided](../ai/DECISIONS.md).

**How it works**

- An item or ability is **bought once with game money and then owned.** The shop shows it from the beginning with the level it needs, so there is something to look forward to.
- Two items and one ability go into a run, a second ability from level 20. They are chosen in the inventory, as built.
- Items have a number of uses in each contract and are full again in the next. Abilities have a waiting time.
- Each can be improved twice, for money and at a higher level: more uses, longer, wider. The improvement also changes its look.
- Never for Robux. No contract needs one of them, and every place stays open for everybody.

| Level | Item | What it does |
| --- | --- | --- |
| 2 | Bubble wrap | Done, seen in Studio |
| 6 | Glue bottle | A puddle that holds whatever steps in: monsters, loot, colleagues |
| 10 | Grappling stapler | Shoots a chain of paper clips. Pulls you to a wall or a ledge, and light things or colleagues to you |
| 14 | Desk fan | Built with its model. Stands where you put it and blows everything away: loot, smoke, small monsters, people who jump |
| 18 | Inflatable boss | Blows itself up where you throw it. Monsters argue with it, then it bursts and pushes everything away |
| 24 | Emergency slide | Unrolls 30 studs as a bridge, a ramp or a slide from one floor to the next |
| 30 | Revolving doors | Two doors for two walls. In through one, out of the other, monsters too |
| 12 | Triple espresso (anime) | Built. 15 seconds of endless breath and 30% more speed, then a crash: slow and yawning for 6 seconds |
| 36 | Staff entrance (anime) | Built. A door falls down in front of you and opens beside the capsule, for 10 to 14 seconds, for everybody |
| Quest | Immortality clause (anime) | Built. Signs itself when you go down: you are up again at once and stronger for 30 seconds. Once in a run |
| Quest | Notice of termination (anime, Mythic) | Built. Write the name of a kind of monster on the form. 40 seconds later one of them packs its box and goes home for good. Big ones are immune. Once in a run |
| 40 | Company magnet | Built. Pulls loot from the whole room, and every robot and suit of armour with it |
| 20 | Letter opener of legend (anime) | A glowing blade for one swing: a crescent of light flies through the room, cuts walls and throws everything in its way |
| Quest | Forbidden stapler scroll (anime) | Built. Unroll it, it signs itself on the floor, and staples as large as doors nail down the shadow of every monster around |

| Level | Ability | What it does |
| --- | --- | --- |
| 3 | Overtime | Six seconds of running like mad, then four of panting |
| 8 | Stamp of approval | A house-sized stamp falls where you look. Monsters lie flat, colleagues bounce |
| 12 | Paper storm | Paper whirls around you, and nobody sees who is inside |
| 16 | Swap shift | Built. You and whoever you look at trade places, monster or colleague. Never into something solid |
| 22 | Going up | A lift shoots out of the floor under you and carries whoever stands on it |
| 28 | Fire drill | Built. Bells and sprinklers. Every monster around leaves the building, and the floor is wet |
| 36 | Ctrl+Z | Built. You are back where you were five to eight seconds ago, with the health you had then |
| 32 | Hundred-hit shift (anime) | Built. You blink from monster to monster with afterimages, and all the hits land at once at the end |
| Quest | Final deadline (anime) | Built. Charge a ball of crumpled forms between your hands, the longer the bigger, and let go: a beam that goes through walls, at the best grade through the whole map |
| Quest | Lunch break (anime) | Wished for by Thac. Time stands still within 45 studs for 4 to 6 seconds, everything turns steel blue and ivory, and only you move |
| 26 | Personal space (anime) | A shove in all directions. Everything around you flies away, colleagues too |
| 34 | Sticky note (anime) | Built. Stick up to three notes on walls, loot or colleagues, and be there in a blink |
| 38 | Firm handshake (anime) | One punch. It blows a tunnel of wind through the whole street |
| 44 | Out of office (anime) | You are not really there: through walls and through monsters. One thing can be filed away and taken out again later |
| Quest | Conflict of interest (anime) | Orange power in one hand and blue in the other are pressed together. What the violet ball touches is gone, expensive loot too |
| Quest | Promotion | Built. For eight seconds you are a giant. Walls break, and you can push a kaiju |

**They act on loot, props and the map as monsters do (Thac, 2 January 2027)**

- Everything with force goes through the same breaking and pushing as the monsters. The ground, the edge of the map and the surroundings of the capsule stay, and the target is thrown but never destroyed.
- Today only the letter opener opens walls, stamp and boss break loose things, fan and stapler move loot. **Still to add to the finished ones:** glue holds loot and props, fan and paper storm blow light props about, the stamp breaks furniture and thin upper floors, the revolving doors take loot and thrown things through, a loaded slide carries loot down.
- Running, bubble wrap and swap shift stay without force.

**More in the shop, by level (Thac, 2 January 2027)**

- There is a lot more to spend money on, and **every kind of thing unlocks by level**, looks included: suits, hats, trails, lamps for the helmet, mugs, stamps, capsule decorations, ways of celebrating, name plates.
- Something new can be had at nearly every level. Not yet reached things are shown greyed out with their level, never hidden.
- Each has a picture and a model of at least 8, and is visible to the others during a run.
- Looks never help in a contract. What somebody already owns stays theirs, whatever their level.

**How it is made**

- Each item gets a picture and a model of at least 8, held in both views, with its own animation.
- **The effects are the main thing (Thac, 2 January 2027): of extremely high quality, the abilities above all.** They aim at 9 and go in with no less than 8.5. The measure is what [KlerBuilds](https://www.youtube.com/@KlerBuilds) makes with Flare. Anime style is welcome.
- Each ability gets its brief, picture and effect with Flare 2.0 as in the [VFX workflow](../VFX_WORKFLOW.md), and a version for reduced effects. Items get one wherever it makes them better.
- Every one has its sounds, its tests and its card in the shop and inventory.
- The server decides hit, distance, waiting time and ownership. Nothing may close the way home, push the target out of reach or break a contract.
- **Levels that bring nothing special today** get one of these, spread from level 2 to 50 and closest together at the beginning. Shop, level bar and the screen for a new level show what comes next. The numbers go into [progression](PROGRESSION.md).
- First bubble wrap, stapler, Overtime and the stamp, complete and played. What is not fun is changed before the next four.

**Done when** all 21 were used in a contract in Studio against a monster, a colleague and a giant, each passes the gate, and a new player reaches the first item within the first hour.

## 19. Huge monsters

**No giant versions of something the game already has (Thac, 2 January 2027).** So no kraken beside the octopus, no giant robot and no giant duck.

As big as the kaiju or bigger. Each breaks the map in its own way, roams instead of standing at one edge (point 5), is announced, and can be outwitted by a crew on foot.

| Monster | What only it does |
| --- | --- |
| Sandworm | Travels under the ground. You see the hill coming, then it bursts out and swallows a house. Standing still saves you |
| Stone colossus | Looks like part of the landscape until somebody climbs on it. Its back is the safest place, and there is loot |
| Cyclops | One eye. Dazzle it and it throws houses at whatever it hears |
| Hydra | Several heads that quarrel. Get two to want the same thing |
| Sky whale | Swims through the air and sucks in whole roofs. Inside is a room with everything it ate |
| Giant centipede | Runs over walls and roofs, and its body is a wall that moves |
| Carnivorous plant | Grows out of one spot and through the whole map. Its vines grab, its flowers sleep when it is dark |
| Walking volcano | Every step leaves a burning lake, and it has to sit down when it has thrown up |
| Jellyfish of the sky | Hangs over the map like a lamp. Its threads carry you up, and from up there you see everything |
| Haunted house on legs | It is the house you wanted to hide in |

- Indoors they reach in from outside, as the kaiju does.
- Each needs its word, difficulty, picture, model, animation, sounds, index entry, a trophy and tests. Landmark limit of 20,000 triangles.
- **Done when** each was played on an open map and indoors at a steady frame rate.

## 27. More modes

Thac picked Quick shift, Monster shift and Story on 2 January 2027. What exists today is called **Endless**. Overtime, Inside job and Rival crews were proposed as well and not picked.

**For all modes**

- The leader picks the mode on the party panel, and everybody sees it above the pad. Endless is the usual one.
- Level, money, items, abilities and index are shared. Every mode pays money and experience for the time it takes, so none is the clever way to earn.
- The mode travels with the run, so that somebody who comes back lands in the right one. A mode is data and hooks around the run that exists, never a second run.

### Quick shift

One contract, 5 to 8 minutes from seat to result. For phones, new players and short breaks.

- No form. Head office has written three contracts, easy, medium and hard, and the crew votes in 10 seconds. Every one is made from words that fit together and that were played.
- Small maps only, and the clock is never above 6 minutes. No going deeper.
- It pays like a contract at depth 1, 2 or 3. Afterwards: ANOTHER SHIFT with three new ones, or LOBBY.
- From the seat to the open door it takes at most 30 seconds.

### Monster shift

2 to 4 players. One of them is the monster, the others do the contract. Everybody is the monster once.

- **A round** is one contract of 4 minutes. The crew wins when it delivers and leaves. The monster scores for every catch and for every second the target is not aboard.
- **The monster** picks one of three that are dealt, such as dinosaur, ghost, clown, werewolf or chef. Later more. It plays in third person, with the monster's own pace, attack and sound, and with one special move that has a waiting time.
- **What it sees:** noise. Running, doors and dropped things show as rings through walls, and whoever sneaks is invisible to it. So it hunts with its ears, and hiding works.
- **Fair:** it starts 20 seconds later, cannot come within 30 studs of the capsule door for longer than 5 seconds, and never stands over somebody who is down. Caught players are back after 15 seconds, or sooner when a colleague helps.
- **The end** after everybody's turn: points, a winner, a title such as MONSTER OF THE MONTH, and pay for everybody.
- With 2 players it is a duel, and the crew's player gets one of the interns as a helper.

**Done when** all five monsters were played against by real or simulated players, indoors and outdoors, without lag in the attack and without anybody being caught at the door.

### Story

About 10 chapters of 10 to 15 minutes for 1 to 4 players, with films, saved progress and an ending.

- Every chapter has one rule that exists nowhere else, its own goal, and is a fixed map with a fixed monster, not a random one.
- Chapters open one after another, and each opens for everybody who was in the crew. They can be played again.
- Each brings money, experience and something to wear that exists nowhere else. Nothing in Endless needs it.
- **What happens in it, the titles of the chapters and its texts are never written down in this repository.** They lie with the other extras in the private folder, and the game builds and runs without them.

## 29. Places and problems that clash

A word is never refused. Where a problem and a place contradict each other in real life, they meet, and that is the joke and the rule.

| Problem | Place | What happens |
| --- | --- | --- |
| Flood | Volcano | Water runs down the terraces. Where it meets lava it turns to steam that hides everybody, and the lava hardens into black stones that hold for 8 seconds |
| Flood | Moon | The water floats about in large balls. Going through one makes you slow and wet |
| Flood | Underwater | It is wet already: currents in a new direction every 20 seconds |
| Flood | Desert | The sand drinks it. Mud holes that slow you down, and flowers |
| Snow | Volcano | Grey ash falls. Snow lies only on the terraces far from the lava and melts as the lava climbs |
| Snow | Desert, beach | It melts in the sun and stays in the shade |
| The floor is lava | Underwater, pool, cruise ship | Puddles hiss and harden after 4 instead of 11 seconds, with bubbles rising |
| The floor is lava | Arctic | Each puddle melts a hole that stays as cold water |

Every pair gets a line on the contract that says so, its difficulty follows the mixture, and a test goes through all places with all problems and names those nobody has thought about.

## 20. New words without an end

Only when nothing above is open. First what was begun, then new things.

1. The zoo and the cruise ship, see below
2. Words that real players typed and the game does not know, as soon as that count is on
3. Theme park and western town, then stadium, library, cinema, toy shop, subway, skyscraper, restaurant
4. Further monsters, objectives, things to catch and problems, each with something only it does

After every five new things the weakest old one is improved.

## 30. Rarity, limits, quests and finds

Thac's idea of 2 January 2027: strong things need limits, not everything should come from levels alone, and some things could be found in the game. This is the proposal, Thac may still change it.

**Decided by Thac on 2 January 2027:** abilities have a rarity like items do, but the rarity of an ability says nothing about how often it can be used. Each ability gets its own limit by how strong it is: most have a waiting time alone, strong ones also a number of uses in each contract, and only an extremely strong one is limited for the whole run. A Mythic ability with nothing but a waiting time is fine. The uses in the table are for items.

Already so: an item is bought once and then owned, nobody collects several of one. Items have uses in each contract, abilities a waiting time of 20 seconds to about two minutes.

**Built on 2 January 2027:** rarity for all thirty and the three kinds of limit, in rules, slots, shop and inventory. The six rarities of the finds are used, so nobody learns a second scale. `Gear.Rarity` and the grades in Gear.luau have the numbers.

| Rarity | How to get it | Examples |
| --- | --- | --- |
| Common, Uncommon | Level and money | Bubble wrap, Triple espresso, Overtime, Stamp |
| Rare, Epic | Level and money, or a quest instead of the level | Inflatable boss, Sticky note, Revolving doors |
| Legendary | A quest, then money | Lunch break, Conflict of interest, Stapler scroll |
| Mythic | A quest without any level | Promotion, Immortality clause, Notice of termination |

Counted for a whole run: only Immortality clause and Notice of termination, once each. Uses in each contract besides the waiting time: Lunch break, Final deadline, Conflict of interest and Promotion. All other abilities have a waiting time alone.

- **Shown** with a word, a shape and a colour, never with colour alone. The colours of warnings keep their meaning.
- **Finds:** single copies lie on the maps, in lockers and behind detours, rarer ones in harder contracts. They take a free slot, work once and are gone when the run ends. So everybody can try something strong before owning it, and nobody collects a stock. One find in most contracts, a Legendary in about one of fifteen, a Mythic never. A found copy counts towards the limit of its rarity.
- **Quests** ask for things that happen while playing well, one or two evenings long, and can all be done alone. They count over several runs, the progress stands on the card in the shop. Examples: Lunch break, get home with less than ten seconds left, three times. Staff entrance, be the last one into the capsule ten times. Immortality clause, help a colleague up ten times, or alone get up from your last health five times.
- **Never both** a high level and a quest for the same thing. What somebody owns already stays theirs.
- **Never for Robux**, no random boxes, no quest that wants friends, money or daily visits.
- **Index (Thac, 2 January 2027: everything new is in it):** items and abilities get a page of their own, filled by owning, finding or using one. Places and problems that clash (point 29) get entries too, once seen. Places, monsters, catches, objectives, problems, secrets and strange pairs are in it already, new ones come by themselves.
- The server counts uses, finds and quests. Coming back into a run does not fill them up again.

**Quests, built on 2 January 2027:** 21 of them, one for each thing from Rare up, in [Quests.luau](../../src/common/shared/Quests.luau) and the [game rules](../GAME_RULES.md#quests). Tested without Studio, **not seen in Studio yet**: the card with its bar, the veil over cards and the line in the memo. To look at them there, set the Workspace attribute DevQuests, such as `LunchBreak:2,Promotion:12`.

- A Mythic thing costs its money after the quest, like a Legendary one. The table above only names the quest, so Thac may make the first grade a present.
- Whoever owns something already can improve it without its quest.

**Finds, built on 2 January 2027:** one copy in three of four contracts, a Legendary in about one of fifteen, never a Mythic, see [found copies](../GAME_RULES.md#found-copies). GearFinds has the rules, GearFindService lays it down, GearService lends it out, GearFindController draws it. Tested without Studio, **not seen in Studio yet**: where it lies, the model or the card with its light, the button and the slip. To look at one, set the Workspace attribute DevGearFind to its id, such as `LunchBreak`, or `Off`.

- They lie on the floor in the far part of a map. In the school two of five lie in a locker (`Finds.Stowed`): whoever gets in has it, and a smashed locker drops it. Tested without Studio. To look at one, set DevGearFind to `LunchBreak:Locker` and write SCHOOL.
- Taking one is heard, with sounds the game had already: RewardPop1 to 3, FindEpic, FindLegendary.

Order: limits, rarity, the page of the index, quests and finds are done. All of it still has to be seen in Studio.

## Ideas, waiting for Thac's choice

Not decided: a fifth blank with a rule (NOBODY MAY ___), things of lost crews that turn up for others, and contracts forwarded to friends. Hiring monsters for the office was designed and then put aside by Thac, it is in the Git history.

## Paused from the last list

They go on with point 20, when everything else is done.

- **Zoo and cruise ship:** finished on 2 January 2027, they wait for their uploads.
- **Theme park:** finished on 3 January 2027, map 9.0. Models and Pack17 wait for their upload.
- **Western town:** an idea and one picture.

## Extras

Secrets, so there are no details here: this repository is public. The plan is on Thac's computer in assets/.local/Lore, which Git ignores. **Nothing from that folder is ever committed**, not in code, docs, tests, commit messages or file names. The game builds and runs without it.

## Waiting for Thac

- Upload Pack17 and Pack18
- Nothing else until everything is finished: Thac publishes nothing and plays no test with two people before that. Then new files of Tutorial, Capsule Run and Lobby go online together, see [tester release](../TESTER_RELEASE.md), and the servers are restarted
- After that, play together: Monster shift, Quick shift and the red pen need two real players
