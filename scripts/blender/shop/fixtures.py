"""The big furniture. Every piece fills the box the generator reserves for it: long along X, front -Y, standing on z = 0.

Uses the Boss's Desk kit: 1 unit is 1 stud, Z up.
"""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk")]
from kit import *  # noqa: F403
import detail  # noqa: E402

UP = (90, 0, 0)


# --- cold --------------------------------------------------------------------------------------------

def chest(stock, opened):
    """Chest freezer, 18 by 5 by 4, two rows of sliding lids over a lit tub."""
    def make():
        box((0, 0, .3), (17.6, 4.6, .6), "ink", 0)
        for s in (-1, 1):
            box((0, s * 2.2, 1.9), (18, .6, 2.7), "white", .1, seg=1), box((0, s * 2.52, 2.3), (17.4, .06, .3), "blue", 0), box((0, s * 2.52, 1.1), (17.4, .06, .8), "stone", 0)
            box((s * 8.7, 0, 1.9), (.6, 5, 2.7), "white", .1, seg=1), box((s * 9.02, 0, 1.9), (.05, 3.4, 1.4), "blue", 0)
            box((0, s * 1.84, 2.95), (16.8, .1, .12), "g_cyan", 0)
            for k in range(5):
                box((-6 + k * 3, s * 2.53, 1.1), (1.8, .08, .1), "ink", 0)
        box((0, 0, 3.32), (17.8, .4, .24), "steel", 0)
        for s in (-1, 1):
            box((0, s * 2.3, 3.32), (18, .4, .24), "steel", 0), box((s * 8.8, 0, 3.32), (.4, 5, .24), "steel", 0)
        box((0, 0, 1.5), (16.8, 3.8, .1), "snow", 0)
        for x in (-4.2, 4.2):
            box((x, 0, 2.2), (.12, 3.8, 1.4), "steel", 0)
        for k in range(26):
            x, y = rnd.uniform(-8, 8), rnd.choice((-1, 1)) * rnd.uniform(.4, 1.4)
            stock(x, y, 1.75 + rnd.uniform(0, .5))
        for i in range(6):
            for s in (-1, 1):
                if (i, s) == opened:
                    with at((-7.3 + i * 2.92, s * 2.2, 4.3), (s * 74, 0, 0)):                 # a lid left up
                        box((0, 0, 0), (2.8, 1.9, .08), "glass", 0), box((0, .9, 0), (2.9, .16, .16), "steel", 0), box((0, -.9, 0), (2.9, .16, .16), "steel", 0)
                    continue
                box((-7.3 + i * 2.92, s * 1.1, 3.46), (2.8, 1.9, .06), "glass", 0), box((-7.3 + i * 2.92 + 1.4, s * 1.1, 3.48), (.12, 1.9, .12), "steel", 0), box((-7.3 + i * 2.92, s * 1.7, 3.56), (.9, .14, .12), "red", 0)
        box((0, 0, 3.75), (6, .3, .7), "blue", .05, seg=1)
        for k in range(14):
            lathe([(0, -rnd.uniform(.2, .6)), (.1, 0)], "snow", (rnd.uniform(-8.8, 8.8), rnd.choice((-1, 1)) * 2.55, 3.2), n=4)
    return make


def peas(x, y, z):
    """Frozen things of four kinds: bags of peas, boxes of fish fingers, round tubs and ice lollies."""
    with at((x, y, z + .3), (rnd.uniform(-12, 12), rnd.uniform(-12, 12), rnd.uniform(0, 90))):
        kind = rnd.randrange(4)
        if kind == 0:
            box((0, 0, 0), (1.3, .95, .36), rnd.choice(("green", "lettuce")), .14, seg=1)
            for k in (-.3, 0, .3):
                box((k, k * .4, .2), (.2, .2, .03), "leafB", 0)
        elif kind == 1:
            box((0, 0, 0), (1.4, .9, .4), rnd.choice(("orange", "blue")), 0), box((0, 0, .21), (1.0, .55, .03), "cream", 0)
            for k in (-.3, 0, .3):
                box((k, 0, .24), (.18, .45, .03), "crust", 0)
        elif kind == 2:
            m = rnd.choice(("pink", "violet", "cream"))
            cyl((0, 0, .05), .52, .6, m, b=0, n=9), cyl((0, 0, .4), .56, .12, "white", b=0, n=9), cyl((0, 0, .47), .24, .03, m, b=0, n=6)
        else:
            for k, m in enumerate(("red", "yellow", "teal")):
                box((-.36 + k * .36, .1, 0), (.3, .8, .22), m, 0), box((-.36 + k * .36, -.42, 0), (.09, .3, .08), "woodL", 0)


def pizzas(x, y, z):
    with at((x, y, z + .3), (rnd.uniform(-14, 14), rnd.uniform(-14, 14), rnd.uniform(0, 90))):
        kind = rnd.randrange(5)
        if kind < 3:
            box((0, 0, 0), (1.5, 1.5, .2), ("red", "cream", "teal")[kind], 0), cyl((0, 0, .13), .55, .06, "cheese", b=0, n=10), cyl((.15, .1, .17), .14, .04, "tomato", b=0, n=6), cyl((-.2, -.1, .17), .14, .04, "tomato", b=0, n=6)
        elif kind == 3:
            for k, m in enumerate(("pink", "noteB")):
                cyl((-.4 + k * .8, 0, .1), .4, .6, m, b=0, n=9), cyl((-.4 + k * .8, 0, .45), .43, .12, "white", b=0, n=9)
        else:
            box((0, 0, 0), (1.5, 1.1, .45), "violet", 0), box((0, 0, .235), (1.2, .8, .03), "cream", 0)
            for k in (-.35, 0, .35):
                ball((k, 0, .27), (.16, .3, .08), "crust", n=8)


def glass_fridge(fill, glow):
    """Upright cabinet with glass doors on both long sides, 8 by 6 by 9."""
    def make():
        box((0, 0, .5), (8, 6, 1), "charcoal", .08, seg=1), box((0, 0, 8.3), (8, 6, 1.4), "charcoal", .1, seg=1), box((0, 0, 4.6), (7.6, .2, 7), "white", 0)
        for s in (-1, 1):
            box((s * 3.85, 0, 4.4), (.3, 5.8, 7), "gunmetal", 0)
            box((0, s * 3.02, 8.4), (6.6, .06, .7), glow, 0)
            for x in (-3.6, 0, 3.6):
                box((x, s * 2.8, 4.4), (.24, .3, 6.7), "steel", 0)
            for x in (-1.8, 1.8):
                box((x, s * 2.84, 4.4), (3.3, .06, 6.4), "glass", 0), box((x - 1.3, s * 3.02, 4.5), (.14, .24, 2), "chrome", 0)
            box((0, s * 2.3, 7.5), (7.2, .16, .12), glow, 0)
            for x in (-3.3, 3.3):
                box((x, s * 2.4, 4.4), (.1, .1, 6.2), glow, 0)
            for z in (1.1, 3.3, 5.5):
                box((0, s * 1.4, z), (7.3, 2.4, .1), "steel", 0)
                with at((0, s * 1.6, z + .06), (0, 0, 0 if s < 0 else 180)):
                    fill()
        for k in range(4):
            box((-1.8 + k * 1.2, 0, 9.04), (.7, 3, .12), "ink", 0)
    return make


SHELF = {"drinks": 0, "meats": 0}


def drinks():
    """Every shelf holds another kind: bottles, two tiers of cans, milk, juice boxes."""
    kind = ("bottle", "can", "milk", "juice", "bottle", "can")[SHELF["drinks"] % 6]
    SHELF["drinks"] += 1
    c = rnd.choice(("red", "green", "blue", "orange"))
    for i in range(8):
        x = -3.1 + i * .88
        if kind == "bottle":
            lathe([(.3, 0), (.3, 1.05), (.12, 1.4), (.12, 1.65), (0, 1.65)], [c, c, "white", "white"], (x, -.4, 0), n=6), lathe([(.315, .3), (.315, .75)], "cream", (x, -.4, 0), n=6)
        elif kind == "can":
            for k in range(2):
                m = ("red", "teal", "yellow")[(i // 2 + k) % 3]
                lathe([(.34, 0), (.34, .76), (0, .76)], [m, "chrome"], (x, -.4, k * .8), n=7)
        elif kind == "milk":
            box((x, -.4, .55), (.62, .62, 1.1), "white", 0), box((x, -.4, .5), (.64, .64, .34), "blue", 0)
            plate([(-.31, 0), (.31, 0), (0, .34)], .6, "white", (x, -.1, 1.1), UP, b=0), box((x, -.4, 1.48), (.1, .56, .12), "blue", 0)
        else:
            m = ("orange", "yellow", "pink", "green")[i % 4]
            box((x, -.4, .62), (.66, .55, 1.24), m, 0), box((x, -.69, .62), (.44, .04, .6), "cream", 0), cyl((x, -.72, .66), .14, .05, "orange", UP, 0, 6)


def meats():
    """Trays of different things: steak, sausages, cheese, eggs, yoghurt."""
    shelf = SHELF["meats"]
    SHELF["meats"] += 1
    for i in range(4):
        kind = (i + shelf * 2) % 5
        with at((-2.6 + i * 1.75, -.2, .1)):
            box((0, 0, .1), (1.4, 1.5, .2), "ink" if kind < 2 else "cream", 0)
            if kind == 0:
                ball((0, 0, .3), (.55, .6, .2), rnd.choice(("red", "darkred")), n=7), box((.1, -.1, .5), (.5, .14, .06), "snow", 0, (0, 0, 30))
            elif kind == 1:
                for k in range(3):
                    sweep([(-.4 + k * .4, -.55, .32), (-.37 + k * .4, -.3, .38), (-.37 + k * .4, .3, .38), (-.4 + k * .4, .55, .32)], .16, "tomato", 4)
            elif kind == 2:
                plate([(-.6, -.5), (.6, -.2), (-.6, .55)], .62, "cheese", (0, 0, .2), b=0)
                for x, y in ((-.3, -.1), (-.05, -.2), (-.4, .2)):
                    cyl((x, y, .83), .1, .03, "crust", b=0, n=6)
            elif kind == 3:
                box((0, 0, .34), (1.3, 1.0, .28), "tan", 0)
                for x in (-.4, 0, .4):
                    for y in (0,):
                        ico((x, y, .58), (.19, .38, .22), "cream", 1)
            else:
                for x in (-.34, .34):
                    for y in (-.34, .34):
                        m = ("pink", "violet", "noteB", "yellow")[(x > 0) * 2 + (y > 0)]
                        cyl((x, y, .52), .28, .62, m, b=0, n=6)


# --- tills, counters, ovens --------------------------------------------------------------------------

def till():
    """Checkout, 10 long, 4 deep, 3.3 high plus screen. The cashier stood at the back, +Y."""
    plate([(-5, -1.7), (4.4, -1.7), (5, -1.1), (5, 1.4), (4.4, 1.9), (-5, 1.9)], 2.7, "charcoal", (0, 0, .2), b=.1, seg=1), box((0, 0, .15), (9.4, 3.2, .3), "ink", 0)
    plate([(-5.1, -2), (4.5, -2), (5.1, -1.3), (5.1, 1.5), (4.5, 2), (-5.1, 2)], .4, "steel", (0, 0, 2.9), b=.1, seg=1)
    plate([(-4.4, 0), (2.4, .55), (2.4, .9), (-4.4, .35)], .07, "g_cyan", (0, -1.68, 1.1), UP, b=0)
    box((-1.6, -.2, 3.32), (6, 2.6, .08), "rubber", 0)
    for k in range(12):
        box((-4.4 + k * .5, -.2, 3.37), (.08, 2.6, .03), "gunmetal", 0)
    for y in (-1.6, 1.2):
        box((-1.6, y, 3.45), (6.2, .16, .3), "steel", 0)
    cyl((-4.7, -.2, 3.2), .26, 2.6, "steel", UP, 0, 8), box((2.4, -.2, 3.36), (1.5, 1.8, .1), "ink", 0), box((2.4, -.2, 3.43), (.9, 1.1, .04), "g_red", 0)
    box((2.3, 1.2, 3.8), (1.6, 1, 1.2), "gunmetal", .08, seg=1)
    with at((2.3, 1.1, 5.1), (12, 0, 0)):
        box((0, 0, 0), (2.4, .5, 1.8), "charcoal", .12, seg=1), box((0, -.27, 0), (2, .05, 1.4), "g_cyan", 0), box((0, .27, 0), (2, .05, 1.4), "screen", 0)
    with at((3.9, .6, 3.4), (24, 0, 0)):
        box((0, 0, .1), (1.2, 1.1, .3), "charcoal", .06, seg=1)
        for i in range(3):
            for j in range(3):
                box((-.36 + i * .36, -.34 + j * .3, .28), (.26, .22, .08), ("red", "yellow", "orange")[i], 0)
    box((-.6, -.5, 3.7), (1.0, .7, .6), "red", 0, (0, 0, 14)), box((-2.4, .1, 3.66), (.7, .9, .55), "teal", 0, (0, 0, -20)), box((-3.4, -.4, 3.5), (2.4, .2, .2), "yellow", 0, (0, 0, 88))
    for k in range(3):                                                      # sweets at the height of a child
        box((-3.4 + k * 1.5, -1.9, 1.9), (1.2, .36, .1), "steel", 0)
        for j in range(4):
            box((-3.8 + k * 1.5 + j * .28, -1.95, 2.1), (.22, .26, .3), rnd.choice(("pink", "yellow", "green", "violet")), 0)


def lane(open_):
    """The pole with the lane light, standing on the till."""
    def make():
        cyl((0, 0, 3), .18, 6, "steel", b=0, n=8), box((0, 0, 6.9), (1.9, 1.9, 1.9), "g_mint" if open_ else "g_red", .12, seg=1)
        for z in (5.9, 7.9):
            box((0, 0, z), (2.1, 2.1, .16), "charcoal", 0)
        for turn in range(4):
            with at((0, 0, 6.9), (0, 0, turn * 90)):
                text("OPEN" if open_ else "SHUT", (0, -.99, 0), .56, "ink", (90, 0, 0), .02)
    return make


def counter(goods, glow, front):
    """Serving counter, 16 by 4 by 4, glass towards the customer at -Y."""
    def make():
        box((0, .2, 1.1), (16, 3.6, 2.2), front, .08, seg=1), box((0, .1, .2), (15.6, 3.9, .4), "ink", 0), box((0, .2, 2.3), (16.2, 3.9, .3), "steel", .05, seg=1)
        for k in range(8):
            box((-7 + k * 2, -1.62, 1.2), (1.7, .08, 1.3), "cream" if front != "cream" else "white", 0)
        box((0, 1.6, 3.2), (16, .5, 1.7), "gunmetal", 0), box((0, .5, 3.95), (16.2, 2.9, .16), "steel", 0), box((0, -1.0, 3.8), (15.6, .12, .12), glow, 0)
        with at((0, -1.45, 3.2), (-14, 0, 0)):
            box((0, 0, 0), (15.8, .08, 1.6), "glass", 0)
        for x in (-8, -2.7, 2.7, 8):
            box((x, -.1, 3.2), (.14, 3, 1.6), "steel", 0)
        for k in range(3):
            with at((-5.3 + k * 5.3, -.1, 2.46)):
                goods(k)
        box((5.5, 1.2, 4.5), (1.8, 1.4, .9), "white", .08, seg=1), box((5.5, .46, 4.6), (1.2, .06, .4), "g_mint", 0), box((5.5, 1.1, 5), (2, 1.6, .1), "chrome", 0)
        box((-6, 1.4, 4.4), (1, .8, .7), "red", .06, seg=1)
    return make


def pastry(k):
    box((0, 0, .04), (4.9, 2.4, .08), "woodL", 0)
    if k == 0:
        for i in range(8):
            ball((-1.8 + i % 4 * 1.2, -.5 + i // 4 * 1.0, .32), (.5, .4, .28), "crust", n=8)
    elif k == 1:
        for i in range(6):
            with at((-1.9 + i * .76, 0, .3), (0, 0, 8)):
                lathe([(0, -1.1), (.24, -.8), (.28, 0), (.24, .8), (0, 1.1)], "crust", (0, 0, 0), UP, 8)
    else:
        for i in range(4):
            x = -1.6 + i * 1.1
            cyl((x, 0, .34), .46, .5, rnd.choice(("pink", "coffee", "cream")), b=0, n=10), cyl((x, 0, .64), .48, .12, "snow", b=0, n=10), ball((x, 0, .8), .14, "red", n=6)


def fishmonger(k):
    box((0, 0, .1), (4.9, 2.4, .2), "snow", 0)
    for i in range(5):
        ico((rnd.uniform(-2.2, 2.2), rnd.uniform(-1, 1), .22), rnd.uniform(.15, .3), "snow", 1, flat=True)
    if k == 1:
        for i in range(3):
            with at((-1.4 + i * 1.4, 0, .45), (0, 0, 12)):
                ball((0, 0, 0), (.42, 1.0, .24), "glazeL", n=8), plate([(0, 0), (.45, .5), (-.45, .5)], .08, "glaze", (0, .8, 0), b=0), ball((.3, -.7, .1), .1, "snow", n=6)
    else:
        for i in range(4):
            with at((-1.7 + i * 1.15, 0, .36), (0, 0, rnd.uniform(-20, 20))):
                if k == 0:
                    ball((0, 0, 0), (.46, .75, .22), "red", n=8), box((0, .1, .2), (.18, .8, .1), "snow", 0)
                else:
                    for j in range(3):
                        lathe([(0, -.7), (.17, -.55), (.17, .55), (0, .7)], "tomato", (j * .36 - .36, 0, 0), UP, 6)


def oven():
    """Deck oven, 8 by 6 by 9, warm windows on both sides."""
    box((0, 0, 4.4), (8, 5.6, 8.4), "gunmetal", .14, seg=1), box((0, 0, .2), (7.6, 5.2, .4), "ink", 0), box((0, 0, 8.7), (8.2, 6, .5), "charcoal", .1, seg=1)
    for s in (-1, 1):
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            for k in range(3):
                z = 1.6 + k * 2.2
                box((-.6, -2.84, z), (6, .14, 1.7), "steel", 0), box((-.6, -2.94, z), (5.2, .1, 1.1), "g_warm", 0), box((-.6, -3.1, z + .72), (5, .22, .16), "chrome", 0)
                for j in range(3):
                    ball((-2.3 + j * 1.7, -2.98, z - .3), (.55, .08, .3), "crust", n=8)
                box((3.1, -2.86, z), (1.2, .12, 1.7), "charcoal", 0)
                for j in range(2):
                    cyl((3.1, -2.98, z + .4 - j * .75), .24, .16, "red" if j else "chrome", UP, 0, 8)
            box((0, -2.86, 7.7), (7.4, .12, .8), "charcoal", 0), box((2, -2.94, 7.7), (2.2, .06, .5), "g_yellow", 0)
    sweep([(-2, 0, 8.8), (-2, 0, 14)], .7, "steel", 8), tube((-2, 0, 10.4), .7, .85, .3, "charcoal", b=0, n=8)


# --- fruit -------------------------------------------------------------------------------------------

def stand(fruit):
    """Fruit stand, 6 by 6 by 3, four sloping crates back to back."""
    def make():
        box((0, 0, .8), (5.4, 5.4, 1.6), "woodD", 0)
        for x in (-2.8, 2.8):
            for y in (-2.8, 2.8):
                box((x, y, 1.1), (.36, .36, 2.2), "woodM", 0)
        for s in (-1, 1):
            with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
                with at((0, -1.5, 2.1), (14, 0, 0)):
                    box((0, 0, -.2), (5.9, 2.9, .1), "woodM", 0)
                    for y in (-1.42, 1.42):
                        box((0, y, .1), (5.9, .14, .75), "woodL", 0)
                    for x in (-2.9, 0, 2.9):
                        box((x, 0, .1), (.14, 2.9, .75), "woodL", 0)
                    for x in (-1.45, 1.45):
                        with at((x, 0, .1)):
                            fruit()
                    box((0, -1.52, .5), (1.6, .06, .8), "ink", 0), box((0, -1.56, .56), (1.1, .04, .2), "yellow", 0), box((.1, -1.56, .3), (.8, .04, .12), "white", 0)
    return make


def round_fruit(colours, r, stalk="woodD"):
    def make():
        for i in range(4):
            for j in range(3):
                c = rnd.choice(colours)
                x, y, z = -.95 + i * .64, -.75 + j * .75, .2 + rnd.uniform(0, .2)
                ico((x, y, z), (r, r, r * .92), c, 1), box((x, y, z + r * .9), (.05, .05, .14), stalk, 0)
    return make


def bananas():
    for i in range(3):
        for k in range(4):
            with at((-.85 + i * .85, .5 - (k % 2) * .8, .25 + .06 * k), (0, 0, -20 + k * 13)):
                sweep([(0, -.62, .22), (0, -.2, 0), (0, .3, .05), (0, .62, .34)], [.06, .19, .19, .05], "yellow", 5)


def cabbages():
    for i in range(3):
        for j in range(2):
            ico((-.85 + i * .85, -.5 + j * .95, .3), (.5, .5, .42), "lettuce" if (i + j) % 2 else "leafB", 2, .3, 1.1, seed=i * 3 + j)


def carrots():
    for i in range(9):
        with at((-1.05 + i * .26, -.1 + (i % 2) * .15, .25 + (i % 3) * .1), (96, 0, rnd.uniform(-7, 7))):
            lathe([(.17, .7), (.15, 0), (0, -.95)], "orange", n=6), cyl((0, 0, .9), .12, .5, "leafB", b=0, n=5, r2=.2)


def pumpkins():
    for x, y, s in ((-.6, -.4, .62), (.65, .3, .7)):
        for k in range(6):
            ball((x + .22 * s * cos(k * pi / 3), y + .22 * s * sin(k * pi / 3), .35), (.62 * s, .62 * s, .6 * s), "orange", n=7)
        cyl((x, y, .35 + s * .7), .09, .3, "leafC", b=0, n=5)


# --- goods in bulk -----------------------------------------------------------------------------------

def rack():
    """Pallet rack, 20 by 6 by 14: two bays, three decks at .3, 4.63 and 8.97."""
    for x in (-9.8, 0, 9.8):
        for y in (-2.7, 2.7):
            box((x, y, 7), (.42, .42, 14), "blue", 0), box((x, y, .1), (.9, .9, .2), "charcoal", 0)
        for k in range(4):
            sweep([(x, -2.7 if k % 2 else 2.7, .8 + k * 3.2), (x, 2.7 if k % 2 else -2.7, 4 + k * 3.2)], .11, "blue", 4)
    for z in (4.63, 8.97, 13.2):
        for y in (-2.75, 2.75):
            box((0, y, z - .1), (19.6, .3, .6), "orange", 0)
        if z < 13:
            for k in range(9):
                box((-8.9 + k * 2.22, 0, z + .14), (.5, 5.4, .1), "steel", 0)
    for x in (-9.8, 9.8):
        for y in (-3.05, 3.05):
            box((x, y, 1.2), (.7, .2, 2.2), "yellow", 0), box((x, y * 1.01, 1.2), (.72, .2, .4), "ink", 0)
    box((-5, -2.95, 13.2), (3, .1, .8), "yellow", 0), text("KEEP CALM", (-5, -3.02, 13.2), .4, "ink", depth=.02)


def pallet_base(w=8, d=5):
    for y in (-d / 2 + .3, 0, d / 2 - .3):
        box((0, y, .22), (w, .5, .44), "woodD", 0)
    for k in range(6):
        box((-w / 2 + .5 + k * (w - 1) / 5, 0, .5), (.95, d, .14), "woodL", 0)


def load_boxes():
    """On a rack deck: 8 long, 5 deep, up to 3.6 high."""
    pallet_base()
    for i in range(3):
        for k in range(2 if i != 1 or rnd.random() < .6 else 1):
            c = rnd.choice(("tan", "tan", "crust"))
            with at((-2.55 + i * 2.55, rnd.uniform(-.2, .2), 1.3 + k * 1.44), (0, 0, rnd.uniform(-5, 5))):
                box((0, 0, 0), (2.4, 4.4, 1.4), c, .04, seg=1), box((0, 0, .71), (.4, 4.42, .03), "cream", 0), box((.5, -2.22, 0), (.8, .04, .6), "paper", 0), box((-.6, -2.22, -.2), (.5, .04, .4), "red", 0)


def load_wrap():
    """Cartons three by two, two high, half out of their stretch film."""
    pallet_base()
    for i in range(3):
        for j in range(2):
            for k in range(2):
                c = ("tan", "crust", "woodL", "tan")[(i * 2 + j + k * 3) % 4]
                top = k * 1.49
                with at((-2.4 + i * 2.4, -1.13 + j * 2.26, 1.29 + top), (0, 0, rnd.uniform(-1.6, 1.6))):
                    box((0, 0, 0), (2.28, 2.16, 1.4), c, .06, seg=1)
                    box((0, 0, .705), (.34, 2.17, .012), "cream", 0)
                    face = -1 if j == 0 else 1
                    box((.45, face * 1.09, .1), (.8, .03, .5), "paper", 0), box((-.55, face * 1.09, -.2), (.5, .03, .3), "red" if (i + k) % 2 else "ink", 0)


def load_drums():
    pallet_base()
    for i in range(3):
        for y in (-1.2, 1.2):
            c = ("blue", "yellow", "blue")[i]
            cyl((-2.6 + i * 2.6, y, 2), 1.12, 2.8, c, b=0, n=12)
            for z in (1.2, 2, 2.8):
                tube((-2.6 + i * 2.6, y, z), 1.1, 1.2, .12, "steel" if z != 2 else c, b=0, n=12)
            cyl((-2.6 + i * 2.6, y, 3.42), 1.0, .06, "gunmetal", b=0, n=12)


def load_crates():
    pallet_base()
    for i in range(2):
        for k in range(2 if i else 1):
            with at((-2 + i * 4, 0, 1.36 + k * 1.52), (0, 0, rnd.uniform(-4, 4))):
                box((0, 0, 0), (3.5, 4.2, 1.4), "woodD", 0)
                for z in (-.5, 0, .5):
                    box((0, 0, z), (3.66, 4.36, .36), "woodL", 0)
                for x in (-1.6, 1.6):
                    box((x, -2.22, 0), (.36, .1, 1.5), "woodM", 0)
    lathe([(0, 0), (.5, .1), (.62, .5), (.5, .9), (0, 1)], "ceramic", (-2, 0, 2.1), n=8)       # one egg, large


def load_sacks():
    pallet_base()
    for i in range(6):
        with at((-2.5 + i % 3 * 2.5, -.1, .95 + i // 3 * .85), (0, 0, rnd.uniform(-9, 9))):
            box((0, 0, 0), (2.3, 4.2, .8), "cream" if i % 2 else "tan", .3, seg=2), box((0, 0, .41), (1.1, 1.7, .03), "red" if i % 2 else "green", 0)


def cold_rack():
    """Steel shelving with ice, 12 by 5 by 9."""
    for x in (-5.8, 5.8):
        for y in (-2.3, 2.3):
            box((x, y, 4.5), (.24, .24, 9), "chrome", 0)
    for z in (.7, 3.6, 6.5):
        box((0, 0, z), (11.8, 4.8, .16), "steel", 0)
        for k in range(7):
            lathe([(0, -rnd.uniform(.3, 1.1)), (.14, 0)], "snow", (rnd.uniform(-5.6, 5.6), rnd.choice((-1, 1)) * 2.4, z), n=4)
        for i in range(4):
            x, r = -4.3 + i * 2.8, rnd.random()
            if r < .35:
                box((x, 0, z + .9), (2.3, 3.8, 1.6), "noteB", .06, seg=1), box((x, -1.93, z + .9), (1, .04, .6), "blue", 0)
            elif r < .6:
                with at((x, 0, z + .75), (0, 0, rnd.uniform(-10, 10))):
                    lathe([(0, -1.6), (.5, -1.2), (.72, 0), (.6, 1.1), (.2, 1.5), (.2, 2.0), (0, 2.1)], "tomato", (0, 0, 0), UP, 8), box((0, 0, .5), (.3, 2, .3), "snow", 0)
            elif r < .85:
                box((x, 0, z + .5), (2.2, 3.6, .8), "white", .05, seg=1), ico((x, 0, z + .95), (.9, 1.3, .4), "snow", 1, .3, flat=True)
    ico((3.6, .4, 7.4), (1.2, 1.4, .8), "snow", 1, .3, flat=True)


def pallet(kind):
    """On the floor, 6 by 6 by 4. Gets stretched a little."""
    def make():
        with at((0, 0, 0), scale=(.74, 1.18, 1)):
            detail.dressed(load_boxes if kind else load_wrap, detail.load_boxes if kind else detail.load_wrap)()
        if kind:
            box((.6, .4, 3.75), (1.6, 1.5, .5), "tan", 0, (0, 0, 24))
    return make


# --- at the door and in the way ----------------------------------------------------------------------

def one_trolley(first):
    for x in (-1.7, 1.7):
        for z in (1.7, 2.6, 3.5):
            box((0, x * .72, z), (3.6, .08, .08), "chrome", 0)
        box((0, x * .5, 1.0), (3.4, .1, .1), "steel", 0)
        for k in range(5):
            box((-1.7 + k * .85, x * .72, 2.6), (.06, .06, 1.9), "chrome", 0)
    for z in (1.7, 2.6, 3.5):
        box((1.75, 0, z), (.08, 2.44, .08), "chrome", 0)
    for k in range(5):
        box((-1.4 + k * .7, 0, 1.7), (.05, 2.4, .05), "chrome", 0), box((1.75, -1 + k * .5, 2.6), (.06, .06, 1.9), "chrome", 0)
    box((-1.95, 0, 3.7), (.24, 2.7, .24), "red", 0)
    for x in (-1.3, 1.5):
        for y in (-.95, .95):
            cyl((x, y, .3), .3, .16, "ink", UP, 0, 8), box((x, y, .75), (.12, .1, .6), "steel", 0)


def trolleys():
    """Five in a row, 12 by 4 by 4."""
    for i in range(5):
        with at((-3.8 + i * 1.9, 0, 0), scale=(1, 1.25, 1)):
            one_trolley(i == 0)
    for y in (-1.9, 1.9):
        sweep([(-5.8, y, 0), (-5.8, y, 1.4), (5.8, y, 1.4), (5.8, y, 0)], .13, "yellow", 5)


def baskets():
    """A stack of hand baskets, 3 by 3 by 3."""
    for i in range(6):
        z = .1 + i * .38
        with at((rnd.uniform(-.06, .06), 0, z), (0, 0, rnd.uniform(-4, 4))):
            rbox((0, 0, 0), (2.7, 1.9, .3), "red", .3, 0, seg=1), rbox((0, 0, .28), (2.95, 2.15, .12), "darkred", .3, 0, seg=1)
    box((0, 0, 2.42), (2.4, 1.6, .02), "ink", 0)
    for s in (-1, 1):
        sweep([(-1.2, s * .3, 2.4), (-1, s * .7, 3), (1, s * .7, 3), (1.2, s * .3, 2.4)], .07, "ink", 4)


def display_cans():
    """A tower of cans on a plinth, 4 by 4 by 3.5 and then some."""
    box((0, 0, .5), (4, 4, 1), "red", .08, seg=1), box((0, -2.02, .55), (3, .05, .5), "yellow", 0)
    for lev, n in ((0, 4), (1, 3), (2, 2)):
        for i in range(n):
            for j in range(n):
                if 0 < i < n - 1 and 0 < j < n - 1:
                    continue
                x, y, z = (i - (n - 1) / 2) * .9, (j - (n - 1) / 2) * .9, 1 + lev * .96
                c = "orange" if (i + j) % 2 else "teal"
                lathe([(.4, 0), (.4, .94), (0, .94)], [c, "chrome"], (x, y, z), n=8), lathe([(.415, .3), (.415, .62)], "cream", (x, y, z), n=8)
    box((0, 0, 4.3), (2.4, .1, 1), "yellow", 0), box((0, 0, 4.3), (1.7, .14, .3), "red", 0), box((0, 0, 3.8), (.08, .08, .6), "steel", 0)


def display_bin():
    """Wire bin full of plush, all of them looking up."""
    box((0, 0, .25), (4, 4, .5), "blue", .06, seg=1)
    for a in range(4):
        with at((0, 0, 0), (0, 0, a * 90)):
            for k in range(7):
                box((-1.8 + k * .6, -1.9, 1.5), (.07, .07, 2.4), "chrome", 0)
            for z in (1.2, 2.65):
                box((0, -1.9, z), (3.9, .1, .1), "chrome", 0)
    for i in range(9):
        x, y, c = -1.15 + i % 3 * 1.15, -1.15 + i // 3 * 1.15, rnd.choice(("lilac", "pink", "noteB", "yellow", "leafB"))
        ball((x, y, 2.3), (.62, .62, .6), c, n=8)
        for s in (-1, 1):
            if i % 3 == 1:
                box((x + s * .24, y + .1, 3.0), (.2, .14, .7), c, 0, (0, s * 14, 0))         # long ears
                box((x + s * .2, y - .34, 2.74), (.13, .1, .13), "ink", 0)
            else:
                ball((x + s * .36, y + .1, 2.86), .2, c, n=6), box((x + s * .2, y - .34, 2.74), (.13, .1, .13), "ink", 0)
        if i % 3 == 0:
            plate([(-.22, 0), (.22, 0), (0, -.2)], .2, "orange", (x, y - .5, 2.58), UP, b=0)          # a beak
    box((0, 1.95, 3.6), (3, .1, 1.1), "yellow", 0), box((0, 1.88, 3.6), (2.2, .06, .36), "red", 0)


def display_boxes():
    """A crooked tower of cereal."""
    box((0, 0, .3), (4, 4, .6), "woodL", 0)
    for lev in range(4):
        for i in range(2):
            c = ("violet", "yellow")[(lev + i) % 2]
            with at(((i - .5) * 1.7 + rnd.uniform(-.12, .12), rnd.uniform(-.2, .2), 1.05 + lev * .92), (0, 0, rnd.uniform(-9, 9))):
                box((0, 0, 0), (1.6, 3, .88), c, 0), box((0, -1.52, 0), (1.1, .04, .5), "cream", 0), box((0, 0, .46), (1, 2, .03), "cream", 0)


MODELS = {
    "FreezerPeas": chest(peas, None), "FreezerPizza": chest(pizzas, (2, -1)), "FridgeDrinks": glass_fridge(drinks, "g_cyan"), "FridgeMeat": glass_fridge(meats, "g_pink"),
    "Till": till, "LaneOpen": lane(True), "LaneShut": lane(False), "CounterBread": counter(pastry, "g_warm", "woodM"), "CounterFish": counter(fishmonger, "g_cyan", "white"), "Oven": oven,
    "StandApples": stand(round_fruit(("red", "green"), .4)), "StandOranges": stand(round_fruit(("orange", "yellow"), .4, "leafC")), "StandBananas": stand(bananas), "StandCabbages": stand(cabbages), "StandCarrots": stand(carrots), "StandPumpkins": stand(pumpkins),
    "Rack": rack, "LoadBoxes": load_boxes, "LoadWrap": load_wrap, "LoadDrums": load_drums, "LoadCrates": load_crates, "LoadSacks": load_sacks, "ColdRack": cold_rack, "PalletBoxes": pallet(1), "PalletWrap": pallet(0),
    "Trolleys": trolleys, "Baskets": baskets, "DisplayCans": display_cans, "DisplayBin": display_bin, "DisplayBoxes": display_boxes,
}
MODELS["FreezerPeas"] = detail.dressed(MODELS["FreezerPeas"], detail.chest)
MODELS["FreezerPizza"] = detail.dressed(MODELS["FreezerPizza"], detail.chest)
MODELS["FridgeDrinks"] = detail.dressed(MODELS["FridgeDrinks"], detail.fridge)
MODELS["FridgeMeat"] = detail.dressed(MODELS["FridgeMeat"], detail.fridge)
MODELS["ColdRack"] = detail.dressed(MODELS["ColdRack"], detail.cold_rack)
MODELS["CounterBread"] = detail.dressed(MODELS["CounterBread"], detail.counter)
MODELS["CounterFish"] = detail.dressed(MODELS["CounterFish"], detail.counter)
MODELS["LaneOpen"] = detail.dressed(MODELS["LaneOpen"], detail.lane)
MODELS["LaneShut"] = detail.dressed(MODELS["LaneShut"], detail.lane)
MODELS["Oven"] = detail.dressed(MODELS["Oven"], detail.oven)
MODELS["Rack"] = detail.dressed(MODELS["Rack"], detail.rack)
MODELS["LoadBoxes"] = detail.dressed(MODELS["LoadBoxes"], detail.load_boxes)
MODELS["LoadWrap"] = detail.dressed(MODELS["LoadWrap"], detail.load_wrap)
MODELS["LoadDrums"] = detail.dressed(MODELS["LoadDrums"], detail.load_drums)
MODELS["LoadCrates"] = detail.dressed(MODELS["LoadCrates"], detail.load_crates)
MODELS["LoadSacks"] = detail.dressed(MODELS["LoadSacks"], detail.load_sacks)
MODELS["DisplayBin"] = detail.dressed(MODELS["DisplayBin"], detail.display_bin)
MODELS["DisplayCans"] = detail.dressed(MODELS["DisplayCans"], detail.display_cans)
if __name__ == "__main__":
    run(MODELS)
