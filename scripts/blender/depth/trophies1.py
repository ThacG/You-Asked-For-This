"""Trophies of the first monsters, after Concept_Depth_Models3.png and 5.png. Each stands on the same brass base. Front -Y."""
from depthkit import *  # noqa: F403

H = .24


def dinosaur():
    plinth()
    B((0, 0, H+.03), (.3, .26, .07), STEELD, .02), B((0, 0, H+.24), (.17, .15, .42), "vsteel:bare", .025)
    C((0, 0, H+.46), .12, .22, STEELD, UP, .02, 12), C((0, 0, H+.46), .05, .28, "vsteel:bare", UP, .012, 8)
    def f(a, t):
        q = 2*t-1
        r = max(.0, 1-abs(q)**7)**.5
        z = H+.72+.15*t-.19*q*q
        s, c = sin(rad(a)), cos(rad(a))
        return (q*.55-.04*s*q, .25*r*(1 if c > 0 else -1)*abs(c)**.8, z+(.2 if s > 0 else .14)*r*s)
    scales(f, 12, 22, ["xscale:satin", "xscaleD:satin", "xscaleL:satin"], lambda i, r: 1 if r % 2 else (2 if (i*5+r*3) % 7 == 0 else 0))
    W([f(-28, t) for t in (.04, .2, .4, .6, .8, .96)], .016, "xplate:cloth", 4), W([f(208, t) for t in (.04, .2, .4, .6, .8, .96)], .016, "xplate:cloth", 4)


def zombie():
    plinth()
    k, l, d = "xknit:cloth", "xknitL:cloth", "xtentD:cloth"
    with at((0, 0, H-.06), (0, -5, 0)):
        pleats([(.42, .06), (.5, .02), (.55, .1), (.53, .2), (.45, .23)], [k, d], lambda a, i, r, z: (r, z+.02*sin(rad(a*2))), 24)      # the cuff
        spun([(.46, .17), (.48, .3), (.47, .42), (.43, .55), (.34, .68), (.2, .77), (.1, .8)], [k, l, k, l, k, k], None, 18)
        rf = lambda z: float(np.interp(z, [.22, .3, .42, .55], [.49, .5, .49, .45]))+.012
        rows = []
        for j, z in enumerate((.25, .44)):
            row = []
            for i in range(9):
                a = rad(-54+13.5*i)
                q = z+.05*(i-4)/4+.012*sin(i*2.3+j*2)
                row.append((rf(q)*sin(a), -rf(q)*cos(a), q))
            rows.append(row)
        sheet(rows, PAPER, .02)
        with at((.12, -.5, .36), (-6, 0, 14)):
            seal(0, 0, 0, .085)
        lathe([(.13, .76), (.13, .84), (.11, .86), (.11, .9), (.09, .93)], [BRASS, BRASSD, BRASS, BRASSD], n=12)
    with at((-.08, 0, H+.79)):
        lathe([(.08, .04), (.1, .1), (.19, .2), (.215, .32), (.17, .45), (.08, .52), (0, .53)], "g_warm", n=12)


def ghost():
    plinth()
    prof = [(.5, 0), (.46, .16), (.39, .42), (.33, .66), (.29, .84), (.22, .99), (.11, 1.07), (0, 1.09)]
    def fold(a, i, r, z):
        k = max(0, 1-z/.95)
        return r*(1+.16*k*sin(rad(a*7+20))), z+.06*k*sin(rad(a*3+50))+(.05*sin(rad(a*7+20)) if i == 0 else 0)
    with at((0, 0, H+.04)):
        spun(prof, "xlinen:cloth", fold, 28)
        spun([(r*.97, z) for r, z in prof[:3]][::-1], "xgauzeD:cloth", lambda a, i, r, z: fold(a, 2-i, r, z), 28)
        rf = lambda z: np.interp(z, [q[1] for q in prof], [q[0] for q in prof])
        for s in (-1, 1):
            wrap([(s*19+9.5*cos(2*pi*i/10), .76+.085*sin(2*pi*i/10)) for i in range(10)], lambda z: rf(z)*1.03, "vink", .01, rings=1)
    with at((.36, -.37, .84), (0, -8, 38)):                           # the delivery slip on his sleeve
        W([(-.03, .1, .1), (0, .02, .06), (.0, .0, .01)], .012, "vrope:canvas", 4)
        F([(-.1, -.02), (-.06, .04), (.06, .04), (.1, -.02), (.1, -.32), (-.1, -.32)], .02, "xyel:paper", (0, .01, 0), .004)
        pr(disc(.02, 6), "vink", 0, 0, -.013), lines(0, -.1, .13, 4, .055, "xwoodD", -.0135, .006)


def dove(c, s):
    with at(c, (0, 0, 0), s):
        form = S.join(S.ball((-.05, 0, .3), (.3, .2, .2), (0, 24, 0)), S.rod((.12, 0, .42), (.19, 0, .66), .13, .09), S.ball((.2, 0, .7), (.115, .1, .1)), S.rod((-.25, 0, .2), (-.6, 0, .04), .09, .03), k=.09)
        tone = lambda p: "xdoveD:satin" if p[2]-.3*(p[0]) > .58 else "xdoveN:satin" if p[2]-.3*p[0] > .44 and p[0] > .0 else "xdoveV:satin" if p[2]-.3*p[0] > .34 and p[0] > .1 else None
        S.sculpt(form, (-.7, -.3, 0), (.4, .3, .85), "xdove:satin", 260, 44, tone=tone)
        for q in (-1, 1):
            S.sculpt(S.join(S.ball((-.08, q*.17, .32), (.22, .05, .13), (0, 24, 0)), S.rod((-.16, q*.17, .28), (-.5, q*.1, .12), .07, .02), k=.05), (-.6, q*.17-.1, .0), (.2, q*.17+.1, .5), "xdoveD:satin", 54, 26)
            C((.0+.06*q, q*.07, .06), .02, .16, BILLC, n=5)
            B((.05+.06*q, q*.08, .0), (.16, .09, .03), BILLC, .01)
            ball((.25, q*.083, .72), .03, "xsun:gloss", n=6), ball((.265, q*.1, .722), .016, "vink:gloss", n=5)
        with at((.3, 0, .69), (0, 100, 0)):
            lathe([(.045, 0), (.03, .06), (0, .13)], "xgauzeD:satin", n=6)


BILLC = "xbeak:satin"


def statue():
    plinth()
    with at((.06, 0, H)):
        S.sculpt(S.rough(S.block((0, 0, .36), (.88, .22, .7), .05), .012, .2), (-.5, -.16, -.02), (.5, .16, .76), "xstoneA:stone", 120, 30)
        lines(.02, .54, .56, 4, .11, "xstoneB:stone", -.122, .016)
        for x, z, r in ((-.3, .1, .07), (.34, .62, .08), (.3, .08, .05)):
            pr([(r*(1+.3*sin(i*2.3))*cos(2*pi*i/8), r*(1+.3*cos(i*1.7))*sin(2*pi*i/8)) for i in range(8)], "xleafD", x, z, -.1215)
    fingers = [S.path([(-.48, .02, H+.14+.15*i), (-.46, -.17, H+.15+.15*i), (-.27, -.18, H+.16+.15*i)], [.075, .08, .068], k=.03) for i in range(4)]
    palm = S.join(S.ball((-.47, .03, H+.36), (.09, .16, .32)), S.rod((-.47, .05, H+.2), (-.28, .05, H+.02), .13, .14), k=.1)
    S.sculpt(S.join(palm, *fingers, k=.025), (-.575, -.3, H-.03), (-.1, .3, 1.0), "xstoneB:stone", 280, 44)
    dove((.06, 0, H+.68), .78)


def dome(r, z0, z1, n=14):
    """A glass bell."""
    h = z1-z0
    lathe([(r, z0), (r, z1-r*.85), (r*.92, z1-r*.5), (r*.7, z1-r*.18), (r*.36, z1-r*.02), (0, z1)], "glass", n=n)


def clown():
    plinth()
    lathe([(.43, H-.0), (.43, H+.03), (.38, H+.05), (0, H+.05)], BRASS, n=14)
    pad = lambda a, i, r, z: (r*(1+.05*abs(sin(rad(a*2.5)))), z)
    spun([(.2, H+.05), (.33, H+.08), (.36, H+.16), (.3, H+.23), (.14, H+.24), (0, H+.22)], "xcushion:velvet", pad, 14)
    T((0, 0, H+.155), .368, .018, "xtassel:cloth", n=12, k=3)
    for a in (40, 140, 220, 320):
        with at((.37*sin(rad(a)), -.37*cos(rad(a)), H+.15)):
            lathe([(.012, .0), (.025, -.03), (.035, -.1), (0, -.1)][::-1], "xtassel:cloth", n=4)
    ball((0, 0, H+.44), .235, "xred:gloss", n=12)
    dome(.42, H+.04, H+.98, 12)
    lathe([(.1, H+.96), (.1, H+.99), (.05, H+1.01), (.04, H+1.04)], BRASSD, n=10), ball((0, 0, H+1.12), .09, BRASS, n=8)
    chain([(.37, -.14, .14), (.44, -.19, .1), (.48, -.24, .06), (.48, -.3, .05)], .022, BRASSD, n=5, k=3)
    with at((.45, -.36, .065), (0, 0, 20)):                           # break glass only in an emergency
        C((0, 0, 0), .05, .2, "xred:chipped", (0, 90, 0), .012, 9), W([(0, .0, 0), (0, .15, -.0)], .02, WOOD, 5)


def spider():
    plinth()
    z = 1.16
    lathe([(.05, H), (.045, z+.2)], BRASSD, n=7)
    T((0, 0, z), .37, .024, BRASS, n=12, k=4)
    for a in (45, 135, 225, 315):
        c, s = cos(rad(a)), sin(rad(a))
        W([(.37*c, .37*s, z), (.25*c, .25*s, z+.15), (0, 0, z+.19)], .02, BRASS, 4, caps=False)
    ball((0, 0, z+.2), .06, BRASS, n=7), T((0, 0, z+.33), .08, .026, BRASS, UP, 9, 4)
    sets = [("xknit:cloth", "xknitL:cloth", "xtentD:cloth"), ("xsun:cloth", "xknitL:cloth", "xgum:cloth"), ("xknit:cloth", "xgum:cloth", "xknit:cloth"), ("xcarrot:cloth", "xknitL:cloth", "xknitL:cloth")]
    for i in range(8):                                                # eight socks, one for every leg
        m, l, toe = sets[i % 4]
        with at(rot=(0, 0, 45*i+22)), at((0, -.37, z)), at(rot=(0, 0, 62)):
            box((0, 0, -.05), (.05, .06, .11), BRASSD, 0)
            tube([(0, 0, -.09), (0, 0, -.17), (0, 0, -.26), (0, 0, -.35), (0, -.06, -.46), (0, -.17, -.5), (0, -.24, -.51)], [.09, .082, .076, .082, .102, .09, .042], [m, l, m, l, m, toe], 5)


def shark():
    plinth()
    arch = [(.32, 0, H-.02), (.325, 0, .7)]+[(x, 0, z) for x, z in arcpts(.33, 0, 180, 10, (0, 1.13))]+[(-.325, 0, .7), (-.32, 0, H-.02)]
    W(arch, .13, "xnoodle:rubber", 10, caps=False)
    for s in (-1, 1):
        W([(s*.25, -.12, 1.3), (s*.17, -.15, 1.0)], .01, "vrope:canvas", 4)
    with at((0, -.15, .8), (-4, 0, 0)):
        F(torn(.5, .46, .008, 3), .025, PAPER, (0, .0, 0), .005)
        y = -.0285
        fin = [(-.14, -.03), (-.06, .08), (.04, .15), (.1, .16), (.07, .08), (.1, -.03)]
        pr(fin, "xsafeD", 0, .01, y)
        for z in (-.09, -.155):
            scrib([(-.19+.38*i/12, z+.016*sin(i*pi/2)) for i in range(13)], .011, "xnoodle", y)


def robot():
    plinth()
    top = lambda y: .42+(y+.3)*.3
    slab([(-.36, H-.01), (.36, H-.01), (.36, H+.36), (-.36, H+.14)], .8, "vsteel:bare", b=.03)
    for x in (-.33, .33):
        nut(x, H+.07, -.361, .03, STEELD)
    for s in (-1, 1):
        with at(rot=(0, 0, 90*s)):
            nut(-.28*s, H+.07, -.401, .03, STEELD), nut(.28*s, H+.07, -.401, .03, STEELD), nut(.28*s, H+.26, -.401, .03, STEELD)
    with at((0, 0, H+.25), (17, 0, 0)):
        B((0, 0, .02), (.36, .48, .05), STEELD, .012)
        with at((0, .0, .04), (5, 0, 0)):                            # the lever, thrown over
            slab([(-.22, .0), (.12, .0), (.12, .5), (-.02, .5), (-.05, .17), (-.22, .13)], .24, "xred:gloss", b=.025, seg=2)
    with at((0, .03, H+.12)):
        lathe([(.33, .1), (.33, .62), (.3, .8), (.22, .93), (.11, .99), (0, 1.0)], "glass", n=14)
        T((0, 0, .18), .335, .018, BRASS, (17, 0, 0), 16, 4)


def slime():
    plinth()
    z = H
    lathe([(.3, z+.02), (.36, z+.07), (.36, z+.54), (0, z+.56)], "xslime:gloss", n=16)
    lathe([(.33, z), (.395, z+.06), (.395, z+.66), (.34, z+.76), (.33, z+.84)], "glass", n=16)
    lid = [(.37, z+.82), (.385, z+.85), (.385, z+.96), (.36, z+.99), (0, z+.99)]
    spun(lid, [BRASSD, BRASS, BRASS, BRASSD], lambda a, i, r, q: (r*(1+(.02 if int(a/15) % 2 and i in (1, 2) else 0)), q), 24)
    blob = S.join(S.path([(.1, -.34, z+.79), (.24, -.33, z+.8), (.37, -.14, z+.79), (.37, .02, z+.79)], [.05, .07, .07, .04], k=.05),
                  S.path([(.2, -.35, z+.78), (.21, -.38, z+.6), (.21, -.395, z+.5)], [.05, .035, .05], k=.03), S.path([(.36, -.16, z+.78), (.375, -.17, z+.5), (.38, -.17, z+.3)], [.06, .035, .055], k=.03),
                  S.path([(.3, -.27, z+.78), (.31, -.28, z+.68)], [.05, .045], k=.03), k=.04)
    S.sculpt(blob, (0, -.5, z+.2), (.5, .12, z+.92), "xslime:gloss", 330, 52)
    for x, q, r in ((-.2, .2, .03), (-.12, .34, .02), (.06, .14, .025), (-.24, .42, .02)):
        with at((x, -math.sqrt(.36**2-x*x)-.002, z+q), (0, 0, degrees(math.asin(x/.36)))):
            pr(disc(r, 8), "xalien:gloss", 0, 0, 0)


def skeleton():
    plinth()
    a, b_ = (-.2, 0, H+.22), (.22, 0, H+1.0)
    d = (Vector(b_)-Vector(a)).normalized()
    q = Vector((d.z, 0, -d.x))
    f = S.join(S.rod(a, b_, .135, .125), *[S.ball(tuple(Vector(p)+q*.135*s+d*e), .165) for p, e in ((a, -.04), (b_, .04)) for s in (-1, 1)], k=.1)
    S.sculpt(f, (-.6, -.3, H-.02), (.6, .3, 1.6), "xbone:bone", 380, 46)
    c = Vector(a).lerp(Vector(b_), .62)
    with at((c.x, -.145, c.z), (0, 6, 0)):                            # party glasses with a nose
        for s in (-1, 1):
            T((s*.19, 0, 0), .135, .022, "vink:gloss", UP, 12, 4)
            W([(s*.3, 0, .03), (s*.33, .1, .04), (s*.3, .24, .03)], .018, "vink:gloss", 4)
            for i in range(5):
                with at((s*(.08+.055*i), -.01, .155+.025*sin(pi*i/4)), (0, s*(10+i*12), 0)):
                    lathe([(.045, -.03), (.03, .04), (0, .11)], "xfurD:fur", n=4)
        W([(-.06, -.01, .0), (0, -.02, .03), (.06, -.01, .0)], .02, "vink:gloss", 4)
        ball((0, -.1, -.11), .115, "xred:gloss", n=10)


def vampire():
    plinth()
    with at((0, .02, H+.64), (-4, 0, 0)):
        F(torn(.96, 1.3, .012, 6), .05, PAPER, (0, .03, 0), .008)
        y = -.0235
        with at((0, 0, .32)):
            pr(arcpts(.15, 0, 180, 9), "xduck", 0, 0, y)
            for k in range(7):
                a = 6+28*k
                with at((.25*cos(rad(a)), 0, .25*sin(rad(a)))):
                    pr(limb((-.045, 0), (.045, 0), .017, .017, 2), "xduck", 0, 0, y, 1, a)
        lines(0, .17, .72, 4, .095, "xwoodD", y, .009)
        sign_(-.14, -.33, .5, y, r=.012)
        seal(.27, -.4, y, .135)


def alien():
    plinth()
    with at((0, .02, H+.58), (-3, 0, 0)):
        r = .59
        o = arcpts(r, -30, 288, 26)
        F(o, .05, "vwhite:gloss", (0, .03, 0), .008)
        cutp = lambda q: [(x, z) for x, z in arcpts(q, -28, 286, 26)]
        y = -.0235
        pr(cutp(.53), "xspace:gloss", 0, 0, y)
        for x, z, s in ((-.36, .2, .05), (-.3, -.2, .04), (.34, .24, .06), (.15, .42, .035), (-.15, .42, .03), (-.02, -.44, .04)):
            pr(star(4, 1, .28), "xknitL", x, z, y-.004, s)
        pr(disc(.24, 18), "xplanet:gloss", .03, -.1, y-.004)
        pr([(.13*cos(2*pi*i/8)*(1+.3*sin(i*3)), .07*sin(2*pi*i/8)) for i in range(8)], "xnoodle", .1, -.18, y-.008)
        m = "xalien:gloss"
        pr([(-.09, -.12), (.09, -.12), (.07, .06), (-.07, .06)], m, -.02, .0, y-.01)
        ball((-.02, y-.0, .17), (.15, .05, .125), m, n=10)
        for s in (-1, 1):
            W([(-.02+s*.07, y, .27), (-.02+s*.12, y-.01, .37)], .012, m, 4), ball((-.02+s*.125, y-.01, .38), .028, m, n=6)
            W([(-.02+s*.06, y-.01, .02), (-.02+s*.17, y-.012, .0), (-.02+s*.24, y-.012, .12)], .022, m, 4)
            scrib([(-.02+s*.06-.028, .175), (-.02+s*.06, .2), (-.02+s*.06+.028, .175)], .008, "vink", y-.056)
        scrib([(-.06, .12), (-.02, .105), (.02, .12)], .008, "vink", y-.054)
        with at((.03, 0, -.1), (0, 14, 0)):
            oval_ = lambda a: (.42*cos(rad(a)), .115*sin(rad(a)))
            scrib([oval_(v) for v in range(0, 181, 18)], .022, "xring:gloss", y-.002), scrib([oval_(v) for v in range(180, 361, 18)], .026, "xring:gloss", y-.018)
        a, b_ = (Vector((r*cos(rad(v)), 0, r*sin(rad(v)))) for v in (-30, 288))
        d = Vector((-.62, 0, .78)).normalized()                       # the corner that comes off rolls up towards the middle
        rows = []
        for go, out, slim in ((0, .0, 0), (.06, -.05, .03), (.13, -.08, .1), (.2, -.08, .2), (.25, -.055, .32)):
            e = (b_-a)*slim
            rows.append([tuple(a+e+d*go+Vector((0, out, 0))), tuple((a+b_)/2+d*go*1.15+Vector((0, out, 0))), tuple(b_-e+d*go+Vector((0, out, 0)))])
        sheet(rows, "vwhite:gloss", .022)


def werewolf():
    plinth()
    with at((.08, .02, H+.64), (-3, 8, 0)):
        w, h = .76, 1.2
        FR(0, 0, w, h, .03, .05, "xduck:satin", .04, .008, 1)
        y = -.0235
        pr(rect(w-.08, .42, 0, .35), "xspace", y=y), pr(disc(.155, 16), "xcombL" if False else "xknitL", 0, .35, y-.004)
        for x, z, r in ((-.05, .4, .035), (.06, .32, .045), (-.03, .28, .025)):
            pr(disc(r, 7), "xgauzeD", x, z, y-.008)
        for x, z, s in ((-.26, .46, .03), (.27, .27, .03), (.26, .47, .02), (-.27, .24, .02)):
            pr(star(4, 1, .3), "xknitL", x, z, y-.004, s)
        for j in range(3):
            for i in range(5):
                pr(disc(.032, 7), "vink", -.26+.13*i, .05-.12*j, y)
            pr(rect(w-.1, .01, 0, -.01-.12*j), "xwoodD", y=y)
        lines(0, -.42, w-.14, 2, .08, "xwoodD", y, .008)
    paw_ = S.join(S.ball((-.44, .1, H+.3), (.12, .13, .3)), *[S.path([(-.47, .06, H+.12+.2*i), (-.43, -.1, H+.13+.2*i), (-.32, -.12, H+.13+.2*i)], [.09, .1, .08], k=.03) for i in range(3)], k=.03)
    S.sculpt(S.rough(paw_, .012, .05), (-.6, -.3, H-.02), (-.15, .3, 1.0), "xfurD:fur", 330, 44)
    for i in range(15):                                               # shaggy
        p = [(-.5, -.06), (-.55, .06), (-.44, -.16), (-.5, .16), (-.54, -.0)][i % 5]
        with at((p[0], p[1], H+.06+.21*(i//3 % 3)+.05*(i % 4)), (40 if p[1] < 0 else -40, -50, 0)):
            lathe([(.05, -.03), (0, .09)], "xfurD:fur", n=4)
    for i in range(3):
        with at((-.3, -.14, H+.13+.2*i), (10, 84, 0)):
            lathe([(.045, 0), (.035, .07), (0, .16)], "xclaw:bone", n=6)


def mummy():
    plinth()
    m, d = "xgauze:canvas", "xgauzeD:canvas"
    zs = [H+.02, H+.2, H+.215, H+.4, H+.415, H+.62, H+.635, H+.84]
    lathe([(.4, H)]+[(.42, z) for z in zs]+[(.4, H+.86), (.36, H+.86), (.36, H+.81), (.32, H+.81), (.32, H+.86), (.27, H+.86), (.27, H+.81), (.22, H+.81), (.22, H+.86), (.16, H+.86), (.15, H+.79), (0, H+.79)], [m, m, d, m, d, m, d, m, m, m, d, d, d, m, d, d, d, m, d, "xwoodD"], n=16)
    rows = []                                                         # the loose end falls down on the right
    for a, r, hi, lo in ((-8, .425, .85, .0), (14, .435, .85, .1), (34, .46, .8, .02), (50, .5, .66, -.08), (62, .55, .46, -.16), (70, .585, .24, -.2)):
        rows.append([(r*sin(rad(a+4*q)), -r*cos(rad(a+4*q))*.98, H+lo+(hi-lo)*q+(.03*sin(a+q*9) if a > 65 else 0)) for q in (0, .33, .67, 1)])
    sheet(rows, m, .022)
    for i in range(5):                                                # threads hang off the end
        p = Vector(rows[-1][0]).lerp(Vector(rows[-1][3]), .05+.22*i)
        W([tuple(p), (min(.59, p.x+.01), p.y+.02, max(.01, p.z-.07))], .01, d, 3, caps=False)


def witch():
    plinth()
    with at((-.06, 0, H-.02), (0, 3, 0)):
        brush = lambda a, i, r, z: (r*(1+.1*(1 if int(a/18) % 2 else -1)*(1 if i < 4 else 0)), z+(.03*sin(a*3.1) if i == 0 else 0))
        pleats([(.3, .03), (.43, .0), (.39, .16), (.3, .34), (.18, .5), (.12, .58), (.15, .7), (.06, .72)], ["xstraw:cloth", "xstrawD:cloth", "xtassel:cloth"], brush, 21)
        for z in (.52, .58):
            T((0, 0, z), .145, .022, "xtape:cloth", n=12, k=4)
        for i in range(10):                                           # single straws stand out
            a = rad(36*i+9)
            W([(.3*cos(a), .3*sin(a), .28), (.47*cos(a), .47*sin(a), .02+.02*(i % 3))], .012, "xstraw:cloth" if i % 2 else "xstrawD:cloth", 3)
        W([(0, 0, .68), (.01, 0, 1.0), (-.01, 0, 1.33)], [.055, .05, .058], WOOD, 8)
    with at((.24, -.07, 1.28), (0, 4, 0)):                            # the parking slip
        F(torn(.44, .36, .008, 3), .025, "xyel:paper", (0, .0, 0), .004)
        lines(.02, .09, .3, 4, .062, "xwoodD", -.0285, .008), nut(-.18, .13, -.026, .022, BRASS)


def pirate():
    plinth()
    f = lambda t: (.08-.1*t+.03*sin(t*5), .0)
    w = .36
    rows = []
    path = [(-.02, H+.04), (-.05, H+.16), (.02, H+.34), (.05, H+.6), (.02, H+.86), (.02, H+1.08), (-.05, H+1.18), (-.0, H+1.25), (.08, H+1.2), (.06, H+1.13), (.02, H+1.15)]
    for i, (y, z) in enumerate(path):
        rows.append([(x*(1+.03*sin(i*2.1)), y+.02*x, z+.014*sin(x*19+i)) for x in (-w, -w/3, w/3, w)])
    sheet(rows[::-1], "xpaper:paper", .025)
    fy = lambda z: float(np.interp(z, [p[1] for p in path[:6]], [p[0] for p in path[:6]]))-.022
    def q(pts, m, x, z, s=1, rot=0):
        with at((0, fy(H+z), 0), (0, 0, 0)):
            pr(pts, m, x, H+z, 0, s, rot)
    for x, s in ((-.16, .15), (-.07, .11)):
        q([(-1, -.7), (1, -.7), (.15, .9), (-.1, .7)], "xstoneB", x, 1.0, s)
    q([(-.1, -1), (.1, -1), (.04, .3), (-.04, .3)], "xwoodD", .2, .98, .11), q(star(6, 1, .35), "xleafD", .2, 1.03, .09)
    way = curve([(.18, 0, .86), (-.05, 0, .84), (-.2, 0, .74), (-.1, 0, .64), (.1, 0, .62), (.16, 0, .5), (0, 0, .44), (.08, 0, .34), (.18, 0, .26)], 4)
    for a, b_ in list(zip(way, way[1:]))[::2]:
        mx, mz = (a[0]+b_[0])/2, (a[2]+b_[2])/2
        q(rect(math.hypot(b_[0]-a[0], b_[2]-a[2])*.9, .026), "xred", mx, mz, 1, degrees(math.atan2(b_[2]-a[2], b_[0]-a[0])))
    q(CROSS, "xred", .2, .2, .1)
    for x, y, z, a in ((-.24, -.16, 0, 0), (-.06, -.22, 0, 0), (-.16, -.2, .055, 8), (-.28, -.14, .055, -6)):       # a few coins
        with at((x, y, H+z), (a, 0, 0)):
            lathe([(.12, 0), (.12, .05), (.095, .055), (.09, .045), (0, .045)], [BRASS, BRASS, BRASSD, "xplate:gilt"], n=12)


def ninja():
    plinth()
    with at((0, 0, H+.6), (0, 14, 0)):
        sole = S.join(S.block((0, .07, 0), (.56, .12, 1.18), .05), S.ball((0, .1, .3), (.27, .07, .3)), k=.1)
        up = S.join(S.ball((0, -.04, .27), (.27, .2, .32)), S.ball((0, -.03, -.12), (.25, .17, .36)), S.ball((0, .02, -.36), (.24, .1, .22)), k=.12)
        form = S.both(S.join(sole, up, k=.06), S.join(S.ball((0, 0, .26), (.3, .5, .34)), S.ball((0, 0, -.3), (.27, .5, .3)), S.block((0, 0, 0), (.56, 1, .6), .1), k=.1), k=.05)
        S.sculpt(form, (-.35, -.35, -.64), (.35, .25, .66), "xninja:cloth", 358, 46)
        o = [(x, z) for x, z in [(.27*cos(rad(a))*(1+.06*sin(rad(a))), .6*sin(rad(a))) for a in range(0, 360, 24)]]
        F([(x*1.08, z*1.05) for x, z in o], .07, "xninjaL:satin", (0, .215, 0), .015)
        skin(form, soft([(-.24, .18), (.24, .18), (.23, .36), (-.23, .36)], .05, 1, True), "xskin:skin", .034, rings=2)
        for s in (-1, 1):
            skin(form, [(s*.04, .24), (s*.15, .235), (s*.17, .31), (s*.05, .265)], "vwhite", .042, rings=1)
            skin(form, [(s*.07+.0, .242), (s*.12, .24), (s*.125, .285), (s*.075, .268)], "vink", .048, rings=1)
            skin(form, [(s*.03, .275), (s*.19, .335), (s*.19, .36), (s*.03, .3)], "vink", .046, rings=1)
        for z in (.4, .13):
            pts = [stick(form, x, z+.03*x, -3) for x in (-.24, -.12, 0, .12, .24)]
            tube([(a, b_-.02, c) for a, b_, c in pts], .045, ["xninjaL:cloth"], 4)
        with at((.27, .0, .4)):                                       # the knot of the band
            ico((0, 0, 0), .05, "xninjaL:cloth", 1)
            sheet([[(0, .0, .03), (0, .0, -.03)], [(.12, -.03, .12), (.13, -.03, .02)], [(.2, .0, .15), (.19, .0, .03)]], "xninjaL:cloth", .02)
            sheet([[(0, .0, .03), (0, .0, -.03)], [(.11, -.02, -.02), (.08, -.02, -.1)], [(.17, .02, -.1), (.11, .02, -.18)]], "xninjaL:cloth", .02)
        y = stick(form, -.02, -.08, -3)[1]
        T((-.02, y-.03, .03), .045, .013, BRASS, (0, 90, 0), 9, 4)
        ball((-.02, y-.1, -.13), .14, "xred:gloss", n=12)
        T((-.02, y-.1, -.13), .14, .014, "xred:gloss", n=14, k=4)
        pr(disc(.026, 7), "vink", -.02, -.17, y-.241), pr(rect(.022, .08, -.02, -.22), "vink", y=y-.236)


def dragon():
    plinth()
    for s in (-1, 1):                                                 # blacksmith's tongs
        W([(s*.13, -.02*s, H-.02), (s*.1, -.02*s, H+.12), (-s*.06, -.03*s, H+.3), (-s*.15, -.05, H+.42), (-s*.13, -.05, H+.52)], [.05, .05, .045, .04, .03], STEELD, 6)
    C((.0, -.03, H+.22), .055, .17, "vsteel:bare", UP, .012, 9)
    with at((0, .0, H+.84), (-3, -10, 0)):
        def burnt(k, n=30, seed=0):
            return [(r*cos(a), r*sin(a)) for i in range(n) for a in [2*pi*i/n] for r in [(abs(cos(a)/.49)**4+abs(sin(a)/.44)**4)**-.25*k*(1+.07*sin(i*2.4+seed)+.07*sin(i*5.1))]]
        F(burnt(1.0), .03, "xchar:paper", (0, .02, 0), .0)
        for k, m, d in ((.9, "xwoodD:paper", 0), (.84, "xember:paper", .003), (.76, PAPER, .006)):
            pr(burnt(k), m, y=-.0135-d)
            with at(rot=AWAY):
                pr(burnt(k), m, y=-.0235-d)
        y = -.024
        lines(0, .22, .52, 4, .09, "xwoodD", y, .01)
        sign_(.04, -.19, .42, y, r=.011)


def bear():
    plinth()
    z = H-.01
    lathe([(.26, z), (.42, z+.12), (.5, z+.34), (.47, z+.58), (.36, z+.74), (.34, z+.78), (.42, z+.82), (.43, z+.88), (.4, z+.91), (.35, z+.9), (.33, z+.84), (0, z+.84)], ["xclay:ceramic"]*5+["xclayD:ceramic"]+["xclay:ceramic"]*3+["xclayD:ceramic", "xhoney:gloss"], n=16)
    T((0, 0, z+.42), .498, .012, "xclayD:ceramic", n=16, k=3)
    drip = S.join(S.path([(-.1, -.38, z+.9), (-.28, -.28, z+.91), (-.38, -.08, z+.91)], [.06, .08, .05], k=.05), S.path([(-.14, -.4, z+.88), (-.17, -.48, z+.62), (-.17, -.505, z+.5)], [.06, .045, .055], k=.03),
                  S.path([(-.27, -.33, z+.88), (-.31, -.37, z+.68)], [.06, .05], k=.03), S.path([(-.37, -.2, z+.88), (-.44, -.2, z+.6), (-.46, -.2, z+.46)], [.06, .04, .055], k=.03), k=.05)
    S.sculpt(drip, (-.6, -.6, z+.36), (.02, .05, z+1.02), "xhoney:gloss", 228, 46)
    with at((.08, .05, z+.8), (0, 32, 0)):                            # the dipper
        lathe([(.1, .0), (.05, .06), (.045, .36), (.07, .4), (.05, .44), (.06, .5), (.03, .54), (0, .54)], WOOD, n=8)
    with at((.25, -.475, z+.5), (4, 3, 26)):
        F(torn(.3, .34, .006, 3), .018, PAPER, (0, .0, 0), .003)
        lines(0, .07, .2, 4, .055, "xwoodD", -.0215, .007)
        B((0, -.015, .16), (.14, .05, .07), "vink:satin", .01), T((0, -.01, .21), .03, .009, STEEL, UP, 7, 3)


def gorilla():
    plinth()
    m, l, d = "xbanana:satin", "xbananaL:satin", "xbananaD:satin"
    with at((0, 0, H)):
        tube([(0, 0, .5), (0, 0, .72), (0, 0, .9), (.01, 0, 1.0), (.02, 0, 1.1), (.03, 0, 1.17)], [.2, .19, .13, .075, .065, .08], [m, m, m, m, d], 8)
        for i, a in enumerate((-14, 194, 60, 120)):                   # four strips of peel hang down and curl up
            k = .91 if i < 2 else .84
            path = [(.15, .78), (.18, .55), (.23, .35), (.3, .19), (.41, .095), (.52, .17), (.56, .33)]
            with at(rot=(0, 0, a)):
                rows = []
                for j, ((x, z), w) in enumerate(zip(path, (.16, .2, .22, .22, .18, .1, .025))):
                    x, t = x*k, (path[min(j+1, 6)][0]-path[max(j-1, 0)][0], path[min(j+1, 6)][1]-path[max(j-1, 0)][1])
                    q = math.hypot(*t)
                    nx, nz = t[1]/q, -t[0]/q                          # towards the fruit, that is down and in
                    rows.append([(x+nx*.1, -w*k, z+nz*.1), (x+nx*.02, -w*k*.55, z+nz*.02), (x-nx*.015, 0, z-nz*.015), (x+nx*.02, w*k*.55, z+nz*.02), (x+nx*.1, w*k, z+nz*.1)])
                sheet(rows, m, .035)
                if i < 2:
                    for j, v, q in ((3, 3, .4), (1, 3, .5)):
                        p = Vector(rows[j][v]).lerp(Vector(rows[j+1][2]), q)
                        ico(tuple(p), (.022, .022, .022), d, 1) if j % 2 else None
                ball((.555*k, 0, .32), (.035, .035, .03), d, n=5)
        sp_ = ((.1, .62), (-.12, .55), (.13, .8), (-.08, .86))
        for x, z in sp_:
            pr(disc(.014, 5), d, x*.9, z, -.2)
        F([(-.06, .78), (.06, .78), (.035, .7), (.1, .34), (0, .22), (-.1, .34), (-.035, .7)], .045, "xred:cloth", (0, -.2, 0), .01)
        T((0, 0, .78), .175, .032, "xred:cloth", n=10, k=3)
        B((0, -.21, .77), (.13, .07, .1), "xredD:cloth", .02)


def snake():
    plinth()
    def f(a, t):
        z = H+.1+t*1.02
        r = .3+.05*t+.03*sin(t*9+rad(a)*1)+.02*sin(t*17+rad(a)*2+1)*(1-t)
        return (r*cos(rad(a))+.05*sin(t*5+.6)-.03, r*.86*sin(rad(a)), z)
    scales(f, 12, 20, ["xscaleL:leather", "xscale:leather", "xscaleD:leather"], lambda i, r: 2 if (i+r//2) % 4 == 0 or (i-(r+1)//2) % 4 == 0 else (i+r) % 2)
    top = f(0, 1)
    with at((.05*sin(5.6)-.03, 0, 0), scale=(1, .88, 1)):
        lathe([(.37, H+1.1), (.375, H+1.16), (.34, H+1.17), (.315, H+1.15), (0, H+1.08)], ["xscale:leather", "xscale:leather", "xscaleD:leather", "vink"], n=14)
        lathe([(.37, H+.97), (.4, H+.98), (.4, H+1.1), (.37, H+1.11)], "xwoodD:leather", n=18)
        for a in (-52, -36, 30, 46):
            with at(rot=(0, 0, a)):
                pr(disc(.013, 5), "vink", 0, H+1.04, -.4045)
        with at(rot=(0, 0, 4)):
            W([(-.1, -.415, H+.955), (.1, -.415, H+.955), (.1, -.415, H+1.125), (-.1, -.415, H+1.125)], .02, BRASS, 5, closed=True), W([(-.02, -.42, H+1.04), (.1, -.43, H+1.04)], .014, BRASS, 4)
    with at((.0, 0, 0), scale=(1, .9, 1)):
        spun([(.3, H-.0), (.37, H+.0), (.385, H+.07), (.37, H+.15), (.3, H+.16)], "xlinen:cloth", lambda a, i, r, z: (r*(1+.02*sin(rad(a*5))), z+.012*sin(rad(a*4))), 18)


MODELS = {"Trophy"+n: f for n, f in dict(Dinosaur=dinosaur, Zombie=zombie, Ghost=ghost, Statue=statue, Clown=clown, Spider=spider, Shark=shark, Robot=robot, Slime=slime, Skeleton=skeleton, Vampire=vampire, Alien=alien, Werewolf=werewolf, Mummy=mummy, Witch=witch, Pirate=pirate, Ninja=ninja, Dragon=dragon, Bear=bear, Gorilla=gorilla, Snake=snake).items()}
