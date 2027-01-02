"""Binding sizes, limits, collision boxes and moving parts of the theme park in Blender coordinates: front -Y, up +Z, studs.
Writes themepark.json (read by scripts/open_pieces.py) and sheet.json (the list for the modeller). The table is "Theme park in detail" of
docs/plans/MORE_WORDS.md. A box is [x, y, z, w, d, h], x, y, z its middle.
The map only relies on what is in here: src/run/shared/Rides.luau and src/run/server/Open/Funland.luau put the pieces down by these numbers.

    python scripts/blender/themepark/solids.py && python scripts/open_pieces.py"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
PICTURE = "Concept_Park_A.png"
# name, width, depth, height, triangle limit, how it breaks, material, colour
rows = """
BigWheel 52 16 56 20000 Fixed Metal C9483E
WheelRing 52 4 52 8000 Fixed Metal E8B24A
WheelCabin 6 6 7 1500 Fixed Metal A8362C
WheelCabin2 6 6 7 1500 Fixed Metal E6D3AA
WheelCabin3 6 6 7 1500 Fixed Metal 4A7168
ParkGate 40 6 24 8000 Fixed Wood B5342C
RideStation 30 18 15 8000 Fixed Wood B5342C
CoasterTrain 7 11 6 8000 Fixed Metal C9483E
CoasterTrack 8 6 3 480 Fixed Metal C9483E
CoasterLink 8 3 3 380 Fixed Metal C9483E
CoasterBeam .7 10 .8 60 Fixed Wood E8E2D2
CoasterPost 4 4 14 800 Fixed Metal E8E2D2
CoasterFrame 4 4 8 760 Fixed Metal E8E2D2
CoasterSkirt 8 10 3 400 Fixed Wood 7A4B34
LowArch 16 3 12 3000 Fixed Wood E8B24A
BumperHall 56 44 18 8000 Fixed Metal 2F6E7A
BumperCar 6 8 6 5000 Firm Metal E8B24A
FlumeLog 6 13 5 3000 Firm Wood 8A5A34
FlumeTrough 8 12 5 800 Fixed Wood 7A4B34
FlumeBase 10 12 3 1400 Fixed Wood 6B4630
FlumeRock 10 24 14 3000 Fixed Stone 7D7A74
FlumePool 18 24 3 3000 Fixed Stone 8E8C88
TeacupRide 34 34 9 8000 Fixed Wood E6C9A8
TeaCup 6 6 4 1500 Firm Wood F1E6D2
TeaCup2 6 6 4 1500 Firm Wood A8362C
TeaCup3 6 6 4 1500 Firm Wood 4A7168
CupPlate 33 33 .3 800 Fixed Wood D98C6A
GhostFront 40 10 26 8000 Fixed Wood 4A3E5C
GhostHall 40 40 18 8000 Fixed Wood 33303E
GhostCar 6 8 5 3000 Firm Metal 5E4B7A
CardboardGhost 6 1 9 800 Light Wood F1EEE4
PrizeStall 18 12 15 8000 Firm Wood C9483E
GrandStall 26 14 18 8000 Fixed Wood C9483E
PrizeBell 6 5 20 3000 Fixed Wood E8B24A
TinPyramid 4 2 4 2100 Light Metal B9C2C6
PlushBear 8 6 10 3000 Light Cloth B97A4A
PrizeBalloon 3 3 7 500 Light Cloth D9503F
HeightBear 4 2 8 1500 Firm Wood 9A6238
QueuePost 1 1 4 500 Light Metal D9A93A
QueueRibbon 8 .6 1 300 Light Cloth B5342C
RideLever 4 3 6 1500 Fixed Metal F2B92C
RideLeverArm 1 1 4 750 Light Metal F2B92C
SnackCart 9 6 11 3000 Firm Wood E8B24A
BulbLamp 3 3 15 1500 Tall Metal 2F4A44
InfoDesk 9 6 11 3000 Firm Wood 3F8FB5
SignRide 12 1 3.1 2400 Light Wood 6E1C1E
SignLong 14 1 2.5 1500 Light Wood 6E1C1E
SignPrize 18 1 3 1700 Light Wood 6E1C1E
BellLamp 2 2 2 700 Light Metal D9A93A
FlumeHouse 16 19 34 6000 Fixed Wood C9483E
ParkHedge 11 4 3.2 2600 Firm Plant 3C6B34
ParkPuddle 11 7 .1 300 Light Glass 1A2430
"""
SMALL = {"WheelCabin", "CoasterTrack", "CoasterPost", "CoasterFrame", "CoasterSkirt", "FlumeLog", "FlumeTrough", "FlumeBase", "FlumeRock", "TeaCup", "GhostCar", "CardboardGhost",
         "TinPyramid", "PlushBear", "PrizeBalloon", "HeightBear", "QueuePost", "QueueRibbon", "RideLever", "RideLeverArm", "SnackCart", "BulbLamp", "SignRide", "SignLong", "SignPrize", "BellLamp", "WheelCabin2", "WheelCabin3", "TeaCup2", "TeaCup3", "CoasterLink", "CoasterBeam", "ParkHedge", "ParkPuddle"}


def box(u, v, low, high, w, d):
    """u along the front, v out of it, from low to high."""
    return [u, -v, (low + high) / 2, w, d, high - low]


S = (-1, 1)
solid = {
    # two A-frames and the axle. People and hunters walk between the legs, the lowest cabin hangs there
    "BigWheel": [box(a * 15, b * 6.5, 0, 27, 3, 3) for a in S for b in S] + [box(0, 0, 27, 31, 4, 15)],
    "ParkGate": [box(a * 17, 0, 0, 24, 6, 6) for a in S] + [box(a * 12, 0, 0, 4, 3, 5) for a in S] + [box(0, 0, 17, 24, 28, 3)],
    "RideStation": [box(a * 14, b * 8, 0, 13, 2, 2) for a in S for b in S] + [box(10.5, 5, 0, 9, 5, 4), box(0, 0, 13, 15, 30, 18)],
    "CoasterPost": [box(0, 0, 0, 14, 4, 4)],
    "CoasterSkirt": [box(0, 0, 0, 3, 8, 10)],
    # four pillars, a roof and a kerb people jump over, open in the middle of every side
    "BumperHall": [box(a * 26.5, b * 20.5, 0, 16, 3, 3) for a in S for b in S] + [box(0, 0, 16, 18, 56, 44)]
    + [box(a * 16.5, b * 21, 0, 2.5, 17, 1) for a in S for b in S] + [box(a * 27, b * 13, 0, 2.5, 1, 12) for a in S for b in S],
    "FlumeBase": [box(0, 0, 0, 3, 10, 12)],
    "FlumeRock": [box(0, 0, 0, 14, 10, 24)],
    "FlumePool": [box(0, 0, 0, 2.4, 18, 24)],
    "TeacupRide": [box(0, 0, 0, 9, 7, 7)] + [box(a * 9, b * 9, 0, 3.4, 6, 6) for a in S for b in S],
    "GhostFront": [box(a * 18.5, 0, 0, 16, 3, 10) for a in S] + [box(0, 0, 0, 16, 3, 10), box(0, 0, 16, 26, 40, 8)],
    # a tunnel that goes in on one side, round the end of the middle wall and out on the other
    "GhostHall": [box(a * 19, 0, 0, 16, 2, 40) for a in S] + [box(0, -19, 0, 16, 36, 2), box(0, 8, 0, 16, 2, 24), box(0, 0, 16, 18, 40, 40)],
    "PrizeStall": [box(0, 0, 0, 15, 18, 10)],
    "GrandStall": [box(0, 0, 0, 18, 26, 12)],
    "PrizeBell": [box(0, 0, 0, 20, 4, 4)],
    "HeightBear": [box(0, 0, 0, 8, 3, 2)],
    "SnackCart": [box(0, 0, 0, 5, 8, 5), box(0, 0, 5, 11, 1, 1)],
    "InfoDesk": [box(0, 0, 0, 9, 8, 5)],
    "BulbLamp": [box(0, 0, 0, 14, 1.2, 1.2)],
}
pieces, sheet = {}, {}
for line in rows.strip().splitlines():
    name, w, d, h, most, weight, material, colour = line.split()
    pieces[name] = {"size": [float(w), float(d), float(h)], "solid": solid.get(name, [[0, 0, float(h) / 2, float(w), float(d), float(h)]]),
                    "weight": weight, "material": material, "colour": colour, "hides": False}
    sheet[name] = {"class": "hero" if name == "BigWheel" else "small" if name in SMALL else "normal", "most": int(most)}
for name in ("BigWheel", "GhostHall", "BumperHall"):
    pieces[name]["square"] = True
json.dump(pieces, open(HERE / "themepark.json", "w", encoding="utf-8", newline="\n"), indent=1)
pixels = {PICTURE: [1280, 720]}
for half in ("ride_sheet", "stall_sheet"):                   # the two halves of the park know which picture each model is built after
    if (HERE / f"{half}.py").exists():
        half = __import__(half)
        sheet.update(half.models(sheet))
        pixels[half.SHEET] = [1280, 720]
json.dump({"picture": PICTURE, "pixels": pixels, "models": sheet}, open(HERE / "sheet.json", "w", encoding="utf-8", newline="\n"), indent=1)
print(len(pieces), "pieces")
