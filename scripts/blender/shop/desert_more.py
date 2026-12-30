"""The rest of the desert: temple, cliffs, jeep, camp and small things, built after assets/previews/Concept_Desert_Models3.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from math import atan2, degrees

from desert_small import *

CARVED = "sandstoneD:carved"


def grass(x, y, h, n, spread=.9, m="straw:hay", fan=1.15):
    """A tuft of dry blades that fall outwards."""
    for i in range(n):
        a, out = i*137.5, ((i+.5)/n)**.6
        lean, tall = out*spread*fan*u(.8, 1.15), h*(1.02-.5*out*out)*u(.78, 1.1)
        r = .16*spread*out
        with at((x+r*cos(rad(a)), y+r*sin(rad(a)), -.05), (0, 0, a)):
            blade([(0, 0, 0), (lean*.26, 0, tall*.5), (lean*.66, 0, tall*.86), (lean*1.2, 0, tall*u(.84, 1.02))], [.026, .042, .032, .005], m if i % 4 else "dune:hay")


def glyph(x, y, z, way=1):
    """Signs that tell of office life in the old days: a chair, a mug, a phone, somebody at a desk."""
    k = rnd.randrange(6)
    rows = (((0, .3, .5, .12), (-.22, 0, .12, .6), (.2, -.15, .12, .4), (0, 0, .4, .12)),
            ((0, 0, .44, .5), (.32, .05, .16, .12), (.32, -.12, .16, .1), (0, .4, .1, .14)),
            ((0, .26, .7, .16), (-.28, .1, .16, .2), (.28, .1, .16, .2), (0, -.16, .5, .3)),
            ((-.2, .32, .2, .2), (-.2, 0, .14, .4), (.06, .06, .46, .1), (.28, -.14, .1, .36)),
            ((-.2, 0, .1, .7), (0, .3, .4, .1), (.2, 0, .1, .7), (0, -.05, .3, .1)),
            ((0, .3, .56, .1), (0, .08, .4, .1), (0, -.14, .56, .1), (0, -.34, .3, .1)))[k]
    for dx, dz, w, h in rows:
        box((x+dx, y, z+dz), (w, .16, h), CARVED, 0)


def lion(x, y):
    """Sits beside the door and has seen every inspection."""
    with at((x, y, 0)):
        hewn((0, 0, 1.5), (5, 5.2, 3), STONE, 260, 40, 2, .08, .97, chips=3, cracks=1)
        body = S.join(S.ball((0, .9, 5), (1.45, 1.75, 2.1), (14, 0, 0)), S.ball((0, -.35, 5.9), (1.3, 1.15, 1.6)), *[S.ball((s*1.15, 1.1, 4), (.85, 1.55, 1.15)) for s in sides2],
                      *[S.rod((s*.75, -1.05, 6), (s*.8, -1.35, 3.3), .56, .46) for s in sides2], *[S.ball((s*.8, -1.75, 3.25), (.52, .8, .36)) for s in sides2], *[S.ball((s*1.35, -.35, 3.2), (.42, .85, .32)) for s in sides2], k=.35)
        folds = lambda p: .13*np.sin(np.arctan2(p[:, 0], p[:, 2]-8.1)*13+p[:, 1]*1.6)
        mane = S.join(S.ball((0, -.3, 8), (1.85, 1.35, 1.95)), S.ball((0, -.5, 6.5), (1.4, 1.05, 1.5)), k=.6)
        shape = S.join(body, lambda p: mane(p)+folds(p), k=.25)
        face = S.join(S.ball((0, -1.35, 8.05), (1.12, .8, 1.15)), S.ball((0, -2, 7.7), (.62, .62, .46)), S.block((0, -2.05, 8.2), (.42, .9, .9), .18, (14, 0, 0)), *[S.block((s*.55, -1.98, 8.55), (.8, .4, .24), .1, (0, s*-10, 0)) for s in sides2],
                      *[S.ball((s*1.15, -.9, 9.35), (.42, .28, .44)) for s in sides2], k=.2)
        shape = S.cut(S.join(shape, face, k=.22), *[S.ball((s*.48, -2.12, 8.28), (.2, .2, .13)) for s in sides2], S.path([(-.42, -2.6, 7.42), (0, -2.75, 7.5), (.42, -2.6, 7.42)], .06, .02), k=.05)
        S.sculpt(S.rough(shape, .025, 1, 3), (-2.6, -3, 2.7), (2.6, 3, 10.3), STONE, 1800, 116)
        sweep(curve([(1.3, 2.2, 3.4), (2.1, 1.2, 3.2), (2.15, -.4, 3.25), (1.9, -1, 3.4)], 3), .2, STONE, 6)


def temple():
    """The second kind of safe house. Walls and door stay where the safe rooms have them."""
    wall = S.masonry(S.block((0, 2.6, 9), (38, 32.6, 20), .35), 5.6, 3.15, .2, .2, 4)
    foot = S.masonry(S.block((0, 2.6, .9), (40.4, 35, 3.6), .4), 6.4, 2.7, .16, .2, 2)
    corners = [S.masonry(S.block((s*17.6, y, 5.6), (5, 5, 12.6), .4), 3.4, 3.15, .18, .2, 6+s) for s in sides2 for y in (-12.4, 17.6)]
    porch = S.masonry(S.block((0, -13.8, 7.2), (14.6, 4.4, 15.6), .35), 4.6, 3.15, .16, .2, 9)
    top = S.join(S.block((0, 2.6, 17.5), (40.4, 35, 3), .3), S.block((0, 2.6, 19.7), (41.8, 36.4, 1.7), .35), S.block((0, -14.6, 15.4), (16.2, 5, 1.7), .3), k=.08)
    room, holes = S.block((0, 2.5, 6.6), (35.9, 30.6, 15.4), .3), [S.block((0, -14, 4.1), (5.7, 9, 9), .12), *[S.block((s*18, y, 12.4), (8, 1.5, 1.5), .15) for s in sides2 for y in (-6, 2, 10)]]
    house = S.cut(S.join(wall, foot, *corners, porch, top, k=.08), room, *holes, S.path([(-9, -14.4, 16), (-10.4, -14.6, 12.6), (-9.8, -14.6, 10), (-11.2, -14.6, 6.2)], .22, .05), S.path([(20.4, 4, 18), (20.2, 2.8, 13.8), (20.2, 4.2, 10), (20.4, 3.4, 7)], .22, .05),
                  S.boulder((-20.6, -15, 19.9), (4, 3.4, 3), 7, .1, .5), S.boulder((20.8, -14.8, 17), (2.8, 2.6, 4), 7, .1, .5), S.boulder((-19.8, -15, 3), (2.2, 2, 2.4), 7, .1, .5), k=.1)
    S.sculpt(S.rough(house, .05, 4, 2), (-21.4, -17.4, -.5), (21.4, 21.2, 20.9), STONE, 6700, 268)
    plank(0, 2.5, -.15, 37, 31.6, .5, "tan:concrete")
    # The broken crown: two rows that climb towards the middle, over the door
    for row, (z, reach, high) in enumerate(((20.4, 20, 2.6), (22.9, 9.4, 2.3), (25, 4.8, 1.6))):
        x = -reach
        while x < reach-1:
            w = u(3.2, 5.2)
            if rnd.random() < (.62 if row == 0 and abs(x+w/2) > 10 else 1):
                hewn((x+w/2, -14+row*.7, z+high/2), (w-.12, 4-row*.5, high*u(.86, 1.08)), STONE, 96, 30, 2, .09, .95, (0, 0, u(-3, 3)), 2, low=False)
            x += w
    for s in sides2:
        for y in (-8, -3, 2.4, 8, 13.4, 18):
            if rnd.random() < .7:
                hewn((s*19.3, y, 21.5), (3.4, u(3.6, 5), u(1.8, 2.7)), STONE, 76, 26, 2, .09, .95, (0, 0, u(-3, 3)), 1, low=False)
    # The writing on the wall
    for i in range(19):
        x = -18.2+i*2.02
        with at((x, -14.94, 17.5), (0, 0, 0), 1.5):
            glyph(0, 0, 0)
    for i in range(6):
        with at((-5+i*2, -17.12, 15.4), (0, 0, 0), .95):
            glyph(0, 0, 0)
    for s in sides2:
        for i in range(15):
            with at((s*20.24, -12.4+i*2.1, 17.5), (0, 0, s*90), 1.5):
                glyph(0, 0, 0)
    # A sun with a clock face on both sides of the door
    for s in sides2:
        for dx, dz, w, h in ((-3.1, 0, .7, 7.6), (3.1, 0, .7, 7.6), (0, 3.5, 6.9, .7), (0, -3.5, 6.9, .7)):
            plank(s*14.6+dx, -13.95, 9.7+dz, w, .7, h, CARVED, .1)
        with at((s*14.6, -13.7, 9.7), (90, 0, 0), 1):
            lathe([(0, .3), (1.2, .3), (1.25, .14), (1.55, .14), (1.55, .36), (1.8, .36), (1.8, 0)], CARVED, n=20)
            for i in range(12):
                with at(rot=(0, 0, i*30)):
                    plate([(-.26, 1.95), (.26, 1.95), (0, 3)], .26, CARVED, b=0)
            plank(0, .42, .36, .2, .95, .2, CARVED)
            plank(.34, 0, .36, .8, .2, .2, CARVED)
    # The door, and mint light around it
    for s in sides2:
        plank(s*4.5, -16.05, 5.4, 1.5, .8, 11, CARVED, .12)
        plank(s*3.35, -16.1, 4.9, .62, .6, 9.8, "g_mint", .12)
        with at((s*10.8, -18.4, 0), (0, 0, s*-7), 1.3):
            lion(0, 0)
        grass(s*15.6, -16.6, 3.4, 22, 1.4, "moss:hay")
        grass(s*6.6, -18.6, 2.2, 16, 1, "moss:hay")
        lantern(s*2.2, -3.4, 8.2, (s*2.2, -3.4, 14.2))
    plank(0, -16.05, 11.5, 10.5, .8, 1.5, CARVED, .12)
    plank(0, -16.1, 9.5, 7.32, .6, .62, "g_mint", .12)
    hewn((0, -18.4, .05), (10.4, 5, .5), STONE, 130, 40, 2, .06, .97, chips=3, low=False)
    pebbles(((-19.8, -18, 2.8), (18.4, -18.6, 2), (-6.4, -21.6, 1.3), (21, -15.4, 1.6), (6.6, -22, 1)), RED)
    drift([(-19.6, -16.4, 2.4), (20.6, 8, 2.8), (17, -17.6, 2)])
    # Inside: painted posts
    for s in sides2:
        for y in (-5, 9):
            lathe([(1.5, 0), (1.5, .8), (1.1, 1), (1, 6), (1.1, 11), (1.6, 12), (1.6, 14.2)], [STONE, STONE, STONE, STONE, "brick:plaster", STONE], (s*15.4, y, 0), n=12)


PALE = "sandstone:cliff"


def cliff(seed, plan):
    """Rock that broke into pillars of blocks, with pale layers right through it, standing in its own rubble."""
    rnd.seed(seed)
    layers = ((9.4, 11.2), (17.2, 18.4))                                     # the pale ones, the same in every pillar
    parts = []
    for i, (x, y, w, d, h) in enumerate(plan):
        joints, z = [v for pair in layers for v in pair]+[h-.7], u(1.6, 3.4)
        while z < h-1.8:
            if all(abs(z-v) > 1.5 for v in joints[:4]):
                joints.append(z)
            z += u(2.3, 3.6)
        pillar = S.boulder((x, y+(-1)**i*.55, h/2-1), (w*.94, d, h+2), 7, .3, .76, (0, 0, u(-14, 14)))
        parts.append(S.courses(pillar, joints, .24, .2, seed*9+i))
    shape = S.rough(S.join(*parts, k=.05), .1, 3, seed)
    lines = [((0, 0, z), (.012, .01, 1), m) for lo, hi in layers for z, m in ((lo, PALE), (hi, RED))]
    def cap(m):
        for x, y, w, d, h in plan:
            if abs(m[0]-x) < w*.56 and abs(m[1]-y) < d*.56 and h-.9 < m[2] < h+.8 and h > 9:
                return PALE
    lo, hi = min(p[0]-p[2]/2 for p in plan)-1, max(p[0]+p[2]/2 for p in plan)+1
    S.sculpt(shape, (lo, -9.6, -.6), (hi, 8, 28.4), RED, 5000, 236, lines, tone=cap)
    for i in range(17):                                                      # what has come down
        x, r = -22+i*2.75+u(-.9, .9), u(1, 2.1)*(1.5 if i % 4 == 1 else 1)
        hewn((x, -8.6-u(0, 2.6), r*.42), (r*1.6, r*1.35, r*1.4), RED if i % 5 else PALE, 74, 24, 4, .07, .86, (u(-7, 7), u(-7, 7), u(0, 90)), 1)
    sand = S.join(*[S.ball((x, -7, -1.4), (8, 5.4, r), (0, 0, u(-9, 9))) for x, r in ((-17, 3.4), (-5.6, 3), (6, 3.6), (17, 3.1))], k=1.2)
    S.sculpt(S.rough(sand, .12, 2.5, seed), (-25.4, -13, -.5), (25.4, 0, 3), SAND, 420, 100)
    for x in (-19, 5, 20.4):
        grass(x+u(-1, 1), -11.2, 1.7, 12, .9, "moss:hay")


def cliff_a():
    cliff(3, ((-20.4, 2, 6, 7, 11.2), (-15.4, 1.2, 7.4, 9, 19.6), (-9.4, .6, 7.6, 10.4, 25.2), (-3, 0, 7.8, 11.4, 27.4), (3.8, .4, 7.6, 11.4, 26.4), (10.2, .8, 7.4, 10.4, 25.8), (15.8, 1.4, 6.8, 8.6, 18), (20.4, 2.2, 5.6, 6.6, 12.4),
              (-13, -4.4, 6, 5, 10.4), (-6.6, -5.2, 6.4, 5, 12.4), (.2, -5.6, 6.2, 4.6, 8.2), (6.8, -5, 6.2, 5, 13), (12.8, -4.4, 5.6, 4.8, 8.6), (-18.4, -3.6, 5.4, 5, 6.4), (18, -3.4, 5.4, 5, 6.8), (-9.8, -7.4, 4.6, 3.4, 5), (3.6, -7.6, 4.8, 3.2, 5.4), (10, -7.2, 4.4, 3.4, 4.4)))


def cliff_b():
    cliff(8, ((-20.4, 1.6, 6.2, 7.6, 14.6), (-14.6, .6, 7.6, 10.4, 25.4), (-8, .8, 7.4, 10.4, 24.2), (-1.8, 1.4, 7.2, 9, 19.4), (4.2, 1, 7.2, 9.4, 22), (10.4, .4, 7.6, 11, 26.8), (16.4, 1, 7, 9.4, 21), (20.8, 2.2, 5.2, 6.6, 10.6),
              (-17.6, -4.4, 6, 5, 9), (-11.2, -5.2, 6.4, 5, 13), (-4.8, -4.4, 6.2, 5.2, 7.2), (1.4, -4.6, 6.2, 5, 9.2), (7.4, -5.4, 6.2, 5, 12.6), (13.6, -5, 6, 5, 10), (18.8, -3.6, 5, 5, 5.8), (-14.6, -7.4, 4.8, 3.4, 5.2), (-7.8, -7.4, 4.4, 3.4, 4.2), (10.6, -7.6, 4.8, 3.4, 5.4)))


BODY, TRIM, SEAT = "hullred:rustpaint", "stoneD:rust", "trunk:leather"


def car_wheel(x, y, z, turn=0):
    with at((x, y, z), (0, 90, turn)):
        lathe([(.66, -.5), (1.3, -.56), (1.5, -.34), (1.5, .34), (1.3, .56), (.66, .5)], tyre, n=20)
        for side in sides2:
            lathe([(0, .3), (.28, .42), (.56, .28), (.74, .44), (.84, .44)] if side > 0 else [(.84, -.44), (.74, -.44), (.56, -.28), (.28, -.42), (0, -.3)], ["brick:rust", "brick:rust", TRIM, TRIM], n=12)
        for i in range(24):
            with at(rot=(0, 0, i*15)):
                box((1.5, 0, (i % 2-.5)*.56), (.13, .2, .52), tyre, 0, (0, 0, 0))


def jeep():
    """Somebody drove out to look for the plane."""
    with at((0, 0, .15), (2.6, 4, 0)):
        # Tub, bonnet and the open sides
        box((0, 3.2, 1.55), (5.2, 7, .35), TRIM, .05, seg=1)
        for s in sides2:
            plate([(-.3, 1.2), (-.3, 3.1), (.5, 3.4), (1.2, 3.1), (1.5, 2.2), (3.4, 2.2), (3.9, 3.4), (6.7, 3.4), (6.7, 1.7), (6.2, 1.7), (5.7, 2.55), (4.4, 2.55), (3.8, 1.5), (3.4, 1.2)], .22, BODY, (s*2.6-.11, 0, 0), (90, 0, 90), .05, 1)
            sweep([(s*2.6, 3.9, 3.42), (s*2.6, 6.7, 3.42)], .13, TRIM, 6)
        box((0, 6.7, 2.6), (5.3, .24, 1.8), BODY, .06, seg=1)
        for i in range(3):
            box((0, 6.86, 2.1+i*.5), (4.2, .1, .14), TRIM, 0)
        loft([[(-w, y, 1.5), (-w, y, z-.35), (-w+.5, y, z), (w-.5, y, z), (w, y, z-.35), (w, y, 1.5)] for y, w, z in ((-5, 1.7, 3.15), (-3.4, 1.95, 3.42), (-.2, 2.4, 3.62))], BODY, 24)
        for s in sides2:
            box((s*1.2, -2.4, 3.42), (.16, 2.6, .1), TRIM, 0, (-3.5, 0, 0))
            # Wings over the front wheels
            plate([(-5.4, 2.1), (-5.2, 2.6), (-4.4, 2.75), (-2, 2.7), (-.6, 1.5), (-.3, 1.2), (-.6, 1.05), (-2.2, 2.4), (-4.4, 2.45), (-5.1, 2.3)], 1.5, BODY, (s*2.55-.75, 0, 0), (90, 0, 90), .06, 1)
        # Grille, lights and bumper
        box((0, -5.05, 2.3), (3.7, .3, 1.8), BODY, .12, seg=1)
        for i in range(7):
            box((-1.02+i*.34, -5.2, 2.25), (.15, .14, 1.25), "ink:metal", 0)
        for s in sides2:
            with at((s*1.5, -5.2, 2.65), (90, 0, 0)):
                lathe([(.44, 0), (.46, .16), (.38, .2), (0, .3)], ["chrome:metal", "chrome:metal", "cream:ceramic"], n=14)
        box((0, -5.75, 1.45), (6, .4, .7), TRIM, .08, seg=1)
        for s in sides2:
            box((s*1.3, -5.4, 1.45), (.4, .6, .4), TRIM, 0)
            torus((s*2.3, -6.02, 1.45), .26, .08, iron, (90, 0, 0), n=10, k=5)
        sweep([(-1.9, -.05, 3.5), (1.9, -.05, 3.5)], .12, TRIM, 6)
        # Windscreen, its glass broken
        with at((0, .1, 3.55), (-14, 0, 0)):
            for a, b in (((-2.35, 0, 0), (-2.35, 0, 2.3)), ((2.35, 0, 0), (2.35, 0, 2.3)), ((-2.35, 0, 2.3), (2.35, 0, 2.3)), ((-2.35, 0, .2), (2.35, 0, .2))):
                sweep([a, b], .17, BODY, 6)
        # Seats, wheel and lever
        for s in sides2:
            rbox((s*1.25, 2.2, 1.75), (1.9, 1.8, .6), SEAT, .3, .16, bseg=1)
            rbox((s*1.25, 3.05, 2.2), (1.8, .5, 2.2), SEAT, .24, .15, (-10, 0, 0), bseg=1)
        with at((-1.25, .95, 3.3), (62, 0, 0)):
            torus((0, 0, 0), .8, .1, "ink:rubber", n=18, k=6)
            for a in (90, 210, 330):
                sweep([(0, 0, -.1), (.75*cos(rad(a)), .75*sin(rad(a)), 0)], .06, iron, 5)
            cyl((0, 0, -.7), .1, 1.3, iron, b=0, n=6)
        sweep([(.1, 1.3, 1.7), (.2, 1.1, 2.8)], .06, iron, 5)
        ico((.2, 1.1, 2.85), .15, "ink:rubber", 1)
        # Cargo and the spare wheel
        trunk_box(-1, 5.2, 1.9, 2.4, 2, 1.7, "army:leather", 5)
        trunk_box(1.3, 5.1, 1.9, 2.2, 1.9, 1.9, "trunk:leather", -7)
        trunk_box(-.4, 5.2, 3.7, 2.6, 1.9, 1.3, "army:leather", -6)
        with at((1, 7.35, 3), (0, 0, 90)):
            car_wheel(0, 0, 0)
        for x, y, z, t in ((-2.75, -3.6, .95, 10), (2.75, -3.6, .95, 10), (-2.75, 5, .95, 0), (2.75, 5, .95, 0)):
            car_wheel(x, y, z, t)
    drift([(-2.8, 5.2, 2.2), (3, 4.4, 2), (2.8, -4.2, 2), (-3, -4.4, 1.9), (0, .4, 1.7), (0, -6.4, 1.3)])
    grass(3.9, -.6, 1.4, 12, .7)
    pebbles(((3.4, -5.6, 1), (-3.9, 1, .7)))


def tent():
    """Heavy cloth over three poles, with everything one needs to wait for a rescue."""
    H = {(-1, -1): 6.6, (1, -1): 6.2, (-1, 1): 6.8, (1, 1): 6.4}
    for (sx, sy), h in H.items():
        post(sx*6, sy*4.6, h+1.7, .42, (-sx*.05, 0))
        plank(sx*6.1, sy*4.6, h+.5, 1.7, .5, .5, wood, .06, (0, sx*6, 0))
        lashing(sx*6, sy*4.6, h+.5, .5)
        sweep([(sx*6.2, sy*4.8, h+.6), (sx*9.4, sy*5.8, .3)], .09, rope, 5)
        cyl((sx*9.5, sy*5.85, .35), .2, 1.3, dark, (0, sx*18, 0), .04, 7)
    post(1.6, .6, 7.1, .4)
    post(0, 4.4, 9.2, .42)
    sweep([(0, -4.7, 8.6), (0, 4.8, 8.5)], .22, wood, 7)
    def roof(u_, v):                 # u_ -1..1 from side to side, v 0..1 from front to back
        side = abs(u_)
        h = 8.75*(1-side)+(H[(-1 if u_ < 0 else 1, -1)]*(1-v)+H[(-1 if u_ < 0 else 1, 1)]*v+.2)*side
        return (u_*6.15, -5+10*v, h-1.5*side*(1-side)*2.1-.5*sin(pi*v)*(.4+side*.5)+.05*sin(u_*19+v*7))
    n, k = 24, 9
    def sheet(rows, tone):
        for side in (0, 1):
            for a, b, i in [(rows[i], rows[i+1], i) for i in range(len(rows)-1)]:
                bm = bmesh.new()
                for j in range(len(a)-1):
                    q = [a[j], a[j+1], b[j+1], b[j]]
                    f = bm.faces.new([bm.verts.new(v) for v in (q if side else q[::-1])])
                    f.normal_update()
                    for v in f.verts:
                        v.co += f.normal*.04
                bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.09)
                emit(bm, tone(i), 60)
    band = lambda i: "hullred:canvas" if "RRRcRcccRcRRRcRccccRcRRR"[i % 24] == "R" else "bone:canvas"
    sheet([[roof(-1+2*i/n, j/k) for j in range(k+1)] for i in range(n+1)], band)
    # The hanging edge over the opening
    sheet([[(x, y-.1-.12*t, z-t*(.75+.3*sin(i*1.9)**2)) for t in (0, .5, 1)] for i, (x, y, z) in enumerate(roof(-1+2*i/n, 0) for i in range(n+1))], band)
    for i in range(0, n+1, 2):
        x, y, z = roof(-1+2*i/n, 0)
        ico((x, y-.24, z-.95-.3*sin(i*1.9)**2), (.12, .12, .24), "hullred:cloth", 1)
    for s in sides2:                 # walls that are pegged down outside
        sheet([[(s*(6.15+t*1.5+.12*sin(j*2.1)*t), -5+10*j/k, roof(s, j/k)[2]*(1-t)) for t in (0, .33, .66, 1)] for j in range(k+1)][::s], band)
    sheet([[(x*(1+.05*t), 5+.8*t, z*(1-t)) for t in (0, .33, .66, 1)] for x, y, z in (roof(1-2*i/n, 1) for i in range(n+1))], band)
    # Carpet, cushions, boxes and a lantern
    for w, d, z, m in ((8, 8, .06, "hullred:cloth"), (7.4, 7.4, .1, "cream:cloth"), (7, 7, .13, "darkred:cloth"), (4.6, 4.6, .16, "hullred:cloth")):
        plank(.6, -1.6, z, w, d, .12, m, 0, (0, 0, 3))
    for i in range(4):
        for j in range(4):
            plank(-1.2+i*1.25, -3.4+j*1.25, .2, .62, .62, .1, "cream:cloth" if (i+j) % 2 else "trunk:cloth", 0, (0, 0, 48))
    for x, y, z, m, r in ((-3.7, 1.8, .2, "hullred:cloth", (0, 0, 20)), (-3.9, .2, .2, "cream:cloth", (0, 0, -30)), (-3.3, 2.6, 1, "hullred:cloth", (62, 0, 14))):
        rbox((x, y, z), (2, 1.9, .8), m, .5, .3, r, bseg=2)
    trunk_box(3.8, 2.6, 0, 2.4, 1.8, 1.7, "trunk:leather", 5)
    trunk_box(1.6, 3.2, 0, 2.2, 1.6, 1.4, "trunk:leather", -8)
    trunk_box(3.6, 2.7, 1.7, 1.9, 1.5, 1.2, "army:leather", -6)
    lantern(1.6, -.6, 6, (1.6, .5, 6.9))
    pebbles(((-7.4, -5.6, .8), (7, 5.8, 1)))
    grass(8, 1, 1.5, 12, .6)
    drift([(-6.8, 2, 1.4), (6.8, -3, 1.3)])


def chest(open_):
    """What every map promises."""
    W, D, H = 4.4, 2.8, 2
    for i in range(4):
        plank(0, 0, .28+i*.5, W, D, .48, (wood, dark, wood, "trunk:beam")[i], .06)
    for sx in sides2:
        for sy in sides2:
            box((sx*(W/2), sy*(D/2), 1.05), (.44, .44, 2.2), iron, .06, seg=1)
        box((sx*W/2, 0, 1.95), (.3, D+.1, .3), iron, .04, seg=1)
        torus((sx*(W/2+.2), 0, 1.2), .36, .09, iron, (0, 90, 0), n=12, k=5)
    for y in sides2:
        box((0, y*D/2, 1.95), (W+.1, .3, .3), iron, .04, seg=1)
        box((0, y*D/2, .2), (W+.1, .24, .3), iron, .04, seg=1)
    box((0, -D/2-.14, 1.5), (.9, .24, 1.1), "gunmetal:metal", .08, seg=1)
    cyl((0, -D/2-.28, 1.55), .2, .12, "ink:metal", (90, 0, 0), .02, 8)
    ring = [(D/2*cos(pi*i/8), D/2*.82*sin(pi*i/8)) for i in range(9)]
    with at((0, D/2, 2.1), (-104 if open_ else 0, 0, 0)):
        with at((0, -D/2, 0)):
            for i in range(8):
                (y0, z0), (y1, z1) = ring[i], ring[i+1]
                a = degrees(atan2(z1-z0, y1-y0))
                plank(0, (y0+y1)/2, (z0+z1)/2, W, ((y1-y0)**2+(z1-z0)**2)**.5+.04, .22, (wood, dark, "trunk:beam")[i % 3], .04, (a, 0, 0))
            for x in (-W/2, 0, W/2):
                sweep([(x, y*1.06, z*1.08) for y, z in ring], 1, iron, section=[(-.12, -.2), (.12, -.2), (.12, .2), (-.12, .2)], angle=30)
            for s in sides2:
                plate([(y*.97, z*.97) for y, z in ring], .16, dark, (s*W/2-.08, 0, 0), (90, 0, 90), 0)
    if open_:
        S.sculpt(S.rough(S.join(S.ball((-.5, 0, 1.5), (2, 1.3, .9)), S.ball((.9, .1, 1.5), (1.4, 1.2, .7)), k=.4), .06, .4, 3), (-2.1, -1.25, 1.5), (2.1, 1.25, 2.8), "brass:metal", 150, 36)
        for i in range(35):
            inside = i < 26
            x, y = (u(-1.9, 1.9), u(-1.1, 1)) if inside else (u(-2.6, 3), u(-3, -1.8))
            z = 2.42-abs(x)*.2-abs(y)*.16+u(0, .14) if inside else .1+u(0, .1)
            cyl((x, y, z), .25, .08, "gold:metal", (u(-30, 30), u(-30, 30), 0) if inside else (u(-12, 12), u(-12, 12), 0), 0, 7)
        with at((.7, -.1, 2.35), (8, 14, 0)):
            lathe([(.34, 0), (.36, .1), (.1, .2), (.1, .5), (.34, .72), (.46, 1.2), (.4, 1.2), (.28, .8), (0, .74)], "gold:metal", n=10)
    drift([(-1.6, -1.6, .8), (1.8, -1.5, .9)])
    pebbles(((2.9, -.8, .7), (-2.9, .4, .5)))


def drums():
    def drum(m):
        lathe([(0, 0), (1.35, 0), (1.42, .1), (1.42, .3), (1.34, .36), (1.34, 1.35), (1.44, 1.45), (1.34, 1.55), (1.34, 2.75), (1.44, 2.85), (1.34, 2.95), (1.34, 3.95), (1.42, 4), (1.42, 4.2), (1.3, 4.25), (1.26, 4.12), (0, 4.12)], m, n=18)
        cyl((.6, .3, 4.2), .22, .16, iron, b=.03, n=8)
        cyl((-.7, -.2, 4.17), .14, .1, iron, b=.02, n=7)
    with at((-1.8, .2, 0), (0, 0, 30)):
        drum([BODY, BODY, BODY, BODY, BODY, BODY, BODY, "cream:rustpaint", "cream:rustpaint", "cream:rustpaint", BODY, BODY, BODY, BODY, BODY, BODY])
    with at((1, 1.4, 0)):
        drum(BODY)
    with at((1.5, -1.2, 1.4), (90, 0, 64)):
        with at((0, 0, -1.6)):
            drum(BODY)
    for x, y, a in ((-.7, -1.9, 8), (.5, -3, -14)):
        with at((x, y, 0), (0, 0, a)):
            box((0, 0, 1), (1.5, .72, 2), "army:rustpaint", .16, seg=1)
            for s in sides2:
                sweep([(-.6, s*.39, .3), (.6, s*.39, 1.7)], .06, "army:rustpaint", 4)
                sweep([(.6, s*.39, .3), (-.6, s*.39, 1.7)], .06, "army:rustpaint", 4)
            for y2 in (-.2, 0, .2):
                sweep([(-.45, y2, 2), (-.4, y2, 2.3), (.2, y2, 2.3), (.25, y2, 2)], .06, "army:rustpaint", 5)
            cyl((.55, 0, 2.15), .2, .34, iron, (0, 24, 0), .04, 8)
    pebbles(((-2.6, -1.8, .7), (3, .6, .8)))
    drift([(-1, 1.6, 1.2), (2.4, -2, .9)])


def cow_skull():
    """Everybody who ignored the sign."""
    beam = S.cut(S.block((0, .4, 2.8), (1, .85, 6.8), .1, (0, 0, 3)), S.boulder((.3, .3, 6.3), (.7, 1.4, .8), 5, .05, .5), S.path([(.1, -.1, 6), (.2, -.1, 4.8), (.1, -.1, 3), (.2, -.1, 1)], .06, .02), S.path([(-.25, -.1, 2.6), (-.2, -.1, 1.4), (-.3, -.1, .4)], .06, .02), k=.05)
    S.sculpt(S.rough(beam, .05, .6, 2), (-.75, -.3, -.4), (.75, 1.1, 6.4), "trunk:beam", 210, 74)
    bar = S.cut(S.block((0, .1, 4.5), (4.4, .55, .95), .08, (0, -5, 0)), S.boulder((2.2, .1, 4.9), (.8, 1, .5), 5, .05, .5), S.boulder((-2.2, .1, 4.1), (.7, 1, .5), 5, .05, .5), S.path([(-2, -.18, 4.6), (-1.2, -.18, 4.5)], .05, .02), S.path([(2, -.18, 4.3), (1.3, -.18, 4.4)], .05, .02), k=.05)
    S.sculpt(S.rough(bar, .05, .6, 4), (-2.4, -.4, 3.7), (2.4, .6, 5.3), "trunk:beam", 240, 64)
    eyes = [(s*.6, -1.08, 4.2) for s in sides2]
    head = S.join(S.ball((0, -.62, 4.72), (.86, .6, .62)), S.rod((0, -.72, 4.4), (0, -.86, 3.1), .56, .33), S.ball((0, -.9, 2.75), (.4, .3, .5)), *[S.ball((s*.62, -.66, 4.2), (.42, .4, .46)) for s in sides2], *[S.rod((s*.62, -.7, 4), (s*.4, -.72, 3.2), .2, .1) for s in sides2],
                  *[S.path([(s*.3, -1.16, 4.62), (s*.72, -1.06, 4.7), (s*.98, -.8, 4.45)], .12, .05) for s in sides2], k=.16)
    head = S.cut(head, *[S.ball(e, (.29, .5, .31)) for e in eyes], *[S.ball((s*.15, -1.2, 2.95), (.1, .26, .36), (0, 0, s*8)) for s in sides2], S.path([(0, -1.3, 4.95), (.08, -1.32, 4.5), (-.03, -1.3, 4), (.04, -1.2, 3.5)], .05, .02), S.path([(-.2, -1.3, 4.9), (-.3, -1.3, 4.6)], .045, .02),
                 *[S.block((s*.13, -1.2, 2.3), (.05, .5, .3), .01) for s in sides2], k=.05)
    dark_ = lambda m: "trunkD:bone" if any(((m-np.array([e[0], -1, e[2]]))/np.array([.31, .42, .33])) @ ((m-np.array([e[0], -1, e[2]]))/np.array([.31, .42, .33])) < 1 and m[1] > -1.04 for e in eyes) or abs(abs(m[0])-.15) < .1 and 2.65 < m[2] < 3.28 and m[1] > -1.14 and m[1] < -.8 else None
    S.sculpt(S.rough(head, .015, .8, 3), (-1.15, -1.5, 2.1), (1.15, .1, 5.5), BONE, 860, 118, tone=dark_)
    for s in sides2:
        pts = curve([(s*.6, -.55, 4.95), (s*1.4, -.6, 4.95), (s*2.2, -.7, 5.5), (s*2.2, -.75, 6.7)], 5)
        S.sculpt(S.limb(pts, np.interp(np.linspace(0, 1, len(pts)), [0, .5, 1], [.34, .26, .04])), (min(0, s*2.7), -1.2, 4.3), (max(0, s*2.7), -.1, 7), "trunk:bone", 240, 60, tone=lambda m: "trunkD:bone" if m[2] > 5.8 else None)
        for k in range(3):
            torus((s*(1.02+k*.15), -.3, 4.78), .5, .08, rope, (0, 90, 0), n=8, k=4)
    grass(-1, .2, 2, 12, 1)
    grass(1, .3, 1.8, 10, 1)
    pebbles(((-.1, -.9, .8), (.9, -.8, .45), (-1.1, -.8, .4)))


def tumbleweed():
    """A ball of dry twigs."""
    R, up = 1.55, Vector((0, 0, 1.5))
    some = lambda: Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 1)))
    for i in range(58):
        a = some().normalized()
        b = a.cross(some()).normalized()
        start, long, r, side = u(0, 6.28), u(1.5, 2.7), R*(u(.84, 1.02) if i % 4 else u(.4, .7)), a.cross(b)
        pts = [tuple(up+(a*cos(t)+b*sin(t)+side*.13*sin(j*1.7+i))*r*(1+.05*sin(j*2.1+i))) for j, t in ((j, start+long*j/6) for j in range(7))]
        thick, m = u(.036, .066), ("straw:hay", "dune:hay", "straw:hay")[i % 3]
        sweep(pts, [thick, thick, thick, thick, thick*.85, thick*.6, thick*.2], m, 3)
        for q in (3, 5) if i % 3 == 0 else (4,):
            tip = Vector(pts[q])
            sweep([tuple(tip), tuple(up+(tip-up)*1.13+side*u(-.3, .3))], [thick*.7, .01], m, 3)


def pots():
    """Five jars, one of them has had enough."""
    def jar(x, y, r, h, m, light, teeth=0, handles=0, wide=.5):
        with at((x, y, 0)):
            rows = [(r*.55, 0), (r*.62, h*.04), (r*.86, h*.24), (r, h*.46), (r*.98, h*.56), (r*.86, h*.72), (r*wide, h*.86), (r*wide*.92, h*.92), (r*wide*1.25, h), (r*wide*1.05, h), (r*wide*.8, h*.88), (0, h*.84)]
            lathe(rows, [m if not light else light, light or m, light or m, m, m, m, m, m, m, "woodD:adobe", "woodD:adobe"], n=15)
            for z, q in ((.44, 1.004), (.6, .982)):
                lathe([(r*q-.03, h*(z-.018)), (r*q+.03, h*(z-.016)), (r*q+.03, h*(z+.016)), (r*q-.03, h*(z+.018))], "cream:adobe", n=16)
            for i in range(teeth):
                with at((0, 0, h*.52), (0, 0, i*360/teeth)):
                    plate([(-r*.24, -h*.05), (r*.24, -h*.05), (0, h*.06)], .06, "cream:adobe", (0, -r*.995, 0), (90, 0, 0), 0)
            for i in range(handles):
                with at(rot=(0, 0, i*180)):
                    sweep(curve([(r*wide*1.05, 0, h*.93), (r*wide*1.9, 0, h*.94), (r*1.02, 0, h*.78), (r*.88, 0, h*.68)], 3), .11, m, 6)
    jar(-1.8, .5, 1.25, 3.7, "brick:adobe", "sandstone:adobe", 10, 2)
    jar(.9, .9, 1.35, 2.7, "charcoal:adobe", None, 11, 0, .62)
    jar(-.2, -.7, .95, 2.2, "brick:adobe", None, 0, 0)
    jar(2.5, .1, .72, 1.9, "tan:adobe", None, 0, 1, .42)
    # The broken one lies on its side
    half = S.cut(S.ball((1.45, -1.25, .74), (.82, .8, .78)), S.ball((1.45, -1.3, .8), (.7, .7, .66)), S.boulder((1.1, -2, 1.1), (1.3, 1.3, 1.2), 6, .04, .5), k=.03)
    S.sculpt(half, (.5, -2.2, -.1), (2.4, -.3, 1.7), "brick:adobe", 240, 60, tone=lambda m: "woodD:adobe" if np.linalg.norm((m-np.array([1.45, -1.3, .8]))/np.array([.7, .7, .66])) < 1.03 else None)
    for x, y, a in ((.6, -2, 20), (2.5, -1.4, 70), (1.7, -2.3, 130)):
        plate([(-.3, -.16), (.24, -.24), (.32, .1), (-.1, .26)], .09, "brick:adobe", (x, y, .02), (6, -8, a), 0)
    pebbles(((-2.9, -.7, .5), (3.2, -.8, .4)))


def dry_grass():
    grass(0, 0, 2.5, 74, 1.7)
    pebbles(((-1.6, -.9, .42), (1.7, -.7, .5), (.3, -1.7, .3), (1.1, -1.5, .22)))


def few_pebbles():
    for i in range(7):
        a, r = i*2.4, u(.3, 1.4)
        q = u(.22, .62)
        hewn((r*cos(a), r*sin(a), q*.3), (q*1.4, q*1.2, q), RED if i % 3 else STONE, 30, 14, 5, .06, .7, (u(-9, 9), u(-9, 9), u(0, 90)), 0)


MORE = {"DesertTemple": temple, "MesaEdgeA": cliff_a, "MesaEdgeB": cliff_b, "Jeep": jeep, "DesertTent": tent, "TreasureChest": lambda: chest(False), "TreasureChestOpen": lambda: chest(True),
        "OilDrums": drums, "CowSkullPost": cow_skull, "Tumbleweed": tumbleweed, "ClayPots": pots, "DryGrass": dry_grass, "Pebbles": few_pebbles}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(MORE)
