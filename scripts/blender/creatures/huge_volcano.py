"""The walking volcano of Concept_Huge_Volcano_Sheet.png: a mountain with a sick face, both hands on its belly, a ski hut on one shoulder and a lift on the other.

In studs of the game, and half of that in the model. The mountain is turned from the numbers in scripts/materials/crag.py, which also paints the glow around its cracks. Joints are in
joints_huge.py and in src/run/shared/HugeBodies.luau. Its mouth is there twice, shut and wide open, and its arms are modelled as they lie on the belly.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_volcano.py [names]
Then bake the pieces with scripts/materials/bake.py, and whole.py WalkingVolcano.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../materials"))
from wave7a import *  # noqa: F403
from mathutils.bvhtree import BVHTree
import crag
import hides
import joints_huge as H

hides.add()
crag.add()
S.kit.FAMILIES += hides.NAMES + crag.NAMES

ROCK, HEWN, CLAW, BLUSH, SNOW, WOOD, WOODD, FIR, IRON, FIRE = "basalt:scarp", "basalt:hewn", "clawT:claw", "flush:blush", "drift:drift", "logs:logwall", "logsD:logwall", "fir:fir", "ironG:metal", "g_fire"
INK, IRIS = "ink:eye", "combY:eye"
K, DEEP = .5, crag.DEEP
FREE = {"ground": None, "reach": .5}
mass = partial(mass, lo=(-13, -12, 0), hi=(13, 12, 32))


def g(x, y, z):
    return Vector((x * K, -z * K, y * K))


def E(c, r):
    return B(tuple(g(*c)), (r[0] * K, r[2] * K, r[1] * K))


def studs(p):
    return p[:, 0] / K, p[:, 2] / K, -p[:, 1] / K


def place(joint):
    return Vector([v / K for v in H.JOINTS["WalkingVolcano"][joint]])


def tube(pts, radii, m, k=7, n=1):
    cord([tuple(g(*p)) for p in pts], [r * K for r in radii], m, k, n)


def on(y, a, out=0.0):
    """A place on the mountain: height, degrees from its front to its left, and how far outside."""
    r = float(crag.radius(y, rad(a))) + out
    return Vector((r * sin(rad(a)), y, r * cos(rad(a)) * DEEP))


def hewn(pts, radii, seed, sides=7, lean=.16):
    """Limbs of chipped stone: every stretch is a block with flat sides at odd angles, and round where they meet."""
    rnd_ = np.random.RandomState(seed)
    out = []
    for (a, b), (ra, rb) in zip(zip(pts, pts[1:]), zip(radii, radii[1:])):
        a, b = np.array(g(*a)), np.array(g(*b))
        way = (b - a) / np.linalg.norm(b - a)
        x = np.cross(way, (.3, .1, 1)); x /= np.linalg.norm(x)
        y = np.cross(way, x)
        bone = S.rod(tuple(a), tuple(b), ra * K, rb * K)
        cuts = []
        for row in (.18, .5, .84):
            r = (ra + (rb - ra) * row) * K
            for k in range(sides):
                t = 2 * pi * (k + row * 1.7 + rnd_.uniform(-.2, .2)) / sides
                n = x * cos(t) + y * sin(t) + way * ((ra - rb) * K / np.linalg.norm(b - a) + rnd_.uniform(-lean, lean))
                n /= np.linalg.norm(n)
                cuts.append((n.astype("f"), np.float32((a + (b - a) * row) @ n + r * rnd_.uniform(.83, .94))))

        def one(p, bone=bone, cuts=cuts):
            d = bone(p)
            for n, w in cuts:
                d = -S.smin(-d, -(p @ n - w), .045)
            return d
        out.append(one)
    return S.join(*out, k=.18)


# ---------------------------------------------------------------- the mountain

def turned_rock(heights, n, m, lift=0.0, seed=3, inner=()):
    """The rock between two heights, and the same as a tree for what lies on it. inner: (radius, height) behind its last row."""
    rnd_, bm, rows = np.random.RandomState(seed), bmesh.new(), []
    for i, y in enumerate(heights):
        row = []
        for k in range(n):
            a = 360 * (k + (.5 if i % 2 else 0)) / n + rnd_.uniform(-.22, .22) * 360 / n
            h = y + (rnd_.uniform(-.35, .35) if 0 < i < len(heights) - 1 else 0)
            row.append(bm.verts.new(g(*on(h, a, (lift if i or not lift else -.5) + rnd_.uniform(-.14, .14)))))
        rows.append(row)
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        for k in range(n):
            q = (k + 1) % n
            if i % 2:
                bm.faces.new((a[k], a[q], b[q])), bm.faces.new((a[k], b[q], b[k]))
            else:
                bm.faces.new((a[k], a[q], b[k])), bm.faces.new((a[q], b[q], b[k]))
    last = rows[-1]
    for r, y in inner:
        row = [bm.verts.new(g(r * sin(2 * pi * (k + .5) / n), y + rnd_.uniform(-.2, .2), r * cos(2 * pi * (k + .5) / n) * DEEP)) for k in range(n)]
        for k in range(n):
            bm.faces.new((last[k], last[(k + 1) % n], row[(k + 1) % n], row[k]))
        last = row
    bm.normal_update()
    return bm


def glow(tree, line, wide, m=FIRE, lift=.16):
    """A hot band on the rock: (degrees, height) along it, pointed at its ends."""
    bm, rows, n = bmesh.new(), [], len(line)
    for i, (a, y) in enumerate(line):
        w = wide * min(1, 3.2 * min(i, n - 1 - i) / n + .06) * (.75 + .5 * abs(sin(i * 2.4)))
        row = []
        for s in (-1, 1):
            p = on(y + s * w * .5, a, 3)
            d = Vector((-sin(rad(a)), 0, -cos(rad(a)) * DEEP)).normalized()
            hit = tree.ray_cast(g(*p), g(*d).normalized(), 6)
            q = hit[0] + hit[1] * lift * K if hit[0] else g(*on(y + s * w * .5, a, .3))
            row.append(bm.verts.new(q))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        f = bm.faces.new((a[0], b[0], b[1], a[1]))
    bm.normal_update()
    if sum(f.normal.dot(Vector((*f.calc_center_median()[:2], 0))) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, 80)


def snow(cols, top, low, thick=.9, over=None, rows=(.0, .45, .85)):
    """Snow that has slid down and hangs in lobes. cols: degrees. top and low: heights for an angle. over: rows (radius, height) inside the rim, for the cap."""
    bm, V = bmesh.new(), []
    full = abs(cols[-1] - cols[0]) >= 359
    for j, a in enumerate(cols):
        y1, y0 = top(a), low(a)
        end = 0 if full else min(1, 2.4 * min(j, len(cols) - 1 - j) / len(cols) + (.55 if over else .25))
        fat = thick * (end if not full else 1)
        line = [g(r * sin(rad(a)), h, r * cos(rad(a)) * DEEP) for r, h in (over or ())]
        line += [g(*on(y1 + (y0 - y1) * t, a, fat * (.72 + .5 * t + .2 * sin(a * .11 + t * 4)) if t or over else -.3)) for t in rows]
        line += [g(*on(y0 - .4, a, fat * .8)), g(*on(y0 - .1, a, -.5))]
        V.append([bm.verts.new(p) for p in line])
    if not full:                                                                     # its ends fold into the rock
        for row, j in ((V[0], 0), (V[-1], -1)):
            mid = cols[j] + (-1.2 if j == 0 else 1.2)
            inward = Vector((-sin(rad(mid)), cos(rad(mid)), 0)) * (thick + .5) * K
            V.insert(0 if j == 0 else len(V), [bm.verts.new(v.co + (Vector((0, 0, -1.1)) if k < len(over or ()) else inward)) for k, v in enumerate(row)])
    for a, b in zip(V, V[1:] + ([V[0]] if full else [])):
        for p, q, r, s in zip(a, b, b[1:], a[1:]):
            bm.faces.new((p, s, r, q))
    bm.normal_update()
    f = max(bm.faces, key=lambda f: f.calc_area())
    c = f.calc_center_median()
    if f.normal.dot(Vector((c.x, c.y, 2))) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, SNOW, 75)


def lobes(a, much, seed=0):
    return much * (abs(sin(rad(a) * 6.5 + seed)) ** .8 + .35 * abs(sin(rad(a) * 13 + seed * 2)) ** .8)


def body():
    heights = (10.2, 11.8, 14.4, 16.9, 18.9, 21.2, 23.8, 26.6, 29.6, 32.8, 36.2, 39.8, 43.6)
    bm = turned_rock(heights, 50, ROCK)
    bm.faces.new([v for v in bm.verts[:50]][::-1])
    bm.normal_update()
    tree = BVHTree.FromBMesh(bm)
    emit(bm, ROCK, 24)
    for one in crag.CRACKS:
        n = max(7, int(abs(one[1] - one[0]) / 3.4))
        glow(tree, [tuple(float(v) for v in crag.crack(one, t)) for t in np.linspace(0, 1, n)], one[3] * .8)
    ball(tuple(g(*on(35.1, 0, -.1))), (1.35 * K, 1.1 * K, 1.0 * K), HEWN, n=10)           # its nose
    rng = lambda a, b, d=3.6: [a + d * i for i in range(int((b - a) / d) + 1)]
    snow(rng(-118, -38), lambda a: 31.6 + 1.2 * sin(rad(a * 3)), lambda a: 28.2 - lobes(a, 2.4), .95)       # below the hut
    snow(rng(-152, -122), lambda a: 25.5, lambda a: 23.6 - lobes(a, 2.6, 1), .9)
    snow(rng(56, 138), lambda a: 32.2 + .9 * sin(rad(a * 4)), lambda a: 28.8 - lobes(a, 2.5, 2), .95)       # and below the lift
    return FREE


def rim(a):
    return 51 + .5 * sin(rad(a) * 5) + .35 * sin(rad(a) * 11 + 1)


def crater():
    bm = turned_rock((42.6, 45.2, 48.2, 50.8), 34, ROCK, .2, 8, ((7.2, 51.0), (6.7, 49.9), (6.2, 48.6)))
    tree = BVHTree.FromBMesh(bm)
    emit(bm, ROCK, 30)
    lathe([(6.6 * K, 49.5 * K), (3.4 * K, 49.75 * K), (0, 49.85 * K)], FIRE, n=18, angle=60)
    for x, z, r, y in ((-2.6, 1.2, 1.15, 49.7), (1.0, 2.5, 1.35, 49.7), (2.9, -.6, 1.0, 49.8), (-.6, -1.6, 1.5, 49.8), (-1.2, 3.3, .7, 50.2), (.4, .6, .8, 51.0), (2.1, 1.1, .55, 52.3), (-1.7, -.2, .5, 52.6), (-3.2, -2.2, .8, 49.9)):
        ball(tuple(g(x, y, z * DEEP)), r * K, "g_yellow" if r > .6 else FIRE, n=8)
    glow(tree, [(14 + 2 * sin(i * 1.3), 50.0 - i * .6) for i in range(9)], 1.0)
    glow(tree, [(38 - i * .6, 50.0 - i * .5) for i in range(6)], .6)
    low = lambda a: np.interp(a, (58, 70, 84, 112, 145, 180, 210, 240, 270, 298, 320, 338, 350), (48.8, 44.6, 42.2, 39.6, 37.4, 36.4, 35.2, 33.8, 34.8, 37.4, 41.2, 45.0, 48.6)) - lobes(a, 2.9, .6) * np.interp(a, (58, 84, 322, 350), (.25, 1, 1, .3))
    snow([58 + 3.48 * i for i in range(85)], lambda a: 49.6, low, 1.9, ((6.4, 50.9), (7.4, 52.3), (8.6, 52.0)), (.15, .6, .9))
    return FREE


def smoke():
    rnd_ = np.random.RandomState(5)
    puffs = [((0, 57.2, 0), (6.5, 3.8, 6))]
    for k in range(9):
        a, r = 2 * pi * k / 9, 6.2
        puffs.append(((r * sin(a) * 1.1, 56.0 + rnd_.uniform(-.8, 1.0), r * cos(a) * .9), (rnd_.uniform(2.6, 3.5),) * 3))
    for k in range(5):
        a = 2 * pi * k / 5 + .4
        puffs.append(((3.5 * sin(a), 59.7 + rnd_.uniform(-.4, .6), 3.2 * cos(a)), (rnd_.uniform(2.5, 3.2),) * 3))
    puffs.append(((.3, 61.5, 0), (2.6, 2.3, 2.6)))
    mass(S.join(*(E(c, r) for c, r in puffs), k=.14), "soot:soot", 1100, fine=70)
    return FREE


# ---------------------------------------------------------------- its face

def face(x, y):
    """How far in front its rock is at a place of the face."""
    a = 0.0
    for _ in range(6):
        r = float(np.interp(y, *zip(*crag.PROFILE)))
        a = math.asin(max(-.95, min(.95, x / r)))
    return r * cos(a) * DEEP


def brows():
    for s in SIDES:
        c = (s * 4.2, 41.5, face(s * 4.2, 41.5) + .8)
        mass(hewn([(c[0] - s * 2.9, c[1] + 1.3, c[2] + .5), (c[0] + s * .2, c[1] + .35, c[2] + .15), (c[0] + s * 3.1, c[1] - 1.15, c[2] - .9)], [1.1, 1.35, 1.1], 20 + s, 5), HEWN, 170, fine=48)
    return FREE


def eye(s):
    def make():
        c = place("EyeL" if s > 0 else "EyeR")
        ball(tuple(g(*c)), (2.5 * K, 2.0 * K, 2.4 * K), IRIS, n=16)
        px, py = -s * .45, .1                                                          # it looks a little inward, at whoever is in front
        bm, rows = bmesh.new(), []
        for q, sunk in ((1.05, -.15), (1, 0), (.5, 0)):
            row = []
            for k in range(12):
                x, y = px + 1.05 * q * cos(2 * pi * k / 12), py + 1.25 * q * sin(2 * pi * k / 12)
                z = 2.0 * math.sqrt(1 - (x / 2.5) ** 2 - (y / 2.4) ** 2) + .05 + sunk
                row.append(bm.verts.new(g(c.x + x, c.y + y, c.z + z)))
            rows.append(row)
        for a, b in zip(rows, rows[1:]):
            for k in range(12):
                bm.faces.new((a[k], a[(k + 1) % 12], b[(k + 1) % 12], b[k]))
        bm.faces.new(rows[-1])
        emit(bm, INK, 70)
        x, y = px - .36, py + .5
        ball(tuple(g(c.x + x, c.y + y, c.z + 2.0 * math.sqrt(1 - (x / 2.5) ** 2 - (y / 2.4) ** 2) + .03)), .32 * K, "snow:eye", n=6)
        return FREE
    return make


def cheek(s):
    def make():
        c = place("CheekL" if s > 0 else "CheekR")
        with at(tuple(g(*c)), (0, 0, s * 20), (4.3 * K, 3.4 * K, 3.75 * K)):
            ball((0, 0, 0), 1, BLUSH, n=18)
        return FREE
    return make


def mouth():
    c = place("Mouth")
    mass(S.join(E((c.x - 1.0, c.y + .75, c.z - .5), (1.35, .85, 1.3)), E((c.x + 1.0, c.y + .75, c.z - .5), (1.35, .85, 1.3)), E((c.x, c.y - .75, c.z - .7), (1.5, .8, 1.3)), k=.1), HEWN, 220, fine=44)
    tube([(c.x - 1.9, c.y - .35, c.z - .1), (c.x - .9, c.y + .08, c.z + .5), (c.x, c.y - .15, c.z + .5), (c.x + .9, c.y + .08, c.z + .5), (c.x + 1.9, c.y - .35, c.z - .1)], [.12, .2, .2, .2, .12], INK, 5, 2)
    slope = lambda x, y, out: face(x, y) + out
    for pts, radii in (([(c.x + .7, c.y + .0, c.z + .35), (c.x + 1.5, c.y - .7, c.z + .45), (c.x + 2.0, c.y - 2.0, slope(2.0, 30.4, .5)), (c.x + 2.1, c.y - 3.6, slope(2.1, 28.8, .5)), (c.x + 2.15, c.y - 4.9, slope(2.2, 27.5, .5)), (c.x + 2.15, c.y - 5.6, slope(2.2, 26.8, .5))], [.4, .75, .7, .4, .62, .2]),
                       ([(c.x + 1.9, c.y - .9, c.z + .1), (c.x + 2.9, c.y - 1.9, slope(2.9, 30.5, .35)), (c.x + 3.15, c.y - 3.0, slope(3.1, 29.4, .4)), (c.x + 3.15, c.y - 3.6, slope(3.1, 28.8, .4))], [.5, .45, .45, .15])):
        tube(pts, radii, FIRE, 7, 2)
    return FREE


def mouth_open():
    c = place("Mouth")
    form = S.cut(S.join(E((c.x, c.y - .9, c.z - 1.3), (3.0, 3.7, 2.6)), E((c.x, c.y - 3.2, c.z - .9), (2.2, 1.4, 2.2)), k=.3), E((c.x, c.y - .9, c.z + .6), (1.75, 2.55, 2.6)), k=.12)
    mass(form, BLUSH, 620, (lambda p: E((c.x, c.y - .9, c.z + .6), (1.75, 2.55, 2.6))(p) - .012, "maw2:skin"), fine=64)
    ball(tuple(g(c.x, c.y - 2.5, c.z - .9)), (1.3 * K, .9 * K, .8 * K), FIRE, n=10)
    return FREE


# ---------------------------------------------------------------- limbs

def arm(s):
    def make():
        mass(hewn([(s * 16.8, 28.6, 1.4), (s * 22.3, 22.8, 6.8), (s * 18.4, 21.2, 15.4)], [3.7, 3.9, 3.2], 11, 7), HEWN, 860, fine=84)
        return FREE
    return make


def hand(s):
    """Three fingers and a thumb that hold its belly."""
    def make():
        ray = lambda a, y, out: (s * on(y, a, out).x, y, on(y, a, out).z)
        palm = hewn([(s * 19.0, 21.3, 14.8), ray(36, 21.2, 1.8)], [3.1, 3.3], 31, 7)
        fingers = [S.path([tuple(g(*p)) for p in q], [v * K for v in r], .1) for q, r in (
            ((ray(38, 23.6, 1.8), ray(32, 26.4, 1.5), ray(26, 28.4, 1.5)), (1.7, 1.65, 1.4)),
            ((ray(35, 22.8, 1.8), ray(25, 24.3, 1.9), ray(17, 24.6, 1.4)), (1.7, 1.65, 1.4)),
            ((ray(35, 20.7, 1.8), ray(24, 20.8, 1.9), ray(15.5, 20.7, 1.4)), (1.75, 1.7, 1.4)),
            ((ray(36, 18.9, 1.6), ray(27, 17.5, 1.7), ray(19.5, 17.1, 1.3)), (1.6, 1.55, 1.3)))]
        mass(S.join(palm, *fingers, k=.14), HEWN, 1150, fine=100)
        return FREE
    return make


def leg(s):
    def make():
        c = place("LegL" if s > 0 else "LegR")
        mass(hewn([(c.x, 18.5, c.z), (c.x, 8.4, c.z)], [6.6, 6.0], 41, 8, .1), HEWN, 420, fine=64)
        return FREE
    return make


def shin(s):
    def make():
        c = place("ShinL" if s > 0 else "ShinR")
        ground = plane((0, 0, 0), (0, 0, -1))
        foot = S.join(hewn([(c.x, 9.0, c.z), (c.x, 2.0, c.z)], [5.8, 7.2], 43, 8, .1), E((c.x, 2.2, c.z + 2.6), (6.9, 3.2, 5.2)), k=.4)
        toes_ = [E((c.x + dx, 1.5, c.z + dz), (1.95, 2.3, 2.1)) for dx, dz in ((-5.1, 5.0), (-1.8, 6.9), (1.8, 6.9), (5.1, 5.0))]
        nails_ = S.join(*toes_, k=.02)
        mass(inter(S.join(foot, nails_, k=.06), ground, k=.06), HEWN, 1150, (lambda p: nails_(p) - .04, CLAW), fine=88)
        return FREE
    return make


# ---------------------------------------------------------------- what people have built on it

def hut():
    """A ski hut on stilts, with its windows to the front."""
    with at(tuple(g(*on(33.2, -66, 1.1))), (0, 0, -40), (K, K, K)):                     # inside in studs: x to its side, -y to its front, z up
        for x in (-3.9, 3.9):
            for y in (-3.0, 3.0):
                h = 11 if y < 0 else 6.2
                box((x, y, -.1 - h / 2), (.5, .5, h), WOODD, 0)
        box((0, 0, 0), (9.2, 7.4, .5), WOODD, .06)
        box((.4, .6, 1.95), (6.4, 4.8, 3.5), WOOD, .08)
        for s in SIDES:                                                               # its gables
            bm = bmesh.new()
            pts = [(.4 + s * 3.2, .6 - 2.4, 3.7), (.4 + s * 3.2, .6 + 2.4, 3.7), (.4 + s * 3.2, .6, 5.5)]
            bm.faces.new([bm.verts.new(p) for p in (pts if s > 0 else pts[::-1])])
            emit(bm, WOOD, 30)
        for s in SIDES:
            with at((.4, .6 + s * 1.55, 4.75), (-s * 37, 0, 0)):
                box((0, 0, 0), (7.6, 4.1, .3), WOODD, .05)
                box((0, s * .05, .38), (7.9, 4.3, .55), SNOW, .24)
        box((-1.6, 1.4, 6.3), (1.0, 1.0, 2.2), "basaltD:hewn", .08), box((-1.6, 1.4, 7.45), (1.2, 1.2, .3), SNOW, .1)
        for x in (-1.5, 2.2):
            box((x, -1.85, 2.1), (1.7, .2, 1.6), "g_warm", 0), box((x, -1.98, 2.1), (.14, .1, 1.7), WOODD, 0), box((x, -1.98, 2.1), (1.8, .1, .14), WOODD, 0)
        for s in SIDES:
            box((.4 + s * 3.25, .6, 2.1), (.2, 1.7, 1.6), "g_warm", 0), box((.4 + s * 3.37, .6, 2.1), (.1, .14, 1.7), WOODD, 0)
        for x in (-4.4, -2.2, 0, 2.2, 4.4):
            box((x, -3.5, .85), (.22, .22, 1.3), WOODD, 0)
        for y in (-1.2, 1.2, 3.4):
            for s in SIDES:
                box((s * 4.4, y, .85), (.22, .22, 1.3), WOODD, 0)
        for z in (.85, 1.5):
            box((0, -3.5, z), (9.1, .2, .2), WOOD, 0)
            for s in SIDES:
                box((s * 4.4, 0, z), (.2, 7.1, .2), WOOD, 0)
    return FREE


def fir(y, a, h, turn=0):
    p = on(y, a, 1.0 if y > 34 and a < 0 else -.1)
    with at(tuple(g(*p)), (0, 0, turn), (h * K, h * K, h * K)):
        lathe([(.07, -.1), (.06, .2)], WOODD, n=5)
        for z, r, up in ((.14, .31, .42), (.38, .25, .36), (.62, .18, .38)):
            lathe([(r * .55, z + .05), (r, z), (r * .52, z + up * .5), (0, z + up)], [FIR, FIR, SNOW], n=7, angle=50)


def woods():
    """The firs, and the lift: a station below the crater, a mast, a rope and a chair."""
    for k, (y, a, h) in enumerate(((36.4, -52, 4.6), (34.2, -104, 4.6), (35.6, -112, 4.0), (30.0, -50, 3.6), (25.2, -128, 5.0), (26.4, -142, 4.2), (32.6, 56, 4.4), (33.6, 70, 5.0), (30.6, 64, 3.8), (31.4, 118, 4.6), (30.2, 132, 4.0))):
        fir(y, a, h * 1.28, k * 23)
    with at(tuple(g(*on(42.6, 82, 1.9))), (0, 0, 72), (K, K, K)):
        box((0, 0, 2.4), (4.0, 3.2, .35), WOODD, .05)
        for x in (-1.6, 1.6):
            for y in (-1.2, 1.2):
                h = 9.5 if y < 0 else 5
                box((x, y, 2.3 - h / 2), (.36, .36, h), IRON, 0)
        box((0, 0, 3.7), (3.0, 2.2, 2.2), WOOD, .06), box((0, -1.15, 3.8), (1.5, .14, 1.0), "g_warm", 0), box((1.55, 0, 3.8), (.14, 1.2, 1.0), "g_warm", 0), box((0, 0, 5.0), (3.8, 3.0, .5), SNOW, .2)
    a, b = Vector(on(42.6, 82, 1.9)) + Vector((1.6, 4.9, 0)), Vector(on(32.6, 86, 1.4)) + Vector((.9, 9.2, 0))
    base = Vector(on(32.6, 86, 1.4))
    tube([base + Vector((0, -1.5, 0)), base + Vector((0, 9.6, 0))], [.62, .42], IRON, 8)
    tube([base + Vector((0, 9.3, -1.9)), base + Vector((0, 9.3, 1.9))], [.3, .3], IRON, 6)
    for s in SIDES:
        rope_a, rope_b = a + Vector((0, 0, s * 1.5)), b + Vector((-.9, .5, s * 1.6))
        tube([rope_a, (rope_a + rope_b) / 2 - Vector((0, .5, 0)), rope_b], [.1, .1, .1], INK, 4)
        with toward(g(*rope_b), (0, 1, 0)):
            lathe([(.62 * K, -.14 * K), (.62 * K, .14 * K)], IRON, n=8)
    m = (a + b) / 2 + Vector((-.4, -.3, 1.5))
    tube([m, m - Vector((0, 2.0, 0))], [.1, .1], IRON, 4)
    with at(tuple(g(*(m - Vector((0, 2.9, 0))))), (0, 0, 80), (K, K, K)):
        box((0, 0, 0), (2.3, 1.0, .35), "chair:metal", .1), box((0, .5, .75), (2.3, .25, 1.2), "chair:metal", .08)
        for s in SIDES:
            box((s * 1.1, .2, .9), (.16, .16, 1.9), IRON, 0)
        box((0, .2, 1.85), (2.3, .16, .16), IRON, 0)
    return FREE


if __name__ == "__main__":
    run({"WalkingVolcano_" + k: f for k, f in {"Body": body, "Crater": crater, "Smoke": smoke, "Brows": brows, "EyeL": eye(1), "EyeR": eye(-1), "CheekL": cheek(1), "CheekR": cheek(-1), "Mouth": mouth, "MouthOpen": mouth_open,
         "ArmL": arm(1), "ArmR": arm(-1), "HandL": hand(1), "HandR": hand(-1), "LegL": leg(1), "LegR": leg(-1), "ShinL": shin(1), "ShinR": shin(-1), "Hut": hut, "Woods": woods}.items()})
