"""What is caught and what is used in wave seven, after Concept_Targets6_A.png: the trophy, the turtle, the treasure map, the chest and the robot dog,
and the podium, the bell, the flag, the heap of earth, the horn, the receiver and the snowball.

Feet on z 0, front towards -Y, one stud per unit, L is +X. Joints: src/run/shared/PetArt.luau. The cloth of the flag hangs on the pole at x 0, the horn turns
around x 0, y 0. The heap is called TreasureMound, because the desert already has a DigMound.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave7c.py [names]
"""
import os
import sys

import bmesh

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403
from wave7a import moss_on, overgrown, look_in  # noqa: E402,F401
from wave5b import arm, boot, crack  # noqa: E402
from party import emit, mesh  # noqa: E402

GOLD = "bus:alloy"


def shoe(s):
    """boot() with its shaft closed."""
    boot(s)
    ball((s * .42, .03, .57), (.2, .2, .05), "trunkD:leather", n=9)


def hand(s, x, z):
    """arm() with its cuff closed."""
    arm(s, x, z)
    ball((s * (x + .36), -.13, z - .86), (.17, .17, .04), "snow:cloth", (-8, 0, 0), n=8)


def fan(pts, m, c=None):
    """A flat shape from its outline, left around as seen from the front."""
    c = Vector(c) if c else sum((Vector(p) for p in pts), Vector()) / len(pts)
    mesh([(c, pts[i], pts[(i + 1) % len(pts)]) for i in range(len(pts))], m)


# ---------------------------------------------------------------- the trophy

CUP = [(.3, 1.52), (.34, 1.66), (.72, 1.86), (1.0, 2.26), (1.1, 2.8), (1.12, 3.62)]


def trophy():
    lathe([(0, 1.0), (.6, 1.0), (.86, 1.02), (.86, 1.1)], "drawers:wood", n=22, inside=False)
    lathe([(.0, .84), (.84, .84)][::-1], "drawers:wood", n=22, inside=True), lathe([(.84, .84), (.88, .88), (.88, 1.06), (.84, 1.12), (.6, 1.12)], "drawers:wood", n=22, angle=40)
    lathe([(.72, 1.1), (.74, 1.16), (.68, 1.24), (.44, 1.3), (.31, 1.42), *CUP, (1.18, 3.66), (1.2, 3.76), (1.16, 3.86), (1.06, 3.88), (1.0, 3.8), (.98, 3.0), (.8, 2.3), (.4, 2.0), (0, 1.95)], GOLD, n=26, angle=38)
    form = lambda p: np.hypot(p[:, 0], p[:, 1]) - np.interp(p[:, 2], [z for _, z in CUP], [r for r, _ in CUP])
    for a, h, q in ((-38, 2, .14), (-30, 36, .1), (34, 40, .13), (62, -6, .09), (150, 10, .15), (200, 34, .12), (100, 30, .1)):
        spot(form, (0, 0, 2.6), a, h, q, "hideD:rust", .22, .012, 8)


def trophy_face():
    y = lambda x, z: -(float(np.interp(z, [q for _, q in CUP], [r for r, _ in CUP])) ** 2 - x * x) ** .5
    for s in SIDES:
        with at((s * .33, y(.33, 2.86) + .01, 2.86), (-4, 0, s * 17)):
            ball((0, 0, 0), (.1, .05, .2), "ink:eye", n=12), ball((-.03, -.045, .08), (.03, .02, .045), "snow:eye", n=6)
    pts = [(.2 * sin(rad(a)), 2.6 - .17 * cos(rad(a)) + .05) for a in (-78, -45, 0, 45, 78)]
    cord([(x, y(x, z) - .012, z) for x, z in pts], [.03, .042, .045, .042, .03], "ink:rubber", 6)


def trophy_ear(s):
    cord([(s * 1.02, 0, 3.3), (s * 1.3, 0, 3.52), (s * 1.66, 0, 3.5), (s * 1.9, 0, 3.12), (s * 1.84, 0, 2.6), (s * 1.5, 0, 2.18), (s * 1.12, 0, 2.02), (s * .9, -.02, 2.06)], [.14, .19, .2, .2, .19, .17, .15, .12], GOLD, 9, 2)
    ball((s * 1.12, 0, 1.94), .15, GOLD, n=9), ball((s * 1.04, 0, 3.28), .19, GOLD, n=9)


def trophy_leg(s):
    hose([(s * .36, 0, 1.0), (s * .42, 0, .72), (s * .46, -.02, .3)], [.19, .2, .23], [GOLD], None, 8, ends=(.3, 0), angle=40)
    box((s * .48, -.14, .13), (.46, .74, .26), GOLD, .09, (0, 0, s * 8), 1), box((s * .48, -.02, .3), (.4, .42, .16), GOLD, .06, (0, 0, s * 8), 1)


# ---------------------------------------------------------------- the turtle, very old and very wise

SKIN_, SPOTS, PLATE, RIM = "turtle:skin", "turtleD:skin", "oldwood:crag", "driftw:crag"
DOME = S.both(B((0, .28, 1.22), (1.62, 1.95, 1.42)), lambda p: -(p[:, 2] - 1.12), .05)
T_EYE = (.3, -2.94, 2.12)
TUH = S.join(B((0, -2.4, 1.98), (.66, .68, .62)), B((0, -2.78, 1.78), (.5, .5, .36)), k=.2)


def turtle_body():
    c = (0, .28, 1.2)
    hollow = R((0, -2.6, 1.42), (0, -1.1, 1.5), .68, .6)
    shell = S.cut(DOME, hollow, k=.05)
    n = 9                                                                      # plates, with the dark shell between them
    for i in range(n):
        a = 360 * (i + .5) / n + 20
        d = (a + 180) % 360 - 180
        low = 5 if abs(d) > 45 else 26
        k = 360 / n / 2 - 1.8
        lay(DOME, c, [(a - k, low), (a, low), (a + k, low), (a + k, 30), (a + k * .8, 47), (a, 50), (a - k * .8, 47), (a - k, 30)], PLATE, .06, .6)
    for i in range(5):
        a = 72 * i + 30
        lay(DOME, c, [(a - 32, 55), (a, 53), (a + 32, 55), (a + 30, 75), (a - 30, 75)], PLATE, .06, .6)
    overgrown(shell, "trunkD:crag", 1050, [(*look_in(a, h, 5, c), q) for a, h, q in ((-50, 52, .36), (-70, 38, .32), (-95, 50, .34), (-38, 66, .3), (40, 56, .3), (70, 44, .3), (110, 52, .36), (150, 44, .34), (-140, 46, .34), (180, 30, .3), (-82, 16, .26), (100, 20, .28))], 4, (lambda p: np.maximum(hollow(p) - .03, DOME(p) + .1), "ink:skin"), grow=DOME, fine=90)
    n = 22                                                                     # the rim, plate by plate
    for i in range(n):
        a = 2 * pi * (i + .5) / n
        if abs((a + pi) % (2 * pi) - pi) < .32:
            continue
        with at((1.68 * sin(a), .28 - 2.0 * cos(a), 1.13), (0, 0, math.degrees(math.atan2(1.68 * 1.0 * sin(a), 2.0 * cos(a) * .7)))):
            box((0, .08, 0), (.5, .44, .22), RIM, .05, (14, 0, 0), 1)
    belly = S.both(B((0, .25, 1.12), (1.48, 1.8, .52)), lambda p: p[:, 2] - 1.12, .04)
    mass(belly, "hull:skin", 180, fine=50)
    hose([(0, -1.15, 1.35), (0, -1.75, 1.52)], [.5, .48], [SKIN_], None, 10, ends=(.4, .5))
    # a belt for the lamp on his back
    row = lambda w: [Vector(S.touch(DOME, tuple(Vector((6 * sin(rad(a)), w, 1.15 + 6 * cos(rad(a))))), (-sin(rad(a)), 0, -cos(rad(a))), 9)) for a in range(-88, 89, 22)]
    L_, M_ = row(.02), row(.36)
    out = lambda p: p + normal(DOME, p) * .07
    sheet([[out(a), out(b)] for a, b in zip(L_, M_)], .08, "drawers:leather")
    p = (L_[2] + M_[2]) / 2
    with toward(p + normal(DOME, p) * .1, normal(DOME, p)):
        for x, y, w, h in ((0, .2, .5, .09), (0, -.2, .5, .09), (.21, 0, .09, .46), (-.21, 0, .09, .46)):
            block((x, y, .03), (w, h, .09), "steel:metal", .02)
        block((0, 0, .05), (.08, .36, .06), "steel:metal", 0)
    lathe([(0, 2.56), (.5, 2.56), (.53, 2.6), (.53, 2.7), (.48, 2.74), (0, 2.74)], "drawers:wood", (0, .25, 0), n=16, angle=40)
    knee, top = Vector((-.28, .32, 3.1)), Vector((.06, -.05, 3.66))
    for s in SIDES:
        cord([(s * .06, .25, 2.76), tuple(knee + Vector((s * .06, 0, 0)))], .045, "gunmetal:metal", 5), cord([tuple(knee + Vector((s * .06, 0, 0))), tuple(top + Vector((s * .06, 0, 0)))], .045, "gunmetal:metal", 5)
    lathe([(.14, 2.72), (.12, 2.86), (0, 2.88)], "gunmetal:metal", (0, .25, 0), n=10)
    for q in (knee, top):
        lathe([(0, -.12), (.1, -.12), (.1, .12), (0, .12)], "gunmetal:metal", tuple(q), (0, 90, 0), n=8)
    with toward(top + Vector((.04, -.06, .04)), (.28, -.62, -.72)):
        lathe([(0, -.14), (.13, -.13), (.15, .1), (.24, .16), (.38, .36), (.44, .58), (.46, .62)], ["gunmetal:metal"] * 3 + ["bus:paint"] * 3, n=16, angle=50)
        lathe([(.46, .62), (.33, .36), (.16, .2), (0, .18)][::-1], "cream:paint", n=16, inside=True), ball((0, 0, .36), (.17, .17, .2), "g_warm", n=9)
    for a, h, q in ((-70, 62, 1), (118, 40, .7)):
        hit = Vector(around_at(DOME, c, a, h)[0])
        cord([hit, hit + Vector((0, 0, .36 * q))], .03, "fern:leaf", 4)
        for i in range(3):
            tuft(tuple(hit + Vector((0, 0, .32 * q))), (58, 0, 120 * i + 40), .42 * q, .12, "fern:leaf", .3, 4, .3)


def turtle_head():
    mass(TUH, SKIN_, 420, fine=60)
    y = partial(front, TUH)
    pts = [around_at(TUH, (0, -2.5, 1.9), a, h)[0] for a, h in ((-62, 0), (-46, -18), (-22, -27), (0, -29), (22, -27), (46, -18), (62, 0))]
    cord([Vector(p) for p in pts], [.02, .035, .035, .035, .035, .035, .02], "trollD:skin", 5)
    for s in SIDES:
        ball((s * .1, y(.1, 1.96) + .01, 1.96), (.03, .02, .035), "ink:rubber", n=5)
        ex, ey, ez = s * T_EYE[0], T_EYE[1] + .08, T_EYE[2]
        orb((ex, ey, ez), .22, (.05, -.02), s * 14, .7, "trunk:eye", .6, .42, 10)
        with toward((ex + s * .02, ey - .2, ez - .01), (s * .3, -1, .04)):
            torus((0, 0, 0), .29, .035, "trunk:metal", n=16, k=5)
        cord([(ex + s * .3, ey - .12, ez + .04), (s * .68, -2.42, 2.16), (s * .68, -2.15, 2.1)], .028, "trunk:metal", 4)
        # brows like two clouds
        form = S.path([(s * .14, -2.9, 2.44), (s * .36, -2.88, 2.54), (s * .62, -2.66, 2.46), (s * .78, -2.5, 2.32)], [.08, .13, .12, .04], .05)
        mass(S.rough(form, .03, .12, 3), "snow:fur", 130, fine=40)
        for a, h, q in ((84, -4, .12), (96, 12, .09), (78, 14, .07), (102, -12, .07)):
            spot(TUH, (0, -2.4, 1.95), s * a, h, q, SPOTS, .2, .015, 7)
    cord([(-.05, -3.2, 2.13), (0, -3.24, 2.16), (.05, -3.2, 2.13)], .03, "trunk:metal", 4)
    for i, (x, z, l, w) in enumerate(((-.3, 1.58, .34, .1), (-.16, 1.5, .5, .13), (0, 1.48, .62, .15), (.16, 1.5, .5, .13), (.3, 1.58, .34, .1))):
        yy = -2.86 - .12 * (1 - abs(x) * 2)
        cord([(x, yy, z + .08), (x * 1.05, yy - .12, z - l * .5), (x * .7, yy - .02, z - l)], [w, w * .95, .02], "snow:fur", 6, 2)


def turtle_lids():
    for s in SIDES:
        c = (s * T_EYE[0], T_EYE[1] + .08, T_EYE[2])
        cap(c, .22, SKIN_, s * 14, .78, 58, 1.1, 11)
        with at(c, (0, 0, s * 14)):
            cord([(.2 * sin(rad(a)) * 1.02, -.2 - .01 * cos(rad(a)), -.06 + .12 * cos(rad(a))) for a in (-80, -40, 0, 40, 80)], [.015, .03, .034, .03, .015], "ink:rubber", 5)


def turtle_tail():
    cord([(0, 1.8, 1.16), (0, 2.25, 1.06), (.06, 2.62, .98), (.12, 2.84, 1.02)], [.27, .2, .1, .02], SKIN_, 8, 2)


def turtle_paw(s, y):
    w = -1 if y < 0 else 1
    form = S.join(P([(s * 1.02, y - w * .12, 1.12), (s * 1.22, y + w * .05, .75), (s * 1.3, y + w * .1, .34)], [.4, .42, .42], .15), B((s * 1.3, y + w * .1 - .04, .2), (.5, .52, .26)), k=.12)
    mass(inter(form, plane((0, 0, .02), (0, 0, -1)), k=.03), SKIN_, 260, fine=46)
    for a in (-44, -15, 15, 44):
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        ball(tuple(Vector((s * 1.3, y + w * .1 - .04, .14)) + d * .47), (.13, .1, .14), "hull:skin", (0, 0, a), n=6)
    for a, h, q in ((62, 24, .11), (82, 8, .08), (52, 2, .07), (100, 26, .08)):
        spot(form, (s * 1.24, y, .6), s * a, h, q, SPOTS, .2, .015, 7)


# ---------------------------------------------------------------- the treasure map

MW, MZ0, MZ1, MY = 1.02, .78, 2.72, -.14
MAP_EYE = (.29, -.34, 2.18)


def map_body():
    for i in range(4):
        x = -MW + 2 * MW * (i + .5) / 4
        block((x, 0, (MZ0 + MZ1) / 2), (2 * MW / 4 + .005, .22, MZ1 - MZ0), "trunk:wood", .045)
    r = random.Random(6)
    w, h, c = .9, .86, 1.7
    ring = []
    for (x0, z0), (x1, z1) in (((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))):
        for i in range(8):
            t = i / 8
            ring.append((w * (x0 + (x1 - x0) * t) + r.uniform(-.045, .045), h * (z0 + (z1 - z0) * t) + r.uniform(-.045, .045)))
    plate(ring, .05, "castle:paper", (0, -.11, c), (90, 0, 0), b=0)
    at_ = lambda x, z, d=0: Vector((x, -.168 - d, c + z))
    line = lambda a, b, w_, m, d=0: (lambda n_: mesh([[at_(a[0] + n_[0], a[1] + n_[1], d), at_(a[0] - n_[0], a[1] - n_[1], d), at_(b[0] - n_[0], b[1] - n_[1], d), at_(b[0] + n_[0], b[1] + n_[1], d)]], m))((lambda q: (-(b[1] - a[1]) / q * w_, (b[0] - a[0]) / q * w_))(math.hypot(b[0] - a[0], b[1] - a[1])))
    hill = lambda x, z, a, b, m, d=0: fan([at_(x - a, z, d), at_(x + a, z, d), at_(x + a * .35, z + b * .8, d), at_(x, z + b, d), at_(x - a * .4, z + b * .7, d)], m)
    hill(.58, -.68, .2, .24, "tarpD:paper"), hill(.36, -.72, .2, .32, "tarpD:paper", .004)
    for x, z, q in ((-.66, .12, .17), (.68, .14, .15), (-.6, -.66, .17)):
        for dx, dz, k in ((-.5, 0, .6), (.5, 0, .6), (0, .35, .72)):
            fan([at_(x + q * (dx + k * sin(a)), z + q * (dz - k * cos(a)), .004 * (dz > 0)) for a in (2 * pi * i / 8 for i in range(8))], "fern:paper" if dz else "pineL:paper")
    trail = [(-.5, -.1), (-.36, -.28), (-.12, -.34), (.1, -.28), (.22, -.12), (.4, -.06), (.56, -.14)]
    for a, b in zip(trail, trail[1:]):
        m = ((a[0] * .25 + b[0] * .75), (a[1] * .25 + b[1] * .75))
        line(a, m, .03, "trunk:paper")
    for s in SIDES:
        line((.68 - s * .12, -.36), (.68 + s * .12, -.1), .05, "red:paper", .006)
    river = [(-.9, -.3), (-.55, -.42), (-.25, -.56), (-.1, -.72), (.1, -.84)]
    for a, b in zip(river, river[1:]):
        line(a, b, .045, "streamw:paper")
    # the clip
    box((0, -.1, 2.7), (.92, .34, .24), "steel:metal", .05, seg=1), block((0, -.1, 2.84), (.56, .2, .14), "steel:metal", .04)
    with at((0, -.1, 2.98), UPRIGHT):
        lathe([(.1, -.07), (.24, -.07), (.26, 0), (.24, .07), (.1, .07), (.1, -.07)], "steel:metal", n=14, angle=50)
    for s in SIDES:
        block((s * (MW - .1), -.02, MZ0 + .08), (.26, .3, .2), "brass:metal", .03)


def map_eyes():
    for s in SIDES:
        orb((s * MAP_EYE[0], MAP_EYE[1] + .13, MAP_EYE[2]), .25, (-s * .1, .05), s * 6, .94, "trunk:eye", .6, .42, 11)
    cord([(-.17, -.19, 1.83), (-.08, -.2, 1.77), (.08, -.2, 1.77), (.17, -.19, 1.83)], [.025, .035, .035, .025], "ink:rubber", 5)


def map_lids():
    for s in SIDES:
        cap((s * MAP_EYE[0], MAP_EYE[1] + .13, MAP_EYE[2]), .25, "tarpD:paper", s * 6, .98, 6, 1.1, 11)


# ---------------------------------------------------------------- the chest under the cross

CW, CD = 1.3, .8
CH_EYE = (.36, -.78, 2.2)


def chest():
    wood_, iron = "drawers:wood", "bus:metal"
    for i in range(3):
        block((0, 0, .9 + .28 * i), (2 * CW - .12, 2 * CD - .1, .285), wood_, .03)
    arc = [(CD * cos(a), 1.62 + CD * 1.2 * sin(a)) for a in (pi * i / 8 for i in range(9))]      # boards of the lid
    for (y0, z0), (y1, z1) in zip(arc, arc[1:]):
        mid = Vector((0, -(y0 + y1) / 2, (z0 + z1) / 2))
        with at(tuple(mid * .97 + Vector((0, 0, 1.62 * .03)) - Vector((0, 0, .0))), (math.degrees(math.atan2(z1 - z0, -(y1 - y0))), 0, 0)):
            block((0, 0, 0), (2 * CW - .12, math.hypot(y1 - y0, z1 - z0) + .03, .14), wood_, .03)
    for s in SIDES:
        plate([(-CD + .08, 1.5), (CD - .08, 1.5)] + [(y * .9, 1.62 + (z - 1.62) * .9) for y, z in arc], .1, wood_, (s * (CW - .1) - .05, 0, 0), (90, 0, 90), b=0)
        rows = [[Vector((s * CW + w, -y * 1.07, 1.62 + (z - 1.62) * 1.07)) for w in (-.24, .07)] for y, z in arc]
        rows = [[Vector((s * CW + w, -CD * 1.07, .74)) for w in (-.24, .07)]] + rows + [[Vector((s * CW + w, CD * 1.07, .74)) for w in (-.24, .07)]]
        if s < 0:
            rows = [[Vector((-p.x, p.y, p.z)) for p in r[::-1]] for r in [[Vector((CW + w, q[0].y, q[0].z)) for w in (-.24, .07)] for q in rows]]
        sheet(rows, .1, iron, None, None, None, 50)
        for i in (1, 3, 5, 7, 9):
            p = (rows[i][0] + rows[i][1]) / 2
            n_ = Vector((0, p.y, max(0, p.z - 1.62))).normalized()
            with toward(p + n_ * .04, n_):
                lathe([(.065, 0), (.045, .04), (0, .05)], "mustard:metal", n=7)
        block((s * (CW + .0), 0, 1.58), (.16, 2 * CD + .12, .18), iron, .03)
        torus((s * (CW + .1), 0, 1.2), .17, .035, "gunmetal:metal", (90, 0, 90), n=10, k=4)
    for y in (-1, 1):
        block((0, y * (CD + .02), 1.56), (2 * CW, .12, .2), iron, .03)
    box((0, -CD - .08, 1.48), (.46, .14, .56), iron, .05, seg=1)
    with at((0, -CD - .155, 1.5), UPRIGHT):
        lathe([(.085, 0), (0, .0)][::-1], "ink:rubber", (0, .05, .002), n=10), plate([(-.035, -.16), (.035, -.16), (.025, .04), (-.025, .04)], .004, "ink:rubber", b=0)
    # earth from where it lay
    r = random.Random(2)
    for x, y, z, q in ((-.9, -.2, 2.52, .2), (-.66, -.12, 2.6, .15), (.95, .3, 2.5, .2), (.72, .36, 2.52, .14), (-1.0, .5, 2.2, .18), (-1.3, -.72, .82, .2), (1.28, -.74, .8, .22), (1.02, -.86, .76, .15), (.2, .86, .82, .2)):
        mass(S.rough(B((x, y, z), (q, q, q * .72)), .03, .14, int(q * 99)), "trunk:soil", 60, fine=16)
    for a in (-24, 6, 32):
        tuft((-.85, -.12, 2.62), (a * .5, a, 0), .5, .06, "fern:leaf", .3, 3)


def chest_eyes():
    for s in SIDES:
        orb((s * CH_EYE[0], CH_EYE[1] + .14, CH_EYE[2]), .3, (-s * .1, -.04), s * 6, .94, "trunk:eye", .6, .42, 12)


def chest_lids():
    for s in SIDES:
        cap((s * CH_EYE[0], CH_EYE[1] + .14, CH_EYE[2]), .3, "drawersD:wood", s * 6, .98, 6, 1.1, 12)


# ---------------------------------------------------------------- the robot dog

CREAM_, MINT_, GREY_ = "hull:paint", "awning:paint", "gunmetal:paint"


def dog_body():
    for y0, y1, m in ((-1.12, -.2, MINT_), (-.22, .62, CREAM_), (.6, 1.42, MINT_)):
        k = .0 if m == CREAM_ else .05
        box((0, (y0 + y1) / 2, 1.62), (1.34 + k, y1 - y0, 1.0 + k), m, .24, seg=2)
    box((0, 1.4, 1.62), (1.0, .18, .7), GREY_, .08, seg=1)
    lathe([(.42, 0), (.45, .1), (.4, .5), (.36, .56)], MINT_, (0, -.95, 1.82), (22, 0, 0), n=14, angle=50)
    with at((0, -1.02, 2.06), (22, 0, 0)):
        lathe([(.44, -.1), (.52, -.07), (.53, .07), (.44, .1)], "drawers:leather", n=18, angle=50)
    ball((0, -1.6, 1.82), (.16, .13, .16), GOLD, n=10), block((0, -1.52, 1.95), (.08, .1, .1), GOLD, 0)
    for s in SIDES:
        for y in (-.85, 1.1):
            lathe([(.3, 0), (.3, .1), (0, .12)], GREY_, (s * .6, y, 1.36), (0, s * 90, 0), n=12)


def dog_head():
    box((0, -1.72, 2.76), (1.66, 1.16, 1.16), CREAM_, .26, seg=2)
    for s in SIDES:
        box((s * .78, -1.6, 2.72), (.2, .72, .66), MINT_, .06, seg=1)
    box((0, -1.25, 2.74), (1.44, .4, .96), MINT_, .12, seg=1)
    box((0, -2.24, 2.86), (1.36, .2, .78), "ink:plastic", .09, seg=1)          # his face is a screen
    for s in SIDES:
        with at((s * .33, -2.345, 2.9), UPRIGHT):
            lathe([(.13, 0), (.11, .015), (0, .02)], "g_cyan", n=12, scale=(1, 1.5, 1))
    box((0, -2.42, 2.36), (1.14, .74, .44), CREAM_, .14, seg=2), box((0, -2.8, 2.47), (.4, .16, .24), "ink:rubber", .06, seg=1)
    cord([(-.3, -2.8, 2.26), (0, -2.81, 2.22), (.3, -2.8, 2.26)], .02, "ink:rubber", 4)
    for s in SIDES:                                                            # ears that turn like aerials
        a, b = Vector((s * .56, -1.6, 3.3)), Vector((s * .78, -1.56, 3.68))
        lathe([(.17, -.05), (.16, .07), (0, .12)], GREY_, tuple(a), n=10), cord([a, b], .065, GREY_, 6), ball(tuple(b), .1, GREY_, n=7)
        box(tuple(b + Vector((s * .16, -.02, .12))), (.62, .22, .34), MINT_, .07, (8, s * -28, s * -12), 1)


def dog_key():
    lathe([(.24, 2.08), (.24, 2.2), (.16, 2.26)], GREY_, (0, 1.16, 0), n=12)
    lathe([(.1, 2.2), (.1, 2.62), (.13, 2.66), (.1, 2.72)], GOLD, (0, 1.16, 0), n=10)
    for s in SIDES:
        with at((s * .34, 1.16, 2.98), UPRIGHT):
            lathe([(.17, -.08), (.34, -.08), (.37, 0), (.34, .08), (.17, .08), (.17, -.08)], GOLD, n=16, angle=45)
    box((0, 1.16, 2.76), (.34, .17, .26), GOLD, .05, seg=1)


def dog_paw(s, y):
    box((s * .8, y, 1.18), (.4, .66, .72), CREAM_, .15, (0, 0, 0), 2)
    lathe([(.17, 0), (.17, .05), (.12, .08), (0, .08)], GREY_, (s * 1.0, y, 1.24), (0, s * 90, 0), n=12, angle=40)
    box((s * .78, y, .68), (.34, .4, .4), MINT_, .07, seg=1)
    box((s * .8, y - .1, .24), (.56, .78, .48), CREAM_, .13, seg=2)
    for k in (-1, 1):
        box((s * .8 + k * .12, y - .47, .15), (.2, .14, .24), GREY_, .05, seg=1)


# ---------------------------------------------------------------- props

def podium():
    """Three ring binders, one for each place."""
    for x, h, m in ((-2.2, 1.55, "marine:leather"), (0, 2.4, "red:leather"), (2.2, 1.2, "pine:leather")):
        w, d = 2.18, 2.4
        box((x, -d / 2 + .11, h / 2), (w, .22, h), m, .09, seg=2), box((x, .0, h - .07), (w, d, .14), m, .05, seg=1)
        box((x, d / 2 - .07, h / 2), (w, .14, h), m, .05, seg=1), box((x, 0, .06), (w, d, .12), m, .04, seg=1)
        for i in range(5):                                                     # paper, a little untidy
            z0, z1 = .1 + (h - .2) * i / 5, .1 + (h - .2) * (i + 1) / 5
            block((x + .02 * (-1) ** i, .02, (z0 + z1) / 2), (w - .14 - .05 * (i % 2), d - .3, z1 - z0 - .012), "cream:paper", 0)
        k = .8 if h > 2 else .5
        block((x - .3, -d / 2 - .01, h * .62 if h > 2 else h * .5), (1.0, .05, k * .8), "cream:paper", .015)
        with at((x + .66, -d / 2, h * .66 if h > 2 else h * .52), UPRIGHT):
            lathe([(.16, .0), (.25, .0), (.25, .05), (.2, .08), (.16, .05)], "steel:metal", n=16, angle=50), lathe([(0, .012), (.17, .012)][::-1], "ink:rubber", n=12)
        for cx in (-1, 1):
            for cz in (.07, h - .07):
                block((x + cx * (w / 2 - .09), -d / 2 + .05, cz), (.22, .18, .2), "steel:metal", .03)


def race_bell():
    lathe([(0, 0), (.64, 0)][::-1], "gunmetal:paint", n=24, inside=True)
    lathe([(.64, 0), (.65, .05), (.61, .13), (.5, .2), (.42, .22)], "gunmetal:paint", n=24, angle=40)
    lathe([(.42, .21), (.55, .22), (.575, .27), (.55, .32), (.51, .34), (.49, .46), (.41, .61), (.27, .71), (.1, .75), (.05, .755)], GOLD, n=24, angle=50)
    lathe([(.07, .72), (.06, .79), (.08, .82), (.16, .84), (.185, .9), (.15, .96), (0, .985)], GOLD, n=14, angle=50)


def race_pole():
    lathe([(0, 0), (1.15, 0)][::-1], "gunmetal:paint", n=22, inside=True)
    n = 20
    at_ = lambda a, t: Vector((sin(a), -cos(a), 0)) * (1.18 - .1 * t) + Vector((0, 0, .1 + .32 * t))
    for m, off in (("bus:paint", 0), ("ink:paint", 1)):
        mesh([(at_(2 * pi * (i + off) / n, 0), at_(2 * pi * (i + 1 + off) / n, 0), at_(2 * pi * (i + 2 + off) / n, 1), at_(2 * pi * (i + 1 + off) / n, 1)) for i in range(0, n, 2)], m, 80)
    lathe([(1.15, 0), (1.2, .03), (1.18, .1)], "gunmetal:paint", n=20), lathe([(1.08, .42), (1.02, .56), (.9, .64), (.36, .7), (.34, .88), (.28, .93), (.15, .94)], "gunmetal:paint", n=20, angle=40)
    for a in (45, 135, 225, 315):
        lathe([(.1, 0), (.08, .05), (0, .06)], "steel:metal", (.7 * sin(rad(a)), -.7 * cos(rad(a)), .66), n=7)
    lathe([(.14, .9), (.14, 6.72)], "gunmetal:metal", n=12)
    for z in (4.5, 6.55):
        lathe([(.14, z - .14), (.21, z - .12), (.21, z + .12), (.14, z + .14)], "steel:metal", n=12)
    ball((0, 0, 6.93), (.28, .28, .25), GOLD, n=14)


def race_cloth():
    nx, nz = 10, 4
    def p(u, v):
        x = .1 + 2.55 * u - (.42 * (1 - abs(2 * v - 1)) if u == 1 else 0)
        return Vector((x, .22 * sin(u * 5.2) * (.3 + u), 4.58 + 1.86 * v + .16 * sin(u * 4.4 + .4) * u))
    sheet([[p(i / nx, j / nz) for i in range(nx + 1)] for j in range(nz + 1)], .05, "bus:cloth", "bus:cloth", "mustard:cloth")
    for side in (-1, 1):                                                       # a star on both sides, lying on the waves
        c, N = (.46, .5), 10
        pts = [(c[0] + (.235 if i % 2 == 0 else .1) * sin(2 * pi * i / N), c[1] + (.34 if i % 2 == 0 else .145) * cos(2 * pi * i / N)) for i in range(N)]

        def lift(u, v):
            n = (p(u + .02, v) - p(u - .02, v)).cross(p(u, v + .02) - p(u, v - .02)).normalized()
            return p(u, v) + n * .09 * side
        faces = []
        for i in range(N):
            a, b = pts[i], pts[(i + 1) % N]
            m = ((a[0] + c[0]) / 2, (a[1] + c[1]) / 2), ((b[0] + c[0]) / 2, (b[1] + c[1]) / 2)
            for f in ((c, m[0], m[1]), (m[0], a, b), (m[0], b, m[1])):
                f = f if side < 0 else f[::-1]
                faces.append([lift(*q) for q in f])
        mesh(faces, "cream:cloth", 80)
    for z in (4.72, 6.3):
        torus((.1, 0, z), .1, .025, "steel:metal", (90, 0, 0), n=10, k=4)


def treasure_mound():
    r, parts_ = random.Random(9), [B((0, 0, -.06), (1.25, 1.2, .28))]
    for i in range(20):
        a, d = i * 2.4, .25 + 1.0 * (i / 20) ** .6
        q = r.uniform(.2, .32)
        parts_.append(B((d * sin(a), d * cos(a), .1 + .16 * (1 - d)), (q, q, q * .75)))
    form = inter(S.rough(S.join(*parts_, k=.07), .025, .16, 2), plane((0, 0, 0), (0, 0, -1)), k=.01)
    mass(form, "oldwood:soil", 1100, lo=(-1.6, -1.6, 0), hi=(1.6, 1.6, .8), fine=90)
    for x, y, q, m in ((-.5, -1.15, .22, "stone:crag"), (.95, -.8, .2, "greyrock:crag"), (-1.2, .1, .15, "stone:crag"), (.5, 1.05, .2, "greyrock:crag")):
        g = random.Random(int(q * 1000))
        shape = inter(*[plane(tuple(Vector((x, y, q * .5)) + n_ * q * g.uniform(.75, 1)), tuple(n_)) for n_ in [Vector((g.gauss(0, 1), g.gauss(0, 1), g.gauss(0, 1))).normalized() for _ in range(14)]], k=.02)
        mass(shape, m, 90, lo=(x - .5, y - .5, 0), hi=(x + .5, y + .5, .7), fine=34)
    for s in SIDES:
        for a in (-28, 0, 26):
            tuft((s * 1.05, .35, .08), (-10, a + s * 8, a), .55 - .1 * abs(a) / 28, .055, "fern:leaf", .25, 3)


def horn_pole():
    lathe([(0, 0), (.5, 0)][::-1], "gunmetal:paint", n=16, inside=True)
    lathe([(.5, 0), (.5, .1), (.42, .16), (.17, .2), (.16, .5), (.12, .54)], "gunmetal:paint", n=16, angle=40)
    for a in (45, 135, 225, 315):
        lathe([(.07, 0), (.05, .04), (0, .05)], "steel:metal", (.36 * sin(rad(a)), -.36 * cos(rad(a)), .13), n=6)
    lathe([(.12, .5), (.11, 6.0)], "gunmetal:metal", n=12)
    lathe([(.16, 5.84), (.2, 5.88), (.2, 6.06), (.0, 6.1)], "steel:metal", n=12)
    box((.0, .22, 4.1), (.62, .12, 1.1), "greyrock:paint", .05, seg=1)         # a box with a fuse
    for z in (3.72, 4.48):
        for x in (-.2, .2):
            lathe([(.05, 0), (.035, .03), (0, .035)], "steel:metal", (x, .28, z), (-90, 0, 0), n=6)
    cord([(.0, .2, 4.65), (.14, .14, 5.0), (.1, .16, 5.5), (.0, .12, 5.95)], .04, "ink:rubber", 5, 2)


def horn_bell():
    m = "hull:paint"
    lathe([(.12, 6.04), (.15, 6.1), (.15, 6.34), (0, 6.36)], "steel:metal", n=12)
    for s in SIDES:
        box((s * .24, 0, 6.52), (.08, .42, .52), "greyrock:metal", .03, seg=1)
    block((0, 0, 6.3), (.56, .42, .09), "greyrock:metal", .02)
    lathe([(0, -.33), (.13, -.33), (.13, .33), (0, .33)], "steel:metal", (0, 0, 6.62), (0, 90, 0), n=10)
    with at((0, 0, 7.0), UPRIGHT):
        # z runs out of the mouth
        lathe([(0, -.95), (.2, -.94), (.32, -.84), (.36, -.66), (.36, -.5)], m, n=22, angle=50)
        lathe([(.36, -.52), (.42, -.5), (.43, -.2), (.37, -.17)], "greyrock:metal", n=22, angle=40)
        lathe([(.36, -.18), (.42, .1), (.56, .5), (.78, .86), (.93, .98), (.97, 1.0), (.98, 1.05), (.94, 1.07)], m, n=26, angle=45)
        lathe([(0, -.05), (.3, .05), (.5, .5), (.72, .84), (.94, 1.07)][::-1], m, n=26, angle=45, inside=True)
        lathe([(.17, .0), (.17, .62), (.13, .68), (0, .69)], "greyrock:paint", n=14, angle=40)
    for a in (20, 75, 130, 200, 290):
        with at((0, 0, 7.0), UPRIGHT):
            ball((.975 * sin(rad(a)), .975 * cos(rad(a)), 1.02), (.07, .07, .035), "crabD:rust", n=6)


def handset():
    """Stands on its mouthpiece, the grip at z .8 in front of nothing: hold it at (0, .8, 0)."""
    m = "red:plastic"
    form = S.path([(0, -.02, .26), (0, .1, .48), (0, .14, .8), (0, .1, 1.12), (0, -.02, 1.34)], [.17, .155, .15, .155, .17], .2)
    cups = S.join(R((0, .04, .24), (0, -.15, .2), .225, .25), R((0, .04, 1.36), (0, -.15, 1.4), .225, .25), k=.02)
    mass(S.join(form, cups, k=.1), m, 760, lo=(-.5, -.8, 0), hi=(.5, .6, 1.8), fine=90)
    for z, d in ((.19, -.08), (1.41, .08)):
        with toward((0, -.36, z), (0, -1, d)):
            lathe([(.235, -.06), (.25, .0), (.24, .07), (.2, .1), (0, .085)], "darkred:plastic", n=16, angle=50)
            for i in range(7):
                a, q = 2 * pi * i / 6, .1 if i < 6 else 0
                lathe([(.022, .0), (0, .004)], "ink:rubber", (q * sin(a), q * cos(a), .094), n=5)


def snowball():
    """Pressed by hand: round, a little lumpy, with the thumb still to be seen."""
    form = S.join(B((0, 0, .56), .54), B((.24, -.2, .72), .27), B((-.27, -.1, .46), .28), B((-.1, .26, .7), .28), k=.2)
    clumps, thumb = S.rough(S.rough(form, .01, .3, 3), .006, .09, 5), B((.13, -.68, .64), (.16, .2, .22))
    mass(S.cut(clumps, thumb, k=.05), "snow:plaster", 980, (B((.13, -.68, .64), (.17, .22, .23)), "water:plaster"), lo=(-.8, -.8, 0), hi=(.8, .8, 1.3), fine=60)


def snow_drift():
    """Snow that stays lying: flat, soft at the rim, one of many that overlap. The client lays them out, see SnowCover."""
    r, n = random.Random(4), 15
    wide = [1 + .1 * sin(a * 2 * pi / n * 3 + .6) + r.uniform(-.05, .05) for a in range(n)]
    rings = [(1.3, .56), (2.6, .42), (3.5, .2), (4.15, -.12)]
    at_ = lambda i, j: Vector((rings[j][0] * wide[i % n] * sin(2 * pi * i / n), -rings[j][0] * wide[i % n] * cos(2 * pi * i / n), rings[j][1] * (1 + .22 * sin(i * 2.1 + j))))
    bm = bmesh.new()                                                           # shared corners, so that the light runs over it softly
    top, v = bm.verts.new((.1, .1, .6)), [[bm.verts.new(at_(i, j)) for j in range(len(rings))] for i in range(n)]
    for i in range(n):
        a, b = v[i], v[(i + 1) % n]
        bm.faces.new((top, a[0], b[0]))
        for j in range(len(rings) - 1):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    emit(bm, "snow:plaster", 120)


MODELS_C = {
    **part("Trophy", {"Body": trophy, "Eyes": trophy_face}, {"Wing": trophy_ear, "Leg": trophy_leg}),
    **part("Turtle", {"Body": turtle_body, "Head": turtle_head, "Lids": turtle_lids, "Tail": turtle_tail}, {"PawF": lambda s: turtle_paw(s, -1.0), "PawB": lambda s: turtle_paw(s, 1.4)}),
    **part("TreasureMap", {"Body": map_body, "Eyes": map_eyes, "Lids": map_lids}, {"Wing": lambda s: hand(s, 1.0, 1.7), "Leg": shoe}),
    **part("Chest", {"Body": chest, "Eyes": chest_eyes, "Lids": chest_lids}, {"Wing": lambda s: hand(s, 1.5, 1.6), "Leg": shoe}),
    **part("RobotDog", {"Body": dog_body, "Head": dog_head, "Tail": dog_key}, {"PawF": lambda s: dog_paw(s, -.85), "PawB": lambda s: dog_paw(s, 1.1)}),
    "WinnerPodium": podium, "RaceBell": race_bell, "RaceFlag_Pole": race_pole, "RaceFlag_Cloth": race_cloth, "TreasureMound": treasure_mound,
    "OfficeHorn_Pole": horn_pole, "OfficeHorn_Bell": horn_bell, "PhoneHandset": handset, "Snowball": snowball, "SnowDrift": snow_drift}

if __name__ == "__main__":
    build(MODELS_C)
