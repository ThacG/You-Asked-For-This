# Revolving doors

An item of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearDoors_A.png. Models: assets/previews/Concept_Gear_Doors.png.

**Story.** Two doors of the same hotel, and the hotel is not between them. One screws itself up where you look, the other beside you. In through one wall, out of the other. The doors are polite and take everybody, monsters too, only those come out dizzy. When they close, they have kept something of yours: the last thing to come out is one shoe.

**Feelings.** Clink, rrrrt, stillness, WHUMP, whoosh, where am I?, oh.

**Format.** 0.72 s until they open, then 25, 30 or 35 s, gone 2.5 s after their end. A door is 8 studs wide and 10 high. In front of a wall it breaks an arch into it, in the open it stands alone. Who comes later gets both from one part in GearWorld.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | Two brass hubs fall out of the hand and spin on the floor like coins, one here, one over there. A thin blue line runs round both at the same time. |
| 0.15 to 0.6 | It is built | The canopy rises on a turning brass post, the wings fold out of it one after the other, each with a clack. Both doors do the same at the same moment. |
| 0.6 to 0.72 | Held breath | Everything stands still. The glass is dark. No dust, no sound. |
| 0.72 HIT | Open | Both doors jerk into a turn. A sheet of violet shadow is wound up between the wings, tiles lift round the foot, chunks jump out of the wall, violet light falls on the floor, papers are sucked into the one and shot out of the other. |
| Each time | Somebody goes through | Head first they are drawn in, a dark shape of them goes into the shadow, the wings whirl, and the other door throws them out with a gust and papers. |
| The last 1.5 s | Last round | They slow down and the shadow gets thin. |
| The end | The joke | The wings fold up, the post screws itself into the floor, and one brown office shoe is spat out and lands upright. |

**Colour jobs.** Violet shadow is the way through. The blue seam round canopy and foot says which two belong together. Brass and dark wood are the door.

**Reduced.** Less motion: no whirl of papers, no dust, no loose stones, no light, no sweep over the own view. The doors stand there, turn slowly, and the shadow lies still. Monsters only lean. Phones: no loose stones, five tiles, less than half of the papers, one light.

**Budget.** For both doors together 72 parts, 62 in the open, 44 particles, no beams, two lights. With less motion 25 parts and no particles. Once built, only wings, shadow and glass move. Measured by film.luau. This is the most parts of any item: two whole buildings are the joke, and there is at most one pair for each player.

**Ends early.** If they never opened, they are gone at once. Trodden flat, replaced by a new pair or past their time: they fold up. Whoever is on the way through has already arrived, because the server moves them first. Leaving the contract takes both away without a word.

**Sounds.** DoClink 0.05, DoBuild 0.15, silence from 0.6, DoOpen 0.72, DoGo at the one and DoOut at the other for everybody who goes through, DoSlow 1.5 s before the end, DoFold with the end, DoSpit 0.57 and DoShoe 1.1 after it. DoClink, DoBuild, DoOpen, DoSlow and DoFold sound at both doors.

**Looking at it without Studio.** `lune run vfx/GearStamp/film doors out.json`, as for the [glue](../GearGlue/BRIEF.md). The same with doors-picture, doors-own, doors-free, doors-flat, doors-later and doors-other, and with the words calm, dark and shop.
