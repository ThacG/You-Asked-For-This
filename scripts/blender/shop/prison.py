"""Parking enforcement, low security wing. Studs, floor origin, front -Y."""
import os
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "../boss_desk"), HERE]
from kit import *  # noqa: F403
from office import piece, block, print_on, label

BOTH = (-1, 1)


def disk(x, y, z, r, m, n=10):
    print_on(arcpts(r, 0, 360 - 360 / n, n - 1), m, (x, y, z))


def stripes(w, y, z, h, count):
    label(0, y, z, w, h, "rubber")
    step = w / count
    for i in range(count):
        x = -w / 2 + i * step
        print_on([(x, -h/2), (x+.51*step, -h/2), (x+step, h/2), (x+.49*step, h/2)],
                 "yellow", (0, y-.007, z))


def bunk():
    for y in (-4.22, 4.22):
        sweep([(-2.22, y, 0), (-2.22, y, 6), (-1.94, y, 6.31), (1.94, y, 6.31),
               (2.22, y, 6), (2.22, y, 0)], .185, "gunmetal", 6)
        for x in (-2.22, 2.22):
            block(x, y, 0, .47, .48, .3, "rubber")
            for z in (1.04, 4.61):
                cyl((x, y-.17, z), .153, .13, "chrome", UPRIGHT, 0, 5)
    for z in (.83, 4.4):
        block(0, 0, z, 4.62, 8.68, .41, "stoneD", .08)
        block(0, 0, z+.4, 4.27, 8.08, .49, "orange", .122)
        for y in (-3.34, -2.93):
            with at((0, y, z+.896), (-90, 0, 0)):
                label(0, 0, 0, 4.03, .201, "cream")
        block(.05, 3.01, z+.88, 3.56, 1.53, .46, "paper", .2, -4)
    for y in (-3.9, -2.27):
        sweep([(2.36, y, .03), (2.36, y, 5.65), (2.04, y, 5.65), (2.04, y, 4.6)], .11, "steel", 6)
    for i in range(4):
        block(2.36, -3.08, .57+i*1.09, .21, 1.66, .16, "gunmetal")
    # The inmate with the longest sentence.
    with at((-.82, -2.31, 1.72), (0, 0, 15)):
        ball((0, 0, .55), (.54, .41, .6), "woodM", n=7)
        ball((0, 0, 1.25), (.64, .49, .56), "woodM", n=8)
        for s in BOTH:
            for x, y, z, r in ((.46, 0, 1.66, .226), (.45, -.28, .26, .31), (.53, 0, .66, .22)):
                ico((s*x, y, z), r, "woodM", 1)
            ico((s*.245, -.445, 1.32), .068, "ink", 1)
        ico((0, -.43, 1.09), (.29, .164, .21), "tan", 1)
        ico((0, -.58, 1.16), (.11, .059, .083), "ink", 1)
        for s in BOTH:
            cyl((.13*s, -.44, .813), .15, .27, "orange", (0, -90*s, 0), 0, 5, .043)


def toilet():
    block(0, 1.02, 0, 2.48, 1.17, 3.04, "gunmetal", .15)
    lathe([(0, 0), (.92, 0), (.86, .22), (.72, .86), (1.24, 1.43), (1.26, 1.77),
           (1.13, 1.84), (.93, 1.8), (.69, 1.32), (0, 1.32)],
          ["stoneD", "steel", "steel", "chrome", "steel", "rubber", "gunmetal", "stoneD", "glazeL"],
          (0, -.52, 0), n=14, scale=(1, 1.1, 1))
    with at((0, -.52, 1.82), scale=(1, 1.1, 1)):
        torus((0, 0, 0), 1.093, .128, "charcoal", n=16, k=5)
    rbox((0, .81, 2.6), (3, 1.82, .49), "steel", .4, .11, seg=2, bseg=1)
    lathe([(1.29, 3.08), (1.34, 3.22), (1.13, 3.22), (1.04, 3.11), (0, 3.11)],
          ["steel", "chrome", "stoneD", "glazeL"], (0, .79, 0), n=12, scale=(1, .58, 1))
    sweep([(-.6, 1.35, 3.04), (-.6, 1.35, 3.86), (-.6, 1.2, 4),
           (-.6, .69, 4), (-.6, .63, 3.78)], .106, "chrome", 7)
    cyl((-.96, .4, 2.29), .18, .24, "chrome", UPRIGHT, .03, 8)
    with at((.43, .59, 3.08), (0, 0, -32)):
        ball((0, .04, .22), (.43, .53, .28), "yellow", n=9)
        ball((0, -.21, .58), .317, "yellow", n=8)
        ball((0, -.52, .51), (.231, .206, .089), "orange", n=7)
        for s in BOTH:
            ico((s*.18, -.45, .65), .049, "ink", 1)
            ico((s*.32, .09, .24), (.162, .341, .171), "cheese", 1)
        ico((0, .48, .34), (.17, .19, .18), "yellow", 1)


def guard():
    block(0, 0, 2.16, 9, 5, .28, "steel", .08)
    block(0, 1.86, .44, 8.44, .32, 1.73, "stoneD")
    for s in BOTH:
        x = s*3.22
        block(x, 0, 0, 1.95, 4.16, .19, "rubber")
        block(x, 0, .18, 2.15, 4.31, 2, "gunmetal", .09)
        for z in (.28, 1.2):
            block(x, -2.18, z, 1.91, .12, .83, "stone")
            block(x, -2.29, z+.51, .89, .18, .133, "charcoal")
        with at((s*1.37-.68, .51, 2.44), (0, 0, -s*9)):
            block(0, -.16, 0, 2.24, 1.64, .21, "charcoal", .07)
            loft([[(-w, y, .21), (w, y, .21), (w, y, h), (-w, y, h)]
                  for w, y, h in ((1.06, -.62, 1.49), (.65, 1.12, 1.19))], "stoneD")
            block(0, -.75, .16, 2.39, .55, 1.49, "gunmetal", .14)
            block(0, -1.05, .34, 2.02, .115, 1.13, "rubber", .052)
            label(0, -1.112, .916, 1.81, .956, "glaze")
            label(-.32, -1.119, 1.11, .85, .102, "noteB")
            label(-.55, -1.119, .89, .39, .083, "steel")
            block(0, -1.137, 0, 2.21, .661, .208, "charcoal")
            for i in range(3):
                block(-.71+i*.43, -1.31, .2, .32, .24, .075, "orange" if i else "yellow")
    torus((2.89, -1.21, 2.66), .48, .23, "crust", n=12, k=6)
    lathe([(.706, 0), (.66, .16), (.49, .24), (.31, .17), (.25, 0)], "pink", (2.89, -1.21, 2.68), n=10)
    for i in range(7):
        a = i*2*pi/7
        block(2.89+.5*cos(a), -1.21+.5*sin(a), 2.903, .18, .062, .04, "cream", turn=i*33)
    cyl((1.89, -2.49, 2.31), .11, .28, "charcoal", UPRIGHT, 0, 8)
    torus((1.89, -2.61, 1.85), .43, .058, "chrome", UPRIGHT, 13, 5)
    for i in range(3):
        with at((1.65+i*.24, -2.65-.045*i, 1.45), (0, 25-i*24, 0)):
            torus((0, 0, 0), .141, .067, "gold", UPRIGHT, 7, 4)
            block(0, 0, -.86, .137, .11, .76, "gold")
            block(.088, 0, -.81, .29, .11, .19, "gold")


def lockers(row=False):
    n, w, d = (6, 3, 3) if row else (1, 5, 2.57)
    block(0, d/2, 0, n*w-.24, d, .31, "charcoal", .06)
    block(0, d/2, .3, n*w, d, 7.01, "gunmetal", .1)
    block(0, d/2-.09, 7.19, n*w, d+.28, .31, "steel", .06)
    for i in range(n):
        with at(((i-(n-1)/2)*w, -.015, 0)):
            ajar = row and i == 3
            label(0, 0, 3.75, w-.096, 6.81, "ink")
            if ajar:
                block(.753, -.212, 1.873, 1.402, .81, .16, "gunmetal")
                for j in range(3):
                    block(.842, -.18, 2.03+j*1.14, 1.176, .916, 1.14, "orange", .32, -6)
                    block(.842, -.18, 2.44+j*1.14, 1.194, .927, .22, "cream", turn=-6)
            with at((-w/2+.11, -.02, 0), (0, 0, -24 if ajar else 0)):
                with at((w/2-.11, -.094, 0)):
                    block(0, 0, .43, w-.25, .188, 6.64, "stone" if i % 3 else "steel", .066)
                    for z in (.88, 6.14):
                        for j in range(3):
                            label(0, -.1, z+j*.26, w*.59, .154, "charcoal")
                            if row:
                                label(0, -.11, z+.09+j*.26, w*.62, .097, "gunmetal")
                            else:
                                block(0, -.151, z+.014+j*.26, w*.62, .135, .114, "gunmetal")
                    label(0, -.103, 5.27, 1.39, .94, "paper")
                    text(str(i+1) if row else "13", (0, -.107, 5.27), 1.1, "ink", depth=0)
                    x = w*.317
                    label(x, -.101, 3.46, .48, 1.48, "charcoal")
                    sweep([(x, -.08, 2.94), (x, -.33, 3), (x, -.33, 3.92), (x, -.08, 3.98)], .105, "chrome", 5)
                    for z in (1.6, 5.06):
                        block(-w/2+.18, -.11, z, .19, .15, .5, "gunmetal")
                    if not row:
                        stripes(3.68, -.12, 2.05, .44, 6)
                        torus((x, -.38, 2.84), .22, .07, "steel", UPRIGHT, 10, 5)
                        block(x, -.38, 2.21, .63, .31, .57, "orange", .07)
                        disk(x, -.544, 2.55, .09, "ink")
                        label(x, -.545, 2.43, .09, .19, "ink")
                        for s in BOTH:
                            with at((s*w/2, d/2, 0), (0, 0, 90*s)):
                                for j in range(5):
                                    label(0, -.01, 5.4+j*.24, 1.4, .105, "charcoal")

def stool():
    lathe([(0, 0), (.95, 0), (.95, .14), (.79, .25), (.46, .25), (.37, .55), (.33, 1.85),
           (.69, 2.03), (1.13, 2.03), (1.25, 2.14), (1.25, 2.46), (1.14, 2.58), (0, 2.6)],
          ["rubber", "rubber", "gunmetal", "steel", "gunmetal", "gunmetal", "steel",
           "stoneD", "charcoal", "orange", "orange", "orange"], n=16)
    for i in range(4):
        with at(rot=(0, 0, 45+i*90)):
            cyl((.68, 0, .296), .125, .12, "chrome", b=0, n=6)
            block(.68, 0, .356, .15, .038, .008, "stoneD")


def porridge():
    block(0, 0, 0, 2.47, 1.53, .117, "gunmetal", .055)
    block(0, 0, .11, 2.25, 1.31, .043, "steel")
    lathe([(0, .147), (.37, .147), (.59, .57), (.53, .57), (.51, .5), (0, .52)],
          ["stoneD", "paper", "cream", "stoneD", "stone"], (-.27, 0, 0), n=9)
    sweep([(-.17, 0, .49), (.35, .15, .97)], [.045, .084], "chrome", 5)
    cyl((.77, 0, .39), .22, .48, "steel", b=0, n=7)
    cyl((.77, 0, .633), .17, .019, "charcoal", b=0, n=7)


def mess():
    rbox((0, 0, 2.58), (14, 3.28, .36), "steel", .38, .09, seg=2, bseg=1)
    block(0, 0, 2.3, 13.35, 2.75, .3, "gunmetal")
    for x in (-4.8, 0, 4.8):
        block(x, 0, 0, .74, 1.34, 2.37, "gunmetal", .08)
        block(x, 0, .23, .43, 4.8, .32, "steel")
        for y in (-2.32, 2.32):
            lathe([(.46, 0), (.46, .27), (.21, .35), (.21, 1.61), (.78, 1.68), (.78, 1.97), (0, 2)],
                  ["charcoal", "gunmetal", "gunmetal", "stoneD", "orange", "orange"], (x, y, 0), n=9)
        with at((x, -.39 if x else .54, 2.94), (0, 0, x*1.5)):
            porridge()


def counter():
    block(0, 0, 0, 13.26, 3.31, .32, "charcoal")
    block(0, 0, .31, 13.65, 3.61, 2.32, "stoneD", .1)
    block(0, 0, 2.54, 14, 4, .26, "steel", .08)
    for i in range(4):
        x = (i-1.5)*3.32
        block(x, -1.86, .42, 3.21, .16, 1.98, "stone", .06)
        for j in range(3):
            label(x, -1.952, .79+j*.23, 2.08, .107, "gunmetal")
        block(x, -1.99, 1.92, 1.13, .23, .16, "chrome")
        block(x, .55, 2.8, 2.97, 2.07, .1, "charcoal", .047)
        block(x, .55, 2.9, 2.67, 1.79, .09, "stone" if i != 1 else "crust")
        if i == 2:
            sweep([(x, .44, 2.93), (x+.53, .87, 3.77)], .065, "chrome", 6)
    for x in (-6.61, 0, 6.61):
        sweep([(x, -.61, 2.78), (x, -.61, 3.72), (x, -.41, 3.98), (x, 1.4, 3.98)], .12, "gunmetal", 6)
    block(0, .49, 3.99, 14, 2.15, .24, "steel", .07)
    stripes(13.61, -.597, 4.11, .19, 22)
    for j in range(2):
        block(0, -1.27+j*.42, 2.8, 13.65, .153, .099, "chrome")
    for j in range(5):
        block(-5.1, .25, 4.23+j*.084, 2.46, 1.41, .08, "gunmetal" if j%2 else "stone", turn=j*2)


def weights():
    block(0, -.34, 1.41, 1.59, 4.31, .29, "gunmetal", .08)
    block(0, -.34, 1.68, 1.87, 4.4, .42, "orange", .155)
    block(0, -.34, 1.87, 1.89, .34, .24, "cream", .06)
    block(0, 1.21, .26, 3.47, .42, .41, "steel")
    for y in (1.21, -2.11):
        block(0, y, 0, 2.49, .54, .26, "rubber", .07)
        sweep([(0, y, .21), (0, y*.79, 1.57)], .32, "steel", 4)
    cyl((0, 1.17, 3.52), .142, 6.17, "chrome", (0, 90, 0), .028, 10)
    for s in BOTH:
        x = 1.62*s
        block(x, 1.21, 0, .61, .96, .28, "charcoal", .06)
        block(x, 1.21, .22, .34, .43, 3.18, "gunmetal", .053)
        sweep([(x, .91, 3.72), (x, .91, 3.39), (x, 1.44, 3.39), (x, 1.44, 3.88)], .097, "steel", 5)
        with at((2.41*s, 1.17, 3.52), (0, 0, s*90)):
            cyl((0, 0, 0), 1.074, .84, "cheese", UPRIGHT, .071, 14)
            cyl((0, -.45, 0), .298, .18, "stoneD", UPRIGHT, 0, 10)
            for i in range(6):
                with at(rot=(0, i*60, 0)):
                    disk(0, -.425, .709, .178 if i%2 else .13, "orange", 8)
            for i in range(7):
                with at(rot=(0, 25.714+i*360/7, 0)):
                    with at((0, 0, 1.051), (-90, 0, 0)):
                        disk(0, 0, 0, .194 if i%2 else .14, "orange", 8)


def bundle(x, y, z, a, size=1):
    with at((x, y, z), (0, 0, a), size):
        # A stripe follows the rolled cloth around its corners.
        profile = [(-.65,.16), (-.49,0), (.49,0), (.65,.16), (.65,.47), (.49,.63), (-.49,.63), (-.65,.47)]
        with at((-1.1, 0, 0), (90, 0, 90)):
            plate(profile, 2.2, "orange", b=0)
        for j in (-.67, 0, .67):
            with at((j, 0, 0)):
                for (y, z), (v, h) in zip(profile[4:]+profile[:1], profile[5:]+profile[:2]):
                    a = math.degrees(math.atan2(h-z, v-y))
                    with at((0, (y+v)/2, (z+h)/2), (90+a, 0, 0)):
                        label(0, -.009, 0, .248, math.hypot(v-y, h-z)+.01, "cream")


def washer():
    block(0, 0, 0, 4.62, 3.82, .32, "rubber", .08)
    block(0, 0, .26, 5, 3.96, 4.67, "steel", .15)
    block(0, 0, 4.76, 5.05, 4, .24, "gunmetal", .072)
    block(0, -2.01, 3.92, 4.68, .15, .75, "stoneD", .066)
    block(-1.33, -2.13, 4.01, 1.81, .16, .54, "chrome", .066)
    label(-1.33, -2.218, 4.23, 1.16, .114, "gunmetal")
    label(1.39, -2.097, 4.29, 1.31, .49, "rubber")
    text("99", (1.39, -2.11, 4.29), .5, "orange", depth=.019)
    cyl((.12, -2.19, 4.28), .292, .29, "orange", UPRIGHT, .045, 10)
    label(.12, -2.34, 4.41, .063, .19, "ink")
    lathe([(0, 0), (1.77, 0), (1.81, .19), (1.69, .39), (1.44, .39), (1.34, .21), (0, .21)],
          ["charcoal", "stoneD", "chrome", "gunmetal", "charcoal", "screen"], (0, -1.97, 2.08), UPRIGHT, 16)
    with at((0, -2.192, 2.08), UPRIGHT):
        for j, a in enumerate((23, -36, 14)):
            with at((.12*(-1)**j, -.57+j*.61, .014*j), (0, 0, a), (.83, .55, .17)):
                bundle(0, 0, 0, 0)
        sector(1.12, 1.23, 45, 132, .019, "noteB", .179, 0, 8)
    block(1.61, -2.38, 1.61, .37, .36, .94, "orange", .088)
    for j in range(5):
        label(-2+j*.18, -1.989, .72, .092, .44, "gunmetal")


def cart():
    for x in (-1.97, 1.97):
        for y in (-1.52, 1.52):
            cyl((x, y, .35), .35, .28, "rubber", UPRIGHT, .04, 9)
            cyl((x, y, .35), .167, .34, "steel", UPRIGHT, 0, 7)
            block(x, y, .51, .24, .27, .42, "gunmetal")
            cyl((x*1.09, y*1.12, 2.04), .111, 2.37, "gunmetal", b=0, n=7)
    for z in (.77, 3.05):
        rbox((0, 0, z), (4.69, 3.72, .22), "steel", .35, .049, seg=2, bseg=1)
    loft([[(x*w, y*d, z) for x, y in ((-1,-1),(1,-1),(1,1),(-1,1))]
          for w, d, z in ((1.94, 1.49, .93), (2.17, 1.72, 1.53), (2.14, 1.65, 3.12))], "tan")
    for x in (-1.69, 1.69):
        block(x, -1.73, .91, .22, .085, 2.21, "cream")
    for x, y, z, a in ((-1.09, -.69, 3.21, -7), (1.05, -.64, 3.21, 5),
                       (.91, .71, 3.22, -6), (-1.03, .69, 3.22, 9), (-.38, 0, 3.78, 12)):
        bundle(x, y, z, a)
    for j in range(7):
        x = .22+j*.242
        loft([[(x+u, y, z+v) for u, v in ((0,0),(.244,0),(.244,.063),(0,.063))]
              for y, z in ((-.84, 3.82), (-1.62, 3.87), (-1.94, 3.61), (-2.03, 2.19+.11*sin(j)))],
             "orange" if j%2 == 0 else "cream")
    sweep([(-2.26, -1.47, 3.14), (-2.67, -1.47, 3.53), (-2.67, 1.47, 3.53), (-2.26, 1.47, 3.14)], .108, "gunmetal", 7)

def barrier():
    # Narrow recessed sight slit with a closed, dark backing.
    plate([(-5, 0), (5, 0), (5, 5.92), (4.48, 6.5), (-4.48, 6.5), (-5, 5.92)],
          .76, "gunmetal", (0, .38, 0), UPRIGHT, .087, 1)
    for s in BOTH:
        x = s*4.42
        block(x, 0, 0, 1.09, 1.5, .48, "rubber", .102)
        block(x, 0, .4, .46, 1.02, 5.62, "steel", .086)
        with at(rot=(0, 0, 90+90*s)):
            label(0, -.392, 3.26, 8.27, 5.98, "yellow")
            for z in (1, 5.56):
                stripes(8.25, -.399, z, 1.09, 5)
            block(0, -.441, 3.42, 4.17, .146, 1.03, "steel", .069)
            label(0, -.523, 3.93, 3.84, .678, "charcoal")
            label(0, -.531, 3.93, 3.53, .47, "screen")
            label(-.9, -.538, 4.05, 1.43, .059, "stoneD")
            for x in (-3.78, 3.78):
                for z in (1.96, 4.62):
                    cyl((x, -.41, z), .14, .096, "gunmetal", UPRIGHT, 0, 6)
            for i in range(3):
                label(2.46+i*.3, -.408, 1.85+i*.18, .68, .06, "stoneD", -36)


def crates():
    for w, d, h, x, y, z, a in ((4.85, 4.8, 2.62, 0, 0, 0, 0), (3.88, 3.62, 2.26, -.29, .18, 2.62, -8)):
        with at((x, y, z), (0, 0, a)):
            block(0, 0, .08, w-.24, d-.24, h-.14, "woodM", .088)
            for k in (0, h-.31):
                block(0, 0, k, w, d, .31, "woodD", .05)
            for s in BOTH:
                block(s*w*.34, 0, 0, .33, d+.025, h+.008, "gunmetal")
                with at((s*w/2, 0, 0), (0, 0, 90*s)):
                    box((0, .057, h/2), (d, .145, .31), "woodD", 0, (0, -23, 0))
            with at((0, -d/2, h*.5), (0, -7, 0)):
                block(0, -.02, -.59, 2.48, .13, 1.24, "cream")
                text("HELD", (0, -.092, .09), .71, "charcoal", depth=.012)
                label(0, -.095, -.29, 1.72, .071, "orange")
    # Evidence item 1, the parking cone.
    block(.06, 0, 4.88, 1.87, 1.87, .19, "rubber", .055, 12)
    lathe([(.73, 5.05), (.55, 5.42), (.43, 5.69), (.273, 6.12), (.17, 6.12), (.15, 5.9), (0, 5.9)],
          ["orange", "cream", "orange", "orange", "woodD", "ink"], (.06, 0, 0), n=10)


def booth():
    block(0, .4, 0, 9.85, 2.65, 3.01, "gunmetal", .09)
    block(0, 0, 2.81, 10, 4, .32, "steel", .082)
    block(0, 1.24, 3.1, 9.93, .61, 3.4, "noteB")
    block(0, .84, 6.13, 10, 1.92, .87, "glaze", .107)
    text("VISIT", (0, -.13, 6.58), .94, "white", depth=.02)
    for x in (-4.76, 0, 4.76):
        block(x, .33, 3.1, .42, 3.01, 3.12, "gunmetal", .078)
    for x in (-2.39, 2.39):
        label(x, .918, 4.64, .52, 2.96, "chrome", 31)
        label(x+.68, .913, 4.64, .146, 2.94, "chrome", 31)
        block(x, -.99, .23, 4.42, .17, 2.42, "stoneD", .053)
        for j in range(4):
            label(x, -1.087, .59+j*.203, 3.23, .102, "charcoal")
        with at((x-1.41, .89, 4.73)):
            block(0, -.09, -.84, .86, .28, 1.79, "steel", .07)
            sweep([(0, -.43, -.69), (0, -.63, -.5), (0, -.63, .48), (0, -.43, .69)], .174, "rubber", 7)
            for z in (-.68, .68):
                cyl((0, -.435, z), .304, .42, "charcoal", UPRIGHT, .051, 8)
            sweep([(0, -.49, -.85), (-.06, -.6, -1.46), (.41, -.59, -1.52),
                   (.57, -.49, -1.26), (.36, -.24, -.34)], .049, "rubber", 5)
        for j in range(4):
            label(x+.43, .903, 3.62+j*.12, .84, .059, "glazeL")


def search():
    for a in (30, 150, 270):
        with at(rot=(0, 0, a)):
            sweep([(2, 0, .13), (.38, 0, 3.64), (.26, 0, 3.94)], [.133, .19, .145], "yellow", 6)
            cyl((2, 0, .14), .25, .28, "rubber", b=.049, n=7)
            sweep([(1.37, 0, 1.49), (0, 0, 1.19)], .089, "stoneD", 5)
    cyl((0, 0, 3.94), .49, .61, "charcoal", b=.07, n=10)
    sweep([(-1.42, 0, 5.71), (-1.42, 0, 4.43), (-1.19, 0, 4.21),
           (1.19, 0, 4.21), (1.42, 0, 4.43), (1.42, 0, 5.71)], .139, "steel", 6)
    cyl((0, 0, 5.66), .297, 3.32, "gunmetal", (0, 90, 0), .04, 9)
    lathe([(0, -1.28), (.78, -1.28), (.86, -.99), (1.15, -.69), (1.22, .49), (1.32, .58),
           (1.32, .87), (1.21, .99), (1.05, .99), (.96, .83), (0, .91)],
          ["rubber", "gunmetal", "steel", "charcoal", "gunmetal", "yellow", "yellow", "steel", "gunmetal", "g_warm"],
          (0, 0, 5.66), (76, 0, 0), n=16)


def lever():
    with at(rot=UPRIGHT):
        rbox((0, 0, 0), (1.8, 3.4, .258), "gunmetal", .23, .063, seg=3, bseg=1)
        rbox((0, 0, .25), (1.69, 3.26, .091), "stone", .2, .036, seg=2, bseg=1)
        rbox((0, 0, .337), (.51, 2.48, .065), "steel", .23, .029, seg=3, bseg=1)
        rbox((0, 0, .396), (.398, 2.37, .019), "ink", .19, 0, seg=3)
    for s in BOTH:
        for z in (-1.33, 1.33):
            cyl((s*.624, -.362, z), .134, .109, "chrome", UPRIGHT, .022, 8)
            label(s*.624, -.421, z, .145, .033, "gunmetal", s*33)
        plate([(-.11,.49), (-.11,-.11), (-.226,-.11), (0,-.54), (.226,-.11), (.11,-.11), (.11,.49)],
              .054, "yellow", (s*.535, -.336, -.24), UPRIGHT, .012, 1)
    cyl((0, -.49, .24), .229, .49, "charcoal", (0, 90, 0), .033, 10)
    sweep([(0, -.492, .21), (0, -.94, 1.33)], [.162, .14], "yellow", 8)
    cyl((0, -.85, 1.119), .214, .18, "brass", (22, 0, 0), .03, 10)
    ball((0, -.989, 1.49), .414, "red", n=12)


def siren():
    block(0, -.14, -.56, 1.07, .28, 1.15, "gunmetal", .089)
    lathe([(0, -.68), (.48, -.68), (.69, -.47), (.69, -.21), (.61, -.12), (.54, -.12),
           (.54, .22), (.472, .44), (.32, .59), (0, .681)],
          ["rubber", "gunmetal", "gunmetal", "steel", "rubber", "g_red", "g_red", "g_red", "g_red"],
          (0, -.61, 0), n=14)
    torus((0, -.61, .18), .545, .043, "darkred", n=14, k=5)
    sweep([(x, -.613, z+.13) for x, z in arcpts(.562, 0, 180, 10)], .043, "darkred", 5)
    for x in (-.38, .38):
        cyl((x, -1.19, -.35), .096, .129, "steel", UPRIGHT, .02, 7)


def camera():
    block(0, -.105, -.67, .72, .21, .88, "gunmetal", .073)
    sweep([(0, -.17, -.4), (0, -.88, -.4), (0, -.88, -.09)], .132, "charcoal", 7)
    cyl((0, -.88, -.23), .249, .77, "gunmetal", (0, 90, 0), .04, 9)
    with at((0, -1.17, .252), (10, 0, -7)):
        block(0, 0, -.41, 1.16, 1.59, .82, "steel", .122)
        block(0, -.815, -.36, 1.03, .096, .71, "rubber", .044)
        lathe([(.349, 0), (.332, .16), (.276, .22), (.214, .22), (.194, .16), (.14, .226), (0, .24)],
              ["charcoal", "gunmetal", "steel", "ink", "glaze", "screen"], (0, -.852, 0), UPRIGHT, 12)
        disk(-.062, -1.096, .076, .044, "noteB")
        disk(.41, -.87, -.195, .062, "red")
        for s in BOTH:
            block(s*.58, -.11, .14, .099, 1.95, .3, "paper", .032)
            with at((s*.58, 0, 0), (0, 0, s*90)):
                for j in range(4):
                    label(.14+j*.102, -.01, -.111, .052, .31, "gunmetal", 22)
        block(0, -.12, .39, 1.23, 2, .13, "cream", .044)


def board(w, h, m):
    block(0, -.036, -h/2, w, .072, h, "gunmetal", .03)
    block(0, -.074, -h/2+.066, w-.132, .035, h-.132, m, .015)
    for s in BOTH:
        for t in BOTH:
            x, z = s*(w/2-.158), t*(h/2-.158)
            cyl((x, -.096, z), .084, .035, "steel", UPRIGHT, .008, 8)
            label(x, -.118, z, .095, .021, "charcoal", s*t*34)


def tallies():
    board(3, 2, "charcoal")
    for k in range(5):
        x, z = (k%3-1)*.861, .41-(k//3)*.82
        for i in range(4):
            a = rnd.uniform(-6, 6)
            with at((x-.23+i*.154, -.099, z), (0, a, 0)):
                print_on([(-.029,-.28), (.03,-.31), (.042,.15), (.022,.302), (-.04,.28)], "paper")
        label(x, -.107, z, .811, .069, "cream", -31)
    # Today's chalk stub is still sitting in the tray.
    block(.87, -.136, -.842, .86, .159, .06, "stone", .022)
    cyl((.88, -.153, -.763), .058, .48, "paper", (0, 90, 0), .01, 12)


def rules():
    board(2.4, 3.2, "charcoal")
    text("RULE 1:", (0, -.102, .99), .589, "paper", depth=.008)
    text("NO", (0, -.102, .18), 1.34, "orange", depth=.008)
    label(0, -.1, -.887, .873, .79, "steel")
    label(0, -.104, -.887, .74, .676, "charcoal")
    text("P", (0, -.11, -.884), .84, "white", depth=.007)
    for a in (-42, 42):
        label(0, -.123, -.887, 1.31, .102, "red", a)


def chart():
    board(2, 6, "paper")
    for j in range(25):
        z = -2.54+j*.211
        w = .88 if j%4 == 0 else .51 if j%2 == 0 else .31
        label(-.89+w/2, -.098, z, w, .061 if j%4 else .092, "ink")
        if j%4 == 0:
            text(str(j//4+1), (.49, -.102, z), .613, "charcoal", depth=.007)
    label(-.385, -.113, 1.013, 1.103, .095, "orange", -4)
    label(-.45, -.114, 1.081, .11, .32, "orange", -4)


MODELS = {
    "BunkBed": piece(bunk, (5, 9, 6.5)),
    "CellToilet": piece(toilet, (3, 3.5, 4)),
    "GuardDesk": piece(guard, (9, 5, 4)),
    "PrisonLockers": piece(lambda: lockers(True), (18, 4, 7.5)),
    "PrisonLocker": piece(lockers, (5, 3, 7.5)),
    "MessTable": piece(mess, (14, 6, 3.2)),
    "MessCounter": piece(counter, (14, 4, 4)),
    "WeightBench": piece(weights, (6, 5, 4.5)),
    "LaundryMachine": piece(washer, (5, 4, 5)),
    "LaundryCart": piece(cart, (5, 4, 4)),
    "Barrier": piece(barrier, (10, 1.5, 6.5)),
    "WarehouseCrates": piece(crates, (5, 5, 6)),
    "VisitBooth": piece(booth, (10, 4, 7)),
    "StoolBolted": piece(stool, (2.5, 2.5, 2.6)),
    "SearchLight": piece(search, (4, 4, 7)),
    "CellLever": piece(lever, (1.8, 1.4, 3.4), "wall"),
    "SirenLight": piece(siren, (1.4, 1.2, 1.4), "wall"),
    "WallCamera": piece(camera, (1.6, 2, 1.4), "wall"),
    "TallyMarks": piece(tallies, (3, .1, 2), "wall"),
    "RulesBoard": piece(rules, (2.4, .12, 3.2), "wall"),
    "HeightChart": piece(chart, (2, .12, 6), "wall"),
}

if __name__ == "__main__":
    run(MODELS)
