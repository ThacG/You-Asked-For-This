"""The research hut, the rope bridge, the mine lift with its cage, the lava pump and its wheel."""
from lavakit import *  # noqa: F403

S = (-1, 1)


def arch_pts(w, z0, rise, n=8):
    return [(-w / 2 * cos(pi * i / n), z0 + rise * sin(pi * i / n)) for i in range(n + 1)]


def vault(x0, x1, y, w, z0, rise, m, rib=None, ribs=()):
    """A barrel roof along X: skin and both gables."""
    pts = arch_pts(w, z0, rise, 7)
    for (a, p), (b, q) in zip(pts, pts[1:]):
        face([(x0, y + a, p), (x0, y + b, q), (x1, y + b, q), (x1, y + a, p)][::-1], m)
    face([(x1, y + a, p) for a, p in pts], "vteal:paintwood")
    face([(x0, y + a, p) for a, p in pts][::-1], "vteal:paintwood")
    for x in ribs:
        sweep([(x, y + a, p + .08) for a, p in pts], .42, rib or BRASS, section=SQ, angle=30)


def window(p, w, h, way=0, arched=True):
    """A lit window with brass frame. way 0 looks to -y, 90 to +x, 180 to +y, -90 to -x."""
    with at(p, (0, 0, way)):
        pts = [(-w / 2, 0), (w / 2, 0), (w / 2, h * .72), (w * .3, h * .95), (0, h), (-w * .3, h * .95), (-w / 2, h * .72)] if arched else [(-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h)]
        face([(x, -.12, z) for x, z in pts], WARM)
        sweep([(x, -.18, z) for x, z in pts + pts[:1]], .24, BRASS, section=SQ, angle=30)
        for x in ((-w / 6, w / 6) if w > 3 else (0,)):
            beam((x, -.2, 0), (x, -.2, h * .93), .18, "vrustD:coat")
        beam((-w / 2, -.2, h * .45), (w / 2, -.2, h * .45), .18, "vrustD:coat")


def stilt(x, y):
    """A round post on its stone foot, with an iron collar."""
    box((x, y, .75), (2.6, 2.6, 1.5), BLOCK, .3, seg=1)
    cyl((x, y, 7.0), .92, 11.4, WOOD, b=.15, n=8)
    cyl((x, y, 11.7), 1.1, .5, "vrustD:coat", b=0, n=8)


def stiltrow(side):
    """One outer side of the platform: four stilts, with crosses above the head."""
    with at((0, 0, 0), (0, 0, 90 * side)):
        y = -17.4
        xs = (-17.4, -6.2, 6.2, 17.4)
        for x in xs[:-1]:
            stilt(x, y)
        beam((-17.4, y, 6.2), (17.4, y, 6.2), .85, WOOD) if side else None
        for a, b in zip(xs, xs[1:]):
            if side == 0 and a < 0 < b:
                beam((a, y, 9.0), (a + 3, y, 12.2), .7, WOOD)
                beam((b, y, 9.0), (b - 3, y, 12.2), .7, WOOD)
                continue
            beam((a, y + .1, 6.4), (b, y + .1, 12.2), .7, WOOD)
            beam((a, y - .1, 12.2), (b, y - .1, 6.4), .7, WOOD)
            box(((a + b) / 2, y, 9.3), (1.4, 1.1, 1.4), "vrustD:coat", 0)
        if side == 0:                                     # crosses down to the ground beside the way in
            for a, b in ((-17.4, -6.2), (6.2, 17.4)):
                beam((a, y + .1, 1.4), (b, y + .1, 5.8), .7, WOOD)
                beam((a, y - .1, 5.8), (b, y - .1, 1.4), .7, WOOD)
        else:
            for a, b in zip(xs, xs[1:]):
                beam((a, y + .15, 1.4), (b, y + .15, 5.9), .6, WOODD)
                beam((a, y - .15, 5.9), (b, y - .15, 1.4), .6, WOODD)


def researchhut():
    # the dry store under the platform: dark walls well behind the stilts, one door
    for i in range(8):
        box((-10.1 + i * 2.89, 0, -.11), (2.85, 22, .2), "vwood:planks" if i % 2 else WOODL, 0)
    wall_ = "vblockD:sett"
    for s in S:
        box((s * 11, 0, 6.2), (1.2, 22, 12.4), wall_, .15, seg=1)
        box((s * 7.3, -11, 6.2), (8.6, 1.2, 12.4), wall_, .15, seg=1)
    box((0, 11, 6.2), (20.8, 1.2, 12.4), wall_, .15, seg=1)
    box((0, -11, 10.5), (6.2, 1.2, 3.8), wall_, .12, seg=1)
    for s in S:
        box((s * 3.45, -11.7, 4.4), (.9, .6, 8.8), BRASS, 0)
    box((0, -11.7, 9.1), (8.6, .6, 1.0), BRASS, 0)
    for x in (-7.3, 7.3):
        window((x, -11.65, 3.6), 3.2, 4.0, 0, False)
    for s in S:
        window((s * 11.65, 0, 3.6), 3.6, 4.0, 90 * s, False)
    window((0, 11.65, 3.6), 3.6, 4.0, 180, False)
    for side in range(4):
        stiltrow(side)
    lantern((-4.6, -12.6, 8.6), 1.2)
    beam((-4.6, -11.5, 8.6), (-4.6, -12.7, 8.6), .3, IRON)
    # inside: a desk with screens, shelves with sample jars, a map table
    box((0, 9.4, 3.0), (15, 2.0, .5), WOODL, 0)
    for x in (-7, 0, 7):
        box((x, 9.4, 1.4), (.8, 1.8, 2.8), WOODD, 0)
    for x in (-4.6, 0, 4.6):
        box((x, 9.8, 4.9), (4.0, 1.0, 3.0), "vsteelD:coat", 0)
        face([(x - 1.6, 9.25, 3.8), (x + 1.6, 9.25, 3.8), (x + 1.6, 9.25, 6.0), (x - 1.6, 9.25, 6.0)], "g_mint")
    for s in S:
        for z in (2.6, 6.0):
            box((s * 9.4, 1, z), (2.0, 9, .4), WOOD, 0)
            for i in range(3):
                if (i + int(z)) % 2:
                    box((s * 9.4, -2 + i * 3, z + 1.0), (1.5, 1.7, 1.5), ("vbrass:coat", "vcopper:coat", "vblue:coat")[i], 0)
                else:
                    cyl((s * 9.4, -2 + i * 3, z + 1.1), .65, 1.7, (WARM, "g_fire")[i % 2], n=6, b=0)
    box((-5.4, -5, 2.4), (5, 4, .5), WOODL, 0)
    for x in (-7.4, -3.4):
        for y in (-6.6, -3.4):
            box((x, y, 1.1), (.6, .6, 2.2), WOODD, 0)
    box((-5.4, -5, 2.72), (3.8, 3.0, .14), "vrope:canvas", 0)
    lantern((0, 0, 11.6), 1.6)
    # the deck with its yellow railing
    box((0, 0, 12.9), (37.6, 37.6, 1.4), "vwoodD:planks", .3, seg=1)
    for side in range(4):
        with at((0, 0, 0), (0, 0, 90 * side)):
            box((0, -18.5, 12.9), (37.8, .9, 1.9), "vrustD:coat", .2, seg=1)
            for x0, x1 in ((-18.4, 4.3), (8.7, 18.4)) if side == 0 else ((-18.4, 18.4),):     # open where the stair arrives
                rail([(x0, -18.4, 13.6), (x1, -18.4, 13.6)], 2.8, 5.3, w=.46)
    for sx in S:
        lantern((sx * 18.4, -18.9, 17.0), 1.2)
    # the cabin with its great barrel roof
    box((0, 1, 17.2), (28, 22, 7.2), "vteal:paintwood", .45, seg=1)
    box((0, 1, 13.9), (28.6, 22.6, .8), BRASS, .2, seg=1)
    box((0, 1, 20.8), (28.8, 22.8, .6), BRASS, 0)
    for x in (-14, -4.6, 4.6, 14):
        for y in (-10.1, 12.1):
            box((x, y, 17.3), (.9, .5, 6.8), "vrustD:coat", 0)
    vault(-14.2, 9.0, 1, 22.6, 21.0, 4.6, "vtealD:coat", BRASS, (-14.2, -6.4, 1.3, 9.0))
    for y in (-5.0, 7.0):
        beam((-14, y, 24.6), (9, y, 24.6), .4, BRASS)
    # the front bay with its big window
    box((2, -11.0, 17.2), (13, 3.2, 7.2), "vteal:paintwood", .3, seg=1)
    pts = arch_pts(13, 20.8, 3.2, 7)
    for (a, p), (b, q) in zip(pts, pts[1:]):
        face([(2 + a, -12.9, p), (2 + b, -12.9, q), (2 + b, -7, q), (2 + a, -7, p)], "vtealD:coat")
    face([(2 + a, -12.6, p) for a, p in pts], "vteal:paintwood")
    sweep([(2 + a, -12.85, p) for a, p in pts], .5, BRASS, section=SQ, angle=30)
    window((2, -12.65, 15.0), 10.6, 6.6, 0)
    for x in (-11.2, -7.2):
        window((x, -10.05, 15.6), 3.2, 4.4, 0)
    window((11.6, -10.05, 15.6), 3.2, 4.4, 0)
    for y in (-4.5, 6.5):
        window((14.05, y, 15.6), 4.6, 4.4, 90)
        window((-14.05, y, 15.6), 4.6, 4.4, -90)
    for x in (-8, 0, 8):
        window((x, 12.05, 15.6), 4.6, 4.4, 180)
    # domes, pipes and the dish
    lathe([(3.6, 23.4), (3.6, 26.2), (4.0, 26.4), (3.6, 26.8), (3.0, 27.9), (1.5, 28.7), (.5, 28.9), (0, 28.9)], [BRASS, BRASS, BRASS, "vrust:coat", "vrust:coat", "vrust:coat", BRASS], (-6, 4, 0), n=12, angle=50)
    cyl((-12.6, 6, 24.8), .55, 7.0, IRON, b=.1, n=8)
    cyl((-12.6, 6, 28.6), .95, .6, BRASS, b=.15, n=8)
    lathe([(1.8, 0), (1.8, 2.2), (1.2, 3.1), (0, 3.4)], [BRASS, "vrust:coat", "vrust:coat"], (12, 7, 20.8), n=10, angle=40)
    beam((10.4, -2, 21), (10.4, -2, 26.4), 1.1, IRON)
    for k in S:
        beam((10.4 + k * 2.4, -2, 21.5), (10.4, -2, 25.6), .5, IRON)
    with at((10.2, -2.6, 26.6), (72, 0, -14)):
        lathe([(0, -.3), (2.4, .1), (4.0, 1.0), (4.2, 1.4)], "vblock:coat", n=18, angle=40)
        lathe([(0, -.05), (2.4, .4), (3.9, 1.25), (4.2, 1.4)], "vsteel:coat", n=18, inside=True, angle=40)
        torus((0, 0, 1.4), 4.16, .28, BRASS, n=18, k=4)
        for i in range(3):
            a = i * 2.094 + .5
            beam((cos(a) * 4.0, sin(a) * 4.0, 1.4), (0, 0, 3.0), .22, IRON)
        ico((0, 0, 3.05), .55, BRASS, 1)
    # the stair up the front, on the right, outside the edge of the deck, with a landing one steps over from
    a, b = Vector((18.6, -20.15, .2)), Vector((8.5, -20.15, 13.5))
    box((6.5, -20.05, 13.25), (4.4, 2.5, .7), "vwoodD:planks", .1, seg=1)
    rail([(4.4, -19.1, 13.6), (4.4, -21.15, 13.6), (8.5, -21.15, 13.6)], 2.8, 4.1, w=.36)
    for x, to in ((4.9, 6.0), (8.1, 6.6)):
        beam((x, -20.9, 13), (to, -17.8, 8.6), .5, WOOD)
    beam((13.4, -20.15, -.1), (13.4, -20.15, 6.9), .6, WOOD)
    for dy in (-1, 1):
        chunk(a + Vector((0, dy, 0)), b + Vector((0, dy, 0)), .55, YELD, .1)
    for i in range(1, 10):
        p = a.lerp(b, i / 10)
        box((p.x, p.y, p.z + .3), (1.15, 2.1, .28), IRON, 0)
    for i in range(5):
        p = a.lerp(b, i / 4)
        beam((p.x, -21.15, p.z), (p.x, -21.15, p.z + 2.6), .28, YEL)
    beam((a.x, -21.15, a.z + 2.6), (b.x, -21.15, b.z + 2.8), .36, YEL)


def ropebridge():
    for i in range(13):
        y = -8.34 + i * 1.39
        box((0, y, -.07 - .04 * (i % 3 == 1)), (6.7 + .25 * ((i * 5) % 3 - 1), 1.24, .42), "vwoodL:planks" if i % 3 else "vwood:planks", .09, (0, 0, ((i * 7) % 3 - 1) * 1.2), seg=1)
    for s in S:
        box((s * 2.7, 0, -.42), (.6, 17.6, .4), WOODD, 0)
        for u in S:
            x, y = s * 3.45, u * 8.45
            box((x, y, .2), (1.5, 1.5, 1.3), BLOCKD, .2, seg=1)
            box((x, y, 2.75), (1.05, 1.05, 4.9), WOOD, .18, seg=1)
            box((x, y, 4.35), (1.22, 1.22, .6), YEL, .1, seg=1)
            box((x, y, 5.25), (.9, .9, .28), WOODD, .14, seg=1)
            bulb((x, y - u * .66, 4.35), .2, IRON)
            bulb((x + s * .66, y, 4.35), .2, IRON)
        top = lambda t: (s * 3.35, -8.2 + 16.4 * t, 4.35 - 1.9 * 4 * t * (1 - t))
        low = lambda t: (s * 3.35, -8.2 + 16.4 * t, 1.5 - .8 * 4 * t * (1 - t))
        sweep([top(i / 14) for i in range(15)], .19, "vrope:canvas", 5)
        sweep([low(i / 10) for i in range(11)], .13, "vrope:canvas", 4)
        for i in range(1, 12):
            a, b = Vector(top(i / 12)), Vector((s * 3.3, -8.2 + 16.4 * i / 12, -.1))
            rope(a, b, .1, "vrope:canvas")
            bulb(a, .24, "vrope:canvas")


def minelift():
    iron, dark = "vrust:rustpaint", "vrustD:rustpaint"
    cy = -2.9                                             # the tower stands back, the cage hangs in front of it
    with at((0, cy, 0)):
        for s in S:
            for u in S:
                box((s * 4.4, u * 3.2, .45), (2.0, 2.0, .9), BLOCK, .25, seg=1)
                chunk((s * 4.4, u * 3.2, .6), (s * 3.4, u * 2.6, 31), 1.1, iron, .18)
                for z in (9, 16, 23, 30):
                    w, v = 4.4 - z / 31, 3.2 - .6 * z / 31
                    box((s * w, u * v, z), (1.4, 1.4, 1.3), dark, .2, seg=1)
                    bulb((s * w, u * (v + .8), z), .22, BRASS)
        w = lambda z: 4.4 - z / 31
        v = lambda z: 3.2 - .6 * z / 31
        levels = (1.5, 9, 16, 23, 30)
        for z in levels[1:]:
            for s in S:
                box((0, s * v(z), z), (2 * w(z), .6, .75), iron, .12, seg=1)
                box((s * w(z), 0, z), (.6, 2 * v(z), .75), iron, .12, seg=1)
        for a, b in zip(levels, levels[1:]):
            for s in S:
                if a > 8 or s < 0:
                    beam((-w(a), s * v(a), a), (w(b), s * v(b), b), .5, dark)
                    beam((w(a), s * v(a) + .1, a), (-w(b), s * v(b) + .1, b), .5, dark)
                beam((s * w(a), -v(a), a), (s * w(b), v(b), b), .5, dark)
                beam((s * w(a) + .1, v(a), a), (s * w(b) + .1, -v(b), b), .5, dark)
        # the deck of the winch and the great drum
        for s in S:
            box((0, s * 2.8, 30.9), (10, 1.2, 1.0), WOOD, .2, seg=1)
            box((s * 3.9, 0, 30.9), (1.2, 4.6, 1.0), WOOD, .2, seg=1)
            chunk((s * 3.9, -2.4, 31), (s * 3.9, -.4, 33.4), .9, dark)
            chunk((s * 3.9, 2.4, 31), (s * 3.9, -.4, 33.4), .9, dark)
        cylb((-4.8, -.4, 33.4), (4.8, -.4, 33.4), .55, IRON, 8, .1)
        cylb((-2.6, -.4, 33.4), (2.6, -.4, 33.4), 2.0, "vblack:coat", 14, .15)
        for i in range(7):
            torus((-2.1 + i * .7, -.4, 33.4), 2.06, .28, "vsteelD:coat", (0, 90, 0), n=14, k=4)
        for x in (-3.0, 3.0):
            cylb((x - .3, -.4, 33.4), (x + .3, -.4, 33.4), 3.1, iron, 18, .18)
            torus((x + (.36 if x > 0 else -.36), -.4, 33.4), 2.35, .26, dark, (0, 90, 0), n=18, k=4)
            for i in range(6):
                a = i * pi / 3
                beam((x * 1.13, -.4, 33.4), (x * 1.13, -.4 + cos(a) * 2.35, 33.4 + sin(a) * 2.35), .34, dark)
            cylb((x, -.4, 33.4), (x * 1.42, -.4, 33.4), .75, BRASS, 8, .12)
        for z, x in ((14.6, -3.6), (23.4, 3.3)):
            lantern((x, 3.6, z), 1.6)
            beam((x, 2.6, z + .2), (x, 3.7, z + .2), .25, IRON)
        for x, y, z, s in ((-2.2, .9, .95, 1.9), (-.3, 1.1, .8, 1.6), (-2.0, .9, 2.6, 1.4), (2.3, .8, .9, 1.8)):
            box((x, y, z), (s, s, s), WOODL, .16, seg=1)
            for k in S:
                box((x, y, z + k * (s / 2 - .18)), (s + .14, s + .14, .28), WOODD, 0)
    # the arm out to the pulley above the cage
    for x in (-1.1, 1.1):
        chunk((x, cy + 2.6, 31.2), (x, 3.9, 31.2), .8, WOOD, .12)
        chunk((x, cy + 2.6, 25.0), (x, 3.0, 30.8), .65, dark, .1)
    cylb((-.5, 3.4, 31.6), (.5, 3.4, 31.6), 1.4, IRON, 12, .15)
    cylb((-1.3, 3.4, 31.6), (1.3, 3.4, 31.6), .3, BRASS, 8, .05)
    sweep([(0, cy - .4, 35.4), (0, 3.4, 33.0), (0, 3.4, 20), (0, 3.4, 11.2)], .22, IRON, 6)
    box((0, 3.4, 11.4), (.9, .9, 1.0), BRASS, .2, seg=1)


def basket():
    """The cage of the lift, a yellow lantern big enough for two."""
    with at((0, 3.4, 0)):
        cyl((0, 0, .3), 3.55, .6, YELD, b=.18, n=8)
        cyl((0, 0, .66), 2.9, .12, IRON, b=0, n=8)
        ring = [(cos(i * pi / 4 + pi / 8) * 3.2, sin(i * pi / 4 + pi / 8) * 3.2) for i in range(8)]
        for i, (x, y) in enumerate(ring):
            u, v = ring[(i + 1) % 8]
            beam((x, y, .5), (x, y, 7.6), .42, YEL)
            beam((x, y, 7.6), (u, v, 7.6), .7, YEL)
            if not (y > 1 and v > 1):                     # the way in, towards the prompt
                beam((x, y, 3.0), (u, v, 3.0), .45, YELD)
                beam((x, y, 1.2), (u, v, 1.2), .3, YELD)
                for t in (.33, .67):
                    a, b = x + (u - x) * t, y + (v - y) * t
                    beam((a, b, .6), (a, b, 7.6), .18, YEL if i % 2 else BRASS)
        lathe([(3.55, 7.7), (3.6, 8.2), (3.0, 8.5), (2.7, 9.2), (1.7, 9.9), (.6, 10.2), (0, 10.25)], [YELD, YEL, "vyelD:coat", YEL, "vyelD:coat", YEL], n=16, angle=40)
        lathe([(3.5, 7.75), (0, 7.75)], "vyelD:coat", n=8, angle=30)
        cyl((0, 0, 10.4), .5, .5, BRASS, b=.12, n=8)
        torus((0, 0, 10.95), .45, .15, IRON, (90, 0, 0), n=10, k=4)
        lantern((0, 0, 7.6), 1.5)


def lavapump():
    # the stone plinth in two steps
    box((.9, .3, .75), (8.8, 7.4, 1.5), BLOCK, .3, seg=1)
    box((.9, .5, 1.75), (7.8, 6.0, .6), BLOCKD, .2, seg=1)
    cyl((-4.4, .2, .55), 1.4, 1.1, BLOCK, b=.25, n=12)
    lathe([(1.38, 1.05), (1.38, 1.6), (1.2, 1.7)], IRON, (-4.4, .2, 0), n=12, angle=30)
    # the glowing elbow, fat and round
    sweep(curve([(-4.4, .2, 1.4), (-4.4, .2, 3.2), (-4.3, .2, 4.7), (-3.9, .2, 5.4), (-3.3, .2, 5.5)], 4), 1.18, FIRE, 10)
    for p, turn in (((-4.4, .2, 1.95), (0, 0, 0)), ((-4.35, .2, 3.9), (0, 4, 0))):
        torus(p, 1.22, .2, BRASS, turn, n=12, k=4)
    cylb((-3.6, .3, 5.5), (-3.1, .3, 5.5), 1.65, YEL, 12, .18)
    # the drum, all of it in the open
    cylb((-3.2, .4, 5.2), (1.1, .4, 5.2), 2.0, "vrustD:rustpaint", 14, .3)
    for x in (-2.9, .8):
        cylb((x - .32, .4, 5.2), (x + .32, .4, 5.2), 2.3, YEL, 14, .14)
    cylb((-1.4, .4, 5.2), (-.7, .4, 5.2), 2.14, COPPER, 14, .1)
    for i in range(6):
        a = i * pi / 3 + .4
        bulb((-2.9, .4 + cos(a) * 2.34, 5.2 + sin(a) * 2.34), .2, IRON)
    for x in (-2.4, .3):
        box((x, .4, 2.7), (.9, 3.8, 1.6), IRON, .2, seg=1)
    # the small motor on top
    box((-1.1, .5, 7.5), (2.0, 2.2, .9), "vrust:rustpaint", .25, seg=1)
    cyl((-1.1, .5, 8.4), .55, 1.2, IRON, b=.1, n=8)
    cylb((-2.3, .5, 9.4), (.1, .5, 9.4), .7, "vsteelD:coat", 10, .18)
    for x in (-1.9, -.3):
        torus((x, .5, 9.4), .73, .14, BRASS, (0, 90, 0), n=10, k=4)
    sweep(curve([(.4, 1.6, 6.2), (2.0, 2.7, 6.2), (3.6, 2.8, 4.8), (3.9, 2.8, 2)], 4), .42, COPPER, 6)
    # the bearing stand of the wheel, beside the drum
    cylb((1.1, .4, 5.4), (2.2, .4, 5.4), .8, IRON, 8, .1)
    box((3.6, .1, 4.0), (1.5, 1.3, 4.0), "vrustD:coat", .25, seg=1)
    box((3.6, .1, 6.1), (2.0, 1.8, 1.4), IRON, .3, seg=1)
    cylb((3.6, .4, 6.2), (3.6, -1.6, 6.2), .42, IRON, 8, .08)
    # the yellow rail in front, low
    rail([(-2.6, -3.2, 2.2), (4.9, -3.2, 2.2)], 1.4, 2.4, w=.3, base=.8)
    rail([(4.9, -3.2, 2.2), (4.9, 1.4, 2.2)], 1.5, 2.3, w=.3, base=.8)


def wheel():
    """The flywheel of the pump, in the XZ plane."""
    c = (3.6, -1.45, 6.2)
    with at(c, (90, 0, 0), .8):
        lathe([(2.25, -.45), (2.95, -.5), (3.0, .5), (2.25, .45), (2.25, -.45)], RUST, n=20, angle=32)
        torus((0, 0, .52), 2.62, .2, COPPER, n=20, k=4)
        for i in range(6):
            a = i * pi / 3
            beam((0, 0, 0), (cos(a) * 2.35, sin(a) * 2.35, 0), .5, "vrust:coat")
        for i in range(8):
            a = i * pi / 4 + .2
            bulb((cos(a) * 2.62, sin(a) * 2.62, .62), .2, BRASS)
        cyl((0, 0, .2), .9, 1.2, BRASS, b=.22, n=10)
        cyl((0, 0, .95), .4, .5, IRON, b=.1, n=8)


BIG = {"ResearchHut": researchhut, "RopeBridge": ropebridge, "MineLift": minelift, "LiftCage": basket, "LavaPump": lavapump, "PumpWheel": wheel}
