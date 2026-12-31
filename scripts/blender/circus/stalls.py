"""What is sold and won: two booths, the popcorn wagon and the candy floss cart."""
from fairkit import *  # noqa: F403

SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]


def beam(a, b, w, m=WOOD):
    sweep([a, b], w * .5, m, section=SQ, angle=30)


def canopy(hw, front, back, zf, zb, n, a=RED, b=CREAM, drop=1.0):
    """A striped roof that leans to the front, with a peaked middle and a scalloped edge."""
    for i in range(n):
        x0, x1 = -hw + 2 * hw * i / n, -hw + 2 * hw * (i + 1) / n
        m = a if i % 2 == 0 else b
        ym, zm = (front + back) / 2, max(zf, zb) + 1.0
        for (y0, z0), (y1, z1) in (((front, zf), (ym, zm)), ((ym, zm), (back, zb))):
            face([(x0, y0, z0), (x1, y0, z0), (x1, y1, z1), (x0, y1, z1)], m)
            face([(x0, y1, z1 - .12), (x1, y1, z1 - .12), (x1, y0, z0 - .12), (x0, y0, z0 - .12)], m)
        scallop((x0, front, zf - .05), (x1, front, zf - .05), drop, m)
        scallop((x1, back, zb - .05), (x0, back, zb - .05), drop * .7, m)
    for x in (-hw, hw):
        pts = [(front, zf), ((front + back) / 2, max(zf, zb) + 1.0), (back, zb)]
        twoface([(x, y, z) for y, z in pts] , a)
        for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
            beam((x, y0, z0), (x, y1, z1), .35, GOLD)
    beam((-hw, front, zf), (hw, front, zf), .42, GOLD)
    beam((-hw, back, zb), (hw, back, zb), .35, GOLD)
    beam((-hw, (front + back) / 2, max(zf, zb) + 1.05), (hw, (front + back) / 2, max(zf, zb) + 1.05), .3, GOLD)


def booth():
    for s in (-1, 1):
        for y, h in ((-3.0, 9.4), (3.2, 10.4)):
            box((s * 5.25, y, h / 2), (.75, .75, h), WOOD, .14, seg=1)
            box((s * 5.25, y, .35), (1.0, 1.0, .7), GOLD, .08, seg=1)
    # the counter
    box((0, -2.55, 1.55), (10.2, 1.7, 3.1), PREDD, .12, seg=1)
    for i in range(8):
        x = -4.5 + i * 9 / 7
        box((x, -3.45, 1.6), (9 / 7, .12, 2.5), PRED if i % 2 else PCREAM, 0)
    for x in (-3.0, 0, 3.0):
        star((x, -3.52, 1.6), .7, GOLD, "-y", .15)
    for z in (.2, 3.0):
        box((0, -3.45, z), (11.2, .35, .35), GOLD, .08, seg=1)
    box((0, -2.7, 3.35), (11.4, 2.3, .4), WOODL, .12, seg=1)
    # walls at the back and the sides
    for i in range(8):
        x = -4.5 + i * 9 / 7
        box((x, 3.3, 4.9), (9 / 7 - .04, .45, 9.8), "fblueD:paintwood" if i % 2 else "fblue:paintwood", 0)
    for s in (-1, 1):
        box((s * 5.25, .1, 1.5), (.4, 5.6, 3.0), PREDD, .08, seg=1)
        beam((s * 5.25, -3.0, 3.2), (s * 5.25, 3.2, 6.4), .3, WOODD)
        star((s * 5.46, .1, 1.6), .85, GOLD, "+x" if s > 0 else "-x", .12)
    for x in (-2.6, 2.6):
        star((x, 3.55, 5.5), 1.4, GOLD, "+y", .15)
    canopy(5.9, -3.95, 3.95, 9.6, 10.3, 9)
    for i in range(9):
        bulb((-4.9 + i * 1.225, -3.75, 8.3 if i % 2 else 8.05), .34)
    pennant(0, 0, 11.3, 1.5, 1.8, RED, r=.14)


def canstall():
    booth()
    box((0, 2.55, 3.6), (8.4, 1.6, .35), WOODL, .08, seg=1)
    box((0, 2.55, 1.8), (.5, 1.2, 3.5), WOODD, 0)
    # the pyramid of cans
    for row, k in enumerate((4, 3, 2, 1)):
        for i in range(k):
            x, z = (i - (k - 1) / 2) * 1.22, 3.8 + row * 1.22
            lathe([(0, 0), (.55, 0), (.55, .2), (.55, .95), (.55, 1.18), (0, 1.18)], ["fwhite:shiny", "fwhite:shiny", PRED, "fwhite:shiny", "fwhite:shiny"], (x, 2.5, z), n=8, angle=30)
    for i, m in enumerate((PRED, PBLUE, "fyellow:paintwood")):
        ico((-3.6 + i * .95, -2.8, 4.0), .46, m, 1)


def bear(x, y, z, m="fbrown:cloth"):
    ico((x, y, z + 1.0), (.82, .66, .95), m, 1, angle=80)
    ico((x, y - .08, z + 2.3), (.74, .66, .68), m, 1, angle=80)
    for s in (-1, 1):
        ico((x + s * .58, y, z + 2.88), .29, m, 1)
        ico((x + s * .78, y - .35, z + 1.35), (.28, .3, .48), m, 1, rot=(0, s * 30, 0))
        ico((x + s * .52, y - .6, z + .34), (.36, .5, .34), m, 1)
        bulb((x + s * .28, y - .73, z + 2.48), .11, "fblack:coat")
    ico((x, y - .66, z + 2.1), (.34, .26, .26), "fcream:cloth", 1)
    bulb((x, y - .92, z + 2.18), .12, "fblack:coat")
    ico((x, y - .55, z + .95), (.45, .16, .55), "fcream:cloth", 1)
    for s in (-1, 1):
        face([(x, y - .66, z + 1.7), (x + s * .5, y - .66, z + 1.95), (x + s * .5, y - .66, z + 1.45)][::s], PRED)


def bearstall():
    booth()
    for z in (3.7, 7.0):
        box((0, 2.55, z), (9.0, 1.5, .3), WOODL, .06, seg=1)
    for x, m in ((-3.0, "fbrown:cloth"), (0, "fpink:cloth"), (3.0, "fbrown:cloth")):
        bear(x, 2.35, 3.85, m)
    for i, m in enumerate((PBLUE, "fyellow:paintwood", PRED, "fgreen:paintwood", PBLUE, PRED)):
        ico((-3.75 + i * 1.5, 2.3, 7.65), .5, m, 1)
    for i in range(3):
        lathe([(0, 0), (.45, .1), (.55, .5), (.3, .9), (0, .9)], "fyellow:paintwood", (-2.6 + i * .8, -2.7, 3.55), n=6)
        ico((-2.6 + i * .8, -2.78, 4.7), .36, "fyellow:paintwood", 1)
        bulb((-2.6 + i * .8, -3.2, 4.65), .16, "fred:coat")


def roofed(hw, hd, z, rise, a, b, n=8, edge=GOLD):
    """A little hipped roof of striped cloth on a cart."""
    top = [(-hw * .45, 0, z + rise), (hw * .45, 0, z + rise)]
    for way in (-1, 1):
        for i in range(n):
            x0, x1 = -hw + 2 * hw * i / n, -hw + 2 * hw * (i + 1) / n
            q = [(x0, way * hd, z), (x1, way * hd, z), (x1 * .45, 0, z + rise), (x0 * .45, 0, z + rise)]
            face(q if way < 0 else q[::-1], a if i % 2 == 0 else b)
            p0, p1 = (x0, way * hd, z), (x1, way * hd, z)
            scallop(p0 if way < 0 else p1, p1 if way < 0 else p0, .75, a if i % 2 == 0 else b)
        beam((-hw, way * hd, z), (hw, way * hd, z), .3, edge)
    for s in (-1, 1):
        q = [(s * hw, -hd, z), (s * hw, hd, z), (s * hw * .45, 0, z + rise)]
        face(q if s > 0 else q[::-1], a)
        beam((s * hw, -hd, z), (s * hw, hd, z), .3, edge)
        scallop((s * hw, -hd, z), (s * hw, 0, z), .75, b)
        scallop((s * hw, 0, z), (s * hw, hd, z), .75, a)
        for way in (-1, 1):
            beam((s * hw, way * hd, z), (s * hw * .45, 0, z + rise), .22, edge)
    face([(-hw, -hd, z), (-hw, hd, z), (hw, hd, z), (hw, -hd, z)], b)
    beam(top[0], top[1], .3, edge)


def cart(body, dark, trim):
    box((0, 0, 2.95), (7.0, 4.4, 2.5), body, .25, seg=1)
    for z in (1.75, 4.25):
        box((0, 0, z), (7.3, 4.7, .38), trim, .1, seg=1)
    for way in (-1, 1):
        name = "-y" if way < 0 else "+y"
        for i in (-1, 1):
            box((i * .95, way * 2.24, 2.98), (.55, .1, 2.0), dark, 0)
            box((i * 2.7, way * 2.24, 2.98), (.55, .1, 2.0), dark, 0)
        star((0, way * 2.3, 3.0), .95, GOLDL, name, .18)
        for x in (-2.55, 2.55):
            wheel_(x, way * 2.62, 1.6, 1.6, .55, way, body, 6)
    for s in (-1, 1):
        rope((s * 3.6, -1.6, 3.6), (s * 4.45, -1.6, 4.0), .2, WOOD)
        rope((s * 3.6, 1.6, 3.6), (s * 4.45, 1.6, 4.0), .2, WOOD)
        rope((s * 4.45, -1.75, 4.0), (s * 4.45, 1.75, 4.0), .24, WOODD)
    for x in (-3.1, 3.1):
        for y in (-1.85, 1.85):
            cyl((x, y, 6.2), .2, 3.8, trim, b=0, n=6)


def popcorn():
    cart(PRED, PREDD, GOLD)
    for way in (-1, 1):
        box((0, way * 1.85, 4.85), (6.2, .2, .8), GOLD, 0)
        for x in (-1.05, 1.05):
            rope((x, way * 1.85, 4.4), (x, way * 1.85, 8.1), .12, GOLD)
    for s in (-1, 1):
        box((s * 3.1, 0, 4.85), (.2, 3.7, .8), GOLD, 0)
    # the heap of popcorn
    ico((0, 0, 4.5), (2.9, 1.7, 1.15), "fpop:food", 2, .12)
    for i in range(22):
        a, r = i * 2.4, ((i + .5) / 22) ** .5
        x, y = 2.75 * r * cos(a), 1.6 * r * sin(a)
        ico((x, y, 4.55 + 1.2 * max(0, 1 - r * r) ** .5 + .05), .4, "fpop:food" if i % 4 else "fyellow:food", 1, rot=(i * 37, i * 53, 0), angle=30)
    # the kettle over it
    rope((0, 0, 7.1), (0, 0, 8.1), .14, IRON)
    lathe([(0, 6.0), (.75, 6.05), (.95, 7.1), (1.1, 7.2), (0, 7.45)], [IRON, IRON, GOLD, GOLD], n=10, angle=30)
    bulb((-2.2, -1.2, 7.7), .42)
    bulb((2.2, -1.2, 7.7), .42)
    roofed(4.2, 2.65, 8.25, 1.55, RED, CREAM, 8)
    ico((0, 0, 9.95), .36, GOLD, 1)


def floss(x, y, z, m):
    rope((x, y, z - 1.7), (x, y, z), .12, "fwhite:paintwood")
    ico((x, y, z + .55), (.85, .8, 1.05), m, 2, .22, 1.4, angle=50, seed=int(x * 3 + 9))


def candyfloss():
    cart("fpink:paintwood", "fpinkL:paintwood", "fwhite:paintwood")
    box((0, 0, 4.55), (6.4, 3.9, .25), "fpinkL:paintwood", .08, seg=1)
    lathe([(.35, 4.65), (1.15, 4.9), (1.75, 5.55), (1.9, 5.6), (1.9, 5.8), (1.7, 5.75), (1.0, 5.1), (0, 4.95)], "fwhite:shiny", (-1.3, 0, 0), n=14, angle=30)
    ico((-1.3, 0, 5.3), (1.3, 1.3, .5), "fpinkL:food", 1, .2)
    box((1.9, 0, 5.0), (2.2, 2.0, .7), "fpink:paintwood", .12, seg=1)
    for x, y, z, m in ((.9, -.35, 6.3, "fpink:food"), (2.1, .2, 6.6, "fpinkL:food"), (2.95, -.6, 6.1, "fpink:food"), (-1.35, -.2, 6.3, "fpinkL:food")):
        floss(x, y, z, m)
    roofed(4.1, 2.6, 8.15, 1.6, "fpink:canvas", CREAM, 8, "fwhite:paintwood")
    ico((0, 0, 9.9), .4, "fpink:paintwood", 1)


STALLS = {"CanStall": canstall, "BearStall": bearstall, "PopcornWagon": popcorn, "CandyFlossCart": candyfloss}
