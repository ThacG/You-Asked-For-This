"""The plush bear everybody wants, a balloon, and the wooden bear that says how tall you have to be."""
from fairkit import *  # noqa: F403
import numpy as np

FU, FUD, FUL, MZ, MZD = "yfu:ypelt", "yfuD:ypelt", "yfuL:ypelt", "ymz:ypelt", "ymzD:ypelt"
THREAD = "yst:yfelt"
CA, CAD, CAL = "yca:ypaint", "ycaD:ypaint", "ycaL:ypaint"


def plushbear():
    """Sits there with open arms. It is worn on the back as well, so its back is finished too."""
    body = S.ball((0, .45, 2.95), (2.5, 2.1, 2.95))
    head = S.join(S.ball((0, -.1, 7.0), (2.5, 2.1, 2.05)), S.ball((0, -.55, 6.35), (2.2, 1.6, 1.3)), k=.5)
    muzzle = S.ball((0, -1.95, 6.35), (1.18, .95, .86))
    ears = [S.cut(S.ball((s * 2.0, .05, 8.72), (1.05, .5, 1.05)), S.ball((s * 2.02, -.62, 8.72), (.68, .42, .68)), k=.1) for s in SIDES]
    arms = [S.limb([(s * 1.95, .1, 4.75), (s * 2.85, -.5, 3.9), (s * 3.15, -1.45, 2.85)], [.78, .82, .8]) for s in SIDES]
    legs = [S.limb([(s * 1.3, -.3, 1.15), (s * 2.1, -1.75, 1.15)], [1.12, 1.05]) for s in SIDES]
    way = [Vector((s * .42, -1, .12)).normalized() for s in SIDES]
    mid = [Vector((s * 2.28, -2.1, 1.28)) for s in SIDES]
    def foot(i):
        o, w = np.array(mid[i], np.float32), np.array(way[i], np.float32)
        def f(p):                                                          # a flat cushion with a round rim
            q = p - o
            a = q @ w
            r = np.linalg.norm(q - a[:, None] * w, axis=1)
            d = np.stack([r - .92, np.abs(a) - .28], 1)
            return np.linalg.norm(np.maximum(d, 0), axis=1) + np.minimum(d.max(1), 0) - .34
        return f
    feet = [foot(i) for i in (0, 1)]
    tail = S.ball((0, 2.45, 1.25), .62)
    fur = S.join(S.join(body, head, k=.42), *ears, *arms, *legs, *feet, tail, k=.22)
    shape = S.join(fur, muzzle, k=.1)
    flat = lambda p: np.maximum(shape(p), .02 - p[:, 2])
    pad = lambda i, p: np.linalg.norm((p - np.array(mid[i], np.float32)) - ((p - np.array(mid[i], np.float32)) @ np.array(way[i], np.float32))[:, None] * np.array(way[i], np.float32), axis=1)
    ahead = lambda i, p: (p - np.array(mid[i], np.float32)) @ np.array(way[i], np.float32)
    ear = lambda s, p: np.hypot(p[:, 0] - s * 2.03, p[:, 2] - 8.74) - .68
    def tone(q):
        p = np.array(q, np.float32)[None]
        if muzzle(p)[0] < .06 and p[0, 1] < -1.5:
            return MZ
        for i in (0, 1):
            if ahead(i, p)[0] > .3 and pad(i, p)[0] < .9:
                return MZ
        for s in SIDES:
            if ear(s, p)[0] < 0 and p[0, 1] < -.1:
                return MZD
        return None
    lines = (lambda p: np.where(p[:, 1] < -1.2, fur(p) - .035, 1), *(lambda p, i=i: np.where(ahead(i, p) > .3, pad(i, p) - .9, 1) for i in (0, 1)),
             *(lambda p, s=s: np.where((p[:, 1] < -.1) & (p[:, 2] > 7.7), ear(s, p), 1) for s in SIDES))
    S.sculpt(flat, (-4.2, -3.5, 0), (4.2, 3.2, 10), FU, 2280, 140, tone=tone, lines=lines)
    hit = lambda x, z, lift=.02: Vector(S.touch(flat, (x, -6, z), (0, 1, 0), 9)) - Vector((0, lift, 0))
    # eyes like buttons, a nose, a smile in thread
    for s in SIDES:
        p = hit(s * .98, 7.22, 0)
        n = Vector((s * .36, -1, .1))
        with at(tuple(p), look_to(n)):
            with at((0, 0, 0), (90, 0, 0)):
                lathe([(.4, -.1), (.4, .08), (.3, .2), (0, .26)], DARKEST, n=10, angle=60)
            ico((-.1, -.235, .12), (.08, .035, .08), WHITE_, 1)
        sweep([tuple(hit(s * x, z, .0)) for x, z in ((.7, 8.02), (.98, 8.12), (1.26, 7.98))], .06, THREAD, 3, angle=80)
    p = hit(0, 6.78, 0)
    ico((0, p.y - .05, 6.82), (.4, .24, .28), "ywi:zglossy", 2)
    sweep([tuple(hit(0, z, 0)) for z in (6.6, 6.4, 6.22)], .05, THREAD, 3, caps=False, angle=80)
    for s in SIDES:
        sweep([tuple(hit(s * x, z, 0)) for x, z in ((0, 6.22), (.22, 6.06), (.48, 6.04), (.72, 6.22))], .055, THREAD, 3, angle=80)
    # seams
    dash = lambda a, b, r=.05: sweep([a, b], r, THREAD, 3, caps=False, angle=80)
    for k in range(6):
        z = 1.25 + .48 * k
        dash(tuple(hit(0, z, 0)), tuple(hit(0, z + .26, 0)))
    for i in (0, 1):
        w = way[i]
        u = w.cross(Z).normalized()
        v = u.cross(w)
        for k in range(10):
            a = 2 * pi * k / 10 + .2
            d = u * cos(a) + v * sin(a)
            dash(tuple(mid[i] + w * .6 + d * .74), tuple(mid[i] + w * .585 + d * 1.04))
    for k in range(4):                                                  # the back
        q = [S.touch(flat, (0, 7, 2.9 + k * .5 + e), (0, -1, 0), 9) for e in (0, .28)]
        dash(*q)
    for k in range(5):                                                  # and over the head
        a0, a1 = (rad(38 + 17 * k + e) for e in (0, 9))
        q = [S.touch(flat, (0, -.1 - 6 * cos(a), 7 + 6 * sin(a)), (0, cos(a), -sin(a)), 9) for a in (a0, a1)]
        dash(*q)
    # the bow
    y0 = hit(0, 4.85, 0).y - .12
    with at((0, y0, 4.72)):
        for s in SIDES:
            rows = []
            for t, h, d in ((0, .2, .1), (.35, .5, .3), (.8, .72, .36), (1.25, .7, .3), (1.5, .52, .1)):
                x = s * t
                rows.append([(x, -d * cos(rad(e)) - .1 * sin(pi * t / 1.5), h * sin(rad(e)) + .1 * t) for e in range(0, 360, 60)])
            loft(rows, RV, 60)
            tailp = [(s * .1, -.1, -.05), (s * .62, -.32, -1.05), (s * .78, -.42, -1.55)]
            wid = [.16, .32, .36]
            f = [[Vector((x - w, y, z)), Vector((x + w, y, z))] for (x, y, z), w in zip(tailp, wid)]
            f[2][0].z -= .12
            quads = [((f[a][0], f[a][1], f[a + 1][1], f[a + 1][0]), Vector((0, -1, .2))) for a in (0, 1)]
            skin(quads, RVD, 60), skin([(tuple(p_ + Vector((0, .07, 0)) for p_ in q), -n_) for q, n_ in quads], RVD, 60)
        ico((0, -.22, 0), (.32, .26, .34), RVD, 1)


def balloon():
    """Red, on a string that cannot make up its mind."""
    prof = [(.1, 3.42), (.5, 3.62), (1.02, 4.2), (1.36, 4.9), (1.48, 5.5), (1.42, 6.02), (1.18, 6.48), (.8, 6.8), (.4, 6.95), (0, 7.0)]
    lathe(prof, "yba:zglossy", n=16, angle=80)
    lathe([(.3, 3.12), (.26, 3.2), (.1, 3.42)], RDD, n=8, angle=50)
    lathe([(0, 3.14), (.3, 3.12)], RDD, n=8, inside=True)
    line = curve([(0, 0, 3.2), (.16, 0, 2.6), (-.26, .1, 1.9), (.22, 0, 1.15), (-.06, -.1, .5), (.14, 0, 0)], 4)
    sweep(line, .045, "ymzD:yfelt", 3, angle=90)


def heightbear():
    """His paw is five studs over the ground. Whoever fits under it has to wait a few years."""
    box((0, 0, .28), (4.0, 1.7, .55), RD, .1, seg=1)
    y0 = .3
    def cut(pts, back, h, m, n=2, b=.05):
        xz(smooth(pts, n) if n > 1 else pts, back, h, m, b)
    # the ruler
    xz([(.55, .5), (1.95, .5), (1.95, 4.95), (.55, 4.95)], .1, .28, CM, .04)
    for i in range(8):
        z = .95 + .5 * i
        long = .62 if i % 2 == 0 else .4
        plane([(1.86 - long, -.195, z), (1.86, -.195, z), (1.86, -.195, z + .09), (1.86 - long, -.195, z + .09)], DARKEST, (0, -1, 0))
    # body with feet and the left arm on the hip
    cut([(-1.5, .5), (-1.62, .85), (-1.3, 1.3), (-1.35, 2.2), (-1.3, 3.2), (-1.15, 4.4), (-.7, 5.2), (.3, 5.2), (.75, 4.5), (.95, 3.3), (.9, 2.1), (.9, 1.3), (1.15, .85), (1.0, .5)], y0, .55, CAD)
    cut([(-1.25, .56), (-1.38, .85), (-1.1, 1.3), (-1.13, 2.2), (-1.05, 3.4), (.7, 3.4), (.7, 2.1), (.66, 1.3), (.9, .85), (.78, .56)], -.25, .06, CA, 2, 0)
    for x in (-.86, .42):                                                  # paws
        cut([(x - .5, .56), (x - .46, .98), (x, 1.14), (x + .46, .98), (x + .5, .56)], -.31, .2, CAL, 2, .05)
        for k in (-.16, .14):
            plane([(x + k - .025, -.515, .6), (x + k + .025, -.515, .6), (x + k + .025, -.515, .85), (x + k - .025, -.515, .85)], CAD, (0, -1, 0))
    flatly(egg(-.22, 2.2, .72, .62, 12), -.33, CM)
    # waistcoat, shirt, buttons
    cut([(-1.22, 2.55), (-.72, 2.28), (-.24, 2.75), (.22, 2.28), (.78, 2.55), (.82, 3.6), (.62, 4.5), (.3, 5.0), (-.72, 5.0), (-1.05, 4.4), (-1.2, 3.5)], -.25, .16, RD, 1, .04)
    flatly([(-.66, 4.95), (-.22, 3.75), (.24, 4.95)], -.43, CM)
    sweep([(-.22, -.42, 3.75), (-.24, -.42, 2.78)], .03, RDD, 3, caps=False)
    for z in (3.5, 3.08):
        stud(-.08, -.41, z, .1, QB, 6)
    # the arm on the hip, and the one that measures
    cut([(-1.02, 4.75), (-1.55, 4.3), (-1.95, 3.65), (-1.85, 3.1), (-1.35, 2.7), (-.95, 2.85), (-1.0, 3.2), (-1.4, 3.5), (-1.2, 3.9), (-.8, 4.3)], -.2, .34, CA)
    cut([(.35, 4.95), (.55, 4.35), (.95, 4.8), (1.5, 5.02), (1.95, 5.0), (2.1, 5.3), (1.9, 5.62), (1.3, 5.62), (.75, 5.4)], -.2, .36, CA)
    for x in (1.72, 1.88):
        plane([(x, -.575, 5.08), (x + .04, -.575, 5.08), (x + .04, -.575, 5.28), (x, -.575, 5.28)], CAD, (0, -1, 0))
    # the head
    with at((-.22, 0, 5.0), (0, 5, 0)):
        for s in SIDES:
            xz(egg(s * .95, 2.35, .52, .52, 10), .28, .5, CAD, .05), flatly(egg(s * .95, 2.35, .33, .33, 8), -.25, CAL)
        xz(egg(0, 1.35, 1.32, 1.25, 16), .32, .68, CA, .08)
        xz(egg(0, .92, .74, .62, 12), -.34, .14, CM, .05)
        flatly(egg(0, 1.28, .24, .17, 8), -.52, DARKEST)
        for s in SIDES:
            sweep([(s * .72, -.38, 1.55), (s * .52, -.38, 1.72), (s * .3, -.38, 1.57)], .05, DARKEST, 3, angle=90)
            sweep([(0, -.5, .95), (s * .2, -.5, .82), (s * .42, -.5, .98)], .04, DARKEST, 3, angle=90)
        flatly(egg(0, .74, .15, .1, 8), -.5, PINKY)
        # bow tie
        for s in SIDES:
            xz([(0, .12), (s * .55, .34), (s * .55, -.14), (0, .04)][::s], -.34, .16, RDB, .0)
        box((0, -.46, .09), (.2, .16, .22), RDD, .03, seg=1)
    # behind: a strut
    box((-.2, .38, 2.9), (.34, .2, 4.8), WO, .04, seg=1)
    sweep([(-.2, .45, 4.2), (-.2, .78, .5)], .12, WOD, 4, caps=False, angle=30)


MODELS = {"PlushBear": plushbear, "PrizeBalloon": balloon, "HeightBear": heightbear}
