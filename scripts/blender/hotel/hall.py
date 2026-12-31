"""The lobby hall: the two curved stairs, the chandelier and its rope, the reception, the key wall and the revolving door."""
import math
from hotelkit import *  # noqa: F403

STONEL, STONED = "hmarble:marble", "hsand:carved"


def baluster(x, y, z, h=2.0):
    lathe([(.22, z), (.4, z + h * .4), (.17, z + h * .72), (.3, z + h)], STONEL, (x, y, 0), n=5, angle=50)


def newel(x, y, z, high=3.4, lamp=True):
    """A chunky marble post with green inlays and a brass ball."""
    B((x, y, z + high / 2), (1.5, 1.5, high), STONEL, 0)
    B((x, y, z + .2), (1.75, 1.75, .4), STONED, 0)
    B((x, y, z + high + .2), (1.9, 1.9, .4), STONED, 0)
    for k in range(4):
        with at((x, y, z), (0, 0, 90 * k)):
            B((0, -.76, high / 2 + .1), (.85, .06, high - 1.3), "hpat:enamel", 0)
            for e in (-1, 1) if k % 2 == 0 else ():
                B((e * .48, -.77, high / 2 + .1), (.09, .06, high - 1.2), "hbrass:brass", 0)
    if lamp:
        cyl((x, y, z + high + .55), .3, .3, BRASS, b=0, n=8)
        ico((x, y, z + high + 1.2), .62, BRASSL, 1, angle=80)


def post(x, y, z0, z1, r=.8):
    B((x, y, z0 + .5), (2, 2, 1), STONED, .12)
    lathe([(r * 1.1, z0 + 1), (r, z0 + 1.3), (r * .82, z1 - 1.2), (r * 1.2, z1 - .7)], STONEL, (x, y, 0), n=10)
    B((x, y, z1 - .35), (2, 2, .7), STONED, .12)


def railrun(a, b, n, h=2.2):
    """Balusters with a heavy brass handrail along a level edge."""
    a, b = Vector(a), Vector(b)
    for i in range(n):
        p = a.lerp(b, (i + .5) / n)
        baluster(p.x, p.y, p.z, h - .2)
    rod(a + Vector((0, 0, h)), b + Vector((0, 0, h)), .36, BRASS, 6)


def flight(y):
    """The middle of a flight at y: smooth, through the middle of every solid step."""
    t = max(0., min(11., (y + 12.25) / 1.5))
    return 17 + 5 * math.sin(math.pi * t / 11)


def band(s, y0, y1, a, b, za, zb, m):
    """A flat piece of a step between the offsets a and b from its middle, seen from above (za is zb) or from the front."""
    x = lambda y, o: s * flight(y) + o
    pts = [(x(y0, a), y0, za), (x(y0, b), y0, za), (x(y1, b), y1, zb), (x(y1, a), y1, zb)]
    face(pts, m)


def wall(line, m, thick=.5):
    """A curved closed wall: line is a list of (x, y, bottom, top)."""
    side = []
    for i, (x, y, z0, z1) in enumerate(line):
        p, q = Vector((*line[max(i - 1, 0)][:2], 0)), Vector((*line[min(i + 1, len(line) - 1)][:2], 0))
        t = (q - p).normalized()
        o = Vector((t.y, -t.x, 0)) * thick / 2
        side.append((Vector((x, y, 0)) + o, Vector((x, y, 0)) - o, Vector((0, 0, z0)), Vector((0, 0, z1))))
    for (r0, l0, b0, t0), (r1, l1, b1, t1) in zip(side, side[1:]):
        face([r0 + b0, r1 + b1, r1 + t1, r0 + t0], m)
        face([l1 + b1, l0 + b0, l0 + t0, l1 + t1], m)
        face([r0 + t0, r1 + t1, l1 + t1, l0 + t0], m)
    for (r, l, b, t), way in ((side[0], 1), (side[-1], -1)):
        pts = [l + b, r + b, r + t, l + t]
        face(pts if way > 0 else pts[::-1], m)


def curvedstairs():
    ys = [-13.0 + 1.5 * j for j in range(13)]                       # the edges of the twelve steps
    for s in (-1, 1):
        for j in range(12):
            y0, y1, top = ys[j], ys[j + 1], j + 1
            band(s, y0, y1, -4.8, 4.8, top, top, STONEL)
            band(s, y0, y0, -4.8, 4.8, top - 1, top, STONED)
            band(s, y0 - .02, y1, -2.8, 2.8, top + .03, top + .03, "hred:cloth")        # the runner, over tread and riser
            band(s, y0 - .03, y0 - .03, -2.8, 2.8, top - 1, top + .03, "hredD:cloth")
            for e in (-2.8, 2.55):
                band(s, y0 - .03, y1, e, e + .25, top + .06, top + .06, "hbrass:brass")
                band(s, y0 - .06, y0 - .06, e, e + .25, top - 1, top + .06, "hbrass:brass")
            rod((s * flight(y0) - 3.0, y0 - .1, top - .94), (s * flight(y0) + 3.0, y0 - .1, top - .94), .09, BRASSL, 4)
        for e in (-1, 1):
            line = [(s * flight(y) + e * 4.95, y, 0, (y + 13) / 1.5 + 1.15) for y in [-13 + .75 * i for i in range(25)]]
            wall(line, STONEL, .55)
            sweep([(x + e * (.28 if s > 0 else .28), y, max(.3, z - 1.5)) for x, y, z, _ in [(p[0], p[1], p[3], 0) for p in line[::3]]], .2, STONED, 4)
            for j in range(12):
                baluster(s * flight(-12.25 + 1.5 * j) + e * 4.9, -12.25 + 1.5 * j, j + 1.65 + .15, 1.9)
            sweep([(x, y, top + 2.3) for x, y, _, top in line[::3]], .42, BRASS, 6)
            newel(s * flight(-13) + e * 4.95, -12.3, 0, 3.4)
            newel(s * flight(5) + e * 4.95, 5.2, 11.0, 3.6)
        face([(s * 12.0, 5, 0), (s * 22.0, 5, 0), (s * 22.0, 5, 11), (s * 12.0, 5, 11)][::-1 if s > 0 else 1], STONED)
        # the landing, open underneath
        span(*sorted((s * 12, s * 30)), 5, 13, 11.0, 11.7, STONED, .08)
        span(*sorted((s * 12, s * 30)), 4.9, 13, 11.7, 12.0, STONEL, .08)
        B((s * 21, 4.95, 11.35), (18, .12, .3), BRASS, 0)
        B((s * 17, 9, 12.02), (5.6, 8, .05), "hred:cloth", 0)
        post(s * 29, 6, 0, 11.0)
        post(s * 29, 12, 0, 11.0, .7)
        railrun((s * 29.75, 5.2, 12), (s * 29.75, 13, 12), 5)
        railrun((s * 22.8, 5.2, 12), (s * 29.4, 5.2, 12), 4)
        rod((s * 12, 5.2, 14.2), (s * 12, 7.2, 14.2), .36, BRASS, 6)
        baluster(s * 12, 6.2, 12, 2.0)
        # an arched marble pillar under the gallery
        x = s * 11
        B((x, 8, .5), (1.6, 1.6, 1.0), STONED, .12)
        lathe([(.75, 1.0), (.62, 1.4), (.55, 7.4), (.8, 7.9)], STONEL, (x, 8, 0), n=10)
        B((x, 8, 8.2), (1.6, 1.6, .6), STONED, .1)
    # the gallery behind the lift
    arc = [(10.3 * cos(pi * i / 14), 8.3 + 2.4 * sin(pi * i / 14)) for i in range(15)]
    for (x0, z0), (x1, z1) in zip(arc, arc[1:]):
        xz([(x0, z0), (x0, 11.05), (x1, 11.05), (x1, z1)], 8.7, 1.4, STONED, 0)
    for s in (-1, 1):
        span(*sorted((s * 10.3, s * 12)), 7.3, 8.7, 8.4, 11.05, STONED, 0)
    sweep([(x, 7.2, z) for x, z in arc], .32, STONEL, 4)
    xz([(-.8, 10.3), (.8, 10.3), (1.1, 11.6), (-1.1, 11.6)], 7.1, .4, STONEL, .05)
    span(-12, 12, 7, 13, 11.0, 11.7, STONED, .08)
    span(-12, 12, 6.9, 13, 11.7, 12.0, STONEL, .08)
    B((0, 6.95, 11.35), (24, .12, .3), BRASS, 0)
    B((0, 10, 12.02), (24, 3.4, .05), "hred:cloth", 0)
    railrun((-12, 7.3, 12), (12, 7.3, 12), 14)
    for x in (-12, 12):
        newel(x, 7.3, 11.0, 3.4, False)


def drop(p, r, h, m=CRYSTAL):
    """A cut crystal drop: eight faces, its point at the top."""
    x, y, z = p
    ring = [(x + r, y, z - h * .62), (x, y + r, z - h * .62), (x - r, y, z - h * .62), (x, y - r, z - h * .62)]
    for i in range(4):
        face([ring[i], ring[(i + 1) % 4], (x, y, z)], m)
        face([ring[(i + 1) % 4], ring[i], (x, y, z - h)], m)


def circle(r, z, n, turn=0.):
    return [(r * cos(2 * pi * i / n + turn), r * sin(2 * pi * i / n + turn), z) for i in range(n)]


def chandelier():
    # stem and crown
    lathe([(.35, 9.2), (.7, 9.6), (.35, 10.1), (.3, 11.4), (.75, 11.8), (.35, 12.2), (.3, 13.0), (.6, 13.3), (.25, 13.7), (.2, 14.0), (0, 14.0)], BRASS, n=10)
    torus((0, 0, 11.4), 1.9, .2, BRASSL, n=20, k=4)
    for p in circle(1.9, 11.4, 8):
        sweep([(p[0] * .15, p[1] * .15, 10.6), (p[0] * .6, p[1] * .6, 11.9), p], .09, BRASS, 4)
        drop((p[0], p[1], 11.25), .22, .9)
    # strands from the crown to the great ring
    for i in range(36):
        a = 2 * pi * i / 36
        path = [(r * cos(a), r * sin(a), z) for r, z in ((1.9, 11.35), (2.8, 9.6), (4.2, 8.1), (6.4, 7.2))]
        sweep(path, .045, BRASSL, 3, caps=False)
        for k in range(3):
            p, q = Vector(path[k]), Vector(path[k + 1])
            for t in ((.35, .8) if k else (.55,)):
                m = p.lerp(q, t)
                drop((m.x, m.y, m.z + .4), .3, .95)
    torus((0, 0, 7.0), 6.5, .34, BRASS, n=36, k=6)
    torus((0, 0, 6.55), 6.45, .14, BRASSL, n=36, k=4)
    # candle arms
    for i in range(10):
        a = 2 * pi * (i + .5) / 10
        d = Vector((cos(a), sin(a), 0))
        pts = [d * 6.4 + Vector((0, 0, 7.0)), d * 7.5 + Vector((0, 0, 6.2)), d * 8.45 + Vector((0, 0, 6.9)), d * 8.5 + Vector((0, 0, 7.6))]
        sweep(curve(pts, 3), .18, BRASS, 5)
        x, y = d.x * 8.5, d.y * 8.5
        lathe([(0, 7.5), (.5, 7.7), (.45, 7.85), (0, 7.8)], BRASSL, (x, y, 0), n=8)
        cyl((x, y, 8.35), .19, 1.0, IVORY, b=0, n=6)
        lathe([(0, 8.85), (.2, 9.05), (.24, 9.25), (.13, 9.6), (0, 10.0)], GLOW, (x, y, 0), n=6)    # a small pointed flame
        drop((x, y, 7.45), .25, 1.0)
    # skirts of drops, down to the point
    for r, z, n, h in ((6.45, 6.5, 40, 1.5), (5.4, 5.4, 32, 1.6), (4.2, 4.2, 26, 1.6), (2.9, 3.1, 18, 1.6), (1.5, 2.3, 10, 1.5)):
        torus((0, 0, z), r, .09, BRASSL, n=n, k=3)
        for p in circle(r, z, n):
            drop((p[0], p[1], p[2]), min(.42, 2.6 * r / n), h)
    for r0, z0, r1, z1 in ((6.45, 6.55, 5.4, 5.4), (5.4, 5.4, 4.2, 4.2), (4.2, 4.2, 2.9, 3.1), (2.9, 3.1, 1.5, 2.3), (1.5, 2.3, .15, 2.0)):
        for p, q in zip(circle(r0, z0, 8), circle(r1, z1, 8)):
            rod(p, q, .05, BRASSL, 3)
    lathe([(0, 1.5), (.3, 1.8), (.15, 2.1), (.12, 9.4)], BRASSL, n=6)
    drop((0, 0, 1.55), .55, 1.55)
    ico((0, 0, 4.6), (1.3, 1.3, 1.7), GLOW, 1)


def chandelierrope():
    """Centred on its middle: 8 long. A twisted cord between two brass ferrules."""
    rings = []
    for i in range(12):
        z = -3.6 + 7.2 * i / 11
        rings.append([(r * cos(rad(j * 60 + i * 34)), r * sin(rad(j * 60 + i * 34)), z) for j, r in enumerate((.3, .2) * 3)])
    loft(rings, "hcream:cloth", 70)
    for z in (-3.75, 3.75):
        cyl((0, 0, z), .42, .5, BRASS, b=0, n=6)


def receptionlong():
    span(-10.6, 10.6, -3.1, 3.1, 0, .7, WALD, .1)
    span(-10.3, 10.3, -2.8, 2.8, .7, 5.0, TEAL, .08)
    span(-10.5, 10.5, -3.0, 3.0, 5.0, 5.4, WAL, .08)
    plate([(-11, -2.6), (-10.4, -3.5), (10.4, -3.5), (11, -2.6), (11, 3.5), (-11, 3.5)], .6, WAL, (0, 0, 5.4), b=.12)
    span(-10.9, 10.9, -3.52, -3.46, 5.62, 5.78, BRASS, 0)
    for y0, turn in ((-2.8, 0), (2.8, 180)):
        with at((0, y0, 0), (0, 0, turn)):
            for i in (0, 4) if turn else range(5):
                x = -8 + i * 4
                w = 3.3
                B((x, -.05, 2.85), (w - .5, .12, 3.2), TEALD, .03)
                frame(x, 2.85, w, 3.7, -.04, BRASS, .16, .14)
                frame(x, 2.85, w - .8, 2.9, -.04, BRASSD, .08, .1) if not turn else None
            for i in range(1, 5):
                x = -10 + i * 4
                B((x, -.12, 2.85), (.55, .3, 4.3), WAL, .08)
                B((x, -.2, 4.75), (.75, .42, .35), BRASS, .06)
                B((x, -.2, .9), (.75, .42, .35), BRASS, 0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            lathe([(.72, .7), (.62, .9), (.62, 4.75), (.76, 4.95), (.76, 5.05)], TEAL, (sx * 10.25, sy * 2.6, 0), n=8)
            torus((sx * 10.25, sy * 2.6, 4.7), .64, .11, BRASS, n=8, k=3)
    for s in (-1, 1):
        with at((s * 10.3, 0, 0), (0, 0, s * 90)):
            frame(0, 2.85, 4.0, 3.7, -.02, BRASS, .16, .14)
    # the raised ledge at one end, and the bell and the book
    span(-10.6, -5.4, .6, 3.3, 6.0, 6.55, TEAL, .05)
    span(-10.9, -5.1, .3, 3.5, 6.55, 6.95, WAL, .1)
    frame(-8, 6.27, 4.4, .4, .6, BRASS, .08, .08)
    with at((3.5, -1.6, 6.0), scale=1.35):
     lathe([(.7, 6.0), (.75, 6.12), (.55, 6.18), (.52, 6.42), (.3, 6.62), (.08, 6.68), (.08, 6.82), (.16, 6.88), (0, 6.96)], BRASSL, (0, 0, -6.0), n=12, angle=50)
    with at((-3, -1.2, 6.0), (0, 0, 8)):
        B((0, 0, .08), (3.0, 2.0, .16), "hredD:leather", .04)
        for s in (-1, 1):
            B((s * .72, 0, .2), (1.38, 1.8, .12), "hlinen:paper", .03)


def key(x, y, z, k=1.0):
    torus((x, y, z), .2 * k, .06, BRASSL, (90, 0, 0), 6, 3)
    B((x, y, z - .52 * k), (.1, .08, .68 * k), BRASSL, 0)
    B((x + .12, y, z - .78 * k), (.2, .08, .12), BRASSL, 0)
    lathe([(0, z - 2.05 * k), (.38, z - 1.95 * k), (.12, z - 1.15 * k), (.17, z - 1.0 * k), (0, z - .92 * k)], "hred:cloth", (x - .1, y - .08, 0), n=6)


def keywall():
    span(-7, 7, -1.0, 1.0, 0, .9, WALD, .1)
    span(-6.9, 6.9, -.98, .98, .9, 1.25, WAL, .08)
    span(-6.6, 6.6, .55, .95, 1.25, 7.4, WALD, .03)
    for s in (-1, 1):
        span(*sorted((s * 6.4, s * 7.0)), -.8, 1.0, 1.25, 7.4, WAL, .08)
        B((s * 6.7, -.86, 4.3), (.3, .14, 5.6), WALL, .04)
    for i in range(1, 6):
        B((-6.4 + i * 12.8 / 6, -.05, 4.3), (.2, 1.3, 6.1), WAL, .03)
    for z in (1.35, 3.35, 5.35, 7.3):
        B((0, -.1, z), (12.9, 1.45, .22), WAL, .04)
        B((0, -.85, z), (12.9, .08, .1), BRASSD, 0)
    hung = (0, 1, 4, 5), (1, 2, 3, 5), (0, 2, 4)
    for r, cols in enumerate(hung):
        for c in cols:
            key(-6.4 + (c + .5) * 12.8 / 6, -.82, 6.75 - r * 2.0, .9)
    for c in range(6):
        for r in range(3):
            B((-6.4 + (c + .5) * 12.8 / 6, .5, 3.0 + r * 2.0), (.7, .1, .28), BRASS, 0)     # blank plates
    span(-7, 7, -1.0, 1.0, 7.4, 7.8, WAL, .1)
    out = [(-6.6, 7.8), (6.6, 7.8), (6.3, 8.15), (3.0, 8.15)] + [(2.8 * cos(pi * i / 10), 8.0 + .95 * sin(pi * i / 10)) for i in range(11)] + [(-3.0, 8.15), (-6.3, 8.15)]
    xz(out, .3, .9, WAL, .08)
    sweep([(2.75 * cos(pi * i / 10), -.68, 8.0 + .9 * sin(pi * i / 10)) for i in range(11)], .1, BRASS, 5)
    for s in (-1, 1):
        sweep(curve([(s * .2, -.66, 8.3), (s * 1.0, -.66, 8.6), (s * 1.8, -.66, 8.35), (s * 1.5, -.66, 8.1), (s * 1.2, -.66, 8.28)], 4), .11, BRASSL, 4)
    for i in range(5):
        a = pi * (i + .5) / 5
        rod((0, -.66, 8.15), (cos(a) * .8, -.68, 8.15 + sin(a) * .7), .1, BRASSL, 3)
    ball_((0, -.68, 8.15), .24, BRASSL)
    for x in (-4.6, 0, 4.6):
        frame(x, .45, 4.0, .62, -1.0, BRASSD, .08, .06)
        ball_((x, -1.02, .45), .14, BRASSL)


def arcwall(a0, a1, r0, r1, z0, z1, m, n=6):
    """A curved piece of wall between two angles."""
    p = lambda r, i, z: (r * cos(rad(a0 + (a1 - a0) * i / n)), r * sin(rad(a0 + (a1 - a0) * i / n)), z)
    for i in range(n):
        face([p(r1, i, z0), p(r1, i + 1, z0), p(r1, i + 1, z1), p(r1, i, z1)], m)
        face([p(r0, i + 1, z0), p(r0, i, z0), p(r0, i, z1), p(r0, i + 1, z1)], m)
        if m != "glass":
            face([p(r0, i, z1), p(r1, i, z1), p(r1, i + 1, z1), p(r0, i + 1, z1)], m)


def revolvingdoor():
    lathe([(6.9, 0), (6.75, .1), (0, .1)], MARBD, n=20)
    torus((0, 0, .08), 6.8, .1, BRASS, n=20, k=3)
    # the cross of leaves
    for a in (0, 90, 180, 270):
        with at((0, 0, 0), (0, 0, a)):
            for x in (.55, 5.55):
                B((x, 0, 4.95), (.5, .5, 9.7), WAL, 0)
            B((3.05, 0, .8), (4.6, .5, 1.4), WAL, 0)
            B((3.05, 0, 9.45), (4.6, .5, .7), WAL, 0)
            B((3.05, 0, 3.5), (4.6, .45, .35), WAL, 0)
            B((3.05, 0, 5.3), (4.7, .09, 7.8), "glass", 0)
            for y in (-.4, .4):
                rod((1.1, y, 4.1), (5.0, y, 4.1), .15, BRASSL, 4)
                for x in (1.3, 4.8):
                    rod((x, 0, 4.1), (x, y, 4.1), .09, BRASS, 3)
                frame(3.05, .8, 3.6, 1.0, y - .02 if y < 0 else y - .08, BRASS, .1, .1)
    lathe([(.7, .1), (.45, .9), (.45, 9.4), (.75, 10.0)], BRASS, n=8)
    # curved glass side walls between heavy round posts
    for c in (0, 180):
        arcwall(c - 42, c + 42, 6.3, 6.85, 0, 1.6, WAL)
        arcwall(c - 42, c + 42, 6.45, 6.7, 1.6, 1.85, BRASS)
        arcwall(c - 42, c + 42, 6.55, 6.62, 1.85, 9.5, "glass")
        arcwall(c - 42, c + 42, 6.35, 6.8, 9.5, 10.1, WAL)
        x = 6.58 * cos(rad(c))
        B((x, 0, 5.7), (.2, .3, 7.7), BRASSD, 0)
    for a in (42, 138, 222, 318):
        x, y = 6.35 * cos(rad(a)), 6.35 * sin(rad(a))
        lathe([(.72, 0), (.68, .8), (.55, 1.1), (.52, 9.2), (.68, 9.6), (.68, 10.1)], WAL, (x, y, 0), n=10)
        torus((x, y, 1.15), .58, .1, BRASS, n=10, k=3)
    # the thick header
    lathe([(0, 10.05), (6.6, 10.05), (6.9, 10.3), (6.9, 10.65), (6.7, 10.85), (6.7, 12.3), (7.0, 12.55), (7.0, 12.85), (6.3, 13.0), (0, 13.0)],
          [WALD, BRASS, WAL, BRASS, WAL, BRASS, WAL, WAL, WALD], n=24, angle=35)
    for k in (-2, -1, 1, 2):
        a = -90 + k * 38
        with at((6.73 * cos(rad(a)), 6.73 * sin(rad(a)), 11.55), (0, 0, a + 90)):
            frame(0, 0, 3.0, 1.0, 0, BRASSD, .09, .08)
    disc_ = [(cos(2 * pi * i / 10) * .8, sin(2 * pi * i / 10) * .8) for i in range(10)]     # the brass emblem over the front
    plate(disc_, .2, BRASS, (0, -6.68, 11.55), (90, 0, 0), 0)
    for i in range(6):
        a = pi * i / 5
        rod((0, -6.93, 11.3), (cos(a) * .65, -6.93, 11.3 + sin(a) * .65), .09, BRASSL, 3)
    for s in (-1, 1):
        sweep([(s * .75, -6.9, 11.4), (s * 1.5, -6.85, 11.75), (s * 2.0, -6.6, 11.45)], .13, BRASSL, 4)
    for i in range(4):
        a = 2 * pi * (i + .5) / 4
        ico((4.2 * cos(a), 4.2 * sin(a), 10.02), (.4, .4, .18), GLOW, 1)


HALL = {"CurvedStairs": curvedstairs, "Chandelier": chandelier, "ChandelierRope": chandelierrope, "ReceptionLong": receptionlong,
        "KeyWall": keywall, "RevolvingDoor": revolvingdoor}
