"""After-hours school. Build with boss_desk/make.sh build ../shop/school.py."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on


def panel(x, y, z, w, h, d, m, radius=.18, rim=0):
    """Rounded front, measured from the rear mounting plane."""
    with at((x, y, z), UPRIGHT):
        rbox((0, 0, 0), (w, h, d), m, radius, rim, seg=2, bseg=1)


def wheel(x, y, r=.23):
    cyl((x, y, r), r, .28, "rubber", UPRIGHT, 0, 8)
    cyl((x, y, r), r * .51, .31, "steel", UPRIGHT, 0, 6)
    block(x, y, r * 1.62, .24, .23, .26, "gunmetal")


def dot(x, y, z, r, m, n=10):
    print_on(arcpts(r, 0, 360 - 360 / n, n - 1), m, (x, y, z))


def words(s, x, y, z, size, m):
    text(s, (x, y, z), size, m, depth=0)


def lockers(count=6):
    # The recessed black liner runs uninterrupted behind both open doors.
    w = 3 * count
    block(0, 1.46, .18, w, 2.88, 7.15, "matt", .09)
    block(0, 1.4, 0, w - .14, 3.04, .33, "navy", .06)
    block(0, 1.39, 7.23, w, 3.08, .27, "gunmetal", .065)
    for i in range(count):
        x = (i - (count - 1) / 2) * 3
        m = ("red", "yellow", "navy")[i % 3]
        with at((x, 0, 0)):
            block(0, .04, .29, 2.99, .26, 6.98, m)
            label(0, -.095, 3.76, 2.82, 6.74, "ink")
            angle = -20 if i == 1 else (-14 if i == 4 else 0)
            with at((-1.34, -.1, 0), (0, 0, angle)):
                with at((1.34, -.11, 0)):
                    # Buckled lower edge on the abused door.
                    if i in (0, 4):
                        loft([[(-1.34, -.11, z), (1.34 - dx, -.11 + dy, z),
                               (1.34 - dx, .11 + dy, z), (-1.34, .11, z)]
                              for z, dx, dy in ((.49, 0, 0), (1.6, .16, .09), (2.4, 0, 0), (7.05, 0, 0))], m)
                    else:
                        block(0, 0, .49, 2.68, .22, 6.56, m, .055)
                    for z in (1.04, 5.63):
                        for j in range(3):
                            h = z + .29 * j
                            label(-.08, -.125, h, 1.55, .135, "matt")
                            if z > 5:
                                box((-.08, -.161, h + .09), (1.62, .17, .1), m, 0, (30, 0, 0))
                            else:
                                label(-.08, -.133, h + .09, 1.59, .074, "steel")
                    label(0, -.12, 6.71, .89, .22, "steel")
                    label(.84, -.12, 3.67, .45, 1.17, "ink")
                    sweep([(.84, -.11, 3.18), (.84, -.36, 3.26), (.84, -.36, 4.07),
                           (.84, -.11, 4.14)], .097, "chrome", 5)
                    for z in (1.84, 5.35):
                        block(-1.34, -.05, z, .156, .19, .43, "gunmetal")
                    if i == 1:
                        # The cuff is still trapped under the door.
                        with at((.34, -.12, .58), (0, -9, 0)):
                            sweep([(0, .12, 0), (0, -.12, -.05), (0, -.22, -.43),
                                   (-.09, -.31, -.48), (-.5, -.43, -.48)],
                                  [.2, .2, .175, .18, .145], "snow", 7)
                            for z in (-.15, -.26):
                                cyl((0, -.16 + z * .25, z), .212, .061, "red", b=0, n=8)
                            ball((-.52, -.43, -.48), (.16, .145, .14), "red", n=6)


def seat():
    for s in (-1, 1):
        x = s * 1.04
        sweep([(x * 1.14, -1.17, .09), (x, -.92, 1.45), (x, -.77, 1.57),
               (x, .83, 1.57), (x, .97, 1.45), (x * 1.14, 1.25, .09)], .134, "navy", 6)
        for y in (-1.17, 1.25):
            cyl((x * 1.14, y, .12), .164, .24, "rubber", b=0, n=7)
        sweep([(s * .76, .55, 1.49), (s * .76, 1.26, 1.49),
               (s * .76, 1.53, 3.34)], .112, "steel", 6)
    rbox((0, 0, 1.6), (2.72, 2.49, .27), "woodL", .34, .07, seg=2, bseg=1)
    with at((0, 1.43, 3), (-8, 0, 0)):
        panel(0, 0, 0, 2.85, 1.27, .24, "navy", .34, .044)
        for s in (-1, 1):
            cyl((s * .76, -.25, .1), .092, .049, "steel", UPRIGHT, 0, 8)
        label(-.4, -.247, -.39, .41, .038, "glazeL", -7)


def pupil():
    with at((0, 1.45, 0), scale=.73):
        seat()
    for s in (-1, 1):
        x = s * 1.59
        sweep([(x, -2.23, .08), (x, -1.91, 2.31), (x, -.27, 2.31),
               (x, .05, .18), (s * .86, .6, .18)], .121, "navy", 6)
        cyl((x, -2.23, .113), .15, .226, "rubber", b=0, n=6)
    block(0, -1.16, 1.93, 3.45, 1.85, .52, "navy", .1)
    rbox((0, -1.17, 2.44), (4, 2.6, .32), "woodL", .25, .065, seg=2, bseg=1)
    label(-1.28, -2.477, 2.6, .36, .044, "cream", 6)
    ico((.97, -2.24, 2.41), (.26, .21, .153), "pink", bump=.14)
    with at((-.45, -1.3, 2.76), (0, 0, -29)):
        for s in (-1, 1):
            with at(scale=(s, 1, 1)):
                plate([(0, -.97), (.79, .7), (.069, .52)], .035, "snow", (0, 0, .172),
                      (0, -9, 0), b=0)
        plate([(-.97, .17), (.6, 0), (.54, .21)], .075, "paper", (-.038, 0, 0), (90, 0, 90), b=0)


def teacher():
    block(0, .08, .47, 8.16, 4.16, 2.39, "darkred", .1)
    for s in (-1, 1):
        for y in (-2, 2):
            block(4 * s, y, 0, .44, .45, 2.9, "brick", .063)
    block(-1.35, -2.05, .52, 4.83, .2, 2.29, "brick", .07)
    for i in range(3):
        z = .38 + i * .83
        block(2.47, -2.09, z, 2.44, .27, .76, "red", .053)
        block(2.47, -2.32, z + .31, 1.09, .23, .18, "brass", .047)
    rbox((0, 0, 2.85), (9, 5, .38), "woodL", .32, .08, seg=2, bseg=1)
    with at((-2.72, -.66, 3.23)):
        lathe([(0, .08), (.23, 0), (.48, .26), (.55, .67), (.38, .91), (.19, .92), (0, .8)], "red", n=10)
        sweep([(0, 0, .78), (.11, 0, 1.16)], .062, "soil", 5)
        ball((-.16, 0, 1.03), (.28, .12, .08), "leafB", (0, 24, 0), 6)
    with at((.21, -.34, 3.23), (0, 0, -7)):
        for j in range(6):
            block(0, 0, j * .103, 2.14, 2.5, .105, ("paper", "snow")[j % 2], turn=(-1)**j * 4)
        for j in range(4):
            block(-.23, .62 - .29 * j, .62, 1.05, .061, .015, "steel")
        strip([(.23, .57), (.52, .28), (.94, 1)], .115, .02, "red", .63)
    lathe([(0, 0), (.55, 0), (.54, .14), (.46, .16), (.45, .29), (.32, .5),
           (.06, .56), (.06, .67), (.17, .67), (.17, .75), (0, .75)],
          ["navy", "navy", "brass", "gold", "gold", "gold", "gunmetal", "brass", "brass", "gold"],
          (2.93, -1.14, 3.23), n=10)


def board():
    for x in (-4.37, 4.37):
        for y in (-.54, .54):
            wheel(x, y, .198)
        block(x, 0, .49, .39, 1.48, .21, "navy", .046)
    panel(0, .3, 3.8, 10, 6.4, .6, "woodL", .27, .08)
    for a in (0, 180):
        with at(rot=(0, 0, a)):
            panel(0, -.29, 3.8, 9.51, 5.91, .089, "darkgreen", .13)
    words("2 + 2 = 5", 0, -.39, 4.43, 1.88, "snow")
    label(.32, -.4, 3.31, 6.41, .098, "cream", -3)
    block(0, -.51, 1.02, 9.31, .62, .18, "woodM", .057)
    block(3.39, -.56, 1.2, 1.24, .42, .37, "yellow", .073)
    for x in (-2, -3):
        cyl((x, -.57, 1.28), .081, .62, "snow", (0, 90, 0), 0, 6)


def basins(depth, z):
    # Cut the two bowls into the same continuous countertop.
    top = rbox_bm((14, depth, .37), .29, .058, 2, 1)
    holes = []
    for x in (-4.41, 4.41):
        hole = rbox_bm((3.16, 2.29, .51), .27, 0, 2)
        bmesh.ops.translate(hole, vec=(x, -.25, .062), verts=hole.verts)
        holes.append((hole, 1))
        rbox((x, -.25, z - .306), (3.14, 2.27, .023), "steel", .27, 0, seg=2)
        cyl((x, .2, z - .271), .18, .045, "rubber", b=0, n=8)
        sweep([(x, 1.28, z - .04), (x, 1.28, z + 1.03), (x, 1.08, z + 1.22),
               (x, .37, z + 1.22), (x, .21, z + 1.04), (x, .21, z + .86)], .129, "chrome", 6)
        for s in (-1, 1):
            cyl((x + .62 * s, 1.28, z + .13), .176, .28, "teal" if s == 1 else "orange", b=0, n=7)
    with at((0, 0, z - .37)):
        emit(carve(top, holes), ["charcoal" if depth == 6 else "ceramic", "steel"])


def lab():
    for x in (-4.49, 4.49):
        block(x, 0, 0, 3.69, 4.85, 2.64, "woodM", .08)
        for s in (-1, 1):
            block(x + s * .87, -2.5, .28, 1.65, .22, 2.29, "woodL", .059)
            block(x + s * .31, -2.7, 1.6, .13, .19, .67, "navy")
    block(0, 1.99, .98, 6, .29, 1.68, "navy")
    basins(6, 3)
    for x, y, s, m in ((-1.1, -.68, 1, "lettuce"), (.88, -.97, .78, "violet")):
        with at((x, y, 3), scale=s):
            lathe([(0, 0), (.58, 0), (.72, .14), (.47, .83), (.21, 1.28), (.21, 1.58),
                   (.29, 1.61), (.29, 1.74), (0, 1.74)],
                  ["glazeL", "noteB", m, "noteB", "noteB", "snow", "snow", "glaze"], n=9)
            for i in range(3):
                ico((.13 * (-1)**i, -.57 + .055 * i, .31 + .16 * i), .086, "snow", 1)
    lathe([(0, 0), (.54, 0), (.48, .16), (.14, .21), (.14, 1), (0, 1)],
          ["navy", "navy", "brass", "steel", "ink"], (0, 1, 3), n=8)
    sweep([(0, 1, 4), (0, 1, 4.28), (.14, 1, 4.61)], [.09, .19, .01], "noteB", 6)


def bookshelf():
    # Let the uneven top row rise above the solid back.
    block(0, 1.81, 0, 13.72, .34, 5.73, "woodD")
    for x in (-6.69, 0, 6.69):
        block(x, 0, 0, .34, 3.9, 5.89, "woodM", .075)
    for j in range(3):
        z = j * 2.38
        block(0, 0, z, 14, 4, .32, "woodL", 0)
        for side in (-1, 1):
            with at((3.34 * side, 0, z + .32)):
                previous_height = 0
                for i in range(5):
                    m = ("navy", "red", "yellow", "leafC", "brick", "glazeL", "woodD")[(i + j * 2 + side) % 7]
                    a = -14 if i == 4 else 0
                    h = 1.82 - .135 * ((i + j + side) % 4)
                    if j == 2:
                        h = (1.68, 2.32, 1.73, 2.08, 2.04, 1.49)[(i+side) % 6]
                    y = -1.72 + .09 * (i % 3)
                    x = -2.49 + 1.08 * i
                    # Rest the last volume on its bottom corner and the adjoining spine.
                    if a:
                        x += min(h, previous_height / cos(rad(a))) * sin(rad(-a)) - .078
                    previous_height = h
                    with at((x, y, .123 if a else 0), (0, a, 0)):
                        block(0, .78, 0, 1.02, 1.56, h, m)
                        label(0, -.007, h - .31, .57, .1, "gold" if i % 2 else "cream")
                        if i % 2:
                            label(0, -.008, .24, .42, .26, "paper")
                        if j == 2:
                            print_on([(-.38, .13), (.38, .13), (.38, 1.43), (-.38, 1.43)],
                                     "paper", (0, 0, h + .006), (0, 0, 0))


def canteen():
    for s in (-1, 1):
        rbox((s * 3.49, 0, 2.46), (6.94, 3.58, .32), "woodL", .31, .057, seg=1, bseg=1)
        block(0, s * 1.14, 2.19, 12.54, .21, .27, "navy")
        cyl((0, s * 1.22, 2.21), .23, .37, "steel", UPRIGHT, 0, 8)
    for x in (-5.35, -1.83, 1.83, 5.35):
        for s in (-1, 1):
            sweep([(x, s * 1.12, 2.39), (x, s * 1.37, .16), (x, s * 2.46, .16),
                   (x, s * 2.46, 1.49)], .146, "navy", 5)
            cyl((x, s * 2.46, 1.54), .86, .27, "red", b=.045, n=8)
    for x, a in ((-4.6, -9), (1.96, 15)):
        with at((x, -.21, 2.78), (0, 0, a)):
            rbox((0, 0, 0), (2.85, 1.94, .134), "navy", .24, 0, seg=2)
            rbox((0, 0, .13), (2.59, 1.69, .021), "steel", .21, 0, seg=1)
            lathe([(0, .15), (.44, .15), (.69, .62), (.61, .62), (.59, .54), (0, .54)],
                  ["cream", "cream", "snow", "woodM", "moss"], (-.36, 0, 0), n=9)
            for k in (-1, 1):
                ico((-.36 + .21 * k, .12 * k, .54), (.16, .14, .13), "orange", 1)
            sweep([(.04, 0, .5), (.46, .09, 1.02)], .064, "chrome", 5)


def serving():
    block(0, 0, 0, 13.21, 3.37, .37, "navy", .063)
    rbox((0, 0, .34), (13.71, 3.65, 2.58), "brick", .44, .07, seg=2, bseg=1)
    for i in range(3):
        x = (i - 1) * 4.26
        panel(x, -1.805, 1.55, 4.09, 1.94, .11, "red", .22)
        rbox((x, 0, 3.19), (3.83, 2.55, .17), "steel", .37, 0, seg=2)
        rbox((x, 0, 3.35), (3.54, 2.26, .04), ("moss", "woodM", "orange")[i], .32, 0, seg=2)
        ball((x, -.76, 3.44), (.42, .37, .16), "gunmetal", n=7)
        sweep([(x, -.76, 3.44), (x + .81, -1.31, 3.81), (x + 1.07, -1.5, 3.89)], .09, "chrome", 6)
        sweep([(x + .81, -1.31, 3.81), (x + 1.39, -1.69, 4.05)], .14, "navy", 6)
    block(0, 0, 2.88, 14, 4, .32, "chrome", .082)
    for x in (-6.44, 6.44):
        sweep([(x, .88, 3.1), (x, .88, 5.32), (x, -.69, 5.32), (x, -1.41, 4.46)], .126, "gunmetal", 6)
    block(0, .07, 5.3, 13.21, 1.86, .19, "yellow", .061)
    box((0, -1.07, 4.89), (12.91, .09, 1.14), "noteB", 0, (-40, 0, 0))
    block(0, -1.44, 4.39, 13.05, .19, .18, "navy")


def cart():
    for s in (-1, 1):
        for t in (-1, 1):
            wheel(2.11 * s, 2.11 * t)
    block(0, 0, .57, 4.86, 4.86, .26, "navy")
    for a in range(0, 360, 90):
        with at(rot=(0, 0, a)):
            for i in range(4):
                for z in (.81, 2.055):
                    block(-2.32 + i * 1.16, -2.32, z, .134, .134, 1.255, "steel")
            for z in (1.91, 3.24):
                block(0, -2.32, z, 4.79, .14, .133, "steel" if z < 3 else "yellow")
    for layer in (0, 1):
        for i, (x, y) in enumerate(((-1.08, -1.08), (1.08, -1.08), (-1.08, 1.08), (1.08, 1.08))):
            flat = layer and i == 1
            with at((x, y, (2.99 if flat else 3.69) if layer else 1.81),
                    (0, 0, 14 * i), (1, 1, .28 if flat else 1)):
                lathe([(0, -1.06), (.72, -.77), (1.05, -.055),
                       (1.05, .055), (.89, .54), (.57, .9), (0, 1.06)],
                      ["orange"] * 2 + ["navy"] + ["orange"] * 3 if i != 2 else "yellow", n=7 if layer else 6, angle=80)
                if layer and not flat:
                    sweep([(0, -.9, -.46), (0, -1.054, 0), (0, -.89, .55),
                           (0, -.57, .91), (0, 0, 1.06), (0, .57, .91)], .043, "navy", 4)


def globe():
    lathe([(0, 0), (1.08, 0), (1.08, .17), (.88, .27), (.36, .34), (.21, .52),
           (.14, 1.46), (.36, 1.52), (.36, 1.66), (0, 1.66)],
          ["navy", "navy", "gold", "brass", "brass", "gold", "brass", "gold", "gold"], n=12)
    with at((0, 0, 3.16), (0, 23, 0)):
        cyl((0, 0, 0), .092, 3.59, "brass", b=0, n=8)
        torus((0, 0, 0), 1.67, .083, "gold", UPRIGHT, 16, 5, 180, 90)
        ball((0, 0, 0), 1.5, "blue", n=16)
        # Fit land patches to the sphere with a fan about each local pole.
        for lon, lat, w, h in ((-23, 27, .71, .48), (-10, -14, .33, .63),
                               (53, 30, .53, .43), (49, -8, .44, .51), (126, 20, .61, .67),
                               (162, -38, .42, .29), (235, 14, .54, .41)):
            with at(rot=(-lat, 0, lon)):
                bm = bmesh.new()
                center = bm.verts.new((0, -1.533, 0))
                edge = []
                for k in range(13):
                    a = k * 2 * pi / 13
                    q = .84 + .16 * sin(5 * a)
                    x, z = w * q * cos(a), h * q * sin(a)
                    edge.append(bm.verts.new((x, -math.sqrt(1.536**2 - x*x - z*z), z)))
                for i, v in enumerate(edge):
                    bm.faces.new((center, edge[i-1], v))
                emit(bm, "lettuce" if lat > 0 else "noteG")


def trophies():
    block(0, .13, 0, 4.71, 3.54, 7, "woodM", .094)
    panel(0, -1.61, 4, 4.31, 5.19, .14, "noteB", .18)
    for z in (.14, 6.69):
        block(0, 0, z, 5, 4, .31, "woodL", .08)
    for x in (-2.18, 2.18):
        block(x, -1.79, 1.33, .22, .34, 5.34, "woodL", .046)
    for z in (1.31, 3.58):
        block(0, -1.71, z, 4.32, .58, .17, "woodL")
    panel(0, -1.64, .89, 4.05, .72, .13, "navy")
    words("TIDY WRITING", 0, -1.78, .9, .433, "yellow")
    for x, z, scale in ((-1, 1.48, .66), (1, 1.48, .66), (0, 3.75, 1)):
        with at((x, -1.78, z), scale=(scale, .21, scale)):
            lathe([(0, 0), (.76, 0), (.76, .32), (.39, .32), (.14, .49), (.14, .88),
                   (.61, 1.14), (.82, 1.62), (.89, 2.28), (.98, 2.31), (.98, 2.49), (0, 2.49)],
                  ["navy"]*3 + ["brass", "gold", "brass", "gold", "gold", "brass", "gold", "brass"], n=9)
            for s in (-1, 1):
                sweep([(s * .79, 0, 2.17), (s * 1.27, 0, 2.17), (s * 1.19, 0, 1.63),
                       (s * .79, 0, 1.35), (s * .58, 0, 1.35)], .087, "gold", 5)
    for x in (-1.69, 1.55):
        label(x, -1.765, 5.76, .115, 1.18, "snow", 26)


def skeleton():
    cyl((0, 0, .14), 1.39, .28, "navy", b=.069, n=12)
    cyl((0, .56, 2.98), .11, 5.54, "steel", b=0, n=7)
    sweep([(0, .53, 2.61), (0, 0, 2.61), (0, 0, 5.13)], .13, "cream", 6)
    for s in (-1, 1):
        def bone(a, b):
            sweep([(s*x, y, z) for x, y, z in (a, b)], [.111, .092], "cream", 6)
        bone((.35, 0, 2.59), (.49, -.09, 1.55))
        bone((.49, -.09, 1.55), (.46, 0, .49))
        ico((s * .49, -.09, 1.55), .17, "paper", 1)
        block(s * .46, -.17, .28, .47, .77, .27, "cream", .11)
        sweep([(0, 0, 2.55), (s * .45, 0, 2.53), (s * .64, 0, 2.92),
               (s * .31, 0, 2.83), (0, 0, 2.52)], .156, "paper", 5)
        bone((0, 0, 4.31), (.94, .02, 4.29))
        bone((.94, .02, 4.29), (1.14, 0, 3.47))
        bone((1.14, 0, 3.47), (1.21, -.29, 2.79))
        for x, y, z in ((.94, .02, 4.29), (1.14, 0, 3.47), (1.21, -.29, 2.71)):
            ico((x*s, y, z), .186, "cream", 1)
        for i in range(3):
            bone((1.11 + .11*i, -.29, 2.72), (1.07 + .14*i, -.36, 2.36 + .037*i))
    for i in range(4):
        z, w = 3.31 + i * .25, .54 + .071 * i
        sweep([(-w, .13, z + .12), (-w, -.24, z), (-.31, -.41, z - .08),
               (.31, -.41, z - .08), (w, -.24, z), (w, .13, z + .12)], .086, "cream", 5)
    block(0, -.421, 3.4, .185, .17, .93, "paper", .046)
    panel(0, .64, 5.37, 1.69, 1.34, 1.37, "cream", .41, .136)
    panel(0, .23, 4.91, 1.08, .49, .91, "paper", .18)
    for s in (-1, 1):
        dot(.36*s, -.741, 5.44, .224, "ink")
        dot(.36*s - .056, -.747, 5.5, .056, "snow", 6)
    print_on([(-.093, 5.09), (.093, 5.09), (0, 5.28)], "soil", (0, -.745, 0))
    for x in (-.24, 0, .24):
        label(x, -.689, 4.78, .048, .16, "woodD")
    with at((0, 0, 5.73), (0, -8, -36)):
        lathe([(0, 0), (1, 0), (1, .18), (.83, .54), (.49, .72), (0, .77)],
              ["darkred", "darkred", "red", "red", "red"], n=10)
        rbox((0, -.79, 0), (1.69, 1.32, .154), "red", .55, 0, seg=3)
        cyl((0, 0, .78), .14, .13, "yellow", b=0, n=7)


# Hall fittings
def bell():
    panel(0, 0, 0, 1.39, 1.76, .21, "darkred", .19, .047)
    lathe([(0, .18), (.62, .18), (.62, .29), (.87, .31), (.89, .49), (.82, .63),
           (.61, .76), (.19, .84), (.13, .87), (0, .87)],
          ["ink", "ink", "darkred", "darkred", "red", "red", "red", "darkred", "red"], (0, 0, .2), UPRIGHT, 20)
    cyl((0, -.881, .2), .117, .11, "gold", UPRIGHT, .02, 9)
    sweep([(-.47, -.19, -.66), (-.79, -.39, -.69), (-.91, -.44, -.41)], .069, "steel", 6)
    ball((-.91, -.44, -.39), .145, "gunmetal", n=7)


def clock():
    lathe([(0, 0), (.94, 0), (1, .04), (1, .26), (.95, .33), (.87, .33), (.84, .24), (0, .24)],
          ["navy", "navy", "navy", "gunmetal", "navy", "ink", "cream"], rot=UPRIGHT, n=24)
    for i in range(12):
        with at(rot=(0, i * 30, 0)):
            label(0, -.247, .746, .049, .106, "navy")
    for x, z, s in ((0, .57, "12"), (.57, 0, "3"), (0, -.57, "6"), (-.57, 0, "9")):
        words(s, x, -.254, z, .207, "navy")
    for a, length, m in ((236, .46, "navy"), (53, .68, "navy"), (172, .72, "red")):
        with at(rot=(0, a, 0)):
            block(0, -.29 if m == "navy" else -.329, -.06, .073 if m == "navy" else .032, .038, length, m)
    cyl((0, -.352, 0), .086, .067, "gold", UPRIGHT, 0, 9)


def drawings():
    sweep([(i, -.042, .67 + i*i*.097) for i in range(-2, 3)], .034, "woodD", 5)
    for i, x in enumerate((-1.32, 0, 1.32)):
        with at((x, -.058, .71 + x*x*.097), (0, (-9, 4, 8)[i], 0)):
            block(0, 0, -1.94, 1.23, .029, 1.94, "paper", .012)
            for s in (-1, 1):
                block(.37*s, -.029, -.18, .108, .082, .37, "woodL", .022)
            if i == 0:
                dot(0, -.021, -.96, .36, "yellow")
                for a in range(0, 360, 45):
                    with at((0, -.024, -.96), (0, a, 0)):
                        label(0, 0, .468, .046, .132, "orange")
            elif i == 1:
                label(0, -.023, -1.23, .76, .71, "yellow")
                print_on([(-.52, -.9), (.52, -.9), (0, -.35)], "red", (0, -.027, 0))
                label(-.11, -.03, -1.36, .23, .41, "navy")
            else:
                print_on([(.55*cos(rad(a)), .55*sin(rad(a))) if j%2 == 0 else
                          (.24*cos(rad(a)), .24*sin(rad(a))) for j, a in enumerate(range(90, 450, 36))],
                         "yellow", (0, -.025, -1))
            for s in (-1, 1):
                dot(.117*s, -.036, -.95 if i != 1 else -.75, .043, "ink", 6)
            label(0, -.034, -1.77, .64, .055, ("red", "green", "blue")[i], 7)


def alarm():
    panel(0, 0, 0, 1, 1.4, .22, "darkred", .14, .052)
    panel(0, -.21, .03, .88, 1.21, .097, "red", .089)
    words("FIRE", 0, -.314, .39, .278, "snow")
    panel(0, -.31, -.13, .73, .61, .04, "ink", .08)
    block(0, -.387, -.08, .667, .172, .21, "cream", .054)
    print_on([(-.15, -.231), (0, -.383), (.15, -.231)], "yellow", (0, -.358, 0))
    for x in (-.3, .3):
        cyl((x, -.316, -.495), .046, .045, "steel", UPRIGHT, .01, 8)
    for x in (-.356, .356):
        cyl((x, -.416, .025), .079, .094, "gunmetal", UPRIGHT, .017, 9)


def hooks():
    block(0, -.122, 1.14, 5, .244, .63, "woodL", .07)
    for x in (-1.84, -.63, .63, 1.84):
        cyl((x, -.29, 1.44), .19, .12, "brass", UPRIGHT, 0, 8)
        sweep([(x, -.31, 1.45), (x, -.59, 1.34), (x, -.74, 1.45), (x, -.75, 1.64)], .086, "steel", 6)
        ball((x, -.75, 1.64), .105, "chrome", n=6)
    with at((.63, -.45, 0)):
        plate([(-.46, 0), (.46, 0), (.37, .81), (.58, .37), (.79, .46), (.54, 1.18),
               (.19, 1.37), (-.19, 1.37), (-.54, 1.18), (-.79, .46), (-.58, .37), (-.37, .81)],
              .31, "navy", (0, .14, 0), UPRIGHT, .044, 1)
        label(0, -.179, .61, .044, 1.2, "yellow")
        for s in (-1, 1):
            label(.216*s, -.18, .36, .23, .087, "glazeL", 18*s)
        ball((0, -.078, 1.23), (.4, .194, .281), "glazeL", n=8)


def poster():
    panel(0, 0, 0, 2.4, 3.2, .085, "navy", .13, .019)
    panel(0, -.084, 0, 2.26, 3.06, .019, "cream", .098)
    words("NO", 0, -.109, -.59, .62, "navy")
    words("RUNNING", 0, -.11, -1.12, .408, "navy")
    with at((0, -.111, .611), UPRIGHT):
        sector(.702, .862, 0, 360, .009, "red", b=0, n=22)
        for path in [[(-.51, -.27), (-.24, -.34), (-.08, -.07), (.14, .22)],
                     [(-.08, -.07), (.24, -.18), (.32, -.47)],
                     [(-.38, .11), (-.16, .28), (.24, .098), (.48, .226)]]:
            strip(path, .127, .012, "ink")
        cyl((.229, .391, .007), .142, .014, "ink", b=0, n=10)
    label(0, -.128, .61, 1.56, .156, "red", 43)
    for x in (-.99, .99):
        for z in (-1.39, 1.39):
            cyl((x, -.114, z), .048, .032, "steel", UPRIGHT, 0, 7)


MODELS = {
    "SchoolLockers": piece(lockers, (18, 4, 7.5)),
    "SchoolLocker": piece(lambda: lockers(2), (5, 3, 7.5)),
    "PupilDesk": piece(pupil, (4, 5, 3)),
    "TeacherDesk": piece(teacher, (9, 5, 3.4)),
    "ChalkBoard": piece(board, (10, 1.5, 7)),
    "LabTable": piece(lab, (14, 6, 3.6)),
    "BookShelf": piece(bookshelf, (14, 4, 7.5)),
    "CanteenTable": piece(canteen, (14, 6, 3.2)),
    "CanteenCounter": piece(serving, (14, 4, 4)),
    "BallCart": piece(cart, (5, 5, 4)),
    "SchoolChair": piece(seat, (3, 3, 3.6)),
    "Globe": piece(globe, (3, 3, 5)),
    "TrophyCase": piece(trophies, (5, 4, 7)),
    "Skeleton": piece(skeleton, (3, 3, 6.5)),
    "SchoolBell": piece(bell, (1.8, .9, 1.8), "wall"),
    "SchoolClock": piece(clock, (2, .4, 2), "wall"),
    "PaperStars": piece(drawings, (4, .15, 2.4), "wall"),
    "FireAlarm": piece(alarm, (1, .4, 1.4), "wall"),
    "CoatHooks": piece(hooks, (5, .8, 1.8), "wall"),
    "HallPoster": piece(poster, (2.4, .12, 3.2), "wall"),
}

if __name__ == "__main__":
    run(MODELS)

