"""The diving tower with its three platforms and free stairs, and its top, which comes off."""
from poolkit import *  # noqa: F403
from solids import LANES, LEVELS, RUN

N = 14                                                       # steps of a flight
HALF = 1.62                                                  # of its width


def flight(z0, y, way):
    """Twelve studs up along x, way 1 to the right. A sawtooth of concrete with a worn light edge on every step."""
    run, rise = 2 * RUN / N, 12 / N
    top = []
    for i in range(N):
        x = -RUN + i * run
        top += [(x, z0 + i * rise), (x, z0 + (i + 1) * rise)]
    pts = top + [(RUN, z0 + 12)]
    low = [(RUN, z0 + 12 - .85), (RUN - .7, z0 + 12 - 1.45), (-RUN + 1.55, z0 + .0 if z0 == 0 else z0 - .05)]
    if z0:
        low = [(RUN, z0 + 12 - .85), (RUN - .7, z0 + 12 - 1.45), (-RUN + .4, z0 - .8), (-RUN, z0 - .8)]
    full = pts + low
    q = lambda s, yy: [Vector((s * p[0], yy, p[1])) for p in full]
    F_, B_ = q(way, y - HALF), q(way, y + HALF)
    faces = []
    from mathutils.geometry import tessellate_polygon
    tri = tessellate_polygon([[Vector((p[0], p[1], 0)) for p in full]])
    for t in tri:
        faces += [([F_[i] for i in t], Vector((0, -1, 0))), ([B_[i] for i in t], Vector((0, 1, 0)))]
    skin(faces, CON, 5)
    mid = Vector((0, y, z0 + 6))
    steps, under = [], []
    for i in range(len(full)):
        a, b = i, (i + 1) % len(full)
        d = F_[b] - F_[a]
        n = Vector((-d.z, 0, d.x)) * way                     # left of the way round is outside
        (steps if i < len(pts) - 1 else under).append(((F_[a], F_[b], B_[b], B_[a]), n))
    skin(steps, CONL, 5), skin(under, COND, 20)
    for i in range(N):                                       # brass nosings, a few are lost
        if rnd.random() < .12:
            continue
        x, z = (-RUN + i * run) * way, z0 + (i + 1) * rise
        plank((x + .07 * way, y, z + .0), (.2, HALF * 2 - .3, .07), BRD if i % 3 else BR, 0)
    for s in SIDES:
        yy = y + s * (HALF - .12)
        a, b = Vector((-RUN * way, yy, z0 + rise)), Vector((RUN * way - run * way, yy, z0 + 12))
        rail([a, b], 3.3, step=3.9)


def slabs(z, s):
    """Landing and walkway of one storey, both on the side s."""
    h = .8
    pts = [(7, 8.8), (11, 8.8), (11, -5.4), (3.5, -5.4), (3.5, -1.4), (7, -1.4)]
    pts = [(s * x, y) for x, y in pts]
    plate(pts, h, CON, (0, 0, z - h), b=.1, seg=1)
    t = .86                                                  # mint tiles that do not slip, and a coral line along the edge
    for x0, x1, y0, y1 in ((7.15, 10.85, -1.3, 8.6), (3.6, 10.85, -5.25, -1.5)):
        nx, tx = fit(x1 - x0, t)
        ny, ty = fit(y1 - y0, t)
        left = min(s * x0, s * x1)
        tiles((left, y0, z), (1, 0, 0), (0, 1, 0), nx, ny, tx, ty, lambda i, j, nx=nx, ny=ny: "M" if i in (0, nx - 1) or j in (0, ny - 1) else "C", lift=.03, miss=.015)
    r = lambda p: [(s * x, y, z) for x, y in p]
    rail(r([(7.15, 8.62), (10.8, 8.62), (10.8, -5.2), (3.7, -5.2)]), 3.4, ends=(True, False))
    rail(r([(6.9, 1.55), (6.9, -1.55), (2.75, -1.55)]), 3.4, ends=(True, False))


def board(z, tip=-9.0, back=-2.6, w=3.5):
    """A platform: concrete that gets thinner towards its end, a mint mat on it, a coral edge."""
    side = [(back, z - .12), (tip, z - .12), (tip, z - .75), (tip + .35, z - .95), (back - 1.2, z - 1.7), (back, z - 3.1)]
    for x0, x1 in ((-w + .1, w - .1),):
        yz(side, x0, x1 - x0, CON, .1)
    span(-w, w, tip - .02, back, z - .2, z, MI, .05)
    span(-w - .03, w + .03, tip - .08, tip + .5, z - .24, z + .035, CO, .05)
    for k in range(9):                                       # grooves
        y = tip + .95 + k * .58
        plank((0, y, z + .012), (w * 2 - .7, .13, .05), MID, 0)


def divingtower():
    top = LEVELS[2] - .8
    # the slab that carries everything, its corners chipped
    box((0, -.6, (top + 3.6) / 2), (5, 4.4, top - 3.6), CON, .22, seg=2)
    tilebox(-2.62, 2.62, -2.92, 1.72, 0, 3.6, .72, bands("MMRC", "C"), miss=.02)
    for z in (8.3, 16.1, 20.3, 28.1, 32.3):                  # joints of the formwork
        for y, rot in ((-2.81, 0), (1.61, 180)):
            with at((0, y, z), (0, 0, rot)):
                plank((0, 0, 0), (4.5, .05, .09), CONI, 0)
        for s in SIDES:
            with side(s * 2.51, -.6, z):
                plank((0, 0, 0), (3.9, .05, .09), CONI, 0)
    for z in (6, 10, 14, 18, 22, 26, 30, 34):                # holes of the anchors
        for s in SIDES:
            for y in (-1.9, .7):
                with side(s * 2.5, y, z):
                    disc((0, -.012, 0), .16, CONI, 8)
    for i in range(5):                                       # steel where the top broke off or will
        bar((-1.8 + i * .9, -.6, top - .2), (-1.8 + i * .9, -.5, top + .5), .12, RU)
    # a gauge up the front: coral and mint, one field for each two studs
    for i in range(15):
        z = 4.3 + i * 2
        if any(l - 3.2 < z + .7 and z - .7 < l + .1 for l in LEVELS):
            continue
        plank((-1.95, -2.83, z), (.5 if i % 2 else .9, .06, .55), CO if i % 2 else MI, 0)
    for z, x in ((9.4, 1.5), (21.4, 1.5), (32.9, 1.5)):       # lamps under the boards
        with at((x, -2.8, z), (90, 0, 0)):
            cage((0, 0, 0), .42, .8, "g_warm", BRD, BRD, 4, 8)
    # hatch at the foot with a wheel
    with at((0, -2.95, 0)):
        xz(rounded(2.5, 4.9, .5, 3, 0, .5), 0, .22, MID, .05)
        xz(rounded(2.1, 4.5, .4, 3, 0, .7), -.2, .1, MI, .04)
        for x in (-1.25, 1.25):
            for z in (1.5, 4.3):
                box((x, -.2, z), (.3, .25, .6), BRD, .04, seg=1)
        with at((0, -.3, 3)):
            handwheel(.62, .09, BR, 4)
        studs([(-.8, 1.1), (.8, 1.1), (-.8, 4.8), (.8, 4.8)], -.3, .08, BR)
    # the lowest flight stands on a solid body, its foot in tiles like the rest
    y = LANES[0]
    wedge = [(-5.6, 0), (7, 0), (7, 10.8), (6.3, 10.3), (-5.6, .35)]
    xz(wedge, y + 1.5, 3.0, CON, .05)
    for o, u in (((-5.76, y - 1.52, 0), (1, 0, 0)), ((6.84 + .16, y + 1.52, 0), (-1, 0, 0))):
        n_ = 17
        flip = u[0] < 0
        tiles(o, u, (0, 0, 1), n_, 4, .75, .72, bands("MMRC"), miss=.02, skip=lambda i, j, flip=flip: (((n_ - 1 - i) if flip else i) * .75) * .857 < (j + 1) * .72 - .1)
    tiles((7.02, y - 1.5, 0), (0, 1, 0), (0, 0, 1), 4, 4, .75, .72, bands("MMRC"), miss=.02)
    for x, z in ((2.4, 6.0), (5.6, 8.6)):                     # joints and a vent in the body
        plank((x, y - 1.53, z / 2 + 1.5), (.08, .05, z - 3.2), CONI, 0)
    with at((4.2, y - 1.55, 4.6)):
        box((0, 0, 0), (2.0, .14, 1.3), BRD, .04, seg=1)
        for i in range(4):
            box((0, -.08, -.42 + i * .28), (1.7, .12, .1), BR, 0, (25, 0, 0), seg=1)
    flight(0, LANES[0], 1), flight(12, LANES[1], -1), flight(24, LANES[0], 1)
    box((-RUN - .5, LANES[0], .12), (1.6, 3.5, .24), CON, .06, seg=1)
    slabs(12, 1), slabs(24, -1), slabs(36, 1)
    for x, h in ((10.55, 35.2), (-10.55, 23.2)):             # slim piers outside of the landings
        box((x, 3.6, h / 2), (.9, 2.4, h), CON, .12, seg=1)
        for l in ((12, 36) if x > 0 else (24,)):
            for s in SIDES:
                yz([(3.6 + s * 1.15, l - .8), (3.6 + s * 2.6, l - .8), (3.6 + s * 1.15, l - 2.3)][::s], x - .35, .7, COND, 0)
        tilebox(x - .5, x + .5, 2.35, 4.85, 0, 2.16, .72, bands("MMR"))
        plank((x - .35 * (1 if x > 0 else -1), 3.6, h - 1.0), (.9, 2.2, .3), COND, 0)
    for l, s in ((12, 1), (24, -1), (36, 1)):                # brackets under landings and walkways
        for y in (-3.4, 1.0):
            a, b = (2.4, 10.6) if y < 0 else (2.3, 7.4)
            pts = [(s * a, l - 2.6), (s * a, l - .78), (s * b, l - .78), (s * b, l - 1.15)]
            if y < 0:
                pts = [(s * 2.4, l - 2.5), (s * 2.4, l - .78), (s * 10.6, l - .78), (s * 10.6, l - 1.2)]
            xz(pts if s > 0 else pts[::-1], (-2.2 if y < 0 else 1.3), .7, COND, .05)
    for z in LEVELS[:2]:
        board(z)
        for s in SIDES:
            if (z == 12) == (s > 0):                         # open to its walkway
                rail([(s * 3.3, -5.2, z), (s * 3.3, -7.4, z)], 3.4, ends=(False, True))
            else:
                rail([(s * 2.75, -2.95, z), (s * 3.3, -2.95, z), (s * 3.3, -7.4, z)], 3.4)
    # life ring on its hook, and a brass pipe with a tap up the side
    with at((-2.66, -.7, 6.3), (0, -90, 0)):
        for i in range(8):
            torus((0, 0, 0), .95, .3, CLR if i % 2 else CLW, n=3, k=7, arc=45, start=45 * i)
    box((-2.7, -.7, 7.4), (.3, .25, .25), BRD, 0)
    pipe([(2.72, .9, 0), (2.72, .9, 21.0), (2.72, .9, 21.0 + 1.2), (2.3, .9, 22.6)], .17, BR, .5)
    for z in (4.5, 9, 14.5, 19):
        box((2.66, .9, z), (.3, .55, .22), BRD, 0)
    with side(2.72, .9, 4.0):
        handwheel(.5, .08, CO, 4)
    for x, y, z, l, s_ in ((-1.2, -2.815, 9.0, 1.9, .34), (1.5, -2.815, 20.5, 2.6, .3), (.5, -2.815, 32.6, 2.3, .4)):        # stains under the boards
        skin([(((x - s_, y, z), (x + s_ * .9, y, z), (x + s_ * .3, y, z - l), (x - s_ * .2, y, z - l * .8)), Vector((0, -1, 0)))], COND)


def towertop():
    """The highest board and its rails. Its origin is the middle of the tower at the height of the floor."""
    w, tip = 3.5, -9.5
    side = [(1.5, -.1), (tip, -.1), (tip, -.62), (tip + .3, -.8), (1.5, -.8)]
    yz(side, -w + .08, 2 * w - .16, CON, .08)
    yz([(-2.9, -.78), (-8.6, -.78), (-8.6, -.95), (-2.9, -2.4)], -1.1, 2.2, COND, .08)
    span(-w, w, tip - .03, 1.5, -.18, 0, MI, .05)
    span(-w - .03, w + .03, tip - .08, tip + .5, -.24, .035, CO, .05)
    for k in range(16):
        plank((0, tip + .95 + k * .62, .012), (w * 2 - .7, .13, .05), MID, 0)
    rail([(3.3, 1.35, 0), (-3.3, 1.35, 0), (-3.3, -7.9, 0)], 3.5, ends=(False, True))
    rail([(3.3, 1.35, 0), (3.3, -1.0, 0)], 3.5, ends=(False, True))
    rail([(3.3, -5.6, 0), (3.3, -7.9, 0)], 3.5)
    # an arch of brass with the lamp everybody sees from the far end of the hall
    for s in SIDES:
        pipe([(s * 3.3, 1.35, 0), (s * 3.3, 1.35, 6.6), (s * 2.35, 1.35, 7.9), (s * 1.45, 1.35, 8.5)], .2, BR, 1.1, 7)
        flange((s * 3.3, 1.35, 0), .5, .18, BRD, bolts=5, bm_=BRL)
        pipe([(s * 3.3, 1.35, 3.5), (s * 2.5, 1.35, 5.0), (s * .95, 1.35, 7.25)], .09, BRD, .3, 4)
    with at((0, 1.15, 8.35), (90, 0, 0)):
        lathe([(0, -.75), (.9, -.7), (1.45, -.4), (1.62, 0), (1.62, .3), (1.42, .42), (1.32, .3)], [BRD, BR, BR, BRL, BR, BRD], n=18, angle=40)
        lathe([(1.34, .3), (1.05, .5), (.5, .62), (0, .66)], "g_warm", n=16, angle=80)
        torus((0, 0, .66), .62, .07, BRD, n=14, k=4)
        for a in (0, 90, 180, 270):                           # a ship's lamp: one ring, four struts
            q = rad(a + 45)
            sweep([(cos(q) * 1.5, sin(q) * 1.5, .34), (cos(q) * 1.05, sin(q) * 1.05, .58), (cos(q) * .62, sin(q) * .62, .68)], .06, BRD, 4, caps=False)
    # pennants under the arch
    pts = [Vector((-3.2 + .8 * i, 1.35, 5.1 - 1.1 * (1 - ((i - 4) / 4) ** 2))) for i in range(9)]
    sweep(pts, .04, "prope:pcord", 3, caps=False)
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        c = (a + b) / 2 - Vector((0, 0, .75))
        m = (CLR, CLW, CLM)[i % 3]
        skin([((a, b, c), Vector((0, -1, 0)))], m), skin([((a + Vector((0, .03, 0)), b + Vector((0, .03, 0)), c + Vector((0, .03, 0))), Vector((0, 1, 0)))], m)


MODELS = {"DivingTower": divingtower, "TowerTop": towertop}
