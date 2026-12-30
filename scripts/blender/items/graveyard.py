"""The six finds of the graveyard, after assets/previews/Concept_Items_Graveyard.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def eyeball():
    r, c = .55, (0, 0, .55)
    whole = S.ball(c, r)
    chip = S.join(S.ball(sp(c, .62, 62, -14), .14), S.ball(sp(c, .6, 72, -2), .11), S.ball(sp(c, .62, 58, -26), .09), k=.0)
    S.sculpt(S.cut(whole, chip, k=.005), (-.6, -.6, 0), (.6, .6, 1.15), "vivory:gloss", 900, 80, tone=lambda p: "vsteel:carved" if chip(p[None].astype("f"))[0] < .012 else None)
    with onto(c, 0, 4, 6):
        cap = lambda a0, a1, m, lift, n=30, k=3: lathe([((r+lift)*sin(rad(a0+(a1-a0)*i/k)), (r+lift)*cos(rad(a0+(a1-a0)*i/k))) for i in range(k+1)], m, n=n, angle=80)
        cap(0, 37, "vfelt:gloss", .004), cap(0, 34, "vlime:gloss", .008), cap(0, 15.5, "vink:gloss", .014, 20)
        for i in range(22):
            a = rad(360*i/22)
            q0, q1 = rad(17), rad(27+5*(i % 2))
            W([((r+.008)*sin(q)*cos(a), (r+.008)*sin(q)*sin(a), (r+.008)*cos(q)) for q in (q0, (q0+q1)/2, q1)], [.012, .012, .004], "vgreen:gloss" if i % 2 else "vfelt:gloss", 3)
    for az, el, s in ((-8, 20, .05), (12, -3, .026)):
        with onto(c, r+.012, az, el):
            P([(s*1.2*cos(rad(t)), s*sin(rad(t))) for t in range(0, 360, 30)], .012, "vwhite:gloss", b=0)


def chimes():
    st, br = "vsteelD:rust", "vbrassD:bare"
    lathe([(0, 0), (.24, 0), (.26, .03), (.24, .09), (.2, .11), (.08, .13), (0, .13)], st, (-.42, 0, 0), n=18)
    for i in range(5):
        ico((-.42+.13*cos(i*1.4), .13*sin(i*1.4), .12), (.07, .07, .04), "vmoss:moss", 1, .35, 2, flat=True, seed=i)
    W([(-.42, 0, .1), (-.43, 0, .8), (-.4, 0, 1.46)], .04, br, 8), ball((-.4, 0, 1.5), .07, br, n=10)
    W(curve([(-.4, 0, 1.5), (-.15, 0, 1.6), (.12, 0, 1.64)], 3), .032, br, 7), T((.14, 0, 1.59), .045, .015, br, UP, 10, 4)
    cx = .14
    lathe([(.4, 1.36), (.42, 1.34), (.44, 1.36), (.44, 1.44), (.41, 1.47), (.28, 1.5), (.26, 1.48), (.12, 1.51), (0, 1.52)], st, (cx, 0, 0), n=26), lathe([(0, 1.36), (.42, 1.36)], st, (cx, 0, 0), n=20)
    for i, (a, l) in enumerate(((-150, .2), (-112, .42), (-68, .2), (-30, .42), (50, .22), (130, .3))):
        x, y = cx+.33*cos(rad(a)), .33*sin(rad(a))
        W([(x, y, 1.38), (x, y, 1.36-l)], .008, "viron", 3, caps=False)
        z = 1.36-l
        with at((x, y, z), (0, 0, 0 if y < .1 else 180)):
            T((0, 0, .0), .025, .008, "viron", (0, 90, 0), 6, 3)
            n = 14
            spun([(.0, -.02), (.06, -.035), (.1, -.09), (.112, -.16), (.13, -.25), (.15, -.32)][::-1], "vghost:bare", lambda q, j, r, zz: (r*(1+(.1*sin(rad(q*5)) if j < 2 else 0)), zz-(.022*sin(rad(q*5)) if j == 0 else 0)), 20, angle=80)
            lathe([(.13, -.29), (.05, -.1), (0, -.08)], "viron:satin", n=8, inside=True)
            fr = lambda zz: float(np.interp(-zz, [.02, .035, .09, .16, .25, .32], [.0, .06, .1, .112, .13, .15]))
            for s in (-1, 1):
                wrap([(s*20+8*cos(rad(t)), -.12+.022*sin(rad(t))) for t in range(0, 360, 60)], fr, "vink", .008, rings=1)
            mw, mh, grin = ((9, .04, 0), (17, .035, 1), (8, .025, 0), (15, .04, 1), (12, .03, 0), (16, .03, 1))[i]
            wrap([(mw*cos(rad(t)), -.2+(mh*sin(rad(t)) if not grin or sin(rad(t)) < 0 else 0)) for t in range(0, 360, 36)], fr, "vink", .008, rings=1)


def wisp():
    lathe([(.36, .0), (.42, .05), (.44, .12), (.44, .8), (.4, .92), (.34, .98), (.34, 1.02)], "glass", n=24, angle=80)
    lathe([(0, .015), (.34, .015), (.4, .06), (.41, .1), (0, .09)], "vjade:gloss", n=20)
    st = "vsteelD:rust"
    lathe([(.37, 1.0), (.39, 1.0), (.4, 1.03), (.38, 1.06), (.4, 1.09), (.38, 1.12), (.4, 1.15), (.4, 1.22), (.36, 1.27), (.3, 1.26), (0, 1.28)], st, n=26)
    for x, y in [(0, 0)]+[(.17*cos(rad(60*i)), .17*sin(rad(60*i))) for i in range(6)]:
        P(disc(.032, 8), .008, "vink", (x, y, 1.272), b=0)
    q = curve([(.1, .02, .96), (.17, 0, .82), (.12, -.03, .68), (-.06, -.05, .58), (-.17, -.03, .44), (-.1, 0, .28), (.06, .0, .24), (.12, .0, .34), (.04, 0, .4), (-.02, 0, .35)], 3)
    n = len(q)
    W(q, [.02+.06*sin(pi*min(1, i/n*1.05))**.8 for i in range(n)], "g_mint", 7)
    for x, y, z in ((-.2, -.1, .72), (.24, -.05, .55), (-.24, .05, .6), (.2, .1, .38), (.03, -.15, .8), (-.05, .1, .7)):
        ball((x, y, z), .018, "g_mint", n=6)
    rnd.seed(2)
    for a0, z0, l in ((-20, 1.08, 5), (-160, .96, 4), (60, .98, 4), (-120, .1, 4), (-40, .08, 3)):
        for k in range(l):
            a, z = a0+u(-14, 14), z0+(-.07*k if z0 > .5 else .05*k)
            r = .4 if z > .99 else .41
            with at((r*cos(rad(a)), r*sin(rad(a)), z), (0, 0, a)):
                ico((0, 0, 0), (.05, .085, .06), "vmoss:moss" if k % 2 else "vfelt:moss", 1, .3, 2, seed=k+int(z0*30))
    for a in (-30, -14, 10, 40):
        ico((.3*cos(rad(a)), .3*sin(rad(a)), 1.27), (.09, .08, .045), "vmoss:moss", 1, .4, 2, flat=True, seed=a+40)


def angel():
    st = "vstone:carved"
    S.sculpt(S.boulder((0, 0, .1), (1.9, 1.4, .24), 9, .05, .7), (-1.1, -.9, 0), (1.1, .9, .3), st, 130, 60)
    robe = S.join(S.ball((.05, .1, .5), (.52, .48, .5)), S.path([(-.3, -.25, .42), (-.42, -.45, .3)], [.26, .2], .1), S.path([(.25, -.25, .42), (.35, -.5, .3)], [.27, .22], .1), S.ball((0, .35, .32), (.55, .35, .22)), S.ball((0, .02, 1.0), (.34, .28, .36)), k=.14)
    folds = lambda p: robe(p)+.022*np.sin(np.arctan2(p[:, 1]-.1, p[:, 0])*11+p[:, 2]*3)*(p[:, 2] < .85)
    arms = S.join(S.path([(-.3, 0, 1.15), (-.46, -.22, .88), (-.12, -.46, .98)], [.14, .15, .1], .05), S.path([(.3, 0, 1.15), (.48, -.2, .84), (.16, -.5, .9)], [.14, .15, .1], .05), S.ball((.06, -.54, .92), (.12, .08, .08)), S.path([(-.1, -.48, 1.0), (.03, -.54, 1.06)], [.08, .035], .04), k=.05)
    turn = (6, 0, 6)
    hd = S.join(S.ball((0, -.06, 1.66), (.33, .32, .33)), S.ball((0, -.2, 1.55), (.27, .2, .19)), S.ball((0, -.41, 1.6), (.04, .045, .035)), k=.06)
    hd = S.tilted(S.join(hd, S.rod((0, 0, 1.2), (0, 0, 1.45), .13), k=.04), (0, 0, 1.4), turn)
    hair0 = S.join(S.ball((0, .1, 1.76), (.4, .36, .33)), S.path([(-.34, -.1, 1.8), (-.4, -.06, 1.6), (-.36, -.04, 1.4)], [.1, .12, .11], .05), S.path([(.34, -.1, 1.8), (.4, -.06, 1.6), (.36, -.04, 1.4)], [.1, .12, .11], .05), S.path([(-.3, -.18, 1.9), (-.02, -.26, 2.0), (.3, -.18, 1.9)], [.09, .1, .09], .05), k=.05)
    hair = S.tilted(lambda p: hair0(p)+.018*np.sin(p[:, 0]*18+p[:, 2]*14), (0, 0, 1.4), turn)
    S.sculpt(S.both(S.join(S.join(folds, arms, hd, k=.02), hair, k=.008), lambda p: .16-p[:, 2], .01), (-.85, -.8, .15), (.85, .8, 2.2), "vconc:slate", 1500, 130)
    for s in (-1, 1):                                                                # wings: a thick arm on top, long round feathers hanging from it
        with at((s*.1, .34, 1.0), (0, 0, -s*24)):
            arm = [(0, 0), (.3, .38), (.62, .52), (.86, .36)]
            at_ = lambda t: (float(np.interp(t, (0, .36, .72, 1), [p[0] for p in arm])), float(np.interp(t, (0, .36, .72, 1), [p[1] for p in arm])))
            for y, n, l0, l1, w in ((.0, 7, .55, .95, .1), (-.07, 5, .34, .5, .1)):
                for i in range(n):
                    t = .12+.88*i/(n-1)
                    x, z = at_(t)
                    l, a = l0+(l1-l0)*sin(pi*min(1, .25+t*.5)), rad(-90+26*t-6)
                    c_, s_ = cos(a), sin(a)
                    pts = [(s*(x+l*q*c_-w*e*s_), z+l*q*s_+w*e*c_) for q, e in ((-.05, .8), (.7, 1), (.93, .7), (1, 0), (.93, -.7), (.7, -1), (-.05, -.8))]
                    F(pts if s < 0 else pts[::-1], .07, "vconc:slate", (0, y+.05+.012*(i % 2), 0), 0)
            W([(s*x, -.05, z) for x, z in curve([(p[0], p[1], 0) for p in arm], 2) and [(q[0], q[1]) for q in curve([(p[0], p[1], 0) for p in arm], 2)]], [.1, .11, .12, .12, .11, .1, .07], "vconc:slate", 7)
            for x, z, r in ((.36, .5, .12), (.7, .58, .1), (.85, .4, .08)):
                ico((s*x, -.06, z), (r, .1, r*.6), "vmoss:moss", 1, .3, 2, seed=int(x*20))
    with at((0, 0, 1.4), turn):
        for i in range(10):                                                          # a wreath
            a = rad(36*i)
            ico((.4*cos(a), .06+.38*sin(a), .47+.05*sin(a)), (.09, .09, .06), "vivory:stone" if i % 2 else "vmoss:moss", 1, .15, 2, seed=i)
    face = lambda x, z: S.touch(S.join(hd, hair, k=.008), (x, -3, z), (0, 1, 0), 6) or (x, -.45, z)
    for s in (-1, 1):                                                                # eyes shut, lips pursed
        W([(q[0], q[1]-.006, q[2]) for q in (face(-.03+s*(.12+.07*cos(rad(t))), 1.63-.045*sin(rad(t))) for t in range(0, 181, 45))], .017, "vink:stone", 4)
    q = face(-.03, 1.475)
    F([(x*.05, z*.04) for x, z in disc(1, 8)], .02, "vink:stone", (q[0], q[1]+.006, q[2]), 0)
    with at((.2, -.55, .94), (58, 0, 24)):                                           # overtime
        W([(-.02, -.17, -.12), (0, -.1, .02), (0, .1, .02), (.02, .17, -.12)], .06, "vcone:leather", section=[(-1, -.2), (1, -.2), (1, .2), (-1, .2)], angle=30)
        lathe([(.12, .02), (.13, .05), (.12, .08), (.105, .08), (.1, .07), (0, .07)], [GOLD]*4+["vwhite:gloss"], n=16)
        for a, l in ((90, .07), (200, .05)):
            P(limb((0, 0), (l*cos(rad(a)), l*sin(rad(a))), .009, .006, 1), .008, "vink", (0, 0, .07), b=0)
    for x, y, r in ((-.8, -.4, .13), (.75, -.45, .1), (-.6, -.6, .1), (.8, .3, .12)):
        ico((x, y, .2), (r, r, r*.5), "vmoss:moss", 1, .4, 2, flat=True, seed=int(r*99))


def skull():
    c = (0, 0, .62)
    f = S.join(S.ball((0, .06, .7), (.6, .62, .5)), S.block((0, -.18, .32), (.7, .62, .6), .2), S.ball((.36, -.3, .5), (.17, .16, .12)), S.ball((-.36, -.3, .5), (.17, .16, .12)), k=.12)
    eyes = [S.both(S.ball((s*.23, -.56, .69), (.15, .22, .16)), S.ball((s*.23, -.56, .82), (.3, .4, .24)), .01) for s in (-1, 1)]
    eyes = [S.cut(S.ball((s*.23, -.56, .7), (.155, .22, .155)), S.ball((s*.23, -.6, .57), (.12, .4, .075)), k=.02) for s in (-1, 1)]
    nose = S.join(S.ball((-.035, -.62, .5), (.035, .14, .05), (0, -20, 0)), S.ball((.035, -.62, .5), (.035, .14, .05), (0, 20, 0)), k=.02)
    mouth = S.cut(S.ball((0, -.5, .33), (.29, .24, .17)), S.block((0, -.5, .47), (.8, .8, .18), .01), k=.01)
    teeth = [S.block((x, -.45, .36), (.115, .1, .1), .025) for x in (-.13, 0, .13)]+[S.block((x, -.42, .19), (.12, .1, .08), .025) for x in (-.07, .07)]
    hollow = S.join(*eyes, nose, mouth, k=0)
    g = S.join(S.cut(f, hollow, k=.02), *teeth, k=.005)
    base = S.both(g, lambda p: .01-p[:, 2], .04)
    S.sculpt(base, (-.7, -.75, 0), (.7, .8, 1.25), "vwhite:ceramic", 1500, 130, lines=(lambda p: f(p)+.045,), tone=lambda p: "vdark:ceramic" if hollow(p[None].astype("f"))[0] < .004 and f(p[None].astype("f"))[0] < -.045 and min(t(p[None].astype("f"))[0] for t in teeth) > .012 else None)
    lathe([(.36, 1.12), (.38, 1.16), (.36, 1.21), (.3, 1.21)], "vwhite:ceramic", (0, .06, 0), n=22), T((0, .06, 1.165), .378, .014, "vblue:gloss", n=22, k=4)
    lathe([(.29, 1.16), (.3, 1.3), (.28, 1.33), (0, 1.34)], "vtan:soil", (0, .06, 0), n=18)
    b_ = "vblue:gloss"
    def on_(x, z, side=0):
        if side:
            p = S.touch(f, (side*3, x, z), (-side, 0, 0), 6)
            return p, (90, 0, side*90)
        return S.touch(f, (x, -3, z), (0, 1, 0), 6), (90, 0, 0)
    def flower(x, z, r, side=0):
        p, rot = on_(x, z, side)
        if not p:
            return
        e = .03                                                                      # lean with the surface
        q = np.array([p], "f")
        nrm = np.array([f(q+np.eye(3, dtype="f")[i]*e)[0]-f(q-np.eye(3, dtype="f")[i]*e)[0] for i in range(3)])
        el, az = degrees(math.asin(nrm[2]/np.linalg.norm(nrm))), degrees(math.atan2(nrm[0], -nrm[1]))
        with at(p, (90-el, 0, az)):
            for k in range(5):
                a = rad(72*k+90)
                P([(r*cos(a)+r*.7*cos(rad(t))*cos(a)-r*.55*sin(rad(t))*sin(a), r*sin(a)+r*.7*cos(rad(t))*sin(a)+r*.55*sin(rad(t))*cos(a)) for t in range(0, 360, 60)], .02, b_, (0, 0, -.01), b=0)
            P([(r*.4*cos(rad(t)), r*.4*sin(rad(t))) for t in range(0, 360, 72)], .026, "vyellow:gloss", (0, 0, -.01), b=0)
    def sprig(x, z, d, side=0):
        for k in range(3):
            for s in ((-1, 1) if k < 2 else (0,)):
                x_, z_ = x+d[0]*k*.07-d[1]*s*.04, z+d[1]*k*.07+d[0]*s*.04
                p, rot = on_(x_, z_, side)
                if not p:
                    continue
                a = degrees(math.atan2(d[1], d[0]))+s*38
                with at(p, rot):
                    P([(.05, 0), (.015, .02), (-.03, .012), (-.045, 0), (-.03, -.012), (.015, -.02)], .022, b_, (0, 0, -.012), (0, 0, a), b=0)
    flower(0, .98, .085), sprig(.17, .97, (.8, -.3)), sprig(-.17, .97, (-.8, -.3))
    for s in (-1, 1):
        flower(-.05, .62, .085, s), sprig(-.2, .82, (.5, .7), s), sprig(.15, .5, (.7, -.5), s), sprig(-.3, .3, (.8, -.3), s)
    flower(-.29, .14, .05), flower(.29, .14, .05)


def payslip():
    st, g = "vstone:carved", GOLDD
    top = [(.58, 0), (.58, .98), (.46, 1.02), (.42, 1.12)]
    arch = [(.36*cos(rad(a)), 1.16+.34*sin(rad(a))) for a in range(0, 181, 20)]
    right = [(.62, .06), (.62, 1.0), (.5, 1.04), (.42, 1.14)]
    out = right+[(x*1.05, z+.02) for x, z in arch]+[(-x, z) for x, z in right[::-1]]
    F(out, .3, st, (0, .17, 0), .03), B((0, .02, .06), (1.36, .46, .12), st, .03)
    e = [(x*.985, z-.005) for x, z in out[1:-1]]
    W([(x, -.115, z) for x, z in e], .034, g, section=[(-1, -.8), (1, -.8), (1, .8), (-1, .8)], angle=30), W([(x, .15, z) for x, z in e], .024, g, 4)
    y, d = -.128, "vdark2:stone"
    for i, z in enumerate((1.12, 1.0, .88, .76, .64)):
        F(rect(.52, .032, -.2, z), .008, d, (0, y, 0), 0), F(rect(.24, .032, .34, z), .008, d, (0, y, 0), 0)
    F(rect(.022, .68, .15, .84), .008, d, (0, y, 0), 0), F([(-.08, 1.32), (.08, 1.32), (.08, 1.35), (-.08, 1.35)], .008, d, (0, y, 0), 0)
    with at((.0, y, 1.3)):
        T((0, 0, 0), .09, .014, g, UP, 14, 4)
    F(rect(.24, .032, -.34, .5), .008, d, (0, y, 0), 0)
    F([(-.06, .47), (.08, .44), (.26, .46), (.4, .45), (.43, .5), (.36, .55), (.2, .54), (.08, .56), (-.04, .54)], .012, "vrock:crag", (0, y, 0), 0)   # better not to know
    for k in range(5):
        strokes([(-.0+.08*k, .465), (.05+.08*k, .53)], .006, d, .006, y=y-.01)
    for line in ([(-.3, .3), (-.1, .24), (0, .12)], [(.5, .82), (.4, .72), (.44, .6)]):
        strokes(line, .008, d, .006, y=y)
    vine = curve([(.6, -.2, .08), (.56, -.17, .3), (.66, -.16, .55), (.6, -.17, .8), (.68, -.12, 1.02), (.52, -.15, 1.14), (.4, -.16, 1.3)], 4)
    W(vine, [.026-.0006*i for i in range(len(vine))], "vbrown:wood", 5)
    iv = [(0, -.4), (.35, -.55), (.45, -.15), (1, 0), (.5, .3), (.35, .65), (0, .45), (0, .0)]
    iv = [(-.25, 0), (-.45, .35), (.0, .4), (.15, .8), (.45, .35), (1, 0), (.45, -.35), (.15, -.8), (0, -.4), (-.45, -.35)][::-1]
    for i in range(1, len(vine)-1, 2):
        p, s = vine[i], (-1)**(i//2)
        r = .13-.0018*i
        with at((p[0]+s*.07, p[1]-.03-.01*(i % 3), p[2]+.02), (90, 0, 0)), at(rot=(0, -10*s, 35+(0 if s > 0 else 110)+u(-15, 15))):
            P([(x*r, y_*r) for x, y_ in iv], .016, "vlime:leaf" if i % 4 == 1 else "vgreen:leaf", b=0)
    for x, y_, r in ((-.6, -.18, .11), (-.45, -.24, .08), (.5, -.24, .09), (-.65, .15, .1)):
        ico((x, y_, .12), (r, r*.8, r*.7), "vmoss:moss", 1, .4, 2, flat=True, seed=int(r*99))
    for x in (-.62, -.5, .3, .42):
        for i in range(3):
            with at((x, -.27, .02), (0, -25+25*i, 0)):
                lathe([(.018, 0), (0, .16)], "vgreen:leaf", n=3)


if __name__ == "__main__":
    models({"GraveyardRoll": eyeball, "GraveyardLoud": chimes, "GraveyardGlow": wisp, "GraveyardHeavy": angel, "GraveyardFragile": skull, "GraveyardTreasure": payslip})
