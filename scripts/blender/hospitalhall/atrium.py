"""What hangs over the hall and what leads up from it: a quarter of the dome, the heart, the stairs, the rail."""
from hospkit import *  # noqa: F403

RISE, REACH = 15.2, 39.4
ROUND = (REACH**2 + RISE**2) / (2 * RISE)


def roof(r):
    return (ROUND**2 - r * r)**.5 - ROUND + RISE


def dome():
    """One quarter. The middle of the dome is its corner at x -20, y -20 (in the game x -20, z +20)."""
    with at((-20, -20, 0)):
        # flat white corner outside the round edge, seen from below
        plate([(40, .0)] + [(40, 40), (0, 40)] + arcpts(39.0, 90, 0, 14), 1.0, WHITE, (0, 0, .1), b=.1, seg=1)
        quarter([(38.0, 0), (40, 0), (40, 1.5), (39.4, 1.9), (38.4, 1.9), (38.0, 1.5)], MINT, 18)
        quarter([(37.7, .35), (38.1, .35), (38.1, .95), (37.7, .95)], ORANGE, 18)
        radii = [5.2, 12, 19, 26, 32.5, 38.4]
        for r in radii[1:-1]:                                  # rings of the net
            z = roof(r)
            quarter([(r - .3, z - .45), (r + .3, z - .5), (r + .3, z + .16), (r - .3, z + .22)], MINT, 12)
        for k in range(6):                                     # ribs, the last one belongs to the next quarter
            a = rad(15 * k)
            big = k % 2 == 0
            path = [(r * cos(a), r * sin(a), roof(r) - .1) for r in (5, 11, 17, 23, 29, 34, 38.8)]
            sweep(path, 1, MINT, section=[(x * (.42 if big else .3), y * (.55 if big else .42)) for x, y in SQ], angle=30)
        for turned in (False, True):                           # panes, from below and from above
            n = 12
            for r0, r1 in zip(radii, radii[1:]):
                bm = bmesh.new()
                lo, hi = [[bm.verts.new((r * cos(pi / 2 * i / n), r * sin(pi / 2 * i / n), roof(r) + (0 if turned else -.05))) for i in range(n + 1)] for r in (r0, r1)]
                for i in range(n):
                    q = (lo[i], hi[i], hi[i + 1], lo[i + 1])
                    bm.faces.new(q if turned else q[::-1])
                emit(bm, GLASS, 60)
        # the round eye in the middle, from which the heart hangs
        z = roof(5)
        quarter([(3.6, z - .9), (5.9, z - .9), (6.2, z - .4), (6.0, z + .5), (5.2, z + .9), (3.6, z + .9)], MINT, 8)
        quarter([(2.4, z + .5), (5.0, z + .5), (4.8, z + 1.1), (2.4, z + 1.5)], ORANGE, 8)
        quarter([(0, z + 1.0), (2.9, z + 1.0), (2.8, z + 1.7), (0, z + 2.0)], STEEL, 8)
        quarter([(2.9, z - 1.5), (4.3, z - 1.5), (4.5, z - .8), (2.9, z - .8)], ORANGE, 8)
        quarter([(1.2, z - 1.3), (3.0, z - 1.3), (3.0, z - .9), (1.2, z - .9)], LAMP, 8)
        quarter([(0, z - 1.6), (1.1, z - 1.6), (1.3, z - .8), (0, z - .8)], STEELD, 8)


def heart():
    """Hangs from its ring: the top of the ring is at 17."""
    n = 56
    half = [(0, .79), (.1, .885), (.28, .975), (.5, 1.0), (.72, .955), (.9, .83), (.99, .645), (.95, .475), (.82, .35), (.62, .235), (.41, .135), (.2, .05), (.07, .009), (0, 0)]
    half = [(x * 7, z * 12.2) for x, z in curve(half, 12)]
    raw = half + [(-x, z) for x, z in half[-2:0:-1]]
    MID, CORE = (0, 6.4), 4.2                                # near the middle the rings are round, only the rim is a heart
    polar = sorted((math.atan2(z - MID[1], x) % (2 * pi), math.hypot(x, z - MID[1])) for x, z in raw)

    def edge(a):
        a %= 2 * pi
        for (a0, r0), (a1, r1) in zip(polar, polar[1:]):
            if a0 <= a <= a1:
                return r0 + (r1 - r0) * (a - a0) / max(1e-6, a1 - a0)
        return polar[0][1]

    def front(x, z, lift):
        r, e, k, hi = math.hypot(x, z - MID[1]), edge(math.atan2(z - MID[1], x)), 0, 1
        for _ in range(24):
            m = (k + hi) / 2
            k, hi = (m, hi) if m * (CORE + (e - CORE) * m * m) < r else (k, m)
        k = min(.995, k)
        return Vector((x, -5.3 * (1 - k**2.3)**(1 / 2.0) - lift, z))
    turns = [2 * pi * i / n for i in range(n)]
    bm = bmesh.new()
    rows = []
    for side_ in (-1, 1):
        for k in ((0, .16, .32, .48, .62, .74, .84, .915, .965, .992, 1) if side_ < 0 else (.992, .965, .915, .84, .74, .62, .48, .32, .16, 0)):
            y = side_ * 5.3 * max(0, 1 - k**2.3)**.5
            far = [k * (CORE + (edge(a) - CORE) * k * k) for a in turns]
            rows.append([bm.verts.new((0, y, MID[1]))] * n if k == 0 else [bm.verts.new((r * cos(a), y, MID[1] + r * sin(a))) for r, a in zip(far, turns)])
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            vs = []
            for v in (a[i], a[j], b[j], b[i]):
                if v not in vs:
                    vs.append(v)
            bm.faces.new(vs)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, RED, 75)
    # the plaster, front and back
    for back in (0, 180):
        with at((0, 0, 0), (0, 0, back)):
            def slant(u, v, lift):
                c, s = cos(rad(38)), sin(rad(38))
                return front(.35 + u * c - v * s, 7.0 + u * s + v * c, lift)
            patch(fine(rr(9.0, 3.1, 1.2, 4), .9), slant, "hhplast:cloth2", .22, (0, -1, 0), 5, base=-.1)
            patch(fine(rr(2.7, 2.4, .5, 3), .8), slant, "hhplastL:cloth2", .42, (0, -1, 0), 3, base=.1)
            for s in (-1, 1):
                for i, j in ((0, -1), (1, -1), (0, 1), (1, 1), (.5, 0), (1.5, 0)):
                    patch(dots(.17, 6, (s * (2.1 + i * .85), j * .75)), slant, "hhplastD:cloth2", .27, (0, -1, 0), 1, base=.2)
    # the ring in its notch and the steel eye above
    lathe([(1.0, 9.6), (1.15, 10.4), (.9, 11.2), (.5, 11.4)], RED, n=16)
    torus((0, 0, 12.6), 1.2, .36, RED, (90, 0, 0), 20, 8)
    torus((0, 0, 14.1), .75, .26, STEELD, (90, 0, 90), 16, 6)
    lathe([(0, 14.7), (.75, 14.7), (.9, 14.9), (.9, 15.6), (.7, 15.8), (.42, 15.85), (.42, 16.8), (.25, 17), (0, 17)], STEEL, n=14)


def stair():
    """Twelve steps on the solids of Furniture.WardStair."""
    d = 22 / 12
    line = lambda y: min(12.45, 1.4 + (y + 11) / d)  # noqa: E731
    for i in range(1, 13):
        y0, y1, top = 11 - i * d, 11 - (i - 1) * d, 13 - i
        span(-4.12, 4.12, y0, y1 + (.1 if i > 1 else 0), top - .3, top, WHITE, .07)
        face([(-4.12, y0 + .12, top - 1), (4.12, y0 + .12, top - 1), (4.12, y0 + .12, top - .28), (-4.12, y0 + .12, top - .28)], WHITE)
        face([(-3.3, y0 + .3, top + .015), (3.3, y0 + .3, top + .015), (3.3, y1 - .2, top + .015), (-3.3, y1 - .2, top + .015)], TEAL)
        face([(-3.3, y0 + .34, top + .03), (3.3, y0 + .34, top + .03), (3.3, y0 + .52, top + .03), (-3.3, y0 + .52, top + .03)], MINT)
        face([(-3.3, y0 - .005, top - .23), (3.3, y0 - .005, top - .23), (3.3, y0 - .005, top - .1), (-3.3, y0 - .005, top - .1)], TEAL)
    face([(4.2, 10.95, 0), (-4.2, 10.95, 0), (-4.2, 10.95, 11.8), (4.2, 10.95, 11.8)], WHITE)
    bend_ = 11 + (12.45 - 1.4) * d - 22                         # y where the string levels out
    for s in (-1, 1):
        a, b = sorted((s * 4.08, s * 4.42))
        yz([(-11, 0), (11, 0), (11, 11.9), (bend_, 11.9), (-11, .9)], a, b, WHITE, .04)
        a, b = sorted((s * 4.0, s * 4.6))
        yz([(-11.1, 0), (-10.2, 0), (-10.2, line(-10.2) - 1.15), (bend_ + .5, 11.3), (11, 11.3), (11, 12.45), (bend_, 12.45), (-11.1, 1.45)], a, b, MINT, .1)
        a, b = sorted((s * 4.36, s * 4.55))
        yz([(-9.95, .5), (bend_ + .75, 10.75), (11, 10.75), (11, 11.2), (bend_ + .56, 11.2), (-10.15, .85)], a, b, ORANGE, .03)
        yz([(-7.6, .35), (10.4, .35), (10.4, .75), (-7.0, .75)], a, b, TEAL, .03)
        for y0 in (-1.6, 3.0, 7.0):                             # raised fields on the side
            y1 = min(10.4, y0 + 3.7)
            yz([(y0, 1.3), (y1, 1.3), (y1, line(y1) - 3.0), (y0, line(y0) - 3.0)], a, b - .06 if s > 0 else b, CREAM, .05)
        x = s * 4.3
        ys = [-10.55, -6.3, -2.1, 2.1, 6.3, 10.6]
        for y in ys:
            z = line(y) - .05
            sweep([(x, y, z), (x, y, z + 1.98)], .13, STEEL, 8)
            cyl((x, y, z + .12), .24, .26, STEELD, b=.04, n=8)
            for k in (.55, 1.6):
                B((x, y, z + k), (.3, .42, .2), STEELD, .04)
        for y0, y1 in zip(ys, ys[1:]):
            y0, y1 = y0 + .22, y1 - .22
            pts = [(y0, line(y0) + .28), (y1, line(y1) + .28), (y1, line(y1) + 1.78), (y0, line(y0) + 1.78)]
            if y0 < bend_ < y1:
                pts = pts[:1] + [(bend_, 12.73)] + pts[1:3] + [(bend_, 14.23)] + pts[3:]
            yz(pts, x - .05, x + .05, GLASS, 0)
        top = [(x, y, line(y) + 2.0) for y in (-10.9, bend_, 11.0)]
        sweep(soft([(s * 4.75, -11.55, .9), (s * 4.75, -11.55, 2.6), (s * 4.45, -11.35, 3.25)] + top, .5, 3), .2, STEEL, 10)


def glassrail():
    span(-5, 5, -.5, .5, 0, .5, CREAM, .1)
    xs = [-4.55, -1.52, 1.52, 4.55]
    for x in xs:
        cyl((x, 0, 2.0), .15, 3.1, STEEL, b=0, n=6)
        for z in (.7, 3.05):
            cyl((x, 0, z), .24, .32, STEELD, b=0, n=8)
    for a, b in zip(xs, xs[1:]):
        span(a + .2, b - .2, -.06, .06, .75, 3.05, GLASS, 0)
    cyl((0, 0, 3.72), .27, 10, STEEL, (0, 90, 0), .1, 8)


ATRIUM = {"GlassDome": dome, "HeartModel": heart, "WardStair": stair, "GlassRail": glassrail}
