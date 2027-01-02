"""The rollercoaster: car, track, posts, frames, skirt, the low arch and the station. The rails lie at x +-2.4, their top at z 3 of a piece of track.
The game puts a car one stud above the rails, so its wheels reach down to z -1."""
from parkkit import *  # noqa: F403
import numpy as np

GAUGE = 2.4


def table(rows):
    xs, ys = zip(*rows)
    return lambda v: float(np.interp(v, xs, ys))


def train():
    Y = [-5.3, -5.05, -4.5, -3.7, -2.7, -1.7, -.6, .5, 1.4, 2.3, 3.3, 4.2, 4.8, 5.05]
    half = table([(-5.3, 1.75), (-5.05, 2.25), (-4.5, 2.65), (-3.7, 2.9), (-2.7, 3.0), (2.3, 3.0), (4.2, 2.8), (4.8, 2.5), (5.05, 2.1)])
    high = table([(-5.3, 1.75), (-5.05, 2.2), (-4.5, 2.65), (-3.7, 2.95), (-2.7, 3.2), (-.6, 3.1), (.5, 3.2), (1.4, 3.5), (2.3, 3.7), (3.3, 3.45), (4.2, 2.95), (4.8, 2.35), (5.05, 1.9)])
    low = lambda y: .75
    def tone(i, j):
        if i < 4 and j in (4, 5):
            return C_
        if i in (1, 2, 3) and j in (3, 6):
            return R_
        return R_ if j in (0, 9) or i < 9 else R_
    rows = shell(Y, half, high, low, 10, R_, (4, 9, 2, 8), GOLD, .13, DK, .95, 3.2, 48, 6, tone)
    for s, j in ((1, 4), (-1, 6)):                           # a golden line between the red and the cream, and along the side
        sweep([rows[i][j] + Vector((0, 0, .02)) for i in range(5)], .07, GOLD, 4, angle=70)
        pts = [(s * (half(y) + .03), y, 1.75) for y in (-4.5, -3.7, -2.7, 0, 2.3, 4.2)]
        sweep(pts, .07, GOLDD, 4, angle=70)
    with at((0, -3.98, 2.86), (-69, 0, 0)):                  # the star lies on the nose
        star5(.98, GOLD, .17)
    for s in SIDES:
        with at((s * 1.42, -4.93, 1.72), (-6, 0, s * 20)):
            headlamp(.42, .32, GOLD)
    # the chrome that goes all the way round, and the frame below
    ring = [(s * x, y, .92) for s, line in ((1, ((0, -5.55), (1.3, -5.45), (2.3, -5.1), (2.95, -4.3), (3.12, -3.0), (3.12, 3.0), (2.95, 4.5), (2.3, 5.2), (1.2, 5.4))), (-1, ((0, 5.45), (1.2, 5.4), (2.3, 5.2), (2.95, 4.5), (3.12, 3.0), (3.12, -3.0), (2.95, -4.3), (2.3, -5.1), (1.3, -5.45)))) for x, y in line]
    sweep(ring, 1, ST_, section=[(-.14, -.26), (.1, -.2), (.2, 0), (.1, .2), (-.14, .26)], closed=True, angle=50)
    for s in SIDES:
        for y in (-3.6, -2.2, -.8, .8, 2.2, 3.6):
            with side(s * 3.16, y, .92):
                stud(0, -.16, 0, .13, STL_, 6)
    for x in (-1.5, 0, 1.5):
        stud(x, -5.72 + abs(x) * .07, .92, .12, STL_, 6)
    box((0, 0, .35), (3.9, 9.2, .7), IO, .1, seg=1)
    for s in SIDES:
        box((s * GAUGE, 0, .3), (.3, 8.6, .55), IOL, .05, seg=1)
        for c in (-2.9, 2.9):
            xs = s * GAUGE
            with at((0, 0, -.97)):
                for d in (-.72, .72):
                    with at((0, 0, 0)):
                        wheel(xs, c + d, .62, .5, STD_, ST_, 12, s, GOLD)
            box((xs + s * .36, c, -.25), (.14, 1.9, .34), ST_, .05, seg=1)
            with side(s * (GAUGE + .43), c, -.05):
                stud(0, 0, 0, .13, STL_, 6)
        with side(s * 3.05, .1, 1.05):                       # a step to climb in
            box((0, -.28, -.45), (1.5, .5, .12), STL_, .04, seg=1)
    # inside: two seats of red leather, the bar over the lap, a board with a dial
    for s in SIDES:
        with at((s * 1.27, 1.25, 1.66)):
            armchair(2.36, 2.1, 3.0, 4)
            with at((0, .5, 2.78)):
                sweep(soft([(-.62, 0, 0), (-.62, .32, .34), (.62, .32, .34), (.62, 0, 0)], .15, 2), .08, STL_, 6, caps=False)
        bar_ = soft([(s * 1.27 - .95, .25, 1.75), (s * 1.27 - .95, -1.0, 3.25), (s * 1.27 + .95, -1.0, 3.25), (s * 1.27 + .95, .25, 1.75)], .4, 3)
        sweep(bar_, .11, STL_, 7, angle=70)
        sweep([(s * 1.27 - .5, -1.02, 3.25), (s * 1.27 + .5, -1.02, 3.25)], .19, RU, 8)
    with at((0, -2.45, 2.72), (28, 0, 180)):
        gauge((0, 0, 0), .34, 40, GOLD, 12, .2, 5)
    with at((0, 5.02, 0), (0, 0, 180)):                      # the back: two red lamps and a hook
        for s in SIDES:
            with at((s * 1.25, 0, 1.45), (90, 0, 0)):
                lathe([(.36, -.1), (.36, .1), (.28, .16)], GOLD, n=10, angle=40)
                lathe([(.28, .12), (.2, .24), (0, .28)], "g_red", n=10, angle=80)
        box((0, -.3, .5), (.7, .9, .24), IO, .06, seg=1)


def track(long=6.14, ties=(-2.0, 0, 2.0), deep=.95, lit=(-1.5, 1.5)):
    """A bulb stands every 3 studs on a board along the ends of the ties: below the rails, so whoever rides does not look into it. The iron
    around the end of each beam lies over the joint, which opens where the track bends up."""
    for s in SIDES:
        x = s * GAUGE
        box((x, 0, 2.88), (.5, long, .24), RL, .07, seg=1)
        box((x, 0, 2.62), (.18, long, .32), RD, 0, seg=1)
        box((x, 0, 2.42), (.66, long, .14), R_, 0, seg=1)
        box((s * 1.55, 0, .75), (.62, long - .04, 1.5), WBD, 0, seg=1)          # the beams that lie on the posts
        box((s * 1.55, -long / 2, .71), (.78, 1.15, 1.62), WB, 0, seg=1)
        box((s * 3.2, 0, 1.98), (.16, long, .52), RB, 0, seg=1)
        for y in lit:
            lathe([(.3, 0), (.27, .27), (0, .42)], CORE, (s * 3.27, y, 2.0), (0, s * 72, 0), n=6, angle=85)
        for y in ties:
            for g in SIDES:
                stud_up((x + g * .25, y, 2.48), .12)
    for i, y in enumerate(ties):
        box((0, y, 1.93), (6.3, deep, .85), TIM[i], .09, (0, 0, rnd.uniform(-1.2, 1.2) * len(ties) / 3), seg=1)
    if len(ties) > 2:
        bar((-1.5, -2.6, .5), (1.5, 2.6, .5), .34, WBD)


def link():
    """Half a piece of track, for everywhere it bends."""
    track(3.14, (-.78, .78), .85, (0,))


def beam():
    """One timber of the trestle between two posts, 10 long. The game puts its ends where they belong and stretches it in between."""
    box((0, 0, 0), (.66, 10, .74), WB, .07, seg=1)


def stud_up(p, r, m=STL_):
    with at(p, (-90, 0, 0)):
        stud(0, 0, 0, r, m, 4)


def trestle(h, cells, foot):
    """Four legs of white timber with crossed boards. A frame stands on a post and on itself, so their legs meet at the top."""
    top, low, t = 1.5, 1.68 if foot else 1.5, .86
    z0 = .55 if foot else 0
    for a in SIDES:
        for b in SIDES:
            sweep([(a * low, b * low, z0), (a * top, b * top, h)], 1, WB, section=[(x * (t / 2 - c), y * (t / 2 - d)) for x, y, c, d in ((-1, -1, .1, 0), (1, -1, .1, 0), (1, -1, 0, .1), (1, 1, 0, .1), (1, 1, .1, 0), (-1, 1, .1, 0), (-1, 1, 0, .1), (-1, -1, 0, .1))], angle=30)
            if foot:
                box((a * 1.56, b * 1.56, .3), (1.25, 1.25, .6), CO, .14, seg=1)
    z_ = lambda i: (1.35 if foot else .35) + (h - (1.95 if foot else .7)) * i / cells
    wide = lambda z: low + (top - low) * z / h
    for k in range(4):
        with at((0, 0, 0), (0, 0, 90 * k)):
            for i in range(cells + 1):
                if not foot and i == 1:
                    continue
                w = wide(z_(i))
                box((0, -w - .08, z_(i)), (2 * w + .78, .74, .56), WBL if i % 2 else WB, 0, seg=1)
            for i in range(cells):
                lo, hi = z_(i + .1), z_(i + .9)
                s = 1 if (i + k) % 2 else -1
                bar((-s * wide(lo), -wide(lo) + .02, lo), (s * wide(hi), -wide(hi) + .02, hi), .42, WBD, .46)


def post():
    trestle(14, 3, True)
    box((0, 0, 13.78), (3.95, 3.95, .44), WBL, .1, seg=1)
    for k in range(4):
        with at((0, 0, 0), (0, 0, 90 * k)):
            for a in SIDES:
                stud(a * 1.66, -2.1, 1.35, .22, STD_, 4)
                stud(a * 1.52, -1.98, 9.2, .2, STD_, 4)


def frame8():
    trestle(8, 2, False)
    for k in range(4):
        with at((0, 0, 0), (0, 0, 90 * k)):
            for a in SIDES:
                for z in (.38, 7.62):                              # a block at every corner, with a bolt through it
                    if a > 0:
                        box((a * 1.56, -1.56, z), (.98, .98, .76), WB, .07, seg=1)
                    stud(a * 1.56, -2.05, z, .2, STD_, 6)


def skirt():
    """Boards on both sides of the low track, so that nobody walks under a train."""
    for s in SIDES:
        with at((0, s * 4.55, 0), (0, 0, 0 if s < 0 else 180)):
            n = 9
            for i in range(n):
                w = 8 / n
                box((-4 + w * (i + .5), 0, 1.36 + rnd.uniform(-.06, .06)), (w - .05, .26, 2.5), rnd.choice((RB, RB, RBD, RBL)), .0, seg=1)
            box((0, -.03, 2.78), (8.04, .62, .3), TIML, .08, seg=1)
            box((0, -.05, .22), (8.04, .5, .44), TIMD, 0, seg=1)
            for x in (-3.3, 0, 3.3):
                box((x, .32, 1.3), (.4, .4, 2.6), TIMB, 0, seg=1)


def low_arch():
    """The track runs through it. The game hangs HEADS DOWN behind its beam, on the two poles."""
    box((0, 0, .55), (16, 2.0, .9), TIMB, .1, seg=1)
    for s in SIDES:
        box((s * 6.2, 0, 1.2), (2.5, 2.4, .5), IO, .08, seg=1)
        for a in SIDES:
            for b in SIDES:
                stud_up((s * 6.2 + a * .95, b * .9, 1.43), .17)
        box((s * 6.2, 0, 4.9), (1.5, 1.3, 7.2), YB, .1, seg=1)
        for z in (2.2, 3.72, 5.24):                          # padding, worn by those who did not duck
            rbox((s * 6.2, 0, z), (2.5, 2.3, 1.42), HID, .6, .34, seg=3, bseg=2)
        for z in (3.67, 5.19):
            box((s * 6.2, 0, z), (2.1, 1.9, .2), IO, .0, seg=1)
        out = [(5.45, 8.2), (6.95, 8.2), (6.95, 9.0), (5.1, 11.95), (3.2, 11.95), (3.2, 10.5), (4.35, 10.45)]
        xz([(s * x, z) for x, z in (out if s > 0 else out[::-1])], .62, 1.24, YB, .09)
        for w in SIDES:                                      # black stripes on the slope, in front and behind
            with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
                g = s * (-w)
                a, b, c, d = (Vector((g * x, -.65, z)) for x, z in ((5.45, 8.7), (6.95, 9.0), (5.1, 11.95), (4.0, 10.6)))
                for i in range(3):
                    t0, t1 = (i - .02) / 3.4, (i + .5) / 3.4
                    plane([a.lerp(d, t0), b.lerp(c, t0 + .2), b.lerp(c, t1 + .2), a.lerp(d, t1)], "pdk:pboard", FRONT)
    box((0, 0, 11.2), (6.5, 1.1, 1.4), YB, .1, seg=1)
    for w in SIDES:
        with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
            for s in SIDES:
                stud(s * 6.2, -.66, 8.0, .24, STD_, 6)
                stud(s * 4.25, -.66, 11.45, .2, STD_, 6)
    for w in SIDES:
        with at((0, 0, 0), (0, 0, 0 if w < 0 else 180)):
            o = [(-3.9, 10.35), (3.9, 10.35), (3.9, 11.9), (2.0, 12.15), (0, 12.25), (-2.0, 12.15), (-3.9, 11.9)]
            xz(o, -.55, .3, RB, .07)
            xz([(x * .93, 11.28 + (z - 11.28) * .74) for x, z in o], -.82, .1, CBL, .03)
            for x in (-2.3, 0, 2.3):                          # which way the head has to go
                for dz in (0, .46):
                    z = 11.62 - dz
                    plane([(x - .52, -.94, z), (x, -.94, z - .42), (x, -.94, z - .16), (x - .52, -.94, z + .26)], RB, FRONT)
                    plane([(x, -.94, z - .42), (x + .52, -.94, z), (x + .52, -.94, z + .26), (x, -.94, z - .16)], RB, FRONT)
    for s in SIDES:
        box((s * 5.6, 1.15, 11.6), (.5, .6, 4.6), IO, .07, seg=1)                          # holds the sign of the game
        for z in (9.7, 10.6):
            box((s * 5.6, .8, z), (.72, .5, .34), ST_, 0, seg=1)
        p = [(s * 6.85, 0, 8.6), (s * 7.6, 0, 9.5), (s * 7.7, -.2, 11.2), (s * 7.2, -.9, 12.0), (s * 6.9, -1.35, 11.6)]
        sweep(curve(p, 3), .12, GOLDD, 6, caps=False)
        with at((s * 6.85, -1.42, 10.75), (-14, 0, 0)):
            lathe([(.82, 0), (.78, .1), (.42, .55), (.26, .85), (.14, 1.0), (0, 1.02)], R_, n=12, angle=50)
            lathe([(.76, .06), (.3, .5)], CL_, n=12, inside=True)
            lathe([(0, -.32), (.3, -.18), (.34, .1), (.2, .4)], "g_red", n=8, angle=80)


def station():
    # the floor is only a layer of boards, so that nobody walks into something the server knows nothing about
    for i in range(15):
        x = -14.6 + 29.2 * (i + .5) / 15
        box((x, -4.1, .09), (1.9, 9.4, .18), DECK[i % 3], 0, seg=1)
    box((0, .72, .14), (29.3, .5, .28), YB, .05, seg=1)
    for i in range(14):
        plane([(-14 + i * 2, .47 + .0, .285), (-13 + i * 2, .47, .285), (-13 + i * 2, .97, .285), (-14 + i * 2, .97, .285)], "pdk:pboard", Z)
    for s in SIDES:
        for y in (-8, 8.5):
            footp = (s * 14, y, 0)
            with at(footp):
                footing(1.7, 1.7 if y < 0 else 1.0, .9, steps=1, bolt=False)
                box((0, 0, 6.6), (1.4 if y < 0 else .95, 1.4 if y < 0 else .95, 11.6), YB, .1, seg=1)
                box((0, 0, 1.3), (1.6 if y < 0 else 1.12, 1.6 if y < 0 else 1.12, .5), IO, 0, seg=1)
                box((0, 0, 11.7), (1.8 if y < 0 else 1.3, 1.8 if y < 0 else 1.2, .5), YBL, .08, seg=1)
            g = 1 if y < 0 else -1                            # braces under the roof
            bar((s * 14, y, 8.8), (s * 11.4, y, 12.0), .5, YBD, .5)
            bar((s * 14, y, 8.8), (s * 14, y + g * 2.6, 12.0), .5, YBD, .5)
        box((s * 14, .25, 12.2), (.7, 17.4, .8), YB, .08, seg=1)
    for y in (-8, 8.5):
        box((0, y, 12.2), (29.4, .7, .8), YB, .08, seg=1)
    # the roof: stripes of tin, its ridge along the track
    n, E_, mid_ = 16, [(-9.0, 12.55), (-4.3, 13.95)], .2
    xs = between(-15, 15, n)
    for s in SIDES:
        yy = lambda v: v if s < 0 else .5 - v
        R = [[(x, yy(-9.15), 12.6) for x in xs], [(x, yy(-4.6), 13.75) for x in xs], [(x, .25, 14.75) for x in xs]]
        if s > 0:
            R = [r[::-1] for r in R]
        striped(R, (RT, CT) if s < 0 else (CT, RT), 30, TIMD, .2)
        pts = [(x, yy(-9.2), 12.62) for x in (xs if s < 0 else xs[::-1])]
        scallops(pts, 1.15, (RC_, CC_) if s < 0 else (CC_, RC_), (0, s, 0), 5)
        sweep([(x, yy(-9.22), 12.62) for x in (-15.05, 15.05)], .13, GOLDD, 5)
        if s < 0:
            lamps((-14.5, -9.3, 12.66), (14.5, -9.3, 12.66), 16, .34, (0, -1, .2))
        else:
            lamps((-14.5, 9.8, 12.66), (14.5, 9.8, 12.66), 16, .34, (0, 1, .2))
    box((0, .25, 14.8), (30.3, .55, .3), RTL, .08, seg=1)
    for s in SIDES:                                           # the open ends: a beam, a king post and a sun of boards
        X = s * 14.6
        with side(s * 14.55, .25, 0):
            o = [(-8.9, 12.5), (8.9, 12.5), (0, 14.62)]
            skin([([(x, 0, z) for x, z in o], FRONT)], CBD, 20)
            skin([([(x, .2, z) for x, z in o], -FRONT)], CBD, 20)
            n_ = 15
            def edge_(a):                                     # where a ray from the middle of the beam meets the roof
                c, k = cos(a), sin(a)
                t = 2.12 / (k + abs(c) * 2.12 / 8.9)
                return (-c * t, -.03, 12.5 + k * t)
            for i in range(0, n_, 2):
                a, b = pi * i / n_, pi * (i + 1) / n_
                plane([(0, -.03, 12.5), edge_(b), edge_(a)], RB, FRONT)
            lathe([(1.0, 0), (1.0, .16), (.8, .24), (0, .3)], GOLD, (0, 0, 12.5), (90, 0, 0), n=16, angle=40)
            for i in range(-3, 4):
                if i:
                    u = abs(i) / 3.5
                    lampq((i * 2.5, -.28, 14.66 - 2.12 * u * 7.0 / 8.9 * 1.27 + .0), .3, (0, -1, 0))
            bar((-9.3, -.1, 12.5), (0, -.1, 14.75), .36, RB, .36)
            bar((9.3, -.1, 12.5), (0, -.1, 14.75), .36, RB, .36)
        ballknob((s * 14.9, .25, 14.85), .3, GOLD, 8)
    for x in (-9, -1, 7):                                     # lamps that hang over the platform
        sweep([(x, -3.4, 13.8), (x, -3.4, 11.1)], .07, IOT, 4, caps=False)
        lathe([(1.0, 10.2), (.95, 10.32), (.45, 10.75), (.2, 11.15), (0, 11.2)], T_, (x, -3.4, 0), n=12, angle=50)
        lathe([(.9, 10.28), (.3, 10.7)], CL_, (x, -3.4, 0), n=12, inside=True)
        lathe([(0, 9.85), (.3, 10.0), (.34, 10.25), (.2, 10.6)], [CORE, LAMPM, LAMPM], (x, -3.4, 0), n=8, angle=80)
    for a, b in ((-13.4, -4.6), (-4.6, 4.4), (4.4, 13.4)):    # a railing behind the track
        for z in (1.7, 3.3):
            sweep([(a, 8.5, z), (b, 8.5, z)], .16, R_, 6, caps=False)
    for x in (-4.6, 4.4):
        box((x, 8.5, 1.75), (.5, .5, 3.5), RB, .07, seg=1)
    # the booth, somebody forgot to switch its light off
    with at((10.5, -5, 0)):
        box((0, 0, .3), (5.1, 4.1, .6), CO, .1, seg=1)
        box((0, 0, 2.5), (4.5, 3.5, 4.0), DECKD, 0, seg=1)
        for a, w in ((0, 4.5), (90, 3.5), (180, 4.5), (270, 3.5)):
            d = (3.5 if w == 4.5 else 4.5) / 2
            with at((0, 0, 0), (0, 0, a)):
                wallboards(-w / 2, w / 2, .6, 3.9, 5, (RB, CB, RB, CB, RB) if w == 4.5 else (CB, RB, CB, RB, CB), -d, .07)
                hole(w, 3.6, 4.4, w - 1.3, 2.5, 4.9, .25, -d + .05, .3, CB, CBL, 1, corners=True)
                if a == 180:
                    plane([(-w / 2, -d + .3, 4.6), (w / 2, -d + .3, 4.6), (w / 2, -d + .3, 7.6), (-w / 2, -d + .3, 7.6)], TBD, FRONT)
                else:
                    plane([(-w / 2 + .5, -d + .32, 4.8), (w / 2 - .5, -d + .32, 4.8), (w / 2 - .5, -d + .32, 7.5), (-w / 2 + .5, -d + .32, 7.5)], LAMPM, FRONT)
                    bar((0, -d + .25, 4.9), (0, -d + .25, 7.4), .16, CBD)
                    bar((-w / 2 + .6, -d + .25, 6.3), (w / 2 - .6, -d + .25, 6.3), .16, CBD)
                box((0, -d - .1, 4.35), (w + .4, .7 if a else 1.1, .24), TBL, .06, seg=1)
        for a in SIDES:
            for b in SIDES:
                box((a * 2.25, b * 1.75, 4.3), (.42, .42, 7.6), YB, .06, seg=1)
        R = [[(-2.9, -2.4, 7.95), (-.97, -2.4, 7.95), (.97, -2.4, 7.95), (2.9, -2.4, 7.95), (2.9, -.8, 7.95), (2.9, .8, 7.95), (2.9, 2.4, 7.95), (.97, 2.4, 7.95), (-.97, 2.4, 7.95), (-2.9, 2.4, 7.95), (-2.9, .8, 7.95), (-2.9, -.8, 7.95)]]
        R.append([(x * .14, y * .14, 9.35) for x, y, z in R[0]])
        grid(R, lambda i, j: (RT, CT)[j % 2], 20, True)
        ring_ = R[0] + R[0][:1]
        scallops(ring_, .62, (CC_, RC_), lambda c: (c.x, c.y, 0) if abs(c.x) > 2.8 or abs(c.y) > 2.3 else (c.x, c.y, 0), 3)
        face([(x, y, 7.9) for x, y, z in R[0]][::-1], TIMD)
        ballknob((0, 0, 9.3), .24, GOLD, 8)


MODELS = {"CoasterTrain": train, "CoasterTrack": track, "CoasterLink": link, "CoasterBeam": beam, "CoasterPost": post, "CoasterFrame": frame8, "CoasterSkirt": skirt, "LowArch": low_arch, "RideStation": station}
