"""The hungry plant of Concept_Huge_Plant_Sheet.png: a pot that became too small, a stem like a rope, a head like two big leaves, and vines with friendly flowers.

In studs of the game, and a quarter of that in the model: to the side, height, to the front. Two kinds: Flytrap is the pot, the stem and the head. FlytrapVine is one piece
of vine with its flower and its bud, and up to 46 of it lie on a map, so all four together are small. Joints are in joints_huge.py and in src/run/shared/HugeBodies.luau.
Leaf2 and Leaf3 are Leaf1 again. Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_plant.py [names]
Then whole.py Flytrap FlytrapVine, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../materials"))
from wave7a import *  # noqa: F403
import petals

petals.add()

LIME, LIME_D, LIME_L, VEIN = "lime:skin", "limeD:skin", "limeL:skin", "vein:skin"  # smooth and a little waxy: the leaf surface has wood and moss in it and looked dirty
STALK, STALK_D, GUM, GUM_D = "stalk:leaf", "stalkD:leaf", "gum:skin", "gumD:skin"
PETAL, PETAL_L, POLLEN, POT = "petal:velvet", "petalL:velvet", "pollen:velvet", "pot:adobe"
K = .25
FREE = {"ground": None, "reach": .3}


def g(x, y, z):
    return Vector((x * K, -z * K, y * K))


def E(c, r):
    return B(tuple(g(*c)), (r[0] * K, r[2] * K, r[1] * K))


def studs(p):
    return p[:, 0] / K, p[:, 2] / K, -p[:, 1] / K


mass = partial(mass, lo=(-2.6, -4.6, -1), hi=(2.6, 1.6, 10.5))


def ribbon(pts, wide, across, m, thick=.3, smooth=1):
    """A leaf or a petal along a line, flat across it. All in studs."""
    if smooth > 1:
        long = len(pts)
        pts = [Vector(p) for p in curve([Vector(p) for p in pts], smooth)]
        wide = [float(v) for v in np.interp(np.linspace(0, long - 1, len(pts)), range(long), wide)]
    P_ = [g(*p) for p in pts]
    n = len(P_)
    bm, rows = bmesh.new(), []
    side = Vector((across[0], -across[2], across[1])).normalized()
    for i, (p, w) in enumerate(zip(P_, wide)):
        t = (P_[min(n - 1, i + 1)] - P_[max(0, i - 1)]).normalized()
        s = (side - t * side.dot(t)).normalized()
        u = s.cross(t) * thick * K * (.5 if w > .05 else .1)
        rows.append([bm.verts.new(p + s * w * K), bm.verts.new(p + u), bm.verts.new(p - s * w * K), bm.verts.new(p - u)])
    for a, b in zip(rows, rows[1:]):
        for j in range(4):
            bm.faces.new((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]))
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 75)


def leaflet(p, way, up, size, m=LIME):
    """A small leaf on a short stalk, with a fold down the middle. p, way and up in studs."""
    p, d, u = Vector(p), Vector(way).normalized(), Vector(up)
    u = (u - d * u.dot(d)).normalized()
    s = d.cross(u)
    q = lambda a, b, c: g(*(p + (d * a + s * b + u * c) * size))
    bm = bmesh.new()
    top = [bm.verts.new(q(*v)) for v in ((0, 0, 0), (.45, .42, .2), (1.0, .36, .1), (1.5, 0, -.3), (1.0, -.36, .1), (.45, -.42, .2), (.75, 0, .02))]
    low = [bm.verts.new(v.co - g(*u) * .09 * size) for v in top]                                     # with the same fold, or the middle of the top would dip through it
    for i in range(6):
        bm.faces.new((top[i], top[(i + 1) % 6], top[6]))
        bm.faces.new((low[i], low[(i + 1) % 6], top[(i + 1) % 6], top[i]))
        bm.faces.new((low[(i + 1) % 6], low[i], low[6]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 40)


# ---------------------------------------------------------------- the pot

def pot():
    wall = lambda y: 4.5 + .17 * y
    with at((0, 0, 0), scale=K):
        lathe([(0, 0), (4.35, 0), (4.6, .3), (wall(6), 6), (6.1, 6.05), (6.35, 6.3), (6.5, 8.0), (6.3, 8.3), (5.7, 8.3), (5.55, 8), (5.5, 7.5)], POT, n=26, angle=35)
        ico((0, 0, 7.25), (5.55, 5.55, .75), "soil:soil", 2, .12, 1.4, seed=3)
    skin_ = lambda a, y, l=.03: (((6.5 if y > 6.2 else wall(y)) + l) * sin(rad(a)), y, ((6.5 if y > 6.2 else wall(y)) + l) * cos(rad(a)))
    for pts, r in ((((16, 8.3), (12, 7.2), (19, 6.3)), .2), (((19, 6.1), (10, 5.0), (17, 4.1), (6, 3.0), (11, 1.8), (2, .6)), .17), (((10, 5.0), (-4, 4.5), (-13, 5.2), (-22, 4.2)), .13), (((6, 3.0), (-9, 2.4), (-17, 3.1)), .12),
                   (((17, 4.1), (28, 3.7), (36, 4.6), (47, 4.0)), .12), (((28, 3.7), (33, 2.4), (29, 1.3)), .11), (((172, 8.3), (176, 7.0), (168, 6.2)), .17), (((168, 6), (177, 4.6), (166, 3.4), (172, 2.1)), .14), (((177, 4.6), (192, 4.0), (199, 4.8)), .1)):
        pts = [(a - 36 if a < 90 else a, y) for a, y in pts]
        full = [p for (a, b), (c, d) in zip(pts, pts[1:]) for p in ((a, b), ((a + c) / 2 + 1.5, (b + d) / 2))] + [pts[-1]]
        n = len(full)
        sweep([g(*skin_(a, y)) for a, y in full], [r * K * (.35 if i in (0, n - 1) and len(pts) > 3 else 1) for i in range(n)], "woodD:soil", 4, angle=20)
    r = random.Random(3)
    for a0, n, high in ((48, 26, 4.2), (-62, 15, 2.2), (150, 15, 2.6), (232, 20, 3.4)):                # moss climbs up from the ground
        for i in range(n):
            t = r.random()
            a, y = a0 + r.uniform(-20, 20) * (1.1 - t), .35 + high * t
            y = max(0, y - .35)
            tuft(tuple(g(*skin_(a, y, -.12))), (r.uniform(8, 30), 0, a + r.uniform(-40, 40)), r.uniform(.24, .42), r.uniform(.1, .17), ("mossy:moss", "army:moss", "frond:moss")[i % 3], .3, 4, .6, 1)
    for i, a in enumerate((20, 62, 100, 142, 180, 222, 262, 300, 338)):                               # young leaves where the stem comes out
        leaflet((3.2 * sin(rad(a)), 7.5, 3.2 * cos(rad(a))), (sin(rad(a)), .55 + .3 * (i % 2), cos(rad(a))), (0, 1, 0), 2.9 + .6 * (i % 3), (LIME_D, STALK, LIME)[i % 3])
    for i in range(5):                                                                                 # and the feet of the stem
        a = 72 * i + 30
        cord([tuple(g(k * sin(rad(a + s)), y, k * cos(rad(a + s)))) for k, y, s in ((1.0, 9.6, -20), (2.1, 8.5, -5), (3.3, 7.6, 12))], [1.15 * K, .95 * K, .45 * K], STALK if i % 2 else STALK_D, 6, 2)
    tendril([(2.2, 7.6, 1.5), (6.4, 10.4, 2.0), (11.0, 10.8, 1.4), (15.2, 12.6, .6), (17.2, 16, 0), (16.6, 19.2, -.4), (14.5, 19.6, -.4), (13.7, 18.0, -.2), (14.9, 17.0, 0)], 1.15, 1)
    tendril([(-2.2, 7.6, -1), (-5.6, 12.6, -.6), (-9.8, 17.0, -.6), (-14.0, 17.2, -.4), (-16.2, 14.0, 0), (-14.9, 10.9, .5), (-12.5, 10.7, .7), (-11.8, 12.4, .8), (-13.0, 13.2, .8)], 1.25, -1)
    return FREE


def tendril(line_, thick, side):
    """Two strands that reach out of the pot and end in a curl, with leaves but without flowers: a flower is something to close in this game, and these are only its arms."""
    pts = [Vector(p) for p in curve([Vector(p) for p in line_], 3)]
    n = len(pts) - 1
    for s in range(2):
        q, rr = [], []
        for i, p in enumerate(pts):
            t = i / n
            w = thick * (1 - .82 * t)
            d = (pts[min(n, i + 1)] - pts[max(0, i - 1)]).normalized()
            u = Vector((0, 0, 1))
            u = (u - d * u.dot(d)).normalized()
            a = .55 * i + pi * s
            q.append(g(*(p + (u * cos(a) + d.cross(u) * sin(a)) * w * .45)))
            rr.append(w * .66 * K)
        hose(q, rr, [(STALK, STALK_D)[s]], k=6, ends=(.5, .5))
    for j, f in enumerate((.2, .36, .5, .64, .78)):
        i = round(f * n)
        up = 1 if j % 2 else -1
        o = Vector((.35 * side, up, .5)).normalized()
        leaflet(pts[i] + o * thick * (1 - .82 * f) * .8, o, (0, .3, 1), 2.1 - .5 * f, LIME)


# ---------------------------------------------------------------- the stem and the vines: ropes of three strands

def strands(at_, long, thick, n, k, turn_=120 / 6):
    """Three strands wound around a line that begins at at_ and goes to the front. At its end they come together, inside the next piece."""
    x0, y0, z0 = at_
    for s in range(3):
        pts, rr = [], []
        for i in range(n + 1):
            t = i / n
            z = -.5 + (long + .5) * t
            end = max(0, t - .66) / .34
            w = thick * (.9 if i == 0 else 1)
            a = rad(120 * s + turn_ * z)
            pts.append(tuple(g(x0 + w * (.46 - .3 * end ** 2) * cos(a), y0 + w * (.46 - .3 * end ** 2) * sin(a), z0 + z)))
            rr.append(w * (.56 - .1 * end) * K)
        hose(pts, rr, [STALK if s else STALK_D], k=k, ends=(.5, .6))


def stem(i):
    def make():
        y, thick = 7 + 4.6 * i, (6.7 - .48 * i) / 2
        strands((0, y, 0), 6.6, thick, 9, 9)
        for j in range(2):
            a = rad(65 + 150 * i + 180 * j)
            z = 2.1 + 2.6 * j
            o = Vector((cos(a), sin(a), 0))
            leaflet(Vector((0, y, z)) + o * thick * .9, o + Vector((0, 0, .55)), (0, 0, 1), 2.5, LIME)
        return FREE
    return make


def vine(b):
    def make():
        y, z0, thick = .6, 12 * b, 1.16 - .1 * b
        bow = lambda t: (.75 * sin(2 * pi * t), .35 * sin(pi * t))
        pts = [tuple(g(bow(t)[0] * (-1 if b else 1), y + bow(t)[1], z0 - .3 + 13 * t)) for t in np.linspace(0, 1, 9)]
        for s in range(2):                                                                            # two strands that wind around each other
            q = [Vector(p) + Vector((cos(.62 * i + pi * s), 0, sin(.62 * i + pi * s))) * thick * K * (.5 if 0 < i < 8 else .2) for i, p in enumerate(pts)]
            hose(q, [thick * K * v for v in (.66, .74, .72, .76, .72, .75, .72, .68, .5)], [(STALK, STALK_D)[s]], k=6, ends=(.6, .6))
        for j, (t, a) in enumerate(((.3, 25), (.72, 150))):
            p = g(0, 0, 0)
            x, h = bow(t)[0] * (-1 if b else 1), y + bow(t)[1]
            o = Vector((cos(rad(a)), sin(rad(a)), 0))
            leaflet(Vector((x, h, z0 - .3 + 13 * t)) + o * thick * .85, o + Vector((0, .1, .5 - j)), (0, 1, 0), 2.5, LIME)
        return FREE
    return make


# ---------------------------------------------------------------- the head

MOUTH = 29.55                                                                                         # where the two halves meet
UPPER_ = E((0, MOUTH - .3, 6.9), (6.7, 6.4, 8.2))
LOWER_ = E((0, MOUTH + .3, 6.8), (6.5, 5.4, 7.9))


def rim(a, up):
    """A point on the lip: a from the front in degrees."""
    c, r = (6.9, (6.7, 8.2)) if up else (6.8, (6.5, 7.9))
    return Vector((r[0] * sin(rad(a)), MOUTH + (.15 if up else -.15), c + r[1] * cos(rad(a))))


def fringe(up, n, seed):
    """Soft little leaves all around the lip. They hang, curl outwards and never point straight at anybody."""
    r = random.Random(seed)
    s = -1 if up else 1
    for i in range(n):
        a = -122 + 244 * (i + .5) / n + r.uniform(-3, 3)
        p, o = rim(a, up), Vector((sin(rad(a)) * 1.1, 0, cos(rad(a)))).normalized()
        q = Vector((o.z, 0, -o.x))
        long, sway = r.uniform(.65, 1.15), r.choice((-1, 1)) * r.uniform(.35, 1.1)
        if up:
            # outwards like a skirt, not down into the mouth, or it reads as teeth
            pts = [p - o * .5 + Vector((0, .45, 0)), p + o * .55 + Vector((0, .1, 0)), p + o * 1.35 + q * sway * .4 + Vector((0, -.35, 0)) * long, p + o * 2.15 + q * sway + Vector((0, -1.0, 0)) * long, p + o * 2.85 + q * sway * 1.7 + Vector((0, -1.25, 0)) * long, p + o * 3.3 + q * sway * 2.3 + Vector((0, -.75, 0)) * long]
        else:                                                                                         # over the lip and down
            pts = [p - o * .6 - Vector((0, .2, 0)), p + o * .1 + Vector((0, .45, 0)) * long, p + o * .9 + q * sway * .5 + Vector((0, .25, 0)), p + o * 1.45 + q * sway + Vector((0, -.75, 0)) * long, p + o * 1.95 + q * sway * 1.7 + Vector((0, -1.35, 0)) * long, p + o * 2.6 + q * sway * 2.4 + Vector((0, -1.0, 0)) * long]
        ribbon(pts, (.45, .78, .8, .58, .28, .02), q + o * r.uniform(-.5, .5), (LIME, LIME_D)[i % 2], .34, 2)


def veins(form, top, seeds, up):
    """Light ribs that run from the stem over the leaf, as on the sheet."""
    way = (0, 0, -1) if up else (0, 0, 1)
    def lie(pts, r):
        out = []
        for x, z in pts:
            hit = S.touch(form, tuple(g(x, MOUTH + (12 if up else -12), z)), way, 6)
            if hit:
                out.append(Vector(hit) + normal(form, hit) * .03)
        if len(out) > 1:
            sweep(out, [r * K] * (len(out) - 1) + [r * K * .3], VEIN, 4, angle=70)
    lie([(0, z) for z in np.linspace(.8, 14.4, 12)], .24)
    for z0, far in seeds:
        for s in SIDES:
            lie([(s * far * t, z0 + (2.6 + .1 * z0) * t ** 1.4) for t in (0, .17, .34, .5, .67, .84, 1)], .17)
            for t0, fore in ((.36, 1), (.62, -1)):                                                     # and each rib has twigs of its own
                x0, h0 = far * t0, z0 + (2.6 + .1 * z0) * t0 ** 1.4
                lie([(s * (x0 + far * (.03 if fore < 0 else .24) * t), h0 + (2.3 if fore < 0 else 1.9) * t) for t in (0, .5, 1)], .1)


def bigger(f):
    """The head is larger than it was drawn up, around the place where its two halves meet."""
    def build():
        with at(tuple(g(0, MOUTH * -.15, 0)), scale=1.15):
            f()
        return FREE
    return build


def head():
    shell = inter(UPPER_, plane(tuple(g(0, MOUTH, 0)), (0, 0, -1)), k=.06)
    hole = E((0, MOUTH - .9, 7.5), (5.7, 5.2, 7.2))
    seg = lambda p: shell(p) + .055 * np.exp(-(studs(p)[0] / .35) ** 2)                               # a fold down the middle
    form = S.cut(seg, hole, k=.05)
    neck = E((0, MOUTH - .3, 1.3), (5.0, 3.0, 2.7))                                                   # its cheeks: no light falls through behind the jaw
    form = S.join(form, neck, k=.15)
    mass(form, LIME, 1900, (lambda p: hole(p) - .035, GUM_D), fine=92)
    veins(form, 1, ((1.6, 5.6), (4.6, 6.0), (7.8, 5.0), (10.6, 3.2)), True)
    fringe(True, 25, 5)
    # the leaf that curls on top of it
    line_ = [(0, 34.4, 2.6), (0, 35.9, 1.4), (0, 37.6, .9), (0, 39.1, 1.2), (0, 40.1, 2.3), (0, 40.3, 3.7), (0, 39.7, 4.9), (0, 38.6, 5.3), (0, 37.8, 4.7), (0, 37.9, 3.9), (0, 38.5, 3.7)]
    w = (1.1, 1.0, 1.5, 2.3, 2.9, 3.0, 2.5, 1.8, 1.2, .7, .1)
    for s in SIDES:
        ribbon([(s * b * .5, y - .0, z) for (x, y, z), b in zip(line_, w)], [v * .56 for v in w], (1, .1 * s, 0), LIME if s > 0 else LIME_D, .5, 2)
    for a in (-60, -20, 20, 60):                                                                      # sepals where the stem holds it
        leaflet((2.4 * sin(rad(a)), MOUTH + 1.2 + 2.0 * cos(rad(a)), -1.2), (sin(rad(a)) * .7, .6, 1.0), (sin(rad(a)), cos(rad(a)), -.2), 2.5, STALK)
    return FREE


def jaw():
    shell = inter(LOWER_, plane(tuple(g(0, MOUTH, 0)), (0, 0, 1)), k=.06)
    hole = E((0, MOUTH + .9, 7.5), (5.6, 3.6, 7.0))
    bowl = S.cut(shell, hole, k=.05)
    tongue = S.join(*[E((s * 1.9, MOUTH - 2.5, 7.2), (2.5, 1.5, 5.5)) for s in SIDES], k=.05)
    form = S.join(bowl, tongue, k=.04)
    mass(form, LIME, 1250, (lambda p: np.minimum(hole(p) - .035, tongue(p) - .02), GUM), fine=92)
    veins(form, 0, ((2.2, 5.0), (6.0, 5.4), (9.6, 3.8)), False)
    fringe(False, 25, 8)
    return FREE


# ---------------------------------------------------------------- the big leaf

def leaf():
    """Heart-shaped, with two holes that something else ate. It rises out of the pot and hangs over its edge."""
    o = Vector((0, 7, 4))
    R, C = 9, 8                                                                                       # rows along it, columns across
    def rise(z):
        return float(np.interp(z, [-1, 0, 1.5, 3, 5, 7, 9, 11.5], [.2, .9, 2.3, 3.1, 3.2, 2.5, 1.0, -1.2]))
    def point(u, v):                                                                                  # u: 0 at the stalk, 1 at the tip, v: -1 to 1 across
        w = 4.9 * (sin(pi * min(1, (u * .84 + .16)) ** .72) ** .8) * (1 if u < 1 else 0)
        z = 2.0 + 9.3 * u - (1 - u) ** 3 * 2.3 * abs(v) ** 1.2
        x = w * v
        return o + Vector((x, rise(z) + .75 * abs(v) ** 1.4 * (1 - .7 * u) - .55 * abs(v) ** 3 + .12 * sin(u * 9 + v * 4), z))
    P_ = [[point(i / R, 2 * j / C - 1) for j in range(C + 1)] for i in range(R + 1)]
    holes = {(3, 1), (5, 2)}
    bm = bmesh.new()
    top = [[bm.verts.new(g(*p)) for p in row] for row in P_]
    low = [[bm.verts.new(g(*(p - Vector((0, .28, 0))))) for p in row] for row in P_]
    bites = {}
    for i in range(R):
        for j in range(C):
            a, b = [top[i][j], top[i][j + 1], top[i + 1][j + 1], top[i + 1][j]], [low[i][j], low[i][j + 1], low[i + 1][j + 1], low[i + 1][j]]
            if (i, j) in holes:                                                                       # a round hole inside this field
                mid = sum((v.co for v in a), Vector()) / 4
                ia, ib = [bm.verts.new(mid + (v.co - mid) * .55) for v in a], [bm.verts.new(mid + (v.co - mid) * .55 - Vector((0, 0, .07))) for v in a]
                for k in range(4):
                    n = (k + 1) % 4
                    bm.faces.new((a[k], a[n], ia[n], ia[k])), bm.faces.new((b[n], b[k], ib[k], ib[n]))
                    bm.faces.new((ia[k], ia[n], ib[n], ib[k])).material_index = 1
            else:
                bm.faces.new(a)
                bm.faces.new(b[::-1]).material_index = 2
    for i in range(R):
        for j in (0, C):
            bm.faces.new((top[i][j], top[i + 1][j], low[i + 1][j], low[i][j])).material_index = 1
    for j in range(C):
        bm.faces.new((top[0][j], top[0][j + 1], low[0][j + 1], low[0][j])).material_index = 1           # the other end is the tip, a single point
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.002)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [LIME_D, "trunk:leaf", STALK], 60)
    lift = Vector((0, .07, 0))
    sweep([g(*(o + Vector(p))) for p in ((0, .2, -.9), (0, 1.3, .6))] + [g(*(point(u, 0) + lift)) for u in (.02, .2, .4, .6, .8, .97)], [v * K for v in (.42, .36, .3, .25, .2, .16, .12, .04)], VEIN, 5)
    for u, l in ((.06, .5), (.22, .45), (.4, .42), (.58, .36)):
        for s in SIDES:
            sweep([g(*(point(min(.99, u + l * .55 * t), s * .92 * t) + lift)) for t in (0, .33, .66, 1)], [v * K for v in (.16, .14, .1, .03)], VEIN, 3)
    sweep([g(*(point(.02, 0) + lift)), *[g(*(point(-.0 + .0 * t, s * t) + lift)) for s in (1,) for t in (.4, .8)]], [.15 * K, .12 * K, .03 * K], VEIN, 3)
    sweep([g(*(point(.02, 0) + lift)), *[g(*(point(0, -t) + lift)) for t in (.4, .8)]], [.15 * K, .12 * K, .03 * K], VEIN, 3)
    return FREE


# ---------------------------------------------------------------- the flower and the bud

def flower():
    """Seven petals around a face that is glad to see you. It looks to the front, its middle is its joint."""
    c, n = Vector((0, 2, 22)), 7
    for i in range(n):
        a = 2 * pi * i / n
        d, s = Vector((sin(a), cos(a), 0)), Vector((cos(a), -sin(a), 0))
        q = lambda u, v, f: g(*(c + d * u + s * v + Vector((0, 0, f + .12 * (i % 2)))))
        bm = bmesh.new()
        rows = [(1.0, .5, .15), (2.0, 1.02, .3), (2.9, 1.38, .42), (3.55, 1.16, .55), (3.9, .66, .62)]
        T = [[bm.verts.new(q(u, w * v, f + .22 * (1 - abs(v)) * -1 + .28 * abs(v) ** 2)) for v in (-1, 0, 1)] for u, w, f in rows]
        L = [[bm.verts.new(q(u, w * v * .92, f - .55 - .1 * (1 - abs(v)))) for v in (-1, 0, 1)] for u, w, f in rows]
        for r in range(4):
            for k in range(2):
                bm.faces.new((T[r][k], T[r][k + 1], T[r + 1][k + 1], T[r + 1][k]))
                bm.faces.new((L[r][k + 1], L[r][k], L[r + 1][k], L[r + 1][k + 1])).material_index = 1
            for k in (0, 2):
                bm.faces.new((T[r][k], T[r + 1][k], L[r + 1][k], L[r][k]))
        t, l = bm.verts.new(q(4.1, 0, .66)), bm.verts.new(q(4.0, 0, .2))
        for k in range(2):
            bm.faces.new((T[4][k], T[4][k + 1], t))
            bm.faces.new((L[4][k + 1], L[4][k], l)).material_index = 1
        bm.faces.new((T[4][0], t, l, L[4][0])), bm.faces.new((T[4][2], t, l, L[4][2]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, [PETAL_L if i % 2 else PETAL, PETAL], 75)
    face = E((0, 2, 22.3), (1.5, 1.5, .95))
    ball(tuple(g(0, 2, 22.3)), (1.5 * K, .95 * K, 1.5 * K), POLLEN, n=14)
    y = lambda x, h: front(face, x * K, h * K, -12 * K - 4) or -23 * K
    for s in SIDES:
        x, h = s * .48, 2.3
        ball((x * K, front(face, x * K, h * K, -8), h * K), (.17 * K, .1 * K, .27 * K), "ink:eye", n=7)
        ball(((x + .05) * K, front(face, x * K, h * K, -8) - .09 * K, (h + .1) * K), (.06 * K, .05 * K, .07 * K), "snow:eye", n=4)
    pts = [(x, 1.62 + .28 * (x / .55) ** 2) for x in (-.6, -.32, 0, .32, .6)]
    sweep([(x * K, front(face, x * K, h * K, -8) - .004, h * K) for x, h in pts], [.02 * K, .07 * K, .08 * K, .07 * K, .02 * K], "ink:eye", 4)
    with at(tuple(g(0, 2, 21.6)), (90, 0, 0), K):                                                      # what holds it, down to the vine
        lathe([(1.2, .55), (1.75, .2), (1.3, -.35), (.5, -.7), (0, -.7)], STALK, n=8, angle=60)
    sweep([g(0, 2, 21.2), g(0, 1.3, 20.5), g(0, -.3, 20.2), g(0, -1.3, 20.1)], [v * K for v in (.5, .42, .42, .5)], STALK, 5)
    for s in SIDES:
        leaflet((s * .3, .6, 20.4), (s, .55, -.2), (0, .3, 1), 1.9, LIME)
    return FREE


def bud():
    """Shut, and drowsy. Straight up from its joint, because the game tips it over."""
    c, n = Vector((0, 2, 22)), 6
    with at(tuple(g(*c)), (0, 0, 0), K * 1.3):
        ball((0, 0, 1.0), (1.05, 1.05, 1.15), POLLEN, n=9)
        for i in range(n):
            a = 360 * i / n
            with at((0, 0, 0), (0, 0, a)):
                rows = [(-1.5, .55, .35), (-.8, 1.25, .8), (.2, 1.5, .85), (1.1, 1.42, .6), (1.8, 1.3, .04)]
                sheet([[(w * v, -(r - .42 * abs(v) ** 2 * w), z) for v in (-1, 0, 1)] for z, r, w in rows], [.18, .22, .22, .2, .1], PETAL_L if i % 2 else PETAL, angle=60)
            with at((0, 0, 0), (0, 0, a + 30)):
                sheet([[(w * v, -(r - .2 * abs(v)), z) for v in (-1, 0, 1)] for z, r, w in ((-1.75, .35, .25), (-1.3, 1.12, .62), (-.6, 1.62, .5), (.05, 1.72, .03))], .16, STALK, angle=60)
        lathe([(.5, -1.75), (.42, -2.1), (.42, -2.7), (0, -2.75)], STALK, n=6)
    return FREE


if __name__ == "__main__":
    run({**part("Flytrap", {"Pot": pot, **{f"Stem{i + 1}": stem(i) for i in range(5)}, "Head": bigger(head), "Jaw": bigger(jaw), "Leaf1": leaf}),
         **part("FlytrapVine", {"VineA": vine(0), "VineB": vine(1), "Flower": flower, "Bud": bud})})
