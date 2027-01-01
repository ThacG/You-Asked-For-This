# Swap shift

An ability of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearSwap_A.png. Models: assets/previews/Concept_Gear_Models3.png.

**Story.** Two punch cards on one ring. Whoever flicks them has the two people on them trade their shift. Both are marked like a photo that is to be cut out, turn to black paper and hold still. Then both are torn out of the world in long strips, the strips pass each other in the air, and each is glued in again where the other one stood. What stays for a moment is the hole.

**Feelings.** Flick, caught, silence, RRRIP, where am I?

**Format.** 0.45 s until it happens, 0.3 s for the way, 1.4 s until the last paper is gone. Up to 60 studs. Everybody near sees it, and the two who are swapped feel it in the view.

**Colour jobs.** Blue corners say who it is about, and only that. Black paper is somebody who is about to go, violet paper somebody who arrives. Cream is every torn edge. Two violet lamps jump and die in steps.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | The cards flick in the hand. |
| 0 to 0.18 | Marked | Four blue corners snap round each of them from twice the size, one after the other, and sit. |
| 0.15 to 0.27 | Ink | Black rises in both in three steps, with a thin pale edge. |
| 0.37 | Held breath | Nothing moves. It stays like this until the server says that it has happened. |
| 0.45 HIT | Torn out | Both are gone. A rope of torn violet paper and one of black paper leave them, rise, cross in the middle and come in low. Where they stood the torn outline stays, a step behind the place. Scraps and punched dots fly along the ropes. |
| 0.58 | Glued in | Both stand there again in violet paper with a pale edge. Dust is pushed away to all sides and shows soles or paws. Monsters hop and wobble, people throw up their arms. |
| 0.65 to 0.96 | Themselves again | The violet runs out of them. |
| 0.9 to 1.8 | The hole | The outline trembles, leans back, falls over on its back, bounces once and folds up with a click. |

**When it fails.** The ink is gone at once, nobody was torn, and the ability is ready again. That is why the second half begins with its own word of the server and not by the clock. If no word comes, all of it goes after 0.7 s.

**What you see of yourself.** The view narrows by 5 degrees while you are marked. In the moment of the jump a sheet of violet paper lies across the whole view and is torn away to the right in 0.2 s, so nobody sees the jump itself. Behind it you look out of the end of the rope for a moment, and then through the hole of the other one, which falls over quicker for you.

**Reduced.** Less motion: corners that do not spring, soft ink, a dark view that clears in 0.3 s instead of the sheet, pale outlines that fade. No ropes, scraps or lamps. Phones and a full screen: two pieces and one strip for each rope.

**Budget.** 11 parts, 6 beams, 60 particles, two lights, five Highlights for 0.3 s. Measured by film.luau.

**Who draws the monsters.** Only CreatureController knows their pieces, so the effect writes into GearFx.Shown what they should look like, and it puts them under a Highlight or hides them.

**Ends early.** A new contract, going down and leaving: nobody stays hidden or black.

**Sounds.** SwFlick 0, SwInk 0.15, silence from 0.37, SwTear 0.45, SwPop 0.58, SwClick 1.33.

**Looking at it without Studio.** `lune run vfx/GearStamp/film swap out.json`, as for the [glue](../GearGlue/BRIEF.md). The same with swap-picture, swap-mate, swap-own, swap-near, swap-far and swap-off, and with the word calm.
