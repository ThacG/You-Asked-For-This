"""The ring, the stands, the trapeze and everything small that stands around."""
from fairkit import *  # noqa: F403

SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]


def beam(a, b, w, m=WOOD):
    sweep([a, b], w * .5, m, section=SQ, angle=30)


def circusring():
    # sawdust on the ground, and a flat plank edge across the four ways in
    edge = [(8, 16.2), (12.4, 16.2), (15.1, 15.1), (16.2, 12.4), (16.2, 8)]
    inner = [(x * .93, y * .93) for x, y in edge]
    ring = []
    for k in range(4):
        c, s = (1, 0, -1, 0)[k], (0, 1, 0, -1)[k]
        ring += [Vector((x * c - y * s, x * s + y * c, .07)) for x, y in inner[::-1]]
    face(ring, "ftan:sand")
    for a in (0, 90, 180, 270):
        with at((0, 0, 0), (0, 0, a)):
            for i in range(8):
                box((-7 + i * 2, 16.2, .12), (1.94, 1.3, .14), "fred:paintwood" if i % 2 else "fcream:paintwood", 0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            # one corner of the curb: straight, round, straight
            path = [(8.0, 16.2), (12.4, 16.2)] + [(12.4 + 3.8 * sin(rad(a)), 12.4 + 3.8 * cos(rad(a))) for a in (18, 36, 54, 72)] + [(16.2, 12.4), (16.2, 8.0)]
            path = [(sx * x, sy * y) for x, y in path]
            if sx * sy < 0:
                path = path[::-1]
            outs, ins = [], []
            for i, p in enumerate(path):
                a, b = Vector((*path[max(i - 1, 0)], 0)), Vector((*path[min(i + 1, len(path) - 1)], 0))
                t = (b - a).normalized()
                o = Vector((-t.y, t.x, 0))
                if o.x * p[0] + o.y * p[1] < 0:
                    o = -o
                outs.append(o)
            def line(off, z):
                return [Vector((p[0], p[1], z)) + o * off for p, o in zip(path, outs)]
            section = [(.75, 0), (.75, 1.45), (.95, 1.55), (.95, 1.95), (.6, 2.05), (-.6, 2.05), (-.95, 1.95), (-.95, 1.55), (-.75, 1.45), (-.75, 0)]
            mats = [PRED, GOLD, GOLD, GOLD, PCREAM, GOLD, GOLD, GOLD, PRED]
            rows = [line(off, z) for off, z in section]
            if sx * sy < 0:
                grid(rows, lambda i, j: mats[i], 40)
            else:
                grid([r[::-1] for r in rows], lambda i, j: mats[i], 40)
            for end, way in ((0, -1), (len(path) - 1, 1)):
                t = (Vector((*path[end], 0)) - Vector((*path[end - way], 0))).normalized()
                pts = [Vector((path[end][0], path[end][1], z)) + outs[end] * off for off, z in section]
                n = (pts[1] - pts[0]).cross(pts[3] - pts[0])
                face(pts if n.dot(t) > 0 else pts[::-1], PREDD)
            for i in (0, 3, 6):
                a, b = Vector((*path[i], 0)), Vector((*path[i + 1], 0))
                o = (outs[i] + outs[i + 1]).normalized()
                for k in range(2 if (b - a).length > 3.5 else 1):
                    mid = a.lerp(b, (k + .5) / (2 if (b - a).length > 3.5 else 1))
                    for s in (1, -1):
                        with at(mid + o * s * .76 + Vector((0, 0, .75)), (0, 0, math.degrees(math.atan2(o.y * s, o.x * s)) + 90)):
                            star((0, 0, 0), .62, GOLDL, "-y", .12)
            for i, (p, o) in enumerate(zip(path, outs)):
                if i in (0, 2, 5, len(path) - 1):
                    ico((p[0], p[1], 2.12), .3, GOLD, 1)


def stands():
    for y, z in ((-4, 3.0), (0, 7.0), (4, 11.0)):
        # what people stand on, two benches, and the boards below
        for k in range(4):
            box((0, y - 1.5 + k, z - .16), (17.6, .94, .32), WOODL if k % 2 else "fwood:planks", .06, seg=1)
        box((0, y + .6, z + .55), (17.2, 1.1, .28), WOOD, .08, seg=1)
        for x in (-7.6, -2.6, 2.6, 7.6):
            box((x, y + .6, z + .22), (.4, .8, .5), WOODD, 0)
        for i in range(12):
            box((-8.07 + i * 1.467, y - 1.85, z - 1.75), (1.4, .24, 2.9), WOODD if i % 2 else "fwoodD:planks", 0)
    for x in (-8.75, -2.9, 2.9, 8.75):
        for y, h in ((-5.75, 3.0), (-1.9, 7.0), (2.1, 11.0), (5.75, 12.0)):
            box((x, y, h / 2), (.5, .5, h), WOOD, 0)
    for x in (-8.75, 8.75):
        beam((x, -5.7, .5), (x, 5.7, 10.4), .42, WOOD)
        beam((x, -1.9, 3.0), (x, -5.7, 3.0), .35, WOODD)
        beam((x, 2.1, 7.0), (x, -1.9, 7.0), .35, WOODD)
        beam((x, -1.9, .3), (x, 5.7, 6.0), .35, WOODD)
        beam((x, 2.1, .3), (x, 5.7, 3.4), .35, WOODD)
    for z in (4.0, 8.0):
        beam((-8.75, 5.75, z - 3.6), (8.75, 5.75, z), .35, WOODD)
    for x in (-8.75, 8.75):
        beam((x, -5.75, 4.4), (x, 5.75, 12.15), .4, GOLD)
        box((x, -5.75, 3.7), (.4, .4, 1.6), WOOD, 0)
    # the back rail with its flags
    for i in range(7):
        box((-8.75 + i * 2.916, 5.8, 11.6), (.3, .3, 1.2), WOOD, 0)
    beam((-8.9, 5.8, 12.15), (8.9, 5.8, 12.15), .4, GOLD)
    for s in (-1, 1):
        pennant(s * 8.75, 5.8, 11.8, 1.3, 1.6, RED, 180 if s > 0 else 0, r=.12)
    # red cloth with a gold edge in front of the lowest step
    for i in range(6):
        a, b = -9 + i * 3, -6 + i * 3
        scallop((a, -6.05, 2.75), (b, -6.05, 2.75), 1.7, RED if i % 2 else REDD, depth=.7)
        rope((a, -6.12, 1.6), ((a + b) / 2, -6.12, 1.1), .12, GOLD)
        rope(((a + b) / 2, -6.12, 1.1), (b, -6.12, 1.6), .12, GOLD)
        ico((a, -6.1, 2.8), .28, GOLD, 1)
    ico((9, -6.1, 2.8), .28, GOLD, 1)
    beam((-9, -6.0, 2.85), (9, -6.0, 2.85), .32, GOLD)


def trapeze():
    for s in (-1, 1):
        x = s * 5.7
        for t in (-1, 1):
            beam((x + s * .5, t * 3.1, .2), (x, t * .35, 25.0), .75, WOOD)
            box((x + s * .5, t * 3.1, .4), (1.3, 1.1, .8), GOLD, .12, seg=1)
        for z in (7.0, 16.0):
            k = 3.1 - 2.75 * z / 25
            beam((x + s * .36 * (1 - z / 25), -k, z), (x + s * .36 * (1 - z / 25), k, z), .45, WOODD)
        rope((x + s * .34, -2.3, 7.2), (x + s * .15, 1.1, 15.8), .16, IRON)
        rope((x + s * .34, 2.3, 7.2), (x + s * .15, -1.1, 15.8), .16, IRON)
        pennant(x, 0, 25.0, 1.3, 1.6, RED, 180 if s > 0 else 0, r=.14)
    beam((-6.6, 0, 25.0), (6.6, 0, 25.0), .85, WOOD)
    for s in (-1, 1):
        box((s * 5.7, 0, 25.0), (1.1, 1.4, 1.3), GOLD, .15, seg=1)
    # the swing
    for s in (-1, 1):
        rope((s * 2.0, 0, 24.8), (s * 2.0, 0, 16.2), .13, "ftan:canvas")
        cyl((s * 2.45, 0, 16.2), .42, .3, GOLD, (0, 90, 0), .06, 8)
    cyl((0, 0, 16.2), .25, 5.2, WOODL, (0, 90, 0), .04, 8)
    # the stand it is reached from
    box((-1.2, 1.6, 3.9), (6.6, 4.4, 7.4), PRED, .2, seg=1)
    for z in (.45, 7.35):
        box((-1.2, 1.6, z), (7.0, 4.8, .9), GOLD if z > 1 else PREDD, .15, seg=1)
    box((-1.2, 1.6, 8.0), (7.2, 5.0, .4), WOODL, .1, seg=1)
    star((-1.2, -.6, 4.0), 2.1, GOLD, "-y", .25)
    star((-1.2, 3.8, 4.0), 2.1, GOLD, "+y", .25)
    star((-4.5, 1.6, 4.0), 1.5, GOLD, "-x", .2)
    for x in (-4.4, 2.0):
        box((x, -.65, 3.9), (.4, .3, 6.4), GOLD, 0)
    # the ladder
    for dx in (-.95, .95):
        beam((3.6 + dx, -3.0, .1), (3.6 + dx, -.35, 9.4), .38, WOOD)
    for i in range(1, 9):
        t = i / 9.3
        y, z = -3.0 + 2.65 * t, .1 + 9.3 * t
        cyl((3.6, y, z), .17, 1.9, WOODL, (0, 90, 0), 0, 6)
    beam((1.9, -.35, 8.2), (4.6, -.35, 8.2), .3, WOODD)


def starcannon():
    ang = math.atan2(4.7, 5.6)
    lean = 90 - math.degrees(ang)
    with at((0, 2.55, 2.45), (lean, 0, 0)):
        lathe([(0, -1.05), (.55, -.95), (.65, -.55), (1.6, -.45), (2.3, .25), (2.35, 1.0), (2.15, 1.1), (2.0, 6.0), (2.5, 6.25), (2.55, 7.2), (2.3, 7.35), (1.85, 7.35), (1.8, 2.5), (0, 2.5)],
              [GOLD, GOLD, GOLD, PBLUE, GOLD, GOLD, PBLUE, GOLD, GOLD, GOLD, GOLD, "fblack:coat", "fblack:coat"], n=18, angle=35)
        for k, (a, z, r) in enumerate(((0, 2.5, 1.0), (0, 4.8, .8), (90, 3.6, 1.0), (270, 3.6, 1.0), (180, 2.5, .9), (180, 4.8, .8))):
            rr = 2.15 - .15 * (z - 1.1) / 4.9
            with at((0, 0, z), (0, 0, a)):
                star((0, -rr, 0), r, GOLDL, "-y", .15)
    for s in (-1, 1):
        x = s * 2.85
        with at((x, .9, 2.5), (0, 0, s * 90)):
            cyl((0, 0, 0), 2.5, .8, WOODD, (90, 0, 0), .2, 18)
            disc((0, -.4, 0), 2.0, PRED, "-y", .12, 18)
            star((0, -.54, 0), 1.6, GOLDL, "-y", .18)
            torus((0, -.45, 0), 2.1, .14, GOLD, (90, 0, 0), n=18, k=4)
            for i in range(8):
                bulb((2.25 * cos(i * pi / 4), -.45, 2.25 * sin(i * pi / 4)), .16, GOLD)
    cyl((0, .9, 2.5), .35, 5.8, IRON, (0, 90, 0), 0, 8)
    for s in (-1, 1):
        box((s * 1.75, 2.4, 1.5), (.8, 5.6, 1.1), PREDD, .2, (-12, 0, 0), seg=1)
    box((0, 4.6, .5), (4.3, 1.0, 1.0), WOODD, .15, seg=1)


def spottedcar():
    """The clown car: long along X with its face towards -X, a plain friendly smile."""
    paint, red = "fcream:coat", "fred:coat"
    body = [(-5.9, 1.2), (5.7, 1.2), (6.15, 2.2), (6.0, 3.4), (5.0, 4.2), (-2.4, 4.2), (-4.6, 3.95), (-5.8, 3.3), (-6.15, 2.2)]
    plate(body, 5.0, paint, (0, 2.5, 0), (90, 0, 0), .9, 2)
    cabin = [(-2.3, 3.9), (4.6, 3.9), (4.2, 5.8), (3.0, 6.75), (.2, 6.85), (-1.2, 6.2)]
    plate(cabin, 4.3, paint, (0, 2.15, 0), (90, 0, 0), .75, 2)
    for way in (-1, 1):
        name = "-y" if way < 0 else "+y"
        for pts in ([(-1.5, 4.45), (.75, 4.45), (.75, 6.2), (-.55, 6.05)], [(1.25, 4.45), (3.85, 4.45), (3.45, 5.75), (2.7, 6.2), (1.25, 6.2)]):
            flat(pts if way < 0 else [(-x, z) for x, z in pts], (0, way * 2.2, 0), "fglass:shiny", name, .1, GOLD)     # a face that looks back is turned round
        for x, z, r in ((-4.3, 3.0, .42), (-1.6, 2.2, .6), (1.3, 3.2, .45), (2.6, 1.9, .5), (4.9, 3.3, .42), (.2, 1.9, .3), (-.4, 3.5, .33), (3.9, 2.6, .28), (2.1, 6.45, .22)):
            y = 2.52 if z < 4 else 2.17
            disc((x, way * y, z), r, "fred:coat" if (int(x * 3) % 3) else "fblue:coat" if x > 0 else "fyellow:coat", name, .06, 10)
        for x in (-3.6, 3.7):
            # wheel and mudguard
            with at((x, way * 2.65, 1.45), (90, 0, 0)):
                lathe([(.55, -.55), (1.2, -.6), (1.45, -.35), (1.45, .35), (1.2, .6), (.55, .55)], "fblack:coat", n=14)
                lathe([(0, -.45), (.62, -.5), (.62, .5), (0, .45)], GOLD, n=10)
            star((x, way * 3.16, 1.45), .42, red, name, .06)
            sweep([(x - cos(pi * i / 7) * 1.72, way * 2.6, 1.45 + sin(pi * i / 7) * 1.72) for i in range(8)], .46, red, section=[(1, .45), (-1, .45), (-1, -.45), (1, -.45)], angle=30)
        box((0, way * 2.6, 1.15), (3.6, .6, .3), GOLD, .1, seg=1)
    # the face
    for s in (-1, 1):
        with at((-5.95, s * 1.45, 3.35), (0, 0, -90)):
            cyl((0, 0, 0), .95, .5, GOLD, (90, 0, 0), .12, 12)
            disc((0, -.25, 0), .74, "g_warm", "-y", .1, 12)
            disc((.06 * -s, -.36, -.04), .3, "fblack:coat", "-y", .04, 8)
        ico((-5.7, s * 2.0, 2.45), (.3, .45, .32), "fpink:coat", 1)
    ico((-6.3, 0, 2.95), .72, red, 2)
    smile = [(-6.3 + .12 * (y / 1.7) ** 2, y, 1.75 + .5 * (y / 1.7) ** 2) for y in (-1.7, -1.2, -.6, 0, .6, 1.2, 1.7)]
    sweep(smile, [.12, .19, .22, .23, .22, .19, .12], "fred:coat", 6)
    for s in (-1, 1):
        ico((-6.18, s * 1.72, 2.28), .17, "fred:coat", 1)
    box((-6.15, 0, 1.15), (.55, 4.6, .45), GOLD, .18, seg=1)
    box((6.15, 0, 1.3), (.55, 4.6, .45), GOLD, .18, seg=1)
    for s in (-1, 1):
        ico((6.05, s * 1.7, 2.7), .34, "fred:coat", 1)
    # the top hat
    with at((.9, 0, 6.82), (0, 6, 0)):
        lathe([(0, 0), (1.55, 0), (1.55, .22), (1.0, .25), (.95, .7), (1.08, 1.95), (0, 2.0)], ["fblack:coat"] * 6, n=14, angle=30)
        lathe([(1.01, .42), (1.04, .85)], red, n=14)


def ball_(p, r, a="fred:coat", b="fcream:coat", n=8):
    """A juggling ball in slices."""
    p = Vector(p)
    rings = [[p + Vector((cos(2 * pi * i / n) * r * sin(t), sin(2 * pi * i / n) * r * sin(t), -r * cos(t))) for i in range(n + 1)] for t in (0.001, .6, 1.2, 1.94, 2.54, pi - .001)]
    grid(rings, lambda i, j: a if j % 2 else b, 60)


def ballooncrate():
    for i in range(3):
        box((0, 0, .65 + i * 1.25), (3.5, 3.5, 1.2), WOODL if i % 2 else "fwood:planks", .08, seg=1)
    for x in (-1.8, 1.8):
        for y in (-1.8, 1.8):
            box((x, y, 1.95), (.5, .5, 3.9), WOODD, .08, seg=1)
    for z in (.25, 3.7):
        for s in (-1, 1):
            box((0, s * 1.8, z), (3.6, .35, .5), WOOD, 0)
            box((s * 1.8, 0, z), (.35, 3.6, .5), WOOD, 0)
    for way, name in ((-1, "-y"), (1, "+y")):
        star((0, way * 1.85, 2.0), .85, GOLD, name, .14)
    for i, (x, y, z, m) in enumerate(((-1.35, -.4, 8.0, "fblue:shiny"), (.15, -1.0, 9.0, "fwhite:shiny"), (1.4, -.2, 8.2, "fyellow:shiny"), (-.6, .7, 10.3, "fred:shiny"), (.9, .5, 10.55, "fblue:shiny"), (.2, -.2, 7.2, "fred:shiny"))):
        ico((x, y, z), (1.05, 1.05, 1.3), m, 2, angle=80)
        lathe([(.26, z - 1.55), (.06, z - 1.25)], m, (x, y, 0), n=6)
        rope((x * .2, y * .2, 3.8), (x, y, z - 1.4), .055, "fwhite:coat")
    box((0, 0, 3.95), (.5, .5, .3), IRON, 0)


def lightpost():
    box((0, 0, .45), (2.2, 2.2, .9), GOLD, .18, seg=1)
    box((0, 0, 1.2), (1.3, 1.3, .7), PRED, .14, seg=1)
    box((0, 0, 6.2), (.7, .7, 9.6), WOOD, .14, seg=1)
    for z in (1.75, 10.4):
        box((0, 0, z), (1.0, 1.0, .4), GOLD, .08, seg=1)
    ico((0, 0, 11.45), .55, GOLD, 2)
    beam((-1.45, 0, 10.4), (1.45, 0, 10.4), .28, WOODD)
    for s in (-1, 1):
        ico((s * 1.45, 0, 10.4), .22, GOLD, 1)
    spot = lambda t: (-1.4 + 2.8 * t, -.55, 10.2 - 8.4 * t * (1 - t))
    for i in range(6):
        rope(spot(i / 6), spot((i + 1) / 6), .06)
    for i in range(4):
        x, y, z = spot((i + .5) / 4)
        rope((x, y, z), (x, y, z - .25), .09)
        ico((x, y, z - .55), (.27, .27, .36), "g_warm", 1)
    for s in (-1, 1):
        rope((s * 1.4, -.55, 10.2), (s * 1.4, 0, 10.4), .08)


def stripedfence():
    for s in (-1, 1):
        box((s * 5.55, 0, 2.0), (.75, .9, 4.0), WOOD, .14, seg=1)
        box((s * 5.55, 0, .35), (1.0, 1.15, .7), GOLD, .1, seg=1)
        box((s * 5.55, 0, 4.1), (1.0, 1.1, .35), GOLD, .08, seg=1)
        ico((s * 5.55, 0, 4.65), .5, GOLD, 2)
    top = lambda x: 3.25 + .75 * (x / 5.2) ** 2
    n = 10
    for i in range(n):
        a, b = -5.2 + 10.4 * i / n, -5.2 + 10.4 * (i + 1) / n
        plate([(a + .03, .45), (b - .03, .45), (b - .03, top(b)), (a + .03, top(a))], .45, PRED if i % 2 == 0 else PCREAM, (0, .22, 0), (90, 0, 0), .06, 1)
        for way in (-1, 1):
            beam((a, way * .27, top(a) + .05), (b, way * .27, top(b) + .05), .3, GOLD)
    for y in (-.32, .32):
        box((0, y, .75), (10.6, .18, .34), GOLD, 0)


def strengthtower():
    box((0, 0, .5), (5.4, 5.4, 1.0), PREDD, .2, seg=1)
    box((0, .1, 2.0), (4.8, 4.6, 2.0), PRED, .2, seg=1)
    box((0, .1, 3.1), (5.1, 4.9, .3), GOLD, .08, seg=1)
    for way, y, name in ((-1, -2.2, "-y"), (1, 2.4, "+y")):
        star((0, y, 1.95), .9, GOLD, name, .15)
    for s in (-1, 1):
        star((s * 2.4, .1, 1.95), .9, GOLD, "+x" if s > 0 else "-x", .15)
    box((0, 1.0, 8.3), (2.6, 1.6, 10.2), "fcream:paintwood", .12, seg=1)
    for s in (-1, 1):
        box((s * 1.45, 1.0, 8.3), (.5, 2.0, 10.4), PRED, .12, seg=1)
        for i in range(8):
            bulb((s * 1.5, -.15, 4.1 + i * 1.22), .3)
    for i, m in enumerate((PBLUE, "fgreen:paintwood", "fyellow:paintwood", "fyellow:paintwood", PRED)):
        box((0, .17, 4.2 + i * 1.75), (2.2, .14, 1.45), m, 0)
    for i, m in enumerate((PRED, PBLUE, PRED)):
        star((0, 1.82, 5.2 + i * 3.2), .95, GOLD if i != 1 else GOLDL, "+y", .15)
    rope((0, -.05, 3.2), (0, -.05, 13.4), .1, IRON)
    box((0, -.1, 7.4), (.9, .5, .55), IRON, .1, seg=1)
    box((0, 1.0, 13.55), (3.6, 2.2, .4), GOLD, .1, seg=1)
    lathe([(1.55, 13.75), (1.45, 14.0), (1.15, 14.25), (.95, 15.1), (.6, 15.5), (0, 15.65)], GOLDL, (0, 1.0, 0), n=14, angle=30)
    ico((0, 1.0, 15.75), .28, GOLD, 1)
    # the button and the mallet
    cyl((0, -1.35, 3.45), .7, .45, "fred:coat", b=.14, n=12)
    beam((2.25, -2.5, 1.2), (1.6, -1.9, 4.9), .3, WOOD)
    cyl((2.3, -2.55, 1.35), .62, 1.5, WOODD, (0, 90, 0), .14, 10)


def circuslantern():
    with at((-.15, 0, 0), scale=(1.3, 1.45, 1)):
        lanternparts()


def lanternparts():
    box((0, 0, .4), (1.7, 1.7, .8), WOODD, .14, seg=1)
    box((-.45, 0, 5.4), (.6, .6, 10.0), WOOD, .12, seg=1)
    box((-.45, 0, 10.55), (.85, .85, .3), GOLD, .06, seg=1)
    ico((-.45, 0, 10.95), .32, GOLD, 1)
    beam((-.9, 0, 9.8), (1.55, 0, 9.8), .36, WOOD)
    beam((-.4, 0, 8.3), (.85, 0, 9.7), .26, WOODD)
    x = 1.05
    rope((x, 0, 9.65), (x, 0, 8.95), .08, IRON)
    lathe([(0, 9.15), (.28, 8.95), (.95, 8.45), (.6, 8.4)], IRON, (x, 0, 0), n=8, angle=30)
    lathe([(.5, 6.75), (.7, 8.45)], "g_warm", (x, 0, 0), n=8, angle=30)
    lathe([(0, 6.2), (.16, 6.3), (.65, 6.7), (.6, 6.8), (0, 6.75)], IRON, (x, 0, 0), n=8, angle=30)
    for i in range(4):
        a = rad(45 + 90 * i)
        rope((x + cos(a) * .53, sin(a) * .53, 6.75), (x + cos(a) * .73, sin(a) * .73, 8.45), .08, IRON)
    ico((x, 0, 6.15), .16, GOLD, 1)


def club(x, y, lean=0):
    with at((x, y, 0), (0, lean, 0)):
        lathe([(0, 0), (.34, .05), (.36, .5), (.2, .8), (.24, 1.7), (.55, 2.6), (.62, 3.3), (.45, 4.0), (.22, 4.55), (.28, 4.75), (0, 4.95)],
              ["fred:coat", "fred:coat", "fcream:coat", "fcream:coat", "fred:coat", "fcream:coat", "fred:coat", "fcream:coat", "fred:coat", "fred:coat"], n=10, angle=40)


def jugglingpile():
    club(.3, 1.5)
    club(1.4, .7, 3)
    club(2.4, 1.5, 6)
    ball_((-1.6, .5, 1.05), 1.05, "fred:coat", "fcream:coat", 10)
    ball_((.2, -1.6, .9), .9, "fblue:coat", "fcream:coat", 10)
    ball_((-1.3, -1.7, .62), .62, "fyellow:coat", "fred:coat", 8)
    ball_((-.7, .2, 2.4), .72, "fblue:coat", "fyellow:coat", 8)


def stardrum():
    lathe([(0, 0), (3.75, 0), (3.85, .25), (3.75, .7), (3.45, .75)], [WOODD, GOLD, GOLD, GOLD], n=16, angle=30)
    n = 12
    for i in range(n):
        a, b, c = 2 * pi * i / n, 2 * pi * (i + 1) / n, 2 * pi * (i + .5) / n
        p = lambda t, z, r: (cos(t) * r, sin(t) * r, z)
        face([p(a, .7, 3.5), p(b, .7, 3.5), p(c, 3.9, 2.95)], PRED)
        face([p(a, .7, 3.5), p(c, 3.9, 2.95), p(a, 3.9, 2.95)], PBLUE)
        face([p(b, .7, 3.5), p(b, 3.9, 2.95), p(c, 3.9, 2.95)], PBLUE)
        rope(p(a, .7, 3.55), p(c, 3.9, 3.0), .11, GOLD)
        rope(p(b, .7, 3.55), p(c, 3.9, 3.0), .11, GOLD)
        with at((0, 0, 3.0), (0, 0, math.degrees(a) + 90)):
            star((0, -3.12, 0), .52, GOLDL, "-y", .14)
        bulb(p(c, 4.15, 3.35), .2, GOLD)
    lathe([(2.95, 3.85), (3.35, 4.0), (3.4, 4.45), (3.15, 4.65), (2.85, 4.65), (2.8, 4.55)], GOLD, n=16, angle=30)
    lathe([(2.85, 4.55), (1.2, 4.65), (0, 4.7)], ["fwoodL:planks", "fwood:planks"], n=16, angle=30)
    star((0, 0, 4.66), 1.4, PRED, "+z", .08)


YARD = {"CircusRing": circusring, "StandSection": stands, "TrapezeTower": trapeze, "StarCannon": starcannon, "SpottedCar": spottedcar,
        "BalloonCrate": ballooncrate, "LightPost": lightpost, "StripedFence": stripedfence, "StrengthTower": strengthtower,
        "CircusLantern": circuslantern, "JugglingPile": jugglingpile, "StarDrum": stardrum}
