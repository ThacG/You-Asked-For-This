"""The three buckets of feed: fruit, fish and leaves. The origin is their underside."""
from zookit import *  # noqa: F403

ZC, ZCD, ZCL = "zzinc:zzincy", "zzincD:zzincy", "zzincL:zzincy"


def bucket(inner=ZCD):
    lathe([(.8, .0), (.86, .0), (.88, .1), (.84, .14), (.95, .98), (1.0, 1.02), (1.0, 1.1), (.97, 1.14), (1.08, 1.72), (1.15, 1.76), (1.15, 1.86), (1.06, 1.88), (1.0, 1.5)], [ZCD, ZCD, ZCL, ZC, ZCL, ZCL, ZCL, ZC, ZCL, ZCL, ZCL, ZCD], n=16, angle=38)
    lathe([(1.0, 1.5), (.5, 1.64), (0, 1.68)], inner, n=12)
    for s in SIDES:
        box((s * 1.1, 0, 1.5), (.14, .34, .42), ZCL, .04, seg=1)
        with at((s * 1.15, 0, 1.52), (0, 90 * s, 0)):
            lathe([(.1, 0), (.1, .08), (0, .1)], ZCD, n=5)
    sweep([(1.2 * cos(rad(a)), -.95 * sin(rad(a)) - .12 * sin(rad(a)), 1.52 - .78 * sin(rad(a))) for a in range(0, 181, 30)], .045, ZCL, 4, caps=False, angle=80)
    with at((-.34, -1.07, .74), (0, 90, 0)):
        lathe([(.0, 0), (.13, 0), (.15, .06), (.11, .13), (.13, .34), (.11, .55), (.15, .62), (.13, .68), (0, .68)], LGL, n=8, angle=45)


def leafy(p, a, pitch, L, W, ms=(GA, GAL, GAD)):
    leaf(p, a, pitch, L, W, rnd.choice(ms), 40, 2)


def fruit():
    rnd.seed(2)
    bucket("zgreenD:jwaxy")
    for k, x in enumerate((-.62, -.36, -.1, .1)):          # a hand of bananas, its stalk up
        top = Vector((-.05, .32, 2.46))
        pts = curve([tuple(top), (x * .8 - .06, .1 - k * .03, 2.36), (x - .1, -.25, 2.08), (x - .12, -.42 + k * .04, 1.62)], 2)
        sweep(pts, [.07, .13, .19, .21, .2, .16, .06], "zban:jwaxy", 5, angle=75)
    lathe([(.12, -.08), (.13, .1), (0, .12)], "zbanD:jwaxy", (-.05, .32, 2.46), n=6)
    for (x, y, z), r, m in (((-.3, -.56, 1.8), .36, "zapp:zglossy"), ((.34, -.58, 1.77), .34, "zora:zglossy"), ((-.68, .1, 1.72), .3, "zapp:zglossy")):
        lathe([(0, -r), (r * .7, -r * .72), (r, 0), (r * .74, r * .68), (r * .3, r * .86), (0, r * .7)], m, (x, y, z), n=8, angle=80)
        rod((x, y, z + r * .7), (x + .05, y, z + r * 1.2), .03, "zwdD:zlog", 3, caps=True)
    for i in range(13):                                                                  # grapes
        a, q = i * 2.4, .44 * ((i + .5) / 13) ** .5
        ico((.56 + q * cos(a) * 1.05, .16 + q * sin(a) * 1.2, 2.14 - q * q * 1.7 + rnd.uniform(-.03, .03)), .175, ("zgrape:zglossy", "zgrapeL:zglossy")[i % 2], 1, angle=85)
    for p, a in (((-.9, -.3, 1.8), -70), ((.85, -.05, 2.0), 75), ((.0, .6, 1.9), 170), ((-.6, .7, 1.8), 215), ((.9, .55, 1.8), 130)):
        leafy(p, a, 30, .5, .28)


def fish_(p, rot, L):
    """A sardine that stands in the bucket, its head at the origin end when rot is 0."""
    with at(p, rot):
        rows = []
        for t, w, h in ((0, .02, .03), (.07, .09, .12), (.2, .14, .2), (.42, .16, .24), (.66, .11, .16), (.86, .05, .07)):
            rows.append([(cos(a) * w, sin(a) * h, t * L) for a in (2 * pi * i / 8 for i in range(8))])
        grid([list(reversed(r)) for r in rows][::-1], lambda i, j: ("zfishL:zglossy" if 0 < j < 4 else "zfishD:zglossy" if 4 < j < 7 else "zfish:zglossy"), 70, True)
        z = L * .84
        skin([(((0, 0, z), (0, .22, L), (0, .05, L * .95)), (1, 0, 0)), (((0, 0, z), (0, -.22, L), (0, .05, L * .95)), (1, 0, 0)), (((0, 0, z), (0, .22, L), (0, .05, L * .95)), (-1, 0, 0)), (((0, 0, z), (0, -.22, L), (0, .05, L * .95)), (-1, 0, 0))], "zfishD:zglossy", 30)
        skin([(((0, -.22, L * .36), (0, -.36, L * .52), (0, -.18, L * .58)), (s, 0, 0)) for s in SIDES], "zfishD:zglossy", 30)
        for s in SIDES:
            with at((s * .1, .02, L * .12), (0, 90 * s, 0)):
                lathe([(.062, 0), (.05, .03), (0, .04)], WHITE_, n=6)
                lathe([(.034, .035), (0, .055)], INK_, n=5)


def fish():
    rnd.seed(4)
    bucket("ziceL:zicy")
    # heads up, heads down, one over the rim
    for p, rot, L in (((-.5, -.35, 2.46), (200, 12, 0), 1.15), ((.08, -.5, 2.44), (196, -6, 30), 1.15), ((.55, -.1, 2.5), (190, -14, -30), 1.15), ((-.25, .25, 2.56), (172, 8, 60), 1.2), ((.35, .55, 2.44), (166, -8, 60), 1.1)):
        fish_(p, rot, L)
    for k in range(6):                                                                   # ice between them
        a, q = k * 2.4, .85 * ((k + .9) / 6.5) ** .5
        ico((cos(a) * q, sin(a) * q, 1.62 + rnd.uniform(0, .12)), rnd.uniform(.16, .24), "ziceL:zicy", 1, rot=(k * 40, k * 70, 0), angle=10)


def leaves():
    rnd.seed(6)
    bucket("zlfD:jwaxy")
    for k in range(9):                                                                   # twigs with leaves on them
        a = k * 137.5
        q = .2 + .62 * ((k + .5) / 9) ** .5
        foot = Vector(dirv(a)) * q * .7 + Z * 1.45
        tip = foot + Vector(dirv(a)) * (.3 + .25 * q) + Z * (1.02 - .45 * q)
        sweep([foot, foot.lerp(tip, .5) + Z * .05, tip], [.045, .035, .015], "zwd:zlog", 3, angle=80)
        for j in range(4):
            leafy(foot.lerp(tip, .45 + .17 * j), a + (-65, 65, -25, 10)[j] + rnd.uniform(-12, 12), (30, 25, 45, 60)[j], rnd.uniform(.42, .56), .3)
    for k in range(11):                                                                  # the middle is full as well
        a = k * 137.5
        leafy(Vector(dirv(a)) * .07 * k ** .5 * 1.6 + Z * (2.0 - .02 * k), a, 62 - 3 * k, .55, .34)
    for k in range(10):
        a = k * 36 + 10
        leafy(Vector(dirv(a)) * .78 + Z * 1.72, a, 25, .5, .32)


MODELS = {"FeedBucketFruit": fruit, "FeedBucketFish": fish, "FeedBucketLeaves": leaves}
