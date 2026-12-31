"""Binding dimensions and collider centres of the castle in Blender coordinates: front -Y, up +Z, studs. Writes castle.json and sheet.json."""
import json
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
S = (-1, 1)
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c, *crop = line.split()
    x, y, z = map(float, (x, y, z))
    boxes, more = [[0, 0, z * .45, x * .9, y * .9, z * .9]], {}
    if n == "Keep":                                         # a hall 45 x 35 and 16 high on the ground, a gate of 14 in front and a back door of 9
        boxes = [[s * 23.75, 2, 9, 2.5, 40, 18] for s in S]
        boxes += [[s * 16, -16.75, 9, 18, 2.5, 18] for s in S] + [[0, -16.75, 15.5, 14, 2.5, 5]]
        boxes += [[s * 14.75, 20.75, 9, 20.5, 2.5, 18] for s in S] + [[0, 20.75, 13.75, 9, 2.5, 8.5]]
        boxes += [[0, 2, 41, 50, 40, 46], [0, 2, -.1, 45, 35, .2]]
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
        more["moving"] = [dict(name="CatapultArm", at=[0, 1.5, 6.5], turn=0)]
    castle[n] = dict(size=[x, y, z], solid=boxes, weight=w, material=m, colour=c, hides=n in ("Keep", "ChapelSmall", "CastleKitchen"), **more)
    kind = "hero" if int(t) == 20000 else "normal" if int(t) == 8000 else "small"
    book[n] = {"class": kind, "most": int(t), "px": list(map(int, crop)), "turn": 30, "height": 14}
book["CatapultArm"] = {"class": "small", "most": 1500, "hangs": True, "px": [330, 580, 440, 650], "turn": 30, "height": 12}
if __name__ == "__main__":
    for name, data in [("castle", castle), ("sheet", dict(picture="Concept_Castle_Models1.png", models=book))]:
        (HERE / (name + ".json")).write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
