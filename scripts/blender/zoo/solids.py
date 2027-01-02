"""Binding sizes, limits, collision boxes and moving parts of the zoo in Blender coordinates: front -Y, up +Z, studs.
Writes zoo.json (read by scripts/open_pieces.py) and sheet.json (for the modeller and the quality gate). The table is "Zoo in detail" of
docs/plans/MORE_WORDS.md. A box is [x, y, z, w, d, h, tilt around X, tilt around Y], x, y, z its middle.
The map only relies on what is in here: src/run/shared/Zoo.luau and src/run/server/Open/Park.luau put the pieces down by these numbers."""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET, WIDE = "Concept_Zoo_Models1.png", "Concept_Zoo_A.png"
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour, piece of the picture, turn it is seen at there
rows = """
ZooAviary 64 64 48 20000 Fixed Glass 3E6B52 28 2 292 206 8
ZooGate 26 3 16 3000 Fixed Metal 3E6B52 312 24 556 206 0
StoneElephant 9 8 13 3000 Fixed Stone 9A968C 596 6 768 210 -55
ZooBooth 10 10 14 3000 Firm Wood B5483A 840 8 1020 212 0
LookoutTower 14 14 33 8000 Fixed Wood 8A6540 1062 6 1256 212 24
Hippo 16 24 13 8000 Fixed Plastic 8C7C88 48 228 250 390 -52
HippoJaw 11 11 5 3000 Fixed Plastic 8C7C88 156 228 250 320 -52
ZooGiraffe 8 16 14 5000 Fixed Plastic D9A24A 328 200 436 392 -40
GiraffeNeck 5 9 17 3000 Fixed Plastic D9A24A 372 200 436 310 -40
ZooFlamingo 3 4 8 3000 Light Plastic F08CA0 600 216 704 392 68
ZooMeerkat 2 2 5 3000 Light Plastic C99A62 798 226 896 390 -25
SleepingLion 12 9 6 5000 Fixed Plastic D9A24A 990 262 1266 384 0
LionHead 5 5 5 3000 Fixed Plastic A8622C 990 262 1110 380 -10
LionCave 30 20 16 8000 Fixed Stone 8E8C88 0 410 244 544 0
MeerkatMound 20 16 7 3000 Fixed Stone C9A06A 1042 426 1276 544 0
ReptileHouse 34 14 13 8000 Fixed Wood 5E7A4A 246 404 530 544 0
MonkeyHut 24 18 18 7500 Fixed Wood 8A6540 532 394 806 544 14
MonkeyTyre 4 1.4 12.4 500 Light Plastic 2E2E32 728 444 772 524 20
IceRock 24 16 12 5000 Fixed Stone CFE6EE 806 394 1040 544 0
ZooEngine 6 14 9 8000 Fixed Metal B5342C 28 548 242 712 58
ZooWagon 6 11 5 3000 Fixed Metal 2F7F5C 284 584 520 706 62
CageGateLeaf 7 2 11 1500 Fixed Metal 3A4A44 548 576 806 698 12
GateLever 3 3 2.6 1200 Fixed Metal F2B92C 856 560 1008 710 52
GateLeverArm 1 1 4 300 Light Metal F2B92C 926 556 996 640 52
FeedBucketFruit 2.6 2.6 2.6 1500 Light Metal D9503F 1096 556 1232 710 0
FeedBucketFish 2.6 2.6 2.6 1500 Light Metal 7FA9C0 1096 556 1232 710 0
FeedBucketLeaves 2.6 2.6 2.6 1500 Light Metal 6FA83C 1096 556 1232 710 0
ZooWall 16 2 8 1500 Fixed Stone 9A968C 60 170 360 330 20
ZooWallHalf 8 2 8 900 Fixed Stone 9A968C 60 170 360 330 20
ZooStaffDoor 8 2 10 1200 Fixed Stone 9A968C 1040 0 1260 160 25
ZooTrack 9 10 .6 600 Fixed Metal 6A6058 430 560 960 660 30
HabitatSign 6 2 6 1500 Firm Wood 8A6540 300 510 415 670 20
ZooTrough 5 4 6 1500 Firm Metal 9B9C9A 1100 112 1170 160 30
TroughFruit 5 4 2.7 1800 Light Plastic D9503F 1040 88 1110 140 30
TroughFish 5 4 2.7 2200 Light Plastic 7FA9C0 1100 112 1170 160 30
TroughLeaves 5 4 2.7 1800 Light Plastic 6FA83C 1050 84 1092 110 30
"""
FROM_A = ("ZooTrough", "TroughFruit", "TroughFish", "TroughLeaves", "ZooWall", "ZooWallHalf", "ZooStaffDoor", "ZooTrack", "HabitatSign")


def st(x, y, z, w, h, d, tx=0, tz=0):
    """From Studio axes (front +Z, up +Y) to the ones of Blender."""
    return [x, -z, y, w, d, h] + ([tx, -tz] if tx or tz else [])


def aviary():
    """A round wall out of straight boxes, an opening of 16 in the middle of each side, and the tree."""
    out = [st(0, 15, 0, 5, 30, 5)]
    for a in S:
        for b in S:
            out += [st(a * 31, 15, b * 14, 2, 30, 12), st(a * 14, 15, b * 31, 12, 30, 2)]
            for p, q in ((29.5, 21.5), (26.5, 24.5), (24.5, 26.5), (21.5, 29.5)):
                out.append(st(a * p, 15, b * q, 3, 30, 3))
    return out


def tower():
    """Four flights round the inside, 6 up each, landings in the corners, and a floor at 24 with a hole over the last flight."""
    angle = math.degrees(math.atan2(6, 7))
    long, thick = math.hypot(6, 7), .6
    drop = thick / 2 / math.cos(math.radians(angle))
    out = [st(a * 6.5, 15, b * 6.5, 1, 30, 1) for a in S for b in S] + [st(0, 31.5, 0, 14, 3, 14)]       # six studs above the deck, so that people fit
    flights = [(5.25, 0, angle, 0), (0, -5.25, 0, -angle), (-5.25, 0, -angle, 0), (0, 5.25, 0, angle)]
    for i, (x, z, tx, tz) in enumerate(flights):
        out.append(st(x, 6 * i + 3 - drop, z, 3.5 if tx else long, thick, long if tx else 3.5, tx, tz))
    for i, (a, b) in enumerate(((1, -1), (-1, -1), (-1, 1), (1, 1))):
        out.append(st(a * 5.25, 6 * i + 5.7, b * 5.25, 3.5, .6, 3.5))
    out += [st(1.75, 23.7, -1.75, 10.5, .6, 10.5), st(-5.25, 23.7, -4.5, 3.5, .6, 5)]
    out += [st(0, 25.5, -6.8, 13, 3, .4), st(-6.8, 25.5, -4.5, .4, 3, 5)]                       # rails where the giraffe does not come
    return out


def reptiles():
    """One dark room behind an opening of 16. Its back wall is the one to stand against."""
    return [st(0, 6.5, -6.5, 34, 13, 1), st(-16.5, 6.5, 0, 1, 13, 14), st(16.5, 6.5, 0, 1, 13, 14), st(-12.5, 6.5, 6.5, 9, 13, 1), st(12.5, 6.5, 6.5, 9, 13, 1), st(0, 12.5, 0, 34, 1, 14)]


BOX = {
    "ZooAviary": aviary(),
    "ZooGate": [st(a * 11.5, 8, 0, 3, 16, 3) for a in S] + [st(0, 14, 0, 20, 3, 1)],
    "StoneElephant": [st(0, 1, 0, 9, 2, 8), st(0, 7.5, 0, 7, 11, 7)],
    "ZooBooth": [st(0, 6, 0, 9, 12, 9)],
    "LookoutTower": tower(),
    "Hippo": [st(0, 6.5, -4, 15, 13, 16), st(0, .4, 8, 11, .8, 8)],                         # the body, and the lower jaw somebody stands on
    "ZooGiraffe": [st(0, 7, 0, 7, 14, 13)],
    "SleepingLion": [st(0, 2.5, 0, 11, 5, 8)],
    "LionCave": [st(0, 8, -7, 30, 16, 6), st(-12, 8, 3, 6, 16, 14), st(12, 8, 3, 6, 16, 14), st(0, 14, 2, 18, 4, 12)],
    "MeerkatMound": [st(0, 1.5, 0, 20, 3, 16), st(0, 4.5, 0, 12, 4, 10)],
    "ReptileHouse": reptiles(),
    "MonkeyHut": [st(0, 9, 0, 22, 18, 16)],
    "IceRock": [st(0, 5, -3, 24, 10, 10), st(-7, 9, -3, 10, 6, 10)],
    "GateLever": [st(0, 1, 0, 2.4, 2, 2.4)],
    "HabitatSign": [st(0, 3, 0, 5.6, 6, 1)],
    "ZooWall": [st(0, 4, 0, 16, 8, 2)],
    "ZooWallHalf": [st(0, 4, 0, 8, 8, 2)],
    "ZooStaffDoor": [st(a * 3.5, 4.5, 0, 1, 9, 2) for a in S] + [st(0, 9.4, 0, 8, 1.2, 2)],
}
# One box for the planner, where people can walk into the model.
BLOCK = {"LookoutTower": st(0, 16.5, 0, 14, 33, 14), "Hippo": st(0, 6.5, 0, 15, 13, 24), "LionCave": st(0, 8, 0, 30, 16, 20), "MeerkatMound": st(0, 3.5, 0, 20, 7, 16), "IceRock": st(0, 6, 0, 24, 12, 16)}
# Where the parts with a life of their own are on the model they belong to, in Studio axes as in ZooController: the hinge, the turn around X in
# radians (the pose of the pictures) and the way from the hinge to the origin of the part.
HINGES = {"HippoJaw": ("Hippo", (0, 5, 4), -.95, (0, 0, 5.5)), "GiraffeNeck": ("ZooGiraffe", (0, 13, 5), .35, (0, 0, 0)), "LionHead": ("SleepingLion", (4, 3, 3), 0, (0, -2.5, 1.5)),
          "MonkeyTyre": ("MonkeyHut", (0, 13, 9), 0, (0, -12, 0)), "GateLeverArm": ("GateLever", (0, 2, 0), .6, (0, 0, 0)), "TroughFruit": ("ZooTrough", (0, 0, 0), 0, (0, 0, 0))}
SQUARE = ("ZooAviary",)
FEED = ("TroughFruit", "TroughFish", "TroughLeaves")                       # lies in a trough, see ZooBuild
HANGS = (*HINGES, "ZooFlamingo", *FEED)
# what has to stay empty, measured in the finished mesh by go.py --audit: (x0, x1), (y0, y1), (z0, z1) in Blender axes
FREE = {"LionCave": [((-8.3, 8.3), (-8, 3.5), (.9, 9)), ((-7.5, 7.5), (-11, 3.5), (.9, 8.5)), ((-5, 5), (-9, 2), (.9, 9.8))], "ReptileHouse": [((-7.5, 7.5), (-7.6, 5.3), (.3, 6.3)), ((-4.6, 4.6), (-7.6, 5), (.3, 9)), ((-15.7, 15.7), (-5.4, 5), (.3, 9))],
        "LookoutTower": [((3.9, 5.1), (-7.6, -4), (1, 6.5)), ((-5.9, 5.9), (-5.9, 5.9), (24.3, 28.5))], "ZooGate": [((-8.7, 8.7), (-3, 3), (.1, 12.3))], "ZooStaffDoor": [((-2.9, 2.9), (-1.5, 1.5), (.1, 8.6))],
        "Hippo": [((-4.4, 4.4), (-10.6, -4.6), (1.3, 7)), ((-2, 2), (-13, -4.6), (1.5, 7))],
        "ZooAviary": [((-7.8, 7.8), (-32, -23), (.3, 11)), ((-7.8, 7.8), (23, 32), (.3, 11)), ((-32, -23), (-7.8, 7.8), (.3, 11)), ((23, 32), (-7.8, 7.8), (.3, 11)), ((-17, 17), (-17, -6.5), (.3, 12)), ((-17, 17), (6.5, 17), (.3, 12))]}

made, book = {}, {}
for line in rows.strip().splitlines():
    n, w, d, h, most, weight, material, colour, *px, turn = line.split()
    made[n] = dict(size=[float(w), float(d), float(h)], solid=[[round(v, 2) for v in b] for b in BOX.get(n, [])], weight=weight, material=material, colour=colour, hides=False)
    if n in BLOCK:
        made[n]["block"] = BLOCK[n]
    if n in SQUARE:
        made[n]["square"] = True
    book[n] = {"class": "hero" if n == "ZooAviary" else "normal", "most": int(most), "px": [int(v) for v in px], "turn": int(turn), **({"picture": WIDE} if n in FROM_A else {}),
               **({"hangs": True, "swims": n not in FEED} if n in HANGS else {})}
if __name__ == "__main__":
    (HERE / "zoo.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
    (HERE / "sheet.json").write_text(json.dumps({"picture": SHEET, "pixels": {SHEET: [1280, 720], WIDE: [1280, 720]}, "models": book}, indent=1) + "\n", encoding="utf-8")
