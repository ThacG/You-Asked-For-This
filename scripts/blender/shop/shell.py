"""The building: pillars, trims, door frames, roof steel, ducts, lamps, signs and what hangs on the walls.

Everything on a wall has its back at y = 0 and faces -Y. Everything under the roof hangs from z = 0 downwards.
Trims are ten long and get stretched to the length of their wall. Uses the Boss's Desk kit: 1 unit is 1 stud, Z up, front -Y.
"""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk")]
from kit import *  # noqa: F403

UP = (90, 0, 0)


def hazard(x, z, w, h, y=0, n=4, m="yellow", lean=.6):
    """Black and yellow stripes on a board facing -Y."""
    box((x, y, z), (w, .08, h), "ink", 0)
    s = w / n
    for k in range(n):
        a, k2 = x - w / 2 + k * s, min(s * .5, w)
        plate([(a, 0), (a + k2, 0), (min(a + k2 + h * lean * .4, x + w / 2), h), (min(a + h * lean * .4, x + w / 2), h)], .05, m, (0, y - .04, z - h / 2), UP, b=0)


# --- pillars and trims -------------------------------------------------------------------------------

def pillar():
    """At the corners of the big squares, from the floor to the roof steel at 21."""
    for s in (-1, 1):
        box((0, s * .95, 10.5), (2.3, .32, 21), "gunmetal", .05, seg=1)
    box((0, 0, 10.5), (.4, 1.7, 21), "charcoal", 0)
    rbox((0, 0, 0), (3, 3, .5), "charcoal", .3, .08, seg=2, bseg=1)
    box((0, 0, 1.9), (2.5, 2.5, 3), "ink", .08, seg=1)
    for a in range(4):
        with at((0, 0, 1.9), (0, 0, a * 90)):
            for k in range(3):
                plate([(-1.2, 0), (1.2, .7), (1.2, 1.1), (-1.2, .4)], .05, "yellow", (0, -1.25, -1.45 + k), UP, b=0)
    for z in (7, 13.6):
        box((0, 0, z), (2.6, 2.6, .5), "charcoal", .06, seg=1)
    for x in (-.75, .75):
        for y in (-1.15, 1.15):
            for z in (7, 13.6):
                cyl((x, y * 1.16, z), .12, .1, "steel", UP, 0, 6)
    sweep(soft([(.9, -.5, 4), (.9, -.5, 12), (.9, .4, 13), (.9, .4, 21)], .5, 2), .12, "darkred", 6)
    box((.75, -.62, 9), (.6, .5, 1), "steel", .06, seg=1)
    return {"ground": 0}


def siren():
    """The red lamp on a pillar. The glass is the part the shop switches on."""
    box((0, -.2, 0), (1.2, .4, 1.2), "charcoal", .08, seg=1), box((0, -.8, -.3), (.6, 1.2, .3), "gunmetal", .05, seg=1)
    cyl((0, -1.3, -.05), .78, .4, "charcoal", b=.08, n=12), lathe([(.6, 0), (.6, .8), (.42, 1.15), (0, 1.22)], "g_red", (0, -1.3, .15), n=12)
    for a in range(4):
        with at((0, -1.3, .15), (0, 0, a * 90 + 45)):
            sweep([(.68, 0, 0), (.68, 0, .85), (.4, 0, 1.3), (0, 0, 1.36)], .05, "steel", 4)
    return {"ground": None}


def wall_trim():
    """Skirting, bumper rail, paint line and the capping on top of a 16 high wall. One side, ten long."""
    box((0, -.14, .55), (10, .28, 1.1), "charcoal", 0), box((0, -.2, 1.14), (10, .4, .12), "steel", 0)
    box((0, -.22, 3.6), (10, .3, .7), "rubber", 0), box((0, -.4, 3.6), (10, .1, .36), "darkred", 0)
    box((0, -.04, 6.3), (10, .06, .3), "red", 0), box((0, -.04, 5.85), (10, .06, .14), "white", 0)
    box((0, -.2, 15.3), (10, .4, 1.3), "charcoal", 0), box((0, -.42, 14.9), (10, .1, .2), "steel", 0)
    return {"ground": 0, "reach": 3}


def high_window():
    """Between an outer wall and the roof: seven high, ten long, and beyond it the universe."""
    box((0, 0, .25), (10, 1.1, .5), "charcoal", 0), box((0, 0, 6.8), (10, 1.1, .5), "charcoal", 0), box((0, 0, 3.6), (10, .3, .22), "gunmetal", 0)
    for x in (-2.5, 2.5):
        box((x, 0, 3.5), (.34, .7, 6.4), "gunmetal", 0)
    for s in (-1, 1):
        sweep([(-4.9, s * .3, .5), (-2.6, s * .3, 6.5)], .1, "steel", 4)
        box((0, s * .58, .5), (10, .06, .14), "yellow", 0)
    return {"ground": None, "reach": 1}


# --- openings ----------------------------------------------------------------------------------------

def frame_wide():
    """Round a 26 wide opening in the middle of a wall, 12 high. Twin roller shutter boxes, never closed again."""
    for s in (-1, 1):
        box((s * 13.1, 0, 6.2), (1.3, 2.5, 12.4), "gunmetal", .12, seg=1)
        for y in (-1, 1):
            with at((s * 13.1, y * 1.28, 0), (0, 0, 0 if y < 0 else 180)):
                hazard(0, 2, 1.1, 3.4, 0, 1, lean=1), box((0, -.05, 7.6), (.16, .1, 7), "steel", 0)
        box((s * 12.42, 0, 6.2), (.12, .5, 12), "ink", 0)
        rbox((s * 13.1, 0, 0), (1.9, 3, .35), "charcoal", .2, .06, seg=1, bseg=1)
    box((0, 0, 12.5), (27.6, 2.2, 1.0), "gunmetal", .12, seg=1)
    for y in (-1, 1):
        box((0, y * 1.1, 14.3), (26.6, 1.3, 2.6), "charcoal", .18, seg=1)
        for k in range(5):
            box((0, y * .42, 11.9 - k * .3), (24.6, .08, .22), "steel", 0)
        for x in (-12.4, 12.4):
            bolts([(x, y * 1.85, 14.3 + d) for d in (-.8, .8)], r=.16)
    for x in (-8, 0, 8):
        box((x, 0, 11.92), (1, 1.6, .1), "yellow", 0)
    return {"ground": 0}


def frame_door():
    """Round a 6 wide staff door, 8.5 high, with the door itself standing open against the wall on the -Y side."""
    for s in (-1, 1):
        box((s * 3.05, 0, 4.4), (.5, 1.7, 8.8), "steel", .08, seg=1)
    box((0, 0, 8.7), (6.6, 1.7, .5), "steel", .08, seg=1), box((0, 0, .03), (5.6, 1.8, .06), "steel", 0)
    with at((5.95, -.75, 0)):                                               # the leaf
        box((0, 0, 4.25), (5.3, .3, 8.2), "teal", .06, seg=1), box((0, -.18, 1), (4.9, .06, 1.5), "steel", 0)
        cyl((0, -.18, 6), 1.0, .1, "charcoal", UP, 0, 14), cyl((0, -.24, 6), .78, .06, "screen", UP, 0, 14)
        box((2.1, -.35, 4.1), (.2, .3, 1.5), "chrome", .06, seg=1), box((0, -.18, 3.4), (2.9, .06, .7), "yellow", 0)
        text("STAFF", (0, -.22, 3.4), .48, "ink", depth=.02)
        for z in (1.2, 7.4):
            box((-2.75, .05, z), (.3, .4, .7), "charcoal", .04, seg=1)
    box((-4.1, -.65, 4.6), (.8, .3, 1.3), "charcoal", .06, seg=1), box((-4.1, -.83, 4.95), (.5, .06, .3), "g_red", 0)
    for i in range(3):
        for j in range(3):
            box((-4.3 + i * .2, -.82, 4.2 + j * .16), (.13, .05, .1), "steel", 0)
    return {"ground": 0}


def exit_wide():
    """Mint means this way out: a lit frame on the room side of a wide opening."""
    for s in (-1, 1):
        box((s * 14.3, -.3, 6.6), (.9, .6, 13.2), "charcoal", .08, seg=1), box((s * 14.3, -.66, 6.6), (.42, .16, 12.6), "g_mint", 0)
    box((0, -.3, 16.6), (12, .8, 2.4), "charcoal", .12, seg=1), box((0, -.74, 15.62), (11.2, .12, .16), "g_mint", 0), box((0, -.74, 17.58), (11.2, .12, .16), "g_mint", 0)
    return {"ground": 0}


def exit_door():
    for s in (-1, 1):
        box((s * 3.7, -.2, 4.6), (.6, .4, 9.2), "charcoal", .06, seg=1), box((s * 3.7, -.44, 4.6), (.26, .12, 8.8), "g_mint", 0)
    box((0, -.2, 9.4), (8, .4, .7), "charcoal", .06, seg=1), box((0, -.44, 9.4), (7.4, .12, .28), "g_mint", 0)
    return {"ground": 0}


def arrow():
    """Hangs above a way out. A person who runs, and an arrow that agrees."""
    box((0, 0, 0), (5.2, .5, 2.2), "charcoal", .1, seg=1)
    for s in (-1, 1):
        with at((0, s * .27, 0), (0, 0, 0 if s < 0 else 180)):
            with at((0, 0, 0), UP):
                plate([(.2, -.3), (1.2, -.3), (1.2, -.7), (2.1, 0), (1.2, .7), (1.2, .3), (.2, .3)], .08, "g_mint", b=0)
            cyl((-1.2, -.06, .7), .24, .08, "g_mint", UP, 0, 10)
            for a, b in (((-1.2, .45), (-1.45, -.1)), ((-1.45, -.1), (-.95, -.3)), ((-.95, -.3), (-1.1, -.8)), ((-1.4, -.1), (-1.75, -.7)), ((-1.2, .4), (-.75, .15)), ((-1.25, .4), (-1.75, .2))):
                sweep([(a[0], -.06, a[1]), (b[0], -.06, b[1])], .11, "g_mint", 4)
    return {"ground": None}


# --- under the roof ----------------------------------------------------------------------------------

def truss():
    """Forty long, 2.4 deep."""
    for z in (-.2, -2.2):
        box((0, 0, z), (40, .7, .3), "charcoal", 0)
    for k in range(10):
        a = -20 + k * 4
        sweep([(a, 0, -2.1), (a + 2, 0, -.3)], .14, "gunmetal", 4), sweep([(a + 2, 0, -.3), (a + 4, 0, -2.1)], .14, "gunmetal", 4)
    return {"ground": None}


def duct():
    """Three fat pipes, forty long, in steel cradles."""
    for y, r in ((-2.5, 1.05), (0, 1.25), (2.6, .95)):
        with at((0, y, -1.5 - r), (0, 90, 0)):
            lathe([(r, -20), (r, 20)], "gunmetal", n=10)
            for z in (-15, -5, 5, 15):
                tube((0, 0, z - .2), r, r + .12, .4, "steel", b=0, n=10)
    for x in (-10, 10):
        box((x, 0, -4.2), (.6, 8.2, .3), "charcoal", 0)
        for y in (-3.9, 3.9):
            box((x, y, -2.1), (.3, .2, 4.3), "charcoal", 0)
    return {"ground": None, "reach": .4}


def tray():
    """Cables and a sprinkler line, forty long."""
    box((0, 0, -1.2), (40, 1.6, .08), "gunmetal", 0)
    for s in (-1, 1):
        box((0, s * .8, -1), (40, .08, .5), "gunmetal", 0)
    for y, m in ((-.5, "rubber"), (-.2, "darkred"), (.1, "rubber"), (.45, "blue")):
        box((0, y, -1.08), (40, .22, .18), m, 0)
    sweep([(-20, 1.6, -.9), (20, 1.6, -.9)], .16, "red", 6)
    for k in range(4):
        x = -15 + k * 10
        cyl((x, 1.6, -1.25), .1, .5, "brass", b=0, n=6), cyl((x, 1.6, -1.5), .26, .05, "brass", b=0, n=8)
        for s in (-1, 1):
            box((x, s * .85, -.5), (.12, .08, 1), "charcoal", 0)
    return {"ground": None, "reach": .4}


def lamp():
    """Around the tube the generator hangs at 18.6: 9 long, 2.2 wide. The roof is 4.2 above its middle."""
    box((0, 0, .55), (9.6, 2.7, .5), "steel", .12, seg=1)
    for s in (-1, 1):
        box((0, s * 1.28, .1), (9.6, .16, .7), "steel", 0), box((s * 4.72, 0, .1), (.16, 2.7, .7), "gunmetal", 0)
        sweep([(s * 3.6, 0, .7), (s * 3.6, 0, 4.4)], .07, "ink", 4), cyl((s * 3.6, 0, .9), .22, .3, "charcoal", b=0, n=6)
    box((0, 0, 1), (2.2, 1, .5), "charcoal", .08, seg=1)
    return {"ground": None}


def cooler():
    """An air unit under the roof, 8 wide."""
    box((0, 0, -2.4), (8, 5, 3), "white", .2, seg=1)
    for x in (-2, 2):
        tube((x, -2.52, -2.4), 1.15, 1.4, .2, "charcoal", UP, .04, 14), cyl((x, -2.48, -2.4), 1.15, .06, "ink", UP, 0, 14)
        for a in range(4):
            with at((x, -2.6, -2.4), (0, a * 90 + 20, 0)):
                box((0, 0, .55), (.5, .06, .95), "steel", 0, (0, 0, 24))
        cyl((x, -2.64, -2.4), .22, .12, "red", UP, 0, 8)
    for x in (-3.4, 3.4):
        for y in (-1.8, 1.8):
            box((x, y, -.45), (.2, .2, 1), "charcoal", 0)
    sweep(soft([(4, .8, -2.6), (5.4, .8, -2.6), (5.4, .8, 0)], .5, 2), .3, "copper", 6)
    for k in range(5):
        lathe([(0, -.5 - .3 * (k % 3)), (.14, 0)], "snow", (-3 + k * 1.4, -2.3, -3.9), n=5)
    return {"ground": None}


# --- signs -------------------------------------------------------------------------------------------

def sign():
    """The frame of a hanging sign, 16 by 3, around a plain board."""
    for z in (-1.62, 1.62):
        box((0, 0, z), (16.6, .8, .28), "steel", .06, seg=1)
    for x in (-8.2, 8.2):
        box((x, 0, 0), (.28, .8, 3.5), "steel", .06, seg=1)
    for x in (-6, 6):
        sweep([(x, 0, 1.7), (x, 0, 9.8)], .08, "ink", 4), box((x, 0, 1.9), (.6, .6, .3), "charcoal", .05, seg=1)
    return {"ground": None}


def flat(pts, m, h=.16, z=0):
    plate(pts, h, m, (0, 0, z), b=0)


def icon(draw):
    """A neon picture 3.4 high in a dark tray, for both sides of a sign."""
    def make():
        with at((0, 0, 0), UP):
            emit(rbox_bm((4.2, 4.2, .4), .9, .08, 3, 1), "charcoal")
        for s in (-1, 1):
            with at((0, s * .22 if s > 0 else -.62, 0), (0, 0, 0 if s < 0 else 180)):
                with at((0, 0, 0), UP):
                    draw()
        return {"ground": None}
    return make


def ring(r, R, m, n=16, c=(0, 0)):
    tube((c[0], c[1], 0), r, R, .16, m, b=0, n=n)


def line(a, b, w, m):
    strip([a, b], w, .16, m)


def bread():
    flat(arcpts(.8, 20, 160, 6, (-.6, .1)) + [(-1.5, -.7), (1.5, -.7)] + arcpts(.8, 0, 140, 6, (.7, .1)), "g_warm")
    for x in (-.8, 0, .8):
        flat([(x - .3, .2), (x - .05, .2), (x + .25, .72), (x, .72)], "ink", .06, .16)


def snow():
    for a in range(3):
        t = rad(a * 60 + 30)
        line((-1.6 * cos(t), -1.6 * sin(t)), (1.6 * cos(t), 1.6 * sin(t)), .2, "g_cyan")
    for a in range(6):
        t = rad(a * 60 + 30)
        for d in (-1, 1):
            p = (.95 * cos(t), .95 * sin(t))
            line(p, (p[0] + .5 * cos(t + d * .8), p[1] + .5 * sin(t + d * .8)), .17, "g_cyan")


def fish():
    flat([(1.6 * cos(rad(a)) - .3, .8 * sin(rad(a))) for a in range(0, 360, 24)], "g_pink"), flat([(1.0, 0), (1.8, .8), (1.8, -.8)], "g_pink")
    cyl((-1.1, .15, .2), .16, .08, "ink", b=0, n=8), line((-.5, -.5), (-.5, .5), .1, "ink")


def apple():
    flat(arcpts(.85, 40, 270, 8, (-.5, -.2)) + arcpts(.85, -90, 140, 8, (.5, -.2)), "g_red"), line((0, .5), (.25, 1.3), .18, "g_warm")
    flat([(.2, .9), (.7, 1.5), (1.4, 1.4), (.9, .9)], "g_mint")


def tin():
    flat([(-1, -1.3), (1, -1.3), (1, 1.1), (-1, 1.1)], "g_yellow"), flat([(-1, -.6), (1, -.6), (1, .5), (-1, .5)], "ink", .05, .16), ring(.2, .4, "g_yellow", 10, (0, 1.45))
    line((-.6, -.05), (.6, -.05), .3, "g_red")


def trolley_icon():
    line((-1.6, 1.1), (-1.1, 1.1), .2, "g_mint"), line((-1.1, 1.1), (-.7, -.6), .2, "g_mint"), line((-.7, -.6), (1.1, -.6), .2, "g_mint")
    flat([(-.95, .8), (1.5, .8), (1.15, -.3), (-.7, -.3)], "g_mint")
    for x in (-.4, .9):
        ring(.12, .32, "g_mint", 10, (x, -1.1))


def crate_icon():
    ring_ = [(-1.4, -1.2), (1.4, -1.2), (1.4, 1.2), (-1.4, 1.2)]
    for a, b in zip(ring_, ring_[1:] + ring_[:1]):
        line(a, b, .24, "g_warm")
    line((-1.3, -1.1), (1.3, 1.1), .22, "g_warm"), line((-1.4, 0), (-.2, 0), .16, "g_warm"), line((.2, 0), (1.4, 0), .16, "g_warm")


def truck_icon():
    flat([(-1.7, -.7), (.5, -.7), (.5, .9), (-1.7, .9)], "g_warm"), flat([(.65, -.7), (1.7, -.7), (1.7, .1), (1.2, .55), (.65, .55)], "g_warm")
    for x in (-1, 1):
        cyl((x, -.8, .16), .42, .2, "ink", b=0, n=12), ring(.18, .34, "g_warm", 12, (x, -.8))


# --- on the walls ------------------------------------------------------------------------------------

def extinguisher():
    box((0, -.1, 4.3), (1.3, .12, 3.2), "white", 0), box((0, -.18, 6.6), (1.4, .1, 1.1), "red", 0), box((0, -.26, 6.6), (.5, .05, .7), "white", 0)
    lathe([(0, 0), (.42, 0), (.45, .1), (.45, 1.7), (.2, 2.1), (.16, 2.3), (0, 2.3)], "red", (0, -.6, 3), n=10)
    box((0, -.65, 5.45), (.2, .5, .2), "ink", 0), sweep(curve([(0, -.8, 5.4), (.6, -.8, 5), (.55, -.8, 3.6)], 3), .09, "rubber", 5), box((0, -1.02, 4), (.5, .1, .8), "cream", 0)
    return {"ground": None}


def hose():
    box((0, -.5, 5), (3.6, 1, 3.6), "red", .1, seg=1), box((0, -1.02, 5), (3, .08, 3), "darkred", 0)
    for r in (1.25, .95, .65):
        torus((0, -1.1, 5), r, .15, "cream", UP, 14, 5)
    cyl((0, -1.1, 5), .4, .3, "brass", UP, 0, 10), box((1.5, -1.12, 5), (.14, .2, .9), "chrome", 0)
    return {"ground": None}


def fuses():
    box((0, -.4, 6), (2.8, .8, 4), "gunmetal", .08, seg=1), box((0, -.84, 6), (2.4, .1, 3.6), "stone", 0), plate([(-.6, -.5), (.6, -.5), (0, .55)], .06, "yellow", (-.4, -.88, 6.6), UP, b=0)
    plate([(-.1, -.3), (.12, 0), (0, 0), (.1, .32), (-.12, .02), (0, .02)], .04, "ink", (-.4, -.95, 6.5), UP, b=0)
    box((.9, -1, 5.6), (.16, .3, .7), "ink", 0), box((.7, -.92, 7.3), (.3, .06, .2), "g_red", 0)
    for x in (-.8, 0, .8):
        sweep([(x, -.4, 8), (x, -.4, 15)], .14, ("steel", "darkred", "steel")[int(x / .8) + 1], 5)
    return {"ground": None}


def board():
    box((0, -.12, 6.4), (6, .24, 4), "woodM", .06, seg=1), box((0, -.26, 6.4), (5.5, .08, 3.5), "tan", 0)
    for i in range(8):
        w, h = rnd.uniform(.8, 1.3), rnd.uniform(.8, 1.2)
        with at((-2 + i % 4 * 1.35, -.32, 7.2 - i // 4 * 1.6), (0, rnd.uniform(-9, 9), 0)):
            box((0, 0, 0), (w, .03, h), rnd.choice(("paper", "noteY", "noteP", "noteB", "paper")), 0), cyl((0, -.05, h * .4), .08, .1, rnd.choice(("red", "blue")), UP, 0, 6)
            for k in range(2):
                box((0, -.025, h * .1 - k * .22), (w * .66, .02, .07), "stoneD", 0)
    return {"ground": None}


def poster(ground, draw):
    def make():
        box((0, -.06, 6.6), (4.4, .12, 5.8), "steel", 0), box((0, -.14, 6.6), (4.0, .06, 5.4), ground, 0)
        draw()
        return {"ground": None}
    return make


def poster_month():
    """Employee of the month, again."""
    box((0, -.19, 8.7), (3.4, .05, .7), "ink", 0), text("BEST STAFF", (0, -.22, 8.7), .42, "yellow", depth=.02)
    cyl((0, -.19, 6.8), 1.35, .06, "cream", UP, 0, 18)
    plate([(-.9, -.9), (.5, -.9), (.6, -.1), (1.1, 0), (1.1, .5), (.2, 1), (-.6, .8)], .06, "green", (0, -.2, 6.8), UP, b=0)
    box((.1, -.28, 7.35), (.16, .04, .16), "ink", 0)
    for k in range(4):
        box((.45 + k * .17, -.28, 6.82), (.09, .04, .16), "ceramic", 0)
    plate([(-.2, 0), (.2, 0), (.12, -.5), (-.12, -.5)], .05, "red", (-.2, -.27, 6.1), UP, b=0)
    text("STEVE", (0, -.2, 4.7), .7, "red", depth=.02)


def poster_quiet():
    cyl((0, -.19, 7.4), 1.3, .05, "ink", UP, 0, 18), tube((0, -.17, 7.4), 1.2, 1.45, .06, "red", UP, 0, 18), box((0, -.3, 7.4), (2.6, .05, .26), "red", 0, (0, 45, 0))
    box((-.5, -.25, 7.4), (.5, .05, .7), "white", 0), plate([(0, -.3), (.6, -.8), (.6, .8), (0, .3)], .05, "white", (-.3, -.22, 7.4), UP, b=0)
    text("IT CAN", (0, -.2, 5.4), .62, "ink", depth=.02), text("HEAR YOU", (0, -.2, 4.7), .55, "red", depth=.02)


def poster_sale():
    pts = [((1.7 if k % 2 else 1.3) * cos(rad(k * 15)), (1.7 if k % 2 else 1.3) * sin(rad(k * 15))) for k in range(24)]
    plate(pts, .05, "yellow", (0, -.18, 7.3), UP, b=0), text("-3%", (0, -.24, 7.3), 1.0, "red", depth=.02)
    text("CRAZY", (0, -.2, 5.2), .66, "white", depth=.02), text("PRICES", (0, -.2, 4.5), .6, "white", depth=.02)


def camera():
    box((0, -.15, 13), (.9, .3, .9), "charcoal", .06, seg=1), box((0, -.7, 12.9), (.24, 1.1, .24), "steel", 0)
    with at((0, -1.4, 12.7), (18, 0, 24)):
        box((0, 0, 0), (.8, 1.7, .75), "white", .1, seg=1), cyl((0, -.92, 0), .3, .2, "ink", UP, 0, 10), box((.22, -.9, .42), (.12, .1, .08), "g_red", 0), box((0, -.1, .45), (.95, 1.9, .1), "steel", 0)
    return {"ground": None}


def clock():
    cyl((0, -.2, 11), 1.5, .4, "charcoal", UP, .08, 20), cyl((0, -.42, 11), 1.3, .06, "ceramic", UP, 0, 20)
    for k in range(12):
        with at((0, -.47, 11), (0, k * 30, 0)):
            box((0, 0, 1.08), (.08, .03, .24), "ink", 0)
    box((.0, -.5, 11.35), (.12, .03, .8), "ink", 0), box((.42, -.5, 11.1), (.9, .03, .1), "ink", 0, (0, -14, 0)), box((-.2, -.53, 10.7), (.05, .03, 1), "red", 0, (0, 30, 0))
    return {"ground": None}


def pipes():
    """Down the wall and round a valve."""
    sweep(soft([(-1, -.5, 0), (-1, -.5, 10), (-1.8, -.5, 11), (-1.8, -.5, 16)], .6, 2), .32, "steel", 8)
    sweep([(0, -.4, 0), (0, -.4, 16)], .22, "copper", 6), sweep([(.8, -.45, 0), (.8, -.45, 16)], .26, "darkred", 6)
    for z in (2.2, 8.2, 13.4):
        box((-.1, -.2, z), (2.8, .4, .24), "charcoal", 0)
    cyl((-1, -.5, 5), .5, .5, "gunmetal", b=.06, n=10), torus((-1, -1.35, 5), .55, .09, "red", UP, 12, 5), cyl((-1, -.95, 5), .1, .8, "chrome", UP, 0, 6), box((-1, -1.35, 5), (1.0, .1, .1), "red", 0)
    cyl((.8, -.85, 7), .42, .2, "ceramic", UP, .04, 12), box((.85, -.98, 7.1), (.05, .03, .3), "red", 0, (0, 30, 0))
    return {"ground": 0}


def grille():
    box((0, -.12, 13.2), (4.6, .24, 2), "charcoal", .05, seg=1)
    for k in range(5):
        box((0, -.28, 12.5 + k * .36), (4.1, .2, .1), "steel", 0, (28, 0, 0))
    return {"ground": None}


def phone():
    box((0, -.25, 5.4), (1.2, .5, 2), "red", .1, seg=1), box((-.25, -.62, 5.6), (.34, .3, 1.5), "ink", .06, seg=1), sweep(curve([(-.25, -.6, 4.9), (-.6, -.5, 4), (0, -.4, 3.7), (.2, -.3, 4.5)], 3), .05, "ink", 4)
    for i in range(3):
        for j in range(3):
            box((.15 + i * .2, -.52, 5.2 + j * .24), (.13, .05, .15), "cream", 0)
    box((0, -.1, 7), (1.6, .1, .7), "yellow", 0), text("HELP?", (0, -.17, 7), .38, "ink", depth=.02)
    return {"ground": None}


def shutter():
    """The loading gate at the back of the dock, 18 wide and 13 high. Shut, and something once tried it."""
    for k in range(13):
        box((0, -.2, .6 + k * .95), (16.6, .3, .86), "steel" if k % 2 else "stone", 0)
    for s in (-1, 1):
        box((s * 8.7, -.4, 6.7), (1, .8, 13.4), "gunmetal", .08, seg=1), hazard(s * 8.7, 2, .8, 3.4, -.84, 1, lean=1), box((s * 5.6, -.9, 1.1), (1.6, 1, 2), "rubber", .1, seg=1)
    box((0, -.7, 13.5), (19, 1.6, 2), "charcoal", .15, seg=1), cyl((-6.6, -1.7, 13.4), .5, .5, "g_red", UP, 0, 12), cyl((6.6, -1.7, 13.4), .5, .5, "g_yellow", UP, 0, 12)
    with at((3, -.45, 6.8), (0, 0, 0)):
        for k in range(3):                                                 # claw marks
            plate([(-.12, -2), (.12, -1.8), (.05, 1.8), (-.05, 2)], .04, "ink", (k * .7, 0, 0), (90, 0, 0), b=0)
    text("DOCK 7", (-3.4, -.4, 8.6), 1.7, "yellow", depth=.03)
    return {"ground": 0}


MODELS = {
    "Pillar": pillar, "Siren": siren, "WallTrim": wall_trim, "HighWindow": high_window, "FrameWide": frame_wide, "FrameDoor": frame_door, "ExitWide": exit_wide, "ExitDoor": exit_door, "Arrow": arrow,
    "Truss": truss, "Duct": duct, "Tray": tray, "LampCase": lamp, "Cooler": cooler, "SignFrame": sign,
    "IconBakery": icon(bread), "IconFreezers": icon(snow), "IconButcher": icon(fish), "IconProduce": icon(apple), "IconAisles": icon(tin), "IconCheckouts": icon(trolley_icon), "IconWarehouse": icon(crate_icon), "IconDock": icon(truck_icon),
    "WallExtinguisher": extinguisher, "WallHose": hose, "WallFuses": fuses, "WallBoard": board, "WallPosterStaff": poster("snow", poster_month), "WallPosterQuiet": poster("noteY", poster_quiet), "WallPosterSale": poster("blue", poster_sale),
    "WallCamera": camera, "WallClock": clock, "WallPipes": pipes, "WallGrille": grille, "WallPhone": phone, "DockGate": shutter,
}
import detail  # noqa: E402
MODELS["Cooler"] = detail.dressed(MODELS["Cooler"], detail.cooler)
MODELS["HighWindow"] = detail.dressed(MODELS["HighWindow"], detail.high_window)
MODELS["FrameDoor"] = detail.dressed(MODELS["FrameDoor"], detail.frame_door)
MODELS["FrameWide"] = detail.dressed(MODELS["FrameWide"], detail.frame_wide)
MODELS["ExitDoor"] = detail.dressed(MODELS["ExitDoor"], detail.exit_door)
MODELS["ExitWide"] = detail.dressed(MODELS["ExitWide"], detail.exit_wide)
MODELS["DockGate"] = detail.dressed(MODELS["DockGate"], detail.dock_gate)
MODELS["Pillar"] = detail.dressed(MODELS["Pillar"], detail.pillar)
if __name__ == "__main__":
    run(MODELS)
