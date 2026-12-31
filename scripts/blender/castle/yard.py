"""The small things of the yard."""
from stonework import *  # noqa: F403


def stall():
    for s in (-1, 1):
        for y, h in ((-2.9, 8.4), (2.9, 9.8)):
            block(s * 5.2, y, h / 2, .7, .7, h, WOOD, .14)
        bar((s * 5.2, -2.9, 8.3), (s * 5.2, 2.9, 9.7), .5, WOODD)
    for y, z in ((-2.9, 8.4), (2.9, 9.8)):
        block(0, y, z, 11.2, .6, .6, WOOD, .12)
    # the striped roof: cloth over the frame with a scalloped edge
    n = 9
    for i in range(n):
        a, b = -6 + i * 12 / n, -6 + (i + 1) * 12 / n
        m = "kred:cloth" if i % 2 == 0 else "tcream:cloth"
        for pts in ([(-3.9, 8.6), (0, 10.55), (4, 10.7)],):
            for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
                loft([[(a, y0, z0), (b, y0, z0), (b, y1, z1), (a, y1, z1)], [(a, y0, z0 + .28), (b, y0, z0 + .28), (b, y1, z1 + .28), (a, y1, z1 + .28)]], m, 20)
        plate([(a, 8.75), (a, 8.0), ((a * 3 + b) / 4, 7.55), ((a + b) / 2, 7.4), ((a + b * 3) / 4, 7.55), (b, 8.0), (b, 8.75)], .22, m, (0, -3.78, 0), (90, 0, 0), 0)
    # counter, crates of vegetables, a cloth and a basket
    block(0, -2.6, 3.2, 10.4, 2.4, .45, WOODL, .12)
    plankfill(-5.2, 5.2, .5, 3.0, -2.6, .4, 1.3)
    plankfill(-5.2, 5.2, .5, 3.0, 2.9, .4, 1.3)
    for cx, m, r, k in ((-3.3, "tleafL:leaf", .72, 6), (0, "tleaf:leaf", .66, 7), (3.3, "tamber:food", .5, 9)):
        block(cx, -2.8, 3.55, 3.1, 2.4, .3, WOODD)
        for s in (-1, 1):
            block(cx, -2.8 + s * 1.15, 4.0, 3.1, .22, .9, WOOD, .06)
            block(cx + s * 1.48, -2.8, 4.0, .2, 2.1, .9, WOOD)
        for i in range(k if cx < 2 else 0):
            ico((cx - 1.0 + (i % 3) * 1.0 + u(-.15, .15), -3.3 + (i // 3) * .65, 4.35 + (i // 3) * .28), r, m if i % 4 else ("tred:coat" if cx > 2 else m), 1)
    for x, w in ((-1.5, 3.4), (1.7, 2.6)):
        plate([(-w / 2, 3.45), (-w / 2 + .15, 1.7), (-w / 4, 2.1), (0, 1.5), (w / 4, 2.0), (w / 2 - .1, 1.6), (w / 2, 3.45)], .2, "tcream:cloth", (x, -3.85, 0), (90, 0, 0), 0)
    lathe([(0, 0), (.9, 0), (1.25, 1.5), (1.05, 1.5), (0, 1.2)], "kstraw:straw", (-4.6, -4.3 + .4, 0), n=10, scale=(1, .8, 1))
    for i in range(5):
        ico((-4.6 + cos(i * 1.3) * .5, -3.9 + sin(i * 1.3) * .3, 1.45), .45, "tleafL:leaf", 1)
    for i in range(12):                                   # carrots that lie in the third crate
        x, z = 2.2 + (i % 4) * .72 + u(-.08, .08), 4.15 + (i // 4) * .34
        with at((x, -2.75 - (i // 4) * .1, z), (90, 0, u(-8, 8))):
            lathe([(0, -1.1), (.22, -.2), (.34, .85), (0, 1.0)], "tamber:food", n=6)
        leaf((x, -3.95, z), (0, -1, .7), .6, pick(GREEN))
    barrel(4.6, 1.4, 0, 1.0, 2.4)


def well():
    ring(3.9, 0, 3.6, 1.2, 2.7, .28, core=False)
    lathe([(3.85, 0), (3.85, 3.6), (2.9, 3.6), (2.9, 1.0), (0, 1.0)], ["kmortar:sett", "kstone:sett", "kmortar:sett", "tskyD:ceramic"], n=18)
    for i in range(12):
        with at(rot=(0, 0, i * 30 + 15)):
            block(0, -3.6, 3.85, 1.95, 1.4, .55, "kstoneC:sett", .18)
    for s in (-1, 1):
        block(s * 3.6, 0, 6.0, .7, .8, 4.8, WOOD, .14)
        bar((s * 3.6, 0, 7.0), (s * 2.4, 0, 8.3), .45, WOODD)
    block(0, 0, 8.4, 8.4, .8, .6, WOOD, .12)
    cyl((0, 0, 6.6), .42, 7.6, "kwoodL:beam", (0, 90, 0), .08, 10)
    for i in range(6):
        torus((-.9 + i * .34, 0, 6.6), .5, .14, "kstraw:straw", (0, 90, 0), n=10, k=4)
    bar((3.6, 0, 6.6), (4.35, 0, 6.6), .28, IRON)
    bar((4.35, 0, 6.6), (4.35, -.2, 5.6), .25, IRON)
    bar((4.0, -.2, 5.6), (4.55, -.2, 5.6), .3, WOOD)
    bar((.3, -.5, 6.5), (.3, -.5, 5.6), .12, "kstraw:straw")
    barrel(.3, -.5, 4.3, .75, 1.3)
    torus((.3, -.5, 5.6), .62, .07, IRON, (90, 0, 0), arc=180, n=10, k=4)
    for s in (-1, 1):
        tiles((-4.5, -3.3, 8.5) if s < 0 else (4.5, 3.3, 8.5), (4.5, -3.3, 8.5) if s < 0 else (-4.5, 3.3, 8.5),
              (4.5, 0, 10.7) if s < 0 else (-4.5, 0, 10.7), (-4.5, 0, 10.7) if s < 0 else (4.5, 0, 10.7), 3, 1.8)
    block(0, 0, 10.75, 9, .55, .45, "kslateD:slate", .12)
    for x in (-3.6, 3.6):
        plate([(-2.7, 8.5), (2.7, 8.5), (0, 10.3)], .4, WOODL, (x + .2, 0, 0), (90, 0, 90), 0)
    for x, y in ((-3.9, -2.4), (3.4, -3.3), (1, 4)):
        tuft(x, y, .6)


def haywagon():
    for i in range(5):
        block(.9, -2.0 + i * 1.0, 2.35, 8.6, .96, .4, pick([WOODL, "kwood:planks"]), .08)
    for s in (-1, 1):
        for z in (3.05, 3.95):
            block(.9, s * 2.55, z, 8.8, .35, .75, WOODL, .1)
        for x in (-3.3, -.5, 2.3, 5.1):
            block(x, s * 2.75, 3.2, .4, .35, 2.4, WOOD, .08)
        block(.9, s * 1.9, 2.0, 8.8, .5, .5, WOODD)
        bar((-3.4, s * 1.9, 2.0), (-7.6, s * 1.5, .3), .45, WOOD)
        with at((1.6, s * 3.1, 2.2), (0, 0, 90)):
            wheel(0, 0, 0, 2.2, .55)
    for x in (-3.4, 5.2):
        for z in (3.05, 3.95):
            block(x, 0, z, .35, 4.9, .75, WOODL, .1)
    cyl((1.6, 0, 2.2), .26, 6.6, IRON, (90, 0, 0), 0, 8)
    block(-3.6, 0, 1.1, .4, .4, 2.2, WOODD)
    bar((-7.2, -1.55, .5), (-7.2, 1.55, .5), .35, WOODD)
    straw(.9, 0, 3.4, 4.5, 2.7, 3.8, 52, seed=2)
    straw(-1.6, -.3, 3.6, 2.4, 2.3, 3.0, 8, seed=5)


def catapult():
    for s in (-1, 1):
        block(s * 3.3, 0, 2.3, 1.1, 14.6, 1.2, WOOD, .22)
        # the two A frames that carry the axle
        bar((s * 3.3, -4.2, 2.6), (s * 3.3, 1.1, 7.4), .95, WOOD)
        bar((s * 3.3, 5.0, 2.6), (s * 3.3, 1.9, 7.4), .95, WOOD)
        bar((s * 3.3, -3.4, 2.6), (s * 3.3, -1.8, 12.4), .95, WOODD)
        bar((s * 3.3, .9, 7.0), (s * 3.3, -1.8, 11.4), .7, WOOD)
        block(s * 3.3, 1.5, 6.5, 1.25, 1.7, 1.9, WOODD, .25)
        cyl((s * 4.05, 1.5, 6.5), .5, .45, IRON, (0, 90, 0), .08, 10)
        for y in (-6.2, -3.6, 5.0):
            block(s * 3.3, y, 2.95, 1.25, .55, .15, IRON)
        for y in (-5.2, 5.4):
            with at((s * 4.5, y, 2.0)):
                wheel(0, 0, 0, 2.0, .8, 8)
    for y in (-6.6, -1.2, 3.6, 6.8):
        block(0, y, 2.2, 6.0, .9, .9, WOODD, .18)
    for y in (-5.2, 5.4):
        cyl((0, y, 2.0), .3, 9.2, IRON, (0, 90, 0), 0, 8)
    block(0, -1.8, 12.2, 8.2, 1.3, 1.4, WOOD, .28)
    for i in range(3):
        torus((-.8 + i * .8, -1.8, 12.2), .95, .26, "kstraw:straw", (0, 90, 0), n=8, k=3)
    for x in (-3.3, 3.3):
        block(x, -1.8, 12.2, 1.3, 1.5, 1.6, IRON, .18)
    # the winch at the back and a pile of stone balls in front
    cyl((0, 6.0, 3.6), .65, 7.2, "kwoodL:beam", (0, 90, 0), .1, 10)
    for i in range(4):
        torus((-.9 + i * .3, 6.0, 3.6), .72, .14, "kstraw:straw", (0, 90, 0), n=8, k=3)
    for x in (-3.9, 3.9):
        for a in (0, 90):
            bar((x, 6.0 - cos(rad(a)) * 1.5, 3.6 - sin(rad(a)) * 1.5), (x, 6.0 + cos(rad(a)) * 1.5, 3.6 + sin(rad(a)) * 1.5), .3, WOODD)
    for x, y, z in ((-1.1, -6.4 + 3.0, .9), (.7, -3.0, .9), (-.2, -2.0, .9)):
        ico((x, y, z), .95, "tstone:sett", 2)
    pass


def catapultarm():
    """Its own origin is the axle. It lies back towards +Y, the spoon at the far end."""
    cyl((0, 0, 0), .42, 6.4, IRON, (0, 90, 0), .06, 10)
    bar((0, -1.6, -.45), (0, 5.8, 1.7), 1.15, "kwood:beam", .95)
    block(0, -1.7, -.45, 2.0, 1.5, 1.7, IRON, .3)
    for y in (.0, 2.4, 4.6):
        block(0, y, .02 + .29 * y, 1.4, .5, 1.3, IRON, .1)
    for i in range(5):
        torus((0, -.55 + i * .27, -.05), .82, .14, "kstraw:straw", (90, 0, 0), n=10, k=4)
    with at((0, 6.75, 2.0), (16, 0, 0)):
        lathe([(0, -.35), (.9, -.2), (1.6, .55), (1.7, .85), (1.4, .85), (1.2, .5), (0, .1)], "kwood:beam", n=14)
        torus((0, 0, .7), 1.66, .17, IRON, n=16, k=4)
        for s in (-1, 1):
            ico((s * 1.65, 0, .6), .22, IRONL, 1)


def firebasket():
    for i in range(3):
        a = i * 2 * pi / 3 + pi / 2
        bar((1.5 * cos(a), 1.5 * sin(a), .1), (.35 * cos(a), .35 * sin(a), 4.6), .32, IRON)
        ico((1.5 * cos(a), 1.5 * sin(a), .22), .28, IRON, 1)
    torus((0, 0, 2.2), .95, .12, IRON, n=12, k=4)
    cyl((0, 0, 4.6), .5, .6, IRONL, b=.1, n=10)
    lathe([(0, 4.7), (1.0, 4.85), (1.1, 5.2), (0, 5.0)], IRON, n=12)
    for i in range(10):
        a = i * pi / 5
        bar((1.05 * cos(a), 1.05 * sin(a), 5.0), (1.55 * cos(a), 1.55 * sin(a), 7.0), .2, IRON)
    for z, r in ((5.15, 1.12), (6.95, 1.55)):
        torus((0, 0, z), r, .17, IRON, n=16, k=4)
    for i in range(7):
        ico((u(-.6, .6), u(-.6, .6), 5.45), u(.45, .65), pick(["ksoot:coat", "g_warm"]), 1)
    flame(0, 0, 5.8, 1.42)
    for i in range(5):
        x, y = .75 * cos(i * 1.26), .75 * sin(i * 1.26)
        lathe([(0, 0), (.34, .5), (.14, 1.1), (0, u(1.7, 2.6))], FIRE, (x, y, 5.6), (u(-9, 9), u(-9, 9), 0), n=5)


def shieldrack():
    for s in (-1, 1):
        for t in (-1, 1):
            bar((s * 4.5, t * 1.45, .1), (s * 4.5, t * .15, 6.8), .5, WOOD)
        block(s * 4.5, 0, 3.6, .55, 1.9, .5, WOODD, .1)
        ico((s * 4.5, 0, 6.9), .42, WOODD, 1)
    for z, y in ((1.5, -1.15), (5.9, -.4)):
        block(0, y, z, 10, .55, .6, WOOD, .14)
    block(0, .6, 4.5, 9.4, .4, .5, WOODD, .1)
    # blunt training weapons: round-nosed spear heads and a round-edged axe, all wood and dull iron
    for i, x in enumerate((-3.3, -1.1, 1.1, 3.3)):
        bar((x, .9, .3), (x, -.05, 7.4), .34, "kwoodL:beam")
        cyl((x, -.06, 7.45), .26, .5, IRON, b=0, n=8)
        if i < 3:
            plate([(-.18, 7.6), (-.55, 8.15), (-.28, 8.75), (0, 8.9), (.28, 8.75), (.55, 8.15), (.18, 7.6)], .24, "kironL:shiny", (x, .06, 0), (90, 0, 0), .08, seg=1)
        else:
            bar((x, -.06, 7.6), (x, -.1, 8.8), .26, "kwoodL:beam")
            plate([(0, 7.9), (.75, 7.55), (1.15, 7.9), (1.2, 8.45), (.85, 8.85), (0, 8.5)], .24, "kironL:shiny", (x, .02, 0), (90, 0, 0), .08, seg=1)
    for x, quart in ((-2.2, True), (2.2, False)):
        with at((x, -1.55, 0), (-8, 0, 0)):
            pts = [(-1.7, 5.9), (-1.7, 3.6), (-1.1, 2.3), (0, 1.3), (1.1, 2.3), (1.7, 3.6), (1.7, 5.9)]
            plate(pts, .35, IRONL, (0, 0, 0), (90, 0, 0), .1, seg=1)
            if quart:
                for m, q in (("kred:cloth", [(-1.42, 5.62), (-1.42, 3.9), (0, 3.9), (0, 5.62)]), ("kgold:cloth", [(0, 5.62), (0, 3.9), (1.42, 3.9), (1.42, 5.62)]),
                             ("kgold:cloth", [(-1.42, 3.9), (-.95, 2.45), (0, 1.65), (0, 3.9)]), ("kred:cloth", [(0, 3.9), (0, 1.65), (.95, 2.45), (1.42, 3.9)])):
                    plate(q, .14, m, (0, -.34, 0), (90, 0, 0), 0)
            else:
                plate([(-1.42, 5.62), (-1.42, 3.65), (-.95, 2.45), (0, 1.65), (.95, 2.45), (1.42, 3.65), (1.42, 5.62)], .14, "kblue:paintwood", (0, -.34, 0), (90, 0, 0), 0)
                # a white lion, standing up, looking to the left
                # body, chest, mane, head, paws and tail: each a simple shape of its own
                parts = [[(-.35, 2.9), (.3, 2.75), (.55, 3.3), (.15, 3.9), (-.45, 4.2)], [(-.6, 3.8), (-.1, 3.6), (.45, 4.3), (.1, 4.75), (-.5, 4.55)],
                         [(-.45, 4.25), (.4, 4.15), (.85, 4.55), (.55, 4.75), (.8, 5.1), (.35, 5.1), (.3, 5.5), (-.05, 5.2), (-.4, 5.45), (-.5, 4.9)],
                         [(-.45, 4.6), (-.4, 5.2), (-.9, 5.15), (-1.15, 4.95), (-.8, 4.85), (-1.05, 4.6)],
                         [(-.45, 4.3), (-.55, 3.85), (-1.25, 4.15), (-1.45, 4.55), (-1.1, 4.6), (-1.0, 4.4)], [(-.4, 3.6), (-.3, 3.15), (-1.0, 3.2), (-1.35, 3.5), (-1.25, 3.75), (-.95, 3.55)],
                         [(-.35, 3.0), (.05, 2.9), (-.3, 2.35), (-.2, 2.05), (-.75, 2.05), (-.65, 2.35)], [(.05, 2.85), (.45, 3.05), (.7, 2.4), (.95, 2.05), (.4, 2.05), (.4, 2.45)],
                         [(.35, 3.05), (.95, 3.3), (1.2, 3.95), (.95, 4.0), (.75, 3.5), (.4, 3.35)], [(1.2, 3.95), (.95, 4.0), (.85, 4.55), (1.0, 4.55)], [(.85, 4.55), (1.0, 4.45), (1.35, 4.8), (1.25, 5.25), (.8, 5.05)]]
                for i, part in enumerate(parts):
                    plate(part, .1 + i * .004, "twhite:coat", (0, -.48, 0), (90, 0, 0), 0)


def stackedbarrels():
    barrel(-2.8, -.9, 0, 1.6, 3.8)
    barrel(-2.6, 1.6, 0, 1.3, 3.4)
    barrel(-2.7, -.4, 3.8, 1.35, 3.0)
    crate(1.0, .2, 0, 3.6, 4)
    crate(3.2, -1.2, 0, 2.6, -12)
    crate(1.3, .4, 3.6, 2.9, 18)
    ico((3.6, 1.6, 1.1), (1.0, 1.0, 1.2), "tstone:canvas", 2, .12, 1.3, angle=50)
    cyl((3.6, 1.6, 2.35), .36, .5, "tstone:canvas", b=0, n=8, r2=.55)


def strawdummy():
    for t in (0, 90):
        with at(rot=(0, 0, t + 45)):
            block(0, 0, .3, 3.6, .6, .6, WOOD, .14)
    block(0, 0, 2.2, .55, .55, 4.0, WOOD, .12)
    for i in range(10):
        bar((u(-.4, .4), u(-.4, .4), 3.0), (u(-.9, .9), u(-.9, .9), 2.0), .12, "kstraw:straw")
    lathe([(0, 2.7), (.8, 2.8), (1.0, 3.7), (.95, 4.8), (.6, 5.5), (0, 5.6)], "kburlap:canvas", n=12, scale=(1.1, .85, 1))
    torus((0, 0, 3.3), 1.0, .14, "kwoodD:beam", n=14, k=4, rot=(0, 0, 0))
    block(0, .1, 5.0, 4.2, .4, .4, WOOD, .1)
    for s in (-1, 1):
        bar((s * .9, .05, 5.0), (s * 1.95, .05, 5.0), .9, "kburlap:canvas")
        for i in range(9):
            bar((s * 1.95, .05, 5.0), (s * u(2.35, 2.5), u(-.45, .45), 5.0 + u(-.55, .55)), .13, "kstraw:straw")
    ico((0, 0, 6.45), (.82, .78, .9), "kburlap:canvas", 2, .06, 1.2, angle=50)
    torus((0, 0, 5.65), .48, .15, "kwoodL:straw", n=12, k=4)
    for i in range(8):
        bar((u(-.25, .25), u(-.25, .25), 7.15), (u(-.55, .55), u(-.55, .55), u(7.35, 7.5)), .12, "kstraw:straw")
    for s in (-1, 1):
        for x in (1.15, 1.75):
            torus((s * x, .05, 5.0), .48, .1, "kwoodL:straw", (0, 90, 0), n=10, k=3)
    for z in (4.95, 3.75):
        torus((0, 0, z), 1.04, .11, "kwoodL:straw", n=14, k=3)
    with at((0, -1.0, 0)):
        pts = [(-.8, 5.0), (-.8, 4.0), (-.45, 3.45), (0, 3.1), (.45, 3.45), (.8, 4.0), (.8, 5.0)]
        plate(pts, .2, IRONL, (0, 0, 0), (90, 0, 0), .06, seg=1)
        plate([(-.66, 4.86), (-.66, 4.02), (-.38, 3.56), (0, 3.28), (0, 4.86)], .1, "kred:cloth", (0, -.2, 0), (90, 0, 0), 0)
        plate([(0, 4.86), (0, 3.28), (.38, 3.56), (.66, 4.02), (.66, 4.86)], .1, "kgold:cloth", (0, -.2, 0), (90, 0, 0), 0)


def castlebanner():
    lathe([(0, 0), (1.5, 0), (1.4, .35), (.7, .5), (.45, .95), (0, .95)], "kiron:coat", n=14)
    cyl((0, 0, 6.1), .2, 10.6, WOODD, b=0, n=8)
    lathe([(.2, 11.2), (.38, 11.5), (.14, 11.8), (0, 12.0)], "kironL:shiny", n=8)
    banner(0, 10.9, 3.0, 7.0, -.3, pole=False)
    block(0, -.3, 11.0, 3.4, .35, .35, WOODD, .08)
    for s in (-1, 1):
        ico((s * 1.55, -.3, 11.0), .15, "kgold:coat", 1)


def watertrough():
    for side, w, d in ((0, 8, 4), (2, 8, 4), (1, 3.0, 8), (3, 3.0, 8)):
        with face(side, 7.5, 3.5):
            x = 3.75 if side % 2 == 0 else 1.75
            courses(-x, x, .35, 2.9, 1.25, 1.75, (), 0, out=.16, stones=["kstone:sett", "kstoneB:sett", "kstone:sett"])
    block(0, -1.35, 1.6, 7.45, .75, 2.9, MORTAR)
    block(0, 1.35, 1.6, 7.45, .75, 2.9, MORTAR)
    for s in (-1, 1):
        block(s * 3.35, 0, 1.6, .75, 2.0, 2.9, MORTAR)
    block(0, 0, .25, 8, 4, .5, "kstoneB:sett", .14)
    for s in (-1, 1):
        for i in range(3):
            block(-2.62 + i * 2.62, s * 1.52, 3.28, 2.58, .95, .65, "kstoneC:sett", .2)
        block(s * 3.5, 0, 3.28, .95, 2.05, .65, "kstoneC:sett", .2)
    block(0, 0, 2.75, 6.1, 2.2, .3, "kwater:ceramic")
    torus((1.6, -2.0, 1.7), .55, .13, IRON, (90, 0, 0), n=12, k=4)
    block(1.6, -1.95, 2.25, .5, .3, .5, IRON, .08)
    for x, z in ((-2.6, 3.05), (1.4, 3.05), (3.4, 3.05)):
        moss(x, -1.6 if x < 3 else .6, z, 1.0, .5, 5)
    for x, y in ((-3.4, -1.7), (3.35, -1.75), (-.8, -1.85), (-2.9, -1.85), (3.45, 1.2), (-3.45, 1.3)):
        tuft(x, y, .55)


YARD = dict(CastleStall=stall, CourtWell=well, HayWagon=haywagon, BigCatapult=catapult, BigCatapultArm=catapultarm, FireBasket=firebasket,
            ShieldRack=shieldrack, StackedBarrels=stackedbarrels, StrawDummy=strawdummy, CastleBanner=castlebanner, WaterTrough=watertrough)
