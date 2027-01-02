# Items, rarities and mutations

Numbers live in src/common/shared/Items.luau and Mutations.luau. This page explains them and lists what each model shows.

## Models to build

Every kind has a finished model that passed the quality gate since 1 January 2027: 30 general and special ones and 138 local ones. The scripts are in scripts/blender/items, one file for each group, and `make.py` builds them. The last 38 (Arctic, Candyland, Hotel, Volcano, Moon, Underwater, MoonCrystal and WarmEgg) stay on the list in src/run/shared/Unfinished.luau until their pack is uploaded, because the gate takes a kind off it only when its name is in assets/published.json. Kinds of Hotel, Moon and Cavern have no row below. Their pictures are assets/previews/Concept_Items_Hotel.png, Concept_Items_Moon.png and the sheet named in scripts/blender/items/sheets.json.

- **Where it goes:** `ReplicatedStorage.LootPieces`, one piece named exactly like the id, built and staged like Mug and Pineapple (assets/.local/CapsuleRun/Loot, scripts/blender/capsule/loot.py and stage.py). Nothing goes into DepthPieces any more for these.
- **Size:** the box around the finished piece in studs, X × Y × Z, as it stands. X is left to right seen from the front, Y is up, −Z is the front. A little more or less is fine, the game reads the real size. The bottom has to be flat enough to stand.
- **Parts:** one surface called Body with its own colours (palette or baked sheet). Parts that shine are a second surface, such as `Glow_mint`. It is welded in place by its centre. No scripts, no lights.
- **Triangles:** at most 3,000. Aim for 600 to 2,000, up to ten lie in one view.
- **Outline:** it has to be recognised in a 60 pixel picture and in one colour, because a golden or shadow version loses every texture. Put what matters into the shape.
- **Text:** none that has to be read. All ages.
- **Order:** the general items first, because they appear in every contract. Then the places players choose most: Supermarket, Backrooms, School, Hospital, Castle, Museum. Common to Rare before the rest.
- In the published game a kind without a model never appears, another one takes its place. In Studio it shows as a plain block.

### General items

| Id | Name | Rarity | Size X × Y × Z | What it looks like |
| --- | --- | --- | --- | --- |
| Coupons | Expired coupons | Common | 1.3 × 0.4 × 0.9 | Thick fanned stack of yellow coupons held by a red rubber band, the top one with a big torn corner and a faded percent sign. |
| Stapler | Loyal stapler | Common | 0.5 × 0.7 × 1.5 | Chunky red desk stapler, jaw a little open, steel spring visible, a small worn name plate on its back. |
| Plant | Thirsty desk plant | Uncommon | 1.1 × 1.6 × 1.1 | Drooping plant with five big limp leaves in a chipped terracotta pot, dry cracked soil, a tiny unread watering note on a stick. |
| WetSign | Wet floor sign | Uncommon | 1.1 × 1.7 × 0.9 | Folding yellow A-frame floor sign, slipping stick figure in black relief on both faces, scuffed lower edge. |
| Poster | Framed motivation | Rare | 1.7 × 1.3 × 0.25 | Black picture frame, inside a mountain at sunset with one tiny climber sitting down, blank caption bar, cracked lower corner. |
| LavaLamp | Meeting survivor lamp | Rare | 0.8 × 1.7 × 0.8 | Lava lamp: brushed steel cone foot and cap, bulging glass with three pink blobs inside (the blobs as a Glow_pink part). |
| ReplyAll | Reply-all button | Rare | 1.4 × 0.9 × 1.4 | Fist-sized red dome button on a square steel box with hazard stripes and a flipped-open clear cover. |
| Cake | Emergency cake | Rare | 1.4 × 1.5 × 1.4 | Pink birthday cake slice with one candle inside a red wall box with a glass front and a small hammer on a chain. |
| Suggestions | Unread suggestion box | Epic | 1.4 × 1.6 × 1.1 | Blue steel ballot box on four rubber feet, slot overflowing with folded notes, padlock grown over with a cobweb. |
| Coffee | Bottomless coffee pot | Legendary | 1.5 × 1.6 × 1.2 | Round glass coffee pot with a black handle and polished gold collar, coffee inside swirling down into a dark spiral with no bottom. |
| Parachute | Golden parachute | Legendary | 1.6 × 1.7 × 1 | Parachute backpack in quilted gold satin, brown leather straps, brass buckles, a red pull handle and a corner of golden silk sticking out. |
| Parking | The boss's parking spot | Legendary | 2.6 × 1.2 × 2 | Slab of asphalt torn out of the ground, thick and crumbly at the edges, a painted white bay corner and star, with a short bent RESERVED post. |
| Printer | A printer that works | Mythic | 2.2 × 1.7 × 1.9 | Spotless ivory office printer with brass trim, a green tick on its small screen (Glow_mint part), one perfect sheet in the tray, a velvet cushion under it. |
| Weekend | Weekend in a jar | Mythic | 1.3 × 1.6 × 1.3 | Big preserving jar with a wire clip lid, inside a tiny island with a palm, a deck chair and a parasol on turquoise water, a sun as a Glow_warm part. |

### Local items, one of each rarity per place

| Id | Name | Rarity | Size X × Y × Z | What it looks like |
| --- | --- | --- | --- | --- |
| SupermarketRoll | Runaway melon | Common | 1.3 × 1.2 × 1.5 | Striped watermelon with a skid mark on its belly and a crooked price sticker. |
| SupermarketLoud | Manager bell | Uncommon | 1.2 × 0.9 × 1.2 | Polished counter bell on a dark wooden foot, dented dome, a big black push button. |
| SupermarketGlow | Exit alphabet soup | Rare | 1 × 1.3 × 1 | Open soup tin with a peeled lid, letter noodles floating on top as a Glow_mint part, a running-man label. |
| SupermarketHeavy | Tinned ham pallet | Epic | 2.5 × 1.9 × 2 | Small wooden pallet with twelve pull-ring ham tins, half of them hugged by torn plastic film. |
| SupermarketFragile | Last free sample | Legendary | 1.1 × 1.4 × 1.1 | Museum-like glass dome over a silver tray with one cheese cube on a cocktail stick with a tiny flag. |
| SupermarketTreasure | Golden cart token | Mythic | 1.4 × 1.4 × 0.5 | Coin as big as a plate, gold, a shopping cart in relief, ridged rim, short snapped chain in its eye. |
| BackroomsFragile | Wet ceiling tile | Common | 1.6 × 0.3 × 1.6 | Square mineral-fibre ceiling tile, bowed, brown water ring, one corner crumbled away. |
| BackroomsLoud | Buzzing ballast | Uncommon | 1.7 × 0.6 × 0.6 | Fluorescent tube ballast: a dented steel case with four coloured wires and half a flickering tube end. |
| BackroomsGlow | Exit arrow | Rare | 1.7 × 0.9 × 0.4 | Ceiling exit sign torn off its bracket, arrow bent into a loop so it points at itself, face as a Glow_mint part. |
| BackroomsHeavy | Archive copier | Epic | 2.5 × 1.9 × 2 | Yellowed 1980s photocopier with an open lid, drawers sticking out, a paper jam like an accordion. |
| BackroomsRoll | Infinite tape roll | Legendary | 1.4 × 1.4 × 0.7 | Roll of parcel tape whose strip leaves the roll, makes a figure of eight and goes back into it. |
| BackroomsTreasure | The missing floor | Mythic | 1.5 × 1.5 × 0.5 | Lift button panel in worn brass, floors 1 to 12 with a hole where 7 was and one glowing unnumbered button (Glow_warm). |
| SchoolGlow | Glow chalk | Common | 1.3 × 0.6 × 0.9 | Open box of six fat chalk sticks, two lying loose on top as a Glow_cyan part, dust on the box. |
| SchoolLoud | Recess horn | Uncommon | 0.8 × 1.3 × 1 | Hand-held air horn: red canister with a wide white trumpet and a whistle taped to its side. |
| SchoolRoll | Detention globe | Rare | 1.4 × 1.6 × 1.4 | School globe on a tilted brass stand, every country crossed out but one, thick book chained to the foot. |
| SchoolHeavy | Teacher desk | Epic | 2.5 × 1.9 × 2 | Small oak desk with an apple, a stack of marked papers and a drawer full of confiscated toys. |
| SchoolFragile | Perfect attendance egg | Legendary | 1 × 1.5 × 1 | Ornate jewelled egg in cream and blue enamel on a gold foot, a row of tiny ticks around its middle. |
| SchoolTreasure | Answer key | Mythic | 0.7 × 1.7 × 0.4 | Oversized old brass key, its bit is a row of A B C D boxes with one filled in, red ribbon through the ring. |
| HospitalFragile | Glass thermometer | Common | 0.5 × 1.7 × 0.5 | Oversized glass thermometer with a round red bulb, the scale ends in a sad and a happy face. |
| HospitalLoud | Call pager | Uncommon | 1.2 × 0.8 × 0.6 | Chunky black pager with a belt clip, small green screen (Glow_mint), one large red button. |
| HospitalGlow | Night stethoscope | Rare | 1.4 × 1.2 × 0.5 | Coiled teal stethoscope, tubes and disc rim as a Glow_cyan part, steel ear pieces. |
| HospitalHeavy | Portable X-ray | Epic | 2.5 × 1.9 × 2 | White wheeled X-ray unit with a jointed arm and a screen showing a sandwich in a tummy (Glow_blue). |
| HospitalRoll | Spare kneecap | Legendary | 1.2 × 1 × 1.2 | Polished ivory plastic joint in an open velvet watch case, hinge, tiny screws and a price tag. |
| HospitalTreasure | Head surgeon badge | Mythic | 1.1 × 1.5 × 0.4 | Heavy gold name badge with a clip, a portrait relief of a head with a head mirror, mint enamel cross-shaped plaster. |
| PrisonRoll | Exercise ball | Common | 1.4 × 1.4 × 1.4 | Black iron-look rubber ball with a chain stub, a smiling face drawn in chalk, a pump valve. |
| PrisonGlow | Night watch torch | Uncommon | 0.6 × 0.6 × 1.7 | Long black guard torch with ribbed grip, dented head, lens as a Glow_warm part. |
| PrisonFragile | Ceramic file | Rare | 0.5 × 0.5 × 1.7 | White porcelain nail file with blue painted flowers, baked into the end of a bread roll. |
| PrisonHeavy | Laundry trolley | Epic | 2.5 × 1.9 × 2 | Canvas laundry cart on four small wheels, piled with striped shirts, two feet of a stuffed dummy sticking out. |
| PrisonLoud | Chain of command | Legendary | 1.7 × 1.1 × 0.8 | Seven thick chain links from rusty iron up to polished gold, a tiny peaked cap on the last one. |
| PrisonTreasure | Master key ring | Mythic | 1.6 × 1.6 × 0.5 | Hand-wide steel ring with nine golden keys, each with another silly head, one shaped like a spoon. |
| MansionRoll | Croquet ball | Common | 1.2 × 1.2 × 1.2 | Glossy red wooden ball with a white stripe, grass stains and a tooth mark from a dog. |
| MansionLoud | Dinner gong | Uncommon | 1.6 × 1.7 × 0.6 | Bronze gong in a small dark carved frame, padded mallet hanging on a cord. |
| MansionGlow | Séance candle | Rare | 0.9 × 1.5 × 0.9 | Dripping lilac candle on a silver saucer, flame as a Glow_violet part, a doorbell screwed to the saucer. |
| MansionHeavy | Marble bust | Epic | 2.2 × 2.2 × 1.8 | White marble bust of a proud gentleman with a real monocle, chipped ear, plinth with an empty name plate. |
| MansionFragile | Porcelain moustache | Legendary | 1.7 × 0.7 × 0.6 | Large curled moustache in white porcelain with blue brush marks, on a small brass stand. |
| MansionTreasure | Family portrait | Mythic | 1.5 × 1.7 × 0.3 | Heavy gilded oval frame, painted family of four who all look to the same side, one space cut out. |
| StationGlow | Plasma biscuit | Common | 1.2 × 0.5 × 1.2 | Round sandwich biscuit with a bite missing, the filling a Glow_cyan ring, in half a silver wrapper. |
| StationLoud | Launch buzzer | Uncommon | 1.3 × 1 × 1.3 | Hexagonal buzzer with a red glass dome in a wire cage, yellow and black rim, cut cable. |
| StationRoll | Orbit gyroscope | Rare | 1.4 × 1.4 × 1.4 | Three nested steel rings around a small blue planet, each ring at another angle. |
| StationHeavy | Spare airlock | Epic | 2.5 × 1.9 × 1 | Round hatch with a hand wheel in a thick frame, a doormat still hanging on the lower edge. |
| StationFragile | Moon rock vial | Legendary | 0.8 × 1.6 × 0.8 | Glass tube with steel caps and a grey crumb floating in the middle, a warning tag bigger than the rock. |
| StationTreasure | Black box | Mythic | 1.6 × 1.1 × 1.1 | Flight recorder that is really bright orange, two reflective bands, scorched corner, a small speaker grille. |
| ForestRoll | Roundest pine cone | Common | 1.2 × 1.2 × 1.2 | Perfectly round pine cone with tidy overlapping scales and a small blue prize ribbon. |
| ForestLoud | Hollow woodpecker | Uncommon | 1 × 1.7 × 1 | Wooden woodpecker knocker on a slice of bark, red crest, string to pull, worn dent where it knocks. |
| ForestGlow | Firefly flask | Rare | 1 × 1.6 × 1 | Corked glass flask with moss at the bottom and five fireflies as Glow_yellow dots, twine around the neck. |
| ForestHeavy | Picnic stump | Epic | 2.4 × 1.9 × 2.4 | Tree stump with a red checked cloth, two plates and a jam jar nailed down, one small ant carrying a sandwich. |
| ForestFragile | Glass morel | Legendary | 1 × 1.5 × 1 | Morel mushroom blown from amber glass, honeycomb cap, clear stem, on a disc of moss. |
| ForestTreasure | Oldest acorn | Mythic | 1.2 × 1.5 × 1.2 | Fist-sized acorn in dark polished wood, gold-plated cap, a long white beard of lichen. |
| CityRoll | Loose hubcap | Common | 1.6 × 1.6 × 0.4 | Chrome hubcap with seven spokes, one bent, tyre dirt on the rim. |
| CityFragile | Taxi mirror | Uncommon | 1.5 × 0.8 × 0.5 | Yellow taxi wing mirror with its broken arm, glass with one crack, a tiny air freshener on a string. |
| CityLoud | Rush hour horn | Rare | 1.1 × 0.9 × 1.6 | Old brass car horn with a black rubber bulb, tied in a knot in the middle. |
| CityHeavy | Parking meter | Epic | 1.4 × 2.4 × 1.4 | Two-headed parking meter with a lump of pavement on its foot, red flag up, coins stuck in the slot. |
| CityGlow | Neon noodle | Legendary | 1.5 × 1.5 × 0.7 | Noodle bowl shop sign: steel back plate, bowl and chopsticks and wavy noodles bent from Glow_pink tube. |
| CityTreasure | Key to the city | Mythic | 0.7 × 1.8 × 0.5 | Ceremonial golden key, its head a small skyline, its bit a row of doors, blue sash tied around it. |
| BeachRoll | Stray coconut | Common | 1.2 × 1.2 × 1.2 | Hairy brown coconut wearing half a pair of sunglasses, a bendy straw in its top. |
| BeachLoud | Lifeguard whistle | Uncommon | 1.4 × 0.9 × 0.6 | Hand-sized orange pea whistle on a red and white cord, sand stuck in its mouth. |
| BeachGlow | Luminous shell | Rare | 1.4 × 1.2 × 1.1 | Spiral conch, pearl outside, the opening a Glow_cyan part, three barnacles. |
| BeachHeavy | Concrete flip-flop | Epic | 1.8 × 0.9 × 2.5 | Giant flip-flop cast in rough concrete, steel strap, footprint worn into it, a crab hole. |
| BeachFragile | Glass sandcastle | Legendary | 1.5 × 1.6 × 1.5 | Four-tower sandcastle in pale blue glass with sand caught inside, paper flag on a toothpick. |
| BeachTreasure | Pirate pension | Mythic | 1.6 × 1.3 × 1.1 | Small barrel-topped chest stuffed with neat bank folders and gold coins, reading glasses on top. |
| MuseumFragile | Replica vase | Common | 1 × 1.5 × 1 | Black-on-orange amphora with running figures, one of them holding a phone, a price sticker under one handle. |
| MuseumLoud | Audio tour brick | Uncommon | 0.9 × 1.6 × 0.6 | Thick blue audio guide handset like a brick phone, huge keys, headphones held together with tape. |
| MuseumRoll | Fossil marble | Rare | 1.2 × 1.2 × 1.2 | Polished stone ball with a curled ammonite inside, half set in rough rock. |
| MuseumHeavy | Stone tablet | Epic | 2 × 2.3 × 0.9 | Broken stone slab with neat rows of carved symbols, among them a shopping cart and a tick. |
| MuseumGlow | Pharaoh bulb | Legendary | 1 × 1.7 × 1 | Light bulb whose glass is a tiny pharaoh head with blue and gold stripes, filament as a Glow_warm part. |
| MuseumTreasure | Original forgery | Mythic | 1.6 × 1.4 × 0.3 | Gilded frame with a smudged copy of a smiling duck, two signatures and one of them crossed out. |
| CircusRoll | Clown wheel | Common | 1.4 × 1.6 × 0.6 | Unicycle wheel with coloured spokes, a squashed tyre and one long shoe still on the pedal. |
| CircusGlow | Glow baton | Uncommon | 0.5 × 1.7 × 0.5 | Juggling club in red and white stripes, a Glow_fire band around its belly, taped handle. |
| CircusHeavy | Tent ballast | Rare | 2.3 × 1.7 × 1.9 | Three sandbags in striped tent cloth roped together around an iron tent peg. |
| CircusLoud | Applause machine | Epic | 1.5 × 1.6 × 1.2 | Brass crank box with two white-gloved hands on springs and a painted sign with two lightbulbs. |
| CircusFragile | Crystal nose | Legendary | 1.1 × 1.1 × 1.1 | Clown nose cut like a ruby, elastic band in silver, on a small white cushion. |
| CircusTreasure | Last laugh | Mythic | 1.4 × 1.5 × 1.2 | Violet music box with a jester head on a spring, golden bells, its mouth mid-laugh. |
| ArcticRoll | Perfect snowball | Common | 1.3 × 1.3 × 1.3 | A flawless white snowball with a few ice crystals and one blue thumbprint. |
| ArcticLoud | Icebreaker bell | Uncommon | 1.2 × 1.5 × 1.2 | A ship's brass bell on a short oak yoke, frost on the rim, clapper on a red cord. |
| ArcticGlow | Bottled northern light | Rare | 0.9 × 1.7 × 0.9 | A stoppered glass bottle with a curling ribbon of green light (Glow_mint) and a parcel tag. |
| ArcticHeavy | Fish in an ice block | Epic | 2.4 × 1.8 × 1.8 | A clear block of blue ice with a surprised fat fish inside and a delivery label frozen on. |
| ArcticFragile | Unmelted snowflake | Legendary | 1.6 × 1.6 × 0.4 | One hand-sized six-armed crystal on a small black velvet stand, very thin arms. |
| CandylandRoll | Jawbreaker | Common | 1.3 × 1.3 × 1.3 | A round sweet in rings of red and white, one side a little licked. |
| CandylandLoud | Shaken lemonade | Uncommon | 0.9 × 1.8 × 0.9 | A yellow bottle with a swelling cork, full of bubbles, tied with red string. |
| CandylandGlow | Glowing gummy worm | Rare | 0.6 × 0.7 × 1.9 | A green gummy worm with a sleepy face that gives off its own light. |
| CandylandHeavy | Chocolate anvil | Epic | 2.4 × 1.7 × 1.3 | A blacksmith's anvil of dark chocolate with one bite out of the horn. |
| CandylandFragile | Spun sugar swan | Legendary | 1.0 × 1.7 × 1.5 | A swan of white spun sugar with very thin wings on a wafer foot. |
| CandylandTreasure | Rock candy crown | Mythic | 1.6 × 1.2 × 1.6 | A crown of violet and pink sugar crystals on a liquorice band. It fizzes when its carrier stands still. |
| ArcticTreasure | Undelivered present | Mythic | 1.5 × 1.5 × 1.5 | A red present with a gold bow and a snowed-on label that says RETURN TO SENDER. |
| VolcanoRoll | Hopping lava stone | Common | 1.2 x 1.2 x 1.2 | A glowing round stone that looks ready to hop. |
| VolcanoLoud | Quake bell | Uncommon | 1.3 x 1.5 x 1.3 | A squat bronze bell on a cracked stone foot. |
| VolcanoGlow | Ember in a jar | Rare | 1 x 1.6 x 1 | A jam jar with one orange ember and a lid with air holes. |
| VolcanoHeavy | Basalt block | Epic | 2.4 x 1.8 x 1.8 | A six-sided block of basalt with a delivery label. |
| VolcanoFragile | Obsidian mirror | Legendary | 1.5 x 1.7 x 0.4 | A polished black mirror in a thin brass ring. |
| VolcanoTreasure | Fire opal | Mythic | 1.3 x 1.2 x 1.3 | An opal with red and orange fire in it, on a small cushion. |
| UnderwaterRoll | Rolling sea urchin | Common | 1.2 x 1.1 x 1.2 | A round purple urchin with soft blunt spines. |
| UnderwaterLoud | Ship's horn | Uncommon | 1.6 x 1.2 x 1 | A brass horn with a rubber bulb and one barnacle. |
| UnderwaterGlow | Lamp fish jar | Rare | 1 x 1.6 x 1 | A jar with a small friendly glowing fish. |
| UnderwaterHeavy | Barnacled safe | Epic | 2.2 x 2.2 x 2 | A small iron safe crusted with shells. |
| UnderwaterFragile | Glass conch | Legendary | 1.5 x 1.2 x 1.1 | A clear blue shell of thin glass. |
| UnderwaterTreasure | Bubble crown | Mythic | 1.4 x 1.2 x 1.4 | A crown of pearls that would rather float. |
| WarmEgg | Warm stone egg | Mythic, nest only | 1.4 x 1.8 x 1.4 | A speckled stone egg that glows from inside. |
| CastleRoll | Cannonball | Common | 1.3 × 1.3 × 1.3 | Pitted iron ball with a paper postage stamp and a return address label. |
| CastleLoud | Royal trumpet | Uncommon | 0.8 × 1 × 1.7 | Brass herald trumpet with a small blue pennant, a crown in relief, a dent in the bell. |
| CastleFragile | Dragon teacup | Rare | 1.4 × 1.1 × 1.2 | Green china teacup, its handle a curled dragon that puts one claw into the tea, gold rim, saucer. |
| CastleHeavy | Drawbridge winch | Epic | 2.5 × 1.9 × 2 | Oak drum with iron bands and thick rope, spoked hand wheel, a bicycle bell bolted to it. |
| CastleGlow | Knight light | Legendary | 1.1 × 1.7 × 1 | Night light shaped like a tiny knight helmet with a plume and a wall plug, visor slit as a Glow_warm part. |
| CastleTreasure | Crown of overtime | Mythic | 1.5 × 1.3 × 1.5 | Gold crown whose points are clock hands, small clock faces instead of jewels, red velvet, a coffee ring. |
| DesertRoll | Polished tumbleweed | Common | 1.4 × 1.4 × 1.4 | Ball of woven twigs, varnished and shiny, a brass name plate wired to it. |
| DesertLoud | Rattling canteen | Uncommon | 1.3 × 1.5 × 0.7 | Round field bottle in green felt with a chained cap, a dent from the one stone inside it, a leather strap. |
| DesertFragile | Bottled mirage | Rare | 0.9 × 1.6 × 0.9 | Corked glass bottle with a tiny oasis of palms and blue water that fades at its edges. |
| DesertHeavy | Stone camel | Epic | 2.5 × 2.2 × 1.4 | Sitting camel in worn sandstone, one hump much larger, bored face, suitcase strapped on. |
| DesertGlow | Sun shard | Legendary | 1 × 1.7 × 0.8 | Jagged splinter of amber crystal as a Glow_warm part, set in a cracked ring of black glass. |
| DesertTreasure | Rain receipt | Mythic | 1.1 × 1.6 × 0.6 | Long curling shop receipt in gold foil with one raindrop in glass hanging from its end. |
| FarmFragile | Unlaid egg | Common | 1 × 1.3 × 1 | Large speckled egg sitting in a nest of forms with a rubber stamp beside it. |
| FarmLoud | Dinner triangle | Uncommon | 1.5 × 1.5 × 0.4 | Bent steel dinner triangle on a rope with its beater, one corner bitten by a goat. |
| FarmRoll | Prize pumpkin | Rare | 1.6 × 1.4 × 1.6 | Fat ribbed orange pumpkin with a twisted stem and a red rosette. |
| FarmHeavy | Champion hay bale | Epic | 2.5 × 1.7 × 1.8 | Tight rectangular hay bale with two strings, a wrestling champion belt around it. |
| FarmGlow | Midnight turnip | Legendary | 1.2 × 1.5 × 1.2 | Violet turnip with a face-like crease, its leaves and root tip as a Glow_violet part, in a clay pot. |
| FarmTreasure | Blue ribbon butter | Mythic | 1.5 × 1.2 × 1.1 | Cow sculpted from butter on a silver dish, one knife slice missing, a blue first-prize ribbon. |
| GraveyardRoll | Marble eyeball | Common | 1.1 × 1.1 × 1.1 | Big glass marble with a cartoon green iris, looking a little surprised, a chip on one side. |
| GraveyardLoud | Ghost chimes | Uncommon | 1.1 × 1.7 × 1.1 | Wind chime of six little tin ghosts under a round lid, each with another open mouth. |
| GraveyardGlow | Will-o-wisp jar | Rare | 1 × 1.5 × 1 | Mossy jam jar with a curl of light inside as a Glow_mint part, breathing holes in the lid. |
| GraveyardHeavy | Stone angel | Epic | 2.2 × 2.3 × 1.5 | Kneeling stone angel with mossy wings, checking a wristwatch. |
| GraveyardFragile | China skull | Legendary | 1.2 × 1.2 × 1.4 | Friendly round cartoon skull in white china with blue flowers, a cork in its top like a biscuit jar. |
| GraveyardTreasure | Final payslip | Mythic | 1.4 × 1.6 × 0.4 | Payslip carved into a small gold-edged gravestone, ivy on one side, the sum rubbed off. |

## Rarities

The colour of the name and the number of diamonds beside it say the same thing. On paper the colour is darkened until it can be read.

| Rarity | Diamonds | Colour | Weight, general | Weight, local | Value on depth 1 |
| --- | --- | --- | --- | --- | --- |
| Common | 1 | C9CDD2 | 50 | 42 | 5 to 14 |
| Uncommon | 2 | 8BD65C | 29 | 27 | 15 to 30 |
| Rare | 3 | 5CB4FF | 14 | 17 | 31 to 55 |
| Epic | 4 | C795FF | 5 | 9 | 56 to 110 |
| Legendary | 5 | FFA04A | 1.6 | 4 | 111 to 199 |
| Mythic | 6 | FF7DBB | 0.4 | 1 | 200 to 400 |

Items of one rarity share its weight, so a new item never makes a rarity more common.

## What lies on the floor

Everything that puts loot down calls `StorageService.Spawn(kind, value, at)` with a general item. Spawn then decides, for general items only:

1. 18% of all finds belong to the place instead (`Items.Finds.share`), and the third find of every contract always does.
2. Every depth after the first adds 3% that a find is one rarity better, up to 30%.
3. A kind without a model, or one that needs both arms where there is only room for one hand, gives way to the next lower one.
4. Mutations are rolled. One that would stick in a wall loses what makes it larger.

An average find is worth about 23 before local items and mutations and about 36 with them. Parcel, CatIdol, Egg and Cash never change.

## Mutations

Each one has its own roll, so two meet as often as their chances multiplied: Tiny (3%) and Golden (1.2%) in 0.036% of all finds. 22.6% of finds have at least one.

| Id | Name | Rarity | Chance | Value | Look | More likely with |
| --- | --- | --- | --- | --- | --- | --- |
| Tiny | Tiny | Common | 3% | × 1.5 | size × 0.6 |  |
| Big | Big | Common | 4% | × 1.5 | size × 1.3 |  |
| Huge | Huge | Rare | 0.8% | × 3 | size × 1.65 |  |
| Colossal | Colossal | Legendary | 0.1% | × 10 | size × 2.2 |  |
| Wet | Wet | Common | 2.5% | × 0.75 | effect or extra | Water |
| Rusty | Rusty | Common | 2.5% | × 0.5 | surface |  |
| Golden | Golden | Uncommon | 1.2% | × 3 | surface |  |
| Paper | Paper | Uncommon | 1.2% | × 2 | surface |  |
| Bubbly | Bubbly | Uncommon | 1.2% | × 2 | effect or extra |  |
| Frozen | Frozen | Uncommon | 1% | × 2.5 | surface | Cold |
| Overdue | Overdue | Uncommon | 1.2% | × 0.5 | effect or extra |  |
| Cuddly | Cuddly | Uncommon | 1% | × 2 | surface |  |
| Chrome | Chrome | Rare | 0.6% | × 4 | surface |  |
| Chocolate | Chocolate | Rare | 0.6% | × 3.5 | surface |  |
| Slimy | Slimy | Rare | 0.6% | × 3 | surface | Slime |
| Toasted | Toasted | Rare | 0.6% | × 3 | effect or extra | Fire |
| Neon | Neon | Rare | 0.5% | × 4 | surface |  |
| Weightless | Weightless | Rare | 0.5% | × 4 | effect or extra | Space |
| Marble | Marble | Rare | 0.5% | × 3.5 | surface |  |
| Electric | Electric | Epic | 0.25% | × 6 | effect or extra | Power |
| Glass | Glass | Epic | 0.25% | × 6 | surface |  |
| Ghostly | Ghostly | Epic | 0.25% | × 6 | surface | Spooky |
| Radioactive | Radioactive | Epic | 0.2% | × 7 | surface |  |
| Confetti | Confetti | Epic | 0.2% | × 6 | effect or extra | Party |
| Shadow | Shadow | Epic | 0.2% | × 7 | surface | Dark |
| Employee | Employee of the Month | Legendary | 0.1% | × 10 | effect or extra |  |
| Lava | Lava | Legendary | 0.08% | × 12 | surface | Fire |
| Disco | Disco | Legendary | 0.08% | × 10 | surface | Party |
| Diamond | Diamond | Legendary | 0.1% | × 15 | surface |  |
| Galaxy | Galaxy | Mythic | 0.03% | × 20 | surface | Space |
| Rainbow | Rainbow | Mythic | 0.02% | × 25 | surface |  |
| Boss | Boss's Own | Mythic | 0.015% | × 40 | effect or extra |  |

- **Value:** all factors multiply each other in full, so × 10 and × 20 on one item are × 200. Wet, Rusty and Overdue are bad ones and make it cheaper. Rare ones are never bad. The limit is × 1,000,000. The value in a save contains them already.
- **Size:** sizes are independent like everything else, so a tiny huge mug exists. Together they stay between × 0.55 and × 2.4, and nothing grows beyond 4.2 studs.
- **Look:** only the rarest surface shows. Sizes and effects add up, at most three effects on one item.
- **Depth:** every chance grows by 5% of itself for each depth, up to half as much again.
- **Cause:** something in the contract makes a mutation five times as likely, never above 35%.

| Cause | Places, targets, monsters and problems |
| --- | --- |
| Water | Beach, Flood, Shark, Slippery |
| Cold | Yeti, Freeze, Penguin, IceCream |
| Fire | Dragon, Lava, Meteors, Devil |
| Slime | Slime, Snake |
| Spooky | Ghost, Graveyard, Mansion, Witch |
| Space | Station, LowGravity, Alien |
| Power | Robot, City, Phone |
| Party | Circus, Clown, Cake |
| Dark | Blackout, Vampire, Ninja, Backrooms |

Something Legendary or Mythic, or with a mutation from Epic up, is told to the whole crew once and sparkles.

## Where it lives

| File | What |
| --- | --- |
| src/common/shared/Items.luau, Mutations.luau | All tables and rules, without any Roblox parts |
| src/run/shared/LootArt.luau | Form and size |
| src/common/client/MutationLook.luau | `paint` for surfaces, also in pictures. `dress` for effects, light and movement. |
| src/run/client/Controllers/LootController.luau | The world: painted within 150 studs, effects on the nearest 8 within 50 studs, 5 on a phone, light on 3 |
| HandsController, Hardware.bay, StallController | The same look in your own hand, in the slots and at the buyer. Pictures show the surface and coloured dots, no effects. |

Graphics, Calm and No flashes in the settings change the effects at once. A save holds `{ k = kind, v = value, m = mutations }`. Without `m` it is an item without mutations, and unknown names are dropped.

## Adding something

- **An item:** one row in `Items.General` with a value inside its rarity. Add its model to the list above. It also needs a row in LootLife.luau, which says what it does, see [LOOT.md](LOOT.md).
- **A place:** six rows in `Items.Places`, one per rarity, each with another trait: Fragile, Loud, Heavy, Roll, Glow and Treasure. The id is the place and the trait. tests/items.luau fails until all six are there. Its Treasure also needs a catch in Treasures.luau. All but the mythic one need a row in LootLife.luau, best one that only makes sense in this place. What stays plain goes into `LootLife.Plain` with its reason.
- **A mutation:** one row in `Mutations.List`. A surface goes into `SKINS`, an effect into `FX` in MutationLook.luau. If it should be more likely somewhere, give it a tag from `Causes`.

Then run `sh scripts/luau/test.sh items treasures loot-life ages`.

## Looking at it in Studio

Attributes on Workspace, set before the contract loads. They do nothing in the published game.

| Attribute | Example | Result |
| --- | --- | --- |
| DevItem | BeachTreasure | Every general find is this |
| DevMutations | Golden,Huge | Every find has these |
| DevMutations | All | One mutation after the other |
