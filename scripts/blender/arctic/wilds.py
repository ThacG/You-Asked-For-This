"""Ice, trees, rock and the mammoth in its block."""
from crags import chunk, peak, ice_wall
from snowkit import *  # noqa: F403
import random

NEEDLE = ["apine:foliage", "apine:foliage", "apineD:foliage", "apineL:foliage"]


def cap(x, y, z, rx, ry, h, seed=0, sub=2):
    """A soft hat of snow."""
    ico((x, y, z), (rx, ry, h), SNOW, sub, .14, 1.0, (0, 0, seed * 47 % 90), 75, seed=seed)


def ice_cliff():
    """One craggy wall of glacier ice that steps down to the right, with broken blocks at its foot."""
    xs = [-20.3, -18.2, -15.6, -13.0, -10.6, -7.8, -5.2, -2.9, -.2, 2.6, 5.0, 7.7, 10.4, 12.8, 15.4, 17.9, 20.2]
    tops = [27.0, 31.5, 33.6, 34.4, 33.0, 31.0, 31.8, 29.0, 29.6, 27.4, 24.0, 24.8, 22.6, 23.4, 18.0, 18.6, 14.5]
    ice_wall(xs, tops, 5)
    for i, (x, y, sx, sy, sz, t) in enumerate(((-16.6, -7.3, 6.2, 4.2, 9.0, 12), (-10.8, -8.0, 4.0, 3.2, 4.6, -30), (-2.4, -7.4, 7.0, 4.0, 7.4, -8), (4.4, -8.1, 3.8, 3.0, 3.8, 40), (10.0, -7.2, 6.4, 4.2, 8.6, 6), (16.6, -7.2, 5.2, 4.0, 5.4, -22))):
        chunk(x, y, 0, sx, sy, sz, i, t)
        if i % 2 == 0:
            drift(x, y, sx * .9, sy * .9, 1.3, 56, 60 + i, sz * .86)
    for i, (x, y, z, sx, sz, t) in enumerate(((-7.6, -6.3, 13.0, 5.2, 7.5, 34), (6.4, -6.2, 9.0, 4.4, 7.0, -30), (-14.0, -5.9, 17.0, 4.0, 6.5, -20))):          # slabs that have split off the face
        chunk(x, y, z, sx, 3.4, sz, 11 + i, t)
        drift(x, y - .2, sx * .9, 3.0, 1.2, 48, 70 + i, z + sz * .84)
    for i, (x, y, w, d, h) in enumerate(((-15, -7.6, 11, 4.4, 2.2), (-6, -8.0, 11, 4.0, 1.9), (3.5, -7.8, 11, 4.2, 2.3), (13.6, -7.6, 11, 4.4, 2.0), (-14, 7.6, 10, 4.4, 2), (10, 7.6, 12, 4.4, 2))):
        drift(x, y, w, d, h, 80, 20 + i)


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
    """One great leaning peak and a smaller one beside it, snow lying on their slopes."""
    peak(-1.4, .2, 9.0, 7.6, 24.0, (-2.6, .8), 10, 4, .3)
    peak(6.6, -1.2, 5.4, 5.8, 15.0, (1.6, .2), 8, 9, .9)
    peak(1.0, -5.0, 5.6, 4.4, 8.6, (-.6, -.6), 8, 13, .1)
    for i, (x, y, sx, sy, sz, t) in enumerate(((-8.6, -5.2, 4.2, 3.4, 4.6, 24), (8.4, -5.8, 3.6, 3.0, 3.6, -18), (-5.4, -7.0, 3.0, 2.6, 2.8, 50))):
        chunk(x, y, 0, sx, sy, sz, i + 3, t)
    for i, (x, y, w, d, h) in enumerate(((-6.4, -7.2, 11, 5.4, 2.0), (4, -7.8, 11, 5.0, 1.8), (9.0, 2.4, 6.4, 9, 1.7), (-9.0, 2.4, 6.4, 9, 1.6), (0, 7.8, 13, 5.0, 1.9))):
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


def hairline(pts, wide=.085):
    """A crack in the ice: a hair of white that jerks from side to side, forks once and dies out."""
    g = random.Random(int(sum(abs(c) * 97 for p in pts for c in p)))
    pts = [Vector(p) for p in pts]
    line = [pts[0]]
    for p, q in zip(pts, pts[1:]):
        flat_ = Vector((1, 0, 0)) if abs(p.x) > 5.4 and abs(q.x) > 5.4 else Vector((0, 1, 0))
        side = (q - p).cross(flat_).normalized()
        line += [p.lerp(q, t) + side * g.uniform(-.34, .34) for t in (.3, .66)] + [q]
    last = len(line) - 1
    sweep([tuple(p) for p in line], [wide * (1 - .7 * i / last) for i in range(len(line))], SNOW, 3)
    k = g.randrange(2, last)
    p, way = line[k], line[k] - line[k - 1]
    flat_ = Vector((1, 0, 0)) if abs(p.x) > 5.4 else Vector((0, 1, 0))
    fork = way.normalized() * .5 + way.cross(flat_).normalized() * g.choice((-.8, .8))
    sweep([tuple(p), tuple(p + fork * .7 + way * .15), tuple(p + fork * 1.5)], [wide * .6, wide * .45, wide * .15], SNOW, 3)


def ice_block():
    """The block: a chunky lump of ice with broken corners (a part named Ice), cracks and deep blue inside, snow on top and around."""
    g = np.random.default_rng(12)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1)
    cuts = [(Vector(n).normalized(), d) for n, d in (((1, -1, 1), 8.4), ((-1, -1, .9), 8.6), ((-1, 1, 1), 9.0), ((1, 1, .7), 9.6), ((1, -1, -.2), 9.4), ((-1, -.4, 0), 6.6))]
    for v in bm.verts:
        u_ = v.co.normalized()
        r = (abs(u_.x) ** 4.6 + abs(u_.y) ** 4.6 + abs(u_.z) ** 4.6) ** (-1 / 4.6)
        p = Vector((u_.x * r * 5.9, u_.y * r * 7.6, u_.z * r * 7.2))
        p *= 1.02 + .085 * sin(p.x * .95 + p.z * .75) * sin(p.y * .85 - p.z) + float(g.uniform(-.026, .026))
        for n_, d in cuts:
            over = p.dot(n_) - d
            if over > 0:
                p -= n_ * over
        v.co = Vector((p.x, p.y, max(0., p.z + 7.15)))
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(5), verts=bm.verts, edges=bm.edges)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    emit(bm, "ICEPART", 10, flat=True)
    pad(0, 0, 13.6, 8.6, 12.0, 1.2, 320, 3, sag=True, lumps=9)
    for i, (x, y, w, d) in enumerate(((-2.6, -4.6, 7, 6), (2.8, 3.6, 6.4, 8), (1.6, -3.4, 6, 6.6))):          # lumpy snow on the crown
        drift(x, y, w, d, 1.0, 60, 90 + i, 14.0)
    icicles((-3.8, -6.6, 14.0), (3.8, -6.6, 14.0), 9, 1.9, .34, 2)
    icicles((4.8, -5.4, 14.0), (4.8, 5.4, 14.0), 8, 1.6, .3, 3)
    icicles((-4.8, -5.4, 14.0), (-4.8, 5.4, 14.0), 8, 1.6, .3, 4)
    for pts in ([(-5.0, -7.6, 14.2), (-3.9, -7.6, 11.6), (-4.6, -7.7, 9.0), (-3.4, -7.6, 6.4)], [(-3.9, -7.6, 11.6), (-2.2, -7.5, 10.4), (-1.6, -7.5, 9.0)],
                [(4.6, -7.0, 8.0), (3.6, -7.5, 5.4), (4.4, -7.4, 3.2), (3.4, -7.6, .4)], [(3.6, -7.5, 5.4), (2.0, -7.6, 4.4)], [(1.4, -7.5, 14.2), (2.4, -7.6, 12.4), (1.8, -7.6, 11.4)],
                [(5.6, -5.2, 14.2), (4.9, -6.6, 11.0), (5.5, -6.5, 8.4)], [(5.9, -2.0, 14.2), (6.0, .2, 10.2), (5.9, -.8, 7.6), (6.0, 1.4, 4.2)], [(6.0, .2, 10.2), (5.9, 3.4, 8.4)],
                [(-5.9, 3.0, 14.2), (-6.0, .6, 9.8), (-5.9, 2.0, 7.0), (-6.0, 0, 3.6)], [(-6.0, .6, 9.8), (-5.9, -3.0, 8.0)], [(1.0, 7.6, 14.2), (-1.0, 7.7, 10.0), (.6, 7.7, 6.8)]):
        hairline(pts)
    block(0, .4, .2, 10.6, 14.0, .4, ICEX)                      # the deep blue floor of the block
    for i, (x, y, sx, sy, sz, t) in enumerate(((-3.4, 5.8, 4.2, 2.6, 9.6, 14), (.6, 6.2, 4.6, 2.4, 12.0, -6), (4.0, 5.4, 3.4, 2.8, 7.4, -24))):          # blue depth behind him
        chunk(x, y, 0, sx, sy, sz, i + 1, t, )
    for i, (x, y, sx, sz) in enumerate(((-4.7, -6.6, 2.4, 3.4), (4.7, -6.2, 2.2, 4.4), (-5.2, 1.0, 1.8, 2.6))):
        chunk(x, y, 0, sx, sx, sz, i + 8, i * 40)
    for i, (x, y, w, d, h) in enumerate(((-3.6, -6.8, 5.6, 3.0, 1.8), (3.4, -6.8, 5.8, 3.0, 1.5), (-4.8, 0, 3.2, 10, 1.6), (4.8, 1, 3.2, 10, 1.9), (0, 6.8, 10, 3.0, 2.0))):
        drift(x, y, w, d, h, 100, 80 + i)


def lock(p, out, down, long, wide, m):
    """One thick lock of hair: broad where it grows, hanging down over the next one, ending in a soft point."""
    p, out = Vector(p), Vector(out).normalized()
    d = Vector(down) - out * Vector(down).dot(out)
    d = d.normalized() if d.length > .1 else Vector((0, 0, -1))
    side = d.cross(out).normalized()
    bm = bmesh.new()
    rows = []
    for t, w, lift in ((-.08, .75, -.1), (.4, 1.0, .34), (.76, .66, .42)):
        c = p + d * (long * t) + out * (wide * lift) + Vector((0, 0, -long * .25 * max(0, t)))
        th = wide * .34 * w
        rows.append([bm.verts.new(c + side * (wide * w / 2)), bm.verts.new(c + out * th), bm.verts.new(c - side * (wide * w / 2)), bm.verts.new(c - out * th * .5)])
    tip = bm.verts.new(p + d * long + out * (wide * .3) + Vector((0, 0, -long * .27)))
    for a_, b_ in zip(rows, rows[1:]):
        for i in range(4):
            bm.faces.new((a_[i], a_[(i + 1) % 4], b_[(i + 1) % 4], b_[i]))
    for i in range(4):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % 4], tip))
    bm.faces.new(rows[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 50)


def mammoth():
    """Friendly: a domed head with a tuft, wide open eyes, curled tusks and trunk, a shaggy coat down to the feet."""
    fur, dark, pale = "amam:fur", "amamD:fur", "amamL:fur"
    g = np.random.default_rng(8)
    with at((0, .6, 0), (0, 0, -24)):
        body = S.join(S.ball((0, 1.7, 6.0), (3.5, 4.2, 3.6)), S.ball((0, .2, 7.4), (3.2, 2.9, 3.2)), S.ball((0, 4.2, 4.9), (2.8, 2.5, 2.8)), k=1.2)
        S.sculpt(S.rough(body, .1, 1.2, 2), (-4.2, -3.2, 1.6), (4.2, 7.2, 11.2), fur, 1100, 56)
        head = S.join(S.ball((0, -2.9, 7.3), (2.7, 2.4, 2.7)), S.ball((0, -2.5, 9.6), (2.0, 1.9, 1.7)), S.ball((0, -3.6, 6.0), (1.8, 1.8, 1.7)), k=.9)
        S.sculpt(head, (-3.1, -5.6, 3.9), (3.1, -.2, 11.5), fur, 1000, 56)
        path = [(0, -4.4, 6.5), (0, -5.5, 5.2), (0, -5.9, 3.4), (0, -5.9, 2.1), (.45, -6.1, 1.3), (1.35, -6.3, 1.25), (1.85, -6.3, 1.95), (1.4, -6.25, 2.45)]
        trunk = S.path(path, [1.15, .92, .72, .6, .52, .45, .38, .3], .25)
        S.sculpt(S.rough(trunk, .03, .55, 8), (-1.4, -7.2, .7), (2.6, -3.0, 7.9), fur, 650, 64)
        for k, (yy, zz, rr) in enumerate(((-5.45, 5.0, .9), (-5.75, 4.1, .8), (-5.9, 3.2, .72), (-5.9, 2.4, .63))):          # wrinkles of the trunk
            torus((0, yy, zz), rr, .1, dark, (18 - k * 6, 0, 0), n=10, k=3)
        for x in (-1.55, 1.55):
            for y, r in ((-.4, 1.35), (3.8, 1.4)):
                lathe([(0, .25), (r * 1.08, .25), (r * 1.12, .8), (r * .92, 2.3), (r * 1.05, 4.4), (0, 4.6)], fur, (x * (1 if y < 0 else 1.05), y, 0), n=10)
                for k in (-.55, 0, .55):
                    ico((x + k, y - r * 1.04, .62), (.34, .24, .4), "aivory:bone", 1)
                for i in range(7):                                  # the skirt that hangs over the feet
                    a = i * 2 * pi / 7 + (x + y)
                    n_ = (cos(a), sin(a), .15)
                    lock((x * (1 if y < 0 else 1.05) + r * .98 * cos(a), y + r * .98 * sin(a), 3.7), n_, (0, 0, -1), g.uniform(1.7, 2.3), 1.15, fur if i % 2 else dark)
        for row, (v, count, long) in enumerate(((.93, 6, 2.4), (.7, 11, 2.7), (.4, 15, 2.8), (.05, 17, 2.8), (-.3, 16, 2.7), (-.62, 13, 2.2))):
            for i in range(count):
                a = (i + .5 * (row % 2)) * 2 * pi / count + g.uniform(-.1, .1)
                k = (1 - v * v) ** .5
                x, y, z = 3.55 * k * cos(a), 1.7 + 4.25 * k * sin(a), 6.0 + 3.65 * v
                if y < -1.4:
                    continue                                        # the head is there
                down = (0, 1, -.35) if v > .8 else (0, .25, -1)
                lock((x, y, z), (x / 3.55 ** 2, (y - 1.7) / 4.25 ** 2, (z - 6.0) / 3.65 ** 2), down, long * g.uniform(.85, 1.12), 1.5 if v < .9 else 1.3, pick([fur, fur, dark, fur, pale if row == 1 else fur]))
        for i in range(9):                                          # neck and the back of the head
            a = pi * (-.05 + 1.1 * i / 8)
            lock((2.6 * cos(a), -2.5 + 1.0 * abs(sin(a)), 7.4 + 2.3 * sin(a)), (cos(a), .4, sin(a)), (0, .5, -1), 2.2, 1.3, fur if i % 2 else pale)
        for s in (-1, 1):
            for i in range(3):                                      # whiskers of the cheeks
                lock((s * (2.35 - i * .45), -3.7 - i * .4, 6.0 - i * .35), (s * .9, -.45, 0), (s * .1, 0, -1), 2.0, .95, dark if i % 2 else fur)
        for i, (x, y, z, dx, dy, m) in enumerate(((0, -3.2, 11.0, .1, -1, fur), (-.7, -3.0, 10.85, -.8, -.8, dark), (.7, -3.0, 10.85, .8, -.8, dark), (-.3, -2.4, 11.15, -.5, -.3, pale), (.45, -2.3, 11.1, .6, -.1, fur), (0, -1.7, 10.9, 0, 1, dark))):
            lock((x, y, z), (x * .3, dy * .3, 1), (dx, dy, -.25), 2.1, 1.1, m)          # the tuft on the dome
        for s in (-1, 1):
            with at((s * 3.0, -2.2, 7.7), (8, s * 14, s * -40)):
                ico((0, 0, 0), (.4, 1.6, 2.0), dark, 2, .1, 1.4, angle=60, seed=s + 3)
                ico((s * .28, -.1, -.05), (.2, 1.0, 1.35), "amamP:skin", 1, 0, 1, angle=60)
            pts = [(s * 1.25, -4.3, 5.7), (s * 1.95, -5.6, 4.2), (s * 2.7, -6.6, 3.4), (s * 3.2, -7.0, 3.9), (s * 3.2, -6.8, 5.2)]
            sweep(curve(pts, 3), [float(r) for r in np.linspace(.55, .14, len(curve(pts, 3)))], "aivory:bone", 7)
            ico((s * 1.1, -5.22, 7.9), (.66, .42, .76), "awhite:coat", 2, angle=70)          # wide open eyes
            ico((s * 1.0, -5.62, 7.84), (.36, .16, .44), "asoot:fur", 2, angle=70)
            ico((s * 1.0 - .13, -5.78, 8.03), (.11, .06, .12), "awhite:coat", 1)
            sweep([(s * .4, -5.4, 8.8), (s * 1.1, -5.55, 9.05), (s * 1.85, -5.0, 8.75)], [.16, .22, .12], dark, 6)          # raised, friendly brows
            ico((s * 2.0, -4.85, 6.8), (.45, .3, .3), "amamP:skin", 1)
        sweep([(0, 6.3, 5.8), (0, 7.0, 4.6), (0, 7.1, 3.4)], [.35, .28, .16], fur, 6)
        lathe([(0, -.9), (.45, 0), (0, .5)], dark, (0, 7.1, 3.0), n=6)


MODELS = {"IceCliff": ice_cliff, "SnowFir": snow_fir, "FestiveFir": festive_fir, "IceBerg": berg, "IceFloe": ice_floe, "SnowRock": snow_rock,
          "MammothBlock": ice_block, "Mammoth": mammoth}
