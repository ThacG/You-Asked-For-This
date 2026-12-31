"""Staff rooms and clutter. Cabinets are 5 by 5 by 8, desks 9 by 5 by 3.4 plus what stands on them, clutter is as big as it is.

Everything faces -Y and stands on z = 0. Uses the Boss's Desk kit: 1 unit is 1 stud, Z up.
"""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk")]
from kit import *  # noqa: F403
from stock import *  # noqa: F403

UP = (90, 0, 0)


# --- cabinets ----------------------------------------------------------------------------------------

def lockers():
    for i in range(3):
        x, c = -1.66 + i * 1.66, ("teal", "teal", "blue")[i]
        box((x, .1, 4.1), (1.62, 4.7, 7.8), "stoneD", 0), box((x, -2.32, 4.1), (1.5, .16, 7.5), c, .04, seg=1)
        for k in range(4):
            box((x, -2.43, 6.8 - k * .24), (.9, .06, .1), "ink", 0)
        box((x + .5, -2.5, 4.3), (.16, .16, .7), "chrome", 0), box((x, -2.43, 5.6), (.8, .05, .36), "paper", 0)
    box((0, 0, .15), (5, 4.6, .3), "ink", 0), box((0, 0, 8.05), (5, 5, .14), "gunmetal", 0)
    box((-1.6, -2.44, 3.4), (.7, .04, .7), "noteY", 0, (0, 8, 0)), box((-.8, .3, 8.5), (2.2, 2.4, .9), "tan", 0, (0, 0, 14)), box((1.7, -2.46, 2.6), (.7, .04, .9), "pink", 0, (0, -7, 0))


def switchgear():
    box((0, 0, 4), (5, 4.6, 8), "gunmetal", .1, seg=1), box((0, -2.34, 4), (4.6, .1, 7.5), "stone", 0)
    for i in range(4):
        for j in range(3):
            box((-1.6 + i * 1.06, -2.44, 5.1 + j * .82), (.8, .1, .62), "ink", 0), box((-1.6 + i * 1.06, -2.56, 5.1 + j * .82 + (.1 if (i + j) % 3 else -.1)), (.22, .18, .26), "red" if (i * j) % 3 == 2 else "white", 0)
    for i in range(3):
        cyl((-1.4 + i * 1.4, -2.42, 3.7), .5, .12, "ceramic", UP, 0, 12), box((-1.4 + i * 1.4, -2.52, 3.8), (.05, .04, .5), "red", 0, (0, -40 + i * 45, 0))
    for i, m in enumerate(("g_red", "g_mint", "g_yellow", "g_red")):
        cyl((-1.5 + i, -2.42, 2.7), .2, .14, m, UP, 0, 8)
    plate([(-.75, -.6), (.75, -.6), (0, .75)], .06, "yellow", (0, -2.4, 1.5), UP, b=0), plate([(-.12, -.36), (.14, 0), (0, 0), (.12, .36), (-.14, .03), (0, .03)], .05, "ink", (0, -2.46, 1.42), UP, b=0)
    for i, m in enumerate(("rubber", "darkred", "rubber", "yellow")):
        sweep(soft([(-1.5 + i, 0, 8), (-1.5 + i, 0, 11), (-1.5 + i, 2.4, 12), (-1.5 + i, 2.4, 16)], .8, 2), .24, m, 5)


def server_rack():
    box((0, 0, 4), (4.6, 4.8, 8), "ink", .08, seg=1)
    for k in range(8):
        z = .9 + k * .88
        box((0, -2.44, z), (4, .1, .74), "charcoal" if k % 2 else "gunmetal", 0)
        for j in range(5):
            box((-1.5 + j * .35, -2.52, z), (.18, .06, .18), rnd.choice(("g_mint", "g_mint", "g_cyan", "g_red")), 0)
        box((1.1, -2.52, z), (1.2, .06, .4), "ink", 0)
    for s in (-1, 1):
        box((s * 2.3, -2.5, 4), (.2, .2, 7.8), "steel", 0)


def filing():
    for x in (-1.28, 1.28):
        box((x, .1, 2.8), (2.4, 4.4, 5.6), "stone", .05, seg=1)
        for k in range(4):
            out_ = 1.1 if (x < 0 and k == 2) else 0
            box((x, -2.2 - out_ / 2, .8 + k * 1.34), (2.2, .2 + out_, 1.22), "steel", 0), box((x, -2.36 - out_, .95 + k * 1.34), (.8, .16, .16), "ink", 0), box((x, -2.32 - out_, 1.3 + k * 1.34), (.7, .05, .26), "paper", 0)
    for i in range(4):
        box((-1.9 + i * .3, -2.4, 4.2), (.05, .5, .7), "noteY", 0, (0, 8, 0))
    box((-1, 0, 6.2), (2, 3, 1.1), "tan", 0, (0, 0, 9)), cyl((1.4, -.6, 6.2), .55, 1.1, "brass", b=0, n=10), ball((1.4, -.6, 7.2), (.75, .75, .7), "leafA", n=8)


def safe():
    box((0, 0, 2.6), (4.6, 4.4, 5.2), "charcoal", .2, seg=1), box((0, -2.24, 2.6), (3.8, .2, 4.4), "gunmetal", .06, seg=1)
    cyl((.2, -2.44, 3), .75, .3, "chrome", UP, .05, 14), cyl((.2, -2.65, 3), .3, .2, "ink", UP, 0, 10)
    for a in range(4):
        with at((-1.1, -2.6, 2.2), (0, a * 90 + 20, 0)):
            box((0, 0, .45), (.14, .14, .9), "brass", 0)
    box((0, -.2, 6), (3.2, 2, 1.4), "green", 0), box((0, -1.22, 6), (3.3, .06, .4), "cream", 0), box((.9, .2, 7), (1.6, 1.4, .5), "green", 0, (0, 0, 22))
    text("NOT THE SAFE", (0, -2.36, 4.5), .4, "yellow", depth=.02)


def vending():
    box((0, 0, 4), (5, 4.6, 8), "red", .14, seg=1), box((-.6, -2.34, 4.6), (3.4, .1, 5.6), "ink", 0), box((-.6, -2.2, 4.6), (3.2, .1, 5.4), "g_cyan", 0)
    for k in range(4):
        box((-.6, -2.42, 2.5 + k * 1.3), (3.3, .2, .1), "steel", 0)
        for j in range(5):
            c = rnd.choice(("yellow", "green", "orange", "violet", "pink"))
            box((-1.85 + j * .62, -2.46, 3 + k * 1.3), (.42, .16, .82), c, 0)
    box((1.8, -2.36, 5), (.9, .1, 2.6), "charcoal", 0), box((1.8, -2.43, 5.8), (.7, .06, .5), "g_mint", 0)
    for k in range(6):
        box((1.6 + k % 2 * .4, -2.44, 4.9 - k // 2 * .36), (.28, .06, .24), "cream", 0)
    box((-.6, -2.4, 1), (3.2, .14, .9), "ink", 0), box((0, -2.36, 7.6), (4.4, .1, .5), "g_warm", 0), box((1.8, -2.43, 3.4), (.5, .08, .1), "chrome", 0)


def staff_fridge():
    box((0, .1, 3.7), (4.4, 4.2, 7.2), "white", .2, seg=1), box((0, -2.08, 5.6), (4.2, .2, 3), "ceramic", .08, seg=1), box((0, -2.08, 2.2), (4.2, .2, 3.5), "ceramic", .08, seg=1)
    for z in (5.2, 3):
        box((-1.7, -2.34, z), (.2, .24, 1.2), "chrome", 0)
    for i in range(6):
        box((rnd.uniform(-.9, 1.6), -2.21, rnd.uniform(1.4, 6.6)), (.6, .04, .6), rnd.choice(("noteY", "noteP", "noteB")), 0, (0, rnd.uniform(-20, 20), 0))
    text("STEVE'S. DON'T.", (.2, -2.22, 6.3), .34, "red", depth=.02), box((.4, .2, 7.8), (2.6, 2.4, 1), "steel", .06, seg=1), box((.2, -1.04, 7.8), (1.6, .06, .7), "ink", 0)


def cubicle():
    for s in (-1, 1):
        box((s * 2.4, 0, 4), (.16, 5, 6.6), "noteB", 0)
    box((0, 2.42, 4), (4.9, .1, 7.6), "ceramic", 0)
    with at((-2.2, -2.4, 0), (0, 0, 24)):
        box((2.1, 0, 4), (4.2, .16, 6.4), "blue", 0), box((3.9, -.14, 4), (.3, .14, .3), "chrome", 0), box((2.1, -.1, 5.4), (1, .04, 1), "cream", 0)
    rbox((0, 1, 0), (1.5, 2, 1.5), "ceramic", .6, .1, seg=2, bseg=1), lathe([(.3, 0), (.95, .8), (1.05, 1), (.8, 1.05), (.6, .7), (0, .4)], ["ceramic"] * 4 + ["glazeL"], (0, .1, 1.1), n=14, scale=(.9, 1.15, 1))
    box((0, 1.9, 3), (2, .7, 1.7), "ceramic", .1, seg=1), box((.6, 1.5, 3.9), (.4, .2, .14), "chrome", 0), box((-2.2, 0, 3), (.3, .6, .6), "steel", 0), cyl((-2, 0, 2.9), .3, .5, "snow", UP, 0, 8), box((-2, -.3, 2.4), (.05, .5, .8), "snow", 0)


# --- desks -------------------------------------------------------------------------------------------

def table(top="woodM", leg="charcoal"):
    box((0, 0, 3.2), (9, 5, .36), top, .06, seg=1)
    for x in (-4, 4):
        box((x, 0, 1.6), (.3, 4.2, 3), leg, 0), box((x, 0, .1), (.5, 4.6, .2), leg, 0)
    box((0, 1.9, 2), (7.8, .14, 1.8), leg, 0)


def chair(x, y, turn, m="red"):
    with at((x, y, 0), (0, 0, turn)):
        for a in range(5):
            with at((0, 0, 0), (0, 0, a * 72)):
                box((.6, 0, .2), (1.1, .16, .14), "ink", 0), ball((1.1, 0, .14), .14, "rubber", n=5)
        cyl((0, 0, 1), .13, 1.6, "chrome", b=0, n=6), box((0, 0, 1.95), (1.9, 1.9, .36), m, .1, seg=1), box((0, .9, 3.3), (1.7, .3, 1.9), m, .1, seg=1), box((0, 1.05, 2.4), (.24, .16, 1), "ink", 0)


def flat(pts, m, d=0):
    plate(pts, .02, m, (0, -.32 - d, 0), UP, b=0)


def rect(x0, z0, x1, z1, m, d=0):
    flat([(x0, z0), (x1, z0), (x1, z1), (x0, z1)], m, d)


def disc(x, z, rx, rz, m, d=0, n=9):
    flat([(x + rx * cos(2 * pi * k / n), z + rz * sin(2 * pi * k / n)) for k in range(n)], m, d)


def camera_view(n):
    """What the six cameras see, in flat shapes on a screen 2.3 wide and 1.5 high."""
    if n == 0:                                                     # an aisle running away from the camera
        flat([(-1.1, -.7), (1.1, -.7), (.22, -.05), (-.22, -.05)], "stone")
        for s in (-1, 1):
            flat([(s * 1.12, -.7), (s * 1.12, .7), (s * .22, .22), (s * .22, -.05)], "gunmetal", .006)
            for k, z in enumerate((-.34, .04, .4)):
                flat([(s * 1.1, z), (s * 1.1, z + .2), (s * .28, z * .3 + .1), (s * .28, z * .3 + .03)], ("red", "yellow", "teal")[k], .02)
        rect(-.22, -.05, .22, .22, "charcoal", .01)
        for z, w in ((-.52, .76), (-.3, .46)):
            rect(-w, z - .012, w, z + .012, "charcoal", .012)
    elif n == 1:                                                   # a door, half open, with its way-out sign
        rect(-1.1, -.7, 1.1, -.45, "stone")
        rect(-.5, -.5, .5, .5, "charcoal", .004), rect(-.4, -.45, .1, .42, "ink", .012)
        flat([(.1, -.45), (.4, -.56), (.4, .5), (.1, .42)], "tan", .018), disc(.32, -.05, .05, .05, "yellow", .03, 6)
        rect(-.28, .55, .28, .7, "darkgreen", .012)
        rect(.62, -.45, 1.0, -.05, "tan", .01), rect(.62, -.27, 1.0, -.23, "woodD", .022)
    elif n == 2:                                                   # the night guard, asleep on his desk
        rect(-1.1, -.7, 1.1, -.32, "woodM", .02)
        flat([(-.75, -.34), (-.62, .08), (-.3, .2), (.18, .02), (.3, -.34)], "navy", .03)
        disc(.3, -.1, .27, .25, "skin", .04), disc(.36, .14, .28, .12, "navy", .05), rect(.45, .03, .78, .11, "ink", .055)
        for x in (.2, .42):
            rect(x, -.13, x + .12, -.1, "ink", .065)
        rect(-.2, -.36, .5, -.24, "skin", .05)
        for k, r in enumerate((.06, .09, .13)):
            disc(.62 + k * .16, .24 + k * .17, r, r, "white", .03, 8)
    elif n == 3:                                                   # something with a tail is crossing the floor
        rect(-1.1, -.7, 1.1, -.42, "stone")
        flat([(-.95, -.28), (-.35, -.1), (-.05, .22), (.3, .28), (.45, .55), (.85, .55), (.92, .34), (.6, .26), (.58, .08), (.74, -.02), (.54, -.02), (.42, -.14), (.4, -.45), (.54, -.52), (.24, -.52), (.2, -.2), (-.02, -.22), (-.08, -.52), (-.28, -.52), (-.16, -.44), (-.24, -.22), (-.55, -.24)], "ink", .012)
        disc(.68, .45, .05, .05, "yellow", .03, 6)
    elif n == 4:                                                   # the freezers
        rect(-1.1, -.7, 1.1, -.38, "stone")
        for x in (-.72, .02, .76):
            rect(x - .3, -.4, x + .3, .56, "charcoal", .006), rect(x - .24, -.32, x + .24, .48, "snow", .014)
            for k, z in enumerate((-.14, .1, .34)):
                rect(x - .2, z - .03, x + .2, z, "gunmetal", .026), rect(x - .16, z, x - .02, z + .14, ("red", "blue", "green")[k], .026), rect(x + .03, z, x + .15, z + .11, "orange", .026)
    else:                                                          # the loading dock and a waiting pallet
        rect(-1.1, -.7, 1.1, -.42, "stone")
        rect(-.95, -.42, .25, .55, "gunmetal", .006)
        for k in range(5):
            rect(-.9, -.3 + k * .17, .2, -.27 + k * .17, "charcoal", .018)
        for x, z, m in ((.38, -.5, "tan"), (.74, -.5, "crust"), (.55, -.18, "tan")):
            rect(x, z, x + .34, z + .3, m, .025), rect(x + .14, z, x + .2, z + .3, "woodD", .035)
        rect(.34, -.58, 1.12, -.5, "woodD", .03)


def desk_security():
    table("charcoal", "gunmetal")
    for i in range(3):
        for k in range(2):
            with at((-2.8 + i * 2.8, 1.5, 4.5 + k * 2), (8 if k else 0, 0, (1 - i) * -14)):
                box((0, 0, 0), (2.6, .5, 1.8), "ink", .06, seg=1), box((0, -.28, 0), (2.3, .06, 1.5), "g_cyan" if (i + k) % 2 else "g_mint", 0)
                camera_view(i + k * 3)
    box((0, 1.9, 5.4), (8.6, .16, .3), "steel", 0)
    box((0, -.6, 3.5), (4, 1.3, .2), "gunmetal", .04, seg=1)
    for k in range(10):
        box((-1.7 + k * .38, -.6, 3.64), (.26, .5, .08), ("red", "white", "white", "yellow", "white")[k % 5], 0)
    cyl((3.4, -.8, 3.7), .3, .7, "ceramic", b=0, n=8), cyl((3.4, -.8, 4.04), .26, .03, "coffee", b=0, n=8), torus((-3, -.6, 3.5), .5, .16, "crust", n=10, k=5), torus((-3, -.6, 3.58), .5, .13, "pink", n=10, k=5)
    chair(.6, -3.2, 200, "navy")


def desk_manager():
    box((0, 0, 3.2), (9, 5, .4), "woodD", .1, seg=1), box((0, -1.9, 1.6), (8.2, .3, 3), "woodM", 0)
    for x in (-3.4, 3.4):
        box((x, .1, 1.5), (2, 4.2, 3), "woodM", .05, seg=1)
        for k in range(3):
            box((x, 2.24, .6 + k * .95), (1.7, .1, .82), "woodD", 0), box((x, 2.34, .6 + k * .95), (.5, .1, .1), "brass", 0)
    box((0, -.1, 3.43), (3.4, 2.4, .04), "darkgreen", 0), box((-.3, .1, 3.48), (1.2, 1.5, .04), "paper", 0, (0, 0, 10)), box((.6, 0, 3.5), (1.2, 1.5, .04), "paper", 0, (0, 0, -14))
    with at((2.8, .4, 3.4), (0, 0, 24)):
        box((0, 0, .1), (1.2, .8, .2), "ink", 0), box((0, 0, .6), (.2, .2, .9), "ink", 0), box((0, 0, 1.6), (2.4, .3, 1.6), "charcoal", .06, seg=1), box((0, .18, 1.6), (2, .06, 1.3), "g_cyan", 0)
    with at((-3.2, .6, 3.4)):
        cyl((0, 0, .1), .5, .2, "brass", b=0, n=10), sweep(curve([(0, 0, .2), (0, 0, 1.4), (.5, 0, 2)], 3), .07, "brass", 5), lathe([(.2, .5), (.6, 0)], "darkgreen", (.7, 0, 1.6), n=10), ball((.7, 0, 1.7), .22, "g_warm", n=6)
    box((-.2, -1.7, 3.6), (2.6, .5, .4), "brass", .05, seg=1), text("THE MANAGER", (-.2, -1.97, 3.6), .26, "ink", depth=.02)
    chair(.3, 3.6, 8, "leather")


def table_break():
    table("cream", "steel")
    for x, y, t, m in ((-2.6, -3.3, 190, "yellow"), (2.2, -3.5, 160, "teal"), (-1.6, 3.4, 10, "red")):
        with at((x, y, 0), (0, 0, t)):
            box((0, 0, 1.9), (1.8, 1.8, .2), m, 0), box((0, .85, 3.2), (1.8, .16, 1.4), m, 0)
            for a in (-.75, .75):
                box((a, -.75, .95), (.12, .12, 1.8), "steel", 0), box((a, .8, 1.6), (.12, .12, 3.2), "steel", 0)
    box((1.6, .2, 3.45), (2.2, 2.2, .2), "tan", 0, (0, 0, 15)), cyl((1.6, .2, 3.58), .9, .08, "cheese", b=0, n=14)
    for a in (20, 140, 250):
        cyl((1.6 + .5 * cos(rad(a)), .2 + .5 * sin(rad(a)), 3.64), .16, .05, "tomato", b=0, n=6)
    for x, y, m in ((-3.2, -1, "blue"), (-.6, 1.2, "ceramic"), (3.6, -1.4, "red")):
        cyl((x, y, 3.7), .28, .6, m, b=0, n=8), cyl((x, y, 3.98), .24, .03, "coffee", b=0, n=8)
    for i in range(7):
        box((-2.2 + rnd.uniform(-.7, .7), rnd.uniform(-1.2, .6), 3.4 + i * .01), (.42, .6, .02), "white" if i % 2 else "red", 0, (0, 0, rnd.uniform(0, 180)))


def sinks():
    box((0, .4, 1.5), (9, 4, 3), "noteB", 0), box((0, .2, 3.15), (9, 4.8, .36), "ceramic", .08, seg=1), box((0, 2.5, 6.4), (8.6, .16, 3.6), "steel", 0), box((0, 2.4, 6.4), (8.2, .06, 3.2), "noteB", 0)
    for x in (-3, 0, 3):
        cyl((x, -.2, 3.36), .95, .06, "steel", b=0, n=14), cyl((x, -.2, 3.4), .78, .04, "glaze", b=0, n=14)
        sweep(curve([(x, 1.2, 3.3), (x, 1.2, 4.2), (x, .5, 4.3), (x, .3, 3.9)], 3), .1, "chrome", 5)
        for s in (-1, 1):
            cyl((x + s * .4, 1.2, 3.5), .13, .3, ("red", "blue")[s > 0], b=0, n=6)
    sweep([(-1, 2.34, 7.6), (.2, 2.34, 6.4), (-.4, 2.34, 5.4)], .04, "white", 3), sweep([(.2, 2.34, 6.4), (1.6, 2.34, 6.1)], .04, "white", 3)
    box((4.2, -1.4, 3.8), (.6, .5, 1), "yellow", 0), box((0, 2.3, 8.4), (6, .3, .3), "g_cyan", 0)


def generator():
    box((0, 0, .2), (9, 4.8, .4), "ink", 0), box((1, 0, 1.9), (6.6, 4.2, 3), "yellow", .14, seg=1), cyl((-3.3, 0, 1.9), 1.5, 1.6, "gunmetal", (0, 90, 0), .08, 14)
    for k in range(6):
        box((-.6 + k * .55, -2.14, 2.2), (.26, .1, 1.7), "ink", 0)
    box((3.4, -2.2, 2.2), (1.6, .2, 2), "charcoal", 0), box((3.4, -2.33, 2.8), (1.2, .06, .5), "g_mint", 0)
    for k in range(3):
        cyl((3 + k * .4, -2.33, 1.9), .14, .1, ("g_red", "g_yellow", "g_mint")[k], UP, 0, 6)
    sweep(soft([(2.6, .6, 3.3), (2.6, .6, 5.6), (2.6, 2, 6.4), (2.6, 2, 9)], .6, 2), .34, "steel", 8), torus((-4.15, 0, 1.9), .8, .12, "steel", (0, 90, 0), 12, 5)
    sweep(curve([(4.2, -1.6, .8), (4.7, -2.4, .2), (3, -2.9, .1), (1, -2.7, .12)], 4), .13, "rubber", 5), text("LOUD", (1.4, -2.16, 1), .6, "ink", depth=.02)


# --- clutter -----------------------------------------------------------------------------------------

def spill():
    """A fallen carton and what was in it."""
    with at((0, .4, .95), (0, 0, 24)):
        box((0, 0, 0), (2.2, 2.4, 1.9), "tan", .03, seg=1), box((0, -1.22, 0), (1.9, .04, 1.6), "woodD", 0)
        for s in (-1, 1):
            box((s * 1.4, -1.6, 0), (.9, .06, 1.8), "tan", 0, (0, 0, s * -52)), box((0, -1.6, s * 1.1), (1.9, .9, .06), "tan", 0, (s * 40, 0, 0))
        box((s * 1.115, .1, .1), (.02, .8, .5), "paper", 0), box((s * 1.12, -.6, -.45), (.02, .4, .3), "red", 0)
    box((-.17, .81, 1.915), (.5, 2.4, .02), "cream", 0, (0, 0, 24))                       # the tape along its top
    for x, y, t, c in ((.5, -1.35, 34, "red"), (1.55, -2.0, -20, "teal"), (-.35, -2.45, 74, "yellow")):          # small boxes on their backs
        with at((x, y, 0), (0, 0, t)):
            box((0, 0, .24), (.8, 1.1, .48), c, .04, seg=1), box((0, .08, .485), (.6, .6, .02), "cream", 0), cyl((0, .02, .5), .17, .03, "orange", b=0, n=8), box((0, -.4, .485), (.6, .14, .02), "ink", 0)
    for x, y, t, c in ((-1.2, -1.75, 10, "blue"), (.75, -2.95, 118, "green"), (2.1, -1.0, 60, "blue")):            # and cans that rolled
        with at((x, y, .33), (0, 0, t)), at((-.47, 0, 0), (0, 90, 0)):
            lathe([(0, 0), (.32, 0), (.32, .12), (.33, .14), (.33, .8), (.32, .82), (.32, .94), (0, .94)], ["chrome", "steel", c, c, c, "steel", "chrome"], n=10), box((-.33, 0, .47), (.02, .26, .4), "cream", 0)


def wet_sign():
    for s in (-1, 1):
        with at((0, s * .55, 1.5), (s * 18, 0, 0)):
            plate([(-.75, -1.5), (.75, -1.5), (.55, 1.5), (-.55, 1.5)], .1, "yellow", (0, .05, 0), UP, b=0)
            plate([(-.42, -.3), (.42, -.3), (0, .5)], .04, "ink", (0, s * .07 + (.04 if s > 0 else 0), .5), UP, b=0), box((0, s * .08, -.5), (.9, .04, .16), "red", 0), box((0, s * .08, -.85), (.7, .04, .12), "ink", 0)
    box((0, 0, 2.95), (.6, .3, .2), "yellow", 0)


def mop():
    """Bucket on wheels with a wringer, and the mop still in it."""
    line = ((1.5, 1.1, .3), (1.66, 1.24, .42), (1.92, 1.48, 1.5), (2.08, 1.62, 1.54), (2.08, 1.62, 1.68), (1.86, 1.4, 1.68), (1.8, 1.34, 1.36))
    rings = [[(sx * (w / 2 - .28) + .28 * cos(rad(a)), sy * (d / 2 - .28) + .28 * sin(rad(a)), z) for sx, sy, b in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)) for a in (b, b + 45, b + 90)] for w, d, z in line]
    bands(rings, ["yellow", "glazeL"], lambda k, i: 0, 50, False)
    plate([(p[0], p[1]) for p in rings[0]], .04, "yellow", (0, 0, .28), b=0), plate([(p[0], p[1]) for p in rings[-1]], .03, "glaze", (0, 0, 1.36), b=0)
    for x in (-.62, .62):
        for y in (-.44, .44):
            cyl((x, y, .15), .15, .1, "rubber", UP, .02, 9), box((x, y, .27), (.16, .2, .14), "gunmetal", 0)
    with at((0, -.72, .98), (84, 0, 0)):                                                  # drop of water as a sign on the front
        plate([(-.26, -.12), (-.14, -.28), (.14, -.28), (.26, -.12), (.18, .08), (0, .36), (-.18, .08)], .05, "blue", b=0)
    box((.62, 0, 1.76), (.66, 1.5, .18), "gunmetal", .04, seg=1), box((.62, 0, 1.52), (.5, 1.1, .5), "charcoal", .04, seg=1)
    for k in range(5):
        box((.36 + k * .13, 0, 1.87), (.05, 1.24, .05), "steel", 0)
    sweep([(.95, .5, 1.8), (1.12, .5, 2.2), (1.06, .5, 2.85)], .055, "gunmetal", 6), ball((1.06, .5, 2.9), .12, "red", n=8)
    sweep([(-.9, -.7, 1.62), (-1.12, -.5, 2.0), (-1.18, 0, 2.12), (-1.12, .5, 2.0), (-.9, .7, 1.62)], .045, "steel", 5)
    with at((-.35, 0, 1.4), (10, 13, 0)):
        cyl((0, 0, 2.75), .085, 5, "woodL", b=.02, n=8), cyl((0, 0, 5.22), .1, .3, "red", b=.03, n=8)
        cyl((0, 0, .5), .2, .36, "blue", b=.03, n=8, r2=.12)
        for a in range(11):
            t = a * 2 * pi / 11
            sweep([(.1 * cos(t), .1 * sin(t), .4), (.27 * cos(t), .27 * sin(t), .28), (.38 * cos(t + .2), .38 * sin(t + .2), .02), (.44 * cos(t - .1), .44 * sin(t - .1), -.14)], [.06, .085, .09, .07], "cream" if a % 3 else "snow", 5)


def litter():
    """Flyers, a paper cup, a crushed can and what missed the bin."""
    for x, y, w, d, m, turn, mark in ((-1.35, .75, .85, 1.1, "paper", 24, "red"), (-.2, 1.5, .8, 1.05, "white", -38, "blue"), (.95, .55, .9, 1.15, "paper", 71, "orange"), (-.75, -.95, .8, 1.05, "noteY", 10, "red"), (1.75, -.65, .55, .7, "white", -20, "teal")):
        sheet((x, y, .005), w, d, m, turn, 4, mark)
    for k, (x, y, s) in enumerate(((.15, .1, .24), (-1.95, -.35, .2), (.75, -1.55, .27), (2.0, 1.15, .18))):
        crumpled((x, y, s * .8), s, ("paper", "white", "noteB", "paper")[k], k + 1)
    with at((.25, -.75, .27), (0, 96, 32)):                                               # cup with lid and straw
        lathe([(0, -.4), (.2, -.4), (.23, -.2), (.255, .15), (.27, .4)], ["red", "red", "cream", "red"], n=10), lathe([(.3, .38), (.3, .46), (.22, .5), (0, .5)], "white", n=10)
        sweep([(.05, 0, .45), (.05, 0, .8), (.18, 0, 1.0)], .035, "red", 5)
    with at((-1.15, -1.75, .18), (90, 0, 62)):
        lathe([(0, -.3), (.17, -.3), (.2, -.22), (.12, .02), (.2, .24), (.17, .3), (0, .3)], ["steel", "steel", "blue", "blue", "steel", "steel"], n=9)
    with at((1.35, -1.6, 0), (0, 0, 40)):                                                 # banana skin
        for a in (0, 118, 236):
            with at((0, 0, 0), (0, 0, a)):
                sweep([(0, 0, .36), (.16, 0, .3), (.4, 0, .1), (.68, 0, .04)], [.07, .12, .13, .03], "yellow", 5)
        cyl((0, 0, .46), .05, .2, "woodD", b=0, n=6)
    return {"grad": 0}


def cone():
    box((0, 0, .1), (1.5, 1.5, .2), "ink", 0), lathe([(.55, .2), (.36, 1), (.36, 1), (.22, 1.6), (.22, 1.6), (.1, 2.2), (0, 2.2)], ["orange", "orange", "white", "white", "orange", "orange"], n=10)


def jack():
    """Pallet jack."""
    for s in (-1, 1):
        box((s * .75, -1.6, .35), (.7, 4.6, .24), "orange", 0), cyl((s * .75, -3.4, .22), .2, .5, "ink", (0, 90, 0), 0, 8)
    box((0, .9, .9), (2.2, .8, 1.3), "orange", .08, seg=1), cyl((0, 1.5, .4), .4, .5, "ink", (0, 90, 0), 0, 10)
    with at((0, 1.4, 1.2), (-24, 0, 0)):
        cyl((0, 0, 1.7), .13, 3.4, "charcoal", b=0, n=6), torus((0, 0, 3.7), .5, .1, "ink", UP, 10, 5), box((0, -.1, 3.2), (.24, .4, .5), "red", 0)


def lost_trolley():
    """On its side, one wheel still thinking about it."""
    with at((0, 0, 1.35), (86, 0, 18)):
        for x in (-1.2, 1.2):
            for z in (-.5, .4, 1.3):
                box((0, x, z), (3.6, .08, .08), "chrome", 0)
            for k in range(6):
                box((-1.7 + k * .68, x, .4), (.06, .06, 1.9), "chrome", 0)
            box((-.2, x * .7, -1.2), (3.2, .1, .1), "steel", 0)
            for a in (-1.4, 1.3):
                cyl((a, x * .7, -1.75), .3, .16, "ink", UP, 0, 8), box((a, x * .7, -1.4), (.12, .1, .5), "steel", 0)
        for k in range(6):
            box((-1.6 + k * .66, 0, -.5), (.05, 2.4, .05), "chrome", 0), box((1.75, -1 + k * .4, .4), (.06, .06, 1.9), "chrome", 0)
        box((-1.95, 0, 1.6), (.24, 2.6, .24), "red", 0)
    for i in range(5):
        with at((rnd.uniform(-1.4, 1.6), -2 - rnd.uniform(0, 1.4), .3), (0, 0, rnd.uniform(0, 180))):
            box((0, 0, 0), (.8, .6, .56), rnd.choice(("red", "teal", "yellow")), 0)


def bin_():
    lathe([(0, 0), (.9, 0), (1.05, 3), (1.12, 3), (1.12, 3.2), (.95, 3.2), (.9, 2.6), (0, 2.6)], ["gunmetal", "gunmetal", "steel", "steel", "steel", "ink", "ink"], n=12)
    for i in range(6):
        a = i * 1.05
        ico((.5 * cos(a), .5 * sin(a), 2.9 + (i % 2) * .3), .34, rnd.choice(("paper", "noteY", "red", "tan")), 1, .4, flat=True)
    box((0, -1.02, 1.8), (.9, .1, .9), "green", 0, (5, 0, 0))


def cartons():
    for x, y, z, w, d, h, t in ((0, 0, 0, 2.6, 2.4, 2, 6), (2.3, .3, 0, 1.8, 2, 1.4, -12), (.1, .1, 2, 2, 1.9, 1.5, -9), (-1.9, -.2, 0, 1.3, 1.6, 1.1, 20)):
        with at((x, y, z + h / 2), (0, 0, t)):
            box((0, 0, 0), (w, d, h), "tan", .03, seg=1), box((0, 0, h / 2 + .01), (.3, d, .02), "cream", 0), box((w * .2, -d / 2 - .02, 0), (w * .3, .03, h * .4), "paper", 0), box((-w * .25, -d / 2 - .02, -h * .1), (w * .18, .03, h * .3), "red", 0)


def bags():
    for x, y, s in ((0, 0, 1.1), (1.5, .4, .9), (.6, -1, .75)):
        ico((x, y, s * .75), (s, s, s * .85), "ink", 2, .25, .9, seed=x * 3), cyl((x, y, s * 1.65), s * .16, s * .4, "rubber", b=0, n=6, r2=s * .3)


def footprint():
    """What walks here at night has three toes. A muddy print, flat on the floor."""
    def pad(pts, z, m):
        plate(pts, z, m, b=min(.03, z * .4), seg=1)

    def blob(cx, cy, w, d, n=14, wob=.07, turn=0, seed=1):
        r = random.Random(seed)
        out = []
        for i in range(n):
            a = 2 * pi * i / n
            k = 1 + r.uniform(-wob, wob)
            x, y = w * k * cos(a), d * k * sin(a)
            out.append((cx + x * cos(rad(turn)) - y * sin(rad(turn)), cy + x * sin(rad(turn)) + y * cos(rad(turn))))
        return out
    pad(blob(0, .12, .98, 1.08, 18, .08, seed=2), .035, "soil"), pad(blob(0, .16, .72, .8, 14, .03, seed=3), .075, "ink")
    for k, a in enumerate((-34, 0, 34)):
        far = 1.55 if a else 1.75
        x, y = sin(rad(a)) * far, -cos(rad(a)) * far
        pad(blob(x * .93, y * .93, .5, .92, 14, .1, a, 5 + k), .035, "soil"), pad(blob(x * .72, y * .72, .27, .3, 10, .03, a, 8 + k), .075, "ink"), pad(blob(x * 1.13, y * 1.13, .3, .38, 10, .03, a, 11 + k), .075, "ink")
        with at((x * 1.42, y * 1.42, 0), (0, 0, a)):
            plate([(-.15, .06), (.15, .06), (.05, -.42), (-.03, -.46)], .075, "ink", b=0)
    r = random.Random(9)
    for k in range(9):
        a, d = r.uniform(0, 6.28), r.uniform(1.5, 2.3)
        pad(blob(cos(a) * d * .8, sin(a) * d - .5, .1, .08, 6, .2, seed=k), .03, "soil")
    return {"grad": 0, "reach": .1}


MODELS = {
    "Lockers": lockers, "Switchgear": switchgear, "ServerRack": server_rack, "Filing": filing, "Safe": safe, "Vending": vending, "StaffFridge": staff_fridge, "Cubicle": cubicle,
    "DeskSecurity": desk_security, "DeskManager": desk_manager, "TableBreak": table_break, "Sinks": sinks, "Generator": generator,
    "Spill": spill, "WetSign": wet_sign, "Mop": mop, "Litter": litter, "Cone": cone, "PalletJack": jack, "LostTrolley": lost_trolley, "Bin": bin_, "Cartons": cartons, "TrashBags": bags, "Footprint": footprint,
}
import detail  # noqa: E402
MODELS["Lockers"] = detail.dressed(MODELS["Lockers"], detail.lockers)
MODELS["ServerRack"] = detail.dressed(MODELS["ServerRack"], detail.server_rack)
MODELS["Filing"] = detail.dressed(MODELS["Filing"], detail.filing)
MODELS["Safe"] = detail.dressed(MODELS["Safe"], detail.safe)
MODELS["Switchgear"] = detail.dressed(MODELS["Switchgear"], detail.switchgear)
MODELS["Sinks"] = detail.dressed(MODELS["Sinks"], detail.sinks)
MODELS["Generator"] = detail.dressed(MODELS["Generator"], detail.generator)
MODELS["Cubicle"] = detail.dressed(MODELS["Cubicle"], detail.cubicle)
MODELS["DeskSecurity"] = detail.dressed(MODELS["DeskSecurity"], detail.desk_security)
MODELS["DeskManager"] = detail.dressed(MODELS["DeskManager"], detail.desk_manager)
MODELS["PalletJack"] = detail.dressed(MODELS["PalletJack"], detail.jack)
if __name__ == "__main__":
    run(MODELS)
