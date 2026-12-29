"""Inside of the crew's capsule. Uses the Boss's Desk kit: 1 unit is 1 stud, Z up, front -Y.

The room is 22 wide, 14 deep and 11 high with its origin in the middle of the floor. The door is at -Y, the window at +Y.
CapFloor to CapConsole are modelled in place. CapSeat, CapLocker, CapCargo and CapDoor stand on their own origin and face -Y.
The plain parts from CapsuleService stay inside as solid cores, so every skin is a little bigger than its core.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

WIN = (0, 6.9, 7.4, 5.6)        # x, height, width, height of the window opening


def panels(x0, x1, z0, z1, n, m, y=7, t=.16, gap=.1):
    """A row of padded wall plates on the back wall."""
    w = (x1 - x0) / n
    for i in range(n):
        box((x0 + w * (i + .5), y - t / 2, (z0 + z1) / 2), (w - gap, t, z1 - z0 - gap), m, .07, seg=1)


def rail(x0, x1, z, y=7, m="gunmetal"):
    box(((x0 + x1) / 2, y - .17, z), (x1 - x0, .34, .3), m, .08, seg=1)


def pipe(pts, r, m, clamps=()):
    sweep(soft(pts, .5, 2), r, m, 6)
    for c, rot in clamps:
        tube(c, r, r + .09, .3, "steel", rot, 0, 8)


def frame(x, z, w, h, grow, d, m, y=7, r=.5, b=.12):
    """Thick picture frame hanging on the back wall around a w by h opening."""
    bm = rbox_bm((w + 2 * grow, h + 2 * grow, d), r, b, 3, 2)
    cut = rbox_bm((w, h, d + 2), max(r - grow * .5, .08), 0, 3)
    bmesh.ops.translate(cut, vec=(0, 0, -1), verts=cut.verts)
    with at((x, y, z), (90, 0, 0)):
        emit(carve(bm, [(cut, 0)]), m)


def screws(x, z, w, h, y, r=.1, m="chrome"):
    for a in (-1, 1):
        for c in (-1, 1):
            cyl((x + a * w / 2, y, z + c * h / 2), r, .08, m, (90, 0, 0), .02, 8)


# --- the room ----------------------------------------------------------------------------------------

def floor():
    for i in range(5):
        for j in range(4):
            box((-8.8 + i * 4.4, 5.1 - j * 3.3, 0), (4.3, 3.2, .09), "charcoal" if (i + j) % 2 else "gunmetal", .03, seg=1)
    for i in range(16):                                         # grip ribs down the middle
        box((0, 5.6 - i * .72, .06), (3.6, .2, .05), "steel", .02, seg=1)
    for k in range(13):                                         # hazard strip at the door
        plate([(-5 + k * .8, 0), (-4.6 + k * .8, 0), (-4.2 + k * .8, .8), (-4.6 + k * .8, .8)], .08, "yellow", (0, -6.95, .02), b=0)
    box((0, -6.55, .01), (10.6, .95, .08), "ink", 0)
    for s in (-1, 1):
        box((s * 8, .2, .05), (.16, 9.6, .07), "g_mint", 0)
        box((s * 8, .2, .03), (.4, 10, .07), "steel", .02, seg=1)
    return {"ground": None}


def back():
    x, z, w, h = WIN
    for s in (-1, 1):
        for a, b, n in ((s * 3.95, s * 10.9, 2),):
            lo, hi = min(a, b), max(a, b)
            panels(lo, hi, .1, 3.3, 3, "teal")
            panels(lo, hi, 3.6, 9.9, n, "cream")
            rail(lo, hi, 3.45)
            rail(lo, hi, 10.05)
        # the two boards
        frame(s * 6.35, 6, 3.6, 5, .34, .42, "gunmetal", r=.35)
        screws(s * 6.35, 6, 3.94, 5.34, 6.55)
        rbox((s * 6.35, 6.55, 8.78), (2.6, .7, .34), "charcoal", .15, .08, seg=2)
        box((s * 6.35, 6.5, 8.76), (2.1, .4, .06), "g_warm", 0)
        for k in (-.5, 0, .5):                                  # cables up into the ceiling
            pipe([(s * 6.35 + k, 6.75, 9.1), (s * 6.35 + k, 6.75, 9.6), (s * 6.35 + k * 1.8, 6.72, 11)], .09, ("rubber", "red", "yellow")[int(k * 2 + 1)])
        # gauges by the corner
        for k, r in ((0, .55), (1, .4), (2, .4)):
            c = (s * 9.45, 6.78, (8.6, 7.3, 6.2)[k])
            cyl(c, r + .12, .3, "brass", (90, 0, 0), .06, 12), cyl((c[0], 6.61, c[2]), r, .06, "ceramic", (90, 0, 0), 0, 12)
            with at((c[0], 6.56, c[2]), (0, (-40, 25, 70)[k] * s, 0)):
                box((0, 0, r * .35), (.07, .04, r * .75), "red", 0)
        pipe([(s * 9.45, 6.75, 5.7), (s * 9.45, 6.75, 3.6)], .13, "copper"), pipe([(s * 10.4, 6.7, 11), (s * 10.4, 6.7, 3.6)], .2, "brass", [((s * 10.4, 6.7, k), (0, 0, 0)) for k in (4.4, 7, 9.4)])
    panels(-3.95, 3.95, .1, 3.3, 2, "teal")
    # the window: a heavy bolted ring, a rubber seal and a sill
    frame(x, z, w, h, .62, .62, "white", r=.9, b=.2)
    frame(x, z, w - .3, h - .3, .3, .8, "rubber", r=.6, b=.08)
    for k in range(7):
        for c in (-1, 1):
            cyl((x - 3.6 + k * 1.2, 6.33, z + c * (h / 2 + .32)), .14, .14, "steel", (90, 0, 0), 0, 6)
    for k in range(5):
        for c in (-1, 1):
            cyl((x + c * (w / 2 + .32), 6.33, z - 2.2 + k * 1.1), .14, .14, "steel", (90, 0, 0), 0, 6)
    rail(-3.95, 3.95, 10.35)
    rbox((0, 6.45, 3.55), (8.6, 1.1, .3), "gunmetal", .2, .1, seg=2)
    return {"ground": None}


def side(s):
    """Wall behind the seats and lockers. Built like the back wall, then turned."""
    def build():
        with at((0, 0, 0), (0, 0, -s * 90)):                    # its own x runs along the wall, its face looks at the middle
            y = 11
            panels(-6.95, 6.95, .1, 3.3, 5, "teal", y)
            panels(-6.95, 6.95, 3.6, 8.5, 5, "cream", y)
            panels(-6.95, 6.95, 8.75, 10.85, 4, "cream", y)
            rail(-6.95, 6.95, 3.45, y), rail(-6.95, 6.95, 8.62, y)
            for z, r, m in ((9.35, .22, "brass"), (9.95, .16, "copper"), (10.35, .1, "red")):
                pipe([(-6.9, y - .5, z), (6.9, y - .5, z)], r, m, [((k, y - .5, z), (0, 90, 0)) for k in (-5.4, -1.8, 1.8, 5.4)])
            cyl((0, y - .75, 9.35), .5, .14, "red", (90, 0, 0), .04, 12), torus((0, y - .95, 9.35), .55, .09, "red", (90, 0, 0), 16, 6)
            for sy in (5.5, -.1):                               # a reading lamp over each seat
                k = s * sy
                rbox((k, y - .32, 7.25), (1.9, .5, .62), "gunmetal", .2, .1, seg=2)
                box((k, y - .5, 7.22), (1.5, .3, .08), "g_warm", 0)
                bolts([(k - .75, y - .6, 7.56), (k + .75, y - .6, 7.56)], "chrome", .08)
        return {"ground": None}
    return build


def front():
    y = -7
    for s in (-1, 1):
        with at((0, 0, 0), (0, 0, 180)):
            lo, hi = (5.75, 10.95) if s > 0 else (-10.95, -5.75)
            panels(lo, hi, .1, 6.4, 2, "teal"), panels(lo, hi, 6.6, 10.85, 2, "cream")
        rbox((s * 5.38, y + .3, .05), (.72, .62, 9), "charcoal", .14, .1, seg=2)       # door posts
        for k in range(6):
            plate([(-.3, 0), (.3, .5), (.3, 1.0), (-.3, .5)], .05, "yellow", (s * 5.38, y + .6, .7 + k * 1.4), (90, 0, 180), b=0)
        frame_c = (s * 8.35, 8.75)
        with at((0, 0, 0), (0, 0, 180)):                        # a poster frame above each cargo shelf
            frame(-frame_c[0], frame_c[1], 3.9, 2.7, .16, .3, "woodD", r=.12, b=.05)
    rbox((0, y + .3, 9), (11.5, .62, .7), "charcoal", .14, .1, seg=2)
    rbox((0, y + .42, 9.72), (6.6, .7, 1.1), "gunmetal", .25, .12, seg=3)
    box((0, y + .64, 9.12), (9.6, .1, .2), "g_state", 0)
    for s in (-1, 1):
        ball((s * 4.3, y + .55, 10.3), (.42, .42, .42), "g_state", n=10), tube((s * 4.3, y, 10.3), .44, .6, .45, "steel", (-90, 0, 0), .05, 14)
    return {"ground": None}


def ceiling():
    with at((0, 0, 11), (180, 0, 0)):                           # built upwards, hung upside down
        for i in range(4):
            for j in range(2):
                box((-8.25 + i * 5.5, -3.5 + j * 7, .08), (5.35, 6.85, .16), "cream", .05, seg=1)
        for x in (-8.2, 0, 8.2):
            box((x, 0, .27), (.8, 13.9, .55), "gunmetal", .12, seg=1)
        for s in (-1, 1):                                       # lamp troughs
            frame_bm = rbox_bm((7.9, 1.9, .55), .4, .14, 2, 1)
            cut = rbox_bm((7.1, 1.1, 2), .2, 0, 2)
            bmesh.ops.translate(cut, vec=(0, 0, -.5), verts=cut.verts)
            with at((s * 5, 0, 0)):
                emit(carve(frame_bm, [(cut, 0)]), "white")
                for k in (-2.2, 0, 2.2):
                    box((k, 0, .52), (.14, 1.3, .1), "steel", 0)
        for y in (-3.9, 4.1):                                   # ducts and grab rails with straps
            box((0, y, .52), (21.8, 1.3, .85), "steel", .16)
            for x in (-6, -3, 3, 6):
                box((x, y, .55), (.24, 1.5, .98), "gunmetal", 0)
        for y in (-1.9, 1.9):
            sweep([(-7.6, y, 0), (-7.6, y, 1.05), (7.6, y, 1.05), (7.6, y, 0)], .12, "chrome", 6)
            for x in (-5.6, -2.2, 2.2, 5.6):
                box((x, y, 1.45), (.24, .1, .85), "rubber", 0), torus((x, y, 2.15), .36, .09, "yellow", (90, 0, 0), 12, 4)
    return {"ground": None}


# --- furniture ---------------------------------------------------------------------------------------

def console():
    c = 5.75
    rbox((0, c, 0), (7.3, 2.5, .5), "gunmetal", .25, .1, seg=2)
    rbox((0, c, .4), (7.16, 2.56, 2.24), "charcoal", .3, .14, seg=3)
    for s in (-1, 1):
        x = s * 1.75
        bm = rbox_bm((3.36, 2.12, .3), .3, .08, 3)              # a guard around each big button
        cut = rbox_bm((3.04, 1.74, 2), .12, 0, 2)
        bmesh.ops.translate(cut, vec=(0, 0, -.5), verts=cut.verts)
        with at((x, 5.8, 2.6)):
            emit(carve(bm, [(cut, 0)]), "yellow")
        with at((x, 4.44, 1.5), (90, 0, 0)):                    # and around its sign
            bm = rbox_bm((3.44, 1.36, .14), .12, .04, 2)
            cut = rbox_bm((3.16, 1.06, 2), .06, 0, 2)
            bmesh.ops.translate(cut, vec=(0, 0, -.5), verts=cut.verts)
            emit(carve(bm, [(cut, 0)]), "steel")
        cyl((s * 3.25, 4.4, .55), .16, .1, "chrome", (90, 0, 0), .03, 8)
    # the travel lever between the buttons, and lamps nobody has explained
    rbox((0, 5.8, 2.6), (.36, 1.5, .12), "ink", .08, .03, seg=2)
    sweep([(0, 6.3, 2.65), (0, 6.12, 3.0)], .07, "chrome", 8), ball((0, 6.1, 3.08), .16, "red", n=12)
    for k, g in enumerate(("g_red", "g_warm", "g_mint", "g_cyan")):
        cyl((-.09 + (k % 2) * .18, 4.45, .95 + (k // 2) * .3), .09, .1, g, (90, 0, 0), 0, 8)
    vent((0, 4.44, .62), 1.4, .32, 2, "ink")
    for s in (-1, 1):
        pipe([(s * 3.7, 6.1, .7), (s * 4.3, 6.3, .7), (s * 4.5, 6.8, 1.6), (s * 4.5, 6.8, 3.3)], .16, "rubber", [((s * 4.5, 6.8, 2.6), (0, 0, 0))])
    # on the window sill: a mug, a cactus and a duck that has seen things
    with at((-2.9, 6.3, 3.85)):
        lathe([(0, .04), (.25, .04), (.27, 0), (.3, .05), (.3, .62), (.25, .62), (.25, .5), (0, .5)], ["ceramic"] * 5 + ["ceramic", "coffee"], n=14)
        torus((.38, 0, .32), .17, .05, "ceramic", (90, 0, 0), 10, 6)
    with at((2.95, 6.3, 3.85)):
        lathe([(0, 0), (.24, 0), (.32, .42), (.36, .42), (.36, .54), (.28, .54), (.26, .46), (0, .46)], ["copper"] * 6 + ["soil"], n=12)
        ball((0, 0, .85), (.2, .2, .45), "leafA", n=10), ball((.24, 0, .85), (.1, .1, .2), "leafB", (0, 25, 0), 8), ball((0, 0, 1.32), (.09, .09, .07), "pink", n=8)
    with at((2.1, 6.2, 3.85), (0, 0, 28)):
        ball((0, 0, .22), (.26, .34, .22), "yellow", n=12), ball((0, -.18, .52), .19, "yellow", n=12), ball((0, -.4, .5), (.1, .12, .04), "orange", n=8)
        for s in (-1, 1):
            ball((s * .09, -.33, .59), .035, "ink", n=6)
    return {"ground": 0}


def seat():
    rbox((0, .1, 0), (2.9, 2.6, .22), "gunmetal", .3, .08, seg=2)
    rbox((0, .15, .2), (2.68, 2.46, 1.36), "charcoal", .35, .12, seg=2)
    for s in (-1, 1):
        cyl((s * .75, -1.15, .75), .2, .9, "chrome", b=.05, n=10)
        rbox((s * 1.28, .05, 1.35), (.34, 2.5, .95), "gunmetal", .14, .1, seg=2)      # arm rests
        rbox((s * 1.28, -.25, 2.26), (.4, 1.7, .22), "leather", .14, .08, seg=2)
    rbox((0, -.12, 1.45), (2.24, 2.2, .47), "red", .3, .16, seg=3)                    # cushion
    box((0, -.12, 1.93), (.08, 1.7, .03), "darkred", 0)
    with at((0, 1.2, 1.5), (-3, 0, 0)):                                                # shell and padding of the back
        rbox((0, .12, 0), (2.86, .62, 4.55), "gunmetal", .22, .16, seg=2)
        for k, h in enumerate((1.35, 1.25)):
            rbox((0, -.32, .42 + k * 1.42), (2.1, .42, h), "red", .16, .14, seg=2)
        rbox((0, -.36, 3.3), (1.5, .46, .95), "darkred", .18, .15, seg=2)
        for s in (-1, 1):
            rbox((s * 1.14, -.3, .4), (.36, .62, 2.7), "darkred", .14, .12, seg=2)
            sweep([(s * .42, -.3, 4.2), (s * .5, -.62, 3.2), (s * .56, -.62, 1.4), (s * .2, -.72, .75)], .13, "yellow", section=[(-1, -.25), (1, -.25), (1, .25), (-1, .25)])
        rbox((0, -.78, .52), (.62, .2, .5), "chrome", .1, .06, seg=2), box((0, -.9, .78), (.26, .06, .2), "red", .03, seg=1)
    return {"ground": 0}


def locker():
    rbox((0, 0, 0), (2.5, 2.6, .35), "gunmetal", .12, .06, seg=1)
    rbox((0, 0, .3), (2.46, 2.56, 7.3), "mint", .16, .12, seg=2)
    y = -1.28
    rbox((0, y, .55), (2.16, .12, 4.95), "mint", .1, .04, rot=(0, 0, 0), seg=2, bseg=1)
    box((0, y - .02, 3.02), (1.86, .12, 4.4), "teal", .04, seg=1), box((0, y - .06, 3.02), (1.72, .12, 4.24), "mint", .04, seg=1)
    for k in range(4):
        with at((0, y - .1, 4.5 - k * .24), (35, 0, 0)):
            box((0, 0, 0), (1.2, .2, .05), "teal", 0)
    rbox((-.7, y - .16, 2.7), (.3, .3, 1.3), "charcoal", .1, .08, seg=2), rbox((-.7, y - .32, 2.95), (.2, .2, .8), "chrome", .08, .06, seg=2)
    for z in (1.2, 4.9):
        cyl((1.12, y - .02, z), .11, .5, "steel", b=.03, n=8)
    box((.35, y - .13, 1.5), (.8, .03, .6), "noteY", 0, (0, 9, 0)), box((.5, y - .14, 2.1), (.55, .03, .4), "red", 0, (0, -7, 0))
    with at((0, 0, 0)):                                         # rim around the name plate
        bm = rbox_bm((2.3, 1.2, .2), .1, .05, 2)
        cut = rbox_bm((2.08, .98, 2), .04, 0, 2)
        bmesh.ops.translate(cut, vec=(0, 0, -.5), verts=cut.verts)
        with at((0, y + .02, 6.2), (90, 0, 0)):
            emit(carve(bm, [(cut, 0)]), "charcoal")
    rbox((-.3, .1, 7.6), (1.5, 1.7, .75), "tan", .06, .04, rot=(0, 0, 8), seg=1), box((-.3, .1, 8.36), (.3, 1.72, .03), "crust", 0, (0, 0, 8))
    return {"ground": 0}


def cargo():
    w, d = 5.5, 2.2
    for s in (-1, 1):
        for y in (-.95, .95):
            box((s * 2.68, y, 3.4), (.26, .26, 6.8), "charcoal", .05, seg=1)
        for z in (2.1, 5.3):
            box((s * 2.68, 0, z), (.12, 1.8, .2), "charcoal", .03, seg=1)
        with at((s * 2.68, 0, 3.7), (58 * 1, 0, 0)):
            box((0, 0, 0), (.1, .14, 3.0), "steel", .02, seg=1)
    for k in range(9):
        box((-2.4 + k * .6, .98, 3.1), (.34, .16, 5.8), "yellow", .05, seg=1)
    box((0, 1.0, 3.1), (5.3, .1, 5.9), "yellow", 0)
    for z in (.7, 3.5):
        rbox((0, 0, z - .19), (w, d + .06, .38), "yellow", .1, .05, seg=1)
        for k in range(9):                                      # striped front edge
            plate([(0, 0), (.3, 0), (.5, .3), (.2, .3)], .04, "ink", (-2.6 + k * .58, -1.13, z - .15), (90, 0, 0), b=0)
    for x in (-1.2, 1.3):                                       # a strap that holds nothing yet
        sweep([(x, -1.2, 6.0), (x, -1.18, 5.2), (x + .1, -1.2, 4.6)], .1, "red", section=[(-1, -.2), (1, -.2), (1, .2), (-1, .2)])
        box((x + .1, -1.22, 4.5), (.34, .12, .3), "chrome", .04, seg=1)
    box((0, -1.02, 6.0), (5.3, .22, .22), "charcoal", .05, seg=1)
    rbox((0, .82, 6.0), (5.5, .34, 1.2), "charcoal", .1, .06, seg=2)
    return {"ground": 0}


def door():
    """One leaf, 5 wide and 9 high, the same from both sides."""
    for t in (0, 180):
        with at((0, 0, 0), (0, 0, t), (1, .62, 1)):
            rbox((0, -.16, .05), (4.96, .4, 8.9), "steel", .12, .08, seg=1)
            y = -.4
            rbox((0, y, .5), (4.3, .16, 2.9), "gunmetal", .2, .05, seg=2, bseg=1)
            rbox((0, y, 7.0), (4.3, .16, 1.5), "gunmetal", .2, .05, seg=2, bseg=1)
            box((0, y + .02, 3.85), (4.9, .12, .5), "ink", 0)
            for k in range(6):
                plate([(-2.4 + k * .8, 0), (-2.0 + k * .8, 0), (-1.75 + k * .8, .5), (-2.15 + k * .8, .5)], .04, "yellow", (0, y - .02, 3.6), (90, 0, 0), b=0)
            tube((0, y + .06, 5.55), .72, 1.0, .26, "white", (90, 0, 0), .06, 20), cyl((0, y, 5.55), .74, .06, "g_cyan", (90, 0, 0), 0, 20)
            bolts([(.86 * cos(rad(60 * k)), y - .2, 5.55 + .86 * sin(rad(60 * k))) for k in range(6)], "chrome", .07)
            rbox((1.75, y - .12, 1.5), (.3, .3, 1.7), "yellow", .1, .08, seg=2)
    return {"ground": None}


if __name__ == "__main__":
    run({"CapFloor": floor, "CapBack": back, "CapSideL": side(-1), "CapSideR": side(1), "CapFront": front, "CapCeiling": ceiling,
         "CapConsole": console, "CapSeat": seat, "CapLocker": locker, "CapCargo": cargo, "CapDoor": door})
