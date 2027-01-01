"""Houses of the zoo: ticket booth, lookout, reptile house, monkey hut, and the sign of an enclosure."""
from zookit import *  # noqa: F403

SEAT = ("zseat:zlog", "zseatB:zlog")
COP, COPD, COPL = "zcop:zpaint", "zcopD:zpaint", "zcopL:zpaint"


def lifted(pts, z):
    return [(x, q + z) for x, q in pts]


def pane(w, h, z, r, y=0., n=3):
    """Outline of a window with a round top in a wall that looks to the front."""
    return [(x, y, q + z) for x, q in arch(w, h, min(r, w / 2 - .01), n)]


def hole(W, H, z, w, h, z0, r, y, deep, m, m2, n=3, back=None):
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


MODELS = {"ZooBooth": booth}
