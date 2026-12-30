# More to do in a contract

Thac on 30 December 2026: the game is far too easy. Beyond loot and the main job there is hardly anything to do. Wanted: side quests, loot that belongs to a place, and a way to hunt the hunter for a reward.

**Goal:** in a contract of 4 to 6 minutes a crew always has more worth doing than time to do it. Four players split up because it pays, and meet again because it gets dangerous.

**Status:** designed. Each part says what is built.

## A contract from start to end

| Part | What happens | Share of the time |
| --- | --- | --- |
| Arrive | The doors open. The small print shows three side jobs. The target is locked away. | 10% |
| Work | Open the lock, do side jobs, collect loot, find tools, wear the hunter down | 55% |
| Catch | The lock opens, the target runs. Only now can it be caught, with its own trick. | 15% |
| Race home | Everything wakes up. The way back is worse than the way there. | 20% |

## 1. The lock: the main job in steps

Until now somebody could catch the target in 15 seconds. Now head office keeps it in a crate, and the crate has to be opened first. The seed picks one kind that fits the place.

| Lock | What the crew does |
| --- | --- |
| Keycards | Find two of three cards. One hangs on the back of a hunter, taken by sneaking up or by knocking it down. |
| Generators | Start two generators in different rooms. Each needs holding for four seconds and is loud. |
| Code | Three numbers are written around the place. The crate shows which symbol comes first. |
| Weight | Bring loot worth a given amount and leave it on the scale until the crate opens. It is given back. |
| Bait | It is not in a crate. It hides, and only comes out for something it likes, which has to be found and laid out. |

One player needs fewer pieces than four. The crate can be seen from far away, and its light turns from red to yellow to mint.

## 2. Small print: side jobs

Three per contract, shown on the capsule's screen and in the HUD. Each pays extra, and all three together pay a bonus on top. The seed picks what fits the place and the monster, never the same three twice in a row.

| Job | What to do | What makes it tense |
| --- | --- | --- |
| Evidence | Photograph the monster while it is angry, from close by | It has to see you |
| Lost intern | Find the intern and bring them to the capsule | They follow slowly, panic and scream |
| Maintenance | Repair three broken machines | Each one makes noise |
| Safe | Open the safe. The numbers are hidden in the place. | The safe rings when a number is wrong |
| Fragile | Carry a parcel to its room without running, jumping or being hit | Slow, in the open |
| Inventory | Find five company ducks | They are in the worst spots |
| Delivery | Put up the company flag in the room farthest away | The way back |
| Clean record | Nobody goes down | Everybody has to be careful |
| Early bird | All aboard with a minute left | Leave loot behind |
| Feeding time | Give the monster its favourite snack | Within reach of it |

## 3. Hunt the hunter

Every monster has nerve. Traps, falling shelves, taxis, cannons, catapults and tools wear it down, twice as much right after it missed. After 12 seconds of peace it recovers slowly.

- At zero it collapses for 14 seconds and drops its **trophy**, which only this monster has. Trophies are the best loot of a contract.
- Then it gets up angrier than before. A second time takes half as much nerve again, and pays less.
- Every monster has one weakness that counts double and one thing it laughs about. Finding out which is part of the fun, and the tips hint at it.
- Never needed to finish a contract. It costs time, tools and usually health.

## 4. Tools

A tool takes one of the four hand slots. The crew finds two or three in yellow cabinets, or buys them from the vending machine in the capsule, with the pay it has earned in this run.

| Tool | What it does | Uses |
| --- | --- | --- |
| Evidence camera | A flash that blinds what looks into it. Needed for the evidence job. | Again after 10 s |
| Paper jam | Fires a net of printer paper that holds a hunter | 2 |
| Staple trap | Goes on the floor and snaps shut on whatever steps in, colleagues included, but only briefly | 2 |
| Motivator | A boxing glove on a spring. Throws hunters back, and colleagues too, without hurting them | 3 |
| Party crackers | Loud and bright. Everything that hears comes to look, and whatever stands beside them loses nerve | 2 |
| Squeaky duck | Thrown, then squeaks for ten seconds somewhere else | 2 |

## 5. Loot that belongs to a place

Every place has five things to steal that exist nowhere else, and one **treasure** that is worth a contract's pay and has a catch of its own, for example a chest that has to be dug up or a crown whose thief is always seen. A treasure is optional, and taking it wakes the place up.

## 6. It gets worse

Trouble goes from 0 to 4. Time, noise, treasure and an open crate raise it, and nothing lowers it.

| Trouble | What changes |
| --- | --- |
| 1 | Hunters walk a little faster and look around more |
| 2 | A second hunter of another kind arrives, announced by the speaker |
| 3 | Lamps fail in some rooms, and a door on the usual way back is shut |
| 4 | Everything knows roughly where the target is |

Trouble 4 comes when the target is caught, or shortly before the time runs out. The way home always stays possible, which the rule tests check.

## 7. A small door with a lot behind it (proposal, 30 December 2026)

Thac's idea: a pyramid in the desert that players enter by holding a key, much larger inside than outside. Not decided yet. It can become a habit of places where it suits.

- The inside is built from the seed, apart from the map but in the same server, so nobody waits for a loading screen.
- The contract clock keeps running. Going in is optional and never needed to finish.
- It has no monster of its own. The hunter of the contract can follow whoever it saw going in. If it is a mummy, it starts inside.
- At the end lies the treasure of the place. Taking it makes the way out harder.
- Two players make it faster, one player can do all of it.
- Whoever is still inside when the capsule leaves counts as left behind, and is told so in time.

| Place | What it could be |
| --- | --- |
| Desert | Pyramid: pressure plates, traps, a burial chamber that fills with sand |
| Beach | A wrecked ship, with the tide rising inside |
| Forest | An old mine with a cart |
| Castle | The dungeon |
| City | The subway |
| Circus | A tiny clown car with a huge inside |
| Museum | A painting to step into |
| Supermarket, back office, school, hospital, prison, mansion, station | Already full of rooms. They get something else. |

## Fair for everybody

- The server decides everything. Every request is checked for distance, time and state.
- One player gets fewer pieces and shorter lists than four.
- Everything also works by touch and with a controller, and nothing is told by colour alone.
- Every number is in one place, `src/run/shared`, and has a rule test.
