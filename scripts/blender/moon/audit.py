"""Sizes, triangle limits, faces that look the wrong way, loose pieces, and that openings and rooms are free. See go.py --audit."""
import json
from pathlib import Path
import numpy as np
import gate

HERE = Path(__file__).resolve().parent
ZONES = {  # boxes (x0, x1), (y0, y1), (z0, z1) in Blender coordinates that must hold nothing
    'BaseDome': [((-3, 3), (-22, -14), (.35, 8.5)), ((-14, 14), (-13.5, 13.5), (.35, 8)), ((-11, 11), (-11, 11), (.35, 11))],
    'FreightRocket': [((-5.3, 5.3), (-13, 1.4), (.55, 9.8)), ((-4, 4), (-13, 1.4), (.55, 10.8))],
    'GlassTunnel': [((-3.9, 3.9), (-12, 12), (.35, 6.5)), ((-3, 3), (-12, 12), (.35, 8.5))],
    'AirLock': [((-3.1, 3.1), (-4.5, 4.5), (.35, 8.5))],
    'SolarPanel': [((-6, -1.8), (-3, 3), (.1, 6.5)), ((1.8, 6), (-3, 3), (.1, 6.5))],
    'SeaDome': [((-3, 3), (-22, -16), (.35, 8.5)), ((-17.5, 17.5), (-16.5, 12.5), (.35, 9)), ((-14, 14), (-14, 12.5), (.35, 15))],
    'SunkenShip': [((-17, 17), (2, 14), (.6, 11.2)), ((-14, 14), (-20, 32), (.6, 13))],
    'ShipStern': [((-11, 11), (-17, 14.4), (.6, 13)), ((-14, 14), (-17, 14.4), (.6, 6))],
    'CoralArch': [((-6.6, 6.6), (-4, 4), (.6, 8)), ((-4, 4), (-4, 4), (.6, 13))],
    'TempleGate': [((-6.4, 6.4), (-7, 7), (.6, 15))],
    'WhaleBones': [((-13, 13), (-9, 9), (1, 9)), ((-8, 8), (-9, 9), (1, 12.5))],
}


def inside(poly, box):
    for axis, (lo, hi) in enumerate(box):
        lo, hi = lo + .04, hi - .04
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


def inverted(tri):
    """Pieces whose skin is turned inside out. Linings of rooms are meant to be, so this is only a hint."""
    _, v = np.unique(np.round(tri.reshape(-1, 3), 2), axis=0, return_inverse=True)
    v = v.reshape(-1, 3)
    root = np.arange(v.max() + 1)
    while True:
        low = root[v].min(1)
        new = root.copy()
        np.minimum.at(new, v.ravel(), np.repeat(low, 3))
        new = new[new]
        if (new == root).all():
            break
        root = new
    out = []
    for piece in np.unique(root[v[:, 0]]):
        t = tri[root[v[:, 0]] == piece]
        mid = t.reshape(-1, 3).mean(0)
        q = t - mid
        volume = np.einsum('ij,ij->i', q[:, 0], np.cross(q[:, 1], q[:, 2])).sum() / 6
        edges = np.concatenate([np.sort(np.stack([v[root[v[:, 0]] == piece][:, i], v[root[v[:, 0]] == piece][:, i - 1]], 1), 1) for i in range(3)])
        shut = (np.unique(edges, axis=0, return_counts=True)[1] == 2).mean()
        if len(t) > 7 and shut > .8 and volume < -.02 * np.prod(np.ptp(t.reshape(-1, 3), axis=0)):
            out.append((np.round(mid, 1).tolist(), len(t)))
    return out


def run(place, names):
    home = HERE.parent / place.lower()
    table, book = json.loads((home / f'{place.lower()}.json').read_text()), json.loads((home / 'sheet.json').read_text())
    ok = True
    for n in names:
        p, r = gate.points(place, n)
        flat = p.reshape(-1, 3, 3)
        tri = flat[:, :, [0, 2, 1]] * [1, -1, 1]
        face = np.cross(flat[:, 1] - flat[:, 0], flat[:, 2] - flat[:, 0])
        wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
        lo, hi = tri.reshape(-1, 3).min(0), tri.reshape(-1, 3).max(0)
        row, bad = book['models'][n], []
        if n in table:
            size = list(table[n]['size'])
            if row.get('along'):
                size[:2] = size[1] * 1.45, size[0] * 1.06    # long from front to back, with its fins
            over = [round(float(v), 2) for v in (max(-lo[0], hi[0]) - size[0] / 2, max(-lo[1], hi[1]) - size[1] / 2, hi[2] - size[2])]
            if max(over) > row.get('over', .55):
                bad.append(('sticks out x,y,z', over))
            if hi[2] - (lo[2] if row.get('swims') else 0) < size[2] * (.42 if n in ('GiantClam', 'BubbleVent') else .7 if row.get('swims') else .85):
                bad.append(('too low', round(float(hi[2]), 1), size[2]))
        if len(tri) > row['most']:
            bad.append(('triangles', len(tri), row['most']))
        if wrong > max(3, .01 * len(tri)):
            bad.append(('wrong faces', wrong))
        for box in ZONES.get(n, []):
            hit = [t for t in tri if inside(list(t), box)]
            if hit:
                bad.append((box, len(hit), np.round(np.mean(hit, (0, 1)), 1).tolist()))
        turned = inverted(tri)
        if turned:
            print('   inside out?', len(turned), turned[:5])
        loose = [] if row.get('hangs') or n == 'MoonRover' else gate.floating(p)
        if loose:
            bad.append(('loose', len(loose), loose[:4]))
        ok &= not bad
        print(n, len(tri), 'of', row['most'], 'wrong', wrong, bad or 'ok', flush=True)
    return ok
