"""What stands between the rides: the queue, the lever, popcorn, lamps, information."""
from fairkit import *  # noqa: F403


def queuepost():
    lathe([(.5, 0), (.5, .16), (.44, .24), (.3, .3), (.2, .42), (.2, .52), (.14, .58), (.14, 2.7), (.2, 2.76), (.2, 2.9), (.13, 2.98), (.13, 3.2)] + [(.34 * cos(rad(a)), 3.5 + .34 * sin(rad(a))) for a in (-62, -30, 0, 30, 60)] + [(0, 3.85)],
          [QBD, QB, QB, QB, QB, QB, GI, QB, QB, QB, GI, QB, QB, QB, QB, QB, QB], n=12, angle=45)
    for a in (0, 90, 180, 270):
        with at((0, 0, 0), (0, 0, a)):
            box((.2, 0, 2.83), (.16, .16, .12), QBD, 0, seg=1)


def queueribbon():
    """Eight studs of velvet between two posts. The pivot is .9 below its ends, it sags lower than that."""
    low = lambda x: -.35 + 1.22 * (math.cosh(x / 3.5 * 1.5) - 1) / (math.cosh(1.5) - 1)      # it hangs like a chain
    sweep([(x, 0, low(x)) for x in between(-3.42, 3.42, 10)], .225, RV, 6, caps=False, angle=100)
    for s in SIDES:
        a, b = Vector((s * 3.3, 0, low(3.3))), Vector((s * 3.66, 0, low(3.66)))           # a brass cap, and the hook that holds it to the collar of the post
        d = (b - a).normalized()
        sweep([a, a + d * .1, a + d * .32, a + d * .44, a + d * .5], [.3, .27, .24, .14, .05], QB, 6, angle=40)
        sweep([a + d * .44, (s * 3.84, 0, .98), (s * 3.96, 0, .93), (s * 3.9, 0, .8)], .05, QB, 3, angle=80)


def ridelever():
    """A yellow box with a slot for the lever. Red: it runs. Green: get in."""
    rbox((0, 0, 0), (4.0, 3.0, .7), GRD_, .16, .1, seg=1, bseg=1)
    b, w = .12, 1.6
    xz([(-w, .7), (w, .7), (w, 2.75), (w - .35, 3.15), (-w + .35, 3.15), (-w, 2.75)], 1.2, 2.4, YE, .1)
    # the slot with its iron rim
    plane([(-.5, -1.0, 3.165), (.5, -1.0, 3.165), (.5, 1.0, 3.165), (-.5, 1.0, 3.165)], DARKEST, (0, 0, 1))
    for s in SIDES:
        box((s * .6, 0, 3.17), (.2, 2.3, .18), IO, .04, seg=1), box((0, s * 1.06, 3.17), (1.3, .2, .18), IO, .04, seg=1)
        # cheeks that keep fingers out
        P = [(-1.18, 3.1), (1.18, 3.1)] + [(1.18 * cos(pi * i / 8), 3.16 + .78 * sin(pi * i / 8)) for i in range(1, 8)]
        yz(P, s * .88 - .12, .24, YE, .05)
        for y, z in ((-.62, 3.4), (.62, 3.4), (0, 3.68)):
            with side(s * 1.0):
                stud(y, 0, z, .11, IOL, 5)
        for y in (-1.26, 1.26):                                                 # irons at the foot
            box((s * 1.2, y, .95), (.42, .16, .5), IO, .03, seg=1)
            stud(s * 1.2, -1.34, .98, .1, IOL, 5)
        for z in (.98, 2.6):
            with side(s * w):
                for y in (-.9, .9):
                    stud(y, 0, z, .11, IOL, 5)
        stud(s * 1.35, -1.2, 2.6, .11, IOL, 5)
        # lamps
        with at((s * .68, -1.2, 1.9), (90, 0, 0)):
            lathe([(.5, 0), (.5, .12), (.4, .2), (.36, .16)], QB, n=12, angle=40)
            lathe([(.37, .14), (.33, .3), (.18, .42), (0, .46)], "g_red" if s < 0 else "g_mint", n=12, angle=80)
    with at((0, 1.2, 0), (0, 0, 180)):                                         # the hatch behind, with a cable that goes down
        box((0, -.04, 1.9), (1.9, .14, 1.5), YED, .04, seg=1)
        studs([(x, z) for x in (-.8, .8) for z in (1.32, 2.48)], -.11, .1, IOL)
        box((0, -.13, 1.9), (.5, .12, .16), IO, .03, seg=1)
        sweep([(1.25, -.1, 1.6), (1.25, -.22, 1.2), (1.25, -.22, .66)], .1, IO, 5, angle=70)
    for x in (-1.75, 1.75):
        for y in (-1.25, 1.25):
            lathe([(.14, .68), (.14, .84), (0, .88)], IOL, (x, y, 0), n=6, angle=40)


def leverarm():
    """It turns around its lower end. The lower half is a fork, so that it can swing past the pole of the sign."""
    sweep(soft([(-.36, 0, -.1), (-.36, 0, 1.75), (.36, 0, 1.75), (.36, 0, -.1)], .34, 3), 1, IO, section=[(x * .14, y * .17) for x, y in ((-1, -.6), (-.6, -1), (.6, -1), (1, -.6), (1, .6), (.6, 1), (-.6, 1), (-1, .6))], angle=40)
    lathe([(.3, 1.6), (.3, 1.98), (.21, 2.1), (.19, 2.9)], [IOL, IOL, IO], n=10, angle=35)                    # the bar sits in a sleeve
    for s in SIDES:
        with at((0, 0, 1.79), (0, 0, 0 if s < 0 else 180)):
            stud(0, -.29, 0, .09, TIL, 6)
    lathe([(.21, 2.86), (.29, 2.92), (.29, 3.02), (.22, 3.08), (.27, 3.16), (.27, 3.22)], QB, n=12, angle=40)
    lathe([(.25, 3.2)] + [(.44 * cos(rad(a)), 3.55 + .44 * sin(rad(a))) for a in (-46, -26, -6, 14, 34, 54, 72)] + [(0, 3.99)], "yrd:ygloss", n=14, angle=80)
    with at((0, 0, 0), (0, 90, 0)):
        for s in SIDES:
            cyl((0, 0, s * .36), .27, .24, IOL, b=0, n=10)
        cyl((0, 0, 0), .12, 1.1, TI, b=0, n=6)


def wagonwheel(x, y, z, r, s):
    with at((x, y, z), (0, 0, 0 if s < 0 else 180)):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(r - .2, -.1), (r - .2, .1), (r, .12), (r, -.12), (r - .2, -.1)], [RDD, QB, IOD, QB], n=14, angle=30)
            lathe([(.32, -.1), (.32, .14), (.16, .24), (0, .26)], QB, n=8, angle=40)
        spokes(r - .18, .3, .2, 8, RD, .08, 0, pi / 8, 4)


def popcorn(p, n, seed):
    for i in range(n):
        a, k = i * 2.4, math.sqrt((i + .4) / n)
        x, y = 2.15 * k * cos(a), 1.2 * k * sin(a)
        z = 1.15 * (1 - k * k * .8)
        ico((p[0] + x, p[1] + y, p[2] + z), rnd.uniform(.3, .42), rnd.choice(("ypc:zglossy", "ypc:zglossy", "ypcD:zglossy")), 0, rot=(rnd.uniform(0, 360), rnd.uniform(0, 360), 0), angle=80)


def snackcart():
    """Popcorn under a parasol, on four wheels."""
    x0, y0 = 2.9, 1.75
    box((0, 0, 1.75), (2 * x0 + .3, 2 * y0 + .3, .3), RDD, .07, seg=1)
    for a, w, n in ((0, x0, 9), (180, x0, 9), (90, y0, 5), (270, y0, 5)):
        with at((0, 0, 0), (0, 0, a)):
            planked(-w, w, 1.85, 4.35, -(y0 if w == x0 else x0), n, RD, CM, lift=.05, gap=.02)
    for s in SIDES:
        for t in SIDES:
            box((s * x0, t * y0, 3.05), (.34, .34, 2.6), RDB, .06, seg=1)
    box((0, 0, 4.5), (2 * x0 + .7, 2 * y0 + .7, .32), RDB, .1, seg=1)
    box((0, -y0 - .3, 4.5), (2 * x0 + .6, .14, .16), QB, 0, seg=1)
    for s in SIDES:
        for x in (-1.85, 1.85):
            wagonwheel(x, s * 2.3, 1.5, 1.5, s)
        sweep([(-1.85, s * 2.2, 1.5), (-1.85, 0, 1.5)], .1, IO, 4, caps=False), sweep([(1.85, s * 2.2, 1.5), (1.85, 0, 1.5)], .1, IO, 4, caps=False)
        sweep([(-2.9, s * 1.35, 4.15), (-3.9, s * 1.35, 4.3)], .11, QB, 5, angle=70)
    sweep([(-3.95, -1.7, 4.3), (-3.95, 1.7, 4.3)], .17, WO, 6, angle=70)
    for s in SIDES:
        ico((-3.95, s * 1.75, 4.3), .22, QB, 1)
    # the glass box
    gx, gy, z0, z1 = 2.45, 1.45, 4.66, 8.15
    for s in SIDES:
        for t in SIDES:
            box((s * gx, t * gy, (z0 + z1) / 2), (.2, .2, z1 - z0), QB, .03, seg=1)
        box((0, s * gy, z0 + .1), (2 * gx, .24, .2), QB, 0, seg=1), box((s * gx, 0, z0 + .1), (.24, 2 * gy, .2), QB, 0, seg=1)
        plane([(-gx, s * gy, z0), (gx, s * gy, z0), (gx, s * gy, z1), (-gx, s * gy, z1)], "glass", (0, s, 0))
        plane([(s * gx, -gy, z0), (s * gx, gy, z0), (s * gx, gy, z1), (s * gx, -gy, z1)], "glass", (s, 0, 0))
    box((0, 0, z1 + .1), (2 * gx + .4, 2 * gy + .4, .3), QB, .08, seg=1)
    with at((0, 0, z0 + .05), scale=(1, 1, .78)):
        ico((0, 0, -.1), (2.35, 1.35, 1.35), "ypcD:zglossy", 2, .1, 1.5)
    popcorn((0, 0, z0 + .02), 30, 4)
    # the kettle and its lamps
    lathe([(0, 6.35), (.6, 6.38), (.74, 6.55), (.74, 7.05), (.82, 7.1), (.68, 7.16), (0, 7.26)], GI, (.3, 0, 0), n=10, angle=40)
    sweep([(.3, 0, 7.2), (.3, 0, 8.1)], .08, IO, 4, caps=False)
    for s in SIDES:
        sweep([(.3 + s * .72, 0, 6.65), (.3 + s * 1.05, 0, 6.75), (.3 + s * 1.05, 0, 7.05)], .06, QB, 4, angle=80)
    for x in (-1.5, 1.9):
        bulb((x, 0, 7.95), .32, (0, 0, -1), n=8)
    # the parasol
    n, rx, ry = 16, 4.35, 2.95
    prof = [(1.0, 8.55), (.93, 9.15), (.75, 9.85), (.46, 10.35), (.1, 10.6)]
    P = lambda k, z, i: Vector((rx * k * cos(2 * pi * i / n + pi / n), ry * k * sin(2 * pi * i / n + pi / n), z))
    grid([[P(k, z, i) for i in range(n + 1)] for k, z in prof], lambda i, j: (RDC, CRC)[j % 2], 50)
    skin([((P(1, 8.56, i), P(1, 8.56, i + 1), Vector((0, 0, 8.56))), -Z) for i in range(n)], "ycrD:qlinen", 60)
    for i in range(n):
        a, b = P(1, 8.62, i), P(1, 8.62, i + 1)
        o = ((a + b) / 2)
        o.z = 0
        low = [b.lerp(a, t) * 1.0 - Z * d for t, d in ((0, .4), (.25, .66), (.5, .76), (.75, .66), (1, .4))]
        low = [Vector((v.x * 1.015, v.y * 1.015, v.z)) for v in low]
        skin([([a, b] + low, o.normalized())], (RDC, CRC)[i % 2], 20), skin([([v * 1 - o.normalized() * .04 for v in [a, b] + low], -o.normalized())], (RDCD, "ycrD:qlinen")[i % 2], 20)
    lathe([(.5, 10.5), (.36, 10.66), (.12, 10.7)], QB, n=8, angle=50)
    ballknob((0, 0, 10.62), .2, QB, 8)


def bulblamp():
    """Cast iron, painted green every other year, with a big round bulb."""
    G, GD, GL = LGR, LGRD, LGRL
    lathe([(1.2, 0), (1.2, .3), (1.05, .42), (.93, .92)], G, n=8, angle=30)
    lathe([(.93, .9), (.84, 2.9)], GD, n=8, angle=20)
    for i in range(8):                                                       # a frame on each of the eight sides
        with turned(45 * i + 22.5):
            k = cos(pi / 8)
            O = [(-.27, 1.1), (.27, 1.1), (.25, 2.35), (.12, 2.62), (-.12, 2.62), (-.25, 2.35)]
            with at((0, -.9 * k, 0), (-2.3, 0, 0)):
                ringplate([(x * 1.0, z) for x, z in O], [(x * .58, 1.1 + (z - 1.1) * .84 + .12) for x, z in O], .03, .1, GL, .02)
    lathe([(.98, 2.88), (1.02, 3.02), (.9, 3.2), (.62, 3.4), (.55, 3.75)], [GL, G, G, G], n=12, angle=40)
    lathe([(.68, 3.72), (.72, 3.84), (.64, 3.98), (.46, 4.05)], QB, n=12, angle=50)
    lathe([(.52, 4.0), (.56, 4.5), (.47, 4.95), (.38, 9.9), (.42, 10.2)], [G, GL, G, G], n=10, angle=40)
    lathe([(.5, 10.15), (.54, 10.28), (.46, 10.42), (.3, 10.5)], QB, n=12, angle=50)
    lathe([(.3, 10.45), (.34, 10.9), (.62, 11.3), (.66, 11.5)], [G, GL, G], n=10, angle=50)
    lathe([(.74, 11.45), (.8, 11.6), (.72, 11.78), (.6, 11.84)], QB, n=12, angle=50)
    for s in SIDES:                                                          # where the ladder leans
        sweep([(s * .3, 0, 9.6), (s * 1.0, 0, 9.6)], .07, G, 5, angle=70), ico((s * 1.05, 0, 9.6), .14, QB, 1)
    R, c = 1.5, 13.18
    lathe([(R * cos(rad(a)), c + R * sin(rad(a))) for a in (-64, -42, -20, 2, 24, 46, 68)] + [(0, c + R)], "g_shell", n=16, angle=80)
    lathe([(.3, 11.84), (.34, 12.3), (.74, 12.62), (.9, 13.18), (.72, 13.72), (.36, 14.02), (0, 14.1)], "g_core", n=10, angle=85)
    lathe([(.3, 14.6), (.26, 14.74), (.1, 14.8), (.1, 14.9), (0, 15.0)], QB, n=8, angle=50)


def infodesk():
    """Information. Nobody is there, but a small bear is standing in."""
    X, Y, H = 4.0, 2.4, 8.0
    rbox((0, 0, 0), (2 * X + .5, 2 * Y + .5, .5), CMD, .1, .08, seg=1, bseg=1)
    ms = (BU, BUB, BU, BUD)
    wx0, wx1, wz0, wz1 = -3.0, 3.0, 3.9, 7.0
    hump = lambda x: H + .15 + .75 * (.5 + .5 * cos(pi * min(1, abs(x) / 2.6))) + .22 * max(0, abs(x) - 3.2)
    front_ = -Y
    strips(between(wx0 - .7, wx1 + .7, 9), lambda x: .5, lambda x: wz0, front_, ms, .06, .0)
    strips(between(wx0 - .7, wx1 + .7, 9), lambda x: wz1, lambda x: hump(x) - .2, front_, ms, .06, .0)
    for s in SIDES:
        strips([s * 3.35 - .35, s * 3.35 + .35], lambda x: wz0, lambda x: wz1, front_, ms, .06, 0)
        with side(s * X):
            strips(between(-Y, Y, 6), lambda x: .5, lambda x: H, 0, ms, .06, 0)
            lit = [(-.62, 4.0), (.62, 4.0), (.62, 5.7), (.34, 6.05), (-.34, 6.05), (-.62, 5.7)]
            flatly(lit, -.09, "g_yellow")
            ringplate([(x * 1.38, 5 + (z - 5) * 1.26) for x, z in lit], lit, -.03, .2, CM, .05)
            box((0, -.14, 5), (.1, .1, 2.0), CM, 0, seg=1), box((0, -.14, 5), (1.24, .1, .1), CM, 0, seg=1)
            box((0, -.22, 3.66), (2.0, .46, .22), CML, .05, seg=1)
        for t in SIDES:
            box((s * X, t * Y, H / 2 + .1), (.72, .72, H + .2), CM, .1, seg=1)
            box((s * X, t * Y, .55), (1.0, 1.0, 1.1), CMB, .1, seg=1)
            ballknob((s * X, t * Y, H + .5), .26, QB, 8)
    with at((0, Y, 0), (0, 0, 180)):
        strips(between(-X, X, 9), lambda x: .5, lambda x: hump(x) - .2, 0, ms, .06, 0)
        xz([(-1.1, .5), (1.1, .5), (1.1, 6.2), (-1.1, 6.2)], -.02, .16, CM, .04), xz([(-.85, .5), (.85, .5), (.85, 5.95), (-.85, 5.95)], -.12, .14, BUL, .04)
        ico((.6, -.36, 3.2), .13, QB, 1)
    # the room behind the window, in warm light
    W = [(wx0, wz0), (wx1, wz0), (wx1, wz1), (wx0, wz1)]
    d = 1.9
    grid([[(x, front_ + k * d, z) for x, z in W + W[:1]] for k in (0, 1)], WOB, 20)
    flatly(W, front_ + d, WOD)
    for x in (-1.4, 1.5):
        plane([(x - .7, front_ + d - .05, 4.7), (x + .7, front_ + d - .05, 4.7), (x + .7, front_ + d - .05, 6.3), (x - .7, front_ + d - .05, 6.3)], CMD if x < 0 else YE, (0, -1, 0))   # notes on the wall
    y = front_ + d - .09
    flatly(star_line(.5, None, 5, 1.5, 5.5), y, RD)
    for x, z, w, h, m in ((-1.7, 5.85, .5, .36, BU), (-1.1, 5.7, .4, .5, LGRL), (-1.45, 5.15, .7, .4, RD), (-.95, 5.05, .24, .24, YE)):
        plane([(x - w / 2, y, z - h / 2), (x + w / 2, y, z - h / 2), (x + w / 2, y, z + h / 2), (x - w / 2, y, z + h / 2)], m, (0, -1, 0))
    bulb((0, front_ + .9, wz1 - .05), .3, (0, 0, -1), n=8)
    for s in SIDES:
        box((s * 3.0, front_ - .06, 5.45), (.24, .3, 3.2), WOL, .04, seg=1)
        yz([(front_, 3.6), (front_ - .7, 3.6), (front_, 2.9)], s * 2.5 - .1, .2, WOL, 0)
    box((0, front_ - .3, 3.78), (6.5, 1.3, .24), WOL, .07, seg=1)                       # the counter
    teddy((2.05, front_ - .42, 3.9), .62, -14)
    box((-1.7, front_ - .35, 4.0), (1.0, .6, .14), CML, 0, (0, 0, 8), seg=1)           # leaflets
    with at((-.35, front_ - .45, 3.9)):                                              # a bell for service
        lathe([(.26, 0), (.26, .06), (.2, .18), (.08, .25), (.05, .32), (0, .34)], QB, n=8, angle=60)
    # awning
    n = 11
    rows = [[(-3.35 + 6.7 * i / n, y, z) for i in range(n + 1)] for y, z in ((front_ - 1.0, 6.85), (front_ - .6, 7.32), (front_ - .05, 7.6))]
    grid(rows, lambda i, j: (RDC, CRC)[j % 2], 40)
    skin([((Vector((-3.35, front_ - 1, 6.84)), Vector((3.35, front_ - 1, 6.84)), Vector((3.35, front_, 7.55)), Vector((-3.35, front_, 7.55))), Vector((0, .5, -1)))], "ycrD:qlinen")
    valance([(-3.35, front_ - 1.0, 6.88), (3.35, front_ - 1.0, 6.88)], .5, n)
    for s in SIDES:
        skin([((Vector((s * 3.35, front_ - 1, 6.85)), Vector((s * 3.35, front_ - .05, 7.6)), Vector((s * 3.35, front_ - .05, 6.85))), Vector((s, 0, 0)))], RDC)
    # a roof that swings like a wave
    xs = [-4.45, -4.0, -3.3, -2.6, -1.9, -1.2, -.5, .5, 1.2, 1.9, 2.6, 3.3, 4.0, 4.45]
    for y0, y1, m in ((-Y - .42, -Y + .08, CM), (Y - .1, Y + .4, CMD)):
        up, lo = [(x, hump(x) + .2) for x in xs], [(x, hump(x) - .28) for x in xs]
        q = [(((a[0], y0, a[1]), (b[0], y0, b[1]), (d_[0], y0, d_[1]), (c[0], y0, c[1])), (0, -1, 0)) for a, b, c, d_ in zip(lo, lo[1:], up, up[1:])]
        q += [((*(Vector((p[0], y1, p[2])) for p in pts),), (0, 1, 0)) for pts, _ in q]
        q += [(((a[0], y0, a[1]), (b[0], y0, b[1]), (b[0], y1, b[1]), (a[0], y1, a[1])), (0, 0, 1)) for a, b in zip(up, up[1:])]
        q += [(((a[0], y0, a[1]), (b[0], y0, b[1]), (b[0], y1, b[1]), (a[0], y1, a[1])), (0, 0, -1)) for a, b in zip(lo, lo[1:])]
        q += [(((e * 4.45, y0, lo[0][1]), (e * 4.45, y1, lo[0][1]), (e * 4.45, y1, up[0][1]), (e * 4.45, y0, up[0][1])), (e, 0, 0)) for e in SIDES]
        skin([(tuple(Vector(v) for v in p), Vector(w)) for p, w in q], m, 30)
    rows = [(-Y + .05 + .945 * (k + e), .1 * e) for k in range(5) for e in (0, 1)]
    grid([[(x, y, hump(x) + .08 + h) for x in xs] for y, h in rows], lambda i, j: (BUD, BUB, BU)[i // 2 % 3], 30)
    for s in SIDES:
        skin([((Vector((s * 4.45, -Y, hump(4.45) - .2)), Vector((s * 4.45, Y, hump(4.45) - .2)), Vector((s * 4.45, Y, hump(4.45) + .12)), Vector((s * 4.45, -Y, hump(4.45) + .12))), Vector((s, 0, 0)))], CMB)
        skin([((Vector((s * 4.45, -Y, hump(4.45) - .2)), Vector((s * 4.45, Y, hump(4.45) - .2)), Vector((s * 3.9, Y, H)), Vector((s * 3.9, -Y, H))), Vector((0, 0, -1)))], CMD)
    # the loudspeaker
    box((-.3, -.4, 9.2), (.7, .9, .3), IO, .05, seg=1)
    sweep([(-.3, -.4, 9.2), (-.3, -.4, 9.95)], .12, IO, 5, caps=False)
    with at((-.3, -.3, 10.1), look_to((-.5, -1, .12))):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(0, -.75), (.3, -.7), (.34, -.25), (.2, -.15), (.26, .3), (.46, .75), (.84, 1.15), (.86, 1.22)], [IOL, IO, IO, TI, TI, TI, TIL], n=12, angle=50)
            lathe([(0, .3), (.2, .3), (.44, .76), (.85, 1.22)], TID, n=12, angle=60, inside=True)
            lathe([(.14, .3), (.14, .85), (0, .95)], QB, n=6, angle=50)


MODELS = {"QueuePost": queuepost, "QueueRibbon": queueribbon, "RideLever": ridelever, "RideLeverArm": leverarm, "SnackCart": snackcart, "BulbLamp": bulblamp, "InfoDesk": infodesk}
