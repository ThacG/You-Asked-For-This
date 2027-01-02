"""The buffet and the show stage with its band."""
from cruisekit import *  # noqa: F403


def plates(p, n, r=.72, m=LNL):
    for i in range(n):
        lathe([(r * .55, 0), (r, .09), (r, .13), (r * .6, .06)][:3] + ([(r * .62, .1), (0, .1)] if i == n - 1 else []), m, (p[0] + .03 * sin(i * 2), p[1], p[2] + i * .13), n=14, angle=50)


def buffet():
    """The jelly is a piece of its own at -9, and the map puts silver domes at -1, 5 and 11, so the top is free there."""
    W, D, H = 25.2, 5.3, 4.0
    def skirt(z, out, k, amp):
        pts = []
        n = (60, 12)
        for (a, b, way), c in zip((((-W / 2, -D / 2), (W / 2, -D / 2), (0, -1)), ((W / 2, -D / 2), (W / 2, D / 2), (1, 0)), ((W / 2, D / 2), (-W / 2, D / 2), (0, 1)), ((-W / 2, D / 2), (-W / 2, -D / 2), (-1, 0))), (n[0], n[1], n[0], n[1])):
            for i in range(c):
                u = i / c
                f = out + amp * (.5 + .5 * sin(i * 2 * pi / 4 + .6 * sin(i * .9))) * k
                e = 1 if 0 < i else .6
                pts.append((a[0] + (b[0] - a[0]) * u + way[0] * f * e + (way[1] != 0 and i == 0) * 0, a[1] + (b[1] - a[1]) * u + way[1] * f * e, z))
        return pts
    grid([skirt(.28, .14, 1, .46), skirt(1.5, .08, .8, .34), skirt(3.94, 0, .1, .1)], lambda i, j: (LN, LN, LND, LN)[j % 4], 40, True)
    box((0, 0, 3.96), (W + .1, D + .1, .1), LNL, .04, seg=1)
    for x in (-11.5, 0, 11.5):
        for s in SIDES:
            lathe([(.2, 0), (.28, .12), (.18, .3), (.26, .5)], QBD, (x, s * 2.2, 0), n=8)
    # the red runner: swags along both long sides and round the ends, golden cords where they meet
    box((0, 0, 4.01), (W + .18, D + .18, .06), RV, .02, seg=1)
    box((0, 0, 4.05), (W - 1.6, D - 1.9, .05), LNL, .02, seg=1)
    k = 5
    w = (W + .1) / k
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            for i in range(k):
                x = -W / 2 - .05 + w * i
                swag(x, x + w, -D / 2 - .1, 4.02, 1.75, .42, n=8, rows=3)
                if i:
                    lathe([(0, 2.55), (.17, 2.6), (.13, 3.0), (.19, 3.15), (.07, 3.3), (.07, 3.85), (.15, 4.0), (0, 4.1)], [FRL, FR, FR, FRD, FRL, FRL, FRL], (x, -D / 2 - .42, 0), n=7, angle=60)
    for s in SIDES:
        with at((s * (W / 2 + .02), 0, 0), (0, 0, 90 * s)):
            swag(-D / 2 - .1, D / 2 + .1, -.08, 4.02, 1.9, .3, n=8, rows=3)
    # what else is on it
    for x, y, n in ((-3.5, -1.5, 7), (-3.6, 1.0, 9), (-6.5, -1.3, 6)):
        plates((x, y, 4.08), n)
    with at((-11.7, -1.4, 4.08)):                                 # napkins like a fan, and the forks beside them
        for i in range(5):
            with at((0, .12 * i, 0), (0, -50 + 25 * i, 0)):
                face([(-.16, 0, 0), (.16, 0, 0), (.32, 0, 1.0), (0, 0, 1.12), (-.32, 0, 1.0)], RV if i % 2 else LNL)
                with at((0, 0, 0), (0, 0, 180)):
                    face([(-.16, 0, 0), (.16, 0, 0), (.32, 0, 1.0), (0, 0, 1.12), (-.32, 0, 1.0)], RV if i % 2 else LNL)
        box((0, .2, .1), (.9, .8, .2), QB, .05, seg=1)
    for x in (-5.2, 2.0):                          # lights between the dishes
        lathe([(.6, 0), (.5, .12), (.16, .25), (.12, .7), (.24, .9), (.1, 1.1), (.12, 1.7), (.34, 1.85), (.3, 2.0)], QB, (x, 1.5, 4.08), n=10, angle=50)
        for a in (90, 210, 330):
            d = dirv(a)
            sweep(curve([(x, 1.5, 5.2), (x + d.x * .5, 1.5 + d.y * .5, 5.15), (x + d.x * .85, 1.5 + d.y * .85, 5.6)], 3), .07, GI, 4, caps=False, angle=70)
            lathe([(.24, 0), (.24, .1), (.13, .1), (.13, .95), (0, 1.0)], [QB, QB, LNL, LNL], (x + d.x * .85, 1.5 + d.y * .85, 5.6), n=7, angle=50)
            lathe([(.02, 0), (.11, .16), (0, .46)], PW, (x + d.x * .85, 1.5 + d.y * .85, 6.58), n=6, angle=70)
        lathe([(.14, 0), (.14, .9), (0, .95)], LNL, (x, 1.5, 6.0), n=7, angle=50)
        lathe([(.02, 0), (.11, .16), (0, .46)], PW, (x, 1.5, 6.94), n=6, angle=70)
    plates((8.0, .5, 4.08), 1, 1.15, SVL)                          # rolls
    for i in range(6):
        a = i * 60
        ico((8.0 + .55 * cos(rad(a)), 0.5 + .55 * sin(rad(a)), 4.38), (.3, .24, .2), ("zgir:zglossy", "zgirP:zglossy")[i % 2], 1, rot=(0, 0, a))
    ico((8.0, .5, 4.62), (.3, .24, .2), "zgir:zglossy", 1)


def jelly():
    """A red jelly out of a fluted mould, on a stand of cut glass."""
    lathe([(0, 0), (1.05, 0), (1.0, .1), (.55, .22), (.26, .4), (.2, .62), (.32, .78), (.2, .95), (.3, 1.12), (1.0, 1.24), (1.5, 1.3), (1.58, 1.42), (1.5, 1.44), (0, 1.4)], [CXB, CXB, CX, CXL, CXB, CXL, CX, CXB, CXL, CXL, CXL, CX, CXB], n=20, angle=30)
    n = 48
    rows = []
    for r, z, k in ((1.14, 1.42, .12), (1.2, 1.55, .15), (1.1, 2.2, .15), (1.0, 2.8, .15), (.95, 3.02, .13), (.84, 3.16, .08), (.62, 3.2, .0)):
        rows.append([(r * (1 + k * (abs(cos(pi * 12 * i / n)) - .5)) * cos(2 * pi * i / n), r * (1 + k * (abs(cos(pi * 12 * i / n)) - .5)) * sin(2 * pi * i / n), z) for i in range(n)])
    G = ("qjl:zglossy", "qjlL:zglossy", "qjlD:zglossy")
    grid(rows, lambda i, j: G[1] if j % 4 == 1 and i < 5 else (G[2] if j % 4 == 3 else G[0]), 55, True)
    lathe([(.66, 3.19), (0, 3.2)], G[2], n=16, angle=60)
    for i in range(7):
        a = 2 * pi * i / 7
        ico((cos(a) * .42, sin(a) * .42, 3.28), .17, G[1], 1)
    ico((0, 0, 3.42), .26, G[0], 1)
    for i in range(10):                                             # drops of sugar on the rim
        a = 2 * pi * i / 10
        ico((cos(a) * 1.36, sin(a) * 1.36, 1.5), (.09, .09, .07), G[1], 0)


def dome():
    """Only the tray, the lid is a piece of its own."""
    lathe([(0, .04), (1.1, .04), (1.25, 0), (1.42, .12), (1.5, .2), (1.5, .27), (1.38, .26), (1.22, .2), (1.12, .3), (.1, .3), (0, .3)], [SVD, SVD, SVD, SV, SVL, SVL, SV, SV, SV, SVL], n=20, angle=35)
    torus((0, 0, .24), 1.46, .05, SVL, n=20, k=4)
    for s in SIDES:
        with at((s * 1.44, 0, .26), (0, 0, 90)):
            sweep(curve([(-.34, 0, 0), (-.26, -s * .0, .16), (0, 0, .24), (.26, 0, .16), (.34, 0, 0)], 2), .05, GI, 4, caps=False, angle=70)


def lid():
    R = 1.16
    prof = [(R + .06, -.06), (R + .1, 0), (R + .04, .07), (R, .1), (R * .985, .3), (R * .9, .66), (R * .74, .96), (R * .48, 1.19), (.3, 1.28), (.3, 1.36), (.1, 1.42)]
    lathe(prof, [SVD, SVL, GID, SV, SV, SV, SV, SV, GI, GI], n=16, angle=50)
    ballknob((0, 0, 1.36), .17, GI, 7)
    lathe([(R - .02, -.06), (R * .84, .66), (R * .4, 1.14), (0, 1.22)], SVD, n=9, angle=60, inside=True)


def curtain_side(s):
    """Velvet that is tied back with a golden cord, and falls on from there."""
    rows = []
    x1 = lambda z: 13.3 - (1.9 + 1.5 * max(0, (z - 6.4) / 7) ** 1.3 if z > 6.4 else 1.5 + .28 * (6.4 - z) / 4)
    for z in (2.05, 3.4, 5.0, 6.2, 6.7, 7.6, 9.2, 11, 13.2):
        k = .45 if 6 < z < 7 else 1
        a, b = 13.9, x1(z) + (.45 if 6 < z < 7 else 0)
        rows.append((min(s * a, s * b), max(s * a, s * b), -4.3, z, k))
    folds(rows, .62, 4, RV, n=16, tone=lambda i, j: (RV, RVL, RV, RVD)[j % 4])
    sweep([(s * 13.95, -4.5, 7.1), (s * 13.0, -5.1, 6.6), (s * 11.7, -4.85, 6.45)], .16, FRL, 5)
    for z in (0,):
        lathe([(0, -1.7), (.3, -1.6), (.22, -.5), (.32, -.25), (.1, 0)], [FR, FRL, FR, FRL], (s * 12.9, -5.2, 6.5), n=8, angle=60)


def stage():
    """A bow of mahogany over red velvet, lamps along the edge. The band are pieces of their own."""
    bow = lambda x, e=0.: -4.6 - 3.3 * (1 - (x / 17.) ** 2) - e                # the front edge of the floor is round
    xs = between(-16.9, 16.9, 16)
    def skirt(z0, z1, e, m, f=lambda x: 0):
        grid([[(x, bow(x, e), z) for x in xs] for z in (z0, z1)], m, 30)
    def lip(z, h, e0, e1, m):
        rows = [[(x, bow(x, a), b) for x in xs] for a, b in ((e0, z), (e1, z), (e1, z + h * .5), (e1 - .08, z + h), (e0, z + h))]
        grid(rows, m, 35)
    out = [(x, bow(x)) for x in xs] + [(16.9, 7.9), (-16.9, 7.9)]
    plate(out, .1, "qmhL:qwood", (0, 0, 1.9), b=0)
    for k in range(-3, 4):                                                      # the boards of the floor
        face([(k * 4.2 - .03, bow(k * 4.2) + .1, 2.02), (k * 4.2 + .03, bow(k * 4.2) + .1, 2.02), (k * 4.2 + .03, 6.6, 2.02), (k * 4.2 - .03, 6.6, 2.02)], MHD)
    skirt(.0, 1.95, 0, lambda i, j: (MH, MHL)[j % 2])
    lip(0, .42, 0, .22, MHD)
    lip(.4, .12, .0, .14, QB)
    lip(1.72, .26, 0, .2, QB)
    for s in SIDES:
        box((s * 16.45, 1.6, 1.0), (.9, 12.6, 2.0), MH, .05, seg=1)
    for x in (-13.2, -6.8, 0, 6.8, 13.2):                                       # the lamps along the edge
        slope = math.degrees(math.atan(2 * 3.3 * x / 17. ** 2))
        with at((x, bow(x, .02), 1.1), (0, 0, slope)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(.62, 0), (.62, .16), (.46, .22), (.42, .1)], QB, n=14, angle=35)
                lathe([(.44, .1), (.32, .26), (0, .34)], PW, n=12, angle=60)
    box((0, 7.3, 7.6), (33, .8, 11.2), RVX, .05, seg=1)                          # back wall, in front of it the curtain
    folds([(-14, 14, 6.75, z, 1) for z in (2.0, 7, 13.6)], .5, 14, RVD, n=56, tone=lambda i, j: (RVD, RV, RVD, RVX)[j % 4])
    grid([[(x, 7.72, z) for x in (-16.5, -5.5, 5.5, 16.5)][::-1] for z in (2, 15.2)], MHD, 20)
    with at((0, 7.72, 0), (0, 0, 180)):
        for x in (-10.9, 0, 10.9):
            for z, h in ((5.2, 4.6), (10.4, 4.8)):
                panel(x, z, 9.4, h, 0, MH, .1, .3)
    for s in SIDES:
        box((s * 15.6, 4.2, 8.2), (2.6, 6.4, 12.6), MH, .1, seg=1)               # the wings
        with side(s * 16.92, 4.2, 0):
            for z, h in ((5.4, 5.4), (11.6, 5.2)):
                panel(0, z, 4.8, h, 0, MHL, .1, .3)
        X, Y = s * 15.55, -.9                                                   # a column with flutes and brass rings
        box((X, Y, 2.75), (2.9, 2.9, 1.7), MH, .1, seg=1)
        for a in (0, 90 * s):
            with at((X, Y, 0), (0, 0, a)):
                panel(0, 2.75, 2.2, 1.1, -1.45, MHL, .07, .14)
        lathe([(1.42, 3.6), (1.42, 3.85), (1.2, 4.05), (1.32, 4.25), (1.02, 4.5), (1.02, 4.7)], QB, (X, Y, 0), n=18, angle=40)
        n = 24
        ring = lambda z, r: [(X + r * (1 if i % 2 else .9) * cos(2 * pi * i / n), Y + r * (1 if i % 2 else .9) * sin(2 * pi * i / n), z) for i in range(n)]
        grid([ring(4.6, 1.0), ring(12.3, .92)], lambda i, j: QB if j % 4 < 2 else MH, 20, True)
        lathe([(.95, 12.1), (1.2, 12.3), (1.0, 12.5), (1.08, 12.8), (1.5, 13.05), (1.62, 13.3), (1.62, 13.55), (1.3, 13.65), (1.3, 14.4), (1.42, 14.5), (1.42, 14.7), (0, 14.8)], [QB, QB, QBD, QB, QB, QB, QB, MH, QB, QB, MHL], (X, Y, 0), n=18, angle=40)
        curtain_side(s)
    # the bow over the opening
    N = 18
    ztop = lambda x: 13.3 + 2.5 * (1 - (x / 15.) ** 2)
    ys = lambda x: -1.9 - 3.2 * (1 - (x / 15.) ** 2)
    X = between(-14.6, 14.6, N)
    prof = [(.1, -1.95, MHD), (-.1, -1.95, QB), (-.22, -1.75, QB), (-.1, -1.5, MH), (-.1, -.55, QB), (-.3, -.45, QB), (-.38, -.15, QB), (-.2, .05, MHL), (6.5, .05, MHL)]
    rows = [[(x, ys(x) + a if a < 1 else 6.4, ztop(x) + b) for x in X] for a, b, _ in prof]
    grid(rows, lambda i, j: prof[i][2], 35)
    grid([[(x, 6.4, 13.2) for x in X[::-1]], [(x, 6.4, ztop(x) + .05) for x in X[::-1]]], MHD, 20)
    grid([[(x, ys(x) + .1, ztop(x) - 1.95) for x in X], [(x, 6.5, 13.1) for x in X]], RVX, 30, inside=True)       # what one sees from below
    with at((0, ys(0) - .14, ztop(0) - 1.0)):
        for i in range(8):
            a = pi * i / 4
            L, e = (.62 if i % 2 == 0 else .36), .1
            d, q = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
            skin([((d * L, q * e, Vector((0, -.16, 0))), Vector((0, -1, 0))), ((d * L, -q * e, Vector((0, -.16, 0))), Vector((0, -1, 0)))], QBL, 20)
    for a, b in ((-13.2, -5.0), (5.0, 13.2), (-5.9, 5.9)):
        m = (a + b) / 2
        big = abs(m) < 1
        y = -4.5 if big else -3.6
        swag(a, b, y, ztop(m) - (1.9 if big else 2.1), 2.2 if big else 2.5, .7, n=12, rows=4, top=.0)
        grid([[(x, y - .02, ztop(m) - (1.9 if big else 2.1) - .1) for x in (a, m, b)], [(x, y - .02, min(ztop(x), ztop(m)) - .5) for x in (a, m, b)]], RVD, 30)


def drums():
    """A small kit: bass drum, two toms, a snare, a floor tom and two cymbals."""
    def drum(p, r, h, rot=(0, 0, 0), n=14, m="qbs:zglossy", lugs=5):
        with at(p, rot):
            lathe([(0, 0), (r * .96, 0), (r * 1.05, .0), (r * 1.05, .16), (r, .16), (r, h - .16), (r * 1.05, h - .16), (r * 1.05, h), (r * .97, h), (r * .95, h - .05), (0, h - .05)], [BKD_, SVL, SVL, SVL, m, SVL, SVL, SVL, SVL, LN], n=n, angle=35)
            for i in range(lugs):
                with turned(360 * i / lugs + 15, r):
                    box((0, -.05, h / 2), (.1, .12, h * .9), SVL, 0, seg=1)
    drum((0, 1.35, 1.72), 1.62, 1.9, (90, 0, 0), 20, lugs=7)
    lathe([(0, 0), (.4, 0), (.44, .02)], BK_, (0, -.52, 1.72), (90, 0, 0), n=14)
    for s in SIDES:
        sweep([(s * 1.2, -.3, 1.0), (s * 1.9, -.6, 0)], .07, SSL, 5)
        drum((s * .95, .25, 3.6), .82, 1.0, (14, 0, 0))
        sweep([(s * .5, .6, 3.2), (s * .95, .5, 3.9)], .07, SSL, 4, caps=False)
    drum((-2.7, .1, 1.35), 1.0, .62, (6, -6, 0))
    drum((2.75, .6, .75), 1.05, 1.9)
    def stand(x, y, h, feet=1.0, top=.0):
        for a in (30, 150, 270):
            d = dirv(a) * feet
            sweep([(x, y, 1.15), (x + d.x, y + d.y, .06)], .06, SSL, 4)
        sweep([(x, y, .35), (x, y, h)], .065, SSL, 4)
    stand(-2.7, .1, 1.3, .9)
    for s in SIDES:
        stand(s * 3.3, 1.2, 5.3, 1.05)
        with at((s * 3.0, .9, 5.3), (10, -s * 9, 0)):
            lathe([(0, -.02), (1.35, -.1), (1.38, -.07), (.5, .05), (.3, .2), (0, .24)], [QBD, QBD, QB, QBL, QB], n=16, angle=30)
            cyl((0, 0, .3), .09, .2, BKD_, b=0, n=6)
    for a in (0, 120, 240):
        d = dirv(a) * .6
        sweep([(2.75 + d.x * 1.8, .6 + d.y * 1.8, 1.4), (2.75 + d.x * 1.9, .6 + d.y * 1.9, 0)], .06, SSL, 4)
    lathe([(0, 0), (.75, 0), (.8, .1), (.75, .25), (0, .3)], RV, (0, 2.3, 1.5), n=12, angle=50)          # the stool behind it
    sweep([(0, 2.3, 0), (0, 2.3, 1.5)], .1, SSL, 5)
    box((0, .6, .03), (7.4, 4.6, .06), RVD, .02, seg=1)


def sax():
    """An alto saxophone on its stand."""
    G, Gd, Gl = "qbr:zglossy", "qbrD:zglossy", "qbrL:zglossy"
    path = [(p[0] - .45, *p[1:]) for p in curve([(-.55, .1, 5.55), (-.42, .1, 4.4), (-.2, .05, 2.8), (-.02, 0, 1.55), (.2, -.05, 1.02), (.6, -.1, 1.02), (.86, -.12, 1.5), (.98, -.14, 2.3), (1.1, -.16, 2.95)], 3)]
    n = len(path)
    R = [.15 + (.36 - .15) * min(1, i / (n * .62)) for i in range(n)]
    for i in range(n - 5, n):
        R[i] = (.37, .42, .52, .7, .88)[i - n + 5]
    sweep(path, R, G, 9, caps=False, angle=60)
    for t, r in ((2, .2), (6, .19), (9, .17), (12, .17)):
        p = Vector(path[t])
        for g in SIDES:
            with at((p.x + .05 * g, p.y - R[t] - .06, p.z + g * .26), (90, 0, 0)):
                cyl((0, 0, 0), r, .1, Gl, b=0, n=7)
    with at(path[-1], (4, 8, 0)):
        lathe([(.3, -.9), (.5, -.5), (.84, -.02)], Gd, n=12, angle=60, inside=True)
        torus((0, 0, 0), .87, .05, Gl, n=14, k=4)
    with at((-.45, 0, 0)):
        sax_more(G, Gl)


def sax_more(G, Gl):
    sweep(curve([(-.55, .1, 5.5), (-.56, .1, 5.95), (-.3, .0, 6.2), (.1, -.1, 6.12), (.35, -.2, 5.9)], 3), [.13] * 9 + [.1, .09, .08, .08], G, 8, angle=60)
    sweep([(.3, -.18, 5.95), (.62, -.3, 5.72)], [.13, .08], INKY, 7)
    sweep([(-.1, -.28, 4.9), (.2, -.42, 3.1), (.42, -.5, 1.9)], .045, Gl, 4)
    sweep([(-.62, -.12, 4.6), (-.5, -.2, 2.6), (-.2, -.3, 1.6)], .045, Gl, 4)
    for z in (4.1, 3.4, 2.5):
        ico((.0 - (z - 2.5) * .12 + .1, -.45, z), .1, LNL, 1)
    for a in (20, 140, 260):
        d = dirv(a)
        sweep([(.3, .25, .9), (.3 + d.x * 1.0, .25 + d.y * 1.0, .05)], .07, BK_, 4)
    sweep([(.3, .25, .5), (.1, .35, 2.2), (-.1, .1, 2.4)], .07, BK_, 4)
    sweep([(.0, .1, .72), (.3, -.25, .68), (.85, .0, .78)], .08, BK_, 4)


def bass():
    """A double bass on its stand, a little to one side."""
    M, Md, Ml = "qbs:zglossy", "qbsD:zglossy", "qbsL:zglossy"
    with at((.15, .2, .25), (-7, 5, 0)):
        half = [(0, .5), (.75, .52), (1.4, .85), (1.72, 1.5), (1.62, 2.3), (1.2, 2.85), (1.02, 3.2), (1.1, 3.6), (1.32, 4.1), (1.28, 4.75), (.9, 5.25), (.32, 5.5), (0, 5.55)]
        h = curve([(x, 0, z) for x, z in half], 2)
        out = [(p[0], p[2]) for p in h] + [(-p[0], p[2]) for p in h[-2:0:-1]]
        n = len(out)
        mid = Vector((0, 0, 3.0))
        def ring(k, y):
            return [(x * k, y, 3.0 + (z - 3.0) * k) for x, z in out]
        rows = [ring(.55, -1.02), ring(.9, -.84), ring(1.02, -.74), ring(1.02, -.64), ring(.965, -.6), ring(.965, .5), ring(1.02, .54), ring(1.02, .64), ring(.9, .7), ring(.5, .82)]
        F_ = [M, M, Ml, Ml, Md, Ml, Ml, Md, Md]
        bm_rows = rows
        quads = {}
        for i, (a, b) in enumerate(zip(bm_rows, bm_rows[1:])):
            for j in range(n):
                k = (j + 1) % n
                c = (Vector(a[j]) + Vector(b[k])) / 2
                w = Vector((c.x, 0, c.z - 3.0)).normalized()
                w = w * (1 if 2 <= i <= 6 else .25) + Vector((0, (-1 if i < 2 else 1) if i < 2 or i > 6 else (-.5 if i == 2 else 0), 0))
                quads.setdefault(F_[i], []).append(((a[j], a[k], b[k], b[j]), w))
        for m, q in quads.items():
            skin(q, m, 45)
        skin([(rows[0], Vector((0, -1, 0)))], M, 20)
        skin([(rows[-1], Vector((0, 1, 0)))], Md, 20)
        for s in SIDES:                                          # the two f holes
            sweep([(s * .62, -1.02, 3.5), (s * .78, -1.0, 3.3), (s * .6, -1.05, 2.9), (s * .76, -1.0, 2.5), (s * .6, -1.0, 2.34)], .05, INKY, 3, angle=80)
        sweep([(0, -.5, 5.3), (0, -.75, 8.0)], [.24, .17], Md, 6)
        xz([(-.3, 3.5), (.3, 3.5), (.16, 8.0), (-.16, 8.0)], -1.02, .14, INKY, .03)
        sweep([(0, -.75, 8.0), (0, -.7, 8.5), (0, -.5, 8.85), (0, -.55, 9.1), (0, -.75, 9.02)], [.2, .2, .16, .16, .1], M, 6, angle=70)
        for z in (8.2, 8.6):
            for s in SIDES:
                sweep([(0, -.7, z), (s * .55, -.7, z + .05)], .05, GI, 4)
                ico((s * .58, -.7, z + .05), (.08, .05, .16), GI, 0)
        xz([(-.5, 2.75), (.5, 2.75), (.36, 3.05), (-.36, 3.05)], -.95, .42, Ml, .04)
        xz([(-.13, .7), (.13, .7), (.3, 2.1), (-.3, 2.1)], -1.06, .14, INKY, .03)
        for x in (-.18, -.06, .06, .18):
            sweep([(x * 1.1, -1.22, 2.0), (x * 1.6, -1.42, 3.06), (x * .6, -.98, 8.1)], .018, SSL, 3, caps=False, angle=80)
        sweep([(0, -.1, .6), (0, -.1, -.2)], .07, SSL, 5)
    for s in SIDES:
        sweep([(0, .9, .9), (s * 1.3, .9, .08), (s * 1.35, -.6, .08)], .08, BK_, 4)
    sweep([(0, .9, .9), (0, 1.15, 2.9)], .08, BK_, 4)
    sweep([(-.9, .2, .5), (0, 1.0, .62), (.9, .2, .5)], .08, BK_, 4)


MODELS = {"BuffetTable": buffet, "BuffetJelly": jelly, "SilverDome": dome, "DomeLid": lid, "ShowStage": stage, "StageDrums": drums, "StageSax": sax, "StageBass": bass}
