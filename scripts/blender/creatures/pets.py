"""Animals to catch, next to the cat and the chicken: a dog, a pig, a cow, a rabbit, a monkey, a capybara, a duck and a penguin.

The ones on four legs have the cat's joints and move like it, the birds have the chicken's (see src/run/shared/PetArt.luau). Everybody here
works in the office, so everybody wears something. Feet on z 0, front towards -Y.
Usage: ../boss_desk/make.sh build ../creatures/pets.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403

SIDES = (-1, 1)
B, P, R = S.ball, S.path, S.rod


def box_of(*pts, pad=.35):
    a = np.array(pts, float)
    return tuple(a.min(0) - pad), tuple(a.max(0) + pad)


def leg(s, x, y, top, r, fur, foot, toes=3, low=.44, shag=0, hoof=False, tris=250):
    """A leg with a soft foot, or with a split hoof."""
    def build():
        c = (s * x, y)
        shape = P([(s * (x - .08), y + .12, top), (s * x, y + .06, top * .52), (s * x, y, .34)], [r * 1.28, r * .92, r * .84], .2)
        if hoof:
            tips = [B((c[0] + k * r * .46, y - r * .28, .2), (r * .56, r * 1.12, .34)) for k in SIDES]
            shape = S.join(shape, S.join(*tips, k=.02), k=.07)
        else:
            tips = [B((c[0] + (t - (toes - 1) / 2) * r * .62, y - r * .98, .19), (r * .37, r * .46, .22)) for t in range(toes)]
            shape = S.join(shape, B((c[0], y - r * .22, .24), (r * 1.04, r * 1.16, .3)), S.join(*tips, k=.03), k=.1)
        shape = inter(shape, plane((0, 0, .0), (0, 0, -1)), k=.05)
        edge = plane((0, 0, low), (0, 0, 1))
        clay(shape, (c[0] - r * 1.7, y - r * 2, -.1), (c[0] + r * 1.7, y + r * 2.1, top + r * 1.5), fur, tris, tones((edge, foot)), [edge], 64)
        if shag:
            pelt(shape, (c[0], y, top * .62), (r, r, top * .5), shag, .3, .1, fur, lambda px, py, pz: pz < low + .12 or pz > top + .1, seed=int(5 + s))
    return build


def four(name, x=.86, fy=-1.02, bx=.92, by=1.4, top=2.0, r=.44, back=None, **k):
    return {f"{name}Paw{a}{b}": leg(s, bx if a == "B" else x, by if a == "B" else fy, top, (back or r) if a == "B" else r, **k) for a in "FB" for b, s in (("L", 1), ("R", -1))}


def flap(pts, wide, m, inner, thick=.14, cup=.12):
    """An ear from its root to its tip, hollow and coloured in front."""
    mid, rows = curve(pts, 2), []
    for k, q in enumerate(mid):
        v = (Vector(mid[min(k + 1, len(mid) - 1)]) - Vector(mid[max(k - 1, 0)])).normalized()
        across, w = Vector((0, -1, 0)).cross(v).normalized(), float(np.interp(k / (len(mid) - 1), np.linspace(0, 1, len(wide)), wide))
        rows.append([tuple(Vector(q) + across * u * w + Vector((0, -cup * abs(u), 0))) for u in (1, .55, 0, -.55, -1)])
    sheet(rows, thick, [m, inner], m, m, lambda i, j: 1 if j in (1, 2) and i < len(mid) - 2 else 0, 80)


def whisker(a, b):
    sweep(curve([a, tuple((p + q) / 2 + d for p, q, d in zip(a, b, (0, 0, .06))), b], 1), [.012, .012, .006], "charcoal", 3)


# ---------------------------------------------------------------- the dog: head of reception, loves everybody

GOLD, PALE, RUST = "straw:hay", "cream:hay", "autumn:hay"
DOG_EYE = (.42, -2.32, 3.45)


def dog_body():
    form = S.join(B((0, 1.05, 2.05), (1.12, 1.12, 1.1)), B((0, 0, 2.1), (1.02, 1.3, 1.02)), B((0, -1.1, 2.15), (1.18, 1.1, 1.24)), P([(0, -1.3, 2.6), (0, -1.55, 3.15)], [.85, .72]), k=.5)
    bib = B((0, -2.2, 2.0), (.72, 1.0, 1.0))
    clay(form, (-1.6, -2.6, .7), (1.6, 2.4, 4.1), GOLD, 1000, tones((bib, PALE)), [bib])
    pelt(form, (0, 0, 2.1), (1.2, 2.1, 1.2), 100, .46, .18, lambda x, y, z: PALE if one(bib, (x, y, z)) < .05 else GOLD, lambda x, y, z: z > 2.9 or z < 1.1)
    c = (0, -1.6, 2.72)
    belt(form, c, (0, -.5, 1), .2, "darkred:leather", .05, .08, 18)
    y = front(form, 0, 2.0) - .16
    torus((0, y + .02, 2.22), .09, .03, "gold", (90, 0, 90), 10, 5), cyl((0, y, 1.9), .3, .07, "gold", UPRIGHT, .025, 18)
    write("GOOD", (0, 1.9), .16, "ink", lambda x, z: y - .035, fine=1)


def dog_head():
    muzzle = S.join(P([(0, -2.1, 3.0), (0, -2.8, 2.98)], [.52, .4]), *[B((s * .2, -2.86, 2.86), (.27, .32, .22)) for s in SIDES], k=.15)
    jaw = B((0, -2.4, 2.4), (.4, .72, .22), (-8, 0, 0))
    form = S.join(B((0, -1.75, 3.3), (.95, .82, .86)), *[B((s * .5, -2.05, 2.85), (.48, .5, .48)) for s in SIDES], muzzle, k=.28)
    form = S.join(form, jaw, k=.16)
    hole = S.join(B((0, -2.86, 2.58), (.4, .62, .1)), *[B((s * .42, -2.55, 2.72), (.12, .3, .1)) for s in SIDES], k=.08)
    inside = lambda p: hole(p) - .03
    mask = S.join(B((0, -2.9, 2.75), (.72, .85, .55)), B((0, -2.75, 3.1), (.3, .4, .25)), k=.2)
    clay(S.cut(form, hole, k=.04), (-1.2, -3.4, 2.0), (1.2, -.8, 4.3), GOLD, 1050, tones((inside, "darkred:skin"), (mask, PALE)), [inside, mask], 100)
    ball((0, -3.2, 3.14), (.23, .17, .17), "ink:ceramic", n=12), ball((-.07, -3.32, 3.23), (.06, .03, .04), "snow", n=5)
    with at((.06, -2.98, 2.5), (24, 0, 6)):
        ball((0, -.1, 0), (.24, .44, .06), "pink:skin", n=12), sweep([(0, .1, .06), (0, -.4, .05)], .02, "berry:skin", 4)
    for s in SIDES:
        ear = S.join(B((s * .95, -1.6, 3.78), (.34, .4, .24)), B((s * 1.25, -1.66, 3.1), (.2, .46, .72), (0, s * -8, 0)), k=.25)
        clay(ear, (s * 1.1 - .6, -2.4, 2.1), (s * 1.1 + .6, -.9, 4.2), RUST, 170, None, (), 50)
        pelt(ear, (s * 1.2, -1.66, 3.05), (.25, .5, .75), 34, .36, .15, RUST, lambda x, y, z: z > 3.6, seed=3 + s)
        pelt(form, (s * .5, -1.9, 2.9), (.6, .6, .5), 26, .36, .14, GOLD, lambda x, y, z: abs(x) < .6 or y < -2.35, seed=3 + s)
    pelt(form, (0, -1.7, 3.5), (.8, .8, .8), 26, .36, .14, GOLD, lambda x, y, z: z < 3.95 or y < -2.1)
    peep(DOG_EYE, .3, (.04, 0), 12, brow="trunk:fur", tilt=-.1)


def dog_tail():
    form = P([(0, 1.75, 2.45), (0, 2.45, 2.75), (0, 2.75, 3.5)], [.26, .42, .46], .3)
    clay(form, (-.7, 1.3, 1.9), (.7, 3.3, 4.1), GOLD, 200, None, (), 50)
    pelt(form, (0, 2.5, 3.0), (.5, .6, .8), 22, .5, .18, GOLD)


def dog_tip():
    form = P([(0, 2.76, 3.5), (0, 2.7, 4.1), (0, 2.45, 4.55)], [.44, .4, .14], .2)
    clay(form, (-.7, 1.9, 2.9), (.7, 3.3, 4.9), "cream:hay", 170, None, (), 50)
    pelt(form, (0, 2.68, 4.0), (.5, .5, .6), 18, .46, .17, "snow:hay", lambda x, y, z: z < 3.5)


# ---------------------------------------------------------------- the pig: runs the canteen

PINK = "coral2:velvet"
PIG_EYE = (.44, -2.4, 3.02)


def pig_body():
    form = S.join(B((0, .85, 2.0), (1.42, 1.36, 1.34)), B((0, -.7, 2.0), (1.38, 1.4, 1.32)), k=.5)
    clay(form, (-1.7, -2.4, .5), (1.7, 2.5, 3.6), PINK, 900)
    neck = lambda p: S.join(form, B((0, -1.5, 2.3), (1.12, .8, 1.05)), k=.3)(p)
    belt(neck, (0, -1.35, 2.35), (0, -.8, 1), .3, ["snow:cloth", "red:cloth"], .07, .06, 50, paint=lambda i, j: int(j % 6 == 0))
    COLS_, ROWS_ = (-4, -3, -2.8, -1.6, -1.4, -.1, .1, 1.4, 1.6, 2.8, 3, 4), (0, 1.1, 1.3, 2.4, 2.6, 3.7, 3.9, 5, 6)
    rows = []                                                                                  # the neckerchief, a corner in front
    for i in ROWS_:
        z, w = 1.78 - i * .15, 1.3 * (1 - i / 6.2)
        rows.append([(w * k / 4, (front(neck, w * k / 4, max(z, 1.3)) or -2) - .09 - .03 * (i > 3) * (i - 3), z + .16 * (k / 4) ** 2 * (1 - i / 7)) for k in COLS_])
    sheet(rows, .05, ["snow:cloth", "red:cloth"], None, "snow:cloth", lambda i, j: int(j in (1, 3, 5, 7, 9) or i in (1, 3, 5)), 60)
    c = Vector((-1.12, -1.55, 2.2))
    ball(c, (.17, .17, .17), "red:cloth", n=8)
    for a, q in (((20, -30, 20), .55), ((-30, -120, -10), .6)):
        with at(tuple(c), a):
            sheet([[(w * u, .04 * sin(u * 5), z) for u in (-1, 0, 1)] for z, w in ((.05, .06), (q * .5, .2), (q, .26))], .05, ["snow:cloth", "red:cloth"], None, None, lambda i, j: (i + j) % 2, 60)


def pig_head():
    skull = S.join(B((0, -1.75, 2.85), (1.08, .86, .98)), *[B((s * .55, -2.1, 2.42), (.6, .55, .5)) for s in SIDES], B((0, -2.35, 2.62), (.46, .42, .38)), k=.35)
    clay(skull, (-1.4, -3, 1.6), (1.4, -.7, 4.1), PINK, 760, None, (), 90)
    with at((0, -2.72, 2.72), (-6, 0, 0)):
        lathe([(0, .3), (.34, .3), (.43, .25), (.46, .12), (.42, 0)], "pink:skin", (0, .12, 0), UPRIGHT, 18, scale=(1.05, .86, 1), angle=60)
        for s in SIDES:
            ball((s * .16, -.175, .0), (.085, .04, .14), "patch:skin", (0, s * 6, 0), n=8)
    sk = lambda x, z: front(skull, x, z)
    line([(-.66, 2.42), (-.48, 2.24), (-.25, 2.13), (0, 2.09), (.25, 2.13), (.48, 2.24), (.66, 2.42)], .04, "patch:skin", sk)
    onto(drawing([(-.3, 2.09), (0, 2.04), (.3, 2.09), (.2, 1.96), (0, 1.9), (-.2, 1.96)]), sk, "darkred:skin", .02)
    for s in SIDES:
        flap([(s * .62, -1.5, 3.5), (s * .95, -1.5, 3.98), (s * 1.18, -1.85, 3.86), (s * 1.22, -2.12, 3.25)], (.3, .42, .38, .05), PINK, "pink:skin", .13, .06)
        ball((s * .8, -2.24, 2.62), (.2, .1, .16), "pink:skin", (0, 0, s * 38), n=9)
    with at((-.08, -1.62, 3.62), (-8, 6, 14), (.86, .86, .86)):                               # the paper hat
        w, d = .72, .4
        for s in SIDES:
            sheet([[(-w * (1 - .12 * v), s * d * (1 - v) * .9, .05 + v * .72 - .1 * v), (0, s * (d * (1 - v) * 1.1 + .02), .05 + v * .86), (w * (1 - .12 * v), s * d * (1 - v) * .9, .05 + v * .72 - .1 * v)][::s] for v in (0, .5, 1)], .05, "snow:paper")
        lathe([(.66, -.06), (.7, .22), (.66, .22)], "snow:paper", n=16, scale=(1.12, .72, 1)), lathe([(.71, .1), (.712, .19)], "red:paper", n=16, scale=(1.12, .72, 1))
    peep(PIG_EYE, .27, (.06, 0), 14, brow="coonD:fur", tilt=-.1)


def pig_tail():
    pts = [(0, 1.9, 2.5), (0, 2.25, 2.6)] + [(.24 * sin(a) * (1 - a / 16), 2.4 + a * .055, 2.55 + .24 * cos(a) * (1 - a / 16)) for a in (k * .7 for k in range(0, 14))]
    sweep(pts, [.13, .12] + [.115] * 10 + [.09, .08, .06, .04], PINK, 6)


# ---------------------------------------------------------------- the cow: from accounting

MILK, COAL = "ceramic:velvet", "charcoal:velvet"
COW_EYE = (.5, -2.46, 3.7)


def cow_body():
    form = S.join(B((0, 1.15, 2.3), (1.22, 1.2, 1.12)), B((0, 0, 2.15), (1.28, 1.5, 1.16)), B((0, -1.2, 2.35), (1.2, 1.1, 1.2)), P([(0, -1.5, 2.8), (0, -1.95, 3.2)], [.86, .66]), P([(0, .9, 3.1), (0, -1.2, 3.25)], .3), k=.4)
    spots = [B(c, r) for c, r in (((-1.25, .75, 2.75), (.55, .5, .6)), ((-1.3, -.5, 2.3), (.5, .55, .8)), ((-1.0, -1.4, 3.05), (.5, .4, .4)), ((1.2, .5, 2.6), (.5, .75, .65)), ((1.2, -.9, 2.2), (.55, .45, .55)), ((.5, .1, 3.35), (.55, .55, .4)),
                                    ((-1.2, 1.55, 1.75), (.4, .4, .35)), ((.95, 2.0, 2.4), (.4, .5, .5)), ((-.45, 2.2, 2.8), (.4, .4, .4)), ((-.7, -2.1, 2.0), (.4, .4, .35)))]
    black = S.rough(S.join(*spots, k=.15), .07, .7, 3)
    clay(form, (-1.6, -2.8, .7), (1.6, 2.6, 4), MILK, 2100, tones((black, COAL)), [black], 120)
    bag = S.join(B((0, .55, 1.1), (.55, .6, .36)), *[R((s * .24, y, .95), (s * .27, y - .02, .68), .1, .07) for s in SIDES for y in (.3, .8)], k=.08)
    clay(bag, (-.8, -.2, .5), (.8, 1.4, 1.6), "pink:skin", 200, None, (), 60)
    belt(form, (0, -1.72, 2.92), (0, -.75, 1), .24, "orange:leather", .06, .08, 18)
    y = front(form, 0, 2.35) - .16
    lathe([(.3, 0), (.31, .05), (.22, .16), (.2, .36), (.12, .47), (0, .5)], "gold", (0, y, 1.9), (0, 0, 0), 16, angle=50), ball((0, y, 1.9), (.09, .09, .1), "brass", n=8), torus((0, y, 2.45), .07, .03, "gold", UPRIGHT, 8, 5)


def cow_head():
    skull = S.join(B((0, -1.75, 3.7), (.72, .72, .74)), B((0, -2.3, 3.4), (.6, .7, .56)), k=.35)
    nose = S.join(B((0, -2.78, 3.02), (.66, .48, .42)), *[B((s * .32, -2.85, 3.1), (.34, .4, .32)) for s in SIDES], k=.2)
    form = S.join(skull, nose, k=.15)
    pink = lambda p: nose(p) - .04
    side = [B((s * .85, -1.75, 3.9), (.55, .85, .75)) for s in SIDES]
    dark = S.join(*side, k=.1)
    lip = P([(-.75, -2.7, 2.86), (0, -3.3, 2.76), (.75, -2.7, 2.86)], .035)
    clay(S.cut(form, lip, k=.03), (-1.1, -3.5, 2.4), (1.1, -.9, 4.6), MILK, 1250, tones((pink, "pink:skin"), (dark, COAL)), [pink, dark], 96)
    for s in SIDES:
        ball((s * .27, (front(form, s * .27, 3.16) or -3.2) + .02, 3.16), (.1, .05, .085), "berry:skin", (0, s * -20, 0), n=9)
        rows = []
        for t in (0, .25, .55, .8, 1):
            w = (.1, .3, .33, .22, .03)[int(t * 4 + .01) if t < 1 else 4]
            rows.append([(s * (.62 + 1.15 * t), -1.72 - .16 * (1 - abs(u)) * 0 - .12 * abs(u), 3.98 - .1 * t - .22 * t * t + u * w) for u in (-1, 0, 1)][::s])
        sheet(rows, .1, "coral2:skin", COAL, COAL, None, 80)
        pts = curve([(s * .42, -1.72, 4.3), (s * .72, -1.72, 4.42), (s * .85, -1.76, 4.62), (s * .8, -1.8, 4.84)], 2)
        sweep(pts, [.15 - .125 * k / (len(pts) - 1) for k in range(len(pts))], "shell:plastic", 8)
        with at((s * .4, -2.98 + .05, 3.5), (8, 0, s * 12)):                                         # half-moon glasses for the numbers
            torus((0, 0, 0), .27, .035, "red", UPRIGHT, 16, 5), lathe([(0, 0), (.25, 0)], "noteB:ceramic", (0, .01, 0), UPRIGHT, 12) if False else None
        sweep([(s * .66, -2.9, 3.55), (s * .8, -2.3, 3.72), (s * .74, -1.75, 3.86)], .03, "red", 5)
    sweep([(-.14, -2.99, 3.54), (0, -3.02, 3.6), (.14, -2.99, 3.54)], .035, "red", 5)
    rr = random.Random(5)
    for i in range(26):                                                                                 # her hair
        a = i * 137.5
        q = .32 * (i / 26) ** .5
        tuft((q * sin(rad(a)), -1.85 - q * cos(rad(a)) * .8, 4.3), (58 * q / .32 + rr.uniform(-8, 8), 0, a), .36, .13, "ink:fur" if i % 3 else COAL, .5, 4)
    peep(COW_EYE, .26, (.05, -.05), 14, brow="ink:fur", tilt=-.12)


def cow_tail():
    pts = curve([(0, 1.95, 3.1), (0, 2.35, 3.05), (0, 2.6, 2.6), (0, 2.62, 1.75)], 3)
    sweep(pts, [.17 - .07 * k / (len(pts) - 1) for k in range(len(pts))], MILK, 7)


def cow_tip():
    form = P([(0, 2.62, 1.8), (0, 2.64, 1.45), (0, 2.68, 1.1)], [.12, .22, .08], .15)
    clay(form, (-.4, 2.2, .8), (.4, 3.1, 2.1), COAL, 100, None, (), 40)
    pelt(form, (0, 2.64, 1.5), (.25, .25, .4), 16, .5, .12, COAL, lie=80, bend=.1)


# ---------------------------------------------------------------- the rabbit: delivers the mail, too fast to sign for anything

SAND, WOOL = "enamel:velvet", "cream:hay"
HARE_EYE = (.38, -2.12, 2.94)


def hare_body():
    form = S.join(B((0, .72, 1.52), (1.12, 1.08, 1.1)), *[B((s * .82, .75, 1.05), (.42, .75, .72)) for s in SIDES], B((0, -.55, 1.5), (.86, .95, .98)), P([(0, -.7, 2.0), (0, -.95, 2.45)], [.72, .6]), k=.35)
    clay(form, (-1.5, -1.8, .3), (1.5, 2.1, 3.2), SAND, 900)
    pelt(form, (0, -.8, 1.9), (.7, .7, .7), 110, .46, .16, WOOL, lambda x, y, z: y > -1.0 or z < 1.3)
    belt(form, (0, -.3, 1.85), (-.75, -.1, 1), .17, "glaze:leather", .05, .07, 22)                       # the strap
    with at((-1.32, .15, 1.2), (0, 6, 0)):
        rbox((0, 0, 0), (.34, 1.0, .8), "glaze:leather", .1, .05, seg=2), rbox((-.03, 0, .22), (.38, 1.06, .42), "navy:leather", .1, .04, seg=2)
        box((-.23, 0, -.02), (.04, .3, .28), "gold", .02, seg=1), box((-.24, 0, -.02), (.05, .16, .15), "navy:leather", 0), box((-.21, 0, .16), (.05, .13, .5), "glaze:leather", .015, seg=1)
        for k, (y, t) in enumerate(((-.24, -7), (.04, 5), (.26, -3))):
            with at((-.08 + k * .08, y, .52 + .05 * k), (t, 0, 0)):
                box((0, 0, 0), (.04, .5, .5), ("snow:paper", "enamel:paper", "paper:paper")[k], .01, seg=1)
                if k == 0:
                    box((-.02, 0, .22), (.02, .48, .05), "red:paper", 0), box((-.03, .15, .1), (.02, .1, .12), "marine:paper", 0)
    for y, z in ((-.62, 1.62),):
        torus((-1.02, y - .02, z - .02), .12, .03, "gold", (0, 80, 0), 10, 5)


def hare_head():
    form = S.join(B((0, -1.5, 2.85), (1.0, .82, .86)), *[B((s * .6, -1.75, 2.42), (.56, .54, .46)) for s in SIDES], *[B((s * .16, -2.22, 2.48), (.24, .24, .2)) for s in SIDES], k=.25)
    clay(form, (-1.4, -2.7, 1.7), (1.4, -.5, 3.9), SAND, 800, tones((B((0, -2.3, 2.35), (.62, .5, .42)), WOOL)), (), 84)
    pelt(form, (0, -1.6, 2.5), (1.1, .8, .7), 96, .36, .14, WOOL, lambda x, y, z: z > 2.7 or y < -2.0)
    ball((0, -2.44, 2.66), (.12, .08, .08), "pink:skin", n=9)
    ball((0, -2.3, 2.22), (.2, .14, .12), "darkred:skin", n=9)
    for s in SIDES:
        box((s * .068, -2.42, 2.22), (.12, .05, .2), "snow:ceramic", .02, seg=1)
        for k in (0, 1):
            whisker((s * .34, -2.34, 2.52 - k * .08), (s * .95, -2.3, 2.6 - k * .2))
    for s, pts, w in ((-1, [(-.42, -1.15, 3.3), (-.52, -1.05, 4.0), (-.64, -.98, 4.7), (-.74, -.95, 5.3)], (.17, .3, .29, .06)), (1, [(.42, -1.15, 3.3), (.72, -1.08, 4.25), (1.12, -1.2, 4.42), (1.42, -1.45, 3.75)], (.17, .29, .3, .1))):
        flap(pts, w, SAND, "pink:skin")
    with at((-.02, -1.62, 3.5), (-13, 0, 0), (.95, .95, .95)):                                                # the cap
        lathe([(.62, 0), (.66, .06), (.65, .2), (.78, .34), (.76, .44), (.5, .52), (0, .54)], "glaze:cloth", n=18, angle=50), lathe([(.665, .03), (.672, .13)], "navy:leather", n=18)
        grid = [[((.64 + q) * sin(rad(a)), -(.64 + q * 1.25) * cos(rad(a)), .05 - q * .42) for a in range(-66, 67, 22)] for q in (0, .16, .3)]
        sheet(grid[::-1], .05, "navy:ceramic")
        box((0, -.74, .3), (.34, .05, .24), "gold", .03, (14, 0, 0), 1), sweep([(-.15, -.79, .4), (0, -.78, .29), (.15, -.79, .4)], .014, "brass", 4)
        for s in SIDES:
            ball((s * .6, -.3, .09), (.06, .06, .06), "gold", n=7)
    peep(HARE_EYE, .29, (.05, 0), 14)


def hare_tail():
    form = B((0, 1.98, 1.75), (.46, .42, .46))
    clay(form, (-.6, 1.4, 1.1), (.6, 2.5, 2.3), "cream:hay", 100, None, (), 40)
    pelt(form, (0, 1.95, 1.7), (.46, .46, .46), 70, .28, .11, "snow:hay")


# ---------------------------------------------------------------- the monkey: does not type Shakespeare, does type

BROWN, FACE = "woodD:hay", "skin:skin"
APE_EYE = (.31, -2.27, 3.42)


def ape_body():
    form = S.join(B((0, 1.05, 2.05), (.84, .92, .86)), B((0, .1, 2.25), (.86, 1.1, .86)), B((0, -.9, 2.55), (1.1, 1.0, 1.0)), P([(0, -1.0, 2.9), (0, -1.3, 3.2)], [.7, .55]), k=.45)
    bib = B((0, -1.75, 2.1), (.55, .75, .75))
    clay(form, (-1.4, -2.2, .9), (1.4, 2.3, 3.9), BROWN, 700, tones((bib, FACE)), [bib])
    pelt(form, (0, 0, 2.3), (1, 1.9, 1), 138, .4, .165, BROWN, lambda x, y, z: one(bib, (x, y, z)) < .06 or z > 3.1)
    belt(form, (0, -1.4, 2.55), (0, -1.0, 1), .13, "yellow:cloth", .05, .06, 16)                         # casual Friday, every day
    y = front(form, 0, 2.2) - .12
    with at((.0, y, 2.22), (-6, 0, 0)):
        rbox((0, 0, 0), (.26, .17, .22), "yellow:cloth", .06, .04, seg=2)
        sheet([[(u * w, -.02 - .05 * (1 - abs(u)), z) for u in (-1, 0, 1)] for z, w in ((-.08, .1), (-.4, .17), (-.82, .24), (-1.06, .02))], .06, "yellow:cloth", None, None, None, 50)


def ape_head():
    skull = S.join(B((0, -1.6, 3.45), (.84, .7, .86)), k=.3)
    face_ = S.join(*[B((s * .32, -2.02, 3.42), (.42, .3, .42)) for s in SIDES], B((0, -2.12, 2.92), (.6, .5, .44)), k=.2)
    form = S.join(skull, face_, k=.08)
    mask = lambda p: face_(p) - .045
    hole = lambda p: np.maximum(B((0, -2.5, 3.04), (.46, .4, .4))(p), p[:, 2] - 2.98)
    inside = lambda p: hole(p) - .03
    clay(S.cut(form, hole, k=.03), (-1.1, -2.9, 2.3), (1.1, -.7, 4.6), BROWN, 950, tones((inside, "darkred:skin"), (mask, FACE)), [inside, mask], 100)
    for k in range(5):
        a = (k - 2) * 20
        box((.4 * sin(rad(a)), -2.12 - .41 * cos(rad(a)), 2.93), (.15, .06, .13), "snow:ceramic", .025, (0, 0, a), 1)
    tongue((0, -2.36, 2.73), .22, rot=(-6, 0, 0), long=.5)
    for s in SIDES:
        ball((s * .09, -2.6, 3.2), (.035, .03, .03), "darkred:skin", n=5)
        with at((s * 1.0, -1.55, 3.42), (0, 0, s * 32)):
            ball((0, 0, 0), (.42, .12, .44), FACE, n=13), ball((s * .02, -.08, 0), (.28, .08, .3), "coral2:skin", n=10)
    pelt(form, (0, -1.6, 3.5), (.9, .8, .9), 110, .34, .13, BROWN, lambda x, y, z: one(mask, (x, y, z)) < .1 or (abs(x) > .7 and 3.1 < z < 3.8))
    for k, (x, t, l) in enumerate(((-.24, -34, .4), (-.08, -14, .52), (.1, 6, .56), (.26, 28, .44), (0, -4, .4))):
        tuft((x, -1.85 + .1 * (k == 4), 4.16), (14, t, 0), l, .15, BROWN, .5, 5)
    peep(APE_EYE, .25, (.05, 0), 6, brow="coonD:fur", tilt=.42, high=1.3, thick=.06)


def ape_tail():
    pts = curve([(0, 1.7, 2.45), (0, 2.25, 2.4), (0, 2.62, 3.0), (0, 2.72, 3.75)], 3)
    sweep(pts, [.2 - .04 * k / (len(pts) - 1) for k in range(len(pts))], BROWN, 8)


def ape_tip():
    pts = curve([(0, 2.72, 3.72), (0, 2.66, 4.25), (0, 2.25, 4.45), (0, 1.92, 4.1), (0, 2.1, 3.8), (0, 2.3, 3.92)], 3)
    sweep(pts, [.16] * (len(pts) - 2) + [.14, .1], BROWN, 8)


# ---------------------------------------------------------------- the capybara: has seen it all, minds none of it

HIDE, DARK = "woodM:hay", "coonD:skin"
CAPY_EYE = (.6, -2.2, 3.32)


def capy_body():
    form = S.join(B((0, .7, 2.05), (1.38, 1.4, 1.36)), B((0, -.6, 2.1), (1.28, 1.35, 1.3)), P([(0, -1.0, 2.5), (0, -1.5, 2.8)], [.95, .85]), k=.5)
    clay(form, (-1.7, -2.5, .5), (1.7, 2.3, 3.9), HIDE, 760)
    pelt(form, (0, .1, 2.05), (1.4, 2.1, 1.35), 230, .46, .12, lambda x, y, z: "trunk:hay" if (x * 7 + y * 5 + z * 9) % 3 < 1.1 else HIDE, lambda x, y, z: -1.15 < y < -.3 or z < 1.0 or z > 3.5)
    grid = []                                                                                      # straight from the hot spring
    for i, a in enumerate((-118, -112, -109, -105, -102, -92, -78, -62, -44, -22, 0, 22, 44, 62, 78, 92, 102, 105, 109, 112, 118)):
        a = rad(a)
        row = []
        for j in range(6):
            y = -.32 - .86 * j / 5
            b = max(-1.5, min(1.5, a))
            d = Vector((sin(b), 0, cos(b)))
            hit = Vector(S.touch(form, tuple(Vector((0, y, 2.0)) + d * 3), tuple(-d), 3) or (0, y, 2))
            low = max(0, abs(a) - 1.5) * 1.75
            q = hit + d * (.09 + .035 * (j % 2) * (1 + low)) + Vector((0, 0, -low))
            row.append(tuple(q))
        grid.append(row)
    sheet(grid, .08, ["teal:fur", "snow:fur"], None, None, lambda i, j: 1 if i in (1, 3, 16, 18) else 0, 75)


def capy_head():
    skull = S.join(B((0, -1.65, 3.0), (.86, .9, .76)), B((0, -2.2, 2.9), (.72, .7, .7)), k=.35)
    snout = S.block((0, -2.62, 2.78), (1.24, .94, 1.14), .38)
    form = S.join(skull, snout, k=.2)
    dark = B((0, -3.12, 2.9), (.85, .62, .72))
    lip = P([(-.62, -2.8, 2.5), (-.3, -3.15, 2.42), (0, -3.2, 2.5), (.3, -3.15, 2.42), (.62, -2.8, 2.5)], .035, .02)
    seam = R((0, -3.14, 2.5), (0, -3.14, 2.82), .03)
    clay(S.cut(form, lip, seam, k=.03), (-1.1, -3.4, 1.9), (1.1, -.6, 4.0), HIDE, 900, tones((dark, DARK)), [dark], 96)
    pelt(form, (0, -1.75, 2.9), (.9, .95, .8), 110, .34, .1, lambda x, y, z: "trunk:hay" if (x * 7 + z * 9) % 3 < 1.1 else HIDE, lambda x, y, z: y < -2.3 or (abs(x) > .4 and z > 3.05 and y < -1.75))
    for s in SIDES:
        ball((s * .27, -3.07, 3.04), (.12, .06, .1), "ink:skin", (0, s * -24, 0), n=9)
        with at((s * .68, -1.2, 3.68), (0, 0, s * 28)):
            ball((0, 0, 0), (.21, .13, .24), "coonD:fur", n=10), ball((0, -.09, 0), (.12, .06, .15), "coral2:skin", n=8)
        for k in (0, 1, 2):
            whisker((s * .55, -2.95, 2.76 - k * .09), (s * 1.0, -2.9, 2.84 - k * .17))
    y, z = -1.62, 3.78
    clay(S.rough(S.cut(B((0, y, z + .33), (.42, .42, .37)), B((0, y, z + .76), (.1, .1, .08)), k=.1), .008, .06, 4), (-.6, y - .6, z - .2), (.6, y + .6, z + .9), "orange:food", 260, None, (), 60)
    cyl((0, y, z + .72), .035, .12, "moss", b=0, n=6)
    sheet([[(.02 + .5 * t, y - .02 + u * .15 * sin(pi * min(1, .12 + t * .88)), z + .74 + .16 * sin(pi * t * .8) + .04 * abs(u)) for u in (1, 0, -1)] for t in (0, .25, .5, .75, 1)], .03, "leafA:leaf", None, None, None, 60)
    peep(CAPY_EYE, .22, (.1, -.05), 24, flat=.95)


def capy_tail():
    ball((0, 2.08, 2.1), (.16, .14, .16), HIDE, n=8)


# ---------------------------------------------------------------- the duck: does not trust floors

DOWN, BILL = "yellow:feathers", "orange:skin"
DUCK_EYE = (.4, -.8, 3.62)


def quill(c, turn, long, wide, m, s=0, bend=.25):
    """A flat feather. It points to the back and is turned by (up, sideways); s is the side its flat face looks to."""
    with at(c, (-90 + turn[0], 0, turn[1])):
        with at((0, 0, 0), (0, 0, 90 * s if s else 0)):
            bm, rows = bmesh.new(), []
            for t, w in ((0, .5), (.35, .95), (.75, 1), (.94, .62), (1, .2)):
                rows.append([bm.verts.new((wide * w * cos(2 * pi * i / 6), -bend * long * t * t + wide * w * .24 * sin(2 * pi * i / 6), long * t)) for i in range(6)])
            for a, b in zip(rows, rows[1:]):
                for i in range(6):
                    bm.faces.new((a[i], a[(i + 1) % 6], b[(i + 1) % 6], b[i]))
            bm.faces.new(rows[-1]), bm.faces.new(rows[0][::-1])
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            emit(bm, m, 60)


def duck_body():
    form = S.join(B((0, .1, 1.95), (1.28, 1.42, 1.08)), P([(0, -.1, 2.6), (0, -.1, 3.1)], [.78, .72]), P([(0, 1.1, 2.1), (0, 1.7, 2.45)], [.6, .25]), k=.4)
    clay(form, (-1.6, -1.6, .7), (1.6, 2.2, 3.7), DOWN, 640)
    pelt(form, (0, .1, 2.2), (1.25, 1.35, 1.1), 150, .3, .15, DOWN, lambda x, y, z: 1.4 < z < 2.15 or z > 3.0 or y > 1.2, lie=62, bend=.3)
    for x, t, l in ((-.3, -20, .8), (.3, 20, .8), (0, 0, 1.0), (-.16, -9, .7), (.16, 9, .7)):
        quill((x, 1.35, 2.35 + .1 * (x == 0)), (42 - abs(t), t), l, .17, DOWN, 0, -.3)
    with at((0, .1, 1.78), (0, 0, 0), (1, 1.1, 1)):
        for k in range(8):
            torus((0, 0, 0), 1.46, .32, ("red:rubber", "snow:rubber")[k % 2], n=4, k=9, arc=45, start=k * 45)
        pts = []
        for k in range(24):                                                                             # the rope sags between four loops
            a, t = 2 * pi * k / 24 + pi / 8, (k % 6) / 6
            pts.append((1.83 * sin(a), -1.83 * cos(a), .02 - .26 * sin(pi * t)))
        sweep(pts, .05, "enamel:cloth", 5, closed=True)
        for k in range(4):
            a = 2 * pi * k / 4 + pi / 8
            with at((0, 0, 0), (0, 0, math.degrees(a))):
                rbox((0, -1.79, .02), (.2, .12, .26), "ceramic:cloth", .05, .03, seg=1)


def duck_head():
    form = S.join(B((0, -.1, 3.62), (.9, .86, .84)), *[B((s * .42, -.35, 3.38), (.42, .42, .36)) for s in SIDES], k=.25)
    clay(form, (-1.2, -1.2, 2.5), (1.2, 1, 4.7), DOWN, 480, None, (), 80)
    pelt(form, (0, -.1, 3.5), (.9, .9, .85), 60, .24, .12, DOWN, lambda x, y, z: z > 3.95 or (y < -.35 and z > 3.2))
    top = S.join(B((0, -1.18, 3.44), (.47, .52, .1), (-14, 0, 0)), B((0, -.95, 3.47), (.34, .34, .2)), k=.14)
    clay(top, (-.7, -1.95, 3.1), (.7, -.5, 3.9), BILL, 240, None, (), 64)
    ball((0, -.92, 3.3), (.36, .3, .12), "darkred:skin", n=11)
    for s in SIDES:
        ball((s * .11, -1.2, 3.6), (.035, .06, .025), "darkred:skin", n=5)
    for k, (x, t, l) in enumerate(((-.2, -30, .5), (-.06, -10, .62), (.08, 10, .56), (.2, 30, .42), (0, 0, .45))):
        tuft((x, .1 + .1 * (k == 4), 4.34), (-24, t, 0), l, .13, DOWN, -.3, 5)
    c, up = (0, -.1, 4.02), (0, -.42, 1)                                                                          # flying is still the plan
    belt(form, c, up, .2, "red:leather", .05, .06, 18, 40, 320)
    for s in SIDES:
        with at((s * .37, -.74, 4.22), (-20, 0, s * 20)):
            torus((0, 0, 0), .3, .06, "steel:alloy", UPRIGHT, 16, 6), lathe([(0, .1), (.16, .08), (.28, 0)], "shell:ceramic", (0, 0, 0), UPRIGHT, 12, angle=80)
            lathe([(.3, -.2), (.33, 0)], "charcoal:leather", n=14, rot=UPRIGHT)
    box((0, -.86, 4.2), (.16, .08, .08), "gunmetal:alloy", .02, (-20, 0, 0), 1)
    peep(DUCK_EYE, .29, (.06, 0), 16)


def duck_jaw():
    low = B((0, -1.12, 3.16), (.4, .5, .085), (6, 0, 0))
    clay(low, (-.6, -1.8, 2.9), (.6, -.5, 3.4), BILL, 150, None, (), 56)
    ball((0, -1.14, 3.22), (.27, .36, .06), "pink:skin", (6, 0, 0), n=10)


def duck_wing(s):
    def build():
        form = B((s * 1.14, .02, 2.2), (.2, .52, .46), (0, s * -8, 0))
        clay(form, (s * 1.14 - .5, -.7, 1.5), (s * 1.14 + .5, .8, 2.9), DOWN, 120, None, (), 44)
        for k, (z, y, l, up) in enumerate(((2.5, .12, .7, 8), (2.36, .2, .78, 0), (2.2, .22, .8, -8), (2.05, .16, .74, -18), (1.92, .02, .62, -28), (2.45, -.18, .5, 0), (2.26, -.2, .52, -8), (2.06, -.24, .5, -22))):
            quill((s * (1.16 + .05 * (k > 4) + .03 * (k % 2)), y, z), (up, -s * 6), l, .17, DOWN, s, .22)
    return build


def web(s, x, top, m=BILL, toes=.8):
    def build():
        c = s * x
        tips = [(c + s * .12 - .4, -.62 * toes, .08), (c + s * .06, -.98 * toes, .08), (c + s * .12 + .4, -.6 * toes, .08)]
        form = S.join(P([(c, .05, top), (c, .1, .5), (c, .08, .14)], [.2, .12, .13], .1), *[R((c, .05, .12), t, .13, .1) for t in tips], B((c + s * .06, -.42 * toes, .05), (.46, .44 * toes, .07)), k=.09)
        clay(inter(form, plane((0, 0, 0), (0, 0, -1)), k=.03), (c - .8, -1.1, -.1), (c + .8, .5, top + .4), m, 260, None, (), 70)
    return build


# ---------------------------------------------------------------- the penguin: overdressed since birth

SUIT, SHIRT = "matt:velvet", "cream:velvet"
PENG_EYE = (.34, -.84, 3.9)


def peng_body():
    form = S.join(B((0, 0, 1.72), (1.3, 1.2, 1.24)), B((0, 0, 2.6), (.98, .9, .75)), P([(0, .8, 1.0), (0, 1.4, .62)], [.35, .12]), k=.35)
    belly = B((0, -1.15, 1.7), (.98, .95, 1.36))
    throat = B((0, -.95, 2.98), (.62, .5, .34))
    clay(form, (-1.6, -1.5, .3), (1.6, 1.8, 3.6), SUIT, 760, tones((throat, "yellow:velvet"), (belly, SHIRT)), [belly, throat])
    grid = []                                                                                               # the tailcoat
    for i in range(9):
        t = i / 8
        row = []
        for j in range(15):
            a = 62 + 236 * j / 14
            back = max(0, 1 - abs(a - 180) / 80)
            low = 1.75 + 1.15 * back ** .6 - .3 * (j == 7)
            z = 3.08 - t * low
            d = Vector((sin(rad(a)), -cos(rad(a)), 0))
            zz = max(z, 1.1)
            hit = Vector(S.touch(form, tuple(Vector((0, 0, zz)) + d * 3), tuple(-d), 3) or (0, 0, zz))
            q = Vector((hit.x, hit.y, z)) + d * (.07 + .1 * t * t + (.1 if i == 0 else 0))
            row.append(tuple(q))
        grid.append(row)
    sheet(grid, .07, "darkred:cloth", "ink:cloth", "ink:cloth", None, 60)
    for s in SIDES:
        for i in (4, 6):
            p = Vector(grid[i][13 if s < 0 else 1])
            d = Vector((p.x, p.y, 0)).normalized()
            ball(tuple(p + d * .06), (.09, .09, .09), "gold", n=8)
    y = front(form, 0, 2.62) - .1
    with at((0, y, 2.62), (-8, 0, 0)):
        bow = S.join(*[B((s * .4, 0, z), (.19, .1, .17)) for s in SIDES for z in (-.11, .11)], R((-.4, 0, 0), (.4, 0, 0), .1), k=.1)
        clay(bow, (-.8, -.3, -.5), (.8, .3, .5), "red:cloth", 320, None, (), 70)
        rbox((0, -.04, 0), (.2, .2, .24), "darkred:cloth", .06, .05, seg=2)


def peng_head():
    form = S.join(B((0, 0, 3.86), (.96, .92, .82)), B((0, 0, 3.3), (.86, .82, .4)), k=.3)
    face_ = S.join(*[B((s * .38, -.8, 3.72), (.44, .42, .54)) for s in SIDES], k=.1)
    gold = B((0, -.85, 3.05), (.75, .45, .25))
    clay(form, (-1.2, -1.2, 2.7), (1.2, 1.2, 4.9), SUIT, 760, tones((gold, "yellow:velvet"), (face_, SHIRT)), [face_, gold], 92)
    pelt(form, (0, .1, 3.8), (.95, .9, .85), 34, .2, .07, SUIT, lambda x, y, z: one(face_, (x, y, z)) < .1 or z < 3.4)
    for s in SIDES:
        y = front(form, s * .56, 3.5)
        ball((s * .56, y + .02, 3.5), (.15, .05, .12), "pink:skin", (0, 0, s * 34), n=9)
    top = S.join(P([(0, -.8, 3.6), (0, -1.15, 3.6), (0, -1.42, 3.52)], [.19, .15, .05], .05), B((0, -.86, 3.56), (.28, .16, .12)), k=.12)
    clay(top, (-.4, -1.6, 3.3), (.4, -.6, 3.9), BILL, 170, None, (), 56)
    peep(PENG_EYE, .28, (.05, .03), 14)


def peng_jaw():
    clay(P([(0, -.8, 3.45), (0, -1.1, 3.42), (0, -1.3, 3.44)], [.14, .11, .05], .05), (-.3, -1.5, 3.1), (.3, -.6, 3.7), BILL, 90, None, (), 44)


def peng_wing(s):
    def build():
        pts = [(s * .98, 0, 2.72), (s * 1.3, -.04, 2.1), (s * 1.3, -.2, 1.45)] if s < 0 else [(.98, 0, 2.72), (1.32, -.12, 2.2), (1.24, -.72, 1.86)]
        form = P(pts, [.26, .27, .17], .25)
        clay(form, (min(q[0] for q in pts) - .5, -1.2, 1.1), (max(q[0] for q in pts) + .5, .5, 3.2), SUIT, 210, None, (), 56)
        pelt(form, tuple(np.mean(pts, 0)), (.35, .5, .6), 12, .22, .08, SUIT)
        if s > 0:                                                                                              # with the towel, sir?
            grid = []
            for i, (x, z) in enumerate(((1.62, .82), (1.62, .98), (1.62, 1.06), (1.6, 1.22), (1.56, 1.55), (1.52, 1.95), (1.4, 2.2), (1.2, 2.24), (1.04, 2.05), (1.0, 1.7), (.98, 1.35))):
                grid.append([(x + .03 * sin(j * 2.2 + 1), -1.0 + .82 * j / 5, z + .02 * sin(j)) for j in range(6)])
            sheet(grid, .05, ["snow:cloth", "red:cloth"], None, None, lambda i, j: 1 if i == 1 or i == 3 and False else 0, 60)
    return build


def models():
    out = {"DogBody": dog_body, "DogHead": dog_head, "DogLids": blinks(DOG_EYE, .3, GOLD), "DogTail": dog_tail, "DogTailTip": dog_tip, **four("Dog", fur=GOLD, foot=PALE, r=.42, shag=30, tris=230),
           "PigBody": pig_body, "PigHead": pig_head, "PigLids": blinks(PIG_EYE, .27, PINK, 14), "PigTail": pig_tail, **four("Pig", fur=PINK, foot="coonD:plastic", top=1.7, r=.46, hoof=True, low=.36, tris=300),
           "CowBody": cow_body, "CowHead": cow_head, "CowLids": blinks(COW_EYE, .26, COAL, 14, -48), "CowTail": cow_tail, "CowTailTip": cow_tip, **four("Cow", fur=MILK, foot="coonD:plastic", fy=-1.1, by=1.5, top=2.1, r=.4, hoof=True, low=.42, tris=280),
           "RabbitBody": hare_body, "RabbitHead": hare_head, "RabbitLids": blinks(HARE_EYE, .29, SAND, 14), "RabbitTail": hare_tail, **four("Rabbit", .62, -.95, .98, .8, 1.3, .34, .44, fur=SAND, foot=WOOL, low=.3, tris=230),
           "MonkeyBody": ape_body, "MonkeyHead": ape_head, "MonkeyLids": blinks(APE_EYE, .25, FACE, 6), "MonkeyTail": ape_tail, "MonkeyTailTip": ape_tip, **four("Monkey", .84, bx=.84, fur=BROWN, foot=FACE, r=.46, back=.38, toes=4, low=.46, shag=40, tris=260),
           "CapybaraBody": capy_body, "CapybaraHead": capy_head, "CapybaraLids": blinks(CAPY_EYE, .22, HIDE, 24, 2), "CapybaraTail": capy_tail, **four("Capybara", fur=HIDE, foot=DARK, top=1.7, r=.42, low=.5, tris=230),
           "DuckBody": duck_body, "DuckHead": duck_head, "DuckJaw": duck_jaw, "DuckLids": blinks(DUCK_EYE, .29, DOWN, 16), "DuckWingL": duck_wing(1), "DuckWingR": duck_wing(-1), "DuckLegL": web(1, .55, 1.25), "DuckLegR": web(-1, .55, 1.25),
           "PenguinBody": peng_body, "PenguinHead": peng_head, "PenguinJaw": peng_jaw, "PenguinLids": blinks(PENG_EYE, .28, SUIT, 14), "PenguinWingL": peng_wing(1), "PenguinWingR": peng_wing(-1), "PenguinLegL": web(1, .5, .88), "PenguinLegR": web(-1, .5, .88)}
    return {name: piece(build) for name, build in out.items()}


if __name__ == "__main__":
    run(models())
