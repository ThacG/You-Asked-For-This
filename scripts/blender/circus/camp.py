"""The camp: two hollow caravans, a closed one and the gate."""
from fairkit import *  # noqa: F403

SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]


def beam(a, b, w, m=WOOD):
    sweep([a, b], w * .5, m, section=SQ, angle=30)


def wallplane(x0, x1, z0, z1, y, way, m, holes=()):
    """One face of a wall in an XZ plane with rectangular holes, seen from way (-1 front, 1 back)."""
    xs = sorted({x0, x1, *[v for h in holes for v in h[:2]]})
    zs = sorted({z0, z1, *[v for h in holes for v in h[2:]]})
    for a, b in zip(xs, xs[1:]):
        for c, d in zip(zs, zs[1:]):
            if any(h[0] < (a + b) / 2 < h[1] and h[2] < (c + d) / 2 < h[3] for h in holes):
                continue
            q = [(a, y, c), (b, y, c), (b, y, d), (a, y, d)]
            face(q if way < 0 else q[::-1], m)


def window(x, z, w, h, way, y, frame=GOLD, shut=None):
    """A lit window on a wall face at y that shows towards way, with curtains and a sill."""
    name = "-y" if way < 0 else "+y"
    with at((x, y, 0), TURN[name]):
        flat([(-w / 2, z), (w / 2, z), (w / 2, z + h * .72), (w * .3, z + h * .94), (0, z + h), (-w * .3, z + h * .94), (-w / 2, z + h * .72)], (0, 0, 0), LAMP, "-y", .06)
        for s in (-1, 1):
            flat([(s * w * .5, z + h * .78), (s * w * .1, z + h * .84), (s * w * .28, z + h * .42), (s * w * .4, z), (s * w * .5, z)], (0, -.07, 0), RED, "-y", .06)
            box((s * (w / 2 + .18), -.2, z + h * .38), (.36, .4, h * .76), frame, .06, seg=1)
            if shut:
                box((s * (w / 2 + .95), -.16, z + h * .4), (1.05, .25, h * .74), shut, .05, seg=1)
                star((s * (w / 2 + .95), -.29, z + h * .4), .36, GOLD, "-y", .08)
        arc = [(-w / 2 - .18, z + h * .76), (-w * .3, z + h * .99), (0, z + h + .14), (w * .3, z + h * .99), (w / 2 + .18, z + h * .76)]
        for (a, c), (b, d) in zip(arc, arc[1:]):
            beam((a, -.2, c), (b, -.2, d), .42, frame)
        box((0, -.3, z - .2), (w + 1.1, .7, .4), frame, .1, seg=1)
        box((0, -.13, z + h * .5), (.16, .1, h * .95), frame, 0)
        box((0, -.14, z + h * .5), (w, .1, .16), frame, 0)


def curl(x, z, k, y, way, m=GOLD, s=1):
    """A painted scroll on the side of a wagon."""
    pts = [(x + s * k * r * cos(rad(a)), y + way * .1, z + k * r * sin(rad(a))) for a, r in ((150, .3), (80, .42), (10, .55), (-60, .7), (-130, .95), (-165, 1.5), (-178, 2.1))]
    sweep(pts, .11 * k ** .5, m, 4)


def arch_z(y, half, eave, top):
    return eave + (top - eave) * max(0, 1 - (y / half) ** 2) ** .62


def roof(x, half, eave, top, m, md):
    """A rounded wagon roof along x, with a rim board at both ends."""
    ys = [-half, -half * .93, -half * .74, -half * .4, 0, half * .4, half * .74, half * .93, half]
    pts = [(y, arch_z(y, half, eave, top) + .35) for y in ys]
    n = 10
    for i, ((y0, z0), (y1, z1)) in enumerate(zip(pts, pts[1:])):
        for k in range(n):
            a, b = -x + 2 * x * k / n, -x + 2 * x * (k + 1) / n
            face([(a, y0, z0), (b, y0, z0), (b, y1, z1), (a, y1, z1)], md if k % 3 == 1 else m)
    for s in (-1, 1):
        for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
            beam((s * x, y0, z0), (s * x, y1, z1), .75, GOLD)
            beam((s * (x - .15), y0, z0 - .55), (s * (x - .15), y1, z1 - .55), .55, md)
        # the gable under the arch
        inner = [(y, z - .5) for y, z in pts]
        face([(s * (x - .5), y, z) for y, z in (inner[::-1] if s > 0 else inner)], m.split(":")[0] + ":paintwood")
    for u_ in (-1, 1):
        beam((-x, u_ * half, eave + .3), (x, u_ * half, eave + .3), .6, GOLD)


def chimney(x, y, z0, z1):
    cyl((x, y, (z0 + z1) / 2), .55, z1 - z0, IRON, b=.05, n=8)
    cyl((x, y, z1 - .15), .8, .5, IRON, b=.1, n=8)
    cyl((x, y, z0 + 1.0), .72, .35, IRON, b=.06, n=8)


def lantern(x, y, z, way):
    beam((x, y, z + 1.3), (x, y + way * .7, z + 1.3), .16, IRON)
    y += way * .65
    lathe([(0, .95), (.62, .55), (.42, .5)], IRON, (x, y, z), n=6)
    lathe([(.3, -.6), (.46, .5)], LAMP, (x, y, z), n=6)
    lathe([(0, -.85), (.4, -.6), (0, -.55)], IRON, (x, y, z), n=6)
    for i in range(6):
        a = 2 * pi * i / 6
        rope((x + cos(a) * .33, y + sin(a) * .33, z - .58), (x + cos(a) * .5, y + sin(a) * .5, z + .5), .06, IRON)


def caravan(col, shade):
    """A room of 22 x 12 inside, one door of 6 x 8.5 in the middle of the front."""
    paint, dark, inside = col + ":paintwood", shade + ":paintwood", "fwoodL:planks"
    door = (-3.0, 3.0, 0, 8.5)
    wins = [(s * 8.0 - 1.6, s * 8.0 + 1.6, 4.9, 8.9) for s in (-1, 1)]
    top = 12.0
    for way, yo, yi, holes in ((-1, -7.2, -6.55, [door, *wins]), (1, 7.2, 6.55, wins)):
        wallplane(-12.0, 12.0, 0, top, yo, way, paint, holes)
        wallplane(-11.0, 11.0, 0, top, yi, -way, inside, holes)
        for h in holes:                                   # the thickness of the wall around every opening
            x0, x1, z0, z1 = h
            sides = [((x0, z0), (x0, z1)), ((x0, z1), (x1, z1)), ((x1, z1), (x1, z0))] + ([((x1, z0), (x0, z0))] if z0 else [])
            for (a, c), (b, d) in sides:
                q = [(a, yo, c), (a, yi, c), (b, yi, d), (b, yo, d)]
                face(q if way < 0 else q[::-1], dark)
        # trim: sills, rails and posts outside
        for x in (-11.75, -5.2, 5.2, 11.75):
            box((x, yo + way * .15, top / 2), (.65, .5, top), GOLD if abs(x) > 6 else dark, .12, seg=1)
        for z, w in ((.45, .9), (3.9, .45), (11.55, .75)):
            for x0, x1 in (((-12, -3.2), (3.2, 12)) if z < 8.5 and way < 0 else ((-12, 12),)):
                box(((x0 + x1) / 2, yo + way * .1, z), (x1 - x0, .42, w), dark if z < 1 else GOLD, .08, seg=1)
        for s in (-1, 1):
            curl(s * 8.0 + .25, 10.45, .9, yo, way, GOLD, 1)
            curl(s * 8.0 - .25, 10.45, .9, yo, way, GOLD, -1)
            star((s * 8.0, yo, 10.5), .65, GOLDL, "-y" if way < 0 else "+y", .25)
            half_wheel(s * 8.0, yo + way * .45, 3.6, way, dark)
            window(s * 8.0, 4.9, 3.2, 4.0, way, yo, GOLD, col + ":paintwood")
        for s in (-1, 1):                                  # inside: the same window glows, and boards
            window(s * 8.0, 4.9, 3.2, 4.0, -way, yi, WOOD)
            for x in (-10.8, -5.6):
                box((s * abs(x), yi - way * .12, top / 2), (.36, .24, top), WOOD, 0)
    star((0, 7.2, 6.6), 2.0, GOLD, "+y", .25)
    for s in (-1, 1):
        curl(s * 2.3, 6.4, 1.3, 7.2, 1, GOLD, s)
    for s in (-1, 1):
        # the short ends
        q = [(s * 12, -7.2, 0), (s * 12, 7.2, 0), (s * 12, 7.2, top), (s * 12, -7.2, top)]
        face(q if s > 0 else q[::-1], paint)
        q = [(s * 11, -6.55, 0), (s * 11, 6.55, 0), (s * 11, 6.55, top), (s * 11, -6.55, top)]
        face(q if s < 0 else q[::-1], inside)
        for y in (-6.95, 6.95):
            box((s * 12.05, y, top / 2), (.5, .65, top), GOLD, .12, seg=1)
        for z, w in ((.45, .9), (3.9, .45), (11.55, .75)):
            box((s * 12.05, 0, z), (.4, 14, w), dark if z < 1 else GOLD, .08, seg=1)
        name = "+x" if s > 0 else "-x"
        with at((s * 12.0, 0, 0), TURN[name]):
            window(0, 4.9, 3.4, 4.2, -1, 0, GOLD, col + ":paintwood")
        star((s * 12.02, 0, 2.2), 1.15, GOLD, name, .22)
    # ceiling, rug, and what somebody left behind
    face([(-11, -6.55, top), (-11, 6.55, top), (11, 6.55, top), (11, -6.55, top)], inside)
    for x in (-7, 0, 7):
        box((x, 0, top - .25), (.6, 12, .5), WOOD, .08, seg=1)
    lathe([(0, 0), (.6, -.3), (.45, -.9), (0, -1.0)], LAMP, (0, 0, top - .4), n=8)
    box((0, 0, .06), (7, 5, .1), "fred:cloth", 0)
    box((0, 0, .09), (5.6, 3.6, .1), "fcream:cloth", 0)
    roof(12.9, 7.9, top + .1, 15.6, col + ":coat", shade + ":coat")
    chimney(-7.2, 1.5, 14.0, 17.0)
    # the door stands open against the wall, a little hood over it
    with at((3.25, -7.45, 0)):
        box((1.45, 0, 4.2), (2.9, .3, 8.3), WOODL, .1, seg=1)
        for z in (1.4, 6.9):
            box((1.45, -.22, z), (2.8, .16, .4), IRON, 0)
        disc((1.45, -.17, 5.5), .8, LAMP, "-y", .1, 8)
        ico((2.4, -.3, 4.0), .24, GOLD, 1)
    for s in (-1, 1):
        box((s * 3.3, -7.25, 4.35), (.55, .6, 8.7), GOLD, .12, seg=1)
    for i in range(7):
        a, b = -3.9 + i * 1.114, -3.9 + (i + 1) * 1.114
        m = RED if i % 2 == 0 else CREAM
        face([(a, -8.0, 9.2), (b, -8.0, 9.2), (b, -7.0, 10.3), (a, -7.0, 10.3)], m)
        face([(a, -7.0, 10.2), (b, -7.0, 10.2), (b, -8.0, 9.1), (a, -8.0, 9.1)], m)
        scallop((a, -8.0, 9.2), (b, -8.0, 9.2), .65, m)
    lantern(-4.3, -7.25, 6.4, -1)
    box((0, -7.4, .1), (6, 1.2, .2), WOODD, 0)


def caravanred():
    caravan("fred", "fredD")


def caravangreen():
    caravan("fgreen", "fgreenD")


def caravanblue():
    paint, dark = "fblue:paintwood", "fblueD:paintwood"
    low, top = 2.7, 11.2
    box((0, 0, low - .45), (19, 9.6, .9), WOODD, .2)
    box((0, 0, (low + top) / 2), (18, 9.0, top - low), paint, .25, seg=1)
    for way in (-1, 1):
        y = way * 4.5
        for x in (-8.75, -3.0, 3.0, 8.75):
            box((x, y + way * .1, (low + top) / 2), (.55, .4, top - low), GOLD, .1, seg=1)
        for z, w in ((low + .3, .6), (5.3, .35), (top - .3, .6)):
            box((0, y + way * .12, z), (18, .35, w), GOLD, .07, seg=1)
        for s in (-1, 1):
            window(s * 5.9, 6.2, 2.7, 3.5, way, y, GOLD, None)
            curl(s * 5.9, 4.45, .55, y, way, GOLD, 1)
            curl(s * 5.9, 4.45, .55, y, way, GOLD, -1)
            wheel_(s * 6.0, way * 5.0, 2.45, 2.45, .7, way, PRED)
        if way > 0:
            window(0, 6.2, 2.7, 3.5, way, y, GOLD, None)
    # the door with its stairs
    box((0, -4.62, 6.0), (3.9, .3, 6.6), WOODL, .12, seg=1)
    for s in (-1, 1):
        box((s * 2.15, -4.7, 6.0), (.45, .45, 6.6), GOLD, .1, seg=1)
    beam((-2.3, -4.75, 9.4), (0, -4.75, 10.3), .5, GOLD)
    beam((0, -4.75, 10.3), (2.3, -4.75, 9.4), .5, GOLD)
    disc((0, -4.8, 7.6), .85, LAMP, "-y", .1, 8)
    ico((1.4, -4.95, 5.6), .24, GOLD, 1)
    for i in range(4):
        z = low - .2 - i * .68
        box((0, -5.0 - i * .16, z), (4.0, .8, .28), WOODL, .06, seg=1)
    for s in (-1, 1):
        beam((s * 2.1, -4.7, low), (s * 2.1, -5.55, .2), .35, WOODD)
        rope((s * 2.2, -5.55, .2), (s * 2.2, -5.55, 3.0), .14, IRON)
        rope((s * 2.2, -5.55, 3.0), (s * 2.2, -4.7, 5.6), .14, IRON)
    lantern(-3.9, -4.6, 7.4, -1)
    for s in (-1, 1):
        name = "+x" if s > 0 else "-x"
        with at((s * 9.0, 0, 0), TURN[name]):
            window(0, 6.0, 3.0, 3.8, -1, 0, GOLD, None)
        for y in (-4.4, 4.4):
            box((s * 9.05, y, (low + top) / 2), (.45, .55, top - low), GOLD, .1, seg=1)
        star((s * 9.02, 0, 4.4), .9, GOLD, name, .2)
    roof(9.9, 5.4, top, 14.0, "fblue:coat", "fblueD:coat")
    chimney(-5.5, 1.2, 13.0, 15.0)


def gate():
    for s in (-1, 1):
        x = s * 11.0
        box((x, 0, 1.9), (5.6, 4.8, 3.8), PRED, .3, seg=1)
        for z, h in ((.3, .6), (3.75, .5)):
            box((x, 0, z), (5.95, 4.95, h), GOLD, .12, seg=1)
        for way, y in (("-y", -2.4), ("+y", 2.4)):
            star((x, y, 2.0), 1.25, GOLDL, way, .2)
        # a pillar with stripes that wind around it
        n, rows, turn = 12, 10, .5
        pts = [[(x + cos(2 * pi * (i / n + turn * k / rows)) * 2.05, sin(2 * pi * (i / n + turn * k / rows)) * 2.05, 4.0 + 10.4 * k / rows) for i in range(n + 1)] for k in range(rows + 1)]
        grid(pts, lambda i, j: PRED if (j // 2) % 2 else PCREAM, 50)
        lathe([(2.05, 14.2), (2.5, 14.5), (2.5, 15.3), (2.2, 15.6), (1.2, 15.8), (0, 15.8)], GOLD, (x, 0, 0), n=12, angle=30)
        lathe([(.7, 15.8), (.55, 16.5), (0, 16.6)], GOLD, (x, 0, 0), n=8)
        ico((x + s * .3, 0, 17.6), 1.35, GOLDL, 2)
        # the iron gate, swung open along the way
        gx = s * 8.42
        for k in range(5):
            y = -2.45 + k * 1.2
            h = 8.0 + 1.3 * sin(pi * k / 4)
            box((gx, y, h / 2 + .2), (.22, .22, h - .2), IRON, 0)
            lathe([(0, .7), (.28, .1), (0, -.1)], GOLD, (gx, y, h + .1), n=4)
        for z in (1.0, 6.6):
            box((gx, -.05, z), (.3, 5.1, .35), IRON, 0)
        for y in (-1.3, 1.3):
            rope((gx, y - 1, 1.2), (gx, y + 1, 6.4), .12, IRON)
            rope((gx, y + 1, 1.2), (gx, y - 1, 6.4), .12, IRON)
        for z in (1.0, 6.6):
            box((s * 8.75, .9, z), (.75, .35, .3), IRON, 0)
        star((s * 8.3, 0, 4.4), 1.5, GOLD, "-x" if s > 0 else "+x", .2)
    # the arch of lamps
    n = 12
    inner = lambda i: (cos(pi - pi * i / n) * 10.0, 14.3 + 2.4 * sin(pi * i / n))
    outer = lambda i: (cos(pi - pi * i / n) * 12.4, 15.2 + 3.3 * sin(pi * i / n))
    for i in range(n):
        a, b, c, d = inner(i), inner(i + 1), outer(i + 1), outer(i)
        for y, way in ((-1.2, -1), (1.2, 1)):
            q = [(a[0], y, a[1]), (b[0], y, b[1]), (c[0], y, c[1]), (d[0], y, d[1])]
            face(q if way < 0 else q[::-1], PRED)
        face([(a[0], 1.2, a[1]), (b[0], 1.2, b[1]), (b[0], -1.2, b[1]), (a[0], -1.2, a[1])], PREDD)
        face([(d[0], -1.2, d[1]), (c[0], -1.2, c[1]), (c[0], 1.2, c[1]), (d[0], 1.2, d[1])], PREDD)
        for y in (-1.3, 1.3):
            beam((a[0], y, a[1] + .1), (b[0], y, b[1] + .1), .48, GOLD)
            beam((d[0], y, d[1]), (c[0], y, c[1]), .55, GOLD)
    for i in range(7):
        a, c = inner((i + .5) / 7 * n), outer((i + .5) / 7 * n)
        for y in (-1.5, 1.5):
            bulb(((a[0] + c[0]) / 2, y, (a[1] + c[1]) / 2), .58)
    lobes = [(-4.6, 17.5), (-3.9, 18.7), (-2.6, 18.9), (-2.0, 18.4), (-1.6, 19.4), (-.8, 19.9), (0, 20.0), (.8, 19.9), (1.6, 19.4), (2.0, 18.4), (2.6, 18.9), (3.9, 18.7), (4.6, 17.5)]
    for way, y in (("-y", -.9), ("+y", .9)):
        flat(lobes + [(0, 17.0)], (0, y, 0), PRED, way, .25, GOLD)
        for (x0, z0), (x1, z1) in zip(lobes[::2], lobes[2::2]):
            beam((x0, y * 1.3, z0), (x1, y * 1.3, z1), .4, GOLD)
    for way, y in (("-y", -1.45), ("+y", 1.45)):
        disc((0, y * .85, 18.0), 1.85, GOLD, way, .4, 14)
        star((0, y * 1.2, 18.0), 1.6, PRED, way, .2)


CAMP = {"CaravanRed": caravanred, "CaravanGreen": caravangreen, "CaravanBlue": caravanblue, "CircusGate": gate}
