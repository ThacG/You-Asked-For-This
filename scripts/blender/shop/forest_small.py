"""What stands and lies around in the forest, built after assets/previews/Concept_Forest_Models2.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from woods import *

ORANGE = "orange:ceramic"


# Trees ---------------------------------------------------------------------------------------------------------------

def bough(z, a, long, wide, rise, m):
    """A branch of a pine: folded along its middle, with a ragged edge that hangs."""
    with at((0, 0, z), (0, 0, a)):
        rows = []
        for t, k in ((0, .2), (.26, .8), (.36, .42), (.56, .92), (.66, .42), (.84, .5), (1, .02)):
            x, y = long*t, wide*k
            h = rise*t-(rise+long*.3)*t*t
            rows.append([(x+.1*long*k, -y, h-.42*y), (x, 0, h+.12*wide*(1-t)), (x+.1*long*k, y, h-.42*y)])
        both(rows, m, 50, .03)


def tall_pine():
    rnd.seed(4)
    sweep([(0, 0, -.4), (0, 0, .5), (.1, 0, 3), (.1, .1, 9), (0, 0, 20), (0, 0, 34)], [2.9, 2.1, 1.6, 1.25, .7, .08], BARK, 11)
    for i in range(6):
        a = i*60+u(-14, 14)
        sweep([(1.2*cos(rad(a)), 1.2*sin(rad(a)), 3), (2.3*cos(rad(a)), 2.3*sin(rad(a)), .9), (4*cos(rad(a)), 4*sin(rad(a)), -.2)], [.7, .65, .16], BARK, 5)
    tiers = 9
    for k in range(tiers):
        t = k/(tiers-1)
        n = (13, 13, 12, 11, 11, 10, 9, 7, 5)[k]
        for i in range(n):
            bough(9.4+23.6*t**.94+u(-.4, .4), i*360/n+k*37+u(-7, 7), (9.8*(1-t)**.9+1.1)*u(.88, 1.1), (1.95*(1-t)+.66)*u(.9, 1.1), 1.5*(1-t)+.2, ("pine:leaf", "leafC:leaf", "pine:leaf", "leafD:leaf")[(i+k) % 4])
    sweep([(0, 0, 32), (.05, 0, 36)], [.5, .02], "pine:leaf", 6)
    ico((0, 0, .1), (3.4, 3.4, .9), MOSS, 2, .3, .9)
    for a in range(0, 360, 72):
        broad(2.9*cos(rad(a)), 2.9*sin(rad(a)), 0, 5, 1.3, .3, m=("fern:leaf", "leafD:leaf"))


def far_pine():
    """For the rows behind the border: from there nobody sees more than the outline."""
    rnd.seed(5)
    sweep([(0, 0, -.6), (0, 0, 9), (0, 0, 29.6)], [1.3, .8, .3], BARK, 6)
    for k in range(7):
        t, n = k/6, 8
        r, z = 8.6*(1-t)**.86+1.2, 8+22.6*t
        rows = [[], [], []]
        for i in range(n*2+1):
            a, out = (i % (n*2))*pi/n+k, r*(1 if i % 2 else .62)
            rows[0].append((.02*cos(a), .02*sin(a), z+3.4*(1-t)+1.8))
            rows[1].append((out*.55*cos(a), out*.55*sin(a), z+1.6*(1-t)+.5))
            rows[2].append((out*cos(a), out*sin(a), z-(1.6*(1-t)+.3)*(1 if i % 2 else .3)))
        both([r_[::-1] for r_ in rows], ("pine:leaf", "leafC:leaf")[k % 2], 50, .03)
    sweep([(0, 0, 29), (0, 0, 32.4), (0, 0, 35.6)], [.5, 1.1, .02], "pine:leaf", 7)


def oak():
    """Older than the company, and it shows in the roots."""
    rnd.seed(8)
    ring = lambda a, r, z: (r*cos(rad(a)), r*.9*sin(rad(a)), z)
    core = S.limb([(0, 0, -.4), (.2, 0, 4), (-.2, .1, 8), (.2, .2, 12.4)], [4.5, 3.6, 3.1, 2.2], 9, .2, .3)
    wrap = [S.limb([ring(a, 5, -.4), ring(a+t*.3, 4, 3), ring(a+t*.7, 3.1, 8), ring(a+t, 2.3, 12.6)], [1.35*k, 1.1*k, .95*k, .7*k], 5, .2, .5) for a, t, k in ((-40, 60, 1), (10, -45, .8), (58, 55, 1.1), (112, -40, .9), (165, 60, 1.1), (222, -50, 1))]
    lines = (([(-2, .2, 7.6), (-5.6, -1, 10), (-8, -.8, 9), (-10.6, -.2, 11.2), (-12.6, .2, 10.8)], 1.6), ([(-1, .4, 11), (-3.8, .6, 14.6), (-3.2, .2, 17.4), (-5.4, 0, 20)], 1.7),
             ([(1, .4, 11), (3.6, 1, 14.4), (3, .4, 17.6), (5.4, .6, 20.4)], 1.7), ([(2, 0, 7.4), (5.8, -.8, 9.4), (8.2, -.6, 11.8), (10.6, 0, 11.2), (12.8, .2, 13)], 1.6), ([(0, 2, 9), (.8, 5, 12.6), (-.2, 7, 15.6)], 1.4))
    boughs = [S.limb(l, [r*k for k in ((1, .7, .54, .38, .16) if len(l) == 5 else (1, .7, .48, .2) if len(l) == 4 else (1, .6, .25))], 5, .2, .9) for l, r in lines]
    feet = roots(12, 4, 13, 5, 1.7, 22, 10, skip=((-90, 15),))
    shape = S.join(core, *wrap, *boughs, *feet, k=.3)
    hollow = S.ball((.2, -4.4, 2.4), (1.2, 3, 3.9), (6, 0, 0))
    S.sculpt(S.cut(shape, hollow, k=.3), (-14, -13, -.4), (14, 13, 21), BARK, 3150, 220, tone=lambda m: "ink:soil" if hollow(np.array([m], np.float32))[0] < .16 else None)
    S.sculpt(mossed(shape, 2.6, 1.8, 2, .13, 1.4, .36), (-14, -13, -.2), (14, 13, 6), MOSS, 520, 170)
    S.sculpt(mossed(shape, 8.6, 1.4, 4, .13, 1.4, .5), (-12, -4, 7), (12, 8, 17), MOSS, 320, 150)
    for i, (c, r, n) in enumerate((((-12.4, 0, 12.6), (3.6, 3.2, 1.9), 28), ((-7.2, -1, 13), (3, 2.6, 1.7), 20), ((-5.8, 0, 21.4), (4.2, 3.8, 2.3), 36), ((.2, .4, 23), (4, 3.6, 2.2), 32), ((5.8, .6, 21.8), (4.2, 3.8, 2.3), 36), ((8, -.6, 14.8), (3, 2.6, 1.7), 20), ((12.6, .2, 14.8), (3.6, 3.2, 1.9), 28), ((-.2, 7.2, 17), (4, 3.4, 2.1), 28))):
        crown(c, r, n, i, 1.35)
    for x, y, h, r in ((-4.8, -5.6, 2.3, 1.3), (-6.3, -5.2, 1.7, 1), (-3.6, -7, 1.4, .9), (4.9, -5.6, 2.1, 1.2), (6.5, -4.8, 1.6, .9), (-9, -3.4, 1.4, .9), (9.4, -3, 1.4, .9)):
        toadstool(x, y, .1, h, r, "orange:ceramic", n=8, glow="g_fire")
    for a, z, r in ((-52, 5.4, 1), (-40, 4.4, .8)):
        d = Vector((cos(rad(a)), sin(rad(a)), 0))
        hit = S.touch(shape, tuple(d*9+Vector((0, 0, z))), tuple(-d), 8)
        if hit:
            toadstool(hit[0], hit[1], z-.4, 1, r, "orange:ceramic", n=8, glow="g_fire", lean=(-d.y*16, d.x*16))


def birch():
    rnd.seed(2)
    trunk = [(0, 0, -.4), (.15, 0, 6), (-.1, .1, 13), (.2, 0, 20), (.1, 0, 23)]
    line = curve(trunk, 4)
    sweep(line, [1.05-.75*i/(len(line)-1) for i in range(len(line))], "birch:paper", 10)
    for i in range(26):                                             # the dark marks go around it
        z = .8+i*.78+u(-.2, .2)
        r, a = 1.05-.75*z/23.4, u(0, 360)
        x = np.interp(z, [p[2] for p in line], [p[0] for p in line])
        torus((x, 0, z), r+.005, .1+.1*(i % 3 == 0), "charcoal:bark", n=4, k=4, arc=u(50, 130), start=a)
    for a in range(0, 360, 72):
        sweep([(.6*cos(rad(a)), .6*sin(rad(a)), 1.4), (1.9*cos(rad(a+9)), 1.9*sin(rad(a+9)), -.2)], [.55, .12], "charcoal:bark", 5)
    tones = ("mossy:leaf", "fern:leaf", "pineL:leaf", "leafD:leaf")
    for i, (z, a, l, up, r) in enumerate(((10.4, 15, 3.4, 2.4, 2.4), (11.6, 195, 3.9, 3, 2.7), (13.4, 100, 3.3, 2.6, 2.3), (14.4, 310, 3.8, 2.8, 2.7), (16.4, 215, 3.3, 2.6, 2.5), (17.6, 40, 3.1, 2.4, 2.5))):
        c, s_ = cos(rad(a)), sin(rad(a))
        sweep([(0, 0, z), (l*.6*c, l*.6*s_, z+up*.7), (l*c, l*s_, z+up)], [.32, .22, .08], "birch:paper", 5)
        crown((l*1.05*c, l*1.05*s_, z+up+.6), (r, r, r*.86), 30, i, 1.15, tones, "leafD:foliage", -.85)
    crown((.1, 0, 23.6), (3, 2.9, 2.7), 44, 9, 1.15, tones, "leafD:foliage", -.8)
    for a in range(0, 360, 90):
        broad(1.3*cos(rad(a)), 1.3*sin(rad(a)), 0, 5, 1.2, .34, m=("fern:leaf", "leafD:leaf"))


# Stones and wood -----------------------------------------------------------------------------------------------------

def smile():
    """The board. It has agreed to everything since the stone age."""
    rnd.seed(3)
    g = np.random.default_rng(12)
    planes = [((0, -1, .05), 2.5), ((.05, 1, .1), 2.6), ((-1, 0, .15), 4.3), ((1, .05, .11), 4), ((-.72, -.7, .1), 3.6), ((.74, -.68, .08), 3.75), ((-.7, .7, .1), 3.8), ((.7, .7, .1), 3.8), ((.14, -.06, 1), 12.9), ((-.72, -.1, .7), 10), ((.6, -.1, .8), 11.1), ((0, -.62, .78), 10.5)]
    planes = [(np.array(n, np.float32)/np.linalg.norm(n), r) for n, r in planes]
    def slab(p):
        d = np.full(len(p), -99., np.float32)
        for n, r in planes:
            d = -S.smin(-d, -(p @ n-r), .34)
        return d
    crack = S.path([(.5, -2.9, 13), (.2, -2.8, 11), (.34, -2.8, 9.8)], [.13, .09, .03], .02)
    side = S.path([(-2.4, -3, 5.4), (-2, -3, 4), (-2.3, -3, 2.6), (-1.9, -3, 1.4)], [.03, .12, .1, .03], .02)
    shape = S.rough(slab, .07, 2.2, 4)
    front = lambda x, z: (S.touch(shape, (x, -6, z), (0, 1, 0), 8) or (0, -2, 0))[1]
    curve_ = [(1.95*sin(t), 8.3-1.5*cos(t)) for t in np.linspace(-1.25, 1.25, 11)]
    face = [S.ball((s*1.1, front(s*1.1, 9.4), 9.4), (.46, .6, .66)) for s in sides2]
    mouth = S.path([(x, front(x, z), z) for x, z in curve_], .3, .05)
    S.sculpt(S.cut(shape, *face, mouth, crack, side, k=.1), (-5, -3.4, -.4), (5, 3.4, 13.4), STONED, 2700, 170, tone=lambda m: STONE if sin(m[0]*.9+m[2]*.5) > .2 else None)
    for s in sides2:                                                    # the dark lies in the hollows
        with at((s*1.1, front(s*1.1, 9.4)+.4, 9.4), (90, 0, 0)):
            ico((0, 0, 0), (.5, .68, .16), "ink:soil", 2)
    P = [(x, front(x, z)+.2, z) for x, z in curve_]
    sweep(P, [.1]+[.27]*9+[.1], "ink:soil", 6)
    clear = lambda m: not (m[1] < 0 and abs(m[0]) < 2.4 and m[2] < 10.9)
    S.sculpt(mossed(shape, 10.6, 1.7, 5, .24, .9, -.35), (-5, -3.6, 5), (5, 3.6, 13.8), MOSS, 900, 120, keep=clear)
    drips([(x, front(x, 10.6)-.05, 10.7+u(-.3, .5)) for x in (-2.7, -2.3, 2.2, 2.7)], long=1.7, w=.34)
    cushion_ = [(-3.4, -2.7, 0), (3.3, -2.6, 0), (0, -3, 0), (-3.6, 1.6, 0), (3.6, 1.8, 0)]
    for x, y, z in cushion_:
        ico((x, y, z), (1.1, .8, .45), MOSS, 1, .2)
    for a, r in ((200, 4.2), (232, 3.8), (262, 3.1), (292, 3.4), (326, 4.1), (60, 3.6), (130, 3.6)):
        broad(r*cos(rad(a)), r*.86*sin(rad(a)), 0, 8, 1.9, .36, m=("fern:leaf", "leafD:leaf", "pineL:leaf"))


def boulder():
    rnd.seed(6)
    big = S.join(S.boulder((-.8, .3, 2.4), (11, 8.6, 12.6), 12, .5, .22, (0, 9, 6)), S.boulder((3, .2, 1.4), (7.4, 7.4, 7.6), 10, .5, .25, (0, 20, 30)), k=.8)
    shape = S.rough(S.join(big, S.boulder((-4.8, -3.9, .5), (3.8, 3, 2.9), 10, .3, .1), k=.12), .1, 2.2, 3)
    S.sculpt(shape, (-7.6, -5.8, -.4), (7.4, 5.6, 9), STONED, 2100, 130, tone=lambda m: STONE if sin(m[0]*1.1+m[2]*.8)+sin(m[1]*1.4) > .7 else None)
    S.sculpt(mossed(shape, 5, 2.8, 1, .22, 1.2, .5), (-7.4, -5.6, 1), (7.4, 5.6, 9.4), MOSS, 1300, 150)
    fern(5, -3.8, 0, 4.4, 8, 7, 1.5), fern(-6.2, -2, 0, 3.4, 7, 6, 1.5), tuft(-1.4, -5, 2.8, 16, 1.1, ("fern:leaf", "pineL:leaf")), tuft(1.8, -5, 2.2, 12, 1, ("fern:leaf", "pineL:leaf"))


def fallen():
    rnd.seed(7)
    line = [(-13.8, -.5, 1.9), (-7, 0, 2), (0, .2, 2.2), (4.8, 0, 3), (8.6, .4, 5.8), (10.4, .4, 7.8)]
    trunk = S.join(S.limb(line, [2.05, 2.1, 1.95, 1.55, .85, .25], 11, .22, .5), S.limb([(4.6, 0, 3.4), (7.4, -1, 2.8), (9.8, -2, 1.2)], [.9, .6, .3], 6, .2, .8),
                   S.limb([(1.6, .2, 3.6), (2.4, .3, 5.6), (3.3, .3, 6.8)], [.6, .45, .3], 5, .15, 1), S.limb([(6, .2, 4.4), (6, .4, 6.4), (6.8, .5, 7.8)], [.5, .36, .12], 5, .15, 1), k=.35)
    S.sculpt(S.cut(trunk, S.ball((-14.8, -.5, 1.9), (3, 1.3, 1.3)), k=.2), (-14.2, -3.2, -.3), (10.9, 2.8, 8.6), BARK, 3000, 210,
             tone=lambda m: "trunkD:soil" if m[0] < -12.2 and ((m[1]+.5)**2+(m[2]-1.9)**2) < 1.55 else "crust:wood" if m[0] < -14.08 else None)
    S.sculpt(mossed(trunk, 3.2, 1.3, 4, .15, 1.5, .4), (-13.4, -2.6, .8), (8, 2.6, 7), MOSS, 1000, 190)
    drips([(x, -1.4+u(-.1, .2), 2.4+max(0, x)*.2) for x in (-11, -10.6, -7, -6.6, -5.6, -3, -2.6, -1.2, .8, 1.2, 2.6)], long=1.7, w=.36)
    broad(-9.6, -3, 0, 10, 2.3, .36, m=("fern:leaf", "leafD:leaf", "pineL:leaf")), fern(-6.4, 2.8, 0, 4.4, 8, 7, 1.7), fern(5.6, 2.2, 0, 3.4, 7, 6, 1.7), broad(9.4, -1.6, 0, 8, 1.6, .36, m=("fern:leaf", "leafD:leaf"))
    hewn((-4, -2.7, .4), (1.9, 1.6, 1.3), STONED, 90, 26, 10, .12, .2)


def stump():
    rnd.seed(9)
    shape = S.join(S.limb([(0, 0, -.4), (0, 0, 2), (.1, 0, 4.4)], [3, 2.45, 2.3], 11, .24, .1), *roots(8, 2.2, 5.2, 3, 1.15, 22), k=.35)
    S.sculpt(S.cut(shape, S.block((0, 0, 6.8), (9, 9, 6), .05), k=.05), (-5, -5, -.3), (5, 5, 4.2), BARK, 2300, 130, tone=lambda m: "crust:wood" if m[2] > 3.68 else None)
    for r in (.7, 1.3, 1.8):
        torus((.05, 0, 3.8), r, .05, "woodM:wood", n=14, k=4)
    S.sculpt(mossed(shape, .9, 1.1, 2, .08, .7, .35), (-5.4, -5.4, -.2), (5.4, 5.4, 2.6), MOSS, 900, 60)
    with at((-.5, -.2, 3.75), (0, 0, -12)):                             # the axe, left in the middle of a sentence
        way = lambda t: (1.5+3.6*t, 0, 1.35+1.9*t+.35*sin(pi*t))
        sweep([(-.5, 0, .55)]+[way(t) for t in (0, .3, .6, .8)], [.19, .21, .2, .19, .2], "woodL:wood", 7)
        sweep([way(t) for t in (.62, .85, 1.02)], [.26, .25, .3], "brick:leather", 7)
        with at((.2, 0, .9), (0, -28, 0)):                              # its edge is in the wood
            loft([[(-a, -w, z), (b_, -w, z), (b_, w, z), (-a, w, z)] for z, a, b_, w in ((.62, .42, .5, .3), (.1, .4, .46, .3), (-.5, .55, .6, .18), (-1.25, .95, .95, .03))], "steel:metal", 30)
    for x, y, h, r in ((-3.6, -2.6, 1.5, .9), (-4.3, -1.6, 1, .6), (2.6, -3.4, 1.2, .8), (3.8, -2.8, .8, .5), (-2.6, -3.5, .8, .5)):
        toadstool(x, y, 0, h, r, ORANGE, ("cream:paper", 5), n=9)
    broad(3.6, 1.6, 0, 8, 2, .36, m=("fern:leaf", "leafD:leaf")), broad(-3.4, 2.2, 0, 8, 2, .36, m=("fern:leaf", "leafD:leaf")), hewn((-1.8, -4, .4), (1.9, 1.5, 1.2), STONED, 90, 26, 10, .12, .2)


def ferns():
    rnd.seed(1)
    fern(0, 0, 0, 4.4, 9, 9, 1.35), fern(.2, .2, .1, 4, 5, 8, 2.6, start=20)
    hewn((1.5, -2, .4), (1.9, 1.4, 1.2), STONED, 90, 26, 10, .12, .2)
    broad(-1.4, -1.6, 0, 6, 1.1, .36, m=("leafD:leaf", "fern:leaf"))


def toadstools():
    rnd.seed(2)
    red = "hullred:ceramic"
    toadstool(-.7, 0, 0, 3.5, 2.1, red, ("cream:paper", 17), (3, -4), 20)
    toadstool(1.8, .3, 0, 2.2, 1.35, red, ("cream:paper", 12), (0, 7), 17)
    toadstool(.9, -1.5, 0, 1.25, .8, red, ("cream:paper", 8), (4, 0), 12)
    for x, y, h, r in ((-.7, 0, 2.7, .62), (1.8, .3, 1.6, .42)):               # the ring under the cap
        lathe([(r*.7, h+.12), (r*1.25, h-.2), (r*.7, h)], "cream:cloth", (x, y, 0), n=9)
    for x, y in ((-2.1, -.7), (-1.2, -1.5), (2.4, -.9), (.2, 1.5), (2.7, 1), (-2, 1)):
        broad(x, y, 0, 5, 1.05, .4, m=("fern:leaf", "leafD:leaf"))
    hewn((-.1, -1.4, .15), (1, .9, .7), STONED, 60, 20, 6, .08, .5)
    mound(0, 0, 5.6, 4.4, .3, MOSS, 3, 110)


def litter():
    rnd.seed(6)
    for i in range(24):
        r, a = 2.1*((i+.5)/24)**.5, i*2.4
        with at((r*cos(a), r*.85*sin(a), .06), (u(-14, 14), u(-14, 14), u(0, 360)), u(.4, .7)):
            both([[(-1, -.06, 0), (-1, .06, 0)], [(-.3, -.5, .14), (-.3, .5, .14)], [(.4, -.42, .1), (.4, .42, .1)], [(1, -.03, 0), (1, .03, 0)]], ("autumn:leaf", "bark:leaf", "coral:leaf", "sedge:leaf")[i % 4], 60, .01)
    for a, b in (((-1.6, -.8, .1), (.9, .4, .2)), ((-.3, 1.3, .1), (1.7, .3, .16))):
        sweep([a, tuple((Vector(a)+Vector(b))/2+Vector((.1, .1, .12))), b], [.09, .1, .05], BARK, 5)
    for x, y in ((-.8, .9), (1.2, -1), (-1.3, -.6)):                    # cones
        with at((x, y, .24), (80, 0, u(0, 360))):
            lathe([(0, -.4), (.24, -.3), (.2, -.12), (.28, -.08), (.2, .1), (.24, .14), (.08, .42), (0, .44)], "woodD:bark", n=7)


# Camp ----------------------------------------------------------------------------------------------------------------

def patch(x, y, z, w, h, m, rot):
    with at((x, y, z), rot):
        plate([(-w/2, -h/2), (w/2, -h*.44), (w*.46, h/2), (-w*.48, h*.46)], .05, m, b=0)
        for s in sides2:
            for k in (-.3, 0, .3):
                plank(s*w*.5, h*k, .05, .3, .07, .05, rope), plank(w*k, s*h*.48, .05, .07, .3, .05, rope)


def ridge_tent():
    rnd.seed(3)
    W, D, H, cloth_ = 5.6, 5.4, 8, "tarp:canvas"
    for s in sides2:
        rows = []
        for j in range(6):
            y = -D+2*D*j/5
            sag = .5*sin(pi*j/5)
            rows.append([(s*W*k+s*.0, y, (H-sag)*(1-k)+.3-.5*sin(pi*k)*(.6+.4*sin(j*2))) for k in (0, .25, .5, .75, 1)])
        both(rows, cloth_, 60, .05)
        plank(s*(W+.1), 0, .32, .25, 2*D, .65, "tarpD:cloth", .05, (0, s*-20, 0))
    with at((0, D-.05, 0)):                                                 # the back is closed
        both([[(-W+.2, 0, .1), (0, .1, .1), (W-.2, 0, .1)], [(-.05, 0, H), (0, 0, H), (.05, 0, H)]], cloth_, 60, .05)
    for s in sides2:                                                        # flaps, tied to the sides
        both([[(s*.1, -D, H-.1), (s*.5, -D-.2, H-.6)], [(s*W*.42, -D-.05, H*.45), (s*W*.62, -D-.75, H*.42)], [(s*(W-.2), -D, .1), (s*(W-1.5), -D-1, .1)]], "tan:canvas", 60, .05)
    plank(0, D*.3, .12, 2*W-1.4, D*1.3, .14, "woodD:cloth")
    for y in (-D-.2, D+.1):
        for s in sides2:
            sweep([(s*(W+.9), y-.2*s, -.1), (-s*.6, y, H+1.2)], .24, "woodL:beam", 7)
        lashing(0, y, H+.2, .42)
    sweep([(0, -D-.8, H+.35), (0, D+.6, H+.35)], .22, "woodL:beam", 7)
    for s in sides2:
        for y in (-D, D):
            sweep([(s*W*.9, y, .9), (s*(W+1.7), y*1.12, 0)], .05, rope, 4)
            sweep([(s*(W+1.6), y*1.12, -.2), (s*(W+1.9), y*1.12, .7)], .14, "woodM:beam", 5)
    slope = degrees(atan2(H, W))
    for s, y, k, w, h, m in ((-1, -1.6, .5, 2, 1.9, "patch:canvas"), (-1, 2.2, .34, 1.8, 1.5, "tarpD:canvas"), (-1, .6, .78, 1.6, 1.4, "crust:canvas"), (1, 1, .5, 2, 1.7, "tarpD:canvas")):
        patch(s*W*k, y, H*(1-k)+.1, w, h, m, (0, s*slope, 0))
    trunk_box(1.6, -2.6, .1, 2.6, 2, 1.7, "army:leather", 8), trunk_box(1.5, -2.7, 1.8, 2, 1.6, 1.2, "crust:leather", -6)


def lean_to():
    """A sail over poles. Everything under it belongs to accounting."""
    rnd.seed(4)
    tarp = "tarp:canvas"
    top = lambda s, t: (-6.6+13.2*s, -4+8.8*t, float(np.interp(t, (0, .55, 1), (7.4, 9.2, 5.2)))-(1.1-.5*t)*sin(pi*s)+.12*sin(s*17+t*4))
    both([[top(s, t) for s in np.linspace(0, 1, 8)] for t in (0, .16, .36, .6, .8, 1)], tarp, 60, .05)
    both([[(-6.6+13.2*s, 4.8, 5.2-.9*sin(pi*s)) for s in np.linspace(0, 1, 6)], [(-6.6+13.2*s, 5.3+.2*sin(s*9), .1) for s in np.linspace(0, 1, 6)]], tarp, 60, .05)
    for i in range(12):                                                     # a torn edge
        x = -6.2+i*1.12
        z = top((x+6.6)/13.2, 0)[2]
        both([[(x-.4, -4, z+.05), (x+.4, -4, z+.05)], [(x-.1+u(-.2, .2), -4.1, z-u(.5, 1)), (x+.1, -4.1, z-u(.5, 1))]], "tan:canvas", 60, .02)
    for x, y, h in ((-6.8, -4, 8.8), (6.8, -4, 8.4), (0, -4.2, 7.4), (-6.8, 1, 10.6), (6.8, 1, 10.4), (-6.8, 4.9, 6), (6.8, 4.9, 6)):
        post(x, y, h, .3, (0, 0), "woodL:beam")
        lashing(x, y, h-.9, .38)
    sweep([(-7, 1, 9.7), (7, 1, 9.6)], .24, "woodL:beam", 7)
    for x, y, z in ((-8.4, -4.4, 6.6), (8.4, -4.4, 6.4)):                 # poles with lamps on both sides
        post(x, y, z+.7, .24, (0, 0), "woodL:beam")
    bulbs_ = [((-8.4, -4.4, 7), (-6.8, -4, 8)), ((6.8, -4, 7.8), (8.4, -4.4, 6.8))]
    for a, b in bulbs_:
        sweep([a, tuple((Vector(a)+Vector(b))/2-Vector((0, 0, .5))), b], .06, rope, 4)
    for x, y, z in ((-7.6, -4.3, 4.6), (7.7, -4.3, 4.4), (-3.4, -3.8, 4.9), (3.2, -3.8, 4.9)):
        lamp_box(x, y, z-.4, 1, 2.6)
    for x, y, w, h, m, a in ((-4.4, 2.6, 2.8, 2, "crust:leather", 4), (-1.4, 3, 2.6, 2.1, "army:leather", -5), (1.6, 2.6, 2.8, 2, "crust:leather", 7), (4.8, 2.8, 2.6, 2.2, "woodM:leather", -3)):
        trunk_box(x, y, 0, w, 2.1, h, m, a)
    trunk_box(-3.2, 2.9, 2.05, 2.2, 1.7, 1.4, "army:leather", 9), trunk_box(1.4, 2.8, 2, 2.1, 1.6, 1.3, "woodM:leather", -8), trunk_box(3.6, -1, 0, 2.2, 1.7, 1.6, "crust:leather", 20)
    patch(-2.4, 5.35, 2.8, 2, 1.8, "patch:canvas", (90, 0, 180))


def dome_tent():
    rnd.seed(5)
    R, D, cloth_ = 5.6, 5.2, "tarp:canvas"
    arc = lambda y, r, z0=0: [(r*cos(t)*1., y, z0+r*1.28*sin(t)**.86) for t in np.linspace(0, pi, 11)]
    both([arc(-D+2*D*j/4, R*(1-.05*sin(pi*j/4)))[::-1] for j in range(5)], cloth_, 60, .05)
    back = arc(D, R)
    both([[(p[0], D+.02, p[2]) for p in back], [(p[0]*.02, D+.3, 2) for p in back]], cloth_, 60, .05)
    for s in sides2:                                                        # the front: a doorway with its cloth tied back
        side = [p for p in arc(-D, R) if p[0]*s > -.1]
        side = side if s > 0 else side[::-1]
        inner = [(s*2.3*(1-(k/(len(side)-1))**3), -D-.1, 6.6*(k/(len(side)-1))) for k in range(len(side))]
        both([side, inner] if s < 0 else [inner, side], "tan:canvas", 60, .05)
        both([[(s*.2, -D-.12, 6.7), (s*.9, -D-.4, 6.5)], [(s*1.9, -D-.3, 3.6), (s*2.7, -D-.6, 3.5)], [(s*2.1, -D-.2, .1), (s*3, -D-.7, .1)]], cloth_, 60, .05)
        torus((s*2.3, -D-.45, 3.55), .42, .08, rope, (0, 0, 0), n=8, k=4)
    for y in (-D-.05, 0, D+.05):
        sweep([(p[0]*1.015, y, p[2]*1.015) for p in arc(y, R+.12)], .17, iron, 6)
    for s in sides2:
        plank(s*(R-.02), 0, .45, .3, 2*D, .95, "woodD:cloth", .05)
        for y in (-D, D):
            cyl((s*(R+.12), y, .2), .34, .8, iron, b=.06, n=7)
    plank(0, 0, .1, 2*R-.6, 2*D-.4, .14, "woodD:cloth")
    patch(4.55, -1.4, 4.4, 2.1, 1.9, "patch:canvas", (0, 48, 0)), patch(-4.7, 1.6, 4.2, 1.8, 1.6, "tarpD:canvas", (0, -50, 0))
    trunk_box(-1.3, -2.4, .1, 2, 1.6, 1.5, "gunmetal:leather", 8), trunk_box(1.4, -2, .1, 2.2, 1.7, 1.7, "army:leather", -7), trunk_box(1.4, -2, 1.8, 1.5, 1.2, .9, "crust:leather", 6)


def campfire():
    rnd.seed(6)
    for i in range(11):
        a = i*360/11+u(-5, 5)
        hewn((2.7*cos(rad(a)), 2.7*sin(rad(a)), .5), (1.5, 1.3, 1.25), STONE if i % 3 else STONED, 84, 24, 10, .12, .2, (0, 0, a), 1)
    S.sculpt(S.rough(S.ball((0, 0, -.2), (2.5, 2.5, .8)), .1, .8, 2), (-2.6, -2.6, -.1), (2.6, 2.6, .9), "charcoal:soil", 160, 40)
    for i in range(6):                                                      # laid like a tent, black where they have burned
        a = rad(i*60+12)
        log((2*cos(a), 2*sin(a), .55), (.25*cos(a), .25*sin(a), 2.3), .34, "trunkD:oldbark" if i % 2 else BARK, n=7)
    for s, y, turn in ((-1, .2, 14), (1, .3, -12)):                      # to sit on
        with at((s*5.4, y, 1.05), (0, 0, turn)):
            log((-1.1, -2.5, 0), (-1.1+u(-.1, .1), 2.5, 0), 1.1, "bark:oldbark", knots=1, n=11)
            for y_ in (-1.4, 1.4):
                torus((-1.1, y_, 0), 1.12, .09, rope, (90, 0, 0), n=11, k=4)
    for i in range(5):
        a = u(0, 6.28)
        ico((3.7*cos(a), 3.7*sin(a), .12), (.3, .25, .2), STONED, 1, .1)


def picnic():
    rnd.seed(7)
    board = ("woodM:planks", "trunk:planks", "oldwood:planks")
    for i in range(5):
        plank(u(-.12, .12), -2.05+i*1.02, 4.3, 11.8, .96, .42, board[i % 3], .07)
    for s in sides2:
        for k in range(2):
            plank(u(-.12, .12), s*(3.55+k*.92), 2.55, 11.8, .86, .38, board[(k+1) % 3], .07)
    for x in (-3.9, 3.9):
        for s in sides2:
            sweep([(x, s*3.5, -.1), (x, s*1.3, 4.1)], .42, "woodM:beam", section=[(-.7, -1), (.7, -1), (.7, 1), (-.7, 1)], angle=30)
            cyl((x-.42*(1 if x > 0 else -1), s*2.75, 2.1), .16, .3, iron, (0, 90, 0), .03, 7)
            ico((x, s*3.6, .15), (.5, .6, .35), MOSS, 1, .15)
        plank(x+.45, 0, 2.15, .4, 8.9, .62, "woodM:beam", .06), plank(x, 0, 3.92, .5, 4.6, .5, "woodM:beam", .06)
    for x, y in ((-3.2, .4), (-1.5, -.5), (.5, .8)):
        with at((x, y, 4.5)):
            lathe([(.42, 0), (.46, .1), (.44, 1), (.38, 1), (.36, .3), (0, .3)], ["gunmetal:rust"]*4+["coffee:ceramic"], n=11)
            torus((.52, 0, .55), .26, .07, "gunmetal:rust", (90, 0, 20), n=8, k=4)
    lathe([(.42, 0), (.46, .1), (.46, 1.5), (.3, 1.75), (.3, 1.9), (.36, 1.95), (.36, 2.3), (0, 2.35)], ["army:metal"]*4+["iron:metal" if False else iron]*3, (1.6, .4, 4.5), n=11)
    with at((3.2, -.3, 4.54), (0, 0, 12)):
        both([[(-1.4, -.9, .02), (-.5, -.95, .16), (.4, -.9, .02), (1.4, -.95, .14)], [(-1.4, .9, .02), (-.5, .9, .16), (.4, .95, .02), (1.4, .85, .14)]], "cream:paper", 30, .02)
        for x, y, w, a in ((-.7, .2, .9, 30), (.3, -.3, 1.1, -24), (.8, .4, .6, 60)):
            plank(x, y, .15, w, .07, .03, "berry:paper", rot=(0, 0, a))


def moss_office():
    """Two bars of signal, no way home."""
    rnd.seed(8)
    wall_ = "stone:concrete"
    for x, y, w, turn, h in ((0, 4.6, 15.4, 0, 8), (-7.6, .6, 8.4, 90, 7.6)):
        with at((x, y, 0), (0, 0, turn)):
            for i in range(3):
                box((-w/3+i*w/3, 0, h/2-.1), (w/3-.06, .66, h+u(-.1, .1)), wall_, .08, seg=1)
            plank(0, 0, h+.02, w+.2, .9, .3, "stoneD:concrete", .05)
            for i in range(int(w/1.1)):                                       # moss creeps over the top
                k = -w/2+.6+i*1.1
                if sin(k*1.1+x)+sin(k*2.3) > -.7:
                    ico((k, 0, h+.16), (u(.6, 1), .75, u(.25, .45)), MOSS if i % 3 else MOSSD, 1, .2, seed=i)
                    f = -1 if turn == 0 else -1
                    drips([(k+u(-.4, .4), f*.42, h+.05) for _ in range(0 if turn == 0 and -1.4 < k < 4.6 else 3)], long=u(1, 2.6), w=.34)
    with at((1.6, 4.1, 6.5)):
        plank(0, 0, 0, 4.6, .2, 1.9, "woodL:planks", .06)
        text("REMOTE", (0, -.12, .42), .74, "woodD:paint", depth=.03), text("WORK", (0, -.12, -.42), .74, "woodD:paint", depth=.03)
    for x, z, m in ((-4.6, 6, "cream"), (-3.4, 6.2, "noteY"), (-3.7, 5, "cream"), (-2.4, 5.9, "cream"), (-5.4, 4.8, "noteY"), (-1.6, 5, "noteY")):
        plank(x, 4.2, z, .9, .07, 1.05, m+":paper", 0, (0, u(-9, 9), 0))
    plank(-2.6, 2.5, 3, 8.4, 3.2, .34, "tarp:wood", .08)                    # the desk around the corner
    plank(-5.4, -.6, 3, 2.9, 3.4, .34, "tarp:wood", .08)
    for x, y, w, d, turn in ((-5.5, -1.2, 2.4, 1.9, 0), (.6, 2.6, 1.9, 2.8, 0)):
        plank(x, y, 1.4, w, d, 2.8, "stone:paint", .06)
        for i in range(3):
            plank(x, y-d/2-.06, .55+i*.88, w-.3, .14, .76, "steel:paint", .04), plank(x, y-d/2-.18, .62+i*.88, .6, .12, .12, iron)
    with at((-1.7, 3, 3.2)):
        plank(0, 0, .1, 1.5, .9, .14, iron, .04), plank(0, .1, .6, .3, .2, .9, iron)
        rbox((0, 0, .85), (3.4, .3, 2.1), iron, .1, .05, seg=2, bseg=1)
        plank(0, -.17, 1.9, 3.1, .06, 1.8, "g_blue"), box((-.1, -1.5, .1), (2.4, .8, .14), "stoneD:plastic", .04, seg=1)
    for i, m in enumerate(("navy", "stoneD", "darkgreen", "stoneD")):
        box((-5.9+i*.42, 2.9, 4), (.38, 1.3, 1.7), m+":paper", .04, seg=1)
    with at((-4, 3, 3.2)):                                                    # lamp
        cyl((0, 0, .06), .42, .14, iron, b=.03, n=9), sweep([(0, 0, .1), (-.35, 0, 1.2), (.3, -.2, 2)], .07, iron, 5)
        lathe([(0, .4), (.24, .38), (.52, -.1)], iron, (.5, -.3, 1.7), (24, 20, 0), n=9), ico((.52, -.36, 1.62), .3, "g_warm", 1)
    chair(.2, -1.4, 160)
    with at((5.6, 1.7, 0), (0, 0, -8)):                                         # the copier, jammed since spring
        box((0, 0, 2.1), (3.4, 2.8, 4.2), "shell:plastic", .14, seg=1)
        for i in range(3):
            plank(0, -1.45, .7+i*1.05, 3, .16, .9, "ceramic:plastic", .05), plank(0, -1.56, .84+i*1.05, 1, .1, .14, "stone:plastic")
        box((0, .1, 4.75), (3.5, 2.7, .9), "stone:plastic", .14, seg=1), box((-.3, .3, 5.4), (2.5, 2, .5), "shell:plastic", .1, (6, 0, 0), seg=1)
        plank(1.1, -1.2, 5, 1, .5, .3, iron, .04, (-30, 0, 0)), plank(1, -1.32, 5.06, .4, .4, .12, "g_mint", 0, (-30, 0, 0)), plank(-.6, -1.7, 4.2, 1.8, .9, .05, "cream:paper", 0, (12, 0, 8))
    fern(-7, -4, 0, 3.4, 8, 7), fern(7.2, .4, 0, 3, 7, 6), fern(-5, -4.6, 0, 2.3, 6, 6), broad(7, 3, 0, 9, 2, .36, m=("fern:leaf", "leafD:leaf"))
    ivy([(-7.2, -3.4, 7.6), (-7.1, -3.7, 5), (-7.2, -3.6, 2.4), (-7, -3.8, .4)], 22, .8, out=(.2, -1, 0)), ivy([(7.4, 4, 8), (7.5, 4, 5), (7.3, 3.9, 2)], 16, .8)


def lantern_post():
    rnd.seed(9)
    sweep([(0, 0, -.3), (.05, 0, 4), (0, 0, 9.2)], [.86, .78, .74], "bark:beam", 9)
    plate(arcpts(.66, 0, 330, 10), .14, "crust:wood", (0, 0, 9.16), b=.03, seg=1)
    sweep([(-1.1, 0, 7.9), (4.3, 0, 8.3)], [.46, .42], "bark:beam", 8), cyl((4.3, 0, 8.3), .36, .1, "crust:wood", (0, 88, 0), 0, 8)
    sweep([(.5, 0, 5.9), (2.5, 0, 7.9)], .28, "woodM:beam", 6)
    for z in (6, 6.35, 6.7, 7.05):
        torus((0, 0, z), .9, .17, rope, (u(-4, 4), u(-4, 4), 0), n=10, k=5)
    for a in (-1, 1):
        torus((.05, 0, 8.05), .98, .13, rope, (0, 45*a, 0), n=10, k=5)
    cyl((0, -.78, 8.1), .16, .3, iron, (90, 0, 0), .03, 7)
    lamp_box(3.6, 0, 3.7, 1.35, 3.1)
    ivy([(.2, -.9, .2), (-.3, -.95, 1.8), (.3, -.9, 3.4), (0, -.88, 4.8)], 20, .6), ivy([(-.8, -.3, .2), (-.9, -.4, 2), (-.85, .1, 3.4)], 12, .55, out=(-1, 0, 0))
    hewn((1.5, -.5, .6), (2.4, 1.9, 1.7), STONED, 110, 28, 10, .12, .2), hewn((2.8, .2, .4), (1.6, 1.4, 1.1), STONE, 90, 26, 10, .12, .2), hewn((-1.4, -.4, .3), (1.4, 1.2, .9), STONE, 80, 24, 10, .12, .2)
    broad(-1.4, .6, 0, 7, 1.4, .36, m=("fern:leaf", "leafD:leaf")), broad(.8, -1.4, 0, 6, 1.1, .36, m=("fern:leaf", "pineL:leaf"))


def woodshed():
    rnd.seed(10)
    W, D = 8.6, 4.6
    for x in (-W/2, W/2):
        for y in (-D/2, D/2):
            hewn((x, y, .5), (1.7, 1.5, 1.3), "stone:crag", 80, 24, 4, .1, .8)
            plank(x, y, 3.3, .8, .8, 5.4, "woodM:beam", .08)
        for y in (-D/2+.1,):
            sweep([(x, y, 4.2), (x*.68, y, 5.8)], .26, "woodM:beam", section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
        slats_ = [plank(x, 0, 1.5+k*1.15, .26, D-.6, 1, ("woodD:planks", "trunk:planks")[k % 2], .05) for k in range(3)]
    for k in range(4):
        plank(0, D/2, 1.4+k*1.15, W-.8, .26, 1.06, ("woodD:planks", "trunk:planks")[k % 2], .05)
    plank(0, 0, 1, W, D, .3, "woodD:planks", .05)
    for y in (-D/2, D/2):
        plank(0, y, 5.9, W+1.4, .7, .7, "woodM:beam", .08)
    with at((0, 0, 6.1), (0, 0, 90)):                                       # the ridge runs along the long side
        tones = lambda r, c, s: MOSS if sin(c*1.3+s*2)+sin(c*.7+r) > .75 else rnd.choice(("trunk:planks", "oldwood:planks", "woodD:planks"))
        pitched(D, W, 2.1, 1.1, tones, 2, 10, .3, .9, .05)
        for y in (-W/2, W/2):
            gable_trim(D, 2.1, 1.1, y*1.13, "woodM:beam", .6, .3)
            plate([(-D/2, 0), (D/2, 0), (0, 2)], .2, "woodD:planks", (0, y+.1, 0), (90, 0, 0), 0)
    drips([(-4.6+i*.85, -D/2-1.1, 5.4) for i in range(11) if i % 3], long=.9)
    for row, n in enumerate((6, 5, 4, 3)):
        for i in range(n):
            x = (i-(n-1)/2)*1.18+u(-.04, .04)
            log((x, -D/2-.1+u(-.2, .2), 1.7+row*1), (x, D/2-.4, 1.7+row*1), .58, "bark:oldbark", n=7)
    ivy([(W/2+.4, -D/2-.2, .4), (W/2+.5, -D/2, 2.4), (W/2+.4, -D/2, 4.4)], 16, .6), broad(-W/2-.6, -D/2-.5, 0, 7, 1.4, .36, m=("fern:leaf", "leafD:leaf")), broad(W/2+.6, -D/2-.6, 0, 7, 1.4, .36, m=("fern:leaf", "leafD:leaf"))


def berries():
    rnd.seed(11)
    for i in range(7):
        a = i*51
        sweep([(0, 0, 0), (1.4*cos(rad(a)), 1.4*sin(rad(a)), 1.8), (2.2*cos(rad(a+9)), 2.2*sin(rad(a+9)), 3.4)], [.16, .12, .05], BARK, 4)
    tones = ("mossy:leaf", "fern:leaf", "pineL:leaf", "leafD:leaf")
    clumps = (((0, .2, 3.7), 1.95, 34), ((-1.7, 0, 2.7), 1.6, 26), ((1.75, .1, 2.8), 1.6, 26), ((.2, -1.5, 2.4), 1.5, 24), ((0, 1.7, 2.6), 1.5, 18))
    for i, (c, r, n) in enumerate(clumps):
        crown(c, (r, r, r*.9), n, i, 1.25, tones, "leafD:foliage", -.6)
    for (c, r, n), a, z in ((clumps[0], -60, .2), (clumps[0], -120, .5), (clumps[1], -110, .1), (clumps[2], -70, .3), (clumps[2], -20, -.1), (clumps[3], -90, .5), (clumps[3], -40, .1), (clumps[4], 80, .3), (clumps[1], 170, .3)):
        d = Vector((cos(rad(a))*(1-z*z)**.5, sin(rad(a))*(1-z*z)**.5, z))*(r*1.22)
        for k in range(5):
            ico((c[0]+d.x+u(-.26, .26), c[1]+d.y+u(-.26, .26), c[2]+d.z+u(-.26, .26)), .2, "hullred:ceramic", 1)
    hewn((-1, -2.6, .5), (2.2, 1.6, 1.4), STONED, 100, 26, 10, .12, .2), broad(1.6, -2.4, 0, 6, 1.1, .36, m=("fern:leaf", "leafD:leaf"))


SMALL = {"TallPine": tall_pine, "PineFar": far_pine, "GnarledOak": oak, "SilverBirch": birch, "SmileStone": smile, "MossBoulder": boulder, "FallenTrunk": fallen, "AxeStump": stump, "FernPatch": ferns,
         "RedToadstools": toadstools, "ForestLitter": litter, "RidgeTent": ridge_tent, "LeanTo": lean_to, "DomeTent": dome_tent, "CampfireRing": campfire, "PicnicTable": picnic, "MossOffice": moss_office,
         "LanternPost": lantern_post, "WoodShed": woodshed, "BerryBush": berries}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(SMALL)
