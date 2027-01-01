"""Plants: the snapping plant with its two jaws, banana plant, giant round leaves, fern rock with an orchid."""
from junglekit import *  # noqa: F403

PINK, PINKD, LIME, LIMED = "jpink:jskin", "jpinkD:jskin", "jlime:jskin", "jlimeD:jskin"
GUM, GUMD, TOOTH = "jgum:jsmooth", "jgumD:jsmooth", "jtooth:jsmooth"
RED_BACK = "jlfR:jwaxy"
RX, RY, RZ = 3.6, 3.3, 2.95                                    # half the ball of the mouth


def snapplant():
    """Leaves and the cup the head sits in. The jaws are parts of their own."""
    lathe([(1.5, 0), (1.15, .5), (1.2, 1.3), (1.9, 2.0), (2.5, 2.75)], [LFD, LFD, LF, LFL], (0, -.2, 0), n=10, angle=60)
    for i in range(9):                                        # thick leaves that arch over to the ground
        a = i * 40 + rnd.uniform(-6, 6)
        k = .9 if i % 2 else 1.06
        p = dirv(a) * 1.0 + Z * .5
        leaf(tuple(p), a, 66 if i % 2 else 50, 6.4 * k, 2.9 * k, (LF, LFL, LFD)[i % 3] if i % 4 != 3 else "jlfR:jwaxy", 152 if i % 2 else 128, 7, .3, .46, RED_BACK, angle=27)
    for i in range(6):
        a = 20 + i * 60
        rosette(tuple(dirv(a) * 2.9), 5, 1.5, .62, (LFD, LF), (24, 52), (40, 70))
    for a, r in ((8, 3.0), (130, 3.4), (-100, 3.2), (70, 3.2)):
        pad(tuple(dirv(a) * r), 1.5, 1.2, .3, MOD, n=9)


def jaw(low):
    """Half the ball, its origin in the hinge at the back. The stripes run from the lip to the crown and get narrow on the way."""
    n, cy = 26, -RY + .15
    lat = [1.5, 14, 30, 48, 66, 80]
    def angle(j, f):
        k = f / 90
        wide = 4.6 * sin(pi * min(1, k * 1.15)) * (1 if j % 4 < 2 else -1) * (1 if j % 2 else -1)
        return j * 360 / n + wide + 26 * k + 4 * sin(f * .09 + j // 2 * 2.1)
    def at_(j, f, s=1.):
        a, k = rad(angle(j % n, f) + (360 if j >= n else 0)), cos(rad(f))
        return (RX * s * k * sin(a), cy - RY * s * k * cos(a) * (1 + .15 * max(0, cos(a)) ** 3), RZ * s * sin(rad(f)) + .04)
    rows = [[at_(j, f) for j in range(n)] for f in lat]
    rows.append([(0 + .02 * sin(rad(j * 360 / n)), cy - .02 * cos(rad(j * 360 / n)), RZ + .04) for j in range(n)])
    with at((0, 0, 0), (0, 0, 0), (1, 1, -1 if low else 1)):
        grid(rows, lambda i, j: PINK if j % 4 in (1, 2) else LIME, 60, True)
        edge = [[at_(j, 1.5) for j in range(n)], [at_(j, -.6, .95) for j in range(n)], [at_(j, -.6, .87) for j in range(n)], [at_(j, 6, .83) for j in range(n)]]
        grid(edge, lambda i, j: LIMED if i < 2 else GUM, 70, True, inside=True)
        deep = .62 if low else .8
        mouth = [[(RX * k * sin(a), cy - RY * k * cos(a), RZ * z) for a in (2 * pi * j / n for j in range(n))] for k, z in ((.83, .1), (.74, .42 * deep), (.45, .78 * deep), (.02, .9 * deep))]
        mouth[0] = [at_(j, 6, .83) for j in range(n)]
        grid(mouth, lambda i, j: GUM if i == 0 else GUMD, 70, True, inside=True)
        for i in range(9):                                    # soft round teeth that fit between those of the other jaw
            a = (i - 4) * 27 + (9 if low else -4)
            r = .905
            s = 1.12 - .07 * abs(i - 4)
            with at((RX * r * sin(rad(a)), cy - RY * r * cos(rad(a)), .05), (180 + rnd.uniform(-5, 5), rnd.uniform(-5, 5), 0)):
                lathe([(.28 * s, 0), (.25 * s, .42 * s), (.15 * s, .82 * s), (0, .98 * s)], TOOTH, n=6, angle=75)
        if low:
            with at((0, cy - .5, 1.15), (-4, 0, 0)):
                ico((0, 0, 0), (1.5, 2.25, .62), "jtongue:jsmooth", 2)
            sweep([(0, cy + 1.2, .62), (0, cy - .4, .52), (0, cy - 2.2, .68)], [.06, .12, .05], GUM, 4)


def bananaleaf(p, a, pitch, L, W, bend, m):
    """A long leaf torn into flaps by the wind, with a light rib."""
    way, side = dirv(a), dirv(a + 90)
    n = 6
    c, line, ups = Vector(p), [], []
    for i in range(n + 1):
        if i:
            b = rad(pitch - bend * (i - .5) / n)
            c = c + (way * cos(b) + Z * sin(b)) * (L * (.2 if i == 1 else .16) )
        b = rad(pitch - bend * i / n)
        line.append(c.copy()), ups.append(Z * cos(b) - way * sin(b))
    wide = [.16, .74, 1, .98, .84, .55, 0]
    top = []
    for i in range(1, n):
        for s in SIDES:
            f = lambda j, k: line[j] + side * s * W / 2 * k - ups[j] * W * .2 * k ** 1.4
            g = .05 if i < n - 1 else .3
            o0, o1 = f(i, wide[i] * rnd.uniform(.9, 1.06)), f(i + 1, max(.06, wide[i + 1]) * rnd.uniform(.88, 1.02))
            o0, o1 = o0.lerp(o1, .04), o1.lerp(o0, .16)
            top.append(((line[i], line[i + 1], o1, o0), ups[i]))
    for s in SIDES:                                           # the first flap, narrow at the stalk
        o = line[1] + side * s * W / 2 * wide[1] - ups[1] * W * .1
        top.append(((line[0].lerp(line[1], .45), line[1], o), ups[1]))
    skin(top, m, 20)
    skin([([v - u * .035 for v in q], -u) for q, u in top], "jlfY:jwaxy", 20)
    sweep([v + u * .03 for v, u in zip(line, ups)], [.19, .13, .1, .08, .06, .05, .02], "jlfY:jwaxy", 3, caps=False)


def bananaplant():
    with at((0, 0, 0), (0, 0, 0), (1, 1, 1.24)):
        banana_()


def banana_():
    lathe([(1.3, 0), (1.65, 1.15), (1.2, 1.2), (1.5, 2.2), (1.08, 2.25), (1.3, 3.2), (.9, 3.25), (.78, 4.4), (.55, 5.5)], ["jbkL:jlog", WDL, "jbkL:jlog", WDL, "jlimeD:jwaxy", LFY, "jlimeD:jwaxy", LFY], n=8, angle=35)
    for k, (z, r, l) in enumerate(((.5, 1.36, 1.7), (1.8, 1.24, 1.7))):                 # old sheaths
        for i in range(5):
            a = i * 72 + k * 36
            leaf(tuple(dirv(a) * r + Z * z), a, 74, l * .9, 1.5, ("jbkL:jlog", "jwdB:jlog", "jlimeD:jwaxy")[(k + i) % 3] if k < 2 else LFY, -22, 2, .3, .4, both=False)
    for i in range(8):
        a = 18 + i * 45 + rnd.uniform(-6, 6)
        low = i % 2
        bananaleaf(tuple(dirv(a) * .25 + Z * (5.0 if low else 5.4)), a, 64 if low else 79, 7.2 if low else 8.1, 3.9, 128 if low else 84, (LF, LFL, LFD, LFL)[i % 4])
    stalk = [(.35, -.2, 5.5), (1.5, -.9, 7.4), (2.7, -1.5, 7.2), (2.9, -1.6, 6.0), (2.9, -1.6, 2.5)]
    sweep(curve(stalk, 2), .17, "jlimeD:jwaxy", 5, caps=False)
    for t, (z, n, r) in enumerate(((5.5, 6, .84), (4.7, 6, .9), (3.9, 5, .74), (3.25, 4, .5))):
        for i in range(n):
            a = i * 360 / n + t * 25
            o = Vector((2.9, -1.6, z))
            sweep([o + dirv(a) * .1 + Z * -.05, o + dirv(a) * r + Z * .1, o + dirv(a) * (r + .1) + Z * .95], [.2, .46, .16], "jban:jsmooth", 4, caps=False, angle=95)
    for i in range(4):
        leaf((2.9, -1.6, 2.95), i * 90 + 20, -70 if i % 2 else -48, 1.15, .62, "jbud:jwaxy", 50 if i % 2 == 0 else 30, 2, .35, .4)
    lathe([(0, 1.75), (.3, 2.2), (.34, 2.6), (0, 3.05)], "jbud:jwaxy", (2.9, -1.6, 0), n=6, angle=70)
    for a, l in ((-50, 2.2), (70, 2.1), (170, 2.1)):
        rosette(tuple(dirv(a) * 1.9), 5, l, l * .4, (LFD, LF, LFL), (26, 58))
    pad((.5, -1.1, 0), 1.3, .8, .3, MO, n=8)
    pebble((-1.2, -1.3, 0), (.8, .7, .5), ST, 3, 8, False)


def roundleaf(c, r, tilt, stem_from, m=LF, ribs=13):
    """A waxy leaf as big as a table, every rib a raised edge."""
    with at(c, tilt):
        n = ribs * 2
        q = rnd.uniform(0, 1)
        pt = lambda i, k: Vector((r * k * cos(2 * pi * i / n + q), r * k * sin(2 * pi * i / n + q), 0))
        mid = Vector((0, 0, -.1 * r))
        one_ = [pt(i, .5) + Z * (.02 if i % 2 == 0 else -.055) * r for i in range(n)]
        two = [pt(i, (1.0 if i % 2 == 0 else .965) * (1 + .04 * sin(i * 1.3 + q * 9))) + Z * r * ((-.06 if i % 2 == 0 else -.15) + .035 * sin(i * .9 + q * 7)) for i in range(n)]
        top = []
        for i in range(n):
            j = (i + 1) % n
            top += [((mid, one_[i], one_[j]), Z), ((one_[i], two[i], two[j], one_[j]), Z)]
        skin(top, m, 18)
        low = mid - Z * .16 * r
        skin([((low, two[i] - Z * .05, two[(i + 1) % n] - Z * .05), -Z) for i in range(n)], "jlfY:jwaxy", 40)
        lathe([(.11 * r, -.1 * r + .0), (0, -.06 * r)], "jlfY:jwaxy", n=6, angle=60)
        foot = (kit.STACK[-1] @ Vector((0, 0, -.2 * r)))
    f = Vector(stem_from)
    sweep(curve([f, f.lerp(foot, .5) + Vector(((foot.x - f.x) * -.16, (foot.y - f.y) * -.16, .5)), foot], 2), [.2 * r ** .5, .18 * r ** .5, .16 * r ** .5, .14 * r ** .5, .12 * r ** .5], "jlimeD:jwaxy", 6, caps=False)


def giantleaves():
    roundleaf((.5, .3, 6.1), 2.85, (20, 6, 0), (.35, .1, 0), LF, 13)
    roundleaf((-2.05, -1.05, 4.2), 2.5, (24, -12, 0), (-.5, -.2, 0), LF, 12)
    roundleaf((2.5, -1.0, 2.9), 2.0, (24, 20, 0), (.7, -.3, 0), LFD, 10)
    roundleaf((-2.3, 2.0, 5.1), 1.85, (-14, -16, 0), (-.4, .4, 0), LFD, 10)
    roundleaf((1.9, 2.5, 3.5), 1.75, (-24, 14, 0), (.4, .5, 0), LFD, 9)
    for a, r, l in ((-58, 2.5, 1.6), (-10, 1.9, 1.5), (45, 2.3, 1.7), (118, 2.6, 1.5), (205, 2.4, 1.6)):
        rosette(tuple(dirv(a) * r), 5, l, l * .44, (LFD, LF), (26, 56), (40, 70))


def frond(p, a, pitch, L, bend, pairs=9, m=LFL, W=.34):
    """A fern leaf: a rib with pairs of leaflets that get shorter towards the tip."""
    way, side = dirv(a), dirv(a + 90)
    n = 6
    c, line, ups = Vector(p), [Vector(p)], []
    for i in range(1, n + 1):
        b = rad(pitch - bend * (i - .5) / n)
        c = c + (way * cos(b) + Z * sin(b)) * (L / n)
        line.append(c.copy())
    sweep(line[::2] + ([line[-1]] if n % 2 else []), [.07, .055, .04, .015], "jlimeD:jwaxy", 3, caps=False)
    spot = lambda t: line[min(n - 1, int(t * n))].lerp(line[min(n - 1, int(t * n)) + 1], t * n - min(n - 1, int(t * n)))
    top = []
    for j in range(pairs):
        t = .14 + .85 * j / pairs
        c, f = spot(t), (spot(min(1, t + .06)) - spot(t - .06)).normalized()
        u = side.cross(f)
        u = u if u.z > 0 else -u
        l = L * W * sin(pi * (.2 + .8 * (1 - t) ** .75) * .62) ** 1.1
        h = L / pairs * .62
        for s in SIDES:
            d = (side * s + f * .42 - Z * .12).normalized()
            top.append(((c - f * h * .3, c + d * l * .5 - f * h * .42 - u * .03 * L, c + d * l - u * .05 * L, c + d * l * .55 + f * h * .5), u))
    skin(top, m, 15)
    skin([([v - u * .03 for v in q], -u) for q, u in top], LFD, 15)


def bloom(p, a, s, tilt=18):
    """An orchid that looks towards a."""
    with at(p, (-tilt, 0, a)):
        for t, l, w, m in ((90, 1.0, .62, 0), (210, .95, .6, 0), (330, .95, .6, 0), (12, 1.05, .95, 1), (168, 1.05, .95, 1)):
            d, e = Vector((cos(rad(t)), 0, sin(rad(t)))), Vector((-sin(rad(t)), 0, cos(rad(t))))
            tip, y = d * l * s, Vector((0, -.12 * s, 0))
            k = d * l * s * .55
            q = [(Vector(), k + e * w * s * .5 + y * .2, tip + y * -.6, k + y * 1.6), (Vector(), k + y * 1.6, tip + y * -.6, k - e * w * s * .5 + y * .2)]
            skin([(f, Vector((0, -1, 0))) for f in q], ("jorch:jsmooth", "jorchL:jsmooth")[m], 20)
            skin([([v + Vector((0, .05, 0)) for v in f], Vector((0, 1, 0))) for f in q], "jorch:jsmooth", 20)
        ico((0, -.16 * s, -.12 * s), (.16 * s, .2 * s, .22 * s), "jbud:jsmooth", 0)
        ico((0, -.24 * s, .04 * s), (.09 * s, .12 * s, .09 * s), "jparY:jsmooth", 0)


def fernrock():
    rock = S.join(S.boulder((-.3, .2, 1.1), (5.6, 4.9, 4.2), 13, .3, .3), S.boulder((1.9, .3, .9), (3.9, 4.0, 3.5), 9, .25, .3), S.boulder((-2.4, -.9, .3), (3.2, 3.6, 2.4), 9, .25, .3), S.boulder((.9, -1.9, .2), (4.0, 2.6, 2.3), 9, .25, .3), S.boulder((2.9, -.6, .1), (2.8, 3.8, 2.0), 9, .25, .3), S.boulder((.2, 2.2, .3), (5.2, 2.4, 2.4), 9, .25, .3), k=.3)
    rock = S.rough(rock, .1, 1.7, 2)
    moss = up_moss(rock, .74, .36, 1.5, 3)
    S.sculpt(lambda p: np.maximum(rock(p), -p[:, 2]), (-4.4, -3.9, -.1), (4.5, 3.9, 3.6), CL, 360, 72, keep=lambda m: m[2] > .03, tone=toned(moss, lambda m: CLB if m[0] < -1.2 else CL))
    pebble((.9, -3.1, 0), (2.0, 1.5, 1.5), CLB, 4, 11, False)
    pad((.95, -3.1, 1.15), .7, .5, .18, MO, n=8)
    for a, pitch, L, bend in ((-92, 66, 4.7, 92), (-52, 54, 4.7, 100), (-128, 74, 4.8, 84), (-12, 72, 4.5, 104), (30, 86, 4.6, 66), (-168, 80, 4.5, 80), (130, 74, 3.9, 84)):
        frond((-1.0, .3, 2.75), a, pitch, L, bend, 9, LFL if L > 4 else LF)
    for a, l, pitch in ((80, 2.7, 46), (128, 2.3, 60), (30, 2.4, 50), (-60, 1.9, 62)):       # the orchid
        leaf((2.05, .1, 2.75), a, pitch, l, .8, LF if a != 30 else LFD, 78, 3, .3, .45)
    sweep(curve([(2.05, .1, 2.7), (1.95, -.1, 4.5), (2.5, -.3, 5.5), (3.6, -.5, 5.35)], 2), [.08] * 5 + [.06, .04], "jlimeD:jwaxy", 3, caps=False)
    bloom((1.95, -.35, 4.75), -14, .85)
    bloom((2.75, -.55, 5.35), 6, .8)
    bloom((3.5, -.6, 5.1), 24, .62)
    for a, r, l in ((20, 3.4, 1.5), (100, 3.9, 1.3)):
        rosette(tuple(dirv(a) * r), 5, l, l * .45, (LFD, LF), (28, 56))


MODELS = {"SnapPlant": snapplant, "SnapJawTop": lambda: jaw(False), "SnapJawLow": lambda: jaw(True), "BananaPlant": bananaplant, "GiantLeaves": giantleaves, "FernRock": fernrock}
