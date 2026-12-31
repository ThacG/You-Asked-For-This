"""Foot-centred dimensions and collision in studs for the hotel. Generates both manifests together: hotel.json (collision, read by
scripts/open_pieces.py) and sheet.json (for the modeller). Names, sizes, boxes and moving parts are fixed here: the lift rules and the
game's code stand on them. Blender axes: front -Y, up +Z. A box is [x, y, z, w, d, h] with x, y, z its middle."""
import json, math
from pathlib import Path

BRASS, WOOD, MARBLE, RED, TEAL, LINEN = "B68A47", "663727", "D9CFC0", "A6323A", "2F7F7A", "E8E0CE"


def box(x, y, z, w, d, h):
    return [round(v, 2) for v in (x, y, z, w, d, h)]


def stairs():
    boxes = []
    for s in (-1, 1):
        for j in range(12):  # twelve real steps a side, curving out and back
            boxes.append(box(s * (17 + 5 * math.sin(math.pi * j / 11)), -12.25 + 1.5 * j, (j + 1) / 2, 10, 1.5, j + 1))
        boxes.append(box(s * 21, 9, 11.5, 18, 8, 1))      # the landing, open underneath
        boxes.append(box(s * 29, 6, 5.5, 2, 2, 11))       # its post
        boxes.append(box(s * 29.75, 9, 13, .5, 8, 2))     # rail
        boxes.append(box(s * 26, 5.1, 13, 8, .4, 2))      # the landing's front rail, open where the flight arrives (x 12 to 22)
        boxes.append(box(s * 12, 6, 13, .4, 1.8, 2))      # and its short side beside the gallery
        boxes.append(box(s * 11, 8, 5.5, 1.6, 1.6, 11))   # a pillar under the gallery
    boxes.append(box(0, 10, 11.5, 24, 6, 1))              # the gallery behind the lift
    boxes.append(box(0, 7.25, 13, 24, .5, 2))             # its rail
    return boxes


# name: (w, d, h, triangles, material, colour, weight, boxes, hangs, moving)
MODELS = {
    # 12 by 12 inside, the gate 8 wide and 9 high in the front
    "BrassLift": (20, 16, 26, 20000, "Metal", BRASS, "Fixed", [box(-8, 0, 5.5, 4, 16, 11), box(8, 0, 5.5, 4, 16, 11), box(0, 7, 5.5, 12, 2, 11),
        box(-7, -7, 5.5, 6, 2, 11), box(7, -7, 5.5, 6, 2, 11), box(0, -7, 10, 8, 2, 2), box(0, 0, 11.5, 20, 16, 1), box(0, 0, 19, 16, 12, 14)], False,
        [("LiftGate", [0, -7, 4.5]), ("LiftHand", [0, -8.2, 12.45])]),
    "LiftDoor": (12, 4, 13, 3000, "Metal", BRASS, "Fixed", [box(-5.25, 0, 4.5, 1.5, 4, 9), box(5.25, 0, 4.5, 1.5, 4, 9), box(0, 1.75, 4.5, 9, .5, 9),
        box(0, 0, 11, 12, 4, 4)], False, [("LiftGate", [0, -1.4, 4.5]), ("LiftHand", [0, -2.2, 9.55])]),
    "LiftGate": (8, .4, 9, 1500, "Metal", BRASS, "Light", [], False, []),
    "LiftHand": (3.8, .25, .6, 200, "Metal", WOOD, "Light", [], False, []),
    "CurvedStairs": (60, 26, 14, 8000, "Stone", RED, "Fixed", stairs(), False, []),
    "Chandelier": (18, 18, 14, 8000, "Metal", BRASS, "Firm", [], True, [("ChandelierRope", [0, 0, 17])]),
    "ChandelierRope": (1, 1, 8, 200, "Wood", LINEN, "Light", [], True, []),
    "ReceptionLong": (22, 7, 6, 3000, "Wood", WOOD, "Firm", [box(0, 0, 2.7, 21, 6, 5.4), box(0, 0, 5.7, 22, 7, .6)], False, []),
    "KeyWall": (14, 2, 9, 3000, "Wood", WOOD, "Tall", [box(0, 0, 4.5, 14, 2, 9)], False, []),
    "RevolvingDoor": (14, 14, 13, 3000, "Wood", WOOD, "Firm", [box(0, 0, 4.5, .6, 12, 9), box(0, 0, 4.5, 12, .6, 9), box(0, 0, 12, 14, 14, 2)], False, []),
    "GuestDoor": (7, 1.5, 10, 1500, "Wood", WOOD, "Firm", [box(-3.25, 0, 4.5, .5, 1.5, 9), box(3.25, 0, 4.5, .5, 1.5, 9), box(0, 0, 9.5, 7, 1.5, 1)], False,
        [("GuestLeaf", [0, 0, 4.5])]),
    "GuestLeaf": (6, .5, 9, 500, "Wood", TEAL, "Firm", [], False, []),
    "QuiltBed": (9, 11, 7, 3000, "Wood", RED, "Firm", [box(0, 0, 3.4, 9, 11, 1.6), box(0, 5.25, 3.5, 9, .5, 7),
        box(-4.2, -5, 1.3, .6, .6, 2.6), box(4.2, -5, 1.3, .6, .6, 2.6)], False, []),           # 2.6 free under it
    "NightTable": (4, 3, 6, 1500, "Wood", WOOD, "Light", [box(0, 0, 1.6, 4, 3, 3.2), box(0, 0, 5, 2, 2, 2)], False, []),
    "TallWardrobe": (8, 4, 11, 1500, "Wood", WOOD, "Tall", [box(0, 0, 5.5, 8, 4, 11)], False, []),
    "LuggageTrolley": (6, 4, 9, 3000, "Metal", BRASS, "Light", [box(0, 0, 1.2, 6, 4, .8), box(-2.7, 0, 5, .3, .3, 7), box(2.7, 0, 5, .3, .3, 7),
        box(0, 0, 8.7, 6, .4, .6), box(0, 0, 3, 4, 3, 2.8)], False, []),
    "SilverTrolley": (7, 4, 5, 3000, "Metal", "B9BEC4", "Light", [box(0, 0, 2.2, 7, 4, 3.6), box(0, 0, 4.5, 3, 3, 1)], False, []),
    "CleaningCart": (8, 4, 7, 3000, "Metal", TEAL, "Light", [box(0, 0, 2.6, 8, 4, 4.4), box(-3, 0, 5.8, 1, 1, 2.4)], False, []),
    "HotelPiano": (11, 12, 8, 8000, "Wood", "1E1C1E", "Firm", [box(0, 1.5, 3.8, 11, 9, 2.4), box(-4.5, -2, 1.3, .8, .8, 2.6), box(4.5, -2, 1.3, .8, .8, 2.6),
        box(0, 5, 1.3, .8, .8, 2.6), box(0, -4.8, 1.1, 5, 2.4, 2.2)], False, []),            # the stool is at the front
    "VelvetChair": (5, 5, 6, 1500, "Wood", TEAL, "Light", [box(0, -.3, 1.3, 5, 4.4, 2.6), box(0, 2, 3, 5, 1, 6)], False, []),
    "MarbleHearth": (14, 4, 11, 3000, "Stone", MARBLE, "Tall", [box(0, 0, 3.5, 14, 4, 7), box(0, .5, 9, 9, 3, 4)], False, []),
    "BrassPalm": (5, 5, 6, 1500, "Metal", "3F7A52", "Light", [box(0, 0, 1.2, 2.4, 2.4, 2.4), box(0, 0, 4.4, 4.4, 4.4, 3)], False, []),
    "MiniBar": (4, 3, 5, 1500, "Wood", WOOD, "Firm", [box(0, 0, 2.5, 4, 3, 5)], False, []),
    "FabricLamp": (2.5, 2.5, 3.2, 1500, "Metal", "D9A441", "Light", [box(0, 0, 1.6, 2.5, 2.5, 3.2)], False, []),   # a wall lamp, its back at +y
    "SuitcaseStack": (5, 4, 5, 1500, "Wood", "8A5A34", "Light", [box(0, 0, 1.3, 5, 4, 2.6), box(.3, 0, 3.8, 4, 3, 2.4)], False, []),
    # they repeat round the hall: a balustrade without solids and a pilaster against the wall
    "GalleryRail": (13, 1.2, 3.6, 1600, "Stone", MARBLE, "Firm", [], False, []),
    "HallColumn": (3, 2, 17, 1200, "Stone", MARBLE, "Fixed", [box(0, 0, 8.5, 3, 2, 17)], False, []),
}
CLASS = {"GalleryRail": "normal", "HallColumn": "normal"}
PICTURE = {"GalleryRail": "Concept_Hotel_A.png", "HallColumn": "Concept_Hotel_A.png"}   # the others are on the models sheet

PX = {
    "BrassLift": [45, 0, 235, 185],
    "LiftDoor": [45, 0, 235, 185],
    "LiftGate": [120, 62, 180, 182],
    "LiftHand": [138, 10, 178, 52],
    "CurvedStairs": [280, 5, 525, 175],
    "Chandelier": [560, 0, 730, 190],
    "ChandelierRope": [610, 0, 680, 60],
    "ReceptionLong": [768, 50, 1022, 185],
    "KeyWall": [1052, 15, 1255, 185],
    "RevolvingDoor": [55, 195, 225, 368],
    "GuestDoor": [330, 198, 462, 368],
    "GuestLeaf": [345, 215, 440, 365],
    "QuiltBed": [552, 195, 778, 368],
    "NightTable": [848, 195, 955, 360],
    "TallWardrobe": [1078, 200, 1218, 370],
    "LuggageTrolley": [52, 368, 215, 548],
    "SilverTrolley": [290, 388, 485, 545],
    "CleaningCart": [290, 545, 478, 700],
    "HotelPiano": [540, 368, 748, 545],
    "VelvetChair": [838, 382, 982, 548],
    "MarbleHearth": [1052, 378, 1260, 542],
    "BrassPalm": [32, 545, 222, 715],
    "MiniBar": [553, 552, 758, 715],
    "FabricLamp": [828, 558, 975, 685],
    "SuitcaseStack": [1045, 565, 1245, 712],
    "GalleryRail": [915, 158, 1090, 216],
    "HallColumn": [312, 30, 352, 168],
}
solids, book = {}, {}
for name, (w, d, h, tris, material, colour, weight, boxes, hangs, moving) in MODELS.items():
    solids[name] = dict(size=[w, d, h], solid=boxes, weight=weight, material=material, colour=colour, hides=False)
    if moving:
        solids[name]["moving"] = [dict(name=part, at=at, turn=0) for part, at in moving]
    book[name] = dict(most=tris)
    book[name]["class"] = "hero" if tris >= 20000 else "normal" if tris >= 3000 else "small"
    if hangs:
        book[name]["hangs"] = True
    book[name]["class"] = CLASS.get(name, book[name]["class"])
    book[name]["px"] = PX[name]
    if name in PICTURE:
        book[name]["picture"] = PICTURE[name]
if __name__ == "__main__":
    for stem, obj in (("hotel", solids), ("sheet", dict(picture="Concept_Hotel_Models1.png", models=book))):
        Path(__file__).with_name(stem + ".json").write_text(json.dumps(obj, indent=1) + "\n")
