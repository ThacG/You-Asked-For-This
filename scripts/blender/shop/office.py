"""Abandoned office set. Z up, front -Y. Run from the repository root:
BOSSDESK=assets/.local/Office sh scripts/blender/boss_desk/make.sh build ../shop/office.py
"""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk")]
from kit import *  # noqa: F403


def piece(build, size=None, pivot="floor"):
    """Fit irregular silhouettes including castors and torn edges. Keep normal directions under scaling."""
    def make():
        build()
        points = [v for p, *_ in TRIS for v in p]
        lo, hi = (Vector(tuple(map(f, zip(*points)))) for f in (min, max))
        origin = (lo + hi) * .5
        if pivot == "floor":
            origin.z = lo.z
        elif pivot == "wall":
            origin.y = hi.y
        scale = Vector([target / extent if target else 1
                        for target, extent in zip(size or (None,) * 3, hi - lo)])
        normal = Vector([1 / s for s in scale])
        for i, (p, n, m, g) in enumerate(TRIS):
            TRIS[i] = ([(v - origin) * scale for v in p], [(v * normal).normalized() for v in n], m, g)
        return dict(ground=0 if pivot == "floor" else None, reach=.1, grad=.1 if pivot == "floor" else 0)
    return make


def block(x, y, z, w, d, h, m, b=0, turn=0):
    """Small bevels on hero edges only. Position by bottom centre."""
    box((x, y, z + h / 2), (w, d, h), m, b, (0, 0, turn), seg=1)


def print_on(pts, m, c=(0, 0, 0), rot=UPRIGHT):
    """One-sided ink on a flat surface. Outline in counterclockwise order."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new((x, y, 0)) for x, y in pts])
    with at(c, rot):
        emit(bm, m)


def label(x, y, z, w, h, m, turn=0):
    a, b = w / 2, h / 2
    print_on([(-a, -b), (a, -b), (a, b), (-a, b)], m, (x, y, z), (90, turn, 0))


def unhappy(x, y, z, scale=1):
    with at((x, y, z), (0, -8, 0), scale):
        block(0, -.017, -.48, 1, .034, .96, "noteY")
        for s in (-1, 1):
            label(.2 * s, -.039, .13, .086, .17, "soil")
        print_on([(-.28, -.31), (-.12, -.16), (.12, -.16), (.28, -.31),
                  (.28, -.21), (.13, -.08), (-.13, -.08), (-.28, -.21)], "soil", (0, -.04, 0))


# Desk litter. The same keys, file tabs and coffee rings survive a smash.

def folder():
    block(0, 0, 0, 1.68, 1.19, .034, "woodL")
    block(.07, .15, .034, 1.53, 1.26, .075, "paper", turn=-6)
    plate([(-.84, -.6), (.84, -.6), (.84, .43), (-.08, .43),
           (-.17, .56), (-.73, .56), (-.84, .47)], .035, "tan", (0, 0, .109), b=0)
    block(-.44, .46, .144, .39, .095, .012, "cream")
    block(.43, -.31, .144, .53, .17, .012, "paper")
    block(-.815, 0, .025, .05, 1.1, .09, "woodM")


def paper():
    for i, a in enumerate((-11, 7, -4)):
        block(i * .034, .025 * i, .034 * i, 1.2, 1.53, .034, ("cream", "white", "paper")[i], turn=a)
    # A buckled corner and a concertina fold.
    rings = []
    for x, a, b in ((-.61, .18, .11), (-.32, .102, .102), (.1, .16, .23), (.36, .102, .102), (.6, .3, .115)):
        rings.append([(x, -.69, a), (x, .77, b), (x, .77, b + .024), (x, -.69, a + .024)])
    loft(rings, "white")


def mug():
    lathe([(0, 0), (.31, 0), (.36, .055), (.38, .8), (.316, .8), (.309, .61), (0, .61)],
          ["tan", "cream", "cream", "paper", "tan", "coffee"], n=9)
    sweep([(.33, 0, .64), (.58, 0, .64), (.67, 0, .51), (.62, 0, .29), (.33, 0, .19)], .074, "cream", 4)


def binder():
    for z in (0, .33):
        block(0, 0, z, 1.47, 1.93, .06, "stoneD")
    block(-.68, 0, .06, .11, 1.93, .27, "stoneD")
    block(.016, 0, .06, 1.31, 1.81, .27, "paper")
    block(-.18, .41, .39, .77, .46, .024, "cream")
    for i in range(2):
        block(-.25, .5 - i * .15, .414, .51 - i * .16, .052, .012, "gunmetal")
    with at((-.735, 0, .2), (0, 0, -90)):
        label(-.22, -.004, 0, .94, .21, "paper")
        cyl((.61, -.008, 0), .097, .022, "ink", UPRIGHT, 0, 8)


def keyboard():
    block(0, 0, 0, 2.78, 1.03, .16, "tan", .054)
    for i in range(4):
        block(-.34, .335 - i * .184, .16, 1.89, .142, .07, "cream" if i else "stone")
    block(-.35, -.39, .16, 1.1, .13, .07, "cream")
    for i in range(3):
        block(.99, .23 - i * .25, .16, .54, .195, .07, "paper")


def stapler():
    block(0, 0, 0, 1.37, .45, .127, "charcoal", .042)
    block(.38, 0, .127, .38, .34, .032, "steel")
    block(-.47, 0, .12, .27, .34, .24, "rubber")
    with at((-.47, 0, .28), (0, -9, 0)):
        block(.45, 0, 0, 1.16, .32, .12, "steel")
        block(.46, 0, .106, 1.39, .47, .23, "woodD", .082)


def desk(bare=False):
    block(0, 0, 3.04, 9, 5, .36, "woodM", .085)
    block(0, 0, 2.91, 8.78, 4.79, .13, "woodD", .038)
    block(0, 1.94, .72, 8.33, .22, 2.2, "tan", .046)
    block(-4, .07, .16, .33, 4.15, 2.75, "cream", .06)
    block(-4, .07, 0, .4, 4.17, .18, "soil", .03)
    block(3, .43, 0, 2.39, 3.3, .24, "soil", .04)
    block(3, .43, .24, 2.54, 3.36, 2.67, "tan", .069)
    for i in range(3):
        z = .31 + i * .855
        y = -2.13 if bare and i == 1 else -1.34
        if y < -2:
            block(3, -1.65, z + .08, 2.21, .85, .11, "woodD")
            for x in (1.98, 4.02):
                block(x, -1.65, z + .17, .13, .85, .45, "woodL")
        block(3, y, z, 2.37, .2, .793, "cream", .046)
        block(3, y - .22, z + .42, .87, .27, .145, "soil", .03 if bare else 0)
    if bare:
        return
    with at((-.86, .82, 3.4), (0, 0, -5)):
        block(0, 0, 0, 2.25, 1.72, .2, "tan", .07)
        cyl((0, 0, .27), .69, .18, "stoneD", b=0, n=8)
        # Tapering CRT, stepped plastic bezel and deep, blank phosphor.
        loft([[(-w, y, .44), (w, y, .44), (w, y, h), (-w, y, h)]
              for y, w, h in ((-.55, 1.37, 2.46), (.08, 1.37, 2.46), (.94, .92, 2.18), (1.31, .92, 2.18))], "tan")
        block(0, -.77, .34, 2.99, .58, 2.26, "cream", .11)
        block(0, -1.076, .72, 2.58, .084, 1.67, "soil", .04)
        block(0, -1.128, .8, 2.39, .062, 1.5, "charcoal", .03)
        label(-.85, -1.163, 2.05, .38, .038, "stone")
        label(-1, -1.163, 1.96, .08, .18, "stone")
        block(1.08, -1.09, .48, .3, .092, .14, "stoneD")
        label(.76, -1.066, .54, .113, .076, "moss")
        with at((0, 1.31, 0), (0, 0, 180)):
            for i in range(5):
                label(-.53 + i * .26, -.006, 1.69, .12, .6, "woodD")
        unhappy(-1.08, -1.06, .55, .46)
    with at((-.77, -1.41, 3.4), (0, 0, -5)):
        keyboard()
    with at((2.74, .35, 3.4), (0, 0, 8)):
        block(0, 0, 0, 2.04, 2.58, .13, "stoneD", .03)
        for s in (-1, 1):
            block(.96 * s, 0, .125, .12, 2.58, .45, "stoneD")
        block(0, 1.21, .13, 1.82, .15, .44, "stoneD")
        block(0, -.15, .13, 1.71, 2.17, .21, "paper")
        block(.01, -.31, .34, 1.5, 2.09, .035, "white", turn=-8)


# Upholstery, partition and dusty plastic leaves.

def chair():
    for i in range(5):
        with at(rot=(0, 0, i * 72 - 18)):
            box((.72, 0, .37), (1.31, .21, .18), "charcoal", .044, (0, 6, 0), 1)
            cyl((1.32, 0, .18), .18, .22, "rubber", UPRIGHT, 0, 8)
            cyl((1.32, 0, .18), .076, .245, "steel", UPRIGHT, 0, 6)
    cyl((0, 0, .61), .22, .74, "charcoal", b=0, n=8)
    cyl((0, 0, 1.29), .147, .76, "steel", b=0, n=8)
    block(0, -.05, 1.63, 2.14, 2.16, .2, "charcoal", .07)
    rbox((0, -.08, 1.82), (2.28, 2.36, .41), "stoneD", .32, .115, seg=2, bseg=1)
    sweep([(0, .33, 1.71), (0, 1.31, 1.71), (0, 1.31, 3.56)], .16, "charcoal", 6)
    with at((0, 1.09, 3.41), (-6, 0, 0)):
        with at((0, .235, 0), UPRIGHT):
            rbox((0, 0, 0), (2.04, 1.98, .48), "stoneD", .39, .15, seg=2, bseg=1)
    for s in (-1, 1):
        sweep([(s * .93, -.14, 1.7), (s * 1.31, -.14, 1.7), (s * 1.31, -.14, 2.63)], .097, "charcoal", 5)
        block(s * 1.31, -.18, 2.58, .34, 1.49, .2, "rubber", .068)


def waiting():
    for s in (-1, 1):
        x = 1.34 * s
        sweep([(x, -1.31, .085), (x, 1.13, .085), (x, 1.24, .2), (x, 1.24, 1.52),
               (x, 1.12, 1.64), (x, -1.19, 1.64), (x, -1.3, 1.52), (x, -1.3, .07)], .105, "woodD", 6)
        sweep([(x, -.84, 1.62), (x, -.84, 2.37), (x, 1.17, 2.37), (x, 1.27, 3.15)], .1, "woodD", 6)
        block(x, -.04, 2.34, .36, 2.02, .19, "woodM", .07)
    block(0, -.13, 1.52, 2.71, 2.31, .2, "woodD", .055)
    rbox((0, -.15, 1.71), (2.51, 2.45, .42), "tan", .23, .12, seg=2, bseg=1)
    with at((0, 1.14, 2.82), (-9, 0, 0)):
        box((0, .14, 0), (2.8, .18, 1.28), "woodD", .065, seg=1)
        box((0, -.09, 0), (2.46, .4, 1.34), "tan", .145, seg=1)
        for x in (-.67, 0, .67):
            cyl((x, -.292, .03), .056, .033, "woodM", UPRIGHT, 0, 8)


def plant():
    lathe([(0, 0), (.83, 0), (.92, .11), (.96, .26), (.89, .31), (1.09, 1.42),
           (1.16, 1.46), (1.16, 1.7), (1.08, 1.76), (1.01, 1.76), (.99, 1.59), (0, 1.59)],
          ["woodD", "woodD", "woodM", "woodD", "tan", "woodM", "cream", "cream", "tan", "woodD", "soil"], n=12)
    # Fold each spear along a raised centre rib. Older leaves arc down and yellow at the tips.
    for i in range(17):
        a = i * 137.51
        length = 1.45 - .057 * i + .12 * sin(i * 4)
        height = 1.06 + .136 * i
        width = .33 - .006 * i
        rings = []
        for t, spread, rise in ((0, .15, 0), (.28, .66, .58), (.66, 1, .95), (.85, .72, 1), (1, .033, .68 + .022 * i)):
            x, z = .12 + t * length, 1.56 + height * rise
            w = width * spread
            rings.append([(x - w * .42, 0, z + w * .28), (x, -w, z), (x + .035, 0, z - .032), (x, w, z)])
        with at(rot=(0, 0, a)):
            loft(rings, ("moss", "leafC", "moss", "leafA", "moss", "tan")[i % 6] if i < 6 else ("moss", "leafA", "leafC")[i % 3])


def cubicle():
    block(0, 0, .28, 9.64, .52, 4.62, "tan", .074)
    block(0, 0, .15, 9.84, .62, .36, "stoneD", .049)
    block(0, 0, 4.76, 10, .68, .24, "cream", .074)
    for s in (-1, 1):
        block(s * 4.81, 0, .13, .38, .68, 4.69, "cream", .059)
        block(s * 4.66, 0, 0, .65, 1, .19, "charcoal", .047)
        block(0, s * .27, 3.91, 9.42, .055, .094, "woodD")
        for x in (-4, 4):
            block(x, s * .311, .24, .47, .052, .19, "rubber")
    with at((-2.33, -.26, 3.06), (0, 6, 0)):
        block(0, -.022, -.9, 1.44, .044, 1.8, "paper")
        label(-.11, -.05, .51, .94, .14, "stoneD")
        for i, w in enumerate((1.12, .8, .98, .57)):
            label(-.57 + w / 2, -.05, .16 - i * .19, w, .056, "stone")
        cyl((0, -.082, .78), .078, .096, "woodM", UPRIGHT, 0, 8)
    unhappy(-1.03, -.26, 2.77, .8)




# Storage. Reuse the pulls and label holders on dislodged drawer fronts.

def drawer(w, m, bevel=True):
    block(0, .092, -.74, w, .184, 1.48, m, .044 if bevel else 0)
    label(0, -.005, .31, 1.46, .44, "woodD")
    label(0, -.011, .31, 1.31, .316, "paper")
    label(-.22, -.017, .33, .64, .076, "stoneD")
    label(0, -.005, -.2, 1.35, .39, "soil")
    block(0, -.109, -.21, 1.42, .22, .17, "steel", .026 if bevel else 0)


def files(row=False):
    w, depth = (4.5, 4) if row else (5, 3)
    for i in range(4 if row else 1):
        x = (i - 1.5) * w if row else 0
        m = "cream" if i != 2 else "tan"
        front = -depth / 2 + (1.39 if row else 1.05)
        with at((x, front, 0)):
            d = depth / 2 - front
            block(0, d / 2, 0, w - .24, d - .1, .34, "stoneD", .04 if not row else 0)
            block(0, d / 2, .32, w, d, 6.68, "tan" if i != 2 else "woodL", 0 if row else .086)
            block(0, -.018, .378, w - .23, .048, 6.427, "soil")
            for j in range(4):
                z = 1.2 + 1.596 * j
                gap = ({(0, 1): .95, (1, 3): .38, (3, 2): .72}.get((i, j), 0)
                       if row else (.61 if j == 2 else 0))
                if gap:
                    block(0, -gap / 2, z - .63, w - .68, gap + .12, .82, "woodD")
                    for s in (-1, 1):
                        block(s * (w / 2 - .42), -gap / 2, z + .17, .12, gap + .1, .31, "stone")
                    for k in range(3):
                        block(0, -gap * (.17 + k * .32), z + .18, w - 1.08, gap * .25,
                              .42 + .075 * (k % 2), ("cream", "woodL", "paper")[k])
                with at((0, -.22 - gap, z)):
                    drawer(w - .39, m, not row)
    if row:
        for x, y, a, h in ((-6.7, .63, -7, .53), (-4.1, .56, 11, .31), (5.7, .61, 3, .82)):
            with at((x, y, 7), (0, 0, a)):
                block(0, 0, 0, 2.23, 1.8, h, "paper")
                block(0, 0, h, 2.27, 1.83, .061, "tan")
                block(.26, 0, 0, .32, 1.86, h + .074, "woodM")


def archive():
    for k, (x, y, a) in enumerate(((-1.22, -1.21, -4), (1.19, -1.16, 4), (-1.15, 1.21, 2),
                                   (1.22, 1.21, -6), (-.95, -.83, 9), (.97, 1.05, 78))):
        with at((x, y, 2 if k >= 4 else 0), (0, 0, a)):
            block(0, 0, 0, 2.04, 2.12, 1.68, "tan" if k % 3 else "woodL", .047)
            block(0, 0, 1.67, 2.19, 2.26, .33, "cream" if k % 2 else "tan", .047)
            for turn in (0, 180):
                with at(rot=(0, 0, turn)):
                    label(0, -1.065, 1.34, .77, .22, "soil")
                    label(-.11, -1.066, .68, 1.24, .62, "paper")
                    for j in range(2):
                        label(-.29 + .1 * j, -1.072, .79 - .2 * j, .63 + .2 * j, .071, "stoneD")
            block(-.49, 0, 2, .31, 2.22, .018, "woodM")


def rack_unit(z, lit=False):
    block(0, .11, z, 4.03, .22, .79, "stoneD")
    label(-.38, -.008, z + .39, 2.53, .51, "rubber")
    for i in range(7):
        label(-1.44 + .35 * i, -.015, z + .39, .105, .38, "gunmetal")
    label(1.38, -.008, z + .36, .85, .45, "charcoal")
    for i in range(2):
        block(1.18 + .35 * i, -.024, z + .31, .18, .054, .12, "g_mint" if lit and not i else "steel")


def rack():
    block(0, .23, 0, 4.84, 3.4, .32, "rubber", .064)
    block(0, .21, .31, 5, 3.58, 7.69, "gunmetal", .11)
    block(0, -1.61, .47, 4.17, .14, 7.16, "ink")
    for s in (-1, 1):
        block(2.25 * s, -1.77, .32, .39, .46, 7.68, "stone", .058)
        with at((2.5 * s, 0, 0), (0, 0, 90 * s)):
            for z in (1, 6.94):
                for j in range(4):
                    label(0, -.006, z + .15 * j, 2.18, .081, "charcoal")
    with at((0, -1.89, .54)):
        for i in range(8):
            rack_unit(.878 * i, i in (1, 5, 6))
    with at((0, 2, 0), (0, 0, 180)):
        label(0, -.005, 4.12, 4.23, 6.74, "charcoal")
        for z in (1.26, 5.72):
            for i in range(6):
                label(0, -.012, z + i * .21, 3.45, .106, "gunmetal")
        label(1.22, -.011, 4.35, 1.17, .59, "tan")
        label(1.22, -.018, 4.38, .84, .137, "soil")


# Break room and meeting room.

def podium_phone():
    for a in (0, 120, 240):
        with at(rot=(0, 0, a)):
            plate([(-.64, 0), (-.41, -1.28), (-.29, -1.42), (.29, -1.42), (.41, -1.28), (.64, 0)],
                  .24, "charcoal", b=.035, seg=1)
            for j in range(3):
                with at((0, -1.22 + .13 * j, .245), (-90, 0, 0)):
                    label(0, 0, 0, .5, .065, "stoneD")
    cyl((0, 0, .31), .67, .2, "stoneD", b=.05, n=10)
    cyl((0, 0, .42), .48, .04, "rubber", b=0, n=10)
    for j in range(4):
        block(0, -.25 + j * .16, .44, .58, .058, .023, "gunmetal")


def conference():
    rbox((0, 0, 2.84), (14, 6, .36), "woodM", 1.38, .085, seg=3, bseg=1)
    rbox((0, 0, 2.7), (13.73, 5.76, .15), "woodD", 1.32, .0, seg=3)
    block(0, 0, 1.13, 8.87, .38, 1.59, "woodD")
    for s in (-1, 1):
        block(s * 4.39, 0, 0, .98, 4.22, .23, "soil")
        block(s * 4.39, 0, .21, .69, 3.8, 2.51, "tan", .09)
    with at((0, 0, 3.2)):
        podium_phone()
    for x, y in ((-4.65, -1.61), (4.28, -.98), (2.9, 1.96)):
        lathe([(0, 0), (.24, 0), (.35, .79), (.315, .79), (.296, .63), (0, .63)],
              ["tan", "paper", "cream", "tan", "coffee"], (x, y, 3.2), n=8)
    with at((-3.3, 1.14, 3.2), (0, 0, 17)):
        folder()


def coffee_machine():
    block(0, 0, 0, 2.14, 1.85, .21, "charcoal", .059)
    block(0, .56, .18, 2.06, .68, 1.4, "soil")
    block(0, 0, 1.47, 2.12, 1.84, .53, "charcoal", .088)
    block(0, -.29, 1.29, 1.09, .89, .2, "stoneD")
    label(-.42, -.927, 1.74, .83, .19, "tan")
    label(.71, -.927, 1.74, .23, .21, "woodL")
    lathe([(0, .21), (.43, .21), (.56, .34), (.56, .76), (.37, 1.03), (.44, 1.08), (.44, 1.17), (0, 1.17)],
          ["ink", "stoneD", "coffee", "stoneD", "rubber", "rubber", "rubber"], (-.12, -.36, 0), n=9)
    sweep([(.18, -.36, 1.06), (.68, -.36, 1.06), (.72, -.36, .55), (.39, -.36, .47)], .095, "rubber", 4)


def counter():
    block(0, 0, 0, 13.28, 3.45, .32, "soil")
    block(0, .12, .31, 13.62, 3.34, 3.32, "woodD")
    for i in range(6):
        x = (i - 2.5) * 2.24
        block(x, -1.64, .39, 2.17, .2, 3.17, "tan", .049)
        block(x + (.77 if i % 2 == 0 else -.77), -1.813, 2.3, .14, .2, .85, "soil")
    # Shallow recessed steel bowl in the laminate.
    top = plate_bm([(-7, -2), (7, -2), (7, 2), (-7, 2)], .38, .061, 1)
    hole = plate_bm([(-4.9, -1.25), (-1.2, -1.25), (-1.2, .88), (-4.9, .88)], .44)
    bmesh.ops.translate(hole, vec=(0, 0, .064), verts=hole.verts)
    with at((0, 0, 3.62)):
        emit(carve(top, [(hole, 1)]), ["cream", "stoneD"])
    block(-3.05, -.18, 3.684, 3.66, 2.09, .04, "steel")
    cyl((-3.05, .25, 3.73), .17, .035, "rubber", b=0, n=8)
    sweep([(-3.05, 1.29, 3.96), (-3.05, 1.29, 5.1), (-3.05, 1.07, 5.34),
           (-3.05, .24, 5.34), (-3.05, .07, 5.14), (-3.05, .07, 4.91)], .119, "chrome", 6)
    for x in (-3.76, -2.34):
        cyl((x, 1.29, 4.13), .18, .26, "stoneD", b=0, n=7)
    with at((4.58, .53, 4)):
        coffee_machine()


def cooler():
    block(0, .03, 0, 2.45, 2.39, .22, "stoneD", .057)
    block(0, .15, .2, 2.38, 2.09, 2.82, "cream", .11)
    block(0, 0, 2.89, 2.5, 2.5, .31, "tan", .074)
    block(0, -1.03, 1.38, 1.79, .35, .17, "stoneD", .057)
    label(0, -.901, 2.19, 1.75, 1.35, "stoneD")
    for s in (-1, 1):
        block(s * .42, -1.015, 2.43, .34, .42, .29, "paper", .054)
        block(s * .42, -1.17, 2.66, .24, .13, .21, "woodM" if s == -1 else "gunmetal")
        cyl((s * .42, -1.11, 2.34), .093, .21, "charcoal", b=0, n=7)
    lathe([(0, 3.17), (.45, 3.17), (.48, 3.38), (.86, 3.62), (.96, 3.72), (.96, 3.89),
           (.89, 3.93), (.89, 4.56), (.96, 4.61), (.96, 4.82), (.84, 4.96), (.61, 5), (0, 5)],
          ["gunmetal", "gunmetal", "noteB", "noteB", "glazeL", "glazeL", "noteB", "glazeL", "glazeL", "noteB", "snow", "snow"], n=12)
    with at((0, 1.195, 0), (0, 0, 180)):
        for j in range(5):
            label(0, -.005, .66 + .144 * j, 1.49, .069, "stoneD")


def jam():
    # Feed a continuous pleated page out of the slot.
    rings = []
    for y, z, shift in ((0, 0, 0), (-.35, .02, 0), (-.57, .24, .09), (-.73, .07, .16),
                        (-.94, .16, .18), (-1.16, -.19, .25), (-1.2, -.8, .21)):
        rings.append([(x + shift, y, z + dz) for x, dz in ((-.85, 0), (.85, 0), (.85, .048), (-.85, .048))])
    loft(rings, "paper")


def copier():
    block(-.31, .45, 0, 3.36, 2.7, .28, "charcoal", .063)
    block(-.31, .45, .26, 3.76, 2.98, 2.82, "tan", .091)
    for i in range(2):
        z = .38 + i * .851
        block(-.31, -1.11, z, 3.55, .21, .78, "cream", .05)
        block(-.31, -1.29, z + .36, 1.21, .18, .18, "stoneD")
    block(-.31, -.9, 2.13, 3.61, .43, .81, "charcoal")
    with at((-.56, -1.11, 2.59)):
        jam()
    block(-.31, .3, 2.94, 4.29, 3.28, .53, "cream", .089)
    block(-.31, .53, 3.46, 3.99, 2.76, .13, "rubber")
    block(-.31, .54, 3.58, 4.05, 2.79, .42, "cream", .107)
    block(-.04, -1.28, 3.29, 2.36, .69, .22, "stoneD", .048)
    block(-.53, -1.28, 3.51, .91, .42, .034, "charcoal")
    for j in range(3):
        block(.085 + .19 * j, -1.28, 3.51, .12, .39, .048, "cream")
    cyl((.84, -1.28, 3.54), .156, .065, "moss", b=0, n=8)
    with at((1.51, .41, 2.37), (0, -15, 0)):
        block(.5, 0, 0, 1.14, 2.19, .13, "charcoal")
        block(.49, 0, .13, .95, 1.91, .118, "paper")
    with at((-.31, 1.94, 0), (0, 0, 180)):
        for i in range(6):
            label(.88, -.005, .86 + i * .17, 1.09, .084, "woodD")



# Wall fittings. Local XZ is the print plane. The mounting surface is y = 0.

def clock():
    lathe([(0, 0), (.84, 0), (.9, .06), (.9, .19), (.85, .24), (.77, .24), (.75, .19), (0, .19)],
          ["soil", "woodD", "woodD", "woodM", "woodM", "soil", "paper"], rot=UPRIGHT, n=16)
    for i in range(12):
        with at(rot=(0, i * 30, 0)):
            label(0, -.196, .633, .057 if i % 3 else .087, .12 if i % 3 else .19, "soil")
    # The minute hand has folded under its own weight.
    label(.226, -.207, .042, .526, .083, "soil", -11)
    print_on([(-.05, .035), (-.28, -.22), (-.23, -.67), (-.15, -.67),
              (-.19, -.26), (.03, -.02)], "charcoal", (0, -.214, 0))
    cyl((0, -.222, 0), .087, .067, "woodM", UPRIGHT, 0, 8)


def phone():
    block(0, -.111, -.61, 1.2, .222, 1.51, "cream", .07)
    block(-.316, -.291, -.315, .291, .184, .94, "woodD", .054)
    for z in (-.43, .46):
        block(-.316, -.347, z, .407, .306, .339, "soil", .068)
    label(.252, -.228, .568, .483, .31, "tan")
    label(.252, -.234, .59, .344, .056, "soil")
    for i in range(4):
        for j in range(3):
            label(.08 + j * .173, -.23, .23 - i * .174, .128, .124, "stoneD")
    block(.246, -.238, -.471, .41, .045, .082, "woodM")
    sweep([(-.32, -.332, -.41), (-.32, -.333, -.74), (-.24, -.32, -.868),
           (.046, -.275, -.868), (.149, -.2, -.779), (.15, -.163, -.596)], .033, "charcoal", 5)


def notice():
    block(0, -.036, -1.5, 2.4, .072, 3, "woodD", .028)
    label(0, -.075, 0, 2.24, 2.84, "paper")
    label(0, -.079, .232, 2.04, 2.11, "tan")
    print_on(arcpts(.358, 0, 330, 11), "cream", (.453, -.083, .78))
    print_on([(-1.02, -.818), (1.02, -.818), (1.02, .19), (.64, .49),
              (.2, .09), (-.38, .93), (-1.02, .02)], "stoneD", (0, -.086, 0))
    print_on([(-.69, .49), (-.48, .6), (-.34, .44), (-.23, .58), (-.105, .53),
              (-.38, .93)], "cream", (0, -.089, 0))
    print_on([(-1.02, -.818), (1.02, -.818), (1.02, -.02), (.32, -.63), (-1.02, .14)],
             "soil", (0, -.092, 0))
    # The little expedition has planted its victory flag in the valley.
    label(.29, -.095, -.29, .046, .694, "paper")
    print_on([(.3, -.17), (.749, -.066), (.3, .059)], "noteY", (0, -.098, 0))
    label(0, -.082, -1.035, 1.56, .089, "woodD")
    label(0, -.082, -1.22, .81, .05, "tan")


def socket():
    block(0, -.031, -.55, .8, .062, 1.1, "cream", .026)
    for z in (-.242, .242):
        with at((0, -.062, z), UPRIGHT):
            rbox((0, 0, 0), (.506, .426, .038), "tan", .126, 0, seg=2)
        for s in (-1, 1):
            label(.1 * s, -.104, z + .052, .053, .154, "soil")
        label(0, -.104, z - .103, .075, .074, "soil")
    cyl((0, -.067, 0), .035, .028, "stoneD", UPRIGHT, 0, 6)


def wall_vent():
    block(0, -.085, -.8, 3, .17, 1.6, "tan", .05)
    label(0, -.176, 0, 2.68, 1.31, "soil")
    for j in range(6):
        box((0, -.227, -.54 + .213 * j), (2.62, .177, .088), "cream", 0, (-32, 0, 0))
    for x in (-1.4, 1.4):
        for z in (-.68, .68):
            cyl((x, -.175, z), .043, .03, "stoneD", UPRIGHT, 0, 6)


def sign():
    for a in (0, 180):
        with at(rot=(0, 0, a)):
            with at((0, -.633, .02), (-12, 0, 0)):
                # Carry slot and open feet in a single folding panel.
                outline = [(-.8, 0), (-.5, 0), (-.46, .25), (.46, .25), (.5, 0), (.8, 0),
                           (.66, 2.76), (.41, 2.76), (.41, 2.36), (-.41, 2.36), (-.41, 2.76), (-.66, 2.76)]
                plate(outline, .121, "noteY", (0, .06, 0), UPRIGHT, b=0)
                print_on([(-.607, .79), (.607, .79), (0, 2.09)], "soil", (0, -.066, 0))
                print_on([(-.484, .875), (.484, .875), (0, 1.91)], "noteY", (0, -.073, 0))
                print_on(arcpts(.091, 0, 315, 7), "soil", (-.127, -.08, 1.411))
                for x, z, w, t in ((-.02, 1.24, .34, 48), (.177, 1.155, .255, -33),
                                   (.27, 1.1, .22, 68), (-.195, 1.21, .226, -42)):
                    label(x, -.082, z, w, .08, "soil", t)
                label(0, -.07, .572, 1.07, .104, "woodD")
    cyl((0, 0, 2.697), .122, 1.41, "woodL", (0, 90, 0), 0, 8)



# Wreckage. Furniture breaks along a zigzag seam, exposing the substrate.
# Paper sits on a real shelf, panel or floor, even when viewed almost edge-on.

def split_top(w, d, h, m, seam=0, z=0, bevel=.034):
    crack = [(seam - .34, -d / 2), (seam + .38, -.22 * d), (seam - .23, -.28),
             (seam + .83, .15 * d), (seam + .41, .18 * d), (seam + .66, d / 2)]
    for s in (-1, 1):
        edge = [(s * w / 2, -d / 2), (s * w / 2, d / 2)]
        edge += [(x + s * .086, y) for x, y in reversed(crack)]
        plate(edge, h, m, (0, 0, z), b=bevel, seg=1)


def twisted(x, y, length, w, h, turn, m, z=0, bend=.28):
    with at((x, y, z), (0, 0, turn)):
        rings = []
        for t, k, rise in ((-.5, 0, 0), (-.17, bend, .31), (.16, bend * .53, .22), (.5, 0, 0)):
            rings.append([(length * t, k + s * w / 2, rise + v) for s, v in ((-1, 0), (1, 0), (1, h), (-1, h))])
        loft(rings, m)


def scatter(x, y, z, turn, count=3):
    with at((x, y, z), (0, 0, turn)):
        for k, a in enumerate((0, 32, -17, 9)[:count]):
            block(k * .21, k * .11, k * .034, 1.29, 1.66, .034, ("tan", "cream", "paper", "white")[k], turn=a)


def wreck_files(row=False):
    count = 4 if row else 1
    for j in range(count):
        with at(((j - 1.5) * 4.37 if row else 0, 0, 0), (0, 0, (-1, 2, -3, 1)[j])):
            block(0, 0, 0, 4.16, 5.86, .21, "woodD")
            for i in range(3):
                with at((.1 * (-1) ** i, -1.87 + i * 1.88, .394), (-90, 0, (4, -9, 6)[(i + j) % 3])):
                    drawer(3.84, "tan" if (i + j) % 3 == 1 else "cream", not row)
            twisted(-2, 0, 6, .247, .29, 90, "stoneD", bend=.39)
            if not row or j % 2 == 0:
                scatter(.99, -.54, .614, -17)
    if row:
        twisted(-3.3, 3.27, 10.69, .36, .38, -4, "tan", bend=-.39)
        twisted(4.28, -3.21, 8.68, .41, .3, 6, "stone")
    else:
        twisted(2.14, 0, 5.58, .33, .34, 83, "tan", bend=-.54)


def wreck_desk():
    split_top(8.87, 4.78, .28, "woodM", 1.05)
    twisted(-.28, 2.64, 8.21, .35, .24, -4, "woodD")
    twisted(-1.75, -2.56, 5.1, .28, .29, 6, "tan")
    with at((-1.79, .63, .28), (0, 0, -13)):
        block(0, 0, 0, 3.03, 2.31, .44, "cream", .094)
        block(0, .12, .435, 2.63, 1.74, .1, "charcoal", .044)
        for end in ((1.23, .83), (-1.19, -.54), (.76, -.69)):
            strip([end, (end[0] * .46, end[1] * .63), (.05, .17)], .037, .017, "stone", .534)
        block(1.08, -.944, .44, .32, .164, .073, "stoneD")
    with at((-.81, -1.59, .28), (0, 0, 8)):
        keyboard()
    with at((2.94, .755, .28), (0, 0, 12)):
        block(0, 0, 0, 2.23, 2.51, .18, "stoneD")
        for s in (-1, 1):
            block(s * 1.07, 0, .18, .09, 2.44, .36, "stoneD")
        scatter(-.28, -.29, .36, 9, 4)
    scatter(2.94, -1.54, .28, -32, 2)


def wreck_table():
    split_top(13.87, 5.14, .32, "woodM", -1.5)
    twisted(3.78, 2.81, 5.89, .55, .36, 5, "tan")
    twisted(-3.54, -2.93, 6.29, .37, .29, 7, "woodD")
    with at((1.46, .47, .32), (0, 0, 39)):
        podium_phone()
        strip([(.57, -.12), (.91, -.38), (1.37, -.42), (2.18, -.04), (2.97, -.23)], .078, .066, "rubber")
    for x, y, a in ((-4.98, .77, 41), (4.72, -1.05, -61)):
        lathe([(0, 0), (.25, 0), (.35, .79), (.3, .79), (.22, .09), (0, .09)], "cream",
              (x, y, .67), (90, 0, a), n=8)
    scatter(-3.52, -.94, .32, -26, 4)


def wreck_wall():
    split_top(9.5, 4.41, .284, "tan", .67)
    twisted(0, 2.19, 9.9, .34, .36, -3, "cream")
    twisted(.12, -2.23, 9.64, .35, .33, 4, "stoneD", bend=-.31)
    for x, a in ((-4.4, 82), (4.52, 101)):
        twisted(x, 0, 4.6, .38, .29, a, "cream", .284)
    scatter(-2.33, .46, .284, 14, 2)
    with at((-1.08, .05, .284), (-90, 0, -32), .82):
        unhappy(0, 0, 0)
    for x, y, a in ((2.38, -1.13, -19), (3.12, 1.16, 4)):
        block(x, y, .284, .74, .54, .19, "charcoal", .044, a)


def wreck_copier():
    block(0, 0, 0, 4.52, 4.42, .25, "tan", .08)
    with at((-.06, .56, .25), (0, 0, 11)):
        block(0, 0, 0, 4.09, 2.83, .24, "rubber", .064)
        split_top(3.96, 2.67, .26, "cream", .24, .24)
    with at((.77, -1.48, .25), (0, 0, -13)):
        block(0, 0, 0, 2.52, .87, .26, "stoneD", .04)
        block(-.49, 0, .26, 1.02, .51, .06, "charcoal")
        for j in range(3):
            block(.19 + .18 * j, 0, .26, .119, .42, .08, "cream")
        cyl((.92, 0, .29), .18, .09, "moss", b=0, n=8)
    scatter(-1.54, -1.57, .25, -12, 4)
    with at((-1.08, .76, .75), (0, 0, 14)):
        paper()
    twisted(-2.24, -.42, 3.66, .28, .42, 80, "cream")


def wreck_rack():
    block(0, 0, 0, 4.46, 6.67, .21, "charcoal", .054)
    for j, turn in enumerate((-5, 3, -11, 8, 3, -4)):
        with at((.16 * (-1) ** j, -2.66 + j * 1.067, .43), (-90, 0, turn)):
            with at((0, 0, -.395)):
                rack_unit(0)
    for s in (-1, 1):
        twisted(2.21 * s, 0, 6.92, .39, .4, 90 + s * 4, "stone", bend=s * .28)
    sweep([(-1.86, 3, .34), (-1.62, 2.69, .66), (-.48, 2.1, .8), (.51, 2.49, .58),
           (1.45, 2.14, .52), (1.73, 1.32, .5), (.31, .48, .69), (-1.97, .49, .32)], .085, "rubber", 5)
    scatter(-1, -1.28, .481, 27, 3)


def wreck_boxes():
    for x, y, a in ((-1.16, -1.14, -7), (1.14, -1.13, 9), (-1.18, 1.19, -12), (1.15, 1.09, 15)):
        with at((x, y, 0), (0, 0, a)):
            block(0, 0, 0, 2.11, 2.21, .19, "woodL", .043)
            for s in (-1, 1):
                plate([(-1, 0), (1, 0), (1, .53), (.57, .34), (.32, .61), (-.27, .45), (-1, .77)],
                      .093, "tan", (0, s * 1.01, .18), UPRIGHT, b=0)
            block(0, 0, .19, 1.93, 1.99, .28, "cream")
            block(-.23, 0, .47, .35, 1.95, .038, "tan")
    with at((-.99, 1.01, .508), (0, 0, 11)):
        folder()
    scatter(.7, -.99, .508, -19, 4)
    with at((-1.09, -1.31, .508), (0, 0, -6)):
        paper()


def wreck_counter():
    split_top(13.88, 4.01, .26, "cream", .51)
    twisted(0, 2.12, 13.77, .36, .29, 2, "woodD")
    for x, a in ((-5.67, 8), (1.99, -9), (4.68, 6)):
        with at((x, -.11, .26), (0, 0, a)):
            block(0, 0, 0, 2.16, 3.12, .21, "tan", .042)
            block(.68, 0, .21, .16, 1.14, .21, "soil")
    with at((-2.35, .25, .26), (0, 0, -9)):
        block(0, 0, 0, 3.65, 2.21, .22, "steel", .062)
        block(0, 0, .22, 3.36, 1.95, .085, "stoneD")
        cyl((0, .39, .33), .18, .061, "rubber", b=0, n=8)
        sweep([(-1.46, -.62, .39), (-1, -.64, .53), (-.71, -.47, .57),
               (.64, -.33, .51), (.96, -.16, .39)], .132, "chrome", 6)
    scatter(1.85, -.55, .47, -31)
    with at((4.42, .37, .47), (0, 0, 17)):
        block(0, 0, 0, 1.45, 1.59, .38, "charcoal", .062)
        block(-.16, 0, .38, .73, .16, .04, "tan")
        block(.43, 0, .38, .19, .19, .054, "woodL")

WRECKS = {
    "WreckFiling": (lambda: wreck_files(True), 18, 7), "WreckCabinet": (wreck_files, 5, 6),
    "WreckOfficeDesk": (wreck_desk, 9, 6), "WreckTable": (wreck_table, 14, 7),
    "WreckCubicle": (wreck_wall, 10, 5), "WreckCopier": (wreck_copier, 5, 5),
    "WreckRackIT": (wreck_rack, 5, 7), "WreckBoxes": (wreck_boxes, 5, 5),
    "WreckOfficeCounter": (wreck_counter, 14, 5),
}
LOOSE = {"OneFolder": folder, "OnePaper": paper, "OneMug": mug, "OneBinder": binder,
         "OneKeyboard": keyboard, "OneStapler": stapler}
MODELS = {
    "OfficeDesk": piece(desk), "OfficeDeskBare": piece(lambda: desk(True)),
    "OfficeChair": piece(chair, (3, 3, None)), "WaitingChair": piece(waiting, (3, 3, 3.5)),
    "OfficePlant": piece(plant, (3, 3, 5)), "CubicleWall": piece(cubicle),
    "FilingCabinet": piece(files, (5, 3, 7)), "FilingRow": piece(lambda: files(True), (18, 4, None)),
    "FileBoxes": piece(archive, (5, 5, 4)), "OfficeRack": piece(rack, (5, 4, 8)),
    "MeetingTable": piece(conference), "OfficeCounter": piece(counter), "WaterCooler": piece(cooler),
    "Copier": piece(copier, (5, 4, 4)),
}
WALL = {
    "WallClock": (clock, (1.8, None, 1.8)), "WallPhone": (phone, (1.2, .5, 1.8)),
    "WallNotice": (notice, (2.4, .1, 3)), "WallSocket": (socket, (.8, .1, 1.1)),
    "WallVent": (wall_vent, (3, .3, 1.6)),
}
MODELS.update({name: piece(fn, (w, d, None)) for name, (fn, w, d) in WRECKS.items()})
MODELS["WetSpotSign"] = piece(sign, (1.6, 1.4, 2.8))
MODELS.update({name: piece(fn, size, "wall") for name, (fn, size) in WALL.items()})
MODELS.update({name: piece(fn, pivot="centre") for name, fn in LOOSE.items()})

import detail  # noqa: E402
# the details go inside piece(), so they are fitted into the same box as the rest
MODELS["OfficeDesk"] = piece(detail.dressed(desk, detail.office_desk))
MODELS["OfficeChair"] = piece(detail.dressed(chair, detail.office_chair), (3, 3, None))
MODELS["WaterCooler"] = piece(detail.dressed(cooler, detail.office_cooler))
MODELS["Copier"] = piece(detail.dressed(copier, detail.office_copier), (5, 4, 4))

if __name__ == "__main__":
    run(MODELS)
