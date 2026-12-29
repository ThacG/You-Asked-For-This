"""What makes each department its own: hanging meat, wall displays, banners, the chicken's feed and leftovers of a night shift.

Wall pieces have their back at y = 0, stay thinner than 1.4 and face -Y. Hanging pieces start at the roof, z = 0, and go down.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

UP = (90, 0, 0)
WALL = {"ground": 0, "reach": 2}
HANG = {"ground": None, "reach": 1.5}


# --- under the roof ---------------------------------------------------------------------------------

def ham(x, z, s=1):
    with at((x, 0, z), (0, 0, rnd.uniform(-60, 60)), s):
        sweep([(0, 0, 2.6), (0, 0, 1.75)], .06, "steel", 4), cyl((0, 0, 1.5), .16, .7, "snow", b=0, n=6)
        lathe([(0, -1.9), (.62, -1.75), (.95, -1.1), (.9, -.3), (.5, .6), (.24, 1.2), (0, 1.25)], "darkred", n=9)
        lathe([(.99, -1), (.98, -.78)], "cream", n=9), lathe([(.72, .3), (.62, .52)], "cream", n=9)


def sausages(x, z):
    for k in range(4):
        a = z - k * .95
        sweep([(x + .1, 0, a + .45), (x - .1, 0, a), (x + .1, 0, a - .45)], .24, "tomato", 6)
    sweep([(x, 0, z + 2.2), (x, 0, z + .4)], .05, "steel", 4)


def hang_meat():
    """A rail over the butcher's floor, 16 long. The lowest ham ends eleven studs above the tiles."""
    for x in (-7, 0, 7):
        cyl((x, 0, -3), .1, 6, "steel", b=0, n=6)
    box((0, 0, -6.1), (16, .5, .4), "steel", 0), box((0, 0, -6.4), (16, .9, .14), "gunmetal", 0)
    for x, s in ((-6.6, 1), (-3.9, .85), (1.6, 1.1), (6.4, .9)):
        ham(x, -9, s)
    sausages(-1.4, -8.7), sausages(4.1, -8.7)
    return HANG


def banner(cloth, big, small, ink="white"):
    def make():
        for x in (-2.6, 2.6):
            cyl((x, 0, -2.2), .05, 4.4, "steel", b=0, n=4)
        cyl((0, 0, -4.5), .16, 6.2, "charcoal", (0, 90, 0), 0, 8)
        pts = [(sin(k * .9) * .12, -4.5 - k * 1.05) for k in range(7)]
        for (a, z), (b, z2) in zip(pts, pts[1:]):
            box((0, (a + b) / 2, (z + z2) / 2), (5.4, .1, 1.08), cloth, 0, (deg(a, b, z, z2), 0, 0))
        cyl((0, pts[-1][0], pts[-1][1]), .14, 5.8, "charcoal", (0, 90, 0), 0, 8)
        for s in (-1, 1):
            r = (90, 0, 0 if s < 0 else 180)
            text(big, (0, s * .22, -6.7), 1.7, ink, r, .03), text(small, (0, s * .22, -8.9), .78, ink, r, .03)
        return HANG
    return make


def deg(a, b, z, z2):
    return math.degrees(math.atan2(b - a, z - z2))


def bunting():
    """Little flags on a string, 20 long. Somebody tried to make it cheerful."""
    pts = [(-10 + k * 2, 0, -4 - 1.6 * (1 - ((k - 5) / 5) ** 2)) for k in range(11)]
    sweep(pts, .05, "white", 4)
    for k in range(10):
        a, b = pts[k], pts[k + 1]
        x, z = (a[0] + b[0]) / 2, (a[2] + b[2]) / 2
        plate([(-.7, 0), (.7, 0), (0, -1.5)], .06, ("red", "yellow", "teal", "cream")[k % 4], (x, 0, z), UP, b=0)
    return HANG


# --- on the walls -----------------------------------------------------------------------------------

def wall_sweets():
    """A narrow wall shelf full of sweets, 8 wide."""
    box((0, -.1, 4.6), (8, .2, 7.6), "charcoal", 0), box((0, -.7, 8.7), (8.2, 1.3, .9), "pink", .1, seg=1), text("SUGAR", (0, -1.37, 8.7), .7, "white", UP, .03)
    for x in (-4, 4):
        box((x, -.6, 4.6), (.16, 1.1, 7.6), "steel", 0)
    colours = ("pink", "yellow", "teal", "violet", "orange", "red", "lettuce", "noteB")
    for z in (1.2, 3, 4.8, 6.6):
        box((0, -.65, z), (8, 1.2, .14), "white", 0), box((0, -1.27, z), (8, .06, .3), "yellow", 0)
        c = rnd.sample(colours, 4)
        for k in range(8):
            if rnd.random() < .1:
                continue
            x = -3.5 + k
            if int(z) % 2:
                box((x, -.65, z + .55), (.74, .6, .96), c[k // 2], 0, (0, rnd.uniform(-6, 6), 0)), box((x, -.97, z + .6), (.44, .05, .3), "cream", 0)
            else:
                cyl((x, -.6, z + .5), .34, .84, c[k // 2], b=0, n=8), cyl((x, -.6, z + 1), .36, .16, "white", b=0, n=8)
    return WALL


def wall_knives():
    """The butcher's board. One hook is empty."""
    box((0, -.14, 7.4), (7, .28, 4.6), "woodM", .06, seg=1), box((0, -.32, 9), (6.4, .12, .4), "steel", 0)
    for k, (w, h) in enumerate([(.5, 2.2), (1.3, 1.5), (.34, 2.4), (0, 0), (.9, 1.9), (.44, 2)]):
        x = -2.7 + k * 1.08
        cyl((x, -.42, 9), .07, .3, "charcoal", UP, 0, 6)
        if w:
            box((x, -.42, 8.3), (.32, .2, 1.1), "ink", 0), plate([(-w / 2, 0), (w / 2, 0), (w / 2, -h * .7), (w * .1, -h), (-w / 2, -h)], .06, "chrome", (x, -.4, 7.8), UP, b=0)
    text("!", (.54, -.3, 7.2), 1.3, "darkred", UP, .02)
    box((0, -.5, 4.7), (7, 1, .2), "steel", 0)
    for x in (-2.4, 0, 2.2):
        box((x, -.5, 5.1), (1.7, .7, .6), "white", 0), box((x, -.5, 5.42), (1.4, .5, .1), "darkred", 0)
    return WALL


def wall_crates():
    """Two rows of leaning fruit crates, 10 wide, price boards on top."""
    for x in (-4.9, 0, 4.9):
        box((x, -.6, 2.7), (.24, 1.1, 5.4), "woodD", 0)
    kinds = (("red", .36), ("orange", .36), ("lettuce", .44), ("violet", .28), ("noteG", .36), ("yellow", .4))
    pick = rnd.sample(kinds, 4)
    for row, z in enumerate((1.7, 4.2)):
        for s in (0, 1):
            m, r = pick[row * 2 + s]
            with at((-2.45 + s * 4.9, -.72, z), (32, 0, 0)):
                box((0, 0, -.16), (4.6, 1.5, .1), "woodM", 0)
                for y in (-.75, .75):
                    box((0, y, .1), (4.6, .1, .6), "woodL", 0)
                n = int(4.2 / (r * 2.05))
                for i in range(n):
                    for j in range(2):
                        ball((-2.1 + (i + .5) * 4.2 / n, -.36 + j * .72, .16), r, m, n=7)
            box((-2.45 + s * 4.9, -1.38, z - .72), (1.3, .06, .5), "ink", 0), box((-2.45 + s * 4.9, -1.42, z - .72), (.8, .03, .12), "yellow", 0)
    box((0, -.2, 7), (9.6, .2, 1.7), "darkgreen", .05, seg=1), text("FRESH-ISH", (0, -.32, 7), 1.05, "cream", UP, .03)
    return WALL


def wall_bread():
    """Slanted baskets of baguettes and round loaves, 8 wide."""
    box((0, -.1, 4.4), (8, .2, 8), "woodD", 0)
    for x in (-4, 4):
        box((x, -.6, 4.2), (.22, 1.1, 8.4), "woodM", 0)
    for z, kind in ((1.2, 1), (3.4, 0), (5.6, 1)):
        with at((0, -.66, z), (24, 0, 0)):
            box((0, 0, 0), (7.8, 1.3, .12), "woodL", 0), box((0, -.66, .24), (7.8, .1, .5), "woodL", 0)
            for k in range(6 if kind else 9):
                if kind:
                    ball((-3.2 + k * 1.28, 0, .42), (.6, .56, .42), rnd.choice(("crust", "woodL", "crema")), n=9)
                else:
                    with at((-3.4 + k * .85, .1, .9), (rnd.uniform(-8, 8), rnd.uniform(-7, 7), 0)):
                        ball((0, 0, 0), (.3, .3, 1.15), "crust", n=7)
    box((0, -.6, 8.5), (8.4, 1.2, .3), "red", 0)
    for k in range(7):
        box((-3.6 + k * 1.2, -1.2, 8.1), (.6 if k % 2 else 1.2, .08, .6), "cream" if k % 2 else "red", 0)
    return WALL


def wall_tools():
    """Ladder, shovel, rope and a hard hat on hooks, 9 wide."""
    for z in (6.1, 7.5):
        box((0, -.5, z), (9, .22, .22), "yellow", 0)
    for k in range(9):
        box((-4 + k, -.5, 6.8), (.18, .16, 1.3), "yellow", 0)
    for x in (-3.4, 3.2):
        box((x, -.3, 6), (.2, .6, .2), "charcoal", 0), box((x, -.3, 7.4), (.2, .6, .2), "charcoal", 0)
    cyl((-2.6, -.4, 2.9), .12, 3.4, "woodL", b=0, n=6), box((-2.6, -.4, 1), (1.1, .12, 1.3), "steel", .04, seg=1), box((-2.6, -.4, 4.7), (.7, .2, .2), "red", 0)
    for r in (.75, .95, 1.1):
        torus((.2, -.36, 3.4), r, .11, "tan", UP, 12, 5)
    lathe([(1, 0), (.74, .06), (.7, .5), (.4, .82), (0, .9)], "yellow", (3, -.2, 3.4), UP, n=10)
    return WALL


def wall_days():
    """The accident board. It has been a bad week."""
    box((0, -.2, 8), (7.4, .4, 4.4), "charcoal", .1, seg=1), box((0, -.42, 8), (6.9, .06, 3.9), "noteG", 0)
    text("DAYS SINCE THE", (0, -.47, 9.35), .56, "ink", UP, .02), text("LAST DINOSAUR", (0, -.47, 8.7), .56, "ink", UP, .02)
    box((0, -.5, 7.2), (2, .14, 1.7), "ink", .04, seg=1), text("0", (0, -.6, 7.2), 1.5, "g_red", UP, .03)
    return WALL


def wall_thermo():
    """A big thermometer dial grown over with ice."""
    cyl((0, -.25, 8), 1.7, .5, "steel", UP, .08, 16), cyl((0, -.53, 8), 1.45, .06, "white", UP, 0, 16)
    for k in range(9):
        a = rad(-120 + k * 30)
        with at((sin(a) * 1.15, -.58, 8 + cos(a) * 1.15), (0, math.degrees(a), 0)):
            box((0, 0, 0), (.1, .04, .3), "blue" if k < 5 else "red", 0)
    with at((0, -.62, 8), (0, -100, 0)):
        box((0, 0, .45), (.12, .05, 1.2), "red", 0)
    for k in range(7):
        x = -1.2 + k * .4
        cyl((x, -.35, 6.5 - (k * 37 % 5) * .12), 0, .7 + (k * 53 % 7) * .16, "snow", b=0, n=5, r2=.17)
    sweep([(0, -.2, 9.6), (0, -.2, 12), (.8, -.2, 12.6), (.8, -.2, 15)], .16, "blue", 6)
    return WALL


# --- on the floor -----------------------------------------------------------------------------------

def feed():
    """What the chicken comes for: a torn sack and a heap of corn. Marks a feeding place."""
    lathe([(1.5, 0), (1.2, .12), (.7, .34), (0, .5)], "yellow", n=11)
    with at((.75, .75, .5), (0, 0, 35)):
        rbox((0, .5, -.45), (1.5, 1.9, .8), "tan", .3, .2, seg=2, bseg=1), box((0, .4, .36), (.9, .9, .04), "red", 0), plate([(-.7, 0), (.7, 0), (.4, .7), (0, .35), (-.5, .8)], .06, "cream", (0, -.6, -.1), (70, 0, 0), b=0)
    for k in range(16):
        a, r = k * 2.4, 1.3 + (k * 29 % 10) * .1
        ball((cos(a) * r, sin(a) * r, .06), (.12, .09, .07), "yellow" if k % 3 else "orange", n=5)


def bones():
    """Somebody large had a roast, and even used a plate."""
    for x, y, t, s in ((0, 0, 20, 1.1), (.6, .9, 80, .9), (-.9, .7, 140, .8)):
        with at((x, y, .18), (0, 0, t), s):
            cyl((0, 0, 0), .13, 1.7, "cream", (0, 90, 0), 0, 6)
            for e in (-.9, .9):
                for w in (-.14, .14):
                    ball((e, w, 0), .2, "cream", n=6)
    for k in range(4):
        sweep([(-1.5 + k * .42, -1.4, .05), (-1.6 + k * .42, -1.1, .7 - k * .08), (-1.5 + k * .42, -.6, .85 - k * .1)], .07, "cream", 5)
    lathe([(0, .06), (.7, .08), (1.05, .24), (1.05, .16), (.7, 0)], "ceramic", (1.6, -.8, .02), n=12)
    return {"ground": 0, "reach": 1}


def can_spill():
    """Tins that rolled away."""
    for k in range(9):
        a, r = k * 2.4, .5 + k * .3
        up = k % 4 == 0
        with at((cos(a) * r, sin(a) * r, .55 if up else .36), (0, 0, k * 50)):
            m = ("red", "teal", "yellow")[k % 3]
            cyl((0, 0, 0), .36, 1, m, (0, 0, 0) if up else UP, 0, 9)
            for e in (-.5, .5):
                cyl((0, 0, e) if up else (0, e, 0), .38, .07, "chrome", (0, 0, 0) if up else UP, 0, 9)
            box((0, -.36, 0) if up else (0, 0, .36), (.4, .03, .5) if up else (.4, .5, .03), "cream", 0)
    return {"ground": 0, "reach": .8}


def glass_bits():
    """A broken bottle in its own puddle."""
    plate([(cos(a * .6) * (1.4 + .3 * sin(a * 2.3)), sin(a * .6) * (1.2 + .3 * cos(a * 1.7))) for a in range(10)], .03, "violet", (0, 0, .02), b=0)
    for k in range(9):
        a = k * 2.4
        plate([(0, 0), (.34, .06), (.12, .3)], .05, "green", (cos(a) * k * .16, sin(a) * k * .16, .06), (rnd.uniform(-20, 20), 0, k * 70), b=0)
    lathe([(0, 0), (.32, 0), (.32, .5), (.28, .62)], "green", (.5, .3, .05), n=9)
    return {"ground": 0, "reach": .5}


def drain():
    """Floor drain, 3 by 3."""
    box((0, 0, .02), (3, 3, .06), "ink", 0)
    for s in (-1, 1):
        box((s * 1.4, 0, .06), (.2, 3, .08), "steel", 0), box((0, s * 1.4, .06), (3, .2, .08), "steel", 0)
    for k in range(6):
        box((-1.1 + k * .44, 0, .05), (.16, 2.6, .08), "gunmetal", 0)
    return {"ground": 0, "reach": .3}


def floor_line():
    """A worn yellow line, 12 long, with black slants."""
    for k in range(8):
        if k != 5:
            plate([(-.5, -.45), (.2, -.45), (.7, .45), (0, .45)], .03, "yellow", (-5.2 + k * 1.5, 0, .02), b=0)
    return {"grad": 0, "reach": .1}


def basket():
    """One shopping basket, dropped in a hurry."""
    with at((0, 0, .1), (0, 0, 0)):
        for z, w, d in ((.1, 2, 1.4), (.55, 2.15, 1.5), (1, 2.3, 1.6)):
            for s in (-1, 1):
                box((0, s * d / 2, z), (w, .08, .26), "red", 0), box((s * w / 2, 0, z), (.08, d, .26), "red", 0)
        for x in (-.9, -.3, .3, .9):
            for s in (-1, 1):
                box((x, s * .75, .55), (.1, .1, 1), "darkred", 0)
        box((0, 0, .05), (2, 1.4, .08), "darkred", 0)
        sweep([(-1.1, 0, 1.1), (-1, .9, 1.5), (1, .9, 1.5), (1.1, 0, 1.1)], .08, "charcoal", 5)
        box((.3, .1, .5), (.7, .5, .8), "yellow", 0, (0, 12, 20)), cyl((-.5, -.1, .5), .28, .8, "teal", b=0, n=8)


MODELS = {
    "HangMeat": hang_meat, "BannerSale": banner("red", "-3%", "TODAY"), "BannerFresh": banner("darkgreen", "FRESH", "MOSTLY"), "BannerRun": banner("navy", "SHOP", "QUIETLY"), "Bunting": bunting,
    "WallSweets": wall_sweets, "WallKnives": wall_knives, "WallCrates": wall_crates, "WallBread": wall_bread, "WallTools": wall_tools, "WallDays": wall_days, "WallThermo": wall_thermo,
    "Feed": feed, "Bones": bones, "CanSpill": can_spill, "GlassBits": glass_bits, "Drain": drain, "FloorLine": floor_line, "Basket": basket,
}
if __name__ == "__main__":
    run(MODELS)
