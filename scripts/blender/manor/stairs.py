"""The double staircase. The treads lie exactly on the solids of Furniture.GrandStair: one flight of six up the middle to the
landing at 6, then a flight of six on each side on up to the gallery at 12. Blender y is minus the game's z."""
from manorkit import *  # noqa: F403

LOW, DEEP, UP = .85, 13.85 / 6, 8.15 / 6          # y where the middle flight meets the landing, depth of its steps and of the upper ones


def runner(x0, x1, y0, y1, top, riser=1.0):
    """Purple carpet over one tread and its riser at y0, with gold edges and a brass rod."""
    w = x1 - x0
    span(x0, x1, y0 - .26, y1, top, top + .07, PLUM, 0)
    face([(x0, y0 - .26, top - riser + .14), (x1, y0 - .26, top - riser + .14), (x1, y0 - .26, top), (x0, y0 - .26, top)], PLUMD)
    for x in (x0 + .28, x1 - .28):
        span(x - .14, x + .14, y0 - .3, y1, top + .07, top + .11, GOLD, 0)
        face([(x - .14, y0 - .29, top - riser + .14), (x + .14, y0 - .29, top - riser + .14), (x + .14, y0 - .29, top + .07), (x - .14, y0 - .29, top + .07)], GOLD)
    rod((x0 - .3, y0 - .34, top - riser + .14), (x1 + .3, y0 - .34, top - riser + .14), .09, GOLDL, 4)


def step(x0, x1, y0, y1, top, bottom=0.):
    span(x0, x1, y0, y1, bottom, top - .22, WOODD, 0)
    span(x0, x1, y0 - .18, y1, top - .22, top, WOODL, .07)


def newel(x, y, z, h=3.4, w=1.1):
    """A square post with a panel on each face and a gold ball."""
    B((x, y, z + h / 2), (w, w, h), WOOD, .1)
    for zz, k, hh in ((.3, 1.3, .6), (h, 1.35, .34)):
        B((x, y, z + zz), (w * k, w * k, hh), WOODD, .1)
    for t in range(4):
        with at((x, y, z), (0, 0, 90 * t)):
            face([(-w * .28, -w / 2 - .02, .9), (w * .28, -w / 2 - .02, .9), (w * .28, -w / 2 - .02, h - .5), (-w * .28, -w / 2 - .02, h - .5)], GOLDD)
    cyl((x, y, z + h + .3), w * .24, .3, GOLD, b=0, n=6)
    ico((x, y, z + h + .3 + w * .5), w * .48, GOLDL, 1, angle=80)


def railing(a, b, n, h=2.2, shoe=True):
    """Turned balusters between two points of the floor or of a slope, with a moulded handrail."""
    a, b = Vector(a), Vector(b)
    for i in range(n):
        p = a.lerp(b, (i + .5) / n)
        baluster(p.x, p.y, p.z, h, WOODL, 1.15)
    up = Vector((0, 0, h + .18))
    rail([a + up, b + up], .26, WOOD)
    rod(a + up + Vector((0, 0, .3)), b + up + Vector((0, 0, .3)), .13, GOLD, 4)
    if shoe:
        rail([a + Vector((0, 0, .06)), b + Vector((0, 0, .06))], .2, WOODD)


def flare(y):
    """How far out the banister of the middle flight stands: it sweeps out towards the floor."""
    t = max(0., (LOW - y) / (LOW + 12.4))
    return 7.3 + 1.45 * t ** 2.2


def slope(y):
    """The line over the noses of the middle flight."""
    return max(.55, min(6., 6. - (LOW - y) / DEEP + .45))


def panel(cx, y, z0, w, h, m=WOOD):
    """A raised field in a gold frame on a wall that shows to the front."""
    B((cx, y - .06, z0 + h / 2), (w, .12, h), m, 0)
    for s in (-1, 1):
        B((cx + s * (w / 2 - .09), y - .16, z0 + h / 2), (.18, .12, h), GOLD, 0)
        B((cx, y - .16, z0 + h / 2 + s * (h / 2 - .09)), (w - .36, .12, .18), GOLD, 0)


def archway(cx, y):
    """The arch under each wing: a dark niche with carved jambs, a gold bow and purple curtains."""
    w, z = 4.2, 2.7
    bow = [(cx + w / 2 * cos(pi * i / 8), z + w / 2 * sin(pi * i / 8)) for i in range(9)]
    xz([(cx - w / 2, .35), (cx + w / 2, .35)] + bow, y, .06, "mnfire:coat", 0)
    sweep([(cx + w / 2, y - .2, .35)] + [(x, y - .2, zz) for x, zz in bow] + [(cx - w / 2, y - .2, .35)], .3, WOODL, section=SQ, angle=30)
    sweep([(x * 1 + (x - cx) * .14, y - .34, zz + (zz - z) * .14) for x, zz in bow], .13, GOLD, 4)
    for s in (-1, 1):
        xz([(cx + s * w / 2 * .92, .5), (cx + s * w / 2 * .92, z + 1.0), (cx + s * .25, z + 1.75), (cx + s * w / 2 * .5, z + .6), (cx + s * w / 2 * .66, 1.6)][::s], y - .07, .16, PLUM, .04)
        B((cx + s * w / 2 * .72, y - .3, 1.6), (.6, .14, .22), GOLDL, 0)
    ball_((cx, y - .3, z + w / 2 + .1), .36)


def grandstair():
    # the middle flight and its landing
    for i in range(1, 7):
        y1, y0, top = LOW - (i - 1) * DEEP, LOW - i * DEEP, 7 - i
        step(-7, 7, y0, y1, top)
        runner(-4.2, 4.2, y0, y1, top)
    step(-7, 7, LOW, 13, 6)
    runner(-4.2, 4.2, LOW, 4.4, 6)
    for s in (-1, 1):
        # the wing: its side landing, its flight and its front with the arch
        step(*sorted((s * 7, s * 17)), LOW, 4.85, 6)
        span(*sorted((s * 4.2, s * 14.6)), 1.75, 4.4, 6, 6.07, PLUM, 0)
        for y in (2.0, 4.15):
            span(*sorted((s * 4.2, s * 14.6)), y - .13, y + .13, 6.07, 6.11, GOLD, 0)
        for i in range(1, 7):
            y0, y1, top = 4.85 + (i - 1) * UP, 4.85 + i * UP, 6 + i
            step(*sorted((s * 7, s * 17)), y0, y1, top)
            runner(*sorted((s * 9, s * 14.6)), y0, y1, top)
        span(*sorted((s * 7, s * 17)), LOW - .28, LOW, 0, .8, WOODD, .08)
        span(*sorted((s * 7, s * 17)), LOW - .3, LOW, 5.35, 5.75, GOLDD, .07)
        archway(s * 11.9, LOW)
        for x in (8.55, 15.25):
            panel(s * x, LOW, 1.2, 1.5, 3.7)
        # the outer side of the wing, panelled
        x = s * 17
        for y0, y1, h in ((1.4, 4.4, 4.4), (5.4, 8.6, 5.8), (9.4, 12.4, 8.6)):
            for yy in (y0, y1):
                B((x + s * .04, yy, .8 + h / 2), (.14, .22, h), GOLDD, 0)
            for zz in (.8, .8 + h):
                B((x + s * .04, (y0 + y1) / 2, zz), (.14, y1 - y0, .22), GOLDD, 0)
        # the banister of the middle flight on its curved string
        ys = [LOW - (LOW + 12.4) * k / 9 for k in range(10)]
        for a, b in zip(ys, ys[1:]):
            pa = [(s * (flare(a) - .3), a, 0), (s * (flare(a) + .3), a, 0), (s * (flare(a) + .3), a, slope(a)), (s * (flare(a) - .3), a, slope(a))]
            pb = [(p[0] - s * flare(a) + s * flare(b), b, 0 if p[2] == 0 else slope(b)) for p in pa]
            # b lies nearer the front than a: inner face, outer face, top
            for quad_ in ((pa[0], pb[0], pb[3], pa[3]), (pb[1], pa[1], pa[2], pb[2]), (pa[3], pb[3], pb[2], pa[2])):
                face(quad_[::-1] if s > 0 else quad_, WOODD)
            sweep([(s * (flare(a) + .32), a, slope(a) - .2), (s * (flare(b) + .32), b, slope(b) - .2)], .12, GOLD, 4)
        line = [(s * flare(y), y, slope(y)) for y in [LOW - (LOW + 12.4) * k / 6 for k in range(7)]]
        for k in range(8):
            y = LOW - .9 - 1.5 * k
            if y > -11.6:
                baluster(s * flare(y), y, slope(y) - .05, 2.2, WOODL, 1.2)
        rail([(x_, y, z + 2.35) for x_, y, z in line], .32, WOOD)
        sweep([(x_, y, z + 2.72) for x_, y, z in line], .14, GOLD, 4)
        ball_((s * 8.85, -12.4, 3.75), .5, GOLD)
        newel(s * 8.75, -12.45, 0, 3.3, 1.35)
        newel(s * 7.35, .9, 6, 3.0)
        # front edge of the side landing, the outer side and the inner side of the upper flight
        railing((s * 7.9, 1.2, 6), (s * 15.9, 1.2, 6), 6)
        newel(s * 16.4, 1.35, 6, 3.0)
        railing((s * 16.55, 1.9, 6), (s * 16.55, 4.85, 6), 2)
        railing((s * 16.55, 4.85, 6.55), (s * 16.55, 12.3, 12), 6, 1.9, shoe=False)
        newel(s * 16.4, 12.5, 12, 1.7, .95)
        newel(s * 7.5, 4.9, 6, 3.2, .95)
        railing((s * 7.5, 5.4, 6.9), (s * 7.5, 8.9, 9.45), 3, shoe=False)
    # the great arch under the gallery, behind the clock: posts, a gold bow and carved corners
    bow = [(6.3 * cos(pi * i / 12), 8.6 + 3.0 * sin(pi * i / 12)) for i in range(13)]
    xz([(-6.3, 6.05)] + [(6.3, 6.05)] + bow, 13.0, .06, "mnfire:coat", 0)
    for (x0, z0), (x1, z1) in zip(bow, bow[1:]):
        xz([(x1, z1), (x0, z0), (x0, 12.05), (x1, 12.05)], 13.05, .45, WOODD, 0)
    sweep([(6.3, 12.5, 6.05)] + [(x, 12.5, z) for x, z in bow] + [(-6.3, 12.5, 6.05)], .48, WOODL, section=SQ, angle=30)
    sweep([(x * .95, 12.15, z - .28) for x, z in bow], .17, GOLD, 4)
    for s in (-1, 1):
        B((s * 6.65, 12.55, 9.0), (.9, .8, 6.0), WOOD, .1)
        B((s * 6.65, 12.45, 8.6), (1.15, 1.0, .4), GOLD, .08)
        ball_((s * 4.6, 12.55, 11.3), .42, GOLD)
        xz([(s * 6.0, 6.4), (s * 6.0, 8.3), (s * 5.2, 9.9), (s * 4.2, 10.4), (s * 4.9, 8.6), (s * 4.7, 6.4)][::s], 12.9, .25, PLUM, .06)
        B((s * 5.3, 12.6, 8.0), (1.5, .2, .3), GOLDL, 0)
    span(-7.1, 7.1, 12.2, 13.1, 11.75, 12.1, GOLDD, .08)
    # the back, against the gallery
    for x in (-13.5, -4.5, 4.5, 13.5):
        B((x, 13.05, 3.0), (6.6, .12, 4.4), WOOD, 0)


STAIRS = {"GrandStair": grandstair}
