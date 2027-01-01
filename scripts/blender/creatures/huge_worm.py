"""The sandworm of Concept_Huge_Sandworm_B.png and its sheet: a mouth of five petals, ten collars of cracked sandstone on dry bellows, and the furrow it
pushes up when it travels under the ground.

Modelled at a sixth of its size, stretched out straight, front towards -Y, L is +X. The petals are modelled shut. Joints are in joints_huge.py and in
src/run/shared/HugeArt.luau. Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_worm.py [names]
Then whole.py Sandworm, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403
import joints_huge as H

SHELL, LIP, CRACK = "crust:carved", "straw:bone", "trunkD:soil"
BELLOW, LEATHER, FELT, BROOM = "brick:leather", "brick:leather", "tomato:velvet", ["cream:cloth", "straw:cloth"]
N = 32


def ahead(y=0):
    """Built with z along the worm, towards the head, from a point on its axis. x stays x, and y is up."""
    return at((0, -y, H.AXIS), (90, 0, 0))


def wobble(seed):
    r = random.Random(seed)
    w = [(k, r.uniform(0, 6.28), r.uniform(.5, 1)) for k in (2, 3, 5, 9)]
    return lambda a: sum(q * sin(k * a + o) for k, o, q in w) / 3


def ring(rows, mats, n=N, wave=None, angle=55, caps=True):
    """(radius, z) rows around z. wave(angle, row) gives (more radius, more z)."""
    bm, V = bmesh.new(), []
    for j, (r, z) in enumerate(rows):
        V.append([])
        for i in range(n):
            a = 2 * pi * i / n
            dr, dz = wave(a, j) if wave else (0, 0)
            V[-1].append(bm.verts.new(((r + dr) * sin(a), -(r + dr) * cos(a), z + dz)))
    for j, (a, b) in enumerate(zip(V, V[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = min(j, len(mats) - 1)
    if caps:
        bm.faces.new(V[0][::-1]).material_index = 0
        bm.faces.new(V[-1]).material_index = len(mats) - 1
    emit(bm, mats, angle)


def split(a, z, way, long, wide, skin_, seed):
    """A crack in a collar: a thin dark wedge that turns a few times and may fork. skin_(a, z) is how far out the collar is there."""
    r = random.Random(seed)
    pts, d = [(a, z)], way
    for _ in range(5):
        a, z = a + sin(d) * long / 5 / 2.3, z + cos(d) * long / 5
        pts.append((a, z))
        d = way + r.uniform(-1.0, 1.0)
    at_ = lambda a, z, up: Vector((sin(a) * (skin_(a, z) + up), -cos(a) * (skin_(a, z) + up), z))
    bm, L, R_ = bmesh.new(), [], []
    for i, (a, z) in enumerate(pts):
        w = wide * (1 - i / 5) ** .7
        q = pts[min(i + 1, 5)][0] - pts[max(i - 1, 0)][0], pts[min(i + 1, 5)][1] - pts[max(i - 1, 0)][1]
        k = math.hypot(q[0] * 2.3, q[1]) or 1
        L.append(bm.verts.new(at_(a + q[1] / k * w / 2.3, z - q[0] * 2.3 / k * w, .012)))
        R_.append(bm.verts.new(at_(a - q[1] / k * w / 2.3, z + q[0] * 2.3 / k * w, .012)) if i < 5 else L[-1])
    for i in range(5):
        vs = [L[i], R_[i], R_[i + 1], L[i + 1]] if i < 4 else [L[i], R_[i], L[i + 1]]
        f = bm.faces.new(vs)
    bm.normal_update()
    if sum(f.normal.dot(Vector((f.calc_center_median().x, f.calc_center_median().y, 0))) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, CRACK, 80)
    if long > .8:
        split(*pts[2], way + r.choice((-1.2, 1.2)), long * .55, wide * .6, skin_, seed + 1)


def collar(r, long, seed, cracks=7, hollow=False):
    """A broad band of old sandstone leather, higher at its front rim. It reaches from z 0 back to -long."""
    w1, w2 = wobble(seed), wobble(seed + 50)
    rows = [(r * .86, -long - .06), (r * .985, -long - .02), (r * 1.02, -long + .1), (r * 1.045, -long * .66), (r * 1.06, -long * .36), (r * 1.06, -.13), (r * 1.03, -.01), (r * .9, .02)]
    wave = lambda a, j: (w1(a + j * .05) * .03 * r * (0 < j < 7), (w2(a) * .1 if j < 3 else w1(a + 2) * .08 if 4 < j < 8 else 0))
    if hollow:                                                                     # the first one: the throat goes down into it
        rows += [(r * .84, -long * .8)]
    ring(rows, [BELLOW, SHELL, SHELL, SHELL, SHELL, SHELL, BELLOW], N, wave, caps=not hollow)
    face = lambda a, z: float(np.interp(z, [q[1] for q in rows[1:7]], [q[0] for q in rows[1:7]])) + w1(a + .2) * .03 * r
    g = random.Random(seed + 9)
    for k in range(cracks):
        a = 2 * pi * (k + g.uniform(.1, .7)) / cracks
        back = k % 2
        split(a, -long + .06 if back else -.1, (0 if back else pi) + g.uniform(-.4, .4), long * g.uniform(.55, 1.5), .034 * r ** .5, face, seed * 31 + k)


def bellows(r, z0, z1, folds, m=BELLOW, n=N, caps=True):
    """Soft even rings like those of an accordion, from z0 back to z1."""
    rows, step = [], (z1 - z0) / folds
    for k in range(folds):
        for t, q in ((0, .9), (.25, 1.0), (.62, 1.0)):
            rows.append((r * q, z0 + step * (k + t)))
    rows.append((r * .9, z1))
    ring(rows[::-1], [m], n, None, 75, caps)


def segment(i):
    def build():
        r, long = H.THICK[i], H.LONG[i]
        after = H.THICK[i + 1] if i < 9 else 0
        with ahead(H.front(i)):
            if i < 9:
                collar(r, long * .58, 11 * i + 3, 8 if i < 5 else 6, i == 0)
                bellows(after * .965, -long * .52, -long * 1.16, 3 if i < 6 else 2)
            else:                                                                   # the blunt end of the tail
                collar(r, long * .42, 99, 5)
                rows = [(r * .9 * cos(t), -long * .36 - r * .98 * sin(t)) for t in (0, .35, .7, 1.05, 1.32)]
                ring(rows[::-1], [LEATHER], N, None, 75)
                with at((0, 0, -long * .36 - r * .93)):
                    ico((0, 0, 0), (.27, .27, .2), SHELL, 1, .15, 1, seed=3)
        if i == 2:
            sign()
        if i == 4:
            awning()
    return build


def sign():
    """A road sign it took along. Nobody can read it any more."""
    y = -H.front(2) + H.LONG[2] * .8
    z = H.AXIS + 2.1
    cord([(.5, y, z - .1), (.52, y - .05, z + .5), (.66, y - .18, z + .78), (1.0, y - .3, z + 1.02), (1.12, y - .32, z + 1.5)], .1, "gunmetal:rustpaint", 8, 3)
    with at((1.18, y - .36, z + 2.05), (-8, 24, 24)):
        rbox_ = lambda s, t, m, yy: plate(soft([(-s, -s * .8), (s, -s * .8), (s, s * .8), (-s, s * .8)], .2, 3, True), t, m, (0, yy, 0), UPRIGHT, .03, 1)
        rbox_(.78, .12, "ink:paint", .03), rbox_(.68, .05, "yellow:rustpaint", -.07)
        for x, zz in ((-.52, .4), (.52, .4), (-.52, -.4), (.52, -.4)):
            cyl((x, -.13, zz), .05, .05, "steel:metal", (90, 0, 0), 0, 6)


def awning():
    """What is left of a market stall, on its left side."""
    y = -H.front(4) + H.LONG[4] * .78
    with at((1.72, y, H.AXIS + .55), (0, 0, 90)):                                   # its front looks to the left of the worm
        n, grid = 8, []
        for t in (0, .5, 1):
            grid.append([(-.95 + 1.9 * j / n, .25 - 1.15 * t, .55 - .62 * t - .1 * t * t + .03 * (j % 2)) for j in range(n + 1)])
        grid.append([(x, yy - .04, z - .2 - .1 * (j % 2)) for j, (x, yy, z) in enumerate(grid[-1])])
        sheet(grid[::-1], .07, ["red:canvas", "cream:canvas"], paint=lambda i, j: j % 2)
        cord([(.72, .3, -.9), (.74, -.35, -.3), (.76, -.84, .0)], .075, "driftw:timber", 6)
        cord([(-.72, .3, -.75), (-.74, -.35, -.25), (-.76, -.84, .0)], .075, "driftw:timber", 6)
        cord([(-.95, -.88, -.05), (.95, -.88, -.05)], .06, "driftw:timber", 6)


# ---------------------------------------------------------------- the head

def head():
    with ahead(0):
        bellows(2.16, .9, -.4, 3, caps=False)
        ring([(1.7, -1.1), (1.96, -.38)], [BELLOW], N, None, 75, False)                # what shows when the head bends
    with ahead(0), at((0, 0, H.HINGE[1] - .62)):
        w = wobble(5)
        ring([(1.7, .28), (2.2, .3), (2.3, .42), (2.3, .58), (2.2, .68), (1.95, .72), (1.72, .74)], [SHELL, LEATHER, FELT, FELT, FELT, FELT], N, lambda a, j: (w(a) * .035 * (0 < j < 6), 0), 55, False)
        # the throat: felt, then three rings that get brighter towards the bottom
        for (r0, z0), (r1, z1), m in (((1.95, .72), (1.5, .78), FELT), ((1.5, .78), (1.28, .58), FELT), ((1.28, .58), (1.14, .1), "orange:velvet"), ((1.14, .1), (1.02, -.2), "drawers:velvet"), ((1.02, -.2), (.98, -.55), "orange:velvet"), ((.98, -.55), (.8, -.85), "drawers:velvet")):
            lathe([(r0, z0), (r1, z1)], m, n=24, inside=z1 < z0, angle=80)
        lathe([(.42, -.84), (.8, -.8)], "g_fire", n=20)
        lathe([(0, -.9), (.42, -.84)], "g_warm", n=12)
        # a broom around it, two rows that lean to the middle
        torus((0, 0, .72), 1.42, .26, "sandstoneD:cloth", n=24, k=7)
        many = 38
        for i in range(many):
            a, k, L = 360 * i / many + rnd.uniform(-1.5, 1.5), i % 2, rnd.uniform(.9, 1.1)
            with at((0, 0, 0), (0, 0, a)), at((0, -1.42, .72), (90, 0, 90)):           # x out of the middle, y to the front: a tuft that is combed over the ring
                arc = [(.52 * L, .02), (.4, .3), (.05, .46 + .05 * k), (-.34, .4 - .06 * k), (-.62 * L, .12 + .1 * k)]
                sweep([(x, y, rnd.uniform(-.04, .04)) for x, y in arc], [.06, .11, .14, .135, .1], BROOM[i * 7 % 3 % 2], 5, angle=80)


def petal(k):
    """One of five: a cushion of leather outside, a sandstone rim, felt inside. Shut, they make a bud."""
    def build():
        deep, r0 = 2.2, H.HINGE[0] + .2
        step = pi / H.PETALS
        nu, nv = 12, 11
        turn_ = 360 * k / H.PETALS
        loops, mats = [], []
        for j in range(nv + 1):
            t = j / nv
            q = (1 - (1 - t) ** 1.55) * 1.44                                       # steps get shorter towards the tip
            bulge = 1 + .17 * sin(min(1, q / 1.2) * pi) ** 1.1
            R_, z = r0 * cos(q) ** .82 * bulge, deep * sin(q) ** 1.05
            fat = .95 * min(1, .25 + 1.9 * t) * (1 - .5 * t ** 3)
            half = step * (.99 + .36 * sin(pi * min(1, t * 1.05)) ** 1.3)                # wider than its share: shut, each one lies over the next
            loop = []
            for i in range(nu + 1):                                                # the outside, thick in the middle like a cushion
                u = -1 + 2 * i / nu
                u = math.copysign(abs(u) ** .85, u)
                s = (1 - abs(u) ** 3.2)
                loop.append((u * half, R_ + fat * (.12 + .5 * s), z + fat * .28 * s * sin(q)))
            loop.append((half * .985, R_ - .22, z - .14 * sin(q))), loop.append((half * .82, R_ - .42, z - .26 * sin(q)))
            for i in range(1, 8):                                                  # the inside, hollow
                u = .82 * (1 - 2 * i / 8)
                s = 1 - (u / .82) ** 2
                loop.append((u * half, R_ - .42 - .12 * s * sin(min(q * 1.3, pi / 2)), z - .26 * sin(q) - .1 * s * sin(q)))
            loop.append((-half * .82, R_ - .42, z - .26 * sin(q))), loop.append((-half * .985, R_ - .22, z - .14 * sin(q)))
            side = .2 * sin(pi * min(1, t * 1.05))
            loops.append([((rr := max(r_ + side * a / half, .02)) * sin(a), -rr * cos(a), zz) for a, r_, zz in loop])
        with ahead(0), at((0, 0, H.HINGE[1]), (0, 0, 180 - turn_)):
            bm = bmesh.new()
            V = [[bm.verts.new(p) for p in loop] for loop in loops]
            n = len(V[0])
            for j, (a, b) in enumerate(zip(V, V[1:])):
                for i in range(n):
                    rim = i in (0, nu - 1) or nu <= i <= nu + 1 or i >= n - 2
                    inside = nu + 2 <= i < n - 2
                    f = bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
                    f.material_index = 1 if rim or j == nv - 1 else 2 if inside else 0
            bm.faces.new(V[0][::-1]).material_index = 2
            bm.faces.new(V[-1]).material_index = 1
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            emit(bm, [LEATHER, LIP, FELT], 62)
    return build


# ---------------------------------------------------------------- the furrow

SOIL, CRUST = "redrock:soil", ["redrock:cliff", "drawers:cliff", "brick:cliff"]
MOUND = (3.5, 8.4, 2.3)                                                           # half as wide, half as long, and how high


def hill(x, y):
    """How high the earth is pushed up. The steep end is in front."""
    t = y / MOUND[1]
    return MOUND[2] * (1 - min(1, abs(t + .45) / (.55 if t < -.45 else 1.45)) ** (2.4 if t < -.45 else 1.15)) * max(0, 1 - (abs(x) / (broad(y) + 1e-6)) ** 2.2)


def broad(y):
    """Half as wide as the furrow is there: a drop with its round end in front."""
    t = y / MOUND[1] + .45
    return MOUND[0] * (max(0, 1 - (t / -.55) ** 2) ** .5 if t < 0 else max(0, 1 - t / 1.47) ** .55)


def cells(seeds, box_):
    """What lies nearer to each seed than to the others, as polygons."""
    out = []
    for i, (x, y) in enumerate(seeds):
        poly = [(max(-broad(y) * 1.06, min(broad(y) * 1.06, a)), max(y - 1.5, min(y + 1.5, b))) for a, b in box_]
        for j, (a, b) in enumerate(seeds):
            if i == j or (a - x) ** 2 + (b - y) ** 2 > 16:
                continue
            nx, ny, d = a - x, b - y, (a * a + b * b - x * x - y * y) / 2
            new = []
            for p, q in zip(poly, poly[1:] + poly[:1]):
                f, g = p[0] * nx + p[1] * ny - d, q[0] * nx + q[1] * ny - d
                if f <= 0:
                    new.append(p)
                if f * g < 0:
                    t = f / (f - g)
                    new.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
            poly = new
            if len(poly) < 3:
                break
        if len(poly) > 2:
            out.append(((x, y), poly))
    return out


def mound():
    g = random.Random(4)
    w, l, h = MOUND
    cols, rows_ = 12, 18
    bm = bmesh.new()                                                               # loose earth below the plates
    V = []
    for j in range(rows_ + 1):
        y = -l * 1.06 + 2.12 * l * j / rows_
        wide = broad(y / 1.06) * 1.12 + .05
        V.append([bm.verts.new((wide * (2 * i / cols - 1), y, max(0, hill(wide * (2 * i / cols - 1) * 1.02, y) - .2) + (.0 if i in (0, cols) or j in (0, rows_) else .05 + .05 * noise.noise(Vector((i, j, 0)))))) for i in range(cols + 1)])
    for a, b in zip(V, V[1:]):
        for i in range(cols):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    emit(bm, SOIL, 60)
    seeds = []
    for j in range(16):
        for i in range(6):
            x, y = (i - 2.5 + .5 * (j % 2 - .5)) * 1.12 + g.uniform(-.27, .27), -l + .55 + j * 1.13 + g.uniform(-.27, .27)
            if hill(x, y) > .12 and abs(x) < broad(y):
                seeds.append((x, y))
    for (x, y), poly in cells(seeds, [(-w, -l), (w, -l), (w, l), (-w, l)]):
        poly = [(max(-w, min(w, a)), b) for a, b in poly if True]
        cx, cy = sum(p[0] for p in poly) / len(poly), sum(p[1] for p in poly) / len(poly)
        poly = [(cx + (a - cx) * .93, cy + (b - cy) * .93) for a, b in poly if math.hypot(a - cx, b - cy) > .12]
        far = max(math.hypot(a - cx, b - cy) for a, b in poly)
        if far > 1.25:                                                            # plates along the edge would be too big
            poly = [(cx + (a - cx) * min(1, 1.15 / math.hypot(a - cx, b - cy)), cy + (b - cy) * min(1, 1.15 / math.hypot(a - cx, b - cy))) for a, b in poly]
        e = .25
        n_ = Vector((hill(cx - e, cy) - hill(cx + e, cy), hill(cx, cy - e) - hill(cx, cy + e), 2 * e)).normalized()
        n_ = (n_ + Vector((g.uniform(-.16, .16), g.uniform(-.16, .16), 0))).normalized()
        top = Vector((cx, cy, hill(cx, cy) + g.uniform(.02, .16)))
        on = lambda a, b, k, d: (Vector((cx + (a - cx) * k, cy + (b - cy) * k, 0)) + Vector((0, 0, top.z - ((cx + (a - cx) * k - cx) * n_.x + (cy + (b - cy) * k - cy) * n_.y) / n_.z)) - n_ * d)
        low = on
        on = lambda a, b, k, d: Vector((low(a, b, k, d).x, low(a, b, k, d).y, max(low(a, b, k, d).z, -.04)))
        bm = bmesh.new()
        rings = [[bm.verts.new(on(a, b, k, d)) for a, b in poly] for k, d in ((.98, .55), (1, .09), (.88, 0))]
        for p, q in zip(rings, rings[1:]):
            for i in range(len(poly)):
                bm.faces.new((p[i], p[(i + 1) % len(poly)], q[(i + 1) % len(poly)], q[i]))
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.normal_update()
        if sum(f.normal.z * f.calc_area() for f in bm.faces) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, g.choice(CRUST), 30)
    for i in range(24):                                                            # stones that rolled down
        a = 2 * pi * (i + g.uniform(-.3, .3)) / 24
        y, s = -cos(a) * l * .98, g.uniform(.24, .62)
        x = math.copysign(broad(y) * (1.0 + g.uniform(-.04, .1)) + .05, sin(a))
        ico((x, y, s * .45), (s * 1.15, s, s * .8), g.choice(CRUST), 1, .35, .8, (g.uniform(-20, 20), 0, g.uniform(0, 180)), flat=True, seed=i)


if __name__ == "__main__":
    W = "Sandworm_"
    run({W + "Head": piece(head), W + "Body": piece(segment(0)), **{f"{W}Seg{i + 1}": piece(segment(i)) for i in range(1, 10)}, **{f"{W}Petal{k + 1}": piece(petal(k)) for k in range(H.PETALS)}, W + "Mound": piece(mound)})
