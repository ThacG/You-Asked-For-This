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
| Feed | FEED | Brings it three favourite snacks, two at a time, three with the lunchbox | Snacks smell, and a hungry thing complains loudly | Home |
| Collect | ROUND UP | It has multiplied. Brings the small ones aboard, three at a time, four with the basket | They hop away from anybody who does not sneak | Home |
| Assemble | ASSEMBLE | Carries its boxes to the workbench and puts it together | Boxes fill both arms, the bench is loud | Carry |
| Deliver | DELIVER TO | Carries a parcel from the capsule to its desk and gets a signature | The parcel hums, and everything hears it | Home |
| Guard | GUARD | Stays close while it works | Its work attracts the monster, and it stops while one is near | Home |
| Wake | WAKE UP | Rings three alarm clocks in different rooms, then carries it | Each one is very loud | Carry |
| Swap | REPLACE | Carries a cardboard copy to it and swaps the two | Not while a monster looks. The alarm goes off afterwards | Carry |
| Find | FIND THE REAL | Checks several identical ones | A wrong one crashes loudly, but tells how far away the real one is | Carry |

| Pinata | THROW A PARTY FOR | Bonks a pinata until it bursts, then walks over every sweet | Every bonk is heard | Home |
| Rainbow | MAKE A RAINBOW FOR | Lights two ends far apart at the same time | One person has to run | Home |

## Tools

For every task a tool stands on the rack under the contract board while the capsule is still flying. Press E to take it. It is in your hand whenever no pocket is in use, and hangs from your belt while you hold something else, so it never costs a pocket. Press the number of the pocket in use once more to have the tool out again, or the button on the screen. G puts it down, aboard it goes straight back onto the rack.

| Task | Tool | What it does | Crew of 3 or 4 |
| --- | --- | --- | --- |
| Catch | Butterfly net | Slows the thing down to 45% for 2.5 s, from up to 20 studs, once every 9 s | 2 |
| Photo | Instant camera | Right mouse button, left trigger or RAISE looks through it, the left button, right trigger or SNAP takes the picture. Wheel, right stick or ZOOM changes the lens. The frame says READY, GO CLOSER or NOT IN THE PICTURE. A card comes out with what was really in view | 2 |
| Escort | Staff whistle | Calls it from up to 60 studs, every 6 s. Monsters within 45 studs hear it. Not while it panics | 1 |
| Feed | Lunchbox | Three snacks at once, not two | 2 |
| Collect | Basket | Four small ones at once, not three | 2 |
| Assemble | Allen wrench | Building takes 1.8 s, not 3 | 1 |
| Deliver | Parcel cosy | Keeps a parcel quiet for 25 s in all, switched on and off | 2 |
| Guard | Air horn | Three times: drives the nearest monster in front of you 26 studs back and stuns it for 1.5 s, within 30 studs | 2 |
| Wake | Winding key | An alarm clock takes half the time | 2 |
| Swap | None | The cardboard copy itself waits in the capsule, folded to half its size | 1 |
| Find | Truth detector | Needle and beeps, stronger the nearer the real one is, from 90 studs | 2 |
| Pinata | Party stick | Every bonk counts twice | 2 |
| Rainbow | Prism | An end you lit stays lit half as long again | 2 |

- One tool each. Whoever goes down or leaves drops theirs where they were. What lies about or is lost is on the rack again after 20 seconds, as used up as it was.
- The cardboard copy and the parcels wait in the capsule. When nobody has been within 40 studs of one for 20 seconds, it is back there.
- No tool is needed, with one exception: a picture needs the camera in the hand. E near the model still works without aiming, for whoever finds the finder hard to use.
- A tool is never sold, is no find, never goes home and is gone with the contract.
- The best picture of a contract hangs over the second seat until another photo contract brings a new one. The server picks it by how large and how central the model is.
- Difficulty and pay stay as they are. Three tasks do get easier for whoever uses the tool, see below.

**Easier now:** Find, because the detector replaces most of the guessing. Collect alone at depth 1, because four fit into one basket and one trip is enough. Escort, because a whistle replaces walking back. If they are done too quickly in play, lower their number in Difficulty by one.

**Where it is:** the list with every number is `src/run/shared/Tools.luau`, together with the six [tools against trouble](../GAME_RULES.md#side-jobs-trouble-and-locks). Who has which one is `src/run/server/Rack.luau`, what they do `RackService`, the button `ToolController`, camera and pictures `PhotoController` and `src/run/shared/Photos.luau`.

## Models of the tools

Until a model is there, each is a few plain parts of its size. A finished one goes into ReplicatedStorage.DepthPieces, or as MeshParts into LootPieces, under exactly this name, and replaces the stand-in without a line of code. Sizes are width, height and length in studs. Length points away from whoever holds it.

| Name | Studs | What it looks like |
| --- | --- | --- |
| ToolCamera | 1.3 × 1.0 × 0.9 | Chunky instant camera, ivory with a yellow stripe, big round lens, flash cube, slot for the card in front. Also the evidence camera (`ToolFlash`) |
| ToolNet | 1.4 × 0.3 × 3.0 | Butterfly net (not the paper jam, that is `ToolJam`) flat in the hand, mint net, wooden handle with tape |
| ToolNetCast | 4.0 × 0.5 × 4.0 | The same net spread out, lying over what it caught |
| ToolWhistle | 0.9 × 0.5 × 0.5 | Yellow referee whistle on a company lanyard |
| ToolLunchbox | 1.5 × 1.0 × 0.8 | Red tin lunchbox with a handle, a dent and a name sticker |
| ToolBasket | 1.7 × 1.0 × 1.3 | Woven laundry basket with a soft blanket inside |
| ToolWrench | 0.7 × 0.3 × 1.9 | Oversized allen wrench, bent at the end, worn steel with a yellow grip |
| ToolCover | 1.3 × 0.6 × 1.1 | Folded quilted tea cosy, blue |
| ToolCoverOn | 2.45 × 2.25 × 2.45 | The same cosy pulled over a parcel, with a bobble on top |
| ToolHorn | 0.7 × 1.5 × 0.7 | Red gas can with a white trumpet, held upright |
| ToolKey | 1.1 × 0.3 × 1.5 | Brass winding key with two large ears |
| ToolDetector | 0.9 × 0.5 × 1.6 | Mint hand scanner with a dial, a red needle and a short aerial |
| ToolStick | 0.35 × 0.35 × 3.0 | Party stick wrapped in pink and yellow paper, fringe at the end |
| ToolPrism | 1.0 × 1.0 × 1.0 | Glass prism on a small brass foot, a company logo inside |
| ToolRack | 3.4 × 2.2 × 0.8 | Low steel tool cart with a pegboard back, two outlined places on top, sign TOOLS. PLEASE RETURN |
| PhotoFrame | 3.4 × 2.6 × 0.2 | Dark frame of an employee of the month, open in front so that the picture shows |

**Sounds, silent until they exist:** CameraShutter, PhotoPrint, NetThrow, Whistle, AirHorn, DetectorBeep (played higher when near), WrenchTurn, KeyWind, BasketDrop.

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

The Workspace attribute `DevObjective` with a name from the first column forces a task, in Studio only. `DevRack` set to `Off` leaves the tools away.
