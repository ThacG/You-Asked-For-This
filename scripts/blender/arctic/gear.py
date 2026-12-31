"""The snowcat, the fire basket and the camp fire, the sledge, the belt, the pole, parcels and the rope fence."""
from snowkit import *  # noqa: F403

ORANGE, ORANGED = "aorange:coat", "aorangeD:coat"
RUBBER, GLASS = "arub:rubber", "awindow:shiny"


def side_shape(pts, x, t, m, b=.0):
    """An outline in (y, z), pulled along x with thickness t, its middle at x."""
    plate([(py, pz) for py, pz in pts], t, m, (x - t / 2, 0, 0), (90, 0, 90), b)


def track(x):
    """A crawler track: the belt around five wheels, with its bars."""
    path = []
    front, back, r = -4.2, 7.4, 1.9
    for i in range(9):
        a = math.radians(90 + i * 22.5)
        path.append((front + r * cos(a), 2.05 + r * sin(a)))
    for i in range(9):
        a = math.radians(270 + i * 22.5)
        path.append((back + r * cos(a), 2.05 + r * sin(a)))
    loop = []
    total = 0
    closed = path + [path[0]]
    for (y0, z0), (y1, z1) in zip(closed, closed[1:]):
        seg = math.hypot(y1 - y0, z1 - z0)
        steps = max(1, int(seg / .85 + .5))
        for k in range(steps):
            t = k / steps
            loop.append((y0 + (y1 - y0) * t, z0 + (z1 - z0) * t, math.atan2(z1 - z0, y1 - y0)))
    for y, z, a in loop:
        with at((x, y, z), (math.degrees(a), 0, 0)):
            block(0, 0, .0, 2.0, .62, .3, RUBBER)
    for y, z in ((front, 2.05), (-1.2, 1.55), (1.6, 1.55), (4.4, 1.55), (back, 2.05)):
        rr = 1.62 if y in (front, back) else 1.15
        lathe([(0, -.55), (rr * .6, -.55), (rr, -.4), (rr, .4), (rr * .6, .55), (0, .55)], [IRON, RUBBER, RUBBER, RUBBER, IRON], (x, y, z), (0, 90, 0), n=10)
        lathe([(0, -.75), (rr * .34, -.75), (rr * .34, .75), (0, .75)], STEEL, (x, y, z), (0, 90, 0), n=8)
    block(x - math.copysign(.6, x), 1.6, 2.1, .8, 11.4, .7, IRON)


def snow_cat():
    for s in (-1, 1):
        track(s * 4.2)
        # fender
        side_shape([(-5.4, 3.9), (-4.6, 4.5), (8.4, 4.5), (9.0, 3.9), (8.2, 4.15), (-4.4, 4.15)], s * 4.25, 2.35, IRON)
        pad(s * 4.25, 4.0, 4.5, 2.2, 7.4, .3, 70, 2 + int(s), sag=False)
    block(0, 1.8, 3.4, 6.4, 13.6, 1.8, IRON, .3)
    # engine hood in front of the cab
    side_shape([(-6.0, 4.0), (-5.8, 6.0), (-4.8, 6.7), (-1.6, 6.9), (-1.6, 4.0)], 0, 6.6, ORANGE, .28)
    for i in range(5):
        block(-1.6 + i * .8, -6.05, 5.0, .34, .2, 1.5, IRON)
    pad(0, -3.4, 6.8, 6.0, 3.0, .55, 110, 5, sag=False)
    for s in (-1, 1):                                            # headlights
        block(s * 2.55, -6.05, 5.35, 1.1, .34, .9, IRONL, .12)
        block(s * 2.55, -6.28, 5.35, .78, .16, .6, "g_warm")
    # the cab
    side_shape([(-1.6, 4.0), (-1.6, 6.9), (-.9, 9.3), (-.4, 9.75), (3.6, 9.75), (4.1, 9.2), (4.1, 4.0)], 0, 7.4, ORANGE, .3)
    for s in (-1, 1):
        side_shape([(-1.0, 6.9), (-.45, 8.95), (1.2, 8.95), (1.2, 6.9)], s * 3.72, .14, GLASS)
        side_shape([(1.65, 6.9), (1.65, 8.95), (3.5, 8.95), (3.5, 6.9)], s * 3.72, .14, GLASS)
        for y, z, d, h in ((1.43, 7.9, .3, 2.4), (1.4, 6.6, 5.3, .3), (1.2, 4.9, .16, 2.9), (2.9, 4.9, .16, 2.9), (2.05, 6.3, 1.8, .16)):
            block(s * 3.74, y, z, .16, d, h, IRON)
        block(s * 3.86, 2.6, 5.9, .14, .6, .2, STEEL)
        block(s * 3.9, -1.1, 8.4, .9, .16, .16, IRON)
        block(s * 4.4, -1.2, 8.3, .3, .34, 1.1, IRON, .08)
    with at((0, -1.3, 7.95), (-16, 0, 0)):                       # windscreen, leaning like the cab
        block(0, -.08, 0, 6.5, .14, 2.05, GLASS)
        for x in (-3.3, 0, 3.3):
            block(x, -.16, 0, .24, .14, 2.3, IRON)
        block(-1.4, -.2, -.7, 2.0, .08, .1, IRON, 0, (0, 24, 0))
    block(0, 4.18, 8.0, 5.6, .14, 1.8, GLASS)
    block(0, 1.5, 9.85, 7.8, 5.2, .35, ORANGED, .12)
    pad(0, 1.9, 9.9, 7.2, 4.2, .65, 180, 8, lumps=5)
    block(0, -.55, 10.15, 6.4, .5, .4, IRON)                     # lamp bar
    for x in (-2.55, -.85, .85, 2.55):
        block(x, -.75, 10.55, 1.0, .7, .75, IRON, .12)
        block(x, -1.14, 10.55, .7, .14, .52, "g_yellow")
    beam((-3.2, 3.6, 9.8), (-3.2, 4.1, 10.95), .14, IRON)
    block(2.6, 3.2, 10.35, .7, .7, .4, IRON)
    ico((2.6, 3.2, 10.65), (.36, .36, .36), "g_yellow", 1)
    # exhaust
    lathe([(.42, 0), (.42, 5.2), (.55, 5.3), (.55, 5.7), (0, 5.7)], IRONL, (-3.9, -1.9, 4.0), n=8)
    block(-3.6, -1.9, 7.0, .8, .25, .25, IRON)
    # the box at the back with its load
    block(0, 6.8, 5.1, 7.4, 4.6, 2.0, ORANGE, .28)
    arch = [(-3.7, 6.0), (-3.7, 7.6), (-3.0, 8.7), (-1.6, 9.25), (0, 9.4), (1.6, 9.25), (3.0, 8.7), (3.7, 7.6), (3.7, 6.0)]
    loft([[(x, y, z) for x, z in arch] for y in (4.55, 9.1)], "aorangeD:canvas", 50)          # a tarp over the load
    for y in (5.0, 6.8, 8.65):
        sweep([(x * 1.015, y, z + .05) for x, z in arch], .14, "awoodD:canvas", 4)
    for s in (-1, 1):
        block(s * 3.78, 6.8, 5.1, .2, 4.0, 1.4, ORANGED)
    pad(0, 6.8, 9.2, 4.6, 4.2, .75, 160, 9, sag=False)
    block(2.2, 9.2, 5.6, 1.7, .5, 1.3, "awood:planks", .1)
    # the blade
    prof = [(-8.0, .2), (-9.0, .25), (-8.5, 1.1), (-8.4, 2.2), (-8.6, 3.2), (-9.0, 3.9), (-8.55, 4.0), (-7.95, 3.1), (-7.8, 1.9), (-7.75, .7)]
    for x0, x1, turn in ((-5.4, -2.0, -6), (-2.0, 2.0, 0), (2.0, 5.4, 6)):
        dy0, dy1 = (.45 if x0 < -3 else 0), (.45 if x1 > 3 else 0)
        loft([[(x0, y + dy0, z) for y, z in prof], [(x1, y + dy1, z) for y, z in prof]], "agrey:coat", 35)
    block(0, -9.0, .35, 9.6, .4, .4, STEEL)
    for s in (-1, 1):
        beam((s * 2.6, -7.9, 1.9), (s * 3.0, -3.6, 2.6), .6, IRON)
        beam((s * 2.6, -7.9, 2.9), (s * 2.9, -5.6, 4.4), .36, STEEL)
        side_shape([(-9.1, .3), (-9.3, 4.0), (-8.3, 4.1), (-7.6, .4)], s * 5.35, .25, IRON)
    pad(0, -8.45, 3.95, 10.2, .7, .45, 90, 13, sag=False)
    drift(0, -8.4, 10.2, 2.0, .9, 130, 14)


def stones_ring(n, rx, ry, size, snowy=2, turn=.3, z=.0, seed=0):
    for i in range(n):
        a = turn + i * 2 * pi / n
        stone(rx * cos(a), ry * sin(a), z + size * .45, size * u(.9, 1.15), size * u(.8, 1.0), size * u(.62, .8), pick([ROCK, ROCKD, "astone:sett"]), math.degrees(a) + 90, 1, .16, seed + i)
        if snowy and i % snowy == 0:
            ico((rx * cos(a) * 1.03, ry * sin(a) * 1.03, z + size * 1.0), (size * .72, size * .62, size * .32), SNOW, 1, .14, 1, (0, 0, u(0, 90)), 75, seed=seed + i)


def iron_brazier():
    stones_ring(8, 1.34, 1.34, .66, 2, .2)
    for i in range(4):
        a = pi / 4 + i * pi / 2
        beam((1.45 * cos(a), 1.45 * sin(a), .2), (.98 * cos(a), .98 * sin(a), 2.0), .34, IRON)
        block(1.45 * cos(a), 1.45 * sin(a), .25, .5, .5, .3, IRON)
    lathe([(0, 1.85), (1.3, 1.85), (1.36, 2.12), (0, 2.12)], IRON, n=10)
    for i in range(10):
        a = i * pi / 5
        beam((1.28 * cos(a), 1.28 * sin(a), 1.95), (1.74 * cos(a), 1.74 * sin(a), 4.6), .24, IRON)
        block(1.76 * cos(a), 1.76 * sin(a), 4.82, .22, .22, .36, IRONL)
    for r, z, t in ((1.38, 2.45, .13), (1.56, 3.35, .11), (1.75, 4.55, .18)):
        torus((0, 0, z), r, t, IRONL, n=10, k=4)
    for i, (x, y) in enumerate(((0, 0), (.6, .35), (-.55, .4), (.1, -.65), (-.4, -.3))):
        stone(x, y, 2.45, .52, .52, .38, pick(["asoot:coat", "asoot:coat", "aember:coat"]), i * 50, 1, .2, i)
    for a, z in ((20, 2.85), (80, 3.1), (140, 3.3)):
        c, s = cos(math.radians(a)), sin(math.radians(a))
        log((-1.2 * c, -1.2 * s, z), (1.2 * c, 1.2 * s, z + .12), .27, "awoodD:beam", "asoot:coat", 6)


def camp_ring():
    stones_ring(10, 3.3, 3.3, 1.05, 3, .1, 0, 20)
    lathe([(0, .05), (3.0, .05), (3.1, .0)], "asoot:coat", n=12)
    for i in range(6):
        a = i * pi / 3 + .25
        log((2.5 * cos(a), 2.5 * sin(a), .35), (-.25 * cos(a), -.25 * sin(a), 2.55), .4, "awoodD:beam", "asoot:coat" if i % 2 else END, 6)
    for i in range(5):
        stone(u(-1.2, 1.2), u(-1.2, 1.2), .25, .4, .4, .25, "asoot:coat", i * 40, 1, .2, i)
    for s in (-1, 1):                                             # the log benches
        x = s * 6.6
        log((x, -4.3, 1.35), (x, 4.3, 1.35), .95, "awoodL:beam", END, 9)
        for y in (-2.6, 2.6):
            block(x, y, .32, 1.9, 1.0, .9, WOODD)
        pad(x, .2 * s, 2.1, 1.3, 7.0, .5, 80, 3 + int(s), sag=False)
        for y in (-3.9, 3.9):
            torus((x, y * 1.005 / 3.9 * 4.3, 1.35), .45, .045, WOODD, (90, 0, 0), n=8, k=3)
        drift(x + s * .2, -5.0, 2.6, 2.6, .55, 30, 30 + int(s))
        drift(x, 4.6, 2.4, 3.0, .5, 30, 33 + int(s))


def fur_sledge():
    for s in (-1, 1):
        x = s * 2.45
        pts = curve([(x, 6.2, .25), (x, 2.0, .25), (x, -3.6, .25), (x, -5.2, .6), (x, -5.9, 1.6), (x, -5.45, 2.45), (x, -4.7, 2.3)], 2)
        sweep(pts, .24, "awoodL:beam", 6, angle=40)
        sweep([(p[0], p[1], p[2] - .2) for p in pts[:-6]], .09, IRONL, 4)
        for y in (-3.2, 1.0, 5.0):
            beam((x, y, .3), (x * .9, y, 1.75), .3, "awood:beam")
        beam((x * .92, -4.4, 2.0), (x * .92, 5.6, 1.85), .34, "awoodL:beam")
        beam((x * .92, 5.0, 1.8), (x * .92, 6.1, 4.6), .3, "awoodL:beam")
        beam((x * .92, 2.8, 1.85), (x * .92, 5.75, 3.7), .26, "awood:beam")
        drift(x * .93, -4.4, 1.0, 2.6, .55, 28, 3 + int(s))
        drift(x * .93, 3.6, 1.0, 3.0, .35, 20, 6 + int(s))
    beam((-2.3, 6.1, 4.6), (2.3, 6.1, 4.6), .36, "awoodL:beam")
    beam((-2.3, -5.45, 2.4), (2.3, -5.45, 2.4), .24, "awood:beam")
    for y in (-3.2, 1.0, 5.0):
        block(0, y, 1.45, 4.6, .45, .28, WOODD)
    for x in (-1.5, -.5, .5, 1.5):
        block(x, .7, 1.75, .9, 9.6, .2, pick(["awood:planks", "awoodL:planks"]))
    # the load: a rolled fur and a red blanket, strapped down
    lathe([(0, -2.1), (.8, -2.1), (1.25, -1.9), (1.35, 0), (1.25, 1.9), (.8, 2.1), (0, 2.1)], "afur:fur", (0, -.9, 3.2), (0, 90, 0), n=9)
    for s in (-1, 1):
        for r, m in ((.9, "afurD:fur"), (.4, "afurD:fur")):
            torus((s * 2.1, -.9, 3.2), r, .1, m, (0, 90, 0), n=10, k=3)
    log((-2.2, 2.0, 2.65), (2.2, 2.0, 2.65), .75, "ablanket:cloth", "aredD:coat", 8)
    log((-1.7, 3.7, 2.5), (1.7, 3.7, 2.5), .6, "akraftD:canvas", "akraft:canvas", 8)
    for x in (-1.1, 1.1):
        torus((x, -.9, 3.2), 1.36, .1, "awoodD:beam", (0, 90, 0), n=10, k=3)
        torus((x, 2.0, 2.65), .78, .08, "arope:canvas", (0, 90, 0), n=10, k=3)
    ico((0, -1.0, 4.45), (1.5, .8, .16), SNOW, 1, .2, 1, angle=70)


def parcel_belt():
    for s in (-1, 1):
        x = s * 2.05
        block(x, 0, 2.45, .42, 16.6, .85, "agrey:coat")
        for k in range(3):
            lathe([(0, 0), (.34, 0), (.24, .14), (0, .14)], IRON, (s * 2.25, -4.4 + k * 4.4, 2.45), (0, s * 90, 0), n=8)
        for y in (-8.4, 8.4):
            block(x, y, 2.45, .65, 1.15, 1.4, "ayellow:coat", .2)
            lathe([(0, 0), (.3, 0), (.3, .24), (0, .24)], IRON, (s * 2.22, y, 2.55), (0, s * 90, 0), n=6)
        for y in (-7.2, 0, 7.2):
            block(x, y, 1.15, .55, .7, 2.3, "ayellow:coat", .12)
            block(x, y, .18, .85, 1.1, .36, IRON, .08)
    for y in (-7.2, 0, 7.2):
        block(0, y, 1.0, 4.1, .3, .3, IRON)
    for i in range(10):
        y = -8.2 + i * 1.82
        lathe([(0, 0), (.52, 0), (.52, 3.7), (0, 3.7)], [IRON, IRONL, IRON], (-1.85, y, 2.55), (0, 90, 0), n=8)
    block(0, 0, 2.55, 3.6, 16.0, .9, RUBBER)
    for i, (y, w, d, h, r, t) in enumerate(((-5.0, 2.7, 2.5, 1.75, "aribR:cloth", 6), (-.3, 2.3, 2.2, 1.45, "aribG:cloth", -10), (4.4, 3.0, 2.4, 1.55, "aribR:cloth", 14))):
        parcel(0, y, 3.05, w, d, h * .72, pick(["akraft:paper", "akraftD:paper"]), r, t, snowy=i == 2)
    for y, s in ((-7.2, -1), (-7.2, 1), (0, 1), (7.2, -1), (7.2, 1)):
        drift(s * 1.9, y, 1.2, 2.0, .42, 15, int(y + s * 3 + 20))


def striped_pole():
    n, rows, r = 10, 19, .6
    z0, z1 = .9, 11.9
    bm = bmesh.new()
    grid = [[bm.verts.new((r * cos(2 * pi * i / n + k * pi / n * 1.0), r * sin(2 * pi * i / n + k * pi / n * 1.0), z0 + (z1 - z0) * k / rows)) for i in range(n)] for k in range(rows + 1)]
    for k in range(rows):
        for i in range(n):
            j = (i + 1) % n
            f = bm.faces.new((grid[k][i], grid[k][j], grid[k + 1][j], grid[k + 1][i]))
            f.material_index = 0 if i % 5 < 3 else 1
    emit(bm, ["abred:shiny", "awhite:shiny"], 50)
    for z, m in ((z0, IRON), (z1, "agold:shiny")):
        lathe([(0, -.2), (.68, -.2), (.74, 0), (.68, .2), (0, .2)], m, (0, 0, z), n=10)
    lathe([(.3, 0), (.24, .6), (.45, .75)], "agold:shiny", (0, 0, z1), n=8)
    ico((0, 0, 13.0), .95, "agold:shiny", 2, 0, angle=80)
    lathe([(0, 0), (.98, 0), (.92, .5), (.6, .9), (0, .95)], CONC, n=10)
    ico((0, 0, 13.82), (.55, .55, .2), SNOW, 1, .1, 1, angle=75)
    for i in range(5):
        a = i * 2 * pi / 5 + .4
        ico((.55 * cos(a), .55 * sin(a), .55), (.42, .42, .36), SNOW, 1, .2, 1, angle=75, seed=i)


def parcel_stack():
    parcel(-1.0, .7, 0, 2.9, 2.8, 2.5, "akraft:paper", "aribR:cloth", 6)
    parcel(-.8, .9, 2.5, 2.4, 2.3, 2.1, "akraftD:paper", "aribR:cloth", -12, snowy=True)
    parcel(1.6, -.9, 0, 2.5, 2.2, 1.9, "akraftD:paper", "aribG:cloth", -14, snowy=True)
    parcel(-1.6, -1.45, 0, 2.0, 1.7, 1.4, "akraft:paper", "aribR:cloth", 18, snowy=True)
    parcel(2.15, 1.1, 0, 1.6, 1.8, 2.3, "akraft:paper", "arope:canvas", 8, False, True)
    ico((-.7, 1.0, 4.62), (.8, .5, .18), SNOW, 1, .2, 1, angle=70)
    for i, (x, y, w, d) in enumerate(((-1.9, -1.7, 2.0, 1.4), (.4, -1.8, 2.4, 1.2), (2.0, -.2, 1.8, 2.4), (-2.0, 1.2, 1.8, 2.2), (.6, 1.7, 2.8, 1.4))):
        drift(x, y, w, d, .45, 36, 40 + i)


def rope_fence():
    xs = (-4.35, 0, 4.35)
    for i, x in enumerate(xs):
        lathe([(0, 0), (.48, 0), (.42, 3.15), (.34, 3.3), (0, 3.3)], ["awood:beam", "awood:beam", END, END], (x, 0, 0), n=8)
        ico((x, 0, 3.4), (.52, .52, .36), SNOW, 1, .12, 1, angle=75, seed=i)
        for z in (2.55, 2.8):
            torus((x, 0, z), .47, .13, "arope:canvas", n=8, k=3)
        ico((x, 0, .25), (.74, .72, .34), SNOW, 1, .2, 1, angle=75, seed=i + 4)
    for a, b in zip(xs, xs[1:]):
        for dz, sag in ((2.55, .9),):
            pts = [(a + (b - a) * t, -.05, dz - sag * 4 * t * (1 - t)) for t in np.linspace(0, 1, 9)]
            sweep(pts, .17, "arope:canvas", 5)


MODELS = {"SnowCat": snow_cat, "IronBrazier": iron_brazier, "CampRing": camp_ring, "FurSledge": fur_sledge, "ParcelBelt": parcel_belt,
          "StripedPole": striped_pole, "ParcelStack": parcel_stack, "RopeFence": rope_fence}
