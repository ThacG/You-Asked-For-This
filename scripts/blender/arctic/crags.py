"""Ice as one connected mass of irregular facets: the cliff and the berg. Pale on the ridges, deep blue in the cracks."""
from mathutils import Matrix, Vector
from snowkit import *  # noqa: F403


def finish(bm, mats=(ICED, ICE, ICEL, SNOW, ICEX)):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, list(mats), 12, flat=True)


def face(bm, verts, m):
    f = bm.faces.new(verts)
    f.material_index = m
    return f


def chunk(x, y, z, sx, sy, sz, seed, turn=0., m=1):
    """A broken block of ice: a box with every corner knocked off differently, standing crooked."""
    g = np.random.default_rng(seed + 77)
    bm = bmesh.new()
    rot = Matrix.Rotation(math.radians(turn), 3, "Z") @ Matrix.Rotation(math.radians(float(g.uniform(-16, 16))), 3, "Y")
    rows = []
    for k, (zz, s) in enumerate(((0., 1.), (.62, 1.05), (1., .66))):
        row = []
        for a, b in ((-1, -1), (0, -1.12), (1, -1), (1, 1), (-1, 1)):
            p = Vector((a * sx / 2 * s * g.uniform(.8, 1.15), b * sy / 2 * s * g.uniform(.8, 1.1), sz * zz * (1 if k == 0 else g.uniform(.82, 1.12))))
            q = Vector((x, y, z)) + rot @ p
            q.z = max(z, q.z)
            row.append(bm.verts.new(q))
        rows.append(row)
    for k in range(2):
        for i in range(5):
            j = (i + 1) % 5
            tone = (2, 1, 1, 0, 0)[(i + seed) % 5]
            face(bm, (rows[k][i], rows[k][j], rows[k + 1][j]), tone)
            face(bm, (rows[k][i], rows[k + 1][j], rows[k + 1][i]), max(0, tone - (k == 0)))
    face(bm, rows[2], 2)
    face(bm, rows[0][::-1], 0)
    finish(bm)


def ice_wall(xs, tops, seed=5):
    """A glacier front: ribs that stand out, cracks that go in, all one piece, and one snow cap over all of it."""
    g = np.random.default_rng(seed)
    n = len(xs)
    levels = (0., .2, .47, .74, 1.)
    kind = [("flat", "rib", "flat", "crack")[i % 4] for i in range(n)]
    lean = [float(g.uniform(1.5, 6.0)) for _ in range(n)]
    bm = bmesh.new()
    front, back, top_y = [], [], []
    for i, (x, h) in enumerate(zip(xs, tops)):
        out = {"rib": -2.3, "flat": 0., "crack": 2.6}[kind[i]] * float(g.uniform(.5, 1.25))
        col = []
        for k, t in enumerate(levels):
            jx = 0 if i in (0, n - 1) else float(g.uniform(-1.3, 1.3))
            jz = 0 if k in (0, 4) else float(g.uniform(-.14, .14)) * h
            y = -7.4 + out * (1 - .25 * t) + 2.2 * t + float(g.uniform(-.7, .7))
            col.append(bm.verts.new((max(-20.6, min(20.6, x + jx + (lean[i] * (t - .45) if 0 < i < n - 1 else 0))), max(-9.8, y), h * t + jz)))
        front.append(col)
        top_y.append(col[-1].co.y)
        ridge = float(np.interp(x, (-21., -12., -2., 9., 21.), (6.8, 9.2, 7.2, 9.0, 6.6)))          # a few broad planes at the back
        back.append([bm.verts.new((x, ridge - 1.6 * t + (.7 if k == 1 else 0), h * t)) for k, t in enumerate((0., .55, 1.))])
    for i in range(n - 1):
        a, b = front[i], front[i + 1]
        pair = {kind[i], kind[i + 1]}
        base = 0 if "crack" in pair else 2 if (kind[i + 1] == "rib") else 1
        if i % 3 == 0:
            base = max(0, base - 1)
        for k in range(4):
            quad = (a[k], b[k], b[k + 1], a[k + 1])
            tris = ((0, 1, 2), (0, 2, 3)) if g.random() < .5 else ((0, 1, 3), (1, 2, 3))
            for j, t in enumerate(tris):
                m = base
                if "crack" in pair and k == 0:
                    m = 4 if j == 0 else 0
                elif g.random() < .25:
                    m = min(2, max(0, base + (1 if j else -1)))
                face(bm, [quad[q] for q in t], m)
        c, d = back[i], back[i + 1]
        for k in range(2):
            face(bm, (d[k], c[k], c[k + 1], d[k + 1]), 1)
        face(bm, (a[-1], b[-1], d[-1], c[-1]), 1)
    for f, r, turned_ in ((front[0], back[0], False), (front[-1], back[-1], True)):
        ring = list(f) + list(r)[::-1]
        face(bm, ring[::-1] if turned_ else ring, 1)
    top_b = [b_[-1].co.y for b_ in back]
    top_fx = [c_[-1].co.x for c_ in front]
    finish(bm)
    # the cap: one soft slab that follows the tops and hangs over the front in tongues
    rings = []
    for i, (x, h) in enumerate(zip(xs, tops)):
        y, yb = top_y[i], top_b[i]
        hang = float(g.uniform(1.6, 3.4)) if i % 2 else float(g.uniform(.7, 1.4))
        xx = max(-21.0, min(21.0, top_fx[i] + (-.6 if i == 0 else .6 if i == n - 1 else 0)))
        rings.append([(xx, yb + .5, h - .5), (xx, yb, h + .9), (xx, (y + yb) / 2, h + float(g.uniform(1.2, 2.2))), (xx, y + .5, h + 1.3),
                      (xx, y - .8, h + .45), (xx, y - .95, h - hang * .6), (xx, y - .45, h - hang), (xx, y + .5, h - .45)])
    loft(rings, SNOW, 55)
    for i in range(1, n - 1):
        if i % 2:
            icicles((top_fx[i] - .9, top_y[i] - .8, tops[i] - 1.6), (top_fx[i] + .9, top_y[i] - .8, tops[i] - 1.6), 2, 2.8, .4, i)


def peak(cx, cy, rx, ry, h, tip, stations, seed, turn=0.):
    """One leaning mountain of ice: ridges and grooves that run up to a single sharp point."""
    g = np.random.default_rng(seed)
    levels = (0., .2, .43, .66, .85)
    bm = bmesh.new()
    rows = []
    reach = [(1.16 if i % 2 == 0 else .74) * float(g.uniform(.88, 1.1)) for i in range(stations)]
    ang = [turn + i * 2 * pi / stations + float(g.uniform(-.16, .16)) for i in range(stations)]
    for k, t in enumerate(levels):
        row = []
        for i in range(stations):
            s = (1 - t) ** .86 + .05
            j = 1 if k == 0 else float(g.uniform(.8, 1.18))
            zz = h * t + (0 if k == 0 else float(g.uniform(-.075, .075)) * h)
            row.append(bm.verts.new((cx + tip[0] * t + rx * s * reach[i] * j * cos(ang[i]), cy + tip[1] * t + ry * s * reach[i] * j * sin(ang[i]), zz)))
        rows.append(row)
    top = bm.verts.new((cx + tip[0], cy + tip[1], h))
    snowy = lambda i, k: (i % stations) in (0, 1, stations // 2) and k >= 2 or (i % stations) in (5, 6) and k >= 3 or k >= 4 and i % 2 == 0 or k == 1 and i % 4 == 1
    for i in range(stations):
        j = (i + 1) % stations
        ridge = 2 if i % 2 == 0 else 0
        for k in range(len(levels) - 1):
            a, b, c, d = rows[k][i], rows[k][j], rows[k + 1][j], rows[k + 1][i]
            tone = (ridge, 1) if g.random() < .8 else (1, ridge)
            first = 3 if snowy(i, k) and g.random() < .85 else tone[0]
            second = 3 if snowy(i, k) and g.random() < .5 else tone[1]
            if k == 0 and i % 2:
                first = 4
            face(bm, (a, b, c), first)
            face(bm, (a, c, d), second)
        face(bm, (rows[-1][i], rows[-1][j], top), 3 if snowy(i, 4) else ridge or 1)
    face(bm, rows[0][::-1], 0)
    finish(bm)
