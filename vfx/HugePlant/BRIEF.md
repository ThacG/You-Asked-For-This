# Hungry plant: it grows where you look

Huge monster 5. Picture: assets/previews/Concept_Effect_HugePlant_A.png. The monster: Concept_Huge_Plant_A.png.

**Story.** The floor gets a seam. The seam runs, and something green comes up through it like a whale's back, shakes the earth off and opens a flower. The flower looks at you. Do not wave. If it gets you, you hang there for a while and hear it think. Up at the pot the head comes down with a clap of its lips, and burps petals. Close three flowers with your own hands and the whole plant yawns, and its pollen turns into sleep.

**Feelings.** What was that under the floor. Ooh, pretty. It looked at me. AAH. Hihi. And when it nods off: shhh.

**Format.** A piece of vine breaks out in 1.5 s, 16 to 25 studs long. A grab is announced for 1.4 s, a bite for 1.7 s, a squeeze for 3 s. It sleeps for 35 s. Up to 46 pieces lie on a map, so nothing of this runs while nothing happens: a vine that lies still costs nothing.

**Colour jobs.** The ground in its own tones for everything that is torn up. Leaf green flies off the vine, and only off it. Warm yellow pollen is its mood: a pop when a flower opens, and slow and floating when all of it sleeps, which means go. Violet petals are its burp and its flowers. Red is only the rings of SurpriseController, and pollen never covers one.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Sprout -1.5 | Trigger | A seam runs over the floor from the last piece to the ring in 1.2 s, in bends, with crumbs that hop along it. |
| 0 | The break | The tip comes through: six slabs fold up round it, two short waves of the ground, a cloud, and five leaves. |
| 0 to 1.5 | It pushes on | Low slabs lift left and right along the piece, one after the other, as if something swam underneath, and lie down again. The earth slides off its back. |
| Flower opens | Hello | One small pop of eight specks of pollen over the flower. When it is closed by hand: two petals and nothing else, because that is meant to be quiet. |
| Snatch -1.4 | It has seen you | The vine lifts. A few leaves tremble off it. |
| Snatch 0 | The whip | A curved cream streak behind the tip for 0.16 s, a slap of dust where it lands, four leaves. |
| Snap -1.7 to -0.8 | It takes aim | Two drops of nectar fall from its lip. |
| Snap 0 | The bite | The lips clap shut: impact lines behind them for 0.26 s, six small slabs in a wide ring, a ring of dust with gaps. |
| 0.62 | The joke | It stays down, chews on nothing and burps: one puff of violet petals out of its mouth, which float down for 2.5 s. At 0.95 it goes up again. |
| Squeeze -3 to 0 | It gets tight | The cracks run up to the house with three jerks, and dust falls with each. |
| Squeeze 0 | Crunch | A wide ring of dust, and leaves. What breaks belongs to Smash. |
| Droop 0 | It yawns | Every flower lets go of its pollen at once. It hangs in the air over the flowers and round the pot, seven specks at the twelve nearest ones, and falls as slowly as snow. Every 4.5 s a few more. |
| A piece goes | It lets go | It sinks for 0.8 s, two leaves and a little dust. |
| In a building | Through the wall | It knocks three times from outside, and at the strike pieces of the wall fly into the room. |
| Droop | It sleeps | One curl of breath every 5 s. |

**Reduced.** Less motion: half the particles, slabs rise in 0.3 s, no streak. Fewer flashes: the impact lines are half clear. Phones: fewer particles and slabs, as their graphics allow.

**Ends early.** Everything is a cast of GearFx. A vine that goes takes its own along.

**Sounds it lines up with.** PlantGrow at Sprout 0, PlantWhip at Snatch 0, PlantSnap at Snap 0, PlantSqueeze at Squeeze 0, PlantShut with the flowers, PlantYawn at Droop.

**Budget.** At once: a vine that comes up 42 parts, 21 particles, 2 beams. A bite 40 parts, 32 particles. A squeeze 22 parts, 49 particles. A whip 1 part, 17 particles, 1 beam. Asleep with four flowers near 1 part, 58 particles, and about 150 with twelve. Less motion 35, 13 and 2 for the vine, 33 and 21 for the bite, 34 particles asleep. No light. A new piece comes every 2.4 to 3.6 s, so two of them can overlap. Nothing of a vine is drawn farther away than 130 studs.

**Looking at it without Studio.** `vfx/GearStamp/film.luau` has the scenes plant-sprout, plant-whip, plant-snap, plant-close, plant-squeeze and plant-droop. The part through a wall has no scene.
