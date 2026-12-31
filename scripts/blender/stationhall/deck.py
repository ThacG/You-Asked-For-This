"""The reactor, the window onto space, the rail, the stair and the grip bar."""
from hallkit import *  # noqa: F403


def reactor():
    # the foot: dark skirt, pale step, white ring with orange marks. 18 wide, 6 high.
    lathe([(0, 0), (8.6, 0), (9, .35), (9, .9), (8.6, 1.15), (0, 1.15)], METALD, n=24, angle=30)
    lathe([(8, 1.1), (7.8, 1.35), (7.5, 3.6), (7.2, 3.8), (0, 3.8)], DEEP, n=24, angle=30)
    lathe([(0, 3.75), (7.5, 3.75), (7.75, 3.95), (7.75, 4.65), (7.5, 4.85), (0, 4.85)], WHITE, n=24, angle=30)
    lathe([(0, 4.8), (6, 4.8), (5.8, 6), (5.4, 6.4), (0, 6.4)], METALD, n=24, angle=30)
    for i in range(4):
        # a chunky pale buttress with a dark recess, as wide as the hatch of the picture
        with at((0, 0, 0), (0, 0, i * 90)):
            slabyz([(-9, 0), (-6.8, 0), (-6.8, 4.5), (-8, 4.5), (-9, 3.3)], -1.85, 1.85, METALL, .34)
            slabxz(octagon(-1.05, 1.05, .25, 3.2, .4), -9.22, -8.9, METALD, .1)
            box((0, -9.27, 2.35), (1.1, .1, .28), MINT, 0)
            for x in (-1.45, 1.45):
                for z in (.7, 2.8):
                    bolt((x, -9.05, z), .16, METALD)
        # between them a long mint lamp in a housing, and a pair of orange marks on the ring above
        with at((0, 0, 0), (0, 0, i * 90 + 45)):
            box((0, -7.95, 2.35), (4.3, .55, 1.6), METAL, .28, seg=2)
            box((0, -8.25, 2.35), (3.4, .16, .9), MINT, .06, seg=1)
            box((0, -8.35, 1.2), (3.6, .5, .25), METALD, .05, seg=1)
        for d in (24, 66):
            with at((0, 0, 0), (0, 0, i * 90 + d)):
                box((0, -7.7, 4.3), (1.7, .22, .86), ORANGE, .06, seg=1)
    # the glowing core and its ribs
    lathe([(3.9, 6.2), (3.9, 40.4)], MINT, n=24, angle=80)
    for i in range(10):
        with at((0, 0, 0), (0, 0, i * 36 + 18)):
            box((0, -4.25, 23.2), (.42, .66, 34.2), "shteal:coat", .14, seg=1)
    # two collars, and one at each end
    for z, h, r in ((6.1, 1.3, 5.1), (16.2, 3.2, 5.25), (28.6, 3.2, 5.25), (38.8, 1.4, 5.1)):
        lathe([(4, z), (r - .25, z), (r, z + .25), (r, z + h - .25), (r - .25, z + h), (4, z + h)], METAL, n=20, angle=30)
        for e in (z - .12, z + h - .18):
            lathe([(4.1, e), (r + .2, e), (r + .2, e + .3), (4.1, e + .3)], METALD, n=20, angle=30)
        if h > 2:
            for i in range(8):
                with at((0, 0, z + h / 2), (0, 0, i * 45)):
                    if i % 2:
                        box((0, -r - .1, 0), (.75, .5, 2.3), METALL, .18, seg=1)
                        bolt((0, -r - .4, .55), .17, METALD)
                        bolt((0, -r - .4, -.55), .17, METALD)
                    else:
                        box((0, -r - .1, 0), (2.3, .35, 1.4), DEEP, .14, seg=1)
                        box((0, -r - .31, 0), (1.7, .16, .7), MINT, .05, seg=1)
    # the head under the roof
    lathe([(3.6, 40), (6.6, 40), (7.4, 40.8), (7.4, 41.4), (8.6, 41.6), (9, 42), (9, 43.3), (8.6, 43.7), (7, 43.7), (6.8, 44), (0, 44)], METALD, n=24, angle=30)
    lathe([(7.35, 40.85), (7.55, 40.95), (7.55, 41.35), (7.35, 41.45)], WHITE, n=24)
    for i in range(8):
        with at((0, 0, 0), (0, 0, i * 45)):
            box((0, -9.1, 42.65), (2.5, .2, .8), MINT, 0)
            box((0, -8.98, 42.65), (3.1, .2, 1.2), METAL, 0)
            box((0, -7.1, 40.35), (.9, .9, .9), METAL, .12, seg=1)


def ribbon(x0, x1, mid, half, y, m, n=26):
    """A soft band of colour across the night, between z = mid(x) - half(x) and mid(x) + half(x), cut off at the frame."""
    clip = lambda z: min(37.0, max(2.3, z))
    for i in range(n):
        a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
        low = (clip(mid(a) - half(a)), clip(mid(b) - half(b)))
        high = (clip(mid(a) + half(a)), clip(mid(b) + half(b)))
        if high[0] - low[0] > .02 or high[1] - low[1] > .02:
            face([(a, y, low[0]), (b, y, low[1]), (b, y, high[1]), (a, y, high[0])], m)


def sky(x0, x1, z0, z1, y):
    """Night outside: bands of blue with streaks of nebula. The game hangs its own planet and rocks before it."""
    face([(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], "shsky:plastic")
    wave = lambda base, slope, amp, k, ph: lambda x: base + slope * x + amp * sin(x * k + ph)
    taper = lambda h, ph: lambda x: h * (.75 + .25 * sin(x * .55 + ph))
    ribbon(x0, x1, wave(10, .12, 1.6, .33, 0), lambda x: 13 + 1.2 * sin(x * .41), y - .02, "shsky2:plastic")
    ribbon(x0, x1, wave(10, .42, 1.1, .42, 1), taper(3.6, 0), y - .04, "shsky3:plastic")
    ribbon(x0, x1, wave(9.6, .42, 1.0, .42, 1), taper(1.6, 1), y - .06, "shneb:plastic")
    ribbon(x0, x1, wave(9.3, .43, 1.1, .47, 1.3), taper(.45, 2), y - .08, "shnebP:plastic")
    ribbon(x0, x1, wave(30, -.2, .9, .5, 2), taper(1.3, 3), y - .04, "shsky2:plastic")
    ribbon(x0, x1, wave(30.2, -.2, .8, .55, 2.4), taper(.4, 1), y - .06, "shsky3:plastic")


def window():
    outer = octagon(-10, 10, 0, 40, .9)
    lip = octagon(-8.3, 8.3, 2, 37.3, 2.6)
    hole = octagon(-7.6, 7.6, 2.7, 36.6, 2.3)
    ring(outer, lip, -.95, .4, METAL, .3, 2)
    ring(lip, hole, -1.35, .2, METALL, .2, mi=DEEP)
    sky(-7.9, 7.9, 2.4, 36.9, .1)
    for i in range(46):
        x, z = rnd.uniform(-6.8, 6.8), rnd.uniform(3.6, 35.6)
        s = rnd.choice((.11, .13, .17, .28))
        face([(x - s, -.04, z), (x, -.04, z - s * 1.6), (x + s, -.04, z), (x, -.04, z + s * 1.6)], WARM)
    # the bar at the height of the gallery floor
    box((0, -.6, 8), (16.2, 1.1, .8), METAL, .16, seg=1)
    box((0, -1.2, 8), (14.6, .15, .22), METALD, 0)
    # orange light above, two lamps at the sides, the seams of the frame
    box((0, -1.3, 38.65), (9.6, .5, 1.5), METALD, .24, seg=1)
    box((0, -1.62, 38.65), (8.4, .2, .8), AMBER, .08, seg=1)
    for s in (-1, 1):
        box((s * 9.0, -1.1, 22), (1.6, .5, 6.8), METALD, .25, seg=1)
        box((s * 9.0, -1.45, 22), (.95, .26, 5.7), AMBER, .24, seg=1)
        for z in (3, 37):
            bolt((s * 8.6, -1.0, z), .34, METALD)
        for z in (12.5, 31):
            box((s * 9.15, -.97, z), (1.7, .06, .14), METALD, 0)


def rail():
    for x, w in ((-3.35, 3.25), (0, 3.35), (3.35, 3.25)):
        box((x, 0, .38), (w, 1, .76), METAL, .1, seg=1)
    for x in (-4.55, -1.52, 1.52, 4.55):
        cyl((x, 0, .9), .42, .3, GOLDD, b=0, n=6)
        post(x, 0, .76, 3.3, .24)
        lathe([(0, -.42), (.42, -.17), (.42, .17), (0, .42)], GOLD, (x, 0, 3.55), n=6, angle=89)
    for z in (1.85, 3.1):
        rod((-4.55, 0, z), (4.55, 0, z), .17, GOLD)


def stair():
    deep = 22 / 12
    for i in range(1, 13):
        y0 = -11 + (i - 1) * deep
        box((0, y0 + deep / 2 + .05, (i - .3) / 2), (7.8, deep, i - .3), METAL, 0)
        box((0, y0 + deep / 2 - .08, i - .17), (7.8, deep + .16, .34), ORANGE, .08, seg=1)
        box((0, y0 - .02, i - .66), (7.6, .1, .3), METALL, 0)
    top = lambda y: (y + 11) * 12 / 22 + 1.25
    for s in (-1, 1):
        x0, x1 = sorted((s * 3.85, s * 4.5))
        slabyz([(-11, 0), (-8.2, 0), (11, 10.3), (11, top(11)), (-11, top(-11))], x0, x1, METAL, .12)
        x = s * 4.18
        face([(x, -10, top(-10) + .15), (x, 10.4, top(10.4) + .15), (x, 10.4, top(10.4) + 2.55), (x, -10, top(-10) + 2.55)], "glass")
        face([(x, -10, top(-10) + 2.55), (x, 10.4, top(10.4) + 2.55), (x, 10.4, top(10.4) + .15), (x, -10, top(-10) + .15)], "glass")
        out = s * 4.52
        slabyz([(-6.2, .6), (9.8, .6), (9.8, 8.8)], *sorted((out - s * .1, out + s * .06)), METALD, .06)
        slabyz([(-2.2, 1.4), (8.9, 1.4), (8.9, 7.1)], *sorted((out, out + s * .12)), METALL, .05)
        for y0, y1 in ((-11.15, -9.55), (9.8, 11.15)):
            z = top((y0 + y1) / 2)
            box((x, (y0 + y1) / 2, (z + .3) / 2), (1.25, y1 - y0, z + .3), METALL, .26, seg=1)
            post(x, (y0 + y1) / 2, z + .25, z + 3.2, .38, n=8, knob=.56, base=GOLDD)
            box((x, y0 - .04, z - .7), (.86, .14, .95), AMBER, .05, seg=1)
        rod((x, -10.4, top(-10.4) + 2.85), (x, 10.5, top(10.5) + 2.85), .34, GOLD, 8)
        post(x, 0, top(0), top(0) + 2.8, .17)
        rod((x, -10, top(-10) + .12), (x, 10.4, top(10.4) + .12), .12, GOLDD, 4)


def grip():
    """Centred on its own spot: the game puts it at the height of the bar. The plates are at the back, the bar stands out in front."""
    for s in (-1, 1):
        x = s * 4.25
        slabxz(octagon(x - .75, x + .75, -.9, .9, .25), -.35, .15, METALD, .12)
        for dx in (-.45, .45):
            for dz in (-.55, .55):
                face([(x + dx + .17 * cos(k * pi / 3), -.37, dz + .17 * sin(k * pi / 3)) for k in range(6)], GOLD)
        rod((x, -.3, 0), (x, -1.5, 0), .34, GOLDD, 8)
        ico((x, -1.5, 0), .52, GOLD, 1)
        cyl((x - s * .62, -1.5, 0), .47, .22, GOLDD, (0, 90, 0), 0, 8)
    rod((-4.25, -1.5, 0), (4.25, -1.5, 0), .36, "shorange:coat", 10)


TABLE = {"ReactorColumn": reactor, "PlanetWindow": window, "DeckRail": rail, "DeckStair": stair, "GripBar": grip}
