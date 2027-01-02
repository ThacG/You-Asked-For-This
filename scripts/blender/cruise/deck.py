"""The open deck and the cabins: funnel, lifeboat, deck chair, pool, brass rail, column, cabin door, porthole."""
from cruisekit import *  # noqa: F403
import numpy as np


def funnel():
    """Red plates with rivets, a black cap with slots, all a little narrower towards the top. The cord of the horn hangs in front."""
    n = 28
    R = lambda z: 8.45 - 2.5 * (z / 34)
    lathe([(8.75, 0), (8.85, .5), (8.85, 1.2), (8.5, 1.5), (R(1.6), 1.6)], [BKD_, BK_, BK_, BK_], n=n, angle=35)
    P = [(R(1.6), 1.6), (R(9.2), 9.2), (R(9.2) + .16, 9.25), (R(9.9) + .16, 9.85), (R(9.9), 9.9), (R(17.4), 17.4), (R(17.4) + .16, 17.45), (R(18.1) + .16, 18.05), (R(18.1), 18.1), (R(25.2), 25.2)]
    lathe(P, [RP_, RPD_, RPL_, RPD_, RP_, RPD_, RPL_, RPD_, RP_], n=n, angle=25)
    for z0, z1, off in ((1.6, 9.2, 0), (9.9, 17.4, .5), (18.1, 25.2, 0)):      # the plates overlap at upright seams
        for i in range(7):
            a = 360 / 7 * (i + off)
            with at((0, 0, 0), (0, 0, a)):
                r0, r1 = R(z0) * cos(pi / n) + .07, R(z1) * cos(pi / n) + .07
                skin([((Vector((-.32, -r0, z0)), Vector((.32, -r0, z0)), Vector((.32, -r1, z1)), Vector((-.32, -r1, z1))), Vector((0, -1, 0)))], RPL_, 20)
                for k in range(4):
                    t = (k + .5) / 4
                    stud(0, -(r0 + (r1 - r0) * t) - .01, z0 + (z1 - z0) * t, .17, RPD_, 5)
    for z in (9.55, 17.75):
        for i in range(21):
            with turned(360 / 21 * (i + .5), (R(z) + .16) * cos(pi / n)):
                stud(0, -.01, z, .15, RPD_, 4)
    lathe([(R(25.2) + .3, 25.1), (R(25.2) + .42, 25.4), (R(25.2) + .3, 25.9), (R(33) + .14, 32.6), (R(33) + .5, 32.9), (R(33) + .5, 33.7), (R(33) + .2, 34), (R(33) - .5, 34), (R(33) - .6, 31)], [BKL_, BKL_, BK_, BKL_, BK_, BKL_, BKL_, BKD_], n=n, angle=35)
    lathe([(R(33) - .6, 31.2), (0, 31.0)], BKD_, n=16, inside=True)
    for i in range(14):                                                       # the slots in the cap
        with turned(360 / 14 * (i + .5), (R(30) + .22) * cos(pi / n)):
            box((0, -.02, 30.1), (1.5, .7, 3.1), BKL_, .06, seg=1)
            face([(-.5, -.4, 28.9), (.5, -.4, 28.9), (.5, -.4, 31.3), (-.5, -.4, 31.3)], BKD_)
    with at((0, 0, 0)):                                                       # the horn and its cord
        y = -R(23)
        lathe([(.3, 0), (.42, .2), (.42, .9), (.6, 1.5), (.95, 2.1)], [QBD, QB, QB, QB], (0, y - .1, 23.2), (72, 0, 0), n=12, angle=45)
        lathe([(.9, 2.05), (.4, .9), (0, .9)], QBD, (0, y - .1, 23.2), (72, 0, 0), n=12, angle=45, inside=True)
        sweep([(.0, y - .3, 23), (.0, -R(14) - .5, 14), (0, -R(5.4) - .45, 5.4)], .07, ROPE, 4, caps=False)
        lathe([(0, 0), (.24, .1), (.3, .4), (.12, .95), (.2, 1.1), (.1, 1.3)], MH, (0, -R(5) - .45, 4.3), n=8, angle=50)
    for z in range(4, 31, 3):                                                 # rungs on the back
        with turned(180, R(z) * cos(pi / n)):
            sweep([(-.7, .1, z), (-.7, -.4, z), (.7, -.4, z), (.7, .1, z)], .08, BKL_, 4, caps=False)


def boat():
    """An orange boat in its davits. Everybody knows it, so everybody looks for it first."""
    L, B = 11., 3.7
    ts = between(-1, 1, 16)
    wide = lambda t: B * (1 - abs(t) ** 2.6) ** .62 + .02
    sheer = lambda t: 6.6 + 1.0 * abs(t) ** 2.4
    keel = lambda t: 2.15 + 2.9 * abs(t) ** 5
    prof = [(0, 0), (.45, .07), (.78, .26), (.94, .55), (1, 1)]
    def ring(t, s, inset=0., low=0.):
        out = []
        w, top, k = wide(t) - inset, sheer(t), keel(t) + low
        for a, b in prof:
            out.append(Vector((t * (L - inset) * (1 - .07 * (1 - b) * abs(t) ** 3), s * max(0, w) * a, k + (top - k) * b)))
        return out
    for s in SIDES:
        R = [ring(t, s) for t in ts]
        q = {}
        for a, b in zip(R, R[1:]):
            for j in range(4):
                c = (a[j] + b[j + 1]) / 2
                w = Vector((c.x * .15, c.y, c.z - 6.2))
                q.setdefault((ORD, OR_, OR_, ORL)[j], []).append(((a[j], b[j], b[j + 1], a[j + 1]), w))
        for m, k in q.items():
            skin(k, m, 50)
        for lev in (.3, .48):                                                 # the edges of the planks
            pts = []
            for t in ts:
                a = ring(t, s)
                k = 2
                f = (lev - prof[k][1]) / (prof[k + 1][1] - prof[k][1])
                v = a[k].lerp(a[k + 1], f)
                pts.append((v.x, v.y + s * .03, v.z))
            sweep(pts, .07, ORD, 3, angle=80)
        R = [ring(t, s, .32, .5) for t in ts]
        skin([((a[j], b[j], b[j + 1], a[j + 1]), -Vector((0, (a[j] + b[j + 1]).y, (a[j] + b[j + 1]).z / 2 - 7.5))) for a, b in zip(R, R[1:]) for j in range(4)], "qgyD:qorange", 50)
        rim = [Vector((t * L, s * wide(t), sheer(t))) for t in ts]
        hand([(p.x, p.y - s * .12, p.z + .05) for p in rim], [(-.28, -.18), (.28, -.18), (.3, .1), (.2, .2), (-.2, .2), (-.3, .1)], ORL, caps=True)
        for i in range(6):                                                    # the rope to hold on to
            a, b = -.86 + .287 * i, -.86 + .287 * (i + 1)
            f = lambda t, d: (t * L, s * (wide(t) + .16), sheer(t) - .25 - d)
            sweep([f(a + (b - a) * u, .9 * sin(pi * u)) for u in (0, .25, .5, .75, 1)], .1, ROPE, 4, caps=False)
            ico(f(a, 0), .16, QBD, 0)
        ico(f(b, 0), .16, QBD, 0)
    for x in (-6.5, -2.4, 2.4, 6.5):                                          # benches
        w = wide(x / L) * 2 - .7
        plank((x, 0, 5.7), (1.1, w, .2), "qgy:qorange", .05)
    for s in SIDES:
        sweep([(-3, s * 1.1, 5.95), (5, s * 1.5, 6.1)], .1, "qwdL:qcrate", 5)
        box((5.7, s * 1.55, 6.1), (1.7, .55, .1), "qwdL:qcrate", .03, seg=1)
    sweep([(0, 0, 2.15), (0, 0, 2.0)], .2, ORD, 4)
    box((0, 0, 2.2), (14, .3, .5), ORD, .05, seg=1)
    text("OLD PAL 7", (0, -3.63, 4.98), .95, "qcrL:qorange", (84, 0, 0), .05, fine=1)
    for s in SIDES:
        # the chock it would rest in
        xz([(s * 9 - 1, 0), (s * 9 + 1, 0), (s * 9 + .8, 1.5), (s * 9 - .8, 1.5)], 3.2, 6.4, CR, .08)
        box((s * 9, 0, 1.75), (1.9, 6.0, .5), "qmhD:qwood", .1, seg=1)
        sweep([(s * 9, -1.2, 1.9), (s * 8.9, -1.2, 3.6)], .2, CRD, 5, caps=False)
        sweep([(s * 9, 1.2, 1.9), (s * 8.9, 1.2, 3.6)], .2, CRD, 5, caps=False)
        # the davit: a riveted beam that bends inwards over the boat
        X = s * 11.6
        box((X, 3, .25), (2.4, 2.4, .5), CR, .08, seg=1)
        for a in SIDES:
            for b in SIDES:
                ico((X + a * .95, 3 + b * .95, .55), .15, QBD, 0)
        path = [Vector((X, 3, .4)), Vector((X, 3, 2.4)), Vector((X, 3, 8.6)), Vector((X - s * .15, 2.75, 10.6)), Vector((X - s * .75, 2.1, 12.3)), Vector((X - s * 1.7, 1.1, 13.25)), Vector((X - s * 2.7, .1, 13.35))]
        wid = [1.9, 1.45, 1.35, 1.35, 1.28, 1.15, .95]
        sec = [(-.5, -.42), (.5, -.42), (.5, .42), (-.5, .42)]
        sweep(path, wid, CR, section=[(a * 1.02, b * 1.02) for a, b in sec], angle=25)
        for z in (2.6, 8.4):
            box((X, 3, z), (1.8, 1.6, .4), CRL, .06, seg=1)
        for z in (3.6, 4.8, 6, 7.2):
            for a in SIDES:
                stud(X + a * .46, 3 - .585, z, .13, CRD, 5)
        T = path[-1]
        with at((T.x, T.y, T.z), (0, 0, 0)):
            with at((0, 0, 0), (90, 0, 0)):
                cyl((0, 0, 0), .52, 1.0, CRL, b=.08, n=12)
                cyl((0, 0, 0), .2, 1.2, QB, b=.04, n=8)
        lathe([(0, -1.5), (.34, -1.35), (.34, -.8), (0, -.6)], QBD, (T.x, T.y, T.z), n=8, angle=40)
        chain((T.x, T.y, 12.0), (T.x, T.y, 9.7), 4, .2, .08, QBD, 6)
        for g in SIDES:
            chain((T.x, T.y, 9.75), (s * 8.2, g * 1.9, 7.05), 4, .17, .065, QBD, 6)
        ico((T.x, T.y, 9.72), .26, QBD, 1)


def chair():
    """Striped canvas on a frame of two crossed pairs of legs, slung from the top rod to the front one."""
    W = 1.75
    bar_ = lambda a, b, w=.24, d=.34, m="qwdB:qcrate": sweep([a, b], 1, m, section=[(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)], angle=20)
    for s in SIDES:
        x = s * W
        bar_((x, -2.9, .12), (x, 3.05, 4.9), d=.36)                            # foot in front to the head behind
        bar_((x - s * .3, 2.3, .12), (x - s * .3, -3.0, 2.05))                 # the seat frame
        bar_((x + s * .0, -1.6, 2.72), (x + s * .0, 1.7, 2.9), .44, .16, "qwd:qcrate")
        bar_((x + s * .02, -1.35, .9), (x + s * .02, -1.35, 2.7), .2, .26)
        for y, z in ((-.35, 1.55), (1.1, 3.25), (-1.35, 1.35)):
            with side(s * (W + .13), y, z):
                stud(0, 0, 0, .11, QB, 5)
        bar_((x - s * .15, 1.95, 4.0), (x - s * .15, 2.85, .15), .18, .24)
    for y, z, r in ((-2.5, .42, .1), (3.0, 4.72, .14), (-2.95, 2.05, .14), (2.25, .35, .1), (1.9, 3.9, .08)):
        sweep([(-W, y, z), (W, y, z)], r, "qwdC:qcrate", 7)
    path = curve([(3.0, 4.86), (1.9, 3.35), (.75, 1.95), (-.4, 1.42), (-1.7, 1.62), (-2.75, 2.1), (-3.06, 2.1), (-2.95, 1.9)] if False else [(0, 3.02, 4.9), (0, 1.95, 3.3), (0, .8, 1.95), (0, -.4, 1.4), (0, -1.7, 1.6), (0, -2.75, 2.16), (0, -3.1, 2.1), (0, -2.98, 1.9)], 2)
    k = 9
    top = [[(-1.42 + 2.84 * i / k, p[1], p[2]) for i in range(k + 1)] for p in path]
    tone = lambda i, j: "qrd:qcanvas" if j % 2 == 0 else "qcrL:qcanvas"
    grid(top, tone, 40, inside=True)
    grid([[(x, y + .05, z - .07) for x, y, z in r] for r in top], tone, 40)


def column():
    """A mahogany pillar with brass flutes at foot and head, as in the ballroom."""
    box((0, 0, .35), (3, 3, .7), MB, .1, seg=1)
    box((0, 0, 1.7), (2.6, 2.6, 2.0), MH, .1, seg=1)
    for a in range(4):
        with at((0, 0, 0), (0, 0, 90 * a)):
            panel(0, 1.75, 1.9, 1.3, -1.3, MHL, .07, .14)
            box((0, -1.28, .82), (2.66, .1, .16), QB, 0, seg=1)
    lathe([(1.34, 2.7), (1.38, 2.85), (1.15, 3.0), (1.25, 3.2), (1.0, 3.4)], QB, n=18, angle=40)
    n = 32
    ring = lambda z, r: [(r * (1 if i % 4 < 2 else .9) * cos(2 * pi * i / n), r * (1 if i % 4 < 2 else .9) * sin(2 * pi * i / n), z) for i in range(n)]
    grid([ring(3.35, .98), ring(6.0, .97)], lambda i, j: QB if j % 4 == 0 else CRD if j % 4 == 2 else CR, 20, True)
    lathe([(1.02, 5.9), (1.1, 6.0), (1.1, 6.2), (.96, 6.3)], QB, n=18, angle=40)
    grid([ring(6.25, .96), ring(14.4, .86)], lambda i, j: CRL if j % 4 == 0 else CRD if j % 4 == 2 else CR, 20, True)
    lathe([(.9, 14.3), (1.05, 14.45), (1.05, 14.65), (.88, 14.8), (.92, 15.2), (1.05, 15.7), (1.38, 16.3)], [QB, QB, QB, QBD, QB, QB], n=18, angle=45)
    for i in range(8):                                                       # leaves of brass
        d, e = dirv(45 * i), dirv(45 * i + 90)
        for z0, L, r0 in ((14.85, 1.25, .9), (15.4, 1.05, 1.02)) if i % 2 == 0 else ((15.0, 1.3, .92),):
            a, b, c = d * r0 + Z * z0, d * (r0 + .25) + Z * (z0 + L * .7), d * (r0 + .62) + Z * (z0 + L * .92)
            skin([((a - e * .24, a + e * .24, b + e * .3, b - e * .3), d), ((b - e * .3, b + e * .3, c), d - Z * .3)], QBL, 50)
            skin([((b - e * .3, b + e * .3, c), Z - d * .3)], QBD, 50)
    box((0, 0, 16.55), (2.9, 2.9, .5), QB, .12, seg=1)
    box((0, 0, 17.4), (2.6, 2.6, 1.2), MH, .08, seg=1)
    for a in range(4):
        with at((0, 0, 0), (0, 0, 90 * a)):
            panel(0, 17.35, 1.9, .7, -1.3, MHL, .06, .1)
            lathe([(.22, 0), (.3, .16), (.12, .3), (.14, .5), (.3, .62)], QB, (0, -1.25, 9.9), n=7, angle=50) if a in (0, 2) else None
            if a in (0, 2):                                                  # a small lamp on two sides
                sweep([(0, -.85, 10.1), (0, -1.25, 10.1)], .09, QB, 5)
                lathe([(.2, 0), (.4, .35), (.36, .85), (.18, 1.15), (0, 1.2)], PW, (0, -1.25, 10.5), n=8, angle=60)


def rail():
    """Posts at 5.6 and in the middle. The bars run right to the ends, so that one joins the next."""
    for x in (-5.6, 0, 5.6):
        lathe([(.5, 0), (.5, .14), (.36, .24), (.25, .46), (.22, .5), (.22, 3.3), (.33, 3.36), (.33, 3.62), (.2, 3.66)], [QBD, QB, QB, QBD, QB, QBD, QB, QB], (x, 0, 0), n=7, angle=45)
        ico((x, 0, 3.88), .32, QBL, 1)
    for z, r in ((3.48, .165), (1.85, .14)):
        sweep([(-6, 0, z), (6, 0, z)], r, QB, 6)
    for x in (-5.6, 0, 5.6):
        sweep([(x - .3, 0, 1.85), (x + .3, 0, 1.85)], .26, QBD, 6)


def cabin_door():
    """The mahogany frame with its round corners. What is behind the leaf is a dark cabin with somebody's coat."""
    def o(w, h, r, z=0):
        return [(x, q + z) for x, q in arch(w, h, r, 4)]
    big, mid_, small = o(8, 10, 2.2), o(7.1, 9.6, 1.9), o(5.9, 9.0, 1.5)
    ringplate(big, mid_, .6, .95, MH, .1)
    ringplate(mid_, small, .6, 1.1, MHL, .14)
    for s in SIDES:
        box((s * 3.5, -.1, .55), (1.1, 1.3, 1.1), MHD, .08, seg=1)
    box((0, 0, .1), (6.2, 1.2, .2), QB, .04, seg=1)
    face([(x, .35, z) for x, z in small], "qnight:zglossy")
    for z in (3.2, 6.1):                                                       # bunks in the dark
        box((1.2, .3, z), (3.2, .2, .5), MHD, .03, seg=1)
        box((1.2, .25, z + .35), (3.0, .2, .3), LND, .03, seg=1)
    frame([(x * .93, -.5, z * .97 + .25) for x, z in o(7.1, 9.6, 1.9)], .05, GI, 3)
    sweep([(-2.0, .2, 7.9), (-2.0, -.05, 7.9)], .08, GI, 4)
    loft([[(-2.0 + a * .15, .1 + b * .05, 7.8) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(-2.0 + a * .6, .1 + b * .12, 7.0) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(-2.0 + a * .7, .1 + b * .15, 3.6) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]], "qaquaD:qlinen", 30)


def leaf_():
    """The leaf, hung on its left edge, its front half a stud before the frame's middle."""
    with at((2.6, .12, 0)):
        pts = [(x, z) for x, z in arch(5.6, 8.7, 1.35, 4)]
        xz([(x, z + .2) for x, z in pts], .18, .36, MH, .06)
        frame([(x * .86, -.2, .55 + z * .93) for x, z in arch(5.6, 8.7, 1.35, 3)], .06, GI, 3)
        with at((0, -.18, 6.5)):
            porthole(.95, QB, "qpane:zglossy", 18, 8, .26)
        plane([(-.55, -.36, 6.9), (-.2, -.36, 7.15), (.1, -.36, 6.0), (-.2, -.36, 5.9)], "qskyL:zglossy", (0, -1, 0))
        box((-.05, -.24, 4.3), (2.5, .14, .82), QB, .05, seg=1)
        text("DO NOT WAKE", (-.05, -.32, 4.3), .27, INKY, depth=.01, fine=1)
        box((2.15, -.25, 4.15), (.5, .14, 1.35), QB, .05, seg=1)
        lathe([(.12, 0), (.12, .3), (.3, .42), (.3, .6), (0, .68)], QB, (2.15, -.3, 4.25), (90, 0, 0), n=9, angle=50)
        face([(2.1, -.33, 3.65), (2.2, -.33, 3.65), (2.2, -.33, 3.85), (2.1, -.33, 3.85)], INKY)
        panel(0, 2.1, 3.8, 2.3, -.18, MHL, .07, .2)
        with at((0, .18, 0), (0, 0, 180)):
            panel(0, 2.1, 3.8, 2.3, 0, MHL, .05, .2)
            panel(0, 6.2, 3.8, 3.2, 0, MHL, .05, .2)
        for z in (1.5, 7.3):                                                   # hinges
            cyl((-2.72, -.2, z), .12, 1.1, QB, b=.03, n=7)
            box((-2.42, -.2, z), (.5, .07, .9), QB, .02, seg=1)


def porthole_panel():
    """A plate of the hull. The ring is fixed, the pane is a piece of its own."""
    P, R_ = 20, 2.05
    c = [(R_ * cos(2 * pi * i / P), 4.6 + R_ * sin(2 * pi * i / P)) for i in range(P)]
    def sq(x, z):
        u, v = x / 4, (z - 4.6) / (3.4 if z > 4.6 else 4.6 - .6)
        k = 1 / max(abs(u), abs(v), 1e-6)
        return x * k, 4.6 + (z - 4.6) * k
    F_ = Vector((0, -1, 0))
    q = []
    for i in range(P):
        a, b = c[i], c[(i + 1) % P]
        A, B = sq(*a), sq(*b)
        q.append(((Vector((a[0], -.1, a[1])), Vector((b[0], -.1, b[1])), Vector((B[0], -.1, B[1])), Vector((A[0], -.1, A[1]))), F_))
        if abs(abs(A[0]) - 4) > 1e-3 or abs(abs(B[0]) - 4) > 1e-3:
            if abs(abs(A[0]) - 4) < 1e-3 or abs(abs(B[0]) - 4) < 1e-3:
                s, t = (A, B) if abs(abs(A[0]) - 4) < 1e-3 else (B, A)
                q.append(((Vector((s[0], -.1, s[1])), Vector((s[0], -.1, t[1])), Vector((t[0], -.1, t[1]))), F_))
    skin(q, CR, 20)
    box((0, .25, 7.9), (8, .3, .2), CRL, 0, seg=1)
    for s in SIDES:
        box((s * 3.9, .1, 4.2), (.2, .5, 7.6), CRD, 0, seg=1)
        box((s * 2.95, -.13, 4.25), (.12, .08, 7.4), CRD, 0, seg=1)
        for i in range(7):
            stud(s * 3.45, -.11, 1.2 + i * 1.03, .12, CRL, 4)
    box((0, -.05, .32), (8, .7, .64), MH, .08, seg=1)
    face([(x * 1.02, .32, 4.6 + (z - 4.6) * 1.02) for x, z in c], BKD_)
    with at((0, 0, 4.6), (90, 0, 0)):
        lathe([(1.84, -.3), (1.84, .2), (2.0, .34), (2.42, .34), (2.56, .1)], QB, n=P, angle=35, inside=True)
    for i in range(8):
        a = 2 * pi * (i + .5) / 8
        stud(cos(a) * 2.22, -.34, 4.6 + sin(a) * 2.22, .13, QBL, 4)
    for a in (0, 90, 180, 270):
        with at((0, -.34, 4.6), (0, a, 0)):
            box((2.3, -.02, 0), (.7, .2, .26), QBL, .05, seg=1)


def pane_():
    """The glass with the sea behind it. Gone when something breaks it."""
    P = 14
    y = lambda x: .0
    c = [(1.9 * cos(2 * pi * i / P), 1.9 * sin(2 * pi * i / P)) for i in range(P)]
    levels = [(-1.95, -1.25, "qnight:zglossy"), (-1.25, -.6, "qseaD:zglossy"), (-.6, -.15, "qsea:zglossy"), (-.15, .25, "qskyL:zglossy"), (.25, 1.0, "qsky:zglossy"), (1.0, 1.95, "qsea:zglossy")]
    for z0, z1, m in levels:
        bm_pts = []
        half = lambda z: math.sqrt(max(0, 1.9 ** 2 - z * z))
        n = 4
        rows = [[(-half(z), 0, z), (half(z), 0, z)] for z in (max(-1.9, z0) + (min(1.9, z1) - max(-1.9, z0)) * i / n for i in range(n + 1))]
        grid(rows, m, 20)
    for p in ([(-1.3, .18), (-1.0, .5), (-.6, .55), (-.2, .9), (.3, .8), (.55, .55), (1.0, .5), (1.4, .18)], [(-1.2, 1.1), (-.7, 1.28), (-.1, 1.2), (.3, 1.05)]):
        plane([(x, -.05, z) for x, z in p], "qskyL:zglossy", (0, -1, 0))
    for i in range(17):                                       # the crests of the waves
        z = -.25 - 1.3 * (i / 16) ** 1.1
        x, w = 1.3 * sin(i * 2.4) * math.sqrt(max(.1, 1 - (z / 1.95) ** 2)), .18 + .3 * (i / 16)
        plane([(x - w, -.05, z), (x - w * .2, -.05, z + .03 + .07 * i / 16), (x + w, -.05, z - .01), (x - w * .1, -.05, z - .01)], ("qskyL:zglossy", "qsea:zglossy", "qsky:zglossy")[i % 3], (0, -1, 0))


def pool():
    """A round tub let into a low rim of tiles, with a ladder at either side. The map brings the water."""
    W = 13.
    N = 40
    def sq(r, c, z, n=N):
        """A square with round corners, half as wide as r."""
        out = []
        for a0, sx, sy in ((-90, 1, -1), (0, 1, 1), (90, -1, 1), (180, -1, -1)):
            for k in range(n // 4):
                a = rad(a0 + 90 * k / (n // 4 - 1))
                out.append((sx * (r - c) + c * cos(a), sy * (r - c) + c * sin(a), z))
        return out
    rows = [sq(13, 3.2, 0), sq(13, 3.2, .35), sq(12.86, 3.1, .4), sq(12.86, 3.1, 1.75), sq(13, 3.2, 1.85), sq(13, 3.2, 2.1), sq(12.88, 3.1, 2.24), sq(11.12, 2.0, 2.24), sq(11, 1.9, 2.1), sq(11, 1.9, 1.85), sq(11.1, 1.95, 1.8), sq(11.1, 1.95, .1)]
    T, Td = "qaqua:zglossy", "qaquaD:zglossy"
    M = [MHD, MHD, CR, CRL, CRL, CRL, CRL, CRL, CRL, CRD, T]
    grid(rows, lambda i, j: (T if j % 2 else Td) if i == 10 else (CR if j % 10 < 9 else CRD) if i == 2 else M[i], 35, True)
    face([(-11.1, -11.1, .12), (11.1, -11.1, .12), (11.1, 11.1, .12), (-11.1, 11.1, .12)], Td)
    for k in (-2, -1, 0, 1, 2):                                               # lanes of lighter tiles on the bottom
        face([(k * 4 - .25, -10, .15), (k * 4 + .25, -10, .15), (k * 4 + .25, 10, .15), (k * 4 - .25, 10, .15)], T)
    for a in range(4):                                                        # planks outside, a strip of tiles on the rim, lamps
        with at((0, 0, 0), (0, 0, 90 * a)):
            n = 15
            for i in range(n):
                x = -9.6 + 19.2 * i / (n - 1)
                face([(x - .55, -12.05 - .35, 2.26), (x + .55, -12.05 - .35, 2.26), (x + .55, -11.75, 2.26), (x - .55, -11.75, 2.26)], T if i % 2 else Td)
            for x in (-6.4, 0, 6.4):
                panel(x, 1.08, 5.6, 1.0, -12.86, CRL, .07, .16)
            for i in range(9):
                stud(-9.6 + 2.4 * i, -13, .2, .1, QBD, 4)
    for s in SIDES:
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            for x in (-.9, .9):
                pts = soft([(x, -12.3, 2.2), (x, -12.3, 4.6 - .0), (x, -10.75, 4.6), (x, -10.75, .5)], .75, 4) if False else soft([(x, -12.3, 2.2), (x, -12.3, 2.82), (x, -10.75, 2.82), (x, -10.75, .4)], .5, 3)
                sweep(pts, .11, SSL, 7)
                lathe([(.26, 0), (.26, .1), (.14, .14)], SSL, (x, -12.3, 2.24), n=8)
            for z in (.7, 1.5):
                box((0, -10.75, z), (1.8, .4, .1), SSL, .03, seg=1)
    with at((-12, 12, 2.24)):                                                 # a towel that somebody left, to keep the place
        box((0, 0, .1), (1.7, 1.1, .2), RV, .06, seg=1)
        box((0, 0, .27), (1.5, 1.0, .16), LNL, .06, seg=1)


MODELS = {"ShipFunnel": funnel, "Lifeboat": boat, "ShipDeckChair": chair, "ShipColumn": column, "BrassRail": rail, "ShipCabinDoor": cabin_door, "CabinLeaf": leaf_, "PortholePanel": porthole_panel, "PortholeGlass": pane_, "SunPool": pool}
