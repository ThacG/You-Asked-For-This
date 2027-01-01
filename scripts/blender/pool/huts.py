"""The sauna with its stove, and the ice cream kiosk."""
from poolkit import *  # noqa: F403


def boards(x0, x1, y0, y1, z0, z1, axis, out, n, ms=PLANKS):
    """A wall of upright boards at x0 or y0. axis: the way it runs, out: the side that shows."""
    if axis == "x":
        o, u = ((x0, y0, z0), (1, 0, 0)) if out < 0 else ((x1, y0, z0), (-1, 0, 0))
        planks(o, u, (0, 0, 1), x1 - x0, z1 - z0, n, ms)
    else:
        o, u = ((x0, y0, z0), (0, 1, 0)) if out > 0 else ((x0, y1, z0), (0, -1, 0))
        planks(o, u, (0, 0, 1), y1 - y0, z1 - z0, n, ms)


def saunahut():
    """Open in front. Four sit on the bench at the back, the stove stands at the left in front."""
    # the foot of tiles goes around three sides
    H = 2.16
    foot = bands("MMR")
    tilebox(-9, 9, 7, 8, 0, H, .72, foot, sides="BLR")
    for s in SIDES:
        tilebox(min(s * 8, s * 9), max(s * 8, s * 9), -8, 7, 0, H, .72, foot, sides="F" + ("R" if s > 0 else "L"))
        box((s * 8.5, 0, H + .1), (1.16, 16.1, .2), PWD, .04, seg=1)
    box((0, 7.5, H + .1), (18.1, 1.16, .2), PWD, .04, seg=1)
    wall = 10.2
    for s in SIDES:
        boards(s * 8.95, 0, -7.9, 7.9, H + .2, wall, "y", s, 16)
        boards(s * 7.97, 0, -7.9, 7.0, .25, wall, "y", -s, 11, (PWI, PWD, PWI))
    boards(-8.95, 8.95, 7.95, 0, H + .2, wall, "x", 1, 16)
    boards(-7.97, 7.97, 6.97, 0, .25, wall, "x", -1, 13, (PWI, PWD, PWI))
    for i in range(12):                                       # the floor
        box((-8.1 + 16.2 * (i + .5) / 12, -.45, .1), (1.28, 15.1, .2), (PWI, PWB, PWD)[i % 3], .0, seg=1)
    for s in SIDES:                                           # corner posts and frame of the opening
        box((s * 8.5, -7.75, wall / 2 + .1), (1.3, .7, wall), PWB, .1, seg=1)
        box((s * 8.75, 7.75, (wall + H) / 2), (.7, .7, wall - H), PWB, .08, seg=1)
        with at((s * 7.35, -7.75, 9.15), (0, 0, 0)):
            xz([(-s * .9, .9), (s * .6, .9), (s * .6, -1.3), (s * .2, -1.3)][:: -s], .3, .5, PWB, .05)
    box((0, -7.75, 10.0), (17.2, .8, .9), PWB, .12, seg=1)
    # a sloping roof, higher in front
    T0, T1 = 12.0, 10.9
    yz([(-8.35, T0 - .75), (8.3, T1 - .75), (8.3, T1 - .2), (-8.35, T0 - .2)], -9.3, 18.6, PWD, .05)
    n = 15
    for i in range(n):
        x = -9.35 + 18.7 * (i + .5) / n
        with at((x, -.05, (T0 + T1) / 2 - .12 + rnd.uniform(0, .05)), (-math.degrees(math.atan2(T0 - T1, 16.7)), 0, 0)):
            box((0, 0, 0), (18.7 / n - .07, 16.9, .18), rnd.choice(PLANKS), .0, seg=1)
    box((0, -8.35, T0 - .55), (18.9, .3, .9), PWC, .08, seg=1)
    for s in SIDES:
        yz([(-8.4, T0 - 1.0), (8.35, T1 - 1.0), (8.35, T1 - .1), (-8.4, T0 - .1)], s * 9.3 - .14, .28, PWC, .06)
        skin([(((s * 8.95, -7.9, wall), (s * 8.95, 7.9, wall), (s * 8.95, 7.9, T1 - .7), (s * 8.95, -7.9, T0 - .7)), Vector((s, 0, 0))), (((s * 8.05, -7.9, wall), (s * 8.05, 7.9, wall), (s * 8.05, 7.9, T1 - .7), (s * 8.05, -7.9, T0 - .7)), Vector((-s, 0, 0)))], PWI)
    skin([(((-9, 7.95, wall), (9, 7.95, wall), (9, 7.95, T1 - .7), (-9, 7.95, T1 - .7)), Vector((0, 1, 0)))], PWI)
    skin([(((-8.9, -7.9, 10.4), (8.9, -7.9, 10.4), (8.9, -7.9, T0 - .7), (-8.9, -7.9, T0 - .7)), Vector((0, -1, 0)))], PWD)
    for y in (-4.5, -.5, 3.5):                                # rafters
        box((0, y, 10.2), (16.2, .5, .6), PWD, .05, seg=1)
    # bench: slats on a frame, a lower step is missing on purpose because people sit down on it from the front
    for k in range(5):
        box((0, 3.42 + k * .79, 2.08), (15.9, .68, .24), PLANKS[k % 4], .06, seg=1)
    for x in (-7.6, -3.8, 0, 3.8, 7.6):
        box((x, 4.9, .98), (.4, 3.6, 1.96), PWB, .05, seg=1)
    box((0, 3.15, 1.7), (15.9, .22, .5), PWC, .05, seg=1)
    for z in (4.0, 5.0):                                      # where the back leans
        box((0, 6.72, z), (15.6, .2, .55), PWC, .06, seg=1)
    for x in (-6.9, -2.3, 2.3, 6.9):
        box((x, 6.85, 4.3), (.3, .3, 2.6), PWD, .03, seg=1)
    for x, m in ((-5.2, TM), (3.2, TR)):                      # two towels lie ready
        for i in range(5):
            a, b = x - .9 + .36 * i, x - .9 + .36 * (i + 1)
            pts = [(6.1, 2.27), (3.2, 2.27), (2.98, 2.16), (2.96, 1.35)]
            skin([(((a, *p), (b, *p), (b, *q), (a, *q)), Vector((0, -.6, 1))) for p, q in zip(pts, pts[1:])], m if i % 2 else TW, 60)
    # lamp behind a shade of slats, in the corner over the bench
    with at((6.9, 6.0, 7.6), (0, 0, -45)):
        lathe([(0, -1.0), (.5, -.9), (.62, 0), (.5, .9), (0, 1.0)], "g_warm", (0, .2, 0), n=8, angle=60)
        for i in range(5):
            a = rad(-60 + 30 * i)
            box((sin(a) * 1.0, .2 - cos(a) * 1.0, 0), (.3, .12, 2.5), PWC, .03, (0, 0, -60 + 30 * i), seg=1)
        for z in (-1.15, 1.15):
            box((0, -.1, z), (2.0, 1.3, .16), PWB, .04, seg=1)
    # thermometer and the hourglass on the right wall
    with at((7.9, 1.2, 6.2), (0, 0, -90)):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(.75, -.05), (.75, .14), (.64, .22), (.6, .16)], [BRD, BR, BRD], n=14, angle=35)
            lathe([(.62, .16), (0, .16)], "ptC3:pglossy", n=14)
        for i in range(7):
            a = rad(-30 + 40 * i)
            bar((-cos(a) * .36, -.175, sin(a) * .36), (-cos(a) * .52, -.175, sin(a) * .52), .05, CO if i > 4 else DK)
        bar((0, -.2, 0), (.3, -.2, .3), .07, CO)
        with at((-2.2, 0, 0)):
            box((0, -.1, 0), (.9, .16, 1.9), PWC, .05, seg=1)
            lathe([(.05, 0), (.28, .35), (.28, .62), (0, .62)], "ppane:pglossy", (0, -.4, 0), n=8, angle=50)
            lathe([(0, -.62), (.28, -.62), (.28, -.35), (.05, 0)], "pclR:pglossy", (0, -.4, 0), n=8, angle=50)
            for z in (-.7, .7):
                box((0, -.4, z), (.75, .6, .12), PWB, .03, seg=1)
    # the door is pushed aside and hangs on its rail at the right
    with side(9.0, -3.2, 0):
        box((.1, -.3, 9.55), (8.6, .2, .3), BRD, .04, seg=1)
        xz(rounded(4.2, 8.4, .12, 1, -1.9, .75), -.2, .22, PWD, .04)
        planks((-3.95, -.42, .85), (1, 0, 0), (0, 0, 1), 4.1, 8.2, 5, lift=.05, back=False)
        for z in (1.5, 8.4):
            box((-1.9, -.52, z), (4.0, .14, .5), PWC, .04, seg=1)
        with at((-1.9, -.45, 6.3)):
            porthole2(1.15, 16)
        pipe([(-3.5, -.45, 3.7), (-3.5, -.85, 3.7), (-3.5, -.85, 5.2), (-3.5, -.45, 5.2)], .1, BR, .2, 6)
        for x in (-3.2, -.6):
            box((x, -.5, 9.2), (.35, .14, .9), BR, .03, seg=1)
            with at((x, -.42, 9.72), (90, 0, 0)):
                lathe([(.28, -.1), (.28, .14), (0, .16)], BRD, n=10, angle=35)
    # a vent with slats and a window on the left
    with side(-9.0, 3.2, 7.2):
        box((0, -.1, 0), (2.4, .24, 1.9), PWB, .06, seg=1)
        box((0, -.2, 0), (1.9, .1, 1.4), DK, 0)
        for i in range(4):
            box((0, -.28, -.5 + i * .34), (1.9, .22, .1), PWC, 0, (28, 0, 0), seg=1)
    with side(-8.98, -3.4, 6.2):
        porthole2(1.25, 16)
    # the sign over the entrance: three waves of steam, no words
    with at((0, -8.45, 10.55)):
        xz(rounded(5.2, 2.6, .5, 3, 0, -1.3), 0, .26, PWC, .08)
        xz(rounded(4.6, 2.0, .35, 3, 0, -1.0), -.22, .07, PWI, .03)
        for x in (-1.2, 0, 1.2):
            q = [(x + .24 * sin(k * 1.25 + .5), -.36, -.72 + k * .29) for k in range(6)]
            sweep(q, [.06, .13, .14, .14, .12, .05], CO if x == 0 else MIL, 5)
        studs([(-2.25, -.95), (2.25, -.95), (-2.25, .95), (2.25, .95)], -.26, .11, BR)


def saunastove():
    """The stones and the bucket. The game lets the coals glow at 4.1 over the floor."""
    x0, x1, y0, y1 = -2.3, 1.1, -1.7, 1.7
    X = (x0 + x1) / 2
    for x in (x0 + .25, x1 - .25):
        for y in (y0 + .25, y1 - .25):
            box((x, y, .3), (.34, .34, .6), RU, .04, seg=1)
            box((x, y, .05), (.5, .5, .1), IRD, 0)
    box((X, 0, 1.85), (3.3, 3.3, 2.6), IR, .1, seg=1)
    box((X, 0, 3.12), (3.5, 3.5, .2), IRD, .05, seg=1)
    with at((X, y0 - .02, 1.85)):                             # fire door with slits
        box((0, 0, 0), (2.1, .2, 1.8), IRD, .05, seg=1)
        box((-.02, -.14, 0), (1.8, .14, 1.5), IR, .04, seg=1)
        for i in range(5):
            x = -.5 + i * .25
            plank((x, -.225, .12), (.13, .04, .75), "g_fire", 0)
        for z in (-.5, .5):
            box((.98, -.15, z), (.3, .22, .3), RU, .04, seg=1)
        bar((-.72, -.25, -.1), (-.72, -.25, .42), .11, BRD)
        box((-.72, -.24, .45), (.16, .2, .12), RU, 0)
    for s in SIDES:
        with side(X + s * 1.66, 0, 1.9):
            for z in (-.7, 0, .7):
                plank((0, -.02, z), (2.6, .08, .16), IRD, 0)
    # the basket
    c = [(x0 - .04, y0 - .04), (x1 + .04, y0 - .04), (x1 + .04, y1 + .04), (x0 - .04, y1 + .04)]
    for z, r in ((3.38, .07), (3.9, .09)):
        sweep([(*p, z) for p in c], r, CHD, 5, closed=True)
    for a, b in zip(c, c[1:] + c[:1]):
        for i in range(5):
            t = i / 5
            p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
            bar((*p, 3.2), (*p, 3.92), .1, CHD)
    face([(x0 + .1, y0 + .1, 3.24), (x1 - .1, y0 + .1, 3.24), (x1 - .1, y1 - .1, 3.24), (x0 + .1, y1 - .1, 3.24)], DK)
    k = 0
    for lay, (z, cnt) in enumerate(((3.52, 4), (4.08, 3))):
        for i in range(cnt):
            for j in range(cnt):
                sp = .84
                x = X + (i - (cnt - 1) / 2) * sp + rnd.uniform(-.09, .09)
                y = (j - (cnt - 1) / 2) * sp + rnd.uniform(-.09, .09)
                s = rnd.uniform(.44, .54)
                ico((x, y, z + rnd.uniform(-.05, .08)), (s, s * rnd.uniform(.8, .95), s * .78), ("pst:pstony", "pstB:pstony", "pstC:pstony")[k % 3], 1 + lay, .16, .5, (0, 0, rnd.uniform(0, 180)), seed=k)
                k += 1
    # stove pipe at the back, a tap of brass
    pipe([(.55, 1.95, 2.2), (.55, 1.95, 4.6), (1.5, 1.95, 4.6)], .36, RU, .5, 10, 3)
    bar((.55, 1.6, 2.4), (.55, 2.0, 2.4), .5, IRD)
    for z in (2.75, 3.7):
        lathe([(.36, z - .1), (.45, z - .08), (.45, z + .08), (.36, z + .1)], IRD, (.55, 1.95, 0), n=10, angle=35)
    with at((1.5, 1.95, 4.6), (0, 90, 0)):
        lathe([(.36, 0), (.46, .02), (.46, .2), (.38, .22), (.3, -.1), (0, -.1)], [IRD, IRD, IRD, DK, DK], n=10, angle=35)
    # the bucket with its ladle
    bx, by = 1.72, -.95
    lathe([(.58, .0), (.76, 1.42), (.66, 1.42), (.62, 1.15), (0, 1.15)], [PW, PWC, PWD, "ppaneD:pglossy"], (bx, by, 0), n=14, angle=35)
    for z, r in ((.3, .635), (1.05, .73)):
        lathe([(r - .02, z - .08), (r + .04, z - .07), (r + .04, z + .07), (r - .02, z + .08)], BR, (bx, by, 0), n=14, angle=35)
    sweep([(bx - .1, by + .1, 1.0), (bx + .25, by - .2, 1.75), (bx + .62, by - .5, 2.5)], [.07, .08, .12], PWC, 6)
    sweep(soft([(bx - .72, by, 1.3), (bx - .74, by + .1, 1.75), (bx - .2, by + .55, 1.95), (bx + .55, by + .5, 1.75), (bx + .7, by + .2, 1.3)], .3, 2), .045, BRD, 4, caps=False)


def scoop(p, r, m):
    with at(p):
        ico((0, 0, 0), (r, r, r * .82), m, 2, .1, .8, seed=p[0])


def cone(p, h=1.5, r=.34, balls=(), rot=(0, 0, 0)):
    with at(p, rot):
        lathe([(.06, 0), (r, h), (r * 1.08, h + .04), (r * 1.08, h + .2), (r * .8, h + .2), (0, h + .05)], ["pcone:pboard", "pconeD:pboard", "pcone:pboard", "pconeD:pboard", "pconeD:pboard"], n=8, angle=35)
        for i, m in enumerate(balls):
            scoop((0, 0, h + .36 + i * r * 1.15), r * (1.15 - .12 * i), m)


def icekiosk():
    x0, x1, y0, y1 = -6.5, 6.5, -2.9, 4.1
    tilebox(x0, x1, y0, y1, 0, 3.6, .72, bands("MMR"), miss=.01)
    for sx in SIDES:                                          # round corners in front
        lathe([(.14, 0), (.14, 3.6)], "ptC:ptile", (sx * 6.48, y0 + .02, 0), n=6, angle=60)
    box((0, y0 - .25, 3.8), (13.6, 1.5, .4), PWC, .12, seg=2)
    box((0, 1.2, 3.72), (12.9, 5.8, .24), PW, .04, seg=1)
    # back wall and sides
    span(-6.5, 6.5, 3.15, 4.1, 3.6, 9.4, GR, 0)
    tiles((-6.0, 3.15, 3.84), (1, 0, 0), (0, 0, 1), 15, 7, .8, .78, lambda i, j: "R" if j == 5 else "C", miss=.02)
    tiles((6.5, 4.1, 3.6), (-1, 0, 0), (0, 0, 1), 18, 8, 13 / 18, .725, bands("CCCC", "C"), miss=.015)
    for s in SIDES:
        a, b = sorted((s * 5.95, s * 6.5))
        for yy0, yy1, z0, z1 in ((2.1, 3.3, 3.6, 9.4), (-2.9, -2.3, 3.6, 9.4), (-2.9, 3.3, 8.2, 9.4), (-2.9, 3.3, 3.6, 4.5)):
            span(a, b, yy0, yy1, z0, z1, GR, 0)
        with side(s * 6.5, 0, 0):
            sg = s
            lo, hi = (-2.9, 4.1) if sg > 0 else (-4.1, 2.9)
            tiles((lo, 0, 3.6), (1, 0, 0), (0, 0, 1), 10, 8, .7, .725, lambda j: "C", miss=.01,
                  skip=lambda i, j: 1 <= j <= 5 and (0 <= (i + .5) * .7 + lo - (-2.3) < 4.4 if sg > 0 else -2.1 < (i + .5) * .7 + lo <= 2.3))
            mid = (-.1 if sg > 0 else .1)
            ringplate(rounded(4.7, 4.1, .5, 3, mid, 4.3), rounded(4.0, 3.4, .35, 3, mid, 4.65), .1, .3, BR, .06)
            face([(mid - 2.1, .12, 4.55), (mid + 2.1, .12, 4.55), (mid + 2.1, .12, 8.1), (mid - 2.1, .12, 8.1)], "ppane:pglossy")
        with at((s * 5.95, 0, 0), (0, 0, -90 * s)):
            m2 = .1 if s > 0 else -.1
            ringplate(rounded(4.7, 4.1, .5, 3, m2, 4.3), rounded(4.0, 3.4, .35, 3, m2, 4.65), .05, .12, MID, .03)
            face([(m2 - 2.1, .0, 4.55), (m2 + 2.1, .0, 4.55), (m2 + 2.1, .0, 8.1), (m2 - 2.1, .0, 8.1)], "ppaneD:pglossy")
        # posts of brass
        px, py = s * 5.9, -3.25
        lathe([(.42, 4.0), (.42, 4.15), (.3, 4.3), (.22, 4.45), (.22, 6.3), (.3, 6.4), (.3, 6.6), (.22, 6.7), (.22, 8.6), (.34, 8.8), (.4, 9.0), (.4, 9.3)],
              [BRD, BRD, BR, BR, BRL, BRD, BRL, BR, BR, BRD, BRD], (px, py, 0), n=10, angle=40)
    # top: cream cornice, and the mint roof like a pillow
    box((0, .35, 9.75), (13.9, 8.1, .8), "ptC:pconc", .16, seg=1)
    rows = []
    for k in range(5):
        t = k / 4 * pi / 2
        a, b, z = 6.75 * (.9 + .1 * cos(t)) if k < 4 else 5.6, 3.9 * (.86 + .14 * cos(t)) if k < 4 else 2.9, 10.15 + 1.45 * sin(t)
        rr = .9
        ring_ = []
        for sx, sy, a0 in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)):
            for i in range(5):
                q = rad(a0 + 90 * i / 4)
                ring_.append((sx * (a - rr) + rr * cos(q), .35 + sy * (b - rr) + rr * sin(q), z))
        rows.append(ring_)
    grid(rows, MI, 50, True)
    skin([([Vector(v) for v in rows[-1]], Z)], MI, 30)
    for x in (-4.4, -2.2, 0, 2.2, 4.4):                       # seams
        q = [(x, .35 - 3.92, 10.2), (x, .35 - 3.72, 11.1), (x, .35 - 2.9, 11.64), (x, .35 + 2.9, 11.64), (x, .35 + 3.72, 11.1), (x, .35 + 3.92, 10.2)]
        sweep(q, .09, MIL, 4, caps=False)
    # awning
    n = 9
    w = 13.4 / n
    for i in range(n):
        a, b = -6.7 + i * w, -6.7 + (i + 1) * w
        m = CLR if i % 2 == 0 else CLW
        prof = [(-3.1, 10.35), (-3.9, 10.0), (-4.75, 9.35), (-5.0, 9.05)]
        f = [(((a, *p), (b, *p), (b, *q), (a, *q)), Vector((0, -.6, 1))) for p, q in zip(prof, prof[1:])]
        y, z = prof[-1]
        lob = [(a, y, z)] + [((a + b) / 2 - w / 2 * cos(pi * k / 6), y - .02, z - .42 - .42 * sin(pi * k / 6)) for k in range(7)] + [(b, y, z)]
        f.append((lob, Vector((0, -1, 0))))
        skin(f, m, 40)
        skin([([Vector(v) + Vector((0, .05, -.05)) for v in g], -o) for g, o in f], m, 40)
    for s in SIDES:
        sweep([(s * 6.7, -3.0, 9.4), (s * 6.7, -4.95, 9.02)], .07, BRD, 5)
        sweep([(s * 6.7, -3.1, 10.35), (s * 6.7, -3.9, 10.0), (s * 6.7, -4.75, 9.35), (s * 6.7, -5.0, 9.05)], .07, BRD, 5)
    # the glass case with six tubs
    ZC = 4.0
    box((1.7, -1.6, ZC + .18), (6.6, 2.5, .36), CH, .06, seg=1)
    for i, m in enumerate(("pice1", "pice2", "pice3", "pice4", "pice1", "pice2")):
        x, y = -.35 + (i % 3) * 2.05, -2.15 + (i // 3) * 1.15
        box((x, y, ZC + .42), (1.85, 1.0, .2), CHD, .03, seg=1)
        scoop((x - .25, y, ZC + .7), .58, m + ":pcream"), scoop((x + .42, y + .05, ZC + .62), .44, m + ":pcream")
    for s in SIDES:
        prof = [(-2.85, ZC + .34), (-2.85, ZC + .9), (-2.5, ZC + 1.45), (-1.9, ZC + 1.75), (-.4, ZC + 1.75), (-.4, ZC + .34)]
        sweep([(1.7 + s * 3.25, *p) for p in prof], .075, CH, 5, caps=False)
        face([(1.7 + s * 3.25, *p) for p in (prof if s > 0 else prof[::-1])], "glass")
    for p in ((-2.85, ZC + .9), (-1.9, ZC + 1.75), (-.4, ZC + 1.75)):
        sweep([(1.7 - 3.25, *p), (1.7 + 3.25, *p)], .075, CH, 5, caps=False)
    g = [(-2.85, ZC + .34), (-2.85, ZC + .9), (-2.5, ZC + 1.45), (-1.9, ZC + 1.75), (-.4, ZC + 1.75)]
    skin([(((-1.55, *p), (4.95, *p), (4.95, *q), (-1.55, *q)), Vector((0, -1, .5))) for p, q in zip(g, g[1:])], "glass", 60)
    # cones in their brass holder, a stack of cups, the scoop, a bell
    for x in (-4.6, -3.5):
        lathe([(.62, ZC), (.62, ZC + .15), (.5, ZC + .22), (.5, ZC + .9), (.58, ZC + .95), (.58, ZC + 1.05), (.4, ZC + 1.05), (.4, ZC + .6), (0, ZC + .6)], [BRD, BRD, BR, BRL, BRL, BRD, BRD, BRD], (x, -2.2, 0), n=12, angle=35)
        for k in range(3):
            cone((x, -2.2, ZC + .5 + k * .5), 1.0, .36)
    for k in range(3):
        lathe([(.2, 0), (.34, .4), (.3, .4), (0, .1)], CLW if k % 2 else CO, (-5.35, -1.0, ZC + k * .22), n=8, angle=40)
    lathe([(.34, 0), (.34, .08), (.28, .1), (.26, .25), (.1, .36), (.1, .44), (0, .46)], [BRD, BRD, BRL, BRL, BR, BR], (-2.3, -3.1, ZC), n=10, angle=40)
    # menu without words: three painted cones on a mint board, and a shelf behind
    xz(rounded(5.2, 2.5, .3, 3, -2.6, 6.2), 3.1, .16, PWD, .04)
    xz(rounded(4.8, 2.1, .2, 3, -2.6, 6.4), 2.96, .08, MID, .02)
    for i, (ms) in enumerate((("pice1:pcream",), ("pice2:pcream", "pice3:pcream"), ("pice4:pcream", "pice1:pcream", "pice2:pcream"))):
        cx = -4.1 + i * 1.5
        skin([(((cx, 2.84, 6.55), (cx + .3, 2.84, 7.35), (cx - .3, 2.84, 7.35)), Vector((0, -1, 0)))], "pcone:pboard")
        for k, m in enumerate(ms):
            disc((cx, 2.83 - .01 * k, 7.48 + k * .26), .31 - .03 * k, m, 9)
    box((3.0, 2.7, 6.3), (4.6, .9, .18), PWC, .04, seg=1)
    for i in range(4):
        x = 1.4 + i * 1.05
        lathe([(.3, 6.39), (.34, 6.9), (.34, 7.3), (.2, 7.45), (.2, 7.6), (0, 7.62)], [("pice2", "pice3", "pice4", "pice1")[i] + ":pglossy"] * 2 + ["ptC:pglossy", BRD, BRD], (x, 2.65, 0), n=9, angle=40)
    lathe([(0, 9.1), (.5, 9.0), (.75, 8.75), (.8, 8.6)], "g_warm", (-1.5, -.8, 0), n=12, angle=60)
    lathe([(.85, 8.55), (.95, 8.8), (.6, 9.15), (.12, 9.3), (.12, 9.4)], BRD, (-1.5, -.8, 0), n=12, angle=40)
    face([(-6, -2.9, 9.34), (-6, 3.2, 9.34), (6, 3.2, 9.34), (6, -2.9, 9.34)], "ptC2:pcream")


def poolarch():
    """One bay of the gallery high up in the hall: a tiled arch before the dark, a railing, and a round lamp on the pillar. It hangs on the wall
    behind it (+Y), the next bay follows without a gap."""
    W, H, B = 13.333 / 2, 24.0, .9                            # B: the wall behind
    r, c, pier, back = 5.1, 15.6, 13.333 / 2 - 5.1, .8         # radius, where the arch begins, half a pillar, how deep the dark lies
    F_ = -1.1                                                  # the front of the wall
    n = 16
    arc = [(r * cos(pi * k / n), c + r * sin(pi * k / n)) for k in range(n + 1)]
    # the dark behind it: a passage whose light fades upwards
    steps = (1.2, 3.2, 5.4, 7.8, 10.6, 14, c + r)
    for k, (a, b) in enumerate(zip(steps, steps[1:])):
        skin([(((-r, back, a), (r, back, a), (r, back, b), (-r, back, b)), Vector((0, -1, 0)))], f"pvoid{k}:pcream", 5)
    # inside of the arch and of the pillars
    path = [(r, 1.2)] + arc + [(-r, 1.2)]
    skin([(((x0, F_, z0), (x1, F_, z1), (x1, back, z1), (x0, back, z0)), Vector((-(x0 + x1), 0, 2 * c - z0 - z1 if z0 + z1 > 2 * c else 0))) for (x0, z0), (x1, z1) in zip(path, path[1:])], "ptM2:ptile", 40)
    # the face of the wall around the opening, mortar first
    top = 21.9
    quads = [(((s * r, F_, 1.2), (s * W, F_, 1.2), (s * W, F_, c), (s * r, F_, c)), Vector((0, -1, 0))) for s in SIDES]
    for (x0, z0), (x1, z1) in zip(arc, arc[1:]):
        quads.append((((x0, F_, z0), (x1, F_, z1), (x1 * W / r, F_, top), (x0 * W / r, F_, top)), Vector((0, -1, 0))))
    quads += [(((s * r, F_, c), (s * W, F_, c), (s * W, F_, top)), Vector((0, -1, 0))) for s in SIDES]
    skin(quads, GR, 5)
    # tiles of the pillars and of the wall over them
    tw, th = pier / 2, 1.02
    for s in SIDES:
        x0 = r if s > 0 else -W
        tiles((x0, F_, 1.2), (1, 0, 0), (0, 0, 1), 2, 14, tw, (c - 1.2) / 14, lambda j: "M" if j < 2 else "R" if j == 2 else "C", miss=.02)
    nx, sx = fit(2 * W, 1.02)
    nz, sz = fit(top - c, 1.02)
    R1 = r + 1.05
    tiles((-W, F_, c), (1, 0, 0), (0, 0, 1), nx, nz, sx, sz, lambda j: "C", miss=.015,
          skip=lambda i, j: min(math.hypot(-W + (i + a) * sx, (j + b) * sz) for a in (0, 1) for b in (0, 1)) < r + .08)
    # a ring of coral tiles around the arch, and a keystone
    for k in range(n):
        a, b = pi * (k + .06) / n, pi * (k + .94) / n
        q = [(cos(a) * r, F_ - .1, c + sin(a) * r), (cos(a) * R1, F_ - .1, c + sin(a) * R1), (cos(b) * R1, F_ - .1, c + sin(b) * R1), (cos(b) * r, F_ - .1, c + sin(b) * r)]
        m = ("ptR:ptile", "ptR2:ptile", "ptC2:ptile")[0 if k % 2 == 0 else 2]
        skin([(q, Vector((0, -1, 0)))], m, 5)
        o = [Vector(q[1]), Vector(q[2])]
        skin([((o[0], o[1], o[1] + Vector((0, .1, 0)), o[0] + Vector((0, .1, 0))), Vector((cos(a), 0, sin(a))))], GR, 5)
    box((0, F_ - .12, c + r + .62), (1.0, .5, 1.5), CONL, .08, seg=1)
    for s in SIDES:                                            # where the arch rests on the pillar
        box((s * (r + pier / 2), F_ + .25, c - .1), (pier + .16, 1.1, .5), CON, .06, seg=1)
    # foot and cornice run through
    box((0, -.28, .6), (2 * W, 2.36, 1.2), CON, 0, seg=1)
    box((0, -.3, 1.25), (2 * W, 2.2, .14), CONL, 0, seg=1)
    box((0, -.25, 22.25), (2 * W, 2.1, .7), CON, 0, seg=1)
    box((0, -.3, 23.3), (2 * W, 2.4, 1.4), MI, 0, seg=1)
    # railing between the pillars
    for z in (2.5, 3.5, 4.6):
        bar((-r, -.6, z), (r, -.6, z), .1 if z < 4 else .16, CH if z > 4 else CHD)
    for k in range(1, 4):
        x = -r + 2 * r * k / 4
        bar((x, -.6, 1.3), (x, -.6, 4.6), .12, CHD)
    # the lamp on the right pillar
    with at((r + pier / 2, F_, 10.2), (0, 0, 0)):
        flange((0, 0, 0), .42, .16, BRD, (90, 0, 0), 10)
        bar((0, 0, 0), (0, -.34, -.1), .22, BR)
    with at((r + pier / 2, F_ - .34, 11.1), (0, 0, 0)):
        lathe([(.2, -1.1), (.5, -.95), (.55, -.75), (.3, -.7)], BR, n=10, angle=40)
        lathe([(0, -.82), (.45, -.72), (.78, -.35), (.86, .05), (.72, .5), (.42, .78), (0, .88)], "g_warm", n=12, angle=70)


MODELS = {"SaunaHut": saunahut, "SaunaStove": saunastove, "IceKiosk": icekiosk, "PoolArch": poolarch}
