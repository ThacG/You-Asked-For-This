"""Night beach: the company holiday nobody was allowed to skip. Z up, front -Y. Build with
BOSSDESK=assets/.local/CapsuleRun/Beach sh scripts/blender/boss_desk/make.sh build ../shop/beach.py
"""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on
from forest import dot, tuft, words


def sand(r, s=1.0, x=0, y=0):
    ico((x, y, .05), (r, r*s, .34), "crust", 2, .12, 1.2, angle=30, seed=int(r*5))


def board(m, line, l=7.4, w=1.05, logo=True):
    """A surfboard on its belly along Y, its top at z = 0, nose towards -Y."""
    rows = []
    for t in (0, .06, .2, .42, .66, .86, .96, 1):
        y = l*(.5-t)
        k = max(.02, sin(pi*min(1, (t*1.04)**.62))**.62) if 0 < t < 1 else .02
        lift = .9*max(0, t-.62)**2*4.2
        a, h = w*k, .2*min(1, k*1.4)
        rows.append([(-a, y, lift-h*.5), (-a*.8, y, lift), (0, y, lift+.02), (a*.8, y, lift), (a, y, lift-h*.5), (a*.7, y, lift-h), (0, y, lift-h*1.15), (-a*.7, y, lift-h)])
    loft(rows, m, 40)
    for x in (-.1, .1) if logo else ():
        with at((x*2.4, 0, .035)):
            print_on([(-.1, 3.0), (-.1, -1.0), (.1, -1.0), (.1, 3.0)], line, rot=(0, 0, 0))
    dot(0, 1.9, .045, .42, line, 11, (0, 0, 0))
    for x, z in ((-.5, -.62), (0, -.85), (.5, -.62)):
        loft([[(x-.04, 3.2, -.1), (x+.04, 3.2, -.1), (x+.04, 2.5, -.1), (x-.04, 2.5, -.1)], [(x-.02, 3.45, z), (x+.02, 3.45, z), (x+.02, 3.1, z), (x-.02, 3.1, z)]], "ink", 30)


def loose_board():
    board("yellow", "red")
    return dict(ground=None)


def surf_rack():
    for x in (-4.6, 4.6):
        block(x, .7, 0, .5, .5, 6.4, "woodM", .08), block(x, -.5, 0, .4, 1.9, .35, "woodD", .06)
    for z in (1.0, 5.4):
        block(0, .7, z, 9.8, .3, .5, "woodL", .06)
    for i, (m, l) in enumerate((("teal", "cream"), ("orange", "yellow"), ("cream", "red"), ("pink", "navy"))):
        with at((-3.2+2.13*i, .05, 3.95+.06*(i % 2)), (-84, 0, 0)):
            board(m, l, 7.3+.3*(i % 2), .92)
    block(0, -.95, 2.35, 5.4, .16, 1.15, "navy", .05), words("TAKE ONE", 0, -1.05, 2.93, .8, "g_yellow")
    for x in (-2.3, 2.3):
        block(x, -.3, 2.8, .14, 1.4, .14, "woodD")
    for x in (-4.6, -1.5, 1.9, 4.5):
        sand(.8, .8, x, .3)


def palm():
    rnd.seed(4)
    path = [(0, 0, 0), (.25, 0, 3), (.1, 0, 6.5), (-.35, 0, 9.6), (-.5, 0, 11.6)]
    pts = curve(path, 4)
    sweep(pts, [.85-.42*i/(len(pts)-1) for i in range(len(pts))], "woodM", 9)
    for i in range(1, 12):
        k = i/12
        p = Vector(pts[int(k*(len(pts)-1))])
        torus(tuple(p), .84-.42*k, .11, "woodD", (0, -4, 0), 9, 5)
    for i in range(9):
        a = 40*i + rnd.uniform(-8, 8)
        d = 1 if i % 2 else .82
        with at((-.5, 0, 11.6), (0, 0, a), 1):
            spine = [(0, 0), (1.3*d, .85), (2.9*d, .75), (4.2*d, -.35), (5.0*d, -1.9)]
            rings = []
            for k, (x, z) in enumerate(spine):
                w = (.2, 1.0, 1.15, .8, .05)[k]
                rings.append([(x, -w, z-.34*w), (x, 0, z+.05), (x, w, z-.34*w), (x, 0, z-.1)])
            loft(rings, "leafA" if i % 3 else "leafB", 20)
            sweep([(x, 0, z+.06) for x, z in spine], [.09, .08, .07, .05, .02], "lettuce", 4)
    for a in (20, 140, 260):
        ball((-.5+.62*cos(rad(a)), .62*sin(rad(a)), 11.15), .48, "woodD", n=9)
    sand(2, .95), tuft(1.2, -.9, .15, 1.1, "leafB"), tuft(-1.1, 1, .15, .9, "leafA")


def tower():
    """Lifeguard on duty: nobody."""
    for x in (-2.8, 2.8):
        for y in (-2.6, 2.6):
            with at((x, y, 0), (y*-2.0, x*2.0, 0)):
                block(0, 0, 0, .55, .55, 5.2, "cream", .08)
    for s in (-1, 1):
        sweep([(s*2.8, -2.5, 1.0), (s*2.6, 2.4, 4.6)], .14, "cream", 5), sweep([(s*2.8, 2.5, 1.0), (s*2.6, -2.4, 4.6)], .14, "cream", 5)
    block(0, 0, 5, 6.8, 6.6, .4, "woodL", .08)
    block(0, .9, 5.4, 5.2, 3.9, 3.9, "red", .1), block(0, -1.07, 6.5, 3.6, .12, 1.7, "glaze", .06), block(0, -1.15, 6.3, 4, .35, .2, "cream", .04)
    block(0, -1.1, 8.35, 4.6, .12, .8, "cream", .04), words("LIFE GUESS", 0, -1.2, 8.75, .62, "red")
    with at((0, .5, 9.25), (6, 0, 0)):
        block(0, 0, 0, 6.6, 6, .35, "cream", .08), block(0, 0, .35, 6.2, 1.2, .1, "red")
    for i in range(5):
        block(0, -3.4-.16*i+.6, 4.6-1.05*i, 2, .5, .18, "woodM", .03)
    for s in (-1, 1):
        sweep([(s*1.05, -2.8, 5.2), (s*1.05, -3.6, 0)], .13, "cream", 5), sweep([(s*3.2, -3.1, 5.4), (s*3.2, -3.1, 6.6), (s*3.2, 3, 6.6)], .1, "cream", 5)
    torus((3.45, .8, 7.4), .75, .24, "orange", (0, 90, 0), 14, 7)
    for a in (45, 135, 225, 315):
        with at((3.45, .8, 7.4), (a, 0, 0)):
            block(0, .75, -.18, .52, .3, .36, "snow", .04)
    cyl((-2.9, 2.8, 10.4), .08, 2.6, "chrome", b=0, n=5), block(-2.0, 2.8, 10.7, 1.7, .06, .95, "red")


def rock():
    ico((-.3, .2, 1.7), (2.8, 2.3, 2.6), "stone", 2, .32, .6, angle=14, flat=True, seed=12), ico((2, -1.1, .8), (1.4, 1.2, 1.2), "stoneD", 1, .3, .8, angle=14, flat=True, seed=5)
    ico((-2.1, -1.3, .6), (1.1, .9, .8), "stoneD", 1, .3, .8, angle=14, flat=True, seed=8)
    for x, y, z, r in ((1.2, -1.75, 2.0, .42), (-1.4, -1.6, 2.3, .34), (.1, -1.9, 1.1, .3)):  # starfish hold on
        with at((x, y, z), (62, 0, 20*x)):
            pts = [((r if i % 2 == 0 else r*.42)*cos(rad(36*i+90)), (r if i % 2 == 0 else r*.42)*sin(rad(36*i+90))) for i in range(10)]
            plate(pts, .14, "orange" if x > 0 else "pink", b=.04, seg=1)
    for i in range(8):
        a = 45*i
        ball((-.3+2.75*cos(rad(a)), .2+2.2*sin(rad(a)), .35+.2*(i % 3)), .2, "ink" if i % 2 else "cream", n=7)
    with at((-.6, -.4, 4.15), (0, 0, 25)):  # a crab with a tie
        crab("red")


def crab(m, s=1.0):
    ball((0, 0, .42*s), (.72*s, .52*s, .38*s), m, n=11)
    for k in (-1, 1):
        cyl((k*.25*s, -.3*s, .95*s), .06*s, .5*s, m, b=0, n=5), ball((k*.25*s, -.32*s, 1.22*s), .16*s, "snow", n=8), ball((k*.25*s, -.45*s, 1.22*s), .08*s, "ink", n=6)
        sweep([(k*.6*s, -.2*s, .45*s), (k*1.1*s, -.5*s, .6*s), (k*1.15*s, -.8*s, .9*s)], [.12*s, .1*s, .12*s], m, 6), ball((k*1.15*s, -.9*s, 1.05*s), (.26*s, .2*s, .3*s), m, n=8)
        for i in range(3):
            sweep([(k*.5*s, (.0+.2*i)*s, .4*s), (k*1.05*s, (.05+.28*i)*s, .5*s), (k*1.25*s, (.05+.32*i)*s, 0)], .07*s, m, 4)
    print_on([(-.1*s, .1*s), (.1*s, .1*s), (.05*s, -.02*s), (.12*s, -.2*s), (0, -.3*s), (-.12*s, -.2*s), (-.05*s, -.02*s)], "navy", (0, -.53*s, .45*s))


def deck_chair():
    for x in (-1.7, 1.7):
        sweep([(x, -2.6, .2), (x, 2.2, 3.5)], .14, "woodL", 5), sweep([(x*.9, 2.2, .2), (x*.9, -1.6, 2.0)], .14, "woodM", 5)
    for y, z in ((-2.6, .25), (2.2, 3.45), (2.2, .25)):
        cyl((0, y, z), .13, 3.6, "woodM", (0, 90, 0), .03, 6)
    top = [(-2.4, .45), (-1.4, .55), (-.2, .95), (1, 2.1), (2.15, 3.45)]
    for i in range(6):
        x = -1.36+.544*i
        loft([[(x-.27, y, z), (x+.27, y, z), (x+.27, y+.05, z-.08), (x-.27, y+.05, z-.08)] for y, z in top], "blue" if i % 2 else "snow", 30)
    with at((.2, 1.7, 3.1), (48, 0, 0)):
        rbox((0, 0, 0), (2, .9, .4), "yellow", .2, .15)
    cyl((2, -1.2, .45), .3, .9, "orange", b=.06, n=9, r2=.36), sweep([(2, -1.2, .8), (2.15, -1.3, 1.4)], .04, "snow", 4)


def parasol_top(r, z, a, b, n=10):
    for i in range(n):
        a0, a1 = 360/n*i, 360/n*(i+1)
        mid = (a0+a1)/2
        loft([[(.05*cos(rad(a0)), .05*sin(rad(a0)), z+1.5), (.05*cos(rad(a1)), .05*sin(rad(a1)), z+1.5), (0, 0, z+1.42)],
              [(r*.6*cos(rad(a0)), r*.6*sin(rad(a0)), z+1.0), (r*.6*cos(rad(a1)), r*.6*sin(rad(a1)), z+1.0), (r*.58*cos(rad(mid)), r*.58*sin(rad(mid)), z+.9)],
              [(r*cos(rad(a0)), r*sin(rad(a0)), z), (r*cos(rad(a1)), r*sin(rad(a1)), z), (r*.95*cos(rad(mid)), r*.95*sin(rad(mid)), z-.06)]], a if i % 2 else b, 24)


def parasol():
    with at((0, 0, 0), (4, 0, 0)):
        cyl((0, 0, 3.7), .13, 7.4, "snow", b=.02, n=7), parasol_top(2.5, 6.4, "red", "snow"), ball((0, 0, 8.0), .2, "yellow", n=8)
    sand(1.3)
    block(-.9, -.9, .15, 1.6, 1.0, .1, "teal", .02, 12), ball((-.6, -.8, .5), (.34, .3, .3), "pink", n=9)


def sand_castle():
    ico((0, 0, .2), (3, 3, .5), "crust", 2, .1, 1.2, angle=30, seed=4)
    for x in (-1.7, 1.7):
        for y in (-1.7, 1.7):
            cyl((x, y, 1.5), .85, 2.6, "crust", b=.06, n=12, r2=.7)
            for a in range(0, 360, 72):
                block(x+.52*cos(rad(a)), y+.52*sin(rad(a)), 2.75, .3, .3, .36, "crust", .04, a)
    block(0, 0, .3, 3.2, 3.2, 1.7, "crust", .08), cyl((0, 0, 2.6), 1.05, 2.4, "crust", b=.06, n=13, r2=.85)
    for a in range(0, 360, 60):
        block(.66*cos(rad(a)), .66*sin(rad(a)), 3.75, .32, .32, .4, "crust", .04, a)
    print_on([(-.5, 0), (.5, 0), (.5, .6), (.3, .95), (-.3, .95), (-.5, .6)], "woodD", (0, -1.62, .35))
    for a in (40, 110, 200, 300):
        dot(1.05*cos(rad(a)), 1.05*sin(rad(a)), 2.7, .16, "snow", 7, (90, 0, a+90))
    cyl((0, 0, 4.3), .05, 1, "woodL", b=0, n=5), block(.36, 0, 4.45, .7, .05, .42, "red")
    with at((2.6, -2.2, .35), (50, 0, 30)):
        lathe([(0, 0), (.42, 0), (.58, .95), (.5, .95), (.36, .1), (0, .1)], "blue", n=11)


def beach_hut():
    block(0, 0, 0, 9.4, 5.2, .5, "woodM", .06)
    for i in range(9):
        block(-3.92+.98*i, 0, .5, .98, 4.8, 5.6, "teal" if i % 2 else "cream", .05)
    for s in (-1, 1):
        with at((s*2.62, 0, 6.9), (0, s*32, 0)):
            block(0, 0, 0, 6.3, 5.9, .35, "red", .06)
        block(s*2.6, -2.5, 2.6, 1.5, .12, 1.5, "g_warm", .04), block(s*2.6, -2.58, 3.3, 1.6, .08, .12, "snow"), block(s*2.6, -2.58, 2.55, .12, .08, 1.6, "snow")
    for y in (-2.38, 2.38):
        print_on([(-4.4, 0), (4.4, 0), (0, 2.75)], "cream", (0, y, 6.05), UPRIGHT if y < 0 else (90, 0, 180))
    block(0, -2.5, .5, 2.2, .16, 4.4, "navy", .05), ball((.8, -2.65, 2.6), .14, "brass", n=7), words("OCCUPIED", 0, -2.6, 3.9, .34, "g_yellow")
    torus((0, -2.55, 7.2), .55, .18, "orange", (90, 0, 0), 12, 6)


def ice_cart():
    block(0, 0, 1.2, 5.2, 2.9, 2.4, "pink", .16), block(0, 0, 3.55, 5.5, 3.2, .3, "cream", .08), words("BRAIN FREEZE", 0, -1.5, 2.45, .56, "cream")
    for s in (-1, 1):
        cyl((s*1.8, -1.5, .95), .9, .25, "snow", (90, 0, 0), .06, 13), cyl((s*1.8, 1.5, .95), .9, .25, "snow", (90, 0, 0), .06, 13), cyl((s*1.8, -1.65, .95), .3, .15, "red", (90, 0, 0), .04, 9)
    for i, m in enumerate(("pink", "cream", "mint", "coffee")):
        cyl((-1.8+1.2*i, -.3, 3.95), .5, .3, "chrome", b=.05, n=11), ico((-1.8+1.2*i, -.3, 4.1), (.42, .42, .32), m, 1, .1, 1, seed=i)
    for s in (-1, 1):
        cyl((s*2.4, .9, 5), .08, 3, "chrome", b=0, n=5)
    for i in range(8):
        with at((-2.36+.675*i, .5, 6.35), (16, 0, 0)):
            block(0, -.3, 0, .675, 3.6, .14, "snow" if i % 2 else "red", .03)
    with at((2.1, -.9, 3.85)):
        cyl((0, 0, .55), .08, 1.1, "crust", b=0, n=9, r2=.42), ico((0, 0, 1.35), (.5, .5, .45), "pink", 1, .1, 1, seed=3), ico((0, 0, 1.9), (.36, .36, .33), "cream", 1, .1, 1, seed=6), ball((0, 0, 2.25), .13, "red", n=7)


def row_boat():
    rows = []
    for t in (0, .1, .3, .55, .8, .94, 1):
        x = -6.8+13.6*t
        k = sin(pi*min(1, max(0, .08+t*.86)))**.5
        w, up = 2.3*k, 1.2*abs(t-.5)**2*2.6
        rows.append([(x, -w, 2.3+up), (x, -w*.8, .7+up*.6), (x, 0, .25+up*.7), (x, w*.8, .7+up*.6), (x, w, 2.3+up), (x, w*.88, 2.3+up), (x, w*.66, .95+up*.6), (x, 0, .6+up*.7), (x, -w*.66, .95+up*.6), (x, -w*.88, 2.3+up)])
    loft(rows, "blue", 34)
    for x in (-3.2, 0, 3.2):
        block(x, 0, 1.75, 1.1, 3.8, .2, "woodL", .04)
    for s in (-1, 1):
        sweep([(-6.4, s*.95, 2.9), (-3, s*2.15, 2.45), (0, s*2.32, 2.36), (3, s*2.15, 2.45), (6.4, s*.95, 2.9)], .14, "cream", 5)
    sweep([(-4.6, -1.2, 2.2), (3.6, 1.7, 2.9)], .1, "woodL", 5)
    with at((4.3, 1.95, 2.97), (0, -5, 19)):
        block(0, 0, -.05, 2, .7, .1, "woodM", .03)
    words("UNSINKABLE II", 0, -2.3, 1.45, .62, "cream")
    ico((-1.6, .2, .95), (1.6, .9, .25), "glazeL", 1), sand(1.6, 1, -4.5, 0), sand(1.6, 1, 4.5, 0)


def tiki_face(z, m, s=1.0):
    for k in (-1, 1):
        block(k*.32*s, -.72*s, z+.5*s, .42*s, .16, .34*s, "cream", .03), block(k*.32*s, -.82*s, z+.52*s, .16*s, .06, .2*s, "ink")
    block(0, -.8*s, z+.05*s, .3*s, .3, .5*s, m, .05), block(0, -.74*s, z-.4*s, .95*s, .14, .32*s, "ink", .03)
    for i in range(4):
        block((-.33+.22*i)*s, -.82*s, z-.34*s, .14*s, .06, .2*s, "cream")


def tiki_bar():
    for i in range(14):
        cyl((-6.2+.954*i, -1.6, 1.7), .46, 3.4, "woodL" if i % 3 else "tan", b=.06, n=8)
    block(0, -1.5, 3.4, 13.6, 2.3, .35, "woodD", .1)
    for x in (-6.2, 6.2):
        cyl((x, 1.4, 3.6), .36, 7.2, "woodM", b=.05, n=8)
        cyl((x, -1.5, 5.4), .3, 3.6, "woodM", b=.05, n=8)
        with at((x*.93, -2.0, 1.6)):
            cyl((0, 0, .3), .74, 3.0, "woodD", b=.08, n=9), tiki_face(.6, "woodD")
    for row, (y, z, l) in enumerate(((-2.7, 6.85, 14), (-1.3, 7.75, 13.4), (0, 8.5, 12.6))):
        for i in range(12):
            with at((-l/2+l/12*(i+.5), y+.4, z), (34, 0, rnd.uniform(-6, 6))):
                block(0, -.5, 0, l/12+.12, 2.2, .18, "crust" if (i+row) % 2 else "woodL", .03)
    with at((0, 1.3, 8.2), (-30, 0, 0)):
        block(0, .2, 0, 13.4, 2.6, .3, "woodL", .05)
    block(0, 1.9, 0, 13, .3, 5.6, "woodD", .05)
    for r in range(2):
        block(0, 1.5, 3.4+1.3*r, 12, .7, .14, "woodL")
        for i in range(9):
            cyl((-5.2+1.3*i, 1.45, 3.95+1.3*r), .22, .8, ("teal", "g_warm", "red", "violet", "yellow")[(i+r*2) % 5], b=.06, n=8), cyl((-5.2+1.3*i, 1.45, 4.5+1.3*r), .08, .3, "cream", b=.02, n=6)
    block(0, -2.8, 6.0, 5.6, .16, .95, "navy", .05), words("ONE DRINK LIMIT", 0, -2.9, 6.48, .52, "g_yellow")
    for x, m in ((-3, "orange"), (.6, "pink"), (3.6, "mint")):
        cyl((x, -1.9, 4.05), .24, .6, m, b=.04, n=9, r2=.32), sweep([(x, -1.9, 4.3), (x+.2, -2, 4.9)], .035, "red", 4)


def bar_stool():
    for a in range(45, 360, 90):
        sweep([(.75*cos(rad(a)), .75*sin(rad(a)), 0), (.4*cos(rad(a)), .4*sin(rad(a)), 2.5)], .13, "woodM", 6)
    torus((0, 0, 1.0), .62, .08, "woodL", n=10, k=5), cyl((0, 0, 2.7), 1.05, .5, "crust", b=.14, n=12), cyl((0, 0, 2.98), .8, .1, "red", b=.03, n=12)


def beach_ball():
    for i, m in enumerate(("red", "snow", "yellow", "snow", "blue", "snow")):
        lathe([(1.5*cos(rad(a)), 1.5+1.5*sin(rad(a))) for a in range(-90, 91, 18)], m, n=3, arc=60, start=60*i, angle=80)
    cyl((0, 0, 2.98), .26, .06, "snow", b=0, n=9)


def volley_net():
    for x in (-6.8, 6.8):
        cyl((x, 0, 3.7), .18, 7.4, "yellow", b=.03, n=7), sand(.75, 1, x, 0)
    for z in (4.2, 7.1):
        block(0, 0, z, 13.4, .1, .24, "snow", .02)
    for i in range(18):
        block(-6.4+.753*i, 0, 4.3, .07, .05, 2.9, "cream")
    for i in range(4):
        block(0, 0, 4.85+.58*i, 13.3, .05, .07, "cream")
    with at((2.6, -.05, 5.4), (90, 0, 0)):
        torus((0, 0, 0), .5, .06, "gunmetal", n=10, k=5)  # a hole the size of a ball
    for x, m in ((-4.4, "pink"), (-3.4, "teal")):  # somebody dries their towel
        block(x, -.08, 4.4, .95, .1, 2.7, m, .03)


def crab_pots():
    for x, y, z, a in ((-1.2, .2, 0, 4), (1.3, -.2, 0, -8), (0, .1, 2.0, 12)):
        with at((x, y, z), (0, 0, a)):
            for w in (-1.05, 1.05):
                for d in (-1.2, 1.2):
                    block(w, d, 0, .16, .16, 1.9, "woodD")
            for k in (0, 1.75):
                for d in (-1.2, 1.2):
                    block(0, d, k, 2.3, .16, .16, "woodM")
                for w in (-1.05, 1.05):
                    block(w, 0, k, .16, 2.5, .16, "woodM")
            for i in range(4):
                for d in (-1.2, 1.2):
                    block(-.66+.44*i, d, .1, .05, .05, 1.7, "teal")
                for w in (-1.05, 1.05):
                    block(w, -.72+.48*i, .1, .05, .05, 1.7, "teal")
            with at((0, 0, .1)):
                crab("orange" if z else "red", .85)
    cyl((1.9, -1.4, 2.0), .32, .9, "red", b=.1, n=9), cyl((1.9, -1.4, 2.0), .33, .3, "snow", b=0, n=9)


def tiki_torch():
    cyl((0, 0, 2.7), .26, 5.4, "woodL", b=.04, n=8)
    for z in (1, 2.4, 3.8):
        torus((0, 0, z), .27, .07, "woodD", n=8, k=5)
    lathe([(0, 5.1), (.35, 5.1), (.72, 6.2), (.6, 6.2), (0, 5.8)], "woodD", n=9)
    for r, h, m in ((.55, 1.5, "g_warm"), (.34, 1.1, "g_yellow")):
        with at((0, 0, 5.8), (0, 0, 30)):
            lathe([(0, -.05), (r, .3), (r*.75, h*.55), (0, h)], m, n=7)
    sand(1.05)


def pirate_barrels():
    def barrel(m="woodM"):
        lathe(soft([(0, 0), (.95, 0), (1.25, 1.3), (.95, 2.6), (0, 2.6)], .25), m, n=13)
        for z, r in ((.45, 1.1), (1.0, 1.24), (1.65, 1.24), (2.2, 1.1)):
            tube((0, 0, z-.08), r-.1, r+.03, .18, "gunmetal", b=.03, n=13)
    for x in (-1.45, 1.45):
        with at((x, 0, 0)):
            barrel()
            for k in range(3):
                block(-.28+.28*k, -1.31, 1.2, .14, .05, .36, "ink")
    with at((0, 1.3, 3.7), (90, 0, 0)):
        barrel("woodD")
    cyl((0, -1.45, 3.7), .18, .5, "brass", (90, 0, 0), .04, 7), block(0, -1.62, 3.75, .12, .12, .4, "brass")
    ball((0, -1.6, 3.1), (.1, .1, .16), "glazeL", n=6)


def shower():
    block(0, 0, 0, 3.2, 3.2, .3, "woodL", .06)
    for i in range(4):
        block(-1.2+.8*i, 0, .3, .1, 3, .04, "woodD")
    block(0, 1.3, .3, 1, .4, 7.9, "teal", .08), sweep([(0, 1.15, 7.4), (0, .8, 8.5), (0, -.3, 8.55), (0, -.4, 8.1)], .13, "chrome", 7), cyl((0, -.4, 8.0), .6, .22, "chrome", b=.05, n=11, r2=.35)
    for s in (-1, 1):
        cyl((s*.25, 1.0, 4), .16, .3, "red" if s < 0 else "blue", (90, 0, 0), .04, 8)
    block(0, 1.06, 4.9, 1.6, .08, 1.0, "cream", .03), words("SAND IS", 0, 1.0, 5.55, .27, "navy"), words("OURS", 0, 1.0, 5.16, .34, "red")
    for i in range(5):
        ball((-.3+.15*i, -.4, 7.3-.75*i), (.05, .05, .14), "glazeL", n=5)
    sand(.8, 1, 1.1, -1.2)


def shells():
    ico((0, 0, .1), (1.95, 1.95, .5), "crust", 2, .12, 1.2, angle=30, seed=9)
    with at((-.3, .3, .5), (24, 0, 20)):  # one big scallop
        for i in range(9):
            a = 20+17.5*i
            sweep([(0, 0, 0), (.95*cos(rad(a)), 0, .95*sin(rad(a))), (1.5*cos(rad(a)), -.1, 1.55*sin(rad(a)))], [.1, .2, .26], "pink" if i % 2 else "cream", 6)
    with at((1.05, -.6, .65), (0, 70, 30)):  # and a spiral that listens to you
        for i in range(8):
            r = .52*.78**i
            torus((0, 0, .42*i*(1-.045*i)), r*.7, r*.62, "tan" if i % 2 else "snow", n=9, k=6)
    ball((-1.0, -1.05, .55), .22, "snow", n=9), ball((.2, -1.2, .5), .16, "g_warm", n=8), tuft(1.2, 1.1, .3, .7, "leafB")


# On the walls and over them ------------------------------------------------------------------------------------------

def life_ring():
    torus((0, -.3, 0), 1.35, .42, "orange", (90, 0, 0), 18, 8)
    for a in (45, 135, 225, 315):
        with at((0, -.3, 0), (0, a, 0)):
            block(1.35, 0, -.35, .94, .92, .7, "snow", .1)
    sweep([(-1.1, -.3, 1.5), (0, -.35, 2.1), (1.1, -.3, 1.5)], .07, "cream", 5), ball((0, -.2, 2.15), .16, "brass", n=7)


def fish_net():
    for i in range(9):
        x = -4+i
        sweep([(x, -.12, 1.4-.5*sin(pi*i/8)), (x+.2*(i % 2), -.18, -.2-.9*sin(pi*i/8)), (x*.9, -.12, -1.0-1.0*sin(pi*i/8))], .045, "cream", 4)
    for k in range(6):
        sweep([(-4+8*t, -.16, 1.4-.5*k-(.45+.12*k)*sin(pi*t)) for t in (0, .25, .5, .75, 1)], .045, "cream", 4)
    for x, z, m in ((-2.6, .3, "orange"), (.4, -.8, "orange"), (2.4, .1, "teal")):
        ball((x, -.35, z), .32, m, n=9)
    with at((1.3, -.3, -.1), (90, 0, 15)):
        plate([((.6 if i % 2 == 0 else .25)*cos(rad(36*i+90)), (.6 if i % 2 == 0 else .25)*sin(rad(36*i+90))) for i in range(10)], .16, "red", b=.05, seg=1)
    for x in (-4, 4):
        ball((x, -.12, 1.5), .16, "woodD", n=7)


def snorkels():
    block(0, -.12, 1.0, 4.4, .24, .4, "woodM", .05)
    for x, m in ((-1.4, "yellow"), (0, "pink"), (1.4, "teal")):
        ball((x, -.2, .9), .12, "brass", n=6), torus((x, -.3, .35), .48, .1, "ink", (90, 0, 0), 10, 5)
        rbox((x, -.45, -.55), (1.1, .4, .7), m, .3, .1), block(x, -.68, -.42, .85, .05, .45, "glazeL", .05), sweep([(x+.55, -.4, -.7), (x+.72, -.45, -.2), (x+.72, -.4, .8)], .1, m, 6)


def wooden_fish():
    rows = [[(x, -.05, z*w) for z in (-1, 1)] + [(x, -.3, z*w*.6) for z in (1, -1)] for x, w in ((-2.6, .1), (-2, .55), (-1, .95), (.3, .85), (1.4, .32), (1.7, .28), (2.5, .85))]
    loft(rows, "teal", 30)
    for x in (-.9, -.2, .5):
        block(x, -.32, -.5, .22, .06, 1.0, "yellow")
    ball((-1.75, -.3, .2), (.24, .1, .24), "snow", n=9), ball((-1.75, -.38, .2), (.11, .06, .11), "ink", n=7), words("CATCH OF THE YEAR", .0, -.1, -1.35, .32, "cream")


def anchor():
    m = "gunmetal"
    cyl((0, -.25, .1), .16, 3.4, m, b=.04, n=8), torus((0, -.25, 2.05), .34, .1, m, (90, 0, 0), 11, 6), block(0, -.25, 1.2, 1.9, .24, .26, "woodM", .05)
    sweep([(-1.5, -.25, -.7), (-1.05, -.25, -1.4), (0, -.25, -1.75), (1.05, -.25, -1.4), (1.5, -.25, -.7)], [.12, .2, .24, .2, .12], m, 7)
    for s in (-1, 1):
        with at((s*1.5, -.25, -.65), (0, s*-20, 0)):
            cyl((0, 0, .1), .32, .55, m, b=0, n=4, r2=.02)
    sweep([(.1, -.35, 2.1), (.9, -.45, 1.2), (.2, -.5, .2), (-.6, -.45, -.6), (-.2, -.45, -1.5)], .09, "tan", 5)


def string_lights():
    for k in range(3):
        x0 = -6+4*k
        sweep([(x0+4*t, -.2, .5-.9*sin(pi*t)) for t in (0, .2, .4, .6, .8, 1)], .04, "ink", 4)
        for i in range(4):
            t = .13+.25*i
            ball((x0+4*t, -.25, .28-.9*sin(pi*t)), (.18, .18, .24), ("g_warm", "g_pink", "g_cyan", "g_yellow")[(i+k) % 4], n=8)
    for x in (-6, -2, 2, 6):
        block(x, -.12, .4, .2, .24, .3, "woodD", .03)


def palm_top():
    """Leaves of palms behind the wall, 14 wide. Two hundred of them, so they are cheap."""
    rnd.seed(8)
    for x, h, s in ((-4.6, 3.2, .8), (.3, 5.2, 1.0), (4.8, 2.6, .85)):
        sweep([(x, 0, 0), (x+.3, 0, h*.5), (x-.1, 0, h)], [.34, .28, .22], "woodD", 5)
        for i in range(6):
            with at((x-.1, 0, h), (0, 0, 60*i+rnd.uniform(-12, 12)), s):
                loft([[(0, -.12, 0), (0, 0, .08), (0, .12, 0)], [(1.7, -.75, .55), (1.7, 0, .95), (1.7, .75, .55)], [(3.7, -.04, -1.0), (3.7, 0, -.95), (3.7, .04, -1.0)]], "leafA" if i % 2 else "leafC", 20)


def dune_top():
    for i, (x, s, z) in enumerate(((-4.4, 3.2, .6), (.6, 3.8, 1.0), (5, 2.8, .5))):
        ico((x, 0, z-.4), (s, 2.1, 1.5), "crust", 1, .2, .9, angle=26, seed=i+2)
    for i in range(11):
        x = -6.4+1.28*i
        tuft(x, rnd.uniform(-.7, .7), .9+.7*sin(i*1.4)**2, 1.9, "leafB" if i % 2 else "moss", 3)
    for x in (-3.4, -1.2, 1, 3.2):
        with at((x, -1.2, .4), (0, rnd.uniform(-9, 9), 0)):
            block(0, 0, 0, .3, .2, 2.4, "woodL")
    sweep([(-3.4, -1.3, 2.3), (-1.2, -1.3, 1.9), (1, -1.3, 2.2), (3.2, -1.3, 1.9)], .06, "cream", 4)


MODELS = {
    "SurfBoard": loose_board,
    "SurfRack": piece(surf_rack, (10, 3, 8)), "LifeguardTower": piece(tower, (8, 8, 11.5)), "PalmTree": piece(palm), "BeachRock": piece(rock, (7, 6, 5)),
    "DeckChair": piece(deck_chair, (4, 6, 3.6)), "Parasol": piece(parasol, (5, 5, 8.2)), "SandCastle": piece(sand_castle, (6, 6, 4.8)), "BeachHut": piece(beach_hut, (10, 6, 9.5)),
    "IceCreamCart": piece(ice_cart, (6, 4, 7)), "RowBoat": piece(row_boat, (14, 5, 4)), "TikiBar": piece(tiki_bar, (14, 5, 9)), "BarStool": piece(bar_stool, (2.6, 2.6, 3)),
    "BeachBall": piece(beach_ball, (3, 3, 3)), "VolleyNet": piece(volley_net, (14, 1.6, 7.5)), "CrabPots": piece(crab_pots, (5, 4, 4.4)), "TikiTorch": piece(tiki_torch, (2.2, 2.2, 7)),
    "PirateBarrels": piece(pirate_barrels, (6, 4, 5.4)), "BeachShower": piece(shower, (3.4, 3.4, 9)), "ShellPile": piece(shells, (4, 4, 2.6)),
    "LifeRing": piece(life_ring, None, "wall"), "FishNet": piece(fish_net, None, "wall"), "Snorkels": piece(snorkels, None, "wall"), "WoodenFish": piece(wooden_fish, None, "wall"),
    "AnchorSign": piece(anchor, None, "wall"), "StringLights": piece(string_lights, None, "wall"),
    "PalmTop": piece(palm_top), "DuneTop": piece(dune_top),
}

if __name__ == "__main__":
    run(MODELS)
