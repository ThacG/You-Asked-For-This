"""The six finds of the forest, after assets/previews/Concept_Items_Forest.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def cone():
    c, r = (0, 0, .58), .5
    ball(c, .46, "vdark:bark", n=12)
    for k, (el, n) in enumerate([(-62, 6), (-40, 9), (-18, 11), (4, 11), (26, 10), (47, 7), (68, 4)]):
        for i in range(n):
            with onto(c, r-.05, 360*i/n+(180/n if k % 2 else 0), el):
                w, h = .165, .16
                low = [(-w, 0, 0), (-w*.5, -h*.6, 0), (0, -h*.8, 0), (w*.5, -h*.6, 0), (w, 0, 0), (0, h, 0)]
                loft([low, [(x*.95, y*.8, .07) for x, y, _ in low], [(x*.3, y*.25+.06, .125) for x, y, _ in low]], "vcone:wood", 40)
                P([(-w*.6, 0), (0, -h*.12), (w*.6, 0), (0, h*.12)], .01, "vtan:wood", (0, 0, .1), (0, 0, 0), b=0)
    C((0, 0, 1.11), .05, .1, "vbrownL:wood", n=6)
    with onto(c, .62, 28, 14):
        rosette(.17, "vblue", 12, .85)


def pecker():
    bk, wd = "vdark:oldbark", "vtan:wood"
    for x, y in ((-.34, -.12), (.2, -.16), (-.26, .24), (.2, .22)):
        W([(x*1.25, y*1.4, 0), (x*.85, y*.8, .2)], .1, bk, 5)
    log = S.cut(S.rough(S.block((-.12, .05, .86), (.66, .46, 1.5), .12), .035, .14), S.block((.04, -.3, .88), (.4, .3, 1.3), .02), k=.02)
    ridged = lambda p: log(p)+.018*np.sin(p[:, 0]*30+np.sin(p[:, 2]*5)*1.5)*(p[:, 1] > -.13)
    S.sculpt(ridged, (-.6, -.4, .05), (.4, .45, 1.68), bk, 900, 110, tone=lambda p: wd if p[1] < -.13 and -.17 < p[0] < .22 else None)
    for x, y, z in ((-.3, -.1, 1.6), (-.15, .1, 1.63), (-.44, 0, .35), (-.4, -.16, .25), (.05, .2, 1.6)):
        ico((x, y, z), (.13, .12, .07), "vmoss:moss", 1, .35, 2, flat=True, seed=int(z*50))
    with at((.02, -.152, 1.3), UP):                                                  # worn by knocking
        P(star(9, .13, .07, 20), .008, "vbrown:wood", b=0), P(disc(.055, 8), .012, "vdark:wood", b=0)
    B((.02, -.17, .82), (.13, .04, .34), "vsteelD:bare", .012)
    for z in (.7, .94):
        C((.02, -.19, z), .03, .03, GOLD, UP, .008, 8)
    W([(.02, -.18, .82), (.06, -.42, .82), (.1, -.56, .84)], .05, "vsteelD:bare", section=[(-1, -.5), (1, -.5), (1, .5), (-1, .5)], angle=30)
    with at((.08, -.52, 1.02)):
        k, cr = "vink:oldpaint", "vcream:wood"
        S.sculpt(S.join(S.ball((0, -.08, 0), (.13, .15, .24), (14, 0, 0)), S.ball((0, 0, .28), (.115, .13, .12)), S.rod((0, -.14, -.2), (0, -.12, -.36), .07, .035), k=.1), (-.2, -.35, -.45), (.2, .25, .45), k, 480, 80, tone=lambda p: cr if p[1] > .03 and p[2] < .2 and abs(p[0]) < .09 or (p[1] > -.02 and .16 < p[2] < .31) else None)
        lathe([(.05, 0), (.03, .12), (0, .25)], "viron:wood", (0, .1, .28), (-90, 0, 0), n=8)
        loft([[(-.05, .11, .33), (.05, .11, .33), (.05, .1, .37), (-.05, .1, .37)], [(-.09, 0, .35), (.09, 0, .35), (.06, 0, .46), (-.06, 0, .46)], [(-.08, -.12, .3), (.08, -.12, .3), (.05, -.13, .46), (-.05, -.13, .46)], [(-.02, -.25, .4), (.02, -.25, .4), (.02, -.26, .45), (-.02, -.26, .45)]], "vred:oldpaint", 50)
        for s in (-1, 1):
            ball((s*.1, .05, .3), .025, "vink:gloss", n=8), ball((s*.12, .06, .31), .008, "vwhite", n=6)
            ball((s*.12, -.1, -.02), (.035, .1, .22), k, (16, 0, 0), 8)
            for z in (-.02, -.09):
                ball((s*.145, -.09, z), (.02, .08, .025), cr, (20, 0, 0), 6)
    W([(.08, -.56, .84), (.08, -.6, .5)], .018, "vtan:cloth", 5), ball((.08, -.6, .45), .065, "vred:gloss", n=10), lathe([(.03, 0), (.02, .1)], "vtan:cloth", (.08, -.6, .3), n=6)


def fireflies():
    lathe([(.49, .25), (.5, .48), (.45, .7), (.33, .87), (.19, .96), (.17, 1.08), (.21, 1.12), (.22, 1.16), (.19, 1.19)], "glass", n=24, angle=80)
    lathe([(0, 0), (.3, 0), (.42, .08), (.49, .25), (.42, .28), (.3, .28), (0, .3)], "vmoss:moss", n=16)
    for i in range(9):
        a, r = i*2.4, .12+.03*i
        ico((r*cos(a), r*sin(a), .27), (.1, .1, .06), "vlime:moss" if i % 3 == 0 else "vmoss:moss", 1, .3, 2, flat=True, seed=i)
    for x, y in ((.2, -.26), (-.22, -.22)):
        ico((x, y, .25), (.07, .06, .05), "vsteel:stone", 1, .2, 2, flat=True)
    for x, y, z in ((-.18, -.1, .76), (.22, -.08, .66), (-.24, -.16, .5), (.04, -.2, .58), (.18, .1, .48)):
        ball((x, y, z), .042, "g_yellow", n=8), ball((x, y, z+.045), (.022, .022, .03), "vink", n=6)
        for s in (-1, 1):
            P([(0, 0), (s*.08, .035), (s*.09, .0), (s*.05, -.02)][::-s], .006, "vice:gloss", (x, y, z+.06), (20, -s*25, 0), b=0)
    lathe([(.14, 1.1), (.165, 1.18), (.19, 1.36), (.17, 1.4), (0, 1.41)], "vtan:soil", n=14)
    wound((0, 0), .185, .985, "vtan:cloth", .024, 2, 16)
    ball((.14, -.15, 1.0), (.05, .04, .045), "vtan:cloth", n=8), W([(.15, -.16, 1.0), (.27, -.2, 1.02), (.36, -.2, .92), (.42, -.2, .82)], .02, "vtan:cloth", 5), W([(.15, -.16, 1.0), (.24, -.22, .94), (.3, -.28, .82)], .02, "vtan:cloth", 5)


def stump():
    bk = "vbrown:oldbark"
    base = S.join(S.pipe((0, 0, .62), .84, 1.24, 2, .74), *(S.path([(.7*cos(t), .7*sin(t), .42), (.98*cos(t), .98*sin(t), .12)], [.2, .15], .1) for t in (.3, 1.4, 2.5, 3.5, 4.4, 5.5)), k=.16)
    f = lambda p: base(p)+.022*np.sin(np.arctan2(p[:, 1], p[:, 0])*19+np.sin(p[:, 2]*4))
    S.sculpt(S.both(f, lambda p: .01-p[:, 2], .02), (-1.2, -1.2, 0), (1.2, 1.2, 1.3), bk, 700, 80, keep=lambda q: q[2] < 1.17)
    n = 9
    def fold(x, y):                                                                  # flat on top, hanging over the edge
        r = max(1e-6, math.hypot(x, y))
        if r < .86:
            return x, y, 1.27
        t = r-.86
        q = .86+.06*min(1, t/.05)+.12*t
        return x*q/r, y*q/r, 1.27-t*.95+.02*sin(math.atan2(y, x)*9)
    ax = np.linspace(-.98, .98, n)
    for i in range(n-1):                                                             # checked cloth, square by square
        for j in range(n-1):
            m = ("vred:cloth" if j % 2 else "vpink2:cloth") if i % 2 else ("vpink2:cloth" if j % 2 else "vwhite:cloth")
            q = [fold(ax[j+b_], ax[i+a]) for a, b_ in ((0, 0), (0, 1), (1, 1), (1, 0))]
            bm = bmesh.new()
            bm.faces.new([bm.verts.new((x, y, z+.012)) for x, y, z in q])
            if min(z for *_, z in q) < 1.2:
                bm.faces.new([bm.verts.new((x*.985, y*.985, z-.01)) for x, y, z in q][::-1])
            emit(bm, m, 60)
    for x, y in ((-.42, -.34), (.46, -.12)):
        lathe([(.14, 1.275), (.27, 1.33), (.28, 1.345), (.25, 1.345), (.17, 1.31), (0, 1.31)], "vwhite:ceramic", (x, y, 0), n=16), C((x, y, 1.315), .02, .015, "vsteelD", n=6, b=0)
    lathe([(0, 1.27), (.2, 1.27), (.23, 1.32), (.23, 1.52), (.19, 1.58)], "vberry:gloss", (-.2, .3, 0), n=16)
    lathe([(.27, 1.55), (.21, 1.63), (.21, 1.69), (.16, 1.73), (0, 1.74)], "vcream:cloth", (-.2, .3, 0), n=14), T((-.2, .3, 1.635), .21, .018, "vtan:cloth", n=14, k=4)
    with at((.12, -.42, 1.28), (0, 0, 20)):                                          # an ant with a plan
        k = "vdark:gloss"
        ball((-.12, 0, .1), (.085, .06, .06), k, (0, 20, 0), 8), ball((0, 0, .13), (.05, .04, .045), k, n=8), ball((.09, 0, .2), (.06, .055, .055), k, n=8)
        for s in (-1, 1):
            for x, d in ((-.03, -.07), (0, 0), (.03, .06)):
                W([(x, s*.03, .12), (x+d, s*.1, .15), (x+d*1.5, s*.13, 0)], .011, k, 4)
            W([(.04, s*.03, .16), (.05, s*.08, .26), (.05, s*.07, .38)], .011, k, 4), ball((.13, s*.03, .22), .014, "vwhite", n=6)
        with at((.04, 0, .37), (4, -6, 10)):
            for z, m, q in ((0, "vtan:food", .05), (.05, "vlime:leaf", .02), (.07, "vred:food", .02), (.09, "vtan:food", .05)):
                w = .27 if q < .03 else .25
                B((0, 0, z+q/2), (w, w, q), m, .008)
    for z, a_ in ((.62, -112), (.5, -100), (.4, -116)):
        lathe([(0, -.04), (.1, -.03), (.15, .01), (.1, .035), (0, .04)], "vtan:food", (.86*cos(rad(a_)), .86*sin(rad(a_)), z), n=10)
    for a_, z in ((-150, .3), (-60, .25), (-20, .5), (60, .3), (170, .6), (100, .2)):
        ico((.88*cos(rad(a_)), .88*sin(rad(a_)), z), (.13, .13, .16), "vmoss:moss", 1, .35, 2, flat=True, seed=int(z*50))


def morel():
    P([((.42+.05*sin(i*2.1))*cos(rad(24*i)), (.42+.05*sin(i*2.1))*sin(rad(24*i))) for i in range(15)], .1, "vmoss:moss", b=.03)
    for i in range(12):
        a = rad(i*30+8)
        ico((.36*cos(a), .36*sin(a), .1), (.11, .11, .07), "vlime:moss" if i % 4 == 0 else "vmoss:moss", 1, .35, 2, flat=True, seed=i)
    for x, y in ((-.27, -.2), (.3, -.14)):
        ico((x, y, .14), (.06, .05, .045), "vsteel:stone", 1, .2, flat=True)
    lathe([(.27, .1), (.22, .15), (.15, .25), (.13, .4), (.17, .55), (.2, .62)], "vice:gloss", n=16, angle=80)
    cap = S.both(S.ball((0, 0, .98), (.41, .41, .56)), lambda p: .55-p[:, 2], .1)
    g = np.random.default_rng(5)
    pt = np.array([sp((0, 0, .98), (.41, .41, .56), 360*(i+.5*(k % 2))/n+g.uniform(-5, 5), el) for k, (el, n) in enumerate(((-38, 8), (-14, 10), (10, 10), (34, 8), (58, 4), (82, 1))) for i in range(n)], "f")
    def holes(p):
        near = np.full((2, len(p)), 9, "f")
        for q in pt:
            d = np.linalg.norm((p-q)*np.array([1, 1, .8], "f"), axis=1)
            near = np.stack([np.minimum(near[0], d), np.minimum(near[1], np.maximum(near[0], d))])
        return cap(p)+.1*np.clip((near[1]-near[0]-.02)*9, 0, 1)
    S.sculpt(holes, (-.45, -.45, .5), (.45, .45, 1.58), "vhoney:gloss", 1900, 110, tone=lambda p: "vamber2:gloss" if cap(p[None].astype("f"))[0] < -.05 else None)


def acorn():
    lathe([(0, 0), (.03, .015), (.1, .07), (.22, .18), (.34, .36), (.41, .56), (.43, .76), (.42, .92), (.38, .98), (0, .98)], "vwine:wood", n=24, angle=80)
    lathe([(.36, .84), (.48, .86), (.51, .92), (.47, 1.06), (.36, 1.18), (.2, 1.26), (0, 1.28)], GOLDD, n=24, angle=80)
    c = (0, 0, .86)
    for k, (el, n, w) in enumerate(((8, 14, .13), (24, 13, .125), (40, 11, .115), (56, 8, .11), (72, 5, .1))):
        for i in range(n):
            with onto(c, (.5, .5, .41), 360*(i+.5*(k % 2))/n, el), at(rot=(-14, 0, 0)):
                P([(-w*.8, .05), (-w*.8, -.03), (0, -.13), (w*.8, -.03), (w*.8, .05)], .025, GOLD, (0, 0, -.005), b=0)
    W([(0, 0, 1.24), (.01, 0, 1.36), (.07, 0, 1.47)], [.065, .05, .06], GOLDD, 7)
    for i in range(13):                                                              # a beard of lichen, for its age
        az = 8+i*5.5
        p = [sp(c, (.49, .49, .4), az, 22+12*sin(i*2.2))]
        l, ox, oy = .5+.38*abs(sin(i*1.9)), sin(rad(az)), -cos(rad(az))
        for k in range(1, 6):
            r, a = .54+.03*sin(k*2+i), rad(az+5*sin(k*1.7+i*2))
            p.append((r*sin(a), -r*cos(a), p[0][2]-l*k/5))
        W(p, [.034, .036, .034, .028, .022, .008], "vsage:fur", 4)
        for k in (2, 3, 4):
            s, q = (-1)**(k+i), p[k]
            W([q, (q[0]-oy*s*.06+ox*.03, q[1]+ox*s*.06+oy*.03, q[2]-.05), (q[0]-oy*s*.09, q[1]+ox*s*.09, q[2]-.13)], [.022, .02, .007], "vsage:fur", 3)


if __name__ == "__main__":
    models({"ForestRoll": cone, "ForestLoud": pecker, "ForestGlow": fireflies, "ForestHeavy": stump, "ForestFragile": morel, "ForestTreasure": acorn})
