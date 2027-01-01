"""Binding sizes, limits, collision boxes and moving parts of the airport in Blender coordinates: front -Y, up +Z, studs. Writes airport.json
(read by scripts/open_pieces.py) and sheet.json (for the modeller and the quality gate). The table is "Airport in detail" of
docs/plans/MORE_WORDS.md. A box is [x, y, z, w, d, h] with x, y, z its middle."""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET = "Concept_Airport_Models1.png"
ITEMS = "Concept_Items_Airport.png"
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour, piece of the sheet, turn it is seen at there
rows = """
BaggageTower 24 24 34 20000 Fixed Metal A7A29A 15 0 255 198 18
BeltStraight 8 12 3 800 Firm Metal DB9F26 300 55 525 182 52
BeltStraightRubber 7 12 .5 200 Firm Plastic 414144 300 55 525 182 52
BeltCorner 12 12 3 1500 Firm Metal DB9F26 568 48 738 190 135
BeltCornerRubber 12 12 .5 200 Firm Plastic 414144 568 48 738 190 135
CarouselRing 40 40 3 3000 Fixed Metal A7A29A 785 52 1020 172 0
CarouselRubber 39 39 .1 500 Fixed Plastic 414144 785 52 1020 172 0
BeltHatch 12 2.5 11 1500 Fixed Concrete B8AB99 1055 5 1262 195 -24
HatchStrips 8 .8 8 500 Light Plastic 414144 1105 62 1230 188 -24
HatchLamp 1.2 1.2 1.4 300 Light Metal A03A32 1145 5 1180 52 -24
CheckInDesk 13 6 7 3000 Firm Wood 7E452B 15 212 258 372 20
FlapBoard 26 2.5 12 3000 Firm Metal 75716C 285 200 498 365 -14
MetalArch 9 3 11 1500 Tall Metal A7A29A 558 205 705 378 20
ArchLamp 1.2 1.2 1.3 300 Light Metal DB9F26 622 205 650 232 20
ScannerTunnel 9 15 8 3000 Firm Metal 62798A 770 210 1008 385 38
GateSeats 13 4 5 1500 Light Metal 42506E 1055 240 1272 372 -24
GateDoor 14 3 12 3000 Fixed Concrete B8AB99 15 382 245 540 14
GateLeaf 3 .5 8.4 500 Firm Metal 75716C 82 418 138 525 14
GateLamp 5.4 .5 .6 200 Light Metal 65F5BE 50 390 172 420 14
BoardingBridge 12 26 12 3000 Fixed Metal CDC0AA 265 398 482 532 60
OldAirliner 74 60 24 20000 Fixed Metal CDC0AA 482 386 765 522 50
BaggageTug 7 11 7 3000 Firm Metal DB9F26 775 428 905 522 42
BaggageCart 6 10 5 3000 Light Metal DB9F26 888 425 1027 498 50
StairTruck 8 20 15 3000 Firm Metal CDC0AA 1080 386 1260 538 55
LuggagePile 9 6 7 1500 Light Wood 6B4631 12 555 248 708 14
LuggageCart 5 9 7 1500 Light Metal A7A29A 300 555 475 708 -125
SweetsCabinet 12 4 10 3000 Firm Glass 7E452B 535 540 735 712 16
RopePosts 9 1.5 4.5 800 Light Metal BD9146 788 575 1002 698 0
ControlDesk 13 7 7 3000 Firm Metal 717C6C 1030 540 1260 712 22
ControlLever 1 1 2.6 300 Light Metal A03A32 1200 585 1238 625 22
BeltCase1 3 2.3 1.2 2000 Light Wood A93A2E 8 445 262 640 -24
BeltCase2 3 1.2 2.6 2000 Light Wood 2F7B74 262 400 512 635 -22
BeltCase3 2.3 2.5 1.7 2000 Light Wood 2E3A5E 518 425 728 640 0
BeltCase4 4 2.3 .9 2000 Light Wood 35333A 728 430 992 622 -24
RingingCase 3.2 2.9 3.2 3000 Light Wood DDA01F 975 362 1275 655 -24
"""
LOOSE = ("BeltCase1", "BeltCase2", "BeltCase3", "BeltCase4", "RingingCase")      # single cases, from the sheet of the items


def corner():
    out = []
    for i in range(8):
        y = (i + .5) * 1.5
        far, near = math.sqrt(144 - y * y), math.sqrt(max(0, 16 - y * y))
        out.append([6 - (far + near) / 2, -6 + y, 1.35, far - near, 1.5, 2.7])
    return out


def ring():
    out = []
    for lo, hi in ((18.6, 20), (16, 18.6), (13, 16), (9.5, 13), (5, 9.5), (-5, 5)):
        mid = (abs(lo) + abs(hi)) / 2 if lo > 0 else 2.5
        for s in S if lo > 0 else (1,):
            y, d, far = s * (lo + hi) / 2, hi - lo, math.sqrt(400 - mid * mid)
            if lo >= 13:
                out.append([0, y, 1.35, 2 * far, d, 2.7])
            else:
                near = math.sqrt(169 - mid * mid)
                out += [[t * (far + near) / 2, y, 1.35, far - near, d, 2.7] for t in S]
    return out


def tower():
    """The shell as three boxes, then the belts with their trestles. The chute hangs too high to reach."""
    out = [[0, 0, 17, 7.6, 7.6, 34], [0, 0, 17, 10.6, 5, 34], [0, 0, 17, 5, 10.6, 34]]
    out += [[-8.6, 0, 24.7, 6.8, 5.2, 1.6], [-10.8, 0, 12, .8, 5.4, 24], [8.6, 0, 18.1, 6.8, 5.2, 1.6], [10.8, 0, 8.7, .8, 5.4, 17.4]]
    for s, z in ((1, 9.3), (-1, 8.6)):              # they run at 45 degrees, so each is two boxes
        out += [[s * 5.6, -5.4, z - .5, 4, 4, 1.6], [s * 7.6, -7.2, z - .5, 4, 4, 1.6], [s * 8, -7.5, z / 2 - .7, 3, 3, z - 1.4]]
    return out


def truck():
    """Cab at the front, steps of one stud that climb from the back (y 10) to the platform over the cab."""
    out = [[0, -6, 3.2, 7, 8, 6.4], [0, 1, 2.2, 7, 9, 2.6], [0, -6.6, 9.7, 5.4, 6.4, .8]]
    out += [[0, 9.3 - i * 1.4, i + .5, 4.6, 1.4, 1] for i in range(10)]
    out += [[s * 2.6, -6.6, 12, .3, 6.4, 4] for s in S] + [[0, -9.7, 12, 5.4, .3, 4]]
    return out


BOX = {
    "BaggageTower": tower(),
    "BeltStraight": [[0, 0, 1.35, 8, 12, 2.7]],
    "BeltCorner": corner(),
    "CarouselRing": ring(),
    "BeltHatch": [[s * 5, 0, 4, 2, 1.9, 8] for s in S] + [[0, 0, 9.5, 12, 1.9, 3]],
    "CheckInDesk": [[-2.2, 0, 2.1, 8.6, 5.4, 4.2], [-4.6, .5, 5.6, 2.2, 2, 2.8], [4.4, -.4, 1.1, 4.2, 5.2, 2.2], [4.4, 2.4, 2.2, 4.2, .9, 4.4]],
    "FlapBoard": [[0, 0, 4.8, 26, 2.2, 9.6]],
    "MetalArch": [[s * 3.85, 0, 4.5, 1.3, 2.8, 9] for s in S] + [[0, 0, 9.7, 9, 2.8, 1.4]],
    "ScannerTunnel": [[0, -4.9, 1.4, 7.4, 5.2, 2.8], [0, 1, 3.6, 9, 7, 7.2], [0, 6, 2.9, 7.6, 3, 5.8]],
    "GateSeats": [[0, -.4, 1.1, 12.6, 3, 2.2], [0, 1.3, 3.2, 12.4, .8, 3.6]],
    "GateDoor": [[s * 5, .5, 6, 4, 2, 12] for s in S] + [[0, .5, 10.3, 6, 2, 3.4], [5.2, -.95, 1.7, 3.4, 1.1, 3.4], [-5.2, -1.2, 1.2, 2.8, .3, 2.4]],
    "BoardingBridge": [[0, 0, 8.2, 11, 26, 7.6], [0, 7, 2.2, 3, 3, 4.4]],
    "OldAirliner": [[0, 0, 9, 8, 56, 8], [0, -4, 7.4, 74, 9, 1.6], [0, 26, 17, 1, 8, 14], [0, 26.5, 11.5, 26, 6, 1]],
    "BaggageTug": [[0, -2.8, 2.4, 6.6, 5, 3.6], [0, 2.4, 1.9, 6.6, 5.6, 2.6], [0, 2.8, 4.6, 3, 1, 3.4]],
    "BaggageCart": [[0, 0, 1.6, 6, 9, 1.4]] + [[s * 2.85, 0, 3.6, .3, 9, 2.8] for s in S] + [[0, 4.4, 3.6, 6, .3, 2.8]],
    "StairTruck": truck(),
    "LuggagePile": [[0, 0, 1.3, 9, 5.6, 2.6], [.3, .2, 3.8, 6, 4, 2.6], [-.9, .3, 6, 3.6, 2.6, 1.8]],
    "LuggageCart": [[0, -.5, 1.1, 5, 8, 2], [0, 3.9, 4, 4.6, .5, 6]],
    "SweetsCabinet": [[0, 0, 5, 12, 4, 10]],
    "RopePosts": [[s * 3.8, 0, 2.2, 1.4, 1.4, 4.4] for s in S] + [[0, 0, 2.4, 7.4, .3, 1]],
    "ControlDesk": [[0, .9, 2, 13, 4.6, 4], [0, 2.4, 5.2, 12.4, 1.8, 2.6], [-.2, -2.3, 1.7, 2.6, 2.4, 3.4]],
}
# parts of their own: where their origin sits, see the scripts of the models
MOVING = {
    "BeltStraight": [("BeltStraightRubber", [0, 0, 0], 0)], "BeltCorner": [("BeltCornerRubber", [0, 0, 0], 0)], "CarouselRing": [("CarouselRubber", [0, 0, 0], 0)],
    "BeltHatch": [("HatchStrips", [0, 0, 4], 0), ("HatchLamp", [0, -1.72, 10.25], 0)], "MetalArch": [("ArchLamp", [0, 0, 10.0], 0)],
    "GateDoor": [("GateLeaf", [-3, .5, 0], 0), ("GateLeaf", [3, .5, 0], 180), ("GateLamp", [0, -.62, 8.95], 0)], "ControlDesk": [("ControlLever", [5.1, .6, 4.62], 0)],
}
HANGS = ("HatchStrips", "HatchLamp", "GateLamp", "BeltStraightRubber", "BeltCornerRubber", "CarouselRubber")
MORE = {"BeltHatch": {"over": .9}}
made, book = {}, {}
for line in rows.strip().splitlines():
    n, w, d, h, most, weight, material, colour, *px, turn = line.split()
    made[n] = dict(size=[float(w), float(d), float(h)], solid=[[round(v, 2) for v in b] for b in BOX.get(n, [])], weight=weight, material=material, colour=colour, hides=False)
    if n in MOVING:
        made[n]["moving"] = [dict(name=part, at=at, turn=t) for part, at, t in MOVING[n]]
    book[n] = {"class": "hero" if n == "BaggageTower" else "normal", "most": int(most), "px": [int(v) for v in px], "turn": int(turn), **({"hangs": True} if n in HANGS else {}), **MORE.get(n, {}), **({"picture": ITEMS} if n in LOOSE else {})}
if __name__ == "__main__":
    (HERE / "airport.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
    (HERE / "sheet.json").write_text(json.dumps({"picture": SHEET, "pixels": {SHEET: [1280, 720], ITEMS: [1280, 720]}, "models": book}, indent=1) + "\n", encoding="utf-8")
