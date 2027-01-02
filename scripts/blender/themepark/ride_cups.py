"""The teacups: the edge with the giant pot in the middle, the plate that turns, one cup. Whoever sits in a cup looks at its steering wheel and out of the gap."""
from parkkit import *  # noqa: F403


def ride():
    n = 48
    ang = lambda j: 2 * pi * j / n
    ring_ = lambda r, z: [(r * cos(ang(j)), r * sin(ang(j)), z) for j in range(n)]
    # the edge is low enough to walk over
    grid([ring_(17.75, 0), ring_(17.7, .2)], R_, 40, True)
    grid([ring_(17.7, .2), ring_(17.1, .78)], CB, 30, True)
    grid([ring_(17.1, .78), ring_(16.95, .86), ring_(16.7, .86), ring_(16.62, .78), ring_(16.62, .0)], lambda i, j: (GOLD, GOLD, GOLD, RBD)[i], 30, True)
    for j in range(0, n, 2):                                  # red triangles on the slope
        a, b = ang(j), ang(j + 2)
        lo, hi = 17.66, 17.14
        P = lambda r, t, z: Vector((r * cos(t), r * sin(t), z))
        mid = (a + b) / 2
        skin([((P(lo, a, .27), P(lo, mid, .27), P(hi, mid, .775)), P(1, mid, 1)), ((P(lo, mid, .27), P(lo, b, .27), P(hi, mid, .775)), P(1, mid, 1))], RB, 20)
        p = P(17.66, a, .24)
        lampq(tuple(P(16.83, mid, .84)), .3, (0, 0, 1), 6)
    # the drum the pot stands on
    m = 32
    R = lambda r, z: [(r * cos(2 * pi * j / m), r * sin(2 * pi * j / m), z) for j in range(m)]
    grid([R(4.75, 0), R(4.75, .35)], RB, 40, True)
    grid([R(4.6, .35), R(4.45, 1.95)], CB, 40, True)
    grid([R(4.75, .35), R(4.6, .36)], GOLD, 30, True)
    grid([R(4.45, 1.95), R(4.85, 2.0), R(4.9, 2.4), R(4.7, 2.5), R(4.3, 2.5)], lambda i, j: (GOLDD, R_, GOLD, GOLD)[i], 30, True)
    for j in range(0, m, 4):
        P = lambda u, z: Vector(((4.6 - .15 * (z - .35) / 1.6 + .03) * cos(2 * pi * u / m), (4.6 - .15 * (z - .35) / 1.6 + .03) * sin(2 * pi * u / m), z))
        w = P(j + 2, 1)
        skin([((P(j, .4), P(j + 1, .4), P(j + 1, 1.15)), w), ((P(j + 1, .4), P(j + 2, .4), P(j + 2, 1.9), P(j + 1, 1.15)), w), ((P(j + 2, .4), P(j + 3, .4), P(j + 3, 1.15), P(j + 2, 1.9)), w), ((P(j + 3, .4), P(j + 4, .4), P(j + 3, 1.15)), w)], RB, 30)
    for j in range(20):
        a = 2 * pi * (j + .5) / 20
        lampq((4.84 * cos(a), 4.84 * sin(a), 2.2), .3, (cos(a), sin(a), 0), 6)
    for i in range(7):                                        # boards on top
        x0, x1 = -4.3 + 8.6 * i / 7, -4.3 + 8.6 * (i + 1) / 7
        h = lambda x: math.sqrt(max(.01, 4.32 ** 2 - x * x))
        xm = (x0 + x1) / 2
        pts = [(x0, -h(x0), 2.48), (xm, -h(xm), 2.48), (x1, -h(x1), 2.48), (x1, h(x1), 2.48), (xm, h(xm), 2.48), (x0, h(x0), 2.48)]
        skin([(pts, Z)], DECK[i % 3], 10)
    # the pot
    N = 32
    lathe([(2.1, 2.45), (2.15, 2.7), (1.9, 2.85), (1.6, 2.95)], GR_, n=N, angle=40)
    body = [(1.6, 2.95), (2.2, 3.2), (2.72, 3.75), (2.98, 4.45), (3.0, 5.0), (2.82, 5.65), (2.4, 6.3), (1.95, 6.7)]
    lathe(body, GC, n=N, angle=60)
    lathe([(1.95, 6.66), (2.06, 6.74), (2.06, 6.92), (1.85, 7.0)], GOLD, n=N, angle=40)
    lathe([(1.85, 6.95), (1.78, 7.22), (1.35, 7.62), (.75, 7.86), (.32, 7.94)], GR_, n=24, angle=60)
    lathe([(.3, 7.9), (.26, 8.05), (.5, 8.25), (.6, 8.52), (.46, 8.82), (0, 8.97)], GOLD, n=14, angle=70)
    for i in range(10):                                       # dots in rows that lie between each other
        a = 36 * i
        for z, r, off in ((4.15, .44, 0), (5.1, .5, 18), (6.02, .36, 0)):
            b = (a + off) % 360
            if min(abs(b - 180), 360 - abs(b - 180)) < 17 and z < 5.5 or min(b, 360 - b) < 10:
                continue
            polka(body, N, b, z, r, GR_, .04, 10)
    path = curve([(-2.5, 0, 4.0), (-3.5, 0, 4.25), (-4.25, 0, 5.1), (-4.65, 0, 6.3), (-5.35, 0, 7.05)], 3)
    k = len(path)
    sweep(path, [.95 - .55 * (i / (k - 1)) ** .8 for i in range(k)], GC, 12, angle=70)
    with on(path[-2], path[-1], (0, -1, 0)) as L:
        lathe([(.4, L - .05), (.53, L), (.53, L + .14), (.34, L + .16)], GOLD, n=12, angle=40)
        lathe([(.36, L + .15), (0, L - .1)], DK, n=12)
    sweep(curve([(2.3, 0, 6.15), (3.3, 0, 6.75), (4.45, 0, 6.4), (4.75, 0, 5.3), (4.1, 0, 4.2), (2.75, 0, 3.85)], 3), .38, GC, 10, angle=80)
    ico((3.95, 0, 6.78), .3, GOLD, 1)


def plate_():
    """Boards painted with a swirl. It lies in the edge and around the drum."""
    n, rs = 48, (4.55, 6.3, 8.2, 10.2, 12.2, 14.2, 16.1)
    def P(r, j, z):
        a = 2 * pi * j / n + (r - 4.5) * .085
        return (r * cos(a), r * sin(a), z)
    look = lambda i, j: ((RB, RBL, RB, RBD), (CB, CBL, CB, CBD))[j // 4 % 2][j % 4]            # one board beside the other
    grid([[P(r, j, .3) for j in range(n)] for r in rs][::-1], look, 10, True)
    grid([[P(16.5, j, 0) for j in range(n)], [P(16.5, j, .3) for j in range(n)], [P(16.1, j, .3) for j in range(n)]], lambda i, j: (IOL, GOLDD)[i], 30, True)


def cup(key="pcr", dots="prd"):
    M, D = f"{key}:pglaze", f"{dots}:pglaze"
    with at((0, 0, 0), (0, 0, 180)):
        n = 24
        lathe([(1.9, 0), (2.95, .3), (3.0, .42), (2.86, .46), (1.9, .28), (1.1, .28)], [D, GOLD, D, M, M], n=n, angle=40)
        body = [(1.25, .26), (1.3, .5), (1.75, .78), (2.18, 1.45), (2.38, 2.3), (2.5, 3.15), (2.6, 4.0)]
        way = lambda j: 360 * j / n - 90 - 7.5
        R = [[(r * cos(rad(way(j))), r * sin(rad(way(j))), z) for j in range(n)] for r, z in body]
        cut_ = lambda i, j: i >= 4 and j in (22, 23, 0, 1, 2)
        grid(R, lambda i, j: GOLD if i == 0 else M, 50, True, cut_)
        grid([[(x * .93, y * .93, z) for x, y, z in r] for r in R[2::2]], lambda i, j: HIDL if i else HID, 50, True, lambda i, j: cut_(i * 2 + 2, j), inside=True)
        Q = lambda i, j: Vector(R[i][j % n])
        edge = [Q(6, j) * 1 for j in range(3, 23)] + [Q(5, 22), Q(4, 22), Q(4, 23), Q(4, 0), Q(4, 1), Q(4, 2), Q(4, 3), Q(5, 3)]
        sweep([Vector((p.x * .965, p.y * .965, p.z)) for p in edge], .12, GOLD, 3, closed=True, angle=80)
        for a, z in ((-45, 3.0), (-15, 1.87), (15, 3.05), (45, 1.87), (75, 3.05), (105, 1.87), (135, 3.05), (165, 1.87), (195, 3.05), (225, 1.87), (-52, 1.87), (-90, 1.87)):
            polka(body, n, a % 360, z, .36, D, .035, 7)
        lathe([(1.86, 1.0), (0, 1.0)], DECK[1], n=14)
        arc = [(2.02 * cos(rad(a)), 2.02 * sin(rad(a))) for a in range(-12, 193, 17)]      # the bench runs round the back
        plate(arc, .2, HIDL, (0, 0, 1.28))
        plane([(-1.9, -.4, 1.0), (1.9, -.4, 1.0), (1.97, -.4, 1.3), (-1.97, -.4, 1.3)], HIDD, FRONT)
        for a in range(15, 180, 30):                           # seams in the leather behind it
            c, d = cos(rad(a)), sin(rad(a))
            sweep([(c * 1.99, d * 1.99, 1.5), (c * 2.17, d * 2.17, 2.9), (c * 2.35, d * 2.35, 3.95)], .07, HIDD, 3, caps=False)
        # the handle and the wheel in the middle
        sweep(curve([(2.47, 0, 3.35), (3.05, 0, 3.55), (3.45, 0, 2.95), (3.2, 0, 2.1), (2.2, 0, 1.55)], 2), .22, D if key == "pcr" else M, 6, angle=80)
        sweep([(0, -1.15, 1.0), (0, -1.15, 2.95)], .11, GOLDD, 5, caps=False)
        with at((0, -1.15, 2.96)):
            torus((0, 0, 0), .62, .1, GOLD, n=10, k=4)
            lathe([(.2, -.06), (.2, .06), (0, .12)], GOLDL, n=8, angle=40)
            for i in range(3):
                a = 2 * pi / 3 * i + pi / 2
                sweep([(0, 0, 0), (cos(a) * .6, sin(a) * .6, 0)], .05, GOLDD, 4, caps=False)


MODELS = {"TeacupRide": ride, "CupPlate": plate_, "TeaCup": cup, "TeaCup2": lambda: cup("prd", "pcr"), "TeaCup3": lambda: cup("pte", "pye")}
