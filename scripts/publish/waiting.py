"""What has no models of its own yet and therefore stays out of the live game.

Thac allowed all finished models, pictures and sounds on 31 December 2026. upload.py leaves alone what is named here, and gate.py keeps
these places and things out of the live game: without their models they would be plain blocks. Once the models are made and pass the gate,
take the name out here, upload, and run gate.py check."""
import re

# Every place with a set of models of its own, and the name of that set. HELD are the ones that are not finished.
BOOKS = {"City": "Town", "Graveyard": "Graveyard", "Cavern": "Cavern", "Farm": "Farm", "Museum": "Museum", "Castle": "Keep", "Arctic": "Arctic", "Circus": "Fair", "Hotel": "Hotel", "Candyland": "Candy", "Volcano": "Volcano", "Underwater": "Underwater", "Moon": "Moon", "Airport": "Airport", "Jungle": "Jungle", "Pool": "Pool", "Zoo": "Zoo", "Cruise": "Cruise", "ThemePark": "ThemePark"}
HELD: tuple[str, ...] = ("Zoo", "Cruise", "ThemePark")
PLACES = {p: BOOKS[p] for p in HELD}
MONSTERS: list[str] = ["Sandworm", "Cyclops", "HauntedHouse", "Colossus", "Flytrap", "Hydra", "Jellyfish", "Centipede", "SkyWhale", "WalkingVolcano"]
OBJECTIVES: list[str] = []
TARGETS: list[str] = []
PROBLEMS: list[str] = []

# The skies of places that wait go with them.
SKIES = {"Moon": "SkyLunar", "Underwater": "SkySea", "Jungle": "SkyGolden"}
SETS, WHOS = "|".join(PLACES.values()), "|".join([*MONSTERS, *TARGETS])
# A character's file is called after it and the piece: SnowmanBall_Body_123.mesh
WHO = rf"^({WHOS})_?(Body|Head|Lids|Eyes|Jaw|Ball|Paw|Tail|Arm|Fore|Leg|Shin|Wing|Eye|Lid|Hand|Petal|Seg|Mound|Door|Shut|Tongue|Chimney|Ladder|Chest|Pot|Stem|Leaf|Vine|Flower|Neck|Knot|Bell|Thread|Cord|Lamp|Hook|Bubble|Rim|Rock|Thing|Shed|Shoe|Feeler|Pincer|Glasses|Lace|Vane|Fin|Fluke|Room|Ribs|Mill|Crater|Brow|Cheek|Mouth|Smoke)"
PARTS = ([rf"({SETS})Pieces-", rf"(?:Sheet|Still)[-_]({SETS})_"] if SETS else []) + [SKIES[p] for p in HELD if p in SKIES] + ([WHO] if WHOS else [])
FILES = re.compile("|".join(PARTS) or r"(?!)")                       # with nothing waiting it fits nothing
