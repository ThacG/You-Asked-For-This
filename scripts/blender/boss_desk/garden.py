"""Plaza gardens beside the pool, potted plaza trees and the small pieces the launch effect throws around."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from places import canopy, grass, lantern, leaves


def flower(x, y, z, m, s=1.0):
    cyl((x, y, z + .45 * s), .07, .9 * s, "leafA", n=5, b=0)
    for k in range(5):
        ball((x + .3 * s * cos(1.257 * k), y + .3 * s * sin(1.257 * k), z + .95 * s), (.24 * s, .24 * s, .12), m, n=6)
    ball((x, y, z + 1.0 * s), .17 * s, "gold", n=6)


def shroom(x, y, z, s, m="red"):
    lathe([(0, 0), (.34, 0), (.22, .5), (.26, 1.1), (0, 1.1)], "paper", (x, y, z), n=9, scale=s)
    lathe([(0, 1.02), (.8, 1.0), (.86, 1.12), (.62, 1.5), (.25, 1.7), (0, 1.72)], m, (x, y, z), n=12, scale=s)
    for k in range(4):
        a = 1.7 * k
        ball((x + .52 * s * cos(a), y + .52 * s * sin(a), z + 1.5 * s), (.13 * s, .13 * s, .08 * s), "white", n=6)


def bed():
    """Curved garden drawn around the mug's centre: radius 26 to 31.6, 44 degrees wide, facing -Y."""
    r0, r1, a0, a1, n = 26, 31.6, -112, -68, 14
    line = arcpts(r1, a0, a1, n) + arcpts(r0, a1, a0, n)
    mid = lambda a, r=28.8: (r * cos(rad(a)), r * sin(rad(a)))
    plate(arcpts(r1 + .55, a0 - 1.4, a1 + 1.4, n) + arcpts(r0 - .55, a1 + 1.4, a0 - 1.4, n), 1.3, "white", b=.3, seg=3)
    sector(r1 + .5, r1 + .66, a0 - 1, a1 + 1, .16, "g_cyan", .5, 0, n), sector(r0 - .66, r0 - .5, a0 - 1, a1 + 1, .16, "g_cyan", .5, 0, n)
    plate(line, .16, "soil", (0, 0, 1.24), b=0)
    for a, r, s, h, m in ((-104, 28.6, 3.0, 1.0, "moss"), (-90, 29.2, 3.6, 1.3, "leafB"), (-77, 28.5, 3.0, .9, "moss")):
        ico((*mid(a, r), 1.3), (s * 1.1, s * .8, h), m, 3, .2, .8, (0, 0, a + 90), seed=int(-a))
    # crooked little tree
    x, y = mid(-91, 29.1)
    stem = curve([(x, y, 1.6), (x + .5, y - .2, 4), (x - .5, y + .4, 6.4), (x + .2, y, 9)], 4)
    sweep(stem, [1.0 * (1 - .65 * i / (len(stem) - 1)) for i in range(len(stem))], "bark", 9, angle=70)
    for c, r, h, k, t in (((x + .3, y, 10.2), 3.6, 2.2, 190, 1), ((x - 2.6, y + .5, 8.2), 2.4, 1.5, 100, 0), ((x + 2.9, y - .3, 8.6), 2.2, 1.4, 90, 0)):
        canopy(c, r, h, k, t)
    sweep([(x - .3, y + .3, 6.2), (x - 2.2, y + .5, 7.8)], [.5, .2], "bark", 6), sweep([(x, y, 6.8), (x + 2.6, y - .3, 8.2)], [.45, .18], "bark", 6)
    lantern((x - 3.4, y - .2, 7.6), 1.2, 1.0), lantern((x + 3.6, y - .4, 7.9), 1.1, 1.3)
    for a, r, s in ((-109, 27.2, 1.25), (-107, 30.4, .9), (-98, 26.9, .8), (-83, 30.7, 1.1), (-72, 27.3, 1.2), (-71, 30.6, .8)):
        ico((*mid(a, r), 1.45), (s * 1.2, s, s * .85), "stone" if s > 1 else "stoneD", 1, .34, 1, flat=True, seed=int(r * 7))
    for a, r in ((-101, 30.6), (-86, 26.8), (-79, 30.4), (-106, 28.4), (-75, 28.8)):
        grass((*mid(a, r), 1.5), 5, 1.0, (.7, 1.5))
    for k, (a, r) in enumerate(((-99, 27.8), (-96.5, 27.2), (-81, 27.6), (-79, 26.9), (-110, 29.2), (-69.5, 29.0), (-103, 26.8))):
        flower(*mid(a, r), 1.5, ("pink", "noteY", "white", "noteB")[k % 4], 1.15)
    for a, r, s, m in ((-94, 30.8, 1.1, "red"), (-92.4, 31.0, .7, "red"), (-74, 30.0, 1.0, "teal"), (-104.5, 30.9, .8, "teal")):
        shroom(*mid(a, r), 1.4, s, m)
    return dict(ground=0, reach=4)


def tree():
    """Bonsai in an espresso cup, 13 tall."""
    lathe([(0, .5), (2.4, .5), (2.7, 0), (3.1, 0), (3.2, .5), (3.7, 1.8), (4.0, 3.6), (4.05, 3.85), (3.8, 3.95), (3.55, 3.7), (3.5, 3.2)], "glazeL", n=36)
    tube((0, 0, 1.0), 3.32, 3.6, .22, "g_cyan", b=0, n=36), lathe([(0, 3.3), (3.55, 3.25)], "soil", n=30)
    sweep(curve([(3.6, 0, 3.1), (5.0, 0, 3.0), (5.1, 0, 1.7), (3.5, 0, 1.3)], 5), .42, "glazeL", 9)
    ico((0, 0, 3.3), (2.8, 2.6, .7), "moss", 2, .2, .8, seed=4)
    stem = curve([(-.5, .1, 3.4), (-.9, 0, 5.4), (.8, .3, 7.2), (.2, .2, 9.6)], 5)
    sweep(stem, [1.05 * (1 - .6 * i / (len(stem) - 1)) for i in range(len(stem))], "bark", 10, angle=70)
    sweep([(-.3, .1, 6.2), (-2.6, -.2, 8.0)], [.5, .2], "bark", 6), sweep([(.7, .3, 7.4), (3.0, .6, 8.8)], [.5, .2], "bark", 6)
    for c, r, h, k, t in (((.2, .2, 11), 3.6, 2.3, 200, 1), ((-3.2, -.3, 8.6), 2.6, 1.6, 120, 0), ((3.3, .7, 9.4), 2.5, 1.6, 120, 0)):
        canopy(c, r, h, k, t)
    lantern((-3.8, -1.2, 7.8), 1.25, .9), lantern((3.6, -1.0, 8.4), 1.1, 1.2)
    flower(1.9, -1.4, 3.6, "pink"), flower(-1.6, -1.9, 3.5, "noteY"), grass((0, -1.2, 3.8), 6, 1.6, (.5, 1.0))
    return dict(ground=0, reach=3)


def screen_stand():
    """Notice screen on a chunky post for the shop and workshop, 8 tall. The Studio screen is 9.5 x 5.1 at (0, -.72, 7.4)."""
    rbox((0, 0, 0), (5, 3.4, .5), "charcoal", 1, .16), rbox((0, .1, .4), (1.5, 1.2, 4.2), "white", .45, .1), box((0, -.52, 1.0), (.3, .1, 2.8), "g_warm", 0)
    with at((0, 0, 7.4)):
        with at((0, .65, 0), UPRIGHT):
            emit(rbox_bm((11, 6.6, 1.1), 1.2, .3, 6, 3), "white")
        with at((0, -.4, 0), UPRIGHT):
            emit(rbox_bm((10.5, 6.1, .2), 1.0, .06, 6, 1), "g_warm")
        with at((0, -.55, 0), UPRIGHT):
            emit(rbox_bm((10.1, 5.7, .16), .8, .05, 6, 1), "ink")
        for s in (-1, 1):
            rbox((s * 5.75, .1, -1.3), (.7, 1.5, 2.6), "charcoal", .25, .15)
    return dict(ground=0)


# --- pieces thrown by the launch effect ---------------------------------------------------------------

def staple():
    sweep(soft([(-1.5, 0, -1.3), (-1.5, 0, .7), (1.5, 0, .7), (1.5, 0, -1.3)], .3, 3), 1, "chrome", section=[(-.24, -.16), (.24, -.16), (.24, .16), (-.24, .16)], angle=30)
    return dict(ground=None)


def sandwich():
    tri = soft([(-1.9, -1.2), (1.9, -1.2), (0, 1.9)], .35, 3, True)
    for z, h, k, m in ((-.75, .5, 1, "crust"), (-.28, .16, 1.12, "lettuce"), (-.12, .2, 1.02, "tomato"), (.08, .16, 1.08, "cheese"), (.24, .5, 1, "crust")):
        plate([(x * k, y * k) for x, y in tri], h, m, (0, 0, z), b=.08 if m == "crust" else .03)
    for z in (-.78, .72):
        plate([(x * .84, y * .84 - .02) for x, y in tri], .06, "paper", (0, 0, z), b=0)
    return dict(ground=None)


def bell():
    lathe([(1.5, 0), (1.58, .1), (1.5, .5), (1.2, 1.1), (.6, 1.5), (0, 1.6)], "brass", n=20), lathe([(0, .3), (1.45, .02)], "copper", n=20, inside=True), ball((0, 0, 1.7), .28, "chrome", n=8), ball((0, 0, -.1), .34, "charcoal", n=8)
    return dict(ground=None)


def roll():
    with at((0, 0, 0), (0, 90, 0)):
        tube((0, 0, -.6), .95, 1.6, 1.2, "paper", b=.06, n=24), tube((0, 0, -.63), 1.3, 1.36, 1.26, "crust", b=0, n=24), tube((0, 0, -.66), .8, 1.0, 1.32, "green", b=.04, n=20)
    return dict(ground=None)


def snowman():
    ball((0, 0, .1), (1.2, 1.2, 1.1), "snow", n=16), ball((0, 0, 1.6), (.9, .9, .85), "snow", n=14), lathe([(0, 0), (.16, 0), (0, .8)], "orange", (0, -.8, 1.65), (90, 0, 0), n=8)
    for s in (-1, 1):
        ball((s * .3, -.78, 1.9), .11, "ink", n=6), sweep([(s * .9, 0, .5), (s * 1.9, -.1, 1.3)], .09, "bark", 5)
    tube((0, 0, .98), .5, .78, .28, "red", b=.08, n=14), lathe([(0, 0), (.9, 0), (.9, .12), (.55, .14), (.52, .9), (0, .9)], "charcoal", (0, .05, 2.25), (-8, 0, 0), n=14)
    return dict(ground=None)


MODELS = {"GardenBed": bed, "PlazaTree": tree, "Notice": screen_stand, "FxStaple": staple, "FxSandwich": sandwich, "FxBell": bell, "FxRoll": roll, "FxSnowman": snowman}
if __name__ == "__main__":
    run(MODELS)
