"""The iron of the zoo: the aviary with its tree, the entrance gate, the leaves of the cage gates, levers and the track."""
from zookit import *  # noqa: F403

R = 31.                                                    # from the middle of the aviary to its columns
WAYS = (0, 90, 180, 270)                                   # its four openings
HALF = 16.5                                                # degrees from the middle of an opening to its columns: 16 studs are free
POSTS = sorted((w + d) % 360 for w in WAYS for d in (HALF, HALF + 19, HALF + 38, 90 - HALF))
EAVE = 26.6
DOME = [(31.1, 27.4), (29.9, 30.6), (26.9, 33.7), (22.2, 36.3), (16.2, 38.1), (9.6, 39.0)]
BARK, LEAVES = ("ztrunk:jbark", "ztrunkL:jbark"), ("zgreen:zleafy", "zgreenL:zleafy", "zgreenD:zleafy")


def span_(a, b):
    """Middle and half width in degrees of the bay between two columns."""
    b = b if b > a else b + 360
    return (a + b) / 2, (b - a) / 2


BAYS = [span_(a, b) for a, b in zip(POSTS, POSTS[1:] + POSTS[:1])]
CORNERS = [v for (m, h) in BAYS for v in ((m - h, 1.), (m, cos(rad(h))))]                  # columns and the middles between them, on the straight line


def wheelring(r, z):
    return [(r * k * sin(rad(a)), -r * k * cos(rad(a)), z) for a, k in CORNERS]


def column(a, opening):
    x, y = R * sin(rad(a)), -R * cos(rad(a))
    foot = .78 if opening else 1.2
    lathe([(foot, 0), (foot, 2.9), (foot * .86, 3.1)], ZSC, (x, y, 0), rot=(0, 0, a + 22.5), n=8, angle=30)
    lathe([(.86, 3.0), (.86, 3.5), (.56, 4.0), (.54, 14.4), (.82, 14.8), (.52, 15.2), (.5, 23.6), (.86, 24.0), (.56, 24.5), (1.1, EAVE - .6)], [GPD, GP, GP, GPL, GPL, GP, GPL, GPL, GP], (x, y, 0), rot=(0, 0, a), n=6, angle=50)
    with turned(a, R + .15, EAVE + 1.1):
        spear((0, 0, 0), .78, 4.4, IRL, 5)


def bay(w):
    """A window between two columns, w half its width, its foot an old wall."""
    pillows(-w, w, 0, 2.5, 3.2, 1, ZCUT, .2, .32, y=-.55)
    ledge(-w, w, 2.45, 3.05, 1.9, 5.2, (ZSC, ZSL), y=-1.05, b=.12, jit=.04)
    fringe((-w * rnd.uniform(.2, .9), -1.0, 3.02), (w * rnd.uniform(.1, .9), -1.0, 3.02), .7, .8, rnd.choice((ZM, ZML)), 3, out=(0, -1, 0))
    plane([(w, .85, 0), (-w, .85, 0), (-w, .85, 2.9), (w, .85, 2.9)], ZSB, (0, 1, 0))
    for s, q in ((-1, -.06), (1, .06)):
        plane([(-w, q, 2.9), (w, q, 2.9), (w, q, EAVE), (-w, q, EAVE)], "glass", (0, s, 0))
    W = w - .55
    high = lambda x: 18.6 + 5.6 * max(0, 1 - (x / W) ** 2) ** .5
    sweep([(-W, 0, 3)] + [(W * sin(rad(t)), 0, high(W * sin(rad(t)))) for t in (-90, -66, -42, -15, 15, 42, 66, 90)] + [(W, 0, 3)], .3, IR, 3, caps=False, angle=75)
    for x in (-.5, 0, .5):
        rod((x * W, 0, 3), (x * W, 0, high(x * W)), .15 if x else .19, IR, 3)
    for z in (8.6, 14.2, 18.6):
        rod((-W, 0, z), (W, 0, z), .15 if z < 18 else .24, IR, 3)
    for s in SIDES:                                        # curls in the corners above the arch
        scroll((s * (W - .85), 0, 24.3), 1.15, IRL, .19, -1, 1.25, 200, 3, s, n=5)


def doorway(w):
    """Sixteen wide and free up to thirteen, with a fan of glass above."""
    for s, q in ((-1, -.06), (1, .06)):
        plane([(-w, q, 14.4), (w, q, 14.4), (w, q, EAVE), (-w, q, EAVE)], "glass", (0, s, 0))
    box((0, 0, 14.1), (2 * w - .6, 1.0, 1.1), GP, .1, seg=1)
    box((0, 0, 14.75), (2 * w - .4, 1.4, .3), GPL, .06, seg=1)
    V = w - 1.0
    arc = lambda r, n=12: [(r * V * cos(pi * i / n), 0, 14.8 + r * 10.3 * sin(pi * i / n)) for i in range(n + 1)]
    sweep(arc(1.0), .4, IR, 4, caps=False, angle=70)
    sweep(arc(.62, 8), .16, IR, 4, caps=False, angle=70)
    sweep(arc(.28, 6), .2, IRL, 4, caps=False, angle=70)
    for t in (22.5, 45, 67.5, 90, 112.5, 135, 157.5):
        c, s = cos(rad(t)), sin(rad(t))
        rod((.28 * V * c, 0, 14.8 + 2.9 * s), (V * c, 0, 14.8 + 10.3 * s), .13, IR, 4)
    for s in SIDES:
        scroll((s * (w - 1.9), -.1, 24.2), 1.4, IRL, .21, -1, 1.3, 200, 3, s, n=7)
        scroll((s * (w - 1.75), 0, 12.55), .95, IRL, .2, 1, 1.3, 90, 3, s, n=7)           # brackets under the beam
        scroll((s * 1.35, -.6, 15.9), 1.0, IRL, .22, 1, 1.4, -90, 3, s, n=8)               # and the crown over it
        for x in (w * .3, w * .68):
            stud(s * x, -.5, 14.1, .2, GPL)
    lathe([(.95, 0), (.95, .22), (0, .34)], GPL, (0, -.55, 14.1), (90, 0, 0), n=10)
    spear((0, -.6, 15), .55, 2.9, IRL, 6)


def crest(w):
    """Small curls along the gutter."""
    n = max(2, round(w / 2.3))
    for i in range(n):
        x = -w + (i + .5) * 2 * w / n
        k = w / n * .62
        sweep([(x - k, 0, 0), (x - k * .55, 0, 1.0), (x + k * .55, 0, 1.0), (x + k, 0, 0)], .15, IRL, 3, caps=False, angle=75)


def tree():
    """An old tree with fourteen perches, each where a parrot sits (ZooController.flutter)."""
    kit.rnd.seed(5)
    trunk = S.path([(0, 0, -.5), (.3, .1, 5), (-.3, 0, 11), (.2, .2, 17), (0, 0, 24)], [3.1, 2.4, 2.3, 2.1, 1.4], .8)
    arms = [S.path([(0, 0, z), (cos(a) * 4.2, sin(a) * 4.2, z + 3.4), (cos(a + .25) * r, sin(a + .25) * r, z + h)], [1.6, 1.15, .6], .5)
            for a, z, r, h in ((.5, 14.5, 10.5, 9), (1.9, 16, 9.5, 10), (3.1, 13.5, 11, 9.5), (4.3, 15.5, 10, 9), (5.5, 17, 9, 10))]
    roots = [S.path([(0, 0, 2.6), (cos(a) * 2.9, sin(a) * 2.9, .9), (cos(a + .2) * 5.3, sin(a + .2) * 5.3, -.1)], [1.3, .85, .35], .5) for a in (.2, 1.3, 2.5, 3.6, 4.6, 5.6)]
    body = S.join(trunk, *arms, *roots, k=.9)
    groove = lambda p: body(p) + .13 * np.sin(np.arctan2(p[:, 1], p[:, 0]) * 9 + p[:, 2] * .35 + np.sin(p[:, 2] * .8)) * np.clip(4.5 - np.hypot(p[:, 0], p[:, 1]), 0, 1)
    dark = lambda p: np.sin(np.arctan2(p[:, 1], p[:, 0]) * 4.5 + p[:, 2] * .3) - .35
    S.sculpt(groove, (-11.5, -11.5, 0), (11.5, 11.5, 27.5), BARK[0], 1420, 130, keep=lambda m: m[2] > .03, tone=lambda m: BARK[0] if one(dark, m) > 0 else BARK[1])
    for i in range(1, 15):
        t, r, z = i * 2.4, 3 + i % 3 * 2, 13 + i % 4 * 3
        d, e = Vector((cos(t), sin(t), 0)), Vector((-sin(t), cos(t), 0))
        sweep([d * .6 + Z * (z - 2.1), d * (r * .55) + Z * (z - .75), d * r + Z * (z - .3), d * (r + 1.7) + Z * (z + .2)], [.5, .36, .28, .12], BARK[1], 4, caps=False, angle=75)
        leaf(d * (r + 1.5) + Z * (z + .1), math.degrees(t) + 90, 30, 2.3, 1.1, LEAVES[i % 3], 60, both=False)
        leaf(d * (r + 1.3) + Z * (z + .1), math.degrees(t) + 145, 40, 2.0, 1.0, LEAVES[(i + 1) % 3], 60, both=False)
    crowns = ((0, 0, 30.3, 5.4), (7.3, 5.2, 27.2, 4.7), (-2.5, 8.6, 28.2, 4.6), (-9, 1.5, 26.8, 4.9), (-4.5, -8, 27.3, 4.7), (5.6, -6.6, 27.9, 4.8), (11, -1, 25.4, 3.9), (-9.5, 8, 25.2, 3.6), (1.5, -12, 25.2, 3.7), (4, 12, 25.4, 3.6), (-11, -6.5, 25.2, 3.5))
    greens(crowns, 1700, 2.0, 7)


def greens(crowns, tris, lump, seed, flat=.62, leaves=0):
    """Foliage in clumps: lighter where the sky meets it, with leaves that stand out of its edge. crowns: x, y, z, radius."""
    shape = S.join(*(S.ball((x, y, z), (r, r, r * flat)) for x, y, z, r in crowns), k=.6)
    bumps = S.rough(S.rough(shape, lump * .26, lump, seed), lump * .12, lump * .6, seed + 1)
    light = up_moss(bumps, .5, .35, lump * 1.1, seed)
    low = lambda p: -up_moss(bumps, -.25, .3, lump, seed + 2)(p)
    lo, hi = [min(c[i] - c[3] * (flat if i == 2 else 1) for c in crowns) - lump * .5 for i in range(3)], [max(c[i] + c[3] * (flat if i == 2 else 1) for c in crowns) + lump * .5 for i in range(3)]
    S.sculpt(bumps, lo, hi, LEAVES[0], tris, 72, keep=lambda m: m[2] > .15, tone=lambda m: LEAVES[1] if one(light, m) > 0 else LEAVES[2] if one(low, m) > 0 else LEAVES[0])
    for i, (x, y, z, r) in enumerate(crowns):
        for k in range(leaves):
            a, q = k * 137.5 + i * 50, rnd.uniform(-5, 55)
            d = dirv(a) * cos(rad(q)) + Z * sin(rad(q)) * flat
            leaf(Vector((x, y, z)) + d * r * .8, a, q * .6 + 12, lump * 1.1, lump * .5, LEAVES[(i + k) % 2], 70, both=False)
    return bumps


def aviary():
    for a in POSTS:
        column(a, min(abs((a - w + 180) % 360 - 180) for w in WAYS) < HALF + 1)
    for m, h in BAYS:
        w, d = R * sin(rad(h)), R * cos(rad(h))
        with turned(m, d):
            doorway(w) if h < HALF + .1 and m % 90 == 0 else bay(w - .3)
        with turned(m, d + .15, EAVE + 1.15):
            crest(w - .8)
    gutter = [(31.3, 25.9), (31.3, 26.5), (32.0, 27.0), (32.0, 27.7), (31.4, 27.9), (30.3, 27.7), (30.3, 25.9), (31.3, 25.9)]
    grid([wheelring(r, z) for r, z in gutter], lambda i, j: (GP, GPL, GP, GPD, GPD, GP, GP)[i], 30, True)
    # the dome: glass from both sides, ribs, rings
    for lift, inside in ((.03, False), (-.03, True)):
        grid([wheelring(r + lift, z + lift) for r, z in DOME], "glass", 60, True, inside=inside)
    for j, (a, k) in enumerate(CORNERS):
        P = [Vector((r * k * sin(rad(a)), -r * k * cos(rad(a)), z)) for r, z in DOME]
        sweep(P, .58 if j % 2 == 0 else .24, GP if j % 2 == 0 else IR, 4, caps=False, angle=70)
    for (r, z), t in zip(DOME[1:-1], (.2, .26, .2, .2)):
        ring = wheelring(r, z)
        sweep(ring, t, IR, 3, closed=True, angle=75)
    # the lantern on top
    C = 9.6
    lathe([(C - 1.2, 38.6), (C + .5, 38.6), (C + .8, 39.1), (C + .8, 39.5), (C, 39.8), (C - 1.0, 39.8), (C - 1.2, 38.6)], [GPD, GPL, GP, GPL, GPD, GPD], n=18, angle=30)
    lathe([(C - .25, 39.7), (C - .25, 42.1)], "glass", n=18)
    lathe([(C - .9, 42), (C + .2, 42), (C + .7, 42.4), (C + .7, 42.8), (C - .2, 43), (C - .9, 42)], [GPD, GP, GPL, GPD, GP], n=18, angle=30)
    top = [(C - .1, 42.9), (8.7, 44.1), (6.4, 45.2), (3.4, 45.9), (1.0, 46.2)]
    lathe(top, "glass", n=18, angle=60)
    for i in range(12):
        a = i * 30
        q = dirv(a)
        rod(q * (C - .2) + Z * 39.6, q * (C - .2) + Z * 42.2, .26, GP, 4)
        sweep([q * r + Z * z for r, z in top], .2, IR, 3, caps=False, angle=70)
        lathe([(.3, 0), (.18, .3), (.42, .75), (0, 1.7)], IRL, tuple(q * (C + .3) + Z * 42.75), n=5, angle=70)
        b = dirv(a + 15)
        rod(b * (C - .2) + Z * 39.6, b * (C - .2) + Z * 42.2, .13, IR, 3)
    lathe([(1.5, 45.8), (1.7, 46.2), (.8, 46.5), (.5, 46.8), (.95, 47.3), (.5, 47.75), (.16, 47.95), (0, 48.5)], [GPL, GP, GP, GPL, GPL, GP, GPL], n=10, angle=60)
    # life inside: the tree, green along the glass, lamps
    tree()
    for i, (m, h) in enumerate(BAYS):
        if h < HALF - 1:
            p = dirv(m) * 27.7
            bush_ = greens([(p.x, p.y, 1.9, 2.5), *((*(dirv(m + d) * 27.9).xy, 1.5, 1.9) for d in (-4.5, 4.5))], 150, 1.1, i, .95, 0)
            for k in range(5):
                f = S.touch(bush_, dirv(m + (k - 2) * 2.4) * 22 + Z * (2.0 + 1.1 * (k % 2)), dirv(m), 9)
                if not f:
                    continue
                lathe([(.55, 0), (0, .3)], ("zflowR:jwaxy", "zflowO:jwaxy")[(i + k) % 2], tuple(f), (55, 0, m + 180), n=5)
    for a in (45, 135, 225, 315):
        p = dirv(a) * 17.5
        rod(p + Z * 37.6, p + Z * 30.1, .09, IRD, 3)
        lathe([(.2, 2.3), (1.1, 1.75), (1.2, 1.6)], GPD, tuple(p + Z * 28), n=8, angle=40)
        lathe([(0, 0), (.62, .2), (.8, .9), (.7, 1.65)], "g_warm", tuple(p + Z * 28), n=8, angle=80)


def gate():
    """The entrance: two old piers, and above them the wrought arch. The leaves are folded away at the sides, twenty studs are free."""
    for s in SIDES:
        x = s * 11.5
        block((x, 0, .55), (3.1, 3.1, 1.1), ZSC, .12, .03)
        pier(x, 0, 1.05, 2.72, 2.72, 11.0, 5, core=False, b=.13)
        block((x, 0, 12.35), (3.0, 3.0, .6), ZSC, .12, .02, hide=('top', 'bottom'))
        block((x, 0, 12.85), (3.1, 3.1, .5), ZSL, .14, .02, hide=('bottom',))
        lathe([(.95, 0), (.7, .3), (.72, .5), (1.2, .95), (1.42, 1.6), (1.2, 2.25), (.72, 2.72), (0, 2.9)], ZSC, (x, 0, 13.05), n=9, angle=60)
        fringe((x - 1.5, -1.5, 13.1), (x + 1.5, -1.5, 13.1), 1.0, .6, ZM, 4, out=(0, -1, 0))
        fringe((x - 1.5, -1.5, 1.1), (x + 1.5, -1.5, 1.1), .25, .5, ZML, 4, out=(0, -1, 0))
        ivy([(x - s * .9, -1.5, .2), (x - s * .4, -1.52, 3.2), (x - s * 1.0, -1.52, 6.2), (x - s * .3, -1.52, 9.4)], 22, .85)
        ivy([(x + s * 1.1, -1.5, .2), (x + s * 1.0, -1.52, 2.4), (x + s * .6, -1.52, 4.6)], 10, .75)
        for k in range(3):                                 # the leaves, folded like a screen against the pier
            a, b = (Vector((x - s * (1.62 + .3 * (k + e)), (-1.3, 1.3)[(k + e) % 2], 0)) for e in (0, 1))
            for z in (.7, 3.2, 9.9):
                rod(a + Z * z, b + Z * z, .11, IR, 3)
            for j in range(0 if k == 0 else 1, 5):
                p, h = a.lerp(b, j / 4), 11.0 + .5 * sin(pi * j / 4)
                rod(p + Z * .35, p + Z * h, .13 if j % 4 == 0 else .08, IR, 3)
                lathe([(.17, 0), (0, .55)], IRL, tuple(p + Z * (h - .05)), n=3)
            mid = a.lerp(b, .5)
            sweep([mid + (b - a) * (.3 * cos(rad(t))) + Z * (1.95 + .85 * sin(rad(t))) for t in range(0, 360, 60)], .08, IRL, 3, closed=True, angle=80)
        for z in (2.2, 9.2):                               # and what holds them
            box((x - s * 1.55, 0, z), (.6, .5, .4), GPD, 0, seg=1)
    low = [(-10.2, 0, 12.7), (10.2, 0, 12.7)]
    top = lambda x: 13.5 + 2.1 * cos(rad(x / 10.1 * 90)) ** 1.4
    sweep(low, .26, GP, 4, angle=70)
    sweep([(-10.1 + 20.2 * i / 14, 0, top(-10.1 + 20.2 * i / 14)) for i in range(15)], .24, GP, 4, angle=70)
    for i in range(19):
        x = -9.45 + 1.05 * i
        if abs(x) > 3.2:
            rod((x, 0, 12.7), (x, 0, top(x) + .25), .085, IR, 3)
            lathe([(.17, 0), (0, .5)], IRL, (x, 0, top(x) + .2), n=3)
    for s in SIDES:
        scroll((s * 4.55, -.1, 14.0), .95, IRL, .17, 1, 1.4, -90, 4, s, n=9)
        scroll((s * 6.9, -.1, 13.75), .75, IRL, .15, -1, 1.3, 90, 4, s, n=8)
        scroll((s * 8.8, -.1, 13.5), .58, IRL, .14, 1, 1.3, -90, 3, s, n=7)
        scroll((s * 1.3, 0, 15.85), .6, IRL, .15, -1, 1.3, 210, 4, s, n=8)
    oval = [(3.0 * cos(2 * pi * i / 16), 14.2 + 1.5 * sin(2 * pi * i / 16)) for i in range(16)]
    xz(oval, .22, .44, GPD, 0)
    for y in (-.24, .24):
        sweep([(x, y, z) for x, z in oval], .16, "zbra:zpaint", 3, closed=True, angle=75)
    text("ZOO", (0, -.22, 14.16), 2.1, "zbra:zpaint", depth=.1, fine=1)
    with at((0, 0, 0), (0, 0, 180)):
        text("ZOO", (0, -.22, 14.16), 2.1, "zbra:zpaint", depth=.1, fine=1)
    lathe([(.3, 0), (.34, .3), (0, .85)], IRL, (0, 0, 15.5), n=5, angle=70)



YE, YED = "zye:zpaint", "zyeD:zpaint"


def leaf_():
    """One of the two leaves of an enclosure, seven wide, the same from both sides so that it hangs left or right."""
    for x in (-3.28, 3.28):
        box((x, 0, 5.0), (.42, .42, 9.6), GP, .07, seg=1)
        knob((x, 0, 9.8), .42, GPL, 8)
    top = lambda x: 9.2 + 1.0 * cos(rad(x / 3.28 * 90))
    for z, t in ((.75, .17), (2.5, .14)):
        box((0, 0, z), (6.3, t * 2, t * 2), GP, 0, seg=1)
    sweep([(-3.2 + 6.4 * i / 8, 0, top(-3.2 + 6.4 * i / 8)) for i in range(9)], .18, GP, 4, caps=False, angle=70)
    for k in range(7):
        x = -2.43 + .81 * k
        rod((x, 0, .7), (x, 0, top(x) + .1), .1, IR, 4)
        if k % 2 == 1:
            knob((x, 0, top(x) + .1), .2, IRL, 6, False)
        else:
            lathe([(.1, 0), (.22, .2), (0, .62)], IRL, (x, 0, top(x) + .1), n=4, angle=70)
    for k in range(6):
        x = -2.43 + .81 * (k + .5)
        torus((x, 0, 1.62), .3, .07, IRL, (90, 0, 0), n=8, k=3)
    box((0, 0, 5.4), (6.3, .24, .24), GP, 0, seg=1)
    for y in SIDES:                                            # a paw on a shield
        with at((0, 0, 0), (0, 0, 0 if y < 0 else 180)):
            xz([(-.8, 5.0), (-.55, 4.55), (.55, 4.55), (.8, 5.0), (.8, 6.1), (-.8, 6.1)], -.1, .12, GPD, .04)
            dome((0, -.2, 5.15), (.3, .08, .25), "zbra:zpaint", 7, 1)
            for q, z in ((-.38, 5.5), (-.13, 5.7), (.13, 5.7), (.38, 5.5)):
                dome((q, -.2, z), (.11, .06, .14), "zbra:zpaint", 5, 1)


def lever():
    """The switch that opens a gate: yellow iron on a stone, its slot runs the way the gate goes."""
    block((0, 0, .42), (2.7, 2.7, .84), ZS, .14, .03)
    box((0, 0, .94), (1.9, 2.3, .2), YED, .05, seg=1)
    arc = [(1.12 * cos(rad(a)), 1.02 + 1.12 * sin(rad(a))) for a in range(0, 181, 20)]
    big = [(1.3 * cos(rad(a)), 1.02 + 1.3 * sin(rad(a))) for a in range(0, 181, 20)]
    for s in SIDES:
        yz(arc, (.34 if s > 0 else -.62), .28, YE, .06)
        with at((s * .62, 0, 1.55), (0, 90 * s, 0)):
            lathe([(.3, 0), (.3, .1), (.18, .18), (0, .18)], "zgun:ziron", n=8)
        for y in (-.85, .85):
            with at((s * .74, y, 1.02)):
                lathe([(.15, 0), (.15, .12), (0, .17)], "zgun:ziron", n=6)
        with at((s * .625, 0, 0), (0, 0, 90 * s)):                # a paw, so that everybody knows what it is for
            dome((0, 0, 1.28), (.2, .03, .14), "zblk:zpaint", 6, 1)
            for q, z in ((-.6, 1.3), (.6, 1.3)):
                stud(q, 0, z, .07, "zgun:ziron", 5)
    for s in SIDES:                                            # the rim with the slot for the arm
        sweep([(s * .27, y, z) for y, z in big], .1, YED, 4, angle=70)
    skin([(((-.34, y0, z0), (.34, y0, z0), (.34, y1, z1), (-.34, y1, z1)), Vector((0, y0 + y1, z0 + z1 - 2.04))) for (y0, z0), (y1, z1) in zip(arc, arc[1:])], "zblkD:zpaint", 60)
    pad((-.9, -1.0, .8), .4, .3, .1, ZM, n=7)


def arm():
    """The arm of the switch, its origin is the hinge."""
    with at((0, 0, 0), (0, 90, 0)):
        lathe([(0, -.26), (.34, -.26), (.34, .26), (0, .26)], YED, n=9, angle=40)
    box((0, 0, 1.45), (.34, .42, 2.9), YE, .08, seg=1)
    lathe([(.26, 0), (.34, .12), (.26, .24)], "zgun:ziron", (0, 0, 2.78), n=8, angle=60)
    lathe([(0, 0), (.3, .07), (.5, .25), (.58, .55), (.5, .85), (.3, 1.05), (0, 1.12)], "zblk:zglossy", (0, 0, 2.92), n=11, angle=80)


def track():
    """Ten studs of narrow rails on sleepers in gravel. Its ends are flat, pieces follow each other."""
    xs = [-4.5, -3.9, -2.6, -1.0, 1.0, 2.6, 3.9, 4.5]
    zs = [.0, .2, .3, .24, .24, .3, .2, .0]
    ys = [-5 + 10 * j / 7 for j in range(8)]
    lump = [[z + (0 if i in (0, 7) or j in (0, 7) else rnd.uniform(-.06, .07)) for i, z in enumerate(zs)] for j in range(8)]
    for j in range(7):
        for i in range(7):
            skin([(((xs[i], ys[j], lump[j][i]), (xs[i + 1], ys[j], lump[j][i + 1]), (xs[i + 1], ys[j + 1], lump[j + 1][i + 1]), (xs[i], ys[j + 1], lump[j + 1][i])), (0, 0, 1))], "zballast:zsandy", 40)
    for k in range(5):
        box((rnd.uniform(-.1, .1), -4 + 2 * k, .28), (6.6, .95, .34), (LGB, LG, LGD, LG, LGB)[k], .07, (0, 0, rnd.uniform(-1.5, 1.5)), seg=1)
        for s in SIDES:
            box((s * 2.15, -4 + 2 * k, .47), (.75, .5, .06), "zgun:ziron", 0, seg=1)
    for s in SIDES:
        box((s * 2.15, 0, .53), (.24, 10, .14), "zgun:zpaint", 0, seg=1)


MODELS = {"ZooAviary": aviary, "ZooGate": gate, "CageGateLeaf": leaf_, "GateLever": lever, "GateLeverArm": arm, "ZooTrack": track}
