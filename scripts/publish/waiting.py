"""What has no models of its own yet and therefore stays out of the live game.

Thac allowed all finished models, pictures and sounds on 31 December 2026. upload.py leaves alone what is named here, and gate.py keeps
these places and things out of the live game: without their models they would be plain blocks. Once the models are made and pass the gate,
take the name out here, upload, and run gate.py check."""
import re

# Every place with a set of models of its own, and the name of that set. HELD are the ones that are not finished.
BOOKS = {"City": "Town", "Graveyard": "Graveyard", "Cavern": "Cavern", "Farm": "Farm", "Museum": "Museum", "Castle": "Keep", "Arctic": "Arctic", "Circus": "Fair", "Hotel": "Hotel", "Candyland": "Candy", "Volcano": "Volcano", "Underwater": "Underwater", "Moon": "Moon", "Airport": "Airport"}
HELD = ("Underwater", "Moon", "Airport")
PLACES = {p: BOOKS[p] for p in HELD}
MONSTERS = ["Octopus", "Frog", "Grandma", "Crocodile", "Santa", "Rat"]
OBJECTIVES: list[str] = []
TARGETS = ["Potato", "NestEgg", "Unicorn", "Teddy", "ToyCar", "LuckyBlock", "Umbrella", "Star", "Crown"]

SETS = "|".join(PLACES.values())
# A character's file is called after it and the piece: SnowmanBall_Body_123.mesh
WHO = rf"^({'|'.join([*MONSTERS, *TARGETS])})_?(Body|Head|Lids|Eyes|Jaw|Ball|Paw|Tail|Arm|Fore|Leg|Shin|Wing)"
FILES = re.compile(rf"({SETS})Pieces-|Sheet[-_]({SETS})_|SkyLunar|SkySea|{WHO}")
