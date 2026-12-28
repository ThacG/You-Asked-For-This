# The Boss's Desk lobby brief

**Status:** Thac approved this brief on 29 December 2026, with one change: players spawn in the middle and the capsules face them. The plain layout is ready for Thac's review. No detail is built. Thac chose [concept v4A](../../../assets/previews/Lobby_Concept_v4A.png) on 29 December 2026. This replaces the dropped [Scrapyard lobby](../ScrapyardLobby/BRIEF.md).

![Concept v4A](../../../assets/previews/Lobby_Concept_v4A.png)

## Idea

To save on office space, the company shrank its staff. They now live in a tiny village on the boss's desk. It is late, the lamp is on and the giant chair is empty. Every job starts by climbing into something from the desk.

**First five seconds:** players arrive in the middle of the plaza. The capsules stand in a half ring around them with glowing mint pads, in front of the giant window and empty chair. The smiling mug is right behind them.

## What must be better than last time

Thac found the Scrapyard walls bland and disliked the overall look.

- **No walls.** The edges are uneven piles of books, pens and plants, with the dark office visible above them. Hidden barriers stop falls.
- **No big empty floor.** No bare patch of desk is wider than 24 studs, except the boarding area. Mats, papers, crumbs, cables and stains break it up.
- **Different heights.** The village runs from the desk surface up to 16 studs.
- **Strong light.** A warm golden middle, cool violet edges and small orange lights.

## Layout

![Top-down plan](../../../assets/previews/BossDeskLobby_Plan.png)

The play area is 260 × 230 studs. North is at the top, and players face north when they spawn. [build_plan.py](../../../maps/BossDeskLobby/build_plan.py) holds every position. The [map README](../../../maps/BossDeskLobby/README.md) explains how to rebuild it.

![Spawn view of the plain layout in Studio](../../../assets/previews/BossDeskLobby_Layout.jpg)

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

The planned numbers are calculated from the layout. On 29 December 2026 one desktop client in the private Studio place walked from spawn to every pad in 3.9 to 4.3 seconds, reached all four places and climbed the mug balcony without jumping. Output had no errors. Phones and several players are untested.

| Check | Target | Planned |
| --- | --- | --- |
| Walk from spawn to a pad, at 16 studs per second | At most 5 seconds | 4.1 to 4.4 |
| Walk from spawn to the shop, workshop, monitor or park | At most 8 seconds | About 6.3 to 6.7 in a straight line. The real route round the mug is longer. |
| Gap between neighbouring capsules | At least 10 studs | 19.3 to 21.5 |
| Boarding pad | Room for six avatars | 14 × 12 |
| Stairs and bridges | At least 12 studs wide | 12 to 14 |
| Capsules seen from spawn | All five by turning less than 70 degrees each way | Three ahead. The stapler and snow globe are 66 degrees to the sides, so narrow screens must turn to see them. |
| Pads seen from spawn | Visible over the plaza edge | Yes for the three in front. The plaza was lowered to 4 studs for this. |
| Space above each capsule | Nothing in the launch path | Clear. The lamp hangs over the plaza. |
| Whole lobby | At most 120,000 triangles, 1,500 instances and seven 1,024 px textures | Same limits as the last lobby |

Single models stay under the [project limits](../../ASSET_PIPELINE.md). Large pieces such as the mug and bonsai are split into parts. The lobby must also be checked on a phone, with several players and with reduced effects.

## Steps and approvals

1. **This brief.** Approved with one change.
2. **Plain layout.** Simple blocks in Draft Pro, walked through in a private Studio place. Thac approves it before any detail.
3. **First look.** The mug, the lunchbox capsule and the lighting are finished first. Thac approves the style before the rest is made.
4. **Full build.** Remaining models, effects and sound.
5. **Final review.** Thac and Mint. Uploading or publishing needs a separate yes.

## Defaults in use

Thac asked for no other changes, so these stand.

| Question | Answer |
| --- | --- |
| Is "the company shrank its staff" the story? | Yes |
| Are the five capsules and names right? | Yes |
| Show the shop and workshop as "Opening soon", or leave them out? | Show them |
