# Desk fan

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearFan_A.png. Models: assets/previews/Concept_Gear_Models3.png.

**Story.** An old office fan that was always too strong for its desk. You throw it down, it lands on its four rubber feet and clicks itself on. The blades jerk once and stop. It leans back and breathes in. Then it blows everything off the floor, itself included, and from then on it works hard to stay where it is.

**Feelings.** Thud, click, huh?, WHOOOSH, hold on to your hat.

**Format.** 0.6 s until the wind, 10 to 14 s of wind, 1.6 s to die. 24 to 34 studs long and 20 degrees to either side. Everybody near sees it. Only who stands close feels it in the view.

**Colour jobs.** Cream lines are the wind, and only the wind. Orange are the blades, so that it is clear where it comes from. Brass and ivory are the fan. The dust is mixed from the colour of the floor. No light.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | It leaves the hand in a small bow, turns once and grows to its size. |
| 0.30 | It lands | Flat to two thirds, up again, still. Dust to both sides. |
| 0.38 | Click | It nods. The blades jerk a quarter turn and stop. |
| 0.45 to 0.60 | It breathes in | It leans back and gets flat, leaves before it fly towards it. The last 0.05 s nothing moves. |
| 0.60 HIT | The gust | It is thrown back on its heels. Eleven drawn lines shoot out of the hub to the far end in 0.13 s and let go. A wave of dust runs along the floor and leaves it clean: a bright wedge with swept dust at its edges, which is exactly where it blows. |
| 1.0 on | It blows | Eight long lines that wander and scroll, and where they end, curls that roll up and let go. Forms, leaves and crumpled paper fly along. The cage rattles, and now and then it hops back and creeps forward again. |
| Somebody in it | Against the wind | Small monsters lean far back with their heels in the dust. Large ones only a little. People on the ground hold an arm before the face, people in the air sail with one hand on the hat. |
| The time is over | It dies | The lines get thin in 0.3 s. The blades slow down, hiccup backwards once, and stop after 0.9 s. It sinks into itself and sighs one little puff. At 1.6 s it is gone in scraps, at 3 s the floor is as before. |

**When it is kicked over.** It tips over its edge, bounces, and its own blades drag it round on the floor in three little hops before it gives up.

**When a giant treads on it.** Flat in 0.05 s, as broad as a pizza. The blades get away upwards like a helicopter, come down beside it and spin out.

**What the world does.** Loot slides, moved by the server. The clean floor lies on each step and slope for itself.

**What you see of yourself.** In the air the view gets 4 degrees wider. Whoever stands in the wind sees its lines half as thick.

**Reduced.** Less motion: no gust, no curls, no rattle, four thin lines and a clean floor that fades in. Phones: five lines, two curls, fewer leaves.

**Budget.** 14 parts, 8 beams, 60 particles, one Highlight, no light. Measured by film.luau: 14, 8 and 56.

**Ends early.** A new contract, going down and leaving: it goes at once. Whoever comes later sees it blow, because it hangs on an unseen part in the map with its times.

**Sounds.** DfThud 0.30, DfClick 0.38, DfGust 0.60, DfBlow every 1.9 s while it blows, DfStop at the end, DfCrash when it is kicked over or flattened.

**Looking at it without Studio.** `lune run vfx/GearStamp/film fan-side out.json`, as for the [glue](../GearGlue/BRIEF.md). The same with fan-picture, fan-own, fan-end, fan-over and fan-flat, and with the word calm.
