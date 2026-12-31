"""Five things to catch from Concept_Targets4_A.png: a hot potato, a nest egg, a unicorn, a teddy and a toy car.

Feet on z 0, front towards -Y, one stud per unit. The joints are in src/run/shared/PetArt.luau. Arms hang, the game lifts them.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave5b.py [names]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave5 import *  # noqa: F403

SLEEVE, GLOVE, BOOT, SOLE = "ink:rubber", "snow:skin", "trunk:leather", "coonD:rubber"


def glove(s, open_=True, r=.21):
    """A cartoon glove that hangs from the origin, thumb to the front."""
    lathe([(r * .62, .06), (r * .8, .09), (r * .84, .0), (r * .66, -.05)], GLOVE, n=10, angle=70)
    ball((0, 0, -r * .95), (r * .78, r * 1.05, r * 1.0), GLOVE, n=10)
    for i in range(3):
        y = (i - 1) * r * .66
        tip = (0, y * 1.5, -r * 2.75 + abs(i - 1) * r * .3) if open_ else (-s * r * .75, y * 1.1, -r * 1.5)
        cord([(s * r * .1, y, -r * 1.3), (s * r * .2, y * 1.25, -r * 2.05), tip], [r * .4, r * .43, r * .34], GLOVE, 6)
    cord([(0, -r * .7, -r * .5), (-s * r * .1, -r * 1.35, -r * 1.05), (-s * r * .2, -r * 1.4, -r * 1.6)], [r * .42, r * .4, r * .3], GLOVE, 6)


def arm(s, x, z, y=0, open_=True, long=1.0, m=SLEEVE):
    """A thin arm that hangs from its joint."""
    pts = [(s * (x - .12), y, z), (s * (x + .22), y, z - .12), (s * (x + .4), y - .03, z - .45 * long), (s * (x + .36), y - .12, z - .85 * long)]
    cord(pts, .085, m, 7, 2)
    with at((s * (x + .36), y - .13, z - .92 * long), (-8, 0, 0)):
        glove(s, open_)


def boot(s, top=1.3, m=SLEEVE, x=.42):
    """A thin leg and a round boot with a sole and a cuff."""
    cord([(s * x, 0, top), (s * x, .01, .8), (s * x, .02, .42)], .1, m, 7)
    with at((s * x, -.08, 0), (0, 0, s * 7)):
        skin([(0, 0, z, w, d) for z, w, d in ((0, .29, .46), (.03, .32, .49), (.1, .32, .49), (.12, .28, .45))], SOLE, n=12, angle=50)
        form = S.join(B((0, -.16, .22), (.31, .34, .24)), B((0, .16, .32), (.25, .26, .26)), k=.14)
        clay(inter(form, plane((0, 0, .09), (0, 0, -1)), k=.01), (-.45, -.65, .05), (.45, .6, .7), BOOT, 150, None, (), 40)
        lathe([(.19, .5), (.23, .53), (.23, .6), (.18, .62)], BOOT, (0, .12, 0), n=10, angle=70)


def crack(form, c, pts, r, m, k=4, lift=.0):
    """A line over a form through places seen from c, (turn from the front, height angle)."""
    path = [around_at(form, c, a, h)[0] for a, h in pts]
    cord([Vector(p) + normal(form, p) * lift for p in path if p], [r * .5] + [r] * (len([p for p in path if p]) - 2) + [r * .4], m, k)


def stitch(form, p, way, long=.2, r=.022, m="straw:cloth"):
    """A short thread that lies on a form at p, along way."""
    up = normal(form, p)
    way = Vector(way)
    way = (way - up * way.dot(up)).normalized()
    cord([Vector(p) - way * long / 2 - up * .02, Vector(p) + up * .035, Vector(p) + way * long / 2 - up * .02], r, m, 4)


# ---------------------------------------------------------------- the hot potato

PEEL, MASH = "autumn:skin", "noteY:cloth"
_r = random.Random(4)
_bumps = []
for _i in range(22):
    _h, _a = -48 + 82 * ((_i * .755) % 1), _i * 137.5
    if abs((_a + 180) % 360 - 180) > 42 or _h < -30:
        _d = Vector((cos(rad(_h)) * sin(rad(_a)), -cos(rad(_h)) * cos(rad(_a)), sin(rad(_h))))
        _bumps.append(B((_d.x * 1.56, _d.y * 1.32, 2.0 + _d.z * 1.36), .13 + .07 * _r.random()))
SPUD = S.join(S.both(B((0, 0, 2.0), (1.6, 1.36, 1.42)), lambda p: p[:, 2] - 3.0 - .05 * np.sin(p[:, 0] * 5 + p[:, 1] * 4), .12), *_bumps, k=.12)
SPUD_C, SPUD_EYE = (0, 0, 2.0), (.42, -1.12, 2.55)


def potato():
    face, hole = grin(SPUD, (0, 1.72), .5, .4, .4)
    y = front(SPUD, 0, 1.72)
    frown = inter(B((0, y - .02, 1.58), (.56, .42, .56)), plane((0, 0, 1.36), (0, 0, -1)), k=.1)
    face = S.cut(SPUD, frown, k=.05)
    inside = lambda p: frown(p) - .02
    clay(face, (-1.85, -1.6, .4), (1.85, 1.6, 3.2), PEEL, 1250, tones((inside, "darkred:skin")), [inside], 100)
    sweep([(.59 * cos(a), (front(SPUD, .59 * cos(a), 1.6 + .56 * sin(a)) or y) + .0, 1.6 + .56 * sin(a)) for a in np.linspace(-.42, pi + .42, 11)], .05, "trunk:skin", 5, angle=80)
    ball((0, y + .14, 1.46), (.36, .22, .13), "pink:skin", (-14, 0, 0), n=10)
    plate([(-.24, 2.06), (-.27, 1.93), (.27, 1.93), (.24, 2.06)], .1, "snow:ceramic", (0, y + .12, 0), UPRIGHT, .03, 1)
    mash = S.join(B((0, 0, 3.0), (1.32, 1.12, .34)), *[B((1.12 * sin(a), -.95 * cos(a), 3.0 + .06 * sin(3 * a)), .27 + .05 * sin(5 * a)) for a in np.linspace(0, 2 * pi, 12)[:-1]],
                  *[B((.6 * sin(a), -.5 * cos(a), 3.28), .34) for a in np.linspace(.4, 2 * pi + .4, 6)[:-1]], k=.09)
    clay(mash, (-1.5, -1.4, 2.6), (1.5, 1.4, 3.75), MASH, 750, None, (), 80)
    with at((0, -.02, 3.68), (4, -5, 18)):
        block((0, 0, 0), (.85, .72, .26), "yellow:ceramic", .07)
    for s, y_ in ((-1, .1), (1, .2)):
        cord([(s * .8, y_, 3.4), (s * .95, y_, 3.62), (s * .76, y_, 3.86), (s * .98, y_, 4.12), (s * .84, y_, 4.4), (s * .92, y_, 4.6)], [.05, .1, .12, .11, .08, .02], "snow:cloth", 6, 2)
    c = SPUD_C
    for s in SIDES:
        a = 180 - 180 * s                                                      # the glowing cracks
        for pts, r in (([(38, 22), (46, 10), (55, 15), (66, 1), (76, 5), (88, -10)], .065), ([(55, 15), (58, 28)], .05), ([(66, 1), (60, -14)], .05),
                       ([(108, 26), (118, 12), (130, 16), (142, 0), (156, 4)], .065), ([(130, 16), (134, 28)], .05), ([(34, -34), (42, -24), (50, -30)], .055)):
            path = [(s * a, h) for a, h in pts]
            crack(SPUD, c, path, r * 1.75, "coral:skin", 4, -.03), crack(SPUD, c, path, r * .8, "g_yellow", 4, .055)
        x, ey, z = SPUD_EYE
        cord([(s * .22, -1.36, 3.05), (s * .45, -1.36, 3.14), (s * .72, -1.2, 3.0)], [.04, .07, .035], "trunkD:cloth", 5, 2)
    for a, h, q in [(180, -20, .16), (150, 28, .13), (205, -36, .17), (95, 24, .14), (-95, 26, .14), (120, -28, .16), (-125, -30, .15), (20, -40, .12), (-15, -46, .1), (170, 40, .12), (180, 8, .2), (160, -10, .12), (-160, 24, .15), (70, -26, .17), (-72, -24, .18), (84, 14, .12), (-100, -4, .15), (100, -12, .16), (-34, -10, .08), (36, -8, .07)]:
        spot(SPUD, c, a, h, q * 1.15, "trunk:skin", .1, .03, 8)


def eyes(e, r, look=(0, 0), turn=10, **more):
    for s in SIDES:
        orb((s * e[0], e[1], e[2]), r, (look[0] - s * .1, look[1]), s * turn, **more)


def lids(e, r, m, turn=10, drop=0, flat=.9, tilt=0, big=1.1):
    for s in SIDES:
        cap((s * e[0], e[1], e[2]), r, m, s * turn, flat, drop, big, 12, s * tilt)


# ---------------------------------------------------------------- the nest egg

SHELL = "birch:skin"
EGG = S.join(B((0, 0, 2.05), (1.38, 1.38, 1.4)), B((0, 0, 2.75), (1.08, 1.08, 1.27)), k=.5)
EGG_C, EGG_EYE = (0, 0, 2.25), (.4, -1.24, 2.85)
EGG_DOTS = [(-42, 52, "glazeL"), (4, 60, "noteY"), (48, 50, "glazeL"), (92, 40, "pink"), (-88, 34, "pink"), (62, 8, "violet"), (-66, -4, "tomato"), (34, -36, "noteY"), (-30, -40, "green"), (0, -50, "lilac"),
            (72, -28, "green"), (-78, -34, "lilac"), (108, 4, "noteY"), (-112, 10, "glazeL"), (128, 44, "lilac"), (118, -36, "tomato"), (-120, -30, "noteY"), (172, 70, "tomato"), (216, 54, "green"),
            (140, 14, "glazeL"), (212, 10, "pink"), (150, -46, "lilac"), (200, -48, "green")]


def nest_egg():
    face, hole = grin(EGG, (0, 2.42), .36, .34, .3)
    inside = lambda p: hole(p) - .015
    round_ = []                                                                # the dots are painted into the shell itself
    for i, (a, h, m) in enumerate(EGG_DOTS):
        c, r = np.array(around_at(EGG, EGG_C, a, h)[0], np.float32), .27 + .035 * (i % 3)
        round_.append((lambda p, c=c, r=r: np.linalg.norm(p - c, axis=1) - r, m + ":skin"))
    every = lambda p: np.minimum.reduce([f(p) for f, _ in round_])
    clay(face, (-1.6, -1.6, .5), (1.6, 1.6, 4.2), SHELL, 3300, tones((inside, "darkred:skin"), *round_), [inside, every], 130)
    y = front(EGG, 0, 2.3)
    ball((0, y + .08, 2.28), (.22, .16, .1), "pink:skin", (-16, 0, 0), n=10)
    skin_ = partial(front, EGG)
    line([(-.42, 2.62), (-.36, 2.57), (0, 2.55), (.36, 2.57), (.42, 2.62)], .03, "coral2:skin", skin_, 5, 2)
    for s in SIDES:
        hit, d = around_at(EGG, (0, 0, 2.55), s * 36, 0)
        with toward(hit, normal(EGG, hit)):
            ball((0, 0, -.015), (.19, .15, .055), "pink:skin", n=10)
        cord([(s * q, front(EGG, s * q, z_), z_) for q, z_ in ((.3, 3.3), (.42, 3.36), (.54, 3.31))], .028, "sandstoneD:skin", 5)
    for h, w in ((28, 40), (2, 48), (-26, 40)):                                # three cracks on the back that wait
        n = 9
        crack(EGG, EGG_C, [(180 - w + 2 * w * i / n, h + (6 if i % 2 else -5)) for i in range(n + 1)], .032, "trunkD:skin", 4, .008)
    for s in SIDES:                                                            # sleeves meet the shell
        with at((s * 1.33, 0, 2.1), (0, s * 90, 0)):
            lathe([(.13, 0), (.15, .04), (.11, .08)], SLEEVE, n=9, angle=60)


def egg_eyes():
    x, y, z = EGG_EYE
    for s in SIDES:
        with at((s * x, y, z), (6, 0, s * 18)):
            ball((0, 0, 0), (.15, .07, .24), "ink:eye", n=12)
            ball((-.045, -.06, .1), (.05, .025, .065), "snow:eye", n=7), ball((.05, -.06, -.1), (.025, .02, .03), "snow:eye", n=5)


# ---------------------------------------------------------------- the unicorn

HIDE, HOOF = "ceramic:skin", "trunk:leather"
MANE = ("pink:skin", "lilac:skin", "noteB:skin", "mint:skin", "noteY:skin")
UNI_EYE = (.46, -2.06, 3.2)


def lock(pts, r, m, k=6):
    cord(pts, [r * .55, r, r * 1.05, r * .85, r * .15] if len(pts) == 5 else [r * .55, r, r * .9, r * .15], m, k, 2)


def unicorn_body():
    form = S.join(B((0, .1, 1.72), (.98, 1.42, .82)), B((0, -.85, 1.85), (.86, .7, .85)), B((0, 1.0, 1.75), (.92, .62, .82)), P([(0, -.95, 2.1), (0, -1.1, 2.6)], [.68, .55]), k=.35)
    clay(form, (-1.2, -1.9, .7), (1.2, 1.8, 3.2), HIDE, 620, None, (), 80)


def unicorn_head():
    form = S.join(B((0, -1.35, 3.2), (.98, .86, .86)), B((0, -2.0, 2.8), (.68, .54, .47)), B((0, -1.15, 2.55), (.6, .55, .5)), k=.3)
    clay(form, (-1.1, -2.7, 2.0), (1.1, -.3, 4.2), HIDE, 620, None, (), 80)
    y = partial(front, form)
    smile((0, 2.7), .32, y, .8, .03)
    for s in SIDES:
        ball((s * .2, y(s * .2, 2.98) + .01, 2.98), (.05, .03, .06), "coral2:skin", n=7)
        hit, d = around_at(form, (0, -1.6, 2.85), s * 50, 0)
        with toward(hit, normal(form, hit)):
            ball((0, 0, -.01), (.19, .17, .035), "pink:skin", n=9)
        with at((s * .74, -1.28, 4.1), (0, s * 24, s * -18)):                  # the ears
            ball((0, 0, .1), (.27, .15, .46), HIDE, n=10), ball((0, -.09, .1), (.16, .09, .33), "pink:skin", n=8)
        # two sweeps of the fringe and the long locks at each side
        for i, (x, w) in enumerate(((.2, .2), (.42, .2), (.66, .19))):
            lock([(s * .06, -1.55 + .16 * i, 4.02), (s * (x + .15), -1.92 + .22 * i, 4.0 - .04 * i), (s * (x + .42), -1.85 + .3 * i, 3.62), (s * (x + .52), -1.62 + .3 * i, 3.2), (s * (x + .42), -1.6 + .3 * i, 2.85)], w, MANE[(i + (s < 0)) % 5])
        for i in range(5):
            b = -1.05 + .24 * i
            lock([(s * .12, b, 4.02 - .1 * i), (s * .85, b + .05, 3.8 - .12 * i), (s * (1.14 - .04 * i), b + .1, 3.05 - .12 * i), (s * (1.04 - .02 * i), b + .02, 2.4 - .08 * i), (s * (1.42 - .03 * i), b - .18, 2.0 - .05 * i)], .25, MANE[(i + 2 + 2 * (s < 0)) % 5])
    for i in range(5):                                                         # down the neck behind
        q = i - 2
        lock([(.12 * q, -.8 - .04 * abs(q), 4.05), (.3 * q, -.28 - .06 * abs(q), 3.72), (.34 * q, -.08 - .05 * abs(q), 3.0), (.3 * q, .05, 2.55), (.36 * q, .32, 2.38)], .25, MANE[(i * 2 + 1) % 5])
    with at((0, -1.72, 3.98), (14, 0, 0)):                                     # the horn, wound like a candle
        rows = []                                                              # each turn bulges and steps in, so it reads as wound
        for i in range(5):
            r, z = .27 - .048 * i, .19 * i
            rows += [(r * .86, z), (r, z + .07), (r * .93, z + .15)]
        spin([(.2, -.12)] + rows + [(.02, 1.02)], "gold:metal", 11, lambda a, j, z: (0, .035 * sin(a)))


def unicorn_eyes(m=None):
    x, y, z = UNI_EYE
    for s in SIDES:
        if m:
            cap((s * x, y, z), .29, HIDE, s * 16, .8, 0, 1.12, 11)
        else:
            orb((s * x, y, z), .29, (-s * .12, .02), s * 16, .72, "coonD:eye", .86, .62, 13)
            ball((s * x - .06, y - .235, z + .12), (.075, .03, .085), "snow:eye", n=7)


def unicorn_tail():
    for i in range(6):
        a = 2 * pi * i / 6
        u, w = .2 * cos(a), .16 * sin(a)
        lock([(u * .5, 1.38, 2.05 + w * .5), (u * 1.5 - .12, 1.95, 2.46 + w * 2), (u * 2.1 - .45, 2.42, 1.85 + w * 1.6), (u * 1.9 - .8, 2.5 + .25 * w, .95 + w), (u * 2.4 - 1.5, 2.75 + w, .75 + .9 * w)], .3, MANE[i % 5], 7)


def unicorn_paw(s, front_):
    x, y = s * .65 if front_ else s * .65, -.75 if front_ else .9
    clay(S.join(P([(x, y, 1.35), (x, y - .02, .75), (x, y, .3)], [.42, .33, .36], .1), B((x, y, 1.35), (.44, .48, .4)), k=.1), (x - .6, y - .6, .2), (x + .6, y + .6, 1.85), HIDE, 170, None, (), 50)
    skin([(x, y - .02, z, r, r * 1.04) for z, r in ((0, .43), (.06, .46), (.28, .42), (.4, .385), (.42, .34))], HOOF, n=14, angle=50)


# ---------------------------------------------------------------- the teddy

PLUSH, SNOUT = "woodM:fur", "bone:fur"
TED_HEAD = S.join(B((0, -.05, 2.95), (1.28, 1.08, 1.08)), B((0, -.35, 2.65), (1.12, .85, .75)), k=.3)
TED_BODY = S.join(B((0, 0, 1.3), (1.06, .9, .95)), B((0, -.05, .95), (1.12, .95, .62)), k=.3)
TED = S.join(TED_HEAD, TED_BODY, k=.08)
TED_EYE = (.48, -1.05, 2.98)


def sewn(form, c, a, h, size, m, thread="straw:cloth", n=8, bands_=None):
    """A piece of cloth with stitches around it."""
    spot(form, c, a, h, size, m, .06, .05, 12)
    hit, d = around_at(form, c, a, h)
    up = normal(form, hit)
    side = up.cross(Vector((0, 0, 1))).normalized()
    top = side.cross(up)
    def lie(u, v):
        p = Vector(hit) + side * u + top * v
        on = S.touch(form, tuple(p + up * .6), tuple(-up), 1.3)
        return Vector(on) if on else None
    if bands_:
        for q in (-.45, 0, .45):
            for turn in (0, 1):
                pts = [lie(*((q * size, t * size * .85) if turn else (t * size * .85, q * size))) for t in (-1, -.5, 0, .5, 1)]
                cord([p + up * .06 for p in pts if p], .035, bands_[turn], 4)
    for i in range(n):
        q = 2 * pi * (i + .5) / n
        p = lie(cos(q) * size * .98, sin(q) * size * .98)
        if p:
            stitch(form, p, side * cos(q) + top * sin(q), .24, .028, thread)


def teddy():
    clay(TED_HEAD, (-1.5, -1.4, 1.7), (1.5, 1.3, 4.2), PLUSH, 560, None, (), 84)
    clay(TED_BODY, (-1.4, -1.2, .2), (1.4, 1.2, 2.4), PLUSH, 330, None, (), 70)
    for s in SIDES:
        hit, d = around_at(TED_HEAD, (0, -.05, 2.6), s * 44, -2)
        with toward(hit, normal(TED_HEAD, hit)):
            ball((0, 0, 0), (.17, .15, .03), "brick:fur", n=9)
        ball((s * 1.02, .05, 3.78), (.46, .26, .46), PLUSH, (0, 0, s * -12), 13), ball((s * 1.03, -.12, 3.78), (.31, .16, .31), "trunk:fur", (0, 0, s * -12), 11)
    ball((0, -1.12, 2.62), (.5, .34, .36), SNOUT, n=14)
    snout = B((0, -1.12, 2.62), (.5, .34, .36))
    y = partial(front, snout)
    ball((0, -1.47, 2.8), (.17, .1, .11), "trunkD:leather", n=10)
    line([(0, 2.72), (0, 2.6)], .022, "coonD:cloth", y, 4, 1)
    smile((0, 2.55), .21, y, .9, .025)
    # the seam from the brow over the head and down the back
    seam = [(0, 40 + 10 * i) for i in range(1, 14)]
    path = [around_at(TED_HEAD, (0, -.05, 2.95), 0 if h <= 90 else 180, h if h <= 90 else 180 - h)[0] for _, h in seam]
    cord([Vector(p) + normal(TED_HEAD, p) * .01 for p in path], .03, "trunkD:cloth", 4)
    for p in path[::2]:
        stitch(TED_HEAD, p, (1, 0, 0), .26, .026)
    low = [S.touch(TED_BODY, (0, 4, z), (0, -1, 0), 8) for z in (1.95, 1.65, 1.35, 1.05, .8)]
    cord([Vector(p) + Vector((0, .01, 0)) for p in low], .03, "trunkD:cloth", 4)
    for p in low[:4]:
        stitch(TED_BODY, p, (1, 0, 0), .24, .026)
    belly = [S.touch(TED_BODY, (0, -4, z), (0, 1, 0), 8) for z in (1.6, 1.3, 1.0, .75)]
    cord([Vector(p) - Vector((0, .01, 0)) for p in belly], .03, "trunkD:cloth", 4)
    for p in belly:
        stitch(TED_BODY, p, (1, 0, 0), .2, .024)
    sewn(TED_HEAD, (0, -.05, 2.95), 38, 48, .4, "glazeL:cloth"), sewn(TED_HEAD, (0, -.05, 2.95), 212, 40, .36, "glazeL:cloth")
    plaid = ("darkred:cloth", "cream:cloth")
    sewn(TED_BODY, (0, 0, 1.2), -52, -4, .36, "red:cloth", bands_=plaid), sewn(TED_BODY, (0, 0, 1.2), 46, -6, .32, "yellow:cloth")
    sewn(TED_BODY, (0, 0, 1.2), 140, 0, .34, "red:cloth", bands_=plaid), sewn(TED_BODY, (0, 0, 1.2), 222, 0, .3, "yellow:cloth")
    ball((0, .98, .82), .25, PLUSH, n=11)
    bare = lambda x, y_, z: (y_ < -.55 and 2.1 < z < 3.45 and abs(x) < .95) or abs(x) < .14
    pelt(TED_HEAD, (0, -.05, 2.95), (1.28, 1.1, 1.1), 84, .3, .19, PLUSH, bare, 66, .5, 4)
    pelt(TED_BODY, (0, 0, 1.3), (1.1, .95, 1.0), 46, .28, .18, PLUSH, lambda x, y_, z: abs(x) < .14 or z > 1.95 or z < .5 or (.7 < z < 1.65 and abs(x) > .3), 66, .5, 4)


def teddy_eyes():
    for s in SIDES:
        hit, d = around_at(TED_HEAD, (0, -.05, TED_EYE[2]), s * 27, 1)
        with toward(Vector(hit) + d * .03, d), at((0, 0, 0), (0, 0, 0), 1.2):
            lathe([(.2, -.1), (.27, 0), (.25, .07), (.18, .06), (.15, .03), (0, .03)], "ink:plastic", n=14, angle=50)
            for i in range(4):
                a = pi / 4 + pi / 2 * i
                ball((.065 * cos(a), .065 * sin(a), .035), (.026, .026, .012), "felt:plastic", n=5)
            for q in SIDES:
                cord([(-.06, q * .065, .045), (.06, -q * .065, .05)], .016, "straw:cloth", 4)


def teddy_arm(s):
    form = S.join(P([(s * .92, -.05, 2.0), (s * 1.2, -.5, 1.68), (s * .82, -1.0, 1.72), (s * .36, -1.2, 1.9)], [.3, .33, .31, .27], .15), B((s * .33, -1.22, 1.92), (.31, .27, .27)), k=.1)
    clay(form, (min(s * .0, s * 1.7), -1.7, 1.1), (max(s * .0, s * 1.7), .5, 2.5), PLUSH, 260, None, (), 60)
    pelt(form, (s * .85, -.7, 1.8), (.8, .8, .5), 18, .24, .15, PLUSH, None, 66, .5, 4)


def teddy_leg(s):
    clay(P([(s * .47, -.02, .9), (s * .47, -.04, .35)], [.4, .38], .1), (s * .47 - .6, -.6, .2), (s * .47 + .6, .6, 1.4), PLUSH, 90, None, (), 40)
    with at((s * .5, -.16, 0), (0, 0, s * 8), (1.42, 1.32, 1.05)):
        skin([(0, 0, z, w, d) for z, w, d in ((0, .3, .46), (.03, .33, .49), (.1, .33, .49), (.12, .29, .45))], SOLE, n=13, angle=50)
        form = S.join(B((0, -.16, .22), (.3, .33, .24)), B((0, .14, .28), (.28, .28, .26)), k=.14)
        clay(inter(form, plane((0, 0, .1), (0, 0, -1)), k=.02), (-.45, -.65, .05), (.45, .6, .7), "coonD:leather", 150, None, (), 40)


# ---------------------------------------------------------------- the toy car

CARRED, TRIM, PANE = "red:rustpaint", "brass:metal", "glazeL:ceramic"
WHEEL = {"F": -1.05, "B": 1.19}
CAR = S.join(S.block((0, .1, 1.05), (1.9, 3.7, .75), .3), B((0, -1.0, 1.24), (.86, 1.08, .5)), B((0, 1.45, 1.22), (.9, .75, .5)), k=.18)
CAR = S.join(CAR, *[B((s * 1.12, y, .92), (.44, .86, .62)) for s in SIDES for y in WHEEL.values()], S.block((0, .1, .72), (2.5, 1.4, .3), .12), k=.08)
CABIN = S.both(S.block((0, .42, 1.95), (1.95, 2.0, 1.6), .42), lambda p: np.maximum(np.abs(p[:, 0]) + .28 * (p[:, 2] - 1.6) - .95, np.abs(p[:, 1] - .42) + .42 * (p[:, 2] - 1.6) - 1.02), .1)
CABIN = S.join(CABIN, B((0, .42, 2.5), (.78, .8, .4)), k=.12)
CAR = S.join(CAR, CABIN, k=.07)
CAR = S.cut(CAR, *[S.pipe((s * 1.4, y, .52), .64, 1.0, 0) for s in SIDES for y in WHEEL.values()], k=.05)
CAR_EYE = (.9, -1.98, 1.45)


def car():
    y = front(CAR, 0, 1.12)
    hole = inter(B((0, y, 1.24), (.5, .4, .38)), plane((0, 0, 1.33), (0, 0, 1)), k=.06)
    body_ = S.cut(CAR, hole, k=.04)
    inside = lambda p: hole(p) - .015
    clay(body_, (-1.75, -2.1, .3), (1.75, 2.3, 2.85), CARRED, 2500, tones((inside, "coonD:skin")), [inside], 120)
    ball((0, y + .24, 1.0), (.32, .2, .12), "pink:skin", (-14, 0, 0), n=10)
    plate([(-.38, 1.34), (-.34, 1.2), (.34, 1.2), (.38, 1.34)], .08, "snow:ceramic", (0, front(CAR, 0, 1.32) + .14, 0), UPRIGHT, .025, 1)
    skin_ = partial(front, CAR)
    def onside(x, u, way, lift=0):                                              # a place on the front, the back or a side
        o, d = {"f": ((x, -5, u), (0, 1, 0)), "b": ((x, 5, u), (0, -1, 0)), "l": ((5, x, u), (-1, 0, 0)), "r": ((-5, x, u), (1, 0, 0))}[way]
        return Vector(S.touch(CAR, o, d, 9)) - Vector(d) * lift
    def frame(outline, way, r=.035):
        low, top = [q for q in outline if q[1] < 2], [q for q in outline if q[1] > 2]
        a, b, c_, d = min(low), max(low), max(top), min(top)
        grid = [[onside((a[0] + (d[0] - a[0]) * v) * (1 - t) + (b[0] + (c_[0] - b[0]) * v) * t, 1.86 + .56 * v, way, .02) for t in np.linspace(0, 1, 6)] for v in (0, .33, .67, 1)]
        sheet(grid, .03, PANE)
        edge = grid[0] + [r_[-1] for r_ in grid[1:]] + grid[-1][-2::-1] + [r_[0] for r_ in grid[2:0:-1]]
        sweep(edge, r, TRIM, 4, closed=True, angle=80)
    pane = lambda w, w2: [(-w, 1.86), (0, 1.86), (w, 1.86), (w2, 2.42), (0, 2.42), (-w2, 2.42)]
    frame(pane(.68, .615), "f"), frame(pane(.62, .555), "b")
    for q in "lr":
        frame([(-.24, 1.86), (.41, 1.86), (.41, 2.42), (-.04, 2.42)], q), frame([(.51, 1.86), (1.08, 1.86), (.88, 2.42), (.51, 2.42)], q)
    for s in SIDES:
        with toward((s * .9, -1.86, 1.45), (s * .06, -1, .04)):                 # the lamps it looks with
            lathe([(.0, -.66), (.3, -.5), (.42, -.12), (.46, .05), (.44, .12), (.37, .1), (.36, .02), (0, .02)], [CARRED, CARRED, CARRED, TRIM, TRIM, TRIM, "noteY:eye"], n=18, angle=45)
        with toward((s * 1.02, 2.0, 1.2), (s * .35, 1, .1)):                    # rear lamps
            lathe([(.2, -.08), (.21, .05), (.17, .07), (.12, .12), (0, .15)], [TRIM, TRIM, "red:eye", "red:eye"], n=12, angle=50)
        block((s * 1.0, .62, 1.62), (.08, .26, .07), TRIM, .02)
        for yy in (-.62, .5):
            pts = [S.touch(CAR, (s * 5, yy, z), (-s, 0, 0), 9) for z in (1.68, 1.35, 1.0, .78)]
            cord([p for p in pts if p], .018, "coonD:paint", 4)
    for yy, d in ((-2.02, -1), (2.12, 1)):                                      # bumpers
        path = [(-1.5, yy - d * .5, .72), (-1.42, yy - d * .12, .72), (-.9, yy + d * .06, .72), (0, yy + d * .1, .72), (.9, yy + d * .06, .72), (1.42, yy - d * .12, .72), (1.5, yy - d * .5, .72)]
        sweep(path, 1, "straw:rustpaint", section=[(-.05, -.12), (.05, -.12), (.07, 0), (.05, .12), (-.05, .12), (-.07, 0)], angle=50)
        for s in SIDES:
            block((s * .62, yy + d * .14, .74), (.17, .16, .4), "straw:rustpaint", .05)
    for i in range(4):
        block((0, 2.02 - .02 * i, 1.12 + .1 * i), (.8, .06, .04), "darkred:paint", .012, (-18, 0, 0))
    z0 = S.touch(CAR, (0, .42, 5), (0, 0, -1), 6)[2]                            # the key
    lathe([(.26, -.04), (.24, .05), (.1, .1), (.09, .42), (0, .44)], TRIM, (0, .42, z0), n=12, angle=50)
    for s in SIDES:
        torus((s * .4, .42, z0 + .56), .25, .095, TRIM, UPRIGHT, 16, 6)
    block((0, .42, z0 + .5), (.36, .15, .24), TRIM, .04)
    for a, b, c_, q in [(-.4, -3, 1.75, .1), (.5, -3, .98, .08), (-.6, 3, 1.45, .11), (.35, 3, 1.62, .08)]:
        hit = S.touch(CAR, (a, b * 2, c_), (0, -b, 0), 12)
        if hit:
            spot(CAR, (a, .3, c_ - .1), 0 if b < 0 else 180, 0, q, "trunk:rust", .16, .012, 8, True)
    for s in SIDES:
        for yy, zz, q in ((-1.35, 1.42, .1), (1.5, 1.42, .12), (.2, .98, .09), (1.0, 1.3, .07), (-.9, 1.5, .07)):
            spot(CAR, (0, yy, zz), s * 90, 0, q, "trunk:rust", .16, .012, 8, True)


def car_eyes():
    x, y, z = CAR_EYE
    for s in SIDES:
        with toward((s * x, y + .06, z), (s * .06, -1, .04)):
            lathe([(.38, -.1), (.34, .06), (.2, .15), (0, .18)], "cream:eye", n=16, angle=80)
            ball((-s * .06, .02, .14), (.17, .2, .06), "ink:eye", n=12), ball((-s * .06 - .06, .1, .19), (.055, .06, .025), "snow:eye", n=7)


def car_wheel(s, which):
    with at((s * 1.4, WHEEL[which], .52), (0, s * 90, 0)):
        lathe([(.0, -.24), (.42, -.24), (.5, -.17), (.52, 0), (.5, .17), (.43, .24), (.36, .22), (.34, .14), (.3, .13), (.27, .2), (.2, .2), (.16, .14), (.12, .15), (.09, .24), (0, .26)],
              ["coonD:rubber"] * 7 + ["mustard:metal"] * 7, n=15, angle=42)
        for i in range(12):                                                     # the tread
            a = 2 * pi * i / 12
            block((.51 * cos(a), .51 * sin(a), 0), (.05, .11, .34), "coonD:rubber", 0, (0, 0, math.degrees(a)))


MODELS_B = {
    "Potato_Body": potato, "Potato_Eyes": partial(eyes, SPUD_EYE, .37, (.12, .28)), "Potato_Lids": partial(lids, SPUD_EYE, .37, PEEL),
    "NestEgg_Body": nest_egg, "NestEgg_Eyes": egg_eyes,
    "Unicorn_Body": unicorn_body, "Unicorn_Head": unicorn_head, "Unicorn_Tail": unicorn_tail,
    "Teddy_Body": teddy, "Teddy_Eyes": teddy_eyes,
    "ToyCar_Body": car,
}


def unicorn_face():
    unicorn_head(), unicorn_eyes()


def car_all():
    car(), car_eyes()


MODELS_B["Unicorn_Head"], MODELS_B["ToyCar_Body"] = unicorn_face, car_all
MODELS_B["Unicorn_Lids"] = partial(unicorn_eyes, 1)
for s_, k_ in ((1, "L"), (-1, "R")):
    MODELS_B.update({f"Potato_Wing{k_}": partial(arm, s_, 1.45, 2.15), f"NestEgg_Wing{k_}": partial(arm, s_, 1.32, 2.1, 0, False), f"Teddy_Wing{k_}": partial(teddy_arm, s_), f"Teddy_Leg{k_}": partial(teddy_leg, s_),
                     f"Potato_Leg{k_}": partial(boot, s_), f"NestEgg_Leg{k_}": partial(boot, s_),
                     f"Unicorn_PawF{k_}": partial(unicorn_paw, s_, True), f"Unicorn_PawB{k_}": partial(unicorn_paw, s_, False),
                     f"ToyCar_PawF{k_}": partial(car_wheel, s_, "F"), f"ToyCar_PawB{k_}": partial(car_wheel, s_, "B")})


if __name__ == "__main__":
    build(MODELS_B)
