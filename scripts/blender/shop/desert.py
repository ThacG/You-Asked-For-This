"""Desert contracts. Build with make.sh build ../shop/desert.py."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from nature import *


alloy, paint = "steel:metal", "cream:paint"
glass, tyre = "glaze:ceramic", "rubber:rubber"


def wing(broken=True):
    rows = []
    for x, y, w, z in ((0, 0, 5, 0), (9, .3, 4.8, .3), (25, 1, 3, 1.4), (29, 1.2, 2, 1.8), (30, 1.2, .8, 2)):
        rows.append([(x, y+a*w, z+b*w) for a, b in ((-1, 0), (-.88, .14), (-.36, .21), (.42, .13), (1, .01), (.94, -.04), (-.6, -.1), (-.95, -.07))])
    loft(rows, alloy, 34)
    for i in range(5):
        plank(4+i*5, 3.95-i*.21, .48+i*.32, 4.9, 1.48, .22, paint, rot=(-5, -3, -3))
    for x in (21, 23):
        plank(x, 1, 1.86+(x-21)*.05, .85, 6, .12, "brick:paint", rot=(0, -3, 0))
    with at((10, -4.23, .28), (90, 0, 0)):
        lathe([(0, -6), (1.7, -3), (2, 1), (2, 3), (1.8, 3.45), (1.44, 3.45), (1.4, 3.1), (0, 3.1)],
              [alloy, alloy, rust, rust, paint, iron, tyre], n=16)
        for a in range(0, 360, 30):
            with at(rot=(0, 0, a)):
                plank(1, 0, 3.2, .95, .21, .3, iron)
        for a in (12, 132, 252):
            with at(rot=(0, 0, a)):
                length = 2.2 if broken else 5.3
                loft([[(x, y*w, z+t*.11) for y, t in ((-1, 0), (0, 1), (1, 0), (0, -1))]
                      for x, w, z in ((0, .13, 3.75), (1.8, .46, 3.8), (length, .24, 3.24 if broken else 3.85))], iron)
                if not broken:
                    plank(length-.24, 0, 3.86, .44, .51, .24, "yellow:paint")
        lathe([(.65, 3.1), (.77, 3.9), (.44, 4.65), (0, 4.86)], rust, n=12)
    if broken:
        for i in range(8):
            sweep([(1, i-4, 0), (-u(.3, 2), i-4, u(-.5, .8))], .15, iron, 4)


def plane():
    # Rear cargo bay is cut out of the port skin.
    stations = [(-22, .5, 6.63), (-21, 2.9, 6.41), (-18, 4.4, 6), (-15, 5, 6.6),
                (-10, 5.2, 6.5), (0, 5.1, 5.1), (6, 4.7, 5.8), (13, 3.6, 7), (19, 2, 8.2), (24, .45, 9)]
    def point(i, j, inset=0):
        y, r, z = stations[i]
        return ((r-inset)*cos(j*pi/8), y, z+(r-inset)*sin(j*pi/8))
    for j in range(16):
        for start, end in ([(0, 6), (7, 9)] if 6 <= j < 10 else [(0, 9)]):
            loft([[point(i, j), point(i, j+1), point(i, j+1, .16), point(i, j, .16)]
                  for i in range(start, end+1)], rust if j in (0, 7) else paint if j < 8 else alloy, 38)
    for i in (0, 9):
        y, r, z = stations[i]
        cyl((0, y, z), r, .25, iron, (90, 0, 0), 0, 16)
    for j in range(1, 7):
        loft([[point(i, j+.045, -.06), point(i, j+.955, -.06), point(i, j+.955, .18), point(i, j+.045, .18)]
              for i in (2, 3)], glass)
    for s in sides2:
        for y in (-10, -7, -4, -1, 2, 4.6):
            cyl((s*(5.04-max(0, y)*.08), y, 7.55-y*.09), .59, .35, glass, (0, 90, 0), 0, 10)
        with at((0, 20, 9), scale=(s, 1, 1)):
            plate([(0, -3), (9, -.3), (10, 2), (0, 2.7)], .48, alloy, b=.1, seg=1)
    with at((0, 0, 0), (90, 0, 90)):
        plate([(14, 8), (20, 22), (23, 23), (24, 22), (23, 9)], .75, rust, b=.18, seg=1)
        plank(21.5, 18, .4, 4.25, 1.4, .9, paint)
    with at((2, -5, 5.55), (0, 3, 0), (.83, 1, 1)):
        wing(False)
    with at((-5.6, -4, 5), (0, -15, 0)):
        plank(0, 0, 0, 4, 9, 1.2, alloy, .15)
        for i in range(7):
            plank(-2, i*1.3-4, .1, u(1, 4), .19, .38, iron, rot=(0, u(-16, 20), 0))
    plank(-.4, 9.5, 3.2, 6.3, 8, .28, iron)
    plank(-5.9, 9.5, 1.48, 7, 6.8, .28, iron, rot=(0, -29, 0))
    for x, y, z, a in ((-1, 8, 3.3, 8), (-4, 10, 2.6, 20), (-7, 9, 1, -9), (-10, 11, -.3, 24), (-11, 6, -.4, -18)):
        crate(x, y, z, 2.6, a)
    stone(0, -11, -.86, 20, 23, 4.35, "crust:sand", 16, 1, .23)


def cactus(small=False):
    def arm(path, r):
        end = Vector(path[-1])
        pts = path+[end+Vector((0, 0, r*.56)), end+Vector((0, 0, r*.99))]
        sweep(pts, [r*u(.94, 1.04) for p in path]+[r*.76, r*.29], "moss:leaf", section=[
            (x*(1-.16*(i % 2)), y*(1-.16*(i % 2))) for i, (x, y) in enumerate(ring(24))], angle=15)
    arm([(0, 0, -.4), (.1, 0, 4), (-.16, 0, 10), (.16, .1, 14), (.22, .12, 16.4)], .79)
    for s, z, top in ((1, 6, 12), (-1, 8, 14)):
        if small and s < 0:
            continue
        arm([(0, 0, z), (s*1.35, .3*s, z+.3), (s*1.95, .65*s, z+1.2), (s*2.26, .57*s, top+.31*s)], .54)
    if not small:
        arm([(0, 0, 4), (.5, -1.2, 4.6), (.62, -2, 5.6), (.56, -2, 8)], .43)
    grass(-.67, .1, -.2, 1.56)


def flower(x, y, z):
    for a, b in ring(6):
        ico((x+.13*a, y+.13*b, z), (.11, .11, .16), "tomato:leaf", 1)
    ico((x, y, z+.06), .14, "yellow:leaf", 1)


def barrels():
    for x, y, r in ((-.52, .24, .96), (.66, -.45, .62), (.85, .75, .57)):
        with at((x, y, -.4), scale=r):
            loft([[(a*w*(1-i%2*.18), b*w*(1-i%2*.18), z) for i, (a, b) in enumerate(ring(32))]
                  for z, w in ((0, .63), (.9, 1), (1.85, .94), (2.38, .6), (2.52, .25))], "moss:leaf")
            flower(.12, 0, 2.59)
            flower(-.34, .15, 2.53)


def pear():
    for s in sides2:
        for x, y, z, a in ((.42, 0, .7, 15), (1, .25, 2, 30), (1.2, .3, 3.46, -12), (1.94, .1, 2.87, 46), (.45, -.68, 1.7, -20)):
            ico((s*x, s*y, z), (.65, .27, 1.13), "moss:leaf" if z < 2 else "rot:leaf", 2, .06, rot=(y*38, s*a, s*17))
        for x, z in ((1, 4.5), (2.66, 3.61), (1.37, 4.35)):
            ico((x*s, s*.18, z), (.17, .22, .33), "brick:leaf", 1)
    flower(1, .19, 4.83)


def dead():
    trunk([(0, 0, -.5), (.46, .1, 3), (-.5, .3, 6), (.5, 0, 8), (.3, .1, 11), (1.5, .45, 13)], [1.2, .79, .62, .46, .25, .08], dark)
    for i, (a, z) in enumerate(((24, 3), (153, 5.7), (255, 7.8), (78, 8.1), (200, 10.7))):
        with at((-.45 if i == 1 else .36, .15, z), (0, 0, a), 1-i*.11):
            trunk([(0, 0, 0), (1.3, .4, 1.75), (3.6, 0, 2.2), (4, .2, 4), (5.24, .7, 4.72)], [.5, .35, .23, .12, .03], dark)
            for s in sides2:
                trunk([(3.6, 0, 2.2), (4.7, s, 2.7), (5, 1.4*s, u(2.5, 4))], [.19, .1, .02], dark, 5)
            trunk([(-.35, 0, -z/(1-i*.11)+1.3), (1, 0, -z/(1-i*.11)+.3), (2.4, .4, -z/(1-i*.11)-.2)], [.4, .32, .08], dark)


def tumble():
    for i in range(26):
        with at((0, 0, 1.2), (u(-80, 80), u(-78, 78), i*137)):
            pts = [(r*cos(a), r*sin(a), u(-.47, .47)) for a, r in [(k*.63, u(.85, 1.45)) for k in range(8)]]
            sweep([(0, 0, 0)]+pts, [.052]+[.046-.005*i for i in range(8)], rnd.choice((pale, wood, "crust:straw")), 3)
            sweep([pts[3], (-.87, 1.21, .5), (-1.24, .42, .72)], [.04, .03, .01], pale, 3)


def rocks(kind):
    if kind == 3:
        for s in sides2:
            for i, w in enumerate((8, 6, 5, 6.5, 9)):
                stone(s*(9.3-.16*i), .2*s, i*3-.5, w, 7-i*.42, 3.55, (clay, ochre, clay)[i%3], 9)
        for z, w, h in ((11.68, 17, 4.6), (14.9, 21, 2.5)):
            stone(0, 0, z, w, 5, h, clay, 12, .42)
        return
    profiles = [[(9, 5.3), (4.5, 1.1)], [(14, 2), (11, 1.4), (13, 3), (10, 2.4)],
                [(8, 3), (6, 4), (5, 2), (4, 4), (3, 3), (7, 4.4)]]
    z = -.4
    for i, (w, h) in enumerate(profiles[kind]):
        stone(u(-.4, .4), .1, z, w, w*.8, h+.42, (clay, ochre, clay)[i%3], 14)
        z += h
    for i in range(12):
        stone(u(-3.5, 3.5), u(-3.25, -2.22), -.4, u(1, 3), 2, u(.8, 2), clay, 9)


def ribs():
    for i in range(7):
        x = i*2.3-7
        z = 7+2*sin(i*.51)
        stone(x, 0, z, 2.45, 1.7, 1.6, bone, 7)
        sweep([(x, 0, z+1), (x+.4, 0, z+2.4)], [.43, .09], bone, 5)
        for s in sides2:
            pts = [(x, 0, z+.6), (x-.3, 3*s, z), (x-.5, s*5, z*.71), (x, s*5.45, z*.31), (x+.5, s*4.2, -.45)]
            sweep(pts[:-1] if (i+s)%5 == 0 else pts, [.54, .52, .41, .31, .15], bone, 6)


def face():
    stone(0, .6, -.4, 10, 9, 13.3, ochre, 16, .47, .08)
    for s in sides2:
        stone(s*2.12, -3.36, 7.3, 4.7, 2, 1.45, ochre)
        stone(s*2, -3.53, 6.41, 2.5, 1, .67, "tan:stone", 8)
        stone(s*4.94, -.15, 4.4, 1.55, 2.4, 3.8, ochre)
        stone(s*2.69, -3.09, 3.68, 2.62, 1.28, 2.31, ochre)
    loft([[(x*w, y, z) for x, y in ((-1, -3), (-.8, f), (.8, f), (1, -3))]
          for z, w, f in ((4.35, 1.19, -5.45), (5, 1.09, -6), (8.61, .62, -4.2))], ochre)
    for z in (2.4, 3):
        stone(0, -3.84, z, 4, 1.61, .61, ochre)
    stone(0, -4.08, -.53, 2.9, 2.16, 2.31, clay)


def column(low=False):
    with at((0, 0, 2 if low else 0), (86 if low else 0, 0, 0)):
        for i in range(3 if low else 5):
            loft([[(a*r*(1-.124*(j%2)), b*r*(1-.124*(j%2)), 2.58*i+z+u(-.08, .08)+(.85*a if low and i == 2 and z > 2 else 0))
                  for j, (a, b) in enumerate(ring(28))] for z, r in ((0, 1.66), (.18, 1.84), (2.48, 1.8), (2.62, 1.62))], ochre)
        stone(0, 0, -.6, 5, 5, 1, "tan:stone", 8, .3)
        if not low:
            lathe([(1.7, 12.7), (2, 13), (1.82, 13.36), (2.4, 14.5)], ochre, n=16)
            stone(0, 0, 14.3, 5, 5, 1, ochre, 8, .32)


def ruin():
    for j, n in enumerate((5, 5, 4, 3, 2)):
        for i in range(n):
            stone(-6+3*i+.68*(j%2), u(-.23, .23), -.4+j*1.8, 3.16, 3, 1.94, rnd.choice((ochre, "tan:stone")), 8, .31, .089)
    for i in range(4):
        stone(i+2, -1.35, -.4, 2, 1.5, 1.4, ochre, 7)


def well():
    for j in range(3):
        for i in range(10):
            sector(2, 3.12 if j == 2 else 3, i*36+18*j, i*36+18*j+35, 1.19, rnd.choice((ochre, "tan:stone")), j*1.18-.36, 0, 2)
    for s in sides2:
        plank(s*2.68, 0, 5, .46, .5, 8, dark, .05)
    plank(0, 0, 8.75, 6.84, .64, .56, wood, .04)
    sweep([(-3.5, 0, 6.7), (3.45, 0, 6.7)], .29, wood, 10)
    sweep([(3.45, 0, 6.7), (3.45, -.5, 5.8), (4, -.5, 5.8)], .12, iron, 6)
    sweep([(i*.015-.53, .34*cos(i*.54), 6.7+.34*sin(i*.54)) for i in range(72)], .087, rope, 4)
    sweep([(.53, 0, 6.6), (.53, 0, 3.36)], .07, rope, 5)
    lathe([(0, 3.3), (.55, 3.3), (.7, 4.48), (.61, 4.48), (.47, 3.43), (0, 3.43)], alloy, (.53, 0, 0), n=10)


def pot(x, y, z, r, h, m, n=12):
    with at((x, y, z), scale=(r, r, h)):
        lathe([(.49, 0), (.76, .12), (1, .52), (.92, .73), (.52, .87), (.49, .94), (.61, .96), (.61, 1), (.4, 1), (.4, .85), (.78, .63), (0, .18)], m, n=n)
        for s in sides2:
            sweep([(s*.47, 0, .91), (s*.98, 0, .91), (s*1.1, 0, .76), (s*.95, 0, .59)], .075, m, 5)


def pots():
    for x, y, r, h in ((-1.6, .62, 1.2, 4.4), (1.4, .4, 1.1, 3.4), (-.4, -1.57, .91, 2.35), (1.72, -1.5, .69, 1.81)):
        pot(x, y, -.4, r, h, rnd.choice(("brick:ceramic", "copper:ceramic")))


def stall():
    for x in (-5.55, 5.55):
        for s in sides2:
            plank(x, s*3, 4, .27, .27, 9.12+s, dark)
        sweep([(x, -3, 7.6), (x, 3, 9)], .15, wood, 5)
    with at((0, 3, 9)):
        awning(12, 6.3, 1.61)
    for i in range(12):
        plank(i-5.5, -2, 1, .97, .16, u(3.5, 3.66), wood if i%3 else pale)
    plank(0, -.6, 2.88, 12, 3.28, .22, dark)
    for i, m in enumerate(("tomato:food", "crust:food", "brick:food", "yellow:food")):
        x = -4.6+2.29*i
        lathe([(.62, 2.96), (1.09, 3.61), (.98, 3.69), (.87, 3.45)], "tan:ceramic", (x, -.72, 0), n=10)
        ico((x, -.72, 3.49), (.95, .95, .81), m, 2, .12, seed=i)
    pot(4.44, -.44, 3, .86, 2.12, "brick:ceramic", 9)


def rugs():
    for j, n in enumerate((3, 2, 1)):
        for i in range(n):
            with at((0, (i-(n-1)/2)*1.37, .36+j*1.19), (0, 90, u(-7, 7))):
                m = (stripe, canvas, "glaze:cloth")[(i+j)%3]
                lathe([(.16, -3.4), (.65, -3.4), (.71, 0), (.65, 3.4), (.16, 3.4), (.16, -3.4)], m, n=10)
                for s in sides2:
                    lathe([(.68, 2.3*s), (.68, 2.58*s)], rope, n=10)


def cart():
    for i in range(6):
        plank(1, i*.78-1.95, 2.45, u(8, 8.2), .75, .26, pale)
    for s in sides2:
        plank(-1, s*1.7, 2.11, 13, .28, .35, dark)
        for i in range(4):
            plank(1, s*2.23, 2.94+i*.74, u(7.84, 8.37), .19, .66, wood if i%2 else pale)
        for x in (-2.67, 4.68):
            plank(x, s*2.36, 3.96, .26, .23, 3.95, dark)
        with at((1, s*2.87, 1.88), (90, 0, 0)):
            lathe([(1.85, -.21), (2.15, -.21), (2.15, .21), (1.85, .21), (1.85, -.21)], [wood, iron, wood, wood], n=18)
            for a in range(0, 180, 30):
                plank(0, 0, 0, 3.82, .14, .22, pale, rot=(0, 0, a))
            cyl((0, 0, 0), .38, 1.05, dark, b=0, n=9)
    for i in range(4):
        plank(5, 0, 2.94+i*.74, .21, 4.5, .69, wood)
    sweep([(1, -3, 1.9), (1, 3, 1.9)], .26, iron, 7)


def tent():
    for s in sides2:
        for x in (-6, 0, 6):
            plank(x, 5*s, 3.9 if not x else 2.4, .23, .24, 10 if not x else 6, dark)
        for i in range(9):
            def row(y):
                sag = sin(pi*(y+5)/10)
                line = [(0, 8.9-sag*.8), (3, 6.31-sag), (6, 5.4-sag*.5), (6.37, 3.24-sag), (7, -.35)]
                return [(s*x, y, z) for x, z in line]+[(s*(x-.09), y, z-.1) for x, z in reversed(line)]
            loft([row(-5+j*10/9) for j in (i, i+1)], stripe if i in (1, 7) else "tan:canvas")
        for y in (-5, 5):
            sweep([(s*6, y, 5.4), (s*8, y*1.26, 0)], .055, rope, 4)
    plank(0, 0, 8.73, .3, 10.6, .26, dark)
    plank(0, 0, .04, 9, 7, .11, stripe, rot=(0, 0, 5))


def office():
    plank(0, -.7, 2, 8.5, 3.6, .28, dark, .08)
    for s in sides2:
        plank(2.9*s, -.7, .68, 2, 3.3, 2.44, wood, .06)
        for i in range(3):
            y = -2.41-(.48 if i == 2 and s > 0 else 0)
            plank(2.9*s, y+.34, .1+i*.68, 1.84, .84, .61, pale, .04)
            plank(2.9*s, y-.12, .16+i*.68, .64, .13, .1, iron)
    with at((-.9, 2, 0), (0, 0, -31)):
        plank(0, 0, 1, 2.5, 2.3, .48, "coffee:leather", .21)
        plank(0, 1, 2.6, 2.5, .51, 3.6, "coffee:leather", .23, (-9, 0, 0))
        cyl((0, 0, .2), .25, 1.6, iron, b=0, n=8)
    lathe([(.46, 2.1), (.62, 3), (.7, 3), (.7, 3.18), (0, 3.18)], "brick:ceramic", (3, -.52, 0), n=11)
    for i in range(8):
        with at((3, -.52, 3.16), (0, 0, i*137)):
            blade([(0, 0, 0), (.28, 0, u(.81, 1.38)), (.88, 0, u(.36, .89)), (1, 0, .07)], [.05, .14, .13, .01], "woodM:leaf")
    stone(-2, -2, -.45, 7, 4, 1.67, "crust:sand")


def cooler():
    m = "cream:plastic"
    plank(0, .18, 1.38, 2.23, 1.66, 3.6, m, .11)
    for z, h in ((.44, 1.71), (3.12, .66)):
        plank(0, 0, z, 2.29, 2.31, h, m, .09)
    plank(0, -.68, 1.49, 1.8, 1, .22, iron, .07)
    for s in sides2:
        sweep([(s*.41, -.65, 2.7), (s*.41, -.99, 2.65), (s*.41, -.99, 2.34)], .119, "brick:plastic" if s < 0 else "blue:plastic", 7)
        plank(s*.41, -1.09, 2.74, .22, .47, .1, iron)
    lathe([(.36, 3.4), (.39, 3.7), (.91, 4), (.98, 4.2), (.92, 4.27), (.94, 5.14), (.99, 5.22), (.92, 5.45), (0, 5.45)], "glazeL:plastic", n=16)
    stone(-.25, -.69, -.45, 3, 2.15, 1.07, "crust:sand")


def drums():
    for x, y, m in ((-1.44, .39, rust), (1.33, -.4, "glaze:paint")):
        with at((x, y, -.4), (3, x*2, 0)):
            loft([[(a*(r-.41*(i == 9 and z == 2.4)), b*r, z) for i, (a, b) in enumerate(ring(16))]
                  for z, r in ((0, 1.3), (1.4, 1.3), (2.4, 1.3), (3.1, 1.3), (4.47, 1.3))], m, 42)
            for z in (.26, 1.4, 3.1, 4.45):
                lathe([(1.29, z-.12), (1.38, z-.04), (1.38, z+.04), (1.29, z+.12)], rust if z > 4 else m, n=16)
            cyl((.78, 0, 4.49), .21, .13, iron, b=0, n=8)


def cans():
    for s in sides2:
        with at((s*.79, s*.33, 0), (0, 0, 17*s)):
            m = "moss:paint" if s > 0 else rust
            plank(0, 0, .7, 1.5, .72, 2.2, m, .14)
            for y in (-.36, .36):
                for a in (-48, 48):
                    plank(0, y, .79, 1.53, .09, .09, m, .03, (0, a, 0))
            for y in (-.18, .18):
                sweep([(-.18, y, 1.75), (-.04, y, 2.12), (.57, y, 2.12), (.66, y, 1.71)], .084, m, 6)
            cyl((-.51, 0, 1.84), .21, .21, iron, (0, -18, 0), 0, 9)


def pole():
    with at(rot=(0, -6, 0)):
        trunk([(0, 0, -.4), (.14, .06, 5), (0, 0, 16), (.13, 0, 22)], [.53, .43, .36, .31], dark, 10)
        for z in (18.61, 20.55):
            plank(0, -.36, z, 6.33, .46, .41, wood, .04)
            for s in sides2:
                sweep([(0, -.36, z-1.48), (s*2, -.36, z)], .085, iron, 5)
                for x in (1.54, 2.82):
                    lathe([(.09, 0), (.1, .49), (.28, .49), (.19, .67), (.23, .78), (.16, .94), (0, .94)], "glaze:ceramic", (s*x, -.36, z), n=7)
        sweep([(2.82, -.4, 21.37), (3.42, -.64, 20), (3, -.89, 15), (1.87, -.78, 11), (2.51, -.8, 9.35)], .055, tyre, 5)


def skull():
    plank(0, .4, 2, .55, .56, 5, dark, .05)
    plank(0, -.04, 1.83, 3, .24, .88, pale, .05, (0, -9, 0))
    for x in (-.2, .2):
        cyl((x, -.18, 1.85), .07, .08, rust, (90, 0, 0), 0, 6)
    loft([[(x*w, y*d-.43, z) for x, y in ring(10)] for z, w, d in ((2.53, .21, .27), (3.54, .36, .39), (4.24, .77, .51), (4.74, .61, .37), (4.9, .28, .3))], bone)
    for s in sides2:
        sweep([(s*.48, -.36, 4.5), (s*1.14, -.26, 4.52), (s*1.57, -.14, 4.8), (s*1.91, -.05, 5.59)], [.28, .21, .14, .016], bone, 9)
        ico((s*.42, -.81, 4.08), (.19, .091, .24), "soil:stone", 2)
        ico((s*.1, -.69, 2.94), (.067, .07, .27), "soil:stone", 1)


def jeep():
    plank(0, 0, .67, 5.6, 12, 1.59, rust, .08)
    plank(0, -3.94, 2.46, 4.13, 4.5, 2.28, "woodD:rust", .17)
    plank(0, -6.22, 1.17, 6.93, .48, .48, iron, .06, (0, 3, 0))
    for i in range(7):
        plank((i-3)*.37, -6.21, 2.49, .19, .1, 1.51, tyre, .04)
    for s in sides2:
        cyl((s*1.64, -6.23, 2.81), .39, .22, alloy, (90, 0, 0), 0, 12)
        plank(s*2.66, -4.1, 2.36, 1.4, 4.49, .25, rust, .05)
        plank(s*2.61, 3.9, 2.15, .29, 4.11, 1.77, "moss:paint", .09)
        plank(s*1.31, .84, 1.92, 1.85, 2, .49, "tan:canvas", .17)
        plank(s*1.31, 1.68, 2.69, 1.85, .42, 2.09, "tan:canvas", .16, (-11, 0, 0))
        sweep([(s*2.18, 2.36, 2), (s*2.18, 2.36, 5.8), (s*2.18, 5.22, 2)], .13, iron, 6)
    plank(0, 5.86, 2.21, 5.28, .32, 1.63, rust)
    plank(0, 2.36, 5.8, 4.54, .26, .26, iron)
    with at((0, -1.88, 3.46), (-13, 0, 0)):
        for x in (-2.3, 0, 2.3):
            plank(x, 0, 1.27, .14, .19, 2.72, rust)
        for z in (0, 2.52):
            plank(0, 0, z, 4.7, .21, .19, rust)
        plank(-1.15, 0, 1.26, 2.18, .08, 2.4, glass)
    for y in (-4.11, 4):
        torus((2.93, y, .54), 1.13, .49, tyre, (0, 90, 0), 12, 5)
        cyl((3, y, .54), .84, .83, rust, (0, 90, 0), 0, 12)
        cyl((-2.88, y, .54), .48, .51, iron, (0, 90, 0), 0, 9)
    stone(-2, -1.4, -.45, 5, 9, 2.09, "crust:sand")


def dig():
    for i, (x, y) in enumerate(ring(7)):
        stone(1.34*x, 1.34*y, -.4, 2.42, 2.35, u(.9, 1.96), "crust:sand", 11, 1)
    with at((.82, -.62, .49), (17, 24, 0)):
        plate([(0, 0), (.59, .51), (.66, 1.4), (-.66, 1.4), (-.59, .51)], .12, iron, rot=(90, 0, 0), b=.05, seg=1)
        sweep([(0, 0, 1.1), (0, 0, 4.1)], .126, pale, 8)
        sweep([(0, 0, 4), (-.42, 0, 4.63), (.42, 0, 4.63), (0, 0, 4)], .105, rust, 6)


def chest(opened):
    for i in range(4):
        for s in sides2:
            plank(0, s*1.34, -.12+i*.59, 4.36, .21, .58, wood if i%2 else dark)
            plank(2.06*s, 0, -.12+i*.59, .21, 2.53, .56, wood)
    for x in (-1.71, 1.71):
        for s in sides2:
            plank(x, s*1.46, .79, .28, .12, 2.42, iron)
    with at((0, 1.45, 1.97), (-102 if opened else 0, 0, 0)):
        with at((0, -1.45, 0), (0, 90, 0)):
            for i in range(9):
                sector(1.27, 1.47, 90+i*20, 109.8+i*20, 4.38, wood if i%2 else dark, -2.19, 0, 1)
            for s in sides2:
                sector(.001, 1.45, 90, 270, .14, wood, s*2.1-.07, 0, 12)
                sector(1.46, 1.53, 90, 270, .28, iron, s*1.71-.14, 0, 12)
    plank(0, -1.5, 1.76, .87, .19, .92, "brass:metal", .07)
    cyl((0, -1.64, 1.78), .11, .13, tyre, (90, 0, 0), 0, 8)
    if opened:
        ico((0, 0, 1.65), (2.16, 1.43, .79), "gold:metal", 2, .09)
        for i in range(18):
            x, y = u(-1.62, 1.62), u(-.85, .85)
            cyl((x, y, 2.43-.1*x*x-.2*y*y), .23, .09, "gold:metal", (y*30, -x*17, 0), 0, 7)


def temple():
    walls(17, ochre, ochre)
    for s in sides2:
        for i in range(6):
            for j in range(3):
                stone(s*(5.98+j*5.08), -14.28, i*2.75, 5.05, 1.44, 2.86, ochre, 8, .25, .045)
        with at((s*9, -16.35, 0)):
            plank(0, 0, .7, 5.41, 5, 1.31, clay, .17)
            plank(0, .5, 3, 4.52, 3, 4.3, ochre, .22)
            stone(0, .41, 4.54, 4.45, 3.01, 5.13, ochre)
            for k in sides2:
                plank(k*1.03, -1.26, 5, 1.83, 2.14, 1.54, ochre, .2)
                plank(k*1.03, -1.74, 3.26, 1.58, 1.54, 3.54, ochre, .23)
                sweep([(k*1.91, .21, 8.78), (k*2, -.15, 6.61), (k*1.14, -1.81, 5.86)], [.76, .69, .51], ochre, 7)
            with at((0, .55, 9.05), scale=.264):
                stone(0, .6, -.4, 10, 9, 13.3, ochre, 10, .5, .06)
                for side in sides2:
                    stone(side*2, -3.6, 7.3, 4.4, 2, 1.6, ochre, 7)
                stone(0, -4, 4, 2, 2.5, 4, ochre, 7)
                stone(0, -3.6, 2, 4, 1.8, 1, ochre, 7)
            plate([(-.52, 9), (.52, 9), (.24, 8.3), (.49, 6.63), (0, 6.09), (-.49, 6.63), (-.24, 8.3)], .23, clay, (0, -1.04, 0), (90, 0, 0), 0)
    for i in range(3):
        plank(0, 0, 18.3+i*1.46, 38-i*4, 38-i*4, 1.52, ochre, .14)
    for s in sides2:
        for j in range(5):
            plank(s*18.87, 2, 2.91+j*3.23, .26, 31.72, .22, clay)
    plank(0, -15.34, 14.61, 19, 1.22, 4.4, clay, .16)
    for x in (-7, -4, -1, 2):
        ico((x, -16, 15.91), (.53, .26, .53), ochre, 1)
        plank(x, -16, 14.77, 1.12, .32, 1.34, ochre)
        for s in sides2:
            plank(x+.32*s, -16, 13.52, .36, .27, 1.28, ochre)
        plank(x+.77, -16, 14.75, 1.09, .32, .28, ochre, rot=(0, -18, 0))
    for z, w, h in ((13.89, 3, 1.84), (15, 3.5, .63), (15.88, 1.89, 1.21)):
        plank(6, -16, z, w, .54, h, ochre, .08)
    plank(6, -16.32, 14.11, 2.23, .31, .26, clay)


def trading():
    walls(12, "tan:plaster", wood)
    for x in range(-17, 18, 3):
        plank(x, 0, 11.78, .5, u(37.1, 38), .52, dark)
    for s in sides2:
        plank(s*18.42, 0, 13.16, 1, 38, 1.55, "tan:plaster", .11)
        plank(s*12, -18.3, 5, .46, .51, 10, dark, .05)
        sweep([(12*s, -18.3, 7), (9*s, -18.3, 9.75)], .19, wood, 5)
        for i in range(6):
            plank(s*(4.3+i*2.65), -14.1, 5.51, .28, .32, 11, wood)
    for s in sides2:
        for j in range(6):
            plank(s*18.76, -11+5.4*j, 11.41, .48, .63, .65, dark)
        plank(s*18.77, 2.5, 1.15, .46, 31, 2.11, "crust:plaster")
    plank(0, -18.3, 9.91, 29, .32, .35, wood)
    with at((0, -14, 11.45)):
        awning(29, 4.9, 1.33, "glaze:canvas", canvas, 14)
    for x, y, a in ((-12, -9, 13), (-8, -10, -4), (9, 4, 18), (12, 7, -9)):
        crate(x, y, 12.6, 3.3, a)


def tuft():
    for x, y, h, n in ((0, 0, 1.35, 16), (.55, .3, .9, 9), (-.5, -.35, 1.05, 10)):
        for i in range(n):
            with at((x+u(-.16, .16), y+u(-.16, .16), -.1), (0, 0, i*137+u(-20, 20)), h*u(.65, 1.05)):
                blade([(0, 0, 0), (.13, 0, .55), (u(.35, .8), 0, u(.55, 1.05))], [.05, .045, .004],
                      rnd.choice(("tan:straw", "tan:straw", "crust:straw", "rot:leaf")))


def pebbles():
    for x, y, s in ((0, 0, .85), (.95, .35, .5), (-.75, .6, .62), (.35, -.85, .55), (-.9, -.55, .38), (1.25, -.5, .33)):
        stone(x, y, -.12, s*u(.9, 1.3), s*u(.8, 1.1), s*u(.55, .75), rnd.choice((clay, ochre, "tan:stone")), 7)


def flagstones():
    for x, y, w, d, a in ((-.9, .1, 2.2, 1.6, 12), (1.3, -.5, 1.7, 1.4, -24), (.5, 1.3, 1.5, 1.1, 50)):
        with at((x, y, 0), (u(-3, 3), u(-3, 3), a)):
            stone(0, 0, -.2, w, d, u(.38, .6), rnd.choice((ochre, "tan:stone")), 8, .5, .1)


MODELS = {
    "CargoPlane": fitted(plane, (36, 46, 24)),
    "PlaneWing": fitted(wing, (30, 9, 5)),
    "Saguaro": fitted(cactus, (5, 4, 17)),
    "SaguaroSmall": fitted(cactus, (3, 3, 9), True),
    "BarrelCactus": fitted(barrels, (3, 3, 2.6)),
    "PricklyPear": fitted(pear, (6, 4, 5)),
    "DeadTree": fitted(dead, (9, 8, 13)),
    "Tumbleweed": fitted(tumble, (3, 3, 3)),
    "DesertRock": fitted(rocks, (9, 7, 6), 0),
    "DesertSlab": fitted(rocks, (14, 8, 8), 1),
    "Hoodoo": fitted(rocks, (8, 8, 20), 2),
    "RockArch": fitted(rocks, (26, 8, 18), 3),
    "GiantRibs": fitted(ribs, (16, 12, 11)),
    "StoneHead": fitted(face, (12, 11, 13)),
    "RuinColumn": fitted(column, (5, 5, 16)),
    "RuinColumnLow": fitted(column, (6, 9, 5), True),
    "RuinWall": fitted(ruin, (16, 4, 9)),
    "DesertWell": fitted(well, (7, 7, 9)),
    "MarketStallDesert": fitted(stall, (12, 7, 9)),
    "RugStack": fitted(rugs, (7, 4, 4)),
    "ClayPots": fitted(pots, (6, 5, 4)),
    "WoodCart": fitted(cart, (12, 6, 6)),
    "DesertTent": fitted(tent, (14, 12, 9)),
    "SandOffice": fitted(office, (9, 6, 5)),
    "SandCooler": fitted(cooler, (2.5, 2.5, 5.5)),
    "OilDrums": fitted(drums, (6, 4, 4.4)),
    "JerryCans": fitted(cans, (3, 2, 2.2)),
    "TelegraphPole": fitted(pole, (6, 2, 22)),
    "CowSkullPost": fitted(skull, (3, 2, 5)),
    "Jeep": fitted(jeep, (7, 13, 7)),
    "DigMound": fitted(dig, (5, 5, 4.6)),
    "TreasureChest": fitted(chest, (4.4, 3, 3.4), False),
    "TreasureChestOpen": fitted(chest, (4.4, 4.6, 5), True),
    "DryGrass": tuft,
    "Pebbles": pebbles,
    "SandStones": flagstones,
    "DesertTemple": temple,
    "TradingPost": trading,
    "MesaEdgeA": fitted(cliff, (40, 14, 26), False, 0),
    "MesaEdgeB": fitted(cliff, (40, 14, 26), False, 1),
}

if __name__ == "__main__":
    run_outdoors(MODELS, {"DesertTemple", "TradingPost"},
                 {"CargoPlane", "RugStack", "WoodCart", "Jeep", "MesaEdgeA", "MesaEdgeB"})
