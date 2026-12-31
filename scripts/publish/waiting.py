"""What Thac has not allowed to be uploaded yet, see "Waiting for Thac" in docs/plans/HOLIDAY_RUN.md.

upload.py leaves these files alone, and gate.py keeps the places and things that need them out of the live game: without their models they
would be plain blocks. After a yes, take the line out here, upload, and run gate.py check."""
import re

# Place, monster or thing to catch, and the set of models in Studio's folder that belongs to it.
PLACES = {"City": "Town", "Graveyard": "Graveyard", "Cavern": "Cavern", "Farm": "Farm", "Museum": "Museum", "Castle": "Keep", "Arctic": "Arctic", "Circus": "Fair", "Hotel": "Hotel", "Candyland": "Candy", "Volcano": "Volcano", "Underwater": "Underwater", "Moon": "Moon"}
MONSTERS = ["Teacher", "Scarecrow", "Snowman", "Loafer", "Tiger", "Gingerbread", "Gnome", "Tornado", "Octopus", "Frog", "Grandma", "Crocodile", "Santa", "Rat"]
OBJECTIVES = ["Pinata", "Rainbow"]
TARGETS = ["Balloon", "Football", "Magnet", "Pumpkin", "Piano", "Train", "Potato", "NestEgg", "Unicorn", "Teddy", "ToyCar", "LuckyBlock", "Umbrella", "Star", "Crown"]
PICTURES = r"Office|Ground|Fx(Foam|Surf|Gleam)|SkyDusk|SkyHarvest|SkyAurora|SkyMoon|SurfaceCavern|SurfacePainting|SurfaceArcticIce|SurfaceHotel|SurfaceShop"

# Pictures that are online already and were made again. book.py keeps the number of the old one until the new one is allowed.
REMADE = r"PlaceSurface(School|Hospital|Mansion|Station|Museum)(Wall|Floor|Ceiling)|PlaceSurfacePrisonWall|ShopSurface(Concrete|Check|Panel|Roof|Tile)|OfficeSurfaceTiles"

PARTY = r"^(BirthdayHat|BubbleHorn|PartyGift|Gingerbread_Pieces|Tornado_(Face|Mid|Top))|Sheet-Creatures_(3[789]|[4-9]\d)"

SETS = "|".join([*PLACES.values(), "Party", "Find", "Finds"])
# A character's file is called after it and the piece: SnowmanBall_Body_123.mesh
WHO = rf"^({'|'.join([*MONSTERS, *TARGETS, 'Crow'])})_?(Body|Head|Lids|Eyes|Jaw|Ball|Paw|Tail|Arm|Fore|Leg|Shin|Wing)"
FILES = re.compile(rf"({SETS})Pieces-|Sheet[-_]({SETS}|City)_|{PICTURES}|{REMADE}|{WHO}|{PARTY}|-Held[.]")
