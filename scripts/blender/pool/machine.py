"""The wave machine: a brass boiler on a tiled base. Its flywheel and its bell are parts of their own."""
from poolkit import *  # noqa: F403


def xlathe(c, prof, m, n=24, angle=40, **k):
    """Spins (radius, x) points around an axis along x."""
    with at(c, (0, 90, 0)):
        lathe(prof, m, n=n, angle=angle, **k)


def wavemachine():
    # the base is lower where the wheel dips in
    tilebox(-10, 7.75, -4.5, 4.5, 0, 2.4, .8, bands("MRC"), miss=.02)
    tilebox(7.75, 10, -4.5, 4.5, 0, 1.6, .8, bands("MR"), sides="FBR", top="C")
    for x0, x1, y0, y1 in ((-10.08, 7.8, -4.58, -3.9), (-10.08, 7.8, 3.9, 4.58), (-10.08, -9.4, -3.9, 3.9)):
        box(((x0 + x1) / 2, (y0 + y1) / 2, 2.42), (x1 - x0, y1 - y0, .2), "ptC:ptile", .06, seg=1)
    tiles((-9.4, -3.9, 2.4), (1, 0, 0), (0, 1, 0), 21, 9, 17.1 / 21, 7.8 / 9, lambda j: "C", miss=.03, skip=lambda i, j: 5 < i < 16 and 1 < j < 7)
    # boiler
    C, R = (-.5, .4, 6.05), 3.35
    xlathe(C, [(0, -5.25), (1.3, -5.2), (2.5, -4.92), (R - .12, -4.45), (R, -4.1), (R, 4.1), (R - .12, 4.45), (2.5, 4.9), (0, 5.1)], [BR, BR, BRL, BRL, BR, BRL, BR, BRD], 32, 30)
    for x in (-4.1, -1.35, 1.4, 4.1):
        xlathe(C, [(R - .05, x - .3), (R + .13, x - .26), (R + .13, x + .26), (R - .05, x + .3)], BRD, 32, 30)
        for i in range(20):
            a = 2 * pi * i / 20
            if sin(a) < -.75:
                continue
            p = Vector((x + C[0], C[1] + cos(a) * (R + .12), C[2] + sin(a) * (R + .12)))
            n = Vector((0, cos(a), sin(a)))
            t = n.cross(Vector((1, 0, 0)))
            e = Vector((1, 0, 0))
            q = [p + (t * cos(k * 2 * pi / 5) + e * sin(k * 2 * pi / 5)) * .13 for k in range(5)]
            skin([((q[k], q[(k + 1) % 5], p + n * .11), n) for k in range(5)], BRL, 60)
    for x in (-3.3, 2.3):                                     # saddles
        yz([(-2.6, 2.4), (3.4, 2.4), (3.1, 3.1), (2.5, 3.9), (1.6, 3.05), (.4, 2.75), (-.8, 3.05), (-1.7, 3.9), (-2.3, 3.1)], x - .45, .9, COD, .08)
    # its left end: a round door with a handwheel
    with at((-5.72, .4, 6.05), (0, 0, -90)):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(2.05, -.35), (2.05, .0), (1.9, .14), (1.3, .2), (.5, .34), (0, .36)], [BRD, BRD, BR, BR, BRD], n=20, angle=35)
        for i in range(10):
            a = 2 * pi * (i + .5) / 10
            stud(cos(a) * 1.72, -.13, sin(a) * 1.72, .14, BRL, 6)
        with at((0, -.34, 0)):
            handwheel(.85, .11, CO, 5)
        for z in (-.8, .8):
            box((-2.05, -.02, z), (.8, .22, .36), BRD, .05, seg=1)
    # chimney with its cap, and the dome
    lathe([(1.0, 9.0), (1.0, 9.5), (.72, 9.62), (.72, 10.5), (1.05, 10.55), (1.05, 10.95), (.85, 11.15), (.3, 11.3), (0, 11.32)], [BRD, BRD, BR, BRL, BRD, BRD, BR, BR], (-.5, .4, 0), n=16, angle=35)
    for i in range(6):
        a = 2 * pi * i / 6
        bulb((-.5 + cos(a) * .86, .4 + sin(a) * .86, 9.56), .1, BRL)
    # bell post, and the gallows pipe over to the bell
    flange((-7.6, 1, 2.45), 1.15, .35, BRD, n=14, bolts=8, bm_=BRL)
    pipe([(-7.6, 1, 2.5), (-7.6, 1, 13.45), (-7.6, -1.8, 13.45), (-7.6, -1.8, 12.5)], .42, COP, 1.15, 10, 4)
    for z in (4.6, 10.4):
        lathe([(.42, z - .4), (.68, z - .36), (.68, z + .36), (.42, z + .4)], BRD, (-7.6, 1, 0), n=12, angle=35)
    lathe([(.36, 12.4), (.58, 12.45), (.58, 12.85), (.4, 12.95)], BRD, (-7.6, -1.8, 0), n=12, angle=35)
    pipe([(-5.2, .9, 7.4), (-6.2, 1, 7.4), (-7.6, 1, 7.4)], .36, COP, .2, 8)
    xlathe((-6.3, 1, 7.4), [(.36, -.32), (.56, -.3), (.56, .3), (.36, .32)], BRD, 10, 35)
    # big pipe that leaves to the front left and dives into the floor
    pipe([(-7.6, 1, 5.3), (-9.15, 1, 5.3), (-9.15, 1, 2.3)], .52, COP, .8, 10, 4)
    flange((-9.15, 1, 2.4), .85, .28, BRD, n=12)
    xlathe((-8.35, 1, 5.3), [(.52, -.14), (.74, -.12), (.74, .12), (.52, .14)], BRD, 12, 35)
    # steam pipe over the top to the cylinder on the right
    pipe([(1.9, .4, 9.0), (1.9, .4, 12.6), (6.6, .4, 12.6), (6.6, .4, 9.7)], .46, COP, .95, 10, 4)
    flange((1.9, .4, 9.15), .85, .28, BRD, n=12, bolts=6, bm_=BRL)
    for p, rot in (((1.9, .4, 11.1), (0, 0, 0)), ((4.3, .4, 12.6), (0, 90, 0)), ((6.6, .4, 11.1), (0, 0, 0))):
        with at(p, rot):
            lathe([(.46, -.22), (.7, -.2), (.7, .2), (.46, .22)], BRD, n=12, angle=35)
    # bearing of the wheel: a cast stand on both sides of the shaft
    for s in SIDES:
        pts = [(s * 2.2, 2.4), (s * 1.3, 2.4), (s * .62, 5.6), (s * .62, 7.2), (s * 1.05, 7.2), (s * 1.15, 5.7)]
        yz(pts if s > 0 else pts[::-1], 6.55, 1.0, CO, .08)
    box((7.05, 0, 2.62), (1.5, 5.0, .44), COD, .08, seg=1)
    xlathe((7.0, 0, 6.4), [(0, -.75), (1.15, -.7), (1.3, -.55), (1.3, .55), (1.15, .7), (.5, .72)], [BRD, BRD, BR, BRD, BRD], 18, 35)
    for i in range(6):
        a = 2 * pi * i / 6
        with at((7.72, 0, 6.4), (0, 0, 90)):
            stud(cos(a) * .88, 0, sin(a) * .88, .12, BRL, 6)
    bar((4.2, 0, 6.4), (9.3, 0, 6.4), .62, CH)
    lathe([(.9, 7.5), (.9, 9.6), (.74, 9.8), (.5, 9.85)], [COP, BRD, BRD], (6.6, .4, 0), n=14, angle=35)
    # front: gauge, pump box, valves
    F0 = -2.98
    with at((.9, F0 - .18, 7.4), (-14, 0, 0)):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(.95, -.5), (.95, .2), (.82, .3), (.74, .2)], [BRD, BR, BRD], n=18, angle=35)
            lathe([(.75, .2), (0, .2)], "ptC3:pglossy", n=18)
        for i in range(9):
            a = rad(-40 + 32.5 * i)
            p = Vector((-cos(a) * .6, -.215, sin(a) * .6))
            bar(p * 1, p + Vector((cos(a) * .13, 0, -sin(a) * .13)), .05 if i < 6 else .09, DK if i < 6 else CO)
        bar((0, -.26, 0), (.33, -.26, .38), .07, CO)
        bulb((0, -.25, 0), .09, BRD)
    box((-2.3, -3.25, 4.0), (2.6, 1.5, 2.2), BRD, .12, seg=1)
    box((-2.3, -4.02, 4.0), (2.1, .12, 1.7), BR, .05, seg=1)
    for x in (-3.15, -1.45):
        for z in (3.35, 4.65):
            stud(x, -4.07, z, .11, BRL, 6)
    for k in range(4):                                        # a wave on the plate instead of words
        x = -2.95 + k * .33
        sweep([(x, -4.1, 3.9), (x + .09, -4.1, 4.15), (x + .24, -4.1, 4.12), (x + .33, -4.1, 3.9)], .05, CO, 4)
    box((-2.3, -3.3, 2.7), (1.9, 1.2, .6), COD, .05, seg=1)
    pipe([(-3.5, -3.3, 4.4), (-4.7, -3.3, 4.4), (-4.7, -2.4, 4.4)], .2, COP, .4, 7)
    with at((-4.75, -3.5, 4.4)):
        handwheel(.72, .1, CO, 5)
    pipe([(-1.1, -3.3, 3.6), (1.4, -3.3, 3.6), (1.4, -3.3, 5.1), (1.4, -2.6, 5.1)], .2, COP, .45, 7)
    with at((.4, -3.35, 3.6)):
        lathe([(.2, -.34), (.34, -.3), (.34, .3), (.2, .34)], BRD, rot=(0, 90, 0), n=8, angle=35)
        with at((0, 0, .2), (-90, 0, 0)):
            handwheel(.45, .07, CO, 4)
    for x in (3.2, 3.9):                                      # two levers
        bar((x, -3.3, 2.5), (x, -3.75 + (x - 3.2) * .9, 4.6), .13, CH)
        bulb((x, -3.78 + (x - 3.2) * .93, 4.72), .2, CO)
    box((3.55, -3.35, 2.75), (1.5, .8, .6), BRD, .07, seg=1)
    # the back: the intake that sucks the water in
    with at((-.5, 3.75, 5.6), (0, 0, 180)):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(1.5, -.5), (1.5, .35), (1.3, .5), (1.2, .3)], [COP, BRD, BRD], n=16, angle=35)
            lathe([(1.22, .28), (0, .28)], DK, n=16)
        for i in range(-2, 3):
            h = math.sqrt(1.2 ** 2 - (i * .42) ** 2)
            plank((i * .42, -.4, 0), (.14, .12, 2 * h), BRD, 0)


def wavewheel():
    """Turns around x, its origin is its middle."""
    R, w = 4.4, .8
    with at((0, 0, 0), (0, 90, 0)):
        lathe([(R - .95, -w * .5), (R - .9, -w * .85), (R - .2, -w), (R, -w * .8), (R, w * .8), (R - .2, w), (R - .9, w * .85), (R - .95, w * .5), (R - .95, -w * .5)], [COD, CO, COL, CO, COL, CO, COD, COD], n=40, angle=35)
        lathe([(0, -.95), (.55, -.92), (.72, -.75), (1.15, -.62), (1.25, -.45), (1.25, .45), (1.15, .62), (.72, .75), (.55, .92), (0, .95)], [BR, BRD, BRD, CO, CO, CO, BRD, BRD, BR], n=20, angle=35)
        for i in range(6):
            a = 2 * pi * i / 6
            d, n = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
            rows = []
            for r, h, t in ((1.1, .62, .5), (1.5, .46, .44), (R - 1.25, .34, .4), (R - .85, .5, .5)):
                rows.append([d * r + n * x * h + Vector((0, 0, z * t)) for x, z in ((1, -.55), (1, .55), (.55, 1), (-.55, 1), (-1, .55), (-1, -.55), (-.55, -1), (.55, -1))])
            loft(rows, CO, 40)
        for i in range(12):
            a = 2 * pi * (i + .5) / 12
            for s in SIDES:
                with at((cos(a) * (R - .55), sin(a) * (R - .55), s * w * .9), (0 if s > 0 else 180, 0, 0)):
                    lathe([(.15, 0), (.12, .09), (0, .12)], BRD, n=6, angle=50)
    with at((0, 0, 0), (0, 90, 0)):
        for s in SIDES:
            for i in range(5):
                a = 2 * pi * i / 5
                bulb((cos(a) * .92, sin(a) * .92, s * .68), .1, BRL)


def wavebell():
    """Hangs from its origin and swings."""
    lathe([(0, 0), (.16, 0), (.16, -.5), (.34, -.55), (.4, -.75), (.3, -.85)][::-1], BR, n=12, angle=40)
    out = [(.32, -.8), (.55, -.92), (.66, -1.15), (.7, -1.7), (.78, -2.2), (.95, -2.62), (1.17, -2.9), (1.2, -3.02), (1.1, -3.06)]
    lathe(out[::-1], [REDD, RED, RED, RED, RED, RED, RED, RED], n=24, angle=40)
    lathe([(1.1, -3.06), (.98, -2.8), (.72, -2.3), (.6, -1.3), (0, -1.1)], REDD, n=24, angle=50, inside=True)
    lathe([(.69, -1.32), (.75, -1.36), (.74, -1.48), (.7, -1.5)][::-1], BRD, n=24, angle=40)
    bar((0, 0, -1.1), (0, 0, -2.9), .12, BRD)
    lathe([(0, -3.35), (.2, -3.28), (.27, -3.08), (.18, -2.88), (0, -2.84)], BRD, n=10, angle=60)


MODELS = {"WaveMachine": wavemachine, "WaveWheel": wavewheel, "WaveBell": wavebell}
