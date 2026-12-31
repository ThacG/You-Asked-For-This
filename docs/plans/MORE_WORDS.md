# More words

Item 11 of the [holiday run](HOLIDAY_RUN.md): add what people of all ages type, without an end. How an entry is added is in [adding content](../ADDING_CONTENT.md). Everything needs something only it does, a picture first and a mark of 8.

Checked on 31 December with 420 common words. "Nothing" means the contract does not know the word, "nearest" that it takes something similar.

| Blank | Known | Nearest thing | Nothing |
| --- | --- | --- | --- |
| Place | Most city and building words | 65, such as graveyard → mansion, farm → forest | 24, such as cavern, candyland, poolrooms, arctic, dream |
| Monster | 26 with many names | 47, such as santa → clown, tornado → kaiju | 43, such as doppelganger, skinwalker, brainrot, scarecrow's friends the crows, dentist, noob |
| Objective | 26 with many names | 80, such as teddy bear → dog, car → phone | 35, such as magnet, balloon animals, football, pumpkin, umbrella |
| Problem | 24 | 37, such as snow → slippery | 46, such as giant, sticky, infection, confetti, big heads |

## Wave 1

| New | Blank | Only this one … |
| --- | --- | --- |
| Doppelganger, also typed as skinwalker, mimic, impostor (**in the game**) | Monster | … looks like one of you. It wears the avatar of a living crew member, strolls along at a distance and does nothing until you come within about 10 studs. It has no name above its head and copies a jump half a second late |
| Cavern (**rules work in Studio, models follow**) | Place | … has a ceiling that listens. Sprinting and breaking things makes stones come loose. Dust falls first, then the stone |
| Graveyard (**rules work in Studio, models follow**) | Place, open | … trades. Lay an item on a grave and the grave gives something else back, just as good or a rarity better. The bell calls the monsters |
| Brainrot, also typed as meme (**in the game**) | Monster | … talks you into it. An original nonsense animal of our own, half croissant and half trainer. Who hears its song walks in rhythm until they get out of earshot. No name or figure of anybody else |

## Wave 2

Picked on 31 December from the word lists of Survive Your Ideas (about 540 words) and a check of 260 common words against ours. Left out: weapons and gore, names of people, brands and figures of others.

| New | Blank | Only this one … |
| --- | --- | --- |
| Farm, also barn, tractor, field (**rules work in Studio, models follow**) | Place, open | … has a tractor for the whole crew. Tall corn hides you and the monster alike, and the tractor mows it down |
| Goose, also duck monster | Monster | … steals. It takes the thing out of your hand, honks so that everything hears it, and runs away with it. Corner it and it drops the thing |
| Teacher, also principal, mom, grandma | Monster | … only chases who runs. Walk past politely and nothing happens. Whoever is caught sits in detention until somebody signs them out |
| Scarecrow | Monster | … only moves while its crows are in the air. Loud noises send them up |
| Balloon | Objective | … lifts you. Whoever holds it jumps high and falls slowly, but it pops when something hits it, and the next one floats somewhere else |
| Football, also ball | Objective | … cannot be carried. It is kicked and rolls to the capsule, down every slope |
| Magnet | Objective | … pulls every metal thing in the shop towards whoever holds it |
| Giant heads | Problem | … makes every head grow with each minute, until doors get narrow |
| Hiccups | Problem | … makes everybody hop and squeak at their own rhythm, and monsters hear it. Standing still for three seconds stops them for a while |
| Sticky | Problem | … makes everything you touch stay on you, until you shake it off with a jump |

## Wave 3

| New | Blank | Only this one … |
| --- | --- | --- |
| Arctic, also igloo, christmas, north pole | Place, open | … freezes you slowly. Fires and the crew standing close together keep warm. The ice on the lake cracks under running feet |
| Hotel | Place | … has a lift that stops at a floor nobody pressed. Room keys open rooms, and one of them is occupied |
| Snowman | Monster | … grows while it rolls after you, melts at a fire, and stands there as a harmless snowman while you look |
| Capybara | Monster | … does nothing at all. It lies down exactly where you have to go, and other monsters calm down beside it. Food makes it move |
| Cat as a monster | Monster | … plays with you. It carries you off, puts you down and catches you again, until something shiny distracts it |
| Pinata | Objective | … has to be hit until it breaks. Its sweets roll everywhere, and all of them count |
| Rainbow | Objective | … has two ends, and somebody has to stand at each |
| Love | Problem | … ties two and two together with a ribbon. Alone it ties you to the thing you carry |
| Tag | Problem | … makes one of you "it". Monsters prefer that one, and a touch passes it on |

## Later

Candyland, volcano, airport, zoo, aquarium, stadium, western town, underwater and the moon as places. Gingerbread man, gnome, toilet monster and tornado as monsters. Piano, pumpkin, umbrella, lucky block, train and toy as objectives. Confetti, birthday and bubbles as problems.

## Farm in detail

**The feeling:** a warm evening on a farm where something walks through the corn next to you, and you can hear it as badly as it can see you.

**The ground.** Open land of 8 by 8 squares, soft hills, muddy tracks between the zones. The barn with the silo stands on the highest hill and is the landmark. The other zones: farmhouse, orchard, pig pen, chicken yard, pumpkin patch, wind pump and water tank, hay field, branch office among the bales. Half of the land is corn.

**The corn** is what the place is about. It stands in blocks of 10 by 10 studs, 9 high, with lanes in between, and forms two or three mazes of 2 by 2 squares. People and hunters can walk through the blocks. Whoever stands inside one cannot be seen from more than 12 studs away, whether person or monster. The tops of the blocks shake where something moves, so both sides can guess. Running shakes them twice as far as walking.

**The tractor** seats the whole crew: one drives, three stand on the trailer. It mows down every block of corn it touches, throws hunters aside like a car does, and is so loud that everything on the map hears it. It breaks fences and bales, and stops at trees, houses and the barn. It has fuel for 40 seconds, and cans of fuel lie around the farm (three per contract). Somebody who leaves the driver's seat stops it. The server moves it, the driver only steers.

**Safe houses:** the farmhouse and the feed store, both of one square with one narrow door.

**The edge** is low hills with fences, corn and apple trees on them.

**Finds:** a golden egg in one of the coops (15%), a crop circle in the corn that hums and lifts people a little (8%).

### Models

From the [sheet](../../assets/previews/Concept_Farm_Models1.png), rated 9.2. Width, depth and height in studs.

| Model | Size | Limit | Remarks |
| --- | --- | ---: | --- |
| RedBarn | 58 x 44 x 46 | 20,000 | The landmark. Hollow, gate 14 x 14 in front, a second one of 9 behind. Monsters fit through |
| GrainSilo | 18 x 18 x 48 | 8,000 | |
| FarmHouse | 44 x 42 x 30 | 8,000 | Safe house, inside like the other open houses: 36 square, 17 high, door of 6 x 8.5 |
| FeedStore | 42 x 41 x 26 | 8,000 | Safe house, in the style of the coop and the barn |
| ChickenCoop | 11 x 9 x 9 | 3,000 | |
| FarmTractor | 9 x 15 x 11 | 8,000 | The wheels are parts of their own named WheelFront and WheelBack, front is -Y |
| FarmTrailer | 9 x 14 x 6 | 3,000 | The bed 3.2 above the ground |
| WindMill | 13 x 13 x 36 | 8,000 | The fan wheel is a part of its own named Fan |
| WaterTank | 12 x 12 x 24 | 3,000 | |
| CornBlock | 10 x 10 x 9 | 1,500 | Real leaves in clumps. Up to 200 of them stand in the farm, so every triangle counts |
| CornStubble | 10 x 10 x 1 | 400 | What is left after the tractor |
| BigHayBale | 9 x 8 x 8.5 | 1,500 | Rolls when it is knocked |
| StoneWell | 9 x 9 x 11 | 3,000 | |
| AppleTree | 16 x 16 x 19 | 3,000 | |
| StrawScarecrow | 8 x 3 x 11 | 3,000 | Only decoration. The monster of that name gets its own model |
| PumpkinPatch | 7 x 6 x 3.4 | 1,500 | |
| RailFence, RailFenceLantern | 13.8 x 1.6 x 5 | 800 | They fit together end to end |
| PigTrough | 11 x 7 x 4 | 3,000 | Two friendly pigs |
| FarmHillA, FarmHillB | 44 x 20 x 18 | 3,000 | For the edge |
