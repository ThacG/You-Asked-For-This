# UI style

**Status: awaiting approval by Thac or Mint.** Drafted on 29 December 2026 from the [art direction](../ART_DIRECTION.md), the control panel model and the Boss's Desk signs. Use it for new UI until it is approved or changed.

**Newer than this page:** Thac's reference pictures for the loading screen and the CREW UP! party panel. They use Luckiest Guy for titles, Montserrat for text, thick dark outlines, a mint machine body, magenta banners and an orange main button. When Thac chooses a HUD, bring this page in line with them.

## How a screen is made

Set by Thac on 30 December 2026. The roblox-art-director skill explains each step. Small changes to a finished screen start at the step they touch.

| | Step | Done when |
| --- | --- | --- |
| 1 | Purpose | One sentence says what the player decides here |
| 2 | References | Approved screens, this page and the vault note about interface art were looked at |
| 3 | Direction | An object or scene from our game that no other game would use. Not one of the skill's own examples. |
| 4 | Two or three compositions | They differ in outline and reading order, not in colour |
| 5 | Silhouette and order | It reads in grey and as a thumbnail |
| 6 | Layers | World, backing, body, controls, one thing in front that crosses a seam, its shadow |
| 7 | Artwork | Made in PhotoCraft where plain frames would look flat. Drawn pieces come from [who draws](../MAP_WORKFLOW.md#who-draws), each on its own and transparent. |
| 8 | High-fidelity picture | Built from those layers, with real words and states |
| 9, 10 | Look and correct | Looked at in full size. Faults are named and fixed, two rounds at most. |
| 11 | Native screen | Roblox draws all text, buttons, states and movement. Pictures only carry artwork. |
| 12 | Tests | Movement, reduced motion, phone, tablet, desktop, touch, mouse, controller |
| 13 | Gate | [Quality gate](../QUALITY_GATE.md), first `art` with `kind=screen`, later `made screen`, then Thac's choice |
| 14 | Memory | What was chosen or refused, and why, goes into the vault note "Interface art for Roblox" |

Leave out decoration that has no job, and extra layers that only make the count higher. If plain frames look right, use plain frames.

## Picture first

Every new screen starts as a concept picture that passes the [quality gate](../QUALITY_GATE.md) with `kind=screen`. Pop-ups, lists and other screens of one family may reuse one base picture that has passed. Draw a new one when the layout or the purpose is really different.

**The run has three base pictures since 2 January 2027**, and every run screen follows them:

- [Concept_RunHUD_B.png](../../assets/previews/Concept_RunHUD_B.png) (8.9): the whole screen. Die-cut stickers with a cream edge and a thick navy outline.
- [Concept_RunTags_A.png](../../assets/previews/Concept_RunTags_A.png) (8.9): the same look for the signs that float over monsters, people and things.
- [Concept_Prompt_Lens_A.png](../../assets/previews/Concept_Prompt_Lens_A.png) (8.8): the prompt. A lens of glass with the key in it, and ticks around it that light up while holding.

Their pieces are in src/run/client/Sticker.luau and Hardware.luau, so use those before drawing new ones. **Stickers** are for what tells something: clock, goal, crew, messages, forms. **Glass** is for what lies over the game all the time: pockets, thumb buttons and prompts. `Hardware.glass` makes it, half see-through navy with a thin cream line. They replace the grey steel with screws and ivory tags from 29 December. What is left of it on a screen goes when that screen is changed next.

## The idea

Every screen is something the company would own: a capsule control panel, a ticket, a form, a badge, a sticky note or a warning plate. If a piece of UI could belong to any other Roblox game, redesign it.

## Colour

| Colour | Hex | Use |
| --- | --- | --- |
| Warm ivory | #EFE6D2 | Main surface. May fade to #D9CFBA at the bottom. |
| Charcoal | #20262D | Main text, edges, dark wells behind numbers |
| Slate | #4B565F | Secondary text on ivory |
| Mint | #65F5BE | Safe, joined, go. Charcoal text on top. As text on ivory use #17694A. |
| Hazard yellow | #FFCA38 | Current objective, current choice, countdown. Charcoal text on top. |
| Red | #C92F2F | Danger, leave, refused. White text on top. #FF4949 is for lights and models, because white text on it is hard to read. |
| Corporate blue | #398AFF | Information and waiting. Charcoal text on top. |

Colour never works alone. Pair every state with a word and an icon or shape.

## Type

- **Fredoka One** for titles, numbers, names and buttons. **Gotham Bold** for small detail lines.
- At 1280 × 720: titles 24 to 34, labels 16 to 22, detail 14 or more. On a phone nothing may shrink below 12 real pixels.
- Three sizes per panel at most. Capitals for titles and buttons only.

## Shape

- **Thick bottom edge.** Plates and buttons sit on a darker lip, 4 to 6 px deep, so they look like real objects.
- **Corners depend on the object.** Paper 2 px, plates 10 px, buttons 8 px, lamps round. Do not give every box the same corner.
- **One joke or prop per panel**, such as a perforated edge, a paper clip, tape or a stamp. Decoration never touches the text.
- Plain fills or gentle fades. Text that floats over the world gets a thick navy outline, or a streak of dark glass that fades away. No box behind it.

## Layout and input

- Keep the centre of the screen clear during play. Forms may use the centre while the player stands still.
- Stay inside the safe area and clear of the Roblox menu, the thumbstick and the jump button.
- Touch targets are at least 44 real pixels, with 8 px between them.
- Everything works with touch, mouse and gamepad. A panel that opens with a gamepad in use selects its main button.
- Check a phone, a tablet and a desktop size, and the longest allowed player name.

## On small phones

Checked at 667 x 375 in Studio's device simulator.

- **Controls are at least 44 px** in both directions, also when the screen is made smaller.
- **The words of a line that matters are at least 12 px** in Studio's units. Shorten the line before the letters.
- **At most five or six active controls at once.**
- **The timer is at the top in the middle.**
- **Both lower corners belong to Roblox's stick and jump button.** Nothing of ours covers them. Our own thumb buttons stand beside them.
- **What is only needed sometimes appears only then**, such as a button for something in the hand.
- **Touch buttons are hidden with a keyboard or a controller**, and come back with the next touch (`UserInputService.PreferredInput`).
- **No box behind what reads without one.** An outline or a thin pane of glass is enough.

## Move the screen

Every player can arrange the run screen, on every device: settings, COMFORT, first row, in the lobby and in a run. The editor is `src/lobby/client/ThumbView.luau`, its rules are in `src/common/shared/Layout.luau`, and `src/run/client/Layer.luau` puts the real parts there.

| Part | May be hidden | Usual place |
| --- | --- | --- |
| Clock and goal | no | Top middle. Compass, trouble level, closing doors and messages hang under it and follow it. When it lies low, they hang at the top of the screen. |
| Tips (the line under the goal) | yes | On the ticket of the clock, always. Warnings stay. |
| Messages | no | Under the clock, until somebody gives them a place of their own |
| Crew | yes | Top left |
| Pockets with items, abilities and the breath bar | no | Bottom middle |
| Settings button | no | Top right |
| Torch key | yes | Bottom right, not on a touch screen |
| Thumb buttons | no | Touch only. 70 to 160 %, never see-through |

- **Size 60 to 160 %, see-through up to 60 % in steps of 20.** Smaller or fainter could not be read.
- **Parts snap** to the edges, the middle and their usual place. None may cover another one, the jump button or the middle of the view. Around the clock there has to be room for what hangs there.
- **Three ready layouts.** STANDARD is the usual screen, thumb buttons included. SMALL is 80 % without tips, and thumb buttons keep their size, because a thumb does not shrink. LARGE is 125 %, or less where there is no room. AS BEFORE is how it was when the editor was opened.
- **Input.** Mouse: drag, and the wheel for the size. Controller: L1 and R1 choose, the left stick moves, L2 and R2 size, X see-through, Y hide, the cross for the ready layouts and AS BEFORE, B done. Every button on the paper shows its sign. Touch: drag, and the buttons.
- **Saved** as two short texts, `ScreenTouch` and `ScreenKeys`, so a phone and a computer have a layout each. Places are shares of the free room, so an edge stays an edge on every screen.
- **It counts during a contract only.** The forms between two contracts need the whole screen.
- **A new part of the run screen** that stays for longer gets a line in `Layout.List`, `Layout.start` and `Layout.reach`, a picture in `DRAW` of ThumbView, and `Layer.add` instead of `Kit.fit`.

## Motion

Panels arrive in 0.2 seconds. Buttons sink onto their lip when pressed. Move only when something changes, and show the final state at once when reduced motion is on. No constant pulsing or flashing.

## Words

- Useful fact first, joke second: "FRIENDS ONLY. Pickle has a list. You are not on it yet."
- Polite company voice that is far too calm about danger. Tease the company, never the player.
- Titles up to 3 words, lines up to 60 characters. Use the same word for the same thing everywhere.

## Using penui pieces

- One base pack per screen. The free packs are Starter Frames, Game Buttons, Game Icon Pack and Penui Icons.
- Remove outer glow, keep to the colours above, and write our own text.
- Icons come from one pack in one style. Tint solid icons charcoal or ivory.

## Avoid

Purple and blue gradients, shiny or blurred glass (ours is a plain pane, see above), neon glow, rainbow buttons, identical rounded cards, black text outlines on everything, and jokes that hide what the player must do.
