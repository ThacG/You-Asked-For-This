"""Four things to catch from Concept_Targets5_A.png: the lucky block, the umbrella, the star and the crown.

Feet on z 0, front towards -Y, one stud per unit. The joints are in src/run/shared/PetArt.luau. Arms hang, the game lifts them.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave5d.py [names]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave5 import *  # noqa: F403
from wave5b import GLOVE, arm, boot, eyes, glove, lids  # noqa: E402

SLEEVE = "trunkD:rubber"


def blush(form, c, a, h, size=(.24, .18)):
    hit, d = around_at(form, c, a, h)
    with toward(hit, normal(form, hit)):
        ball((0, 0, -.012), (*size, .04), "coral:skin", n=11)


def brow(pts, r=.075, m="trunkD:cloth"):
    cord(pts, [r * .5, r, r * 1.05, r * .4][:len(pts)] if len(pts) == 4 else [r * .5, r, r * .4], m, 6, 2)


# ---------------------------------------------------------------- the lucky block

LB = (0, 0, 2.4)
LB_W, LB_D, LB_H = 1.32, 1.04, 1.32                                             # half sizes of the yellow box inside the frame
LB_EYE = (.41, -1.08, 2.84)


def star_plate(R, r=.46, h=.2, m="cream:plaster"):
    pts = [(q * sin(a), q * cos(a)) for q, a in ((R if i % 2 == 0 else R * r, pi * i / 5) for i in range(10))]
    plate(soft(pts, .07, 2, True)[::-1], h, m, (0, 0, 0), (0, 0, 0), .06, 2)


def lucky():
    x, y, h = LB_W, LB_D, LB_H
    for i in range(4):                                                          # planks
        block((.012 * (-1) ** i, 0, LB[2] - h + h / 2 * (i + .5)), (2 * x, 2 * y + .02 * (i % 2), h / 2 - .02), "yellow:plaster", .045)
    block(LB, (2 * x - .1, 2 * y - .1, 2 * h - .1), "autumn:plaster", 0)              # what one sees between them
    w, wood = .17, "trunk:wood"
    for s in SIDES:
        for t in SIDES:
            block((s * x, t * y, LB[2]), (2 * w, 2 * w, 2 * h), wood, .05)
            block((0, s * y, LB[2] + t * h), (2 * x, 2 * w, 2 * w), wood, .05), block((s * x, 0, LB[2] + t * h), (2 * w, 2 * y, 2 * w), wood, .05)
            for u in SIDES:                                                     # brass corners with a stud on every side
                with at((s * x, t * y, LB[2] + u * h)):
                    for n, k in (((1, 0, 0), 0), ((0, 1, 0), 1), ((0, 0, 1), 2)):
                        way = Vector(n) * (s, t, u)[k]
                        size = [.36, .36, .36]
                        size[k] = .07
                        inward = Vector((-s * .07, -t * .07, -u * .07))
                        inward[k] = 0
                        block(tuple(way * (w + .02) + inward), [.5 if q != k else .07 for q in range(3)], "brass:metal", .03)
                        if u > 0 or k < 2:
                            with toward(way * (w + .05) + inward, way):
                                lathe([(.13, 0), (.12, .05), (.07, .09), (0, .1)], "brass:metal", n=9, angle=70)
    with toward((0, y - .02, LB[2]), (0, 1, 0)), at((0, 0, .1)):
        star_plate(.95)
    for s in SIDES:
        with toward((s * (x + .06), 0, LB[2]), (s, 0, 0)), at((0, 0, 0), (0, 0, 0 if s < 0 else 0)):
            star_plate(.82)
    skin_ = lambda px, pz: -y - .012
    yell((0, 1.98), .46, .46, skin_)
    plate([(-.37, 2.18), (-.34, 2.07), (.34, 2.07), (.37, 2.18)], .07, "snow:ceramic", (0, -y - .05, 0), UPRIGHT, .02, 1)
    for s in SIDES:
        with toward((s * .84, -y, 2.24), (0, -1, 0)):
            ball((0, 0, .0), (.24, .18, .035), "coral:skin", n=11)
        brow([(s * .22, -y - .1, 3.5), (s * .5, -y - .12, 3.48), (s * .82, -y - .08, 3.24)])
        lathe([(.14, 0), (.16, .04), (.1, .1)], SLEEVE, (s * (x + w - .02), 0, 2.0), (0, s * 90, 0), n=9, angle=60)
        lathe([(.15, 0), (.17, -.05), (.12, -.1)], SLEEVE, (s * .42, 0, LB[2] - h - w + .03), n=9, angle=60)


# ---------------------------------------------------------------- the umbrella

CANVAS = ("lagoon:cloth", "cream:cloth")
SHAFT = S.join(P([(0, .03, 3.6), (0, 0, 2.55), (0, 0, 1.7), (0, 0, 1.0)], [.4, .52, .3, .2], .25), k=.1)
UMB_EYE = (.31, -.44, 2.5)
TILT = -7


def panel(a0, a1, m, R=2.35, H=1.27, z0=4.0):
    """One bellied piece of canvas between two ribs, with a scalloped rim."""
    rows = []
    for t in np.linspace(.03, 1, 7):
        row = []
        for u in np.linspace(0, 1, 6):
            a, belly = a0 + (a1 - a0) * u, sin(pi * u)
            r = R * sin(t * pi * .47) * (cos((a1 - a0) / 2) / cos((a1 - a0) * (u - .5)) * .35 + .65) * (1 + .02 * belly * t)
            z = z0 - H * (1 - cos(t * pi * .47)) * 1.05 - .1 * belly * sin(pi * t) + .2 * belly * t ** 5
            row.append((r * sin(a), -r * cos(a), z))
        rows.append(row)
    sheet(rows[::-1], .05, m, back=m)


def umbrella():
    with at((0, 0, 3.4), (TILT, 0, 0)), at((0, 0, -3.4)):
        for i in range(8):
            a0, a1 = 2 * pi * (i - .5) / 8, 2 * pi * (i + .5) / 8
            panel(a0, a1, CANVAS[i % 2])
            tip = lambda t: (2.33 * sin(t * pi * .47) * sin(a0), -2.33 * sin(t * pi * .47) * cos(a0), 3.965 - 1.33 * (1 - cos(t * pi * .47)))
            cord([tip(t) for t in (.12, .4, .7, 1)], .03, "trunkD:metal", 4)       # a rib and its stay
            q = tip(.6)
            cord([(.3 * sin(a0), -.3 * cos(a0), 3.1), (.75 * sin(a0), -.75 * cos(a0), 3.27), (q[0], q[1], q[2])], .025, "trunkD:metal", 4)
            ball(tip(1.02), .1, "gold:metal", n=8)
        lathe([(0, 3.9), (.2, 3.94), (.2, 4.02), (.1, 4.06), (.09, 4.18), (.16, 4.26), (.17, 4.36), (.1, 4.45), (0, 4.47)], "gold:metal", n=12, angle=60)
    face, hole = grin(SHAFT, (0, 1.86), .2, .3, .3)
    inside = lambda p: hole(p) - .012
    clay(face, (-.75, -.7, 1.0), (.75, .7, 3.65), "dune:wood", 620, tones((inside, "darkred:skin")), [inside], 90)
    y = partial(front, SHAFT)
    sweep([(.21 * cos(a), (y(.21 * cos(a), 1.87 + .23 * sin(a)) or -.3) + .0, 1.87 + (.12 if sin(a) > 0 else .29) * sin(a)) for a in np.linspace(0, 2 * pi, 13)[:-1]], .035, "trunk:skin", 5, closed=True)
    ball((0, y(0, 1.72) + .06, 1.69), (.12, .1, .06), "pink:skin", (-14, 0, 0), n=8)
    plate([(-.12, 1.97), (-.13, 1.92), (.13, 1.92), (.12, 1.97)], .06, "snow:ceramic", (0, y(0, 1.95) + .07, 0), UPRIGHT, .015, 1)
    for s in SIDES:
        brow([(s * .1, -.68, 2.94), (s * .32, -.72, 2.9), (s * .56, -.56, 2.74)], .055)
        cord([(s * .16, y(s * .16, 2.12), 2.12), (s * .3, y(s * .3, 2.17) or -.2, 2.17), (s * .4, (y(s * .4, 2.3) or -.1), 2.3)], .022, "trunk:skin", 4)
    # the handle, a hook that is its only foot
    lathe([(.19, 1.12), (.23, 1.08), (.23, .98), (.17, .94)], "gold:metal", n=12, angle=60)
    lathe([(.13, 1.0), (.13, .55)], "dune:wood", n=10)
    hook = [(0, 0, .95), (0, 0, .55), (-.03, 0, .3), (-.2, 0, .14), (-.42, 0, .15), (-.58, 0, .32), (-.6, 0, .5)]
    sweep(curve(hook, 3), [float(v) for v in np.interp(np.linspace(0, 1, 19), [0, .2, .8, 1], [.15, .16, .16, .15])], "trunk:wood", 10)
    ball((-.6, 0, .53), (.155, .155, .1), "trunk:wood", n=10)


def umbrella_arm(s):
    """Both hands hold on to the shaft."""
    cord([(s * .22, -.02, 1.75), (s * .58, -.02, 1.68), (s * .72, -.2, 1.42), (s * .52, -.42, 1.24), (s * .3, -.44, 1.24)], .07, SLEEVE, 7, 2)
    with at((s * .3, -.42, 1.24), (0, s * 82, 0)):
        lathe([(.12, .1), (.16, .13), (.17, .04), (.12, -.02)], GLOVE, n=9, angle=70)
    ball((s * .2, -.44, 1.22), (.2, .2, .23), GLOVE, n=10)
    for i in range(3):
        z = 1.36 - .13 * i
        cord([(s * .3, -.6, z), (s * .14, -.66, z), (s * .06, -.54, z)], [.06, .075, .05], GLOVE, 6)
    cord([(s * .26, -.5, 1.38), (s * .16, -.56, 1.47), (s * .06, -.52, 1.46)], [.07, .075, .05], GLOVE, 6)


# ---------------------------------------------------------------- the star

STAR_C = (0, 0, 2.28)
_tips = [(1.56 * sin(2 * pi * i / 5), 0, 2.28 + 1.56 * cos(2 * pi * i / 5)) for i in range(5)]
STAR = S.join(B(STAR_C, (1.1, .9, 1.08)), *[S.rod(STAR_C, t, .9, .36) for t in _tips], k=.28)
STAR_EYE = (.38, -.88, 2.5)


def star():
    c = np.array(STAR_C, np.float32)
    def far(p, rough):
        v = p - c
        a = np.arctan2(v[:, 0], v[:, 2])
        return np.linalg.norm(v[:, [0, 2]], axis=1) + rough * (np.sin(v[:, 1] * 6 + a * 13) + .6 * np.sin(v[:, 1] * 9 - a * 9 + 1))
    burnt, brown, warm = (lambda p: 1.74 - far(p, .03)), (lambda p: 1.58 - far(p, .035)), (lambda p: 1.36 - far(p, .04))
    clay(STAR, (-2.1, -1.1, .4), (2.1, 1.1, 4.4), "yellow:skin", 2700, tones((burnt, "trunk:skin"), (brown, "autumn:skin"), (warm, "bus:skin")), [burnt, brown, warm], 110)
    for i, (a, h, q) in enumerate([(-58, 6, .07), (60, 12, .08), (22, 52, .06), (-20, 58, .07), (52, -36, .07), (-44, -40, .08), (160, 40, .08), (196, 52, .07), (222, 2, .08), (140, -4, .07), (170, -44, .08), (205, -34, .06), (-66, 22, .06), (68, -12, .06), (178, 14, .06)]):
        spot(STAR, STAR_C, a, h, q, "autumn:skin", .12, .03, 7, True)
    skin_ = partial(front, STAR)
    smile((0, 1.98), .3, skin_, .8, .035)
    for s in SIDES:
        blush(STAR, STAR_C, s * 40, -11, (.25, .2))
        brow([(s * .2, skin_(s * .2, 3.04) - .02, 3.03), (s * .42, skin_(s * .42, 3.1) - .03, 3.12), (s * .68, (skin_(s * .68, 3.02) or -.4) - .03, 3.0)], .065)
    for i, (a, h, q) in enumerate([(-66, 27, .05), (68, 25, .045), (0, 66, .04), (10, -42, .045), (-14, -46, .04), (180, 0, .06), (155, 22, .05), (206, 24, .05), (165, -22, .05), (200, -14, .045), (180, 44, .05)]):
        hit, d = around_at(STAR, STAR_C, a, h)                                  # light that comes out of it
        with toward(hit, normal(STAR, hit)):
            plate([(.02, .02), (0, .1), (-.02, .02), (-.1, 0), (-.02, -.02), (0, -.1), (.02, -.02), (.1, 0)][::-1], .04, "g_yellow", (0, 0, .01), (0, 0, i * 31), 0, 1)


# ---------------------------------------------------------------- the crown

GOLD_, BAND, VELVET = "gold:metal", "bus:ceramic", "darkred:velvet"
CR_EYE = (.42, -1.3, 2.16)


def spike(a):
    v = abs(((math.degrees(a) + 45) % 90) - 45) / 45
    return 2.6 + (1.16 if cos(a) > .7 else 1.0) * (1 - v) ** 1.6


def rim(a, z, lift=0):
    """A place on the outside of the band."""
    r = 1.33 + .46 * max(0, (z - 1.1) / 2.4) ** 1.5 + lift
    return Vector((r * sin(a), -r * cos(a), z))


def crown():
    n = 56
    rows = [[rim(pi + 2.004 * pi * i / n, 1.1 + (spike(pi + 2.004 * pi * i / n) - 1.1) * t, -.07) for i in range(n + 1)] for t in (0, .3, .55, .78, 1)]
    sheet(rows, .14, BAND)
    ring = lambda z, lift=0: [rim(2 * pi * i / 36, z, lift) for i in range(36)]
    sweep(ring(1.14, -.03), .12, GOLD_, 7, closed=True), sweep(ring(1.38, -.0), .05, GOLD_, 5, closed=True)
    sweep([rim(2 * pi * i / n, spike(2 * pi * i / n), -.06) for i in range(n)], .095, GOLD_, 5, closed=True)
    puffs = S.join(B((0, 0, 2.6), (1.15, 1.15, .7)), *[B((.78 * sin(a), -.78 * cos(a), 2.72), (.52, .52, .68), (0, 0, 0)) for a in np.linspace(pi / 8, 2 * pi + pi / 8, 9)[:-1]], k=.05)
    clay(puffs, (-1.5, -1.5, 1.95), (1.5, 1.5, 3.7), VELVET, 600, None, (), 70)
    lathe([(.13, 3.28), (.12, 3.36), (0, 3.4)], GOLD_, n=9)
    for k in range(4):
        a = pi / 2 * k
        p = rim(a, spike(a) + .16, -.02)
        lathe([(.12, -.24), (.17, -.2), (.1, -.14)], GOLD_, tuple(p), n=9, angle=60), ball(tuple(p + Vector((0, 0, .05))), .29, GOLD_, n=13)

    def gem(a, z, w, h, m):
        p = rim(a, z)
        way = (rim(a, z + .1) - rim(a, z - .1)).normalized()
        out = Vector((sin(a), -cos(a), 0))
        out = (out - way * out.dot(way)).normalized()
        with toward(p, out), at((0, 0, 0), (0, 0, math.degrees(0))):
            # the track quaternion keeps Y up, so w lies along the band
            with at((0, 0, .03), (0, 0, 0), (w, h, 1)):
                lathe([(1.0, -.08), (1.34, -.04), (1.34, .05), (1.16, .1), (1.02, .05)], GOLD_, n=12, angle=50)
                lathe([(1.02, 0), (.94, .11), (.6, .19), (0, .2)], m, n=8, angle=20)
    gem(0, 3.05, .2, .29, "darkred:eye"), gem(pi, 3.02, .13, .19, "royal:eye"), gem(pi, 2.05, .27, .34, "darkred:eye")
    for s in SIDES:
        gem(s * pi / 2, 3.02, .13, .19, "darkred:eye"), gem(s * pi / 3, 2.0, .2, .3, "royal:eye"), gem(s * pi * .74, 2.0, .2, .3, "royal:eye")

    def scroll(a, z, turn, size=1.0, s=1):
        """A relief curl on the band, beginning in the open and rolling itself up."""
        pts = []
        for t in np.linspace(0, 1, 8):
            q, r = 4.9 * t, .27 * size * (1 - .78 * t)
            u, v = r * cos(q) * s, r * sin(q)
            pts.append(rim(a + (u * cos(turn) - v * sin(turn)) / 1.5, z + u * sin(turn) + v * cos(turn), .012))
        cord(pts, [.02] + [.042 * size] * 6 + [.05], GOLD_, 4)
    for k in (1, 2, 3):
        for s in SIDES:
            a = pi / 2 * k
            scroll(a + s * .27, 2.58, .3 * s, 1.15, s)
    for s in SIDES:
        scroll(s * .5, 2.62, .3 * s, .8, s)
    for i in range(16):                                                         # studs around the foot
        a = 2 * pi * (i + .5) / 16
        with toward(rim(a, 1.26, 0), (sin(a), -cos(a), 0)):
            lathe([(.045, 0), (.03, .04), (0, .05)], GOLD_, n=6, angle=80)
    wall = lambda x, z: -math.sqrt(max(.01, (1.33 + .46 * max(0, (z - 1.1) / 2.4) ** 1.5) ** 2 - x * x))
    line([(-.42, 1.6), (-.2, 1.53), (.08, 1.52), (.36, 1.6), (.56, 1.76)], .05, "trunkD:skin", wall, 5, 2)
    cord([(.5, wall(.5, 1.84), 1.85), (.6, wall(.6, 1.78) - .01, 1.78), (.63, wall(.63, 1.68), 1.68)], .025, "trunkD:skin", 4)
    for s in SIDES:
        x = s * .84
        with toward((x, wall(x, 1.75), 1.75), (x, wall(x, 1.75), 0)):
            ball((0, 0, -.01), (.15, .11, .03), "coral:skin", n=10)
    brow([(-.14, -1.55, 2.54), (-.42, -1.58, 2.64), (-.78, -1.42, 2.6)], .075), brow([(.14, -1.55, 2.56), (.42, -1.6, 2.72), (.78, -1.44, 2.7)], .075)
    disc = [(0, 1.12), (1.28, 1.12)]                                            # closed from below, dark like the inside
    lathe(disc[::-1], "coonD:skin", n=24)


MODELS_D = {
    "LuckyBlock_Body": lucky, "LuckyBlock_Eyes": partial(eyes, LB_EYE, .46, (.0, .04), 6), "LuckyBlock_Lids": partial(lids, LB_EYE, .46, "yellow:skin", 6),
    "Umbrella_Body": umbrella, "Umbrella_Eyes": partial(eyes, UMB_EYE, .31, (.0, .1), 12), "Umbrella_Lids": partial(lids, UMB_EYE, .31, "dune:skin", 12),
    "Star_Body": star, "Star_Eyes": partial(eyes, STAR_EYE, .37, (.0, -.1), 10), "Star_Lids": partial(lids, STAR_EYE, .37, "orange:skin", 10, 46, .9, 4),
    "Crown_Body": crown, "Crown_Eyes": partial(eyes, CR_EYE, .4, (.35, -.08), 16), "Crown_Lids": partial(lids, CR_EYE, .4, "dune:skin", 16, 46, .9, 6),
}
for s_, k_ in ((1, "L"), (-1, "R")):
    MODELS_D.update({f"LuckyBlock_Wing{k_}": partial(arm, s_, 1.5, 2.0, m=SLEEVE), f"LuckyBlock_Leg{k_}": partial(boot, s_, 1.1, SLEEVE), f"Umbrella_Wing{k_}": partial(umbrella_arm, s_),
                     f"Star_Wing{k_}": partial(arm, s_, 1.18, 1.85, m=SLEEVE), f"Star_Leg{k_}": partial(boot, s_, 1.35, SLEEVE),
                     f"Crown_Wing{k_}": partial(arm, s_, 1.4, 1.85, m=SLEEVE), f"Crown_Leg{k_}": partial(boot, s_, 1.2, SLEEVE)})


if __name__ == "__main__":
    build(MODELS_D)
