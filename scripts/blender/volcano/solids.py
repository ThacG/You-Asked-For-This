"""Binding dimensions and collider centres of the volcano in Blender coordinates: front -Y, up +Z, studs. Writes volcano.json. The
table is "Volcano in detail" of docs/plans/MORE_WORDS.md. StoneHead gets another name when pieces are made, see scripts/open_pieces.py."""
import json
from pathlib import Path

HERE = Path(__file__).parent
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour
rows = """
CraterDrill 40 40 23.1 20000 Fixed Metal C8702A
ResearchHut 38 38 31.4 8000 Fixed Metal 8C9AA0
RopeBridge 7 18 5 3000 Firm Wood 8C6A48
MineLift 11 14 36.5 8000 Fixed Metal 6A5A48
LavaPump 12 8 10.5 3000 Firm Metal C8432E
BasaltColumns 40 18 34 3000 Fixed Basalt 3A3438
BlackBoulder 11 10 8 1500 Firm Rock 34303A
ObsidianSpike 6 6 13 800 Firm Glass 1E1A26
AshTree 13 13 20 3000 Tall Wood 5A524C
VolcanoFern 6 6 4 800 Light Plant 4C8A5A
SteamVent 8 8 3 1500 Firm Rock 7A6A62
WarningLamp 3 3 11 1500 Tall Metal E8A51E
CoolingBarrel 5 5 6 800 Light Metal 4F8FB0
SensorMast 6 6 24 1500 Tall Metal 8E9298
SupplyCrate 5 5 5 800 Light Wood B98E5C
OreCart 7 10 7 3000 Firm Metal 6E5A4C
RailPiece 6 10 1 500 Light Metal 7A7470
StoneHead 15 13 16 3000 Fixed Stone 6E625E
RockLadder 4 1.5 14 500 Light Wood 8A6444
HeatShield 10 3 9 800 Firm Metal B8B0A4
"""
# Boxes that stop people, each as [x, y, z, w, d, h]. A vent, a fern, rails and a ladder stop nobody.
BOX = {
    "CraterDrill": [[s * 14.6, 0, 1.75, 8.6, 27, 3.5] for s in S] + [[s * 16.2, 0, 6.1, 6, 18, 6.8] for s in S]
                   + [[s * 11.7, u * 8.9, 7, 4.4, 4.4, 6.3] for s in S for u in S] + [[s * 9.3, u * 6.6, 13.3, 4.4, 4.4, 6.3] for s in S for u in S]
                   + [[0, 0, 18.2, 21.6, 16.4, 4], [0, 0, 21.4, 10, 10, 2.8], [0, 0, 9.1, 8, 8, 15.4]],
    # a store of 23 x 23 with one door of 6 x 8.5 under the platform, twelve stilts stand free around it
    "ResearchHut": [[s * 11, 0, 6.2, 1.2, 22, 12.4] for s in S] + [[0, 11, 6.2, 20.8, 1.2, 12.4]] + [[s * 7.3, -11, 6.2, 8.6, 1.2, 12.4] for s in S]
                   + [[0, -11, 10.5, 6, 1.2, 3.8], [0, 0, 13, 38, 38, 1.6], [0, 1, 19, 28, 22, 10.4], [0, 0, -.1, 22, 22, .2]]
                   + [[x, y, 6.2, 1.8, 1.8, 12.4] for x in (-17.4, -6.2, 6.2, 17.4) for y in (-17.4, -6.2, 6.2, 17.4) if abs(x) > 10 or abs(y) > 10],
    "RopeBridge": [[s * 3.3, 0, 1.6, .4, 18, 3.2] for s in S] + [[0, 0, -.1, 7, 18, .4]],
    "MineLift": [[s * 4.4, y, 17, 1, 1, 34] for s in S for y in (-6, .2)] + [[0, -2.5, 33.5, 10, 9, 3]],
    "LavaPump": [[0, 0, 3.2, 11.6, 7.4, 6.4], [-1.1, .5, 8.3, 4, 4, 3.6]],
    "BasaltColumns": [[0, 0, 17, 40, 18, 34]],
    "BlackBoulder": [[0, 0, 4, 11, 10, 8]],
    "ObsidianSpike": [[0, 0, 6.5, 4, 4, 13]],
    "AshTree": [[0, 0, 6, 3, 3, 12], [0, 0, 16, 11, 11, 8]],
    "SteamVent": [[0, 0, .1, 8, 8, .2]],
    "WarningLamp": [[0, 0, 5.5, 1.6, 1.6, 11]],
    "CoolingBarrel": [[0, 0, 3, 4.6, 4.6, 6]],
    "SensorMast": [[0, 0, 1.5, 5, 5, 3], [0, 0, 13.5, 1.4, 1.4, 21]],
    "SupplyCrate": [[0, 0, 2.5, 5, 5, 5]],
    "OreCart": [[0, 0, 3.5, 7, 10, 7]],
    "RailPiece": [[s * 2.2, 0, .1, .6, 10, .2] for s in S],
    "StoneHead": [[0, 0, 6.2, 12.5, 10, 12.4], [0, 0, 14.2, 10, 9, 3.6]],
    "HeatShield": [[0, 0, 4.5, 10, 2, 9]],
}
MOVING = {"CraterDrill": "DrillBit", "MineLift": "LiftCage", "LavaPump": "PumpWheel"}  # parts of their own
made = {}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c = line.split()
    more = {}
    if n == "ResearchHut":
        more["square"] = True
    if n in MOVING:
        more["moving"] = [dict(name=MOVING[n], at=[0, 0, 0], turn=0)]
    made[n] = dict(size=[float(x), float(y), float(z)], solid=BOX.get(n, []), weight=w, material=m, colour=c, limit=int(t), hides=n == "ResearchHut", **more)
if __name__ == "__main__":
    (HERE / "volcano.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
