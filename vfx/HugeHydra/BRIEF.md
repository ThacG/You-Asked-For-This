# Hydra: five heads, one body, no agreement

Huge monster 6. Picture: assets/previews/Concept_Effect_HugeHydra_A.png. The monster: Concept_Huge_Hydra_A.png.

**Story.** Two heads want the same builder. They see only the builder, never each other, and then it says bonk. Now it is a matter of principle: steam comes out of their noses, and what they shout can only be drawn as scribbles. After the third time all five lie down and are offended, and a small cloud rains on every second one. Tiptoe past.

**Feelings.** Oh no, two of them. BONK. Hahaha. Are they quarrelling? And at the end: poor thing.

**Format.** A peck is announced for 1.9 s, a quarrel takes 5 s, sulking 30 s. The body pushes itself on every 1.9 s, so that one has to stay cheap.

**Colour jobs.** The ground in its own tones for everything that is torn up. Cream and yellow is the star, once, and only when two heads bump, because that is the moment to learn. Ink with a pale edge is anger. Cream with an orange rim is steam. Grey violet and blue is sulking, which means go. Feathers have the colour of the head they came from. Red is only the rings of SurpriseController.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Peck -0.5 to 0 | It comes down | A torn cream streak behind the head. |
| Peck 0 | The beak | Four small slabs round its cheeks, a ring of dust with gaps, two feathers of its crest. |
| 0.72 | A mouthful | Earth trickles out of its mouth as it goes up again. |
| Bump 0 | BONK | The heads land cheek to cheek. A jagged star stands behind them for 0.54 s and is bigger than both. Feathers in both colours and teal scales fly, six slabs, a wide ring of dust. The two pecks do not show their own. |
| Quarrel 0.7 to 5 | Bad words | One scribble over each of the two heads, a new one every 0.34 s, and it hops. |
| Quarrel 0.95 to 5 | Steam | One head and then the other, every 0.68 s, a jet out of each nostril. |
| Quarrel over | Hmpf | The scribbles shrink away in 0.2 s. The knot stays. |
| The sleepy one wakes up | Pop | Its bubble bursts into bent pieces of skin and four fat drops. |
| Belly -0.5 to 0 | It slides | The ground rises like a bow wave left and right of it, and a roll of dust runs out when it stops. |
| Tear 0 | Two bite | Splinters on both sides, dust round the house. |
| 0.3, 0.65, 0.95 | To me, to you | Three tugs. The cracks run on with each, splinters on the side that wins. |
| 1.2 | Rip | Impact lines for 0.28 s, planks fly, a big cloud. |
| Scrap 0 | Half a house | It breaks into planks, four slabs, dust. |
| Sulk 0.6 to 1.15 | Chins | One chin after the other on the ground, a little dust for each. |
| 1.7, 2.1, 2.6 | It rains | A small cloud over every second head, one after the other, and fat drops onto its crest. One head sighs every 3.2 s. |
| Sulk over | Shaken off | The clouds shrink, two puffs each, one feather of every head. |
| In a building | Through the wall | It pushes twice, then pieces of the wall fly into the room. |

**Reduced.** Less motion: half the particles, no streak, the scribbles do not hop and change every 0.9 s, half the steam, slower rain. Fewer flashes: the star swells and sinks for 0.9 s, and is a third clear. Phones: fewer particles and slabs, as their graphics allow.

**Ends early.** Everything is a cast of GearFx and ends with the contract. HugeFxHydra.gone takes the rest when it leaves. Whoever comes in the middle of a quarrel or a sulk sees it running.

**Sounds it lines up with.** HydraPeck at Peck 0, HydraQuarrel at the start of the quarrel, HydraShuffle with the belly, HydraTear at Tear 0, BoulderLand at Scrap 0, HydraSulk at the start of the sulk. The rip at 1.2 and the pop of the bubble have no sound of their own.

**Budget.** At once: a peck 17 parts, 15 particles, 1 beam. The bump 31 parts, 38 particles, 2 beams. A house torn apart with both halves landing 77 parts at most, 53 particles. The belly 1 part, 17 particles, 2 beams. Sulking 2 parts, 23 particles, 3 signs. Less motion: bump 27 and 22, house 53 and 34. No light of its own.

**Looking at it without Studio.** `vfx/GearStamp/film.luau` has the scenes hydra-peck, hydra-bonk, hydra-belly, hydra-tear, hydra-wake, hydra-sulk and hydra-wall.

## Sounds that are missing

| Name | When | Length | What one hears |
| --- | --- | --- | --- |
| HydraBonk | Bump 0 | 0.9 s | Two thick wooden bowls knocked together, hollow and dry, and after it a short rubbery wobble. Funny, it does not hurt. |
| HydraRip | Tear 1.2 | 1.3 s | A crate of planks torn in two with one pull: a fast crack, splitting wood that gets higher, then four or five boards that drop. |
| HydraPop | The sleepy one wakes up | 0.5 s | A fat soap bubble that bursts close to the ear, wet and round, with two drops after it. |
