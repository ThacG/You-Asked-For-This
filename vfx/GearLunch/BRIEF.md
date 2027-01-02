# Lunch break

An ability of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md), wished for by Thac on 2 January 2027. Picture: assets/previews/Concept_Effect_GearLunch_B.png. Models: assets/previews/Concept_Gear_Lunch.png. The first ability with a short film of its own.

**Story.** You press the crown of a pocket watch. Somewhere a gong strikes noon, and everything round you goes to lunch in the middle of whatever it was doing. You do not. When the break is over, everybody who stood still holds half a sandwich.

**Feelings.** Click, tick tick tick, stillness, BONG, silence, mine, crack, oh.

**Format.** 1.5 s until the blow, then 4, 5 or 6 s, gone 1 s after the end. Everything within 32 studs, as a ball. **Outside the ball nothing changes, no colour and no light** (Thac). Rules: src/run/server/Gears/LunchBreak.luau and src/run/shared/LunchRules.luau.

| Seconds from the blow | Beat | What happens |
| --- | --- | --- |
| −1.5 | Trigger | The film begins close to the works of the watch. Cog wheels turn, the hands run backwards. |
| −0.9 | Buildup | From the side: three brass hoops spin round the caster like a gyroscope, faster and closer, papers are drawn in. |
| −0.25 | Held breath | Everything stands still, the hoops too. |
| 0 HIT | Noon | A clock tower of brass jumps up behind the caster, its glass cracks. A wall of ivory light runs out to the edge in 0.25 s. What it passes turns steel blue and ivory and stops. Stones of a clock face break out of the floor, numerals burn in. |
| 0.42 | Lock | The hoops hit the edge of the ball and stay there. Between them stands a vault of leaded glass. The edge on the ground burns gold. |
| 0.75 | Back | The film ends with a short flight back into the own head. |
| To the end | Lives | Dust, papers and stones hang in the air. Steps leave golden prints. The watch in the hand is the timer. |
| The last second | Warning | More and more cracks. |
| The end | Back | The panes are drawn in and burst outwards, the tower folds into itself, colours come back from the edge to the middle. |

**Colour jobs.** Blue and ivory mean frozen. Gold belongs to the caster: hoops, edge, numerals, steps. Whoever cast it keeps all their colours.

**How the ball loses its colours.** Not with a tint over the view, which would take the whole map. Every sheet has a second picture in blue (scripts/art/still.py, src/run/client/Still.luau), the ground changes through free terrain slots, and large parts that reach out of the ball get a round sheet of it on their faces.

**The film** is only for whoever casts it. It looks for a free direction first and stays closer under a roof. Attribute GearFilm on the player, never InCinematic, which turns the map to night and the music off.

**Reduced.** No film, no wall of light, no cracks. Colours change and a plain ring shows the edge.

**Budget.** Up to 75 parts, two lights, see tests/gear-client.luau. Supermarket on a PC, one player: 16.7 ms on average, 19.4 at worst.

**Sounds.** LbTick, LbWind, silence from −0.25, LbGong 0, LbFreeze 0.1, LbHum while it lasts, LbCrack, LbBurst and LbMunch at the end. All are stand-ins until they are made.

**Not seen yet.** A dark place, reduced effects, a phone, a second player.
