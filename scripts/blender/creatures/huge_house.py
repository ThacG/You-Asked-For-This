"""The haunted house of Concept_Huge_HauntedHouse_Sheet.png: crooked plum boards, two gables, a lit room behind its doors, and four table legs to walk on.

Modelled at a sixth of its size, standing, the balls of its feet on z 0, front towards -Y, L is +X. Doors and shutters are modelled shut, the carpet hangs over
the edge. Inside it is one real room, 18 studs wide and deep in the game. Joints are in joints_huge.py and in src/run/shared/HugeBodies.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_house.py [names]
Then whole.py HauntedHouse, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403
import joints_huge as H

BOARDS, TRIM, TRIMD, SLATE, LEG, BRASS, RED_ = ["plum:paintwood", "plumD:paintwood"], "tan:paintwood", "driftw:timber", ["stoneD:slate", "hatblue:slate", "stoneD:slate", "gunmetal:slate"], "drawersD:leather", "brass:metal", "drawers:paintwood"
GREEN, LIT = ["moss:moss", "leafA:leaf", "leafB:leaf"], "g_warm"
Z0, Z1 = 4.62, 9.2                                                               # the walls: from, to


def half(z):
    return 2.5 + (z - Z0) * .18


def fore_(z):
    return -2.5 - (z - Z0) * .05


def rear(z):
    return 2.5 + (z - Z0) * .1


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

GX, GW, GT = 1.98, 1.88, 2.6                                                      # the two gables: where, half as wide, how high


def swoop(t, high=GT, k=1.4):
    """A gable that gets flatter towards its eaves: t 0 at the ridge, 1 at the eaves."""
    return high * (1 - t) ** k


def front_wall():
    def spans(z):
        if z < Z1:
            w, out = half(z), []
            door = 0 if z > 6.95 else .93 if z < 6.25 else .93 * math.sqrt(max(0, 1 - ((z - 6.25) / .7) ** 2))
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
        with at((s * GX, fore_(8.45) - .06, 8.42), (3, s * 3, 0)):
            window(.56, 1.34, 0)
    with at((half(6.9) + .06, 0, 6.95), (0, 0, 90)), at((0, 0, 0), (9, 0, 0)):
        window(.5, 1.1, 1)
    with at((-half(6.9) - .06, 0, 6.95), (0, 0, -90)), at((0, 0, 0), (9, 0, 0)):
        window(.5, 1.1, 1)
    with at((.1, rear(7.4) + .05, 7.45), (0, 0, 180)), at((0, 0, 0), (6, 0, 0)):
        window(.42, .95, 0)
    for a, n in ((1, 9), (-1, 8)):                                               # flower boxes under the side windows
        x = a * (half(6.1) + .3)
        block((x, 0, 6.1), (.42, 1.36, .3), TRIMD, 0)
        flowers_((x, 0, 6.36), (.2, .6, .12), n, .17, a + 4)


def window(w, h, roof):
    """A lit window with curtains. Front towards -Y, the middle of its pane at the origin."""
    block((0, .0, 0), (2 * w, .06, h), LIT, 0)
    pts = [(-w, -h / 2), (w, -h / 2), (w, h / 2 - .18), (w * .55, h / 2 - .03), (0, h / 2 + .03), (-w * .55, h / 2 - .03), (-w, h / 2 - .18)]
    for x in SIDES:
        grid = [[(x * w * (1 - q * f), -.07 - .035 * (i % 2), z) for i, q in enumerate((0, .2, .4, .62))] for z, f in ((h * .47, 1.3), (h * .12, .95), (-h * .2, .45), (-h * .48, .7))]
        sheet(grid[::-int(x)], .03, "straw:cloth")
        block((x * (w + .07), -.06, -.02), (.16, .2, h + .1), TRIM, 0)
    block((0, -.1, 0), (.07, .08, h), TRIMD, 0), block((0, -.1, -.02), (2 * w, .08, .07), TRIMD, 0)
    block((0, -.12, -h / 2 - .08), (2 * w + .5, .34, .15), TRIMD, 0)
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


def leaf(p, way, size, m, g, out=None):
    """One leaf with a fold in the middle. way: where its tip points, out: where one sees it from."""
    p, w, o = Vector(p), Vector(way).normalized(), Vector(out or (0, 0, 1))
    side = w.cross(o).normalized() * size * .5
    o = side.cross(w).normalized() * size * .16
    a, b = p + w * size * .35, p + w * size
    n = o if out is None or o.dot(Vector(out)) > 0 else -o
    quads([((p, a + side - n, b, a + n * .6), 0, n), ((p, a + n * .6, b, a - side - n), 0, n)], [m])


def main_roof():
    X, Y0, Y1, top, r0 = 3.78, -2.85, 3.45, 12.05, .22                                # eaves to the sides, front, back, ridge
    Zs = lambda v: Z1 - .03 + (top - Z1) * v ** 1.18
    ymid = .35
    low = lambda y: (lambda u, v: (-(X + (r0 - X) * v) + 2 * (X + (r0 - X) * v) * u, y + (ymid - y) * v, Zs(v)))
    # in front it only shows between and above the gables
    slates(low(Y0 + .35), 7, lambda j: 10 - j, 1)
    slates(low(Y1), 7, lambda j: 10 - j, 2)
    for s in SIDES:
        slates(lambda u, v, s=s: (s * (X + (r0 - X) * v), Y0 + .35 + (ymid - Y0 - .35) * v + (Y1 - Y0 - .35) * (1 - v) * u, Zs(v)), 7, lambda j: max(2, 7 - j), 3 + s)
        for y in (Y0 + .35, Y1):                                                  # the ridges of the hips
            cord([(s * (X + (r0 - X) * v), y + (ymid - y) * v, Zs(v) + .07) for v in (.0, .33, .66, 1)], .09, SLATE[1], 5)
        # a soffit and brackets under the eaves
        block((s * 3.42, .3, Z1 - .08), (.62, 6.2, .12), TRIM, .03)
        for i in range(6):
            block((s * 3.45, -2.2 + 1.0 * i, Z1 - .24), (.34, .13, .24), TRIMD, 0)
    cord([(-r0, ymid, top + .05), (r0, ymid, top + .05)], .11, SLATE[1], 6)
    block((0, 3.22, Z1 - .08), (7.3, .5, .12), TRIM, .03)
    for i in range(9):
        block((-3.0 + .75 * i, 3.18, Z1 - .24), (.13, .34, .24), TRIMD, 0)
    block((0, -2.72, Z1 - .04), (.9, .4, .12), TRIM, .03)
    for x, y, q in ((-1.6, 2.4, .4), (.6, 1.8, .45), (1.9, 2.8, .5), (-.5, 3.0, .35), (.25, -.55, .22)):       # moss
        ico((x, y, Zs((Y1 - y) / (Y1 - ymid) if y > ymid else (y - Y0 - .35) / (ymid - Y0 - .35)) + .1), (q, q * .6, .1), GREEN[0], 1, .3, 2, (-35 if y > ymid else 40, 0, 0), seed=int(q * 50))
    # the round window of the attic
    with at((0, -1.55, 10.45), UPRIGHT):
        lathe([(.0, 0), (.4, 0)], LIT, n=16)
        lathe([(.56, -1.0), (.56, .06), (.52, .12), (.42, .12), (.38, .05), (.38, -.1)], [BOARDS[0], TRIM, TRIM, TRIM, TRIM], n=18, angle=50)
        block((0, 0, .04), (.06, .8, .06), TRIMD, 0), block((0, 0, .04), (.8, .06, .06), TRIMD, 0)
    with at((0, -1.18, 10.45), UPRIGHT):
        sector(.56, .7, 15, 165, .95, SLATE[1], -.42, .02, 8)


def gable(x0, y0, y1, wide, base, high, rows, cols, seed, finial=True, fine=True, hip=0):
    """A little roof with a swooping edge, its trim, and a spike on top."""
    lift = .06
    edge = lambda s, t: Vector((x0 + s * wide * t, 0, base + swoop(t, high)))
    back = lambda t: y1 + hip * t
    for s in SIDES:
        slates(lambda u, v, s=s: edge(s, 1 - v) + Vector((0, y0 + (back(1 - v) - y0) * u, lift + .03)), rows, cols, seed + s)
        ts = (0, .17, .36, .57, .79, 1.04)
        pts = [edge(s, t) if t <= 1 else edge(s, 1) + Vector((s * .1, 0, .03)) for t in ts]
        sweep([p + Vector((0, y0 + .02, -.03)) for p in pts], 1, TRIM, section=[(-.17, -.09), (.17, -.09), (.17, .09), (-.17, .09)], angle=30)
        sheet([[p + Vector((0, y, -.01)) for p in pts[::s]] for y in (y1, y0 + .05)], .05, TRIMD)
        if fine:
            for i, t in enumerate((.28, .48, .7)):                                # wooden lace
                p = edge(s, t) + Vector((0, y0 + .03, -.27))
                cyl(tuple(p + Vector((0, 0, .02))), .13, .07, TRIM, UPRIGHT, 0, 6), block(tuple(p + Vector((0, 0, -.15))), (.07, .06, .14), TRIM, 0)
    if hip:
        slates(lambda u, v: Vector((x0 + wide * (1 - v) * (2 * u - 1), back(1 - v), base + swoop(1 - v, high) + lift + .03)), rows, 3, seed + 9)
    cord([(x0, y0 - .04, base + high + .1), (x0, y1, base + high + .1)], .09, SLATE[1], 5)
    if fine:
        block((x0, y0 + .03, base + high - .62), (.12, .1, 1.0), TRIM, .02), block((x0, y0 + .03, base + high - .72), (.84, .09, .1), TRIM, .02)
        for s in SIDES:
            cord([(x0 + s * .06, y0 + .03, base + high - 1.02), (x0 + s * .24, y0 + .03, base + high - .94), (x0 + s * .33, y0 + .03, base + high - .76)], .045, TRIM, 4)
    if finial:
        lathe([(0, 0), (.15, 0), (.15, .1), (.08, .16), (.08, .26), (.16, .34), (.16, .4), (.07, .47), (0, .92)], TRIMD, (x0, y0 + .06, base + high), n=8, angle=50)


def porch():
    with at((0, 0, 0)):
        gable(0, -4.08, -2.6, 2.0, 7.12, 1.0, 4, 5, 31, False, False)
    plate([(-1.55, 7.1), (1.55, 7.1), (.9, 7.45), (0, 7.9), (-.9, 7.45)], .08, "drawers:planks", (0, -3.75, 0), UPRIGHT, 0)
    for s in SIDES:
        x = s * 1.58
        lathe([(.2, 4.6), (.2, 4.95), (.16, 5.0), (.1, 5.06), (.17, 5.35), (.17, 5.5), (.1, 5.9), (.085, 6.5), (.15, 6.56), (.15, 6.64), (.1, 6.7), (.18, 6.9), (.18, 7.12)], TRIMD, (x, -3.72, 0), n=8, angle=45)
        block((x, -3.15, 7.06), (.16, 1.2, .16), TRIM, .02)
        cord([(x - s * .1, -3.74, 6.55), (x - s * .25, -3.74, 6.8), (x - s * .5, -3.74, 6.88), (x - s * .62, -3.74, 7.04)], .06, TRIM, 5)
    block((0, -3.74, 7.08), (3.3, .16, .16), TRIM, .02)
    lathe([(0, 7.96), (.11, 8.0), (.14, 8.2), (0, 8.42)], TRIMD, (0, -4.06, 0), n=6, angle=40)      # over the end of its ridge
    # the lantern
    with at((0, -3.86, 6.72)):
        lathe([(.0, -.2), (.13, -.2), (.17, .14)], LIT, n=6, angle=20)
        lathe([(.0, -.27), (.1, -.27), (.16, -.2), (.1, -.19)], "ink:metal", n=6), lathe([(.16, .13), (.24, .13), (.1, .27), (.04, .3), (.03, .42), (0, .42)], "ink:metal", n=6, angle=20)
        for i in range(6):
            a = pi / 3 * i
            sweep([(.14 * sin(a), -.14 * cos(a), -.2), (.18 * sin(a), -.18 * cos(a), .14)], .018, "ink:metal", 3)
    # the frame of the door
    arc = [(-1.01, 4.62)] + [(-1.01 * cos(t), 6.25 + .8 * sin(t)) for t in np.linspace(0, pi, 9)] + [(1.01, 4.62)]
    sweep([(x, fore_(z) - .05, z) for x, z in arc], 1, TRIM, section=[(-.12, -.13), (.12, -.13), (.12, .13), (-.12, .13)], angle=30)


IN, UP_ = 2.42, 7.56                                                            # the walls and the ceiling from inside


def room():
    """The living room. People walk in here, so it is as big as the house, and the middle is free."""
    wall, c = "warmwall:plaster", Vector((0, 0, 6))
    face = lambda *pts: (pts, 0, c - sum((Vector(p) for p in pts), Vector()) / len(pts))
    a, b, z0, z1, d, h = -IN, IN, 4.66, UP_, .96, 6.95
    quads([face((a, b, z0), (b, b, z0), (b, b, z1), (a, b, z1)), face((a, a, z0), (a, b, z0), (a, b, z1), (a, a, z1)), face((b, a, z0), (b, b, z0), (b, b, z1), (b, a, z1)),
           face((a, a, z0), (-d, a, z0), (-d, a, z1), (a, a, z1)), face((d, a, z0), (b, a, z0), (b, a, z1), (d, a, z1)), face((-d, a, h), (d, a, h), (d, a, z1), (-d, a, z1))], [wall])
    quads([face((a, a, z1), (b, a, z1), (b, b, z1), (a, b, z1)), face((a, -2.56, z0), (b, -2.56, z0), (b, b, z0), (a, b, z0))], ["woodL:planks"])
    for s in SIDES:                                                              # what one sees of the windows from in here
        block((s * (IN - .02), 0, 6.5), (.04, .9, 1.0), LIT, 0), block((s * (IN - .05), 0, 6.5), (.06, .06, 1.06), "woodM:wood", 0), block((s * (IN - .05), 0, 6.5), (.06, .96, .06), "woodM:wood", 0)
    # the fire at the far end
    block((0, 2.2, 5.2), (1.5, .44, 1.1), "brick:brick", 0), block((0, 1.97, 5.1), (.86, .04, .76), "g_fire", 0), block((0, 2.16, 5.82), (1.7, .56, .14), "woodM:wood", .02)
    block((0, 2.26, 6.7), (1.0, .32, 1.66), "brick:brick", 0)
    for x in (-.22, .2):
        cord([(x - .2, 1.9, 4.76), (x + .2, 1.92, 4.8)], .07, "trunk:bark", 5)
    for z in (4.95, 5.55, 6.15, 6.75):                                           # shelves full of books on both sides of it
        for s in SIDES:
            block((s * 1.62, 2.24, z), (1.5, .34, .06), "woodM:wood", 0)
            x, g = .94, random.Random(int(z * 20) + s)
            while x < 2.2:
                w = g.uniform(.13, .26)
                u, v, h = s * (x + w * .05), s * (x + w * .95), z + .03 + g.uniform(.32, .46)
                quads([(((u, 2.11, z + .03), (v, 2.11, z + .03), (v, 2.11, h), (u, 2.11, h)), 0, (0, -1, 0)), (((u, 2.11, h), (v, 2.11, h), (v, 2.36, h), (u, 2.36, h)), 0, (0, 0, 1))], [g.choice(("darkred:leather", "navy:leather", "darkgreen:leather", "mustard:leather"))])
                x += w
    with at((1.5, 1.2, 4.5), (0, 0, 40), 1.25):                                    # the armchair
        rbox((0, 0, .26), (.66, .56, .26), "red:velvet", .08, .05, (0, 0, 0), 2, 1), rbox((0, .24, .55), (.66, .18, .74), "red:velvet", .08, .05, (0, 0, 0), 2, 1)
        for s in SIDES:
            rbox((s * .33, -.02, .42), (.16, .54, .34), "red:velvet", .05, .04, (0, 0, 0), 2, 1)
    cyl((-1.7, 1.3, 4.98), .24, .62, "woodM:wood", b=0, n=8), cyl((-1.7, 1.3, 5.42), .035, .3, BRASS, b=0, n=5)
    lathe([(.26, 5.5), (.15, 5.84), (0, 5.84)], LIT, (-1.7, 1.3, 0), n=9)
    torus((0, 0, 7.12), .42, .035, BRASS, n=10, k=3)                              # the chandelier
    sweep([(0, 0, 7.12), (0, 0, UP_)], .03, BRASS, 4)
    for i in range(6):
        a = 2 * pi * i / 6
        lathe([(0, 0), (.05, 0), (.04, .16), (0, .22)], LIT, (.42 * sin(a), -.42 * cos(a), 7.14), n=5)
        if i < 3:
            sweep([(-.42 * sin(a), .42 * cos(a), 7.12), (.42 * sin(a), -.42 * cos(a), 7.12)], .025, BRASS, 3)


PX, PY0, PY1 = 3.75, -3.95, 3.0                                                   # the piece of ground it stands on


def ground():
    block((0, (PY0 + PY1) / 2, 4.47), (2 * PX, PY1 - PY0, .3), "greyrock:crag", .07)
    lump = lambda p: S.rough(B((0, -.5, 4.5), (3.55, 3.25, 1.15)), .16, .7, 3)(p)
    mass(inter(lump, plane((0, 0, 4.34), (0, 0, 1)), k=.03), "soil:soil", 420, fine=60)
    g = random.Random(6)
    for i in range(16):                                                          # torn roots
        a = 2 * pi * (i + g.uniform(-.3, .3)) / 16
        k = g.uniform(.55, .96)
        x, y = 3.4 * k * sin(a), -.5 - 3.1 * k * cos(a)
        z, l = 4.42 - 1.1 * math.sqrt(max(0, 1 - k * k)), g.uniform(.5, 1.1)
        pts = [(x, y, z + .15)]
        for j in range(1, 4):
            pts.append((x + g.uniform(-.2, .2) + .1 * sin(a) * j, y + g.uniform(-.2, .2), z - l * j / 3))
        sweep(pts, [.09, .07, .045, .01], "trunk:bark", 3)
    r, n = random.Random(9), 0
    for i in range(22):                                                          # moss over the edge
        t = (i + r.uniform(-.4, .4)) / 22 * 2 * (2 * PX + PY1 - PY0)
        w, d = 2 * PX, PY1 - PY0
        x, y = (-PX + t, PY0) if t < w else (PX, PY0 + t - w) if t < w + d else (PX - (t - w - d), PY1) if t < 2 * w + d else (-PX, PY1 - (t - 2 * w - d))
        if abs(x) < 1.1 and y < -3:
            continue
        q = r.uniform(.25, .6)
        ico((x, y, 4.56 - .12 * r.random()), (q if y in (PY0, PY1) else .14, .14 if y in (PY0, PY1) else q, .17), "moss:moss", 1, .3, 1.5, seed=i)
    fence()
    flowers_((-2.75, -3.2, 5.2), (.55, .36, .36), 15, .23, 2)
    with at((2.3, -3.2, 4.6)):                                                  # the letterbox
        block((0, 0, .5), (.12, .12, 1.0), TRIMD, .02), block((0, 0, 1.12), (.56, .4, .26), BRASS, .03)
        with at((0, 0, 1.25), (0, 90, 0)):
            cyl((0, 0, 0), .2, .56, BRASS, b=.02, n=12)
        block((0, -.21, 1.2), (.3, .03, .06), "ink:metal", 0)


def fence():
    g = random.Random(12)
    def run_(a, b):
        a, b = Vector(a), Vector(b)
        d = b - a
        n = max(1, round(d.length / .43))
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
        for i in range(15):
            z = 4.8 + (top - 4.8) * (i + g.random()) / 15
            leaf(put(.25 + .16 * sin(z * 2.3 + x) + g.uniform(-.2, .2), z), o * .45 + Vector((g.uniform(-.5, .5) * (1 - abs(o.x)), g.uniform(-.5, .5) * abs(o.x), -1)), g.uniform(.26, .36), GREEN[1 + i % 2], g, o)
    cord([(2.75, rear(8.9) + .2, 8.95), (2.62, rear(7) + .14, 7.0), (2.6, rear(6.2) + .14, 6.25), (2.3, rear(5.8) + .16, 5.9), (2.28, rear(5) + .16, 4.66)], .09, "gunmetal:rustpaint", 7)
    for z in (8.2, 5.2):
        torus((2.7 if z > 8 else 2.62 if z > 6 else 2.28, rear(z) + .15, z), .1, .035, "gunmetal:rustpaint", n=9, k=4)


def body():
    carpet()
    front_wall(), windows(), main_roof(), room(), porch(), ground(), vines()
    for s in SIDES:
        gable(s * GX, -3.12, -.9, GW, Z1 - .02, GT, 6, 4, 20 + s, hip=1.7)


# ---------------------------------------------------------------- what moves

def door(s):
    """One half of the door, shut. Its hinge is at the side of the frame."""
    y = -2.6
    pts = [(.02, 0), (.89, 0), (.89, 1.62)] + [(.89 * cos(t), 1.62 + .68 * sin(t)) for t in (.35, .7, 1.05, 1.35)] + [(.02, 2.3)]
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
    """which: 1 the outer one of its window, -1 the inner one. It stands open, and turns back by OPEN to shut."""
    w, h = .56, 1.34
    hinge = H.JOINTS["HauntedHouse"][("ShutOut" if which > 0 else "ShutIn") + ("L" if s > 0 else "R")]
    hinge = Vector((hinge[0], -hinge[2], hinge[1]))
    with at(tuple(hinge), (0, 0, s * which * math.degrees(H.OPEN))), at(tuple(-hinge)):
        shut(s, which, w, h)


def shut(s, which, w, h):
    with at((s * GX, fore_(8.45) - .06, 8.42), (3, s * 3, 0)):
        q = s * which                                                            # the side of the window it hangs on
        x = q * w * .5
        for dx in (-.245, .245):
            block((x + dx, -.24, 0), (.075, .07, h - .06), RED_, 0)
        for z in (-h / 2 + .08, h / 2 - .1):
            block((x, -.24, z), (.5, .07, .12), RED_, 0)
        for i in range(6):
            with at((x, -.235, -h / 2 + .22 + i * (h - .46) / 5), (32, 0, 0)):
                block((0, 0, 0), (.45, .14, .03), "drawersD:paintwood", 0)
        for z in (-.42, .4):
            block((x + q * .2, -.29, z), (.22, .03, .07), BRASS, 0)


def chimney():
    """Crooked bricks. They can jump when it puffs."""
    g = random.Random(3)
    p = Vector((2.72, 1.2, 9.55))
    for i in range(7):
        c = p + Vector((.3 * (i / 6) ** 1.4, 0, i * .31))
        with at(tuple(c), (g.uniform(-2, 2), 5 + 3 * i / 6 + g.uniform(-3, 3), g.uniform(-4, 4))):
            n = 3 if i % 2 else 2
            for k in range(n):
                w = .86 / n
                for y in (-.2, .2):
                    block((-.43 + w * (k + .5), y, 0), (w * .95, .385, .285), g.choice(("brick:brick", "darkred:brick", "brick:brick")), 0)
    c = p + Vector((.36, 0, 7 * .31 - .02))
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
    cloth([(-1.0, 4.7), (-2.2, 4.715), (-3.2, 4.7), (-3.98, 4.73)])


def tongue_():
    """The end of the carpet hangs over the edge. In front of a house that sits it lies on the ground, turned up by a quarter."""
    cloth([(-3.94, 4.725), (-4.12, 4.66), (-4.22, 4.45), (-4.28, 4.0), (-4.4, 3.55)])
    block((0, -4.39, 3.6), (CW * 1.8, .09, .07), "gold:cloth", .01)
    for i in range(11):
        x = -CW + CW * 2 * i / 10
        cord([(x, -4.4, 3.56), (x * 1.02, -4.45, 3.28)], [.05, .035], "gold:cloth", 4)


# ---------------------------------------------------------------- four legs, each with its knee to its own corner

def turned(pts, radii, k=10):
    sweep(curve(pts, 2), [float(v) for v in np.interp(np.linspace(0, 1, (len(pts) - 1) * 2 + 1), np.linspace(0, 1, len(radii)), radii)], LEG, k, angle=60)


def leg(c):
    (hx, hh, hz), (kx, kh, kz) = H.JOINTS["HauntedHouse"]["Leg" + c], H.JOINTS["HauntedHouse"]["Shin" + c]
    hip, knee = Vector((hx, -hz, hh)), Vector((kx, -kz, kh))
    out = Vector((hx, -hz, 0)).normalized()
    on = lambda t, o=0: tuple(hip.lerp(knee, t) + out * o)
    turned([on(-.04), on(.35, -.05), on(.7, -.12), on(1)], [.6, .52, .41, .42])
    for t, r_ in ((.14, .6), (.36, .5)):
        with toward(on(t, -.03), knee - hip):
            torus((0, 0, 0), r_, .07, LEG, n=12, k=4)
    with toward(tuple(knee + out * .06), out.cross(Vector((0, 0, 1)))):                # the knee is a scroll
        lathe([(0, -.44), (.17, -.4), (.22, -.33), (.38, -.38), (.48, -.26), (.48, .26), (.38, .38), (.22, .33), (.17, .4), (0, .44)], LEG, n=12, angle=45)


def shin(c):
    kx, kh, kz = H.JOINTS["HauntedHouse"]["Shin" + c]
    out = Vector((kx, -kz, 0)).normalized()
    with at((kx, -kz, kh - H.SOLE)):
        p = lambda o, z: tuple(out * o + Vector((0, 0, z)))
        turned([p(.04, H.SOLE), p(.07, 2.3), p(.0, 1.9), p(0, 1.3)], [.39, .34, .3, .33])
        torus(p(0, 2.02), .33, .08, LEG, n=12, k=4)
        foot()


def foot():
    ball((0, 0, .56), (.57, .57, .56), "brass:alloy", n=13)
    lathe([(.34, 1.52), (.43, 1.45), (.37, 1.36), (.37, 1.2), (.46, 1.08), (.4, .98)], "gold:alloy", n=12, angle=45)
    for i in range(8):
        a = 2 * pi * (i + .5) / 8
        ico((.375 * sin(a), -.375 * cos(a), 1.28), (.075, .075, .07), "gold:alloy", 1)
    for a in (-58, -20, 20, 58, 180):
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        up = Vector((0, 0, 1))
        cord([d * .2 + up * 1.14, d * .5 + up * 1.12, d * .69 + up * .95, d * .72 + up * .74, d * .63 + up * .52], [.18, .2, .165, .11, .015], "gold:alloy", 6, 1)
    ball((0, 0, 1.02), (.5, .5, .2), "gold:alloy", n=9)


if __name__ == "__main__":
    W = "HauntedHouse_"
    S.kit.KEEP = lambda p: all(abs(v.x) < 2.6 and abs(v.y) < 2.62 and 4.6 < v.z < 7.7 for v in p) or all(v.y < -2.4 and 7 < v.z < 9.4 for v in p)
    run({W + k: piece(f) for k, f in {"Body": body, "DoorL": partial(door, 1), "DoorR": partial(door, -1), "ShutOutL": partial(shutter, 1, 1), "ShutInL": partial(shutter, 1, -1), "ShutOutR": partial(shutter, -1, 1),
                                      "ShutInR": partial(shutter, -1, -1), "Chimney": chimney, "Tongue": tongue_, **{f"{k}{c}": partial(f, c) for c in H.CORNERS for k, f in (("Leg", leg), ("Shin", shin))}}.items()})
