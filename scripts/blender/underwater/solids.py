"""Binding dimensions and collider centres of the sea floor in Blender coordinates: front -Y, up +Z, studs. Writes underwater.json. The
table is "Underwater in detail" of docs/plans/MORE_WORDS.md."""
import json
from pathlib import Path

HERE = Path(__file__).parent
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour
rows = """
SunkenShip 34 64 40 20000 Fixed Wood 5E5248
ShipStern 34 34 32 8000 Fixed Wood 6A5A4C
SeaDome 42 42 24 8000 Fixed Metal 7FA8B8
DivingBell 9 9 14 3000 Fixed Metal C89A48
KelpBlock 10 10 14 1500 Light Plant 3E8A5A
CoralFan 12 4 11 1500 Firm Plastic E86A8C
CoralTubes 9 9 10 1500 Firm Plastic F29A4A
CoralArch 26 8 20 8000 Fixed Rock C86AA8
GiantClam 12 9 8 3000 Firm Rock B8C8D8
TempleGate 30 14 26 8000 Fixed Stone 9AB0A0
TempleColumn 6 6 18 1500 Tall Stone A8BCAC
BubbleVent 8 8 5 1500 Fixed Rock 6A7A78
WhaleBones 40 18 18 8000 Fixed Stone E8E0C8
Anchor 12 4 15 1500 Firm Metal 4A5258
TreasureCrate 6 5 5 800 Light Wood A87A48
DiverLamp 3 3 10 800 Tall Metal E8B030
SeaRock 16 14 12 1500 Firm Rock 5A6A70
ReefShelf 24 16 10 3000 Fixed Rock 7A6A78
SeaTurtle 9 10 4 3000 Light Plastic 4E9A6A
FindWhale 60 18 16 8000 Fixed Plastic 4A6A8A
"""
# Boxes that stop people, each as [x, y, z, w, d, h]. The turtle and the whale are never in anybody's way.
BOX = {
    # the front half: a closed bow at -Y, open where it broke, and a hole of 12 x 12 in both sides
    "SunkenShip": [[s * 16, -17, 9, 2, 30, 18] for s in S] + [[s * 16, 25, 9, 2, 14, 18] for s in S]
                  + [[s * 16, 8, 15, 2, 20, 6] for s in S] + [[0, -31, 9, 30, 2, 18], [0, 0, -.1, 30, 60, .2]],
    # the other half, open towards the front
    "ShipStern": [[s * 16, 0, 9, 2, 34, 18] for s in S] + [[0, 16, 9, 30, 2, 18], [0, 0, -.1, 30, 30, .2]],
    # a safe house: one door of 6 x 8.5
    "SeaDome": [[s * 19, 0, 9, 2, 38, 18] for s in S] + [[0, 18, 9, 36, 2, 18]] + [[s * 11, -18, 9, 16, 2, 18] for s in S]
               + [[0, -18, 13.25, 6, 2, 9.5], [0, 0, 19, 42, 42, 2], [0, 0, 22, 30, 30, 4], [0, 0, -.1, 36, 34, .2]],
    "DivingBell": [[0, 0, 6, 7, 7, 6]],
    "KelpBlock": [],
    "CoralFan": [[0, 0, 5.5, 10, 1.6, 11]],
    "CoralTubes": [[0, 0, 5, 7, 7, 10]],
    "CoralArch": [[s * 10, 0, 7, 6, 8, 14] for s in S] + [[0, 0, 17, 26, 8, 6]],
    "GiantClam": [[0, 0, 2.5, 10, 8, 5]],
    "TempleGate": [[s * 11, 0, 9, 8, 10, 18] for s in S] + [[0, 0, 22, 30, 12, 8]],
    "TempleColumn": [[0, 0, 9, 4.5, 4.5, 18]],
    "BubbleVent": [[0, 0, .6, 3, 3, 1.2]],
    "WhaleBones": [[s * 16, u * 6, 6, 3, 3, 12] for s in S for u in S] + [[0, 0, 16, 34, 16, 3]],
    "Anchor": [[0, 0, 2, 12, 3, 4], [0, 0, 9, 2, 2, 11]],
    "TreasureCrate": [[0, 0, 2.5, 6, 5, 5]],
    "DiverLamp": [[0, 0, 5, 1.6, 1.6, 10]],
    "SeaRock": [[0, 0, 6, 14, 12, 12]],
    "ReefShelf": [[0, 0, 5, 22, 14, 10]],
}
MOVING = {"GiantClam": ["Lid"], "SeaTurtle": ["FlipperL", "FlipperR"]}  # parts of their own
made = {}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c = line.split()
    more = {}
    if n == "SeaDome":
        more["square"] = True
    if n in MOVING:
        more["moving"] = [dict(name=name, at=[0, 0, 0], turn=0) for name in MOVING[n]]
    made[n] = dict(size=[float(x), float(y), float(z)], solid=BOX.get(n, []), weight=w, material=m, colour=c, limit=int(t), hides=n == "SeaDome", **more)
if __name__ == "__main__":
    (HERE / "underwater.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
