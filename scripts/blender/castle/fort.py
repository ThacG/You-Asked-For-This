"""The keep, the gatehouse and its grille, the ring wall, the corner tower and the drawbridge."""
from stonework import *  # noqa: F403


def cone(r, z0, z1, rows, cx=0, cy=0, k=18):
    """A round tiled roof."""
    lathe([(r - .5, z0 - .35), (.1, z1 - .5)], WOODD, (cx, cy, 0), n=k)
    lathe([(r - .55, z0 - .35), (0, z0 - .35)], WOODD, (cx, cy, 0), n=k, inside=True)
    for i in range(rows):
        t0, t1 = i / rows, min(1, (i + 1.12) / rows)
        r0, r1 = r * (1 - t0) + .12, r * (1 - t1) + .06
        a0, a1 = z0 + (z1 - z0) * t0, z0 + (z1 - z0) * t1
        n = max(5, round(2 * pi * r0 / 2.5))
        for j in range(n):
            u0 = (j + .5 * (i % 2)) / n * 2 * pi + .02 / max(r0, .6)
            u1 = (j + 1 + .5 * (i % 2)) / n * 2 * pi - .02 / max(r0, .6)
            v = [(cx + q * cos(a), cy + q * sin(a), z) for q, a, z in ((r0 + .28, u0, a0), (r0 + .28, u1, a0), (r1 + .05, u1, a1), (r1 + .05, u0, a1))]
            foot = [(cx + (r0 - .15) * cos(a), cy + (r0 - .15) * sin(a), a0) for a in (u0, u1)]
            m = pick(SLATES)
            quadface(v, m)
            quadface([foot[0], foot[1], v[1], v[0]], m)


def corbels(r, z, n, cx=0, cy=0, out=1.2, a0=0, a1=360):
    for i in range(n):
        a = a0 + (i + .5) * (a1 - a0) / n
        with at((cx, cy, 0), (0, 0, a)):
            block(0, -r - out * .35, z + .55, 1.0, out * .9, .9, "kstoneB:sett")
            block(0, -r - out * .65, z + 1.45, 1.15, out * 1.4, .9, "kstoneC:sett")


# ---------------------------------------------------------------- the keep
LANE = (16.9, 22.4)                                         # a flight is this far from the middle, on the right first and then on the left
FLIGHTS = ((1, 0, 18, -11.5, 12), (-1, 18, 34, -11.5, 9.5))  # side, foot, top, where it starts and where it ends. solids.py has the same numbers
HOLES = ((1, .5, 12), (-1, -2, 9.5))                        # what is open in the floor above each flight


def flight(side, z0, z1, y0, y1, n=16):
    """Stone steps between two flanks. The upper edge of the steps is the line people walk on."""
    a, b = (LANE[0], 22.5) if side > 0 else (-22.5, -LANE[0])
    rise, go = (z1 - z0) / n, (y1 - y0) / n
    for i in range(n):
        y, z = y0 + i * go, z0 + i * rise
        sharp([(a, y, z), (b, y, z), (b, y, z + rise), (a, y, z + rise)], [(1, 1), (0, 1), (0, 0), (1, 0)], "p_step")
        sharp([(a, y, z + rise), (b, y, z + rise), (b, y + go, z + rise), (a, y + go, z + rise)], WHOLE, "p_step")
    x = a if side > 0 else b                                # the flank that looks into the room, one strip under every step
    for i in range(n):
        y, z = y0 + i * go, z0 + (i + 1) * rise
        with at((x, 0, 0), (0, 0, -90 * side)):
            l, r = sorted((-side * y, -side * (y + go)))
            tiled(l, r, z0, z, "p_wall")
            sharp([(l, -.05, z - .3), (r, -.05, z - .3), (r, -.05, z), (l, -.05, z)], [(0, 0), (.4, 0), (.4, .2), (0, .2)], "p_step")       # a pale edge, so the way up reads from the room
            k = r - .22 if side > 0 else l                  # and down its front
            sharp([(k, -.05, z - rise), (k + .22, -.05, z - rise), (k + .22, -.05, z - .3), (k, -.05, z - .3)], [(.5, 0), (.6, 0), (.6, .2), (.5, .2)], "p_step")
    quadface([(b, y1, z0), (a, y1, z0), (a, y1, z1 - 1), (b, y1, z1 - 1)], "kstoneB:sett")
    s = -side * .2                                          # a wooden rail along the open side
    for t in (0, 1 / 3, 2 / 3, 1):
        block(x - s, y0 + .3 + (y1 - y0 - .6) * t, z0 + (z1 - z0) * t + 1.9, .4, .4, 3.8, WOOD)
    bar((x - s, y0, z0 + 3.6), (x - s, y1, z1 + 3.6), .4, WOODD)


def storeys():
    """Hall, chamber and treasury over each other, with a flight on the right and one on the left."""
    for (side, y0, y1), z in zip(HOLES, (18, 34)):
        inner = side * LANE[0]
        slabs = [(-side * 22.6, inner, -15.6, 19.6), (inner, side * 22.6, -15.6, y0), (inner, side * 22.6, y1, 19.6)]
        for a, b, c, d in slabs:                            # boards above and below, and a beam around the opening
            tiled(min(a, b), max(a, b), c, d, "p_board", z, way="floor")
            tiled(min(a, b), max(a, b), c, d, "p_board", z - 1, way="ceil")
        block(inner - side * .1, (y0 + y1) / 2, z - .52, .3, y1 - y0, 1, WOOD)
        for y in (y0 - .1, y1 + .1):
            block((inner + side * 22.5) / 2, y, z - .52, 22.5 - LANE[0], .3, 1, WOOD)
        for y in (-10, -2, 6, 14):
            whole = not y0 - .8 < y < y1 + .8
            a, b = -side * 22.6, side * 22.6 if whole else inner
            block((a + b) / 2, y, z - 1.4, abs(b - a), 1.2, .9, WOOD)
        for y in (y0, (y0 + y1) / 2, y1 - 2):               # the rail around the opening
            block(inner - side * .2, y, z + 1.7, .4, .4, 3.4, WOOD)
        bar((inner - side * .2, y0 - .2, z + 3.3), (inner - side * .2, y1 - 1.8, z + 3.3), .4, WOODD)
        bar((inner - side * .2, y0 - .2, z + 1.7), (inner - side * .2, y1 - 1.8, z + 1.7), .3, WOODD)
        bar((inner - side * .2, y0 - .2, z + 3.3), (side * 22.5, y0 - .2, z + 3.3), .4, WOODD)
        bar((inner - side * .2, y0 - .2, z + 1.7), (side * 22.5, y0 - .2, z + 1.7), .3, WOODD)
    tiled(-22.6, 22.6, -15.6, 19.6, "p_board", 47, way="ceil")
    for y in (-8, 2, 12):
        block(0, y, 46.6, 45.4, 1.2, .9, WOOD)
    for (side, z0, z1, y0, y1) in FLIGHTS:
        flight(side, z0, z1, y0, y1)
    # the walls of all three rooms, with niches for the windows
    front = [(6, 27.4), (-6, 27.4), (-8, 36.6), (0, 36.6), (8, 36.6)]
    sides = {1: [(-6, 25.6), (10, 25.6), (-7, 37.2), (2, 37.2), (11, 37.2)], -1: [(-7, 37.2), (2, 37.2)]}
    hole = lambda x, z: (x - 1.3, x + 1.3, z, z + 5)
    with at((0, -15.5, 0), (0, 0, 180)):
        tiled(-22.6, 22.6, 0, 47, "p_wall", holes=[(-7, 7, 0, 14.5)] + [hole(-x, z) for x, z in front])
        for x, z in front:
            niche(-x, z, deep=1.6)
    with at((0, 19.5, 0)):
        tiled(-22.6, 22.6, 0, 47, "p_wall", holes=[(-4.5, 4.5, 0, 9.6)])
    for s, rows in sides.items():
        with at((s * 22.5, 0, 0), (0, 0, -90 * s)):         # its right hand is at -y on the right wall and at +y on the left one
            tiled(-19.6 if s > 0 else -15.6, 15.6 if s > 0 else 19.6, 0, 47, "p_wall", holes=[hole(-s * y, z) for y, z in rows])
            for y, z in rows:
                niche(-s * y, z, deep=.9)
    for z in (0, 18, 34):                                   # a course of boards where the walls meet the floor
        for s in (-1, 1):
            if z == 34 or s < 0 and z == 0:
                block(s * 22.4, 2, z + .4, .3, 35, .8, WOODD)
        if z:
            block(0, -15.4, z + .4, 45, .3, .8, WOODD)
    # the hall: torches, a banner and the arms of the guard on the side without steps, a banner on both sides of the back door
    for y in (-12, -3, 6, 15):
        block(-22.2, y, 8.4, .7, 1.3, 16.8, WOOD)
    for y in (-7.5, 10.5):
        block(-22.35, y, 9, .4, .7, 1.2, IRON)
        brazier_bowl(-21.7, y, 9.3, .5, 7)
    with at((-22.4, 1.5, 0), (0, 0, 90)):
        hanging(0, 15.6, 3.8, 11.5)
    for s in (-1, 1):
        with at((s * 11, 19.4, 0)):
            hanging(0, 15.6, 4.6, 12)
    with at((-22.4, -7.5, 0), (0, 0, 90)):
        rack(0, 0)
    with at((-22.4, 10.5, 0), (0, 0, 90)):
        rack(0, 1)
    # the chamber: a long table with two benches and the chart of the land, a hearth, a rug, a tapestry
    z = 18
    sharp([(-9, -9, z + .1), (9, -9, z + .1), (9, 7, z + .1), (-9, 7, z + .1)], WHOLE, "p_rugblue")
    block(0, -1, z + 3, 13, 4.4, .5, WOODL, .1)
    for x in (-5, 5):
        block(x, -1, z + 1.4, .9, 3.2, 2.8, WOODD)
    for y in (-4.6, 2.6):
        block(0, y, z + 1.6, 12, 1.4, .4, WOODL)
        for x in (-4.6, 4.6):
            block(x, y, z + .7, .6, 1.1, 1.4, WOODD)
    sharp([(-3.2, -2.7, z + 3.3), (3.2, -2.9, z + 3.3), (3.3, .6, z + 3.3), (-3.1, .8, z + 3.3)], WHOLE, "p_map")
    cyl((-3.3, -.95, z + 3.42), .17, 3.7, "kwoodL:beam", (90, 3, 0), b=0, n=6)      # its ends are rolled up
    cyl((3.35, -1.15, z + 3.42), .17, 3.7, "kwoodL:beam", (90, 3, 0), b=0, n=6)
    for x, y in ((-5, -.2), (4.9, -1.9)):
        lathe([(.55, 0), (.5, .16), (.14, .24), (.14, .75), (.3, .85), (.3, .95), (0, .95)], "kgold:coat", (x, y, z + 3.25), n=8)
        cyl((x, y, z + 4.55), .17, .75, "tcream:coat", b=0, n=6)
        lathe([(0, 0), (.11, .14), (0, .5)], FIRE, (x, y, z + 4.9), n=5)
    lathe([(.3, 0), (.12, .1), (.1, .4), (.36, .62), (.4, 1.05), (.3, 1.05), (.28, .7), (0, .6)], "kgold:coat", (5.1, .3, z + 3.25), n=9)
    for s in (-1, 1):
        block(s * 3.6, 18.6, z + 3, 1.6, 1.9, 6, "kstoneC:sett")
    block(0, 18.5, z + 6.7, 10, 2.2, 1.5, "kstone:sett")
    block(0, 19, z + 10.6, 6.4, 1.4, 6.6, "kstoneB:sett")
    block(0, 19.3, z + 3, 5.8, .5, 6, "ksoot:coat")
    block(0, 18.8, z + .3, 5.6, 1.6, .6, "ksoot:coat")
    for y, t in ((18.3, 8), (18.9, -10)):
        cyl((0, y, z + .85), .32, 4, WOOD, (0, 90, t), b=0, n=6)
    flame(0, 18.6, z + 1, 1.7)
    with at((0, 18.25, z + 10.6)):                          # two swords behind a shield over the hearth
        for s in (-1, 1):
            with at((0, 0, 0), (0, s * 42, 0)):
                sword(0, 0, -2.6)
        shield(0, -.12, 0, 1.25, BLUE)
    for x, turn in ((-12.6, 0), (12.6, 0)):
        with at((x, 19.4, 0), (0, 0, turn)):
            sheet = [(-3.8 + 7.6 * i / 6, -.22 - .13 * math.cos(i * pi)) for i in range(7)]
            for i, (p, q) in enumerate(zip(sheet, sheet[1:])):
                sharp([(p[0], p[1], z + 4), (q[0], q[1], z + 4), (q[0], q[1], z + 11.6), (p[0], p[1], z + 11.6)], [(i / 6, 0), ((i + 1) / 6, 0), ((i + 1) / 6, 1), (i / 6, 1)], "p_weave")
            bar((-4.3, -.28, z + 11.7), (4.3, -.28, z + 11.7), .34, WOODD)
    # the treasury: a closed chest and an open one, heaps of coins on a rug, shields on the wall
    z = 34
    sharp([(-7, -10, z + .1), (11, -10, z + .1), (11, 6, z + .1), (-7, 6, z + .1)], WHOLE, "p_rugred")
    for x, full in ((-3, False), (6, True)):
        y = 17
        block(x, y, z + 1.2, 4.6, 2.8, 2.4, WOOD, .1)
        for k in (-1.5, 1.5):
            block(x + k, y, z + 1.22, .45, 3.0, 2.46, "kgold:coat")
        block(x, y - 1.46, z + 1.9, .8, .2, .9, "kgold:coat")
        with at((x, y + 1.3, z + 2.4), (-68 if full else 0, 0, 0)):       # the lid turns on its back edge
            for a, b, c in ((-2.8, .0, .55), (-2.45, .55, .35)):
                block(0, a / 2 - .05 if a == -2.8 else -1.4, b + c / 2, 4.8, -a if a == -2.8 else 2.0, c, WOODD)
            for k in (-1.5, 1.5):
                block(k, -1.4, .48, .45, 2.95, .98, "kgold:coat")
        if full:
            heap(x, y, z + 2.2, 2, 1.18, 1.05)
            for i in range(7):
                coin(x + u(-1.6, 1.6), y + u(-.8, .5), z + 2.95 + u(-.1, .3))
        else:                                               # a crown on a cushion
            block(x, y - .1, z + 3.65, 2, 1.8, .55, "kred:cloth", .2)
            lathe([(.72, 0), (.78, .5), (.62, .5), (.58, 0)], "kgold:coat", (x, y - .1, z + 3.9), n=10)
            for i in range(5):
                a = i * 2 * pi / 5
                lathe([(0, 0), (.2, 0), (0, .55)], "kgold:coat", (x + .7 * cos(a), y - .1 + .7 * sin(a), z + 4.35), n=4)
                knob(x + .7 * cos(a), y - .1 + .7 * sin(a), z + 4.85, .11, "kred:paintwood")
    for x, y, r in ((13.5, 14.5, 2.4), (17.6, 11.6, 1.7)):
        heap(x, y, z, r, r, r * .6)
        for i in range(6):
            a, k = u(0, 6.3), u(.15, 1.25)
            coin(x + r * k * cos(a), y + r * k * sin(a), z + max(.06, r * .6 * (1 - k) + .1))
    for x in (-10, 10):
        brazier_bowl(x, 18.6, z + 6.6, .6, 7)
        block(x, 19.2, z + 6.4, .5, .9, 1.4, IRON)
    for x, m in ((-5, "kred:paintwood"), (5, BLUE)):
        shield(x, 19.52, z + 8, 1.7, m)


def heap(x, y, z, rx, ry, h, n=10):
    """A heap of coins. The picture lies on it from above."""
    rings = [[(k * cos(i * 2 * pi / n), k * sin(i * 2 * pi / n), t) for i in range(n)] for k, t in ((1, 0), (.72, .5), (.34, .88))]
    show = lambda q: sharp([(x + a * rx, y + b * ry, z + c * h) for a, b, c in q], [(.5 + a * .49, .5 + b * .49) for a, b, c in q], "p_coins")
    for low, high in zip(rings, rings[1:]):
        for i in range(n):
            j = (i + 1) % n
            show([low[i], low[j], high[j], high[i]])
    for i in range(0, n, 2):
        show([rings[2][i], rings[2][i + 1], rings[2][(i + 2) % n], (0, 0, 1)])


def coin(x, y, z):
    lathe([(.27, -.04), (.27, .04), (0, .04)], "kgold:coat", (x, y, z), (u(-35, 35), u(-35, 35), 0), n=5)


def shield(x, y, z, r, m):
    """A round shield on a wall that looks to -Y."""
    lathe([(0, .5), (r * .2, .42), (r * .26, .22), (r * .84, .14), (r * .86, .24), (r, .2), (r, 0)][::-1], [IRONL, IRONL, IRONL, m, IRON, IRONL], (x, y, z), (90, 0, 0), n=12)


def sword(x, y, z):
    """Point up from z, 5 long."""
    prism([(x - .2, z + 1.3), (x + .2, z + 1.3), (x + .14, z + 4.6), (x - .14, z + 4.6)], y - .1, IRONL, .05, y + .02)
    block(x, y - .08, z + 1.2, 1.3, .2, .24, "kgold:coat")
    block(x, y - .08, z + .65, .24, .18, .9, "kwoodD:beam")
    knob(x, y - .08, z, .2)


def rack(x, kind):
    """Two rails on the wall with the arms of the guard: spears and halberds, or swords and shields."""
    for z in (2.2, 6.6):
        block(x, -.4, z, 6.6, .6, .4, WOODL.replace("planks", "beam"))
        for s in (-1, 1):
            block(x + s * 2.9, -.2, z, .5, .5, .9, IRON)
    if kind:
        for i in (-2.3, -.7):
            sword(x + i, -.72, 2.4)
        shield(x + 1.6, -.7, 4.5, 1.45, "kred:paintwood")
        return
    for i in range(4):
        a = x - 2.4 + i * 1.6
        bar((a, -.95, .2), (a, -.8, 8.6), .22, WOOD)
        prism([(a - .28, 8.7), (a + .28, 8.7), (a + .04, 10.1), (a - .04, 10.1)], -.92, IRONL, .02, -.76)
        block(a, -.84, 8.55, .34, .34, .4, IRON)
        if i % 2:                                           # the blade of a halberd
            prism([(a + .1, 7.5), (a + 1., 7.2), (a + 1.05, 8.5), (a + .1, 8.2)], -.9, IRONL, .05, -.78)


def keep():
    FINE[0] = True
    W, D, CY = 47., 39., 2.
    front = [(-7, 7, 0, 14.5), (-6, 6, 14.5, 17.4), (-4, 4, 17.4, 19.4)]
    back = [(-4.5, 4.5, 0, 9.5), (-3, 3, 9.5, 11.5)]
    for side, holes in ((0, front), (1, ()), (2, back), (3, ())):
        w = W if side % 2 == 0 else D
        with face(side, W, D, CY):
            courses(-w / 2, w / 2, 0, 53, 3.3, 8.8 if side else 7.4, holes, skin=True)
            # plinth and a course that runs all around
            for l, r in ((-w / 2, -7.2), (7.2, w / 2)) if side == 0 else (((-w / 2, -4.7), (4.7, w / 2)) if side == 2 else ((-w / 2, w / 2),)):
                if side == 0:
                    block((l + r) / 2, -.45, 1.2, r - l, .9, 2.4, DARK, .3)
                else:
                    block((l + r) / 2, -.35, 1.2, r - l, 1.0 if side != 2 else .7, 2.4, DARK, .3)
            if side:
                block(0, -.35, 21.2, w, .7, .8, "kstoneC:sett", .25)
    for sx in (-1, 1):
        for sy in (-1, 1):
            quoins(sx * W / 2, CY + sy * D / 2, 2.4, 47, sx, sy, 3.7, 4.2, 2.6, .5)
            # battered buttresses at the foot of every corner; in front they step far out
            y = CY + sy * D / 2
            d = 4.3 if sy < 0 else .3
            for z, h, w, t in ((0, 4.2, 6.6, 1.0), (4.2, 3.9, 5.7, .76), (8.1, 3.7, 4.8, .53), (11.8, 3.4, 3.9, .32)):
                block(sx * (25 - w / 2), y + sy * (d * t / 2 - .5), z + h / 2, w, d * t + 1.0, h - .12, pick(STONES), .45 if sy < 0 else 0)
                block(sx * (25 - w / 2), y + sy * (d * t / 2 - .5), z + h - .05, w + .02, d * t + 1.1, .4, "kstoneC:sett")
                if sy < 0:
                    moss(sx * (24.9 - w / 2), y - d * t - .2, z + h + .15, w * .8, .7, 7)
    # windows
    for side, rows in ((0, [(28, (-6, 6)), (37, (-8, 0, 8)), (45.5, (-8, 0, 8))]), (1, [(27, (-8, 8)), (37, (-9, 0, 9)), (45.5, (-9, 0, 9))]),
                       (2, [(37, (-12, 12)), (45.5, (-12, 12))]), (3, [(27, (-8, 8)), (37, (-9, 0, 9)), (45.5, (-9, 0, 9))])):
        with face(side, W, D, CY):
            for z, xs in rows:
                for x in xs:
                    window(x, z, 2.4, 4.6, bars=False, sill=side == 0, leaded=True)
            if side % 2:
                hanging(-15.5 if side == 1 else 15.5, 46, 4.4, 17, -.45)
    with face(0, W, D, CY):
        for s in (-1, 1):
            hanging(s * 15.5, 46.9, 6.4, 23, -.5)
            slit(s * 17.5, 12, 4)
        # the arched doorway: a wooden head in the arch, the two leaves stand open against the wall
        plate([(-7, 13.2)] + [(7 * cos(pi * i / 10), 13.2 + 6.6 * sin(pi * i / 10)) for i in range(11)] , .6, WOODD, (0, 1.2, 0), (90, 0, 0), 0)
        for x in (-4.4, -2.2, 0, 2.2, 4.4):
            h = 6.6 * (1 - (x / 7) ** 2) ** .5
            block(x, .45, 13.3 + h / 2 - .2, 1.9, .35, h - .2, WOOD, .1)
        block(0, .1, 13.45, 14, .55, .7, IRON, .1)
        voussoirs(14, 13.2, 6.8, 1.8, 1.1, 11)
        for s in (-1, 1):
            for i in range(5):
                dressed(s * 8.05, 0, i * 2.65 + 1.33, 1.5 + .35 * (i % 2), 2.5, .6, ch=.22)
            x = s * 11.8
            for i in range(5):
                block(x - s * 2.6 + s * i * 1.3, -.75, 6.6, 1.24, .5, 13.2, pick([WOOD, "kwood:beam", WOODD]), .12)
            for z in (2.6, 10.6):
                block(x - s * .6, -1.1, z, 5.6, .25, .6, IRON, .05)
                for i in range(4):
                    block(x - s * (2.6 - i * 1.4), -1.25, z, .3, .2, .3, IRONL)
            torus((x + s * -2.2 + s * .6, -1.15, 6.4), .55, .12, IRONL, (90, 0, 0), n=10, k=4)
        # shield over the door
        plate([(-2.6, 26), (-2.6, 23), (0, 20.6), (2.6, 23), (2.6, 26)], .5, "kstoneC:sett", (0, -.2, 0), (90, 0, 0), .15, seg=1)
        plate([(-1.8, 25.3), (-1.8, 23.2), (0, 21.6), (1.8, 23.2), (1.8, 25.3)], .35, "kblue:paintwood", (0, -.6, 0), (90, 0, 0), 0)
        block(0, -1.0, 23.7, .7, .2, 2.9, GOLD)
        block(0, -1.02, 24.2, 2.9, .2, .7, GOLD)
    with face(2, W, D, CY):
        voussoirs(9, 9.5, 2.5, 1.4, .9, 7)
        plate(arch_pts(9, 9.4, 9.5, 2.5, 8), .5, WOODD, (0, .9, 0), (90, 0, 0), 0)
        for s in (-1, 1):
            for i in range(4):
                dressed(s * 5.3, 0, i * 2.4 + 1.2, 1.2 + .3 * (i % 2), 2.25, .45)
    # steps and the two cheeks with fire on them; the threshold stays flat
    for i in range(3):
        block(0, -18.4 - i * 1.25, .2 - i * .05, 15.6 + i * .2, 1.2, .4 - i * .1, "kstoneC:sett", .1)
    for s in (-1, 1):
        for i, h in enumerate((6.2, 4.6, 3.0)):
            block(s * 9.6, -18.4 - i * 1.3, h / 2, 2.8, 1.34, h, pick(STONES), .2)
            block(s * 9.6, -18.4 - i * 1.3, h + .15, 3.1, 1.3, .45, "kstoneC:sett")
        cyl((s * 9.6, -18.6, 7.0), .35, 1.4, IRON, b=0, n=6)
        brazier_bowl(s * 9.6, -18.6, 7.5, 1.15, 9)
    # the hall: floor, beams, panelling, torches
    tiled(-22.6, 22.6, -15.6, 19.6, "p_flag", .13, way="floor")
    tiled(-7, 7, -17.9, -15.6, "p_flag", .13, way="floor"), tiled(-4.5, 4.5, 19.6, 21.6, "p_flag", .13, way="floor")
    tiled(-4, 4, -12, 16, "p_runner", .22, way="floor")
    for s in (-1, 1):                                       # the sides of both doorways, and a beam over each inside
        for w_, y, h_ in ((7, -16.5, 14.5), (4.5, 20.5, 9.6)):
            with at((s * w_, y, 0), (0, 0, -90 * s)):
                tiled(-1.05, 1.05, 0, h_, "p_wall")
    block(0, -15.6, 14.2, 16.5, 1.1, 1.5, WOOD), block(0, 19.7, 10.3, 11, 1.0, 1.5, WOOD)
    storeys()
    # the top: corbels, parapet, merlons, four little turrets
    tiled(-24.2, 24.2, -19.35, 21.25, "p_flag", 54.25, way="floor")
    for side in range(4):
        with face(side, W, D, CY):
            block(0, -.25, 50.6, (W if side % 2 == 0 else D) - 8, .3, 1.2, "kmortar:sett")
    for side in range(4):
        with face(side, 49.2, 41.4, .95):
            w = 49.2 if side % 2 == 0 else 41.4
            sharp([(-w / 2, 3.4, 53.68), (w / 2, 3.4, 53.68), (w / 2, 0, 53.68), (-w / 2, 0, 53.68)], WHOLE, "p_mortar")    # closes the ledge from below, between the corbels
            n = round((w - 12) / 3.5)
            for i in range(n):
                x = -(w - 14) / 2 + i * (w - 14) / (n - 1)
                bracket(x, 1.3, 51.3, 1.4, 1.6, 1.9, "kstoneB:sett")
                bracket(x, .7, 53.0, 1.6, 2.4, 1.6, "kstoneC:sett")
            courses(-w / 2 + 5, w / 2 - 5, 53.7, 58, 2.15, 6, (), 1.6)
            block(0, .8, 58.2, w - 10, 1.9, .5, "kstoneC:sett", .14)
            n = 4
            for i in range(n):
                merlon(-(w - 17) / 2 + i * (w - 17) / (n - 1), .8, 58.4, 3.6, 1.8, 3.4)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 19.8, (-15.4 if sy < 0 else 16.7)
            for i in range(3):
                block(x + sx * (i * .4 - .8), y + sy * (i * .4 - .8), 47.75 + i * 1.3, 7.6, 7.6, 1.34, pick(STONES))
            block(x, y, 55.6, 8.2, 8.2, 9.2, MORTAR)
            with at((x, y, 0)):
                for side in range(4):
                    with face(side, 8.6, 8.6):
                        if side == (0 if sy < 0 else 2) or side == (1 if sx > 0 else 3):
                            courses(-4.3, 4.3, 51.4, 60.2, 2.95, 4.3, (), 0)
                        else:
                            courses(-4.3, 4.3, 51.4, 60.2, 4.4, 8.6, (), 0)
                        if side == (0 if sy < 0 else 2) or side == (1 if sx > 0 else 3):
                            slit(0, 53.6, 3)
                block(0, 0, 60.6, 9.2, 9.2, .8, "kstoneC:sett")
                for ex in (-1, 1):
                    for ey in (-1, 1):
                        merlon(ex * 3.2, ey * 3.2, 60.9, 2.7, 2.7, 3.1)
    for x in range(-21, 23, 6):
        if abs(x) > 11:
            tuft(x, -20.3 if abs(x) < 17 else -21.3, 1.0)
    ivy(-9.5, 2, 9, CY - D / 2 - .25, 14, 1.2, 1.2)
    ivy(10.5, 2, 12, CY - D / 2 - .25, 18, 1.4, 1.2)
    ivy(-13, 16, 30, CY - D / 2 - .2, 10, 2.0, 1.7)
    ivy(17, 14, 27, CY - D / 2 - .2, 12, 1.8, 1.6)
    ivy(-19.5, 2, 33, CY - D / 2 - .2, 26, 2.8, 1.7)
    ivy(20.5, 2, 17, CY - D / 2 - .2, 16, 2.0, 1.3)
    with face(3, W, D, CY):
        ivy(9, 2, 24, 0, 16, 2.2, 1.4)
    for x, y in ((-21, -20.6), (-14, -18.6), (15, -18.5), (21.5, -20.5), (8, 22)):
        tuft(max(-23.8, min(23.8, x)), max(-20.8, min(20.798, y)), 1.6)
    FINE[0] = False


# ---------------------------------------------------------------- the gatehouse
def gatehouse():
    for s in (-1, 1):
        cx = s * 20.9
        ring(9.45, 0, 3.2, 1.6, 6.5, .15, cx=cx, stones=["kstoneB:sett"])
        lathe([(9.6, 3.2), (9.2, 4.0)], "kstoneC:sett", (cx, 0, 0), n=26)
        slits = [(0, 9, 9, 14.2), (0, 9, 25.6, 31)]
        ring(8.6, 3.6, 32.5, 3.6, 6.2, .28, holes=slits, cx=cx)
        with at((cx, 0, 0)):
            slit(0, 9.8, 3.6, -8.7)
            window(0, 26.4, 2.2, 4, y=-8.6, bars=False, dim=True)
            slit(s * 6.3, 18, 3.2, -6.0)
        lathe([(8.55, 32.3), (8.55, 34.4)], "kstoneB:sett", (cx, 0, 0), n=20)
        corbels(8.6, 32.4, 10, cx, 0, 1.25)
        for dx, y, z in ((s * 8.2, -7.6, 1.5), (-s * 7.2, -8.3, 1.3)):
            rock(cx + dx, y, z, 3.4)
        ring(9.35, 34.2, 36.6, 2.4, 6, .22, cx=cx)
        lathe([(9.55, 36.6), (9.55, 37), (0, 37)], "kstoneC:sett", (cx, 0, 0), n=20)
        for i in range(8):
            a = i * 45 + 22.5
            merlon(cx + 8.5 * sin(rad(a)), -8.5 * cos(rad(a)), 36.9, 3.9, 1.7, 3.1, a)
        banner(cx - s * 1.2, 24.5, 5, 13.5, -9.55)
        ivy(cx + s * 5, 1, 17, -8.0, 14, 1.6, 1.2)
        tuft(cx - 5.6, -8.2, 1.2)
        tuft(cx + 4.5, -8.6, 1.0)
    # the wall between, with the arch
    holes = [(-8, 8, 0, 16.8), (-7, 7, 16.8, 19), (-4.6, 4.6, 19, 20.8)]
    for side in (0, 2):
        with face(side, 26, 14):
            courses(-13, 13, 0, 32, 3.5, 6.6, holes, 1.4)
            voussoirs(16, 16, 4, 2.0, 1.1, 11)
            for s in (-1, 1):
                for i in range(6):
                    dressed(s * 9.3, 0, i * 2.67 + 1.33, 1.8 + .5 * (i % 2), 2.5, .55, ch=.25)
            plate([(-8, 16)] + [(8 * cos(pi * i / 10), 16 + 4 * sin(pi * i / 10)) for i in range(11)], .5, WOODD, (0, 1.4, 0), (90, 0, 0), 0)
            block(0, -.3, 32.3, 24, .9, .9, "kstoneC:sett")
            for i in range(3):
                merlon(-7.2 + i * 7.2, .7, 32.6, 4.2, 1.8, 3.6)
            if side == 0:
                plate([(-2.2, 29), (-2.2, 26), (0, 23.6), (2.2, 26), (2.2, 29)], .5, "kstoneC:sett", (0, -.2, 0), (90, 0, 0), .15, seg=1)
                plate([(-1.5, 28.4), (-1.5, 26.2), (0, 24.6), (1.5, 26.2), (1.5, 28.4)], .3, "kred:cloth", (0, -.65, 0), (90, 0, 0), 0)
                block(0, -1.0, 26.8, 2.4, .16, .7, GOLD)
                bar((-12.6, -.9, 22.6), (12.6, -.9, 22.6), .7, WOOD)
                for x in (-11, -5.5, 5.5, 11):
                    block(x, -.55, 22.6, .5, 1.2, 1.1, IRON, .1)
            else:
                for x in (-6, 6):
                    window(x, 24, 2, 4, bars=False, dim=True)
    block(0, 0, 31.6, 24, 12, .8, "kstoneB:sett")
    block(0, 0, 16.4, 16.2, 12.2, .7, "kwoodD:planks")
    for y in (-4, 0, 4):
        block(0, y, 16.05, 16.3, 1.1, .4, WOOD, .1)
    for s in (-1, 1):
        with at((s * 8.32, 0, 0), (0, 0, -90 * s)):
            courses(-6.2, 6.2, 0, 16.2, 3.2, 6, (), 1.2)


def gategrille():
    xs = [-7.55 + i * 15.1 / 6 for i in range(7)]
    for x in xs:
        block(x, 0, 9.1, .6, .6, 15.8, IRON, .1)
        lathe([(0, 0), (.45, 1.1), (.3, 1.5), (0, 1.5)], IRON, (x, 0, 0), n=4)
    for z in (2.2, 5.6, 9, 12.4, 16.6):
        block(0, -.25, z, 16, .5, .65, "kiron:ironwork", .1)
        for x in xs:
            ico((x, -.55, z), .24, IRONL, 1)
    for s in (-1, 1):
        torus((s * 5.1, .1, 16.7), .25, .09, IRONL, (90, 0, 0), n=8, k=4)


# ---------------------------------------------------------------- towers and walls
def cornertower():
    ring(8.8, 0, 3.6, 1.8, 4.2, .25, stones=["kstoneB:sett"])
    lathe([(9.0, 3.6), (7.9, 4.8)], "kstoneC:sett", n=22)
    ring(7.6, 4.4, 27.6, 2.6, 4.0, .28, holes=[(20, 9, 10, 15), (-25, 9, 19, 24.5), (110, 9, 12, 17), (200, 9, 19, 24)])
    for a, z in ((20, 10.4), (-25, 19.4), (110, 12.4), (200, 19.4)):
        with at((0, 0, 0), (0, 0, a)):
            window(0, z, 1.8, 3.8, y=-7.65, bars=False, dim=True)
    lathe([(7.55, 27.3), (7.55, 29.4)], "kstoneB:sett", n=22)
    corbels(7.6, 27.4, 14, out=1.9)
    ring(9.2, 29.2, 36.4, 2.4, 4.2, .25, holes=[(a, 9, 30.5, 35.5) for a in range(0, 360, 45)])
    for a in range(0, 360, 45):
        with at((0, 0, 0), (0, 0, a)):
            window(0, 31.2, 1.6, 3.2, y=-9.2, bars=False, dim=True, sill=False)
    lathe([(9.6, 36.2), (9.6, 36.8), (0, 36.8)], "kstoneC:sett", n=24)
    cone(9.95, 36.9, 46.6, 8)
    lathe([(.8, 45.9), (.3, 46.8), (0, 47)], "kgold:coat", n=8)
    cyl((0, 0, 48), .2, 4, IRON, b=0, n=6)
    ico((0, 0, 49.75), .25, "kgold:coat", 1)
    for m, z0, z1 in ((RED, 48.3, 49.7), (GOLD, 46.9, 48.3)):
        xs = [0, 1.8, 3.6, 5.4, 6.8]
        k = lambda x, z: (x, .5 * math.sin(x * 1.3), 48.3 + (z - 48.3) * (1 - x / 9) - .05 * x)
        for a, b in zip(xs, xs[1:]):
            for y in (-.05, .05):
                v = [(p[0], p[1] + y, p[2]) for p in (k(a, z0), k(b, z0), k(b, z1), k(a, z1))]
                quadface(v if y < 0 else v[::-1], m)
    for a in range(20, 360, 52):
        rock(8.2 * sin(rad(a)), -8.2 * cos(rad(a)), 1.1, 2.6)
    ivy(-4.3, 1, 22, -6.4, 70, 1.6, 1.0)
    ivy(6.0, 1, 11, -4.7, 26, 1.0, .9)
    for x, y in ((-6.6, -6.3), (3, -8.6), (8.2, -3), (-8.6, 2)):
        tuft(x, y, 1.2)


def ringwall():
    with at((0, .3, 0)):
        courses(-20, 20, 0, 20.4, 2.6, 5.4, (), 1.7)
    with at((0, 3.7, 0), (0, 0, 180)):
        courses(-20, 20, 0, 20.4, 2.6, 5.4, (), 1.7)
    block(0, 2, 20.55, 40, 4, .4, "kstoneC:sett")
    for i in range(5):
        x = -16 + i * 8
        block(x, 3.0, 22.0, 4.6, 2.0, 2.8, pick(STONES), .2)
        block(x, 3.0, 23.7, 4.9, 2.0, .6, "kstoneC:sett")
    # the walkway on posts and the stair up to it
    for l, r in ((-20, 6), (17, 20)):
        n = max(1, round((r - l) / 3))
        for i in range(n):
            block(l + (i + .5) * (r - l) / n, -1.9, 15.75, (r - l) / n - .07, 4.2, .5, pick([WOODL, "kwood:planks"]))
        block((l + r) / 2, -3.6, 15.15, r - l, .7, .8, WOOD)
    for x in (-19.4, -10, -.6, 5.6, 18.9):
        block(x, -3.5, 7.4, .9, .9, 14.8, WOOD, .14 if x < 0 else 0)
        bar((x, -3.3, 11.4), (x, .2, 14.9), .55, WOODD)
        block(x, -1.6, 15.2, .7, 3.8, .7, WOODD)
    for l, r in ((-19.6, 6), (17, 19.6)):
        n = max(1, round((r - l) / 3.2))
        for i in range(n + 1):
            block(l + (r - l) * i / n, -3.7, 17.4, .5, .5, 3, WOOD)
        block((l + r) / 2, -3.65, 19, r - l, .6, .45, WOOD)
        block((l + r) / 2, -3.7, 17.6, r - l, .25, .35, WOODD)
    for i in range(12):
        x = 2.2 + i * 1.28
        z = 1.1 + i * 1.3
        block(x, -2.3, z, 1.55, 3.2, .45, WOODL)
    for y in (-3.8, -.8):
        bar((1.3, y, .35), (17.2, y, 15.6), .75, WOOD)
    for x, z in ((3, 2), (9, 7.8), (15, 13.5)):
        block(x, -3.8, z + 1.7, .4, .4, 3.2, WOOD)
    bar((3, -3.8, 5.3), (15, -3.8, 16.8), .42, WOOD)
    for x in (-19.4, -10, -.6, 5.6, 18.9):
        block(x, -3.5, .6, 1.6, 1.4, 1.2, pick(STONES), .25)
    ivy(-14.5, .5, 14, 0, 16, 1.8, 1.3)
    for x in (-17, -4, 9, 16):
        moss(x, -.3, .1, 3.5, .5, 3)
    for x in (-18, -5, 8, 19):
        tuft(x, -.9, 1.3)


def laid(l, r, z, h=2.6, w=4.0, holes=(), y=2.0, d=3.6, odd=0):
    """A row of big stones that go right through the wall."""
    spans = [(l, r)]
    for a, b in holes:
        spans = [q for x0, x1 in spans for q in ((x0, min(x1, a)), (max(x0, b), x1)) if q[1] - q[0] > .5]
    for x0, x1 in spans:
        n = max(1, round((x1 - x0) / w))
        cuts = [x0] + [x0 + (x1 - x0) * (k + (u(-.12, .12))) / n for k in range(1, n)] + [x1]
        for a, b in zip(cuts, cuts[1:]):
            block((a + b) / 2, y + u(-.12, .12), z + h / 2, b - a - .1, d + u(-.25, .25), h - .06, pick(STONES), .42)


def ringwallbroken():
    ends = [(-20, -8), (-20, -8), (-20, -8.4), (-20, -9.4), (-20, -9.8), (-20, -10.2), (-20, -10.6), (-19.4, -11.2), (-17.6, -12.4)]
    for i, (l, r) in enumerate(ends):
        hole = [(-16.4, -12.4)] if 4 <= i <= 6 else []
        laid(l, r, i * 2.45, 2.45, 3.6, hole, odd=i)
    for side, turn in ((.55, 0), (3.45, 180)):
        with at((-14.4, side, 0), (0, 0, turn)):
            voussoirs(3.8, 15.6, 1.9, 1.2, 1.2, 7, 0)
    block(-14.4, 2, 9.6, 5.4, 4.4, .7, "kstoneC:sett", .24)
    for i, (l, r) in enumerate([(8, 20), (9.4, 20), (14.6, 20), (16.6, 20)]):
        laid(l, r, i * 2.45, 2.45, 3.6, odd=i)
    for x, z, s in ((-9.2, 8.2, 1.9), (-10.2, 17.9, 1.7), (-15.6, 22.9, 1.8), (11.5, 5.4, 2.3), (19, 10.3, 1.8)):
        rock(x, 2, z, s)
    for x, y, s in ((-19, -.8, 2.8), (-16, -.9, 2.2), (-9.4, -1.2, 2.0), (-12.5, -1.3, 1.7),
                    (9.8, -1.8, 3.4), (13.2, -2.2, 3.0), (16.4, -1.4, 3.6), (18.4, -2.3, 2.6), (11.4, -.6, 2.6), (14.6, -.5, 2.2), (9.3, 2, 2.0)):
        rock(x, max(-4 + s * .72, y), s * .33, s)
    for x, y, z, s in ((11.2, -1.4, 2.4, 2.6), (15.2, -1.1, 2.7, 2.4), (17.8, -1.6, 2.4, 2.0)):
        rock(x, y, z, s)
    for x, y in ((-7, 1), (-5.8, 2.6), (6.6, .2), (7.2, -2.2), (5.6, 2.4), (-6.8, -1.4)):
        rock(x, y, .25, u(.8, 1.2))
    ivy(-18.4, .5, 17, .15, 22, 1.5, 1.3)
    for x, z in ((-17, 2.45), (12, 4.9), (-13, 9.95), (17.5, 9.8), (-10, 7.35)):
        moss(x, .6, z, 2.6, .8, 6)
    for x, y in ((-19, -1.8), (-10.5, -2.4), (-15, -2.2), (9.5, -3.0), (19, -3.0), (13, 3.2), (-13, 3.2), (16, 3.3)):
        tuft(x, y, 1.3)


# ---------------------------------------------------------------- the drawbridge
def chain(a, b, step=1.5):
    a, b = Vector(a), Vector(b)
    n = max(2, round((b - a).length / step))
    d = (b - a) / n
    x = d.normalized()
    side = x.cross(Vector((0, 0, 1))).normalized()
    other = x.cross(side)
    for i in range(n):
        c = a + d * (i + .5)
        y = (side + other).normalized() if i % 2 == 0 else (side - other).normalized()
        l, w = d.length * .66, .5
        pts = [c + x * p + y * q for p, q in ((l, w * .55), (l * .55, w), (-l * .55, w), (-l, w * .55), (-l, -w * .55), (-l * .55, -w), (l * .55, -w), (l, -w * .55))]
        sweep(pts, .2, IRON if i % 2 else IRONL, 4, closed=True)


def drawbridge():
    for i in range(20):
        y = -15 + (i + .5) * 1.5
        block(0, y, .4, 13.6 + u(-.3, .3), 1.42, .62 + u(-.04, .08), pick([WOODL, "kwood:planks", "kwood:planks"]), .1)
    for s in (-1, 1):
        block(s * 6.75, 0, .6, .9, 30, 1.0, WOODD, .16)
        for y in (-9, 0, 9):
            block(s * 6.75, y, 1.15, 1.0, 1.1, .25, IRON)
        ico((s * 6.6, 11.6, 1.3), .55, IRONL, 1)
        torus((s * 6.6, 11.6, 1.6), .5, .16, IRON, (90, 0, 90), n=8, k=4)
    for y in (-6, 5, 14.4):
        block(0, y, .76, 13.2, .7, .12, IRON)
    for s in (-1, 1):
        x = s * 9.25
        with at((x, -12.5, 0)):
            block(0, 0, 1.1, 3.5, 5, 2.2, "kstoneB:sett", .4)
            for side in range(4):
                with face(side, 3, 3.6):
                    courses(*((-1.5, 1.5) if side % 2 == 0 else (-1.8, 1.8)), 2.2, 15, 2.15, 2.6 if side % 2 == 0 else 2.2, (), .5, out=.22)
            block(0, 0, 8.6, 2.2, 2.8, 13, MORTAR)
            block(0, 0, 15.4, 3.7, 4.4, .8, "kstoneC:sett", .25)
            for ey in (-1, 1):
                merlon(0, ey * 1.35, 15.7, 3.1, 1.4, 2.3)
        block(s * 9.4, -9.0, 1.3, 2.9, 2.2, 2.6, DARK, .4)
        block(s * 9.4, -9.0, 3.0, 2.3, 1.8, 1.1, pick(STONES), .35)
        block(s * 9.5, -7.2, .7, 2.4, 1.8, 1.4, pick(STONES), .35)
        tuft(s * 9.9, -9.2, 1.0)
        tuft(s * 9.6, -14.0, .8)
        chain((s * 7.0, -11.2, 14.4), (s * 6.6, 11.4, 1.9))
        torus((s * 7.3, -11.3, 14.5), .5, .18, IRONL, (0, 90, 0), n=8, k=4)
        block(s * 7.55, -11.6, 14.5, .5, 1.2, 1.2, IRON, .1)
    bar((-8, -12.5, 14.2), (8, -12.5, 14.2), 1.3, WOOD)
    for x in (-6.6, 6.6):
        block(x, -12.5, 14.2, .5, 1.45, 1.45, IRON, .08)
    for s in (-1, 1):
        bar((s * 7.8, -12.5, 10.8), (s * 4.4, -12.5, 13.8), .6, WOODD)


FORT = dict(Keep=keep, GateHouse=gatehouse, GateGrille=gategrille, CornerTower=cornertower, RingWall=ringwall,
            RingWallBroken=ringwallbroken, DrawBridge=drawbridge)
