"""The old airliner behind the glass: four propeller engines, cream above and bare metal below. Nose at the front (-y), 60 long, 74 wide."""
import bisect
import math
from airkit import *  # noqa: F403

HULL, HULLD, BELLY = "acreamL:hull", "acream:hull", "asteelB:plates"
NOSE = "asteelD:plates"
# y, middle z, half width, radius up, radius down
BODY = [(-30, 8.1, .25, .25, .25), (-29.75, 8.1, .95, .9, .95), (-29.1, 8.15, 1.75, 1.6, 1.75), (-28, 8.3, 2.55, 2.3, 2.55), (-26.9, 8.45, 3.1, 2.85, 3.05), (-25.15, 8.7, 3.72, 4.15, 3.62), (-24.2, 8.8, 3.95, 4.5, 3.85),
        (-22, 8.95, 4.2, 4.65, 4.15), (-18, 9.0, 4.3, 4.7, 4.3), (-12, 9.0, 4.3, 4.7, 4.3), (-4, 9.0, 4.3, 4.7, 4.3), (4, 9.0, 4.3, 4.7, 4.3), (9, 9.05, 4.25, 4.65, 4.2), (14, 9.35, 3.85, 4.25, 3.75), (19, 9.95, 3.05, 3.45, 2.95),
        (23.5, 10.6, 2.15, 2.5, 2.0), (27.5, 11.15, 1.2, 1.45, 1.05), (29.3, 11.4, .6, .75, .5), (29.9, 11.5, .15, .2, .15)]


def body(y, a, out=0.):
    """A point of the fuselage: a in degrees, 0 to the right, 90 up."""
    k = max(1, min(len(BODY) - 1, bisect.bisect_left([b[0] for b in BODY], y)))
    p, q = BODY[k - 1], BODY[k]
    t = (y - p[0]) / (q[0] - p[0])
    z, w, u, d = (p[i] + (q[i] - p[i]) * t for i in range(1, 5))
    c, s = cos(rad(a)), sin(rad(a))
    h = u if s > 0 else d
    n = math.hypot(c / w, s / h)
    return (c * w + out * c / w / n, y, z + s * h + out * s / h / n)


def patch(pts, m, out=.05):
    """A flat piece of skin. pts: (y, a) anticlockwise as seen from outside on the right side; the left side is mirrored."""
    face([body(y, a, out) for y, a in pts], m)


def skin(y0, y1, a0, a1, b0, b1, m, out):
    """A pane that follows the curve: from a0 to a1 at y0 and from b0 to b1 at y1, on both sides."""
    k = max(1, round(abs(a1 - a0) / 9))
    for i in range(k):
        p, q = i / k, (i + 1) / k
        both([(y0, a0 + (a1 - a0) * p), (y1, b0 + (b1 - b0) * p), (y1, b0 + (b1 - b0) * q), (y0, a0 + (a1 - a0) * q)], m, out)


def both(pts, m, out=.05):
    patch(pts, m, out)
    patch([(y, 180 - a) for y, a in pts][::-1], m, out)


def line(y0, y1, a, w=.1, m=STLD, out=.03, n=6):
    """A seam along the fuselage."""
    for i in range(n):
        p, q = y0 + (y1 - y0) * i / n, y0 + (y1 - y0) * (i + 1) / n
        both([(p, a - w), (q, a - w), (q, a + w), (p, a + w)], m, out)


def oval(y, a, w, h, n=8):
    return [(y + w * math.copysign(abs(cos(2 * pi * i / n + .39)) ** .7, cos(2 * pi * i / n + .39)), a + h * math.copysign(abs(sin(2 * pi * i / n + .39)) ** .7, sin(2 * pi * i / n + .39))) for i in range(n)]


def foil_at(x, y0, y1, z, t, n=5):
    """The cut of a wing at x, from its leading edge y0 to its trailing edge y1, t thick."""
    up, low = [], []
    for i in range(n + 1):
        u = (i / n) ** 1.6
        h = 2.97 * math.sqrt(u) - 1.26 * u - 3.516 * u * u + 2.843 * u ** 3 - 1.015 * u ** 4
        up.append((x, y0 + (y1 - y0) * u, z + h * t * 1.1 / 1.0))
        low.append((x, y0 + (y1 - y0) * u, z - h * t * .75))
    return up + low[-1:0:-1]


def wing_z(x):
    return 6.3 + (abs(x) - 3) / 34 * 2.7


def wing_y(x):
    k = (abs(x) - 3) / 34
    return -7.6 + 4.2 * k, 3.4 - 2.6 * k


def wings():
    for s in SIDES:
        xs = (2.4, 6, 11, 16, 21, 26, 31, 35.2, 36.6, 37)
        rings = []
        for x in xs:
            y0, y1 = wing_y(x)
            t = 1.0 - .68 * (x - 3) / 34
            if x > 35:
                k = (x - 35.2) / 1.8
                y0, y1, t = y0 + 1.9 * k * k, y1 - .9 * k * k, t * (1 - .75 * k)
            rings.append([(s * p[0], p[1], p[2]) for p in foil_at(x, y0, y1, wing_z(x), t)])
        loft(rings, STL, 40)
        # dark rubber along the leading edge, flaps, seams
        for a, b in zip(xs[1:6], xs[2:7]):
            if (a, b) in ((6, 11), (11, 16), (16, 21), (21, 26), (26, 31)):
                ya, yb = wing_y(a)[0], wing_y(b)[0]
                sweep([(s * (a + 1.9 if a in (11, 21) else a), ya + .12, wing_z(a)), (s * (b - 1.9 if b in (11, 21) else b), yb + .12, wing_z(b))], .3, IRN, 6)
        for x0, x1, m in ((5.5, 18.5, STLD), (22, 34.5, STLD)):
            for top in (1, -1):
                q = []
                for x, k in ((x0, .74), (x1, .74), (x1, .765), (x0, .765)):
                    y0, y1 = wing_y(x)
                    t = 1.0 - .68 * (x - 3) / 34
                    u = k
                    h = 2.97 * math.sqrt(u) - 1.26 * u - 3.516 * u * u + 2.843 * u ** 3 - 1.015 * u ** 4
                    q.append((s * x, y0 + (y1 - y0) * u, wing_z(x) + top * h * t * (1.1 if top > 0 else .75) + top * .05))
                face(q if (s * top) > 0 else q[::-1], m)
        for x in (8.5, 13.8, 18.6, 24, 29.5):
            y0, y1 = wing_y(x)
            t = 1.0 - .68 * (x - 3) / 34
            pts = foil_at(x, y0, y1, wing_z(x), t * 1.03)
            sweep([(s * p[0], p[1], p[2] + .02) for p in pts[1:6]], .07, STLD, 4)
        ball((s * 36.6, -2.9, wing_z(36.6)), (.3, .6, .25), "g_red" if s > 0 else "g_mint", n=6)
        # a fairing where the wing meets the body
        loft([[(s * 3.0, y, z) for y, z in ((-9.2, 6.0), (4.6, 5.9), (5.4, 7.4), (-8.6, 7.6))], [(s * 4.6, y, z) for y, z in ((-7.4, 6.0), (3.2, 6.0), (3.4, 6.6), (-7.4, 6.9))]], BELLY, 60)


def engine(x, spin):
    y0, _ = wing_y(x)
    z = wing_z(x) - .15
    with at((x, y0, z), (90, 0, 0)):                          # its own z points forwards
        lathe([(.1, -8.6), (.75, -6.6), (1.35, -3.6), (1.62, -1.0), (1.72, 1.0), (1.72, 1.5)], [STL, STL, STL, STL, STLD], n=18, angle=50)
        lathe([(1.72, 1.5), (1.95, 1.55), (2.02, 1.9), (2.02, 4.0), (1.9, 4.6), (1.6, 4.85), (1.42, 4.6), (1.38, 3.9)], [IRN, STLD, HULLD, HULLD, STLL, STLL, IRN], n=20, angle=45)
        for i in range(10):                                   # cooling flaps
            a = 2 * pi * i / 10
            with at((cos(a) * 2.0, sin(a) * 2.0, 1.75), (0, 0, degrees(a))):
                plank((0, 0, 0), (.1, 1.02, .55), STLD, 0, (0, 8, 0))
        lathe([(0, 3.9), (1.4, 3.9)], INKM, n=14)
        for i in range(7):                                    # the star of cylinders
            a = 2 * pi * i / 7
            with at((cos(a) * .88, sin(a) * .88, 4.0), (0, 0, degrees(a))):
                plank((0, 0, 0), (.78, .42, .3), STLD, 0)
                plank((.1, 0, .17), (.5, .16, .1), BRSD, 0)
        lathe([(.62, 3.9), (.55, 4.5), (.42, 4.75), (.42, 5.2)], [STL, STLD, STLD], n=12, angle=40)
        lathe([(.52, 5.1), (.52, 5.6), (.36, 6.0), (0, 6.15)], [STLL, STLL, STLL], n=12, angle=50)
        for i in range(3):
            with at((0, 0, 5.38), (0, 0, spin + 120 * i)):
                rows = []
                for r, w, tw, th in ((.4, .34, 50, .2), (1.2, .62, 38, .16), (2.4, .8, 26, .11), (3.45, .74, 19, .08)):
                    c, q = cos(rad(tw)), sin(rad(tw))
                    rows.append([(r, u * c - v * q, u * q + v * c) for u, v in ((-w / 2, 0), (0, -th), (w / 2, 0), (0, th))])
                loft(rows, "aink:coat", 50)
                tips = []
                for r, w, tw, th in ((3.45, .74, 19, .08), (3.95, .62, 17, .07), (4.25, .3, 16, .05)):
                    c, q = cos(rad(tw)), sin(rad(tw))
                    tips.append([(r, u * c - v * q, u * q + v * c) for u, v in ((-w / 2, 0), (0, -th), (w / 2, 0), (0, th))])
                loft(tips, "ayel:chip", 50)
    s = 1 if x > 0 else -1
    sweep([(x + s * 1.5, y0 - 1.1, z - .75), (x + s * 1.75, y0 + .2, z - .95), (x + s * 1.65, y0 + 1.1, z - 1.0)], .24, "aredD:ironwork", 7)        # exhaust
    plank((x, y0 - 3.0, z - 2.0), (.9, 1.9, .5), HULLD, .1)                     # the scoop below
    for a in (0, 180):
        with at((x, y0 - 2.9, z), (0, 0, 90 if a == 0 else -90)):
            studs([(t * 1.0, h) for t in SIDES for h in (-.5, .5)], -2.0, .1, STLD)


def gear(x, y, r, w, top, lean=0.):
    """A strut with two wheels. y is where the wheels stand."""
    for s in SIDES:
        wheel(x + s * (w * .5 + .32), y, r, w, TIRE, STLL, 14, s)
        wheel(x + s * (w * .5 + .32), y, r * .7, w * .8, IRN, STLD, 10, -s)
    cylb((x - .5, y, r), (x + .5, y, r), .24, STLD, 8, 0)
    cylb((x, y, r), (x, y + lean, top), .3, STLL, 9, 0)
    cylb((x, y + lean * .5, r + (top - r) * .5), (x, y + lean, top), .44, STLD, 9, 0)
    bar((x, y, r + .5), (x, y + 2.4, top), .24, STLD)
    bar((x, y - .32, r + .3), (x, y - .5, r + 1.3), .2, STLD)


def tail():
    # fin: cuts at four heights, from leading to trailing edge
    def cut(z, y0, y1, t):
        return [(p[2] - 0, p[1], z) for p in foil_at(0, y0, y1, 0, t, 5)]
    rows = [(10.8, 14.0, 29.0, .5), (13.3, 18.0, 29.3, .6), (14.5, 21.0, 29.6, .62), (18.5, 23.4, 29.8, .5), (22.0, 25.2, 29.9, .36), (23.4, 26.2, 29.7, .26), (23.95, 27.4, 29.2, .1)]
    fin = [[(q[0] * (1 if q[0] > 0 else 1.45), q[1], q[2]) for q in cut(*r)] for r in rows]
    loft(fin, HULL, 45)
    sweep([(0, r[1] + .1, r[0]) for r in rows[:-1]], .2, IRN, 6)            # the dark edge
    for s in SIDES:
        def on(z, u, out=.05):
            for a, b in zip(rows, rows[1:]):
                if a[0] <= z <= b[0]:
                    t = (z - a[0]) / (b[0] - a[0])
                    y0, y1, k = (a[i] + (b[i] - a[i]) * t for i in (1, 2, 3))
                    h = 2.97 * math.sqrt(u) - 1.26 * u - 3.516 * u * u + 2.843 * u ** 3 - 1.015 * u ** 4
                    return (s * (h * k * 1.1 + out), y0 + (y1 - y0) * u, z)
        flip = lambda q: q if s > 0 else q[::-1]
        for z0, z1 in ((13.4, 14.5), (14.5, 18.5), (18.5, 22.0)):                # the rudder begins here
            face(flip([on(z0, .6), on(z0, .63), on(z1, .63), on(z1, .6)]), STLD)
        for z0, z1, m in ((19.3, 20.4, "ablue:hull"), (20.75, 21.3, "ared:hull")):        # two faded bands
            us = (.08, .22, .4, .59)
            for a, b in zip(us, us[1:]):
                face(flip([on(z0, a), on(z0, b), on(z1, b), on(z1, a)]), m)
            us = (.64, .8, .95)
            for a, b in zip(us, us[1:]):
                face(flip([on(z0, a), on(z0, b), on(z1, b), on(z1, a)]), m)
        for z in (15.6, 17.4, 22.0):
            face(flip([on(z, .64), on(z, .95), on(min(z + .12, 23), .95), on(min(z + .12, 23), .64)]), STLD)
        # the tailplane
        rings = []
        for x, y0, y1, t in ((.9, 21.6, 28.6, .55), (5, 22.7, 28.4, .45), (10, 24.0, 28.1, .32), (12.3, 24.9, 27.8, .2), (13, 25.9, 27.3, .08)):
            rings.append([(s * p[0], p[1], p[2]) for p in foil_at(x, y0, y1, 11.5 + .05 * x, t)])
        loft(rings, STL, 40)
        for top in (1, -1):
            h = .5 * top
            q = [(s * 1.8, 26.5, 11.6 + .36 * top + .05), (s * 11.8, 26.9, 12.1 + .13 * top), (s * 11.8, 27.02, 12.1 + .13 * top), (s * 1.8, 26.68, 11.6 + .35 * top + .05)]
            face(q if s * top > 0 else q[::-1], STLD)
    ball((0, 29.75, 11.5), (.25, .35, .25), "g_warm", n=6)


def oldairliner():
    n = 36
    angles = [360 * i / n for i in range(n)]
    def tone(i, j):
        a = angles[j] + 180 / n
        y = (BODY[i][0] + BODY[i + 1][0]) / 2
        if y < -28.3:
            return NOSE
        if 190 < a < 350:
            return BELLY
        return HULL
    grid([[body(b[0] if k not in (0, len(BODY) - 1) else b[0] + (1e-3 if k == 0 else -1e-3), a) for a in angles] for k, b in enumerate(BODY)][::1], tone, 50, True, inside=True)
    # seams
    for y in (-24.2, -19, -12.5, -6, 1, 7.5, 13, 18.5, 23.5):
        for a in range(0, 360, 20):
            patch([(y - .06, a), (y + .06, a), (y + .06, a + 20), (y - .06, a + 20)], STLD, .03)
    line(-27, 23, 52, 1.0 * .35, CRMD)
    line(-28, 24, -10, .9, BLUD, .06, 14)                      # where the cream ends
    for y in range(-23, 23, 2):
        both(oval(y + .2, 47, .09, 1.1, 5), STLD, .05)
        both(oval(y + .2, -29, .09, 1.1, 5), STLL, .05)
    # the cockpit: six panes in a dark frame
    skin(-26.88, -25.17, 50, 89.99, 47, 89.99, IRN, .07)
    skin(-26.88, -25.17, 20, 50, 19, 47, IRN, .07)
    skin(-25.13, -24.22, 19, 47, 21, 42, IRN, .07)
    for a0, a1, b0, b1 in ((71.5, 87.5, 70.5, 87.5), (53, 68.5, 50, 67.5), (25, 48, 23.5, 45)):
        skin(-26.7, -25.32, a0, a1, b0, b1, "apaneD:pane", .12)
        skin(-26.7, -25.32, a0 + (a1 - a0) * .55, a0 + (a1 - a0) * .8, b0 + (b1 - b0) * .2, b0 + (b1 - b0) * .45, "apane:pane", .15)
    skin(-24.98, -24.4, 23.5, 43, 25, 39, "apaneD:pane", .12)
    # cabin windows, a few with light
    for i in range(14):
        y = -20.4 + i * 2.35
        if i == 3:                                            # the door
            both([(y - .95, -8.5), (y + .95, -8.5), (y + .95, 47), (y - .95, 47)], STLD, .05)
            both([(y - .8, -7), (y + .8, -7), (y + .8, 16), (y - .8, 16)], HULLD, .09)
            both([(y - .8, 16), (y + .8, 16), (y + .8, 45), (y - .8, 45)], HULLD, .09)
            both(oval(y, 24, .42, 8), "apaneD:pane", .14)
            both([(y + .45, 4), (y + .65, 4), (y + .65, 9), (y + .45, 9)], STLL, .16)
            continue
        both(oval(y, 20, .68, 10.5, 10), STLD, .06)
        both(oval(y, 20, .5, 8, 10), "g_warm" if i in (1, 5, 6, 9, 12) else "apaneD:pane", .11)
        if i not in (1, 5, 6, 9, 12):
            both([(y - .3, 15), (y - .1, 13.5), (y + .3, 24), (y + .1, 26)], "apane:pane", .14)
    both([(17.0, -5), (18.6, -5), (18.6, 30), (17.0, 30)], STLD, .05)
    both([(17.12, -3), (18.48, -3), (18.48, 28), (17.12, 28)], HULL, .09)
    wings()
    for x, spin in ((-21, 20), (-11, 75), (11, 50), (21, 100)):
        engine(x, spin)
    tail()
    # wheels under the nose and the inner engines
    gear(0, -22.5, 1.25, .8, 6.0)
    for s in SIDES:
        gear(s * 11, -2.6, 1.85, 1.05, 6.2)
        plank((s * 12.75, -2.4, 4.3), (.16, 3.6, 2.6), BELLY, 0, (0, s * 6, 0))
        plank((s * .95, -22.2, 4.3), (.12, 2.8, 1.5), BELLY, 0, (0, s * 8, 0))
    # masts, a wire, lamps, the pipe at the nose
    bar((0, -16, 13.5), (0, -15.6, 15.1), .2, STLD)
    bar((0, -15.6, 15.0), (0, 24.6, 20.6), .06, IRN)
    loft([[(-.16, -8.6, 13.6), (.16, -8.6, 13.6), (.16, -7.0, 13.6), (-.16, -7.0, 13.6)], [(-.07, -7.6, 15.0), (.07, -7.6, 15.0), (.07, -6.9, 15.0), (-.07, -6.9, 15.0)]], STL, 30)
    lathe([(.5, 13.6), (.5, 13.8), (.34, 14.15), (0, 14.25)], [STLD, "g_red", "g_red"], (0, 3.5, 0), n=10, angle=50)
    bar((-1.5, -28.2, 6.3), (-1.5, -29.6, 6.1), .12, STLD)
    lathe([(.0, .35), (.55, .2), (.95, -.3)], STLD, (0, -29.75, 8.1), (90, 0, 0), n=16, angle=60)
    for s in SIDES:
        with at((s * 7.3, wing_y(7.3)[0] - .22, wing_z(7.3)), (90, 0, 0)):
            lathe([(.5, -.2), (.5, .1), (.4, .12)], STLL, n=10, angle=40)
            lathe([(.4, .1), (0, .2)], "g_warm", n=10, angle=60)


from math import degrees
MODELS = {"OldAirliner": oldairliner}
