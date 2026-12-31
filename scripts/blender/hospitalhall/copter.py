"""The red rescue helicopter. Its rotor is a model of its own and turns about the shared pivot, so the mast stands on x 0, y 0."""
from hospkit import *  # noqa: F403

KEYS = [(-17.4, 4.7, 4.9, .1), (-17.15, 4.0, 5.55, 1.0), (-16.3, 3.3, 6.2, 2.2), (-14.8, 2.7, 7.0, 3.4), (-12.6, 2.3, 8.3, 4.35), (-10, 2.05, 9.4, 4.85), (-6, 2.0, 10.0, 5.1), (-1, 2.0, 10.05, 5.1),
        (3, 2.3, 9.8, 4.75), (6.2, 3.3, 9.3, 3.8), (9, 4.7, 8.6, 2.4), (11.4, 5.75, 8.15, 1.35), (13.5, 6.1, 7.95, 1.0), (16, 6.25, 7.85, .85)]
P = 2.5
ROTOR = 12.7


def shape(y):
    """Bottom, top and half the width of the hull at y, a smooth line through KEYS."""
    y = max(KEYS[0][0], min(KEYS[-1][0], y))
    i = next(k for k in range(len(KEYS) - 1) if y <= KEYS[k + 1][0])
    a, b = KEYS[i], KEYS[i + 1]
    h = b[0] - a[0]
    t = (y - a[0]) / h
    out = []
    for j in (1, 2, 3):
        def slope(k):
            if k in (0, len(KEYS) - 1):
                k0, k1 = (0, 1) if k == 0 else (k - 1, k)
                return (KEYS[k1][j] - KEYS[k0][j]) / (KEYS[k1][0] - KEYS[k0][0])
            l, r = [(KEYS[q + 1][j] - KEYS[q][j]) / (KEYS[q + 1][0] - KEYS[q][0]) for q in (k - 1, k)]
            return 0 if l * r <= 0 else 2 * l * r / (l + r)
        out.append((2 * t**3 - 3 * t**2 + 1) * a[j] + (t**3 - 2 * t**2 + t) * h * slope(i) + (3 * t**2 - 2 * t**3) * b[j] + (t**3 - t**2) * h * slope(i + 1))
    return out


def skin(y, turn, lift=0.):
    """A point of the hull, turn in degrees from +X over the top."""
    lo, hi, w = shape(y)
    c, s = cos(rad(turn)), sin(rad(turn))
    h, zc = (hi - lo) / 2 + lift, (hi + lo) / 2
    return Vector(((w + lift) * abs(c)**(2 / P) * (1 if c >= 0 else -1), y, zc + h * abs(s)**(2 / P) * (1 if s >= 0 else -1)))


def side(s):
    def fn(y, z, lift):
        lo, hi, w = shape(y)
        k = min(.999, abs(z - (hi + lo) / 2) / ((hi - lo) / 2))
        return Vector((s * (w * (1 - k**P)**(1 / P) + lift), y, z))
    return fn


def helicopter():
    ys = [-17.4, -17.3, -17.05, -16.6, -16, -15.2, -14.2, -13, -11.6, -10, -8, -5.5, -3, -.5, 2, 4, 5.8, 7.4, 8.8, 10, 11.2, 12.4, 14, 16]
    n = 48
    bm = bmesh.new()
    rows = [[bm.verts.new(skin(y, 360 * i / n)) for i in range(n)] for y in ys]
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, RED, 60)
    for s in (-1, 1):
        t = lambda a: a if s > 0 else 180 - a  # noqa: E731
        wrap = lambda y, a, lift: skin(y, t(a), lift)  # noqa: E731
        out = (s, 0, .3)
        screen = soft([(-15.0, 86), (-8.3, 86), (-9.3, 50), (-10.1, 9), (-11.9, 6), (-13.6, 22), (-14.8, 52)], 1.2, 3, True)
        patch([(y, a * 10) for y, a in fine([(y, a / 10) for y, a in screen], .8)], wrap, PANE, .13, (s * .5, -1, 1), 7, mid=(-11.8, 45))
        chin = soft([(-16.2, -9), (-12.7, -5), (-12.3, -11), (-13.2, -34), (-14.8, -40), (-16.0, -24)], 1.0, 3, True)
        patch([(y, a * 10) for y, a in fine([(y, a / 10) for y, a in chin], .8)], wrap, PANE, .13, (s, -1, -.4), 5)
        on = side(s)
        for pts in ([(-8.9, 5.9), (-5.3, 5.9), (-5.3, 8.9), (-7.6, 8.9)], [(-4.3, 5.9), (.4, 5.9), (.4, 8.9), (-4.3, 8.9)]):
            c = (sum(p[0] for p in pts) / 4, sum(p[1] for p in pts) / 4)
            big = [(c[0] + (y - c[0]) * 1.13, c[1] + (z - c[1]) * 1.13) for y, z in pts]
            patch(fine(soft(big, .6, 3, True), .9), on, REDD, .07, out, 3)
            patch(fine(soft(pts, .6, 3, True), .9), on, PANE, .13, out, 3)
        # the sky in the panes
        for y, w in ((-8.35, 2.55), (-3.95, 3.9)):
            slant = [(y + .55 * w, 6.1), (y + .8 * w, 6.1), (y + w, 7.4), (y + w, 8.6), (y + .72 * w, 8.65)] if w < 3 else [(y + .35 * w, 6.1), (y + .62 * w, 6.1), (y + .86 * w, 8.7), (y + .5 * w, 8.7)]
            patch(fine(slant, .9), on, "hhpaneM:hhbrush", .16, out, 2, base=.1)
            slim = [(y + .12 * w, 6.1), (y + .2 * w, 6.1), (y + .46 * w, 8.65), (y + .37 * w, 8.65)] if w > 3 else [(y + .3 * w, 6.15), (y + .4 * w, 6.15), (y + .6 * w, 8.6), (y + .48 * w, 8.6)]
            patch(fine(slim, .9), on, "hhpaneL:hhbrush", .17, out, 1, base=.1)
        def pane(line):
            return [(y, a * 10) for y, a in fine([(y, a / 10) for y, a in line], .8)]
        patch(pane([(-11.4, 76), (-9.4, 74), (-10.4, 40), (-11.2, 16), (-12.0, 16), (-12.0, 40)]), wrap, "hhpaneM:hhbrush", .17, (s * .5, -1, 1), 4, base=.1)
        patch(pane([(-12.6, 76), (-12.0, 76), (-12.6, 40), (-13.0, 30), (-13.4, 34), (-13.2, 50)]), wrap, "hhpaneL:hhbrush", .18, (s * .5, -1, 1), 3, base=.1)
        patch(pane([(-14.9, -12), (-13.6, -10), (-13.9, -20), (-14.9, -24)]), wrap, "hhpaneM:hhbrush", .17, (s, -1, -.4), 2, base=.1)
        # seams and rivets of the hull, a filler cap, a vent
        for y in (4.6, 8.4):
            sweep([wrap(y, a, .005) for a in range(-80, 71, 10)], .05, REDD, 4)
        for y in (4.95, 8.05):
            for a in range(-60, 61, 20):
                ico(wrap(y, a, .02), .085, REDD, 0)
        cap = on(6.2, 6.9, .02)
        cyl(cap, .5, .14, REDD, (0, 90, s * 26), .03, 12)
        cyl(cap, .4, .2, STEEL, (0, 90, s * 26), .03, 12)
        for k in range(3):
            p = on(2.4, 7.4 - .32 * k, .02)
            B(p, (.16, 1.3, .14), PANE, .03)
        for z in (4.45, 5.1):                                  # two white lines from the nose to the back of the cabin
            line = [-12.0 + .95 * k for k in range(20)]
            for a, b in zip(line, line[1:]):
                q = [on(a, z, .11), on(b, z, .11), on(b, z + .36, .11), on(a, z + .36, .11)]
                face(q if s > 0 else q[::-1], WHITE)
        for y0, y1, z0, z1 in ((-9.6, -4.85, 2.9, 9.35), (-4.75, 1.0, 2.9, 9.35)):   # the doors
            pts = soft([(y0, z0), (y1, z0), (y1, z1), (y0 + (1.6 if y0 < -9 else 0), z1)], .8, 3, True)
            sweep([on(y, z, .01) for y, z in fine(pts, 1.1)], .055, REDD, 4, closed=True)
        for y in (-5.7, -4.0):
            p = on(y, 5.75 - .3, .1)
            B(p, (.16, .8, .22), STEEL, .05)
        # skids, their legs and a step
        x = s * 4.7
        sweep(soft([(x, -11.2, 1.5), (x, -10.2, .38), (x, 5.6, .38)], 1.3, 4), .38, DARK, 10)
        ico((x, 5.6, .38), .38, DARK, 1)
        ico((x, -11.2, 1.5), .38, DARK, 1)
        for y in (-7.4, 2.6):
            sweep(soft([(s * 1.8, y, 2.7), (s * 3.9, y, 2.45), (x, y, .4)], .9, 3), .3, DARK, 8)
        B((s * 5.0, -5.4, 1.25), (.7, 3.2, .16), STEEL, .05)
        for y in (-6.6, -4.2):
            sweep([(s * 4.9, y, 1.25), (s * 3.9, y, 2.5)], .09, DARK, 5)
        # the small wing at the tail
        plate([(0, 12.2), (s * 3.6, 12.9), (s * 3.6, 14.3), (0, 14.6)], .28, RED, (0, 0, 7.2), b=.08)
        B((s * 3.65, 13.6, 7.35), (.22, 1.7, 1.3), RED, .08)
        lamp_ = on(-11.2, 3.6, .02)
        ico(lamp_, .26, LAMP, 1)
    # the engine house on the roof
    rings = []
    for y, w, h in ((-6.6, 1.3, .2), (-5.6, 2.1, .95), (-3.6, 2.55, 1.6), (0, 2.75, 1.75), (3.0, 2.6, 1.65), (5.2, 2.1, 1.25), (7.2, 1.35, .7), (8.4, .7, .1)):
        base = shape(y)[1] - .7
        rings.append([(w * 1.12, y, base), (w * 1.1, y, base + .7 + h * .35), (w * .86, y, base + .7 + h * .85), (w * .45, y, base + .72 + h), (-w * .45, y, base + .72 + h), (-w * .86, y, base + .7 + h * .85), (-w * 1.1, y, base + .7 + h * .35), (-w * 1.12, y, base)])
    loft(rings, RED, 50)
    for s in (-1, 1):
        with at((s * 2.72, -3.2, 10.75), (0, 0, 0)):
            B((0, 0, 0), (.5, 1.8, .85), PANE, .12)
            for k in (-.5, 0, .5):
                B((s * .22, k, 0), (.12, .14, .8), REDD, 0)
        cyl((s * 1.75, 6.5, 10.0), .52, 1.8, DARK, (75, 0, 0), .1, 12)
        cyl((s * 1.75, 7.36, 9.78), .38, .1, BLACK, (75, 0, 0), 0, 10)
        sweep([(s * 2.5, y, shape(y)[1] + z) for y, z in ((-.8, 1.32), (1.0, 1.35), (3, 1.2))], .05, REDD, 4)
        B((s * 2.95, 1.6, 10.55), (.16, .5, .6), PANE, .04)
    lathe([(1.35, 11.4), (1.25, 11.75), (.62, 11.95), (.5, 12.1)], DARK, n=14)
    # tail ring with its fan, and the fin
    Y, Z = 17.55, 7.2
    with at((0, Y, Z), (0, 90, 0)):
        prof = [(2.05, -.62), (2.3, -.82), (2.75, -.66), (2.98, -.25), (2.98, .25), (2.75, .66), (2.3, .82), (2.05, .62), (2.05, -.62)]
        lathe(prof, RED, n=32, angle=50)
        cyl((0, 0, 0), .55, 1.0, DARK, b=.1, n=12)
        for k in range(8):
            with at((0, 0, 0), (0, 0, 45 * k)):
                B((1.32, 0, 0), (1.6, .42, .1), DARK, 0, (28, 0, 0))
    yz([(17.0, 9.6), (19.6, 9.4), (20.9, 11.9), (19.3, 12.0), (18.9, 11.9)], -.3, .3, RED, .12)
    yz([(17.7, 9.8), (19.5, 9.6), (20.3, 11.3), (19.1, 11.4)], -.34, .34, REDD, .03)
    yz([(17.9, 9.9), (19.4, 9.75), (20.1, 11.2), (19.2, 11.25)], -.37, .37, RED, .03)
    ico((0, 19.9, 12.05), .24, LAMP, 1)
    for s in (-1, 1):
        for z in (10.5, 10.95):
            B((s * .4, 19.1, z), (.1, 1.0, .16), REDD, .03)
    # the belly, which is what people see: a white heart, hatches, a light and an antenna
    def belly(x, y, lift):
        lo, hi, w = shape(y)
        k = min(.98, abs(x) / w)
        return Vector((x, y, (lo + hi) / 2 - (hi - lo) / 2 * (1 - k**P)**(1 / P) - lift))
    heart = [(1.75 * (16 * sin(a)**3) / 16, -3.1 - 1.75 * (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 16) for a in [2 * pi * i / 28 for i in range(28)]]
    patch(heart, belly, WHITE, .07, (0, 0, -1), 3, mid=(0, -3.1))
    for y in (-9.3, 2.0):
        pts = rr(3.4, 1.9, .3, 2, (0, y))
        patch(pts, belly, REDD, .04, (0, 0, -1), 2)
        patch(rr(3.1, 1.6, .25, 2, (0, y)), belly, RED, .07, (0, 0, -1), 2)
    for s in (-1, 1):
        for k in range(12):
            a, b = -13 + 1.5 * k, -11.5 + 1.5 * k
            face([belly(s * 2.7 - .16, a, .06), belly(s * 2.7 - .16, b, .06), belly(s * 2.7 + .16, b, .06), belly(s * 2.7 + .16, a, .06)], WHITE)
    lathe([(.75, 0), (.85, .3), (.6, .55)], DARK, (0, -12.0, 1.85), n=14)
    cyl((0, -12.0, 1.86), .58, .1, LAMP, b=0, n=12)
    yz([(5.0, 3.0), (6.4, 3.4), (6.6, 1.9), (6.1, 1.9)], -.08, .08, DARK, 0)


def rotor():
    lathe([(0, 11.7), (.5, 11.7), (.5, 12.2), (1.0, 12.25), (1.15, 12.45), (1.15, 12.95), (.95, 13.15), (.55, 13.2), (.5, 13.4), (0, 13.4)], DARK, n=16)
    lathe([(0, 13.3), (.95, 13.3), (1.0, 13.55), (.75, 13.85), (.35, 14.0), (0, 14.02)], RED, n=16)
    for k in range(4):
        with at((0, 0, ROTOR), (0, 0, 45 + 90 * k)):
            B((1.7, 0, 0), (1.8, .8, .5), DARK, .1)
            cyl((2.35, 0, .3), .17, .25, STEEL, b=0, n=6)
            cyl((1.5, 0, .3), .17, .25, STEEL, b=0, n=6)
            with at((0, 0, 0), (7, 0, 0)):
                plate([(2.2, -.35), (3.4, -.62), (14.2, -.62), (14.2, .62), (3.4, .62), (2.2, .35)], .2, REDD, (0, 0, -.1), b=.06)
                plate([(14.2, -.62)] + [(16.2 + .8 * cos(a), .62 * sin(a)) for a in [pi * (i / 6 - .5) for i in range(7)]] + [(14.2, .62)], .22, YELLOW, (0, 0, -.11), b=.06)
                B((8.4, .1, .11), (10.8, .12, .03), RED, 0)


COPTER = {"RescueHelicopter": helicopter, "Rotor": rotor}
