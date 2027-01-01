"""Binding sizes, limits, collision boxes, moving parts and free openings of the swimming pool in Blender coordinates: front -Y, up +Z, studs.
Writes pool.json (read by scripts/open_pieces.py) and sheet.json (for the modeller and the quality gate). The table is "Swimming pool in
detail" of docs/plans/MORE_WORDS.md, the boxes are those the rules were tested with.
A box is [x, y, z, w, d, h, tilt around X, tilt around Y], x, y, z its middle."""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET, WIDE, DIVER = "Concept_Pool_Models1.png", "Concept_Pool_A.png", "Concept_PoolDiver.png"
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour, piece of the sheet, turn it is seen at there
rows = """
DivingTower 22 18 46 20000 Fixed Stone E6DCC4 32 2 228 238 35
TowerTop 10 11 10 3000 Firm Metal 8FB8A0 90 2 222 75 35
SlideCurve 16 16 8 3000 Fixed Plastic E8B930 250 22 414 240 35
SlideStraight 7 16 5 3000 Fixed Plastic E07060 455 40 645 240 35
SlidePost 2 2 12 400 Fixed Metal 55585C 290 95 322 232 20
LifeguardChair 6 7 13 3000 Firm Wood F2EBDA 655 5 798 240 -28
BathPlug 9 9 4 3000 Fixed Plastic 3A3634 842 92 1032 240 -20
PlugChain 2 7 3 3000 Fixed Metal 9A7B45 905 95 1032 240 -40
WaveMachine 20 9 14 8000 Fixed Metal A08A55 1050 15 1276 236 28
WaveWheel 1.6 9 9 3000 Fixed Metal C4504A 1182 58 1276 190 62
WaveBell 2.4 2.4 3.4 1000 Fixed Metal C4504A 1062 48 1115 98 0
PoolLockers 10 3 9 3000 Tall Metal E07060 12 265 228 460 -24
LockerLeaf 2.3 .4 7.6 800 Light Metal E07060 165 272 228 445 -20
PoolBench 9 3 2.4 3000 Firm Wood C08A4E 242 305 462 455 -22
TowelRail 7 2 6 3000 Light Metal 9AA0A2 460 282 638 455 -22
ShowerColumn 4 4 10 3000 Firm Stone E6DCC4 662 248 822 462 -25
SaunaHut 18 16 12 8000 Firm Wood B9763F 832 255 1045 460 -28
SaunaStove 5 4 5 3000 Firm Metal 5E4A42 1075 248 1266 460 -28
IceKiosk 14 9 12 8000 Firm Wood 8FB8A0 10 485 268 702 -25
SwimRing 5 5 1.4 1000 Light Plastic D2564C 268 498 438 692 0
RubberDuck 14 16 13 8000 Fixed Plastic F2C02E 448 488 635 700 38
TiledColumn 4 4 17 1500 Firm Stone E6DCC4 690 480 802 700 10
PoolLadder 3 2 8 800 Fixed Metal A9ADAE 858 490 1024 710 -35
TubPalm 10 10 15 3000 Firm Plant 5E9A4A 1048 465 1276 705 0
PoolArch 13.33 3.3 24 2000 Fixed Stone E6DCC4 868 12 988 128 12
PoolDiver 6.6 5 6.2 6500 Fixed Cloth 2C6F70 150 0 610 660 -20
"""
# --- the tower: the script of the model uses these numbers too
RUN, LANES, LEVELS = 7.0, (7.0, 3.4), (12.0, 24.0, 36.0)               # flights go from -RUN to RUN, along these two lanes
BOX = {
    "DivingTower": [[0, -.6, 18, 5, 4.4, 36], [0, 7, 5.5, 18.44, 3.4, .9, 0, -40.6], [0, 3.4, 17.5, 18.44, 3.4, .9, 0, 40.6], [0, 7, 29.5, 18.44, 3.4, .9, 0, -40.6],
                    [9, 3.6, 11.6, 4, 10.4, .8], [5.6, -3.4, 11.6, 10.8, 4, .8], [-9, 3.6, 23.6, 4, 10.4, .8], [-5.6, -3.4, 23.6, 10.8, 4, .8], [9, 3.6, 35.6, 4, 10.4, .8], [7.25, -3.4, 35.6, 7.5, 4, .8],
                    [0, -6, 11.6, 7, 6, .8], [0, -6, 23.6, 7, 6, .8], [10.55, 3.6, 17.6, .9, 2.4, 35.2], [-10.55, 3.6, 11.6, .9, 2.4, 23.2],
                    [-1, 7, 1.7, 4, 3, 3.4], [3, 7, 3.4, 4, 3, 6.8], [6, 7, 4.6, 2, 3, 9.2]],
    "TowerTop": [[0, -4, -.4, 7, 11, .8], [-3.3, -3.3, 1.8, .3, 9.4, 3.6], [3.3, .15, 1.8, .3, 2.6, 3.6], [3.3, -6.75, 1.8, .3, 2.5, 3.6]],      # open to its walkway
    "SlideCurve": [[0, 0, 2, 16, 16, 4]],
    "SlideStraight": [[0, 0, .5, 7, 16, 1]] + [[s * 3.25, 0, 2.5, .5, 16, 5] for s in S],
    "SlidePost": [[0, 0, 6, 1.4, 1.4, 12]],
    "LifeguardChair": [[0, .4, 3.4, 5.4, 5.6, 6.8], [0, 3, 8.6, 5, .6, 3.6]],
    "BathPlug": [[0, 0, 1, 9, 9, 2]],
    "WaveMachine": [[0, 0, 1.2, 20, 9, 2.4], [-.5, .4, 6, 10, 7, 7.2], [7.6, 0, 7.4, 2, 2, 10], [-7.6, 1, 6.6, 2.4, 2.4, 8.4]],
    "PoolLockers": [[0, 0, 4.5, 10, 3, 9]],
    "PoolBench": [[0, -.3, .9, 9, 2.2, 1.8]],
    "TowelRail": [[0, 0, 3, 7, 1, 6]],
    "ShowerColumn": [[0, 0, 5, 2.2, 2.2, 10], [0, 0, .3, 4, 4, .6]],
    "SaunaHut": [[0, 7.5, 5, 18, 1, 10]] + [[s * 8.5, 0, 5, 1, 16, 10] for s in S] + [[0, 0, 11, 18, 16, 2], [0, 5, 1.1, 16, 4, 2.2]],
    "SaunaStove": [[-.6, 0, 2, 3.4, 3.4, 4], [1.9, -.8, .9, 1.4, 1.6, 1.8]],
    "IceKiosk": [[0, .6, 2, 13, 7, 4], [0, 3.6, 6.6, 13, 1, 5.2]] + [[s * 6.2, .6, 6.6, .6, 7, 5.2] for s in S] + [[0, 0, 10.6, 14, 9, 2.8]],
    "RubberDuck": [[0, 1, 3, 12, 13, 6]],
    "TiledColumn": [[0, 0, 8.5, 3.4, 3.4, 17]],
    "PoolDiver": [[0, -.4, 2.4, 3, 3, 4.8]],
    "PoolArch": [[0, 0, 12, 13.33, 1.4, 24]],
    "TubPalm": [[0, 0, 1.6, 6, 6, 3.2], [0, 0, 7, 1.6, 1.6, 8]],
}
# parts of their own: where their origin sits, see the scripts of the models
MOVING = {
    "DivingTower": [("TowerTop", [0, 0, 36], 0)],
    "WaveMachine": [("WaveWheel", [8.9, 0, 6.4], 0), ("WaveBell", [-7.6, -1.8, 12.6], 0)],
    "PoolLockers": [("LockerLeaf", [2.5, -1.5, .7], 0)],
    "BathPlug": [("PlugChain", [0, 0, 2], 0)],
}
HANGS = ("PlugChain", "WaveBell", "WaveWheel", "TowerTop", "LockerLeaf", "SlideCurve", "SlideStraight")
CENTRED = ("WaveWheel", "WaveBell", "PlugChain", "TowerTop")                # their origin is not at the foot
MORE = {"PlugChain": {"over": 4.4}, "TowerTop": {"over": 4.6}, "LockerLeaf": {"over": 1.5}, "WaveMachine": {"over": .8}, "DivingTower": {"over": .6}, "SaunaHut": {"over": .95}, "SlideCurve": {"over": 1.9}, "RubberDuck": {"over": .8}}
PICTURE = {"PoolArch": WIDE, "PoolDiver": DIVER}
# what has to stay empty, measured in the finished mesh by go.py --audit: (x0, x1), (y0, y1), (z0, z1)
FREE = {
    "DivingTower": [((-RUN + i * 2, -RUN + i * 2 + 2), (5.75, 8.25), ((i + 1) * 12 / 7 + .2 + up, (i + 1) * 12 / 7 + 8 + up)) for up in (0, 24) for i in range(7)]
    + [((RUN - i * 2 - 2, RUN - i * 2), (2.15, 4.65), (12.2 + (i + 1) * 12 / 7, 20 + (i + 1) * 12 / 7)) for i in range(7)]
    + [(x, (-1, 8.2), (z + .15, z + 9)) for x, z in (((7.4, 10), 12), ((-10, -7.4), 24), ((7.4, 10), 36))]
    + [((3.5, 10.2), (-4.9, -1.8), (z + .15, z + 9)) for z in (12, 36)] + [((-10.2, -3.5), (-4.9, -1.8), (24.15, 33))]
    + [((-2.8, 2.8), (-9, -3.6), (z + .15, z + 8)) for z in (12, 24)],
    "TowerTop": [((-2.9, 2.9), (-9.5, 1.1), (.15, 6.5)), ((3.2, 4.5), (-5.3, -1.5), (.15, 6))],
    "SlideStraight": [((-2.6, 2.6), (-8, 8), (2, 6)), ((-1.5, 1.5), (-8, 8), (1.1, 6))],
    "LifeguardChair": [((-1.55, 1.55), (-1.9, 2.2), (6.95, 11))],
    "SaunaHut": [((-7.3, 7.3), (-7.3, 2.9), (.35, 8.9)), ((-7.5, 5.6), (3, 6.5), (2.35, 9.2))],
    "RubberDuck": [((-3.6, 3.6), (1.2, 4.6), (6.6, 12))],
}
made, book = {}, {}
for line in rows.strip().splitlines():
    n, w, d, h, most, weight, material, colour, *px, turn = line.split()
    made[n] = dict(size=[float(w), float(d), float(h)], solid=[[round(v, 2) for v in b] for b in BOX.get(n, [])], weight=weight, material=material, colour=colour, hides=False)
    if n in MOVING:
        made[n]["moving"] = [dict(name=part, at=at, turn=t) for part, at, t in MOVING[n]]
    book[n] = {"class": "hero" if n == "DivingTower" else "normal", "most": int(most), "px": [int(v) for v in px], "turn": int(turn), **({"picture": PICTURE[n]} if n in PICTURE else {}),
               **({"hangs": True} if n in HANGS else {}), **({"swims": True} if n in CENTRED else {}), **MORE.get(n, {})}
if __name__ == "__main__":
    (HERE / "pool.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
    (HERE / "sheet.json").write_text(json.dumps({"picture": SHEET, "pixels": {SHEET: [1280, 720], WIDE: [1280, 720], DIVER: [1280, 720]}, "models": book}, indent=1) + "\n", encoding="utf-8")
