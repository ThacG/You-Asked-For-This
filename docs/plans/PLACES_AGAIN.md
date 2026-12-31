# Older places, made again

Ten places were built before there was a quality gate. They got 5.5 to 7 because nothing in them says at once where you are. This plan makes them again, one at a time. A new version replaces the old one only after it has passed with 8 or more.

## Rules for all of them

- One big landmark that can be seen or found from far away, as in the picture. Up to 20,000 triangles.
- What lies outdoors in real life becomes open land from `src/run/server/Open`, as desert, beach and forest do. The rest keeps rooms and corridors and gets one tall hall.
- Everything stays generated from a seed, everything can break, and the special mechanic of the place stays (traffic, invisible guards, cannon and so on).
- Repeated parts are modules: at most 3,000 triangles each, with baked colour like the desert models.
- Special finds, unique items and the words of the place stay as they are.

## Order

| | Place | Now | Picture | What changes |
| --- | --- | ---: | --- | --- |
| 1 | City, done | 8.7 | [A](../../assets/previews/Concept_City_A.png), 9.2 | Open land with real streets, pavements and six house fronts that are mixed. A clock tower on a round square. Traffic drives on the streets |
| 2 | Castle, done | 8.6 | [A](../../assets/previews/Concept_Castle_A.png), 9.2 | Open land inside a ring wall with gatehouse, moat and corner towers. The keep is the landmark, its ground floor can be entered |
| 3 | Circus, done | 8.6 | [A](../../assets/previews/Concept_Circus_A.png), 9.4 | Open fairground around one big top with a ring inside, carousel, ferris wheel and caravans |
| 4 | Museum, done | 8.3 | [A](../../assets/previews/Concept_Museum_A.png), 9.3 | Rooms stay. A great hall with a glass roof, the dinosaur, a whale and a gallery to look at |
| 5 | Prison, done | 8.2 | [Hall](../../assets/previews/Concept_PrisonHall_A.png) | See [four halls](#four-halls-prison-station-school-hospital) |
| 6 | Station, done | 8.3 | [Hall](../../assets/previews/Concept_StationHall_A.png) | See four halls |
| 7 | Mansion, done | 8.6 | [A](../../assets/previews/Concept_Mansion_A.png) | Rooms stay, brighter. An entrance hall with a double staircase and a chandelier |
| 8 | School, done | 8.4 | [Hall](../../assets/previews/Concept_SchoolHall_A.png) | See four halls |
| 9 | Hospital, done | 8.3 | [Hall](../../assets/previews/Concept_HospitalHall_A.png) | See four halls |
| 10 | Backrooms | **8.3, done** | Concept_Backrooms_D | New wallpaper, carpet tiles and ceiling, rows of glowing panels. The live game keeps the old surfaces until the new ones are uploaded |
| 11 | Supermarket, done | 8.2 | Concept_Shop_C | Every department has painted walls with its goods and tiles below. The live game keeps the steel walls until the pictures are uploaded |
| 12 | Capsule, done | 8.3 | Older pictures | Scuffed metal, chipped paint and leather seats, inside and outside. Same shapes. The live game keeps the plain colours until the upload |

## City in detail

**The feeling:** a friendly old town at dusk that has no brakes. You hear a horn, look left and right, and run.

**The ground.** The board has 8 by 8 squares of 40 studs. Two streets run north to south and two run west to east, each a whole square wide: 22 studs of road and 9 studs of pavement on both sides. They are never next to each other, and the seed picks where they lie. Where two of them cross, one crossing becomes the round square with the clock tower, and the cars drive around it on the other streets. Everything between the streets is a block. Houses stand along the pavement with their fronts to the street. Behind them is a courtyard with containers, trees and fire escapes, which is where hunters lose you. Gaps of 16 studs or more lead into every courtyard, from two sides at least.

**Traffic** keeps its rules: it honks, blinks and does not brake. It enters and leaves in a tunnel under the row of houses at the edge of town instead of a wall.

**Safe houses:** the diner and the launderette. Both can be entered on the ground floor through one narrow door.

**The edge** is a closed row of houses, so nobody sees the end of the world.

### Models

From the [sheet](../../assets/previews/Concept_City_Models1.png), rated 9.2. Width, depth and height in studs. A person is about 5.5 high, and a door is 8.5 high and 5 wide.

| Model | Size | Limit | Remarks |
| --- | --- | ---: | --- |
| ClockTower | 18 x 18 x 70 | 20,000 | The landmark. Four clock faces that glow, hands as parts of their own named Hour and Minute |
| BakeryHouse, BarberHouse, FireEscapeHouse, BrownstoneHouse | 36 x 16 x 38 to 54 | 8,000 | Only the fronts are modelled in depth. Windows, bricks and goods come from the baked texture. The back is a plain brick wall with windows |
| LaunderetteHouse | 36 x 24 x 44 | 8,000 | Safe house. Ground floor hollow, 13 high, door in the middle of the front |
| Diner | 34 x 24 x 17 | 8,000 | Safe house. Hollow, counter and booths inside, door in the front |
| Cinema | 60 x 30 x 46 | 8,000 | The big one of the side streets. Empty sign, the game writes on it |
| SubwayStairs | 16 x 10 x 12 | 3,000 | The stairs lead down to a dark end. For looks, and a spot to hide behind |
| BusShelter | 14 x 6 x 9 | 3,000 | |
| CityBus | 9 x 30 x 14 | 8,000 | Also drives, so its wheels touch the ground and the front is -Y |
| CityTaxi, CityVan | 7 x 15 x 6.5, 7.5 x 17 x 8.5 | 3,000 | Also drive |
| CallBox | 4.5 x 4.5 x 10 | 3,000 | |
| OldStreetLamp, TrafficLight | 2.5 wide, 13 and 12 high | 1,500 | |
| PavementTree | 6 x 6 at the foot, 20 high | 3,000 | Real leaves in clumps, never flat cards |
| RedHydrant | 2.5 x 2.5 x 4 | 1,500 | |
| WasteContainer | 9 x 6 x 6.5 | 3,000 | |
| StoneFountain | 18 x 18 x 13 | 8,000 | The water as a part of its own named Water |
| PaperKiosk | 12 x 9 x 13 | 3,000 | |
| TownEdgeA, TownEdgeB | 60 x 16 x 46 | 8,000 | Closed rows of simple houses for the edge, B with a tunnel of 14 x 16 in the middle |

## Castle in detail

**The feeling:** you got in easily, which should have made you think. The gate falls shut behind you now and then, and somebody up there has a catapult.

**The ground.** Open land of 8 by 8 squares inside a closed ring wall with a tower at every corner. The capsule stands in front of the gatehouse, on the near side of the moat. The drawbridge is the short way in, a broken piece of wall further along is the long one. The keep stands on a hill in the middle and can be seen from everywhere. Around it lie the market, the stables, the blacksmith, the chapel, the kitchen and a training ground, each on a square of its own that the seed picks. Between them is trodden earth with grass at the sides.

**The catapult** keeps its rules. The gatehouse has a portcullis that a lever opens, from either side.

**Safe houses:** the chapel and the kitchen, each with one narrow door.

**The edge** is the ring wall, with fir trees behind it. Only a giant breaks it, and behind it the land ends.

### Models

From the [sheet](../../assets/previews/Concept_Castle_Models1.png), rated 9.1. Width, depth and height in studs.

| Model | Size | Limit | Remarks |
| --- | --- | ---: | --- |
| Keep | 50 x 44 x 64 | 20,000 | The landmark. The hall on the ground floor is hollow, 16 high, the door 9 wide |
| GateHouse | 62 x 20 x 40 | 8,000 | Way through of 14 x 16. The grille is a part of its own named Grille |
| CornerTower | 20 x 20 x 48 | 8,000 | |
| RingWall, RingWallBroken | 40 x 8 x 24 | 3,000 | They fit together end to end. The walkway of the first is modelled, the second has a gap of 14 |
| DrawBridge | 16 x 30 x 18 | 8,000 | Lies flat over the moat, chains as thick links |
| ChapelSmall | 22 x 34 x 34 | 8,000 | Safe house. Hollow, benches inside |
| CastleKitchen | 32 x 22 x 22 | 8,000 | Safe house. Hollow, the pot stands inside |
| StableRow, BlacksmithHouse | 36 x 18 x 19, 30 x 20 x 24 | 8,000 | Open at the front. Two friendly horses in the stable |
| CastleStall, CourtWell, HayWagon | about 12 x 8 x 11 | 3,000 | |
| BigCatapult | 10 x 16 x 13 | 3,000 | The arm is a part of its own named Arm |
| FireBasket, ShieldRack, StackedBarrels, StrawDummy, CastleBanner, WaterTrough | 3 to 10 wide | 1,500 | The rack holds blunt training weapons |

## Circus in detail

**The feeling:** the show is over and nobody switched it off.

**The ground.** Open land of 8 by 8 squares at night, grass with paths of planks. The capsule stands in front of the gate. The big top is the landmark in the middle: people walk in, the ring and the stands are inside, and the cannon is there. Carousel, ferris wheel and hall of mirrors stand far from each other, so that every direction has one. Caravans form a small camp. Stalls line the paths.

**What moves:** the carousel and the wheel turn slowly all the time. Whoever stands on the carousel turns with it, and monsters that step on it do too.

**The cannon** keeps its rules, and a second one stands outside. **Safe houses:** two of the caravans.

**The edge** is a striped fence with string lights and fir trees behind it.

### Models

From the [sheet](../../assets/previews/Concept_Circus_Models1.png), rated 9.1.

| Model | Size | Limit | Remarks |
| --- | --- | ---: | --- |
| CircusTent | 90 x 72 x 62 | 20,000 | The landmark. Hollow, two entrances of 14 x 14, canvas thick enough to look right from inside |
| FerrisWheel | 44 x 16 x 52 | 8,000 | The wheel and the gondolas are parts of their own, so that the gondolas stay upright |
| Carousel | 36 x 36 x 30 | 8,000 | The turning part is separate from the base |
| MirrorHall | 34 x 24 x 28 | 8,000 | Hollow, way through |
| CircusGate | 26 x 5 x 20 | 3,000 | Way through of 14 x 12 |
| CaravanRed, CaravanGreen, CaravanBlue | 20 x 11 x 15 | 8,000 | The red and the green one are hollow safe houses |
| CanStall, BearStall | 12 x 8 x 13 | 3,000 | |
| CircusRing, StandSection, TrapezeTower | 34 x 34 x 3, 18 x 14 x 12, 14 x 8 x 26 | 3,000 | For the inside of the big top |
| PopcornWagon, CandyFlossCart, SpottedCar, StarCannon | 6 to 13 long | 3,000 | The car has a plain friendly smile |
| BalloonCrate, LightPost, StripedFence, StrengthTower, CircusLantern, JugglingPile, StarDrum | 3 to 12 | 1,500 | |

## Museum in detail

**The feeling:** you are alone with a whale, a dinosaur and a very expensive silence.

**The rooms.** The museum stays a building made by the maze, since that is what a museum is. What changes is the hall of 80 by 80 studs, which exists in every museum: it becomes the great hall, 44 high, with the glass roof over it. The dinosaur stands in the middle, the whale hangs above it, and the double stairs at the far wall lead to a gallery 12 up that runs along three sides. From the gallery people look down on hunters, and a second small staircase leads down again, so nobody is trapped up there. Hunters use both stairs. The ordinary rooms are 17 high as before and keep their themes: Egypt, knights, space, paintings, gems, the vault.

**The lasers** keep their rules. The frame of the laser gate shows where the beams will be before they are on.

**Breaking:** the whale falls when its ropes are cut by something big, and whatever stands under it is out of business for a while.

### Models

From the [sheet](../../assets/previews/Concept_Museum_Models1.png), rated 9.1. Width, depth and height in studs.

| Model | Size | Limit | Remarks |
| --- | --- | ---: | --- |
| RexSkeleton | 34 x 14 x 26 | 20,000 | The landmark, with the rock and the base |
| HangingWhale | 22 x 38 x 13 | 8,000 | Its ropes are 8 long and a part of their own named Ropes |
| GrandStairs | 44 x 26 x 12, rail 16 | 8,000 | Two flights with real steps for walking, a way through of 9 x 10 under it |
| HallRoof | 80 x 20 x 16 | 8,000 | One bay, four of them cover the hall. Glass as its own surface, moon and stars behind it |
| MarbleColumn | 5 x 5 x 17 and 44 | 1,500 | Two heights, PillarTall for the hall |
| GalleryRail | 10 x 1 x 4 | 500 | Not on the sheet, made like the rail of the stairs |
| ReceptionDesk | 16 x 9 x 6 | 3,000 | |
| GoldCoffin, JackalStatue, PlateKnight, RocketExhibit, GemCluster, RingedGlobe, GiantAmmonite, TuskStand | 4 to 7 wide, 6 to 13 high | 3,000 | The knight holds a blunt sword, point down |
| GemCaseBlue, GemCaseRed | 5 x 4 x 7 | 1,500 | |
| PaintingLarge, PaintingSmall | 9 x 0.8 x 7, 5 x 0.7 x 6 | 800 | Our own pictures, never a known painting |
| LeatherBench, RopeBarrier, PalmPot, BrassWallLamp, CoatRack, PostcardRack, ToyShelf, MarbleBust | 3 to 9 | 1,500 | |
| LaserFrame | 14 x 3 x 13 | 3,000 | The beams belong to the game, not to the model |

## Four halls: prison, station, school, hospital

These four stay buildings from the maze and keep their special rule, their items and their small rooms. What they lack is one tall room that says where you are. As in the museum and the hotel, the hall of 80 by 80 studs, 44 high, becomes that room, in every seed. Each hall has a landmark, a gallery 12 up with two ways down, one thing that falls, and one small rule of its own.

| Place | The hall | Landmark | Its own small rule | What falls |
| --- | --- | --- | --- | --- |
| Prison | A cell block on three floors around a yard, orange doors, morning light through high barred windows | A round watch tower in the middle with a searchlight | The searchlight walks around the hall. Whoever stands in it for a second sets off the horn, 130 studs. Its lever in the tower turns it off for 30 seconds. It also blinds hunters for 2 seconds | The lamp of the tower |
| Station | An observation deck, one wall all of glass with a ringed planet and passing rocks behind it | A green reactor column that goes through all floors | When the hall loses its gravity, people float up to the gallery. Grip bars along the glass pull them along | A satellite that hangs from the ceiling |
| School | A gym with a stage, wall bars, climbing ropes and two baskets | The stage with its curtain and a big papier-mâché dinosaur | Balls lie around. A ball through a basket rings the break bell, and every hunter leaves for the yard for 8 seconds. Once a minute | The dinosaur |
| Hospital | A round reception under a glass dome, white, mint and warm wood, tall plants | A red rescue helicopter on the glass roof, seen from below, and a giant heart model under it | The pneumatic post: put loot into a tube, press, and it lies in the rack beside the capsule door. One small thing every 20 seconds | The heart model, which bounces |

### Models of the halls

Width, depth and height in studs. Each hall gets its own picture and its own sheet in this order.

**Prison:** GuardTower (18 x 18 x 34, 20,000, the lamp is a part of its own named Lamp), CellFront (13 x 2 x 12, 3,000, the door is a part named Door), CellInside (13 x 9 x 12, 3,000), CatwalkRail (10 x 1 x 4, 500), YardStair (9 x 22 x 12, 3,000), BarWindow (14 x 2 x 12, 1,500), MessTable (12 x 9 x 5, 3,000), WeightBench (9 x 7 x 6, 3,000), VisitBooth (16 x 6 x 10, 3,000), LaundryCart (7 x 5 x 6, 1,500), HornLamp (3 x 3 x 4, 800), TowerLever (3 x 2 x 6, 800).

**Station:** ReactorColumn (18 x 18 x 44, 20,000), PlanetWindow (20 x 3 x 40, 3,000, four side by side), DeckRail (10 x 1 x 4, 500), DeckStair (9 x 22 x 12, 3,000), HangingSatellite (24 x 14 x 10, 8,000), HoloTable (11 x 11 x 5, 3,000), PilotDesk (14 x 6 x 7, 3,000), GreenShelf (9 x 4 x 11, 3,000), SleepPod (6 x 5 x 12, 3,000), SuitLocker (6 x 4 x 11, 3,000), PipeRun (10 x 4 x 5, 1,500), GripBar (10 x 1 x 2, 500).

**School:** GymStage (44 x 18 x 24, 8,000), PaperDino (18 x 10 x 16, 8,000), BasketHoop (8 x 8 x 16, 1,500), WallBars (12 x 1.5 x 14, 1,500), ClimbRope (4 x 4 x 24, 500), Bleachers (24 x 10 x 9, 3,000), VaultingBox (7 x 4 x 5, 800), GymMat (9 x 5 x 1, 300), ScoreBoard (12 x 2 x 7, 1,500), TrophyCase (11 x 4 x 10, 3,000), GymLocker (9 x 3 x 10, 1,500), BallCart (6 x 5 x 6, 1,500).

**Hospital:** RescueHelicopter (22 x 40 x 14, 20,000, rotors as a part named Rotor), GlassDome (80 x 80 x 16 in four quarters, 3,000 each), HeartModel (14 x 11 x 17, 8,000), RoundReception (26 x 26 x 6, 8,000), TubeStation (6 x 4 x 11, 3,000), WaitingSofa (14 x 5 x 5, 1,500), RoundPlanter (10 x 10 x 14, 3,000), WheelBed (5 x 11 x 6, 3,000), DripStand (3 x 3 x 9, 800), GlassRail (10 x 1 x 4, 500), WardDoor (12 x 2 x 12, 1,500), FloorSign (8 x 1 x 10, 800, pictures instead of words).

## Mansion in detail

The rooms, the maze and the special rule stay. The entrance hall of 80 by 80 studs, 44 high, joins them like the four halls, with the same gallery and stairs from the shared module.

**Landmark:** a double staircase, 34 wide, that splits in the middle under a clock taller than a person. A chandelier 20 wide hangs above it.

**Its own small rule: the house likes manners.** A bell pull hangs beside the clock. Whoever pulls it (once a minute, for everybody) has all candles lit for 20 seconds: monsters keep out of the hall and the portraits point with their eyes to the nearest piece of loot. Break something in the hall and the candles go out for 20 seconds instead.

**What falls:** the chandelier. Three knocks against its rope on the gallery bring it down, and it stuns whatever stands under it for 6 seconds.

**Light:** brighter than today. Moonlight through tall windows, warm candles, and no corner that is black.

Models: GrandStair (34 x 26 x 14, 20,000), GrandChandelier (20 x 20 x 14, 8,000), TallClock (7 x 4 x 20, 3,000), BigFireplace (16 x 5 x 16, 3,000), ArmourStand (4 x 4 x 9, 3,000), EyePortrait (7 x 1 x 9, 1,500, eyes as a part named Eyes), MirrorFrame (7 x 1 x 11, 1,500), PipeOrgan (18 x 8 x 20, 8,000), CandleStand (3 x 3 x 9, 800), MoonWindow (12 x 2 x 22, 3,000), BellPull (1 x 1 x 8, 500), OldRail (10 x 1 x 4, 500).
