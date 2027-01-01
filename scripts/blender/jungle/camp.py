"""What the last expedition left behind: the jeep, and the camp with the hammock and the coffee machine."""
from junglekit import *  # noqa: F403

OL, OLD, OLL = "jol:jpainted", "jolD:jpainted", "jolL:jpainted"
IR, RU, TI = "jiron:jrusty", "jrust:jrusty", "jtire:rubber"
SEAT, SEATD = "jseat:jhide", "jseatD:jhide"


def jeepwheel(x, y, s, r=1.62, w=1.15, tilt=0.):
    with at((x, y, r), (0, 90 * s + tilt, 0)):
        lathe([(r * .5, -w / 2), (r * .93, -w / 2), (r, -w * .3), (r, w * .36), (r * .64, w / 2), (r * .57, w * .3)], TI, n=12, angle=35)
        lathe([(r * .61, w * .32), (r * .5, w * .44), (r * .42, w * .2), (r * .24, w * .2), (r * .2, w * .48), (0, w * .48)], [OLD, RU, RU, OLD, RU], n=9, angle=35)
        for i in range(9):                                    # the tread
            a = 2 * pi * i / 9
            with at((cos(a) * r, sin(a) * r, 0), (0, 0, math.degrees(a))):
                q, c, h, t = w * .31, (.2 if i % 2 else -.2) * w, r * .13, r * .8
                A, B, C, D = (.11, -h, c - q), (.11, h, c - q), (.11, h, c + q), (.11, -h, c + q)
                E, F, G, H = ((-.2, *v[1:]) for v in (A, B, C, D))
                X, Y = Vector((1, 0, 0)), Vector((0, 1, 0))
                skin([((A, B, C, D), X), ((A, D, H, E), -Y), ((B, C, G, F), Y), ((C, D, H, G), Z), ((A, B, F, E), -Z)], TI, 20)


def lostjeep():
    for s in SIDES:                                           # frame
        span(s * 1.7 - .25, s * 1.7 + .25, -6.3, 6.4, 1.55, 2.1, IR, 0)
    span(-2.0, 2.0, -1.4, 6.2, 2.1, 2.35, OLD, 0)
    # the nose
    ring = lambda y, w, z0, z1, c: [(-w, y, z0), (w, y, z0), (w, y, z1 - c), (w - c, y, z1), (-w + c, y, z1), (-w, y, z1 - c)]
    loft([ring(-6.2, 1.9, 2.3, 4.85, .35), ring(-6.0, 2.0, 2.3, 5.0, .35), ring(-1.9, 2.55, 2.3, 5.4, .4)], OL, 28)
    plank((0, -4.0, 5.24), (.16, 4.1, .1), OLD, 0, (5.6, 0, 0))
    plank((0, -6.25, 3.6), (4.2, .2, 2.5), OLL, 0)
    for i in range(7):
        x = (i - 3) * .3
        skin([(((x - .08, -6.37, 2.8), (x + .08, -6.37, 2.8), (x + .08, -6.37, 4.5), (x - .08, -6.37, 4.5)), Vector((0, -1, 0)))], DARKH)
    for s in SIDES:
        with at((s * 1.55, -6.33, 4.1), (90, 0, 0)):
            lathe([(.52, 0), (.54, .16), (.42, .18)], IR, n=10, angle=35)
            lathe([(.43, .12), (0, .27)], "jcup:jsmooth", n=10, angle=80)
        with at((s * 1.6, -6.33, 3.1), (90, 0, 0)):
            lathe([(.2, 0), (0, .16)], "jredL:jsmooth", n=7, angle=60)
    plank((0, -6.95, 2.15), (7.6, .42, .8), "jst:jrusty", 0)
    for s in SIDES:
        plank((s * 1.7, -6.5, 2.0), (.4, .8, .5), IR, 0)
        box((s * 1.25, -7.2, 2.2), (.3, .22, 1.0), IR, 0)
    for k, (x, z) in enumerate(((1.3, 1.7), (1.35, 1.35), (1.28, 1.0))):
        torus((x, -7.25, z), .17, .06, RU, (90, 90 * (k % 2), 0), n=5, k=3)
    # wings over the front wheels and the body behind
    for s in SIDES:
        arc = [(-6.35, 3.5), (-5.95, 3.95), (-5.0, 4.15), (-2.9, 4.05), (-2.1, 3.3), (-1.5, 2.1), (-1.75, 2.0), (-2.4, 3.1), (-3.1, 3.78), (-5.0, 3.88), (-5.85, 3.7), (-6.2, 3.35)]
        yz(arc, 2.2 if s > 0 else -4.3, 2.1, OL, 0)
        side_ = [(-1.9, 2.0), (1.95, 2.0), (2.35, 3.4), (3.2, 4.1), (4.6, 4.1), (5.6, 3.3), (5.9, 2.2), (6.5, 2.2), (6.5, 5.2), (1.9, 5.2), (1.5, 4.4), (1.1, 3.5), (-.6, 3.5), (-1.0, 4.2), (-1.3, 5.35), (-1.9, 5.4)]
        yz(side_, 2.55 if s > 0 else -2.85, .3, OL, 0)
        yz([(1.95, 2.1), (2.3, 3.35), (3.1, 4.0), (4.7, 4.0), (5.7, 3.2), (6.0, 2.2), (6.3, 2.2), (6.0, 3.45), (4.9, 4.3), (3.0, 4.3), (2.0, 3.55), (1.6, 2.1)], 2.85 if s > 0 else -4.1, 1.25, OL, 0)
        box((s * 2.95, -.2, 1.95), (.9, 3.0, .2), IR, 0)
        box((s * 2.72, 4.2, 5.25), (.42, 4.7, .16), OLD, 0)
        plank((s * 3.05, 6.55, 4.3), (.5, .14, .5), "jred:jsmooth", 0)
    span(-2.6, 2.6, 6.2, 6.5, 2.2, 5.0, OL, 0)
    span(-2.6, 2.6, -1.9, -1.55, 2.4, 5.5, OLD, 0)
    span(-2.7, 2.7, 3.2, 3.4, 2.3, 4.2, OLD, 0)
    span(-2.6, 2.6, 3.4, 6.2, 3.5, 3.7, OLD, 0)
    # seats, wheel, stick
    for s in SIDES:
        box((s * 1.25, .95, 2.95), (1.75, 1.9, .7), SEAT, 0, seg=1)
        box((s * 1.25, 2.35, 4.35), (1.75, .6, 2.6), SEAT, 0, (-12, 0, 0), seg=1)
    with at((1.25, -.55, 4.9), (60, 0, 0)):
        torus((0, 0, 0), .72, .08, DARKH, n=8, k=3)
        for i in range(3):
            bar((0, 0, 0), (.7 * cos(i * 2.094 + .5), .7 * sin(i * 2.094 + .5), 0), .1, DARKH)
    bar((1.25, -.55, 4.9), (1.25, -1.5, 4.3), .14, IR)
    # the windscreen leans back
    with at((0, -1.75, 5.35), (-12, 0, 0)):
        for z in (.1, 2.5):
            plank((0, 0, z), (5.4, .24, .24), OLD, 0)
        for x in (-2.6, 0, 2.6):
            plank((x, 0, 1.3), (.22, .24, 2.6), OLD, 0)
        for x in (-1.3, 1.3):
            p = [(x - 1.18, -.02, .2), (x + 1.18, -.02, .2), (x + 1.18, -.02, 2.4), (x - 1.18, -.02, 2.4)]
            if x > 0:                                         # one pane lost a corner
                p = p[:2] + [(x + 1.18, -.02, 1.5), (x + .6, -.02, 1.8), (x + .45, -.02, 2.4)] + p[3:]
            face(p, "glass"), face([(a, .04, c) for a, _, c in p][::-1], "glass")
            skin([(((x - 1.18, -.05, .2), (x + 1.18, -.05, .2), (x + .7, -.05, .55), (x - .2, -.05, .4), (x - 1.0, -.05, 1.0)), Vector((0, -1, 0)))], MOD)
    sweep(soft([(-2.75, 3.6, 5.2), (-2.75, 3.6, 8.5), (2.75, 3.6, 8.5), (2.75, 3.6, 5.2)], .9, 2), .17, RU, 5, caps=False)
    for s in SIDES:
        bar((s * 2.7, 3.6, 7.6), (s * 2.7, 6.1, 5.2), .24, RU)
    for s in SIDES:
        jeepwheel(s * 3.55, -4.1, s, 1.62, 1.15, 7 if s > 0 else 0)
        jeepwheel(s * 3.5, 4.0, s)
        bar((0, 4.0, 1.6), (s * 3.2, 4.0, 1.6), .4, IR), bar((0, -4.1, 1.6), (s * 3.2, -4.1, 1.6), .4, IR)
    with at((0, 7.05, 3.7), (-90, 0, 0)):                     # the spare one
        lathe([(1.3, -.45), (1.45, -.2), (1.45, .25), (.85, .45), (.8, .2), (0, .2)], [TI, TI, TI, RU, OLD], n=9, angle=35)
    # the jungle has taken it over
    pad((-.9, -4.4, 5.13), 1.2, 1.5, .22, MO, (5, 0, 0), 10)
    pad((1.5, -2.9, 5.3), .9, .8, .2, MO, (5, 0, 0), 9)
    fringe((-4.32, -5.0, 4.05), (-4.32, -2.9, 4.05), 1.2, .9, MO, 5, out=(-1, 0, 0))
    fringe((4.32, -3.1, 4.05), (4.32, -5.3, 4.05), 1.4, 1.1, MO, 5, out=(1, 0, 0))
    fringe((2.9, 5.6, 5.25), (2.9, 3.0, 5.25), .5, 1.2, MO, 5, out=(1, 0, 0))
    fringe((-2.9, 2.6, 5.25), (-2.9, 5.8, 5.25), .5, 1.2, MO, 5, out=(-1, 0, 0))
    creeper([(-2.7, -1.4, 5.6), (-2.6, -1.3, 7.9), (-1.0, -1.3, 8.15), (1.6, -1.3, 8.1), (2.7, -1.2, 7.4)], 19, .8, .08, out=(0, -1, .5), fine=2)
    creeper([(-2.7, 3.5, 6.6), (-2.3, 3.5, 8.6), (0, 3.5, 8.75), (2.3, 3.5, 8.6), (2.75, 3.5, 6.4)], 15, .8, .08, out=(0, -.4, 1), fine=2)
    rosette((-1.3, 4.8, 3.7), 6, 1.9, .9, (LF, LFL, LFD), (40, 66))
    for p, l in (((-3.4, -6.1, 0), 1.6), ((3.0, -6.0, 0), 1.5), ((3.5, -1.2, 0), 1.7), ((-3.5, .2, 0), 1.7), ((3.4, 6.2, 0), 1.5)):
        rosette(p, 5, l, l * .46, (LF, LFD, LFL), (34, 62))


def hammockcamp():
    a, b = Vector((-5.7, .7, 0)), Vector((3.2, 2.3, 0))
    for p, h, t in ((a, 8.9, 2), (b, 9.0, -2)):
        post(tuple(p), .62, h, (WD, WDB)[t > 0], n=9, lean=(0, t))
        for i in range(3):
            torus((p.x + sin(rad(t)) * 7.3, p.y, 7.05 + i * .32), .72, .2, (RP, RPD, RP)[i], n=10, k=4)
    A, B = a + Vector((.75, .1, 7.2)), b + Vector((-.75, -.1, 7.2))
    way = (B - A).normalized()
    out = Vector((way.y, -way.x, 0))
    N, K = 12, 6
    row = []
    for i in range(N + 1):                                    # the cloth
        t = .17 + .66 * i / N
        u = (t - .5) * 2
        c = A.lerp(B, t) - Z * 4.5 * (1 - u * u)
        w = .7 + 1.9 * sin(pi * i / N) ** .7
        row.append([c + out * w * s + Z * (.34 + .5 * sin(pi * i / N)) * (abs(s) ** 2 * 1.5) + Z * .03 * sin(i * 2 + k) for k, s in ((k, -1 + 2 * k / K) for k in range(K + 1))])
    mats = ("jhamR:jcloth", "jhamY:jcloth", "jhamR:jcloth", "jhamY:jcloth", "jhamR:jcloth", "jhamY:jcloth")
    for k in range(K):
        q = [((row[i][k], row[i + 1][k], row[i + 1][k + 1], row[i][k + 1]), Z + out * (-(k - K / 2 + .5) * .4)) for i in range(N)]
        skin(q, mats[k], 60)
        skin([([v - Vector(w).normalized() * .07 for v in p], -Vector(w)) for p, w in q], mats[k], 60)
    for e, r in ((A, row[0]), (B, row[-1])):                  # its strings
        for v in r[::1]:
            sweep([e + Z * .0, v], .055, RP, 3, caps=False)
        lathe([(0, -.28), (.26, -.1), (.26, .12), (0, .3)], RPD, tuple(e), n=6, angle=70)
    # the stump with the coffee machine
    sx, sy = 5.0, -1.0
    n = 18
    g = [rnd.uniform(.9, 1.1) for _ in range(n)]
    rows = []
    for z, r, root_ in ((0, 1.75, .55), (.5, 1.62, .26), (1.4, 1.52, .07), (2.9, 1.5, .0), (3.05, 1.42, 0)):
        rows.append([(sx + cos(2 * pi * i / n) * r * (1 + root_ * (i % 3 == 0) + (.05 if i % 2 else -.04)) * (g[i] * .3 + .7), sy + sin(2 * pi * i / n) * r * (1 + root_ * (i % 3 == 0) + (.05 if i % 2 else -.04)) * (g[i] * .3 + .7), z) for i in range(n)])
    grid(rows, lambda i, j: BK if i < 3 else WDL, 30, True)
    lathe([(1.46, 3.05), (1.0, 3.07), (.96, 3.04), (.5, 3.07), (.46, 3.04), (0, 3.07)], [WDL, "jwdB:jlog", WDL, "jwdB:jlog", WDL], (sx, sy, 0), n=16, angle=30)
    with at((sx + .05, sy + .15, 3.05), (0, 0, -8)):
        M, MD, CH = "jmach:chip", "jmachD:chip", "jchr:shiny"
        box((0, .05, .17), (2.15, 1.75, .34), MD, .07, seg=1)
        plank((0, -.35, .37), (1.7, .85, .07), CH, 0)
        box((0, .6, 1.2), (1.95, .7, 1.8), IR, 0, seg=1)
        for s in SIDES:
            box((s * .96, .42, 1.1), (.2, 1.0, 1.7), M, .05, seg=1)
        box((0, .1, 2.2), (2.2, 1.7, .85), M, .17, seg=1)
        plank((0, .1, 2.66), (1.7, 1.2, .1), CH, 0)
        for s in SIDES:                                       # two glasses for spares on top
            lathe([(.16, 2.7), (.2, 3.0), (.14, 3.02), (0, 2.8)], "jcup:jsmooth", (s * .45, .25, 0), n=7, angle=50)
        for x, r, m in ((-.62, .24, CH), (0, .24, CH), (.62, .17, "g_warm")):
            with at((x, -.74, 2.25), (90, 0, 0)):
                lathe([(r, 0), (r * .95, .07), (r * .74, .08)], m, n=9, angle=35)
                lathe([(0, .06), (r * .76, .06)], "jcup:jsmooth" if m == CH else m, n=9)
        cylb((-.1, -.45, 1.85), (-.1, -.45, 1.5), .26, CH, 8, .04)
        bar((-.1, -.55, 1.62), (-.62, -1.25, 1.55), .17, DARKH)
        sweep([(1.0, -.2, 1.9), (1.25, -.3, 1.75), (1.22, -.35, 1.1)], .07, CH, 4)
        lathe([(.22, .4), (.34, .52), (.37, 1.05), (.31, 1.06), (.28, .9), (0, .88)], ["jcup:ceramic"] * 4 + ["jcof:jsmooth"], (-.1, -.45, 0), n=10, angle=50)
        torus((.3, -.45, .76), .19, .05, "jcup:ceramic", (90, 0, 0), n=7, k=3)
    with at((-5.5, -.35, 7.5)):                               # a lantern on the left post
        bar((0, .5, .1), (0, -.35, .1), .14, IR)
        lantern((0, -.3, .0), .62, IR)
    for p, l, k in (((-5.7, -.4, 0), 1.5, 6), ((-4.9, 1.5, 0), 1.3, 5), ((6.0, -2.2, 0), 1.4, 6), ((3.1, -2.3, 0), 1.3, 5), ((2.4, 2.5, 0), 1.3, 5), ((5.9, .9, 0), 1.3, 5)):
        rosette(p, k, l, l * .44, (LF, LFL, LFD))
    creeper([(-5.6, .05, .1), (-6.1, .0, 1.3), (-5.5, .05, 2.6), (-5.9, .05, 3.8)], 9, .65, .07, out=(0, -1, 0))
    pad((-5.5, .5, 0), 1.35, 1.15, .22, MO, n=9), pad((3.3, 2.2, 0), 1.2, 1.0, .2, MO, n=9), pad((4.4, -2.6, 0), 1.0, .6, .2, MO, n=8)


MODELS = {"LostJeep": lostjeep, "HammockCamp": hammockcamp}
