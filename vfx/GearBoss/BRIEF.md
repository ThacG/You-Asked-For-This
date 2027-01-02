# Inflatable boss

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearBoss_A.png. Models: assets/previews/Concept_Gear_Boss.png.

**Story.** A flat rubber square with a valve. You throw it and it blows itself up into the boss, three times as tall as you. Every monster near has something to tell him at last. He gets fuller with every argument, until the seams strain. Then he bursts, and the longest raspberry in the history of the company pushes everybody away. The last rag comes down with the moustache on it.

**Feelings.** Plop, pfff, who is that?, oh no, BANG, pfffrrrt.

**Format.** 0.95 s until he is full, 7 to 8.5 s on his feet, 3.4 s after the bang. He stands on an unseen part in workspace.GearWorld, so whoever comes later sees him too. Only the server says when he bursts, until then he holds his breath.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 to 0.14 | Trigger | The folded pack turns over in the air and slaps on the floor. At 0.21 its valve pops. |
| 0.33 to 0.95 | He swells | First high and thin, then broad, arms one after the other, the head last, the tie unrolls. Each goes past its size and back, each pushes dust away. |
| 1 on | They argue | Monsters lean over and hop with every word. Bubbles with scribbles fly to him. He nods, shakes his head, wobbles and gets 2 percent fuller, 16 at most. |
| The last 1.2 s | Too full | He gets a fifth broader, his head sinks in, his arms stand up. Air whistles out of four seams, the tape lets go and sails off, the plug dances, the floor is swept. |
| The last 0.14 s | Held breath | Nothing moves, the air stops, and the plug stands up. |
| HIT | Bang | One ink frame for whoever put him there, a jagged star, seven rags, curls of air, a ring of dust up to 40 studs wide. The plug flies like a cork. |
| 0.04 to 1.6 after it | Raspberry | His head and one sleeve shoot round the room on a string of little clouds, flutter and flop down. |
| 0.35 to 2.2 after it | The moustache | The last rag swings down with it, lies there for a second, and is gone at 3.3. |

**Colour jobs.** Charcoal and white rubber are him. Orange is only his tie and the plug, so the eye is on what gives way first. Cream lines are air. Sand is the floor that answers.

**What you see of yourself.** The view narrows a little in the held breath and is pushed at the bang, up to 60 studs away. People near him sail through the air with their arms out.

**Reduced.** Less motion: no wobbling, no hops, two calm jets, no star and no curls. At the bang his empty skin sinks down where he stood. Phones: three jets, four rags, no light.

**Budget.** 14 parts, 4 beams, 50 particles, one light, one Highlight. Measured by film.luau. Triangles altogether 7,500 while he stands.

**Ends early.** Something sharp, a stamp, the bang of another boss or the foot of a giant bursts him at once. A new contract takes him away without a bang. When whoever threw him goes down before he is full, he is gone.

**Sounds.** BoSlap 0.14, BoFill 0.33, BoTalk with every word, BoCreak 1.2 before the bang (1.06 long, so that it stops dead), silence for 0.14, BoBang and BoRasp at the bang, BoFlop when the tape goes and when he lands.

**Looking at it without Studio.** `lune run vfx/GearStamp/film boss out.json`, as for the [glue](../GearGlue/BRIEF.md). The same with boss-picture, boss-own, boss-near, boss-later and boss-flat, and with the words calm and shop.
