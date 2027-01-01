"""What grows and lies on the sea floor: kelp, corals, arch, clam, vent, rocks and the whale bones."""
from seakit import *  # noqa: F403


def kelpblock():
    q = kit.random.Random(6)
    for i in range(10):
        a, r = i * 2.4, .6 + 3.3 * math.sqrt(i / 10)
        x0, y0 = cos(a) * r, sin(a) * r
        h, w = 13.9 - 5.4 * ((i * 3) % 10) / 10, q.uniform(.55, .8)
        turn, ph = q.uniform(0, 6.3), q.uniform(0, 6.3)
        m = ("skelp:leaf", "skelpL:leaf", "skelpD:leaf")[i % 3]
        n = 12
        l, c_, r_ = [], [], []
        for k in range(n + 1):
            t = k / n
            sway = (sin(ph + t * 9.5) - sin(ph)) * (.2 + .5 * t) * .8 + .3 * t
            side = (sin(ph * 2 + t * 10.5) - sin(ph * 2)) * (.45 + .75 * t) * .95
            cx, cy = x0 + cos(turn) * sway * .7 - sin(turn) * side, y0 + sin(turn) * sway * .7 + cos(turn) * side
            wide = w * (min(1, .35 + t * 2.4)) * (1 - t ** 4) + .03
            tw = turn + pi / 2 + .25 * sin(ph + t * 4)
            d = Vector((cos(tw), sin(tw), 0)) * wide
            p = Vector((cx, cy, h * t))
            l.append(p - d), r_.append(p + d), c_.append(p + Vector((cos(turn), sin(turn), 0)) * .16 * wide)
        bm_rows = [l, c_, r_]
        bm = bmesh.new()
        for flip in (0, 1):
            vs = [[bm.verts.new(p) for p in row] for row in bm_rows]
            for u, v in zip(vs, vs[1:]):
                for k in range(n):
                    f = [u[k], u[k + 1], v[k + 1], v[k]]
                    bm.faces.new(f[::-1] if flip else f)
        emit(bm, m, 60)
        if i % 2 == 0:
            for k in (2, 4):
                bulb(tuple(c_[k] + Vector((.3, .1, 0))), .32, "sfloat:skin")
    for i, (x, y, s) in enumerate(((-2.6, -2.4, 1.9), (1.2, -2.9, 1.6), (3.2, .6, 2.0), (-1.6, 2.8, 1.8))):
        reef((x, y, 0), (s, s * 1.1, s * .8), 11 + i, n=7)
    coral((3.0, -2.4, 0), 2.2, VIO, 2, 3, k=4)


def coralfan():
    def grow(p, a, l, r, depth, seed):
        q = kit.random.Random(seed)
        way = Vector((sin(a), q.uniform(-.14, .14), cos(a)))
        b = Vector(p) + way * l
        if depth == 0:
            knob([p, b], r, r * .92, PINK, 6)
            return
        sweep([p, b], [r, r * .86], PINK, 6, caps=False, angle=100)
        kit.ico(tuple(b), (r * .95,) * 3, PINK, 1)
        for k, da in enumerate((-.42, .42) if depth != 2 else (-.56, .02, .56)):
            grow(b, a * .86 + da * q.uniform(.9, 1.15), l * q.uniform(.74, .86), r * .76, depth - 1, seed * 3 + k + 1)
    for a, l in ((-.62, 3.0), (0, 3.7), (.62, 3.0)):
        grow((a * .5, 0, 1.2), a, l, .74, 2, 3 + int(a * 10))
    sweep([(0, 0, -.1), (0, 0, 1.2), (0, 0, 2.6)], [1.3, 1.0, .8], PINK, 8, angle=100)
    for i, (x, y, s) in enumerate(((-2.4, -.4, 2.0), (1.9, -.7, 2.3), (.2, .9, 1.9))):
        reef((x, y, 0), (s * 1.2, s, s * .8), 21 + i, n=8)
    barnacles([(-.35, -1.2, .6, .45, 0, -10), (.45, -1.2, .5, .36, 0, -10)])
    coral((3.9, -.5, 0), 2.2, VIO, 8, 3, k=4)


def coraltubes():
    spots = ((0, .6, 1.5, 0, 9.8, 1.2), (-2.2, .4, -14, 4, 8.2, 1.1), (2.2, .5, 15, 2, 8.4, 1.12), (-.9, -1.3, -4, 10, 6.9, 1.05), (1.1, -1.6, 9, 14, 5.4, 1.0), (-2.9, -1.0, -28, 12, 5.0, .95), (3.1, -.8, 30, 10, 4.9, .9))
    for i, (x, y, ly, lx, h, r) in enumerate(spots):
        with at((x * .55, y * .55, .2), (lx, ly, 0)):
            lathe([(r * .55, 0), (r * .62, h * .35), (r * .78, h * .75), (r * 1.08, h - .35), (r * 1.14, h - .1), (r * .98, h), (r * .76, h - .15), (r * .62, h - 1.3), (0, h - 1.5)],
                  [ORA, ORA, ORA, ORA, "soraL:skin", "soraL:skin", "soraD:skin", "soraD:skin"], n=8, angle=60)
    for i, (x, y, s) in enumerate(((-3.0, -1.6, 2.1), (.1, -2.6, 2.6), (2.9, -1.9, 2.0), (1.6, 2.4, 2.2), (-2.2, 2.3, 2.0))):
        reef((x, y, 0), (s * 1.2, s, s * .85), 31 + i, n=9, moss=i == 1)
    coral((3.7, -1.2, .2), 1.9, VIO, 4, 3, k=4)


def coralarch():
    line = [(-10.1, 0, -.5), (-10.0, 0, 6), (-9.0, 0, 11.4), (-5.6, 0, 15.6), (0, 0, 17.3), (5.4, 0, 16.2), (8.9, 0, 12.2), (10.1, 0, 6.5), (10.1, 0, -.5)]
    shape = S.path([(p[0], p[1], p[2]) for p in line], [3.1, 2.9, 2.7, 2.6, 2.75, 2.6, 2.6, 2.9, 3.1], .8)
    shape = S.join(shape, S.boulder((-10.6, .3, 2.2), (5.2, 7.2, 6.0), 12, .3, .5), S.boulder((10.6, -.2, 1.8), (5.0, 7.0, 5.2), 12, .3, .5), S.boulder((-6.4, 0, 16.2), (6.0, 6.0, 4.6), 12, .3, .5, (0, -35, 0)), S.boulder((4.6, .2, 17.0), (6.4, 5.6, 4.4), 11, .3, .5, (0, 20, 0)), k=.5)
    shape = S.rough(shape, .34, 1.7, 3)
    body = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    top = lambda q: shape(np.array([[q[0], q[1], q[2] + 1.1]], 'f'))[0] > .95 and (q[2] > 15 or (abs(q[0]) > 9.6 and 9 < q[2] < 15))
    S.sculpt(body, (-13.2, -4.0, -.3), (13.2, 4.0, 20.0), RK, 2900, 120, keep=lambda m_: m_[2] > -.1, tone=lambda q: MOSS if top(q) else RKD if q[2] < 1.4 else None)
    for s in SIDES:
        for i, (x, y, r, h) in enumerate(((11.4, -2.8, 2.2, 1.7), (9.2, -3.3, 1.7, 1.2), (11.7, 2.7, 2.4, 1.9), (9.4, 3.2, 1.6, 1.1))):
            reef((s * x, y, 0), (r, r, h), 40 + i + s, n=8, moss=i == 2)
        for y, t in ((-2.6, 0), (2.6, 180)):
            strands((s * 7.6, y, 15.4), 3.6, 4.6, 7 + int(y), n=5, turn=t)
    strands((.6, -2.6, 18.0), 4.4, 2.6, 4, n=6)
    strands((-.6, 2.6, 18.0), 4.4, 2.6, 5, n=6, turn=180)
    q = kit.random.Random(2)
    for s in SIDES:                                       # colonies of barnacles on the legs
        for cx, cz, n in ((9.4, 4.2, 4), (10.2, 9.6, 3)):
            for k in range(n):
                x, z = cx + q.uniform(-.9, .9), cz + q.uniform(-.9, .9)
                for way in SIDES:
                    p = S.touch(shape, (s * x, way * 6, z), (0, -way, 0), 8)
                    if p:
                        barnacles([(*p, q.uniform(.4, .75), 0 if way < 0 else 180, 0)])
    coral((-9.8, -.4, 15.0), 4.4, PINK, 3, 6)
    coral((-4.0, .4, 18.2), 2.6, VIO, 5, 5)
    coral((9.9, .3, 13.2), 4.0, CORA, 6, 6)
    coral((-11.6, -1.9, 1.0), 4.0, PINK, 7, 5)
    coral((11.4, -3.0, 1.0), 3.2, ORA, 8, 5)
    coral((11.9, .6, 1.0), 2.8, VIO, 9, 4)
    coral((-11.6, 3.2, .8), 3.2, VIO, 10, 5)
    coral((6.9, 1.0, 17.0), 2.0, ORA, 11, 4)


def shellskin(up, closed=14):
    """One half of the clam. The hinge lies along x at y 4, z 3, its mouth looks to the front. up: +1 for the lid."""
    n = 28
    hinge = Vector((0, 4.0, 3.0))
    def p(u, v, off=0.):
        a = rad(-88 + 176 * u)                               # over the fan
        wave = 2 * abs(sin(u * pi * 7)) ** .7 - 1
        reach = (8.25 + .35 * wave) * (1 - .05 * abs(sin(a)))
        x = sin(a) * reach * v * .72
        y = -cos(a) * reach * v * .99
        bowl = 3.05 * sin(pi * min(1, v * .94 + .01)) * (1 - .25 * abs(sin(a)))
        rim = .34 * wave * v ** 2
        z = (bowl if up > 0 else -bowl) + rim + off * (1 if up > 0 else -1)
        return Vector((x, y, z))
    us, vs = [i / n for i in range(n + 1)], [.06, .3, .55, .78, .93, 1.0]
    tilt = Matrix.Rotation(rad(-closed if up > 0 else 0), 4, 'X')
    place = lambda q: tuple(hinge + tilt @ q)
    outer = [[place(p(u, v, .0 if v == 1 else .42)) for u in us] for v in vs]
    inner = [[place(p(u, v, -.1 if v < 1 else -.05)) for u in us] for v in vs]
    look = lambda i, j: "slilL:skin" if i >= 4 else "slilD:shelly" if j % 4 in (0, 3) else "slil:shelly"
    grid(outer, look, 50, inside=up > 0)
    grid(inner, lambda i, j: "slilL:skin" if i > 2 else "sflesh:skin", 60, inside=up < 0)
    grid([inner[-1], outer[-1]], "slilL:skin", 50, inside=up < 0)
    return place, p


def turned():
    """The game wants the mouth of the clam at the back, because DeepController turns the lid there."""
    return at((0, 0, 0), (0, 0, 180))


def giantclam():
    with turned():
        shellskin(-1)
        # the soft cushion inside, with a dent where the game shows the pearl
        for i, (x, y, s) in enumerate(((0, -.4, (2.9, 2.2, .7)), (-1.7, -.9, (1.3, 1.3, .6)), (1.7, -.9, (1.3, 1.3, .6)))):
            kit.ball((x, y, 1.75), s, "sflesh:skin", n=12)
        torus((0, -.8, 2.35), 1.0, .28, "slilL:skin", n=12, k=5)
        kit.cyl((0, 3.95, 2.7), .42, 2.2, "slilD:shelly", (0, 90, 0), .1, 8)
        reef((-4.6, 1.6, 0), (2.6, 2.6, 1.7), 51, n=9)
        reef((4.5, 2.0, 0), (2.4, 2.6, 1.5), 52, n=9, moss=True)
        reef((-3.9, -2.6, 0), (1.9, 1.8, 1.2), 53, n=8)
        barnacles([(-3.6, -3.35, .7, .5, 0, 0), (-4.5, -3.2, .6, .4, 0, 0), (4.3, .6, 1.4, .45, 0, 0)])
        coral((-5.1, -.7, .2), 2.6, VIO, 3, 4, k=4)


def lid():
    with turned():
        place, p = shellskin(1)


def bubblevent():
    for i in range(9):
        a = i * 40 + 12
        x, y = sin(rad(a)) * 2.9, -cos(rad(a)) * 2.9
        s = (2.1, 1.7, 2.3, 1.9)[i % 4]
        reef((x, y, 0), (s, s * .95, 1.5 + .5 * (i % 3)), 60 + i, n=7, moss=i == 2)
    lathe([(2.6, 0), (2.5, 1.5), (2.2, 1.75)], RKD, n=14, angle=30)
    lathe([(2.45, 1.45), (2.55, 1.6), (2.55, 1.95), (2.3, 2.1), (1.75, 2.1), (1.65, 1.9), (1.6, 1.2)], [BRS, BRS, BRS, BRSD, BRS, IRND], n=14, angle=35)
    lathe([(0, .9), (1.65, .9)], "g_cyan", n=14)
    for i in range(9):
        with at(tuple(ringat(2.02, 2.1, (i * 40,))[0]), (-90, 0, 0)):
            stud(0, 0, 0, .16, BRSD)
    for i, (a, m, h) in enumerate(((-118, CORA, 2.9), (152, VIO, 4.2), (118, ORA, 2.6), (-28, PINK, 2.4))):
        x, y, _ = ringat(3.1, 0, (a,))[0]
        coral((x, y, .9), h * .8, m, 3 + i, 3, k=4)


def searock():
    kit.rnd.seed(23)
    shape = S.rough(S.boulder((.2, .3, 4.4), (15.0, 12.8, 14.6), 22, .32, .42), .3, 1.9, 23)
    plain = shape
    shape = S.both(plain, lambda p: (np.hypot(p[:, 0] - .2, (p[:, 1] - .3) * 1.16) - 8.5 + .42 * p[:, 2]) * .85, .5)      # narrower towards the top
    edge = lambda p: p[:, 2] - 9.5 - .7 * np.sin(p[:, 0] * 1.5 + 1) - .6 * np.sin(p[:, 1] * 1.7)
    S.sculpt(lambda p: np.maximum(shape(p), -p[:, 2] - .15), (-8.5, -7.5, -.3), (8.9, 8.1, 13), RK, 520, 70, keep=lambda q: q[2] > -.1,
             tone=lambda q: MOSS if edge(np.array([q], 'f'))[0] > 0 else None, lines=(edge,))
    crag((-4.2, -2.0, 2.6), (7.4, 7.6, 6.6), RKL, 16, 24, .24)
    crag((4.6, -2.3, 2.1), (6.2, 6.4, 5.6), RKD, 15, 25, .2)
    crag((-4.9, -1.9, 5.5), (4.2, 4.4, 1.0), MOSS, 11, 27, .14)
    for t, w, l in ((-22, 3.6, 4.6), (40, 2.8, 3.6), (-88, 3.4, 4.2), (176, 3.6, 4.4)):
        drape(shape, (.2, .3), t, w, 10.0, l, 4, int(w * 10), .36)
    star = S.touch(shape, (2.6, -20, 6.3), (0, 1, 0), 30) or (2.6, -5.15, 6.3)
    with at((star[0], star[1] + .1, star[2]), (74, 0, 16)):
        starfish((0, 0, 0), 2.3, "sora:polyp", (0, 0, 20))
    barnacles([(-3.4, -5.9, 3.6, .8, -8, 6), (-2.3, -5.9, 2.8, .65, 0, 4), (-4.4, -5.7, 2.5, .7, -14, 4), (-5.4, -5.3, 3.6, .55, -24, 6), (5.6, -5.2, 2.2, .6, 20, 0)])


def slabrock(c, size, m, tris, seed, mossy, hole=()):
    """A flat topped block of reef."""
    x, y, z = c
    w, d, h = size
    kit.rnd.seed(seed)
    shape = S.boulder((x, y, z + h / 2 - .6), (w, d, h + 1.2), 13, .25, .92)
    shape = S.both(shape, lambda p: p[:, 2] - (z + h - .25), .3)
    shape = S.rough(shape, .22, 1.5, seed)
    body = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    # the moss ends in soft bays on the flat top
    edge = lambda p: np.minimum(p[:, 2] - (z + h - .8), (p[:, 0] - x) * .25 + (p[:, 1] - y) * .8 + d * .12 + 1.5 * np.sin(p[:, 0] * .95) + .8 * np.sin(p[:, 0] * 2.1 + 1))
    S.sculpt(body, (x - w * .53, y - d * .53, -.3), (x + w * .53, y + d * .53, z + h + .4), m, tris, 70, keep=lambda q: q[2] > -.1,
             tone=lambda q: MOSS if mossy and edge(np.array([q], 'f'))[0] > 0 else None, lines=(edge,) if mossy else ())
    return shape


def reefshelf():
    high = slabrock((-1.2, 1.5, 0), (20.6, 12.4, 10.0), RK, 590, 5, True)
    low = slabrock((5.0, -4.6, 0), (13.0, 6.6, 5.2), RKL, 340, 6, False)
    for x, l, n in ((-8.6, 4.8, 5), (-4.2, 3.6, 5), (.6, 2.8, 4)):
        drape(high, (x, 1.5), 0, 3.4, 9.2, l, n, int(x) % 5 + 2, .36)
    drape(high, (-1.2, 1.0), -90, 4.2, 9.2, 4.0, 4, 8, .36)
    drape(high, (3.0, 1.5), 180, 4.0, 9.2, 3.6, 3, 9, .36)
    drape(low, (8.6, -4.6), 0, 3.2, 4.5, 2.6, 4, 4, .32)
    for i, (x, y, s) in enumerate(((-9.8, -5.2, 3.0), (-6.4, -6.2, 2.4), (11.0, 3.6, 2.8), (-3.6, -6.0, 1.8))):
        reef((x, y, 0), (s, s, s * .8), 80 + i, n=7)
    coral((-8.4, -5.6, 1.6), 3.8, VIO, 3, 5)
    coral((-5.2, -6.3, 1.0), 3.0, ORA, 4, 5)
    coral((9.6, -3.4, 4.8), 2.9, CORA, 5, 5)
    coral((-10.6, -3.6, 1.0), 2.6, VIO, 6, 3)
    barnacles([(1.6, -7.75, 2.6, .7, 0, 0), (2.7, -7.8, 2.0, .55, 0, 0), (-5.6, -4.9, 5.6, .7, 0, 0)])


def whalebones():
    b, bd = "sbone:bone", "sboneD:bone"
    ys = (-7.0, -2.4, 2.4, 7.0)
    for i, y in enumerate(ys):
        for s in SIDES:
            pts = [(s * .9, y * .96, 15.7), (s * 4.6, y, 16.0), (s * 9.6, y, 15.1), (s * 14.0, y, 12.0), (s * 17.2, y, 7.2), (s * 18.2, y, 3.2), (s * 17.3, y, -.3)]
            path = curve(pts, 3)
            n = len(path) - 1
            sweep(path, [.74 + .7 * sin(pi * (.16 + k / n * .8)) for k in range(n + 1)], b, 9, angle=70)
            reef((s * 17.9, y - .9, 0), (3.4, 2.8, 2.2), 90 + i + s, n=9, moss=i in (0, 2))
            reef((s * 16.2, y + 1.0, 0), (1.8, 1.7, 1.1), 95 + i + s, n=8)
            if i in (0, 3):
                strands((s * 11.6, y - .8, 14.2), 2.2, 2.6, 4 + i, n=4, turn=0)
                barnacles([(s * 18.4, y - 1.35, 2.6, .5, 0, 0), (s * 17.7, y - 1.35, 1.9, .42, 0, 0), (s * 18.5, y - 1.3, 1.5, .4, 0, 0)])
    # the spine along the top
    sweep([(0, -8.9, 15.3), (0, -4, 15.75), (0, 0, 15.9), (0, 4, 15.75), (0, 8.9, 15.3)], [.7, .85, .9, .85, .7], bd, 8)
    for i, y in enumerate(between(-8.1, 8.1, 7)):
        z = 15.85 - .0075 * y * y
        k = 1 - .0035 * y * y
        cylb((0, y - .78, z), (0, y + .78, z), 1.35 * k, b, 10, .25)
        with at((0, y, z), (-8, 0, 0)):
            kit.box((0, .1, 1.35 * k), (.75, 1.1, 1.7), b, .22, seg=1)
        for s in SIDES:
            kit.box((s * 1.75 * k, y, z + .25), (1.7, .95, .6), b, .18, (0, s * -14, 0), seg=1)
    strands((-.6, -8.6, 15.0), 1.8, 2.2, 3, n=3)
    coral((-17.9, 4.6, .6), 2.8, PINK, 4, 5)
    coral((18.2, -4.7, .6), 2.6, VIO, 5, 5)
    coral((18.4, 4.8, .4), 2.6, ORA, 6, 4)


MODELS = {"KelpBlock": kelpblock, "CoralFan": coralfan, "CoralTubes": coraltubes, "CoralArch": coralarch, "GiantClam": giantclam, "Lid": lid, "BubbleVent": bubblevent, "SeaRock": searock, "ReefShelf": reefshelf, "WhaleBones": whalebones}
