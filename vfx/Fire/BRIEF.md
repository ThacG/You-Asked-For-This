# Fire

Picture: assets/previews/Concept_FX_Fire_A.png. Props.flames draws everything that burns on the spot, Props.breath the dragon. The server decides what burns, how long and whom it hurts, see CurseService, Moves.Breath and PlaceActs.

**Story.** A campfire is a small promise: as long as it burns, the thing between the trees stays there. It eats its wood from the bottom, licks upwards, leans in the draught and throws a spark now and then. A torch is the same promise on a wall, only smaller. The dragon breaks it. It breathes in, and out comes a ball of burning gas that opens, folds over itself and is pushed on by the next one.

**Feelings.** Warm and safe beside the campfire. Jump away from the dragon.

**Format.** Campfire 7 studs high, torches 2 to 3.5, burning furniture 4.5 to 8. The breath is 44 studs long, as thick as an arm at the mouth and 7 studs wide at its front, which is the width that hurts.

**Colour jobs.** Pale yellow is the hottest and always sits at the source: the wood, the bowl, the mouth. Orange is the body, dark red the end. So the colour alone says which way the fire goes. Smoke is grey and thin. No blue, no mint. Only a candle in the graveyard burns mint, because it means a good offer.

| The breath, seconds from the strike | Beat |
| --- | --- |
| -1.15 to 0 | Trigger. The dragon stops, turns to you and the strip on the floor fills up. Unchanged. |
| 0 to 0.1 | Anticipation is over: the sound, and a pale core in the mouth. |
| 0.1 to 0.6 | Balls of fire leave the mouth one behind the other. The first one is where the danger is, at the same speed, and a light flies with it. |
| 0.6 to 1.0 | The mouth is empty. The tail follows, so the way behind it is free again and looks free. |
| 1.0 to 1.1 | Gone. What it has set alight burns on by itself. |

**A standing flame** has one film of two seconds that loops, every picture starts somewhere else in it. Campfire: a wide fire behind, a small bright one in front, sparks, one thin column of smoke, the light breathes. In the last three seconds the light gets weaker, then everything stops and one puff is left.

**Pictures.** `Fire.png`, a loop, and `Breath.png`, one ball that ends while it still burns, so the dangerous front is never only smoke. Until they are uploaded a live game keeps the painted flames.

Limits: a torch 2 to 4 pictures, the campfire about 5 flames, 10 sparks and 5 puffs, the breath 18 balls. Less movement halves all of it. Everything hangs on its own part and goes with it.
