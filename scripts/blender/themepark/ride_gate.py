"""The way in: two piers of brick with round lamps, a sun of boards between them, two turnstiles. 24 studs wide in the middle, 17 high."""
from parkkit import *  # noqa: F403


def gate():
    for s in SIDES:
        with at((s * 17, 0, 0)):
            for i, (w, h) in enumerate(((6.2, .9), (5.9, .8))):
                with at((0, 0, .9 * i)):
                    for k in range(2):
                        for l in range(2):
                            block(((k - .5) * w / 2, (l - .5) * w / 2, h / 2), (w / 2 - .05, w / 2 - .05, h), (CO, COD, COL)[(k + l + i) % 3], .14, .04)
            box((0, 0, 9.3), (5.2, 5.2, 15.2), BRK, .0, seg=1)
            for a in SIDES:                                   # quoins at the corners
                for b in SIDES:
                    for j in range(7):
                        long = j % 2
                        box((a * (2.6 - (.55 if long else .35)), b * (2.6 - (.35 if long else .55)), 2.4 + 2.1 * j + .3), (1.3 if long else .9, .9 if long else 1.3, 1.0), (CO, COL)[j % 2], .0, seg=1)
            for z, w, h in ((16.9, 5.9, .5), (17.4, 6.4, .6)):
                box((0, 0, z), (w, w, h), COL if h > .5 else CO, .12, seg=1)
            lampglobe((0, 0, 17.7), 2.25, GOLD, .9)
            for way in (0, 180):                              # a painted shield on each side
                with at((0, 0, 0), (0, 0, way)):
                    o = [(x, z + 9.0) for x, z in ((-1.5, 2.2), (-1.5, -.6), (0, -2.2), (1.5, -.6), (1.5, 2.2))][::1]
                    xz(o[::-1], -2.55, .28, GOLD, .08)
                    xz([(x * .84, 9.0 + (z - 9.0) * .84) for x, z in o][::-1], -2.78, .1, R_, .03)
                    with at((0, -2.88, 9.35)):
                        star5(.95, GOLD, .14)
    cx, z0, n = 0, 9.6, 20
    E_ = lambda a, rx, rz: Vector((cos(a) * rx, 0, z0 + sin(a) * rz))
    A = [pi * i / n for i in range(n + 1)]
    for w in SIDES:
        with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
            Y_f = -1.15
            for i in range(n):                                # the sun of boards
                a, b = A[i], A[i + 1]
                p = [E_(a, 13.9, 8.3), E_(a, 15.4, 13.6), E_(b, 15.4, 13.6), E_(b, 13.9, 8.3)]
                plane([(v.x, Y_f + (.0 if i % 2 else .07), v.z) for v in p], (RB, CB)[i % 2], FRONT)
            for rx, rz, k, m in ((13.75, 8.15, 28, R_), (15.55, 13.75, 32, R_)):
                pts = [E_(a, rx, rz) + Vector((0, Y_f - .05, 0)) for a in between(0, pi, 30)]
                with at((0, 0, 0)):
                    rows = []
                    c = Vector((0, 0, z0))
                    for dr, dy in ((-.5, .3), (-.5, -.28), (-.36, -.42), (.36, -.42), (.5, -.28), (.5, .3)):
                        r = []
                        for p in pts:
                            d = Vector(((p.x) / rx ** 2, 0, (p.z - z0) / rz ** 2)).normalized()
                            r.append(p + d * dr + Vector((0, dy, 0)))
                        rows.append(r)
                    q = {}
                    for i, (a, b) in enumerate(zip(rows, rows[1:])):
                        way = (Vector((0, 0, 0)), None, None, None, None)[0]
                        for j in range(30):
                            f = (a[j], a[j + 1], b[j + 1], b[j])
                            d = Vector((pts[j].x / rx ** 2, 0, (pts[j].z - z0) / rz ** 2)).normalized()
                            way = {0: -d, 1: FRONT - d, 2: FRONT, 3: FRONT + d, 4: d}[i]
                            q.setdefault((m, GOLD, m, GOLD, m)[i], []).append((f, way))
                    for mm, f in q.items():
                        skin(f, mm, 30)
                # bulbs at even distances along the curve
                fine = [E_(a, rx, rz) for a in between(0, pi, 200)]
                L = [0.]
                for a, b in zip(fine, fine[1:]):
                    L.append(L[-1] + (b - a).length)
                for i in range(k):
                    t = L[-1] * (i + .5) / k
                    j = next(j for j, v in enumerate(L) if v >= t)
                    lampq((fine[j].x, Y_f - .46, fine[j].z), .42, FRONT, 6)
            with at((0, 0, 20.1)):
                sun(2.5, R_, GOLD, GOLD, 22, 14, .5, Y_f - .45)
    sk = []
    for i in range(30):                                       # the board over and under the arch
        a, b = pi * i / 30, pi * (i + 1) / 30
        for rx, rz, s in ((13.25, 7.65, -1), (16.05, 14.25, 1)):
            p, q = E_(a, rx, rz), E_(b, rx, rz)
            mid = Vector(((p.x + q.x) / rx ** 2, 0, (p.z + q.z - 2 * z0) / rz ** 2)) * s
            Yv = Vector((0, 1.0, 0))
            sk.append(((p - Yv, q - Yv, q + Yv, p + Yv), mid))
    skin(sk, RBD, 50)
    for s in SIDES:                                           # stones the arch rests on
        box((s * 14.3, 0, 8.9), (1.9, 3.6, 1.0), COL, .16, seg=1)
        box((s * 14.35, 0, 8.1), (1.3, 2.9, .8), CO, .14, seg=1)
    for s in SIDES:                                           # turnstiles
        with at((s * 12.4, 0, 0)):
            box((0, 0, .15), (2.3, 4.6, .3), COD, .05, seg=1)
            rbox((0, 0, .3), (1.7, 4.0, 3.35), ST_, .5, .12, seg=3, bseg=1)
            rbox((0, 0, 3.65), (1.9, 4.2, .35), STL_, .55, .12, seg=3, bseg=1)
            for w in (0, 180):
                with at((0, 0, 0), (0, 0, w)):
                    panel(0, 1.9, 1.15, 2.3, -1.98, T_, .07, .12)
                    with at((0, -2.03, 2.65), (90, 0, 0)):
                        lathe([(.34, 0), (.34, .12), (.25, .18)], GOLD, n=10, angle=40)
                        lathe([(.25, .1), (.16, .22), (0, .26)], "g_mint" if w == 0 else "g_red", n=10, angle=80)
                    plane([(-.3, -2.06, 1.75), (.3, -2.06, 1.75), (.3, -2.06, 1.88), (-.3, -2.06, 1.88)], DK, FRONT)
            with at((-s * .85, 0, 2.7), (0, -s * 65, 0)):     # three arms that turn about a slanted hub
                lathe([(.52, 0), (.52, .3), (.34, .48), (0, .5)], IO, n=10, angle=40)
                for k in range(3):
                    a = rad(120 * k + (180 if s > 0 else 0))
                    sweep([(0, 0, .25), (cos(a) * 1.0, sin(a) * 1.0, .45), (cos(a) * 1.75, sin(a) * 1.75, .75)], .12, STL_, 7)
    for x, y in ((-20.0, -2.9), (-14.4, 3.1), (19.9, 2.8), (14.2, -3.1)):
        tuft((x, y, 0), 6, 1.2, .18)


MODELS = {"ParkGate": gate}
