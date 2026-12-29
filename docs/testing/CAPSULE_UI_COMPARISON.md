# Capsule party UI: A or B

**Closed on 29 December 2026.** Thac replaced both with a new look, "CREW UP!", from a reference picture. A and B are kept in `assets/.local/BossDesk/PartyUI_old`. The rest of this page is history, except the next section.

## CREW UP!

![CREW UP!](../../assets/previews/CrewUp_Desktop.jpg)

New: a **Private** party, and **invites** from the empty seats. An invited player may join a private or friends-only party, but never a full one.

| Check | Result |
| --- | --- |
| Party rules, without players | 20 of 20 passed |
| Two simulated players, including invites | 36 of 36 passed |
| iPhone 13 size | Nothing off screen, buttons about 44 px or more |
| Not tested | Tablet, a real phone, a controller, three or four players, real friend lists |

The chicken and the banner texture were uploaded on 29 December 2026 with Thac's approval, as 123051471375488 and 82592468425905. If they fail to load, the banner is plain magenta. To see it, open `assets/.local/BossDesk/CapsuleUI_Slim.rbxlx`, press Play and step on a pad. The look is in [PartyView](../../src/lobby/client/PartyView.luau).

## The old comparison

Tested on 29 December 2026.

- **A** uses only Roblox UI objects. It looks like a boarding pass with a tear-off strip.
- **B** uses free penui pieces in our colours: a checker header, studded buttons and solid icons.

Both have the same features, words, states and rules. Each had exactly two rounds of screenshots and fixes.

## Recommendation

**Use A, and borrow two things from B:** the dark rim around buttons, and the small icons for public, friends, host and time.

The difference is small. Both are clear and both work. A wins because the ticket idea belongs to our game, while studs and checkers appear in many Roblox games, which our style guide warns against. B's buttons stand out better, and its icons help players who read slowly or not in English.

The rims need no images. The icons need one small image upload, so that part waits for your approval.

## Side by side

Setup, waiting party, full party and access denied on a desktop screen:

![Desktop comparison](../../assets/previews/PartyUI_Desktop.jpg)

Setup and full party on an iPhone 13 size:

![Phone comparison](../../assets/previews/PartyUI_Phone.jpg)

## Results

| | A | B |
| --- | --- | --- |
| Appearance | Calm and clean, like company paperwork | Louder, more like a toy |
| Originality | Higher. The ticket shape is ours. | Lower. The pieces are recognisable. |
| Readability | Best for text, because the buttons are plain | Buttons and states stand out more. Studs sit behind some words. |
| Smallest button on any tested phone | At least 44 px | At least 44 px |
| Smallest text, iPhone 13 | 12.4 px | 12.7 px |
| Smallest text, iPhone 7 | 11.8 px | 11.8 px |
| Space used by the party strip | 600 × 156 | 600 × 156 |
| UI objects | 281 | 197 |
| Image files to upload | 0 | 3 (header, studs, icon sheet) |
| Time to build the screen | 3.1 ms | 2.0 ms |
| Ease of editing | Easiest. Every colour and size is in one file. | Colours and layout are in one file. New icons or patterns need an image edit and an upload. |
| penui quota used | 0 | 1 build and 9 icons |

penui has 2 of 3 weekly builds and 21 of 30 weekly icons left. Nothing was bought or uploaded.

The object counts include all three panels, hidden or not. Both show up to four player portraits from Roblox, which are not counted as uploads.

## Problems found

**In both versions**

- The darker hover colour makes the text on a yellow choice harder to read. Fix this in the version you pick.
- Names longer than about 9 letters are shortened with "…".
- On an iPhone 7 the smallest text in the strip is 11.8 px, just under our 12 px rule.

**Only in B**

- The images are placeholders on Thac's PC. On any other computer, B has no header, studs or icons until they are uploaded.
- penui's local files for the green button contain a wrong picture ("Auto Click: OFF"), so B draws its own button colour instead.
- penui's resize tool tore the wide window art apart, so B slices that art itself.

## What was tested

| Check | Result |
| --- | --- |
| Party rules, without players | 17 of 17 passed |
| Two simulated players, one on A and one on B | 32 of 32 passed |
| Real button clicks in both versions: choose, create, leave, start, launch | Passed |
| Form timeout, dying on the pad, bad and spammed requests | Passed |
| Sizes: 1280 × 720, iPad, iPhone 13, iPhone 7, with 5 screens each | Nothing off screen, no button too small |
| Output during these tests | No errors |

The two-player test covered joining, being refused for each reason, a full party, the host leaving, dying or disconnecting, stepping off as the doors shut, and the reset after launch.

**Not tested**

- Three or four real players at once. The four-player screenshots use sample names.
- Real friend lists. Simulated players have none, so that answer was faked in the test.
- The actual trip. It is not built yet.
- A real phone or a real controller.

**Please check by hand**

1. Plug in a controller, step on a pad and see that CREATE is selected and every button can be reached.
2. Open the lobby on a real phone and check that the thumbs reach LEAVE and START NOW easily.

## How to switch

No longer possible. The U key and the PartyUI setting are gone.

| File | Contents |
| --- | --- |
| [PartyController](../../src/lobby/client/Controllers/PartyController.luau) | Shared behaviour |
| [PartyText](../../src/lobby/shared/PartyText.luau) | Every word on screen |
