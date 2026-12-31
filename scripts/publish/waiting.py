"""What Thac has not allowed to be uploaded yet, see "Waiting for Thac" in docs/plans/HOLIDAY_RUN.md.

upload.py leaves these files alone, and gate.py keeps the places and things that need them out of the live game: without their models they
would be plain blocks. After a yes, take the line out here, upload, and run gate.py check."""
import re

# Place, monster or thing to catch, and the set of models in Studio's folder that belongs to it.
PLACES = {"City": "Town", "Graveyard": "Graveyard", "Cavern": "Cavern", "Farm": "Farm", "Museum": "Museum", "Castle": "Keep", "Arctic": "Arctic"}
MONSTERS = ["Teacher", "Scarecrow", "Snowman", "Loafer", "Tiger"]
OBJECTIVES = ["Pinata", "Rainbow"]
TARGETS = ["Balloon", "Football", "Magnet"]
PICTURES = r"Office|Ground|Fx(Foam|Surf|Gleam)|SkyDusk|SkyHarvest|SurfaceCavern|SurfacePainting"

SETS = "|".join(PLACES.values())
FILES = re.compile(rf"({SETS})Pieces-|Sheet[-_]({SETS}|City)_|{PICTURES}|Pieces-({'|'.join(MONSTERS + TARGETS)})[-_.]")
