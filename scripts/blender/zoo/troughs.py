"""The feeding place of an enclosure: a trough of zinc on old stones, under an iron hatch in the wall, and what can lie in it. The origin is the
foot of the wall, the trough stands in front of it. The feed has the same origin."""
from zookit import *  # noqa: F403
from huts import panel
from small import ZC, ZCD, ZCL, fish_, leafy

W, IN, OUT, LOW, TOP = 2.35, -.35, -1.95, .95, 1.95                          # half its length, its back and front edge, floor and rim


def paw(x, y, z, r, m):
    """The print of a paw says to everybody what this is for."""
    def dot(u, v, a, b, n=8):
        face([(x + r * (u + a * cos(2 * pi * i / n)), y, z + r * (v + b * sin(2 * pi * i / n))) for i in range(n)], m)
    dot(0, -.3, .5, .4, 10)
    for u, v in ((-.72, .2), (-.28, .58), (.28, .58), (.72, .2)):
        dot(u, v, .2, .27, 7)


def trough():
    for s in SIDES:                                                          # two old stones carry it
        box((s * 1.55, -1.1, .49), (.95, 1.5, .98), ZSB if s < 0 else ZSC, .13, (0, 0, s * 3), seg=1)
        pad((s * 1.75, -1.85, .0), .3, .2, .12, ZM, n=6)
    # the trough: its sides lean out, its rim is rolled
    q = .22                                                                  # how far they lean
    lo = [(-W + q, OUT + q, LOW), (W - q, OUT + q, LOW), (W - q, IN - .1, LOW), (-W + q, IN - .1, LOW)]
    hi = [(-W, OUT, TOP), (W, OUT, TOP), (W, IN, TOP), (-W, IN, TOP)]
    e = .12
    lo2 = [(-W + q + e, OUT + q + e, LOW + e), (W - q - e, OUT + q + e, LOW + e), (W - q - e, IN - .1 - e, LOW + e), (-W + q + e, IN - .1 - e, LOW + e)]
    hi2 = [(-W + e, OUT + e, TOP), (W - e, OUT + e, TOP), (W - e, IN - e, TOP), (-W + e, IN - e, TOP)]
    mid = Vector((0, (IN + OUT) / 2, 1.5))
    for a, b, flip, m in ((lo, hi, 1, ZC), (lo2, hi2, -1, ZCD)):
        quads = []
        for i in range(4):
            j = (i + 1) % 4
            c = (Vector(a[i]) + Vector(b[j])) / 2 - mid
            c.z = 0
            quads.append(((a[i], a[j], b[j], b[i]), c * flip))
        skin(quads, m, 30)
        skin([(tuple(a), Z * -flip)], m, 20)
    rim = [Vector((p[0], p[1], TOP)) for p in hi]
    round_ = []
    for i, p in enumerate(rim):
        a, b = (rim[i - 1] - p).normalized(), (rim[(i + 1) % 4] - p).normalized()
        round_ += [p + a * .16, p + b * .16]
    sweep(round_, .1, ZCL, 6, closed=True, angle=75)
    for x in (-.8, .8):                                                      # bands with rivets around it
        sweep([(x, IN - .02, TOP - .04), (x, OUT - .03, TOP - .04), (x, OUT + q - .03, LOW), (x, IN - .1, LOW - .02)], .075, ZCD, 4, angle=60)
        stud(x, OUT - .06, TOP - .22, .1, ZCL, 6), stud(x, OUT + .1, LOW + .2, .1, ZCL, 6)
    for s in SIDES:                                                          # a grip at both ends
        sweep(curve([(s * (W - .08), -1.5, 1.6), (s * (W + .2), -1.42, 1.48), (s * (W + .2), -.88, 1.48), (s * (W - .08), -.8, 1.6)], 2), .055, IR, 5, caps=False, angle=70)
    # the iron plate on the wall with the hatch the keepers push the feed through
    a = [(x, z + 1.5) for x, z in arch(4.3, 4.0, 1.5, 4)]
    with at((0, 0, 0), (90, 0, 0)):
        plate(a, .16, GPD, b=.05, seg=1)
    edge = [Vector((x * .955, -.2, 1.5 + (z - 1.5) * .965 + .06)) for x, z in a]
    sweep(edge, .1, GPL, 5, closed=True, angle=70)
    for x, z in ((-1.78, 1.95), (1.78, 1.95), (-1.78, 3.6), (1.78, 3.6), (-1.1, 5.02), (1.1, 5.02)):
        stud(x, -.17, z, .1, GPL, 6)
    box((0, -.2, 2.95), (2.7, .1, 1.7), "zblkD:zpaint", 0, seg=1)             # dark behind the flap
    for s in SIDES:
        box((s * 1.42, -.27, 2.95), (.18, .26, 1.9), GP, .04, seg=1)
    box((0, -.27, 3.88), (3.0, .26, .18), GP, .04, seg=1)
    with at((0, -.34, 3.8), (-38, 0, 0)):                                     # the flap hangs from its upper edge and stands open
        box((0, 0, -.72), (2.6, .12, 1.44), GP, .04, seg=1)
        with at((0, -.06, 0)):
            panel(0, -.72, 2.2, 1.06, 0, GPL, .05, .1)
            paw(0, -.062, -.74, .42, "zye:zglossy")
            sweep(curve([(-.34, 0, -1.33), (-.3, -.2, -1.35), (.3, -.2, -1.35), (.34, 0, -1.33)], 2), .05, IRL, 5, caps=False, angle=70)
        with at((0, .065, 0), (0, 0, 180)):
            panel(0, -.72, 2.2, 1.06, 0, GPD, .03, .1)
    rod((-1.5, -.36, 3.8), (1.5, -.36, 3.8), .09, IRL, 6, caps=True)
    for s in SIDES:                                                          # the stay that holds it
        rod((s * 1.38, -.34, 2.6), (s * 1.24, -1.12, 2.86), .045, IRL, 5, caps=True)
    skin([((( -1.25, -.25, 2.12), (1.25, -.25, 2.12), (1.05, -.72, 1.86), (-1.05, -.72, 1.86)), Vector((0, -.5, 1))), (((-1.25, -.25, 2.06), (1.25, -.25, 2.06), (1.05, -.72, 1.8), (-1.05, -.72, 1.8)), Vector((0, .5, -1)))], ZCL, 20)
    sweep([(-1.25, -.25, 2.12), (-1.05, -.72, 1.84), (1.05, -.72, 1.84), (1.25, -.25, 2.12)], .06, ZCL, 4, angle=60)
    for k in range(5):
        tuft((rnd.choice(SIDES) * rnd.uniform(1.9, 2.4), rnd.uniform(-1.2, -.3), 0), 4, .6, .12)


def bed(m, high=1.62):
    """The feed lies heaped: higher in the middle, down at the edges."""
    xs, ys = between(-W + .2, W - .2, 8), between(OUT + .2, IN - .2, 3)
    rows = [[Vector((x, y, high - .28 * (abs(x) / W) ** 2 + (.16 if 0 < j < 3 else -.06) + rnd.uniform(-.04, .05))) for x in xs] for j, y in enumerate(ys)]
    skin([((rows[j][i], rows[j][i + 1], rows[j + 1][i + 1], rows[j + 1][i]), Z) for j in range(3) for i in range(8)], m, 60)


def over(x, y=0.):
    return 1.72 - .28 * (abs(x) / W) ** 2


def fruits():
    rnd.seed(12)
    bed("zgreenD:jwaxy")
    for k, (x, y, r, m) in enumerate(((-1.75, -1.5, .32, "zapp"), (-1.2, -1.55, .33, "zora"), (-.35, -1.6, .3, "zapp"), (.95, -1.55, .33, "zapp"), (1.6, -1.45, .31, "zora"), (-1.55, -.85, .32, "zora"), (.25, -.8, .32, "zora"), (1.85, -.85, .3, "zapp"), (-.55, -.8, .3, "zapp"))):
        z = over(x) + .24
        lathe([(0, -r), (r * .7, -r * .72), (r, 0), (r * .74, r * .68), (r * .3, r * .86), (0, r * .7)], m + ":zglossy", (x, y, z), (rnd.uniform(-25, 25), rnd.uniform(-25, 25), 0), n=8, angle=80)
        if m == "zapp":
            rod((x, y, z + r * .6), (x + .05, y, z + r * 1.25), .03, "zwdD:zlog", 3, caps=True)
    for cx, a in ((-.85, 15), (1.15, -150)):                                 # two hands of bananas
        with at((cx, -1.05, 1.86), (0, 0, a)):
            for k in range(4):
                u = -.33 + .22 * k
                sweep(curve([(0, .42, .42), (u * .6, .12, .46 + .02 * k), (u, -.28, .32), (u * 1.15, -.62, .06)], 2), [.06, .12, .17, .18, .17, .13, .05], "zban:jwaxy", 5, angle=75)
            lathe([(.1, -.06), (.11, .1), (0, .12)], "zbanD:jwaxy", (0, .44, .4), n=6)
    for cx, cy in ((.45, -1.35),):
        for i in range(12):
            a, q = i * 2.4, .42 * ((i + .5) / 12) ** .5
            ico((cx + q * cos(a), cy + q * sin(a), 2.16 - q * q * 1.5), .17, ("zgrape:zglossy", "zgrapeL:zglossy")[i % 2], 1, angle=85)
    for i in range(9):
        x = -2.0 + .5 * i
        leafy((x, -1.7 if i % 2 else -.6, 2.0), 0 if i % 2 else 180, 12, .45, .3)


def fishes():
    rnd.seed(3)
    bed("ziceL:zicy", 1.56)
    for k in range(7):                                                       # they lie side by side, heads to the front and to the back
        x = -1.8 + .6 * k
        front = k % 2 == 0
        y = -1.82 if front else -.5
        fish_((x, y, over(x) + .17 + (.07 if k % 3 == 1 else 0)), (-84 if front else 84, 0, (8, -14, 5, 16, -9, 12, -6)[k]), 1.25)
    for x, y, a in ((-1.55, -1.35, 24), (.1, -.95, -12), (1.95, -1.25, 196)):       # and three across
        fish_((x, y, over(x) + .46), (0, 84, a), 1.2)
    for k in range(16):
        x = -2 + .266 * k
        ico((x, (-1.66, -.56, -1.15)[k % 3], over(x) + .04), rnd.uniform(.16, .25), "ziceL:zicy", 1, rot=(k * 40, k * 70, 0), angle=10)


def greens():
    rnd.seed(8)
    bed("zlfD:jwaxy", 1.66)
    for k in range(21):                                                      # cut twigs, all mixed up
        x = -1.9 + .19 * k
        a = (0, 180, 40, 200, -35, 160)[k % 6] + rnd.uniform(-20, 20)
        foot = Vector((x, -1.15, over(x) + .1)) - Vector(dirv(a)) * .3
        tip = foot + Vector(dirv(a)) * .72 + Z * rnd.uniform(.2, .62)
        sweep([foot, foot.lerp(tip, .5) + Z * .07, tip], [.045, .035, .015], "zwd:zlog", 3, angle=80)
        for j in range(4):
            leafy(foot.lerp(tip, .4 + .2 * j), a + (-65, 65, -25, 10)[j] + rnd.uniform(-12, 12), (30, 25, 45, 60)[j], rnd.uniform(.54, .7), .38)
    for k in range(14):
        x = -2.05 + .315 * k
        leafy((x, -1.66 if k % 2 else -.64, 2.0), (0 if k % 2 else 180) + rnd.uniform(-30, 30), 14, .55, .34)


MODELS = {"ZooTrough": trough, "TroughFruit": fruits, "TroughFish": fishes, "TroughLeaves": greens}
