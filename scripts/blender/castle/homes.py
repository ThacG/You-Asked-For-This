"""The chapel and the kitchen (safe houses with one narrow door), the stable and the smithy."""
from stonework import *  # noqa: F403

SMOKE = "tvan:coat"


def arched_door(y, w=6, h=8.5, rise=2.6, leaves_open=True):
    """The one door of a safe house: a free opening w by h, a wooden head in the arch above, the leaf or leaves standing open."""
    voussoirs(w, h, rise, 1.2, .9, 7, y)
    plate([(w / 2 * cos(pi * i / 10), h + rise * sin(pi * i / 10)) for i in range(11)], .4, WOODD, (0, y + .9, 0), (90, 0, 0), 0)
    block(0, y + .2, h + .25, w, .6, .5, IRON)
    for s in (-1, 1):
        for i in range(4):
            dressed(s * (w / 2 + .55 + .15 * (i % 2)), y, (i + .5) * h / 4, 1.1 + .3 * (i % 2), h / 4 - .1, .5)
        if not leaves_open:
            continue
        x = s * (w / 2 + 2.9)
        for i in range(3):
            block(x + s * (i - 1) * .98, y - .65, h / 2 - .05, .94, .4, h - .1, pick([WOOD, WOODD, "kwood:beam"]), .08)
        for z in (1.8, h - 1.8):
            block(x - s * .3, y - .9, z, 2.9, .2, .45, IRON)
        torus((x + s * .7, y - .95, h * .48), .38, .09, IRONL, (90, 0, 0), n=10, k=4)


def room_floor(a, b, h=16):
    block(0, 0, .02, 2 * a + .6, 2 * b + .6, .04, MORTAR)
    for i in range(int(a // 3)):
        n = int(a // 3)
        for j in range(int(b // 3)):
            m = int(b // 3)
            block(-a + (i + .5) * 2 * a / n, -b + (j + .5) * 2 * b / m, .08, 2 * a / n - .2, 2 * b / m - .2, .1, pick(STONES))


def ceiling(a, b, z=16.45, n=4):
    block(0, 0, z, 2 * a + 1, 2 * b + 1, .5, "kwood:planks")
    for i in range(n):
        block(0, -b + (i + .5) * 2 * b / n, z - .55, 2 * a + .6, .9, .7, WOOD, .12)


def bench(x, y, w=8):
    block(x, y, 2.0, w, 1.7, .45, WOODL)
    block(x, y - .75, 3.4, w, .35, 1.1, WOODL)
    for s in (-1, 1):
        block(x + s * (w / 2 - .3), y, 1.05, .5, 1.7, 2.1, WOODD)
        block(x + s * (w / 2 - .3), y - .75, 2.9, .5, .4, 2.0, WOODD)


def candle(x, y, z):
    cyl((x, y, z + .55), .2, 1.1, "tcream:coat", b=0, n=6)
    lathe([(0, 0), (.18, .25), (0, .7)], FIRE, (x, y, z + 1.1), n=5)


def gable(w, z0, z1, depth=1.0, h=2.2, stone_w=4.4):
    """A gable wall on the plane y=0, from the eave z0 to the ridge z1."""
    def top(x):
        return z1 - abs(x) / (w / 2) * (z1 - z0)
    plate([(-w / 2, z0), (w / 2, z0), (0, z1)], depth, MORTAR, (0, depth, 0), (90, 0, 0), 0)
    rows = round((z1 - z0) / h)
    for i in range(rows):
        a, b = z0 + i * (z1 - z0) / rows, z0 + (i + 1) * (z1 - z0) / rows
        half = (w / 2) * (z1 - (a + b) / 2) / (z1 - z0) - .15
        n = max(1, round(2 * half / stone_w))
        cuts = [-half] + [-half + 2 * half * (k + (.3 if i % 2 else 0)) / n for k in range(1, n)] + [half]
        for l, r in zip(cuts, cuts[1:]):
            stone(l, r, a, b)


def chapel():
    A, B = 14.2, 19.0
    # front with the door, back, sides with three tall windows
    for side, w, holes in ((0, 2 * A, [(-3, 3, 0, 9.6), (-2, 2, 9.6, 11)]), (2, 2 * A, ()), (1, 2 * B, ()), (3, 2 * B, ())):
        with face(side, 2 * A, 2 * B):
            courses(-w / 2, w / 2, 0, 16.2, 4.05, 8, holes, 1.15 if side % 2 == 0 else 1.2)
            for l, r in (((-w / 2, -4.2), (4.2, w / 2)) if side == 0 else ((-w / 2, w / 2),)):
                block((l + r) / 2, -.35, .8, r - l, .75, 1.6, DARK, .25)
    for sx in (-1, 1):
        for sy in (-1, 1):
            quoins(sx * A, sy * B, 1.6, 16, sx, sy, 3.6, 3.4, 2.2, .4)
            # buttresses, two steps with sloped caps
            for dx, dy, w, d in ((sx * (A + .7), sy * (B - 2.2), 2.2, 2.6), (sx * (A - 2.2), sy * (B + .9), 2.6, 2.3)):
                block(dx, dy, 4.0, w, d, 8, pick(STONES), .35 if dy < 0 else 0)
                block(dx - (sx * .35 if w < d else 0), dy - (sy * .3 if d < w else 0), 10.2, w * .75, d * .75, 4.6, pick(STONES))
                block(dx, dy, 8.15, w + .2, d + .2, .5, "kstoneC:sett")
    for s in (1, 3):
        with face(s, 2 * A, 2 * B):
            for x in (-9, 0, 9):
                window(x, 5, 2.6, 8, bars=True)
    with face(2, 2 * A, 2 * B):
        window(0, 6, 3.4, 8.5)
        gable(2 * A, 16.2, 28.4)
        window(0, 18.5, 2.4, 4.4, bars=False)
    with face(0, 2 * A, 2 * B):
        gable(2 * A, 16.2, 28.4)
        arched_door(0, 6, 8.5, 2.8)
        for s in (-1, 1):
            window(s * 10.4, 5.5, 2.0, 5.5, bars=False)
        # the rose window
        with at((0, -.35, 19)):
            cyl((0, -.05, 0), 3.0, .2, FIRE, (90, 0, 0), 0, 20)
            torus((0, -.15, 0), 3.25, .55, "kstoneC:sett", (90, 0, 0), n=20, k=4)
            torus((0, -.2, 0), 1.05, .22, BLUE, (90, 0, 0), n=12, k=4)
            for i in range(8):
                a = i * pi / 4
                bar((cos(a) * 1.0, -.2, sin(a) * 1.0), (cos(a) * 2.9, -.2, sin(a) * 2.9), .28, BLUE)
                if i % 2 == 0:
                    torus((cos(a + pi / 8) * 2.05, -.2, sin(a + pi / 8) * 2.05), .55, .13, BLUE, (90, 0, 0), n=6, k=3)
    ivy(-12, .5, 14, -B, 26, 1.7, 1.2)
    with face(1, 2 * A, 2 * B):
        ivy(-4.5, .5, 9, 0, 10, 1.3, 1.2)
    # the roof
    gable_roof(31, 2 * B + 1.6, 15.6, 29.0, 6, 0, 3.9, "y")
    # the bell gable over the front
    y = -B + .3
    block(0, y, 29.0, 7.4, 2.0, 1.2, "kstoneC:sett", .25)
    for s in (-1, 1):
        for i in range(3):
            block(s * 2.55, y, 30.3 + i * 1.35, 1.6, 1.7, 1.3, pick(STONES), .25)
        with at((0, y + .85, 0)):
            pass
    voussoirs(3.5, 33.6, 1.75, 1.1, 1.7, 7, y + .65)
    for s in (-1, 1):
        bar((s * 3.7, y, 33.4), (0, y, 35.3), .65, "kslate:slate", 2.2)
    bar((-2.2, y, 33.4), (2.2, y, 33.4), .35, WOODD)
    lathe([(0, 2.2), (.55, 2.15), (.85, 1.3), (1.0, .5), (1.45, 0), (1.2, 0), (0, .3)], "tgold:metal", (0, y, 30.8), n=12)
    ico((0, y, 30.8), .3, IRON, 1)
    block(0, y, 36.7, .75, .75, 2.6, "kstoneC:sett")
    block(0, y, 37.0, 2.2, .75, .75, "kstoneC:sett")
    # inside
    room_floor(13, 18)
    ceiling(13, 18)
    plate([(-2.2, -18), (2.2, -18), (2.2, 10), (-2.2, 10)], .06, "kred:cloth", (0, 0, .13), b=0)
    for y in (-8, -1, 6):
        for s in (-1, 1):
            bench(s * 7, y)
    block(0, 14.5, .5, 14, 5, 1.0, "kstoneC:sett", .2)
    block(0, 15.2, 2.4, 7, 2.2, 2.9, WOODD, .2)
    block(0, 15.1, 3.95, 7.8, 2.7, .3, "tcream:cloth")
    block(0, 14.0, 3.0, 2, .1, 2.0, GOLD)
    for x in (-2.8, 2.8):
        candle(x, 15.2, 4.1)
    block(0, 17.7, 8.5, .6, .5, 5, WOOD, .1)
    block(0, 17.7, 9.6, 2.8, .5, .6, WOOD, .1)
    with at((0, 17.9, 0)):
        for s in (-1, 1):
            banner(s * 8.5, 14.5, 3.4, 8, 0)
    for x, y in ((-12.5, -20), (8.5, -20), (-15, 8), (15, -6), (-9, 20.1)):
        tuft(x, y, 1.1)


def cauldron(x, y, z, r=1.8, fire=True, skin="kiron:coat"):
    lathe([(0, 0), (r * .65, .15), (r, r * .6), (r * .96, r * 1.0), (r * .76, r * 1.28), (r * .9, r * 1.42), (r * .74, r * 1.45), (r * .7, r * 1.25), (0, r * 1.25)],
          skin, (x, y, z), n=10)
    cyl((x, y, z + r * 1.28), r * .72, .1, "tleafL:ceramic", b=0, n=10)
    for i in range(5):
        a = i * 1.3
        ico((x + cos(a) * r * .35, y + sin(a) * r * .35, z + r * 1.34), r * .16, "tgreenL:ceramic", 1)
    for s in (-1, 1):
        torus((x + s * r * .95, y, z + r * 1.1), r * .22, .11, IRONL, (90, 0, 0), n=6, k=3)


def logs(x, y, w, rows, r=.62, d=2.6, z=0.):
    for i in range(rows):
        n = int(w / (r * 2)) - (i % 2)
        for j in range(n):
            cx = x - w / 2 + r + j * r * 2 + (i % 2) * r
            cyl((cx, y, z + r + i * r * 1.75), r * .98, d + u(-.3, .2), "kwood:beam", (90, 0, 0), 0, 6)
            cyl((cx, y - d / 2 - .12, z + r + i * r * 1.75), r * .7, .12, "kwoodL:beam", (90, 0, 0), 0, 6)


def kitchen():
    A, B = 19.0, 19.0
    front = [(-3, 3, 0, 9.6), (-2, 2, 9.6, 10.9)]
    for side, holes in ((0, front), (1, ()), (2, ()), (3, ())):
        with face(side, 2 * A, 2 * B):
            courses(-19, 19, 0, 16.2, 4.05, 9, holes, 1.1)
            for l, r in (((-19, -4.2), (4.2, 19)) if side == 0 else ((-19, 19),)):
                block((l + r) / 2, -.3, .75, r - l, .65, 1.5, DARK, .22)
    for sx in (-1, 1):
        for sy in (-1, 1):
            quoins(sx * A, sy * B, 1.5, 16, sx, sy, 3.6, 3.6, 2.4, .4)
    # roof with the ridge from side to side, gables left and right
    gable_roof(39.6, 40.4, 15.6, 25.0, 5, 0, 5.4, "x")
    for side in (1, 3):
        with face(side, 2 * A - .4, 2 * B):
            gable(38, 16.2, 24.7, .9, 2.8, 7.0)
            window(0, 17.4, 2.6, 3.8, bars=False, sill=False)
    for side in (1, 3):
        with face(side, 2 * A, 2 * B):
            window(-6, 5.5, 3.4, 5.6, bars=False, sill=side == 1)
    with face(2, 2 * A, 2 * B):
        slit(0, 7, 3.6)
    with face(0, 2 * A, 2 * B):
        arched_door(0, 6, 8.5, 2.6, leaves_open=False)
        # the leaf stands open against the wall beside the window
        for i in range(2):
            block(-4.9 - i * .98, -.55, 4.2, .94, .4, 8.3, pick([WOOD, WOODD]), .08)
        for z in (1.8, 6.6):
            block(-5.4, -.8, z, 2.0, .2, .45, IRON)
        window(-12, 5.4, 4.4, 5.2)
        # herbs that hang under the eave
        bar((-18, -.9, 14.6), (-7, -.9, 14.6), .3, WOODD)
        for i in range(4):
            x = -16.4 + i * 2.8
            block(x, -.9, 13.9, .08, .08, 1.3, WOODD)
            for k in range(3):
                leaf((x + u(-.25, .25), -.95 + u(-.2, .2), 13.3 - k * .5), (u(-1, 1), u(-1, .2), -1.6), u(.8, 1.0), pick(GREEN))
    # the table with bowls of vegetables and a sack
    block(-11.5, -20.0, 3.0, 9.5, 2.0, .45, WOODL, .14)
    for x in (-15.6, -7.4):
        for y in (-20.7, -19.4):
            block(x, y, 1.4, .5, .5, 2.8, WOODD, .1)
    for x, m, n in ((-14.5, "tred:coat", 5), (-11.4, "tleafL:leaf", 4), (-8.6, "tamber:food", 5)):
        lathe([(.65, 0), (1.15, .75), (.95, .75), (0, .5)], "tclay:ceramic", (x, -20, 3.22), n=10)
        for i in range(n):
            ico((x + cos(i * 2.1) * .5, -20 + sin(i * 2.1) * .4, 3.95 + .28 * (i == 0)), .46 if m != "tleafL:leaf" else .56, m, 1)
    ico((-17.6, -19.8, 1.2), (1.2, 1.1, 1.3), "tstone:canvas", 2, .12, 1.3, angle=50)
    cyl((-17.6, -19.8, 2.65), .42, .5, "tstone:canvas", b=0, n=6, r2=.65)
    # the open hearth at the front, with the pot over the fire, under a small roof of its own
    with face(0, 2 * A, 2 * B):
        for s in (-1, 1):
            for i in range(4):
                dressed(11.5 + s * 4.3, 0, 1.2 + i * 2.1, 2.0 + .4 * (i % 2), 2.0, 1.1)
        with at((11.5, 0, 0)):
            voussoirs(6.6, 8.4, 2.6, 1.4, 1.2, 5)
            plate([(-3.3, 0), (3.3, 0), (3.3, 8.4)] + [(3.3 * cos(pi * i / 8), 8.4 + 2.6 * sin(pi * i / 8)) for i in range(1, 8)] + [(-3.3, 8.4)], .3, "tbrickD:bricks", (0, -.36, 0), (90, 0, 0), 0)
            plate([(-2.6, 0), (2.6, 0), (3.0, 2.8), (2.0, 4.4), (1.8, 3.4), (.7, 6.4), (-.1, 4.6), (-1.3, 5.8), (-1.9, 3.5), (-2.9, 3.0)], .12, FIRE, (0, -.68, 0), (90, 0, 0), 0)
    for i in range(7):
        a = pi * (1 + i / 6)
        rock(11.5 + 2.6 * cos(a), -19.2 + 1.5 * sin(a), .5, 1.25)
    for x, s in ((10.6, 1.0), (12.2, 1.2), (11.4, 1.3)):
        flame(x, -19.8, .3, s)
    bar((9.6, -20.6, .5), (13.4, -19.6, .6), .6, WOODD)
    bar((8.4, -20.1, 7.8), (14.6, -20.1, 7.8), .3, IRON)
    for x in (8.5, 14.5):
        bar((x, -20.1, 0), (x, -20.1, 8.0), .35, IRON)
    cauldron(11.5, -19.45, 2.3, 2.0, skin="kiron:ironwork")
    for s in (-1, 1):
        bar((11.5 + s * 1.7, -20.0, 4.4), (11.5, -20.1, 7.7), .14, IRONL)
    for x in (5.2, 17.8):
        block(x, -20.3, 6.2, 1.2, 1.2, 12.4, WOOD, .18)
        bar((x, -20.3, 9.4), (x, -19.0, 11.6), .7, WOOD)
        bar((x, -20.3, 9.0), (x + (3 if x < 11 else -3), -20.3, 11.9), .7, WOOD)
    block(11.5, -20.3, 12.2, 14.0, 1.2, 1.2, WOOD, .18)
    tiles((4.4, -20.75, 12.3), (18.8, -20.75, 12.3), (18.8, -19.2, 15.0), (4.4, -19.2, 15.0), 2, 3.0)
    # logs and a lean-to at the right end
    with at((20.5, 4, 0), (0, 0, 90)):
        logs(0, 0, 12, 2, 1.0, 2.4)
    block(21.2, -2.6, 3.4, .7, .7, 6.8, WOOD, .1)
    block(21.2, 10.6, 3.4, .7, .7, 6.8, WOOD, .1)
    tiles((21.7, -3.4, 6.6), (21.7, 11.4, 6.6), (19.2, 11.4, 9.4), (19.2, -3.4, 9.4), 2, 3.6)
    logs(17.6, -20.0, 2.6, 2, .65, 1.6)
    with at((-20.3, -6, 0)):
        barrel(0, 0, 0, 1.6, 3.6)
            # chimney and smoke
    block(12, 7, 21.6, 4.6, 4.0, 5.8, MORTAR)
    with at((12, 7, 0)):
        for side in range(4):
            with face(side, 4.6 if side % 2 == 0 else 4.0, 4.0 if side % 2 == 0 else 4.6):
                courses(*((-2.3, 2.3) if side % 2 == 0 else (-2.0, 2.0)), 19.6, 24.4, 2.4, 3.0, (), 0, out=.22)
        block(0, 0, 24.6, 5.8, 5.2, .6, "kstoneC:sett", .2)
    for x, y, z, r in ((12.1, 7, 25.2, .6), (12.7, 7.1, 26.1, .85), (14.0, 7.3, 26.8, 1.15)):
        ico((x, y, z), r, SMOKE, 2, .12, 1.2, angle=60)
    ivy(-17, .5, 12, -B, 20, 1.5, 1.3)
    # inside: the pot on its hearth at the back, a table, shelves
    block(0, 0, .06, 36.6, 36.6, .12, DARK)
    ceiling(18, 18)
    for i in range(8):
        a = i / 8 * 2 * pi
        rock(3.6 * cos(a), 12 + 3.6 * sin(a), .55, 1.6)
    for x, y, s in ((-1, 12, 1.4), (1.2, 12.4, 1.7), (0, 10.8, 1.2)):
        flame(x * 1.6, y + (y - 12) * .6, .2, s)
    cauldron(0, 12, 1.6, 2.8)
    for s in (-1, 1):
        bar((s * 4.4, 12, .1), (s * 3.9, 12, 9.2), .4, IRON)
        bar((s * 2.7, 12, 4.8), (s * .2, 12, 9.0), .16, IRONL)
    bar((-4.2, 12, 9.1), (4.2, 12, 9.1), .35, IRON)
    block(-11, 0, 3.0, 6, 14, .5, WOODL)
    for x in (-13.4, -8.6):
        for y in (-6, 6):
            block(x, y, 1.4, .7, .7, 2.8, WOODD)
    for y, m in ((0, "tbread:food"),):
        lathe([(.7, 0), (1.3, .7), (1.1, .7), (0, .45)], "tclay:ceramic", (-11, y, 3.25), n=10)
        for i in range(4):
            block(-11 + cos(i * 1.6) * .55, y + sin(i * 1.6) * .5, 3.95, .7, .7, .5, m)
    block(17.2, 2, 7.5, 1.7, 16, .4, WOOD)
    for i in range(2):
        lathe([(0, 0), (.6, 0), (.75, .9), (.4, 1.5), (0, 1.6)], "tclay:ceramic", (17.2, -3.5 + i * 5, 7.7), n=6)
    barrel(14.5, 15, 0, 1.8, 4.2)
    for x, y in ((-20.6, -20.3), (20.6, -20), (20.8, 16), (-8, 20.3)):
        tuft(x, y, 1.0)


def horse(x, coat, mane, turn=30):
    """A friendly horse that looks over its half door, the head turned so that its long face shows."""
    with at((x, 0, 0)):
        ico((0, 2.6, 4.4), (1.9, 3.0, 2.0), coat, 2)
        for s in (-1, 1):
            for y in (.8, 4.4):
                sweep([(s * 1.1, y, 3.6), (s * 1.15, y, .1)], [.65, .42], coat, 6)
        sweep([(0, .8, 4.8), (0, -1.0, 6.6), (0, -2.3, 8.3), (0, -3.0, 9.6)], [1.6, 1.2, 1.0, .9], coat, 9)
        with at((0, -3.2, 9.8), (0, 0, turn)):
            with at((0, 0, 0), (38, 0, 0), 1.18):
                ico((0, -.3, 0), (.9, 1.2, 1.0), coat, 2)
                sweep([(0, -.8, -.05), (0, -2.0, -.2), (0, -3.0, -.3)], [.82, .6, .56], coat, 9)
                ico((0, -3.05, -.32), (.62, .5, .55), "tstoneD:fur", 2)
                for s in (-1, 1):
                    lathe([(.3, 0), (.24, .6), (0, 1.2)], coat, (s * .5, .35, .7), (0, s * 14, 0), n=6)
                    ico((s * .84, -.75, .25), .25, "tblack:coat", 2)
                    ico((s * 1.0, -.86, .36), .08, "twhite:coat", 1)
                    ico((s * .3, -3.45, -.22), .13, "tblack:coat", 1)
                for i in range(3):
                    ico((0, .1 - i * .5, 1.0 - i * .08), (.3, .55, .45), mane, 1, .2, 1.5)
        for i in range(6):
            t = i / 5
            ico((0, 1.1 - 3.4 * t, 6.8 + 3.2 * t), (.4, .75, .95), mane, 1, .25, 1.5, (32, 0, 0))


def lantern(x, y, z):
    block(x, y, z + 1.15, .9, .9, .25, IRON)
    block(x, y, z + .55, .62, .62, .95, FIRE)
    for sx in (-1, 1):
        for sy in (-1, 1):
            block(x + sx * .36, y + sy * .36, z + .55, .14, .14, 1.0, IRON)
    block(x, y, z, .85, .85, .2, IRON)
    cyl((x, y, z + 1.45), .12, .4, IRON, b=0, n=5)


def stable():
    # back wall: stone below, planks above
    with at((0, 6.2, 0)):
        courses(-18, 18, 0, 6.2, 2.05, 5.2, (), 2.0)
        plankfill(-18, 18, 6.2, 14.2, .9, 1.4, 2.4)
    with at((0, 8.7, 0), (0, 0, 180)):
        courses(-18, 18, 0, 6.2, 2.05, 5.2, (), 0)
    block(0, 7.5, 6.3, 36, 2.8, .4, WOOD, .1)
    for s in (-1, 1):                                    # side walls
        for side in (-1, 1):
            with at((s * 16.8 + side * .85, 0, 0), (0, 0, 90 * side)):
                courses(-8, 8, 0, 4.2, 2.1, 4.0, (), 0)
        block(s * 16.8, 0, 2.1, 1.6, 16.4, 4.2, MORTAR)
        block(s * 16.8, 0, 4.4, 2.3, 16.6, .45, "kstoneC:sett", .15)
        for i in range(7):
            block(s * 16.8, -6.6 + i * 2.2, 9.3, .7, 2.12, 9.4, pick([WOODL, "kwood:planks"]), .08)
    # the frame
    for x in (-17, -6.2, 6.2, 17):
        block(x, -7.9, 1.0, 1.9, 1.9, 2.0, pick(STONES), .35)
        block(x, -7.9, 8.2, 1.2, 1.2, 12.4, WOOD, .2)
        for s in (-1, 1):
            if abs(x + s * 3) < 17.5:
                bar((x, -7.9, 11.2), (x + s * 2.7, -7.9, 14.0), .65, WOODD)
        block(x, -2.5, 7.0, 1.0, 1.0, 14, WOODD, .14)
        block(x, -.9, 14.1, .9, 15, .8, WOODD, .12)
    block(0, -7.9, 14.35, 36, 1.3, 1.1, WOOD, .2)
    block(0, 7.5, 14.35, 36, 1.3, 1.1, WOOD, .2)
    # half doors with a brace across, and the partitions
    for x0, x1 in ((-16.3, -6.8), (-5.6, 5.6), (6.8, 16.3)):
        cx, w = (x0 + x1) / 2, x1 - x0
        plankfill(x0, x1, .3, 5.2, -2.6, .5, 1.6)
        for z in (.8, 5.2):
            block(cx, -3.0, z, w, .4, .7, WOOD, .14)
        for s in (-1, 1):
            block(cx + s * (w / 2 - .35), -3.0, 3.2, .7, .4, 4.6, WOOD, .14)
            bar((cx - w / 2 + .5, -3.05, 3.2 - s * 2.1), (cx + w / 2 - .5, -3.05, 3.2 + s * 2.1), .55, WOOD, .35)
            block(cx + s * (w / 2 - .7), -3.3, 4.2, 1.3, .15, .35, IRON)
    for x in (-6.2, 6.2):
        plankfill(x - .3, x + .3, 0, 6, 0, .6, .6)
        for i in range(6):
            block(x, -2.0 + i * 1.55, 3, .5, 1.45, 6, WOODL, .08)
    horse(-10.8, "tbrown:fur", "tcorn:fur", 34)
    horse(1.2, "twhite:fur", "tvan:fur", -34)
    # roof with its two gable ends
    gable_roof(18.4, 36, 13.9, 18.9, 4, 0, 3.4, "x")
    for s in (-1, 1):
        x = s * 16.9
        with at((x, 0, 0), (0, 0, 90)):
            plankfill(-8, 8, 14.2, 19, 0, .6, 1.3, top=lambda q: 18.6 - abs(q) / 8.8 * 4.6)
            block(0, 0, 16.3, .8, .9, 3.8, WOOD, .1)
    # hay in the front corners, lanterns, a bucket
    for s in (-1, 1):
        straw(s * 14.2, -5.0, 0, 2.6, 2.6, 4.2, 16, seed=3 + s)
        block(s * 6.2, -8.9, 10.6, .25, 1.2, .25, IRON)
        lantern(s * 6.2, -9.0 + .35, 8.6)
    barrel(0, -5.8, 0, 1.0, 1.8)
    for x, y in ((-17, -8.6), (11, -8.4), (-11, -8.5), (17, -8.4)):
        tuft(x, y, .5)


def smithy():
    # the stone block at the back, with the forge in its front
    for side, w in ((0, 29.4), (2, 29.4), (1, 9.6), (3, 9.6)):
        with face(side, 29.4, 9.6, 5.0):
            holes = [(-2, 8, 0, 7.6), (-1, 7, 7.6, 9.2)] if side == 0 else ()
            courses(-w / 2, w / 2, 0, 16.2, 2.7, 4.8, holes, 1.3)
    for sx in (-1, 1):
        quoins(sx * 14.7, .2, 0, 16, sx, -1, 2.3, 2.8, 1.8, .35)
        quoins(sx * 14.7, 9.8, 0, 16, sx, 1, 2.3, 2.8, 1.8, .25)
    # the forge: brick back, fire on a stone bed, a hood above
    plate([(-2, 0), (8, 0), (8, 7.6), (-2, 7.6)], .3, "tbrickD:bricks", (0, 1.6, 0), (90, 0, 0), 0)
    with at((3, 0, 0)):
        for s in (-1, 1):
            for i in range(3):
                dressed(s * 5.4, 0, 1.3 + i * 2.55, 1.9, 2.4, .9)
        voussoirs(9.4, 7.0, 2.4, 1.5, 1.3, 9)
        block(0, -.2, 1.5, 8.8, 2.6, 3.0, pick(STONES), .3)
        block(0, -.3, 3.15, 9.2, 2.9, .35, "kstoneC:sett", .14)
        block(0, -.2, 3.45, 6.0, 1.8, .35, "ksoot:coat", .1)
        for x, s in ((-1.6, 1.3), (.1, 2.0), (1.8, 1.5)):
            flame(x, .1, 3.5, s)
        for i in range(12):
            ico((u(-2.6, 2.6), u(-1.0, .6), 3.65), u(.3, .5), pick(["ksoot:coat", "g_warm", "ksoot:coat"]), 1)
        loft([[(-4.4, -.9, 9.8), (4.4, -.9, 9.8), (4.4, .6, 9.8), (-4.4, .6, 9.8)], [(-2.4, -.35, 13.4), (2.4, -.35, 13.4), (2.4, .6, 13.4), (-2.4, .6, 13.4)]], "tstoneD:sett", 20)
        block(0, -.3, 9.7, 9.4, 1.6, .5, WOOD, .14)
    # posts, beams and the truss over the open front
    for s in (-1, 1):
        x = s * 13.6
        block(x, -8.6, .9, 2.0, 2.0, 1.8, pick(STONES), .4)
        block(x, -8.6, 8.7, 1.4, 1.4, 14.2, WOOD, .22)
        bar((x, -8.6, 12.0), (x - s * 3.4, -8.6, 15.6), .8, WOODD)
        bar((x, -8.6, 12.0), (x, -5.4, 15.6), .8, WOODD)
        block(x, .4, 16.3, 1.2, 19, 1.0, WOOD, .15)
    block(0, -8.9, 16.4, 30, 1.4, 1.3, WOOD, .22)
    block(0, -8.9, 19.0, .9, 1.0, 4.4, WOOD, .15)
    for s in (-1, 1):
        bar((0, -8.9, 17.2), (s * 6.4, -8.9, 19.2), .75, WOODD)
        bar((s * 15, -9.3, 16.3), (0, -9.3, 22.2), .9, WOOD)
    with at((0, 9.3, 0)):
        plankfill(-14, 14, 16.2, 22, 0, .5, 1.5, top=lambda q: 21.9 - abs(q) / 15 * 5.8)
    gable_roof(31, 20.0, 15.7, 22.1, 5, 0, 3.2, "y")
    # chimney
    block(10, 5.4, 19.4, 4.4, 4.0, 7.0, MORTAR)
    with at((10, 5.4, 0)):
        for side in range(4):
            with face(side, 4.4 if side % 2 == 0 else 4.0, 4.0 if side % 2 == 0 else 4.4):
                courses(*((-2.2, 2.2) if side % 2 == 0 else (-2.0, 2.0)), 16.4, 22.8, 1.6, 2.5, (), 0, out=.22)
        block(0, 0, 23.1, 5.4, 5.0, .7, "kstoneC:sett", .22)
        block(0, 0, 23.7, 2.6, 2.4, .6, "ksoot:coat", .1)
    # anvil on its stump
    with at((-3, -4.5, 0)):
        lathe([(0, 0), (1.45, 0), (1.2, .4), (1.15, 1.7), (0, 1.7)], "kwoodD:beam", n=10)
        cyl((0, 0, 1.75), 1.0, .12, "kwoodL:beam", b=0, n=10)
        block(0, 0, 2.0, 1.9, 1.3, .4, "kiron:coat", .1)
        block(0, 0, 2.45, 1.1, .9, .6, "kiron:coat", .1)
        block(.15, 0, 3.05, 2.5, 1.25, .65, "kironL:ironwork", .14)
        with at((-1.1, 0, 3.1), (0, -90, 0)):
            lathe([(.55, 0), (.3, .7), (0, 1.35)], "kironL:ironwork", n=8)
    bar((-1.6, -5.2, 3.5), (-.9, -3.6, 3.65), .2, WOOD)
    block(-1.55, -5.25, 3.7, .6, .9, .6, IRON, .1)
    # tools on the wall at the left
    block(-8.5, -.35, 9.8, 9.4, .4, .7, WOOD, .14)
    for i in range(5):
        x = -12 + i * 1.8
        block(x, -.55, 7.9, .28, .25, 3.6, WOODL if i % 2 == 0 else IRON, .06)
        if i % 2 == 0:
            block(x, -.6, 6.2, 1.2, .55, .7, IRON, .14)
        else:
            torus((x, -.6, 5.9), .42, .14, IRON, (90, 0, 0), n=8, k=4)
    block(-9, -1.4, 1.6, 6.4, 2.4, 3.2, WOODD, .2)
    block(-9, -1.5, 3.35, 6.8, 2.8, .35, WOOD, .1)
    for x in (-11, -7):
        block(x, -2.65, 1.6, .5, .15, 3.0, IRON)
    barrel(-13, -6.4, 0, 1.3, 2.7)
    cyl((-13, -6.4, 2.55), .95, .1, "tskyD:ceramic", b=0, n=12)
    with at((11.6, -2.0, 3.0), (0, -9, 90)):
        wheel(0, 0, 0, 2.9, .6)
    for x, y in ((-14.3, -9.4), (14.2, -9.2), (8, -8), (-6, 10), (12, 10)):
        tuft(x, y, .7)


HOUSES = dict(ChapelSmall=chapel, CastleKitchen=kitchen, StableRow=stable, BlacksmithHouse=smithy)
