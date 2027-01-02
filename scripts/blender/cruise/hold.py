"""The hold and the engine room: engine, gauges, pump, crate, washer, and what the purser keeps: the safe."""
from cruisekit import *  # noqa: F403


def pipe_(pts, r, m=QB, bend=.6, k=8, collars=(0, 1), n=3):
    """A pipe with soft corners and a collar at its ends."""
    P = soft(pts, bend, n)
    sweep(P, r, m, k, caps=True, angle=70)
    for c in collars:
        a, b = (Vector(pts[0]), Vector(pts[1])) if c == 0 else (Vector(pts[-1]), Vector(pts[-2]))
        d = (b - a).normalized()
        sweep([a + d * r * .2, a + d * r * 1.5], r * 1.45, QBD if m in (QB, GI) else GND, k, angle=40)


def engine():
    """Three cylinders in green paint on an open frame. The pistons go up and down between 8 and 14, the wheel in front turns."""
    box((0, 0, .4), (29.6, 12.6, .8), GND, .15, seg=1)
    for x in (-14, -7, 0, 7, 14):
        for y in (-6, 6):
            ico((x, y, .85), .22, QBD, 0)
    box((0, 0, 1.9), (28, 10.4, 2.4), GN, .25, seg=1)
    for s in SIDES:
        box((s * 12.6, 0, 4.9), (3.6, 9.6, 4.2), GN, .4, seg=1)
        with side(s * 14.42, 0, 0):
            panel(0, 4.9, 7.6, 3, 0, GNL, .1, .3)
            rivets((-4.3, -.02, 3.2), (-4.3, -.02, 6.7), 5, .12, QBD)
            rivets((4.3, -.02, 3.2), (4.3, -.02, 6.7), 5, .12, QBD)
    for x in (-4, 4):                                                        # bearings that carry the shaft
        box((x, 0, 4.4), (2.0, 9.4, 3.4), GN, .3, seg=1)
        with at((x, -4.7, 5.6)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(1.5, 0), (1.5, .6), (1.3, .8), (.7, .8)], GNL, n=14, angle=35)
            for a in (45, 135, 225, 315):
                stud(1.05 * cos(rad(a)), -.82, 1.05 * sin(rad(a)), .16, QB, 5)
    with at((0, 0, 5.4), (0, 90, 0)):
        cyl((0, 0, 0), .75, 27, SS, b=.05, n=14)                              # the shaft from side to side
    for s in SIDES:                                                          # a flywheel at either end, seen from the front as well
        for w in (9.5,):
            with at((s * w, -2.1, 5.4), (0, 90, 0)):
                lathe([(3.1, -.55), (3.75, -.55), (3.85, -.4), (3.85, .4), (3.75, .55), (3.1, .55), (3.1, -.55)], [SSD, SSL, SSL, SSL, SSD, SSD], n=24, angle=35)
                cyl((0, 0, 0), .95, 1.5, GN, b=.12, n=12)
                for i in range(5):
                    a = 2 * pi * i / 5
                    sweep([(cos(a) * .8, sin(a) * .8, 0), (cos(a) * 3.2, sin(a) * 3.2, 0)], [.42, .3], GND, 5, caps=False, angle=70)
    for x in (-8, 0, 8):
        # cranks and rods
        with at((x, 0, 5.4), (0, 90, 0)):
            for z in (-1.0, 1.0):
                with at((0, 0, z)):
                    plate([(-1.3, -1.0), (1.0, -1.2), (1.9, 0), (1.0, 1.2), (-1.3, 1.0)], .5, SSD, (0, 0, -.25), b=.08, seg=1)
        sweep([(x, 0, 5.4), (x, 0, 9.0)], .5, SS, 8)
        # columns, cylinder, head
        for a in SIDES:
            for b in SIDES:
                sweep([(x + a * 2.9, b * 3.2, 2.9), (x + a * 2.5, b * 2.7, 13.2)], [.55, .42], GND if b > 0 else GN, 8, caps=False)
                lathe([(.8, 0), (.8, .3), (.55, .45)], GNL, (x + a * 2.9, b * 3.2, 3.05), n=8, angle=40)
        lathe([(2.0, 13.1), (3.5, 13.1), (3.7, 13.3), (3.7, 13.9), (3.35, 14.1), (3.35, 17.3), (3.75, 17.5), (3.75, 18.1), (3.3, 18.5), (2.2, 18.8), (2.2, 19.2), (1.9, 19.4), (.9, 19.5), (.9, 19.95), (0, 20)],
              [GNX, GND, GNL, GNL, GN, GNL, GNL, GNL, GN, GND, GN, GNL, QB, QB], (x, 0, 0), n=22, angle=35)
        for i in range(10):
            a = 2 * pi * i / 10
            ico((x + 3.42 * cos(a), 3.42 * sin(a), 18.35), .18, QB, 0)
        box((x, -3.42, 15.8), (2.6, .3, 1.3), QB, .1, seg=1)
        text(("BERTHA", "MAUD", "AGNES")[round(x / 8) + 1], (x, -3.6, 15.8), .6, INKY, depth=.01, fine=1)
    for x in (-4, 4):
        box((x, 1.2, 14.9), (1.6, 3.2, 3.2), GND, .2, seg=1)
        pipe_([(x - 1.2, -1.6, 15.8), (x, -1.6, 15.8), (x + 1.2, -1.6, 15.8)], .32, QB, .2, 7, (), 1)
    box((0, 2.9, 7.9), (21.5, .5, 9.6), GNX, .05, seg=1)                       # the back is closed, with ribs
    for x in (-10, -5, 5, 10):
        box((x, 3.25, 8), (.6, .5, 9.4), GND, .05, seg=1)
    for s in SIDES:                                                          # brass pipes down both sides
        X = s * 12.9
        pipe_([(s * 11, .6, 17), (X + s * .9, .6, 17), (X + s * .9, .6, 7.0)], .42, QB, 1.0, 8)
        pipe_([(s * 11, -1.9, 14.6), (X - s * .1, -1.9, 14.6), (X - s * .1, -1.9, 7.0)], .32, QB, .8, 7)
        pipe_([(s * 13.6, 2.6, 7.0), (s * 13.6, 2.6, 11.4), (s * 11, 2.6, 11.4)], .36, QB, .8, 7)
        sweep([(X + s * .9, .6, 11.2), (X + s * .9, .6, 12.0)], .62, QBD, 8)
        with at((X - s * .1, -2.25, 10.6), (0, 0, 0)):
            handwheel(.75, .11, "qrd:zglossy", 4)
        gauge((s * 12.6, -4.82, 5.3), .95, 40 * s, n=14, ticks=6)


def piston():
    """A bright piston on its rod. It slides 1.2 up and down in the cylinder above."""
    lathe([(0, -6.4), (.55, -6.4), (.55, -4.4), (.85, -4.4), (1.05, -4.1), (1.05, -3.2), (.62, -2.8), (.62, -2.0), (1.6, -1.8), (1.95, -1.55), (1.95, -1.2), (1.75, -1.1), (1.75, -.8), (1.95, -.7), (1.95, -.3), (1.75, -.2), (1.75, .1), (1.95, .2), (1.95, 2.6)],
          [SSD, SS, SSD, SSD, SS, SSD, SSL, SS, SS, SSL, SSD, SSD, SSL, SSL, SSD, SSD, SSL, SSL], n=18, angle=35)
    for i in range(6):
        a = 2 * pi * i / 6
        ico((cos(a) * 1.25, sin(a) * 1.25, -1.72), .16, QB, 0)


def crank():
    """The big wheel in front: it turns around its axle, a brass pin shows how fast."""
    with at((0, 0, 0), (90, 0, 0)):
        lathe([(3.5, -.5), (4.35, -.5), (4.5, -.3), (4.5, .3), (4.35, .5), (3.5, .5), (3.5, -.5)], [SSD, SSL, SSL, SSL, SS, SSD], n=30, angle=35)
        lathe([(1.15, -.55), (1.15, .5), (.85, .75), (.5, .8), (.35, .72), (0, .72)], [GN, GNL, QB, QB, QBD], n=14, angle=35)
        lathe([(1.15, -.55), (0, -.55)], GND, n=14, inside=True)
        for i in range(6):
            a = 2 * pi * i / 6
            sweep([(cos(a) * 1.0, sin(a) * 1.0, 0), (cos(a) * 3.6, sin(a) * 3.6, 0)], [.48, .32], GN, 6, caps=False, angle=70)
    a0, r0 = -60, 3.5
    pts = [(r0 * 1.0 * cos(rad(a)), r0 * sin(rad(a))) for a in (a0 - 26, a0 - 9, a0 + 9, a0 + 26)] + [(1.6 * cos(rad(a)), 1.6 * sin(rad(a))) for a in (a0 + 20, a0 - 20)]
    xz(pts, .35, .75, GND, .08)
    lathe([(.42, 0), (.42, .5), (.28, .6), (0, .62)], QB, (2.3 * cos(rad(120)), -.15, 2.3 * sin(rad(120))), (90, 0, 0), n=10, angle=40)
    box((2.3 * cos(rad(120)), 0, 2.3 * sin(rad(120))), (1.3, .6, 1.3), GNL, .2, (0, 30, 0), seg=1)


def gauges():
    """Three dials on a brass plate with the pipes that feed them, and the red wheel nobody may turn."""
    out = rounded(11.4, 5.6, .6, 3, 0, 3.6)
    plate([(x, z) for x, z in out], .5, QBD, (0, .5, 0), (90, 0, 0), .1, 1)
    plate([(x * .965, 6.4 + (z - 6.4) * .93) for x, z in out], .1, "qbrG:qbrass", (0, .02, 0), (90, 0, 0), .04, 1)
    for s in SIDES:
        rivets((s * 5.3, -.1, 4.2), (s * 5.3, -.1, 8.6), 5, .13, QBL)
        rivets((s * 1.8, -.1, 3.95), (s * 4.5, -.1, 3.95), 3, .13, QBL)
        rivets((s * 3.0, -.1, 8.85), (s * 4.5, -.1, 8.85), 2, .13, QBL)
    gauge((0, 0, 7.8), 1.72, 60, n=22, deep=.5, ticks=11)
    gauge((-3.7, 0, 6.9), 1.1, -20, n=18, deep=.4, ticks=8)
    gauge((3.7, 0, 6.9), 1.1, 70, n=18, deep=.4, ticks=8)
    text("TOO MUCH", (0, -.34, 7.05), .3, "qrd:zglossy", depth=.01, fine=1)
    for x, r in ((-3.7, .42), (3.4, .42), (1.5, .28)):                       # out of the top
        sweep([(x, .5, 8.9), (x, .5, 10.9)], r, QB, 9)
        sweep([(x, .5, 9.1), (x, .5, 9.45)], r * 1.45, QBD, 9, angle=40)
        sweep([(x, .5, 10.4), (x, .5, 10.75)], r * 1.4, QBL, 9, angle=40)
    for x, r in ((-5.0, .24), (-4.0, .24)):
        sweep([(x, 0, 5.4 if x > -4.5 else 4.2), (x, 0, .1)], r, QB, 7)
        for z in (.35, 2.4):
            sweep([(x, 0, z), (x, 0, z + .4)], r * 1.55, QBD, 7, angle=40)
    pipe_([(-2.5, -.5, .1), (-2.5, -.5, 4.3), (2.0, -.5, 4.3)], .46, QB, 1.1, 10, (0,), 4)
    pipe_([(4.6, -.5, .1), (4.6, -.5, 4.6), (1.6, -.5, 4.6)], .5, QB, 1.1, 10, (0,), 4)
    for x in (2.2, 3.2):
        sweep([(x, -.5, 4.5), (x + .3, -.5, 4.5)], .72, QBL, 10, angle=40)
    sweep([(-2.5, -.5, 2.0), (-2.5, -.5, 2.4)], .68, QBD, 10, angle=40)
    sweep([(4.6, -.5, 2.0), (4.6, -.5, 2.4)], .72, QBD, 10, angle=40)
    for x in (-3.7, 3.7, 0):
        sweep([(x, .0, 6.0), (x, -.05, 4.5)], .18, GI, 6)
    with at((0, -1.25, 4.35)):
        R_ = "qrd:zglossy"
        ringy(1.15, .17, R_, 18, 6)
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(.38, -.1), (.38, .22), (.2, .32), (0, .32)], [R_, R_, QB], n=10, angle=40)
        spokes(1.1, .1, .2, 6, R_, .1)
        sweep([(0, .9, 0), (0, 0, 0)], .2, QB, 7)


def pump():
    """A hand pump as at a well. The handle is a piece of its own and swings on the bolt at 5."""
    lathe([(2.0, 0), (2.1, .15), (2.1, .6), (1.85, .8), (1.1, .98)], [GND, GNL, GN, GND], n=20, angle=35)
    for i in range(6):
        with turned(60 * i + 30, 1.68):
            lathe([(.2, 0), (.2, .26), (0, .3)], QB, (0, 0, .78), n=6, angle=30)
    lathe([(1.15, .9), (1.15, 2.5), (1.35, 2.6), (1.35, 2.95), (1.1, 3.1), (1.1, 4.5), (1.4, 4.65), (1.4, 5.0), (1.2, 5.15), (.6, 5.3), (.45, 5.5), (0, 5.5)], [GN, GNL, GNL, GND, GN, GNL, GNL, GNL, GN, QB, QB], n=18, angle=35)
    for i in range(8):
        a = 2 * pi * i / 8
        ico((1.24 * cos(a), 1.24 * sin(a), 5.08), .13, QB, 0)
    for z in (1.5, 3.8):                                                     # brass bands
        lathe([(1.14, z - .12), (1.22, z - .12), (1.22, z + .12), (1.14, z + .12)], QB, n=18, angle=30)
    # the spout to the left
    pts = curve([(-.8, 0, 3.75), (-1.9, 0, 3.95), (-2.75, 0, 3.65), (-3.15, 0, 2.95), (-3.2, 0, 2.35)], 3)
    sweep(pts, [.62, .58, .55, .52, .5, .5, .5, .5, .5, .5, .5, .5, .52], GN, 12, angle=70)
    sweep([(-3.2, 0, 2.65), (-3.2, 0, 2.3)], .68, GNL, 12, angle=40)
    with at((-3.2, 0, 2.28), (180, 0, 0)):
        lathe([(0, .01), (.5, .01)], BKD_, n=12)
    ico((-3.2, 0, 2.0), (.14, .14, .22), "qskyL:zglossy", 1)
    sweep([(-1.2, 0, 3.85), (-.95, 0, 3.82)], .78, GNL, 12, angle=40)
    for s in SIDES:                                                          # two cheeks that hold the bolt
        xz([(-.5, 4.9), (.5, 4.9), (.38, 5.45), (-.38, 5.45)] if False else [(-.9, 4.5), (.9, 4.5), (.45, 5.4), (-.45, 5.4)], s * 1.25 + (.13 if s > 0 else .13), .26, GNL, .05)
    # a pail under it
    lathe([(.0, .12), (.62, .12), (.66, 0), (.74, .0), (.96, 1.3), (1.02, 1.36), (.94, 1.4), (.9, 1.3), (.7, .2)], [SSD, SSD, SSD, SS, SSL, SSL, SSD, SSD], (-3.0, 0, 0), n=14, angle=45)
    lathe([(0, .95), (.84, .95)], "qsea:zglossy", (-3.0, 0, 0), n=14)
    sweep(curve([(-3.95, 0, 1.3), (-3.9, -.6, 1.15), (-3.0, -1.02, 1.0), (-2.1, -.6, 1.15), (-2.05, 0, 1.3)], 2), .05, SSD, 4, angle=70)


def handle():
    """A goose neck from the bolt up over the top, and a long wooden grip down to the right."""
    for s in SIDES:
        y = s * .98
        xz([(-.42, -.3), (.42, -.3), (.55, .5), (.42, 2.0), (-.3, 2.1), (-.45, .6)], y + .12, .24, GN, .06)
    box((.0, 0, 1.7), (.7, 1.9, .5), GN, .1, seg=1)
    with at((0, 0, 0), (90, 0, 0)):
        cyl((0, 0, 0), .3, 2.7, QB, b=.06, n=9)
    sec = [(-.34, -.2), (.34, -.2), (.34, .2), (-.34, .2)]
    path = curve([(-.1, 0, 1.3), (.05, 0, 2.2), (.55, 0, 2.62), (1.15, 0, 2.35), (1.75, 0, 1.8), (2.15, 0, 1.4)], 3)
    sweep(path, [1.25] * 4 + [1.15] * 4 + [1.0] * 4 + [.9, .85, .8, .8], GNL, section=sec, angle=30)
    with at((.55, 0, 2.55), (90, 0, 0)):
        cyl((0, 0, 0), .28, .8, QB, b=.05, n=9)
    a, b = Vector((1.95, 0, 1.6)), Vector((4.1, 0, -1.0))
    sweep([a, a.lerp(b, .08)], .4, QB, 9, angle=40)
    sweep([a.lerp(b, t) for t in (.06, .2, .5, .8, .94, 1)], [.3, .33, .31, .38, .36, .18], TW, 9, angle=60)


def crate():
    """Boards, a frame with a slanted brace, iron corners, and a rope that somebody tied with care."""
    H = 7.5
    for a in range(4):
        with at((0, 0, 0), (0, 0, 90 * a)):
            for i in range(6):
                x = -3.1 + 1.24 * i
                plane([(x - .58, -3.6, .3), (x + .58, -3.6, .3), (x + .58, -3.6, H - .3), (x - .58, -3.6, H - .3)], ("qwd:qcrate", "qwdB:qcrate", "qwdC:qcrate", "qwd:qcrate", "qwdB:qcrate", "qwd:qcrate")[(i + a) % 6], (0, -1, 0))
            plane([(-3.6, -3.55, .3), (3.6, -3.55, .3), (3.6, -3.55, H - .3), (-3.6, -3.55, H - .3)], "qwdD:qcrate", (0, -1, 0))
            for z in (.55, H - .55):
                box((0, -3.72, z), (7.5, .42, 1.1), "qwdC:qcrate", .06, seg=1)
            for s in SIDES:
                box((s * 3.25, -3.72, H / 2), (1.05, .4, H - 2.2), "qwd:qcrate", 0, seg=1)
            box((0, -3.68, H / 2), (1.0, .32, 7.3), "qwdB:qcrate", 0, (0, 48 if a % 2 == 0 else -48, 0), seg=1)
    box((0, 0, H - .05), (7.3, 7.3, .3), "qwdD:qcrate", 0, seg=1)
    for i in range(6):
        box((-3.15 + 1.26 * i, 0, H + .12), (1.2, 7.5, .24), ("qwdC:qcrate", "qwd:qcrate", "qwdB:qcrate")[i % 3], 0, seg=1)
    for x in SIDES:
        for y in SIDES:
            for z in (.55, H - .45):
                box((x * 3.45, y * 3.45, z), (1.35, 1.35, 1.3), SSD, .07, seg=1)
                stud(x * 3.45, -4.13 if y < 0 else -4.13, z, .14, SSL, 4) if y < 0 else None
    r = .21
    for x in (.9,):
        sweep(soft([(x, 0, H + .4), (x, -4.0, H + .36), (x + .1, -4.1, .1)], .3, 2), r, ROPE, 4, angle=70)
        sweep(soft([(x, 0, H + .4), (x, 4.0, H + .36), (x + .1, 4.1, .1)], .3, 2), r, ROPE, 4, angle=70)
    for s in SIDES:
        sweep(soft([(0, .6, H + .45), (s * 4.0, .6, H + .36), (s * 4.1, .6, .1)], .3, 2), r, ROPE, 4, angle=70)
    for a in (30, 150, 245):
        with at((.9, .6, H + .45), (0, 0, a)):
            sweep(curve([(0, 0, 0), (.9, .15, .25), (1.3, .45, .1), (.9, .5, .08), (0, .1, .1)], 1), r * .8, ROPE, 3, caps=False, angle=70)
    ico((.9, .6, H + .5), (.4, .4, .28), ROPE, 1)
    face([(-2.1, -3.72, 4.8), (.3, -3.72, 4.8), (.3, -3.72, 5.9), (-2.1, -3.72, 5.9)], "qlnL:zglossy")
    text("NOT UP", (-.9, -3.76, 5.35), .46, INKY, depth=.01, fine=0)


def washer():
    """Green enamel, a round door, and a sock that watches."""
    W, D, H = 5.5, 4.3, 6.3
    pts = [(x, z + .5) for x, z in rounded(W, H, .7, 3)]
    xz(pts, D / 2, D, GN, .16, 1)
    for x in SIDES:
        for y in SIDES:
            lathe([(.42, 0), (.42, .16), (.26, .26), (.26, .55)], GND, (x * 2.1, y * 1.6, 0), n=8, angle=40)
    face([(-2.3, -D / 2 - .03, 5.95), (1.6, -D / 2 - .03, 5.95), (1.6, -D / 2 - .03, 6.05), (-2.3, -D / 2 - .03, 6.05)], GNX)
    with at((-.25, -D / 2, 3.95)):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(1.9, 0), (1.9, .16), (1.75, .28), (1.42, .28), (1.32, .12)], SSL, n=24, angle=35)
            lathe([(0, .3), (.7, .25), (1.34, .1)], "qpane:zglossy", n=18, angle=60)
        for i in range(8):
            a = 2 * pi * (i + .5) / 8
            stud(1.58 * cos(a), -.28, 1.58 * sin(a), .09, SSD, 4)
        grid([[(x * k, -.13 - .2 * (1 - (x * k / 1.34) ** 2) * (1 - (z / 1.3) ** 2), z) for x in (-1, -.5, 0, .5, 1)] for z, k in ((-1.2, .5), (-.8, 1.02), (-.3, 1.24))], "qskyL:zglossy", 60)           # suds
        for x, z, r in ((-.5, -.1, .2), (.1, .0, .26), (.65, -.05, .2)):
            ico((x, -.27, z), (r, .07, r), "qlnL:zglossy", 1)
        sweep([(-.3, -.33, .1), (-.15, -.33, .55), (.3, -.33, .75)], [.15, .16, .12], "qrd:qlinen", 5)
        face([(-.95, -.24, .5), (-.7, -.27, .85), (-.4, -.3, 1.0), (-.6, -.27, .65)], "qskyL:zglossy")
        box((-1.95, -.16, 0), (.4, .34, 1.0), QB, .06, seg=1)
        box((1.95, -.2, 0), (.34, .4, .9), SSD, .06, seg=1)
    for z in (6.25, 5.45):
        lathe([(.4, 0), (.4, .1), (.27, .16), (.24, .42), (0, .46)], QB, (2.15, -D / 2, z), (90, 0, 0), n=10, angle=40)
    for s in SIDES:
        for i in range(3):
            box((s * 1.25, -D / 2 - .03, 1.1 + .24 * i), (1.7, .12, .1), GNL, .02, (0, -s * 2, 0), seg=1)
    ico((-2.1, -D / 2 - .02, 6.3), .14, "g_red", 1)
    for s in SIDES:
        with side(s * W / 2, 0, 0):
            panel(0, 3.7, 3.2, 4.4, 0, GNL, .06, .2)


def safe():
    """On four small wheels, so the ship takes it for a walk. Inside: shelves, gold, and a sandwich."""
    W, D, z0, z1, t = 6.7, 5.5, 1.0, 7.9, .5
    zc, H = (z0 + z1) / 2, z1 - z0
    ST_, SD_, SL_ = "qbkL:qiron", "qbk:qiron", "qst:qiron"
    oy = .1
    for s in SIDES:
        box((s * (W / 2 - t / 2), oy, zc), (t, D, H), SD_, .12, seg=1)
    for z in (z0 + t / 2, z1 - t / 2):
        box((0, oy, z), (W, D, t), SD_, .12, seg=1)
    box((0, oy + D / 2 - .2, zc), (W - .2, .4, H - .2), SD_, 0, seg=1)
    yf = oy - D / 2
    frame([(-W / 2 + .5, yf - .02, z0 + .5), (W / 2 - .5, yf - .02, z0 + .5), (W / 2 - .5, yf - .02, z1 - .5), (-W / 2 + .5, yf - .02, z1 - .5)], .12, QB, 4)
    with at((0, oy + D / 2, 0), (0, 0, 180)):
        panel(0, zc, 5.4, 5.6, 0, ST_, .07, .2)
    for x in SIDES:                                                          # brass corners
        for y in SIDES:
            for z in (z0 + .1, z1 - .1):
                box((x * (W / 2 - .18), oy + y * (D / 2 - .18), z), (.62, .62, .5), QB, .1, seg=1)
    for s in SIDES:
        with side(s * W / 2, oy, 0):
            frame([(-1.9, -.03, 2), (1.9, -.03, 2), (1.9, -.03, 6.9), (-1.9, -.03, 6.9)], .07, QB, 3)
            text("PURSER" if s > 0 else "HEAVY", (0, -.03, 4.5), .8, QB, depth=.03, fine=1)
    for z, m in ((3.2, QBD), (5.3, QBD)):                                     # shelves
        box((0, .4, z), (W - 2 * t, D - 1.2, .14), SL_, 0, seg=1)
    for i, (x, y, z) in enumerate([(-1.7 + .85 * k, -.9, 3.45) for k in range(4)] + [(-1.3 + .85 * k, -.9, 3.82) for k in range(3)] + [(-.9, -.9, 4.19), (-.05, -.9, 4.19)]):
        with at((x, y, z)):
            loft([[(-.38, -.6, -.17), (.38, -.6, -.17), (.38, .8, -.17), (-.38, .8, -.17)], [(-.28, -.48, .17), (.28, -.48, .17), (.28, .68, .17), (-.28, .68, .17)]], "qbrL:zglossy")
    for i in range(4):
        lathe([(.3, 0), (.34, .04), (.34, .13), (0, .14)], "qbrL:zglossy", (2.0 + .05 * sin(i * 2), -.8, 3.28 + .14 * i), n=9, angle=30)
    lathe([(0, 0), (.9, 0), (1.05, .1), (.9, .12), (0, .1)], LNL, (-1.2, -.6, 5.38), n=9, angle=50)          # the sandwich
    for z, m, k in ((5.56, "zgirL:zglossy", 1), (5.72, GA, 1.12), (5.8, "zye:zglossy", 1.08), (5.98, "zgirL:zglossy", 1)):
        plate([(-1.8 * k + .0, -.95 - .1 * k), (-.6 * k, -.95 - .1 * k), (-1.2, .15 * k)], .14 if k == 1 else .07, m, (0, 0, z - .07), b=.02, seg=1)
    for i in range(4):
        box((1.2 + .1 * sin(i * 3), -.4, 5.5 + .2 * i), (1.4, 1.7, .17), (LN, RV, LND, "qaqua:qlinen")[i], .03, (0, 0, 6 * sin(i * 2)), seg=1)
    box((0, .0, 1.72), (3.6, 2.6, .45), "qlr:qleather", .08, seg=1)
    for x in SIDES:
        for y in SIDES:
            p = (x * 2.55, oy + y * 2.0, 0)
            box((p[0], p[1], .98), (1.1, 1.1, .24), QB, .06, seg=1)
            for g in SIDES:
                box((p[0] + g * .36, p[1], .62), (.12, .62, .7), QBD, .03, seg=1)
            with at((p[0], p[1], .46), (0, 90, 0)):
                cyl((0, 0, 0), .46, .5, BKD_, b=.1, n=12)
                cyl((0, 0, 0), .16, .9, QB, b=.03, n=6)


def safe_door():
    """Hung on its left edge. 5.7 wide, with a wheel, a lock and the bolts that held it."""
    ST_, SD_, SL_ = "qbkL:qiron", "qbk:qiron", "qst:qiron"
    H = 5.8
    with at((2.8, .18, .55)):
        box((0, .1, H / 2), (5.6, .5, H), SD_, .1, seg=1)
        box((0, -.2, H / 2), (5.0, .18, H - .6), SL_ if False else ST_, .08, seg=1)
        c = .35
        x, a, b = 2.2, .62, H - .62
        frame([(-x + c, -.31, a), (x - c, -.31, a), (x, -.31, a + c), (x, -.31, b - c), (x - c, -.31, b), (-x + c, -.31, b), (-x, -.31, b - c), (-x, -.31, a + c)], .085, QB, 4)
        for s in SIDES:
            for z in (a + .28, b - .28):
                stud(s * 1.82, -.3, z, .16, QB, 4)
        with at((0, -.28, H / 2)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(.62, 0), (.62, .1), (.45, .18), (.26, .22), (.26, .5)], QB, n=16, angle=35)
            with at((0, -.52, 0)):
                ringy(1.08, .12, QB, 18, 5)
                for i in range(5):
                    a_ = 2 * pi * i / 5 + pi / 2
                    d = Vector((cos(a_), 0, sin(a_)))
                    sweep([d * .2, d * 1.02], .095, QB, 6, caps=False, angle=70)
                    sweep([d * 1.05, d * 1.5], [.1, .13], QB, 6, angle=60)
                    ico(tuple(d * 1.52), .17, QBL, 0)
                lathe([(.34, -.08), (.34, .14), (.22, .26), (0, .3)], QBL, (0, 0, 0), (90, 0, 0), n=12, angle=50)
        lathe([(.34, 0), (.34, .12), (.26, .17), (0, .17)], QB, (1.35, -.28, H / 2 - 1.55), (90, 0, 0), n=14, angle=35)
        face([(1.31, -.46, H / 2 - 1.75), (1.39, -.46, H / 2 - 1.75), (1.39, -.46, H / 2 - 1.5), (1.31, -.46, H / 2 - 1.5)], INKY)
        text("NO. 1", (0, -.3, H - 1.12), .5, QB, depth=.02, fine=0)
        for z in (1.15, H - 1.15):                                            # hinges
            cyl((-2.85, -.12, z), .2, 1.1, QB, b=.05, n=8)
            box((-2.3, -.3, z), (1.0, .1, .8), QB, .03, seg=1)
            for k in SIDES:
                stud(-2.15, -.35, z + k * .2, .08, QBD, 4)
        with at((0, .36, 0), (0, 0, 180)):                                    # the inside
            panel(0, H / 2, 4.6, 4.8, 0, ST_, .12, .2)
            for z in (1.3, H / 2, H - 1.3):
                with at((-2.2, -.1, z), (0, 90, 0)):
                    cyl((0, 0, 0), .17, 1.0, SSL, b=.05, n=8)
            with at((0, -.2, H / 2)):
                ringy(.55, .09, QB, 10, 4)


MODELS = {"ShipEngine": engine, "EnginePiston": piston, "EngineCrank": crank, "ShipGauges": gauges, "ShipPump": pump, "PumpHandle": handle, "ShipCrate": crate, "ShipWasher": washer, "ShipSafe": safe, "SafeDoor": safe_door}
