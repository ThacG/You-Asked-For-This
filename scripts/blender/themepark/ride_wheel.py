"""The big wheel: its stand, the ring with eight arms (pivot in the hub) and one cabin, which hangs 5.6 under its pin.
A cabin turns with the ring and stays level, so everything of the ring stays in front of and behind it: two wheels, 2.95 to 3.75 from the middle, and
ties between them only where no cabin ever is. The legs of the stand begin at 5.5."""
from parkkit import *  # noqa: F403

HUB, FAR, PIN, IN, OUT_ = 29.5, 26.0, 23.0, 2.95, 3.7


def stand():
    for s in SIDES:                                          # s: front and back
        for g in SIDES:
            with at((g * 15, s * 6.5, 0)):
                footing(4.9, 4.2, 1.7, steps=2, bolt=False)
                with at((-g * .3, 0, 1.6)):
                    plate4(3.9, 3.0, .32, STD_, .24)
                xz([(-1.95, 1.7), (1.95, 1.7), (1.5 - g * .9, 4.6), (-1.5 - g * .9, 4.6)], 1.34, .24, TL, .05)
                xz([(-1.95, 1.7), (1.95, 1.7), (1.5 - g * .9, 4.6), (-1.5 - g * .9, 4.6)], -1.1, .24, TL, .05)
                for dx, dz in ((-1.2, 2.4), (1.2, 2.4), (-.9 - g * .6, 4.0), (.9 - g * .6, 4.0)):
                    for w in SIDES:
                        with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
                            stud(dx * (1 if w < 0 else -1), -1.35, dz, .22, STL_, 6)
            a, b = (g * 14.7, s * 6.5, 1.8), (g * 2.1, s * 6.5, 28.6)
            with on(a, b, (0, s, 0)) as L:
                girder(3.3, 2.2, L, T_, TD, TL, .28, 11, 0, w1=2.4)
                for w in SIDES:                              # bulbs on a cream strip, on both faces
                    with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
                        xz([(-.62, 3.2), (.62, 3.2), (.5, L - 2.6), (-.5, L - 2.6)], -1.1, .08, C_, 0)
                        for i in range(14 if w < 0 else 9):
                            n = 14 if w < 0 else 9
                            lampq((0, -1.16, 4.0 + (L - 7.6) * i / (n - 1)), .5, FRONT, 7 if w < 0 else 6)
        # ties between the two legs of this side
        for z, w, h in ((13.0, 9.75, 1.7), (21.6, 5.7, 1.3)):
            for y in (s * 6.5 - .62, s * 6.5 + .62):
                box((0, y, z), (2 * w - .6, .24, h), T_, .05, seg=1)
                for q in SIDES:
                    box((0, y + math.copysign(.14, y - s * 6.5), z + q * (h / 2 - .15)), (2 * w - .6, .2, .3), TL, 0, seg=1)
            n = 5 if w > 8 else 3
            with at((0, s * 6.5, z), (0, 0, 0 if s < 0 else 180)):
                for i in range(n):
                    x = (i - (n - 1) / 2) * 2 * (w - 1) / n
                    with at((x, -.74, 0)):
                        lathe([(.62, 0), (.62, .14), (.48, .2), (.44, .1), (0, .1)], [RL, RL, RL, C_], rot=(90, 0, 0), n=10, angle=35)
                        lampq((0, -.1, 0), .36, FRONT, 6)
        for g in SIDES:                                       # crossed rods between the ties
            for y in (6.5,):
                sweep([(g * 8.6, s * y, 13.8), (-g * 4.7, s * y, 21.2)], .17, IOT, 5, caps=False)
        with at((0, s * 6.5, 18.58), (0, 0, 0 if s < 0 else 180)):
            lathe([(0, -.2), (1.1, -.2), (1.1, .2), (.8, .32), (0, .32)], TL, rot=(90, 0, 0), n=10, angle=35)
            stud(0, -.32, 0, .4, GOLD, 6)
        # the head that carries the axle
        with at((0, s * 6.5, HUB), (0, 0, 0 if s < 0 else 180)):
            o = [(-3.6, -3.4), (3.6, -3.4), (3.0, .6), (1.9, 2.5), (-1.9, 2.5), (-3.0, .6)]
            xz(o, 1.15, .3, T_, .06)
            xz(o, -.85, .3, T_, .06)
            box((0, 0, 2.35), (3.6, 1.8, .4), TL, .08, seg=1)
            for g in SIDES:
                for w in SIDES:
                    for x, z in ((3.0, -2.9), (2.3, -2.9), (2.75, .3), (1.75, 2.0)):
                        with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
                            stud(g * x, -1.16, z, .17, STL_, 5)
            with at((0, 0, 0), (90, 0, 0)):                   # the bearing
                lathe([(2.55, .9), (2.55, 1.5), (2.3, 1.7), (1.5, 1.7)], STD_, n=20, angle=35)
                lathe([(2.3, -1.4), (2.3, -.9)], STD_, n=16, angle=35)
                lathe([(1.5, -1.4), (2.3, -1.4)], STD_, n=16, angle=35, inside=True)
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(1.5, 1.72), (3.0, 1.72)], GOLDD, n=24, inside=True)
            sun(3.0, R_, GOLD, GOLD, 24, 16, .45, -1.72)
            for i in range(12):
                a = 2 * pi * (i + .5) / 12
                lampq((cos(a) * 2.72, -2.33, sin(a) * 2.72), .25, FRONT, 6)
    with at((0, 0, HUB), (90, 0, 0)):                         # the axle
        lathe([(1.25, -6.6), (1.25, 6.6)], R_, n=16)
        for s in SIDES:
            lathe([(1.25, s * 4.6 - .35), (1.7, s * 4.6 - .35), (1.7, s * 4.6 + .35), (1.25, s * 4.6 + .35)], STD_, n=16, angle=30)
    # a ladder on the back of one leg, for whoever has to change the bulbs
    with on((14.7, 6.5, 1.8), (2.1, 6.5, 28.6), (0, 1, 0)) as L:
        with at((0, -1.24, 0)):
            for g in SIDES:
                sweep([(g * .78, -.35, 2.8), (g * .68, -.35, L - 2.2)], .09, YD, 5, caps=True)
            for i in range(22):
                z = 3.3 + (L - 6.2) * i / 21
                sweep([(-.76, -.35, z), (.76, -.35, z)], .07, Y_, 4, caps=False)
            for z in (3.0, L / 2, L - 2.5):
                for g in SIDES:
                    sweep([(g * .72, -.35, z), (g * .72, .2, z)], .08, YD, 4, caps=False)
    # the box where the bulbs get their power from
    with at((-16.55, -6.5, 1.5), (0, 0, -90)):
        pass
    with at((-14.6, -8.75, 0)):
        box((0, 0, 1.9), (2.2, 1.0, 3.0), IO, .1, seg=1)
        box((0, -.52, 1.95), (1.8, .1, 2.5), YB, .03, seg=1)
        plane([(-.18, -.58, 1.35), (.28, -.58, 2.15), (.02, -.58, 2.1), (.2, -.58, 2.75), (-.35, -.58, 1.95), (-.05, -.58, 2.0)], "pdk:pboard", FRONT)
        box((.72, -.62, 1.9), (.14, .18, .5), STL_, .03, seg=1)
        sweep(soft([(.5, 0, 3.3), (.5, 0, 4.4), (1.1, 1.0, 5.0), (1.5, 1.5, 5.6)], .4, 2), .12, RU, 5, caps=False)
    for x, y in ((-17.2, -5.2), (16.9, -7.9), (17.1, 5.6), (-13.1, 8.5)):
        tuft((x, y, 0), 6, 1.3, .2)


def ring():
    for s in SIDES:
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(23.5, IN), (23.5, OUT_), (23.85, OUT_ + .12), (24.0, OUT_ - .04), (25.5, OUT_ - .04), (25.65, OUT_ + .12), (26.0, OUT_), (26.0, IN), (23.5, IN)],
                      [R_, GOLDL, GOLDL, C_, GOLDL, GOLDL, R_, RD], n=40, angle=25)
                lathe([(12.8, 3.15), (12.8, 3.5), (13.3, 3.5), (13.3, 3.15), (12.8, 3.15)], [IOD, IOL, IOD, IOD], n=32, angle=25)
            for i in range(40):
                a = 2 * pi * (i + .5) / 40
                lampq((cos(a) * 24.75, -OUT_ + .04, sin(a) * 24.75), .5, FRONT, 6)
            for k in range(8):
                with at((0, 0, 0), (0, 45 * k + (0 if s < 0 else 0), 0)):   # an arm that points down at k 0
                    with at((0, 0, 0), (0, 180, 0)):
                        m, n_ = (R_, C_) if k % 2 == 0 else (C_, R_)
                        box((0, -(IN + OUT_) / 2, 13.7), (2.3, OUT_ - IN - .1, 21.4), m, .14, seg=1)
                        for a, b in ((4.3, 12.3), (13.8, 21.6)):
                            plane([(-.7, -OUT_ + .03, a), (.7, -OUT_ + .03, a), (.7, -OUT_ + .03, b), (-.7, -OUT_ + .03, b)], n_, FRONT)
                        for z in (5.0, 7.2, 9.4, 11.6, 15.0, 17.6, 20.2):
                            lampq((0, -OUT_ + .04, z), .5, FRONT, 6)
                        with at((0, 0, PIN), (90, 0, 0)):     # the pin that a cabin hangs on
                            lathe([(.34, 2.7), (.34, 3.0), (1.1, 3.0), (1.1, OUT_ + .12), (.6, OUT_ + .4), (0, OUT_ + .45)], [STD_, STD_, GOLDD, GOLD, GOLD], n=8, angle=40)
            sun(3.3, R_, GOLD, GOLD, 20, 12, .4, -OUT_ + .02)
    for k in range(8):                                        # ties between the two wheels, half way between the cabins, and the drum
        with at((0, 0, 0), (0, 45 * k + 22.5, 0)):
            box((0, 0, 24.9), (.5, 2 * IN + .1, .5), IO, 0, seg=1)
            box((0, 0, 13.05), (.34, 2 * IN + .6, .34), IO, 0, seg=1)
    with at((0, 0, 0), (90, 0, 0)):
        lathe([(3.15, -IN - .3), (3.15, IN + .3)], RD, n=16)


def cabin(key="prd"):
    """A round basket of one colour with a bench for two. Open in front."""
    M, MD, ML = tone3(key, "pcoat")
    MT, MTD, MTL = tone3(key, "ptin")
    MC = f"{key}:qcanvas"
    n = 20
    P = [(1.3, .12), (2.05, .3), (2.62, .95), (2.84, 1.75), (2.84, 2.5), (2.72, 3.1)]
    way = lambda j: 360 * j / n - 90 - 360 / n * .5           # column 0 is the front
    R = [[(r * cos(rad(way(j))), r * sin(rad(way(j))), z) for j in range(n)] for r, z in P]
    gone = lambda i, j: i >= 3 and j in (18, 19, 0, 1, 2)
    low = lambda i, j: i == 2 and j in (19, 0, 1)
    cut_ = lambda i, j: gone(i, j) or low(i, j)
    grid(R, lambda i, j: (M, ML)[j // 2 % 2] if i else IO, 45, True, cut_)
    grid([[(x * .95, y * .95, z) for x, y, z in r] for r in R], CBD, 45, True, cut_, inside=True)
    lathe([(0, 0), (1.3, .0), (1.3, .14)], IO, n=12)
    lathe([(2.3, .62), (0, .62)], DECK[0], n=12)
    Q = lambda i, j: Vector(R[i][j % n])
    edge = [Q(5, j) for j in range(3, 19)] + [Q(4, 18), Q(3, 18), Q(3, 19), Q(2, 19), Q(2, 0), Q(2, 1), Q(2, 2), Q(3, 2), Q(3, 3), Q(4, 3)]
    sweep(edge, .13, GOLD, 4, closed=True, angle=80)
    with at((0, 1.15, 1.7)):
        rbox((0, -.95, -.5), (4.3, 1.95, .5), HID, .3, .14, seg=2, bseg=1)
        with at((0, .1, 0), (-8, 0, 0)):
            box((0, .24, .95), (4.3, .3, 1.95), HIDD, .1, seg=1)
            for i in range(6):
                box((-1.75 + .7 * i, .02, .95), (.64, .24, 1.65), HID, 0, seg=1)
    for a in (-52, 52, 128, -128):                            # brass posts
        p = dirv(a) * 2.62
        sweep([p + Z * 3.0, p + Z * 5.05], .13, GOLD, 5, caps=False)
    top = [(2.95, 5.0), (2.75, 5.5), (2.2, 6.1), (1.3, 6.55), (.35, 6.72)]
    m = 16
    T = [[(r * cos(2 * pi * (j - .5) / m - pi / 2), r * sin(2 * pi * (j - .5) / m - pi / 2), z) for j in range(m)] for r, z in top]
    grid(T, lambda i, j: (MT, MTL)[j // 2 % 2], 40, True)
    grid([T[0], [(x * .1, y * .1, 6.3) for x, y, z in T[0]]], CBD, 40, True, inside=True)
    scallops(T[0] + T[0][:1], .62, (CCL_ if key != "pcr" else RC_, MC), lambda c: (c.x, c.y, 0), 3)
    for j in range(8):
        p = dirv(45 * j) * 2.93
        lampq((p.x, p.y, 5.1), .2, dirv(45 * j), 5)
    lathe([(.4, 6.66), (.36, 6.78), (.2, 6.84), (.24, 6.95), (0, 7.05)], GOLD, n=8, angle=50)
    for s in SIDES:                                           # where the pins of the ring go in
        with at((0, 0, 5.6), (0, 0, 0 if s < 0 else 180)):
            lathe([(.62, 2.2), (.62, 2.72), (.42, 2.86), (0, 2.88)], [STD_, STD_, GOLD], rot=(90, 0, 0), n=8, angle=40)


MODELS = {"BigWheel": stand, "WheelRing": ring, "WheelCabin": cabin, "WheelCabin2": lambda: cabin("pcr"), "WheelCabin3": lambda: cabin("pte")}
