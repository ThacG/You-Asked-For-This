"""python scripts/blender/hospitalhall/audit.py: limits, sizes against the game's footprints, faces that are inside out."""
import numpy as np
from go import gate, book

SIZES = {'RescueHelicopter': (22, 40, 14), 'Rotor': (34, 34, 14), 'GlassDome': (40, 40, 16), 'HeartModel': (14, 11, 17), 'RoundReception': (26, 26, 6), 'TubeStation': (6, 4, 11), 'WaitingSofa': (14, 5, 5),
         'RoundPlanter': (10, 10, 14), 'WheelBed': (5, 11, 6), 'DripStand': (3, 3, 9), 'GlassRail': (10, 1, 4), 'WardDoor': (12, 2, 12), 'FloorSign': (8, 1, 10), 'WardStair': (9, 22, 15.6)}
ok, total = True, 0
for n, (w, d, h) in SIZES.items():
    p, r = gate.points('HospitalHall', n)
    tri = p.reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    norm = r[:, :3].reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    face = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    wrong = int(((face * norm.sum(1)).sum(1) < 0).sum())
    lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
    out = max(-lo[0] - w / 2, hi[0] - w / 2, -lo[1] - d / 2, hi[1] - d / 2, hi[2] - h, -lo[2])
    most = book['models'][n]['most']
    good = len(tri) <= most and out <= 1.0 and not wrong
    ok, total = ok and good, total + len(tri)
    print(n, len(tri), '/', most, 'size', np.round(hi - lo, 1).tolist(), 'out', round(float(out), 2), 'wrong', wrong, '' if good else 'FAIL')
print('total', total)
raise SystemExit(not ok)
