# Emergency slide

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearSlide_A.png. Models: assets/previews/Concept_Gear_Slide.png.

**Story.** Every office has one and nobody has ever been allowed to touch it. One kick, and a brown case the size of a lunch box spits out thirty studs of rubber. Each piece slaps down in front of the last one, over the gap, onto the roof or down to the next floor. It holds you. It does not hold a monster with claws. When its air is gone it rolls itself up again, and the case swallows it and burps.

**Feelings.** Click, FWUMP, slap slap slap, wheee, pfff, burp.

**Format.** 0.8 s until it holds, then 20, 25 or 30 s, gone 1.55 s after its end. It is 8 to 40 studs long, 7.9 wide, in pieces of 5 studs. Who comes later gets it from the part in GearWorld, lying there finished.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | The case lands at the feet, its lid jumps open, a fat orange roll looks out. |
| 0.18 to 0.28 | Held breath | The case crouches, the roll is pressed flat. |
| 0.28 to 0.8 | It unrolls | The roll shoots away and leaves one piece after the other behind it. Each piece is flat first, slaps down with dust at both sides and swells to its full size a moment later. |
| 0.8 HIT | It holds | The tongue hits the far end, one wave runs back through the whole length, dust jumps on both sides, a warm light flares once, and it is solid. |
| Until the end | In use | It sags a little where somebody stands. Downhill people slide on their seats with both arms up, lines of wind beside them, and the own view opens a little. A small monster loses both feet, lies on its back and gets up again. |
| The last 2 s | Out of breath | The tubes get soft, thin air whistles out of the seams, patches flutter. |
| The last 0.5 s | The joke | It rolls itself up from the far end and is swallowed, the lid shuts, the case hops and burps one puff of dust. |

**Colour jobs.** Orange rubber is what holds you. Ivory is the way to go. Cream lines are air. Nothing glows.

**Reduced.** Less motion: no roll, no dust, no light, nobody sits down, the view stays. The pieces grow in order and shrink again. Monsters only lean. Phones: no light, no lines behind the roll, a third of the dust.

**Budget.** 18 parts for 27 studs, 49 particles, 66 on level ground, 3 beams, one light that burns for 0.4 s. With less motion 12 parts and 1 particle. Measured by film.luau.

**Ends early.** If it never held, it is gone at once. Torn by claws, trodden flat or past its time: it rolls itself up, 0.28 s later when somebody made it flat. Whoever is on it falls from where they are. Leaving the contract takes it away without a word.

**Sounds.** SdClick 0, SdUnroll 0.28, SdHit 0.8, SdRide while the own player slides, SdSlip for each monster, SdLeak 2 s before the end, SdWind with the end, SdShut 1.05 and SdBurp 1.28 after it.

**Looking at it without Studio.** `lune run vfx/GearStamp/film slide out.json`, as for the [glue](../GearGlue/BRIEF.md). The same with slide-picture, slide-own, slide-case, slide-up, slide-level, slide-flat and slide-later, and with the words calm, dark and shop.
