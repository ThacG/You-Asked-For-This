"""python scripts/blender/arctic/audit.py [names]: sizes, limits, normals, loose pieces, and that rooms and doors are free."""
import json, sys
import numpy as np
from go import OUT, gate, book, HERE

arctic = json.loads((HERE / 'arctic.json').read_text())
ZONES = {  # boxes (x0, x1), (y0, y1), (z0, z1) in Blender coordinates that must hold nothing
    'PolarStation': [((-2.9, 2.9), (-12.4, -9), (.3, 8.4)), ((-7, 7), (-8, 8), (.3, 9))],
    'BigIgloo': [((-2.9, 2.9), (-15, -7), (.3, 6.0)), ((-7, 7), (-5.8, 11), (.4, 8))],
    'ParcelCabin': [((-6.4, 6.4), (-16, -13), (.3, 8)), ((-10.5, 10.5), (-12, 8), (.4, 10))],
}


def inside(poly, box):
    for axis, (lo, hi) in enumerate(box):
        for sign, bound in ((1, lo), (-1, hi)):
            out = []
            for a, b in zip(poly, poly[1:] + poly[:1]):
                u, v = sign * (a[axis] - bound), sign * (b[axis] - bound)
                if u >= 0:
                    out.append(a)
                if (u >= 0) != (v >= 0):
                    out.append(a + u / (u - v) * (b - a))
            poly = out
            if not poly:
                return False
    return True


ok = True
for n in sys.argv[1:] or book['models']:
    p, r = gate.points('Arctic', n)
    tri = p.reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    face = np.cross(*(p.reshape(-1, 3, 3)[:, i] - p.reshape(-1, 3, 3)[:, 0] for i in (1, 2)))
    wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
    lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
    bad = []
    for box in ZONES.get(n, []):
        hit = [t for t in tri if inside(list(t), box)]
        if hit:
            bad.append((box, len(hit), np.round(np.mean(hit[0], 0), 1).tolist()))
    loose = [] if book['models'][n].get('hangs') else gate.floating(p)
    most = book['models'][n]['most']
    over = len(tri) > most
    size = arctic.get(n, {}).get('size')
    sticks = []
    if size:
        half = np.array([size[0] / 2, size[1] / 2])
        out = max((np.maximum(-lo[:2], hi[:2]) / half).max(), hi[2] / size[2])
        if out > 1.03:
            sticks = np.round([lo, hi], 1).tolist()
    print(n, len(tri), 'OVER' if over else '', 'size', np.round(hi - lo, 1).tolist(), 'of', size, 'x', np.round([lo[0], hi[0]], 1).tolist(), 'y', np.round([lo[1], hi[1]], 1).tolist(), 'z', np.round([lo[2], hi[2]], 1).tolist(),
          'wrong', wrong, 'loose', loose[:4], 'blocked', bad, 'STICKS OUT' if sticks else '', flush=True)
    ok = ok and not (over or wrong or loose or bad or sticks)
sys.exit(not ok)
