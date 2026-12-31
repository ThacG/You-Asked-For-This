"""Binding dimensions and collider centres of Candyland in Blender coordinates: front -Y, up +Z, studs. Writes candy.json and sheet.json.
The sizes are the model table of docs/plans/MORE_WORDS.md, "Candyland in detail"."""
import json
from pathlib import Path

HERE = Path(__file__).parent
# name, width, depth, height, triangle limit, how it breaks, material, colour
rows = """
SweetFactory 60 46 50 20000 Fixed Food A8622F
LiquoriceWheel 26 5 26 3000 Fixed Food 2A2226
WaferBridge 9 18 5 3000 Firm Food D9B06A
JellyHill 22 22 11 1500 Fixed Food E0517A
JellyCube 7 7 6 500 Light Food 6FC76A
LollipopTree 9 3 20 1500 Tall Food E8475C
CottonTree 14 14 20 3000 Tall Food F2A6CC
IceCreamMountain 44 22 34 3000 Fixed Food F4E3C8
GingerHouse 38 38 27 8000 Fixed Food B46A32
CookieRock 10 9 7 1500 Firm Food C08A4A
CaneFence 10 1.5 5 800 Light Food D8342E
CaneLamp 4 4 13 1500 Tall Food E5E0DA
ChocolateFountain 13 13 14 3000 Firm Food 6B3A22
SweetJar 6 6 8 1500 Light Glass 9FD6E8
DoughnutArch 20 6 18 3000 Fixed Food D9924E
WaferStack 7 5 5 800 Light Food D9B06A
GumballMachine 5 5 10 3000 Firm Metal D8403A
MarshmallowBench 9 4 4 800 Light Food F6F0EA
SugarCrystal 6 6 9 800 Firm Glass B79CFF
CupcakeStand 11 8 11 3000 Tall Food E88FB0
"""
S = (-1, 1)
BOX = {
    "LiquoriceWheel": [[0, 0, 13, 26, 5, 26]],
    "WaferBridge": [[0, 0, .25, 8, 18, .5]] + [[s * 4.2, 0, 2.5, .6, 18, 5] for s in S],
    "JellyHill": [], "JellyCube": [],          # soft: the game throws whoever touches one
    "LollipopTree": [[0, 0, 6, 1.6, 1.6, 12], [0, 0, 15.5, 9, 3, 9]],
    "CottonTree": [[0, 0, 5.5, 2.4, 2.4, 11], [0, 0, 15.5, 14, 14, 9]],
    "IceCreamMountain": [[0, 0, 8, 44, 22, 16], [0, 0, 25, 28, 16, 18]],
    "CookieRock": [[0, 0, 3.5, 10, 9, 7]],
    "CaneFence": [[0, 0, 2.5, 10, 1.2, 5]],
    "CaneLamp": [[0, 0, 5.5, 1.2, 1.2, 11], [0, 0, 12, 4, 4, 2]],
    "ChocolateFountain": [[0, 0, 1.5, 13, 13, 3], [0, 0, 8, 4, 4, 10], [0, 0, 13.2, 7, 7, 1.6]],
    "SweetJar": [[0, 0, 4, 6, 6, 8]],
    "DoughnutArch": [[s * 8, 0, 6, 4, 6, 12] for s in S] + [[0, 0, 15, 20, 6, 6]],
    "WaferStack": [[0, 0, 2.5, 7, 5, 5]],
    "GumballMachine": [[0, 0, 2, 4, 4, 4], [0, 0, 7, 5, 5, 6]],
    "MarshmallowBench": [[0, 0, 2, 9, 4, 4]],
    "SugarCrystal": [[0, 0, 4.5, 4, 4, 9]],
    "CupcakeStand": [[0, 0, 2, 11, 8, 4], [0, 0, 7.5, 8, 6, 7]],
}
candy, book = {}, {}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c = line.split()
    x, y, z = map(float, (x, y, z))
    boxes, more = BOX.get(n, []), {}
    if n == "SweetFactory":          # hollow, a gate of 14 x 14 in front
        boxes = [[s * 29, 0, 12, 2, 46, 24] for s in S] + [[0, 22, 12, 56, 2, 24]] + [[s * 18, -22, 12, 22, 2, 24] for s in S]
        boxes += [[0, -22, 19, 14, 2, 10], [0, 0, 25, 60, 46, 2], [0, 0, 38, 30, 30, 24], [0, 0, -.1, 56, 42, .2]]
        more["square"] = True
    if n == "GingerHouse":           # a safe house with one door of 6 x 8.5
        boxes = [[s * 18, 0, 9, 2, 38, 18] for s in S] + [[0, 18, 9, 34, 2, 18]] + [[s * 11, -18, 9, 16, 2, 18] for s in S]
        boxes += [[0, -18, 13.25, 6, 2, 9.5], [0, 0, 19, 38, 38, 2], [0, 0, 23.5, 22, 38, 7], [0, 0, -.1, 34, 34, .2]]
        more["square"] = True
    candy[n] = dict(size=[x, y, z], solid=boxes, weight=w, material=m, colour=c, hides=n == "GingerHouse", **more)
    kind = "hero" if int(t) == 20000 else "normal" if int(t) == 8000 else "small"
    book[n] = {"class": kind, "most": int(t)}
if __name__ == "__main__":
    for name, data in [("candy", candy), ("sheet", dict(picture="Concept_Candyland_Models.png", models=book))]:
        (HERE / (name + ".json")).write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
