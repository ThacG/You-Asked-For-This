"""The haunted house of Concept_Huge_HauntedHouse_Sheet.png: crooked plum boards, two gables, a lit room behind its doors, and four table legs to walk on.

Modelled at a sixth of its size, standing, the balls of its feet on z 0, front towards -Y, L is +X. Doors and shutters are modelled shut, the carpet hangs over
the edge. One leg is modelled, the other three are the same piece (LIKE in joints_huge.py). Joints are in joints_huge.py and in src/run/shared/HugeArt.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_house.py [names]
Then whole.py HauntedHouse, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403
import joints_huge as H

BOARDS, TRIM, TRIMD, SLATE, LEG, BRASS, RED_ = ["plum:paintwood", "plumD:paintwood"], "cream:paintwood", "driftw:timber", ["stoneD:slate", "gunmetal:slate", "stoneD:slate", "stone:slate"], "drawersD:walnut", "brass:metal", "drawers:paintwood"
GREEN, LIT = ["moss:moss", "leafA:leaf", "leafB:leaf"], "g_warm"
Z0, Z1 = 4.62, 9.2                                                               # the walls: from, to


def half(z):
    return 2.5 + (z - Z0) * .18


def fore_(z):
    return -.87 - (z - Z0) * .05


def rear(z):
    return 2.05 + (z - Z0) * .12


def quads(faces, mats, angle=35):
    """Loose quads: (points, material number, the way out)."""
    bm = bmesh.new()
    for pts, m, out in faces:
        f = bm.faces.new([bm.verts.new(tuple(p)) for p in pts])
        f.material_index = m
        f.normal_update()
        if f.normal.dot(Vector(out)) < 0:
            f.normal_flip()
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    emit(bm, mats, angle)


def boards(at_, spans, z0, z1, n, out, seed=1):
    """Overlapping boards on a wall. at_(u, z) is a point of it, spans(z) what is solid there as [(u0, u1)]."""
    r, faces, o = random.Random(seed), [], Vector(out).normalized()
    for i in range(n):
        za, zb = z0 + (z1 - z0) * i / n, z0 + (z1 - z0) * (i + 1) / n
        low, top = spans(za + .001), spans(zb - .001)
        for (a, b), (c, d) in zip(low, top):
            if b - a < .05:
                continue
            j = [0, 1] if b - a < 1.6 else [0, r.uniform(.3, .7), 1]
            for t0, t1 in zip(j, j[1:]):
                f, g = lambda t: a + (b - a) * t, lambda t: c + (d - c) * t
                m, e = int(r.random() < .3), r.uniform(.05, .085)
                B0, B1, T0, T1 = Vector(at_(f(t0), za)) + o * e, Vector(at_(f(t1), za)) + o * e, Vector(at_(g(t0), zb)) + o * .01, Vector(at_(g(t1), zb)) + o * .01
                faces += [((B0, B1, T1, T0), m, o), ((Vector(at_(f(t0), za)), Vector(at_(f(t1), za)), B1, B0), m, (0, 0, -1))]
    quads(faces, BOARDS, 20)


def slates(at_, rows, cols, seed=1, thick=.1, jag=.07, m=None):
    """Courses of slates. at_(u, v): u 0..1 along, v 0 at the eaves and 1 at the top. cols may depend on the row."""
    r, faces = random.Random(seed), []
    for j in range(rows):
        n = cols(j) if callable(cols) else cols
        cuts = [0] + [(i + (.5 if j % 2 else 0) + r.uniform(-.14, .14)) / n for i in range(0 if j % 2 else 1, n)] + [1]
        for a, b in zip(cuts, cuts[1:]):
            if b - a < .01:
                continue
            v0, v1 = (j - r.uniform(0, jag * 3) * (j > 0)) / rows, min(1, (j + 1.12) / rows)
            p = [Vector(at_(u, v)) for u, v in ((a, v0), (b, v0), (b, v1), (a, v1))]
            o = (p[1] - p[0]).cross(p[3] - p[0])
            o = o.normalized() if o.length > 1e-6 else Vector((0, 0, 1))
            o = o if o.z > 0 else -o
            h, k = thick * r.uniform(.8, 1.5), r.choice((0, 0, 1, 2, 2, 3))
            B, C, D, E_ = p[0] + o * h, p[1] + o * h, p[2] + o * .025, p[3] + o * .025
            down = (p[0] - p[3]).normalized()
            side = (p[1] - p[0]).normalized()
            faces += [((B, C, D, E_), k, o), ((p[0] - o * .03, p[1] - o * .03, C, B), k, down), ((p[0], B, E_), k, -side), ((p[1], C, D), k, side)]
    quads(faces, m or SLATE, 25)


# ---------------------------------------------------------------- the house

GX, GW, GT = 1.98, 1.88, 2.1                                                      # the two gables: where, half as wide, how high


def swoop(t, high=GT, k=1.4):
    """A gable that gets flatter towards its eaves: t 0 at the ridge, 1 at the eaves."""
    return high * (1 - t) ** k


def front_wall():
    def spans(z):
        if z < Z1:
            w, out = half(z), []
            door = 0 if z > 6.95 else .98 if z < 6.25 else .98 * math.sqrt(max(0, 1 - ((z - 6.25) / .7) ** 2))
            return [(-w, -door), (door, w)]
        t = 1 - ((z - Z1) / GT) ** (1 / 1.4)
        return [(s * GX - GW * t * .93, s * GX + GW * t * .93) for s in (-1, 1)]
    boards(lambda x, z: (x, fore_(z), z), spans, Z0, 6.95, 8, (0, -1, 0), 1)
    boards(lambda x, z: (x, fore_(z), z), spans, 6.95, Z1, 7, (0, -1, 0), 2)
    boards(lambda x, z: (x, fore_(z), z), spans, Z1, Z1 + GT * .97, 6, (0, -1, 0), 3)
    boards(lambda x, z: (x, rear(z), z), lambda z: [(-half(z), half(z))], Z0, Z1, 13, (0, 1, 0), 4)
    for s in SIDES:
        boards(lambda v, z, s=s: (s * half(z), fore_(z) + (rear(z) - fore_(z)) * v, z), lambda z: [(0, 1)], Z0, Z1, 13, (s, 0, 0), 5 + s)
        for y in (fore_, rear):                                                  # corner posts
            sweep([(s * half(z), y(z), z) for z in (Z0, Z1)], .13, TRIM, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)


def windows():
    for s in SIDES:                                                              # the two eyes of the house
        with at((s * GX, fore_(8.45) - .06, 8.42), (-3, s * 3, 0)):
            window(.56, 1.34, 0)
    with at((half(6.9) + .06, .62, 6.95), (0, 0, 90)), at((0, 0, 0), (-9, 0, 0)):
        window(.5, 1.1, 1)
    with at((-half(6.9) - .06, .62, 6.95), (0, 0, -90)), at((0, 0, 0), (-9, 0, 0)):
        window(.5, 1.1, 1)
    with at((.1, rear(7.4) + .05, 7.45), (0, 0, 180)), at((0, 0, 0), (-7, 0, 0)):
        window(.42, .95, 0)
    for a, n in ((1, 9), (-1, 8)):                                               # flower boxes under the side windows
        x = a * (half(6.1) + .3)
        block((x, .62, 6.1), (.42, 1.36, .3), TRIMD, .03)
        flowers_((x, .62, 6.36), (.2, .6, .12), n, .17, a + 4)


def window(w, h, roof):
    """A lit window with curtains. Front towards -Y, the middle of its pane at the origin."""
    block((0, .0, 0), (2 * w, .06, h), LIT, 0)
    pts = [(-w, -h / 2), (w, -h / 2), (w, h / 2 - .18), (w * .55, h / 2 - .03), (0, h / 2 + .03), (-w * .55, h / 2 - .03), (-w, h / 2 - .18)]
    for x in SIDES:
        grid = [[(x * w * a * k, -.07 - .04 * (i % 2), z) for i, a in enumerate((1, .84, .68, .5))] for z, k in ((h * .48, 1), (-.05 * h, 1.04 if False else 1), (-h * .48, 1))]
        grid = [[(x * w * (1 - q * f), -.07 - .035 * (i % 2), z) for i, q in enumerate((0, .2, .4, .62))] for z, f in ((h * .46, 1.25), (0, .85), (-h * .18, .5), (-h * .48, .72))]
        sheet(grid[::-int(x)], .03, "straw:cloth")
        block((x * (w + .07), -.06, -.02), (.16, .2, h + .1), TRIM, .02)
    block((0, -.1, 0), (.07, .08, h), TRIMD, 0), block((0, -.1, -.02), (2 * w, .08, .07), TRIMD, 0)
    block((0, -.12, -h / 2 - .08), (2 * w + .5, .34, .15), TRIMD, .03)
    if roof:
        for x in SIDES:
            with at((x * (w + .1) * .5, -.14, h / 2 + .24), (0, x * 24, 0)):
                block((0, 0, 0), (w + .36, .42, .1), TRIM, .02), block((0, -.02, .08), (w + .42, .46, .08), SLATE[0], .02)
        plate([(-w - .05, h / 2 - .02), (w + .05, h / 2 - .02), (0, h / 2 + .3)], .1, BOARDS[0], (0, -.02, 0), UPRIGHT, 0)
    else:
        arc = [(x, z) for x, z in ((-w - .17, h / 2 - .14), (-w * .55, h / 2 + .06), (0, h / 2 + .13), (w * .55, h / 2 + .06), (w + .17, h / 2 - .14))]
        sweep([(x, -.08, z) for x, z in arc], .12, TRIMD, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)


def flowers_(c, r, n, size, seed):
    g = random.Random(seed)
    for i in range(n):
        p = [c[k] + r[k] * g.uniform(-1, 1) for k in range(3)]
        ico(tuple(p), (size * g.uniform(.8, 1.15),) * 3, ["lilac:foliage", "noteP:foliage", "blob:foliage"][i % 3], 1, .2, 2, seed=i)
    for i in range(n + 2):
        leaf((c[0] + r[0] * g.uniform(-1.5, 1.5), c[1] + r[1] * g.uniform(-1.2, 1.2), c[2] - r[2] * 1.1), (g.uniform(-1, 1), g.uniform(-1, .4), .5), size * 1.3, GREEN[1 + i % 2], g)


def leaf(p, way, size, m, g):
    """One bent leaf, seen from both sides."""
    with toward(Vector(p), Vector(way)), at((0, 0, 0), (0, 0, g.uniform(0, 360)), size):
        sheet([[(-.02, 0, 0), (.02, 0, 0)], [(-.5, .1, .25), (.5, .1, .25)], [(-.04, .34, .95), (.04, .34, .95)]], .03, m)


def main_roof():
    X, Y0, Y1, top, r0 = 3.78, -1.42, 3.0, 11.95, .5                                # eaves to the sides, front, back, ridge
    Zs = lambda v: Z1 - .03 + (top - Z1) * v ** 1.18
    ymid = .72
    low = lambda y: (lambda u, v: (-(X + (r0 - X) * v) + 2 * (X + (r0 - X) * v) * u, y + (ymid - y) * v, Zs(v)))
    # in front it only shows between and above the gables
    slates(low(Y0 + .35), 8, lambda j: 12 - j, 1)
    slates(low(Y1), 8, lambda j: 12 - j, 2)
    for s in SIDES:
        slates(lambda u, v, s=s: (s * (X + (r0 - X) * v), Y0 + .35 + (ymid - Y0 - .35) * v + (Y1 - Y0 - .35) * (1 - v) * u, Zs(v)), 8, lambda j: max(2, 8 - j), 3 + s)
        for y in (Y0 + .35, Y1):                                                  # the ridges of the hips
            cord([(s * (X + (r0 - X) * v), y + (ymid - y) * v, Zs(v) + .07) for v in (.0, .33, .66, 1)], .09, SLATE[1], 5)
        # a soffit and brackets under the eaves
        block((s * 3.42, .8, Z1 - .08), (.62, 4.3, .12), TRIM, .03)
        for i in range(6):
            block((s * 3.45, -.9 + .68 * i, Z1 - .24), (.34, .13, .24), TRIMD, .02)
    cord([(-r0, ymid, top + .05), (r0, ymid, top + .05)], .11, SLATE[1], 6)
    block((0, 2.78, Z1 - .08), (7.3, .5, .12), TRIM, .03)
    for i in range(9):
        block((-3.0 + .75 * i, 2.76, Z1 - .24), (.13, .34, .24), TRIMD, .02)
    block((0, -1.08, Z1 - .04), (.9, .4, .12), TRIM, .03)
    # the round window of the attic
    with at((0, -.72, 10.45), UPRIGHT):
        lathe([(.0, 0), (.4, 0)], LIT, n=16)
        lathe([(.56, -1.0), (.56, .06), (.52, .12), (.42, .12), (.38, .05), (.38, -.1)], [BOARDS[0], TRIM, TRIM, TRIM, TRIM], n=18, angle=50)
        block((0, 0, .04), (.06, .8, .06), TRIMD, 0), block((0, 0, .04), (.8, .06, .06), TRIMD, 0)
    with at((0, -.35, 10.45), UPRIGHT):
        sector(.56, .7, 15, 165, .95, SLATE[1], -.42, .02, 8)


def gable(x0, y0, y1, wide, base, high, rows, cols, seed, finial=True, fine=True):
    """A little roof with a swooping edge, its trim, and a spike on top."""
    lift = .06
    edge = lambda s, t: Vector((x0 + s * wide * t, 0, base + swoop(t, high)))
    for s in SIDES:
        slates(lambda u, v, s=s: edge(s, 1 - v) + Vector((0, y0 + (y1 - y0) * u, lift + .03)), rows, cols, seed + s)
        ts = (0, .17, .36, .57, .79, 1.04)
        pts = [edge(s, t) if t <= 1 else edge(s, 1) + Vector((s * .1, 0, .03)) for t in ts]
        sweep([p + Vector((0, y0 + .02, -.1)) for p in pts], 1, TRIM, section=[(-.16, -.09), (.16, -.09), (.16, .09), (-.16, .09)], angle=30)
        sheet([[p + Vector((0, y, -.01)) for p in pts[::s]] for y in (y1, y0 + .05)], .05, TRIMD)
        if fine:
            for i, t in enumerate((.3, .5, .7, .9)):                                # wooden lace
                p = edge(s, t) + Vector((0, y0 + .03, -.34))
                with at(tuple(p), UPRIGHT):
                    lathe([(.1, -.04), (.13, 0), (.1, .04), (.035, .04), (.035, -.04), (.1, -.04)], TRIM, n=8, angle=60)
                block(tuple(p + Vector((0, 0, -.16))), (.07, .07, .12), TRIM, 0)
    cord([(x0, y0 - .04, base + high + .1), (x0, y1, base + high + .1)], .09, SLATE[1], 5)
    if fine:
        block((x0, y0 + .03, base + high - .62), (.12, .1, 1.0), TRIM, .02), block((x0, y0 + .03, base + high - .72), (.84, .09, .1), TRIM, .02)
        for s in SIDES:
            cord([(x0 + s * .06, y0 + .03, base + high - 1.02), (x0 + s * .24, y0 + .03, base + high - .94), (x0 + s * .33, y0 + .03, base + high - .76)], .045, TRIM, 4)
    if finial:
        lathe([(0, 0), (.15, 0), (.15, .1), (.08, .16), (.08, .26), (.16, .34), (.16, .4), (.07, .47), (0, .92)], TRIMD, (x0, y0 + .06, base + high), n=8, angle=50)


def porch():
    with at((0, 0, 0)):
        gable(0, -2.72, -.95, 2.0, 7.12, 1.0, 4, 5, 31, False, False)
    plate([(-1.55, 7.1), (1.55, 7.1), (.9, 7.45), (0, 7.9), (-.9, 7.45)], .08, "drawers:planks", (0, -2.45, 0), UPRIGHT, 0)
    for s in SIDES:
        x = s * 1.58
        lathe([(.2, 4.6), (.2, 4.95), (.16, 5.0), (.1, 5.06), (.17, 5.35), (.17, 5.5), (.1, 5.9), (.085, 6.5), (.15, 6.56), (.15, 6.64), (.1, 6.7), (.18, 6.9), (.18, 7.12)], TRIMD, (x, -2.42, 0), n=10, angle=45)
        block((x, -1.7, 7.06), (.16, 1.5, .16), TRIM, .02)
        cord([(x - s * .1, -2.44, 6.55), (x - s * .25, -2.44, 6.8), (x - s * .5, -2.44, 6.88), (x - s * .62, -2.44, 7.04)], .06, TRIM, 5)
        ball((x - s * .36, -2.44, 6.62), (.1, .05, .1), TRIM, n=7)
    block((0, -2.44, 7.08), (3.3, .16, .16), TRIM, .02)
    # the lantern
    with at((0, -2.56, 6.72)):
        lathe([(.0, -.2), (.13, -.2), (.17, .14)], LIT, n=6, angle=20)
        lathe([(.0, -.27), (.1, -.27), (.16, -.2), (.1, -.19)], "ink:metal", n=6), lathe([(.16, .13), (.24, .13), (.1, .27), (.04, .3), (.03, .42), (0, .42)], "ink:metal", n=6, angle=20)
        for i in range(6):
            a = pi / 3 * i
            sweep([(.14 * sin(a), -.14 * cos(a), -.2), (.18 * sin(a), -.18 * cos(a), .14)], .018, "ink:metal", 3)
    # the frame of the door
    arc = [(-1.06, 4.62)] + [(-1.06 * cos(t), 6.25 + .8 * sin(t)) for t in np.linspace(0, pi, 9)] + [(1.06, 4.62)]
    sweep([(x, fore_(z) - .05, z) for x, z in arc], 1, TRIM, section=[(-.12, -.13), (.12, -.13), (.12, .13), (-.12, .13)], angle=30)


def room():
    """What is to be seen behind the doors: books, a chair, and everything lit."""
    y1 = .55
    for c, s_, m in (((0, y1, 5.8), (2.5, .08, 2.6), "mustard:plaster"), ((0, -.15, 4.64), (2.5, 1.5, .08), "walnut:planks" if False else "woodD:planks"), ((-1.22, -.15, 5.8), (.08, 1.4, 2.6), "woodD:planks"), ((1.22, -.15, 5.8), (.08, 1.4, 2.6), "woodD:planks"), ((0, -.15, 7.08), (2.5, 1.4, .08), "woodD:planks")):
        block(c, s_, m, 0)
    block((0, y1 - .06, 6.0), (.9, .04, 1.5), LIT, 0)                             # the light at the far end of the hall
    for z in (4.95, 5.45, 5.95, 6.45):                                           # shelves full of books on both sides
        for s in SIDES:
            block((s * .84, y1 - .16, z), (.72, .24, .05), "woodM:wood", 0)
            x, g = .54, random.Random(int(z * 20) + s)
            while x < 1.12:
                w = g.uniform(.07, .15)
                block((s * (x + w / 2), y1 - .16, z + .2), (w * .92, .16, g.uniform(.26, .38)), g.choice(("darkred:leather", "navy:leather", "darkgreen:leather", "mustard:leather")), 0)
                x += w
    with at((.3, -.1, 4.68), (0, 0, -16)):                                        # the armchair
        rbox((0, 0, .26), (.66, .56, .26), "red:velvet", .08, .05, (0, 0, 0), 2, 1), rbox((0, .24, .55), (.66, .18, .74), "red:velvet", .08, .05, (0, 0, 0), 2, 1)
        for s in SIDES:
            rbox((s * .33, -.02, .42), (.16, .54, .34), "red:velvet", .05, .04, (0, 0, 0), 2, 1)
    cyl((-.5, .1, 4.95), .18, .5, "woodM:wood", b=0, n=8), cyl((-.5, .1, 5.3), .03, .3, BRASS, b=0, n=5)
    lathe([(.2, 5.38), (.12, 5.64), (0, 5.64)], LIT, (-.5, .1, 0), n=9)
    torus((0, -.1, 6.55), .26, .025, BRASS, n=10, k=4)                            # the chandelier
    sweep([(0, -.1, 6.55), (0, -.1, 7.05)], .02, BRASS, 4)
    for i in range(5):
        a = 2 * pi * i / 5
        lathe([(0, 0), (.035, 0), (.03, .12), (0, .17)], LIT, (.26 * sin(a), -.1 - .26 * cos(a), 6.57), n=5)
        sweep([(0, -.1, 6.55), (.26 * sin(a), -.1 - .26 * cos(a), 6.55)], .018, BRASS, 3)


PX, PY0, PY1 = 3.75, -2.75, 2.75                                                   # the piece of ground it stands on


def ground():
    block((0, 0, 4.47), (2 * PX, PY1 - PY0, .3), "greyrock:crag", .07)
    lump = lambda p: S.rough(B((0, 0, 4.5), (3.55, 2.6, 1.15)), .16, .7, 3)(p)
    mass(inter(lump, plane((0, 0, 4.34), (0, 0, 1)), k=.03), "soil:soil", 420, fine=60)
    g = random.Random(6)
    for i in range(22):                                                          # torn roots
        a = 2 * pi * (i + g.uniform(-.3, .3)) / 22
        k = g.uniform(.55, .96)
        x, y = 3.4 * k * sin(a), -2.45 * k * cos(a)
        z, l = 4.42 - 1.1 * math.sqrt(max(0, 1 - k * k)), g.uniform(.5, 1.1)
        pts = [(x, y, z + .15)]
        for j in range(1, 4):
            pts.append((x + g.uniform(-.2, .2) + .1 * sin(a) * j, y + g.uniform(-.2, .2), z - l * j / 3))
        sweep(pts, [.07, .055, .035, .008], "trunk:bark", 4)
    r, n = random.Random(9), 0
    for i in range(34):                                                          # moss over the edge
        t = (i + r.uniform(-.4, .4)) / 34 * 2 * (PX + 2.75) * 2
        w, d = 2 * PX, PY1 - PY0
        x, y = (-PX + t, PY0) if t < w else (PX, PY0 + t - w) if t < w + d else (PX - (t - w - d), PY1) if t < 2 * w + d else (-PX, PY1 - (t - 2 * w - d))
        if abs(x) < 1.1 and y < -2:
            continue
        q = r.uniform(.2, .42)
        ico((x, y, 4.56 - .12 * r.random()), (q if abs(y) > 2.7 else .14, q if abs(y) < 2.7 else .14, .17), "moss:moss", 1, .3, 1.5, seed=i)
    fence()
    flowers_((-2.9, -1.75, 5.25), (.5, .36, .36), 12, .3, 2)
    flowers_((3.1, 2.25, 5.0), (.32, .2, .2), 5, .24, 7)
    with at((2.1, -1.62, 4.6)):                                                  # the letterbox
        block((0, 0, .5), (.12, .12, 1.0), TRIMD, .02), block((0, 0, 1.12), (.56, .4, .26), BRASS, .03)
        with at((0, 0, 1.25), (0, 90, 0)):
            cyl((0, 0, 0), .2, .56, BRASS, b=.02, n=12)
        block((0, -.21, 1.2), (.3, .03, .06), "ink:metal", 0)


def fence():
    g = random.Random(12)
    def run_(a, b):
        a, b = Vector(a), Vector(b)
        d = b - a
        n = max(1, round(d.length / .3))
        ang = math.degrees(math.atan2(d.y, d.x))
        for z in (4.86, 5.16):
            with at(tuple((a + b) / 2 + Vector((0, 0, z))), (0, 0, ang)):
                block((0, 0, 0), (d.length, .05, .07), TRIMD, 0)
        for i in range(n + 1):
            post = i in (0, n)
            w, h = (.11, 1.0) if post else (.07, g.uniform(.72, .8))
            with at(tuple(a + d * i / n + Vector((0, 0, 4.58))), (g.uniform(-3, 3), g.uniform(-4, 4), ang)):
                bm = bmesh.new()
                q = .06 if post else .03
                low = [bm.verts.new(p) for p in ((-w, -q, 0), (w, -q, 0), (w, q, 0), (-w, q, 0))]
                mid = [bm.verts.new(p) for p in ((-w, -q, h * .86), (w, -q, h * .86), (w, q, h * .86), (-w, q, h * .86))]
                top = [bm.verts.new((0, -q, h)), bm.verts.new((0, q, h))]
                for k in range(4):
                    bm.faces.new((low[k], low[(k + 1) % 4], mid[(k + 1) % 4], mid[k]))
                bm.faces.new((mid[0], mid[1], top[0])), bm.faces.new((mid[2], mid[3], top[1])), bm.faces.new((mid[1], mid[2], top[1], top[0])), bm.faces.new((mid[3], mid[0], top[0], top[1]))
                emit(bm, TRIMD, 30)
    x, f, r = PX - .12, PY0 + .12, PY1 - .12
    for s in SIDES:
        run_((s * 1.25, f, 0), (s * x, f, 0)), run_((s * x, f, 0), (s * x, r, 0)), run_((s * x, r, 0), (s * 2.5, r, 0))


def vines():
    """Ivy up the corners, and the drainpipe on the back."""
    g = random.Random(15)
    for x, y, out, top in ((-1, "f", (0, -1, 0), 7.4), (1, "f", (0, -1, 0), 6.9), (1, "s", (1, 0, 0), 7.6), (-1, "b", (0, 1, 0), 7.6), (-1, "s", (-1, 0, 0), 6.6)):
        o = Vector(out)
        put = lambda u, z: (Vector((x * (half(z) - u), fore_(z), z)) if y == "f" else Vector((x * half(z), fore_(z) + .2 + u, z)) if y == "s" else Vector((x * (half(z) - u), rear(z), z))) + o * .09
        pts = [put(.25 + .16 * sin(z * 2.3 + x), z) for z in np.linspace(4.65, top, 6)]
        sweep(pts, [.05, .05, .045, .04, .03, .01], "trunk:bark", 4)
        for i in range(13):
            z = 4.8 + (top - 4.8) * (i + g.random()) / 13
            leaf(put(.25 + .16 * sin(z * 2.3 + x) + g.uniform(-.2, .2), z), o + Vector((g.uniform(-.6, .6), g.uniform(-.3, .3), g.uniform(-.9, .1))), g.uniform(.24, .36), GREEN[1 + i % 2], g)
    cord([(2.75, rear(8.9) + .2, 8.95), (2.62, rear(7) + .14, 7.0), (2.6, rear(6.2) + .14, 6.25), (2.3, rear(5.8) + .16, 5.9), (2.28, rear(5) + .16, 4.66)], .09, "gunmetal:rustpaint", 7)
    for z in (8.2, 6.9, 5.2):
        torus((2.7 if z > 8 else 2.62 if z > 6 else 2.28, rear(z) + .15, z), .1, .035, "gunmetal:rustpaint", n=9, k=4)


def body():
    front_wall(), windows(), main_roof(), room(), porch(), ground(), vines()
    for s in SIDES:
        gable(s * GX, -1.62, .7, GW, Z1 - .02, GT, 6, 5, 20 + s)


# ---------------------------------------------------------------- what moves

def door(s):
    """One half of the door, shut. Its hinge is at the side of the frame."""
    y = -.98
    pts = [(.02, 0), (.94, 0), (.94, 1.62)] + [(.94 * cos(t), 1.62 + .68 * sin(t)) for t in (.35, .7, 1.05, 1.35)] + [(.02, 2.3)]
    with at((0, y, Z0 + .04)):
        plate([(s * a, b) for a, b in pts][::s], .1, RED_, (0, 0, 0), UPRIGHT, .02, 1)
        for c, sz in (((.48, .5), (.62, .7)), ((.48, 1.35), (.62, .72))):
            for yy in (-.07, .07):
                block((s * c[0], yy, c[1]), (sz[0], .05, sz[1]), "drawersD:paintwood", .02)
        for yy in (-.14, .14):
            ball((s * .14, yy, 1.02), .08, BRASS, n=8)
        for z in (.35, 1.5):
            block((s * .78, -.07, z), (.3, .04, .09), BRASS, 0)


def shutter(s, which):
    """which: 1 the outer one of its window, -1 the inner one. Shut."""
    w, h = .56, 1.34
    with at((s * GX, fore_(8.45) - .06, 8.42), (-3, s * 3, 0)):
        q = s * which                                                            # the side of the window it hangs on
        x = q * w * .5
        for dx in (-.245, .245):
            block((x + dx, -.24, 0), (.075, .07, h - .06), RED_, .01)
        for z in (-h / 2 + .08, h / 2 - .1):
            block((x, -.24, z), (.5, .07, .12), RED_, .01)
        for i in range(8):
            with at((x, -.235, -h / 2 + .2 + i * (h - .42) / 7), (32, 0, 0)):
                block((0, 0, 0), (.45, .1, .03), "drawersD:paintwood", 0)
        for z in (-.42, .4):
            block((x + q * .2, -.29, z), (.22, .03, .07), BRASS, 0)


def chimney():
    """Crooked bricks. They can jump when it puffs."""
    g = random.Random(3)
    p = Vector((2.72, 1.2, 9.55))
    for i in range(8):
        c = p + Vector((.3 * (i / 7) ** 1.4, 0, i * .27))
        with at(tuple(c), (g.uniform(-2, 2), 5 + 3 * i / 7 + g.uniform(-3, 3), g.uniform(-4, 4))):
            n = 3 if i % 2 else 2
            for k in range(n):
                for y in SIDES:
                    w = .86 / n
                    block((-.43 + w * (k + .5), y * .2, 0), (w * .95, .385, .25), g.choice(("brick:brick", "tomato:brick" if False else "darkred:brick", "brick:brick")), .025)
    c = p + Vector((.36, 0, 8 * .27))
    with at(tuple(c), (0, 9, 2)):
        block((0, 0, .04), (1.12, 1.06, .24), "brick:brick", .05), block((0, 0, .24), (.9, .84, .2), "darkred:brick", .04)
        cyl((0, 0, .36), .24, .12, "ink:paint", b=.02, n=8)
    for q, r_ in (((2.4, .74, 10.3), .2), ((3.2, .8, 9.9), .16), ((2.62, .76, 11.1), .15)):
        ico(q, (r_ * 1.3, .1, r_), "moss:moss", 1, .3, 1.5)


CW = .82


def cloth(rows, m="hullred:velvet"):
    """A strip of carpet with a gold line along both sides."""
    xs = (-CW, -CW * .88, -CW * .78, 0, CW * .78, CW * .88, CW)
    sheet([[(x, y, z + .02 * sin(x * 4 + y * 3)) for x in xs] for y, z in rows], .07, [m, "gold:cloth"], paint=lambda i, j: int(j in (1, 4)))


def carpet():
    cloth([(-.95, 4.7), (-1.5, 4.71), (-2.1, 4.7), (-2.78, 4.73)])


def tongue_():
    cloth([(-2.74, 4.725), (-2.92, 4.66), (-3.02, 4.45), (-3.08, 4.0), (-3.2, 3.55)])
    block((0, -3.19, 3.6), (CW * 1.8, .09, .07), "gold:cloth", .01)
    for i in range(13):
        x = -CW + CW * 2 * i / 12
        cord([(x, -3.2, 3.56), (x * 1.02, -3.25, 3.28)], [.05, .035], "gold:cloth", 4)


# ---------------------------------------------------------------- one leg for all four

LX, LY = 2.55, -1.75


def turned(pts, radii, k=12):
    sweep(curve(pts, 3), [float(v) for v in np.interp(np.linspace(0, 1, (len(pts) - 1) * 3 + 1), np.linspace(0, 1, len(radii)), radii)], LEG, k, angle=60)


def leg():
    with at((LX, LY, 0)):
        lathe([(.0, 4.5), (.62, 4.5), (.64, 4.36), (.58, 4.24), (.5, 4.2)], LEG, n=14, angle=45)
        turned([(0, 0, 4.3), (0, -.04, 3.75), (0, -.16, 3.3), (0, -.3, 2.85)], [.52, .44, .37, .4])
        with toward((0, -.07, 3.66), (0, -.2, -1)):
            torus((0, 0, 0), .42, .07, LEG, n=14, k=5)
        with at((0, -.34, 2.85), (0, 90, 0)):                                      # the knee is a scroll
            lathe([(0, -.4), (.2, -.4), (.24, -.34), (.3, -.4), (.42, -.36), (.48, -.26), (.48, .26), (.42, .36), (.3, .4), (.24, .34), (.2, .4), (0, .4)], LEG, n=16, angle=45)


def shin():
    with at((LX, LY, 0)):
        turned([(0, -.34, 2.85), (0, -.12, 2.35), (0, .0, 1.9), (0, 0, 1.3)], [.38, .33, .3, .33])
        with toward((0, -.02, 2.0), (0, .12, -1)):
            torus((0, 0, 0), .32, .07, LEG, n=14, k=5), torus((0, 0, .13), .3, .045, LEG, n=14, k=4)


def foot():
    with at((LX, LY, 0)):
        ball((0, 0, .5), (.52, .52, .5), "brass:metal", n=16)
        lathe([(.0, 1.5), (.36, 1.5), (.42, 1.44), (.38, 1.37), (.36, 1.2), (.44, 1.1), (.46, 1.04), (.4, .98)], "gold:metal", n=16, angle=45)
        for i in range(8):
            a = 2 * pi * i / 8
            torus((.375 * sin(a), -.375 * cos(a), 1.28), .07, .022, "gold:metal", (90, 0, math.degrees(a)), n=7, k=3)
        for a in (-58, -20, 20, 58, 180):
            d = Vector((sin(rad(a)), -cos(rad(a)), 0))
            up = Vector((0, 0, 1))
            cord([d * .22 + up * 1.08, d * .5 + up * 1.02, d * .68 + up * .76, d * .64 + up * .52, d * .56 + up * .3], [.19, .2, .165, .11, .015], "gold:metal", 7, 2)
        ball((0, 0, .96), (.44, .44, .2), "gold:metal", n=12)


if __name__ == "__main__":
    W = "HauntedHouse_"
    run({W + k: piece(f) for k, f in {"Body": body, "DoorL": partial(door, 1), "DoorR": partial(door, -1), "ShutOutL": partial(shutter, 1, 1), "ShutInL": partial(shutter, 1, -1), "ShutOutR": partial(shutter, -1, 1),
                                      "ShutInR": partial(shutter, -1, -1), "Chimney": chimney, "Carpet": carpet, "Tongue": tongue_, "LegFL": leg, "ShinFL": shin, "FootFL": foot}.items()})
