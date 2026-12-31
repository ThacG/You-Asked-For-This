"""What fills the house: trolleys, piano, chair, hearth, palm, minibar, lamp and suitcases."""
import math
from hotelkit import *  # noqa: F403
from guest import shade

GOLDEN, IRON = BRASS, "hblack:ceramic"
HIDE, HIDED, HIDEG, HIDET = "hhide:leather", "hhideD:leather", "hhideG:leather", "hhideT:leather"


def caster(x, y, r=.45, way=0):
    """A wheel on a fork, its top at 2.2 r."""
    with at((x, y, 0), (0, 0, way)):
        cyl((0, 0, r), r, .34, IRON, (90, 0, 0), .06, 10)
        cyl((0, 0, r), r * .42, .42, BRASSL, (90, 0, 0), 0, 6)
        for s in (-1, 1):
            B((0, s * .24, r * 1.5), (.2, .08, r * 1.1), BRASSD, 0)
        B((0, 0, r * 2.12), (.4, .56, .18), BRASSD, 0)


def case(c, size, m, turn=0, trim=HIDED):
    """A suitcase that lies flat, c the middle of its underside."""
    w, d, h = size
    with at(c, (0, 0, turn)):
        rbox((0, 0, 0), (w, d, h), m, min(.45, h * .4), min(.2, h * .2), seg=2, bseg=1)
        B((0, 0, h * .5), (w + .04, d + .04, .08), trim, 0)                     # where it opens
        for s in (-1, 1):
            B((s * w * .28, 0, h * .5), (.34, d + .1, h + .05), trim, 0)        # straps
            B((s * w * .28, -d / 2 - .07, h * .62), (.42, .08, .3), BRASSL, 0)  # catches
            for t in (-1, 1):
                B((s * (w / 2 - .2), t * (d / 2 - .2), h * .5), (.46, .46, h * .2 + .1), BRASSD, 0)
        sweep([(-.55, -d / 2, h * .55), (-.45, -d / 2 - .3, h * .55), (.45, -d / 2 - .3, h * .55), (.55, -d / 2, h * .55)], .1, trim, 4)


def luggagetrolley():
    for sx in (-1, 1):
        for sy in (-1, 1):
            caster(sx * 2.45, sy * 1.45, .38)
    plate([(-3, -1.5), (-2.5, -2), (2.5, -2), (3, -1.5), (3, 1.5), (2.5, 2), (-2.5, 2), (-3, 1.5)], .55, BRASS, (0, 0, .85), b=.12)
    plate([(-2.6, -1.65), (2.6, -1.65), (2.6, 1.65), (-2.6, 1.65)], .2, "hred:cloth", (0, 0, 1.4), b=.05)
    for s in (-1, 1):
        x = s * 2.7
        for y in (-1.6, 1.6):
            sweep([(x, y, 1.3), (x, y, 6.6), (x, y * .8, 7.6), (x, y * .35, 8.15), (x, 0, 8.25)], .15, BRASS, 6)
            torus((x, y, 1.75), .17, .08, BRASSL, n=6, k=3)
        rod((x, -1.6, 4.2), (x, 1.6, 4.2), .1)
        ball_((x, 0, 8.45), .22, BRASSL)
    rod((-2.7, 0, 8.55), (2.7, 0, 8.55), .17, BRASS, 8)
    ball_((0, 0, 8.7), .3, BRASSL)
    case((0, 0, 1.55), (4.6, 3.0, 1.35), HIDEG)
    case((-.15, 0, 2.9), (3.9, 2.7, 1.05), HIDE, 4)
    lathe([(0, 3.95), (1.15, 3.95), (1.25, 4.15), (1.25, 4.9), (1.3, 5.0), (1.3, 5.2), (0, 5.25)], HIDED, (.4, 0, 0), n=14)


def silvertrolley():
    for sx in (-1, 1):
        for sy in (-1, 1):
            caster(sx * 2.7, sy * 1.55, .42)
            rod((sx * 2.7, sy * 1.55, .9), (sx * 2.7, sy * 1.55, 3.9), .14, BRASS, 6)
    B((0, 0, 1.15), (5.6, 3.3, .2), WAL, .05)
    # the cloth: a top and a skirt that falls in folds
    B((0, 0, 3.9), (5.9, 3.8, .2), LINEN, .07)
    n = 56
    ring = []
    for i in range(n + 1):
        t = 2 * (6.0 + 3.9) * (i % n) / n
        if t < 6.0:
            x, y, nx, ny = -3 + t, -1.95, 0, -1
        elif t < 9.9:
            x, y, nx, ny = 3, -1.95 + t - 6, 1, 0
        elif t < 15.9:
            x, y, nx, ny = 3 - (t - 9.9), 1.95, 0, 1
        else:
            x, y, nx, ny = -3, 1.95 - (t - 15.9), -1, 0
        ring.append((x, y, nx, ny, (i % 4 == 1) * .14 - (i % 4 == 3) * .1))
    row = lambda z, k, out: [(x + nx * (w * k + out), y + ny * (w * k + out), z + w * k * .8) for x, y, nx, ny, w in ring]
    levels = [(1.85, 1.0, .1), (2.25, .9, .08), (2.45, .8, .07), (4.0, .1, 0)]
    mats = [LINEN, "hteal:cloth", LINEN]
    for (z0, k0, o0), (z1, k1, o1), m in zip(levels, levels[1:], mats):
        sheet_both(row(z0, k0, o0), row(z1, k1, o1), m)
    for s in (-1, 1):
        sweep([(s * 2.9, -1.5, 3.7), (s * 3.45, -1.4, 3.95), (s * 3.45, 1.4, 3.95), (s * 2.9, 1.5, 3.7)], .13, BRASSL, 6)
    # the dome, the pot and two cups
    lathe([(1.5, 4.0), (1.55, 4.12), (1.3, 4.18), (1.25, 4.35), (.95, 4.72), (.5, 4.94), (.14, 5.0), (.14, 5.12), (.26, 5.2), (0, 5.3)], SILVER, (-1.1, 0, 0), n=20, angle=50)
    lathe([(.55, 4.0), (.62, 4.2), (.72, 4.55), (.5, 4.95), (.36, 5.15), (.42, 5.22), (.1, 5.4), (.14, 5.52), (0, 5.55)], SILVER, (1.3, .5, 0), n=12, angle=50)
    sweep([(1.95, .5, 4.3), (2.35, .5, 4.75), (2.5, .5, 5.15)], .1, SILVER, 5)
    sweep([(.72, .5, 5.05), (.35, .5, 4.95), (.4, .5, 4.45), (.68, .5, 4.4)], .09, SILVER, 5)
    for x, y in ((1.0, -1.0), (2.3, -.9)):
        lathe([(.5, 4.0), (.52, 4.06), (.2, 4.09), (.24, 4.12), (.34, 4.5), (.28, 4.5), (.2, 4.2), (0, 4.2)], "hivory:ceramic", (x, y, 0), n=10)


def sheet_both(a, b, m):
    """A band of cloth between two closed rows, seen from outside and inside."""
    for i in range(len(a) - 1):
        face([a[i], a[i + 1], b[i + 1], b[i]], m, 60)


def cleaningcart():
    T, IRON = "hsteel:ironwork", "hsteelD:ironwork"
    for x in (-1.8, 3.4):
        for y in (-1.5, 1.5):
            caster(x, y, .42)
    for x in (-2.0, .9, 3.7):
        for y in (-1.8, 1.8):
            B((x, y, 2.85), (.24, .24, 3.9), IRON, 0)
    for z in (1.1, 2.9, 4.65):
        B((.85, 0, z), (6.1, 3.8, .2), T, .05)
        for y in (-1.86, 1.86):
            B((.85, y, z + .1), (6.0, .1, .14), BRASS, 0)
    B((.85, 1.8, 2.9), (5.6, .14, 3.4), "hsteelD:ironwork", 0)
    # the bag at the left end
    loft([[(-3.9, -1.7, 1.6), (-2.3, -1.7, 1.6), (-2.3, 1.7, 1.6), (-3.9, 1.7, 1.6)], [(-4.0, -1.9, 2.6), (-2.2, -1.9, 2.6), (-2.2, 1.9, 2.6), (-4.0, 1.9, 2.6)],
          [(-3.95, -1.8, 4.9), (-2.25, -1.8, 4.9), (-2.25, 1.8, 4.9), (-3.95, 1.8, 4.9)]], "hsand:canvas", 30)
    for y in (-1.9, 1.9):
        rod((-4.0, y, 5.05), (-2.0, y, 5.05), .12, IRON, 5)
    B((-3.1, -1.92, 4.3), (1.0, .14, 1.6), LINEN, .04)
    B((-3.1, -1.82, 5.1), (1.0, .42, .14), LINEN, .04)
    # towels, buckets, bottles
    for i, m in enumerate((LINEN, CREAM, LINEN)):
        rbox((-.6, -.1, 3.0 + i * .42), (2.4, 2.8, .4), m, .2, .15, seg=2, bseg=1)
    for x in (.0, 2.4):
        lathe([(0, 1.2), (.75, 1.2), (.95, 2.5), (1.0, 2.55), (.86, 2.55), (.7, 1.5), (0, 1.5)], SILVER, (x, -.3, 0), n=12)
        sweep([(x - .9, -.3, 2.5), (x - .6, -1.3, 2.3), (x + .6, -1.3, 2.3), (x + .9, -.3, 2.5)], .05, IRON, 3)
    for x, y, m in ((1.7, -.8, "hjuiceG:shiny"), (2.6, -.2, "hjuiceY:shiny"), (.8, .4, "hsilver:shiny")):
        lathe([(0, 4.75), (.38, 4.75), (.4, 5.55), (.16, 5.85), (.16, 6.05), (0, 6.05)], m, (x, y, 0), n=8)
        B((x - .1, y, 6.14), (.45, .2, .2), IVORY, .04)
    cyl((3.0, .7, 5.2), .55, .9, SILVER, b=.08, n=10)
    # the mop, leaning in its clip
    rod((-1.75, -1.75, 1.2), (-3.0, -1.75, 7.0), .12, WALL, 6)
    B((-2.6, -1.85, 5.15), (1.0, .2, .2), BRASSD, .04)
    for i in range(11):
        a = i * 2 * pi / 11
        sweep([(-1.72, -1.75, 1.5), (-1.72 + cos(a) * .3, -1.75 + sin(a) * .22, .9), (-1.72 + cos(a) * .55, -1.75 + sin(a) * .25, .12)], .11, CREAM, 3)
    cyl((-1.72, -1.75, 1.45), .24, .4, BRASSD, (0, -12, 0), .04, 8)


def hotelpiano():
    BK = "hblack:ceramic"
    out = [(-5.5, -2.0), (5.5, -2.0), (5.5, -.2), (5.1, .8), (3.6, 1.8), (2.4, 3.2), (1.9, 5.0), (.6, 5.9), (-1.6, 6.0), (-4.6, 5.6), (-5.5, 4.2)]
    plate(out, 1.9, BK, (0, 0, 2.95), b=.18)
    plate([(x * .93, y * .93 + .12) for x, y in out], .08, "hbrassD:brass", (0, 0, 4.82), b=0)     # the frame inside
    for i in range(16):
        x = -4.3 + i * .52
        B((x, 1.0 + .2 * (x < 0), 4.93), (.04, 4.6 if x < .5 else max(1.0, 4.6 - (x - .5) * 1.4), .03), BRASSL, 0)
    sweep([(x, y, 3.05) for x, y in out + out[:1]], .09, BRASSD, 4, caps=False)
    # keys
    span(-5.5, 5.5, -3.05, -2.0, 2.95, 3.55, BK, .08)
    for s in (-1, 1):
        span(*sorted((s * 5.05, s * 5.5)), -3.1, -2.0, 3.5, 4.3, BK, .12)
    n = 30
    for i in range(n):
        x = -5.0 + (i + .5) * 10 / n
        B((x, -2.6, 3.65), (10 / n - .05, .9, .2), "hivory:ceramic", 0)
        if i % 7 not in (2, 6) and i < n - 1:
            B((x + 5 / n, -2.4, 3.83), (.18, .52, .16), BK, 0)
    B((0, -2.03, 4.05), (10.1, .1, .5), "hwalD:walnut", 0)
    # music stand
    xz([(-2.2, 4.85), (2.2, 4.85), (1.9, 6.0), (.6, 6.35), (-.6, 6.35), (-1.9, 6.0)], -1.1, .16, BK, .04)
    for s in (-1, 1):
        with at((s * .85, -1.3, 5.5), (-6, 0, 0)):
            B((0, 0, 0), (1.55, .06, 1.15), "hivory:paper", 0)
    # the lid, hinged on the left and held by a stick
    lid = [(0, -.6)] + [(x + 5.5, y) for x, y in out[2:]] + [(0, -.6)]
    lid = lid[:-1]
    with at((-5.5, 0, 4.98), (0, -16, 0)):
        plate(lid, .16, BK, b=.05)
    rod((3.4, .9, 4.85), (2.55, .9, 4.98 + 8.05 * .275), .1, BRASSD, 5)
    for x, y in ((-4.5, -2.0), (4.5, -2.0), (0, 5.0)):
        lathe([(.22, .45), (.28, .8), (.2, 1.1), (.42, 2.3), (.55, 2.6), (.55, 2.95)], BK, (x, y, 0), n=10)
        torus((x, y, 2.55), .46, .08, BRASSD, n=10, k=3)
        cyl((x, y, .25), .25, .3, BRASSL, (90, 0, 0), .05, 8)
        B((x, y, .48), (.18, .42, .2), BRASSD, 0)
    # pedals
    for s in (-1, 1):
        rod((s * .45, -1.4, .35), (s * .45, -1.4, 3.0), .09, BK, 5)
    B((0, -1.4, .45), (1.4, .4, .35), BK, .06)
    for x in (-.45, 0, .45):
        B((x, -1.8, .34), (.22, .55, .1), BRASSL, .03)
    # the stool
    for sx in (-1, 1):
        for sy in (-1, 1):
            turned(sx * 2.1, -4.8 + sy * .85, 0, 1.45, .28, BK, 8)
    B((0, -4.8, 1.55), (4.9, 2.3, .4), BK, .08)
    rbox((0, -4.8, 1.7), (4.8, 2.25, .55), RED, .4, .22, seg=3, bseg=2)
    for x in (-1.5, 0, 1.5):
        ball_((x, -4.8, 2.22), .1, BRASSD)


def velvetchair():
    for sx in (-1, 1):
        turned(sx * 2.0, -2.0, 0, .85, .34, WAL, 8)
        turned(sx * 2.0, 2.0, 0, .85, .3, WAL, 8)
    rbox((0, -.2, .75), (4.9, 4.5, 1.05), RED, .5, .18, seg=3, bseg=1)
    rbox((0, -.55, 1.7), (3.3, 3.7, .9), RED, .55, .38, seg=3, bseg=2)
    for s in (-1, 1):
        rbox((s * 2.05, -.3, 1.6), (.8, 4.3, 1.55), RED, .25, .2, seg=2, bseg=1)
        sweep([(s * 2.08, -2.45, 3.25), (s * 2.08, 1.9, 3.25)], .48, RED, 10)
        ball_((s * 2.08, -2.45, 3.25), (.48, .2, .48), REDD)
        ball_((s * 2.08, -2.62, 3.25), .12, BRASSL)
        xz([(s * 1.55, 2.8), (s * 2.5, 2.8), (s * 2.5, 5.0), (s * 2.2, 5.6), (s * 1.55, 5.5)], 2.3, 1.05, RED, .25)
    xz([(-1.8, 1.6), (1.8, 1.6), (1.8, 5.2)] + [(1.8 * cos(pi * i / 8), 5.2 + .8 * sin(pi * i / 8)) for i in range(1, 8)] + [(-1.8, 5.2)], 2.5, .95, RED, .3)
    for r, xs in enumerate(((-.9, 0, .9), (-1.35, -.45, .45, 1.35), (-.9, 0, .9))):
        for x in xs:
            ball_((x, 1.5, 3.4 + r * .8), .11, REDD)
    for i in range(5):                                        # brass nails
        x = -2.0 + i * 1.0
        ball_((x, -2.47, 1.0), .09, BRASSL)


def marblehearth():
    span(-7, 7, -2, 2, 0, .45, MARBD, .08)
    for s in (-1, 1):
        span(*sorted((s * 3.7, s * 6.4)), -1.1, 2, .45, 5.4, MARB, .08)
        B((s * 5.05, -1.25, .95), (2.9, .5, 1.0), MARB, .12)
        B((s * 5.05, -1.2, 2.95), (1.7, .24, 2.6), MARBP, .1)
        frame(s * 5.05, 2.95, 2.2, 3.1, -1.1, MARB, .18, .24)
        sweep(curve([(s * 5.05, -1.2, 4.55), (s * 5.05, -1.6, 4.9), (s * 5.05, -1.75, 5.35), (s * 5.05, -1.4, 5.5)], 4), .38, MARB, 8)
    span(-6.4, 6.4, -1.2, 2, 5.4, 6.4, MARB, .1)
    span(-6.7, 6.7, -1.6, 2, 6.4, 6.6, MARB, .08)
    span(-7, 7, -2, 2, 6.6, 7.0, MARB, .14)
    # the shell in the middle
    for i in range(7):
        a = pi * (i + .5) / 7
        rod((0, -1.45, 5.5), (cos(a) * 1.45, -1.35, 5.5 + sin(a) * 1.15), .22, MARB, 5)
    ball_((0, -1.55, 5.5), .42, MARB)
    for s in (-1, 1):
        sweep(curve([(s * .9, -1.3, 5.7), (s * 2.0, -1.3, 6.0), (s * 2.9, -1.3, 5.75), (s * 2.6, -1.3, 5.55)], 4), .12, MARB, 4)
    # the fire box
    span(-3.7, 3.7, 1.4, 2.0, .45, 5.4, "hblack:brick", 0)
    for s in (-1, 1):
        face_ = [(s * 3.7, -1.0, .45), (s * 2.8, 1.4, .45), (s * 2.8, 1.4, 5.4), (s * 3.7, -1.0, 5.4)]
        face(face_ if s < 0 else face_[::-1], "hblack:brick")
    xz([(-3.7, 5.4), (-3.7, 4.0)] + [(-3.7 * cos(pi * i / 10), 4.0 + .95 * sin(pi * i / 10)) for i in range(1, 10)] + [(3.7, 4.0), (3.7, 5.4)], -.8, .35, MARBD, .05)
    B((0, .2, .5), (6.4, 2.4, .12), "hblack:brick", 0)
    for x, z, t in ((0, .95, 8), (.2, 1.5, -14)):
        with at((x, .2, z), (0, t, 6 if t > 0 else -10)):
            cyl((0, 0, 0), .34, 4.0, "hhideD:bark", (0, 90, 0), .05, 8)
    for x, y, h, r in ((-1.75, .2, 1.1, .35), (1.0, -.2, 1.0, .3), (-.75, -.15, 1.6, .35), (-1.2, .35, 1.7, .5), (-.4, .1, 2.5, .65), (.6, .3, 2.0, .6), (1.4, .2, 1.3, .45), (0, -.25, 1.3, .45)):
        lathe([(0, 1.0), (r * .8, 1.35), (r, 1.7), (r * .45, 1.0 + h * .7), (0, 1.0 + h)], FIRE, (x, y, 0), n=7, angle=60)
    for s in (-1, 1):
        rod((s * 2.5, -.6, .5), (s * 2.5, -.6, 2.2), .14, BRASS, 6)
        ball_((s * 2.5, -.6, 2.4), .3, BRASSL)
    for x in (-1.6, -.55, .55, 1.6):
        rod((x, -.55, .5), (x, -.55, 1.3), .08, IRON, 4)
    rod((-2.5, -.55, 1.25), (2.5, -.55, 1.25), .1, IRON, 4)
    # the overmantel: a gilt mirror on a marble back
    span(-4.5, 4.5, 0, 2.0, 7.0, 10.4, MARB, .12)
    span(-4.5, 4.5, -.2, 2.0, 10.4, 11.0, MARB, .14)
    B((0, -.06, 8.75), (6.6, .1, 2.7), "hsilver:shiny", 0)
    frame(0, 8.75, 7.2, 3.1, 0, BRASS, .34, .3)
    ball_((0, -.35, 10.35), (.55, .25, .4), BRASSL)


def brasspalm():
    m = "hbrassP:brass"
    lathe([(.75, 0), (.85, .14), (.65, .32), (1.1, .7), (1.32, 1.25), (1.25, 1.75), (.92, 2.15), (1.05, 2.28), (1.05, 2.4), (.88, 2.4), (.82, 2.25)], m, n=12, angle=60)
    torus((0, 0, 1.28), 1.31, .06, BRASSL, n=12, k=3)
    lathe([(0, 2.28), (.85, 2.28)], "hblack:soil", n=10)
    lathe([(.34, 2.25), (.2, 2.9), (0, 3.0)], "hhide:bark", n=6)
    greens = ("hgreen:leaf", "hgreenL:leaf", "hpatL:leaf")
    for i in range(13):
        a = i * 2.39996
        reach, top = ((2.5, 4.3), (2.25, 5.3), (1.6, 6.05))[i % 3]
        d = Vector((cos(a), sin(a), 0))
        side = Vector((-d.y, d.x, 0))
        base = Vector((0, 0, 2.5)) + d * .15
        ctrl = Vector((0, 0, top + (top - 2.5) * .45)) + d * reach * .3
        end = d * reach + Vector((0, 0, top - (1.9, 1.3, .55)[i % 3]))
        path = [base * (1 - t) ** 2 + ctrl * 2 * t * (1 - t) + end * t * t for t in [k / 8 for k in range(9)]]
        col = greens[i % 3]
        sweep(path[::2], [.08, .065, .05, .035, .02], col, 3, caps=False)
        for k in range(1, 8):
            p, q = path[k], path[k + 1]
            t = (q - p).normalized()
            wide = .85 * sin(pi * k / 8.6) + .15
            for s in (-1, 1):
                e = p.lerp(q, .75)
                tip = q + side * s * wide + t * .35 + Vector((0, 0, -wide * .55))
                a_, b_ = (p, e) if (e - p).cross(tip - p).z > 0 else (e, p)
                low = (p + e + tip) / 3 - Vector((0, 0, .07))           # a thin closed blade
                face([a_, b_, tip], col, 60)
                for u_, v_ in ((b_, a_), (tip, b_), (a_, tip)):
                    face([u_, v_, low], col, 60)


def minibar():
    T, TD = "hteal:enamel", "htealD:enamel"
    for x in (-1.6, .5):
        for y in (-.1, 1.1):
            B((x, y, .14), (.3, .3, .28), IRON, 0)
    # the cabinet, open to the front
    span(-2.0, .9, 1.05, 1.5, .25, 5.0, T, .2)
    span(-2.0, -1.7, -.5, 1.1, .25, 5.0, T, .12)
    span(.6, .9, -.5, 1.1, .25, 5.0, T, .12)
    span(-1.75, .65, -.5, 1.1, 4.55, 5.0, T, .12)
    span(-1.75, .65, -.5, 1.1, .25, .75, T, .12)
    B((-.55, 1.02, 2.65), (2.3, .06, 3.8), IVORY, 0)
    for z in (1.85, 3.05):
        B((-.55, .3, z), (2.34, 1.5, .08), SILVER, 0)
    ball_((-.55, .5, 4.5), (.3, .3, .12), GLOW)
    frame(-.55, 2.65, 2.5, 4.0, -.5, SILVER, .12, .08)

    def bottle(x, y, z, m, h=.95):
        lathe([(0, z), (.19, z), (.2, z + h * .6), (.08, z + h * .82), (.08, z + h), (0, z + h)], m, (x, y, 0), n=5)
        B((x, y, z + h + .03), (.2, .2, .08), BRASSL, 0)

    for i, m in enumerate(("hjuiceG:shiny", "hjuiceO:shiny", "hjuiceR:shiny", "hjuiceY:shiny")):
        bottle(-1.35 + i * .53, .1, 3.09, m)
    for i, m in enumerate(("hjuiceO:shiny", "hjuiceY:shiny", "hjuiceR:shiny")):
        bottle(-1.3 + i * .48, .4, 1.89, m, .8)
    lathe([(0, .76), (.42, .76), (.55, 1.2), (.46, 1.2), (0, 1.05)], IVORY, (-1.05, .1, 0), n=8)
    for i in range(5):
        ico((-1.05 + .2 * cos(i * 1.26), .1 + .2 * sin(i * 1.26), 1.2), .18, "hhideT:food", 0)
    for x, m in ((-.2, "hjuiceR:paper"), (.3, "hjuiceY:paper")):
        rbox((x, .2, .76), (.46, .3, .85), m, .08, .1, seg=1, bseg=1)
    # the door, swung open on the right
    with at((.9, -.55, 0), (0, 0, -68)):
        span(0, 2.3, -.35, 0, .3, 4.95, T, .14)
        B((1.15, .03, 2.62), (2.0, .08, 4.2), IVORY, 0)
        for z in (1.3, 2.7, 4.0):
            B((1.15, .28, z), (1.9, .42, .07), SILVER, 0)
            B((1.15, .5, z + .25), (1.9, .05, .06), SILVER, 0)
        for x, z, m in ((.55, 1.34, "hjuiceR:shiny"), (1.3, 1.34, "hjuiceG:shiny"), (.7, 2.74, "hjuiceO:shiny"), (1.6, 2.74, "hjuiceY:shiny")):
            bottle(x, .27, z, m, .7)
        B((2.0, -.45, 2.8), (.14, .14, 1.5), BRASSL, .04)
    for z in (.8, 4.4):
        cyl((.9, -.55, z), .12, .45, BRASS, b=0, n=6)


def fabriclamp():
    """A wall lamp: its back is at +y, its middle 1.6 above its lower edge."""
    oval = lambda rx, rz: [(rx * cos(2 * pi * i / 16), 1.45 + rz * sin(2 * pi * i / 16)) for i in range(16)]
    xz(oval(.62, 1.4), 1.25, .14, BRASSD, .05)
    xz(oval(.46, 1.15), 1.12, .12, BRASS, .05)
    for z in (.55, 2.35):
        ball_((0, 1.0, z), .11, BRASSL)
    lathe([(.34, 0), (.3, .14), (.14, .22), (0, .24)], BRASSL, (0, 1.0, 1.25), (90, 0, 0), n=10)
    arm = curve([(0, 1.0, 1.25), (0, .75, .65), (0, .35, .35), (0, -.1, .55), (0, -.15, 1.1)], 5)
    sweep(arm, .13, BRASS, 6)
    sweep(curve([(0, .9, 1.35), (0, .65, 1.55), (0, .5, 1.3), (0, .65, 1.15), (0, .72, 1.28)], 4), .07, BRASSL, 4)
    lathe([(0, 1.05), (.2, 1.08), (.42, 1.3), (.45, 1.38), (0, 1.38)], BRASSL, (0, -.15, 0), n=12)
    cyl((0, -.15, 1.65), .16, .6, BRASS, b=0, n=8)
    shade(0, -.1, 1.75, 3.15, 1.15, .68, 16)
    for i in range(15):                                      # the fringe
        a = 2 * pi * i / 15
        ico((1.1 * cos(a), -.1 + 1.1 * sin(a), 1.68), .11, "hbrassL:cloth", 0)


def suitcasestack():
    case((0, 0, 0), (4.95, 3.8, 2.6), HIDEG, 0, HIDED)
    case((.3, 0, 2.62), (4.0, 3.0, 1.4), HIDE, -3)
    case((.2, 0, 4.05), (3.5, 2.6, .95), HIDET, 5)
    for x, y, z in ((-1.4, -1.93, 1.0), (1.55, -1.93, .75), (.8, -1.53, 3.2)):
        xz([(x - .35, z - .25), (x + .35, z - .25), (x + .45, z), (x + .3, z + .3), (x - .35, z + .25)], y, .06, "hivory:paper", 0)


THINGS = {"LuggageTrolley": luggagetrolley, "SilverTrolley": silvertrolley, "CleaningCart": cleaningcart, "HotelPiano": hotelpiano, "VelvetChair": velvetchair,
          "MarbleHearth": marblehearth, "BrassPalm": brasspalm, "MiniBar": minibar, "FabricLamp": fabriclamp, "SuitcaseStack": suitcasestack}
