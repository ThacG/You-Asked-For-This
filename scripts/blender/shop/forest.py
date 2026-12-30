"""Night forest: a camp that head office booked and nobody came back from. Z up, front -Y. Build with
BOSSDESK=assets/.local/CapsuleRun/Forest sh scripts/blender/boss_desk/make.sh build ../shop/forest.py
"""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on


def words(s, x, y, z, size, m="woodD"):
    text(s, (x, y, z), size, m, depth=0)


def dot(x, y, z, r, m, n=9, rot=UPRIGHT):
    print_on(arcpts(r, 0, 360 - 360/n, n-1), m, (x, y, z), rot)


def tuft(x, y, z=0, s=1.0, m="leafB", n=5):
    """Grass that grows out of everything."""
    for i in range(n):
        a = 360/n*i + rnd.uniform(-20, 20)
        with at((x, y, z), (0, 0, a), s):
            loft([[(-.13, .08, 0), (.13, .08, 0), (0, .2, 0)], [(-.08, .3, .55), (.08, .3, .55), (0, .37, .5)], [(-.01, .62, .9), (.01, .62, .9), (0, .63, .88)]], m, 60)


def leaf(x, y, z, s, m, turn, up=30):
    with at((x, y, z), (up, 0, turn), s):
        loft([[(0, 0, -.02), (.03, 0, 0), (0, 0, .02), (-.03, 0, 0)], [(0, .5, -.02), (.36, .5, .1), (0, .5, .06), (-.36, .5, .1)], [(0, 1.15, -.02), (.02, 1.15, 0), (0, 1.15, .02), (-.02, 1.15, 0)]], m, 50)


def toadstool(x, y, z, h, r, cap="red", glow=None, lean=0):
    with at((x, y, z), (lean, 0, x*40)):
        lathe(soft([(.0, 0), (r*.42, 0), (r*.27, h*.35), (r*.25, h*.8)], .1), "cream", n=9)
        lathe([(r*.25, h*.8), (r*.96, h*.82)], glow or "tan", n=11, inside=True)
        lathe(soft([(r*.96, h*.82), (r*1.0, h*.9), (r*.72, h*1.16), (0, h*1.28)], .12), cap, n=11, angle=80)
        for i in range(6):
            a, k = 60*i + 15, .55 if i % 2 else .82
            q = 1.28 - .34*k**2.2
            with at((r*k*cos(rad(a)), r*k*sin(rad(a)), h*q), (0, 34*k, a)):
                cyl((0, 0, .01), r*(.16 if i % 2 else .12), .05, "snow", b=.02, n=7)


def trunk(h, r, m="bark", roots=5, lean=0, n=11):
    """Ribbed trunk with roots that hold the floor."""
    rings = []
    for k, (z, q) in enumerate(((0, 1.5), (.09, 1.12), (.3, .95), (.6, .86), (1, .8))):
        ring = []
        for i in range(n):
            a = 2*pi*i/n
            f = 1 + (.13 if i % 2 else -.1) + (.22*max(0, cos(a*roots)) if k == 0 else 0)
            ring.append((cos(a)*r*q*f + lean*z*z, sin(a)*r*q*f, h*z))
        rings.append(ring)
    loft(rings, m, 12)


def crown(z, s, tones=("leafC", "leafA", "leafB"), r=1.0):
    ico((0, 0, z), (2.5*r*s, 2.4*r*s, 1.5*s), tones[0], 2, .28, 1.1, angle=22, seed=3)
    ico((.8*s, -.5*s, z+1.1*s), (1.75*r*s, 1.7*r*s, 1.25*s), tones[1], 2, .3, 1.2, angle=22, seed=5)
    ico((-.7*s, .4*s, z+1.7*s), (1.35*r*s, 1.4*r*s, 1.05*s), tones[2], 1, .3, 1.2, angle=22, seed=8)


# Trees and stones -------------------------------------------------------------------------------------------------

def old_tree():
    trunk(13.5, 1.75, "bark", 5, n=14)
    crown(14.6, 2.1)
    for a, z, l in ((20, 7.6, 2.3), (150, 8.6, 2.5), (265, 6.7, 1.9)):
        with at((0, 0, z), (0, 0, a)):
            sweep([(1.1, 0, 0), (1.9, .1, .5), (l, .1, 1.5)], [.42, .3, .16], "bark", 6)
    # a face nobody carved
    for s in (-1, 1):
        ball((s*.55, -1.43, 5.5), (.36, .16, .46), "ink", n=9)
        dot(s*.5, -1.6, 5.42, .1, "g_yellow", 7)
        with at((s*.55, -1.5, 6.08), (0, s*-24, 0)):
            block(0, 0, 0, 1, .34, .26, "bark", .1)
    ball((0, -1.5, 4.1), (.5, .2, .74), "ink", n=10)
    for k in range(3):
        toadstool(1.35-.3*k, -1.2-.1*k, .15, .7+.24*k, .34, "orange")
    for a in range(0, 360, 60):
        tuft(2.15*cos(rad(a)), 2.15*sin(rad(a)), 0, 1, "leafA" if a % 120 else "moss", 4)


def birch():
    trunk(13.5, 1.05, "snow", 4, n=9)
    crown(14.6, 1.5, ("leafB", "leafB", "lettuce"))
    for i in range(9):
        a, z = 137*i, 1 + 1.18*i
        with at((0, 0, z), (0, 0, a)):
            r = .98 - .19*z/12
            with at((0, -r, 0), (0, rnd.uniform(-9, 9), 0)):
                block(0, .1, -.1, .9, .26, .2+.1*(i % 3), "ink", .05)
    for a, z in ((70, 8.4), (230, 9.4)):
        with at((0, 0, z), (0, 0, a)):
            sweep([(.5, 0, 0), (1.1, 0, .6), (1.45, 0, 1.6)], [.2, .15, .07], "snow", 5)
    for a in range(0, 360, 72):
        tuft(1.25*cos(rad(a)), 1.25*sin(rad(a)), 0, .8, "leafB", 4)


def boulder():
    ico((0, 0, 1.9), (3, 2.45, 2.5), "stone", 2, .3, .55, angle=14, flat=True, seed=4)
    ico((1.9, -1.4, .7), (1.3, 1.1, 1.1), "stoneD", 1, .3, .7, angle=14, flat=True, seed=9)
    ico((-.5, .2, 3.6), (1.9, 1.6, .8), "moss", 2, .25, .9, angle=30, seed=6)
    ico((-1.9, -1.1, 2.5), (.8, .6, .5), "moss", 1, .2, .9, angle=30, seed=2)
    for x, y in ((-2.6, -1.4), (2.9, .5), (.3, -2.4)):
        tuft(x, y, 0, 1.1, "leafA")


def stump():
    trunk(2.4, 1.3, "bark", 5)
    cyl((0, 0, 2.42), 1.12, .22, "woodL", b=.06, n=14)
    for r in (.82, .5, .2):
        with at((0, 0, 2.54)):
            strip(arcpts(r, 0, 340, 14), .07, .012, "woodM")
    with at((.45, .1, 2.5), (0, 24, 28)):  # somebody stopped halfway
        block(0, 0, 0, .22, .22, 2.4, "woodM", .07)
        plate([(-.25, 0), (.25, 0), (.62, .95), (-.3, .95)], .28, "steel", (0, .14, -.55), (90, 0, 0), .06, 1)
        block(-.02, 0, .2, .5, .3, .5, "red", .06)
    for a in range(0, 360, 90):
        tuft(1.55*cos(rad(a)), 1.55*sin(rad(a)), 0, .8, "moss", 4)


def fallen():
    sec = [(cos(2*pi*i/11)*(1.08 if i % 2 else .97), sin(2*pi*i/11)*(1.08 if i % 2 else .97)) for i in range(11)]
    sweep([(-6.6, .1, 1.5), (-2, -.1, 1.45), (2.5, .05, 1.5), (6.6, 0, 1.6)], [1.5, 1.45, 1.35, 1.2], "bark", section=sec, angle=34)
    for s, r in ((-1, 1.28), (1, 1.02)):
        with at((s*6.63, .1 if s < 0 else 0, 1.5 if s < 0 else 1.6), (0, 90*s, 0)):
            cyl((0, 0, 0), r, .1, "woodL", b=.03, n=12)
            cyl((0, 0, .06), r*.62, .04, "woodM", b=0, n=10)
            cyl((0, 0, .09), r*.4, .03, "woodL", b=0, n=9)
    ico((-3, .1, 2.75), (2.1, .95, .45), "moss", 2, .2, 1, angle=30, seed=3)
    ico((3.7, -.2, 2.65), (1.4, .8, .38), "moss", 1, .2, 1, angle=30, seed=7)
    for x, h, r in ((-.5, .8, .45), (.3, 1.05, .5), (1.05, .65, .36)):
        toadstool(x, -.5, 2.55, h, r, "red")
    sweep([(1.9, -1, 1.9), (2.1, -1.9, 2.2), (2.6, -2, 3.2)], [.36, .26, .16], "bark", 6)
    for x in (-5, -2.2, .8, 4.6):
        tuft(x, -1.6, 0, 1.1, "leafA"), tuft(x+.8, 1.5, 0, 1, "leafB")


# The camp ---------------------------------------------------------------------------------------------------------

def campfire():
    for i in range(9):
        a = 40*i
        ico((2.05*cos(rad(a)), 2.05*sin(rad(a)), .3), (.52, .46, .44), "stone" if i % 2 else "stoneD", 1, .25, .8, angle=14, flat=True, seed=i)
    cyl((0, 0, .06), 1.75, .12, "soil", b=.03, n=14)
    for i in range(5):
        with at((0, 0, .1), (0, 0, 72*i)):
            sweep([(1.35, .12, .1), (.12, 0, 1.75)], [.27, .22], "woodM" if i % 2 else "bark", 7)
            cyl((1.38, .12, .1), .22, .05, "woodL", (0, 40, 0), .01, 7)
    ico((0, 0, .3), (.8, .8, .24), "g_red", 1, .3, 1.2, angle=14, flat=True, seed=5)


def tent(main, side, flag):
    # an A-frame with an open flap, 10 wide and 8 deep
    for s in (-1, 1):
        pts = [(0, 0, 6.35), (s*1.7, 0, 3.9), (s*4.35, 0, .12)]
        rows = []
        for y in (-3.6, -1.2, 1.2, 3.6):
            sag = .22 if abs(y) < 2 else 0
            rows.append([(p[0]*(1-.02*sag), y, p[2]-sag*(1 if i == 1 else .4)) for i, p in enumerate(pts)])
        loft([r + [(p[0]-s*.14, p[1], p[2]-.18) for p in r[::-1]] for r in rows], main, 40)
        with at((0, 0, 0)):
            for y in (-3.62, 3.62):
                sweep([(0, y, 6.45), (s*1.72, y, 3.98), (s*4.5, y, .05)], .13, "woodL", 6)
        for y in (-3.1, 0, 3.1):
            sweep([(s*4.2, y, .5), (s*4.86, y, .06)], .05, "cream", 4)
            block(s*4.86, y, 0, .16, .16, .4, "yellow", .03)
        label_pts = [(s*1.78, -3.7, 3.8), (s*4.2, -3.7, .15), (s*2.5, -3.95, .15), (s*1.25, -3.85, 3.2)]
        loft([label_pts, [(x, y+.1, z) for x, y, z in label_pts]], side, 30)
    print_on([(-4.2, .15), (4.2, .15), (0, 6.2)], side, (0, 3.5, 0))
    print_on([(4.2, .15), (-4.2, .15), (0, 6.2)], "matt", (0, 3.45, 0), (90, 0, 180))
    print_on([(-4.2, .15), (4.2, .15), (0, 6.2)], "matt", (0, 3.3, 0))
    sweep([(0, -3.8, 6.45), (0, 3.8, 6.45)], .14, "woodL", 6)
    rbox((0, -1.2, .02), (2.3, 4.6, .55), "blue" if main != "blue" else "yellow", .7, .22)
    rbox((0, .55, .5), (1.8, 1, .35), "cream", .4, .15)
    sweep([(0, -3.75, 6.4), (0, -3.75, 7.3)], .05, "steel", 5)
    print_on([(0, 0), (1.05, .28), (0, .56)], flag, (.03, -3.75, 6.7)), print_on([(0, 0), (0, .56), (-1.05, .28)], flag, (.03, -3.74, 6.7), (90, 0, 180))
    words("BOOKED BY", 0, 3.52, 3.3, .1, side)


def picnic():
    for y in (-.85, 0, .85):
        block(0, y, 3.05, 9, .78, .3, "woodL" if y else "woodM", .07)
    for s in (-1, 1):
        for y in (-.4, .4):
            block(0, s*2.4+y, 1.75, 8.8, .7, .26, "woodL", .06)
        with at((s*3.1, 0, 0)):
            for k in (-1, 1):
                sweep([(0, k*2.2, .05), (0, k*.6, 3.05)], .2, "woodD", 4)
            block(0, 0, 1.45, .3, 5.6, .32, "woodD", .05)
    block(-2.2, -.2, 3.35, 1.9, 1.3, 1.05, "tan", .12)  # the basket
    for i in range(4):
        label(-2.93+.49*i, -.86, 3.88, .2, .8, "woodM")
    sweep([(-2.9, -.2, 4.3), (-2.8, -.2, 5.1), (-1.6, -.2, 5.1), (-1.5, -.2, 4.3)], .09, "woodM", 5)
    cyl((.6, .3, 3.4), .75, .09, "snow", b=.03, n=14), ico((.6, .3, 3.62), (.5, .42, .24), "crust", 1, .2, 1, seed=2)
    cyl((2.1, -.5, 3.72), .32, .75, "red", b=.07, n=10), cyl((2.95, .4, 3.65), .28, .6, "yellow", b=.06, n=10)
    with at((3.4, -.7, 3.36), (0, 0, 12)):
        block(0, 0, 0, 1.1, 1.4, .03, "paper")
        for i in range(4):
            print_on([(-.4, -.03), (.3-.1*(i % 2), -.03), (.3-.1*(i % 2), .03), (-.4, .03)], "ink", (0, .4-.26*i, .04), (0, 0, 0))


def camp_chair():
    for s in (-1, 1):
        for k in (-1, 1):
            sweep([(s*1.15, k*1.1, .06), (s*1.15, -k*.85, 1.75)], .09, "steel", 6)
        sweep([(s*1.15, .85, 1.6), (s*1.2, 1.25, 3.5)], .09, "steel", 6)
        block(s*1.2, -.05, 2.4, .32, 2.2, .14, "navy", .05)
        sweep([(s*1.2, -.95, 1.7), (s*1.2, -.95, 2.42)], .08, "steel", 5)
    rbox((0, -.05, 1.5), (2.3, 2, .3), "green", .3, .12)
    with at((0, 1.12, 1.7), (-12, 0, 0)):
        rbox((0, 0, 0), (2.3, .3, 1.9), "green", .13, .1)
        with at((0, -.17, 1.1)):
            words("BOSS", 0, 0, 0, .62, "cream")


def coolbox():
    rbox((0, 0, .02), (3.7, 2.4, 1.7), "blue", .3, .1), rbox((0, 0, 1.7), (3.9, 2.6, .62), "snow", .34, .16)
    block(0, -1.22, .75, 1.7, .06, .5, "snow", .02), words("LUNCH", 0, -1.262, 1, .4, "blue")
    for s in (-1, 1):
        block(s*1.95, 0, 1.05, .22, 1.1, .26, "snow", .06)
    sweep([(-1.75, -.2, 2.1), (-1.6, -.2, 2.6), (1.6, -.2, 2.6), (1.75, -.2, 2.1)], .1, "steel", 6)


def mushrooms():
    toadstool(-.2, .3, 0, 2.5, 1.45, "red", "g_mint")
    toadstool(1.25, -.55, 0, 1.6, .85, "orange", "g_mint", 6)
    toadstool(-1.35, -.8, 0, 1.25, .7, "red", "g_mint", -6)
    toadstool(.35, -1.35, 0, .8, .45, "violet", "g_mint")
    for x, y in ((-1.6, .6), (1.5, .6), (-.3, -1.6), (.9, 1.3)):
        tuft(x, y, 0, .8, "leafB", 4)


def bush():
    ico((0, 0, 1.7), (1.95, 1.85, 1.75), "leafC", 2, .3, 1.2, angle=22, seed=1)
    ico((.6, -.6, 2.5), (1.35, 1.25, 1.2), "leafA", 2, .3, 1.3, angle=22, seed=4)
    ico((-.7, .3, 2.7), (1.1, 1.1, 1), "leafB", 1, .3, 1.3, angle=22, seed=6)
    for i in range(12):
        a, z = 137.5*i, .9 + .24*i
        r = 1.9*(1-((z-1.7)/2.6)**2)**.5
        ball((r*cos(rad(a)), r*sin(rad(a))-.15, z), .2, "red" if i % 3 else "pink", n=7)


def hedge():
    for i, (x, z, s, m) in enumerate(((-3.2, 1.8, 1.05, "leafC"), (0, 2.1, 1.2, "leafA"), (3.1, 1.75, 1.05, "leafC"))):
        ico((x, 0, z), (2.05*s, 1.8, 1.75*s), m, 2, .28, 1.3, angle=22, seed=i+2)
    for i, (x, z, m) in enumerate(((-2, 3.4, "leafB"), (1.4, 3.7, "leafB"), (3.6, 3, "leafA"))):
        ico((x, -.2, z), (1.3, 1.2, .95), m, 1, .3, 1.3, angle=22, seed=i+11)
    for i in range(6):
        leaf(-3.6+1.45*i, -1.5, 1.2+.5*(i % 3), .9, "leafB", 180+rnd.uniform(-35, 35), 25)


def log_pile():
    for x in (-4.1, 4.1):
        for y in (-1.6, 1.6):
            block(x, y, 0, .35, .35, 4, "woodD", .06)
    for r, (z, n) in enumerate(((.62, 3), (1.72, 3), (2.78, 2))):
        for i in range(n):
            y = (i-(n-1)/2)*1.16
            with at((rnd.uniform(-.12, .12), y, z), (0, 90, 0)):
                q = .57
                cyl((0, 0, 0), q, 8.6-r*.3, "bark" if (i+r) % 2 else "woodD", b=0, n=9)
                for s in (-1, 1):
                    cyl((0, 0, s*(4.32-r*.15)), q*.86, .05, "woodL", b=0, n=9), cyl((0, 0, s*(4.35-r*.15)), q*.4, .04, "woodM", b=0, n=8)
    ico((-1.6, .2, 3.4), (1.7, 1, .28), "moss", 1, .2, 1, angle=30, seed=4)


def wood_shed():
    for x in (-6.7, 0, 6.7):
        for y in (-1.6, 1.6):
            block(x, y, 0, .5, .5, 6.6 if y > 0 else 7, "woodD", .07)
    for z in (.35, 3.45):
        block(0, 0, z, 13.6, 3.4, .28, "woodM", .05)
    for i in range(5):
        block(0, 1.75, .6+1.2*i, 13.5, .2, 1.02, "woodM" if i % 2 else "woodL", .04)
    n = 0
    for row, z in enumerate((.98, 1.82, 2.66, 4.08, 4.92)):
        for i in range(12):
            x = -6 + 1.09*i + (.4 if row % 2 else 0)
            if abs(x) < .45 or (row == 4 and i in (3, 4, 9)):
                continue
            n += 1
            with at((x, -.1, z), (90, 0, 0)):
                cyl((0, 0, 0), .43, 2.9, "bark", b=0, n=7), cyl((0, 0, 1.47), .37, .04, "woodL" if n % 3 else "crust", b=0, n=7)
    with at((0, 0, 6.95), (-7, 0, 0)):
        block(0, 0, 0, 14, 4, .34, "leafC", .08)
        for x in range(-6, 7, 2):
            block(x, 0, .3, .24, 4.02, .12, "woodD", .03)
    block(-3.4, -2.02, 5.72, 4.6, .14, .95, "woodL", .05), words("TAKE ONE. SIGN HERE.", -3.4, -2.11, 6.19, .36)


def hives():
    for i, (x, m) in enumerate(((-1.35, "yellow"), (1.35, "teal"))):
        with at((x, .1*i, 0)):
            for a in (-.8, .8):
                for b in (-1, 1):
                    block(a, b, 0, .22, .22, .9, "woodD", .04)
            block(0, 0, .85, 2.3, 2.8, .22, "woodM", .05), block(0, 0, 1.05, 2.1, 2.5, 1.25, m, .1), block(0, 0, 2.3, 2.1, 2.5, 1.1, "cream", .1), block(0, 0, 3.4, 2.4, 2.9, .3, "steel", .08)
            block(0, -1.27, 1.2, 1.2, .06, .2, "ink", .02), block(0, -1.45, 1.05, 1.5, .5, .12, "woodL", .04)
            for s in (-1, 1):
                block(s*.0, -1.28, 2.85, .8, .08, .18, "woodD", .03)
            for k in range(3):
                with at((-.6+.6*k, -1.7+.2*k, 3.95-.7*k), (0, 0, 40*k)):
                    ball((0, 0, 0), (.24, .15, .15), "yellow", n=8), block(.02, 0, -.15, .09, .31, .3, "ink", .03)
                    for s in (-1, 1):
                        ball((0, s*.17, .15), (.1, .17, .04), "snow", n=6)


def outhouse():
    block(0, 0, 0, 5, 5, .4, "woodD", .1)
    for s in (-1, 1):
        for i in range(4):
            block(s*2.2, -1.7+1.13*i, .4, .24, 1.05, 7.1, "woodM" if i % 2 else "woodL", .05)
            block(-1.7+1.13*i, 2.2, .4, 1.05, .24, 7.1, "woodL" if i % 2 else "woodM", .05)
    for x in (-1.85, 1.85):
        block(x, -2.2, .4, .75, .3, 7.1, "woodD", .06)
    with at((-1.4, -2.3, .5), (0, 0, -9)):
        for i in range(3):
            block(.5+.93*i, 0, 0, .87, .2, 6.5, "woodL" if i % 2 else "woodM", .05)
        for z in (1.1, 5.2):
            block(1.4, -.16, z, 2.6, .12, .42, "woodD", .04)
        with at((1.4, -.13, 4.1), UPRIGHT):  # the moon in the door
            plate(arcpts(.55, 60, 300, 12) + arcpts(.42, 285, 75, 10, (.22, 0)), .04, "ink", b=0)
        cyl((2.5, -.25, 3.1), .14, .3, "brass", UPRIGHT, .04, 8)
    with at((0, 0, 7.4), (6, 0, 0)):
        block(0, 0, 0, 5.4, 5.5, .35, "darkred", .1)
        for x in (-2, -1, 0, 1, 2):
            block(x, 0, .3, .2, 5.5, .14, "red", .04)
    block(0, -2.42, 6.95, 3.3, .14, .62, "cream", .05), words("MEETING ROOM 4", 0, -2.51, 7.26, .33, "ink")
    for x, y in ((-2.4, -2), (2.4, -1.4), (2.3, 2)):
        tuft(x, y, .1, 1, "leafB")


def canoe():
    for x in (-3.8, 3.8):
        for s in (-1, 1):
            sweep([(x, s*1.5, 0), (x, 0, 1.55)], .16, "woodD", 5)
        block(x, 0, 1.1, .3, 2.1, .25, "woodD", .04)
    rings = []
    for i in range(11):
        t = i/10*2-1
        w, z = 1.45*(1-abs(t)**2.6)+.04, 1.45+.95*abs(t)**3
        top = 3.05+.75*abs(t)**3
        x = 6.9*t
        rings.append([(x, -w, top), (x, -w*.86, (z+top)/2-.12), (x, -w*.4, z), (x, w*.4, z), (x, w*.86, (z+top)/2-.12), (x, w, top), (x, w*.86, top-.05), (x, w*.3, z+.28), (x, -w*.3, z+.28), (x, -w*.86, top-.05)])
    loft(rings, "red", 30)
    for s in (-1, 1):
        sweep([(6.9*t/5, s*(1.45*(1-abs(t/5)**2.6)+.06), 3.08+.75*abs(t/5)**3) for t in range(-5, 6)], .11, "cream", 5)
    for x in (-2.6, 2.6):
        block(x, 0, 2.7, .8, 2.5, .16, "woodL", .05)
    with at((0, -.3, 3.05), (0, 0, 7)):
        sweep([(-3.4, 0, 0), (2.2, 0, .1)], .1, "woodL", 6)
        plate([(0, -.35), (1.4, -.3), (1.6, 0), (1.4, .3), (0, .35)], .12, "yellow", (2.1, 0, .03), b=.04, seg=1)
    words("EXPENSES", 0, -1.35, 2.35, .6, "cream")


def signpost():
    sweep([(0, 0, 0), (.04, 0, 3.5), (-.04, 0, 6.9)], [.32, .28, .24], "woodD", 7)
    for i, (z, turn, m, s, d) in enumerate(((5.55, -8, "woodL", "CAR PARK", 1), (4.45, 6, "woodM", "BEARS", -1), (3.35, -4, "woodL", "HR", 1))):
        with at((0, -.3, z), (0, turn, 0)):
            w = 1.42
            pts = [(-w, -.42), (w-.4, -.42), (w, 0), (w-.4, .42), (-w, .42)]
            plate([(x*d, y) for x, y in pts], .2, m, (0, .1, 0), UPRIGHT, .05, 1)
            words(s, -.1*d, -.112, 0, .46 if len(s) < 7 else .36, "ink")
    ico((0, 0, .1), (.9, .8, .4), "stoneD", 1, .3, .8, angle=14, flat=True, seed=2)
    tuft(.6, -.5, 0, 1), tuft(-.7, .3, 0, .9, "leafA")


def lantern_post():
    sweep([(0, 0, 0), (0, 0, 5.5), (.1, 0, 6.4), (.9, 0, 6.75)], [.26, .2, .18, .14], "woodD", 7)
    with at((.95, 0, 5.05)):
        cyl((0, 0, 1.52), .09, .4, "gunmetal", b=.02, n=6), cyl((0, 0, 1.2), .5, .3, "gunmetal", b=.08, n=10, r2=.24), cyl((0, 0, .1), .48, .2, "gunmetal", b=.05, n=10)
        cyl((0, 0, .62), .34, .85, "g_yellow", b=.1, n=9)
        for a in range(0, 360, 90):
            block(.42*cos(rad(a)), .42*sin(rad(a)), .15, .08, .08, .95, "gunmetal")
    ico((0, 0, .1), (.8, .7, .4), "stoneD", 1, .3, .8, angle=14, flat=True, seed=3), tuft(-.6, -.4, 0, .9)


# On the walls of trees ---------------------------------------------------------------------------------------------

def nest_box():
    block(0, -.55, 0, 1.6, 1.1, 2, "woodL", .08)
    with at((0, -.6, 2), (0, 0, 0)):
        for s in (-1, 1):
            with at((0, 0, .42), (0, s*32, 0)):
                block(s*.55, 0, -.02, 1.4, 1.6, .16, "darkred", .05)
    dot(0, -1.112, 1.2, .36, "ink", 12), sweep([(0, -1.1, .55), (0, -1.65, .55)], .07, "woodD", 5)
    for s in (-1, 1):
        dot(s*.13, -1.12, 1.24, .08, "g_yellow", 7)


def shelf_fungus():
    for x, z, r in ((-.5, 0, .9), (.55, .85, .75), (-.35, 1.75, .6), (.3, 2.45, .42)):
        with at((x, 0, z)):
            lathe(soft([(0, .32), (r*.7, .3), (r, .12), (r*.9, 0), (0, -.12)], .1), ["orange", "orange", "cream", "tan"], arc=180, start=180, n=9)


def carving():
    plate(arcpts(1.6, 0, 340, 15), .16, "woodL", (0, .02, 0), UPRIGHT, .05, 1)
    with at((0, -.15, 0)):
        print_on([(0, -.95), (.95, .1), (.85, .62), (.45, .75), (0, .4), (-.45, .75), (-.85, .62), (-.95, .1)], "woodD")
        words("J + HR", 0, -.012, .05, .42, "woodL")


def trail_sign():
    block(0, -.1, -.95, 4, .2, 1.9, "woodM", .08), block(0, -.22, -.78, 3.6, .06, 1.56, "darkgreen", .04)
    words("NIGHT HIKE", 0, -.26, .38, .5, "cream"), words("MANDATORY FUN", 0, -.26, -.12, .36, "yellow"), words("5 BUSINESS DAYS", 0, -.26, -.5, .28, "cream")


def eyes():
    for s in (-1, 1):
        ball((s*.5, -.03, 0), (.34, .1, .26), "g_yellow", n=10), ball((s*.46, -.11, 0), (.09, .06, .22), "ink", n=7)


def vines():
    for x, l in ((-1.6, 3.4), (-.7, 4.6), (.35, 3.8), (1.4, 4.9)):
        sweep([(x, -.1, 0), (x+.14, -.2, -l*.5), (x-.05, -.15, -l)], [.09, .08, .04], "leafC", 5)
        for i in range(int(l*1.6)):
            leaf(x+.05, -.18, -.4-.6*i, .55, "leafB" if i % 2 else "leafA", 150 if i % 2 else 215, -50)


def tree_top():
    """Sits on a wall of trees: three crowns, 15 wide, cheap because there are hundreds."""
    for i, (x, y, z, s, m) in enumerate(((-5, .2, 1.3, 3.3, "leafC"), (-.2, -.2, 2, 3.7, "leafA"), (4.9, .1, 1.2, 3.2, "leafC"))):
        ico((x, y, z), (s, s*.82, s*.78), m, 2 if i == 1 else 1, .3, 1.1, angle=20, flat=True, seed=i+3)
    ico((2.6, .1, 3.9), (1.9, 1.7, 1.6), "leafB", 1, .3, 1.1, angle=20, flat=True, seed=9)


def pine_top():
    for x, s, m in ((-4.7, .85, "leafC"), (.2, 1.1, "darkgreen"), (4.9, .9, "leafC")):
        for k in range(3):
            cyl((x, 0, (.6+2.1*k)*s), (2.9-.75*k)*s, 3.1*s, m, b=0, n=7, r2=.12*s)


MODELS = {
    "CampFire": piece(campfire, (5, 5, 2)),
    "OldTree": piece(old_tree), "BirchTree": piece(birch),
    "MossBoulder": piece(boulder, (7, 6, 5)), "TreeStump": piece(stump, (3.5, 3.5, 4.4)), "FallenLog": piece(fallen, (14, 4, 3.8)),
    "CampTent": piece(lambda: tent("orange", "cream", "teal"), (10, 8, 7.2)), "CampTentB": piece(lambda: tent("teal", "cream", "red"), (10, 8, 7.2)),
    "PicnicTable": piece(picnic, (9, 6, 5)), "CampChair": piece(camp_chair, (3, 3, 3.6)), "CoolBox": piece(coolbox, (4, 3, 2.6)),
    "MushroomRing": piece(mushrooms, (4, 4, 3.2)), "BerryBush": piece(bush, (4, 4, 4)), "WildHedge": piece(hedge, (9, 4, 5)),
    "LogPile": piece(log_pile, (9, 4, 4)), "WoodShed": piece(wood_shed, (14, 4, 7.5)), "BeeHives": piece(hives, (5, 4, 4)), "OutHouse": piece(outhouse, (5, 5, 8.5)),
    "TrailCanoe": piece(canoe, (14, 4, 4)), "TrailPost": piece(signpost, (3, 3, 7)), "LanternPost": piece(lantern_post, (2.5, 2.5, 7)),
    "NestBox": piece(nest_box, (2.2, 1.7, 3), "wall"), "ShelfFungus": piece(shelf_fungus, (2.6, 1, 3), "wall"), "TreeCarving": piece(carving, (3, .3, 3), "wall"),
    "TrailSign": piece(trail_sign, (4, .4, 2), "wall"), "NightEyes": piece(eyes, (1.7, .3, .5), "wall"), "HangingVines": piece(vines, (4, .8, 5), "wall"),
    "TreeTop": piece(tree_top, (15, 6, 7)), "PineTop": piece(pine_top, (14, 6, 8)),
}

if __name__ == "__main__":
    run(MODELS)
