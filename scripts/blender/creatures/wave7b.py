"""The lighter ones of Concept_Monsters8_A.png: the bat with the headphones, the nutcracker and the noob.

Feet on z 0, front towards -Y, one stud per unit, L is +X. The joints are in joints7.py and in src/run/shared/CrowdArt.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave7b.py [names]
Then whole.py Bat Nutcracker Noob, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403
from party import mesh  # noqa: E402

# ---------------------------------------------------------------- the bat, modelled the right way up

FUR, FURD, WING, EARIN = "plum:fur", "plumD:fur", "plumD:leather", "coral2:skin"
TRUMB = B((0, .05, 2.15), (1.36, 1.2, 1.2))
TFACE = B((0, 0, 3.35), (1.46, 1.3, 1.28))


def bat_body():
    mass(TRUMB, FUR, 300, fine=50)
    pelt(TRUMB, (0, .05, 2.15), (1.36, 1.2, 1.2), 100, .5, .2, FUR, skip=lambda x, y, z: z > 2.75, lie=58, bend=.3, seed=3, steps=1)


def bat_head():
    mass(TFACE, FUR, 420, fine=60)
    y = partial(front, TFACE)
    bare = lambda x, yy, z: yy < -.55 and abs(x) < .98 and 2.72 < z < 4.0
    pelt(TFACE, (0, 0, 3.4), (1.46, 1.3, 1.28), 130, .5, .2, lambda x, yy, z: FURD if z > 4.45 else FUR, skip=bare, lie=58, bend=.3, seed=5, steps=1)
    # asleep, and content
    for s in SIDES:
        cx, cz = s * .56, 3.66
        pts = [(cx + .3 * cos(rad(a)), cz - .03 + .17 * sin(rad(a))) for a in (200, 235, 270, 305, 340)]
        cord([(px, y(px, pz) - .02, pz) for px, pz in pts], [.02, .05, .06, .05, .02], "ink:rubber", 5)
        px = cx + s * .36
        cord([(px - s * .07, y(px, cz) - .0, cz - .07), (px + s * .07, y(px, cz + .04) - .02, cz + .02)], [.04, .015], "ink:rubber", 4)
        ball((cx, y(cx, cz) + .13, cz + .13), (.36, .2, .22), "plumD:skin", n=10)
    ball((0, y(0, 3.3) - .05, 3.3), (.3, .22, .25), EARIN, n=12)
    for s in SIDES:
        ball((s * .1, y(0, 3.3) - .25, 3.3), (.05, .05, .09), "darkred:skin", (0, s * 12, 0), n=6)
    # the ears: two great leaves, hollow in front
    for s in SIDES:
        root, tip, out = Vector((s * .95, .1, 3.95)), Vector((s * 2.85, -.05, 6.0)), Vector((s * .74, 0, -.67))
        ax = tip - root
        rows, rim = [], []
        for t, w in ((0, .42), (.18, .78), (.42, 1.02), (.66, .96), (.86, .62), (1, .14)):
            c = root + ax * t + Vector((0, .12 * sin(pi * t), 0)) + out * .12 * sin(pi * t)
            rows.append([c + out * w * q + Vector((0, -.34 * (abs(q) ** 2) * min(1, w * 1.3), 0)) for q in (-1, -.62, -.2, .2, .62, 1)])
        sheet(rows[::s], [.24, .2, .16, .13, .11, .08][::s], EARIN, "plum:skin", "plum:skin")
        edge = [r[0] for r in rows] + [rows[-1][3]] + [r[-1] for r in rows[::-1]]
        cord(edge, .065, "plum:skin", 4)
        veins = [Vector((rows[i][2] + rows[i][3]) / 2) + Vector((0, -.06, 0)) for i in range(5)]
        cord(veins, [.06, .05, .045, .035, .015], "babyD:skin", 4)
        for i, j, q in ((1, 2, 1), (1, 2, -1), (2, 3, 1), (2, 3, -1), (3, 4, 1)):
            e = rows[j][4 if q > 0 else 1]
            cord([veins[i], (veins[i] + e) / 2 + Vector((0, .0, 0)), e + Vector((0, -.05, 0))], [.035, .03, .01], "babyD:skin", 3)
        tuft(tuple(root + Vector((s * .1, -.3, -.05))), (35, s * 40, 0), .7, .22, FUR, .2, 4)
        # its headphones have slipped up
        a, c = Vector((s * 1.02, -.3, 4.3)), Vector((s * .68, -.55, 4.98))
        cord([a, a + Vector((s * .05, -.1, .4)), c + Vector((s * .42, 0, .12))], .07, "steel:alloy", 6, 2)
        with toward(c, (-s * .82, -.5, -.1)):
            lathe([(.0, -.3), (.3, -.29), (.5, -.2), (.56, -.02), (.56, .03)], "bus:paint", n=16, angle=50)
            lathe([(.56, .03), (.58, .08), (.5, .11)], "steel:alloy", n=16)
            torus((0, 0, .2), .4, .17, "coonD:leather", n=16, k=6)
            lathe([(.3, .16), (0, .16)], "ink:cloth", n=12)


def bat_jaw():
    y = partial(front, TFACE)
    pts = [(-.5, 3.03), (-.28, 2.95), (0, 2.97), (.28, 2.95), (.5, 3.03)]
    cord([(x, y(x, z) - .015, z) for x, z in pts], [.02, .05, .05, .05, .02], "ink:rubber", 5)
    lip = S.path([(-.34, y(.34, 2.84) + .1, 2.84), (0, y(0, 2.8) + .08, 2.8), (.34, y(.34, 2.84) + .1, 2.84)], [.1, .14, .1], .1)
    mass(lip, "plum:skin", 90, fine=30)
    for s in SIDES:
        x = s * .27
        cord([(x, y(x, 2.97) - .02, 2.97), (x, y(x, 2.9) - .07, 2.84), (x - s * .01, y(x, 2.8) - .07, 2.66)], [.085, .07, .01], "shell:ceramic", 6)


def membrane(rows, s, thick=.06):
    sheet(rows[::s], thick, WING, WING, WING)


def bat_arm(s):
    """The arm and the first half of the wing. Its skin runs down to the hip."""
    top = [(.75, 2.72), (1.25, 2.95), (1.85, 3.05), (2.5, 2.9)]
    low = [(.85, 1.35), (1.3, 1.45), (1.85, 1.2), (2.35, .95)]
    rows = []
    for t in (0, .33, .66, 1):
        rows.append([Vector((s * (a + (c - a) * t), .12 * sin(pi * t) - .05 * sin(i * 2), b + (d - b) * t)) for i, ((a, b), (c, d)) in enumerate(zip(top, low))])
    membrane(rows, s)
    cord([(s * x, 0, z) for x, z in top], [.27, .22, .16, .17], "plum:skin", 7, 2)
    cord([(s * 2.45, .0, 2.85), (s * 2.5, .09, 1.95), (s * 2.35, -.0, .9)], [.1, .07, .03], "plum:skin", 5, 2)
    tuft((s * .95, -.1, 2.75), (30, s * 50, 0), .5, .2, FUR, .2, 4)


def bat_tip(s):
    top = [(2.45, 2.92), (2.95, 3.32), (3.5, 3.3), (4.0, 2.75)]
    low = [(2.35, .95), (2.9, 1.5), (3.4, 1.35), (3.98, 1.55)]
    rows = []
    for t in (0, .33, .66, 1):
        rows.append([Vector((s * (a + (c - a) * t), .1 * sin(pi * t) + (.05 if i % 2 else -.0), b + (d - b) * t)) for i, ((a, b), (c, d)) in enumerate(zip(top, low))])
    membrane(rows, s)
    cord([(s * x, 0, z) for x, z in top], [.16, .13, .1, .05], "plum:skin", 6, 2)
    cord([(s * 4.0, 0, 2.75), (s * 4.06, .05, 2.1), (s * 3.98, .0, 1.5)], [.06, .05, .02], "plum:skin", 5, 2)
    cord([(s * 2.9, 0, 3.25), (s * 3.3, .1, 2.3), (s * 3.4, .0, 1.3)], [.08, .06, .02], "plum:skin", 5, 2)
    cord([(s * 2.5, -.05, 2.9), (s * 2.42, -.2, 3.2), (s * 2.55, -.34, 3.32)], [.09, .07, .015], "hull:skin", 5)


def bat_leg(s):
    cord([(s * .4, 0, 1.25), (s * .42, -.02, .8), (s * .4, 0, .45)], [.24, .17, .14], "plum:skin", 7)
    ball((s * .4, -.06, .38), (.2, .22, .16), "plum:skin", n=8)
    for i in (-1, 0, 1):
        cord([(s * .4 + .13 * i, -.1, .4), (s * .4 + .16 * i, -.34, .34), (s * .4 + .16 * i, -.44, .14), (s * .4 + .15 * i, -.34, .02)], [.095, .1, .085, .03], "plum:skin", 6)


BAT = part("Bat", {"Body": bat_body, "Head": bat_head, "Jaw": bat_jaw}, {"Arm": bat_arm, "Fore": bat_tip, "Leg": bat_leg})

# ---------------------------------------------------------------- the nutcracker

GREEN_, GOLD_, FACE, WOOL, IVORY = "enamelG:paintwood", "bus:paintwood", "bone:paintwood", "shell:plaster", "ceramic:paintwood"
DEPTH = .82


def nut_body():
    with at((0, 0, 0), (0, 0, 0), (1, DEPTH, 1)):
        lathe([(0, 2.3), (1.0, 2.3), (1.06, 2.34)], GOLD_, n=20, inside=False, angle=40)
        lathe([(1.06, 2.34), (1.08, 2.52)], GOLD_, n=20), lathe([(1.04, 2.5), (.99, 2.75), (.97, 3.02)], GREEN_, n=20)
        lathe([(1.0, 3.0), (1.03, 3.04), (1.03, 3.26), (1.0, 3.3)], "ink:leather", n=20)
        lathe([(.97, 3.28), (1.0, 3.45), (1.02, 3.62), (1.03, 3.82), (1.03, 4.1), (.97, 4.4), (.62, 4.56), (.5, 4.62)], GREEN_, n=20, angle=50)
        lathe([(.62, 4.5), (.64, 4.56), (.6, 4.68), (.5, 4.7)], GOLD_, n=16)
    yy = lambda x: -DEPTH * (1.03 ** 2 - x * x) ** .5
    block((0, yy(0) - .03, 3.15), (.44, .1, .36), "gold:metal", .03), block((0, yy(0) - .07, 3.15), (.24, .06, .18), "ink:leather", 0)
    for z in (3.62, 4.02):
        for s in SIDES:
            with toward((s * .46, yy(.46) + .01, z), (s * .4, -1, 0)):
                lathe([(.13, 0), (.13, .06), (.08, .1), (0, .11)], "gold:metal", n=9, angle=50)
        cord([(x, yy(x) - .015, z) for x in (-.34, 0, .34)], .035, GOLD_, 4)
    for s in SIDES:                                                            # tails of the coat behind
        block((s * .4, .82, 2.55), (.66, .14, .62), GREEN_, .04, (-6, 0, 0)), block((s * .4, .86, 2.27), (.68, .16, .1), GOLD_, .02, (-6, 0, 0))
    # the strap over his shoulder, and the drum
    front_ = lambda x, z: Vector((x, yy(max(-.9, min(.9, x))) - .04, z))
    line = [Vector((-.78, .35, 4.5)), Vector((-.82, -.2, 4.54)), front_(-.66, 4.3), front_(-.3, 3.95), front_(.1, 3.55), front_(.48, 3.15), Vector((.66, -.92, 2.95))]
    back_ = [Vector((-.55, .78, 4.15)), Vector((0, .9, 3.6)), Vector((.6, .72, 3.1)), Vector((1.0, .2, 2.9)), Vector((1.06, -.5, 2.85))]
    for L_, up in ((line, 1), (back_, -1)):
        rows = []
        for i, p in enumerate(L_):
            t = (L_[min(i + 1, len(L_) - 1)] - L_[max(i - 1, 0)]).normalized()
            n_ = Vector((p.x * .8, p.y / DEPTH, .0 if i > 1 or up < 0 else 1.2)).normalized()
            w = t.cross(n_).normalized() * .13
            rows.append([p - w, p + w])
        sheet(rows, .06, "patch:leather")
    with at((.66, -1.42, 2.62), (14, 10, 0)):
        R0, H = .7, .33
        pts = [[Vector((R0 * sin(2 * pi * (i + (.5 if z else 0)) / 10), -R0 * cos(2 * pi * (i + (.5 if z else 0)) / 10), -H if not z else H)) for i in range(10)] for z in (0, 1)]
        mesh([(pts[0][i], pts[0][(i + 1) % 10], pts[1][i]) for i in range(10)], GOLD_, 80)
        mesh([(pts[1][(i + 1) % 10], pts[1][i], pts[0][(i + 1) % 10]) for i in range(10)], "red:paintwood", 80)
        for z, q in ((H, 1), (-H, -1)):
            torus((0, 0, z), .7, .065, "gold:metal", n=20, k=6)
        lathe([(.69, H + .03), (.3, H + .05), (0, H + .05)], "cream:leather", n=20), lathe([(.69, -H - .03), (0, -H - .03)], "cream:leather", n=14, inside=True)
    for s in SIDES:                                                            # sticks in his belt
        cord([(.98 + s * .06, -.55, 2.85), (1.02 + s * .1, -.6, 3.55)], .035, "woodL:wood", 5), ball((1.02 + s * .1, -.6, 3.58), .07, "woodL:wood", n=6)


def nut_head():
    w, d, y0 = .86, .76, -.78
    box((0, 0, 5.55), (2 * w, 2 * d, .94), FACE, .14, seg=1)
    for s in SIDES:
        box((s * .73, -.02, 4.87), (.27, 2 * d - .05, .6), FACE, .07, seg=1)
    block((0, .36, 4.87), (1.3, .75, .58), FACE, .04)
    block((0, -.06, 4.87), (1.24, .1, .6), "ink:wood", 0), block((0, -.4, 5.11), (1.24, .7, .06), "ink:wood", 0)
    for i in range(4):
        block((-.435 + .29 * i, y0 - .05, 5.02), (.288, .24, .26), IVORY, .025)
    # his moustache
    for s in SIDES:
        form = S.path([(0, y0 - .1, 5.3), (s * .32, y0 - .15, 5.32), (s * .68, y0 - .08, 5.22), (s * .9, y0 + .0, 5.34), (s * .96, y0 + .03, 5.48)], [.11, .15, .11, .06, .02], .05)
        mass(form, WOOL, 120, fine=44)
        lathe([(.25, 0), (.24, .02), (0, .025)], "babyD:paintwood", (s * .62, y0 + .005, 5.34), UPRIGHT, n=12)
        orb((s * .4, y0 + .07, 5.66), .25, (.45, .2), s * 6, .8, None, .5, .44, 10)
        cord([(s * .16, y0 - .03, 5.95), (s * .42, y0 - .05, 5.98), (s * .72, y0 - .02, 5.89)], [.05, .075, .045], "ink:fur", 5)
        # the wig: rolls at his ears
        for cx, cz, r, big in ((1.06, 5.62, .33, 1), (1.14, 5.02, .36, 1), (1.0, 4.52, .24, 0)):
            yc = -.12
            with at((s * cx, yc, cz), UPRIGHT):
                lathe([(0, -.42), (r * .8, -.4), (r, -.28), (r, .26), (r * .86, .36), (0, .37)], WOOL, n=12, angle=60)
            sp = [(s * cx + s * r * (1 - .8 * t) * .9 * cos(rad(100 + 560 * t)), yc - .36, cz + r * (1 - .8 * t) * .9 * sin(rad(100 + 560 * t))) for t in [i / (11 if big else 8) for i in range(12 if big else 9)]]
            cord(sp, [.07] * (len(sp) - 1) + [.03], WOOL, 4)
    plate([(-.13, 0), (.13, 0), (.08, .5), (-.08, .5)], .36, "babyD:paintwood", (0, y0 + .03, 5.34), (90, 0, 0), b=.05, seg=1)
    for i in range(4):                                                         # hair behind, in four thick locks
        x = -.69 + .46 * i
        hose([(x, .74, 5.95), (x, .86, 5.5), (x * .97, .86, 5.0), (x * .8, .72, 4.62)], [.25, .27, .26, .2], [WOOL], None, 8, ends=(0, .6))
    for i in range(3):
        ball((0, 1.02 - .02 * i, 4.72 - .26 * i), (.2 - .03 * i, .17, .17), WOOL, n=8)
    with at((0, 1.05, 4.84)):
        block((-.2, 0, 0), (.34, .1, .2), "ink:cloth", .04, (0, 20, 0)), block((.2, 0, 0), (.34, .1, .2), "ink:cloth", .04, (0, -20, 0))
    # the hat of the guard
    with at((0, .0, 0), (0, 0, 0), (1, .94, 1)):
        lathe([(.94, 5.96), (.99, 5.98), (1.01, 6.12), (.98, 6.16)], GOLD_, n=22, angle=40)
        lathe([(.96, 6.14), (1.16, 6.98)], GREEN_, n=22)
        lathe([(1.17, 6.95), (1.24, 6.99), (1.24, 7.1), (1.16, 7.14), (.6, 7.18), (0, 7.2)], [GOLD_, GOLD_, GOLD_, GREEN_, GREEN_], n=22, angle=40)
        lathe([(0, 5.95), (.95, 5.95)][::-1], "ink:wood", n=16, inside=True)
    ball((0, 0, 7.34), (.22, .22, .2), GOLD_, n=12)
    on = lambda a, z: Vector((sin(a), -.94 * cos(a), 0)) * (.965 + (z - 6.14) * .238 + .012) + Vector((0, 0, z))
    for s in SIDES:                                                            # laurel
        stem = [on(s * (.06 + .3 * sin(pi * t * .75)), 6.3 + .52 * t) for t in (0, .25, .5, .75, 1)]
        cord(stem, .018, "gold:paintwood", 3)
        for k in range(5):
            for q in (-1, 1):
                t = .1 + .2 * k
                a, z = s * (.06 + .3 * sin(pi * t * .75)), 6.3 + .52 * t
                p = [on(a, z), on(a + q * .06, z + .035), on(a + q * .115, z + .125), on(a + q * .035, z + .085)]
                mesh([p if q > 0 else p[::-1]], "gold:paintwood")


def nut_jaw():
    y0 = -.78
    block((0, -.36, 4.64), (1.16, .86, .3), FACE, .05)
    for i in range(4):
        block((-.42 + .28 * i, y0 - .05, 4.75), (.278, .24, .27), IVORY, .025)
    block((0, y0 - .02, 4.55), (1.1, .2, .12), FACE, .03)
    ball((0, y0 - .02, 4.4), (.17, .1, .17), WOOL, n=8)                       # a bit of beard


def nut_arm(s):
    x = 1.42
    lathe([(0, 2.95), (.37, 2.95), (.38, 3.4), (.4, 4.0), (.34, 4.25)], GREEN_, (s * x, 0, 0), n=12, angle=50)
    spin([(.5, 3.72), (.56, 3.8), (.56, 4.1), (.5, 4.16)], GOLD_, 24, lambda a, j, z: (.045 if round(a * 12 / pi) % 2 else -.03) * (j in (0, 1, 2)), (s * (x + .0), 0, 0), .96, 50)
    lathe([(.5, 4.13), (.6, 4.17), (.58, 4.3), (.36, 4.42), (0, 4.47)], GOLD_, (s * x, 0, 0), n=16, angle=50)
    with at((s * 1.1, 0, 4.15), (0, 90, 0)):
        lathe([(.26, -.3), (.26, .3)], GREEN_, n=8)


def nut_fore(s):
    x = 1.42
    lathe([(0, 3.22), (.34, 3.2), (.37, 3.1), (.37, 2.95)][::-1], GREEN_, (s * x, 0, 0), n=12, angle=50)
    with at((s * x, -.01, 0)):
        lathe([(0, 2.42), (.44, 2.42), (.48, 2.46), (.48, 2.94), (.44, 2.98), (0, 2.98)], IVORY, n=14, angle=40)
        form = S.join(B((0, -.03, 2.18), (.36, .38, .36)), *[R((-s * .2, -.33 + .19 * i, 2.02), (s * .1, -.37 + .2 * i, 1.98), .13, .12) for i in range(4)], R((-s * .3, -.3, 2.3), (-s * .22, -.42, 2.08), .13, .1), k=.05)
        mass(form, FACE, 300, lo=(-2, -2, 1), hi=(2, 2, 4), fine=50)


def nut_leg(s):
    hose([(s * .5, 0, 2.5), (s * .5, 0, 2.0), (s * .5, 0, 1.5)], .43, [GREEN_, FACE], lambda i, j: (j // 2) % 2, 16, ends=(0, .3))


def nut_boot(s):
    lathe([(.4, .5), (.45, .62), (.46, 1.46)], "gunmetal:leather", (s * .52, 0, 0), n=14, angle=50)
    lathe([(.46, 1.42), (.51, 1.45), (.51, 1.64), (.46, 1.68), (0, 1.68)], GOLD_, (s * .52, 0, 0), n=14)
    form = inter(S.join(B((s * .54, -.5, .36), (.47, .56, .5)), B((s * .52, .0, .5), (.45, .48, .55)), k=.18), plane((0, 0, .12), (0, 0, -1)), k=.02)
    mass(form, "gunmetal:leather", 260, fine=54)
    plate([(s * .53 + .5 * sin(a) * 1.0, -.26 - .82 * cos(a) * (1 if cos(a) > 0 else .86)) for a in (2 * pi * i / 16 for i in range(16))], .13, GOLD_, b=.03, seg=1)
    block((s * .52, .22, .13), (.72, .5, .2), "ink:leather", .03)


NUTCRACKER = part("Nutcracker", {"Body": nut_body, "Head": nut_head, "Jaw": nut_jaw}, {"Arm": nut_arm, "Fore": nut_fore, "Leg": nut_leg, "Shin": nut_boot})

# ---------------------------------------------------------------- the noob on his first day

BLUE2, TROU, CAP_, BAG = "blob:skin", "workwear:canvas", "yellow:cloth", "trunk:canvas"
NBODY = S.join(B((0, .05, 2.1), (1.28, 1.05, 1.0)), B((0, .05, 2.75), (1.12, .95, .75)), k=.5)
NHEAD = S.join(B((0, -.05, 3.55), (1.22, 1.06, .85)), B((0, 0, 4.15), (1.0, .95, .9)), k=.5)
N_ZS = lambda x: 3.12 + .55 * np.minimum(x ** 2, .7)
N_MOUTH = lambda p: p[:, 2] - N_ZS(p[:, 0]) + 1.5 * np.maximum(0, p[:, 1] + .72) + .9 * np.maximum(0, np.abs(p[:, 0]) - .86)
N_OPEN = lambda p: np.maximum(np.maximum(-N_MOUTH(p), p[:, 2] - 3.62 - .12 * p[:, 0] ** 2), np.maximum(p[:, 1] + .45, np.abs(p[:, 0]) - .84))
NH_C = (0, 0, 3.75)


def mug(c, rot, m, r=.3, h=.5, hang=True):
    with at(c, rot):
        lathe([(0, 0), (r, 0), (r, h), (r * 1.07, h + .03), (r * .9, h + .04), (r * .88, h * .5), (0, h * .45)], [m, m, "gunmetal:metal", "gunmetal:metal", m, "ink:paint"], n=9, angle=45)
        cord([(r * .95, 0, h * .82), (r * 1.5, 0, h * .78), (r * 1.55, 0, h * .35), (r * .95, 0, h * .22)], .055, m, 4)


def noob_body():
    mass(inter(NBODY, plane((0, 0, 1.25), (0, 0, -1)), k=.1), BLUE2, 300, fine=60)
    # trousers three sizes too big, held up by hope and two straps
    def rim(a, j, z):
        return (.06 * sin(a * 5 + j) + .05 * sin(a * 3 + 2), (.1 * cos(a * 2) + .05 * sin(a * 3)) * (j > 2))
    spin([(1.0, .92), (1.45, 1.05), (1.72, 1.45), (1.74, 1.95), (1.8, 2.14), (1.7, 2.17), (1.58, 2.0), (1.4, 1.6)], [TROU] * 6 + ["patch:canvas"], 22, rim, (0, .05, 0), .78, 70)
    n_ = Vector((.42, -.9, .02)).normalized()                                  # one patch, sewn on by himself
    with toward(Vector((.86, -1.1, 1.5)) + n_ * .1, n_), at((0, 0, 0), (0, 0, 52)):
        block((0, 0, 0), (.56, .56, .1), "tarpD:canvas", .02)
        for i in range(12):
            q, t = i // 4, (i % 4 - 1.5) * .15
            p, o = [((t, .28), (0, 1)), ((.28, t), (1, 0)), ((t, -.28), (0, -1)), ][q] if q < 3 else ((-.28, t), (-1, 0))
            cord([(p[0] - o[0] * .05, p[1] - o[1] * .05, .07), (p[0] + o[0] * .06, p[1] + o[1] * .06, .05)], .018, "cream:cloth", 3)
    for s in SIDES:
        block((s * .78, -1.3, 1.98), (.22, .1, .5), TROU, .03, (0, 0, s * -18))
        pts = [(s * .72, -1.22, 2.1), (s * .78, -1.1, 2.5), (s * .86, -.86, 2.95), (s * .92, -.3, 3.2), (s * .86, .45, 3.12), (s * .74, .95, 2.75)]
        L_ = [Vector(p) for p in curve(pts, 2)]
        rows = []
        for i, p in enumerate(L_):
            t = (L_[min(i + 1, len(L_) - 1)] - L_[max(i - 1, 0)]).normalized()
            w = t.cross(normal(NBODY, p)).normalized() * .17
            rows.append([p - w, p + w])
        sheet(rows, .1, TROU)
    # all he could need, and seven mugs
    with at((.55, -.3, -.15), (0, 0, 0), 1.2):
        noob_bag()


def noob_bag():
    form = S.join(B((.15, 1.5, 2.6), (1.0, .55, 1.25)), S.block((.15, 1.5, 2.55), (.85, .42, 1.15), .25), k=.1)
    creased = lambda p: form(p) + .035 * np.sin(p[:, 2] * 7 + np.sin(p[:, 0] * 3)) * (p[:, 2] < 3.6)
    mass(inter(creased, plane((0, 0, 3.75), (0, 0, 1)), k=.05), BAG, 300, fine=60)
    with at((.15, 1.5, 3.72), (0, 0, 0), (1, .62, 1)):
        torus((0, 0, 0), .86, .12, "trunkD:canvas", n=16, k=5)
    block((.15, 2.1, 2.1), (1.2, .4, .85), BAG, .12), block((.15, 2.18, 2.5), (1.26, .44, .2), "trunkD:canvas", .06)
    block((1.16, 1.5, 2.1), (.36, .7, .8), BAG, .1), block((1.2, 1.5, 2.48), (.38, .74, .18), "trunkD:canvas", .05)
    for s in SIDES:
        block((.15 + s * .5, 2.02, 3.2), (.16, .14, 1.2), "trunkD:leather", .03)
    mug((.32, 1.35, 3.62), (0, 10, 200), "enamel:ceramic", .36, .6), mug((-.38, 1.5, 3.6), (0, -12, 150), "drawers:ceramic", .32, .5), mug((.85, 1.55, 3.55), (0, 20, 30), "dummy:ceramic", .28, .5)
    for c, m, a in (((1.45, 1.2, 2.72), "shell:ceramic", 20), ((1.5, 1.95, 2.95), "streamw:ceramic", 50), ((1.62, 1.2, 1.62), "shell:ceramic", 0), ((1.68, 1.95, 1.75), "bus:ceramic", 40), ((-.98, 1.6, 2.3), "bus:ceramic", 200)):
        k = 1 if c[0] > 0 else -1
        mug(c, (0, k * 8, a + 180), m, .29, .46)
        with at((c[0] - k * .12, c[1], c[2] + .6), (90, 0, a)):
            torus((0, 0, 0), .13, .03, "steel:metal", n=8, k=3)
        cord([(c[0] - k * .12, c[1], c[2] + .68), (c[0] - k * .3, c[1], c[2] + .95)], .05, "trunkD:leather", 4)


def noob_head():
    up, _ = parted(NHEAD, N_MOUTH)
    up = S.cut(up, N_OPEN, k=.03)
    freck = lambda p: np.minimum(B((-.98, -.62, 3.72), (.2, .3, .16))(p), B((.98, -.62, 3.78), (.2, .3, .16))(p))
    mass(up, BLUE2, 660, (lambda p: NHEAD(p) + .12, "darkred:skin"), fine=90)
    y = partial(front, NHEAD)
    for s in SIDES:
        ex, ez = s * .35, 4.14
        orb((ex, y(ex, ez) + .12, ez), .36, (.1 - s * .16, -.34), s * 8, .8, "gunmetal:eye", .42, .32, 11)
        cap((ex, y(ex, ez) + .12, ez), .36, BLUE2, s * 8, .84, -60, 1.05, 9)
        cord([(s * .2, y(.2, 4.6) - .02, 4.6), (s * .42, y(.42, 4.6) - .02, 4.61), (s * .64, y(.64, 4.5) - .01, 4.5)], [.02, .045, .02], "ink:fur", 4)
        for a, h, q in ((56, 2, .06), (63, -2, .05), (58, 8, .045), (66, 6, .04)):
            spot(NHEAD, NH_C, s * a, h, q, "babyD:skin", .2, .015, 5)
    for x, r, l in ((-.42, .1, .2), (.02, .07, .13), (.45, .11, .24)):         # teeth, as far as they go
        zt = 3.6 + .12 * x * x
        yt = y(x, zt) + .16
        cord([(x, yt, zt + .08), (x, yt - .02, zt - l * .6), (x, yt, zt - l)], [r, r * .95, r * .55], "shell:ceramic", 7)
    # the cap, back to front
    dome = lambda a, h, r=1.0: Vector((1.14 * cos(rad(h)) * sin(rad(a)) * r, .04 - 1.1 * cos(rad(h)) * cos(rad(a)) * r, 4.54 + .78 * sin(rad(h)) * r))
    rows = []
    for h, gap in ((0, 50), (15, 45), (29, 32), (38, .5), (60, .5), (82, .5)):
        rows.append([dome(gap + (360 - 2 * gap) * i / 16, h) for i in range(17)])
    with at((0, 0, 0), (0, 0, 0)):
        sheet(rows, .1, CAP_, "mustard:cloth", CAP_)
        ball((0, .0, 5.33), (.14, .14, .07), CAP_, n=8)
        cord([dome(a, 1) for a in range(52, 309, 32)], .06, "bus:cloth", 4)
        strap = [[dome(a, h, 1.03) for a in (-54, -36, -12, 12, 36, 54)] for h in (1, 14)]
        sheet(strap, .07, "trunk:leather")
        for a in (-24, 0, 24):
            with toward(dome(a, 7.5, 1.07), dome(a, 7.5) - dome(a, 7.5, .5)):
                lathe([(.045, 0), (0, .006)], "ink:rubber", n=6)
        for a in (90, 180, 270):
            cord([dome(a, h, 1.05) for h in (4, 30, 56, 80)], .025, "bus:cloth", 3)
        brim = [[Vector((.0, .04, 0)) + Vector((1.16 * sin(rad(a)) * (1 + q), -1.12 * cos(rad(a)) * (1 + q), 4.62 - .5 * q - .12 * abs(a - 155) / 50)) for a in (100, 122, 144, 166, 188, 210)] for q in (-.02, .3, .56)]
        sheet(brim[::-1], .09, CAP_, "mustard:cloth", CAP_)


def noob_jaw():
    _, low = parted(NHEAD, N_MOUTH)
    mass(low, BLUE2, 240, (lambda p: NHEAD(p) + .12, "darkred:skin"), fine=60)
    xs = (-.84, -.62, -.3, 0, .3, .62, .84)
    cord([(x, front(NHEAD, x, N_ZS(x)) + .05, N_ZS(x) - .02) for x in xs], [.03] + [.07] * 5 + [.03], BLUE2, 6)
    ball((.02, -.72, 3.2), (.42, .34, .13), "pink:skin", (16, 0, 0), n=10)


def elbow(s):
    return Vector(Matrix(joints7.place("Noob", "ArmL" if s > 0 else "ArmR")) @ Vector((s * 1.5, 0, 2.25)))


def noob_arm(s):
    with posed("Noob", "ArmL" if s > 0 else "ArmR"):
        e = elbow(s)
        mass(P([(s * .95, .0, 2.95), (s * 1.3, -.1, 2.72), tuple(e)], [.5, .55, .5], .2), BLUE2, 240, fine=44)


def sheet_of_map(u, v):
    """A place on the map he holds: u and v from -1 to 1."""
    fold = abs((u * 2 + 4) % 2 - 1)
    return Vector((.02 + 1.24 * u, -1.9 + .22 * fold - .16 * v, 2.66 + .68 * v + .05 * u))


def noob_fore(s):
    with posed("Noob", "ForeL" if s > 0 else "ForeR"):
        e, g = elbow(s), Vector((s * 1.2, -1.7, 2.5))
        fingers = [R(tuple(g + Vector((s * .2, -.16, .21 - .17 * i))), tuple(g + Vector((-s * .22, -.3, .2 - .17 * i))), .115, .105) for i in range(4)]
        form = S.join(P([tuple(e), tuple((e + g) / 2 + Vector((s * .22, 0, 0))), tuple(g + Vector((s * .22, .08, 0)))], [.5, .48, .34], .2), B(tuple(g + Vector((s * .16, .02, 0))), (.3, .27, .36)), S.join(*fingers, k=.02), R(tuple(g + Vector((s * .1, .1, .22))), tuple(g + Vector((-s * .16, .05, .34))), .13, .1), k=.08)
        mass(form, BLUE2, 420, fine=66)
        if s > 0:                                                              # the map
            U, V = [-1, -.5, 0, .5, 1], [-1, 0, 1]
            sheet([[sheet_of_map(u, v) for u in U] for v in V], .035, "castle:paper", "tarp:paper", "tarpD:paper")
            on = lambda u, v, d=.03: sheet_of_map(u, v) + Vector((0, -d, .0))
            r = random.Random(4)
            def patch_(u, v, w, h, m, k=7, d=.03):
                ring = [on(u + w * cos(2 * pi * i / k) * r.uniform(.8, 1.15), v + h * sin(2 * pi * i / k) * r.uniform(.8, 1.15), d) for i in range(k)]
                c = on(u, v, d)
                mesh([(c, ring[i], ring[(i + 1) % k]) for i in range(k)], m)
            for u, v, w, h in ((-.72, .58, .14, .22), (-.25, .6, .16, .2), (.25, -.05, .17, .2), (-.25, -.5, .15, .28), (-.72, .0, .12, .14)):
                patch_(u, v, w, h, "fern:paper")
            path = [(-1, .8), (-.75, .35), (-.5, .2), (0, .05), (.1, -.4), (.2, -1)]
            for (a, b), (c, d) in zip(path, path[1:]):
                n_ = Vector((-(d - b), c - a)).normalized() * .035
                mesh([[on(a + n_.x, b + n_.y * 2, .035), on(a - n_.x, b - n_.y * 2, .035), on(c - n_.x, d - n_.y * 2, .035), on(c + n_.x, d + n_.y * 2, .035)]], "streamw:paper")
            for u, v, m in ((.72, .5, "patch:paper"), (.74, -.5, "pine:paper")):
                pts = [on(u + (.15 if i % 2 == 0 else .04) * sin(pi * i / 4), v + (.3 if i % 2 == 0 else .07) * cos(pi * i / 4), .03) for i in range(8)]
                c = on(u, v, .03)
                mesh([(c, pts[(i + 1) % 8], pts[i]) for i in range(8)], m)
            for u, v in ((.3, .45), (.4, .32), (.48, .15), (.5, -.1)):
                patch_(u, v, .03, .05, "red:paper", 4, .035)


def noob_leg(s):
    rows = lambda a, j, z: (.05 * sin(a * 4 + j * 2 + s), .04 * sin(a * 3 + j))
    spin([(.45, .5), (.74, .62), (.9, .95), (.96, 1.35), (.84, 1.75), (.5, 1.95)], TROU, 16, rows, (s * .8, .02, 0), .98, 75)


def noob_shin(s):
    rows = lambda a, j, z: (.06 * sin(a * 3 + j * 2.2 + s), .05 * sin(a * 2 + j * 1.3) * (j > 0))
    spin([(.72, .12), (.9, .2), (.94, .36), (.84, .44), (.82, .55), (.9, .72), (.78, .95), (.4, 1.05)], TROU, 15, rows, (s * .84, .02, 0), .98, 75)
    form = inter(S.join(B((s * .86, -.42, .2), (.5, .6, .32)), B((s * .86, .1, .25), (.45, .5, .3)), k=.15), plane((0, 0, .02), (0, 0, -1)), k=.04)
    mass(form, BLUE2, 170, fine=40)
    for i in (-1, 0, 1):
        ball((s * .86 + .3 * i, -.94 + .07 * abs(i), .17), (.17, .16, .15), BLUE2, n=6)


NOOB = part("Noob", {"Body": noob_body, "Head": noob_head, "Jaw": noob_jaw}, {"Arm": noob_arm, "Fore": noob_fore, "Leg": noob_leg, "Shin": noob_shin})

MODELS_B7 = {**BAT, **NUTCRACKER, **NOOB}

if __name__ == "__main__":
    build(MODELS_B7)
