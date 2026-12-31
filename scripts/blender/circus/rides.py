"""The rides: ferris wheel with its rim and gondola, carousel with its turning floor and horses, hall of mirrors."""
from fairkit import *  # noqa: F403

SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
HUB = 28.0


def beam(a, b, w, m=WOOD):
    """A square timber between two points."""
    sweep([a, b], w * .5, m, section=SQ, angle=30)


def ferris():
    for u_ in (-1, 1):
        y = u_ * 6.0
        for s in (-1, 1):
            beam((s * 10.2, y, .9), (s * .9, y, HUB), 1.7)
            box((s * 10.2, y, .8), (3.6, 3.0, 1.6), WOODD, .2)
            box((s * 10.2, y, 1.75), (2.6, 2.4, .35), GOLD, .08)
            for t in (.12, .5, .86):
                p = Vector((s * 10.2, y, .9)).lerp(Vector((s * .9, y, HUB)), t)
                box((p.x, p.y, p.z), (2.1, 1.7, .6), IRON, .05, (0, -s * 18.8, 0))
            for j in range(7):
                p = Vector((s * 10.2, y, .9)).lerp(Vector((s * .9, y, HUB)), (j + .8) / 8)
                bulb((p.x + s * .7, y + u_ * 1.0, p.z + .3), .6)
        for t, w in ((.3, .9), (.64, .8)):
            x = 10.2 - 9.3 * t
            beam((-x, y, .9 + (HUB - .9) * t), (x, y, .9 + (HUB - .9) * t), w)
        for t0, t1 in ((0, .3), (.3, .64)):
            x0, x1 = 10.2 - 9.3 * t0, 10.2 - 9.3 * t1
            z0, z1 = .9 + 27.1 * t0, .9 + 27.1 * t1
            beam((-x0, y, z0 + .5), (x1, y, z1), .5, WOODL)
            beam((x0, y, z0 + .5), (-x1, y, z1), .5, WOODL)
        box((0, y, HUB), (4.6, 1.7, 4.6), WOOD, .5)
        disc((0, y + u_ * 1.05, HUB), 1.9, GOLD, "-y" if u_ < 0 else "+y", .3, 12)
        star((0, y + u_ * 1.4, HUB), 1.2, PRED, "-y" if u_ < 0 else "+y", .15)
    cyl((0, 0, HUB), .8, 13.8, IRON, (90, 0, 0), .15, 10)
    for s in (-1, 1):
        cyl((0, s * 7.2, HUB), 1.2, .8, GOLD, (90, 0, 0), .2, 10)
    # the step in front, with its posts and lamps
    box((0, -6.3, .35), (14, 3.0, .7), WOODL, .1)
    box((0, -5.7, .95), (11, 1.8, .5), WOOD, .1)
    for s in (-1, 1):
        cyl((s * 6.3, -7.4, 2.0), .3, 2.8, PRED, b=.06, n=8)
        ico((s * 6.3, -7.4, 3.7), .5, GOLD, 1)
        rope((s * 6.3, -7.4, 3.2), (s * 3.0, -7.4, 2.4), .16, GOLD)
def rim():
    """Turns around the Y axis. The origin is the middle of the wheel."""
    for u_ in (-1, 1):
        y = u_ * 3.9
        for r, w, m in ((21.0, 1.1, WOOD), (16.2, .55, WOOD)):
            sweep([(sin(2 * pi * i / 32) * r, y, cos(2 * pi * i / 32) * r) for i in range(32)], w * .5, m, section=SQ, closed=True, angle=30)
        for k in range(8):
            a = 2 * pi * k / 8
            beam((0, y, 0), (sin(a) * 21, y, cos(a) * 21), .85, WOOD)
            box((sin(a) * 21, y, cos(a) * 21), (1.9, 1.3, 1.9), GOLD, 0, (0, k * 45, 0))
        sweep([(sin(2 * pi * i / 32) * 21.55, y, cos(2 * pi * i / 32) * 21.55) for i in range(32)], .22, GOLD, section=SQ, closed=True, angle=30)
        way = "-y" if u_ < 0 else "+y"
        cyl((0, y + u_ * .35, 0), 4.3, .5, GOLD, (90, 0, 0), .15, 20)
        disc((0, y + u_ * .6, 0), 3.5, PRED, way, .12, 20)
        star((0, y + u_ * .75, 0), 3.0, GOLDL, way, .2)
        for i in range(12):
            a = 2 * pi * i / 12
            bulb((sin(a) * 3.9, y + u_ * .85, cos(a) * 3.9), .4)
        for i in range(40):
            a = 2 * pi * (i + .5) / 40
            bulb((sin(a) * 21, y + u_ * .62, cos(a) * 21), .58)
        for k in range(8):
            for r in (7.5, 11, 14):
                a = 2 * pi * k / 8
                bulb((sin(a) * r, y + u_ * .62, cos(a) * r), .54)
    for k in range(8):
        a = 2 * pi * k / 8
        cyl((sin(a) * 19, 0, cos(a) * 19), .36, 7.9, IRON, (90, 0, 0), .06, 6)
        h = a + pi / 8
        rope((sin(h) * 21, -3.9, cos(h) * 21), (sin(h) * 21, 3.9, cos(h) * 21), .32, GOLD)


def gondola():
    """Hangs from its origin."""
    cyl((0, 0, 0), .55, 1.3, GOLD, (90, 0, 0), .12, 8)
    for s in (-1, 1):
        rope((0, 0, 0), (s * 1.6, 0, -1.25), .14, IRON)
    ring_ = lambda r, z: [(cos(2 * pi * i / 12) * r, sin(2 * pi * i / 12) * r, z) for i in range(13)]
    grid([ring_(3.0, -2.1), ring_(2.0, -1.2), ring_(.2, -.7)], lambda i, j: RED if j % 2 else CREAM, 30)
    for i in range(12):
        a, b = 2 * pi * i / 12, 2 * pi * (i + 1) / 12
        scallop((cos(a) * 3.0, sin(a) * 3.0, -2.05), (cos(b) * 3.0, sin(b) * 3.0, -2.05), .55, CREAM if i % 2 else RED, depth=.6)
    lathe([(0, -2.0), (2.9, -2.1)], REDD, n=12)
    for i in range(6):
        a = 2 * pi * (i + .5) / 6
        beam((cos(a) * 2.6, sin(a) * 2.6, -4.6), (cos(a) * 2.6, sin(a) * 2.6, -2.1), .32, GOLD)
    lathe([(0, -7.0), (2.0, -7.0), (2.85, -6.2), (2.95, -4.6), (3.1, -4.5), (3.1, -4.2), (2.55, -4.2), (2.4, -6.0), (0, -6.0)],
          [PREDD, PREDD, PRED, GOLD, GOLD, GOLD, PREDD, WOODL], n=12, angle=30)
    for way, y in (("-y", -2.85), ("+y", 2.85)):
        star((0, y, -5.35), .7, GOLDL, way, .2)
    for s in (-1, 1):
        star((s * 2.85, 0, -5.35), .7, GOLDL, "+x" if s > 0 else "-x", .2)
    for i in range(6):
        a = 2 * pi * i / 6
        bulb((cos(a) * 3.0, sin(a) * 3.0, -4.35), .24)


def carousel():
    # the column: plinth, eight sides of mirrors in gold frames
    lathe([(3.9, 0), (3.9, 1.1), (3.4, 1.5), (3.1, 1.5), (3.1, 17.4), (3.5, 17.8), (3.8, 18.6), (0, 18.6)], [PBLUE, GOLD, GOLD, "fmirror:shiny", GOLD, GOLD, GOLD], n=8, angle=20, start=22.5)
    for i in range(8):
        a = i * 45
        with at((0, 0, 0), (0, 0, a)):
            for z0, z1 in ((2.4, 9.2), (10.2, 16.4)):
                flat([(-.7, z0 + 1), (.7, z0 + 1), (.7, z1 - 1), (0, z1), (-.7, z1 - 1)], (0, -2.87, 0), "fmirrorB:shiny" if i % 2 else "fmirrorV:shiny", "-y", .1, GOLD)
            star((0, -2.92, 9.7), .55, GOLD, "-y", .1)
        b = rad(a + 22.5)
        cyl((cos(b) * 3.2, sin(b) * 3.2, 9.5), .28, 16, GOLD, b=0, n=5)
        for z in (4, 9.5, 15):
            bulb((cos(b) * 3.55, sin(b) * 3.55, z), .28)
    ring_ = lambda r, z, n=32: [(cos(2 * pi * i / n) * r, sin(2 * pi * i / n) * r, z) for i in range(n + 1)]
    # the ceiling, seen from below
    grid([ring_(17.2, 19.2), ring_(3.0, 18.6)], lambda i, j: RED if j % 2 else CREAM)
    for i in range(16):
        a = 2 * pi * i / 16
        rope((cos(a) * 3.4, sin(a) * 3.4, 18.4), (cos(a) * 17.2, sin(a) * 17.2, 18.95), .25, GOLD)
        for r in (7, 11, 15):
            bulb((cos(a) * r, sin(a) * r, 18.45), .36)
    # the painted crown: sixteen boards with a rounded top
    n = 16
    for i in range(n):
        a, b = 2 * pi * i / n, 2 * pi * (i + 1) / n
        p = lambda t, z, r=17.5: (cos(a + (b - a) * t) * r, sin(a + (b - a) * t) * r, z)
        ts = (0, .2, .5, .8, 1)
        top = (22.0, 22.5, 23.4, 22.5, 22.0)
        low = (19.0, 18.3, 18.9, 18.3, 19.0)
        grid([[p(t, z) for t, z in zip(ts, low)], [p(t, z) for t, z in zip(ts, top)]], PBLUE)
        grid([[p(t, z, 17.2) for t, z in zip(ts, top)], [p(t, z, 17.2) for t, z in zip(ts, low)]], PBLUE)
        for edge in (low, top):
            for k in range(4):
                beam(p(ts[k], edge[k], 17.6), p(ts[k + 1], edge[k + 1], 17.6), .45, GOLD)
        for k in (0, 1, 2, 3):
            bulb(p((ts[k] + ts[k + 1]) / 2, (low[k] + low[k + 1]) / 2 - .35, 17.85), .42)
        for k in (1, 2):
            bulb(p((ts[k] + ts[k + 1]) / 2, (top[k] + top[k + 1]) / 2 + .4, 17.85), .42)
        m = a + (b - a) / 2
        with at((cos(m) * 17.55, sin(m) * 17.55, 20.9), (0, 0, math.degrees(m) + 90)):
            star((0, 0, 0), 1.3, GOLDL, "-y", .25)
        cyl((cos(a) * 17.45, sin(a) * 17.45, 20.6), .42, 3.8, GOLD, b=.1, n=8)
        ico((cos(a) * 17.45, sin(a) * 17.45, 22.9), .6, GOLD, 1)
    # the striped roof
    profile = [(17.3, 22.0), (12.6, 23.4), (7.8, 25.2), (3.6, 27.2), (.9, 28.6)]
    for i in range(24):
        a, b = 360 * i / 24, 360 * (i + 1) / 24
        grid([[(cos(rad(t)) * r, sin(rad(t)) * r, z - (.35 if t == (a + b) / 2 else 0)) for t in (a, (a + b) / 2, b)] for r, z in profile], RED if i % 2 else CREAM)
        for (r0, z0), (r1, z1) in zip(profile, profile[1:]):
            rope((cos(rad(a)) * r0, sin(rad(a)) * r0, z0 + .12), (cos(rad(a)) * r1, sin(rad(a)) * r1, z1 + .12), .18, GOLD)
    lathe([(1.5, 28.0), (.7, 28.9), (.45, 29.1), (0, 29.2)], GOLD, n=10)
    ico((0, 0, 29.6), .8, GOLD, 2)
    # the rim of lamps on the ground, outside the turning floor
    lathe([(17.3, 0), (17.95, 0), (17.95, .35), (17.8, .5), (17.3, .5), (17.3, 0)], [PBLUE, PBLUE, GOLD, GOLD, PBLUE], n=40, angle=20)
    for i in range(32):
        a = 2 * pi * i / 32
        bulb((cos(a) * 17.62, sin(a) * 17.62, .72), .26)


def horse(body="fwhite:paintwood", mane="fgold:coat", cloth=PRED):
    """A wooden horse in a leap, looking along +X. Its middle is at the origin."""
    ico((0, 0, 0), (1.75, .78, .98), body, 2)
    ico((1.0, 0, .12), (.95, .74, .98), body, 1, angle=80)
    ico((-1.05, 0, .1), (.95, .76, .95), body, 1, angle=80)
    sweep([(1.15, 0, .2), (1.7, 0, 1.25), (2.0, 0, 2.15)], [.75, .5, .42], body, 6, caps=False)
    sweep([(1.75, 0, 2.3), (2.45, 0, 2.2), (3.15, 0, 1.55)], [.5, .48, .28], body, 6)
    for s in (-1, 1):
        cyl((1.82, s * .28, 2.9), .18, .62, body, (s * 12, 0, 0), 0, 5, r2=.01)
        bulb((2.55, s * .45, 2.32), .14, "fblack:coat")
    torus((2.75, 0, 1.95), .43, .09, PRED, (0, 50, 0), n=8, k=3)
    for x, z, k in ((1.85, 2.75, .34), (1.4, 2.45, .42), (1.1, 2.0, .46), (.92, 1.5, .44), (.8, 1.05, .38)):
        ico((x - .1, 0, z), (k, k * .65, k * 1.05), mane, 1)
    sweep([(-1.75, 0, .45), (-2.35, 0, .65), (-2.75, 0, .1), (-2.8, 0, -.75)], [.24, .46, .42, .08], mane, 5)
    for s in (-1, 1):                                     # front legs drawn up, hind legs stretched back
        sweep([(1.15, s * .42, -.35), (2.15, s * .46, -.9), (1.75, s * .46, -1.75)], [.36, .24, .2], body, 5, caps=False)
        cyl((1.66, s * .46, -1.95), .27, .36, mane, (0, 25, 0), 0, 5)
        sweep([(-1.15, s * .46, -.3), (-1.75, s * .5, -1.25), (-2.45, s * .5, -1.75)], [.45, .26, .2], body, 5, caps=False)
        cyl((-2.62, s * .5, -1.86), .28, .36, mane, (0, 55, 0), 0, 5)
    # blanket and saddle
    for s in (-1, 1):
        flat([(-.95, -.45), (.55, -.45), (.75, .65), (-1.05, .65)], (0, s * .8, .05), cloth, "-y" if s < 0 else "+y", .08, GOLD)
    box((-.2, 0, .98), (1.55, 1.25, .28), cloth, 0)
    box((-.85, 0, 1.25), (.3, 1.0, .55), GOLD, 0)
    box((.52, 0, 1.2), (.3, .8, .45), GOLD, 0)


def carouselride():
    n = 24
    spot = lambda r, i, z: (cos(2 * pi * i / n) * r, sin(2 * pi * i / n) * r, z)
    for i in range(n):
        face([spot(3.95, i, .28), spot(16.4, i, .28), spot(16.4, i + 1, .28), spot(3.95, i + 1, .28)], "fwoodL:planks" if i % 2 else "fwood:planks")
        face([spot(16.4, i, .28), spot(17, i, .24), spot(17, i + 1, .24), spot(16.4, i + 1, .28)], GOLD)
        face([spot(17, i, 0), spot(17, i + 1, 0), spot(17, i + 1, .24), spot(17, i, .24)], PBLUE)
    for i in range(12):
        a = 2 * pi * i / 12
        star((cos(a) * 15.7, sin(a) * 15.7, .28), .65, GOLDL, "+z", .02)
    cloths = [PRED, PBLUE]
    for k in range(8):
        a = 360 * k / 8
        r, z = 12.2, 3.6 + (1.2 if k % 2 else 0)
        with at((0, 0, 0), (0, 0, a)):
            cyl((r, 0, 9.4), .24, 18.4, GOLD, b=0, n=6)
            for zz in (.55, z + 2.6, 17.6):
                bulb((r, 0, zz), .48, GOLD)
            with at((r, 0, z), (0, 0, 90), 1.25):
                horse(cloth=cloths[k % 2])


RIDES = {"FerrisWheel": ferris, "BigWheelRim": rim, "WheelGondola": gondola, "Carousel": carousel, "CarouselRide": carouselride}


def mirror(x, z0, w, h, y, way, tint):
    """A warped mirror in an arched gold frame on a wall, shown towards way."""
    name = {-1: "-y", 1: "+y"}[way]
    with at((x, y, 0), TURN[name]):
        arch = lambda q: [(cos(pi * i / 6) * q, z0 + h - w / 2 + sin(pi * i / 6) * q) for i in range(7)]
        flat([(-w / 2, z0), (w / 2, z0)] + arch(w / 2), (0, 0, 0), "fmirror:shiny", "-y", .12)
        for k, (dx, m) in enumerate(((-.26, "fmirrorB:shiny"), (.08, tint), (.3, "fmirrorB:shiny"))):
            wave = lambda t: dx * w + sin(t * 7 + k * 2) * w * .09
            zs = [z0 + .5 + (h - 1.4) * i / 4 for i in range(5)]
            for i in range(4):
                a, b = wave(i / 4), wave((i + 1) / 4)
                face([(a - w * .07, -.15, zs[i]), (a + w * .07, -.15, zs[i]), (b + w * .07, -.15, zs[i + 1]), (b - w * .07, -.15, zs[i + 1])], m)
        path = [(-w / 2, z0)] + arch(w / 2)[::-1] + [(w / 2, z0)]
        sweep([(px, -.3, pz) for px, pz in path], .38, GOLD, section=SQ, angle=30)
        box((0, -.3, z0 - .2), (w + 1.0, .8, .5), GOLD, .08, seg=1)


def arch_lamps(x, z0, w, h, y, way, n=11):
    r = w / 2 + .75
    path = [(-r, z0 + 1), (-r, z0 + h - w / 2 - 2)] + [(-cos(pi * i / 8) * r, z0 + h - w / 2 + sin(pi * i / 8) * r) for i in range(9)] + [(r, z0 + h - w / 2 - 2), (r, z0 + 1)]
    length = [0]
    for (a, c), (b, d) in zip(path, path[1:]):
        length.append(length[-1] + math.hypot(b - a, d - c))
    for i in range(n):
        t = (i + .5) / n * length[-1]
        k = max(j for j in range(len(path) - 1) if length[j] <= t)
        f = (t - length[k]) / max(length[k + 1] - length[k], 1e-6)
        bulb((x + path[k][0] + (path[k + 1][0] - path[k][0]) * f, y + way * .55, path[k][1] + (path[k + 1][1] - path[k][1]) * f), .36)


def pilaster(x, y, z1=14.0):
    box((x, y, z1 / 2), (1.9, 1.9, z1), PBLUE, .4, seg=1)
    for z, h in ((.5, 1.0), (z1 - .3, .8)):
        box((x, y, z), (2.3, 2.3, h), GOLD, .15, seg=1)
    way = -1 if y < 0 else 1
    for z in (4.5, 10.0):
        star((x, y + way * .95, z), .75, GOLDL, "-y" if way < 0 else "+y", .14)


def facade(way):
    """Front or back: three lit arches, the middle one is the way through."""
    yo, yi = way * 11.3, way * 10.0
    w, spring, top = 4.0, 9.9, 14.0
    arc = [(cos(pi * i / 8) * w, spring + sin(pi * i / 8) * 2.6) for i in range(9)]          # from right to left
    for y, turn, m, mc in ((yo, way, PRED, PRED), (yi, -way, "fblueD:paintwood", "fblueD:paintwood")):
        for s in (-1, 1):
            q = [(s * w, y, 0), (s * 15, y, 0), (s * 15, y, top), (s * w, y, top)]
            face(q if s * turn < 0 else q[::-1], m)
        for (x0, z0), (x1, z1) in zip(arc, arc[1:]):
            q = [(x1, y, z1), (x0, y, z0), (x0, y, top), (x1, y, top)]
            face(q if turn < 0 else q[::-1], mc)
    # the soffit of the way
    path = [(w, 0.0)] + arc + [(-w, 0.0)]
    for (x0, z0), (x1, z1) in zip(path, path[1:]):
        q = [(x0, yo, z0), (x0, yi, z0), (x1, yi, z1), (x1, yo, z1)]
        face(q if way < 0 else q[::-1], "fblue:paintwood")
    sweep([(x * 1.13, yo + way * .25, z + (.45 if z else 0)) for x, z in path], .42, GOLD, section=SQ, angle=30)
    arch_lamps(0, 0, 2 * w + .4, spring + 3.0, yo, way, 13)
    name = "-y" if way < 0 else "+y"
    for s in (-1, 1):
        x = s * 9.8
        mirror(x, 1.6, 5.4, 10.0, yo, way, "fmirrorV:shiny")
        arch_lamps(x, 1.6, 5.4, 10.0, yo, way, 9)
        pilaster(s * 5.9, way * 11.1)
        pilaster(s * 15.2, way * 10.8)
        for x in (s * 7.4, s * 12.2):
            star((x, yo, 12.7), .7, GOLD, name, .15)
        flat([(-2.5, 1.2), (2.5, 1.2), (2.5, 8.4), (0, 9.8), (-2.5, 8.4)], (s * 9.0, yi, 0), "fmirror:shiny", "-y" if way > 0 else "+y", .15, GOLD)


def mirrorhall():
    for way in (-1, 1):
        facade(way)
    for s in (-1, 1):
        name = "+x" if s > 0 else "-x"
        q = [(s * 16.4, -11, 0), (s * 16.4, 11, 0), (s * 16.4, 11, 14), (s * 16.4, -11, 14)]
        face(q if s > 0 else q[::-1], PRED)
        q = [(s * 15, -10, 0), (s * 15, 10, 0), (s * 15, 10, 14), (s * 15, -10, 14)]
        face(q if s < 0 else q[::-1], "fblueD:paintwood")
        for y in (-5.2, 5.2):
            for turn, x, tint in (("+x" if s > 0 else "-x", s * 16.4, "fmirrorV:shiny"), ("-x" if s > 0 else "+x", s * 15, "fmirrorV:shiny")):
                with at((x, y, 0), TURN[turn]):
                    mirror(0, 1.6, 5.0, 9.8, 0, -1, tint)
        for y in (-10.4, 0, 10.4):
            box((s * 16.45, y, 7), (.5, 1.1, 14), PBLUE, .1, seg=1)
            star((s * 16.7, y, 8), .55, GOLDL, name, .12)
    # the cornice with its boards and lamps
    for way in (-1, 1):
        box((0, way * 11.0, 14.6), (33.2, 1.3, 1.2), PBLUE, .2, seg=1)
        for z in (14.05, 15.2):
            box((0, way * 11.7, z), (33.6, .35, .35), GOLD, 0)
        for i in range(12):
            bulb((-15.5 + i * 31 / 11, way * 11.95, 14.6), .42)
        crest = [(-7, 15.2), (-5.6, 17.0), (-3.6, 17.2), (-2.6, 16.6), (-2.0, 18.4), (0, 19.2), (2.0, 18.4), (2.6, 16.6), (3.6, 17.2), (5.6, 17.0), (7, 15.2)]
        flat(crest, (0, way * 11.3, 0), PRED, "-y" if way < 0 else "+y", .5, GOLD)
        for (x0, z0), (x1, z1) in zip(crest, crest[1:]):
            beam((x0, way * 11.8, z0), (x1, way * 11.8, z1), .45, GOLD)
            bulb(((x0 + x1) / 2, way * 12.0, (z0 + z1) / 2 + .35), .38)
        star((0, way * 11.75, 17.1), 1.6, GOLDL, "-y" if way < 0 else "+y", .25)
    for s in (-1, 1):
        box((s * 16.4, 0, 14.6), (.9, 23, 1.2), PBLUE, .2, seg=1)
        beam((s * 16.9, -11.6, 15.2), (s * 16.9, 11.6, 15.2), .35, GOLD)
    # ceiling and the striped roof that rises to its ball
    face([(-15, -10, 14), (-15, 10, 14), (15, 10, 14), (15, -10, 14)], "fblue:paintwood")
    for x in (-9, 0, 9):
        for y in (-5, 5):
            bulb((x, y, 13.5), .55)
    base, mid, peak = (17.0, 11.8, 15.3), (10.5, 7.4, 20.5), (1.0, .8, 25.2)

    def around(h, k, n):
        x, y, z = h
        corners = [(-x, -y), (x, -y), (x, y), (-x, y)]
        a, b = Vector((*corners[k], z)), Vector((*corners[(k + 1) % 4], z))
        return [a.lerp(b, i / n) for i in range(n + 1)]
    for k in range(4):
        n = 9 if k % 2 == 0 else 7
        rows = [around(base, k, n), around(mid, k, n), around(peak, k, n)]
        grid(rows, lambda i, j: RED if j % 2 == 0 else CREAM, 25)
        for j in range(n + 1):
            beam(rows[0][j], rows[1][j], .2, GOLD)
            beam(rows[1][j], rows[2][j], .2, GOLD)
        beam(rows[0][0], rows[0][-1], .5, GOLD)
        for j in range(n):
            scallop(rows[0][j], rows[0][j + 1], .9, RED if j % 2 == 0 else CREAM)
    lathe([(1.5, 24.9), (.6, 25.6), (.4, 26.4), (0, 26.5)], GOLD, n=10)
    ico((0, 0, 27.0), 1.0, GOLD, 2)
    for s in (-1, 1):
        for t in (-1, 1):
            lathe([(1.0, 15.2), (.55, 16.4), (0, 16.6)], GOLD, (s * 16.0, t * 11.0, 0), n=8)
            ico((s * 16.0, t * 11.0, 17.3), .75, GOLDL, 1)


RIDES["MirrorHall"] = mirrorhall
