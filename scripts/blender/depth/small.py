"""The small objects of jobs and locks, after assets/previews/Concept_Depth_Models2.png. Front -Y, which is +Z in the game."""
from depthkit import *  # noqa: F403

DUCK, BILL = "xduck:gloss", "xbeak:gloss"


def jaw(s, teeth=6):
    """One half of a stapler that lies open, its teeth up. s: to which side it points."""
    with at((0, .42, .085), (0, 0, 0 if s > 0 else 180)):
        R((.72, 0, 0), (1.32, .92, .085), RED, .14, .025, bseg=1)
        R((.78, 0, .075), (1.12, .62, .03), STEELD, .05, .01, seg=1)
        for i in range(teeth):
            for q in (-1, 1):
                B((.36+i*.18, q*.17, .15), (.075, .22, .13), "vsteel:bare", .012)


def staples():
    R((0, 0, 0), (3, 3, .08), "xyel:chipped", .22, .025)
    with at(rot=TOP):
        hazard(-1.36, 1.36, -1.36, 1.36, -.0815, 8, lean=.9)
        for s in (-1, 1):
            for z in (-1.2, 1.2):
                nut(s*1.2, z, -.078, .12, "vsteel:bare", n=10)
                pr(rect(.17, .035), "vink", s*1.2, z, -.155, 1, 30*s)
        F([(a*.8, b*.8) for a, b in TRI], .03, "xred:gloss", (0, -.08, -.72), .01)
        pr([(a*.56, b*.56-.02) for a, b in TRI], "vwhite:gloss", 0, -.72, -.114)
        pr([(-.075, .28), (.075, .28), (.05, -.12), (-.05, -.12)], "xredD", 0, -.72, -.119), pr(disc(.075, 8), "xredD", 0, -.96, -.119)
    jaw(-1), jaw(1)
    C((0, .42, .17), .1, .9, "vsteel:bare", UP, .02, 12)
    for s in (-1, 1):
        C((0, .42+s*.47, .17), .13, .07, STEELD, UP, .02, 12)


def key(c, s, rot=(0, 0, 0)):
    """The key of a clockwork, its rings in the plane of YZ."""
    with at(c, rot, s):
        lathe([(.14, -.3), (.14, -.16), (.2, -.14), (.2, .0), (.14, .03), (.14, .2), (.2, .22), (.2, .32), (.1, .34)], BRASS, n=10)
        for q in (-1, 1):
            T((0, q*.33, .68), .25, .115, BRASS, (0, 90, 0), 14, 6)
        B((0, 0, .46), (.16, .28, .34), BRASS, .04)


def decoy():
    body = duck_form((0, .0, .3), (.42, .4, .29), (0, -.16, .69), .25, up=.8, k=.3, tip=(0, .42, .56))
    wings = [S.join(S.ball((s*.4, .04, .35), (.09, .25, .15), (-14, 0, s*-3)), S.ball((s*.37, .24, .44), (.06, .12, .08), (-30, 0, 0)), k=.1) for s in (-1, 1)]
    form = S.cut(S.join(body, *wings, k=.03), S.block((0, 0, -.1), (2, 2, .22), .02), k=.02)
    S.sculpt(form, (-.56, -.62, -.01), (.56, .62, 1.0), DUCK, 1150, 66)
    for s in (-1, 1):
        for z, y0 in ((.3, .0), (.37, .05)):                          # feathers, drawn onto the wing
            pts = [S.touch(form, (s*3, y0+.06*i, z+.022*i), (-s, 0, 0), 6) for i in range(5)]
            W([(q[0]+s*.012, q[1], q[2]) for q in pts if q is not None], .014, "xduckD:gloss", 4)
    see(form, .13, .76, .056)
    blush(form, .17, .645, .04, .03)
    bill((0, -.385, .665), .12, open_=34, wide=1.25, n=8)
    pr(disc(.09, 8), "xmouth", 0, .645, -.421)
    key((0, .2, .64), .37, (-20, 0, 0))


def company():
    form = S.join(S.ball((0, .05, .68), (.57, .58, .43)), S.ball((0, .0, .93), (.4, .4, .26)), S.ball((0, -.06, 1.3), (.3, .31, .29)), S.rod((0, .42, .68), (0, .84, .92), .2, .05), k=.1)
    arms = []
    for s in (-1, 1):
        arms.append(S.path([(s*.4, .02, 1.04), (s*.69, .04, .88), (s*.5, -.26, .66)], [.12, .125, .1], k=.04))
    both_ = S.join(form, *arms, k=.03)
    S.sculpt(both_, (-.95, -.75, .15), (.95, 1.0, 1.65), DUCK, 1250, 70)
    for s in (-1, 1):                                                 # big flat feet
        C((s*.27, .0, .2), .08, .26, BILL, n=10)
        with at((s*.3, -.1, 0), (0, 0, s*14)):
            P([(-.07, .2), (.07, .2), (.14, -.1), (.25, -.42), (.11, -.38), (0, -.5), (-.11, -.38), (-.25, -.42), (-.14, -.1)], .1, BILL, b=.03)
    bill((0, -.36, 1.31), .3, open_=3, rot=(-16, 0, 0), wide=1.0, flat=.42, n=8)
    for s in (-1, 1):                                                 # closed eyes and brows: very pleased with himself
        pts = [stick(form, s*a, b, -3) for a, b in ((.08, 1.42), (.12, 1.455), (.17, 1.45), (.215, 1.4))]
        W([(q[0], q[1]-.004, q[2]) for q in pts], .014, "vink:gloss", 4)
    blush(form, .21, 1.31, .045, .03)
    skin(form, [(-.05, 1.06), (.05, 1.06), (.035, .99), (.1, .68), (0, .58), (-.1, .68), (-.035, .99)], "vnavy:cloth", .02, rings=3)
    ring_ = []                                                        # the lanyard lies around his neck
    for i in range(16):
        a = 2*pi*i/16
        d = (sin(a), -cos(a), 0)
        z = 1.13-.1*max(0, cos(a))
        q = S.touch(form, (3*d[0], 3*d[1], z), (-d[0], -d[1], 0), 6)
        ring_.append((q[0]+d[0]*.01, q[1]+d[1]*.01, z))
    W(ring_, .026, "xblue:cloth", 4, closed=True)
    x = -.2
    top, low = stick(form, -.07, 1.045, -3), stick(form, x, .86, -3)
    W([(top[0], top[1]-.01, top[2]), (x, low[1]-.05, .93)], .022, "xblue:cloth", 4)
    with at((x, low[1]-.05, .76), (-3, 0, -14)):
        B((0, 0, .15), (.08, .05, .07), "vsteel", .01)
        FR(0, -.02, .26, .29, .02, .03, "vwhite:gloss", .03, .006, 1)
        pr(disc(.05, 8), "xbadge", 0, .03, -.016), pr([(-.085, -.13), (.085, -.13), (.07, -.05), (-.07, -.05)], "xbadge", 0, 0, -.016)


def latch(x, z, y):
    FR(x, z, .2, .36, y, .05, "vsteel:bare", .04, .012, 1)
    FR(x, z+.03, .13, .2, y-.045, .04, STEELD, .03, .012, 1)
    B((x, y-.07, z-.12), (.17, .05, .05), "vsteel:bare", .012)


def snack():
    R((0, 0, 0), (1.54, 1.5, .98), "vsteel:bare", .1, .04)
    for x in (-1, 1):
        for y in (-1, 1):
            R((x*.69, y*.67, -.0), (.22, .22, .2), STEELD, .06, .02, seg=1)
    R((0, 0, .96), (1.6, 1.56, .32), "vteal:chipped", .12, .07, bseg=2)
    B((0, -.76, .97), (1.46, .03, .05), STEELD, .005)
    for s in (-1, 1):
        latch(s*.48, .97, -.77)
        R((s*.33, 0, 1.26), (.2, .22, .06), IRON, .03, .015, seg=1)
    W(soft([(-.33, 0, 1.28), (-.33, 0, 1.54), (.33, 0, 1.54), (.33, 0, 1.28)], .09, 3), .06, IRON, 7)
    FR(0, .45, 1.0, .74, -.745, .012, "vsteel:bare", .06, .004, 1)
    paw(0, .44, -.759, .3, "xfurD")
    with at(rot=AWAY):
        FR(0, .5, 1.1, .6, -.745, .02, STEELD, .06, .006, 1)
        for s in (-1, 1):
            B((s*.5, -.78, .98), (.26, .05, .2), STEELD, .015)
        lines(0, .62, .7, 3, .13, "xfurD", -.767, .02)


def fragile():
    B((0, 0, .8), (1.52, 1.52, 1.52), "glass", 0)
    for s in (-1, 1):                                                 # the edges of the glass
        for q in (-1, 1):
            B((s*.757, q*.757, .8), (.03, .03, .8), "xwisp:gloss", 0), B((0, s*.757, .8+q*.757), (.8, .03, .03), "xwisp:gloss", 0), B((s*.757, 0, .8+q*.757), (.03, .8, .03), "xwisp:gloss", 0)
    prof = [(.0, .1), (.24, .1), (.27, .14), (.43, .36), (.47, .58), (.41, .8), (.24, .96), (.2, 1.04), (.2, 1.1), (.28, 1.18), (.25, 1.2), (.17, 1.1), (.0, 1.02)]
    lathe(prof, "xvase:gloss", n=18)
    ring_ = lambda z, r, h, m: lathe([(r, z), (r, z+h)], m, n=18)
    ring_(.5, .473, .05, "xblue:gloss"), ring_(1.045, .204, .04, "xblue:gloss")
    B((0, 0, .09), (1.5, 1.5, .04), "xsackD:paper", .005)
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (0, 1):
                with at((x*.8, y*.8, z*1.6), scale=(-x, -y, 1 if z == 0 else -1)):
                    o = [(0, 0), (.44, 0), (.42, .1), (.28, .15), (.24, .25), (.14, .29), (.1, .42), (0, .44)]
                    P(o, .07, "xcard:paper", b=.012)
                    with at((0, 0, 0), UP), at((0, 0, -.07)):
                        P(o, .07, "xcard:paper", b=.012)
                    with at((0, 0, 0), SIDE):
                        P(o, .07, "xcard:paper", b=.012)
    t, m = .03, "xtape:cloth"
    for s in (-1, 1):                                                 # two straps around the box
        B((0, s*.77, .8), (.18, t, 1.57), m, .006), B((s*.77, 0, .8), (t, .18, 1.57), m, .006)
    B((0, 0, 1.57), (.18, 1.57, t), m, .006), B((0, 0, 1.575), (1.57, .18, t), m, .006)
    with at((.3, -.78, .46), (0, 4, 0)):                              # the sign: a glass with a crack
        FR(0, 0, .46, .52, .02, .02, PAPER, .02, .003, 1)
        c = "xwoodD"
        pr([(-.12, .2), (-.02, .2), (.02, .13), (-.02, .09), (.03, .02), (.0, -.03), (-.06, -.03), (-.13, .06)], c, 0, 0, -.004)
        pr([(.02, .2), (.12, .2), (.13, .06), (.06, -.03), (.03, -.03), (.06, .03), (.02, .09), (.06, .13)], c, 0, 0, -.004)
        pr(rect(.035, .17, 0, -.1), c, 0, 0, -.004), pr(rect(.18, .035, 0, -.19), c, 0, 0, -.004)


def signs(y):
    """Star, moon and sun, always in this order."""
    for z, back in ((2.34, "vwhite:gloss"), (1.62, "xwisp:gloss"), (.9, "vwhite:gloss")):
        pr(disc(.31, 18), back, 0, z, y)
    pr(STAR, "xduck:gloss", 0, 2.33, y-.006, .25)
    pr(MOON, "vwhite:gloss", -.03, 1.62, y-.006, .22)
    sun_pr(0, .9, y-.006, .27, "xsun:gloss")


def codesign():
    for turn in (0, 180):
        with at(rot=(0, 0, turn)), at((0, -.235, 0), (-3.4, 0, 0)):
            w, h = 1.82, 2.92
            outer, inner = [(-w/2, 0), (w/2, 0), (w/2, h-.3), (w/2-.3, h), (-w/2+.3, h), (-w/2, h-.3)], None
            outer = soft(outer, .2, 3, True)
            F([(x, z+.07) for x, z in outer], .09, "xiron:satin", (0, .1, 0), .03)
            FR(0, 1.6, 1.54, 2.5, .012, .012, "xblue:satin", .12, .004, 2)
            signs(-.006)
            nuts((-.64, .64), (.52, 2.66), .0, .05, STEEL)
            for s in (-1, 1):
                R((s*.84, .03, -.0), (.32, .13, .2), "xironL:satin", .03, .03, seg=1)
    B((0, 0, 2.93), (1.0, .2, .1), "xironL:satin", .03)


def tray():
    R((0, 0, 0), (4, 3, .15), YEL, .3, .05, bseg=2)
    R((0, 0, .13), (3.6, 2.6, .045), "xplate:satin", .24, .015)
    lathe([(1.14, .15), (1.16, .2), (.96, .55), (.9, .6), (.83, .58), (.78, .5), (.74, .24), (.0, .21)], ["vsteelD:bare"]+["vsteel:bare"]*6, n=30)
    with at(rot=TOP):
        for s in (-1, 1):
            paw(s*1.5, -.92, -.18, .25), paw(s*1.5, .94, -.18, .2)


def scale():
    for x in (-1, 1):
        for y in (-1, 1):
            lathe([(.2, 0), (.2, .05), (.13, .08), (.13, .14)], RUB, (x*1.22, y*.72, 0), n=10)
    R((0, 0, .1), (2.9, 1.9, .13), IRON, .12, .03)
    R((0, 0, .22), (3, 2, .1), "vsteel:bare", .14, .035)
    for i in range(5):
        B((0, -.72+.32*i, .325), (2.5, .09, .03), "vsteel:bare", .012)
    B((0, .88, .4), (.34, .12, .36), IRONL, .03)
    nuts((-.09, .09), (.4,), .82, .035, "vsteel:bare")
    with at((0, .7, .615), (-42, 0, 0), 1.16):                        # the dial leans back, so that one can read it from above
        with at(rot=UP), at((0, 0, -.02)):
            lathe([(.0, -.06), (.3, -.06), (.345, -.03), (.345, .1), (.3, .13), (.285, .1), (0, .1)], [IRONL, IRONL, STEELD, STEEL, STEEL, "vwhite:gloss"], n=22)
        y = -.085
        for i in range(9):
            a = rad(210-30*i)
            with at((.225*cos(a), 0, .225*sin(a))):
                pr(rect(.055, .014 if i % 2 else .024), "vink", 0, 0, y-.002, 1, 210-30*i)
        pr([(-.03, -.07), (.03, -.07), (.012, .2), (-.012, .2)], "xred:gloss", 0, 0, y-.012, 1, -48)
        nut(0, 0, y, .045, "xred:gloss")


def bait():
    prof = [(.9, 0), (.97, .07), (.98, .3), (.92, .62), (.82, .95), (.78, 1.1)]
    rad_ = lambda z: np.interp(z, [q[1] for q in prof], [q[0] for q in prof])
    form = lambda p: (np.abs(p[:, 0])**2.5+np.abs(p[:, 1]*2)**2.5)**.4*.97-rad_(p[:, 2])
    def pleat(a, i, r, z):
        x, y = cos(rad(a)), sin(rad(a))
        q = (abs(x)**2.5+abs(y)**2.5)**(-.4)                          # a full sack is nearly square
        low = max(0, 1-z/.3)
        return r*q*(1+.022*sin(rad(a*9+z*120))+.12*low*abs(x*y)*2), z+(.03*sin(rad(a*3+40)) if z > .9 else 0)
    with at(scale=(1, .5, 1)):
        spun([(0, 0)]+prof, "xsack:canvas", pleat, 28)
        spun([(.76, 1.06), (.86, 1.04), (.93, 1.12), (.92, 1.24), (.84, 1.31), (.74, 1.28), (.72, 1.16), (0, 1.13)], ["xsackD:canvas"]+["xsack:canvas"]*5+["xkib"], pleat, 28)
    with at((0, 0, 1.17), scale=(1, .52, 1)):
        grain((0, 0, 0), .66, ["xkib:food", "xwoodD:food", "xkib:food"], 26, .26, .1, .14)
    skin(form, rect(.72, .17, .06, .56), "xclay:satin", .016, rings=2)      # the print: a bone
    for cx in (-.3, .42):
        for cz in (.47, .65):
            skin(form, [(cx+.135*cos(rad(30*i)), cz+.125*sin(rad(30*i))) for i in range(12)], "xclay:satin", .017+.001*(cz > .5))
    for i in range(6):                                                # a seam sewn up by hand
        for d in (-1, 1):
            a, b_ = stick(form, -.72+.02*i, .2+.12*i, -3), stick(form, -.62+.02*i, .2+.12*i+.08*d, -3)
            if d > 0 or i % 2:
                W([(a[0], a[1]-.008, a[2]), (b_[0], b_[1]-.008, b_[2])], .018, "xwoodD:cloth", 4)
    with at((.45, -.02, 1.24), (0, 30, 0)):                           # the scoop
        rows = [[(x*(1-.25*max(0, t-.3)), y_, t) for x, y_ in ((-.24, -.1), (-.22, .1), (0, .16), (.22, .1), (.24, -.1))] for t in (-.1, .15, .36)]
        sheet(rows, "xred:gloss", .035, 40)
        B((0, .03, .37), (.42, .26, .05), "xred:gloss", .015)
        W([(0, .03, .36), (0, .03, .56), (0, .03, .76)], [.05, .05, .06], "xred:gloss", 7)
        T((0, .03, .84), .065, .032, "xred:gloss", UP, 10, 5)


def clock_face(x, z, y, r):
    with at((x, y, z), UP):
        lathe([(r, 0), (r, .07), (r*.93, .1), (r*.86, .08), (r*.85, .03), (0, .03)], [STEELD, STEEL, STEEL, STEEL, "vwhite:gloss"], n=24)
    for i in range(12):
        a = rad(30*i)
        q = .05 if i % 3 == 0 else .026
        with at((x+r*.7*cos(a), 0, z+r*.7*sin(a))):
            pr(rect(r*.17, q), "vink", 0, 0, y-.034, 1, 30*i)
    for a, l, w in ((-55, .42, .045), (48, .62, .035)):
        pr([(-w, -.06), (w, -.06), (w*.5, l*r), (-w*.5, l*r)], "vink", x, z, y-.04, 1, -a)
    nut(x, z, y-.03, .05, "vink:gloss")


def cardholder():
    R((-.08, .03, .66), (1.8, .9, 1.34), IVO, .14, .07, bseg=2)
    R((-.08, .02, 0), (1.84, .94, .7), IRON, .1, .05)
    clock_face(-.08, 1.34, -.425, .52)
    nuts((-.84, .68), (.82, 1.86), -.415, .05)
    FR(-.08, .36, 1.46, .36, -.44, .05, IRONL, .07, .02)
    FR(-.08, .36, 1.14, .11, -.488, .006, "vink", .03, 0, 1)
    C((.86, -.06, 1.5), .09, .16, STEELD, (0, 90, 0), .02, 10)
    C((.94, -.06, 1.5), .05, .12, "vsteel:bare", (0, 90, 0), .015, 8)
    for q, d in ((.0, -.05), (.0, .05)):                              # the tag on its cord
        W(curve([(.93, -.06, 1.53), (.93, -.16+d, 1.3), (.91, -.2+d*.8, .98), (.91, -.2, .84)], 2), .03, "xjadeD:canvas", 5)
    with at((.91, -.21, .6), (6, 0, 24)):
        FR(0, -.06, .27, .44, .03, .05, "xjade:gloss", .05, .012, 2), FR(0, -.1, .2, .28, -.018, .006, "xknitL:gloss", .03, 0, 1)
        T((0, .005, .19), .05, .018, BRASS, n=8, k=4)
    with at(rot=AWAY):
        FR(.08, 1.3, 1.3, .9, -.47, .02, IVO, .08, .006, 1), vents(.08, 1.5, .8, 4, .13, -.494, .025)


def huntercard():
    FR(0, .62, 1, 1.24, .05, .09, IVO, .1, .025, 3)
    pr(rect(.94, .16), "xjade:gloss", 0, .94, -.046)
    FR(-.24, .66, .26, .22, -.036, .016, "xplate:gilt", .04, .004, 1)
    for pts in (rect(.26, .012), rect(.012, .22, -.04), rect(.012, .22, .05)):
        pr(pts, "xwoodD", -.24, .66, -.056)
    ring_pr(.065, .135, "xplate:gloss", .24, .3, -.046, 16)
    pr(rect(.46, .055, -.12, .3), "xplate:gloss", y=-.0465), pr(rect(.05, .1, -.31, .24), "xplate:gloss", y=-.0465), pr(rect(.05, .08, -.2, .25), "xplate:gloss", y=-.0465)
    FR(0, 1.2, .46, .14, .1, .2, STEELD, .03, .02, 1)
    o = [(-.16, 1.22), (.16, 1.22), (.12, 1.42), (.06, 1.5), (-.06, 1.5), (-.12, 1.42)]
    F(o, .05, "vsteel:bare", (0, -.03, 0), .012), F(o, .04, "vsteel:bare", (0, .09, 0), .01)
    nut(0, 1.37, -.07, .055, "vsteel:bare", n=9)
    with at(rot=AWAY):
        pr(rect(.96, .2), "vink", 0, .86, -.052), pr(rect(.7, .16, 0, .5), "vwhite", y=-.052)
        for i in range(9):
            pr(rect((.02, .035)[i % 2], .2, -.28+.07*i, .24), "vink", y=-.052)


MODELS = dict(Staples=staples, Decoy=decoy, CompanyDuck=company, Snack=snack, Fragile=fragile, CodeSign=codesign, BaitTray=tray, Scale=scale, Bait=bait, CardHolder=cardholder, HunterCard=huntercard)
