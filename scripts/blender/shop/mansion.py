"""Mansion of the outstanding balance. Studs, floor origin, front -Y."""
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


def spindle(x, y, h, r=.32):
    lathe([(.69, 0), (.84, .09), (.78, .19), (.51, .22), (.84, .72), (1, .77), (1, 1)],
          ["brass", "gold", "woodM", "woodD", "gold", "woodM"], (x, y, 0), n=6, scale=(r, r, h))


def jewel(x, y, z, w, h, m="gold"):
    plate([(-w, 0), (0, -h), (w, 0), (0, h)], .084, m, (x, y, z), UPRIGHT, .023, 1)


def sofa(single=False):
    w, h = (4.15, 4.83) if single else (9, 4.27)
    for s in BOTH:
        for t in BOTH:
            spindle(s*(w/2-.63), t*1.49, .68, .39)
    block(0, 0, .59, w-.56, 3.69, .668, "woodD")
    block(0, 0, .78, w-.41, 3.81, .51, "darkred", .124)
    # Polished mahogany border with a scalloped upholstered back.
    width = w-.59
    outline = [(-width/2, .94), (width/2, .94), (width/2, h-.99)]
    outline += [(width*.5*cos(i*pi/12), h-.99+.99*sin(i*pi/12)) for i in range(1, 13)]
    plate(outline, .58, "woodD", (0, 1.98, 0), UPRIGHT, .08, 1)
    with at((0, 0, .08), scale=(.945, 1, .95)):
        plate(outline, .68, "darkred", (0, 1.51, 0), UPRIGHT, .16, 1)
    for j in range(3):
        for i in range(-1 if single else -2, 2 if single else 3):
            x = (i+.5*(j%2))*(.79 if single else 1.29)
            if abs(x) > w/2-.92:
                continue
            z = 2.23+j*(h-2.91)/2-.032*x*x
            for a in (-43, 43):
                label(x, .818, z, .41, .055, "coffee", a)
            disk(x, .803, z, .105, "gold", 8)
            disk(x-.019, .797, z+.021, .044, "noteY", 6)
    for s in BOTH:
        x = s*(w/2-.497)
        block(x, -.104, .82, .876, 3.6, 1.88, "darkred", .229)
        cyl((x, -.168, 2.56), .57, 3.69, "darkred", UPRIGHT, .11, 10)
        disk(x, -2.017, 2.56, .388, "woodD", 12)
        disk(x, -2.024, 2.56, .307, "darkred", 12)
        disk(x, -2.032, 2.56, .104, "gold")
    n = 1 if single else 3
    span = (w-1.84)/n
    for i in range(n):
        block((i-(n-1)/2)*span, -.52, 1.21, span-.021, 2.93, .73, "darkred", .216)
    if single:
        # A folded green throw, over one arm and down into the seat.
        rings = []
        for x, z in ((.347,1.958),(.74,2.01),(.94,2.353),(1.014,2.788),
                     (1.247,3.104),(1.566,3.174),(1.933,3.077),(2.148,2.798)):
            rings.append([(x, y, z+dz) for y, dz in ((.6,0),(-1.239,.024),(-1.46,-.04),
                                                      (-1.46,.071),(-1.239,.123),(.6,.107))])
        loft(rings, "leafC")
        for i in range(5):
            block(.426+i*.122, -1.431, 1.878, .088, .07, .153+i*.046, "brass")
    else:
        with at((-.97, -.93, 1.927)):
            lathe([(0, 0), (.421, .029), (0, .032)], "coffee", n=10)
            sweep([(.38*cos(i*.948)+i*.017, .38*sin(i*.948), i*.064) for i in range(21)], .065, "steel", 4)
        with at((2.21, .219, 2.61), (-17, 13, 9)):
            loft([[(x*u, y, z*v) for u, v in ((-1,-1),(0,-.87),(1,-1),(.89,0),
                                               (1,1),(0,.87),(-1,1),(-.89,0))]
                  for x, y, z in ((.34,-.407,.32),(.81,-.028,.747),(.716,.278,.689))], "leafC", 64)
            for x in (-.79, .79):
                for z in (-.729, .729):
                    ico((x, -.028, z), .114, "gold", 1)


def candle(x, y, z, size=1):
    with at((x, y, z), scale=size):
        lathe([(.17, 0), (.34, .1), (.34, .21), (.22, .21), (.216, .91), (.15, .956), (0, .906)],
              ["brass", "gold", "gold", "cream", "paper", "warmwall"], n=6 if size == .77 else 8)
        sweep([(0, 0, .92), (0, 0, 1.12), (.049, 0, 1.26), (-.022, 0, 1.47)],
              [.047, .134, .089, .008], "g_warm", 6)


def candelabra():
    lathe([(1, 0), (1.08, .14), (1.02, .32), (.57, .45), (.38, .89), (.54, 1.18),
           (.26, 1.49), (.153, 3.66), (.46, 3.92), (.24, 4.23), (.16, 5.13)],
          ["woodD", "brass", "gold", "brass", "gold", "brass", "gold", "brass", "gold", "brass"], n=10)
    candle(0, 0, 5.11)
    for s in BOTH:
        sweep([(0, 0, 3.95), (s*.53, 0, 3.71), (s*.91, 0, 3.81),
               (s*1.03, 0, 4.06), (s*1.03, 0, 4.49)], .112, "gold", 7)
        candle(s*1.03, 0, 4.46)


def dinner():
    for x in (-5.94, 5.94):
        for y in (-2.24, 2.24):
            lathe([(.33,0),(.299,.35),(.203,.424),(.42,2.083),(.43,2.59)],
                  ["brass","woodM","woodD","woodM"], (x,y,0), n=5)
    block(0, 0, 2.09, 13.37, 5.52, .51, "woodD")
    block(0, 0, 2.49, 13.9, 5.91, .13, "brass")
    block(0, 0, 2.603, 14, 6, .33, "woodM", .088)
    block(0, 0, 2.93, 3.62, 6.03, .035, "darkred")
    for s in BOTH:
        block(0, 3.028*s, 1.72, 3.62, .08, 1.252, "darkred")
        block(0, 3.036*s, 1.79, 3.62, .092, .13, "gold")
        for x in (-1.63, 1.63):
            block(x, 0, 2.967, .12, 6.12, .019, "gold")
            block(x, 3.06*s, 1.86, .12, .042, 1.12, "gold")
        x = 3.53*s
        lathe([(.48, 0), (.46, .144), (.17, .32), (.09, .91), (.22, 1.06)],
              ["brass", "gold", "brass", "gold"], (x, 0, 2.92), n=7)
        candle(x, 0, 3.96, .77)
        for x in (-4.911, 4.911):
            lathe([(.941, .003), (.771, .118), (.61, .04), (0, .04)],
                  ["gold", "paper", "cream"], (x, 1.86*s, 2.93), n=8)
            block(x+1.147*s, 1.86*s, 2.935, .103, 1.17, .05, "steel")
    lathe([(0, 2.955), (1.53, 3.05), (1.35, 3.16), (1.12, 3.17), (1.07, 3.61), (0, 3.61)],
          ["steel", "gold", "paper", "ink", "ink"], n=14)
    for x in (-.36, .36):
        ball((x, -1.021, 3.395), (.188, .104, .22), "noteY", n=5)
        ico((x-.021, -1.128, 3.4), (.077, .03, .135), "ink", 1)
    lathe([(0, 0), (1.41, 0), (1.41, .102), (1.26, .165), (1.09, .61), (.67, .89), (.19, 1), (0, 1)],
          ["stoneD", "gold", "chrome", "steel", "steel", "chrome", "brass"], (0, 0, 3.64), (-6, 0, 0), n=10)
    torus((0, .097, 4.79), .183, .068, "gold", UPRIGHT, 8, 4)


def crest(w, y, z):
    # Two S scrolls and a central carved lozenge.
    for s in BOTH:
        with at((0, y, z), scale=(s*w, 1, min(.84, w*.61))):
            sweep([(.02, 0, 0), (.28, 0, .574), (.54, 0, .59), (.71, 0, .33), (.94, 0, .21),
                   (1, 0, .39), (.89, 0, .47)], [.149, .153, .147, .126, .118, .096, .069], "woodM", 5)
    jewel(0, y-.088, z+.266, .183, .361)


def skull():
    block(0, 0, 0, .99, .71, .39, "cream", .101)
    block(0, 0, .23, 1.42, .966, .99, "paper", .217)
    for s in BOTH:
        disk(s*.338, -.491, .702, .199, "ink", 7)
        label(s*.34, -.499, .877, .516, .085, "ink", s*-17)
        label(s*.156, -.361, .129, .052, .226, "woodD")
    print_on([(-.125, .369), (.125, .369), (0, .565)], "coffee", (0, -.493, 0))
    with at((.048, 0, 1.174), (0, 15, 0)):
        lathe([(.531, 0), (.39, .251), (.26, .49), (.055, .906)],
              ["violet", "gold", "violet"], n=8)
        ico((0, 0, .92), .139, "gold", 1)


def case(w, d, h, bays):
    block(0, d/2, .296, w-.41, d, h-.99, "woodD", .105)
    block(0, -.04, .51, w-.74, .096, h-1.37, "coffee")
    for z in (0, h-.87):
        block(0, d*.39, z, w, d+1.46, .51, "woodD", .078)
        block(0, d*.39, z+.38, w-.11, d+1.37, .104, "brass")
    for i in range(bays+1):
        x = (i/bays-.5)*(w-.84)
        block(x, -.4, .44, .467, 1.03, h-1.27, "woodM", 0 if bays > 1 else .056)
        for z in (.43, h-1.21):
            block(x, -.46, z, .69, 1.12, .36, "woodD")
    crest(min(w*.39, 2.69), -.872, h-.491)


def books(big=False):
    w, h, bays = (18, 9, 3) if big else (5, 8.5, 1)
    case(w, 2.55 if big else 1.71, h, bays)
    pitch = (h-1.38)/3
    for j in range(3):
        z = .496+j*pitch
        block(0, -.436, z, w-.65, 1.06, .177, "woodM")
        for i in range(bays):
            x = (i-(bays-1)/2)*(w-.84)/bays
            # Separate linings keep the exporter's visibility rays local to each cubby.
            if big:
                label(x, -.343, z+pitch*.5+.086, (w-.84)/bays-.43, pitch-.165, "coffee")
            room = (w-.84)/bays-.57
            odd = (i+j)%3
            if j == 2 and i == bays//2:
                with at((x+.58, -.61, z+.17), (0, 0, -6), .938):
                    skull()
                room *= .436
                x -= room*.623
            count = max(2, int(room/.991)) if big else max(2, int(room/.566))
            width = room/count
            for k in range(count):
                a = -12 if k == count-1 and odd != 1 else 0
                height = pitch*rnd.uniform(.553, .85)
                xx = x+(k-(count-1)/2)*width
                if odd != 1:
                    # Leave room for the leaning volume's top corner.
                    xx += .084 if a else -.197*k/max(1, count-2)-.054
                with at((xx, -.48, z+.173+(.054*width if a else 0)), (0, a, 0)):
                    m = ("leafC", "darkred", "leatherL", "navy", "woodM", "brass")[(k+2*i+j)%6]
                    bw = width*(.53 if a else (.79 if odd != 1 else .928))
                    block(0, 0, 0, bw, .91, height, m)
                    for v in ((height-.21,) if big else (.16, height-.21)):
                        label(0, -.46, v, .93*bw, .064, "brass" if m != "brass" else "woodD")
                    if not big:
                        label(0, -.463, height*.58, .57*bw, .34, "paper")
                        label(0, -.47, height*.61, .4*bw, .046, "woodD")

def fireplace():
    block(0, .85, 0, 9.42, 1.68, 7.46, "stoneD", .145)
    block(0, 0, 0, 10, 3.5, .53, "stone", .11)
    plate(arch(6.37, 5.81, 3.11, 7), .15, "ink", (0, .04, .51), UPRIGHT, .043, 1)
    for s in BOTH:
        x = s*4.036
        block(x, -.467, .48, 1.33, 1.18, 6.44, "woodD", .13)
        for z in (.48, 5.82):
            block(x, -.52, z, 1.63, 1.57, 1.02, "stone", .1)
            block(x, -.52, z+.85, 1.74, 1.67, .151, "brass")
        block(x, -1.03, 1.49, .63, .18, 4.33, "woodM", .052)
        for i in range(3):
            block(3.053*s, -.48, .53+i*.921, .718, 1.02, .91, "stone", .043)
    with at((0, -.042, 3.242), UPRIGHT):
        for i in range(9):
            sector(2.69 if i != 4 else 2.49, 3.42 if i != 4 else 3.61, i*20+.26, i*20+19.74,
                   .91 if i != 4 else 1.14, "stone" if i != 4 else "steel", b=.047, n=2)
    block(0, .02, 6.817, 9.73, 3.17, .41, "woodM", .086)
    block(0, .02, 7.2, 10, 3.43, .54, "woodD", .092)
    for i in range(7):
        x = (i-3)*.591
        ico((x, -.716, .91), (.561, .477, .386), "g_warm" if i%2 else "orange", 1)
        h = (1.19, 1.79, 1.28, 2.6, 1.86, 1.52, 1.13)[i]
        sweep([(x, -.67, .69), (x+.19, -.67, .67+h*.45), (x-.23, -.65, .67+h)],
              [.21, .489, .015], "orange" if i%2 == 0 else "g_warm", 6)
    for z in (.85, 1.37):
        block(0, -1.35, z, 4.73, .144, .15, "charcoal")
    for x in (-2.21, -1.1, 0, 1.1, 2.21):
        block(x, -1.36, .52, .155, .157, 1.236, "gunmetal")


def clock():
    block(0, .14, 0, 2.94, 2.72, .47, "woodD", .079)
    block(0, .12, .43, 2.62, 2.54, 8.04, "woodD", .122)
    for z in (1.67, 5.86, 8.67):
        block(0, .031, z, 2.98, 2.81, .31, "woodM", .058)
    label(0, -1.158, 3.917, 2.16, 3.9, "coffee")
    label(0, -1.163, 1.017, 1.9, .86, "woodM")
    label(0, -1.168, 1.017, 1.654, .644, "woodD")
    jewel(0, -1.179, 1.017, .17, .231)
    for s in BOTH:
        block(s*1.028, -1.21, 1.929, .136, .18, 3.95, "brass")
        block(s*.644, -1.219, 4.63-.51*s, .11, .121, 1.26+.51*s, "gold")
    with at((0, -1.349, 5.91), (0, -7, 0)):
        block(0, 0, -2.86, .115, .13, 2.89, "gold")
        cyl((0, 0, -2.744), .53, .22, "brass", UPRIGHT, .08, 12)
        cyl((0, -.092, -2.744), .39, .09, "gold", UPRIGHT, .04, 10)
    block(0, 0, 6.15, 2.82, 2.64, 2.59, "woodD", .122)
    with at((0, -1.311, 7.42)):
        lathe([(1.26, 0), (1.23, .153), (1.14, .22), (1.056, .148), (0, .148)],
              ["woodM", "gold", "brass", "cream"], rot=UPRIGHT, n=18)
        for i in range(12):
            with at(rot=(0, i*30, 0)):
                label(0, -.16, .932, .063, .161, "woodD")
        for s in BOTH:
            disk(s*.41, -.165, -.07, .202, "white")
            disk(s*.36, -.173, -.045, .106, "ink")
            label(s*.395, -.186, .198, .916, .142, "ink", -s*25)
            label(s*.131, -.18, -.491, .32, .081, "woodD", s*27)
        disk(0, -.199, 0, .116, "brass")
    crest(1.32, -1.29, 8.94)


def armour():
    block(0, 0, 0, 2.82, 2.36, .415, "woodD", .089)
    block(0, 0, .326, 2.88, 2.43, .186, "brass", .041)
    for s in BOTH:
        x = s*.57
        block(x, -.23, .5, .899, 1.53, .596, "stone", .175)
        lathe([(.418, 1), (.361, 1.83), (.439, 2.01), (.366, 2.21), (.446, 3.22)],
              ["gunmetal", "brass", "steel", "stoneD"], (x, 0, 0), n=7)
        ico((x, -.395, 2.031), (.42, .27, .44), "steel", 1)
        lathe([(.619, 4.42), (.657, 4.59), (.551, 4.96), (.303, 5.171), (0, 5.19)],
              ["brass", "stone", "steel", "stone"], (s*1.028, 0, 0), n=8)
        sweep([(s*1.087, 0, 4.58), (s*1.28, -.32, 3.721), (s*.64, -1.02, 3.69+s*.199),
               (.49, -1.23, 3.62+s*.257)], [.322, .353, .297, .239], "stone", 7)
        ico((.49, -1.23, 3.62+s*.257), (.364, .317, .31), "steel", 1)
    lathe([(1.17, 2.71), (1.17, 2.87), (.94, 3.26), (.94, 3.46), (1.201, 4.41),
           (1.13, 4.87), (.61, 5.095), (.57, 5.346)],
          ["brass", "stoneD", "gold", "stone", "steel", "stoneD", "brass"], n=10, scale=(1,.74,1))
    jewel(0, -.896, 4.46, .32, .419)
    lathe([(.793, 5.182), (.91, 5.38), (.958, 6.28), (.81, 6.64), (.514, 6.891), (0, 6.99)],
          ["brass", "gunmetal", "steel", "stone", "stone"], n=12)
    plate([(-.913, .268), (-.73, -.39), (0, -.671), (.73, -.39), (.913, .268)],
          .481, "brass", (0, -.623, 6.066), UPRIGHT, .06, 1)
    for j in range(5):
        label((j-2)*.272, -1.111, 5.984, .15, .635-.121*abs(j-2), "ink")
    sweep([(0, -.14, 6.84), (0, .09, 7.44), (0, .53, 7.61), (0, 1.184, 7.163)],
          [.156,.237,.265,.047], "darkred", 7)
    # Clasped around a long-handled feather duster.
    sweep([(.04, -1.24, 2.31), (1.057, -1.22, 5.14)], .11, "woodM", 7)
    for j in range(7):
        a = j*2.4
        sweep([(1.03,-1.22,5), (1.21+.292*cos(a),-1.22+.31*sin(a),5.65),
               (1.29+.62*cos(a),-1.22+.61*sin(a),6.044+.232*sin(a))],
              [.077,.204,.061], "violet" if j%2 else "lilac", 5)


def piano():
    rim = [(-4.48,-2.71), (4.48,-2.71), (4.48,-1.42), (4.24,-.69), (3.73,-.16),
           (2.92,.186), (1.16,.431), (.316,.922), (-.27,2.463), (-.87,3.302),
           (-1.75,3.843), (-2.92,3.987), (-3.86,3.64), (-4.36,2.97), (-4.48,2.27)]
    for x, y in ((-3.911,-2.633), (3.911,-2.633), (-2.55,2.828)):
        spindle(x, y, 2.438, .52)
    plate(rim, 1.076, "matt", (0,0,2.33), b=.097, seg=1)
    plate(rim, .079, "gold", (0,0,3.399), b=0)
    with at((0, .153, 3.466), scale=(.93,.88,1)):
        plate(rim, .058, "woodD", b=0)
    for i in range(6):
        block(-3.742+i*.724, -.818, 3.531, .064, 2.52, .034, "brass")
    with at((-4.438, 0, 3.44), (0,-12,0)):
        plate(rim, .21, "leather", (4.438,0,0), b=0)
        plate(rim, .052, "brass", (4.438,0,-.013), b=0)
    sweep([(2.44,-1.88,3.44), (3.63,-1.88,5.177)], .089, "brass", 7)
    block(0,-3.246,2.383,8.92,1.494,.318,"matt",.097)
    for s in BOTH:
        block(s*4.188,-3.285,2.59,.559,1.387,.689,"leather",.099)
    for i in range(21):
        with at(((i-10)*.366,-2.67,2.68), (-33 if i==14 else 0,0,0)):
            block(0,-.609,0,.349,1.2,.188,"cream")
        if i%7 not in (2,6):
            block((i-9.5)*.366,-3.01,2.855,.197,.695,.177,"ink")
    block(0,-1.389,1.051,.57,.36,1.391,"matt")
    for x in (-.36,0,.36):
        block(x,-1.74,.923,.23,1.024,.212,"brass",.044)
    block(0,-1.4,1.03,1.174,.54,.226,"leather")

def bed():
    block(0, 0, .56, 7.79, 9.81, .88, "woodD", .138)
    block(0, 0, 1.23, 7.88, 9.91, .167, "brass")
    block(0, 0, 1.41, 7.53, 9.51, .82, "cream", .24)
    block(0, -1.24, 1.87, 7.68, 7.19, .69, "navy", .208)
    block(0, .99, 2.48, 7.59, 1.12, .19, "violet", .086)
    for s in BOTH:
        block(s*1.59, 3.18, 2.19, 2.93, 1.79, .55, "cream", .245, 5*s)
        for t in BOTH:
            x, y = 3.718*s, 4.681*t
            lathe([(.377, 0), (.253, .63), (.204, 7.52), (.242, 7.97), (.346, 8.21), (0, 8.57)],
                  ["woodD", "woodM", "woodD", "brass", "gold"], (x,y,0), n=6)
            # Tie each fluted curtain tightly around its own post.
            rings = []
            for z, span, d in ((.68,1.39,.19), (3.77,.44,.136), (5.36,1.53,.23), (7.58,2.66,.179)):
                row = [(x+s*(d if j%2 else -.053), y-t*span*j/4, z) for j in range(5)]
                rings.append(row+[(u-s*.166,v,h) for u,v,h in (row[-1],row[0])])
            loft(rings, "darkred")
            block(x, y-t*.22, 3.53, .72, .94, .387, "gold", .069)
        block(s*3.7, 0, 7.4, .44, 9.69, .468, "woodD")
        block(0, 4.647*s, 7.44, 7.64, .43, .461, "woodM")
        for t in BOTH:
            with at((0, s*4.63, 7.71), scale=(t,1,1)):
                plate([(0,0), (3.7,0), (3.7,-1.32), (2.87,-1.16), (1.41,-1.29),
                       (.62,-1.02), (0,-.43)], .28, "darkred", (0,.14,0), UPRIGHT, 0)
    plate(arch(7.14, 4.016, 1.42, 3), .38, "woodD", (0,4.74,.86), UPRIGHT, 0)
    plate(arch(6.6, 3.71, 1.28, 3), .24, "darkred", (0,4.42,.86), UPRIGHT, 0)
    for i in range(5):
        disk((i-2)*1.146, 4.17, 3.721, .127, "gold", 7)


def coffer():
    block(0, 0, .163, 4.84, 3.61, 1.92, "woodD", .146)
    for z in (0, 1.893):
        block(0, 0, z, 5, 3.82, .267, "brass", .067)
    block(0, 0, 2.139, 4.49, 3.29, .044, "coffee")
    block(0, -1.686, 2.101, 4.73, .263, .36, "woodM", .06)
    block(0, -1.72, 2.411, 4.81, .306, .12, "brass", .039)
    for s in BOTH:
        block(2.071*s, 0, .149, .37, 3.79, 1.831, "gold", .049)
        cyl((1.68*s, 1.724, 2.109), .233, .79, "brass", (0,90,0), 0, 8)
        with at((2.35*s, 0, 1.186), (0, 0, s*90)):
            sweep([(-.58,0,0), (-.58,-.3,-.53), (.58,-.3,-.53), (.58,0,0)], .102, "brass", 6)
    with at((0, 1.77, 2.138), (-32,0,0)):
        end = [(0,0), (-3.54,0), (-3.54,.316), (-3.14,.813), (-2.52,1.07), (-1.01,1.07), (-.38,.821), (0,.34)]
        with at((-2.48,0,0), (90,0,90)):
            plate(end, 4.96, "woodM", b=.086, seg=1)
        block(0,-1.77,0,5,3.61,.213,"brass",.052)
        block(0,-1.77,-.036,4.43,3.16,.047,"woodD")
        for s in BOTH:
            with at((s*2.063-.181,0,0), (90,0,90), (1.01,1.031,1)):
                plate(end, .362, "gold", b=.025, seg=1)
        block(0,-3.55,-.21,.69,.24,.61,"gold",.047)
    for i in range(5):
        with at(((i-2)*.783, -.74-.118*(i%2), 2.15), (20+i%2*11, (i-2)*9, i*13-26)):
            block(0, 0, -.17, 1.07, .123, 1.79, "paper" if i%2 else "cream")
            label(0, -.071, 1.321, .798, .137, "darkred")
            for j in range(4):
                label(-.059*(j%2), -.072, 1.073-j*.172, .804-.118*(j%2), .052, "woodD")
    plate([(-.48,0), (0,-.186), (.48,0), (.48,.885), (-.48,.885)], .157, "gold", (0,-1.91,1.254), UPRIGHT, .046, 1)
    disk(0,-2.08,1.793,.161,"ink")
    label(0,-2.081,1.563,.181,.38,"ink")


def wine():
    case(5, 2.73, 7.5, 1)
    # Bottles lie neck out in a diagonal lattice.
    for i in range(4):
        for j in range(3):
            if (i,j) in ((3,2),(1,0),(0,1)):
                continue
            x, z = (j-1)*1.145, 1.098+i*1.391
            with at((x,-.078,z), UPRIGHT):
                lathe([(.451,0), (.426,.68), (.196,.93), (.168,1.26), (.201,1.33), (0,1.33)],
                      ["leafC" if (i+j)%3 else "darkred", "leafC", "leafC", "brass",
                       "darkred" if i%2 else "tan"], n=6)
    for i in range(5):
        z = .581+i*1.391
        block(0, -.55, z, 3.84, 1.084, .129, "woodM")
        if i < 4:
            for s in BOTH:
                box((s*1.172,-.186,z+.739), (.138,.48,1.823), "woodM", 0, (0,s*38,0))
    for i in range(2):
        block((i-.5)*1.143,-.636,.593,.099,.86,5.553,"woodD")
    with at((1.86,-1.08,6.64)):
        for i in range(5):
            a = i*pi/8
            sweep([(0,.15,0), (-2.18*cos(a),0,-2.18*sin(a))], .024, "paper", 3)
        for r in (.73,1.324,1.99):
            sweep([(-cos(i*pi/16)*r*(1-.076*(i%2)),.15*(1-r/2.18),-sin(i*pi/16)*r*(1-.076*(i%2)))
                   for i in range(9)], .021, "paper", 3)


def fern():
    block(0,0,0,1.931,1.931,.351,"woodD",.08)
    block(0,0,.313,1.57,1.57,2.454,"woodM",.103)
    block(0,0,2.696,1.966,1.966,.277,"woodD",.08)
    for a in range(0,360,90):
        with at(rot=(0,0,a)):
            label(0,-.791,1.51,1.134,1.941,"brass")
            label(0,-.797,1.51,.979,1.762,"woodD")
            jewel(0,-.81,1.51,.21,.4)
    lathe([(.741,2.97), (.719,3.141), (.331,3.291), (.344,3.477), (.747,3.644), (.931,4.119),
           (.966,4.288), (.86,4.366), (.788,4.269), (0,4.269)],
          ["gold","brass","gold","brass","gold","brass","gold","brass","soil"], n=10)
    for i in range(12):
        with at(rot=(0,0,i*137.508)):
            length = 1.77-.069*i
            height = .66+i*.089
            rings = []
            for t, spread, lift in ((0,.22,0),(.28,.91,.82),(.42,.58,.954),(.53,1,1),
                                    (.66,.54,.925),(.737,.82,.846),(.92,.52,.52),(1,.024,.126+i*.055)):
                x, w, z = length*t, spread*.307, 4.214+lift*height
                rings.append([(x,0,z+.092),(x,-w,z),(x,0,z-.059),(x,w,z)])
            loft(rings, "leafC" if i%3 else "leafA")


def table():
    for s in BOTH:
        for t in BOTH:
            spindle(s*2.426,t*1.058,1.64,.384)
    block(0,0,1.46,5.51,2.532,.74,"woodD",.096)
    block(0,0,2.152,5.81,2.84,.14,"brass",.044)
    block(0,0,2.262,6,3,.239,"woodM",.075)
    for s in BOTH:
        block(1.306*s,-1.306,1.575,2.447,.16,.521,"woodM",.043)
        sweep([(1.306*s-.289,-1.36,1.891),(1.306*s-.219,-1.591,1.77),
               (1.306*s+.219,-1.591,1.77),(1.306*s+.289,-1.36,1.891)],.068,"gold",6)
    lathe([(1.03,2.478), (.98,2.637), (.76,2.71), (.91,2.842), (.881,2.961), (0,2.92)],
          ["brass","gold","woodD","gold","brass"], n=12)
    ball((0,0,3.79),(1.075,1.075,1.342),"violet",n=14)
    with at((0,-1.025,3.746), (-9,0,0)):
        block(0,0,-.247,1.559,.157,.494,"lilac",.069)
        block(0,-.084,-.189,1.431,.052,.38,"navy",.023)
        for i in range(4):
            label(-.565+i*.216,-.118,0,.173,.247,"white")
    ico((-.438,-.796,4.286),(.158,.096,.186),"lilac",2)
    ico((-.163,-.731,4.514),.071,"snow",1)


def screen():
    # Continuous alternating folds, with overlapping hinge stiles.
    for i in range(4):
        s = (-1)**i
        with at(((i-1.5)*2.426,0,0),(0,0,28*s)):
            plate(arch(2.86,7.35,1.32,5),.28,"woodD",(0,.14,0),UPRIGHT,.058,1)
            plate(arch(2.66,7.18,1.24,6),.074,"gold",(0,-.132,.039),UPRIGHT,0)
            plate(arch(2.41,6.783,1.129,6),.032,"navy",(0,-.201,.236),UPRIGHT,0)
            if i == 1:
                disk(.19,-.245,5.719,.551,"cream",14)
            else:
                for j in range(4):
                    disk(.497*cos(j*4+i),-.245,5.61+.573*sin(j*4+i),.062,"cream",5)
            print_on([(-1.196,.37),(1.196,.37),(1.196,3.4),(.38,4.093),(-.274,3.16),(-1.196,3.81)], "violet", (0,-.253,0))
            print_on([(-1.196,.37),(1.196,.37),(1.196,2.37),(.462,2.17),(-.21,2.94),(-1.196,2.16)], "leatherL", (0,-.259,0))
            for j in range(3):
                x, h = (j-1)*.759, (3.71,4.82,2.99)[(i+j)%3]
                print_on([(x-.409,.38),(x+.409,.38),(x+.23,1.462),(x+.439,1.462),(x,h),
                          (x-.438,1.462),(x-.24,1.462)], "leafC", (0,-.27-.008*j,0))
            for x in (-1.184,1.184):
                block(x,0,0,.334,.481,.521,"brass")
            for z in (1.16,5.37):
                cyl((1.354,0,z),.142,.699,"gold",b=0,n=7)


# Painted surfaces use front-facing palette polygons, including the portrait's
# tunnel and chair. Only the narrow seam around the canvas emits light.
def frame(w, h):
    block(0, -.071, -h/2, w, .142, h, "woodD", .057)
    for s in BOTH:
        block(s*(w/2-.15), -.166, -h/2, .315, .272, h, "gold", .063)
        block(0, -.16, s*(h/2-.162)-.144, w, .294, .3, "brass", .078)
        for t in BOTH:
            x, z = s*(w/2-.178), t*(h/2-.176)
            cyl((x, -.272, z), .278, .219, "gold", UPRIGHT, .034, 9)
            disk(x, -.388, z, .151, "woodM", 9)
            disk(x, -.396, z, .096, "brass", 8)
        jewel(s*(w/2-.144), -.289, .12, .243, .446)
    label(0, -.151, 0, w-.536, h-.534, "gold")
    label(0, -.162, 0, w-.681, h-.681, "navy")


def secret():
    frame(5, 8)
    for s in BOTH:
        block(s*2.089, -.191, -3.614, .081, .053, 7.227, "g_violet")
        block(0, -.191, s*3.572-.038, 4.239, .053, .084, "g_violet")
        with at((0, -.255, 3.852*s), scale=(1,1,s)):
            for side in BOTH:
                with at(scale=(side,1,1)):
                    sweep([(0,0,0),(.337,0,.363),(.672,0,.416),(.936,0,.121),
                           (1.37,0,.056),(1.571,0,.247),(1.366,0,.326)], .114, "gold", 5)
            jewel(0,-.096,.142,.263,.507)
    for i in range(6):
        w = 3.94-i*.47
        print_on(arch(w, 6.69-i*.71, w*.49, 8),
                 ("wall","leatherL","matt","violet","navy","violet")[i], (0,-.18-.005*i,-3.436+i*.363))
    for i in range(3):
        def spiral(k, outer):
            a = k*.229+i*2*pi/3
            r = .042+k*(.067 if outer else .043)
            return (r*cos(a), r*1.331*sin(a))
        print_on([spiral(k, True) for k in range(21)] + [spiral(k, False) for k in range(20,0,-1)],
                 ("lilac","violet","leatherL")[i], (0,-.221-i*.006,.59))
    disk(0,-.241,.59,.168,"lilac")
    # Perspective floorboards lead directly into the painted opening.
    for i in range(7):
        x = (i-3)*.58
        print_on([(x-.29,-3.51),(x+.29,-3.51),(.37*(x+.29),-1.56),(.37*(x-.29),-1.56)],
                 "leatherL" if i%2 else "matt", (0,-.243,0))
    for s in BOTH:
        label(s*.75,-.261,-2.73,.241,.691,"brass",-s*7)
    print_on(arch(1.913,2.328,.762,5),"woodM",(0,-.266,-2.421))
    print_on(arch(1.72,2.212,.713,5),"darkred",(0,-.274,-2.421))
    for i in range(5):
        x, z = (i%3-1)*.51+(i//3)*.251, -.674-(i//3)*.453
        for a in (-41,41):
            label(x,-.28,z,.363,.044,"coffee",a)
        disk(x,-.286,z,.068,"gold",7)
    label(0,-.293,-2.281,2.08,.49,"coffee")
    label(0,-.3,-1.978,1.92,.433,"red")
    for s in BOTH:
        label(s*.968,-.309,-2.009,.408,1.067,"darkred",-s*9)
        disk(s*1.043,-.321,-1.524,.313,"red",12)
        disk(s*1.043,-.331,-1.524,.188,"darkred")
        disk(s*1.043,-.341,-1.524,.092,"brass")
    for x, z, r in ((1.36,1.61,.116),(-1.291,1.978,.119),(.68,2.57,.073),(-1.59,-.521,.085),(1.57,.12,.093)):
        print_on([(-r,0),(0,-r*1.847),(r,0),(0,r*1.847)],"lilac",(x,-.226,z))


def portrait():
    frame(3, 4)
    disk(0,-.179,.587,.922,"leatherL",18)
    print_on([(-1.14,-1.64),(1.14,-1.64),(1.14,-.873),(.873,-.492),(.443,-.324),
              (-.43,-.324),(-.94,-.524),(-1.14,-.878)], "wall", (0,-.193,0))
    print_on([(-.481,-.326),(0,-1.268),(.456,-.326)], "paper", (0,-.201,0))
    label(0,-.209,-.837,.178,.76,"darkred")
    jewel(0,-.213,-.561,.171,.148,"darkred")
    # Transparent-looking blue skin, swept white hair and pince-nez.
    print_on([(-.709,-.292),(-.314,-.421),(.49,-.379),(.74,-.208),(.682,.606),
              (.333,.946),(-.435,.942),(-.681,.679)], "noteB", (0,-.226,0))
    print_on([(-.675,.253),(-.719,.713),(-.94,.923),(-.631,.891),(-.976,1.291),
              (-.583,1.178),(.039,1.441),(.481,1.363),(.729,1.118),(.695,.853),
              (.511,.691),(-.263,.849)][::-1],"chrome",(0,-.241,0))
    for s in BOTH:
        disk(s*.283,-.248,.269,.09,"ink")
        label(s*.288,-.258,.482,.529,.108,"navy",-s*23)
        disk(s*.293,-.266,.082,.227,"gold",12)
        disk(s*.293,-.273,.082,.181,"glazeL",12)
        label(s*.292,-.28,.088,.076,.27,"noteB",29)
        label(s*.089,-.259,-.236,.218,.049,"navy",s*29)
    label(0,-.282,.113,.184,.061,"brass")
    with at((.58,-.312,-1.011),(0,11,0)):
        block(0,0,-.526,.769,.033,1.169,"paper")
        label(0,-.027,.423,.554,.114,"darkred")
        for j in range(5):
            label(0,-.027,.243-j*.139,.53-.143*(j%2),.05,"woodD")
        disk(.336,-.041,-.146,.169,"noteB",9)


def mirror():
    with at(scale=(1,1,1.469)):
        lathe([(0,0),(1.132,0),(1.18,.056),(1.18,.134),(1.12,.185),(1.016,.185),
               (.971,.118),(.917,.154),(.88,.106),(0,.106)],
              ["woodD","woodD","brass","gold","gold","woodM","gold","brass","glazeL"],rot=UPRIGHT,n=22)
        for x, w in ((-.269,.189),(.048,.077)):
            label(x,-.122,.065,w,1.379,"noteB",31)
        for i in range(12):
            a = i*pi/6
            disk(1.072*sin(a),-.191,1.072*cos(a),.066,"woodM",8)
    for s in BOTH:
        jewel(0,-.189,s*1.546,.21,.361)
    for x, z, r in ((.566,.249,.114),(.364,.541,.063),(-.514,-.526,.094)):
        jewel(x,-.139,z,r,r*1.521,"white")


def sconce():
    plate([(-.449,-.314),(0,-.784),(.449,-.314),(.449,.376),(0,.723),(-.449,.376)],
          .181,"woodD",rot=UPRIGHT,b=.061,seg=1)
    cyl((0,-.209,-.11),.352,.196,"brass",UPRIGHT,.049,10)
    for s in BOTH:
        sweep([(0,-.26,-.123),(s*.337,-.569,-.396),(s*.486,-.993,-.312),
               (s*.513,-1.081,-.169),(s*.513,-1.081,.06)],.091,"gold",6)
        candle(s*.513,-1.081,.047,.83 if s<0 else 1.079)
    jewel(0,-.262,.396,.129,.213)


def antlers():
    shield = [(-.873,.711),(-.813,-.234),(-.621,-.591),(0,-1.042),
              (.621,-.591),(.813,-.234),(.873,.711),(.42,.676),(0,.908),(-.42,.676)]
    for a, y, m in ((1,0,"woodD"),(.861,-.19,"brass"),(.766,-.231,"woodM")):
        plate([(a*x,a*z) for x,z in shield],.22 if a==1 else .062,m,(0,y,0),UPRIGHT,.024,1)
    for s in BOTH:
        with at(scale=(s,1,1)):
            sweep([(.194,-.241,-.179),(.372,-.624,-.076),(.982,-.853,.253),
                   (1.39,-.926,.76),(1.46,-.89,1.178)],[.21,.161,.13,.082,.018],"tan",7)
            sweep([(.726,-.768,.106),(.699,-.735,.656),(.84,-.642,1.017)], [.115,.087,.018],"cream",6)
            sweep([(1.259,-.909,.617),(1.674,-.941,.811),(1.837,-.836,1.096)],[.081,.063,.016],"cream",6)
    with at((1.171,-1.037,.562),(15,0,-21)):
        lathe([(0,-.076),(.876,-.076),(.896,.042),(.559,.064),(.569,.28),(.661,.964),
               (.61,1.021),(0,1.021)],["wall","leather","leatherL","darkred","leather","leatherL","matt"],n=12)
        jewel(0,-.572,.162,.114,.102)


def tapestry():
    cyl((0,-.083,2.918),.082,4.78,"brass",(0,90,0),.024,10)
    for s in BOTH:
        ico((s*2.391,-.089,2.918),(.138,.1,.186),"gold",2)
        block(s*1.739,-.088,2.49,.326,.119,.462,"brass",.039)
    plate([(-2.143,2.639),(-2.143,-2.19),(0,-3.02),(2.143,-2.19),(2.143,2.639)],
          .062,"darkred",(0,-.061,0),UPRIGHT,.018,1)
    for s in BOTH:
        label(s*1.949,-.131,.31,.099,4.332,"brass")
        label(s*.948,-.134,-2.289,2.129,.105,"gold",-s*21)
        for z in (-1.471,1.991):
            jewel(s*1.579,-.136,z,.129,.289)
    label(0,-.13,2.422,3.94,.109,"gold")
    disk(0,-.137,.327,1.341,"crust",20)
    print_on([(-1.764,-1.738),(0,-2.398),(1.764,-1.738),(1.23,-1.063),
              (.37,-.89),(-.45,-.859),(-1.59,-1.19)],"wall",(0,-.142,0))
    for i in range(5):
        x, h = (i-2)*.493, (.08,.873,1.484,.51,-.01)[i]
        label(x,-.15,(h-1.362)/2,.511,h+1.362,"navy")
        print_on([(-.369,0),(.369,0),(0,.663)],"wall",(x,-.156,h))
        for j in range(2):
            label(x,-.165,h-.23-j*.467,.161,.239,"gold")
    print_on(arch(.481,.847,.231), "ink",(0,-.174,-1.561))


MODELS = {
    "VelvetSofa": piece(sofa, (9, 4, 4.2)),
    "Armchair": piece(lambda: sofa(True), (4, 4, 4.8)),
    "LongTable": piece(dinner, (14, 6, 3.4)),
    "GreatBookcase": piece(lambda: books(True), (18, 4, 9)),
    "Bookcase": piece(books, (5, 3, 8.5)),
    "Fireplace": piece(fireplace, (10, 3.5, 8)),
    "Grandfather": piece(clock, (3, 3, 9.5)),
    "Armour": piece(armour, (3, 3, 7.5)),
    "PianoGrand": piece(piano, (9, 8, 5)),
    "FourPoster": piece(bed, (8, 10, 8.5)),
    "Coffer": piece(coffer, (5, 4, 4)),
    "WineRack": piece(wine, (5, 4, 7.5)),
    "FernStand": piece(fern, (3, 3, 5.5)),
    "CandleStand": piece(candelabra, (2.5, 2.5, 6.5)),
    "SideTable": piece(table, (6, 3, 3.6)),
    "FoldingScreen": piece(screen, (10, 1.5, 7.5)),
    "SecretPainting": piece(secret, (5, .5, 8), "wall"),
    "Portrait": piece(portrait, (3, .3, 4), "wall"),
    "OvalMirror": piece(mirror, (2.4, .25, 3.4), "wall"),
    "WallCandle": piece(sconce, (1.4, 1.4, 2.2), "wall"),
    "Antlers": piece(antlers, (3.4, 1.8, 2.4), "wall"),
    "Tapestry": piece(tapestry, (5, .15, 6), "wall"),
}

def panel_shading(make):
    # With these close layers the default AO repeatedly subdivides broad,
    # flat panels at the seam. Use contact shading only on those four models.
    def build():
        return dict(make(), reach=.018)
    return build


for name in ("GreatBookcase", "FourPoster", "VelvetSofa", "LongTable"):
    MODELS[name] = panel_shading(MODELS[name])


if __name__ == "__main__":
    run(MODELS)
