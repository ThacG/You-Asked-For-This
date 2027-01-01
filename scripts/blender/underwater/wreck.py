"""The sunken steamer in two halves. The front half is the landmark: closed bow at -Y, open where it broke at +Y, a hole of 12 x 12 in both
sides. The other half is open towards the front. People walk through both."""
from seakit import *  # noqa: F403

ZS = (0, 5.3, 10.6, 16)                      # plate rows below the strake
FLARE = lambda z: 15.75 + .9 * min(1, z / 16)        # half width of the hull at a height


def hull(straight, nose, sheer, hole=None, torn=None, seed=1, full=2.6, lean=2.6):
    """straight: y of the columns of the straight side, from the torn end to where the nose starts. nose: (start, tip) in y.
    sheer(y): height of the gunwale. hole: (y0, y1). full: 2 is a round nose, 5 nearly a square one. lean: how far the nose leans out."""
    q = kit.random.Random(seed)
    way = 1 if nose[1] > nose[0] else -1
    cols = [(1, y) for y in straight] + [(cos(rad(90 * k / 8)) ** (2 / full) if k < 8 else 0, nose[0] + (nose[1] - nose[0]) * sin(rad(90 * k / 8)) ** (2 / full)) for k in range(1, 9)]
    def rake(y, z):                         # the nose leans out towards the top
        t = max(0, (y - nose[0]) / (nose[1] - nose[0]))
        return y - way * t ** 2 * lean * (1 - min(1, z / 17))
    def at_(k, z, off=0.):
        share, y = cols[k]
        top = sheer(y)
        w = (FLARE(z) - off) * share
        ragged = torn[round(z / 2) % len(torn)] * way * -1 if torn and k == 0 else 0
        return (w, rake(y, z) - (way * off if share < .9 else 0) * (1 - share) - ragged, min(z, top))
    def levels(y):
        t = sheer(y)
        return [*ZS, t - 1.5, t]
    n = len(cols)
    shells = []
    for s in SIDES:
        rows = [[(s * p[0], p[1], p[2]) for p in (at_(k, levels(cols[k][1])[i]) for k in range(n))] for i in range(6)]
        skip = lambda i, j: hole and i < 3 and cols[j][0] == 1 and cols[j + 1][0] == 1 and min(cols[j][1], cols[j + 1][1]) >= hole[0] - .01 and max(cols[j][1], cols[j + 1][1]) <= hole[1] + .01
        flip = (s > 0) == (way > 0)
        m = lambda i, j: WHITE if i == 4 else REDD if i == 0 else (RED, REDM, RED, REDL, RED, REDM, RED)[(i * 5 + j * 3 + seed) % 7]     # plates of different age
        grid(rows, m, 34, skip=skip, inside=not flip)
        inner = [[(s * p[0], p[1], p[2]) for p in (at_(k, levels(cols[k][1])[i], 1.15 if i < 5 else .2) for k in range(n))] for i in range(6)]
        grid(inner, lambda i, j: WHITED if i == 4 else RUST if (i + j) % 3 else RUSTD, 34, skip=skip, inside=flip)
        # the torn edge between both skins
        edge = [[(s * p[0], p[1], p[2]) for p in (at_(0, z, o) for z in levels(cols[0][1]))] for o in (0, 1.15)]
        grid(edge, WHITED, 20, inside=(s > 0) != (way > 0))
        # plate seams and rivets
        for i in (1, 2, 3, 4):
            line = [(p[0] + s * .05 * (1 if abs(p[0]) > .1 else 0), p[1] + way * .05 * (1 - cols[k][0]), p[2]) for k, p in enumerate(rows[i])]
            if hole and i < 3:
                k0 = [k for k in range(n) if cols[k][0] == 1 and hole[0] - .01 <= cols[k][1] <= hole[1] + .01]
                parts = [line[:min(k0) + 1], line[max(k0):]]
            else:
                parts = [line]
            for p in parts:
                if len(p) > 1:
                    sweep(p, .2 if i != 4 else .3, REDD if i != 4 else WHITED, 4, caps=False, angle=60)
        for k in range(1, n - 1, 1):
            lo = 3 if hole and cols[k][0] == 1 and hole[0] + .1 < cols[k][1] < hole[1] - .1 else 0
            pts = [(rows[i][k][0] * 1.003 + s * .03, rows[i][k][1] + way * .05 * (1 - cols[k][0]), rows[i][k][2]) for i in range(lo, 5)]
            sweep(pts, .11, REDD, 3, caps=False, angle=60)
        shells.append(rows)
    return shells, cols, levels


def torn_hole(y0, y1, mid, half, top, z1=16, seed=1):
    """The side plate between y0 and y1 with a ragged hole that reaches the ground, on both sides of the hull."""
    q = kit.random.Random(seed)
    N = 22
    for s in SIDES:
        inn, out = [], []
        for i in range(N + 1):
            a = pi * i / N
            c, d = cos(a), sin(a)
            k = (abs(c) ** 5 + abs(d) ** 5) ** (-1 / 5)
            jag = q.choice((.1, .5, .9, 1.3)) if 0 < i < N else .5
            inn.append((mid + (half + jag) * c * k, (top + jag) * d * k))
            lim = []
            if c > 1e-6: lim.append((y1 - mid) / c)
            if c < -1e-6: lim.append((y0 - mid) / c)
            if d > 1e-6: lim.append(z1 / d)
            t = min(lim)
            out.append((mid + c * t, max(0, d * t)))
        for corner in (((y1, z1)), ((y0, z1))):                     # the corners of the plate
            i = min(range(N + 1), key=lambda j: (out[j][0] - corner[0]) ** 2 + (out[j][1] - corner[1]) ** 2)
            out[i] = corner
        pt = lambda p, o: (s * (FLARE(p[1]) - o), p[0], p[1])
        half_ = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(inn, out)]
        bands = [[pt(p, 0) for p in inn], [pt(p, 0) for p in half_], [pt(p, 0) for p in out]]
        grid(bands, lambda i, j: (REDD, RAW, REDM)[j % 3] if i == 0 else (RED, REDM, REDL)[(j // 4) % 3], 20, inside=s > 0)
        back = [[pt(p, 1.15) for p in inn], [pt(p, 1.15) for p in out]]
        grid(back, RUST, 20, inside=s < 0)
        rim = [[pt(p, 1.15) for p in inn], [pt(p, 0) for p in inn]]
        grid(rim, lambda i, j: RAW if j % 4 else RUST, 10, inside=s > 0)
        for i in range(1, N, 2):                                     # bent shreds of plate
            p, r = inn[i], inn[i + 1]
            m_ = ((p[0] + r[0]) / 2, (p[1] + r[1]) / 2)
            way = Vector((m_[0] - mid, m_[1] - top * .45)).normalized()
            tip = (s * (FLARE(m_[1]) + q.uniform(.5, .9)), m_[0] + way.x * .5, m_[1] + way.y * .5)
            twoface([pt(p, -.02), pt(r, -.02), tip], RAW if i % 4 == 1 else REDD, .1)


def ribs(ys, top, half=14.5, foot=True):
    """Frames of the hull inside, and the beams that carry the deck."""
    for y in ys:
        for s in SIDES:
            if foot or top:
                plank((s * (half - .1), y, top / 2), (.55, .7, top), RUSTD, 0)
                beam((s * (half - .2), y, top - 3.2), (s * (half - 3.2), y, top - .2), .5, RUSTD)
        plank((0, y, top + .1), (half * 2, .7, .9), RUSTD, 0)


def deck(y0, y1, z, cols, broken, seed=1, full=2.6):
    """Planks from side to side with a ragged end. broken: y of the torn end."""
    q = kit.random.Random(seed)
    wide = 1.9
    lo, hi = min(y0, y1), max(y0, y1)
    n = 15
    for i in range(n):
        x0, x1 = -14.9 + i * 29.8 / n, -14.9 + (i + 1) * 29.8 / n
        end = broken + q.uniform(-1.9, .2) * (1 if broken == hi else -1)
        a, b = (lo, end) if broken == hi else (end, hi)
        x = (x0 + x1) / 2
        # the nose cuts the planks
        edge = max(abs(x0), abs(x1))
        tip, start = (lo, cols[0]) if broken == hi else (hi, cols[0])
        if edge > 3:
            t = max(0, 1 - (edge / 15.6) ** full) ** (1 / full)
            reach = start + (tip - start) * t
            if broken == hi:
                a = max(a, reach)
            else:
                b = min(b, reach)
        box((x, (a + b) / 2, z), (x1 - x0 - .08, b - a, .5), ("swood:planks", "swoodD:planks", "swoodL:planks")[(i * 7 + seed) % 3], 0, seg=1)


def railing(pts, h=2.5, step=3.2, m=RUST):
    sweep([(x, y, z + h) for x, y, z in pts], .2, m, 5)
    sweep([(x, y, z + h * .55) for x, y, z in pts], .13, m, 4)
    for p, q in zip(pts, pts[1:]):
        k = max(1, round((Vector(q) - Vector(p)).length / step))
        for i in range(k):
            x, y, z = Vector(p).lerp(Vector(q), i / k)
            cylb((x, y, z - .1), (x, y, z + h), .15, m, 5, 0)


def lit(x, y, z, s, r=.95):
    """A round window with light behind it, in the side of the ship."""
    with at((x, y, z), (0, 0, 90 * s)):
        porthole(r, BRS, "g_warm", 12, 5, .32)


def windows(c, turn, count, pitch, w=1.5, h=1.7, m=IRN):
    with at(c, (0, 0, turn)):
        for i in range(count):
            x = (i - (count - 1) / 2) * pitch
            plank((x, .02, 0), (w + .5, .2, h + .5), m, 0)
            plank((x, -.12, 0), (w, .1, h), "g_warm", 0)
            plank((x, -.2, 0), (.14, .1, h), m, 0)


def heap(spots, seed=1):
    """Rocks along the foot of the hull."""
    for i, (x, y, s, h) in enumerate(spots):
        reef((x, y, 0), (s * 1.1, s * 1.2, h), seed + i, n=9, moss=i % 3 == 0)


def sunkenship():
    sheer = lambda y: 18.6 + 4.6 * min(1, max(0, (-y - 2) / 29)) ** 1.5
    torn = (.2, 1.6, .4, 2.1, .8, 1.5, .1, 1.2, 1.9, .6)
    shells, cols, levels = hull((32, 27, 22, 15, 8, 1, -6, -10, -14), (-14, -32), sheer, (-6, 22), torn, 3)
    torn_hole(-6, 22, 8, 6.5, 12.1, seed=5)
    ribs((-22, -16.5, -10.5, 24.5, 29.5), 17.0, 14.4)
    for y in (-4, 2, 8, 14, 20):
        plank((0, y, 17.1), (29, .7, .9), RUSTD, 0)
    deck(-31.2, 32, 17.9, (-14,), 32, 4)
    # keel line and floor of sand and plates
    plank((0, 3, .1), (29.2, 56, .2), SANDM, 0)
    for i, (x, y, t) in enumerate(((-7, -12, 12), (6, -6, -20), (-4, 24, 8), (8, 20, 30))):
        plank((x, y, .25), (5.5, 3.4, .18), RUST if i % 2 else RUSTD, 0, (0, 0, t))
    # gunwale cap and railing round the bow
    for s in SIDES:
        line = [(s * abs(p[0]) * 1.0, p[1], p[2] + .1) for p in shells[1][5]]
        sweep([(x * .985, y + (.3 if abs(x) < 8 else 0), z) for x, y, z in line], .42, WHITE, 5, caps=True, angle=60)
        rail_ = [(x * .95, y + (.8 if abs(x) < 9 else 0), z + .2) for x, y, z in line[4:]]
        railing(rail_, 2.6, 3.4)
        rail_ = [(s * 15.6, 31, 18.7), (s * 15.6, 24, 18.7), (s * 15.6, 9, 18.7)]
        railing(rail_, 2.4, 3.6)
        # hawse pipe with the anchor under it, barnacles, patches on the plates
        a, b = Vector(shells[int(s > 0)][3][13]), Vector(shells[int(s > 0)][3][14])
        m_, t_ = (a + b) / 2, b - a
        with at((m_.x, m_.y, 15.3), (0, 0, math.degrees(math.atan2(t_.y, t_.x)) + (180 if s > 0 else 0))):
            with at((0, -.5, 0)):
                porthole(1.35, RUST, "sdark:coat", 14, 6, .6)
            cylb((0, -.9, -.3), (0, -1.1, -4.9), .42, IRNL, 7, .05)
            cylb((-1.5, -.75, -1.9), (1.5, -.75, -1.9), .24, IRNL, 6, .04)
            sweep([(sin(rad(u)) * 2.1, -.95, -2.9 - cos(rad(u)) * 2.1) for u in (-80, -50, -20, 20, 50, 80)], [.2, .42, .5, .5, .42, .2], IRNL, 6)
            for x in SIDES:
                sweep([(x * 2.07, -.95, -3.5), (x * 2.07, -.95, -3.3), (x * 2.15, -.95, -1.9)], [.25, .72, .05], IRNL, 4, angle=20)
        for y, z, w, h in ((-2.2, 11.4, 2.6, 2.0), (-11.6, 4.0, 3.0, 2.2), (26.6, 11.2, 2.4, 1.8)):
            with at((s * (FLARE(z) + .04), y, z), (0, 0, s * 90)):
                plank((0, 0, 0), (w, .22, h), RUST, 0)
                for x in SIDES:
                    for u in SIDES:
                        stud(x * (w / 2 - .25), -.1, u * (h / 2 - .25), .14, IRNL, 5)
        for y, z, r in ((-4.5, 15.0, .85), (-9.0, 15.2, .95), (24.4, 14.4, .95), (28.4, 14.2, .95), (24.4, 7.6, .95), (28.4, 7.4, .95)):
            lit(s * (FLARE(z) + .05), y, z, s, r)
        strands((s * 16.5, -11, 20.3), 4.4, 6.0, 3, turn=90 * s)
        strands((s * 16.8, 3, 18.9), 2.8, 3.8, 4, turn=90 * s, n=4)
        strands((s * 16.8, 26, 18.9), 2.4, 3.0, 6, turn=90 * s, n=4)
        strands((s * 5.6, -31.2, 23.2), 5.6, 8.6, 5, turn=28 * s, n=7)
        strands((s * 12.6, -25.6, 22.4), 4.8, 7.2, 7, turn=48 * s, n=6)
        q = kit.random.Random(8)
        barnacles([(s * (FLARE(z) + .02), y, z, r, 90 * s, 0) for y, z, r in ((-9.6, 11.6, .6), (-10.6, 10.5, .8), (-9.5, 9.7, .5), (-11.2, 9.0, .65), (-10.2, 8.2, .5), (-12.0, 7.4, .7), (-10.9, 6.8, .45), (25.2, 3.4, .7), (26.3, 4.2, .5), (24.6, 4.6, .45))])
        heap([(s * 15.4, -24.5, 5.2, 4.6), (s * 11.6, -29.0, 5.0, 3.8), (s * 17.2, -17.5, 4.2, 3.8), (s * 17.4, -11.5, 3.4, 2.8), (s * 17.3, 24.4, 3.6, 3.0), (s * 17.0, 29.4, 4.2, 3.6)], 20 + s)
        coral((s * 17.6, -14.3, 1.0), 3.6, VIO, 3, 5)
        # bigger rocks on both sides of the hole, with what grows on them, and a lamp the divers left inside
        heap([(s * 18.0, -.9, 4.2, 5.0), (s * 17.9, 17.0, 4.4, 5.4), (s * 18.2, 2.0, 2.0, 1.5), (s * 18.2, 14.2, 2.2, 1.7), (s * 18.0, 20.4, 3.2, 2.6), (s * 17.9, -4.4, 3.0, 2.4)], 70 + s)
        coral((s * 18.6, -3.0, 1.6), 3.0, PINK, 11, 5)
        coral((s * 18.4, 18.6, 1.8), 3.2, ORA, 12, 5)
        q = kit.random.Random(12)
        barnacles([(s * (FLARE(z) + .02), y, z, q.uniform(.45, .8), 90 * s, 0) for y, z in ((-.6, 9.4), (.1, 10.4), (-.9, 10.9), (.2, 8.3), (16.2, 9.2), (17.0, 10.1), (16.4, 11.0), (17.6, 8.6))])
        for y, z, h in ((-4.5, 13.4, 3.0), (-9.0, 13.5, 3.6), (24.4, 12.8, 2.6), (28.4, 12.6, 3.4), (28.4, 5.9, 2.6), (20.9, 15.2, 4.4), (-1.4, 15.6, 3.6)):      # rust ran down the plates
            plank((s * (FLARE(z - h / 2) + .04), y + .25, z - h / 2), (.1, .5, h), RUST, 0, (0, s * 3.2, 0))
            plank((s * (FLARE(z - h / 3) + .05), y - .3, z - h / 3), (.1, .35, h * .6), RUSTD, 0, (0, s * 3.2, 0))
        rope((s * 11.5, 8, 16.8), (s * 11.5, 8, 14.9), .1, IRND)
        lathe([(0, 14.9), (.5, 14.8), (.7, 14.5)][::-1], IRN, (s * 11.5, 8, 0), n=8, angle=40)
        lathe([(.55, 14.5), (.55, 13.7), (0, 13.5)][::-1], "g_warm", (s * 11.5, 8, 0), n=8, angle=60)
        coral((s * 15.2, -28.6, 2.0), 3.8, PINK, 4, 5)
        coral((s * 17.9, 26.8, .8), 3.2, CORA, 5, 5)
    heap([(-4.5, -31.6, 4.8, 3.2), (3.6, -31.9, 5.4, 4.0)], 41)
    coral((-2.4, -32.6, 1.6), 3.0, ORA, 6, 5)
    # the house on the deck, two storeys and a bridge with a roof
    ribs_ = (10.8, 9.2)
    kit.rbox((0, 15.5, 18.1), (22, 25, 6.0), WHITE, 1.6, .25, seg=3, bseg=1)
    for z in (20.2,):
        pass
    for s in SIDES:
        windows((s * 11.0, 15.5, 21.4), 90 * s, 6, 3.7)
    windows((0, 3.0, 21.4), 0, 4, 4.4)
    plank((0, 15.5, 24.35), (23.4, 26.2, .6), WHITED, .14)
    railing([(-11.2, 28, 24.6), (-11.2, 3.0, 24.6), (11.2, 3.0, 24.6), (11.2, 28, 24.6)], 2.2, 3.6)
    kit.rbox((0, 14.5, 24.6), (16, 17, 5.2), IRNL, 1.2, .2, seg=3, bseg=1)
    windows((0, 6.0, 27.3), 0, 5, 2.7, 1.9, 2.0)
    for s in SIDES:
        windows((s * 8.0, 14.0, 27.3), 90 * s, 4, 3.5, 2.2, 2.0)
    plank((0, 14.0, 30.1), (18.4, 19.6, .8), WHITE, .2)
    for x in (-5, 5):
        plank((x, 12, 30.9), (3.6, 4.6, .8), IRN, .12)
    lathe([(1.7, 0), (1.7, 1.6), (1.2, 2.0), (0, 2.1)], BRSD, (-3.6, 18.5, 30.4), n=12, angle=35)
    # mast that leans back, with a yard and stays
    foot, top = Vector((0, 15.5, 30.2)), Vector((2.6, 21.0, 39.3))
    cylb(foot, top, .62, RUST, 8, .1)
    cylb(Vector((0, 15.5, 30.2)), Vector((.35, 16.2, 31.3)), .95, RUSTD, 8, .1)
    c = foot.lerp(top, .78)
    cylb(c + Vector((-5.6, 0, 1.2)), c + Vector((5.2, 0, -1.0)), .36, RUST, 7, .06)
    bulb(tuple(top + Vector((0, 0, .1))), .6, RUSTD)
    for p in ((-8.6, 5.0, 30.4), (8.6, 5.0, 30.4), (-8.6, 22.8, 30.4)):
        rope(c, p, .08, IRND)
    # cargo boom on the fore deck, winch and hatch
    cylb((0, -4.5, 18.1), (-.3, -4.9, 28.0), .55, RUST, 8, .1)
    cylb((-.2, -5.1, 20.4), (.9, -15.0, 25.6), .34, RUST, 7, .06)
    rope((-.3, -4.9, 27.6), (.9, -14.6, 25.5), .08, IRND)
    for s in SIDES:
        rope((-.3, -4.9, 27.6), (s * 14.0, -2.6, 19.4), .08, IRND)
    plank((0, -14.5, 18.8), (8.4, 6.4, 1.4), IRN, .2)
    plank((0, -14.5, 19.6), (7.6, 5.6, .35), "swoodD:planks", 0)
    for s in SIDES:
        lathe([(.9, 0), (.75, .3), (.6, 1.1), (.95, 1.35), (.95, 1.6), (0, 1.7)], IRND, (s * 4.2, -23.2, 18.1), n=10, angle=35)
    coral((9.5, -8.6, 18.1), 2.8, CORA, 7, 5)
    coral((-10.5, -12.8, 18.1), 2.4, VIO, 8, 4)
    strands((0, 2.9, 24.2), 7, 2.2, 9, n=7)


def prop(c, r):
    """A screw of four blades that looks backwards (+Y)."""
    with at(c):
        cylb((0, -1.1, 0), (0, .3, 0), .8, RUST, 9, .08)
        lathe([(1.0, -.7), (1.05, .2), (.7, .9), (0, 1.3)], BRS, rot=(-90, 0, 0), n=10, angle=45)
        for i in range(4):
            with at((0, 0, 0), (0, i * 90 + 20, 0)):
                pts = [(-.35, .6), (-1.15, 1.9), (-1.05, 3.0), (-.2, r), (.75, r - .35), (1.15, 2.3), (.4, .6)]
                f = [(x * .8, .1 + x * .42, z) for x, z in pts]
                twoface(f[::-1], BRS, .22)


def shipstern():
    sheer = lambda y: 18.4 + 2.0 * min(1, max(0, (y - 2) / 15)) ** 1.5
    torn = (.3, 1.4, .2, 1.9, .9, 1.5, .1, 1.1, 2.0, .5)
    shells, cols, levels = hull((-17, -12, -7, -1, 5), (5, 17), sheer, None, torn, 9, 5, .8)
    ribs((-13.5, -8, -2.5), 17.0, 14.4)
    deck(-17, 16.4, 17.9, (5,), -17, 7, 5)
    plank((0, -1, .1), (29.2, 31, .2), SANDM, 0)
    for s in SIDES:                                                     # what is left of a deck between, along the walls
        plank((s * 12.9, -5.4, 9.0), (3.0, 19, .4), "swoodD:planks", 0)
        for y in (-13.5, -2.5):
            beam((s * 11.6, y, 8.8), (s * 14.4, y, 6.4), .4, RUSTD)
        line = [(p[0], p[1], p[2] + .1) for p in shells[0 if s < 0 else 1][5]]
        sweep([(x * .985, y - (.3 if abs(x) < 8 else 0), z) for x, y, z in line], .42, WHITE, 5, angle=60)
        railing([(x * .95, y - (.8 if abs(x) < 9 else 0), z + .2) for x, y, z in line[1::3]], 2.4, 5.5)
        for y, z in ((-9.6, 14.2), (-4.6, 14.2), (.6, 14.2), (-7, 7.4)):
            lit(s * (FLARE(z) + .05), y, z, s, .95)
        strands((s * 16.7, -12.8, 18.6), 2.6, 3.8, 11, turn=90 * s, n=3)
        strands((s * 16.3, 10.2, 19.4), 3.0, 4.4, 12, turn=96 * s, n=4)
        barnacles([(s * (FLARE(z) + .02), y, z, r, 90 * s, 0) for y, z, r in ((-13.4, 6.2, .7), (-12.4, 5.2, .5))])
        prop((s * 10.0, 17.5, 5.0), 3.8)
        heap([(s * 17.0, -12.4, 4.4, 3.8), (s * 17.3, -4.6, 3.6, 2.8), (s * 17.0, 7.0, 4.0, 3.2)], 50 + 3 * s)
        coral((s * 17.6, -8.2, .8), 3.4, VIO if s > 0 else PINK, 13, 4)
        coral((s * 17.4, 1.6, .6), 3.6, ORA, 14, 4)
    # lining of the torn mouth across the top
    for i, x in enumerate(between(-14, 14, 9)):
        plank((x, -16.2 + (i * 7 % 4) * .5, 17.5), (2.4, 1.0 + (i % 3) * .5, .9), WHITED if i % 2 else RUST, .05)
    # the funnel leans back: red, white, red, with a torn rim
    with at((0, 1.5, 18.0), (-9, 0, 0)):
        lathe([(6.2, -.6), (6.2, .5), (5.6, 1.0)], IRN, n=16, angle=35)
        lathe([(5.5, .4), (5.2, 4.6), (5.1, 7.6), (4.95, 11.0)], [RED, WHITE, RED], n=20, angle=40)
        for z in (4.6, 7.6):
            r = 5.2 if z < 5 else 5.1
            lathe([(r, z - .2), (r + .18, z), (r, z + .2)], REDD, n=20, angle=60)
        q = kit.random.Random(3)
        rim = [q.choice((12.4, 13.4, 11.7, 13.0)) for _ in range(24)]
        lo, hi = [], []
        for i in range(24):
            a = i * 2 * pi / 24
            lo.append((cos(a) * 4.95, sin(a) * 4.95, 11.0))
            hi.append((cos(a) * (4.95 + q.uniform(-.1, .35)), sin(a) * (4.95 + q.uniform(-.1, .35)), rim[i]))
        grid([lo, hi], IRND, 20, True)
        grid([[(x * .95, y * .95, z) for x, y, z in lo], [(x * .97, y * .97, z) for x, y, z in hi]], "sdark:coat", 20, True, inside=True)
        lathe([(0, 10.6), (4.9, 10.6)], "sdark:coat", n=16)
        for s in SIDES:
            tubeline([(s * 5.7, 1.0, 0), (s * 5.9, 1.0, 9.2), (s * 5.1, 1.0, 9.8)], .3, RUST, 6, .5, 2)
        for a in range(0, 360, 45):
            with around(a, 5.52, 1.6):
                stud(0, 0, 0, .2, IRNL)
    # vents, a boom and a winch
    for s in SIDES:
        lathe([(.8, 0), (.8, 2.6)], WHITED, (s * 9.6, -7.5, 18.1), n=8)
        with at((s * 9.6, -7.5, 20.6), (60, 0, 0)):
            lathe([(.8, -.5), (.95, .6), (1.5, 1.3)], WHITED, n=10, angle=50)
            lathe([(0, 1.05), (1.32, 1.05)], "sdark:coat", n=10)
    cylb((-2.5, 10.5, 18.0), (-3.6, 14.6, 27.5), .5, RUST, 8, .1)
    rope((-3.6, 14.5, 27.3), (-9.0, 5.2, 18.6), .08, IRND)
    rope((-3.6, 14.5, 27.3), (4.4, 11.5, 18.6), .08, IRND)
    coral((8.0, 7.6, 18.1), 2.6, PINK, 15, 3, k=4)
    heap([(-3.0, 18.0, 2.9, 2.4)], 61)


MODELS = {"SunkenShip": sunkenship, "ShipStern": shipstern}
