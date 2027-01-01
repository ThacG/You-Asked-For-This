# Overtime

Ability 1 of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearOvertime_A.png.

**Story.** You slam your time card into a clock that is not there. The day gets longer, and you run on receipts and spite with two punched tapes cracking behind your shoulders. Then the clock wants it back.

**Feelings.** A deep breath, a kick in the back, joy, a smell of burning, and a very long sigh.

**Format.** 10.3 s in the first grade, attached to one avatar. Tapes up to 14 studs long and never the same length. The runner keeps camera and controls.

**Colour jobs.** Ivory is paper. Charcoal is toner: footprints, speed lines, skid marks. Orange (FF8A3C) is time running out, so it is not seen before the last two seconds. No red, nobody is in danger.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | The card goes into a brass punch clock. It is knocked shut, chads spray to one side. |
| 0.15 | Buildup | Scraps on the floor slide towards the heels. |
| 0.25 | Held breath | Everything stands still, the scraps too. |
| 0.35 HIT | The break | Speed on. Both tapes crack out behind the shoulders in 0.06 s, longer than they will stay, and whip back. Two skid marks and a fan of toner behind the heels. One ink frame of speed lines. |
| to the end less 2 s | It runs | Every step prints a smoky shoe of toner and throws chads. The tapes flutter, and every two seconds a strip tears off their ends. |
| last 2 s | It burns | The tapes smoulder from the ends forward, orange edges and ash. A weak orange light at the heels. The lines get short and rough. |
| end | Back | Speed off. The tapes rip off the shoulders, stand in the air for a moment and fall. |
| end to +4 s | Panting | Two puffs of steam with every breath, slower each time. One last chad comes down and lands on your nose. |

**What you see of yourself.** The card pumping in your fist with each step, speed lines only in the outer fifth of the view. **What others see.** A runner with two long, unequal ribbons and a low dark wake.

**Somebody comes later.** Everything hangs on the attributes OverFrom, OverUntil and PantUntil, so the effect starts in the middle.

**Reduced.** Less motion: no speed lines, one tape, half the particles. Fewer flashes: the lines do not flicker. Phones: half the particles.

**Ends early.** The attributes go, and the folder goes with them. Light and view are given back.

**Budget.** Clock and card, four soles, one skid mark, one chad, 60 particles, 4 beams, 1 light.

**Sounds.** OtPunch 0, OtInhale 0.15, OtGo 0.35, OtTick every 0.25 s in the last two seconds, OtRip at the end, OtPant with every breath.

**Looking at it without Studio.** `lune run vfx/GearStamp/film overtime-side out.json [calm] [dark]` plays the real scripts in a small pretend world, and `python vfx/GearStamp/look.py out.json out.png` draws the moments. That shows place, size and timing, not the light and finish of Studio.
