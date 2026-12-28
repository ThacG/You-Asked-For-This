# Dispatch HQ lobby brief

> Thac chose take B. Work continues in the [Scrapyard Launchpad brief](../ScrapyardLobby/BRIEF.md). This page is history.

**Status:** draft, direction changed on 29 December 2026. Thac rejected concept versions 1 and 2, including the central lift. Version 3 below is current. Everything under "Superseded" is history and must not be built.

## Version 3 direction

The lobby is a shared social space with several room capsules. It has no lift. Thac's reference for the flow is the lobby in A Dusty Trip. The steps below come from Thac's description, not from a check of that game.

1. A player steps onto the pad of a free capsule and becomes its host.
2. The host sets the number of players, from 1 to 6.
3. Others step in. A sign above the capsule shows the count.
4. The host starts, the capsule launches and the group is teleported to the real game.

Proposed additions, not yet approved: a friends-only or public setting, and a leave button for everyone.

Thac also found the lifts and pods too bland. Each capsule therefore needs its own silhouette and personality.

| Take | Idea |
| --- | --- |
| [A. Capsule Machine](../../../assets/previews/Lobby_Concept_v3A.png) | A building-sized toy capsule machine rolls themed ball rooms onto pads around a plaza |
| [B. Scrapyard Launchpad](../../../assets/previews/Lobby_Concept_v3B.png) | Mismatched rockets built from a shopping trolley, toaster, submarine, egg and vending machine |
| [C. Sky Dock](../../../assets/previews/Lobby_Concept_v3C.png) | Flying capsules moored to a floating island station |
| [D. Monster Depot](../../../assets/previews/Lobby_Concept_v3D.png) | Friendly giant creatures carry the capsules in an underground night station |

All four are drawn. Codex was the only image generator available and was locked, so Thac asked for them in Blender. They have ink lines and a painted finish. The editable scenes are the Lobby_Concept_v3 files in assets/blender/environments, and the [build scripts](../../../scripts/blender/lobby_v3) recreate them. They are concept massing, not game-ready assets.

**Recommendation, not yet approved:** B, the Scrapyard Launchpad.

Optional Codex prompts for the same takes are in [concept_prompts_v3.py](concept_prompts_v3.py). That script skips a take whose PNG already exists in its output folder. Layout, size and acceptance numbers follow once a take is chosen.

# Superseded: versions 1 and 2

## Version 2 direction

A multi-level headquarters with room to grow. These numbers are proposals.

| Topic | Proposal |
| --- | --- |
| Footprint | About 120 × 100 studs, with a central hall up to 40 high |
| Levels | Main floor plus a mezzanine reached by broad stairs |
| Open at launch | Lift hall, reception, request counter and staff room |
| Reserved for later | Staff shop, trophy or leaderboard area and an events bay behind striped shutters |
| Small groups | The main route stays short, about 4 to 5 seconds from spawn to lift, so one player never crosses empty space |

| Take | Idea | Strength | Risk |
| --- | --- | --- | --- |
| [A. Grand Atrium](../../../assets/previews/DispatchLobby_Concept_v2A.png) | Bright three-storey company hall with balconies and a lift tower | Easiest to read and expand | Can feel ordinary without strong jokes |
| [B. Request Machine](../../../assets/previews/DispatchLobby_Concept_v2B.png) | The tubes become a giant sorting machine around the lift | Most distinctive and tied to player ideas | Most moving parts and the highest mobile cost |
| [C. The Shaft](../../../assets/previews/DispatchLobby_Concept_v2C.png) | Round hall and bridge around a vast lift shaft | Strongest tension and spectacle | Needs railings, fall recovery and careful cameras |
| [D. Launch Bay](../../../assets/previews/DispatchLobby_Concept_v2D.png) | The lift is an armoured capsule in a futuristic departure terminal | Coolest first impression, and every contract feels like a launch | Could lose the workplace comedy |
| [E. Living HQ](../../../assets/previews/DispatchLobby_Concept_v2E.png) | Room pods slide and dock around a central lift core | New areas can arrive as new pods | Moving rooms are costly, so most should stay static |

**Futuristic layer:** requested by Thac for every take. It adds holograms, courier drones, robots, light seams and magnetic capsule rails. It stays chunky and tactile, keeps the approved palette and avoids generic cyberpunk.

**Recommendation, not yet approved:** develop E, with D's launch capsule as its lift. Pods give later features an obvious place to arrive, and the capsule gives the hall a stronger centre. Keep the pods static at first and move one only as a rare event.

All five takes are drawn. They are Blender renders with a light painterly pass, not illustrations. The editable scenes are the DispatchLobby_Concept_v2 files in assets/blender/environments, and the [build scripts](../../../scripts/blender/dispatch_lobby_v2) recreate them. They show mood and composition. Their dimensions have not been checked against the numbers above.

Optional Codex prompts for the same takes are in [concept_prompts.py](concept_prompts.py). That script skips any take whose PNG already exists in its output folder, so give it another folder.

## Experience

Up to six new employees arrive at a proud, tidy company that has badly underestimated its work. The lift is the biggest thing in the room and always in view. Request capsules rattle overhead and drop into the board, which flips to the next absurd contract.

**First five seconds:** spawn facing the lift, see the board flip above it, hear a capsule land and read where to go.

**Return trip:** the lift opens to a cheerful chime. Players walk out past the evidence of the last shift.

## Answers

| Topic | Choice | Source |
| --- | --- | --- |
| Direction | Dispatch HQ with pneumatic request tubes | Thac |
| Players | 1 to 6, desktop and mobile | Project |
| Style and palette | [Art direction](../../ART_DIRECTION.md) | Project |
| Landmark | Oversized industrial lift under a split-flap contract board | Proposed |
| Size | Version 1 used 64 × 56 studs, ceiling 24 | Superseded by the larger version 2 proposal |
| Lighting | Warm daytime office light, cooler glow inside the lift, no darkness in routes | Default, not asked |
| Density | Clutter against the walls. The centre route stays clear. | Default, not asked |
| Construction | Parts for walls and floors, Blender for the lift, Asset Studio for props | Project |

## Layout

North is −Z. Coordinates are studs from the room centre.

```text
        x -32                    0                    +32
z -42            +------------------------+
                 |     LIFT CAB 16 x 14   |
z -28  +---------+====== DOORS 14 =======+----------+
       | STAFF        CONTRACT BOARD above          |
       | WALL                                 TUBES |
z -12  | noticeboard     GATHER ZONE           down |
       | safety joke     24 x 12               the  |
       |                                       wall |
z   2  | WAITING      [ RECEPTION 12 ]     REQUEST  |
       | bench        low, 3.5 high        COUNTER  |
       | plant                                      |
z  20  |                 SPAWN                      |
z  28  +--------------------------------------------+
```

| Element | Position | Purpose |
| --- | --- | --- |
| Spawn | 0, 0, 20 | Faces the lift |
| Reception | 0, 0, 2 | Low island that splits the route without hiding the doors |
| Gather zone | 0, 0, −14 | Space for six players before departure |
| Lift doors | 0, 0, −28 | Mint frame and open-door symbol when boarding is safe |
| Contract board | 0, 16, −27.5 | 20 × 6 studs, readable from spawn |
| Request counter | 26, 0, 2 | Future home of player ideas. Display only at first. |
| Tubes | East wall, then ceiling to the board | Show where contracts come from |
| Staff wall | −31, 0, −10 | Company jokes and incident counter |

## Acceptance numbers

| Check | Target |
| --- | --- |
| Clear route on each side of reception | At least 12 studs |
| Spawn to lift doors | 48 studs in a straight line, about 3 seconds at 16 studs per second |
| Eye-level view from spawn to the doors | Unblocked at 4.5 studs high |
| Door opening | 14 wide, 12 high |
| Lift standing room | Six avatars with space to turn |
| Camera clearance on main routes | At least 14 studs high |
| Budget before profiling | 600 parts and 60,000 visible triangles |

These are targets. None has been measured yet.

## Concept

[Version 1](../../../assets/previews/DispatchLobby_Concept_v1.png) shows a main view, a cutaway, the lift and board, and the request counter with its tubes. It was modelled to this layout in Blender, one unit per stud. The main camera sits behind the south wall, so it is wider than a player's view.

The [Blender scene](../../../assets/blender/environments/DispatchLobby_Concept_v1.blend) and [build script](../../../scripts/blender/dispatch_lobby_concept.py) are concept massing, not game-ready assets. The version 2 takes above replace it as the current concept art.

## Gates

1. Approve this brief and the concept.
2. Greybox in Draft Pro, with the numbers above measured and a walk test in a private Studio place.
3. Approve the asset line-up. Every upload needs separate approval.
4. Final stills and Studio review.

## Limits and risks

- Real player submissions need text filtering and moderation. The counter stays decorative until that exists.
- Draft exports one flat folder and has one spawn. Interactive parts need tags and separate setup.
- The board needs a plain on-screen contract summary for small screens and accessibility.
- Moving capsules and split flaps must stop or simplify under reduced effects.
