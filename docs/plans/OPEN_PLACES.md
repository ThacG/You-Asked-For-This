# Open places

Thac on 30 December 2026: not every map needs walls. Beach, desert and similar places are flat, open ground, still made from a seed. Places and models have to be recognised at first glance and look realistic.

**Status:** designed, being built.

## How an open place is made

- The board of 40 stud squares stays, because hunters, loot and the clock depend on it. Squares side by side are simply open ground now.
- The ground is Roblox terrain with real materials: low dunes or furrows that never hide a danger, paths, and grass that moves.
- The edge of the map is something real: cliffs, dunes, the sea, a forest edge, a stone wall. Never an invisible wall in open ground.
- A small safe room is a real building with one door. Hunters stay out, as before.
- Long views are cut by things that belong there: rocks, dunes, corn, tents, wrecks. The rule tests measure it.
- Every place has one landmark that can be seen from everywhere, so nobody gets lost.
- Every place has its own sky and time of day.

## Places

| Place | Time and light | Landmark | Only here |
| --- | --- | --- | --- |
| Beach | Bright morning | Lighthouse | A tide comes in, and surfing is faster than running |
| Desert | Hard afternoon sun | A crashed cargo plane | Digging for buried treasure. A sandstorm hides everybody from everybody. |
| Farm | Golden evening | Red barn and windmill | Corn hides whoever sneaks, and shakes where somebody runs |
| Graveyard | Full moon, fog | Big mausoleum on a hill | Hands come out of the ground and hold whoever stands still, hunters too |
| Forest | Night with moonlight | Ranger tower | Campfires keep hunters away |

## Models

- True proportions next to a person of 5.2 studs. Uneven, used and weathered, never a row of identical copies.
- The silhouette alone says what it is, from 60 studs away.
- Limits: 20,000 triangles for a landmark, 8,000 for a normal model or creature, 3,000 for small things that repeat.
- Colours carry their material, such as `red:paintwood`. `scripts/materials/bake.py` turns that into real wood, metal, cloth and stone with shadows, worn edges and dirt.
- A safe building is one model of 38 x 38 studs with a real, empty inside and one door in the middle of its front.
