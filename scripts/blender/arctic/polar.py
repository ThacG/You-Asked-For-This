"""The research station on its stilts (the landmark) and the radio mast."""
from snowkit import *  # noqa: F403

PANEL, PANELD = "asred:panel", "asredD:panel"
LEG, LEGL = "asteelD:steelworn", "asteelM:steelworn"


def red_module(x0, x1, y0, y1, z0, z1, windows=(), sides=2, back=2, door=None, snowtris=520, seed=1):
    """One red container of the station: ribbed walls, grey frame, lit windows, a roof heaped with snow."""
    w, d, cx, cy, h = x1 - x0, y1 - y0, (x0 + x1) / 2, (y0 + y1) / 2, z1 - z0
    block(cx, cy, (z0 + z1) / 2, w, d, h, PANELD)
    for face, long, off in (((0, 0, 0), w, (cx, y0)), ((0, 0, 180), w, (cx, y1)), ((0, 0, 90), d, (x1, cy)), ((0, 0, -90), d, (x0, cy))):
        with at((off[0], off[1], 0), face):
            n = max(3, int(long / 2.3))
            for i in range(n):
                block(-long / 2 + (i + .5) * long / n, -.18 - .05 * (i % 2), (z0 + z1) / 2, long / n - .42, .36, h - .5, pick([PANEL, PANEL, PANELD, "aredD:rust", "ared:rust"]))
                if i % 3 == 1:                                          # rust that has run down from the frame
                    block(-long / 2 + (i + .7) * long / n, -.42, z1 - .7 - (i % 2) * .5 - 1.0, .3, .1, 2.0 + (i % 2), "aorangeD:rust")
            for i in range(max(2, int(long / 4.6))):                    # streaks from the frame, dents and a welded patch
                x = -long / 2 + (i + u(.15, .85)) * long / max(2, int(long / 4.6))
                drop = u(1.6, h * .62)
                block(x, -.45, z1 - .6 - drop / 2, u(.14, .34), .08, drop, pick(["aorange:rust", "aorangeD:rust", "awoodD:rust"]))
                if i % 2 == 0:
                    plate(arcpts(u(.55, .85), 0, 360, 6)[:-1], .06, "asredD:rust", (x + u(-.6, .6), -.46, z0 + u(1.0, h - 2.0)), (90, 0, u(0, 60)), 0)
                if i % 3 == 1:
                    block(x - .8, -.5, z0 + 1.4, 1.6, .1, 1.5, "asteelM:rust")
            for z in (z0 + .3, z1 - .3):
                block(0, -.3, z, long + .5, .6, .6, WHITE)
            for s in (-1, 1):
                block(s * long / 2, -.2, (z0 + z1) / 2, .75, .75, h, WHITE)
    for x in windows:
        window(x, z0 + 4.6, 4.2, 4.4, GREY, y0 - .34)
    for i in range(sides):
        for s, off in ((1, x1), (-1, x0)):
            with at((off, cy, 0), (0, 0, 90 * s)):
                window((i - (sides - 1) / 2) * d / sides * .9, z0 + 4.2, 3.8, 4.2, GREY, -.34, sill=False)
    for i in range(back):
        with at((cx, y1, 0), (0, 0, 180)):
            window((i - (back - 1) / 2) * w / back * .8, z0 + 4.2, 3.6, 4.0, GREY, -.34, sill=False, cross=(1, 0))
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
        block(x, y0 - .75, z0 + 2.45, 4.4, .8, .55, SNOW)
        block(x + (1.6 if i % 2 else -1.6), y0 - .44, z0 + 1.0, 1.5, .1, 1.1, "aorangeD:rust")
    pad(cx, cy, z1 + .38, w + 1.5, d + 1.5, 3.0, snowtris, seed)
    icicles((x0 - .3, y0 - .55, z1 + .15), (x1 + .3, y0 - .55, z1 + .15), int(w / 2.9), 3.0, .42, seed)
    icicles((x1 + .55, y0, z1 + .15), (x1 + .55, y1, z1 + .15), int(d / 4.5), 1.3, .22, seed + 1)
    icicles((x0 - .55, y0, z1 + .15), (x0 - .55, y1, z1 + .15), int(d / 5), 1.3, .22, seed + 2)


def rail(a, b, z, h=2.6, step=4.6):
    a, b = Vector((*a, z)), Vector((*b, z))
    n = max(1, round((b - a).length / step))
    for i in range(n + 1):
        p = a.lerp(b, i / n)
        block(p.x, p.y, z + h / 2, .4, .4, h, LEG)
    for k in (h, h * .55):
        beam((a.x, a.y, z + k), (b.x, b.y, z + k), .32, LEG)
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


def leg(x, y, seed):
    """One steel leg: an I section on a bolted plate and a concrete foot, with a cap under the deck."""
    block(x, y, .7, 5.4, 5.4, 1.6, CONC, .4)
    block(x, y, 1.75, 4.2, 4.2, .5, IRON)
    for k in (-1, 1):                                             # knee struts onto the foot plate
        beam((x + 2.1 * k, y, 2.0), (x + 1.0 * k, y, 4.4), .4, LEG)
    block(x, y, 12.0, 1.0, 2.2, 20.4, LEG)                        # web and two flanges
    for s in (-1, 1):
        block(x + s * .95, y, 12.0, .6, 2.9, 20.4, LEG)
        block(x + s * 1.3, y, 6.0, .2, 2.6, .8, LEGL)
    block(x, y, 21.7, 3.8, 3.8, .9, LEG)
    pad(x, y, 1.4, 5.3, 5.3, .7, 40, seed, sag=False, lumps=2)
    drift(x, y, 7.6, 7.6, 1.4, 32, seed + 17)
    for s in (-1, 1):
        block(x + s * .95, y, 11.55 + .9, .85, 3.0, .35, SNOW)


def brace(a, b, w=1.0):
    beam(a, b, w, LEG)


def node(x, y, z, turn):
    """The plate that the struts are bolted to."""
    with at((x, y, z), (0, 0, turn)):
        block(0, 0, 0, 2.4, .5, 2.4, LEGL)
        for bx in (-.6, .6):
            block(bx, 0, bx, .35, .75, .35, IRON)


def stilts():
    xs = (-26, -14, 14, 26)
    for i, x in enumerate(xs):
        for y in (-17, 17):
            leg(x, y, int(i * 7 + y + 40))
    lo, hi = 11.6, 21.4
    for y in (-17, 17):
        for a, b in ((-26, -14), (14, 26)):                      # crossed bays beside the middle
            brace((a, y, lo), (b, y, hi), 1.2)
            brace((a, y + .25, hi), (b, y + .25, lo), 1.2)
            node((a + b) / 2, y + .12, (lo + hi) / 2, 0)
        brace((-14, y, lo), (0, y, hi), 1.1)                      # a wide middle bay braced to the middle
        brace((0, y, hi), (14, y, lo), 1.1)
        node(0, y, hi - .9, 0)
        for a, b in zip(xs, xs[1:]):
            brace((a, y, lo), (b, y, lo), 1.1)
            beam((a + 1.2, y, lo + .72), (b - 1.2, y, lo + .72), .6, SNOW, .3)
        brace((-26, y, hi), (26, y, hi), 1.1)
    for x in (-26, -14, 14, 26):                                  # crosses on the sides, over everybody's head
        brace((x, -17, lo), (x, 17, hi), 1.1)
        brace((x + .25, 17, lo), (x + .25, -17, hi), 1.1)
        brace((x, -17, lo), (x, 17, lo), 1.0)
        node(x + .12, 0, (lo + hi) / 2, 90)
    for x in (-8, 8):                                             # the room carries the middle of the deck
        for y in (-8, 8):
            block(x, y, 17.4, 1.4, 1.4, 9.6, LEG)
    for y in (-8, 8):
        brace((-8, y, 13), (8, y, 21.8), .7)
        brace((8, y, 13), (-8, y, 21.8), .7)


def deck():
    block(0, 1.5, 22.6, 61, 40, 1.2, IRON, .25)
    for y in (-18.4, 21.3):
        block(0, y, 22.4, 61.4, .7, 1.9, LEG, .2)
    for x in (-30.4, 30.4):
        block(x, 1.5, 22.4, .7, 40.4, 1.9, LEG, .2)
    for i in range(13):
        block(-27 + i * 4.5, 1.5, 21.75, .7, 39.4, .6, LEG)
    rail((-30.3, -18.4), (3, -18.4), 23.3)
    rail((11, -18.4), (30.3, -18.4), 23.3)
    rail((-30.3, -18.4), (-30.3, 21.3), 23.3)
    rail((30.3, -18.4), (30.3, 21.3), 23.3)
    rail((-30.3, 21.3), (30.3, 21.3), 23.3)
    for i in range(11):
        drift(-28 + i * 5.5 + (7 if i == 6 else 0), -17.6, 4.8, 2.2, .6, 20, 100 + i, 23.2)
    for x, y in ((-29, -8), (-29, 6), (-29, 18), (29, -4), (29, 12), (-14, 20), (6, 20), (22, 20)):
        drift(x, y, 3.4, 4.4, .9, 32, int(x + y + 60), 23.2)
    for i, (a, b) in enumerate((((-30.2, -18.9, 21.6), (2, -18.9, 21.6)), ((11, -18.9, 21.6), (30.2, -18.9, 21.6)), ((31.0, -17, 21.6), (31.0, 20, 21.6)), ((-31.0, -17, 21.6), (-31.0, 20, 21.6)))):
        icicles(a, b, int(abs(b[0] - a[0] + b[1] - a[1]) / 3.6), 2.6, .34, 30 + i)


def stairs():
    """Down along the front, from the deck to a landing at the right: a wide flight, plate stringers, two rails."""
    top, foot = Vector((5.0, -22.3, 23.0)), Vector((27.8, -22.3, .5))
    for i in range(19):
        p = top.lerp(foot, (i + .7) / 20)
        block(p.x, p.y, p.z, 1.35, 7.6, .34, LEGL)
        block(p.x + .66, p.y, p.z, .16, 7.6, .46, IRON)                # the dark front edge of the tread
        block(p.x - .25, p.y + (.4 if i % 3 else -.5), p.z + .26, .76, 5.6 + .8 * (i % 2), .2, SNOW)
    for y in (-26.2, -18.4):
        beam((top.x - .4, y, top.z - .25), (foot.x + .4, y, foot.z - .1), .45, LEG, 2.1)
        for i in range(5):
            p = top.lerp(foot, i / 4)
            block(p.x, y, p.z + 2.0, .5, .5, 3.8, LEG)
        for k, w in ((3.9, .65), (2.3, .35)):
            beam((top.x, y, top.z + k), (foot.x, y, foot.z + k), w, LEG)
        beam((top.x, y, top.z + 4.3), (foot.x, y, foot.z + 4.3), .45, SNOW, .22)
    block(4.6, -22.3, 22.8, 3.4, 8.4, .6, LEG)                         # the landing at the top
    block(3.1, -26.1, 24.9, .5, .5, 3.8, LEG)
    beam((3.1, -26.2, 26.9), (top.x, -26.2, 26.9), .65, LEG)
    for y in (-26.0, -18.6):                                          # posts under the stair
        p = top.lerp(foot, .45)
        block(p.x, y, (p.z - 1) / 2, .8, .8, p.z - 1, LEG)
        beam((p.x, y, 1.0), (top.lerp(foot, .7).x, y, top.lerp(foot, .7).z - 1), .5, LEG)
    block(28.6, -22.3, .35, 3.0, 8.8, .7, CONC, .2)
    drift(28.9, -22.3, 4.0, 7.4, .7, 24, 44)


def radome(x, y, z):
    """The white dome of the radar on a raised steel stand with a railed platform."""
    top = z + 4.2
    for k in range(4):
        a, b = k * pi / 2 + pi / 4, (k + 1) * pi / 2 + pi / 4
        p, q = (x + 6.4 * cos(a), y + 6.4 * sin(a)), (x + 6.4 * cos(b), y + 6.4 * sin(b))
        beam((*p, z - .8), (*p, top), .9, LEG)
        beam((*p, z - .2), (*q, top - .4), .4, LEG)
        beam((*q, z - .2), (*p, top - .4), .4, LEG)
    lathe([(0, 0), (9.2, 0), (9.2, .7), (0, .7)], LEG, (x, y, top), n=12)
    floor = top + .7
    for i in range(12):
        a, b = i * pi / 6, (i + 1) * pi / 6
        p, q = (x + 8.9 * cos(a), y + 8.9 * sin(a)), (x + 8.9 * cos(b), y + 8.9 * sin(b))
        block(*p, floor + 1.2, .34, .34, 2.4, LEG)
        beam((*p, floor + 2.4), (*q, floor + 2.4), .34, LEG)
        beam((*p, floor + 2.55), (*q, floor + 2.55), .4, SNOW, .2)
    lathe([(5.8, 0), (5.8, 3.0)], RED, (x, y, floor), n=12)
    ico((x, y, floor + 7.4), 7.3, "awhite:coat", 3, 0, .6, (0, 0, 8), 1, True)
    ico((x, y, floor + 13.6), (3.6, 3.6, .95), SNOW, 2, .1, 1.0, angle=75)


def relief(x0, x1, y0, y1, z0, z1, windows):
    """What stands proud of a side room: corner posts, hoods and jambs at the windows, a pipe and a vent."""
    h = z1 - z0
    for x in (x0, x1):
        block(x, y0 - .45, (z0 + z1) / 2, 1.15, .9, h + .3, LEG)
    for x in windows:                                             # a second depth around each window
        block(x, y0 - 1.0, z0 + 9.45, 5.4, 1.5, .4, LEG)
        block(x, y0 - 1.0, z0 + 9.75, 5.2, 1.4, .25, SNOW)
        for s in (-1, 1):
            block(x + s * 2.65, y0 - .8, z0 + 6.8, .42, 1.0, 5.2, GREY)
    outer = x0 if x0 < 0 else x1
    side = -1 if x0 < 0 else 1
    for y in (y0 + 2.2,):
        beam((outer + side * .9, y, z0), (outer + side * .9, y, z1 + 2.2), .7, LEGL)
        for z in (z0 + 2.5, z0 + 7.5):
            block(outer + side * .6, y, z, .8, 1.1, .35, IRON)
    mid = (windows[0] + windows[1]) / 2
    block(mid, y0 - .75, z0 + 2.0, 2.4, .8, 1.8, LEGL)
    for k in (-.5, 0, .5):
        block(mid, y0 - 1.2, z0 + 2.0 + k, 2.0, .14, .2, IRON)
    beam((mid + 2.0, y0 - .75, z0), (mid + 2.0, y0 - .75, z0 + 4.0), .45, LEG)


def station():
    stilts()
    lower_room()
    deck()
    red_module(-28.5, -10, -14, 13, 23.2, 34.2, windows=(-22.6, -15.4), sides=2, back=3, snowtris=130, seed=2)
    red_module(-9.6, 13, -16.2, 12, 23.2, 35.4, windows=(-5.6, 9.0), sides=1, back=3, door=2.0, snowtris=130, seed=3)
    red_module(13.4, 28.0, -13, 15, 23.2, 33.4, windows=(17.4, 23.6), sides=2, back=2, snowtris=120, seed=4)
    relief(-28.5, -10, -14, 13, 23.2, 34.2, (-22.6, -15.4))
    relief(13.4, 28.0, -13, 15, 23.2, 33.4, (17.4, 23.6))
    # the radar tower stands on the middle module, the grey observation room beside it
    radome(8.2, -1.0, 36.0)
    block(-9.5, 1.5, 39.1, 15, 15, 5.6, "agrey:coat", .25)
    for x in (-13.5, -9.5, -5.5):
        window(x, 38.0, 2.6, 2.4, IRON, -6.0, sill=False, cross=(1, 0))
    for s in (-1, 1):
        with at((-9.5 + s * 7.5, 1.5, 0), (0, 0, 90 * s)):
            window(0, 38.0, 4.0, 2.4, IRON, 0, sill=False, cross=(2, 0))
    block(-9.5, 1.5, 42.1, 16, 16, .45, IRON)
    pad(-9.5, 1.5, 42.3, 15.6, 15.6, 1.2, 90, 9)
    icicles((-17.2, -6.4, 42.0), (-1.8, -6.4, 42.0), 11, 1.4, .22, 12)
    block(20.5, 2, 35.6, 7, 9, 3.2, "agrey:coat", .25)
    pad(20.5, 2, 37.2, 7.4, 9.4, .9, 110, 14)
    for i in range(3):
        block(20.5, -2.65, 34.6 + i * .8, 5, .2, .35, IRON)
    for x, y, z in ((-25, 8, 34.2), (25, -5, 33.4), (9, 10.4, 35.4)):       # stove pipes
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
    # red warning lamps and oil drums under the deck
    for x, y in ((-29.8, -18.2), (29.8, -18.2)):
        block(x, y, 26.2, .6, .6, .7, "g_red")
    for x, y, m in ((-20, 15, "aredD:coat"), (-23, 14, "airon:coat"), (19, 15.5, "aorange:coat"), (-21.6, 17.2, "aorange:coat")):
        lathe([(0, 0), (1.3, 0), (1.45, .25), (1.3, .55), (1.3, 2.4), (1.45, 2.7), (1.3, 3.4), (0, 3.4)], [m, IRON, IRON, m, IRON, m, m], (x, y, 0), n=10)
        ico((x, y, 3.4), (1.1, 1.1, .5), SNOW, 1, .15, 1, angle=70)
    for x, y, w, d in ((-12.8, -13.4, 6, 4), (10.5, -13.2, 7, 3.6), (-14, 6, 5, 8), (14.2, 4, 5, 10), (-6, 14.6, 9, 4.6), (7, 14.4, 8, 4)):
        drift(x, y, w, d, 1.2, 24, int(x * 3 + y + 200))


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
