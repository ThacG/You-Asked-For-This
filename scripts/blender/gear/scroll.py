"""The forbidden stapler scroll: an endless form that unrolls in a spiral, the ink that writes itself on it, staples as large as doors, and the
shadows they nail down. A spiral that grows by the same share with every eighth of a turn looks the same at every size, so two bands are enough
for all of it: the middle of the spiral is the origin, and each further one is turned by 45 degrees and GROW times as large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

PRINT, PRINTB, UNDER, STAPLE, WOOD, PIN, TAR, CRACK, HOT, WRITE, LINES = (f"{n}:scroll" for n in ("gscA", "gscB", "gscU", "gscS", "gscW", "gscP", "gscT", "gscC", "gscH", "gscI", "gscL"))
NEAR, WIDE, GROW = 8., .42, 1.10                                                    # the middle of a band at its beginning, its width as a share of that, and the growth


def edge(q, n, deep, rips):
    """How far a torn edge lies inside of a straight one, for n steps. Zero at both ends, or two bands would not meet."""
    row = np.abs(np.convolve(q.normal(0, 1, n + 8), (.2, .6, .2), 'same')[4:n + 4]) * deep
    for _ in range(rips):
        i = int(q.integers(2, n - 3))
        row[i] += deep * q.uniform(3.2, 5.2)
        row[i + 1] += deep * q.uniform(.8, 1.8)
    fade = np.clip(np.minimum(np.arange(n), n - 1 - np.arange(n)) / 2., 0, 1)
    return row * fade


def band(seed, m):
    """An eighth of the spiral."""
    q = np.random.default_rng(seed)
    n, across = 30, (-.5, -.46, -.38, -.2, 0, .2, .38, .46, .5)
    outer, inner = edge(q, n, .020, 3), edge(q, n, .020, 2)
    lift = [np.convolve(q.uniform(0, 1, n + 8), np.ones(5) / 5, 'same')[4:n + 4] for _ in range(2)]
    fade = np.clip(np.minimum(np.arange(n), n - 1 - np.arange(n)) / 3., 0, 1)

    def spot(i, j):
        u, v = i / (n - 1), -across[j]                                              # from the outer edge to the inner one
        cut = (outer if v > 0 else inner)[i] * step_(.1, .5, abs(v))
        far = NEAR * GROW ** u
        r = far * (1 + WIDE * (v - math.copysign(cut, v)))
        high = (lift[0] if v > 0 else lift[1])[i]
        z = .07 + (.02 + .62 * (max(0, high - .38) * fade[i]) ** 1.1 + .05 * fade[i] * sin(u * 22)) * step_(.3, .5, abs(v)) * 1.9 + .03 * sin(u * 6.28 * 2) * fade[i]
        a = rad(45 * u)
        return r * cos(a), r * sin(a), z
    top = [[spot(i, j) for i in range(n)] for j in range(len(across))]
    grid(top, m, 70)
    low = [[(x, y, z - .07) for x, y, z in row] for row in top]
    grid([r[::-1] for r in low], UNDER, 70)


def step_(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def roller():
    """What is left of the roll. It lies across x and runs to +y."""
    half = NEAR * WIDE / 2
    rows, q = [], np.random.default_rng(31)
    for x in np.linspace(-half, half, 9):
        r = 1.0 + .05 * q.uniform(-1, 1) + (.05 if abs(x) < half * .8 else 0)
        rows.append([(x, r * cos(a) * (1 + .05 * sin(a * 3)), 1.08 + r * sin(a) * (1 + .05 * sin(a * 3))) for a in np.linspace(0, 2 * pi, 25)[:-1]])
    grid(rows, "gscR:scroll", 60, True)
    for s in (-1, 1):
        with at((s * half, 0, 1.08), (0, s * 90, 0)):
            lathe([(.98, -.02), (.80, .05), (.62, .02), (.46, .07), (.3, .04)], UNDER, n=22, angle=30)                       # the layers of the paper
            lathe([(.60, .02), (1.12, .04), (1.24, .12), (1.24, .34), (1.12, .44), (.52, .44), (.44, .38)], WOOD, n=26, angle=40)
            lathe([(.44, .38), (.44, .50), (.30, .54), (.26, .60), (.26, 1.02), (.34, 1.08), (.34, 1.24), (.24, 1.34), (0, 1.36)], PIN, n=16, angle=42)
            for k in range(5):
                with around(72 * k, .86, .42):
                    ico((0, 0, .02), (.10, .10, .06), PIN, 1)


def ribbon(ps, wide, m=WRITE, z=.0, high=.05, n=40, taper=True):
    """A stroke of a broad pen on the floor."""
    line = [Vector((*p, 0)) for p in ps]
    line = [Vector(p) for p in curve([tuple(p) for p in line], max(3, n // max(1, len(ps) - 1)))]
    rows = [[], [], []]
    for i, p in enumerate(line):
        t = i / (len(line) - 1)
        go = (line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]).normalized()
        out = Vector((-go.y, go.x, 0))
        w = wide * (.55 + .45 * abs(go.x * .75 - go.y * .66)) * ((.18 + .82 * min(1, t * 9, (1 - t) * 6)) if taper else 1) / 2
        if 0 < i < len(line) - 1:  # round a sharp bend the pen stands on its edge, or the stroke would turn over
            a, b = line[i] - line[i - 1], line[i + 1] - line[i]
            bend = a.angle(b, 0) / max(1e-4, (a.length + b.length) / 2)
            w = min(w, .85 / max(bend, 1e-3))
        rows[0].append(tuple(p - out * w + Vector((0, 0, z))))
        rows[1].append(tuple(p + Vector((0, 0, z + high))))
        rows[2].append(tuple(p + out * w + Vector((0, 0, z))))
    grid(rows, m, 80)


def signature():
    """Somebody important, in a hurry. Five long, to +x."""
    ribbon([(-2.3, -.5), (-1.9, .2), (-1.45, 1.0), (-1.25, .7), (-1.6, -.2), (-1.75, -.55), (-1.2, -.1), (-.85, .15), (-.95, -.3), (-.55, .1), (-.3, .2), (-.4, -.25), (0, .1), (.25, .15), (.15, -.3), (.6, .0), (1.0, .15), (1.5, .05), (2.5, .35)], .24, n=92)
    ribbon([(-2.6, -.95), (-1.2, -.72), (.4, -.75), (2.1, -.55), (1.5, -.78)], .15, n=26)


def ticks():
    """Three boxes, two of them ticked with much too much ink."""
    for i, y in enumerate((.95, 0, -.95)):
        b = .36
        for p, r in (((-b, y - b), (b, y - b)), ((b, y - b), (b, y + b)), ((b, y + b), (-b, y + b)), ((-b, y + b), (-b, y - b))):
            ribbon([p, ((p[0] + r[0]) / 2, (p[1] + r[1]) / 2), r], .10, n=6, taper=False)
        if i < 2:
            ribbon([(-.34, y + .10), (-.05, y - .25), (.18, y + .22), (.66, y + .74)], .26, z=.02, n=16)


def seal():
    """A seal with a wavy rim, pressed on by nobody."""
    for r, w, wave in ((1.22, .15, .09), (.92, .08, 0)):
        pts = [((r + wave * cos(14 * a)) * cos(a), (r + wave * cos(14 * a)) * sin(a)) for a in np.linspace(0, 2 * pi, 85 if wave else 33)]
        rows = [[(p[0] * k, p[1] * k, z) for p in pts] for k, z in ((1 + w / r / 2, 0), (1, .05), (1 - w / r / 2, 0))]
        grid(rows, WRITE, 80)
    for k in range(18):
        a = 2 * pi * k / 18
        ribbon([(1.0 * cos(a), 1.0 * sin(a)), (1.06 * cos(a), 1.06 * sin(a)), (1.13 * cos(a), 1.13 * sin(a))], .07, n=4, taper=False)
    ribbon([(-.52, .02), (-.16, -.36), (.16, .12), (.62, .52)], .27, n=18)


def staple():
    """A staple as large as a door, 4.6 wide and 6.6 high. The points are at the origin of z."""
    sec = [(-.40, -.34), (-.34, -.42), (.34, -.42), (.40, -.34), (.40, .34), (.34, .42), (-.34, .42), (-.40, .34)]
    half, top, r = 1.9, 6.15, .75
    bend = lambda s: [(s * (half - r + r * sin(a)), 0, top - r + r * cos(a)) for a in np.linspace(pi / 2, 0, 6)]
    way = [(-half, 0, 1.25), (-half, 0, 2.4), (-half, 0, 4.2)] + bend(-1) + [(0, 0, top)] + bend(1)[::-1] + [(half, 0, 4.2), (half, 0, 2.4), (half, 0, 1.25)]
    sweep(way, 1., STAPLE, section=sec, caps=False, angle=40)
    for s in (-1, 1):                                                               # cut off at an angle, the longer side outside
        ring = [(s * half + x, y) for x, y in ((-.42, -.40), (.42, -.40), (.42, .40), (-.42, .40))]
        up, mid, tip = [(x, y, 1.3) for x, y in ring], [(s * half + (x - s * half) * .94, y * .9, .7) for x, y in ring], [(s * (half + .24) + (x - s * half) * .07, y * .30, 0) for x, y in ring]
        grid([tip, mid, up], STAPLE, 30, True)
        face([p for p in tip[::-1]], STAPLE)


def page():
    """A torn form in the air, 3 by 4. Printed on its lower side, the side everybody sees."""
    q = np.random.default_rng(33)
    n = 9
    cut = [q.uniform(0, .22, n) for _ in range(4)]

    def spot(i, j):
        u, v = i / (n - 1), j / (n - 1)
        x, y = -1.5 + 3 * u, -2 + 4 * v
        x += (cut[0][j] if i == 0 else 0) - (cut[1][j] if i == n - 1 else 0)
        y += (cut[2][i] if j == 0 else 0) - (cut[3][i] if j == n - 1 else 0)
        return x, y, .34 * sin(v * 3.6 + .5) + .22 * cos(u * 4.1 + v) + .5 * max(0, u + v - 1.55) ** 1.3 * 2
    top = [[spot(i, j) for i in range(n)] for j in range(n)]
    grid([[(x, y, z + .05) for x, y, z in r] for r in top], UNDER, 75)
    grid([r[::-1] for r in top], "gscF:scroll", 75)


def shadow():
    """Where somebody stands, and where it was nailed down six studs farther at +y: a shadow that is pulled like tar."""
    q = np.random.default_rng(35)
    ys = np.linspace(-1.7, 7.3, 34)

    def half(y):
        feet = 1.75 * max(0, 1 - (y / 1.72) ** 2) ** .5 if y < 0 else 1.75
        pull = .78 + .97 * math.exp(-(max(0, y) / 1.75) ** 1.6) + .85 * math.exp(-((y - 6.1) / .95) ** 2)
        end = max(0, 1 - max(0, (y - 6.3) / 1.02) ** 2) ** .5
        return min(feet, pull) * end if y < 0 else pull * end
    L, R = ([half(y) * (1 + .07 * q.normal()) for y in ys] for _ in range(2))
    rows = []
    for k, z in ((-1, 0), (-.86, .07), (0, .05), (.86, .07), (1, 0)):
        rows.append([((R[i] if k > 0 else L[i]) * -k, y, z) for i, y in enumerate(ys)])
    grid(rows, TAR, 80)
    for s, a, b, far in ((1, 1.5, 5.3, 1.75), (-1, 1.1, 5.0, 1.55), (1, 2.6, 4.9, 1.2), (-1, 2.9, 5.4, 1.05)):                                 # strings that tore off at the side
        pts = [(s * half(a) * .9, a, .03), (s * far * .92, a + (b - a) * .28, .05), (s * far * .80, a + (b - a) * .66, .05), (s * half(b) * .9, b, .03)]
        sweep([tuple(p) for p in curve(pts, 5)], [.16, .13, .10, .08, .07, .06, .06, .06, .06, .07, .08, .09, .10, .12, .15, .16][:len(curve(pts, 5))], TAR, 4, angle=80)
    for _ in range(7):
        a, r = q.uniform(0, 6.28), q.uniform(1.5, 2.1)
        ico((r * cos(a), 6.1 + .8 * r * sin(a), .02), (q.uniform(.10, .22), q.uniform(.10, .22), .05), TAR, 1)


def cracked():
    """A tile that a leg went through: a hole that glows, cracks, and splinters that stand up."""
    q = np.random.default_rng(37)
    rim = [(.62 * cos(a) * q.uniform(.8, 1.2), .62 * sin(a) * q.uniform(.8, 1.2), .05) for a in np.linspace(0, 2 * pi, 15)[:-1]]
    for i in range(14):
        a, b = rim[i], rim[(i + 1) % 14]
        face([a, b, (0, 0, .03)], HOT)
    for k in range(9):
        a = 2 * pi * k / 9 + q.uniform(-.2, .2)
        r, long, pts = .5, q.uniform(1.5, 2.9), []
        while r < long:
            pts.append((r * cos(a), r * sin(a)))
            r += q.uniform(.35, .6)
            a += q.uniform(-.28, .28)
        for i, (p, s) in enumerate(zip(pts, pts[1:])):
            t0, t1 = 1 - i / len(pts), 1 - (i + 1) / len(pts)
            n_ = Vector((p[1] - s[1], s[0] - p[0], 0)).normalized()
            w0, w1 = .17 * t0, .17 * t1 * (i + 2 < len(pts))
            P, S_ = Vector((*p, .045)), Vector((*s, .045))
            f = [tuple(P - n_ * w0), tuple(S_ - n_ * w1), tuple(S_ + n_ * w1), tuple(P + n_ * w0)]
            face(f if w1 > .01 else [f[0], f[1], f[3]], CRACK if i else HOT)
    for k in range(11):
        a, r = 2 * pi * k / 11 + q.uniform(-.25, .25), q.uniform(.72, 1.15)
        long, wide, high = q.uniform(.4, .85), q.uniform(.25, .5), q.uniform(.35, .85)
        with at((r * cos(a), r * sin(a), -.05), (0, 0, math.degrees(a))):
            A, B, C, D = (-.12, -wide / 2, 0), (-.12, wide / 2, 0), (.16 * long, 0, 0), (-.30 * high, q.uniform(-.1, .1), high)
            for f in ((B, A, D), (A, C, D), (C, B, D)):
                face(f, "gscK:scroll")


def streaks():
    """Lines that a staple leaves in the air above it, ten high."""
    q = np.random.default_rng(39)
    for s in (-1, 1):
        for _ in range(7):
            x, y, z = s * 1.9 + q.normal(0, .34), q.normal(0, .34), q.uniform(0, 2.4)
            needle_(x, y, z, q.uniform(4.2, 8.2), q.uniform(.05, .13))
    for _ in range(8):
        needle_(q.uniform(-1.8, 1.8), q.normal(0, .25), q.uniform(1.5, 4), q.uniform(3, 6.5), q.uniform(.04, .09))


def needle_(x, y, z, long, r):
    for k in range(3):
        a, b = 2.0944 * k, 2.0944 * (k + 1)
        low = [(x + r * cos(t), y + r * sin(t), z + .5) for t in (a, b)]
        face([low[0], low[1], (x, y, z + long)], LINES)
        face([low[1], low[0], (x, y, z)], LINES)


MODELS = {"GearScrollBandA": lambda: band(41, PRINT), "GearScrollBandB": lambda: band(42, PRINTB), "GearScrollRoller": roller, "GearScrollSign": signature, "GearScrollTicks": ticks, "GearScrollSeal": seal,
          "GearScrollStaple": staple, "GearScrollPage": page, "GearScrollShadow": shadow, "GearScrollCrack": cracked, "GearScrollStreaks": streaks}
