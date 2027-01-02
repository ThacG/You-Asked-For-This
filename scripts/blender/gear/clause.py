"""The immortality clause: a wax seal with a paragraph sign, feathers made of small print that burn at their tips, an eighth of a contract that
winds upwards, the pen that signs it, and the roll that is carried on the back. Front -Y, Z up. A feather stands on the origin and is 4 long."""
import numpy as np
from gearkit import *  # noqa: F403

PRINT, SHORT, BAND, ROLL, EMBER, WAX, GOLD, RIB, PENB, NIB, UNDER = (f"{n}:clause" for n in ("gclP", "gclC", "gclB", "gclQ", "gclE", "gclS", "gclG", "gclR", "gclK", "gclN", "gclU"))
TURNS, RISE, WIDE = 45., .62, 1.15                                                  # one piece of the contract: how far round, how much higher at its end, how wide


def half(v):
    """How wide half a feather is at this share of its length."""
    return float(np.interp(v, (0, .08, .25, .5, .75, .92, 1), (.13, .20, .42, .55, .56, .44, .25)))


def tip(seed):
    """Where the fire has got to: how far the paper still goes, from -1 to 1 across."""
    q = np.random.default_rng(seed)
    bites = [(a + q.uniform(-.1, .1), q.uniform(.10, .20), q.uniform(.015, .055)) for a in (-.75, -.35, .1, .5, .85)]
    lean = .07 if seed % 2 else -.07
    return lambda u: 1 - .13 * u * u - lean * u - sum(d * math.exp(-((u - a) / w) ** 2) for a, w, d in bites)


def shape(long, seed, wide=1., back=.30):
    """One strip of paper, a little hollow, bent backwards."""
    top = tip(seed)

    def surf(u, v):
        x = 2 * u - 1
        z = long * (v ** .94) * (top(x) if v > .999 else 1 - (1 - top(x)) * v ** 3)
        w = half(min(1, z / long)) * wide * long / 4
        return x * w, -.05 * long / 4 + back * (z / long) ** 2 * long / 4 + .10 * x * x * (z / long) + .02 * sin(z * 5 + seed), z
    return surf


def feather(long, seed, m, wide=1., nu=12, nv=8, back=.30):
    """The rim that burns is a piece of its own where it has to glow."""
    surf = shape(long, seed, wide, back)
    sheet(surf, nu, nv, m, m, 70, .045)
    return surf


def rim(surf, m, low, wide, seed, thick=.035):
    """A line of embers round the upper end of a feather, uneven like a fire in paper."""
    q = np.random.default_rng(seed + 50)
    path = [(0., v) for v in np.linspace(low, 1, 12)] + [(u, 1.) for u in np.linspace(0, 1, 13)[1:-1]] + [(1., v) for v in np.linspace(1, low, 12)]
    mid = Vector(surf(.5, .62))
    far, near = [], []
    for i, (u, v) in enumerate(path):
        p = Vector(surf(u, v))
        t = i / (len(path) - 1)
        w = wide * (.45 + .9 * q.random()) * min(1, 6 * t, 6 * (1 - t)) + .012
        side = (p - mid).normalized()
        far.append(p + side * w * .55)
        near.append(p - side * w)
    for y, turn in ((-thick - .035, False), (thick + .06, True)):
        rows = [[(p.x, p.y + y, p.z) for p in far], [(p.x, p.y + y * 1.15, p.z) for p in near]]
        grid(rows[::-1] if turn else rows, m, 60)


def long_one():
    feather(4., 3, PRINT)


def cover():
    """Seven short ones over the roots of the long ones."""
    for i in range(7):
        a = -51 + 17 * i
        with at((0, -.05 - .055 * (i % 2) - .01 * i, 0), (0, a, 0)):
            s = feather(2.75 + .25 * (i % 3), 11 + i, SHORT, 1.15, 8, 5, .16)
            rim(s, EMBER, .70, .07, i)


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
    """An eighth of the way round, one wide as the radius is three. Every next one is turned by 45 degrees and RISE higher."""
    def surf(u, v):
        a = rad(TURNS * u)
        y = v - .5
        r = 3. + .16 * (2 * y) ** 2 + .04 * sin(u * 2 * pi)
        return r * sin(a), -r * cos(a), RISE * u + y * WIDE
    sheet(surf, 9, 4, BAND, BAND, 60, .05)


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


MODELS = {'GearClauseFeather': long_one, 'GearClauseRim': lambda: rim(shape(4., 3), EMBER, .58, .10, 3), 'GearClauseCover': cover, 'GearClauseSeal': seal, 'GearClauseRibbon': ribbon,
          'GearClauseBand': band, 'GearClauseRoll': roll, 'GearClausePen': pen, 'GearClauseWorn': worn}
