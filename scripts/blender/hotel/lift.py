"""The brass lift, its small sister, the folding gate and the hand of the dial."""
from hotelkit import *  # noqa: F403

PAT, PATD = "hpat:enamel", "hpatD:enamel"


def column(x, y, z0, z1, r, m=BRASS, n=10, rings=True):
    lathe([(r * 1.5, z0), (r * 1.5, z0 + .45), (r * 1.15, z0 + .7), (r, z0 + .9), (r * .86, z1 - .9), (r * 1.1, z1 - .7), (r * 1.45, z1 - .35), (r * 1.45, z1), (0, z1)], m, (x, y, 0), n=n, angle=40)
    for z in (z0 + 1.6, z1 - 1.5) if rings else ():
        torus((x, y, z), r * .98, r * .2, BRASSL, n=n, k=4)


def finial(x, y, z, k=1.0):
    lathe([(.55 * k, z), (.62 * k, z + .3 * k), (.25 * k, z + .55 * k), (.5 * k, z + .95 * k), (.55 * k, z + 1.25 * k), (.2 * k, z + 1.6 * k), (.1 * k, z + 1.75 * k)], BRASS, (x, y, 0), n=8, angle=50)
    ball_((x, y, z + 1.95 * k), .26 * k, BRASSL)


def rosette(x, z, y, r):
    """A gilt eight-pointed flower on a panel that shows towards -y."""
    pts = [((r if i % 2 == 0 else r * .5) * cos(pi * i / 8), (r if i % 2 == 0 else r * .5) * sin(pi * i / 8)) for i in range(16)]
    plate(pts, .1, BRASS, (x, y, z), (90, 0, 0), .03, 1)
    ball_((x, y - .12, z), r * .24, BRASSL)


def side_panels(length):
    """One outer wall, written as seen from outside on the plane y 0: two tall arched panes behind brass bars over low panels."""
    half = length / 2
    for s in (-1, 1):
        x = s * half / 2
        w = half - .7
        o = [(x + px, z) for px, z in arched(w, 3.3, 8.3, 1.5, 8)]
        xz(o, -.02, .1, "hblack:ceramic", 0)
        sweep([(px, -.16, z) for px, z in o[1:] + o[:2]], .16, BRASS, 4, caps=False)
        for k in (-.25, 0, .25):
            B((x + k * w, -.15, 6.2), (.09, .08, 5.8), BRASSD, 0)
        for z in (5.0, 8.2):
            B((x, -.15, z), (w, .08, .12), BRASSD, 0)
        for k in range(5):
            a = pi * (k + .5) / 5
            rod((x, -.15, 8.3), (x + cos(a) * w * .47, -.15, 8.3 + sin(a) * 1.4), .05, BRASSD, 3)
        B((x, -.04, 1.6), (w, .14, 2.2), PATD, 0)
        frame(x, 1.6, w + .2, 2.4, -.06, BRASS, .12, .12)
        rosette(x, 1.6, -.12, min(w * .25, .8))


def fan(y, z, r, hood, n=18):
    """The half-round dial: cream segments between brass spokes, a brass ring and a thick hood arch. y is its face."""
    at_ = lambda q, a, d=0.: (q * cos(a), y + d, z + q * sin(a))
    for i in range(n):
        a, b = pi * i / n, pi * (i + 1) / n
        face([at_(.55, a), at_(r, a), at_(r, b), at_(.55, b)], "hivory:ceramic" if i % 2 else "hcream:ceramic")
    face([(.55 * cos(pi * i / 8), y - .01, z + .55 * sin(pi * i / 8)) for i in range(9)], BRASSD)
    for i in range(1, 9):
        a = pi * i / 9
        rod(at_(r * .62, a, -.03), at_(r * .97, a, -.03), .05, BRASSD, 3)
    for q, t, m in ((r * .62, .05, BRASSD), (r + .1, .2, BRASSL), (hood, .34, BRASS)):
        sweep([at_(q, pi * i / 20, -.02 if q < r else .05) for i in range(21)], t, m, 6 if t > .1 else 3, caps=t > .1)
    xz([(hood * cos(pi * i / 20), z + hood * sin(pi * i / 20)) for i in range(21)], y + 1.2, 1.17, PATD, 0)


def liftlamp(y, z, r):
    """The warm lamp under the lintel."""
    lathe([(r * 1.25, -.02), (r * 1.05, .2), (r * .35, .34), (0, .36)], BRASS, (0, y, z), n=10)
    ico((0, y, z - .06), (r, r, r * .62), GLOW, 1)


def column(x, y, r, n=10):
    """A round column with a square plinth, two ring collars and a moulded capital, up to the cornice."""
    B((x, y, .28), (r * 2, r * 2, .56), BRASSD, 0)
    lathe([(r * .98, .56), (r * .98, .8), (r * .78, 1.0), (r * .82, 1.25), (r * .72, 9.9), (r * .85, 10.0), (r * .76, 10.2), (r, 10.5), (r, 10.65)], BRASS, (x, y, 0), n=n, angle=35)
    for z in (3.65, 7.3):
        lathe([(r * .76, z - .26), (r * .98, z - .1), (r * .98, z + .1), (r * .76, z + .26)], BRASSL, (x, y, 0), n=n, angle=35)
    B((x, y, 10.8), (r * 2, r * 2, .3), BRASSL, 0)


def urn(x, y, z):
    """The tall finial over a cluster."""
    lathe([(.6, z), (.62, z + .25), (.25, z + .5), (.62, z + 1.0), (.68, z + 1.35), (.28, z + 1.7), (.16, z + 2.0), (.34, z + 2.25), (.1, z + 2.55), (.06, z + 2.9)], BRASS, (x, y, 0), n=10, angle=45)
    ball_((x, y, z + 3.0), .2, BRASSL)


def cornice(x, y, z0, z1, m):
    """One step of the cornice. It comes forward over the corner clusters and steps back between them."""
    inx, iny, b = .35, .35, 2.7
    q = [(x - inx, y - b), (x, y - b), (x, y - .5), (x - .5, y), (x - b, y), (x - b, y - iny)]     # one corner, from the side to the front
    pts = q + [(-a, c) for a, c in q[::-1]] + [(-a, -c) for a, c in q] + [(a, -c) for a, c in q[::-1]]
    plate(pts, z1 - z0, m, (0, 0, z0), b=0)


def chamfered(x, y, c):
    """The plan of the lift with its corners taken off."""
    return [(-x + c, -y), (x - c, -y), (x, -y + c), (x, y - c), (x - c, y), (-x + c, y), (-x, y - c), (-x, -y + c)]


def shaft(x, y, z1, r, m=BRASS):
    """A slim column with rings."""
    lathe([(r * 1.6, 0), (r * 1.6, .5), (r, .8), (r * .85, z1 - .7), (r * 1.6, z1 - .2), (r * 1.6, z1)], m, (x, y, 0), n=8, angle=40)
    for z in (2.9, 7.6):
        cyl((x, y, z), r * 1.45, .3, BRASSL, b=0, n=8)


def vault():
    """One low broad vault over the whole roof: dark mesh panels between brass ribs."""
    n, z0, high = 16, 12.05, 6.5
    levels = (0, 17, 34, 50, 65, 78, 86)

    def spot(i, p, lift=1.0):
        t = 2 * pi * (i + .5) / n
        k = cos(rad(p)) ** .75
        e = 2 / (3.4 - 1.2 * p / 90)                     # square at the eaves, round at the crown
        c, q = cos(t), sin(t)
        return (9.35 * k * math.copysign(abs(c) ** e, c) * lift, 7.35 * k * math.copysign(abs(q) ** e, q) * lift, z0 + high * sin(rad(p)) * lift)

    bm = bmesh.new()
    rows = [[bm.verts.new(spot(i, p)) for i in range(n)] for p in levels]
    top = bm.verts.new((0, 0, z0 + high))
    for lo, hi in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((lo[i], lo[(i + 1) % n], hi[(i + 1) % n], hi[i]))
    for i in range(n):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], top))
    emit(bm, "hpatD:enamel", 35)
    for i in range(n):
        sweep([spot(i, p, 1.012) for p in levels] + [(0, 0, z0 + high + .08)], .4, BRASS, 4, caps=False)
        ico(spot(i, 3, 1.03), .48, BRASSL, 1)
        for lo, hi in zip(levels[:5], levels[1:6]):      # the mesh
            for a, b in ((i, i + 1), (i + 1, i)):
                rod(spot(a, lo, 1.014), spot(b, hi, 1.014), .045, BRASSD, 3)
    for p in (0, 50):
        sweep([spot(i, p, 1.016) for i in range(n)] + [spot(0, p, 1.016)], .34 if p == 0 else .24, BRASS, 4, caps=False)
    lathe([(1.5, 18.35), (1.3, 18.65), (.6, 18.8), (.35, 19.05), (.5, 19.3), (.2, 19.55), (0, 19.7)], BRASS, n=10)


def darker():
    """Browner brass for the big lift, the light gold only on rings, beads and lips."""
    swap = {BRASS: "hbrassP:brass", BRASSL: BRASS}
    for i, (p, n, m, g) in enumerate(kit.TRIS):
        kit.TRIS[i] = (p, n, swap.get(m, m), g)


def brasslift():
    # floor and threshold
    for i in range(6):
        for j in range(6):
            span(-6 + i * 2, -4 + i * 2, -6 + j * 2, -4 + j * 2, 0, .14, MARB if (i + j) % 2 else MARBD, 0)
    span(-4.1, 4.1, -8, -6, 0, .16, BRASSD, .03)
    for i in range(3):
        span(-4, 4, -7.6 + i * .55, -7.4 + i * .55, .16, .2, BRASSL, 0)
    # walls: patinated enamel outside, walnut inside, the outer corners taken off
    for s in (-1, 1):
        pts = [(6.15, -7.75), (8.45, -7.75), (9.75, -6.45), (9.75, 6.45), (8.45, 7.75), (6.15, 7.75)]
        plate([(s * x, y) for x, y in pts], 11, PAT, b=0)
        span(*sorted((s * 6.0, s * 6.15)), -6, 6, 0, 11, WAL, 0)
        span(*sorted((s * 4.3, s * 6.15)), -7.75, -6.1, 0, 11, PAT, .06)       # beside the gate
        span(*sorted((s * 4.3, s * 6.0)), -6.1, -6.0, 0, 11, WAL, 0)
        with at((s * 9.75, 0, 0), (0, 0, s * 90)):
            side_panels(10.8)
        with at((s * 6.45, -7.75, 0)):                   # the front between the columns
            B((0, -.02, 5.95), (1.4, .14, 7.4), PATD, 0)
            frame(0, 5.95, 1.6, 7.6, -.05, BRASS, .18, .16)
            rosette(0, 7.6, -.12, .55)
            rosette(0, 4.2, -.12, .55)
            frame(0, 1.6, 1.6, 2.4, -.05, BRASS, .18, .16)
            rosette(0, 1.6, -.1, .5)
        column(s * 9.25, -7.25, .7)                      # three at each front corner
        column(s * 8.05, -7.42, .55, 8)
        column(s * 9.42, -6.05, .55, 8)
        column(s * 9.25, 7.25, .7)                       # two at each back corner
        column(s * 9.42, 6.05, .55, 8)
        urn(s * 9.25, -7.25, 12.1)
        urn(s * 9.25, 7.25, 12.1)
        for y in (-3, 3):                                # walnut panelling inside
            with at((s * 6.0, y, 0), (0, 0, -s * 90)):
                frame(0, 6.6, 4.6, 6.2, 0, BRASSD, .1, .08)
                frame(0, 1.9, 4.6, 2.2, 0, WALL, .16, .08)
        rod((s * 5.7, -5.8, 3.6), (s * 5.7, 5.8, 3.6), .12)
        for y in (-4, 0, 4):
            rod((s * 6.05, y, 3.6), (s * 5.7, y, 3.6), .08, BRASS, 4)
        shaft(s * 4.45, -7.62, 9.2, .28)
        shaft(s * 5.3, -7.66, 10.95, .3)
    span(-6.2, 6.2, 6.15, 7.75, 0, 11, PAT, 0)
    span(-6, 6, 6, 6.15, 0, 11, WAL, 0)
    for x in (-3, 3):
        with at((x, 6, 0)):
            frame(0, 6.6, 4.6, 6.2, 0, BRASSD, .1, .08)
            frame(0, 1.9, 4.6, 2.2, 0, WALL, .16, .08)
    with at((0, 7.75, 0), (0, 0, 180)):
        side_panels(12)
    rod((-5.8, 5.7, 3.6), (5.8, 5.7, 3.6), .12)
    for x in (-3, 0, 3):
        rod((x, 6.05, 3.6), (x, 5.7, 3.6), .08, BRASS, 4)
    # lintel and its lamp
    span(-4.3, 4.3, -7.75, -6.1, 9.1, 11, PAT, .06)
    span(-4.3, 4.3, -7.95, -7.7, 9.0, 9.35, BRASS, .05)
    frame(0, 10.15, 7.8, 1.4, -7.75, BRASS, .1, .12)
    for i in range(7):
        rosette(-3.6 + 1.2 * i, 10.3, -7.86, .48)
    liftlamp(-7.85, 9.35, .8)
    lathe([(0, 10.72), (1.3, 10.8), (1.5, 11.0)], GLOW, n=12, inside=True)
    torus((0, 0, 10.95), 1.55, .14, BRASS, n=16, k=4)
    # brass courses around the sides
    for s in (-1, 1):
        for z in (.35, 2.95):
            span(*sorted((s * 9.7, s * 9.95)), -5.5, 5.5, z - .13, z + .13, BRASS, 0)
            span(*sorted((s * 4.6, s * 7.6)), -7.98, -7.72, z - .13, z + .13, BRASS, 0)
    # the cornice in three steps
    cornice(9.78, 7.78, 10.95, 11.3, BRASS)
    cornice(9.88, 7.88, 11.3, 11.62, PATD)
    cornice(9.93, 7.93, 11.62, 11.82, BRASSL)
    cornice(10, 8, 11.82, 12.12, BRASS)
    for i in range(17):
        x = -8.0 + i
        if 4.6 < abs(x) < 7:
            ball_((x, -7.55, 11.46), .17, BRASSL)
    for i in range(13):
        for s in (-1, 1):
            ball_((s * 9.55, -5.0 + i * .83, 11.46), .17, BRASSL)
    vault()
    fan(-8.0, 12.45, 3.8, 4.45)
    span(-4.8, 4.8, -8.0, -6.8, 12.05, 12.45, BRASS, .08)
    finial(0, -7.4, 17.05, .85)                             # the crest on the hood
    for s in (-1, 1):
        sweep(curve([(s * .35, -7.7, 17.15), (s * 1.3, -7.7, 17.75), (s * 2.1, -7.7, 17.25), (s * 1.6, -7.7, 16.85), (s * 1.3, -7.7, 17.2)], 4), .18, BRASS, 5)
    for i in range(5):
        a = pi * (i + .5) / 5
        rod((0, -7.95, 17.05), (cos(a) * 1.0, -7.95, 17.05 + sin(a) * .95), .14, BRASSL, 4)
    darker()


def liftdoor():
    for s in (-1, 1):
        span(*sorted((s * 4.5, s * 6.0)), -1.75, 2.0, 0, 9.0, PAT, .08)
        with at((s * 5.25, -1.75, 0)):
            B((0, -.02, 5.0), (1.1, .1, 6.4), PATD, 0)
            frame(0, 5.0, 1.2, 6.6, -.03)
        shaft(s * 4.75, -1.8, 9.0, .24)
        B((s * 4.3, -1.4, 4.5), (.22, .5, 9.0), BRASSD, .04)
        for z in (.35, 2.4):
            B((s * 5.3, -1.8, z), (1.35, .2, .24), BRASS, 0)
        lathe([(.3, 0), (.34, .2)], BRASS, (s * 5.4, -1.75, 7.2), (90, 0, 0), n=8)
        ball_((s * 5.4, -1.98, 7.2), .24, GLOW)
        lathe([(.34, 9.4), (.18, 9.65), (.3, 9.95), (0, 10.25)], BRASS, (s * 5.3, -1.4, 0), n=6)
    span(-4.5, 4.5, 1.65, 2.0, 0, 9.0, WALD, 0)
    for x in (-2.25, 2.25):
        frame(x, 5.6, 3.8, 5.6, 1.65, BRASSD, .1, .08)
        frame(x, 1.5, 3.8, 2.0, 1.65, WALL, .14, .08)
    rod((-4.5, 1.35, 3.3), (4.5, 1.35, 3.3), .09)
    ico((0, 1.5, 8.1), .42, GLOW, 1)
    span(-4.2, 4.2, -1.6, 1.7, 0, .12, MARBD, .02)
    span(-6, 6, -1.9, 1.95, 9.0, 9.45, BRASS, .06)
    span(-4.6, 4.6, -.8, 1.8, 9.45, 10.7, PAT, .08)
    span(-4.9, 4.9, -1.0, 2.0, 10.7, 11.0, BRASS, .08)
    fan(-2.0, 9.55, 3.2, 3.6, 18)


def liftgate():
    """Centred on its middle: 8 wide, 9 high."""
    n = 8
    for i in range(n + 1):
        x = -3.9 + 7.8 * i / n
        B((x, 0, 0), (.2, .22, 9.0), BRASS, .05)
    for i in range(n):
        x0, x1 = -3.9 + 7.8 * i / n, -3.9 + 7.8 * (i + 1) / n
        for r in range(4):
            z0, z1 = -4.3 + r * 2.15, -4.3 + (r + 1) * 2.15
            for a, b, y in (((x0, z0), (x1, z1), -.1), ((x0, z1), (x1, z0), .1)):
                d = Vector((b[0] - a[0], 0, b[1] - a[1]))
                with at(((a[0] + b[0]) / 2, y, (a[1] + b[1]) / 2), (0, degrees(math.atan2(d.x, d.z)), 0)):
                    box((0, 0, 0), (.11, .08, d.length), BRASSL, 0, seg=1)
    for z in (-4.35, 4.35):
        B((0, 0, z), (8.0, .34, .3), BRASSD, .06)
    B((3.5, -.2, -.2), (.4, .16, 1.2), BRASSD, .05)


def lifthand():
    """Turns around its origin. At zero it points left (-X), 3 long."""
    m = "hwalD:walnut"
    xz([(-2.3, -.1), (.55, -.13), (.55, .13), (-2.3, .1)], .06, .12, m, 0)
    xz([(-3.0, 0), (-2.25, -.3), (-2.25, .3)], .07, .14, m, 0)
    torus((.62, 0, 0), .17, .06, m, (90, 0, 0), 8, 4)
    cyl((0, 0, 0), .3, .24, BRASSL, (90, 0, 0), .04, 10)


import math
from math import degrees
LIFT = {"BrassLift": brasslift, "LiftDoor": liftdoor, "LiftGate": liftgate, "LiftHand": lifthand}
