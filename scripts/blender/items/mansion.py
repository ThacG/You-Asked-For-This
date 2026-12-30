"""The six finds of the mansion, after assets/previews/Concept_Items_Mansion.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def croquet():
    r, c = .6, (0, 0, .6)
    whole = S.ball(c, r)
    bites = [S.ball(sp(c, .64, az, el), q) for az, el, q in ((34, 44, .13), (48, 38, .13), (44, 54, .12), (58, 50, .12))]
    f = S.cut(whole, *bites, k=.01)
    lo, hi = (lambda p: p[:, 2]-.5), (lambda p: p[:, 2]-.7)
    S.sculpt(f, (-.65, -.65, 0), (.65, .65, 1.25), "vred:gloss", 1500, 90, tone=lambda p: "vtan:wood" if whole(p[None].astype("f"))[0] < -.02 else ("vwhite:gloss" if .5 < p[2] < .7 else None), lines=(lo, hi))
    rf = lambda z: math.sqrt(max(.0004, r*r-(z-.6)**2))
    for a, z, da, h, w in ((-34, .2, 4, .4, 3), (-26, .16, 14, .36, 3.4), (-40, .24, -8, .3, 3), (-20, .2, 20, .22, 3), (-46, .3, -14, .2, 2.6)):       # it was used, after all
        wrap([(a-w, z), (a+w, z), (a+da*.6+w*.7, z+h*.6), (a+da, z+h), (a+da*.6-w*.7, z+h*.6)], rf, "vmoss:plaster", .006)


def gong():
    w = "vwine:oldpaint"
    for s in (-1, 1):
        B((s*.62, 0, .06), (.24, .56, .12), w, .025), B((s*.62, 0, .16), (.2, .36, .1), w, .025), B((s*.62, 0, .72), (.13, .13, 1.1), w, .02), B((s*.62, 0, .32), (.18, .18, .16), w, .02), B((s*.62, 0, 1.2), (.18, .18, .1), w, .02)
        C((s*.83, 0, 1.36), .1, .17, w, UP, .02, 12), C((s*.83, 0, 1.36), .05, .19, "vterra:oldpaint", UP, .01, 8)
    B((0, 0, .17), (1.2, .1, .09), w, .015)
    F([(-.86, 1.27), (.86, 1.27), (.86, 1.4), (.45, 1.42), (.3, 1.52), (.16, 1.64), (0, 1.68), (-.16, 1.64), (-.3, 1.52), (-.45, 1.42), (-.86, 1.4)], .15, w, (0, .075, 0), .025)
    F([(0, 1.34), (.05, 1.4), (.13, 1.4), (.15, 1.47), (.06, 1.46), (.05, 1.52), (0, 1.6), (-.05, 1.52), (-.06, 1.46), (-.15, 1.47), (-.13, 1.4), (-.05, 1.4)], .03, "vterra:oldpaint", (0, -.072, 0), .008)
    for s in (-1, 1):
        link((s*.24, 0, 1.19), .03, .09, .015, GOLDD, (90, 0, 0), 8, 4)
    with at((0, 0, .7), UP):
        g = "vgoldD:gilt"
        lathe([(0, -.06), (.44, -.06), (.48, -.03), (.48, .03), (.45, .055), (.38, .045), (.24, .065), (.15, .07), (.12, .11), (.06, .14), (0, .15)], [g]*7+["vgold:gilt"]*3, n=26)
    C((.72, -.13, 1.42), .02, .18, GOLDD, UP, .005, 8), ball((.72, -.23, 1.42), .045, GOLDD, n=8)
    for s in (-1, 1):
        W([(.72, -.19, 1.42), (.72+s*.03, -.2, 1.32), (.72, -.2, 1.2)], .012, "vpurple:cloth", 4)
    C((.72, -.2, 1.04), .032, .36, "vbrownL:wood", n=8), T((.72, -.2, .87), .034, .016, "vpurple:cloth", n=8, k=4), ball((.72, -.2, .77), (.1, .1, .1), "vcream:cloth", n=10)


def candle():
    m = "vwax:gloss"
    lathe([(0, 0), (.38, 0), (.46, .03), (.5, .1), (.52, .12), (.49, .14), (.44, .08), (.38, .055), (0, .055)], "vsteel:bare", n=26)
    def lumpy(a, i, r, z):
        return r*(1+.05*sin(rad(a*3+20))+.03*sin(rad(a*7))), z+(.05*sin(rad(a*2+40))+.03*sin(rad(a*5)) if i in (4, 5, 6) else 0)
    spun([(0, .05), (.34, .05), (.3, .14), (.285, .4), (.3, .8), (.28, .9), (.21, .91), (.15, .82), (0, .81)], m, lumpy, 22, angle=70)
    for a, l, w in ((-70, .3, .05), (-38, .55, .055), (-12, .22, .05), (14, .7, .05), (40, .35, .055), (66, .78, .05), (100, .4, .05), (150, .6, .055), (200, .3, .05), (240, .72, .05)):
        x, y = sin(rad(a)), -cos(rad(a))
        W([(.26*x, .26*y, .86), (.31*x, .31*y, .8), (.31*x, .31*y, .8-l*.6), (.32*x, .32*y, .8-l), (.32*x, .32*y, .77-l)], [w*.8, w, w*.8, w*1.15, w*.5], m, 6)
        if l > .65:
            ball((.36*x, .36*y, .08), (.09, .09, .04), m, n=8)
    W([(0, 0, .8), (.005, 0, .97), (.015, 0, 1.03)], .014, "vink", 5)
    lathe([(0, 1.0), (.05, 1.04), (.075, 1.12), (.06, 1.22), (.03, 1.34), (0, 1.48)], "g_violet", n=10, angle=80)
    with at((.18, -.45, .13), (72, 0, 22)):
        P([(.17*cos(rad(q))*(1 if abs(cos(rad(q))) < .8 else 1.0), .085*sin(rad(q))) for q in range(0, 360, 24)], .04, GOLDD, b=.01)
        lathe([(.075, .035), (.07, .06), (.045, .065), (.045, .09), (.03, .1), (0, .1)], GOLD, n=12)
        for s in (-1, 1):
            C((s*.13, 0, .045), .018, .015, "vsteel", n=6, b=0)


def bust():
    m = "vmarble:plaster"
    R((0, .05, 0), (1.3, 1.05, .14), m, .06, .03, seg=2), R((0, .05, .14), (1.14, .9, .32), m, .05, .03, seg=2), R((0, .05, .46), (1.24, 1.0, .1), m, .06, .03, seg=2)
    F([(-.36, .22), (-.3, .18), (.3, .18), (.36, .22), (.36, .38), (.3, .42), (-.3, .42), (-.36, .38)], .03, GOLDD, (0, -.395, 0), .008)
    for s in (-1, 1):
        C((s*.31, -.425, .3), .018, .02, "vsteel", UP, 0, 6)
    def both(f, a, *more):
        """The same on the left and on the right. The first point, and for a rod the second too, changes sides."""
        flip = lambda q, s: (s*q[0], *q[1:])
        return [f(flip(a, s), *((flip(more[0], s), *more[1:]) if f is S.rod else more)) for s in (-1, 1)]
    skull = S.join(S.ball((0, .06, 1.76), (.34, .38, .4)), S.ball((0, -.06, 1.5), (.27, .3, .26)), S.ball((0, -.3, 1.36), (.16, .11, .1)), k=.1)
    face = S.cut(skull, *both(S.ball, (.14, -.36, 1.77), (.1, .09, .075)), k=.05)
    face = S.join(face, S.path([(0, -.33, 1.84), (0, -.43, 1.74), (0, -.52, 1.62)], [.05, .06, .095], .05), *both(S.ball, (.08, -.42, 1.61), (.06, .06, .05)), *both(S.rod, (.27, -.27, 1.9), (.05, -.38, 1.85), .055), *both(S.ball, (.2, -.26, 1.6), (.1, .09, .09)), k=.05)
    eyes = S.join(*both(S.ball, (.14, -.3, 1.76), (.075, .06, .055)), k=.0)
    tache = S.join(*[S.path([(0, -.42, 1.51), (s*.14, -.43, 1.46), (s*.3, -.3, 1.47), (s*.37, -.22, 1.55)], [.05, .075, .055, .02], .04) for s in (-1, 1)], k=.02)
    hair = S.join(S.ball((0, .2, 1.95), (.38, .33, .3)), S.path([(-.3, -.05, 1.98), (-.05, -.22, 2.12), (.2, -.12, 2.12), (.34, .05, 1.98)], [.1, .13, .12, .1], .05), *[S.path([(s*.33, .02, 1.86), (s*.35, -.05, 1.66), (s*.31, -.14, 1.44)], [.07, .09, .1], .05) for s in (-1, 1)], k=.05)
    curls = lambda p: hair(p)+.014*np.sin(p[:, 0]*24+p[:, 1]*12+np.sin(p[:, 2]*8)*2)
    ears = S.join(S.ball((.39, .1, 1.7), (.05, .09, .12)), S.cut(S.ball((-.39, .1, 1.7), (.05, .09, .12)), S.ball((-.41, .06, 1.8), .07), k=.01), k=.01)
    big, c = 1.2, np.array((0, 0, 1.3), "f")
    head = S.tilted(S.join(face, eyes, tache, curls, ears, k=.008), (0, 0, 1.3), (-15, 0, 0))
    up = lambda p: head(((p-c)/big+c).astype("f"))*big
    S.sculpt(up, (-.6, -.8, 1.2), (.6, .7, 2.5), m, 1500, 140)
    coat = S.join(S.both(S.ball((0, .08, .86), (.72, .4, .42)), lambda p: .56-p[:, 2], .03), S.rod((0, .06, 1.0), (0, .05, 1.3), .24, .2), k=.12)
    S.sculpt(coat, (-.8, -.5, .56), (.8, .6, 1.34), m, 360, 80)
    for s in (-1, 1):                                                                # lapels, collar, neckcloth
        sheet([[(s*.2, -.2, 1.26), (s*.34, -.1, 1.24)][::s], [(s*.2, -.33, 1.08), (s*.44, -.2, 1.1)][::s], [(s*.1, -.38, .9), (s*.3, -.33, .92)][::s], [(s*.02, -.38, .7), (s*.08, -.37, .7)][::s]], m, .05, 30)
    S.sculpt(S.join(S.ball((0, -.31, 1.14), (.11, .09, .08)), S.ball((0, -.37, .97), (.1, .06, .16)), S.ball((.12, -.26, 1.18), (.1, .08, .06)), S.ball((-.12, -.26, 1.18), (.1, .08, .06)), k=.03), (-.3, -.5, .75), (.3, -.1, 1.3), m, 160, 50)
    with at((0, 0, 1.3), (-15, 0, 0), 1.2):
        for s in (-1, 1):                                                            # eyes that look down on everybody
            ball((s*.135, -.352, .448), (.03, .014, .028), "vink:stone", n=7)
        with at((-.14, -.4, .46), (86, 0, -8)):
            T((0, 0, 0), .118, .02, GOLD, n=18, k=4)
    chain([(-.29, -.41-.0*i, 1.86-.08*i) for i in range(9)], .024, GOLD, .009, 6, 3)


def moustache():
    p = [(0, .5, .13), (.15, .59, .175), (.32, .53, .195), (.48, .41, .185), (.63, .37, .155), (.77, .42, .11), (.85, .54, .08), (.82, .66, .06), (.73, .69, .045), (.68, .63, .025)]
    b = "vblue:gloss"
    fine = curve([(x, r, z) for x, z, r in p], 2)
    for s in (-1, 1):
        W([(s*x, 0, z) for x, r, z in fine], [r for _, r, _ in fine], "vwhite:ceramic", 12, angle=80)
        W([(s*x, -r*.985, z) for x, r, z in fine[1:13]], .012, b, 4)
        for i, (x, r, z) in enumerate(fine[2:14]):                                   # brush marks along the vine
            for q, d in ((1, .55), (-1, -.5)):
                if (i+(q > 0)) % 2:
                    e = d*.9
                    ball((s*x, -r*cos(e)*.99, z+r*sin(e)), (.06, .012, .024), b, (degrees(e), -s*(50 if q > 0 else -30), 0), 8)
        C((s*.4, 0, .19), .035, .16, GOLDD, n=8), lathe([(.08, .1), (.08, .13), (.04, .15)], GOLDD, (s*.4, 0, 0), n=10)
        T((s*.4, 0, .47), .215, .03, GOLDD, (90, 0, 90), 12, 5, 180, 180)
    ball((0, 0, .5), (.09, .145, .135), "vwhite:ceramic", n=12)
    R((0, 0, 0), (1.16, .5, .06), GOLDD, .1, .015, seg=2), R((0, 0, .06), (1.04, .4, .05), GOLDD, .08, .015, seg=2)


def portrait():
    A, B_, cz = .56, .66, .82
    el = lambda k, n=28: [(A*k*cos(2*pi*i/n), cz+B_*k*sin(2*pi*i/n)) for i in range(n)]
    F(el(1.05, 24), .04, "vdark:wood", (0, .06, 0), 0)
    W([(x, 0, z) for x, z in el(1.12)], .09, GOLD, section=[(-1, -.7), (.2, -1), (1, -.4), (1, .4), (.2, 1), (-1, .7)], closed=True, angle=40)
    W([(x, -.075, z) for x, z in el(1.03)], .022, GOLDD, 4, closed=True)
    for a in range(0, 360, 45):
        big = a % 90 == 0
        x, z = A*1.17*cos(rad(a)), cz+B_*1.15*sin(rad(a))
        t = math.degrees(math.atan2(z-cz, x))
        ball((x, -.07, z), (.09, .06, .09) if big else (.06, .045, .06), GOLD, n=8)
        for s in (-1, 1):
            q = rad(t+s*90)
            l = .13 if big else .1
            ball((x+l*cos(q), -.055, z+l*sin(q)), (.1 if big else .075, .045, .045), GOLD, (0, -(t+s*70), 0), 8)
        if big:
            ball((x+.05*cos(rad(t)), -.06, z+.05*sin(rad(t))), (.07, .04, .04), GOLD, (0, -t, 0), 8)
    F(el(1.0, 24), .012, "vmoss:canvas", (0, .015, 0), 0)
    lay = lambda pts, m, k: F(pts, .008, m, (0, .004-.006*k, 0), 0)
    dot = lambda x, z, r, r2, n=12: [(x+r*p, z+r2*q) for p, q in disc(1, n)]
    def person(x, z, k, coat, skin="vskin:food", hair="vbrown", o=0, dress=False):
        lay([(x-.17*k, z-.42*k), (x+.17*k, z-.42*k), (x+.15*k, z-.13*k), (x+.05*k, z-.07*k), (x-.05*k, z-.07*k), (x-.15*k, z-.13*k)], coat+":canvas", 1+o)
        lay([(x-.035*k, z-.12*k), (x+.035*k, z-.12*k), (x+.03*k, z), (x-.03*k, z)], skin, 2+o)
        if not dress:
            lay([(x-.05*k, z-.08*k), (x, z-.2*k), (x+.05*k, z-.08*k)][::1], "vwhite", 2+o)
        lay(dot(x-.015*k, z+.05*k, .115*k, .125*k), hair, 2+o)
        lay(dot(x+.015*k, z+.03*k, .088*k, .1*k), skin, 3+o)
        lay([(x+.09*k, z+.05*k), (x+.125*k, z+.02*k), (x+.09*k, z+.01*k)][::-1], skin, 3+o)
        lay(dot(x+.055*k, z+.045*k, .012*k, .017*k, 6), "vink", 4+o)
        lay(limb((x+.035*k, z-.03*k), (x+.075*k, z-.022*k), .007*k, .007*k, 1), "vcrimson", 4+o)
    person(-.2, 1.12, 1.05, "vwine", hair="vdark"), person(.14, 1.08, 1, "vpurple", hair="vbrown", o=0, dress=True)
    lay(limb((-.17, 1.105), (-.1, 1.115), .014, .012, 2), "vdark", 5)
    lay(dot(.1, 1.26, .06, .05, 10), "vbrown", 3)
    person(-.24, .66, .95, "vjade", hair="vbrownL", o=4), person(.04, .56, .9, "vsky", hair="vyellow", o=4, dress=True)
    lay(dot(-.04, .5, .045, .06, 8), "vyellow", 9), lay([(-.04, .69), (.0, .71), (-.01, .66)][::-1], "vblue", 9)
    lay(dot(.31, .82, .09, .1), "vtan:canvas", 5), lay([(.2, .48), (.42, .52), (.43, .66), (.36, .74), (.26, .74), (.19, .64)], "vtan:canvas", 5)
    with at((0, .3, 0), (0, 0, 0)):
        W([(0, -.2, .95), (0, .1, .02)], .05, "vdark:wood", section=[(-1, -.5), (1, -.5), (1, .5), (-1, .5)], angle=30)


if __name__ == "__main__":
    models({"MansionRoll": croquet, "MansionLoud": gong, "MansionGlow": candle, "MansionHeavy": bust, "MansionFragile": moustache, "MansionTreasure": portrait})
