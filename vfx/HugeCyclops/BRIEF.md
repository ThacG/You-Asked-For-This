# Cyclops: pick, throw, smash, ouch

Huge monster 2. Picture: assets/previews/Concept_Effect_HugeCyclops_A.png. The monster: Concept_Huge_Cyclops_A.png.

**Story.** He bends down, rips something out of the ground that was attached to it, and throws it like a paper ball. It comes apart where it lands, thoroughly, except for one thing that did not get the message: the door of the shed stands there all by itself, thinks about it, and falls over. Shine a torch into his eye and it is his turn: a star bursts, more of them go round his head, and he feels for the wall.

**Feelings.** What is he looking for, oh no, that is a HOUSE, CRASH, ha, and when he is blind: got you.

**Format.** Pick 1.4 s, flight 1.9 s, landing 2.6 s, blind 9 s. Landing 15 to 18 studs wide. The eye is 46 studs up and has to read from 100 studs away.

**Colour jobs.** The ground in its own three tones, as with the worm. The pieces have the colour of the thing, as in Concept_Huge_Throws_Sheet.png, which is newer than the picture of this effect: grey rock with moss, a cream bathtub with brass pipes, a shed with red boards, rusty roof and a green door. Cream is the streak and the dust. Yellow is only the stars round the head: this is your chance. Red is only the ring on the ground.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Pick -0.5 | Trigger | The hand is down. The floor bulges. |
| Pick -0.45 | It tears | His arm comes up slowly, because it is heavy. Seven slabs fold up round the hand, a hole stays. Under the thing hang crumbs, which pour for 1.2 s while the arm goes up. |
| Throw 0 to 0.15 | The swing | A torn cream streak starts in the hand and stays behind the thing, for the whole flight. It is as long as the last second of its way, so it always shows where the thing came from. Crumbs fall off it. |
| LANDS | The break | The thing is gone in one frame, its pieces fly: rock splits into two halves of the real model with a light break, and the three broken pieces that were modelled for it (CyclopsRock_BitA to C) fly off, with two splinters, the bathtub into shards, pipes and foam, a shed into boards and roof sheets. Five short waves of the ground, low slabs, cracks, little dust, so that the break is seen. |
| 0.1 to 0.9 | Pieces | They bounce once and lie. |
| 0.6 to 1.9 | The joke | Shed: its door is still standing. It tips over at 1.1 and falls flat with a puff. Bathtub: its rubber duck comes down last, sits where the tub was, looks left and right and hops once. Rock: the two halves rock to rest. |
| 2.0 to 2.6 | It ages | The pieces sink into their own dust. |
| BLIND 0 | His turn | One drawn star bursts on the eye, 0.3 s, as wide as his head. Three short lines fly off it. |
| 0.3 to end | Dizzy | Five stars of different size go round his head, unevenly. They blink out one after another in the last second, so that one can see it coming. |

**Reduced.** Less motion: half the particles, the door just lies there, the duck just sits there. Fewer flashes: the star on the eye swells softly at two thirds of its brightness and without light. Phones: half the particles, six pieces.

**Ends early.** A flying thing that goes takes its streak along. Stars go with the mode.

**Sounds it lines up with.** CyclopsPick at -0.5, CyclopsThrow at the start of the flight, BoulderLand at LANDS, CyclopsBlind at the star.

**Budget.** At once: pick 40 parts, 25 particles, 2 beams. Landing 89 parts, 32 particles, 6 beams, with the torn ground of the pick still there. Blind 6 billboards and 5 beams, no particles. No light anywhere.

**Looking at it without Studio.** `lune run vfx/GearStamp/film cyclops-pick out.json creatures=<folder of the baked creatures> [calm]` and `python vfx/GearStamp/look.py out.json out.png 4 480`. Other views: cyclops-rock, cyclops-tub, cyclops-shed, cyclops-blind.
