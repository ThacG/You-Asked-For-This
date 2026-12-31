"""Shelves and everything that can stand on them. The generator fills every bay on its own, so no two aisles look alike.

A bay is 5.4 wide and 1.7 deep with its origin in the middle of the board it stands on. Goods face -Y and stay below 2.1.
Uses the Boss's Desk kit: 1 unit is 1 stud, Z up, front -Y.
"""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk")]
from kit import *  # noqa: F403
from stock import *  # noqa: F403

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
                box((0, 0, h / 2), (.78, 1.5, h), c, .03, seg=1)
                with at((0, -.75, 0), UP):                                             # a bowl of something round under a name
                    plate([(-.36, .12), (.36, .12), (.36, h * .5), (.12, h * .58), (-.14, h * .5), (-.36, h * .57)], .014, "cream", b=0)
                    box((0, h * .78, .01), (.62, h * .17, .03), mark, 0, (0, 0, 5))
                    for k, w in enumerate((.13, .08, .15)):
                        box((-.17 + k * .17, h * .78 - .015 + k * .015, .03), (w, .1, .02), "cream", 0, (0, 0, 5))
                    plate([(-.27, h * .33), (-.17, .24), (.17, .24), (.27, h * .33)], .04, "white" if c == "blue" else "blue", b=0)
                    for x, y in ((-.17, .37), (.01, .41), (.18, .365)):
                        cyl((x, h * y, .035), .085, .05, mark, b=0, n=6)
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
                crisps(c, "yellow" if c != "yellow" else "red", True)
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
    with at((1.75, .15, 0), (0, 0, 14)):                                                  # a crushed box
        rings = [[(x * w, y * d, z + (x * .12 if k == 2 else 0)) for x, y in ((-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5))] for k, (w, d, z) in enumerate(((.8, 1.2, 0), (.9, 1.3, .3), (.72, 1.12, .62), (.84, 1.24, .86)))]
        loft(rings, "tan", 20)
        plate([(-.4, -.6), (.4, -.6), (.3, -1.02), (-.36, -.98)], .03, "tan", (0, 0, .8), (-24, 0, 0), b=0)
        box((0, -.63, .36), (.5, .03, .2), "paper", 0, (4, 0, 0))
    with at((-1.95, -.25, .34), (0, 90, 25)):                                             # a dented can that rolled over
        lathe([(0, 0), (.33, 0), (.33, .1), (.345, .14), (.29, .45), (.345, .78), (.33, .84), (.33, .94), (0, .94)],
              ["chrome", "steel", "violet", "violet", "violet", "violet", "steel", "chrome"], n=10)
    with at((-.05, -.1, 0), (0, 0, -6)):                                                  # the card
        for s in (-1, 1):
            plate([(-.78, 0), (.78, 0), (.78, .92), (-.78, .92)], .04, "cream", (0, s * .24 + .02, 0), (90 + s * 14, 0, 0), b=0)
        with at((0, -.235, .02), (76, 0, 0)):
            box((0, .76, .035), (1.56, .3, .03), "red", 0)
            text("SOLD", (0, .47, .05), .32, "ink", (0, 0, 0), .015, fine=1), text("OUT", (0, .18, .05), .3, "red", (0, 0, 0), .015, fine=1)
    sheet((.9, -.62, 0), .62, .36, "paper", 18, 2, "yellow", .06)
    for x, y, w in ((-1.1, .45, .7), (.8, .5, .9), (-.75, .52, .4)):                       # where goods stood, the dust is missing
        box((x, y, .006), (w, .5, .012), "stone", 0)


def mess():
    """Somebody large went past."""
    for x, turn, c, mark in ((-1.75, 6, "red", "yellow"), (.3, -9, "teal", "orange")):    # two on their backs
        with at((x, 0, .4), (0, 0, turn)), at((-.75, 0, 0), (0, 90, 0)):
            carton(c, mark, 1.5)
    with at((-.72, .1, 1.02), (0, 14, -24)), at((-.75, 0, 0), (0, 90, 0)):                # one slid on top
        carton("yellow", "red", 1.5)
    with at((2.05, .1, 0), (0, 0, 24)):
        carton("blue", "yellow", 1.6)
    r = random.Random(4)
    for k in range(18):                                                                   # and the flakes
        x = r.uniform(1.1, 2.6) if k < 11 else r.uniform(-.95, -.45)
        cyl((x, r.uniform(-.8, -.35 if k < 11 else .4), .035 + .05 * (k % 3)), .085, .05, ("yellow", "orange", "crust")[k % 3], (r.uniform(-30, 30), r.uniform(-30, 30), 0), 0, 6)


MODELS = {
    "Shelf": shelf, "ShelfBroken": shelf_broken, "ShelfLow": shelf_low,
    "GoodsCerealA": cereal(("red", "red"), "yellow"), "GoodsCerealB": cereal(("yellow", "orange"), "red"), "GoodsCerealC": cereal(("violet", "teal"), "pink"),
    "GoodsCansA": cans(("red", "green")), "GoodsCansB": cans(("blue", "yellow")), "GoodsBottlesA": bottles("green", "red", "cream"), "GoodsBottlesB": bottles("orange", "white", "blue"),
    "GoodsBottlesC": bottles("violet", "yellow", "white"), "GoodsJarsA": jars(("darkred", "cheese"), "white"), "GoodsJarsB": jars(("leafB", "crema"), "red"),
    "GoodsBagsA": bags(("red", "yellow", "blue")), "GoodsBagsB": bags(("teal", "violet", "orange")), "GoodsMilkA": cartons("blue"), "GoodsMilkB": cartons("red"),
    "GoodsRolls": rolls, "GoodsSoapA": soap(("blue", "pink")), "GoodsSoapB": soap(("green", "orange")), "GoodsDucks": ducks, "GoodsBread": breads, "GoodsGap": gap, "GoodsMess": mess,
}
import detail  # noqa: E402
MODELS["Shelf"] = detail.dressed(MODELS["Shelf"], lambda: detail.gondola(9, LEVELS))
MODELS["ShelfBroken"] = detail.dressed(MODELS["ShelfBroken"], lambda: detail.gondola(9, LEVELS))
MODELS["ShelfLow"] = detail.dressed(MODELS["ShelfLow"], lambda: detail.gondola(4.5, (.7, 3.0)))
if __name__ == "__main__":
    run(MODELS)
