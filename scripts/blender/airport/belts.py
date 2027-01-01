"""The belts: straight, corner and ring with their rubber, the hatch with its curtain and lamp.

Every belt ends in the same cut: 8 wide, rails from z 1.5 to 3, rubber 7 wide with its top at z 2.7. The rubber pieces carry a picture of
their own that repeats every 4 studs along the belt (v) and lies once across it (u), see rubber.py."""
import math
from math import degrees
from airkit import *  # noqa: F403

TOP, HALF, WIDE = 2.7, 3.5, 4.0
TILE = 4.0                                       # studs of belt per picture
LIP = [(5.5, 1.72), (5.84, 1.98), (6.0, 2.34), (6.0, 2.64), (5.95, TOP)]       # how the rubber turns down at an end: (distance from the middle, z)
FOOT = [(.55, 1.5), (.2, 1.62), (.05, 1.86), (0, 2.16)]                         # the lower corner of a rail is round: (distance from the end, z)


def leg(x, y, turn=0., out=0.):
    """A post under a rail, with the bracket that holds the rail. out: how far outwards the rail's face is."""
    with at((x, y, 0), (0, 0, turn)):
        plank((0, 0, .1), (1.0, 1.0, .2), STLD, 0)
        plank((0, 0, .9), (.46, .46, 1.5), STLD, 0)


def bracket(y, z=1.72):
    """On the outer face of a rail, which looks to the front."""
    plank((y, -.05, z), (.56, .14, .86), STLD, 0)
    studs([(y, z + .2)], -.12, .13, STLL)


def beltstraight():
    line = [(-6 + d, z) for d, z in FOOT] + [(-6, 2.96), (6, 2.96)] + [(6 - d, z) for d, z in FOOT[::-1]]
    for s in SIDES:
        yz(line, s * 3.72 - .22, .44, YEL, 0)
        plank((s * 3.75, 0, 2.93), (.5, 12, .14), YELL, 0)
        with side(s * 3.94):
            for y in (-4.4, 0, 4.4):
                bracket(y)
            studs([(s_ * 5.5, 2.1) for s_ in SIDES], 0, .2, STLD)
            studs([(y, 2.66) for y in (-5.6, -3.3, -1.1, 1.1, 3.3, 5.6)] + [(y, 1.7) for y in (-3.3, -2.2, -1.1, 1.1, 2.2, 3.3)], 0, .08, STLD)
        for y in (-4.4, 0, 4.4):
            leg(s * 3.66, y)
    for y in (-4.4, 0, 4.4):
        plank((0, y, .95), (7.0, .28, .34), STLD, 0)
    bar((0, -4.4, .95), (0, 4.4, .95), .24, STLD)
    span(-3.5, 3.5, -5.3, 5.3, 1.72, 2.2, IRN, 0)


def beltcorner():
    """A quarter turn around the corner (6, -6). It ends at the front (x -6 to 2) and on the right (y -2 to 6)."""
    c = (6, -6, 0)
    place = lambda r, a, z=0.: (c[0] + r * cos(rad(90 + a)), c[1] + r * sin(rad(90 + a)), z)
    for r0, r1, n in ((4.06, 4.5, 9), (11.5, 11.94, 16)):  # inner and outer rail, with the same round lower corner at both ends
        mid = (r0 + r1) / 2
        cuts = [(degrees(d / mid), z) for d, z in FOOT[::-1]]
        angles = [(0, 1.9)] + [(a, z) for a, z in cuts if a > 0] + [(t * 90 / n, 1.5) for t in range(1, n)] + [(90 - a, z) for a, z in cuts[::-1] if a > 0] + [(90, 1.9)]
        angles = sorted({round(a, 2): z for a, z in angles if a in (0, 90) or cuts[-1][0] <= a <= 90 - cuts[-1][0] or any(abs(a - q) < .01 or abs(90 - a - q) < .01 for q, _ in cuts)}.items())
        loft([[place(r0, a, z), place(r1, a, z), place(r1, a, 2.96), place(r0, a, 2.96)] for a, z in angles], YEL, 35)
        ring = [90 * k / (n * 1.) for k in range(n + 1)]
        loft([[place(r0 - .05, a, 2.86), place(r1 + .05, a, 2.86), place(r1 + .05, a, 3.0), place(r0 - .05, a, 3.0)] for a in ring], YELL, 35)
    for a in (14, 45, 76):
        for r in (4.35, 11.65):
            leg(*place(r, a)[:2], a)
        bar(place(4.4, a, .95), place(11.6, a, .95), .3, STLD)
        with at(place(11.92, a), (0, 0, 180 + a)):
            bracket(0)
        with at(place(4.08, a), (0, 0, a)):
            bracket(0)
    for a in (3, 9, 21, 28, 37, 53, 60, 69, 81, 87):
        with at(place(11.9, a), (0, 0, 180 + a)):
            studs([(0, 2.66)] + ([(0, 1.7)] if 9 < a < 81 else []), 0, .09, STLD)
    for a in (2.6, 87.4):
        with at(place(11.9, a), (0, 0, 180 + a)):
            studs([(0, 2.1)], 0, .2, STLD)
    fan = [place(11.5, a)[:2] for a in range(5, 86, 16)] + [place(4.5, a)[:2] for a in range(85, 4, -20)]
    plate(fan, .5, IRN, (0, 0, 1.72), b=0)


def carouselring():
    n = 60
    lathe([(19.2, 0), (19.2, .42), (19.75, .5), (19.95, .66), (19.95, 2.3), (20.0, 2.4), (20.0, 2.8), (19.82, 3.0), (19.3, 3.0), (19.15, 2.86), (19.15, 2.4)],
          [IRN, IRN, STLD, STL, STL, STLL, STLL, STLL, STLL, IRN], n=n, angle=40)
    lathe([(13.95, 2.4), (13.95, 2.88), (13.8, 3.0), (13.15, 3.0), (13.0, 2.86), (13.0, 0)], [IRN, STLL, STLL, STLL, STLD], n=n * 2 // 3, angle=40, inside=True)
    for i in range(15):                                   # joints of the sheet metal
        with turned(i * 24 + 3, 19.93):
            plank((0, 0, 1.45), (.5, .12, 1.66), STLD, 0)
            studs([(0, .8), (0, 1.45), (0, 2.1)], -.05, .11)
            studs([(x, z) for x in (-2.8, 2.8) for z in (.9, 2.1)], .2 * 1, .1, STLD)
    for i in range(12):                                   # and of the collar inside
        with turned(i * 30, 13.0):
            plank((0, .0, 1.5), (.4, .14, 2.6), STL, 0)


def belthatch():
    w = [(-6, 0), (-4.35, 0), (-4.35, 8.35), (4.35, 8.35), (4.35, 0), (6, 0), (6, 10.9), (5.8, 11.0), (3.9, 11.0), (3.7, 10.93), (3.2, 11.0), (-5.0, 11.0), (-5.3, 10.9), (-5.75, 11.0), (-6, 10.8)]
    xz(w, .95, 1.9, CONC, .1)
    for f in (0, 180):
        with at((0, 0, 0), (0, 0, f)):
            # a steel frame around the way through, bolted on
            xz([(-4.75, 0), (-4.0, 0), (-4.0, 8.0), (4.0, 8.0), (4.0, 0), (4.75, 0), (4.75, 8.75), (-4.75, 8.75)], -.9, .32, STL, .07)
            studs([(s * 4.38, z) for s in SIDES for z in (.7, 2.8, 4.9, 7.0)] + [(x, 8.38) for x in (-4.38, -2.2, 0, 2.2, 4.38)], -1.22, .14, STLL)
            for s in SIDES:                               # the blue paint that peels off the lower wall
                up = [(4.78, .02), (5.1, .02), (5.22, .5), (5.5, .38), (5.72, .8), (5.93, .7), (5.93, 3.62), (4.78, 3.62)]
                xz([(s * x, z) for x, z in up], -.93, .05, BLU, 0)
                for x, z, k in ((5.45, 1.45, .26), (5.05, 2.3, .13), (5.7, 2.75, .15), (5.2, 1.0, .12), (5.35, 3.1, .08)):       # where it came off
                    xz([(s * (x + k * cos(a) * (1 + .3 * (i % 2))), z + k * 1.2 * sin(a) * (1 + .35 * ((i + 1) % 3 == 0))) for i, a in enumerate(between(0, 2 * pi, 6)[:-1])], -.96, .04, CONC, 0)
                with side(s * 5.97):                      # and around the edge of the wall
                    if f == 0:
                        plank((0, 0, 1.95), (1.86, .07, 3.3), BLU, 0)
            plank((0, -1.0, 9.95), (1.15, .24, 1.2), STLD, .05)
            studs([(-.42, 10.35), (.42, 10.35), (-.42, 9.55), (.42, 9.55)], -1.12, .09)
    for s in SIDES:                                       # the inside of the way through
        span(*sorted((s * 4.0, s * 4.36)), -.92, .92, 0, 8.3, STLD, 0)
    span(-4.0, 4.0, -.92, .92, 8.0, 8.36, STLD, 0)
    cylb((-3.95, 0, 7.86), (3.95, 0, 7.86), .12, IRN, 6, 0)
    sweep(curve([(0, -1.05, 10.1), (0, -1.3, 10.6), (0, -1.62, 10.66), (0, -1.72, 10.25)], 3), .13, IRN, 6)


def hatchstrips():
    """Nine rubber strips around the middle of the way through, 8 wide and 8 high."""
    n = 9
    for i in range(n):
        x = -3.38 + i * 6.76 / (n - 1)
        y = -.13 if i % 2 else .13
        low = -3.75 + (.0, .25, .05, .4, .1, .3, 0, .2, .05)[i]
        sway, twist = (.1, -.2, .28, .12, -.3, .22, .34, -.1, .05)[i], (.1, -.08, .16, -.14, .05, .12, -.1, .14, -.05)[i]
        rings = []
        for k in range(6):
            t = k / 5
            z = 3.95 + (low - 3.95) * t
            cx, cy, a = x + .16 * twist * t * 3, y + sway * t ** 2 + .05 * sin(t * 7 + i), twist * t
            d = .07
            q = []
            for u, v in ((-.6, -d), (.6, -d), (.6, d), (-.6, d)):
                q.append((cx + u * cos(a) - v * sin(a), cy + u * sin(a) + v * cos(a), z + (.05 * u * (i % 3 - 1) if k == 5 else 0)))
            rings.append(q)
        loft(rings[::-1], RUB if i % 2 else "arubM:rubber", 30)
        plank((x, y - (.1 if y < 0 else -.1), 3.72), (.62, .1, .22), STLD, 0)


def hatchlamp():
    """Hangs from its origin, the end of the bent pipe."""
    lathe([(.2, .1), (.3, 0), (.52, -.12), (.56, -.3), (.4, -.32)], [IRN, STLD, STLD, IRN], n=10, angle=35)
    lathe([(0, -1.16), (.26, -1.1), (.4, -.86), (.4, -.28)], "g_red", n=10, angle=70)
    for i in range(6):
        a = 2 * pi * i / 6
        q = lambda r, z: (cos(a) * r, sin(a) * r, z)
        sweep([q(.53, -.26), q(.53, -.86), q(.34, -1.16), q(.05, -1.25)], .04, IRN, 3, caps=False)
    torus((0, 0, -.72), .53, .04, IRN, n=10, k=3)
    lathe([(0, -1.3), (.12, -1.28), (.12, -1.18)], IRN, n=6)


# --- rubber: rows of points across the belt, each with its v ------------------------------------------------------------------------------------

def rubberstraight():
    """v grows towards the front. Its underside is open."""
    line = LIP + [(y, TOP) for y in (4, 2, 0, -2, -4)] + [(-y, z) for y, z in LIP[::-1]]
    rows, v = [], [0.]
    for a, b in zip(line, line[1:]):
        v.append(v[-1] + math.dist(a, b) / TILE)
    zero = v[len(LIP) - 1] - .05 / TILE                     # the picture begins where the belts meet
    return [([(x, y, z) for x in (HALF, 0, -HALF)], t - zero) for (y, z), t in zip(line, v)]


def rubbercorner():
    """v grows from the right end to the front end, three pictures long like the straight belt. A row of corners lies under every gap
    between two plates, so that the gaps stay straight."""
    def row(a, z, push=0.):
        ca, sa = cos(rad(a)), sin(rad(a))
        return [(6 + r * ca - sa * push, -6 + r * sa + ca * push, z) for r in (4.5, 6.8, 9.1, 11.5)]
    lip, v = [], -.05 / TILE
    for (d, z), (e, y) in zip(LIP[-2::-1], LIP[::-1]):
        v -= math.dist((d, z), (e, y)) / TILE
        lip.append((6 - d, z, v))
    n = 24
    rows = [(row(90, z, d), t) for d, z, t in lip[::-1]] + [(row(90 + 90 * i / n, TOP), 3 * i / n) for i in range(n + 1)]
    return rows + [(row(180, z, -d), 3 - t) for d, z, t in lip]


def rubberring():
    """v grows anticlockwise seen from above, 26 pictures around."""
    n = 104
    return [([(r * cos(2 * pi * i / n), r * sin(2 * pi * i / n), TOP) for r in (13.9, 16.5, 19.2)], 26 * i / n) for i in range(n + 1)]


MODELS = {"BeltStraight": beltstraight, "BeltCorner": beltcorner, "CarouselRing": carouselring, "BeltHatch": belthatch, "HatchStrips": hatchstrips, "HatchLamp": hatchlamp}
RUBBER = {"BeltStraightRubber": rubberstraight, "BeltCornerRubber": rubbercorner, "CarouselRubber": rubberring}
