"""What is stone, sand and ice in the zoo: elephants, cave, mound, ice rock and the walls around the enclosures."""
from zookit import *  # noqa: F403

EL, ELD, ELL, ELM = "zel:zcarve", "zelD:zcarve", "zelL:zcarve", "zelM:zcarve"


def elephant():
    """Sits on its plinth, laughs and holds its trunk up. Carved out of one stone, a little moss on it."""
    for w, d, z, h, m in ((9.0, 8.0, 0, .75, ZSD), (8.5, 7.5, .7, .7, ZSC), (7.6, 6.7, 1.35, .7, ZS)):
        c = 1.3
        pts = [(-w / 2 + c, -d / 2), (w / 2 - c, -d / 2), (w / 2, -d / 2 + c), (w / 2, d / 2 - c), (w / 2 - c, d / 2), (-w / 2 + c, d / 2), (-w / 2, d / 2 - c), (-w / 2, -d / 2 + c)]
        plate(pts, h, m, (0, 0, z), b=.13, seg=1)
    fringe((-3.0, -3.75, 1.42), (.4, -3.75, 1.42), .6, .5, ZM, 5, out=(0, -1, 0))
    fringe((1.6, -3.35, 2.06), (3.0, -3.35, 2.06), .5, .6, ZML, 3, out=(0, -1, 0))
    fringe((4.5, -1.5, .78), (4.5, 2.4, .78), .4, .5, ZM, 4, out=(1, 0, 0))
    fringe((-4.25, 1.9, 1.42), (-4.25, -1.2, 1.42), .4, .5, ZML, 4, out=(-1, 0, 0))
    with at((0, .15, 0)):
        elephant_()


def elephant_():
    torso = S.join(S.ball((0, 1.1, 4.7), (2.35, 2.1, 2.9)), S.ball((0, .9, 3.6), (2.5, 2.2, 1.9)), k=.8)
    hind = [S.join(S.ball((s * 2.15, .5, 3.35), (1.3, 1.75, 1.45)), S.ball((s * 2.35, -1.75, 2.65), (.92, 1.15, .72)), k=.5) for s in SIDES]
    fore = [S.join(S.rod((s * 1.25, -.3, 6.0), (s * 1.05, -1.75, 2.7), 1.05, .82), S.ball((s * 1.05, -1.95, 2.5), (.92, .95, .6)), k=.3) for s in SIDES]
    head = S.join(S.ball((0, -1.0, 8.2), (1.85, 1.75, 1.75)), *(S.ball((s * .75, -.9, 9.35), (.95, 1.0, .75)) for s in SIDES), *(S.ball((s * 1.15, -2.0, 7.55), (.8, .75, .75)) for s in SIDES), k=.55)
    trunk = S.path([(0, -2.1, 8.35), (0, -3.0, 8.5), (0, -3.5, 9.15), (0, -3.55, 10.0), (0, -3.25, 10.85), (0, -2.95, 11.6), (0, -3.05, 12.2), (0, -3.6, 12.42)], [1.1, .95, .86, .78, .7, .62, .56, .52], .5)
    jaw = S.join(S.ball((0, -2.15, 6.4), (1.0, 1.0, .5)), S.ball((0, -2.85, 6.4), (.66, .55, .34)), k=.3)
    ears = [S.join(S.ball((s * 2.85, -.25, 8.5), (1.35, .3, 1.55), (0, s * 14, s * 24)), S.ball((s * 2.65, -.35, 7.3), (.95, .28, 1.1), (0, s * -18, s * 24)), k=.5) for s in SIDES]
    dish = [S.ball((s * 2.95, -1.2, 8.25), (1.05, .85, 1.35), (0, s * 10, s * 24)) for s in SIDES]
    tail = S.path([(0, 3.0, 3.6), (.5, 3.35, 2.8), (1.3, 3.2, 2.4)], [.35, .26, .3], .2)
    mouth = S.join(S.ball((0, -2.6, 7.12), (1.0, .85, .5)), S.ball((0, -3.2, 7.05), (.7, .6, .42)), k=.2)
    shape = S.join(S.join(torso, *hind, k=.35), *fore, k=.3)
    shape = S.join(S.join(shape, head, k=.7), S.cut(S.join(*ears, k=.1), *dish, k=.3), k=.25)
    shape = S.cut(S.join(shape, trunk, jaw, tail, k=.3), mouth, k=.15)
    rings = lambda p: .0 * (trunk(p) < .2) * np.clip((p[:, 2] - 9) / .6, 0, 1)
    cloth = lambda p: np.minimum(np.minimum(p[:, 1] - .7 + .12 * np.cos(p[:, 2] * 5), 7.0 - p[:, 2]), p[:, 2] - 3.9 - .5 * np.abs(np.sin(p[:, 0] * 1.3)) - .25 * np.abs(p[:, 0]))      # the carved blanket
    edge = lambda p: np.minimum(cloth(p), .36 - cloth(p))
    carved = lambda p: shape(p) + rings(p) - .09 * np.clip(cloth(p) / .1 + .5, 0, 1) - .08 * np.clip(edge(p) / .08 + .5, 0, 1)
    moss = up_moss(shape, .93, .22, 1.7, 4, lambda p: -.9 * (p[:, 2] > 10.2) - .9 * (p[:, 1] < -1.6) * (p[:, 2] > 5))
    def tone(m):
        if one(mouth, m) < .03:
            return ELM
        if one(moss, m) > 0:
            return ZM
        if one(edge, m) > 0:
            return ELL
        return ELD if one(cloth, m) > 0 else EL
    S.sculpt(carved, (-4.6, -4.5, 1.9), (4.6, 3.8, 13.1), EL, 2420, 150, tone=tone, lines=(cloth, lambda p: cloth(p) - .36), keep=lambda m: m[2] > 2.02)
    for s in SIDES:
        tusk_ = [(s * 1.0, -2.2, 7.65), (s * 1.2, -3.05, 7.45), (s * 1.25, -3.75, 7.8)]
        sweep(tusk_, [.3, .25, .08], ELL, 6, angle=75)
        sweep([(s * .95, -2.55, 8.72), (s * 1.28, -2.47, 9.08), (s * 1.68, -2.05, 8.68)], [.05, .14, .05], ELM, 4, angle=75)       # eyes shut with laughter
        for k in range(3):
            ico((s * 1.05 + (k - 1) * .48, -2.7 + .1 * abs(k - 1), 2.32), (.26, .12, .26), ELL, 1)
            ico((s * 2.4 + (k - 1) * .48, -2.72 + .12 * abs(k - 1), 2.36), (.26, .12, .26), ELL, 1)



DARK = "zstD:zstone"
SA, SAL, SAD, HOLE = "zsa:zsandy", "zsaL:zsandy", "zsaD:zsandy", "zhole:zsandy"
ICE, ICED, ICEL, ICEC, SNOW = "zice:zicy", "ziceD:zicy", "ziceL:zicy", "zcave:zicy", "zsnow:zsnowy"


def cave():
    """Big rounded rocks on each other, a dry hollow in the middle, 18 wide, with straw on the floor."""
    rnd.seed(41)
    R = [((-11.6, -5.8, 3.2), (6.6, 7.6, 7.6)), ((-11.9, 0.8, 3.6), (6.0, 8.0, 8.6)), ((-11.8, 6.4, 3.4), (6.6, 7.0, 8.4)), ((-10.6, -4.4, 8.4), (7.2, 8.0, 6.0)), ((-10.8, 3.2, 9.0), (7.2, 9.0, 6.4)),
         ((11.6, -5.8, 2.8), (6.4, 7.6, 6.8)), ((11.9, 0.8, 3.8), (6.0, 8.0, 9.0)), ((11.8, 6.4, 3.4), (6.6, 7.0, 8.4)), ((10.9, -5.0, 7.9), (6.6, 8.2, 5.6)), ((10.7, 2.8, 9.2), (7.2, 9.2, 6.0)),
         ((-3.6, -5.0, 12.6), (12.6, 9.4, 5.4)), ((6.4, -4.2, 11.8), (9.4, 9.4, 5.0)), ((-6.2, 3.6, 12.6), (9.0, 8.8, 5.6)), ((1.4, 2.6, 13.9), (9.6, 9.4, 4.9)), ((7.6, 4.6, 12.2), (7.4, 8.4, 5.2)),
         ((-5.4, 6.7, 4.6), (9.6, 6.6, 10.4)), ((4.0, 6.7, 4.8), (11.0, 6.2, 10.8)), ((-2.0, 6.7, 11.0), (10.0, 6.2, 6.6)), ((4.6, 6.7, 11.0), (8.0, 6.2, 5.6))]
    rocks = [S.boulder(c, size, 16, .42, .34, (0, 0, rnd.uniform(-14, 14))) for c, size in R]
    fill = S.join(S.block((0, 6.4, 6.0), (23, 5.4, 12), 1.0), S.block((0, .5, 12.0), (19, 14, 2.6), 1.0), S.block((-11.4, .5, 4.6), (4.6, 15, 9), 1.0), S.block((11.4, .5, 4.6), (4.6, 15, 9), 1.0), k=.2)   # nothing shows between them
    body = S.rough(S.join(*rocks, fill, k=.1), .09, 2.2, 5)
    hollow = S.join(S.block((0, -5.0, 3.4), (18.4, 19.0, 12.6), 1.6), S.ball((0, -4.4, 7.3), (7.8, 9.4, 5.4)), k=.5)
    shape = S.cut(body, hollow, k=.4)
    full = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    moss = up_moss(shape, .86, .5, 3.4, 6, lambda p: -2 * (hollow(p) < .7))
    grow = lambda p: -(hollow(p) - .5)
    tints = [(ZS, ZSB, ZSC, ZS, ZSL)[k % 5] for k in range(len(rocks))]
    def tone(m):
        if one(hollow, m) < .22:
            return DARK
        if one(moss, m) > 0:
            return ZM if m[2] > 10 else ZML
        return tints[int(np.argmin([one(r, m) for r in rocks]))]
    S.sculpt(full, (-15.3, -10.3, -.3), (15.3, 10.3, 16.3), ZS, 5900, 110, tone=tone, lines=(moss,), keep=lambda m: m[2] > -.1)
    for k, (c, size) in enumerate((((-9.9, -8.9, 0), (3.5, 2.3, 2.8)), ((-13.0, -8.6, 0), (2.4, 2.2, 1.9)), ((10.2, -8.9, 0), (3.2, 2.3, 2.3)), ((13.0, -8.6, 0), (2.4, 2.2, 1.6)))):
        stone(c, size, 130, (ZSC, ZS)[k % 2], 10, .3, .5, .05, 20 + k)
    # the bed of straw
    rim = [(8.6 * cos(a) * (1 + .04 * sin(a * 7)), -3.2 + 6.6 * sin(a) * (1 + .05 * cos(a * 5)), .06) for a in (2 * pi * i / 20 for i in range(20))]
    top = [(x * .8, -3.2 + (y + 3.2) * .78, .42 + .1 * sin(i * 2.1)) for i, (x, y, z) in enumerate(rim)]
    grid([rim, top, [(0, -3.2, .3)] * 20], lambda i, j: ("zstraw:zthatch", "zstrawL:zthatch", "zstrawD:zthatch")[(j * 3 + i) % 3], 60, True)
    for k in range(70):
        a, r = k * 2.4, 8.4 * ((k + .5) / 70) ** .5
        p = Vector((r * cos(a), -3.4 + r * .76 * sin(a), .3 if r < 6.4 else .12))
        t = rnd.uniform(0, 360)
        d, e = dirv(t) * rnd.uniform(.5, 1.0), dirv(t + 90) * .07
        h = Z * rnd.uniform(.12, .42)
        skin([((p - d - e, p - d + e, p + d + h), (0, 0, 1))], ("zstrawL:zthatch", "zstraw:zthatch")[k % 2], 30)
    for x, y, n, L in ((-14.0, -8.6, 7, 1.5), (-11.6, -8.7, 7, 1.4), (-7.8, -8.7, 6, 1.1), (8.0, -8.7, 6, 1.1), (12.0, -8.7, 7, 1.5), (13.9, -8.6, 7, 1.5), (-14.3, 2, 6, 1.2), (14.3, 3, 6, 1.2)):
        tuft((x, y, 0), n, L, .2)


def mound():
    """A heap of sand full of holes, flat on top, where five meerkats keep watch."""
    def hill(p):
        r = (np.abs(p[:, 0] / 9.7) ** 2.3 + np.abs(p[:, 1] / 7.7) ** 2.3) ** (1 / 2.3)
        t = np.clip((r - .5) / .5, 0, 1.3)
        return (p[:, 2] - 6.5 * (1 - t ** .92)) * .72
    holes = [((-3.0, -5.6, 4.1), 1.25, (0, -.9, .25)), ((3.9, -6.0, 2.3), 1.35, (.2, -.9, .2)), ((-7.0, -4.4, 1.9), 1.0, (-.5, -.8, .1)), ((6.9, 1.6, 2.6), 1.1, (.95, 0, .2)), ((-1.5, 6.2, 2.7), 1.25, (0, .95, .2))]
    tubes = [S.rod(tuple(Vector(c) + Vector(w) * 2.4), tuple(Vector(c) - Vector(w) * 1.7 - Vector((0, 0, .5))), r, r * .8) for c, r, w in holes]
    rims = [S.rod(tuple(Vector(c) + Vector(w) * .3), tuple(Vector(c) - Vector(w) * .8), r * 1.38) for c, r, w in holes]
    bumpy = S.rough(hill, .22, 2.6, 8)
    flat = lambda p: np.where((p[:, 2] > 5.9) & (np.abs(p[:, 0]) < 6) & (np.abs(p[:, 1]) < 5), hill(p), bumpy(p))
    shape = S.cut(S.join(flat, *rims, k=.7), *tubes, k=.2)
    full = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    deep = [(lambda t, c, w: lambda p: np.maximum(t(p) - .14, (p - np.array(c, 'f')) @ np.array(w, 'f') - .1))(t, c, w) for t, (c, r, w) in zip(tubes, holes)]
    inside = lambda p: np.min([d(p) for d in deep], 0)
    def tone(m):
        return HOLE if one(inside, m) < 0 else SA
    S.sculpt(full, (-10, -8, -.3), (10, 8, 7.2), SA, 2150, 112, tone=tone, lines=(inside,), keep=lambda m: m[2] > -.1)
    rnd.seed(5)
    for x, y, s in ((-8.8, -5.6, 1.0), (1.0, -7.2, 1.3), (8.6, -4.6, 1.1), (-5.4, 6.6, 1.2), (8.0, 5.2, .8)):
        stone((x, y, 0), (s * 1.3, s, s * .85), 44, "zpeb:zstone", 9, .3, .5, .03, int(x * 7) + 90)
    for k in range(9):                                         # pebbles in the slope
        a = 30 + k * 137.5
        p = S.touch(shape, tuple(dirv(a) * rnd.uniform(5.4, 7.6) + Z * 9), (0, 0, -1))
        ico(tuple(p), rnd.uniform(.22, .4), ("zpeb:zstone", SAD)[k % 2], 1)
    for x, y, n, L in ((-8.2, 1.4, 8, 1.8), (-5.2, -6.6, 8, 1.7), (6.0, -6.2, 8, 1.7), (8.3, -2.2, 7, 1.6), (4.4, 6.0, 8, 1.8), (-7.4, 4.6, 7, 1.6), (-5.9, -1.0, 6, 1.4), (5.9, 1.6, 6, 1.4)):
        z = S.touch(shape, (x, y, 9), (0, 0, -1))
        tuft((x, y, (z[2] if z else .1) - .1), n, L, .2)


def ice():
    """Blocks of ice with snow on them, a hollow for the penguins, and a slide on the right."""
    rnd.seed(17)
    R = [((-8.4, 4.2, 4.4), (6.4, 7.6, 9.6)), ((-3.6, 4.6, 5.0), (7.2, 7.0, 11.0)), ((-6.2, 4.4, 9.4), (7.6, 6.4, 5.4)), ((1.6, 4.6, 4.2), (6.6, 7.2, 10.0)), ((6.4, 5.0, 3.8), (6.0, 6.2, 8.8)), ((10.0, 4.4, 2.4), (4.0, 6.4, 6.8)),
         ((-10.4, .8, 2.2), (3.4, 5.4, 6.4)), ((-7.4, .4, 7.8), (4.6, 5.0, 4.0)), ((-2.0, .4, 7.6), (4.8, 4.8, 4.4)), ((-4.4, -1.6, 1.5), (7.0, 5.0, 4.4)), ((.6, -.6, 2.6), (3.4, 4.4, 6.0)), ((4.2, 1.0, 3.2), (5.0, 4.4, 8.0)), ((8.2, 1.0, 1.8), (4.2, 4.2, 5.4)),
         ((-9.6, -4.2, .8), (4.4, 4.4, 3.2)), ((-5.2, -5.9, .4), (4.2, 3.0, 2.2)), ((-.6, -4.3, .6), (3.6, 3.0, 2.6)), ((10.1, -2.2, .9), (3.4, 4.0, 3.6))]
    rocks = [S.boulder(c, size, 11, .3, .52, (0, 0, rnd.uniform(-16, 16))) for c, size in R]
    body = S.rough(S.join(*rocks, S.block((-1, 3.6, 3.4), (20, 6.6, 8), .8), k=.1), .06, 2.0, 3)
    hollow = S.join(S.rod((-4.6, -4.8, 5.6), (-4.6, 3.4, 5.7), 1.9), S.block((-4.6, -.8, 4.75), (3.7, 8.4, 2.4), .4), k=.3)
    chute = S.block((4.1, -4.0, 9.6), (3.8, 9, 4.0), .3)
    shape = S.cut(body, hollow, chute, k=.25)
    full = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    snow = up_moss(shape, .72, .22, 1.6, 9, lambda p: -2 * (hollow(p) < .5) + .1)
    fat = lambda p: full(p) - .2 * np.clip(snow(p) / .15, 0, 1) * (p[:, 2] > .4)        # snow lies thick
    def tone(m):
        if one(hollow, m) < .3:
            return ICEC
        if one(snow, m) > 0:
            return SNOW
        k = int(np.argmin([one(r, m) for r in rocks]))
        return (ICE, ICED, ICEL, ICE)[k % 4]
    S.sculpt(fat, (-12.3, -8.3, -.3), (12.3, 8.3, 12.4), ICE, 3600, 108, tone=tone, lines=(snow,), keep=lambda m: m[2] > -.1)
    xs, ys, zs = -11.6 + 23.2 * (np.arange(40) + .5) / 40, np.arange(-9, 6, .1), 11.6 - .15 * np.arange(66)      # icicles where the snow ends
    many = np.stack(np.meshgrid(xs, ys, zs, indexing="ij"), -1).astype(np.float32)
    solid = (shape(many.reshape(-1, 3)) < 0).reshape(many.shape[:3])
    first = solid.argmax(1)
    for i, x in enumerate(xs):
        hits = [Vector((x, ys[first[i, j]], z)) if solid[i, :, j].any() else None for j, z in enumerate(zs)]
        white = [h is not None and one(snow, h) > 0 for h in hits]
        for j in range(1, len(zs)):
            h = hits[j]
            if white[j - 1] and not white[j] and h and one(hollow, h) > .6 and not (2.0 < x < 7.6 and zs[j] < 8.2):
                L = rnd.uniform(.5, 1.5)
                lathe([(0, -L), (.2, -.1), (.06, .25)], ICEL, tuple(h - Vector((0, .1, 0))), n=4)
    # the slide
    P = curve([(4.1, 1.2, 7.75), (4.1, -1.4, 7.5), (4.5, -3.4, 5.2), (5.0, -4.7, 2.7), (5.5, -5.9, 1.3), (6.1, -7.2, .9)], 3)
    sec = [(-1.75, 1.0), (-1.45, 1.05), (-1.25, .3), (-.6, 0), (.6, 0), (1.25, .3), (1.45, 1.05), (1.75, 1.0), (1.55, -.35), (-1.55, -.35)]
    rows = []
    for i, v in enumerate(P):
        v = Vector(v)
        t = (Vector(P[min(i + 1, len(P) - 1)]) - Vector(P[max(i - 1, 0)])).normalized()
        side = Vector((-t.y, t.x, 0)).normalized() * 1
        up = side.cross(t) * -1
        if up.z < 0:
            up = -up
        rows.append([v + side * a + up * b for a, b in sec])
    for a, b in zip(rows, rows[1:]):
        n = len(sec)
        mid = sum((q for q in a + b), Vector()) / (2 * n) - Z * .1
        for j in range(n):
            q = (a[j], a[(j + 1) % n], b[(j + 1) % n], b[j])
            c = sum(q, Vector()) / 4
            inner = 2 <= j <= 4 or j in (1, 5)
            out = Z + (Vector((0, 0, 0)) if not inner else (mid - c) * .5) if j < 7 else -Z if j == 8 else c - mid
            skin([(q, out)], ("zslideL:zglossy" if j in (0, 6) else "zslide:zglossy"), 50)
    for r, w in ((rows[0], 1), (rows[-1], -1)):
        for part in ((0, 1, 2, 3, 9), (4, 5, 6, 7, 8), (3, 4, 8, 9)):
            skin([([r[j] for j in part], Vector((0, w, 0)))], "zslide:zglossy", 20)
    for v, h in ((P[9], 0), (P[6], 0)):
        box((v[0], v[1] + .2, (v[2] - .4) / 2), (1.6, .7, max(.3, v[2] - .5)), ICED, .1, seg=1)
    pad((5.0, -6.6, 0), 4.0, 1.6, .28, SNOW, n=12)
    pad((-.4, -6.6, 0), 3.4, 1.5, .24, SNOW, n=10)


def wall_(L, seed):
    """An old wall around an enclosure, the same from both sides, its ends flat so that pieces join."""
    rnd.seed(seed)
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            pillows(-L / 2, L / 2, 0, .95, 2.6, 1, (ZSD, ZSB), .12, .2, y=-.7)
            pillows(-L / 2, L / 2, .95, 5.7, 2.2, 4, ZCUT, .14, .22, y=-.6)
    box((0, 0, 2.85), (L - .04, 1.3, 5.7), ZSD, 0, seg=1)
    n = round(L / 2)
    for k in range(n):
        block((-L / 2 + L / n * (k + .5), 0, 6.0), (L / n - .03, 1.95, .7), (ZSL, ZSC, ZSL, ZS)[k % 4], .14, .04, hide=())
    rod((-L / 2, 0, 7.35), (L / 2, 0, 7.35), .09, IR, 4)
    k_ = round(L / 8) * 7
    for k in range(k_):
        x = -L / 2 + L / k_ * (k + .5)
        rod((x, 0, 6.3), (x, 0, 7.55), .075, IR, 3)
        lathe([(.07, 0), (.2, .2), (0, .6)], IRL, (x, 0, 7.45), n=4)


def wall():
    wall_(16, 3)
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            fringe((-6.4, -.95, 6.38), (-3.4, -.95, 6.38), .7, .7, ZM, 5, out=(0, -1, 0))
            ivy([(5.6, -.98, .1), (6.1, -1.0, 2.2), (5.4, -1.0, 4.2), (6.0, -1.02, 6.2)], 6, .7)


def half():
    wall_(8, 9)
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            fringe((.6, -.95, 6.38), (2.8, -.95, 6.38), .7, .6, ZML, 4, out=(0, -1, 0))
            ivy([(-2.9, -.98, .1), (-2.4, -1.0, 2.0), (-3.0, -1.0, 4.0)], 9, .65)


def staff():
    """A way through the wall for the keepers: six wide, under a round arch of stones, the iron door folded against the jamb."""
    rnd.seed(12)
    for s in SIDES:
        for r in range(4):
            block((s * 3.47, 0, .935 + 1.87 * r), (1.02, 1.95 - .1 * (r % 2), 1.85), ZCUT[(r * 3 + (s > 0)) % 4], .12, .03, hide=('bottom',))
    n = 5                                                      # a flat arch: its stones lean towards the middle
    for k in range(n):
        x0, x1 = -4 + 8 * k / n, -4 + 8 * (k + 1) / n
        a, b = (x0 if k == 0 else x0 * .88), (x1 if k == n - 1 else x1 * .88)
        xz([(a + .02, 8.72), (b - .02, 8.72), (x1 - .02, 9.62), (x0 + .02, 9.62)], .92, 1.84, ZSL if k == n // 2 else ZCUT[k % 4], .07)
    for s in SIDES:
        block((s * 3.45, 0, 8.1), (1.1, 1.98, 1.24), ZSC, .12, .02, hide=('bottom',))
    for k in range(4):
        block((-3 + 2 * k, 0, 9.85), (1.97, 1.98, .5), (ZSL, ZSC)[k % 2], .12, .03, hide=())
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            box((0, -1.0, 9.18), (2.9, .12, .7), GP, .04, seg=1)
            text("STAFF", (0, -1.06, 9.18), .62, "zcream:zpaint", depth=.03, fine=1)
            fringe((1.6, -.95, 10.08), (3.7, -.95, 10.08), .7, .6, ZM, 3, out=(0, -1, 0))
    ivy([(-3.7, -1.0, .1), (-3.5, -1.02, 2.6), (-3.75, -1.02, 5.2), (-3.5, -1.02, 7.8)], 6, .55)


MODELS = {"StoneElephant": elephant, "LionCave": cave, "MeerkatMound": mound, "IceRock": ice, "ZooWall": wall, "ZooWallHalf": half, "ZooStaffDoor": staff}
