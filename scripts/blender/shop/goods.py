"""Shelves and everything that can stand on them. The generator fills every bay on its own, so no two aisles look alike.

A bay is 5.4 wide and 1.7 deep with its origin in the middle of the board it stands on. Goods face -Y and stay below 2.1.
Uses the Boss's Desk kit: 1 unit is 1 stud, Z up, front -Y.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

UP = (90, 0, 0)
LEVELS = (.7, 3.35, 6.0)       # where a board ends and goods begin, the generator uses the same numbers


# --- gondolas: 18 long, 5 deep, 9 or 4.5 high --------------------------------------------------------

def gondola(h, levels, broken=False):
    box((0, 0, .32), (17.9, 4.8, .64), "charcoal", .06, seg=1)
    box((0, 0, h / 2 + .2), (17.5, .22, h - .5), "gunmetal", 0)
    for s in (-1, 1):
        box((0, s * 2.42, .3), (17.5, .06, .4), "red", 0)
        for x in (-2.95, 2.95):
            box((x, s * .2, h / 2), (.3, .26, h - .7), "steel", 0)
        for k, z in enumerate(levels):
            tilt = broken and k == 1 and s < 0
            with at((0, 0, z), (0, 0, 0)):
                for b in (-1, 0, 1):
                    with at((b * 5.9, s * 1.32, 0), (0, 7 if tilt and b == 1 else 0, 0)):
                        box((0, 0, -.08), (5.82, 2.14, .14), "steel", 0)
                        box((0, s * 1.09, -.1), (5.82, .07, .42), "white", 0)
                        for j in range(3):
                            if rnd.random() < .8:
                                box((-1.9 + j * 1.9 + rnd.uniform(-.3, .3), s * 1.14, -.1), (.72, .04, .3), rnd.choice(("yellow", "yellow", "red", "paper")), 0)
        for z in levels[1:]:
            for x in (-8.7, -2.95, 2.95, 8.7):
                plate([(0, 0), (1.9, 0), (0, -.55)], .08, "gunmetal", (x - .04, s * .2, z - .14), (90, 0, 90 * s), b=0)
    for x in (-8.87, 8.87):                                              # light end panels with a dark filling, as on the concept
        box((x, 0, h / 2), (.26, 4.9, h), "steel", .06, seg=1)
        o = math.copysign(.14, x)
        box((x + o, 0, h / 2 + .1), (.06, 4.1, h - 1.3), "charcoal", 0)
        box((x + o * 1.3, 0, .75), (.06, 4.1, .5), "red", 0)
        if h > 6:
            box((x + o * 1.4, 0, 6.7), (.08, 2.6, 1.9), "yellow", .02, seg=1), box((x + o * 1.8, 0, 7.1), (.06, 2.0, .3), "ink", 0), box((x + o * 1.8, 0, 6.4), (.06, 1.4, .5), "red", 0)
    if h > 6:
        box((0, 0, h - .32), (17.9, 3.4, .64), "charcoal", .08, seg=1)
        for s in (-1, 1):
            box((0, s * 1.72, h - .32), (17.2, .06, .22), "steel", 0)
    else:
        box((0, 0, h - .1), (17.9, 1.2, .3), "charcoal", .06, seg=1)


def shelf():
    gondola(9, LEVELS)


def shelf_broken():
    gondola(9, LEVELS, True)


def shelf_low():
    gondola(4.5, (.7, 3.0))


# --- goods -------------------------------------------------------------------------------------------

def cereal(colours, mark):
    def make():
        for i in range(6):
            if rnd.random() < .1:
                continue
            h, c = rnd.uniform(1.6, 2.05), colours[i // 3 % len(colours)]
            with at((-2.25 + i * .9, rnd.uniform(-.06, .06), 0), (0, 0, rnd.uniform(-4, 4))):
                box((0, 0, h / 2), (.78, 1.5, h), c, 0)
                box((0, -.76, h * .62), (.62, .03, h * .36), "cream", 0), cyl((0, -.78, h * .34), .2, .03, mark, UP, 0, 8)
                box((0, -.77, h * .12), (.62, .03, .12), "ink", 0)
    return make


def cans(colours):
    def make():
        for i in range(7):
            for k in range(2 if rnd.random() < .85 else 1):
                x, z, c = -2.34 + i * .78, k * .96, colours[(i // 2 + k) % len(colours)]
                lathe([(.33, 0), (.33, .94), (0, .94)], ["steel", "chrome"], (x, -.35, z), n=8)
                lathe([(.345, .16), (.345, .78)], c, (x, -.35, z), n=8)
                box((x, -.71, z + .48), (.2, .03, .26), "cream", 0)
        box((0, .4, .9), (5.3, .8, 1.8), "stoneD", 0)
    return make


def bottles(glass, cap, label):
    def make():
        for i in range(7):
            if rnd.random() < .08:
                continue
            x = -2.34 + i * .78 + rnd.uniform(-.04, .04)
            lathe([(0, 0), (.31, 0), (.31, 1.15), (.12, 1.55), (.12, 1.8), (.15, 1.8), (.15, 1.98), (0, 1.98)], [glass, glass, glass, glass, cap, cap, cap], (x, -.3, 0), n=8)
            lathe([(.325, .35), (.325, .85)], label, (x, -.3, 0), n=8)
        box((0, .45, .75), (5.2, .6, 1.5), glass, 0)
    return make


def jars(fill, lid):
    def make():
        for i in range(6):
            x = -2.2 + i * .88
            lathe([(0, 0), (.36, 0), (.38, .1), (.38, .8), (.3, .92)], fill[i // 2 % len(fill)], (x, -.3, 0), n=8)
            cyl((x, -.3, 1.02), .33, .2, lid, b=0, n=8), box((x, -.69, .45), (.36, .03, .34), "paper", 0)
        box((0, .4, .45), (5.2, .7, .9), fill[0], 0)
    return make


def bags(colours):
    def make():
        for i in range(5):
            c = colours[i % len(colours)]
            with at((-2.2 + i * 1.1, rnd.uniform(-.2, .1), 0), (rnd.uniform(-10, -3), rnd.uniform(-7, 7), 0)):
                lathe([(.1, 0), (.62, .25), (.68, .9), (.6, 1.55), (.1, 1.85)], c, n=8, scale=(.78, .42, 1))
                box((0, 0, 1.86), (.92, .05, .16), c, 0), ball((0, -.24, .9), (.3, .1, .3), "yellow", n=8)
    return make


def cartons(colour):
    def make():
        for i in range(6):
            if rnd.random() < .1:
                continue
            with at((-2.25 + i * .9, 0, 0), (0, 0, rnd.uniform(-5, 5))):
                box((0, -.1, .65), (.74, .74, 1.3), "ceramic", 0), box((0, -.1, .3), (.76, .76, .5), colour, 0)
                plate([(-.37, 0), (.37, 0), (0, .46)], .72, colour, (0, .26, 1.3), UP, b=0), box((0, -.1, 1.82), (.1, .7, .2), "ceramic", 0)
        box((0, .55, .6), (5.2, .5, 1.2), "ceramic", 0)
    return make


def rolls():
    for i in range(3):
        for k in range(2 if i != 1 or rnd.random() < .6 else 1):
            with at((-1.75 + i * 1.75, 0, k * .98)):
                for x in (-.38, .38):
                    cyl((x, -.1, .47), .37, .92, "snow", b=0, n=10), cyl((x, -.1, .94), .12, .03, "tan", b=0, n=6)
                box((0, -.1, .46), (1.5, .1, .4), "blue", 0), box((0, -.5, .46), (.9, .06, .36), "blue", 0)


def soap(colours):
    def make():
        for i in range(5):
            c = colours[i % len(colours)]
            with at((-2.2 + i * 1.1, -.1, 0)):
                box((0, 0, .65), (.86, .6, 1.3), c, .12, seg=1), box((-.18, 0, 1.42), (.4, .4, .3), c, .05, seg=1), cyl((-.18, 0, 1.68), .16, .3, "white", b=0, n=8)
                box((.3, 0, 1.45), (.14, .3, .5), c, 0), box((0, -.32, .6), (.6, .03, .6), "cream", 0)
    return make


def ducks():
    for i in range(5):
        with at((-2.2 + i * 1.1, -.1, 0), (0, 0, rnd.uniform(-14, 14) if i != 3 else 180)):       # one of them looks away
            ball((0, .05, .42), (.42, .5, .4), "yellow", n=8), ball((0, -.18, 1.02), (.3, .3, .3), "yellow", n=8)
            box((0, -.5, .98), (.28, .24, .1), "orange", 0)
            for s in (-1, 1):
                box((s * .14, -.44, 1.12), (.07, .06, .09), "ink", 0)


def breads():
    for i in range(4):
        with at((-2 + i * 1.33, -.1, .32), (0, 0, rnd.uniform(-10, 10))):
            ball((0, 0, 0), (.55, .8, .36), "crust", n=10)
            for k in (-1, 0, 1):
                box((0, k * .36, .31), (.62, .09, .08), "cream", 0, (0, 0, 22))
    box((0, 0, .06), (5.2, 1.6, .12), "woodL", 0)


def gap():
    """Sold out, apart from what nobody wanted."""
    box((1.2, .2, .5), (.8, 1.2, 1.0), "tan", 0, (0, 0, 12))
    lathe([(.33, 0), (.33, .94), (0, .94)], ["steel", "chrome"], (-1.6, -.2, .33), (0, 90, 25), 8), lathe([(.345, .16), (.345, .78)], "violet", (-1.6, -.2, .33), (0, 90, 25), 8)
    box((-.2, -.5, .02), (.9, .6, .03), "paper", 0, (0, 0, 20))


def mess():
    """Somebody large went past."""
    for i in range(5):
        c = rnd.choice(("red", "teal", "yellow", "blue"))
        with at((-2.1 + i * 1.05, rnd.uniform(-.3, .3), .39), (rnd.choice((90, 90, 74)), 0, rnd.uniform(-40, 40))):
            box((0, 0, 0), (.78, .74, 1.5), c, 0), box((0, -.38, .2), (.6, .03, .5), "cream", 0)
    box((.4, .3, 1.05), (.8, 1.4, .6), "orange", 0, (12, 9, 30))


MODELS = {
    "Shelf": shelf, "ShelfBroken": shelf_broken, "ShelfLow": shelf_low,
    "GoodsCerealA": cereal(("red", "red"), "yellow"), "GoodsCerealB": cereal(("yellow", "orange"), "red"), "GoodsCerealC": cereal(("violet", "teal"), "pink"),
    "GoodsCansA": cans(("red", "green")), "GoodsCansB": cans(("blue", "yellow")), "GoodsBottlesA": bottles("green", "red", "cream"), "GoodsBottlesB": bottles("orange", "white", "blue"),
    "GoodsBottlesC": bottles("violet", "yellow", "white"), "GoodsJarsA": jars(("darkred", "cheese"), "white"), "GoodsJarsB": jars(("leafB", "crema"), "red"),
    "GoodsBagsA": bags(("red", "yellow", "blue")), "GoodsBagsB": bags(("teal", "violet", "orange")), "GoodsMilkA": cartons("blue"), "GoodsMilkB": cartons("red"),
    "GoodsRolls": rolls, "GoodsSoapA": soap(("blue", "pink")), "GoodsSoapB": soap(("green", "orange")), "GoodsDucks": ducks, "GoodsBread": breads, "GoodsGap": gap, "GoodsMess": mess,
}
if __name__ == "__main__":
    run(MODELS)
