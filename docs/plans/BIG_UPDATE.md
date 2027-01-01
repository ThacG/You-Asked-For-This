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

## Ideas, waiting for Thac's choice

None of these is decided. The eight from the first round that Thac did not pick are in the Git history.

| | Idea | What happens |
| --- | --- | --- |
| A | The excuse form | After a failed contract the crew fills in "We failed because of ___ and ___". The boss reads it out and judges it. A good excuse saves a part of what was lost |
| B | A fifth blank: the rule | "NOBODY MAY ___": jump, run, look back, stand still, be alone. Who breaks it sets off an alarm, and everybody sees who it was |
| C | The target writes a review | The chicken rates the crew with one to five stars: how often it was dropped, bumped, scared or left alone. The stars are a tip |
| D | Lost crews | What a failed crew left behind lies in the same place for another crew later, with their names on it and a note chosen from set phrases |
| E | Hire the monster | Under hard conditions the crew can bring the monster home. It then works in their office, badly |
| F | Forward to a colleague | A crew sends its finished contract to friends, made worse by one word. Who beats it gets paid, and so does the sender |

## Paused from the last list

Not part of this list. Goes on only when Thac says so.

- **Zoo:** rules and map exist, 8 of 32 models are built, none is rated.
- **Cruise ship:** pictures, six items and a [building plan](MORE_WORDS.md#cruise-ship-in-detail).
- **Theme park and western town:** an idea and one picture each.

## Extras

Secrets, so there are no details here: this repository is public. The plan is on Thac's computer in assets/.local/Lore, which Git ignores. **Nothing from that folder is ever committed**, not in code, docs, tests, commit messages or file names. The game builds and runs without it.
