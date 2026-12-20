# Contract design • first playable

The joke should be visible before the lift doors open. An easy job acquires one ridiculous complication. Each threat needs a visible tell, counterplay and a solo solution. Plan for one to six players.

## Current loop

The mixed-radix catalogue in src/shared/Contract.lua chooses objective, target, location, modifier and hazard. Catch and Rescue are flavour variants. Overtime shortens 45 seconds to 25. The server script owns the floor, hazard and trigger validation. The client displays the replicated status.

## Next iteration

Let each passenger submit one blank in the lift, then let a solo player fill the remaining slots. Offer approved catalogue entries first. Unknown suggestions should enter a moderated queue. Never run player text as instructions or scripts. Check reachability, party size, required tools, reset behaviour and time budget before admitting a combination.

## Backlog

- Objectives — deliver, photograph, repair, escort.
- Floors — aquarium after hours, freezer aisle, rooftop car park.
- Enemies — checkout dinosaur, shopping cart swarm, overheating microwave.
- Items — squid plush, frozen pineapple, squeaking briefcase.
- Modifiers — slippery tiles, unreliable lights, quiet hours.
- Overtime — reuse chosen blanks to introduce an escalating consequence.

Keep each new mechanic behind an explicit catalogue entry. Add a failing test, implement the smallest change and record actual Studio evidence before requesting release.
