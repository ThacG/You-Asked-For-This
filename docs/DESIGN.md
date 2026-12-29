# Contract design • first playable

The joke should be visible before the capsule doors open. An easy job acquires one ridiculous complication. Each threat needs a visible tell, counterplay and a solo solution. Plan for one to four players. Four is the maximum party size for now.

## Where this is going

Thac's vision: players choose what happens, the game decides how, and the players deal with the consequences. The same contract should play differently every time, through generated maps, creatures that sense and decide, and events that react to each other. The first proof is one generated supermarket with a chicken and a dinosaur. See the [supermarket plan](plans/SUPERMARKET_SLICE.md).

## Capsule run

The party's capsule is its vehicle, base and safe room. Each contract pays out only if the crew gets back aboard. After every contract the crew votes to return and bank, or to go deeper for better rewards and stranger rules. See the [plan](plans/CAPSULE_RUN.md) and the [test page](testing/CAPSULE_RUN_TEST.md). All numbers live in src/run/shared/RunConfig.luau.

## Older prototype loop

The mixed-radix catalogue in src/shared/Contract.lua chooses objective, target, location, modifier and hazard. Catch and Rescue are flavour variants. Overtime shortens 45 seconds to 25. The server script owns the floor, hazard and trigger validation. The client displays the replicated status.

## Next iteration

The crew already writes its own contract in the capsule run, one word per blank. Surprises arrive during a contract, and whatever is too big for a place shrinks, waits outside or is swapped. Next come more things to catch, monsters and places. Never run player text as instructions or scripts. Check reachability, party size, required tools, reset behaviour and time budget before adding a word that changes the game.

## Backlog

- Objectives — deliver, photograph, repair, escort.
- Floors — aquarium after hours, freezer aisle, rooftop car park.
- Enemies — checkout dinosaur, shopping cart swarm, overheating microwave.
- Items — squid plush, frozen pineapple, squeaking briefcase.
- Modifiers — slippery tiles, unreliable lights, quiet hours.
- Overtime — reuse chosen blanks to introduce an escalating consequence.

Keep each new mechanic behind an explicit catalogue entry. Add a failing test, implement the smallest change and record actual Studio evidence before requesting release.
