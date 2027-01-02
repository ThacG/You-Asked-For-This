# Firm handshake

An ability of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md), wished for by Thac on 2 January 2027. Picture: assets/previews/Concept_Effect_GearShake_A.png.

**Story.** A polite colleague rolls up one sleeve. There is one punch, and nobody is hit by it. The air does the rest, down the whole street and up into the clouds.

**Feelings.** Calm, oh, quiet, ALL of it, empty street, sunshine.

**Format.** 0.95 s until the punch, gone after 6.6 s. 60, 80 or 110 studs long, 14 wide. Rules: src/run/server/Gears/FirmHandshake.luau, flights in Blow.luau.

| Seconds from the punch | Beat | What happens |
| --- | --- | --- |
| −0.95 | Trigger | The film shows the caster from the front. The sleeve is rolled up. |
| −0.48 | Buildup | Over the shoulder. The fist goes back, air gathers round it. |
| −0.22 | Held breath | No movement and no sound. |
| 0 HIT | Punch | The body is one straight line. The gust runs to its end in 0.42 s, rings of wind stay along its way, a groove opens behind it and plates stand up on both sides. Whoever stood in front of the fist flies to the end. |
| 0.5 | Echo | Where there is a sky, the clouds open and light falls onto the end of the street. |
| 0.65 to 0.95 | Back | The film flies back into the own head. The arm is still stretched out, the sleeve is in rags. |
| 5 | Gone | Groove and plates sink, the clouds close. |

**Colour jobs.** Ivory and a cool blue are wind, gold is only the light at the end. The ground keeps its own colours, road and pavement each theirs.

**The film** is only for the caster, short, with src/run/client/GearFilm.luau. It looks for free directions first and comes closer when there is a wall behind.

**Reduced.** No film, one ring, fewer plates, no sky and no rags.

**Budget.** Up to 100 parts, one light, see tests/gear-client.luau.

**Sounds.** SkRoll, SkPull, SkHit, SkTunnel, SkPlough, SkSky. All are stand-ins until they are made.

**Not seen yet.** Indoors, on a slope, a phone, reduced effects, a second player.
