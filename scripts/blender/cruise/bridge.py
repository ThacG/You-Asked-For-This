"""The bridge: the desk with its dials, the compass, the wheel and the telegraphs."""
from cruisekit import *  # noqa: F403


def bridge():
    """Cream panels between mahogany, 4 high. The wheel and the two levers are pieces of their own."""
    box((0, 0, .3), (19.6, 5.0, .6), MH, .12, seg=1)
    box((0, 0, 2.1), (18.6, 4.3, 3.1), CR, .1, seg=1)
    for s in SIDES:                                                          # round mahogany corners
        for y in (-2.1, 2.1):
            sweep([(s * 9.3, y, .5), (s * 9.3, y, 3.7)], .32, MH, 8, caps=False)
    for x, w in ((-7.2, 3.4), (-3.6, 3.2), (0, 3.4), (3.6, 3.2), (7.2, 3.4)):
        z0, z1 = 1.0, 3.25
        frame([(x - w / 2, -2.17, z0), (x + w / 2, -2.17, z0), (x + w / 2, -2.17, z1), (x - w / 2, -2.17, z1)], .09, CRL, 4)
        for a in SIDES:
            for z in (z0 + .28, z1 - .28):
                stud(x + a * (w / 2 - .28), -2.16, z, .1, QB, 5)
    for i in range(3):                                                       # a grille, a hatch with a handle
        box((7.2, -2.2, 1.7 + .36 * i), (2.3, .12, .16), CRD, .03, seg=1)
    box((-7.2, -2.25, 2.2), (.7, .2, .2), QB, .05, seg=1)
    with at((0, 2.16, 0), (0, 0, 180)):
        for x in (-6, 0, 6):
            panel(x, 2.1, 5.2, 2.3, 0, CRD, .08, .2)
    plate([(-10, -2.5), (-9.5, -2.85), (9.5, -2.85), (10, -2.5), (10, 2.3), (9.7, 2.6), (-9.7, 2.6), (-10, 2.3)], .36, MHL, (0, 0, 3.64), b=.1, seg=1)
    sweep([(-9.6, -2.86, 3.72), (9.6, -2.86, 3.72)], .07, QB, 4)
    for s in SIDES:                                                          # the feet of the two levers, which turn on them
        box((s * 6, -1.6, 4.16), (1.7, 1.5, .32), QBD, .08, seg=1)
    # the console with its round mahogany hood
    hood = [(-4.4, 3.95), (4.4, 3.95)] + [(4.4, 7.3)] + [(x, 8.6 - .9 * (x / 4.1) ** 2) for x in (3.9, 2.8, 1.4, 0, -1.4, -2.8, -3.9)] + [(-4.4, 7.3)]
    xz(hood, 2.2, 3.2, CR, .1)
    top = [(4.4, 7.05)] + [(x * 1.05, 8.62 - .9 * (x / 4.1) ** 2) for x in (4.1, 2.8, 1.4, 0, -1.4, -2.8, -4.1)] + [(-4.4, 7.05)]
    for a, b in zip(top, top[1:]):
        pass
    n = len(top)
    up_ = [(x * 1.03 + (.3 if i == 0 else -.3 if i == n - 1 else 0), z + (.34 if 0 < i < n - 1 else 0)) for i, (x, z) in enumerate(top)]
    xz(top[::-1] + up_, 2.45, 3.9, MH, .08)
    for s in SIDES:
        rivets((s * 4.05, -1.02, 4.4), (s * 4.05, -1.02, 6.7), 4, .1, CRD)
    gauge((-2.55, -1.0, 7.0), .92, -30, n=18, deep=.36, ticks=8)
    gauge((0, -1.0, 7.4), 1.02, 25, n=20, deep=.36, ticks=9)
    gauge((2.55, -1.0, 7.0), .92, 80, n=18, deep=.36, ticks=8)
    with at((0, -1.0, 5.3), (90, 0, 0)):                                     # the axle the wheel sits on
        lathe([(1.0, 0), (1.0, .2), (.6, .35), (.5, 1.4), (.34, 1.9)], QB, n=14, angle=35)
    # left: the compass under its glass dome. Right: brass voice pipes and a bell
    box((-7.2, 1.3, 5), (4.6, 1.9, 2.0), CR, .12, seg=1)
    box((-7.2, 1.3, 6.1), (5.0, 2.3, .3), MH, .1, seg=1)
    box((7.2, 1.3, 5), (4.6, 1.9, 2.0), CR, .12, seg=1)
    box((7.2, 1.3, 6.1), (5.0, 2.3, .3), MH, .1, seg=1)
    for s in SIDES:
        frame([(s * 7.2 - 1.9, .33, 4.4), (s * 7.2 + 1.9, .33, 4.4), (s * 7.2 + 1.9, .33, 5.6), (s * 7.2 - 1.9, .33, 5.6)], .07, CRL, 3)
    x, y = -7.2, 1.2
    lathe([(1.0, 0), (1.0, .15), (.55, .35), (.4, .8), (.6, 1.05), (1.02, 1.25), (1.1, 1.45), (1.02, 1.6)], [QBD, QB, QB, QBD, QB, QBL, QB], (x, y, 6.25), n=18, angle=40)
    lathe([(1.0, 0), (.9, .4), (.6, .75), (0, .9)], "qpane:zglossy", (x, y, 7.8), n=16, angle=70)
    plane([(x - .55, y - .86, 8.05), (x - .2, y - .97, 8.05), (x - .15, y - .72, 8.4), (x - .4, y - .68, 8.35)], "qskyL:zglossy", (0, -1, .3))
    for s in SIDES:
        ico((x + s * 1.3, y, 7.5), .34, ("qrd:zglossy", "qgn:zglossy")[s > 0], 1)
        sweep([(x + s * 1.0, y, 7.5), (x + s * 1.2, y, 7.5)], .1, QB, 5)
    for i, h in enumerate((1.6, 2.3, 1.2)):
        px = 5.9 + 1.25 * i
        sweep(soft([(px, 1.6, 6.2), (px, 1.6, 6.2 + h), (px, .7, 6.2 + h + .1)], .4, 3), .2, QB, 8)
        with at((px, .75, 6.2 + h + .1), (90, 0, 0)):
            lathe([(.2, 0), (.28, .2), (.5, .4)], QB, n=10, angle=50)
            lathe([(.48, .38), (0, .1)], QBD, n=10, inside=True)
        lathe([(.36, 0), (.36, .12), (.22, .2)], QBD, (px, 1.6, 6.24), n=9, angle=40)
    for z in (6.2,):                                                         # a mug, and the chart that rules the voyage
        lathe([(0, 0), (.34, 0), (.36, .62), (.3, .62), (.28, .12)], [LNL, LNL, LNL, LND], (-3.3, -1.7, 4.0), n=10, angle=40)
        lathe([(0, .5), (.3, .5)], "qlrX:zglossy", (-3.3, -1.7, 4.0), n=10)
        with at((-3.72, -1.7, 4.32), (90, 0, 0)):
            torus((0, 0, 0), .18, .05, LNL, n=8, k=4)
    with at((3.5, -1.75, 4.02), (0, 0, 8)):
        box((0, 0, .03), (2.6, 1.5, .04), "qface:qlinen", 0, seg=1)
        sweep([(-1.3, -.75, .1), (-1.3, .75, .1)], .1, "qface:qlinen", 6)
        for a, b in (((-.9, -.3), (-.2, .2)), ((-.2, .2), (.3, -.25)), ((.3, -.25), (.9, .35))):
            A, B = Vector((*a, .065)), Vector((*b, .065))
            d = (B - A).normalized().cross(Z) * .04
            plane([A - d, A + d, B + d, B - d], "qrd:zglossy", Z)
    for x in (-6, 6):                                                        # the plates the levers stand on
        box((x, -1.6, 4.04), (1.9, 1.7, .1), QBD, .03, seg=1)


def wheel_():
    """Eight handles of turned wood, a rim in two rings of brass, and a golden hub."""
    with at((0, 0, 0), (0, 0, 0), .92):
        wheel_in()


def wheel_in():
    with at((0, 0, 0), (90, 0, 0)):
        lathe([(1.85, -.26), (1.95, -.34), (2.4, -.34), (2.52, -.24), (2.52, .24), (2.4, .34), (1.95, .34), (1.85, .26), (1.85, -.26)], [MHD, MHL, MHL, MH, MH, MHL, MHL, MHD], n=32, angle=35)
        for q in SIDES:
            lathe([(2.02, q * .33), (2.02, q * .4), (2.14, q * .4), (2.14, q * .33)][::q], GI, n=24, angle=35)
        lathe([(0, -.5), (.5, -.5), (.72, -.36), (.72, .36), (.62, .46), (.44, .5), (.4, .62), (.2, .74), (0, .76)], [QBD, QB, MHL, QB, QBL, QB, QBL, QBL], n=16, angle=40)
    for i in range(8):
        a = pi * i / 4
        d = Vector((cos(a), 0, sin(a)))
        P = [(.6, .17), (.8, .24), (1.0, .15), (1.3, .2), (1.6, .15), (1.9, .2)]
        sweep([d * r for r, _ in P], [w for _, w in P], TWL if i % 2 else TW, 6, caps=False, angle=70)
        P = [(2.48, .17), (2.62, .24), (2.72, .14), (2.95, .2), (3.2, .25), (3.36, .2), (3.42, .08)]
        sweep([d * r for r, _ in P], [w for _, w in P], TW, 6, angle=70)
        with at(tuple(d * 2.6), (0, -math.degrees(a), 0)):
            with at((0, 0, 0), (0, 90, 0)):
                lathe([(.2, -.1), (.27, -.06), (.27, .05), (.2, .09)], GI, n=6, angle=45)
        m = d * 2.24 + Vector((0, -.36, 0))
        with at(tuple(m)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(.13, 0), (0, .08)], QBL, n=6, angle=40)
    with at((0, -.79, 0)):                                                   # a small star on the hub
        for i in range(8):
            a = pi * i / 4
            d, e = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
            L = .34 if i % 2 == 0 else .18
            skin([((d * L + Vector((0, .05, 0)), e * .07, Vector((0, -.05, 0))), Vector((0, -1, 0))), ((d * L + Vector((0, .05, 0)), -e * .07, Vector((0, -.05, 0))), Vector((0, -1, 0)))], QBD, 20)


def lever():
    """The telegraph: three brass discs side by side, each with its lever at another order."""
    with at((0, 0, 1.0), (0, 90, 0)):
        for i, x in enumerate((-.52, 0, .52)):
            lathe([(0, x - .2), (.78, x - .2), (.86, x - .14), (.86, x + .14), (.78, x + .2), (0, x + .2)], [QBD, QB, QBL, QB, QBD], n=16, angle=35)
    for i, (x, a) in enumerate(((-.52, -16), (0, 6), (.52, 24))):
        with at((x, 0, 1.0), (a, 0, 0)):
            box((0, 0, 1.3), (.16, .2, 1.3), SSL, 0, seg=1)
            lathe([(.1, 1.8), (.2, 1.95), (.17, 2.25), (.0, 2.42)], ("qrd:zglossy", MHX, MHX)[i], n=8, angle=60)
        for k in range(5):
            b = rad(-60 + 30 * k)
            with at((x, -.87 * cos(b) * 1.0, 1.0 + .87 * sin(b)), (-math.degrees(b), 0, 0)):
                plane([(-.1, 0, -.05), (.1, 0, -.05), (.1, 0, .05), (-.1, 0, .05)], ("qrd:zglossy", INKY)[k > 0], (0, -1, 0))


MODELS = {"ShipBridge": bridge, "ShipWheel": wheel_, "ShipLever": lever}
