"""The final deadline: a ball of crumpled forms, a beam of torn ink round a core of light, sheets that burn, and the corner of a wall with a
round hole in it. The beam lies along the y axis: a piece is 10 long and one thick from the middle outwards, both ends fit together, and the
mouth, 6 long, opens from the hands to a whole piece. It goes to -y. All as large as in the game unless it is one thick. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

PAPER, LIT, INK, VEIN, CORE, CHAR, EMBER, FLAME, LINE = (f"{n}:late" for n in ("gdlP", "gdlQ", "gdlI", "gdlV", "gdlC", "gdlA", "gdlE", "gdlF", "gdlL"))
ROCK, ROCKD = "gdlW:late", "gdlX:late"
LONG, MOUTH = 10., 6.


# The beam --------------------------------------------------------------------------------------------------------------------------------------
def whole(y):
    return 1.


def mouth(y):
    """How thick it is, y from 0 at the hands to MOUTH."""
    u = min(1, max(0, y / MOUTH))
    return .16 + .84 * (u * u * (3 - 2 * u)) ** .8 + .16 * sin(pi * u) * u


def helix(turn, y, r, thick):
    a = rad(turn + 360 * y / LONG)
    return Vector((cos(a) * r * thick, -y, sin(a) * r * thick)), Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))


def bristle(turn, v, y0, y1, w, m, open_, steps, lift=0., loose=0., phase=0., thin=1.):
    """One hair of a stroke. v: degrees beside its middle. loose: whether it begins and ends in a point here, or goes on in the next piece."""
    rows = []
    for i in range(steps + 1):
        u = i / steps
        y = y0 + (y1 - y0) * u
        k = open_(y)
        t = 2 * pi * y / LONG
        wave = .10 * sin(t * 2 + turn) + .05 * sin(t * 3 + phase) + lift * (sin(pi * u) if loose else 1)
        fat = (min(1, u * 7 + .03) * min(1, (1 - u) * 4 + .03)) if loose else 1 + .22 * sin(t * 2 + phase * 2)
        c, out, side_ = helix(turn + v * (1 + .16 * sin(t + phase)), y, .80 + wave, k)
        s = w * fat * thin * k ** .8
        d = s * .42
        rows.append([tuple(c + side_ * s), tuple(c + out * d + side_ * s * .2), tuple(c - side_ * s), tuple(c - out * d)])
    grid(rows, m, 50, True)


def strokes(long, open_, seed, hairs):
    q = np.random.default_rng(seed)
    steps = 20 if long == LONG else 13
    for n, turn in enumerate((0, 128, 236)):
        fat = (1., .74, .88)[n]
        for i, v in enumerate((-15, -5, 5, 15)):
            bristle(turn, v * fat * 1.35, 0, long, .165 * fat, INK, open_, steps, .03 * sin(i * 2.1 + n), phase=i * 1.7 + n)
        for _ in range(hairs):                                                       # it frays: short ones that stand off
            y0 = q.uniform(0, long - 2.6)
            bristle(turn, q.choice((-1, 1)) * q.uniform(22, 40) * fat, y0, y0 + q.uniform(1.6, 2.6), q.uniform(.04, .09), INK, open_, 6, q.uniform(.02, .24), 1, q.uniform(0, 6))


def veins(long, open_, seed, hairs):
    """The light between them, on the edges of the strokes. One colour, it shines by itself."""
    q = np.random.default_rng(seed)
    steps = 20 if long == LONG else 13
    for n, turn in enumerate((0, 128, 236)):
        fat = (1., .74, .88)[n]
        for s in (-1, 1):
            bristle(turn, s * 28 * fat, 0, long, .058, VEIN, open_, steps, -.03, phase=n + s)
        for _ in range(hairs):
            y0 = q.uniform(0, long - 2.4)
            bristle(turn, q.uniform(-30, 30) * fat, y0, y0 + q.uniform(1.2, 2.4), q.uniform(.026, .046), VEIN, open_, 5, q.uniform(.08, .20), 1, q.uniform(0, 6))


def core(long, open_):
    rows = []
    steps = 16
    for i in range(steps + 1):
        y = long * i / steps
        t = 2 * pi * y / LONG
        row = []
        for j in range(12):
            a = 2 * pi * j / 12
            r = .40 + .035 * sin(3 * a - 2 * t) + .025 * sin(5 * a + 3 * t + 1)
            row.append((cos(a) * r * open_(y) ** .9, -y, sin(a) * r * open_(y) ** .9))
        rows.append(row)
    grid(rows, CORE, 80, True)
    face(rows[0][::-1], CORE), face(rows[-1], CORE)


# The ball ---------------------------------------------------------------------------------------------------------------------------------------
def crumpled(q, c, out, w, h, lift, m=PAPER):
    """A crumpled sheet that lies round the ball with its middle at c. Its rim stands off by lift."""
    up = Vector((0, 0, 1)) if abs(out.z) < .9 else Vector((1, 0, 0))
    x = up.cross(out).normalized()
    z = out.cross(x)
    a = q.uniform(0, 2 * pi)
    x, z = x * cos(a) + z * sin(a), z * cos(a) - x * sin(a)
    R = c.length
    P = []
    for j in range(4):
        row = []
        for i in range(4):
            u, v = i / 3 * 2 - 1 + q.uniform(-.12, .12), j / 3 * 2 - 1 + q.uniform(-.12, .12)
            p = (c + x * u * w / 2 + z * v * h / 2).normalized()
            rim = max(abs(u), abs(v)) > .8
            row.append(p * (R + (lift * q.uniform(.3, 1.4) if rim else q.uniform(-.03, .03))))
        P.append(row)
    for s in (1, -1):                                                                # every facet has its own light
        for j in range(3):
            for i in range(3):
                p = [P[j][i], P[j][i + 1], P[j + 1][i + 1], P[j + 1][i]]
                p = [v - out * .012 * (s < 0) for v in p]
                for t in ((0, 1, 2), (0, 2, 3)) if (i + j) % 2 else ((0, 1, 3), (1, 2, 3)):
                    f = [tuple(p[k]) for k in t]
                    n = (p[t[1]] - p[t[0]]).cross(p[t[2]] - p[t[0]])
                    face(f if (n.dot(out) > 0) == (s > 0) else f[::-1], m if s > 0 else LIT)


def ball_():
    """One thick, open at the front, where the light comes out."""
    q = np.random.default_rng(23)
    n = 34
    for i in range(n):
        y = 1 - 2 * (i + .5) / n
        r = math.sqrt(1 - y * y)
        a = i * 2.39996
        out = Vector((r * cos(a), -y, r * sin(a)))
        if out.y < -.80:
            continue
        front_ = max(0, -out.y)
        crumpled(q, out * q.uniform(.80, .94), out, q.uniform(.66, .92), q.uniform(.76, 1.06), .04 + .24 * front_ + .05 * q.uniform())


# Sheets -----------------------------------------------------------------------------------------------------------------------------------------
def tongue(c, h, w, lean, q):
    """A small flame, seen from both sides."""
    n = 5
    l, r = [], []
    for i in range(n + 1):
        u = i / n
        k = sin(pi * min(1, u * .82 + .18)) * (1 - u) ** .35
        x = c[0] + lean * u * u * h + .10 * h * sin(u * 5 + c[0] * 9)
        l.append((x - w * k / 2, c[1] + .03, c[2] + h * u)), r.append((x + w * k / 2, c[1] + .03, c[2] + h * u))
    for s in (1, -1):
        for i in range(n):
            p = [l[i], r[i], r[i + 1], l[i + 1]]
            p = [(a, b - .02 * s, d) for a, b, d in p]
            face(p if s > 0 else p[::-1], FLAME)


def burning(seed, w, h, bend, eaten, calendar=False):
    """A sheet whose lower right side burns: eaten says how far. Its front looks to -y, and it is w wide and h high."""
    form = "gdlK:late" if calendar else "gdlS:late"
    q = np.random.default_rng(seed)
    nu, nv = 9, 10
    jag = [q.uniform(-.06, .06) for _ in range(40)]

    def gone(x, z):
        """How far inside the paper this is, below 0 it is burnt away."""
        u, v = x / w + .5, z / h + .5
        return (v + (1 - u) * .9) - eaten + jag[int(u * 20) % 40] + .05 * sin(u * 17) + .04 * sin(v * 23)

    def surf(x, z):
        u, v = x / w * 2, z / h * 2
        return (x, -bend * (1 - .6 * u * u) + bend * .9 * v * abs(v) * .5 + .05 * sin(x * 4 + z * 3), z)
    xs, zs = [w * (i / nu - .5) for i in range(nu + 1)], [h * (j / nv - .5) for j in range(nv + 1)]
    lips = []
    for j in range(nv):
        for i in range(nu):
            quad = [(xs[i], zs[j]), (xs[i + 1], zs[j]), (xs[i + 1], zs[j + 1]), (xs[i], zs[j + 1])]
            d = [gone(*p) for p in quad]
            if max(d) <= 0:
                continue
            pts, cut = [], []
            for k in range(4):                                                       # cut the cell where the fire is
                a, b, da, db = quad[k], quad[(k + 1) % 4], d[k], d[(k + 1) % 4]
                if da > 0:
                    pts.append(a)
                if (da > 0) != (db > 0):
                    t = da / (da - db)
                    c = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
                    pts.append(c), cut.append(c)
            if len(pts) < 3:
                continue
            p3 = [Vector(surf(*p)) for p in pts]
            m = CHAR if min(d) < .07 else form
            face([tuple(p) for p in p3], m), face([tuple(p + Vector((0, .025, 0))) for p in p3[::-1]], m)
            lips += cut
    lips.sort()
    for i, (x, z) in enumerate(lips):                                                # glowing lip and flames
        if i % 2 == 0:
            c = surf(x, z)
            k = q.uniform(.5, 1.)
            tongue((c[0], c[1], c[2] - .04), .66 * k * min(w, h) * .6, .17 * k, q.uniform(-.2, .3), q)
    if calendar:
        box((0, -.02 - bend * .2, h / 2 - .02), (w * 1.02, .09, .18), EMBER, .02)
        for k in range(5):
            torus((w * (-.4 + .2 * k), -.02 - bend * .2, h / 2 + .06), .085, .018, LINE, (0, 90, 0), n=8, k=4)


def scrap():
    q = np.random.default_rng(5)
    c = Vector((0, -1.0, 0))
    crumpled(q, c, Vector((0, -1, 0)), .9, .7, .10)
    

# The wall ---------------------------------------------------------------------------------------------------------------------------------------
IN = .84


def rim(a, q=None, k=1.):
    """How far the hole goes at this angle."""
    return IN + k * (.035 * sin(a * 7 + .6) + .028 * sin(a * 13 + 2) + .02 * sin(a * 23))


def corner():
    """The upper right quarter of a wall with a round hole, the hole round the origin, one high and one wide. Blocks with joints, torn at the hole."""
    q = np.random.default_rng(41)
    rows, d = 4, .16
    for j in range(rows):
        z0, z1 = j / rows, (j + 1) / rows
        cuts = [0, .28, .62, 1.] if j % 2 else [0, .44, .80, 1.]
        for x0, x1 in zip(cuts, cuts[1:]):
            g = .006
            pts = []
            corners_ = [(x0 + g, z0 + g), (x1 - g, z0 + g), (x1 - g, z1 - g), (x0 + g, z1 - g)]
            line = []
            for a, b in zip(corners_, corners_[1:] + corners_[:1]):
                for t in np.linspace(0, 1, 7)[:-1]:
                    line.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
            inside_ = [math.hypot(x, z) > rim(math.atan2(z, x)) for x, z in line]
            if not any(inside_):
                continue
            if not all(inside_):
                out = []
                for k in range(len(line)):
                    a, b, ia, ib = line[k], line[(k + 1) % len(line)], inside_[k], inside_[(k + 1) % len(line)]
                    if ia:
                        out.append(a)
                    if ia != ib:
                        lo, hi = (a, b) if ia else (b, a)
                        for _ in range(12):
                            m_ = ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2)
                            lo, hi = (m_, hi) if math.hypot(*m_) > rim(math.atan2(m_[1], m_[0])) else (lo, m_)
                        out.append(lo)
                        if ia:                                                       # along the hole until it comes back in
                            a0 = math.atan2(lo[1], lo[0])
                            for kk in range(1, len(line)):
                                c, e = line[(k + kk) % len(line)], line[(k + kk + 1) % len(line)]
                                if inside_[(k + kk + 1) % len(line)]:
                                    a1 = math.atan2(e[1], e[0])
                                    break
                            n = max(2, int(abs(a1 - a0) / .07))
                            for s in range(1, n):
                                t = a0 + (a1 - a0) * s / n
                                out.append((cos(t) * rim(t), sin(t) * rim(t)))
                line = out
            if len(line) < 3:
                continue
            t = d * q.uniform(.90, 1.06)
            front(line, -t, t, ROCK if (j + int(x0 * 10)) % 3 else ROCKD, 0)
    front([(rim(a) * cos(a) * 1.03, rim(a) * sin(a) * 1.03) for a in np.linspace(0, pi / 2, 20)] + [(0.01, 1), (1, 1), (1, .01)], -d * .8, d * .8, ROCKD, 0)   # mortar


def ember():
    """What glows on the edge of that hole, with licks of fire. It shines by itself."""
    q = np.random.default_rng(43)
    n = 26
    rows = []
    for i in range(n + 1):
        a = pi / 2 * i / n
        r0, r1 = rim(a) - .030, rim(a) + .012 + .045 * abs(sin(a * 19 + 1)) * abs(sin(a * 7))
        rows.append([(cos(a) * r0, 0, sin(a) * r0), (cos(a) * r1, -.185, sin(a) * r1), (cos(a) * (r1 + .012), 0, sin(a) * (r1 + .012)), (cos(a) * r1, .185, sin(a) * r1)])
    grid(rows, EMBER, 60, True)
    for i in range(7):                                                               # cracks that run on into the wall
        a = pi / 2 * (i + q.uniform(.2, .8)) / 7
        r, w = rim(a) + .01, q.uniform(.012, .02)
        pts = [(r, a)]
        for _ in range(3):
            r, a = r + q.uniform(.035, .085), a + q.uniform(-.06, .06)
            pts.append((r, a))
        for s in (-1, 1):
            for (r0, a0), (r1, a1), k0, k1 in zip(pts, pts[1:], (1, .7, .4), (.7, .4, .05)):
                l = [(cos(a0) * r0 - sin(a0) * w * k0, sin(a0) * r0 + cos(a0) * w * k0), (cos(a1) * r1 - sin(a1) * w * k1, sin(a1) * r1 + cos(a1) * w * k1),
                     (cos(a1) * r1 + sin(a1) * w * k1, sin(a1) * r1 - cos(a1) * w * k1), (cos(a0) * r0 + sin(a0) * w * k0, sin(a0) * r0 - cos(a0) * w * k0)]
                f = [(x, s * .176, z) for x, z in l]
                face(f if s > 0 else f[::-1], EMBER)
    for i in range(9):                                                               # licks that lean inwards and up
        a = pi / 2 * (i + .5) / 9
        r = rim(a)
        h = q.uniform(.06, .13)
        for s in (-1, 1):
            y = .09 * s
            b0, b1 = (cos(a - .035) * r, sin(a - .035) * r), (cos(a + .035) * r, sin(a + .035) * r)
            tip = (cos(a) * (r - h * .6), sin(a) * (r - h * .6) + h * .7)
            f = [(b0[0], y, b0[1]), (b1[0], y, b1[1]), (tip[0], y * .6, tip[1])]
            face(f, EMBER), face(f[::-1], EMBER)


MODELS = {"GearDeadlineBall": ball_, "GearDeadlineInk": lambda: strokes(LONG, whole, 31, 5), "GearDeadlineVein": lambda: veins(LONG, whole, 33, 4), "GearDeadlineCore": lambda: core(LONG, whole),
          "GearDeadlineInkMouth": lambda: strokes(MOUTH, mouth, 35, 4), "GearDeadlineVeinMouth": lambda: veins(MOUTH, mouth, 37, 3), "GearDeadlineCoreMouth": lambda: core(MOUTH, mouth),
          "GearDeadlineSheetA": lambda: burning(51, 1.5, 2.1, .28, .62), "GearDeadlineSheetB": lambda: burning(53, 1.7, 1.7, .22, .50, True), "GearDeadlineScrap": scrap,
          "GearDeadlineCorner": corner, "GearDeadlineEmber": ember}
