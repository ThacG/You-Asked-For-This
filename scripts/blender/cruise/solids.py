"""Binding sizes, limits, collision boxes and moving parts of the cruise ship in Blender coordinates: front -Y, up +Z, studs.
Writes cruise.json (read by scripts/open_pieces.py) and sheet.json (for the modeller and the quality gate). The numbers are those of
src/run/shared/ShipPieces.luau, which the map was planned with. A box is [x, y, z, w, d, h, tilt around X, tilt around Y], x, y, z its middle."""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET, WIDE = "Concept_Cruise_Models1.png", "Concept_Cruise_A.png"
# name, width, depth, height, triangle limit, how it breaks, material, colour, piece of the picture, turn it is seen at there
rows = """
ShipStairs 54 30 19 20000 Fixed Wood 7A3A26 4 6 292 190 0
ShipChandelier 20 20 18 8000 Fixed Glass F2D9A0 300 0 496 196 0
BuffetTable 26 6 8 8000 Firm Cloth F4EFE2 510 44 778 180 0
ShowStage 34 16 16 8000 Firm Wood 8E2F33 786 2 1050 190 0
ShipFunnel 18 18 34 3000 Fixed Metal B23A34 1076 0 1264 190 0
Lifeboat 26 9 14 5000 Firm Metal E07B39 0 200 288 372 0
ShipBridge 20 6 9 8000 Firm Wood 8A5A3A 308 204 534 374 0
ShipDeckChair 4 7 5 1500 Light Cloth C8433C 566 196 744 380 42
ShipCabinDoor 8 1.2 10 1500 Firm Wood 6B3A26 826 194 1000 378 0
PortholePanel 8 .8 8 800 Firm Glass C99B3A 1058 200 1274 372 0
ShipEngine 30 14 20 8000 Fixed Metal 3F6B52 4 376 292 550 0
ShipGauges 12 3 11 3000 Tall Metal B68A47 318 374 518 548 0
ShipPump 8 4 8 3000 Fixed Metal 3F6B52 560 380 770 550 0
BrassRail 12 1 4 500 Firm Metal C99B3A 796 406 1042 538 0
ShipCrate 8 8 8 1500 Firm Wood A8743C 34 556 242 716 -30
SuitcasePair 5 3 5 1500 Light Cloth 7C4A32 288 566 510 714 24
ShipWasher 6 5 7 1500 Firm Metal DDE3E0 556 548 726 714 -18
TowelSwans 6 4 6 1500 Light Cloth F7F4EA 782 548 1020 712 0
ShipColumn 3 3 18 1500 Fixed Wood DECDAA 780 195 822 436 0
DumbWaiter 6 3 9 1500 Fixed Metal B8BCC0 1152 286 1240 372 20
SunPool 26 26 2.4 3000 Fixed Stone D9D2BE 255 96 504 192 0
ShipSafe 7 6 8 3000 Fixed Metal 3E4A57 1080 378 1254 552 -12
SilverDome 3 3 2.4 800 Light Metal DDE3E8 1054 574 1270 704 0
BuffetJelly 3.4 3.4 4 1500 Light Cloth C4202A 628 46 690 118 0
StageDrums 9 6 7 2500 Light Wood 8E2F33 838 88 922 158 0
StageSax 2.8 2.8 6.4 1500 Light Metal C99B3A 936 82 964 150 0
StageBass 4.2 2.6 9.6 1500 Light Wood A85A2A 966 52 1012 158 0
ShipWheel 7 2 7 2500 Light Wood 7A3B22 368 238 480 350 0
ShipLever 2.6 2 3.6 800 Light Metal C99B3A 474 236 524 290 0
CabinLeaf 11.4 1.4 9 1500 Light Wood 7A3B22 860 216 974 378 0
PortholeGlass 5 .8 2.5 300 Light Glass 5C7C90 1124 226 1212 322 0
EnginePiston 4.4 4.4 10 800 Light Metal 8C8680 76 426 146 530 0
EngineCrank 9.4 1.8 4.7 1500 Light Metal 8C8680 220 456 290 548 0
PumpHandle 9 2 4 800 Light Wood 7A3B22 618 380 768 490 0
SafeDoor 12 2.4 6.2 1500 Light Metal 3E4A57 1120 412 1250 532 -12
DomeLid 2.7 2.7 2 500 Light Metal DDE3E8 1068 574 1256 690 0
ShipDoorPost 8.2 2.2 13 1500 Firm Wood DECDAA 555 470 665 700 20
ShipDoorBeam 28 2.2 1.6 1500 Firm Wood DECDAA 620 455 1240 510 0
ShipGlobeLamp 2.9 2.9 3 1500 Light Metal C99B3A 410 185 460 240 0
ShipLampArm 1.6 6.4 1.8 800 Light Metal C99B3A 740 190 830 300 40
ShipPartyLitter 5 5 1 2500 Light Cloth F7F4EA 300 360 440 440 20
ShipDeckLitter 5 5 1 2500 Light Cloth F7F4EA 300 360 440 440 20
"""
LOOKS = ("ShipDoorPost", "ShipDoorBeam", "ShipGlobeLamp", "ShipLampArm", "ShipPartyLitter", "ShipDeckLitter")  # ShipHall puts them up, and nobody runs into them
FROM_A = ("ShipColumn", "DumbWaiter", "SunPool", *LOOKS)            # on no sheet, so after the picture of the whole ship
HEROES = ("ShipStairs", "ShipChandelier", "ShipWheel", "ShipSafe")
# the parts with a life of their own, in Studio axes: name, x, y, z
MOVING = {"BuffetTable": [("BuffetJelly", -9, 4, 0)], "ShowStage": [("StageDrums", 0, 2, -3), ("StageSax", 8, 2, 0), ("StageBass", -8, 2, 0)],
          "ShipBridge": [("ShipWheel", 0, 5.4, 2.8), ("ShipLever", 6, 4, 1.6), ("ShipLever", -6, 4, 1.6)], "ShipCabinDoor": [("CabinLeaf", -2.6, 0, .5)],
          "PortholePanel": [("PortholeGlass", 0, 4.6, .3)], "ShipEngine": [("EnginePiston", -8, 14, 0), ("EnginePiston", 0, 14, 0), ("EnginePiston", 8, 14, 0), ("EngineCrank", 0, 5, 6.6)],
          "ShipPump": [("PumpHandle", 0, 5, 0)], "ShipSafe": [("SafeDoor", -2.8, 1, 3)], "SilverDome": [("DomeLid", 0, .4, 0)], "ShipLampArm": [("ShipGlobeLamp", 0, -.06, 2.7)]}
TALL = {"ShipStairs": 4.9}                                 # the rails on the last steps reach over the floor of the gallery they lead to. FREE keeps the sides strict
PARTS = {m[0] for list_ in MOVING.values() for m in list_}


def st(x, y, z, w, h, d, tx=0, tz=0):
    """From Studio axes (front +Z, up +Y) to the ones of Blender."""
    return [x, -z, y, w, d, h] + ([tx, -tz] if tx or tz else [])


DEEP, FOOT, ARM, BEND, ACROSS = 30., 15.6, 16., 18.39, 12.            # Cruise.Stairs


def flight(far):
    """Cruise.flight: where a flight runs so far in front of its top. Its middle, and half its width along the steps."""
    t, back = 1 - min(max(far / DEEP, 0), 1), BEND - (ARM - FOOT)
    return FOOT + BEND * t - back * t * t, ACROSS / 2 * math.sqrt(1 + ((BEND - 2 * back * t) / DEEP) ** 2)


def stairs():
    out, n = [], 12
    deep = DEEP / n
    for s in (-1, 1):
        for i in range(n):
            far = (i + .5) * deep
            m, h = flight(far)
            out.append(st(s * m, 19 - 19 * far / 30 - .59, far - 15, h * 2 + .6, 1, math.hypot(1, 19 / 30) * deep + .1, math.degrees(math.atan(19 / 30))))
        for i in range(1, n // 2):
            m, h = flight((i * 2 - 1) * deep)
            high = 19 * (1 - i * 2 / n)
            out.append(st(s * m, high / 2, (i * 2 - 1) * deep - 15, h * 2, high, deep * 2))
        out.append(st(s * 6.8, 1.9, 0, 1, 3.8, 28))
    return out + [st(0, 1.9, -13.5, 14.6, 3.8, 1)]


BOX = {
    "ShipStairs": stairs(), "ShipChandelier": [], "SilverDome": [],
    "BuffetTable": [st(0, 2, 0, 26, 4, 6)],
    "ShowStage": [st(0, 1, 0, 34, 2, 16), st(0, 9, -7.4, 34, 14, 1.2), st(-15.6, 9, -3.4, 2.8, 14, 7), st(15.6, 9, -3.4, 2.8, 14, 7)],
    "ShipFunnel": [st(0, 17, 0, 15, 34, 15)],
    "Lifeboat": [st(0, 4.5, 0, 22, 5, 8), st(-9, 1, 0, 2, 2, 8), st(9, 1, 0, 2, 2, 8), st(-11.6, 7, -3, 1.4, 14, 1.4), st(11.6, 7, -3, 1.4, 14, 1.4)],
    "ShipBridge": [st(0, 2, 0, 20, 4, 5), st(-7, 5, -1.5, 5, 2, 2), st(7, 5, -1.5, 5, 2, 2)],
    "ShipDeckChair": [st(0, 1, .6, 3.6, 2, 5.6), st(0, 3, -2.8, 3.6, 3.4, 1)],
    "ShipEngine": [st(0, 4, 0, 30, 8, 12), st(0, 13, 0, 24, 10, 8)],
    "ShipPump": [st(0, 2.6, 0, 8, 5.2, 3.6)],
    "BrassRail": [st(0, 3.6, 0, 12, .5, .6)] + [st(x, 1.7, 0, .6, 3.4, .6) for x in (-5.6, 0, 5.6)],
    "TowelSwans": [st(0, 1.4, 0, 6, 2.8, 4), st(-1.5, 4.2, 0, 1.2, 3, 1.4), st(1.5, 4.2, 0, 1.2, 3, 1.4)],
    "SunPool": [st(0, 1.1, 12, 26, 2.2, 2), st(0, 1.1, -12, 26, 2.2, 2), st(12, 1.1, 0, 2, 2.2, 22), st(-12, 1.1, 0, 2, 2.2, 22)],
}
# what has to stay empty, measured in the finished mesh by go.py --audit: (x0, x1), (y0, y1), (z0, z1) in Blender axes
SLOPE = 19 / 30
FREE = {
    # over the steps of both flights, room for somebody who walks up, and the hatch in the middle
    "ShipStairs": [((s * flight(14 - y)[0] - 4.2, s * flight(14 - y)[0] + 4.2), (y, y + 2), ((y + 2 + 15) * SLOPE + .9, 24)) for s in (-1, 1) for y in range(-14, 14, 2)] + [((-5.9, 5.9), (-14.5, 12.8), (.1, 15))]
        + [((s * 32 - 4.45, s * 32 + 4.45), (-40, 40), (0, 30)) for s in (-1, 1)] + [((-40, 40), (s * 30 - 14.45, s * 30 + 14.45), (0, 30)) for s in (-1, 1)],
    "ShowStage": [((-10.8, 10.8), (-7, 5.2), (2.15, 9.6))],
    "SunPool": [((-10.3, 10.3), (-10.3, 10.3), (.5, 3))],
}

made, book = {}, {}
for line in rows.strip().splitlines():
    n, w, d, h, most, weight, material, colour, *px, turn = line.split()
    w, d, h = float(w), float(d), float(h)
    made[n] = dict(size=[w, d, h], solid=[] if n in PARTS or n in LOOKS else [[round(v, 2) for v in b] for b in BOX.get(n, [[0, 0, h / 2, w, d, h]])], weight=weight, material=material, colour=colour, hides=False)
    if n in MOVING:
        made[n]["moving"] = [dict(name=m, at=[x, -z, y], turn=0) for m, x, y, z in MOVING[n]]
    book[n] = {"class": "hero" if n in HEROES else "normal", "most": int(most), "px": [int(v) for v in px], "turn": int(turn), **({"over": TALL[n]} if n in TALL else {}), **({"picture": WIDE} if n in FROM_A else {}),
               **({"hangs": True, "swims": True} if n in PARTS or n in ("ShipChandelier", "ShipLampArm") else {}), **({"hangs": True} if "Litter" in n else {})}
if __name__ == "__main__":
    (HERE / "cruise.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
    (HERE / "sheet.json").write_text(json.dumps({"picture": SHEET, "pixels": {SHEET: [1280, 720], WIDE: [1280, 720]}, "models": book}, indent=1) + "\n", encoding="utf-8")
