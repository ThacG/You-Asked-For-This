"""Landmarks around the plaza. Origin at the centre of each footprint on the desk, front facing -Y."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from capsules import pine


def leaves(c, r, n, mats, size=(.9, 1.5), low=-.15):
    """Scatter single-sided leaves over a flattened dome, shaded as one soft mass."""
    M = STACK[-1]
    for k in range(n):
        z = rnd.uniform(low, 1)
        a = rnd.uniform(0, 2 * pi)
        d = Vector((cos(a) * math.sqrt(max(0, 1 - z * z)), sin(a) * math.sqrt(max(0, 1 - z * z)), z))
        p = Vector(c) + Vector((d.x * r[0], d.y * r[1], d.z * r[2])) * rnd.uniform(.97, 1.08)
        nrm = Vector((d.x / r[0], d.y / r[1], d.z / r[2])).normalized()
        t = nrm.orthogonal().normalized()
        t = Matrix.Rotation(rnd.uniform(0, 2 * pi), 3, nrm) @ t
        face = (nrm + t * rnd.uniform(-.5, .5)).normalized()
        u = (t - face * t.dot(face)).normalized()
        w = face.cross(u)
        s = rnd.uniform(*size)
        q = [M @ (p + u * s * a_ + w * s * b_ + face * h) for a_, b_, h in ((-.9, 0, 0), (0, -.42, .1), (1.0, 0, -.05), (0, .42, .1))]
        m = rnd.choice(mats)
        N = (M.to_3x3() @ (nrm * .8 + face * .4 + Vector((0, 0, .15)))).normalized()
        TRIS.append(([q[0], q[1], q[2]], [N] * 3, m, None))
        TRIS.append(([q[0], q[2], q[3]], [N] * 3, m, None))


def canopy(c, r, h, n, tone=0):
    ico(c, (r * .97, r * .92, h * .97), "leafC", 2, .3, .8, seed=n + tone)
    leaves(c, (r, r * .95, h), n, ("leafA", "leafA", "leafB", "leafC") if tone == 0 else ("leafA", "leafB", "leafB"))


def lantern(c, s=1.0, drop=1.4):
    with at(c, scale=s):
        cyl((0, 0, -drop / 2), .05, drop, "charcoal", n=5, b=0)
        with at((0, 0, -drop)):
            lathe([(0, 0), (.62, -.32), (.66, -.42), (0, -.42)], "charcoal", n=8)
            lathe([(.0, -.4), (.46, -.42), (.52, -1.0), (.42, -1.45), (0, -1.45)], "g_warm", n=8)
            lathe([(0, -1.42), (.5, -1.42), (.46, -1.62), (0, -1.66)], "charcoal", n=8)


def grass(c, n, spread, h=(.5, 1.2)):
    for _ in range(n):
        a, d = rnd.uniform(0, 2 * pi), rnd.uniform(0, spread)
        x, y, t, k = c[0] + d * cos(a), c[1] + d * sin(a), rnd.uniform(0, 2 * pi), rnd.uniform(*h)
        for j in range(3):
            b = t + 2.1 * j
            q = [Vector((x + .16 * cos(b + 1.57), y + .16 * sin(b + 1.57), c[2])), Vector((x - .16 * cos(b + 1.57), y - .16 * sin(b + 1.57), c[2])), Vector((x + k * .5 * cos(b), y + k * .5 * sin(b), c[2] + k))]
            q = [STACK[-1] @ v for v in q]
            N = Vector((cos(b) * .3, sin(b) * .3, 1)).normalized()
            for o in (q, q[::-1]):
                TRIS.append((o, [N] * 3, "leafB" if j else "moss", None))


def bonsai():
    R, H = 26, 16
    lathe([(0, 1.4), (17, 1.4), (19.5, 1.8), (22.5, 5), (24.6, 10), (25.2, 13), (25.3, 13.4)], "glaze", n=72)
    lathe([(25.25, 13.3), (25.9, 13.6), (26.1, 14.4), (26.1, 15.6), (25.7, 16), (24.5, 16), (24.3, 15.4)], "glazeL", n=72)
    tube((0, 0, 12.4), 24.8, 25.6, .5, "brass", b=.1, n=72)
    tube((0, 0, 3.2), 20.6, 21.6, .4, "g_cyan", b=0, n=72)
    for a in range(0, 360, 60):
        with at((0, 0, 0), (0, 0, a + 20)):
            rbox((17.4, 0, 0), (5, 6, 2.2), "charcoal", 1.2, .4)
    for k in range(18):                       # brass studs and glazed ribs
        a = rad(20 * k)
        ball((24.95 * cos(a), 24.95 * sin(a), 10.2), (.5, .5, .5), "brass", n=8)
    lathe([(0, 15.95), (24.6, 15.9)], "moss", n=72)
    for x, y, r, h, m in ((-13, -9, 9.5, .9, "moss"), (-15, 9, 7, .8, "leafB"), (5, -15, 6.5, .75, "moss"), (9, 16, 6, .8, "leafB")):
        ico((x, y, 15.6), (r, r * .85, h), m, 3, .18, .7, seed=int(r * 10))
    # stepping stones from the bridge (east) to the treehouse and pond
    for k, (x, y) in enumerate(((22, 6), (18.4, 5), (15, 3.2), (11.4, 2.6), (8, 1), (4.2, .4), (.8, -1.2), (11, -2), (13, -6))):
        ico((x, y, 15.95), (1.9 + .3 * (k % 2), 1.6, .32), "stone", 2, .12, .8, (0, 0, k * 50), 50, seed=k)
    # pond
    line = [(15 + (4.6 + .9 * sin(3 * t + 1)) * cos(t), -11 + (3.6 + .7 * sin(2 * t)) * sin(t)) for t in [2 * pi * i / 22 for i in range(22)]]
    plate([(15 + (x - 15) * 1.1, -11 + (y + 11) * 1.1) for x, y in line], .3, "stoneD", (0, 0, 15.8), b=.1)
    plate(line, .1, "g_cyan", (0, 0, 16.04), b=0)
    plate([(15 + (x - 15) * .93, -11 + (y + 11) * .93) for x, y in line], .1, "teal", (0, 0, 16.09), b=0)
    for i in range(0, 22, 2):
        x, y = line[i]
        ico((15 + (x - 15) * 1.16, -11 + (y + 11) * 1.16, 16.1), (.95 + .3 * (i % 3), .8, .7), "stone" if i % 4 else "stoneD", 1, .3, 1, flat=True, seed=i)
    for x, y, r in ((13.4, -12.4, .9), (17, -10, .7), (16, -13, .55)):
        cyl((x, y, 16.24), r, .06, "leafB", n=9, b=0)
    # trunk: twisting main stem with flared roots
    stem = curve([(-10, -6, 15), (-9.4, -6.2, 19), (-12.4, -4.6, 24), (-13.5, -1.6, 29), (-10, 1.6, 33.5), (-5, 2.4, 37), (-2.4, 1.4, 41)], 5)
    n = len(stem)
    sweep(stem, [3.5 * (1 - i / (n - 1)) ** .8 + .9 for i in range(n)], "bark", 12, section=[(cos(2 * pi * i / 14) * (1 + .13 * cos(5 * 2 * pi * i / 14)), sin(2 * pi * i / 14) * (1 + .1 * sin(4 * 2 * pi * i / 14))) for i in range(14)], angle=70)
    for a, L in ((10, 8), (75, 6), (140, 8.5), (205, 7), (260, 9), (315, 6.5)):
        t = rad(a)
        sweep(curve([(-10 + cos(t) * 1.2, -6 + sin(t) * 1.2, 20), (-10 + cos(t) * 3.4, -6 + sin(t) * 3.4, 17.6), (-10 + cos(t + .15) * L * .75, -6 + sin(t + .15) * L * .75, 16.3), (-10 + cos(t + .3) * L, -6 + sin(t + .3) * L, 15.6)], 4), [1.7 - 1.5 * i / 12 for i in range(13)], "bark", 8, angle=70)
    limbs = [([(-13, -2.5, 28), (-18, -5, 30), (-22, -8, 33)], 1.5), ([(-12.6, -.4, 30.4), (-15, 6, 33), (-17, 11, 34.6)], 1.4), ([(-9.6, 1.8, 33.6), (-6, 8, 36), (-2, 13, 36.6)], 1.3),
             ([(-6, 2.4, 36.4), (1, -1, 39), (7.5, -3, 39.6)], 1.3), ([(-10.8, .8, 32.6), (-7, -6, 35.4), (-4, -12, 36.4)], 1.2), ([(-3, 1.6, 40), (-6, 1, 43.4), (-9, .5, 45)], 1.0)]
    for pts, r in limbs:
        q = curve(pts, 5)
        sweep(q, [r * (1 - .7 * i / (len(q) - 1)) for i in range(len(q))], "bark", 8, angle=70)
    for c, r, h, k, tone in (((-23, -8.6, 35.6), 8.2, 4.4, 330, 0), ((-17.6, 11.6, 37), 7.8, 4.2, 300, 1), ((-1.6, 13.6, 39), 8.4, 4.4, 330, 0), ((8.6, -3.2, 42), 9.2, 4.8, 390, 1),
                             ((-4, -12.6, 38.8), 7.8, 4.2, 300, 0), ((-9, .6, 47), 10.4, 5.4, 470, 1), ((-15.4, .5, 43.2), 6.4, 3.6, 210, 0)):
        canopy(c, r, h, k, tone)
    # treehouse on a round deck
    with at((-3.2, -1.6, 27)):
        plate(arcpts(7.6, 0, 360, 22)[:-1], .6, "woodM", b=.15)
        for a in range(8, 360, 26):
            t = rad(a)
            if 200 < a < 250:
                continue
            cyl((7.2 * cos(t), 7.2 * sin(t), 1.9), .16, 2.8, "woodD", n=7, b=0)
        for z in (3.2, 2.0):
            sweep([(7.2 * cos(rad(a)), 7.2 * sin(rad(a)), z) for a in range(-108, 201, 14)], .15, "woodL" if z > 3 else "woodD", 6)
        tube((0, 0, -.18), 7.3, 7.65, .22, "g_warm", b=0, n=24)
        with at((1.2, 1, .6), (0, 0, -24)):
            rbox((0, 0, 0), (7, 6, 5.4), "woodL", .3, .15)
            for x in (-3.5, 3.5):
                box((x, -3, 2.7), (.5, .5, 5.6), "woodD", .1), box((x, 3, 2.7), (.5, .5, 5.6), "woodD", .1)
            for s in (-1, 1):
                box((0, s * 2.3, 7.05), (9, 5.6, .5), "teal", .18, (-s * 38, 0, 0))
                box((0, s * 2.35, 6.72), (8.6, 5.2, .2), "woodD", 0, (-s * 38, 0, 0))
            for s in (-1, 1):
                plate([(-3, 5.3), (3, 5.3), (0, 7.8)], .4, "woodL", (s * 3.5 + .2, 0, 0), (90, 0, 90), 0)
            box((0, 0, 8.85), (9.2, .7, .5), "white", .15)
            for x in (-1.9, 1.9):
                rbox((x, -3.05, 1.8), (2.2, .3, 2.5), "white", .3, .1), box((x, -3.22, 3.05), (1.7, .12, 1.9), "g_warm", 0), box((x, -3.3, 3.05), (.16, .1, 1.9), "white", 0), box((x, -3.3, 3.05), (1.7, .1, .16), "white", 0)
            for s in (-1, 1):
                rbox((s * 3.5, 0, 1.6), (.3, 2.2, 2.6), "white", .1, .1), box((s * 3.68, 0, 2.9), (.12, 1.7, 2.0), "g_warm", 0)
            cyl((0, -3.2, 6.3), .8, .3, "g_warm", (90, 0, 0), 0)
        for x, y in ((6.4, -5), (-4, 7)):
            lantern((x, y, 3.2), 1, .3)
    for a, b in (((-9, -9, 16), (-5.6, -7.2, 27.4)),):              # ladder
        d = (Vector(b) - Vector(a))
        for s in (-1, 1):
            sweep([(a[0] + s * .8, a[1] - s * .4, a[2]), (b[0] + s * .8, b[1] - s * .4, b[2])], .16, "woodL", 6)
        for k in range(1, 11):
            p = Vector(a) + d * k / 11
            sweep([tuple(p + Vector((-.8, .4, 0))), tuple(p + Vector((.8, -.4, 0)))], .11, "woodD", 5)
    for p, s in (((-22, -12, 32.4), 1.5), ((-18, 8, 34), 1.4), ((2, 14, 35.6), 1.5), ((10, -6, 38), 1.6), ((6, 1, 38), 1.3), ((-2, -15, 35.4), 1.5), ((-25, -5, 32.6), 1.3)):
        lantern(p, s, 1.8)
    for x, y, r in ((19, 12, 1.8), (21, -3, 1.4), (4, 20, 2.1), (-20, -14, 1.7), (-3, -20, 1.9), (-20, 14, 1.6)):
        ico((x, y, 16), (r * 1.2, r, r * .8), "stone", 1, .35, 1, flat=True, seed=int(x + 30))
        grass((x + 1.5, y + .5, 16), 5, 1.6, (.8, 1.7))
    for x, y in ((12, 10), (0, 9), (-6, 14), (8, -18), (-14, -16), (20, 1), (0, -8)):
        grass((x, y, 16), 7, 2.6)
    for x, y, m in ((9, 13, "pink"), (10.4, 12, "noteY"), (-1, 17, "pink"), (18, 8.6, "noteB"), (2, -18, "noteY"), (3.4, -19, "pink")):
        cyl((x, y, 16.7), .07, 1.5, "leafA", n=5, b=0)
        for k in range(5):
            ball((x + .34 * cos(1.257 * k), y + .34 * sin(1.257 * k), 17.5), (.27, .27, .14), m, n=6)
        ball((x, y, 17.56), .2, "gold", n=6)
    pine((22, 9.5, 16), 6)
    return dict(ground=None, reach=6)


def railing(pts, h=3.0, glow="g_cyan", post="white", gap=4.5):
    """Slim modern railing along a path."""
    for a, b in zip(pts, pts[1:]):
        a, b = Vector(a), Vector(b)
        n = max(1, round((b - a).length / gap))
        for i in range(n + 1):
            p = a + (b - a) * i / n
            rbox(tuple(p), (.36, .36, h), post, .1, .06)
    up = Vector((0, 0, 1))
    sweep([tuple(Vector(p) + up * (h + .05)) for p in pts], 1, "charcoal", section=[(.3, .16), (-.3, .16), (-.3, -.16), (.3, -.16)], angle=20)
    sweep([tuple(Vector(p) + up * (h - .2)) for p in pts], 1, glow, section=[(.1, .06), (-.1, .06), (-.1, -.06), (.1, -.06)], angle=20)
    for z in (1.0, 1.9):
        sweep([tuple(Vector(p) + up * z) for p in pts], .07, "steel", 5)


def pcdeck():
    """Old computer lying on its side: 56 x 28 x 14. The ramp arrives at x -9 on the front edge."""
    W, D, H = 56, 28, 14
    for x in (-22, 22):
        for y in (-10, 10):
            rbox((x, y, 0), (6, 4, 1), "rubber", 1, .2)
    rbox((0, 0, .8), (W, D, H - 1.3), "cream", 2, .5)
    rbox((0, 0, H - .7), (W - 1.2, D - 1.2, .7), "gunmetal", 1.6, .15)
    for x in range(-24, 25, 8):
        box((x, 0, H + .01), (.14, D - 3, .05), "charcoal", 0)
    for y in (-7, 0, 7):
        box((0, y, H + .01), (W - 3, .14, .05), "charcoal", 0)
    rbox((0, 0, H - 1.0), (W + .1, D + .1, .24), "g_cyan", 2.05, 0)
    f = -D / 2
    rbox((8.5, f - .1, 2.2), (35, .7, 9.4), "charcoal", .8, .2)
    for k in range(2):                                             # disk drives
        with at((-1.5, f - .5, 4.2 + k * 3.9)):
            rbox((0, 0, -1.4), (11, .4, 3), "cream", .3, .12), box((-.8, -.24, .3), (8.4, .12, .4), "ink", 0), box((4.4, -.24, -.7), (1, .14, .5), "g_red" if k else "g_state", 0), rbox((-3.6, -.2, -1.0), (2.2, .3, .7), "gunmetal", .1, .08)
    for x in (10.6, 20.4):                                         # light-up fans
        with at((x, f - .45, 6.9), UPRIGHT):
            tube((0, 0, 0), 3.9, 4.4, .5, "white", b=.12, n=36), tube((0, 0, .1), 3.55, 3.95, .34, "g_cyan" if x < 15 else "g_violet", b=0, n=36)
            cyl((0, 0, .25), 1.1, .5, "white", b=.12)
            for k in range(7):
                with at((0, 0, .1), (0, 0, k * 360 / 7)):
                    plate([(.8, -.5), (3.5, -1.3), (3.6, .3), (.8, .6)], .16, "gunmetal", b=0)
    text("DISPATCH-9000", (20.5, f - .25, 11.9 + .6), 1.15, "ink")
    cyl((-23.6, f - .1, 9.4), 1.7, .6, "white", (90, 0, 0), .15), cyl((-23.6, f - .4, 9.4), 1.1, .3, "g_state", (90, 0, 0), 0)
    vent((-23.6, f, 4.6), 6, 3.4, 5)
    for s in (-1, 1):
        with at((s * W / 2, 0, 7), (0, 0, s * 90)):
            vent((0, 0, 0), 18, 7, 8)
    z = H
    railing([(-1.6, f + .8, z), (W / 2 - .9, f + .8, z), (W / 2 - .9, -f - .8, z)])
    railing([(-16.4, f + .8, z), (-W / 2 + .9, f + .8, z), (-W / 2 + .9, -f - .8, z)])
    return dict(ground=0, reach=5)


def monitor():
    """Retro monitor, 46 x 13 x 40, standing on z 0. The Studio screen is 37 x 26.6 at (0, -5.05, 21.4)."""
    rbox((0, 1, 0), (24, 12, 1.4), "charcoal", 2.5, .4), rbox((0, 1, 1.3), (20, 9.6, .3), "g_cyan", 2, 0)
    lathe([(0, 1.5), (5.4, 1.5), (4.6, 2.4), (4.4, 4), (0, 4)], "white", (0, 1.5, 0), n=28)
    with at((0, 0, 3.6)):
        with at((0, 1.4, 17.6), UPRIGHT):
            bm = rbox_bm((46, 34.4, 6), 4, 1.2, 8, 4)
            cut = rbox_bm((38.4, 28, 8), 3, 0, 8)
            bmesh.ops.translate(cut, vec=(0, .6, 3.6), verts=cut.verts)
            emit(carve(bm, [(cut, 1)]), ["cream", "charcoal"])
        with at((0, 7.6, 17.8), UPRIGHT):
            emit(rbox_bm((39, 28, 7), 4, 2.4, 6, 4), "cream")
        with at((0, -2.0, 18.2), UPRIGHT):
            emit(rbox_bm((38.2, 27.8, .3), 2.8, 0, 8), "screen")
        with at((0, -4.42, 18.2), UPRIGHT):                         # light seam round the glass
            bm = rbox_bm((39.4, 29, .3), 3.3, 0, 8)
            cut = rbox_bm((38.4, 28, 2), 2.9, 0, 8)
            bmesh.ops.translate(cut, vec=(0, 0, -.5), verts=cut.verts)
            emit(carve(bm, [(cut, 0)]), "g_cyan")
        for k, m in enumerate(("red", "yellow", "teal")):
            cyl((12 + k * 3, -4.75, 2.3), .85, .7, m, (90, 0, 0), .2)
        rbox((-14, -4.6, 1.5), (8, .3, 1.6), "charcoal", .3, .08), text("DOUBLEG", (-14, -4.8, 2.3), 1.0, "white")
        cyl((19.6, -4.7, 2.3), .45, .4, "g_state", (90, 0, 0), 0)
        for s in (-1, 1):
            with at((s * 23, .5, 20), (0, 0, s * 90)):
                vent((0, 0, 0), 3.2, 16, 9)
        for s in (-1, 1):                                          # aerials
            sweep([(s * 1.2, 5, 34), (s * 11, 4, 45.6)], [.32, .16], "chrome", 8), ball((s * 11, 4, 45.8), .75, "g_red" if s > 0 else "g_cyan")
        rbox((0, 5, 33.4), (6, 4, 1.4), "charcoal", .8, .3)
        for x, z, m, a in ((-20.6, 27, "noteY", 6), (-20.4, 21.6, "noteP", -5), (20.7, 29.6, "noteB", -7)):
            with at((x, -4.85, z), (0, a, 0)):
                box((0, 0, 0), (3.6, .14, 3.6), m, 0)
                for k in range(3):
                    box((-.2, -.09, .9 - k * .8), (2.3 - k * .4, .04, .16), "navy", 0)
    return dict(ground=0, reach=6)


def terminal():
    """Tiny workstation, 5 wide."""
    rbox((0, 0, 2.3), (5.4, 2.8, .35), "white", .5, .1)
    for s in (-1, 1):
        rbox((s * 2.1, .2, 0), (.5, 1.8, 2.4), "charcoal", .15, .1)
    rbox((0, .5, 2.6), (1.2, .8, .7), "charcoal", .2, .1)
    with at((0, .4, 3.1), (-8, 0, 0)):
        rbox((0, 0, 0), (3.8, .5, 2.6), "white", .2, .12), box((0, -.27, 1.35), (3.3, .06, 2.0), "g_cyan", 0)
        for k in range(4):
            box((-.4 + .2 * (k % 2), -.31, 1.95 - k * .4), (2.0 - .3 * k, .03, .14), "navy", 0)
    rbox((0, -.7, 2.62), (2.8, .9, .16), "charcoal", .15, .05)
    cyl((0, -3.0, 1.0), .75, .4, "orange", b=.12), cyl((0, -3.0, .45), .14, 1, "steel", n=8, b=0), cyl((0, -3, .08), .7, .16, "charcoal", b=.05)
    return dict(ground=0)


def book(w, d, h, m, title=None, z=0, x=0, y=0, a=0, glow=None, tm="gold"):
    """Closed book lying flat: spine towards -Y."""
    t = min(.55, h * .16)
    with at((x, y, z), (0, 0, a)):
        rbox((0, .1, t * .9), (w - 1.1, d - 1.0, h - t * 1.8), "paper", .15, 0, bseg=1)
        for k in range(1, max(2, int(h / .9))):
            zz = t + (h - 2 * t) * k / max(2, int(h / .9))
            for s in (-1, 1):
                box((s * (w / 2 - .54), .3, zz), (.05, d - 1.6, .07), "tan", 0)
            box((0, d / 2 - .39, zz), (w - 1.6, .05, .07), "tan", 0)
        rbox((0, 0, 0), (w, d, t), m, .3, t * .3), rbox((0, 0, h - t), (w, d, t), m, .3, t * .3)
        with at((-w / 2, -d / 2 + .25, 0), (90, 0, 90)):
            r = min(.9, h * .2)
            plate(soft([(.5, 0), (.5, h), (-.35, h), (-.35, 0)], r, 4, True), w, m, b=.12)
        for s in (-1, 1):
            box((s * (w / 2 - 1.6), -d / 2 - .08, h / 2), (.35, .3, h * .96), "gold", 0)
        if title:
            size = min(h * .52, (w - 7) / max(1, len(title)) * 1.35)
            text(title, (0, -d / 2 - .14, h / 2), size, tm, depth=.04)
        if glow:
            box((w * .32, d / 2 + .1, h * .5), (.9, 1.4, .12), glow, 0)
        rbox((w * .1, .4, h - .02), (w * .5, d * .5, .1), "gold" if tm == "gold" else "white", .3, .02)
        rbox((w * .1, .4, h + .0), (w * .5 - .6, d * .5 - .6, .12), m, .3, .02)


def pencil(c, L, r, m, rot=(0, 0, 0)):
    """Pencil along +X, starting at c."""
    with at(c, rot):
        with at((0, 0, 0), (0, 90, 0)):
            lathe([(r, 2.4), (r, L * .84)], m, n=6, angle=20)
            for z0, z1, k, q in ((0, 1.3, .98, "pink"), (1.2, 2.5, 1.06, "chrome")):
                lathe([(0, z0), (r * k * .86, z0), (r * k, z0 + .2), (r * k, z1), (0, z1)], q, n=12)
            lathe([(r * 1.0, L * .84), (r * .28, L * .955)], "tan", n=10), lathe([(r * .28, L * .955), (0, L)], "ink", n=10)


def shop():
    """Tipped-over pencil cup used as a shop, on two notebooks: 44 x 30 x 12, cup radius 12. The ramp arrives at x 10."""
    book(44, 30, 6, "violet", "HOW TO ASK NICELY", glow="g_pink")
    book(42.6, 28.8, 5.9, "teal", "EXPENSES (FICTION)", z=6.02, a=1.2, tm="white")
    z = 12
    rbox((0, 0, z - .06), (41, 27, .14), "matt", 1, .02)
    R, y0, y1, cz = 12, -5, 15, z + 11.9
    with at((-2, 0, cz), (90, 0, 0)):                              # local z runs from the back to the open front
        lathe([(0, -y1), (R - .8, -y1), (R, -y1 + .8), (R, -y0)], "glazeL", n=56)
        lathe([(R - .7, -y0), (R - .7, -y1 + 1), (0, -y1 + 1)], "warmwall", n=56, inside=True)
        for a, b in ((-y0 - 1.2, .6), (-y1 + 1.6, .4)):
            tube((0, 0, a), R - .2, R + b, 1.2, "chrome", b=.25, n=56)
        tube((0, 0, -y1 + .9), R - 1.7, R - .68, .5, "woodL", b=.12, n=56)      # skirting where the wall meets the back
        tube((0, 0, -y0 - .2), R - .75, R + .3, .5, "g_warm", b=0, n=56)
        for j in range(5):                                         # punched dots
            for k in range(26):
                a = rad((k + .5 * (j % 2)) * 360 / 26)
                if sin(a) < -.8:
                    continue
                with at((R * cos(a), R * sin(a), -y1 + 4.4 + j * 2.6), (0, 90, 0)):
                    pass
                with at((0, 0, 0), (0, 0, math.degrees(a))):
                    cyl((R - .02, 0, -y1 + 4.4 + j * 2.6), .55, .14, "navy", (0, 90, 0), 0, 8)
    with at((-2, 0, z)):
        plate([(-9.2, y0 - 2.4), (9.2, y0 - 2.4), (9.2, y1 - 1.4), (-9.2, y1 - 1.4)], .5, "woodL", (0, 0, 2.6), b=.1)
        plate([(-9.2, 0), (9.2, 0), (9.2, 2.8), (-9.2, 2.8)], .4, "woodM", (0, y0 - 2.1, 0), UPRIGHT, .05)
        for k in range(3):                                         # steps to the shop floor
            rbox((0, y0 - 5.0 + k * .95, 0), (9 - k * .4, 1.2, .95 + k * .95), "white", .25, .1), box((0, y0 - 5.62 + k * .95, .74 + k * .95), (8 - k * .4, .08, .12), "g_warm", 0)
        fl = 3.1
        for s in (-1, 1):                                          # shelves with stock
            for j in range(3):
                zz = fl + 2.6 + j * 3.1
                half = math.sqrt(max(1, 11.1 ** 2 - (zz - 11.9) ** 2))
                box((s * (half - 1.3), 5, zz), (2.6, 13, .3), "woodM", .08)
                for k in range(6):
                    y, m = -.4 + k * 2.1, rnd.choice(("red", "blue", "yellow", "teal", "pink", "violet", "green", "orange"))
                    if (j + k) % 3 == 0:
                        ball((s * (half - 1.5), y, zz + .95), .8, m, n=10)
                    elif (j + k) % 3 == 1:
                        rbox((s * (half - 1.5), y, zz + .15), (1.3, 1.4, 1.5), m, .2, .1), box((s * (half - 2.2), y, zz + .9), (.08, .8, .6), "white", 0)
                    else:
                        lathe([(0, 0), (.6, 0), (.65, 1), (.25, 1.5), (.28, 1.9), (0, 1.9)], m, (s * (half - 1.5), y, zz + .15), n=10)
        rbox((0, 7.6, fl), (9, 2.4, 3), "white", .4, .15), box((0, 6.36, fl + 1.7), (7.6, .1, .3), "g_warm", 0), rbox((0, 7.5, fl + 2.95), (9.6, 3, .35), "woodD", .3, .1)
        rbox((2.8, 7.4, fl + 3.3), (1.8, 1.4, 1.3), "charcoal", .2, .1), box((2.8, 6.66, fl + 4.05), (1.3, .08, .7), "g_state", 0)
        ball((-2.6, 7.4, fl + 4), .75, "orange"), cyl((-.4, 7.4, fl + 3.8), .4, 1, "ceramic", n=10)
        cyl((0, 13.7, 13.6), 3, .3, "white", (90, 0, 0), .1), cyl((0, 13.5, 13.6), 2.5, .2, "g_pink", (90, 0, 0), 0), text("$", (0, 13.2, 13.6), 3.4, "white")
        for x in (-4, 4):
            lantern((x, 1, 22.6), 1.7, 1.4)
        for k in range(9):                                         # striped awning
            x = -9.2 + k * 2.3
            with at((x, y0 - .6, 21.4), (24, 0, 0)):
                box((0, -2.2, 0), (2.3, 5.6, .24), "red" if k % 2 == 0 else "white", .05)
                cyl((0, -5.0, -.1), 1.15, .22, "red" if k % 2 == 0 else "white", b=.0, n=14)
        sweep([(-10.4, y0 - .4, 21.6), (10.4, y0 - .4, 21.6)], .3, "chrome", 8)
    pencil((-18.6, 12.6, z + 1.2), 24, 1.2, "yellow", (0, 0, -88)), pencil((-16.0, 13, z + 1.2), 20, 1.2, "blue", (0, 0, -91))
    pencil((19.4, 11.2, z + .9), 27, 1.15, "red", (0, -70, 166)), pencil((17.6, 14.2, z + .9), 25, 1.15, "green", (0, -66, 172))
    for x, y, a in ((16.4, -9.6, 12), (18.4, -6.4, 30)):
        rbox((x, y, z), (3.2, 3.2, 2.9), "woodL", .2, .12, (0, 0, a)), box((x, y, z + 1.45), (3.3, 3.3, .4), "woodD", .05, (0, 0, a))
    rbox((16.8, -8.4, z + 2.9), (2.6, 2.6, 2.2), "teal", .2, .12, (0, 0, 40))
    f = -14.2
    railing([(2.0, f, z), (-20.4, f, z), (-20.4, 13.4, z)], glow="g_warm"), railing([(18.4, f, z), (20.4, f, z), (20.4, 13.4, z)], glow="g_warm")
    return dict(ground=0, reach=6)


def gear(c, r, h, m, teeth=10, rot=(0, 0, 0), hole=.3):
    pts = []
    for k in range(teeth):
        for da, q in ((-.3, .82), (-.2, 1), (.2, 1), (.3, .82)):
            a = 2 * pi * (k + da) / teeth
            pts.append((r * q * cos(a), r * q * sin(a)))
    with at(c, rot):
        plate(pts, h, m, b=min(.12, h * .2), seg=1), cyl((0, 0, h * .55), r * hole, h * 1.25, "charcoal", b=.05)


def drawer():
    """Open desk drawer used as a workshop: 38 (x) x 56 (y), floor 4 high. The ramp arrives from -X at y 8."""
    W, D, F = 38, 56, 4
    slab((0, 0, 0), (W, D, F), "wood", .3, grain=1)
    slab((W / 2 - 1, 0, F - .2), (2, D, 10.2), "wood", .35, grain=1)
    slab((-.6, -D / 2 + 1, F - .2), (W - 1.4, 2, 5.4), "wood", .35, grain=0)
    slab((0, D / 2 - .6, 0), (W + 3, 2.8, 13.6), "wood", .5, grain=0)          # drawer front with handle, facing north
    slab((0, D / 2 + .9, 2.2), (W - 3, .5, 9.2), "woodk", .2, grain=0)
    sweep(soft([(-6, D / 2 + 1.0, 7.2), (-6, D / 2 + 3.4, 7.2), (6, D / 2 + 3.4, 7.2), (6, D / 2 + 1.0, 7.2)], 1.4, 5), .75, "brass", 12)
    for s in (-1, 1):
        cyl((s * 6, D / 2 + 1.3, 7.2), 1.5, .5, "brass", (90, 0, 0), .15)
    box((-W / 2 - .06, 0, F - .5), (.12, D - 6, .24), "g_warm", 0)
    rbox((-3, 0, F - .04), (26, 46, .12), "matt", 2, .03)
    for a in ((-15.6, 22.6), (9.6, 22.6), (9.6, -22.6), (-15.6, -22.6)):
        pass
    for x0, x1, y0, y1 in ((-15.4, 9.4, 22.2, 22.5), (-15.4, 9.4, -22.5, -22.2), (9.1, 9.4, -22.2, 22.2)):
        box(((x0 + x1) / 2, (y0 + y1) / 2, F + .1), (x1 - x0, y1 - y0, .06), "g_warm", 0)
    z = F
    # long bench on the back wall
    rbox((14.4, -4, z), (6, 34, 3), "charcoal", .4, .15), rbox((14.2, -4, z + 2.95), (7, 35, .5), "woodL", .3, .15)
    for y in range(-18, 12, 6):
        rbox((11.3, y, z + .5), (.3, 5, 2), "gunmetal", .2, .08), box((11.1, y, z + 1.9), (.12, 2, .22), "chrome", 0)
    # tool wall
    rbox((17.8, -4, z + 4.4), (.4, 32, 5.2), "charcoal", .3, .08)
    for k, (y, m) in enumerate(((-16, "red"), (-12.6, "yellow"), (-9.4, "blue"), (4.4, "orange"), (7.6, "green"))):
        with at((17.4, y, z + 6.8), (0, 0, -90)):
            if k % 2:
                rbox((0, 0, -2), (.55, .4, 2.4), m, .15, .1), box((0, 0, 1.0), (.26, .2, 1.6), "chrome", 0)
            else:
                rbox((0, 0, -2), (.5, .4, 3.4), m, .15, .1), rbox((0, 0, 1.2), (2.2, .6, .9), "steel", .15, .12)
    for y, m, a in ((-4.6, "noteY", 5), (.2, "noteP", -4)):                     # wrench and gear notes above the rim
        with at((16.9, y, z + 9.2), (0, 0, -90)):
            with at((0, 0, 0), (0, a, 0)):
                box((0, 0, 0), (4.4, .16, 4.4), m, 0)
                if m == "noteY":
                    with at((0, -.1, 0), (0, 40, 0)):
                        box((0, 0, 0), (.6, .1, 2.4), "navy", 0)
                        for s in (-1, 1):
                            tube((0, .05, s * 1.35), .3, .75, .1, "navy", (90, 0, 0), 0, 10)
                else:
                    gear((0, -.05, 0), 1.45, .1, "navy", 8, UPRIGHT)
    # bench machines: printer, vice, toolbox, robot arm
    with at((14.2, -16, z + 3.45), (0, 0, -90)):
        rbox((0, 0, 0), (5, 4.6, .8), "white", .5, .15), rbox((0, 0, 4.6), (5, 4.6, .8), "white", .5, .15)
        for x in (-2, 2):
            for y in (-1.8, 1.8):
                cyl((x, y, 2.7), .2, 4, "chrome", n=8, b=0)
        rbox((0, 0, .8), (3.4, 3.2, .2), "g_cyan", .3, 0), rbox((.4, 0, 3.4), (1.2, 1, 1.0), "charcoal", .2, .1), lathe([(0, 0), (.3, .5), (.3, .8), (0, .8)], "copper", (.4, 0, 2.7), n=8)
        gear((0, 0, 1.0), 1.2, .7, "orange", 9)
    rbox((14, -8, z + 3.45), (3.4, 5.6, 2.6), "red", .4, .2), rbox((14, -8, z + 6.0), (3.0, 5.2, .5), "darkred", .3, .15), sweep(soft([(14, -9.8, z + 6.3), (14, -9.8, z + 7.7), (14, -6.2, z + 7.7), (14, -6.2, z + 6.3)], .5, 3), .22, "chrome", 8)
    for y in (-9.6, -6.4):
        rbox((12.25, y, z + 5.1), (.3, .8, .9), "chrome", .1, .08)
    with at((14, 7, z + 3.45)):
        cyl((0, 0, .4), 1.7, .8, "charcoal"), cyl((0, 0, 1.2), 1.1, 1.2, "white"), ball((0, 0, 2.2), .95, "orange")
        sweep([(0, 0, 2.2), (-1.6, .6, 5)], [.6, .48], "white", 10), ball((-1.6, .6, 5), .75, "orange"), sweep([(-1.6, .6, 5), (-4.6, 0, 4.2)], [.48, .34], "white", 10), ball((-4.6, 0, 4.2), .5, "charcoal")
        for s in (-1, 1):
            sweep([(-4.7, s * .2, 4.1), (-5.3, s * .6, 3.4), (-5.2, s * .2, 2.7)], [.17, .15, .08], "chrome", 6)
        tube((-1.6, 1.36, 5), .3, .55, .1, "g_cyan", (90, 0, 0), 0, 12)
    # hologram table, centre
    with at((-3, 1, z)):
        lathe([(0, 0), (4.4, 0), (4.6, .4), (3.4, .9), (2.6, 2.4), (3.6, 3.0), (4.8, 3.2), (4.9, 3.6), (0, 3.6)], "white", n=36)
        tube((0, 0, 3.55), 3.5, 4.1, .14, "g_cyan", b=0, n=36), tube((0, 0, 1.5), 2.9, 3.2, .2, "g_cyan", b=0, n=28), cyl((0, 0, 3.66), 2.6, .14, "ink", b=0, n=28)
        for a in range(0, 360, 60):
            with at((0, 0, 0), (0, 0, a)):
                rbox((4.5, 0, 0), (.9, 1.2, 1.8), "charcoal", .2, .12)
    # gear press in the north corner
    with at((-8, 20, z)):
        rbox((0, 0, 0), (10, 6, 1.2), "gunmetal", .5, .2), rbox((0, 1.6, 1.1), (9, 2.2, 6), "teal", .5, .25), rbox((0, 1.4, 7), (9.6, 3, .8), "charcoal", .4, .2)
        gear((-2.2, .5, 4.6), 2.1, .5, "brass", 12, UPRIGHT), gear((1.35, .5, 3.5), 1.7, .5, "copper", 10, UPRIGHT), gear((2.9, .5, 6), 1.2, .5, "steel", 9, UPRIGHT)
        cyl((3.7, 0, 1.9), .8, 1.6, "g_warm", n=14), rbox((-3.4, -1.7, 1.1), (2, 1.6, 1.8), "yellow", .3, .15)
        sweep(curve([(4.2, 1.6, 7.4), (5.6, 1.4, 9.2), (7.4, 1.6, 7), (7.6, 1.6, 1)], 5), .35, "copper", 8)
    # crates, stool, barrel
    for x, y, a, s, m in ((-12, -19, 10, 3.6, "woodL"), (-7.8, -20, -14, 3.0, "woodL"), (-10.6, -19.4, 30, 2.6, "teal")):
        zz = z + (3.6 if m == "teal" else 0)
        rbox((x, y, zz), (s, s, s), m, .2, .12, (0, 0, a)), box((x, y, zz + s / 2), (s + .1, s + .1, .5), "woodD" if m != "teal" else "white", .05, (0, 0, a))
    for x, y in ((2, -17), (4.6, -19.6)):
        cyl((x, y, z + 1.9), 1.5, 3.8, "glazeL", b=.25), tube((x, y, z + .8), 1.45, 1.62, .3, "chrome", b=.05, n=18), tube((x, y, z + 2.7), 1.45, 1.62, .3, "chrome", b=.05, n=18)
    for y in (-6, 4):
        cyl((8, y, z + 1.9), 1.0, .4, "orange", b=.12), cyl((8, y, z + .9), .18, 1.8, "steel", n=8, b=0), cyl((8, y, z + .1), .9, .2, "charcoal", b=.05)
    return dict(ground=0, reach=6)


def deckbridge(L, w, kind):
    """Straight walkway: runs along Y from -L/2 to L/2, top surface at z 0."""
    if kind == "ruler":
        box((0, 0, -.5), (w, L, 1), "gold", .12), box((0, 0, -.02), (w - 1.8, L, .1), "yellow", 0)
        for k in range(int(L * 1.6)):
            y = -L / 2 + .4 + k / 1.6
            n = 2.9 if k % 10 == 0 else 2.1 if k % 5 == 0 else 1.3
            box((-w / 2 + .9 + n / 2, y, .05), (n, .12, .03), "ink", 0)
            if k % 10 == 0 and k:
                text(str(k // 10), (-w / 2 + 4.9, y, .06), 1.5, "ink", (0, 0, 90), .02)
        for s in (-1, 1):
            box((s * (w / 2 - .06), 0, -.5), (.24, L, .3), "g_warm", 0)
    elif kind == "steel":
        box((0, 0, -.5), (w, L, 1), "steel", .15), box((0, 0, 0), (w - 1.2, L, .06), "gunmetal", 0)
        for k in range(int(L / 1.5)):
            box((0, -L / 2 + 1 + k * 1.5, .05), (w - 2.4, .3, .06), "steel", 0)
        for s in (-1, 1):
            box((s * (w / 2 - .06), 0, -.5), (.24, L, .3), "g_cyan", 0)
    else:                                                          # overlapping sticky notes on a white tray
        box((0, 0, -.62), (w, L, .9), "white", .2)
        n = max(3, round(L / 7))
        for k in range(n):
            y = -L / 2 + L * (k + .5) / n
            with at((rnd.uniform(-.3, .3), y, -.12 + .04 * (k % 2)), (0, 0, rnd.uniform(-4, 4))):
                box((0, 0, 0), (w - 2.2, L / n + .7, .16), ("noteP", "noteY", "noteB")[k % 3], 0)
                for j in range(2):
                    for s in (-1, 1):                              # arrows
                        box((s * .9, -.8 + j * 1.5, .1), (2.3, .34, .04), "white", 0, (0, 0, -s * 35))
        for s in (-1, 1):
            box((s * (w / 2 - .06), 0, -.62), (.24, L, .28), "g_pink", 0)
    for s in (-1, 1):                                              # paperclip railings
        n = max(2, round(L / 7.5))
        for k in range(n):
            y = -L / 2 + L * (k + .5) / n
            with at((s * (w / 2 - .5), y, 0), (90, 0, 90)):
                a, h = L / n * .43, 3.1
                loop = [(-a, 0), (-a, h - .9)] + arcpts(.9, 180, 90, 4, (-a + .9, h - .9)) + arcpts(.9, 90, 0, 4, (a - .9, h - .9)) + [(a, .9)] + arcpts(.7, 0, -90, 3, (a - .7, 1.2)) + arcpts(.7, -90, -180, 3, (-a + 1.6, 1.2)) + [(-a + .9, h - 1.7)] + arcpts(.5, 180, 90, 3, (-a + 1.4, h - 1.4)) + [(a - 1.8, h - .9)]
                sweep([(x, z, 0) for x, z in loop], .16, "chrome" if kind != "notes" else "lilac", 7)
    return dict(ground=None, reach=3)


def ruler_bridge():
    return deckbridge(36.7, 12, "ruler")


def monitor_ramp():
    return deckbridge(35.6, 14, "steel")


def shop_ramp():
    return deckbridge(36.3, 14, "notes")


def drawer_ramp():
    return deckbridge(42.8, 12, "notes")


def fx_gears():
    """Two meshed gears, shown as a hologram over the workshop table. Centred on the origin."""
    gear((-.9, 0, 0), 2.2, .5, "steel", 10, UPRIGHT), gear((2.35, 0, 1.2), 1.45, .5, "steel", 8, (90, 22, 0))
    return dict(ground=None)


MODELS = {"FxGears": fx_gears, "Bonsai": bonsai, "PcDeck": pcdeck, "Monitor": monitor, "Terminal": terminal, "PencilShop": shop, "Drawer": drawer,
          "RulerBridge": ruler_bridge, "MonitorRamp": monitor_ramp, "ShopRamp": shop_ramp, "DrawerRamp": drawer_ramp}
if __name__ == "__main__":
    run(MODELS)
