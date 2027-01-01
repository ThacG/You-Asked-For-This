"""The gate with its leaves and lamp, and the bridge to the plane."""
from airkit import *  # noqa: F403


def shade_lamp(x, y, z):
    """The green lamp of a clerk on a brass arm, its foot at z."""
    lathe([(.5, z), (.5, z + .1), (.34, z + .2), (.1, z + .26)], BRS, (x, y, 0), n=10, angle=40)
    sweep(curve([(x + .0, y, z + .2), (x + .1, y, z + 1.4), (x - .25, y, z + 2.2), (x - .95, y, z + 2.15)], 4), .09, BRSL, 5)
    with at((x - 1.0, y, z + 2.08)):
        lathe([(.62, -.42), (.58, -.22), (.4, .02), (.16, .14), (.14, .26), (0, .3)], ["ashade:shiny", "ashade:shiny", "ashade:shiny", BRSL, BRSL], n=12, angle=60)
        lathe([(.58, -.38), (.38, -.04)], "aface:paper", n=12, angle=60, inside=True)
        ball((0, 0, -.26), (.26, .26, .2), "g_warm", n=8)


def gatedoor():
    """The way through is 6 wide and 8.4 high, in the middle. Above it the dark field of 8 x 1.9 is free for the picture (its front at y -0.5)."""
    r = 1.5
    arc = lambda s: [(s * (7 - r + r * cos(rad(a))), 12 - r + r * sin(rad(a))) for a in (0, 22, 45, 68, 90)]
    out = [(4.9, 0), (7, 0)] + arc(1) + arc(-1)[::-1] + [(-7, 0), (-4.9, 0), (-4.9, 9.05), (4.9, 9.05)]
    xz(out, 1.45, 1.85, CONC, .16)
    for f in (0, 180):
        with at((0, .52, 0), (0, 0, f)):
            for s in SIDES:                                   # old blue paint below
                xz([(s * x, z) for x, z in ((4.95, .02), (5.3, .02), (5.5, .45), (5.95, .3), (6.3, .7), (6.86, .5), (6.86, 3.7), (4.95, 3.7))], -.91, .05, BLU, 0)
                for x, z, k in ((5.5, 1.5, .28), (6.4, 2.6, .2), (6.0, 1.15, .14), (5.3, 2.9, .13), (6.5, 1.6, .1)):
                    chip(s * x, z, k, -.985)
    for s in SIDES:
        with side(s * 6.97, .52):
            plank((0, 0, 1.9), (1.7, .08, 3.6), BLU, 0)
    # steel frame with panes beside the door
    S_ = STLD
    for s in SIDES:
        for a, b in ((4.55, 4.92), (3.0, 3.36)):
            span(*sorted((s * a, s * b)), -.15, 1.15, 0, 9.06, S_, .05)
        span(*sorted((s * 3.3, s * 4.6)), .0, 1.0, 0, .7, S_, 0)
        span(*sorted((s * 3.3, s * 4.6)), .2, .8, 6.3, 6.55, S_, 0)
        for y in (.44, .56):
            p = [(s * 3.3, y, .7), (s * 4.6, y, .7), (s * 4.6, y, 8.7), (s * 3.3, y, 8.7)]
            face(p if (s > 0) == (y < .5) else p[::-1], "glass")
    span(-4.9, 4.9, -.15, 1.15, 8.42, 9.1, S_, .05)
    span(-3, 3, .0, 1.0, 0, .1, BRSD, 0)
    # the field for the picture, framed like the flap board
    ringplate(rounded(8.9, 2.5, .3, 2, 0, 9.3), rounded(8.1, 1.75, .12, 2, 0, 9.68), -.35, .3, STL, .06)
    xz([(-4.1, 9.6), (4.1, 9.6), (4.1, 11.5), (-4.1, 11.5)], -.36, .1, INKM, 0)
    studs([(s * 4.28, z) for s in SIDES for z in (9.5, 10.55, 11.6)], -.65, .1)
    with at((0, 1.44, 0), (0, 0, 180)):
        plank((0, 0, 10.6), (8.4, .12, 1.7), S_, 0)
        studs([(s * 3.9, z) for s in SIDES for z in (10.0, 11.2)], -.06, .12)
    # the desk of the clerk
    x0, x1 = 3.5, 6.95
    kit.rbox(((x0 + x1) / 2, -.95, 0), (x1 - x0 - .1, .98, .35), BRSD, .3, .04, seg=2, bseg=1)
    kit.rbox(((x0 + x1) / 2, -.95, .35), (x1 - x0, 1.06, 2.75), WALN, .34, 0, seg=3, bseg=1)
    kit.rbox(((x0 + x1) / 2, -.95, 3.1), (x1 - x0 + .1, 1.14, .3), WALNL, .38, .07, seg=3, bseg=1)
    for x in (4.3, 5.22, 6.15):
        plank((x, -1.49, 1.72), (.07, .05, 2.6), BRSD, 0)
    shade_lamp(6.3, -.95, 3.4)
    for i in range(3):
        plank((4.2 + i * .06, -1.0, 3.43 + i * .05), (.9, .6, .05), "apaper:paper", 0, (0, 0, i * 7))
    # the rail on the other side
    sweep(soft([(-6.7, -1.15, .1), (-6.7, -1.15, 3.0), (-4.0, -1.15, 3.0), (-4.0, -1.15, .1)], .5, 2), .15, STLL, 6)
    sweep([(-6.7, -1.15, 1.6), (-4.0, -1.15, 1.6)], .11, STLL, 5)
    for x in (-6.7, -4.0):
        lathe([(.4, 0), (.4, .1), (.2, .18)], STLD, (x, -1.15, 0), n=8, angle=35)


def gateleaf():
    """One wing, its hinge at the origin. It reaches 2.96 to the right, the other one is the same piece turned around."""
    m = STLD
    for x in (.22, 2.74):
        span(x - .2, x + .2, -.17, .17, .12, 8.36, m, .05)
    for a, b in ((.12, 1.3), (7.9, 8.36), (3.3, 3.62)):
        span(.4, 2.56, -.14, .14, a, b, m, 0)
    for y in (-.05, .05):
        for z0, z1 in ((1.3, 3.3), (3.62, 7.9)):
            p = [(.42, y, z0), (2.54, y, z0), (2.54, y, z1), (.42, y, z1)]
            face(p if y < 0 else p[::-1], "glass")
    for f in SIDES:
        plank((1.48, f * .16, .7), (2.0, .05, .8), STL, 0)
        sweep([(2.66, f * .15, 3.0), (2.66, f * .5, 3.0), (2.66, f * .5, 5.4), (2.66, f * .15, 5.4)], .09, STLL, 5)
    for z in (1.0, 4.4, 7.6):
        cylb((.02, 0, z - .3), (.02, 0, z + .3), .13, STLD, 6, 0)


def gatelamp():
    """A long lamp over the door, its middle at the origin. Lit in mint when the gate is open."""
    box((0, .1, 0), (5.5, .26, .56), STLD, .06, seg=1)
    box((0, -.08, 0), (5.0, .24, .32), "g_mint", .08, seg=1)
    for x in (-2.55, -.85, .85, 2.55):
        plank((x, -.09, 0), (.12, .34, .48), IRN, 0)


def boardingbridge():
    z0, z1 = 4.7, 11.5
    # the tunnel: floor and roof beams, panes between them behind a truss
    span(-4.5, 4.5, -8.6, 10.2, z0, z0 + 1.15, CRM, .14)
    span(-4.5, 4.5, -8.6, 10.2, z1 - 1.0, z1, CRM, .2)
    span(-4.1, 4.1, -8.4, 10.0, z0 + 1, z1 - .9, "apane:pane", 0)
    for y in (-8, -1.9, 4.1, 9.8):
        plank((0, y, z1 + .04), (8.6, .3, .16), CRMD, 0)
    n = 5
    for s in SIDES:
        with side(s * 4.28):
            a, b, k = (-8.4, 10.0, 1) if s > 0 else (-10.0, 8.4, -1)
            lo, hi = z0 + 1.1, z1 - .95
            step = (b - a) / n
            for i in range(n + 1):
                plank((a + i * step, 0, (lo + hi) / 2), (.34, .3, hi - lo), CRM, 0)
            for i in range(n):
                p, q = a + i * step, a + (i + 1) * step
                up = (i % 2 == 0) == (k > 0)
                bar((p, .02, lo if up else hi), (q, .02, hi if up else lo), .2, CRMD)
                face([(p + .5, .1, lo + .2), (p + 1.1, .1, lo + .2), (p + 2.2, .1, hi - .2), (p + 1.6, .1, hi - .2)], "apaneL:pane")
            studs([(a + (i + .25) * step, z) for i in range(0, n) for z in (z0 + .55, z1 - .45)], -.22, .13, STLD)
            plank(((a + b) / 2, -.24, z0 + .1), (b - a, .1, .2), STLD, 0)
    # bellows at the front: folds of rubber, big and small in turn
    for i in range(7):
        big = i % 2 == 0
        y = -8.5 - i * .66
        g = (.0 if big else .62) - .03 * i
        ringplate(rounded(11.2 - 2 * g, 8.4 - 2 * g, .9, 1, 0, 3.95 + g), rounded(8.2, 5.8, .5, 1, 0, 5.2), y, .66 if big else .7, RUB if big else RUBD, .12)
    ringplate(rounded(11.5, 8.7, .9, 1, 0, 3.8), rounded(9.0, 6.4, .5, 1, 0, 4.9), -12.55, .45, IRN, .12)
    face([(-4.2, -9.2, 5.1), (4.2, -9.2, 5.1), (4.2, -9.2, 11.1), (-4.2, -9.2, 11.1)], "apaneD:chip")
    ringplate(rounded(10.0, 7.6, .5, 1, 0, 4.3), rounded(8.4, 6.0, .3, 1, 0, 5.1), -7.2, 1.5, CRM, .14)
    plank((0, -11, 5.22), (8.0, 3.4, .12), STLD, 0)
    # the round house at the back
    for y, w in ((10.2, 10.4), (12.6, 11.0)):
        ringplate(rounded(w, 8.0 + (w - 10.4) * .6, .6, 2, 0, 4.05 - (w - 10.4) * .3), rounded(7.4, 5.6, .3, 2, 0, 5.2), y + .4, .9, STLD if w < 11 else CRM, .14)
    kit.rbox((0, 11.2, 4.4), (9.6, 2.6, 7.2), CRM, .5, .1, seg=1, bseg=1)
    face([(3.8, 12.75, 5.1), (-3.8, 12.75, 5.1), (-3.8, 12.75, 10.9), (3.8, 12.75, 10.9)], "apaneD:chip")
    plank((1.6, 11.0, 11.72), (2.2, 1.6, .55), STLD, .08)
    for s in SIDES:
        with side(s * 4.8, 11.3):
            plank((0, 0, 8.2), (1.5, .1, 2.6), "apane:pane", 0)
    # the leg it stands on
    with at((0, 6.4, 0)):
        loft([[(-2.3, -2.3, 0), (2.3, -2.3, 0), (2.3, 2.3, 0), (-2.3, 2.3, 0)], [(-2.3, -2.3, .5), (2.3, -2.3, .5), (2.3, 2.3, .5), (-2.3, 2.3, .5)], [(-1.5, -1.5, 1.3), (1.5, -1.5, 1.3), (1.5, 1.5, 1.3), (-1.5, 1.5, 1.3)]], CONC, 20)
        kit.rbox((0, 0, 1.25), (2.2, 2.2, 3.0), STL, .4, 0, seg=2, bseg=1)
        for z in (1.5, 3.4):
            kit.rbox((0, 0, z), (2.6, 2.6, .36), STLD, .5, .06, seg=2, bseg=1)
        kit.rbox((0, 0, 4.1), (4.4, 3.4, .75), STLD, .3, .1, seg=1, bseg=1)
        for s in SIDES:
            bar((s * 1.0, 0, 3.2), (s * 3.4, 0, 4.7), .4, STLD)
        plank((1.15, -.4, 2.6), (.3, 1.0, 1.2), GRN, .04)
        sweep(curve([(1.3, .6, 2.2), (2.0, 1.4, 1.2), (2.3, 3.0, 1.5), (2.2, 4.1, 3.0), (2.2, 4.3, 4.6)], 4), .2, RUBD, 6)


MODELS = {"GateDoor": gatedoor, "GateLeaf": gateleaf, "GateLamp": gatelamp, "BoardingBridge": boardingbridge}
