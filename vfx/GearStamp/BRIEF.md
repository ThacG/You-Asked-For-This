# Stamp of approval

Ability 2 of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearStamp_A.png.

**Story.** Head office has looked at the problem. A wooden stamp as big as a house slides out of a blot of ink in the air, hangs there for one breath and comes down. It twists once to be sure, peels off with long strings of ink and leaves. What lies under it is approved.

**Feelings.** Who did that, oh no, WHAM, and then the pleased little nod of somebody who has filed something.

**Format.** 3.2 s, and the print stays 3.7 s longer, readable from the side it came from. 14 studs wide and 20 high, four avatars tall, 16 and 19 wide in the higher grades. Everybody near sees it, the caster keeps camera and controls.

**Colour jobs.** Red is only the dashed frame, and it is gone at the hit. Charcoal is shadow, cracks and outline. Violet (6B3FD4) is stamping ink: a dark hint while it hangs, its full colour for the first time at the hit. Ivory is the rim of light along the floor at the hit. Mint is one small tick at the very end.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | A small stamp goes up in the hand. A red dashed frame snaps round the real area. |
| 0.25 | Buildup | The shadow darkens from the edge inwards. Dust and scraps on the floor tremble and lean in. Above, a blot of ink opens and the stamp is pushed out of it, rubber first. |
| 0.72 | Held breath | Nothing moves. One drop of ink stands in the air under the rubber. |
| 0.90 HIT | The break | Down in 0.06 s, drawn long, then squashed to seven tenths, then it settles. One ink frame for the caster. The floor drops a hand deep, eight slabs of the real floor jump up round it, unevenly and higher away from the caster. Ink shoots out of four gaps of different width. Ivory light runs along the floor and dies in four steps. The nearest wall gets a splash. |
| 1.15 | It makes sure | Two twists of 6 degrees. The slabs grind along. |
| 1.55 | Back | It lifts, slowly at first, because the ink holds on: four strings stretch, get thin and snap one after another. It leaves through its blot. APPROVED lies there, wet and shining. |
| 2.2 to 6.9 | It ages | The print dries dark, the slabs sink back in their own order, flakes come off. At 2.4 a small mint tick pops up, tilts its head and goes out. |

**Under a low ceiling** the blot is on the ceiling, and the handle is only as long as the room is high.

**What the world does.** Floor: slabs with the colour, material and pictures of the floor that is there. Wall: a splash, higher the closer it stands. Colleagues: a springy ring of ink throws them up. Monsters get their tick. Giants stumble, see below.

**Flinch of a giant.** For the time in its attribute Flinch: a sharp dip to one side in 0.12 s, two smaller sways, dust where each foot catches it, and ink that splashes off the first one.

**Reduced.** Less motion: no push, half the particles, slabs rise in 0.25 s. Fewer flashes: no ink frame and no light that jumps, a dark outline at the edge of the view instead. Phones: half the particles.

**Ends early.** Leaving, going down, a new contract: the folder goes at once, with light and view.

**Budget.** 14 effect parts besides the model, 110 particles, 4 beams, 1 light without shadow.

**Sounds.** StUp 0, StCreak 0.25, silence 0.72, StSlam 0.90, StGrind 1.15, StPeel 1.55, StSnap 1.85, StTick 2.4. StBounce when a colleague is thrown.

**Looking at it without Studio.** `lune run vfx/GearStamp/film stamp-side out.json [calm] [dark]` plays the real scripts in a small pretend world, and `python vfx/GearStamp/look.py out.json out.png` draws the moments. That shows place, size and timing, not the light and finish of Studio.
