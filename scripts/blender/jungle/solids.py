"""Binding dimensions and collider centres of the jungle in Blender coordinates: front -Y, up +Z, studs. Writes jungle.json. The table is
"Jungle in detail" of docs/plans/MORE_WORDS.md. FallenTrunk gets another name when pieces are made, see scripts/open_pieces.py."""
import json
from pathlib import Path

HERE = Path(__file__).parent
S = (-1, 1)
# name, width, depth, height, triangle limit, how it breaks, material, colour
rows = """
SlothTemple 74 64 48 20000 Fixed Stone B9A57E
KapokTree 34 34 58 8000 Fixed Wood 7A6248
TreeDeck 18 18 5 3000 Firm Wood A87B4C
RopeBridgePart 7 8 5 1000 Light Cloth C9A870
BridgePlank 7 7 0.5 300 Light Wood 9C7448
Vine 1.6 1.6 24 800 Light Plant 5F7F3A
FallenTrunk 16 52 15 3000 Fixed Wood 6A5238
SnapPlant 10 10 9 3000 Fixed Plant 7C4E9C
BananaPlant 11 11 14 1500 Firm Plant 6FA04A
GiantLeaves 9 9 7 1000 Light Plant 3F7F4A
TempleBoulder 12 12 12 1500 Fixed Stone A8987C
IdolStand 5 5 5 1500 Fixed Stone C2AE86
BrokenColumn 7 7 12 1500 Firm Stone B9A57E
TempleWall 16 4 9 1500 Fixed Stone AC9A78
FlameBowl 4 4 8 800 Light Stone 9C8A6A
WaterfallCliff 38 16 34 8000 Fixed Stone 7E8468
RopeLadder 3 1 20 500 Light Cloth C9A870
LostJeep 9 15 9 3000 Firm Metal C98A3A
HammockCamp 14 7 9 3000 Firm Cloth D8743A
FernRock 9 8 6 1500 Firm Stone 77806A
Parrot 2.6 3 2.4 1500 Light Plant D8392E
TieParrot 2.8 3.2 2.8 1500 Light Plant D8392E
BreakSloth 3 2.6 4 1500 Light Cloth A08A68
"""
# Boxes that stop people, each as [x, y, z, w, d, h]. What moves, and what the map builds itself, has none here.
# The temple, seen from its front at y = -32: the mouth and the way in are 14 wide and go back to y = -4. The floor climbs there from 0 at
# y = -26 to 5 at y = -4, which is the ground itself. A niche on both sides from y = -21 to -13, 6 deep. Behind it the room of the boulder, 30
# wide from y = -4 to 13. The stone lies at x 0, y 6.5, and the stand of the idol is at x 11, y 5. Everything up to 18 high is free there.
BOX = {
    "SlothTemple": [[s * 25, -18, 9, 24, 28, 18] for s in S] + [[s * 10, -26.5, 9, 6, 11, 18] for s in S] + [[s * 10, -8.5, 9, 6, 9, 18] for s in S]
                   + [[s * 26, 4.5, 9, 22, 17, 18] for s in S] + [[0, 22.5, 9, 74, 19, 18], [0, 0, 22, 74, 64, 8], [0, 0, 32, 54, 46, 12], [0, 0, 43, 30, 26, 10]],
    "KapokTree": [[0, 0, 17, 7, 7, 34]],
    "BananaPlant": [[0, 0, 5, 2.6, 2.6, 10]],
    "IdolStand": [[0, 0, 2, 3.6, 3.6, 4]],
    "BrokenColumn": [[0, 0, 6, 5, 5, 12]],
    "TempleWall": [[0, 0, 4.5, 16, 3.4, 9]],
    "FlameBowl": [[0, 0, 3.2, 2.2, 2.2, 6.4]],
    "LostJeep": [[0, 0, 3.2, 8, 14, 6.4]],
    "HammockCamp": [[s * 6, 0, 4, 1.4, 1.4, 8] for s in S] + [[0, 2, 1.6, 4, 2.6, 3.2]],
    "FernRock": [[0, 0, 2.8, 8, 7, 5.6]],
}
# Parts of their own, with the point they turn around
MOVING = {"RopeBridgePart": ["BridgePlank"], "SnapPlant": ["SnapJawTop", "SnapJawLow"], "IdolStand": ["IdolPlate"], "Parrot": ["ParrotWingL", "ParrotWingR"],
          "TieParrot": ["TieParrotWingL", "TieParrotWingR"], "BreakSloth": ["BreakSlothArm"]}
made = {}
for line in rows.strip().splitlines():
    n, x, y, z, t, w, m, c = line.split()
    made[n] = dict(size=[float(x), float(y), float(z)], solid=BOX.get(n, []), weight=w, material=m, colour=c, limit=int(t), hides=n == "SlothTemple", **({"square": True} if n == "SlothTemple" else {}), **({"parts": MOVING[n]} if n in MOVING else {}))
if __name__ == "__main__":
    (HERE / "jungle.json").write_text(json.dumps(made, indent=1) + "\n", encoding="utf-8")
