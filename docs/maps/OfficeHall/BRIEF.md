# The hall with sixteen offices

**Status, 1 January 2027:** in the lobby and played in Studio by one player: home, finds on the stands, lift, upper walkway, stairs, back to the plaza. Rated 8.7 from three captures. Open: visits and likes with a second player, a phone, 16 full offices at once. Nothing is uploaded.

![In the game](../../../assets/previews/OfficeHall_Play2.jpg)

It is task 13 of the [big update](../../plans/BIG_UPDATE.md). The picture is [Concept_Offices_A](../../../assets/previews/Concept_Offices_A.png), rated 9.

![Concept and models from the same view](../../../assets/previews/OfficeHall_Compare.jpg)

![An office from the hall](../../../assets/previews/OfficeHall_Office.jpg)

![The far end](../../../assets/previews/OfficeHall_End.jpg)

## Idea

The workshop door in the desk drawer opens at last. Inside the drawer the staff have built two storeys of offices out of folders, rulers and paper clips. Everyone on the server has an office, and shows what they brought home.

**First five seconds:** you step out between two archive boxes onto the green felt. Sixteen lit rooms run away from you, a pencil lamp hangs above and the giant brass handle of the drawer closes the view.

## Plan and routes

![Both floors with the routes](../../../assets/previews/OfficeHall_Plan.png)

| Route | Way at 16 studs a second |
| --- | --- |
| To an office downstairs | 64 to 142 studs, 4 to 9 s |
| Upstairs by the stairs | 200 to 278 studs, 13 to 17 s |
| To the door at the end | 137 studs, 9 s |
| To the lift | 33 studs, 2 s, and 32 studs from it to the first office upstairs |

Offices 1 to 4 are downstairs on the left, 5 to 8 downstairs on the right, 9 to 12 upstairs on the left and 13 to 16 upstairs on the right, from near to far.

## Measures

Studs, Y up. The hall stands at (3000, 0, 0), about 2,000 away from the edge of the lobby. Visitors arrive at z 6 and look towards -Z. [layout.py](../../../scripts/blender/offices/layout.py) holds every number.

| What | Measure |
| --- | --- |
| Drawer inside | 156 wide, 155 long, 42 high |
| Hall between the lower offices | 44 wide, with a felt strip of 22 |
| Office | 24 wide, 24 deep, 13 high, one every 26 studs |
| Way into an office | 19 wide, 11 high, so that a camera fits through |
| Walk upstairs | 9 wide, 15 up, with a rail of 3.6 |
| Stairs | 10.5 wide, 18 long, one on each side at the far end |
| Lift | One on each side beside the first office |
| Door at the end | 5.2 wide, 9 high, with a gap of 0.24 at the floor |
| Stands | 11 on the floor and 13 on shelves, for things up to 3 studs |

## Names for the code

Everything is in `Workspace.OfficeHall`. Marks are invisible parts that nobody touches. The front (-Z) of `Arrive`, `Spawn` and `Inside` is the way the player should look, so their CFrame can be used as it is.

| In `Office1` to `Office16` | What it is |
| --- | --- |
| Attributes `Number`, `Floor`, `Side` | 1 to 16, 1 or 2, Left or Right |
| `Door` | Part of 19 x 10.8 x 1 that fills the way in, to notice visitors |
| `Spawn`, `Inside` | Where someone lands in front of the office and in it |
| `Plate` | The brass plate. Attachment `Text` is the middle of its front. |
| `Stand1` to `Stand24` | Attribute `Number`. Attachment `Item` is the top of the stand, +Z is the side a find shows. Attachment `Sign` is the label. |
| `Wall`, `Floor` | Set `TextureID` to change wallpaper or floor |
| `Desk`, `DeskThings`, `DeskLamp`, `Chair` | The desk can be replaced alone. `Chair` has the attachment `Sit`. |
| `LikeSpot` | The stamp for a like. Attachment `Prompt` is above it. |
| `Vacant` | The note VACANT. Set `Transparency` to 0 while nobody owns the office. |
| `RoomLight` | The light of the room, to switch off while it is empty |

| Elsewhere | What it is |
| --- | --- |
| `Hall.Arrive`, `Hall.Exit` | Where visitors land, and the door back to the plaza |
| `LiftL`, `LiftR` | `Car` is the platform, `Low` and `High` are the positions where it stops (keep the turn of `Car`), `BellLow` and `BellHigh` the two bells |
| `Hall.EndDoor`, `Hall.EndDoorLeaf` | One more door, at the far end between the stairs. The pivot of the leaf is at its hinges: `PivotTo(GetPivot() * CFrame.Angles(0, angle, 0))` opens it. It stops people while it is closed. |
| `Hall.EndSign`, `Hall.EndGlow`, `Hall.EndSpot` | Its empty plate, the gap below the leaf and the middle of the room behind it |
| `EndRoom` | That room, bare and as large as an office: `Wall`, `Floor` and `Trim` |
| `Collision` | Floors, walls, rails and the ramps of the stairs |

The stands are in the order in which they should appear. The first 6 are the ones a visitor sees first, so an intern's office does not look empty. Hide the others until the rank has them. A `SurfaceGui` on a model of the hall uses the face `Back`.

**Wallpapers:** OfficeWallPlum, OfficeWallStripe, OfficeWallTeal, OfficeWallBoxes, OfficeWallBrick, OfficeWallMarble. **Floors:** OfficeFloorOak, OfficeFloorPlum, OfficeFloorCheck, OfficeFloorLawn, OfficeFloorPool, OfficeFloorMarble. Another one is a picture of 512 x 512 that repeats, made in [textures.py](../../../scripts/blender/offices/textures.py).

## Light

`Lighting.Ambient` should be (88, 70, 116) in here, set by the client when it arrives and put back when it leaves. The warm rooms stand out against the violet hall that way. Only the pencil lamp throws shadows. Each room has one lamp without them.

## Numbers

| What | Number |
| --- | --- |
| Models | 36, shared by all offices |
| Mesh parts | 681 |
| Instances | 1,821 without finds |
| Triangles of the hall | 220,064 altogether, about 215,000 at most in view, from the entrance |
| Triangles of one office | 10,331 with all 24 stands |
| Pictures | 4 shared sheets of the models and 10 that repeat |
| Lights | 24, one with shadows |

**The finds are the heavy part.** There are 1,900 triangles in an average one, so 16 full offices have about 744,000. All of them can be in view from the entrance. The code should therefore show finds only within 60 studs of the player and hide them again beyond 70. That is at most 81 finds and 157,000 triangles in the four views measured. The same goes for signs and name plates with a `SurfaceGui`.

These numbers come from the models, not from a phone. Measure on one before the upload.

## Building it again

1. `python scripts/blender/offices/go.py` builds the models. `--bake` makes their pictures, `--textures` the repeating ones.
2. `sh scripts/blender/offices/look.sh 64 concept office inside` renders views into assets/.local/CapsuleRun/Offices/shots.
3. `python scripts/blender/offices/walk.py` walks all 22 routes.
4. `python scripts/blender/offices/stage.py` writes the pack `OfficeHall<n>.rbxmx` and prints the line for Studio.
5. `uv run --with pillow python scripts/blender/offices/plan.py` draws the plan and the comparison.

## Open

- A look in Studio, three captures and the rating of the place
- Walking it with a real avatar, camera and phone, and riding the lift. The lift needs code to move `Car`.
- The doorway is wider than in the picture, and the stairs stand at the far end. Both are for the camera.
