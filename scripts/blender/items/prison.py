"""The six finds of the prison, after assets/previews/Concept_Items_Prison.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def ball_():
    r, c = .62, (0, 0, .62)
    m = "vink:satin"
    lathe(sphere(r, .62, n=12), m, n=22, angle=80)
    for el in (-46, 40):
        T((0, 0, .62+r*sin(rad(el))), r*cos(rad(el)), .012, m, n=22, k=3)
    chalk = "vwhite:plaster"
    for s in (-1, 1):
        W([sp(c, r+.004, s*19+9*cos(rad(b_)), 10+15*sin(rad(b_))) for b_ in range(0, 181, 30)], .021, chalk, 4)
    W([sp(c, r+.004, a, -4-24*cos(rad(a*2.5))) for a in range(-36, 37, 8)], .022, chalk, 4)
    with onto(c, r, 46, -26):
        lathe([(.09, -.02), (.09, .03), (.05, .05), (.05, .12), (.0, .12)], DARK, n=10), C((0, 0, .11), .038, .07, "viron:bare", n=8)
    lathe([(.2, 1.19), (.17, 1.25), (.13, 1.27), (.13, 1.33), (.0, 1.34)], DARK, n=14)
    link((0, 0, 1.4), .1, .12, .032, "viron:bare", (90, 0, 0)), link((.13, -.01, 1.4), .13, .08, .032, "viron:bare", (20, 20, 0)), link((.27, -.02, 1.3), .12, .09, .032, "viron:bare", (90, 50, 0))


def torch():
    m = "vink:oldpaint"
    prof = [(0, 0), (.17, 0), (.19, .03), (.19, .16), (.17, .19)]
    lathe(prof+[(.17, .2)], m, n=18), T((0, 0, .215), .172, .018, "vyellow:satin", n=18, k=4)
    grip = [(.165, .23)]
    for i in range(5):
        z = .25+.1*i
        grip += [(.19, z), (.19, z+.07), (.165, z+.085)]
    lathe(grip+[(.18, .76), (.18, 1.02), (.2, 1.06)], m, n=16, angle=30)
    B((0, -.18, .9), (.13, .05, .17), "viron:satin", .02), B((0, -.205, .9), (.09, .04, .12), "vyellow:satin", .015)
    def dent(a, i, r, z):
        d = max(0, 1-(((a-300+180) % 360-180)/42)**2-((z-1.36)/.2)**2)
        return r-.2*d, z
    spun([(.2, 1.05), (.24, 1.14), (.31, 1.25), (.34, 1.31), (.34, 1.42), (.34, 1.54), (.36, 1.57), (.36, 1.66), (.33, 1.69), (.3, 1.66), (.29, 1.58)], m, dent, 24)
    lathe([(.29, 1.6), (.2, 1.64), (0, 1.66)], "g_warm", n=20)
    for a in range(0, 360, 60):
        C((.33*cos(rad(a)), .33*sin(rad(a)), 1.69), .02, .02, "vsteel:bare", n=6, b=0)


def file_():
    loaf = S.join(S.ball((0, 0, .2), (.38, .33, .26)), S.block((0, 0, .1), (.6, .5, .2), .1), k=.12)
    crust = lambda p: loaf(p)+.03
    split = S.cut(loaf, S.block((0, 0, .5), (.1, .8, .22), .04, (0, 45, 24)), S.block((.2, 0, .45), (.05, .7, .16), .02, (0, 30, -30)), S.block((-.22, 0, .42), (.05, .7, .16), .02, (0, -30, -30)), k=.05)
    f = S.rough(split, .008, .15)
    dusty = lambda p: "vmanila:food" if crust(p[None].astype("f"))[0] < 0 else ("vtape:food" if p[2] > .27 else None)
    S.sculpt(S.both(f, lambda p: .01-p[:, 2], .02), (-.5, -.5, 0), (.5, .5, .6), "vcrema:food", 1100, 90, tone=dusty, lines=(crust, lambda p: p[:, 2]-.27))
    with at((0, 0, .3), (0, 9, 0)):
        w = .13
        F([(-w, 0), (w, 0), (w, 1.18)]+arcpts(w, 0, 180, 6, (0, 1.18))[1:], .07, "vwhite:ceramic", (0, .035, 0), .015)
        F([(-w+.02, .05), (w-.02, .05), (w-.02, .55), (-w+.02, .42)], .008, "vsteel:concrete", (0, -.034, 0), 0)
        b = "vblue:gloss"
        for x, z, r in ((.01, 1.1, .035), (-.02, .74, .027)):
            for k in range(5):
                a = rad(72*k+90)
                F([(x+r*1.2*cos(a)+q[0], z+r*1.2*sin(a)+q[1]) for q in disc(r*.8, 7)], .008, b, (0, -.034, 0), 0)
            F([(x+q[0], z+q[1]) for q in disc(r*.45, 6)], .012, "vyellow:gloss", (0, -.034, 0), 0)
        strokes([(.0, 1.02), (.02, .93), (-.02, .8)], .008, b, .008, y=-.034)
        for x, z, s in ((.02, .94, 1), (.0, .88, -1), (-.03, .67, -1), (-.01, .66, 1)):
            F([(x, z), (x+s*.03, z-.005), (x+s*.075, z+.045), (x+s*.03, z+.04)][::s], .008, b, (0, -.034, 0), 0)


def cart():
    st, X, Y = "vsteelD:bare", 1.02, .72
    for x in (-1, 1):
        for y in (-1, 1):
            C((x*X, y*Y, 1.0), .06, 1.36, st, n=8), C((x*X, y*Y, 1.68), .085, .16, st, n=8), C((x*X, y*Y, .34), .085, .16, st, n=8)
            with at((x*(X-.1), y*(Y-.08), .15)):
                C((0, 0, 0), .15, .1, "vink:rubber", (90, 0, 0), .025, 10), C((0, 0, 0), .06, .12, st, (90, 0, 0), 0, 6)
                for s in (-1, 1):
                    B((0, s*.08, .08), (.1, .02, .22), "vsteel:bare", .01)
                B((0, 0, .19), (.16, .18, .03), "vsteel:bare", .01)
        W([(x*X, -Y, 1.68), (x*X, Y, 1.68)], .06, st, 8), W([(x*X, -Y, .34), (x*X, Y, .34)], .055, st, 6)
    for y in (-1, 1):
        W([(-X, y*Y, 1.68), (X, y*Y, 1.68)], .06, st, 8), W([(-X, y*Y, .34), (X, y*Y, .34)], .055, st, 6)
    can = "vcream:canvas"
    for y in (-1, 1):
        sheet([[(x, y*(Y-.01-.05*sin(pi*i/3)*(1+.4*sin(x*5))), .36+1.28*i/3) for x in (-.98, -.5, 0, .5, .98)][::-y] for i in range(4)], can, .03)
    for x in (-1, 1):
        sheet([[(x*(X-.01-.05*sin(pi*i/3)), y, .36+1.28*i/3) for y in (-.68, 0, .68)][::x] for i in range(4)], can, .03)
    for x in (-.8, .8):
        C((x, -Y-.0, 1.52), .045, .03, "vsteel:satin", UP, .01, 8)
    ink, wh = "vink:cloth", "vwhite:cloth"
    def shirt(c, l, r, rot):                                                         # rolled up, not folded
        prof = [(0, -l/2), (r*.75, -l/2+.02)]+[(r*(1+.05*(-1)**k), -l/2+.05+(l-.1)*k/7) for k in range(8)]+[(r*.75, l/2-.02), (0, l/2)]
        lathe(prof, [ink if k % 2 else wh for k in range(len(prof)-1)], c, rot, n=7, angle=80)
    for c, l, r, rot in (((-.55, -.38, 1.68), .86, .2, (0, 90, 8)), ((.52, -.36, 1.68), .9, .2, (0, 90, -10)), ((-.6, .36, 1.7), .8, .21, (0, 88, -14)), ((.55, .36, 1.7), .86, .21, (0, 92, 12)), ((-.05, -.02, 1.8), 1.1, .23, (0, 90, 24)), ((-.72, 0, 1.74), .9, .17, (90, 0, 8)), ((.74, 0, 1.74), .9, .17, (90, 0, -8))):
        shirt(c, l, r, rot)
    for x, t in ((-.24, -16), (.26, 13)):                                             # nobody escapes this way
        with at((x, .12, 1.86), (8, t, 0)):
            for i in range(4):
                C((0, 0, .05+.08*i), .115, .082, ink if i % 2 == 0 else wh, n=8, b=0)
            S.sculpt(S.join(S.ball((0, 0, .38), (.12, .12, .14)), S.ball((0, -.06, .55), (.15, .17, .13)), k=.08), (-.25, -.35, .25), (.25, .25, .75), "vmanila:canvas", 80, 36)
            strokes([(-.08, .56), (.08, .56)], .009, "vdark:cloth", .01, y=-.222)
            for k in (-.05, 0, .05):
                strokes([(k, .53), (k, .59)], .007, "vdark:cloth", .01, y=-.222)
    with at((.18, -.8, 1.7)):                                                       # one sleeve hangs out
        rows = [[(-.3, .1, .06), (.3, .1, .06)], [(-.3, -.02, .08), (.3, -.02, .08)]]+[[(-.3-.02*i, -.05, -.02-.11*i), (.3+.02*i, -.05, -.02-.11*i)] for i in range(6)]
        sheet(rows, ["vink:cloth" if i % 2 else "vwhite:cloth" for i in range(7)], .03, 50)
        for s in (-1, 1):
            sheet([[(s*.3, -.05, -.02), (s*.3, -.05, -.2)][::s], [(s*.42, -.055, -.1), (s*.36, -.055, -.27)][::s], [(s*.5, -.055, -.2), (s*.42, -.055, -.34)][::s]], ["vink:cloth", "vwhite:cloth"], .03)


def links():
    ms = ["vterra:rust", "vbrown:rust", "vsteelD:rust", "vsteelD:bare", "vsteel:bare", "vgoldD:gilt", "vgold:gilt"]
    pts = [(-.72+.235*i, .14-.32*sin(pi*(i+.4)/7.4)*.7) for i in range(7)]
    for i, (x, y) in enumerate(pts):
        d = math.degrees(math.atan2((pts[min(6, i+1)][1]-pts[max(0, i-1)][1]), .47))
        with at((x, y, .17+(.05 if i == 6 else 0)), (0, 0, d)), at(rot=(48 if i % 2 else -42, 0, 0)):
            W(oval(.2, .125, 14), .06, ms[i], 7, closed=True)
    with at((.72, .02, .42), (8, 12, -20)):
        n = "vnavy:cloth"
        lathe([(.15, -.02), (.155, .08)], "vnavy:cloth", n=16), lathe([(.158, .0), (.162, .045), (.158, .05)], GOLD, n=16)
        lathe([(.155, .07), (.235, .13), (.23, .16), (.12, .185), (0, .19)], n, n=16)
        sheet([[(.15*sin(rad(a)), -.15*cos(rad(a)), .015) for a in (-60, -30, 0, 30, 60)], [(.23*sin(rad(a)), -.13-.13*cos(rad(a)), -.035) for a in (-60, -30, 0, 30, 60)]], "vink:gloss", .02)
        with at((0, -.17, .1), (-25, 0, 0)):
            F([(-.04, .02), (0, -.05), (.04, .02), (.035, .05), (-.035, .05)], .025, GOLD, (0, 0, 0), .006)


def keys():
    st = "vsteelD:bare"
    T((0, 0, 1.18), .42, .045, st, UP, 24, 7), B((0, 0, 1.6), (.14, .13, .12), "vsteel:bare", .02), C((0, -.07, 1.6), .03, .03, st, UP, 0, 8)
    heads = ["star", "heart", "flower", "smile", "crown", "moon", "fish", "duck", "spoon"]
    for i, h in enumerate(heads):
        a = -62+15.5*i
        x, z = .42*sin(rad(a)), 1.18-.42*cos(rad(a))
        with at((x, -.02-.035*(i % 2), z), (0, -a*.75, 0)):
            T((0, 0, -.08), .085, .02, GOLDD, (90, 0, 70), 8, 4)
            g, t = GOLD, .05
            c = -.26
            hp = {"star": [(x_, y_+c) for x_, y_ in star(5, .12, .06)], "heart": [(0, c-.11), (.11, c+.02), (.09, c+.09), (.04, c+.1), (0, c+.06), (-.04, c+.1), (-.09, c+.09), (-.11, c+.02)],
                  "flower": [((.095+.028*cos(5*rad(q)))*cos(rad(q)), c+(.095+.028*cos(5*rad(q)))*sin(rad(q))) for q in range(0, 360, 18)], "smile": [(x_, y_+c) for x_, y_ in disc(.1, 14)],
                  "crown": [(-.09, c-.07), (.09, c-.07), (.11, c+.09), (.05, c+.02), (0, c+.11), (-.05, c+.02), (-.11, c+.09)], "moon": arcpts(.11, 60, 300, 8, (0, c))+arcpts(.085, 285, 75, 6, (.045, c)),
                  "fish": [(-.06, c-.1), (.06, c-.1), (.02, c-.04), (.06, c+.03), (0, c+.13), (-.06, c+.03), (-.02, c-.04)], "duck": [(-.1, c-.06), (.0, c-.1), (.09, c-.05), (.09, c+.01), (.02, c), (.03, c+.05), (-.0, c+.11), (-.06, c+.1), (-.08, c+.05), (-.12, c+.035), (-.07, c+.01)],
                  "spoon": [(.075*cos(rad(q)), c+.12*sin(rad(q))) for q in range(0, 360, 26)]}[h]
            F(hp, t, g, (0, .025, 0), .01)
            if h == "smile":
                strokes([(-.05, c-.01), (-.03, c-.045), (.03, c-.045), (.05, c-.01)], .01, "vdark", .008, y=-.024)
                for s in (-1, 1):
                    F([(s*.035+p, c+.03+q) for p, q in disc(.014, 6)], .008, "vdark", (0, -.024, 0), 0)
            if h == "spoon":
                F([(.05*cos(rad(q)), c+.09*sin(rad(q))) for q in range(0, 360, 36)], .008, GOLDD, (0, -.024, 0), 0)
            C((0, 0, c-.27), .025, .36, g, n=6, b=0), B((.055, 0, c-.42), (.08, .04, .045), g, .005), B((.045, 0, c-.33), (.06, .04, .04), g, .005)


if __name__ == "__main__":
    models({"PrisonRoll": ball_, "PrisonGlow": torch, "PrisonFragile": file_, "PrisonHeavy": cart, "PrisonLoud": links, "PrisonTreasure": keys})
