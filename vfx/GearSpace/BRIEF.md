# Personal space

An ability of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md), wished for by Thac on 2 January 2027. Picture: assets/previews/Concept_Effect_GearSpace_A.png.

**Story.** Everybody at work stands too close. You lift one hand, and the whole room understands.

**Feelings.** Too close, breath held, NO, room, quiet satisfaction.

**Format.** 0.85 s until the blow, gone after 6 s. 26, 30 or 34 studs. Rules: src/run/server/Gears/PersonalSpace.luau, flights in Blow.luau.

| Seconds from the blow | Beat | What happens |
| --- | --- | --- |
| −0.85 | Trigger | Both arms are drawn in, as if somebody had come much too close. Air runs in from all sides. |
| −0.4 | Buildup | Whoever is near hangs a little above the ground, tilted. |
| −0.2 | Held breath | Nothing moves. |
| 0 HIT | No | The hand goes up. A thin dome jumps out, white streaks fly outwards, the floor breaks up in a ring of plates and a wall of dust rolls away. Monsters, colleagues and loose loot fly head over heels. |
| 0.5 | The joke | PLEASE KEEP YOUR DISTANCE is taped to the floor, with two shoes in the middle. |
| 1 to 2.3 | Echo | The dust thins out, stones settle. |
| 4.6 | Back | The plates sink, the tape fades. |

**Colour jobs.** Ivory is force, warning yellow is the rule on the floor, the dome has the blue of the ability. Plates and dust take the colour of the floor, one of eleven ready-made tones, because a model with a picture cannot be tinted.

**No film.** It is a quick defence and has to be readable at once. The caster sees their own hand.

**Reduced.** No hanging, no streaks, nine plates, thinner dust, no push of the view.

**Budget.** Up to 48 parts, one light, see tests/gear-client.luau.

**Sounds.** SpIn, SpHit, SpSlabs, SpSign, SpSink, SpThud. All are stand-ins until they are made.

**Not seen yet.** A hall with a roof, a phone, reduced effects, a second player who flies.
