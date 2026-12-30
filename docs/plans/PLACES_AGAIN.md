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
| 1 | City | 5.5 | [A](../../assets/previews/Concept_City_A.png), 9.2 | Open land with real streets, pavements and six house fronts that are mixed. A clock tower on a round square. Traffic drives on the streets |
| 2 | Castle | 5.5 | [A](../../assets/previews/Concept_Castle_A.png), 9.2 | Open land inside a ring wall with gatehouse, moat and corner towers. The keep is the landmark, its ground floor can be entered |
| 3 | Circus | 6 | [A](../../assets/previews/Concept_Circus_A.png), 9.4 | Open fairground around one big top with a ring inside, carousel, ferris wheel and caravans |
| 4 | Museum | 6.5 | [A](../../assets/previews/Concept_Museum_A.png), 9.3 | Rooms stay. A great hall with a glass roof, the dinosaur, a whale and a gallery to look at |
| 5 | Prison | 6 | Older picture | Rooms stay. A cell block over three floors to look at, one watch tower |
| 6 | Station | 6.5 | Older picture | Rooms stay. A hall with a window wall onto a planet |
| 7 | Mansion | 6.5 | Older picture | Rooms stay, brighter. An entrance hall with a double staircase and a chandelier |
| 8 | School | 6 | Older picture | Rooms stay, fuller. A gym with stage and basketball hoops, worn lockers |
| 9 | Hospital | 6 | Older picture | Rooms stay, fuller. A round reception with a glass dome and a helicopter on the roof |
| 10 | Backrooms | 6.5 | Older pictures | Better surfaces only. The emptiness is what it is about |
| 11 | Supermarket, capsule | 7, 7.5 | Older pictures | Outer walls of the shop, wear on metal and paint in the capsule |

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
