# Sandworm: out, over, under

Huge monster 1. Picture: assets/previews/Concept_Effect_HugeWorm_A.png. The monster: Concept_Huge_Sandworm_B.png.

**Story.** The ground gets a belly and the belly comes your way. It stops. For one breath nothing at all happens. Then the floor opens like a flower and a worm as thick as a house goes up through a fountain of whatever you were standing on, pours it over everybody on its way across the sky, and dives back in as if the ground were a swimming pool. A single pebble comes down last. Plop.

**Feelings.** Is that hill moving, oh, silence, WHOAAA, it rains sand, splash, plop.

**Format.** 2 s of warning, 1.9 s in the air, 4 s until the crater has settled. 22 studs wide and up to 40 high, eight avatars. Everybody near sees it, the camera stays with the player.

**Colour jobs.** Three tones of the ground that is really there: light, middle, dark. Brown earth shows below grass, cream filling below tiles and carpet, blue shadow in snow. Red is only the ring of SurpriseController, and it is gone at the break. Ink is the outline of every clod. No other colour.

| Seconds | Beat | What happens |
| --- | --- | --- |
| while it digs | Trigger | A bow wave: plates of the floor stand up left and right of the nose, lean outwards, and sink again behind it. They show where it has been. |
| -2.0 | The world changes | The hill sinks. Nine dark cracks run out from the middle, under the red ring and a good step past it, a little longer all the time. The ring stays on top of everything. No slab stands up before the break, because it would hide the ring. |
| -1.75, -1.3, -0.92, -0.6, -0.36 | Buildup | It knocks from below, sooner each time. Nine clods, three of them big, are thrown up 1.5 studs at first and 7 at last, each to its own height. Crumbs fly with every knock, small clouds jump out at the edge from the third one on. It reads from 40 studs away. |
| -0.25 | Held breath | Everything lies still. The floor sinks by a hand. |
| 0 ERUPT | The break | Twelve slabs of floor fold open in 0.13 s, two thirds of them above the ground, with the floor on top and the deeper colour where they broke. Seven jets of ground shoot past the worm, 15 to 38 studs high, no two alike, lean outwards, hang, and fall. Clods in three sizes. A low roll of dust runs out over the floor. |
| 0.1 to 1.9 | Over | Ground pours off its lips and its collars in five streams that get thinner, as in the picture of the monster. Each one patters where it lands. |
| 1.9 DIVE | The second hit | The floor is water for a moment: a crown of six short thick jets, leaning the way it flies, and a wall of slabs that lies down outwards. |
| 2.0 to 3.0 | It slides in | Collar after collar. The crown falls into itself. |
| 3.4 | The world comes back | The ring of earth stays for 4 s and sinks. One last pebble falls in the middle and hops twice. |

**Reduced.** Less motion: half the particles, the clods only twitch, slabs rise in 0.25 s. Fewer flashes: there is no flash in it. Phones: half the particles, four jets, three streams.

**Ends early.** When the worm leaves or a contract ends, everything is in folders of GearFx and goes at once.

**Sounds it lines up with.** WormDig while it digs, WormBurst at 0, WormDive at 1.9.

**Budget.** At once: 118 parts, 74 particles, 20 beams, no light. Digging alone 15 parts, 5 particles, 2 beams. The warning with less motion 71, 41 and 12. Particles only within 130 studs, the rest within 230.

**Looking at it without Studio.** `lune run vfx/GearStamp/film worm-near out.json creatures=<folder of the baked creatures> [calm]` and `python vfx/GearStamp/look.py out.json out.png 4 480`. Other views: worm-sand, worm-grass, worm-snow, worm-tiles, worm-dig and worm-warn, which is the warning from 40 studs away with a ring in its place.

**The ground.** In Studio the real ground lies higher than the height of the map says. Everything here asks the ground where it is, so nothing is buried. Sand is a deep warm orange with a light edge.

**Dust.** Two drawings, HugeDust and HugeDustB: one outline round the whole cloud, curls that end free, shade along the foot. It stays solid and then breaks into small closed puffs that shrink. Big and small ones stand side by side.
