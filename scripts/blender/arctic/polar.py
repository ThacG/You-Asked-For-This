"""The research station on its stilts (the landmark) and the radio mast."""
from snowkit import *  # noqa: F403

PANEL, PANELD = "ared:coat", "aredD:coat"


def red_module(x0, x1, y0, y1, z0, z1, windows=(), sides=2, back=2, door=None, snowtris=520, seed=1):
    """One red container of the station: ribbed walls, grey frame, lit windows, a roof heaped with snow."""
    w, d, cx, cy, h = x1 - x0, y1 - y0, (x0 + x1) / 2, (y0 + y1) / 2, z1 - z0
    block(cx, cy, (z0 + z1) / 2, w, d, h, PANELD)
    for face, long, off in (((0, 0, 0), w, (cx, y0)), ((0, 0, 180), w, (cx, y1)), ((0, 0, 90), d, (x1, cy)), ((0, 0, -90), d, (x0, cy))):
        with at((off[0], off[1], 0), face):
            n = max(3, int(long / 1.9))
            for i in range(n):
                block(-long / 2 + (i + .5) * long / n, -.18 - .05 * (i % 2), (z0 + z1) / 2, long / n - .42, .36, h - .5, pick([PANEL, PANEL, PANELD, "aredD:rust", "ared:rust"]))
                if i % 3 == 1:                                          # rust that has run down from the frame
                    block(-long / 2 + (i + .7) * long / n, -.42, z1 - .7 - (i % 2) * .5 - 1.0, .3, .1, 2.0 + (i % 2), "aorangeD:rust")
            for z in (z0 + .3, z1 - .3):
                block(0, -.3, z, long + .5, .6, .6, WHITE)
            for s in (-1, 1):
                block(s * long / 2, -.2, (z0 + z1) / 2, .75, .75, h, WHITE)
    for x in windows:
        window(x, z0 + 4.2, 5.0, 5.4, GREY, y0 - .34)
    for i in range(sides):
        for s, off in ((1, x1), (-1, x0)):
            with at((off, cy, 0), (0, 0, 90 * s)):
                window((i - (sides - 1) / 2) * d / sides * .9, z0 + 4.2, 3.8, 4.2, GREY, -.34)
    for i in range(back):
        with at((cx, y1, 0), (0, 0, 180)):
            window((i - (back - 1) / 2) * w / back * .8, z0 + 4.2, 3.6, 4.0, GREY, -.34)
    if door is not None:
        x = door
        block(x, y0 - .42, z0 + 3.5, 4.0, .5, 7.0, GREY, .16)
        block(x, y0 - .72, z0 + 3.3, 3.0, .3, 6.4, "agrey:coat", .08)
        block(x, y0 - .92, z0 + 4.7, 1.5, .2, 1.5, "g_warm")
        block(x + 1.0, y0 - 1.0, z0 + 3.0, .25, .3, .9, IRON)
        block(x, y0 - 1.2, z0 + 7.6, 5.0, 2.0, .35, IRON, .1)
        pad(x, y0 - 1.2, z0 + 7.75, 5.0, 2.0, .7, 90, seed, sag=False)
    block(cx, cy, z1 + .2, w + .9, d + .9, .45, IRON)
    for i, x in enumerate(windows):                               # snow on every sill and rust that creeps up from below
        block(x, y0 - .75, z0 + 1.55, 5.2, .8, .55, SNOW)
        block(x + (1.6 if i % 2 else -1.6), y0 - .44, z0 + 1.0, 1.5, .1, 1.1, "aorangeD:rust")
    pad(cx, cy, z1 + .38, w + 1.5, d + 1.5, 3.0, snowtris, seed)
    icicles((x0 - .3, y0 - .55, z1 + .15), (x1 + .3, y0 - .55, z1 + .15), int(w / 2.2), 3.0, .42, seed)
    icicles((x1 + .55, y0, z1 + .15), (x1 + .55, y1, z1 + .15), int(d / 4.5), 1.3, .22, seed + 1)
    icicles((x0 - .55, y0, z1 + .15), (x0 - .55, y1, z1 + .15), int(d / 5), 1.3, .22, seed + 2)


def rail(a, b, z, h=2.6, step=3.6):
    a, b = Vector((*a, z)), Vector((*b, z))
    n = max(1, round((b - a).length / step))
    for i in range(n + 1):
        p = a.lerp(b, i / n)
        block(p.x, p.y, z + h / 2, .34, .34, h, IRONL)
    for k in (h, h * .55):
        beam((a.x, a.y, z + k), (b.x, b.y, z + k), .28, IRONL)
    along = (b - a).normalized()
    for i in range(n):                                        # snow that lies along the top rail
        p = a.lerp(b, (i + .5) / n)
        long = (b - a).length / n * (.95 if i % 3 else .7)
        block(p.x, p.y, z + h + .36, long if abs(along.x) > .5 else .66, .66 if abs(along.x) > .5 else long, .48 + .14 * (i % 2), SNOW)


def lower_room():
    """The safe room between the stilts: 20 x 20 inside, one door of 6 x 8.5 in front."""
    H = 12.0
    for side, (cx, cy, turn) in enumerate(((0, -11, 0), (11, 0, 90), (0, 11, 180), (-11, 0, -90))):
        with at((cx, cy, 0), (0, 0, turn)):
            spans = [(-12, -3), (3, 12)] if side == 0 else [(-12, 12)] if side == 2 else [(-10, 10)]
            for a, b in spans:
                block((a + b) / 2, 0, H / 2, b - a, 1.6, H, "awood:planks")        # warm wood inside
                n = max(2, int((b - a) / 2.2))
                for i in range(n):
                    block(a + (i + .5) * (b - a) / n, -.9 - .05 * (i % 2), H / 2, (b - a) / n - .24, .36, H - .2, pick([PANEL, PANEL, "aredD:rust"]))
                block((a + b) / 2, -1.0, .45, b - a, .5, .9, IRON)
            if side == 0:
                block(0, 0, 10.25, 6, 1.6, 3.5, "awood:planks")
                block(0, -.9, 10.35, 5.9, .36, 3.2, PANEL, .1)
                for s in (-1, 1):
                    block(s * 3.45, -.8, 4.5, .9, 2.4, 9.0, GREY, .18)
                block(0, -.8, 8.95, 7.8, 2.4, .9, GREY, .18)
                pad(0, -1.2, 9.4, 7.8, 1.7, .6, 80, 5, sag=False)
                window(-8, 4.6, 2.6, 2.8, GREY, -1.15)
                window(8, 4.6, 2.6, 2.8, GREY, -1.15)
                lantern(4.9, -1.9, 6.0, .9)
                beam((4.9, -.9, 7.8), (4.9, -1.9, 7.8), .22, IRON)
    for x in (-12, 12):
        for y in (-12, 12):
            block(x * .985, y * .985, H / 2, 1.0, 1.0, H, IRON, .16)
    block(0, 0, 12.4, 24.8, 24.8, .8, IRON, .2)
    block(0, 0, .03, 20, 20, .06, "awoodD:planks")
    for i in range(8):                                       # floor boards
        block(-8.75 + i * 2.5, 0, .1, 2.3, 19.8, .1, pick([WOOD, "awoodL:planks"]))
    block(0, 0, 11.75, 20.6, 20.6, .5, "awoodD:planks")
    for y in (-5, 5):
        block(0, y, 11.35, 20.6, .9, .6, WOODD)
    for y in (-5, 5):
        beam((0, y, 11.2), (0, y, 10.4), .16, IRON)
        lantern(0, y, 9.6, .6)
    # a bench, shelves, a heater and crates along the walls
    for s in (-1, 1):
        block(s * 9.2, 1.5, 1.9, 1.7, 9, .45, WOODL)
        for y in (-2.5, 5.5):
            block(s * 9.2, y, .85, 1.5, .5, 1.7, WOODD)
    block(-5.5, 9.4, 4.4, 7, 1.5, .35, WOODL)
    block(-5.5, 9.4, 6.9, 7, 1.5, .35, WOODL)
    for x in (-8.7, -2.3):
        block(x, 9.4, 3.6, .35, 1.4, 7.2, WOODD)
    for i, x in enumerate((-7.6, -5.9, -4.0)):
        parcel(x, 9.4, 4.55, 1.3, 1.1, 1.1 + .2 * (i % 2), ribbon=pick(["aribR:cloth", "aribG:cloth"]), bow=False)
        parcel(x + .4, 9.4, 7.05, 1.2, 1.1, 1.0, bow=False)
    lathe([(1.3, 0), (1.45, 2.8), (1.1, 3.3), (0, 3.4)], IRON, (8.4, 8.4, 0), n=10)
    block(8.4, 7.0, 1.5, 1.1, .2, .9, "g_warm")
    beam((8.4, 8.4, 3.3), (8.4, 8.4, 11.6), .7, IRON)


def stilts():
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 26, sy * 17
            block(x, y, 11.3, 4.2, 4.2, 22.0, "agrey:coat", .7)
            block(x, y, 12.0, 4.8, 4.8, 1.0, IRON, .14)
            block(x, y, 2.0, 5.8, 5.8, 4.2, CONC, .9)
            pad(x, y, 4.1, 5.8, 5.8, 1.3, 70, int(sx * 3 + sy + 8), sag=True, lumps=2)
            drift(x, y, 8.0, 8.0, 1.8, 56, int(sx * 5 + sy + 17))
            icicles((x - 2.2, y - 2.3, 11.5), (x + 2.2, y - 2.3, 11.5), 3, 1.8, .26, int(sx + sy + 4))
    for sx in (-1, 1):                                        # crosses on the sides, over everybody's head
        x = sx * 26
        beam((x, -17, 10.5), (x, 17, 21.6), 1.3, IRON)
        beam((x, 17, 10.5), (x, -17, 21.6), 1.3, IRON)
        beam((x, -17, 11), (x, 17, 11), 1.1, IRON)
    for sy in (-1, 1):
        y = sy * 17
        for s in (-1, 1):
            beam((s * 26, y, 11.5), (s * 14, y, 21.8), 1.4, IRON)
            beam((s * 26, y, 21.8), (s * 14, y, 12.6), 1.4, IRON)
            beam((s * 14, y, 21.8), (s * 14, y, 12.6), 1.2, IRON)
        beam((-26, y, 12.6), (26, y, 12.6), 1.2, IRON)
    for x in (-8, 8):                                         # the room carries the middle of the deck
        for y in (-8, 8):
            block(x, y, 17.4, 1.2, 1.2, 9.6, IRONL, .2)
    for y in (-8, 8):
        beam((-8, y, 13), (8, y, 21.8), .6, IRON)
        beam((8, y, 13), (-8, y, 21.8), .6, IRON)


def deck():
    block(0, 1.5, 22.6, 61, 40, 1.2, IRON, .25)
    for y in (-18.4, 21.3):
        block(0, y, 22.5, 61.4, .7, 1.7, IRONL, .2)
    for x in (-30.4, 30.4):
        block(x, 1.5, 22.5, .7, 40.4, 1.7, IRONL, .2)
    for i in range(13):
        block(-27 + i * 4.5, 1.5, 21.75, .7, 39.4, .6, IRONL)
    rail((-30.3, -18.4), (3, -18.4), 23.3)
    rail((11, -18.4), (30.3, -18.4), 23.3)
    rail((-30.3, -18.4), (-30.3, 21.3), 23.3)
    rail((30.3, -18.4), (30.3, 21.3), 23.3)
    rail((-30.3, 21.3), (30.3, 21.3), 23.3)
    for i in range(11):
        drift(-28 + i * 5.5 + (7 if i == 6 else 0), -17.6, 4.8, 2.2, .6, 27, 100 + i, 23.2)
    for x, y in ((-29, -8), (-29, 6), (-29, 18), (29, -4), (29, 12), (-14, 20), (6, 20), (22, 20)):
        drift(x, y, 3.4, 4.4, .9, 60, int(x + y + 60), 23.2)
    for i, (a, b) in enumerate((((-30.2, -18.9, 21.8), (2, -18.9, 21.8)), ((11, -18.9, 21.8), (30.2, -18.9, 21.8)), ((31.0, -17, 21.8), (31.0, 20, 21.8)), ((-31.0, -17, 21.8), (-31.0, 20, 21.8)))):
        icicles(a, b, int(abs(b[0] - a[0] + b[1] - a[1]) / 1.9), 2.6, .34, 30 + i)


def stairs():
    """Down along the front, from the deck to a landing at the right."""
    top, foot = Vector((5.0, -20.2, 23.2)), Vector((27.8, -20.2, .4))
    for i in range(20):
        p = top.lerp(foot, (i + .5) / 20)
        block(p.x, p.y, p.z, 1.5, 3.7, .32, IRONL)
        block(p.x + .1, p.y, p.z + .24, 1.2, 3.1, .18, SNOW)
    for y in (-22.0, -18.3):
        beam((top.x - .4, y, top.z - .2), (foot.x + .4, y, foot.z - .2), .7, IRON, 1.5)
        for i in range(6):
            p = top.lerp(foot, i / 5)
            block(p.x, y, p.z + 1.6, .45, .45, 3.2, IRONL)
        beam((top.x, y, top.z + 3.1), (foot.x, y, foot.z + 3.1), .55, IRONL)
        beam((top.x, y, top.z + 3.55), (foot.x, y, foot.z + 3.55), .5, SNOW, .3)
    block(5.0, -19.4, 22.9, 3.0, 3.4, .5, IRON)
    block(28.6, -20.2, .35, 3.0, 3.8, .7, CONC, .2)
    drift(28.8, -20.2, 4.0, 3.5, .7, 60, 44)


def radome(x, y, z):
    """The white dome of the radar on its round tower."""
    lathe([(6.2, 0), (6.2, .6), (5.2, .8), (5.2, 3.0), (5.8, 3.2), (5.8, 3.8), (0, 3.8)], [IRON, IRON, RED, IRON, IRON, IRON], (x, y, z), n=16)
    for i in range(8):
        a = i * pi / 4 + pi / 8
        with at((x + 5.2 * cos(a), y + 5.2 * sin(a), z + 1.9), (0, 0, math.degrees(a) + 90)):
            block(0, -.08, 0, 2.0, .24, 1.7, GREY)
            block(0, -.22, 0, 1.55, .1, 1.3, "g_warm")
    ring_r = 6.3
    for i in range(20):
        a, b = i * pi / 10, (i + 1) * pi / 10
        block(x + ring_r * cos(a), y + ring_r * sin(a), z + 4.7, .22, .22, 1.9, IRONL)
        beam((x + ring_r * cos(a), y + ring_r * sin(a), z + 5.6), (x + ring_r * cos(b), y + ring_r * sin(b), z + 5.6), .24, IRONL)
    lathe([(0, 3.8), (6.4, 3.8), (6.4, 4.2), (0, 4.2)], IRON, (x, y, z), n=20)
    ico((x, y, z + 9.6), 6.8, "awhite:coat", 3, 0, .6, (0, 0, 8), 1, True)
    ico((x, y, z + 15.0), (3.6, 3.6, 1.2), SNOW, 2, .1, 1.0, angle=75)


def station():
    stilts()
    lower_room()
    deck()
    red_module(-28.5, -10, -14, 13, 23.2, 34.2, windows=(-22.6, -15.4), sides=2, back=3, snowtris=300, seed=2)
    red_module(-9.6, 13, -16.2, 12, 23.2, 35.4, windows=(-5.6, 9.0), sides=1, back=3, door=2.0, snowtris=300, seed=3)
    red_module(13.4, 28.0, -13, 15, 23.2, 33.4, windows=(17.4, 23.6), sides=2, back=2, snowtris=260, seed=4)
    # the radar tower stands on the middle module, the grey observation room beside it
    radome(6.5, -1.0, 36.0)
    block(-9.5, 1.5, 39.1, 15, 15, 5.6, "agrey:coat", .25)
    for x in (-13.5, -9.5, -5.5):
        window(x, 38.0, 2.6, 2.4, IRON, -6.0, sill=False, cross=(1, 0))
    for s in (-1, 1):
        with at((-9.5 + s * 7.5, 1.5, 0), (0, 0, 90 * s)):
            window(0, 38.0, 4.0, 2.4, IRON, 0, sill=False, cross=(2, 0))
    block(-9.5, 1.5, 42.1, 16, 16, .45, IRON)
    pad(-9.5, 1.5, 42.3, 15.6, 15.6, 1.2, 300, 9)
    icicles((-17.2, -6.4, 42.0), (-1.8, -6.4, 42.0), 11, 1.4, .22, 12)
    block(20.5, 2, 35.6, 7, 9, 3.2, "agrey:coat", .25)
    pad(20.5, 2, 37.2, 7.4, 9.4, .9, 180, 14)
    for i in range(3):
        block(20.5, -2.65, 34.6 + i * .8, 5, .2, .35, IRON)
    for x, y, z in ((-25, 8, 34.2), (25, -5, 33.4), (9, 8, 35.4)):          # stove pipes
        lathe([(.8, 0), (.8, 3.2), (1.1, 3.4), (1.1, 4.0), (0, 4.0)], IRON, (x, y, z), n=8)
        ico((x, y, z + 4.0), (1.0, 1.0, .5), SNOW, 1, .1, 1, angle=70)
    # aerials and a dish
    for x, y, h in ((-24, -3, 52), (-20.5, 5, 48)):
        z0 = 34.4
        beam((x, y, z0), (x, y, h - .4), .38, IRONL)
        for k, w in ((.62, 3.4), (.8, 2.6), (.93, 1.6)):
            beam((x - w / 2, y, z0 + (h - z0) * k), (x + w / 2, y, z0 + (h - z0) * k), .2, IRONL)
        ico((x, y, h - .4), .4, "abred:shiny", 1)
        for s in (-1, 1):
            beam((x, y, z0 + (h - z0) * .55), (x + s * 3, y - 2, z0 + 1.0), .09, IRON)
    block(-16, -6, 35.9, .7, .7, 3.4, IRON)
    with at((-16, -7, 38.0), (68, 0, -20)):
        lathe([(0, 0), (1.5, .25), (2.6, .9), (2.75, 1.1), (2.4, 1.0), (0, .4)], "awhite:coat", n=14)
        beam((0, 0, .3), (0, 0, 2.6), .2, IRON)
    block(-16, -6.4, 37.3, .5, 1.4, .5, IRON)
    stairs()
    for x, y in ((-12.0, -14.2), (4.4, -16.4), (14.6, -13.2)):    # warm lamps on the walls beside the doors and corners
        block(x, y, 30.6, .8, .5, 1.1, "g_warm")
        block(x, y, 31.3, 1.1, .7, .3, IRON)
    for x, y in ((2.6, -5), (10.4, -5), (2.6, 3), (10.4, 3)):    # the radar tower stands on its own frame
        block(x, y, 36.4, .7, .7, 1.6, IRON)
    # red warning lamps and oil drums under the deck
    for x, y in ((-29.8, -18.2), (29.8, -18.2)):
        block(x, y, 26.2, .6, .6, .7, "g_red")
    for x, y, m in ((-20, 15, "aredD:coat"), (-23, 14, "airon:coat"), (19, 15.5, "aorange:coat"), (-21.6, 17.2, "aorange:coat")):
        lathe([(0, 0), (1.3, 0), (1.45, .25), (1.3, .55), (1.3, 2.4), (1.45, 2.7), (1.3, 3.4), (0, 3.4)], [m, IRON, IRON, m, IRON, m, m], (x, y, 0), n=10)
        ico((x, y, 3.4), (1.1, 1.1, .5), SNOW, 1, .15, 1, angle=70)
    for x, y, w, d in ((-12.8, -13.4, 6, 4), (10.5, -13.2, 7, 3.6), (-14, 6, 5, 8), (14.2, 4, 5, 10), (-6, 14.6, 9, 4.6), (7, 14.4, 8, 4)):
        drift(x, y, w, d, 1.2, 36, int(x * 3 + y + 200))


def mast():
    """A tapering lattice mast in red and white with three dishes and a red lamp on top."""
    H, B, T = 52.0, 3.75, 1.1
    def corner(i, z):
        k = B + (T - B) * z / H
        return Vector((((-1, -1), (1, -1), (1, 1), (-1, 1))[i][0] * k, ((-1, -1), (1, -1), (1, 1), (-1, 1))[i][1] * k, z))
    zs = [2.0]
    while zs[-1] < H - 2:
        zs.append(min(H, zs[-1] + max(3.6, 6.4 - len(zs) * .3)))
    zs[-1] = H
    for i, (a, b) in enumerate(zip(zs, zs[1:])):
        m = "abred:coat" if i % 3 != 1 else "awhite:coat"
        for c in range(4):
            beam(corner(c, a), corner(c, b), .85, m)
            beam(corner(c, a), corner((c + 1) % 4, b), .46, m)
            beam(corner(c, b), corner((c + 1) % 4, b), .55, m)
    for c in range(4):
        p = corner(c, 2)
        block(p.x * 1.06, p.y * 1.06, 1.15, 1.9, 1.9, 2.4, CONC, .35)
        ico((p.x * 1.06, p.y * 1.06, 2.35), (1.25, 1.25, .65), SNOW, 1, .16, 1, angle=75, seed=c)
        drift(p.x * 1.04, p.y * 1.04, 2.2, 2.2, .6, 50, c + 2)
    block(0, 0, H + .15, 2.8, 2.8, .35, IRON)
    pad(0, 0, H + .28, 2.6, 2.6, .5, 50, 6, sag=False)
    beam((0, 0, H), (0, 0, 54.6), .9, IRON)
    lathe([(0, 0), (1.6, 0), (1.6, .5), (0, .5)], IRON, (0, 0, 54.2), n=10)
    ico((0, 0, 55.9), (1.7, 1.7, 1.9), "g_red", 2, angle=50)
    for x, z, a, r in ((1.5, 44.5, 22, 2.8), (-1.5, 35.5, -28, 2.9)):
        with at((x, -1.7, z), (90, 0, a)):
            lathe([(0, 0), (r * .6, .25), (r, .9), (r * 1.05, 1.15), (r * .9, 1.05), (0, .4)], "awhite:coat", n=16)
            lathe([(r * 1.07, .9), (r * 1.09, 1.2), (r * .97, 1.2)], IRON, n=16)
            beam((0, 0, .3), (0, 0, 2.2), .3, IRON)
            ico((0, 0, 2.2), .5, "abred:coat", 1)
            beam((0, 0, -.1), (0, 0, -1.2), .7, IRON)
        k = B + (T - B) * z / H
        beam((x, -1.2, z), (math.copysign(k, x), -k, z), .55, IRON)
    for z in (20.0, 31.0):
        icicles((-2.2, -2.3, z), (2.2, -2.3, z), 4, 1.0, .16, int(z))
    for z, s in ((zs[3], 1), (zs[6], -1)):
        k = B + (T - B) * z / H
        pad(0, -k, z + .1, k * 2, .7, .45, 60, int(z), sag=False)


MODELS = {"PolarStation": station, "RadioMast": mast}
