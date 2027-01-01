# Stone colossus: the hill that stretches

Huge monster 4. Picture: assets/previews/Concept_Effect_HugeColossus_A.png. The monster: Concept_Huge_Colossus_A.png.

**Story.** A hill opens its eyes. Birds leave it first, because they know. Earth and moss trickle off its shoulders while it gets up, as slowly as if it had all the time in the world, and it has. Each step presses a dent into the meadow. What rolls off it is not meant for you, which does not make it smaller. Then it sits down with a long breath. Whoever scratches it behind the ear gets flowers.

**Feelings.** Hm, nice hill. The birds are leaving. Oh. OH. And up there on the bench: this is the best place in the world.

**Loud and quiet.** It is calm and heavy, never loud. Few things, each of them big and slow. Nothing bursts, nothing flashes, there is no streak and no star. One thing moves at a time.

**Format.** Getting up 2.4 s, a step every 1.9 s, a rock 2 s on its way, sitting down 2.4 s plus 4 s, asleep 45 s. 30 studs wide, 44 high. It reads from 90 studs away. Four guests sit on its bench: nothing may stand higher than their knees in front of them.

**Colour jobs.** The ground in its own tones for the dent, the clods and the furrow. Moss green falls off it, and only off it. Mint is its eyes, awake and friendly. Warm yellow fireflies and white and pink flowers mean: it likes you, it sleeps, this is your chance. Red is only the rings of SurpriseController.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Wake 0 | Trigger | Six birds fly up from its trees, all in different directions, and are gone after 3 s. Nothing else moves yet. |
| 0.3 to 2.2 | It stirs | Earth trickles off its shoulders and arms in four thin streams, one after the other, and lumps of moss fall with them and hop once on the ground. |
| 0.9 | The eyes | Its lids go up, and a soft mint shine opens over each eye in 0.5 s. It stays as long as the eye is open, so every blink shows. |
| 2.4 to 4 | It stands | The streams get thin. A ring of earth stays where it sat, and sinks. |
| Foot 0 STEP | The weight | The sole sinks in. A thick collar of turf swells up round it in 0.18 s and leans out, six pieces, low. One deep ring of dust rolls out, slowly, and lies down after 1.6 s. Four clods hop. |
| 0.2 to 2.6 | It stays | The dent is dark and stays until the next step but one. |
| Rock -1.7 to 0 | It comes loose | A mossy boulder tips off its shoulder, and moss falls after it. |
| 0 to 2 | It rolls | Behind it a furrow grows, as wide as the boulder, with crumbs of earth on both sides. Chips fly every time it hops. |
| End | It is done | It knocks against something nobody sees, breaks into three pieces with a light side, and they lie there for 1.5 s. One low cloud. |
| Sit 0 | A long breath | One ring of dust rolls out far and low and takes 2.6 s to do it. Moss and leaves that were up in the air come down after it, for 4 s. |
| Sleep | It snores | A small mossy cloud leaves its beard with every breath, every 6.3 s. Ten fireflies drift over the camp and go out one after the other when it wakes. |
| Scratch | It likes that | With each scratch three flowers pop open in the moss left and right of the bench and in front of it, 0.35 s with a little too much at first. They stay until it gets up again or for 40 s. After the third scratch there are nine. |

**Reduced.** Less motion: three birds, half the clouds, moss and fireflies, flowers open without the little too much. Fewer flashes: there is none, and the shine of the eyes is the same. Phones: half the particles, three streams, five pieces round the foot.

**Ends early.** Everything is a cast of GearFx with the number of the monster in its name. When it leaves, or the contract ends, all of it goes at once.

**Sounds it lines up with.** ColossusWake at Wake 0, ColossusStep at each foot, ColossusRock when a rock meets the ground, ColossusHum while it sleeps, ColossusScratch with the flowers.

**Budget.** At once: getting up 3 parts, 41 particles, 6 beams. Two steps with a boulder 68 parts, 49 particles, 2 beams. Sitting down 2 parts, 48 particles, 2 beams. Asleep with nine flowers 11 parts, 12 particles, 2 beams. Less motion 3, 22 and 5, then 58, 29 and 2, then asleep 11, 6 and 2. One soft light without shadow, for its eyes. Its eyes, its snore and its fireflies stop when nobody is within 230 studs.

**Looking at it without Studio.** `lune run vfx/GearStamp/film stone-wake out.json creatures=<folder of the baked creatures> [calm]` and `python vfx/GearStamp/look.py out.json out.png 4 480`. Other views: stone-step, stone-roll, stone-sit, stone-sleep, and stone-bench for what somebody on the bench sees.
