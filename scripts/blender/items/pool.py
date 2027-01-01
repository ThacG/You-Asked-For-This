"""The six finds of the swimming pool, after the lower row of assets/previews/Concept_Items_JunglePool.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def cap():
    c, r = (0, 0, .42), (.62, .6, .66)
    hood = S.both(S.ball(c, r), lambda p: -p[:, 2], .01)
    inner = S.ball((c[0], c[1]-.02, c[2]-.05), (.555, .54, .6))
    hole = S.join(S.ball((0, -.62, .0), (.47, .5, .36)), k=.01)                      # the opening for a face that is not there
    shape = S.cut(S.cut(hood, inner, k=.015), hole, k=.03)
    S.sculpt(shape, (-.7, -.7, 0), (.7, .7, 1.12), "vcoral:satin", 780, 90)
    def flower(a, e, k, petals, heart):
        with onto(c, r, a, e, spin=0), at((0, 0, .0), (0, 0, a*3+e), k):
            for i in range(5):
                with at((0, 0, .012), (0, 0, 72*i)):
                    with at((.085, 0, .0), (0, -14, 0)):
                        P([(-.065, 0), (-.02, -.055), (.045, -.06), (.088, -.022), (.088, .022), (.045, .06), (-.02, .055)], .028, petals, b=0)
            lathe([(.046, .0), (.044, .045), (.024, .066), (0, .07)], heart, n=8, angle=70)
    y, w, d = "vyellow:satin", "vcream:satin", "vgold:satin"
    spots = [(-6, 34, 1.15, y), (30, 22, 1.1, w), (-36, 14, 1, w), (12, 64, 1.1, w), (-44, 48, 1.05, y), (52, 50, 1.05, y), (62, 6, 1, w), (-72, 20, 1, y), (86, 34, 1.1, w), (100, 2, 1, y), (-104, 40, 1.1, w), (-108, 4, 1, y),
             (132, 24, 1.1, y), (-150, 22, 1.1, w), (170, 50, 1.1, y)]
    for a, e, k, p in spots[:9]+spots[10:]:
        flower(a, e, k, p, d if p == w else "vstar:satin")


def whistle():
    s_, d = "vsteel:bare", "vsteelD:satin"
    with at((-.1, 0, .36), (0, 0, 0)):                                               # it lies on its side edge, mouth to the left
        w = .46
        out = [(.36*cos(rad(a)), .36*sin(rad(a))) for a in range(118, -151, -18)]
        body = out+[(-.3, -.33), (-.95, -.36), (-.97, -.34), (-.97, -.1), (-.94, -.08), (-.43, .1), (-.4, .12), (-.26, .31)]
        with at((0, w/2, 0), (0, 0, 0)):
            F(body, w, s_, (0, 0, 0), .035)
        for y in (-1, 1):
            with at((0, y*(w/2+.002), 0), (90*(1 if y < 0 else -1), 0, 0)):
                lathe([(.27, -.01), (.27, .012), (.25, .02), (.24, .008), (0, .008)], s_, n=24, angle=40)
        with at((-.42, 0, .1), (0, -18, 0)):                                         # the slot the air comes out of
            B((.07, 0, .035), (.2, w-.12, .07), "vink", .0), B((-.05, 0, .045), (.06, w-.06, .05), s_, .012), B((.19, 0, .06), (.05, w-.06, .05), s_, .012)
        B((-.965, 0, -.215), (.03, w-.16, .14), "vink", 0)
        W([(-.75, -w/2-.006, -.24), (-.45, -w/2-.006, -.24)], .012, d, 4)
        T((.3, 0, .33), .07, .026, s_, (0, 0, 90), 14, 6), B((.25, 0, .27), (.1, .1, .08), s_, .02)
    cord = curve([(.27, 0, .66), (.42, -.03, .6), (.62, -.12, .36), (.72, -.2, .1), (.62, -.34, .045), (.34, -.48, .04), (.06, -.5, .04), (.14, -.38, .045), (.42, -.33, .05), (.66, -.3, .1), (.78, -.18, .2), (.74, -.06, .42), (.52, .03, .64), (.32, .02, .72)], 4)
    W(cord, [.034 if i % 2 else .028 for i in range(len(cord))], "vcrimson:cloth", 6, angle=40)
    with at((.735, -.13, .33), (0, 14, 0)):
        lathe([(.07, -.05), (.085, -.045), (.085, .045), (.07, .05)], s_, n=12, angle=30)


def lamp():
    b_, d = "vbrassD:gilt", "vbronzeD:gilt"
    with at((0, .05, .64), (80, 0, 0)):                                              # it leans back a little
        lathe([(0, -.3), (.48, -.3), (.55, -.26), (.57, -.1), (.56, 0), (.62, .02), (.635, .05), (.635, .15), (.61, .18), (.5, .2), (.45, .185), (.43, .12)], [d, d, d, d, b_, b_, b_, b_, b_, b_, d], n=32, angle=35)
        dome = [(.44*cos(rad(a)), .1+.2*sin(rad(a))) for a in range(0, 91, 15)]
        lathe(dome, "g_mint", n=26, angle=80)
        for k in range(-2, 3):                                                       # the lens is pressed in squares
            for turn in (0, 90):
                x = .155*k
                h = math.sqrt(max(0, .435**2-x*x))
                with at(rot=(0, 0, turn)):
                    W([(x, h*t, .1+.2*math.sqrt(max(0, 1-(x*x+(h*t)**2)/.44**2))+.008) for t in (-1, -.8, -.5, 0, .5, .8, 1)], .013, "vjadeL:gloss", 4)
        for i in range(6):
            a = 60*i+30
            screw((.555*cos(rad(a)), .555*sin(rad(a)), .185), .055, (0, 0, a), b_)
        for i in range(5):
            a = 72*i+15
            ico((.56*cos(rad(a)), .56*sin(rad(a)), -.03), (.05, .05, .1), "vverd:satin", 0)
    for s in (-1, 1):                                                                # two feet keep it from rolling
        R((s*.3, .12, 0), (.14, .5, .1), d, .05, .02, (0, 0, s*-8))


def drain():
    b_, d = "vbrassD:gilt", "vbronzeD:gilt"
    lathe([(0, 0), (.92, 0), (.97, .03), (1.0, .08), (1.0, .38), (.97, .44), (.9, .46), (.84, .445), (.82, .43), (0, .43)], b_, n=40, angle=35)
    T((0, 0, .1), 1.0, .018, d, n=40, k=3)
    for n, r in ((1, 0), (6, .28), (12, .56)):
        for i in range(n):
            a = 360/n*i+(15 if n == 12 else 0)
            with at((r*cos(rad(a)), r*sin(rad(a)), .43)):
                lathe([(.1, .0), (.095, .012), (.085, .008), (.08, .006), (0, .006)], [b_, b_, "vink", "vink"], n=12, angle=30)
    for s in (-1, 1):
        with at((s*.735, .0, .43)):
            lathe([(.085, 0), (.085, .02), (.07, .035), (0, .037)], "vbrassY:gilt", n=14, angle=40), P(rect(.13, .028), .004, "vink", (0, 0, .036), (0, 0, 32*s), b=0)


def swan():
    st = "vsteelL:satin"
    spun([(.3, .1), (.56, .12), (.7, .16), (.74, .2), (.72, .215), (.66, .18), (.5, .16), (0, .155)], st, None, 30, angle=35)
    bead = ring(40, .735)
    W([(x, y, .205) for x, y, _ in bead], [.03 if i % 2 else .019 for i in range(40)], "vsteelL:gloss", 4, closed=True, angle=60)
    lathe([(0, .09), (.3, .1)], st, n=20, angle=60)
    for a in (40, 140, 270):
        W([(.5*cos(rad(a)), .5*sin(rad(a)), .15), (.56*cos(rad(a)), .56*sin(rad(a)), .08), (.55*cos(rad(a)), .55*sin(rad(a)), .035)], [.05, .04, .05], st, 7)
    lathe([(0, .165), (.44, .165), (.46, .172)], "vcryC:gloss", n=22, angle=60)      # it has begun to melt
    for x, y, r in ((-.55, -.2, .05), (.5, -.35, .06), (.58, .1, .04)):
        ball((x, y, .178), (r, r, .014), "viceC:gloss", n=8)
    ms = ["ice", "ice", "viceC:gloss"]
    body = S.join(S.ball((.08, 0, .46), (.46, .29, .29)), S.ball((-.2, 0, .44), (.28, .24, .25)), k=.1)
    neck = S.path(curve([(-.3, 0, .5), (-.46, 0, .68), (-.44, 0, .9), (-.3, 0, 1.06), (-.26, 0, 1.24), (-.36, 0, 1.36)], 2), [.15, .14, .13, .12, .11, .105, .1, .095, .095, .1, .1], .03)
    head = S.join(S.ball((-.42, 0, 1.36), (.13, .095, .1)), S.rod((-.5, 0, 1.34), (-.67, 0, 1.25), .055, .025), k=.05)
    tail = S.rod((.4, 0, .5), (.62, 0, .66), .12, .04)
    S.sculpt(S.join(S.join(body, neck, k=.08), head, tail, k=.05), (-.8, -.4, .15), (.8, .4, 1.55), "ice", 420, 90)
    W(curve([(.3, 0, .76), (-.05, 0, .76), (-.2, 0, .74), (-.32, 0, .82), (-.33, 0, .95), (-.2, 0, 1.07), (-.155, 0, 1.24), (-.26, 0, 1.43), (-.42, 0, 1.465)], 3), [.006]+[.013]*23+[.006], "viceC:gloss", 4)
    for s in (-1, 1):                                                                # feathers of ice, each one a blade
        for row, (n, l0, z0, lift) in enumerate(((5, .62, .5, 52), (4, .46, .47, 34), (3, .32, .44, 16))):
            for i in range(n):
                t = i/(n-1)
                l = l0*(1-.35*t)
                with at((-.12+.42*t, s*(.2+.045*row), z0+.06*t), (s*(12+6*row), -(lift-26*t), s*(8+3*i))):
                    pts = [(0, -.05), (l*.35, -.085), (l*.8, -.07), (l, 0), (l*.8, .07), (l*.35, .085), (0, .05)]
                    with at(rot=(90, 0, 0)):
                        P(pts, .045, ms[(i+row) % 3], (0, 0, -.022), b=.012)
        ball((-.47, s*.083, 1.385), .016, "viceD:gloss", n=6)
    for s in (-1, 1):
        W([(-.53, s*.03, 1.345), (-.64, s*.012, 1.285)], .009, "viceD:gloss", 3)


def duck():
    g_, d = GOLD, "vbronzeD:satin"
    X, H = 1.16, .5
    B((0, 0, H/2), (X, X, H), "vivory", .02)
    n = 5
    for k in range(4):                                                               # old tiles, a turquoise row in the middle
        with at(rot=(0, 0, 90*k)):
            for i in range(n):
                for j, m in ((0, "vivory:gloss"), (1, "vaqua:gloss" if i % 2 else "vteal:gloss"), (2, "vivory:gloss")):
                    w, h = X/n, (.17, .17, .13)[j]
                    z = (.085, .255, .415)[j]
                    B((-X/2+w*(i+.5), -X/2-.006, z), (w-.02, .03, h-.018), m, 0)
    for i in range(n):
        for j in range(n):
            B((-X/2+X/n*(i+.5), -X/2+X/n*(j+.5), H+.004), (X/n-.02, X/n-.02, .03), "vivory:gloss" if (i+j) % 3 else "vmarble:gloss", 0)
    z = H+.02
    body = S.join(S.ball((0, .06, z+.3), (.47, .58, .36)), S.rod((0, .5, z+.46), (0, .72, z+.68), .17, .06), S.ball((0, -.22, z+.4), (.38, .36, .34)), k=.14)
    head = S.ball((0, -.24, z+.92), (.31, .31, .3))
    wing = [S.join(S.ball((s*.42, .1, z+.42), (.09, .33, .2)), S.rod((s*.45, .3, z+.46), (s*.45, .48, z+.58), .09, .04), k=.07) for s in (-1, 1)]
    base = lambda p: np.maximum(S.join(S.join(body, head, k=.1), *wing, k=.03)(p), z-p[:, 2])
    S.sculpt(base, (-.6, -.7, z-.02), (.6, .85, z+1.28), g_, 1100, 90)
    for a, k in ((-12, 1), (16, .85)):                                                # a beak that has something to say
        with at((0, -.47, z+.87), (a, 0, 0)):
            pts = [(-.17*k, .1), (-.21*k, -.05), (-.18*k, -.2*k), (-.08, -.27*k), (.08, -.27*k), (.18*k, -.2*k), (.21*k, -.05), (.17*k, .1)]
            P(pts, .05, g_, (0, 0, .03 if k == 1 else -.07), b=.02, seg=1)
    B((0, -.5, z+.875), (.2, .16, .06), d, .01, (0, 0, 0))
    for s in (-1, 1):                                                                # it smiles with its eyes
        W([tuple(Vector(sp((0, -.24, z+.92), (.318, .318, .308), s*a, e))) for a, e in ((20, 12), (28, 22), (38, 24), (47, 14))], .02, d, 5)
        for i in range(3):
            W([(s*(.505-.012*i), .0+.1*i, z+.33+.05*i), (s*(.51-.01*i), .16+.1*i, z+.38+.05*i), (s*(.49-.012*i), .28+.08*i, z+.47+.045*i)], [.006, .014, .005], "vgoldD:gilt", 4)
    for i, (x, y) in enumerate(((0, .0), (-.05, .05), (.05, .05))):
        W([(x*.3, -.22+y*.2, z+1.2), (x, -.2+y*.6, z+1.26), (x*1.8, -.14+y, z+1.285)], [.03, .025, .01], g_, 5)


if __name__ == "__main__":
    models({"PoolRoll": cap, "PoolLoud": whistle, "PoolGlow": lamp, "PoolHeavy": drain, "PoolFragile": swan, "PoolTreasure": duck})
