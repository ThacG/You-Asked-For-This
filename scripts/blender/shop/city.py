"""Night city: head office owns every street, and nobody told the traffic. Z up, front -Y. Build with
BOSSDESK=assets/.local/CapsuleRun/City sh scripts/blender/boss_desk/make.sh build ../shop/city.py
"""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on
from forest import dot, tuft, words


def wheel(x, y, r=1.15, w=.9):
    with at((x, y, r), (0, 90, 0)):
        cyl((0, 0, 0), r, w, "rubber", b=.16, n=13)
        for s in (-1, 1):
            cyl((0, 0, s*w*.47), r*.56, .16, "steel", b=.05, n=9), cyl((0, 0, s*w*.55), r*.2, .12, "chrome", b=.03, n=7)


def body(pts, w, m, tuck=.35):
    """A side view, pushed out to a width and pinched towards the roof."""
    top = max(z for _, z in pts)
    low = min(z for _, z in pts)
    rows = []
    for x, k in ((-w/2, 0), (-w/2+.22, 1), (w/2-.22, 1), (w/2, 0)):
        rows.append([(x*(1-tuck/w*2*max(0, (z-low)/(top-low)-.45)), y*(1-.012*(1-k)), z-.1*(1-k) if z == top else z) for y, z in pts])
    loft(rows, m, 24)


def lights(w, y, z, back, r=.42, high=None):
    for s in (-1, 1):
        cyl((s*w*.36, -y, z), r, .24, "chrome", (90, 0, 0), .05, 11), dot(s*w*.36, -y-.13, z, r*.78, "g_warm", 11)
        block(s*w*.4, back, (high or z)-.25, .8, .16, .5, "g_red", .04)


def grille(y, z, w, h, n=4):
    block(0, -y, z, w, .16, h, "ink", .05)
    for i in range(n):
        block(0, -y-.1, z+h*(i+.5)/n-.05, w-.2, .08, .1, "chrome")


# Things that do not brake -------------------------------------------------------------------------------------------

def cabin(m, split):
    """Roof and windows of a car, glass a little proud of it."""
    body([(-2.9, 3), (-1.5, 4.95), (2.5, 4.95), (4.0, 3)], 5.7, m, 1.0)

    def pane(pts, off):
        loft([pts, [tuple(Vector(p) + Vector(off)) for p in pts]], "glaze", 20)
    pane([(-2.3, -2.78, 3.2), (2.3, -2.78, 3.2), (1.95, -1.55, 4.75), (-1.95, -1.55, 4.75)], (0, -.2, 0))
    pane([(2.2, 3.95, 3.2), (-2.2, 3.95, 3.2), (-1.9, 2.55, 4.75), (1.9, 2.55, 4.75)], (0, .17, 0))
    for s in (-1, 1):
        for a, b, c, d in ((-2.2, .35, .35, -1.3), (.7, 3.3, 2.2, .7)) if split else ((-2.2, 3.3, 2.2, -1.3),):
            pane([(s*2.72, a, 3.2), (s*2.72, b, 3.2), (s*2.3, c, 4.7), (s*2.3, d, 4.7)], (s*.16, 0, 0))


CAR = [(-6.3, .8), (-6.45, 1.7), (-6.1, 2.75), (-2.9, 3.05), (3.9, 3.05), (6.2, 2.85), (6.4, 1.6), (6.2, .8)]


def taxi():
    body(CAR, 6.4, "yellow", .1), cabin("yellow", True)
    for s in (-1, 1):
        for i in range(9):  # the checkered belt
            for k in (0, 1):
                block(s*3.21, -4.05+1*i+.5*k, 1.98+.32*k, .06, .5, .32, "ink")
        block(s*3.4, -2.0, 3.15, .7, .3, .46, "yellow", .1)
    for x in (-2.75, 2.75):
        for y in (-4.1, 4.0):
            wheel(x, y)
    lights(6.4, 6.42, 1.95, 6.35), grille(6.4, 1.35, 2.9, .95)
    for y in (-6.65, 6.55):
        rbox((0, y, .62), (6.5, .55, .62), "chrome", .2, .1)
    rbox((0, .5, 4.98), (3, .95, .95), "g_yellow", .2, .1), words("TAXI", 0, -.0, 5.45, .72, "ink")
    label(0, 6.5, 1.75, 1.5, .5, "paper", 0)


def bus():
    rbox((0, 0, .75), (7.2, 18.6, 8.2), "red", .9, .3)
    block(0, 0, 1.9, 7.3, 18.2, .5, "cream", .05)
    for s in (-1, 1):
        for i in range(6):
            for z in (3.1, 6.15):
                block(s*3.6, -7.2+2.85*i, z, .16, 2.4, 1.75, "warmwall" if (i*3+int(z)) % 4 else "glaze", .06)
        block(s*3.62, 0, 5.1, .1, 13, .85, "yellow", .04)
        with at((s*3.7, 0, 5.52), (0, 0, s*90)):
            words("LATE SINCE 1987", 0, 0, 0, .62, "ink")
    block(0, -9.32, 3.0, 6, .16, 2.5, "glaze", .15), block(0, -9.32, 6.1, 6, .16, 1.5, "glaze", .1)
    block(0, -9.38, 7.75, 4.6, .14, .85, "ink", .05), words("13 NOWHERE", 0, -9.47, 8.17, .5, "g_yellow")
    lights(7, 9.35, 1.75, 9.3, .48), grille(9.33, 1.35, 2.4, .95)
    rbox((0, -9.5, .65), (7, .5, .6), "steel", .2, .1)
    for x in (-3.15, 3.15):
        for y in (-5.9, 5.6):
            wheel(x, y, 1.25, .9)


def van():
    # sells ice cream at 75 studs a second
    rbox((0, 1.35, .9), (6.4, 9.8, 6.1), "snow", .5, .25)
    body([(-6.2, .9), (-6.3, 2.9), (-5.0, 3.3), (-3.6, 5.7), (-3.3, 5.7), (-3.3, .9)], 6.3, "pink", .3)
    loft([[(-2.5, -5.06, 3.42), (2.5, -5.06, 3.42), (2.25, -3.8, 5.45), (-2.25, -3.8, 5.45)], [(-2.5, -5.24, 3.42), (2.5, -5.24, 3.42), (2.25, -3.98, 5.45), (-2.25, -3.98, 5.45)]], "glaze", 20)
    for s in (-1, 1):
        block(s*3.2, 1.35, 1.1, .12, 9.6, .75, "pink", .04)
        block(s*3.2, 1.6, 3.1, .14, 5.2, 2.2, "glaze", .1), block(s*3.45, 1.6, 2.85, .7, 5.6, .2, "steel", .05)
        with at((s*3.2, 1.6, 5.35), (0, s*28, 0)):
            for i in range(6):
                block(s*.75, -2.4+.96*i, 0, 1.6, .96, .12, "pink" if i % 2 else "cream", .03)
    for x in (-2.75, 2.75):
        for y in (-4.4, 4.1):
            wheel(x, y)
    lights(6.3, 6.28, 2.1, 6.28), grille(6.28, 1.4, 2.6, .8, 3)
    for y in (-6.45, 6.35):
        rbox((0, y, .65), (6.3, .45, .55), "chrome", .2, .1)
    # the cone on the roof, melted on one side
    with at((0, 1.6, 6.9), (-16, 0, 0), .52):
        cyl((0, 0, .95), .2, 2.1, "crust", b=0, n=11, r2=1.12)
        for a in range(0, 360, 45):
            sweep([(.2*cos(rad(a)), .2*sin(rad(a)), 0), (1.14*cos(rad(a+40)), 1.14*sin(rad(a+40)), 1.98)], .05, "woodM", 4)
        ico((0, 0, 2.45), (1.3, 1.3, 1.0), "pink", 2, .15, .7, angle=50, seed=4), ico((.05, 0, 3.4), (.95, .95, .8), "cream", 2, .15, .7, angle=50, seed=6)
        ball((.1, -.1, 4.25), .3, "red", n=9)
        sweep([(.8, -.85, 2.3), (.95, -1.0, 1.5), (.9, -.95, .9)], [.26, .2, .22], "pink", 6)


def police():
    body(CAR, 6.4, "navy", .1), cabin("white", False)
    for s in (-1, 1):
        block(s*3.19, .2, .95, .1, 5.4, 1.9, "white", .04), block(s*3.4, -2.0, 3.15, .7, .3, .46, "navy", .1)
        with at((s*3.26, .2, 1.95), (0, 0, s*90)):
            words("SECURITY", 0, 0, 0, .78, "navy")
        rbox((s*.95, .3, 5.15), (1.6, .9, .62), "g_red" if s < 0 else "g_cyan", .2, .1)
    block(0, .3, 4.95, 4, .7, .24, "gunmetal", .05), rbox((0, .3, 5.15), (.35, .95, .62), "steel", .1, .05)
    for x in (-2.75, 2.75):
        for y in (-4.1, 4.0):
            wheel(x, y)
    lights(6.4, 6.42, 1.95, 6.35), grille(6.4, 1.35, 2.9, .95)
    for x in (-1.3, 1.3):
        block(x, -6.95, .7, .35, .4, 2.2, "gunmetal", .08)
    rbox((0, -6.75, .62), (6.5, .5, .62), "gunmetal", .2, .1), rbox((0, 6.55, .62), (6.5, .5, .62), "gunmetal", .2, .1)


# Where they come from ------------------------------------------------------------------------------------------------

def tunnel():
    """Against a wall: 12 wide, 10 high. The black is painted on, but cars do not know that."""
    print_on([(-4.6, 0), (4.6, 0), (4.6, 4.9)] + [(4.6*cos(rad(a)), 4.9+2.9*sin(rad(a))) for a in range(15, 180, 15)] + [(-4.6, 4.9)], "ink", (0, -.12, 0))
    for k, y in enumerate((-.14, -.16)):  # the road goes on in there
        print_on([(-.22-.0*k, 0+2.1*k), (.22, 2.1*k), (.14, 1.3+2.1*k), (-.14, 1.3+2.1*k)], "yellow", (0, y, .1))
    path = [(-5.1, 0), (-5.1, 5)] + [(-5.1*cos(rad(a)), 5+3.3*sin(rad(a))) for a in range(15, 180, 15)] + [(5.1, 5), (5.1, 0)]
    n = 0
    for (x0, z0), (x1, z1) in zip(path, path[1:]):
        parts = 4 if abs(z1-z0) > 4 else 1
        for i in range(parts):
            a, b = i/parts, (i+1)/parts
            ax, az, bx, bz = x0+(x1-x0)*a, z0+(z1-z0)*a, x0+(x1-x0)*b, z0+(z1-z0)*b
            with at(((ax+bx)/2, -.45, (az+bz)/2), (0, -math.degrees(math.atan2(bz-az, bx-ax)), 0)):
                box((0, 0, 0), (math.hypot(bx-ax, bz-az)+.06, .9, 1.05), "yellow" if n % 2 else "ink", .08, seg=1)
            n += 1
    for s in (-1, 1):  # warning lamps, red when something comes
        rbox((s*5.15, -.62, 8.3), (1.5, .8, 1.5), "charcoal", .3, .1), cyl((s*5.15, -1.08, 9.05), .52, .2, "g_red", (90, 0, 0), .06, 12)
        with at((s*5.15, -1.05, 9.2)):
            lathe([(.7, 0), (.7, .7)], "gunmetal", (0, -.0, -.15), (90, 0, 0), 10, 180, 0)
    rbox((0, -.5, 8.75), (6.6, .6, 1.25), "darkgreen", .2, .1), words("DO NOT STAND", 0, -.83, 9.38, .66, "cream")


def cab_button():
    """A yellow box on the wall with a fat button: 2.2 wide, 3.4 high."""
    rbox((0, -.35, 0), (2.2, .7, 3.4), "yellow", .3, .12), block(0, -.72, .25, 1.8, .06, 1.75, "ink", .05)
    cyl((0, -.88, 1.12), .66, .36, "g_mint", (90, 0, 0), .1, 14)
    words("TAXI", 0, -.72, 2.55, .56, "ink"), words("PUSH AND JUMP", 0, -.72, 2.17, .17, "ink")
    for i in range(4):
        block(-.82+.547*i, -.35, 3.4, .27, .72, .16, "ink", .02)


# On the pavement -----------------------------------------------------------------------------------------------------

def parked(m, roof):
    """Somebody parked a small car and lost the wheels: 6 wide, 10 long, turned so its side faces the wall."""
    with at((0, 0, 0), (0, 0, 90)):
        body([(-4.8, .7), (-4.9, 1.6), (-4.5, 2.4), (-2.6, 2.75), (3.4, 2.75), (4.7, 2.5), (4.85, 1.5), (4.7, .7)], 5.4, m, .1)
        body([(-2.6, 2.7), (-1.4, 4.4), (2.2, 4.4), (3.4, 2.7)], 4.8, roof, .9)
        for s in (-1, 1):
            loft([[(s*2.27, -1.95, 2.9), (s*2.27, 2.75, 2.9), (s*1.92, 1.85, 4.15), (s*1.92, -1.1, 4.15)], [(s*2.44, -1.95, 2.9), (s*2.44, 2.75, 2.9), (s*2.07, 1.85, 4.15), (s*2.07, -1.1, 4.15)]], "glaze", 20)
        loft([[(-1.9, -2.5, 2.9), (1.9, -2.5, 2.9), (1.65, -1.45, 4.2), (-1.65, -1.45, 4.2)], [(-1.9, -2.68, 2.9), (1.9, -2.68, 2.9), (1.65, -1.63, 4.2), (-1.65, -1.63, 4.2)]], "glaze", 20)
        for x in (-2.35, 2.35):
            for y in (-3.1, 3.0):
                if (x, y) == (2.35, -3.1):
                    block(x-.2, y, 0, 1.2, 1.2, .75, "brick", .08)
                else:
                    wheel(x, y, .95, .7)
        for s in (-1, 1):
            cyl((s*1.8, -4.85, 1.75), .36, .2, "chrome", (90, 0, 0), .05, 9), block(s*2, 4.8, 1.5, .7, .14, .4, "red", .03)
        rbox((0, -4.98, .6), (5.3, .4, .5), "chrome", .15, .08), rbox((0, 4.9, .6), (5.3, .4, .5), "chrome", .15, .08)
        block(.7, -2.35, 2.98, .9, .05, .55, "yellow", 0)  # a parking ticket, and nine more
        for i in range(5):
            with at((-1.2+.35*i, -2.75-.05*i, 2.85+.03*i), (0, 0, 23*i)):
                block(0, 0, 0, .7, .42, .03, "noteY")


def street_lamp():
    cyl((0, 0, .4), .85, .8, "gunmetal", b=.15, n=9, r2=.55), cyl((0, 0, 4.6), .26, 8, "gunmetal", b=.04, n=8, r2=.19)
    torus((0, 0, 1.1), .42, .12, "brass", n=10, k=6)
    sweep([(0, 0, 8.4), (0, -.1, 9.4), (0, -.9, 9.95), (0, -1.9, 9.7)], .17, "gunmetal", 7)
    with at((0, -1.9, 9.05)):
        cyl((0, 0, .5), .75, .5, "gunmetal", b=.08, n=11, r2=.3), ball((0, 0, .15), (.55, .55, .42), "g_yellow", n=10)
    for s, t in ((-1, "KEEP"), (1, "OUT")):
        block(s*.85, -.0, 6.6, 1.4, .12, 1.1, "navy", .05), words(t, s*.85, -.08, 7.15, .4, "cream")


def hydrant():
    cyl((0, 0, .15), .95, .3, "gunmetal", b=.06, n=11), cyl((0, 0, 1.3), .68, 2.1, "red", b=.08, n=12, r2=.62), cyl((0, 0, 2.42), .85, .24, "darkred", b=.07, n=12)
    ball((0, 0, 2.5), (.62, .62, .6), "red", n=11), cyl((0, 0, 3.12), .18, .3, "chrome", b=.05, n=6)
    for a in (0, 90, 180):
        with at((0, 0, 1.62), (90, 0, a)):
            cyl((0, 0, .82), .36, .5, "darkred", b=.06, n=10), cyl((0, 0, 1.12), .28, .16, "chrome", b=.05, n=6)


def news_stand():
    block(0, .3, 0, 8, 3.4, .3, "stoneD", .06), block(0, 1.75, .3, 7.8, .3, 6.2, "darkgreen", .06), block(0, -.6, .3, 7.6, 1.4, 2.6, "darkgreen", .08)
    for s in (-1, 1):
        block(s*3.75, .5, .3, .3, 2.6, 6.2, "darkgreen", .06)
    with at((0, -.35, 2.95), (20, 0, 0)):
        for i in range(6):
            block(-3+1.2*i, 0, 0, 1.05, 1.35, .1+.05*(i % 3), ("paper", "noteP", "white", "noteB", "paper", "noteY")[i], .02), block(-3+1.2*i, .28, .12+.05*(i % 3), .8, .4, .02, ("ink", "red", "navy", "ink", "darkred", "violet")[i])
    for r in range(2):
        for i in range(6):
            block(-3+1.2*i, 1.52, 4.0+1.35*r, 1, .1, 1.2, ("teal", "orange", "paper", "pink", "blue", "yellow")[(i+3*r) % 6], .02), block(-3+1.2*i, 1.45, 4.75+1.35*r, .75, .04, .2, "ink")
    for i in range(8):
        with at((-3.5+i, -1.05, 6.35), (24, 0, 0)):
            block(0, 0, 0, 1, 2.4, .14, "cream" if i % 2 else "green", .03)
    rbox((0, -.1, 6.95), (6, .5, 1.05), "ink", .15, .08), words("OLD NEWS", 0, -.37, 7.48, .72, "g_yellow")


def hotdog_cart():
    block(0, 0, 1.3, 5.2, 2.6, 2.3, "steel", .12), block(0, 0, 3.6, 5.6, 3, .2, "chrome", .06), block(0, -1.33, 1.55, 4.6, .08, 1.6, "red", .04)
    words("HOT DOG-ISH", 0, -1.4, 2.4, .56, "cream")
    for s in (-1, 1):
        with at((s*1.9, 0, 1.0)):
            for y in (-1.45, 1.45):
                cyl((0, y, 0), 1, .22, "rubber", (90, 0, 0), .06, 13), cyl((0, y*1.03, 0), .3, .24, "yellow", (90, 0, 0), .04, 9)
        block(s*1.2, .1, 3.8, 1.7, 1.6, .5, "gunmetal", .08)
    for i in range(3):
        with at((-1.75+.55*i, 0, 4.4), (90, 0, 0)):
            cyl((0, 0, 0), .22, 1.5, "crust", b=.1, n=8), cyl((0, .14, 0), .13, 1.75, "tomato", b=.08, n=7)
    cyl((1, -.9, 4.2), .22, .9, "red", b=.05, n=8, r2=.12), cyl((1.6, -.9, 4.2), .22, .9, "yellow", b=.05, n=8, r2=.12)
    cyl((0, .4, 5.4), .1, 3.6, "chrome", b=.02, n=6)
    for i in range(8):
        a0, a1 = 45*i, 45*i+45
        loft([[(0, .4, 8.1), (.02, .4, 8.1), (0, .42, 8.1)], [(3.1*cos(rad(a0)), .4+3.1*sin(rad(a0)), 6.7), (3.1*cos(rad(a1)), .4+3.1*sin(rad(a1)), 6.7), (2.9*cos(rad((a0+a1)/2)), .4+2.9*sin(rad((a0+a1)/2)), 6.62)]], "yellow" if i % 2 else "red", 20)


def bus_stop():
    block(0, 0, 0, 10, 4, .25, "stoneD", .05)
    for x in (-4.7, 4.7):
        for y in (-1.5, 1.6):
            block(x, y, .25, .28, .28, 6.6, "gunmetal", .04)
    block(0, .1, 6.8, 10.6, 4.6, .35, "blue", .1), block(0, -2.24, 6.85, 6, .1, .28, "cream")
    for i in range(3):
        block(-3.1+3.1*i, 1.68, 1.1, 2.9, .1, 5.2, "glazeL", .02)
    block(-1.2, .95, 1.55, 5.8, 1.2, .2, "woodL", .05)
    for x in (-3.4, 1):
        block(x, .95, .25, .22, 1, 1.35, "gunmetal", .03)
    block(3.4, 1.4, 1.2, 2.3, .3, 4.6, "ink", .06), block(3.4, 1.22, 1.45, 2, .06, 4.1, "g_warm"), words("NEXT", 3.4, 1.17, 4.7, .5, "navy"), words("BUS", 3.4, 1.17, 4.05, .5, "navy"), words("NO", 3.4, 1.17, 2.6, 1.0, "red")
    with at((-3.1, .8, 1.75), (0, 0, 20)):  # he waited
        ball((0, 0, .5), (.48, .44, .5), "cream", n=10)
        for s in (-1, 1):
            ball((s*.18, -.36, .55), (.13, .1, .15), "ink", n=7)


def mail_box():
    for x in (-.9, .9):
        for y in (-.7, .7):
            block(x, y, 0, .25, .25, .7, "gunmetal", .04)
    block(0, 0, .6, 2.4, 2.1, 2.6, "blue", .12)
    with at((0, 0, 3.2), (0, 90, 0)):
        lathe([(0, -1.2), (1.05, -1.2), (1.05, 1.2), (0, 1.2)], "blue", n=12, arc=180, start=90)
    block(0, -1.1, 3.05, 1.7, .2, .5, "ink", .06), block(0, -1.09, 1.3, 1.7, .06, 1.1, "cream", .03), words("COMPLAINTS", 0, -1.13, 1.95, .24, "navy")
    for i in range(4):
        with at((-.5+.35*i, -1.2, 3.25+.04*i), (-30, 0, 9*i-14)):
            block(0, 0, 0, .85, .6, .04, "paper", .01)


def bench():
    for x in (-2.8, 2.8):
        block(x, 0, 0, .3, 1.9, 1.6, "gunmetal", .06), block(x, .85, 1.5, .3, .26, 2.1, "gunmetal", .05)
        sweep([(x, .8, 2.7), (x, -.6, 2.75), (x, -.9, 1.6)], .11, "gunmetal", 5)
    for i in range(3):
        block(0, -.7+.62*i, 1.55, 6.6, .5, .18, "woodL" if i % 2 else "woodM", .04), block(0, .98, 2.05+.52*i, 6.6, .16, .4, "woodM" if i % 2 else "woodL", .04)
    with at((1.4, -.2, 1.78), (0, 0, 12)):
        block(0, 0, 0, 2.6, 1.4, .06, "paper", .01), block(-.2, .1, .06, 1.6, .5, .02, "ink")


def bins():
    for x, h, m, tilt in ((-1.2, 3, "steel", 0), (1.25, 2.9, "gunmetal", 5)):
        with at((x, 0, 0), (0, tilt, 0)):
            lathe([(0, 0), (.95, 0), (1.1, h), (.98, h), (.9, .3), (0, .3)], m, n=13)
            for z in (.7, 1.5, 2.3):
                torus((0, 0, z), .97+.05*z, .06, m, n=13, k=4)
    with at((-1.2, -.1, 3.05), (12, 8, 0)):
        cyl((0, 0, .1), 1.2, .2, "steel", b=.06, n=13), torus((0, 0, .3), .3, .07, "gunmetal", (90, 0, 0), 8, 5, 180)
    ico((1.3, 0, 3.0), (.95, .9, .6), "charcoal", 1, .35, .9, angle=30, seed=3), ico((-.1, -1.0, .6), (.8, .7, .65), "charcoal", 1, .3, .9, angle=30, seed=8)
    for x, y, m in ((.9, -.4, "noteP"), (1.7, .2, "paper")):
        with at((x, y, 3.45), (20, 15, 40*x)):
            block(0, 0, 0, .6, .5, .05, m)
    with at((1.55, -.2, 3.7), (0, 70, 30)):  # a fish that nobody finished
        sweep([(-.6, 0, 0), (.4, 0, 0)], .05, "cream", 4), cyl((.5, 0, 0), .2, .1, "cream", b=.02, n=7)
        for k in range(4):
            block(-.4+.2*k, 0, -.16, .05, .06, .32, "cream")


def cone():
    block(0, 0, 0, 1.8, 1.8, .2, "orange", .07)
    lathe([(0, 2.7), (.14, 2.7), (.32, 1.95), (.5, 1.2), (.75, .2), (0, .2)], ["orange", "orange", "snow", "orange", "orange"], n=12)


def phone_booth():
    block(0, 0, 0, 3.6, 3.6, .35, "gunmetal", .06), block(0, 0, 7.6, 3.8, 3.8, .9, "red", .12), block(0, 0, 8.5, 3.2, 3.2, .35, "darkred", .1)
    for x in (-1.6, 1.6):
        for y in (-1.6, 1.6):
            block(x, y, .35, .36, .36, 7.3, "red", .05)
    for i in range(4):
        block(0, 1.62, .8+1.75*i, 3, .12, .16, "red"), block(-1.62, 0, .8+1.75*i, .12, 3, .16, "red"), block(1.62, 0, .8+1.75*i, .12, 3, .16, "red")
    block(0, 1.6, .5, 3, .05, 7, "glazeL"), block(-1.6, 0, .5, .05, 3, 7, "glazeL")
    block(0, 1.25, 3.4, 1.7, .5, 2.2, "charcoal", .08), block(-.45, .95, 4.1, .5, .2, 1.3, "ink", .08), block(.35, .96, 4.6, .7, .05, .6, "g_mint")
    for i in range(9):
        block(.13+.22*(i % 3), .97, 3.75+.22*(i // 3), .15, .06, .15, "steel")
    sweep([(-.45, .95, 4.1), (-.5, .4, 2.3), (-.2, .2, 1.5), (.05, 0, 2.5)], .06, "steel", 5), block(.05, 0, 2.4, .32, .3, 1.1, "ink", .08)
    for a, t in ((0, "HELP"), (90, "HELP")):
        with at((0, 0, 8.05), (0, 0, a)):
            block(0, -1.93, -.28, 2.8, .06, .6, "g_warm"), words(t, 0, -1.97, .02, .46, "ink")


def planter():
    rbox((0, 0, 0), (3.6, 3.6, 1.7), "stone", .3, .15), block(0, 0, 1.6, 3.1, 3.1, .16, "soil", .03)
    sweep([(0, 0, 1.6), (.1, 0, 4.2), (0, .05, 6.4)], [.34, .26, .22], "bark", 7)
    ico((0, 0, 7.6), (2.1, 2.1, 1.7), "leafC", 2, .25, 1, angle=22, flat=True, seed=5), ico((.5, -.3, 8.7), (1.4, 1.4, 1.1), "leafA", 1, .25, 1, angle=22, flat=True, seed=2)
    sweep([(-1.3, 0, 1.7), (-1.3, 0, 4.6)], .08, "woodL", 5), torus((-.6, 0, 4.4), .72, .05, "ink", (0, 0, 0), 9, 4)
    with at((.9, -1.0, 1.7), (0, 0, 20)):
        block(0, 0, 0, .1, .1, .9, "woodL"), block(0, -.06, .8, 1.3, .08, .7, "cream", .02), words("PLASTIC", 0, -.12, 1.15, .25, "ink")


def cafe_table():
    cyl((0, 0, .1), 1.1, .2, "gunmetal", b=.05, n=11), cyl((0, 0, 1.6), .15, 3, "gunmetal", b=.02, n=7), cyl((0, 0, 3.1), 1.9, .2, "cream", b=.06, n=16)
    cyl((0, 0, 5.6), .1, 5, "woodL", b=.02, n=6)
    for i in range(8):
        a0, a1 = 45*i, 45*i+45
        loft([[(0, 0, 8.6), (.02, 0, 8.6), (0, .02, 8.6)], [(3*cos(rad(a0)), 3*sin(rad(a0)), 7.1), (3*cos(rad(a1)), 3*sin(rad(a1)), 7.1), (2.8*cos(rad((a0+a1)/2)), 2.8*sin(rad((a0+a1)/2)), 7.02)]], "cream" if i % 2 else "teal", 20)
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            for x in (-.6, .6):
                for y in (-2.9, -1.9):
                    block(x, y, 0, .14, .14, 1.9, "teal")
            block(0, -2.4, 1.85, 1.5, 1.4, .16, "teal", .05), block(0, -3.05, 2, 1.5, .14, 1.9, "teal", .05)
    cyl((.7, -.5, 3.45), .24, .5, "white", b=.05, n=9), cyl((.7, -.5, 3.7), .19, .02, "coffee", b=0, n=9), cyl((-.6, .4, 3.25), .6, .08, "white", b=.02, n=11), ball((-.6, .4, 3.4), (.42, .3, .2), "crust", n=8)


def barrier():
    for x in (-3, 3):
        for s in (-1, 1):
            with at((x, 0, 0), (s*14, 0, 0)):
                block(0, s*.2, 0, .3, .3, 4, "gunmetal", .04)
        cyl((x, 0, 4.4), .32, .5, "g_yellow", b=.08, n=9), cyl((x, 0, 4.05), .24, .24, "ink", b=.03, n=8)
    for z in (1.5, 2.9):
        block(0, -.3, z, 7.6, .2, .95, "white", .05)
        for i in range(5):
            print_on([(-3.7+1.55*i, .02), (-2.95+1.55*i, .02), (-2.5+1.55*i, .93), (-3.25+1.55*i, .93)], "red", (0, -.41, z))
    block(0, -.45, 3.95, 3.6, .1, .75, "yellow", .04), words("ROAD WORK SOMEDAY", 0, -.52, 4.33, .25, "ink")


def dumpster():
    pts = [(-3.6, .5), (3.6, .5), (3.9, 3.7), (-3.9, 3.7)]
    with at((0, 1.9, 0), (90, 0, 0)):
        plate(pts, 3.8, "darkgreen", b=.08, seg=1)
    for x in (-3.2, 3.2):
        for y in (-1.4, 1.4):
            cyl((x, y, .3), .3, .3, "rubber", (0, 90, 0), .05, 9)
    for i in range(5):
        block(-2.8+1.4*i, -1.98, .8, .22, .16, 2.7, "leafC", .04)
    block(0, 0, 3.6, 8, 4.1, .25, "gunmetal", .06)
    with at((-1.95, 1.95, 3.85), (-62, 0, 0)):
        block(0, -2, 0, 3.7, 4, .2, "ink", .06)
    with at((1.95, 0, 3.85)):
        block(0, 0, 0, 3.7, 3.9, .2, "ink", .06)
    for x, y, m, r in ((-2.8, -.2, "charcoal", .95), (-1.4, .2, "rubber", 1.0), (-2, -.8, "noteB", .5)):
        ico((x, y, 4.05), (r, r*.9, r*.75), m, 1, .3, .9, angle=30, seed=int(r*9))
    words("IDEAS", 1.9, -2.06, 2.5, .9, "cream")


def statue():
    """The founder. Nobody knows of what."""
    block(0, 0, 0, 7, 7, .7, "stoneD", .12), block(0, 0, .7, 5.2, 5.2, 3.1, "stone", .15), block(0, 0, 3.8, 5.8, 5.8, .5, "stoneD", .12)
    block(0, -2.66, 1.5, 3.8, .12, 1.5, "brass", .05), words("OUR FOUNDER", 0, -2.74, 2.55, .42, "ink"), words("ASKED FOR THIS", 0, -2.74, 1.95, .34, "ink")
    m = "copper"
    for s in (-1, 1):
        block(s*.75, -.2, 4.3, 1.1, 2, .6, m, .2), cyl((s*.7, 0, 6.1), .6, 3.2, m, b=.1, n=9, r2=.68)
    lathe(soft([(0, 7.4), (1.45, 7.4), (1.7, 9.2), (1.5, 10.6), (.6, 11.1), (0, 11.1)], .3), m, n=12)
    ball((0, 0, 12.1), (1.1, 1.05, 1.25), m, n=12), cyl((0, 0, 13.0), 1.65, .18, m, b=.05, n=13), cyl((0, 0, 13.7), 1.05, 1.4, m, b=.1, n=12)
    sweep([(-1.5, 0, 10.2), (-2.4, -.3, 8.9), (-1.6, -.9, 8)], [.45, .4, .32], m, 7)
    sweep([(1.5, 0, 10.2), (2.5, -.8, 10.7), (3.0, -1.9, 11.8)], [.45, .4, .3], m, 7)
    with at((3.05, -2.0, 12.1), (0, 0, 20)):  # the hand that signs
        ball((0, 0, 0), .42, m, n=8), sweep([(0, -.1, -.6), (.1, -.5, 1.5)], .14, "gold", 6)
    ico((-.3, .2, 14.5), (.55, .45, .4), "snow", 1, .1, 1, seed=2), ico((-.75, .2, 14.8), (.27, .25, .26), "snow", 1, 0, 1), block(-1.05, .2, 14.72, .2, .1, .08, "orange")


def scaffold():
    for x in (-4.8, 0, 4.8):
        for y in (-1.7, 1.7):
            cyl((x, y, 4.6), .15, 9.2, "yellow", b=.02, n=6)
    for z in (4.2, 8.4):
        for i in range(3):
            block(0, -1.15+1.15*i, z, 10.2, 1.05, .2, "woodL" if i % 2 else "woodM", .03)
        for y in (-1.7, 1.7):
            cyl((0, y, z-.15), .1, 9.8, "yellow", (0, 90, 0), .02, 6)
    for s in (-1, 1):
        sweep([(s*4.8, 1.75, .3), (0, 1.75, 4)], .08, "steel", 5)
    cyl((-3.2, .3, 4.95), .55, 1.1, "steel", b=.06, n=11), cyl((-3.2, .3, 5.5), .46, .05, "teal", b=0, n=11)
    for i in range(3):
        for k in range(3-i):
            block(1.6+1.1*k+.5*i, .5, 4.4+.5*i, 1, .9, .46, "brick", .04)
    for i in range(6):
        block(2.6, 1.0, .5+.62*i, 1.3, .12, .12, "woodL")
    for s in (-1, 1):
        block(2.6+s*.7, 1.0, 0, .14, .16, 4.2, "woodL", .02)


# On and over the houses ----------------------------------------------------------------------------------------------

def fire_escape():
    for z in (0, 3.6):
        block(0, -.8, z, 5, 1.6, .14, "gunmetal", .02)
        for i in range(6):
            block(-2.4+.96*i, -1.55, z, .09, .09, 1.3, "gunmetal")
        block(0, -1.55, z+1.25, 5, .12, .12, "gunmetal")
        for s in (-1, 1):
            block(s*2.45, -.8, z+1.25, .1, 1.6, .1, "gunmetal")
    for i in range(6):
        block(-1.2+.5*i, -.9, .35+.58*i, .7, .9, .08, "gunmetal")
    block(.9, -.12, .5, 1.5, .2, 2.2, "g_yellow", .03), block(-1.4, -.12, 4.1, 1.5, .2, 2.0, "glaze", .03)
    cyl((1.9, -1.1, .5), .26, .7, "brick", b=.04, n=8, r2=.33), ico((1.9, -1.1, 1.15), (.42, .42, .5), "leafA", 1, .3, 1.2, seed=3)


def aircon():
    block(0, -.75, 0, 2.6, 1.5, 2, "white", .1), cyl((-.3, -1.53, 1), .78, .08, "charcoal", (90, 0, 0), .02, 12)
    for a in range(0, 180, 45):
        with at((-.3, -1.6, 1), (0, a, 0)):
            block(0, 0, -.04, 1.45, .05, .08, "steel")
    block(.95, -1.53, .4, .35, .05, 1.2, "gunmetal")
    for s in (-1, 1):
        block(s*1, -.75, -.3, .14, 1.4, .3, "gunmetal")
    sweep([(-.9, -1.2, 0), (-.95, -1.2, -.6)], [.05, .02], "blue", 5)


def neon(sign, m, frame, w):
    block(0, -.15, 0, w, .3, 1.7, "ink", .1)
    block(0, -.33, .1, w-.3, .05, .1, frame), block(0, -.33, 1.5, w-.3, .05, .1, frame)
    text(sign, (0, -.34, .85), .92, m, depth=.05)


def awning():
    for i in range(8):
        with at((-3.06+.875*i, 0, 1.55), (31, 0, 0)):
            block(0, -1.05, 0, .875, 2.2, .1, "cream" if i % 2 else "red", .02), block(0, -2.12, -.42, .875, .08, .5, "cream" if i % 2 else "red", .02)
    block(0, -.1, 1.45, 7.1, .2, .3, "gunmetal", .04)


def posters():
    for i, (x, z, w, h, m, t, c, a) in enumerate(((-1.7, .2, 1.9, 2.6, "noteY", "LOST", "ink", 4), (.25, .1, 1.7, 2.4, "paper", "FOUND", "red", -3), (2.0, .35, 1.7, 2.3, "noteP", "SORRY", "navy", 6))):
        with at((x, -.02-.02*i, z), (0, a, 0)):
            block(0, 0, 0, w, .04, h, m), words(t, 0, -.03, h-.4, .42, c)
            if i == 0:
                ico((0, -.05, 1.0), (.5, .05, .45), "orange", 1), block(-.1, -.09, .95, .08, .04, .1, "ink")
            else:
                for k in range(4):
                    block(0, -.03, .3+.32*k, w*.7, .02, .1, c)


def tower(kind):
    """A house that goes on above the wall, 14 wide. Only its front and back are seen, so there is not much more."""
    rnd.seed(kind*5+1)
    x = -7
    for w, h, m, lit in (((4.6, 9, "brick", "warmwall"), (5.2, 13.5, "wall", "g_yellow"), (4.2, 7, "navy", "warmwall")), ((6.4, 11, "wallL", "g_yellow"), (3.2, 6.5, "brick", "warmwall"), (4.4, 15.5, "matt", "g_yellow")), ((3.8, 14, "matt", "g_yellow"), (6.2, 8.5, "wallL", "warmwall"), (4, 11.5, "brick", "warmwall")))[kind]:
        cx = x + w/2
        block(cx, 0, 0, w, 3.4, h, m), block(cx, 0, h, w+.3, 3.7, .4, "stoneD")
        n = int(w/1.35)
        for i in range(n):
            for k in range(int((h-1)/1.9)):
                on = rnd.random() < .42
                for y in (-1.72, 1.72):
                    with at((cx+(i-(n-1)/2)*1.3, y, 1.15+1.9*k), (90, 0, 0 if y < 0 else 180)):
                        print_on([(-.4, 0), (.4, 0), (.4, 1.15), (-.4, 1.15)], lit if on else "ink", rot=(0, 0, 0))
        if h > 13:
            cyl((cx, 0, h+1.9), .1, 3, "gunmetal", b=0, n=5), ball((cx, 0, h+3.5), .25, "g_red", n=7)
        elif h < 8:
            for sx in (-.8, .8):
                for y in (-.7, .7):
                    block(cx+sx, y, h+.4, .16, .16, 1.4, "woodD")
            cyl((cx, 0, h+2.9), 1.15, 2.2, "woodM", b=0, n=10), cyl((cx, 0, h+4.5), 1.35, 1.1, "gunmetal", b=0, n=10, r2=.1)
        x += w


MODELS = {
    "CarTaxi": piece(taxi), "CarBus": piece(bus), "CarVan": piece(van), "CarPolice": piece(police),
    "TunnelGate": piece(tunnel, None, "wall"), "CabButton": piece(cab_button, None, "wall"),
    "ParkedCar": piece(lambda: parked("teal", "cream"), (10, 6, 4.5)), "ParkedCarB": piece(lambda: parked("orange", "orange"), (10, 6, 4.5)),
    "StreetLamp": piece(street_lamp), "FireHydrant": piece(hydrant, (2.5, 2.5, 3.2)), "NewsStand": piece(news_stand, (8, 4, 8)), "HotDogCart": piece(hotdog_cart),
    "BusStop": piece(bus_stop, (11, 5, 7.2)), "MailBox": piece(mail_box, (2.6, 2.6, 4.3)), "ParkBench": piece(bench, (7, 2.4, 3.6)), "TrashCans": piece(bins),
    "TrafficCone": piece(cone, (1.8, 1.8, 2.7)), "PhoneBooth": piece(phone_booth, (4, 4, 8.9)), "StreetTree": piece(planter), "CafeTable": piece(cafe_table),
    "RoadBarrier": piece(barrier, (7.6, 2.4, 4.7)), "Dumpster": piece(dumpster), "FounderStatue": piece(statue), "Scaffold": piece(scaffold, (10.4, 4, 9.2)),
    "FireEscape": piece(fire_escape, None, "wall"), "AirconBox": piece(aircon, None, "wall"), "SignOpen": piece(lambda: neon("OPEN-ISH", "g_mint", "g_red", 6.4), None, "wall"),
    "SignNoodle": piece(lambda: neon("NOODLES", "g_pink", "g_yellow", 6), None, "wall"), "ShopAwning": piece(awning, None, "wall"), "PosterWall": piece(posters, None, "wall"),
    "TowerA": piece(lambda: tower(0)), "TowerB": piece(lambda: tower(1)), "TowerC": piece(lambda: tower(2)),
}

if __name__ == "__main__":
    run(MODELS)
