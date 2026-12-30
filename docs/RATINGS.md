# Ratings

Everything in the game with its rating, worst first. Written by `scripts/quality/ratings.py`, never by hand. It is written again after every new rating.

**8 or more is good enough for the game.** 6 and 7 can stay for now. Below 6 should be made again.

**To change a mark,** tell Claude or Codex, for example “the beach is a 3, there is no sea”. What Thac or Mint says counts more than any other mark.

| Judged by | Means |
| --- | --- |
| gate | Rated on several points with the [quality gate](QUALITY_GATE.md). It had to pass to get into the game. |
| first look | Older than the gate. One mark from one look on 30 December 2026. |
| computer | A program listened and compared it with what it should sound like |
| Thac, Mint | Their own verdict |

## Overview

| | How many | Average | Good (8 and up) | Make again (below 6) | Not judged |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Places](#places) | 15 | 6.4 | 2 | 3 | 0 |
| [Characters](#characters) | 52 | 6.8 | 12 | 9 | 0 |
| [Models](#models) | 653 | 6.8 | 119 | 99 | 39 |
| [Screens](#screens) | 11 | 8.7 | 10 | 0 | 0 |
| [Effects](#effects) | 10 | 7.4 | 3 | 0 | 0 |
| [Film](#film) | 1 | 7.0 | 0 | 0 | 0 |
| [Sounds](#sounds) | 197 | 8.6 | 183 | 14 | 0 |
| [Music](#music) | 25 | 8.0 | 22 | 0 | 3 |
| [Concept art](#concept-art) | 23 | 9.0 | 23 | 0 | 0 |

## Make these again first

The lowest marks of everything players see or hear. Small models are listed further down.

| Mark | What | What is weak |
| ---: | --- | --- |
| **3.5** | Cheese (characters) | a yellow box with rings on it. Needs a wedge with real holes. |
| **4** | Fish (characters) | a round orange blob with a mouth. Needs a body, a tail and fins you see from every side. |
| **4** | Alien Chatter (sounds) | sounds like a witch cackling 91%, not like an alien talking |
| **4** | Car Bump (sounds) | sounds like a whoosh 84%, not like a car bumping into something |
| **4** | Gravity On (sounds) | sounds like an electric zap 100%, not like a machine powering up; too quiet, 0.18 of 1 at its loudest; cut off at the end |
| **4** | Monkey Chatter (sounds) | sounds like a crocodile hissing 100%, not like a monkey chattering |
| **4** | Office Shift (sounds) | sounds like a flamethrower 100%, not like a heavy wall grinding over the floor; too quiet, 0.04 of 1 at its loudest |
| **4** | Orb Hum (sounds) | sounds like an electric zap 76%, not like a magic orb humming; too quiet, 0.14 of 1 at its loudest |
| **4** | Penguin Honk (sounds) | sounds like a witch cackling 99%, not like a penguin calling |
| **4** | Problem Whistle (sounds) | sounds like steam hissing 89%, not like a referee whistle |
| **4** | Rabbit Squeak (sounds) | sounds like a crocodile hissing 99%, not like a small animal squeaking; too quiet, 0.02 of 1 at its loudest |
| **4** | Room (sounds) | sounds like a piano 75%, not like a quiet office at night; too quiet, 0.02 of 1 at its loudest |
| **4** | Saucer Beam (sounds) | sounds like a sword 75%, not like a flying saucer beam |
| **4** | Scorpion Nest (sounds) | sounds like a snake hissing 100%, not like many insects skittering |
| **4** | Shop Power Cut (sounds) | sounds like a cannon 97%, not like the power of a building failing |
| **4** | Skeleton Spot (sounds) | sounds like a trombone 93%, not like a skeleton shrieking and rattling; sounds small |
| **4.5** | Forest (places) | rooms with a tree pattern on the walls, very dark, trees and bushes are green lumps. Should be open ground. |
| **4.5** | Phone (characters) | a flat slab with a mouth |
| **5** | Money (characters) | a plain sack with a small dollar sign |
| **5** | Banana (characters) | short and thick, the peel looks stuck on |
| **5.5** | City (places) | good skyline and shop fronts, but it is made of square rooms and not of streets, and the towers are boxes |
| **5.5** | Castle (places) | good stone and torch light, but a castle in name only: square yards, no gate, no keep, no height |
| **5.5** | Homework (characters) | you can read it, but it is only a box |
| **5.5** | Sock (characters) | reads as a Christmas stocking |
| **5.5** | Bees (characters) | the queen's crown is far too big and hides her face |
| **5.5** | Rabbit (characters) | plain and stiff, little fur, nothing of its own |

## Places

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **4.5** | [Forest](../assets/previews/Place_Forest.jpg) | rooms with a tree pattern on the walls, very dark, trees and bushes are green lumps. Should be open ground. | first look |
| **5.5** | [Castle](../assets/previews/Place_Castle.jpg) | good stone and torch light, but a castle in name only: square yards, no gate, no keep, no height | first look |
| **5.5** | [City](../assets/previews/Place_City.jpg) | good skyline and shop fronts, but it is made of square rooms and not of streets, and the towers are boxes | first look |
| **6** | [Circus](../assets/previews/Place_Circus.jpg) | you know at once where you are, but there is no big tent with a ring to stand in | first look |
| **6** | [Hospital](../assets/previews/Place_Hospital.jpg) | the models are good, the rooms are bare and the walls are plain | first look |
| **6** | [Prison](../assets/previews/Place_Prison.jpg) | good walls and doors, no cell block over several floors that would make it a prison at first glance | first look |
| **6** | [School](../assets/previews/Place_School.jpg) | clear and tidy, but bare. Few things in each room, and all lockers look new. | first look |
| **6.5** | [Backrooms](../assets/previews/BackOffice_Hunter.jpg) | the yellow light and the emptiness work. The surfaces are flat from close by. | first look |
| **6.5** | [Mansion](../assets/previews/Place_Mansion.jpg) | good wood and wallpaper, too dark to enjoy, no staircase as a landmark | first look |
| **6.5** | [Museum](../assets/previews/Place_Museum.jpg) | beautiful floor, rooms with a theme. Too few exhibits, no great hall with one big thing in it. | first look |
| **6.5** | [Station](../assets/previews/Place_Station.jpg) | clean and readable, but no view of space, which is the whole point of a space station | first look |
| **7** | [Supermarket](../assets/previews/Place_Supermarket.jpg) | the best of the older places: wet floor, red emergency light, full shelves. The outer walls are plain. | first look |
| **7.5** | [Capsule](../assets/previews/Capsule_Docked.jpg) | full of detail and jokes, and you know it is yours. Metal and paint have no wear yet. | first look |
| **8** | [Lobby](../assets/previews/BossDesk_Overview.jpg) | matches its picture and is fun to look at. Still waits for Thac's verdict, and heavy for phones. | first look |
| **8.7** | [Desert](../assets/previews/Desert_Play1.jpg) | far dunes have a white sheen against the sun; the back of the trading post is a plain wall; played by one player only | gate |

## Characters

Animals, monsters and things to catch. Pictures: [1](../assets/previews/sheets/Characters1.jpg), [2](../assets/previews/sheets/Characters2.jpg), [3](../assets/previews/sheets/Characters3.jpg), [4](../assets/previews/sheets/Characters4.jpg).

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **3.5** | Cheese | a yellow box with rings on it. Needs a wedge with real holes. | first look |
| **4** | Fish | a round orange blob with a mouth. Needs a body, a tail and fins you see from every side. | first look |
| **4.5** | Phone | a flat slab with a mouth | first look |
| **5** | Banana | short and thick, the peel looks stuck on | first look |
| **5** | Money | a plain sack with a small dollar sign | first look |
| **5.5** | Bees | the queen's crown is far too big and hides her face | first look |
| **5.5** | Homework | you can read it, but it is only a box | first look |
| **5.5** | Rabbit | plain and stiff, little fur, nothing of its own | first look |
| **5.5** | Sock | reads as a Christmas stocking | first look |
| **6** | Cake | the icing hangs down like fingers | first look |
| **6** | Coffee | clean and simple, nothing special | first look |
| **6** | Diamond | clear at a glance, plain | first look |
| **6** | Shark | two thin fins stand on its head like ears | first look |
| **6** | Slime | good idea with things inside, plain outline | first look |
| **6** | Yeti | the fur is made of loose flat triangles | first look |
| **6.5** | Bear | good teeth, the fur is only spikes at the sides | first look |
| **6.5** | Capybara | the orange makes it, the head is one big lump | first look |
| **6.5** | Donut | good shape, simple | first look |
| **6.5** | Monkey | good face, stands like a dog | first look |
| **6.5** | Pig | friendly, the body is one ball | first look |
| **6.5** | Pizza | clear, toppings are few | first look |
| **6.5** | Taco | good salad, the shell is flat | first look |
| **7** | Burger | clear layers, good shape | first look |
| **7** | Cow | the glasses make it, the body is one ball | first look |
| **7** | Devil | good suit and horns, the face is busy | first look |
| **7** | Dog | good face, legs are straight posts | first look |
| **7** | Duck | the swimming ring makes it | first look |
| **7** | Ice Cream | good cone and scoops | first look |
| **7** | Mummy | the bandages read well, the head is stiff | first look |
| **7** | Ninja | clear, a little plain | first look |
| **7** | Penguin | clear outline, plain back | first look |
| **7** | Toilet | clear and funny | first look |
| **7** | Wizard | good hat and beard, small for a monster | first look |
| **7.5** | Alien | three eyes and the visitor badge | first look |
| **7.5** | Ghost | the coffee mug and the badge | first look |
| **7.5** | Gorilla | strong outline and work clothes | first look |
| **7.5** | Snake | good hood and tie | first look |
| **7.5** | Werewolf | strong outline, the fur is spiky | first look |
| **7.5** | Witch | strong hat and nose | first look |
| **7.5** | Zombie | the office shirt makes it ours | first look |
| **8** | Cat | Thac's pick, moves like a cat | first look |
| **8** | Chicken | the first character, a face you remember | first look |
| **8** | Clown | colourful and creepy | first look |
| **8** | Dinosaur | scary now, helmet and armour. Thac liked it. | first look |
| **8** | Dragon | wings, tie and glasses | first look |
| **8** | Pirate | full of detail | first look |
| **8** | Robot | good parts, the sad screen | first look |
| **8** | Skeleton | good bones and face | first look |
| **8** | Spider | scary and funny in its shoes | first look |
| **8** | Statue | looks like stone, the bird on the hat | first look |
| **8** | Vampire | cape and face are strong | first look |
| **8.5** | Kaiju | Thac's pick, strong outline and crystals | first look |

## Models

One table for each place. Models with the same mark share a row.

### Forest

Average 5.2 · [picture](../assets/previews/sheets/Forest.jpg). Plants are green lumps without leaves or bark

| Mark | Models |
| ---: | --- |
| **3** | Berry Bush, Hanging Vines, Shelf Fungus, Tree Top, Wild Hedge |
| **3.5** | Birch Tree, Moss Boulder, Old Tree, Pine Top |
| **6** | Camp Chair, Camp Fire, Camp Tent, Camp Tent B, Cool Box, Lantern Post, Log Pile, Mushroom Ring, Trail Canoe, Trail Post, Tree Carving, Tree Stump |
| **7** | Bee Hives, Out House, Picnic Table, Wood Shed |

### Smash

Average 5.4 · [picture](../assets/previews/sheets/Smash.jpg). Loose goods and wrecks, angular on purpose because hundreds of them can lie around

| Mark | Models |
| ---: | --- |
| **4** | One Apple, One Bag, One Cabbage, One Fish |
| **5.5** | Chunk Beam, Chunk Board, Chunk Box, Chunk Crate, Chunk Glass, Chunk Panel, Chunk Plank, Chunk Post, Chunk Screen, Chunk Sheet, Chunk Tile, Chunk Wall A, Chunk Wall B, Chunk Wall C, One Bottle, One Bread, One Can, One Can 2, One Cereal, One Cereal 2, One Duck, One Jar, One Milk, One Roll, One Soap, Wreck Counter, Wreck Crate, Wreck Desk, Wreck Display, Wreck Freezer, Wreck Fridge, Wreck Locker, Wreck Pallet, Wreck Rack, Wreck Rubble, Wreck Shelf, Wreck Shelf Low, Wreck Till |
| **7** | One Chair, One Trolley |

### Castle

Average 5.9 · [picture](../assets/previews/sheets/Castle.jpg). Good shapes, flat colours without stone or wood grain

| Mark | Models |
| ---: | --- |
| **3.5** | Hay Cart |
| **4** | Arrow Slit, Battlement, Iron Brazier, Wall Torch |
| **5** | Hay Bale, Supply Sacks, Training Dummy, Turret Top |
| **6** | Archery Target, Banner Stand, Catapult Arm, Chain Hook, Knight Shield, Mantlet, Royal Banner |
| **7** | Barrel Stack, Feast Table, King Statue, Market Stall, Smith Forge, Stocks, Stone Well, Weapon Rack |
| **7.5** | Cannon Balls, Catapult, Throne Seat |

### Office

Average 5.9 · [picture](../assets/previews/sheets/Office.jpg). Right proportions, one plain colour each. The colours come from the place.

| Mark | Models |
| ---: | --- |
| **5** | One Binder, One Folder, One Paper, Wreck Office Counter, Wreck Office Desk, Wreck Table |
| **6** | Cubicle Wall, File Boxes, Filing Cabinet, Filing Row, Meeting Table, Office Counter, Office Desk Bare, Office Plant, Office Rack, One Keyboard, One Mug, One Stapler, Waiting Chair, Wall Clock, Wall Notice, Wall Phone, Wall Socket, Wall Vent, Wet Spot Sign, Wreck Boxes, Wreck Cabinet, Wreck Copier, Wreck Cubicle, Wreck Filing, Wreck Rack IT |
| **7** | Copier, Office Chair, Office Desk, Water Cooler |

### Museum

Average 6.0 · [picture](../assets/previews/sheets/Museum.jpg). Clear shapes, exhibits are too simple to be looked at

| Mark | Models |
| ---: | --- |
| **3.5** | Tribal Mask |
| **4.5** | Alarm Horn, Fossil Slab, Meteor Stand |
| **5** | Bust Plinth, Gold Frame A, Gold Frame B, Mammoth Model, Stone Idol |
| **6** | Fuse Box, Info Stand, Laser Post, Laser Post Low, Museum Banner, Museum Bench, Sarcophagus, Totem Pole |
| **7** | Art Crates, Gift Shelf, Glass Case, Great Globe, Long Case, Picture Wall, Rocket Model, Ticket Desk, Vase Stand, Velvet Rope |
| **7.5** | Dino Bones |

### City

Average 6.2 · [picture](../assets/previews/sheets/City.jpg). Clear shapes, flat colours without dirt

| Mark | Models |
| ---: | --- |
| **3.5** | Street Tree |
| **4** | Tower A, Tower B, Tower C |
| **5** | Parked Car, Parked Car B, Poster Wall, Shop Awning |
| **6** | Aircon Box, Bus Stop, Cab Button, Cafe Table, Fire Escape, Park Bench, Sign Noodle, Sign Open, Street Lamp, Tunnel Gate |
| **7** | Car Bus, Dumpster, Founder Statue, Hot Dog Cart, Mail Box, News Stand, Phone Booth, Road Barrier, Scaffold |
| **7.5** | Car Police, Car Taxi, Car Van, Fire Hydrant, Traffic Cone, Trash Cans |

### Circus

Average 6.4 · [picture](../assets/previews/sheets/Circus.jpg). Colourful and clear, flat colours

| Mark | Models |
| ---: | --- |
| **3** | Mask Pair |
| **5** | Big Top, Bulb Arrow, Bulb Star, Pennants, Ring Block |
| **6.5** | Ball Pyramid, Balloon Stand, Bleachers, Elephant Stool, Fire Hoop, Flag Top, Fun Mirror, High Striker, Prop Trunk, Ring Light, Show Poster, Show Poster B, Tightrope Pole |
| **7.5** | Candy Cart, Carousel Horse, Circus Cannon, Clown Car, Game Stall, Lion Cage, Popcorn Cart, Ticket Booth, Wheel Top |

### Shop

Average 6.5 · [picture](../assets/previews/sheets/Shop.jpg). Full shelves look good from a distance, simple from close by

| Mark | Models |
| ---: | --- |
| **4** | Footprint |
| **5** | Bones, Feed, Goods Gap, Goods Mess, Litter, Mop |
| **6.5** | Arrow, Banner Fresh, Banner Run, Banner Sale, Basket, Baskets, Bin, Bunting, Can Spill, Cartons, Cold Rack, Cone, Cooler, Counter Bread, Counter Fish, Cubicle, Desk Manager, Display Boxes, Dock Gate, Drain, Duct, Edge Roof, Edge Wall, Exit Door, Exit Wide, Filing, Floor Line, Frame Door, Frame Wide, Freezer Peas, Freezer Pizza, Fridge Drinks, Fridge Meat, Glass Bits, Goods Bags A, Goods Bags B, Goods Bottles A, Goods Bottles B, Goods Bottles C, Goods Bread, Goods Cereal C, Goods Ducks, Goods Jars A, Goods Jars B, Goods Milk B, Goods Rolls, Goods Soap A, Goods Soap B, Hang Meat, High Window, Icon Aisles, Icon Bakery, Icon Butcher, Icon Checkouts, Icon Dock, Icon Freezers, Icon Produce, Icon Warehouse, Lamp Case, Lane Open, Lane Shut, Load Boxes, Load Crates, Load Drums, Load Sacks, Load Wrap, Lockers, Oven, Pallet Boxes, Pallet Jack, Pallet Wrap, Pillar, Rack, Server Rack, Shelf Broken, Shelf Low, Sign Frame, Sinks, Siren |
| **7.5** | Desk Security, Display Bin, Display Cans, Generator, Goods Cans A, Goods Cans B, Goods Cereal A, Goods Cereal B, Goods Milk A, Lost Trolley, Safe, Shelf |
| **–** | Spill, Staff Fridge, Stand Apples, Stand Bananas, Stand Cabbages, Stand Carrots, Stand Oranges, Stand Pumpkins, Switchgear, Table Break, Till, Trash Bags, Tray, Trolleys, Truss, Vending, Wall Board, Wall Bread, Wall Camera, Wall Clock, Wall Crates, Wall Days, Wall Extinguisher, Wall Fuses, Wall Grille, Wall Hose, Wall Knives, Wall Phone, Wall Pipes, Wall Poster Quiet, Wall Poster Sale, Wall Poster Staff, Wall Sweets, Wall Thermo, Wall Tools, Wall Trim, Wet Sign |

### Capsule

Average 6.9 · [picture](../assets/previews/sheets/Capsule.jpg). Many details, the outside pieces are plain

| Mark | Models |
| ---: | --- |
| **6** | Cap Ceiling, Cap Floor, Hull Clock, Hull Globe, Hull Lunchbox, Hull Stapler, Hull Tape |
| **7** | Cap Back, Cap Cargo, Cap Console, Cap Door, Cap Locker, Cap Side L, Cap Side R, Hull Door, Top Globe, Top Lunchbox, Top Tape |
| **8** | Cap Front, Cap Seat, Top Clock, Top Stapler |

### Loot

Average 7.2 · [picture](../assets/previews/sheets/Loot.jpg). Clear at a glance

| Mark | Models |
| ---: | --- |
| **5** | Fish |
| **6** | Meat, Pizza |
| **7** | Beans, Cheese, Egg, Mug |
| **8** | Briefcase, Cash, Parcel, Pineapple, Plush, Register |

### Hospital

Average 7.2 · [picture](../assets/previews/sheets/Hospital.jpg). Clean and friendly, everything belongs together

| Mark | Models |
| ---: | --- |
| **6** | Clinic Poster, Eye Chart, Glove Boxes, Soap Box, Wall Monitor |
| **7.5** | Call Button, Clinic Counter, Clinic Desk, Drip Stand, Med Cabinet, Med Shelf, Plant Cast, Surgery Lamp, Surgery Table, Waiting Bench, Ward Curtain |
| **8** | Instrument Cart, Scanner, Ward Bed, Wheelchair |

### School

Average 7.3 · [picture](../assets/previews/sheets/School.jpg). Clear and friendly

| Mark | Models |
| ---: | --- |
| **6** | Coat Hooks, Hall Poster, School Clock |
| **7.5** | Ball Cart, Book Shelf, Canteen Counter, Canteen Table, Chalk Board, Fire Alarm, Globe, Lab Table, Paper Stars, Pupil Desk, School Bell, School Chair, School Locker, Teacher Desk |
| **8** | School Lockers, Skeleton, Trophy Case |

### Prison

Average 7.4 · [picture](../assets/previews/sheets/Prison.jpg). Clear, good small jokes

| Mark | Models |
| ---: | --- |
| **6** | Height Chart, Rules Board, Tally Marks |
| **7.5** | Barrier, Bunk Bed, Cell Lever, Guard Desk, Laundry Cart, Mess Counter, Mess Table, Prison Locker, Prison Lockers, Search Light, Siren Light, Stool Bolted, Visit Booth, Wall Camera, Warehouse Crates |
| **8** | Cell Toilet, Laundry Machine, Weight Bench |

### Station

Average 7.4 · [picture](../assets/previews/sheets/Station.jpg). The best set of the older places, one style

| Mark | Models |
| ---: | --- |
| **6** | Station Screen, Station Sign, Station Vent |
| **7.5** | Cargo Crate, Cryo Pod, Galley Unit, Pipe Bank, Plant Rack, Sleep Pod, Station Kit, Station Port, Station Stool |
| **8** | Holo Table, Lab Tank, Reactor, Station Console, Suit Locker |

### Mansion

Average 7.4 · [picture](../assets/previews/sheets/Mansion.jpg). Rich shapes and good colours, no wood grain

| Mark | Models |
| ---: | --- |
| **5.5** | Antlers |
| **6** | Long Table, Side Table |
| **7.5** | Bookcase, Candle Stand, Fern Stand, Folding Screen, Four Poster, Grandfather, Great Bookcase, Oval Mirror, Portrait, Secret Painting, Tapestry, Wall Candle, Wine Rack |
| **8** | Armchair, Armour, Coffer, Fireplace, Piano Grand, Velvet Sofa |

### Lobby

Average 7.5 · [picture](../assets/previews/sheets/Lobby.jpg). Big friendly office things in one style

| Mark | Models |
| ---: | --- |
| **5.5** | Succulent |
| **6** | Ceiling, Contract, Mat, Pen, Photo Frame |
| **7.5** | Barrier, Bench, Big Mug, Books A, Books B, Books C, Books Corner, Books Corner B, Books D, Books High, Books High B, Books Low, Books Low B, Boss Chair, Cafe Red, Cafe Teal, Cafe Yellow, Clip, Coaster, Console, Drawer, Drawer Ramp, Drone, Eraser, Fx Bell, Fx Gears, Fx Roll, Fx Sandwich, Fx Snowman, Fx Staple, Garden Bed, Keyboard, Lamp, Lamp Post, Monitor, Monitor Ramp, Mouse Pad, Mug Balcony, Mug Pool, Note 1, Note 2, Note 3, Note 4, Note Big, Note Big Low, Notice, Pad, Pc Deck, Pencil, Phone, Planter, Plaza Tree, Push Pin, Ruler Bridge, Shop Ramp, Sign Frame, Terminal, Trays, Window Wall |
| **8.5** | Bonsai, Capsule Clock, Capsule Globe, Capsule Lunchbox, Capsule Stapler, Capsule Tape, Desk, Greeter, Mug, Pencil Shop |
| **–** | Speaker, String Lights |

### Desert

Average 8.5

| Mark | Models |
| ---: | --- |
| **7.4** | Chunk Carved A, Chunk Carved B |
| **7.8** | Chunk Shard A, Chunk Shard B, Chunk Shard C, Chunk Cactus A, Chunk Cactus B |
| **7.9** | Dry Grass |
| **8** | Pebbles |
| **8.2** | Ruin Column Low, Tumbleweed, Wreck Pots, Wreck Stall, Wreck Tent, Wreck Cart, Wreck Drums |
| **8.4** | Ruin Stairs, Ruin Wall, Mesa Edge B, Desert Tent |
| **8.5** | Mesa Edge A, Cow Skull Post |
| **8.6** | Market Stall Blue, Wood Cart, Hoodoo, Desert Slab, Desert Rock, Dig Mound, Treasure Chest Open, Clay Pots |
| **8.7** | Jeep, Oil Drums |
| **8.8** | Sand Cooler, Market Stall Desert, Saguaro, Saguaro Small, Prickly Pear, Barrel Cactus, Dead Tree, Telegraph Pole, Ruin Column, Treasure Chest |
| **9** | Sand Office, Desert Well, Desert Sign, Luggage Pile, Rock Arch, Plane Front, Plane Wing, Dino Skull, Giant Ribs, Stone Head, Trading Post, Wind Pump |
| **9.1** | Desert Temple |
| **9.2** | Plane Tail |

### Beach

Average 8.7 · [picture](../assets/previews/sheets/Beach.jpg)

| Mark | Models |
| ---: | --- |
| **8.2** | Driftwood, Dune Grass |
| **8.3** | Seaweed Rock, Cool Box, Shell Heap, Sea Cliff A, Sea Cliff B |
| **8.4** | Palm Tall, Tide Pool, Fishing Gear, Tiki Flame |
| **8.5** | Palm Twin, Sand Bucket, Life Ring |
| **8.6** | Beach Office, Board Stand |
| **8.7** | Volleyball Net, Old Rowboat |
| **8.9** | Stilt Hut, Lounge Set, Stilt Hut B, Stilt Hut C, Stilt Hut D |
| **9** | Surf Shack, Lifeguard Station |
| **9.1** | Lighthouse, Tiki Bar, Giant Sandcastle, Pier Wheel |
| **9.2** | Ship Wreck |

## Screens

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **7** | Return Card | works, still in the old style | first look |
| **8** | Crew Up | clear and funny, in the old green frame. Drawn before the new screens. | first look |
| **8.7** | Storage | no handle on the drawer, and the cargo panel was not looked at on a phone | gate |
| **8.9** | Contract | the steel frame below the slip is missing, because it would cover the room | gate |
| **8.9** | Pay Slip | the lower half of the slip is a little empty | gate |
| **8.9** | Signals | a prompt can slide under the clock on a phone | gate |
| **8.9** | Vote | flatter than the picture, so that it fits a phone | gate |
| **8.9** | Wall | the paper has no texture | gate |
| **9** | Form | flat and wide instead of tall, so that it fits a phone, and without the mug doodle | gate |
| **9.1** | HUD | no worn paper edges and no price tag on empty bays, on purpose | gate |
| **9.1** | Loading | on a phone a long hint breaks into two lines; not tried on a real slow phone | gate |

## Effects

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **6** | Place Surfaces | walls and floors of the older places. Good patterns, flat, no depth when light falls along them. | first look |
| **6.5** | Office Surfaces | carpet and wallpaper of the back office, flat from close by | first look |
| **7** | Capsule Run | dust, stars, the crash and the landing. Clear and short, but made before the Story Method. | first look |
| **7** | Shop Surfaces | wet floor and metal walls carry the shop, the outer walls repeat | first look |
| **7.5** | Capsule Launch | flames and smoke, each capsule throws its own things | first look |
| **7.5** | Desk Life | the small life on the desk | first look |
| **7.5** | Pod Launch | the five launches from the desk | first look |
| **8** | Space Sky | planets and nebulae, strong in the window and in the film | first look |
| **8.4** | Desert Sky | the cloud wall stands still until the storm itself comes; far mesas have flat outlines | gate |
| **8.4** | Desert Storm | the sand snakes are thin beside the picture, not judged on a phone | gate |

## Film

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **7** | Opening film | good shots and now with music. The paper stacks in front are plain boxes, and Thac has not judged it with the music yet. | first look |

## Sounds

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **4** | Alien Chatter | sounds like a witch cackling 91%, not like an alien talking | computer |
| **4** | Car Bump | sounds like a whoosh 84%, not like a car bumping into something | computer |
| **4** | Gravity On | sounds like an electric zap 100%, not like a machine powering up; too quiet, 0.18 of 1 at its loudest; cut off at the end | computer |
| **4** | Monkey Chatter | sounds like a crocodile hissing 100%, not like a monkey chattering | computer |
| **4** | Office Shift | sounds like a flamethrower 100%, not like a heavy wall grinding over the floor; too quiet, 0.04 of 1 at its loudest | computer |
| **4** | Orb Hum | sounds like an electric zap 76%, not like a magic orb humming; too quiet, 0.14 of 1 at its loudest | computer |
| **4** | Penguin Honk | sounds like a witch cackling 99%, not like a penguin calling | computer |
| **4** | Problem Whistle | sounds like steam hissing 89%, not like a referee whistle | computer |
| **4** | Rabbit Squeak | sounds like a crocodile hissing 99%, not like a small animal squeaking; too quiet, 0.02 of 1 at its loudest | computer |
| **4** | Room | sounds like a piano 75%, not like a quiet office at night; too quiet, 0.02 of 1 at its loudest | computer |
| **4** | Saucer Beam | sounds like a sword 75%, not like a flying saucer beam | computer |
| **4** | Scorpion Nest | sounds like a snake hissing 100%, not like many insects skittering | computer |
| **4** | Shop Power Cut | sounds like a cannon 97%, not like the power of a building failing | computer |
| **4** | Skeleton Spot | sounds like a trombone 93%, not like a skeleton shrieking and rattling; sounds small | computer |

<details><summary>183 sounds that are good enough</summary>

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **8** | Dinosaur Roar 2 | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Monkey Scream | sounds like a crocodile hissing 86%, not like a monkey screaming | computer |
| **8** | Surprise Rumble | sounds like metal crashing 88%, not like a building rumbling and shaking | computer |
| **8** | Zombie Step | sounds like a drum hit 84%, not like a dragging footstep | computer |
| **8.4** | Clown Jingle | too quiet, 0.18 of 1 at its loudest | computer |
| **8.4** | Snake Hiss | too quiet, 0.19 of 1 at its loudest | computer |
| **8.5** | Bear Roar |  | computer |
| **8.5** | Bees Angry |  | computer |
| **8.5** | Call Bell |  | computer |
| **8.5** | Cat Caught |  | computer |
| **8.5** | Cat Meow | too quiet, 0.14 of 1 at its loudest | computer |
| **8.5** | Cat Purr |  | computer |
| **8.5** | Cat Yowl |  | computer |
| **8.5** | Chest Loot |  | computer |
| **8.5** | Chicken Caught |  | computer |
| **8.5** | Chicken Cluck |  | computer |
| **8.5** | Chicken Pant |  | computer |
| **8.5** | Chicken Squawk |  | computer |
| **8.5** | Chicken Startle |  | computer |
| **8.5** | Clock |  | computer |
| **8.5** | Clown Giggle |  | computer |
| **8.5** | Clown Honk |  | computer |
| **8.5** | Clown Pop |  | computer |
| **8.5** | Clown Step |  | computer |
| **8.5** | Coin Jingle |  | computer |
| **8.5** | Dinosaur Snap 2 |  | computer |
| **8.5** | Dog Bark |  | computer |
| **8.5** | Dog Whine |  | computer |
| **8.5** | Dragon Roar |  | computer |
| **8.5** | Duck Quack |  | computer |
| **8.5** | Film Arrive |  | computer |
| **8.5** | Film Drift |  | computer |
| **8.5** | Fire Light |  | computer |
| **8.5** | Flask Smash |  | computer |
| **8.5** | Frog Ribbit |  | computer |
| **8.5** | Gate Bonk |  | computer |
| **8.5** | Gate Slam |  | computer |
| **8.5** | Globe |  | computer |
| **8.5** | Ice Break |  | computer |
| **8.5** | Laser Alarm |  | computer |
| **8.5** | Lever Pull |  | computer |
| **8.5** | Locker Door |  | computer |
| **8.5** | Loot Thud |  | computer |
| **8.5** | Lunchbox |  | computer |
| **8.5** | Mummy Groan |  | computer |
| **8.5** | Mummy Wrap |  | computer |
| **8.5** | Ninja Hiya |  | computer |
| **8.5** | Ninja Star |  | computer |
| **8.5** | Offer Chime |  | computer |
| **8.5** | Office Hum |  | computer |
| **8.5** | Orb Pop |  | computer |
| **8.5** | Pad Step |  | computer |
| **8.5** | Phone Ring |  | computer |
| **8.5** | Pig Oink |  | computer |
| **8.5** | Pig Squeal |  | computer |
| **8.5** | Pirate Arr |  | computer |
| **8.5** | Problem Splash |  | computer |
| **8.5** | Problem Swap |  | computer |
| **8.5** | Problem Yawn |  | computer |
| **8.5** | Robot Alarm |  | computer |
| **8.5** | Robot Beep |  | computer |
| **8.5** | Robot Roll |  | computer |
| **8.5** | Room Hospital |  | computer |
| **8.5** | Room Museum |  | computer |
| **8.5** | Room Station |  | computer |
| **8.5** | Saucer Hum |  | computer |
| **8.5** | Shop Closing |  | computer |
| **8.5** | Slime Blorp | too quiet, 0.16 of 1 at its loudest | computer |
| **8.5** | Slime Splat |  | computer |
| **8.5** | Slime Squish |  | computer |
| **8.5** | Smash Cans |  | computer |
| **8.5** | Smash Shelf |  | computer |
| **8.5** | Smash Wood |  | computer |
| **8.5** | Snake Gulp |  | computer |
| **8.5** | Spider Step |  | computer |
| **8.5** | Stapler |  | computer |
| **8.5** | Surprise Beep |  | computer |
| **8.5** | Surprise Chime |  | computer |
| **8.5** | Tape |  | computer |
| **8.5** | Taxi Horn |  | computer |
| **8.5** | Thing Caught |  | computer |
| **8.5** | Thing Gasp |  | computer |
| **8.5** | Thing Mumble |  | computer |
| **8.5** | Thing Pant |  | computer |
| **8.5** | Thing Scream |  | computer |
| **8.5** | Tide Horn | too quiet, 0.12 of 1 at its loudest | computer |
| **8.5** | Vampire Hiss |  | computer |
| **8.5** | Witch Cackle |  | computer |
| **8.5** | Wizard Mumble |  | computer |
| **8.5** | Wolf Sniff |  | computer |
| **8.5** | Zombie Grab |  | computer |
| **8.5** | Zombie Groan |  | computer |
| **8.5** | Zombie Spot |  | computer |
| **8.6** | Skeleton Rattle |  | computer |
| **8.8** | Ghost Boo |  | computer |
| **8.8** | Room Castle |  | computer |
| **9** | Dinosaur Grunt |  | computer |
| **9** | Dinosaur Roar | Thac on 30 December: good, and better than DinosaurRoar2. No number was given | Thac |
| **9** | Ghost Moan |  | computer |
| **9** | Robot Zap |  | computer |
| **9** | Room Beach |  | computer |
| **9** | Room Forest |  | computer |
| **9** | Room Prison |  | computer |
| **9** | Room School |  | computer |
| **9.1** | Storm Siren |  | computer |
| **9.1** | Wolf Howl |  | computer |
| **9.2** | Cat Hiss |  | computer |
| **9.2** | Robot Scan |  | computer |
| **9.3** | Devil Laugh |  | computer |
| **9.3** | Dinosaur Breath |  | computer |
| **9.3** | Ghost Wail |  | computer |
| **9.3** | Spider Hiss |  | computer |
| **9.4** | Bats Swarm |  | computer |
| **9.4** | Bees Buzz |  | computer |
| **9.4** | Catapult Throw |  | computer |
| **9.4** | Dinosaur Scream 2 |  | computer |
| **9.4** | Dinosaur Step |  | computer |
| **9.4** | Film Land |  | computer |
| **9.4** | Film Seal |  | computer |
| **9.4** | Fuse Hiss |  | computer |
| **9.4** | Gorilla Roar |  | computer |
| **9.4** | Gravity Off |  | computer |
| **9.4** | Kaiju Beam |  | computer |
| **9.4** | Kaiju Bite |  | computer |
| **9.4** | Laser On |  | computer |
| **9.4** | Ninja Smoke |  | computer |
| **9.4** | Problem Gust |  | computer |
| **9.4** | Robot Charge |  | computer |
| **9.4** | Room Circus |  | computer |
| **9.4** | Room Desert |  | computer |
| **9.4** | Room Mansion |  | computer |
| **9.4** | Shark Rumble |  | computer |
| **9.4** | Smash Glass |  | computer |
| **9.4** | Snow Roll |  | computer |
| **9.4** | Spider Land |  | computer |
| **9.4** | Statue Scrape |  | computer |
| **9.4** | Storm Loop |  | computer |
| **9.4** | Tide Rush |  | computer |
| **9.4** | Wade Step |  | computer |
| **9.4** | Wizard Cast |  | computer |
| **9.5** | Bear Slam |  | computer |
| **9.5** | Blast |  | computer |
| **9.5** | Bone Throw |  | computer |
| **9.5** | Cannon Fire |  | computer |
| **9.5** | Cannon Fly |  | computer |
| **9.5** | Car Pass |  | computer |
| **9.5** | Cow Moo |  | computer |
| **9.5** | Devil Ring |  | computer |
| **9.5** | Dinosaur Crash |  | computer |
| **9.5** | Dinosaur Grunt 2 |  | computer |
| **9.5** | Dinosaur Munch |  | computer |
| **9.5** | Dinosaur Munch 2 |  | computer |
| **9.5** | Dinosaur Scream |  | computer |
| **9.5** | Dinosaur Snap |  | computer |
| **9.5** | Dinosaur Step 2 |  | computer |
| **9.5** | Dragon Fire |  | computer |
| **9.5** | Film Launch |  | computer |
| **9.5** | Film Tear |  | computer |
| **9.5** | Fire Loop |  | computer |
| **9.5** | Ice Freeze |  | computer |
| **9.5** | Kaiju Roar |  | computer |
| **9.5** | Kaiju Step |  | computer |
| **9.5** | Kaiju Tail |  | computer |
| **9.5** | Passage Whoosh |  | computer |
| **9.5** | Problem Flip |  | computer |
| **9.5** | Problem Lava |  | computer |
| **9.5** | Problem Meteor |  | computer |
| **9.5** | Room City |  | computer |
| **9.5** | Sand Dig |  | computer |
| **9.5** | Shark Burst |  | computer |
| **9.5** | Shark Spot |  | computer |
| **9.5** | Shark Swim |  | computer |
| **9.5** | Shop Heartbeat |  | computer |
| **9.5** | Smash Cactus |  | computer |
| **9.5** | Smash Pots |  | computer |
| **9.5** | Smash Wall |  | computer |
| **9.5** | Surprise Crash |  | computer |
| **9.5** | Surprise Jam |  | computer |
| **9.5** | Tide Loop |  | computer |
| **9.5** | Toilet Flush |  | computer |
| **9.5** | Waterfall |  | computer |
| **9.5** | Wolf Claws |  | computer |
| **9.5** | Yeti Roar |  | computer |

</details>

## Music

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **8** | Backrooms | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Beach | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Capsule | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Castle | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Chase | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Circus | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | City | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Desert | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Film Music | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Film 2 | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Forest | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Giant | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Hospital | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Lose | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Mansion | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Museum | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Prison | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Return | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | School | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Station | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Supermarket | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **8** | Win | Thac on 30 December: 'they're all good'. No number was given, so this is the lowest mark that passes | Thac |
| **–** | Film 1 | nobody has judged it yet | computer |
| **–** | Music | nobody has judged it yet | computer |
| **–** | Problem Music | nobody has judged it yet | computer |

## Concept art

Pictures from before the gate are not listed. Every new one is rated before anything is built after it.

| Mark | What | What is weak | Judged by |
| ---: | --- | --- | --- |
| **8.5** | [Party A Phone](../assets/previews/Concept_Party_A_Phone.jpg) | the small line under each key is too small for a phone, and the chosen key is hard to tell apart in grey | gate |
| **8.7** | [Party C Blanks](../assets/previews/Concept_Party_C_Blanks.jpg) | flat paper sits further away from the 3D lobby than the other two, and the small lines on the tabs are too small for a phone | gate |
| **8.8** | [Beach Models 1](../assets/previews/Concept_Beach_Models1.png) | the lifeguard station stands on stilts, a safe house needs its door at ground level | gate |
| **8.8** | [Desert Broken A](../assets/previews/Concept_DesertBroken_A.png) | the wrecks stand too upright for something people walk over | gate |
| **8.8** | [Desert Storm A](../assets/previews/Concept_DesertStorm_A.png) | the curl of the gust is one big shape that particles can only hint at | gate |
| **8.8** | [Desert A](../assets/previews/Concept_Desert_A.png) | The parts of the plane lie so close together that the way between them is hard to see | gate |
| **8.8** | [Party B Seats](../assets/previews/Concept_Party_B_Seats.jpg) | the door has to be drawn three times, and the cabin once for every kind of capsule | gate |
| **8.8** | [Prompt Slots A](../assets/previews/Concept_Prompt_Slots_A.jpg) | The price tags are blank and the empty bay has a tag too. In the game the tags carry the price and an empty bay has none. | gate |
| **8.8** | [Pyramid A](../assets/previews/Concept_Pyramid_A.png) | Inside and outside share one picture, so the size of the inside has to be guessed | gate |
| **9** | [Beach A](../assets/previews/Concept_Beach_A.png) | the lifeguard door sits above stairs, houses in the game need a door at ground level | gate |
| **9** | [Desert Models 1](../assets/previews/Concept_Desert_Models1.png) | The plane shows its nose and its opening at once, which a straight plane cannot | gate |
| **9** | [Desert Models 2](../assets/previews/Concept_Desert_Models2.png) | The ruin wall is only seen beside the stairs | gate |
| **9** | [Desert Models 3](../assets/previews/Concept_Desert_Models3.png) | Only one cliff, although two are needed | gate |
| **9** | [Forest A](../assets/previews/Concept_Forest_A.png) | tiny garbled sign on the front of the bus, leave it blank in the model | gate |
| **9** | [Forest Models 1](../assets/previews/Concept_Forest_Models1.png) | the leaf crowns have far more leaves than our triangle limit allows, build them as clumps | gate |
| **9** | [Forest Models 2](../assets/previews/Concept_Forest_Models2.png) | the oak looks nearly like the giant hollow tree, build it slimmer and without the hollow | gate |
| **9** | [HUD A](../assets/previews/Concept_HUD_A.jpg) | the three round buttons stand higher than a thumb rests, so the game puts them around the jump button; empty fourth bay still has a price tag | gate |
| **9.2** | [Loading Lobby](../assets/previews/Concept_Loading_Lobby.jpg) | the lunchbox looks smaller than the crew needs | gate |
| **9.2** | [Panels A](../assets/previews/Concept_Panels_A.jpg) | domes and curled paper need many frames in the game, so they are built flatter; the tall sheet has to be split into three separate screens | gate |
| **9.2** | [Paper A](../assets/previews/Concept_Paper_A.jpg) | tall sheet, so on a phone it has to become wide; TODAYS without an apostrophe, the game writes TODAY'S | gate |
| **9.3** | [Beach Models 2](../assets/previews/Concept_Beach_Models2.png) |  | gate |
| **9.3** | [Loading Shop](../assets/previews/Concept_Loading_Shop.jpg) |  | gate |
| **9.4** | [Loading Desert](../assets/previews/Concept_Loading_Desert.jpg) |  | gate |
