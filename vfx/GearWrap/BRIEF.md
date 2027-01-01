# Bubble wrap

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture, shared with the stapler: assets/previews/Concept_Effect_GearItems_A.png.

**Story.** Somebody is packed for shipping. The foil breathes along and catches the light. Then something hits it, and every bubble goes off, one after another, from the spot that was hit right round to the other side.

**Feelings.** Snug, silly, safe, POP.

**Format.** Cast 0.5 s, worn up to 120 s, pop 1.3 s. As high as the avatar.

**Colour jobs.** Pale blue foil (BFE4FF) is the wrap. Charcoal draws its edges. Ivory pop stars appear for the first time at the hit. Mint only for the little spark when the wrap sits.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Cast 0 | It wraps | A band of foil runs round the body from the feet up, one sheet after another, each a little too far and back. |
| 0.42 | It sits | One tug inwards, a glint runs round. |
| Worn | It breathes | The sheets swell and sink, never all at once. Every 3.4 s a glint goes round. |
| Pop 0 HIT | The break | The sheet on the side that was hit is pressed in for two frames. Then a wave of pop stars runs round both sides in 0.2 s, and behind it every sheet flies off its own way. |
| 0.2 to 1.3 | Back | Scraps bounce twice on the floor. One last bubble lies there, thinks about it, and goes pip at 1.1 s. |

With a second hit left only half of the sheets go and the others close up. **Off** without a hit: the air goes out, the sheets sag and slide down.

**What you see of yourself.** A soft edge of foil in the two lower corners. Nothing in the middle.

**Reduced.** Less motion: no breathing, half the stars. Phones: half the particles.

**Budget.** 8 sheets, 4 scraps, 40 particles, no light.

**Sounds.** BwWrap 0, BwTug 0.42, BwPop 0, BwPip 1.1.

**Looking at it without Studio.** `lune run vfx/GearStamp/film wrap-side out.json [calm] [dark]` plays the real scripts in a small pretend world, and `python vfx/GearStamp/look.py out.json out.png` draws the moments. That shows place, size and timing, not the light and finish of Studio.
