"""The six finds of the beach, after assets/previews/Concept_Items_Beach.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def coconut():
    c, r, h = (0, 0, .56), .55, "vcoco:fur"
    f = S.ball(c, (.56, .56, .55))
    eyes = [sp(c, .56, a, 62) for a in (-50, 20, 90)]
    g = S.cut(lambda p: f(p)+.012*np.sin(np.arctan2(p[:, 1], p[:, 0])*22+np.sin(p[:, 2]*9)), *[S.ball(e, .09) for e in eyes], k=.02)
    S.sculpt(g, (-.65, -.65, 0), (.65, .65, 1.2), h, 900, 90, tone=lambda p: "vdark:wood" if f(p[None].astype("f"))[0] < -.035 else None)
    for i in range(44):                                                              # hair
        az, el = u(0, 360), u(-50, 60)
        if abs((az+180) % 360-180) < 68 and -12 < el < 34:
            continue
        q, e = sp(c, .55, az, el), sp(c, .68, az+u(-14, 14), el+u(-12, 6))
        W([q, sp(c, .61, az, el), e], [.016, .012, .004], "vtan:hay" if i % 3 == 0 else "vbrown:hay", 3, caps=False)
    k = "vink:gloss"
    for s in (-1, 1):
        pts = [sp(c, .6, s*(24+17*cos(rad(a))*(1+.12*(sin(rad(a)) > 0))), 9+12.5*sin(rad(a))*(1 if sin(rad(a)) > 0 else 1.15)) for a in range(0, 360, 30)]
        W(pts, .035, k, 5, closed=True)
        with onto(c, .585, s*24, 8):
            P([(.165*cos(rad(a)), .125*sin(rad(a))) for a in range(0, 360, 30)], .02, "vnavy:gloss", (0, 0, 0), b=0), P(limb((-.08, -.02), (.02, .07), .016, .016, 1), .006, "vsky:gloss", (0, 0, .02), b=0)
    W([sp(c, .61, a, 13) for a in (-8, 0, 8)], .035, k, 5)
    W([sp(c, .6, a, 14) for a in range(-42, -111, -17)], .035, k, 5), W([sp(c, .6, a, 14) for a in (42, 54, 64)], [.035, .03, .02], k, 5)
    s0 = (.16, -.08, 1.0)
    line = [(s0[0]+.02*i, s0[1], s0[2]+.06*i) for i in range(5)]+[(.27, -.08, 1.27), (.32, -.08, 1.3)]+[(.32+.065*i, -.08, 1.3-.005*i) for i in range(1, 4)]
    for i, (a, b_) in enumerate(zip(line, line[1:])):
        W([a, b_], .048, "vred:gloss" if i % 2 else "vwhite:gloss", 8)


def whistle():
    o = "vflight:satin"
    f = S.join(S.pipe((.2, 0, .42), .4, .46, 1), S.block((-.28, 0, .5), (.86, .46, .34), .05, (0, -18, 0)), k=.05)
    f = S.join(f, S.pipe((.26, 0, .84), .11, .2, 1), k=.05)
    cuts = [S.block((-.66, 0, .39), (.34, .34, .17), .02, (0, -18, 0)), S.block((-.08, 0, .74), (.24, .3, .34), .02, (0, -18, 0)), S.pipe((.26, 0, .86), .05, .6, 1), S.pipe((.2, -.28, .42), .29, .14, 1), S.pipe((.2, .28, .42), .29, .14, 1)]
    inner = S.join(*cuts[:2], k=0)
    S.sculpt(S.cut(f, *cuts, k=.012), (-.9, -.3, 0), (.7, .3, 1.0), o, 1300, 130, tone=lambda p: "vorangeD:satin" if inner(p[None].astype("f"))[0] < .015 else None)
    ball((-.06, 0, .6), .1, "vyellow:gloss", n=10)
    sm = S.rough(S.block((-.6, 0, .32), (.26, .33, .07), .03, (0, -18, 0)), .02, .06)
    S.sculpt(sm, (-.95, -.25, .1), (-.5, .25, .45), "vsandy:sand", 160, 50)
    line = curve([(.26, -.12, .86), (.26, .1, .87), (.42, .16, .8), (.58, .1, .5), (.62, 0, .1), (.5, -.22, .045), (.62, -.42, .045), (.8, -.3, .045), (.76, -.06, .2), (.62, .02, .6), (.42, -.06, .84), (.28, -.14, .84)], 4)
    for i in range(0, len(line)-1, 1):
        W([line[i], line[i+1]], .036, "vred:cloth" if i % 2 else "vwhite:cloth", 5, caps=False)


def conch():
    m = "vpearl:gloss"
    with at((-.1, 0, .5), (0, 74, 24)):                                              # the tip of the spiral points to the right, the opening to the front left
        prof = []
        for z, r in ((-.42, .3), (-.3, .43), (-.1, .5), (.08, .47), (.16, .38), (.2, .4), (.3, .38), (.4, .28), (.43, .3), (.51, .27), (.58, .19), (.61, .2), (.67, .17), (.72, .11), (.75, .115), (.8, .08), (.92, 0)):
            prof.append((r, z))
        def shape(a, i, r, z):
            lip = max(0, 1-abs((a-200+180) % 360-180)/70)*(z < .0)
            return r*(1+.03*sin(rad(a*9))*(z < .3))+.12*lip, z+.02*sin(rad(a))-.1*lip
        ms = [m if i % 3 else "vpink3:gloss" for i in range(len(prof)-1)]
        spun(prof, ms, shape, 24, angle=60)
        lathe([(.3, -.41), (.27, -.36), (.2, -.24), (.1, -.16), (0, -.13)], "g_cyan", n=20, inside=True)
        lathe([(.29, -.4), (.33, -.47), (.38, -.43), (.36, -.33)], m, n=24, angle=80)
        for a, z, q in ((150, .05, .08), (175, .2, .065), (160, .34, .05)):
            r = {.05: .49, .2: .4, .34: .35}[z]
            with at((r*cos(rad(a)), r*sin(rad(a)), z), (0, 90, a)):
                lathe([(q*1.25, -.02), (q*.75, q*1.1), (q*.5, q*1.1), (q*.4, q*.7), (0, q*.6)], "vmanila:bone", n=8, angle=30)


def flipflop():
    m, st = "vconc:concrete", "vsteelD:bare"
    out = soft([(-.32, -1.2), (.32, -1.2), (.42, -.7), (.36, -.1), (.58, .5), (.5, 1.05), (.12, 1.24), (-.34, 1.16), (-.56, .8), (-.52, .3), (-.4, -.2), (-.44, -.7)], .3, 4, True)
    poly = np.array(out, "f")
    def slab(p):
        a, b = poly, np.roll(poly, -1, 0)
        d, ins = np.full(len(p), 9, "f"), np.zeros(len(p), bool)
        for (ax, ay), (bx, by) in zip(a, b):
            ex, ey = bx-ax, by-ay
            t = np.clip(((p[:, 0]-ax)*ex+(p[:, 1]-ay)*ey)/(ex*ex+ey*ey), 0, 1)
            d = np.minimum(d, np.hypot(p[:, 0]-ax-t*ex, p[:, 1]-ay-t*ey))
            ins ^= ((ay > p[:, 1]) != (by > p[:, 1])) & (p[:, 0] < ex*(p[:, 1]-ay)/(ey if abs(ey) > 1e-6 else 1e-6)+ax)
        q = np.where(ins, -d, d)+.05
        h = np.abs(p[:, 2]-.2)-.15
        return np.hypot(np.maximum(q, 0), np.maximum(h, 0))+np.minimum(np.maximum(q, h), 0)-.05
    foot = [S.ball((0, -.72, .42), (.24, .3, .09)), S.ball((-.04, -.2, .42), (.17, .45, .06)), S.ball((.02, .42, .42), (.32, .36, .09))]+[S.ball((-.24+.13*i, .84+.05*sin(i*.9)*1.4, .42), (.055 if i else .085, .08 if i else .11, .07)) for i in range(5)]
    crab = S.ball((.18, -.95, .4), (.1, .1, .16))
    f = S.cut(S.rough(slab, .01, .2), S.join(*foot, k=.03), crab, k=.03)
    S.sculpt(f, (-.65, -1.3, 0), (.65, 1.3, .5), m, 1700, 150, tone=lambda p: "vdark:soil" if crab(p[None].astype("f"))[0] < .012 else None)
    flat_ = [(-1, -.3), (1, -.3), (1, .3), (-1, .3)]
    for s in (-1, 1):
        W(curve([(s*.05, .74, .36), (s*.08, .66, .62), (s*.3, .3, .74), (s*.48, -.1, .62), (s*.5, -.4, .3)], 4), [min(.1, .05+.01*i) for i in range(17)], st, section=flat_, angle=40)
        C((s*.51, -.34, .32), .05, .05, "vsteel:bare", (0, 90, 0), .012, 8)
    C((0, .72, .48), .05, .3, st, n=8), ball((0, .68, .64), (.12, .07, .06), st, n=8)
    for i in range(9):
        a = rad(40*i)
        ico((.18+.13*cos(a), -.95+.12*sin(a), .4), (.045, .04, .025), "vsandy:sand", 1, .3, 2, flat=True, seed=i)


def castle():
    g = "vglassb:gloss"
    sand = "vsandy:sand"
    X, Y = .5, .46
    for x in (-X, X):
        for y in (-Y, Y):
            h = .92 if y < 0 else 1.0
            lathe([(.24, 0), (.245, .03), (.22, .34)], sand, (x, y, 0), n=14), lathe([(.22, .34), (.17, h-.18)], g, (x, y, 0), n=14, angle=80)
            lathe([(.17, h-.18), (.23, h-.1), (.23, h), (.17, h), (.17, h-.05), (0, h-.05)], g, (x, y, 0), n=14)
            for i in range(6):
                a = 60*i
                with at((x, y, h), (0, 0, a)):
                    B((0, -.2, .04), (.11, .06, .09), g, .008)
    for s in (-1, 1):
        for c_, sz in (((0, s*Y, 0), (2*X, .22, 0)), ((s*X, 0, 0), (.22, 2*Y, 0))):
            B((c_[0], c_[1], .15), (sz[0], sz[1], .3), sand, .01), B((c_[0], c_[1], .46), (sz[0]*.99, sz[1]*.94, .33), g, .01)
            for i in range(4):
                t = -.27+.18*i
                B((c_[0]+(t if sz[0] > sz[1] else 0), c_[1]+(t if sz[1] > sz[0] else 0), .66), (.1, .1, .09), g, .008)
    B((0, 0, .3), (.8, .7, .5), g, .02), B((0, 0, .08), (.9, .8, .16), sand, 0)
    F([(-.17, .0), (.17, .0), (.17, .26)]+arcpts(.17, 0, 180, 8, (0, .26))[1:], .06, g, (0, -Y-.09, 0), .01), F([(-.11, .0), (.11, .0), (.11, .24)]+arcpts(.11, 0, 180, 8, (0, .24))[1:], .02, "vsea:gloss", (0, -Y-.14, 0), 0)
    with at((-.5, -.69, .2), (60, 0, 0)):                                             # a shell
        P([(-.03, -.06), (.03, -.06)]+[(.085*cos(rad(a))*(1+.06*(-1)**(a//18)), .02+.085*sin(rad(a))*(1+.06*(-1)**(a//18))) for a in range(0, 181, 18)], .03, "vwhite:ceramic", b=.006)
    for x, y, r in ((.42, -.7, .04), (.58, -.68, .03), (-.3, -.62, .03), (.25, -.6, .035)):
        ico((x, y, .1), r, "vsteel:stone", 1, .2, flat=True)
    ball((0, 0, .56), (.2, .18, .06), sand, n=10)
    C((0, 0, 1.05), .02, 1.05, "vtan:wood", n=6)
    sheet([[(.01, 0, 1.55), (.01, 0, 1.27)], [(.17, -.03, 1.54), (.17, -.03, 1.27)], [(.32, .02, 1.53), (.32, .02, 1.27)], [(.46, 0, 1.5), (.46, 0, 1.3)]], "vred:paper", .014, 30)


def chest():
    w, d, br = "vcone:planks", "vbrown:planks", "vbrassD:bare"
    X, Y = .74, .46
    for z in (.1, .27, .44):
        for s in (-1, 1):
            B((0, s*(Y-.03), z), (2*X-.04, .07, .165), w, .012), B((s*(X-.03), 0, z), (.07, 2*Y-.04, .165), w, .012)
    B((0, 0, .04), (2*X-.06, 2*Y-.06, .06), "vdark:wood", 0), B((0, 0, .3), (2*X-.14, 2*Y-.14, .02), "vdark:wood", 0)
    for x in (-1, 1):
        for y in (-1, 1):
            B((x*(X-.06), y*(Y-.01), .28), (.15, .06, .56), br, .012), B((x*(X-.01), y*(Y-.06), .28), (.06, .15, .56), br, .012)
            for z in (.08, .47):
                ball((x*(X-.06), y*(Y+.02), z), .025, "vgoldD:gilt", n=6)
    B((0, -Y+.0, .47), (.2, .06, .2), br, .012), C((0, -Y-.03, .49), .025, .01, "vink", UP, 0, 8), F([(-.012, .42), (.012, .42), (.012, .49), (-.012, .49)], .01, "vink", (0, -Y-.027, 0), 0)
    with at((0, Y-.03, .55), (-68, 0, 0)):                                            # barrel lid, wide open
        n = 7
        for i in range(n):
            a0, a1 = 180*i/n, 180*(i+1)/n
            pt = lambda a, q: (-(Y-.02)+q*(Y-.02)*cos(rad(a)), q*.4*sin(rad(a)))
            P([pt(a0, 1), pt(a1, 1), pt(a1, .84), pt(a0, .84)], 2*X-.04, w if i % 2 else d, (-X+.02, 0, 0), SIDE, .006)
        for x in (-X+.02, X-.08):
            P([(-(Y-.02)+(Y-.02)*cos(rad(a)), .4*sin(rad(a))) for a in range(0, 181, 20)], .06, w, (x, 0, 0), SIDE, .005)
        for x in (-.52, .4):
            P([(-(Y-.02)+1.05*(Y-.02)*cos(rad(a)), 1.06*.4*sin(rad(a))) for a in range(0, 181, 20)]+[(-(Y-.02)+.9*(Y-.02)*cos(rad(a)), .9*.4*sin(rad(a))) for a in range(180, -1, -20)], .13, br, (x, 0, 0), SIDE, .006)
        B((0, -2*Y+.0, .08), (.2, .06, .18), br, .012)
    for i, m in enumerate(("vpurple", "vgreen", "vblue", "vred", "vyellow")):         # paid in on time every month
        with at((-.1, .24-.125*i, .3), (10, 0, 0)):
            h = .56-.05*i
            t = -.3+.15*i
            F([(-.44, 0), (.44, 0), (.44, h), (t+.2, h), (t+.16, h+.06), (t-.08, h+.06), (t-.12, h), (-.44, h)], .025, m+":paper", (0, 0, 0), .004), F([(-.41, 0), (.41, 0), (.41, h-.035), (-.41, h-.035)], .03, "vwhite:paper", (0, .035, 0), 0)
    for x, y, n in ((.52, .1, 5), (.55, -.16, 3), (.42, -.32, 3), (.6, .3, 4)):
        for k in range(n):
            C((x+.012*(-1)**k, y+.01*sin(k*2), .33+.05*k), .105, .045, GOLD, n=10, b=0)
    with at((-.12, -.38, .62), (78, 0, 4)):
        for s in (-1, 1):
            T((s*.15, 0, 0), .115, .017, "vcone:satin", n=16, k=4), W([(s*.265, 0, 0), (s*.28, 0, -.1), (s*.26, .02, -.28)], .013, "vcone:satin", 4)
            lathe([(.11, 0), (0, .012)], "vice:gloss", (s*.15, 0, -.005), n=14)
        W([(-.045, .01, 0), (0, .035, .01), (.045, .01, 0)], .015, "vcone:satin", 4)


if __name__ == "__main__":
    models({"BeachRoll": coconut, "BeachLoud": whistle, "BeachGlow": conch, "BeachHeavy": flipflop, "BeachFragile": castle, "BeachTreasure": chest})
