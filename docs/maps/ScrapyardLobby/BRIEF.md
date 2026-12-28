# Scrapyard Launchpad lobby brief

> Dropped by Thac on 29 December 2026 after the build. Kept as reference only.

**Status:** Thac chose [concept B](../../../assets/previews/Lobby_Concept_v3B.png) on 29 December 2026 and asked for the layout in Draft Pro, detailed models within Roblox limits, and effects made with the Story Method. This brief replaces the [Dispatch HQ brief](../DispatchLobby/BRIEF.md).

![The lobby in Studio](../../../assets/previews/ScrapyardLobby_Studio.jpg)

![A launch](../../../assets/previews/ScrapyardLobby_Launch.jpg)

Build steps are in the [map README](../../../maps/ScrapyardLobby/README.md) and the effect plan is in [PodLaunch](../../../vfx/PodLaunch/BRIEF.md).

## Experience

The company launches its staff in rockets made from whatever was in the skip. Players arrive at the south end of an open-roofed hangar at sunset. Five absurd capsules face them.

**First five seconds:** see all five capsules and their player counts, hear or see a launch, and pick a glowing deck.

## Room flow

1. Step onto the boarding deck in front of a free capsule. The first player is the host.
2. The host sets 1 to 6 players on the console and starts.
3. The capsule seals, launches and the group is teleported to the real game.

The room rules and teleport are the next milestone. This milestone covers the space, the models and the launch effect.

## Answers

| Topic | Choice | Source |
| --- | --- | --- |
| Mode and players | Social lobby. Groups of 1 to 6, several groups at once. | Thac |
| Lift | None | Thac |
| Capsules | Shopping trolley, submarine, vending machine, toaster, egg | Thac, concept B |
| Look | Chunky, colourful, sunset light, open roof | Concept B |
| Detail | High, inside Roblox triangle limits | Thac |
| Models | Custom Blender meshes over a Part shell. Parts keep the collision simple. | Project |
| Effects | Flare, Story Method, no camera takeover | Thac and project |
| Reserved space | Shuttered bay and north-west yard | Earlier request for room to grow |
| Boarding | Players stand on a deck in front of the door, so the camera never enters a capsule | Default, not asked |

## Layout

North is −Z. Studs from the centre. The hangar runs from −80 to 80 in x and from −80 to 66 in z. [build_plan.py](../../../maps/ScrapyardLobby/build_plan.py) is the source of truth.

```text
      x -80            -30         0         30            +80
z -80  +------- low wall, company sign, open sky -----------+
       | crane               [3 VENDING]          fuel tank |
       |                        deck                        |
z -30  | TOP CREWS   [2 SUB]             [4 TOASTER] COMING |
       | board         deck                 deck     SOON   |
z  12  |     [1 TROLLEY]      main           [5 EGG]        |
       |         deck          route            deck        |
z  42  | FOOD STALL            SPAWN         PAINT STALL    |
z  66  +--------------------- south wall -------------------+
```

| Element | Pad centre | Turned towards spawn |
| --- | --- | --- |
| 1 Trolley | −46, 12 | 24° |
| 2 Submarine | −38, −30 | 12° |
| 3 Vending machine | 0, −66 | 0° |
| 4 Toaster | 38, −30 | −12° |
| 5 Egg | 46, 12 | −24° |
| Decks | 20 studs in front of each pad centre, 14.6 × 10.6 | Same as the pad |
| Room signs | Above the decks, clear of the rising capsule | Facing spawn |

The space above every pad is open. No sign, truss or cable crosses the path of a launching capsule.

## Models

| Piece | Made with | Triangle ceiling |
| --- | --- | --- |
| Five capsules | Blender, one 1,024 px texture each | 5,000 each |
| Pads, decks, consoles, signs, stalls, props | Blender, one shared 1,024 px texture | 2,500 each |
| Scrap piles | Same shared texture | 5,000 each, as environment pieces. The largest is 2,606. |
| Trusses, ribs, wall panels, lights | Blender modules, coloured in Studio with no texture | 1,000 each |
| Floor, walls, collision | Roblox Parts | Not counted |

## Acceptance numbers

Measured on 29 December 2026 in the private lab, with one desktop client in Play mode.

| Check | Target | Result |
| --- | --- | --- |
| Main route from spawn to deck 3 | At least 24 studs wide | Pass. The marked lane is 26 wide. |
| Clear space between neighbouring capsules | At least 10 studs | Pass. 11.9 to 13.9. |
| Walk from spawn at 16 studs per second | At most 3 seconds to the nearest deck and 6 to the farthest | Pass. 2.3 and 5.6. |
| Boarding deck | Six avatars, at least 14 × 10 | Size passes. Six avatars untested. |
| Spawn eye-line to every capsule door | Unblocked at 4.5 studs high | Pass for all five |
| Headroom above the decks | At least 14 studs | Pass. The lowest sign is 20 up. |
| Whole lobby | At most 120,000 triangles, 1,500 instances and seven 1,024 px map textures | Pass. 100,575 triangles, 709 instances, six textures plus three 512 px sky images. |

Rendering read about 77 draw calls idle and 94 with two launches, at about 60 frames per second on the RTX 5070 Ti workstation. Phones and slower computers are untested.

## Gates

1. This brief. Skipped. Thac was not shown it for approval before the build.
2. Greybox review. Skipped. Draft checks and the walk test passed, but on the detailed version.
3. Model line-up. Reviewed by Claude Code. Uploading needs a separate yes from Thac or Mint.
4. Studio review. Waiting for Thac and Mint.

## Limits

- Draft exports one spawn and flat folders. Signs, glow states and effects are added after import.
- Until upload is approved, custom models are visible only on the computer that built them.
