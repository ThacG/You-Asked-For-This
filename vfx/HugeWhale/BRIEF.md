# Sky whale: everything in, and then achoo

Huge monster 10. Picture: assets/previews/Concept_Effect_HugeWhale_A.png. The monster: Concept_Huge_SkyWhale_A.png.

**Story.** An old collector swims through the evening and smokes its chimney. What it likes it breathes in, sheds and builders alike, and in its belly there are armchairs. But there is also a pepper mill. Three turns, and the whole sky holds its breath: ahh. Aaahhh. Then everything it ever took comes back at once.

**Feelings.** How beautiful. Hold on to something. Oh, it is cosy in here. Hihi. ACHOO.

**Format.** The swirl is announced for 2.5 s, whoever it takes rises for 1.6 s. Tiles are announced for 1.8 s. It goes ahh for 2 s and has the hiccups for 36 s. Nothing may hide the view of somebody in its belly or on the way there.

**Colour jobs.** Pale cream and light blue is air that moves. White with a lilac shade is its chimney, it means all is well. Dark specks are pepper and nothing else. The one big cream cloud is the sneeze, once. Blue grey bubbles are hiccups. The ground and the roof tiles have their own tones. Red is only the rings of SurpriseController.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Swimming | It smokes | Three white puffs out of the chimney and a pause, like somebody with a pipe. |
| Swirl -2.5 to -1.6 | The air turns | Leaves and dust run round the ring and inwards. |
| -1.9 to 0 | The funnel | Seven broad swooshes of wind climb one after the other, wide at its mouth, narrow at the ground, with gaps. Clods turn in them and rise. |
| 0 to 0.3 | Slurp | The ribbons are pulled up into its mouth from below. A ring of dust jumps, and what was there goes up in pieces. |
| 0.35 | Mmh | A small puff at its moustache. |
| Tiles -1 to 0 | Its belly is full | Three roof tiles and a plank come off its belly and fall. |
| Tiles 0 | Crash | They break, a small ring of dust, crumbs. |
| Pepper | One more turn | Dark specks and a small puff over the mill. |
| Ahh -2 to -0.25 | It breathes in | Streaks of wind and pepper run into its mouth, three times and faster each time. The chimney stops, and its last puff hangs there. |
| Ahh -0.25 to 0 | Held breath | Nothing. |
| Achoo 0 | ACHOO | A cloud like a cone, 50 long, twice that for the grown one, shoots out of its mouth, with impact lines round it. Whoever looks straight at it sees a round cloud. At the same time the chimney pops: soot and a ring of smoke. |
| 0.3 to 1.6 | It rolls on | Nine puffs run on from the cone and get thin. Grass and dust are blown away under it. |
| From the chimney | Everything back | A puff for every thing that leaves, a torn streak behind it, and where it lands it breaks into planks. |
| Hiccups, every 3.2 s | Hic | A blue grey bubble pops out of the chimney with its hop, grows, climbs and bursts. |
| In a building | It looks in | Plaster trickles round the hole in the ceiling. |

**Reduced.** Less motion: half the particles, three swooshes that turn slowly, no streaks, the cone grows softly. Fewer flashes: no impact lines. Phones: fewer particles and clods, as their graphics allow.

**Ends early.** Everything is a cast of GearFx and ends with the contract. HugeFxWhale.gone takes the rest when it leaves. Whoever sits in its belly or is on the way up does not see the ribbons, and nothing big comes closer than 9 studs to any eyes.

**Sounds it lines up with.** WhaleSuck at Swirl -2.5, WhaleSlurp at Swirl 0, WhaleCrumb at Tiles 0, WhaleMill with every turn, WhaleAhh at Ahh -2, WhaleAchoo at Achoo 0, WhaleSpout where things land, WhaleHic with every bubble, WhaleSong while it swims.

**Budget.** At once, with its smoke: swimming 1 part, 5 particles. The swirl 11 parts, 31 particles, 7 beams. Tiles 13 parts, 17 particles. The sneeze with its things in the air and on the ground 46 parts, 42 particles, 6 beams, 2 signs. Hiccups 1 part, 2 particles, 3 signs. Pepper 2 parts, 20 particles. Looking in 1 part, 26 particles. Less motion: swirl 9, 19 and 3, sneeze 36, 28 and 3. No light at all.

**Looking at it without Studio.** `vfx/GearStamp/film.luau` has the scenes whale-swim, -suck, -crumb, -sneeze, -hic, -mill and -peek.

## Sounds that are missing

| Name | When | Length | What one hears |
| --- | --- | --- | --- |
| WhalePop | Achoo 0, at the chimney | 0.7 s | A cork out of a chimney: a hollow pop, then a short cough of soot. It sits on top of WhaleAchoo, so no low end. |
| WhaleBubble | The big bubble bursts, 2.4 s after WhaleHic | 0.4 s | One fat soap bubble that bursts, wet and small, with a tiny drop after it. |
| WhaleTile | Tiles 0 | 0.9 s | Three clay roof tiles break on the ground one right after the other, and one piece rolls on. Only if WhaleCrumb is the letting go and not the breaking. |
