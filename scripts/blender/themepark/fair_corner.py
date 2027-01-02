"""What the picture of the whole park shows and the sheets do not: the little house over the flume, a hedge, a puddle."""
import numpy as np
from fairkit import *  # noqa: F403
import kit
import sculpt as S
from parkkit import tone3

PILE, PILED, PILEL = tone3("pwd", "ptimber")
GROUND = 17.                                                       # the trough lies there, so high over the ground
W, D, EAVE, RIDGE = 6.4, 8., 27.6, 33.6


def house():
    """It stands on stilts over the top of the flume, and the logs shoot out of its mouth. Front and back are open, 9.6 wide."""
    r, spring, flat = 4.8, 24.2, .68                             # a flat arch
    xs = [-W, -5.6, -4.8] + [i * .8 for i in range(-5, 6)] + [4.8, 5.6, W]
    low = lambda x: GROUND - .6 if abs(x) > r - .001 else spring + flat * math.sqrt(r * r - x * x)
    top = lambda x: EAVE + (RIDGE - EAVE) * (1 - abs(x) / W)
    for way in (-1, 1):
        y = way * D
        for o, m in ((0, RD), (1, CM)):
            for i in range(o, len(xs) - 1, 2):
                strips(xs[i:i + 2], low, top, y, (m,), lift=.08, gap=.05, way=way, deep=.2)
        for a, b in zip(xs, xs[1:]):                               # the inner side
            e = .0005
            plane([(a, y - way * .16, low(a + e)), (b, y - way * .16, low(b - e)), (b, y - way * .16, top(b - e)), (a, y - way * .16, top(a + e))], PUX, (0, -way, 0))
        arc = [(r * cos(rad(a)), y + way * .14, spring + flat * r * sin(rad(a))) for a in range(0, 181, 15)]
        sweep([(r, y + way * .14, GROUND - .5)] + arc + [(-r, y + way * .14, GROUND - .5)], .24, YE, 4, angle=40)
        if way < 0:
            bulbs([(x * 1.11, y - .12, spring + (z - spring) * 1.16) for x, _, z in arc], .27)
            star((0, y - .3, 30.5), .95, .2, YE)
        for s in SIDES:                                            # the boards along the edge of the roof
            bar((s * (W + 1.25), y + way * 1.0, EAVE - 1.05), (0, y + way * 1.0, RIDGE + .12), .62, CMD, .24)
    for s in SIDES:
        a, b = ((W, -D), (W, D)) if s > 0 else ((-W, D), (-W, -D))
        for o, m in ((0, RD), (1, CM)):
            with at((s * W, 0, 0), (0, 0, 90 * s)):
                for i in range(o, 16, 2):
                    strips([i - 8, i - 7], lambda x: GROUND - .6, lambda x: EAVE, 0, (m,), lift=.08, gap=.05)
        plane([(s * (W - .1), -D, GROUND - .6), (s * (W - .1), D, GROUND - .6), (s * (W - .1), D, EAVE), (s * (W - .1), -D, EAVE)], PUX, (-s, 0, 0))
        with at((s * (W + .1), 0, 0), (0, 0, 90 * s)):             # a lit window with a cross in it
            plane([(-1.2, -.1, 21.9), (1.2, -.1, 21.9), (1.2, -.1, 25.1), (-1.2, -.1, 25.1)], "g_warm", (0, -1, 0))
            for x in (-1.3, 0, 1.3):
                box((x, -.18, 23.5), (.32 if x else .16, .24, 3.7), YE, 0, seg=1)
            for z in (21.8, 23.5, 25.2):
                box((0, -.2, z), (3.0 if z != 23.5 else 2.4, .3, .32 if z != 23.5 else .16), YE, 0, seg=1)
        k = D + 1.05
        e, f = Vector((s * (W + 1.3), -s * k, EAVE - 1.14)), Vector((s * (W + 1.3), s * k, EAVE - 1.14))
        shingles(e, f, Vector((0, s * k, RIDGE)), Vector((0, -s * k, RIDGE)), 7, 14, under=SHD)
        for y in (-7.1, 0, 7.1):                                   # the stilts, each in an iron shoe
            box((s * 5.75, y, 8.4), (.95, .95, 16.8), (PILE, PILED)[int(y == 0)], .1, seg=1)
            box((s * 5.75, y, .35), (1.35, 1.35, .7), IO, .08, seg=1)
            box((s * 5.75, y, 16.0), (1.2, 1.2, .5), IO, .05, seg=1)
        for a, b in ((-7.1, 0), (0, 7.1)):
            bar((s * 5.75, a, 1.6), (s * 5.75, b, 8.2), .5, PILED, .34)
            bar((s * 5.95, b, 1.6), (s * 5.95, a, 8.2), .5, PILEL, .34)
            bar((s * 5.75, a, 9.2), (s * 5.75, b, 15.4), .5, PILEL, .34)
            bar((s * 5.95, b, 9.2), (s * 5.95, a, 15.4), .5, PILED, .34)
        box((s * 5.75, 0, 8.7), (.6, 15.4, .6), PILE, .05, seg=1)
        box((s * 5.9, 0, 16.55), (1.3, 17.2, .9), PILEL, .08, seg=1)
    for y in (-7.1, 0, 7.1):
        box((0, y, 16.35), (13.2, .9, .9), PILE, .08, seg=1)
    with at((0, 0, RIDGE + .05)):
        box((0, 0, 0), (.5, 2 * D + 2.3, .34), SHD, .06, seg=1)


def hedge():
    """A clipped hedge: a dark loaf that is covered all over with leaves, lighter on top, with a few pale blossoms."""
    def loaf(p):
        q = np.abs(p - np.array([0, 0, 1.25], np.float32)) - np.array([4.3, .85, .85], np.float32)
        return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0) - .5
    shape = S.rough(loaf, .2, 1.7, 7)
    kit.rnd.seed(4)
    H, HB, HL, HD = (f"yhg{k}:yhedge" for k in ("", "B", "L", "D"))
    S.sculpt(shape, (-5.3, -1.9, -.3), (5.3, 1.9, 3.1), HD, 220, 40, keep=lambda m: m[2] > -.02)
    quads = {}
    for i in range(1150):
        a = rnd.uniform(0, 360)
        end = i % 8 == 0                                           # the two ends of it
        out = Vector((rnd.choice(SIDES) * 1., 0, 0)) if end else Vector((0, cos(rad(a)), sin(rad(a))))
        c = Vector((0, rnd.uniform(-1.3, 1.3), rnd.uniform(.15, 2.5))) if end else Vector((rnd.uniform(-4.7, 4.7), rnd.uniform(-.8, .8), 1.25 + rnd.uniform(-.8, .8)))
        out.normalize()
        hit = S.touch(shape, tuple(c + out * 7), tuple(-out), 8)
        if hit is None:
            continue
        p = Vector([float(v) for v in hit])
        if p.z < .12:
            continue
        n = Vector([float((shape(np.array([p + e * .1], np.float32)) - shape(np.array([p - e * .1], np.float32)))[0]) for e in (Vector((1, 0, 0)), Vector((0, 1, 0)), Z)]).normalized()
        way = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-.3, 1.1)))
        way = (way - n * way.dot(n)).normalized()
        d = (way + n * rnd.uniform(.25, .75)).normalized()          # the tip stands off
        s = n.cross(way)
        l, w = rnd.uniform(.44, .7), rnd.uniform(.15, .22)
        q = [p - way * .1 + n * .02, p + d * l * .45 + s * w, p + d * l, p + d * l * .45 - s * w]
        if min(v.z for v in q) < .03:
            continue
        m = HL if p.z > 2.1 and rnd.random() < .7 or rnd.random() < .12 else HB if p.z < .9 or rnd.random() < .3 else H
        quads.setdefault(m, []).append((q, (n - way * .4).normalized()))
        if i % 130 == 1:
            ico(tuple(p + n * .3), .15, "ycrL:ycream", 0)
    for m, q in quads.items():
        skin(q, m, 20)


def puddle():
    """Rain that stayed: a dark mirror with a damp edge and a few fallen leaves. Flat on the ground."""
    n = 36
    def edge(a, r):
        return r * (1 + .16 * sin(2 * a + .6) + .12 * sin(3 * a + 2.1) + .07 * sin(5 * a + .4) + .04 * sin(8 * a))
    ring = lambda g, z: [Vector((4.2 * edge(2 * pi * i / n, 1) * cos(2 * pi * i / n) * g, 2.9 * edge(2 * pi * i / n, 1) * sin(2 * pi * i / n) * g, z)) for i in range(n)]
    inner, outer = ring(1, .05), ring(1.13, .02)
    c = Vector((0, 0, .05))
    skin([((c, a, b), Z) for a, b in zip(inner, inner[1:] + inner[:1])], "puddle", 60)
    skin([((a, b, d, e), Z) for a, b, d, e in zip(inner, outer, outer[1:] + outer[:1], inner[1:] + inner[:1])], "damp", 60)
    for x, y, a, m in ((-2.1, .9, 30, "yyeD:ymet"), (1.6, -1.2, 140, "yrd:ypeel"), (2.6, .7, 250, "yye:ymet"), (-.7, -1.7, 80, "ywdL:ycarve"), (.3, 1.6, 200, "yyeD:ymet")):
        d, s = dirv(a), dirv(a + 90)
        p = Vector((x, y, .075))
        rim = [p - d * .42, p - d * .1 + s * .2, p + d * .2 + s * .13, p + d * .46, p + d * .2 - s * .13, p - d * .1 - s * .2]
        skin([(rim, Z)], m, 20)


MODELS = {"FlumeHouse": house, "ParkHedge": hedge, "ParkPuddle": puddle}
