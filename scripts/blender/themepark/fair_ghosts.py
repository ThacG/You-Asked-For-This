"""The ghost train: painted front, dark hall, its car, and the ghost that folds up."""
from fairkit import *  # noqa: F403

YEW = "ywdL:ycarve"                                          # pale carved wood
R, CZ, CX = 7.5, 8.5, 9.5                                   # both openings: half as wide, where the round part begins, their middle
arch_ = lambda x: 0. if abs(abs(x) - CX) >= R else CZ + math.sqrt(max(0, R * R - (abs(x) - CX) ** 2))


def outline_arch(s, r, n=14, z0=0.):
    """From the right foot over the top to the left foot, x and z."""
    return [(s * CX + r, z0)] + [(s * CX + r * cos(pi * i / n), CZ + r * sin(pi * i / n)) for i in range(n + 1)] + [(s * CX - r, z0)]


def rails(pts, gauge=1.9, h=.3, gap=1.7, m=IOL):
    """Two rails on sleepers along a line on the ground."""
    P = [Vector((x, y, 0)) for x, y in pts]
    L = [(b - a).length for a, b in zip(P, P[1:])]
    side_ = []
    for i in range(len(P)):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        side_.append(Vector((-t.y, t.x, 0)))
    for s in SIDES:
        sweep([p + q * s * gauge + Z * (h - .1) for p, q in zip(P, side_)], .1, m, section=[(-.8, -1.6), (.8, -1.6), (.8, 1), (-.8, 1)], caps=False, angle=30)
    total, k = sum(L), 0
    n = int(total / gap)
    for i in range(n):
        d = (i + .5) * total / n
        j = 0
        while d > L[j]:
            d -= L[j]
            j += 1
        p = P[j].lerp(P[j + 1], d / L[j])
        t = (P[j + 1] - P[j]).normalized()
        with at(tuple(p), (0, 0, math.degrees(math.atan2(t.y, t.x)))):
            box((0, 0, .06), (.55, gauge * 2 + 1.2, .14), rnd.choice((WOD, WO)), 0, seg=1)


def lit_window(x, z, w, h, y, trim=PUL, glow="g_yellow", bars=True, peak=.28):
    """A crooked little window with warm light in it."""
    P = [(x - w / 2, z), (x + w / 2, z), (x + w / 2, z + h * .72), (x + w * .28, z + h * .93), (x, z + h), (x - w * .28, z + h * .93), (x - w / 2, z + h * .72)]
    flatly(P, y - .03, glow)
    O = [(x + (a - x) * (1 + peak), z + h * .48 + (b - z - h * .48) * (1 + peak * .8)) for a, b in P]
    ringplate(O, P, y, .2, trim, .05)
    if bars:
        plane([(x - .07, y - .09, z), (x + .07, y - .09, z), (x + .07, y - .09, z + h), (x - .07, y - .09, z + h)], PUD, (0, -1, 0))
        plane([(x - w / 2, y - .1, z + h * .42), (x + w / 2, y - .1, z + h * .42), (x + w / 2, y - .1, z + h * .42 + .14), (x - w / 2, y - .1, z + h * .42 + .14)], PUD, (0, -1, 0))
    box((x, y - .18, z - .18), (w * 1.55, .5, .22), trim, 0, seg=1)


def lantern(p, s=1., arm=.5):
    """A carriage lamp on a curled arm that grows out of the wall at p."""
    x, y, z = p
    sweep([(x, y, z + .2), (x, y - arm * .7, z + .5), (x, y - arm, z + .1)], .07, QB, 4, caps=False, angle=70)
    with at((x, y - arm, z), scale=s):
        lathe([(.12, .1), (.5, -.12), (.56, -.24), (.44, -.26)], QBD, n=6, angle=30)
        lathe([(.3, -1.15), (.4, -.26)], "g_warm", n=6, angle=30)
        lathe([(0, -1.5), (.16, -1.4), (.34, -1.24), (.36, -1.14), (.28, -1.12)], QBD, n=6, angle=30)
        for i in range(0, 6, 2):
            a = 2 * pi * i / 6
            sweep([(.33 * cos(a), .33 * sin(a), -1.14), (.44 * cos(a), .44 * sin(a), -.24)], .05, QBD, 3, caps=False)


def gable(x, z, w, wall_, peak, y, deep, rows=3, cols=5, win=(1.3, 1.7), trim=PUL, over=.45, ms=(PU, PUB, PUC)):
    """A dormer that looks to the front: boards, a window, a steep roof of shingles."""
    h = w / 2
    line = lambda q: z + wall_ + (peak - wall_) * (1 - abs(q - x) / h)
    strips(between(x - h, x + h, max(4, int(w / .85))), lambda q: z, lambda q: min(line(q), 99), y, ms, .05, .04)
    for s in SIDES:
        skin([((Vector((x + s * h, y, z)), Vector((x + s * h, y + deep, z)), Vector((x + s * h, y + deep, z + wall_)), Vector((x + s * h, y, z + wall_))), Vector((s, 0, 0)))], PUB)
        e0, r0 = Vector((x + s * (h + over), y - .4, z + wall_ - over * (peak - wall_) / h)), Vector((x, y - .4, z + peak + .1))
        e1, r1 = e0 + Vector((0, deep + .4, 0)), r0 + Vector((0, deep + .4, 0))
        q = (e0, e1, r1, r0) if s > 0 else (e1, e0, r0, r1)
        shingles(*q, rows, cols, thick=.13, jag=.08, under=PUD)
        d = (r0 - e0)
        nrm = Vector((-d.z, 0, d.x)) * (-1 if s < 0 else 1)
        nrm = nrm.normalized() * (1 if nrm.z > 0 else -1)
        a, b = e0 - nrm * .02, r0 - nrm * .02
        skin([((a + nrm * .12, b + nrm * .12, b - nrm * .32, a - nrm * .32), Vector((0, -1, 0))), ((a - nrm * .32, b - nrm * .32, b - nrm * .32 + Vector((0, .3, 0)), a - nrm * .32 + Vector((0, .3, 0))), -nrm)], trim)
    ballknob((x, y - .25, z + peak + .1), .17, QB, 7)
    if win:
        lit_window(x, z + wall_ * .2, win[0], win[1], y - .09, trim)


def front():
    """Two openings, 15 wide and 16 high, under a crooked roof. One way in, one way out."""
    F_, B_ = -4.2, 4.6
    eave = 16.7
    # the wall of boards, both faces, and the two tunnels through it
    xs = sorted({round(v, 3) for v in between(-19.6, 19.6, 32)} | {s * v for s in SIDES for v in (CX - R, CX + R)})
    strips(xs, arch_, lambda x: eave, F_, (PU, PUB, PUC, PU), .11, 0)
    strips(xs, arch_, lambda x: eave, B_, (PUD,), 0, 0, 1, False)
    for s in SIDES:
        P = outline_arch(s, R, 14)
        grid([[(x, y, z) for x, z in P] for y in (F_ - .1, B_)], lambda i, j: PUX if j % 2 else PUD, 40)
        skin([((Vector((s * 19.6, F_, 0)), Vector((s * 19.6, B_, 0)), Vector((s * 19.6, B_, eave)), Vector((s * 19.6, F_, eave))), Vector((s, 0, 0)))], PUB)
        with side(s * 19.6):
            strips(between(-4.6 if s < 0 else -4.2, 4.2 if s < 0 else 4.6, 8), lambda x: 0, lambda x: eave, 0, (PU, PUB, PUC), .11, 0)
        # the red arch in one piece of boards, with light bulbs
        p0, p1 = outline_arch(s, R + .03, 16, 2.3), outline_arch(s, R + 1.16, 16, 2.3)
        f = F_ - .46
        mixed = [(a_[0] + (b_[0] - a_[0]) * .12, a_[1] + (b_[1] - a_[1]) * .12) for a_, b_ in zip(p0, p1)]
        mixed2 = [(a_[0] + (b_[0] - a_[0]) * .86, a_[1] + (b_[1] - a_[1]) * .86) for a_, b_ in zip(p0, p1)]
        grid([[(x, F_, z) for x, z in p0], [(x, f + .1, z) for x, z in p0], [(x, f, z) for x, z in mixed], [(x, f, z) for x, z in mixed2], [(x, f + .16, z) for x, z in p1], [(x, F_, z) for x, z in p1]],
             lambda i, j: RDD if i in (0, 4) else RDL if i in (1, 3) else (RD, RDB)[j % 2], 40, inside=True)
        for e in SIDES:
            x = s * CX + e * (R + .6)
            box((x, F_ - .1, 1.15), (1.6, 1.3, 2.3), RDB, .14, seg=1)
            box((x, F_ - .15, 2.35), (1.44, 1.1, .3), GRL_, .08, seg=1)
            bulbs([(x, f + .03, 3.4 + 1.65 * k) for k in range(3)], .31)
        bulbs([(s * CX + 8.1 * cos(pi * (i + .5) / 11), f + .03, CZ + 8.1 * sin(pi * (i + .5) / 11)) for i in range(11)], .31)
        rails([(s * CX, -5), (s * CX, 5)])
    # the pier in the middle, and the corners
    for x, w in ((0, 1.0), (-19.35, 1.0), (19.35, 1.0)):
        box((x, F_ + .2, eave / 2 + 1), (w, 1.1, eave - 2), PUL, .1, seg=1)
        box((x, F_ - .0, 1.1), (w + .5, 1.7, 2.2), GRD_ if x else GR_, .14, seg=1)
        if x:
            box((x, B_ - .5, eave / 2), (.9, 1.0, eave), PUD, .08, seg=1)
    for g in SIDES:
        lantern((g * .95, F_ - .1, 11.9), 1.15, .7)
        lantern((g * 19.0, F_ - .3, 11.2), 1.1, .7)
    # the long roof
    zr = 21.4
    box((0, F_ - .22, eave), (40.2, .5, .62), PUL, .1, seg=1)
    box((0, B_ + .1, eave), (40.0, .4, .5), PUD, .06, seg=1)
    A, B = Vector((-20.2, F_ - .75, eave - .05)), Vector((20.2, F_ - .75, eave - .05))
    C, D = Vector((16.2, .2, zr)), Vector((-16.2, .2, zr))
    shingles(A, B, C, D, 5, 22, thick=.2, jag=.16, under=PUD)
    A2, B2 = Vector((20.2, B_ + .6, eave - .05)), Vector((-20.2, B_ + .6, eave - .05))
    shingles(A2, B2, D, C, 3, 13, thick=.2, jag=.1, under=PUD)
    for s in SIDES:
        q = (B, A2, C, C) if s > 0 else (B2, A, D, D)
        shingles(q[0], q[1], q[2] + Vector((0, .06, 0)), q[3] - Vector((0, .06, 0)), 3, 5, thick=.2, jag=.1, under=PUD)
    for i in range(14):                                                                    # ridge tiles, none of them quite level
        x = -15.4 + 2.37 * i
        box((x, .2, zr + .06 + rnd.uniform(-.05, .07)), (2.28, .7, .36), rnd.choice((SHD, SHB)), 0, (0, rnd.uniform(-2.5, 2.5), 0), seg=1)
    # the gable in the middle with the ghost in front of it
    gable(0, eave + .2, 15, .5, 6.5, F_ - .35, 4.2, 5, 5, None, WOL, .6)
    for s in SIDES:
        gable(s * 11.2, eave + .2, 4.6, 2.3, 4.5, F_ - .45, 4.4, 4, 5, (1.5, 2.0), WOC)
        # turrets at the corners, a little out of true
        with at((s * 17.6, -1.9, eave - .1), (0, s * 1.6, 0)):
            w = 3.7
            box((0, 0, .1), (w + .7, w + .7, .5), PUL, .1, seg=1)
            for a in (0, 90, 180, 270):
                with at((0, 0, 0), (0, 0, a)):
                    strips(between(-w / 2, w / 2, 4), lambda x: .3, lambda x: 3.2, -w / 2, (PU, PUB, PUC), .05, .04, edge=False)
                    if a == 0 or a == (90 if s > 0 else 270):
                        lit_window(0, .75, 1.2, 1.7, -w / 2 - .06)
            box((0, 0, 3.25), (w + .45, w + .45, .34), PUL, .08, seg=1)
            spire((0, 0, 3.4), w, 4.0, 5, .5, .22, (s * .25, 0), cols=4)
    with at((0, .9, zr - 1.2), (0, -1.5, 0)):                                               # the tower
        w = 4.5
        for a in (0, 90, 180, 270):
            with at((0, 0, 0), (0, 0, a)):
                strips(between(-w / 2, w / 2, 4), lambda x: 0, lambda x: 2.9, -w / 2, (PU, PUB, PUC), .05, .04, edge=False)
                if a != 180: lit_window(0, 1.15, 1.1, 1.5, -w / 2 - .06)
        box((0, 0, 2.95), (w + .5, w + .5, .32), PUL, .08, seg=1)
        spire((0, 0, 3.1), w, 2.75, 4, .5, .22, (.18, 0), cols=4, ball_=.17)
    # curls of carved wood beside the ghost
    for s in SIDES:
        scroll((s * 4.75, F_ - .75, 17.9), .95, YEW, .17, s, 1.35, 90, 4, 1, 0, 10)
        sweep(curve([(s * 4.75, F_ - .75, 18.85), (s * 6.0, F_ - .7, 18.7), (s * 7.3, F_ - .62, 17.5), (s * 8.6, F_ - .6, 17.3)], 2), [.17, .17, .17, .16, .14, .1, .06], YEW, 4, angle=70)
        with side(s * 19.6):
            lit_window(0, 6.6, 1.9, 3.0, -.16, WOL)
    # the ghost: cut out of thick boards, held by irons
    s = 10.3
    P = ghost_line("tail", s, 2, .98)
    with at((0, F_ - 1.1, 12.9), (0, 2, 0)):
        xz(P, .36, .36, PUD, 0)
        Q = inset(P, .2)
        xz(Q, 0., .3, GHO, .09)
        ghost_face(-.33, s, eye=.07)
        for x, z in ((-3.8, 5.93), (3.7, 6.05), (-1.45, 3.6), (1.68, 3.6), (0, 9.75)):
            stud(x, -.3, z, .15, QBD, 6)
        box((0, .7, 6.2), (1.2, .9, .5), IOD, 0, seg=1)


def painted(x, z, s, kind="tail", tilt=0, flip=1, y=-.2):
    """A friendly ghost cut out of thin boards and nailed to a wall, s high."""
    with at((x, y, z), (0, tilt, 0)):
        P = ghost_line(kind, s, 2 if s > 9 else 1)
        if flip < 0:
            P = [(-a, b) for a, b in P][::-1]
        xz(P, .1, .26, PUX, 0)
        flatly(inset(P, .03 * s), -.18, GHO)
        ghost_face(-.2, s, eye=.066, gap=.08)


def shutwindow(x, z, w, h):
    """A crooked window with light behind it, two shutters that hang on one hinge each, and a board across."""
    lit_window(x, z, w, h, -.22, WOL, peak=.2)
    for g in SIDES:
        with at((x + g * w * 1.1, -.24, z + h * .4), (0, g * 5 - 3, 0)):
            box((0, 0, 0), (w * .74, .14, h * 1.02), PUL, 0, seg=1)
            for dz in (-.3, .3):
                plane([(-w * .33, -.09, h * (dz - .045)), (w * .33, -.09, h * (dz - .045)), (w * .33, -.09, h * (dz + .045)), (-w * .33, -.09, h * (dz + .045))], PUD, (0, -1, 0))
    box((x, -.52, z + h * .36), (w * 1.5, .14, .62), WOC, .03, (0, 9, 0), seg=1)
    for g in SIDES:
        stud(x + g * w * .62, -.6, z + h * .36 - g * .17 * w * .62 * .93, .13, IOL, 5)


def showwall(*bays):
    """Posts, beams, braces and a picture in each of three bays, on a wall 40 wide and 16 high that looks to the front."""
    box((0, -.2, 15.45), (39.9, .62, .9), WOL, .09, seg=1)
    for x in (-19.55, -6.6, 6.6, 19.55):
        box((x, -.18, 8), (.95, .6, 14.6), WOC if abs(x) < 9 else WOL, 0, seg=1)
        box((x, -.22, 1.0), (1.5, .9, 2.0), RD, .12, seg=1)
        for g in SIDES:
            if abs(x + g * 2) < 19:                                                 # braces under the beam, like those at the front
                bar((x + g * .3, -.16, 12.5), (x + g * 2.9, -.16, 15.1), .5, WOB, .4)
    for i in range(3):
        m = -13.1 + 13.1 * i
        box((m, -.16, 2.2), (12.3, .42, .5), WOB, 0, seg=1)
        what = bays[i]
        if what == "wave":
            painted(m, 3.5, 10.4, "tail", -6)
        elif what == "peep":
            painted(m - 2.5, 2.9, 7.4, "foot", 4)
            painted(m + 2.9, 5.6, 5.4, "tail", -12, -1)
        elif what == "pair":
            painted(m - 2.8, 4.4, 7.6, "tail", 8)
            painted(m + 3.0, 2.9, 5.8, "foot", -3)
        elif what == "shut":
            for g in SIDES:
                shutwindow(m + g * 3.1, 4.6 + .5 * g, 1.9, 5.2)
        else:                                                                       # a moon with stars, painted big
            R = 3.6
            out_ = [(m + R * cos(rad(a)), 8.6 + R * sin(rad(a))) for a in between(52, 308, 16)]
            inn = [(m + 1.5 + 2.75 * cos(rad(a)), 8.6 + 2.75 * sin(rad(a))) for a in between(292, 68, 12)]
            flatly(out_ + inn, -.2, YE)
            for x, z, r in ((2.0, 9.2, .95), (4.3, 11.6, .6), (-4.6, 12.4, .55), (4.4, 6.0, .7), (-4.9, 5.0, .6)):
                flatly(star_line(r, None, 5, m + x, z), -.2, YE)
            for x, z, k in ((-2.9, 13.3, 1.), (3.1, 4.0, .8)):                      # two small bats
                flatly([(m + x + a * k, z + b * k) for a, b in ((0, -.5), (.35, -.2), (.8, -.45), (1.15, -.1), (1.7, -.2), (1.45, .5), (.7, .65), (.3, .3), (.2, .6), (0, .4), (-.2, .6), (-.3, .3), (-.7, .65), (-1.45, .5), (-1.7, -.2), (-1.15, -.1), (-.8, -.45), (-.35, -.2))], -.2, PUX)
        bulbs([(m + 3.27 * (k - 1.5), -.5, 15.45) for k in range(4)], .34)


def hall():
    """Hollow: in on one side, round the end of the wall in the middle, out on the other."""
    H = 16.2
    ms = (PU, PUB, PUC, PU)
    inn = (PUX, PUX, PUD)
    for s in SIDES:
        boards((s * 20, -19.6 * s), (s * 20, 19.6 * s), .9, H, 17, ms, .09) if s > 0 else boards((-20, 19.6), (-20, -19.6), .9, H, 17, ms, .09)
        box((s * 19.95, 0, .45), (.5, 39.6, .95), GRD_, .1, seg=1)
        a, b = ((18, 19.9), (18, -19.9)) if s > 0 else ((-18, -19.9), (-18, 19.9))
        boards(a, b, 0, 16, 11, inn, .05)
        skin([((Vector((s * 18, -19.9, 0)), Vector((s * 20, -19.9, 0)), Vector((s * 20, -19.9, 16)), Vector((s * 18, -19.9, 16))), Vector((0, -1, 0)))], PUD)
        box((s * 19, -19.75, 8), (1.5, .8, 16), WOL, .12, seg=1)
        box((s * 19.1, -19.8, .9), (1.8, 1.3, 1.8), RD, .12, seg=1)
        for k, (x0, x1) in enumerate(((s * 18.4, s * 15.6), (s * .9, s * 3.6))):                # braces under the beam
            bar((x0, -19.7, 12.4), (x1, -19.7, 15.4), .62, WOC)
    boards((20, 20), (-20, 20), .9, H, 17, ms, .09)
    with side(20):                                                                  # what the rollercoaster sees of it
        showwall("wave", "shut", "peep")
    with side(-20):
        showwall("peep", "shut", "wave")
    with at((0, 20, 0), (0, 0, 180)):
        showwall("pair", "moon", "wave")
    box((0, 19.95, .45), (39.6, .5, .95), GRD_, .1, seg=1)
    boards((-18, 18), (18, 18), 0, 16, 11, inn, .05)
    # the wall in the middle
    boards((1, -20), (1, 4), 0, 16, 7, inn, .05), boards((-1, 4), (-1, -20), 0, 16, 7, inn, .05)
    boards((-1, -20), (1, -20), 0, 16, 2, inn, .0)
    boards((1, 4), (-1, 4), 0, 16, 2, inn, .0)
    box((0, -19.8, 8), (1.5, .9, 16), WOL, .12, seg=1)
    box((0, -19.85, .9), (2.1, 1.3, 1.8), RD, .12, seg=1)
    box((0, 4.05, 8), (2.3, .5, 16), PUD, .1, seg=1)
    box((0, -19.75, 15.75), (39.8, .9, .8), WOL, .1, seg=1)
    # ceiling and beams
    plane([(-20, -20, 16), (20, -20, 16), (20, 20, 16), (-20, 20, 16)], PUX, (0, 0, -1))
    for y in (-11, 11):
        box((0, y, 15.7), (36, .8, .7), PUD, .0, seg=1)
    # the floor is dark, and the rails go round
    plane([(-18, -20, .04), (18, -20, .04), (18, 18, .04), (-18, 18, .04)], PUX, (0, 0, 1))
    r = 7.
    path = [(9.5, -20), (9.5, -8), (9.5, 10.5 - r)] + [(9.5 - r + r * cos(rad(a)), 10.5 - r + r * sin(rad(a))) for a in (22, 45, 68, 90)] + [(-9.5 + r + r * cos(rad(a)), 10.5 - r + r * sin(rad(a))) for a in (90, 112, 135, 158, 180)] + [(-9.5, -8), (-9.5, -20)]
    rails(path, gap=3.6)
    # eyes that somebody painted on the walls, and that are in a good mood
    for x, y, a, z, k in ((17.9, -2, 90, 6.4, 1.), (-17.9, 1.5, -90, 7.2, .8), (5.5, 17.9, 0, 7.5, 1.15), (-9, 17.9, 0, 5.6, .8), (-1.1, -13, 90, 7, .8), (1.1, -11, -90, 6, .9)):
        with at((x, y, z), (0, 0, a)):
            for g in SIDES:
                flatly(egg(g * .75 * k, 0, .5 * k, .72 * k, 9), -.12, "g_yellow")
                flatly(egg(g * .75 * k + .14 * k, .1 * k, .2 * k, .32 * k, 7), -.15, DARKEST)
            flatly([(x_ * k, z_ * k) for x_, z_ in ((-1.1, -1.25), (-.55, -1.62), (0, -1.75), (.55, -1.62), (1.1, -1.25), (.5, -1.4), (0, -1.5), (-.5, -1.4))], -.12, "g_yellow")
    # roof: a low ridge from side to side
    A, B, C, D = (-20.5, -20.15, 15.95), (20.5, -20.15, 15.95), (20.5, 0, 18.15), (-20.5, 0, 18.15)
    shingles(A, B, C, D, 6, 15, thick=.2, jag=.35, under=PUD)
    shingles((20.5, 20.15, 15.95), (-20.5, 20.15, 15.95), D, C, 6, 15, thick=.2, jag=.35, under=PUD)
    for s in SIDES:
        skin([((Vector((s * 20.02, -20, 15.5)), Vector((s * 20.02, 20, 15.5)), Vector((s * 20.02, 0, 18.1))), Vector((s, 0, 0)))], PUB)
    for i in range(8):
        box((-18 + 5.14 * i, 0, 18.15 + rnd.uniform(0, .08)), (5.0, .9, .34), rnd.choice((SHD, SHB)), 0, (0, rnd.uniform(-1, 1), 0), seg=1)


def car():
    """A round tub for two, with a ghost on its bonnet that is looking forward to it."""
    for s in SIDES:                                                                # wheels on the rails
        for y in (-2.3, 2.3):
            with at((s * 1.9, y, .62), (0, 90, 0)):
                lathe([(0, -.22), (.5, -.22), (.5, .1), (.64, .12), (.64, .22), (.4, .24), (.2, .3), (0, .3)] if s < 0 else [(0, -.3), (.2, -.3), (.4, -.24), (.64, -.22), (.64, -.12), (.5, -.1), (.5, .22), (0, .22)], IOL, n=12, angle=40)
    box((0, 0, 1.0), (4.0, 6.6, .44), IO, .1, seg=1)
    box((0, -.2, 1.3), (5.3, 7.0, .36), TID, .1, seg=1)                          # a frame of worn steel goes round
    nose = S.cut(S.ball((0, -.9, 1.55), (2.62, 2.87, 1.95)), S.block((0, 2.1, 2), (8, 3, 8), .1), k=.1)
    tub = S.join(nose, S.block((0, 1.15, 1.95), (5.15, 4.7, 1.5), .4), S.block((0, 2.95, 2.9), (4.9, .95, 3.4), .42), *(S.block((s * 2.33, 1.95, 2.75), (.5, 2.4, 1.9), .24) for s in SIDES), k=.28)
    shape = S.cut(tub, S.block((0, .95, 3.55), (4.2, 2.95, 3.7), .35), k=.1)
    solid = lambda p: np.maximum(shape(p), 1.3 - p[:, 2])
    S.sculpt(solid, (-2.9, -4.3, 1.1), (2.9, 3.7, 4.9), "ypu:ychip", 1080, 110)
    # the seat: red, stuffed, in ribs, its back framed by a tube
    prof = [(-.45, 1.9, 1.98), (-.05, 2.16, 1.98), (.8, 2.1, 1.98), (1.45, 2.25, 1.98), (1.75, 3.0, 1.98), (1.9, 3.9, 1.98), (2.02, 4.45, 1.86), (2.16, 4.78, 1.5), (2.5, 4.82, 1.3)]
    n, k = 6, 3
    rows = []
    for y, z, w in prof:
        up = min(1, max(0, (z - 2.2) / .6))
        row = []
        for j in range(n * k + 1):
            puff = .17 * sin(pi * (j % k) / k) if j % k else 0
            row.append((-w + 2 * w * j / (n * k), y - puff * up, z + puff * (1 - up)))
        rows.append(row)
    grid(rows, "qrd:qleather", 50)
    sweep(soft([(-2.16, 2.3, 2.6), (-2.16, 2.3, 4.85), (2.16, 2.3, 4.85), (2.16, 2.3, 2.6)], .9, 4), .2, TID, 6, angle=70)
    # brass: bar to hold on to, edges, bumper with its grille, lamps
    sweep(soft([(-2.1, -.55, 2.7), (-2.1, -.8, 3.9), (2.1, -.8, 3.9), (2.1, -.55, 2.7)], .5, 3), .17, GI, 6, angle=70)
    for s in SIDES:
        rub = [S.touch(solid, (s * 2.38, y, 9), (0, 0, -1), 12) for y in (-.35, .25, .6, .85, 1.1, 1.7, 2.3)]
        sweep([(x, y, z + .05) for x, y, z in rub if z > 1.4], .13, TID, 5, angle=70)
        with at((s * 2.1, -.55, 2.66)):
            lathe([(.34, -.2), (.34, .1), (.2, .18)], GI, n=8, angle=50)
    hoop = [(x, -4.02 + .11 * x * x, z) for x, z in rounded(4.5, 1.15, .5, 3, 0, .52)]
    sweep(hoop, .17, QB, 5, closed=True, angle=70)
    flat_ = [(x * .93, y + .12, 1.1 + (z - 1.1) * .9) for x, y, z in hoop]
    skin([((Vector(a_), Vector(b_), Vector((0, -3.9, 1.1))), Vector((0, -1, 0))) for a_, b_ in zip(flat_, flat_[1:] + flat_[:1])], IOD, 60)
    for x in (-1.5, -.9, -.3, .3, .9, 1.5):
        y = -4.02 + .11 * x * x
        sweep([(x, y, 1.66), (x, y - .02, .54)], .11, QB, 4, caps=False)
    for s in SIDES:
        sweep([(s * 2.2, -3.45, 1.1), (s * 2.68, -2.9, 1.3), (s * 2.7, -2.0, 1.3)], .16, QB, 5, angle=70)
        y = (S.touch(solid, (s * 1.72, -9, 2.05), (0, 1, 0), 9) or (0, -3, 0))[1]
        with at((s * 1.72, y + .3, 2.05), (90, 0, 0)):
            lathe([(.42, -.1), (.56, .3), (.6, .52), (.48, .58)], QB, n=12, angle=40)
            lathe([(.48, .52), (.36, .68), (0, .76)], ["g_warm", "g_core"], n=12, angle=80)
    for s in SIDES:
        bulb((s * 1.75, 3.42, 2.1), .22, (0, 1, 0), "g_red", QB)
    # the ghost lies on the bonnet
    way, up = Vector((0, .8, -.6)), Vector((0, .6, .8))
    def onto(x, z, lift):
        o = Vector((x, -3.05, 2.55)) + up * (z - 1.05) - way * 4
        q = S.touch(solid, tuple(o), tuple(way), 9)
        return (Vector(q) - way * lift) if q else None
    def laid(pts, lift, m, mid=None, rings=(.55,)):
        c = mid or (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))
        R_ = [[onto(c[0] + (x - c[0]) * f, c[1] + (z - c[1]) * f, lift) for x, z in pts] for f in (1, *rings)]
        m0 = onto(*c, lift)
        if None in sum(R_, []) + [m0]:
            return print('ghost misses the bonnet', m)
        q, k = [], len(pts)
        for i in range(k):
            j = (i + 1) % k
            q += [((a_[i], a_[j], b_[j], b_[i]), -way) for a_, b_ in zip(R_, R_[1:])] + [((R_[-1][i], R_[-1][j], m0), -way)]
        skin(q, m, 60)
    G = 2.5
    foot = ghost_line("foot", G, 1, 1.05)
    low = [i for i in range(len(foot)) if foot[i][1] < .01 * G and foot[i - 1][1] < .01 * G]
    for i in low:
        a_, b_ = foot[i - 1], foot[i]
        foot[i:i] = [(a_[0] + (b_[0] - a_[0]) * t, .07 * G * sin(pi * t * 2.5) ** 2) for t in (.1, .2, .3, .4, .5, .6, .7, .8, .9)]
    laid(foot, .035, GHO, (0, 1.3), (.7, .35))
    for s in SIDES:
        laid(egg(s * .085 * G, .8 * G, .05 * G, .085 * G, 8), .075, DARKEST, rings=())
    laid(grin(0, .68 * G, .1 * G, .125 * G, 5), .075, DARKEST)
    laid(egg(0, .6 * G, .05 * G, .025 * G, 6), .095, PINKY, rings=())


def spook():
    """Cardboard. It folds up from lying flat, so its hinge is at the ground."""
    P = [(x, z + .4) for x, z in ghost_line("foot", 8.55, 2)]
    with at((0, .05, 0)):
        xz(P, .16, .36, "ycb:ycard", 0)
        flatly(inset(P, .12), -.215, PUD)
        flatly(inset(P, .3), -.265, GHO)
        with at((0, 0, .4)):
            ghost_face(-.3, 8.55, eye=.062, gap=.075)
        # its back: bare cardboard with a strip of tape and two battens
        flatly(inset(P, .12), .175, "ycbD:ycard", 1)
        for x in (-.95, .95):
            box((x, .26, 3.6), (.32, .16, 6.3), WO, 0, seg=1)
        box((0, .3, 5.3), (3.6, .14, .34), WOB, 0, seg=1)
    box((0, 0, .26), (5.5, .8, .5), RD, .1, seg=1)
    for x in (-1.9, 1.9):
        box((x, -.3, .62), (.72, .16, .8), QB, .04, seg=1)
        for z in (.38, .84):
            stud(x, -.385, z, .1, QBD, 5)
    with at((0, 0, .18), (0, 90, 0)):
        cyl((0, 0, 0), .16, 5.9, QBD, b=0, n=6)


MODELS = {"GhostFront": front, "GhostHall": hall, "GhostCar": car, "CardboardGhost": spook}
