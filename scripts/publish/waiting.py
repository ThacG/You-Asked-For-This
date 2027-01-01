"""What has no models of its own yet and therefore stays out of the live game.

Thac allowed all finished models, pictures and sounds on 31 December 2026. upload.py leaves alone what is named here, and gate.py keeps
these places and things out of the live game: without their models they would be plain blocks. Once the models are made and pass the gate,
take the name out here, upload, and run gate.py check."""
import re

# Every place with a set of models of its own, and the name of that set. HELD are the ones that are not finished.
BOOKS = {"City": "Town", "Graveyard": "Graveyard", "Cavern": "Cavern", "Farm": "Farm", "Museum": "Museum", "Castle": "Keep", "Arctic": "Arctic", "Circus": "Fair", "Hotel": "Hotel", "Candyland": "Candy", "Volcano": "Volcano", "Underwater": "Underwater", "Moon": "Moon", "Airport": "Airport", "Jungle": "Jungle", "Pool": "Pool"}
HELD: tuple[str, ...] = ("Airport", "Jungle", "Pool")
PLACES = {p: BOOKS[p] for p in HELD}
MONSTERS: list[str] = ["Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob"]
OBJECTIVES: list[str] = []
TARGETS: list[str] = ["Trophy", "Turtle", "TreasureMap", "RobotDog"]
PROBLEMS: list[str] = ["Snow", "Loudspeaker", "Quiz", "Meeting"]  # their horn, phone and buzzer are stand-ins

# The skies of places that wait go with them.
SKIES = {"Moon": "SkyLunar", "Underwater": "SkySea"}
SETS, WHOS = "|".join(PLACES.values()), "|".join([*MONSTERS, *TARGETS])
# A character's file is called after it and the piece: SnowmanBall_Body_123.mesh
WHO = rf"^({WHOS})_?(Body|Head|Lids|Eyes|Jaw|Ball|Paw|Tail|Arm|Fore|Leg|Shin|Wing)"
PARTS = ([rf"({SETS})Pieces-", rf"Sheet[-_]({SETS})_"] if SETS else []) + [SKIES[p] for p in HELD if p in SKIES] + ([WHO] if WHOS else [])
FILES = re.compile("|".join(PARTS) or r"(?!)")                       # with nothing waiting it fits nothing
