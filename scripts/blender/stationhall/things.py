"""The satellite, the pilot's desk, the lettuce shelf and the pipe."""
from hallkit import *  # noqa: F403


def panel(sx):
    """A wing of solar cells, five across and three up, in a gold frame."""
    with at((sx * 8.4, 0, 3.9 - sx * .9), (-14, sx * 11, 0)):
        box((0, .02, 0), (6.9, .28, 4.5), "shgold:coat", .12, seg=1)
        box((0, -.1, 0), (6.4, .14, 4.0), "shblueD:plastic", 0)
        for i in range(5):
            for j in range(3):
                face([(-3.12 + i * 1.27 + a, -.19, -1.92 + j * 1.3 + b) for a, b in ((0, 0), (1.17, 0), (1.17, 1.2), (0, 1.2))], "shblue:shiny")


def dish():
    """A bowl whose hollow looks to -y: the back of it, the inside and a rim, each drawn towards its own side."""
    rows = ((0, .25), (.9, .12), (1.8, -.25), (2.45, -.65), (2.85, -1.05))
    n = 20
    spot = lambda r, y, k, d=0: (r * cos(k * 2 * pi / n), y + d, r * sin(k * 2 * pi / n))
    for k in range(n):
        for (r0, y0), (r1, y1) in zip(rows, rows[1:]):
            for d, m, turn in ((0, "shwhiteD:plastic", True), (-.2, "shwhite:plastic", False)):
                pts = [spot(r0, y0, k, d), spot(r1, y1, k, d), spot(r1, y1, k + 1, d)]
                if r0:
                    pts.append(spot(r0, y0, k + 1, d))
                face(pts if turn else pts[::-1], m, False)
    torus((0, -1.15, 0), 2.85, .17, METALL, (90, 0, 0), 20, 5)


def satellite():
    for s in (-1, 1):
        panel(s)
        # the arm: from the wing's frame into the body
        from mathutils import Euler, Vector
        root = Vector((s * 8.4, 0, 3.9 - s * .9)) + Euler((rad(-14), rad(s * 11), 0)).to_matrix() @ Vector((-s * 3.4, 0, 0))
        rod(tuple(root), (s * 1.4, 0, 3.9), .22, GOLDD)
    with at((0, 0, 3.9), (0, 0, -18)):
        lathe([(0, -4.2), (1.2, -4.2), (1.5, -3.7), (1.5, -2.6), (2.35, -2.3), (2.5, -1.9), (2.5, 1.9), (2.35, 2.3), (1.7, 2.6), (1.7, 3.8), (1.2, 4.4), (0, 4.4)], GOLD, (0, 0, 0), (90, 0, 0), 16, angle=35)
        for y, r in ((-2.0, 2.62), (1.7, 2.62)):
            lathe([(r - .2, -.3), (r, -.2), (r, .2), (r - .2, .3)], METALD, (0, y, 0), (90, 0, 0), 16)
        ball((0, -.2, 2.55), 1.0, GOLD, n=10)
        cyl((0, -.2, 2.2), .8, .6, GOLDD, b=0, n=10)
        for x, z in ((-2.5, -.6), (2.5, -.6), (0, -2.55)):
            ball((x, .9, z), .85, GOLD, n=10)
        # the dish looks forward and a little to the right
        with at((1.2, -4.45, -.7), (8, 0, 24)):
            dish()
            for k in range(3):
                a = k * 2 * pi / 3 + pi / 2
                rod((cos(a) * 2.5, -.95, sin(a) * 2.5), (0, -1.9, 0), .08, METAL, 4)
            ball((0, -1.95, 0), .38, GOLD, n=8)
            rod((0, -.1, 0), (0, -1.9, 0), .12, GOLDD)
            rod((0, .2, 0), (-1, 1.3, .5), .45, GOLDD)
        rod((0, 4.2, 0), (.2, 5.5, .2), .5, METALD, 8)
        rod((-.8, 1.0, 2.4), (-1.4, 1.2, 4.2), .1, METALL)
        ball((-1.4, 1.2, 4.3), .22, ORANGE, n=8)
    # three ropes up to one bar: the game's cable hangs the middle of it to the roof
    rod((-7.2, 0, 9.55), (7.2, 0, 9.55), .2, GOLDD)
    for x, z in ((-7.2, 6.55), (0, 7.3), (7.2, 5.1)):
        sweep([(x, 0, z), (x, 0, 9.55)], .14, "shrope:plastic", k=5)
        for i in range(int((9.3 - z) / .42)):
            cyl((x, 0, z + .3 + i * .42), .19, .16, "shgoldD:plastic", b=0, n=5)
        cyl((x, 0, z), .34, .4, GOLD, b=0, n=8)
        cyl((x, 0, 9.75), .5, .45, GOLD, b=.1, n=8)


def screen(p, w, h, rot=(0, 0, 0), plan=True):
    with at(p, rot):
        box((0, 0, 0), (w, .35, h), METALD, .16, seg=1)
        box((0, -.2, 0), (w - .34, .06, h - .34), CYAN, 0)
        ink = "shnavy:plastic"
        if plan:
            torus((-.1, -.25, 0), h * .22, .045, "shwhite:plastic", (90, 0, 0), 12, 4)
            box((-.1, -.25, 0), (h * .75, .02, .06), "shwhite:plastic", 0, (0, 22, 0))
        for i in range(3):
            box((w * .3, -.25, h * .2 - i * h * .2), (w * .18, .02, .07), ink, 0)
            box((-w * .34, -.25, h * .18 - i * h * .2), (w * .1, .02, .07), ink, 0)


def chair(x, y):
    for i in range(5):
        a = i * 2 * pi / 5 + .3
        rod((x, y, .5), (x + cos(a) * 1.15, y + sin(a) * .95, .32), .14, DEEP, 4)
        ball((x + cos(a) * 1.15, y + sin(a) * .95, .22), .42, INK, n=6)
    cyl((x, y, 1.15), .22, 1.3, METALD, b=0, n=8)
    with at((x, y, 0), (0, 0, -38)):
        box((0, 0, 2.0), (2.1, 1.7, .35), METALD, .12, seg=1)
        box((0, 0, 2.33), (2.0, 1.65, .42), ORANGE, .18, seg=2)
        box((0, -.93, 2.8), (.55, .25, 1.5), METALD, .06, seg=1)
        box((0, -1.08, 3.95), (1.95, .4, 2.0), ORANGE, .2, seg=2)
        box((0, -1.31, 3.95), (1.35, .12, 1.4), METALD, .05, seg=1)


def desk():
    # the worktop: curved in at the front where the pilot sits
    top = [(-6.9, 2.4), (6.9, 2.4), (7, -1.4), (6.2, -2.1), (3.4, -2.1), (2.4, -1.1), (-2.4, -1.1), (-3.4, -2.6), (-6.3, -2.6), (-7, -1.9)]
    plate(top, .5, WHITE, (0, 0, 2.75), b=.14, seg=1)
    plate([(x * .97, y * .93) for x, y in top], .3, METALD, (0, 0, 2.48), b=0)
    # left pedestal, right drawers, back wall
    plate([(-6.7, -2.2), (-4, -2.2), (-3, -1), (-3, 2.2), (-6.7, 2.2)], 2.5, WHITE, b=.2, seg=1)
    box((5.2, .1, 1.3), (3, 3.6, 2.45), METALL, .16, seg=1)
    for z in (.85, 1.85):
        box((5.2, -1.75, z), (2.5, .12, .8), METAL, .05, seg=1)
        box((5.2, -1.86, z + .1), (.9, .12, .18), DEEP, 0)
    box((0, 2.15, 1.35), (7.6, .5, 2.6), METALD, .1, seg=1)
    box((0, 0, .15), (13.6, 4, .3), METALD, .08, seg=1)
    for x in (-5.4, -4.2):
        box((x, -2.25, .9), (.7, .1, .55), ORANGE, 0)
    box((-6.72, -.2, 1.4), (.12, 2.6, .5), ORANGE, 0)
    box((5.9, -2.12, 3.0), (1.1, .1, .35), ORANGE, 0)
    box((-6, -2.63, 3.0), (1.1, .1, .35), ORANGE, 0)
    # the hood: a tall arched back that leans over the screens
    arch_ = [(-5.2, 3.2), (5.2, 3.2), (5.2, 5.4), (4.2, 6.5), (2.8, 6.9), (-2.8, 6.9), (-4.2, 6.5), (-5.2, 5.4)]
    slabxz(arch_, 1.55, 2.6, METAL, .25, 2)
    slabxz([(x * .92, 3.3 + (z - 3.3) * .9) for x, z in arch_], 1.3, 1.6, INK, .08)
    for s in (-1, 1):
        slabyz([(-.1, 3.25), (2.6, 3.25), (2.6, 6.2), (1.2, 6.2), (-.1, 4.4)], *sorted((s * 4.9, s * 5.7)), WHITE, .2)
    lid = [(-5.1, 5.45), (-4.1, 6.45), (-2.8, 6.85), (2.8, 6.85), (4.1, 6.45), (5.1, 5.45)]
    for a, b in zip(lid, lid[1:]):
        sweep([(a[0], 1.05, a[1]), (b[0], 1.05, b[1])], .34, WHITE, k=8)
    for x, w in ((-2.6, 3.2), (2.4, 2.4)):
        box((x, .78, 6.62), (w + .3, .3, .46), METALD, .08, seg=1)
        box((x, .62, 6.6), (w, .12, .24), AMBER, 0)
    screen((-1.75, .95, 4.7), 3.2, 2.1, (-7, 0, 0))
    screen((1.75, .95, 4.7), 3.2, 2.1, (-7, 0, 0))
    for s in (-1, 1):
        screen((s * 5.1, -.35, 4.15), 2.4, 1.7, (-10, 0, s * -34), False)
        box((s * 5.1, -.1, 3.4), (.6, .5, .6), METALD, .08, seg=1)
    # keys, sticks, pens
    box((-.4, -.3, 3.33), (2.8, 1.1, .16), METALD, .05, seg=1)
    for i in range(7):
        for j in range(2):
            face([(-1.6 + i * .36 + a, -.62 + j * .42 + b, 3.42) for a, b in ((0, 0), (.27, 0), (.27, .3), (0, .3))], "shmetalL:plastic")
    for x, y, m in ((2.0, -.2, "shteal:coat"), (2.7, -.3, "shteal:coat"), (-2.7, .4, ORANGE), (-3.2, .4, METALL)):
        box((x, y, 3.34), (.5, .4, .2), m, .08, seg=1)
    cyl((3.7, .1, 3.55), .42, .6, METALD, b=.06, n=10)
    rod((3.7, .1, 3.7), (3.7, .1, 4.3), .1, DEEP)
    rod((3.0, .0, 4.45), (4.8, -.2, 4.45), .32, GOLD, 8)
    ball((2.95, .0, 4.45), .56, ORANGE, n=8)
    cyl((-5.2, -1.6, 3.55), .34, .6, METALD, b=.06, n=10)
    for i, m in enumerate((ORANGE, WHITE, CYAN)):
        rod((-5.35 + i * .16, -1.6, 3.75), (-5.5 + i * .3, -1.6, 4.35), .06, m, 4)
    chair(2.1, -1.75)


def lettuce(x, y, z, s):
    m = rnd.choice(("shlet:food", "shlet:food", "shletL:food"))
    ico((x, y, z + s * .34), (s * .52, s * .58, s * .47), m, 2, .3, 1.8, angle=55, seed=rnd.random() * 9)
    for i in range(2):
        a = i * pi + rnd.random()
        ico((x + cos(a) * s * .32, y + sin(a) * s * .32, z + s * .22), (s * .3, s * .3, s * .2), "shlet:food", 1)


def shelf():
    outer = octagon(-4.5, 4.5, 0, 11, 1.25)
    inner = octagon(-3.55, 3.55, 1.1, 9.9, .65)
    ring(outer, inner, -1.6, 1.9, METAL, .3, 1, mi=METALD)
    ring(octagon(-3.95, 3.95, .7, 10.3, .85), inner, -1.8, -1.5, METALL, .1)
    slabxz(octagon(-3.8, 3.8, .9, 10.1, .7), 1.4, 1.8, DEEP, 0)
    for k, z in enumerate((1.9, 4.6, 7.3)):
        box((0, -.2, z), (7.3, 3.2, .42), WHITE, .12, seg=1)
        for s in (-1.55, 1.55):
            box((s, 1.1, z + 2.05), (2.7, .3, .36), PINK, 0)
        box((0, -1.82, z), (7.0, .12, .3), WHITED, 0)
        for i in range(5):
            lettuce(-2.7 + i * 1.35 + rnd.uniform(-.08, .08), -.95 + rnd.uniform(-.1, .1), z + .2, 1.36)
    box((0, -1.9, 10.42), (5.6, .3, .9), METALD, .14, seg=1)
    box((0, -2.08, 10.42), (5.0, .14, .46), AMBER, .05, seg=1)
    for s in (-1, 1):
        box((s * 4.15, -1.8, 5.9), (.68, .35, 2.7), METALD, .16, seg=1)
        box((s * 4.15, -2.02, 5.9), (.4, .14, 2.2), AMBER, .06, seg=1)
        box((s * 3, -1.75, .42), (1.6, .2, .35), METALD, 0)


def flange(x, z):
    slabxz(octagon(x - 1.2, x + 1.2, z - 1.2, z + 1.2, .3), 1.5, 2.0, METALD, .14)
    for dx in (-.82, .82):
        for dz in (-.82, .82):
            bolt((x + dx, 1.44, z + dz), .18)


def pipe():
    r = .82
    start, end = (-3.6, 1.6, 3.95), (4.4, 1.6, 1.2)
    flange(start[0], 3.8)
    flange(end[0] + .1, 1.2)
    pts = [(-3.6, 1.6, 3.95), (-3.6, .2, 3.95)]
    pts += [(-3.6, .2 - 1.2 * sin(a), 2.75 + 1.2 * cos(a)) for a in (pi / 8, pi / 4, 3 * pi / 8, pi / 2)]
    # (no short straight here: it folds a sliver inside out)
    pts += [(-2.2 - 1.4 * cos(a), -1.0, 2.6 - 1.4 * sin(a)) for a in (pi / 8, pi / 4, 3 * pi / 8, pi / 2)]
    pts += [(3.0, -1.0, 1.2)]
    pts += [(3.0 + 1.4 * sin(a), -.0 - 1.0 * cos(a), 1.2) for a in (pi / 8, pi / 4, 3 * pi / 8, pi / 2)]
    pts += [(4.4, 1.6, 1.2)]
    sweep(pts, r, WHITE, k=12)
    cyl((-3.6, -1.0, 2.75), r + .14, 1.2, ORANGE, b=.08, n=12)
    for x, w, m, q in ((-1.4, 1.3, ORANGE, .14), (.2, .6, METALD, .38), (2.0, 1.3, ORANGE, .14)):
        cyl((x, -1.0, 1.2), r + q, w, m, (0, 90, 0), .1, 12)
    for p, rot in (((-3.6, 1.25, 3.95), (90, 0, 0)), ((4.4, 1.25, 1.2), (90, 0, 0))):
        cyl(p, r + .2, .4, METAL, rot, .08, 12)


TABLE = {"HangingSatellite": satellite, "PilotDesk": desk, "GreenShelf": shelf, "PipeRun": pipe}
