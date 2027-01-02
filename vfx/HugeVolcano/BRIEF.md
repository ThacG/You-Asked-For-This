# Walking volcano: it should not have eaten that

Huge monster 9. Picture: assets/previews/Concept_Effect_HugeVolcano_A.png. The monster: Concept_Huge_Volcano_A.png.

**Story.** A mountain with a bad stomach. It walks carefully, so that nothing spills, and now and then it has to burp. Then both hands go to its belly, its cheeks swell, everybody runs, and it cannot hold it. Afterwards it feels so much better. Run round it until it is dizzy and it falls over, smiles and snores little smoke snails into the sky.

**Feelings.** Poor thing. Uh oh. RUN. Well, that is out. And at the end: sleep well, mountain.

**Format.** A step is announced for 1.8 s, a burp flies for 1.5 s, holding its belly takes 2.6 s, a lake stays for 12 s. Falling over takes 2.2 s, it sleeps for 36 s.

**Colour jobs.** Orange and honey are lava, and lava is hot: there is no other orange here. Grey with an orange belly is the cloud of the eruption, once. Pale grey curls are something that cools down. Yellow stars say dizzy, go on. Lilac grey is sleep. The ground in its own tones is weight. Red is only the rings of SurpriseController.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Step 0 | A mountain puts its foot down | Four slabs beside the sole, a low ring of dust, crumbs. Four embers jump out of its cracks. |
| Burp -1.5 to 0 | One got away | A puff at its mouth, then a fat glob with a dark edge, a torn orange tail behind it and drops that fall off. |
| Burp 0 | Splat | A crown of lava tongues jumps up at the edge and falls back in 0.5 s, drops fly. |
| Lake 0.5 to 12 | It cools down | One pale curl of steam every 1.5 s. At the end a last puff. |
| Belly -2.6 to 0 | It tries to hold it | Its crater hiccups at -2.6, -1.9, -1.35, -0.9, -0.55 and -0.3: each puff is bigger and darker than the one before, and brings more embers. Crumbs hop round its feet. |
| Belly -0.2 to 0 | Held breath | Nothing. |
| Belly 0 to 1.6 | It cannot | Five thick crooked tongues of lava out of the crater, each with its own time. Over them the big cloud, lit orange from below. Glowing stones fly in arcs and lie there. One warm light that swells. |
| Belly 1.6 to 3 | Ahh | The tongues fall back, the cloud breaks into four puffs that drift away. One small ring of smoke at 2.8. |
| Sit 0 | It sits down | Six slabs, cracks, a wide ring of dust. |
| It turns after them | Dizzy | Up to three yellow stars circle over its head, one more with every third of the way. Dust round its feet. |
| Fall 0 | Over it goes | Eight slabs, cracks, clods and the widest cloud, a star behind its head. |
| Sleep | Snore | Every 5 s a slow curl out of its crater, and for the first 5 s the stars still circle. |
| In a building | Through the wall | Crumbs twice, then pieces of the wall fly into the room. |

**Reduced.** Less motion: half the particles, no tails, the tongues rise softly and there are three of them, no embers, slow stars. Fewer flashes: the light stays at a third, the star swells and sinks. Phones: fewer particles, slabs and stones, as their graphics allow.

**Ends early.** Everything is a cast of GearFx and ends with the contract. HugeFxVolcano.gone takes the rest when it leaves. Whoever comes late sees the lakes steam, the stars or the snoring, and not what is over.

**Sounds it lines up with.** PeakStep at Step 0, PeakBurp at Burp -1.5, PeakSplat at Burp 0, PeakHeave at Belly -2.6, PeakSpew at Belly 0, HouseSit at Sit 0 and Fall 0, PeakDizzy at Fall -2.2, PeakSnore with every curl, PeakRumble at the wall.

**Budget.** At once: a step 21 parts, 21 particles. Two burps 3 parts, 18 particles, 2 beams, 2 signs. The eruption with six globs in the air and the thump after it 55 parts, 63 particles, 11 beams, 7 signs, 1 light. The fall 62 parts, 34 particles, 3 beams, 4 signs. Sleeping 1 part, 2 particles. Less motion: eruption 44 and 34, fall 50 and 26. One light, 58 studs, for 1.9 s.

**Looking at it without Studio.** `vfx/GearStamp/film.luau` has the scenes volcano-step, -burp, -heave, -daze and -wall.

## Sounds that are missing

| Name | When | Length | What one hears |
| --- | --- | --- | --- |
| PeakHic | Belly -2.6 to -0.3, six times | 0.4 s | A deep hiccup with a puff of steam, as if a boiler had swallowed something. It is played a little higher each time. |
| PeakFall | Fall 0 | 2 s | A mountain sits down on its back: a deep soft thump, rocks that roll, and a ski hut whose bell rings once at the end. |
| PeakSteam | Lake over | 1 s | Hot stone that goes cold in a puddle: a hiss that gets thinner and ends with a small crack. |
