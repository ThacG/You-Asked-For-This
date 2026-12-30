"""Night museum: everything head office ever took and never gave back. Z up, front -Y. Build with
BOSSDESK=assets/.local/CapsuleRun/Museum sh scripts/blender/boss_desk/make.sh build ../shop/museum.py
"""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on
from forest import dot, words

BONE = "cream"


def plinth(w, d, h, m="stone"):
    block(0, 0, 0, w, d, .35, "stoneD", .06), block(0, 0, .35, w*.86, d*.86, h-.65, m, .05), block(0, 0, h-.3, w*.96, d*.96, .3, "stoneD", .06)


def plaque(y, z, t, w=1.6, size=.22, m="brass"):
    block(0, y, z-.2, w, .06, .42, m, .02), words(t, 0, y-.05, z, size, "ink")


def bust(m="ceramic", nose=1):
    """A great man, says the sign."""
    loft([[(-1.0, .3, 0), (1.0, .3, 0), (.8, -.45, 0), (-.8, -.45, 0)], [(-1.15, .35, .75), (1.15, .35, .75), (.7, -.55, .8), (-.7, -.55, .8)], [(-.45, .3, 1.2), (.45, .3, 1.2), (.35, -.3, 1.2), (-.35, -.3, 1.2)]], m, 40)
    cyl((0, 0, 1.4), .36, .6, m, b=.03, n=9), ball((0, -.05, 2.2), (.62, .68, .82), m, n=12)
    if nose:
        with at((0, -.68, 2.15), (18, 0, 0)):
            block(0, 0, -.15, .2, .3, .42, m, .05)
    for s in (-1, 1):
        ball((s*.25, -.6, 2.36), (.14, .08, .09), "stoneD", n=7), block(s*.25, -.66, 2.48, .34, .16, .1, m, .03)
    block(0, -.62, 1.82, .4, .12, .07, "stoneD")
    ico((0, .15, 2.65), (.7, .72, .5), m, 1, .35, 2.4, angle=22, seed=4)


def bust_plinth():
    plinth(2.9, 2.9, 3.8)
    plaque(-1.27, 2.4, "MR. SMITH", 1.7, .26)
    with at((0, .1, 3.8)):
        bust()


def glass(w, d, z, h, m="gold"):
    """A case: edges only, and one pale line of light that says glass."""
    for x in (-w/2, w/2):
        for y in (-d/2, d/2):
            block(x, y, z, .16, .16, h, m, .02)
    for q in (z, z+h-.14):
        for y in (-d/2, d/2):
            block(0, y, q, w, .16, .14, m)
        for x in (-w/2, w/2):
            block(x, 0, q, .16, d, .14, m)
    for k in (0, .5):
        print_on([(-w*.34+k, z+h*.2), (-w*.34+k+.2, z+h*.2), (-w*.34+k+h*.34+.2, z+h*.86), (-w*.34+k+h*.34, z+h*.86)], "snow", (0, -d/2-.01, 0))


def glass_case():
    plinth(4.6, 4.6, 2.4, "teal"), glass(4.2, 4.2, 2.4, 4.0), block(0, 0, 6.4, 4.5, 4.5, .4, "gold", .08)
    block(0, 0, 6.32, 3.6, 3.6, .08, "g_warm"), cyl((0, 0, 2.6), 1.0, .4, "darkred", b=.1, n=13)
    # an ancient mug
    with at((0, 0, 2.8), (0, 0, -25)):
        lathe(soft([(0, 0), (.62, 0), (.8, .5), (.62, 1.5), (.72, 1.8), (.6, 1.8), (.5, .3), (0, .3)], .1), "crust", n=13), torus((.86, 0, 1.0), .36, .11, "crust", (90, 0, 0), 11, 6), block(-.05, -.76, .55, .5, .06, .55, "darkred", .01, 0)
    plaque(-2.02, 1.5, "FIRST COFFEE MUG", 3.2, .28)


def long_case():
    plinth(9.6, 3.7, 2.6, "teal"), glass(9.2, 3.3, 2.6, 2.1), block(0, 0, 2.6, 9, 3.2, .1, "darkred")
    block(0, 1.55, 4.45, 9, .14, .12, "g_warm")
    with at((-3.2, 0, 2.7), (0, 0, 14)):  # a sword nobody dares to polish
        block(0, 0, .15, .3, 2.0, .1, "steel", .03), block(0, .95, .1, 1.0, .18, .2, "gold", .05), cyl((0, 1.3, .2), .1, .6, "darkred", (90, 0, 0), .02, 7)
    with at((-1.0, 0, 2.7)):  # crown
        tube((0, 0, 0), .6, .74, .35, "gold", b=.03, n=13)
        for a in range(0, 360, 60):
            with at((0, 0, .3), (0, 0, a)):
                with at((.67, 0, 0)):
                    cyl((0, 0, .22), .14, .5, "gold", b=0, n=5, r2=.02), ball((0, 0, .5), .1, "g_red" if a % 120 else "g_cyan", n=6)
    with at((1.2, 0, 2.7), (0, 0, -20)):  # a stapler from the bronze age
        block(0, 0, 0, .5, 1.7, .16, "copper", .04)
        with at((0, .7, .2), (-10, 0, 0)):
            block(0, -.75, 0, .5, 1.7, .3, "copper", .08)
    for i, (x, y) in enumerate(((3.0, -.5), (3.6, .4), (2.6, .5), (3.9, -.6))):
        cyl((x, y, 2.75), .3, .1, "gold", b=.03, n=11), dot(x, y, 2.81, .17, "brass", 8, (0, 0, 0))
    for x, t in ((-3.2, "SWORD"), (-1.0, "CROWN"), (1.2, "STAPLER"), (3.3, "PETTY CASH")):
        with at((x, 0, 0)):
            plaque(-1.62, 2.0, t, 1.7, .25)


def dinosaur():
    """A small one with a lot of confidence. Its shadow is bigger."""
    block(0, 0, 0, 13.6, 6.4, .6, "stoneD", .1), block(0, 0, .6, 13, 5.8, .16, "crust", .03), block(0, -3.25, .1, 4.4, .1, .46, "brass", .02), words("LUNCH BREAK, 66 MILLION BC", 0, -3.33, .33, .22, "ink")
    m = BONE
    spine = curve([(6.6, 0, 4.6), (4.2, 0, 4.4), (2.0, 0, 5.4), (-.5, 0, 6.1), (-2.6, 0, 7.3), (-3.9, 0, 8.7)], 5)
    sweep(spine, [.12+.26*min(1, i/9) for i in range(len(spine))], m, 6)
    for i in range(1, len(spine), 1):
        x, y, z = spine[i]
        block(x, 0, z+.18, .2, .22, .28+.5*min(1, i/10), m, .04)
    for i in range(8):  # ribs
        t = 1.6-.55*i
        z = 5.55+.12*i
        r = 1.0+.5*sin(pi*(i+1)/9)
        for s in (-1, 1):
            sweep([(t, 0, z), (t-.15, s*r*.85, z-.35), (t-.3, s*r, z-1.4), (t-.45, s*r*.45, z-2.2)], [.15, .15, .13, .08], m, 5)
    ball((2.6, 0, 5.0), (1.1, .8, .7), m, n=9)
    for s in (-1, 1):
        sweep([(2.5, s*.7, 4.9), (1.3, s*1.0, 3.5), (2.7, s*1.0, 1.9), (1.9, s*1.0, .95)], [.38, .28, .22, .24], m, 7)
        for k in (-1, 0, 1):
            sweep([(1.9, s*1.0, .95), (.9, s*1.0+k*.35, .85), (.5, s*1.0+k*.42, .78)], [.16, .13, .04], m, 5)
        sweep([(-1.9, s*.9, 5.9), (-2.5, s*1.0, 5.1), (-3.2, s*.9, 5.4)], [.16, .13, .08], m, 5)
    with at((-4.5, 0, 9.0), (0, -8, 0)):  # skull, jaw open
        rows = [[(x, -w, z0), (x, w, z0), (x, w*.8, z1), (x, -w*.8, z1)] for x, w, z0, z1 in ((.7, .75, -.3, .95), (-.3, .85, -.35, 1.15), (-1.5, .62, -.3, .75), (-2.3, .42, -.25, .4))]
        loft(rows, m, 30)
        with at((.5, 0, -.35), (0, -20, 0)):
            loft([[(x, -w, z0), (x, w, z0), (x, w*.9, z1), (x, -w*.9, z1)] for x, w, z0, z1 in ((.1, .6, -.4, .1), (-1.4, .52, -.35, 0), (-2.5, .34, -.3, 0))], m, 30)
            for i in range(5):
                for s in (-1, 1):
                    cyl((-.8-.36*i, s*(.5-.03*i), .16), .09, .36, "snow", b=0, n=4, r2=.01)
        for i in range(6):
            for s in (-1, 1):
                cyl((-.6-.32*i, s*(.72-.055*i), -.45), .02, .4, "snow", b=0, n=4, r2=.1)
        for s in (-1, 1):
            ball((-.3, s*.78, .55), (.34, .12, .3), "ink", n=9), ball((-1.9, s*.44, .3), (.15, .08, .1), "ink", n=6)
    for x, h in ((3.6, 4.0), (-1.6, 5.8)):
        cyl((x, 0, .7+h/2), .1, h, "gunmetal", b=0, n=5)


def mammoth():
    """It is stuffed. Mostly."""
    block(0, 0, 0, 11.6, 6.6, .5, "stoneD", .1), block(0, 0, .5, 11, 6, .14, "snow", .03)
    ico((1.4, 0, 5.0), (3.6, 2.4, 2.6), "bark", 2, .16, 1.3, angle=26, flat=True, seed=3), ico((-.4, 0, 6.6), (1.9, 1.7, 1.5), "bark", 2, .16, 1.3, angle=26, flat=True, seed=6)
    ico((-2.9, 0, 6.3), (1.75, 1.6, 1.9), "bark", 2, .16, 1.3, angle=26, flat=True, seed=9), ico((-2.8, 0, 8.0), (.9, .9, .7), "woodD", 1, .25, 1.4, angle=26, flat=True, seed=2)
    for x in (-1.2, 3.6):
        for s in (-1, 1):
            cyl((x, s*1.35, 1.9), .85, 2.8, "bark", b=.12, n=9, r2=.95)
            for k in (-1, 0, 1):
                ball((x-.7, s*1.35+k*.4, .85), (.2, .2, .22), "cream", n=6)
    sweep([(-4.2, 0, 6.0), (-5.0, 0, 4.6), (-4.9, 0, 2.9), (-5.4, 0, 2.0), (-5.7, 0, 2.4)], [.7, .52, .4, .3, .22], "bark", 9)
    for s in (-1, 1):
        sweep([(-3.9, s*.85, 5.2), (-4.9, s*1.5, 3.6), (-5.6, s*1.7, 3.4), (-5.8, s*1.3, 4.6)], [.3, .26, .2, .05], BONE, 7)
        ico((-2.3, s*1.6, 6.4), (.7, .3, .95), "woodD", 1, .1, 1, angle=30, seed=4), ball((-4.2, s*.9, 6.7), .17, "ink", n=7), ball((-4.28, s*.92, 6.76), .06, "snow", n=5)
    sweep([(5.0, 0, 5.4), (5.5, 0, 4.4), (5.4, 0, 3.4)], [.16, .1, .2], "woodD", 5)
    for i in range(9):  # the seam
        block(-.9+.55*i, -2.42+.12*abs(i-4)*.6, 4.6, .3, .1, .08, "cream", 0, 0)
    words("DO NOT RIDE", 0, -3.36, .25, .34, "g_yellow")


def rope():
    for x in (-3.8, 0, 3.8):
        cyl((x, 0, .14), .62, .28, "brass", b=.1, n=12), cyl((x, 0, 1.7), .12, 3, "brass", b=.02, n=8), ball((x, 0, 3.25), .22, "brass", n=9)
    for a in (-3.8, 0):
        sweep([(a+3.8*t, 0, 2.95-.95*sin(pi*t)) for t in (0, .16, .33, .5, .67, .84, 1)], .16, "darkred", 7)
    with at((-1.9, -.2, 1.35)):
        block(0, 0, 0, 1.3, .06, .8, "cream", .02), words("NO", 0, -.05, .42, .5, "red")


def bench():
    for x in (-3.2, 3.2):
        block(x, 0, 0, .5, 2.4, 1.7, "woodD", .08)
    block(0, 0, 1.6, 7.6, 2.8, .3, "woodD", .08)
    for i in range(4):
        rbox((-2.75+1.83*i, 0, 1.85), (1.8, 2.7, .7), "darkred", .3, .22), ball((-2.75+1.83*i, 0, 2.5), (.14, .14, .08), "brass", n=7)


def coffin(m="gold"):
    """Its lid is not quite closed. It was yesterday."""
    out = [(-.95, -3.9), (.95, -3.9), (1.5, -3.2), (1.75, 1.0), (1.3, 1.9), (1.25, 3.4), (.7, 4.1), (-.7, 4.1), (-1.25, 3.4), (-1.3, 1.9), (-1.75, 1.0), (-1.5, -3.2)]
    block(0, 0, 0, 4.4, 8.6, .5, "stoneD", .08)
    plate([(x*1.15, y) for x, y in out], 1.7, "crust", (0, 0, .5), b=.1, seg=1), plate([(x*1.02, y*.96) for x, y in out], .05, "ink", (0, 0, 2.2), b=0)
    with at((.45, .1, 2.35), (0, 0, -7)):
        plate([(x*1.15, y) for x, y in out], .8, m, b=.35, seg=2)
        for i in range(5):
            y = -2.9+1.0*i
            block(0, y, .72, 2.6-.1*(4-i), .4, .14, "blue" if i % 2 else "darkred", .04)
        ball((0, 2.75, .7), (.8, .85, .6), m, n=12)
        for i in (-1, 1):
            loft([[(i*.7, 3.6, .5), (i*1.2, 3.0, .5), (i*1.25, 1.7, .5), (i*.6, 1.7, .5)], [(i*.65, 3.4, .95), (i*1.0, 2.9, .95), (i*1.05, 1.8, .95), (i*.6, 1.8, .95)]], "blue", 30)
            ball((i*.3, 2.75, 1.22), (.17, .1, .08), "ink", n=7), sweep([(i*.95, 1.3, .8), (0, .9, 1.15), (-i*.45, 1.25, 1.15)], .16, m, 6)
        block(0, 2.05, .9, .24, .5, .4, "blue", .05)
    for i in range(4):  # fingers
        sweep([(-1.62, .4+.24*i, 2.2), (-1.95, .4+.24*i, 2.35), (-2.05, .4+.24*i, 1.95)], .09, "cream", 5)


def totem():
    cyl((0, 0, .25), 1.9, .5, "stoneD", b=.08, n=12)
    for i, (m, eye) in enumerate((("red", "yellow"), ("teal", "cream"), ("yellow", "red"))):
        z = .5+3.1*i
        cyl((0, 0, z+1.5), 1.3-.06*i, 3.05, "woodM", b=.1, n=11)
        for s in (-1, 1):
            block(s*.55, -1.15, z+1.75, .75, .4, .6, m, .08), ball((s*.55, -1.4, z+2.05), (.2, .1, .2), eye, n=8), ball((s*.55, -1.48, z+2.05), .08, "ink", n=6), block(s*.55, -1.25, z+2.5, .9, .4, .2, m, .05)
        with at((0, -1.3, z+1.3), (22, 0, 0)):
            block(0, 0, 0, .45, .6, .8, m, .1)
        block(0, -1.25, z+.35, 1.7, .4, .7, m, .08)
        for k in range(5):
            block(-.6+.3*k, -1.48, z+.55, .2, .1, .3, "cream", .01)
    for s in (-1, 1):  # wings
        loft([[(s*1.0, .1, 8.0), (s*1.0, .1, 9.2), (s*1.0, -.1, 9.2), (s*1.0, -.1, 8.0)], [(s*1.95, .1, 7.6), (s*2.0, .1, 9.6), (s*2.0, -.1, 9.6), (s*1.95, -.1, 7.6)]], "red", 20)
    ico((0, 0, 10.1), (1.1, 1, .7), "red", 1, .1, 1, seed=2), cyl((0, 0, 10.8), .5, .9, "yellow", b=.05, n=7, r2=.15)


def vase():
    plinth(2.7, 2.7, 3.0)
    lathe(soft([(0, 3), (.5, 3), (1.05, 4.0), (.95, 4.9), (.4, 5.5), (.62, 6.0), (.45, 6.0), (.25, 5.4), (0, 5.4)], .25), "snow", n=15)
    for a in range(0, 360, 40):
        with at((0, 0, 0), (0, 0, a)):
            ball((0, -1.02, 4.3), (.24, .06, .34), "blue", n=8)
    torus((0, 0, 5.1), .8, .07, "blue", n=14, k=4), torus((0, 0, 3.4), .72, .07, "blue", n=14, k=4)
    for i, (x, z, a) in enumerate(((.62, 4.8, 30), (.5, 4.35, -20))):  # glued
        with at((x, -.82, z), (0, a, 0)):
            block(0, 0, 0, .1, .12, .7, "noteY", .02)
    plaque(-1.18, 1.7, "OOPS DYNASTY", 1.9, .22)


PICTURES = (("navy", "g_warm", "THE BOSS AT SEA"), ("teal", "yellow", "MONDAY"), ("darkred", "cream", "LUNCH"))


def painting(w, h, k, frame="gold"):
    """Hangs with its middle at z = 0. Three jokes and a frame."""
    for s in (-1, 1):
        block(s*(w/2), -.14, -h/2-.18, .36, .3, h+.36, frame, .08), block(0, -.14, s*(h/2)-.18, w+.36, .3, .36, frame, .08)
    bg, fg, name = PICTURES[k]
    block(0, -.06, -h/2, w, .08, h, bg)
    if k == 0:  # a small boat, a large moon and what is under it
        dot(w*.2, -.11, h*.22, h*.15, fg, 13), label(0, -.11, -h*.2, w*.94, h*.5, "teal"), print_on([(-w*.2, -h*.02), (-w*.02, -h*.02), (-w*.06, -h*.1), (-w*.17, -h*.1)], "woodD", (0, -.12, 0)), print_on([(-w*.1, 0), (-w*.02, 0), (-w*.1, h*.2)], "cream", (0, -.12, 0))
        for s in (-1, 1):
            dot(-w*.1+s*w*.05, -.12, -h*.3, h*.035, "g_yellow", 7)
    elif k == 1:  # a clock that melts over a desk
        label(0, -.11, -h*.3, w*.94, h*.34, "woodM"), print_on([(.34*h*cos(rad(a))*(1.1 if a < 180 else .9), .3*h*sin(rad(a))*(1 if a < 180 else 1.35)) for a in range(0, 360, 24)], fg, (0, -.13, h*.05))
        block(0, -.15, h*.05, .07, .03, h*.2, "ink"), block(h*.07, -.15, h*.04, h*.15, .03, .07, "ink")
    else:  # a fish in a wig
        ball((0, -.1, -h*.05), (w*.3, .08, h*.16), "orange", n=13), print_on([(w*.26, -h*.05), (w*.42, h*.09), (w*.42, -h*.19)], "orange", (0, -.13, 0)), ball((-w*.16, -.18, 0), (h*.05, .04, h*.05), "snow", n=9), ball((-w*.16, -.22, 0), (h*.025, .03, h*.025), "ink", n=6)
        for i in range(4):
            ball((-w*.26+w*.09*i, -.14, h*.13), (h*.08, .06, h*.08), fg, n=8)
    block(0, -.1, -h/2-.75, 1.9, .1, .36, "brass", .02), words(name, 0, -.17, -h/2-.57, .19, "ink")


def picture_wall():
    block(0, 0, 0, 13.8, 1.0, 8.2, "darkred", .06), block(0, 0, 0, 14, 1.4, .7, "woodD", .06), block(0, 0, 8.2, 14, 1.5, .5, "gold", .08)
    for a in (0, 180):
        with at((0, 0, 0), (0, 0, a)):
            for x, w, h, k in ((-4.2, 3.8, 4.4, 0), (.4, 3.0, 3.4, 1), (4.6, 3.2, 3.8, 2)):
                with at((x, -.5, 4.7)):
                    painting(w, h, k)
                block(x, -.75, 7.75, 1.5, .5, .22, "brass", .05), block(x, -.75, 7.7, 1.3, .3, .06, "g_warm")


def meteor():
    cyl((0, 0, .3), 2.4, .6, "gunmetal", b=.1, n=14)
    for a in (90, 210, 330):
        sweep([(1.7*cos(rad(a)), 1.7*sin(rad(a)), .5), (1.2*cos(rad(a)), 1.2*sin(rad(a)), 1.9)], .13, "chrome", 6)
    ico((0, 0, 3.4), (2.0, 1.8, 1.9), "stoneD", 2, .4, .8, angle=14, flat=True, seed=13)
    for x, y, z, r in ((-.8, -1.5, 3.9, .45), (.9, -1.45, 3.2, .36), (.1, -1.5, 4.5, .28), (-1.5, -.7, 2.9, .3)):
        ico((x, y, z), r, "g_violet", 1, .3, 1.2, seed=int(r*30))
    words("STILL WARM", 0, -2.42, .32, .32, "g_yellow")


def ticket_desk():
    block(0, 0, 0, 8.4, 4, 3.3, "woodD", .12), block(0, 0, 3.3, 8.9, 4.6, .3, "stone", .08), block(0, -2.04, .5, 6.8, .1, 2.2, "teal", .04), words("THE COLLECTION", 0, -2.12, 1.85, .62, "gold"), words("OPEN WHEN YOU ARE NOT", 0, -2.12, 1.15, .32, "cream")
    with at((-2.6, .1, 3.6), (0, 0, 12)):
        block(0, 0, 0, 1.6, 1.3, .8, "ink", .1)
        with at((0, .3, .8), (-20, 0, 0)):
            block(0, 0, 0, 1.4, .16, .9, "charcoal", .04), block(0, -.09, .12, 1.15, .03, .65, "g_mint")
    for i in range(3):
        block(1.0+.95*i, -.9, 3.6, .8, .6, .25+.1*i, ("noteY", "noteP", "noteB")[i], .02)
    cyl((3.2, .8, 3.9), .4, .6, "brass", b=.05, n=11), ball((3.2, .8, 4.2), (.3, .3, .2), "brass", n=9)
    ico((.4, .8, 4.0), (.5, .5, .5), "cream", 1, .1, 1, seed=3)


def gift_shelf():
    block(0, 1.6, 0, 13.6, .3, 7.4, "teal", .06)
    for s in (-1, 1):
        block(s*6.8, 0, 0, .35, 3.6, 7.4, "teal", .06)
    block(0, 0, 0, 13.6, 3.6, .6, "woodD", .06)
    for r in range(3):
        block(0, .1, 2.2+1.75*r, 13.2, 3.0, .2, "woodL", .04)
    rnd.seed(5)
    for r in range(4):
        z = (.6, 2.4, 4.15, 5.9)[r]
        for i in range(6):
            x = -5.4+2.16*i
            k = (i*2+r) % 5
            if k == 0:
                lathe(soft([(0, z), (.4, z), (.5, z+.5), (.42, z+1.0), (.34, z+1.0), (.3, z+.2), (0, z+.2)], .06), "red" if r % 2 else "navy", (x, -.4, 0), n=10)
            elif k == 1:
                ball((x, -.3, z+.55), (.55, .5, .55), ("green", "orange")[r % 2], n=9), ball((x, -.6, z+1.1), .32, ("green", "orange")[r % 2], n=8)
            elif k == 2:
                for j in range(3):
                    block(x-.35+.35*j, -.3, z, .3, 1.1, 1.0+.1*j, ("paper", "yellow", "pink")[j], .02)
            elif k == 3:
                block(x, -.3, z, 1.2, .8, .9, "cream", .04), block(x, -.72, z+.25, .9, .04, .4, "violet")
            else:
                ball((x, -.3, z+.5), .5, "glazeL", n=10), cyl((x, -.3, z+.1), .5, .2, "gold", b=.04, n=9)
    block(0, -.1, 7.0, 7, .4, 1.0, "navy", .06), words("BUY THE MUG", 0, -.34, 7.5, .62, "g_yellow")


def globe():
    for a in (45, 135, 225, 315):
        sweep([(2.2*cos(rad(a)), 2.2*sin(rad(a)), 0), (1.6*cos(rad(a)), 1.6*sin(rad(a)), 1.4)], .22, "woodD", 7)
    tube((0, 0, 1.3), 1.8, 2.3, .3, "woodD", b=.06, n=16)
    with at((0, 0, 4.7), (0, 22, 0)):
        ball((0, 0, 0), 2.5, "blue", n=18), torus((0, 0, 0), 2.75, .13, "brass", (90, 0, 0), 22, 6)
        for s in (-1, 1):
            cyl((0, 0, s*2.7), .16, .5, "brass", b=.03, n=7)
        for x, y, z, s in ((-.9, -1.9, 1.2, (1.0, .5, .7)), (1.0, -2.0, -.4, (.9, .4, 1.0)), (-1.3, -1.8, -1.0, (.6, .4, .5)), (1.9, 1.2, .9, (.6, 1.0, .8)), (-1.8, 1.4, .3, (.6, .9, 1.1)), (.2, .5, 2.2, (1, .9, .3))):
            ico((x, y, z), s, "leafB" if x < 1 else "crust", 1, .3, 1.4, angle=26, seed=int(9*s[0]))
        with at((.3, -2.35, .35), (0, 0, 0)):
            block(0, -.1, 0, .9, .06, .5, "noteY"), words("OURS", 0, -.15, .26, .26, "ink")


def info_stand():
    cyl((0, 0, .12), 1.35, .25, "gunmetal", b=.07, n=12), cyl((0, 0, 1.6), .16, 2.8, "gunmetal", b=.02, n=7)
    with at((0, 0, 3.6), (-24, 0, 0)):
        block(0, 0, -.3, 2.7, .25, 1.9, "navy", .06), label(0, -.14, .75, 2.4, 1.3, "g_cyan")
        print_on([(-.12, -.35), (.12, -.35), (.12, .2), (-.12, .2)], "navy", (0, -.15, .65)), dot(0, -.15, 1.12, .15, "navy", 9)


def art_crates():
    for x, y, z, w, d, h, a, t in ((-1.3, .2, 0, 3, 3.6, 3.2, 4, "FRAGILE"), (1.6, -.1, 0, 2.4, 3.2, 2.4, -7, "THIS WAY UP"), (-1.2, .3, 3.2, 2.4, 2.6, 2.2, -11, "MAYBE ART")):
        with at((x, y, z), (0, 0, a)):
            block(0, 0, .1, w-.2, d-.2, h-.2, "tan")
            for s in (-1, 1):
                for q in (-1, 1):
                    block(s*(w/2-.15), q*(d/2-.15), 0, .34, .34, h, "woodL", .04)
                block(0, s*(d/2-.12), 0, w, .26, .34, "woodL", .04), block(0, s*(d/2-.12), h-.34, w, .26, .34, "woodL", .04), block(s*(w/2-.12), 0, 0, .26, d, .34, "woodL", .04), block(s*(w/2-.12), 0, h-.34, .26, d, .34, "woodL", .04)
            if z:
                words(t, 0, -d/2+.05, h/2, .3, "darkred")
            else:
                words(t.split()[0], 0, -d/2+.05, h/2, .42, "darkred")
    with at((1.5, .2, 2.4), (0, 0, 20)):  # what fell out
        ico((0, 0, .3), (1.1, .9, .35), "crust", 1, .3, 1.4, seed=5), ball((.1, -.1, .75), (.42, .5, .4), "ceramic", n=9)


def rocket():
    cyl((0, 0, .2), 2.3, .4, "gunmetal", b=.08, n=14)
    lathe(soft([(0, 1.3), (.9, 1.3), (1.35, 3.2), (1.3, 6.2), (.75, 8.6), (0, 10.4)], .5), ["snow"]*0 or "snow", n=16)
    lathe([(.76, 8.6), (.42, 9.6), (0, 10.5)], "red", n=14), tube((0, 0, 3.0), 1.2, 1.42, .4, "red", b=.05, n=16), tube((0, 0, 6.2), 1.15, 1.36, .25, "red", b=.05, n=16)
    for a in (45, 135, 225, 315):
        with at((0, 0, 0), (0, 0, a)):
            loft([[(.95, -.12, 1.5), (.95, .12, 1.5), (1.25, .12, 3.6), (1.25, -.12, 3.6)], [(2.2, -.08, .3), (2.2, .08, .3), (2.2, .08, 1.6), (2.2, -.08, 1.6)]], "red", 20)
    cyl((0, 0, 1.1), .7, .5, "gunmetal", b=.05, n=12, r2=.5)
    for z, r in ((5.2, .5), (7.0, .34)):
        cyl((0, -1.2 if z < 6 else -1.02, z), r+.12, .3, "gold", (90, 0, 0), .05, 12), cyl((0, -1.36 if z < 6 else -1.18, z), r, .1, "g_cyan", (90, 0, 0), .02, 11)
    ball((0, -1.35, 5.1), (.28, .12, .3), "orange", n=8)  # the cat that flew it


def idol():
    """It moved. No it did not."""
    block(0, 0, 0, 5.8, 5.6, .8, "stoneD", .12), rbox((0, .3, .8), (4.2, 3.6, 3.4), "stone", .8, .3), rbox((0, 0, 4.0), (4.8, 3.8, 5.2), "stone", 1.0, .4)
    block(0, -2.0, 7.3, 4.3, .8, .7, "stone", .15)
    for s in (-1, 1):
        ball((s*1.05, -1.9, 6.75), (.62, .3, .42), "ink", n=10), ball((s*1.05, -2.1, 6.72), .15, "g_mint", n=7), block(s*2.55, 0, 5.4, .5, 1.6, 2.6, "stone", .15)
        sweep([(s*2.2, .2, 3.9), (s*2.5, -1.4, 2.6), (s*.9, -1.8, 2.2)], [.6, .55, .45], "stone", 8)
    with at((0, -2.1, 5.2), (12, 0, 0)):
        block(0, 0, 0, 1.1, 1.0, 2.0, "stone", .2)
    block(0, -1.95, 4.35, 2.5, .3, .5, "ink", .08), ico((-1.6, .4, 9.2), (1.1, 1, .3), "moss", 1, .3, 1.4, seed=2), ico((1.8, -.9, 4.2), (.6, .4, .25), "moss", 1, .3, 1.4, seed=5)
    for i in range(3):
        block(-.6+.6*i, -1.93, 4.4, .36, .2, .3, "stone", .03)


# On the walls ---------------------------------------------------------------------------------------------------------

def mask():
    with at((0, 0, 0)):
        loft([[(-1.2, 0, 1.4), (1.2, 0, 1.4), (1.0, -.5, 1.3), (-1.0, -.5, 1.3)], [(-1.5, 0, .2), (1.5, 0, .2), (1.1, -.9, .2), (-1.1, -.9, .2)], [(-.8, 0, -1.7), (.8, 0, -1.7), (.5, -.55, -1.6), (-.5, -.55, -1.6)]], "woodM", 24)
        for s in (-1, 1):
            block(s*.55, -.85, .3, .6, .2, .34, "cream", .05), block(s*.55, -.96, .34, .4, .06, .2, "ink")
        with at((0, -.85, -.3), (16, 0, 0)):
            block(0, 0, 0, .34, .4, 1.0, "red", .08)
        block(0, -.72, -1.15, .95, .3, .45, "ink", .05)
        for i in range(4):
            block(-.33+.22*i, -.86, -1.0, .16, .1, .28, "cream")
        for i in range(7):
            with at((-1.05+.35*i, -.2, 1.35), (0, -30+10*i, 0)):
                loft([[(-.14, 0, 0), (.14, 0, 0), (.14, -.05, 0), (-.14, -.05, 0)], [(-.2, 0, .8), (.2, 0, .8), (.2, -.05, .8), (-.2, -.05, .8)], [(-.02, 0, 1.5), (.02, 0, 1.5), (.02, -.04, 1.5), (-.02, -.04, 1.5)]], ("red", "teal", "yellow")[i % 3], 24)


def banner():
    cyl((0, -.2, 2.9), .12, 4.2, "brass", (0, 90, 0), .03, 8)
    for s in (-1, 1):
        ball((s*2.1, -.2, 2.9), .2, "brass", n=8)
    plate([(-1.8, 2.8), (1.8, 2.8), (1.8, -2.6), (0, -3.3), (-1.8, -2.6)], .1, "teal", (0, -.15, 0), UPRIGHT, 0), print_on([(-1.55, 2.5), (1.55, 2.5), (1.55, -2.35), (0, -2.95), (-1.55, -2.35)][::-1], "navy", (0, -.265, 0))
    words("OLD", 0, -.28, 1.7, .95, "gold"), words("THINGS", 0, -.28, .8, .66, "gold"), words("TONIGHT:", 0, -.28, -.5, .42, "cream"), words("YOU", 0, -.28, -1.2, .8, "g_yellow")


def fossil():
    plate([(-1.7, -1.3), (1.4, -1.5), (1.9, .2), (1.3, 1.5), (-1.2, 1.6), (-2.0, .4)], .4, "stone", (0, 0, 0), UPRIGHT, .12, 1)
    for i in range(16):
        a, r = rad(42*i), 1.15*.86**i
        ball((r*cos(a)*.95, -.42, r*sin(a)*.95), (.36*.88**i, .16, .36*.88**i), "crust", n=7)


def horn():
    """The thing that tells on you."""
    rbox((0, -.3, -.7), (1.5, .6, 1.4), "red", .2, .08), lathe([(.75, .55), (.55, .3), (.2, .1), (.2, 0), (0, 0)], "darkred", (0, -.6, 0), (90, 0, 0), 13, inside=False), ball((0, -.85, 0), .18, "g_red", n=8), words("SHHH", 0, -.62, -.52, .24, "cream")


def fuse_box():
    """Open door, one fat lever: 2.4 wide, 3.4 high."""
    rbox((0, -.35, -1.7), (2.3, .7, 3.4), "yellow", .15, .08), block(0, -.72, -1.45, 1.9, .06, 2.9, "ink", .02)
    for i in range(3):
        cyl((-.55+.55*i, -.82, .85), .2, .22, "g_yellow", (90, 0, 0), .04, 10)
    for s in (-1, 1):
        block(s*.42, -.8, -1.0, .2, .16, 1.1, "copper", .03)
    sweep([(-.42, -.95, -.2), (-.42, -1.05, .35), (.42, -1.05, .35), (.42, -.95, -.2)], .1, "red", 6), block(0, -1.06, .2, 1.0, .24, .3, "red", .08), words("BEAMS", 0, -.77, -1.22, .36, "g_yellow")


def laser_post(h):
    block(0, 0, 0, .7, .6, h, "charcoal", .08), block(0, 0, 0, .95, .85, .3, "gunmetal", .05), block(0, 0, h-.05, .85, .72, .22, "red", .06)
    for z in ((1, 2.8, 4.6, 6.4, 8.2) if h > 4 else (.75, 1.6)):
        cyl((0, -.32, z), .2, .12, "chrome", (90, 0, 0), .03, 9), cyl((0, -.37, z), .11, .08, "g_red", (90, 0, 0), 0, 8)
    return dict(ground=None)


MODELS = {
    "LaserPost": lambda: laser_post(8.7), "LaserPostLow": lambda: laser_post(2.1),
    "GlassCase": piece(glass_case, (5, 5, 6.8)), "LongCase": piece(long_case, (10, 4, 5)), "DinoBones": piece(dinosaur, (14, 7, 10.5)), "BustPlinth": piece(bust_plinth, (3.2, 3.2, 7)),
    "VelvetRope": piece(rope, (8, 1.6, 3.4)), "MuseumBench": piece(bench, (8, 3, 2.6)), "Sarcophagus": piece(coffin, (5, 9, 4.6)), "TotemPole": piece(totem, (4, 4, 11.5)),
    "VaseStand": piece(vase, (3, 3, 6)), "PictureWall": piece(picture_wall, (14, 3, 8.8)), "MammothModel": piece(mammoth, (12, 7, 9)), "MeteorStand": piece(meteor, (5, 5, 5.6)),
    "TicketDesk": piece(ticket_desk, (9, 5, 4.8)), "GiftShelf": piece(gift_shelf, (14, 4, 7.9)), "GreatGlobe": piece(globe, (6, 6, 8)), "InfoStand": piece(info_stand, (3, 3, 5)),
    "ArtCrates": piece(art_crates, (6, 5, 6)), "RocketModel": piece(rocket, (5, 5, 11)), "StoneIdol": piece(idol, (6, 6, 9.5)),
    "GoldFrameA": piece(lambda: painting(5, 3.6, 0), None, "wall"), "GoldFrameB": piece(lambda: painting(3.4, 4.2, 1), None, "wall"), "TribalMask": piece(mask, None, "wall"),
    "MuseumBanner": piece(banner, None, "wall"), "FossilSlab": piece(fossil, None, "wall"), "AlarmHorn": piece(horn, None, "wall"), "FuseBox": piece(fuse_box, None, "wall"),
}

if __name__ == "__main__":
    run(MODELS)
