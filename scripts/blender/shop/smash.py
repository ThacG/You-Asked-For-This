"""Supermarket smash pieces. Z up, -Y front, one stud per unit.
BOSSDESK=assets/.local/Smash sh scripts/blender/boss_desk/make.sh build ../shop/smash.py
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

UP = (90, 0, 0)


def piece(build, flying=False):
    """Centre the actual silhouette, including handles and broken ends."""
    def make():
        build()
        points = [v for p, *_ in TRIS for v in p]
        lo = Vector(tuple(map(min, zip(*points))))
        hi = Vector(tuple(map(max, zip(*points))))
        pivot = (lo + hi) * .5
        if not flying:
            pivot.z = lo.z
        for i, (p, *rest) in enumerate(TRIS):
            TRIS[i] = ([v - pivot for v in p], *rest)
        return dict(ground=None if flying else 0, reach=.1, grad=0 if flying else .1)
    return make


# Single servings of goods.py. Spin the labels into the profile so the bottoms
# are closed and there's no second can or bottle hidden under the wrapper.

def cereal(c, mark):
    h = 1.85
    box((0, 0, h / 2), (.78, 1.5, h), c, .035, seg=1)
    box((0, -.76, h * .62), (.62, .03, h * .36), "cream", 0)
    cyl((0, -.77, h * .34), .2, .05, mark, UP, 0, 8)
    box((0, -.765, h * .12), (.62, .04, .12), "ink", 0)


def can(c):
    lathe([(0, 0), (.33, 0), (.33, .16), (.345, .16), (.345, .78), (.33, .78), (.33, .94), (0, .94)],
          ["chrome", "steel", c, c, c, "steel", "chrome"], n=8)
    box((0, -.355, .48), (.2, .03, .26), "cream", 0)


def bottle():
    lathe([(0, 0), (.31, 0), (.325, .35), (.325, .85),
           (.31, 1.15), (.12, 1.55), (.12, 1.8), (.15, 1.8), (.15, 1.98), (0, 1.98)],
          ["green"] * 2 + ["cream"] + ["green"] * 3 + ["red"] * 3, n=8)


def jar():
    lathe([(0, 0), (.36, 0), (.38, .1), (.38, .8), (.3, .92), (.33, .92), (.33, 1.12), (0, 1.12)],
          ["darkred"] * 4 + ["white"] * 3, n=8)
    box((0, -.39, .45), (.36, .03, .34), "paper", 0)


def milk():
    box((0, 0, .65), (.74, .74, 1.3), "ceramic", 0)
    box((0, 0, .3), (.76, .76, .5), "blue", 0)
    plate([(-.37, 0), (.37, 0), (0, .46)], .72, "blue", (0, .36, 1.3), UP, b=0)
    box((0, 0, 1.82), (.1, .7, .2), "ceramic", 0)


def bag():
    lathe([(0, 0), (.1, 0), (.62, .25), (.68, .9), (.6, 1.55), (.1, 1.85), (0, 1.85)],
          "red", n=8, scale=(.78, .42, 1))
    box((0, 0, 1.86), (.92, .05, .16), "red", 0)
    ball((0, -.24, .9), (.3, .1, .3), "yellow", n=7)


def roll():
    lathe([(.12, 0), (.37, 0), (.37, .92), (.12, .92), (.12, 0)],
          ["snow", "snow", "snow", "tan"], n=10)


def soap():
    box((0, 0, .65), (.86, .6, 1.3), "blue", .12, seg=1)
    box((-.18, 0, 1.42), (.4, .4, .3), "blue", .05, seg=1)
    cyl((-.18, 0, 1.68), .16, .3, "white", b=0, n=8)
    box((.3, 0, 1.45), (.14, .3, .5), "blue", 0)
    box((0, -.315, .6), (.6, .04, .6), "cream", 0)


def duck():
    ball((0, .05, .42), (.42, .5, .4), "yellow", n=8)
    ball((0, -.18, 1.02), (.3, .3, .3), "yellow", n=6)
    box((0, -.5, .98), (.28, .24, .1), "orange", 0)
    for s in (-1, 1):
        box((s * .14, -.44, 1.12), (.07, .06, .09), "ink", 0)


def bread():
    ball((0, 0, 0), (.55, .8, .36), "crust", n=10)
    for k in (-1, 0, 1):
        box((0, k * .36, .29), (.62, .09, .12), "cream", 0, (0, 0, 22))


def apple(c="red"):
    ico((0, 0, 0), (.4, .4, .368), c, 1)
    box((0, 0, .36), (.05, .05, .14), "woodD", 0)


def cabbage():
    ico((0, 0, 0), (.5, .5, .42), "lettuce", 2, .3, 1.1, seed=1)


def fish():
    ball((0, 0, 0), (.42, 1, .24), "glazeL", n=8)
    plate([(0, 0), (.45, .5), (-.45, .5)], .08, "glaze", (0, .8, 0), b=0)
    ball((.3, -.7, .1), .1, "snow", n=6)


# Broken rails have a continuous cross section through the bend.

def bent(length, width, thick, c, rise=.32, kink=.25):
    rings = []
    for x, y, z in ((-.5, 0, rise), (-.12, kink, 0), (.04, kink, 0), (.5, 0, rise * .55)):
        rings.append([(length * x, y + s * width / 2, z + t * thick)
                      for s, t in ((-1, 0), (1, 0), (1, 1), (-1, 1))])
    loft(rings, c)


def board():
    bent(5.82, 2.14, .14, "steel")
    with at((0, -1.09, -.16)):
        bent(5.82, .07, .42, "white")
    box((1.8, -1.04, .15), (.72, .04, .3), "yellow", 0, (0, -4, -5))


def post():
    bent(7, .3, .26, "steel", .5, .66)
    for x in (-3.1, -2.6, -2.1):
        box((x, (x + 3.5) * .248, .76 - (x + 3.5) * .188), (.24, .12, .02), "gunmetal", 0, (0, 10, 14))


def panel():
    # Fold the sheet towards a single impact point.
    rim = [(-2, -1.5, .4), (-.3, -1.18, .2), (2, -1.5, .5), (2, 1.5, .42),
           (.6, 1.48, .51), (-2, 1.5, .4)]
    bm = bmesh.new()
    layers = []
    for dz in (0, .14):
        ring = [bm.verts.new((x, y, z + dz)) for x, y, z in rim]
        centre = bm.verts.new((-.4, -.2, dz))
        for i, v in enumerate(ring):
            bm.faces.new((ring[i - 1], v, centre))
        layers.append(ring)
    a, b = layers
    for i in range(len(a)):
        bm.faces.new((a[i - 1], a[i], b[i], b[i - 1])).material_index = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["gunmetal", "steel"], flat=True)


def plank():
    plate([(-2, -.35), (1.9, -.35), (1.45, -.08), (2, .02), (1.65, .35), (-2, .35)],
          .18, "woodL", b=.035, seg=1)
    for y in (-.18, .18):
        cyl((-1.72, y, .19), .065, .03, "steel", b=0, n=6)


def crate():
    box((0, 0, .75), (.36, .36, 1.5), "woodM", .04, seg=1)
    for turn in (0, 90):
        with at(rot=(0, 0, turn)):
            for z, length in ((.06, 2.6), (.83, 1.9)):
                plate([(.16, 0), (length, 0), (length - .42, .32), (length - .12, .65), (.16, .65)],
                      .16, "woodL", (0, .08, z), UP, b=0)


def shard():
    plate([(-.7, -.48), (.38, -.55), (.7, -.23), (-.35, .76)], .16, "glass", b=.04, seg=1)
    plate([(-.61, -.4), (-.46, -.32), (-.34, .51)], .015, "noteB", (0, 0, .155), b=0)


def screen():
    box((0, .1, .6), (1.6, 1, 1.2), "gunmetal", .08, seg=1)
    with at((0, 0, 1.9), (12, 0, 0)):
        box((0, 0, 0), (2.4, .5, 1.8), "charcoal", .12, seg=1)
        for s, c in ((-1, "g_cyan"), (1, "screen")):
            box((0, s * .27, 0), (2, .05, 1.4), c, 0)


def tile():
    outline = [(-1, -.8), (.22, -.84), (1, -.28), (.76, .55), (-.6, .86), (-1, .3)]
    plate(outline, .38, "stoneD", b=.09, seg=1)
    plate(outline, .12, "stone", (0, 0, .37), b=.04, seg=1)


def parcel():
    bent(4.4, 2.4, .42, "tan", .28, .18)
    with at((0, 0, .416)):
        bent(4.4, .4, .03, "cream", .28, .18)
    box((-2.21, .5, .5), (.04, .8, .36), "paper", 0)
    box((-2.21, -.6, .46), (.04, .5, .24), "red", 0)


# Wrecks. The sheets, labels and fallen stock sit in shallow layers.

def spill(x, y, z, turn, c):
    with at((x, y, z), (0, 0, turn)):
        box((0, 0, .2), (1.3, .95, .4), c, .12, seg=1)
        box((0, 0, .41), (.7, .5, .04), "cream", 0)


def shelf(low=False):
    box((0, 0, .09), (17.9, 4.8, .18), "charcoal", .05, seg=1)
    box((0, -2.42, .09), (17.5, .06, .16), "red", 0)
    for x, y, a in ((-5.9, 1, 5), (.1, 1.15, -6), (5.9, 1.2, 4),
                    (-5.8, -1.48, -8), (.1, -1.24, 4), (6, -1.4, -5)):
        with at((x, y, .18), (0, 0, a)):
            box((0, 0, .06), (5.56, 1.88, .12), "steel", 0)
            box((0, -1, .14), (5.56, .12, .28), "white", 0)
            box((-1.6, -1, .29), (.72, .14, .03), "yellow", 0)
    if low:
        with at((-3.8, 2.87, 0), (0, 0, -4)):
            bent(7, .3, .26, "steel")
    else:
        for s in (-1, 1):
            with at((s * 4.6, s * 3.13, 0), (0, 0, s * 8)):
                bent(8.4, .46, .32, "gunmetal")
    # Toppled cartons from GoodsMess, with their labels facing up.
    for x, y, a, c in ((-6.8, 1.2, -12, "blue"), (-5.6, 1, 18, "teal"),
                       (.1, -1.24, 16, "red"), (4.6, 1.1, 78, "yellow")):
        with at((x, y, .67), (-90, 0, a)):
            box((0, 0, 0), (.78, .74, 1.5), c, 0)
            box((0, -.38, .2), (.6, .03, .5), "cream", 0)


def freezer():
    box((0, 0, .13), (17.6, 4.6, .26), "snow", .07, seg=1)
    for s in (-1, 1):
        box((s * 8.65, 0, .32), (.6, 5, .64), "white", .09, seg=1)
        with at((0, s * 2.25, 0)):
            bent(17.4, .6, .5, "white", .22, s * .4)
            with at((0, s * .29, .26)):
                bent(17.4, .06, .16, "blue", .22, s * .4)
    for i, y, a in ((-2, .38, -22), (0, -.38, 9), (2, .38, 22)):
        with at((3 * i, y, .26), (0, 0, a)):
            box((0, 0, .08), (2.8, 1.9, .16), "glass", 0)
            for s in (-1, 1):
                box((0, s * .94, .1), (2.9, .16, .2), "steel", 0)
            box((0, .78, .22), (.9, .14, .12), "red", 0)
    for x, y, a, c in ((-6.3, .3, 1, "green"), (.3, -.52, -12, "orange"), (6, .2, 32, "blue")):
        spill(x, y, .42, a, c)


def till():
    # Two matching jagged cuts through the belt, pulled apart.
    for s, x, y, a in ((1, -3.52, -.53, -9), (-1, -.13, .24, 8)):
        with at((x, y, 0), (0, 0, a), (s, 1, 1)):
            edge = [(-1.5, -1.3), (1.51, -1.3), (1.15, -.56), (1.62, -.2),
                    (1.21, .6), (1.5, 1.3), (-1.5, 1.3)]
            plate(edge, .4, "rubber", b=.05, seg=1)
            for k in range(5):
                box((-1.25 + k * .5, 0, .415), (.08, 2.6, .03), "gunmetal", 0)
            for side in (-1, 1):
                box((0, 1.38 * side, .3), (3, .16, .6), "steel", 0)
    box((3.42, 0, .24), (3.42, 4, .48), "charcoal", .1, (0, 0, -6), 1)
    box((3.5, -.92, .5), (2, 1.4, .08), "ink", 0, (0, 0, -6))
    box((3.5, -.92, .56), (1.1, .9, .04), "g_red", 0, (0, 0, -6))
    with at((3.25, .8, .48), (0, 0, -14)):
        box((0, 0, .15), (1.2, 1.1, .3), "charcoal", .06, seg=1)
        for i, c in enumerate(("red", "yellow", "orange")):
            for j in range(3):
                box((-.36 + i * .36, -.34 + j * .3, .32), (.26, .22, .08), c, 0)
    spill(-3.3, -.58, .43, 16, "teal")
    spill(-.45, .4, .43, -22, "red")


def counter():
    box((0, .2, .15), (16, 3.6, .3), "woodM", .07, seg=1)
    for k in range(8):
        box((-7 + k * 2, -1.65, .15), (1.7, .12, .22), "cream", 0)
    for x, a in ((-5.3, 5), (0, -8), (5.3, 3)):
        with at((x, .28, .3), (0, 0, a)):
            box((0, 0, .07), (5.1, 2.9, .14), "steel", 0)
            box((0, 0, .18), (4.9, 2.4, .08), "woodL", 0)
            for i in range(3):
                ball((-1.6 + i * 1.48 + rnd.uniform(-.25, .25), rnd.uniform(-.68, .68), .49),
                     (.5, .4, .28), "crust", n=6)
    with at((0, -2.06, 0)):
        bent(15.6, .25, .2, "steel", .22, -.5)
        with at((0, 0, .2)):
            bent(15.6, .12, .12, "g_warm", .22, -.5)


def wreck_crate():
    box((0, .4, .1), (5.4, 4.6, .2), "woodD", .05, seg=1)
    for i in range(4):
        box((0, -.78 + i * 1.04, .25), (5.35, 1, .1), "woodM", 0)
    for s in (-1, 1):
        box((s * 2.73, .38, .39), (.16, 4.9, .78), "woodL", 0, (0, 0, s * 4))
        box((s * 1.5, 2.62, .41), (3, .16, .82), "woodL", 0, (0, 0, -s * 6))
    with at((-.8, -2.4, 0), (0, 0, -11)):
        plank()
        box((-.4, 0, .21), (1.6, .8, .06), "ink", 0)
        box((-.4, .1, .25), (1.1, .2, .04), "yellow", 0)
    for i, (x, y, z) in enumerate(((-2, 1.4, .3), (-1.2, 1.7, .3), (-.75, .86, .3), (.6, .5, .3),
                                    (1.5, .2, .3), (1.1, -.75, .3), (1.75, -1.48, .2), (2.4, -2.7, 0))):
        with at((x, y, z + .365), (0, 0, i * 37)):
            apple("green" if i % 3 == 1 else "red")


def rack():
    for s in (-1, 1):
        with at((0, 2.7 * s, 0)):
            bent(19.6, .6, .3, "orange", .16, s * .65)
        with at((s * 2.1, 3.82 * s, 0), (0, 0, 5)):
            bent(14, .42, .42, "blue", .32, -.44 * s)
            box((-6.3, 0, .78), (1.3, .65, .14), "yellow", 0, (0, 4, 0))
    for k in range(9):
        box((-8.9 + k * 2.22, 0, .1), (.5, 5.4, .2), "steel", 0, (0, 0, (k % 3 - 1) * 8))
    for x, a in ((-6.7, 81), (-1.2, 95), (6, 102)):
        with at((x, 0, .2), (0, 0, a)):
            parcel()


def pallet():
    for y in (-2.55, 0, 2.55):
        box((0, y, .16), (5.92, .59, .32), "woodD", 0)
    for i, a in enumerate((6, 1, -2, 8, -5, -2)):
        box((-2.59 + i * 1.036, 0, .39), (.703, 5.9, .14), "woodL", .03, (0, 0, a), 1)
    for x, y, a in ((-1.4, .57, 82), (1.23, -.4, 96)):
        with at((x, y, .46), (0, 0, a), (1.04, .74, .8)):
            parcel()


def fridge():
    box((0, 0, .12), (8, 6, .24), "charcoal", .06, seg=1)
    for s in (-1, 1):
        with at((1.84 * s, 0, .24), (0, 0, s * 4)):
            for x in (-1.65, 1.65):
                box((x, 0, .12), (.24, 6.4, .24), "steel", 0)
            for y in (-3.08, 3.08):
                box((0, y, .12), (3.3, .24, .24), "steel", 0)
            box((0, 2.9, .11), (3.1, .12, .12), "g_cyan", 0)
            box((-1.3, 0, .26), (.14, 2, .24), "chrome", 0)
            for d in (-1, 1):
                with at(scale=(d, d, 1)):
                    plate([(-1.54, -3), (1.54, -3), (1.54, .64), (.52, -.28), (-.52, .18), (-1.54, -.74)],
                          .06, "glass", (0, 0, .12), b=0)
            for y, a in ((-.65, 45), (1.3, -66)):
                if s == 1 and y < 0:
                    continue
                with at((-.44 if a > 0 else .7, y, .46), (90, 0, a)):
                    lathe([(0, 0), (.3, 0), (.3, .3), (.315, .3), (.315, .75), (.3, .75),
                           (.3, 1.05), (.12, 1.4), (.12, 1.65), (0, 1.65)],
                          ["blue", "blue", "cream", "cream", "cream", "blue", "blue", "white", "white"], n=6)


def desk():
    box((-1.8, 2.96, .15), (4.2, .3, .3), "gunmetal", .04, (0, 0, 8), 1)
    plate([(-4.5, -2.5), (1.2, -2.5), (1.7, -1.6), (1.6, -2.5), (4.5, -2.5),
           (4.5, 2.5), (-.3, 2.5), (-1.5, 1.4), (-1.1, 2.5), (-4.5, 2.5)],
          .4, "charcoal", b=.06, seg=1)
    for x, y, a in ((-2.8, .8, 16), (2.8, 1, -12)):
        with at((x, y, .4), (0, 0, a)):
            box((0, 0, .25), (2.6, 1.8, .5), "ink", .06, seg=1)
            box((0, 0, .53), (2.3, 1.5, .06), "g_cyan", 0)
            plate([(-1, -.7), (.15, -.12), (.6, -.3), (.1, .1), (.7, .75), (-.1, .13)],
                  .03, "ink", (0, 0, .56), b=0)
    with at((-.7, -1.03, .38), (0, 0, -14)):
        box((0, 0, .1), (4, 1.3, .2), "gunmetal", .04, seg=1)
        for k in range(10):
            box((-1.71 + k * .38, 0, .24), (.3, .95, .08), "ink", 0)
    torus((2.95, -1.15, .55), .5, .16, "crust", n=10, k=5)
    torus((2.95, -1.15, .63), .5, .13, "pink", n=10, k=5)


def locker():
    box((0, 0, .16), (5, 4.6, .32), "stoneD", .06, seg=1)
    for i, (x, y, a) in enumerate(((-1.66, .22, 5), (0, -.4, -4), (1.66, .31, -6))):
        with at((x, y, .32), (0, 0, a)):
            box((0, 0, .08), (1.5, 5.3, .16), "blue" if i == 2 else "teal", .04, seg=1)
            for k in range(4):
                box((0, 2.35 - k * .24, .18), (.9, .1, .04), "ink", 0)
            box((.5, .1, .24), (.16, .7, .16), "chrome", 0)
            box((0, .94, .18), (.8, .36, .04), "paper", 0)
            if i < 2:
                box((0, -1.3, .18), (.7, .7, .04), ("noteY", "pink")[i], 0, (0, 0, 12))
    spill(1.6, -1, .48, -9, "orange")


def display():
    box((0, 0, .115), (4, 4, .23), "red", .06, seg=1)
    box((0, -2.02, .12), (3, .05, .18), "yellow", 0)
    for i, (x, y, a) in enumerate(((-1.28, .9, 32), (-.2, 1.36, 78), (1.18, .85, -11),
                                    (-.65, -.1, -60), (.63, -.34, 38), (1.32, -1.35, 80))):
        c = "orange" if i % 2 else "teal"
        with at((x, y, .645), (90, 0, a)):
            lathe([(0, -.47), (.4, -.47), (.4, -.17), (.415, -.17), (.415, .15), (.4, .15), (.4, .47), (0, .47)],
                  ["chrome", c, "cream", "cream", "cream", c, "chrome"], n=8)
    box((-.68, -1.31, .29), (2.4, 1, .1), "yellow", 0, (0, 0, 9))
    box((-.68, -1.31, .36), (1.7, .3, .04), "red", 0, (0, 0, 9))


# Pushable props. The trolley rolls towards -Y, with the grip at +Y.

def trolley():
    for z, w, d in ((1.7, 1.21, 1.55), (2.6, 1.32, 1.65), (3.5, 1.43, 1.75)):
        for s in (-1, 1):
            box((s * w, -.35, z), (.1, 2 * d, .1), "chrome", 0)
            box((0, -.35 + s * d, z), (2 * w + .1, .1, .1), "chrome", 0)
    for s in (-1, 1):
        for k in range(5):
            t = k / 2 - 1
            sweep([(s * 1.21, -.35 + t * 1.55, 1.7), (s * 1.43, -.35 + t * 1.75, 3.5)], .06, "chrome", 4)
            if k in (1, 2, 3):
                sweep([(t * 1.21, -.35 + s * 1.55, 1.7), (t * 1.43, -.35 + s * 1.75, 3.5)], .06, "chrome", 4)
        sweep([(s * 1.43, 1.4, 3.5), (s * 1.36, 1.62, 3.86), (s * 1.32, 2.08, 3.86)], .1, "steel", 6)
        sweep([(s * 1.15, -1.66, 1.7), (s * 1.15, -1.55, .91), (s * 1.15, 1.23, .91),
               (s * 1.15, 1.18, 1.7)], .1, "steel", 6)
        for y in (-1.52, 1.16):
            box((s * 1.15, y, .65), (.14, .18, .58), "steel", 0)
            cyl((s * 1.15, y, .3), .3, .2, "ink", (0, 90, 0), 0, 10)
            cyl((s * 1.15, y, .3), .15, .23, "red", (0, 90, 0), 0, 8)
    for k in range(5):
        box((0, -1.55 + .6 * k, 1.7), (2.42, .07, .07), "chrome", 0)
    cyl((0, 2.08, 3.86), .14, 2.92, "red", (0, 90, 0), 0, 10)


def chair():
    for a in range(5):
        with at(rot=(0, 0, a * 72)):
            box((.6, 0, .32), (1.1, .16, .14), "ink", .035, (0, 6, 0), 1)
            cyl((1.1, 0, .14), .14, .19, "rubber", UP, 0, 10)
            cyl((1.1, 0, .14), .065, .21, "chrome", UP, 0, 6)
    cyl((0, 0, 1), .13, 1.6, "chrome", b=0, n=10)
    cyl((0, 0, .53), .21, .52, "ink", b=0, n=10)
    box((0, 0, 1.95), (1.9, 1.9, .36), "navy", .1)
    box((0, .9, 3.3), (1.7, .3, 1.9), "navy", .1)
    sweep([(0, .36, 1.76), (0, 1.05, 1.76), (0, 1.05, 2.9)], .14, "ink", 6)


GOODS = {
    "OneCereal": lambda: cereal("red", "yellow"), "OneCereal2": lambda: cereal("violet", "pink"),
    "OneCan": lambda: can("red"), "OneCan2": lambda: can("blue"), "OneBottle": bottle, "OneJar": jar,
    "OneMilk": milk, "OneBag": bag, "OneRoll": roll, "OneSoap": soap, "OneDuck": duck, "OneBread": bread,
    "OneApple": apple, "OneCabbage": cabbage, "OneFish": fish,
}
CHUNKS = {
    "ChunkBoard": board, "ChunkPost": post, "ChunkPanel": panel, "ChunkPlank": plank, "ChunkCrate": crate,
    "ChunkGlass": shard, "ChunkScreen": screen, "ChunkTile": tile, "ChunkBox": parcel,
}
WRECKS = {
    "WreckShelf": shelf, "WreckShelfLow": lambda: shelf(True), "WreckFreezer": freezer, "WreckTill": till,
    "WreckCounter": counter, "WreckCrate": wreck_crate, "WreckRack": rack, "WreckPallet": pallet,
    "WreckFridge": fridge, "WreckDesk": desk, "WreckLocker": locker, "WreckDisplay": display,
}
MODELS = {name: piece(fn, True) for name, fn in {**GOODS, **CHUNKS}.items()}
MODELS.update({name: piece(fn) for name, fn in WRECKS.items()})
MODELS.update(OneTrolley=piece(trolley), OneChair=piece(chair))

if __name__ == "__main__":
    run(MODELS)
