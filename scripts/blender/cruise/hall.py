"""The ballroom: the grand stairs, the chandelier and the columns."""
from cruisekit import *  # noqa: F403
from solids import flight

RUN, RISE = 30., 19.
SLOPE = RISE / RUN
up = lambda y: (y + 15) * SLOPE                                       # how high the ramp under somebody's feet is


cen = lambda y: flight(15 - y)[0]                                     # a flight swings out and back in again, as on the picture: Cruise.flight
wid = lambda y: flight(15 - y)[1]


def stairs():
    N = 15
    dy, dz = RUN / N, RISE / N
    for s in SIDES:
        inner, outer = (lambda y: cen(y) - wid(y)), (lambda y: cen(y) + wid(y))
        X = lambda x: s * x
        rows, carpet, mats = [], [], []
        for i in range(N):
            y, z0, z1 = -15 + dy * i, dz * i, dz * (i + 1) - dz * .5 + (.0)
            z0 = max(0, z0 - dz * .5)
            for q, z in ((y, z0), (y, z1 - .16), (y - .12, z1 - .12), (y - .12, z1), (y + dy, z1)):
                rows.append((q, z))
                mats.append(i)
        cx = cen
        half = lambda y: 4.3 * wid(y) / 6
        def sheet(xs, lift, tone):
            R = []
            for k, (y, z) in enumerate(rows):
                ahead = k % 5 in (0, 1)
                R.append([Vector((X(x(y)), y - (lift if k % 5 < 4 else 0) + (0 if ahead else 0), z + (lift if k % 5 > 1 else 0))) for x in xs])
            way = Vector((0, -.6, 1))
            quads = {}
            for a, b in zip(range(len(R)), range(1, len(R))):
                if a % 5 == 4:
                    continue
                for j in range(len(xs) - 1):
                    quads.setdefault(tone(a % 5, j), []).append(((R[a][j], R[a][j + 1], R[b][j + 1], R[b][j]), way))
            for m, q in quads.items():
                skin(q, m, 30)
        sheet([lambda y: inner(y) + .3, lambda y: outer(y) - .3], 0, lambda a, j: CRL if a == 3 else CR)
        lanes = [lambda y, q=q, e=e: cx(y) + q * (half(y) - e) for q, e in ((-1, 0), (-1, .3), (1, .3), (1, 0))]
        sheet(lanes, .09, lambda a, j: FR if j != 1 else (RC if a == 3 else RCD))
        for i in range(1, N):                                         # brass rods that hold the carpet
            y, z = -15 + dy * i, dz * i - dz * .5
            sweep([(X(cx(y) - half(y) - .35), y - .17, z + .1), (X(cx(y) + half(y) + .35), y - .17, z + .1)], .07, GI, 4, angle=80)
        # the walls that carry the steps: cream panels over a foot of dark marble, a moulding along the steps
        for w, f in ((-1, inner), (1, outer)):
            ys = between(-15, 15, 10)
            o = lambda y, d: X(f(y) + w * d)
            F_ = lambda y: Vector((s * w, 0, 0))
            top = lambda y: up(y) + .95
            for a, b in zip(ys, ys[1:]):
                skin([((Vector((o(a, .3), a, 0)), Vector((o(b, .3), b, 0)), Vector((o(b, .3), b, top(b))), Vector((o(a, .3), a, top(a)))), F_(a))], CR, 30)
                skin([((Vector((o(a, -.3), a, max(0, up(a) - .8))), Vector((o(b, -.3), b, max(0, up(b) - .8))), Vector((o(b, -.3), b, top(b))), Vector((o(a, -.3), a, top(a)))), -F_(a))], CRD, 30)
                skin([((Vector((o(a, .3), a, top(a))), Vector((o(b, .3), b, top(b))), Vector((o(b, -.3), b, top(b))), Vector((o(a, -.3), a, top(a)))), Z)], CRL, 30)
            hand([(o(y, .3), y, top(y) - .12) for y in ys], [(-.16, -.3), (.16, -.3), (.22, .1), (0, .22), (-.22, .1)], CRF)
            hand([(o(y, .34), y, .62) for y in ys], [(-.14, -.62), (.14, -.62), (.14, .5), (-.02, .62), (-.14, .5)], MB)
            for a, b in zip(ys[2:], ys[3:]):                          # fields that climb with the steps, each as wide as one flat piece of the wall
                lo = 1.6
                d = lambda y, q: o(a, q) + (o(b, q) - o(a, q)) * (y - a) / (b - a)
                out_ = lambda e, l, t_: [(d(a + e, .33), a + e, lo + l), (d(b - e, .33), b - e, lo + l), (d(b - e, .33), b - e, top(b - e) - t_), (d(a + e, .33), a + e, max(lo + l + .2, top(a + e) - t_))]
                frame(out_(.25, 0, 1.0), .1, CRF, 4)
                if top(a) > 5.5:
                    frame(out_(.68, .45, 1.65), .055, GI, 3)
            end = [Vector((o(-15, .3), -15, 0)), Vector((o(-15, -.3), -15, 0)), Vector((o(-15, -.3), -15, top(-15))), Vector((o(-15, .3), -15, top(-15)))]
            skin([(end, Vector((0, -1, 0)))], CR, 20)
            balustrade(lambda u: (o(-13.6 + u, 0), -13.6 + u, top(-13.6 + u)), 27.4, 3.05, 7, n=14)
            newel((o(-14.3, 0), -14.35, 0), 5.3, 1.0)
            newel((o(14.3, 0), 14.3, up(14.3) + .3), 3.9, .9, .46, base=False)
        skin([((Vector((X(inner(15) - .28), 14.98, 0)), Vector((X(outer(15) + .28), 14.98, 0)), Vector((X(outer(15) + .28), 14.98, 19.6)), Vector((X(inner(15) - .28), 14.98, 19.6))), Vector((0, 1, 0)))], CRD, 20)
        box((X(16), 15.05, .6), (2 * wid(15) + .2, .3, 1.2), MB, .1, seg=1)
        for z0, z1 in ((1.9, 9.2), (9.9, 17.8)):
            for k in (-3.4, 3.4):
                frame([(X(16) + k - 2.9, 15.02, z0), (X(16) + k + 2.9, 15.02, z0), (X(16) + k + 2.9, 15.02, z1), (X(16) + k - 2.9, 15.02, z1)], .1, CRF, 4)
    # the landing between the flights: an arch of cream panels with the railing of the gallery
    R_ = cen(14.4) - wid(14.4) - .2
    arc = [(-R_ + 2 * R_ * i / 14, 15.25 + 1.55 * (1 - (2 * i / 14 - 1) ** 2)) for i in range(15)]
    for y, way in ((13.9, -1), (14.9, 1)):
        skin([((Vector((a[0], y, a[1])), Vector((b[0], y, b[1])), Vector((b[0], y, 18.9)), Vector((a[0], y, 18.9))), Vector((0, way, 0))) for a, b in zip(arc, arc[1:])], CR if way < 0 else CRD, 30)
    skin([((Vector((a[0], 13.9, a[1])), Vector((b[0], 13.9, b[1])), Vector((b[0], 14.9, b[1])), Vector((a[0], 14.9, a[1]))), -Z) for a, b in zip(arc, arc[1:])], CRD, 40)
    hand([(x, 13.9, z + .1) for x, z in arc], [(-.12, -.2), (.16, -.2), (.16, .14), (-.12, .14)], CRF)
    box((0, 14.3, 18.95), (2 * R_ + .2, 1.3, .36), CRL, .1, seg=1)
    box((0, 13.86, 18.55), (2 * R_, .5, .2), QB, .05, seg=1)
    for x in (-6, -2.6, 2.6, 6):
        frame([(x - 1.4, 13.86, 17.3), (x + 1.4, 13.86, 17.3), (x + 1.4, 13.86, 18.15), (x - 1.4, 13.86, 18.15)], .06, CRF, 3)
    with at((0, 13.8, 17.55)):                                        # a compass rose in brass over the way down
        ringy(.72, .1, GI, 12, 4)
        for i in range(8):
            a = pi * i / 4
            L = .95 if i % 2 == 0 else .55
            d, e = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
            skin([((d * L + Vector((0, -.05, 0)), e * .14 + Vector((0, -.05, 0)), Vector((0, -.2, 0))), Vector((0, -1, 0))), ((d * L + Vector((0, -.05, 0)), -e * .14 + Vector((0, -.05, 0)), Vector((0, -.2, 0))), Vector((0, -1, 0)))], QBL if i % 2 == 0 else QB, 20)
    balustrade(lambda u: (.5 - R_ + u, 14.35, 19.1), 2 * R_ - 1, 3.3, 4, n=4)
    # the railing around the way down
    for s in SIDES:
        balustrade(lambda u: (s * 6.8, -13.4 + u, 0), 26.4, 3.5, 6, n=6)
        hand([(s * 6.8, -13.4, .16), (s * 6.8, 13.4, .16)], [(-.3, -.16), (.3, -.16), (.3, .1), (-.3, .1)], MB)
        newel((s * 6.8, -13.6, 0), 4.5, .8, .46, foot=.5)
        newel((s * 6.8, 13.5, 0), 4.5, .8, .46, foot=.5)
    balustrade(lambda u: (-6.4 + u, 13.5, 0), 12.8, 3.5, 3, n=3)
    hand([(-6.4, 13.5, .16), (6.4, 13.5, .16)], [(-.3, -.16), (.3, -.16), (.3, .1), (-.3, .1)], MB)


def drop(p, a, w, h, ms, t=.5, tip=.24):
    """A long cut glass that hangs from p and looks away from the axis: a bright face in front, and a slanted one on both sides of it."""
    d, e, c = dirv(a), dirv(a + 90), Vector(p)
    ring = lambda k, z: [c + e * k * w / 2 + Z * z, c + e * k * w * .2 + d * k * w * t + Z * z, c - e * k * w * .2 + d * k * w * t + Z * z, c - e * k * w / 2 + Z * z]
    A, B, C = ring(.66, 0), ring(1, -h * .14), ring(.94, -h * (1 - tip))
    T = c - Z * h + d * w * .1
    for i in range(3):                                        # nobody sees the back, there is light behind it
        q = []
        for R0, R1 in ((A, B), (B, C)):
            q.append(((R0[i], R0[i + 1], R1[i + 1], R1[i]), (R0[i] + R0[i + 1]) / 2 - c - Z * ((R0[i] + R0[i + 1]) / 2 - c).z))
        q.append(((C[i], C[i + 1], T), (C[i] + C[i + 1]) / 2 - c - Z * ((C[i] + C[i + 1]) / 2 - c).z - Z * .1))
        skin(q, ms[i], 15)


def chandelier():
    """Hangs from its top. People stand on the wide ring, 8 from the middle and 7.4 below the top: see Cruise.Light."""
    lathe([(0, -.0), (1.7, 0), (2.0, -.18), (2.0, -.4), (1.5, -.62), (.9, -.95), (.42, -1.15), (.3, -1.5), (0, -1.5)], QB, n=20, angle=40)
    chain((0, 0, -1.35), (0, 0, -4.1), 4, .34, .11, GI)
    lathe([(0, -3.95), (.34, -4.0), (.5, -4.3), (.3, -4.6), (.42, -4.9), (1.3, -5.3), (3.9, -5.75), (4.35, -5.85)], [GI, GI, GI, GI, QB, QB, QBD], n=24, angle=50)
    def band(r, z, h, n, m=QB, out=.3):
        lathe([(r, z - h), (r + out * .7, z - h), (r + out, z - h * .7), (r + out * .6, z - h * .45), (r + out, z - h * .2), (r + out * .7, z), (r - .35, z)], [QBD, m, QBD, m, m, m], n=n, angle=35)
    tiers = [  # radius, upper edge of the glass, number, width, length, start
        (4.15, -6.3, 26, .92, 1.5, 0), (9.1, -8.2, 57, .95, 2.1, 0), (8.35, -9.55, 50, .95, 1.75, 3),
        (6.0, -10.9, 42, .84, 1.9, 0), (5.3, -12.3, 36, .84, 1.7, 4), (3.9, -13.55, 28, .8, 1.6, 0), (2.3, -14.8, 18, .74, 1.5, 0), (1.1, -15.9, 9, .66, 1.3, 0)]
    for k, (r, z, n, w, h, a0) in enumerate(tiers):
        for i in range(n):
            a = a0 + 360 * i / n
            p = dirv(a) * r
            drop((p.x, p.y, z), a, w * .86, h * (1 + .06 * sin(i * 2.4)), ((CXM, CXL, CXS), (CXS, CXL, CXM), (CXM, CXL, CXS), (CXW, CXL, CXS))[(i * 3 + k + i // 7) % 4])
    band(4.15, -5.75, .6, 30)
    band(9.3, -7.4, .85, 40, out=.42)
    lathe([(4.1, -6.35), (4.1, -7.4)], CXD, n=30, angle=40)
    lathe([(4.1, -7.4), (6.75, -7.4), (6.75, -7.34), (6.95, -7.34), (6.95, -7.4), (8.85, -7.4), (8.95, -7.4)], [QBD, GI, GI, GI, QBD, QBD], n=40, angle=35)       # flat, from the crown to the edge of the wide ring
    for r, z, n in ((6.1, -10.7, 32), (4.0, -13.35, 24), (2.4, -14.65, 18), (1.2, -15.75, 12)):
        lathe([(r, z - .3), (r + .2, z - .3), (r + .24, z), (r, z + .08)], GI, n=n, angle=35)
    # warm light behind the glass, and bulbs that show between the rows
    lathe([(3.7, -6.2), (3.7, -7.6)], PW, n=18)
    lathe([(8.0, -8.0), (7.6, -10.2), (5.6, -10.8), (5.0, -13.2), (3.5, -13.5), (3.2, -14.6), (1.9, -14.8), (1.7, -15.8), (.7, -15.9), (.5, -17.0), (0, -17.0)], [PW, CXD, PW, CXD, PW, CXD, PW, CXD, PW, PW], n=20, angle=50)
    for r, z, n in ((8.75, -10.55, 14), (5.75, -13.0, 10), (4.55, -7.25, 0), (3.75, -15.0, 8), (2.05, -16.1, 5)):
        for i in range(n):
            p = dirv(360 * (i + .5) / n) * r
            ico((p.x, p.y, z), (.3, .3, .42), PW, 1)
    with at((0, 0, -17.35)):
        ico((0, 0, .1), .42, CXL, 1, angle=10)
        cyl((0, 0, .62), .3, .2, GI, b=.05, n=8)



MODELS = {"ShipStairs": stairs, "ShipChandelier": chandelier}
