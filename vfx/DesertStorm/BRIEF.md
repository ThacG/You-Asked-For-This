# Sandstorm and spade

Picture: assets/previews/Concept_DesertStorm_A.png. The server decides both, see OpenActs. The client only shows them.

## Sandstorm

**Story.** The brown wall on the horizon has stood there all evening. Now it moves. First only the ground creeps, then the light goes, then sand flies past flat and fast and everybody leans into it. Lamps are the only thing left to walk by. It lets go as if nothing had happened, and what was dug is buried again.

**Feelings.** Unease, hurry, blindness, relief.

**Format.** 6 seconds of warning, 20 seconds of storm, whole map, every player for themselves. The player keeps the camera. Safe buildings and the capsule stay clear inside.

**Colour jobs.** Ochre is the sand. Warm yellow from lamps and loot is what guides you. Mint still means home. Saved for the peak: the pale, almost white gust.

| Seconds | Beat |
| --- | --- |
| 0 to 2 | Trigger. Thin snakes of sand creep over the ground, all one way. Horn. |
| 2 to 6 | Buildup. The snakes get longer and faster, the first dust curls off the dunes, the light turns brown. |
| 6 | The break. A pale front rolls over you, once, from the side the wind comes from. |
| 6 to 24 | The world inside it. Streaks of sand flat and fast, thick banks of dust drifting through, a gust every 4 seconds, something light tumbles past. |
| 24 to 26 | The world comes back. The streaks get rare, the last bank drifts off, the light returns. |
| 26 to 30 | One thin snake of sand still runs over the ground, slowly. |

**Parts.** One emitter box around the camera on the side of the wind: creep on the ground, streaks, banks. One gust at a time. Nothing indoors: whoever has a roof overhead sees none of it.

## Spade

**Story.** Somebody digs like a dog. Sand flies backwards in fans, the heap grows, and then metal hits something.

**Colour jobs.** Dark damp sand from below, dry ochre on top. Yellow only when something is found, red only for scorpions.

| Seconds | Beat |
| --- | --- |
| 0 to 2.2 | A fan of clods and sand every 0.42 seconds, thrown to one side in an arc, a puff at the hole |
| 2.2 | A clack. The last and biggest throw. |
| 2.2 to 3 | Found: a short yellow glint out of the hole. Nest: dark dots scatter out in all directions. Bones: only dust that falls back. |

Limits: at most 14 emitters alive, nothing past 130 studs, reduced motion halves the particles and leaves out the gusts. Both end when the storm attribute goes, the player stops digging, or the map is cleared.
