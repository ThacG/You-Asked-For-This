"""What people climb, swing and walk on: the kapok tree, its deck, rope bridge, vine, hollow trunk, ladder."""
from junglekit import *  # noqa: F403

CAN, CANL, CAND = "jcan:jcanopy", "jcanL:jcanopy", "jcanD:jcanopy"


def lobe(c, r, h, seed=0, rim=14, m=(CAN, CANL)):
    """A flat cloud of the crown: a dark core under three rings of leaves that lie on each other like shingles."""
    x, y, z = c
    lathe([(0, h * .9), (r * .5, h * .72), (r * .84, h * .12), (r * .55, -h * .16), (0, -h * .08)], [CAN, CAND, "jlfK:jcanopy", "jlfK:jcanopy"], (x, y, z), n=10, angle=60)
    q = rnd.uniform(0, 40)
    for i in range(rim):
        a = q + i * 360 / rim + rnd.uniform(-5, 5)
        p = Vector(c) + dirv(a) * r * .62 + Z * h * rnd.uniform(.24, .36)
        leaf(p, a, rnd.uniform(-12, 4), r * rnd.uniform(.4, .49), r * .33, m[i % 2], 50, 2, .3, .5, "jcanD:jcanopy")
    for k, n, hh, ln, pitch in ((.5, 12, .66, .42, -14), (.28, 9, .87, .42, -2), (.04, 6, 1.0, .4, 14)):
        for i in range(n):
            a = q * 2 + i * 360 / n + rnd.uniform(-8, 8)
            p = Vector(c) + dirv(a) * r * k + Z * h * hh
            leaf(p, a, pitch, r * ln * rnd.uniform(.9, 1.15), r * .37, CANL if rnd.random() < .6 else CAN, 42, 2, .26, .5, both=False)


def kapoktree():
    g = kit.random.Random(5)
    parts = [limb([(0, 0, -1), (0, 0, 7), (.1, 0, 15), (0, .1, 24), (.1, 0, 30), (0, 0, 36)], [4.4, 3.8, 3.3, 3.25, 3.6, 3.3], 9, .2, .05)]
    for i in range(9):                                        # roots like fins, they run up the trunk as ribs
        a = 14 + i * 40 + g.uniform(-9, 9)
        l, t, bend = g.uniform(13.8, 15.9), g.uniform(1.75, 2.3), g.uniform(-16, 16)
        q = lambda r, z, o=0.: tuple(dirv(a + bend * (r / 15) ** 2 + o) * r + Z * z)
        parts.append(limb([q(2.7, 16.5), q(3.9, 11.5), q(5.7, 7.4), q(8.1, 4.1), q(11.0, 1.7), q(l, -.35)], [.7, t * .9, t * 1.06, t, t * .74, t * .34], 4, .14, .3, i))
        if i % 2:
            parts.append(limb([q(7.5, 2.2), q(10.5, .9, 13), q(13.4, -.3, 19)], [t * .8, t * .56, t * .26], 3, .14, .3))
    boughs = []
    for i, (a, r, z, t) in enumerate(((20, 9.6, 47.5, 1.9), (80, 9.8, 48.5, 1.7), (141, 9.4, 46.6, 1.9), (200, 9.8, 48.5, 1.7), (262, 9.6, 47.5, 1.9), (320, 9.6, 48.8, 1.7))):
        q = lambda k, zz, o=0.: tuple(dirv(a + o) * r * k + Z * zz)
        parts.append(limb([q(.1, 30), q(.3, 35.5), q(.62, 41), q(1, z)], [2.0, t, t * .74, t * .42], 5, .16, .3, i))
        boughs.append((a, r, z))
    parts.append(limb([(0, 0, 34), (.6, .4, 43), (0, 0, 52)], [2.2, 1.4, .7], 5, .16, .3))
    shape = S.join(*parts, k=.9)
    moss = up_moss(shape, .8, .34, 2.6, 4, lambda p: np.where(p[:, 2] < 12, .25, -.25))
    S.sculpt(shape, (-16.4, -16.4, -.1), (16.4, 16.4, 52), BK, 2500, 140, tone=toned(moss, lambda m: BKL if sin(m[2] * .4 + m[0] * 1.3) > .7 else BK))
    for i, (a, r, z) in enumerate(((-82, 10.6, 39.5), (50, 11.2, 41), (112, 10.8, 38.6), (176, 10.6, 41), (232, 11.2, 39.8), (-25, 11.0, 42))):          # low boughs with crowns of their own, above the deck
        q = lambda k, zz: tuple(dirv(a) * r * k + Z * zz)
        root([q(.2, 31.5), q(.55, z - 3.4), q(1, z + .4)], 1.15, .4, BK, 5, 3)
        lobe(q(1.0, z), 5.9, 2.9, 3, 11)
    for i, (a, r, z) in enumerate(boughs):
        lobe(tuple(dirv(a) * (r + .4) + Z * (z + rnd.uniform(-.4, .5))), 7.5, 3.9, i, 14)
    lobe((0, 0, 52.4), 9.0, 5.2, 9, 15)
    for a, r, z in ((20, 12, 47.2), (150, 12, 47), (-82, 12, 39.2), (112, 12.4, 38.4), (232, 12, 39.5)):       # beards of moss
        p = dirv(a) * r + Z * z
        s = dirv(a + 90) * 1.5
        strands(p - s, p + s, 3, 3.0, MOD, .17)
    for a in (-22, 128):                                       # climbers on the trunk, above the deck
        line = [dirv(a + o) * r + Z * z for o, r, z in ((0, 4.3, 32), (8, 3.75, 28), (-4, 3.7, 24.5), (5, 3.75, 21.6))]
        hits = [S.touch(shape, tuple(Vector((p.x, p.y, 0)) * 2 + Z * p.z), tuple(-Vector((p.x, p.y, 0)).normalized()), 9) for p in line]
        creeper([tuple(Vector(h) + dirv(a) * .1) if h else tuple(p) for h, p in zip(hits, line)], 20, 2.3, .16, out=dirv(a))
    for i in (0, 2, 3, 5, 6, 8):                              # plants between the roots
        a = 34 + i * 40 + rnd.uniform(-5, 5)
        bush(tuple(dirv(a) * rnd.uniform(10.4, 11.8) + Z * .2), rnd.uniform(5.0, 5.9), 6, 2.9, ms=(LF, LFD, LFL))
    bromeliad(tuple(dirv(-52) * 12.2 + Z * .2), 2.2, 8)


def treedeck():
    n = 22
    for i in range(n):                                        # boards like slices of a cake
        a0, a1 = 360 / n * i, 360 / n * (i + 1)
        r1, z = 8.72 + rnd.uniform(-.14, .14), 1.72 + rnd.uniform(-.04, .05)
        g = .55
        f = lambda a, r: tuple((dirv(a) * r).xy)
        plate([f(a0 + g * 1.7, 3.95), f(a0 + g * .8, r1), f(a1 - g * .8, r1), f(a1 - g * 1.7, 3.95)], .42, (WD, WDB, WD, WDD)[rnd.randrange(4)], (0, 0, z), b=.07, seg=1)
    for r, w, z in ((4.5, .5, 1.42), (7.5, .5, 1.42)):         # the two rings below
        for i in range(8):
            p, q = (dirv(45 * k + 22.5) * r / cos(rad(22.5)) for k in (i, i + 1))
            bar(tuple(p + Z * z), tuple(q + Z * z), w, WDD, .55)
    for i in range(8):
        a = 45 * i
        chunk(tuple(dirv(a) * 4.0 + Z * -.0 + Z * .25), tuple(dirv(a) * 7.5 + Z * 1.5), .55, WD, .08)
    tops = {}
    for a in (20, 55, 90, 125, 160, 200, 235, 270, 305, 340):
        p = dirv(a) * 8.35
        with at(tuple(p), (0, 0, a)):
            post((0, 0, .95), .36, 3.95, (WD, WDB)[a % 2], n=7)
            torus((0, 0, 4.25), .38, .17, RP, n=7, k=3)
            for s in SIDES:                                   # crossed lashing outside
                bar((-s * .34, -.36, 1.5), (s * .34, -.36, 2.3), .13, RP, .1)
        tops[a] = p + Z * 4.25
    ring = list(tops)
    for a, b in zip(ring, ring[1:] + ring[:1]):
        if (b - a) % 360 > 36:
            continue
        for z, sag, r in ((0, .34, .15), (-1.05, .3, .11)):
            p, q = tops[a] + Z * z, tops[b] + Z * z
            sweep([p.lerp(q, t) + dirv(a + 17.5) * .25 * sin(pi * t) - Z * sag * sin(pi * t) for t in (0, .33, .67, 1)], r, RP, 4, caps=False)
    for a in (38, 108, 214, 290):                             # a little of the jungle came along
        p = dirv(a) * 8.5 + Z * 2.16
        s = dirv(a + 90) * 1.5
        fringe(tuple(p - s), tuple(p + s), 1.1, .8, MO, 5, out=dirv(a))
    for a in (74, 250):
        strands(tuple(dirv(a) * 8.3 + Z * 1.6), tuple(dirv(a + 12) * 8.3 + Z * 1.6), 3, 1.2, MOD, .09)
    rosette(tuple(dirv(232) * 7.3 + Z * 2.1), 7, 1.1, .5)
    creeper([tuple(dirv(a) * 8.4 + Z * z) for a, z in ((124, 4.3), (134, 3.9), (146, 3.95), (158, 4.3))], 9, .6, .06, out=dirv(140), both=True)


def ropebridgepart():
    for s in SIDES:
        x = s * 3.35
        twist((x, -4, 4.55), (x, 4, 4.55), .2, RP, 2)
        twist((x * .97, -4, .2), (x * .97, 4, .2), .22, RPD, 2)
        for y in (-2, 2):
            sweep([(x * .97, y, .2), (x * 1.01, y, 2.4), (x, y, 4.55)], .11, RP, 4, caps=False)
            with at((x, y, 4.55), (90, 0, 0)):
                torus((0, 0, 0), .24, .12, RPD, n=7, k=3)
            lathe([(0, 4.05), (.2, 4.15), (.2, 4.32), (0, 4.42)], RP, (x, y, 0), n=5, angle=80)
            lathe([(0, .2), (.3, .35), (.26, .62), (0, .74)], RP, (x * .98, y, 0), n=5, angle=80)
    for s, y in ((1, -3), (-1, 1.6), (1, 2.9)):
        strands((s * 3.35, y - .5, .2), (s * 3.35, y + .5, .2), 2, .8, MOD, .08)
    creeper([(3.35, -3.6, 4.7), (3.38, -2.9, 4.5), (3.35, -2.2, 4.7), (3.36, -2.0, 3.4)], 6, .55, 0, out=(1, 0, 0), both=True)


def bridgeplank():
    """One board of the bridge, its underside at z 0. Worn in the middle and split at one end."""
    bm = bmesh.new()
    xs = [-3.1, -2.4, -1, .6, 2.3, 3.1]
    wob = [(.78, .02), (.84, .0), (.8, -.04), (.83, -.03), (.85, .0), (.74, .03)]
    rows = []
    for x, (w, d) in zip(xs, wob):
        rows.append([bm.verts.new(v) for v in ((x, -w, .05), (x, w, .05), (x, w, .3 + d), (x, w - .09, .38 + d), (x, -w + .09, .38 + d), (x, -w, .3 + d))])
    for p, q in zip(rows, rows[1:]):
        for i in range(6):
            bm.faces.new((p[i], q[i], q[(i + 1) % 6], p[(i + 1) % 6]))
    bm.faces.new(rows[0]), bm.faces.new(rows[-1][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, WD, 30)
    for s in SIDES:                                           # where the rope runs over it
        for y in (-.35, .35):
            plank((s * 2.85, y, .2), (.24, .2, .5), RP, 0)
    plank((.9, .28, .375), (2.2, .07, .03), WDD, 0, (0, 0, 2))
    plank((-1.3, -.3, .36), (1.5, .06, .03), WDD, 0, (0, 0, -3))


def canopytree():
    """The slim tree the jungle is full of: a leaning trunk on fins, four flat clouds of leaves, a climber. It stands in rows along the border."""
    trunk = [(0, 0, -.6), (.25, .1, 6), (-.5, .3, 15), (-.1, -.3, 25), (.7, 0, 34), (.5, .1, 42.5)]
    P = [Vector(p) for p in root(trunk, 1.9, .75, BK, 7, 3)]
    for i, a in enumerate((10, 82, 155, 228, 300)):           # fins
        q = lambda r, z: tuple(dirv(a + r * 2) * r + Z * z)
        root([q(5.6 - i % 2, -.5), q(3.7, 1.3), q(2.2, 4.0), q(1.35, 7.4), q(.9, 10.5)], 1.05, .4, (BK, BKL)[i % 2], 4, 2)
    near = lambda z: min(P, key=lambda q: abs(q.z - z))
    for i, (a, z, l, up, r) in enumerate(((35, 29, 7.4, 5.6, 6.2), (160, 32.5, 7.2, 5.0, 5.8), (275, 35.5, 6.8, 4.4, 6.0))):
        p = near(z)
        e = p + dirv(a) * l + Z * up
        root([tuple(p), tuple(p + dirv(a) * l * .55 + Z * up * .4), tuple(e)], .85, .34, BKL, 5, 2)
        lobe(tuple(e), r, r * .5, i, 10)
    lobe(tuple(Vector(trunk[-1]) + Z * .2), 7.6, 4.2, 3, 12)
    climb = [tuple(near(z) + dirv(-20 + z * 5) * (1.95 - z * .026)) for z in (3, 7, 11, 15, 19, 23)]
    creeper(climb, 14, 1.9, .14, out=dirv(-5))
    p = near(29) + dirv(35) * 6.9 + Z * 5.5
    strands(tuple(p - dirv(125) * 1.6), tuple(p + dirv(125) * 1.6), 3, 3.4, MOD, .16)


def vinebough():
    """The bough a vine hangs from, its root in the middle of the trunk at y -8.6, the vine at y 8.1 just under it."""
    main = [(0, -8.4, -.9), (.25, -5.2, .2), (-.3, -2.0, 1.25), (.35, 1.4, 1.35), (-.1, 4.9, 1.0), (.15, 7.4, .35), (0, 8.5, .05)]
    P = [Vector(p) for p in root(main, 1.55, .5, BK, 7, 3)]
    root([(0, 7.9, .25), (.5, 9.3, .9), (.4, 10.4, 2.1)], .46, .12, BKL, 5, 2, True)
    for s, y, a, l, up in ((1, -1.6, 62, 5.2, 2.6), (-1, 1.9, -58, 4.8, 2.9), (1, 4.6, 48, 3.6, 2.0)):   # twigs with a crown of their own. 0 is the front, so 180 is the tip
        p = min(P, key=lambda q: abs(q.y - y))
        way = dirv(180 - a)
        end = p + way * l + Z * up
        root([tuple(p), tuple(p + way * l * .5 + Z * up * .35), tuple(end)], .62, .24, BKL, 5, 2)
        lobe(tuple(end + Z * .1), l * .62, l * .3, int(y * 3) % 7, 9)
    lobe((.4, 10.0, 2.0), 2.9, 1.5, 4, 9)
    near = lambda y: min(P, key=lambda q: abs(q.y - y))
    for y in (-3.4, .4, 3.4):                                 # moss on its back, beards under it
        p = near(y)
        fringe(tuple(p + Vector((-.25, -1.2, 1.05))), tuple(p + Vector((-.25, 1.2, .95))), 1.1, .9, (MO, MOL)[int(y) % 2], 4, out=(1, 0, 0))
        strands(tuple(p + Vector((0, -.9, -.8))), tuple(p + Vector((0, .9, -.8))), 3, 2.0, MOD, .12)
    torus((0, 8.05, -.05), .62, .34, VN, (90, 0, 0), n=9, k=4)   # the vine is wound round it
    torus((0, 7.6, .05), .66, .3, VNL, (84, 10, 0), n=9, k=4)
    creeper([tuple(near(y) + Vector((.9 * cos(y * 1.5), 0, .9 * sin(y * 1.5) + .1))) for y in (-5, -3.6, -2.2, -.8, .6, 2, 3.4, 4.8, 6.2)], 14, 1.2, .13, both=True)


def vine():
    """Hangs down from its origin."""
    main = [(0, 0, 0), (.16, .05, -3), (-.14, -.1, -6.5), (.12, .1, -10), (-.1, 0, -13.5), (.1, -.05, -16.4), (.0, 0, -18.0), (.1, .05, -19.6), (-.05, 0, -22.2), (.1, 0, -23.9)]
    P = curve(main, 2)
    n = len(P) - 1
    sweep(P, [.4 - .2 * (i / n) ** 3 if i < n else .05 for i in range(n + 1)], VN, 6, caps=False)
    around_ = []
    for i in range(17):
        z = -i * 1.07
        p = Vector(P[min(n, int(-z / 24 * n))])
        around_.append((p.x + .42 * cos(i * 1.5), p.y + .42 * sin(i * 1.5), z))
    sweep(around_, .11, VNL, 3, caps=False)
    with at((0, 0, -17.9)):                                   # the knot, a good place to hold on to
        torus((0, 0, .28), .6, .42, VN, (24, 10, 0), n=9, k=5)
        torus((0, 0, -.22), .6, .42, VNL, (-26, -14, 40), n=9, k=5)
        torus((.04, 0, .03), .55, .38, VN, (78, 0, 30), n=8, k=4)
    for i in range(17):
        z = -.9 - i * 1.37
        if -18.9 < z < -16.9:
            continue
        p = Vector(P[min(n, int(-z / 24 * n))])
        a = i * 137
        leaf(tuple(p + dirv(a) * .2 + Z * (z - p.z)), a, 12, 1.5, 1.05, (LF, LFL, LFD)[i % 3], 100, 3, .2, .3)


C, RO, RI, LIE = 5.65, 7.3, 6.42, 1.05                         # middle of the hollow trunk, its outside, its inside, the floor in it


def jungletrunk():
    """A giant that fell long ago: thick staves of bark around a way of 9 by 9."""
    n, a0, a1 = 12, -50, 230
    ys = [-24.6, -15, -5, 5, 15, 24.6]
    d = (a1 - a0) / n
    rows_of = {}
    for i in range(n):
        lo, hi = a0 + d * i, a0 + d * (i + 1)
        off = rnd.uniform(-.1, .28)
        y0, y1 = -24.7 - rnd.uniform(.7, 1.4) * (1 if i % 2 else .1), 24.7 + rnd.uniform(.7, 1.3) * (.1 if i % 2 else 1)
        rings = []
        cut = rnd.randrange(2, 5)                             # where one slab of bark ends and the next begins
        line = [y0, y0 + 2.2] + ys[1:-1] + [y1 - 2.2, y1]
        line = line[:cut] + [line[cut] - .2, line[cut] + .2] + line[cut + 1:]
        for k, y in enumerate(line):
            b, c = rnd.uniform(-.14, .14), off + (-.3 if k in (0, len(line) - 1) else .16 if k in (1, len(line) - 2) else 0) + (.3 if k == cut else -.24 if k == cut + 1 else 0)
            at_ = lambda a, r: Vector((r * cos(rad(a)), y, max(0, C + r * sin(rad(a)))))
            rings.append([at_(lo - .2, RI), at_(lo - .5, RO - .42 + c * .3), at_((lo + hi) / 2 - d * .2, RO + b + c), at_((lo + hi) / 2 + d * .22, RO - .04 - b + c), at_(hi + .5, RO - .42 + c * .3), at_(hi + .2, RI)])
        mid = Vector((cos(rad((lo + hi) / 2)), 0, sin(rad((lo + hi) / 2))))
        t = Vector((-mid.z, 0, mid.x))
        bark, side, inner, ends = [], [], [], []
        for p, q in zip(rings, rings[1:]):
            for j in range(5):
                (side if j in (0, 4) else bark).append(((p[j], p[j + 1], q[j + 1], q[j]), mid if j in (1, 2, 3) else -t if j == 0 else t))
        for p, q in zip(rings[::4] , rings[4::4] + [rings[-1]]):
            if p is not q:
                inner.append(((p[5], p[0], q[0], q[5]), -mid))
        for r, w in ((rings[0], (0, -1, 0)), (rings[-1], (0, 1, 0))):
            ends += [((r[0], r[1], r[2], r[3], r[4], r[5]), Vector(w))]
        skin(bark, (BK, BKD, BK, BKL)[i % 4], 50)
        skin(side[:2] + side[-2:], BKD, 30)                   # only the ends stand free
        skin(inner, ("jin:jlog", "jinD:jlog")[i % 2], 30)
        skin(ends, WDL, 20)
    fl = [[(x, y, LIE + (.07 if abs(x) > 4.6 else 0) + (.0 if j % 2 else .02)) for x in (-5, -2.2, 1.4, 5)] for j, y in enumerate((-24.5, -14, -3, 8, 17, 24.5))]
    grid(fl, "jinD:jlog", 30)
    for s in SIDES:                                           # the floor ends at both mouths in a step of earth
        grid([[(x * s, s * 25.9, 0) for x in (-5.6, 0, 5.6)], [(x * s, s * 24.5, LIE) for x in (-5.6, 0, 5.6)]][::1], "jinD:jlog", 30, inside=s > 0 and False)
    top = lambda a, y, r=.0: (( RO + .16 + r) * cos(rad(a)), y, C + (RO + .16 + r) * sin(rad(a)))
    for y0, y1, lo, hi in ((-21, -6, 62, 112), (-9, 9, 48, 128), (8, 22.5, 66, 124)):                # moss on its back
        m = max(4, round((y1 - y0) / 2))
        rows = []
        for i in range(m + 1):
            y = y0 + (y1 - y0) * i / m
            k = .25 + .75 * sin(pi * min(1, max(0, i / m))) ** .5
            ce = (lo + hi) / 2 + rnd.uniform(-5, 5)
            l, h = ce - (ce - lo) * k * rnd.uniform(.75, 1.25), ce + (hi - ce) * k * rnd.uniform(.75, 1.25)
            rows.append([top(l, y, -.14), top(l + (h - l) * .25, y, .3), top(l + (h - l) * .75, y, .32), top(h, y, -.14)])
        grid(rows, (MO, MOL, MO)[int(y0 > -10) + int(y0 > 0)], 80, inside=True)
    for s, y0, y1 in ((1, -6, -1), (1, 10, 15), (-1, -12, -7), (-1, 4, 10)):
        a = 50 if s > 0 else 130
        p, q = Vector(top(a, y0, .06)), Vector(top(a, y1, .06))
        fringe(tuple(p), tuple(q), 1.4, 2.2, MO, 6, out=(s, 0, .2))
    # roots of something that grows on it
    for pts in ([(92, -14), (60, -12.5), (30, -11), (2, -10.5), (-30, -8.6), (-46, -8)], [(88, -12), (50, -8.5), (20, -4), (-5, -1.5), (-44, .5)], [(95, 9), (128, 8), (160, 6.5), (190, 7.5), (224, 9)], [(50, 11), (24, 13), (0, 16), (-44, 18)], [(118, -16), (150, -17), (185, -15), (225, -16)]):
        root([top(a, y, .1) for a, y in pts], .42, .17, VN, 5, 2)
    for s, a, y, r in ((1, 2, 3.2, 1.25), (1, -9, 4.6, 1.0), (1, 12, 4.9, .9), (1, -14, 2.6, .8), (-1, 176, -2, 1.1), (-1, 188, -.4, .85)):          # shelf mushrooms
        p = Vector(top(a, y, -.3))
        with at(tuple(p), (0, 0, 0)):
            lathe([(0, -.12), (r * .8, -.06), (r, .1), (r * .7, .34), (0, .46)], ["jwdD:jsmooth", "jcup:jsmooth", "jwdL:jsmooth", "jwdL:jsmooth"], n=9, angle=50)
    post(top(98, 16.5, -.5), .95, 1.9, BK, n=7, lean=(8, 6))       # a broken bough
    for p, l, k in ((top(84, -19.5, 0), 4.0, 7), (top(104, -13, 0), 3.4, 6), (top(72, 20.5, 0), 3.8, 6), (top(70, 2, 0), 3.2, 5), (top(112, 9, 0), 3.2, 5)):
        bush(p, l, k, ms=(LF, LFD, LFL))
    for p, l in (((6.3, -21, 0), 1.9), ((6.2, -4.4, 0), 2.0), ((-6.2, -20.5, 0), 1.7), ((6.1, 21.5, 0), 2.1), ((-6.3, 14, 0), 1.9)):
        rosette(p, 6, l * 1.1, l * .52, (LF, LFD, LFL), (30, 60))
    pebble((7.0, -14.5, 0), (1.7, 2.0, 1.2), ST, 3)
    pebble((6.9, 10.5, 0), (1.5, 1.9, 1.1), STB, 6)
    creeper([top(a, y, .12) for a, y in ((70, -19.5), (40, -19), (12, -19.6), (-20, -19), (-42, -19.6))], 12, .9, .09, out=(1, 0, .15))


def ropeladder():
    step = 2.85
    for s in SIDES:
        x = s * 1.08
        sweep([(x, 0, .3), (x + s * .05, 0, 5), (x - s * .03, 0, 12), (x, 0, 19.0)], .2, RP, 4)
        torus((x, 0, 19.45), .36, .15, RP, (90, 0, 0), n=6, k=3)
        for i in range(7):
            z = .8 + i * step
            lathe([(.16, z - .42), (.48, z), (.16, z + .42)], RPD if i % 2 else RP, (x, 0, 0), n=4, angle=70)
    for i in range(7):
        with at((0, 0, .8 + i * step), (0, 90 + rnd.uniform(-2, 2), 0)):
            lathe([(0, -1.5), (.33, -1.5), (.35, 1.5), (0, 1.5)], ["jwdL:jlog", (WD, WDB)[i % 2], "jwdL:jlog"], n=5, angle=40)


MODELS = {"KapokTree": kapoktree, "TreeDeck": treedeck, "RopeBridgePart": ropebridgepart, "BridgePlank": bridgeplank, "VineBough": vinebough, "CanopyTree": canopytree, "Vine": vine, "GorgeTrunk": jungletrunk, "RopeLadder": ropeladder}
