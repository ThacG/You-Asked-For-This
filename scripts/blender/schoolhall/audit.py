"""python scripts/blender/schoolhall/audit.py: limits, sizes against the game's footprints, faces that are inside out."""
import json
import numpy as np
from go import gate, book

SIZES = {'GymStair': (9, 22, 16), 'GymStage': (44, 18, 32), 'PaperDino': (18, 10, 16), 'BasketHoop': (8, 8, 16), 'WallBars': (12, 1.5, 14), 'ClimbRope': (4, 4, 44), 'GymBleachers': (24, 10, 9),
         'VaultingBox': (7, 4, 5), 'GymMat': (9, 5, 1), 'ScoreBoard': (12, 2, 7), 'TrophyCase': (5, 4, 7), 'GymLocker': (9, 3, 10), 'BallCart': (5, 5, 4)}
ok = True
for n, (w, d, h) in SIZES.items():
    p, r = gate.points('SchoolHall', n)
    tri = p.reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    norm = r[:, :3].reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    face = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    wrong = int(((face * norm.sum(1)).sum(1) < 0).sum())
    lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
    out = max(-lo[0] - w / 2, hi[0] - w / 2, -lo[1] - d / 2, hi[1] - d / 2, hi[2] - h, -lo[2])
    most = book['models'][n]['most']
    good = len(tri) <= most and out <= (2.0 if n == 'GymStage' else 1.0) and not wrong
    ok &= good
    print(n, len(tri), '/', most, 'size', np.round(hi - lo, 1).tolist(), 'out', round(float(out), 2), 'wrong', wrong, '' if good else 'FAIL')
raise SystemExit(not ok)
