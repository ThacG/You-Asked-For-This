# Finds

Some maps have something that others do not. A row in `src/run/shared/Finds.luau` is all a new one needs.

- **Dice:** each find rolls alone, from the seed. The chance grows by 6 percent of itself per depth, up to 1.6 times.
- **Plan:** `src/run/server/Backrooms/Secrets.luau` changes one room, one square of open land or one buried spot, and checks the routes again. Without a find nothing changes. If there is no safe spot, the find is left out.
- **Effect:** `FindService` decides, `FindController` shows it.
- **Try one:** in Studio set the Workspace attribute `DevFind` to an id, for example `CrystalBall`, and play its place.

| Place | Find | Chance | What it does |
| --- | --- | --- | --- |
| Desert | Pyramid | 100% | The landmark, run by PyramidService |
| Desert | Caravan | 12% | Chest |
| Supermarket | ReturnsDesk, FreeSamples | 15%, 10% | Chest, heals |
| Backrooms | ActualExit, OfficeParty | 6%, 18% | Way home, heals |
| Hospital | VitaminBar, LaundryChute | 20%, 6% | Heals, way home |
| Prison | SpoonTunnel, Confiscated | 8%, 14% | Way home, chest |
| Mansion | SecretVault, TeaLeaves | 4%, 15% | Chest, shows everything |
| Station | StarRadar, MoonParcel | 20%, 5% | Shows everything, chest |
| Forest | ForestPicnic, AcornBank | 25%, 8% | Heals, buried |
| Beach | PirateChest, BeachPicnic | 1%, 20% | Buried, heals |
| Museum | NewArrivals, QuietRoom | 10%, 15% | Chest, hunters notice less |
| Circus | CrystalBall, LionLullaby | 20%, 8% | Shows everything, hunters notice less |
| Castle | RoyalSavings, SecretStair | 5%, 8% | Chest, way home |
| Arctic | MammothIce, AuroraEnd | 15%, 6% | A lit fire basket thaws the mammoth and it leaves a treasure, stay warm all job |
| Volcano | TickleHead, WarmNest | 12%, 6% | A stone head sneezes things a terrace up and leaves a treasure, a warm egg that monsters see from further |
| Underwater | BigPearl, PassingWhale | 12%, 6% | A giant clam that opens now and then, a whale whose song gives everybody air and brings loot closer |
| Jungle | TieParrot, BreakSloth | 12%, 6% | A parrot with a tie that repeats a joke and marks where the most valuable thing lies, a sloth on its break that gives something legendary to whoever stands still beside it for 20 seconds |
| Swimming pool | PoolDiver, LostKey | 10%, 8% | A diver who holds his breath since opening day: 10 seconds beside him, and he points at the best thing under water. A key on a swim ring that fits one locker with two epic things |
| Zoo, later | KeeperWhistle, EmptyEnclosure | 10%, 7% | A whistle under a bench that shuts every gate at once. An empty enclosure whose sign describes you: press the button, listen to the end and something epic comes out |
| Theme park, later | LostChild, ThirteenthCar | 9%, 6% | A voice asks for the smallest of the crew, and only they get the present at the information desk. A coaster car that stands in the wrong place: three pushes, or two if somebody helps, hang it on the train. Ride it alone and something legendary sits beside you |
| Cavern, later | CavernHoard | 20% | Chest |
| Graveyard, later | UnderTheOak, FirstPayslip | 5%, 1% | Buried |
| Farm, later | GoldenEgg, CropCircle | 15%, 8% | Chest, lifts you above the corn |

City and School have none on purpose.

## Models still to make

Until then the piece in brackets stands there. Sizes are wide, deep and high in studs. Concept picture and quality gate first.

| Find | Size | Description |
| --- | --- | --- |
| CrystalBall (TicketBooth) | 8 x 6 x 9 | Striped fortune booth with a glowing ball on a cushion |
| LaundryChute (MedCabinet) | 5 x 3 x 7.5 | Steel wall chute with an open flap and a pillow stuck in it |
| SpoonTunnel (PrisonLocker) | 5 x 3 x 7 | Torn poster over a hole in the wall, bent spoons below |
| ActualExit (Cabinet) | 6 x 2 x 8 | Ordinary fire door with a warm light behind it |
| SecretStair (WeaponRack) | 7 x 4 x 8 | Stone arch with a spiral stair going down |
| StarRadar (StationConsole) | 8 x 5 x 8 | Desk with a turning dish and a round screen |
| TeaLeaves (SideTable) | 5 x 5 x 4 | Round table with a lace cloth, a teapot and one huge cup |
| QuietRoom (MuseumBench) | 5 x 5 x 8 | Stone librarian with a finger on its lips |
| LionLullaby (CarouselHorse) | 6 x 5 x 6 | Giant wind-up music box with a sleeping lion on top |
| OfficeParty (Desk) | 9 x 5 x 5 | Desk with a cake, paper hats and a sagging banner |
| CavernHoard (TreasureChest) | 12 x 8 x 6 | Heap of coins around a large open chest |
