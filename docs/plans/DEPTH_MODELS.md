# Contract props

**State on 1 January 2027:** everything here is modelled and has passed the gate. It has been looked at in Blender, and most of it in Studio.

| Part of the list | Source | Goes into |
| --- | --- | --- |
| Fixtures, job objects, trophies and five of the hand tools, 70 models | scripts/blender/depth, rated in assets/quality/Depth.json | `DepthPieces`, pack Depth |
| ToolCamera and all local salvage | scripts/blender/items, made earlier | `LootPieces`, packs Tools and Items |

Build and bake with `python scripts/blender/depth/go.py`, then run `python scripts/blender/depth/stage.py` and the line it prints in Studio, in Edit. The concept sheets are assets/previews/Concept_Depth_Models1.png to 5.

What the code has to know:

- A model in one part is a MeshPart. One with glass, ice or lamps is a Model with parts called Body, Glass, Ice or Glow_colour.
- TargetCrate has three lamps: Glow_red with a cross, Glow_yellow with a bar and Glow_mint with a check mark. Red is lit at first. The signs stay visible without light.
- `Pieces.light` lights one of these lamps and darkens the others.
- Shutter is 12 wide. `Pieces.make` stretches it to its doorway and turns it, and makes Vending smaller, see `Pieces.Built`. Everything else is asked for in exactly its own size, which tests/depth.luau checks against table.py.
- The model ToolNet of this pack is the paper jam, which the game calls `ToolJam`, because `ToolNet` is the butterfly net in `LootPieces`. Nothing has to be staged again for that.

Each one is a Model or BasePart under `ReplicatedStorage.DepthPieces`, exactly named below. Every pivot is the bounding-box centre. Dimensions are X × Y × Z in studs. The runtime supplies the root, welds, prompts and collision. Author a rigid assembly without scripts or constraints. The shutter is the only blocking root. All colours need a readable silhouette or symbol as well.

## Fixtures and job objects

| Template | Size | Visual cue |
| --- | --- | --- |
| ToolCabinet | 3 × 5 × 2 | Yellow steel cabinet with a recessed grab handle |
| Vending | 3 × 5 × 2 | Glazed spiral dispenser with a payroll reader |
| Briefing | 5 × 3 × 0.3 | Charcoal clipboard with a clear +Z screen face. **Not used any more:** the contract is read on the sheet outside |
| Staples | 3 × 0.3 × 3 | Open stapler jaws on a flat warning plate |
| Decoy | 1 × 1 × 1 | Squeezing duck with a wind-up key |
| Flagpole | 1 × 6 × 1 | Bare telescoping mast and footplate |
| Flag | 1 × 6 × 1 | Mint rolled-out pennant on the same mast |
| Machine | 3 × 4 × 2 | Bent service hatch and loose fuse |
| CompanyDuck | 1.6 × 1.6 × 1.6 | Yellow duck with a corporate lanyard |
| Snack | 1.6 × 1.6 × 1.6 | Sealed lunch tin with a paw print |
| Fragile | 1.6 × 1.6 × 1.6 | Taped glass parcel with broken-glass stamp |
| ParcelDesk | 1.6 × 1.6 × 1.6 | Receiving chute with blue arrows |
| Intern | 2 × 4 × 1.5 | Oversized visitor pass and hard hat, feet at bottom |
| Safe | 3 × 3 × 3 | Steel vault with oversized dial |
| CodeSign | 2 × 3 × 0.5 | Blue clue placard with star, moon and sun |
| TargetCrate | 5 × 5 × 5 | Slatted transport case with a status lamp |
| BaitTray | 4 × 0.6 × 3 | Shallow bowl and paw marks |
| Scale | 3 × 1 × 2 | Platform scale with mechanical needle |
| Generator | 4 × 4 × 3 | Flywheel and pull cord |
| Bait | 2 × 2 × 1 | Open feed sack with scoop |
| CardHolder | 2 × 2 × 1 | Punch clock with a dangling keycard |
| HunterCard | 1 × 1.5 × 0.2 | Clipped plastic access pass |
| Shutter | 12 × 10 × 1, stretched to the opening | Red roller grille |

## Hand tools

All six fit 1.1 × 0.85 × 1.45, grip centred and muzzle toward −Z.

- ToolCamera — instant camera with square flash
- ToolNet — paper feed rollers and paper fan
- ToolTrap — pocket stapler with hazard jaws
- ToolGlove — spring-loaded boxing glove
- ToolCrackers — folded party poppers tied in pairs
- ToolDuck — rubber duck with visible squeaker

## Hunter trophies

Each trophy fits 1.2 × 1.6 × 1.2. Use the object named below on a small brass company plinth.

| Template | Object | Detail |
| --- | --- | --- |
| TrophyDinosaur | Tiny armrest | Both elbows fit with room to spare. |
| TrophyZombie | Spare thinking cap | Still sealed for freshness. |
| TrophyGhost | Unclaimed bedsheet | Laundry refuses to sign for it. |
| TrophyStatue | Employee of the millennia | The plaque came with its own pigeon. |
| TrophyClown | Emergency second nose | Press only in the event of a joke. |
| TrophySpider | Eight matching socks | Accounts paid for four pairs of shoes too. |
| TrophyShark | Pool noodle licence | Valid in every aisle except seafood. |
| TrophyRobot | Certified off switch | Management kept this under glass. |
| TrophySlime | Jar of yesterday | Nobody remembers putting the lid on. |
| TrophySkeleton | Spare funny bone | It rattles whenever payroll opens. |
| TrophyVampire | Day shift waiver | Signed in suspicious red ink. |
| TrophyAlien | Earth visitor sticker | Reception spelled the planet wrong. |
| TrophyWerewolf | Full moon timecard | Every night is marked overtime. |
| TrophyMummy | Last roll of gauze | It took three dynasties to find the end. |
| TrophyWitch | Union broom permit | The parking fine was stapled to it. |
| TrophyPirate | Receipt for buried cash | The map was printed on the back. |
| TrophyNinja | Audible slipper | The squeak voided its warranty. |
| TrophyDragon | Flameproof sick note | Only the signature survived. |
| TrophyBear | Honey expense claim | The entire pot was a business lunch. |
| TrophyGorilla | Executive banana peel | Management slipped it into the budget. |
| TrophySnake | Single trouser leg | The tailor charged for two. |
| TrophyBees | Queen-sized payslip | One salary is split six thousand ways. |
| TrophyWizard | Spellcheck diploma | The name is still wrong. |
| TrophyDevil | Carbon copy of a soul | The original is with legal. |
| TrophyYeti | Defrosted lunchbox | Tuesday finally thawed out. |
| TrophyBrainrot | Left shoe of a croissant | It still hums at night. |
| TrophyGoose | Stolen name tag | It reads: GOOSE, HEAD OF EVERYTHING. |
| TrophyTeacher | Unused detention slip | Your name is already on it. |
| TrophyScarecrow | Retirement hat | A crow signed the card. |
| TrophySnowman | Frozen carrot | Best kept in the staff freezer. |
| TrophyLoafer | Executive cushion | Still warm from the last nap. |
| TrophyTiger | Ball of company string | Nobody has found the other end. |
| TrophyGingerbread | Gumdrop button | Slightly chewed. Not by us. |
| TrophyGnome | Very long shoelace | It is tied to nothing. Probably. |
| TrophyTornado | Jar of wind | Do not open indoors. |
| TrophyOctopus | Spare sucker | Still grips the desk. |
| TrophyFrog | Lily pad coaster | Damp. Signed for anyway. |
| TrophyGrandma | Half a scarf | The other half is on order. |
| TrophyCrocodile | Very small toothbrush | Only one tooth fits at a time. |
| TrophySanta | Crumpled wish list | Most of it is crossed out. |
| TrophyRat | Tiny cheese voucher | Expired on Tuesday. |
| TrophyDoppelganger | Badge with your photo | Nobody at the front desk noticed. |

## Local salvage

The six shapes use glass seams, speaker holes, twin handles, rounded edges, a light window and a gold seal respectively. Give each object its own outline.

| Template | Size | Object |
| --- | --- | --- |
| SupermarketFragile | 1 × 1.5 × 1 | Last free sample |
| SupermarketLoud | 1.4 × 1 × 1 | Manager bell |
| SupermarketHeavy | 2.5 × 1.9 × 2 | Tinned ham pallet |
| SupermarketRoll | 1.3 × 1.3 × 1.3 | Runaway melon |
| SupermarketGlow | 0.8 × 1.6 × 0.8 | Exit alphabet soup |
| SupermarketTreasure | 1.7 × 1.4 × 1.3 | Golden cart token |
| BackroomsFragile | 1 × 1.5 × 1 | Wet ceiling tile |
| BackroomsLoud | 1.4 × 1 × 1 | Buzzing ballast |
| BackroomsHeavy | 2.5 × 1.9 × 2 | Archive copier |
| BackroomsRoll | 1.3 × 1.3 × 1.3 | Infinite tape roll |
| BackroomsGlow | 0.8 × 1.6 × 0.8 | Exit arrow |
| BackroomsTreasure | 1.7 × 1.4 × 1.3 | The missing floor |
| SchoolFragile | 1 × 1.5 × 1 | Perfect attendance egg |
| SchoolLoud | 1.4 × 1 × 1 | Recess horn |
| SchoolHeavy | 2.5 × 1.9 × 2 | Teacher desk |
| SchoolRoll | 1.3 × 1.3 × 1.3 | Detention globe |
| SchoolGlow | 0.8 × 1.6 × 0.8 | Glow chalk |
| SchoolTreasure | 1.7 × 1.4 × 1.3 | Answer key |
| HospitalFragile | 1 × 1.5 × 1 | Glass thermometer |
| HospitalLoud | 1.4 × 1 × 1 | Call pager |
| HospitalHeavy | 2.5 × 1.9 × 2 | Portable X-ray |
| HospitalRoll | 1.3 × 1.3 × 1.3 | Spare kneecap |
| HospitalGlow | 0.8 × 1.6 × 0.8 | Night stethoscope |
| HospitalTreasure | 1.7 × 1.4 × 1.3 | Head surgeon badge |
| PrisonFragile | 1 × 1.5 × 1 | Ceramic file |
| PrisonLoud | 1.4 × 1 × 1 | Chain of command |
| PrisonHeavy | 2.5 × 1.9 × 2 | Laundry trolley |
| PrisonRoll | 1.3 × 1.3 × 1.3 | Exercise ball |
| PrisonGlow | 0.8 × 1.6 × 0.8 | Night watch torch |
| PrisonTreasure | 1.7 × 1.4 × 1.3 | Master key ring |
| MansionFragile | 1 × 1.5 × 1 | Porcelain moustache |
| MansionLoud | 1.4 × 1 × 1 | Dinner gong |
| MansionHeavy | 2.5 × 1.9 × 2 | Marble bust |
| MansionRoll | 1.3 × 1.3 × 1.3 | Croquet ball |
| MansionGlow | 0.8 × 1.6 × 0.8 | Séance candle |
| MansionTreasure | 1.7 × 1.4 × 1.3 | Family portrait |
| StationFragile | 1 × 1.5 × 1 | Moon rock vial |
| StationLoud | 1.4 × 1 × 1 | Launch buzzer |
| StationHeavy | 2.5 × 1.9 × 2 | Spare airlock |
| StationRoll | 1.3 × 1.3 × 1.3 | Orbit gyroscope |
| StationGlow | 0.8 × 1.6 × 0.8 | Plasma biscuit |
| StationTreasure | 1.7 × 1.4 × 1.3 | Black box |
| ForestFragile | 1 × 1.5 × 1 | Glass morel |
| ForestLoud | 1.4 × 1 × 1 | Hollow woodpecker |
| ForestHeavy | 2.5 × 1.9 × 2 | Picnic stump |
| ForestRoll | 1.3 × 1.3 × 1.3 | Roundest pine cone |
| ForestGlow | 0.8 × 1.6 × 0.8 | Firefly flask |
| ForestTreasure | 1.7 × 1.4 × 1.3 | Oldest acorn |
| CityFragile | 1 × 1.5 × 1 | Taxi mirror |
| CityLoud | 1.4 × 1 × 1 | Rush hour horn |
| CityHeavy | 2.5 × 1.9 × 2 | Parking meter |
| CityRoll | 1.3 × 1.3 × 1.3 | Loose hubcap |
| CityGlow | 0.8 × 1.6 × 0.8 | Neon noodle |
| CityTreasure | 1.7 × 1.4 × 1.3 | Key to the city |
| BeachFragile | 1 × 1.5 × 1 | Glass sandcastle |
| BeachLoud | 1.4 × 1 × 1 | Lifeguard whistle |
| BeachHeavy | 2.5 × 1.9 × 2 | Concrete flip-flop |
| BeachRoll | 1.3 × 1.3 × 1.3 | Stray coconut |
| BeachGlow | 0.8 × 1.6 × 0.8 | Luminous shell |
| BeachTreasure | 1.7 × 1.4 × 1.3 | Pirate pension |
| MuseumFragile | 1 × 1.5 × 1 | Replica vase |
| MuseumLoud | 1.4 × 1 × 1 | Audio tour brick |
| MuseumHeavy | 2.5 × 1.9 × 2 | Stone tablet |
| MuseumRoll | 1.3 × 1.3 × 1.3 | Fossil marble |
| MuseumGlow | 0.8 × 1.6 × 0.8 | Pharaoh bulb |
| MuseumTreasure | 1.7 × 1.4 × 1.3 | Original forgery |
| CircusFragile | 1 × 1.5 × 1 | Crystal nose |
| CircusLoud | 1.4 × 1 × 1 | Applause machine |
| CircusHeavy | 2.5 × 1.9 × 2 | Tent ballast |
| CircusRoll | 1.3 × 1.3 × 1.3 | Clown wheel |
| CircusGlow | 0.8 × 1.6 × 0.8 | Glow baton |
| CircusTreasure | 1.7 × 1.4 × 1.3 | Last laugh |
| CastleFragile | 1 × 1.5 × 1 | Dragon teacup |
| CastleLoud | 1.4 × 1 × 1 | Royal trumpet |
| CastleHeavy | 2.5 × 1.9 × 2 | Drawbridge winch |
| CastleRoll | 1.3 × 1.3 × 1.3 | Cannonball |
| CastleGlow | 0.8 × 1.6 × 0.8 | Holy nightlight |
| CastleTreasure | 1.7 × 1.4 × 1.3 | Crown of overtime |
| DesertFragile | 1 × 1.5 × 1 | Bottled mirage |
| DesertLoud | 1.4 × 1 × 1 | Rattling canteen |
| DesertHeavy | 2.5 × 1.9 × 2 | Stone camel |
| DesertRoll | 1.3 × 1.3 × 1.3 | Polished tumbleweed |
| DesertGlow | 0.8 × 1.6 × 0.8 | Sun shard |
| DesertTreasure | 1.7 × 1.4 × 1.3 | Rain receipt |
| FarmFragile | 1 × 1.5 × 1 | Unlaid egg |
| FarmLoud | 1.4 × 1 × 1 | Dinner triangle |
| FarmHeavy | 2.5 × 1.9 × 2 | Champion hay bale |
| FarmRoll | 1.3 × 1.3 × 1.3 | Prize pumpkin |
| FarmGlow | 0.8 × 1.6 × 0.8 | Radioactive turnip |
| FarmTreasure | 1.7 × 1.4 × 1.3 | Blue ribbon butter |
| GraveyardFragile | 1 × 1.5 × 1 | China skull |
| GraveyardLoud | 1.4 × 1 × 1 | Ghost chimes |
| GraveyardHeavy | 2.5 × 1.9 × 2 | Stone angel |
| GraveyardRoll | 1.3 × 1.3 × 1.3 | Marble eyeball |
| GraveyardGlow | 0.8 × 1.6 × 0.8 | Will-o-wisp jar |
| GraveyardTreasure | 1.7 × 1.4 × 1.3 | Final payslip |
