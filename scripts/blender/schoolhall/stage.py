"""The stage with its curtains, and the paper dinosaur."""
import math
from gymkit import *  # noqa: F403

NAVY, NAVYL, CREAM = "stnavy:shgloss", "stnavyL:shgloss", "stcream:shgloss"
RED, REDD, REDL = "stred:velvet", "stredD:velvet", "stredL:velvet"
LAMPS = 6.2                                    # the two spots hang at x = -6.2 and 6.2, see light() in paints.py


def bow(x):
    """The front of the stage: 7.5 studs from the middle at the sides, 10.4 in the middle."""
    return -7.5 - 2.9 * (1 - (x / 22) ** 2)


class front:
    """Build at x on the curved front, turned the way the front runs there."""
    def __init__(self, x, out=0.):
        a = math.atan(5.8 * x / 484)
        self.a = at((x + sin(a) * out, bow(x) - cos(a) * out, 0), (0, 0, a * 180 / pi))

    def __enter__(self):
        self.a.__enter__()

    def __exit__(self, *_):
        self.a.__exit__()


def under(x):
    return 24.7 + 4.5 * max(0, 1 - (x / 17.6) ** 2)


def crown(x):
    return under(x) + 3.1


def skin(rows, m, angle=80):
    """A smooth sheet through rows of points (rows go up, points to the right: faces -Y). m may depend on (row, column)."""
    bm = bmesh.new()
    mats = []
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for j, (a, b) in enumerate(zip(vs, vs[1:])):
        for i in range(len(a) - 1):
            f = bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
            tag = m(j, i) if callable(m) else m
            if tag not in mats:
                mats.append(tag)
            f.material_index = mats.index(tag)
    emit(bm, mats, angle)


def prism(quad, y0, y1, m, bv=.16):
    """A block from an outline (x, z) of four corners, from y0 in front to y1."""
    bm = bmesh.new()
    a, b = [bm.verts.new((x, y0, z)) for x, z in quad], [bm.verts.new((x, y1, z)) for x, z in quad]
    bm.faces.new(a), bm.faces.new(b[::-1])
    for i in range(4):
        j = (i + 1) % 4
        bm.faces.new((a[j], a[i], b[i], b[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    kit.bevel(bm, bv, 1)
    emit(bm, m, 35)


def leaf(x, w, z0, z1, tilt):
    """One leaf of the folding doors on the front, standing at an angle to its neighbour."""
    with front(x, -.35):
        with at((0, 0, 0), (0, 0, tilt)):
            B((0, 0, (z0 + z1) / 2), (w, .3, z1 - z0), "shcaseL:shwoodf", .06)
            h = z1 - z0
            for c, t in ((.27, .4), (.72, .42)):
                tile((0, -.15, z0 + h * c), (1, 0, 0), (0, 0, 1), w - .5, h * t, WOOD, .02, .02)
                tile((0, -.15, z0 + h * c), (1, 0, 0), (0, 0, 1), w - .8, h * t - .3, WOODL, .16, .14)


def pilaster(x, w=1.9):
    with front(x, -.35):
        B((0, 0, 1.45), (w + .5, 1.3, 2.9), NAVYL, .2)
        B((0, 0, 3.25), (w + .15, 1.1, .75), YELLOW, .12)
        B((0, 0, 5.8), (w - .15, .8, 4.6), CREAMD, .06)
        for k in range(3):
            tile((0, -.4, 4.38 + k * 1.42), (1, 0, 0), (0, 0, 1), w - .1, 1.36, CREAM, .16, .14)
        B((0, 0, 8.45), (w + .45, 1.25, 1.1), NAVYL, .2)


def swag(a, b, drop, y, m, lean=0., folds=4):
    """Cloth that hangs in deep round folds between two points of the arch."""
    rows, n, k = [], 12, folds * 4
    for j in range(k + 1):
        t = j / k
        row = []
        for i in range(n + 1):
            f = i / n
            x = a + (b - a) * f
            hang = sin(pi * min(1, max(0, f + lean * sin(pi * f)))) ** .75
            z = under(x) - .1 - t * (.5 + drop * hang)
            ridge = .5 - .5 * cos(2 * pi * folds * t)
            row.append((x, y - (.35 + .55 * ridge) * (.25 + .75 * hang) * (1 - .15 * t), z))
        rows.append(row)
    tone = {"red": (REDD, RED, REDL, RED), "deep": (REDD, REDD, RED, REDD)}[m]
    skin(rows[::-1], lambda j, i: tone[(k - 1 - j) % 4])
    sweep([(x, py - .02, z) for x, py, z in rows[-1]], .2, REDL if m == "red" else RED, 5, angle=80)


def drape(s):
    """A side curtain: wide above, drawn together by the band, opening again to the floor."""
    folds, per = 6, 5
    n = folds * per
    path = [(12.03, 12.2), (12.8, 12.45), (14.0, 13.0), (15.4, 13.7), (16.5, 14.05), (17.9, 14.05), (19.0, 13.75), (20.4, 13.0), (22.0, 12.0), (23.8, 10.95), (25.8, 10.1), (28.2, 9.4)]
    rows = []
    for z, inner in path:
        near = max(.32, min(1, abs(z - 17.2) / 4.5))
        row = []
        for i in range(n + 1):
            t = i / n
            x = inner + (17.5 - inner) * t
            y = 4.75 - .62 * near * (.5 - .5 * cos(2 * pi * folds * t)) - .35 * sin(pi * t)
            row.append((s * x, y, min(z, under(x) - .3)))
        rows.append(row if s > 0 else row[::-1])
    tone = (REDD, RED, REDL, RED, REDD)
    skin(rows, lambda j, i: tone[i % per])
    ring = []
    for i in range(9):
        t = i / 8
        ring.append((s * (13.85 + 3.6 * t), 4.05 - .5 * sin(pi * t), 17.2 - .3 * sin(pi * t)))
    sweep(ring, .74, YELLOW, section=[(1, .5), (.8, .75), (-.8, .75), (-1, .5), (-1, -.5), (-.8, -.75), (.8, -.75), (1, -.5)], angle=40)
    sweep([(x, y - .52, z + .5) for x, y, z in ring], .1, GOLDL, 4)
    sweep([(x, y - .52, z - .5) for x, y, z in ring], .1, GOLDL, 4)


def pillar(s):
    def part(x0, x1, y0, y1, z0, z1, m, bev=.2):
        span(min(s * x0, s * x1), max(s * x0, s * x1), y0, y1, z0, z1, m, bev)
    part(17.35, 21.9, 4.6, 7.6, 12, 24.8, CREAMD, .08)
    part(17.1, 22.1, 4.2, 7.7, 12, 14.6, NAVY, .28)
    part(17.2, 22.0, 4.3, 7.7, 14.6, 16.2, YELLOW, .2)
    for k in range(5):
        z = 17.08 + k * 1.72
        tile((s * 19.62, 4.6, z), (1, 0, 0), (0, 0, 1), 4.45, 1.66, CREAM, .2, .16)
        tile((s * 21.9, 6.1, z), (0, s, 0), (0, 0, 1), 2.9, 1.66, CREAM, .1, .12)
    part(17.0, 22.15, 4.1, 7.7, 24.6, 26.0, NAVY, .22)
    part(16.7, 22.5, 3.7, 7.8, 25.9, 27.4, NAVYL, .28)
    part(17.5, 21.7, 4.3, 7.7, 27.3, 29.7, NAVY, .2)
    part(17.5, 21.7, 4.3, 7.7, 29.6, 32.0, NAVYL, .3)


def deck():
    n = 22
    xs = [-22 + 44 * i / n for i in range(n + 1)]
    line = [(x, bow(x)) for x in xs]
    # the hidden box behind everything
    skin([[(x, y + 1.15, z) for x, y in line] for z in (0, 11.6)], NAVYD)
    for s in (-1, 1):
        x = s * 21.6
        q = [(x, -7.3, 0), (x, 8.9, 0), (x, 8.9, 11.6), (x, -7.3, 11.6)]
        face(q if s > 0 else q[::-1], NAVYD)
        for j in range(3):                                          # panels on the sides
            y = -3.9 + j * 5.0
            tile((x, y, 5.5), (0, s, 0), (0, 0, 1), 4.6, 5.6, "shcaseL:shwoodf", .06, .06)
            for z in (4.1, 6.9):
                tile((x + s * .06, y, z), (0, s, 0), (0, 0, 1), 3.9, 2.3, WOOD, .2, .18)
            tile((x, y, 1.05), (0, s, 0), (0, 0, 1), 4.9, 2.0, NAVY, .35, .2)
            tile((x, y, 10.1), (0, s, 0), (0, 0, 1), 4.9, 2.0, NAVY, .35, .2)
        B((x, 8.0, 5.0), (1.0, 1.8, 10), NAVYL, .15)
        B((x + s * .1, .9, 11.6), (.9, 16.4, .9), OAK, .2)
    face([(21.6, 8.9, 0), (-21.6, 8.9, 0), (-21.6, 8.9, 11.6), (21.6, 8.9, 11.6)], NAVYD)
    # the foot and the band of tiles under the boards, as in the picture
    count = 14
    for i in range(count):
        x = -22 + 44 * (i + .5) / count
        w = 44 / count * math.sqrt(1 + (5.8 * x / 484) ** 2)
        with front(x, -.6):
            tile((0, 0, .9), (1, 0, 0), (0, 0, 1), w - .08, 1.8, NAVY if i % 3 else NAVYL, .55, .22)
            face([(-w / 2, -.4, 1.75), (w / 2, -.4, 1.75), (w / 2, .7, 1.75), (-w / 2, .7, 1.75)], NAVYD)
            tile((0, 0, 10.15), (1, 0, 0), (0, 0, 1), w - .08, 2.3, (NAVY, NAVYL, NAVY, NAVYL, NAVY)[i * 3 % 5], .62, .24)
            face([(-w / 2, -.55, 9.05), (-w / 2, .7, 9.05), (w / 2, .7, 9.05), (w / 2, -.55, 9.05)], NAVYD)
    # store of the chairs: folding doors between short pillars like the great ones
    for x in (-21.0, -13.6, -5.4, 5.4, 13.6, 21.0):
        pilaster(x)
    for x0, x1, k in ((-20.0, -14.7, 3), (-12.5, -6.5, 3), (-4.3, 4.3, 4), (6.5, 12.5, 3), (14.7, 20.0, 3)):
        w = (x1 - x0) / k
        for i in range(k):
            x = x0 + w * (i + .5)
            leaf(x, w * 1.03, 1.9, 8.2, 13 if i % 2 else -13)
            if k == 4 and i in (1, 2) or k == 3 and i == 1:
                with front(x, .0):
                    side = -.36 if (i == 2 or k == 3) else .36
                    B((w * side, 0, 4.9), (.2, .3, 1.3), GOLDL, .06)
        # a deep scalloped skirt with a gold edge over the doors
        m = 2 if k == 3 else 3
        for i in range(m):
            a, b = x0 - .1 + (x1 - x0 + .2) * i / m, x0 - .1 + (x1 - x0 + .2) * (i + 1) / m
            rows = []
            for j in range(7):
                t = j / 6
                row = []
                for c in range(9):
                    f = c / 8
                    x = a + (b - a) * f
                    row.append((x, bow(x) + .22 - (.22 * (j % 2) + .12) * sin(pi * f) - .1 * t, 9.1 - t * (.45 + 1.55 * sin(pi * f) ** .8)))
                rows.append(row)
            skin(rows[::-1], lambda j, i: RED if j % 2 else REDL)
            sweep([(x, y - .04, z) for x, y, z in rows[-1]], .13, GOLDL, 4)
    # the wooden lip and the boards
    sweep([(x, y - .02, 11.55) for x, y in line], .5, OAK, section=[(1, .9), (.7, 1.1), (-.7, 1.1), (-1, .9), (-1, -.9), (1, -.9)], angle=40)
    boards = 26
    for i in range(boards):
        x0, x1 = -22 + i * 44 / boards, -22 + (i + 1) * 44 / boards
        m = ("shwood:shstage", "shwoodL:shstage", "shoak:shstage")[i * 7 % 3]
        face([(x0 + .02, bow(x0) - .3, 12.05), (x1 - .02, bow(x1) - .3, 12.05), (x1 - .02, 7.4, 12.05), (x0 + .02, 7.4, 12.05)], m)
    face([(-22, -7.6, 11.98), (22, -7.6, 11.98), (22, 8.9, 11.98), (-22, 8.9, 11.98)], WOODD)
    # the footlights: brass shells with a warm bulb
    for i in range(9):
        with front(-16 + i * 4, -.75):
            lathe([(0, 12.05), (.72, 12.05), (.6, 12.35), (0, 12.4)], GOLDD, n=8)
            lathe([(.55, 12.45), (.68, 12.8), (.5, 13.2), (0, 13.32)], "g_warm", n=8, angle=80)
            lathe([(.86, 12.35), (.96, 12.95), (.7, 13.4), (0, 13.45)], GOLD, n=5, arc=180, start=0, angle=80)


def gymstage():
    deck()
    for s in (-1, 1):
        pillar(s)
        drape(s)
    # the wall behind the stage
    xs = [-22] + [-17.6 + 35.2 * i / 16 for i in range(17)] + [22]
    top = lambda x: crown(x) - .15 if abs(x) < 17.7 else 27.4
    for x0, x1 in zip(xs, xs[1:]):
        face([(x1, 9.0, 12), (x0, 9.0, 12), (x0, 9.0, top(x0)), (x1, 9.0, top(x1))], NAVY)
        face([(x0, 6.9, top(x0)), (x1, 6.9, top(x1)), (x1, 9.0, top(x1)), (x0, 9.0, top(x0))], NAVY)
    for s in (-1, 1):
        side = [(s * 22, 7.5, 12), (s * 22, 9.0, 12), (s * 22, 9.0, 27.4), (s * 22, 7.5, 27.4)]
        face(side if s > 0 else side[::-1], NAVY)
    for x in (-21.2, -12.7, -4.25, 4.25, 12.7, 21.2):               # battens on the back
        B((x, 9.05, 19), (1.1, .5, 14), NAVYL, .1)
    B((0, 9.0, 11.9), (43.9, .7, 1.6), NAVYL, .1)
    for j in range(9):                                              # and the plinth of tiles below them
        x = -21.6 + 4.8 * (j + .5)
        for z in (2.9, 8.3):
            tile((x, 8.9, z), (-1, 0, 0), (0, 0, 1), 4.72, 5.3, NAVY, .2, .2)
    # the dark cloth in broad folds, with the light of the lamps on it
    folds, per = 17, 6
    shape = (0, .42, .5, .5, .42, 0)
    row = lambda h: [(-17.4 + 34.8 * i / (folds * per), 7.0 - shape[i % per], h if h < 20 else crown(-17.4 + 34.8 * i / (folds * per)) - 1) for i in range(folds * per + 1)]
    skin([row(12.05), row(30)], lambda j, i: "shclothL:shbeam" if i % per in (1, 2, 3) else "shcloth:shbeam", 50)
    # the arch of blocks between the posts
    n = 11
    for i in range(n):
        a, b = -17.6 + 35.2 * i / n + .05, -17.6 + 35.2 * (i + 1) / n - .05
        lean = lambda x: .16 * x / 17.6 * 3.1 * .5
        prism([(a, under(a)), (b, under(b)), (b + lean(b), crown(b)), (a + lean(a), crown(a))], 4.4, 7.2, NAVY, .2)
    for x0, x1 in zip(xs[1:], xs[2:-1]):                             # dark mortar behind the joints
        face([(x0, 4.62, under(x0)), (x1, 4.62, under(x1)), (x1, 4.62, crown(x1) - .02), (x0, 4.62, crown(x0) - .02)], NAVYD)
    fine = [-17.4 + 34.8 * i / 24 for i in range(25)]
    sweep([(x, 4.55, under(x) - .12) for x in fine], .42, WOODL, section=[(1, .9), (-1, .9), (-1, -.9), (1, -.9)], angle=30)
    for x0, x1 in zip(fine, fine[1:]):
        face([(x0, 7.0, under(x0) - .05), (x1, 7.0, under(x1) - .05), (x1, 4.6, under(x1) - .05), (x0, 4.6, under(x0) - .05)], WOODD)
    # the valance: small swags at the sides, two long ones and the middle one over them
    for s in (-1, 1):
        swag(*sorted((s * 14.4, s * 3.6)), 4.2, 4.3, "red", s * -.05)
        swag(*sorted((s * 17.5, s * 12.0)), 4.8, 3.95, "red")
    swag(-5.2, 5.2, 4.4, 3.95, "red")
    # the lamps, leaning a little to the front
    for x in (-LAMPS, LAMPS):
        B((x, 4.6, 27.9), (1.5, 1.0, .5), GOLDD, .12)
        rod((x, 4.6, 28.4), (x, 4.6, 25.9), .2, STEELD, 6)
        with at((x, 4.6, 25.9), (-16, 0, 0)):
            lathe([(0, .3), (.6, .25), (.7, -.15), (1.3, -.5), (1.72, -1.25), (1.82, -2.05)], GOLDD, n=16, angle=60)
            torus((0, 0, -2.05), 1.78, .17, GOLDL, n=16, k=5)
            lathe([(0, -2.75), (.9, -2.62), (1.45, -2.35), (1.68, -2.05)], "g_warm", n=16, angle=80)


# the dinosaur ----------------------------------------------------------------------------------------------------

GREENS = ("shgreen:paper", "shgreenL:paper", "shgreenD:paper", "shgreenM:paper", "shgreen:paper")
BELLY = ("shbelly:paper", "shbelly:paper", "shbellyD:paper")


def paper(rings, k=10, belly=None, m=GREENS):
    """A faceted body of glued paper through ellipses: (centre, half width y, half height, pitch in degrees). Faces take their own shade."""
    loops = []
    for c, ry, rz, p in rings:
        c = Vector(c)
        up = Vector((-sin(rad(p)), 0, cos(rad(p))))
        side = Vector((0, 1, 0))
        loops.append([c + side * (cos(2 * pi * (i + .5) / k) * ry) + up * (sin(2 * pi * (i + .5) / k) * rz) for i in range(k)])
    for a in range(len(loops) - 1):
        for i in range(k):
            j = (i + 1) % k
            q = [loops[a][i], loops[a][j], loops[a + 1][j], loops[a + 1][i]]
            mm = rnd.choice(m)
            if belly and belly(sum(q, Vector()) / 4, a, i):
                mm = rnd.choice(BELLY)
            face([q[0], q[1], q[2]], mm)
            face([q[0], q[2], q[3]], mm if rnd.random() < .7 else rnd.choice(m) if mm in m else mm)
    for loop, rev in ((loops[0], False), (loops[-1], True)):
        face(loop if rev else loop[::-1], rnd.choice(m))


def spike(x, z, h, w, lean=0, t=.45):
    """A card triangle standing on the back."""
    a, b, c = Vector((x - w / 2, 0, z)), Vector((x + w / 2, 0, z - lean)), Vector((x - w * .18, 0, z + h))
    l, r = Vector((0, -t, 0)), Vector((0, t, 0))
    face([a + l, b + l, c + l * .35], "shspike:paper")
    face([b + r, a + r, c + r * .35], "shspike:paper")
    face([a + r, a + l, c + l * .35, c + r * .35], "shspikeD:paper")
    face([b + l, b + r, c + r * .35, c + l * .35], "shspikeD:paper")


def tooth(p, h, r=.26, down=True):
    z = -h if down else h
    lathe([(r, 0), (r * .6, abs(z) * .5), (0, abs(z))], "shtooth:shgloss", p, (180 if down else 0, 0, 0), n=5)


def claw(p, m="shtooth:shgloss", s=1.0):
    ico(p, (.62 * s, .45 * s, .48 * s), m, 1, angle=40)


def paperdino():
    # tail, hips, belly, chest and neck in one skin
    rings = [((-8.9, 0, 3.9), .12, .12, -28), ((-7.6, 0, 3.15), .55, .6, -18), ((-5.9, 0, 3.25), .95, 1.05, 8), ((-4.1, 0, 4.0), 1.45, 1.6, 25),
             ((-2.2, 0, 5.3), 2.4, 2.5, 34), ((-.2, 0, 6.5), 3.35, 3.35, 40), ((1.6, 0, 8.0), 3.1, 3.15, 52), ((2.8, 0, 9.7), 2.0, 2.3, 62), ((3.6, 0, 11.3), 1.75, 2.0, 55), ((4.4, 0, 12.4), 1.6, 1.8, 30)]
    paper(rings, 12, lambda c, a, i: (i in (7, 8, 9) and a >= 1) or (i in (6, 10) and 4 <= a))
    # the head: skull and upper jaw as one, the lower jaw open below
    paper([((3.0, 0, 12.9), 1.3, 1.3, 0), ((3.8, 0, 13.35), 2.15, 1.95, 0), ((5.3, 0, 13.55), 2.2, 1.95, -3), ((6.6, 0, 13.25), 1.75, 1.35, -5), ((8.0, 0, 13.05), 1.45, 1.1, -5), ((8.95, 0, 12.95), .85, .7, -5)], 10)
    paper([((3.9, 0, 11.5), 1.35, .9, -10), ((5.3, 0, 10.75), 1.45, .65, -16), ((6.8, 0, 10.2), 1.2, .55, -16), ((8.05, 0, 9.9), .75, .42, -12)], 10, lambda c, a, i: i in (6, 7, 8, 9))
    # inside the mouth and the tongue
    face([(4.3, -1.3, 12.2), (8.4, -.85, 12.25), (8.4, .85, 12.25), (4.3, 1.3, 12.2)][::-1], "shmouth:paper")
    face([(4.3, -1.3, 11.6), (7.9, -.8, 10.55), (7.9, .8, 10.55), (4.3, 1.3, 11.6)], "shmouth:paper")
    face([(4.3, -1.3, 11.6), (4.3, 1.3, 11.6), (4.3, 1.3, 12.2), (4.3, -1.3, 12.2)][::-1], "shmouth:paper")
    for s in (-1, 1):
        face([(4.3, s * 1.3, 11.6), (7.9, s * .8, 10.55), (8.4, s * .85, 12.25), (4.3, s * 1.3, 12.2)][::s], "shmouth:paper")
    ico((6.2, 0, 11.15), (1.4, .7, .32), "shtongue:paper", 1, rot=(0, 17, 0), angle=50)
    for s in (-1, 1):
        for i, x in enumerate((5.5, 6.35, 7.2, 8.0, 8.55)):
            y = s * (1.55 - (x - 5.5) * .27)
            tooth((x, y, 12.35), .85 if i % 2 == 0 else .65)
        for i, x in enumerate((5.6, 6.45, 7.3, 7.95)):
            y = s * (1.32 - (x - 5.6) * .26)
            tooth((x, y, 11.15 - (x - 5.6) * .34), .62, .22, False)
    for y in (-.45, .45):
        tooth((8.85, y, 12.45), .6, .22)
    # eyes, brows and nostrils
    for s in (-1, 1):
        ball((5.15, s * 1.95, 14.15), (.78, .55, .82), "shwhite:shgloss", n=12)
        ball((5.45, s * 2.44, 14.12), (.34, .18, .4), "shblack:shgloss", n=8)
        ball((5.58, s * 2.6, 14.32), (.11, .06, .11), "shwhite:shgloss", n=6)
        sweep([(4.25, s * 2.0, 14.75), (5.1, s * 2.25, 15.2), (6.0, s * 1.9, 14.85)], .3, "shgreenD:paper", 5)
        ico((8.35, s * .8, 13.8), (.3, .25, .25), "shgreenD:paper", 1)
        ico((8.55, s * .9, 13.82), (.14, .12, .12), "shblack:coat", 1)
    # spikes from the crown to the tail
    for x, z, h, w, lean in ((3.55, 14.75, 1.2, 1.45, -.3), (2.45, 13.55, 1.75, 1.6, -.9), (1.45, 11.9, 1.95, 1.75, -1.2), (.2, 10.3, 2.2, 2.0, -1.2), (-1.35, 8.7, 2.15, 1.95, -1.1),
                             (-2.8, 7.1, 1.8, 1.7, -1.0), (-4.2, 5.45, 1.45, 1.45, -.75), (-5.6, 4.2, 1.15, 1.25, -.35), (-7.0, 3.5, .85, 1.0, 0)):
        spike(x, z - .1, h, w, lean)
    # legs: thigh, shin and a broad foot with three claws
    for s, dx in ((-1, 0.0), (1, 1.1)):
        y = s * 2.55
        paper([((.3 + dx, y * 1.04, .8), 1.15, 1.25, -90), ((.35 + dx, y * 1.04, 2.7), 1.1, 1.15, -90), ((.9 + dx, y * 1.04, 4.1), 1.35, 1.65, -75), ((.3 + dx, y, 5.7), 1.6, 2.25, -100), ((-.1 + dx, y * .92, 7.3), .9, 1.3, -90)], 9)
        B((1.35 + dx, y * 1.04, .62), (3.3, 2.5, 1.2), "shgreen:paper", .38)
        for t in (-.8, 0, .8):
            claw((3.15 + dx, y * 1.04 + t, .46))
    # small arms
    for s in (-1, 1):
        sweep([(3.0, s * 2.1, 8.9), (3.9, s * 2.8, 7.9), (5.1, s * 2.7, 8.15)], [.75, .55, .4], "shgreenM:paper", 7, angle=30)
        ico((5.2, s * 2.68, 8.2), (.52, .45, .42), "shgreen:paper", 1)
        for dz, dy in ((.3, -.25), (-.05, .15), (-.4, -.1)):
            lathe([(.17, 0), (.1, .28), (0, .52)], "shtooth:shgloss", (5.55, s * 2.68 + dy, 8.2 + dz), (0, 110, 0), n=5)


STAGE = {"GymStage": gymstage, "PaperDino": paperdino}
