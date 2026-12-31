"""Binding dimensions and collider centres of the moon in Blender coordinates: front -Y, up +Z, studs. Writes moon.json. The table is
"Moon in detail" of docs/plans/MORE_WORDS.md. CrystalCluster gets another name when pieces are made, see scripts/open_pieces.py."""
import json
from pathlib import Path

HERE = Path(__file__).parent
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour
rows = """
FreightRocket 26 26 60 20000 Fixed Metal C9CCD6
BaseDome 42 42 22 8000 Fixed Metal DDE0E8
GlassTunnel 10 24 10 3000 Firm Metal AFC4D2
AirLock 12 8 11 3000 Firm Metal 8E96A4
MoonRover 9 13 7 8000 Firm Metal E8C04A
SolarPanel 12 6 9 1500 Firm Glass 2E4A8C
RadarDish 24 24 26 8000 Fixed Metal D6D8DE
CraterRim 24 8 6 1500 Fixed Rock 8C8A90
MoonRockA 16 14 12 1500 Fixed Rock 7E7C84
MoonRockB 7 6 5 800 Firm Rock 92909A
CrystalCluster 7 7 8 1500 Firm Glass 8FE0F0
MoonDrill 14 14 26 8000 Fixed Metal C8702A
BlankFlag 5 1 9 800 Light Cloth F4F4F0
OxygenTank 6 4 7 800 Light Metal 4F8FB0
LandingLamp 3 3 4 800 Light Metal 6A6E78
StrapCrate 6 5 5 800 Light Wood B98E5C
LunarLander 18 18 18 8000 Fixed Metal C9A24A
Telescope 8 8 10 1500 Firm Metal 6E7C9A
WalkPlate 8 8 0.4 300 Light Metal 70747E
ShyAlien 2.6 2.6 3.4 3000 Light Plastic 8BE08A
"""
# Boxes that stop people, each as [x, y, z, w, d, h]. A plate and the little alien stop nobody.
BOX = {
    # a tower on four fins with an open hold of 12 x 10 at its front, and the ramp down to the ground is flat
    "FreightRocket": [[s * 9.5, 0, 6, 7, 20, 12] for s in S] + [[0, 7.5, 6, 12, 5, 12], [0, 0, 24, 20, 20, 24], [0, 0, 48, 12, 12, 24]],
    # one door of 6 x 8.5 in a room of 36 x 36, its floor is the ground
    "BaseDome": [[s * 17, 0, 6, 2, 34, 12] for s in S] + [[0, 16, 6, 32, 2, 12]] + [[s * 10, -16, 6, 14, 2, 12] for s in S]
                + [[0, -16, 10.25, 6, 2, 3.5], [0, 0, 13, 40, 40, 2], [0, 0, 18, 28, 28, 8], [0, 0, -.1, 32, 30, .2]],
    "GlassTunnel": [[s * 4.6, 0, 4.25, .8, 24, 8.5] for s in S] + [[0, 0, 9.4, 10, 24, 1.2]],
    "AirLock": [[s * 5, 0, 4.5, 2, 8, 9] for s in S] + [[0, 0, 10, 12, 8, 2]],
    "SolarPanel": [[0, 0, 4, 1, 1, 8], [0, 0, 8.6, 12, 6, .8]],
    "RadarDish": [[0, 0, 7, 7, 7, 14], [0, 0, 20, 24, 24, 4]],
    # stepped, so that it is climbed over
    "CraterRim": [[0, 0, 1, 24, 8, 2], [0, 0, 3, 24, 5, 2], [0, 0, 5, 24, 2, 2]],
    "MoonRockA": [[0, 0, 6, 16, 14, 12]],
    "MoonRockB": [[0, 0, 2.5, 7, 6, 5]],
    "CrystalCluster": [[0, 0, 2.5, 5, 5, 5]],
    "MoonDrill": [[s * 5.5, u * 5.5, 9, 2, 2, 18] for s in S for u in S] + [[0, 0, 22, 9, 9, 8]],
    "BlankFlag": [[-2.2, 0, 4.5, .6, .6, 9]],
    "OxygenTank": [[0, 0, 3.5, 6, 4, 7]],
    "LandingLamp": [[0, 0, 2, 1.6, 1.6, 4]],
    "StrapCrate": [[0, 0, 2.5, 6, 5, 5]],
    "LunarLander": [[s * 7.5, u * 7.5, 3, 1.5, 1.5, 6] for s in S for u in S] + [[0, 0, 11, 12, 12, 14]],
    "Telescope": [[0, 0, 3, 3, 3, 6], [0, 0, 8, 6, 6, 4]],
}
MOVING = {"RadarDish": "Dish", "MoonRover": "Wheels"}  # parts of their own
made = {}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c = line.split()
    more = {}
    if n == "BaseDome":
        more["square"] = True
    if n in MOVING:
        more["moving"] = [dict(name=MOVING[n], at=[0, 0, 0], turn=0)]
    made[n] = dict(size=[float(x), float(y), float(z)], solid=BOX.get(n, []), weight=w, material=m, colour=c, limit=int(t), hides=n == "BaseDome", **more)
if __name__ == "__main__":
    (HERE / "moon.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
