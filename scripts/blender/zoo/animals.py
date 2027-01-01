"""The animals of the zoo: hippo, giraffe, flamingo, meerkat and the lion on his back. Everything that moves is a piece of its own."""
from zookit import *  # noqa: F403

HIP, HIPD, HIPB = "zhip:zhide", "zhipD:zhide", "zhipB:zhide"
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
    head = S.join(S.ball((0, -1.6, 9.4), (4.6, 2.6, 3.0)), *(S.ball((s * 3.1, -1.9, 12.3), (1.35, 1.3, 1.25)) for s in SIDES), k=.8)
    cheeks = [S.join(S.ball((s * 5.5, -4.2, 4.0), (1.35, 2.7, 3.5), (18, 0, 0)), S.rod((s * 5.3, -3.6, 3.0), (s * 5.2, -9.0, 1.5), 1.5, 1.15), k=.8) for s in SIDES]
    chin = S.join(S.block((0, -7.6, 1.1), (10.6, 8.6, 2.2), 1.05), S.ball((0, -10.3, 1.35), (4.9, 1.7, 1.35)), k=.7)
    legs = []
    for s in SIDES:
        legs += [S.join(S.rod((s * 4.9, .4, 5), (s * 5.1, .2, 1.3), 2.3, 1.85), S.ball((s * 5.1, -.2, .95), (2.05, 2.2, 1.05)), k=.5),
                 S.join(S.rod((s * 4.4, 8.2, 5), (s * 4.7, 8.5, 1.3), 2.4, 1.9), S.ball((s * 4.7, 8.1, .95), (2.05, 2.2, 1.05)), k=.5)]
    tail = S.rod((0, 11.3, 8.4), (0, 11.7, 6.2), .45, .3)
    mouth = S.join(S.block((0, -8.0, 5.2), (9.5, 7.2, 8.8), 1.2), S.block((0, -11, 3.0), (5.4, 5, 3.4), .6), k=.5)
    throat = S.block((0, -2.6, 4.2), (10.4, 4.6, 7.6), 1.2)
    solid = S.join(S.join(body, head, throat, k=1.3), S.join(*cheeks, chin, k=.9), *legs, tail, k=.8)
    folds = lambda p: solid(p) + .17 * np.exp(-((p[:, 1] - 1.1 - .14 * (p[:, 2] - 8) ** 2 * .3) / .3) ** 2) + .15 * np.exp(-((p[:, 1] - 2.6 - .04 * (p[:, 2] - 8) ** 2) / .3) ** 2)
    shape = S.cut(folds, mouth, k=.45)
    whole = lambda p: np.maximum(shape(p), -p[:, 2])
    inner = lambda p: mouth(p) - .42
    low = lambda p: np.where(p[:, 1] < -3.4, 2.7, 2.7 + 1.5 * np.clip((p[:, 1] + 3.4) / 2, 0, 1)) + .35 * np.sin(p[:, 1] * .8) - p[:, 2]
    nails = lambda p: 1.15 + .12 * np.sin(p[:, 0] * 3 + p[:, 1] * 2) - p[:, 2]
    def tone(m):
        if one(inner, m) < 0 and m[2] > .5:
            return MOUTHD if m[1] > -4.9 and m[2] > 1.6 else MOUTH
        if m[1] > -2.6 and one(nails, m) > 0 and abs(m[0]) > 2.2:
            return HIPD
        return HIPB if one(low, m) > 0 else HIP
    S.sculpt(whole, (-8, -12.4, -.05), (8, 12.2, 13.3), HIP, 5600, 128, keep=lambda m: m[2] > .03, tone=tone, lines=(above(inner), low, nails))
    # tongue, and teeth in the lower jaw
    S.sculpt(S.cut(S.join(S.ball((0, -7.4, .85), (2.9, 3.2, .5)), S.ball((0, -5.2, 1.0), (2.3, 1.6, .6)), k=.5), S.rod((0, -11, 1.62), (0, -5, 1.75), .2), k=.25), (-3.2, -11, .3), (3.2, -3.4, 2), TONGUE, 300, 56, keep=lambda m: m[2] > .75)
    for s in SIDES:
        tusk((s * 3.9, -10.6, 2.2), (s * .12, -.1, 1), .58, 1.9, (s * .1, .25, 0))
        for k in range(3):
            lathe([(.34, -.3), (.36, .15), (.25, .42), (0, .5)], TOOTH, (s * 4.72, -8.9 + k * 1.15, 2.15), n=7, angle=70)
        ico((s * 1.5, -10.95, 1.5), (.34, .26, .5), TOOTH, 1)
    # eyes and ears
    eyes((0, -2.95, 12.55), 3.4, .7, (.55, -1, .15), "ziris:zglossy")
    for s in SIDES:
        with at((s * 3.35, -2.35, 12.95), (16, s * 8, s * 20)):
            lathe([(1.05, -.1), (1.02, .2), (.72, .5), (0, .64)], HIP, n=12, angle=80)
        with at((s * 4.3, .3, 11.9), (-12, s * 38, s * 24)):
            S.sculpt(S.cut(S.ball((0, 0, .9), (.72, .42, 1.05)), S.ball((0, -.5, 1.0), (.45, .42, .72)), k=.1), (-.9, -.6, -.3), (.9, .6, 2), HIP, 150, 30, tone=lambda m: HIPB if m[1] < -.06 and abs(m[0]) < .46 and .35 < m[2] < 1.65 else HIP)
        for x, y in ((5.1, -.2), (4.7, 8.1)):                   # toes
            for k in range(3):
                a = (k - 1) * 34 + s * 14
                q = Vector((s * x, y, .42)) + dirv(a) * 1.98
                ico(tuple(q), (.42, .34, .42), TOOTH, 1, rot=(0, 0, a))
    for k in range(4):
        sweep([(0, 11.7, 6.4), ((k - 1.5) * .22, 11.85 + .1 * (k % 2), 5.5)], [.1, .03], "zink:zfur", 3)


def hippojaw():
    """The upper jaw. Its hinge is at y 5.5 on the height 0, it opens upwards by a good 50 degrees."""
    nose = S.join(S.ball((0, -3.0, 2.7), (5.5, 2.7, 2.35)), *(S.ball((s * 3.6, -3.0, 1.5), (2.45, 2.6, 2.7)) for s in SIDES), *(S.ball((s * 1.95, -3.6, 4.5), (1.15, 1.2, .75)) for s in SIDES), k=.9)
    bridge = S.join(S.ball((0, 1.2, 1.5), (4.3, 4.4, 1.9)), S.rod((-3.4, -1, 1.2), (-4.0, 4.6, 1.2), 1.7, 1.2), S.rod((3.4, -1, 1.2), (4.0, 4.6, 1.2), 1.7, 1.2), k=.9)
    palate = S.block((0, 1.2, -2.0), (8.3, 10.6, 4.9), 1.0)
    shape = S.cut(S.join(nose, bridge, k=1.3), palate, *(S.ball((s * 1.95, -4.3, 5.0), (.5, .75, .42), (28, 0, s * 12)) for s in SIDES), k=.35)
    inner = lambda p: palate(p) - .2
    def tone(m):
        if one(inner, m) < 0:
            return MOUTH
        if any(np.linalg.norm((np.array(m) - (s * 1.95, -4.25, 4.95)) / (.62, .85, .5)) < 1 for s in SIDES):
            return HIPD
        return HIPB if m[2] < .5 - .12 * m[1] * .4 else HIP
    S.sculpt(shape, (-6.4, -6.2, -1.6), (6.4, 5.9, 5.5), HIP, 2300, 96, tone=tone, lines=(above(inner), lambda p: .5 - .048 * p[:, 1] - p[:, 2]))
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
    S.sculpt(raised(shape, spots), (-3.2, -7.6, .55), (3.2, 8, 14.7), GI, 6900, 190, tone=lambda m: GIP if one(spots, m) > 0 else GIL if one(light, m) > 0 or (m[2] < 8 and abs(m[0]) < 1) else GI, lines=(spots, light))
    for s in SIDES:
        hoof(s * 1.75, -4.5), hoof(s * 1.75, 5.3)
    for k in range(9):
        a = k * 40
        sweep([(0, 7.6, 7.8), tuple(Vector((0, 7.65, 6.7)) + dirv(a) * .36), tuple(Vector((0, 7.7, 5.1 + .25 * (k % 3))) + dirv(a) * .12)], [.16, .2, .03], ("zink:zhair", "zhoof:zhair")[k % 2], 4, angle=70)


def giraffeneck():
    """Its origin is the shoulder, it reaches straight up. Somebody can sit on the crown."""
    neck = S.path([(0, 0, 0), (0, -.25, 3.5), (0, -.05, 8), (0, .15, 12), (0, .1, 14.4)], [2.0, 1.72, 1.34, 1.08, .98], .5)
    skull = S.join(S.ball((0, -.25, 15.0), (1.25, 1.5, 1.22)), S.ball((0, -1.3, 14.75), (1.0, 1.3, .95)), S.rod((0, -1.4, 14.5), (0, -3.35, 13.55), .86, .74), S.ball((0, -3.6, 13.45), (.98, .78, .74)), *(S.ball((s * .95, -.95, 15.35), (.42, .6, .5)) for s in SIDES), k=.55)
    shape = S.cut(S.join(neck, skull, k=.6), *(S.ball((s * .42, -4.28, 13.72), (.16, .2, .13)) for s in SIDES), k=.08)
    seeds = spread(shape, (-2.1, -2.1, 0), (2.1, 2.1, 15), 1.42, 9)
    spots = patches(seeds, .3, lambda p: np.clip((14.0 - p[:, 2]) / .7, 0, 1))
    pale = S.ball((0, -3.3, 13.25), (1.3, 1.6, 1.0), (-24, 0, 0))
    def tone(m):
        if one(pale, m) < 0:
            return "zgirM:zskin" if m[1] < -4.05 and 13.55 < m[2] < 13.95 and .25 < abs(m[0]) < .6 else GIL
        return GIP if one(spots, m) > 0 else GI
    S.sculpt(raised(shape, spots), (-2.1, -4.7, -2.1), (2.1, 2.3, 16.5), GI, 3800, 210, tone=tone, lines=(spots, above(pale)))
    eyes((0, -1.32, 15.3), 1.16, .46, (.8, -1, .12), None, None)
    line_([(-.82, -3.55, 13.2), (-.5, -4.16, 13.05), (0, -4.38, 13.0), (.5, -4.16, 13.05), (.82, -3.55, 13.2)], .05, "zgirM:zskin")
    for s in SIDES:
        sweep([(s * .8 + s * .1 * k, -1.72 + .22 * k, 15.72 + .1 * (1 - abs(k - 1))) for k in range(3)], [.05, .1, .05], "zhoof:zskin", 4)        # lashes
        lathe([(.3, 0), (.24, .5), (.22, .95)], GI, (s * .72, .55, 15.75), (-8, s * 10, 0), n=8, angle=70)
        ico((s * .9, .68, 16.85), (.34, .34, .38), "zhoof:zfur", 2)
        with at((s * 1.15, .25, 15.2), (0, s * 72, s * 14)):
            S.sculpt(S.cut(S.ball((0, 0, 1.05), (.52, .26, 1.15)), S.ball((0, -.3, 1.05), (.3, .24, .8)), k=.08), (-.7, -.5, -.2), (.7, .5, 2.3), GI, 120, 30, tone=lambda m: GIL if m[1] < -.03 and abs(m[0]) < .36 else GI)
    for k in range(17):                                       # mane: one lock above the other
        z = .9 + k * .92
        y = [1.9, 1.68, 1.45, 1.3, 1.2][min(4, int(z / 3.2))] - (.0 if z < 14 else .1)
        with at((0, y - .32, z), (-rnd.uniform(28, 38), rnd.uniform(-4, 4), 0)):
            loft([[(-.17, -.1, 0), (.17, -.1, 0), (.17, .2, 0), (-.17, .2, 0)], [(-.15, .0, .7), (.15, .0, .7), (.13, .42, .7), (-.13, .42, .7)], [(-.04, .1, 1.3), (.04, .1, 1.3), (.04, .28, 1.35), (-.04, .28, 1.35)]], "zgirM:zhair", 50)


FL, FLL, FLD, FLR = "zfl:jplume", "zflL:jplume", "zflD:jplume", "zflR:zskin"


def plume(p, way, up, L, W, m):
    """A feather with a rounded point that lies on the one below: 10 triangles."""
    p, way, up = Vector(p), Vector(way).normalized(), Vector(up).normalized()
    s = way.cross(up).normalized()
    a, b, c = p + way * L * .5, p + way * L * .84 - up * L * .02, p + way * L - up * L * .08
    r = lambda q, k: q + up * W * k
    q = [((p - s * W * .32, r(p, .1), r(a, .2), a - s * W * .5), up - s * .5), ((r(p, .1), p + s * W * .32, a + s * W * .5, r(a, .2)), up + s * .5),
         ((a - s * W * .5, r(a, .2), r(b, .12), b - s * W * .3), up - s * .5), ((r(a, .2), a + s * W * .5, b + s * W * .3, r(b, .12)), up + s * .5), ((b - s * W * .3, r(b, .12), c), up), ((r(b, .12), b + s * W * .3, c), up)]
    skin(q, m, 32)
    skin([((a - s * W * .5, a + s * W * .5, b + s * W * .3, c, b - s * W * .3), -up)], m, 25)


def flamingo():
    """Stands on one leg and sleeps."""
    body = S.join(S.ball((0, .35, 4.75), (.86, 1.4, .92), (-16, 0, 0)), S.ball((0, -.45, 4.7), (.74, .85, .8)), S.ball((0, 1.35, 5.0), (.45, .75, .4), (-10, 0, 0)), k=.4)
    line = curve([(0, -.6, 4.6), (0, -1.25, 4.42), (0, -1.68, 4.8), (0, -1.6, 5.4), (0, -1.12, 5.95), (0, -.7, 6.5), (0, -.64, 7.1), (0, -.95, 7.52), (0, -1.4, 7.5)], 3)
    n = len(line) - 1
    neck = S.path(line, [.5 - .285 * min(1, (i / n) * 1.9) for i in range(n + 1)], .08)
    head = S.join(S.ball((0, -1.42, 7.5), (.34, .47, .36)), S.rod((0, -1.68, 7.42), (0, -1.98, 7.24), .26, .19), k=.14)
    S.sculpt(S.join(body, S.join(neck, head, k=.08), k=.25), (-1.1, -2.3, 3.6), (1.1, 2.2, 8), FL, 1150, 120, tone=lambda m: FLL if m[2] < 4.3 and m[1] > -.9 else FL)
    loft([[(.212 * cos(a) * k, -1.86 + .0 * k - o, 7.35 - o * .72 + .205 * sin(a) * k) for a in [2 * pi * i / 9 for i in range(9)]] for o, k in ((-.07, 1.14), (.1, 1.08), (.25, .99))], "zbeak:zglossy", 75)     # the bill: white, then black and bent down
    sweep([(0, -2.06, 7.2), (0, -2.25, 6.98), (0, -2.26, 6.7), (0, -2.12, 6.42)], [.205, .185, .13, .02], INK_, 8, angle=75)
    for s in SIDES:
        line_([(s * .32, -1.68, 7.58), (s * .355, -1.53, 7.5), (s * .325, -1.36, 7.56)], .03)
        rows = (([(.5, 4.62, 1.75), (.28, 4.38, 1.55), (.05, 4.2, 1.3)], .5, (FLD, FLD, FL), .86), ([(.25, 5.05, 1.7), (-.05, 4.8, 1.5), (-.3, 4.55, 1.3), (-.5, 4.34, 1.05)], .5, (FL, FL, FLD, FL), .9),
                ([(-.05, 5.36, 1.45), (-.4, 5.14, 1.25), (-.62, 4.9, 1.05), (-.78, 4.66, .85)], .48, (FL, FLL, FL, FLL), .93), ([(-.42, 5.46, .95), (-.72, 5.26, .8), (-.9, 5.0, .7)], .46, (FLL, FLL, FLL), .94))
        for r, (ps, w, ms, x) in enumerate(rows):              # the wing: four rows that hang over each other, long ones behind
            for i, (y, z, L) in enumerate(ps):
                round_ = max(.25, 1 - ((z - 4.72) / 1.02) ** 2) ** .5
                up = Vector((s * 1.0, 0, (z - 4.6) * .9))
                plume((s * (x * .88 * round_ + .05 + .05 * r), y, z), (-s * .12, 1, -.2 + .05 * i), up, L, w, ms[i])
    for i, (x, y, z, L) in enumerate(((-.3, -.1, 5.5, 1.3), (.3, -.1, 5.5, 1.3), (0, -.35, 5.58, 1.2))):    # and its back
        plume((x, y, z), (x * .1, 1, -.2), (x, 0, 1), L, .55, (FL, FL, FLL)[i])
    for i, (x, z, L) in enumerate(((0, 5.16, 1.15), (-.22, 5.06, 1.1), (.22, 5.06, 1.1))):
        plume((x, 1.1, z), (x * .5, 1, -.3), (x * .6, 0, 1), L, .42, (FLD, FL, FL)[i])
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
    def tone(m):
        if one(mask, m) < 0 and m[1] < -.3:
            return MKE
        if one(face_, m) < 0 or (one(belly, m) < 0 and not (abs(m[0]) < .5 and m[1] < -.58 and m[2] > 1.55 and m[2] < 2.45)):
            return MKL
        return MKD if m[1] > .32 and m[2] < 3.4 and sin(m[2] * 7.5) > .45 else MK
    S.sculpt(raised(shape, above(mask), above(face_), by=.016, wide=.05), (-.95, -1.15, .0), (.95, .95, 4.7), MK, 1800, 130, tone=tone, lines=(above(mask), above(face_), above(belly)), keep=lambda m: m[2] > .03)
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
    sweep([(0, .55, .5), (.1, 1.0, .2), (.35, 1.45, .13), (.75, 1.72, .12)], [.22, .17, .13, .09], MK, 7, angle=75)
    sweep([(.72, 1.7, .12), (1.0, 1.78, .11), (1.2, 1.78, .1)], [.095, .09, .02], MKE, 7, angle=75)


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
             S.path([(2.4, 1.7, 3.4), (1.9, 2.2, 5.0), (1.2, 1.9, 5.75)], [.95, .74, .6], .3),
             S.path([(-2.9, -.6, 2.2), (-2.5, -2.5, 2.5), (-3.2, -3.0, 3.3)], [1.35, .95, .68], .4),
             S.path([(-3.4, 1.6, 2.5), (-4.3, 1.8, 4.2), (-4.9, 1.5, 5.3)], [1.25, .85, .62], .4)]
    shape = S.join(body, *limbs, k=.55)
    belly = S.ball((-.5, .1, 4.3), (3.4, 2.0, 2.2), (14, 0, 0))
    S.sculpt(lambda p: np.maximum(raised(shape, above(belly), by=.05, wide=.14)(p), -p[:, 2]), (-6, -4.2, -.05), (5.6, 3.6, 6.6), LI, 3700, 120, keep=lambda m: m[2] > .03,
             tone=lambda m: LIL if one(belly, m) < 0 and one(body, m) < .12 else LI, lines=(above(belly),))
    paw((.35, -2.5, 4.75), (20, -16, -14), .82)
    paw((.95, 1.72, 6.1), (-14, -14, 10), .76)
    paw((-3.5, -3.3, 3.75), (-8, -14, -12), 1.0)
    paw((-5.1, 1.2, 5.75), (-10, -18, -16), .95)
    tail = curve([(-4.6, .4, .8), (-5.6, -.6, .42), (-5.5, -2.0, .36), (-4.7, -3.2, .4)], 3)
    sweep(tail, [.5 - .24 * i / (len(tail) - 1) for i in range(len(tail))], LI, 8, angle=75)
    c = Vector((-4.5, -3.45, .5))
    for k in range(10):
        a = k * 36
        w = Vector((1.0, -.35, .05)).normalized()
        u = w.orthogonal().normalized()
        o = (u * cos(rad(a)) + w.cross(u) * sin(rad(a))) * .3
        tip = c + w * (1.35 + .2 * (k % 2)) + o * .3
        sweep([c - w * .3 + o * .3, c + w * .5 + o * 1.25, tip], [.14, .22, .03], (MA, MAD)[k % 2], 4, angle=75)


def lionhead():
    """Asleep, with a smile. Looks to the front and a little up, its origin is under the chin."""
    with at((0, .1, 2.55), (-14, 14, 0)):
        core = S.join(S.ball((0, .5, 0), (1.95, 1.45, 1.95)), S.ball((0, 1.5, .1), (1.5, 1.0, 1.5)), k=.4)
        locks = [S.path([(cos(a) * .95, -.2, sin(a) * .95), (cos(a + .1) * 1.5, -.62, sin(a + .1) * 1.5), (cos(a + .34) * 1.98, -.3, sin(a + .34) * 1.98)], [.36, .36, .1], .1) for a in [2 * pi * i / 13 for i in range(13)]]
        S.sculpt(S.join(core, S.join(*locks, k=.06), k=.16), (-2.4, -1.3, -2.4), (2.4, 2.5, 2.4), MA, 1050, 90, tone=lambda m: MAL if m[1] < -.3 else MA)
        for n, y, r0, r1, r2, back, w, ms, o in ((15, .1, 1.35, 2.15, 2.6, .25, .44, (MA, MAL, MA), 0), (13, .85, 1.35, 2.1, 2.5, 1.0, .46, (MA, MAD, MA), .5), (10, 1.6, 1.0, 1.55, 1.75, 1.3, .46, (MAD, MA), .2)):
            for i in range(n):                                # locks that sweep back, each with a bent tip
                a = 2 * pi * (i + o) / n
                k = 1 + .07 * sin(i * 2.3)
                q = lambda d, r, yy: (cos(a + d) * r * k, yy, sin(a + d) * r * k)
                sweep([q(0, r0, y - .2), q(.07, (r0 + r1) / 2 + .1, y + back * .15), q(.2, r1, y + back * .5), q(.46, r2 * .97, y + back)], [w * 1.1, w * 1.25, w * .95, .1], ms[i % len(ms)], 5, angle=75, caps=False)
        face_ = S.join(S.ball((0, -.55, .0), (1.3, .95, 1.35)), S.ball((0, -1.05, .55), (.85, .6, .5)), S.ball((0, -1.35, .0), (.42, .6, .62)), *(S.ball((s * .4, -1.55, -.42), (.52, .46, .42)) for s in SIDES), S.ball((0, -1.3, -.85), (.5, .42, .34)), k=.22)
        pale = S.join(*(S.ball((s * .42, -1.75, -.45), (.56, .5, .45)) for s in SIDES), S.ball((0, -1.5, -.9), (.55, .5, .4)), k=.1)
        S.sculpt(face_, (-1.5, -2.2, -1.5), (1.5, .3, 1.5), LI, 620, 66, tone=lambda m: LIL if one(pale, m) < 0 else LI, lines=(above(pale),))
        ico((0, -1.93, .02), (.33, .2, .22), "znose:zglossy", 2)
        smile([(0, -2.02, -.12), (0, -2.05, -.36)], .03)
        for s in SIDES:
            line_([(s * .01, -2.03, -.34), (s * .2, -2.06, -.55), (s * .5, -1.95, -.6), (s * .84, -1.58, -.42)], .036)
            line_([(s * .3, -1.5, .4), (s * .52, -1.49, .27), (s * .78, -1.32, .29), (s * .97, -1.06, .44)], .06)
            sweep([(s * .3, -1.5, .78), (s * .6, -1.42, .88), (s * .9, -1.15, .78)], [.04, .1, .04], LID, 5, angle=75)
            for k in range(3):
                ico((s * (.42 + .14 * (k % 2)), -2.0 + .05 * (k % 2), -.34 - .1 * k), (.035, .03, .035), "znose:zskin", 1)
            with at((s * 1.45, -.55, 1.15), (0, s * 46, s * 16)):
                S.sculpt(S.cut(S.ball((0, 0, .2), (.5, .3, .5)), S.ball((0, -.3, .22), (.32, .26, .32)), k=.08), (-.6, -.4, -.4), (.6, .4, .8), LI, 110, 24, tone=lambda m: LID if m[1] < -.03 and np.hypot(m[0], m[2] - .2) < .34 else LI)


MODELS = {"Hippo": hippo, "HippoJaw": hippojaw, "ZooGiraffe": giraffe, "GiraffeNeck": giraffeneck, "ZooFlamingo": flamingo, "ZooMeerkat": meerkat, "SleepingLion": sleepinglion, "LionHead": lionhead}
