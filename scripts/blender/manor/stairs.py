"""The double staircase. The treads lie on the solids of Furniture.GrandStair: two flights of six that swing outwards from the
floor to a landing at 6 (see bend, the same line as Halls.sway), then one flight of six up the middle to the gallery at 12.
Blender y is minus the game's z."""
from manorkit import *  # noqa: F403

LOW, DEEP, UP = .85, 13.85 / 6, 8.15 / 6          # y where the lower flights meet the landing, depth of their steps and of the upper ones
HALF, SWAY = 3.75, 2.5                            # half the width of a lower flight, how far it swings out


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
    ico((x, y, z + h + .3 + w * .5), w * .48, GOLDL, 2, angle=80)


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


def bend(y):
    """The middle of a lower flight, x at y: it leaves the landing at 10.75 and swings out and back towards the floor."""
    return 10.75 + SWAY * sin(pi * max(0., min(1., (LOW - y) / 13.85)))


def slope(y):
    """The line over the noses of a lower flight."""
    return max(.55, min(6., 6. - (LOW - y) / DEEP + .5))


def prism(pts, z0, z1, m, angle=30):
    """An upright block over an outline seen from above."""
    bm = bmesh.new()
    n = len(pts)
    if sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n)) < 0:
        pts = pts[::-1]
    lo, hi = [bm.verts.new((x, y, z0)) for x, y in pts], [bm.verts.new((x, y, z1)) for x, y in pts]
    bm.faces.new(hi)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    emit(bm, m, angle, flat=True)


def ribbon(line, low, high, m):
    """A wall that follows a curve and shows to the side the line's right hand points to. low and high give its height at y."""
    for (x0, y0), (x1, y1) in zip(line, line[1:]):
        face([(x0, y0, low(y0)), (x1, y1, low(y1)), (x1, y1, high(y1)), (x0, y0, high(y0))], m)


def panel(cx, y, z0, w, h, m=WOOD):
    """A raised field in a gold frame on a wall that shows to the front."""
    B((cx, y - .06, z0 + h / 2), (w, .12, h), m, 0)
    for s in (-1, 1):
        B((cx + s * (w / 2 - .09), y - .16, z0 + h / 2), (.18, .12, h), GOLD, 0)
        B((cx, y - .16, z0 + h / 2 + s * (h / 2 - .09)), (w - .36, .12, .18), GOLD, 0)


def curved(s):
    """One of the two lower flights, s = -1 on the left."""
    def block(y0, y1, a, b_, z0, z1, m):
        ys = (y0, (y0 + y1) / 2, y1)
        prism([(s * (bend(y) + a), y) for y in ys] + [(s * (bend(y) + b_), y) for y in ys[::-1]], z0, z1, m)
    for i in range(1, 7):
        y1, y0, top = LOW - (i - 1) * DEEP, LOW - i * DEEP, 7 - i
        block(y0, y1, -HALF + .2, HALF - .2, 0, top - .22, WOODD)
        block(y0 - .2, y1, -HALF + .2, HALF - .2, top - .22, top, WOODL)
        block(y0 - .28, y1, -2.35, 2.35, top, top + .07, PLUM)
        xs = [s * (bend(y0) - 2.35), s * (bend(y0) + 2.35)]
        x0, x1 = min(xs), max(xs)
        face([(x0, y0 - .28, top - .88), (x1, y0 - .28, top - .88), (x1, y0 - .28, top + .02), (x0, y0 - .28, top + .02)], PLUMD)
        for e in (-2.1, 2.1):
            block(y0 - .32, y1, e - .15, e + .15, top + .07, top + .11, GOLD)
            x = s * (bend(y0) + e)
            face([(x - .15, y0 - .31, top - .88), (x + .15, y0 - .31, top - .88), (x + .15, y0 - .31, top + .09), (x - .15, y0 - .31, top + .09)], GOLD)
        rod((x0 - .3, y0 - .36, top - .86), (x1 + .3, y0 - .36, top - .86), .1, GOLDL, 4)
    ys = [LOW - 13.6 * k / 12 for k in range(13)]
    for e in (-1, 1):                                  # the inner and the outer side
        def edge(y, more=0.):
            return s * (bend(y) + e * (HALF + more))
        out = e * s > 0                                # which way this side looks: +x or -x
        for more, high, m in ((.15, slope, WOOD),):
            line = [(edge(y, more), y) for y in ys]
            ribbon(line[::-1] if out else line, lambda y: 0, high, m)
        for a, b_ in zip(ys, ys[1:]):                  # the top of the string and its inside
            quad_ = [(edge(a, -.3), a, slope(a)), (edge(b_, -.3), b_, slope(b_)), (edge(b_, .15), b_, slope(b_)), (edge(a, .15), a, slope(a))]
            face(quad_ if out else quad_[::-1], WOODL)
            low = [(edge(a, -.3), a, max(0, slope(a) - 1.2)), (edge(b_, -.3), b_, max(0, slope(b_) - 1.2)), (edge(b_, -.3), b_, slope(b_)), (edge(a, -.3), a, slope(a))]
            face(low if out else low[::-1], WOODD)
        sweep([(edge(y, .2), y, slope(y) - .22) for y in ys], .13, GOLD, 4)
        rail([(edge(y, .16), y, .35) for y in ys], .26, WOODD)
        for k in range(1, 5):                          # raised fields on the string, smaller towards the floor
            a, b_ = LOW - 13.6 * (k - .86) / 4.6, LOW - 13.6 * (k - .14) / 4.6
            pts = [(a, .95), (b_, .95), (b_, slope(b_) - .75), (a, slope(a) - .75)]
            if pts[2][1] - .95 < .5:
                continue
            inner = [(edge(y, .19), y, z) for y, z in pts]
            face(inner[::-1] if out else inner, WOODL)
            sweep(inner + [inner[0]], .1, GOLDD, 4)
        for k in range(8):                             # balusters and the handrail
            y = LOW - 1.0 - 1.55 * k
            baluster(edge(y, -.08), y, slope(y) - .05, 2.2, WOODL, 1.25)
        top = [(edge(y, -.08), y, slope(y) + 2.35) for y in ys]
        rail(top, .34, WOOD)
        sweep([(x, y, z + .4) for x, y, z in top], .15, GOLD, 4)
        y = ys[-1] - .3
        newel(edge(y, .05), y, 0, 3.5, 1.45)
        ball_((edge(y, .05), y - .82, 2.0), .3, GOLDL)


def arch():
    """The great arch between the two flights, under the landing: a dark way in with a gold bow, curtains and a carved crest."""
    y, w, z = LOW, 5.4, 2.5
    bow = [(w * cos(pi * i / 14), z + 2.75 * sin(pi * i / 14)) for i in range(15)]
    xz([(-w, .05), (w, .05)] + bow, y, .05, "mnfire:coat", 0)
    for s in (-1, 1):
        xz([(s * w * .97, .3), (s * w * .97, z + .4), (s * w * .8, z + 1.6), (s * w * .4, z + 2.4), (s * w * .55, z + .9), (s * w * .74, 1.9), (s * w * .7, .3)][::s], y - .05, .2, PLUM, .05)
        B((s * w * .83, y - .34, 2.0), (1.4, .16, .3), GOLDL, 0)
        B((s * 6.2, y - .3, 2.9), (1.1, .9, 5.6), WOOD, .1)
        B((s * 6.2, y - .36, .4), (1.4, 1.1, .8), WOODD, .1)
        B((s * 6.2, y - .36, 4.7), (1.35, 1.05, .3), GOLD, .06)
        panel(s * 6.2, y - .72, 1.2, .7, 3.0, WOODL)
    sweep([(w, y - .3, .3)] + [(x, y - .3, zz) for x, zz in bow] + [(-w, y - .3, .3)], .34, WOODL, section=SQ, angle=30)
    sweep([(x * .95, y - .62, z + (zz - z) * .95) for x, zz in bow], .13, GOLD, 4)
    # the crest: a shield between two leaves
    xz([(-.8, 5.9), (-.9, 5.1), (0, 4.3), (.9, 5.1), (.8, 5.9), (0, 6.15)], y - .5, .35, GOLD, .08)
    ball_((0, y - .9, 5.3), .36, PLUML)
    for s in (-1, 1):
        sweep([(s * .8, y - .7, 5.35), (s * 1.6, y - .7, 5.7), (s * 2.4, y - .7, 5.4), (s * 2.7, y - .7, 5.0)], [.24, .2, .15, .06], GOLDL, 5)


def grandstair():
    # the landing across the whole width, and the wings behind it where the clock and the bell pull stand
    step(-17, 17, LOW, 4.85, 6)
    span(-7, 7, 4.85, 13, 0, 5.9, WOODD, 0)
    for s in (-1, 1):
        step(*sorted((s * 7, s * 17)), 4.85, 13, 6)
        span(*sorted((s * 8.6, s * 15.4)), 5.6, 12.4, 6, 6.06, PLUM, 0)
        for x in (8.75, 15.25):
            span(*sorted((s * (x - .14), s * (x + .14))), 5.6, 12.4, 6.06, 6.1, GOLD, 0)
    span(-14.4, 14.4, 1.6, 4.5, 6, 6.07, PLUM, 0)
    for y in (1.8, 4.3):
        span(-14.4, 14.4, y - .13, y + .13, 6.07, 6.11, GOLD, 0)
    span(-17, 17, LOW - .28, LOW, 5.1, 5.6, WOODD, .08)
    span(-17, 17, LOW - .36, LOW, 5.6, 5.8, GOLDD, .06)
    # the upper flight up the middle
    for i in range(1, 7):
        y0, y1, top = 4.85 + (i - 1) * UP, 4.85 + i * UP, 6 + i
        step(-7, 7, y0, y1, top, 5.)
        runner(-3.6, 3.6, y0, y1, top)
    arch()
    for s in (-1, 1):
        curved(s)
        # the bridge: posts and turned balusters along the front of the landing
        newel(s * 6.75, 1.2, 6, 3.1)
        newel(s * 16.4, 1.35, 6, 3.0)
        rail([(s * 14.5, 1.2, 8.75), (s * 16.4, 1.35, 8.75)], .34, WOOD)
        baluster(s * 15.3, 1.3, 6, 2.6, WOODL, 1.2)
        # the outer side of the landing and of the wing
        railing((s * 16.55, 1.9, 6), (s * 16.55, 12.4, 6), 7)
        newel(s * 16.4, 12.6, 6, 3.0, .95)
        # the banister of the upper flight, on both sides
        newel(s * 7.2, 4.7, 6, 3.3, 1.1)
        railing((s * 7.2, 5.3, 6.9), (s * 7.2, 12.3, 12), 5, shoe=False)
        newel(s * 7.2, 12.5, 12, 1.9, 1.0)
        face([(s * 7.02, y, z) for y, z in ((4.85, 6), (13, 6), (13, 12), (12.2, 12))][::s], WOOD)
        # the outer side of the wing, panelled
        x = s * 17
        for y0, y1 in ((1.4, 4.6), (5.4, 8.8), (9.6, 12.6)):
            for yy in (y0, y1):
                B((x + s * .04, yy, 2.9), (.14, .22, 4.2), GOLDD, 0)
            for zz in (.8, 5.0):
                B((x + s * .04, (y0 + y1) / 2, zz), (.14, y1 - y0, .22), GOLDD, 0)
        # what shows of the front beside the foot of a flight
        for x in (15.8,):
            panel(s * x, LOW, 1.0, 1.7, 3.8)
    railing((-6.1, 1.2, 6), (6.1, 1.2, 6), 9)
    # the back, against the gallery
    for x in (-13.5, -4.5, 4.5, 13.5):
        B((x, 13.05, 3.0), (6.6, .12, 4.4), WOOD, 0)


STAIRS = {"GrandStair": grandstair}
