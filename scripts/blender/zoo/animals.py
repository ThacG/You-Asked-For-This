"""The animals of the zoo: hippo, giraffe, flamingo, meerkat and the lion on his back. Everything that moves is a piece of its own."""
from zookit import *  # noqa: F403

HIP, HIP2, HIP3, HIPD, HIPB = "zhip:zhide", "zhip2:zhide", "zhip3:zhide", "zhipD:zhide", "zhipB:zhide"
MOUTH, MOUTHD, TONGUE, TOOTH = "zmouth:zwet", "zmouthD:zwet", "ztongue:zwet", "ztooth:zglossy"


def above(f):
    """Positive outside of a shape that is negative inside: a clean border between two colours."""
    return lambda p: -f(p)


def raised(shape, *marks, by=.045, wide=.1):
    """Lifts fields of another colour a little out of the skin, so the mesh gets its edges where the colours meet. marks are positive inside."""
    return lambda p: shape(p) - by * sum(np.clip(m(p) / wide + .5, 0, 1) for m in marks)


def line_(pts, r=.04, m=INK_, n=3):
    """A drawn line with pointed ends."""
    P = curve(pts, n)
    k = len(P) - 1
    sweep(P, [r * (.35 + .65 * sin(pi * min(1, max(0, i / k))) ** .5) for i in range(k + 1)], m, 4, angle=80)


def tusk(p, way, r, L, bend=(0, 0, 0)):
    p, w = Vector(p), Vector(way).normalized()
    b = Vector(bend)
    sweep([p - w * r * .6, p + w * L * .35, p + w * L * .75 + b * .6, p + w * L + b], [r, r * .98, r * .7, r * .28], TOOTH, 8, angle=75)


def hippo():
    """Lies with the lower jaw on the ground. Between the cheeks there is room for a person, the upper jaw is HippoJaw."""
    body = S.join(S.ball((0, 3.6, 7.4), (7.1, 7.2, 5.5)), S.ball((0, 7.3, 7.2), (6.4, 4.5, 5.2)), S.ball((0, -.6, 7.3), (6.6, 4.4, 5.3)), k=1.6)
    head = S.join(S.ball((0, -1.6, 9.4), (4.6, 2.6, 3.0)), *(S.ball((s * 3.1, -1.9, 11.6), (1.35, 1.35, 1.2)) for s in SIDES), k=.8)
    cheeks = [S.join(S.ball((s * 5.5, -4.2, 4.0), (1.35, 2.7, 3.5), (18, 0, 0)), S.rod((s * 5.3, -3.6, 3.0), (s * 5.2, -9.0, 1.5), 1.5, 1.15), k=.8) for s in SIDES]
    chin = S.join(S.block((0, -7.6, 1.1), (10.6, 8.6, 2.2), 1.05), S.ball((0, -10.3, 1.35), (4.9, 1.7, 1.35)), k=.7)
    legs = []
    for s in SIDES:
        legs += [S.join(S.rod((s * 4.9, .4, 5), (s * 5.1, .2, 1.3), 2.3, 1.85), S.ball((s * 5.1, -.2, .95), (2.05, 2.2, 1.05)), k=.5),
                 S.join(S.rod((s * 4.4, 8.2, 5), (s * 4.7, 8.5, 1.3), 2.4, 1.9), S.ball((s * 4.7, 8.1, .95), (2.05, 2.2, 1.05)), k=.5)]
    tail = S.rod((0, 11.3, 8.4), (0, 11.7, 6.2), .45, .3)
    mouth = S.join(S.block((0, -7.85, 5.1), (9.7, 7.9, 8.8), .7), S.block((0, -11, 2.95), (5.4, 5, 3.6), .5), k=.5)
    throat = S.block((0, -2.6, 4.2), (10.4, 4.6, 7.6), 1.2)
    solid = S.join(S.join(body, head, throat, k=1.3), S.join(*cheeks, chin, k=.9), *legs, tail, k=.8)
    folds = lambda p: solid(p) + sum(d * np.exp(-((p[:, 1] - y - .04 * (p[:, 2] - 8) ** 2) / .3) ** 2) for y, d in ((.9, .3), (2.1, .26), (3.4, .2), (9.3, .12))) * np.clip((p[:, 2] - 2.5) / 2, 0, 1)
    shape = S.cut(folds, mouth, k=.45)
    whole = lambda p: np.maximum(shape(p), -p[:, 2])
    inner = lambda p: mouth(p) - .42
    low = lambda p: np.where(p[:, 1] < -3.4, 2.7, 2.7 + 1.5 * np.clip((p[:, 1] + 3.4) / 2, 0, 1)) + .35 * np.sin(p[:, 1] * .8) - p[:, 2] - 4.5 * np.max([np.clip(1.5 - np.hypot(np.abs(p[:, 0]) - x, p[:, 1] - y) / 2.6, 0, 1) for x, y in ((5.3, .2), (4.9, 8.4))], axis=0)
    nails = lambda p: 1.15 + .12 * np.sin(p[:, 0] * 3 + p[:, 1] * 2) - p[:, 2]
    def tone(m):
        if one(inner, m) < 0 and m[2] > .5:
            return MOUTHD if m[1] > -4.9 and m[2] > 1.6 else MOUTH
        if m[1] > -2.6 and one(nails, m) > 0 and abs(m[0]) > 2.2:
            return HIP
        h = one(low, m)
        return HIPB if h > 0 else HIP3 if h > -.9 else HIP2 if h > -1.9 else HIP
    S.sculpt(whole, (-8, -12.4, -.05), (8, 12.2, 13.3), HIP, 5600, 128, keep=lambda m: m[2] > .03, tone=tone, lines=(above(inner), low, lambda p: low(p) + .9, lambda p: low(p) + 1.9, nails))
    # tongue, and teeth in the lower jaw
    S.sculpt(S.cut(S.join(S.ball((0, -7.4, .74), (2.9, 3.2, .46)), S.ball((0, -5.2, .78), (2.3, 1.6, .44)), k=.5), S.rod((0, -11, 1.34), (0, -5, 1.4), .2), k=.25), (-3.2, -11, .3), (3.2, -3.4, 1.6), TONGUE, 300, 56, keep=lambda m: m[2] > .7)
    for s in SIDES:
        tusk((s * 4.25, -11.22, 1.9), (s * .1, -.04, 1), .56, 2.1, (s * .1, 0, 0))
        for k in range(3):
            lathe([(.34, -.3), (.36, .15), (.25, .42), (0, .5)], TOOTH, (s * 4.86, -8.9 + k * 1.15, 2.15), n=7, angle=70)
        ico((s * 2.42, -11.0, 1.5), (.34, .26, .5), TOOTH, 1)
    # eyes and ears
    eyes((0, -2.75, 11.85), 3.62, .86, (.75, -1, .2), TOOTH)
    for s in SIDES:
        with at((s * 4.2, .2, 11.1), (-12, s * 34, s * 24)):
            S.sculpt(S.cut(S.ball((0, 0, .9), (.72, .42, 1.05)), S.ball((0, -.5, 1.0), (.45, .42, .72)), k=.1), (-.9, -.6, -.3), (.9, .6, 2), HIP, 150, 30, tone=lambda m: HIPB if m[1] < -.06 and abs(m[0]) < .46 and .35 < m[2] < 1.65 else HIP)
        for x, y in ((5.1, -.2), (4.7, 8.1)):                   # toes
            for k in range(3):
                a = (k - 1) * 34 + s * 14
                q = Vector((s * x, y, .42)) + dirv(a) * 1.98
                ico(tuple(q), (.52, .36, .5), TOOTH, 2, rot=(0, 0, a))
    for k in range(5):
        sweep([(0, 11.65, 6.5), ((k - 2) * .2, 11.9 + .1 * (k % 2), 5.7), ((k - 2) * .16, 11.8, 4.9)], [.2, .22, .04], "zhoof:zhair", 4, angle=75)


def hippojaw():
    """The upper jaw. Its hinge is at y 5.5 on the height 0, it opens upwards by a good 50 degrees."""
    nose = S.join(S.ball((0, -3.0, 2.7), (5.5, 2.7, 2.35)), *(S.ball((s * 3.45, -3.0, 1.5), (2.4, 2.6, 2.7)) for s in SIDES), *(S.ball((s * 1.95, -3.6, 4.5), (1.15, 1.2, .75)) for s in SIDES), k=.9)
    bridge = S.join(S.ball((0, 1.2, 1.5), (4.3, 4.4, 1.9)), S.rod((-3.4, -1, 1.2), (-4.0, 4.6, 1.2), 1.7, 1.2), S.rod((3.4, -1, 1.2), (4.0, 4.6, 1.2), 1.7, 1.2), k=.9)
    palate = S.block((0, 1.2, -2.0), (8.3, 10.6, 4.9), 1.0)
    shape = S.cut(S.join(nose, bridge, k=1.3), palate, *(S.ball((s * 1.95, -4.3, 5.0), (.5, .75, .42), (28, 0, s * 12)) for s in SIDES), k=.35)
    inner = lambda p: palate(p) - .2
    def tone(m):
        if one(inner, m) < 0:
            return MOUTH
        if any(np.linalg.norm((np.array(m) - (s * 1.95, -4.25, 4.95)) / (.62, .85, .5)) < 1 for s in SIDES):
            return HIPD
        h = m[2] - .5 + .048 * m[1]
        return HIPB if h < 0 else HIP3 if h < .9 else HIP2 if h < 1.9 else HIP
    S.sculpt(shape, (-6.4, -6.2, -1.6), (6.4, 5.9, 5.5), HIP, 2300, 96, tone=tone, lines=(above(inner), *((lambda p, e=e: e - .048 * p[:, 1] - p[:, 2]) for e in (.5, 1.4, 2.4))))
    for s in SIDES:
        tusk((s * 2.9, -3.7, .5), (s * .05, -.12, -1), .55, 1.7, (0, .2, 0))
        ico((s * 1.1, -3.9, .2), (.36, .28, .5), TOOTH, 1)
        for k in range(3):
            lathe([(.34, .3), (.36, -.15), (.25, -.42), (0, -.5)], TOOTH, (s * 3.85, -1.9 + k * 1.3, .3), n=7, angle=70)
        for k in range(5):                                    # stubble
            p = Vector((s * (3.0 + .5 * (k % 3)), -5.2 + .35 * (k // 2), 1.0 + .5 * (k % 2)))
            ico(tuple(p), (.09, .09, .09), HIPD, 1)


GI, GIL, GIP = "zgir:zskin", "zgirL:zskin", "zgirP:zskin"


def patches(seeds, gap, calm):
    """Brown fields with light lines between them. calm(p): 0 none at all, 1 full. The function is positive inside a field."""
    P = np.array(seeds, np.float32)

    def f(p):
        d = np.sort(np.linalg.norm(p[:, None] - P[None], axis=2), axis=1)
        wave = .07 * np.sin(p[:, 0] * 5 + p[:, 2] * 3) + .05 * np.sin(p[:, 1] * 6)
        return (d[:, 1] - d[:, 0]) - gap + wave - (1 - calm(p)) * 3
    return f


def spread(shape, lo, hi, far, seed=0, tries=5000):
    """Points on a skin that keep away from each other."""
    g = np.random.default_rng(seed)
    p = g.uniform(lo, hi, (tries, 3)).astype(np.float32)
    p = p[np.abs(shape(p)) < .14]
    out = []
    for q in p:
        if all(np.linalg.norm(q - o) > far for o in out):
            out.append(q)
    return out


def hoof(x, y, r=.62):
    lathe([(r * 1.22, 0), (r * 1.1, .42), (r * .86, .8), (0, .84)], "zhoof:zglossy", (x, y, 0), n=10, angle=50)
    box((x, y - r * 1.05, .3), (.08, r * .7, .62), "zink:zhide", 0, seg=1)


def giraffe():
    """Body and legs, the neck hangs on the shoulder at (0, -5, 13)."""
    barrel = S.join(S.ball((0, .8, 10.1), (2.75, 5.0, 2.75), (9, 0, 0)), S.ball((0, -3.9, 10.9), (2.55, 2.9, 3.0)), S.ball((0, 4.4, 9.9), (2.5, 2.4, 2.5)), S.ball((0, -5.0, 12.2), (2.1, 2.2, 2.0)), k=1.2)
    legs = []
    for s in SIDES:
        legs.append(S.join(S.rod((s * 1.6, -4.3, 9.4), (s * 1.75, -4.7, 5.2), 1.35, .78), S.ball((s * 1.75, -4.75, 5.0), (.86, .9, .95)), S.rod((s * 1.75, -4.7, 5.0), (s * 1.75, -4.5, .8), .66, .6), S.ball((s * 1.75, -4.5, 1.05), (.74, .78, .55)), k=.35))
        legs.append(S.join(S.rod((s * 1.5, 4.9, 9.2), (s * 1.75, 5.9, 5.5), 1.6, .8), S.ball((s * 1.75, 6.0, 5.2), (.82, .95, .95)), S.rod((s * 1.75, 6.0, 5.2), (s * 1.75, 5.3, .8), .68, .6), S.ball((s * 1.75, 5.3, 1.05), (.74, .78, .55)), k=.35))
    tail = S.path([(0, 6.6, 11.0), (0, 7.5, 9.8), (0, 7.6, 7.4)], [.45, .28, .2], .2)
    shape = S.join(S.join(barrel, *legs, k=.8), tail, k=.3)
    seeds = spread(shape, (-3.2, -8, 2), (3.2, 8, 15), 1.55, 4)
    spots = patches(seeds, .36, lambda p: np.clip((p[:, 2] - 4.2) / 1.5, 0, 1) * np.clip((p[:, 2] - 8.1 + 30 * (np.abs(p[:, 0]) > 1.0)) / .6, 0, 1) * (p[:, 1] < 7.1))
    light = lambda p: 4.6 + .3 * np.sin(p[:, 0] * 4) - p[:, 2]
    S.sculpt(raised(shape, spots), (-3.2, -7.6, .55), (3.2, 8, 14.7), GI, 4560, 170, tone=lambda m: GIP if one(spots, m) > 0 else GIL if one(light, m) > 0 or (m[2] < 8 and abs(m[0]) < 1) else GI, lines=(spots, light))
    for s in SIDES:
        hoof(s * 1.75, -4.5), hoof(s * 1.75, 5.3)
    for k in range(9):
        a = k * 40
        sweep([(0, 7.55, 7.9), tuple(Vector((0, 7.6, 6.6)) + dirv(a) * .3), tuple(Vector((0, 7.55, 4.7 + .3 * (k % 3))) + dirv(a) * .2)], [.2, .27, .04], ("zink:zhair", "zhoof:zhair")[k % 2], 4, angle=75, caps=False)


def giraffeneck():
    """Its origin is the shoulder, it reaches straight up. Somebody can sit on the crown."""
    neck = S.path([(0, 0, 0), (0, -.25, 3.5), (0, -.05, 8), (0, .15, 12), (0, .1, 14.4)], [2.0, 1.72, 1.34, 1.08, .98], .5)
    skull = S.join(S.ball((0, -.2, 15.0), (1.3, 1.5, 1.25)), S.ball((0, -1.3, 14.75), (1.08, 1.3, 1.0)), S.rod((0, -1.4, 14.5), (0, -3.2, 13.7), .92, .84), S.ball((0, -3.45, 13.55), (1.08, .88, .84)), *(S.ball((s * .95, -.95, 15.4), (.5, .66, .56)) for s in SIDES), k=.55)
    shape = S.join(neck, skull, k=.6)
    seeds = spread(shape, (-2.1, -2.1, 0), (2.1, 2.1, 15), 1.5, 9)
    spots = patches(seeds, .32, lambda p: np.clip((14.0 - p[:, 2]) / .7, 0, 1))
    pale = S.ball((0, -3.2, 13.35), (1.35, 1.75, 1.05), (-24, 0, 0))
    S.sculpt(raised(shape, spots), (-2.1, -4.5, -2.1), (2.1, 2.3, 16.5), GI, 1860, 170, tone=lambda m: GIL if one(pale, m) < 0 else GIP if one(spots, m) > 0 else GI, lines=(spots, above(pale)))
    eyes((0, -1.5, 15.3), 1.17, .62, (.85, -1, .1), TOOTH)
    line_([(-.95, -3.2, 13.35), (-.6, -4.05, 13.1), (0, -4.3, 13.05), (.6, -4.05, 13.1), (.95, -3.2, 13.35)], .07, "zgirM:zskin", 2)
    for s in SIDES:
        ico((s * .45, -4.18, 13.95), (.17, .12, .13), "zgirM:zskin", 1)
        lathe([(.36, 0), (.28, .5), (.26, .95)], GI, (s * .72, .55, 15.6), (-8, s * 10, 0), n=7, angle=70)
        ico((s * .9, .68, 16.68), (.4, .4, .42), "zhoof:zfur", 2)
        with at((s * 1.02, .3, 15.15), (0, s * 66, s * 16)):
            S.sculpt(S.cut(S.ball((0, 0, 1.0), (.66, .3, 1.1)), S.ball((0, -.34, 1.0), (.42, .28, .82)), k=.08), (-.8, -.5, -.2), (.8, .5, 2.3), GI, 130, 26, tone=lambda m: GIL if m[1] < -.03 and abs(m[0]) < .46 else GI)
    n = 30                                                    # the mane: one stiff comb with a jagged edge
    at_z = lambda z: [float(v) for v in S.touch(shape, (0, 4, z), (0, -1, 0), 6)]
    foot = [at_z(.7 + i * 14.9 / n) for i in range(n + 1)]
    rows = [[(x, y - .25, z) for _, y, z in foot] for x in (-.42,)] + [[(0, y + (.85 if i % 2 else .42) * min(1, .5 + i / 6, .4 + (n - i) / 4), z + (.3 if i % 2 else 0)) for i, (_, y, z) in enumerate(foot)]] + [[(.42, y - .25, z) for _, y, z in foot]]
    skin([((rows[a][i], rows[a + 1][i], rows[a + 1][i + 1], rows[a][i + 1]), Vector((-1 if a == 0 else 1, .4, 0))) for a in (0, 1) for i in range(n)], "zgirM:zhair", 30)


FL, FLL, FLD, FLR, FLR2 = "zfl:jplume", "zflL:jplume", "zflD:jplume", "zflR:zskin", "zflE:jplume"


def plume(p, way, up, L, W, m):
    """A feather with a round end that lies on the one below, with a fold along its middle: 14 triangles."""
    p, way, up = Vector(p), Vector(way).normalized(), Vector(up).normalized()
    s = way.cross(up).normalized()
    up = s.cross(way)
    rows = [(p + way * L * t - up * L * d, s * W * w, up * W * k) for t, w, k, d in ((0, .3, .05, 0), (.45, .5, .2, 0), (.82, .42, .16, .03), (.96, .2, .07, .07))]
    q = [((a - b, a + c, d + f, d - e), up - s * .5) for (a, b, c), (d, e, f) in zip(rows, rows[1:])] + [((a + c, a + b, d + e, d + f), up + s * .5) for (a, b, c), (d, e, f) in zip(rows, rows[1:])]
    skin(q, m, 32)
    skin([(tuple(v for a, b, _ in rows for v in (a - b,)) + tuple(a + b for a, b, _ in rows[::-1]), -up)], m, 25)


def flamingo():
    """Stands on one leg and sleeps."""
    body = S.join(S.ball((0, .35, 4.75), (.84, 1.4, .92), (-16, 0, 0)), S.ball((0, -.45, 4.7), (.74, .85, .8)), S.ball((0, 1.3, 4.85), (.42, .8, .4), (-24, 0, 0)), k=.4)
    wings = S.join(*(S.ball((s * .72, .0, 5.0), (.32, .84, .66), (-24, 0, 0)) for s in SIDES), k=.1)
    line = curve([(0, -.6, 4.6), (0, -1.25, 4.42), (0, -1.68, 4.8), (0, -1.6, 5.4), (0, -1.12, 5.95), (0, -.7, 6.5), (0, -.64, 7.1), (0, -.95, 7.52), (0, -1.4, 7.5)], 3)
    n = len(line) - 1
    neck = S.path(line, [.52 - .285 * min(1, (i / n) * 1.9) for i in range(n + 1)], .08)
    head = S.join(S.ball((0, -1.38, 7.5), (.36, .48, .38)), S.ball((0, -1.66, 7.4), (.27, .3, .29)), k=.14)
    shape = S.join(S.join(S.join(body, wings, k=.12), S.join(neck, head, k=.08), k=.25))
    S.sculpt(shape, (-1.2, -2.3, 3.6), (1.2, 2.3, 8), FL, 1180, 120, tone=lambda m: FLL if one(wings, m) < .04 else FL, lines=(lambda p: .04 - wings(p),))
    bill = [(0, -1.72, 7.4), (0, -1.96, 7.28), (0, -2.14, 7.08), (0, -2.25, 6.84), (0, -2.27, 6.6), (0, -2.16, 6.34)]                     # pale, then black and bent down
    wide = [(cos(2 * pi * i / 8) * .88, sin(2 * pi * i / 8)) for i in range(8)]
    sweep(bill[:3], [.27, .26, .235], "zbeak:zglossy", section=wide, angle=75)
    sweep([tuple(Vector(bill[1]).lerp(Vector(bill[2]), .75))] + bill[2:], [.247, .24, .215, .15, .03], INK_, section=wide, angle=75)
    for s in SIDES:
        line_([(s * .34, -1.66, 7.56), (s * .385, -1.48, 7.47), (s * .345, -1.28, 7.55)], .035, n=2)
        rows = (([(.72, 5.06, 1.75), (.66, 4.8, 1.75), (.52, 4.52, 1.6), (.3, 4.26, 1.35)], .54, (FLD, FLD, FLR2, FLR2), .6), ([(.3, 5.3, 1.6), (.3, 5.02, 1.5), (.18, 4.72, 1.35), (.02, 4.44, 1.15)], .54, (FL, FLD, FL, FLD), .76),
                ([(-.1, 5.4, 1.15), (-.16, 5.14, 1.1), (-.26, 4.86, 1.0), (-.38, 4.58, .85)], .5, (FLL, FL, FLL, FL), .88))
        for r, (ps, w, ms, x) in enumerate(rows):              # the wing: three rows that come out from under each other, the long ones behind
            for i, (y, z, L) in enumerate(ps):
                plume((s * x, y, z), (s * (.16 - .05 * r - .07 * (r == 0)), 1, -.42 - .06 * i), (s, 0, .55 - .3 * i), L, w, ms[i])
    for i, (x, z, L) in enumerate(((0, 5.05, 1.0), (-.24, 4.95, .95), (.24, 4.95, .95))):       # the tail
        plume((x, 1.25, z), (x * .5, 1, -.55), (x * .6, .2, 1), L, .42, (FLD, FL, FL)[i])
    sweep([(.2, .25, 4.1), (.2, .3, 3.4), (.2, .32, 2.2), (.2, .3, .1)], [.32, .14, .105, .11], FLR, 7, angle=75)            # the leg it stands on
    ico((.2, .31, 2.1), (.18, .19, .24), FLR, 1)
    sweep([(-.22, .3, 4.1), (-.22, .75, 3.4), (-.22, 1.35, 2.95)], [.3, .14, .105], FLR, 7, angle=75)          # and the one it does not need
    ico((-.22, 1.38, 2.92), (.17, .18, .18), FLR, 1)
    sweep([(-.22, 1.35, 2.9), (-.2, .3, 2.6), (-.18, -.62, 2.3)], [.105, .1, .095], FLR, 6, angle=75)
    def toes(p, flat):
        p = Vector(p)
        ps = [p + (dirv(a) * .62 if flat else Vector((sin(rad(a)) * .28, .12, -.6 * cos(rad(a))))) for a in (-38, 0, 38)]
        for q in ps:
            sweep([p, p.lerp(q, .6) + (Z * .05 if flat else Vector((0, -.05, 0))), q], [.09, .075, .03], FLR, 4, angle=75)
        for q, r in zip(ps, ps[1:]):
            twoface([tuple(p), tuple(p.lerp(q, .8)), tuple(p.lerp(r, .8))], FLR)
    toes((.2, .28, .09), True), toes((-.18, -.66, 2.28), False)


MK, MKL, MKD, MKE = "zmk:zfur", "zmkL:zfur", "zmkD:zfur", "zmkE:zskin"


def meerkat():
    """Stands upright and looks for hunters."""
    with at((0, 0, 0), (0, 0, 0), 1.06):
        meerkat_()


def meerkat_():
    body = S.join(S.ball((0, .1, 1.35), (.74, .66, 1.05)), S.ball((0, .02, 2.45), (.54, .48, .85)), S.rod((0, 0, 2.9), (0, -.04, 3.6), .4, .36), k=.4)
    legs = [S.join(S.ball((s * .46, -.05, .72), (.36, .5, .62)), S.rod((s * .44, -.1, .2), (s * .47, -.62, .13), .19, .17), k=.18) for s in SIDES]
    arms = [S.path([(s * .42, -.12, 2.95), (s * .6, -.3, 2.3), (s * .3, -.68, 2.02), (s * .17, -.72, 1.72)], [.2, .19, .15, .13], .12) for s in SIDES]
    head = S.join(S.ball((0, -.1, 4.05), (.57, .58, .5)), S.ball((0, -.4, 3.9), (.38, .36, .32)), S.rod((0, -.5, 3.92), (0, -.9, 3.9), .24, .13), k=.2)
    shape = S.join(S.join(body, *legs, k=.25), S.join(*arms, k=.03), head, k=.12)
    belly = S.ball((0, -.62, 2.0), (.42, .5, 1.35))
    face_ = S.join(S.ball((0, -.75, 3.78), (.5, .4, .3)), S.ball((0, -.6, 4.36), (.44, .3, .2)), k=.1)
    mask = S.join(*(S.ball((s * .31, -.56, 4.1), (.25, .3, .2), (0, s * 28, 0)) for s in SIDES), k=.01)
    bars = lambda p: np.minimum(np.sin(p[:, 2] * 8.5 + .5 * np.cos(p[:, 0] * 5)) - .35 - .7 * np.abs(p[:, 0]), np.minimum(p[:, 1] - .15, 3.3 - p[:, 2]) * 3)
    def tone(m):
        if one(mask, m) < 0 and m[1] < -.3:
            return MKE
        if one(face_, m) < 0 or (one(belly, m) < 0 and not (abs(m[0]) < .5 and m[1] < -.58 and m[2] > 1.55 and m[2] < 2.45)):
            return MKL
        return MKD if one(bars, m) > 0 else MK
    S.sculpt(raised(shape, above(mask), above(face_), by=.016, wide=.05), (-.95, -1.15, .0), (.95, .95, 4.7), MK, 1800, 130, tone=tone, lines=(above(mask), above(face_), above(belly), bars), keep=lambda m: m[2] > .03)
    with at((0, 0, 0)):
        eyes((0, -.66, 4.12), .3, .145, (.45, -1, .1))
    ico((0, -1.0, 3.95), (.13, .11, .1), INK_, 2)
    for s in SIDES:
        line_([(0, -.985, 3.775), (s * .07, -.95, 3.73), (s * .15, -.87, 3.74), (s * .21, -.79, 3.79)], .018)
    for s in SIDES:
        with at((s * .55, .06, 4.05), (0, s * 20, s * 30)):
            ico((0, 0, 0), (.13, .2, .2), MKD, 2)
            ico((s * .05, -.07, 0), (.1, .13, .13), MKE, 1)
        for k in range(3):                                    # claws
            sweep([(s * .47 + (k - 1) * .1, -.72, .12), (s * .47 + (k - 1) * .11, -.88, .04)], [.045, .012], MKE, 4)
            sweep([(s * .17 + (k - 1) * .07, -.76, 1.64), (s * .17 + (k - 1) * .075, -.79, 1.5)], [.035, .01], MKE, 4)
    tail = curve([(-.05, .45, .75), (-.1, .78, .36), (-.34, 1.1, .19), (-.72, 1.24, .15), (-1.08, 1.08, .14), (-1.3, .76, .13)], 2)
    sweep(tail[:8], [.3, .27, .24, .21, .19, .175, .16, .15], MK, 8, angle=75, caps=False)
    sweep(tail[7:], [.15, .14, .11, .03], MKE, 8, angle=75)


LI, LIL, LID, MA, MAD, MAL = "zli:zfur", "zliL:zfur", "zliD:zfur", "zma:zhair", "zmaD:zhair", "zmaL:zhair"
PAD = "zpad:zskin"


def paw(c, rot, k=1.):
    """A paw that shows its sole to the front: one large pad and four small ones."""
    with at(c, rot, k):
        S.sculpt(S.join(S.ball((0, .1, 0), (.82, .5, .86)), *(S.ball((x, .0, z), (.3, .36, .32)) for x, z in ((-.55, .55), (-.2, .78), (.2, .78), (.55, .55))), k=.16), (-1.1, -.6, -1), (1.1, .8, 1.2), LI, 230, 40)
        ico((0, -.36, -.14), (.42, .16, .34), PAD, 2)
        for x, z in ((-.52, .44), (-.19, .68), (.19, .68), (.52, .44)):
            ico((x, -.34, z), (.16, .11, .19), PAD, 1)


def sleepinglion():
    """On his back, all four in the air. The head is a piece of its own, in front of the shoulder at (4, -3, 3)."""
    body = S.join(S.ball((-.9, .7, 2.35), (3.1, 2.45, 2.3)), S.ball((2.0, .5, 2.3), (2.5, 2.35, 2.15)), S.ball((-3.3, .8, 1.9), (1.7, 2.2, 1.8)), S.ball((3.6, -.9, 2.3), (1.7, 1.9, 1.8)), k=1.0)
    limbs = [S.path([(2.0, -1.2, 3.1), (1.2, -2.5, 3.5), (.5, -2.3, 4.3)], [.95, .78, .62], .3),
             S.path([(2.4, 1.7, 3.4), (1.9, 2.2, 4.7), (1.2, 1.9, 5.3)], [.95, .74, .6], .3),
             S.path([(-2.9, -.6, 2.2), (-2.5, -2.5, 2.5), (-3.2, -3.0, 3.3)], [1.35, .95, .68], .4),
             S.path([(-3.4, 1.6, 2.5), (-4.2, 1.8, 3.9), (-4.7, 1.5, 4.8)], [1.25, .85, .62], .4)]
    shape = S.join(body, *limbs, k=.55)
    belly = S.ball((-.5, .1, 4.3), (3.4, 2.0, 2.2), (14, 0, 0))
    fair = lambda p: -np.maximum(belly(p), .1 - S.join(*limbs, k=.3)(p))
    S.sculpt(lambda p: np.maximum(raised(shape, above(belly), by=.05, wide=.14)(p), -p[:, 2]), (-6, -4.2, -.05), (5.6, 3.6, 6.6), LI, 2980, 120, keep=lambda m: m[2] > .03,
             tone=lambda m: LIL if one(fair, m) > 0 else LI, lines=(fair,))
    paw((.35, -2.5, 4.6), (20, -16, -14), .82)
    paw((.95, 1.72, 5.6), (-14, -14, 10), .76)
    paw((-3.5, -3.3, 3.75), (-8, -14, -12), 1.0)
    paw((-4.9, 1.2, 5.2), (-10, -18, -16), .95)
    tail = curve([(-4.6, .4, .8), (-5.6, -.6, .42), (-5.5, -2.0, .36), (-4.7, -3.2, .4)], 3)
    sweep(tail, [.5 - .24 * i / (len(tail) - 1) for i in range(len(tail))], LI, 8, angle=75)
    w = Vector((1.0, -.35, .08)).normalized()                 # the tuft: a full brush that ends in a point
    c, u = Vector((-4.8, -3.15, .5)), w.orthogonal().normalized()
    sweep([c + w * t for t in (0, .5, 1.1, 1.7)], [.34, .5, .42, .1], MA, 8, angle=80)
    for k in range(9):
        a = rad(k * 40)
        o = u * cos(a) + w.cross(u) * sin(a)
        sweep([c + o * .2, c + w * .55 + o * .5, c + w * (1.25 + .15 * (k % 2)) + o * .42, c + w * (1.75 + .2 * (k % 3)) + o * .1], [.1, .16, .12, .02], (MA, MAD, MAL)[k % 3], 4, angle=80, caps=False)


def lock(pts, wide, side, m, flat=.42):
    """A strand of hair with a ridge along its back. side: the way it is broad."""
    P = [Vector(p) for p in pts]
    rows = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        s = (Vector(side) - t * t.dot(Vector(side))).normalized()
        u = t.cross(s)
        rows.append([p + s * wide[i], p + u * wide[i] * flat, p - s * wide[i], p - u * wide[i] * flat])
    skin([((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]), (a[j] + a[(j + 1) % 4] - p * 2)) for p, a, b in zip(P, rows, rows[1:]) for j in range(4)], m, 75)


def lionhead():
    """Asleep, with a smile. Looks to the front and a little up, its origin is under the chin."""
    with at((0, -.3, 2.5), (-14, 14, 0), .94):
        core = S.join(S.ball((0, .5, 0), (1.95, 1.3, 1.95)), S.ball((0, 1.4, .1), (1.5, 1.0, 1.5)), k=.4)
        S.sculpt(core, (-2.4, -1.3, -2.4), (2.4, 2.5, 2.4), MAD, 300, 48)
        for n, y, r0, r1, r2, back, w, ms, o in ((20, -.55, 1.12, 1.78, 2.14, .75, .36, (MAL, MA, MAL, MA), 0), (17, .1, 1.3, 2.14, 2.5, 1.15, .4, (MA, MAD, MA, MAL), .5), (13, .9, 1.3, 2.0, 2.15, 1.45, .46, (MAD, MA, MA), .2), (7, 1.7, .5, 1.25, 1.2, .9, .5, (MA, MAD), .4)):
            for i in range(n):                                # locks that are combed back, each with a bent tip
                a = 2 * pi * (i + o) / n
                k = 1 + .06 * sin(i * 2.3)
                q = lambda d, r, yy: (cos(a + d) * r * k, yy, sin(a + d) * r * k)
                lock([q(0, r0, y), q(.1, r1, y + back * .3), q(.24, r2, y + back * .72), q(.42, r2 * .96, y + back)], [w * .9, w * 1.15, w * .9, .04], (-sin(a), 0, cos(a)), ms[i % len(ms)])
        face_ = S.join(S.ball((0, -.55, .0), (1.3, .95, 1.35)), S.ball((0, -1.05, .55), (.85, .6, .5)), S.ball((0, -1.35, .0), (.42, .6, .62)), *(S.ball((s * .4, -1.55, -.42), (.52, .46, .42)) for s in SIDES), S.ball((0, -1.3, -.85), (.5, .42, .34)), k=.22)
        pale = S.join(*(S.ball((s * .42, -1.75, -.45), (.56, .5, .45)) for s in SIDES), S.ball((0, -1.5, -.9), (.55, .5, .4)), k=.1)
        S.sculpt(face_, (-1.5, -2.2, -1.5), (1.5, .0, 1.5), LI, 560, 66, tone=lambda m: LIL if one(pale, m) < 0 else LI, lines=(above(pale),))
        with at((0, -1.9, .06), (20, 0, 0)):                  # a broad nose, pointed below
            loft([[(-.14, .1, -.24), (.14, .1, -.24), (.4, .1, .14), (.3, .1, .24), (-.3, .1, .24), (-.4, .1, .14)], [(-.1, -.14, -.16), (.1, -.14, -.16), (.3, -.14, .1), (.22, -.12, .17), (-.22, -.12, .17), (-.3, -.14, .1)]], "znose:zglossy", 60)
        smile([(0, -2.02, -.12), (0, -2.05, -.36)], .035)
        for s in SIDES:
            line_([(s * .01, -2.03, -.34), (s * .2, -2.06, -.55), (s * .5, -1.95, -.6), (s * .84, -1.58, -.42)], .042, n=2)
            line_([(s * .3, -1.5, .4), (s * .52, -1.49, .27), (s * .78, -1.32, .29), (s * .97, -1.06, .44)], .065, n=2)
            sweep([(s * .3, -1.5, .78), (s * .6, -1.42, .9), (s * .9, -1.15, .8)], [.04, .11, .04], LID, 5, angle=75)
            with at((s * 1.5, -.72, 1.2), (0, s * 46, s * 16)):
                S.sculpt(S.cut(S.ball((0, 0, .25), (.56, .3, .56)), S.ball((0, -.3, .27), (.36, .26, .36)), k=.08), (-.7, -.4, -.4), (.7, .4, .95), LI, 110, 24, tone=lambda m: LID if m[1] < -.03 and np.hypot(m[0], m[2] - .25) < .38 else LI)


MODELS = {"Hippo": hippo, "HippoJaw": hippojaw, "ZooGiraffe": giraffe, "GiraffeNeck": giraffeneck, "ZooFlamingo": flamingo, "ZooMeerkat": meerkat, "SleepingLion": sleepinglion, "LionHead": lionhead}
