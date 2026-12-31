"""python scripts/blender/castle/audit.py: sizes, limits, normals, loose pieces and that the openings are free."""
import json, sys
import numpy as np
from go import OUT, gate, book, HERE

castle = json.loads((HERE / 'castle.json').read_text())
ZONES = {  # boxes (x0, x1), (y0, y1), (z0, z1) in Blender coordinates that must hold nothing
    'Keep': [((-6.9, 6.9), (-21.9, -15.6), (.45, 12.9)), ((-4.4, 4.4), (19.6, 22), (.3, 9.3)), ((-19, 16.4), (-13, 17), (.3, 8)),
             # upstairs: the landing of each flight and the way from one to the next, 7 high
             ((8.5, 16), (-14, 16), (18.6, 25)), ((-16, -9.5), (-14, 16), (18.6, 25)), ((-15, 21), (-9, 10), (35.6, 42)), ((17.2, 22), (12.5, 17.4), (18.3, 25)), ((-22, -17.2), (10, 17.4), (34.3, 41))],
    'GateHouse': [((-7.9, 7.9), (-10, 10), (.3, 15.6))],
    'ChapelSmall': [((-2.9, 2.9), (-21, -17.9), (.3, 8.4)), ((-2.9, 2.9), (-17, 8), (.3, 12))],
    'CastleKitchen': [((-2.9, 2.9), (-21, -17.9), (.3, 8.4)), ((-6, 6), (-17, 4), (.3, 12))],
    'RingWallBroken': [((-7.9, 7.9), (-4, 4), (1, 20))],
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
    p, r = gate.points('Keep', n)
    tri = p.reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    face = np.cross(*(p.reshape(-1, 3, 3)[:, i] - p.reshape(-1, 3, 3)[:, 0] for i in (1, 2)))
    wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
    lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
    bad = []
    for box in ZONES.get(n, []):
        hit = [t for t in tri if inside(list(t), box)]
        if hit:
            bad.append((box, len(hit), np.round(np.mean(hit[0], 0), 1).tolist()))
    loose = [] if n == 'BigCatapultArm' else gate.floating(p)
    most = book['models'][n]['most']
    over = len(tri) > most
    size = castle.get(n, {}).get('size')
    off = size and np.round(hi - lo - size, 1).tolist()
    print(n, len(tri), 'OVER' if over else '', 'size', np.round(hi - lo, 1).tolist(), 'off', off, 'wrong', wrong, 'loose', loose[:4], 'blocked', bad, flush=True)
    ok = ok and not (over or wrong or loose or bad)
sys.exit(not ok)
