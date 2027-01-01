"""The pieces of the water slides. The trough is a surface of its own, because the game paints it yellow, coral or mint."""
from poolkit import *  # noqa: F403

# across (x) and up (z) over the foot: the inside from left to right, one rides at the height 1
HALF_IN = [(0, 1.0), (1.3, 1.02), (2.15, 1.2), (2.72, 1.66), (2.98, 2.4), (3.05, 3.5), (3.06, 4.3)]
LIP = [(3.14, 4.5), (3.34, 4.55), (3.5, 4.4), (3.5, 4.12), (3.4, 4.0)]
HALF_OUT = [(3.36, 2.35), (3.06, 1.4), (2.35, .8), (1.35, .6), (0, .56)]


def ring(grow=0.):
    """The closed outline, anticlockwise seen from the front."""
    right = HALF_IN + LIP + HALF_OUT
    left = [(-x, z) for x, z in right[1:-1]]
    return right, left[::-1]


def outline():
    right, left = ring()
    return right + left                                       # inside right, lip, outside, back along the left


def collar_outline():
    """A band around the outside, from lip to lip."""
    out = [(3.66, 4.45), (3.7, 4.0), (3.56, 2.3), (3.22, 1.27), (2.43, .62), (1.38, .4), (0, .36)]
    inn = [(3.3, 4.5), (3.3, 4.0), (3.3, 2.4), (3.0, 1.45), (2.3, .85), (1.3, .68), (0, .66)]
    f = lambda half: half + [(-x, z) for x, z in half[-2::-1]]
    return f(out), f(inn)


def extrude(places, closed_ring, m, angle=50, cap=True):
    """Pulls an outline through places, each a function from (x, z) to a point."""
    rows = [[Vector(f(x, z)) for x, z in closed_ring] for f in places]
    quads = []
    n = len(closed_ring)
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            e, t = a[j] - a[i], b[i] - a[i]
            quads.append(((a[i], a[j], b[j], b[i]), e.cross(t)))
    skin(quads, m, angle)
    if cap:
        half = len(HALF_IN) + len(LIP) + len(HALF_OUT)
        for row, way in ((rows[0], rows[0][0] - rows[1][0]), (rows[-1], rows[-1][0] - rows[-2][0])):
            fill = []
            right = list(range(half))
            L = [0] + [n - k for k in range(1, half - 1)] + [half - 1]
            for side_ in (right, L):                          # inner and outer line joined like a ladder
                inner = side_[:len(HALF_IN) + 2]
                outer = side_[len(HALF_IN) + 2:][::-1]
                a, b = 0, 0
                while a < len(inner) - 1 or b < len(outer) - 1:
                    if b == len(outer) - 1 or (a < len(inner) - 1 and a / (len(inner) - 1) <= b / (len(outer) - 1)):
                        fill.append(((row[inner[a]], row[inner[a + 1]], row[outer[b]]), way))
                        a += 1
                    else:
                        fill.append(((row[inner[a]], row[outer[b]], row[outer[b + 1]]), way))
                        b += 1
            skin(fill, m, 10)


def collar(a, b, m=SL):
    """A band between two places, with bolts of brass."""
    out, inn = collar_outline()
    O = [[Vector(f(x, z)) for x, z in out] for f in (a, b)]
    I = [[Vector(f(x, z)) for x, z in inn] for f in (a, b)]
    way = O[1][0] - O[0][0]
    q = []
    for i in range(len(out) - 1):
        d = (O[0][i] + O[0][i + 1]) / 2 - (I[0][i] + I[0][i + 1]) / 2
        q += [((O[0][i], O[0][i + 1], O[1][i + 1], O[1][i]), d), ((I[0][i], I[0][i + 1], I[1][i + 1], I[1][i]), -d), ((O[0][i], O[0][i + 1], I[0][i + 1], I[0][i]), -way), ((O[1][i], O[1][i + 1], I[1][i + 1], I[1][i]), way)]
    for i in (0, len(out) - 1):
        q.append(((O[0][i], O[1][i], I[1][i], I[0][i]), O[0][i] - O[0][1 if i == 0 else -2]))
    skin(q, m, 30)


def bolts_(f, x0=3.74):
    for s in SIDES:
        for x, z in ((3.72, 4.1), (3.66, 2.9), (3.42, 1.8)):
            p, q = Vector(f(s * x, z)), Vector(f(s * (x - .5), z))
            n = (p - q).normalized()
            t = n.orthogonal().normalized()
            u = n.cross(t)
            ring_ = [p + (t * cos(k * 2 * pi / 6) + u * sin(k * 2 * pi / 6)) * .16 for k in range(6)]
            skin([((ring_[k], ring_[(k + 1) % 6], p + n * .12), n) for k in range(6)], BR, 60)


def slidestraight():
    at_ = lambda y: (lambda x, z: (x, y, z))
    extrude([at_(-8.15), at_(-4), at_(0), at_(4), at_(8.15)], outline(), SL)
    for a, b in ((-8.3, -7.75), (-.3, .3), (7.75, 8.3)):
        collar(at_(a), at_(b))
        bolts_(at_((a + b) / 2))
    for s in SIDES:                                           # the frame below
        span(s * 1.9 - .17, s * 1.9 + .17, -7.7, 7.7, .1, .66, MI, .05)
    for y in (-6, -2.2, 2.2, 6):
        span(-2.9, 2.9, y - .16, y + .16, .0, .36, MID, .04)
        for s in SIDES:
            bar((s * 2.85, y, .2), (s * 3.5, y, 2.3), .2, MID)
    for s in SIDES:                                           # seams of the fibreglass
        for y in (-4.1, 4.1):
            box((s * 3.38, y, 3.1), (.1, .12, 1.6), BRD, 0)


def slidecurve():
    """A quarter to the left, 12.5 studs around (8, -8), 3 studs down. Goes in at the right side, comes out at the front."""
    def at_(a):
        def f(x, z):
            r = rad(a + (1.85 * max(0, z - 1) if a > 88 else 0))      # the end leans forward, because what follows is steeper
            return 8 - (12.5 + x) * sin(r), -8 + (12.5 + x) * cos(r), z + 3 * (1 - a / 90)
        return f
    n = 13
    extrude([at_(-.7 + 91.4 * i / n) for i in range(n + 1)], outline(), SL)
    for a, b in ((-1.3, 1.2), (43.8, 46.2), (88.8, 91.3)):
        collar(at_(a), at_(b))
        bolts_(at_((a + b) / 2))
    for s in SIDES:
        q = [at_(4 + 82 * i / 8)(s * 1.9, .42) for i in range(9)]
        sweep(q, .26, MI, 4, angle=20)
    for a in (14, 31, 59, 76):
        f = at_(a)
        bar(f(-2.9, .22), f(2.9, .22), .3, MID)
        for s in SIDES:
            bar(f(s * 2.85, .2), f(s * 3.5, 2.3), .2, MID)


def slidepost():
    """Stands under a slide. The game pulls it to the height it needs."""
    lathe([(.62, .3), (.55, .5), (.55, 11.2), (.72, 11.3), (.72, 11.7), (.5, 11.75)], [GSD, GS, GSD, GSD, GSD], n=10, angle=35)
    box((0, 0, .17), (2.0, 2.0, .34), RU, .07, seg=1)
    for sx in SIDES:
        for sy in SIDES:
            lathe([(.16, .34), (.16, .5), (0, .56)], BRD, (sx * .76, sy * .76, 0), n=6, angle=40)
    for a in range(4):
        with turned(a * 90 + 45):
            yz([(-1.1, .33), (-.5, .33), (-.5, 1.3)], -.06, .12, GSD, 0)
    span(-.95, .95, -.5, .5, 11.7, 12.0, GSD, .05)
    lathe([(.63, 5.8), (.66, 5.9), (.66, 6.3), (.63, 6.4)], GSD, n=10, angle=35)


MODELS = {"SlideCurve": slidecurve, "SlideStraight": slidestraight, "SlidePost": slidepost}
