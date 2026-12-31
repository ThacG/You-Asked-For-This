"""Binding dimensions and collider centres of the circus in Blender coordinates: front -Y, up +Z, studs. Writes circus.json and sheet.json."""
import json, math
from pathlib import Path

HERE = Path(__file__).parent
# name, width, depth, height, triangle limit, how it breaks, material, colour, crop of the sheet
rows = """
CircusTent 90 72 62 20000 Fixed Cloth B3322E 0 0 490 310
FerrisWheel 44 16 52 8000 Fixed Wood 8A5A34 465 10 725 310
Carousel 36 36 30 8000 Fixed Wood B3322E 745 25 1010 310
MirrorHall 34 24 28 8000 Fixed Wood A83A30 1025 65 1275 310
CircusGate 28 5 20 3000 Fixed Wood B3322E 5 335 190 505
CaravanRed 26 16 17 8000 Fixed Wood A8352C 195 325 350 505
CaravanGreen 26 16 17 8000 Fixed Wood 4C7A44 350 370 485 505
CaravanBlue 20 11 15 8000 Fixed Wood 3C5C96 485 370 620 505
CanStall 12 8 13 3000 Firm Wood B3322E 620 340 740 495
BearStall 12 8 13 3000 Firm Wood B3322E 740 340 855 495
CircusRing 34 34 2 3000 Fixed Wood B3322E 845 430 965 500
StandSection 18 12 12 3000 Firm Wood 8A5A34 965 360 1120 500
TrapezeTower 14 8 26 3000 Fixed Wood 8A5A34 1115 310 1275 510
PopcornWagon 10 6 10 3000 Firm Wood B3322E 5 535 135 705
CandyFlossCart 9 6 10 3000 Firm Wood E79AB4 140 545 260 705
StarCannon 7 11 8 3000 Fixed Metal 35589A 265 555 405 705
SpottedCar 13 7 9 3000 Firm Metal EFE0C8 400 550 555 700
BalloonCrate 5 5 12 1500 Light Wood A8743C 550 530 640 700
LightPost 3 3 12 1500 Tall Wood 7A5230 640 550 765 700
StripedFence 12 2 5 1500 Firm Wood C23A32 740 605 885 700
StrengthTower 6 6 16 1500 Tall Wood B3322E 890 525 975 700
CircusLantern 4 3 11 1500 Tall Wood 7A5230 975 550 1050 700
JugglingPile 6 5 5 1500 Light Wood C94A3C 1045 590 1160 700
StarDrum 8 8 5 1500 Light Wood 3C5C96 1155 610 1280 700
"""
S = (-1, 1)
# The floor of the carousel turns and is .28 high, so that everybody walks onto it, hunters too. FairActs makes the solid part of it.
# Small things: one box each or a few, as [x, y, z, w, d, h].
BOX = {
    "CanStall": [[0, 0, 6, 11, 7, 12]], "BearStall": [[0, 0, 6, 11, 7, 12]], "StandSection": [[0, -4, 1.5, 18, 4, 3], [0, 0, 3.5, 18, 4, 7], [0, 4, 5.5, 18, 4, 11]],
    "TrapezeTower": [[s * 5.6, 0, 13, 1.6, 7, 26] for s in S] + [[0, 1.6, 4, 9, 4.6, 8]], "PopcornWagon": [[0, 0, 5, 9, 5.4, 10]], "CandyFlossCart": [[0, 0, 5, 8, 5.4, 10]],
    "StarCannon": [[0, 0, 3.4, 6, 10, 6.8]], "SpottedCar": [[0, 0, 3.6, 12.4, 6.4, 7.2]], "BalloonCrate": [[0, 0, 2, 4, 4, 4]], "LightPost": [[0, 0, 6, 1.4, 1.4, 12]],
    "StripedFence": [[0, 0, 2.4, 12, 1.2, 4.8]], "StrengthTower": [[0, 0, 1.5, 5.6, 5.6, 3], [0, 1, 8, 3.4, 2.4, 16]], "CircusLantern": [[0, 0, 5.5, 1.6, 1.6, 11]],
    "JugglingPile": [[0, 0, 1.6, 5, 4, 3.2]], "StarDrum": [[0, 0, 2.4, 7, 7, 4.8]], "CaravanBlue": [[0, 0, 7.5, 19, 10, 13]],
}


def caravan():
    """A room of 22 x 12 at the height of the ground, with one door of 6 x 8.5 in the middle of its long side."""
    boxes = [[s * 12, 0, 6, 2, 16, 12] for s in S] + [[0, 7, 6, 22, 2, 12]] + [[s * 7, -7, 6, 8, 2, 12] for s in S]
    return boxes + [[0, -7, 10.25, 6, 2, 3.5], [0, 0, 12.6, 26, 16, 1.2], [0, 0, 14.4, 24, 11, 2.4], [0, 0, -.1, 22, 12, .2]]


def big_top():
    """A wall of canvas around a hall of 84 x 66, two ways through of 16 x 14, front and back. Above it only canvas, out of everybody's reach."""
    boxes = [[s * 43.5, 0, 8, 3, 72, 16] for s in S] + [[s * 25, u * 34.5, 8, 34, 3, 16] for s in S for u in S]
    boxes += [[0, u * 34.5, 15, 16, 3, 2] for u in S]                                    # over the two ways
    boxes += [[s * 21, u * 13, 15, 2.2, 2.2, 30] for s in S for u in S]                    # the four masts
    boxes += [[0, 0, 26, 86, 68, 2], [0, 0, 34, 52, 40, 14], [0, 0, 47, 20, 16, 12], [0, 0, -.1, 84, 66, .2]]
    return boxes


circus, book = {}, {}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c, *crop = line.split()
    x, y, z = map(float, (x, y, z))
    boxes, more = BOX.get(n, []), {}
    if n == "CircusTent":
        boxes, more = big_top(), dict(square=True)
    if n in ("CaravanRed", "CaravanGreen"):
        boxes = caravan()
    if n == "CaravanBlue":
        more["square"] = False
    if n == "FerrisWheel":               # two legs on each side of the wheel. The wheel turns over everybody's head
        boxes = [[s * 9, u * 6, 13, 3, 3, 26] for s in S for u in S] + [[0, u * 6, 26, 6, 3, 6] for u in S] + [[0, -6, .7, 14, 3, 1.4]]
        ring = [(math.sin(i * math.pi / 4), math.cos(i * math.pi / 4)) for i in range(8)]
        more["moving"] = [dict(name="BigWheelRim", at=[0, 0, 28], turn=0)] + [dict(name="WheelGondola", at=[a * 19, 0, 28 + b * 19], turn=0) for a, b in ring]
    if n == "Carousel":                  # the column in the middle and the roof stand still, the floor and the horses turn
        boxes = [[0, 0, 9, 8, 8, 18], [0, 0, 22, 30, 30, 8]]
        more["moving"] = [dict(name="CarouselRide", at=[0, 0, 0], turn=0)]
    if n == "MirrorHall":                # way through from front to back, 8 wide, with mirrors along it
        boxes = [[s * 16, 0, 7, 2, 24, 14] for s in S] + [[s * 9.5, u * 11, 7, 11, 2, 14] for s in S for u in S]
        boxes += [[0, u * 11, 12, 8, 2, 4] for u in S] + [[0, 0, 14.6, 34, 24, 1.2], [0, 0, 20, 24, 16, 10], [0, 0, -.1, 30, 20, .2]]
        more["square"] = True
    if n == "CircusGate":                # 16 wide and 14 high in the middle
        boxes = [[s * 11, 0, 8, 6, 5, 16] for s in S] + [[0, 0, 16.5, 16, 3, 5]]
    if n == "CircusRing":                # low blocks in a ring, with four gaps of 15.6, wide enough for a hunter
        boxes = [[s * 11.6, u * 16.2, 1, 7.6, 1.6, 2] for s in S for u in S] + [[s * 16.2, u * 11.6, 1, 1.6, 7.6, 2] for s in S for u in S]
    circus[n] = dict(size=[x, y, z], solid=boxes, weight=w, material=m, colour=c, hides=n in ("CircusTent", "MirrorHall", "CaravanRed", "CaravanGreen"), **{k: v for k, v in more.items() if v})
    kind = "hero" if int(t) == 20000 else "normal" if int(t) == 8000 else "small"
    book[n] = {"class": kind, "most": int(t), "px": list(map(int, crop)), "turn": 30, "height": 14}
for n, most, crop in (("BigWheelRim", 5000, [480, 15, 720, 240]), ("WheelGondola", 800, [500, 55, 555, 120]), ("CarouselRide", 6000, [750, 175, 1005, 310])):
    book[n] = {"class": "small", "most": most, "hangs": True, "px": crop, "turn": 30, "height": 14}
if __name__ == "__main__":
    for name, data in [("circus", circus), ("sheet", dict(picture="Concept_Circus_Models1.png", models=book))]:
        (HERE / (name + ".json")).write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
