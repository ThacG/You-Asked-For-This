# Party screen: three concepts

**Thac chose C, with the real avatars of the crew.** It is built in `src/lobby/client/PartyView.luau` after `assets/previews/ui/Concept_Party_C2_Avatars.png`. See [office screens](OFFICE_SCREENS.md).

**Status: Thac chooses one.** Until then the CREW UP! panel in the game stays as it is. Drawn on 30 December 2026 with scripts/art/party_concepts.py. All three keep the real choices: crew size 1 to 4, Public, Friends or Private, Back, Create Party, and the clock.

| | A · The Big Red Phone | B · Room for Four | C · Fill in the Blanks |
| --- | --- | --- | --- |
| Picture | [open](../../assets/previews/Concept_Party_A_Phone.jpg) | [open](../../assets/previews/Concept_Party_B_Seats.jpg) | [open](../../assets/previews/Concept_Party_C_Blanks.jpg) |
| Idea | You ring your crew. Every capsule is a line. | You look into the capsule you are about to leave in | A request to the boss, written like our contracts |
| Style | Bold comic, thick outlines, printed dots | Warm 3D scene, like the lobby | Cut paper, ransom letters |
| Reading order | Title, dial on the left, keys on the right, button | Seats from left to right, then the door, then the bar below | A sentence from top to bottom, tabs on the right |
| Crew size | A dial with four holes | Tap a seat. A closed seat goes to the chicken. | Cut out one paper person after another |
| Who can join | Three line keys, the chosen one stays pressed and lights up | A slider, and what stands in the door: doormat, rope with a list, or chained shutter | Three tabs. The chosen one slides out and finishes the sentence. |
| In front | Handset over the cradle, note over the corner | Chicken over the door frame, tag over the rim | Claw, scraps and pencil over the paper |
| Rating | 8.5 | 8.8 | 8.7 |
| Weak point | The small lines are too small for a phone | Most pictures: one cabin for every kind of capsule | Paper is further away from the 3D lobby |

## How each would be built

| | Pictures | Native in Roblox |
| --- | --- | --- |
| A | Phone body, handset, cord, dial plate, speech plate | All words and numbers, keys, lamps, buttons, clock |
| B | Cabin, door frame items, chicken, tag, lid | The players' own avatars in the seats, seat plates, slider, buttons, clock |
| C | Paper, coloured sheets, monster, claw, pencil, letter scraps | All words, paper people as tinted pictures, tabs, buttons, clock |

**Movement:** A: the handset jumps off the cradle, a key sinks and its lamp comes on, the dial turns to the number and back. B: the harness of an opened seat clicks open, the chicken leaves offended, the door item drops into place. C: a person is cut out and folds up, the tab slides, the pencil writes the new ending. Everything shows its final state at once with reduced motion.

**Phone (not drawn yet, comes with the chosen one):** A: the dial and the keys fill the width, the feet and half of the handset leave the screen. B: the bar becomes taller and loses its small lines, the shelf above the seats is cut off. C: the coloured sheets go away and the tabs become a row under the sentence. Every button is at least 44 pixels.

**Not done:** nothing here runs in Roblox yet. Animation, controller and touch are plans until one is chosen. The layered files are in the art folder on Thac's computer (see the PhotoCraft notes in the [toolchain](../ai/TOOLCHAIN.md)).
