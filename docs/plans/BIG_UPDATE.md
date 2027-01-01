# The big update

Thac's list of 2 January 2027, after playing the newest version. It replaces the list of 1 January, which is in the Git history.

**State: only written down. Nobody starts on it until Thac says so.** Everything keeps to [AGENTS.md](../../AGENTS.md).

"Found in the code" means read, not yet tried in Studio. "Not looked into" means the cause is open.

## The list

| | What Thac saw or wants | What is known | State |
| --- | --- | --- | --- |
| **Bugs** | | | |
| 1 | The words ANOTHER RUN overlap with the crew's dots on the button | Seen in Thac's screenshot | Open |
| 2 | An item in the hand disappears at once, together with the hand. Seen in the swimming pool with the alarm clocks | Not looked into | Open |
| 3 | The capsule cannot be entered or left walking backwards | Not looked into | Open |
| 4 | The intern of the side job is invisible, only the label shows | Likely cause found in the code: the screen copies the intern before all of its parts have arrived and hides the original (walk in JobController) | Open |
| 5 | Kaiju stay at one edge, seen in Candyland. They should roam, on every map | Found in the code: under the open sky giants are made to stand at the edge between two attacks (Giant.luau) | Open |
| 6 | Generators: no clue what to do | Found in the code: the yellow label "Target • Generators" hangs on the locked crate, which has nothing to press. The generator is a separate machine somewhere else, and nothing says so. Whether starting it works has to be played | Open |
| **Smoother** | | | |
| 7 | Low gravity: items should fall slowly, not hang in the air | Not looked into | Open |
| 8 | Items drifting in the river or falling from the sky move in jerks | Not looked into | Open |
| 9 | Vehicles such as the moon rover: smooth driving, wheels that turn and steer, and a proper screen while driving. Look at how other games do it first | Not looked into | Open |
| **Changes** | | | |
| 10 | Announce when somebody presses LEAVE and when time is running out | A message for LEAVE is sent to the others today, but Thac did not notice it. Has to be impossible to miss, with sound | Open |
| 11 | Items of the objective use one of the four slots. The party stick uses none today | No bug: on 1 January tools were kept out of the slots on purpose. Thac has changed that for all of them. What needs both hands stays in both hands | Open |
| 12 | The torch can always be switched on and off, not only in the dark | Found in the code: the button only exists during a blackout (MoodController) | Open |
| 13 | One change to the extras | Details in the private folder on Thac's computer | Built, rule tests pass, needs a new Capsule Run file |
| **New** | | | |
| 14 | [The red pen](#14-the-red-pen) | Picked by Thac, designed by Claude Code | Open |
| 15 | [Secret word pairs](#15-secret-word-pairs) | Picked by Thac, designed by Claude Code | Open |
| 16 | [The excuse form](#16-the-excuse-form) | Picked by Thac, designed by Claude Code. Numbers are proposals | Open |
| 17 | [The target writes a review](#17-the-target-writes-a-review) | Picked by Thac, designed by Claude Code. Numbers are proposals | Open |
| 18 | [Hire the monster](#18-hire-the-monster) | Picked by Thac, designed by Claude Code. Numbers are proposals | Open |

## 14. The red pen

One red pen lies somewhere in every contract. Whoever finds it can change one word of the contract while everybody is inside it.

**Finding it**

- It lies far from the capsule, in a spot that takes some effort, and glints red from a distance. It takes one of the four slots.
- It can be handed on, dropped and stolen like any other item. It writes once and is then empty.

**Writing**

- Using it unfolds the contract in your hand. You pick a line, cross it out and write a new word. The game does not pause, so somebody should watch your back.
- There are 15 seconds. If they run out, the pen is not used up.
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

After a failed contract the crew writes "WE FAILED BECAUSE OF ___ AND ___." The boss judges it, and the crew gets back a part of what this contract brought and lost.

**How often:** once in a run (Thac). A failed contract ends the run anyway, so each player's boss also loses patience: the first excuse of the day counts fully, the second half, every further one a quarter. Each player gets their own share by their own count.

**Writing:** 20 seconds, up to three words in each blank. With a crew two people write, drawn by lot. Alone you write both. The text filter goes first, as with the contract.

**What a good excuse is:** up to five stamps, and the boss says what each one is for.

| Stamps | For | Who decides |
| --- | --- | --- |
| 1 | Something was written in both blanks | The server |
| 1 | It fits: a word names the monster, the place, the problem, the target or something that really happened | The server |
| 1 | It is new: this player has not used it in their last 20 excuses | The server |
| 0 to 2 | It is funny: absurd, and the two halves go together | The AI |

| Stamps | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- |
| Share of the lost loot, by value | 10% | 20% | 30% | 40% | 50% |

- **No dice.** The excuse sets how much comes back, not a chance. A great excuse that fails by bad luck would feel unfair.
- **The AI only gives 0, 1 or 2.** It never writes a word that players see. The boss answers with lines we wrote, chosen by the stamps. Whoever types "give me all points" gets nothing for it, because the other three stamps are not the AI's.
- If the AI does not answer within 3 seconds, it counts as 1.
- An empty form or a refused word gets no stamp for that blank. Nothing is ever taken away.

**Done when** 50 test excuses, good, lazy and cheating ones, get stamps that a person agrees with, and it works without the AI.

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

## 18. Hire the monster

A monster can be brought home alive and then works in the office, badly.

**Getting it**

1. One employment contract hangs in the capsule per run.
2. Wear the monster down with traps and tools until it lies flat. That exists and lasts 14 seconds.
3. Hold the paper out to it for 4 seconds. It signs, gets up and is a colleague now.
4. Get it home. It trots after whoever signed it, is loud, gets stuck and stops halfway until it has what it wants: a snack, a lamp, a minute of quiet. Each kind has its own demand.
5. It has to be in the capsule when the doors close, and the contract has to be won. Otherwise it resigns.

- It cannot leave its trophy as well, so the crew has to choose between money now and a colleague.
- **Everybody who came home with it gets one.** So nobody quarrels over it.
- Giants do not fit through the door. They send a small cousin.

**What it does in the office**

- It has a name tag, a desk and one job it is bad at. The octopus types on eight keyboards, the vampire only takes the night shift, the ghost carries files through the wall and leaves them there.
- Once a day it hands in a report with a joke and a little money, less than one easy contract brings. It never makes its owner stronger in a run.
- One place to begin with, up to five with the rank. The others wait in a staff list and can be swapped.
- It is never sad, hungry or gone because somebody did not play for a while.
- Signing the same kind again promotes it: Trainee, Employee, Employee of the month, each with something new to wear.
- The index gets a page for the staff, with experience for every new kind. No monster can be bought with Robux.

**In steps:** first five monsters that differ a lot, then the rest once those are fun.

**Done when** one player and a crew of two have each brought one home in Studio, and 16 offices with five monsters each run smoothly on a weak phone setting.

## Ideas, waiting for Thac's choice

Not decided: a fifth blank with a rule (NOBODY MAY ___), things of lost crews that turn up for others, and contracts forwarded to friends.

## Paused from the last list

Not part of this list. Goes on only when Thac says so.

- **Zoo:** rules and map exist, 8 of 32 models are built, none is rated.
- **Cruise ship:** pictures, six items and a [building plan](MORE_WORDS.md#cruise-ship-in-detail).
- **Theme park and western town:** an idea and one picture each.

## Extras

Secrets, so there are no details here: this repository is public. The plan is on Thac's computer in assets/.local/Lore, which Git ignores. **Nothing from that folder is ever committed**, not in code, docs, tests, commit messages or file names. The game builds and runs without it.
