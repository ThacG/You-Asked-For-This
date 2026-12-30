"""Night circus: the show must go on, whether anybody is watching or not. Z up, front -Y. Build with
BOSSDESK=assets/.local/CapsuleRun/Circus sh scripts/blender/boss_desk/make.sh build ../shop/circus.py
"""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on
from forest import dot, words
from beach import parasol_top


def star(x, y, z, r, m, rot=UPRIGHT, h=.12):
    pts = [((r if i % 2 == 0 else r*.45)*cos(rad(36*i+90)), (r if i % 2 == 0 else r*.45)*sin(rad(36*i+90))) for i in range(10)]
    plate(pts, h, m, (x, y, z), rot, b=min(.04, h*.3), seg=1)


def bulbs(pts, tones=("g_warm",), r=.13):
    for i, p in enumerate(pts):
        ball(p, r, tones[i % len(tones)], n=7)


def wheel(x, r, w=.35, m="yellow", hub="red", y=0, z=None):
    with at((x, y, r if z is None else z), (0, 90, 0)):
        tube((0, 0, -w/2), r*.8, r, w, m, b=.05, n=16), cyl((0, 0, 0), r*.24, w*1.35, hub, b=.06, n=10)
        for a in range(0, 360, 45):
            with at((0, 0, 0), (0, 0, a)):
                block(r*.52, 0, -w*.3, r*.62, .16, w*.6, m)


def cannon():
    """One person at a time. The barrel looks up at 48 degrees, its mouth towards -Y."""
    for s in (-1, 1):
        wheel(s*2.45, 1.75, .5, "yellow", "red", .9)
        with at((s*1.75, 0, 0)):
            plate([(-1.9, .5), (4.1, .1), (4.1, .7), (1.2, 2.7), (-1.0, 3.3), (-1.9, 2.4)], .4, "red", (-.2, 0, 0), (90, 0, 90), .06, 1)
    cyl((0, .9, 1.75), .28, 5.4, "gunmetal", (0, 90, 0), .05, 9)
    with at((0, .9, 2.55), (48, 0, 0)):
        lathe(soft([(0, -2.5), (.9, -2.4), (1.55, -1.7), (1.5, 0), (1.35, 2.6), (1.7, 3.0), (1.7, 3.6), (1.28, 3.6)], .15), ["red"]*0 or "navy", n=18)
        lathe([(1.28, 3.6), (1.2, 1.6), (0, 1.6)], "ink", n=18, inside=True)
        for z, r in ((-1.5, 1.6), (.2, 1.56), (2.4, 1.46)):
            tube((0, 0, z), r-.15, r+.08, .34, "yellow", b=.05, n=18)
        torus((0, 0, 3.62), 1.5, .16, "yellow", n=18, k=6)
        for a in (30, 90, 150, 210, 270, 330):
            with at((0, 0, 1.3), (0, 0, a)):
                star(0, -1.5, 0, .42, "g_warm" if a % 60 else "yellow", UPRIGHT, .1)
        ball((0, 0, -2.6), .42, "yellow", n=10), sweep([(0, .9, -2.0), (0, 1.5, -2.2), (0, 1.7, -1.7)], .07, "cream", 5)
    block(0, 4.3, .1, 2.6, .5, .7, "red", .08), block(0, 3.5, 0, 3.2, 1.5, .25, "woodM", .05), block(0, 4.2, .25, 2.8, .6, 1.0, "woodM", .05)
    with at((0, -2.4, 0)):
        block(0, 0, .3, 3.4, .2, 1.0, "cream", .05), words("NO HELMET", 0, -.12, .97, .42, "red"), words("NO PROBLEM", 0, -.12, .52, .36, "navy")


def big_pole():
    n = 12
    cyl((0, 0, .3), 1.9, .6, "gold", b=.12, n=14)
    for i in range(n):
        z = .6+12.2/n*i
        cyl((0, 0, z+.51), .5, 12.2/n+.01, "red" if i % 2 else "cream", b=0, n=11)
    ball((0, 0, 13.1), .6, "yellow", n=11), star(0, -.0, 13.5, .55, "g_yellow", UPRIGHT, .14)
    cyl((0, 0, 9.3), 1.5, .16, "woodL", b=.04, n=12)
    for i in range(12):
        block(0, .55, 1.0+.68*i, .9, .1, .1, "steel")
    for a in range(0, 360, 90):
        with at((0, 0, 0), (0, 0, a+45)):
            sweep([(.4, 0, 11.6), (1.95, 0, .3)], .05, "tan", 4)


def ring_block():
    """A piece of the ring. Four of them make a show."""
    rows = [[(x, -1.1+.25*(x/4)**2, 0), (x, .9+.25*(x/4)**2, 0), (x, .8+.25*(x/4)**2, 1.9), (x, -1.0+.25*(x/4)**2, 1.9)] for x in (-4, -2, 0, 2, 4)]
    loft(rows, "red", 20)
    loft([[(x, -1.25+.25*(x/4)**2, 1.9), (x, 1.05+.25*(x/4)**2, 1.9), (x, 1.05+.25*(x/4)**2, 2.4), (x, -1.25+.25*(x/4)**2, 2.4)] for x in (-4, -2, 0, 2, 4)], "yellow", 20)
    for x in (-2.6, 0, 2.6):
        star(x, -1.08+.25*(x/4)**2, .95, .6, "cream", UPRIGHT, .08)


def high_striker():
    block(0, 0, 0, 3.8, 3.6, .5, "red", .1), cyl((0, -1.0, .65), .75, .4, "ink", b=.08, n=12), block(0, .9, .5, 1.7, .5, 9.6, "yellow", .1)
    for i, (t, m) in enumerate((("0", "teal"), ("20", "blue"), ("40", "violet"), ("60", "orange"), ("99", "red"))):
        block(0, .6, 1.4+1.55*i, 1.5, .14, 1.35, m, .03), words(t, 0, .5, 2.07+1.55*i, .8, "cream")
    ball((0, .4, 1.2), .24, "chrome", n=8)
    cyl((0, .8, 11), 1.1, .5, "brass", (90, 0, 0), .15, 14), ball((0, .45, 11), .26, "ink", n=8)
    bulbs([(1.45*cos(rad(a)), .75, 11+1.45*sin(rad(a))) for a in range(0, 360, 36)], ("g_warm", "g_red"))
    with at((1.5, -1.1, .55), (-14, 6, 0)):
        cyl((0, 0, 1.7), .12, 3.4, "woodL", b=.02, n=7), cyl((0, 0, 3.5), .5, 1.3, "red", (0, 90, 0), .1, 11)
        for s in (-1, 1):
            cyl((s*.66, 0, 3.5), .54, .16, "yellow", (0, 90, 0), .04, 11)


def popcorn():
    block(0, 0, 1.3, 4.6, 3.2, .4, "red", .08), block(0, 0, 1.7, 4.4, 3, .7, "yellow", .06)
    for x in (-2.05, 2.05):
        for y in (-1.35, 1.35):
            block(x, y, 2.4, .22, .22, 3.3, "gold", .03)
    block(0, 1.35, 2.4, 4, .06, 3.2, "glazeL"), block(0, 0, 5.7, 5, 3.6, .3, "red", .08)
    for i in range(8):
        lathe([(2.4, 0), (1.6, .9), (0, 1.3)], "cream" if i % 2 else "red", (0, 0, 5.95), n=2, arc=45, start=45*i, scale=1)
    ico((0, 0, 2.5), (1.95, 1.3, 1.0), "g_warm", 2, .3, 2.4, angle=20, seed=4)
    rnd.seed(3)
    for i in range(16):
        ico((rnd.uniform(-1.7, 1.7), rnd.uniform(-1.2, .3), 3.0+rnd.uniform(-.2, .5)), .2, "cream" if i % 3 else "cheese", 1, .5, 2, seed=i)
    cyl((.5, .3, 4.9), .55, .8, "chrome", b=.08, n=11), sweep([(.5, .3, 5.3), (.5, .3, 5.8)], .05, "steel", 5)
    for s in (-1, 1):
        for y in (-1.7, 1.7):
            with at((0, y, 0), (0, 0, 90)):
                wheel(0, .95, .22, "gold", "red", s*1.35)
    block(0, -1.62, 1.5, 3.4, .1, .85, "navy", .03), words("POPS", 0, -1.7, 1.92, .7, "g_yellow")
    sweep([(-2.3, .9, 2.3), (-3.1, .9, 2.7), (-3.1, -.9, 2.7), (-2.3, -.9, 2.3)], .09, "gold", 5)


def balloons():
    cyl((0, 0, .35), 1.05, .7, "red", b=.12, n=12), cyl((0, 0, 2.3), .1, 3.6, "gold", b=.02, n=6)
    rnd.seed(6)
    tones = ("red", "yellow", "blue", "pink", "teal", "orange", "violet", "green", "red", "yellow", "pink")
    for i, m in enumerate(tones):
        a, r = 137*i, (.2, .95, 1.35)[min(2, (i+2)//4)]
        z = 8.1-.32*i+(.4 if i == 0 else 0)
        x, y = r*cos(rad(a)), r*sin(rad(a))
        ball((x, y, z), (.72, .72, .88), m, n=10), cyl((x, y, z-.92), .12, .14, m, b=0, n=6, r2=.04)
        sweep([(x, y, z-.95), (x*.4, y*.4, 5), (0, 0, 4)], .025, "cream", 3)


def lion_cage():
    for z, h in ((.9, .5), (6.6, .7)):
        block(0, 0, z, 8.8, 5.4, h, "red", .1)
    block(0, 0, 7.3, 7.6, 4.4, .4, "yellow", .08)
    for i in range(9):
        for y in (-2.45, 2.45):
            cyl((-4+i, y, 4), .13, 5.2, "yellow", b=0, n=6)
    for i in range(1, 5):
        for x in (-4.1, 4.1):
            cyl((x, -2.45+.98*i, 4), .13, 5.2, "yellow", b=0, n=6)
    for s in (-1, 1):
        for x in (-3, 3):
            with at((x, 0, 0), (0, 0, 90)):
                wheel(s*2.8, 1.0, .3, "yellow", "red")
    words("VEGETARIAN", 0, -2.74, 6.95, .56, "g_yellow")
    ico((-1.6, .3, 1.6), (1.6, 1.2, .3), "crust", 1, .3, 1, seed=2)
    with at((1.5, .4, 1.4), (0, 0, -22)):  # it is only a costume, probably
        ball((0, .4, 1.1), (1.2, 1.5, 1.0), "tan", n=11), ico((0, -1.1, 2.0), (1.35, .7, 1.35), "orange", 2, .25, 1.6, angle=20, flat=True, seed=5), ball((0, -1.55, 1.95), (.8, .5, .75), "tan", n=11), ball((0, -2.0, 1.7), (.45, .3, .32), "cream", n=9), ball((0, -2.22, 1.88), (.17, .12, .12), "ink", n=7)
        for s in (-1, 1):
            ball((s*.33, -1.98, 2.2), .1, "ink", n=7), ball((s*.55, -1.9, .45), (.4, .6, .3), "tan", n=8)
        sweep([(.6, 1.6, .8), (1.6, 1.5, .5), (1.9, .6, .4)], .12, "tan", 5), ico((1.9, .4, .4), .3, "orange", 1, .3, 2, seed=7)


def stool(m="blue", s=1.0):
    lathe([(0, 0), (1.9*s, 0), (1.4*s, 2.5*s), (0, 2.5*s)], m, n=14), tube((0, 0, 0), 1.75*s, 2.0*s, .35*s, "yellow", b=.05, n=14), cyl((0, 0, 2.72*s), 1.62*s, .5*s, "red", b=.12, n=14)
    for a in range(0, 360, 60):
        with at((0, 0, 1.3*s), (0, 0, a)):
            with at((0, -1.68*s, 0), (-11, 0, 0)):
                star(0, 0, 0, .5*s, "cream", UPRIGHT, .07)


def fire_hoop():
    for s in (-1, 1):
        block(s*2.6, 0, 0, 1.3, 2.3, .4, "red", .1)
    cyl((0, 0, .9), .15, 1.6, "gunmetal", b=0, n=6), block(0, 0, .15, 4.4, .5, .3, "gunmetal", .05)
    torus((0, 0, 4.9), 2.7, .26, "yellow", (90, 0, 0), 24, 7)
    for s in (-1, 1):
        sweep([(s*2.6, 0, .4), (s*2.6, 0, 2.6)], .15, "gunmetal", 6)
    for a in range(15, 360, 30):
        with at((2.7*cos(rad(a)), 0, 4.9+2.7*sin(rad(a))), (0, 90-a, 0)):
            lathe([(0, .1), (.32, .35), (.22, .8), (0, 1.35)], "g_warm" if a % 60 == 15 else "g_yellow", n=6)
    words("MIND THE GAP", 0, -.3, .32, .3, "cream")


def ticket_booth():
    block(0, 0, 0, 5.6, 4.6, .5, "gold", .1), block(0, 0, .5, 5, 4, 3, "red", .1)
    for i in range(5):
        block(-2+i, -2.03, .7, .5, .08, 2.6, "cream", .02)
    for x in (-2.3, 2.3):
        for y in (-1.8, 1.8):
            block(x, y, 3.5, .4, .4, 3.2, "gold", .06)
    block(0, 1.85, 3.5, 4.4, .2, 3.2, "darkred", .04), block(0, -2.1, 3.45, 5.3, .9, .25, "gold", .06)
    for s in (-1, 1):
        loft([[(s*2.1, -1.8, 6.6), (s*.1, -1.8, 6.6), (s*.1, -1.7, 6.6), (s*2.1, -1.7, 6.6)], [(s*2.1, -1.8, 5.2), (s*1.3, -1.8, 5.6), (s*1.3, -1.7, 5.6), (s*2.1, -1.7, 5.2)], [(s*2.1, -1.8, 3.9), (s*1.75, -1.8, 3.9), (s*1.75, -1.7, 3.9), (s*2.1, -1.7, 3.9)]], "violet", 30)
    ball((0, .3, 4.9), (.75, .7, .85), "cream", n=11), ball((0, -.45, 4.85), .2, "red", n=8)  # the cashier has been dead inside for years
    for s in (-1, 1):
        ball((s*.3, -.33, 5.15), (.13, .1, .17), "ink", n=7), ico((s*.8, .3, 5.3), (.45, .4, .45), "orange", 1, .4, 2, seed=3)
    block(0, 0, 6.7, 5.7, 4.7, .9, "navy", .1), words("TICKETS", 0, -2.42, 7.15, .8, "g_yellow")
    with at((0, 0, 7.6), (0, 0, 22.5), (1, .85, 1.25)):
        parasol_top(2.9, 0, "red", "cream", 8)
    ball((0, 0, 9.6), .22, "yellow", n=8)
    block(1.2, -2.3, 3.7, .9, .5, .06, "noteP"), block(-1.1, -2.3, 3.7, .8, .5, .5, "brass", .06)


def bleachers():
    for i in range(3):
        block(0, -2.2+1.9*i, 1.55+1.8*i, 13.6, 1.2, .25, "woodL", .05), block(0, -1.35+1.9*i, 1.0+1.8*i, 13.6, .9, .16, "woodM", .03)
    for x in (-6.4, -2.1, 2.1, 6.4):
        loft([[(x-.14, -2.9, 0), (x+.14, -2.9, 0), (x+.14, 2.7, 0), (x-.14, 2.7, 0)], [(x-.14, -2.7, 1.55), (x+.14, -2.7, 1.55), (x+.14, 2.7, 5.2), (x-.14, 2.7, 5.2)]], "red", 20)
    for x, y, z, m, t in ((-3.9, -2.2, 1.8, "yellow", 0), (3.4, -.3, 3.6, "blue", 1), (.8, 1.6, 5.4, "pink", 0)):  # cardboard guests
        block(x, y, z, .2, .5, .3, "woodD")
        with at((x, y, z)):
            plate([(-.6, 0), (.6, 0), (.65, .9), (.3, 1.1), (.42, 1.5), (.2, 1.85), (-.2, 1.85), (-.42, 1.5), (-.3, 1.1), (-.65, .9)], .1, m, (0, .05, 0), UPRIGHT, 0)
            for s in (-1, 1):
                dot(s*.16, -.07, 1.52, .07, "ink", 7)
            print_on([(-.2, 1.3), (0, 1.22), (.2, 1.3), (0, 1.16)], "ink", (0, -.07, 0))
    ico((5.2, -2.1, 1.95), (.35, .3, .4), "cream", 1, .4, 2, seed=4), cyl((-6, -.3, 3.9), .28, .7, "red", b=.03, n=8, r2=.36)


def horse():
    cyl((0, 0, .15), 1.5, .3, "gold", b=.06, n=13), cyl((0, 0, 3.4), .13, 6.8, "brass", b=0, n=7), ball((0, 0, 6.8), .24, "yellow", n=8)
    with at((0, 0, 3.1), (-8, 0, 0)):
        ball((0, .2, 0), (.85, 1.75, .85), "pink", n=13)
        sweep([(0, -1.1, .3), (0, -1.75, 1.3), (0, -1.9, 2.1)], [.62, .5, .42], "pink", 9)
        with at((0, -2.15, 2.25), (42, 0, 0)):
            rbox((0, 0, -.45), (.68, .72, 1.35), "pink", .3, .2)
            for s in (-1, 1):
                ball((s*.35, -.12, .45), (.08, .13, .16), "ink", n=7), cyl((s*.2, .35, .95), .13, .45, "pink", b=0, n=5, r2=.03)
        for i in range(6):
            ico((0, -1.25-.1*i+.45, .75+.3*i), (.2, .32, .34), "violet", 1, .2, 2, seed=i)
        for s in (-1, 1):
            sweep([(s*.45, -1.0, -.4), (s*.5, -2.0, -.7), (s*.5, -1.7, -1.6)], [.32, .22, .2], "pink", 7), ball((s*.5, -1.65, -1.75), (.24, .3, .2), "gold", n=7)
            sweep([(s*.45, 1.3, -.4), (s*.5, 1.9, -1.2), (s*.5, 2.5, -1.7)], [.36, .22, .2], "pink", 7), ball((s*.5, 2.6, -1.8), (.24, .3, .2), "gold", n=7)
        sweep([(0, 1.8, .4), (0, 2.4, .5), (0, 2.6, -.5)], [.2, .32, .06], "violet", 6)
        ball((0, .1, .55), (.72, .75, .45), "red", n=11), torus((0, .1, .1), .88, .1, "yellow", (90, 0, 0), 12, 5)


def trunk():
    block(0, 0, 0, 4.6, 3.4, 2.4, "violet", .12)
    with at((0, 1.5, 2.4), (-38, 0, 0)):
        block(0, -1.6, 0, 4.7, 3.4, .75, "violet", .14)
    for x in (-1.6, 1.6):
        block(x, -1.72, 0, .4, .12, 2.4, "brass", .02), block(x, 0, 2.28, .4, 3.3, .14, "brass", .02)
    star(0, -1.7, 1.2, .8, "yellow", UPRIGHT, .1)
    for i, (x, m) in enumerate(((-1.5, "red"), (-.9, "yellow"), (-.3, "blue"))):  # endless handkerchief
        with at((x, -.8-.1*i, 2.45), (10, 20*i, 30*i)):
            block(0, 0, 0, .9, .9, .5, m, .1)
    ball((.9, -.6, 2.85), (.6, .5, .6), "cream", n=10), ball((.9, -1.12, 2.85), .15, "red", n=7), sweep([(1.7, -.2, 2.2), (1.9, -.4, 3.6)], .1, "ink", 6), ball((1.9, -.4, 3.6), .14, "snow", n=7)


def clown_car():
    rbox((0, .2, .8), (4.6, 7.4, 1.7), "teal", 1.3, .4), rbox((0, .9, 2.4), (4, 4, 2.0), "teal", 1.1, .6)
    for s in (-1, 1):
        block(s*1.99, .9, 2.85, .1, 2.6, 1.0, "glaze", .04)
        for y in (-2.3, 2.6):
            with at((0, 0, 0)):
                wheel(s*2.4, 1.05, .6, "ink", "yellow", y)
        ball((s*1.35, -3.6, 2.1), .5, "yellow", n=11), ball((s*1.35, -4.0, 2.1), (.34, .16, .34), "g_warm", n=9)
        for i, (y, z, m) in enumerate(((-1.6, 1.8, "yellow"), (.3, 1.4, "pink"), (2, 1.9, "red"))):
            dot(s*2.32, y, z, .42, m, 11, (90, 0, 90*s))
    with at((0, -1.15, 3.1), (-20, 0, 0)):
        block(0, 0, -.5, 3.1, .1, 1.1, "glaze", .04)
    ball((0, -3.95, 1.55), (.65, .4, .55), "red", n=11)  # it honks if you press it
    sweep([(1.5, 3.7, 1.0), (1.6, 4.4, 1.0), (1.7, 4.5, 1.6)], .18, "chrome", 7)
    for i, (x, m, a) in enumerate(((-1.0, "orange", -20), (0, "red", 0), (.9, "green", 18))):  # six more are inside
        with at((x, 1.0+.2*i, 4.3), (0, a, 0)):
            ball((0, 0, .45), (.42, .4, .48), "cream", n=9), ball((0, -.4, .42), .13, "red", n=7), ico((0, .1, .85), (.55, .45, .35), m, 1, .4, 2, seed=i)
            for s in (-1, 1):
                ball((s*.16, -.36, .6), .06, "ink", n=6)
    rbox((0, 4.0, .75), (4.4, .4, .5), "chrome", .15, .08), rbox((0, -3.75, .75), (4.2, .4, .5), "chrome", .15, .08)


def ball_pyramid():
    tones = ("red", "blue", "yellow", "teal", "pink", "orange", "violet", "green", "cream", "red", "blue", "yellow", "pink", "teal")
    k = 0
    for row, z in ((3, .82), (2, 2.05), (1, 3.3)):
        for i in range(row):
            for j in range(row):
                x, y = (i-(row-1)/2)*1.64, (j-(row-1)/2)*1.64
                ball((x, y, z), .82, tones[k % 14], n=10), dot(x, y-.0, z+.815, .3, "snow", 8, (0, 0, 0))
                k += 1
    with at((0, 0, 4.1), (0, 0, 0)):  # a seal with a contract
        pass


def candy_cart():
    block(0, 0, 1.2, 4.8, 3, 2.2, "lilac", .14), block(0, -1.53, 1.5, 3.8, .08, 1.3, "pink", .03), words("FLOSS", 0, -1.6, 2.15, .85, "snow")
    for s in (-1, 1):
        for y in (-1.6, 1.6):
            with at((0, y, 0), (0, 0, 90)):
                wheel(0, .9, .22, "pink", "yellow", s*1.5)
    cyl((-.9, 0, 3.6), 1.1, .5, "chrome", b=.1, n=14), ico((-.9, 0, 4.15), (.95, .95, .55), "pink", 2, .3, 1.8, seed=3)
    for i, (x, y, z, m) in enumerate(((1.0, -.6, 4.9, "pink"), (1.7, .1, 5.3, "noteB"), (.9, .7, 5.6, "noteP"))):
        cyl((x, y, z-1.0), .06, 1.8, "cream", b=0, n=5), ico((x, y, z+.3), (.62, .62, .85), m, 2, .28, 1.8, seed=i+6)
    for x in (-2.2, 2.2):
        cyl((x, 1.2, 4.8), .08, 3, "gold", b=0, n=5)
    for i in range(7):
        with at((-2.4+.8*i, .7, 6.35), (15, 0, 0)):
            block(0, -.5, 0, .8, 3.4, .13, "snow" if i % 2 else "pink", .03)


def ring_light():
    for a in (90, 210, 330):
        sweep([(0, 0, 3.4), (1.7*cos(rad(a)), 1.7*sin(rad(a)), 0)], .13, "gunmetal", 6)
    cyl((0, 0, 4.2), .16, 1.8, "gunmetal", b=0, n=7)
    for s in (-1, 1):
        block(s*1.35, 0, 4.7, .2, .5, 1.9, "gunmetal", .05)
    block(0, 0, 4.6, 2.9, .5, .25, "gunmetal", .05)
    with at((0, 0, 6.2), (72, 0, 0)):
        lathe(soft([(0, -1.3), (.8, -1.2), (1.15, -.4), (1.3, 1.2), (1.05, 1.2)], .2), "ink", n=14), lathe([(1.05, 1.2), (.95, .8), (0, .8)], "g_yellow", n=14, inside=True)
        for a in (45, 135, 225, 315):
            with at((0, 0, 1.2), (0, 0, a)):
                block(1.35, 0, 0, .12, 1.3, .95, "gunmetal", .02)


def fun_mirror():
    path = [(-1.9, .6), (-2.2, 2.4), (-1.5, 4.2), (-2.1, 6.0), (-1.2, 7.4), (0, 7.8), (1.2, 7.4), (2.1, 6.0), (1.5, 4.2), (2.2, 2.4), (1.9, .6)]
    pts = [(p[0], p[1]) for p in soft([(x, z) for x, z in path], .5)]
    plate(pts, .5, "gold", (0, .3, 0), UPRIGHT, .1, 1)
    inner = [(x*.84, .95+(z-.6)*.9) for x, z in pts]
    print_on(inner[::-1], "chrome", (0, -.215, 0))
    for k, m in ((-.55, "snow"), (.1, "snow")):
        print_on([(k, 5.3), (k+.35, 5.3), (k+.9, 6.8), (k+.6, 6.8)], m, (0, -.225, 0))
    block(0, .0, 0, 4.4, 2, .6, "red", .1), words("YOU, BUT BETTER", 0, -1.02, .3, .3, "g_yellow")
    bulbs([(x*.93, -.26, .8+(z-.6)*.955) for x, z in pts[::4]], ("g_warm", "g_pink"), .12)


def game_stall():
    block(0, -1.7, 0, 11.4, 1, 3, "red", .1), block(0, -1.75, 3, 11.8, 1.5, .25, "yellow", .06)
    for i in range(6):
        block(-4.75+1.9*i, -2.23, .2, .95, .08, 2.6, "cream", .02)
    for x in (-5.6, 5.6):
        for y in (-1.9, 1.9):
            block(x, y, 0, .35, .35, 7.4, "yellow", .05)
    block(0, 2.0, 0, 11.2, .2, 7.4, "navy", .04)
    for r in range(2):
        block(0, 1.5, 3.2+1.9*r, 10.4, .8, .14, "woodL")
        for i in range(5):
            x = -4.4+2.2*i
            if (i+r) % 3 == 0:
                for k in (0, 1):
                    cyl((x-.25+.5*k, 1.4, 3.65+1.9*r), .22, .6, "steel", b=.04, n=8)
                cyl((x, 1.4, 4.22+1.9*r), .22, .5, "steel", b=.04, n=8)
            else:
                m = ("pink", "teal", "yellow", "orange")[(i*2+r) % 4]
                ball((x, 1.4, 3.65+1.9*r), (.38, .34, .4), m, n=9), ball((x, 1.35, 4.15+1.9*r), .28, m, n=8)
                for s in (-1, 1):
                    ball((x+s*.2, 1.4, 4.4+1.9*r), .1, m, n=6), ball((x+s*.1, 1.09, 4.2+1.9*r), .045, "ink", n=5)
    for i in range(10):
        with at((-5.4+1.2*i, -.4, 7.6), (16, 0, 0)):
            block(0, -.6, 0, 1.2, 5, .16, "red" if i % 2 else "cream", .03), block(0, -3.0, -.55, 1.2, .1, .7, "red" if i % 2 else "cream", .02)
    block(0, -2.4, 8.0, 7, .3, 1.3, "navy", .08), words("EVERYONE LOSES", 0, -2.6, 8.65, .72, "g_yellow")
    bulbs([(-3.3+.825*i, -2.65, z) for i in range(9) for z in (8.1, 9.2)], ("g_warm", "g_red"), .1)


# On the walls and over them ------------------------------------------------------------------------------------------

def poster(kind):
    block(0, -.05, -2.2, 3.4, .1, 4.4, "cream", .02), block(0, -.11, -2.05, 3.1, .04, 4.1, "navy" if kind else "darkred", .01)
    words("TONIGHT", 0, -.16, 1.7, .5, "yellow")
    if kind:
        words("THE LAST", 0, -.16, -1.2, .46, "cream"), words("JUGGLER", 0, -.16, -1.7, .46, "cream")
        for i in range(5):
            a = 30+30*i
            dot(1.05*cos(rad(a)), -.15, -.1+1.05*sin(rad(a)), .2, ("red", "yellow", "teal", "pink", "orange")[i], 9)
        ball((0, -.15, .1), (.4, .08, .45), "cream", n=9), dot(0, -.24, .05, .1, "red", 7)
    else:
        words("HUMAN", 0, -.16, -1.2, .5, "cream"), words("RESOURCES", 0, -.16, -1.7, .44, "cream")
        with at((0, -.16, .25), (0, -38, 0)):
            sweep([(0, 0, -1), (0, -.02, .5)], [.24, .34], "ink", 8), ball((0, -.05, 1.0), (.25, .08, .28), "skin", n=8)
        star(-1, -.14, .9, .22, "yellow", UPRIGHT, .03), star(1, -.14, -.4, .22, "yellow", UPRIGHT, .03)


def bulb_star():
    star(0, 0, 0, 2.2, "red", UPRIGHT, .3), star(0, -.28, 0, 1.75, "yellow", UPRIGHT, .1)
    for i in range(10):
        r = 1.95 if i % 2 == 0 else .92
        ball((r*cos(rad(36*i+90)), -.36, r*sin(rad(36*i+90))), .16, "g_warm", n=7)
    words("STAR", 0, -.4, .02, .6, "red")


def bulb_arrow():
    pts = [(-2.6, -.55), (.8, -.55), (.8, -1.3), (2.7, 0), (.8, 1.3), (.8, .55), (-2.6, .55)]
    plate(pts, .3, "navy", (0, 0, 0), UPRIGHT, .06, 1)
    bulbs([(-2.4+.7*i, -.34, z) for i in range(5) for z in (-.38, .38)]+[(1.0, -.34, -.95), (1.0, -.34, .95), (1.7, -.34, -.45), (1.7, -.34, .45), (2.3, -.34, 0)], ("g_yellow", "g_pink"), .13)
    words("PROBABLY", -.75, -.32, 0, .42, "cream")


def masks():
    for s, m, up in ((-1, "yellow", 1), (1, "violet", -1)):
        with at((s*1.15, -.1, s*-.35), (0, s*14, 0)):
            plate([(-1, .9), (-.95, -.3), (-.45, -1.2), (0, -1.4), (.45, -1.2), (.95, -.3), (1, .9), (0, 1.1)], .3, m, (0, .1, 0), UPRIGHT, .1, 2)
            for k in (-1, 1):
                print_on([(k*.42-.26, .2), (k*.42+.26, .2), (k*.42+.2, .5+.1*up), (k*.42-.2, .5+.1*up)], "ink", (0, -.215, 0))
            z = -.6
            print_on([(-.55, z+.2*up), (0, z-.22*up), (.55, z+.2*up), (.3, z-.25*up-.1), (0, z-.4*up-.05), (-.3, z-.25*up-.1)][::1 if up > 0 else 1], "ink", (0, -.215, 0))
    sweep([(-1.7, -.2, .9), (-2.5, -.25, .2), (-2.2, -.2, -1.2)], .09, "red", 5), sweep([(1.8, -.2, .5), (2.5, -.25, -.4), (2.2, -.2, -1.5)], .09, "red", 5)


def pennants():
    sweep([(-6+12*t, -.12, .5-1.1*sin(pi*t)) for t in [i/8 for i in range(9)]], .05, "cream", 4)
    for i in range(12):
        t = (i+.5)/12
        with at((-6+12*t, -.14, .5-1.1*sin(pi*t)), (0, (t-.5)*30, 0)):
            plate([(-.42, 0), (.42, 0), (0, -1.1)], .05, ("red", "yellow", "teal", "cream", "violet")[i % 5], (0, 0, 0), UPRIGHT, 0)


def big_top():
    """Striped roofs behind the canvas, 14 wide. Two hundred of them, so they are cheap."""
    for x, r, h, a in ((-3.2, 4.2, 5.6, "red"), (4.4, 3.0, 3.8, "violet")):
        for i in range(10):
            lathe([(r, 0), (r*.96, .7), (r*.42, h*.62), (0, h)], a if i % 2 else "cream", (x, 0, 0), n=1, arc=36, start=36*i, angle=20)
        cyl((x, 0, h+.7), .07, 1.8, "gold", b=0, n=4), print_on([(0, 0), (1.3, .3), (0, .65)], "yellow", (x, -.02, h+.9)), print_on([(0, 0), (-1.3, .3), (0, .65)], "yellow", (x, .02, h+.9), (90, 0, 180))


def flag_top():
    for i, x in enumerate((-6.2, -2.1, 2.1, 6.2)):
        h = 5.6 if i % 2 else 3.8
        cyl((x, 0, h/2), .16, h, "red" if i % 2 else "cream", b=0, n=6), ball((x, 0, h+.1), .24, "yellow", n=7)
    for a, b, za, zb in ((-6.2, -2.1, 3.8, 5.6), (-2.1, 2.1, 5.6, 3.8), (2.1, 6.2, 3.8, 5.6)):
        for i in range(6):
            t = (i+.5)/6
            x, z = a+(b-a)*t, za+(zb-za)*t-1.1*sin(pi*t)
            with at((x, 0, z)):
                loft([[(-.32, -.03, 0), (.32, -.03, 0), (.32, .03, 0), (-.32, .03, 0)], [(-.02, -.03, -.9), (.02, -.03, -.9), (.02, .03, -.9), (-.02, .03, -.9)]], ("red", "yellow", "teal")[i % 3], 20)
        sweep([(a+(b-a)*t, 0, za+(zb-za)*t-1.1*sin(pi*t)) for t in (0, .25, .5, .75, 1)], .04, "cream", 3)


def wheel_top():
    """The big wheel. Nobody has come down since spring."""
    with at((0, 0, 6.4), (90, 0, 0)):
        for r in (5.6, 4.9):
            torus((0, 0, 0), r, .13, "yellow" if r > 5 else "red", n=20, k=4)
        for a in range(0, 180, 30):
            with at((0, 0, 0), (0, 0, a)):
                block(0, 0, -.07, 11.2, .16, .14, "yellow")
        cyl((0, 0, 0), .7, .7, "red", b=0, n=10)
    for a in range(15, 375, 30):
        x, z = 5.6*cos(rad(a)), 6.4+5.6*sin(rad(a))
        block(x, 0, z-1.0, 1.1, 1, .75, ("teal", "pink", "violet", "orange")[(a//30) % 4]), ball((x, 0, z), .17, "g_warm", n=6)
    for s in (-1, 1):
        sweep([(0, 0, 6.4), (s*3, 0, 0)], .2, "red", 4)


MODELS = {
    "CircusCannon": piece(cannon, (6, 9, 6.4)), "TightropePole": piece(big_pole, (4, 4, 14)), "RingBlock": piece(ring_block, (8, 2.6, 2.4)), "HighStriker": piece(high_striker, (4, 4, 12.5)),
    "PopcornCart": piece(popcorn, (6, 4, 7.4)), "BalloonStand": piece(balloons, (4, 4, 9.5)), "LionCage": piece(lion_cage, (9, 6, 8)), "ElephantStool": piece(stool, (4, 4, 3)),
    "FireHoop": piece(fire_hoop, (7, 2.4, 8)), "TicketBooth": piece(ticket_booth, (6, 5, 9.5)), "Bleachers": piece(bleachers, (14, 6, 7.2)), "CarouselHorse": piece(horse, (3.4, 6, 7)),
    "PropTrunk": piece(trunk, (5, 4, 4.4)), "ClownCar": piece(clown_car, (6, 9, 5.6)), "BallPyramid": piece(ball_pyramid, (5, 5, 4.4)), "CandyCart": piece(candy_cart, (6, 4, 6.8)),
    "RingLight": piece(ring_light, (4, 4, 7.6)), "FunMirror": piece(fun_mirror, (5, 2.2, 8.2)), "GameStall": piece(game_stall, (12, 5, 9.4)),
    "ShowPoster": piece(lambda: poster(0), None, "wall"), "ShowPosterB": piece(lambda: poster(1), None, "wall"), "BulbStar": piece(bulb_star, None, "wall"), "BulbArrow": piece(bulb_arrow, None, "wall"),
    "MaskPair": piece(masks, None, "wall"), "Pennants": piece(pennants, None, "wall"),
    "BigTop": piece(big_top), "FlagTop": piece(flag_top), "WheelTop": piece(wheel_top),
}

if __name__ == "__main__":
    run(MODELS)
