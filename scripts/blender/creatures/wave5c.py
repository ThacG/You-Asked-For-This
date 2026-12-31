"""The three monsters of Concept_Monsters7_A.png: the crocodile that is a log, Santa with his list and the office rat.

Feet on z 0, front towards -Y, one stud per unit. The joints are in src/run/shared/CrowdArt.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave5c.py [names]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave5 import *  # noqa: F403


class lay:
    """Everything inside lies on a form at p: x across, y along flow, z out of the form. tilt lifts the far end."""
    def __init__(self, form, p, flow, tilt=0, out=0):
        n = normal(form, p)
        d = Vector(flow)
        d = (d - n * d.dot(n)).normalized()
        self.m = Matrix.Translation(Vector(p) + n * out) @ Matrix((d.cross(n), d, n)).transposed().to_4x4() @ Matrix.Rotation(rad(tilt), 4, "X")

    def __enter__(self):
        STACK.append(STACK[-1] @ self.m)

    def __exit__(self, *_):
        STACK.pop()


# ---------------------------------------------------------------- the crocodile

HIDE, UNDER, FANG = "kelp:scales", "bone:skin", "ceramic:skin"
BARKS = ("trunk:bark", "bark:bark", "oldwood:bark", "trunk:bark")
LOG = S.join(S.ball((0, .9, 1.0), (1.85, 3.3, 1.3)), S.rod((0, 2.6, .85), (0, 5.0, .45), 1.0, .32), S.ball((0, -1.6, 1.05), (1.45, 1.1, 1.0)), k=.5)
LOG = inter(LOG, plane((0, 0, .04), (0, 0, -1)), k=.06)
SKULL = S.join(S.ball((0, -2.7, 1.35), (1.62, 1.05, .92)), S.block((0, -4.2, 1.2), (2.1, 2.7, .75), .36), S.ball((0, -5.1, 1.35), (.95, .5, .5)), *[S.ball((s * .72, -2.75, 2.12), (.6, .58, .56)) for s in SIDES],
               *[S.ball((s * .42, -5.15, 1.68), (.26, .3, .2)) for s in SIDES], k=.3)
LIP = lambda p: 1.1 + .02 * p[:, 1]
CROC_EYE = (.72, -3.08, 2.22)


def croc_leg_at(x, y, s, back=False):
    form = S.join(S.ball((s * x, y, .72), (.62, .72, .66)), S.rod((s * (x + .2), y - .1, .5), (s * (x + .35), y - .55, .26), .36, .26), k=.15)
    form = inter(form, plane((0, 0, .02), (0, 0, -1)), k=.03)
    clay(form, (s * x - 1.1, y - 1.2, -.05), (s * x + 1.1, y + 1, 1.6), HIDE, 230, None, (), 56)
    toes((s * (x + .35), y - .6), [(-.3, -.12), (0, -.24), (.3, -.1)], .15, "bone:skin")


def croc_body():
    low = lambda p: p[:, 2] - .52 - .05 * np.sin(p[:, 1] * 3)
    clay(LOG, (-2.2, -2.9, -.05), (2.2, 5.6, 2.5), HIDE, 590, tones((low, UNDER)), [low], 100)
    r = random.Random(8)
    for j in range(10):                                                        # bark in rows like roof tiles, front rows on top
        y = 4.55 - .69 * j
        n = (3, 4, 5, 6, 6, 6, 6, 6, 6, 5)[j]
        for i in range(n):
            a = rad(-72 + 144 * (i + .5 + .25 * (j % 2 - .5)) / n)
            hit = S.touch(LOG, (5 * sin(a), y, .75 + 5 * cos(a)), (-sin(a), 0, -cos(a)), 8)
            if not hit:
                continue
            wide = max(.34, 2.15 * hypot_(hit) * 1.22 / n)
            with lay(LOG, hit, (0, 1, 0), 9, .05):
                w, l = wide * r.uniform(.9, 1.05), r.uniform(.86, 1.04)
                m = "army:moss" if r.random() < .16 else r.choice(BARKS)
                q = r.uniform(-.06, .06)
                plate([(-w / 2, -l / 2), (w / 2, -l / 2), (w * .5, l * .3), (w * .22, l * .5 + q), (-w * .1, l * .38), (-w / 2, l * .5 - q)], .18, m, (0, 0, 0), (0, 0, r.uniform(-4, 4)), .03, 1)
    for s in SIDES:
        croc_leg_at(1.5, 2.6, s, True)
    # the twig that is supposed to convince everybody
    with at((.1, -.2, 0), (0, 0, -42)), at((-.1, .2, 0)):
        cord([(.1, -.2, 2.1), (.06, -.2, 2.55), (.16, -.2, 2.85)], [.16, .13, .12], "trunk:bark", 7), cord([(.1, -.2, 2.62), (-.2, -.2, 2.95), (-.32, -.2, 3.18)], [.12, .11, .1], "trunk:bark", 7)
        lathe([(.1, 0), (0, .02)], "crust:wood", (-.33, -.2, 3.19), (0, -24, 0), n=7)
        cord([(.16, -.2, 2.85), (.32, -.2, 3.0), (.5, -.2, 3.1)], [.09, .05, .03], "trunk:bark", 5)
        ax = Vector((.86, 0, .5)).normalized()
        up = Vector((-.5, 0, .86)).normalized()
        sheet([[Vector((.45, -.2, 3.08)) + ax * t + up * (w * u) + Vector((0, -.1 * abs(u) + .1 * sin(t * 3), 0)) for u in (-1, -.5, 0, .5, 1)] for t, w in ((0, .03), (.18, .2), (.42, .3), (.7, .25), (.92, .12), (1.06, .01))], .05, "leafB:skin")
        cord([Vector((.45, -.2, 3.08)) + ax * t + Vector((0, -.05 + .1 * sin(t * 3), 0)) for t in (0, .3, .6, .95)], .022, "pineL:skin", 4)


def hypot_(p):
    """How far out a place on the log is, for tiles that are as wide as there is room."""
    return math.hypot(p[0] * .95, (p[2] - .7) * 1.1) / 1.45


def croc_head():
    top = S.both(SKULL, lambda p: LIP(p) - p[:, 2], .06)
    under = lambda p: p[:, 2] - LIP(p) - .02
    clay(top, (-1.9, -5.9, .8), (1.9, -1.5, 2.8), HIDE, 1150, tones((under, "darkred:skin")), [under], 110)
    path = []                                                                  # teeth along the lip
    for t in np.linspace(0, 1, 23):
        a = rad(-90 + 180 * t)
        d = (sin(a) * .42, -cos(a))
        hit = S.touch(SKULL, (d[0] * 9, -3.4 + d[1] * 6 if abs(t - .5) < .2 else -3.4 + d[1] * 2.6, 1.12), (-1 if d[0] > 0 else 1, 0, 0) if abs(t - .5) > .2 else (0, 1, 0), 12)
        if hit:
            path.append(Vector(hit))
    lip_ = [Vector((p.x, p.y, 1.1 + .02 * p.y)) for p in path]
    cord(lip_, .085, "army:skin", 5)
    for i, p in enumerate(lip_):
        out = Vector((p.x, p.y + 3.4, 0)).normalized()
        big = .3 if i % 2 else .22
        lathe([(.11, .03), (.12, 0), (.09, -big * .5), (.0, -big)], FANG, tuple(p + out * -.01), (0, 0, 0), n=6, angle=80)
    x, y, z = CROC_EYE
    for s in SIDES:
        orb((s * x, y, z), .5, (-s * .22, -.14), s * 14, .85, None, .6, .36, 12, "yellow:eye")
        cap((s * x, y, z), .5, HIDE, s * 14, .95, -34, 1.1, 12, s * 12)
        cord([(s * .14, -3.56, 2.42), (s * .42, -3.5, 2.7), (s * .82, -3.3, 2.88), (s * 1.24, -2.92, 2.76), (s * 1.3, -2.5, 2.4)], [.09, .16, .18, .15, .08], "kelp:scales", 6, 2)
        ball((s * .4, -5.4, 1.73), (.09, .07, .06), "coonD:skin", n=7)
        for a, h, q in ((58, 8, .15), (80, 22, .12), (70, -6, .1)):
            spot(SKULL, (0, -2.7, 1.35), s * a, h, q, "army:scales", .1, .02, 8)
    for i, (px, py) in enumerate([(0, -3.9), (.45, -4.4), (-.4, -4.3), (.1, -4.75), (-.7, -3.75), (.72, -3.85)]):
        hit = S.touch(SKULL, (px, py, 5), (0, 0, -1), 8)
        ball(hit, (.14, .16, .07), ("army:scales", "kelp:scales")[i % 2], n=7)


def croc_jaw():
    form = S.join(S.ball((0, -2.8, .68), (1.78, 1.12, .78)), S.block((0, -4.1, .66), (2.3, 2.7, .95), .4), S.ball((0, -4.95, .66), (1.06, .58, .5)), k=.3)
    form = inter(form, plane((0, 0, .06), (0, 0, -1)), k=.04)
    form = S.both(form, lambda p: p[:, 2] - LIP(p) + .06, .05)
    bowl = lambda p: .98 + .02 * p[:, 1] - p[:, 2]
    clay(form, (-1.9, -5.8, -.05), (1.9, -1.6, 1.2), UNDER, 520, tones((bowl, "darkred:skin")), [bowl], 90)
    ball((0, -4.0, 1.0), (.62, 1.1, .13), "pink:skin", n=12)
    for s in SIDES:
        for i in range(5):
            y = -3.0 - .5 * i
            hit = S.touch(form, (s * 5, y, .75), (-s, 0, 0), 8)
            if hit:
                lathe([(.1, 0), (.1, .05), (.0, .24)], FANG, (hit[0] - s * .24, y, .95), n=5, angle=80)
        for y in (-3.2, -4.0, -4.7):                                           # folds under the chin
            pts = [S.touch(form, (s * 5, y, z), (-s, 0, 0), 8) for z in (.6, .42, .24)]
            cord([p for p in pts if p], [.012, .022, .012], "sandstone:skin", 4)


# ---------------------------------------------------------------- Santa

RED, WOOLLY, BELT, MITT, STAFF, GOLD = "hullred:velvet", "cream:fur", "coonD:leather", "trunkD:leather", "shell:skin", "brass:metal"
GREAT = [(.98, 1.95, 1.62), (1.2, 2.06, 1.72), (1.9, 2.08, 1.72), (2.6, 2.02, 1.64), (3.2, 1.86, 1.5), (3.7, 1.56, 1.26), (4.05, 1.15, .95)]


def girth(z):
    zs, w, d = zip(*GREAT)
    return float(np.interp(z, zs, w)), float(np.interp(z, zs, d))


def fleece(path, r, n=8, k=None, bump=.32, seed=0, flat=1.0, closed=True):
    """A roll of lumpy wool along a path, around it n corners."""
    pts = [Vector(p) for p in path]
    m = len(pts)
    bm, rows, rr = bmesh.new(), [], random.Random(seed)
    for i, p in enumerate(pts):
        t = ((pts[(i + 1) % m] - pts[i - 1]) if closed else (pts[min(i + 1, m - 1)] - pts[max(i - 1, 0)])).normalized()
        x = t.cross(Vector((0, 0, 1)))
        x = (x if x.length > .1 else t.cross(Vector((0, 1, 0)))).normalized()
        y = t.cross(x)
        w = r[i] if isinstance(r, (list, tuple)) else r
        rows.append([bm.verts.new(p + (x * cos(a) * flat + y * sin(a)) * w * (1 + bump * (((i + j) % 2) - .5) * rr.uniform(.6, 1.3))) for j, a in enumerate(2 * pi * j / n for j in range(n))])
    for i in range(m if closed else m - 1):
        for j in range(n):
            bm.faces.new((rows[i][j], rows[i][(j + 1) % n], rows[(i + 1) % m][(j + 1) % n], rows[(i + 1) % m][j]))
    if not closed:
        bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, WOOLLY, 85)


def hoop_at(z, n, more=0, c=(0, 0), k=1.0):
    w, d = girth(z)
    return [(c[0] + (w * k + more) * sin(a), c[1] - (d * k + more) * cos(a), z) for a in np.linspace(0, 2 * pi, n + 1)[:-1]]


SACK = S.join(S.ball((-1.45, 2.0, 2.4), (1.3, 1.1, 1.3)), S.rod((-1.35, 1.8, 3.3), (-1.2, 1.4, 4.0), .8, .34), k=.35)


def santa_body():
    skin([(0, 0, z, w, d) for z, w, d in GREAT], RED, n=24, angle=60)
    fleece([(x, y, 1.12) for x, y, _ in hoop_at(1.2, 26, .02)], .27, 7, seed=1)
    for z0, z1 in ((1.35, 2.18), (2.72, 3.5)):                                 # the trim down the front
        fleece([(0, -girth(z)[1] + .02, z) for z in np.linspace(z0, z1, 5)], .27, 8, seed=3, closed=False, bump=.2)
    fleece([(1.3 * sin(a), .05 - 1.08 * cos(a), 4.0 - .16 * cos(a)) for a in np.linspace(0, 2 * pi, 19)[:-1]], .3, 7, seed=5)      # the collar
    w, d = girth(2.45)
    sheet([[((w + .04) * sin(a), -(d + .04) * cos(a), z) for a in np.linspace(0, 2 * pi, 25)] for z in (2.65, 2.25)], .07, BELT)
    y = -d - .11
    sweep([(-.36, y, 2.17), (.36, y, 2.17), (.36, y, 2.73), (-.36, y, 2.73)], .065, GOLD, 6, closed=True, angle=50)
    block((.12, y - .02, 2.45), (.4, .06, .07), GOLD, .02)
    for i in (1, 2):
        a = rad(26 + 12 * i)
        ball(((w + .08) * sin(a), -(d + .08) * cos(a), 2.45), .035, "ink", n=5)
    # the list on its ring
    a = rad(-36)
    c = Vector(((w + .16) * sin(a), -(d + .16) * cos(a), 2.42))
    with at(tuple(c), (0, 0, -30)):
        torus((0, 0, .1), .15, .035, GOLD, UPRIGHT, 12, 5)
        grid = [[(u * .33, -.1 - .08 * sin(t * 4), -.02 - 1.45 * t) for u in (-1, 0, 1)] for t in (0, .2, .4, .6, .8, .93, 1)]
        grid[-1] = [(x, yy - .1, z + .03) for x, yy, z in grid[-1]]
        sheet(grid, .035, "paper:paper")
        for i in range(6):
            z = -.24 - .2 * i
            yy = -.135 - .08 * sin((-z - .02) / 1.45 * 4)
            sweep([(-.24, yy, z), (-.12, yy, z), (-.12, yy, z + .12), (-.24, yy, z + .12)], .013, "coonD:paint", 3, closed=True)
            block((.08, yy, z + .05), (.26 - .05 * (i % 3), .012, .022), "coonD:paint", 0)
    # the sack over his right shoulder
    clay(SACK, (-3.0, .5, .9), (.3, 3.5, 4.6), "woodM:sack", 420, None, (), 70)
    P_ = [(-1.15, 1.5, 3.9), (-1.2, .7, 4.42), (-1.15, -.1, 4.42), (-1.05, -.85, 3.95), (-1.0, -1.32, 3.42)]
    cord(P_, [.42, .4, .34, .25, .17], "woodM:sack", 9, 2)
    cord([(-1.0, -1.36, 3.05), (-1.0, -1.38, 2.8), (-1.03, -1.36, 2.62)], [.1, .16, .2], "woodM:sack", 7)
    for a, h, q, m in ((150, -8, .42, "trunkD:sack"), (205, -14, .36, "trunk:sack"), (262, -4, .4, "trunkD:sack")):
        hit, d_ = around_at(SACK, (-1.45, 2.0, 2.4), a, h)
        spot(SACK, (-1.45, 2.0, 2.4), a, h, q, m, .08, .05, 9)
        for i in range(6):
            qq = 2 * pi * i / 6
            up = normal(SACK, hit)
            side = up.cross(Vector((0, 0, 1))).normalized()
            top = side.cross(up)
            v = side * cos(qq) + top * sin(qq)
            on = S.touch(SACK, tuple(Vector(hit) + v * q + up * .6), tuple(-up), 1.5)
            if on:
                on = Vector(on) + up * .04
                cord([on - v * .11, on + up * .035, on + v * .11], .026, "straw:cloth", 4)


def santa_head():
    c = (0, -.32, 4.62)
    face = S.join(S.ball(c, (.9, .8, .72)), *[S.ball((s * .5, -.85, 4.42), (.36, .3, .26)) for s in SIDES], k=.2)
    clay(face, (-1.2, -1.5, 3.8), (1.2, .7, 5.5), "coral2:skin", 330, None, (), 60)
    ball((0, -1.28, 4.62), (.27, .24, .22), "coral2:skin", n=11), ball((0, -1.42, 4.6), (.17, .13, .14), "sandstone:skin", n=9)
    for s in SIDES:
        orb((s * .33, -1.02, 4.88), .22, (-s * .3, -.05), s * 8, .7, "trunk:eye", .6, .42, 10)
        ring_ = [(s * (.36 + .29 * cos(a)), -1.24 + .1 * max(0, cos(a)) ** 2, 4.86 + .25 * sin(a)) for a in np.linspace(0, 2 * pi, 14)[:-1]]
        sweep(ring_, .03, "trunkD:metal", 4, closed=True)
        cord([(s * .65, -1.14, 4.9), (s * .88, -.7, 4.92), (s * .95, -.2, 4.88)], .03, "trunkD:metal", 4)
        cord([(s * .08, -1.18, 5.05), (s * .32, -1.2, 5.22), (s * .62, -1.02, 5.28)], [.06, .11, .04], "cream:skin", 6, 2)
        ball((s * .98, -.18, 4.66), (.16, .2, .26), "coral2:skin", n=9), ball((s * 1.04, -.28, 4.66), (.08, .1, .15), "sandstone:skin", n=7)
        cord([(s * .92, -.42, 4.95), (s * 1.02, -.3, 4.6), (s * .98, -.35, 4.2)], [.12, .2, .16], STAFF, 6)      # sideburns
    cord([(-.08, -1.3, 4.86), (0, -1.33, 4.9), (.08, -1.3, 4.86)], .026, "trunkD:metal", 4)
    ball((0, .0, 4.92), (1.0, .8, .72), "cream:skin", n=12)
    fleece([(1.06 * sin(a), -.25 - .96 * cos(a), 5.56 - .1 * cos(a)) for a in np.linspace(0, 2 * pi, 19)[:-1]], .26, 7, seed=9)
    # the hat, which falls to the back and to his right
    hat = [(0, -.22, 5.52), (-.04, -.18, 5.9), (-.3, .0, 6.2), (-.82, .3, 6.24), (-1.28, .52, 5.96), (-1.52, .62, 5.55)]
    sweep(curve(hat, 2), [float(v) for v in np.interp(np.linspace(0, 1, 11), np.linspace(0, 1, 6), [1.0, .84, .58, .38, .26, .14])], RED, 14, angle=80)
    ball((-1.56, .64, 5.26), .32, GOLD, n=14)
    torus((-1.56, .64, 5.24), .32, .035, GOLD, (0, 0, 0), 14, 4)
    block((-1.56, .64, 4.96), (.34, .09, .07), "ink", 0), block((-1.56, .64, 4.96), (.09, .34, .07), "ink", 0)


def santa_beard():
    """Beard and moustache. They wag when he counts."""
    n, rows = 9, []
    for z, w, y in ((4.42, .95, -1.0), (4.1, 1.08, -1.2), (3.7, 1.12, -1.38), (3.3, 1.05, -1.52), (2.95, .92, -1.58), (2.84, .7, -1.5)):
        rows.append([(w * u, y + .62 * u * u, z - (.1 * (1 - u * u) if z < 3 else 0)) for u in np.linspace(-1, 1, n)])
    sheet(rows, [.3, .42, .46, .4, .28, .06], STAFF)
    for i, u in enumerate(np.linspace(-.86, .86, 9)):                           # locks
        w = 1.08
        cord([(w * u * .85, -1.3 + .55 * u * u, 4.25), (w * u, -1.57 + .6 * u * u, 3.75), (w * u * .97, -1.74 + .6 * u * u, 3.25), (w * u * .82, -1.7 + .55 * u * u, 2.78 + .12 * abs(u))], [.12, .22, .2, .07], ("shell:skin", "cream:skin")[i % 2], 6)
    for s in SIDES:
        cord([(s * .02, -1.5, 4.42), (s * .35, -1.6, 4.36), (s * .75, -1.4, 4.3), (s * 1.05, -1.12, 4.42), (s * 1.16, -.98, 4.62)], [.13, .2, .17, .1, .02], "cream:skin", 7, 2)


def santa_arm(s):
    form = P([(s * 1.3, .05, 3.6), (s * 1.78, 0, 3.3), (s * 2.05, -.1, 2.85)], [.5, .55, .48], .25)
    clay(form, (s * 1.7 - 1.1, -.9, 2.1), (s * 1.7 + 1.1, .8, 4.3), RED, 170, None, (), 50)


def santa_fore(s):
    e = Vector((s * 2.05, -.1, 2.88))
    w = Vector((1.72, -1.35, 2.85)) if s > 0 else Vector((-1.32, -1.36, 3.08))
    clay(P([tuple(e), tuple(e.lerp(w, .55)), tuple(e.lerp(w, .8))], [.48, .44, .38], .15), (s * 1.8 - 1.05, -1.7, 2.1), (s * 1.8 + 1.05, .6, 3.8), RED, 130, None, (), 46)
    way = (w - e).normalized()
    with toward(e.lerp(w, .8), way):
        fleece([(.36 * sin(a), .36 * cos(a), .02) for a in np.linspace(0, 2 * pi, 12)[:-1]], .2, 6, seed=20 + s)
    if s > 0:
        fist(w + way * .16, (0, 0, 24), 1, MITT, .34)
        with at((1.3, -1.86, 3.1), (-14, 8, 10)):                               # the clipboard
            block((0, 0, 0), (1.15, .1, 1.5), "trunk:wood", .04)
            block((0, .075, -.04), (1.0, .04, 1.3), "paper:paper", 0)
            block((0, -.09, .68), (.5, .1, .16), "steel:metal", .03), cyl((0, -.09, .8), .13, .06, "steel:metal", UPRIGHT, .01, 10)
    else:
        fist(w + way * .12, (-10, 0, -10), -1, MITT, .36)


def santa_leg(s):
    x = s * .98
    skin([(x, 0, z, r, r) for z, r in ((.8, .5), (1.1, .56), (1.5, .55))], RED, n=11, angle=60)
    skin([(x, .05, z, r, r) for z, r in ((.45, .5), (.8, .54), (.92, .58), (.98, .52))], BELT, n=13, angle=50)
    with at((x, -.22, 0), (0, 0, s * 10)):
        skin([(0, 0, z, w, d) for z, w, d in ((0, .58, .86), (.05, .62, .9), (.14, .61, .89), (.17, .56, .84))], "coonD:rubber", n=14, angle=50)
        form = S.join(B((0, -.2, .34), (.55, .66, .4)), B((0, .24, .42), (.5, .5, .44)), k=.2)
        clay(inter(form, plane((0, 0, .13), (0, 0, -1)), k=.02), (-.8, -1.1, .05), (.8, .95, 1.0), BELT, 170, None, (), 46)


# ---------------------------------------------------------------- the rat, drawn three times as large as it is

GREY, CREAMY, ROSE = "greyrockD:velvet", "tan:velvet", "coral2:skin"
SMALL = ((0, 0, 0), (0, 0, 0), .36)
RAT = S.join(S.ball((0, .05, 1.2), (1.28, 1.05, 1.08)), S.ball((0, .05, 1.95), (.9, .74, .6)), k=.4)
RAT_HEAD = S.join(S.ball((0, .05, 2.78), (.98, .82, .72)), S.ball((0, -.45, 2.5), (1.02, .64, .52)), S.rod((0, -.5, 2.82), (0, -1.15, 2.86), .5, .26), k=.25)


def rat_body():
    with at(*SMALL):
        belly = lambda p: np.hypot(p[:, 0] / .8, (p[:, 2] - 1.2) / 1.15) - 1 + 2 * (p[:, 1] > 0)
        clay(RAT, (-1.3, -1.2, 0), (1.3, 1.3, 2.7), GREY, 420, tones((belly, CREAMY)), [belly], 64)
        for s in SIDES:                                                         # hands on its hips
            clay(P([(s * .85, 0, 2.05), (s * 1.62, .1, 1.76), (s * 1.24, -.42, 1.36)], [.28, .27, .21], .12), (s * 1.1 - .75, -.9, .9), (s * 1.1 + .75, .6, 2.5), GREY, 90, None, (), 40)
            ball((s * 1.18, -.52, 1.22), (.2, .22, .22), ROSE, (0, 0, s * 20), 7)
        tail = [(-.05, .7, .5), (-.35, 1.0, .3), (-.95, 1.25, .16), (-1.7, 1.1, .3), (-2.05, .95, .85), (-1.8, .9, 1.35), (-1.42, .9, 1.25), (-1.5, .9, 1.0)]
        cord(tail, [.2, .2, .19, .17, .15, .13, .1, .05], ROSE, 6, 2)
        strap = [(s * x, y, z) for s, x, y, z in ((-1, .72, -.3, 2.28), (-1, .42, -.78, 1.98), (-1, .06, -.98, 1.7), (1, .06, -.98, 1.7), (1, .42, -.78, 1.98), (1, .72, -.3, 2.28), (1, .86, .2, 2.4), (1, .5, .8, 2.42), (-1, .5, .8, 2.42), (-1, .86, .2, 2.4))]
        sweep(strap, 1, "royal:cloth", section=[(-.03, -.06), (.03, -.06), (.03, .06), (-.03, .06)], closed=True)
        block((0, -1.06, 1.36), (.78, .07, .54), "steel:plastic", 0, (8, 0, 0)), block((0, -1.1, 1.36), (.62, .05, .38), "paper:paper", 0, (8, 0, 0))
        block((0, -1.03, 1.68), (.13, .08, .16), "steel:metal", 0)


def rat_head():
    with at(*SMALL):
        chin = lambda p: p[:, 2] - 2.5 + .25 * p[:, 0] ** 2 + .1 * p[:, 1]
        clay(RAT_HEAD, (-1.2, -1.6, 1.8), (1.2, 1.1, 3.7), GREY, 420, tones((chin, CREAMY)), [chin], 64)
        y = partial(front, RAT_HEAD)
        ball((0, -1.4, 2.9), (.22, .2, .2), ROSE, n=8)
        grin_ = [(x, (y(x, 2.44 + .3 * x * x) or -.6) - .02, 2.44 + .3 * x * x) for x in np.linspace(-.72, .72, 9)]
        cord(grin_, .035, "coonD:skin", 4)
        for s in SIDES:
            block((s * .1, y(0, 2.5) + .13, 2.33), (.18, .16, .42), "snow:ceramic", 0, (14, 0, 0))
        for s in SIDES:
            orb((s * .34, -.62, 3.22), .28, (.42, .06), s * 12, .8, None, .5, .38, 9, "cream:eye")
            cord([(s * .05, -.84, 3.33 + .03 * s), (s * .32, -.78, 3.47 + .04 * s), (s * .6, -.54, 3.44 + .06 * s)], [.05, .09, .04], "coonD:cloth", 4)
            with at((s * 1.12, .22, 3.52), (0, s * 24, s * 14)):
                lathe([(0, -.2), (.5, -.12), (.64, .0), (.6, .1), (.44, .05), (0, -.02)], [GREY, GREY, GREY, ROSE, ROSE], rot=UPRIGHT, n=14, angle=70)
            for q in (0, 1, 2):
                cord([(s * .3, -1.12, 2.72 - .06 * q), (s * 1.0, -1.1, 2.84 - .2 * q)], .014, "snow:cloth", 3)
        for x, a in ((-.06, -14), (.04, 6), (.1, 22)):
            tuft((x, .0, 3.4), (0, a, 0), .32, .07, "coonD:fur", .2, 3)


def rat_leg(s):
    with at(*SMALL):
        ball((s * .55, .1, .45), (.42, .5, .36), GREY, n=9)
        with at((s * .62, -.35, .1), (0, 0, s * 14)):
            ball((0, .1, .02), (.3, .5, .13), ROSE, n=9)
            for x in (-.18, 0, .18):
                ball((x, -.36, .0), (.11, .2, .1), ROSE, n=6)


MODELS_C = {
    "Crocodile_Body": croc_body, "Crocodile_Head": croc_head, "Crocodile_Jaw": croc_jaw,
    "Santa_Body": santa_body, "Santa_Head": santa_head, "Santa_Jaw": santa_beard,
    "Rat_Body": rat_body, "Rat_Head": rat_head,
}
for s_, k_ in ((1, "L"), (-1, "R")):
    MODELS_C.update({f"Crocodile_Leg{k_}": partial(croc_leg_at, 1.4, -1.25, s_), f"Santa_Arm{k_}": partial(santa_arm, s_), f"Santa_Fore{k_}": partial(santa_fore, s_), f"Santa_Leg{k_}": partial(santa_leg, s_), f"Rat_Leg{k_}": partial(rat_leg, s_)})


if __name__ == "__main__":
    build(MODELS_C)
