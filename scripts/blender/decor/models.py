"""Blender entry point of the decorations. blender -b -P models.py -- <out> names
What moves is a model of its own, built in the place where it belongs, so that it fits when both stand on the same spot."""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
sys.path[:0] = [str(Path(__file__).resolve().parent)]
from decorkit import *  # noqa: F403,E402
import plant  # noqa: E402


def mug(m, coffee):
    R = 1.95
    lathe([(0, .1), (1.5, .1), (1.56, 0), (1.74, 0), (1.9, .1), (R, .32), (R, 4.55), (1.99, 4.66), (1.97, 4.82), (1.86, 4.92), (1.72, 4.9), (1.63, 4.78), (1.61, 4.6), (1.6, 4.3 if coffee else 1.6)]
          + ([] if coffee else [(1.45, 1.35), (0, 1.3)]), m, n=32, angle=50)
    if coffee:
        lathe([(1.62, 4.42), (.8, 4.42), (0, 4.42)], COFFEE, n=24)
    sweep(curve([(1.75, 0, 3.95), (2.45, 0, 4.12), (3.2, 0, 3.85), (3.58, 0, 3.1), (3.5, 0, 2.2), (2.95, 0, 1.45), (2.3, 0, 1.12), (1.75, 0, 1.05)], 2), .44, m, 9, caps=False, angle=80)


def mug_boss():
    mug(CREAM, True)


def eye(c, r, flat, way, look=(0, 0), k=.48, n=14):
    """A white ball pressed flat, and its pupil. way: degrees around Z it looks to, 0 is the front."""
    with at(c, (0, 0, way)):
        ball((0, 0, 0), (r, flat, r), WHITE, n=n)
        x, z = look[0] * r, look[1] * r
        ball((x, -flat * max(.1, 1 - (x * x + z * z) / r / r) ** .5 * .9, z), (r * k, flat * .3, r * k), BLACK, n=8)


def bill(c, w, d, h, low=.75, tris=(330, 190)):
    """A duck's bill: a broad upper half that turns up at its rim, and the lower one under it."""
    x, y, z = c
    up = S.join(S.ball((x, y, z), (w, d, h)), S.ball((x, y + d * .25, z + h * .75), (w * .42, d * .55, h * .8)), S.ball((x, y - d * .62, z + h * .12), (w * .62, d * .36, h * .62)), k=.45 * w)
    up = S.cut(up, S.ball((x, y - d * .2, z - h * 1.55), (w * 1.5, d * 1.5, h * 1.25)), k=.1)
    lo, hi = (x - w * 1.15, y - d * 1.2, z - h * 1.2), (x + w * 1.15, y + d * 1.1, z + h * 1.9)
    S.sculpt(up, lo, hi, ORA, tris[0], 60)
    under = S.ball((x, y + d * .05, z - h * .62), (w * low, d * .8, h * .62))
    S.sculpt(under, (x - w, y - d, z - h * 1.5), (x + w, y + d, z + h * .2), ORAD, tris[1], 44)


def mug_duck():
    mug(YEL, False)
    for s, a in ((-1, -27), (1, 27)):
        t = rad(a)
        eye((1.93 * sin(t), -1.93 * cos(t), 3.25), .62, .26, a, (-.02 * s, -.05), .46)
    bill((0, -2.2, 1.95), 1.32, .82, .42)


def plinth(R, h, m=PLINTH, seat=0):
    if seat:                                                           # flat, with a ring under whoever stands on it
        lathe([(0, 0), (R - .1, 0), (R, .1), (R, h - .14), (R - .12, h), (0, h)], m, n=26)
        lathe([(seat + .16, h - .02), (seat + .18, h + .1), (seat + .06, h + .2), (seat - .2, h + .2)], GOLD, n=22)
        return
    lathe([(0, 0), (R - .1, 0), (R, .1), (R, h - .2)], m, n=26)
    lathe([(R - .03, h - .24), (R + .05, h - .16), (R + .03, h - .03), (R - .18, h + .02), (R - .26, h - .06), (R - .26, h - .2)], GOLD, n=26)
    lathe([(R - .24, h - .16), (0, h - .16)], m, n=14)


def bobble_boss():
    plinth(2.1, 1.1)
    suit = S.join(S.ball((0, .1, 1.35), (1.72, 1.12, 1.35)), S.block((0, .1, 1.5), (3.5, 1.75, 1.75), .6), S.rod((0, .1, 1.6), (0, .1, 2.75), .95, .62), k=.5)
    suit = S.cut(suit, S.block((0, 0, 3.6), (5, 5, 1.6), .1), S.block((0, 0, -.1), (6, 6, 2.1), .05), k=.08)
    S.sculpt(suit, (-2, -1.6, .8), (2, 1.6, 3), SUIT, 400, 80)
    for s in SIDES:                                                    # collar
        with at((s * .36, -.68, 2.52), (52, s * 10, s * 26)):
            plate([(-.3, -.3), (.14, -.36), (.36, .22), (-.36, .22)] if s > 0 else [(-.14, -.36), (.3, -.3), (.36, .22), (-.36, .22)], .14, 'dwhite:dcloth', b=.03, seg=1)
    with at((0, -.9, 2.28), (68, 0, 0)):
        plate([(-.2, .2), (.2, .2), (.14, -.18), (-.14, -.18)], .2, TIE, b=.05, seg=1)
    with at((0, -1.02, 1.2), (80, 0, 0)):
        plate([(-.13, .95), (.13, .95), (.3, .12), (0, -.2), (-.3, .12)], .16, TIE, b=.05, seg=1)
    lathe([(.66, 2.72), (.66, 2.86), (.4, 2.9), (0, 2.9)], SPRING, (0, .1, 0), n=12)
    coil(2.86, 3.95, .48, 3.5, .09)


def boss_head():
    """Hangs on the spring. It nods around (0, 0, 3.3)."""
    skull = S.join(S.ball((0, .05, 5.75), (2.0, 1.72, 1.85)), S.ball((0, -.08, 4.85), (2.1, 1.6, 1.12)), S.block((0, -.06, 4.72), (3.7, 2.7, 1.9), .9), k=.6)
    for s in SIDES:
        ear = S.cut(S.ball((s * 2.3, -.12, 5.1), (.56, .34, .66)), S.ball((s * 2.38, -.52, 5.1), (.3, .22, .4)), k=.14)
        skull = S.join(skull, ear, k=.12)
    S.sculpt(skull, (-3, -1.9, 3.6), (3, 1.9, 7.8), SKIN, 600, 96)
    hair = []
    for s in SIDES:
        hair += [S.ball((s * 1.72, .1, 6.25), (.66, .74, .86)), S.ball((s * 2.0, .1, 6.85), (.55, .7, .44), (0, s * 28, 0)), S.ball((s * 1.62, .85, 5.9), (.6, .62, 1.0)), S.ball((s * 2.2, .15, 6.25), (.46, .6, .4), (0, s * 20, 0))]
    hair += [S.ball((x, 1.42, 5.75), (.75, .5, 1.0)) for x in (-.8, 0, .8)]
    wave = lambda f: (lambda p: f(p) + .035 * np.sin(p[:, 2] * 7 + p[:, 0] * 2))
    S.sculpt(wave(S.join(*hair, k=.3)), (-2.7, -.8, 4.6), (2.7, 2.1, 7.4), HAIR, 390, 90)
    for s in SIDES:
        eye((s * .72, -1.48, 5.72), .6, .32, s * 17, (-.2 * s, -.1), .36, 12)
        with at((s * .76, -1.74, 6.16), (-12, -s * 17, s * 20)):
            rbox((0, 0, -.16), (1.24, .36, .34), HAIR, .1, .08, seg=1, bseg=1)
    ball((0, -1.84, 5.36), (.31, .29, .29), NOSE, n=10)
    tash = S.join(*[S.path([(s * .08, -1.72, 5.12), (s * .5, -1.78, 4.98), (s * .98, -1.52, 4.62)], [.24, .29, .1], .2) for s in SIDES], k=.12)
    S.sculpt(tash, (-1.3, -2.2, 4.3), (1.3, -1.1, 5.5), HAIR, 190, 60)


def bobble_duck():
    plinth(1.85, .9, seat=.95)
    body = S.join(S.ball((0, .15, 2.1), (1.38, 1.72, 1.18)), S.path([(0, 1.3, 2.35), (0, 1.95, 2.95), (0, 2.05, 3.35)], [.72, .42, .2], .4), k=.5)
    body = S.cut(body, S.block((0, 0, 0), (6, 6, 1.9), .05), k=.06)
    S.sculpt(body, (-1.6, -1.8, .7), (1.6, 2.5, 3.7), YEL, 430, 90)
    for s in SIDES:
        wing = S.join(S.ball((s * 1.3, .2, 2.28), (.26, .88, .6), (12, 0, 0)), S.ball((s * 1.28, .95, 2.5), (.2, .55, .28), (24, 0, 0)), k=.25)
        S.sculpt(wing, (min(s * .9, s * 1.8), -1, 1.4), (max(s * .9, s * 1.8), 1.8, 3.2), YELD, 130, 60)
    lathe([(.66, 3.12), (.66, 3.3), (.4, 3.34), (0, 3.34)], SPRING, (0, -.12, 0), n=12)
    with at((0, -.12, 0)):
        coil(3.3, 4.3, .48, 3.5, .09)


def duck_head():
    """Hangs on the spring. It nods around (0, -.12, 3.7)."""
    head = S.join(S.ball((0, -.1, 5.72), (1.72, 1.68, 1.66)), S.ball((0, .3, 6.2), (1.2, 1.2, 1.1)), k=.5)
    S.sculpt(head, (-1.9, -2, 3.9), (1.9, 1.8, 7.6), YEL, 370, 70)
    for s in SIDES:
        c, a = (s * .76, -1.42, 5.98), s * 26
        eye(c, .6, .34, a, (-.16 * s, -.16), .4, 12)
        with at(c, (0, 0, a)):                                          # a heavy lid over the upper half
            lid_ = S.cut(S.ball((0, 0, 0), (.635, .375, .635)), S.block((0, 0, -.62), (2, 2, 1.3), .01, (0, s * 5, 0)), k=.04)
            S.sculpt(lid_, (-.75, -.5, -.1), (.75, .5, .75), YELD, 105, 44)
    bill((0, -1.95, 5.3), 1.1, .85, .36, .8, (230, 130))


def lava_lamp():
    lathe([(0, 0), (2.02, 0), (2.12, .1), (2.12, .24), (2.04, .32)], GOLD, n=32)
    lathe([(2.03, .3), (1.92, .5), (1.3, 1.72), (1.22, 1.9), (1.3, 2.08), (1.72, 2.95), (1.8, 3.1)], PURPLE, n=32, angle=34)
    lathe([(1.8, 3.08), (1.94, 3.12), (1.96, 3.26), (1.9, 3.38), (1.76, 3.4), (1.7, 3.3), (1.7, 3.1)], GOLD, n=32)
    lathe([(1.72, 3.3), (0, 3.3)], HOLE, n=20)
    lathe([(0, 3.3), (1.72, 3.3), (1.95, 3.9), (2.03, 4.5), (1.98, 5.1), (1.72, 6.3), (1.42, 7.5), (1.22, 8.15), (0, 8.15)], 'glass', n=28, angle=70)
    lathe([(1.3, 8.02), (1.36, 8.1), (1.36, 8.24), (1.28, 8.3)], GOLD, n=28)
    lathe([(1.27, 8.24), (1.2, 8.5), (.92, 9.3), (.8, 9.42), (.5, 9.46), (0, 9.46)], PURPLE, n=28, angle=40)
    lathe([(1.3, 8.06), (0, 8.06)], HOLE, n=16, inside=True)
    dome_ = [(1.5 * cos(rad(a)), 3.34 + 1.0 * sin(rad(a))) for a in (0, 22, 45, 68, 90)]
    lathe(dome_, 'g_yellow', n=18, angle=80)                                     # the wax that never leaves the ground


def lava_blob():
    ico((0, 0, .5), (.5, .5, .5), 'g_yellow', 2)


def desk_plant():
    lathe([(0, .12), (1.1, .12), (1.2, 0), (1.42, 0), (1.52, .12), (1.9, 2.72), (1.92, 2.8)], TERRA, n=28, angle=50)
    lathe([(1.9, 2.78), (2.16, 2.82), (2.22, 2.94), (2.26, 3.78), (2.2, 3.92), (2.06, 3.96), (1.94, 3.88), (1.92, 3.5)], TERRA, n=28, angle=46)
    lathe([(1.95, 3.55), (1.4, 3.62), (.7, 3.72), (0, 3.74)], SOIL, n=20)
    for leaf in plant.LEAVES:
        a, out, z = leaf[:3]
        foot = plant.rows(leaf)[0][2]
        sweep(curve([(foot[0] * .15, foot[1] * .15 + .1, 3.6), (foot[0] * .5, foot[1] * .5, (3.6 + z) / 2 + .2), foot], 2), [.19, .18, .16, .14, .12], STEM, 5, angle=80)
        sheet_(plant.rows(leaf), LEAF, .09)


FW, FH = 11., 13.2


def poster(m):
    w, h, b = FW / 2, FH / 2, 1.3
    with at((0, 0, h), (90, 0, 0)):                                              # x right, y up, z to the front
        plate([(-w + .5, -h + .5), (w - .5, -h + .5), (w - .5, h - .5), (-w + .5, h - .5)], .2, 'dhole:dgrain', (0, 0, -.5), b=0)
        for turn, along, across in ((0, w, h), (90, h, w), (180, w, h), (270, h, w)):
            with at(rot=(0, 0, turn)):
                r = .32
                out = [(-along + r, -across + r * .3), (along - r, -across + r * .3), (along - b, -across + b), (-along + b, -across + b)]
                out = [(-along + r * .55, -across + r * .55), (-along + r * 1.5, -across), (along - r * 1.5, -across), (along - r * .55, -across + r * .55), (along - b - .02, -across + b), (-along + b + .02, -across + b)]
                plate(out, 1.15, m, (0, 0, -.45), b=.14, seg=2)
        plate([(-w + b - .1, -h + b - .1), (w - b + .1, -h + b - .1), (w - b + .1, h - b + .1), (-w + b - .1, h - b + .1)], .1, PAPER, (0, 0, .02), b=0)


def cuckoo_clock():
    w, d, e, top = 4.1, 2.0, 5.5, 9.2                                           # half width, half depth, eaves, ridge
    front([(-w, 0), (w, 0), (w, e), (0, top), (-w, e)], -d, d, WOOD, .14, 1)
    front([(-w - .18, 0), (w + .18, 0), (w + .18, .5), (-w - .18, .5)], -d - .18, d, WOOD, .12, 1)
    slope = math.degrees(math.atan2(top - e, w))
    for s in SIDES:                                                              # four rows of shingles on each side, the lower under the upper
        with at((0, 0, top + .28), (0, s * slope, 0)):
            for i in range(4):
                lo, hi = i * 1.98 - .05, (i + 1) * 1.98 + .2
                cuts = [-d - .95, -.7 + .9 * (i % 2), d + .12]
                for y0, y1 in zip(cuts, cuts[1:]):
                    box((s * (lo + hi) / 2, (y0 + y1) / 2, .24 - .03 * i), (hi - lo, y1 - y0 - .05, .62), WOOD, .11, (0, s * 4.5, 0), seg=1)
    box((0, -.42, top + .62), (1.1, 2 * d + 1.1, .55), WOOD, .14, (0, 0, 0), seg=1)
    # the window of the bird: an arch, two little doors, a sill
    with at((0, -d, -.72), (90, 0, 0)):
        plate([(-1.05, 5.55), (1.05, 5.55)] + [(1.05 * cos(rad(a)), 6.85 + 1.05 * sin(rad(a))) for a in range(0, 181, 30)], .03, HOLE, b=0)
        sweep([(-1.18, 5.5, .05)] + [(1.2 * cos(rad(a)), 6.85 + 1.2 * sin(rad(a)), .05) for a in range(180, -1, -30)] + [(1.18, 5.5, .05)], .16, WOODL, 4, caps=False)
    box((0, -d - .2, 4.7), (2.7, .55, .26), WOODL, .06, seg=1)
    for s in SIDES:
        with at((s * 1.25, -d - .1, 4.9), (0, 0, s * 20)):
            front([(0, 0), (s * 1.0, 0), (s * 1.0, 1.85), (s * .6, 2.1), (0, 2.1)][::s], -.2, 0, WOODL, .05, 1)
            ball((s * .8, -.24, 1.0), .09, GOLD, n=6)
    with at((0, -d, 2.3), (90, 0, 0), .93):                                        # the face and its hands, at ten past ten
        lathe([(2.35, 0), (2.44, .14), (2.38, .38), (2.16, .38), (2.06, .2)], GOLD, n=26)
        lathe([(2.1, .22), (0, .22)], PAPER, n=26)
        for a, ln, wd in ((-54, 1.5, .11), (54, 1.0, .15)):
            with at((0, 0, .25), (0, 0, a)):
                plate([(-wd, -.3), (wd, -.3), (wd, ln * .75), (0, ln + .15), (-wd, ln * .75)], .08, BLACK, b=0)
        lathe([(.24, .22), (.24, .4), (0, .46)], BLACK, n=8)
    for s in SIDES:                                                              # a leaf with five points on each side
        with at((s * 3.1, -d - .02, 1.6), (90, 0, 0)):
            turn = 20 if s > 0 else 160                                          # the way its middle lobe looks
            half = [(0, 1.72), (13, 1.28), (20, 1.0), (30, 1.08), (48, 1.62), (62, 1.2), (72, .86), (84, .9), (104, 1.3), (120, .9), (150, .5)]
            pts = [(r * cos(rad(turn + a)), r * sin(rad(turn + a))) for a, r in half[1:][::-1]] + [(1.72 * cos(rad(turn)), 1.72 * sin(rad(turn)))] + [(r * cos(rad(turn - a)), r * sin(rad(turn - a))) for a, r in half[1:]]
            plate(pts, .3, LEAF, (0, 0, 0), b=.1, seg=1)
    for x in (-2.3, 2.3):                                                        # a weight on its chain on each side
        for i in range(3):
            ringlet((x, -.6, -.3 - i * .58), .2, .38, .075, GOLD, (0, 0, 90 * (i % 2)), 7, 4)
        prof = []
        for i, r in enumerate((.5, .82, .92, .82, .56)):
            z = -1.95 - i * .58
            prof += [(r * .9, z), (r, z - .3)]
        lathe([(0, -1.8), (.24, -1.84)] + prof + [(.2, -4.9), (0, -4.95)], CONE, (x, -.6, 0), n=10, angle=75)
    lathe([(.1, .1), (.1, -.3)], GOLD, (0, -.6, 0), n=6)


def cuckoo_bird():
    """Looks to the front. It slides back into the house, 1.9."""
    with at((0, -2.35, 4.83), (0, 0, 0), 1.22):
        S.sculpt(S.join(S.ball((0, .1, .72), (.56, .8, .56)), S.path([(0, .7, .8), (0, 1.25, 1.12)], [.3, .12], .2), S.ball((0, -.42, 1.42), (.46, .46, .44)), k=.22), (-.8, -1.1, 0), (.8, 1.5, 2.1), YEL, 240, 60)
        lathe([(.18, 0), (.13, .2), (0, .48)], ORA, (0, -.8, 1.4), (90, 0, 0), n=8, angle=60)
        for s in SIDES:
            ball((s * .28, -.76, 1.56), .09, BLACK, n=7)
            ball((s * .5, .2, .76), (.14, .46, .28), YELD, n=8)


def cuckoo_pendulum():
    """Swings around (0, -.6, .3)."""
    lathe([(.085, .3), (.085, -2.1)], GOLD, (0, -1.05, 0), n=7)
    with at((0, -1.05, -2.75), (90, 0, 0)):
        lathe([(0, -.3), (.6, -.24), (.84, -.08), (.88, 0), (.84, .08), (.6, .24), (0, .3)], GOLD, n=16, angle=60)


def filing_cabinet():
    w, d, h = 6.2, 6.6, 9.3
    for x in (-1, 1):
        for y in (-1, 1):
            lathe([(0, 0), (.42, 0), (.5, .1), (.5, .62), (.42, .7)], 'dblack:dcoat', (x * 2.45, y * 2.65, 0), n=12)
    b = .6
    # a shell around three drawers, so that one can look into the open one
    rbox((0, 0, b + h - .42), (w, d, .42), OLIVE, .26, .14, seg=3, bseg=2), rbox((0, 0, b), (w, d, .42), OLIVE, .26, .12, seg=2, bseg=1)
    for s in SIDES:
        box((s * (w / 2 - .17), 0, b + h / 2), (.34, d, h - .5), OLIVE, .1, seg=1)
    box((0, d / 2 - .15, b + h / 2), (w - .3, .3, h - .5), OLIVE, .1, seg=1)
    for z in (b + 3.1, b + 6.02):
        box((0, -d / 2 + .6, z + .14), (w - .5, 1.1, .2), OLIVE, .05, seg=1)
    box((0, 1.2, b + h / 2), (w - .5, 2.2, h - .8), HOLE, 0)                       # what is in there stays dark
    for i, z in enumerate((b + .4, b + 3.34, b + 6.28)):
        out = 2.1 if i == 1 else 0
        y = -d / 2 - .1 - out
        box((0, y + .05, z + 1.3), (w - .76, .46, 2.56), OLIVE, .13, seg=2)
        if out:
            for s in SIDES:
                box((s * 2.45, y + 1.9, z + 1.0), (.18, 3.6, 1.75), OLIVED, 0), box((s * 2.62, y + 2.0, z + .95), (.14, 3.6, .3), 'dsteel:dshine', 0)
            box((0, y + 1.9, z + .2), (4.9, 3.6, .14), OLIVED, 0)
            for k in range(6):                                                   # folders, their tabs in turns left, middle and right
                lean, t = -3 - k * 1.5, (-1.5, .2, 1.45)[k % 3]
                with at((0, y + .62 + k * .42, z + .3), (lean, 0, 0)):
                    front([(-2.2, 0), (2.2, 0), (2.2, 2.3 + .06 * k), (t + .72, 2.3 + .06 * k), (t + .58, 2.68 + .06 * k), (t - .58, 2.68 + .06 * k), (t - .72, 2.3 + .06 * k), (-2.2, 2.3 + .06 * k)], -.06, .06, FOLDER, 0, 1)
        f = y - .18
        box((0, f - .05, z + 1.9), (1.95, .14, .9), GOLD, .05, seg=1), box((0, f - .11, z + 1.9), (1.6, .1, .58), PAPER, 0)
        sweep(curve([(-1.3, f + .05, z + .98), (-1.28, f - .42, z + .9), (-.9, f - .55, z + .78), (.9, f - .55, z + .78), (1.28, f - .42, z + .9), (1.3, f + .05, z + .98)], 2), .16, GOLD, 7, angle=80)
        for s in SIDES:
            lathe([(.34, 0), (.34, .06), (.26, .12), (0, .13)], GOLD, (s * 1.3, f, z + .98), (90, 0, 0), n=10)


MODELS = {'DecorMugBoss': mug_boss, 'DecorMugDuck': mug_duck, 'DecorBobbleBoss': bobble_boss, 'DecorBobbleBossHead': boss_head, 'DecorBobbleDuck': bobble_duck, 'DecorBobbleDuckHead': duck_head,
          'DecorLavaLamp': lava_lamp, 'DecorLavaBlob': lava_blob, 'DecorDeskPlant': desk_plant, 'DecorPosterDuck': lambda: poster(WOOD), 'DecorPosterCalm': lambda: poster(WOODD),
          'DecorCuckooClock': cuckoo_clock, 'DecorCuckooBird': cuckoo_bird, 'DecorCuckooPendulum': cuckoo_pendulum, 'DecorFilingCabinet': filing_cabinet}
kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])
