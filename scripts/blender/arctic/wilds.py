"""Ice, trees, rock and the mammoth in its block."""
from snowkit import *  # noqa: F403

NEEDLE = ["apine:foliage", "apine:foliage", "apineD:foliage", "apineL:foliage"]


def cap(x, y, z, rx, ry, h, seed=0, sub=2):
    """A soft hat of snow."""
    ico((x, y, z), (rx, ry, h), SNOW, sub, .14, 1.0, (0, 0, seed * 47 % 90), 75, seed=seed)


def ice_cliff():
    """A wall of glacier ice: a few massive crags that step down, snowed-over tops and broken blocks at the foot."""
    g = np.random.default_rng(5)
    #        x,     y,   rx,  ry,    h
    back = [(-11.6, 2.4, 9.0, 6.8, 35.8), (0.6, 3.0, 8.6, 6.4, 30.0), (12.4, 2.6, 8.0, 6.2, 25.0)]
    mid = [(-15.4, -3.2, 5.4, 4.6, 24.0), (-5.6, -2.8, 7.0, 4.8, 20.5), (5.4, -3.4, 6.4, 4.6, 17.0), (15.0, -2.8, 5.4, 4.4, 14.0)]
    low = [(-12.4, -6.2, 5.8, 3.2, 10.5), (-2.0, -6.4, 5.2, 3.0, 7.0), (7.2, -6.4, 5.8, 3.0, 9.0), (15.4, -5.6, 4.0, 3.2, 6.0)]
    for i, (x, y, rx, ry, h) in enumerate(back + mid + low):
        lean = (float(g.uniform(-.8, .8)), float(g.uniform(0, .5)))
        shard(x, y, 0, rx, ry, h - .9, 6 + i % 2, lean, g.uniform(0, 1), .04, mats=(ICED, ICE, ICEL), seed=i, taper=.86, deep=0, rings=4, streak=2)
        pad(x + lean[0], y + lean[1], h - 1.5, rx * 1.6, ry * 1.55, 1.5 if i < 7 else 1.0, 56, i, lumps=3)
        icicles((x + lean[0] - rx * .7, y - ry * .8, h - 1.3), (x + lean[0] + rx * .7, y - ry * .8, h - 1.3), 3, 2.6, .36, i)
    for i, (x, y, w, d, h) in enumerate(((-15, -7.4, 11, 4.6, 2.8), (-5, -7.8, 11, 4.0, 2.2), (4.5, -7.6, 11, 4.4, 3.0), (13.6, -7.2, 11, 4.4, 2.2), (-16, 6.6, 8, 5, 2), (12, 7.0, 10, 4.6, 2))):
        drift(x, y, w, d, h, 70, 20 + i)


def tree(high, radius, tiers, per, seed=0, lights=False):
    """A fir in tiers: every branch a jagged green fan with its own cushion of snow."""
    g = np.random.default_rng(seed + 9)
    lathe([(1.15, 0), (.85, high * .3), (.45, high * .62), (0, high * .62)], "abark:bark", n=8)
    tips = []
    for t in range(tiers):
        k = t / (tiers - 1)
        z = high * (.17 + .72 * k)
        r = radius * (1 - .8 * k ** 1.05)
        n = max(5, round(per * (1 - .45 * k)))
        lathe([(r * .55, z - high * .012), (0, z + high * .1)], "apineD:foliage", n=7, angle=30)
        lathe([(0, z - high * .012), (r * .55, z - high * .012)], "apineD:foliage", n=7, angle=30)
        turn = g.uniform(0, 6.3)
        for i in range(n):
            a = turn + i * 2 * pi / n + g.uniform(-.15, .15)
            long = r * g.uniform(.86, 1.08)
            wide = long * sin(pi / n) * 1.25
            droop = long * g.uniform(.3, .46)
            rise = high * .085
            with at((0, 0, z), (0, 0, math.degrees(a))):
                edge = [(0, -.2, rise * .7), (long * .5, -wide, -droop * .5), (long * .68, -wide * .45, -droop * .55), (long * .84, -wide * .62, -droop * .85),
                        (long, 0, -droop * .8), (long * .84, wide * .62, -droop * .85), (long * .68, wide * .45, -droop * .55), (long * .5, wide, -droop * .5), (0, .2, rise * .7)]
                bm = bmesh.new()
                top = bm.verts.new((long * .45, 0, rise * .28 - droop * .25))
                bot = bm.verts.new((long * .45, 0, -droop * .75))
                e = [bm.verts.new(p) for p in edge]
                for j in range(len(e)):
                    q, s = e[j], e[(j + 1) % len(e)]
                    bm.faces.new((top, q, s))
                    bm.faces.new((bot, s, q))
                bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
                emit(bm, pick(NEEDLE), 25, flat=True)
                ico((long * .5, 0, rise * .22 - droop * .28), (long * .42, wide * .78, max(.3, high * .026)), SNOW, 1, .2, 1.1, (0, math.degrees(math.atan2(droop * .7 + rise * .4, long)), 0), 80, seed=t * 17 + i)
            tips.append((t, (long * .92 * cos(a), long * .92 * sin(a), z - droop * .82)))
    lathe([(radius * .2, high * .88), (0, high)], "apine:foliage", n=7, angle=30)
    lathe([(0, high * .88), (radius * .2, high * .88)], "apine:foliage", n=7)
    cap(0, 0, high * .935, radius * .085, radius * .085, high * .04, seed, 1)
    drift(0, 0, radius * 1.2, radius * 1.2, 1.3, 90, seed)
    return tips


def snow_fir():
    tree(26.0, 7.0, 8, 11, 2)


def festive_fir():
    tips = tree(28.6, 7.5, 7, 9, 7)
    order = [i for i in range(len(tips)) if i % 3 == 0][:14]
    for k, i in enumerate(order):
        x, y, z = tips[i][1]
        ico((x * .97, y * .97, z - 1.0), 1.15, "abred:shiny" if k % 3 else "agold:shiny", 1)
    for i, (t, (x, y, z)) in enumerate(tips):                  # fairy lights that sit on the tips
        if i not in order and i % 2 == 0:
            lathe([(0, -.45), (.46, 0), (0, .45)], "g_warm", (x * 1.02, y * 1.02, z + .12), n=4)
    cord = []                                                  # a golden garland that winds up the tree
    for j in range(43):
        k = j / 42
        z = 6.0 + 19.5 * k
        r = 7.0 * (1 - .8 * ((z / 28.6 - .17) / .72) ** 1.05) + .3
        a = k * 2 * pi * 3.2
        cord.append((r * cos(a), r * sin(a), z + (.35 if j % 2 else -.15)))
    sweep(cord, .16, "agold:shiny", 3)
    ico((0, 0, 29.1), .75, "agold:shiny", 1)
    for i in range(5):
        a = i * 2 * pi / 5 + pi / 2
        beam((0, 0, 29.1), (1.5 * cos(a), 0, 29.1 + 1.5 * sin(a)), .28, "g_yellow", .2) if i != 0 else beam((0, 0, 29.1), (0, 0, 30.3), .28, "g_yellow", .2)


def berg():
    """One great peak with a shoulder on each side and snow on the ledges."""
    #        x,    y,   rx,  ry,  h,   peak, leanx, sides
    big = [(1.6, 1.6, 9.0, 7.4, 24.0, .55, -2.6, 6), (-5.4, .2, 6.4, 6.0, 15.0, .46, -.6, 5), (7.4, .2, 4.8, 5.4, 13.0, .42, .7, 5),
           (-1.0, -4.6, 6.0, 4.2, 9.0, .22, 0, 6), (7.0, -5.0, 4.4, 3.6, 6.5, .25, .2, 5), (-8.2, -3.6, 3.8, 4.0, 7.0, .3, -.2, 5)]
    for i, (x, y, rx, ry, h, peak, lean, n) in enumerate(big):
        shard(x, y, 0, rx, ry, h, n, (lean, .3), i * .9, peak, mats=(ICED, ICE, ICEL), seed=i * 3, taper=.72, deep=0, rings=4, streak=2)
        if i >= 3:
            pad(x + lean, y + .3, h * (1 - peak) - .6, rx * 1.3, ry * 1.3, 1.3, 70, 30 + i, lumps=3)
    for x, y, z, rx in ((-5.6, -2.0, 10.4, 6.0), (5.8, -2.4, 8.8, 5.0)):          # snow caught on the shoulders
        pad(x, y, z, rx, 4.2, 1.1, 60, int(z), lumps=3)
    for i, (x, y, w, d, h) in enumerate(((-7, -7.4, 10, 5.6, 2.2), (4, -8.0, 11, 5.0, 2.0), (9.6, 3, 5.6, 9, 1.8), (-9.8, 2, 5.6, 8, 1.7), (0, 8.2, 12, 4.8, 2.0))):
        drift(x, y, w, d, h, 90, 40 + i)


def floe_plate(x, y, rx, ry, h, n, turn, seed):
    g = np.random.default_rng(seed + 71)
    a = [turn + i * 2 * pi / n + g.uniform(-.25, .25) for i in range(n)]
    r = [g.uniform(.82, 1.08) for _ in range(n)]
    ring = lambda k, z: [(x + rx * r[i] * k * cos(a[i]), y + ry * r[i] * k * sin(a[i]), z) for i in range(n)]
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in ring(k, z)] for k, z in ((.86, 0), (1.0, h * .62), (.9, h), )]
    for lo, hi, m in ((0, 1, 1), (1, 2, 2)):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((rows[lo][i], rows[lo][j], rows[hi][j], rows[hi][i])).material_index = m
    bm.faces.new(rows[2]).material_index = 0
    bm.faces.new(rows[0][::-1]).material_index = 1
    emit(bm, [SNOW, ICE, ICEL], 20, flat=True)


def ice_floe():
    for i, (x, y, rx, ry, h, n) in enumerate(((-1.6, .2, 2.5, 2.3, 1.45, 7), (1.9, -1.0, 2.1, 1.9, 1.72, 6), (1.5, 1.7, 2.1, 1.6, 1.2, 6), (-.9, -2.2, 1.7, 1.3, 1.1, 5), (-2.9, 2.2, 1.4, 1.1, .9, 5), (3.6, .8, .95, 1.0, 1.0, 5), (-3.7, -1.3, .8, .9, .8, 5))):
        floe_plate(x, y, rx, ry, h, n, i * .9, i)
    for x, y, z, turn in ((-1.6, .2, 1.46, 20), (1.9, -1.0, 1.73, -50), (1.5, 1.7, 1.21, 70)):          # cracks in the plates
        for dx, dy, w, a in ((-.6, .2, 1.3, 15), (.35, -.15, 1.0, -30), (.2, .5, .7, 70)):
            with at((x, y, z), (0, 0, turn)):
                block(dx, dy, 0, w, .09, .04, ICE, 0, (0, 0, a))


def snow_rock():
    rock = S.rough(S.join(S.boulder((-.5, 0, 2.2), (7.3, 6.6, 5.7), 11, .22, .45), S.boulder((2.2, -.6, 1.5), (4.2, 4.8, 3.8), 8, .2, .55, (0, 0, 24)), k=.4), .06, 1.6, 3)
    S.sculpt(clip(rock), (-5.2, -4.2, -.3), (5.2, 4.2, 5.8), "arock:crag", 620, 56)
    cover = lambda p: rock(p) - .3 - .12 * np.sin(p[:, 0] * 2.1) * np.sin(p[:, 1] * 2.4)
    line = lambda p: (3.75 + .65 * np.sin(p[:, 0] * 1.5 + 1) + .35 * np.sin(p[:, 1] * 2.2)) - p[:, 2]
    S.sculpt(S.both(cover, line, .3), (-5.4, -4.4, 2.4), (5.4, 4.4, 6.3), SNOW, 560, 64)
    for i, (x, y, z) in enumerate(((-2.6, -2.8, 1.4), (.2, -3.05, 2.2), (2.6, -2.7, 1.1), (-3.8, 0, 2.0), (3.9, .2, 1.3), (-1.2, -2.9, .8), (1.5, 2.6, 1.8))):
        stone(x, y, z, 1.35, .62, 1.05, pick([ROCK, ROCKD]), i * 37, 1, .25, i)          # broken faces of the boulder
    capstone(-3.6, -2.6, .55, 1.0, .9, .8, "arockD:crag", True, 4)
    capstone(3.6, 2.4, .5, .9, 1.0, .7, "arockD:crag", False, 5)
    drift(-2.6, -2.4, 4.0, 3.0, .7, 60, 6)
    drift(2.7, -2.6, 3.8, 2.8, .65, 60, 7)


def ice_block():
    """The block: a clear, faceted cube (a part named Ice), snow on top and at its foot."""
    g = np.random.default_rng(12)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges, cuts=3, use_grid_fill=True)
    for v in bm.verts:
        p = v.co * 2
        edge = sum(abs(c) > .99 for c in p)
        shrink = 1 - (.035 if edge > 1 else 0) - (.035 if edge > 2 else 0)
        v.co = Vector((p.x * 6.15 * shrink, p.y * 8.2 * shrink, 7.1 + p.z * 7.0 * shrink))
        if p.z > -.99:
            v.co += Vector((g.uniform(-.45, .25), g.uniform(-.35, .35), g.uniform(-.5, .25)))
    bmesh.ops.triangulate(bm, faces=bm.faces)
    emit(bm, "ICEPART", 10, flat=True)
    for i, (x, y, w, d) in enumerate(((0, 0, 11.6, 15.6),)):
        pad(x, y, 13.75, w, d, .95, 420, 3, sag=True, lumps=9)
    icicles((-5.6, -8.2, 13.9), (5.6, -8.2, 13.9), 9, 1.7, .26, 2)
    icicles((6.1, -7.6, 13.9), (6.1, 7.6, 13.9), 8, 1.4, .24, 3)
    icicles((-6.1, -7.6, 13.9), (-6.1, 7.6, 13.9), 8, 1.4, .24, 4)
    for i, (x, y, w, d, h) in enumerate(((-3.8, -6.4, 5.6, 3.0, 1.7), (3.6, -6.6, 5.6, 2.6, 1.3), (-4.8, 0, 3.2, 9, 1.5), (4.8, 1, 3.2, 9, 1.8), (0, 6.8, 10, 3.0, 2.0))):
        drift(x, y, w, d, h, 100, 80 + i)
    for i, (x, y) in enumerate(((-4.9, -6.6), (5.0, -4.2), (4.6, 6.4))):
        shard(x, y, 0, 1.5, 1.5, 4.6 + i * 1.3, 5, (0, 0), i, .3, seed=90 + i)


def mammoth():
    """Asleep on its feet: closed eyes, a smile, big curled tusks."""
    fur, dark = "amam:fur", "amamD:fur"
    with at((0, .6, 0), (0, 0, -24)):
        body = S.join(S.ball((0, 1.7, 6.0), (3.6, 4.3, 3.7)), S.ball((0, .2, 7.4), (3.3, 3.0, 3.3)), S.ball((0, 4.2, 4.9), (2.9, 2.6, 2.9)), k=1.2)
        S.sculpt(S.rough(body, .13, 1.2, 2), (-4.2, -3.2, 1.6), (4.2, 7.2, 11.2), fur, 1700, 64)
        head = S.join(S.ball((0, -2.9, 7.3), (2.7, 2.4, 2.7)), S.ball((0, -2.6, 9.3), (1.9, 1.8, 1.5)), S.ball((0, -3.6, 6.0), (1.8, 1.8, 1.7)), k=.9)
        S.sculpt(S.rough(head, .06, .9, 5), (-3.1, -5.6, 3.9), (3.1, -.2, 11.1), fur, 1100, 56)
        trunk = S.path([(0, -4.3, 6.4), (0, -5.1, 4.8), (0, -5.2, 3.0), (.3, -5.3, 1.9), (1.2, -5.5, 1.5), (1.7, -5.6, 2.1)], [1.15, .95, .72, .58, .5, .42], .25)
        S.sculpt(S.rough(trunk, .04, .55, 8), (-1.4, -6.8, .8), (2.4, -3.0, 7.8), "amam:fur", 650, 60)
        for k, (yy, zz, rr) in enumerate(((-5.0, 4.6, .82), (-5.2, 3.7, .72), (-5.22, 2.85, .66), (-5.3, 2.15, .58))):          # wrinkles of the trunk
            torus((0, yy, zz), rr, .09, dark, (10 + k * 7, 0, 0), n=10, k=3)
        for x in (-1.55, 1.55):
            for y, r in ((-.4, 1.35), (3.8, 1.4)):
                lathe([(0, .25), (r * 1.08, .25), (r * 1.12, .8), (r * .92, 2.3), (r * 1.05, 4.4), (0, 4.6)], fur, (x * (1 if y < 0 else 1.05), y, 0), n=10)
                for k in (-.55, 0, .55):
                    ico((x + k, y - r * .98, .62), (.32, .22, .36), "aivory:bone", 1)
        for s in (-1, 1):
            # ears, tusks and closed eyes
            with at((s * 3.0, -2.3, 7.9), (8, s * 14, s * -40)):
                ico((0, 0, 0), (.4, 1.6, 2.1), dark, 2, .12, 1.4, angle=60, seed=s + 3)
                ico((s * .28, -.1, -.05), (.2, 1.0, 1.4), "amamP:skin", 1, 0, 1, angle=60)
            pts = [(s * 1.25, -4.2, 5.7), (s * 1.9, -5.5, 4.1), (s * 2.55, -6.5, 3.2), (s * 3.0, -6.9, 3.6), (s * 3.05, -6.8, 4.8)]
            sweep(curve(pts, 3), [float(r) for r in np.linspace(.55, .14, len(curve(pts, 3)))], "aivory:bone", 7)
            lid = [(s * (1.0 + .34 * k), -5.12 + .04 * abs(k) + abs(k) * .04, 7.75 - .22 * (1 - k * k)) for k in (-1, -.5, 0, .5, 1)]
            sweep(lid, .11, "asoot:fur", 5)
            ico((s * 1.55, -4.85, 6.85), (.42, .24, .28), "amamP:skin", 1)
        g = np.random.default_rng(8)
        for i in range(120):                                      # shaggy locks that hang from the coat
            a, h = g.uniform(0, 6.28), g.uniform(-.75, .45)
            k = (1 - h * h) ** .5
            x, y, z = 3.55 * k * cos(a), 1.7 + 4.25 * k * sin(a), 6.0 + 3.65 * h
            lathe([(0, -g.uniform(1.1, 2.0)), (.4, 0), (0, .4)], fur if i % 3 else ("amamL:fur" if i % 2 else dark), (x, y, z), n=4, angle=30)
        for i in range(170):                                      # a second, looser layer of long hair on the back and flanks
            a_, h = g.uniform(0, 6.28), g.uniform(-.45, .85)
            k = (1 - h * h) ** .5
            x, y, z = 3.6 * k * cos(a_), 1.7 + 4.3 * k * sin(a_), 6.0 + 3.75 * h
            lathe([(0, -g.uniform(1.0, 2.2)), (.34, 0), (0, .3)], pick([fur, fur, "amamL:fur", fur]), (x, y, z), n=3, angle=30)
        for i in range(7):                                        # a tuft of hair on the head and along the back
            x = (i - 3) * .45
            lathe([(.42, 0), (0, 1.5 - abs(i - 3) * .2)], dark, (x, -2.6 + (i % 2) * .5, 10.35), (-18 + (i % 2) * 30, (i - 3) * 14, 0), n=5)
        for i in range(12):
            a = i * pi / 6
            lathe([(.55, 0), (0, -1.5)], fur, (3.25 * cos(a), 1.7 + 3.9 * sin(a), 3.9), (0, 0, 0), n=5)
        sweep([(0, 6.3, 5.8), (0, 7.0, 4.6), (0, 7.1, 3.4)], [.35, .28, .16], fur, 6)
        lathe([(0, -.6), (.42, 0), (0, .5)], dark, (0, 7.1, 3.0), n=6)


MODELS = {"IceCliff": ice_cliff, "SnowFir": snow_fir, "FestiveFir": festive_fir, "IceBerg": berg, "IceFloe": ice_floe, "SnowRock": snow_rock,
          "MammothBlock": ice_block, "Mammoth": mammoth}
