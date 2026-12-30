"""Station fixtures. Build with boss_desk/make.sh build ../shop/station.py."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on


def panel(x, y, z, w, h, d, m, r=.18, b=0, seg=2):
    """The back is on y, the face on y - d."""
    rbox((x, y, z), (w, h, d), m, r, b, UPRIGHT, seg, 1)


def dot(x, y, z, r, m, n=10):
    print_on(arcpts(r, 0, 360 - 360/n, n-1), m, (x, y, z))


def words(s, x, y, z, size, m):
    text(s, (x, y, z), size, m, depth=0)


def stripes(x, y, z, h, count=2, m="orange"):
    for i in range(count):
        a = (i - (count-1)/2) * .91*h
        print_on([(a-.5*h, -h/2), (a+.05*h, -h/2), (a+.5*h, h/2), (a-.05*h, h/2)],
                 m, (x, y, z))


def chip(x, y, z, scale):
    with at((x, y, z), scale=scale):
        print_on([(-.5, .13), (-.29, -.12), (.02, -.22), (.12, -.07),
                  (.33, -.09), (.51, .21), (.16, .14), (-.19, .21)], "stoneD")
        label(-.52, -.002, -.2, .16, .067, "stoneD", 39)


def console():
    # Rolled overhang above a recessed kick panel. Cross section in YZ.
    rbox((0, .23, 0), (8.32, 3.85, 1.85), "navy", .48, .12, seg=2, bseg=1)
    block(0, -1.72, .29, 6.98, .11, 1.37, "stoneD", .047)
    for x in (-2.57, 2.57):
        for i in range(4):
            label(x, -1.781, .63+.17*i, 1.2, .087, "screen")
    plate([(-2.38, 1.57), (2.36, 1.57), (2.36, 3.83), (1.91, 4.51), (.78, 4.51),
           (.56, 4.39), (-.38, 2.41), (-2.24, 2.41), (-2.38, 2.26)],
          9, "snow", (-4.5, 0, 0), (90, 0, 90), .13, 1)
    for s in (-1, 1):
        stripes(s*3.18, -2.388, 1.96, .51, 3)
        with at((s*4.5, 0, 0), (0, 0, s*90)):
            label(.96*s, -.006, 2.03, 2.35, .33, "orange")
            for i in range(4):
                label((.89+.29*i)*s, -.006, 3.38, .155, .81, "navy", -9*s)
        with at((s*2.07, .09, 3.4), (-25.4, 0, 0)):
            panel(0, .09, 0, 4.03, 2.14, .27, "steel", .26, .06)
            panel(0, -.17, 0, 3.75, 1.87, .1, "screen", .21)
            panel(0, -.264, 0, 3.42, 1.52, .035, "g_cyan", .14)
            label(0, -.305, 0, 3.29, 1.4, "glaze")
            for j in range(3):
                label(-1.25, -.315, .48-.21*j, .54-j*.09, .106, "mint")
            if s < 0:
                dot(.41, -.32, 0, .48, "noteB", 16)
                with at((.41, -.329, 0), (90, -17, 0), (1, .26, 1)):
                    lathe([(.86, 0), (1, 0)], "mint", n=20)
            else:
                with at((.31, -.321, 0), UPRIGHT):
                    strip([(-1.28, -.34), (-.68, -.34), (-.39, .31),
                           (-.02, -.58), (.27, .51), (.58, -.11), (1.16, -.11)], .104, .014, "mint")
    block(-1.11, -1.34, 2.4, 5.63, 1.62, .14, "gunmetal", .066)
    for i in range(3):
        for j in range(2):
            block(-.83+i*.92, -1.67+.64*j, 2.54, .72, .44, .13, "mint" if j else "snow")
    cyl((-2.84, -1.33, 2.62), .574, .21, "screen", b=.05, n=12)
    ball((-2.84, -1.33, 2.72), (.47, .47, .35), "red", n=9)
    with at((-2.56, -1.43, 3.112), (33, 0, 9)):
        block(0, 0, 0, 1.23, 1.16, .034, "noteY")
        with at((0, 0, .047), (-90, 0, 0)):
            words("FIX", 0, 0, .197, .5, "screen")
            words("ME", 0, 0, -.21, .5, "screen")
    block(2.6, -1.32, 2.39, 1.87, 1.68, .41, "navy", .14)
    block(2.6, -1.32, 2.8, .59, 1.27, .032, "ink")
    with at((2.6, -1.21, 2.76), (23, 0, 0)):
        block(0, 0, 0, .34, .34, 1.18, "chrome", .048)
        cyl((0, 0, 1.24), .32, 1.89, "orange", (0, 90, 0), .083, 12)
        cyl((0, 0, 1.24), .187, 1.91, "stoneD", (0, 90, 0), 0, 8)
    chip(-.91, -2.39, 2.06, .38)


def cryo():
    panel(0, 2.4, 4.08, 5, 7.84, 4.45, "snow", 1.24, .45, 4)
    rbox((0, 0, 0), (4.22, 4.22, .56), "navy", .61, .1, seg=2, bseg=1)
    panel(-.19, -1.96, 4, 4.03, 6.49, .24, "navy", 1.04, .09, 4)
    panel(-.19, -2.19, 4, 3.69, 6.11, .16, "glazeL", .94, .068, 4)
    panel(-.19, -2.34, 4, 3.45, 5.89, .06, "noteB", .91, 0, 4)
    for s in (-1, 1):
        with at((-.19+s*.57, -2.414, 4.76), UPRIGHT):
            strip(arcpts(.287, 195, 345, 6), .119, .014, "glaze")
        with at((s*2.5, .16, 0), (0, 0, s*90)):
            for z in (1.39, 6.55):
                label(0, -.005, z, 3.54, .44, "orange")
            for j in range(4):
                label(s*.72, -.006, 2.31+j*.21, 1.23, .11, "stoneD")
    dot(-.19, -2.42, 4.04, .174, "glaze")
    for x, z, h in ((-1.51, 5.49, .81), (-1.51, 4.77, .31), (1.12, 2.77, 1.54)):
        panel(x, -2.399, z, .11, h, .012, "snow", .055)
    for z in (2.09, 5.86):
        block(-2.07, -2.14, z-.41, .51, .54, .82, "stoneD", .094)
    panel(1.96, -1.93, 4.06, .93, 1.91, .62, "chrome", .31, .12)
    panel(1.96, -2.55, 4.06, .62, 1.41, .038, "screen", .2)
    for i in (-1, 0, 1):
        label(1.96, -2.599, 4.06+i*.346, .38, .17, "mint")
    panel(0, -2.047, 7.46, 1.56, .69, .08, "navy", .28)
    words("Z Z Z", 0, -2.14, 7.46, .45, "mint")
    chip(.55, -2.06, .73, .56)


def cargo():
    block(0, 0, .17, 4.59, 4.59, 4.57, "chrome", .27)
    block(0, 0, 3.74, 4.68, 4.68, .28, "navy", .08)
    block(0, 0, 3.98, 4.77, 4.77, .88, "snow", .16)
    for i in range(4):
        with at(rot=(0, 0, i*90)):
            for flip in (1, -1):
                with at((0, 0, 2.5), scale=(1, 1, flip)):
                    # Wrap armour around each corner onto both faces.
                    plate([(1.61, -2.51), (2.26, -2.51), (2.51, -2.26), (2.51, -1.61),
                           (2.17, -1.61), (1.61, -2.17)], 1.13, "snow", (0, 0, 1.37), b=.1, seg=1)
                    dot(1.97, -2.518, 1.89, .109, "stoneD", 6)
            if i % 2:
                panel(0, -2.29, 3.23, 2.24, .58, .124, "navy", .25)
                block(0, -2.43, 3.24, 1.77, .25, .23, "steel", .062)
                stripes(0, -2.304, 1.42, .72, 4)
                chip(1.43, -2.305, 2.34, .62)
            else:
                label(0, -2.31, 2.46, 2.2, 2.01, "snow")
                print_on([(-.81, -.18), (.18, -.18), (.18, -.49), (.92, 0), (.18, .49),
                          (.18, .18), (-.81, .18)], "navy", (0, -2.325, 2.74))
                words("THIS SIDE", 0, -2.33, 2.019, .332, "navy")
                words("UP", 0, -2.33, 1.684, .369, "navy")
                stripes(0, -2.308, .91, .41, 5)
    for x in (-1.34, 1.34):
        with at((x-.24, 0, 2.5), (0, 0, 90)):
            panel(0, 0, 0, 4.93, 4.91, .48, "matt", .39, 0)
        block(x, -2.483, 3.19, .75, .19, .71, "steel", .062)
        label(x, -2.586, 3.55, .49, .43, "matt")
    block(0, 0, 4.86, 2, .64, .038, "orange")


def salad():
    # Each rosette has a folded heart and two cupped outer leaves.
    for i, (lean, tint) in enumerate(((-48, "leafB"), (5, "lettuce"), (49, "leafA"))):
        with at((0, .16 if i == 1 else -.08, 0), (0, lean, 0)):
            loft([[(0, -.29, .03), (.19, 0, 0), (0, .27, .02), (-.19, 0, 0)],
                  [(0, -.54, .74), (.46, -.06, .69), (0, .39, .82), (-.45, -.06, .74)],
                  [(0, -.21, 1.16), (.26, .08, 1.08), (0, .27, 1.12), (-.23, .05, 1.09)]], tint, 46)


def plants():
    block(0, 1.63, .02, 13.92, .67, 7.42, "navy", .12)
    block(0, 0, 0, 13.77, 3.92, .67, "stoneD", .11)
    for s in (-1, 1):
        block(s*6.69, 0, .33, .62, 3.98, 6.94, "chrome", .18)
    for i in range(3):
        z = .54 + 2.23*i
        block(0, -.21, z, 12.94, 3.57, .44, "snow", .093)
        block(0, -.64, z+.39, 12.37, 2.21, .14, "leafC")
        for j in range(5):
            with at(((j-2)*2.44, -.86, z+.46), (0, rnd.uniform(-8, 8), rnd.uniform(-17, 17)),
                    (1.17, 1.36, rnd.uniform(1.04, 1.22))):
                salad()
        block(0, -.61, z+1.91, 12.41, 2.65, .33, "matt")
        panel(0, -1.93, z+2.059, 11.89, .222, .072, "g_violet", .07, seg=1)
        for s in (-1, 1):
            stripes(s*5.36, -2.003, z+.22, .303, 3)
    block(0, 0, 7.12, 14, 4, .38, "snow", .148)
    with at((0, 1.97, 0), (0, 0, 180)):
        for x in (-4.2, 0, 4.2):
            label(x, -.005, 3.81, 3.91, 6.21, "stoneD")
            for k in range(4):
                label(x, -.014, 5.14+k*.31, 2.96, .19, "matt")


def valve(x, z):
    cyl((x, -1.08, z), .31, 1.32, "gunmetal", UPRIGHT, 0, 8)
    torus((x, -1.73, z), .765, .141, "red", UPRIGHT, 12, 5)
    for a in (0, 60, 120):
        box((x, -1.73, z), (1.43, .149, .124), "darkred", 0, (0, a, 0))
    cyl((x, -1.76, z), .231, .31, "red", UPRIGHT, .043, 6)
    dot(x, -1.923, z, .13, "steel", 6)


def pipes():
    # Continuous insulated chase behind the pipework, including the two returns.
    block(0, 1.02, .03, 17.92, 1.89, 7.43, "navy", .17)
    for s in (-1, 1):
        block(s*8.59, .08, 0, .82, 3.16, 7.5, "stoneD", .135)
    for i, z in enumerate((1.02, 2.84, 4.66, 6.48)):
        m = ("steel", "snow", "glazeL", "snow")[i]
        if i in (0, 3):
            x = 6.96 if i else -6.96
            s = 1 if i else -1
            sweep([(-8.41*s, -.46, z), (x-s*.99, -.46, z), (x-s*.31, -.46, z-s*.28),
                   (x, -.46, z-s*1.08), (x, -.46, z-s*1.81)], .69, m, 10)
            cyl((x, -.46, z-s*1.27), .78, .39, "gunmetal", b=0, n=10)
        else:
            cyl((0, -.46, z), .68, 16.82, m, (0, 90, 0), 0, 10)
        for x in (-5.37, 4.72):
            cyl((x, -.46, z), .819, .49, "gunmetal", (0, 90, 0), 0, 10)
        if i in (0, 3):
            cyl((-.96, -.46, z), .746, .45, "orange", (0, 90, 0), 0, 10)
    valve(-4.08, 2.84)
    valve(3.37, 4.66)
    # A first-aid dressing on the blue coolant main.
    for i in range(4):
        cyl((-2.12+i*.49, -.46, 4.66), .763+i*.018, .68, "paper" if i%2 else "white",
            (0, 90, -7+5*i), 0, 10)
    with at((-1.43, -1.29, 4.67), (0, -19, 0)):
        panel(0, .18, 0, 1.45, .58, .22, "tan", .27)
        label(0, -.047, 0, .48, .44, "cream")
        for s in (-1, 1):
            for z in (-.107, .107):
                dot(s*.462, -.05, z, .052, "woodD", 6)
    with at((0, 1.97, 0), (0, 0, 180)):
        for x in (-6, -2, 2, 6):
            label(x, -.006, 3.71, 3.81, 6.57, "stoneD")
            stripes(x, -.014, 5.78, .61, 4)



def tank():
    # Wide flat facets let the duck and measuring marks follow the vessel.
    with at(rot=(0, 0, 11.25)):
        lathe([(0, 0), (1.76, 0), (2, .22), (2, .64), (1.84, .81), (1.68, .81),
               (1.68, 1.16), (1.91, 1.23), (1.91, 1.47), (1.73, 1.56),
               (1.73, 6.46), (1.91, 6.51), (1.91, 6.79), (1.63, 6.84), (1.63, 7.11),
               (1.86, 7.18), (1.86, 7.54), (1.51, 7.86), (.89, 7.86), (.8, 8), (0, 8)],
              ["navy", "gunmetal", "navy", "snow", "steel", "stoneD", "steel", "snow", "chrome",
               "noteG", "chrome", "snow", "steel", "orange", "steel", "snow", "snow", "stoneD", "navy", "steel"], n=16)
    for s in (-1, 1):
        with at(rot=(0, 0, s*67.5)):
            block(0, -1.72, .61, .47, .37, 6.83, "stoneD", .102)
            for z in (1.27, 6.64):
                block(0, -1.83, z-.31, .67, .33, .62, "chrome", .08)
    for a, z, h in ((-45, 5.41, 1.43), (-45, 4.27, .45), (22.5, 2.53, 1.21)):
        with at(rot=(0, 0, a)):
            panel(0, -1.696, z, .118, h, .014, "snow", .058)
    for i in range(11):
        with at(rot=(0, 0, 45)):
            label(.075, -1.705, 2.05+i*.38, .26 if i%5 else .39, .055, "teal")
    # Clip the silhouette against each pane so no ink hangs off the cylinder.
    outline = [(-.94, .39), (-.64, .47), (-.57, .68), (-.39, .81), (-.12, .79),
               (.05, .63), (.086, .41), (-.013, .2), (.28, .098), (.56, .13),
               (.87, .37), (.87, -.03), (.71, -.43), (.39, -.65), (-.27, -.69),
               (-.63, -.54), (-.78, -.27), (-.73, .01), (-.54, .21), (-.86, .26)]
    for j in (-1, 0, 1):
        a = j*pi/8
        pts = outline[::-1]
        for s in (-1, 1):
            edge = 1.73*sin(a+s*pi/16)
            clipped = []
            for (x, z), (u, v) in zip(pts, pts[1:]+pts[:1]):
                if s*(x-edge) <= 0:
                    clipped.append((x, z))
                if (x-edge)*(u-edge) < 0:
                    clipped.append((edge, z+(v-z)*(edge-x)/(u-x)))
            pts = clipped
        with at(rot=(0, 0, j*22.5)):
            print_on([((x-1.704*sin(a))/cos(a), z) for x, z in pts], "darkgreen", (0, -1.704, 3.83))
    dot(-.297, -1.719, 4.36, .064, "noteG", 8)
    for x, z, r in ((.11, 5.01, .096), (-.07, 5.37, .155), (.16, 5.84, .081)):
        dot(x, -1.71, z, r, "mint")
    panel(0, -1.88, .43, 1.23, .35, .15, "gunmetal", .114)
    for i in (-1, 0, 1):
        label(i*.29, -2.043, .43, .16, .133, "mint" if i < 1 else "orange")


def holo():
    lathe([(0, 0), (2.71, 0), (2.96, .16), (2.96, .39), (2.79, .45), (2.99, 1.42),
           (3.42, 1.59), (3.86, 1.59), (4, 1.72), (4, 1.99), (3.86, 2.12),
           (3.41, 2.12), (3.29, 2.05), (1.77, 2.05), (1.65, 2.1), (1.39, 2.1), (0, 2.1)],
          ["navy", "gunmetal", "stoneD", "navy", "chrome", "navy", "navy", "steel", "snow",
           "snow", "snow", "steel", "screen", "teal", "mint", "glaze"], n=24)
    for i in range(6):
        with at(rot=(0, 0, i*60)):
            block(0, -2.872, .31, .47, .32, 1.29, "navy", .062)
            label(0, -3.04, 1.17, .29, .15, "mint")
            sector(3.49, 3.84, -95, -85, .019, "orange", 2.116, 0, 2)
            block(0, -2.78, 2.048, .73, .21, .026, "noteB" if i else "orange")
    # A hovering globe with a dark terminator, orbit and a very small moon.
    with at((0, 0, 2.97), (8, -19, 0)):
        lathe([(0, -.66), (.36, -.57), (.58, -.32), (.66, -.07), (.66, .02), (.59, .31),
               (.52, .39), (.34, .57), (0, .66)],
              ["glazeL", "noteB", "g_cyan", "teal", "g_cyan", "noteB", "g_cyan", "noteB"], n=14)
        torus((0, 0, 0), 1.12, .048, "g_cyan", n=22, k=4)
        ico((1.12, 0, 0), (.184, .184, .184), "noteB", sub=1)


def reactor():
    lathe([(0, 0), (3.68, 0), (4, .29), (4, .83), (3.54, 1.01), (3.47, 1.72), (3.45, 1.94), (3.39, 2.5),
           (3.79, 2.71), (3.79, 3.24), (3.23, 3.52), (3.23, 7.74),
           (3.77, 8.03), (3.77, 8.64), (3.24, 8.86), (3.24, 9.01), (3.24, 9.23), (3.24, 9.34),
           (2.82, 9.65), (2.12, 9.65), (2, 10), (0, 10)],
          ["gunmetal", "gunmetal", "navy", "steel", "stoneD", "g_mint", "stoneD", "chrome", "snow", "navy",
           "g_mint", "navy", "snow", "chrome", "navy", "g_mint", "navy", "stoneD", "steel", "gunmetal", "navy"], n=16)
    for i in range(12):
        with at(rot=(0, 0, 30*i+15)):
            plate([(-.31, 3.16), (.31, 3.16), (.31, 3.69), (.18, 3.98),
                   (.18, 7.22), (.31, 7.54), (.31, 8.08), (-.31, 8.08),
                   (-.31, 7.54), (-.18, 7.22), (-.18, 3.98), (-.31, 3.69)],
                  .51, "gunmetal", (0, -3.03, 0), UPRIGHT, 0)
            if i % 2:
                block(0, -3.47, .67, .86, .62, 2.1, "navy", .09)
    for i in range(16):
        with at(rot=(0, 0, 22.5*i+11.25)):
            stripes(0, -3.706, 8.35, .48, 2)
    with at((0, -3.74, 3.47), (0, -6, 0)):
        panel(0, .35, 0, 3.41, 1.93, .47, "navy", .16)
        label(0, -.128, 0, 3.26, 1.77, "noteY")
        for s, z in (("PLEASE", .36), ("KNOCK", -.36)):
            words(s, 0, -.141, z, .695, "screen")
        for x in (-1.45, 1.45):
            for z in (-.736, .736):
                dot(x, -.155, z, .067, "gunmetal", 6)


def stool():
    lathe([(0, .31), (.51, .31), (.51, .71), (.34, .78), (.34, 1.46), (.53, 1.54), (.53, 1.71),
           (1.08, 1.71), (1.22, 1.82), (1.22, 1.94), (1.25, 2.02), (1.25, 2.3),
           (1.19, 2.47), (.96, 2.57), (0, 2.6)],
          ["navy", "navy", "steel", "chrome", "navy", "navy", "gunmetal", "navy", "navy",
           "copper", "orange", "orange", "orange", "orange"], n=16)
    for i in range(4):
        with at(rot=(0, 0, 90*i+24)):
            block(0, -.64, .38, .43, 1.14, .31, "steel", .079)
            cyl((0, -.97, .239), .239, .32, "rubber", (0, 90, 0), .043, 8)
            cyl((0, -.97, .239), .096, .332, "stone", (0, 90, 0), 0, 6)
    with at((-.26, -.94, 2.568), (17, 0, -16)):
        block(0, 0, 0, .39, .5, .029, "tan", turn=14)
    block(0, -.74, 1.57, .24, .89, .107, "gunmetal")
    block(0, -1.16, 1.54, .59, .31, .151, "navy", .051)



def locker():
    # Deep navy liner with an unbroken back and a rolled shutter in the lintel.
    panel(0, 1.5, 3.75, 4.96, 7.48, .49, "navy", .51, .089)
    for s in (-1, 1):
        block(s*2.28, 0, .095, .44, 2.96, 7.31, "chrome", .146)
        with at((s*2.5, 0, 0), (0, 0, s*90)):
            label(0, -.006, 5.91, 2.64, .34, "orange")
            for i in range(4):
                label(0, -.008, 1.1+.216*i, 1.72, .099, "navy")
        for z in (1.26, 5.57):
            block(s*2.26, -1.49, z, .25, .16, .43, "stoneD")
    for z, h in ((0, .36), (7.03, .47)):
        block(0, 0, z, 4.99, 2.99, h, "snow", .144)
    for z in (1.48, 5.29):
        block(0, -.09, z, 4.23, 2.71, .164, "steel", .057)
    # A helmet with orange ear seals, oversized inset visor and reflected light.
    with at((0, -.24, 5.45), (0, 0, -9)):
        lathe([(0, 0), (.84, 0), (.84, .17), (1, .35), (1.02, .84), (.86, 1.21),
               (.56, 1.42), (0, 1.51)], ["navy", "navy", "snow", "snow", "snow", "snow", "snow"], n=10)
        panel(0, -.36, .78, 1.69, 1.07, .739, "screen", .47, .193, 3)
        label(-.41, -1.107, 1.03, .33, .085, "noteB", -22)
        label(-.57, -1.108, .86, .12, .077, "snow", -22)
        for s in (-1, 1):
            cyl((s*.984, 0, .69), .358, .22, "orange", (0, 90, 0), 0, 9)
    # Hook, soft pressure suit, segmented gloves, boot soles and utility belt.
    sweep([(0, -.15, 5.34), (0, -.15, 4.81)], .069, "steel", 6)
    with at((0, -.15, 0), (0, 0, 4)):
        lathe([(0, 3.02), (.76, 3.02), (.8, 3.35), (.91, 4.44), (.72, 4.63), (.49, 4.73),
               (.48, 4.88), (0, 4.88)], ["chrome", "snow", "snow", "snow", "snow", "navy", "navy"],
              n=9, scale=(1, .69, 1))
        for s in (-1, 1):
            with at((s*.436, 0, 0)):
                lathe([(0, 1.83), (.389, 1.83), (.389, 2.21), (.412, 2.4), (.425, 3.25), (0, 3.25)],
                      ["steel", "snow", "orange", "snow", "snow"], n=8)
                block(0, -.122, 1.69, .797, 1.01, .38, "navy", .117)
            with at((s*1.24, 0, 3.68), (0, -13*s, 0)):
                lathe([(0, -.96), (.27, -.88), (.32, -.6), (.367, -.42), (.39, .41),
                       (.388, .6), (.34, .756), (0, .91)],
                      ["steel", "chrome", "navy", "snow", "orange", "snow", "snow"], n=8)
        block(0, 0, 3.1, 1.69, 1.14, .21, "orange")
        block(0, -.598, 3.05, .51, .141, .307, "stoneD")
        panel(0, -.49, 4.031, .966, .717, .187, "steel", .11)
        label(0, -.69, 4.067, .711, .403, "navy")
        for i in range(3):
            label(-.208+i*.203, -.702, 4.066, .103, .217, "mint" if i else "orange")
    with at((-.58, -.54, .36), (0, 0, -7)):
        block(0, 0, 0, 1.86, 1.21, .63, "snow", .087)
        block(0, 0, .601, 1.91, 1.26, .245, "orange", .069)
        block(0, -.659, .452, .32, .11, .279, "gunmetal")
        sweep([(-.33, 0, .82), (-.33, 0, 1.04), (.33, 0, 1.04), (.33, 0, .82)], .059, "navy", 5)


def galley():
    # The worktop is low enough to leave the dispenser inside the collision box.
    block(0, 0, 0, 13.56, 3.81, .32, "navy", .077)
    block(0, .13, .28, 13.87, 3.61, 1.84, "stoneD", .114)
    for i in range(5):
        x = (i-2)*2.68
        panel(x, -1.63, 1.18, 2.59, 1.644, .299, "chrome" if i != 2 else "navy", .142, .054)
        panel(x, -1.925, 1.64, 1.26, .257, .112, "navy" if i != 2 else "steel", .116)
        if i in (0, 4):
            stripes(x, -1.939, .693, .451, 4)
    rbox((0, 0, 2.03), (14, 4, .29), "snow", .56, .081, seg=2, bseg=1)
    panel(0, 1.84, 3.091, 13.47, 1.818, .43, "steel", .31, .092)
    # Squeeze lunches with crimped seams and different caps.
    block(-4.24, .13, 2.31, 4.44, 1.63, .296, "navy", .074)
    for i, tint in enumerate(("orange", "noteG", "noteY", "orange")):
        with at((-5.76+i*1.01, .05, 2.565), (0, 0, (-9, 6, -7, 12)[i])):
            loft([[(-w, -d, z), (w, -d, z), (w, d, z), (-w, d, z)]
                  for w, d, z in ((.39, .25, 0), (.44, .29, .51), (.374, .07, 1), (.397, .07, 1.1))], "paper")
            cyl((-.17, 0, 1.167), .131, .182, tint, b=0, n=7)
            with at((0, -.287, .531), (-23, 0, 0)):
                label(0, -.006, .116, .66, .315, tint)
                label(0, -.012, .14, .41, .067, "navy")
    panel(0, 1.426, 3.14, 3.86, 1.51, .196, "navy", .19)
    for i in (-1, 0, 1):
        with at((i*1.03, 1.219, 3.1), (0, (8, -6, 15)[i], 0)):
            label(0, 0, 0, .841, .989, ("noteY", "snow", "noteB")[i])
            for j in range(3):
                label(-.04, -.009, .11-.165*j, .54-.067*j, .063, "glaze")
            cyl((-.08, -.062, .372), .117, .127, "red" if i == 1 else "orange", UPRIGHT, 0, 8)
    block(4.18, .77, 2.31, 3.24, 1.44, 1.67, "navy", .163)
    block(4.18, -.41, 2.32, 3.24, 2.11, .149, "steel", .059)
    panel(4.96, .066, 3.28, .894, .87, .237, "chrome", .173)
    for i in range(3):
        label(4.96, -.18, 3.08+i*.205, .539, .108, "teal" if i else "orange")
    sweep([(3.68, .25, 3.66), (3.68, -.83, 3.66), (3.68, -1.01, 3.48), (3.68, -1.01, 3.268)],
          .139, "chrome", 8)
    cyl((3.68, -1.01, 3.29), .178, .17, "gunmetal", b=0, n=9)
    lathe([(0, 0), (.27, 0), (.341, .61), (.281, .61), (.25, .48), (0, .48)],
          ["snow", "snow", "snow", "steel", "coffee"], (3.68, -.994, 2.469), n=10)
    sweep([(3.96, -.994, 2.99), (4.25, -.994, 2.99), (4.25, -.994, 2.59),
           (3.92, -.994, 2.59)], .053, "snow", 5)


def sleeper():
    # Open at the foot and along the aisle. Roof and deck roll into the headboard.
    for z, h, m in ((0, .45, "navy"), (.36, .683, "chrome"), (5.86, .64, "snow")):
        rbox((0, 0, z), (5, 9, h), m, .57, .137, seg=2, bseg=1)
    block(-2.19, 0, .82, .56, 8.61, 5.31, "stoneD", .189)
    panel(0, 4.41, 3.38, 4.88, 5.97, .69, "chrome", .61, .164)
    block(2.19, -4.121, .91, .514, .64, 5.23, "snow", .166)
    panel(0, 3.724, 3.499, 3.99, 4.49, .169, "navy", .56)
    panel(0, 3.56, 4.72, 2.42, .427, .093, "mint", .21)
    stripes(.072, -4.507, 6.18, .358, 4)
    rbox((0, -.13, 1.03), (4.24, 7.94, .455), "snow", .52, .154, seg=2, bseg=1)
    box((0, 2.59, 1.84), (3.56, 1.62, .734), "snow", .331, (9, 0, -4), 1)
    # Gathered sleeping bag with two transverse webbing straps and side releases.
    for y, d, w, h, m in ((-1.13, 5.77, 3.59, .78, "glazeL"), (1.397, .716, 3.72, .91, "noteB"),
                           (-2.81, .349, 3.66, .851, "navy"), (.29, .349, 3.66, .851, "navy")):
        panel(0, y+d/2, 1.81, w, h, d, m, .381, .104 if d > .4 else 0, 3)
        if m == "navy":
            block(1.85, y, 1.625, .133, .537, .39, "orange", .043)
    # Pinch both curtains into their tie-backs, preserving thickness at the folds.
    for rear in (False, True):
        with at((1.97, 3.67, 0) if rear else (-1.97, -4.02, 0), (0, 0, -90 if rear else 0)):
            length = 2.48 if rear else 1.69
            sweep([(0, 0, 5.681), (length+.18, 0, 5.681)], .091, "navy", 6)
            rings = []
            for z, spread, amp in ((1.091, .87, .18), (2.98, .39, .079), (3.25, .37, .074), (5.72, 1, .166)):
                row = [(length*spread*i/12, amp*sin(i*pi/2), z+.047*sin(i)) for i in range(13)]
                rings.append(row+[(x, y+.081, t) for x, y, t in row[::-1]])
            loft(rings, "orange", 41)
            block(.19*length, 0, 2.969, length*.44, .328, .282, "copper", .046)
            for i in range(3):
                block((.11+.376*i)*length, 0, 5.548, .14, .273, .407, "steel")
    with at((2.5, 0, 0), (0, 0, 90)):
        stripes(-2.95, -.007, .711, .381, 3)
        stripes(2.95, -.007, 6.18, .323, 3)



def screen():
    panel(0, 0, 0, 4.86, 2.86, .24, "navy", .36, .068)
    panel(0, -.17, 0, 5, 3, .26, "chrome", .32, .066, 3)
    panel(0, -.422, 0, 4.61, 2.63, .047, "screen", .23)
    panel(0, -.466, 0, 4.32, 2.34, .016, "g_cyan", .152)
    label(0, -.486, 0, 4.16, 2.18, "glaze")
    for j in range(7):
        label(-1.65+j*.55, -.489, -.014, .016, 1.95, "teal")
    for j in range(5):
        label(0, -.49, -.82+j*.41, 3.93, .016, "teal")
    with at((0, -.494, 0), UPRIGHT):
        strip([(-1.88, .8), (-1.11, .13), (-.62, .57), (.16, -.26), (.58, .04),
               (1.55, -.667)], .167, .009, "pink")
    print_on([(1.187, -.784), (1.885, -.926), (1.606, -.271)], "pink", (0, -.51, 0))
    for x, z in ((-1.88, .8), (-1.11, .13), (-.62, .57), (.16, -.26), (.58, .04)):
        dot(x, -.51, z, .121, "pink")
    for x in (-2.291, 2.291):
        for z in (-1.29, 1.29):
            cyl((x, -.431, z), .079, .048, "stoneD", UPRIGHT, 0, 6)
    stripes(-1.364, -.436, -1.4, .126, 4)


def grille():
    panel(0, 0, 0, 4, 2, .44, "steel", .363, .104, 3)
    panel(0, -.421, 0, 3.62, 1.67, .107, "navy", .25)
    panel(0, -.526, 0, 3.39, 1.45, .029, "ink", .179)
    for i in range(5):
        z = -.56 + i*.278
        if i == 1:
            # A buckled slat is still anchored at both ends.
            loft([[(x, y, h+z+rise) for y, h in ((-.53, .12), (-.822, -.061), (-.822, -.147), (-.53, .023))]
                  for x, rise in ((-1.68, 0), (.32, 0), (.86, -.146), (1.69, 0))], "steel")
        else:
            box((0, -.671, z), (3.32, .351, .113), "chrome", .03, (31, 0, 0), 1)
    for x in (-1.801, 1.801):
        for z in (-.78, .78):
            cyl((x, -.435, z), .083, .074, "stoneD", UPRIGHT, 0, 7)
            label(x, -.479, z, .108, .022, "chrome", 33)
    # One inspection tag got sucked in.
    with at((-.997, -.693, .224), (0, 11, 0)):
        loft([[(-.251, y, z), (.251, y, z), (.251, y-.017, z), (-.251, y-.017, z)]
              for y, z in ((.127, .18), (-.161, .014), (-.212, -.39), (-.334, -.57))], "noteY")
        label(0, -.231, -.161, .317, .075, "navy")


def sign():
    panel(0, 0, 0, 3, 2, .114, "orange", .181, .032, 3)
    for s in (-1, 1):
        stripes(0, -.118, .891*s, .151, 16, "snow")
    panel(0, -.113, 0, 2.72, 1.59, .022, "snow", .116)
    words("MIND", 0, -.143, .354, .784, "screen")
    words("THE VOID", 0, -.143, -.336, .481, "screen")
    for s in (-1, 1):
        for t in (-1, 1):
            cyl((s*1.339, -.124, t*.846), .068, .049, "stoneD", UPRIGHT, 0, 8)
            label(s*1.339, -.153, t*.846, .084, .017, "chrome", -37)
    chip(-1.273, -.141, -.54, .176)


def port():
    lathe([(0, 0), (1.85, 0), (2, .16), (2, .509), (1.87, .66), (1.57, .66), (1.47, .556),
           (1.47, .38), (1.408, .32), (0, .32)],
          ["navy", "stoneD", "chrome", "snow", "steel", "gunmetal", "navy", "glaze", "screen"],
          rot=UPRIGHT, n=28)
    for i in range(10):
        with at(rot=(0, 36*i, 0)):
            cyl((0, -.701, 1.727), .116, .167, "stoneD", UPRIGHT, .031, 6)
            dot(0, -.791, 1.727, .073, "steel", 6)
    # Crop the curved limb to the circular opening. Clouds track the tilted equator.
    with at((-.51, -.336, -.589), (0, 17, 0)):
        dot(0, 0, 0, .961, "orange", 28)
        print_on(arcpts(.966, 19, 159, 12)+arcpts(.909, 159, 19, 12), "cheese", (0, -.01, 0))
        for x, z, w, h, m in ((-.18, .435, 1.09, .123, "crust"), (.428, .289, .612, .094, "crust"),
                               (.146, -.027, 1.39, .155, "copper"), (-.084, -.326, .946, .068, "copper")):
            panel(x, -.011, z, w, h, .011, m, h*.48, seg=2)
    dot(.701, -.349, .654, .158, "lilac", 14)
    dot(.735, -.36, .692, .107, "noteP")
    for i in range(47):
        x, z = rnd.uniform(-1.34, 1.34), rnd.uniform(-1.34, 1.34)
        if x*x+z*z < 1.79 and (x+.51)**2+(z+.589)**2 > 1.12 and (x-.7)**2+(z-.65)**2 > .072:
            dot(x, -.341, z, rnd.uniform(.014, .039), "snow", 5)
    for x, z, r in ((-.519, .887, .127), (1.012, -.387, .087), (.204, .449, .069)):
        print_on([(cos(i*pi/4)*r*t, sin(i*pi/4)*r*t*1.26)
                  for i, t in enumerate((1, .285)*4)], "snow", (x, -.364, z))


def toolbox():
    panel(0, 0, -.12, 1.58, 2.154, .183, "navy", .234, .047)
    block(0, -.403, -1.194, 1.6, .796, .204, "steel", .066)
    for s in (-1, 1):
        block(s*.719, -.441, -1.09, .169, .716, .533, "gunmetal", .043)
        cyl((s*.711, -.795, -.777), .057, .038, "steel", UPRIGHT, 0, 6)
    panel(0, -.154, -.399, 1.371, 1.374, .549, "red", .176, .067)
    panel(0, -.168, .316, 1.38, .11, .532, "darkred", .049)
    panel(0, -.144, .604, 1.423, .519, .573, "red", .106, .047)
    sweep([(-.342, -.424, .814), (-.342, -.424, 1.096), (-.269, -.424, 1.182),
           (.269, -.424, 1.182), (.342, -.424, 1.096), (.342, -.424, .814)], .091, "navy", 6)
    for x in (-.426, .426):
        block(x, -.738, .099, .214, .149, .432, "steel", .036)
        label(x, -.817, .341, .147, .147, "gunmetal")
    # White open-ended spanner stencil, deliberately chipped below the jaw.
    with at((0, -.714, -.361), (0, 41, 0)):
        dot(0, 0, -.298, .134, "snow")
        dot(0, -.007, -.298, .054, "darkred", 6)
        label(0, -.003, -.072, .147, .418, "snow")
        print_on([(-.073, .069), (.073, .069), (.207, .209), (.207, .349), (.107, .448),
                  (.107, .252), (-.107, .252), (-.107, .448), (-.207, .349), (-.207, .209)], "snow")
    chip(-.463, -.713, -.778, .231)



MODELS = {
    "StationScreen": piece(screen, (5, .5, 3), "wall"),
    "StationVent": piece(grille, (4, .8, 2), "wall"),
    "StationSign": piece(sign, (3, .15, 2), "wall"),
    "StationPort": piece(port, (4, .8, 4), "wall"),
    "StationKit": piece(toolbox, (1.6, .8, 2.4), "wall"),
    "SuitLocker": piece(locker, (5, 3, 7.5)),
    "GalleyUnit": piece(galley, (14, 4, 4)),
    "SleepPod": piece(sleeper, (5, 9, 6.5)),
    "LabTank": piece(tank, (4, 4, 8)),
    "HoloTable": piece(holo, (8, 8, 3.5)),
    "Reactor": piece(reactor, (8, 8, 10)),
    "StationStool": piece(stool, (2.5, 2.5, 2.6)),
    "PlantRack": piece(plants, (14, 4, 7.5)),
    "PipeBank": piece(pipes, (18, 4, 7.5)),
    "StationConsole": piece(console, (9, 5, 4.5)),
    "CryoPod": piece(cryo, (5, 5, 8)),
    "CargoCrate": piece(cargo, (5, 5, 5)),
}

if __name__ == "__main__":
    run(MODELS)
