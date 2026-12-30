"""Night castle: head office bought it for the parking. Z up, front -Y. Build with
BOSSDESK=assets/.local/CapsuleRun/Castle sh scripts/blender/boss_desk/make.sh build ../shop/castle.py
"""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on
from forest import dot, tuft, words


def flame(z, s=1.0, x=0, y=0):
    for r, h, m in ((.55, 1.5, "g_warm"), (.34, 1.05, "g_yellow")):
        with at((x, y, z), (0, 0, 25), s):
            lathe([(0, -.05), (r, .3), (r*.75, h*.55), (0, h)], m, n=7)


def cartwheel(x, y, r, w=.4, m="woodM"):
    with at((x, y, r), (0, 90, 0)):
        tube((0, 0, -w/2), r*.8, r, w, m, b=.05, n=14), cyl((0, 0, 0), r*.25, w*1.4, "gunmetal", b=.06, n=9)
        for a in range(0, 180, 45):
            with at((0, 0, 0), (0, 0, a)):
                block(0, 0, -w*.25, r*1.65, .2, w*.5, m)


def shield(x, y, z, s, m, sign, turn=0):
    pts = [(-1, 1), (0, 1.15), (1, 1), (.95, 0), (.6, -.8), (0, -1.3), (-.6, -.8), (-.95, 0)]
    with at((x, y, z), (0, 0, turn), s):
        plate([(a*1.12, b*1.12) for a, b in pts], .16, "gold", (0, .1, 0), UPRIGHT, .04, 1), plate(pts, .14, m, (0, 0, 0), UPRIGHT, .04, 1)
        if sign == "cross":
            block(0, -.17, -.95, .36, .06, 1.9, "cream"), block(0, -.17, .05, 1.7, .06, .36, "cream")
        elif sign == "mug":
            block(-.1, -.17, -.45, .8, .08, .9, "cream", .03), torus((.42, -.18, 0), .26, .07, "cream", (90, 0, 0), 9, 4)
        else:
            print_on([(-.9, .55), (-.9, .95), (.9, -.35), (.8, -.7)][::-1], "cream", (0, -.155, 0))


def catapult():
    """The frame only. Its arm is a piece of its own, because it swings: see CatapultArm."""
    for s in (-1, 1):
        block(s*2.3, 0, 1.0, .75, 9.4, .85, "woodM", .1)
        for y in (-3.4, 3.4):
            cartwheel(s*3.05, y, 1.25, .45, "woodL")
        sweep([(s*2.3, -3.0, 1.6), (s*2.2, -.45, 5.4)], .34, "woodM", 6), sweep([(s*2.3, 2.6, 1.6), (s*2.2, -.35, 5.4)], .34, "woodM", 6)
        block(s*2.3, -.4, 1.7, .6, .8, 3.9, "woodD", .08), cyl((s*2.72, -.4, 4.4), .5, .3, "gunmetal", (0, 90, 0), .06, 10)
    for y, m in ((-4.2, "woodD"), (0, "woodD"), (4.2, "woodD")):
        block(0, y, 1.05, 4.2, .7, .7, m, .08)
    block(0, -1.5, 6.5, 5.2, .7, .8, "woodD", .1), rbox((0, -1.15, 6.4), (2.2, .5, 1.0), "darkred", .2, .15)  # what the arm hits
    for s in (-1, 1):
        sweep([(s*2.2, -.6, 5.3), (s*2.2, -1.5, 6.8)], .3, "woodM", 6)
    cyl((0, 3.4, 2.2), .34, 5, "woodL", (0, 90, 0), .05, 9)
    for s in (-1, 1):
        for a in (0, 90):
            with at((s*2.95, 3.4, 2.2), (a, 0, 0)):
                block(0, 0, -.9, .16, .2, 1.8, "woodD")
    for k in range(4):
        torus((-.6+.4*k, 3.4, 2.2), .4, .12, "tan", (0, 90, 0), 9, 5)
    shield(0, -4.65, 1.5, .95, "red", "mug")
    for i, (x, y) in enumerate(((-1, -2.4), (.2, -2.7), (1.1, -2.1))):
        ico((x, y, 2.05), .5, "stoneD", 1, .15, 1, angle=20, flat=True, seed=i)


def arm():
    """The axle is at the origin, the spoon lies behind it (+Y)."""
    cyl((0, 0, 0), .32, 4.6, "gunmetal", (0, 90, 0), .05, 9)
    loft([[(-.38, -2.0, -.4), (.38, -2.0, -.4), (.38, -2.0, .4), (-.38, -2.0, .4)], [(-.34, 0, -.36), (.34, 0, -.36), (.34, 0, .36), (-.34, 0, .36)], [(-.24, 4.2, -.24), (.24, 4.2, -.24), (.24, 4.2, .24), (-.24, 4.2, .24)]], "woodL", 20)
    for y in (-.8, 1, 2.2, 3.4):
        block(0, y, -.42, .86-.09*abs(y), .24, .84-.07*abs(y), "tan", .05)
    lathe(soft([(0, -.35), (.8, -.2), (1.15, .5), (1.0, .5), (.7, 0), (0, -.1)], .15), "woodM", (0, 4.9, .1), n=13)
    block(0, -2.3, -1.5, 1.5, 1.2, 1.6, "gunmetal", .12), words("1 TON", 0, -2.93, -.7, .4, "g_yellow")
    return dict(ground=None)


def stones(r, z0, rows, per, m=("stone", "stoneD"), d=.7, h=.7):
    for k in range(rows):
        for i in range(per):
            a = 360/per*(i+.5*(k % 2))
            with at((0, 0, z0+h*k), (0, 0, a)):
                block(0, -r, 0, 2*r*math.tan(pi/per)*.96, d, h*.96, m[(i*3+k) % 5 == 0], .08)


def well():
    stones(2.3, 0, 4, 10), cyl((0, 0, .9), 2.0, 1.2, "ink", b=0, n=14), cyl((0, 0, 1.6), 1.95, .1, "glaze", b=0, n=14)
    stones(2.4, 2.8, 1, 10, ("stoneD", "stone"), 1.0, .4)
    for s in (-1, 1):
        block(s*2.35, 0, 2.6, .45, .55, 4.2, "woodM", .06)
        with at((0, s*1.05, 7.35), (s*-38, 0, 0)):
            for i in range(6):
                block(-2.5+i, 0, 0, .98, 3.0, .16, "woodD" if i % 2 else "woodM", .03)
    cyl((0, 0, 5.4), .22, 5.2, "woodL", (0, 90, 0), .04, 8), sweep([(2.7, 0, 5.4), (3.0, 0, 5.4), (3.0, -.7, 5.4)], .1, "gunmetal", 5)
    for k in range(4):
        torus((-.5+.3*k, 0, 5.4), .27, .09, "tan", (0, 90, 0), 8, 4)
    sweep([(0, -.25, 5.3), (0, -.3, 4.3)], .06, "tan", 4), lathe([(0, 3.2), (.5, 3.2), (.65, 4.2), (.55, 4.2), (.42, 3.35), (0, 3.35)], "woodL", (0, -.3, 0), n=11), torus((0, -.3, 4.2), .5, .05, "gunmetal", (90, 0, 0), 9, 4, 180)
    ball((.7, -.9, 1.75), .14, "g_yellow", n=6), ball((.25, -1.0, 1.75), .14, "g_yellow", n=6)  # something looks up


def king():
    """Crowned for being early."""
    m = "stone"
    block(0, 0, 0, 5.8, 5.8, .8, "stoneD", .12), block(0, 0, .8, 4.6, 4.6, 2.2, m, .12), block(0, 0, 3.0, 5, 5, .4, "stoneD", .1)
    block(0, -2.32, 1.3, 3.4, .08, 1.2, "brass", .02), words("KING KARL", 0, -2.38, 2.15, .38, "ink"), words("THE PUNCTUAL", 0, -2.38, 1.65, .28, "ink")
    lathe(soft([(0, 3.4), (1.7, 3.4), (1.35, 5.4), (1.15, 7.2), (1.4, 8.4), (.6, 9.1), (0, 9.1)], .3), m, n=13)
    loft([[(-1.9, .9, 3.4), (1.9, .9, 3.4), (1.9, 1.5, 3.4), (-1.9, 1.5, 3.4)], [(-1.4, .8, 6.5), (1.4, .8, 6.5), (1.4, 1.2, 6.5), (-1.4, 1.2, 6.5)], [(-1.2, .5, 8.7), (1.2, .5, 8.7), (1.2, .9, 8.7), (-1.2, .9, 8.7)]], "stoneD", 24)
    ball((0, 0, 9.9), (.85, .85, 1.0), m, n=11), ico((0, -.55, 9.3), (.65, .4, .85), "stoneD", 1, .2, 1.6, angle=20, seed=3)
    tube((0, 0, 10.4), .75, .95, .45, "gold", b=.05, n=11)
    for a in range(0, 360, 60):
        with at((0, 0, 0), (0, 0, a)):
            cyl((0, -.85, 11.1), .18, .7, "gold", b=0, n=5, r2=.03)
    sweep([(-1.1, 0, 8.3), (-1.8, -.5, 7.1), (-1.0, -1.5, 6.6)], [.42, .38, .3], m, 7), sweep([(1.1, 0, 8.3), (1.9, -.4, 7.2), (1.0, -1.5, 6.6)], [.42, .38, .3], m, 7)
    block(0, -1.75, 3.6, .4, .16, 3.4, "steel", .05), block(0, -1.75, 6.9, 1.5, .3, .3, "gold", .06), cyl((0, -1.75, 7.4), .14, .8, "gold", b=.03, n=7)
    ico((.9, .1, 8.9), (.5, .4, .28), "moss", 1, .3, 1.4, seed=3), ico((-1.4, -1.6, 3.5), (.8, .5, .25), "moss", 1, .3, 1.4, seed=6)
    with at((0, -1.05, 7.9)):  # his clock
        cyl((0, -.35, 0), .36, .12, "gold", (90, 0, 0), .03, 11), dot(0, -.42, 0, .27, "cream", 10)


def hay_cart():
    block(0, 0, 1.6, 6.8, 4, .35, "woodM", .06)
    for s in (-1, 1):
        with at((.4, s*2.35, 1.6), (90, 0, 0)):
            tube((0, 0, -.16), 1.28, 1.6, .32, "woodD", b=.05, n=14), cyl((0, 0, 0), .4, .5, "gunmetal", b=.06, n=9)
            for a in range(0, 180, 45):
                with at((0, 0, 0), (0, 0, a)):
                    block(0, 0, -.1, 2.7, .2, .2, "woodD")
        for i in range(4):
            block(-2.9+1.93*i, s*1.95, 1.9, .2, .16, 1.6, "woodM")
        block(0, s*1.95, 3.2, 6.6, .18, .24, "woodL", .03), sweep([(3.2, s*1.2, 1.8), (5.0, s*.9, .5)], .15, "woodM", 5)
    ico((-.3, 0, 3.4), (3.2, 1.9, 2.0), "crust", 2, .22, 2.2, angle=16, flat=True, seed=4), ico((-1, .1, 4.8), (1.8, 1.4, 1.3), "crust", 2, .25, 2.2, angle=16, flat=True, seed=8)
    rnd.seed(2)
    for i in range(14):
        a = rnd.uniform(0, 360)
        with at((-.3+2.9*cos(rad(a)), 1.75*sin(rad(a)), rnd.uniform(2.6, 4.2)), (rnd.uniform(-50, 50), rnd.uniform(-50, 50), a)):
            block(0, 0, 0, .07, .07, 1.0, "yellow")
    with at((1.6, -.6, 5.0), (12, 22, 0)):
        cyl((0, 0, .8), .1, 3.4, "woodL", b=0, n=6)
        for k in (-1, 0, 1):
            cyl((k*.28, 0, 2.9), .06, .9, "steel", b=0, n=5, r2=.02)
        block(0, 0, 2.4, .7, .1, .12, "steel")


def dummy():
    block(0, 0, 0, 2.6, 2.6, .35, "woodD", .06), cyl((0, 0, 1.6), .2, 2.8, "woodM", b=0, n=7)
    lathe(soft([(0, 2.4), (.8, 2.5), (1.0, 3.6), (.8, 4.7), (0, 4.9)], .3), "crust", n=11), ball((0, 0, 5.6), (.62, .6, .72), "tan", n=10)
    cyl((0, 0, 4.2), .2, 3.4, "woodM", (0, 90, 0), .04, 7)
    for s in (-1, 1):
        cyl((s*1.45, 0, 4.2), .34, .6, "crust", (0, 90, 0), .1, 9), block(s*.22, -.6, 5.68, .22, .06, .07, "ink"), block(s*.22, -.6, 5.6, .07, .06, .23, "ink")
    for z in (2.9, 4.4):
        torus((0, 0, z), .95-.1*(z > 4), .07, "darkred", n=11, k=4)
    dot(0, -1.02, 3.65, .5, "cream", 11), dot(0, -1.04, 3.65, .32, "red", 11), dot(0, -1.06, 3.65, .13, "cream", 8)
    with at((.35, -.9, 3.9), (70, 0, -12)):
        cyl((0, 0, .9), .05, 1.8, "woodL", b=0, n=5), block(0, 0, 1.4, .3, .04, .5, "red")
    block(0, -.2, 6.15, 1.3, 1.3, .16, "gunmetal", .05), lathe([(.6, 6.2), (.5, 6.6), (0, 6.75)], "gunmetal", n=10)


def weapon_rack():
    for s in (-1, 1):
        block(s*4.1, .5, 0, .45, 1.9, .4, "woodD", .06), block(s*4.1, .9, .3, .4, .4, 5.8, "woodM", .06)
    for z in (1.1, 4.7):
        block(0, .85, z, 8.6, .4, .5, "woodL", .06)
    for i, k in enumerate(("sword", "axe", "spear", "mop", "axe", "sword")):
        with at((-3.2+1.28*i, .35, .5), (-7, 0, 0)):
            if k == "sword":
                block(0, 0, .3, .42, .12, 3.9, "steel", .04), block(0, 0, 4.2, 1.3, .24, .24, "gold", .05), cyl((0, 0, 4.85), .13, 1.0, "darkred", b=0, n=7), ball((0, 0, 5.4), .2, "gold", n=7)
            elif k == "axe":
                cyl((0, 0, 2.9), .11, 5.8, "woodL", b=0, n=6), plate([(.1, .5), (.95, 1.0), (1.05, 0), (.95, -1.0), (.1, -.5)], .16, "steel", (0, .08, 5.0), UPRIGHT, .05, 1), plate([(-.1, -.4), (-.6, -.65), (-.6, .65), (-.1, .4)], .16, "steel", (0, .08, 5.0), UPRIGHT, .05, 1)
            elif k == "spear":
                cyl((0, 0, 3), .1, 6.0, "woodL", b=0, n=6), cyl((0, 0, 6.3), .26, .9, "steel", b=0, n=4, r2=.02), ico((0, 0, 5.8), (.24, .24, .2), "red", 1, .3, 2)
            else:
                cyl((0, 0, 3), .1, 5.6, "woodL", b=0, n=6), ico((0, 0, .45), (.5, .4, .5), "cream", 1, .4, 2.4, angle=20, seed=3)
    shield(0, .55, 3.6, .8, "navy", "band")


def target():
    for s in (-1, 1):
        with at((s*1.7, .9, 0), (12, s*-8, 0)):
            block(0, 0, 0, .3, .3, 5.6, "woodD", .05)
    with at((0, 1.6, 0), (-16, 0, 0)):
        block(0, 0, 0, .3, .3, 5.6, "woodD", .05)
    with at((0, -.2, 3.6), (80, 0, 0)):
        cyl((0, 0, 0), 2.4, .8, "crust", b=.15, n=18)
        for r, m in ((2.1, "cream"), (1.65, "ink"), (1.2, "blue"), (.78, "red"), (.36, "yellow")):
            cyl((0, 0, .42+.03*(2.2-r)), r, .05, m, b=0, n=17)
        for x, y, a in ((.2, .1, 8), (-1.0, .9, -14)):
            with at((x, y, .4), (a, a, 0)):
                cyl((0, 0, .95), .05, 1.9, "woodL", b=0, n=5), block(0, 0, 1.4, .34, .04, .5, "teal"), block(0, 0, 1.4, .04, .34, .5, "teal")
    with at((2.1, -.9, 2.0), (70, 0, 40)):  # this one missed
        cyl((0, 0, .9), .05, 1.8, "woodL", b=0, n=5)


def barrel(m="woodM", hoop="gunmetal", s=1.0, n=13):
    lathe(soft([(0, 0), (.95*s, 0), (1.25*s, 1.3*s), (.95*s, 2.6*s), (0, 2.6*s)], .25), m, n=n)
    for z, r in ((.45, 1.1), (1.0, 1.24), (1.65, 1.24), (2.2, 1.1)):
        tube((0, 0, (z-.08)*s), (r-.1)*s, (r+.03)*s, .18*s, hoop, b=.02, n=n)


def barrel_stack():
    for x in (-1.7, 1.2):
        with at((x, .1, 0)):
            barrel()
    with at((-.3, .2, 2.6)):
        barrel("woodD")
    cyl((1.2, .1, 2.68), .85, .1, "glaze", b=.02, n=12)
    with at((2.5, -1.0, 0), (0, 0, 20)):
        barrel("woodL", "brass", .55, 10)
    cyl((-1.7, -1.3, .9), .12, .5, "brass", (90, 0, 0), .03, 7), lathe([(0, 0), (.35, 0), (.35, .75), (.27, .75), (.27, .1), (0, .1)], "woodL", (-1.7, -1.7, 0), n=9), torus((-1.3, -1.7, .38), .2, .06, "woodL", (90, 0, 0), 8, 4)
    words("MEAD", -.3, -1.12, 3.95, .6, "cream"), words("(MOSTLY)", -.3, -1.12, 3.5, .28, "cream")


def market():
    block(0, -.8, 0, 9.2, 2.6, 2.6, "woodM", .08), block(0, -.9, 2.6, 9.7, 3.1, .25, "woodL", .06)
    for x in (-4.5, 4.5):
        for y, h in ((-2.1, 6.6), (2.1, 7.8)):
            block(x, y, 0, .32, .32, h, "woodD", .05)
    for i in range(8):
        with at((-4.4+1.257*i, 0, 7.5), (15, 0, 0)):
            block(0, 0, 0, 1.257, 5.2, .15, "violet" if i % 2 else "cream", .03), block(0, -2.55, -.7, 1.257, .1, .8, "violet" if i % 2 else "cream", .03)
    for i, (m, n) in enumerate((("red", 7), ("lettuce", 5), ("orange", 7), ("crust", 5))):
        x = -3.4+2.27*i
        with at((x, -1.2, 2.85), (14, 0, 0)):
            block(0, 0, 0, 2.0, 2.0, .35, "woodD", .05)
            for k in range(n):
                ball((-.6+.6*(k % 3), -.5+.55*(k//3), .5), (.33, .33, .3) if i != 3 else (.3, .5, .25), m, n=8)
    block(0, 1.9, 2.4, 8.6, .2, 4, "darkred", .03), block(0, -2.25, 1.0, 3.6, .1, 1.0, "cream", .03), words("NO DRAGONS", 0, -2.33, 1.5, .5, "darkred")
    for x in (-2.5, -.8, 1.4, 3.0):
        sweep([(x, .9, 7.0), (x, .9, 6.3)], .04, "tan", 4), ico((x, .9, 5.8), (.35, .35, .55), "tomato" if x < 0 else "crust", 1, .1, 1, seed=int(x*3+9))


def forge():
    block(0, .8, 0, 5.6, 3.2, 2.8, "brick", .1), block(0, .8, 2.8, 6, 3.5, .4, "stoneD", .08), block(0, 1.8, 3.2, 5.6, 1.2, 1.6, "brick", .08)
    loft([[(-2.8, -.6, 5.2), (2.8, -.6, 5.2), (2.8, 2.4, 5.2), (-2.8, 2.4, 5.2)], [(-1.0, .9, 7.2), (1.0, .9, 7.2), (1.0, 2.4, 7.2), (-1.0, 2.4, 7.2)], [(-.9, .9, 8.4), (.9, .9, 8.4), (.9, 2.4, 8.4), (-.9, 2.4, 8.4)]], "gunmetal", 20)
    for x in (-2.6, 2.6):
        block(x, -.5, 3.2, .3, .3, 2.1, "gunmetal", .04)
    print_on([(-1.2, 0), (1.2, 0), (1.2, 1.0), (.7, 1.6), (-.7, 1.6), (-1.2, 1.0)], "g_warm", (0, -.83, .4))
    ico((0, .5, 3.2), (1.7, .9, .4), "g_warm", 1, .4, 2.4, seed=3)
    for i in range(7):
        ico((-1.5+.5*i, .2+.3*(i % 2), 3.4), .28, "ink", 1, .3, 2, seed=i)
    with at((3.6, -.9, 0)):  # anvil
        cyl((0, 0, .7), .75, 1.4, "woodD", b=.1, n=9), block(0, 0, 1.4, .9, .8, .5, "gunmetal", .08), block(0, 0, 1.9, 1.7, .9, .5, "gunmetal", .08), cyl((-1.1, 0, 2.15), .06, .8, "gunmetal", (0, 90, 0), 0, 7, .26)
        block(.2, 0, 2.4, 1.5, .2, .1, "g_yellow", .02), sweep([(.9, -.2, 2.45), (1.2, -.9, 2.2)], .08, "woodL", 5), block(.75, 0, 2.42, .4, .7, .4, "steel", .05)
    with at((-3.6, .4, 0)):  # bellows
        barrel("woodL", "gunmetal", .75, 10), cyl((0, 0, 1.98), .6, .06, "glaze", b=0, n=10)
    words("SWORDS WHILE YOU WAIT", 0, -.85, 2.4, .32, "cream")


def feast():
    for x in (-5, 5):
        block(x, 0, 0, .6, 4, 2.9, "woodD", .1)
    block(0, 0, .9, 9.6, .4, .4, "woodD", .05), block(0, 0, 2.9, 13.4, 5, .4, "woodM", .1), block(0, 0, 3.3, 13.5, 1.6, .05, "darkred", .01)
    with at((0, 0, 3.35)):  # the roast
        cyl((0, 0, .1), 1.6, .2, "brass", b=.06, n=14), ball((0, 0, .85), (1.35, .85, .75), "crust", n=11)
        for s in (-1, 1):
            sweep([(s*.8, -.5, .9), (s*1.5, -.7, 1.1), (s*1.9, -.7, 1.3)], [.35, .2, .12], "crust", 7), ball((s*2.0, -.7, 1.35), .17, "cream", n=6)
        ball((-1.4, 0, 1.0), (.5, .42, .42), "crust", n=9), ball((-1.85, 0, .95), .22, "red", n=8)
    for i, x in enumerate((-5.4, -3.4, 3.2, 5.2)):
        for s in (-1, 1):
            cyl((x, s*1.7, 3.36), .65, .1, "steel", b=.03, n=11), lathe([(0, 3.3), (.24, 3.3), (.1, 3.6), (.3, 4.0), (.3, 4.3), (.22, 4.3), (0, 3.9)], "gold", (x+.95, s*1.5, 0), n=8)
            if (i+s) % 2:
                ico((x, s*1.7, 3.6), (.35, .3, .22), ("crust", "lettuce", "tomato", "cheese")[i], 1, .2, 2, seed=i)
    for x in (-4.4, 4.2):
        for k in (-.35, 0, .35):
            cyl((x+k, 0, 3.7+.1*(k == 0)), .1, .7, "cream", b=0, n=6), ball((x+k, 0, 4.15+.1*(k == 0)), (.07, .07, .14), "g_warm", n=5)
    for s in (-1, 1):
        block(0, s*2.75, 1.5, 12.4, .8, .24, "woodL", .05)
        for x in (-5.2, 0, 5.2):
            block(x, s*2.75, 0, .4, .6, 1.5, "woodD", .04)


def throne():
    """Comes with a performance review."""
    block(0, 0, 0, 5, 5, .6, "stoneD", .1), block(0, .2, .6, 4, 3.8, .4, "darkred", .06), block(0, .3, 1.0, 3.2, 3, 1.5, "gold", .1), rbox((0, .1, 2.5), (2.8, 2.7, .55), "darkred", .3, .2)
    block(0, 1.75, 2.5, 3.2, .6, 5.2, "gold", .1), rbox((0, 1.4, 3.1), (2.4, .3, 3.9), "darkred", .3, .12)
    for s in (-1, 1):
        block(s*1.5, .2, 2.5, .5, 2.8, 1.3, "gold", .1), ball((s*1.5, -1.3, 3.8), .42, "gold", n=9), cyl((s*1.6, 1.75, 8.0), .3, .9, "gold", b=0, n=6, r2=.04)
        for k in range(3):
            ball((s*.7, 1.2, 3.6+1.2*k), .12, "brass", n=6)
    loft([[(-1.6, 1.5, 7.7), (1.6, 1.5, 7.7), (1.6, 2.0, 7.7), (-1.6, 2.0, 7.7)], [(-.5, 1.5, 9.0), (.5, 1.5, 9.0), (.5, 2.0, 9.0), (-.5, 2.0, 9.0)]], "gold", 20)
    ball((0, 1.4, 8.2), .36, "g_red", n=9), ball((0, 1.75, 9.3), .3, "gold", n=8)
    with at((.2, -.2, 3.1), (0, 0, 14)):
        block(0, 0, 0, 1.2, 1.5, .07, "paper"), words("RESERVED", 0, -.76, .12, .2, "ink")


def banner_stand():
    cyl((0, 0, .2), 1.35, .4, "stoneD", b=.08, n=11), cyl((0, 0, 4.8), .14, 9.2, "woodM", b=0, n=7), cyl((0, 0, 9.35), .3, .7, "gold", b=0, n=5, r2=.03)
    cyl((0, 0, 8.6), .1, 2.7, "woodD", (0, 90, 0), .02, 6)
    rows = [[(x, -.24-.12*sin(x*2+z), z) for x in (-1.2, -.6, 0, .6, 1.2)] + [(x, -.14-.12*sin(x*2+z), z) for x in (1.2, .6, 0, -.6, -1.2)] for z in (8.5, 6.8, 5.0, 3.4)]
    loft(rows, "red", 30)
    for s in (-1, 1):
        loft([[(s*1.2, -.3, 3.4), (s*.1, -.3, 3.4), (s*.1, -.22, 3.4), (s*1.2, -.22, 3.4)], [(s*.68, -.3, 2.4), (s*.6, -.3, 2.4), (s*.6, -.22, 2.4), (s*.68, -.22, 2.4)]], "red", 30)
    with at((0, -.42, 6.0), (0, 0, 0)):
        block(-.1, 0, -.6, .9, .1, 1.1, "gold", .03), torus((.48, 0, -.05), .28, .08, "gold", (90, 0, 0), 9, 4)
        for k in range(3):
            sweep([(-.4+.3*k, 0, .7), (-.3+.3*k, 0, .95), (-.4+.3*k, 0, 1.25)], .05, "gold", 4)


def brazier():
    for a in (90, 210, 330):
        sweep([(1.3*cos(rad(a)), 1.3*sin(rad(a)), 0), (.55*cos(rad(a)), .55*sin(rad(a)), 1.6), (1.0*cos(rad(a)), 1.0*sin(rad(a)), 3.0)], .13, "gunmetal", 5)
    lathe([(0, 2.3), (.8, 2.5), (1.3, 3.4), (1.15, 3.4), (.7, 2.8), (0, 2.7)], "gunmetal", n=12)
    for i in range(6):
        a = 60*i
        block(.72*cos(rad(a)), .72*sin(rad(a)), 2.9, .5, .5, .5, "ink" if i % 2 else "woodD", .08, a)
    flame(3.1, 1.5), flame(3.1, .85, .55, -.35), flame(3.1, .8, -.5, .3)


def mantlet():
    for i in range(7):
        block(-3.3+1.1*i, 0, .3, 1.06, .4, 6.2-.5*abs(i-3)*.35, "woodM" if i % 2 else "woodL", .06)
    for z in (1.3, 4.6):
        block(0, .3, z, 7.6, .3, .5, "woodD", .05)
        for i in range(7):
            ball((-3.3+1.1*i, -.24, z+.25), .13, "gunmetal", n=6)
    for s in (-1, 1):
        sweep([(s*2.6, .4, 4.6), (s*2.6, 1.6, 0)], .18, "woodD", 5), cartwheel(s*3.5, .2, .7, .3, "woodD")
    for x, z, a in ((-1.4, 3.7, 6), (.7, 3.0, -8), (2.0, 4.3, 12), (-2.6, 2.4, -4)):
        with at((x, -.2, z), (84, a, 0)):
            cyl((0, 0, .7), .05, 1.4, "tan", b=0, n=5), block(0, 0, 1.0, .28, .04, .45, "red")
    print_on([(-.8, 0), (.8, 0), (.8, .5), (-.8, .5)], "ink", (0, -.215, 4.9))


def hay_bale():
    rbox((0, 0, 0), (4.6, 3.4, 2.6), "crust", .4, .3)
    for x in (-1.2, 1.2):
        block(x, 0, -.02, .16, 3.5, 2.68, "darkred", .04)
    rnd.seed(9)
    for i in range(16):
        with at((rnd.uniform(-2.2, 2.2), rnd.uniform(-1.6, 1.6), rnd.uniform(2.3, 2.6)), (rnd.uniform(-70, 70), rnd.uniform(-70, 70), 0)):
            block(0, 0, 0, .08, .08, .9, "yellow")
    ball((.6, .1, 2.95), (.75, .6, .55), "snow", n=10), ball((-.05, -.2, 3.35), (.36, .36, .4), "snow", n=9), cyl((-.4, -.32, 3.3), .1, .3, "orange", (0, -70, 25), 0, 5, .02), ico((-.05, -.2, 3.72), (.1, .22, .14), "red", 1, .2, 2), ball((-.2, -.52, 3.42), .06, "ink", n=5)  # it lives here


def stocks():
    for s in (-1, 1):
        block(s*3, 0, 0, .7, 1.4, .5, "woodD", .08), block(s*3, 0, .4, .55, .55, 5.4, "woodD", .08)
    block(0, 0, 3.0, 5.6, .45, 1.15, "woodM", .06), block(0, 0, 4.22, 5.6, .45, 1.15, "woodL", .06)
    for x, r in ((-1.7, .34), (0, .62), (1.7, .34)):
        cyl((x, 0, 4.18), r, .5, "ink", (90, 0, 0), 0, 12), torus((x, -.24, 4.18), r, .07, "woodD", (90, 0, 0), 12, 4)
    block(2.55, -.3, 3.9, .5, .3, .6, "brass", .05), torus((2.55, -.3, 4.6), .2, .06, "steel", (90, 0, 0), 9, 4)
    block(0, -.2, 5.4, 4.6, .2, .8, "cream", .04), words("LATE TWICE", 0, -.32, 5.8, .52, "darkred")
    for x, y, m in ((-1.2, -.9, "tomato"), (.7, -1.1, "tomato"), (.1, -.7, "lettuce")):
        ico((x, y, .2), (.4, .35, .2), m, 1, .3, 2, seed=int(x*5+9))
    block(0, .1, 0, 2.6, 1.2, 1.0, "woodM", .06)


def sacks():
    for x, y, z, s, a in ((-1.6, .3, 0, 1.15, 10), (1.4, .2, 0, 1.2, -14), (0, -.9, 0, 1.0, 30), (0, .5, 1.7, 1.05, -5)):
        with at((x, y, z), (0, 0, a), s):
            lathe(soft([(0, 0), (1.15, .05), (1.3, .9), (.95, 1.7), (.32, 1.95), (.5, 2.3), (.25, 2.3), (0, 2.1)], .3), "tan", n=11), torus((0, 0, 1.95), .34, .08, "darkred", n=9, k=4)
    words("GRAIN", -.1, -2.08, 1.0, .4, "woodD")
    ico((2.2, -1.2, .1), (.8, .6, .2), "yellow", 1, .3, 2, seed=4)


def cannon_balls():
    block(0, 0, 0, 3.8, 3.8, .35, "woodD", .06)
    for s in (-1, 1):
        block(s*1.8, 0, .3, .25, 3.8, .35, "woodM", .04), block(0, s*1.8, .3, 3.8, .25, .35, "woodM", .04)
    for row, z in ((3, .9), (2, 1.72), (1, 2.54)):
        for i in range(row):
            for j in range(row):
                ball(((i-(row-1)/2)*1.12, (j-(row-1)/2)*1.12, z), .56, "ink" if (i+j+row) % 4 else "charcoal", n=9)


# On the walls and over them ------------------------------------------------------------------------------------------

def wall_torch():
    block(0, -.1, -1.2, .9, .2, 1.6, "gunmetal", .05), sweep([(0, -.1, -.8), (0, -.8, -.9), (0, -1.0, -.3)], .12, "gunmetal", 6)
    with at((0, -1.0, -.6), (10, 0, 0)):
        cyl((0, 0, 0), .16, 1.7, "woodD", b=0, n=7), torus((0, 0, .55), .32, .08, "gunmetal", n=9, k=4), cyl((0, 0, .85), .3, .5, "ink", b=.05, n=8, r2=.38), flame(1.0, .95)


def knight_shield():
    for s in (-1, 1):
        with at((0, -.12, 0), (0, s*38, 0)):
            block(0, 0, -2.4, .34, .1, 3.8, "steel", .03), block(0, 0, 1.4, 1.2, .2, .22, "gold", .04), cyl((0, 0, 2.0), .11, 1.0, "darkred", b=0, n=6), ball((0, 0, 2.55), .17, "gold", n=7)
    shield(0, -.32, 0, 1.5, "navy", "cross")


def royal_banner():
    cyl((0, -.2, 3.1), .13, 4.4, "woodD", (0, 90, 0), .03, 7)
    rows = [[(x, -.24-.14*sin(x*1.7+z*.8), z) for x in (-1.8, -.9, 0, .9, 1.8)] + [(x, -.12-.14*sin(x*1.7+z*.8), z) for x in (1.8, .9, 0, -.9, -1.8)] for z in (3.0, 1.2, -.6, -2.4)]
    loft(rows, "darkred", 30)
    for x in (-1.2, 0, 1.2):
        loft([[(x-.6, -.28, -2.4), (x+.6, -.28, -2.4), (x+.6, -.18, -2.4), (x-.6, -.18, -2.4)], [(x-.05, -.28, -3.3), (x+.05, -.28, -3.3), (x+.05, -.18, -3.3), (x-.05, -.18, -3.3)]], "gold", 30)
    with at((0, -.45, .6)):  # a lion with a necktie
        ico((0, 0, .5), (.95, .14, .95), "gold", 1, .3, 2.4, seed=3), ball((0, -.12, .45), (.55, .12, .6), "yellow", n=9), print_on([(-.16, -.3), (.16, -.3), (.1, -.5), (.24, -1.3), (0, -1.6), (-.24, -1.3), (-.1, -.5)][::-1], "blue", (0, -.13, 0))
        for s in (-1, 1):
            ball((s*.2, -.25, .6), .07, "ink", n=5)


def arrow_slit():
    for z, w in ((-1.9, 1.0), (1.3, 1.0)):
        block(0, -.15, z, 2.6, .3, .7, "stone", .08)
    for s in (-1, 1):
        for k in range(3):
            block(s*(.85+.12*(k % 2)), -.15, -1.2+.84*k, .95, .3, .8, "stone" if k % 2 else "stoneD", .08)
    label(0, -.04, 0, .9, 2.7, "ink")
    for s in (-1, 1):
        ball((s*.17, -.08, .4), (.09, .04, .07), "g_yellow", n=6)


def chain_hook():
    block(0, -.1, 1.6, 1.2, .2, 1.0, "gunmetal", .06), torus((0, -.3, 1.7), .3, .09, "gunmetal", (0, 90, 0), 9, 5)
    for i in range(6):
        with at((0, -.35, 1.2-.5*i), (0, 0, 90*(i % 2))):
            torus((0, 0, 0), .24, .08, "gunmetal", (90, 0, 0), 8, 4)
    torus((0, -.35, -2.1), .62, .13, "gunmetal", (90, 0, 0), 12, 5), ball((.55, -.35, -2.5), .14, "rubber", n=6)


def battlement():
    """Goes on a wall: 14 wide. Two hundred of them, so they are cheap."""
    block(0, 0, 0, 14, 3, 1.6, "stone")
    for i in range(4):
        block(-5.25+3.5*i, 0, 1.6, 2.1, 3, 2.2, "stone" if i % 2 else "stoneD"), block(-5.25+3.5*i, 0, 3.8, 2.4, 3.3, .35, "stoneD")
    for i in range(4):
        label(-5+3.2*i, -1.53, .75+.3*(i % 2), 1.3, .6, "stoneD")


def turret_top():
    battlement()
    cyl((0, 0, 5), 3.2, 10, "stone", b=0, n=12), cyl((0, 0, 9.4), 3.7, 1.2, "stoneD", b=0, n=12), cyl((0, 0, 12.6), 3.9, 5.2, "navy", b=0, n=12, r2=.05)
    for a in range(0, 360, 90):
        with at((0, 0, 0), (0, 0, a)):
            print_on([(-.5, 0), (.5, 0), (.5, 1.4), (0, 2.0), (-.5, 1.4)], "g_warm" if a % 180 == 0 else "ink", (0, -3.24, 6))
    cyl((0, 0, 16.2), .07, 2.4, "gold", b=0, n=4)
    for y, r in ((-.02, UPRIGHT), (.02, (90, 0, 180))):
        print_on([(0, 0), (1.9, .45), (0, .95)] if y < 0 else [(0, 0), (0, .95), (-1.9, .45)][::-1], "red", (0, y, 16.3), r)


MODELS = {
    "CatapultArm": arm,
    "Catapult": piece(catapult, (7, 10, 8)), "StoneWell": piece(well, (6, 6, 8.6)), "KingStatue": piece(king, (6, 6, 12.5)), "HayCart": piece(hay_cart, (9, 6, 7.6)),
    "TrainingDummy": piece(dummy, (3.4, 3, 6.6)), "WeaponRack": piece(weapon_rack, (9, 3, 7)), "ArcheryTarget": piece(target, (5, 3.4, 6.2)), "BarrelStack": piece(barrel_stack, (6, 4, 5.4)),
    "MarketStall": piece(market, (10, 5, 9)), "SmithForge": piece(forge, (9, 5, 8.4)), "FeastTable": piece(feast, (14, 6, 5)), "ThroneSeat": piece(throne, (5, 5, 9.6)),
    "BannerStand": piece(banner_stand, (3, 3, 9.6)), "IronBrazier": piece(brazier, (3, 3, 5.6)), "Mantlet": piece(mantlet, (8, 3, 6.8)), "HayBale": piece(hay_bale, (5, 4, 3.8)),
    "Stocks": piece(stocks, (7, 3, 6)), "SupplySacks": piece(sacks, (6, 4, 4)), "CannonBalls": piece(cannon_balls, (4, 4, 3.2)),
    "WallTorch": piece(wall_torch, None, "wall"), "KnightShield": piece(knight_shield, None, "wall"), "RoyalBanner": piece(royal_banner, None, "wall"), "ArrowSlit": piece(arrow_slit, None, "wall"), "ChainHook": piece(chain_hook, None, "wall"),
    "Battlement": piece(battlement), "TurretTop": piece(turret_top),
}

if __name__ == "__main__":
    run(MODELS)
