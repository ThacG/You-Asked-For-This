"""Binding sizes, limits, collision boxes, moving parts and free openings of the jungle in Blender coordinates: front -Y, up +Z, studs.
Writes jungle.json (read by scripts/open_pieces.py) and sheet.json (for the modeller and the quality gate). The table is "Jungle in detail"
of docs/plans/MORE_WORDS.md. A box is [x, y, z, w, d, h, tilt around X], x, y, z its middle. A tilt above 0 lifts its back."""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET, WIDE = "Concept_Jungle_Models1.png", "Concept_Jungle_A.png"
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour, piece of the sheet, turn it is seen at there
rows = """
SlothTemple 74 64 48 20000 Fixed Stone 8D7E66 5 2 300 196 -18
KapokTree 34 34 58 8000 Tall Wood 8E6B47 285 0 545 190 0
CanopyTree 24 25 49 1900 Tall Wood 8E6B47 575 30 672 250 0
TreeDeck 18 18 5 3000 Firm Wood 7F5638 572 0 805 200 10
RopeBridgePart 7 8 5 1000 Fixed Cloth C0924B 815 12 1100 195 55
BridgePlank 6.2 1.7 .4 200 Light Wood 7F5638 860 95 1070 165 30
VineBough 14 22 8.2 2000 Light Wood 8E6B47 285 0 545 190 60
Vine 1.6 1.6 24 800 Light Wood 75703A 1140 0 1230 205 0
GorgeTrunk 16 52 15 3000 Fixed Wood 8E6B47 8 208 290 360 56
SnapPlant 10 10 9 1000 Fixed Plant 3F8A2E 545 222 760 372 -35
SnapJawTop 7 7 3.6 900 Fixed Plastic A3B32E 355 205 478 290 -52
SnapJawLow 7 7 3.4 1100 Fixed Plastic A3B32E 360 265 500 330 -52
BananaPlant 11 11 14 1500 Light Wood 3F8A2E 785 195 1025 365 0
GiantLeaves 9 9 7 1000 Light Plant 3F8A2E 1040 208 1272 365 0
TempleBoulder 12 12 12 1500 Fixed Stone 8D7E66 42 370 240 528 0
IdolStand 5 5 5 1500 Fixed Stone 8D7E66 285 398 520 525 25
IdolPlate 3.4 3.4 .5 300 Fixed Stone A5694A 350 398 465 442 25
GoldenSloth 2.4 1.6 1.8 3000 Light Metal D9A02C 548 385 758 530 20
BrokenColumn 7 7 12 1500 Firm Stone 8D7E66 800 372 905 525 12
TempleWall 16 4 9 1500 Firm Stone 8D7E66 885 410 1052 522 12
FlameBowl 4 4 8 800 Firm Stone 8D7E66 1100 360 1215 532 0
WaterfallCliff 38 16 34 8000 Fixed Stone 84776B 5 532 290 710 0
RopeLadder 3 1 20 500 Fixed Wood 7F5638 345 535 428 710 0
LostJeep 9 15 9 3000 Firm Metal 77713F 472 545 752 710 38
HammockCamp 14 7 9 3000 Firm Wood 7F5638 770 538 1040 700 8
FernRock 9 8 6 1500 Firm Stone 84776B 1045 540 1275 710 0
Parrot 1.6 3.2 1.9 1500 Light Plastic D22F26 435 42 515 112 -60
ParrotWingL 2.6 1.6 .5 400 Light Plastic D22F26 435 42 515 112 -60
ParrotWingR 2.6 1.6 .5 400 Light Plastic D22F26 435 42 515 112 -60
TieParrot 2 3 3.4 1500 Light Plastic D22F26 435 42 515 112 -25
TieParrotWingL 1.2 2 2 400 Light Plastic D22F26 435 42 515 112 -25
TieParrotWingR 1.2 2 2 400 Light Plastic D22F26 435 42 515 112 -25
BreakSloth 4 4 4 1500 Light Cloth 9B7F58 120 42 245 112 -15
BreakSlothArm 1 2.6 1 400 Light Cloth 9B7F58 120 42 245 112 -15
"""
# --- the temple: the script of the model uses these numbers too
FLOOR, TOP, RAMP0, RAMP1, BACK = 4.0, 10.4, -2.0, 14.0, 26.4          # floor of the mouth, of the boulder's place, start and end of the ramp
NICHES = [(.4, 5.4), (8.0, 13.0)]                                      # along y, on both sides of the ramp
DEEP, HIGH = 12.0, 8.2                                                 # how far a niche reaches, how high it is
TIERS = [(35.0, -20.0, 31.4, 0, 6.5), (30.5, -15.0, 30.2, 6.5, 13), (26.0, -10.0, 29.0, 13, 19.5), (21.5, -5.0, 27.8, 19.5, 26), (16.5, 0, 25.0, 26, 32), (12.5, 4.0, 22.5, 32, 37)]
HOUSE = (8.4, 7.0, 19.5, 37, 46.4)


def slope(y):
    return FLOOR + (TOP - FLOOR) * min(1, max(0, (y - RAMP0) / (RAMP1 - RAMP0)))


def ramp(x, w, y0, z0, y1, z1, t=2.0):
    a = math.atan2(z1 - z0, y1 - y0)
    return [x, (y0 + y1) / 2 + math.sin(a) * t / 2, (z0 + z1) / 2 - math.cos(a) * t / 2, w, math.hypot(y1 - y0, z1 - z0), t, round(math.degrees(a), 2)]


def box(x0, x1, y0, y1, z0, z1):
    return [(x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0]


def both(x0, x1, *r):
    return [box(x0, x1, *r), box(-x1, -x0, *r)]


def temple():
    out = [ramp(0, 15, -32, 0, -23, FLOOR), box(-15, 15, -23, RAMP0, 0, FLOOR), ramp(0, 14.4, RAMP0, FLOOR, RAMP1, TOP, 4), box(-7.4, 7.4, RAMP1, BACK + 1, 0, TOP)]
    out += both(7.5, 10.1, -32, -22.5, 0, 4.6)                                              # cheeks of the stairs
    out += both(15.5, 23.5, -27, -19.5, 0, 8.6)                                             # the two blocks with the spirals
    out += both(7.3, 15, -24.5, -14.2, FLOOR, 17) + [box(-13, 13, -24.5, -10, 17.4, 32)]    # the head, beside and above the mouth
    for w, y0, y1, z0, z1 in TIERS[:4]:
        out += both(14.8, w, y0, y1, z0, z1)
    out += both(7.3, 14.8, BACK - 11.4 + .2, 28, 0, 24)                                     # beside the boulder
    out += both(7.3, 14.8, NICHES[0][1], NICHES[1][0], 0, 24) + both(7.3, 14.8, RAMP0 + .2, NICHES[0][0], 0, 24)
    for a, b in NICHES:
        f = slope((a + b) / 2)
        out += both(7.3, 14.8, a, b, 0, f) + both(DEEP, 14.8, a, b, f, f + HIGH) + both(7.3, 14.8, a, b, f + HIGH, 24)
    out += [box(-14.8, 14.8, BACK + .1, 27.8, 0, 26), box(-14.8, 14.8, RAMP0, 27.8, 23.6, 26), box(-14.8, 14.8, -14.2, RAMP0, 17.4, 21)]
    out += both(7.3, 14.8, -14.2, RAMP0, 13.2, 17.4)
    for w, y0, y1, z0, z1 in TIERS[4:] + [HOUSE]:
        out.append(box(-w, w, y0, y1, z0, z1))
    return out


def deck():
    """Eight flat pieces round the trunk, railings where no gap is."""
    out = []
    for i in range(4):
        out.append([0, [-6.5, 6.5][i], 1.85, 12.6, 4.4, .6] if i < 2 else [[-6.5, 6.5][i - 2], 0, 1.85, 4.4, 8.8, .6])
    for sx in S:
        for sy in S:
            out.append([sx * 6.9, sy * 5.2, 1.85, 2.6, 2.4, .6])
    at_ = lambda t: (8.5 * math.sin(math.radians(t)), -8.5 * math.cos(math.radians(t)))
    for t in [20 + 17.5 * i for i in range(8)]:
        for s in S:
            (x0, y0), (x1, y1) = at_(s * t), at_(s * (t + 17.5))
            out.append([(x0 + x1) / 2, (y0 + y1) / 2, 3.6, max(.5, abs(x1 - x0)), max(.5, abs(y1 - y0)), 2.8])
    return out


BOX = {
    "SlothTemple": temple(),
    "KapokTree": [[0, 0, 15, 7.6, 7.6, 30], [0, 0, 3.5, 15, 9, 7], [0, 0, 3.5, 9, 15, 7], [0, 0, 1.2, 24, 8, 2.4], [0, 0, 1.2, 8, 24, 2.4], [0, 0, 38, 8, 8, 16]],
    "CanopyTree": [[0, 0, 12, 3.4, 3.4, 24]],
    "TreeDeck": deck(),
    "RopeBridgePart": [[s * 3.35, 0, 2.6, .3, 8, 5] for s in S],
    "BridgePlank": [[0, 0, .2, 6.2, 1.7, .4]],
    "GorgeTrunk": [[0, 0, .55, 12, 51, 1.1], [0, 0, 11.9, 9.4, 51, 2.6]] + [[s * 6.1, 0, 5.6, 2.8, 51, 11.2] for s in S],
    "SnapPlant": [[0, .4, 1.0, 6.4, 6.4, 2.0]],
    "BananaPlant": [[0, 0, 3.6, 2.2, 2.2, 7.2]],
    "GiantLeaves": [[0, .2, 2.4, 2.6, 2.4, 4.8]],
    "TempleBoulder": [[0, 0, 0, 11.4, 7, 7], [0, 0, 0, 7, 11.4, 7], [0, 0, 0, 7, 7, 11.4], [0, 0, 0, 9.2, 9.2, 9.2]],
    "IdolStand": [[0, 0, .6, 5, 5, 1.2], [0, 0, 2.3, 4.4, 4.4, 4.6]],
    "GoldenSloth": [[0, 0, .85, 2.4, 1.5, 1.7]],
    "BrokenColumn": [[-.3, .2, .8, 5, 5, 1.6], [-.3, .2, 6.2, 3.4, 3.4, 11]],
    "TempleWall": [[-1.2, .2, 3.9, 12.4, 2.4, 7.8], [6.4, .2, 2.4, 3, 2.4, 4.8]],
    "FlameBowl": [[0, 0, 3, 2.2, 2.2, 6], [0, 0, 7, 3.9, 3.9, 1.9]],
    "WaterfallCliff": [[-13, .8, 15, 12, 13, 30], [13, .8, 13, 12, 13, 26], [0, 3.4, 13.8, 14.4, 8.6, 27.6], [-9, -6, 2, 8, 4, 4], [10, -6, 2, 8, 4, 4]],
    "RopeLadder": [],
    "LostJeep": [[0, -4.6, 2.9, 7.4, 5.4, 4], [0, 2.6, 2.4, 7.6, 9, 3], [0, -1.6, 5.9, 6.4, .5, 2.6]],
    "HammockCamp": [[-5.6, .6, 4.4, 1.2, 1.2, 8.8], [3.4, 1.9, 4.4, 1.2, 1.2, 8.8], [-1.2, 1.2, 2.6, 6, 2, 1.4], [5, -.9, 1.6, 3.6, 3.6, 3.2]],
    "FernRock": [[0, .3, 1.5, 7, 5.6, 3]],
}
# parts of their own: where their origin sits, see the scripts of the models
HINGE = [0, 3.1, 4.9]
MOVING = {
    "RopeBridgePart": [("BridgePlank", [0, y, .32], 0) for y in (-3, -1, 1, 3)],
    "SnapPlant": [("SnapJawTop", HINGE, 0), ("SnapJawLow", HINGE, 0)],
    "IdolStand": [("IdolPlate", [0, 0, 4.5], 0)],
    "Parrot": [("ParrotWingL", [.36, -.15, 1.15], 0), ("ParrotWingR", [-.36, -.15, 1.15], 0)],
    "TieParrot": [("TieParrotWingL", [.62, .1, 2.05], 0), ("TieParrotWingR", [-.62, .1, 2.05], 0)],
    "BreakSloth": [("BreakSlothArm", [-1.05, -.25, 2.45], 0)],
}
HANGS = ("RopeBridgePart", "BridgePlank", "VineBough", "Vine", "SnapJawTop", "SnapJawLow", "TempleBoulder", "IdolPlate", "TreeDeck", "RopeLadder", "ParrotWingL", "ParrotWingR", "TieParrotWingL", "TieParrotWingR", "BreakSlothArm")
CENTRED = ("VineBough", "Vine", "SnapJawTop", "SnapJawLow", "TempleBoulder", "ParrotWingL", "ParrotWingR", "TieParrotWingL", "TieParrotWingR", "BreakSlothArm")      # their origin is not at the foot
MORE = {**{n: {"over": 3.6} for n in ("SnapJawTop", "SnapJawLow")}, **{n: {"over": 1.5} for n in ("ParrotWingL", "ParrotWingR", "BreakSlothArm")}, "SnapPlant": {"over": 1.3}, **{n: {"over": .85} for n in ("SlothTemple", "BrokenColumn", "TempleWall", "WaterfallCliff", "HammockCamp", "Parrot", "TieParrot")}}      # the origin is a hinge at their edge
PICTURE = {n: WIDE for n in ("CanopyTree", "Parrot", "ParrotWingL", "ParrotWingR", "TieParrot", "TieParrotWingL", "TieParrotWingR")}
# what has to stay empty, measured in the finished mesh by go.py --audit: (x0, x1), (y0, y1), (z0, z1)
FREE = {
    "SlothTemple": [((-7, 7), (-32, RAMP0), (FLOOR + .1, FLOOR + 12)), ((-14, 14), (-13.6, RAMP0 - .4), (FLOOR + .1, 12.8))]
    + [((-7, 7), (RAMP0 + 2 * i, RAMP0 + 2 * i + 2), (slope(RAMP0 + 2 * i + 2) + .12, slope(RAMP0 + 2 * i) + 12)) for i in range(8)] + [((-6.9, 6.9), (RAMP1, 26), (TOP + .12, TOP + 12.4))]
    + [b for a, c in NICHES for s in S for b in [(tuple(sorted((s * 7.3, s * (DEEP - .2)))), (a + .2, c - .2), (slope((a + c) / 2) + .12, slope((a + c) / 2) + 7))]],
    "GorgeTrunk": [((-4.5, 4.5), (-27, 27), (1.15, 10.15))],
    "TreeDeck": [((-2.8, 2.8), (-2.8, 2.8), (0, 5)), ((-2.2, 2.2), (-9.2, -4.4), (2.25, 5)), ((-2.2, 2.2), (4.4, 9.2), (2.25, 5))],
    "RopeBridgePart": [((-3, 3), (-4, 4), (.75, 5))],
}
made, book = {}, {}
for line in rows.strip().splitlines():
    n, w, d, h, most, weight, material, colour, *px, turn = line.split()
    made[n] = dict(size=[float(w), float(d), float(h)], solid=[[round(v, 2) for v in b] for b in BOX.get(n, [])], weight=weight, material=material, colour=colour, hides=False)
    if n in MOVING:
        made[n]["moving"] = [dict(name=part, at=at, turn=t) for part, at, t in MOVING[n]]
    book[n] = {"class": "hero" if n == "SlothTemple" else "normal", "most": int(most), "px": [int(v) for v in px], "turn": int(turn), **({"picture": PICTURE[n]} if n in PICTURE else {}),
               **({"hangs": True} if n in HANGS else {}), **({"swims": True} if n in CENTRED else {}), **MORE.get(n, {})}
if __name__ == "__main__":
    (HERE / "jungle.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
    (HERE / "sheet.json").write_text(json.dumps({"picture": SHEET, "pixels": {SHEET: [1280, 720], WIDE: [1280, 720]}, "models": book}, indent=1) + "\n", encoding="utf-8")
