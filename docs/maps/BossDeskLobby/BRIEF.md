# The Boss's Desk lobby brief

**Status:** draft, waiting for Thac's approval. Nothing is built. Thac chose [concept v4A](../../../assets/previews/Lobby_Concept_v4A.png) on 29 December 2026. This replaces the dropped [Scrapyard lobby](../ScrapyardLobby/BRIEF.md).

![Concept v4A](../../../assets/previews/Lobby_Concept_v4A.png)

## Idea

To save on office space, the company shrank its staff. They now live in a tiny village on the boss's desk. It is late, the lamp is on and the giant chair is empty. Every job starts by climbing into something from the desk.

**First five seconds:** players arrive on a raised notebook. They see five capsules with glowing mint pads, the smiling mug behind them and the giant dark office beyond.

## What must be better than last time

Thac found the Scrapyard walls bland and disliked the overall look.

- **No walls.** The edges are uneven piles of books, pens and plants, with the dark office visible above them. Hidden barriers stop falls.
- **No big empty floor.** No bare patch of desk is wider than 24 studs, except the boarding area. Mats, papers, crumbs, cables and stains break it up.
- **Different heights.** The village runs from the desk surface up to 16 studs.
- **Strong light.** A warm golden middle, cool violet edges and small orange lights.

## Layout

![Top-down plan](../../../assets/previews/BossDeskLobby_Plan.png)

The play area is about 264 × 254 studs. North is at the top. [plan.py](plan.py) holds the positions and redraws the picture.

| Place | What players do there | First version |
| --- | --- | --- |
| Capsule terrace | Pick a capsule and start a room | Working pads and signs |
| Mug plaza | Meet, dance and climb the balcony around the mug for the view | Complete space |
| Bonsai park | Hang out under the lanterns, reached by a ruler bridge | Complete space |
| Monitor | See the leaderboard | Screen with company jokes, because no scores are saved yet |
| Pencil cup | Shop | Shopfront marked "Opening soon" |
| Desk drawer | Upgrade workshop | Marked "Opening soon" |
| Keyboard steps and sticky note garden | Jump around while waiting | Complete space |

## Capsules

Each holds 1 to 6 players. The names are suggestions.

| # | Object | Name | Personality |
| --- | --- | --- | --- |
| 1 | Stapler | STAPLE EXPRESS | Jaw chatters, then springs up |
| 2 | Twin-bell alarm clock | LATE AGAIN | Panics and rings |
| 3 | Lunchbox | PACKED LUNCH | Lid flaps like a mouth |
| 4 | Tape dispenser | STICKY SITUATION | Leaves a ribbon of tape |
| 5 | Snow globe | SNOW DAY | Snow swirls inside |

## Room flow

1. Step onto a free mint pad. The first player is the host.
2. The host picks 1 to 6 players, and friends-only or public.
3. Friends step on. The sign shows the count, such as 2/6. Stepping off leaves the room.
4. The host starts. The capsule seals and launches, and the group is teleported to the game.

Players board by standing on the pad, so the camera never gets stuck inside a capsule. Pads show their state with text as well as colour.

This lobby milestone covers the space, models, signs and launches. The host menu and teleport come next, as already planned in the [roadmap](../../ai/TASKS.md). The existing room code and launch effect are the starting point for both.

## Look, light and sound

- **Shapes:** chunky and rounded, with bevels and simple colours. The painting is more detailed than the Roblox version will be.
- **Lamp:** the main scene light plays the desk lamp, so the whole plaza gets golden light and long shadows. Smaller lights only mark doors, shops and lanterns.
- **Background:** a dusk window and an empty chair, kept simple and out of reach.
- **Movement:** steam, coffee waterfall, dust in the lamplight, flickering monitor and swaying lanterns. Reduced effects turns off the extras.
- **Sound, made with ElevenLabs:** relaxed late-night office music, a soft room hum, the coffee waterfall and one launch sound per capsule.

## Targets

The planned numbers are calculated from the plan. None has been tested in Studio.

| Check | Target | Planned |
| --- | --- | --- |
| Walk from spawn to a pad, at 16 studs per second | At most 5 seconds | 3.3 to 4.9 |
| Walk from spawn to the plaza | At most 7 seconds | 6.1 |
| Gap between neighbouring capsules | At least 10 studs | 12.8 to 20.8 |
| Boarding pad | Room for six avatars | 14 × 12 |
| Stairs and bridges | At least 12 studs wide | 12 to 14 |
| Mug seen from spawn | At least half | Top 28 of 36 studs |
| Space above each capsule | Nothing in the launch path | Check in the layout |
| Whole lobby | At most 120,000 triangles, 1,500 instances and seven 1,024 px textures | Same limits as the last lobby |

Single models stay under the [project limits](../../ASSET_PIPELINE.md). Large pieces such as the mug and bonsai are split into parts. The lobby must also be checked on a phone, with several players and with reduced effects.

## Steps and approvals

1. **This brief.** Thac approves or changes it.
2. **Plain layout.** Simple blocks in Draft Pro, walked through in a private Studio place. Thac approves it before any detail.
3. **First look.** The mug, the lunchbox capsule and the lighting are finished first. Thac approves the style before the rest is made.
4. **Full build.** Remaining models, effects and sound.
5. **Final review.** Thac and Mint. Uploading or publishing needs a separate yes.

## Questions for Thac

Without an answer, the default is used.

| Question | Default |
| --- | --- |
| Is "the company shrank its staff" the story? | Yes |
| Are the five capsules and names right? | Yes |
| Show the shop and workshop as "Opening soon", or leave them out? | Show them |
