"""The immortality clause: three pairs of wings of long white feathers with gold along the arm, a golden seal with a paragraph sign, a line of
a contract that is written in light, the ring of a clockwork, the pen that signs, and the roll that is carried on the back. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

LONG, MIDDLE, SMALL, ROLL, WAX, GOLD, RIB, PENB, NIB, UNDER = (f"{n}:clause" for n in ("gclP", "gclC", "gclB", "gclQ", "gclS", "gclG", "gclR", "gclK", "gclN", "gclU"))
TURNS, RISE = 45., .62                                                              # one piece of the contract: how far round, and how much higher at its end


# The wings. One wing stands on the origin with its root and reaches 11 to the right. Its arm runs along ARM, and the hand, everything past
# the wrist, is a model of its own that turns round the wrist, so that a wing can fold.
ARM = [(0, 0), (1.0, .28), (2.2, 1.15), (3.3, 2.35), (4.4, 3.2), (5.5, 3.75)]
WRIST = .56                                                                         # of the way along the arm


def arm(t):
    """A place on the arm, 0 at the shoulder and 1 at the last feather, with its direction."""
    pts = arm.pts = getattr(arm, 'pts', None) or [(p[0], p[2]) for p in curve([(x, 0, z) for x, z in ARM], 10)]
    q = min(max(t, 0), 1) * (len(pts) - 1)
    i = min(int(q), len(pts) - 2)
    (x0, z0), (x1, z1) = pts[i], pts[i + 1]
    return x0 + (x1 - x0) * (q - i), z0 + (z1 - z0) * (q - i), atan2(z1 - z0, x1 - x0)


def put(rows, m, flip, back, off):
    """A skin in the place of this model: mirrored for the left wing, turned over for the back."""
    rows = [[((-1 if flip else 1) * (x - off[0]), y, z - off[1]) for x, y, z in r] for r in rows]
    grid([r[::-1] for r in rows] if flip != back else rows, m, 80)


SLIM = ((0, .12, .32, .55, .76, .90, 1), (.30, .62, .92, 1, .84, .48, .02))


def plume(t, ang, long, wide, bend, y, m, flip, off, nv=8, back=False, both=False, lift=0.):
    """One feather: a ridge in the middle, one edge before its neighbour, and a point at the end."""
    x0, z0, _ = arm(t)
    s = -1 if not back else 1
    rows, x, z = [], x0, z0
    for j in range(nv + 1):
        v = (j / nv) ** .9
        a = rad(ang + bend * v)
        if j:
            step_ = long * (v - ((j - 1) / nv) ** .9)
            x, z = x + cos(a) * step_, z + sin(a) * step_
        w = wide / 2 * float(np.interp(v, *SLIM))
        mid = y + s * (.10 * wide + lift * v) - .0075 * x * x
        rows.append([(x - sin(a) * w * k, mid + s * (.16 * k * w - .16 * abs(k) * w), z + cos(a) * w * k) for k in (1, 0, -1)])
    put(rows, m, flip, back, off)
    if both:
        put([[(x, y_ + .018, z) for x, y_, z in r] for r in rows], m, flip, not back, off)


def along(s):
    """Where a feather stands, where it points to, and how long the long ones are, from the body (0) to the tip of the wing (1)."""
    return s ** .92, -74 + 112 * s ** 1.18, float(np.interp(s, (0, .15, .4, .62, .82, .93, 1), (2.3, 2.9, 4.2, 5.5, 6.5, 6.5, 5.5)))


def wing(flip, hand):
    """Five layers on either side of the arm. hand: the part past the wrist."""
    off = arm(WRIST)[:2] if hand else (0, 0)
    here = lambda s: (along(s)[0] >= WRIST) == hand
    q = np.random.default_rng(5)
    for i in range(27):
        s = i / 26
        d = q.uniform(-1, 1, 3)
        if here(s):
            t, a, long = along(s)
            plume(t, a + 1.2 * d[0], long * (1 + .035 * d[1]), .78 if s > .5 else .70, 13, .012 * (i % 2), LONG, flip, off, 9, both=True)
    for row, (n, share, wide, m) in enumerate(((25, .50, .62, MIDDLE), (25, .33, .52, MIDDLE), (27, .20, .42, SMALL), (29, .115, .33, SMALL))):
        for i in range(n):
            s = (i + .5 * (row % 2)) / (n - .5)
            d = q.uniform(-1, 1, 3)
            if not here(s):
                continue
            t, a, long = along(s)
            a += 6 * (row + 1) * (s - .2) + 3 * d[0]
            for back in (False, True):
                y = (1 if back else -1) * (.06 + .055 * row)
                plume(t, a, long * share * (1 + .08 * d[1]), wide, 9, y, m, flip, off, 5, back, lift=-.05 - .02 * row)
    ends = np.linspace(*((WRIST, 1.) if hand else (0., WRIST)), 9)                    # the arm itself, under the smallest feathers
    for back in (False, True):
        rows = []
        for t in ends:
            x, z, a = arm(t)
            r = .30 - .14 * t
            rows.append([(x - sin(a) * r * sin(b), (1 if back else -1) * (.24 - .06 * t) * cos(b) - .0075 * x * x, z + cos(a) * r * sin(b)) for b in np.linspace(pi / 2, -pi / 2, 5)])
        put(rows, SMALL, flip, back, off)


def trim(flip, hand):
    """Gold along the arm: two lines that cross each other, small leaves that curl away from them, and a stud where they cross."""
    off = arm(WRIST)[:2] if hand else (0, 0)
    sx = -1 if flip else 1
    lo, hi = (WRIST, 1.) if hand else (.03, WRIST)
    for back in (-1, 1):
        def at_(t, up, out=0.):
            x, z, a = arm(t)
            return sx * (x - sin(a) * up + cos(a) * out - off[0]), back * (.37 - .11 * t) - .0075 * x * x, z + cos(a) * up + sin(a) * out - off[1]
        ts = np.linspace(lo, hi, 21)
        for k in (0, pi):
            sweep([at_(t, .05 + .13 * sin(t * 9 * pi + k)) for t in ts], [.040 * min(1, 6 * (1.02 - t)) + .010 for t in ts], GOLD, k=5)
        for i in range(10):
            t = (i + .5) / 9
            if lo + .02 < t < hi:                                                     # a leaf that curls, up and down in turn
                e = 1 if i % 2 else -1
                size = .42 - .16 * t
                pts = [at_(t, .05 + e * size * (.25 + .75 * sin(b * .5)) * (1 - .22 * b / 5) if b else .05, size * (1.1 * b / 2.2 if b < 2.2 else 1.1 - .28 * (b - 2.2)) + .0) for b in np.linspace(0, 5, 9)]
                sweep(pts, [.034 - .022 * j / 8 for j in range(9)], GOLD, k=4)
            t = i / 9
            if lo <= t <= hi:
                ico(at_(t, .05), (.085 - .03 * t,) * 3, GOLD, 1)


def seal():
    """Wax that ran out from under the stamp, and a paragraph sign in the middle of it."""
    def edge(a):
        return 1.12 + .065 * cos(10 * a + .5 * sin(2 * a)) + .035 * sin(3 * a + 1) + .025 * sin(7 * a + 2)
    prof = [(.0, .11), (.60, .10), (.68, .12), (.72, .22), (.78, .25), (.84, .22), (.88, .14), (.94, .17), (1.0, .11), (1.0, -.05), (.94, -.11), (.84, -.08), (.78, -.18), (.72, -.16), (.68, -.06), (0, -.05)]
    rows = []
    for r, y in prof:
        row = []
        for a in np.linspace(0, 2 * pi, 61)[:-1]:
            w = 1 + (edge(a) - 1) * max(0, (r - .84) / .16)
            row.append((r * w * sin(a), -y * (1 if r < .9 else 1 + .5 * (edge(a) - 1)), r * w * cos(a)))
        rows.append(row)
    grid(rows, WAX, 42, True)
    for s in (0, 180):                                                                 # from both sides, or it would be blank from in front
        with at((0, 0, 0), (0, 0, s)):
            with at((0, -.15 if s == 0 else -.09, 0), (90, 0, 0)):
                letters("§", (0, .07, 0), 1.22, GOLD, .09, bevel=.012, fine=2, mirror=False)


def ribbon():
    """Hangs from the origin, cut out at its end like the tail of a swallow."""
    def surf(u, v):
        x = 2 * u - 1
        z = -2.5 * v - (.34 * abs(x) * v ** 6)
        return x * (.17 + .15 * v), .10 * sin(v * 7) * v + .04 * x * sin(v * 9), z
    sheet(surf, 4, 14, RIB, RIB, 70, .04)


def band():
    """An eighth of the way round, three wide: a line of a contract that is written in light, between two thin lines. Every next one is turned
    by 45 degrees and RISE higher."""
    def spot(u, y, r=3.):
        a = rad(TURNS * u)
        return r * sin(a), -r * cos(a), RISE * u + y
    for y in (-.36, .36):
        sweep([spot(u, y) for u in np.linspace(0, 1, 9)], .016, GOLD, k=4, caps=False)
    q = np.random.default_rng(8)
    for u0, n in ((.02, 3), (.27, 2), (.47, 3), (.74, 3)):                            # words: waves that lean over, with a long stroke up or down here and there
        pts = [(u0, -.10)]
        for i in range(n):
            tall = .33 if q.random() < .35 else q.uniform(.09, .15)
            low = -.26 if q.random() < .25 else -.11
            x = u0 + .058 * i
            pts += [(x + .020, -.02), (x + .034 + .05 * tall, -.11 + tall), (x + .022 + .05 * tall, -.10 + tall), (x + .016, .0), (x + .026, low), (x + .040, low + .01)]
        pts.append((u0 + .058 * n + .015, -.06))
        line = np.array(curve([(u * 2.36, y, 0) for u, y in pts], 12))                 # in even steps, or the thin tube turns inside out where it is sharp
        far = np.r_[0, np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))]
        even = np.linspace(0, far[-1], max(6, int(far[-1] / .042)))
        sweep([spot(float(np.interp(d, far, line[:, 0])) / 2.36, float(np.interp(d, far, line[:, 1]))) for d in even], .012, GOLD, k=3, angle=15)


def ring():
    """A thin ring of a clockwork, three wide, with sixty lines on it."""
    sweep([(3 * cos(a), 3 * sin(a), 0) for a in np.linspace(0, 2 * pi, 73)[:-1]], .024, GOLD, k=4, closed=True)
    for i in range(60):
        a = 2 * pi * i / 60
        long = .30 if i % 15 == 0 else .17 if i % 5 == 0 else .08
        box(((3 - long / 2) * cos(a), (3 - long / 2) * sin(a), 0), (long, .022, .022), GOLD, 0, (0, 0, math.degrees(a)))


def roll(half_=.62, r=.34, m=ROLL):
    """What is not unrolled yet, along x. It lies on the floor."""
    rows = []
    for x in np.linspace(-half_, half_, 7):
        k = r * (1 + .03 * sin(x * 9))
        rows.append([(x, k * cos(a), r + k * sin(a)) for a in np.linspace(0, 2 * pi, 21)[:-1]])
    grid(rows, m, 60, True)
    for s in (-1, 1):
        with at((s * half_, 0, r), (0, s * 90, 0)):
            lathe([(r, -.01), (r * .86, .05), (r * .72, .0), (r * .58, .05), (r * .42, .0), (r * .28, -.10), (0, -.14)], UNDER, n=20, angle=30)


def pen():
    """A fountain pen that leans on nobody. The nib is the origin, and it stands on it."""
    front([(0, 0), (.16, .36), (.17, .52), (.09, .70), (-.09, .70), (-.17, .52), (-.16, .36)], -.05, .02, NIB, .015, 1)
    box((0, -.052, .24), (.014, .012, .36), PENB, 0)
    ico((0, -.055, .44), (.034, .014, .034), PENB, 1)
    lathe([(0, .56), (.10, .56), (.125, .60), (.15, .76), (.165, .80)], PENB, n=16, angle=40)
    lathe([(.165, .80), (.19, .82), (.19, .90), (.165, .92)], GOLD, n=16, angle=40)
    lathe([(.17, .92), (.20, 1.10), (.205, 1.60), (.19, 1.92)], PENB, n=16, angle=40)
    lathe([(.19, 1.92), (.215, 1.94), (.215, 2.02), (.19, 2.04)], GOLD, n=16, angle=40)
    lathe([(.185, 2.04), (.17, 2.34), (.11, 2.46), (0, 2.50)], PENB, n=16, angle=40)
    box((0, -.24, 1.66), (.05, .03, .62), GOLD, .012)
    ico((0, -.245, 1.36), (.045, .04, .045), GOLD, 1)


def worn():
    """The rolled contract on the back: across it, held by a ribbon and a small seal."""
    with at((0, 0, -.30)):
        roll(1.02, .30)
    lathe_ = [(.33, -.16), (.345, -.15), (.345, .15), (.33, .16)]
    with at((0, 0, 0), (0, 90, 0)):
        lathe(lathe_, RIB, n=22, angle=40)
    with at((0, -.345, 0), (0, 0, 0), (.30, .55, .30)):
        seal()
    for s, t in ((-1, 9), (1, -7)):
        with at((s * .07, -.35, -.2), (0, t, 0), (.55, .5, .36)):
            ribbon()


MODELS = {**{f'GearClause{part}{"Hand" if hand else "Arm"}{"L" if flip else "R"}': (lambda make=make, flip=flip, hand=hand: make(flip, hand)) for part, make in (('Wing', wing), ('Trim', trim)) for hand in (False, True) for flip in (False, True)},
          'GearClauseSeal': seal, 'GearClauseBand': band, 'GearClauseRing': ring, 'GearClausePen': pen, 'GearClauseWorn': worn}
