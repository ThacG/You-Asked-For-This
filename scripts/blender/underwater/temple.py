"""The sunken temple: gate and single column of pale stone."""
from seakit import *  # noqa: F403


def column(c, r, h, seed, n=10, shells=(0,), plinth=1.0):
    """Plinth, ring, fluted shaft, capital with a shell."""
    q = kit.random.Random(seed)
    with at(c):
        kit.box((0, 0, plinth * .5), (r * 2.9, r * 2.9, plinth), ST, .14, seg=1)
        lathe([(r * 1.32, plinth), (r * 1.36, plinth + .25), (r * 1.1, plinth + .6), (r * 1.0, plinth + .7)], STL, n=11, angle=40)
        top = h - r * 1.25
        fluted(r, r * .86, plinth + .55, top, ST, n)
        lathe([(r * .86, top - .15), (r * 1.06, top), (r * 1.06, top + .25), (r * .95, top + .35), (r * 1.3, top + r * .6)], STL, n=12, angle=40)
        kit.box((0, 0, h - r * .32), (r * 2.9, r * 2.5, r * .64), STL, .12, seg=1)
        for a in shells:
            with at((0, 0, 0), (0, 0, a)):
                shellface((0, -r * 1.3, h - r * .72), r * .98, n=7, deep=.28)


def templecolumn():
    column((0, 0, 0), 1.95, 18, 1, 12, (0, 180), 1.3)
    kit.box((0, 0, .3), (6.2, 6.2, .6), STD, .15, seg=1)
    strands((-2.3, -2.3, 17.2), 1.8, 4.2, 3, n=3)
    strands((2.75, .6, 17.3), 1.8, 2.8, 5, n=3, turn=90)
    crag((-1.6, 1.0, 18.0), (2.4, 2.4, .5), MOSS, 9, 7, .05)
    barnacles([(-1.6, -2.95, .9, .42, 0, 0), (-2.3, -2.95, .6, .5, 0, 0), (-.9, -2.95, .5, .36, 0, 0), (2.95, -.8, .8, .45, 90, 0)])
    crag((1.9, -2.2, 1.25), (2.3, 1.7, .8), MOSS, 11, 4, .06)
    strands((1.9, -2.75, 1.5), 2.1, 1.3, 6, n=4)
    strands((-2.75, 1.2, 1.5), 1.8, 1.2, 7, n=3, turn=-90)
    # a chip out of the plinth lies beside it
    crag((-2.4, 2.5, .3), (1.5, 1.2, 1.0), ST, 9, 12, .08)


def templegate():
    q = kit.random.Random(4)
    for s in SIDES:
        # base in two steps, the way between stays free
        kit.box((s * 11.0, 0, .6), (8.2, 12.6, 1.2), STD, .2, seg=1)
        kit.box((s * 11.0, 0, 1.6), (7.6, 11.4, .9), ST, .18, seg=1)
        for y in (-3.9, 3.9):
            for x in (9.0, 13.2):
                column((s * x, y, 2.0), 1.32, 16.1, int(x + y), 7, (0,) if y < 0 else (180,), .7)
        # lanterns in front of the steps
        with at((s * 8.7, -5.3, 2.05)):
            plank((0, 0, .15), (1.1, 1.1, .3), IRN, .06)
            plank((0, 0, .95), (.8, .8, 1.3), "g_warm", 0)
            for x in SIDES:
                for y in SIDES:
                    plank((x * .42, y * .42, .95), (.14, .14, 1.4), IRND, 0)
            lathe([(.85, 1.6), (.7, 1.85), (.2, 2.2), (0, 2.25)], IRN, n=4, start=45, angle=20)
        reef((s * 14.4, -5.4, 0), (2.4, 2.8, 2.4), 30 + s, n=9, moss=True)
        reef((s * 14.6, 4.6, 0), (2.0, 2.8, 2.0), 33 + s, n=8)
        coral((s * 14.4, -2.6, .9), 2.8, CORA if s > 0 else PINK, 5, 4)
        coral((s * 14.3, 1.4, .8), 2.4, VIO, 6, 3)
        strands((s * 13.6, -6.0, 18.2), 3.0, 4.4, 8, n=5)
        strands((s * 15.0, 2.0, 18.2), 3.0, 3.6, 9, n=4, turn=90 * s)
    # lintel in three blocks, a frieze with grooves, a cornice
    for i, (x, w) in enumerate(((-9.9, 10.0), (0, 9.7), (9.9, 10.0))):
        for y in (-3.9, 3.9):
            kit.box((x, y, 18.95), (w, 3.6, 1.9), (ST, STL, ST)[i], .16, seg=1)
    kit.box((0, 0, 20.4), (29.2, 11.2, 1.2), ST, .14, seg=1)
    for x in between(-13.2, 13.2, 11):
        for s in SIDES:
            plank((x, s * 5.66, 19.2), (.8, .3, 1.2), STD, 0)
    kit.box((0, 0, 21.3), (30.2, 12.4, .8), STL, .18, seg=1)
    # gable on both sides, its roof slabs, a few are gone
    for s in SIDES:
        tri = [(-13.2, s * 4.9, 21.6), (13.2, s * 4.9, 21.6), (0, s * 4.9, 25.2)]
        face(tri if s < 0 else tri[::-1], STD)
        with at((0, s * 4.95, 22.95), (0, 0, 0 if s < 0 else 180)):
            shellface((0, 0, .1), 1.5, n=9, deep=.5)
            for x in SIDES:
                for k in (3.0, 5.2, 7.4):
                    plank((x * k, -.1, -.95 + (8 - k) * .1), (1.3, .25, .5 + (8 - k) * .12), ST, 0)
    for s in SIDES:
        n = 7
        for i in range(n):
            a, b = i / n, (i + 1) / n
            if (s, i) == (1, 2):                                # one slab slid down
                continue
            p0, p1 = Vector((s * 15.1 * (1 - a), 0, 21.9 + 3.75 * a)), Vector((s * 15.1 * (1 - b), 0, 21.9 + 3.75 * b))
            mid, long = (p0 + p1) / 2, (p1 - p0).length
            kit.box(tuple(mid + Vector((0, 0, .1 + .07 * (i % 2)))), (long - .06, 12.2 - .5 * ((i * 3 + s) % 2), .75), (STL, ST)[i % 2], .1, (0, s * math.degrees(math.atan2(3.75, 15.1)), 0), seg=1)
    with at((9.3, -5.2, 22.5), (8, 16, 9)):
        kit.box((0, 0, .4), (2.1, 2.6, .6), STL, .1, seg=1)
    crag((-6, 1, 24.6), (5.0, 7.0, 1.0), MOSS, 12, 6, .1)
    crag((6.5, 2.5, 24.2), (4.4, 5.0, .9), MOSS, 11, 8, .1)
    strands((-7.0, -6.15, 21.9), 4.0, 3.2, 10, n=6)
    strands((3.4, -6.15, 21.9), 2.6, 2.4, 12, n=4)
    strands((5.0, 6.15, 21.9), 3.6, 3.0, 13, n=5, turn=180)
    barnacles([(-6.9, -5.72, 1.6, .5, 0, 0), (14.7, 3.0, 1.7, .55, 90, 0)])
    # worn slabs in the way between
    for i, (x, y, t) in enumerate(((-3.4, -4.4, 3), (1.3, -4.8, -4), (4.6, -3.2, 6), (-2.2, -.6, -3), (2.9, .4, 5), (-3.6, 3.2, 4), (1.4, 4.2, -5))):
        plank((x, y, .1), (3.3, 2.9, .22), (ST, STD, STL)[i % 3], .05, (0, 0, t))


MODELS = {"TempleGate": templegate, "TempleColumn": templecolumn}
