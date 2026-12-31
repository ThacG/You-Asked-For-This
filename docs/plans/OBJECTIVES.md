# Objectives

The crew still writes a thing. Head office adds what has to be done with it: "RESCUE THE CHEESE". The list with every name, text and number is `src/run/shared/Objectives.luau`, the rules are in `src/run/server/Objectives`, and the suite is `tests/objectives.luau`.

## Rules for every task

- The seed of the run shuffles the list, and each depth takes the next one. A task comes back only after all others had their turn, so never twice in a row.
- It works with every thing, in every place, alone or with four. The old first shop has no floor plan and always says catch.
- It ends aboard. Either the thing itself is carried home as before (**carry**), or the work is done out there and the crew only has to get back (**home**).
- Whoever goes down or leaves drops what they carry where they were last seen. Nothing is ever lost, and nobody has to be alive for somebody else to go on.
- A yellow marker with the distance shows the next stop. Catching and finding keep their secret, and the capsule never gets a marker (Thac, 1 January 2027).
- The clock is never shorter than 1.5 times what one person needs to walk the whole task alone, plus 20 seconds.
- Deeper down there is a little more to do. Every number stops growing at some point.

## The tasks

| Task | On the paper | What the crew does | What makes it dangerous | Ends |
| --- | --- | --- | --- | --- |
| Catch | CATCH | Finds it, tires it out, picks it up | As before, with its own trick | Carry |
| Photo | PHOTOGRAPH | Three pictures from close by, each in another pose or somewhere else | The flash is heard, and a frightened model blurs | Home |
| Escort | RESCUE | Calls it, and it follows. It wanders off now and then | It panics near a monster and runs | Home, it walks aboard |
| Feed | FEED | Brings it three favourite snacks, two at a time | Snacks smell, and a hungry thing complains loudly | Home |
| Collect | ROUND UP | It has multiplied. Brings the small ones aboard, three at a time | They hop away from anybody who does not sneak | Home |
| Assemble | ASSEMBLE | Carries its boxes to the workbench and puts it together | Boxes fill both arms, the bench is loud | Carry |
| Deliver | DELIVER TO | Carries a parcel from the capsule to its desk and gets a signature | The parcel hums, and everything hears it | Home |
| Guard | GUARD | Stays close while it works | Its work attracts the monster, and it stops while one is near | Home |
| Wake | WAKE UP | Rings three alarm clocks in different rooms, then carries it | Each one is very loud | Carry |
| Swap | REPLACE | Carries a cardboard copy to it and swaps the two | Not while a monster looks. The alarm goes off afterwards | Carry |
| Find | FIND THE REAL | Checks several identical ones | A wrong one crashes loudly, but tells how far away the real one is | Carry |

## Numbers

| Task | Alone, depth 1 | Most | Pay |
| --- | --- | --- | --- |
| Photo | 3 pictures | 5 | 1.1 |
| Escort | 1 walk | wanders off more often | 1.2 |
| Feed | 3 snacks | 5 | 1.1 |
| Collect | 4 small ones | 9 | 1.15 |
| Assemble | 3 boxes | 5 | 1.25 |
| Deliver | 1 parcel | 3 | 1.1 |
| Guard | 40 seconds | 70 | 1.15 |
| Wake | 3 clocks | 4 | 1.15 |
| Swap | 1 copy | the monster sees further | 1.2 |
| Find | 4 to check | 7 | 1.15 |

## Testing

The Workspace attribute `DevObjective` with a name from the first column forces a task, in Studio only.
