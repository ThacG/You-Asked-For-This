"""python scripts/blender/circus/audit.py: sizes, limits, normals, loose pieces, that the openings are free and that the moving parts clear the rest."""
import json, sys
import numpy as np
from go import OUT, gate, book, HERE

fair = json.loads((HERE / 'circus.json').read_text())
ROOM = [((-2.9, 2.9), (-8.2, -5.9), (.3, 8.4)), ((-10.8, 10.8), (-5.8, 5.8), (.3, 10.5))]
ZONES = {  # boxes (x0, x1), (y0, y1), (z0, z1) in Blender coordinates that must hold nothing
    'CircusTent': [((-7.9, 7.9), (-38, -32), (.3, 13.9)), ((-7.9, 7.9), (32, 38), (.3, 13.9)), ((-18, 18), (-32, 32), (.3, 13)), ((-41, -24), (-31.5, 31.5), (.3, 13)), ((24, 41), (-31.5, 31.5), (.3, 13))],
    'CircusGate': [((-7.9, 7.9), (-3, 3), (.3, 13.9))],
    'MirrorHall': [((-3.9, 3.9), (-13, 13), (.3, 9.9))],
    'CaravanRed': ROOM, 'CaravanGreen': ROOM,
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


def tris(n):
    p, r = gate.points('Fair', n)
    return p, r, p.reshape(-1, 3, 3)[:, :, [0, 2, 1]] * [1, -1, 1]


ok = True
for n in sys.argv[1:] or book['models']:
    p, r, tri = tris(n)
    face = np.cross(*(p.reshape(-1, 3, 3)[:, i] - p.reshape(-1, 3, 3)[:, 0] for i in (1, 2)))
    wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
    lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
    bad = []
    for box in ZONES.get(n, []):
        hit = [t for t in tri if inside(list(t), box)]
        if hit:
            bad.append((box, len(hit), np.round(np.mean(hit[0], 0), 1).tolist()))
    pts = tri.reshape(-1, 3)
    out = np.hypot(pts[:, 0], pts[:, 1])
    if n == 'Carousel':                  # under the roof only the column and the low rim stand
        free = ((pts[:, 2] > .8) & (pts[:, 2] < 17.5) & (out > 4) & (out < 17)).sum()
        if free:
            bad.append(('under the roof', int(free)))
    if n == 'CarouselRide':
        top = ((pts[:, 2] > .4) & ((out < 8.9) | (out > 15.1))).sum()
        if top:
            bad.append(('outside 9 to 15', int(top), np.round([out[pts[:, 2] > .4].min(), out[pts[:, 2] > .4].max()], 2).tolist()))
    if n == 'WheelGondola' and (abs(pts[:, 1]).max() > 3.5 or hi[2] > .8 or lo[2] < -7.05):
        bad.append(('gondola box', np.round([lo, hi], 2).tolist()))
    if n == 'BigWheelRim':
        # turned with the wheel, none of it may run into a gondola that hangs from one of the eight pins
        for k in range(8):
            a = k * np.pi / 4
            pin = np.array([np.sin(a) * 19, 0, np.cos(a) * 19])
            box = ((pin[0] - 3.1, pin[0] + 3.1), (-3.15, 3.15), (pin[2] - 7.05, pin[2] - .8))
            hit = sum(inside(list(t), box) for t in tri)
            if hit:
                bad.append(('gondola', k, hit))
    if n == 'FerrisWheel':               # the frames stand clear of the wheel, only the axle crosses it
        near = [t for t in tri if inside(list(t), ((-23, 23), (-5.12, 5.12), (3, 52)))]
        if any(np.hypot(t[:, 0], t[:, 2] - 28).max() > 3 for t in near):
            bad.append(('in the wheel', len(near)))
    loose = [] if book['models'][n].get('hangs') else gate.floating(p)
    most = book['models'][n]['most']
    over = len(tri) > most
    size = fair.get(n, {}).get('size')
    off = size and np.round(hi - lo - size, 1).tolist()
    print(n, len(tri), 'OVER' if over else '', 'size', np.round(hi - lo, 1).tolist(), 'off', off, 'wrong', wrong, 'loose', loose[:4], 'blocked', bad, flush=True)
    ok = ok and not (over or wrong or loose or bad)
sys.exit(not ok)
