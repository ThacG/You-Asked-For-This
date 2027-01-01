# Glue bottle

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearGlue_A.png. Models: assets/previews/Concept_Gear_Models3.png.

**Story.** You squeeze the office bottle. One fat blob of wood glue wobbles through the air, slaps down and stands up as a crown for a blink. Then it creeps outwards in fat fingers and lies there, shining, as if nothing had happened. Whoever steps in lifts a foot, and the glue comes along. It pulls back. They pull harder. One string after the other snaps, and the last one gives them a slap on the shoe.

**Feelings.** Splurt, hee hee, a shoe that stays behind, hnnnng, POP.

**Format.** Throw 0.45 s, splash 0.7 s, puddle 25 to 35 s. 9, 12 and 16 studs wide. Strings are as high as the legs they hold. Everybody near sees it, nobody loses the camera.

**Colour jobs.** Honey ivory (FFE3A6) is the glue, amber (C9812E) its thick shade. Charcoal is outline and the shadow under the rim. Orange is only the nozzle of the bottle. White is the light on its skin: narrow strips that follow the rim and one small window, painted on meshes that lie on it. They wake and sleep in turns, so it seems to wander. Mint appears once: the little spark when somebody is free.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | The bottle is squeezed flat in the fist and burps a bubble. A blob as large as a head flies in a bow, stretched in front, with three beads behind it. |
| 0.30 to 0.45 | Buildup | Its shadow on the floor gets small and dark. Just above the floor it hangs for three frames, flat below. |
| 0.45 HIT | The break | It is flat in two frames. A crown of glue stands up, as high as a person, with fat drops on its points, and holds still for 0.06 s. Drops in three sizes fly on in the direction of the throw. |
| 0.55 to 1.15 | It creeps | The crown falls into itself. From the middle the puddle swells over the edge of its own first shape, overshoots, draws back. Two bubbles grow and burst. |
| 1.15 on | It lies there | Thick and dark amber at the rim, thin and pale in the middle, where the floor shows through. Two large clear bubbles swell, tremble and burst. Two folded forms stick to it. |
| Somebody steps in | It holds | Glue climbs the foot with a slap. Six thick strings run from the puddle up to knees and hips, and under each of them the puddle stands up in a point. They get longer and thinner when the body pulls away, and fat when it gives up. With each tug one or two of them tear. The body leans and tugs, each tug harder than the last. |
| hold over | POP | The last and thickest string snaps. Of each that tears, one end whips back into the puddle and makes a ring, the other hangs from the body for a moment. A lump stays on the shoe for 3 s, and each step leaves a pale print. |
| last 2 s | It ages | The puddle gets dull and amber, cracks run through it, the rim curls up, it shrinks to flakes. The last flake is the bubble from the beginning: pip. |

**What the world does.** Loot inside stands a little in the glue and no wind moves it. A staple still pulls it out. Dust, scraps and footprints stay. A puddle on a slope follows the slope, its longest finger runs down. Under water it is the same, without drops that fly.

**What is too large.** Giants do not stop. The puddle goes along on the sole: it lifts with the foot as one sheet, tears, and the giant shakes its leg once (the stumble of the [stamp](../GearStamp/BRIEF.md)). Then the puddle is gone. Ghosts, whatever tunnels or flies, and wheels do not stick either.

**What you see of yourself.** Strings from below into the lower edge of the view, and both hands jerk with each tug. The middle stays open.

**Reduced.** Less motion: no crown that stands still, no creeping fingers, the puddle fades in at its size. Strings do not tremble. Fewer flashes: nothing changes, there is none. Phones: half the particles, four strings for each body, one bubble, one form.

**Budget.** 17 parts for a puddle, 23 for each body that is held, at most 4 bodies drawn, 60 particles at the hit, no light. Measured by film.luau.

**Ends early.** A new contract, going down and leaving: the puddles go at once. Whoever comes later sees the puddles, because each is an unseen part in the map with its times.

**Sounds.** GlSquirt 0, GlFly 0.1, GlSplat 0.45, GlCreep 0.6, GlStep when somebody is caught, GlStretch for each tug, GlSnap when free, GlDry at the end.

**Looking at it without Studio.** `lune run vfx/GearStamp/film glue-side out.json`, then look.py draws it, with the real models when film gets `models=<folder>`. The same with glue-own, glue-mate, glue-beast, glue-lies, glue-picture, glue-giant, glue-slope and glue-dry.
