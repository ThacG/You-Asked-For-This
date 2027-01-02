"""Everything you can win something at: the stall with the tins, the big one, the bell, the tins themselves."""
from fairkit import *  # noqa: F403


def striped_ball(p, r, a=RD, b=CM, n=8, turn=0):
    """A ball with upright stripes."""
    with at(p, (18, turn, 0)):
        grid([[Vector((r * cos(rad(e)) * cos(2 * pi * i / n), r * cos(rad(e)) * sin(2 * pi * i / n), r * sin(rad(e)))) for i in range(n + 1)] for e in (-88, -45, 0, 45, 88)], lambda i, j: (a, b)[j % 2], 80)


def pennant(p, h, m=YE, way=1):
    x, y, z = p
    sweep([(x, y, z), (x, y, z + h)], .06, QB, 4, caps=False)
    ico((x, y, z + h), .13, QB, 1)
    q = (Vector((x, y, z + h - .1)), Vector((x, y, z + h * .45)), Vector((x + way * h * .8, y + .1, z + h * .72)))
    skin([(q, Vector((0, -1, 0)))], m), skin([(tuple(v + Vector((0, .03, 0)) for v in q), Vector((0, 1, 0)))], m)


def stall(W, D, eave, ridge, n, front, drop, tin_top=4.):
    """Counter of boards, walls, turned posts, a cornice with bulbs, scallops and a striped tent. Open to the front."""
    w, d = W / 2, D / 2
    box((0, .3, .2), (W - .5, D - 1.1, .4), WOD, .08, seg=1)
    yc = -d + .55
    planked(-w + .4, w - .4, .35, tin_top - .55, yc, n, RD, CM, lift=.07, gap=0)
    box((0, yc - .05, .5), (W - .7, .3, .55), RDD, .07, seg=1)
    box((0, yc + .7, tin_top - .28), (W - .3, 2.2, .55), WO, .12, seg=1)                            # the board you lean on
    box((0, yc - .28, tin_top - .62), (W - .5, .3, .24), QB, .06, seg=1)
    inner = (RDD, "yrdD:ypeel", RDB)
    yb = d - .5
    for s in SIDES:
        with side(s * (w - .35)):
            planked(-d + .55 if s > 0 else -d + .6, d - .6 if s > 0 else d - .55, .35, tin_top, 0, 9, RD, CM, lift=.06, gap=0)
            planked(-2.0 if s > 0 else .6 - d, d - .6 if s > 0 else 2.0, tin_top, eave, 0, 7, RD, CM, lift=.06, gap=0)
            box((0, -.1, tin_top), (D - 1.2, .36, .3), WO, .06, seg=1)
        a, b = ((w - .55, yb), (w - .55, -2.0)) if s > 0 else ((-w + .55, -2.0), (-w + .55, yb))
        boards(a, b, tin_top, eave, 4, inner, .04, 0)
        box((s * (w - .45), -1.9, (tin_top + eave) / 2), (.5, .5, eave - tin_top), WO, .08, seg=1)
        box((s * (w - .35), d - .55, eave / 2), (.7, .7, eave), RDB, .1, seg=1)
        box((s * (w - .4), yc + .1, (tin_top - .5) / 2), (.75, .75, tin_top - .5), RDB, .1, seg=1)
        ballknob((s * (w - .1), -d + .2 if W < 20 else -d + .35, eave + .4), .34, GI, 8)
        column(s * (w - .62), -d + .95, tin_top, eave - .1, .36 if W < 20 else .44, CM, GI, 10)
    with at((0, yb + .1, 0), (0, 0, 180)):
        planked(-w + .5, w - .5, .35, eave, 0, n, RD, CM, lift=.06, gap=0)
        box((0, -.12, eave * .5), (W - 1.2, .24, .6), WO, .06, seg=1)
    boards((-w + .6, yb - .1), (w - .6, yb - .1), .4, eave, 12, inner, .05, 0)
    # cornice and scallops all the way round, tent
    yf = front
    box((0, (-d + yf) / 2 + .02, eave + .1), (W + .1, yf + d + .2, .6), RD, .1, seg=1)
    for s in SIDES:
        box((s * (w - .05), 0, eave + .1), (.5, D - .5, .6), RD, .1, seg=1)
    box((0, d - .1, eave + .1), (W, .5, .6), RD, .1, seg=1)
    lo, k = eave - .1, n + 2 if n % 2 else n + 1
    valance([(-w - .05, -d - .06, lo), (w + .05, -d - .06, lo)], drop, k)
    valance([(w + .1, -d, lo), (w + .1, d, lo)], drop, 9, out=(1, 0, 0))
    valance([(-w - .1, d, lo), (-w - .1, -d, lo)], drop, 9, out=(-1, 0, 0))
    valance([(w, d + .18, lo), (-w, d + .18, lo)], drop, k, out=(0, 1, 0), both=False)
    bulbs([(-w + .5 + (W - 1) * i / (n - 1), -d - .1, eave + .12) for i in range(n)], .25)
    for s in SIDES:
        bulbs([(s * (w + .04), -d + 1 + (D - 2) * i / 6, eave + .12) for i in range(7)], .25, (s, 0, 0))
    dd = d - .1 - yf
    tent(W + .2, dd, eave + .35, ridge - eave - .35, (W * .24, .5), n + 1 if n % 2 == 0 else n, 7, sag=.3, steps=4, y0=(yf + d - .1) / 2, y1=.5, under=CRD)
    box((0, .5, ridge + .02), (W * .24 + .3, .75, .2), RDD, .06, seg=1)
    for i in range(-1, 2):                                                                       # lamps under the roof
        bulb((i * W * .28, -.6, eave + .2), .42, (0, 0, -1), socket=QB, n=8)


def shelf(x0, x1, z, y0, y1, n=3):
    box(((x0 + x1) / 2, (y0 + y1) / 2, z - .13), (x1 - x0, y1 - y0, .26), WOC, .05, seg=1)
    box(((x0 + x1) / 2, y0 - .03, z - .05), (x1 - x0, .14, .5), QB, .04, seg=1)
    for i in range(n):
        x = x0 + .5 + (x1 - x0 - 1) * i / (n - 1)
        yz([(y1, z - .2), (y0 + .5, z - .2), (y1, z - 1.3)], x - .1, .2, WOD, 0)


def prizestall():
    """Throw at the tins on the counter. Bears above, balls below."""
    stall(18, 12, 11.35, 14.55, 13, -5.15, 1.3)
    shelf(-7.9, 7.9, 7.3, 3.1, 5.3), shelf(-7.9, 7.9, 4.75, 2.5, 5.3)
    for i, (m, md) in enumerate((("yfu:ypelt", "ymz:ypelt"), ("ypuL:ypelt", "ymz:ypelt"), ("yfu:ypelt", "ymz:ypelt"), ("yblL:ypelt", "ymz:ypelt"), ("yfu:ypelt", "ymz:ypelt"))):
        teddy((-6.2 + 3.1 * i, 4.25, 7.3), 1.2, rnd.uniform(-10, 10), m, md)
    for i, (a, b) in enumerate(((RD, CM), (BU, CM), (YE, RD), (RD, CM), (BU, YE), (RD, CM))):
        striped_ball((-6.6 + 2.64 * i, 3.9, 5.65), .9, a, b, 8, rnd.uniform(-40, 40))
    # a basket of balls to throw, at the end of the counter
    with at((7.95, -4.95, 4.0)):
        lathe([(.4, 0), (.56, .55), (.46, .55), (.36, .3), (0, .3)], WOL, n=9, angle=40)
        for x, y, z in ((-.18, -.12, .56), (.2, .02, .58), (-.02, .22, .6), (.02, -.02, .84)):
            ico((x, y, z), .22, CML, 1)
    ballknob((0, .5, 14.6), .24, GI, 8)
    for s in SIDES:
        ballknob((s * 2.1, .5, 14.6), .18, GI, 7)
    face_star = star_line(1.5, None, 5, 0, 8.6)
    with at((0, 5.7, 0), (0, 0, 180)):
        flatly(star_line(1.9, None, 5, 0, 8.3), -.12, RDD), flatly(face_star, -.16, YE)


def grandstall():
    """Where the best prize of the park hangs: an empty golden frame, to be filled by whoever wins."""
    stall(26, 14, 13.35, 16.5, 17, -6.3, 1.45)
    shelf(-11.9, -4.9, 5.4, 3.3, 6.3), shelf(4.9, 11.9, 5.4, 3.3, 6.3), shelf(-11.9, -4.9, 9.2, 4.0, 6.3), shelf(4.9, 11.9, 9.2, 4.0, 6.3)
    bears = [("yfu:ypelt", "ymz:ypelt"), ("yblL:ypelt", "ymz:ypelt"), ("ypuL:ypelt", "ymz:ypelt"), ("yfu:ypelt", "ymz:ypelt")]
    for i, x in enumerate((-10.2, -6.7, 6.7, 10.2)):
        teddy((x, 4.9, 5.4), 1.55, rnd.uniform(-9, 9) - x, *bears[i])
    for i, x in enumerate((-10.9, -8.4, -5.9, 5.9, 8.4, 10.9)):
        striped_ball((x, 5.2, 10.05), .85, *((RD, CM), (BU, CM), (YE, RD))[i % 3], 8, rnd.uniform(-40, 40))
    # the frame
    z0, h = 4.9, 6.4
    R = rounded(8.2, h, .8, 2, 0, z0)
    ringplate(R, inset(R, 1.0), 6.25, .62, GI, .2)
    ringplate(inset(R, .9), inset(R, 1.25), 6.1, .36, GID, .06)
    strips(between(-3.2, 3.2, 6), lambda x: z0 + .9, lambda x: z0 + h - .9, 6.1, (WO, WOB, WOC), .03, 0)
    for s in SIDES:
        scroll((s * 1.2, 5.6, z0 + h + .1), .7, GI, .2, -s, 1.3, 90, 5, 1, 0, 10)
        scroll((s * 1.1, 5.6, z0 - .05), .5, GI, .17, -s, 1.2, -90, 5, 1, 0, 9)
        scroll((s * 4.25, 5.65, z0 + h / 2 + .55), .5, GI, .17, s, 1.2, 0, 5, 1, 0, 9)
        scroll((s * 4.25, 5.65, z0 + h / 2 - .55), .5, GI, .17, -s, 1.2, 180, 5, 1, 0, 9)
        for z in (z0 + .3, z0 + h - .3):
            with at((s * 3.8, 5.7, z), (90, 0, 0)):
                lathe([(.62, -.1), (.55, .2), (.28, .3), (.2, .46), (0, .5)], GI, n=8, angle=50)
    with at((0, 5.55, z0 + h + .25)):
        star((0, 0, 0), .75, .22, GIL)
    # the big star, where everybody sees it
    sweep([(0, .5, 16.2), (0, .5, 17)], .3, GI, 6, caps=False)
    star((0, .2, 17.02), 1.5, .5, GIL)
    for s in SIDES:
        ballknob((s * 3.1, .5, 16.55), .28, GI, 8)
    with at((0, 6.7, 0), (0, 0, 180)):
        flatly(star_line(2.3, None, 5, 0, 9.4), -.12, RDD), flatly(star_line(1.85, None, 5, 0, 9.4), -.16, YE)


def prizebell():
    """Hit the pad, and the light climbs to the bell."""
    rbox((0, 0, 0), (5.6, 4.7, .7), RDB, .5, .1, seg=2, bseg=1)
    rbox((0, 0, .7), (4.7, 3.9, .5), RD, .4, .1, seg=2, bseg=1)
    top = lambda w, h0, h1, n=10: [(-w, h0), (-w, 1.2), (w, 1.2), (w, h0)] + [(w * cos(pi * i / n), h0 + (h1 - h0) * sin(pi * i / n)) for i in range(1, n)]
    P = top(2.25, 15.9, 17.75)
    xz(P, .95, 1.75, RD, .1)
    xz([(-1.55, 15.9), (-1.55, 2.3), (1.55, 2.3), (1.55, 15.9)] + [(1.55 * cos(pi * i / 8), 15.9 + 1.3 * sin(pi * i / 8)) for i in range(1, 8)], -.7, .2, CM, .05)
    for s in SIDES:
        box((s * 2.3, .1, 8.6), (.3, 1.5, 14.4), RDD, .07, seg=1)
        box((s * 1.85, -.2, 1.9), (.95, 1.9, 1.5), RDB, .12, seg=1)
        bulbs([(s * 1.9, -.79, 3.5 + 1.75 * i) for i in range(8)], .31)
        for i in range(12):                                                                    # the scale
            z, long = 3.2 + 1.08 * i, .5 if i % 3 == 0 else .3
            x0, x1 = s * 1.5, s * (1.5 - long)
            plane([(x0, -.915, z), (x1, -.915, z), (x1, -.915, z + .15), (x0, -.915, z + .15)], (BUD, BUD, BUD, YED, YED, YED, YED, YED, RD, RD, RD, RD)[i], (0, -1, 0))
    for z0, z1, m in ((2.6, 7.0, BU), (7.15, 12.1, YE), (12.25, 15.6, RD)):
        plane([(-.55, -.915, z0), (.55, -.915, z0), (.55, -.915, z1), (-.55, -.915, z1)], m, (0, -1, 0))
    flatly(star_line(.62, None, 5, 0, 16.35), -.93, YED)
    bulbs([(2.0 * cos(pi * i / 6), -.79, 15.9 + 1.55 * sin(pi * i / 6)) for i in range(2, 5)], .31)
    for z in (5, 11):                                                                         # braces behind
        box((0, 1.05, z), (4.6, .3, .6), WO, .06, seg=1)
    for s in SIDES:
        sweep([(s * 1.7, 2.0, .9), (s * 1.7, .95, 9.5)], .2, WO, 4, caps=False, angle=30)
    # the bell
    lathe([(.55, 17.55), (.5, 17.8), (.2, 17.9), (.2, 18.0)], IO, n=10, angle=40)
    lathe([(.9, 18.02), (1.14, 17.98), (1.12, 18.14), (.86, 18.5), (.74, 19.0), (.6, 19.36), (.3, 19.56), (.16, 19.6), (.2, 19.78), (0, 19.94)], QB, n=14, angle=50)
    R_ = [(2.4 * cos(pi * i / 10), 15.9 + 2.05 * sin(pi * i / 10)) for i in range(11)]                       # a moulding over the arch
    I_ = [(1.98 * cos(pi * i / 10), 15.9 + 1.68 * sin(pi * i / 10)) for i in range(11)]
    for (a, b), (c, d) in zip(zip(R_, R_[1:]), zip(I_, I_[1:])):
        out_ = Vector((a[0] + b[0], 0, a[1] + b[1] - 31.8))
        skin([((Vector((a[0], -1.02, a[1])), Vector((b[0], -1.02, b[1])), Vector((b[0], 1.1, b[1])), Vector((a[0], 1.1, a[1]))), out_),
              ((Vector((a[0], -1.02, a[1])), Vector((b[0], -1.02, b[1])), Vector((d[0], -1.02, d[1])), Vector((c[0], -1.02, c[1]))), Vector((0, -1, 0))),
              ((Vector((c[0], -1.02, c[1])), Vector((d[0], -1.02, d[1])), Vector((d[0], -.8, d[1])), Vector((c[0], -.8, c[1]))), -out_)], RDD, 20)
    for s in SIDES:
        box((s * 2.3, 0, 15.75), (.75, 2.2, .5), CM, .08, seg=1)
    # the pad and its lever
    lathe([(1.12, 1.15), (1.12, 1.34), (.98, 1.42)], GI, (0, -1.35, 0), n=14, angle=40)
    lathe([(.92, 1.38), (.96, 1.7), (.94, 2.0), (.78, 2.2), (0, 2.24)], [RDD, RD, RD, RDL], (0, -1.35, 0), n=14, angle=50)
    with at((2.78, -.5, .66), (3, -8, 0)):                                                     # a mallet leans there
        sweep([(0, 0, .4), (0, 0, 6.2)], .17, WOL, 6, angle=70)
        with at((0, 0, .62), (90, 0, 0)):
            cyl((0, 0, 0), .62, 1.9, RD, b=.1, n=10)
            for g in SIDES:
                cyl((0, 0, g * .6), .66, .2, QB, b=0, n=10)


def tins():
    """Three, two, one. They have been knocked down a lot."""
    C = [RD, CM, BU, YE, RD, BU]
    spots = [(-1.33, 0), (0, 0), (1.33, 0), (-.67, 1.29), (.67, 1.29), (0, 2.58)]
    for i, ((x, z), m) in enumerate(zip(spots, C)):
        with at((x, rnd.uniform(-.05, .05), z), (0, 0, rnd.uniform(0, 360))):
            P = [(.63, 0), (.63, .1), (.58, .14), (.6, .22), (.6, .38), (.61, .39), (.61, .9), (.6, .91), (.6, 1.07), (.58, 1.15), (.63, 1.19), (.63, 1.29)]
            lid = [(.56, 1.29), (.55, 1.2), (.4, 1.2), (.38, 1.23), (0, 1.23)] if i > 2 else [(.56, 1.29), (.55, 1.2), (0, 1.2)]
            lathe(P + lid, [TIL, TID, TID, TI, m, m, m, TI, TID, TID, TIL, TIL, TID, TI, TI, TI][:len(P + lid) - 1], n=12, angle=35)


MODELS = {"PrizeStall": prizestall, "GrandStall": grandstall, "PrizeBell": prizebell, "TinPyramid": tins}
