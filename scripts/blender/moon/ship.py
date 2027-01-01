"""The freight rocket, the lander and the rover."""
from moonkit import *  # noqa: F403


def hazard(x0, x1, y, z, h, n, flip=False):
    """Yellow and black stripes on a small upright band that looks to the front."""
    step = (x1 - x0) / n
    lean = h * (.9 if not flip else -.9)
    face([(x0, y, z), (x1, y, z), (x1, y, z + h), (x0, y, z + h)], INK)
    for i in range(n):
        a = x0 + i * step
        pts = [(a, z), (a + step * .5, z), (a + step * .5 + lean * .5, z + h), (a + lean * .5, z + h)]
        face([(max(x0, min(x1, x)), y - .02, zz) for x, zz in pts], YELM)


def flatstripes(x0, x1, y0, y1, z, n):
    """The same on the floor."""
    step = (x1 - x0) / n
    face([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], INK)
    for i in range(n):
        a = x0 + i * step
        d = (y1 - y0) * .6
        face([(max(x0, min(x1, x)), y, z + .02) for x, y in ((a, y0), (a + step * .5, y0), (a + step * .5 + d, y1), (a + d, y1))], YELM)


def cargo(c, size, m, strap=ORANGE, turn=0):
    """A case with two straps, simple because it stands in the back."""
    w, d, h = size
    with at(c, (0, 0, turn)):
        plank((0, 0, h / 2), (w, d, h), m, .12)
        for x in (-w * .27, w * .27):
            plank((x, 0, h / 2 + .02), (.34, d + .12, h + .1), strap, .05)
            plank((x, -d / 2 - .1, h * .55), (.5, .16, .42), IRONS, 0)
        for x in SIDES:
            for z in (.18, h - .18):
                plank((x * (w / 2 - .12), -d / 2 + .1, z), (.36, .4, .4), DARKL, 0)


BODY = [(9.6, 1.6), (10.3, 2.4), (10.5, 4.2), (10.55, 6.5), (10.5, 9.0), (10.4, 12.2), (10.25, 13.4), (10.25, 15.0), (10.15, 20.0), (9.95, 25.0), (9.55, 30.0),
        (9.4, 31.8), (9.2, 33.4), (8.5, 38.0), (7.6, 42.0), (6.55, 45.5), (5.45, 48.5)]
HOLD = 36.
ANGLES = [-HOLD + i * 12 for i in range(1, 6)]                # above the hold
ANGLES = [-HOLD] + ANGLES + [HOLD] + [HOLD + i * (360 - 2 * HOLD) / 26 for i in range(1, 26)]


def width_at(z):
    for (a, p), (b, q) in zip(BODY, BODY[1:]):
        if p <= z <= q:
            return a + (b - a) * (z - p) / (q - p)
    return BODY[0][0] if z < BODY[0][1] else BODY[-1][0]


def lean_at(z):
    a, b = width_at(max(1.7, z - 1)), width_at(min(48.4, z + 1))
    return math.degrees(math.atan2(a - b, 2.))


def hull():
    orange = {6, 10, 11}
    rows = [ringat(r, z, ANGLES) for r, z in BODY]
    grid(rows, lambda i, j: ORANGE if i in orange else DARK if i == 0 else CREAM, 34, True, skip=lambda i, j: i < 5 and j < 6)
    lathe([(6.9, 1.45), (9.0, 1.4), (9.7, 1.65)], DARK, n=22, inside=True, arc=230, start=-25)
    # raised collars under and over the orange bands, and the seams of the panels
    for z, r_ in ((13.25, .3), (15.1, .3), (30.0, .28), (33.4, .28)):
        lathe([(width_at(z) - .05, z - r_), (width_at(z) + .3, z - r_ * .6), (width_at(z) + .3, z + r_ * .6), (width_at(z) - .05, z + r_)], IRONSD if z < 20 else CREAMD, n=32, angle=50)
    for z in (20.2, 25.2, 38.0, 42.2):
        lathe([(width_at(z) + .02, z - .11), (width_at(z) + .09, z), (width_at(z) + .02, z + .11)], CREAMD, n=32, angle=80)
    for i in range(12):
        a = 15 + i * 30
        for z0, z1 in ((15.4, 20.1), (20.4, 25.1), (25.4, 29.8), (33.8, 37.8), (38.2, 42.1), (42.4, 48.0)):
            if (i + round(z0)) % 2 == 0 and z0 > 33 or abs((a + 180) % 360 - 180) < 40 and z0 < 26 or (z0 > 42 and i % 2):
                continue
            p, q = [ringat(width_at(z) + .03, z, (a,))[0] for z in (z0, z1)]
            sweep([p, q], .1, CREAMD, 3, caps=False)
    for z, n in ((16.0, 24), (29.2, 24), (34.4, 20), (12.6, 24), (47.2, 12)):
        for i in range(n):
            a = 360 * (i + .5) / n
            if z < 13 and abs((a + 180) % 360 - 180) < 40:
                continue
            with around(a, width_at(z), z, lean_at(z)):
                stud(0, -.02, 0, .24, IRONSD)
    # the nose
    lathe([(5.4, 48.4), (5.75, 48.5), (5.75, 49.3), (5.3, 49.5)], IRONSD, n=28, angle=40)
    lathe([(5.35, 49.4), (4.75, 51.2), (3.75, 53.2), (2.5, 55.0), (1.2, 56.2)], ORANGE, n=28, angle=40)
    lathe([(1.3, 55.9), (1.5, 56.2), (1.5, 56.7), (1.0, 57.1), (.55, 57.3), (.5, 58.2), (.75, 58.3), (.75, 58.5), (0, 58.55)], DARKL, n=14, angle=35)
    lathe([(.62, 58.5), (.72, 59.1), (.5, 59.7), (0, 60.0)], "g_red", n=12, angle=80)
    for i in range(10):
        with around(i * 36 + 18, 5.03, 50.4, 20):
            stud(0, -.02, 0, .22, IRONSD)


def patches():
    """Panels that stand out, hatches, lamps and cables."""
    for a, z, w, h, m in ((58, 22.6, 4.2, 3.4, CREAMD), (-62, 18.0, 3.4, 3.0, CREAML), (118, 27.4, 3.6, 2.8, CREAMD), (-128, 22.8, 4.4, 3.4, CREAML), (160, 18, 4.6, 3.6, CREAMD), (-30, 35.8, 2.6, 2.4, CREAML), (100, 36, 2.8, 2.6, CREAMD), (-150, 36.2, 2.6, 2.4, CREAMD)):
        with around(a, width_at(z), z, lean_at(z)):
            rows = [[(x, .12 + (abs(x) / (w / 2)) ** 2 * (w * w / 8 / width_at(z)), zz) for x in between(-w / 2, w / 2, 4)] for zz in (-h / 2, h / 2)]
            grid([[(x, y - .3, zz) for x, y, zz in r] for r in rows], m)
            for r in (0, 1):
                lo, hi = [(x, y - .3, zz) for x, y, zz in rows[r]], [(x, y + .15, zz) for x, y, zz in rows[r]]
                grid([hi, lo] if r == 0 else [lo, hi], m)
            for s in SIDES:
                j = 0 if s < 0 else 4
                q = [(rows[0][j][0], rows[0][j][1] - .3, -h / 2), (rows[0][j][0], rows[0][j][1] + .15, -h / 2), (rows[0][j][0], rows[0][j][1] + .15, h / 2), (rows[0][j][0], rows[0][j][1] - .3, h / 2)]
                face(q if s > 0 else q[::-1], m)
            for sx in SIDES:
                for sz in SIDES:
                    stud(sx * (w / 2 - .3), rows[0][0][1] * .8 - .28, sz * (h / 2 - .3), .16, IRONSD)
    # round windows: two in front, one on each side, one behind
    for a, z, r in ((0, 24.0, 2.5), (0, 37.6, 2.2), (90, 27.4, 1.5), (-90, 27.4, 1.5), (180, 26.0, 1.9), (62, 40.0, 1.0), (-62, 40.0, 1.0)):
        with around(a, width_at(z) - .1, z, lean_at(z)):
            porthole(r, bolts=8 if r > 1.4 else 6, n=18 if r > 1.4 else 12, deep=.7)
            if r > 1.4:
                face([(-r * .55, -.36, r * .1), (-r * .25, -.36, r * .02), (r * .25, -.36, r * .62), (-r * .02, -.36, r * .74)], "mpaneL:shiny")
    # a round service hatch behind
    with around(180, width_at(8), 8):
        rbox((0, 0, -3.2), (5.2, 1.2, 6.4), DARKL, .4, .2, seg=3, bseg=1)
        rbox((0, -.35, -2.8), (4.4, 1.1, 5.6), ORANGE, .4, .2, seg=3, bseg=1)
        with at((0, -.9, .4)):
            handwheel(1.15, .15)
        for x in SIDES:
            for z in (-2.2, 2.0):
                stud(x * 1.8, -.92, z, .2)
    # ladder up the left side
    for s in SIDES:
        pts = [Vector(ringat(width_at(z) + .75, z, (-64,))[0]) + Vector((cos(rad(-64)), sin(rad(-64)), 0)) * s * .95 for z in (16.4, 20, 25, 30, 34)]
        sweep(pts, .17, IRONSD, 5)
    for i in range(11):
        z = 17.2 + i * 1.6
        p = Vector(ringat(width_at(z) + .75, z, (-64,))[0])
        w = Vector((cos(rad(-64)), sin(rad(-64)), 0)) * .95
        sweep([p - w, p + w], .13, IRONSD, 4)
    # little lamps along the collar
    for a in (-48, 48, 135, -135):
        with around(a, 10.4, 12.2):
            plank((0, -.1, 0), (1.5, .5, .7), DARK, .1)
            plank((0, -.32, 0), (1.1, .2, .36), "g_warm", 0)


def hold():
    """The open hold stands on the ground, so that people walk straight in."""
    floor, top, back = .3, 11.6, 4.6
    plank((0, -2.3, floor / 2), (12.4, 14, floor), DARKL, 0)
    for i in range(6):
        plank((0, -8.2 + i * 2.35, floor + .02), (11.8, .16, .08), DARK, 0)
    for s in SIDES:
        x = s * 6.05
        q = [(x, -8.3, 0), (x, back, 0), (x, back, top), (x, -8.3, top)]
        face(q if s < 0 else q[::-1], "mwarm:coat")
        for y in (-6.6, -3.2, .2, 3.4):
            plank((s * 5.9, y, top / 2), (.35, .55, top), ORANGE, .08)
        plank((s * 5.85, -1.6, 4.0), (.3, 12, .5), DARKL, 0)
        plank((s * 5.86, -1.6, 8.6), (.26, 11, .4), "g_warm", 0)
    face([(-6.1, back, 0), (6.1, back, 0), (6.1, back, top), (-6.1, back, top)], "mwarm:coat")
    face([(-6.1, -8.4, top), (-6.1, back, top), (6.1, back, top), (6.1, -8.4, top)], DARKL)
    for x in (-4.0, 0, 4.0):
        plank((x, back - .12, top / 2), (.5, .3, top), ORANGE, .08)
    for y in (-5.2, -.4):
        plank((0, y, top - .16), (5.4, 1.5, .3), DARK, .08)
        plank((0, y, top - .34), (4.8, 1.0, .12), "g_warm", 0)
    cargo((-3.7, 3.0, floor), (3.6, 2.6, 2.7), YELM)
    cargo((0, 3.2, floor), (3.2, 2.4, 2.3), YELM, turn=2)
    cargo((3.8, 3.0, floor), (3.5, 2.6, 2.9), YELM, turn=-3)
    cargo((-3.3, 3.1, floor + 2.7), (3.0, 2.2, 2.1), YELM, turn=5)
    cargo((3.6, 3.2, floor + 2.9), (2.7, 2.0, 1.8), BLUEM, turn=-6)
    # the frame of the opening
    for s in SIDES:
        plank((s * 6.55, -8.75, 6.0), (1.3, 1.9, 12.0), ORANGE, .28)
        plank((s * 7.0, -8.35, 6.1), (1.4, 1.6, 12.6), DARK, .2)
        for z in (1.4, 4.4, 7.4, 10.4):
            stud(s * 6.55, -9.7, z, .27)
        tubeline([(s * 7.4, -9.0, 1.2), (s * 7.4, -9.6, 1.6), (s * 7.4, -9.6, 4.2), (s * 7.4, -9.0, 4.6)], .14, BRASSM, 5, .3, 1)
    plank((0, -8.95, 12.15), (14.4, 2.2, 1.3), ORANGE, .3)
    plank((0, -8.6, 12.95), (15.0, 2.0, .6), DARK, .2)
    for s in SIDES:                                         # rounded corners
        with at((s * 5.95, -8.75, 11.6), (0, 0, 0)):
            kit.plate([(0, 0), (0, -1.7), (-s * .5, -.7), (-s * 1.7, 0)] if s < 0 else [(0, 0), (-1.7, 0), (-.5, -.7), (0, -1.7)], 1.7, ORANGE, (0, .85, 0), (90, 0, 0), 0)
    hazard(-4.4, 4.4, -10.08, 11.8, .7, 7)
    for x in (-5.4, 5.4):
        stud(x, -10.06, 12.15, .3)
    # the ramp lies flat on the ground
    plank((0, -13.3, .17), (12.0, 7.8, .34), DARK, .12)
    plank((0, -9.3, .3), (12.0, .7, .5), IRONSD, .12)
    for i in range(6):
        plank((0, -10.4 - i * 1.0, .38), (9.6, .3, .1), DARKL, 0)
    for s in SIDES:
        plank((s * 5.5, -13.2, .42), (.7, 7.5, .22), IRONSD, .06)
    flatstripes(-5.0, 5.0, -17.0, -16.1, .36, 8)


def booster(sx):
    with at((sx * 10.95, .8, 0)):
        lathe([(1.35, 3.4), (1.95, 3.7), (2.0, 5.0), (2.0, 16.0), (2.0, 18.0), (2.0, 20.0), (1.9, 20.6)], [DARKL, CREAM, CREAM, CREAM, ORANGE, CREAMD], n=16, angle=35)
        lathe([(2.12, 20.4), (2.12, 20.9), (1.9, 21.0)], IRONSD, n=16, angle=35)
        lathe([(1.88, 20.9), (1.5, 22.6), (.8, 24.2), (.42, 24.7)], ORANGE, n=16, angle=45)
        lathe([(.5, 24.6), (.5, 25.1), (.2, 25.4), (.16, 26.4), (0, 26.5)], DARKL, n=8, angle=40)
        for z in (5.2, 15.6):
            lathe([(2.0, z), (2.14, z + .1), (2.14, z + .5), (2.0, z + .6)], IRONSD, n=16, angle=35)
        for i in range(8):
            with around(i * 45, 2.0, 17):
                stud(0, 0, 0, .18, IRONSD)
        # the bell of its engine
        lathe([(1.1, 3.6), (1.0, 3.0), (1.25, 2.3), (1.75, 1.3), (1.95, .7), (1.8, .65)], IRONSD, n=14, angle=50)
        lathe([(1.8, .65), (1.2, 1.9), (0, 2.4)], INK, n=14, inside=True)
        for z in (6.8, 13.6):
            plank((-sx * 1.6, 0, z), (2.2, 1.3, 1.0), DARK, .15)


def fin(a):
    """A leg: a thick fin that leans outwards, with an orange edge and a round foot."""
    with at((0, 0, 0), (0, 0, a)):
        side = [(-9.2, 13.6), (-10.6, 13.0), (-13.3, 8.6), (-15.4, 3.4), (-15.5, 1.6), (-13.6, 1.6), (-12.2, 4.6), (-10.4, 6.6), (-9.6, 6.8)]
        pts = [(y, z) for y, z in side]
        with at((0, 0, 0), (90, 0, 90)):
            kit.plate(pts, 1.8, CREAM, (0, 0, -.9), (0, 0, 0), .22, 1)
        edge = [(-10.7, 13.2), (-13.45, 8.7), (-15.6, 3.4), (-15.7, 1.7)]
        for (y0, z0), (y1, z1) in zip(edge, edge[1:]):
            chunk((0, y0 - .05, z0), (0, y1 - .05, z1), 1.15, ORANGE, .15)
        for s in SIDES:
            with at((s * .92, 0, 0), (0, 0, 90 * s)):
                for y, z in ((10.7, 11.2), (12.6, 7.8), (14.3, 3.6)):
                    stud(-s * y, 0, z, .24, IRONSD)
        for y, z, y1, z1 in ((-9.4, 3.4, -13.9, 2.4),):
            cylb((0, y, z), (0, y1, z1), .38, IRONSD, 8, .06)
        lathe([(0, 1.9), (.95, 1.9), (1.15, 1.5), (1.15, 1.0), (1.9, .8), (2.3, .5), (2.3, .1), (1.9, 0), (0, 0)][::-1], DARKL, (0, -14.7, 0), n=14, angle=40)
        for i in range(6):
            with at((0, -14.7, 0)):
                with around(i * 60, 1.6, .85, 90):
                    stud(0, 0, 0, .2)


def freightrocket():
    """The paint of the rocket is more worn than that of the base, so its colours get a finish of their own while it is built."""
    names = ("CREAM", "CREAMD", "CREAML", "ORANGE", "ORANGED")
    before = {n: globals()[n] for n in names}
    globals().update({n: v.replace(":chip", ":flown") for n, v in before.items()})
    try:
        rocket()
    finally:
        globals().update(before)


def streaks():
    """Rust that ran down from the seams and windows."""
    q = kit.random.Random(31)
    for z0 in (20.0, 27.0, 33.0, 13.6, 24.0):
        for i in range(7):
            a, l, w = q.uniform(-170, 170), q.uniform(1.0, 2.9), q.uniform(.12, .3)
            if z0 < 15 and abs(a) < 45:
                continue
            p0, p1 = ringat(width_at(z0) + .05, z0, (a - w * 2, a + w * 2)), ringat(width_at(z0 - l) + .05, z0 - l, (a,))
            face([p0[0], p1[0], p0[1]], "mtanD:flown" if i % 2 else "mwarmD:flown")


def rocket():
    hull()
    streaks()
    patches()
    hold()
    for s in SIDES:
        booster(s)
    for a in (45, 135, -135, -45):
        fin(a)
    for x, y in ((-4.2, 7.4), (4.2, 7.4), (0, 8.2)):       # bells under the back
        lathe([(1.0, 1.7), (1.0, 1.5), (1.5, .9), (1.8, .3), (1.6, .2)], IRONSD, (x, y, 0), n=12, angle=50)
    # cables from the collar down behind
    for a in (112, -112):
        pts = [ringat(width_at(z) + .25, z, (a + d,))[0] for z, d in ((13.2, 0), (10.5, 2), (7.5, -3), (4.5, 1), (2.2, 0))]
        sweep(curve(pts, 3), .24, "mrubber:rubber", 5)


# The lander --------------------------------------------------------------------------------------------------

def octo(r, z, n=8, c=0.):
    return [(r * cos(2 * pi * (i + .5) / n + c), r * sin(2 * pi * (i + .5) / n + c), z) for i in range(n)]


def lunarlander():
    # gold stage: an eight sided barrel in crinkled foil
    def ring32(r, z):
        p = octo(r, z)
        return [tuple(Vector(a).lerp(Vector(b), t / 3)) for a, b in zip(p, p[1:] + p[:1]) for t in range(3)]
    foil([ring32(5.3, 3.3), ring32(6.3, 3.75), ring32(6.5, 4.6), ring32(6.55, 5.5), ring32(6.55, 6.4), ring32(6.4, 7.2), ring32(6.1, 7.9)], dent=.2, seed=5)
    face(octo(5.3, 3.3)[::-1], DARK)
    lathe([(6.2, 7.75), (6.5, 7.9), (6.5, 8.35), (6.1, 8.5)], IRONSD, n=24, angle=40)
    lathe([(5.9, 3.0), (6.2, 3.2), (6.2, 3.6), (5.5, 3.8)], DARKL, n=16, angle=40)
    lathe([(1.2, 3.4), (1.0, 2.9), (1.6, 2.0), (2.1, 1.2), (1.9, 1.1)], IRONSD, n=16, angle=50)
    lathe([(1.9, 1.1), (1.0, 2.6), (0, 2.8)], INK, n=16, inside=True)
    # the cabin
    prof = [(6.05, 8.4), (6.0, 9.8), (5.6, 11.6), (4.85, 13.2), (3.8, 14.5), (3.2, 15.0)]
    ang = [i * 15 for i in range(24)]
    grid([ringat(r, z, ang) for r, z in prof], CREAM, 40, True)
    for z, r in ((9.85, 6.02), (11.65, 5.62), (13.25, 4.87)):
        lathe([(r, z - .1), (r + .09, z), (r - .02, z + .1)], CREAMD, n=24, angle=80)
    for i in range(8):
        for (r0, z0), (r1, z1) in zip(prof[:4], prof[1:5]):
            if i % 8 != 0:
                sweep([ringat(r0 + .03, z0, (i * 45,))[0], ringat(r1 + .03, z1, (i * 45,))[0]], .09, CREAMD, 3, caps=False)
    for i in range(16):
        with around(i * 22.5 + 11, 6.05, 8.95):
            stud(0, 0, 0, .17, IRONSD)
    lathe([(3.3, 14.8), (3.65, 14.95), (3.65, 15.35), (3.2, 15.5)], IRONSD, n=20, angle=40)
    lathe([(3.25, 15.4), (2.5, 16.05), (1.2, 16.5), (.7, 16.6)], ORANGE, n=20, angle=45)
    lathe([(.8, 16.5), (.8, 16.8), (.25, 16.95), (.2, 17.4), (0, 17.45)], DARKL, n=8, angle=40)
    lathe([(.24, 17.35), (.3, 17.65), (0, 18.0)], "g_warm", n=8, angle=80)
    # door with a warm room behind it, looking to the front
    with around(0, 5.95, 0, 0):
        rbox((0, .5, 7.35), (4.9, 1.9, 5.1), BRASSM, .9, .15, seg=3, bseg=1)
        rbox((0, .28, 7.6), (4.1, 1.8, 4.5), ORANGED, .7, .1, seg=3, bseg=1)
        plank((0, -.66, 9.0), (2.9, .12, 2.2), "mwarm:coat", 0)
        for x in (-.72, .72):
            for z in (10.15, 11.2):
                plank((x, -.68, z), (1.1, .08, .85), "g_warm", 0)
        plank((0, -.7, 9.0), (2.0, .1, 1.3), ORANGE, .04)
        for x in SIDES:
            for z in (8.1, 11.6):
                stud(x * 2.25, -.46, z, .15)
        plank((0, -.9, 7.55), (3.8, 1.6, .3), DARKL, .08)
    with around(38, 5.25, 12.3, 24):
        porthole(1.05, bolts=6, n=14, deep=.5)
    with around(-90, 5.6, 11.5, 14):
        porthole(1.0, bolts=6, n=14, deep=.5)
    with around(150, 5.5, 11.8, 18):
        rbox((0, .2, -1.2), (2.8, .9, 2.4), CREAMD, .3, .12, seg=2, bseg=1)
    # ladder from the door to the ground
    for x in SIDES:
        sweep([(x * 1.05, -6.9, 7.6), (x * 1.15, -8.7, .1)], .17, CREAMD, 5)
    for i in range(6):
        t = (i + .5) / 6
        sweep([(-1.1, -8.7 + 1.8 * t, .1 + 7.5 * t), (1.1, -8.7 + 1.8 * t, .1 + 7.5 * t)], .13, CREAMD, 5)
    # four legs in foil
    for i in range(4):
        with at((0, 0, 0), (0, 0, 45 + 90 * i)):
            # local front is outwards: struts from the stage to the foot
            cylb((0, -5.9, 6.6), (0, -8.6, 3.9), .72, GOLDF, 8, .1)
            q = kit.random.Random(20 + i)
            for t in (.15, .5, .85):
                p = Vector((0, -5.9, 6.6)).lerp(Vector((0, -8.6, 3.9)), t)
                rot_ = (Vector((0, -8.6, 3.9)) - Vector((0, -5.9, 6.6))).to_track_quat("Z", "Y").to_matrix().to_4x4()
                kit.STACK.append(kit.STACK[-1] @ Matrix.Translation(p) @ rot_)
                lathe([(.7, -.3), (.95 + q.uniform(-.05, .08), -.12), (.93, .12), (.7, .3)], GOLDFD if t == .5 else GOLDF, n=8, angle=10)
                kit.STACK.pop()
            lathe([(0, 3.0), (.6, 3.0), (.85, 3.4), (.85, 4.4), (.5, 4.8), (0, 4.8)], GOLDFD, (0, -8.8, 0), n=8, angle=30)
            cylb((0, -8.8, 3.3), (0, -9.4, 1.0), .38, IRONS, 8, .05)
            for s in SIDES:
                cylb((s * 3.0, -5.2, 4.2), (0, -8.9, 2.6), .17, IRONSD, 5, 0)
            lathe([(0, 0), (1.7, 0), (1.85, .15), (1.75, .42), (1.0, .55), (.75, 1.0), (0, 1.15)], BRASSM, (0, -9.5, 0), n=14, angle=35)
            for k in range(5):
                with at((0, -9.5, 0)):
                    with around(k * 72, 1.35, .5, 80):
                        stud(0, 0, 0, .15, IRONSD)
    # small dish and mast
    cylb((-3.2, 1.6, 14.0), (-3.7, 1.8, 16.4), .13, IRONSD, 5, 0)
    with at((-3.8, 1.7, 16.6), (50, 0, -40)):
        lathe([(0, 0), (.7, .12), (1.15, .5)], CREAMD, n=12, angle=60)
        lathe([(0, .08), (.7, .2), (1.15, .5)], CREAML, n=12, inside=True, angle=60)
        sweep([(0, 0, .1), (0, 0, .95)], .08, DARK, 4)
    for a in (-35, 100, 200):                              # thrusters on the shoulder
        with around(a, 6.2, 9.4):
            plank((0, -.35, 0), (1.0, .9, .8), DARKL, .12)
            for s in SIDES:
                cylb((s * .4, -.4, 0), (s * .95, -.5, 0), .26, IRONSD, 6, .05)


# The rover ---------------------------------------------------------------------------------------------------

HUBS = [(sx * 3.6, y) for sx in SIDES for y in (-4.45, 4.3)]
WHEEL = 2.1


def wheel(side):
    """A wire wheel around its axle through the origin, along x: dark inside, two rows of pale wire that cross, an orange hub outside."""
    n, w = 18, .84
    prof = [(-w, 1.62), (-w * .8, 1.93), (-w * .28, 2.04), (w * .28, 2.04), (w * .8, 1.93), (w, 1.62)]
    p = lambda i, x, r: (x, -sin(2 * pi * i / n) * r, cos(2 * pi * i / n) * r)
    grid([[p(i, x, r - .07) for i in range(n)] for x, r in prof], "mrubber:rubber", 50, True)
    rim = [(-w * .55, 1.1)] + prof + [(w * .55, 1.1)]
    for a, b in ((0, 1), (-2, -1)):                          # its sides
        grid([[p(i, rim[k][0], rim[k][1] - .05) for i in range(n)] for k in (a, b)], "mrubber:rubber", 50, True)
    half = 2 * pi / n * .5 * .2                              # pale wire in flat bands, across and around
    for i in range(n):
        rows = [[p(i + .5 + d, x * 1.02, r + .02) for d in (-.13, .13)] for x, r in rim]
        grid(rows, CREAMD, 60)
    for k, (x, r) in enumerate(rim[1:-1]):
        d = .085
        q = (rim[k][0] - rim[k + 2][0], rim[k][1] - rim[k + 2][1])
        l = math.hypot(*q)
        q = (q[0] / l * d, q[1] / l * d)
        grid([[p(i, (x + s_ * q[0]) * 1.02, r + s_ * q[1] + .025) for i in range(n)] for s_ in (1, -1)], CREAMD, 60, True)
    with at((0, 0, 0), (0, 90 * side, 0)):
        lathe([(1.2, .3), (1.25, .62), (1.05, .7), (.85, .5), (.55, .62), (.5, .95), (0, 1.02)], [ORANGE, ORANGE, ORANGED, ORANGE, ORANGE, BRASSM], n=14, angle=35)
        lathe([(0, -.55), (1.2, -.5)], INK, n=12, inside=True)
        for i in range(5):
            a = 2 * pi * i / 5
            bulb((cos(a) * .85, sin(a) * .85, .6), .13, IRONS)
    with at((0, 0, 0), (0, -90 * side, 0)):                  # the back, seen when it steers
        lathe([(1.14, 0), (1.14, .46), (.95, .38), (.45, .38), (.4, .62), (0, .62)], [INK, INK, IRONS, INK, IRONS], n=12, angle=35)


def wheels():
    for x, y in HUBS:
        with at((x, y, WHEEL)):
            wheel(1 if x > 0 else -1)


def roverwheel():
    wheel(1)                                                 # one alone around its axle, so that VehicleController can turn and steer each of the four


def moonrover():
    # chassis
    plank((0, .1, 1.95), (3.6, 11.2, .7), DARK, .15)
    for x, y in HUBS:
        s = 1 if x > 0 else -1
        cylb((0, y, 2.1), (x - s * .75, y, 2.1), .32, IRONSD, 8, .05)
        cylb((s * 1.3, y + .5, 3.0), (s * 2.6, y + .15, 2.2), .24, BRASSM, 7, .04)
        torus((s * 1.95, y + .32, 2.6), .36, .1, DARKL, (0, 60 * s, 0), n=8, k=4)
    # tub: orange sill, cream body
    def tub(pts, w, m, b, z=0):
        with at((0, 0, 0), (90, 0, 90)):
            kit.plate(pts, w, m, (0, 0, -w / 2), (0, 0, 0), b, 2)
    tub([(-5.4, 2.2), (5.0, 2.2), (5.6, 2.9), (5.6, 3.35), (-5.6, 3.35), (-5.75, 2.8)], 5.1, ORANGE, .2)
    tub([(-5.6, 3.3), (-2.3, 3.3), (-2.3, 4.85), (-3.0, 4.9), (-5.0, 4.45), (-5.75, 3.95)], 5.0, CREAM, .35)          # bonnet
    for s in SIDES:                                                                                                  # side walls with a low door
        with at((s * 2.36, 0, 0), (90, 0, 90)):
            kit.plate([(-2.5, 3.2), (3.4, 3.2), (3.4, 5.35), (2.0, 5.35), (1.4, 4.7), (1.0, 4.05), (-1.3, 4.0), (-1.9, 4.75), (-2.5, 4.85)], .34, CREAM, (0, 0, -.17), (0, 0, 0), .12, 2)
        plank((s * 2.55, -.2, 3.62), (.1, 1.9, .5), ORANGE, 0)
        for y in (-2.1, 2.9):
            with at((s * 2.54, y, 3.6), (0, 0, 90 * s)):
                stud(0, 0, 0, .13)
    plank((0, 0, 3.1), (4.4, 5.0, .4), DARKL, 0)                                                                    # floor
    tub([(2.6, 3.2), (5.6, 3.2), (5.75, 3.6), (5.6, 5.0), (2.6, 5.35)], 5.0, CREAM, .3)                               # back
    tub([(2.9, 3.3), (5.82, 3.3), (5.86, 4.1), (2.9, 4.1)], 5.12, ORANGE, .1)
    # two seats: the cushion lies where the game seats people
    for s in SIDES:
        with at((s * 1.28, 0, 0)):
            rbox((0, -.45, 3.25), (1.75, 2.0, .72), "mseat:coat", .35, .22, seg=3)
            with at((0, .75, 3.7), (-10, 0, 0)):
                rbox((0, 0, 0), (1.7, .62, 2.6), "mseat:coat", .28, .2, seg=3)
                rbox((0, 0, 2.5), (1.15, .5, .72), "mseat:coat", .22, .18, seg=2)
                for z in (.6, 1.15, 1.7):
                    plank((0, -.33, z), (1.2, .06, .09), "mseatD:coat", 0)
    # dashboard, wheel, windscreen
    plank((0, -2.35, 4.55), (4.4, .8, .7), DARK, .15)
    for x in (-.6, 0, .6):
        with at((x, -1.94, 4.62), (0, 0, 180)):
            disc((0, 0, 0), .2, "g_warm", 8)
    with at((1.28, -1.5, 4.75), (62, 0, 0)):
        torus((0, 0, 0), .62, .09, INK, n=12, k=5)
        for a in (90, 210, 330):
            sweep([(0, 0, -.05), (cos(rad(a)) * .6, sin(rad(a)) * .6, 0)], .06, IRONSD, 4)
        sweep([(0, 0, 0), (0, 0, -.9)], .1, DARK, 5)
    y0, z0, y1, z1 = -2.95, 4.75, -2.35, 6.35
    frame = [(-1.9, y0, z0), (1.9, y0, z0), (1.65, y1, z1), (-1.65, y1, z1)]
    sweep(soft(frame, .3, 2, True), .14, DARK, 6, closed=True)
    twoface([(-1.85, y0, z0), (1.85, y0, z0), (1.6, y1, z1), (-1.6, y1, z1)], "glass", .03)
    # lamps, grille, bumper
    for s in SIDES:
        with at((s * 1.25, -5.72, 3.72)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(.9, -.6), (.9, .1), (.78, .24), (.66, .14)], BRASSM, n=16, angle=35)
                lathe([(0, .3), (.4, .24), (.68, .12)], "g_warm", n=16, angle=80)
        tubeline([(s * 1.6, -5.4, 2.6), (s * 1.6, -6.3, 2.5), (s * 1.6, -6.3, 2.0)], .15, IRONS, 6, .3, 2)
        plank((s * 2.0, 5.86, 3.75), (.6, .12, .4), "g_red", 0)
    tubeline([(-2.5, -5.7, 2.75), (-2.3, -6.3, 2.75), (2.3, -6.3, 2.75), (2.5, -5.7, 2.75)], .19, IRONS, 7, .5, 2)
    tubeline([(-1.7, -5.9, 2.0), (-1.6, -6.3, 2.0), (1.6, -6.3, 2.0), (1.7, -5.9, 2.0)], .17, IRONS, 7, .4, 2)
    plank((0, -5.72, 3.55), (.9, .3, .9), DARK, .06)
    plank((0, -5.7, 2.9), (4.4, .4, .4), DARK, .06)
    # roll bar and the case behind the seats
    tubeline([(-2.3, 2.2, 5.0), (-2.3, 2.2, 6.55), (2.3, 2.2, 6.55), (2.3, 2.2, 5.0)], .2, DARKL, 7, .8, 3)
    for s in SIDES:
        tubeline([(s * 2.3, 2.2, 6.0), (s * 2.3, 4.9, 5.9), (s * 2.3, 5.2, 4.8)], .16, DARKL, 6, .5, 2)
    plank((0, 3.9, 5.15), (3.9, 2.8, .16), DARK, 0)
    rbox((0, 3.9, 5.2), (3.5, 2.3, 1.45), YELM, .22, .16, seg=2, bseg=1)
    plank((0, 3.9, 6.02), (3.6, 2.4, .12), BRASSM, 0)
    for x in (-1.05, 1.05):
        plank((x, 3.9, 5.95), (.34, 2.42, 1.55), "mtanD:coat", .05)
        plank((x, 2.66, 5.95), (.42, .14, .36), IRONS, 0)
    # aerial with a red ball
    cylb((2.0, 5.2, 4.9), (2.0, 5.25, 6.4), .09, DARK, 5, 0)
    ico((2.0, 5.25, 6.65), .33, "mred:coat", 2)
    # tank and tool box on the side of the back
    for s in SIDES:
        rbox((s * 2.62, 4.5, 4.15), (.6, 1.7, .85), DARKL if s < 0 else ORANGED, .12, .1, seg=2, bseg=1)


MODELS = {"FreightRocket": freightrocket, "LunarLander": lunarlander, "MoonRover": moonrover, "Wheels": wheels, "RoverWheel": roverwheel}
