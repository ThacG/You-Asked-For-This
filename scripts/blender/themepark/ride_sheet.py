"""The first half of the park: which piece of the sheet each model is built after, and from where it is seen. solids.py puts it into sheet.json.
picture piece x0 y0 x1 y1, then the turn of the camera: more than 0 is from the front right."""
SHEET = "Concept_Park_Models1.png"
ROWS = """
BigWheel 12 5 285 213 62
WheelRing 292 2 488 200 14
WheelCabin 522 2 674 207 8
ParkGate 695 5 962 207 0
RideStation 972 8 1272 207 24
CoasterTrain 20 218 242 380 48
CoasterTrack 252 252 476 368 58
CoasterPost 486 212 584 381 24
CoasterFrame 620 236 756 374 14
CoasterSkirt 786 270 1006 370 -30
LowArch 1020 208 1254 378 10
FlumeLog 14 382 280 524 56
FlumeTrough 296 386 544 520 56
FlumeBase 560 388 732 518 22
FlumeRock 758 378 982 520 70
FlumePool 1002 388 1270 526 70
BumperHall 12 526 334 712 18
BumperCar 344 516 520 702 48
TeacupRide 538 520 788 702 0
CupPlate 804 582 1028 700 0
TeaCup 1044 540 1262 706 0
"""
# how far a model may stick out of its size, and what hangs in the air because something else holds it
OVER = {"WheelRing": 2.0, "BumperCar": 8.1, "TeacupRide": .9, "LowArch": 2.2, "BumperHall": 2.7, "TeaCup": .7}
HANGS = ("WheelRing", "WheelCabin", "CoasterTrain", "FlumeTrough")
COLOURS = {1: "red", 2: "blue", 4: "green", 5: "violet", 6: "orange"}      # BumperCar itself is number 3, the yellow one. The order of CARS in RidesBuild.luau


# what the sheet does not show, or not in this colour: a piece of the picture of the whole park
PARK = "Concept_Park_A.png"
MORE = {"WheelCabin": (555, 10, 630, 85, 8), "WheelCabin2": (458, 40, 535, 120, 8), "WheelCabin3": (655, 50, 730, 130, 8), "TeaCup2": (895, 378, 965, 428, 0), "TeaCup3": (745, 378, 812, 418, 0),
        "CoasterLink": (300, 40, 470, 120, 58), "CoasterBeam": (60, 40, 260, 150, 70)}


def models(book):
    out = {}
    for line in ROWS.strip().splitlines():
        n, *px, turn = line.split()
        out[n] = {**book[n], "picture": SHEET, "px": [int(v) for v in px], "turn": int(turn), **({"over": OVER[n]} if n in OVER else {}), **({"hangs": True, "swims": True} if n in HANGS else {})}
    for n, (*px, turn) in MORE.items():
        out[n] = {**out.get(n[:-1] if n[-1] in "23" else n, {}), **book[n], "picture": PARK, "px": list(px), "turn": turn, **({"hangs": True, "swims": True} if n[:5] != "TeaCu" else {})}
    out["BumperCar"]["class"] = "hero"                       # six of them, and everybody sits in one: it needs a 9
    for i in COLOURS:
        out[f"BumperCar{i}"] = dict(out["BumperCar"])
    return out
