# Haunted house: it was never a house

Huge monster 3. Picture: assets/previews/Concept_Effect_HugeHouse_A.png. The monster: Concept_Huge_HauntedHouse_A.png.

**Story.** An old house smokes peacefully. Then the smoke stops. It is holding its breath, because you are standing in its living room. It shakes the leaves off, tears itself out of the ground, roots and all, and stomps away puffing like an angry locomotive. If it finds you it sits down, and its skirts fly up.

**Feelings.** Cosy. Wait. Where did the smoke go. AAAH. And from outside: hihihi.

**Format.** Getting up 1.8 s plus 1 s of rising, a step every 1.25 s, sitting down 1.6 s plus 2 s. 20 studs wide, 44 high. Smoke is seen from 130 studs away and says what mood it is in.

**Colour jobs.** Autumn leaves, rust and amber, are its own: only this monster has them. Brown earth hangs below it. Smoke is lilac cream when it is calm and plum when it is angry. Red is only the rings on the ground.

| Seconds | Beat | What happens |
| --- | --- | --- |
| Still | Cosy | One fat round cloud leaves the chimney every 1.3 s and drifts off. |
| Stir 0 | Trigger | The smoke stops. Nothing else. |
| 0.35, 0.85, 1.25 | Buildup | Three jolts, sooner each time. With each, dust falls from under the roof, leaves jump off the ivy and a crack runs on round its foundation. |
| 1.5 to 1.8 | Held breath | Still. |
| 1.8 UP | The break | Four waves of the ground shoot up at its corners. Paving and boards fold up all round its foundation in a square, leaves burst out on all sides, the chimney lets go of everything it held back in one plum blast. |
| 1.8 to 3.2 | It rises | Earth pours from under it in four streams, clods fall. |
| each step | Stomp | Four big slabs tip up round the ball of the foot, six cracks run out 15 studs, a ring of cloud rolls away on all sides, and for a quarter of a second cream lines stand behind the foot, as in picture 2. The leaves that lie there hop. It reads from 45 studs away. The chimney puffs: two angry clouds, short and hard, in time with the feet. |
| SIT | On somebody | A skirt of dust shoots out on four sides, wide and low. No slabs here: they would stand in its garden and hide the door. Leaves fly up to the windows and come down for two seconds. Two seconds later a smoke ring from the chimney: burp. The cosy clouds wait until it is out. |
| Sleep | Coda | Slow curls that roll up like a snail, one for each breath. |

**Reduced.** Less motion: half the leaves and dust, no jolts of the cracks. Fewer flashes: the lines of the step are half clear. Phones: half the particles.

**Ends early.** Smoke is a pool of clouds that goes with the house.

**Sounds it lines up with.** HouseRise at Stir 0, HouseStep at each step, HouseSit at SIT, HouseSnore with the curls.

**Budget.** At once: getting up with the first steps 114 parts, 106 particles, 16 beams. Sitting down 3 parts, 72 particles. Asleep or still 1 part, 4 particles. Less motion 90, 68 and 14 when it gets up. No light.

**Looking at it without Studio.** `lune run vfx/GearStamp/film house-rise out.json creatures=<folder of the baked creatures> [calm]` and `python vfx/GearStamp/look.py out.json out.png 4 480`. Other views: house-near, house-sit, house-sleep.
