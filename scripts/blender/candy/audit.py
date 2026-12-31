"""python scripts/blender/candy/audit.py: sizes, limits, faces that look the wrong way, loose pieces and that the openings are free."""
import json, sys
import numpy as np
from go import OUT, gate, book, HERE

table = json.loads((HERE / 'candy.json').read_text())
ZONES = {  # boxes (x0, x1), (y0, y1), (z0, z1) in Blender coordinates that must hold nothing
    'SweetFactory': [((-6.6, 6.6), (-23.5, -18), (.3, 13.2)), ((-26, 26), (-9, 8), (.4, 13)), ((-13, 13), (-20.5, 8), (.4, 13)), ((-35.5, -30.95), (-13, 13), (0, 26))],
    'GingerHouse': [((-2.4, 2.4), (-20, -13), (.6, 8.2)), ((-15, 15), (-13.5, 13), (.6, 16.5))],
    'DoughnutArch': [((-5.5, 5.5), (-3.5, 3.5), (.3, 8))],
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
    p, r = gate.points('Candy', n)
    tri = p.reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]
    face = np.cross(*(p.reshape(-1, 3, 3)[:, i] - p.reshape(-1, 3, 3)[:, 0] for i in (1, 2)))
    wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
    pts = tri.reshape(-1, 3)
    lo, hi = pts.min(0), pts.max(0)
    size = table['JellyCube' if n.startswith('JellyCube') else n]['size']
    over = [round(float(v), 2) for v in (max(-lo[0], hi[0]) - size[0] / 2, max(-lo[1], hi[1]) - size[1] / 2, hi[2] - size[2])]
    bad = []
    if len(tri) > book['models'][n]['most']:
        bad.append(('triangles', len(tri), book['models'][n]['most']))
    if max(over) > 1.01:
        bad.append(('sticks out x,y,z', over))
    if wrong > .01 * len(tri):
        bad.append(('wrong faces', wrong))
    for box in ZONES.get(n, []):
        hit = [t for t in tri if inside(list(t), box)]
        if hit:
            bad.append((box, len(hit), np.round(np.mean(hit[0], 0), 1).tolist()))
    loose = gate.floating(p)
    if loose:
        bad.append(('loose', len(loose), loose[:4]))
    ok &= not bad
    print(n, len(tri), 'wrong', wrong, bad or 'ok', flush=True)
sys.exit(not ok)
