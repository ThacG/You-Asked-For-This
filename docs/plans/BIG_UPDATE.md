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

## Ideas, waiting for Thac's choice

None of these is decided.

| | Idea | What happens |
| --- | --- | --- |
| A | Throw your colleagues | Pick up a teammate and throw them over a gap, onto a shelf or at a monster. No damage |
| B | The red pen | One pen is hidden on each map. Whoever finds it crosses out one word of the contract and writes a new one, and it changes on the spot |
| C | Secret orders | Everybody gets a private, silly order, such as "make somebody drop something". Revealed on the receipt |
| D | The boss calls | A phone rings in the middle of a contract. Whoever answers gets an order for all: nobody moves, everybody jumps, bring me a mug. Ignoring it has a funny result |
| E | Chain reactions | Things set each other off: a shelf tips the next one, a gas bottle flies through a wall, sprinklers make the floor slippery |
| F | Monsters meet each other | Two monsters chase, scare or fight each other, and the crew can lure one into the other |
| G | Bad landings | Sometimes the capsule lands tilted, on a roof, or loses a door that has to be fetched |
| H | Secret word pairs | Certain words together make something special that no single word does |
| I | Vehicles for the whole crew | One steers, one brakes, one holds the load. A shopping cart, a forklift, a bed on wheels |
| J | Blooper of the day | After the contract everybody watches the funniest ten seconds again, in slow motion |

## Paused from the last list

Not part of this list. Goes on only when Thac says so.

- **Zoo:** rules and map exist, 8 of 32 models are built, none is rated.
- **Cruise ship:** pictures, six items and a [building plan](MORE_WORDS.md#cruise-ship-in-detail).
- **Theme park and western town:** an idea and one picture each.

## Extras

Secrets, so there are no details here: this repository is public. The plan is on Thac's computer in assets/.local/Lore, which Git ignores. **Nothing from that folder is ever committed**, not in code, docs, tests, commit messages or file names. The game builds and runs without it.
