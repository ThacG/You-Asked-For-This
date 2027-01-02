"""The lunch break: a clock dial that stands up behind whoever stops the time, its hands and wheels, the glass in twelve pieces, a ring of slabs with
numerals for the floor, hands of light, the torn edge of the wall of light, and for the hand a pocket watch and half a sandwich.
Dial, glass and ring are as large as in the game, the dial 11 wide, its middle at the origin. Watch and sandwich are five times as large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403
from doors import ribbon

NUMERALS = ("XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI")
BRASS, BRASSD = "gbrassO:polished", "gbrassOD:polished"               # older and darker than that of the other gear
LIGHT, GLASS, SLATE, SLATED = "gglow:inlay", "gpane:inlay", "gslat:slate", "gslatD:slate"
CRUMB, CRUST, LEAF, TOMATO, CHEESE = "gcrumb:food", "gcrust:food", "gleaf:food", "gtoma:food", "gchees:food"
WIDE = {"I": .33, "V": .66, "X": .66}
R = 4.28                                                             # of the glass


def numeral(word, high, put, m):
    """Flat letters with serifs. put turns (to the right, up), measured from the middle of the word, into a place."""
    def bar(a, b, w):
        """Slanted or upright, cut off level above and below."""
        q = [put(a[0] - w / 2, a[1]), put(a[0] + w / 2, a[1]), put(b[0] + w / 2, b[1]), put(b[0] - w / 2, b[1])]
        face(q, m)
    k, x = high, -sum(WIDE[c] for c in word) * high / 2
    for c in word:
        w, mid = WIDE[c] * k, x + WIDE[c] * k / 2
        if c == "I":
            bar((mid, -.5 * k), (mid, .5 * k), .17 * k)
            feet = [(mid, -1, .32), (mid, 1, .32)]
        elif c == "V":
            bar((mid, -.5 * k), (mid - .24 * k, .5 * k), .18 * k), bar((mid, -.5 * k), (mid + .24 * k, .5 * k), .10 * k)
            feet = [(mid - .24 * k, 1, .32), (mid + .24 * k, 1, .26)]
        else:
            bar((mid + .24 * k, -.5 * k), (mid - .24 * k, .5 * k), .18 * k), bar((mid - .24 * k, -.5 * k), (mid + .24 * k, .5 * k), .10 * k)
            feet = [(mid - .24 * k, 1, .32), (mid + .24 * k, 1, .26), (mid + .24 * k, -1, .32), (mid - .24 * k, -1, .26)]
        for fx, up, wide in feet:
            lo, hi = sorted((up * .5 * k, up * .42 * k))
            bar((fx, lo), (fx, hi), wide * k)
        x += w


def spin(profile, m, n=48, angle=42, **k):
    """Turned on an axis that looks to the front: (radius, how far to the front)."""
    lathe(profile, m, rot=(90, 0, 0), n=n, angle=angle, **k)


def leaf(a, long, wide, m=BRASS):
    """One lobe of the crest, from (0, 0) outwards, a degrees from upright."""
    with at((0, 0, 0), (0, a, 0)):
        ball((0, -.34, long * .55), (wide, .24, long * .5), m, n=10)
        ball((0, -.46, long * .62), (wide * .42, .22, long * .34), BRASSD, n=8)


def dial():
    spin([(4.20, .30), (4.24, .55), (4.36, .68), (4.52, .68), (4.62, .56), (4.74, .56), (4.84, .84), (5.02, .96), (5.28, .96), (5.46, .82), (5.52, .58), (5.52, -.30), (5.40, -.46), (4.30, -.46), (4.20, -.34)], BRASS, n=56, angle=34)
    spin([(2.46, .30), (4.22, .30)][::-1], "givory:enamel", n=56)
    lathe([(4.22, .34), (2.46, .34)], BRASSD, rot=(-90, 0, 0), n=56)
    spin([(2.34, -.40), (2.56, -.40), (2.60, .36), (2.50, .46), (2.38, .46), (2.30, .34)][::-1], BRASS, n=40, angle=36)
    for i in range(3):                                               # what the wheels hang on
        with at((0, 0, 0), (0, i * 120 + 30, 0)):
            box((0, .20, 1.24), (.34, .22, 2.4), BRASSD, .05, seg=1)
    spin([(.42, -.30), (.42, .02), (.30, .10), (.20, .12), (.20, .62), (0, .62)], BRASS, n=16)
    for i in range(8):
        a = rad(i * 45)
        with at((5.15 * sin(a), -.93, 5.15 * cos(a))):
            spin([(.30, -.04), (.30, .05), (.22, .20), (.10, .27), (0, .29)], BRASS, n=12, angle=70)
    for i, word in enumerate(NUMERALS):
        a = rad(i * 30)
        def put(x, z, a=a):
            z += 3.36
            return x * cos(a) + z * sin(a), -.335, -x * sin(a) + z * cos(a)
        numeral(word, 1.06 if len(word) < 4 else .92, put, "ghole:pad")
    for i in range(60):                                              # the minutes
        a, w, r0 = rad(i * 6), (.055 if i % 5 == 0 else .025), (4.02 if i % 5 == 0 else 4.08)
        f = lambda x, z: (x * cos(a) + z * sin(a), -.33, -x * sin(a) + z * cos(a))
        face([f(-w, r0), f(w, r0), f(w, 4.17), f(-w, 4.17)], "ghole:pad")
    for s in (-1, 1):                                                # two scrolls, and a fan of leaves between them
        line = [(s * .55, 5.72), (s * 1.3, 6.12), (s * 2.1, 6.02), (s * 2.75, 5.42), (s * 3.35, 4.92), (s * 3.95, 4.95), (s * 4.22, 5.45), (s * 3.92, 5.88), (s * 3.52, 5.72), (s * 3.56, 5.42)]
        pts = [(p[0], -.25, p[1]) for p in curve([(x, z, 0) for x, z in line], 3)]
        n = len(pts) - 1
        sweep(pts, [.20 + .20 * sin(pi * min(1, .15 + i / n * .95)) for i in range(n + 1)], BRASS, 8, angle=70)
        inner = [(s * .75, 6.35), (s * 1.35, 6.95), (s * 2.05, 6.95), (s * 2.3, 6.45), (s * 1.95, 6.15), (s * 1.66, 6.42)]
        pts = [(p[0], -.25, p[1]) for p in curve([(x, z, 0) for x, z in inner], 3)]
        n = len(pts) - 1
        sweep(pts, [.28 - .10 * i / n for i in range(n + 1)], BRASS, 7, angle=70)
        for x, z, r in ((3.58, 5.48, .26), (1.72, 6.42, .24)):
            ball((s * x, -.32, z), (r, .34, r), BRASSD, n=10)
    with at((0, 0, 5.55)):
        for a, long, wide in ((-62, 1.75, .36), (62, 1.75, .36), (-34, 2.15, .40), (34, 2.15, .40), (0, 2.65, .48)):
            leaf(a, long, wide)
        ball((0, -.48, .28), (.52, .36, .42), BRASS, n=12)


def hand(shape, rings, hub_):
    """One hand that points up, its hub at the origin. shape: (half as wide, how high)."""
    pts = [(w, z) for w, z in shape] + [(-w, z) for w, z in shape[::-1] if w > 0]
    front(pts, -.09, .09, BRASS, b=.05, seg=1)
    for x, z, r, t in rings:
        torus((x, 0, z), r, t, BRASS, (90, 0, 0), n=14, k=6)
    spin([(hub_, -.10), (hub_, .10), (hub_ * .8, .17), (hub_ * .6, .17), (hub_ * .5, .30), (0, .38)], BRASS, n=18, angle=45)
    lathe([(hub_, .10), (0, .10)], BRASS, rot=(-90, 0, 0), n=18)


def long():
    hand([(.10, 0), (.09, 1.15), (.19, 1.28), (.19, 1.38), (.08, 1.5), (.08, 2.35), (.17, 2.62), (.31, 2.86), (.12, 3.2), (.0, 4.05)], [(s * .22, 1.72, .17, .055) for s in (-1, 1)] + [(0, 2.16, .2, .06)], .40)


def short():
    hand([(.11, 0), (.10, .62), (.20, .74), (.10, .86), (.10, 1.42), (.20, 1.62), (.36, 1.84), (.14, 2.15), (.0, 2.75)], [(s * .30, 1.14, .24, .065) for s in (-1, 1)], .44)


def wheel(r, teeth, spokes, deep, rim):
    """A wheel of the works, its axis to the front."""
    out, inn, step_ = [], [], 2 * pi / teeth
    for i in range(teeth):
        for t, q in ((-.34, r - .2), (-.20, r), (.20, r), (.34, r - .2)):
            a = (i + t) * step_
            out.append((q * sin(a), q * cos(a))), inn.append((rim * sin(a), rim * cos(a)))
    e, n = .05, len(out)
    small = lambda P, k: [(x * k, z * k) for x, z in P]
    rows = [[(x, y, z) for x, z in P] for P, y in ((inn, deep / 2), (small(out, 1 - e / r), deep / 2), (out, deep / 2 - e), (out, e - deep / 2), (small(out, 1 - e / r), -deep / 2), (small(inn, 1.03), -deep / 2), (inn, e - deep / 2), (inn, deep / 2))]
    grid(rows, BRASSD, 36, closed=True)
    for i in range(spokes):
        with at((0, 0, 0), (0, 360 / spokes * i, 0)):
            mid, half = (rim + .1) / 2, (rim + .1)
            front([(-.17 * r, .1), (.17 * r, .1), (.10 * r, mid), (.15 * r, half), (-.15 * r, half), (-.10 * r, mid)], -deep * .34, deep * .34, BRASSD, b=.04, seg=1)
    spin([(.27 * r, -deep * .6), (.27 * r, deep * .6), (.20 * r, deep * .75), (.13 * r, deep * .75), (.11 * r, deep * .95), (0, deep * 1.05)], BRASS, n=16, angle=45)
    lathe([(.27 * r, deep * .6), (0, deep * .6)], BRASS, rot=(-90, 0, 0), n=16)


CUT = [(2, .8), (-6, 1.5), (4, 2.2), (-4, 3.1), (2, R)]                # one crack from the middle to the rim, (degrees, radius)
LOWER = [(22, 2.7), (38, 2.45), (60, 2.0), (82, 2.5), (102, 2.2)]
BC, CD = [(43, 3.3), (36, R)], [(77, 3.4), (84, R)]


def pieces():
    """Four pieces that fill a third of the glass. Turned by 120 and 240 degrees they fill all of it."""
    rim = lambda a, b: [(a + (b - a) * i / 4, R) for i in range(1, 4)]
    nxt = [(a + 120, r) for a, r in CUT]
    return {"A": [(0, 0)] + CUT[:3] + LOWER + nxt[:3][::-1],
            "B": [CUT[2], *CUT[3:], *rim(2, 36), BC[1], BC[0], LOWER[1], LOWER[0]],
            "C": [LOWER[1], *BC, *rim(36, 84), CD[1], CD[0], LOWER[3], LOWER[2]],
            "D": [LOWER[3], *CD, *rim(84, 122), nxt[4], nxt[3], nxt[2], LOWER[4]]}


def middle(key):
    P = [(r * sin(rad(a)), r * cos(rad(a))) for a, r in pieces()[key]]
    return sum(x for x, _ in P) / len(P), sum(z for _, z in P) / len(P)


def shard(key):
    """Its origin is its own middle, see middle()."""
    cx, cz = middle(key)
    P = [(r * sin(rad(a)) - cx, r * cos(rad(a)) - cz) for a, r in pieces()[key]]
    P = [(x * .985, z * .985) for x, z in P][::-1]                    # anticlockwise seen from the front
    inner = [(x * (1 - .11 / max(.5, np.hypot(x, z))), z * (1 - .11 / max(.5, np.hypot(x, z)))) for x, z in P]
    at_ = lambda Q, y: [(x, y, z) for x, z in Q]
    face(at_(inner, -.11), GLASS), face(at_(inner, .11)[::-1], GLASS)
    grid([at_(inner, .11), at_(P, .05), at_(P, -.05), at_(inner, -.11)], LIGHT, 20, closed=True)


def slabs_(which):
    """Every third slab of the ring. Returns where its top lies, for the numerals."""
    tops = []
    for i in range(which, 12, 3):
        q = np.random.default_rng(900 + i)
        a0, a1 = i * 30 - 15 + .7, i * 30 + 15 - .7
        r0, r1 = 5.25 + q.uniform(-.2, .25), 8.35 + q.uniform(-.25, .45)
        tx, tr, base = q.uniform(-.055, .055), q.uniform(-.03, .05), q.uniform(.26, .42)
        ring = []
        for t, r in ((0, r0), (.5, r0 + .1), (1, r0), (1, (r0 + r1) / 2), (1, r1), (.66, r1 + .1), (.3, r1), (0, r1 - .1), (0, (r0 + r1) / 2)):
            a = rad(a0 + (a1 - a0) * min(1, max(0, t + q.uniform(-.035, .035))))
            r += q.uniform(-.14, .14)
            ring.append((r * sin(a), r * cos(a)))
        mid = np.mean(ring, 0)
        m = rad(i * 30)
        def top(x, y, mid=mid, tx=tx, tr=tr, base=base, m=m):
            dx, dy = x - mid[0], y - mid[1]
            return base + (dx * cos(m) - dy * sin(m)) * tx + (dx * sin(m) + dy * cos(m)) * tr
        shrink = lambda k: [(mid[0] + (x - mid[0]) * k, mid[1] + (y - mid[1]) * k) for x, y in ring]
        tops.append((i, top, r0, r1))
        rows = [[(x, y, -.5) for x, y in shrink(1.02)], [(x, y, top(x, y) - .14) for x, y in ring], [(x, y, top(x, y)) for x, y in shrink(.93)]]
        grid(rows, SLATED, 24, closed=True), face(rows[-1], SLATE)
    return tops


def figures():
    for which in range(3):
        kit.STACK.append(kit.STACK[-1])
        keep, kit.emit = kit.emit, lambda *a, **k: None               # only to ask where the tops are
        g, f = globals()['grid'], globals()['face']
        globals()['grid'] = globals()['face'] = lambda *a, **k: None
        tops = slabs_(which)
        globals()['grid'], globals()['face'], kit.emit = g, f, keep
        kit.STACK.pop()
        for i, top, r0, r1 in tops:
            m = rad(i * 30)
            def put(x, z, m=m, top=top, r=(r0 + r1) / 2):
                x, z = x * 1.0, z + r
                px, py = x * cos(m) + z * sin(m), -x * sin(m) + z * cos(m)
                return px, py, top(px, py) + .035
            numeral(NUMERALS[i], 1.55 if len(NUMERALS[i]) < 4 else 1.3, put, LIGHT)


def sweep_():
    """A hand of light round the body, lying: thick in front, torn behind. It runs clockwise seen from above, in front at the angle 0."""
    q = np.random.default_rng(77)
    def arm(begin, turn, r0, r1, z0, w, m, rough, n, rim=None, thin=.9):
        path, side = [], []
        for t in np.linspace(0, 1, n):
            a, r = rad(begin - turn * t), r0 + (r1 - r0) * t
            path.append((r * sin(a), r * cos(a), z0 + .35 * sin(pi * t) * (1 if z0 >= 0 else -1))), side.append((sin(a) * .82, cos(a) * .82, .57))
        ribbon(path, side, lambda t: w * max(.03, (1 - t) ** thin) * min(1, .55 + t * 6), m, q, rough, rim)
    arm(0, 165, 6.0, 5.5, 0, 1.15, LIGHT, .05, 26, "gswapL:torn", .7)
    arm(-14, 150, 6.5, 6.35, .16, .34, "gswapL:torn", .16, 20)
    arm(-30, 160, 5.45, 4.7, -.12, .26, "gswapL:torn", .18, 20)
    arm(-60, 130, 6.7, 7.0, .3, .14, LIGHT, .2, 14)


def wall():
    """The torn front of the wall of light: a ring ten wide to each side, made as large as it has to be in the game."""
    q, n = np.random.default_rng(5), 72
    high = [3.2 + 1.5 * abs(sin(i * .7)) * q.uniform(.2, 1) + (2.2 if q.random() < .16 else 0) for i in range(n)]
    lean = [q.uniform(-.25, .5) for _ in range(n)]
    A = [2 * pi * i / n for i in range(n)]
    rows = [[(r * cos(a), r * sin(a), z) for a, r, z in zip(A, *c)] for c in (
        ([10.5] * n, [0] * n), ([10.05] * n, [.5] * n), ([10 - .03 * h for h in high], [h * .62 for h in high]), ([9.9 - .1 * h + k for h, k in zip(high, lean)], high))]
    for j, m in enumerate((LIGHT, "gswapL:torn", LIGHT)):
        grid(rows[j:j + 2], m, 80, closed=True), grid(rows[j:j + 2], m, 80, closed=True, inside=True)


def watch():
    """Its middle at the origin, the lid hangs open below, and the hand stands at twelve for good."""
    with at((0, -.10, -4.40), (-24, 0, 0)):                          # the lid, its hollow side to the front
        spin([(0, -.34), (1.1, -.30), (1.9, -.16), (2.26, .04), (2.32, .14), (2.22, .20), (2.12, .12), (1.8, -.04), (1.05, -.18), (0, -.22)], BRASS, n=28, angle=55)
    cyl((0, -.18, -2.42), .15, 1.0, BRASSD, (0, 90, 0), b=.02, n=8)
    front([(.06, .1), (.06, 1.0), (.15, 1.14), (0, 1.5), (-.15, 1.14), (-.06, 1.0), (-.06, .1)], -.36, -.31, "ghole:pad", b=.01, seg=1)
    spin([(0, -.52), (1.2, -.50), (1.9, -.36), (2.24, -.12), (2.34, .10), (2.34, .24), (2.22, .40), (2.02, .46), (1.90, .40), (1.86, .24)], BRASS, n=36, angle=50)
    spin([(0, .25), (1.88, .25)][::-1], "givory:enamel", n=36)
    spin([(.13, .22), (.13, .36), (0, .42)], BRASS, n=10, angle=60)
    for i, word in enumerate(NUMERALS):
        a = rad(i * 30)
        def put(x, z, a=a):
            z += 1.46
            return x * cos(a) + z * sin(a), -.268, -x * sin(a) + z * cos(a)
        numeral(word, .46 if len(word) < 4 else .40, put, "ghole:pad")
    lathe([(.36, 2.22), (.30, 2.40), (.26, 2.56), (.44, 2.62), (.50, 2.72), (.50, 3.02), (.42, 3.16), (.20, 3.24), (0, 3.26)], BRASS, n=16, angle=42)
    for i in range(10):
        with around(i * 36, .50, 2.87):
            box((0, -.01, 0), (.10, .09, .30), BRASSD, .02, seg=1)
    torus((0, 0, 3.42), .62, .10, BRASS, (90, 0, 0), n=22, k=7)
    line = [(.45, -.02, 3.86), (.98, -.10, 3.72), (1.40, -.10, 3.30), (1.68, -.06, 2.78), (1.82, -.04, 2.22), (1.90, -.02, 1.9)]
    for i, (a, b) in enumerate(zip(line[:-1], line[1:])):
        mid = [(u + v) / 2 for u, v in zip(a, b)]
        chainlink(mid, [v - u for u, v in zip(a, b)], (0, 1, 0) if i % 2 else (1, .2, .6), .66, .38, .075, BRASS, 5)


def sandwich():
    """A triangle of it, one large bite out of the right corner. The long side is in front."""
    def outline(grow=0., seed=0, wave=0.):
        q = np.random.default_rng(seed)
        corner = [(-2.75, -1.55), (2.75, -1.55), (0, 2.25)]
        pts = []
        for i, c in enumerate(corner):
            a, b = np.array(corner[i - 1], float), np.array(corner[(i + 1) % 3], float)
            c = np.array(c, float)
            u, v = (a - c) / np.linalg.norm(a - c), (b - c) / np.linalg.norm(b - c)
            p, r = c + u * .55, c + v * .55
            pts += [tuple((1 - t) ** 2 * p + 2 * t * (1 - t) * c + t * t * r) for t in (0, .33, .67, 1)]
            s = c + v * (np.linalg.norm(b - c) - .55)
            pts += [tuple(r + (s - r) * t) for t in (.2, .4, .6, .8)]
        pts = np.array(pts) * (1 + grow)
        if wave:
            pts *= (1 + wave * np.sin(np.arange(len(pts)) * 2.4))[:, None]
        holes = [((2.5, -.95), 1.0), ((1.42, .05), .92), ((2.95, .2), 1.25)]      # of the teeth
        keep, bit, out = [], [], [tuple(p) for p in pts]
        inside = lambda p: any(np.hypot(p[0] - c[0], p[1] - c[1]) < r for c, r in holes)
        n = len(out)
        start = next(i for i in range(n) if inside(out[i]) and not inside(out[(i + 1) % n]))
        run = [out[(start + 1 + i) % n] for i in range(n)]
        kept = [p for p in run if not inside(p)]
        edge = []                                                      # along the circles, from the end of what is kept back to its start
        a, b = np.array(kept[-1]), np.array(kept[0])
        for t in np.linspace(.06, .94, 11):
            p = a + (b - a) * t
            way = np.array([-.86, .5])
            s = 0.
            while inside(p + way * s) or any(np.hypot(*(p + way * k - c)) < r for c, r in holes for k in (s, s + .2, s + .5)):
                s += .05
                if s > 3:
                    break
            edge.append(tuple(p + way * s + q.normal(0, .035, 2)))
        return kept + edge, len(kept)
    def layer(z0, z1, mats, bulge=.08, grow=0., seed=0, wave=0., dip=None):
        """mats: top and bottom, outside, and where it was bitten."""
        pts, n = outline(grow, seed, wave)
        mid = np.mean(pts, 0)
        k = lambda s: [tuple(mid + (np.array(p) - mid) * s) for p in pts]
        low = (lambda x, y: 0) if not dip else dip
        rows = [[(x, y, z + low(x, y)) for x, y in k(s)] for s, z in ((1 - bulge, z0), (1, z0 + (z1 - z0) * .28), (1, z0 + (z1 - z0) * .72), (1 - bulge, z1))]
        grid(rows, lambda i, j: mats[1] if j < n - 1 else mats[2], 50, closed=True)
        face(rows[-1], mats[0]), face(rows[0][::-1], mats[0])
    layer(-1.05, -.35, (CRUMB, CRUST, CRUMB), .045)
    layer(-.36, -.22, (LEAF, LEAF, LEAF), .02, .05, 3, .05, lambda x, y: .11 * sin(x * 3.1 + y * 2.3))
    for x, y, r in ((-1.35, -1.0, .62), (-.1, -1.05, .64), (.75, -1.0, .58), (-.75, .1, .6), (.15, .9, .6), (.35, -.1, .55)):
        lathe([(0, -.23), (r * .92, -.23), (r, -.17), (r, -.03), (r * .92, .03), (0, .03)], TOMATO, (x, y, 0), n=14, angle=50)
    layer(.02, .12, (CHEESE, CHEESE, CHEESE), .02, .045, 5, 0., lambda x, y: -.42 * max(0, -1.25 - y) * (1.2 + sin(x * 2.2)) )
    layer(.12, .27, (LEAF, LEAF, LEAF), .02, .085, 8, .05, lambda x, y: .13 * sin(x * 2.9 + y * 3.1 + 1))
    layer(.30, 1.02, (CRUMB, CRUST, CRUMB), .045)


# The ball of stopped time. Everything of it is ten wide to each side and made as large as it has to be in the game.
B = 10.


def on_ball(a, e, r=B):
    """a degrees from the front to the right, e degrees up."""
    return r * sin(rad(a)) * cos(rad(e)), -r * cos(rad(a)) * cos(rad(e)), r * sin(rad(e))


def hoop():
    """A clock ring that runs round the ball: a band with raised rims, minutes and numerals outside and inside."""
    w = .52
    lathe([(9.90, -w), (10.02, -w - .07), (10.14, -w), (10.14, -w + .13), (10.05, -w + .18), (10.05, w - .18), (10.14, w - .13), (10.14, w), (10.02, w + .07), (9.90, w), (9.90, w - .13), (9.97, w - .18), (9.97, -w + .18), (9.90, -w + .13), (9.90, -w)], BRASS, n=108, angle=36)
    for i in range(60):
        a, big = rad(i * 6), i % 5 == 0
        if not big:
            for r, s in ((10.065, 1), (9.955, -1)):
                f = lambda x, z: (r * sin(a) + x * cos(a) * s, -r * cos(a) + x * sin(a) * s, z)
                face([f(-.035, -.30), f(.035, -.30), f(.035, .30), f(-.035, .30)], BRASSD)
    for i, word in enumerate(NUMERALS):
        for r, s in ((10.07, 1), (9.95, -1)):
            m = rad(i * 30)
            def put(x, z, m=m, r=r, s=s):
                t = m + s * x / r
                return r * sin(t), -r * cos(t), z
            numeral(word, .62, put, "ghole:pad")
        with around(i * 30 + 15, 10.06, 0):
            box((0, 0, 0), (.34, .30, 1.34), BRASS, .07, seg=1)


def vault():
    """The corners of the glass panes over the ball. Each pane is a list of (a, e)."""
    q = np.random.default_rng(41)
    rows = [(26, 13), (43, 13), (59, 13), (75, 13)]
    P = [[(360 / n * (i + .5 * (k % 2)) + q.uniform(-6, 6), e + q.uniform(-4.5, 4.5)) for i in range(n)] for k, (e, n) in enumerate(rows)]
    out = []
    for k in range(3):
        n = rows[k][1]
        for i in range(n):
            a, b = P[k][i], P[k][(i + 1) % n]
            c, d = (P[k + 1][(i + 1) % n], P[k + 1][i]) if k % 2 else (P[k + 1][i], P[k + 1][i - 1])
            if k % 2:
                out += [[a, b, c], [a, c, d]] if q.random() < .5 else [[a, b, c, d]]
            else:
                out += [[a, b, c], [a, c, d]] if q.random() < .5 else [[a, b, c, d]]
    gone = q.random(len(out))
    return [p for p, g in zip(out, gone) if g > .2], P[3]


def near(pts):
    """Angles that do not jump at the full turn."""
    a0 = pts[0][0]
    return [((a - a0 + 180) % 360 - 180 + a0, e) for a, e in pts]


def panes(which):
    for i, pane in enumerate(vault()[0]):
        if i % 3 != which:
            continue
        pts = np.array([on_ball(a, e) for a, e in near(pane)])
        mid = pts.mean(0)
        way = mid / np.linalg.norm(mid)
        flat = [p - way * np.dot(p - mid, way) * .55 for p in pts]                         # facets, not a smooth ball
        inn = [mid + (p - mid) * .93 for p in flat]
        up, low = [tuple(p + way * .05) for p in inn], [tuple(p - way * .05) for p in inn]
        face(up, "gnight:panes"), face(low[::-1], "gnight:panes")
        grid([low, up], "gnight:panes", 20, closed=True)


def leads():
    """Golden lines between the panes, and the drawing of a clockwork on them."""
    seen = set()
    panes_, crown = vault()
    def line(a, b, r, m):
        p = [on_ball(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, B + .02) for t in (0, .5, 1)]
        sweep(p, r, m, 5, angle=70)
    for pane in panes_:
        pts = near(pane)
        for a, b in zip(pts, pts[1:] + pts[:1]):
            key = tuple(sorted(((round(a[0] % 360, 1), round(a[1], 1)), (round(b[0] % 360, 1), round(b[1], 1)))))
            if key not in seen:
                seen.add(key), line(a, b, .075, BRASS)
    for a, e in crown:
        with at(on_ball(a, e, B + .02)):
            ball((0, 0, 0), (.19, .19, .19), BRASS, n=8)
    def wheel_(a, e, r, teeth):                                      # drawn on the ball round one point
        c = np.array(on_ball(a, e, 1))
        u = np.cross(c, (0, 0, 1)); u /= max(1e-6, np.linalg.norm(u))
        v = np.cross(c, u)
        def at_(t, q, lift=.05):
            p = c * cos(q / B) + (u * cos(t) + v * sin(t)) * sin(q / B)
            return p * (B + lift)
        def arc(q, w, n=36):
            for side in (1, -1):
                rows = [[tuple(at_(2 * pi * i / n, k, .05 * side)) for i in range(n)] for k in (q - w, q + w)]
                grid(rows if side > 0 else rows[::-1], LIGHT, 60, closed=True)
        arc(r, .05), arc(r * .62, .035, 28)
        for i in range(teeth):
            t, d = 2 * pi * i / teeth, .045
            for side in (1, -1):
                q = [tuple(at_(t - d / r, r, .05 * side)), tuple(at_(t + d / r, r, .05 * side)), tuple(at_(t + d / r, r * 1.16, .05 * side)), tuple(at_(t - d / r, r * 1.16, .05 * side))]
                face(q if side > 0 else q[::-1], LIGHT)
    for a, e, r, n in ((0, 90, 2.0, 12), (20, 48, 1.9, 16), (95, 42, 1.5, 12), (160, 52, 2.2, 18), (232, 40, 1.6, 12), (300, 50, 2.0, 16)):
        wheel_(a, e, r, n)


def crown():
    """Ground that was pushed up where the ball ends: broken teeth of stone that lean outwards."""
    for seed, size, out in ((12, 1., 0.), (30, .62, .55), (31, .5, -.5)):
        teeth(np.random.default_rng(seed), size, B + out)


def teeth(q, size, reach):
    a = 0.
    while a < 356:
        wide = q.uniform(3.5, 8.5) * size
        if q.random() < .78:
            high, lean, deep = size * q.uniform(.22, .8) * (1.5 if q.random() < .2 else 1), q.uniform(.15, .5), q.uniform(.22, .5) * size
            def p(t, r, z, a=a, wide=wide):
                k = rad(a + wide * t)
                return r * sin(k), r * cos(k), z
            r0 = reach + q.uniform(-.1, .2)
            foot = [p(0, r0 - deep, -.2), p(1, r0 - deep, -.2), p(1, r0 + deep, -.2), p(0, r0 + deep, -.2)]
            t = [q.uniform(.1, .35), q.uniform(.6, .9)]
            top = [p(t[0], r0 - deep * .3 + lean, high * q.uniform(.6, 1)), p(t[1], r0 - deep * .3 + lean, high), p(t[1], r0 + deep * .5 + lean, high * .8), p(t[0], r0 + deep * .5 + lean, high * .55)]
            grid([foot[::-1], top[::-1]], SLATED, 20, closed=True), face(top[::-1], SLATE)
        a += wide * q.uniform(.9, 1.5)


def clods(seed, count):
    """Stones that hang in the air, in the size they have in the game."""
    q = np.random.default_rng(seed)
    for _ in range(count):
        a, r, z, s = q.uniform(0, 360), q.uniform(5, 27), q.uniform(.8, 13) ** 1.0, q.uniform(.3, .75) * (2.3 if q.random() < .2 else 1)
        mid = np.array([r * sin(rad(a)), -r * cos(rad(a)), z])
        n, m = 6, 4
        turn_ = q.uniform(0, 6.28)
        rows = []
        for j in range(m):
            e = -1.15 + 2.3 * j / (m - 1)
            rows.append([tuple(mid + s * q.uniform(.75, 1.15) * np.array([cos(e) * cos(turn_ + 6.283 * i / n), cos(e) * sin(turn_ + 6.283 * i / n), sin(e) * .8])) for i in range(n)])
        grid(rows, SLATE, 15, closed=True), face(rows[0][::-1], SLATE), face(rows[-1], SLATE)


def bolt():
    """One crack like lightning from the rim of the dial through its middle and down. In front of the dial, in its size."""
    pts = [(3.9, 5.1, .05), (2.7, 3.7, .20), (3.0, 2.9, .17), (1.2, 1.5, .30), (1.5, .8, .25), (-.1, -.2, .34), (.3, -1.1, .25), (-1.1, -2.2, .24), (-.8, -3.0, .16), (-2.3, -4.9, .04)]
    def jag(P, y):
        for (x0, z0, w0), (x1, z1, w1) in zip(P, P[1:]):
            d = np.array([x1 - x0, z1 - z0]); d = np.array([-d[1], d[0]]) / np.hypot(*d)
            q = [(x0 - d[0] * w0, z0 - d[1] * w0), (x1 - d[0] * w1, z1 - d[1] * w1), (x1 + d[0] * w1, z1 + d[1] * w1), (x0 + d[0] * w0, z0 + d[1] * w0)]
            face([(x, y, z) for x, z in q], LIGHT), face([(x, y + .05, z) for x, z in q[::-1]], LIGHT)
    jag(pts, -1.0)
    for P in ([(3.0, 2.9, .12), (4.0, 2.2, .08), (4.6, .9, .02)], [(1.2, 1.5, .14), (.2, 2.6, .10), (-.5, 2.9, .07), (-.9, 4.2, .02)], [(1.5, .8, .12), (2.7, -.3, .09), (2.6, -1.1, .06), (3.9, -2.4, .02)], [(-.1, -.2, .14), (-1.6, .3, .09), (-2.3, -.3, .07), (-3.9, .2, .02)], [(-1.1, -2.2, .11), (-2.4, -1.9, .07), (-3.6, -2.5, .02)], [(.3, -1.1, .1), (1.0, -2.6, .07), (.7, -3.3, .05), (1.2, -4.4, .02)]):
        jag(P, -1.0)


def star():
    """The blow: a torn star, flat, ten wide to each side."""
    q = np.random.default_rng(3)
    n = 30
    P = []
    for i in range(n * 2):
        a = pi * (i + q.uniform(-.25, .25)) / n
        r = (10 * q.uniform(.55, 1) if i % 4 == 0 else 6.4 * q.uniform(.6, 1)) if i % 2 == 0 else q.uniform(2.3, 3.1)
        P.append((r * sin(a), r * cos(a)))
    for i in range(n):
        a, b, c = P[i * 2 - 1], P[i * 2], P[(i * 2 + 1) % (2 * n)]
        for s in (1, -1):
            f = [(0, 0), a, b, c]
            face([(x, -.05 * s, z) for x, z in (f if s < 0 else f[::-1])], LIGHT)


def foot():
    """A print of a shoe, its tip to the front."""
    def flat(line):
        n = len(line)
        k = lambda s, z: [(x * s, y * s, z) for x, y in line]
        grid([k(1, 0), k(.94, .05)], LIGHT, 20, closed=True), face(k(.94, .05), LIGHT)
    def ring_(cx, cy, rx, ry, pinch=0.):
        return [(cx + rx * cos(t) * (1 + pinch * sin(t)), cy + ry * sin(t)) for t in np.linspace(0, 2 * pi, 18, endpoint=False)]
    for cy, rx, ry, pinch in ((-.32, .31, .50, -.2), (.52, .25, .24, 0.)):
        with at((0, cy, 0)):
            flat(ring_(0, 0, rx, ry, pinch))


MODELS = {"GearLunchDial": dial, "GearLunchLong": long, "GearLunchShort": short, "GearLunchWheelA": lambda: wheel(1.42, 20, 5, .30, 1.02), "GearLunchWheelB": lambda: wheel(.80, 13, 4, .26, .50),
          **{"GearLunchGlass" + k: (lambda k=k: shard(k)) for k in "ABCD"}, **{"GearLunchFloor" + "ABC"[i]: (lambda i=i: slabs_(i)) for i in range(3)}, "GearLunchFigures": figures,
          "GearLunchHoop": hoop, **{"GearLunchPane" + "ABC"[i]: (lambda i=i: panes(i)) for i in range(3)}, "GearLunchLeads": leads, "GearLunchCrown": crown, "GearLunchClods": lambda: clods(8, 26), "GearLunchBolt": bolt, "GearLunchStar": star, "GearLunchStep": foot,
          "GearLunchSweep": sweep_, "GearLunchWall": wall, "GearLunchWatch": watch, "GearLunchSandwich": sandwich}
