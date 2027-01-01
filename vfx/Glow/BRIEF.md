# Haze around what glows

Picture: assets/previews/Concept_FX_Glow_A.png. GlowController draws it. It changes nothing in the game.

**Story.** Something in here gives light that no lamp gives. The dust in the air has noticed. It hangs around the thing in thin torn sheets, drifts around it as if it were listening, and takes on its colour. When the thing breaks, goes dark or is carried away, the dust loses interest and thins out.

**Feelings.** Curious, a little strange, worth a closer look.

**Format.** One and a half to two times as wide as the thing, at most 27 studs. Seen from 60 studs on. It hangs behind the thing, so the outline of a crystal or a find stays sharp.

**Colour jobs.** Always the colour of the light in the thing, never its own. Lamps, windows and fires get no haze: warm light is for finding the way, haze is for what is strange.

| Seconds | Beat |
| --- | --- |
| 0 to 1.5 | It comes up out of nothing when you get near. |
| on and on | Three or four sheets, each of them drifts for five seconds and folds over itself. |
| at the end | No new ones come, the last is gone after six seconds. At once when the place changes. |

**Who gets it.** Moon crystals, cavern crystals, gem clusters, mint mushrooms, the offering stone, the reactor, the holo table, and the nearest finds whose mutation shines. The game has no portals yet. One that is built later calls GlowController.Add.

**Picture.** `Haze.png`, a loop, nearly white. Until it is uploaded a live game shows no haze at all.

Limits: 4 things at the same time, 2 with touch, one invisible part and one emitter each, so about 16 and 8 pictures. None on the lowest graphics. Less movement: it hangs still.
