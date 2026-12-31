"""Palette defaults and overrides for the kit exports."""
import re
from typing import NamedTuple


class Finish(NamedTuple):
    photo: str
    tile: float          # studs
    tint: float          # palette contribution
    rough: tuple
    metal: float
    wear: float
    under: str
    relief: float
    vertical: bool = False   # grain runs up the source image


FINISH = {
    "wood": Finish("oak_veneer_01", 4.6, .60, (.34,.69), 0, .28, "E9BE86", .64, True),
    "timber": Finish("rough_wood", 5.1, .70, (.51,.86), 0, .39, "DDA86A", .62, True),
    "beam": Finish("rough_wood", 5.1, .9, (.5,.86), 0, .55, "E0A062", .66, True),
    "planks": Finish("brown_planks_03", 7, .6, (.44,.82), 0, .4, "DCAC79", .58, True),
    "paintwood": Finish("wood_peeling_paint_weathered", 5.6, .91, (.35,.72), 0, .85, "D6AB7F", .41),
    "walnut": Finish("dark_wood", 5, .72, (.23,.49), 0, .29, "C48C60", .45),
    "metal": Finish("metal_plate_02", 5, .89, (.24,.61), .84, .65, "E6E4D8", .48),
    "alloy": Finish("metal_plate_02", 4, .97, (.15,.36), .91, .28, "FFF1CC", .21),
    "paint": Finish("blue_metal_plate", 6, .97, (.27,.55), .04, .73, "C6C3B6", .36),
    "rust": Finish("rusty_painted_metal", 5, .54, (.51,.86), .32, .54, "DBAE7D", .67),
    "plastic": Finish("leather_white", 2, .98, (.29,.50), 0, .09, "F1EDE5", .14),
    "cloth": Finish("rough_linen", 6, .96, (.68,.92), 0, 0, "", .74),
    "canvas": Finish("hessian_230", 2.6, .96, (.58,.91), 0, 0, "", .34),
    "sack": Finish("hessian_230", 3, .62, (.7,.98), 0, 0, "", .64),
    "velvet": Finish("velour_velvet", 4, .94, (.56,.86), 0, 0, "", .59),
    "leather": Finish("brown_leather", 3, .85, (.35,.68), 0, .22, "AA8561", .64),
    "fur": Finish("curly_teddy_natural", 3.8, .96, (.69,.95), 0, 0, "", .64),
    "feathers": Finish("thatch_roof_angled", 2.4, .97, (.47,.74), 0, 0, "", .32, True),
    "scales": Finish("mud_cracked_dry_03", 1.9, .97, (.32,.61), 0, 0, "", .38),
    "paper": Finish("white_plaster_02", 1.5, .96, (.66,.88), 0, 0, "", .12),
    "stone": Finish("rock_face_03", 6, .73, (.57,.95), 0, .26, "BCB8AB", .74),
    "carved": Finish("sandstone_cracks", 7, .92, (.62,.92), 0, .85, "FBDCB0", .42),
    "cliff": Finish("rock_face_03", 7, .92, (.6,.93), 0, .85, "F0A27A", .5),
    "crag": Finish("rock_face_03", 7, .92, (.6,.93), 0, .6, "BDB6AC", .56),
    "moss": Finish("curly_teddy_natural", 2.7, .9, (.72,.97), 0, 0, "", .8),
    "slate": Finish("sandstone_cracks", 7, .94, (.62,.9), 0, .6, "AEB4B8", .42),
    "bone": Finish("sandstone_cracks", 5, .94, (.5,.82), 0, .5, "FFF0D6", .3),
    "oldhull": Finish("metal_plate_02", 5, .95, (.42,.74), .12, .8, "F4ECDF", .3),
    "rustpaint": Finish("metal_plate_02", 5, .95, (.46,.8), .1, .8, "7A3D22", .5),
    "hay": Finish("thatch_roof_angled", 4, .95, (.6,.92), 0, 0, "", .5, True),
    "adobe": Finish("sandstone_cracks", 9, .94, (.7,.95), 0, .7, "F6D7AC", .42),
    "blocks": Finish("large_sandstone_blocks", 9, .64, (.62,.91), 0, .18, "BCB8AB", .75),
    "sandblocks": Finish("large_sandstone_blocks", 8, .93, (.7,.95), 0, .55, "FFE9C4", .7),
    "brick": Finish("red_brick", 6, .53, (.64,.94), 0, .19, "C7997E", .78),
    "plaster": Finish("white_plaster_02", 5, .90, (.69,.93), 0, 0, "", .44),
    "concrete": Finish("concrete_floor_worn_001", 5, .74, (.59,.89), 0, .29, "B9B7B1", .56),
    "ceramic": Finish("white_plaster_02", 2, .98, (.16,.34), 0, 0, "", .09),
    "bark": Finish("bark_brown_02", 4.8, .47, (.65,.94), 0, 0, "", .85, True),
    "oldbark": Finish("bark_brown_02", 3.4, .84, (.6,.92), 0, .35, "A9794E", .95, True),
    "palm": Finish("palm_tree_bark", 3.8, .69, (.58,.91), 0, 0, "", .86, True),
    "leaf": Finish("moss_wood", 3.6, .86, (.49,.84), 0, 0, "", .52, True),
    "foliage": Finish("leaves_forest_ground", 4.5, .91, (.58,.89), 0, 0, "", .57),
    "straw": Finish("thatch_roof_angled", 4, .62, (.6,.92), 0, 0, "", .78, True),
    "sand": Finish("coast_sand_01", 4, .57, (.67,.96), 0, 0, "", .69),
    "soil": Finish("brown_mud", 4, .53, (.6,.95), 0, 0, "", .7),
    "rubber": Finish("scuba_suede", 2, .99, (.67,.9), 0, .05, "938F86", .29),
    "skin": Finish("leather_white", 2, .98, (.45,.65), 0, 0, "", .21),
    "food": Finish("polar_fleece", 2, .96, (.38,.67), 0, 0, "", .36),
    "eye": Finish("leather_white", 1, 1, (.1,.18), 0, 0, "", 0),
}
# Stone somebody painted by hand: how dark the pits and cracks are, how many cells have a pit, studs between cracks, how many stay, and stains.
WEAR = {"carved": (.42, .12, 3.4, .36, None), "cliff": (.45, .08, 4.2, .4, None), "crag": (.45, .08, 4.2, .4, None), "slate": (.3, .04, 6, .3, None), "bone": (.42, .06, 3, .3, "DDB888"),
        "oldhull": (.45, .3, 5, -1, "8C5A3A"), "rustpaint": (.4, .4, 5, -1, "9C7455"), "adobe": (.3, .04, 6, .3, None), "sandblocks": (.25, .05, 7, -1, None), "leather": (.4, .2, 5, .1, "6A4426")}
DEFAULT = {key: family for family, keys in {
    "paint": "charcoal white red darkred blue navy teal green darkgreen yellow orange pink violet lilac mint snow",
    "plastic": "ink", "metal": "gunmetal steel", "alloy": "chrome brass gold copper",
    "ceramic": "ceramic screen glaze glazeL", "paper": "paper noteY noteP noteB noteG",
    "wood": "woodL woodM woodD", "leather": "leather leatherL", "rubber": "rubber",
    "stone": "stone stoneD redrock sandstone", "brick": "brick", "plaster": "wall wallL warmwall",
    "cloth": "matt mattL cream", "canvas": "tan", "bark": "bark", "leaf": "leafA leafB leafC moss lettuce cactus",
    "soil": "soil", "food": "crust tomato cheese coffee crema berry", "fur": "fur furD", "skin": "rot skin",
}.items() for key in keys.split()}

OUTSIDE = {"Beach", "Castle", "Forest", "City", "Circus", "Desert", "Farm", "Graveyard"}
# Match a colour or its default family (@wood). Last match wins.
RULES = [
    ("Capsule", "Cap(Back|SideL|SideR|Ceiling|Front)", "cream", "paint"),
    ("Capsule", "CapSeat", "red darkred", "leather"),
    ("Capsule", "TopGlobe", "white snow", "plaster"),
    ("Beach|Castle|Forest", ".*", "@wood", "timber"),
    ("Beach", "RowBoat|WoodenFish|BeachHut|LifeguardTower|BeachShower", "@paint cream", "paintwood"),
    ("Beach", "Parasol|VolleyNet|BarStool|BeachShower|SurfRack", "crust", "wood"),
    ("Beach", "BeachHut|LifeguardTower|TikiBar", "@wood", "planks"),
    ("Beach", "Parasol|DeckChair|VolleyNet|FishNet", "@paint cream", "canvas"),
    ("Beach", "Palm.*", "@wood crust", "palm"),
    ("Beach", "RowBoat|DuneTop|SandCastle|ShellPile", "crust", "sand"),
    ("Beach", "TikiBar|TikiTorch", "tan crust", "straw"),
    ("Beach", "BeachBall|LifeRing|Snorkels|Surf.*|ShellPile", "@paint cream tan", "plastic"),
    ("Castle", "ArcheryTarget|Hay.*|TrainingDummy", "crust yellow", "straw"),
    ("Castle", "SupplySacks|TrainingDummy|Catapult.*|StoneWell", "tan", "sack"),
    ("Castle", "RoyalBanner|BannerStand|MarketStall|HayBale", "@paint cream gold", "canvas"),
    ("Castle", "ThroneSeat|FeastTable", "darkred", "velvet"),
    ("Castle", "TurretTop|Battlement|ArrowSlit|StoneWell", "@stone", "blocks"),
    ("Castle", "CannonBalls|IronBrazier|Stocks|SmithForge", "ink charcoal", "metal"),
    ("Forest|City", ".*Tree|TreeTop|BerryBush|PineTop|WildHedge|WoodShed", "@leaf darkgreen", "foliage"),
    ("Forest", "BirchTree", "snow ink", "bark"),
    ("Forest", "CampTent.*|CampChair", "@paint matt cream", "canvas"),
    ("Forest", "BeeHives|TrailCanoe|NestBox|TrailSign|OutHouse", "@paint cream", "paintwood"),
    ("Forest", "FallenLog|LogPile", "woodD", "bark"),
    ("Forest", "MushroomRing|ShelfFungus|BerryBush", "@paint cream tan", "food"),
    ("School", "ChalkBoard", "darkgreen", "concrete"),
    ("School", "SchoolLocker.*", "matt ink", "paint"),
    ("School", "BallCart", "orange yellow", "rubber"),
    ("School", "TeacherDesk", "darkred brick", "paintwood"),
    ("School", "PupilDesk|TeacherDesk", "snow", "paper"),
    ("School|Mansion", ".*[Bb]ook[Ss]helf|.*Bookcase", "@paint brick leafC glazeL coffee", "leather"),
    ("Museum", "MammothModel", "bark woodD", "fur"),
    ("Museum", "DinoBones|FossilSlab|Sarcophagus", "cream crust", "plaster"),
    ("Museum", "TribalMask|TotemPole", "@paint cream", "paintwood"),
    ("Museum", "MuseumBench|VelvetRope|.*Case", "darkred", "velvet"),
    ("Museum", "MuseumBanner|PictureWall|GoldFrame.*", "@paint cream", "canvas"),
    ("Circus", "BigTop|Pennants|FlagTop|GameStall", "@paint cream", "canvas"),
    ("Circus", "Bleachers|ElephantStool|TicketBooth|CarouselHorse|RingBlock", "@paint cream", "paintwood"),
    ("Circus", "Ball.*", "@paint cream", "plastic"),
    ("City", "ShopAwning|CafeTable", "red cream teal", "canvas"),
    ("City", "ParkedCar.*|Car.*", "cream warmwall", "paint"),
    ("City", "Tower.*", "matt stoneD", "concrete"),
    ("Prison", "BunkBed|LaundryCart", "paper cream orange stoneD", "cloth"),
    ("Prison", "WeightBench", "cheese orange", "leather"),
    ("Prison|Station|Office", ".*", "@stone", "paint"),
    ("Hospital", "WardBed|WardCurtain", "snow noteB mint teal", "cloth"),
    ("Hospital", "WaitingBench|Wheelchair|SurgeryTable", "teal noteB", "leather"),
    ("Hospital", "Scanner|GloveBoxes|SoapBox|DripStand|MedShelf", "@paint noteB", "plastic"),
    ("Mansion", ".*", "@wood", "walnut"),
    ("Mansion", "FourPoster|Armchair|VelvetSofa|LongTable", "darkred leafC cream navy violet", "velvet"),
    ("Mansion", "Portrait|SecretPainting|Tapestry|FoldingScreen", "@paint @plaster crust leafC leatherL", "canvas"),
    ("Mansion", "PianoGrand", "leather matt", "paintwood"),
    ("Office", ".*", "soil tan cream", "plastic"),
    ("Office", ".*(Filing|Cabinet).*|WallVent", "tan cream soil woodD woodL", "paint"),
    ("Office", ".*(Desk|Table|Counter).*", "tan soil", "wood"),
    ("Office", ".*Cubicle.*|OfficeChair|WaitingChair", "tan cream stoneD charcoal", "cloth"),
    ("Office", ".*Boxes|OneFolder|WallNotice|OnePaper", "tan cream woodL white", "paper"),
    ("Shop|Smash", "Stand.*|One(Apple|Bread|Cabbage|Fish)|HangMeat|GoodsBread", "@paint @leaf woodL crust", "food"),
    ("Shop|Smash", "Stand.*", "woodL", "wood"),
    ("Shop|Smash", "Goods.*|Basket.*|One.*|Display.*|TrashBags", "@paint cream leafB ink", "plastic"),
    ("Shop", "LoadSacks", "cream tan", "sack"),
    ("Shop", "Bunting|Banner.*", "@paint", "canvas"),
    ("Shop", "LoadBoxes|PalletBoxes|GoodsCereal.*|Cartons|DisplayBoxes", "tan cream crust @paint", "paper"),
    ("Shop", ".*", "@stone", "paint"),
    ("Shop", "Lockers|Filing|GoodsGap|Spill", "tan", "paper"),
    ("Shop", "EdgeWall|DockGate", "@stone", "concrete"),
    ("Smash", "ChunkWall.*|ChunkTile|WreckRubble", "@stone", "concrete"),
    ("Smash", "OneBread|OneCabbage|OneApple|OneFish", "@paint @leaf crust", "food"),
    ("Creatures", ".*", "@paint @plaster @leaf @paper coffee", "cloth"),
    ("Creatures", "(Bear|Capybara|Cat|Dog|Monkey|Rabbit|Cow|Gorilla|Werewolf|Yeti).*", "@wood @fur cream bark tan soil charcoal", "fur"),
    ("Creatures", "(Yeti|Rabbit).*", "snow white", "fur"),
    ("Creatures", "Cow.*", "ceramic", "fur"),
    ("Creatures", "Gorilla.*", "gunmetal", "skin"),
    ("Creatures", "(Cat|Dog|Rabbit|People|Monkey|Pig|Cow|Zombie|Alien|Devil).*", "pink noteP rot skin", "skin"),
    ("Creatures", "(Witch|Alien|Devil|Vampire|Shark|Frog).*", "leafB teal red lilac glaze darkgreen", "skin"),
    ("Creatures", "(Chicken|Duck|Penguin).*", "ceramic navy snow yellow white", "feathers"),
    ("Creatures", "(Chicken|Duck|Penguin).*", "orange red", "skin"),
    ("Creatures", "(Dinosaur|Kaiju|Dragon|Snake|Fish).*", "brick charcoal stoneD teal darkgreen noteB orange", "scales"),
    ("Creatures", "Skeleton.*", "cream ceramic", "plaster"),
    ("Creatures", "(Mummy|Ninja|Clown|Pirate|Witch|Wizard|Ghost|Sock).*", "cream paper matt mattL", "cloth"),
    ("Creatures", "(Robot|Phone).*", "@paint", "paint"),
    ("Creatures", "(Banana|Burger|Cake|Donut|IceCream|Cheese|Pizza|Taco).*", "@paint @wood @leaf @food cream", "food"),
    ("Creatures", "(Money|Homework).*", "@paint @paper @leaf tan", "paper"),
    ("Creatures", ".*(Head|Lids|Eyes|Face)|Bees.*|Walker.*", "ink noteY snow", "eye"),
    ("Creatures", "CatHead", "yellow", "eye"),
    ("Creatures", "(Yeti|Rabbit)Head", "snow", "fur"),
    (".*", ".*Poster.*|.*Chart|PaperStars|WallNotice", "@paint cream ceramic", "paper"),
]


def family(place, name, tag):
    colour, _, explicit = tag.partition(":")
    if explicit:
        return explicit
    base = result = DEFAULT[colour]
    for group, pattern, keys, finish in RULES:
        if re.fullmatch(group, place) and re.fullmatch(pattern, name):
            if colour in keys.split() or "@" + base in keys.split():
                result = finish
    return result
