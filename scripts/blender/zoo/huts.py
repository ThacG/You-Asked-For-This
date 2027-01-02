"""Houses of the zoo: ticket booth, lookout, reptile house, monkey hut, and the sign of an enclosure."""
from zookit import *  # noqa: F403

SEAT = ("zseat:zlog", "zseatB:zlog")
COP, COPD, COPL = "zcop:zpaint", "zcopD:zpaint", "zcopL:zpaint"


def lifted(pts, z):
    return [(x, q + z) for x, q in pts]


def pane(w, h, z, r, y=0., n=3):
    """Outline of a window with a round top in a wall that looks to the front."""
    return [(x, y, q + z) for x, q in arch(w, h, min(r, w / 2 - .01), n)]


def hole(W, H, z, w, h, z0, r, y, deep, m, m2, n=3, back=None, corners=False):
    """A wall W by H with an arched opening in it: its face, and the thickness of the wall around the opening."""
    a = pane(w, h, z0, r, y, n)
    k = len(a)
    b = []
    for x, _, q in a:                                       # the same points, pushed out to the edge of the wall
        u, v = x / (w / 2), (q - z0 - h / 2) / (h / 2)
        s = 1 / max(abs(u), abs(v), 1e-6)
        b.append((u * s * W / 2, y, z + H / 2 + v * s * H / 2))
    F_ = Vector((0, -1, 0))
    skin([((a[i], a[(i + 1) % k], b[(i + 1) % k], b[i]), F_) for i in range(k)], m, 20)
    mid = Vector((0, y, z0 + h / 2))
    skin([((a[i], a[(i + 1) % k], Vector(a[(i + 1) % k]) + Vector((0, deep, 0)), Vector(a[i]) + Vector((0, deep, 0))), mid - (Vector(a[i]) + Vector(a[(i + 1) % k])) / 2) for i in range(k)], m2, 50)
    if back:
        skin([([Vector(p) + Vector((0, deep, 0)) for p in (a[i], a[(i + 1) % k], b[(i + 1) % k], b[i])], -F_) for i in range(k)], back, 20)
    if corners:                                             # the four corners, where no beam hides them
        for i in range(k):
            p, q = b[i], b[(i + 1) % k]
            on = lambda v: abs(abs(v[0]) - W / 2) < 1e-4
            if on(p) != on(q):
                c = (p[0] if on(p) else q[0], y, q[2] if on(p) else p[2])
                plane([p, c, q], m, F_)
                if back:
                    plane([(v[0], v[1] + deep, v[2]) for v in (p, c, q)], back, -F_)
    return a


def panel(x, z, w, h, y, m, out=.14, b=.16):
    """A raised field of wood: 10 triangles."""
    o = [Vector(p) for p in ((x - w / 2, y, z - h / 2), (x + w / 2, y, z - h / 2), (x + w / 2, y, z + h / 2), (x - w / 2, y, z + h / 2))]
    i_ = [Vector(p) for p in ((x - w / 2 + b, y - out, z - h / 2 + b), (x + w / 2 - b, y - out, z - h / 2 + b), (x + w / 2 - b, y - out, z + h / 2 - b), (x - w / 2 + b, y - out, z + h / 2 - b))]
    F_ = Vector((0, -1, 0))
    skin([(i_, F_)] + [((o[k], o[(k + 1) % 4], i_[(k + 1) % 4], i_[k]), F_ + (o[k] + o[(k + 1) % 4]) / 2 - Vector((x, y, z))) for k in range(4)], m, 20)


def booth():
    """Eight sides, a copper roof, the counter in front. Somebody left the light on."""
    A = 4.15                                                # from the middle to the sides
    w = A * math.tan(rad(22.5))
    lathe([(5.0, 0), (5.0, .45), (4.85, .6), (0, .6)], [ZSC, ZS, ZSD], rot=(0, 0, 22.5), n=8, angle=20)
    for k in range(4):
        with turned(rnd.choice((0, 45, 90, 180, 270)) + k * 7, 4.62, .5):
            pad((0, 0, 0), .6, .2, .12, rnd.choice((ZM, ZML)), n=6)
    for i in range(8):
        a = i * 45
        front, near, far = i == 0, i in (1, 7), i == 4
        with turned(a, A):
            plane([(-w, 0, .6), (w, 0, .6), (w, 0, 4.9), (-w, 0, 4.9)], GPD, (0, -1, 0))
            plane([(-w, .3, .6), (w, .3, .6), (w, .3, 4.9), (-w, .3, 4.9)], LGB, (0, 1, 0))
            for z, h in ((1.0, .8), (4.55, .5)):
                box((0, -.06, z), (2 * w + .1, .36, h), GP, 0, seg=1)
            for x in ((-.5, .5) if not front else (0,)):
                panel(x * w * 1.05, 2.85, w * (.86 if not front else 1.7), 2.5, 0, (GP, GPL)[i % 2])
            W = 2 * w - (.95 if not front else .6)
            hole(2 * w, 4.5, 4.9, W, 3.6, 5.0, 1.2, -.1, .34, GP, GPL, back=LGB)
            rim = [Vector(p) for p in pane(W + .24, 3.72, 5.0, 1.3, -.16)]
            sweep(rim[2:] + rim[:1], .1, GPL, 3, caps=False, angle=75)
            if far:                                         # the back is boarded up, the board with the keys hangs there
                plane([(-w, .1, 4.9), (w, .1, 4.9), (w, .1, 9), (-w, .1, 9)], LGB, (0, 1, 0))
                plane([(-w, .05, 4.9), (w, .05, 4.9), (w, .05, 9), (-w, .05, 9)], GPD, (0, -1, 0))
            elif not front:
                for s_, q in ((-1, 0), (1, .05)):
                    plane([(-w, q, 4.9), (w, q, 4.9), (w, q, 8.7), (-w, q, 8.7)], "glass", (0, s_, 0))
                rod((0, 0, 5), (0, 0, 8.6), .07, IR, 3)
                rod((-w + .4, 0, 7.0), (w - .4, 0, 7.0), .07, IR, 3)
            box((0, -.28, 4.95), (2 * w + .36, 1.15 if front or near else .75, .26), LGL if front or near else GPL, .07 if front or near else 0, seg=1)
            box((0, -.08, 9.3), (2 * w + .2, .55, .55), GPL, 0, seg=1)
            if front:                                       # the price board
                box((0, -.2, 2.85), (1.5, .12, 1.6), "zcream:zpaint", 0, seg=1)
                for k in range(3):
                    plane([(-.5, -.27, 3.2 - .4 * k), (.5 - .3 * (k % 2), -.27, 3.2 - .4 * k), (.5 - .3 * (k % 2), -.27, 3.36 - .4 * k), (-.5, -.27, 3.36 - .4 * k)], GPD, (0, -1, 0))
        with turned(a + 22.5, A / cos(rad(22.5)) - .05):
            box((0, 0, 4.85), (.62, .62, 8.5), GPL, .1, seg=1)
            for z in (1.0, 4.75):
                box((0, 0, z), (.8, .8, .5), GP, 0, seg=1)
            yz([(-.25, 7.5), (-.25, 9.15), (-1.05, 9.15), (-1.0, 8.75), (-.6, 8.55), (-.5, 8.0)], -.17, .34, LGL, 0)           # a carved bracket
    lathe([(4.3, .62), (0, .62)], LGD, rot=(0, 0, 22.5), n=8)
    plane([(4.4 * cos(rad(22.5 + 45 * k)), 4.4 * sin(rad(22.5 + 45 * k)), 9.15) for k in range(8)], LGB, (0, 0, -1))
    # copper roof: three bands that curve, seams on the corners
    prof = [(4.5, 9.45), (5.35, 9.35), (5.4, 9.6), (4.0, 10.55), (2.5, 11.5), (1.05, 12.45), (.7, 12.6)]
    ring = lambda r, z: [(r * cos(rad(22.5 + 45 * k)), r * sin(rad(22.5 + 45 * k)), z) for k in range(8)]
    grid([ring(r, z) for r, z in prof], lambda i, j: COPD if i < 2 else (COP, COPL, COP, COPD)[(j * 3 + i) % 4], 25, True)
    for k in range(8):
        sweep([Vector(ring(r, z + .03)[k]) for r, z in prof[2:]], [.17, .16, .15, .13, .1], COPL, 3, caps=False, angle=75)
    lathe([(.95, 12.4), (.95, 12.65), (.45, 12.85), (.35, 13.1), (.62, 13.45), (.55, 13.85), (0, 14.1)], [COPL, COPL, COP, COP, COPL, COP], n=8, angle=60)
    # inside: lamp, chair, roll of tickets
    rod((0, -.6, 9.15), (0, -.6, 8.2), .05, IRD, 3)
    lathe([(.16, 1.0), (.85, .5), (.9, .38)], GPD, (0, -.6, 7.3), n=8, angle=40)
    lathe([(0, .0), (.42, .12), (.5, .42)], "g_warm", (0, -.6, 7.3), n=8, angle=80)
    for s_ in SIDES:
        box((s_ * .75, .9, 2.9), (.2, .2, 4.6), LGB, 0, seg=1)
    xz(lifted([(-.95, 0), (.95, 0), (.95, .9), (.5, 1.35), (-.5, 1.35), (-.95, .9)], 4.9), .95, .16, LGD, .04)
    lathe([(.42, 0), (.42, .5), (0, .5)], "zflowO:jwaxy", (-1.0, -3.9, 5.07), n=6, angle=40)



def pole(a, b, r, m=LG, n=6, end=LGL):
    """A thin log: 24 to 30 triangles."""
    log(a, b, r, m, end, n, k=0) if r > .3 else sweep([a, b], r, m, n, angle=70)


def tower():
    """The lookout: four flights round the inside, a deck at 24, straw on top. The ground floor is open at the front right, where the stairs start."""
    P = 6.45
    for a in SIDES:
        for b in SIDES:
            lathe([(1.34, 0), (1.3, .2), (1.12, 2.1), (.95, 2.3), (0, 2.3)], [ZSD, ZS, ZSC, ZSL], (a * P, b * P, 0), (0, 0, 45), n=4, angle=30)
            log((a * P, b * P, 2.1), (a * P, b * P, 29.5), .56, rnd.choice((LG, LGB)), n=8, k=2)
            for z in (11.6, 23.3):
                wrap((a * P, b * P, z), .56, n=2, t=.16, seg=7)
    for i in range(4):                                       # the sides: front, right, back, left
        with turned(i * 90, 0):
            y = -6.95
            pole((-6.9, y, 23.3), (6.9, y, 23.3), .4, LGB, 7)
            pole((-6.9, y + .1, 11.6), (6.9, y + .1, 11.6), .34, LGB, 7)
            zs = [(12.1, 22.8)] + ([(2.9, 11.1)] if i > 1 else [])
            for z0, z1 in zs:                                # crossed logs, and nothing at the height of a head where people go in
                pole((-6.3, y, z0), (6.3, y, z1), .3, LG, 6)
                pole((6.3, y + .35, z0), (-6.3, y + .35, z1), .31, LGC, 6)
            pole((-6.6, y + .45, 29.3), (6.6, y + .45, 29.3), .36, LGB, 7)
    for i in range(4):                                       # the flights
        with at((0, 0, 6 * i), (0, 0, 90 * i)):
            an = math.degrees(math.atan2(6, 7))
            for x in (3.72, 6.72):
                box((x, 0, 2.62), (.28, 9.1, .78), LGB, 0, (an, 0, 0), seg=1)
            for j in range(7):
                box((5.22, -3 + j, (j + .5) * 6 / 7 + .02), (2.9, 1.02, .3), (LGC, LG, LGL)[(i + j) % 3], .07, seg=1)
            if i < 3:                                        # a rail towards the middle, the last flight comes up through the deck
                for y in (-3.3, 0, 3.3):
                    pole((3.6, y, (y + 3.5) * 6 / 7), (3.6, y, (y + 3.5) * 6 / 7 + 2.9), .13, LG, 4)
                pole((3.6, -3.7, 2.75), (3.6, 3.7, 9.1), .17, LGC, 5)
            for k in range(3):                               # the landing
                box((5.25, 4.08 + 1.17 * k, 5.72), (3.5, 1.1, .56), (LG, LGC, LGB)[(k + i) % 3], .07, seg=1)
    for k in range(7):                                       # the deck
        box((-2.75 + 1.5 * k, 1.75, 23.72), (1.44, 10.5, .56), (LGC, LG, LGL, LGB)[(k * 3) % 4], .07, seg=1)
    for k in range(2):
        box((-6.1 + 1.72 * k, 4.5, 23.72), (1.66, 5, .56), (LG, LGC)[k], .07, seg=1)
    for y in (-2.6, 2.2):
        box((1.75, y, 23.15), (10.4, .5, .6), LGD, 0, seg=1)
    for z, r in ((26.9, .24), (24.75, .17)):                   # rails at the back and the left
        pole((-6.3, 6.75, z), (6.3, 6.75, z), r, LGC, 6)
        pole((-6.75, 2.1, z), (-6.75, 6.3, z), r, LGC, 6)
    for k in range(10):
        pole((-5.4 + 1.2 * k, 6.75, 24.0), (-5.4 + 1.2 * k, 6.75, 26.9), .16, (LG, LGB)[k % 2], 5)
    for k in range(4):
        pole((-6.75, 2.2 + 1.15 * k, 24.0), (-6.75, 2.2 + 1.15 * k, 26.9), .16, (LG, LGB)[k % 2], 5)
    thatch((0, 0, 29.75), 7.1, 3.3, .6, 5, 26, .8, .7)
    for a, r in ((20, 7.5), (200, 7.5), (110, 7.4)):
        v = dirv(a) * r
        tuft((max(-6.3, min(6.3, v.x)), max(-6.3, min(6.3, v.y)), .0), 6, 1.2)


def reptiles():
    """A green hothouse: two lit windows with lizards' jungle behind them, and in the middle the dark room everybody can walk into."""
    def bay(x, w, deep, y):                                   # a terrarium: painted jungle, sand, branch, plants, lamp
        f = lambda px, pz, q=0.: (x + px, y - q, pz)
        h = 6.2
        plane([f(-w / 2, 2.4), f(w / 2, 2.4), f(w / 2, 2.4 + h), f(-w / 2, 2.4 + h)], "zgreen:zpaint", (0, -1, 0))
        box((x, y - deep / 2, 2.75), (w, deep, .7), "zsa:zsandy", .12, seg=1)
        s_ = rnd.choice(SIDES)
        sweep([f(-s_ * w * .42, 2.9, .2), f(-s_ * w * .18, 4.3, .34), f(s_ * .2, 5.0, .25), f(s_ * w * .25, 6.5, .3), f(s_ * w * .42, 6.9, .2)], [.34, .28, .24, .19, .1], LGC, 5, angle=75)
        sweep([f(0, 4.9, .25), f(-s_ * w * .12, 6.3, .3), f(-s_ * w * .3, 7.0, .25)], [.2, .16, .07], LGC, 4, angle=75)
        plane([f(-.5, 2.4 + h, .03), f(-w * .36, 3.0, .03), f(w * .36, 3.0, .03), f(.5, 2.4 + h, .03)], "zgreenL:zpaint", (0, -1, 0))
        for px, n, L, W in ((s_ * w * .33, 6, 3.6, .27), (-s_ * w * .36, 6, 2.7, .25), (s_ * w * .08, 5, 1.3, .2)):
            for i in range(n):                                 # a tuft of reed that stands flat against the wall
                t = rad(-38 + 76 * i / (n - 1) + rnd.uniform(-5, 5))
                l = L * (.62, 1.0, .8)[i % 3] * rnd.uniform(.9, 1.1)
                d, e = Vector((sin(t), 0, cos(t))), Vector((cos(t), 0, -sin(t)))
                o = f(px + (i - n / 2) * .1, 3.0, .06)
                m = Vector(o) + d * l * .5 + Vector((0, -deep * .5, 0))
                tip = Vector(o) + d * l + Vector((sin(t) * l * .45, -deep * .3, -l * .5 * abs(sin(t))))
                skin([((Vector(o), m - e * W / 2, m), (0, -1, 0)), ((Vector(o), m, m + e * W / 2), (0, -1, 0)), ((m - e * W / 2, tip, m), (0, -1, 0)), ((m, tip, m + e * W / 2), (0, -1, 0))], (GA, GAL, GAD, GAL)[i % 4], 30)
        lathe([(.0, .75), (.3, .55), (.8, 0), (.72, 0)], GPD, f(0, 7.75, deep * .5), n=8, angle=50)
        lathe([(0, -.25), (.42, -.12), (.5, .08)], "g_warm", f(0, 7.75, deep * .5), n=8, angle=80)
    def snake(x, y, z):
        pts = [(x + (1.5 - .17 * i) * cos(i * .95), y - .32 + .25 * sin(i * .95), z + .05 * i) for i in range(9)] + [(x + .2, y - .6, z + .85), (x + .75, y - .75, z + 1.0)]
        sweep(pts, [.1, .2, .26, .3, .3, .3, .3, .28, .26, .26, .2], "zsa:zhide", 6, angle=80)
    B = 1.5
    def wall(w, x=0., window=True):                            # one bay, looks to the front, its face at y 0
        with at((x, 0, 0)):
            pillows(-w / 2, w / 2, 0, B, 2.1, 1, ZCUT, .12, .18)
            box((0, .05, B + .12), (w, .5, .3), ZSL, .07, seg=1)
            hole(w, 7.9, B + .2, w - 1.5, 6.3, 2.3, 2.4, 0, .5, GP, GPL, n=4)
            rim = [Vector(p) for p in pane(w - 1.3, 6.4, 2.3, 2.5, -.06, 4)]
            sweep(rim[2:] + rim[:1], .13, GPL, 4, caps=False, angle=75)
            if window:
                box((0, -.1, 2.2), (w - .9, .45, .3), GPL, .06, seg=1)
            for s_ in SIDES:                                   # wrought corners
                scroll((s_ * (w / 2 - 1.5), -.08, 8.5), .5, IRL, .12, 1, 1.2, 30, 3, s_, n=6)
    def column(x, y, a):
        with at((x, y, 0), (0, 0, a)):
            box((0, 0, .9), (1.3, 1.3, 1.8), ZSC, .12, seg=1)
            box((0, 0, 5.4), (.9, .9, 7.4), GP, .1, seg=1)
            for z, q in ((2.1, 1.15), (8.3, 1.15), (9.15, 1.3)):
                box((0, 0, z), (q, q, .4), GPL, .07, seg=1)
            panel(0, 5.2, .6, 4.8, -.45, GPD, .1, .1)
    with at((0, -6.55, 0)):
        for s_ in SIDES:
            wall(7.9, s_ * 12.45)
            bay(s_ * 12.45, 6.5, .55, .45)
            plane([(s_ * 12.45 - 4, .5, 0), (s_ * 12.45 + 4, .5, 0), (s_ * 12.45 + 4, .5, 9.6), (s_ * 12.45 - 4, .5, 9.6)], GPD, (0, 1, 0))
            # the way in: brackets in the corners instead of an arch, sixteen stay free
            sweep([(s_ * 7.95, 0, 6.6), (s_ * 7.5, 0, 8.1), (s_ * 6.4, 0, 9.0), (s_ * 4.8, 0, 9.35)], [.16, .2, .2, .14], GPL, 4, angle=75)
            scroll((s_ * 7.25, 0, 8.75), .42, IRL, .12, 1, 1.2, 200, 3, s_, n=6)
        snake(12.45, .3, 3.1)
    for i in (1, 2, 3):                                        # sides and back: glass painted over, stone below
        with turned(i * 90, {1: 16.55, 2: 6.55, 3: 16.55}[i]):
            for x, w in ([(0, 12.2)] if i != 2 else [(-11.1, 11.1), (0, 11.1), (11.1, 11.1)]):
                with at((x, 0, 0)):
                    pillows(-w / 2, w / 2, 0, B, 2.4, 1, ZCUT, .12, .18)
                    box((0, .05, B + .12), (w, .5, .3), ZSL, 0, seg=1)
                    plane([(-w / 2, 0, B), (w / 2, 0, B), (w / 2, 0, 9.6), (-w / 2, 0, 9.6)], GP, (0, -1, 0))
                    plane([(-w / 2, .4, 0), (w / 2, .4, 0), (w / 2, .4, 9.6), (-w / 2, .4, 9.6)], GPD, (0, 1, 0))
                    k = 3
                    for j in range(k):
                        panel((j - 1) * w / 3, 5.5, w / 3 - .5, 6.4, 0, ("zpaneD:zpaint", "zpaneB:zpaint", "zpaneD:zpaint")[j], .1, .14)
    for x, y, a in [(s_ * 16.4, t * 6.3, 0 if t < 0 else 180) for s_ in SIDES for t in SIDES] + [(s_ * 8.35, -6.3, 0) for s_ in SIDES] + [(s_ * 5.55, 6.3, 180) for s_ in SIDES]:
        column(x, y, a)
    # inside: three cases in the back wall, somebody can stand before them
    with at((0, 6.1, 0)):
        for x in (-11.1, 0, 11.1):
            bay(x, 8.6, .45, 0)
            sweep([(x - 4.3, -.1, 2.3), (x + 4.3, -.1, 2.3), (x + 4.3, -.1, 8.5), (x - 4.3, -.1, 8.5)], .22, GPL, 4, closed=True, angle=70)
    plane([(-16.4, -6, .06), (16.4, -6, .06), (16.4, 6.3, .06), (-16.4, 6.3, .06)], ZSD, (0, 0, 1))
    # cornice and roof of glass
    for y, d in ((-6.75, 1.1), (6.75, 1.1)):
        box((0, y * .985, 9.72), (34.2, d, .5), GPL, .1, seg=1)
    for x in SIDES:
        box((x * 16.55, 0, 9.72), (1.0, 12.4, .5), GPL, .1, seg=1)
    prof = [(6.9, 9.9), (6.45, 10.9), (5.4, 11.8), (3.9, 12.35), (1.2, 12.6)]
    xs = [-16.9 + 33.8 * i / 12 for i in range(13)]
    def at_(x, r, z):                                          # the ends lean in as well
        q = (6.9 - r) * .75
        return Vector((max(-16.9 + q, min(16.9 - q, x)), 0, z))
    P3 = lambda x, r, z, s_: at_(x, r, z) + Vector((0, s_ * r, 0))
    for s_ in SIDES:
        for i in range(12):
            for k in range(4):
                a, b = prof[k], prof[k + 1]
                q = [P3(xs[i], *a, s_), P3(xs[i + 1], *a, s_), P3(xs[i + 1], *b, s_), P3(xs[i], *b, s_)]
                n_ = Vector((0, s_ * (a[1] - b[1] + .01), 0)) * -1 + Z * (a[0] - b[0])
                skin([(q, n_)], ("zpaneB:zpaint", "zpaneD:zpaint", "zpaneB:zpaint")[(i * 5 + k * 2) % 3], 40)
        for i in range(0, 13, 1):
            big = i % 4 == 0
            sweep([P3(xs[i], r, z + .04, s_) for r, z in prof], .2 if big else .1, GPL if big else GP, 3, caps=False, angle=70)
        rod(P3(-20, 5.4, 11.84, s_), P3(20, 5.4, 11.84, s_), .1, GP, 3)
        x_ = s_
        ends = [[Vector((x_ * (16.9 - (6.9 - r) * .75), y * r, z)) for y in (-1, -.34, .34, 1)] for r, z in prof]
        for k in range(4):
            for j in range(3):
                skin([((ends[k][j], ends[k][j + 1], ends[k + 1][j + 1], ends[k + 1][j]), Vector((x_, 0, .6)))], ("zpaneD:zpaint", "zpaneB:zpaint")[(j + k) % 2], 40)
        for j in (1, 2):
            sweep([v[j] + Vector((x_ * .04, 0, .04)) for v in ends], .1, GP, 3, caps=False, angle=70)
    box((0, 0, 12.6), (25.6, 2.5, .24), GPL, .06, seg=1)
    inner = [(6.7, 9.95), (5.3, 11.6), (1.2, 12.4)]
    grid_ = [[(-16.5 + (6.7 - r) * .75, -r, z), (16.5 - (6.7 - r) * .75, -r, z)] for r, z in inner] + [[(-16.5 + (6.7 - r) * .75, r, z), (16.5 - (6.7 - r) * .75, r, z)] for r, z in reversed(inner)]
    for a, b in zip(grid_, grid_[1:]):
        skin([((a[0], a[1], b[1], b[0]), Vector((0, 0, -1)))], GPD, 40)
    for s_ in SIDES:                                           # and the two gables, so that nobody sees the sky from inside
        g = [[Vector((s_ * (16.5 - (6.7 - r) * .75), y * r, z)) for y in SIDES] for r, z in inner]
        skin([((a[0], a[1], b[1], b[0]), Vector((-s_, 0, -.5))) for a, b in zip(g, g[1:])], GPD, 40)
    for k in range(25):                                        # the crest
        if abs(k - 12) > 1:
            lathe([(.07, 0), (.17, .3), (0, .62)], IR, (-12.3 + 1.025 * k, 0, 12.7), n=3)
    rod((-12.5, 0, 12.95), (12.5, 0, 12.95), .07, IR, 3)
    for s_ in SIDES:
        scroll((s_ * .55, 0, 13.05), .38, IRL, .12, -1, 1.2, 210, 4, s_, n=7)
        ivy([(s_ * 16.5, -7.05, .1), (s_ * 16.3, -7.1, 2.6), (s_ * 16.5, -7.05, 5.4)], 9, .7)
    lathe([(.12, 0), (.24, .3), (0, .8)], IRL, (0, 0, 12.7), n=5)


def hut():
    """The monkeys' house on its rocks: straw roof to sit on, log bridge, ropes, and the arm that holds the tyre."""
    for c, size, tris, f, seed in (((-3.2, 1.2, 0), (13.5, 11, 6.6), 620, 14, 3), ((5.2, 2.2, 0), (9.5, 10, 4.6), 420, 12, 7), ((-9.2, -3.6, 0), (4.6, 4.4, 3.0), 200, 10, 5), ((8.9, -4.6, 0), (4.0, 3.6, 2.3), 170, 10, 9), ((1.8, -5.6, 0), (4.4, 3.4, 1.9), 170, 10, 11)):
        stone(c, size, tris, ZS, f, .35, .5, .08, seed)
    D = 8.6                                                    # the deck
    H = 4.3
    for a in SIDES:
        for b in SIDES:
            log((a * H * 1.06, b * H * 1.06, 0), (a * H, b * H, 15.1), .55, rnd.choice((LG, LGB)), n=8, k=1)
            wrap((a * H, b * H, D - .7), .55, n=3, t=.16, seg=7)
            wrap((a * H, b * H, 14.1), .55, n=2, t=.16, seg=7)
    for s in SIDES:
        log((-5.6, s * H, D - .7), (5.6, s * H, D - .7), .42, LGB, n=7, k=0)
        log((s * H, -5.4, 14.3), (s * H, 5.4, 14.3), .36, LGB, n=7, k=0)
        log((-5.2, s * H, 13.9), (5.2, s * H, 13.9), .36, LGC, n=7, k=0)
    for k in range(8):
        box((-4.55 + 1.3 * k, 0, D - .1), (1.22, 10.4, .44), (LGC, LG, LGL, LGB)[(k * 3) % 4], .08, seg=1)
    # half a cabin at the back, a rail at the front
    for x, y, w, a in ((0, 3.9, 8.0, 0), (-3.9, 1.6, 4.6, 90), (3.9, 1.6, 4.6, 90)):
        with at((x, y, 0), (0, 0, a)):
            n = round(w / .8)
            for k in range(n):
                box((-w / 2 + w / n * (k + .5), 0, D + 2.7), (w / n - .05, .34, 5.1), (LG, LGB, LGC)[(k * 2) % 3], .05, seg=1)
    with at((0, 0, 0)):
        for z, r in ((D + 2.5, .22), (D + .75, .16)):
            pole((-H, -H, z), (H, -H, z), r, LGC, 6)
            for s in SIDES:
                pole((s * H, -H, z), (s * H, -.6, z), r, LGC, 6)
        for k in range(7):
            pole((-3.3 + 1.1 * k, -H, D + .1), (-3.3 + 1.1 * k, -H, D + 2.5), .16, (LG, LGB)[k % 2], 5)
        for s in SIDES:
            for y in (-3.1, -1.9):
                pole((s * H, y, D + .1), (s * H, y, D + 2.5), .16, LG, 5)
    thatch((0, 0, 14.9), 6.7, 2.75, 3.0, 4, 24, .8, .35)
    # the arm with the tyre: the hinge is at (0, -9, 13)
    log((0, 1.5, 13.25), (0, -9.35, 13.25), .42, LG, n=7, k=1)
    log((0, -H - .1, 9.2), (0, -7.4, 13.1), .3, LGC, n=6, k=0)
    wrap((0, -9.0, 13.25), .42, (0, 1, 0), 2, .15, seg=7)
    # bridges to the posts at both sides
    for x, y, h in ((-11.1, -5.2, 7.2), (-11.1, 4.6, 12.4), (11.1, -2.6, 15.6), (11.1, 5.6, 9.6)):
        log((x, y, 0), (x, y, h), .52, rnd.choice((LG, LGB, LGC)), n=8, k=1)
        wrap((x, y, h - 1.2), .52, n=3, t=.16, seg=7)
    log((-11.4, -5.2, 6.1), (-4.0, -4.4, 8.3), .4, LGC, n=7, k=1)
    log((11.3, -2.6, 14.3), (4.0, -4.0, 13.0), .36, LGC, n=7, k=1)
    log((-11.1, -5.9, 5.4), (-11.1, 5.2, 6.4), .34, LG, n=6, k=0)
    log((11.1, -3.2, 8.2), (11.1, 6.2, 8.4), .34, LG, n=6, k=0)
    sag((-11.1, 4.6, 11.3), (-4.4, 4.2, 13.6), 1.7, .15)
    sag((-11.1, 4.6, 11.0), (-11.1, -5.2, 6.4), 1.3, .15)
    sag((11.1, 5.6, 8.6), (4.4, 4.2, 13.6), 1.4, .15)
    a, b = Vector((10.9, 1.8, 8.5)), Vector((4.6, 1.2, 8.5))     # a rope bridge with boards
    for dy in (-.9, .9):
        sag(a + Vector((0, dy, 0)), b + Vector((0, dy, 0)), .9, .12)
        sag(a + Vector((0, dy, 2.0)), b + Vector((0, dy, 2.0)), .9, .1)
    for k in range(7):
        t = (k + .5) / 7
        box(a.lerp(b, t) - Z * (.9 * sin(pi * t) - .1), (.7, 2.0, .2), (LGC, LGL, LG)[k % 3], 0, (0, rnd.uniform(-5, 5), 0), seg=1)
        if k % 2:
            for dy in (-.9, .9):
                q = a.lerp(b, t) - Z * (.9 * sin(pi * t)) + Vector((0, dy, 0))
                rod(q, q + Z * 2.0, .06, ROPE, 3)
    for x, y, n, L in ((-10.8, -7.0, 7, 1.6), (-6.4, -7.0, 7, 1.5), (5.6, -7.0, 7, 1.6), (10.8, -6.6, 6, 1.4), (-10.8, 1, 6, 1.4), (10.7, 2.0, 6, 1.5), (-4, 7.8, 7, 1.6), (5, 8, 6, 1.5), (-.8, -7.4, 6, 1.2)):
        tuft((x, y, 0), n, L, .2)


def tyre():
    """An old tyre on twelve studs of rope. The origin is its underside, the rope ends in the hinge."""
    with at((0, 0, 1.95), (90, 0, 0)):
        lathe([(1.02, -.5), (1.3, -.66), (1.75, -.6), (1.95, -.34), (1.95, .34), (1.75, .6), (1.3, .66), (1.02, .5), (1.02, -.5)], ["ztyre:zglossy", "ztyreL:zglossy", "ztyreL:zglossy", "ztyre:zglossy", "ztyreL:zglossy", "ztyreL:zglossy", "ztyre:zglossy", "ztyre:zglossy"], n=16, angle=50)
    with at((0, 0, 3.45)):
        torus((0, 0, 0), .78, .17, ROPE, (0, 90, 0), n=8, k=4)
    twist((0, 0, 4.2), (0, 0, 12.1), .17, ROPE, 1.2, k=3)
    lathe([(.17, -.25), (.34, -.1), (.34, .1), (.17, .25)], ROPE, (0, 0, 4.35), n=6, angle=80)
    torus((0, 0, 12.0), .3, .12, ROPE, (0, 90, 0), n=6, k=3)


def sign():
    """Who lives here: two posts, a carved board under a little straw roof, with a paw on it."""
    for s in SIDES:
        log((s * 2.35, 0, 0), (s * 2.35, 0, 5.1), .3, LG, n=8, k=1)
        stone((s * 2.35, -.1, 0), (1.15, 1.35, .7), 60, ZS, 9, .3, .5, .05, 4 + s)
        for z in (1.85, 4.2):
            wrap((s * 2.35, 0, z), .3, n=2, t=.11, seg=7)
    for k, m in enumerate((LGC, LGL, LGC)):
        box((.05 * (k - 1), -.32, 1.95 + .9 * k), (4.9 - .15 * (k % 2), .34, .86), m, .08, seg=1)
    xz([(-1.95, 2.0), (1.95, 2.0), (1.95, 3.75), (-1.95, 3.75)], -.48, .1, GP, .04)
    with at((-1.15, -.6, 2.8)):
        dome((0, 0, -.18), (.42, .1, .34), "zcream:zpaint", 8, 1)
        for x, z in ((-.5, .22), (-.18, .46), (.18, .46), (.5, .22)):
            dome((x, 0, z), (.15, .08, .2), "zcream:zpaint", 6, 1)
    for k, w in enumerate((2.0, 1.7, 1.2)):
        box((-.3 + w / 2, -.61, 3.35 - .42 * k), (w, .07, .2), "zcream:zpaint", 0, seg=1)
    log((-2.85, 0, 5.05), (2.85, 0, 5.05), .22, LGB, n=6, k=0)
    for s in SIDES:                                            # the roof of straw, two slopes
        for l in range(3):
            y0, z0, y1, z1 = .98 - .3 * l, 4.72 + .3 * l, .62 - .3 * l, 5.35 + .27 * l
            n = 13
            low = [(-2.95 + 5.9 * i / (n - 1), s * y0, z0 - (.16 if i % 2 else 0) + rnd.uniform(-.04, .04)) for i in range(n)]
            top = [(-2.95 + 5.9 * i / (n - 1), s * max(0, y1), min(5.95, z1)) for i in range(n)]
            bot = [(x, y * .8, z + .12) for x, y, z in low]
            for i in range(n - 1):
                m = (TH, THB, THL)[(i * 5 + l) % 3]
                skin([((low[i], low[i + 1], top[i + 1], top[i]), (0, s, .8))], m, 45)
                if l == 0:
                    skin([((low[i], low[i + 1], (top[i + 1][0], 0, 5.3), (top[i][0], 0, 5.3)), (0, 0, -1))], THD, 45)
    for s in SIDES:
        skin([(((s * 2.95, -.95, 4.75), (s * 2.95, .95, 4.75), (s * 2.95, 0, 5.9)), Vector((s, 0, 0)))], THD, 30)
    sweep([(-3.0, 0, 5.9), (0, 0, 5.95), (3.0, 0, 5.9)], .14, THL, 5, angle=60)
    for x, y in ((-1.7, .3), (1.5, -.25), (.2, .35)):
        tuft((x, y, 0), 6, .85, .12)


MODELS = {"ZooBooth": booth, "LookoutTower": tower, "ReptileHouse": reptiles, "MonkeyHut": hut, "MonkeyTyre": tyre, "HabitatSign": sign}
