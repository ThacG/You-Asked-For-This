"""Three monsters from Concept_Monsters4_A: the snowman, the big capybara (Loafer) and the tiger.

The snowman's joints are the row Snowman in src/run/shared/CrowdArt.luau. Loafer is PetArt's capybara times 1.35 and Tiger CreatureArt's cat times
1.6, see huge() there. Feet on z 0, front towards -Y.
Usage: ../boss_desk/make.sh build ../creatures/snowbeasts.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403

SIDES = (-1, 1)
B, P, R = S.ball, S.path, S.rod
unit = lambda v: Vector(v).normalized()


def solid(form, m, tris, *zones, pad=.3, fine=88, flat=.6):
    """clay() that finds its own room. zones are (form, material), the first one counts."""
    g = np.stack(np.meshgrid(np.arange(-5, 5, .17, dtype=np.float32), np.arange(-6, 6, .17, dtype=np.float32), np.arange(-.4, 8.6, .17, dtype=np.float32), indexing="ij"), -1).reshape(-1, 3)
    q = g[form(g) < .1]
    clay(form, tuple(map(float, q.min(0) - pad)), tuple(map(float, q.max(0) + pad)), m, tris, tones(*zones) if zones else None, [f for f, _ in zones], fine, flat=flat)


def spread(n, c, r, seed=1):
    """n points evenly over an ellipsoid, with the direction out of it."""
    rr, out = random.Random(seed), []
    for i in range(n):
        h = 1 - 2 * (i + .5) / n
        a, w = i * 2.399963 + rr.uniform(-.2, .2), (1 - h * h) ** .5
        d = Vector((w * sin(a), -w * cos(a), h))
        out.append((Vector((c[0] + d.x * r[0], c[1] + d.y * r[1], c[2] + d.z * r[2])), d, rr.uniform(0, 1)))
    return out


# ---------------------------------------------------------------- the snowman: it was here before the snow

SNOW, SHADE, ICE, TWIG, COAL = "snow:plaster", "ceramic:plaster", "water:ceramic", "woodD:bark", "ink:stone"
RED, GREEN, CUFF = "darkred:cloth", "leafB:cloth", "red:cloth"


def snow_ball(c, r, n, lump, seed):
    """A ball of packed snow: many shallow lumps on it."""
    bumps = [B(tuple(p - d * lump * .55), (lump * (.8 + .5 * t),) * 3) for p, d, t in spread(n, c, r, seed)]
    return S.join(B(c, r), S.join(*bumps, k=.12), k=.14)


def crystal(at_, way, size):
    d = unit(way)
    with at(tuple(Vector(at_)), tuple(math.degrees(a) for a in d.to_track_quat("Z", "Y").to_euler())):
        lathe([(0, -size * .5), (size * .55, -size * .2), (size * .45, size * .45), (0, size * .9)], ICE, n=5, angle=20)


def stick(pts, r, m=TWIG, k=5):
    sweep(pts, [r * (1 - .45 * i / (len(pts) - 1)) for i in range(len(pts))], m, k, angle=60)


def dress_snow(form, c, r, twigs, ices, seed, clear=None):
    for k, (p, d, t) in enumerate(spread(twigs + ices, c, (r[0] * 1.3, r[1] * 1.3, r[2] * 1.3), seed)):
        hit = S.touch(form, tuple(p), tuple(-d), 4)
        if not hit or (clear and clear(*hit)):
            continue
        h = Vector(hit)
        if k % 2 == 0 and k // 2 < twigs or k >= 2 * ices:
            a, b = h - d * .12, h + d * (.34 + .2 * t) + Vector((0, 0, .1))
            stick([a, (a + b) / 2 + Vector((0, 0, .03)), b], .055)
            stick([(a + b) / 2, (a + b) / 2 + d * .1 + Vector((0, 0, .17))], .035)
        else:
            crystal(h + d * .02, d + Vector((0, 0, .3)), .34 + .14 * t)


BALL_C, BALL_R = (0, 0, 1.74), (2.25, 1.84, 1.82)


def snow_base():
    """Rolls around its middle, so it is round and closed on all sides."""
    form = snow_ball(BALL_C, (BALL_R[0] - .06, BALL_R[1] - .06, BALL_R[2] - .06), 42, .38, 3)
    solid(form, SNOW, 900, fine=72, flat=.3)
    dress_snow(form, BALL_C, BALL_R, 7, 9, 5)
    for p, d, t in spread(26, BALL_C, (BALL_R[0] + .01, BALL_R[1] + .01, BALL_R[2] + .01), 11):             # flakes of packed snow
        hit = S.touch(form, tuple(p + d), tuple(-d), 3)
        if hit:
            n = normal(form, hit)
            with at(tuple(Vector(hit) - n * .025), tuple(math.degrees(a) for a in n.to_track_quat("Z", "Y").to_euler())):
                lathe([(.17 + .08 * t, 0), (.1, .06), (0, .075)], SHADE if t < .55 else "stone:plaster" if t < .62 else SNOW, n=6, angle=80, rot=(0, 0, t * 60))


def knit(pts, wide, thick, band, start=0, normal_=None):
    """A knitted band along pts, striped red and green every band studs."""
    mid = [Vector(q) for q in curve(pts, 3)]
    run_, rows, mats = 0, [[], [], [], [], []], []
    for i, p in enumerate(mid):
        t = (mid[min(i + 1, len(mid) - 1)] - mid[max(i - 1, 0)]).normalized()
        out = Vector(normal_(p)).normalized()
        across = t.cross(out).normalized()
        if across.z < 0:
            across = -across
        for j, (row, w) in enumerate(zip(rows, (-.5, -.25, 0, .25, .5))):
            row.append(tuple(p + across * w * wide + out * (.035 if j % 2 else 0)))
        run_ += (p - mid[i - 1]).length if i else 0
        mats.append(int((run_ + start) / band) % 2)
    if Vector(np.cross(np.array(rows[2][1]) - np.array(rows[2][0]), np.array(rows[3][0]) - np.array(rows[2][0]))).dot(Vector(normal_(mid[0]))) < 0:
        rows.reverse()
    sheet(rows, thick, [RED, GREEN], None, None, lambda i, j: mats[j], 50)


BODY_C = (0, 0, 3.62)


def snow_body():
    form = snow_ball(BODY_C, (1.88, 1.7, 1.32), 30, .32, 7)
    solid(form, SNOW, 800, fine=72, flat=.3)
    dress_snow(form, BODY_C, (1.92, 1.74, 1.34), 4, 3, 9, lambda x, y, z: (y < -.8 and abs(x) < 1.2) or z > 4.5 or z < 3.1 or abs(x) > 1.2 and z > 3.8)
    for z in (4.05, 3.55):
        y = front(form, -.1, z) - .02
        ball((-.1, y, z), (.17, .12, .17), "woodM:wood", n=8)
    for p, d, t in spread(22, BODY_C, (1.92, 1.74, 1.36), 13):
        hit = S.touch(form, tuple(p + d), tuple(-d), 3)
        if hit and not (p.z > 4.6):
            n = normal(form, hit)
            with at(tuple(Vector(hit) - n * .025), tuple(math.degrees(a) for a in n.to_track_quat("Z", "Y").to_euler())):
                lathe([(.14 + .07 * t, 0), (.08, .05), (0, .065)], SHADE if t < .6 else SNOW, n=6, angle=80)
    ring = [(1.55 * sin(rad(a)), -1.48 * cos(rad(a)), 4.66 + .05 * sin(rad(a * 2))) for a in range(0, 361, 24)]
    knit(ring, .56, .2, .62, 0, lambda p: (p.x, p.y, .15))
    tail = [(.68, -1.53, 4.6), (.86, -1.86, 4.25), (.93, -1.96, 3.6), (.95, -2.04, 2.95), (.97, -2.1, 2.55)]
    knit(tail, .8, .16, .46, .1, lambda p: (.1, -1, .05))
    for i in range(7):
        x = .97 - .32 + .64 * i / 6
        stick([(x, -2.1, 2.6), (x + (x - .97) * .12, -2.12, 2.15 + .03 * (i % 2))], .058, RED, 4)


HEAD_C = (0, 0, 5.55)


def snow_head():
    form = snow_ball(HEAD_C, (1.66, 1.5, 1.13), 22, .28, 2)
    front_ = B((0, -.66, 5.4), (1.42, .92, .97))
    form = S.join(form, front_, k=.3)
    solid(form, SNOW, 950, fine=68, flat=.4)
    face = lambda x, z: front(form, x, z)
    for s in SIDES:                                                             # sly: the lids are heavy, the brows only tip a little
        y = face(s * .5, 5.78)
        with at((s * .5, y + .05, 5.78), (0, 0, s * 12)):
            ball((0, 0, 0), (.27, .16, .31), "ink:eye", n=12)
            ball((-.09, -.15, .1), (.07, .035, .07), "snow:eye", n=6)
            with at((0, 0, 0), (-26, s * -9, 0), (.31, .2, .35)):
                lathe([(1.0, .42), (1.07, .38), (1.08, .5), (.8, .78), (0, 1.02)], SHADE, n=10, angle=80)
        pts = [(s * x, face(s * x, z) - .1, z) for x, z in ((.2, 6.04), (.5, 6.16), (.86, 6.22))]
        sweep(pts, [.08, .14, .08], SNOW, 6)
        x, z = s * .9, 5.38
        y = face(x, z)
        ball((x, y + .015, z), (.22, .04, .13), "coral2:skin", (0, 0, s * 35), 9)
    for i in range(11):                                                         # a grin of coal
        u = -1 + 2 * i / 10
        x, z = .9 * u, 4.98 + .34 * u * u
        ball((x, face(x, z) - .02, z), (.1, .08, .095), COAL, (10 * u, 0, 20 * u), 6)
    y = face(0, 5.45) + .12
    with at((0, y, 5.45), (94, 0, 0)):
        lathe([(0, 0), (.25, .03), (.23, .35), (.19, .4), (.18, .42), (.12, .9), (.1, .94), (.02, 1.3), (0, 1.32)], "orange:food", n=9, angle=50)
    hat = at((-.05, .1, 6.42), (-4, -11, 0))
    with hat:                                                                   # an old bucket, upside down
        lathe([(0, 0), (.98, 0), (1.06, .03), (1.08, .11), (1.0, .17), (.94, .2), (.8, 1.14), (.74, 1.2), (.66, 1.22), (0, 1.22)], "gunmetal:metal", n=16, angle=35)
        lathe([(.945, .2), (.99, .26), (.93, .32)], "steel:metal", n=16, angle=60)
        sweep(curve([(-.94, 0, .72), (-1.22, -.1, .5), (-1.25, -.25, .16), (-.8, -.82, .12)], 3), .05, "trunk:metal", 5)
        for x in (-.9, .9):
            ball((x, 0, .72), (.09, .12, .12), "trunk:metal", n=7)
        for a, z in ((20, .85), (-35, .55), (70, .4), (150, .8), (215, .5)):
            r = .99 - .2 * z
            ball((r * sin(rad(a)), -r * cos(rad(a)), z), (.07, .07, .06), "trunk:metal", n=6)
        cap = S.join(B((0, 0, 1.2), (.66, .66, .16)), B((-.3, -.45, 1.14), (.3, .3, .16)), B((.45, .2, 1.13), (.24, .3, .14)), k=.12)
        solid_cap = [(.0, 1.19), (.55, 1.2), (.68, 1.24), (.55, 1.34), (.25, 1.39), (0, 1.4)]
        spin(solid_cap, SNOW, 14, lambda a, j, z: .07 * sin(3 * a + 1) if 0 < j < 4 else 0, angle=60, caps=False)


def snow_arm(s):
    elbow, hand = Vector((s * 2.3, -.12, 3.95)), Vector((s * 2.95, -.25, 3.38))
    stick([(s * 1.35, -.05, 4.15), (s * 1.8, -.08, 4.12), tuple(elbow), (s * 2.65, -.2, 3.7), tuple(hand)], .17, k=6)
    stick([elbow, elbow + Vector((s * .12, -.03, .55)), elbow + Vector((s * .4, -.05, .95))], .09)
    stick([elbow + Vector((s * .14, -.03, .5)), elbow + Vector((-s * .1, -.04, .85))], .055)
    stick([(s * 2.65, -.2, 3.7), (s * 3.05, -.2, 3.95), (s * 3.25, -.22, 4.3)], .075)
    with at((s * 3.1, -.3, 2.98), (0, -s * 24, 0), 1.08):
        ball((0, 0, -.12), (.52, .34, .55), "darkred:cloth", n=13)
        with at((-s * .42, -.04, .02), (0, s * 40, 0)):
            ball((0, 0, 0), (.19, .2, .34), "darkred:cloth", n=9)
        lathe([(.3, .24), (.45, .3), (.47, .48), (.34, .56)], CUFF, scale=(1, .74, 1), n=12, angle=60)
        lathe([(.34, .53), (.4, .58), (.2, .64), (0, .64)], SNOW, scale=(1, .74, 1), n=10, angle=60)
        for k in range(3):                                                      # a snowflake
            with at((s * .03, -.35, -.14), (0, 60 * k + 30, 0)):
                box((0, 0, 0), (.055, .04, .44), "snow:cloth", 0)
                for e in (-1, 1):
                    for q in (-1, 1):
                        box((q * .045, 0, e * .17), (.035, .035, .12), "snow:cloth", 0, (0, q * e * 45, 0))


# ---------------------------------------------------------------- the big capybara: this is its spot

HIDE, HIDE3, DARK, NOSE = "autumn:fur", "woodM:fur", "trunkD:skin", "woodD:skin"
CAPY = S.join(B((0, 1.35, 2.55), (2.4, 2.35, 2.0)), B((0, -.45, 2.6), (2.28, 2.0, 2.0)), B((0, -1.25, 3.1), (1.65, 1.35, 1.5)), k=.75)
EYE_C = (.86, -2.77, 4.46)


def locks(form, c, r, n, long, wide, mats, skip=None, lie=70, bend=.34, seed=1, flat=.3, steps=2):
    """Broad clumps of fur lying down, not strands."""
    rr, byc = random.Random(seed), {}
    for p, d, t in spread(n, c, (r[0] * 1.5, r[1] * 1.5, r[2] * 1.5), seed):
        way = (Vector(c) - p).normalized()
        hit = S.touch(form, tuple(p), tuple(way), 9)
        if hit and not (skip and skip(*hit)):
            byc.setdefault(mats(*hit) if callable(mats) else rr.choice(mats), []).append((tuple(p), tuple(way), rr.uniform(.82, 1.2)))
    for mat, spots in byc.items():
        coat(form, spots, long, wide, mat, lie, bend, .1, n=4, flat=flat, steps=steps)


def capy_body():
    solid(CAPY, HIDE, 700, fine=60)
    under_towel = lambda x, y, z: .35 < y < 2.0 and z > 3.9 and abs(x) < 1.5
    locks(CAPY, (0, .5, 2.55), (2.4, 3.1, 2.0), 330, 1.0, .24, lambda x, y, z: (HIDE3 if (x * 5 - y * 3 + z * 2) % 3 < .85 else HIDE), lambda x, y, z: under_towel(x, y, z) or z < .85 or y < -2.3 and z > 2.6, lie=76, bend=.3, seed=4)
    # the towel, straight from the hot spring
    fold = S.join(CAPY, B((0, 1.35, 2.55), (2.48, 2.35, 2.07)), k=.3)
    ys = [.25, .45, .57, .9, 1.25, 1.55, 1.67, 1.9]
    angs = [-64, -57, -51, -36, -20, -6, 6, 20, 36, 51, 57, 64]
    grid = []
    for i, a in enumerate(angs):
        row = []
        for j, y in enumerate(ys):
            d = Vector((sin(rad(a)), 0, cos(rad(a))))
            c = Vector((0, y, 2.5))
            hit = Vector(S.touch(fold, tuple(c + d * 4), tuple(-d), 4) or c + d * 2)
            low = -.14 * (abs(a) > 60) + .03 * sin(j * 1.7 + i)
            row.append(tuple(hit + d * .15 + Vector((0, 0, low))))
        grid.append(row)
    sheet(grid, .17, ["cream:cloth", "glazeL:cloth"], None, None, lambda i, j: 1 if j in (1, 5) or i in (1, 9) else 0, 55)
    for row in (grid[0], grid[-1]):
        sweep(row, .1, "cream:cloth", 5)


def capy_head():
    skull = S.join(B((0, -2.05, 4.0), (1.3, 1.15, 1.1)), B((0, -2.55, 3.62), (1.2, 1.0, .9)), k=.4)
    snout = S.block((0, -3.44, 3.72), (1.72, 1.55, 1.64), .66)
    form = S.join(skull, snout, k=.35)
    nose = S.join(B((0, -3.98, 4.2), (.8, .42, .33)), B((0, -4.05, 3.6), (.26, .34, .52)), k=.2)
    form = S.join(form, nose, k=.12)
    seam = R((0, -4.36, 3.12), (0, -4.42, 3.72), .03)
    lip = P([(-.62, -4.05, 3.22), (-.3, -4.28, 3.08), (0, -4.32, 3.13), (.3, -4.28, 3.08), (.62, -4.05, 3.22)], [.032] * 5, .02)
    form = S.cut(form, lip, seam, k=.025)
    pad = B((0, -4.05, 4.2), (.82, .55, .34))
    solid(form, HIDE, 1000, (pad, NOSE), fine=96)
    locks(form, (0, -2.3, 3.9), (1.3, 1.45, 1.15), 130, .55, .19, [HIDE, HIDE, HIDE3], lambda x, y, z: y < -3.35 or (abs(x) > .5 and z > 4.05 and y < -2.2) or (z > 4.9 and abs(x) < .5), seed=8)
    for s in SIDES:
        y = front(form, s * .34, 4.24) or -4.3
        ball((s * .34, y, 4.24), (.13, .08, .085), "ink:skin", (0, s * -30, 0), n=9)
        with at((s * .98, -1.75, 4.98), (8, s * 24, s * 18)):
            ball((0, 0, 0), (.34, .19, .37), "trunk:fur", n=11), ball((0, -.14, 0), (.21, .09, .25), "patch:skin", n=9)
        ball((s * EYE_C[0], EYE_C[1], EYE_C[2]), (.19, .17, .19), "ink:eye", (0, 0, s * 30), 11)
        ball((s * (EYE_C[0] + .03), EYE_C[1] - .17, EYE_C[2] - .01), (.04, .03, .04), "snow:eye", n=6)
        for k in range(3):
            whisker((s * .7, -4.02, 3.62 - k * .14), (s * (1.5 + .08 * k), -3.95, 3.72 - k * .3))
    # a mandarin, the way it is done
    y, z = -2.15, 5.0
    fruit = S.cut(B((0, y, z + .42), (.52, .52, .45)), B((0, y, z + .9), (.1, .1, .07)), k=.1)
    clay(fruit, (-.7, y - .7, z - .15), (.7, y + .7, z + 1.0), "orange:food", 220, None, (), 48)
    stick([(0, y, z + .8), (.02, y, z + 1.0), (.05, y, z + 1.1)], .05, "moss:leaf")
    sheet([[(.04 + .62 * t, y - .03 + u * .2 * sin(pi * min(1, .12 + t * .88)), z + .93 + .2 * sin(pi * t * .8) + .05 * abs(u)) for u in (1, 0, -1)] for t in (0, .25, .5, .75, 1)], .035, "leafA:leaf", None, None, None, 60)


def whisker(a, b):
    sweep(curve([a, tuple((p + q) / 2 + d for p, q, d in zip(a, b, (0, -.08, .08))), b], 2), [.018, .017, .015, .012, .006], "cream:plastic", 3)


def capy_lids():
    for s in SIDES:                                                             # half shut, as always
        with at((s * EYE_C[0], EYE_C[1], EYE_C[2]), (0, 0, s * 30)):
            with at((0, 0, 0), (-6, 0, 0), (.235, .22, .24)):
                lathe([(.97, .02), (1.06, -.02), (1.1, .08), (.9, .5), (.55, .86), (0, 1.0)], HIDE, n=10, angle=80)


def capy_tail():
    form = B((0, 3.55, 3.0), (.34, .34, .34))
    ball((0, 3.55, 3.0), (.34, .34, .34), HIDE, n=10)
    locks(form, (0, 3.55, 3.0), (.3, .3, .3), 12, .4, .14, [HIDE3, HIDE], lambda x, y, z: y < 3.45, seed=2)


def capy_paw(s, front_):
    x, y = (s * 1.36, -1.55) if front_ else (s * 1.45, 2.15)

    def build():
        shape = P([(s * 1.1, y + .15, 2.05), (x, y + .02, 1.0), (x, y - .1, .45)], [.66, .62, .56], .2)
        toes = [B((x + (t - 1) * .4, y - .66 + .08 * abs(t - 1), .26), (.23, .38, .28)) for t in range(3)]
        shape = S.join(shape, B((x, y - .2, .34), (.62, .62, .36)), S.join(*toes, k=.02), k=.09)
        shape = inter(shape, plane((0, 0, 0), (0, 0, -1)), k=.05)
        edge = plane((0, 0, .62), (0, 0, 1))
        solid(shape, HIDE, 270, (edge, DARK), fine=56)
        locks(shape, (x, y, 1.3), (.6, .6, .8), 18, .55, .2, [HIDE, HIDE3], lambda px, py, pz: pz < .75 or pz > 1.9, seed=6)
    return build


# ---------------------------------------------------------------- the tiger: wants to play, whether you do or not

ORANGE, STRIPE, CREAM, EARS, PINK = "orange:fur", "trunkD:fur", "cream:fur", "trunkD:fur", "patch:skin"


def bands(rows, keep=None):
    """Painted stripes as one form: every row is a list of points and radii, thin at the ends."""
    forms = [P([tuple(p) for p in pts], rad_, .02) for pts, rad_ in rows]

    def f(p):
        d = forms[0](p)
        for g in forms[1:]:
            d = np.minimum(d, g(p))
        return d if keep is None else np.maximum(d, -keep(p))
    return f


def onto_form(form, q, lift):
    """The point of the skin next to q, a little above it, and the way out."""
    q = Vector(q)
    for _ in range(14):
        n = normal(form, q)
        d = one(form, q)
        q -= n * max(-.25, min(.25, d * .8))
    n = normal(form, q)
    return q + n * lift, n


def stripes(form, rows, m=STRIPE, lift=.028, parts=3):
    """Painted stripes as thin ribbons on the skin, so that their edges stay clean."""
    for pts, radii in rows:
        line_ = [Vector(p) for p in curve([tuple(p) for p in pts], parts)]
        wide = np.interp(np.linspace(0, 1, len(line_)), np.linspace(0, 1, len(radii)), radii)
        bm, made, ups = bmesh.new(), [], []
        for i, p in enumerate(line_):
            p, n = onto_form(form, p, 0)
            t = (line_[min(i + 1, len(line_) - 1)] - line_[max(i - 1, 0)]).normalized()
            across = n.cross(t).normalized()
            row = []
            for u in (-1, 0, 1):
                v, k = onto_form(form, p + across * u * wide[i], lift)
                row.append(bm.verts.new(v))
            made.append(row), ups.append(n)
        for a, b in zip(made, made[1:]):
            for j in range(2):
                bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
        bm.normal_update()
        if sum(fa.normal.dot(ups[len(ups) // 2]) for fa in bm.faces) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, m, 70)


def hoop_(y, z_low, half, z_top, lean=.25, w=.25, over=False):
    """A stripe down one flank and its mirror, from the back downwards, pointed below."""
    rows = []
    for s in SIDES:
        pts = [(s * .14, y - .02, z_top), (s * half * .72, y, z_top - .2), (s * half, y + lean * .5, (z_top + z_low) / 2 + .15), (s * half * .9, y + lean, z_low)]
        rows.append((pts, [w * .45, w, w * .7, .012]))
    return rows


TIGER = S.join(B((0, 1.6, 2.75), (1.55, 1.45, 1.35)), B((0, .25, 2.55), (1.42, 1.6, 1.22)), B((0, -1.0, 2.75), (1.95, 1.5, 1.68)), B((0, -1.65, 3.6), (1.35, 1.1, 1.1)), k=.55)


def tiger_body():
    belly = S.join(B((0, -2.3, 2.75), (1.05, 1.0, 1.35)), B((0, .2, 1.05), (1.15, 2.4, .72)), k=.5)
    rows = []
    for y, zl, half, zt, lean, w in ((-.75, 2.2, 1.85, 4.55, .35, .26), (.1, 1.85, 1.6, 4.05, .42, .29), (.95, 2.0, 1.6, 4.05, .42, .29), (1.8, 2.1, 1.66, 4.2, .4, .3), (2.55, 2.5, 1.2, 4.0, .3, .22)):
        rows += hoop_(y, zl, half, zt, lean, w * 1.3)
    paint = bands(rows)
    solid(TIGER, ORANGE, 1200, (belly, CREAM), fine=100)
    stripes(TIGER, rows)
    locks(TIGER, (0, -1.3, 2.9), (1.6, 1.3, 1.5), 90, .62, .2, [CREAM], lambda x, y, z: y > -1.75 or z > 3.7 or z < 1.7 or abs(x) > 1.0, lie=62, seed=3)
    locks(TIGER, (0, .4, 2.7), (1.6, 2.4, 1.45), 80, .42, .15, lambda x, y, z: STRIPE if one(paint, (x, y, z)) < .02 else CREAM if one(belly, (x, y, z)) < .05 else ORANGE,
          lambda x, y, z: z > 2.3 and y < 2.2, lie=72, seed=5)


SKULL = S.join(B((0, -2.75, 4.78), (1.42, 1.18, 1.3)), *[B((s * .75, -3.05, 4.4), (.82, .8, .75)) for s in SIDES], k=.35)
EYE_T = (.57, -3.72, 4.98)


HEAD_GROW = 1.14


def grown_head():
    """The head is bigger than the cat's, around the joint of the neck."""
    return at((0, -1.84 * (1 - HEAD_GROW), 4.16 * (1 - HEAD_GROW)), (0, 0, 0), HEAD_GROW)


def tiger_head():
    with grown_head():
        tiger_face()


def tiger_face():
    muzzle = S.join(*[B((s * .36, -4.12, 4.28), (.56, .46, .46)) for s in SIDES], B((0, -3.85, 3.86), (.5, .42, .32)), k=.1)
    form = S.join(SKULL, muzzle, k=.12)
    lip = P([(-.55, -4.34, 4.2), (-.28, -4.5, 3.98), (0, -4.46, 4.14), (.28, -4.5, 3.98), (.55, -4.34, 4.2)], [.045] * 5, .02)
    form = S.cut(form, lip, R((0, -4.5, 4.14), (0, -4.5, 4.4), .035), k=.02)
    cheeks = S.join(*[B((s * .95, -3.45, 4.0), (.85, .8, .62)) for s in SIDES], muzzle, k=.25)
    brows = S.join(*[B((s * .62, -3.85, 5.46), (.34, .4, .2), (0, s * -12, 0)) for s in SIDES], k=.05)
    light = S.join(cheeks, brows, k=.02)
    rows = []
    for x, a, b, w in ((0, 6.0, 5.42, .14), (-.42, 6.02, 5.6, .11), (.42, 6.02, 5.6, .11)):
        rows.append(([(x * 1.2, -2.7, a + .12), (x, -3.6, 5.85), (x * .7, -3.95, b)], [w * .7, w, .02]))
    for s in SIDES:
        for z, x1, w in ((5.2, .95, .16), (4.66, .9, .17), (4.2, 1.05, .14)):
            rows.append(([(s * 1.55, -2.55, z + .1), (s * 1.38, -3.2, z), (s * x1, -3.85, z - .12)], [w * .7, w, .02]))
        rows.append(([(s * 1.2, -2.3, 5.5), (s * .7, -1.7, 5.4), (s * .2, -1.6, 5.55)], [.04, .17, .04]))
        rows.append(([(s * 1.35, -2.1, 4.7), (s * .8, -1.55, 4.55), (s * .2, -1.45, 4.7)], [.04, .17, .04]))
    paint = bands(rows)
    solid(form, ORANGE, 1220, (light, CREAM), fine=110)
    stripes(form, rows, parts=3)
    y = front(form, 0, 4.5) - .03
    with at((0, y, 4.47), (-12, 0, 0)):
        nose = [(-.27, .12), (-.2, .19), (0, .16), (.2, .19), (.27, .12), (.1, -.1), (0, -.15), (-.1, -.1)]
        plate(nose, .2, "coral2:skin" if False else PINK, (0, .02, 0), (90, 0, 0), .06, 2)
    for s in SIDES:                                                             # the ruff around the cheeks: broad soft locks
        for k, (dx, dz, l) in enumerate(((1.0, .15, .55), (1.0, -.22, .62), (.8, -.58, .55), (.5, -.85, .45))):
            root = Vector((s * (1.0 + .45 * dx), -3.05, 4.4 + .55 * dz))
            d = Vector((s * dx, .2, dz - .45)).normalized()
            with at(tuple(root - d * .3), tuple(math.degrees(a) for a in d.to_track_quat("Z", "Y").to_euler())):
                tuft((0, 0, 0), (0, 0, 0), l + .45, .52, CREAM, .1, 6, .42, 3)
        for k in range(3):
            ball((s * (.22 + .15 * (k % 2)), front(form, s * (.22 + .15 * (k % 2)), 4.33 - .09 * k) - .0, 4.33 - .09 * k), (.028, .025, .028), "trunk:skin", n=5)
            a = (s * .55, -4.3, 4.34 - .08 * k)
            whisker(a, (s * (1.45 + .05 * k), -4.15, 4.45 - .2 * k))
        with at((s * 1.06, -2.55, 5.86), (-4, s * 30, s * 8)):
            ball((0, 0, 0), (.56, .24, .56), EARS, n=13)
            ball((0, -.18, -.02), (.37, .11, .39), CREAM, n=11)
        # the eye: white, a green iris, a big pupil and a glint
        with at((s * EYE_T[0], EYE_T[1], EYE_T[2]), (0, 0, s * 12)):
            ball((0, 0, 0), (.38, .21, .43), "snow:eye", n=14)
            ball((-s * .045, -.165, -.02), (.235, .07, .27), "leafB:eye", n=12)
            ball((-s * .05, -.225, -.02), (.135, .035, .165), "ink:eye", n=10)
            ball((-s * .05 - .08, -.26, .09), (.06, .02, .06), "snow:eye", n=6)
            sweep([(q * .4, -.2 + .08 * q * q, .38 - .16 * q * q) for q in (-1, -.5, 0, .5, 1)], [.02, .035, .045, .035, .02], "trunkD:skin", 4)
        pts = [(s * x, (front(form, s * x, z) or -3.8) - .02, z) for x, z in ((.3, 5.6), (.55, 5.72), (.85, 5.6))]
        sweep(pts, [.03, .05, .03], "trunkD:fur", 5)


def tiger_lids():
    with grown_head():
        for s in SIDES:                                                         # wide open, they close when it dozes
            with at((s * EYE_T[0], EYE_T[1], EYE_T[2]), (0, 0, s * 12)):
                with at((0, 0, 0), (-54, 0, 0), (.4, .235, .45)):
                    lathe([(.95, .02), (1.04, -.01), (1.07, .08), (.88, .52), (.54, .86), (0, 1.0)], ORANGE, n=10, angle=80)


def ringed(pts, radii, m, at_, wide, tris, tip=None):
    """A tail: a soft form with rings painted around it. at_: how far along each ring sits, 0 to 1."""
    form = P([tuple(p) for p in pts], radii, .1)
    line_ = [Vector(q) for q in curve(pts, 8)]
    rows = []
    for a in at_:
        i = min(len(line_) - 2, int(a * (len(line_) - 1)))
        c, d = line_[i], (line_[i + 1] - line_[i]).normalized()
        u = d.orthogonal().normalized()
        v = d.cross(u)
        rows.append(([c + (u * cos(rad(q)) + v * sin(rad(q))) * .46 for q in range(0, 361, 45)], [wide] * 9))
    solid(form, m, tris, *([(tip, CREAM)] if tip is not None else []), fine=80)
    stripes(form, rows, STRIPE, .035, 2)
    return form


def tiger_tail():
    pts = [(0, 2.55, 3.35), (0, 3.6, 3.45), (0, 4.45, 4.05), (0, 4.82, 5.0), (0, 4.8, 5.95)]
    ringed(pts, [.58, .47, .44, .43, .43], ORANGE, (.3, .53, .74, .93), .14, 260)


def tiger_tip():
    pts = [(0, 4.8, 5.7), (0, 4.68, 6.45), (0, 4.3, 6.95), (0, 3.8, 7.05)]
    end = plane((0, 4.5, 6.55), (0, .55, -.8))
    ringed(pts, [.45, .47, .47, .4], ORANGE, (.17,), .14, 280, end)
    for k in range(5):
        a = rad(72 * k)
        with at((.17 * cos(a), 3.85 + .06 * sin(a), 7.02 + .17 * sin(a)), (95 + 18 * sin(a), 0, 22 * cos(a))):
            tuft((0, 0, 0), (0, 0, 0), .48, .2, CREAM, .1, 4, .45, 2)


def tiger_paw(s, front_):
    def build():
        if front_:
            x, y = s * 1.5, -1.75
            shape = P([(s * 1.25, -1.35, 3.0), (x, -1.55, 1.9), (x, -1.75, .7)], [.9, .8, .68], .25)
            rows = [([(x - s * .65, -1.2, z), (x + s * .62, -1.45, z - .05), (x + s * .55, -2.3, z - .2)], [.03, .17, .012]) for z in (1.35, 2.05)]
            rows.append(([(x + s * .8, -.7, 2.75), (x + s * .8, -1.6, 2.6), (x + s * .5, -2.25, 2.45)], [.1, .18, .02]))
        else:
            x, y = s * 1.55, 1.95
            thigh_ = B((s * 1.25, 1.8, 2.35), (.75, 1.1, 1.05), (-18, 0, 0))
            shape = S.join(thigh_, P([(s * 1.45, 2.0, 1.9), (x, 2.55, 1.15), (x, 2.05, .5)], [.74, .62, .58], .2), k=.35)
            rows = [([(x - s * .2, 3.1, z + .2), (x + s * .75, 2.2, z), (x + s * .4, 1.1, z - .25)], [.03, .2, .012]) for z in (1.6, 2.35, 2.95)]
        toes = [B((x + (t - 1.5) * .4, y - .76 + .07 * abs(t - 1.5), .34), (.23, .4, .34)) for t in range(4)]
        foot = S.join(B((x, y - .25, .44), (.84, .78, .46)), S.join(*toes, k=.01), k=.1)
        shape = inter(S.join(shape, foot, k=.2), plane((0, 0, 0), (0, 0, -1)), k=.05)
        white = plane((0, 0, .72), (0, -.12, 1))
        solid(shape, ORANGE, 420, (white, CREAM), fine=88)
        stripes(shape, rows)
    return build


def four(name, make):
    return {f"{name}Paw{a}{b}": make(s, a == "F") for a in "FB" for b, s in (("L", 1), ("R", -1))}


MODELS = {
    "SnowmanBall": snow_base, "SnowmanBody": snow_body, "SnowmanHead": snow_head, "SnowmanArmL": partial(snow_arm, 1), "SnowmanArmR": partial(snow_arm, -1),
    "LoaferBody": capy_body, "LoaferHead": capy_head, "LoaferLids": capy_lids, "LoaferTail": capy_tail, **four("Loafer", capy_paw),
    "TigerBody": tiger_body, "TigerHead": tiger_head, "TigerLids": tiger_lids, "TigerTail": tiger_tail, "TigerTailTip": tiger_tip, **four("Tiger", tiger_paw),
}

if __name__ == "__main__":
    run({name: piece(build) for name, build in MODELS.items()})
