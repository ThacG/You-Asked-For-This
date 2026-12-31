"""Binding dimensions and collider centres of the castle in Blender coordinates: front -Y, up +Z, studs. Writes castle.json and sheet.json."""
import json
import math
from pathlib import Path

HERE = Path(__file__).parent
# name, width, depth, height, triangle limit, how it breaks, material, colour, crop of the sheet
rows = """
Keep 50 44 64 20000 Fixed Stone 8F8B86 0 0 300 300
GateHouse 62 20 40 8000 Fixed Stone 96918B 300 60 625 295
GateGrille 16 1.2 17 1500 Fixed Metal 3C3A3A 420 180 515 255
CornerTower 20 20 50 8000 Fixed Stone 918D88 640 0 780 295
RingWall 40 8 24 3000 Fixed Stone 989389 785 115 1050 295
RingWallBroken 40 8 24 3000 Fixed Stone 8E8A82 1050 120 1280 295
DrawBridge 22 30 18 8000 Fixed Wood 7A5232 0 325 245 535
ChapelSmall 32 42 38 8000 Fixed Stone A09A90 240 290 460 530
CastleKitchen 44 42 28 8000 Fixed Stone A3937C 990 290 1280 530
StableRow 36 18 19 8000 Fixed Wood 8A5F3A 455 345 730 530
BlacksmithHouse 30 20 24 8000 Fixed Stone 857B70 728 315 1000 532
CastleStall 12 8 11 3000 Firm Wood B5483A 5 570 165 712
CourtWell 9 9 11 3000 Fixed Stone 8C8A86 180 570 285 710
HayWagon 14 7 8.5 3000 Firm Wood C99A48 525 590 680 710
BigCatapult 10 16 13 3000 Fixed Wood 8B5E34 285 575 450 710
FireBasket 3.6 3.6 8.5 1500 Light Metal 3A3634 455 575 525 705
ShieldRack 10 3.5 9 1500 Tall Wood 8A5B34 680 570 812 710
StackedBarrels 9 6 7.5 1500 Light Wood 8F6338 825 605 955 708
StrawDummy 5 3 7.5 1500 Light Cloth C79A58 955 585 1045 708
CastleBanner 3.4 3 12 1500 Light Cloth C2362E 1045 560 1110 710
WaterTrough 8 4 3.6 1500 Firm Stone 8E8C88 1115 620 1280 712
"""
castle, book = {}, {}


def ramp(x, w, y0, y1, z0, z1, t=1.):
    """People walk on the line from (y0, z0) to (y1, z1). Tilted around X."""
    run, rise = y1 - y0, z1 - z0
    a, long = math.atan2(rise, run), math.hypot(run, rise)
    return [x, (y0 + y1) / 2 + math.sin(a) * t / 2, (z0 + z1) / 2 - math.cos(a) * t / 2, w, long, t, round(math.degrees(a), 2)]


def keep_storeys():
    """Chamber at 18 and treasury at 34, one flight on the right and one on the left. The numbers are those of storeys() in fort.py."""
    out = [[s * 23.75, 2, 32.5, 2.5, 40, 29] for s in (-1, 1)] + [[0, -16.75, 32.5, 45, 2.5, 29], [0, 20.75, 32.5, 45, 2.5, 29], [0, 2, 55.5, 50, 40, 17]]
    for s, z0, z1, y0, y1, h0 in ((1, 0, 18, -11.5, 12, .5), (-1, 18, 34, -11.5, 9.5, -2)):
        x, w = s * 19.7, 5.6
        out += [[-s * 2.8, 2, z1 - .5, 39.4, 35, 1], [x, (h0 - 15.5) / 2, z1 - .5, w, h0 + 15.5, 1], [x, (y1 + 19.5) / 2, z1 - .5, w, 19.5 - y1, 1]]
        out.append(ramp(x, w, y0, y1, z0, z1))
        n, go = 6, (y1 - y0) / 6
        for i in range(1, n):                               # nobody gets under the steps
            h = (z1 - z0) * i / n - .9
            out.append([x, y0 + (i + .5) * go, z0 + h / 2, w, go, h])
        out += [[s * 16.8, (h0 + y1 - 2) / 2, z1 + 1.7, .4, y1 - 2 - h0, 3.4], [x, h0 - .2, z1 + 1.7, w, .4, 3.4]]
    out += [[sx * 21.6, y, 32.5, 1.8, 1.8, 29] for sx in (-1, 1) for y in (-14.6, 18.6)]     # the corner stones stand out inside
    return out + [[0, -1, 19.6, 13, 4.4, 3.2], [0, 18.6, 25, 10, 1.8, 14], [1.5, 17, 35.6, 13.6, 3, 3.2]]


S = (-1, 1)
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c, *crop = line.split()
    x, y, z = map(float, (x, y, z))
    boxes, more = [[0, 0, z * .45, x * .9, y * .9, z * .9]], {}
    if n == "Keep":                                         # a hall 45 x 35 and 16 high on the ground, a gate of 14 in front and a back door of 9
        boxes = [[s * 23.75, 2, 9, 2.5, 40, 18] for s in S]
        boxes += [[s * 16, -16.75, 9, 18, 2.5, 18] for s in S] + [[0, -16.75, 15.5, 14, 2.5, 5]]
        boxes += [[s * 14.75, 20.75, 9, 20.5, 2.5, 18] for s in S] + [[0, 20.75, 13.75, 9, 2.5, 8.5]]
        boxes += [[0, 2, -.1, 45, 35, .2]] + keep_storeys()
        more["square"] = True
    if n == "GateHouse":                                    # the way through is 16 wide and 16 high
        boxes = [[s * 19.5, 0, 20, 23, 20, 40] for s in S] + [[0, 0, 28, 16, 14, 24]]
    if n == "GateGrille": boxes = []
    if n == "CornerTower": boxes = [[0, 0, 20, 17, 17, 40]]
    if n == "RingWall": boxes = [[0, 2, 12, 40, 4, 24], [0, -2, 15.5, 40, 4, 1], [9, -2, 7, 16, 4, 14]]
    if n == "RingWallBroken": boxes = [[-14, 1, 9, 12, 6, 18], [14, 0, 4.5, 12, 8, 9]]     # and a gap of 16 between them
    if n == "DrawBridge": boxes = [[0, 0, .4, 14, 30, .8]] + [[s * 9.25, -12.5, 9, 3.5, 5, 18] for s in S]
    if n in ("ChapelSmall", "CastleKitchen"):               # safe houses: one room behind one door of 6 x 8.5
        a, b, h = 13 if n == "ChapelSmall" else 18, 18, 16
        boxes = [[s * (a + .5), 0, h / 2, 1, 2 * b, h] for s in S]
        boxes += [[0, 0, h + .4, 2 * a + 2, 2 * b + 2, .8], [0, 0, -.1, 2 * a, 2 * b, .2], [0, b + .5, h / 2, 2 * a + 2, 1, h]]
        boxes += [[s * (a + 4) / 2, -b - .5, h / 2, a - 2, 1, h] for s in S] + [[0, -b - .5, (h + 8.5) / 2, 6, 1, h - 8.5]]
    if n == "StableRow":
        boxes = [[0, 7.5, 7, 36, 3, 14], [0, 1.5, 3, 32, 9, 6], [0, 0, 16.5, 36, 18, 5]] + [[s * 16.8, 0, 7, 2.4, 18, 14] for s in S]
        more["block"] = [0, 0, 9.5, 36, 18, 19]
    if n == "BlacksmithHouse":
        boxes = [[0, 5, 8, 30, 10, 16], [0, 0, 19, 30, 20, 6], [-3, -4.5, 1.7, 3.4, 2.4, 3.4]] + [[s * 13.6, -8.6, 8, 2, 2, 16] for s in S]
        more["block"] = [0, 0, 12, 30, 20, 24]
    if n == "BigCatapult":
        boxes = [[0, 0, 3.4, 8, 14, 6.8]]
    castle[n] = dict(size=[x, y, z], solid=boxes, weight=w, material=m, colour=c, hides=n in ("Keep", "ChapelSmall", "CastleKitchen"), **more)
    kind = "hero" if int(t) == 20000 else "normal" if int(t) == 8000 else "small"
    book[n] = {"class": kind, "most": int(t), "px": list(map(int, crop)), "turn": 30, "height": 14}
# Its axle is the origin, clients swing it at 0, 1.5, 6.5 of the catapult.
book["BigCatapultArm"] = {"class": "small", "most": 1500, "hangs": True, "px": [330, 580, 440, 650], "turn": 30, "height": 12}
if __name__ == "__main__":
    for name, data in [("castle", castle), ("sheet", dict(picture="Concept_Castle_Models1.png", models=book))]:
        (HERE / (name + ".json")).write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
