"""The hunters after the sheets E, F and G of the concept art: bees, shark, slime, snake, ghost and alien, then everybody else on two legs.

Pieces, joints and sizes are the ones in src/run/shared/CreatureArt.luau and CrowdArt.luau. Feet on z 0, front towards -Y.
Usage: ../boss_desk/make.sh build ../creatures/crowd.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403

SIDES = (-1, 1)
B, P, R = S.ball, S.path, S.rod


def oval(x, z, w, h, n=14, tilt=0):
    c, q = cos(rad(tilt)), sin(rad(tilt))
    return [(x + w * cos(t) * c - h * sin(t) * q, z + w * cos(t) * q + h * sin(t) * c) for t in (2 * pi * i / n for i in range(n))]


def shape(form, m, tris, *zones, pad=.25, fine=88, lo=None, hi=None):
    """clay() that finds its own room. zones are (form, material), the first one counts."""
    if lo is None:
        g = np.stack(np.meshgrid(*[np.arange(-7, 8, .18, dtype=np.float32)] * 3, indexing="ij"), -1).reshape(-1, 3)
        q = g[form(g) < .1]
        lo, hi = q.min(0) - pad, q.max(0) + pad
    clay(form, tuple(map(float, lo)), tuple(map(float, hi)), m, tris, tones(*zones) if zones else None, [f for f, _ in zones], fine)


def blade(root, tip, m, thick=.3, back=.3, n=6, under=None):
    """A fin. root is (front end, back end), tip (front end, back end). back bends the leading edge."""
    a, b, c, d = (Vector(v) for v in (*root, *tip))
    grid, t = [], []
    for i in range(n + 1):
        u = i / n
        f = a.lerp(c, u) + (a - b) * back * sin(pi * u) * .5
        e = b.lerp(d, u) + (a - b) * back * sin(pi * u) * .55
        grid.append([tuple(f.lerp(e, v)) for v in (0, .18, .5, .82, 1)])
        k = thick * (1 - .72 * u)
        t.append([k * .25, k * .8, k, k * .6, k * .12])
    sheet(grid, np.array(t), m, under, m, None, 70)


def tieup(c, long, wide, m="red:cloth", tilt=0, lean=-4):
    """Knot and tie, c is the middle of the knot."""
    with at(c, (lean, tilt, 0)):
        k = wide
        rbox((0, 0, 0), (k * 1.25, k * .8, k * 1.05), m, k * .25, k * .2, seg=2)
        sheet([[(u * w, .02 - k * .22 * (1 - abs(u)), z) for u in (-1, 0, 1)] for z, w in ((-k * .4, k * .42), (-long * .4, k * .75), (-long * .78, k * 1.08), (-long, .02))], k * .28, m, None, None, None, 50)


def badge(c, w, frame, rot=(0, 0, 0)):
    """A company pass with a face on it."""
    with at(c, rot):
        rbox((0, 0, 0), (w, w * .14, w * 1.18), frame, w * .12, w * .04, seg=2), box((0, -w * .075, -w * .04), (w * .74, w * .03, w * .84), "snow:paper", 0)
        ball((0, -w * .1, w * .1), (w * .14, w * .03, w * .16), "stone:plastic", n=8), ball((0, -w * .1, -w * .2), (w * .25, w * .03, w * .16), "stone:plastic", n=8)
        box((0, 0, w * .68), (w * .24, w * .1, w * .26), "steel:alloy", w * .03, seg=1)


# ---------------------------------------------------------------- the bees: busy

SUN, SOOT = "yellow:hay", "ink:fur"


def bee(queen):
    def build():
        rows = [(.5, -.2), (.58, .02), (.61, .14), (.62, .36), (.6, .48), (.52, .7), (.46, .8), (.3, 1.0), (.2, 1.06), (.09, 1.12), (.0, 1.24)]
        with at((0, 0, 0), (-93, 0, 0)):
            lathe(rows, ["yellow:velvet", "yellow:velvet", "ink:velvet", "yellow:velvet", "yellow:velvet", "ink:velvet", "yellow:velvet", "yellow:velvet", "ink:velvet", "ink:plastic"], n=20 if queen else 14, angle=70, scale=(1, .95, 1))
        chest = B((0, -.34, .06), (.52, .36, .5))
        shape(chest, SUN, 200 if queen else 120, fine=50)
        pelt(chest, (0, -.34, .06), (.55, .45, .55), 100 if queen else 34, .2, .085, SUN, lambda x, y, z: y < -.62, lie=36, k=4 if queen else 3)
        head = S.join(B((0, -.68, .08), (.4, .32, .37)), k=.1)
        shape(head, "ink:velvet", 200 if queen else 110, fine=46)
        for s in SIDES:
            with at((s * .165, -.9, .14), (0, 0, s * 14)):
                ball((0, 0, 0), (.15, .1, .15), "snow:eye", n=11 if queen else 8), ball((s * -.03, -.08, -.02), (.065, .035, .075), "ink:eye", n=8 if queen else 6), ball((s * -.03 - .025, -.112, .02), (.018, .01, .018), "snow", n=4)
                sweep([(s * .17, -.06, .24), (0, -.13, .13), (s * -.13, -.13, .03)], [.03, .055, .04], "yellow:velvet", 5)
            sweep(curve([(s * .14, -.72, .4), (s * .2, -.86, .68), (s * .4, -1.0, .72), (s * .46, -1.02, .62)], 2 if queen else 1), [.035] * (4 if queen else 2) + [.045] * (3 if queen else 2), "ink:velvet", 5)
            for (dx, dz, l, w, t) in ((.34, .5, .98, .27, -40), (.42, .3, .74, .2, -4)):                          # the wings
                with at((s * .22, .05 + .22 * (t > -20), .36), (18, 0, s * 22)):
                    out = Vector((s * cos(rad(t)), 0, -sin(rad(t))))
                    side = Vector((0, 1, 0)).cross(out).normalized() * s
                    prof = ((0, .15), (.25, .7), (.6, 1), (.88, .75), (1, .2))
                    grid = [[tuple(out * l * u + side * w * h * v) for v in (-1, 0, 1)] for u, h in prof]
                    sheet(grid, .018, "snow:plastic", None, "steel:plastic")
                    if queen:
                        for v in (-.55, 0, .55):
                            sweep([tuple(out * l * u + side * w * h * v * (u > 0) + Vector((0, -.014, 0))) for u, h in prof[:4]], .01, "steel:plastic", 3)
            for y, r in ((-.36, 14), (-.1, 0), (.16, -16)) if queen else ((-.3, 10), (.1, -10)):                                  # legs
                a = Vector((s * .34, y, -.34))
                sweep([tuple(a), tuple(a + Vector((s * .26, -.1, -.08))), tuple(a + Vector((s * .3, -.14, -.3))), tuple(a + Vector((s * .24, -.2, -.43)))], [.07, .075, .05, .02], "ink:plastic", 5)
        line([(-.11, -.08), (0, -.03), (.11, -.08)], .022, "greyrockD:skin", lambda x, z: front(head, x, z), 4, 2)
        if queen:
            with at((0, -.62, .4), (8, 0, 0)):
                lathe([(.17, 0), (.2, .02), (.2, .09), (.165, .1)], "gold", n=14)
                for a in range(0, 360, 60):
                    with at((.18 * sin(rad(a)), -.18 * cos(rad(a)), .08), (0, 0, a)):
                        lathe([(.07, 0), (.05, .09), (0, .2)], "gold", (0, 0, 0), n=4, scale=(1, .4, 1)), ball((0, 0, .21), (.03, .03, .03), "gold", n=5)
                ball((0, -.2, .055), (.04, .02, .035), "red:ceramic", n=6)
            tieup((0, -.84, -.27), .5, .13, lean=-14)
    return build


# ---------------------------------------------------------------- the shark: a loan shark, to be exact

SLATE, CREAM = "glaze:skin", "cream:skin"
lip = lambda p, z: p[:, 2] - z - .2 * np.minimum(p[:, 0] ** 2, 2.2)
HULL = S.join(B((0, -1.5, 2.42), (1.74, 2.0, 1.62)), B((0, -3.3, 2.72), (1.24, 1.32, .84)), B((0, .7, 2.46), (1.22, 1.5, 1.22)), k=.6)
GULP = lambda p: np.maximum(np.maximum(lip(p, 2.16), p[:, 1] + 1.95), -(p[:, 2] + 1))


def lip_at(form, a, z):
    """A place on the lip: a is the angle, z the height in the middle."""
    d = Vector((sin(rad(a)), -cos(rad(a)), 0))
    q = Vector((0, -2.5, z))
    for _ in range(3):
        hit = S.touch(form, tuple(q + d * 3), tuple(-d), 3)
        if not hit:
            return None
        q.z = z + .2 * min(hit[0] ** 2, 2.2)
    return Vector(hit), d


def shark_body():
    belly = S.rough(S.join(lambda p: p[:, 2] - 1.95, lambda p: np.maximum(lip(p, 2.5), p[:, 1] + 1.6), k=.3), .12, .8, 2)
    inside = lambda p: GULP(p) - .04
    clay(S.cut(HULL, GULP, k=.05), (-2, -4.9, .5), (2, 2.4, 4.4), SLATE, 1900, tones((inside, "darkred:skin"), (belly, CREAM)), [inside, belly], 116)
    for i in range(13):                                                                          # a grin on credit
        q = lip_at(HULL, -84 + i * 14, 2.2)
        if q:
            with at(tuple(q[0] - q[1] * .1 + Vector((0, 0, .08))), (180, 0, 0)):
                with at((0, 0, 0), (0, 0, 84 - i * 14)):
                    lathe([(.17, 0), (.12, .2), (0, .44)], "gold" if i == 8 else "snow:ceramic", n=5, scale=(1, .55, 1))
    for s in SIDES:
        c = Vector(S.touch(HULL, (s * 3, -4.0, 3.42), (-s * .62, .3, -.22), 5))
        with at(tuple(c), (0, 0, s * 38)):
            ball((0, .04, -.02), (.4, .27, .38), "snow:eye", n=14), ball((s * -.08, -.17, -.07), (.17, .08, .19), "ink:eye", n=11), ball((s * -.08 - .06, -.245, .02), (.045, .025, .045), "snow", n=5)
            sweep([(s * .5, .0, .42), (0, -.16, .3), (s * -.48, -.2, .02)], [.08, .15, .1], SLATE, 6)
        for k in range(3):                                                                           # gills
            pts = []
            for z in (3.15, 2.85, 2.5, 2.2):
                h = S.touch(HULL, (s * 3, -1.75 + k * .34 + .3 * (z - 2.7) ** 2, z), (-s, 0, 0), 3)
                pts.append((h[0] - s * .01, h[1], h[2]))
            sweep(pts, [.02, .05, .05, .02], "ink:skin", 5)
        h = S.touch(HULL, (s * .34, -6, 3.0), (0, 1, 0), 5)
        ball(tuple(h), (.08, .06, .05), "ink:skin", n=7)
    for a, b in (((-1.3, -.6, 3.4), (-1.05, .1, 3.75)), ((-1.2, -.2, 3.3), (-1.3, -.05, 3.75)), ((.9, -.5, 3.8), (1.25, .3, 3.3))):          # it has been in meetings
        pts = [S.touch(HULL, tuple(Vector(a).lerp(Vector(b), t) * 1 + Vector((np.sign(a[0]) * 1.2, 0, 1.2))), (-np.sign(a[0]), 0, -1), 4) for t in (0, .5, 1)]
        if None not in pts:
            sweep(pts, [.008, .02, .008], "steel:skin", 4)
    blade(((0, -.75, 3.72), (0, 1.35, 3.42)), ((0, 1.35, 6.15), (0, 1.72, 6.1)), SLATE, .42, .28, 7)
    c, up = (0, -1.25, 2.1), (0, -1, .5)                                                             # collar and tie, for the paperwork
    belt(HULL, c, up, .34, "snow:cloth", .05, .07, 26, -105, 105)
    y = front(HULL, 0, 1.0) or -1.8
    for s in SIDES:
        with at((0, y - .1, 1.12), (30, 0, 0)):
            plate([(s * .06, .12), (s * .85, .34), (s * .78, -.22), (s * .4, -.34)][::s], .07, "snow:cloth", (0, 0, 0), UPRIGHT, .02, 1)
    tieup((0, y - .2, 1.02), .85, .24, lean=-8)


def shark_jaw():
    bowl = S.join(B((0, -2.35, 1.95), (1.42, 1.62, 1.0)), k=.1)
    top = lambda p: lip(p, 1.72)
    hollow = B((0, -2.35, 2.1), (1.14, 1.34, .62))
    inside = lambda p: hollow(p) - .03
    clay(S.cut(inter(bowl, top, lambda p: p[:, 1] + 1.6, k=.08), hollow, k=.04), (-1.7, -4.2, .7), (1.7, -1.4, 2.5), CREAM, 620, tones((inside, "darkred:skin")), [inside], 88)
    ball((0, -2.6, 1.62), (.55, .9, .16), "pink:skin", (-6, 0, 0), n=12)
    for i in range(11):
        q = lip_at(bowl, -80 + i * 16, 1.66)
        if q:
            with at(tuple(q[0] - q[1] * .13 + Vector((0, 0, -.06))), (0, 0, -80 + i * 16)):
                lathe([(.15, 0), (.11, .18), (0, .38)], "snow:ceramic", n=5, scale=(1, .55, 1))


def shark_tail():
    form = P([(0, 1.2, 2.46), (0, 2.4, 2.6), (0, 3.9, 2.82)], [1.18, .8, .34], .3)
    belly = lambda p: p[:, 2] - 1.98 - .1 * np.sin(p[:, 1] * 4)
    clay(inter(form, plane((0, 1.25, 0), (0, -1, 0)), k=.02), (-1.5, 1.0, 1), (1.5, 4.5, 4), SLATE, 380, tones((belly, CREAM)), [belly], 70)
    blade(((0, 2.3, 3.25), (0, 3.1, 3.12)), ((0, 3.1, 3.92), (0, 3.28, 3.88)), SLATE, .18, .2, 4)


def shark_tip():
    blade(((0, 3.6, 2.95), (0, 4.6, 2.86)), ((0, 5.15, 5.3), (0, 5.55, 5.25)), SLATE, .36, .3, 6)
    blade(((0, 3.6, 2.75), (0, 4.6, 2.84)), ((0, 4.75, 1.1), (0, 5.05, 1.15)), SLATE, .34, .25, 5)


def shark_fin(s):
    return lambda: blade(((s * 1.2, -.95, 1.66), (s * 1.2, .55, 1.6)), ((s * 3.12, .82, .72), (s * 3.28, 1.26, .72)), SLATE, .34, .34, 6, CREAM)


def shark_hat():
    with at((0, -2.75, 3.62), (-7, 0, 0), (1, 1.14, 1)):                                            # a fedora. It never comes off.
        n = 26
        grid = [[((r + .0) * sin(2 * pi * i / n), -r * cos(2 * pi * i / n), z + lift * abs(sin(2 * pi * i / n)) ** 3 - lift * .5 * max(0, cos(2 * pi * i / n)) ** 4) for i in range(n + 1)] for r, z, lift in ((.7, .1, 0), (1.05, .06, .08), (1.34, .08, .22))]
        sheet(grid, .09, "ink:velvet", None, "charcoal:velvet")
        crown = S.cut(S.join(P([(0, 0, .1), (0, 0, .62)], [.76, .62], .1), B((0, 0, .8), (.62, .66, .3)), k=.2), B((0, .05, 1.28), (.16, .62, .3)), *[B((s * .62, -.62, .95), (.26, .3, .26)) for s in SIDES], k=.18)
        clay(inter(crown, plane((0, 0, .02), (0, 0, -1)), k=.02), (-1, -1, -.1), (1, 1, 1.4), "ink:velvet", 420, None, (), 70)
        lathe([(.79, .1), (.81, .13), (.79, .38), (.76, .4)], "red:cloth", n=24), rbox((.8, -.1, .26), (.1, .24, .32), "darkred:cloth", .05, .03, seg=1)


# ---------------------------------------------------------------- the slime: ate the stationery cupboard

GOO = S.join(B((0, .08, 2.0), (2.05, 1.84, 2.0)), B((0, 0, .5), (2.45, 2.3, .62)), *[B((r * sin(a), -r * .95 * cos(a), .26), (q, q * .95, .34)) for a, r, q in ((.35, 2.0, .72), (-.5, 2.1, .66), (1.4, 2.2, .72), (2.5, 2.1, .7), (3.6, 2.2, .66), (4.6, 2.25, .7), (5.2, 2.0, .6))],
             P([(-.1, .1, 3.5), (0, .1, 4.1), (.28, .05, 4.42), (.66, .0, 4.34), (.78, 0, 4.0)], [.85, .56, .36, .25, .2], .2),
             P([(1.6, -.3, 2.6), (2.05, -.35, 2.1), (2.3, -.35, 1.25)], [.5, .34, .24], .2), P([(-1.5, -.4, 2.7), (-2.1, -.45, 2.2), (-2.35, -.45, 1.35)], [.5, .33, .24], .2), k=.5)


def slime_body():
    clay(GOO, (-3.2, -3.0, -.15), (3.2, 3.0, 4.8), "glass", 2200, None, (), 110)


def slime_face():
    sk = lambda x, z: (front(GOO, x, z) or -1.9) - .03
    for x, z, r in ((-.5, 3.0, .56), (.56, 2.92, .36)):
        with at((x, sk(x, z) + r * .28, z), (-12, 0, x * 14)):
            gaze((0, 0, 0), r, (.12, .06), 0, .62, .42, n=14)
    yell((.06, 2.06), .74, .66, sk)
    for x, h in ((-.2, .26), (.12, .3)):
        rbox((x, sk(x, 2.2) - .06, 2.3 - h / 2), (.28, .12, h), "snow:ceramic", .06, .03, seg=2)
    with at((.3, sk(.3, 1.6) - .1, 1.62), (68, 0, 10)):
        ball((0, 0, 0), (.27, .4, .1), "pink:skin", n=12), sweep([(0, .25, .09), (0, -.25, .09)], .015, "berry:skin", 4)


def slime_bits():
    with at((-1.2, -.95, 1.95), (12, 14, 20)):                                                        # a mug
        lathe([(0, -.34), (.3, -.34), (.33, -.3), (.33, .36), (.28, .36), (.27, -.2), (0, -.2)], "red:ceramic", n=16), torus((-.38, 0, 0), .19, .055, "red:ceramic", UPRIGHT, 12, 6)
    with at((1.12, -.72, 2.42), (-8, -14, -12)):                                                         # a stapler
        rbox((0, 0, -.16), (1.2, .3, .1), "steel:alloy", .05, .03, seg=1), rbox((-.02, 0, .12), (1.24, .32, .24), "blue:plastic", .1, .06, (0, 7, 0), 2), rbox((.0, 0, -.02), (1.1, .22, .12), "ink:plastic", .04, .02, (0, 5, 0), 1)
    with at((1.1, -1.15, 1.2), (12, 8, -16)):                                                              # a phone, still ringing
        loft([[(-.52, -.36, -.26), (.52, -.36, -.26), (.52, .36, -.26), (-.52, .36, -.26)][::-1], [(-.5, -.32, -.1), (.5, -.32, -.1), (.5, .34, -.1), (-.5, .34, -.1)][::-1], [(-.34, .02, .24), (.34, .02, .24), (.34, .3, .24), (-.34, .3, .24)][::-1]], "yellow:plastic", 40)
        for i in range(9):
            box(((i % 3 - 1) * .17, -.24 + (i // 3) * .1, -.02 + (i // 3) * .1), (.11, .07, .06), "cream:plastic", 0, (45, 0, 0))
        sweep(curve([(-.5, .14, .3), (-.3, .14, .42), (.3, .14, .42), (.5, .14, .3)], 2), [.12, .09, .07, .07, .07, .09, .12], "yellow:plastic", 7)
        sweep([(-.52 - .1 * sin(i * 1.6), .14 + .07 * cos(i * 1.6), .2 - i * .05) for i in range(12)], .025, "yellow:plastic", 3)
    for x, y, z, a in ((-1.05, -1.0, 2.95, 40), (1.7, -.9, .85, 28)):                                      # pencils
        with at((x, y, z), (0, a, 0)):
            cyl((0, 0, 0), .07, .74, "yellow:paint", n=6, b=0), lathe([(.07, 0), (.02, .16)], "shell:wood", (0, 0, .37), n=6), lathe([(.02, .16), (0, .22)], "ink", (0, 0, .37), n=5), cyl((0, 0, -.42), .072, .1, "pink:rubber", n=6, b=0)
    badge((-.95, -1.3, 1.15), .62, "ceramic:plastic", (10, 8, -14))
    rr = random.Random(4)
    for i in range(16):                                                                                         # and air
        a, z = rr.uniform(-1.3, 1.3), rr.uniform(.7, 3.6)
        r = rr.uniform(.05, .13)
        x = 1.75 * sin(a) * (1 - max(0, z - 2) * .3)
        ball((x, -1.55 * cos(a) * (1 - max(0, z - 2) * .3) + .1, z), (r, r, r), "leafB:ceramic" if i % 2 else "lettuce:ceramic", n=6)


# ---------------------------------------------------------------- the ghost: signed in years ago, never signed out

LINEN = "ceramic:cloth"


def drape(rows, m, n=30, folds=(5, 8), rag=0, seed=1, lining="tan:cloth", angle=60, close=True):
    """Hanging cloth: level rings from the hem up, (x, y, z, half width, half depth, depth of the folds). rag tears the hem."""
    rr = random.Random(seed)
    tear = [rag * (rr.uniform(-1, 1) - .5 * (i % 3 == 0)) for i in range(n)]
    bm, rings = bmesh.new(), []
    x, y, z, w, d, fold = rows[0]
    if close:                                                    # the lining goes up inside
        up = min(z + .4, rows[-2][2])
        x, y, w, d = (float(np.interp(up, [q[2] for q in rows], [q[k] for q in rows])) for k in (0, 1, 3, 4))
        rows = [(x, y, up, w * .72, d * .72, 0)] + list(rows)
    for j, (x, y, z, w, d, fold) in enumerate(rows):
        ring = []
        for i in range(n):
            a = 2 * pi * i / n
            k = 1 + fold * (.6 * cos(a * folds[0] + seed) + .4 * cos(a * folds[1] + 2 + z * .5))
            hang = tear[i] * (1 if j == int(close) else .35 if j == int(close) + 1 else 0)
            ring.append(bm.verts.new((x + w * k * sin(a), y - d * k * cos(a), z + hang)))
        rings.append(ring)
    for j, (a, b) in enumerate(zip(rings, rings[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = 1 if close and j == 0 else 0
    bm.faces.new(rings[0][::-1]).material_index = 1 if close else 0
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [m, lining], angle)


VEIL = [(0, .1, 2.7, 1.5, 1.32, .15), (0, .08, 3.1, 1.44, 1.26, .13), (0, .04, 3.6, 1.36, 1.18, .12), (0, 0, 4.15, 1.28, 1.1, .09), (0, -.02, 4.7, 1.24, 1.08, .05), (0, -.04, 5.2, 1.22, 1.1, .008), (0, -.05, 5.7, 1.18, 1.08, 0),
        (0, -.05, 6.15, 1.06, .98, 0), (0, -.03, 6.5, .86, .8, 0), (0, 0, 6.78, .56, .52, 0), (0, 0, 6.95, .24, .22, 0), (0, 0, 7.0, .08, .08, 0)]


def ghost_body():
    drape(VEIL, LINEN, 40, close=False)
    zs, fronts, wide = [r[2] for r in VEIL], [(r[1], r[4]) for r in VEIL], [r[3] for r in VEIL]

    def sk(x, z):
        y, d, w = np.interp(z, zs, [a for a, _ in fronts]), np.interp(z, zs, [b for _, b in fronts]), np.interp(z, zs, wide)
        return float(y - d * (1 + np.interp(z, zs, [q[5] for q in VEIL]) * .75) * max(0, 1 - (x / w) ** 2) ** .5 - .02)
    for s in SIDES:                                                                                       # holes cut with blunt scissors
        onto(drawing(oval(s * .42, 5.75, .25, .4, 16, s * -10)), sk, "tan:cloth", .02), onto(drawing(oval(s * .42, 5.75, .21, .36, 16, s * -10)), sk, "ink:cloth", .035)
        ball((s * .41, sk(.41, 5.7) - .05, 5.7), (.1, .04, .11), "g_cyan", n=9)
    onto(drawing(oval(0, 4.95, .24, .36, 16)), sk, "tan:cloth", .02), onto(drawing(oval(0, 4.95, .2, .32, 16)), sk, "ink:cloth", .035)
    for s in SIDES:                                                                                         # a lanyard
        rows = [(s * x, sk(s * x, z) - .05, z) for x, z in ((.98, 4.75), (.72, 4.35), (.42, 3.95), (.08, 3.56))]
        sweep(rows, .055, "red:cloth", 5)
    badge((0, sk(0, 3.1) - .14, 3.05), .56, "red:plastic", (-8, 0, 3))
    patch((.72, 3.25), .5, .5, "mustard:cloth", sk, "woodD:cloth", 8, .04)
    for x, z in ((-.7, 3.2), (-.86, 3.0)):
        onto(drawing(oval(x, z, .06, .09, 8)), sk, "ink:cloth", .05)


def ghost_hem():
    drape([(.12, .36, .62, 1.44, 1.26, .24), (.1, .3, 1.0, 1.44, 1.26, .23), (.05, .24, 1.5, 1.44, 1.27, .21), (0, .16, 2.1, 1.46, 1.29, .18), (0, .1, 2.7, 1.5, 1.32, .15), (0, .1, 2.86, 1.2, 1.0, 0)], LINEN, 40, rag=.3, seed=1)


def ghost_arm(s):
    def build():
        rows = [(s * 1.88, -.62, 3.3, .5, .54, .2), (s * 1.86, -.58, 3.6, .48, .5, .16), (s * 1.8, -.48, 4.0, .44, .46, .1), (s * 1.68, -.34, 4.4, .42, .42, .05), (s * 1.48, -.18, 4.78, .4, .4, .02), (s * 1.22, -.05, 4.96, .32, .34, 0), (s * 1.05, 0, 5.0, .12, .16, 0)]
        drape(rows, LINEN, 22, (3, 5), .22, 4 + s)
        if s < 0:                                                                                              # coffee, cold since 1998
            ball((-1.86, -1.0, 4.0), (.2, .2, .2), LINEN, n=9)
            with at((-1.86, -1.24, 3.84), (0, 0, 30)):
                lathe([(0, 0), (.28, 0), (.31, .04), (.32, .62), (.34, .66), (.28, .66), (.27, .5), (0, .5)], ["blue:ceramic"] * 6 + ["coffee"], n=18), torus((.4, 0, .32), .17, .05, "blue:ceramic", UPRIGHT, 12, 6)
    return build


# ---------------------------------------------------------------- the snake: long hours

JADE, PLATE = "teal:scales", "straw:scales"
WAIST = (.62, .76, .84, .88, .86, .8, .72, .6, .46, .32, .16)


def coil(i):
    def build():
        a, b = WAIST[i], WAIST[i + 1]
        z = .82
        form = P([(0, -.62, a), (0, .62, b)], [a, b], 0) if i < 9 else P([(0, -.62, a), (0, .8, b)], [a, b * .6], 0)
        r = (a + b) / 2
        low = plane((0, 0, r * .42), (0, 0, 1))
        clay(form, (-1, -1.7, -.1), (1, 1.7, 1.9), JADE, 250, tones((low, PLATE)), [low], 50)
    return build


SPINE = [(0, .75, .82), (0, -.1, .95), (0, -.6, 1.7), (0, -.55, 2.8), (0, -.4, 3.9), (0, -.5, 4.5)]


def snake_neck():
    body = P(SPINE, [.62, .66, .64, .58, .5, .46], .3)
    hood_ = S.cut(B((0, -.36, 3.42), (1.72, .3, 1.25)), B((0, -1.0, 3.5), (1.3, .5, .9)), k=.4)
    form = S.join(body, hood_, k=.35)
    yc = lambda z: np.interp(z, (.9, 1.7, 2.8, 3.9, 4.5), (-.35, -.6, -.55, -.4, -.5))
    belly = lambda p: np.maximum(np.abs(p[:, 0]) - .4, p[:, 1] - yc(p[:, 2]) + .28)
    clay(form, (-2, -1.6, .1), (2, 1.6, 5.1), JADE, 1500, tones((belly, PLATE)), [belly], 110)
    sk = lambda x, z: front(form, x, z)
    for i in range(12):                                                                                      # belly plates
        z = 1.15 + i * .28
        if not 2.2 < z < 2.6:
            line([(-.38, z + .05), (0, z), (.38, z + .05)], .022, "mustard:skin", sk, 4, 2, -.005)
    for s in SIDES:
        onto(drawing(oval(s * 1.12, 3.5, .3, .42, 14, s * -12)), sk, "yellow:skin", .02), onto(drawing(oval(s * 1.12, 3.5, .17, .27, 12, s * -12)), sk, "navy:skin", .035)
    c = (0, -.58, 2.42)
    belt(body, c, (0, -.12, 1), .3, "snow:cloth", .07, .07, 18)
    y = front(body, 0, 2.35)
    for s in SIDES:
        with at((0, y - .13, 2.4), (6, 0, s * -10)):
            plate([(s * .04, .16), (s * .52, .2), (s * .56, -.12), (s * .3, -.24)][::s], .06, "snow:cloth", (0, 0, 0), UPRIGHT, .02, 1)
    tieup((0, y - .2, 2.32), .72, .2, lean=-10)


def snake_head():
    form = S.join(B((0, -.66, 4.98), (.84, .92, .5)), B((0, -1.35, 4.86), (.62, .62, .36)), *[P([(s * .84, -1.05, 5.4), (s * .52, -1.5, 5.34), (s * .2, -1.72, 5.12)], [.1, .13, .1], .1) for s in SIDES], k=.22)
    under = lambda p: p[:, 2] - 4.74
    mouth = P([(-.78, -.9, 4.86), (-.6, -1.6, 4.68), (0, -2.0, 4.72), (.6, -1.6, 4.68), (.78, -.9, 4.86)], .035, .02)
    clay(inter(S.cut(form, mouth, k=.03), plane((0, 0, 4.55), (0, 0, -1)), k=.05), (-1.1, -2.2, 4.3), (1.1, .5, 5.8), JADE, 900, tones((under, PLATE)), [under], 90)
    for s in SIDES:
        with at((s * .5, -1.42, 5.06), (0, 0, s * 28)):
            ball((0, 0, 0), (.3, .22, .24), "yellow:eye", n=14), ball((s * -.03, -.18, -.02), (.05, .06, .16), "ink:eye", n=8), ball((-.07, -.215, .07), (.035, .02, .03), "snow", n=5)
        ball((s * .18, -1.93, 4.98), (.05, .04, .04), "ink:skin", n=6)
        sweep([(s * .34, -1.62, 4.68), (s * .35, -1.7, 4.4), (s * .33, -1.64, 4.08)], [.1, .075, .012], "snow:ceramic", 7)
    with at((0, -.52, 5.46), (-9, 0, 0), (.93, .93, .9)):                                                                         # security
        lathe([(.6, 0), (.66, .02), (.66, .2), (.6, .22)], "ink:leather", n=22, angle=40), lathe([(.665, .05), (.675, .1)], "gunmetal:leather", n=22)
        n = 22
        ring = lambda r, z, k: [(r * sin(2 * pi * i / n), -r * cos(2 * pi * i / n), z + k * cos(2 * pi * i / n)) for i in range(n)]
        bm = bmesh.new()
        rows = [[bm.verts.new(v) for v in ring(*q)] for q in ((.62, .2, 0), (.9, .38, .07), (.88, .48, .09), (.5, .56, .08))]
        for a, b in zip(rows, rows[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        bm.faces.new(rows[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, "ink:cloth", 50)
        sheet([[((.62 + q) * sin(rad(a)), -(.62 + q * 1.3) * cos(rad(a)), .06 - q * .5) for a in range(-64, 65, 16)] for q in (.3, .16, 0)], .05, "ink:ceramic")
        with at((0, -.8, .36), (22, 0, 0)):
            plate([(0, -.18), (.13, -.06), (.14, .12), (0, .16), (-.14, .12), (-.13, -.06)], .06, "gold", (0, 0, 0), UPRIGHT, .02, 1), ball((0, -.05, .01), (.05, .03, .05), "brass", n=7)
        for s in SIDES:
            ball((s * .58, -.36, .1), (.055, .055, .055), "gold", n=7)


def snake_jaw():
    form = S.join(B((0, -.75, 4.44), (.74, .86, .28)), B((0, -1.3, 4.44), (.5, .5, .2)), k=.2)
    top = lambda p: -(p[:, 2] - 4.5)
    clay(inter(form, plane((0, 0, 4.56), (0, 0, 1)), k=.04), (-1, -2, 4), (1, .4, 4.8), PLATE, 260, tones((top, "darkred:skin")), [top], 60)
    sweep(curve([(0, -1.3, 4.55), (0, -1.9, 4.6), (0, -2.25, 4.42), (0, -2.35, 4.1)], 2), [.08, .08, .07, .07, .06, .055, .05], "red:skin", 6)
    for s in SIDES:
        sweep([(0, -2.35, 4.12), (s * .08, -2.42, 3.96), (s * .2, -2.6, 3.86)], [.05, .035, .01], "red:skin", 5)


def snake_bulge():
    low = plane((0, 0, .6), (0, 0, 1))
    clay(B((0, 0, 1.22), (1.33, 1.3, 1.22)), (-1.6, -1.6, -.2), (1.6, 1.6, 2.7), JADE, 420, tones((low, PLATE)), [low], 60)


# ---------------------------------------------------------------- what everybody on two legs shares

def flap(pts, wide, m, inner, thick=.14, cup=.12):
    """An ear from its root to its tip, hollow and coloured in front."""
    mid, rows = curve(pts, 2), []
    for k, q in enumerate(mid):
        v = (Vector(mid[min(k + 1, len(mid) - 1)]) - Vector(mid[max(k - 1, 0)])).normalized()
        across, w = Vector((0, -1, 0)).cross(v).normalized(), float(np.interp(k / (len(mid) - 1), np.linspace(0, 1, len(wide)), wide))
        rows.append([tuple(Vector(q) + across * u * w + Vector((0, -cup * abs(u), 0))) for u in (1, .55, 0, -.55, -1)])
    sheet(rows, thick, [m, inner], m, m, lambda i, j: 1 if j in (1, 2) and i < len(mid) - 2 else 0, 80)


def member(pts, radii, m, tris=170, *zones, k=.12, fine=54):
    shape(P(pts, radii, k), m, tris, *zones, fine=fine)


def hand(s, c, m, size=1.0, claws=None, fingers=3, tris=235, sleeve=None, pads=None, spread=1.0):
    """A chunky hand that hangs down, thumb forward. sleeve: (point, radius) where the arm comes from."""
    x, y, z = c
    q = size
    parts, tips = [B((x, y, z), (.2 * q, .28 * q, .3 * q))], []
    for i in range(fingers):
        t = (i - (fingers - 1) / 2) * .22 * q * spread
        a, b, e = (x, y + t, z - .16 * q), (x + s * .04 * q, y + t * 1.25, z - .42 * q), (x - s * .04 * q, y + t * 1.3, z - .62 * q)
        parts.append(P([a, b, e], [.12 * q, .115 * q, .095 * q], .05)), tips.append((b, e))
    parts.append(P([(x - s * .06 * q, y - .2 * q, z + .04 * q), (x - s * .14 * q, y - .42 * q, z - .12 * q), (x - s * .14 * q, y - .46 * q, z - .32 * q)], [.12 * q, .11 * q, .09 * q], .05))
    tips.append(((x - s * .14 * q, y - .42 * q, z - .12 * q), (x - s * .14 * q, y - .46 * q, z - .32 * q)))
    form = S.join(parts[0], S.join(*parts[1:], k=.02), k=.1)
    if sleeve:
        form = S.join(form, R(sleeve[0], (x, y, z + .1 * q), sleeve[1], .17 * q), k=.1)
    shape(form, m, tris, fine=72)
    if claws:
        for a, e in tips:
            d = (Vector(e) - Vector(a)).normalized()
            p = Vector(e) + d * .04 * q
            sweep([tuple(p), tuple(p + d * .12 * q + Vector((-s * .02, -.03, 0))), tuple(p + d * .24 * q + Vector((-s * .06 * q, -.08 * q, 0)))], [.075 * q, .055 * q, .008], claws, 5)


def chin(m, c=(0, -.36, 4.64), r=(.56, .5, .24), tris=160, *more):
    shape(S.join(B(c, r), *more, k=.15), m, tris, fine=54)


# ---------------------------------------------------------------- the alien: here for the visitor's tour

MINT, FOIL = "awning:skin", "steel:cloth"


def seams(form, spots, r, m, k=4):
    """Seams that follow a form: every spot is a list of (x, z), seen from the front (way 1) or the back (-1)."""
    for way, pts in spots:
        out = []
        for x, z in pts:
            h = S.touch(form, (x, -6 * way, z), (0, way, 0), 12)
            if h:
                out.append((h[0], h[1] - .02 * way, h[2]))
        if len(out) > 1:
            sweep(out, r, m, k)


def alien_body():
    form = S.join(B((0, 0, 3.35), (.86, .52, .62)), B((0, -.02, 2.8), (.72, .52, .5)), B((0, 0, 2.38), (.72, .5, .42)), k=.3)
    shape(form, FOIL, 560)
    net = []
    for way in (1, -1):
        for d in (1, -1):
            for c in (-1.5, -1.0, -.5, 0, .5, 1.0, 1.5):
                net.append((way, [(c + d * t, 2.35 + (t + .7) * 1.0) for t in (-.7, -.35, 0, .35, .7)]))
    seams(form, [(w, [(x, z) for x, z in q if abs(x) < .8]) for w, q in net], .032, "stoneD:cloth", 3)
    lathe([(.44, 3.84), (.6, 3.84), (.64, 3.92), (.6, 4.02), (.56, 4.06), (.6, 4.14), (.56, 4.22), (.44, 4.24)], ["steel:alloy", "steel:alloy", "steel:alloy", "gunmetal", "steel:alloy", "steel:alloy", "steel:alloy"], n=22, angle=50)
    cyl((0, 0, 4.2), .3, .6, MINT, n=14, b=.02)
    torus((0, 0, 2.62), .7, .07, "gunmetal:rubber", n=20, k=6)
    with at((0, .62, 3.3)):                                                                                       # the backpack
        rbox((0, .12, 0), (1.0, .5, 1.1), "tan:plastic", .24, .1, seg=3), cyl((.2, .4, .25), .13, .08, "steel:alloy", UPRIGHT, .02, 10), box((-.15, .39, -.25), (.4, .06, .2), "gunmetal:alloy", .03, seg=1)
    pts = curve([(-.42, .8, 3.7), (-.86, .85, 3.95), (-1.02, .55, 3.7), (-.85, .1, 3.72), (-.5, -.05, 3.98)], 4)
    sweep(pts, [.12 if i % 2 else .09 for i in range(len(pts))], "gunmetal:rubber", 7)
    for s in SIDES:
        sweep([(s * .5, .5, 3.85), (s * .62, .0, 3.92), (s * .6, -.42, 3.6), (s * .62, -.3, 3.0), (s * .6, .4, 2.85)], .055, "charcoal:cloth", 5)
        sweep([(s * .4, front(form, s * .4, 3.8) or -.3, 3.82), (s * .2, (front(form, s * .2, 3.6) or -.5) - .04, 3.55), (0.02 * s, (front(form, 0, 3.4) or -.5) - .06, 3.36)], .035, "blue:cloth", 4)
    badge((0, front(form, 0, 3.05) - .1, 3.02), .42, "blue:plastic", (-4, 0, 0))


ALIEN = S.join(B((0, 0, 5.6), (1.36, 1.06, .8)), B((0, -.1, 5.05), (.86, .8, .5)), B((0, -.1, 4.74), (.5, .5, .3)), k=.4)


def alien_head():
    clay(ALIEN, (-1.6, -1.4, 4.2), (1.6, 1.4, 6.6), MINT, 820, None, (), 90)
    sk = lambda x, z: front(ALIEN, x, z)
    for x, z, w in ((-.72, 5.42, .36), (.0, 5.66, .36), (.68, 5.52, .3)):
        y = sk(x, z)
        with at((x, y + .1, z), (0, 0, x * 48)):
            ball((0, 0, 0), (w * 1.1, .2, w * 1.08), "darkgreen:skin", n=14), ball((0, -.06, 0), (w, .22, w * .98), "ink:ceramic", n=16), ball((-w * .3, -.24, w * .42), (w * .2, .04, w * .17), "snow", (0, 0, -14), n=8), ball((w * .3, -.24, -w * .36), (w * .09, .03, w * .08), "noteB", n=5)
    yell((0, 5.0), .36, .26, sk)
    for s in SIDES:
        rbox((s * .08, sk(0, 5.05) - .04, 5.03), (.13, .07, .12), "snow:ceramic", .03, .02, seg=1)
    sweep(curve([(0, 0, 6.2), (-.02, 0, 6.5), (.1, 0, 6.78), (.28, 0, 6.88)], 2), [.13, .1, .085, .08, .075, .07, .07], MINT, 8)
    ball((.32, 0, 6.92), (.2, .2, .2), "g_mint", n=14)


def alien_arm(s):
    member([(s * .95, 0, 3.72), (s * 1.14, .02, 3.5), (s * 1.28, 0, 2.95)], [.32, .31, .25], FOIL, 160)
    torus((s * 1.3, 0, 2.86), .24, .06, "gunmetal:rubber", n=12, k=5)


def alien_fore(s):
    member([(s * 1.3, 0, 2.8), (s * 1.34, -.04, 2.3)], [.25, .23], FOIL, 100, fine=40)
    for z in (2.2, 2.12):
        torus((s * 1.34, -.05, z), .19, .055, "gunmetal:rubber", n=12, k=5)
    hand(s, (s * 1.36, -.08, 1.86), MINT, .92, fingers=3, spread=1.25, sleeve=((s * 1.34, -.05, 2.2), .13))


def alien_leg(s):
    member([(s * .46, 0, 2.3), (s * .54, 0, 1.75), (s * .56, 0, 1.3)], [.38, .34, .28], FOIL, 160)
    torus((s * .55, 0, 1.52), .29, .055, "gunmetal:rubber", n=12, k=5), torus((s * .55, 0, 1.38), .28, .055, "gunmetal:rubber", n=12, k=5)


def alien_shin(s):
    x = s * .58
    form = S.join(P([(x, .05, 1.2), (x, .04, .6)], [.27, .3], .1), B((x, -.3, .36), (.4, .64, .36)), k=.18)
    sole = lambda p: p[:, 2] - .15
    clay(inter(form, plane((0, 0, .02), (0, 0, -1)), k=.04), (x - .6, -1.1, -.1), (x + .6, .6, 1.7), "steel:paint", 280, tones((sole, "gunmetal:rubber")), [sole], 66)
    torus((x, .05, 1.0), .31, .07, "steel:paint", n=16, k=6), torus((x, .02, .56), .34, .035, "gunmetal:alloy", n=14, k=4)
    for i in range(6):
        box((x, -.78 + i * .2, .07), (.76, .09, .12), "charcoal:rubber", 0)


def pair(name, *builders):
    return {f"{name}{part}{side}": partial(f, s) for part, f in zip(("Arm", "Fore", "Leg", "Shin"), builders) for side, s in (("L", 1), ("R", -1))}


def glare(eye, r, lid, tilt=18, m="yellow:eye", look=(0, -.05), size=.34, turn=14, drop=14, flat=.8, n=12):
    """Two eyes under heavy, angry lids. A negative tilt makes them sad."""
    x, y, z = eye
    y -= .05
    r *= 1.12
    for s in SIDES:
        gaze((s * x, y, z), r, (look[0] - s * .1, look[1]), s * turn, flat, size, m, "ink:eye", n=n), hood((s * x, y + .02, z + .03), r, lid, drop - 32, s * turn, flat, -s * tilt, n=n, big=1.06)


def tooth(c, r, long, way=-1, m="cream:ceramic", n=6):
    with at(c, (180 if way < 0 else 0, 0, 0)):
        lathe([(r, -.03), (r * .72, long * .55), (0, long)], m, n=n)


def maw(m, c, r, teeth=(), tris=260, tongue_=True, long=.2):
    """A lower jaw with an inside. teeth: (x, size)."""
    c = Vector(c)
    hollow = B((c.x, c.y - .02, c.z + .1), (r[0] * .74, r[1] * .76, r[2] * .7))
    inside = lambda p: hollow(p) - .025
    form = S.cut(inter(B(c, r), plane((0, 0, c.z + .06), (0, 0, 1)), k=.05), hollow, k=.03)
    shape(form, m, tris, (inside, "darkred:skin"), fine=60)
    if tongue_:
        ball((0, c.y - r[1] * .15, c.z - .02), (r[0] * .45, r[1] * .55, .05), "pink:skin", (-6, 0, 0), n=9)
    for x, k in teeth:
        y = c.y - r[1] * .86 * max(0, 1 - (x / r[0]) ** 2) ** .5
        tooth((x, y, c.z + .02), .075 * k, long * k, 1)


def fluff(form, c, r, n, m, long=.42, wide=.17, skip=None, **k):
    pelt(form, c, r, n, long, wide, m, skip, **k)


def furry(s, part, m, r, n=20, foot=None, paw=None, claws=None, toes=4, size=1.0, cuff=None):
    """Arm, Fore, Leg or Shin of somebody with a lot of hair."""
    if part == "Arm":
        form = P([(s * 1.12, 0, 3.55), (s * 1.3, 0, 2.95)], [r * 1.08, r * .92], .1)
        shape(form, m, 170, fine=50), fluff(form, (s * 1.2, 0, 3.3), (r, r, r * 1.4), n, m, skip=lambda x, y, z: s * x < .75)
    elif part == "Fore":
        form = P([(s * 1.32, 0, 2.75), (s * 1.42, -.05, 1.95)], [r * .86, r * .92], .1)
        shape(form, m, 140, fine=46), fluff(form, (s * 1.38, -.02, 2.3), (r, r, r * 1.4), n, m)
        if paw:
            hand(s, (s * 1.42, -.1, 1.55), paw, size, claws, 3, 200, ((s * 1.42, -.05, 1.9), .24 * size), spread=1.1)
    elif part == "Leg":
        form = P([(s * .5, 0, 2.12), (s * .56, 0, 1.45)], [r, r * .9], .1)
        shape(form, m, 140, fine=46), fluff(form, (s * .54, 0, 1.75), (r, r, r * 1.3), n, m, skip=lambda x, y, z: s * x < .3)
    else:
        paws(s, m, foot or m, r, claws, toes, n)


def paws(s, m, foot, r, claws=None, toes=4, n=8, tris=280, low=.44, wide=1.0):
    x = s * .57
    k = r * wide
    form = S.join(P([(x, .06, 1.1), (x, .04, .5)], [r * .82, r * .86], .1), B((x, -.28, .25), (k * .95, k * 1.42, .3)), k=.2)
    ends = [(x + (i - (toes - 1) / 2) * k * 1.9 / toes, -.28 - k * 1.22 + .07 * abs(i - (toes - 1) / 2)) for i in range(toes)]
    form = S.join(form, S.join(*[B((a, b, .19), (k * .92 / toes + .02, k * .5, .2)) for a, b in ends], k=.02), k=.06)
    edge = plane((0, 0, low), (0, .3, 1))
    shape(inter(form, plane((0, 0, 0), (0, 0, -1)), k=.04), m, tris, *([(edge, foot)] if foot != m else []), fine=66)
    if n:
        fluff(form, (x, .05, .85), (r, r, .5), n, m, .34, .15, lambda a, b, c: c < low + .06 or c > 1.1)
    if claws:
        for a, b in ends:
            sweep([(a, b - k * .36, .26), (a, b - k * .56, .24), (a, b - k * .76, .08)], [.08, .06, .01], claws, 5)


def shoe(s, m, sole, sock=None, tris=260, r=.27, curl=0, size=1.0, top=.62):
    x = s * .57
    form = S.join(P([(x, .06, top), (x, .04, .4)], [r, r * 1.1], .1), B((x, -.24, .27), (.32 * size, .6 * size, .27)), k=.16)
    if curl:
        form = S.join(form, P([(x, -.72, .24), (x, -1.0, .34), (x, -1.05, .58), (x, -.92, .66)], [.17, .1, .07, .05], .08), k=.1)
    edge = plane((0, 0, .12), (0, 0, 1))
    shape(inter(form, plane((0, 0, 0), (0, 0, -1)), k=.03), m, tris, (edge, sole), fine=66)


def tube_of(a, b, ra, rb, m, n=10):
    sweep([a, tuple((p + q) / 2 for p, q in zip(a, b)), b], [ra, (ra + rb) / 2, rb], m, n)


def apron(form, rows, m, cols=8, lift=.05, thick=.05, paint=None, back=None):
    """Cloth on the front of a form. rows: (z, half width), down from the top."""
    grid, last = [], -.6
    for z, w in rows:
        row = []
        for j in range(cols + 1):
            x = -w + 2 * w * j / cols
            y = front(form, x, z)
            last = y if y is not None else last
            row.append((x, last - lift, z))
        grid.append(row)
    sheet(grid, thick, m, back, None, paint, 60)


def cape(form, rows, m, a0=70, a1=290, n=16, lift=.07, flare=.12, lining=None, thick=.06, dip=None):
    """Cloth around the back of a form. rows are heights from the top down."""
    grid = []
    for i, z in enumerate(rows):
        row = []
        for j in range(n + 1):
            a = rad(a0 + (a1 - a0) * j / n)
            d = Vector((sin(a), -cos(a), 0))
            hit = S.touch(form, tuple(Vector((0, 0, z)) + d * 3), tuple(-d), 3)
            q = Vector(hit) if hit else Vector((0, 0, z)) + d * .5
            t = i / (len(rows) - 1)
            row.append(tuple(Vector((q.x, q.y, z + (dip(j / n, t) if dip else 0))) + d * (lift + flare * t * t + .035 * t * sin(j * 2.4))))
        grid.append(row)
    sheet(grid, thick, lining or m, m, m, None, 60)
    return grid


def star_(x, z, r, turn=0):
    return [(x + r * (1 if i % 2 == 0 else .45) * sin(rad(turn + i * 36)), z + r * (1 if i % 2 == 0 else .45) * cos(rad(turn + i * 36))) for i in range(10)]


def collar(c, m, wide=.5, lean=-18):
    for s in SIDES:
        with at(c, (lean, 0, s * 16)):
            plate([(s * .03, .0), (s * wide * .55, .3), (s * wide, .16), (s * wide * .62, -.26)][::s], .06, m, (0, 0, 0), UPRIGHT, .02, 1)


def trunk_of(fat=1.0, belly=0.0):
    return S.join(B((0, .02, 3.4), (.95 * fat, .56 * fat, .72)), B((0, -.05 - belly * .3, 2.72), (.86 * fat + belly, .6 * fat + belly, .62 + belly * .3)), R((-.72 * fat, 0, 3.78), (.72 * fat, 0, 3.78), .3 * fat), B((0, 0, 2.25), (.76 * fat, .54 * fat, .42)), k=.3)


# ---------------------------------------------------------------- the bear: a bib, a fork and no patience

BEAR, BEARD_, TUM = "trunk:hay", "woodD:hay", "woodM:hay"
BIG = S.join(B((0, -.08, 2.72), (1.34, 1.2, 1.06)), B((0, 0, 3.6), (1.24, .95, .76)), k=.4)


def bear_body():
    tum = B((0, -1.1, 2.75), (.95, .75, 1.15))
    shape(BIG, BEAR, 640, (tum, TUM))
    fluff(BIG, (0, 0, 3.0), (1.3, 1.1, 1.3), 80, BEAR, .5, .19, lambda x, y, z: one(tum, (x, y, z)) < .06 or (y < -.5 and z > 3.2))
    fluff(BIG, (0, -.4, 2.7), (1.1, 1.0, 1.1), 60, TUM, .34, .12, lambda x, y, z: one(tum, (x, y, z)) > -.03 or z > 2.7, seed=4)
    rows = [(4.14, .5), (3.86, .74), (3.6, .8), (3.4, .84), (3.2, .84), (3.02, .78), (2.86, .64), (2.74, .42)]
    apron(BIG, rows, ["snow:cloth", "red:cloth", "coral2:cloth"], 10, .14, .05, lambda i, j: 0 if i % 2 == 0 and j % 2 == 0 else 1 if i % 2 and j % 2 else 2)       # he was invited to lunch
    neck = B((0, 0, 4.0), (.8, .74, .4))
    belt(neck, (0, 0, 4.05), (0, -.2, 1), .12, "red:cloth", .06, .06, 14)
    for a in (-50, 30, 100):
        with at((-.86, .1, 4.08), (20, -60 + a, 20)):
            sheet([[(u * w, 0, z) for u in (-1, 0, 1)] for z, w in ((0, .05), (.24, .15), (.42, .17))], .04, ["coral2:cloth", "snow:cloth"], None, None, lambda i, j: (i + j) % 2, 60)


def bear_head():
    muzzle = S.join(B((0, -.92, 5.02), (.5, .52, .32)), B((0, -1.22, 4.98), (.36, .3, .25)), k=.2)
    brow_ = P([(-.7, -.62, 5.72), (-.3, -.9, 5.5), (.3, -.9, 5.5), (.7, -.62, 5.72)], .15, .12)
    form = S.join(B((0, .02, 5.32), (1.02, .88, .84)), *[B((s * .6, -.3, 4.95), (.5, .5, .45)) for s in SIDES], brow_, muzzle, k=.22)
    tan = lambda p: muzzle(p) - .07
    clay(form, (-1.4, -1.9, 4.2), (1.4, 1.2, 6.5), BEAR, 900, tones((tan, "tan:velvet")), [tan], 92)
    fluff(form, (0, 0, 5.2), (1.05, .9, .9), 70, BEAR, .42, .17, lambda x, y, z: (y < -.5 and abs(x) < .72) or z > 5.95)
    for s in SIDES:
        with at((s * .76, .05, 6.02), (0, s * 22, s * 10)):
            ball((0, 0, 0), (.33, .17, .34), BEARD_, n=12), ball((0, -.13, -.02), (.2, .08, .21), "tan:velvet", n=9)
        tooth((s * .27, -1.2, 4.8), .085, .24)
    for x in (-.12, .0, .12):
        tooth((x, -1.4, 4.79), .05, .1)
    ball((0, -1.48, 5.16), (.24, .16, .17), "ink:ceramic", n=12), ball((-.08, -1.61, 5.23), (.05, .025, .03), "snow", n=5)
    ball((0, -.86, 4.72), (.44, .5, .14), "darkred:skin", n=12)
    glare((.4, -.84, 5.4), .2, BEARD_, 24, drop=20)


# ---------------------------------------------------------------- the yeti: somebody left the freezer open

SNOWY, BLUE = "ceramic:hay", "glazeL:skin"


def yeti_body():
    form = S.join(BIG, B((0, 0, 2.0), (1.05, .9, .5)), k=.3)
    shape(form, SNOWY, 560)
    fluff(form, (0, 0, 2.9), (1.3, 1.15, 1.4), 112, lambda x, y, z: "snow:hay" if (x * 7 + z * 5) % 3 < 1.4 else SNOWY, .56, .23, lambda x, y, z: z > 3.9)
    neck = B((0, -.02, 3.98), (1.0, .88, .4))
    for k, (z, w) in enumerate(((4.12, .3), (3.9, .34))):                                          # knitted by his mother
        belt(neck, (0, 0, z), (.12 * (1 - 2 * k), -.12, 1), w, ("red:cloth", "darkred:cloth")[k], .1, .16, 18)
    y = (front(BIG, .42, 3.0) or -1.1) - .2
    rows = ((4.08, .27), (3.55, .33), (3.1, .34), (2.98, .34), (2.82, .34), (2.7, .35), (2.54, .35), (2.2, .35))
    sheet([[(.42 + u * w + .03 * sin(z * 5), y - .05 * (1 - abs(u)) + .06 * (3.9 - z) * (z < 2.6) + .5 * max(0, z - 3.45), z) for u in (-1, -.33, .33, 1)] for z, w in rows], .12, ["red:cloth", "cream:cloth"], None, None, lambda i, j: int(i in (3, 5)), 50)
    for k in range(7):
        sweep([(.12 + k * .1, y + .08, 2.22), (.12 + k * .1 + .02 * sin(k * 3), y + .06, 1.92)], .035, "darkred:cloth", 4)


def yeti_head():
    mask = S.join(B((0, -.62, 5.2), (.62, .42, .55)), B((0, -.86, 4.95), (.42, .3, .28)), k=.2)
    brow_ = P([(-.55, -.72, 5.62), (-.2, -.98, 5.44), (.2, -.98, 5.44), (.55, -.72, 5.62)], .11, .1)
    form = S.join(B((0, 0, 5.3), (.95, .85, .86)), S.join(mask, brow_, k=.12), k=.08)
    blue = lambda p: S.join(mask, brow_, k=.12)(p) - .05
    clay(form, (-1.3, -1.6, 4.2), (1.3, 1.1, 6.4), SNOWY, 820, tones((blue, BLUE)), [blue], 88)
    fluff(form, (0, .05, 5.3), (.98, .9, .95), 48, "snow:hay", .5, .18, lambda x, y, z: one(blue, (x, y, z)) < .1)
    for k, a in enumerate(range(-60, 61, 20)):
        tuft((.5 * sin(rad(a)), -.52 - .18 * cos(rad(a)), 6.02), (112, a * .5, a), .5, .16, "snow:hay", -.35, 4)
    glare((.27, -.98, 5.26), .165, BLUE, 26, drop=20)
    for s in SIDES:
        ball((s * .07, -1.15, 5.03), (.04, .03, .035), "ink:skin", n=6)
        pts = curve([(s * .55, 0, 5.98), (s * .92, -.02, 6.08), (s * 1.12, -.05, 6.34), (s * 1.02, -.1, 6.6)], 3)
        sweep(pts, [(.21 - .17 * k / (len(pts) - 1)) * (1 + .1 * (k % 2)) for k in range(len(pts))], "greyrock:plastic", 9)
        muff = B((s * 1.04, -.08, 5.18), (.26, .36, .38))
        shape(muff, "red:fur", 90, fine=36), fluff(muff, (s * 1.04, -.08, 5.18), (.26, .36, .38), 18, "red:hay", .16, .1, lie=30)
    sweep([(1.06 * sin(rad(a)), -.06, 5.2 + 1.0 * cos(rad(a))) for a in range(-84, 85, 14)], .06, "darkred:plastic", 6)
    line([(-.34, 4.84), (-.15, 4.92), (0, 4.9), (.15, 4.92), (.34, 4.84)], .03, "ink:skin", lambda x, z: front(form, x, z), 4, 2)


def yeti_jaw():
    form = B((0, -.5, 4.5), (.66, .5, .34))
    shape(form, SNOWY, 130, fine=44)
    fluff(form, (0, -.5, 4.45), (.66, .5, .4), 28, "snow:hay", .46, .17, lambda x, y, z: z > 4.72)
    for s in SIDES:
        tooth((s * .3, -1.0, 4.74), .085, .3, 1)


# ---------------------------------------------------------------- the gorilla: health and safety

COALF, HIDE_ = "charcoal:hay", "mossrockD:skin"
APE = S.join(B((0, -.02, 3.55), (1.26, .92, .82)), B((0, -.04, 2.7), (1.02, .84, .7)), B((0, 0, 2.15), (.9, .72, .42)), k=.35)


def gorilla_body():
    chest = S.join(*[B((s * .34, -.86, 3.62), (.42, .3, .34)) for s in SIDES], k=.05)
    form = S.join(APE, chest, k=.1)
    bare = B((0, -1.0, 3.1), (.62, .5, 1.05))
    shape(form, COALF, 640, (bare, HIDE_))
    fluff(form, (0, 0, 2.3), (1, .85, .7), 30, COALF, .4, .17, lambda x, y, z: z > 2.35)
    grid = []                                                                                          # the vest
    zs = (4.2, 4.0, 3.75, 3.5, 3.25, 3.02, 2.84, 2.66)
    for z in zs:
        row = []
        for j in range(19):
            a = rad(26 + (360 - 52) * j / 18)
            d = Vector((sin(a), -cos(a), 0))
            hit = S.touch(form, tuple(Vector((0, 0, min(z, 4.1))) + d * 3), tuple(-d), 3) or (0, 0, z)
            row.append((hit[0] + d.x * .08, hit[1] + d.y * .08, z))
        grid.append(row[::-1])
    sheet(grid, .06, ["orange:cloth", "yellow:cloth", "steel:cloth"], "autumn:cloth", "darkred:cloth", lambda i, j: 1 if i == 5 else 2 if i == 6 else 1 if j in (2, 15) else 0, 60)
    belt(form, (0, 0, 2.42), (0, 0, 1), .24, "woodD:leather", .08, .08, 22)
    y = front(form, 0, 2.42) - .16
    rbox((0, y, 2.42), (.32, .05, .3), "steel:alloy", .05, .02, seg=1), box((0, y - .02, 2.42), (.18, .05, .16), "woodD:leather", 0)
    for s in SIDES:                                                                                      # tools for every problem
        c = Vector((s * .62, (front(form, s * .62, 2.3) or -.7) - .16, 2.2))
        with at(tuple(c), (0, 0, s * 30)):
            rbox((0, 0, 0), (.5, .24, .44), "trunk:leather", .08, .05, seg=2), box((0, -.13, .1), (.46, .03, .1), "woodD:leather", .01, seg=1)
            if s < 0:
                cyl((-.1, .0, .42), .045, .5, "yellow:plastic", n=7, b=0), rbox((-.1, 0, .7), (.34, .12, .13), "steel:alloy", .03, .02, seg=1), rbox((.13, -.02, .3), (.2, .14, .2), "yellow:plastic", .06, .02, seg=2), cyl((.13, -.1, .3), .06, .03, "ink", UPRIGHT, n=9, b=0)
            else:
                cyl((-.12, 0, .38), .05, .3, "red:plastic", n=7, b=0), cyl((-.12, 0, .56), .02, .2, "steel:alloy", n=5, b=0), rbox((.1, 0, .4), (.09, .06, .46), "steel:alloy", .02, .01, seg=1), torus((.1, 0, .66), .08, .035, "steel:alloy", UPRIGHT, 9, 5, 280, 40)


def gorilla_head():
    plate_ = S.join(B((0, -.6, 5.28), (.6, .42, .44)), B((0, -.82, 4.92), (.56, .44, .36)), P([(-.55, -.72, 5.56), (0, -1.0, 5.5), (.55, -.72, 5.56)], .15, .1), k=.18)
    form = S.join(B((0, .1, 5.36), (.92, .86, .84)), B((0, .3, 5.0), (.95, .75, .6)), plate_, k=.12)
    grey = lambda p: plate_(p) - .05
    clay(form, (-1.3, -1.7, 4.2), (1.3, 1.4, 6.4), COALF, 900, tones((grey, HIDE_)), [grey], 90)
    fluff(form, (0, .15, 5.2), (.95, .9, .85), 60, COALF, .4, .17, lambda x, y, z: one(grey, (x, y, z)) < .1 or z > 5.75)
    glare((.27, -.98, 5.32), .15, HIDE_, 22, drop=22)
    for s in SIDES:
        ball((s * .13, -1.19, 5.06), (.09, .05, .06), "ink:skin", (0, s * 24, 0), n=8)
        ball((s * .92, -.05, 5.3), (.1, .17, .2), HIDE_, n=9)
    line([(-.42, 4.76), (-.2, 4.86), (0, 4.88), (.2, 4.86), (.42, 4.76)], .035, "ink:skin", lambda x, z: front(form, x, z), 4, 2)
    with at((0, .02, 5.82), (-6, 0, 0), (1, 1.12, 1)):                                                      # hard hat, for the others
        lathe([(.88, 0), (.98, .0), (.98, .06), (.86, .1), (.84, .28), (.7, .5), (.4, .64), (0, .68)], "yellow:paint", n=24, angle=50)
        sheet([[((.94 + q) * sin(rad(a)), -(.94 + q) * cos(rad(a)), .03 - q * .25) for a in range(-60, 61, 20)] for q in (.24, 0)], .05, "yellow:paint")
        for x in (-.26, 0, .26):
            sweep([(x, -.86 * cos(rad(a)) * (1 - abs(x) * .3), .08 + .62 * sin(rad(a)) * (1 - abs(x) * .3)) for a in range(8, 173, 27)], .06, "yellow:paint", 5)


def gorilla_fore(s):
    form = P([(s * 1.32, 0, 2.75), (s * 1.42, -.05, 2.1)], [.5, .5], .1)
    shape(form, COALF, 120, fine=44), fluff(form, (s * 1.38, 0, 2.5), (.5, .5, .6), 18, COALF)
    lathe([(.5, 0), (.56, .02), (.58, .34), (.62, .38), (.6, .46), (.52, .46)], "straw:leather", (s * 1.44, -.06, 1.62), n=18, angle=50)
    hand(s, (s * 1.45, -.1, 1.36), "straw:leather", 1.42, None, 3, 260, ((s * 1.44, -.06, 1.75), .44))


# ---------------------------------------------------------------- the werewolf: casual Friday went wrong

JEANS = "mattL:cloth"
WOLF, MANE = "trunk:hay", "coonD:hay"


def rags(form, z, rows, m, n=20, seed=2, rag=.2):
    drape(rows, m, n, (4, 7), rag, seed)


def wolf_body():
    form = trunk_of(1.04)
    hips = lambda p: p[:, 2] - 2.42
    open_ = lambda p: np.maximum(np.abs(p[:, 0]) - .34 * (p[:, 2] - 3.35), -(p[:, 1] + 9) * 0 + p[:, 1])
    shape(form, "cream:cloth", 620, (hips, JEANS), (open_, WOLF))
    drape([(0, -.03, 2.22, .97, .7, .06), (0, -.03, 2.6, .93, .67, .02), (0, -.03, 2.75, .8, .55, 0)], "cream:cloth", 24, (4, 7), .2, 3)
    chest = B((0, -.2, 3.9), (.5, .5, .4))
    fluff(S.join(form, chest, k=.1), (0, -.2, 3.8), (.6, .6, .5), 34, WOLF, .4, .15, lambda x, y, z: z < 3.55 or abs(x) > .5)
    collar((0, -.62, 3.84), "cream:cloth", .62)
    sk = lambda x, z: front(form, x, z)
    for x, z, w, h, t in ((-.62, 2.95, .13, .09, 10), (.6, 3.3, .1, .13, 30), (-.5, 3.6, .08, .1, 0)):
        onto(drawing([(x + w * (1 + .3 * (i % 2)) * cos(rad(i * 45 + t)), z + h * (1 + .3 * (i % 2)) * sin(rad(i * 45 + t))) for i in range(8)]), sk, WOLF, .015)
    for a, b in (((-.4, 4.0), (-.05, 3.72)), ((.4, 4.0), (.05, 3.72))):
        sweep([(a[0], -.55, a[1]), (b[0], -.72, b[1])], .06, "blue:cloth", 5)
    tieup((0, -.76, 3.66), 1.25, .2, "blue:cloth")
    tail = P([(0, .4, 2.3), (-.45, .95, 2.0), (-1.05, 1.3, 1.5), (-1.55, 1.42, 1.35), (-1.9, 1.4, 1.6)], [.16, .28, .4, .34, .1], .25)
    shape(tail, WOLF, 260), fluff(tail, (-1.1, 1.25, 1.55), (.9, .6, .6), 42, lambda x, y, z: MANE if x < -1.3 else WOLF, .5, .18, lambda x, y, z: x > -.3)


def wolf_head():
    snout = S.join(P([(0, -.7, 5.08), (0, -1.38, 4.98)], [.42, .26], .1), k=.1)
    form = S.join(B((0, .0, 5.3), (.88, .82, .76)), *[B((s * .5, -.3, 5.0), (.45, .5, .4)) for s in SIDES], P([(-.56, -.55, 5.68), (-.16, -.86, 5.44), (.16, -.86, 5.44), (.56, -.55, 5.68)], .13, .1), snout, k=.2)
    pale = lambda p: np.maximum(snout(p) - .06, p[:, 2] - 5.12)
    clay(form, (-1.3, -1.9, 4.3), (1.3, 1.1, 6.4), WOLF, 880, tones((pale, "tan:hay")), [pale], 92)
    fluff(form, (0, .05, 5.2), (.95, .9, .85), 48, lambda x, y, z: MANE if z > 5.6 or y > .4 else WOLF, .52, .18, lambda x, y, z: y < -.45 and abs(x) < .7)
    for s in SIDES:
        flap([(s * .42, .05, 5.85), (s * .66, .1, 6.2), (s * .82, .16, 6.52)], (.24, .2, .02), MANE, "coral2:skin", .1, .1)
        for k, (z, l) in enumerate(((5.35, .7), (5.1, .85), (4.85, .8), (4.6, .6))):                         # whiskers like a brush
            tuft((s * .78, -.12, z), (0, s * (100 + k * 14), 0), l, .24, (WOLF, MANE)[k % 2], .2, 4)
        for x, y, l in ((.2, -1.36, .24), (.26, -1.1, .14), (.3, -.86, .18)):
            tooth((s * x, y, 4.86), .065, l)
    for k in range(6):
        tuft((0, .25 - k * .0, 5.95 - .1 * k), (-40 - k * 14, (k % 3 - 1) * 22, 0), .55, .2, MANE, -.2, 4)
    ball((0, -1.62, 5.1), (.18, .14, .14), "ink:ceramic", n=11)
    ball((0, -.95, 4.8), (.3, .55, .1), "darkred:skin", n=11)
    glare((.33, -.8, 5.38), .17, MANE, 26, drop=20)


def wolf_arm(s):
    furry(s, "Arm", WOLF, .36, 5)
    drape([(s * 1.27, 0, 3.02, .52, .5, .1), (s * 1.2, 0, 3.35, .46, .46, .05), (s * 1.08, 0, 3.7, .4, .42, 0), (s * .95, 0, 3.92, .2, .24, 0)], "cream:cloth", 16, (3, 5), .16, 5 + s)


def wolf_leg(s):
    form = P([(s * .5, 0, 2.15), (s * .56, -.03, 1.35)], [.42, .37], .1)
    hole = S.join(B((s * .5, -.42, 1.85), (.26, .16, .05), (0, s * 14, 0)), B((s * .62, -.4, 1.62), (.22, .16, .05), (0, s * 14, 0)), k=.01)
    shape(form, JEANS, 260, (hole, WOLF), fine=64)


def torn(s, m, z=.98, r=.4, seed=3):
    drape([(s * .56, .02, z, r, r, .08), (s * .56, .02, 1.25, r * .94, r * .94, .02), (s * .56, .0, 1.36, r * .7, r * .7, 0)], m, 15, (3, 5), .15, seed)


def wolf_shin(s):
    paws(s, WOLF, WOLF, .36, "cream:ceramic", 4, 7, 260, wide=1.2), torn(s, JEANS, seed=3 + s)


# ---------------------------------------------------------------- the zombie: Monday

ROT = "rot:skin"


def zombie_body():
    form = trunk_of(.98)
    hips = lambda p: p[:, 2] - 2.42
    shape(form, "cream:cloth", 600, (hips, JEANS))
    drape([(0, -.03, 2.26, .94, .68, .06), (0, -.03, 2.62, .9, .64, .02), (0, -.03, 2.78, .76, .52, 0)], "cream:cloth", 24, (4, 7), .2, 6)
    cyl((0, 0, 4.1), .34, .7, ROT, n=14, b=.02), collar((0, -.56, 3.9), "cream:cloth", .6)
    sk = lambda x, z: front(form, x, z)
    pts = [(-.42 + .2 * cos(rad(a)), 3.2 + .2 * sin(rad(a))) for a in range(0, 361, 30)]                       # coffee
    sweep([(x, sk(x, z) - .004, z) for x, z in pts], .028, "woodL:cloth", 4), dots(sk, [(-.5, 2.96, .05, 1.8), (-.34, 2.94, .035, 1.6), (-.22, 3.06, .03)], "woodL:cloth")
    for x, z, w in ((.62, 3.3, .1), (-.66, 3.62, .09), (.5, 2.82, .08)):
        onto(drawing([(x + w * (1 + .35 * (i % 2)) * cos(rad(i * 45)), z + w * .8 * (1 + .35 * (i % 2)) * sin(rad(i * 45))) for i in range(8)]), sk, ROT, .015)
    for s in SIDES:
        sweep([(s * .36, -.5, 4.02), (s * .24 - .05, (sk(.2, 3.6) or -.6) - .05, 3.6), (-.08 + s * .03, (sk(0, 3.2) or -.6) - .06, 3.2)], .035, "blue:cloth", 4)
    badge((-.08, sk(0, 2.9) - .12, 2.92), .32, "blue:plastic", (0, 0, 4))
    tieup((.12, -.7, 3.74), 1.35, .2, "red:cloth", -7)


def zombie_head():
    form = S.join(B((0, 0, 5.42), (.86, .8, .78)), B((0, -.15, 4.95), (.72, .66, .5)), k=.3)
    sk = lambda x, z: front(form, x, z)
    clay(form, (-1.2, -1.2, 4.2), (1.2, 1.1, 6.4), ROT, 720, None, (), 84)
    for x, z, r, d in ((-.32, 5.32, .23, 2), (.34, 5.44, .28, -40)):
        onto(drawing(oval(x, z - .02, r * 1.35, r * 1.3, 16)), sk, "felt:skin", .02)
        gaze((x, sk(x, z) + r * .3, z), r, (0, -.05), x * 40, .7, .24, "yellow:eye", "ink:eye", 13), hood((x, sk(x, z) + r * .3, z), r, ROT, d, x * 40, .7, 14 if x < 0 else 0, 13)
    onto(drawing([(0, 5.22), (.07, 5.08), (.02, 5.06), (0, 5.1), (-.02, 5.06), (-.07, 5.08)]), sk, "ink:skin", .02)
    yell((0, 4.72), .4, .22, sk, 0, False, bow=-.6)
    for x, h in ((-.22, .13), (-.05, .1), (.2, .15)):
        rbox((x, sk(x, 4.8) - .03, 4.84 - h / 2), (.12, .06, h), "enamel:ceramic", .03, .015, seg=1)
    for s in SIDES:
        with at((s * .86, .0, 5.2), (0, 0, s * 30)):
            ball((0, 0, 0), (.13, .22, .26), ROT, n=11), ball((s * .05, -.08, 0), (.07, .1, .15), "moss:skin", n=7)
    dots(sk, [(-.6, 5.0, .07), (.62, 4.98, .06), (.18, 5.86, .05), (-.5, 5.72, .06), (.5, 4.75, .045)], "moss:skin")
    rr = random.Random(7)
    for i in range(92):                                                                                        # slept in it
        a, h = rr.uniform(-180, 180), rr.uniform(-8, 84)
        if abs(((a + 180) % 360) - 180) < 66 and h < 44:
            continue
        d = Vector((sin(rad(a)) * cos(rad(h)), -cos(rad(a)) * cos(rad(h)), sin(rad(h))))
        tuft((d.x * .82, d.y * .78, 5.42 + d.z * .74), (90 - h + 20 + rr.uniform(-20, 20), 0, a), rr.uniform(.4, .6), .17, "woodD:hay" if i % 3 else "trunk:hay", .5, 4)
    with at((.3, -.66, 6.02), (62, 8, 14)):                                                                       # call back Karen
        sheet([[(u * .24, v * .24, .05 * (v < 0) * -v) for u in (-1, 0, 1)] for v in (-1, 0, 1)], .025, "noteP:paper")


def zombie_arm(s):
    member([(s * .98, 0, 3.7), (s * 1.28, 0, 2.95)], [.3, .23], ROT, 100, fine=44)
    drape([(s * 1.25, 0, 3.02, .4, .38, .1), (s * 1.18, 0, 3.35, .37, .37, .05), (s * 1.06, 0, 3.7, .34, .36, 0), (s * .94, 0, 3.92, .18, .2, 0)], "cream:cloth", 15, (3, 5), .15, 8 + s)


def zombie_fore(s):
    form = P([(s * 1.3, 0, 2.8), (s * 1.38, -.05, 2.0)], [.23, .22], .1)
    shape(form, ROT, 110, fine=44)
    hand(s, (s * 1.4, -.1, 1.68), ROT, 1.12, None, 3, 260, ((s * 1.38, -.05, 2.1), .22), spread=1.15)
    for z in (2.5, 2.2):
        h = S.touch(form, (s * 1.36, -2, z), (0, 1, 0), 3)
        ball((h[0], h[1] + .01, z), (.05, .015, .06), "moss:skin", n=6)


def zombie_leg(s):
    form = P([(s * .5, 0, 2.15), (s * .56, -.03, 1.3)], [.4, .36], .1)
    hole = B((s * .5, -.4, 1.55), (.24, .16, .1), (0, s * 24, 0))
    shape(form, JEANS, 220, *([(hole, ROT)] if s < 0 else []), fine=60)


def zombie_shin(s):
    if s < 0:
        member([(s * .56, .02, 1.2), (s * .57, .05, .5)], [.35, .33], JEANS, 110, fine=44), shoe(s, "trunkD:leather", "woodD:rubber", size=1.12)
        for k in range(3):
            sweep([(s * .57 - .12, -.36 - k * .13, .56 - k * .05), (s * .57 + .12, -.36 - k * .13, .56 - k * .05)], .025, "tan:cloth", 4)
    else:
        paws(s, ROT, ROT, .27, None, 4, 0, 280, wide=1.25), torn(s, JEANS, seed=9)


# ---------------------------------------------------------------- the devil: reads you the small print

WOOLS, RED = "charcoal:cloth", "hullred:skin"


def pins(form, xs, z0, z1, way=1):
    seams(form, [(way, [(x, z1 + (z0 - z1) * k / 5) for k in range(6)]) for x in xs], .012, "steel:cloth", 3)


def devil_body():
    form = trunk_of(1.1, .06)
    shirt = lambda p: np.maximum(np.abs(p[:, 0]) - .3 * np.clip(p[:, 2] - 2.9, 0, 9) * 1.1, p[:, 1])
    shape(form, WOOLS, 700, (shirt, "snow:cloth"))
    pins(form, (-.86, -.66, .66, .86), 2.2, 3.9), pins(form, (-.8, -.5, -.2, .2, .5, .8), 2.2, 3.9, -1)
    sk = lambda x, z: front(form, x, z)
    apron(form, [(3.2, .2), (3.0, .3), (2.7, .34), (2.4, .3), (2.26, .12)], WOOLS, 4, .05, .05), [ball((0, sk(0, z) - .1, z), (.045, .035, .045), "gold", n=7) for z in (3.0, 2.76, 2.52)]
    for s in SIDES:                                                                                                  # lapels and jacket fronts
        grid = []
        for z, a, b in ((4.02, .34, .62), (3.75, .38, .78), (3.55, .36, .66), (3.3, .32, .56), (3.0, .34, .42)):
            grid.append([(s * x, (sk(s * x, min(z, 3.9)) or -.5) - .09, z) for x in (a, (a + b) / 2, b)][::s])
        sheet(grid, .06, "ink:velvet")
        for z in (2.86, 2.6):
            ball((s * .46, sk(s * .46, z) - .02, z), (.05, .04, .05), "gold", n=7)
    with at((.6, sk(.6, 3.4) - .05, 3.44), (0, 0, 20)):
        plate([(-.13, 0), (.13, 0), (.08, .2), (.0, .08), (-.06, .22)], .04, "gold:cloth", (0, 0, 0), UPRIGHT, 0)
    cyl((0, 0, 4.1), .36, .7, RED, n=14, b=.02), collar((0, -.62, 3.98), "snow:cloth", .56), tieup((0, -.76, 3.82), .95, .18, "darkred:velvet")
    pts = curve([(0, .5, 2.2), (.25, 1.0, 1.6), (.85, 1.4, 1.25), (1.45, 1.46, 1.5), (1.62, 1.46, 2.2)], 3)
    sweep(pts, [.13 - .05 * k / (len(pts) - 1) for k in range(len(pts))], RED, 7)
    with at((1.64, 1.46, 2.3), (0, 8, 0)):
        plate([(0, .6), (.32, .0), (.1, .06), (0, -.1), (-.1, .06), (-.32, .0)], .13, RED, (0, 0, 0), UPRIGHT, .04, 1)


def devil_head():
    form = S.join(B((0, 0, 5.4), (.84, .8, .76)), B((0, -.1, 4.92), (.9, .78, .46)), P([(-.6, -.62, 5.72), (-.18, -.86, 5.46), (.18, -.86, 5.46), (.6, -.62, 5.72)], .12, .1), k=.22)
    clay(form, (-1.3, -1.3, 4.2), (1.3, 1.1, 6.4), RED, 800, None, (), 88)
    sk = lambda x, z: front(form, x, z)
    glare((.32, -.78, 5.36), .19, RED, 24, drop=18)
    ball((0, -.95, 5.14), (.16, .16, .13), RED, n=11)
    top = [(x, 4.88 + .14 * (x / .56) ** 2) for x in (-.56, -.4, -.2, 0, .2, .4, .56)]                                     # all of them his own
    low = [(x, 4.56 + .34 * (x / .56) ** 2) for x in (.56, .4, .2, 0, -.2, -.4, -.56)]
    onto(drawing(top + low[1:-1]), sk, "ink:skin", .012), onto(drawing([(x * .95, z - .015) for x, z in top] + [(x * .95, z + .02) for x, z in low[1:-1]]), sk, "cream:ceramic", .03)
    line([(x, 4.69 + .25 * (x / .56) ** 2) for x in (-.5, -.25, 0, .25, .5)], .014, "stoneD:skin", sk, 3, 2, .03)
    for x in (-.36, -.24, -.12, 0, .12, .24, .36):
        line([(x, 4.8 + .16 * (x / .56) ** 2), (x, 4.6 + .3 * (x / .56) ** 2)], .012, "stoneD:skin", sk, 3, 1, .03)
    for s in SIDES:
        pts = curve([(0.02 * s, sk(0, 5.03) - .05, 5.04), (s * .3, sk(.3, 5.04) - .06, 5.02), (s * .62, sk(.6, 5.08) - .1, 5.06), (s * .94, -.62, 5.26), (s * .88, -.66, 5.4)], 2)
        sweep(pts, [.06, .075, .08, .075, .06, .05, .035, .025, .015][:len(pts)], "ink:velvet", 6)
        sweep([(s * .1, sk(.1, 5.52) - .06, 5.5), (s * .34, sk(.34, 5.64) - .07, 5.66), (s * .62, sk(.6, 5.76) - .02, 5.8)], [.08, .1, .02], "ink:velvet", 5)
        flap([(s * .78, -.05, 5.3), (s * 1.12, .02, 5.5), (s * 1.46, .1, 5.72)], (.2, .19, .02), RED, "darkred:skin", .09, .08)
        pts = curve([(s * .46, -.12, 5.95), (s * .72, -.14, 6.2), (s * .82, -.16, 6.55), (s * .6, -.2, 6.9)], 3)
        sweep(pts, [.2 - .175 * k / (len(pts) - 1) for k in range(len(pts))], "shell:plastic", 9)
        with at((s * .66, -.13, 6.13), (0, s * 40, 0)):
            lathe([(.17, -.07), (.21, -.05), (.21, .05), (.16, .07)], "gold", n=14)


def devil_jaw():
    chin(RED, (0, -.38, 4.6), (.6, .5, .24), 150)
    for k, (x, l) in enumerate(((-.07, .4), (.07, .42), (0, .56))):
        tuft((x, -.84, 4.44), (166, x * 60, 0), l, .13, "ink:velvet", -.3, 5)


def suit_arm(s, m=WOOLS, r=.33, pin=True):
    form = P([(s * .95, 0, 3.68), (s * 1.18, 0, 3.45), (s * 1.3, 0, 2.92)], [r * 1.02, r * 1.06, r * .9], .1)
    shape(form, m, 170, fine=54)
    if pin:
        for x in (1.05, 1.2, 1.35):
            seams(form, [(w, [(s * (x + .05 * (3.6 - z)), z) for z in (3.75, 3.4, 3.1, 2.85)]) for w in (1, -1)], .012, "steel:cloth", 3)


def devil_fore(s):
    form = P([(s * 1.3, 0, 2.8), (s * 1.34, -.03, 2.15)], [.31, .3], .1)
    shape(form, WOOLS, 120, fine=46)
    lathe([(.26, 0), (.31, .0), (.31, .16), (.26, .18)], "snow:cloth", (s * 1.35, -.04, 1.86), n=16), ball((s * 1.35 + .02, -.35, 1.94), (.04, .03, .04), "gold", n=6)
    hand(s, (s * 1.36, -.08, 1.62), RED, 1.12, None, 3, 260, ((s * 1.35, -.04, 1.95), .2))
    if s < 0:                                                                                                         # a pitchfork, for signing
        with at((-1.32, -.24, 1.5), (84, 0, 0)):
            cyl((0, 0, -.15), .08, 4.1, "gold", n=9, b=0)
            for z in (-2.05, -.6, 1.6, 1.85):
                lathe([(.08, -.08), (.13, -.03), (.13, .03), (.08, .08)], "gold", (0, 0, z), n=10)
            for x in (-.5, 0, .5):
                sweep([(0, 0, 1.9), (x * .6, 0, 1.92), (x, 0, 2.2), (x, 0, 2.75), (x, 0, 3.3)] if x else [(0, 0, 1.9), (0, 0, 2.75), (0, 0, 3.4)], [.08, .08, .08, .08, .01] if x else [.08, .08, .01], "gold", 6)
                plate([(x - .15, 2.72), (x + .15, 2.72), (x, 3.3)], .07, "gold", (0, 0, 0), UPRIGHT, .01, 1)


def suit_leg(s, m=WOOLS, r=.38, pin=True):
    form = P([(s * .5, 0, 2.15), (s * .56, 0, 1.3)], [r, r * .88], .1)
    shape(form, m, 170, fine=52)
    if pin:
        for x in (.3, .5, .7):
            seams(form, [(w, [(s * (x + .02), z) for z in (2.2, 1.8, 1.4, 1.15)]) for w in (1, -1)], .012, "steel:cloth", 3)


def devil_shin(s):
    x = s * .57
    member([(x, 0, 1.2), (x, .03, .74)], [.33, .31], WOOLS, 110, fine=44), lathe([(.3, 0), (.35, .0), (.35, .12), (.3, .14)], WOOLS, (x, .03, .6), n=16)
    hoof = S.join(P([(x, .03, .6), (x, 0, .35)], [.24, .26], .05), S.join(*[B((x + k * .17, -.2, .2), (.19, .4, .26)) for k in SIDES], k=.02), k=.08)
    edge = plane((0, 0, .44), (0, 0, 1))
    shape(inter(hoof, plane((0, 0, 0), (0, 0, -1)), k=.03), RED, 240, (edge, "ink:plastic"), fine=64)


# ---------------------------------------------------------------- the wizard: overslept by nine hundred years

ROBE, TRIM, PLUM = "navy:cloth", "gold:cloth", "violet:cloth"
GOWN = S.join(B((0, 0, 3.45), (1.02, .7, .75)), P([(0, -.02, 3.1), (0, -.04, 1.3)], [.86, 1.02], .3), k=.3)


def wizard_body():
    rows = [(0, -.03, .7, 1.2, 1.0, .06), (0, -.03, .86, 1.18, .99, .055), (0, -.03, .9, 1.16, .97, .05), (0, -.03, 1.4, 1.1, .92, .04), (0, -.02, 2.0, 1.02, .85, .02), (0, -.02, 2.5, .96, .79, 0), (0, 0, 3.0, .98, .74, 0), (0, 0, 3.5, 1.02, .7, 0), (0, 0, 3.86, .92, .6, 0), (0, 0, 4.06, .62, .5, 0), (0, 0, 4.4, .4, .38, 0)]
    drape(rows, ROBE, 34, (5, 8), 0, 2, "ink:cloth")
    zs = [q[2] for q in rows]

    def sk(x, z):
        w, d, y, f = (float(np.interp(z, zs, [q[k] for q in rows])) for k in (3, 4, 1, 5))
        return y - d * (1 + f * .8) * max(0, 1 - (x / w) ** 2) ** .5 - .015
    for z, w in ((.76, .14),):                                                                                          # gold hem and front edge
        n = 34
        sheet([[(1.215 * (1 + .03 * cos(2 * pi * i / n * 5)) * sin(2 * pi * i / n), -.03 - 1.03 * (1 + .03 * cos(2 * pi * i / n * 5)) * cos(2 * pi * i / n), z + k) for i in range(n + 1)] for k in (w / 2, -w / 2)], .03, TRIM)
    for x in (-.07, .07):
        sweep([(x, sk(x, z) - .02, z) for z in (2.3, 1.9, 1.5, 1.1, .82)], .03, TRIM, 4)
    for x, z, r, t in ((-.72, 1.25, .15, 10), (-.36, 1.75, .13, -8), (.42, 1.32, .16, 14), (.78, 1.75, .11, 0), (-.8, 2.05, .1, 20), (-.62, 3.3, .15, -10), (.66, 3.1, .15, 12), (.38, 2.12, .1, 5), (-.3, 1.1, .08, 0), (.76, 2.62, .11, 18), (-.78, 2.7, .1, 0)):
        onto(drawing(star_(x, z, r, t)), sk, "gold:cloth", .02, .4)
    n = 26                                                                                                                 # a rope for a belt
    pts = [(1.0 * sin(2 * pi * i / n), -.02 - .84 * cos(2 * pi * i / n), 2.42 + .03 * sin(2 * pi * i / n * 3)) for i in range(n)]
    sweep(pts, .06, "woodL:sack", 6, closed=True), ball((-.1, sk(0, 2.42) - .06, 2.42), (.11, .09, .1), "woodL:sack", n=8), sweep([(-.1, sk(0, 2.3) - .08, 2.4), (-.14, sk(0, 1.9) - .06, 1.95), (-.12, sk(0, 1.8) - .05, 1.72)], [.05, .05, .09], "woodL:sack", 6)
    y = sk(-.5, 2.1) - .2
    lathe([(0, -.24), (.14, -.22), (.23, -.08), (.22, .06), (.16, .1)], "lilac:ceramic", (-.52, y, 2.02), n=14), lathe([(.17, .09), (.07, .2), (.07, .32), (.1, .34)], "noteB:ceramic", (-.52, y, 2.02), n=12), cyl((-.52, y, 2.4), .07, .12, "woodL", n=8, b=.01)
    with at((.55, sk(.55, 2.05) - .14, 2.05), (4, 20, 0)):
        cyl((0, 0, 0), .11, .72, "enamel:paper", n=10, b=0), cyl((0, 0, .0), .05, .78, "tan:paper", n=8, b=0), torus((0, 0, 0), .115, .03, "darkred:cloth", n=10, k=4)
    cape(GOWN, (4.15, 3.95, 3.6, 3.1, 2.5, 1.9, 1.3, .8), PLUM, 62, 298, 18, .1, .06, "violet:cloth")
    ball((.52, -.62, 3.78), (.13, .08, .13), "gold", n=12), torus((.52, -.62, 3.78), .12, .03, "brass", UPRIGHT, 12, 5)


def witchy_hat(z, r, high, m, brim, band, bm_, edge=None, rag=0, lean=(.5, .4), rows=6):
    """A pointed hat that has given up at the tip. Returns the cone's skin."""
    n = 24
    rr = random.Random(3)
    cut = [rag * rr.uniform(-1, .3) for _ in range(n)]
    grid = []
    for k, (q, up) in enumerate(((r * .9, .06), (r * 1.3, .0), (brim * .92, .02), (brim, .05))):
        grid.append([((q + (cut[i % n] if k > 1 else 0)) * sin(2 * pi * i / n), -(q + (cut[i % n] if k > 1 else 0)) * .98 * cos(2 * pi * i / n), z + up + .1 * abs(sin(2 * pi * i / n)) ** 2 * (k > 1) + .06 * (cos(2 * pi * i / n) > .4) * (k > 1)) for i in range(n + 1)])
    sheet(grid, .07, [m, edge or m], m, edge or m, lambda i, j: int(i == 2))
    pts = curve([(0, 0, z), (0, 0, z + high * .35), (0, .04, z + high * .62), (lean[0] * .35, .1, z + high * .86), (lean[0], lean[1] * .5, z + high * .98), (lean[0] * 1.5, lean[1], z + high * .86)], 2)
    t = [k / (len(pts) - 1) for k in range(len(pts))]
    radii = [r * float(np.interp(q, (0, .2, .4, .6, .8, 1), (1, .86, .62, .36, .18, .03))) * (1 + .05 * (k % 2)) for k, q in enumerate(t)]
    sweep(pts, radii, m, 13)
    lathe([(r * .99, .06), (r * 1.03, .09), (r * .97, .3), (r * .92, .32)], band, (0, 0, z), n=n)
    return pts, radii


def wizard_head():
    form = S.join(B((0, 0, 5.3), (.8, .76, .74)), B((0, -.12, 4.9), (.72, .66, .42)), k=.25)
    clay(form, (-1.1, -1.1, 4.2), (1.1, 1.0, 6.3), "skin:skin", 420, None, (), 74)
    sk = lambda x, z: front(form, x, z)
    ball((0, -.9, 5.12), (.17, .2, .17), "coral2:skin", n=12)
    glare((.27, -.72, 5.32), .14, "skin:skin", 16, "snow:eye", size=.42, drop=16)
    for s in SIDES:
        with at((s * .27, -.93, 5.28), (0, 0, s * 12)):
            torus((0, 0, 0), .2, .022, "gold", UPRIGHT, 14, 4)
        sweep([(s * .47, -.9, 5.32), (s * .8, -.3, 5.36)], .02, "gold", 4)
        tuft((s * .08, -.8, 5.56), (60, s * 74, 0), .5, .14, "snow:hay", .3, 5), tuft((s * .1, -.78, 5.6), (50, s * 50, 0), .4, .12, "ceramic:hay", .3, 5)
        pts = curve([(s * .03, -.98, 4.98), (s * .35, -.98, 4.9), (s * .7, -.82, 4.76), (s * 1.0, -.62, 4.86)], 2)                 # moustache
        sweep(pts, [.12, .17, .17, .15, .12, .08, .02], "snow:hay", 7)
        for k, (z, a, l) in enumerate(((5.45, 128, .95), (5.25, 138, .95), (5.05, 146, .85), (5.35, 160, 1.0))):                          # hair
            tuft((s * .72, .05 + .16 * k, z), (0, s * a, 0), l, .24, "snow:hay" if k % 2 else "ceramic:hay", .25 * s, 5)
    for a in (150, 180, 210):
        tuft((.7 * sin(rad(a)), -.7 * cos(rad(a)), 5.3), (150, 0, a), 1.1, .3, "ceramic:hay", .2, 5)
    torus((0, -.92, 5.32), .06, .02, "gold", UPRIGHT, 8, 4, 180, 0)
    pts, radii = witchy_hat(5.82, .84, 2.2, ROBE, 1.6, TRIM, None, TRIM, lean=(.45, .5))
    hat = lambda x, z: -float(max(np.interp(z, [q[2] for q in pts[:7]], radii[:7]) ** 2 - x * x, 0.0001)) ** .5 - .01
    for x, z, r, t in ((-.05, 6.55, .22, 8), (.38, 6.33, .1, 0), (-.42, 6.33, .1, 20), (.12, 7.08, .12, -10), (-.2, 6.99, .07, 0)):
        onto(drawing(star_(x, z, r, t)), hat, "gold:cloth", .02, .4)


def wizard_jaw():
    form = S.join(B((0, -.5, 4.5), (.62, .48, .4)), P([(0, -.66, 4.3), (.04, -.86, 3.6), (-.05, -.92, 3.0), (.06, -.9, 2.6)], [.56, .5, .32, .06], .3), k=.25)
    shape(form, "snow:hay", 420, fine=64)
    fluff(form, (0, -.75, 3.7), (.6, .5, 1.2), 34, lambda x, y, z: "ceramic:hay" if (x * 9 + z * 4) % 2 < .9 else "snow:hay", .62, .16, lambda x, y, z: z > 4.5 or y > -.5, lie=72)


def wizard_fore(s):
    drape([(s * 1.35, -.02, 1.92, .54, .54, .06), (s * 1.35, -.02, 2.05, .53, .53, .05), (s * 1.33, 0, 2.45, .42, .42, .02), (s * 1.31, 0, 2.8, .33, .33, 0), (s * 1.3, 0, 2.95, .2, .2, 0)], ROBE, 18, (3, 5), 0, 2, "violet:cloth")
    lathe([(.53, 0), (.575, .01), (.57, .13), (.52, .14)], TRIM, (s * 1.35, -.02, 1.9), n=18)
    hand(s, (s * 1.35, -.06, 1.62), "skin:skin", 1.05, None, 3, 230, ((s * 1.35, -.02, 2.05), .2))
    if s < 0:                                                                                                                # the staff, across his palm
        with at((-1.3, -.3, 1.5), (82, 0, 0)):
            sweep(curve([(0, 0, -2.5), (.06, .03, -1.6), (-.05, 0, -.7), (.05, -.03, .3), (-.03, 0, 1.2), (.02, 0, 1.9)], 2), [.08, .1, .12, .1, .12, .1, .11, .12, .11, .13, .15], "woodD:bark", 7)
            for k, a in enumerate((20, 140, 260)):
                with at((.02, 0, 1.85), (0, 0, a)):
                    sweep(curve([(.05, 0, 0), (.36, .04, .32), (.36, -.03, .66), (.12, 0, .95)], 2), [.1, .1, .09, .08, .07, .05, .03], "woodD:bark", 6)
            lathe([(0, -.36), (.2, -.08), (.21, .06), (0, .46)], "g_cyan", (.02, 0, 2.36), n=6)


def wizard_arm(s):
    suit_arm(s, ROBE, .33, False)
    form = P([(s * .95, 0, 3.68), (s * 1.18, 0, 3.45), (s * 1.3, 0, 2.92)], [.337, .35, .297], .1)
    sk = lambda x, z: front(form, x, z)
    onto(drawing(star_(s * 1.2, 3.35, .13, 8)), sk, "gold:cloth", .02, .4)


# ---------------------------------------------------------------- the witch: runs the canteen's other kitchen

CROW, GREEN, SHAWL = "ink:cloth", "meadow:skin", "violet:sack"


def witch_body():
    form = trunk_of(1.0, .08)
    shape(form, CROW, 250)
    drape([(0, -.02, 1.32, 1.14, .98, .1), (0, -.02, 1.7, 1.08, .92, .06), (0, 0, 2.2, .94, .76, .02), (0, 0, 2.5, .8, .6, 0)], CROW, 24, (5, 8), .24, 4, "charcoal:cloth")
    skirt = P([(0, -.02, 2.7), (0, -.02, 1.6)], [.86, .95], .1)
    rows = [(2.72, .5), (2.62, .62), (2.3, .74), (1.95, .8), (1.66, .78), (1.52, .6)]
    apron(S.join(form, S.cut(B((0, -.05, 1.75), (1.12, .98, 1.1)), k=.1), k=.2), rows, "enamel:cloth", 6, .07, .05)
    big = S.join(form, B((0, -.05, 1.75), (1.12, .98, 1.1)), k=.2)
    sk = lambda x, z: (front(big, x, z) or -.9) - .1
    belt(form, (0, 0, 2.7), (0, 0, 1), .13, "cream:cloth", .06, .07, 18)
    for s, liquid in ((-1, "green:ceramic"), (1, "violet:ceramic")):                                                               # today's soup
        with at((s * .4, sk(s * .4, 2.02) - .07, 2.05), (4, 0, s * 18)):
            lathe([(0, -.05), (.12, -.05), (.17, .1), (.15, .24), (.07, .32)], liquid, n=11), lathe([(.07, .31), (.06, .4), (.08, .42)], "noteB:ceramic", n=9), cyl((0, 0, .45), .055, .1, "woodL", n=7, b=0)
            sheet([[(u * w, -.12 + .07 * abs(u), z) for u in (-1, -.4, .4, 1)] for z, w in ((.12, .24), (-.08, .25), (-.26, .18))], .04, "cream:cloth")
        sweep([(s * .3, sk(.3, 2.76) + .02, 2.72), (s * .4, sk(.4, 3.3) + .03, 3.3), (s * .44, -.3, 3.95)], .06, "enamel:cloth", 4)
    drape([(0, -.04, 3.32, 1.24, .86, .06), (0, -.03, 3.6, 1.18, .78, .03), (0, 0, 3.9, .92, .62, .01), (0, 0, 4.1, .56, .46, 0), (0, 0, 4.2, .36, .34, 0)], SHAWL, 24, (4, 7), .1, 6, "violet:cloth")
    ball((0, -.68, 3.72), (.14, .1, .12), "violet:sack", n=8)
    cyl((0, 0, 4.2), .3, .6, GREEN, n=12, b=.02)


def witch_head():
    form = S.join(B((0, 0, 5.3), (.72, .72, .74)), B((0, -.14, 4.86), (.62, .6, .4)), P([(-.5, -.52, 5.62), (-.14, -.76, 5.42), (.14, -.76, 5.42), (.5, -.52, 5.62)], .1, .1), k=.22)
    nose = P([(0, -.68, 5.26), (0, -1.12, 5.12), (0, -1.38, 4.86), (0, -1.36, 4.72)], [.15, .15, .1, .05], .1)
    clay(S.join(form, nose, k=.12), (-1.1, -1.7, 4.2), (1.1, 1.0, 6.3), GREEN, 640, None, (), 88)
    sk = lambda x, z: front(form, x, z)
    ball((.1, -1.12, 5.24), (.06, .06, .06), "coral2:skin", n=7)
    glare((.29, -.68, 5.32), .17, GREEN, 24, drop=18)
    for s in SIDES:
        sweep([(s * .1, sk(.1, 5.5) - .04, 5.48), (s * .3, sk(.3, 5.58) - .05, 5.6), (s * .52, sk(.5, 5.66) - .02, 5.72)], [.05, .07, .02], "ink:hay", 5)
    pts = [(-.36, 4.86), (-.2, 4.72), (0, 4.68), (.22, 4.74), (.4, 4.94)]
    onto(drawing(pts + [(.24, 4.86), (0, 4.82), (-.2, 4.83)]), sk, "darkred:skin", .02), line(pts, .03, "ink:skin", sk, 4, 2)
    for x, z in ((-.12, 4.8), (.14, 4.81)):
        rbox((x, sk(x, z) - .03, z - .04), (.1, .05, .1), "enamel:ceramic", .02, .01, seg=1)
    rr = random.Random(9)
    for i in range(24):                                                                                                                # no comb has ever come back
        s = 1 if i % 2 else -1
        a = rr.uniform(64, 172)
        p = [(s * .62 * sin(rad(a)), -.62 * cos(rad(a)), rr.uniform(5.3, 5.62))]
        out, drop = rr.uniform(.4, .8), rr.uniform(.8, 1.25)
        for k in (.4, .75, 1):
            p.append((s * (.62 + out * k ** .7) * sin(rad(a + 14 * sin(k * 7 + i))), -(.62 + out * k ** .7 * .8) * cos(rad(a + 14 * sin(k * 7 + i))), p[0][2] - drop * k))
        sweep(p, [.12, .15, .11, .01], ("orange:hay", "coral:hay", "autumn:hay")[i % 3], 4)
    pts, radii = witchy_hat(5.76, .78, 1.82, "ink:cloth", 1.62, SHAWL, None, rag=.14, lean=(.55, .5))
    with at((.12, -.84, 5.98), (-6, 0, 8)):
        for a, b, c, d in ((-.2, 0, .06, .36), (.2, 0, .06, .36), (0, .15, .46, .06), (0, -.15, .46, .06)):
            box((a, 0, b), (c, .06, d), "gold", .015, seg=1)


def witch_jaw():
    chin(GREEN, (0, -.38, 4.6), (.44, .42, .24), 145, P([(0, -.7, 4.4), (0, -1.02, 4.32), (0, -1.12, 4.5)], [.24, .14, .06], .1))


def witch_arm(s):
    drape([(s * 1.27, 0, 2.9, .33, .33, .08), (s * 1.18, 0, 3.35, .34, .34, .03), (s * 1.0, 0, 3.72, .28, .3, 0), (s * .9, 0, 3.86, .14, .16, 0)], CROW, 13, (3, 5), .08, 3 + s)


def witch_fore(s):
    drape([(s * 1.36, -.02, 2.12, .5, .5, .1), (s * 1.34, 0, 2.4, .42, .42, .05), (s * 1.31, 0, 2.75, .32, .32, .01), (s * 1.3, 0, 2.94, .2, .2, 0)], CROW, 15, (3, 5), .2, 5 + s)
    member([(s * 1.33, 0, 2.6), (s * 1.38, -.05, 1.9)], [.17, .17], GREEN, 80, fine=40)
    hand(s, (s * 1.38, -.08, 1.68), GREEN, 1.08, None, 3, 185, ((s * 1.38, -.05, 2.0), .17), spread=1.2)


def socks(s, z0, z1, r0, r1, n=5):
    x = s * .55
    for k in range(n):
        a, b = z0 + (z1 - z0) * k / n, z0 + (z1 - z0) * (k + 1) / n
        ra, rb = r0 + (r1 - r0) * k / n, r0 + (r1 - r0) * (k + 1) / n
        lathe([(ra * .96, a), (ra * 1.04, a + (b - a) * .3), (rb * 1.04, a + (b - a) * .7), (rb * .96, b)], ("orange:cloth", "ink:cloth")[k % 2], (x, 0, 0), n=14, angle=80)


def witch_leg(s):
    socks(s, 1.15, 2.3, .24, .29, 6)


def witch_shin(s):
    socks(s, .62, 1.3, .2, .25, 4), shoe(s, "ink:leather", "charcoal:rubber", tris=225, curl=1, r=.24, size=.95, top=.7)
    x = s * .57
    lathe([(.24, .6), (.31, .62), (.31, .74), (.25, .76)], "ink:leather", (x, .06, 0), n=14)
    with at((x, -.42, .56), (-46, 0, 0)):
        for a, b, c, d in ((-.12, 0, .05, .24), (.12, 0, .05, .24), (0, .1, .28, .05), (0, -.1, .28, .05)):
            box((a, 0, b), (c, .05, d), "gold", .01, seg=1)


# ---------------------------------------------------------------- the mummy: in for three thousand years, still on trial

BAND = ("enamel:cloth", "tarp:cloth", "shell:cloth")


def wrap(form, c, up, wide, k=0, n=16, lift=.02, far=3):
    """One turn of bandage."""
    up = Vector(up).normalized()
    rows = [[tuple(p + d * (lift + q)) for p, d in hoop(form, Vector(c) + up * w, up, n, far)] for w, q in ((wide / 2, .0), (-wide / 2, .03))]
    sheet(rows, .035, BAND[k % 3], None, "woodL:cloth", None, 60)


def loose(pts, w, m="enamel:cloth"):
    """An end that came off."""
    sheet([[(x - w * (1 - .1 * i), y, z + (.05 if i == len(pts) - 1 else 0)), (x, y - .02, z - (.05 if i == len(pts) - 1 else 0)), (x + w * (1 - .1 * i), y, z + (.04 if i == len(pts) - 1 else 0))] for i, (x, y, z) in enumerate(pts)], .03, m)


def mummy_body():
    form = trunk_of(1.06, .06)
    shape(form, "tarp:cloth", 410)
    for k, (z, a, b, w) in enumerate(((2.2, .12, .1, .3), (2.42, -.16, .05, .28), (2.66, .2, -.05, .3), (2.9, -.12, .08, .28), (3.12, .24, 0, .3), (3.36, -.26, .05, .3), (3.6, .14, -.1, .28), (3.8, -.2, .1, .26))):
        wrap(form, (0, -.02, z), (a, b, 1), w, k, 14)
    lathe([(.62, 3.92), (.68, 4.02), (.62, 4.16), (.66, 4.2), (.58, 4.36), (.62, 4.4), (.5, 4.62)], ["enamel:cloth", "enamel:cloth", "tan:cloth", "shell:cloth", "tan:cloth", "enamel:cloth"], n=13, angle=50)
    loose([(-.5, -.66, 3.9), (-.52, -.72, 3.5), (-.46, -.72, 3.1), (-.5, -.74, 2.8)], .1), loose([(.72, -.6, 2.95), (.74, -.66, 2.6), (.7, -.62, 2.3)], .09, "tarp:cloth")
    n = 17                                                                                                                                # employee of the dynasty
    chain = curve([(-.55, -.35, 4.1), (-.42, -.72, 3.66), (.0, -.86, 3.38), (.42, -.72, 3.66), (.55, -.35, 4.1)], 3)
    for i, p in enumerate(chain):
        with at(p, (90 if i % 2 else 60, 0, i * 9 - 70)):
            torus((0, 0, 0), .095, .03, "gold", n=7, k=4)
    with at((0, -.92, 3.12), (-6, 0, 5)):
        sheet([[(u * .2, -.04 * (v > .9), .2 - v * .4) for u in (-1, 0, 1)] for v in (0, .5, 1)], .025, "noteB:paper")


def mummy_head():
    form = S.join(B((0, 0, 5.36), (.88, .84, .84)), B((0, -.06, 4.86), (.8, .74, .42)), k=.3)
    gap = S.join(B((0, -.75, 5.36), (.66, .5, .27), (0, 7, 0)), k=.1)
    mouth = B((0, -.75, 4.78), (.5, .4, .17), (0, 7, 0))
    dark = S.join(gap, mouth, k=.02)
    inside = lambda p: dark(p) - .02
    clay(S.cut(form, dark, k=.04), (-1.2, -1.2, 4.2), (1.2, 1.2, 6.5), "tarp:cloth", 760, tones((inside, "ink:skin")), [inside], 88)
    sk = lambda x, z: front(form, x, z)
    for x, z, r in ((-.26, 5.34, .22), (.28, 5.42, .24)):
        gaze((x, -.62, z), r, (.12 if x < 0 else -.12, -.02), x * 30, .7, .36, "yellow:eye", "ink:eye", 13)
    for x in (-.24, -.08, .1):
        rbox((x, -.72, 4.87 - x * .1), (.13, .08, .13), "enamel:ceramic", .03, .015, seg=1)
    for k, (z, a, b, w) in enumerate(((5.92, -.12, .15, .26), (6.06, .3, .1, .24), (5.72, .16, .2, .22), (4.52, .1, -.1, .24))):
        wrap(form, (0, 0, z), (a, b, 1), w, k, 18)
    for k, (z0, z1, w) in enumerate(((5.6, 5.76, .22), (5.0, 5.18, .24), (5.08, 4.94, .18))):                                                # across the face
        grid = []
        for up in (w / 2, -w / 2):
            grid.append([(x, (sk(x, z0 + (z1 - z0) * (x + .8) / 1.6 + up) or -.3) - .04 - .02 * k, z0 + (z1 - z0) * (x + .8) / 1.6 + up) for x in (-.8, -.55, -.28, 0, .28, .55, .8)])
        sheet(grid, .04, BAND[k], None, "tan:cloth")
    for k, a in enumerate((110, 140, 180, 220, 250)):
        pass
    for k, (z, t) in enumerate(((5.42, .1), (5.16, -.14), (4.86, .08))):                                                                       # behind
        up = Vector((t, 0, 1)).normalized()
        rows = [[tuple(p + d * .035) for p, d in hoop(form, Vector((0, 0, z)) + up * w, up, 12, 3, 68, 292)] for w in (.13, -.13)]
        sheet(rows, .035, BAND[(k + 1) % 3], None, "tan:cloth")
    loose([(-.78, -.1, 5.6), (-1.0, -.14, 5.5), (-1.12, -.16, 5.1), (-1.2, -.14, 4.72)], .1), loose([(-.8, .05, 5.45), (-.98, .02, 5.3), (-1.02, .0, 4.95)], .08, "cream:cloth")


def bound(s, pts, radii, wraps, tris=105):
    form = P(pts, radii, .1)
    shape(form, "tarp:cloth", tris, fine=46)
    for k, (x, y, z, a, w) in enumerate(wraps):
        wrap(form, (s * x, y, z), (s * a, .1 * (k % 2 * 2 - 1), 1), w, k + (s > 0), 11, far=1.2)


def mummy_arm(s):
    bound(s, [(s * .98, 0, 3.66), (s * 1.2, 0, 3.4), (s * 1.3, 0, 2.92)], [.33, .36, .3], ((1.12, 0, 3.52, .5, .26), (1.22, 0, 3.28, -.1, .26), (1.28, 0, 3.02, .3, .26)))


def mummy_fore(s):
    bound(s, [(s * 1.3, 0, 2.78), (s * 1.38, -.04, 2.0)], [.32, .33], ((1.31, 0, 2.68, -.2, .26), (1.34, -.01, 2.42, .2, .28), (1.37, -.03, 2.14, -.16, .28)))
    hand(s, (s * 1.4, -.08, 1.68), "enamel:cloth", 1.18, None, 3, 210, ((s * 1.38, -.04, 2.0), .26))
    if s > 0:
        loose([(1.62, .02, 2.0), (1.72, .04, 1.6), (1.7, .02, 1.2), (1.76, .04, .92)], .08)


def mummy_leg(s):
    bound(s, [(s * .5, 0, 2.12), (s * .56, 0, 1.38)], [.41, .37], ((.51, 0, 2.05, .2, .28), (.54, 0, 1.78, -.2, .28), (.56, 0, 1.48, .16, .28)))


def mummy_shin(s):
    x = s * .57
    form = S.join(P([(x, .04, 1.14), (x, .04, .45)], [.35, .34], .1), B((x, -.22, .27), (.37, .62, .28)), k=.2)
    shape(inter(form, plane((0, 0, 0), (0, 0, -1)), k=.03), "tarp:cloth", 260, fine=60)
    for k, (y, z, t, w) in enumerate(((.04, .98, .15, .26), (.03, .72, -.2, .26))):
        wrap(form, (x, y, z), (s * t, 0, 1), w, k, 12, far=1.2)
    for k, (y, w) in enumerate(((-.42, .24), (-.64, .2))):
        c = Vector((x, y, .24))
        rows = [[(x + (.36 + .03) * (1 - ((y + q + .22) / .62) ** 2 if abs((y + q + .22) / .62) < 1 else 0) ** .5 * cos(rad(a)), y + q, max(.02, .27 + .31 * (1 - ((y + q + .22) / .62) ** 2 if abs((y + q + .22) / .62) < 1 else 0) ** .5 * sin(rad(a)))) for a in range(-10, 191, 20)] for q in (-w / 2, w / 2)]
        sheet(rows, .035, BAND[k + 1], None, "tan:cloth")


# ---------------------------------------------------------------- the ninja: from the stationery department

NIGHT, OCHRE = "matt:cloth", "orange:cloth"


def ribbon(pts, w, m=OCHRE):
    grid = [[tuple(Vector(p) + Vector((0, 0, u * w)) + Vector((.03 * u, 0, 0))) for u in (1, 0, -1)] for p in curve(pts, 2)]
    grid[-1][1] = tuple(Vector(grid[-1][1]) - (Vector(grid[-1][1]) - Vector(grid[-2][1])) * .5)
    sheet(grid, .05, m, None, None, None, 60)


def ninja_body():
    form = trunk_of(1.0, .04)
    shape(form, NIGHT, 520)
    drape([(0, -.02, 1.95, 1.0, .78, .04), (0, -.02, 2.2, .95, .73, .02), (0, 0, 2.5, .86, .62, 0)], NIGHT, 24, (4, 6), 0, 3, "ink:cloth")
    sk = lambda x, z: front(form, x, z)
    for s in SIDES:                                                                                                                             # the jacket crosses in front
        pts = [(s * .5, 4.0), (s * .34, 3.7), (s * .1, 3.35), (-s * .18, 3.0), (-s * .4, 2.7)]
        grid = [[(x + dx, (sk(x + dx, min(z, 3.85)) or -.5) - .05 - .02 * (s > 0), z) for dx in (-.11, .11)][::1] for x, z in pts]
        sheet(grid, .06, "mattL:cloth")
        for dx in (-.86, .86):
            pass
    belt(form, (0, 0, 2.5), (0, 0, 1), .32, OCHRE, .06, .08, 22)
    y = sk(.3, 2.5) - .16
    rbox((.3, y, 2.5), (.28, .18, .3), OCHRE, .08, .05, seg=2)
    for x, t, l in ((.2, -8, .95), (.42, 9, .82)):
        with at((x, y + .02, 2.4), (-4, -t, 0)):
            sheet([[(u * w, -.03 * (1 - abs(u)), -v * l) for u in (-1, 0, 1)] for v, w in ((0, .09), (.4, .14), (.8, .16), (1, .17))], .05, OCHRE)
            for k in range(3):                                                                                                                      # staples, in a neat row
                bar((-.1, -.06, -.3 - k * .17), (.12, -.06, -.26 - k * .17), .016, "steel:alloy", 4)
    strap = [(.78, 3.95), (.45, 3.55), (.05, 3.2), (-.4, 2.88), (-.76, 2.62)]
    sheet([[(x + nx, (sk(x + nx, min(z + nz, 3.85)) or -.45) - .1, z + nz) for nx, nz in ((-.07, .1), (.07, -.1))] for x, z in strap], .06, "woodD:leather")
    for x, z in ((-.52, 3.18), (-.32, 3.32)):                                                                                                          # two rulers
        with at((x, sk(x, z) - .1, z), (0, 26, 0)):
            box((0, 0, 0), (.13, .04, .5), "straw:wood", .01, seg=1)
            for k in range(5):
                box((-.035, -.025, -.18 + k * .09), (.05, .01, .014), "ink", 0)
    for x, z, t in ((.12, 3.0, 10), (.5, 3.3, 30)):                                                                                                      # paper clips, bent by someone with a lot of time
        with at((x, sk(x, z) - .16, z), (0, t, 0)):
            for a in range(0, 360, 90):
                with at((0, 0, 0), (0, a, 0)):
                    sweep([(-.04, 0, .05), (-.05, 0, .24), (0, 0, .3), (.05, 0, .24), (.04, 0, .05)], .018, "chrome", 4)
            cyl((0, 0, 0), .055, .05, "steel:alloy", UPRIGHT, n=9, b=0)
    with at((0, .68, 3.1), (0, 38, 0)):                                                                                                                     # the pencil
        lathe([(0, -2.0), (.07, -1.94), (.2, -1.5)], ["ink", "shell:wood"], n=6, angle=30), lathe([(.2, -1.5), (.2, 1.35)], "yellow:paint", n=6, angle=30)
        lathe([(.2, 1.35), (.23, 1.38), (.2, 1.44), (.23, 1.5), (.2, 1.56), (.23, 1.62), (.2, 1.66)], "steel:alloy", n=12), lathe([(.2, 1.66), (.21, 1.9), (.12, 1.99), (0, 2.0)], "pink:rubber", n=12)
    cyl((0, 0, 4.1), .36, .7, NIGHT, n=12, b=.02), torus((0, 0, 4.06), .46, .14, NIGHT, n=16, k=7)


def ninja_head():
    form = S.join(B((0, 0, 5.32), (.92, .86, .78)), B((0, -.02, 4.92), (.82, .78, .4)), k=.25)
    slit = B((0, -.85, 5.2), (.7, .5, .2))
    clay(form, (-1.2, -1.2, 4.3), (1.2, 1.2, 6.4), NIGHT, 720, tones((slit, "skin:skin")), [slit], 84)
    glare((.3, -.76, 5.2), .17, "skin:skin", 20, "snow:eye", size=.44, drop=20)
    for s in SIDES:
        sweep([(s * .08, -.9, 5.27), (s * .3, -.92, 5.36), (s * .54, -.8, 5.44)], [.04, .06, .02], "ink:hay", 5)
    belt(form, (0, 0, 5.56), (0, .06, 1), .26, OCHRE, .05, .07, 24)
    y = front(form, 0, 5.56) - .12
    with at((0, y, 5.57), (-14, 0, 0)):
        rbox((0, 0, 0), (.6, .06, .28), "steel:alloy", .05, .02, seg=2)
        for s in SIDES:
            ball((s * .23, -.04, 0), (.035, .02, .035), "gunmetal", n=6)
        sweep([(-.1, -.05, -.05), (.1, -.05, -.05), (.13, -.05, 0), (.1, -.05, .05), (-.08, -.05, .05), (-.11, -.05, .02), (-.08, -.05, -.01), (.06, -.05, -.01)], .012, "gunmetal", 3)
    ball((-.25, .9, 5.52), (.14, .14, .16), OCHRE, n=9)
    ribbon([(-.25, .95, 5.54), (-.5, 1.5, 5.75), (-.6, 2.0, 5.5), (-.75, 2.7, 5.7)], .16), ribbon([(-.25, .95, 5.48), (-.35, 1.4, 5.2), (-.55, 1.9, 5.15), (-.6, 2.35, 4.85)], .15)
    line([(-.6, 4.9), (-.2, 4.98), (.2, 4.98), (.6, 4.9)], .025, "ink:cloth", lambda x, z: front(form, x, z), 4, 2)


def ninja_arm(s):
    suit_arm(s, NIGHT, .33, False)
    drape([(s * 1.2, 0, 3.3, .43, .42, .03), (s * 1.12, 0, 3.55, .4, .4, .02), (s * 1.0, 0, 3.82, .3, .34, 0), (s * .9, 0, 3.94, .14, .16, 0)], "mattL:cloth", 16, (3, 5), 0, 2, "ink:cloth")


def ninja_fore(s):
    form = P([(s * 1.3, 0, 2.8), (s * 1.36, -.03, 2.0)], [.29, .27], .1)
    shape(form, "tarp:cloth", 110, fine=44)
    for k, (z, t) in enumerate(((2.66, .2), (2.42, -.2), (2.18, .16))):
        wrap(form, (s * (1.3 + (2.8 - z) * .08), -.01, z), (s * t, 0, 1), .25, k, 11, far=1.2)
    lathe([(.24, 0), (.29, .02), (.28, .22), (.23, .24)], NIGHT, (s * 1.37, -.05, 1.76), n=14)
    hand(s, (s * 1.38, -.08, 1.6), "skin:skin", 1.05, None, 3, 240, ((s * 1.37, -.04, 1.9), .2))


def ninja_leg(s):
    member([(s * .5, 0, 2.12), (s * .58, -.02, 1.6), (s * .56, 0, 1.25)], [.42, .44, .34], NIGHT, 190, fine=54)


def ninja_shin(s):
    x = s * .57
    form = P([(x, .03, 1.16), (x, .04, .6)], [.29, .25], .1)
    shape(form, "tarp:cloth", 110, fine=44)
    for k, (z, t) in enumerate(((1.06, .15), (.86, -.18), (.68, .15))):
        wrap(form, (x, .03, z), (s * t, 0, 1), .22, k, 11, far=1.2)
    foot = S.join(P([(x, .05, .5), (x, .02, .3)], [.27, .28], .05), B((x - s * .13, -.4, .2), (.16, .44, .21)), B((x + s * .13, -.34, .2), (.2, .46, .21)), k=.06)
    edge = plane((0, 0, .09), (0, 0, 1))
    shape(inter(foot, plane((0, 0, 0), (0, 0, -1)), k=.03), NIGHT, 240, (edge, "tan:rubber"), fine=64)


def fourfold(name, m, r, n, **k):
    return pair(name, *[partial(lambda s, q: furry(s, q, m, r * f, n, **k), q=q) for q, f in (("Arm", 1), ("Fore", .92), ("Leg", .95), ("Shin", .9))])


MODELS = {
    "BeesQueen": bee(True), "BeesOne": bee(False),
    "SharkBody": shark_body, "SharkJaw": shark_jaw, "SharkTail": shark_tail, "SharkTailTip": shark_tip, "SharkFinL": shark_fin(1), "SharkFinR": shark_fin(-1), "SharkHat": shark_hat,
    "SlimeBody": slime_body, "SlimeFace": slime_face, "SlimeBits": slime_bits,
    "GhostBody": ghost_body, "GhostHem": ghost_hem, "GhostArmL": ghost_arm(1), "GhostArmR": ghost_arm(-1),
    "SnakeNeck": snake_neck, "SnakeHead": snake_head, "SnakeJaw": snake_jaw, "SnakeBulge": snake_bulge, **{f"SnakeCoil{i + 1}": coil(i) for i in range(10)},
    "AlienBody": alien_body, "AlienHead": alien_head, "AlienJaw": partial(chin, MINT, (0, -.3, 4.6), (.5, .5, .26)), **pair("Alien", alien_arm, alien_fore, alien_leg, alien_shin),
    "BearBody": bear_body, "BearHead": bear_head, "BearJaw": partial(maw, "tan:velvet", (0, -.7, 4.5), (.48, .62, .34), ((-.26, 1.2), (-.09, .7), (.09, .7), (.26, 1.2))),
    **fourfold("Bear", BEAR, .55, 15, paw=BEARD_, foot=BEARD_, claws="cream:ceramic", size=1.2),
    "YetiBody": yeti_body, "YetiHead": yeti_head, "YetiJaw": yeti_jaw, **fourfold("Yeti", SNOWY, .54, 11, paw=BLUE, foot=BLUE, size=1.25),
    "GorillaBody": gorilla_body, "GorillaHead": gorilla_head, "GorillaJaw": partial(chin, HIDE_, (0, -.56, 4.64), (.5, .56, .26), 150),
    **fourfold("Gorilla", COALF, .56, 13, foot=HIDE_), "GorillaForeL": partial(gorilla_fore, 1), "GorillaForeR": partial(gorilla_fore, -1),
    "WerewolfBody": wolf_body, "WerewolfHead": wolf_head, "WerewolfJaw": partial(maw, "tan:hay", (0, -.8, 4.58), (.33, .68, .26), ((-.22, 1), (-.08, .7), (.08, .7), (.22, 1))),
    **pair("Werewolf", wolf_arm, lambda s: furry(s, "Fore", WOLF, .34, 16, paw=WOLF, claws="ink:plastic", size=1.1), wolf_leg, wolf_shin),
    "ZombieBody": zombie_body, "ZombieHead": zombie_head, "ZombieJaw": partial(chin, ROT, (0, -.26, 4.62), (.56, .48, .22), 130), **pair("Zombie", zombie_arm, zombie_fore, zombie_leg, zombie_shin),
    "DevilBody": devil_body, "DevilHead": devil_head, "DevilJaw": devil_jaw, **pair("Devil", suit_arm, devil_fore, suit_leg, devil_shin),
    "WizardBody": wizard_body, "WizardHead": wizard_head, "WizardJaw": wizard_jaw, **pair("Wizard", wizard_arm, wizard_fore, partial(suit_leg, m="ink:cloth", r=.33, pin=False), lambda s: shoe(s, "violet:velvet", "autumn:rubber", curl=1, r=.26, size=1.1, top=1.1)),
    "WitchBody": witch_body, "WitchHead": witch_head, "WitchJaw": witch_jaw, **pair("Witch", witch_arm, witch_fore, witch_leg, witch_shin),
    "MummyBody": mummy_body, "MummyHead": mummy_head, "MummyJaw": partial(chin, "tarp:cloth", (0, -.28, 4.6), (.62, .5, .2), 120), **pair("Mummy", mummy_arm, mummy_fore, mummy_leg, mummy_shin),
    "NinjaBody": ninja_body, "NinjaHead": ninja_head, "NinjaJaw": partial(chin, NIGHT, (0, -.26, 4.68), (.62, .52, .22), 120), **pair("Ninja", ninja_arm, ninja_fore, ninja_leg, ninja_shin),
}

if __name__ == "__main__":
    run({name: piece(build) for name, build in MODELS.items()})
