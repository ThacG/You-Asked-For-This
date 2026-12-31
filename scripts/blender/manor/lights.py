"""What shines or hangs on a rope: the great chandelier, the floor candelabra and the bell pull."""
from manorkit import *  # noqa: F403


def drop(x, y, top, r, h, m="mngem:shiny"):
    """A cut drop that hangs by a gold pin."""
    rod((x, y, top + .25), (x, y, top - .12), .05, GOLDL, 3)
    lathe([(0, top - h), (r, top - h * .68), (r * .7, top - h * .36), (0, top - .05)], m, (x, y, 0), n=6, angle=20)


def arm(a, pts, r, m=GOLD, k=5, n=3):
    """A curved arm in the upright plane at angle a. pts are (radius, height)."""
    d = Vector((cos(a), sin(a), 0))
    sweep(curve([d * p + Vector((0, 0, z)) for p, z in pts], n), r, m, k)


def cup(x, y, z, r=.62):
    lathe([(0, z - .35), (r * .35, z - .25), (r * .55, z), (r, z + .22), (r * .9, z + .34), (0, z + .2)], GOLDL, (x, y, 0), n=8)


def grandchandelier():
    # the turned stem, thick in the middle
    lathe([(0, 2.1), (.5, 2.4), (.4, 2.8), (1.4, 3.2), (3.2, 4.0), (3.5, 4.7), (2.8, 5.1), (1.2, 5.6), (.6, 6.2), (1.25, 7.0), (.9, 8.0), (.45, 8.5), (.95, 9.3), (.55, 10.0), (.4, 10.6), (.85, 11.0), (.35, 11.5), (0, 11.5)], GOLD, n=12)
    for z, r in ((4.75, 3.45), (7.0, 1.35), (9.3, 1.02)):
        torus((0, 0, z), r, .18, GOLDL, n=14, k=4)
    # chain and ceiling rose
    for i in range(4):
        torus((0, 0, 11.75 + i * .52), .42, .13, GOLD, (90, 0, 90 * (i % 2)), n=8, k=4)
    lathe([(0, 13.45), (.6, 13.45), (1.5, 13.75), (1.9, 13.85), (1.7, 14.0), (0, 14.0)], GOLD, n=16)
    # eight great arms: their candles stand where the game lights them, 10.4 out at 9 high
    for i in range(8):
        a = i * pi / 4
        c, s = cos(a), sin(a)
        arm(a, [(2.6, 4.8), (4.4, 3.5), (6.4, 3.8), (7.9, 5.6), (9.0, 6.6), (10.4, 6.5), (10.4, 7.1)], .5)
        arm(a, [(5.6, 3.8), (7.0, 2.9), (8.0, 3.6), (7.4, 4.5), (6.6, 4.0)], .28, GOLDL, 4, 2)
        arm(a, [(.9, 7.3), (2.2, 8.1), (3.3, 7.2), (2.4, 6.4)], .24, GOLDL, 4, 2)
        cup(10.4 * c, 10.4 * s, 7.25, .66)
        lathe([(.45, 7.45), (.45, 8.85), (0, 8.92)], CREAM, (10.4 * c, 10.4 * s, 0), n=7, angle=50)
        flame(10.4 * c, 10.4 * s, 8.85, 1.7)
        drop(10.4 * c, 10.4 * s, 6.45, .46, 1.9)
        drop(7.0 * c, 7.0 * s, 4.1, .34, 1.4)
    # eight short ones above, between the great ones
    for i in range(8):
        a = (i + .5) * pi / 4
        c, s = cos(a), sin(a)
        arm(a, [(.8, 9.2), (2.6, 8.3), (4.6, 8.8), (6.0, 9.6), (6.0, 10.0)], .34)
        cup(6.0 * c, 6.0 * s, 10.15, .5)
        lathe([(.34, 10.3), (.34, 11.4), (0, 11.46)], CREAM, (6.0 * c, 6.0 * s, 0), n=6, angle=50)
        flame(6.0 * c, 6.0 * s, 11.4, 1.4)
        drop(6.0 * c, 6.0 * s, 9.55, .3, 1.2)
        drop(2.5 * c, 2.5 * s, 3.95, .42, 1.9)
    ball_((0, 0, 2.05), .55, GOLDL)
    drop(0, 0, 1.6, .85, 1.6)


def candlestand():
    """2.5 x 2.5 x 6.5: five candles on a gold stem with a round foot. Kept under 800 triangles."""
    lathe([(0, 0), (1.05, 0), (1.05, .18), (.62, .36), (.3, .62), (.17, 1.0), (.3, 1.35), (.14, 1.7), (.14, 3.7), (.3, 4.0), (.13, 4.35), (.13, 4.6)], GOLD, n=7, angle=45)
    for s in (-1, 1):
        for x, z in ((.55, 4.95), (1.0, 4.62)):
            sweep([(0, 0, 4.25 - x * .25), (s * x * .6, 0, 3.95 - x * .3), (s * x, 0, 4.2 - x * .2), (s * x, 0, z)], .085, GOLD, 4, caps=False)
    for x, z in ((0, 4.6), (-.55, 4.95), (.55, 4.95), (-1.0, 4.62), (1.0, 4.62)):
        lathe([(0, z - .1), (.24, z + .1), (0, z + .1)], GOLDL, (x, 0, 0), n=6)
        lathe([(.12, z + .1), (.12, z + .95), (0, z + .98)], CREAM, (x, 0, 0), n=5, angle=50)
        flame(x, 0, z + .95, .72, 4)


def bellpull():
    """1 x 1 x 8: a plum velvet band with gold edges on a brass scroll, a fat tassel at the end."""
    B((0, 0, 4.8), (.55, .2, 5.7), PLUM, .05)
    for x in (-.27, .27):
        B((x, 0, 4.8), (.1, .24, 5.7), GOLD, 0)
    for z in (3.5, 4.8, 6.1):
        for y in (-.12, .12):
            face([(0, y, z - .32), (.17, y, z), (0, y, z + .32), (-.17, y, z)][::1 if y < 0 else -1], GOLDL)
    # the fitting at the top
    B((0, 0, 7.6), (.8, .3, .22), GOLDD, .05)
    sweep([(0, 0, 7.65), (0, 0, 7.85)], .1, GOLD, 4)
    torus((0, 0, 7.75), .2, .06, GOLDL, (90, 0, 0), n=8, k=3)
    for s in (-1, 1):
        ball_((s * .42, 0, 7.6), .13)
    # knot and tassel
    ico((0, 0, 1.82), (.34, .34, .32), GOLD, 1, angle=80)
    torus((0, 0, 1.55), .24, .1, GOLDL, n=8, k=4)
    lathe([(0, 1.55), (.24, 1.45), (.32, 1.0), (.48, .05), (0, .12)], GOLD, n=10, angle=20)
    for i in range(10):
        a = i * pi / 5
        rod((cos(a) * .33, sin(a) * .33, 1.1), (cos(a) * .47, sin(a) * .47, .0), .06, GOLDL, 3)


LIGHTS = {"GrandChandelier": grandchandelier, "CandleStand": candlestand, "BellPull": bellpull}
