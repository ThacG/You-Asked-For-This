"""Binding sizes, limits, collision boxes and moving parts of the swimming pool in Blender coordinates: front -Y, up +Z, studs. Writes pool.json
(read by scripts/open_pieces.py) and sheet.json (for the modeller and the quality gate). The table is "Swimming pool in detail" of
docs/plans/MORE_WORDS.md. A box is [x, y, z, w, d, h, tilt around X, tilt around Y] with x, y, z its middle."""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET = "Concept_Pool_Models1.png"
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour, piece of the sheet, turn it is seen at there
rows = """
DivingTower 22 18 46 20000 Fixed Stone E6DCC4 32 5 228 240 60
TowerTop 10 11 10 3000 Firm Metal 8FB8A0 92 5 220 72 60
SlideCurve 16 16 8 3000 Fixed Plastic E8B930 250 25 412 240 0
SlideStraight 7 16 5 3000 Fixed Plastic E8B930 455 40 645 238 40
SlidePost 2 2 12 400 Fixed Metal 55585C 255 95 345 232 0
LifeguardChair 6 7 13 3000 Firm Wood F2EBDA 655 8 798 238 25
BathPlug 9 9 4 3000 Fixed Plastic 3A3634 845 95 995 220 0
PlugChain 2 7 3 800 Fixed Metal 9A7B45 910 95 1030 238 0
WaveMachine 20 9 14 8000 Fixed Metal A08A55 1052 15 1265 232 20
WaveWheel 1.6 9 9 1500 Fixed Metal C4504A 1180 55 1262 190 20
WaveBell 2.4 2.4 3.4 500 Fixed Metal C4504A 1068 50 1106 95 20
PoolLockers 10 3 9 3000 Tall Metal E07060 12 265 226 460 -15
LockerLeaf 2.3 .4 7.6 300 Light Metal E07060 165 275 225 440 -15
PoolBench 9 3 2.4 3000 Firm Wood C08A4E 245 305 460 455 -25
TowelRail 7 2 6 3000 Light Metal 9AA0A2 462 285 638 455 -15
ShowerColumn 4 4 10 3000 Firm Stone E6DCC4 665 250 820 462 0
SaunaHut 18 16 12 8000 Firm Wood B9763F 835 255 1042 458 -30
SaunaStove 5 4 5 3000 Firm Metal 5E4A42 1078 248 1262 458 -15
IceKiosk 14 9 12 8000 Firm Wood 8FB8A0 12 488 265 698 -15
SwimRing 5 5 1.4 1000 Light Plastic D2564C 270 500 436 688 0
RubberDuck 14 16 13 8000 Fixed Plastic F2C02E 452 490 632 695 45
TiledColumn 4 4 17 1500 Firm Stone E6DCC4 692 482 802 695 0
PoolLadder 3 2 8 800 Fixed Metal A9ADAE 860 492 1022 705 -35
TubPalm 10 10 15 3000 Firm Plant 5E9A4A 1056 465 1272 705 0
"""


def tower():
    """The boards hang over the water, which is in front. Behind them two lanes of stairs: up to the right at the very back, up to the left
    in the lane before it, up to the right again. Every flight climbs 12. Players walk on all of this."""
    out = [[0, -.6, 18, 5, 4.4, 36]]                                        # the shaft the boards come out of
    for i, lane in enumerate((7, 3.4, 7)):                                  # flights, as slopes, between landings at x = +-9
        up = 1 if i % 2 == 0 else -1
        long, tilt = math.hypot(14, 12), math.degrees(math.atan2(12, 14))
        out.append([0, lane, 12 * i + 6 - .5, long, 3.4, .9, 0, -up * tilt])
    for i, s in enumerate((1, -1, 1)):                                      # a landing joins both lanes and leads forward past the shaft
        top = 12 * (i + 1)
        out += [[s * 9, 3.6, top - .4, 4, 10.4, .8], [s * 5.6, -3.4, top - .4, 10.8, 4, .8]]
    for i in range(2):
        out.append([0, -6, 12 * (i + 1) - .4, 7, 6, .8])                   # the lower two boards
    return out


def chute():
    """A straight piece: the way down lies 1 over its foot, 6 wide, between two sides."""
    return [[0, 0, .5, 7, 16, 1]] + [[s * 3.25, 0, 2.5, .5, 16, 5] for s in S]


def hut():
    """Open in front. A bench for four along the back, and the stove stands in the front left corner as a model of its own."""
    return [[0, 7.5, 5, 18, 1, 10], [-8.5, 0, 5, 1, 16, 10], [8.5, 0, 5, 1, 16, 10], [0, 0, 11, 18, 16, 2], [0, 5, 1.1, 16, 4, 2.2]]


BOX = {
    "DivingTower": tower(),
    "TowerTop": [[0, -4, -.4, 7, 11, .8]] + [[s * 3.3, -2, 1.8, .3, 7, 3.6] for s in S],
    "SlideStraight": chute(),
    "SlideCurve": [[0, 0, 2, 16, 16, 4]],
    "SlidePost": [[0, 0, 6, 1.4, 1.4, 12]],
    "LifeguardChair": [[0, .4, 3.4, 5.4, 5.6, 6.8], [0, 3, 8.6, 5, .6, 3.6]],
    "BathPlug": [[0, 0, 1, 9, 9, 2]],
    "WaveMachine": [[0, 0, 1.2, 20, 9, 2.4], [-.5, .4, 6, 10, 7, 7.2], [7.6, 0, 7.4, 2, 2, 10], [-7.6, 1, 6.6, 2.4, 2.4, 8.4]],
    "PoolLockers": [[0, 0, 4.5, 10, 3, 9]],
    "PoolBench": [[0, -.3, .9, 9, 2.2, 1.8]],
    "TowelRail": [[0, 0, 3, 7, 1, 6]],
    "ShowerColumn": [[0, 0, 5, 2.2, 2.2, 10], [0, 0, .3, 4, 4, .6]],
    "SaunaHut": hut(),
    "SaunaStove": [[-.6, 0, 2, 3.4, 3.4, 4], [1.9, -.8, .9, 1.4, 1.6, 1.8]],
    "IceKiosk": [[0, .6, 2, 13, 7, 4], [0, 3.6, 6.6, 13, 1, 5.2], [-6.2, .6, 6.6, .6, 7, 5.2], [6.2, .6, 6.6, .6, 7, 5.2], [0, 0, 10.6, 14, 9, 2.8]],
    "RubberDuck": [[0, 1, 3, 12, 13, 6]],
    "TiledColumn": [[0, 0, 8.5, 3.4, 3.4, 17]],
    "TubPalm": [[0, 0, 1.6, 6, 6, 3.2], [0, 0, 7, 1.6, 1.6, 8]],
}
# parts of their own, as name, where their origin sits on the whole model and how they are turned there
MOVING = {
    "DivingTower": [("TowerTop", [0, 0, 36], 0)],                           # its origin: the top of the highest board, over the middle of the tower
    "BathPlug": [("PlugChain", [0, 0, 2], 0)],                              # lies from the ring in the middle to the front
    "WaveMachine": [("WaveWheel", [8.9, 0, 6.4], 0), ("WaveBell", [-7.6, -1.8, 12.6], 0)],  # the wheel turns round X through its middle, the bell swings from its top
    "PoolLockers": [("LockerLeaf", [2.5, -1.5, .7], 0)],                    # hinge at its left edge, as seen from the front
}
HANGS = ("TowerTop", "WaveWheel", "WaveBell", "LockerLeaf", "PlugChain")
CENTRED = ("WaveWheel", "WaveBell", "TowerTop")                             # their origin is not at the foot
# what has to stay empty, measured in the finished mesh: (x0, x1), (y0, y1), (z0, z1)
FREE = {
    "DivingTower": [((-3.4, 3.4), (-9, -3.6), (12.1, 18)), ((-3.4, 3.4), (-9, -3.6), (24.1, 30))],
    "SlideStraight": [((-3, 3), (-8, 8), (1.05, 5))],
    "SaunaHut": [((-8, 8), (-8, 2.6), (.05, 9.6))],
    "LifeguardChair": [((-2, 2), (-2.4, 2.4), (6.9, 11))],
    "RubberDuck": [((-4, 4), (1, 7.5), (6.1, 12))],
}
# Where the way down enters and leaves a slide, as [x, y, height], and the way it runs there. The curve turns to the left as one slides,
# and there is only this one. Straight pieces are tilted by the map, the curve has its slope built in.
JOINTS = {
    "SlideStraight": {"in": [0, 8, 1], "out": [0, -8, 1]},
    "SlideCurve": {"in": [8, 4.5, 4], "out": [-4.5, -8, 1], "radius": 12.5},
}
made, book = {}, {}
for line in rows.strip().splitlines():
    n, w, d, h, most, weight, material, colour, *px, turn = line.split()
    made[n] = dict(size=[float(w), float(d), float(h)], solid=[[round(v, 2) for v in b] for b in BOX.get(n, [])], weight=weight, material=material, colour=colour, hides=False)
    if n in MOVING:
        made[n]["moving"] = [dict(name=part, at=at, turn=t) for part, at, t in MOVING[n]]
    book[n] = {"class": "hero" if n == "DivingTower" else "normal", "most": int(most), "px": [int(v) for v in px], "turn": int(turn),
               **({"hangs": True} if n in HANGS else {}), **({"swims": True} if n in CENTRED else {}), **({"joints": JOINTS[n]} if n in JOINTS else {}), **({"free": FREE[n]} if n in FREE else {})}
if __name__ == "__main__":
    (HERE / "pool.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
    (HERE / "sheet.json").write_text(json.dumps({"picture": SHEET, "pixels": {SHEET: [1280, 720]}, "models": book}, indent=1) + "\n", encoding="utf-8")
