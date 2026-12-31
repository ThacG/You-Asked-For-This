"""Basalt, boulder, obsidian, ash tree, fern, steam vent and the ticklish stone head."""
from lavakit import *  # noqa: F403

S = (-1, 1)


def column(x, y, h, r, m, seed, cap):
    """One basalt column: six sides, a break in it, a soft top edge."""
    q = kit.random.Random(seed)
    turn = q.uniform(-.12, .12)
    ring = lambda rr, z, dx=0, dy=0: [Vector((x + dx + cos(i * pi / 3 + turn) * rr * (1 + .06 * ((i * 5 + seed) % 3 - 1)), y + dy + sin(i * pi / 3 + turn) * rr, z)) for i in range(6)]
    cut = h * q.uniform(.45, .7)
    dx, dy = q.uniform(-.2, .2), q.uniform(-.2, .2)
    rows = [ring(r * 1.02, 0), ring(r, cut - .2), ring(r * .9, cut), ring(r * .99, cut + .22, dx, dy), ring(r * .97, h - .38, dx, dy), ring(r * .83, h, dx, dy)]
    for a, b in zip(rows, rows[1:]):
        for i in range(6):
            j = (i + 1) % 6
            face([a[i], a[j], b[j], b[i]], m)
    face(rows[-1], m)
    top = rows[-1]
    c = sum(top, Vector()) / 6
    if cap:
        k = q.randrange(6)
        up = Vector((0, 0, .05))
        face([c.lerp(top[(k + i) % 6], (.95, .8, .9, .35)[i]) + up for i in range(4)], "vorange:crag")
    if seed % 3 == 0:
        k = 4 if seed % 2 else 3                     # a vein on a side that looks forward
        a, b = rows[0][k], rows[0][(k + 1) % 6]
        mid = a.lerp(b, .5)
        out = (mid - Vector((x, y, 0))).normalized() * .07
        along = (b - a) * .09
        z = q.uniform(.15, .5) * cut
        face([mid + out - along + Vector((0, 0, z)), mid + out + along * .4 + Vector((0, 0, z + .6)), mid + out + along + Vector((0, 0, z + 2.6))], "vorange:crag")


def basaltcolumns():
    r = kit.random.Random(5)
    seed = 0
    for row, (y, lo, hi) in enumerate(((6.1, 28, 34), (2.0, 21, 30), (-2.1, 12, 22), (-6.2, 4, 13))):
        n = 9 if row % 2 == 0 else 8
        for i in range(n):
            x = -17.4 + i * 4.35 + (row % 2) * 2.17
            seed += 1
            wave = .5 + .5 * sin(i * 1.3 + row * .6)
            h = lo + (hi - lo) * (wave * .6 + r.random() * .4)
            column(x + r.uniform(-.2, .2), y + r.uniform(-.2, .2), h, 2.55, (ROCK, ROCKD, "vrockL:slate", ROCK)[r.randrange(4)], seed, r.random() < .7)
    for i in range(7):
        crag((-17 + i * 5.7, -8.2, .9), (3.4, 2.2, 2.4), ROCKD, 8, 20 + i, 0, turn=i)


def blackboulder():
    crag((.2, .2, 3.6), (11.2, 9.8, 8.8), ROCK, 70, 7, .16, .1)
    crag((-4.2, -2.6, 1.2), (3.4, 3.6, 3.0), ROCKD, 14, 8, .18, .15)
    crag((4.3, -2.9, .8), (2.8, 2.6, 2.0), ROCK, 12, 9, .16, .15)
    for i, (p, s) in enumerate((((-1.2, -3.6, 5.0), (2.6, 1.6, 1.8)), ((2.6, -3.7, 3.0), (1.9, 1.4, 2.2)), ((-3.6, .4, 5.9), (2.2, 2.6, 1.8)))):
        crag(p, s, ROCKD if i else ROCKL, 10, 30 + i, .14, .2)


def shard(c, r, h, lean, turn, m, seed, crack=False):
    """A faceted crystal with a slanted point."""
    q = kit.random.Random(seed)
    with at(c, (lean, 0, turn)):
        n = 6
        rr = [r * q.uniform(.75, 1.15) for _ in range(n)]
        base = [Vector((cos(i * 2 * pi / n) * rr[i] * 1.15, sin(i * 2 * pi / n) * rr[i] * 1.15, -.4)) for i in range(n)]
        mid = [Vector((cos(i * 2 * pi / n + .12) * rr[i], sin(i * 2 * pi / n + .12) * rr[i], h * (.58 + .14 * ((i * 3 + seed) % 3) / 2))) for i in range(n)]
        tip = Vector((r * .35, -r * .1, h))
        tip2 = Vector((-r * .15, r * .1, h * .9))
        for i in range(n):
            j = (i + 1) % n
            face([base[i], base[j], mid[j], mid[i]], m if i % 2 else "vobsL:shiny")
            face([mid[i], mid[j], tip if i < 3 else tip2], "vobsL:shiny" if i % 3 == 0 else m)
            sweep([base[i], mid[i]], .06 * r, "vshV:shiny", 3, caps=False)
        face([mid[0], tip2, tip][::-1], m)
        face([mid[3], tip, tip2][::-1], m)
        if crack:
            for k, (i, a, b) in enumerate(((3, .1, .7), (4, .25, .95), (5, .05, .5), (2, .3, .8), (0, .15, .6))):
                j = (i + 1) % n
                A, B = base[i].lerp(mid[i], a), base[j].lerp(mid[j], b)
                M = A.lerp(B, .5) + Vector((0, 0, 1.1))
                out = Vector((A.x + B.x, A.y + B.y, 0)).normalized() * .09
                face([A + out, M + out + Vector((0, 0, -1.2)), B + out], FIRE)
                face([A + out, B + out, M + out + Vector((0, 0, -.5))], FIRE)


def obsidianspike():
    shard((-.7, .2, 0), 1.75, 13.0, 9, 80, "vobs:shiny", 2, True)
    shard((-1.6, -.5, 0), 1.0, 7.4, 8, -55, "vobs:shiny", 3, True)
    shard((1.8, -.3, 0), .95, 5.6, 14, 65, "vobs:shiny", 4)
    shard((-2.2, -1.2, 0), .65, 2.8, 24, -40, "vobs:shiny", 5)
    shard((1.4, -1.8, 0), .7, 2.3, 26, 30, "vobs:shiny", 6)
    shard((2.3, .9, 0), .55, 2.6, 22, 110, "vobs:shiny", 7)
    for i, (x, y) in enumerate(((-2.4, .8), (.4, -2.1), (2.3, -.9))):
        crag((x, y, .35), (1.3, 1.2, 1.0), ROCKD, 9, 140 + i, .1)


def ashtree():
    bark, dark = "vbark:oldbark", "vbarkD:oldbark"

    def limb(pts, r0, r1, m=bark, k=6, per=4):
        path = curve(pts, per)
        sweep(path, [r0 + (r1 - r0) * i / (len(path) - 1) for i in range(len(path))], m, k)
        return path

    trunk = [(0, 0, 0), (-.5, .1, 2.6), (.6, -.2, 5.2), (.1, .1, 7.8), (-.7, .2, 10.0)]
    limb(trunk, 2.15, 1.05, k=8)
    for i in range(6):                                   # roots
        a = i * pi / 3 + .35
        limb([(cos(a) * .7, sin(a) * .7, 2.0), (cos(a) * 1.8, sin(a) * 1.8, .55), (cos(a) * 3.4, sin(a) * 3.4, -.05)], .75, .18, bark if i % 2 else dark, 6, 3)
    for i in range(3):                                   # ridges that twist round the trunk
        a = i * 2.1
        pts = [(x + cos(a + z * .28) * (2.15 - z * .11) * .92, y + sin(a + z * .28) * (2.15 - z * .11) * .92, z) for x, y, z in curve(trunk, 4)]
        sweep(pts, [.5 - .35 * j / (len(pts) - 1) for j in range(len(pts))], dark, 5)
        pts = [(x + cos(a + 1.05 + z * .28) * (2.15 - z * .11) * .99, y + sin(a + 1.05 + z * .28) * (2.15 - z * .11) * .99, z) for x, y, z in curve(trunk, 4)][1:11 + i * 2]
        sweep(pts, [.06 + .13 * sin(pi * j / (len(pts) - 1)) for j in range(len(pts))], FIRE, 4)
    limbs = [
        ([(-.3, .1, 7.4), (-2.9, -.2, 9.0), (-4.0, .1, 12.0), (-6.0, -.1, 14.0)], .9),
        ([(.3, 0, 6.2), (3.0, .2, 8.0), (4.2, -.1, 10.8), (6.0, .1, 12.0)], .9),
        ([(-.7, .2, 9.6), (-.2, .3, 12.6), (-1.6, .2, 15.4), (-1.2, 0, 18.4)], .8),
        ([(-.5, .1, 9.4), (1.6, 0, 12.2), (1.4, .3, 15.0), (3.2, .1, 17.6)], .7),
        ([(.1, .2, 7.4), (.4, 2.6, 10.6), (-.2, 3.6, 13.6)], .6),
        ([(.2, -.2, 7.6), (-.4, -2.4, 9.6), (.3, -3.8, 11.0)], .55)]
    boughs = []
    for pts, r in limbs:
        boughs += [Vector(p) for p in limb(pts, r * 1.35, .28, k=5, per=3)]
    for i, pts in enumerate((
            [(-3.1, 0, 12.6), (-4.9, -.3, 12.2), (-6.2, -.1, 12.8)], [(-5.4, -.1, 14.5), (-6.1, .2, 16.1)], [(-3.5, 0, 13.8), (-3.4, -.4, 15.9), (-4.4, -.3, 17.0)],
            [(3.1, 0, 11.2), (3.4, .2, 13.6), (4.6, 0, 14.8)], [(4.8, 0, 12.0), (5.6, -.3, 10.8), (6.5, -.2, 11.0)], [(5.5, .1, 12.2), (6.3, .2, 13.9)],
            [(-1.4, .2, 15.2), (-3.0, .1, 17.0), (-3.0, -.1, 18.8)], [(-1.3, 0, 17.4), (.1, -.1, 18.6), (.0, 0, 19.9)], [(-1.2, 0, 18.0), (-2.0, .1, 19.6)],
            [(1.5, .2, 14.6), (.5, .1, 16.6), (1.0, .3, 17.7)], [(2.8, .1, 16.8), (4.6, -.1, 17.2), (5.2, .1, 18.8)], [(3.0, .1, 17.3), (2.9, 0, 19.4)],
            [(-.2, 3.4, 12.8), (1.4, 4.4, 14.0)], [(.2, -3.3, 10.6), (-1.3, -4.6, 11.8)])):
        root = min(boughs, key=lambda p: (p - Vector(pts[0])).length)      # every twig starts on a bough
        limb([tuple(root)] + pts[1:], .42, .1, bark, 3, 2)
    for i, (x, y, s) in enumerate(((-3.6, -1.2, 2.2), (3.4, -1.8, 2.0), (4.2, .8, 1.3), (-2.2, 2.6, 1.6))):
        crag((x, y, s * .25), (s, s * .85, s * .75), ROCK if i % 2 else ROCKD, 10, 50 + i, .12, .3)


def frond(az, out, high, droop, m, width, n=8):
    """One leaf of a fern: an arched rib with pointed leaflets that close up into a saw-edged blade."""
    d = Vector((cos(az), sin(az), 0))
    side = Vector((-d.y, d.x, 0))
    at_ = lambda t: d * (out * t) + Vector((0, 0, .5 + high * 4 * t * (1 - t * .62) * .72 - droop * t * t))
    sweep([at_(i / 4) for i in range(5)], [.14, .11, .08, .05, .02], "vleafD:leaf", 3, caps=False)
    for i in range(n):
        t = .1 + .85 * i / n
        p, q = at_(t), at_(t + .85 / n)
        w = width * sin(pi * (.16 + .8 * i / n)) ** .7
        for s in S:
            tip = p.lerp(q, 1.35) + side * s * w - Vector((0, 0, w * .32))
            twoface([p, tip, q] if s > 0 else [q, tip, p], m, .012)
    twoface([at_(.93) + side * .16, at_(1.1), at_(.93) - side * .16], m, .012)


def volcanofern():
    for i in range(7):
        frond(i * 2 * pi / 7 + .15, 3.1 + .2 * (i % 2), 2.3 + .3 * (i % 3), 2.1, ("vleafL:leaf", "vleaf:leaf")[i % 2], 1.2, 9)
    for i in range(3):
        frond(i * 2 * pi / 3 + .7, 2.1, 3.1 + .2 * (i % 2), 1.0, "vleafL:leaf", .85, 7)
    crag((.5, -1.4, .45), (1.7, 1.2, 1.1), ROCKL, 9, 3, .12)
    crag((-1.0, -.9, .3), (1.1, 1.0, .8), ROCK, 8, 4, 0)


def steamvent():
    lathe([(0, 2.1), (.8, 1.7), (1.8, .8), (2.6, .08), (2.7, 0)], [FIRE, FIRE, "vrockD:crag", ROCKD], n=12)
    for i, (x, y, h) in enumerate(((0, 0, 1.2), (-.7, .3, .7), (.6, -.4, .8), (.3, .7, .6), (-.4, -.6, .5))):
        lathe([(.45, 1.5), (.3, 1.7 + h * .5), (0, 1.9 + h)], FIRE, (x, y, 0), n=5, angle=30)
    for i in range(8):
        a = i * pi / 4 + .2
        h = 2.4 + .7 * ((i * 3) % 3) / 2
        crag((cos(a) * 2.25, sin(a) * 2.25, h * .42), (2.0, 1.75, h), ROCK if i % 2 else ROCKD, 13, 60 + i, .14, .14, "g_fire", turn=a)
        b = a + pi / 8
        face([(cos(b - .1) * 1.6, sin(b - .1) * 1.6, .85), (cos(b) * 3.5, sin(b) * 3.5, .06), (cos(b + .1) * 1.6, sin(b + .1) * 1.6, .85)][::-1], FIRE)
        crag((cos(b) * 3.4, sin(b) * 3.4, .35), (1.25, 1.2, 1.0), ROCKL if i % 3 == 0 else ROCK, 8, 80 + i, 0, turn=b)


def flower(p, s=1.0):
    p = Vector(p)
    for i in range(6):
        a = i * pi / 3
        d, e = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        twoface([p, p + d * .65 * s + e * .3 * s + Vector((0, 0, .45 * s)), p + d * 1.35 * s + Vector((0, 0, .7 * s)), p + d * .65 * s - e * .3 * s + Vector((0, 0, .45 * s))], "vflower:leaf", .015)
    ico(tuple(p + Vector((0, 0, .3 * s))), .25 * s, "vyel:coat", 1)


def stonehead():
    """The idol that sneezes: a squat carved face with a heavy brow, jutting jaw and great square ears, in a heap of rocks."""
    head = "vhead:carved"
    box((0, .4, 3.8), (7.4, 6.6, 3.0), "vheadD:coat", .5, seg=1)              # what it sits on
    with at((0, 0, -.9), scale=(1.04, 1, .96)):
        idolhead(head)
    idolheap()


def idolhead(head):
    # one rounded mass, wider at the jaw, so that it reads as a carved boulder and not as stacked blocks
    with at((0, .2, 0), scale=(1, .82, 1)):
        lathe([(0, 4.6), (4.4, 4.6), (5.45, 5.8), (5.55, 7.6), (5.05, 9.4), (5.05, 11.6), (4.8, 13.6), (4.3, 15.2), (3.2, 16.6), (1.6, 17.3), (0, 17.45)], head, n=20, angle=50)
        lathe([(5.0, 13.1), (5.4, 13.3), (5.1, 15.0), (4.55, 15.2)], "vblockD:carved", n=20, angle=30)
    box((0, -4.3, 5.6), (5.4, 1.5, 1.8), head, .75, seg=2)                  # chin
    front = -4.15
    for s in S:                                          # one heavy brow ledge in two halves, eyes shut with joy, cheeks
        chunk((s * .25, front - .65, 12.3), (s * 4.3, front + .35, 11.7), 1.4, head, .5)
        sweep(curve([(s * 3.6, front - .05, 9.9), (s * 2.3, front - .5, 11.1), (s * .9, front - .1, 9.9)], 4), .46, "vheadD:coat", 6)
        ico((s * 3.1, front + .05, 8.8), (1.25, .8, .85), "vorange:coat", 1)
    box((0, front - .25, 10.2), (1.4, 1.3, 2.6), head, .6, seg=2)           # nose
    ico((0, front - .65, 9.2), (1.3, 1.0, .85), head, 2)
    low = front - .75
    mouth = [(-3.5, 8.0), (0, 8.2), (3.5, 8.0), (2.8, 6.6), (1.4, 5.9), (0, 5.7), (-1.4, 5.9), (-2.8, 6.6)]
    face([(x, low + .15, z) for x, z in mouth], "vheadD:coat")
    sweep([(x, low, z) for x, z in mouth + mouth[:1]], .5, head, 5)
    ico((0, low + .15, 6.3), (1.6, .35, .55), "vshV:coat", 1)
    box((0, low + .05, 7.8), (4.6, .35, .55), "vblock:carved", .08, seg=1)
    for s in S:                                          # square ears that stand out from the sides
        x = s * 5.75
        box((x, -.6, 9.0), (2.5, 3.4, 5.4), head, .8, seg=2)
        line = [(x - .7 * s, 7.4), (x + .6 * s, 7.4), (x + .6 * s, 10.6), (x - .5 * s, 10.6), (x - .5 * s, 8.6), (x + .1 * s, 8.6)]
        for a, b in zip(line, line[1:]):
            beam((a[0], -2.4, a[1]), (b[0], -2.4, b[1]), .4, "vheadD:coat")
    box((0, -4.25, 14.1), (2.6, .9, 2.6), head, .4, seg=1)
    box((0, -4.75, 14.1), (1.2, .2, 1.4), "vheadD:coat", 0)
    for x in (-3.0, 3.0):
        box((x, -3.85, 14.1), (1.3, .7, 1.3), head, .25, seg=1)
    # moss in many small soft clumps over the crown, and some that hangs down
    for i in range(22):
        a = i * 2.39996
        q = ((i + .5) / 22) ** .5
        x, y = cos(a) * q * 3.9, sin(a) * q * 3.1 + .2
        crag((x, y, 17.45 - 2.1 * q * q), (2.0 - .6 * q, 1.8 - .5 * q, 1.0), "vmoss:moss", 9, 100 + i, 0)
    for i, (x, y, z, h) in enumerate(((-4.4, -2.0, 14.6, 2.6), (-2.2, -4.15, 15.3, 1.4), (4.3, -2.4, 14.6, 1.8))):
        twoface([(x - .8, y, z), (x + .8, y, z), (x + .3, y - .25, z - h * .55), (x, y - .3, z - h), (x - .4, y - .25, z - h * .6)], "vmoss:moss")


def idolheap():
    for i, (x, y, z, w, d, h) in enumerate(((-4.1, -3.2, 2.4, 4.8, 4.6, 5.2), (.2, -4.4, 1.8, 5.4, 3.6, 3.8), (4.3, -3.0, 2.2, 4.6, 4.8, 4.8), (-4.4, 1.4, 2.2, 4.4, 6.0, 4.6), (4.5, 1.6, 2.1, 4.2, 6.0, 4.4), (0, 2.6, 3.0, 9.4, 7.0, 6.2))):
        crag((x, y, z), (w, d, h), ROCK if i % 2 else ROCKL, 10, 90 + i, .25, .05)
    for i, (x, y, z, s) in enumerate(((-4.3, -3.6, 4.2, 3.0), (4.5, -3.4, 3.8, 2.4), (.6, -4.6, 3.1, 2.2))):
        crag((x, y, z), (s, s * .8, .8), "vmoss:moss", 8, 110 + i, 0)
    flower((-3.6, -5.4, 2.0), 1.5)
    flower((4.3, -5.2, 2.2), 1.3)


ROCKS = {"BasaltColumns": basaltcolumns, "BlackBoulder": blackboulder, "ObsidianSpike": obsidianspike, "AshTree": ashtree, "VolcanoFern": volcanofern, "SteamVent": steamvent, "StoneHead": stonehead}
