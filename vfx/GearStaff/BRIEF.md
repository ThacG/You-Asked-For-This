# Staff entrance

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearStaff_A.png.

**Story.** Somebody only carries the handle. They throw it, and it stops in the air as if there were a door. Then the door comes too, straight from above and in a bad mood. Behind it is the capsule. For staff only, which seems to include everybody who is chasing you.

**Feelings.** A handle? It hangs there. Bang, a door. It shakes the dust off. Click, green. Light, and home is on the other side. Everybody through. Red. Clunk. And the handle comes off.

**Format.** 2 s until it opens, 10 to 14 s open, 1.8 s until it is gone. Two doors do everything at the same time, one here and one beside the capsule.

| Seconds | Beat | What happens |
| --- | --- | --- |
| −2.0 | Trigger | The handle flies out of the hand, round and round. |
| −1.5 | Stops | It stops dead at the height of a handle and wobbles. Somebody tries it once. Nothing there yet. |
| −0.95 | Slams | The whole door falls 26 studs in a sixth of a second, a little crooked, and breaks the floor. |
| −0.7 to −0.3 | Shakes | It shakes itself like a wet dog, dust flies off on both sides. |
| −0.24 | Green | The lamp goes on. Nothing moves. |
| 0.00 HIT | Opens | The leaf bursts open and swings past its stop. Warm light falls across the floor, loose sheets are drawn in, and behind the door is the capsule. |
| While it is open | Draught | Now and then a sheet slips through. Whoever goes through makes the leaf swing. |
| The last 2 | Red | The lamp blinks red and ticks. |
| The end | Shuts | It slams, locks itself twice, the handle falls off and bounces, and the door falls over backwards. |

**Colour jobs.** Grey steel is the door, the warm light is home, cold blue light is where you come from. Green is open, red is nearly shut, and the lamp blinks and ticks as well.

**The view through the door** is a picture on a plane 4 studs behind the opening, moved for every frame so that it shifts like a real room. Both pictures are our own captures, baked by assets.py.

**You see** the door seven to nine studs in front of you, the capsule in it, a strip that wipes your view, and then the real capsule. **Others see** you being swallowed and thrown out.

**Reduced.** The door fades in, no fall, no dust, no sheets, no push, the lamp blinks slowly.

**Budget.** Two doors of five models, about 10,000 triangles each, 18 broken tiles, four small lights, no emitter runs. Weak devices get fewer tiles, no draught and no light at the far door.

**Sounds.** SfToss at −1.95, SfStop at −1.5, SfSlam at −0.95, SfShake at −0.6, SfLamp at −0.24, SfOpen at 0, SfBlink in the last 2 s, SfShut, SfLock, SfTing and SfFall at the end, SfGo and SfOut for everybody who goes through.
