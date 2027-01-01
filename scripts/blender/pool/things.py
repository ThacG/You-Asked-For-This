"""Benches, rails, lockers, showers, columns, ladders, and the chair of the lifeguard."""
from poolkit import *  # noqa: F403


def tiledcolumn():
    n, r = 14, 1.64
    lathe([(r - .02, 0), (r - .02, 14.6)], GR, n=n, angle=5)
    rows = lambda j: "M" if j < 3 else "M" if j in (17, 18) else "R" if j == 15 else "C"
    gone = {(9, 6), (10, 6), (10, 5), (3, 13), (11, 4)}
    tileround(r, .05, 20, .727, n, rows, miss=.006, skip=lambda i, j: (i, j) in gone)
    for i, j in gone:
        a = 2 * pi * (i + .5) / n
        with at((cos(a) * r * cos(pi / n) * 1.006, sin(a) * r * cos(pi / n) * 1.006, .05 + (j + .5) * .727), (0, 0, math.degrees(a) + 90)):
            face([(-.25, 0, -.28), (.1, 0, -.2), (.27, 0, .22), (-.1, 0, .29)], GRD)
    lathe([(1.62, 14.5), (1.82, 14.62), (1.82, 14.85), (1.72, 15.0), (1.76, 15.4), (1.9, 15.85), (2.16, 16.15), (2.16, 16.85), (2.04, 17), (0, 17)], "pcon:pconc", n=20, angle=38)


def poolladder():
    """The game pulls it to twice its height, so everything is built at its full height and pressed flat."""
    with at((0, 0, 0), (0, 0, 0), (1, 1, .5)):
        for s in SIDES:
            pipe([(s * 1.2, -.55, .1), (s * 1.2, -.55, 15.6), (s * 1.2, .8, 15.6), (s * 1.2, .8, 14.1)], .2, CH, .62, 7, 3)
            flange((s * 1.2, -.55, 0), .34, .28, CHD, n=8)
            flange((s * 1.2, .8, 14.0), .34, .24, CHD, n=8)
            for z in (4.2, 10.4):
                bar((s * 1.2, -.55, z), (s * 1.2, .66, z), .2, CHD)
                with at((s * 1.2, .7, z), (90, 0, 0)):
                    lathe([(.3, 0), (.26, .12), (0, .14)], CHD, n=7, angle=40)
        for i in range(7):
            z = 1.5 + i * 1.95
            plank((0, -.55, z), (2.3, .78, .26), CHD, 0)
            skin([(((x, -.9, z + .15), (x + .22, -.9, z + .15), (x + .22, -.2, z + .15), (x, -.2, z + .15)), Z) for x in [-1.02 + k * .36 for k in range(6)]], CH)


def towelrail():
    for s in SIDES:
        pipe([(s * 2.95, 0, .1), (s * 2.95, 0, 5.45), (s * 2.95, .55, 5.45)], .19, CH, .35, 8)
        flange((s * 2.95, 0, 0), .52, .3, CHD, n=12, bolts=5, bm_=CH)
        with at((s * 2.95, .55, 5.45), (90, 0, 0)):
            lathe([(.5, -.02), (.5, .14), (.38, .24), (.19, .26)], CHD, n=12, angle=35)
            lathe([(.5, -.02), (0, -.02)], CHD, n=12, angle=35, inside=True)
        for z in (1.5, 4.35):
            lathe([(.27, -.2), (.27, .2), (.19, .24)], CHD, (s * 2.95, 0, z), n=8, angle=35)
            lathe([(.19, -.24), (.27, -.2)], CHD, (s * 2.95, 0, z), n=8, angle=35)
    for z, r in ((1.5, .13), (4.35, .13), (5.45, .19)):
        sweep([(-2.95, 0, z), (2.95, 0, z)], r, CH, 8, caps=False)
    towel(-1.35, 4.35, 2.1, 3.5, 1.7, TM, r=.2)
    towel(1.35, 4.35, 2.0, 2.7, 2.3, TR, r=.2)


def poolbench():
    """Without a back: it is vaulted over, and 2.4 studs leave no room for one."""
    for s in SIDES:
        x = s * 3.35
        with at((x, -.3, 0), (0, 0, 90)):
            arch_ = [(-1.2, 0), (-.72, 0), (-.5, .62), (-.2, .98), (.2, .98), (.5, .62), (.72, 0), (1.2, 0), (1.02, .7), (.98, 1.42), (-.98, 1.42), (-1.02, .7)]
            xz(arch_, .24, .48, MI, .07)
            xz([(-.95, 1.05), (.95, 1.05), (.95, 1.5), (-.95, 1.5)], .32, .64, MID, .06)
            for q in SIDES:
                box((q * .97, 0, .1), (.72, .74, .2), BRD, .05, seg=1)
        for y in (-1.15, -.3, .55):
            lathe([(.13, 1.79), (.1, 1.86), (0, 1.88)], BR, (x, y, 0), n=7, angle=60)
    bar((-3.3, -.3, .8), (3.3, -.3, .8), .16, BRD)
    for k, y in enumerate((-1.16, -.59, -.02, .55)):
        box((0, y, 1.64), (9, .5, .3), PLANKS[k], .09, seg=2)
    # a folded towel, and a second one on it
    for (x, y, z, w, d, h, t, m) in ((1.9, -.35, 1.79, 1.9, 1.5, .34, 10, TR), (1.95, -.3, 2.11, 1.7, 1.35, .28, 2, TM)):
        with at((x, y, z), (0, 0, t)):
            for i in range(7):
                a, b = -w / 2 + w * i / 7, -w / 2 + w * (i + 1) / 7
                mat = m if i % 2 else TW
                prof = [(d / 2, 0), (d / 2, h * .46), (d / 2 - .1, h * .5), (d / 2, h * .56), (d / 2 - .03, h * .9), (d / 2 - .15, h), (-d / 2 + .12, h), (-d / 2, h * .75), (-d / 2, h * .25), (-d / 2 + .1, 0)]
                q = [((Vector((a, p[0], p[1])), Vector((b, p[0], p[1])), Vector((b, r[0], r[1])), Vector((a, r[0], r[1]))), Vector((0, (p[0] + r[0]) / 2, (p[1] + r[1]) / 2 - h / 2 + .001))) for p, r in zip(prof, prof[1:])]
                skin(q, mat, 50)
                for e, s in ((a, -1), (b, 1)):
                    if (i == 0 and s < 0) or (i == 6 and s > 0):
                        skin([(tuple(Vector((e, *p)) for p in prof), Vector((s, 0, 0)))], mat, 10)


def locker(x0, x1):
    """A closed door with slits and a brass handle."""
    w = x1 - x0
    x = (x0 + x1) / 2
    xz(rounded(w - .16, 7.6, .1, 1, x, .72), -1.3, .17, CO, .05)
    lockerface(x, -1.47)


def lockerface(x, y, k=1):
    for i in range(3):
        box((x - .1 * k, y - .03, 7.55 - i * .28), (1.15, .1, .13), COD, .03, (30, 0, 0), seg=1)
    hx = x + k * .62
    xz(rounded(.38, 1.0, .1, 2, hx, 3.9), y, .06, BRD, .02)
    sweep(soft([(hx, y - .03, 4.1), (hx, y - .24, 4.2), (hx, y - .24, 4.6), (hx, y - .03, 4.7)], .1, 2), .075, BR, 5)
    for z in (1.4, 7.3):
        box((x - k * 1.1, y, z), (.12, .1, .6), BRD, 0)


def poollockers():
    y0, y1 = -1.3, 1.5
    W = 4.95
    xs = [-4.8, -2.4, 0, 2.45, 4.8]
    box((0, .1, 8.7), (9.9, 2.9, .6), CO, .16, seg=2)
    box((0, .1, .58), (9.8, 2.8, .32), COD, .06, seg=1)
    for s in SIDES:
        box((s * (W - .09), .1, 4.6), (.18, 2.8, 8.0), CO, .05, seg=1)
    span(-4.85, 4.85, y1 - .14, y1, .6, 8.5, CO, .03)
    for x in xs[1:4]:
        span(x - .09, x + .09, y0 - .1, y1 - .1, .7, 8.45, CO, .03)
    span(-4.8, 2.45, y0, y0 + .06, .7, 8.45, COD, 0)
    for a, b in zip(xs[:3], xs[1:4]):
        locker(a, b)
    # the one that is open behind its leaf
    a, b = 2.54, 4.78
    tan = "ptC4:pcoat"
    skin([(((a, 1.3, .75), (b, 1.3, .75), (b, 1.3, 8.4), (a, 1.3, 8.4)), Vector((0, -1, 0))), (((a, -1.2, .76), (b, -1.2, .76), (b, 1.3, .76), (a, 1.3, .76)), Z),
          (((a, -1.2, .76), (a, 1.3, .76), (a, 1.3, 8.4), (a, -1.2, 8.4)), Vector((1, 0, 0))), (((b, -1.2, .76), (b, 1.3, .76), (b, 1.3, 8.4), (b, -1.2, 8.4)), Vector((-1, 0, 0)))], tan, 5)
    for z in (1.9, 6.9):
        box(((a + b) / 2, .1, z), (b - a, 2.3, .14), PWC, .03, seg=1)
    for s in SIDES:
        sweep(soft([((a + b) / 2, 1.2, 6.2), ((a + b) / 2 + s * .12, .95, 5.75), ((a + b) / 2 + s * .35, .85, 5.7), ((a + b) / 2 + s * .4, .8, 6.0)], .15, 2), .06, BR, 5)
    box(((a + b) / 2, 1.25, 6.25), (.5, .1, .4), BRD, 0)
    box((3.6, .2, 2.25), (1.3, 1.1, .55), TR, .18, seg=2)     # somebody forgot a towel
    for x in (-4.6, -2.4, 0, 2.4, 4.6):
        for y in (-1.05, 1.2):
            box((x, y, .23), (.34, .34, .46), COD, .05, seg=1)
            box((x, y, .05), (.46, .46, .1), BRD, 0)


def lockerleaf():
    """The fourth door. Its origin is the lower corner at the hinge, it reaches to the right and up."""
    xz(rounded(2.2, 7.5, .1, 1, 1.17, .04), .08, .18, CO, .05)
    xz(rounded(1.9, 7.1, .1, 1, 1.17, .24), .14, .07, COD, .02)
    with at((0, 0, -.7)):
        lockerface(1.17, -.1)
    for z in (.7, 3.8, 6.9):
        lathe([(0, -.3), (.09, -.3), (.09, .3), (0, .3)], BRD, (.03, -.06, z), n=6, angle=40)


def showercolumn():
    c = 1.02
    tilebox(-2, 2, -2, 2, 0, .5, .5, lambda j: "M", top="C", miss=.01)
    for s in SIDES:                                           # the raised edge of the tray
        for p, d in (((0, s * 1.86, .55), (4.0, .28, .22)), ((s * 1.86, 0, .55), (.28, 3.44, .22))):
            box(p, d, "ptC:ptile", 0, seg=1)
    rows = lambda j: "M" if j < 3 else "R" if j == 3 else "M" if j >= 15 else "C"
    tilebox(-c, c, -c, c, .5, 9.9, .55, rows, top="M", miss=.008, skip=lambda s, i, j: (s, i, j) in (("F", 2, 7), ("F", 2, 8), ("R", 1, 11)))
    for s in SIDES:
        with at((0, 0, 0), (0, 0, 0 if s > 0 else 180)):
            flange((c, 0, 8.5), .32, .14, BRD, (0, 90, 0), 10)
            pipe([(c, 0, 8.5), (1.3, 0, 8.5), (1.42, 0, 9.35), (1.95, 0, 9.35), (1.95, 0, 8.7)], .11, BR, .34, 7, 4)
            lathe([(.1, 8.8), (.16, 8.62), (.34, 8.5), (.56, 8.36), (.56, 8.24), (.5, 8.2)], [BR, BR, BR, BRL, BRD], (1.95, 0, 0), n=14, angle=40)
            lathe([(0, 8.21), (.5, 8.21)], BRD, (1.95, 0, 0), n=14, inside=True)
            for a in range(7):
                bulb((1.95 + cos(a * 1.05) * (.3 if a else 0), sin(a * 1.05) * (.3 if a else 0), 8.2), .05, DK)
            for y in (-.42, .42):                             # two taps
                with at((c, y, 4.4), (0, 90, 0)):
                    lathe([(.24, 0), (.24, .1), (.12, .16), (.12, .5), (0, .56)], [BRD, BRD, BR, BRL], n=8, angle=40)
                    for k in range(4):
                        q = pi / 4 + k * pi / 2
                        bar((0, 0, .46), (cos(q) * .28, sin(q) * .28, .46), .09, BR)
                        bulb((cos(q) * .3, sin(q) * .3, .46), .07, BRL if y > 0 else CO)
            pipe([(c + .1, 0, 4.4), (c + .1, 0, 8.4)], .08, BR, k=6)
            bar((c + .1, -.42, 4.4), (c + .1, .42, 4.4), .14, BR)
            box((c + .2, 0, 3.0), (.36, .8, .1), BR, .03, seg=1)
            box((c + .2, .05, 3.17), (.26, .44, .24), "pice3:pcream", .1, seg=2)
    for a in range(1):
        lathe([(.34, .56), (.34, .6), (.28, .62), (0, .6)], BRD, (0, -1.45, 0), n=12, angle=40)
        for k in range(6):
            bulb((cos(k * 1.05) * .18, -1.45 + sin(k * 1.05) * .18, .61), .045, DK)


def lifeguardchair():
    top = 6.8
    legs = []
    for s in SIDES:
        for y0, y1 in ((-2.55, -1.75), (3.2, 2.75)):
            a, b = Vector((s * 2.75, y0, 0)), Vector((s * 2.15, y1, 8.45 if y1 < 0 else 10.3))
            chunk(a, b, .54, WH, .06)
            legs.append((a, b))
    P = lambda k, z: legs[k][0].lerp(legs[k][1], z / legs[k][1].z)
    for z in (1.15, 2.6, 4.05, 5.35):                          # the ladder in front
        a, b = P(0, z), P(2, z)
        box(((a.x + b.x) / 2, a.y - .1, z), (b.x - a.x + .55, .55, .32), WH if z != 2.6 else WHD, .05, seg=1)
    for s, (f, r) in zip(SIDES, ((0, 1), (2, 3))):
        for z in (1.6, 4.6):
            a, b = P(f, z), P(r, z + .1)
            chunk(a + Vector((s * .1, -.2, 0)), b + Vector((s * .1, .2, 0)), .32, WHD, .05)
        chunk(P(f, 1.7) + Vector((s * .18, 0, 0)), P(r, 4.6) + Vector((s * .18, 0, 0)), .26, WH, .04)
    a, b = P(1, 3.2), P(3, 3.2)
    chunk(a, b, .32, WHD, .05)
    for i in range(5):                                         # the seat
        box((0, -2.0 + i * 1.0, top - .14), (4.5, .92, .26), (WH, WHD, WH)[i % 3], .06, seg=1)
    for y in (-2.1, 2.5):
        box((0, y, top - .45), (4.4, .3, .4), WHD, .05, seg=1)
    for i in range(5):                                         # its back leans a little
        x = -1.72 + i * .86
        with at((x, 2.62, top + 1.85), (-5, 0, x * -1.2)):
            xz([(-.38, -1.9), (.38, -1.9), (.38, 1.75 - abs(i - 2) * .12), (.25, 1.9 - abs(i - 2) * .12), (-.25, 1.9 - abs(i - 2) * .12), (-.38, 1.75 - abs(i - 2) * .12)], .1, .2, WHD if i in (1, 4) else WH, .04)
    for z in (top + .7, top + 2.7):
        box((0, 2.86, z), (4.5, .22, .4), WHD, .05, seg=1)
    for s in SIDES:
        box((s * 2.35, .1, 8.55), (.8, 5.0, .24), WH, .08, seg=1)
        for y in (-1.8, 2.5):
            with side(s * 2.45, y, 7.9):
                disc((0, -.2, 0), .11, BRD, 6)
    box((0, -2.9, 1.15), (2.6, .7, .2), WH, .05, seg=1)
    # the umbrella leans over the seat
    tip = Vector((0, .25, 12.55))
    pipe([(0, 3.16, 6.2), (0, 3.16, 11.1), tuple(tip)], .12, BR, .9, 8, 4)
    for z in (top + .7, top + 2.7):
        box((0, 3.1, z), (.5, .5, .3), BRD, .05, seg=1)
    with at(tuple(tip), (4, 0, 0)):
        n, R = 8, 3.0
        prof = [(.0, .42), (1.05, .25), (2.1, -.3), (R, -1.25)]
        for i in range(n):
            a0, a1, am = (2 * pi * (i + k) / n for k in (0, 1, .5))
            m = CLR if i % 2 else CLW
            p = lambda a, r, z, f=1.: Vector((cos(a) * r * f, sin(a) * r * f, z))
            q, u = [], []
            for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
                for s0, s1 in ((a0, am), (am, a1)):
                    f0, f1 = (1 if s0 != am else .95), (1 if s1 != am else .95)
                    f = (p(s0, r0, z0, f0), p(s1, r0, z0, f1), p(s1, r1, z1, f1), p(s0, r1, z1, f0))
                    q.append((f, Vector((cos(am), sin(am), 1.4))))
                    u.append(([v - Vector((0, 0, .06)) for v in f], Vector((-cos(am), -sin(am), -1.4))))
            skin(q, m, 30), skin(u, m, 30)
            e0, e1, em = p(a0, R, -1.25), p(a1, R, -1.25), p(am, R, -1.25, .95)
            d = Vector((0, 0, -.5))
            flap = (e0, em, e1, e1 + d * .7, em + d * 1.15, e0 + d * .7)
            o = Vector((cos(am), sin(am), .1))
            skin([(flap, o)], m, 30), skin([([v - o * .05 for v in flap], -o)], m, 30)
            sweep([p(a0, .1, .3), p(a0, 2.1, -.4), p(a0, R, -1.3)], .035, BRD, 3, caps=False)
        lathe([(.2, .36), (.13, .5), (.2, .62), (.12, .8), (0, .84)], BR, n=8, angle=50)
    # his whistle hangs on the arm
    x, y = 2.84, -1.9
    sweep([(x - .25, y - .2, 8.7), (x, y - .2, 8.55), (x + .05, y - .1, 7.6), (x + .05, y, 6.75), (x + .05, y + .1, 7.6), (x, y + .2, 8.55), (x - .25, y + .2, 8.7)], .05, "pred:pcanvas", 4)
    with at((x + .05, y, 6.45), (0, 90, 0)):
        lathe([(0, -.17), (.32, -.17), (.32, .17), (0, .17)], BR, n=10, angle=40)
    box((x + .05, y - .38, 6.64), (.3, .6, .24), BR, .03, seg=1)
    torus((x + .05, y, 6.75), .07, .03, BRD, (0, 90, 0), n=6, k=3)


def bathplug():
    lathe([(3.85, 0), (4.0, .12), (4.42, 1.72), (4.38, 1.92), (4.2, 2.0), (3.75, 2.0), (3.62, 1.93), (0, 1.93)], [RBD, RB, RBL, RBL, RBL, RBD, RB], n=32, angle=38)
    for z, r in ((.55, 4.13), (.95, 4.24)):                    # ribs that seal
        lathe([(r - .1, z - .12), (r + .14, z), (r - .04, z + .12)], RBL, n=32, angle=60)
    lathe([(1.45, 1.9), (1.45, 2.06), (1.3, 2.16), (.8, 2.18), (.62, 2.3), (.4, 2.62), (0, 2.66)], [BRD, BRD, BR, BRD, BR, BR], n=18, angle=35)
    for i in range(6):
        a = 2 * pi * i / 6
        bulb((cos(a) * 1.08, sin(a) * 1.08, 2.17), .13, BRL)
    with at((0, 0, 3.2), (90, 0, 90)):
        torus((0, 0, 0), .62, .2, BR, n=18, k=8)
    for a, l in ((40, 3.4), (160, 2.9), (265, 3.2)):           # cracks of old rubber
        d = dirv(a)
        n = d.cross(Z)
        q = [Vector((0, 0, 1.945)) + d * r + n * w for r, w in ((1.6, .0), (2.3, .16), (l, .05))]
        sweep(q, [.05, .07, .02], RBD, 3, caps=False)


def plugchain():
    """Its origin is the middle of the plug's top. Lies over the edge and ends on the floor."""
    path = curve([(0, 0, 1.2), (0, -.95, 1.0), (.1, -1.9, .32), (.3, -3.2, .22), (.25, -4.25, .2), (.1, -4.95, -.35), (.05, -5.3, -1.25), (-.15, -5.95, -1.76), (-.75, -6.7, -1.78), (-.2, -7.15, -1.78), (.7, -6.9, -1.78)], 10)
    P = [Vector(p) for p in path]
    d = [0]
    for a, b in zip(P, P[1:]):
        d.append(d[-1] + (b - a).length)
    def where(s):
        for i in range(len(d) - 1):
            if s <= d[i + 1]:
                return P[i].lerp(P[i + 1], (s - d[i]) / (d[i + 1] - d[i])), (P[i + 1] - P[i]).normalized()
        return P[-1], (P[-1] - P[-2]).normalized()
    n = 11
    step = (d[-1] - .5) / (n - 1)
    for i in range(n):
        c, way = where(.25 + i * step)
        x = way.cross(Z).normalized()
        u = (x if i % 2 else x.cross(way)).normalized()
        u = (u + (x.cross(way) if i % 2 else x) * .25).normalized()
        L, W, r = step * .7, .34, .15
        ring_ = [c + way * (L - .27 if cos(t) > 0 else -(L - .27)) * (abs(cos(t)) > .01) + (way * cos(t) + u * sin(t)) * W for t in (2 * pi * (k + .5) / 10 for k in range(10))]
        sweep([tuple(p) for p in ring_], r, (BRD, COP, BRD, BR)[i % 4], 5, closed=True)


MODELS = {"TiledColumn": tiledcolumn, "PoolLadder": poolladder, "TowelRail": towelrail, "PoolBench": poolbench, "PoolLockers": poollockers, "LockerLeaf": lockerleaf,
          "ShowerColumn": showercolumn, "LifeguardChair": lifeguardchair, "BathPlug": bathplug, "PlugChain": plugchain}
