# Grappling stapler

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture, shared with the bubble wrap: assets/previews/Concept_Effect_GearItems_A.png.

**Story.** One staple flies off, and behind it clip hooks into clip until the chain is long enough. It bites into the wall, the chain whips, goes tight and sings. The mark of the staple stays for a while.

**Feelings.** Clack, rattle, TWANG, whee.

**Format.** The flight the server decides, 0.25 s and more. Up to 75 studs long.

**Colour jobs.** Steel grey is the chain. Ivory is the glint that runs along it when it goes tight. Orange sparks appear for the first time when the staple bites.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | The stapler kicks. The staple flies, the chain behind it in loops. |
| 0.09 | The bite | The staple is in. Sparks and plaster jump back along the wall, a cracked mark is left. |
| 0.09 to 0.2 | The break | The chain whips once, up and then down, and is straight. A glint runs from the wall to the hand. |
| until it lands | Pull | The chain stays tight and trembles a little, clips fold up at the hand and drop. |
| after it lands | Back | The chain lets go and falls as loose clips. The mark stays 6 s. One clip spins on the floor, then lies still. |

**Loot.** The same with a hook round the thing, which comes along. Scraps of dust where it lifts off. **Snag.** The staple pins a trouser leg, never a body: one tug, a star, dust at the feet, and the chain springs back.

**Reduced.** Less motion: the chain does not whip. Fewer flashes: no glint. Phones: half the particles.

**Budget.** 2 parts and up to 5 loose clips, 24 particles, 2 beams, no light.

**Sounds.** GsShoot 0, GsHook 0.09, GsTwang 0.16, GsPull 0.2, GsDrop when it lets go.

**Looking at it without Studio.** `lune run vfx/GearStamp/film stapler-wall out.json [calm] [dark]` plays the real scripts in a small pretend world, and `python vfx/GearStamp/look.py out.json out.png` draws the moments. That shows place, size and timing, not the light and finish of Studio.
