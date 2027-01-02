"""The whale of the sky of Concept_Huge_SkyWhale_Sheet.png: a back like the night, a moustache like a broom, a chimney, a weathervane, wings, a tail in three pieces
one behind the other, and a room in its belly.

In studs of the game, and half of that in the model. Two models: SkyWhale is what flies over a place, SkyWhaleRoom is the room, which is only there for whoever sits in it or looks
into its open mouth. Its shape is given by rows of numbers in scripts/materials/nightskin.py, which also paints it. Heights count from the floor of the room, which is 44 studs high.
Joints are in joints_huge.py and in src/run/shared/HugeBodies.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_whale.py [names]
Then bake the pieces with scripts/materials/bake.py, and whole.py SkyWhale SkyWhaleRoom.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../materials"))
from wave7a import *  # noqa: F403
import hides
import joints_huge as H
import nightskin as N

hides.add()
N.add()
S.kit.FAMILIES += hides.NAMES + N.NAMES

NIGHT, CREAM, BROOM, BARN, BRICK, BRASS, GUM = "skyB:nightback", "creamB:pleats", "broom:bristle", "barn:shell", "chim:bricks", "brassW:metal", "gumW:skin"
INK, WHITE, LIT = "ink:eye", "snow:eye", "g_warm"
SOFA, RUG, RIB, PLANK, DARK, ENAMEL, LEAF = "sofa:tufted", "rugC:rugR", "ribW:wood", "plankW:planks", "darkW:wood", "enamel:door", "leafP:leaf"
K, ROOM = .5, N.ROOM
FREE = {"ground": None, "reach": .5}
BASE = [ROOM]                                                                        # 0 while the room is built


def g(x, y, z):
    return Vector((x * K, -z * K, (y + BASE[0]) * K))


def tube(pts, radii, m, k=7, n=1):
    cord([tuple(g(*p)) for p in pts], [r * K for r in radii], m, k, n)


def line(z, row):
    return float(N.along(z, row))


def point(z, a, out=0.0, squeeze=1.0):
    """A place on its skin: how far to the front, and the angle from its back to its left."""
    w, t, b = (line(z, r) for r in (N.WIDE, N.TOP, N.LOW))
    w, hi = (w + out) * squeeze, ((t - b) / 2 + out) * squeeze
    s, c = sin(a), cos(a)
    f = (abs(s) ** 2.25 + abs(c) ** 2.25) ** (-1 / 2.25)                             # a little fuller than an ellipse
    return Vector((w * s * f, (t + b) / 2 + hi * c * f, z))


def pleated(z, a, squeeze=1.0, deep=.34):
    """The same, and below the night it has pleats."""
    p = point(z, a, 0, squeeze)
    if p.y > line(z, N.NIGHT) and z < 13.2:
        return p
    f = min(a, 2 * pi - a) / pi * 11
    return point(z, a, -deep * (1 - abs(sin(pi * f)) ** .55), squeeze)


def angle_at(z, y, squeeze=1.0):
    """The angle at which its skin has this height."""
    lo, hi = 0.0, pi
    for _ in range(30):
        m = (lo + hi) / 2
        lo, hi = (m, hi) if point(z, m, 0, squeeze).y > y else (lo, m)
    return lo


def grid(rows, mats, paint=None, closed=True, inside=False, angle=75, ends=(0, 0)):
    """A skin through rows of points. Its faces look away from its middle, or to it."""
    bm = bmesh.new()
    V = [[bm.verts.new(g(*p)) for p in r] for r in rows]
    n = len(V[0])
    for i, (a, b) in enumerate(zip(V, V[1:])):
        for j in range(n if closed else n - 1):
            q = (j + 1) % n
            bm.faces.new((a[j], a[q], b[q], b[j])).material_index = paint(i, j) if paint else 0
    if ends[0]:
        bm.faces.new(V[0][::-1])
    if ends[1]:
        bm.faces.new(V[-1])
    bm.normal_update()
    total = 0
    for f in bm.faces:                                                               # does it look outward?
        c = f.calc_center_median()
        i = f.verts[0].index
        total += f.normal.dot(c - middle(rows, c)) * f.calc_area()
    if (total < 0) != inside:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, mats, angle)


def middle(rows, c):
    """The middle of the row that is closest."""
    best = None
    for r in rows:
        m = sum((g(*p) for p in r), Vector()) / len(r)
        if best is None or (m - c).length < (best - c).length:
            best = m
    return best


PLEATS = [pi * j / 33 for j in range(15, 52)]                                         # three to a pleat, so that its creases are real
AROUND = [PLEATS[0] * j / 8 for j in range(-7, 8)]
AROUND = [a for a in AROUND if a >= 0] + PLEATS + [a + 2 * pi for a in AROUND if a < 0]
RING = len(AROUND)


def hull(zs, squeeze, **k):
    grid([[pleated(z, a, q) for a in AROUND] for z, q in zip(zs, squeeze)], NIGHT, **k)


def porthole(z, y, r, s):
    a = angle_at(z, y)
    p = point(z, a)
    d = (point(z, a + .02) - point(z, a - .02)).cross(point(z + .2, a) - point(z - .2, a)).normalized()
    if d.x < 0:
        d = -d
    p, d = Vector((p.x * s, p.y, p.z)), Vector((d.x * s, d.y, d.z))
    n = 18 if r > 1.6 else 12 if r > 1 else 8
    with toward(g(*p), (d.x, -d.z, d.y)):
        R = r * K
        lathe([(R * 1.24, -.5 * K), (R * 1.24, .16 * K), (R * 1.12, .34 * K), (R * .95, .3 * K), (R * .9, -.05 * K)], BRASS, n=n, angle=40)
        lathe([(R * .93, .02 * K), (0, .03 * K)], LIT, n=n)
        if r > 1:
            up = Vector(g(0, 1, 0) - g(0, 0, 0)).normalized()
            for turn_ in (0, 90):
                box((0, 0, .08 * K), (R * 1.9, .2 * K, .14 * K), BRASS, 0, rot=(0, 0, turn_ + 0))
        if r > 1.6:
            for k in range(8):
                t = 2 * pi * (k + .5) / 8
                ico((R * 1.17 * cos(t), R * 1.17 * sin(t), .3 * K), .17 * K, BRASS, 0)


def barnacle(z, a, r, s=1, seed=0):
    """A small cone with a hole in it."""
    p = point(z, a)
    q = point(z, a, 2)
    d = (q - p).normalized()
    with toward(g(p.x * s, p.y, p.z), (d.x * s, -d.z, d.y)):
        R = r * K
        lathe([(R * 1.02, -.35 * K), (R * 1.0, R * .25), (R * .72, R * .8), (R * .42, R * .95), (R * .3, R * .6), (0, R * .5)], [BARN, BARN, BARN, "holeW:shell", "holeW:shell"], n=8, angle=60)


def body():
    zs = (13.0, 11.2, 8, 4, 0, -4, -8, -11.5, -14.6, -16.4)
    hull(zs, (.985, 1, 1, 1, 1, 1, 1, 1, .985, .93))
    ring = AROUND
    grid([[pleated(z, a, q) for a in ring] for z, q in ((13.0, .986), (12.8, .9), (8.5, .88))], [CREAM, "gumW:skin"], lambda i, j: i, inside=True)
    wall, hole = [], []                                                              # around its room: from its skin to the wood
    for a in ring:
        p = point(8.6, a, 0, .9)
        lo_, hi_, c = 0.0, 1.0, Vector((0, 4, 8.6))
        for _ in range(24):
            m = (lo_ + hi_) / 2
            q = c + (p - c) * m
            lo_, hi_ = (m, hi_) if q.y > -.9 and (abs(q.x) / 9.6) ** 2.5 + (max(0, q.y) / 11.6) ** 2.33 < 1 else (lo_, m)
        wall.append(p), hole.append(c + (p - c) * lo_)
    grid([wall, hole], "gumW:skin")
    for s in SIDES:
        for z, y, r in N.WINDOWS[:3]:
            porthole(z, y, r, s)
    r_ = np.random.RandomState(8)
    done = []
    for k in range(400):                                                             # they crowd behind its chimney and go on along its back
        z = r_.uniform(-12, 3.6)
        wide = 5.2 if z > -2.6 else max(.8, 3.6 + z * .24)
        x, r = r_.uniform(-wide, wide), r_.uniform(.55, 1.15) * (1 if z > -5 else .75)
        if math.hypot(x, z - 3) < 3.7 + r * .6 or any(math.hypot(x - q[0], z - q[1]) < (r + q[2]) * .86 for q in done) or (z > .5 and abs(x) < 3):
            continue
        done.append((x, z, r))
        if len(done) > 27:
            break
    for x, z, r in done:
        barnacle(z, x / line(z, N.WIDE) * .93, r)
    for s in SIDES:
        for z, y, r in ((10.4, 2.9, 1.1), (8.6, 1.9, 1.15), (8.9, 4.0, .85), (7.4, .5, .9), (11.9, 1.7, .75), (7.0, 2.9, .75), (9.0, .0, .7)):
            barnacle(z, angle_at(z, y), r, s)
    return FREE


# ---------------------------------------------------------------- its head and its jaw

FRONT = (8.6, 11.6, 14.6, 17.6, 20.4, 22.8, 24.9, 26.7, 28.0, 28.9, 29.35)


def lip(z, out=0.0):
    """Where its upper lip ends on its left side."""
    return point(z, angle_at(z, line(z, N.EDGE)), out)


def head():
    rows, n = [], 22
    for i, z in enumerate(FRONT):
        a = angle_at(z, line(z, N.EDGE))
        q = .94 if i == 0 else 1
        rows.append([point(z, a * (2 * j / n - 1), 0, q) for j in range(n + 1)])
    grid(rows, NIGHT, closed=False)
    nose = [Vector((p.x * .55, p.y * .8 + line(29.3, N.EDGE) * .2 + .2, 29.6)) for p in rows[-1]]
    grid([rows[-1], nose], NIGHT, closed=False)
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(g(*p)) for p in nose])
    bm.normal_update()
    if bm.faces[:][0].normal.y > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, NIGHT, 75)
    tips = []                                                                        # a thick lip all around
    for s in SIDES:
        tips.append([lip(z) for z in FRONT[1:]])
    path = [Vector((p.x, p.y, p.z)) for p in tips[0]] + [Vector((0, line(29.4, N.EDGE) + .3, 29.75))] + [Vector((-p.x, p.y, p.z)) for p in tips[0][::-1]]
    sweep([g(p.x * .985, p.y + .25, p.z - .1) for p in path], [.25 * K] + [.62 * K] * (len(path) - 2) + [.25 * K], NIGHT, 7)
    roof = []                                                                        # the roof of its mouth
    for z in FRONT[1:-1]:
        a = angle_at(z, line(z, N.EDGE)) * .985
        roof.append([point(z, a * (2 * j / 12 - 1), -.1, .93) + Vector((0, -.4, -.5)) for j in range(13)])
    grid(roof, GUM, closed=False, inside=True)
    # The broom: bristles that hang from the lip, short at the corners of its mouth
    out, inn = [], []
    full = [(p, 1) for p in tips[0]] + [(Vector((0, line(29.4, N.EDGE), 29.5)), 1)] + [(Vector((-p.x, p.y, p.z)), 1) for p in tips[0][::-1]]
    pts = [Vector(p) for p in curve([p for p, _ in full], 5)]
    m = len(pts)
    top, mid_, low, back = [], [], [], []
    for i, p in enumerate(pts):
        t = min(i, m - 1 - i) / (m * .16)
        long = (2.2 + 2.0 * min(1, t) ** .7) * (1 + .05 * sin(i * 2.1) + .04 * sin(i * 5.3)) - (.34 if i % 2 else 0)
        away = Vector((p.x, 0, max(0, p.z - 14) * .9)).normalized()
        top.append(p + away * .12 + Vector((0, .1, 0)))
        mid_.append(p + away * (.62 if i % 2 else .36) - Vector((0, long * .5, 0)))
        low.append(p + away * (.5 if i % 2 else .28) - Vector((0, long, 0)))
        back.append(p - away * .75 - Vector((0, long * .55, 0)))
    bm = bmesh.new()
    V = [[bm.verts.new(g(*p)) for p in r] for r in (top, mid_, low, back, [p - Vector((p.x * .05, 0, .6)) for p in top])]
    for a, b in zip(V, V[1:]):
        for j in range(m - 1):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    bm.normal_update()
    f = bm.faces[:][m // 2]
    if f.normal.y > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, BROOM, 50)
    for s in SIDES:                                                                  # friendly eyes
        z, y = 15.8, 8.9
        p = point(z, angle_at(z, y))
        c = Vector((s * (p.x - .5), y, z))
        d = Vector((s * .86, .1, .5)).normalized()
        with toward(g(*c), (d.x, -d.z, d.y)):
            ball((0, 0, 0), (1.85 * K, 1.95 * K, 1.65 * K), WHITE, n=16)
        look = Vector((s * .68, .0, .73)).normalized()
        q = c + Vector((look.x * 1.72, look.y * 1.9, look.z * 1.78))
        with toward(g(*q), (look.x, -look.z, look.y)):
            lathe([(1.02 * K, -.42 * K), (.98 * K, -.18 * K), (.6 * K, .02 * K), (0, .1 * K)], INK, n=14, angle=70)
            ball((-.3 * K * s, .42 * K, .02 * K), (.3 * K, .3 * K, .1 * K), WHITE, n=6)
        with toward(g(*(c - d * .25)), (d.x, -d.z, d.y)):                          # the rim of its eyelid
            lathe([(2.1 * K, -1.5 * K), (2.25 * K, -.3 * K), (2.18 * K, .35 * K), (1.85 * K, .5 * K), (1.7 * K, .2 * K)], NIGHT, n=16, angle=80)
    for z, a, r in ((17.2, .12, .8), (18.3, .2, .65), (18.5, .05, .7), (16.2, .2, .55), (12.0, -.35, .7), (12.8, -.45, .6)):
        barnacle(z, a, r)
    return FREE


def pouch(z, a, q):
    f = min(a, 2 * pi - a) / pi * 11
    return point(z, a, -.34 * (1 - abs(sin(pi * f)) ** .55), q)


def jaw():
    """A scoop that hangs on its two hinges, pleated outside, with a soft lip."""
    zs, n = (4.5, 8, 11, 14.5, 18, 21.2, 24, 26.2, 27.6, 28.5), 54
    rim = lambda z: float(np.interp(z, (4.5, 9, 12, 16, 22, 28.5), (-3.5, 1.9, 2.3, 1.7, 1.2, 1.2)))
    fat = lambda z: .9 if z < 6 else .955
    rows, liner, edge = [], [], []
    for z in zs:
        q = fat(z)
        a = angle_at(z, rim(z), q)
        rows.append([pouch(z, a + (2 * pi - 2 * a) * j / n, q) for j in range(n + 1)])
        a = angle_at(z, rim(z) - .2, q * .92)
        liner.append([point(z, a + (2 * pi - 2 * a) * j / 16, 0, q * .92) + Vector((0, 0, -.35)) for j in range(17)])
        edge.append(rows[-1][0])
    rows.append([Vector((p.x * .45, p.y * .8 + .1, 29.0)) for p in rows[-1]])
    grid(rows, CREAM, closed=False)
    bm = bmesh.new()                                                                 # its chin
    bm.faces.new([bm.verts.new(g(*p)) for p in rows[-1]])
    bm.normal_update()
    if bm.faces[:][0].normal.y > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, CREAM, 75)
    grid(liner, GUM, closed=False, inside=True)
    e = edge[1:]
    path = e + [Vector((0, 1.3, 28.95))] + [Vector((-p.x, p.y, p.z)) for p in e[::-1]]
    sweep([g(p.x * .965, p.y, p.z - .15) for p in path], [.55 * K] * len(path), "gumW:skin", 7)
    for s in SIDES:                                                                  # its hinges
        p = point(11.6, angle_at(11.6, -1.2))
        with toward(g(s * (p.x + .05), -1.2, 11.6), (s, 0, 0)):
            lathe([(1.15 * K, -.3 * K), (1.1 * K, .3 * K), (.8 * K, .5 * K), (0, .55 * K)], BRASS, n=12, angle=40)
    return FREE


# ---------------------------------------------------------------- its tail and its wings

def tail():
    zs, q = (-13.9, -14.9, -17.5, -20.5, -23.5, -26.4, -28.6), (.9, .965, 1, 1, 1, .985, .88)
    hull(zs, q, ends=(1, 1))
    for s in SIDES:
        for z, y, r in N.WINDOWS[3:6]:
            porthole(z, y, r, s)
    for z, a, r in ((-15.2, .06, .5), (-17.6, -.05, .55), (-20.5, .04, .45), (-23.4, -.03, .45)):
        barnacle(z, a, r)
    return FREE


def tail_b():
    zs, q = (-25.4, -27.2, -30, -33, -36, -38.6, -40.2), (.84, .96, 1, 1, 1, .98, .86)
    grid([[point(z, 2 * pi * j / 24, 0, k) for j in range(24)] for z, k in zip(zs, q)], NIGHT, ends=(1, 1))
    for s in SIDES:
        for z, y, r in N.WINDOWS[6:]:
            porthole(z, y, r, s)
    return FREE


def blade(spine, chord, thick, s, lumps=0, n=14, round_=1.0, tilt=0.0):
    """A wing: night on top, cream and scalloped below. spine: (x, y, z) along it, chord: how deep it is from its front edge to its back one."""
    pts = [Vector(p) for p in curve([Vector(p) for p in spine], 3)]
    m = len(pts)
    val = lambda row, t: float(np.interp(t, np.linspace(0, 1, len(row)), row))
    rows = []
    for i, p in enumerate(pts):
        t = i / (m - 1)
        c, h = val(chord, t), val(thick, t)
        way = (pts[min(i + 1, m - 1)] - pts[max(i - 1, 0)]).normalized()
        back = Vector((way.z, 0, -way.x)).normalized()                                # to its back edge, level
        if back.z > 0:
            back = -back
        back = (back + Vector((0, -tilt, 0))).normalized()
        up = back.cross(way).normalized()
        if up.y < 0:
            up = -up
        row = []
        for j in range(n):
            a = 2 * pi * j / n
            u, v = cos(a), sin(a)                                                    # u: 1 at its back edge, v: 1 on top
            more = 1 + lumps * abs(sin(pi * t * 7.5)) * max(0, -u) * (1 if v < .3 else .2)
            row.append(p + back * u * c * more + up * v * h * (1 if v > 0 else .95 + 2.2 * lumps * abs(sin(pi * t * 7.5))))
        rows.append([Vector((q.x * s, q.y, q.z)) for q in row])
    grid(rows, [NIGHT, CREAM], lambda i, j: 0 if j < n // 2 - 1 or j == n - 1 else 1, ends=(1, 1))


def fin(s):
    def make():
        blade([(11.0, -.4, 4.2), (16, -1.0, 3.6), (22.5, -3.2, .6), (29, -6.4, -4.6), (34.2, -9.6, -10.2), (35.4, -10.5, -11.8)], (3.9, 5.2, 6.1, 5.9, 4.4, 1.3), (2.0, 2.1, 1.9, 1.6, 1.2, .4), s, .13, 18, tilt=-.55)
        return FREE
    return make


def fluke():
    tube([(0, 16.0, -38.6), (0, 18.8, -41.0), (0, 21.4, -43.0)], [1.9, 2.1, 1.5], NIGHT, 12, 2)
    for s in SIDES:
        blade([(-.5, 20.6, -42.2), (3.4, 22.0, -42.8), (8.2, 23.6, -43.4), (12.4, 26.2, -44.4), (14.6, 30.0, -46.0)], (2.2, 3.6, 4.2, 3.3, .7), (1.3, 1.25, 1.15, .9, .3), s, .1, 14, tilt=-1.5)
    return FREE


# ---------------------------------------------------------------- what stands on its back

def chimney():
    c = (0, 13.2, 3)
    with at(tuple(g(*c)), (0, 0, 0), (K, K, K)):
        lathe([(3.0, 0), (2.95, 5.6), (2.3, 5.6), (2.25, 3.4)], BRICK, n=18, angle=40)
        lathe([(2.25, 3.5), (0, 3.5)], "ink:shell", n=12)
        lathe([(3.2, 4.9), (3.5, 5.1), (3.5, 6.4), (3.25, 6.7), (2.35, 6.7), (2.25, 5.4)], BRASS, n=20, angle=35)
        lathe([(3.45, -.2), (3.3, .7), (2.95, .8)], BRASS, n=18, angle=35)
        for k in range(10):
            a = 2 * pi * k / 10
            ico((3.53 * cos(a), 3.53 * sin(a), 5.75), .24, BRASS, 0)
    return FREE


def vane():
    c = place("Vane")
    with at(tuple(g(*c)), (0, 0, 0), (K, K, K)):
        lathe([(1.9, -.9), (1.9, .1), (1.5, .45), (.55, .7), (.5, 1.2), (.24, 1.35), (.24, 3.4), (.55, 3.6), (.24, 3.9), (.2, 5.0)], BRASS, n=12, angle=45)
        cord([(0, 3.1, 3.0), (0, -3.3, 3.0)], [.17, .17], BRASS, 6)
        plate([(0, .9), (1.3, 0), (0, -.9)], .22, BRASS, (.11, -3.0, 3.0), (90, 0, -90), 0)
        for z in (-.55, 0, .55):
            box((0, 2.9, 3.0 + z), (.16, .9, .2), BRASS, 0, rot=(-35 if z > 0 else 35 if z < 0 else 0, 0, 0))
        hose([(0, -2.4, 5.5), (0, -1.5, 5.75), (0, -.2, 5.8), (0, 1.1, 5.7), (0, 2.1, 6.1), (0, 2.7, 6.9)], [.5, .95, 1.05, .7, .34, .2], BRASS, k=10, n=2)
        for s in SIDES:
            ball((s * .62, 2.95, 7.1), (.75, .42, .16), BRASS, n=8, rot=(20, s * -18, s * -25))
            ball((s * 1.0, -.6, 5.3), (.7, .35, .14), BRASS, n=8, rot=(0, s * 30, s * 20))
    return FREE


def place(joint, who="SkyWhale"):
    v = Vector([q / K for q in H.JOINTS[who][joint]])
    return Vector((v.x, v.y - BASE[0], v.z))


# ---------------------------------------------------------------- the room, with its floor at 0

def arch(a, grow=0.0):
    """Its walls: 0 on its left at the floor, 180 on its right."""
    c, s_ = cos(rad(a)), sin(rad(a))
    return Vector(((9.75 + grow) * math.copysign(abs(c) ** .8, c), (11.7 + grow) * abs(s_) ** .86, 0))


def inroom(f):
    def make():
        BASE[0] = 0
        out = f()
        BASE[0] = ROOM
        return out
    return make


@inroom
def shell():
    """The walls of the room, seen from inside: planks between bent ribs."""
    steps = np.linspace(0, 180, 21)
    zs = (-13.2, -8.8, -4.4, 0, 4.4, 8.7)
    grid([[arch(a) + Vector((0, 0, z)) for a in steps] for z in zs], PLANK, closed=False, inside=True, angle=60)
    bm = bmesh.new()                                                                 # its back wall
    bm.faces.new([bm.verts.new(g(*(arch(a) + Vector((0, 0, -13.2))))) for a in steps])
    bm.normal_update()
    if bm.faces[:][0].normal.y > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, "plankW:planks", 30)
    for z in (-12.9, -6.6, 0, 5.9, 8.6):                                             # its floor goes on in front of it, like a stage
        big = z > 8
        pts = [arch(a, -.12 if not big else .05) + Vector((0, 0, z)) for a in np.linspace(0, 180, 21)]
        sweep([g(*p) for p in pts], .5 * K, RIB, section=[(-1, -.9), (1, -.9), (1, .9), (-1, .9)], angle=30)
    for a in (48, 90, 132):
        p = arch(a, -.3)
        with at(tuple(g(p.x, p.y, -2.2)), (0, 0, 0)):
            box((0, 0, 0), (.8 * K, 21.6 * K, .6 * K), RIB, 0)
    for s in SIDES:                                                                  # portholes from in there
        for z in (3.3, -3.3, -9.9):
            p = arch(28 if s > 0 else 152, -.05)
            d = Vector((-s, -.28, 0)).normalized()
            with toward(g(p.x, p.y, z), (d.x, -d.z, d.y)):
                lathe([(1.75 * K, -.1 * K), (1.7 * K, .3 * K), (1.35 * K, .3 * K), (1.3 * K, .05 * K)], BRASS, n=14, angle=40)
                lathe([(1.34 * K, .08 * K), (0, .09 * K)], LIT, n=14)
    with toward(g(0, 5.9, -13.15), (0, -1, 0)):                                     # the round window to the night, in the back
        lathe([(2.5 * K, 0), (2.45 * K, .45 * K), (1.95 * K, .45 * K), (1.9 * K, .1 * K)], RIB, n=18, angle=40)
        lathe([(1.95 * K, .12 * K), (0, .13 * K)], "dusk:door", n=18)
        for turn_ in (0, 90):
            box((0, 0, .2 * K), (3.9 * K, .22 * K, .2 * K), RIB, 0, rot=(0, 0, turn_))
    return FREE


def books(x, y, z, n, seed, deep=1.0, wide=3.4):
    r = np.random.RandomState(seed)
    mats = ("sofa:cloth", "navy:cloth", "darkgreen:cloth", "cream:cloth", "brassW:cloth", "darkW:cloth")
    at_x = 0
    for _ in range(n):
        w, h = r.uniform(.28, .5), r.uniform(1.15, 1.65)
        if at_x + w > wide:
            break
        box(tuple(g(x + at_x + w / 2, y + h / 2, z)), (w * .94 * K, deep * K, h * K), mats[r.randint(6)], 0)
        at_x += w


def shelf(x, turned_, seed):
    """A shelf that stands along a wall, with books, jars and boxes."""
    with at(tuple(g(x, 0, -11.2)), (0, 0, turned_), (1, 1, 1)):
        for h in (.5, 2.9, 5.3, 7.5):
            box((0, 0, h * K), (4.6 * K, 1.7 * K, .28 * K), DARK, 0)
        for s in SIDES:
            box((s * 2.3 * K, 0, 3.9 * K), (.3 * K, 1.8 * K, 7.8 * K), DARK, 0)
        box((0, .8 * K, 3.9 * K), (4.6 * K, .12 * K, 7.4 * K), RIB, 0)
        old, BASE[0] = BASE[0], 0
        books(-2.1, 3.05, 0, 9, seed), books(-2.1, 5.45, 0, 5, seed + 1, wide=2.0), books(.1, .65, 0, 6, seed + 2, wide=2.0)
        BASE[0] = old
        box((-1.0 * K, 0, 1.3 * K), (1.7 * K, 1.2 * K, 1.2 * K), "tan:paper", .04)
        for k, x_ in enumerate((.7, 1.5)):
            lathe([(.36 * K, 5.45 * K), (.36 * K, 6.5 * K), (.24 * K, 6.65 * K), (.26 * K, 6.9 * K), (0, 6.95 * K)], ("glazeL:ceramic", "crust:ceramic")[k], (x_ * K, 0, 0), n=8, angle=45)


@inroom
def room():
    with at((0, 0, 0), (0, 0, 0), (K, K, K)):                                      # floor: boards, and a rounded front
        pts = [(9.7, 13.2), (9.7, -11.6)] + [(9.7 * cos(rad(a)), -11.6 - 2.3 * sin(rad(a))) for a in range(15, 180, 15)] + [(-9.7, -11.6), (-9.7, 13.2)]
        bm = bmesh.new()
        top = [bm.verts.new((x, y, 0)) for x, y in pts]
        low = [bm.verts.new((x, y, -.9)) for x, y in pts]
        bm.faces.new(top[::-1]), bm.faces.new(low)
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            bm.faces.new((top[i], top[j], low[j], low[i])).material_index = 1
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, [PLANK, RIB], 30)
        with at((0, 1, 0), (0, 0, 0), (1, 1.15, 1)):
            lathe([(7.2, 0), (7.15, .12), (0, .13)], RUG, n=36, angle=30)
    table = lambda r, z: [(r - .12, z), (r, z + .12), (r, z + .3), (r - .1, z + .42), (0, z + .42)]
    with at((0, 1 * K, 0), (0, 0, 0), (K, K, K)):
        lathe(table(2.1, 1.95), RIB, n=20, angle=40)
        for k in range(4):
            a = rad(45 + 90 * k)
            cord([(1.35 * cos(a), 1.35 * sin(a), 2.0), (1.6 * cos(a), 1.6 * sin(a), .1)], [.24, .17], DARK, 6)
        for x, y in ((-1.3, -.6), (1.25, .55)):                                      # two cups
            lathe([(.3, 2.37), (.36, 2.5), (.38, 2.95), (.31, 2.95), (.28, 2.55), (0, 2.55)], "white:ceramic", (x, y, 0), n=10, angle=45)
            sweep([(x + .36 + .24 * sin(t), y, 2.68 + .2 * cos(t)) for t in (.2, 1.0, 1.57, 2.1, 2.9)], .06, "white:ceramic", 5)
    with at(tuple(g(7.25, 0, 6.9)), (0, 0, -38), (K * .85, K * .85, K * .92)):                          # a fridge with notes on it, its door to the middle
        box((0, 0, 3.3), (3.2, 2.9, 6.3), ENAMEL, .34, seg=2)
        box((0, -1.5, 4.55), (3.0, .2, .1), "steel:metal", 0)
        for z, h in ((5.3, 1.0), (3.3, 1.4)):
            box((1.15, -1.66, z), (.2, .3, h), "steel:metal", .05)
        for x, z, m in ((-.5, 5.6, "noteY:paper"), (.2, 3.4, "noteP:paper"), (-.7, 2.9, "noteB:paper"), (-.3, 5.0, "noteG:paper")):
            box((x, -1.47, z), (.62, .05, .62), m, 0, rot=(0, 8 * (x * 3 % 2 - 1), 0))
        for s in SIDES:
            box((s * 1.2, 0, .1), (.5, 2.2, .3), "ink:rubber", 0)
    shelf(-5.9, 24, 3), shelf(5.9, -24, 11)
    with at(tuple(g(0, 0, -12.2)), (0, 0, 0), (K, K, K)):                           # a sideboard under the window
        box((0, 0, 1.5), (5.2, 1.7, 2.6), RIB, .08)
        for s in SIDES:
            box((s * 1.25, -.88, 1.5), (2.2, .1, 2.0), DARK, .04), ico((s * .35, -1.0, 1.5), .14, BRASS, 0)
        box((0, -.05, 2.9), (5.6, 2.0, .24), DARK, .05)
        for x, m, h in ((-2.0, "sofa:cloth", .5), (-1.9, "navy:cloth", .9)):
            box((x, 0, 2.8 + h), (1.3, 1.1, .36), m, 0)
        lathe([(.5, 3.02), (.62, 3.5), (.4, 4.0), (.25, 4.1)], "glazeL:ceramic", (1.9, 0, 0), n=10)
    with at(tuple(g(3.5, 0, -9.3)), (0, 0, 0), (K, K, K)):      # a lamp to read by
        lathe([(1.15, 0), (1.15, .15), (.5, .4), (.16, .6), (.14, 5.3), (.3, 5.4), (0, 5.5)], BRASS, n=12, angle=45)
        lathe([(1.75, 5.1), (1.0, 7.3)], LIT, n=16, angle=50), lathe([(1.0, 7.3), (.9, 7.3), (1.6, 5.1), (1.75, 5.1)], "cream:cloth", n=16, angle=50)
        lathe([(1.8, 5.0), (1.83, 5.12), (1.76, 5.25)], BRASS, n=16)
        lathe([(1.66, 5.25), (0, 5.3)], LIT, n=12, inside=True), ball((0, 0, 6.0), (.7, .7, .9), LIT, n=8)
    top_ = 11.6
    with at(tuple(g(0, 0, .8)), (0, 0, 0), (K, K, K)):                              # the lamp under the ceiling: glass and brass hoops
        cord([(0, 0, top_), (0, 0, 11.1)], [.1, .1], BRASS, 6)
        ball((0, 0, 10.2), (.98, .98, .92), LIT, n=14)
        for k in range(4):
            a = pi * k / 4
            sweep([(1.03 * cos(t) * cos(a), 1.03 * cos(t) * sin(a), 10.2 + .97 * sin(t)) for t in (2 * pi * j / 14 for j in range(14))], .06, BRASS, 4, closed=True)
        lathe([(1.06, 10.12), (1.1, 10.2), (1.06, 10.28)], BRASS, n=18), lathe([(.45, 11.0), (.55, 11.12), (.3, 11.35), (0, 11.35)], BRASS, n=10)
    with at(tuple(g(6.2, 0, 3.4)), (0, 0, 0), (K, K, K)):                            # a plant that hangs down
        cord([(0, 0, 9.3), (0, 0, 7.9)], [.05, .05], BRASS, 4)
        lathe([(.3, 6.7), (.75, 7.0), (.9, 7.8), (.75, 7.8), (0, 7.6)], "brick:ceramic", n=10)
        r = np.random.RandomState(4)
        for k in range(20):
            a, d = 2 * pi * k / 20 * 3.1, r.uniform(.3, 1.3)
            ico((d * cos(a), d * sin(a), 8.0 - (d - .6) * r.uniform(.8, 2.4)), (.42, .42, .2), LEAF, 0, rot=(r.uniform(-50, 50), r.uniform(-50, 50), 0))
        for k in range(5):
            a = 2 * pi * k / 5
            for h in range(4):
                ico((1.05 * cos(a + h * .2), 1.05 * sin(a + h * .2), 7.3 - h * .62), (.34, .34, .26), LEAF, 0, rot=(h * 30, 20, k * 40))
    with at(tuple(g(-7.6, 0, .0)), (0, 0, 0), (K, K, K)):                            # a small table with a lantern
        lathe([(.9, 0), (.3, .25), (.25, 2.6), (1.15, 2.75), (1.15, 2.95), (0, 2.95)], RIB, n=12, angle=40)
        box((0, 0, 3.05), (1.0, 1.0, .16), BRASS, 0), box((0, 0, 3.7), (.66, .66, 1.1), LIT, 0), box((0, 0, 4.35), (1.0, 1.0, .2), BRASS, .05)
        for x in SIDES:
            for y in SIDES:
                box((x * .42, y * .42, 3.7), (.1, .1, 1.2), BRASS, 0)
    return FREE


@inroom
def chair():
    """An armchair with buttons. It stands at its joint and looks to the front."""
    p = place("Chair1", "SkyWhaleRoom")
    with at(tuple(g(p.x, 0, p.z)), (0, 0, 0), (K, K, K)):
        box((0, .1, 1.05), (3.9, 3.5, 1.2), SOFA, .28, seg=2)
        box((0, -.35, 1.85), (2.5, 2.7, .75), SOFA, .3, seg=2)
        back = S.join(S.block((0, 1.35, 3.0), (3.3, 1.2, 3.6), .5), S.ball((-1.05, 1.4, 4.5), (.85, .72, .8)), S.ball((1.05, 1.4, 4.5), (.85, .72, .8)), S.ball((0, 1.4, 4.75), (.95, .72, .8)), k=.25)
        pits = [(x, z) for x, z in ((-1.0, 4.1), (0, 4.1), (1.0, 4.1), (-.5, 3.2), (.5, 3.2))]
        form = S.cut(back, *(S.ball((x, .62, z), .24) for x, z in pits), k=.22)
        mass(form, SOFA, 430, lo=(-3, -2, 0), hi=(3, 3, 6), fine=46)
        for x, z in pits:
            ico((x, .8, z), .15, "darkred:tufted", 0)
        for s in SIDES:
            box((s * 1.72, -.15, 1.9), (.85, 3.2, 1.6), SOFA, .25, seg=2)
            with at((s * 1.78, -.2, 2.75), (90, 0, 0)):
                lathe([(0, 1.72), (.42, 1.7), (.66, 1.5), (.68, -1.5), (.4, -1.6), (0, -1.6)], SOFA, n=12, angle=50)
            for y in (-1.3, 1.5):
                lathe([(.24, 0), (.34, .2), (.28, .5)], DARK, (s * 1.5, y, 0), n=8)
    return FREE


@inroom
def mill():
    p = place("Mill", "SkyWhaleRoom")
    with at(tuple(g(*p)), (0, 0, 0), (K, K, K)):
        lathe([(.78, 0), (.8, .5), (.62, .62), (.78, .78), (.62, .95), (.74, 1.1), (.46, 1.7), (.44, 2.0), (.62, 2.35), (.5, 2.5), (0, 2.5)], RIB, n=14, angle=40)
    return FREE


@inroom
def mill_top():
    p = place("MillTop", "SkyWhaleRoom")
    with at(tuple(g(*p)), (0, 0, 0), (K, K, K)):
        lathe([(.55, -.1), (.66, .05), (.5, .25), (.68, .55), (.62, .95), (.3, 1.15), (.16, 1.2)], RIB, n=14, angle=45)
        lathe([(.16, 1.15), (.3, 1.32), (.3, 1.5), (0, 1.66)], BRASS, n=10, angle=60)
        cord([(0, 0, 1.45), (0, -1.3, 1.55)], [.1, .1], BRASS, 6), ball((0, -1.45, 1.6), (.24, .24, .28), BRASS, n=8)
    return FREE


if __name__ == "__main__":
    run({**{"SkyWhale_" + k: f for k, f in {"Body": body, "Head": head, "Jaw": jaw, "Chimney": chimney, "Vane": vane, "FinL": fin(1), "FinR": fin(-1), "Tail": tail, "TailB": tail_b, "Fluke": fluke}.items()},
         **{"SkyWhaleRoom_" + k: f for k, f in {"Room": room, "Shell": shell, "Chair1": chair, "Mill": mill, "MillTop": mill_top}.items()}})
