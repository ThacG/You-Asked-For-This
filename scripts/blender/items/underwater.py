"""The six finds of the sea, after assets/previews/Concept_Items_Underwater.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def barnacle(r, h=None):
    """A small house of chalk that faces along Z."""
    h = h or r*.9
    spun([(r, -.02), (r*.8, h*.6), (r*.52, h), (r*.36, h*.8), (0, h*.6)], ["vbarna:stone"]*3+["vink"], lambda a, i, q, z: (q*(1+(.1 if round(a/36) % 2 else -.08)*(i < 3)), z), 10, angle=25)


def urchin():
    c, r = (0, 0, .55), .4
    S.sculpt(S.rough(S.ball(c, r), .012, .09), (-.5, -.5, .05), (.5, .5, 1.05), "vurchin:plaster", 620, 70)
    n = 34
    face = Vector((0, -cos(rad(8)), sin(rad(8))))
    for i in range(n):
        z = 1-2*(i+.5)/n
        a = i*137.508
        q = (1-z*z)**.5
        v = Vector((q*cos(rad(a)), q*sin(rad(a)), z))
        if v.dot(face) > .76 or v.z < -.93:
            continue
        e = v.to_track_quat("Z", "Y").to_euler()
        l = .225+.03*sin(i*2.7)
        with at(tuple(Vector(c)+v*(r-.03)), tuple(degrees(t) for t in e)):
            lathe([(.085, 0), (.075, l*.5), (.066, l*.68), (.05, l*.95), (0, l*1.05)], ["vurchin:plaster", "vurchin:plaster", "vurchinL:plaster", "vurchinL:plaster"], n=8, angle=60)
    for a, e in ((-42, 30), (-48, -12), (44, -8), (0, 38), (20, 42), (-20, -32), (26, -34), (4, -24)):
        ico(sp(c, r, a, e), .03, "vurchinL:plaster", 1)
    for s in (-1, 1):
        with onto(c, r*.96, s*24, 13):
            ball((0, 0, 0), (.115, .125, .06), "vwhite:gloss", n=14), ball((-s*.018, 0, .042), (.07, .078, .03), "vink:gloss", n=12), ball((-s*.018+.024, .03, .072), .02, "vwhite", n=6)
    with onto(c, r*1.0, 0, -13):
        P([(-.085, .035), (.085, .035), (.075, -.02), (.04, -.06), (0, -.072), (-.04, -.06), (-.075, -.02)][::-1], .022, "vwinedark", (0, 0, .0), b=0), P([(-.042, -.028), (.042, -.028), (.03, -.054), (0, -.063), (-.03, -.054)][::-1], .027, "vpink2", b=0)


def horn():
    b_ = BRASS
    way = curve([(-.26, 0, .56), (-.1, 0, .42), (.06, .0, .24), (.28, 0, .16), (.48, 0, .26), (.54, 0, .5), (.57, 0, .68)], 3)
    n = len(way)
    W(way, [.19-.07*min(1, i/9) for i in range(n)], b_, 14, angle=80)
    with at((-.2, 0, .5), (0, -72, 0)):                                              # its wide mouth looks at whoever asked
        k = [(.17, 0), (.2, .1), (.26, .24), (.36, .36), (.44, .41)]
        lathe(k, b_, n=28, angle=80), lathe([(0, .02), (.14, .06), (.22, .22), (.32, .34), (.44, .415)][::-1], "vbrassD:gilt", n=26, inside=True), T((0, 0, .41), .44, .03, b_, n=30, k=6), T((0, 0, .01), .18, .03, b_, n=20, k=5)
        rf = lambda z: float(np.interp(z, [p[1] for p in k], [p[0] for p in k]))
        for a, z, q in ((95, .25, .09), (20, .17, .07), (150, .14, .06), (-60, .24, .1), (230, .28, .08)):
            wrap([(a+degrees(q*(1+.35*sin(i*2.3))*cos(2*pi*i/9)/rf(z)), z+q*.7*(1+.35*sin(i*2.3))*sin(2*pi*i/9)) for i in range(9)], rf, "vverd:plaster", .005, rings=1)
    with at((.585, 0, .7), (0, 12, 0)):
        for z, r in ((.0, .135), (.06, .15), (.115, .13)):
            T((0, 0, z), r, .032, b_, n=18, k=5)
        spun([(.1, .1), (.2, .15), (.285, .27), (.3, .38), (.25, .52), (.13, .6), (0, .62)], "viron:rubber", lambda a, i, r, z: (r*(1-(.05 if round(a/15) % 3 == 0 else 0)), z), 24, angle=45)
    for x, z, s in ((.16, .24, .075), (.5, .33, .06), (.36, .24, .05)):
        ico((x, -.085, z), (s, .045, s*.8), "vverd:plaster", 1, .2, 2, seed=int(x*100))
    with at((.3, -.1, .19), (78, 0, 0)):
        barnacle(.11)
    with at((.46, .08, .26), (-80, 0, 30)):
        barnacle(.07)
    with at((-.13, -.12, .47), (70, 0, -10)):
        barnacle(.055)
    for s in (-1, 1):                                                                # so that it does not roll away
        ico((.28, s*.1, .035), (.08, .05, .04), b_, 1)


def jar():
    lathe([(.4, .05), (.47, .1), (.49, .22), (.49, 1.0), (.45, 1.12), (.38, 1.19), (.38, 1.28)], "glass", n=24, angle=80)
    lathe([(0, 0), (.39, 0), (.455, .025), (.465, .07), (.43, .09), (0, .09)], "vglassC:gloss", n=24)
    teal = "vseaT:gloss"                                                             # the water behind him and its surface
    wall = [[(.462*cos(rad(a)), .462*sin(rad(a)), z) for z in (.08, .94)] for a in range(-10, 191, 20)]
    sheet(wall, teal, .012, 80)
    P(disc(.46, 18), .01, "vfinT:gloss", (0, 0, .93), b=0), T((0, 0, .94), .463, .012, "vcrysA:gloss", n=22, k=3)
    sand = S.both(S.pipe((0, 0, .15), .455, .24), lambda p: p[:, 2]-.2-.03*np.sin(p[:, 0]*8+1)-.02*np.cos(p[:, 1]*9), .02)
    S.sculpt(sand, (-.5, -.5, .05), (.5, .5, .32), "vsandG:sand", 260, 60), ico((-.24, -.22, .23), (.11, .08, .07), "vpebble:stone", 2, .1, 2)
    with at((.03, -.08, .55), (0, 4, -32), .92):                                           # he looks out to the left
        f = S.join(S.ball((0, 0, 0), (.24, .165, .185)), S.ball((.2, 0, .01), (.09, .05, .07)), k=.08)
        mouth = S.ball((-.235, -.0, -.05), (.06, .08, .035))
        f = S.cut(f, mouth, k=.01)
        S.sculpt(f, (-.3, -.22, -.25), (.32, .22, .25), "vfishT:gloss", 460, 90, tone=lambda p: "vwinedark" if mouth(p[None].astype("f"))[0] < .008 else "vfishB:gloss" if p[2] < -.045-.12*max(0, p[0]) else None, lines=(lambda p: p[:, 2]+.045+.12*np.maximum(0, p[:, 0]),))
        fin = "vfinT:gloss"
        for s in (-1, 1):
            ball((-.14, s*.122, .05), (.07, .05, .072), "vwhite:gloss", n=12), ball((-.158, s*.162, .052), (.036, .02, .04), "vink:gloss", n=8), ball((-.17, s*.178, .07), .01, "vwhite", n=5)
            sheet([[(.03, s*.15, .0), (.03, s*.15, -.07)], [(.12, s*.23, .03), (.11, s*.23, -.1)], [(.18, s*.26, .02), (.16, s*.26, -.11)]], fin, .02)
        sheet([[(-.06, 0, .16), (-.06, 0, .18)], [(.03, 0, .16), (.04, 0, .28)], [(.12, 0, .12), (.16, 0, .25)], [(.19, 0, .07), (.23, 0, .15)]], fin, .022)
        for e in (1, -1):
            sheet([[(.26, 0, .03), (.26, 0, -.01)], [(.34, 0, .03+e*.07), (.35, 0, .0+e*.01)], [(.42, 0, .02+e*.15), (.44, 0, .01+e*.04)]], fin, .022)
        W(curve([(-.1, 0, .17), (-.12, 0, .29), (-.24, 0, .33), (-.33, 0, .25)], 3), .016, "vfishT:gloss", 5), ball((-.335, 0, .2), .062, "g_cyan", n=12)
    for x, y, z, r in ((-.3, -.3, .5, .03), (-.33, -.25, .68, .022), (.3, -.32, .78, .028), (.34, -.27, .6, .018), (-.1, -.38, .84, .022), (.2, -.36, .36, .018)):
        ico((x, y, z), r, "vcrysA:gloss", 1)
    b_ = BRASS
    w = 36
    spun([(.36, 1.24), (.43, 1.24), (.44, 1.26), (.44, 1.42), (.42, 1.45), (.38, 1.46), (0, 1.455)], b_, lambda a, i, r, z: (r+(.007 if round(a/360*w) % 3 < 2 else -.01)*(i in (2, 3)), z), w, angle=35), T((0, 0, 1.235), .425, .02, b_, n=26, k=4)
    for x, y in [(0, 0)]+[(.16*cos(rad(a)), .16*sin(rad(a))) for a in range(0, 360, 90)]+[(.29*cos(rad(a+22)), .29*sin(rad(a+22))) for a in range(0, 360, 60)]:
        C((x, y, 1.458), .035, .006, "vink", b=0, n=6)


def safe():
    m, d, b_ = "vsafe:chipped", "vsafeD:chipped", BRASS
    X, Y, z0, H = 1.06, .9, .2, 1.66
    for x in (-1, 1):
        for y in (-1, 1):
            B((x*(X-.2), y*(Y-.2), .12), (.34, .34, .24), m, .02)
    B((0, 0, z0+H/2), (2*X, 2*Y, H), m, .07)
    for z in (z0+.06, z0+H-.16):
        B((0, 0, z+.05), (2*X+.05, 2*Y+.05, .1), m, .025)
    with at((0, -Y, z0)):
        F(soft(rect(1.66, 1.24, -.04, .82), .08, 2, True), .02, "vink", (0, 0, 0), 0), F(soft(rect(1.56, 1.14, -.04, .82), .07, 2, True), .07, d, (0, 0, 0), .02)
        for z in (.48, 1.16):                                                        # hinges
            C((.86, -.05, z), .07, .3, m, b=.015, n=8), C((.86, -.05, z), .075, .03, d, b=0, n=8)
        with at((-.06, -.07, 1.16), UP):
            n = 24
            spun([(.24, 0), (.25, .03), (.235, .06), (.2, .065), (.19, .055), (.12, .055), (.115, .1), (.1, .125), (0, .13)], b_, lambda a, i, r, z: (r, z), n, angle=35)
            for i in range(8):
                with at(rot=(0, 0, 45*i)):
                    P(rect(.012, .035, 0, .215), .07, "vink", b=0)
        with at((-.04, -.07, .6), UP):                                               # the wheel of a ship that did not need it any more
            C((0, 0, .06), .05, .12, b_, b=.01, n=10), T((0, 0, .11), .22, .036, b_, n=16, k=4), lathe([(.085, .07), (.085, .14), (.06, .165), (0, .17)], b_, n=14)
            for i in range(6):
                with at((0, 0, .11), (0, 0, 60*i+15)), at(rot=(-90, 0, 0)):
                    lathe([(.022, .06), (.022, .25), (.04, .27), (.045, .34), (.03, .38), (0, .385)], b_, n=6, angle=50)
    for p, rot, r in (((.5, -Y-.04, z0+.34), (90, 0, 0), .1), ((.66, -Y-.06, z0+.28), (90, 0, 0), .075), ((-X-.01, -.5, 1.15), (90, 0, -90), .12), ((-X-.01, -.32, 1.02), (90, 0, -90), .1), ((-X-.01, -.62, .52), (90, 0, -90), .1), ((.12, -.5, z0+H-.0), (0, 0, 0), .11), ((.34, -.58, z0+H-.0), (0, 0, 0), .09), ((X+.01, .3, .9), (90, 0, 90), .12), ((.2, Y, .8), (-90, 0, 0), .12)):
        with at(p, rot):
            barnacle(r)
    with at((-.5, -.46, z0+H+.03), (6, 0, 16)):                                      # somebody is resting
        arms = [S.path([(0, 0, .03), (.24*cos(rad(a)), .24*sin(rad(a)), .05), (.43*cos(rad(a+8)), .43*sin(rad(a+8)), .0)], [.13, .09, .045], .05) for a in range(18, 378, 72)]
        S.sculpt(S.join(*arms, k=.06), (-.55, -.55, -.08), (.55, .55, .25), "vstar:plaster", 250, 70)
        for a in range(18, 378, 72):
            for q, z in ((.16, .145), (.29, .115)):
                ico((q*cos(rad(a+2)), q*sin(rad(a+2)), z), .026, "vcream:plaster", 0)
    for i, (x, l, w, m_) in enumerate(((.46, .85, .1, "vweed"), (.66, 1.1, .1, "vweedL"), (.84, .62, .09, "vweed"))):
        top = z0+H+.05
        line = curve([(x-.5, .1+.1*i, top), (x-.2, -.3, top+.07), (x, -.7, top+.05), (x+.03, -Y-.07, top-.07), (x+.0, -Y-.09, top-l*.5), (x+.07, -Y-.08, top-l)], 2)
        n = len(line)
        sheet([[(a+.05*sin(k*1.3+i)-w*(.3+.7*sin(pi*min(1, .2+.75*k/(n-1))))*q, b2, c) for q, b2, c in ((-1, b, c_), (0, b-.02, c_+.02), (1, b, c_))] for k, (a, b, c_) in enumerate(line)], m_+":satin", .025)
    with at((X+.03, -.3, 0)):
        line = curve([(-.5, 0, z0+H+.05), (-.1, -.05, z0+H+.1), (.05, 0, z0+H-.1), (.05, .06, 1.3), (.06, .0, .95)], 2)
        sheet([[(a, b+q*.1, c) for q in (-1, 0, 1)] for a, b, c in line], "vweed:satin", .025)


def conch():
    sand = S.both(S.rough(S.join(S.ball((.1, -.05, 0), (.62, .46, .13)), S.ball((-.2, .1, 0), (.4, .34, .12)), k=.1), .01, .1), lambda p: .002-p[:, 2], .004)
    S.sculpt(sand, (-.75, -.6, 0), (.75, .6, .25), "vsandG:sand", 380, 60)
    for x, y, r, m in ((-.4, -.24, .07, "vpebble:stone"), (-.12, -.38, .035, "vbarna:stone"), (.1, -.42, .03, "vpebble:stone"), (-.52, -.08, .03, "vbarna:stone")):
        ico((x, y, .07), (r, r*.8, r*.7), m, 1)
    g = "vshell:gloss"
    with at((.16, -.05, .5), (0, 0, -36)), at(rot=(0, -66, 0)):                       # Z runs from the mouth to the tip
        turns, step = 4.6, 15
        n = int(turns*step)
        pts, rr = [], []
        for i in range(n+1):
            t = i/n
            s = (1-t)**1.15
            a = 2*pi*i/step-.5
            q = .2*s+.004
            pts.append((q*cos(a), q*sin(a), -.1+1.02*(1-s)*1.0))
            rr.append(.27*s+.012)
        W(pts, rr, g, 9, angle=80)
        for i in range(2, 42, 5):                                                    # knobs along the spiral
            p, c = Vector(pts[i]), Vector((0, 0, pts[i][2]))
            out = (p-c).normalized()
            ball(tuple(p+out*rr[i]*.99), .04+.1*rr[i], "vpearlA:gloss" if i % 2 == 0 else "vshell:gloss", n=8)
        with at((.03, .04, .0), (0, 176, 0)), at(rot=(0, 0, 60)):          # the wide lip, in soft waves
            k = 32
            wave = lambda a, i, r, z: (r*(1+.1*cos(rad(a*2))+(.05*cos(rad(a*6)) if i > 1 else 0)), z+(.035*cos(rad(a*6+40)) if i > 1 else 0))
            spun([(.23, -.06), (.27, .08), (.34, .22), (.42, .3)], g, wave, k, angle=80)
            spun([(.42, .302), (.335, .215), (.25, .08), (.16, -.02), (0, -.06)][::1], "vshellD:gloss", lambda a, i, r, z: wave(a, 3-i, r*.99, z), k, angle=80)
            W([((.42*(1+.1*cos(2*b)+.05*cos(6*b)))*cos(b), (.42*(1+.1*cos(2*b)+.05*cos(6*b)))*sin(b), .3+.035*cos(6*b+rad(40))) for b in [2*pi*i/k for i in range(k)]], .022, "viceC:gloss", 4, closed=True)


def crown():
    g, R0 = BRASS, .54
    n = 40
    def top(a):
        t = abs((a+90+36) % 72-36)/36
        return .33+(.36+(.13 if abs((a+90+180) % 360-180) < 36 else 0))*(1-t)**1.9
    lean = lambda z: R0+.14*max(0, z-.25)
    prof = [0, 1, 2, 3, 4, 5]
    def shape(a, i, r, z):
        h = top(a)
        z = (.0, .22, h*.6+.1, h, h, .0)[i]
        r = (R0+.01, R0+.01, lean(h*.6+.1)+.012, lean(h)+.01, lean(h)-.045, R0-.05)[i]
        return r, z
    spun([(0, i) for i in prof], g, shape, n, angle=35)
    for z, r in ((.03, .03), (.25, .022)):
        T((0, 0, z), R0+.015, r, g, n=26, k=3)
    for i in range(5):
        a = -90+72*i
        r, z = lean(top(a)), top(a)
        big = .135 if i == 0 else .115
        c, s = cos(rad(a)), sin(rad(a))
        lathe([(.04, -.05), (.06, .0), (.085, .03), (.075, .05), (0, .05)], g, (r*c-.015*c, r*s-.015*s, z), n=12, angle=50)
        ball((r*c-.015*c, r*s-.015*s, z+.03+big), big, "vpearl:gloss", n=9)
        for k in range(1, 7):                                                        # strings of small pearls from point to point
            t = k/7
            b = rad(a+72*t)
            z_ = .6-.27*(1-(2*t-1)**2)**.8
            q = lean(z_)+.045
            ico((q*cos(b), q*sin(b), z_), .034, "vpearl:gloss", 0)
    for i in range(10):                                                              # bubbles in its band
        a = -90+36*i
        big = i % 2 == 0
        with at(((R0+.005)*cos(rad(a)), (R0+.005)*sin(rad(a)), .142), (0, 90, a)):
            r = .088 if i == 0 else .068 if big else .02
            if big:
                T((0, 0, .01), r, .018, g, n=10, k=3), ball((0, 0, .01), (r*.95, r*.95, .05), "vgemB:gloss", n=8), ball((-r*.35, -r*.3, .05), r*.16, "vwhite", n=5)
            else:
                ico((0, 0, .01), .028, g, 0)


if __name__ == "__main__":
    models({"UnderwaterRoll": urchin, "UnderwaterLoud": horn, "UnderwaterGlow": jar, "UnderwaterHeavy": safe, "UnderwaterFragile": conch, "UnderwaterTreasure": crown})
