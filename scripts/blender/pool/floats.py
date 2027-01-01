"""What floats, and the palm in its tub."""
from poolkit import *  # noqa: F403

DU, DUD, BEAK, BEAKD, EYE, GL = "pduck:pvinyl", "pduckD:pvinyl", "pbeak:pvinyl", "pbeakD:pvinyl", "peye:pglossy", "pgl:pglossy"
RO, ROD = "prope:pcord", "propeD:pcord"


def swimring():
    """Lies flat, its foot at the origin."""
    with at((0, 0, .7)):
        n = 24
        for s in range(8):
            torus((0, 0, 0), 1.7, .68, "pbell:pgel" if s % 2 else "pwh:pgel", n=3, k=8, arc=45, start=45 * s + 4)
        for i in range(4):
            a = rad(45 + 90 * i)
            c = Vector((cos(a), sin(a), 0))
            with at((cos(a) * 1.7, sin(a) * 1.7, 0), (90, 0, math.degrees(a))):
                torus((0, 0, 0), .7, .06, RO, n=9, k=4)
            lathe([(0, -.2), (.2, -.1), (.2, .1), (0, .2)], ROD, (c.x * 2.43, c.y * 2.43, 0), n=6, angle=70)
            b = [rad(45 + 90 * i + 90 * k / 6) for k in range(7)]
            sweep([(cos(t) * (2.42 + .09 * sin(pi * k / 6)), sin(t) * (2.42 + .09 * sin(pi * k / 6)), -.16 * sin(pi * k / 6)) for k, t in enumerate(b)], .075, RO, 4, caps=False)


def rubberduck():
    """Sits on the water, its back is flat enough for three. Looks to the front."""
    body = S.join(S.ball((0, .9, 3.0), (6.25, 6.6, 3.35)), S.ball((0, -2.4, 3.2), (5.1, 4.6, 3.2)), k=1.4)
    tail = S.join(S.ball((0, 6.2, 5.2), (2.7, 1.9, 1.5), (-35, 0, 0)), S.rod((0, 6.3, 5.4), (0, 7.75, 7.5), 1.35, .32), k=1.2)
    neck = S.pipe((0, -3.5, 6.5), 2.1, 2.6)
    head = S.ball((0, -3.6, 9.35), (3.45, 3.4, 3.4))
    base = S.join(S.join(body, tail, k=1.5), S.join(neck, head, k=.9), k=.9)
    wing = [S.join(S.ball((s * 5.15, 1.0, 3.7), (1.0, 3.1, 1.9), (-8, 0, s * 8)), S.ball((s * 4.6, 4.0, 4.3), (.85, 1.9, .85), (-22, 0, s * 20)), S.ball((s * 4.65, 4.0, 3.35), (.85, 1.6, .7), (-12, 0, s * 20)), k=.45) for s in SIDES]
    shape = S.join(base, *wing, k=.3)
    whole = lambda p: np.maximum(shape(p), .25 - p[:, 2])
    S.sculpt(whole, (-7, -8, .1), (7, 8.2, 13.2), DU, 4300, 120, keep=lambda m: m[2] > .3)
    lathe([(0, .26), (5.0, .26)], DUD, (0, .2, 0), n=24, inside=True)
    # beak, half open
    for (c, r, rot, m) in (((0, -7.05, 9.05), (1.75, 1.7, .42), (9, 0, 0), BEAK), ((0, -6.7, 8.02), (1.4, 1.35, .36), (-17, 0, 0), BEAK)):
        top = S.ball(c, r, rot)
        root = S.ball((0, -6.2, c[2] + (.25 if c[2] > 8.5 else -.05)), (1.45, 1.0, .75 if c[2] > 8.5 else .5))
        S.sculpt(S.join(top, root, k=.5), (-2.2, -9.2, 7.2), (2.2, -5, 10.6), m, 620 if c[2] > 8.5 else 380, 60)
    ico((0, -6.45, 8.5), (1.15, 1.35, .42), BEAKD, 2)
    for s in SIDES:
        with at((s * .5, -7.0, 9.52), (0, 0, s * 20)):
            ico((0, 0, 0), (.1, .2, .08), BEAKD, 1)
        p = S.touch(shape, (s * 4.2, -9.5, 10.3), (-s * .36, 1, 0))
        n = Vector((p[0], (p[1] + 3.6), p[2] - 9.35)).normalized()
        q = (-n).to_track_quat("Y", "Z").to_euler()
        with at(p, [math.degrees(v) for v in q]):
            ico((0, .08, 0), (.66, .3, .78), EYE, 2)
            ico((-.17, -.17, .3), (.2, .08, .2), GL, 1)
            ico((.2, -.19, -.28), (.09, .05, .09), GL, 1)
    # collar: two cream points, and the tie of somebody in management
    N = 28
    def neckline(a, z, out):                                  # where the chest is, seen from the axis of the neck
        d = (sin(a), -cos(a), 0)
        p = S.touch(shape, (d[0] * 9, -3.5 + d[1] * 9, z), (-d[0], -d[1], 0), 12)
        return Vector(p) + Vector(d) * out
    rows = [[], [], [], []]
    for i in range(N + 1):
        a = 2 * pi * (i / N)
        d = Vector((sin(a), -cos(a), 0))
        c, front = Vector((0, -3.5, 0)), max(0, cos(a))
        tip = front ** 5
        rows[0].append(c + d * 2.5 + Z * 7.3)
        rows[1].append(c + d * 2.72 + Z * 7.36)
        rows[2].append(c + d * (3.0 + .25 * front) + Z * (7.0 - .25 * front))
        if front > .25:
            z = 6.45 - .55 * front - .85 * tip
            low = neckline(a, z, .22)
            low = (c + d * 3.55 + Z * 6.5).lerp(low, min(1, (front - .25) * 2.2))
        else:
            low = c + d * 3.55 + Z * 6.5
        rows[3].append(low)
    grid(rows[::-1], "pcl:pcanvas", 85)
    grid([[p - Z * .07 for p in rows[3]], rows[3]], "pcl:pcanvas", 40)
    cut = [("C", 0, .5), ("M", .5, .95), ("C", .95, 1.35), ("R", 1.35, 1.9), ("C", 1.9, 2.3), ("M", 2.3, 2.85), ("R", 2.85, 3.3), ("C", 3.3, 3.7)]
    chest = lambda t: neckline(0, 6.0 - t, .34 + .05 * sin(t))
    line = lambda t: Vector((0, -7.2, 6.1)).lerp(chest(t), min(1, t * .8))
    wide = lambda t: .42 + .17 * t if t < 2.9 else max(0, (3.7 - t) / .8) * .92
    knot = lambda w, y, z, d: [(-w, y, z), (-w * .8, y - d, z), (w * .8, y - d, z), (w, y, z), (w * .6, y + .3, z), (-w * .6, y + .3, z)]
    loft([knot(.42, -6.75, 7.0, .2), knot(.6, -6.8, 6.85, .36), knot(.52, -6.85, 6.3, .42), knot(.36, -6.88, 5.95, .3)], CLR, 40)
    col = {"C": CLW, "M": CLM, "R": CLR}
    for key, a, b in cut:
        m = (a + b) / 2
        q = []
        for s, t in ((a, m), (m, b)):
            p0, p1 = line(s), line(t)
            slant = .22
            for x in SIDES:
                A, B, C_, D = p0 + Vector((x * wide(s), .06, x * slant * wide(s))), p0, p1, p1 + Vector((x * wide(t), .06, x * slant * wide(t)))
                q.append(((A, B, C_, D), Vector((0, -1, .1))))
                back = Vector((0, .2, 0))
                q.append(((A, D, D + back, A + back), Vector((x, 0, 0))))
        skin(q, col[key], 30)
    skin([((line(3.7) + Vector((-.1, 0, 0)), line(3.7) + Vector((.1, 0, 0)), line(3.72)), Vector((0, -1, 0)))], CLW)


def frond(p, a, pitch, L, bend, n=11, W=1.75, ms=("plf:pleafy", "plfL:pleafy", "plfD:pleafy")):
    """A long leaf of many small ones on both sides of a rib that bends down."""
    way, sd = dirv(a), dirv(a + 90)
    c = Vector(p)
    P, U = [c.copy()], []
    K = 8
    for i in range(K):
        b = rad(pitch - bend * ((i + .5) / K) ** 1.15)
        c = c + (way * cos(b) + Z * sin(b)) * (L / K)
        P.append(c.copy())
    sweep(P, [.13, .12, .11, .1, .085, .07, .055, .04, .02], "plfL:pleafy", 4, caps=False)
    q = {m: [] for m in ms}
    for i in range(n):
        t = .1 + .88 * (i + .5) / n
        j = min(K - 1, int(t * K))
        b0 = P[j].lerp(P[j + 1], t * K - j)
        t2 = min(.999, t + .07)
        j2 = min(K - 1, int(t2 * K))
        b1 = P[j2].lerp(P[j2 + 1], t2 * K - j2)
        d = (P[j + 1] - P[j]).normalized()
        up = sd.cross(d)
        up = up if up.dot(Z) > 0 or abs(up.dot(Z)) < .01 and up.dot(way) > 0 else -up
        l = W * (sin(pi * min(1, t * .8 + .16)) ** .7) * rnd.uniform(.9, 1.1)
        m = ms[(i + int(a)) % 3 if rnd.random() < .5 else 0]
        for s in SIDES:
            tip = (b0 + b1) / 2 + sd * s * l + d * l * .55 - up * l * .42 - Z * l * .12
            mid = (b0 + b1) / 2 + up * .1
            f = [((b0, mid, tip), up), ((mid, b1, tip), up)]
            q[m] += f + [([v - up * .025 for v in g], -o) for g, o in f]
    for m, quads in q.items():
        skin(quads, m, 25)


def tubpalm():
    n, r = 22, 3.05
    lathe([(r - .02, 0), (r - .02, 3.0)], GR, n=n, angle=5)
    tileround(r, .03, 4, .74, n, lambda j: "M" if j == 3 else "R" if j == 2 else "C", miss=.01, skip=lambda i, j: (i, j) in ((3, 0), (15, 1)))
    lathe([(r + .02, 2.95), (r + .16, 3.0), (r + .16, 3.16), (r + .04, 3.24), (r - .28, 3.24)], "ptC:ptile", n=n, angle=40)
    lathe([(r - .32, 2.7), (r - .32, 3.1), (r - .28, 3.24)], "ptC2:ptile", n=n, angle=40, inside=True)
    lathe([(r - .3, 2.78), (1.6, 2.95), (0, 3.05)], "psoil:pstony", n=14, angle=60)
    # trunk: one ring of old leaf feet on top of the other
    ax = curve([(0, 0, 2.9), (.16, 0, 5), (.1, -.05, 7.4), (-.12, 0, 9.6), (-.1, 0, 10.6)], 4)
    A = [Vector(p) for p in ax]
    def axis(z):
        for a, b in zip(A, A[1:]):
            if z <= b.z:
                return a.lerp(b, (z - a.z) / (b.z - a.z))
        return A[-1]
    R = lambda z: 1.02 - .36 * min(1, (z - 2.9) / 3) + .12 * max(0, (z - 8.5) / 2)
    K, M = 10, 7
    for k in range(K):
        z = 2.95 + k * .77
        c, c1 = axis(z), axis(z + .77)
        a0 = .5 * (k % 2)
        rows = [[], [], []]
        for i in range(M * 2):
            a = 2 * pi * (i / 2 + a0) / M
            peak = i % 2
            rows[0].append(c + Vector((cos(a), sin(a), 0)) * R(z) * .84 + Z * (-.1))
            rows[1].append(c + Vector((cos(a), sin(a), 0)) * R(z) * (1.16 if peak else 1.0) + Z * (.44 if peak else .2))
            rows[2].append(c1 + Vector((cos(a), sin(a), 0)) * R(z + .77) * .8 + Z * .02)
        grid(rows, lambda i, j, k=k: ("ptrunkD:ptrunky" if i == 1 else ("ptrunk:ptrunky", "ptrunkL:ptrunky", "ptrunk:ptrunky")[(k + j // 2) % 3]), 40, True)
    top = axis(10.5)
    ico(tuple(top + Vector((0, 0, .05))), (.75, .75, .8), "ptrunkD:ptrunky", 1)
    for i in range(9):
        a = i * 40 + 8
        hi = i % 3
        frond(tuple(top + Vector((0, 0, .3 + .12 * hi)) + dirv(a) * .3), a, (30, 52, 74)[hi], (5.7, 6.0, 5.8)[hi], (92, 108, 100)[hi], 16)
    for p in ((1.5, -1.5, 2.9), (-1.7, -1.1, 2.9), (-.6, 1.9, 2.9), (1.9, .9, 2.9)):
        for a in range(4):
            leaf(p, a * 90 + p[0] * 50, 66, .75, .16, "plfL:pleafy", 40, 1 + 1, both=False)


MODELS = {"SwimRing": swimring, "RubberDuck": rubberduck, "TubPalm": tubpalm}
