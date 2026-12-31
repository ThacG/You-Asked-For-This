"""Binding dimensions and collider centres of the arctic in Blender coordinates: front -Y, up +Z, studs. Writes arctic.json and sheet.json."""
import json
from pathlib import Path

HERE = Path(__file__).parent
# name, width, depth, height, triangle limit, how it breaks, material, colour, crop of the sheet
rows = """
PolarStation 62 44 52 20000 Fixed Metal B04A3C 10 0 245 195
RadioMast 10 10 58 3000 Tall Metal 8E9298 340 0 445 195
BigIgloo 26 30 15 8000 Fixed Snow E4EEF4 505 0 750 195
ParcelCabin 38 32 27 8000 Fixed Wood 9A5A3C 765 0 1025 195
SnowCat 11 19 11 8000 Fixed Metal D8622F 1030 0 1270 195
IceHut 9 9 11 3000 Firm Wood 7A6B5C 35 200 240 390
IceCliff 42 20 36 3000 Fixed Ice A9D4E8 255 200 530 390
SnowFir 14 14 26 3000 Tall Wood 3F6152 575 200 715 390
FestiveFir 16 16 30 3000 Tall Wood 35705A 820 200 965 390
IceBerg 26 22 24 3000 Fixed Ice B9DCEE 1045 200 1245 390
IronBrazier 4 4 5 1500 Light Metal 3A3634 40 410 165 545
CampRing 16 14 3 1500 Firm Stone 77797E 240 410 480 545
FurSledge 6 13 5 1500 Firm Wood 8A6444 515 410 740 545
ParcelBelt 5 18 5 1500 Firm Metal 5C6068 785 410 1035 545
StripedPole 2 2 14 800 Tall Wood C2362E 1130 410 1195 545
IceFloe 9 7 2 500 Firm Ice CFE8F4 5 540 200 710
ParcelStack 6 5 6 1500 Light Wood B98E5C 320 540 465 710
RopeFence 10 1.5 4 800 Light Wood 8C6A48 505 540 755 710
SnowRock 10 8 6 1500 Firm Rock C9D5DD 800 540 975 710
MammothBlock 13 17 15 8000 Fixed Ice 9FD0E6 1035 540 1260 710
"""
arctic, book = {}, {}
S = (-1, 1)
# Small things: one box each, as [x, y, z, w, d, h].
BOX = {"RadioMast": [[0, 0, 1.5, 8, 8, 3], [0, 0, 30.5, 2.4, 2.4, 55]], "SnowCat": [[0, 0, 5.5, 11, 19, 11]], "IceHut": [[0, 0, 4, 8, 8, 8], [0, 0, 9.5, 9, 9, 3]],
       "IceCliff": [[0, 0, 18, 40, 18, 36]], "SnowFir": [[0, 0, 6, 3, 3, 12], [0, 0, 17, 12, 12, 18]], "FestiveFir": [[0, 0, 6, 3.4, 3.4, 12], [0, 0, 19, 14, 14, 22]],
       "IceBerg": [[0, 0, 9, 24, 20, 18], [0, 0, 21, 12, 10, 6]], "IronBrazier": [[0, 0, 2.5, 3.2, 3.2, 5]],
       "CampRing": [[0, 0, .75, 5, 5, 1.5], [-6.5, 0, .9, 2, 8, 1.8], [6.5, 0, .9, 2, 8, 1.8]], "FurSledge": [[0, 0, 2, 5.5, 12, 4]], "ParcelBelt": [[0, 0, 2, 5, 18, 4]],
       "StripedPole": [[0, 0, 7, 1.6, 1.6, 14]], "IceFloe": [[0, 0, .6, 8, 6, 1.2]], "ParcelStack": [[0, 0, 3, 6, 5, 6]], "RopeFence": [[0, 0, 2, 10, 1.2, 4]],
       "SnowRock": [[0, 0, 3, 10, 8, 6]], "MammothBlock": [[0, 0, 7.5, 13, 17, 15]]}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c, *crop = line.split()
    x, y, z = map(float, (x, y, z))
    boxes, more = BOX.get(n, []), {}
    if n == "PolarStation":          # a lower room of 20 x 20 between the stilts, one door of 6 x 8.5; the station above it is out of reach
        boxes = [[s * 11, 0, 6, 2, 24, 12] for s in S] + [[0, 11, 6, 20, 2, 12]] + [[s * 7, -11, 6, 8, 2, 12] for s in S] + [[0, -11, 10.25, 6, 2, 3.5]]
        boxes += [[0, 0, 12.4, 24, 24, .8], [0, 0, -.1, 20, 20, .2]] + [[s * 26, u * 17, 11, 3, 3, 22] for s in S for u in S]
        boxes += [[s * 14, u * 17, 11, 3, 3, 22] for s in S for u in S]        # the middle legs
        boxes += [[0, 0, 29, 62, 44, 14], [0, 0, 44, 36, 28, 16]]
        more["square"] = True
    if n == "BigIgloo":              # a room of 22 x 20 behind a tunnel that is 6 wide and 8.5 high
        boxes = [[s * 12, 3.5, 6, 2, 23, 12] for s in S] + [[0, 14, 6, 26, 2, 12]] + [[s * 8, -8, 6, 10, 2, 12] for s in S]
        boxes += [[0, -8, 10.25, 6, 2, 3.5], [0, 3, 12.6, 25, 23, 1.2], [0, 3, 14.1, 16, 15, 1.8], [0, 3, -.1, 22, 20, .2]]
        boxes += [[s * 4, -12, 4.25, 2, 6, 8.5] for s in S] + [[0, -12, 9, 10, 6, 1]]
    if n == "ParcelCabin":           # open front of 14 x 12
        boxes = [[s * 18, 0, 8, 2, 32, 16] for s in S] + [[0, 15, 8, 34, 2, 16]] + [[s * 12, -15, 8, 10, 2, 16] for s in S]
        boxes += [[0, -15, 14, 14, 2, 4], [0, 0, 17.5, 38, 32, 3], [0, 0, 23, 30, 24, 8], [0, 0, -.1, 34, 28, .2]]
        more["square"] = True
    if n == "MammothBlock":          # the mammoth is a part of its own, so the ice can melt away around it
        more["moving"] = [dict(name="Mammoth", at=[0, 0, 0], turn=0)]
    arctic[n] = dict(size=[x, y, z], solid=boxes, weight=w, material=m, colour=c, hides=n in ("PolarStation", "BigIgloo", "ParcelCabin"), **more)
    kind = "hero" if int(t) == 20000 else "normal" if int(t) == 8000 else "small"
    book[n] = {"class": kind, "most": int(t), "px": list(map(int, crop)), "turn": 30, "height": 14}
book["Mammoth"] = {"class": "normal", "most": 8000, "hangs": True, "px": [1055, 560, 1240, 690], "turn": 30, "height": 14}
if __name__ == "__main__":
    for name, data in [("arctic", arctic), ("sheet", dict(picture="Concept_Arctic_Models1.png", models=book))]:
        (HERE / (name + ".json")).write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
