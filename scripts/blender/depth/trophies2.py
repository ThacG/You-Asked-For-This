"""Trophies of the later monsters, after Concept_Depth_Models4.png and 5.png. Each stands on the same brass base. Front -Y."""
from depthkit import *  # noqa: F403

H = .24


def smile(x, z, y, s, m="vink"):
    """Two closed eyes and a smile."""
    for q in (-1, 1):
        scrib([(x+q*s-.3*s, z), (x+q*s, z+.3*s), (x+q*s+.3*s, z)], .12*s, m, y)
    scrib([(x-.45*s, z-.45*s), (x, z-.8*s), (x+.45*s, z-.45*s)], .12*s, m, y)


def bees():
    plinth()
    hexa = lambda r: [(r*cos(rad(60*i)), r*.97*sin(rad(60*i))) for i in range(6)]
    with at((0, .02, H+.52), (-3, 0, 0)):
        F(hexa(.6), .2, "xcomb:satin", (0, .1, 0), .03)
        for i in range(6):                                            # a raised rim around the cell
            a, b_ = hexa(.545)[i], hexa(.545)[(i+1) % 6]
            W([(a[0], -.1, a[1]), (b_[0], -.1, b_[1])], .05, "xcomb:gloss", 5)
        pr(hexa(.5), "xhoney:gloss", 0, 0, -.104)
        lines(-.02, .22, .5, 5, .1, "xwoodD", -.108, .012)
    honey = S.join(S.path([(-.1, -.02, 1.24), (-.32, -.02, 1.2), (-.46, -.0, .98)], [.06, .08, .07], k=.05), S.path([(-.44, -.1, 1.02), (-.5, -.1, .82), (-.52, -.1, .7)], [.07, .05, .06], k=.03), S.path([(-.3, -.1, 1.2), (-.31, -.12, 1.05)], [.06, .05], k=.03), k=.05)
    S.sculpt(honey, (-.6, -.3, .6), (.02, .2, 1.36), "xhoney:gloss", 170, 40)
    with at((-.22, 0, 1.25), (0, -8, 0)):                             # the crown of the queen
        r, n = .19, 10
        bm = bmesh.new()
        lo = [bm.verts.new((r*.9*cos(2*pi*i/n), r*.9*sin(2*pi*i/n), 0)) for i in range(n)]
        hi = [bm.verts.new((r*(1.15 if i % 2 == 0 else 1)*cos(2*pi*i/n), r*(1.15 if i % 2 == 0 else 1)*sin(2*pi*i/n), .22 if i % 2 == 0 else .1)) for i in range(n)]
        for i in range(n):
            bm.faces.new((lo[i], lo[(i+1) % n], hi[(i+1) % n], hi[i]))
        for f in list(bm.faces):
            g = bm.faces.new([bm.verts.new(v.co*.97) for v in reversed(f.verts)])
        emit(bm, BRASS, 20)
        lathe([(r*.95, -.02), (r*.98, .0), (r*.95, .03)], BRASSD, n=10)
        for i in range(0, n, 2):
            ico((r*1.15*cos(2*pi*i/n), r*1.15*sin(2*pi*i/n), .24), .032, BRASS, 1)
    with at((.33, -.08, 1.26), (0, 0, -20)):                          # the bee
        bands = ["xduck:fur", "xfurD:fur", "xduck:fur", "xfurD:fur", "xfurD:fur"]
        with at(rot=(0, 90, 0)):
            lathe([(0, -.03), (.09, .0), (.125, .07), (.125, .13), (.09, .2), (0, .25)][::-1], bands[::-1], n=10)
        ball((-.09, 0, 0), .125, "xduck:gloss", n=10)
        with at((-.1, 0, 0), (0, 0, -18)):
            smile(-.0, .01, -.127, .045)
        for s in (-1, 1):
            W([(-.1, s*.04, .1), (-.14, s*.06, .19)], .012, "vink", 3), ico((-.15, s*.06, .2), .022, "vink:gloss", 1)
            sheet([[(.08, s*.05, .1), (.14, s*.05, .1)], [(.04, s*.1, .22), (.2, s*.1, .2)], [(.1, s*.13, .3), (.2, s*.13, .27)]], "xwing:gloss", .012)


def roll(z, r, w, y=0, m="xpaper:paper"):
    """A rolled end of a scroll along X, with its winding on both sides."""
    C((0, y, z), r, w, m, (0, 90, 0), .012, 12)
    for s in (-1, 1):
        with at((s*w/2, y, z), (0, 0, 90*s)):
            ring_pr(r*.55, r*.72, "xpaperD", 0, 0, -.004, 10), pr(disc(r*.3, 7), "xwoodD", 0, 0, -.004)


def wizard():
    plinth()
    top, low = 1.42, H+.12
    roll(low, .12, 1.12, -.04), roll(top, .13, .94, .03)
    rows = [[(x, -.02+.03*sin(t*3.1)-.07*(1-t), low+t*(top-low)) for x in (-.4, 0, .4)] for t in (0, .33, .67, 1)]
    sheet(rows, "xpaper:paper", .03)
    f = lambda z: -.02+.03*sin((z-low)/(top-low)*3.1)-.07*(1-(z-low)/(top-low))-.022
    for z, w in ((1.14, .5), (1.0, .56), (.88, .56), (.76, .56)):
        pr(rect(w, .022), "xwoodD", -.03, z, f(z))
    pr(limb((-.24, -.07), (.2, .1), .014, .014, 2), "xred", 0, .83, f(.83)-.012)
    with at((.02, f(1.12)-.0, 1.13)):
        F(star(5, .15, .07), .05, BRASS, (0, 0, 0), .012)
    for s in (-1, 1):                                                 # a violet bow
        F([(0, .0), (s*.1, .1), (s*.25, .13), (s*.28, -.02), (s*.22, -.1), (s*.08, -.05)], .09, "xribbon:cloth", (-.04, -.15, .5), .025)
        F([(s*.02, 0), (s*.1, -.02), (s*.2, -.2), (s*.11, -.17), (s*.05, -.2)], .03, "xribbon:cloth", (-.04, -.15, .48), .006)
    ico((-.04, -.21, .5), (.055, .05, .06), "xribbon:cloth", 1)
    with at((.2, -.2, .34), (0, 14, 0)):                             # the wand
        lathe([(.03, 0), (.04, .02), (.03, .07), (.028, .7), (.04, .72), (.035, .77), (0, .78)], [BRASS, BRASS, "xwoodD:gloss", BRASS, BRASS, BRASS], n=8)
        F(star(5, .17, .075), .05, BRASS, (0, .025, .9), .014)


def devil():
    plinth()
    with at((0, .03, H+.56), (-3, 0, 0)):
        FR(0, -.02, .98, 1.12, .05, .08, "xred:gloss", .08, .025, 2)
        for dx, dz, a, m in ((.03, -.07, -3, "xpaperD:paper"), (.0, -.05, 2, "vwhite:paper")):
            with at((dx, -.034, dz), (0, a, 0)):
                F(torn(.84, .92, .006, 2), .014, m, (0, 0, 0), 0)
        y = -.052
        with at((0, y, -.03), (0, -2, 0)):
            F([(-.4, -.42), (.24, -.44), (.39, -.28), (.4, .43), (-.4, .44)], .016, "xindigo:paper", (0, 0, 0), 0)
            sheet([[(.24, -.01, -.44), (.39, -.01, -.28)], [(.25, -.06, -.36), (.31, -.06, -.27)], [(.22, -.05, -.3), (.26, -.05, -.24)]], "xbadge:paper", .01)
            yy = -.02
            flame = [(0, -.3), (.13, -.25), (.17, -.12), (.13, 0), (.07, .08), (.06, .2), (.0, .33), (-.02, .2), (-.09, .1), (-.15, .0), (-.17, -.12), (-.13, -.25)]
            pr([(a*1.12, b_*1.08) for a, b_ in flame], "xnoodle:gloss", 0, 0, yy), pr(flame, "xwisp:gloss", 0, 0, yy-.004)
            pr(disc(.135, 12), "xwispL:gloss", 0, -.13, yy-.008)
            smile(0, -.1, yy-.012, .078)
            for x, z, a in ((-.27, -.1, 20), (-.24, .08, -30), (.27, .0, 30), (.24, -.2, -30), (.18, .2, 30)):
                pr(limb((0, -.02), (0, .02), .012, .012, 2), "xwisp", x, z, yy, 1, -a)
        FR(0, .5, .44, .13, -.03, .09, STEELD, .03, .02, 1)           # the clip
        F([(-.1, .55), (.1, .55), (.07, .66), (-.07, .66)], .05, "vsteel:bare", (0, -.05, 0), .012)
        nut(0, .6, -.1, .035, "vink", n=8)
    for s in (-1, 1):                                                 # horns
        W(curve([(s*.34, .0, 1.3), (s*.47, -.01, 1.36), (s*.53, -.01, 1.48), (s*.45, -.01, 1.59)], 2), [.1, .1, .09, .078, .06, .035, .008], "xred:gloss", 8)
        T((s*.36, 0, 1.31), .1, .022, "xredD:gloss", (0, s*65, 0), 10, 4)


def snowcap(pts, r, tris, lo, hi, drips):
    """Snow that lies along a line, with icicles."""
    S.sculpt(S.rough(S.path(pts, r, k=.05), .012, .12), lo, hi, "xfrost:satin", tris, 30)
    for x, y, z, l in drips:
        with at((x, y, z), (180, 0, 0)):
            lathe([(.032, -.03), (.022, l*.5), (0, l)], "xwispL:gloss", n=5)


def yeti():
    plinth()
    m, z = "xtin:chipped", H
    R((0, 0, z), (1.0, .7, .5), m, .06, .03, seg=1)
    with at((-.5, 0, z+.5), SIDE):                                    # the round lid
        P([(-.36, 0), (.36, 0), (.34, .12), (.22, .23), (0, .27), (-.22, .23), (-.34, .12)], 1.0, m, b=.03)
    for s in (-1, 1):
        B((s*.47, 0, z+.25), (.09, .73, .5), "xtin:chipped", .02)
    FR(.0, z+.5, .2, .26, -.34, .05, "vsteel:bare", .03, .012, 1), FR(0, z+.52, .12, .14, -.385, .03, STEELD, .03, .01, 1)
    for s in (-1, 1):
        snowcap([(s*.49, -.36, z+.5), (s*.5, -.2, z+.64), (s*.5, .2, z+.64), (s*.49, .36, z+.5)], [.05, .06, .06, .05], 90, (min(s*.4, s*.59), -.45, z+.38), (max(s*.4, s*.59), .45, z+.74), [(s*.49, -.37, z+.48, .2), (s*.53, -.16, z+.58, .22), (s*.53, .12, z+.58, .16)])
    snowcap([(-.48, -.36, z+.51), (-.34, -.37, z+.52), (-.2, -.36, z+.5)], [.05, .045, .03], 50, (-.58, -.45, z+.4), (-.1, -.28, z+.6), [(-.38, -.37, z+.49, .17), (-.27, -.37, z+.49, .1)])
    snowcap([(.48, -.36, z+.51), (.36, -.37, z+.52), (.24, -.36, z+.5)], [.05, .045, .03], 50, (.14, -.45, z+.4), (.58, -.28, z+.6), [(.4, -.37, z+.49, .2), (.3, -.37, z+.49, .12)])
    arch = [(.33*cos(rad(a)), 0, z+.72+.44*sin(rad(a))) for a in range(0, 181, 30)]
    fur = S.join(*[S.ball((.33*cos(rad(a)), .035*(-1 if i % 2 else 1), z+.72+.44*sin(rad(a))), (.085, .1, .085), (0, -a, 0)) for i, a in enumerate(range(0, 181, 15))], k=.02)
    S.sculpt(S.join(S.path(arch, .085, k=.05), fur, k=.01), (-.5, -.2, z+.6), (.5, .2, z+1.34), "xfrost:fur", 298, 46)      # a handle in thick fur
    for i in range(9):
        a = rad(10+20*i)
        out = Vector((cos(a), (-.5, .5)[i % 2], sin(a))).normalized()
        e = (out+Vector((.5*cos(i*2), 0, -.5))).to_track_quat("Z", "Y").to_euler()
        with at(tuple(Vector((.33*cos(a), 0, z+.72+.44*sin(a)))+out*.06), tuple(degrees(v) for v in e)):
            lathe([(.05, -.02), (0, .08)], "xfrost:fur", n=4)


def brainrot():
    plinth()
    with at((0, 0, H+.075), (0, -14, 0)):
        sole = [(.56*cos(rad(a))*(1 if cos(rad(a)) < 0 else .93), (.215+.02*cos(rad(a)))*sin(rad(a))) for a in range(0, 360, 20)]
        P(sole, .11, "xlinen:rubber", (0, 0, -.06), b=.02)
        up = S.join(S.ball((-.3, 0, .1), (.24, .19, .15)), S.block((.16, 0, .16), (.7, .36, .3), .1), S.ball((.24, 0, .3), (.24, .17, .14)), k=.14)
        up = S.cut(up, S.block((0, 0, -.1), (3, 3, .3), .01), S.ball((.24, 0, .5), (.2, .13, .18)), k=.03)
        S.sculpt(up, (-.6, -.3, .0), (.6, .3, .5), "xred:cloth", 230, 44, bands=[((-.3, 0, .1), (-1, 0, .35), "xlinen:rubber")])
        for i in range(4):                                            # laces
            x = -.17+.085*i
            pts = [S.touch(up, (x, q, 2), (0, 0, -1), 4) for q in (-.13, 0, .13)]
            W([(p[0]+.03*(j-1)*(1 if i % 2 else -1), p[1], p[2]+.012) for j, p in enumerate(pts) if p], .026, "vwhite:canvas", 4)
        for s in (-1, 1):
            W(curve([(-.17, 0, .31), (-.2, s*.09, .36), (-.27, s*.1, .3)], 2), .02, "vwhite:canvas", 3)
    way = curve([(.04, 0, H+.34), (.12, 0, H+.58), (.25, 0, H+.84), (.38, 0, H+1.08), (.46, 0, H+1.3)], 5)      # the croissant: layers that overlap like scales
    big = [.2, .235, .24, .23, .2, .16, .11, .05]
    pts, rr, cc = [], [], []
    for i in range(7):
        a, b_ = Vector(way[min(20, i*3)]), Vector(way[min(20, i*3+3)])
        for t, q, col in ((.0, .84, "xcrustL:satin"), (.3, 1.06, "xcrust:satin"), (.84, 1.02, "xcrustD:satin")):
            pts.append(tuple(a.lerp(b_, t)))
            rr.append((big[i]*(1-t)+big[i+1]*t)*q)
            cc.append(col)
    pts.append(way[-1]), rr.append(.03)
    tube(pts, rr, cc, 11, .88, 50)


def goose():
    plinth()
    line_ = [(-.04, 0, H-.02), (-.02, 0, H+.18), (-.1, 0, H+.4), (-.24, 0, H+.6), (-.26, 0, H+.8), (-.16, 0, H+.98)]
    neck = S.path(line_, [.28, .26, .17, .13, .125, .13], k=.12)
    form = S.join(neck, S.ball((-.06, 0, H+1.06), (.2, .165, .17)), S.ball((.07, 0, H+1.02), (.12, .12, .11)), *[S.rod((-.18-.03*i, 0, H+1.16-.03*i), (-.27-.03*i, .02*(i-1), H+1.27-.09*i), .05, .02) for i in range(3)], k=.08)
    S.sculpt(form, (-.55, -.35, H-.0), (.35, .35, 1.6), "xgoose:satin", 400, 56)
    for j, (z, n) in enumerate(((H+.02, 11), (H+.13, 10), (H+.24, 9), (H+.35, 7))):            # feathers on its breast, the upper ones over the lower ones
        for i in range(n):
            a = rad(360*(i+.5*(j % 2))/n)
            o = Vector((cos(a), sin(a), 0))
            t = Vector((-sin(a), cos(a), 0))
            x0 = -.03-.03*j
            def skin_(h):
                q = S.touch(form, (3*o.x+x0, 3*o.y, h), (-o.x, -o.y, 0), 6)
                return Vector(q) if q is not None else Vector((x0, 0, h))+o*.2
            up_, mid_, tip = skin_(z+.19)+o*.004, skin_(z+.07)+o*.02, skin_(z-.0)+o*.034
            w = .5*2*pi*(skin_(z+.07)-Vector((x0, 0, z+.07))).length/n*1.12
            film([[tuple(up_+t*w*.8), tuple(up_-t*w*.8)], [tuple(mid_+t*w), tuple(mid_-t*w)], [tuple(tip+t*w*.35), tuple(tip-t*w*.35)]], "xgoose:satin" if (i*3+j) % 4 else "xgooseD:satin", o, 50)
    with at((.14, 0, H+1.0), (0, 0, 90)):
        bill((0, -.06, 0), .25, open_=20, wide=.9, n=8)
    for s in (-1, 1):
        y = s*.128
        with at((-.0, y, H+1.11), (-22, 0, 0 if s < 0 else 180)):
            pr([(.055*cos(2*pi*i/10), .045*sin(2*pi*i/10)) for i in range(10)], "vwhite:gloss", 0, 0, -.03), pr(disc(.03, 8), "vink:gloss", .012*-s, -.004, -.036)
            pr([(-.07, .0), (.07, .0), (.07, .05), (-.07, .05)], "xgoose:satin", 0, .012, -.041)
            W([(-.08, -.022, .05), (0, -.028, .078), (.08, -.022, .055)], .013, "vink", 3)
    with at((.38, -.13, H+.72), (0, 3, -4)):                          # the stolen name tag in its bill
        W([(0, .1, .24), (0, .04, .2), (0, .0, .14)], .022, "vsteel:bare", 4)
        FR(0, 0, .42, .27, .02, .035, "vwhite:gloss", .04, .008, 2)
        y = -.019
        pr([(-.17, -.1), (-.06, -.1), (-.1, 0), (-.09, .05), (-.03, .05), (-.08, .09), (-.13, .08), (-.14, .0)], "xsafeD", 0, 0, y)
        lines(.08, .04, .17, 2, .07, "xsafeD", y, .01)


def teacher():
    plinth()
    B((.06, -.05, H+.05), (1.0, .17, .05), "xduck:satin", .008)
    with at(rot=TOP):
        for i in range(12):
            pr(rect(.01, .07 if i % 3 else .1), "vink", -.38+.08*i, -.08, -H-.0765)
    for i in range(12):
        pr(rect(.01, .03), "vink", -.38+.08*i, H+.06, -.136)
    with at((.1, .03, H+.68), (-4, 3, 0)):
        F([(-.34, -.6), (.34, -.58), (.35, .42), (.22, .6), (-.33, .58)], .025, "xpinkP:paper", (0, .0125, 0), .004)
        sheet([[(.35, .0, .42), (.22, .0, .6)], [(.31, -.04, .44), (.22, -.04, .55)], [(.25, -.05, .43), (.19, -.05, .5)]], "xgumL:paper", .012)
        pr(rect(.22, .11), "xlinen:paper", -.05, .545, -.018, 1, -8)
        y = -.0175
        for i in range(4):
            pr(rect(.42 if i < 3 else .3, .026), "xwoodD", -.02 if i < 3 else -.08, .36-.12*i, y)
        for c, s in (((.14, -.42), (.22, .02)), ((.14, -.2), (.22, .02)), ((.03, -.31), (.02, .24)), ((.25, -.31), (.02, .24))):
            pr(rect(*s), "xwoodD", c[0], c[1], y)
        pr(CHECK, "vink", .15, -.32, y-.004, .1)
    ap = lambda a, i, r, z: (r*(1+.04*cos(rad(a*5))*(1 if i < 3 else .2)), z)
    with at((-.3, -.24, H)):
        spun([(0, .04), (.1, .0), (.2, .1), (.255, .25), (.24, .38), (.15, .46), (.06, .44), (0, .38)], "xapple:gloss", ap, 15)
        W([(0, 0, .38), (.01, 0, .48), (.05, 0, .57)], .018, "xwoodD:satin", 5)
        with at((.02, 0, .48), (0, -25, 160)):
            leaf(.24, .07, "xleaf:satin", .04, .012, 4)


def crow(c, s):
    with at(c, (0, 0, 0), s):
        m = "xcrow:satin"
        f = S.join(S.ball((0, 0, .26), (.2, .15, .16), (0, 30, 0)), S.ball((.15, 0, .5), (.125, .115, .12)), S.rod((-.14, 0, .2), (-.42, 0, .2), .08, .04), *[S.ball((-.04, q*.13, .27), (.2, .04, .11), (0, 20, 0)) for q in (-1, 1)], k=.07)
        S.sculpt(f, (-.5, -.3, .05), (.35, .3, .7), m, 152, 36)
        with at((.25, 0, .5), (0, 0, 90)):
            for a in (16, -20):
                with at(rot=(-a, 0, 0)):
                    lathe([(.05, .0), (.035, .1), (0, .2)][::1], "vink:gloss", (0, .02, .012 if a > 0 else -.012), (90, 0, 0), 5)
        for q in (-1, 1):
            ball((.2, q*.09, .54), .026, "vwhite:gloss", n=6), ico((.215, q*.105, .542), .014, "vink:gloss", 1)
            W([(-.0, q*.05, .14), (.01, q*.05, .0)], .014, "vink", 4), B((.03, q*.05, -.0), (.1, .05, .02), "vink", 0)


def scarecrow():
    plinth()
    lathe([(.27, H-.02), (.22, H+.06), (.27, H+.37)], BRASSD, n=10)
    st = ["xstraw:cloth", "xtassel:cloth"]
    with at((-.01, 0, H+.34), (0, -17, 0)):
        rag = lambda a, i, r, z: (r*(1+(.05*(1 if int(a/12) % 2 else -1) if i in (2, 3) else 0)), z+.03*sin(rad(a*2)))
        pleats([(.25, .03), (.42, -.0), (.57, -.05), (.57, -.03), (.42, .04), (.3, .075)], st, rag, 24)
        spun([(.305, .02), (.315, .08), (.31, .17), (.285, .18)], "xred:cloth", None, 16)
        pleats([(.295, .17), (.28, .3), (.2, .38), (.08, .41), (.0, .41)], st, None, 16)
        rf = lambda z: float(np.interp(z, [.07, .17, .3, .38, .41], [.31, .3, .285, .21, .1]))
        wrap([(-36+a, .22+b_) for a, b_ in ((-19, -.1), (-3, -.12), (18, -.1), (20, .0), (17, .11), (0, .1), (-18, .11), (-21, .0))], rf, "xbadge:cloth", .02, rings=2)
        for a, z in ((-58, .16), (-58, .26), (-14, .16), (-14, .27), (-44, .35), (-28, .35)):
            with at(rot=(0, 0, a)):
                B((0, -rf(z)-.02, z), (.06, .014, .016), "xlinen:cloth", 0)
    crow((.19, 0, H+.655), .82)


def snowman():
    plinth()
    chunk((.86, .58, 1.14), ["ice"], (3, 2, 4), .04, 9, H)
    with at((-.1, 0, H+.1), (0, 14, 0)):
        ca = lambda a, i, r, z: (r*(1+.03*sin(a*.11+i*2)), z)
        o, d = "xcarrot:satin", "xcarrotD:satin"
        spun([(0, .0), (.045, .04), (.085, .18), (.09, .2), (.13, .36), (.135, .38), (.17, .54), (.175, .56), (.2, .7), (.17, .78), (.05, .8), (0, .78)], [o, o, d, o, d, o, d, o, o, o, o], ca, 12)
        for i in range(6):
            a = 60*i
            with at((.05*cos(rad(a)), .05*sin(rad(a)), .76), (0, 0, a)):
                sheet([[(0, -.03, 0), (0, .03, 0)], [(.04, -.035, .1), (.04, .035, .1)], [(.1, -.06, .18+.02*(i % 2)), (.1, .06, .18+.02*(i % 2))], [(.14, -.02, .22), (.14, .02, .22)]], "xleaf:satin" if i % 2 else "xleafD:satin", .03)
    for x, y, s in ((-.3, -.25, .1), (.25, -.27, .12), (.32, .2, .1), (-.25, .24, .11), (0, -.3, .08)):        # frost at its foot
        ico((x, y, H+.02), (s, s*.7, s*.45), "xfrost:satin", 1)


def loafer():
    plinth()
    m, y_ = "xcushion:velvet", "xtassel:cloth"
    lathe([(.3, H-.01), (.27, H+.05), (.2, H+.07), (.2, H+.22)], BRASSD, n=12)
    def f(x, y, up):
        e = max(abs(x), abs(y))
        r2 = x*x+y*y
        corner = 1-.16*(1-min(abs(x), abs(y))/max(e, 1e-6))*e*e
        h = ((1-abs(x)**3)*(1-abs(y)**3))**.5*(.31 if up else -.2)
        h -= .2*math.exp(-r2*12) if up else 0
        h += (.012*cos(6*math.atan2(y, x))*math.exp(-(math.sqrt(r2)-.45)**2*14)) if up else 0
        return (x*.385*corner, y*.385*corner, H+.37+h)
    with at(rot=(0, 0, 45)):
        k = [-1, -.94, -.72, -.36, 0, .36, .72, .94, 1]
        for up in (1, 0):
            g = k if up else [-1, -.85, 0, .85, 1]
            bm = bmesh.new()
            V = [[bm.verts.new(f(x, y, up)) for x in g] for y in g]
            for i in range(len(g)-1):
                for j in range(len(g)-1):
                    q = (V[i][j], V[i][j+1], V[i+1][j+1], V[i+1][j])
                    bm.faces.new(q if up else q[::-1])
            emit(bm, m if up else "xcushionD:velvet", 80)
        edge = [f(x, -1, 1) for x in (-1, 0, 1)]+[f(1, y, 1) for y in (0, 1)]+[f(x, 1, 1) for x in (0, -1)]+[f(-1, 0, 1)]
        W(edge, .026, y_, 5, closed=True)
        ico((0, 0, H+.49), (.04, .04, .025), "xcushionD:velvet", 1)
        for x in (-1, 1):
            for y in (-1, 1):
                p = f(x, y, 1)
                with at((p[0]*.985, p[1]*.985, p[2]-.02)):
                    lathe([(0, .04), (.045, .0), (.03, -.045), (.055, -.08), (.065, -.25), (0, -.25)][::-1], [y_, y_, BRASSD, y_, y_], n=7)


def tiger():
    plinth()
    c, r = (0, 0, H+.48), .47
    ball(c, r*.985, "xyarnR:cloth", n=12)
    yarn(c, r, ["xyarnW:cloth", "xyarnR:cloth", "xyarnW:cloth", "xtape:cloth"], 17, 16, .034)
    W(curve([(.3, -.36, H+.16), (.42, -.36, H+.03), (.5, -.3, H-.02), (.55, -.2, H-.06)], 2), .032, "xyarnR:cloth", 5)
    with at((.02, -.02, H+.86), (0, 14, 12)):                         # a paper clip
        clip_ = [(-.06, 0, .0), (-.06, 0, .32), (.0, 0, .385), (.06, 0, .32), (.06, 0, -.05), (-.11, 0, -.05), (-.11, 0, .4), (-.01, 0, .47), (.11, 0, .4), (.11, 0, .02)]
        W(soft(clip_, .04, 1), .017, "vsteel:bare", 4)


def gingerbread():
    plinth()
    n, r, cz = 26, .54, H+.53
    bite = ((.47, .3, .15), (.35, .47, .14), (.52, .12, .1))
    out = []
    for i in range(n*2):
        a = 2*pi*i/(2*n)
        x, z = r*cos(a), r*sin(a)
        for bx, bz, br in bite:
            d = math.hypot(x-bx, z-bz)
            if d < br:                                                # pushed back to the edge of the bite
                l = math.hypot(x, z)
                t = l
                while t > 0 and math.hypot(x/l*t-bx, z/l*t-bz) < br:
                    t -= .01
                x, z = x/l*t, z/l*t
        out.append((x, z))
    out = [p for i, p in enumerate(out) if i % 2 == 0 or (p[0] > .1 and p[1] > 0)]
    with at((0, .0, cz), (-3, 0, 0)):
        F(out, .24, "xgum:satin", (0, .12, 0), .05)
        for side in (0, 180):
            with at(rot=(0, 0, side)):
                for s in (-1, 1):
                    with at((s*.15, -.12, 0), UP):
                        lathe([(.115, -.0), (.1, .025), (.078, .012), (.07, .004), (0, .004)], ["xgumL:satin", "xgumL:satin", "xtape", "vink"], n=12)
        k = 0
        for i in range(150):                                          # sugar all over it
            a, q = i*2.39996, math.sqrt((i+.5)/150)*.5
            x, z = q*cos(a), q*sin(a)
            if min(math.hypot(x-.15, z), math.hypot(x+.15, z)) < .14 or any(math.hypot(x-bx, z-bz) < br+.05 for bx, bz, br in bite):
                continue
            k += 1
            pr([(.017*cos(t+i), .017*sin(t+i)) for t in (0, 1.57, 3.14, 4.71)], "vwhite:gloss" if i % 2 else "xgumL:gloss", x+u(-.015, .015), z+u(-.015, .015), -.1235, u(.6, 1.5)) if i % 5 else None
            if i % 4 == 0:
                with at(rot=(0, 0, 180)):
                    pr([(.022*cos(t+i), .022*sin(t+i)) for t in (0, 2.1, 4.2)], "vwhite:gloss", x if abs(x) < .3 else -abs(x), z, -.1235)
        for i in range(0, len(out), 2):
            x, z = out[i]
            l = math.hypot(x, z)
            if l > .5:
                ico((x*.985, u(-.07, .07), z*.985), .022, "vwhite:gloss", 1) if i % 4 == 0 else None


def gnome():
    plinth()
    w = "xcard:timber"
    lathe([(.4, H-.01), (.43, H+.02), (.43, H+.1), (.4, H+.13), (.2, H+.13)], w, n=14)
    lathe([(.2, H+.72), (.38, H+.72), (.4, H+.75), (.4, H+.83), (.37, H+.86), (0, H+.86)], w, n=14)
    spun([(.29, H+.13)]+[(.33 if i % 2 else .285, H+.15+.0685*i) for i in range(9)]+[(.29, H+.72)], ["xred:cloth", "xredD:cloth"]*6, lambda a, i, r, z: (r, z+.03*sin(rad(a))*(0 < i < 10)), 13)
    for a in (-14, 26):
        with at(rot=(0, 0, a)):
            W([(-.1, -.3, H+.2), (.0, -.345, H+.42), (.1, -.3, H+.64)], .036, "xred:cloth", 4)
    z = H+.95
    ico((0, -.03, z), (.075, .07, .085), "xred:cloth", 1)
    for s in (-1, 1):
        lo = curve([(0, -.03, z), (s*.2, -.03, z+.16), (s*.42, -.03, z+.24), (s*.53, -.03, z+.12), (s*.42, -.03, z-.02), (s*.2, -.03, z), (0, -.03, z)], 2)
        W(lo, .042, "xred:cloth", 4)
        W(curve([(0, -.06, z), (s*.2, -.2, z-.01), (s*.38, -.27, z-.1), (s*.47, -.25, z-.32), (s*.5, -.22, z-.5)], 2), .038, "xred:cloth", 4)
        C((s*.505, -.215, z-.56), .03, .13, "vsteel:satin", n=6, b=0)


def tornado():
    plinth()
    z = H
    lathe([(.37, z+.02), (.34, z+.07), (.15, z+.1), (0, z+.11)], ["xleafD", "xleafD", "xcard"], n=12)
    lathe([(.36, z), (.42, z+.07), (.42, z+.64), (.34, z+.78), (.3, z+.82), (.3, z+.9), (.33, z+.93)], "glass", n=14)
    lathe([(.25, z+.86), (.29, z+.94), (.31, z+1.1), (.28, z+1.13), (0, z+1.13)], "xcork:satin", n=12)
    fun = lambda a, i, r, q: (r*(1+.05*sin(rad(a*2+i*70))), q+.025*sin(rad(a+i*50)))
    prof = [(.03, .08), (.055, .14), (.05, .17), (.09, .24), (.08, .27), (.14, .34), (.125, .37), (.2, .44), (.18, .48), (.27, .55), (.24, .61), (.3, .67), (.2, .74), (0, .75)]
    with at((-.02, 0, z)):
        spun(prof, ["xcloud", "xcloudD"]*6+["xcloud"], fun, 11, angle=80)
        for i in range(6):                                            # clouds on top
            a = rad(60*i)
            ico((.22*cos(a), .22*sin(a), .64+.03*(i % 2)), (.1, .1, .075), "xcloud" if i % 2 else "xcloudD", 1)
    for x, y, q, s in ((.2, -.18, .2, .035), (-.24, -.12, .26, .03), (.26, .1, .4, .03), (-.2, .2, .36, .03)):
        box((x, y, z+q), (s, s, s*.5), "xwoodD", 0, (20, 40, x*300))
    T((0, 0, z+.86), .32, .02, "vrope:canvas", n=12, k=3)
    W([(.25, -.2, z+.86), (.33, -.32, z+.8), (.32, -.4, z+.7)], .014, "vrope:canvas", 4)
    with at((.33, -.42, z+.52), (4, 8, 14)):
        ico_warn(0, 0, .012, .225, "bang", "vink", "xyel", .025)


def octopus():
    plinth()
    p = [(-.12, 0, H+.02), (-.24, 0, H+.3), (-.27, 0, H+.62), (-.12, 0, H+.96), (.14, 0, H+1.13), (.36, 0, H+1.06), (.43, 0, H+.88), (.33, 0, H+.78), (.25, 0, H+.84)]
    r = [.33, .28, .235, .19, .145, .105, .075, .055, .04]
    f = S.join(S.path(p, r, k=.05), S.ball((.1, 0, H+.04), (.3, .3, .16)), k=.1)
    base = S.both(f, S.block((0, 0, H+1), (1.17, 1.1, 2.02), .01), k=.01)
    S.sculpt(base, (-.59, -.5, H-.01), (.58, .5, 1.6), "xtent:gloss", 396, 54)
    for x, z, s, a in ((-.1, .2, .165, 0), (-.29, .52, .14, -12), (-.19, .81, .115, -6), (.03, 1.04, .09, 0), (.26, 1.11, .062, 10)):
        y = S.touch(f, (x, -3, H+z), (0, 1, 0), 6)
        if y is None:
            continue
        with at((x, y[1]+(-.005 if s > .16 else .02), H+z), (90, 0, a*1.5)):
            lathe([(s, -.02), (s*.98, .045), (s*.8, .075), (s*.55, .068), (s*.45, .045), (0, .045)], ["xsuck:gloss", "xsuck:gloss", "xsuck:gloss", "xsuckD:gloss", "xsuckD:gloss"], n=12)


def frog():
    plinth()
    cz, r = H+.56, .58
    o = [(.1, .02)]+arcpts(r, 14, 348, 26)
    with at((0, .03, cz), (-4, 0, 0)):
        F(o, .05, "xlilyD:satin", (0, .03, 0), .015)
        for i in range(1, len(o)-1, 1):
            a, b_ = o[i], o[i+1]
            bm = bmesh.new()                                          # light and dark fields between its veins
            bm.faces.new([bm.verts.new((v[0]*.95+(.005), -.0225, v[1]*.95)) for v in ((.0, .0), b_, a)][::-1])
            bm.normal_update()
            if bm.faces[:][0].normal.y > 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
            emit(bm, "xlily:gloss" if i % 4 < 2 else "xleaf:gloss", 1)
        rim = [(x, -.02, z) for x, z in o[1:]]
        W(rim, .024, "xlily:satin", 4)
        ring_ = arcpts(.24, 25, 325, 14, (.08, .05))                  # where a mug stood
        scrib(ring_, .022, "xwoodD:satin", -.028)
        for x, z, s in ((-.3, .25, .05), (-.15, .42, .035), (-.42, .05, .03), (.3, -.3, .04)):
            ball((x, -.024, z), (s, .02, s), "xwispL:gloss", n=7)
    with at((-.26, -.2, H+.16), (38, 0, 0), 1.12):                         # its flower
        for n, l, a, m in ((7, .28, 20, "xgumL:satin"), (6, .2, 46, "xpinkP:satin")):
            for i in range(n):
                with at(rot=(0, 0, 360*i/n+(25 if n == 6 else 0))), at((.03, 0, .0), (0, -a, 0)):
                    bm = bmesh.new()
                    q = [bm.verts.new(v) for v in ((0, 0, 0), (l*.55, -.075, .025), (l, 0, .045), (l*.55, .075, .025), (l*.5, 0, .03))]
                    for t in ((0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)):
                        bm.faces.new([q[v] for v in t])
                    for g in list(bm.faces):
                        bm.faces.new([bm.verts.new(v.co-Vector((0, 0, .008))) for v in reversed(g.verts)])
                    emit(bm, m, 60)
        ball((0, 0, .07), (.07, .07, .05), "xsun:satin", n=8)


def grandma():
    plinth()
    x0, x1, z1, z0 = -.45, .3, 1.28, .62
    rows, n = [], 8                                                   # rows of stitches, red and cream
    cols = ["xyarnR:cloth"]*2+["xyarnW:cloth"]*2+["xyarnR:cloth"]*2+["xyarnW:cloth"]
    for i in range(7):
        z = z1-(z1-z0)*i/6.0
        rows.append([(x0+(x1-x0)*j/(n*2), -.02-.028*(j % 2)+.015*sin(i*1.2), z-.02*(j % 2)+.02*sin(j*.4)) for j in range(n*2+1)])
    for i in range(6):
        film([rows[i], rows[i+1]], cols[i], angle=10)
    film([[(p[0], p[1]+.012, p[2]) for p in (r[0], r[-1])] for r in rows], "xyarnR:cloth", (0, 1, 0))
    for j in range(6):                                                # fringe
        x = x0+.05+(x1-x0-.1)*j/5
        tube([(x, -.02, z0+.02), (x+.01, -.03, z0-.1), (x-.005, -.02, z0-.24)], [.03, .034, .02], ["xyarnR:cloth"], 4)
    for s in (1, -1):                                                 # two needles
        a, b_ = Vector((-s*.5-.03, -.03+.05*s, 1.25)), Vector((s*.5, -.03+.05*s, 1.45))
        W([tuple(a), tuple(b_)], [.014, .026], "xcard:wood", 6), ball(tuple(b_), .06, "xwood:wood", n=7)
    for j in range(6):
        T((x0+.07+.12*j, -.02, z1+.03+.016*j), .05, .022, "xyarnR:cloth", (0, 80, 0), 5, 3)
    c = (.28, -.17, H+.21)
    ball(c, .203, "xyarnW:cloth", n=7)
    yarn(c, .21, ["xyarnW:cloth", "xpaperD:cloth", "xyarnW:cloth"], 8, 9, .021, .0014)
    W(curve([(.42, -.1, H+.3), (.5, -.06, H+.55), (.44, -.03, H+.85), (.3, -.02, H+1.02)], 2), .022, "xyarnW:cloth", 4)
    W([(-.12, 0, H-.02), (-.12, .03, z1)], .02, BRASSD, 5)


def crocodile():
    plinth()
    f = S.path(curve([(.1, 0, H+.0), (.13, 0, H+.35), (.2, 0, H+.72), (.34, 0, H+1.08), (.45, 0, H+1.27)], 3), [float(v) for v in np.interp(np.linspace(0, 4, 13), range(5), [.33, .3, .235, .13, .045])], k=.05)
    f = S.both(f, S.block((0, 0, H+.99), (1.19, .9, 2.0), .01), k=.01)
    S.sculpt(f, (-.4, -.4, H-.01), (.6, .4, 1.6), "xtooth:satin", 400, 48, bands=[((0, 0, H+.13), (.1, 0, -1), "xtoothD:bone")])
    for pts in ([(.05, .1), (.08, .22), (.03, .32), (.07, .45)], [(.25, .12), (.22, .26), (.27, .36)], [(.3, .78), (.36, .86), (.44, .9)]):
        q = [stick(f, x, H+z, -3) for x, z in pts]
        W([(a, b_+.002, c) for a, b_, c in q], .009, "xwoodD", 3)
    with at((-.36, -.2, H-.02), (0, 4, 0)):                           # a very small toothbrush, larger than it says
        m = "xbrush:gloss"
        W(curve([(0, 0, .0), (.01, 0, .25), (-.0, 0, .45), (.02, 0, .62), (.02, 0, .7)], 2), [.05, .065, .07, .068, .06, .045, .035, .035, .05], m, 8)
        R((.02, 0, .66), (.13, .07, .32), m, .03, .015, seg=1)
        for i in range(5):
            for j in range(2):
                B((.02+(-.03+.06*j), -.085, .71+.058*i), (.05, .12, .05), "vwhite:satin" if (i+j) % 2 else "xnoodle:satin", 0)
        for i in range(3):
            pr(rect(.05, .016), "xleafD", .003, .2+.05*i, -.071)


def santa():
    plinth()
    def g(x, z):
        return -.02+.035*sin(x*9+z*4)*(.3+abs(x))+.03*sin(z*7-x*3)+.05*max(0, z-1.3)*6*(-1)+.04*max(0, x-.1)
    xs, zs = [-.52, -.36, -.18, 0, .16, .28], [H-.0, H+.2, H+.42, H+.66, H+.9, H+1.1, H+1.24, H+1.3]
    edge = lambda i, j: (.018*sin(j*3.7+i), .018*sin(i*2.9+j*2))
    rows = [[(x+edge(i, j)[0]+.02*sin(j), g(x, z)-(.1 if j == 7 else 0), z+edge(i, j)[1]-(.02 if j == 7 else 0)) for i, x in enumerate(xs)] for j, z in enumerate(zs)]
    sheet(rows, "xpaper:paper", .022, 20)
    for i in range(5):
        z = H+1.0-.18*i
        for a, b_ in (((-.36, z), (.14, z+.01)),):
            k = 6
            pts = [(a[0]+(b_[0]-a[0])*q/k, a[1]+(b_[1]-a[1])*q/k) for q in range(k+1)]
            for m, r_, dz, up in (("xwoodD", .012, lambda t: 0, .02), ("xred", .014, lambda t: -.05+.11*t, .026)):
                bm = bmesh.new()
                L = [(x, zz+dz(q/k)) for q, (x, zz) in enumerate(pts)]
                t_ = [bm.verts.new((x, g(x, zz)-up-.008, zz+r_)) for x, zz in L]
                l_ = [bm.verts.new((x, g(x, zz)-up-.008, zz-r_)) for x, zz in L]
                for q in range(k):
                    bm.faces.new((l_[q], l_[q+1], t_[q+1], t_[q]))
                emit(bm, m, 60)
    with at((.33, -.13, H-.02), (0, 7, 0)):                           # a candy cane
        path = [(0, 0, .09*i) for i in range(9)]+[(-.13+.13*cos(rad(a)), 0, .82+.13*sin(rad(a))) for a in (25, 60, 95, 130, 165, 195)]
        path = [(x+.04, y, z) for x, y, z in path]
        tube(path, .058, ["xred:gloss", "vwhite:gloss"], 8)


def rat():
    plinth()
    m, d = "xcheese:satin", "xcheeseD:satin"
    top = H+.56
    R((0, 0, H-.0), (1.06, .7, .56), m, .05, .03, seg=1)
    for x, z, r in ((-.28, .26, .12), (.14, .36, .1), (.33, .16, .065), (-.02, .12, .055), (-.44, .44, .05), (.42, .42, .045)):
        pr([(r*1.12*cos(2*pi*i/14), r*1.12*sin(2*pi*i/14)) for i in range(14)], "xcombL:satin", x, H+z, -.354), pr(disc(r, 14), d, x, H+z, -.358)
        pr([(x_*.84, z_*.84) for x_, z_ in disc(r, 12)], "xcrustD:satin", x+r*.1, H+z+r*.1, -.362)
    for s in (-1, 1):
        with at(rot=(0, 0, 90*s)):
            for x, z, r in ((.1, .3, .1), (-.16, .18, .06), (-.2, .42, .045)):
                pr(disc(r, 12), d, x, H+z, -.534), pr(disc(r*.8, 10), "xcrustD:satin", x+r*.1, H+z+r*.1, -.538)
    with at(rot=TOP):
        for x, z, r in ((-.3, -.1, .07), (.36, .15, .06), (-.1, .22, .05)):
            pr(disc(r, 10), d, x, z, -top-.004)
    with at(rot=AWAY):
        for x, z, r in ((-.25, .3, .1), (.2, .2, .08), (.38, .42, .05)):
            pr(disc(r, 12), d, x, H+z, -.354), pr(disc(r*.8, 10), "xcrustD:satin", x+r*.1, H+z+r*.1, -.358)
    with at((.08, .0, top+.2), (-4, -9, 0)):                          # the voucher
        o = []
        for s in (-1, 1):
            o += [(s*.38, -s*.15+s*.06*i*1.0) for i in ()]
        w, h = .4, .17
        o = [(-w, -h), (w, -h)]+[(w-(.035 if i % 2 else 0), -h+2*h*i/6) for i in range(1, 6)]+[(w, h), (-w, h)]+[(-w+(.035 if i % 2 else 0), h-2*h*i/6) for i in range(1, 6)]
        F(o, .03, PAPER, (0, .015, 0), .004)
        for side in (0, 180):
            with at(rot=(0, 0, side)):
                y = -.0185
                for zz in (-.12, .12):
                    pr(rect(.6, .012), "xwoodD", 0, zz, y)
                for xx in (-.3, .3):
                    pr(rect(.012, .25), "xwoodD", xx, 0, y)
                lines(0, .045, .42, 2, .075, "xwoodD", y, .01)
    W([(-.22, .06, top-.02), (-.22, .06, 1.54)], .016, BRASS, 5), ico((-.22, .06, 1.555), .035, BRASS, 1)
    sheet([[(-.21, .06, 1.52), (-.21, .06, 1.32)], [(-.05, .04, 1.47), (-.05, .04, 1.36)], [(.12, .07, 1.43), (.12, .07, 1.41)]], "xred:cloth", .016)


def portrait(x, z, y):
    """One of two faces that are quite the same."""
    pr(rect(.4, .46), "xface", x, z, y)
    pr([(-.16, -.23), (.16, -.23), (.14, -.12), (.05, -.08), (-.05, -.08), (-.14, -.12)], "xbadge", x, z, y-.004)
    pr([(-.05, -.08), (.05, -.08), (0, -.17)], "vwhite", x, z, y-.007)
    pr([(.115*cos(2*pi*i/12), .135*sin(2*pi*i/12)) for i in range(12)], "xskin:satin", x, z+.04, y-.01)
    for s in (-1, 1):
        pr(disc(.026, 6), "xskin:satin", x+s*.118, z+.03, y-.009)
    pr([(-.125, .03), (-.1, .1), (-.03, .085), (.04, .1), (.1, .07), (.125, .03), (.13, .12), (.08, .185), (0, .2), (-.08, .185), (-.13, .12)], "xhair", x, z+.03, y-.014)
    smile(x, z+.055, y-.015, .042, "vink")
    pr([(-.05, .0), (.05, .0), (.03, -.045), (-.03, -.045)], "xmouth", x, z-.01, y-.019), pr(rect(.07, .014, 0, -.007), "vwhite", x, z-.01, y-.022)


def doppelganger():
    plinth()
    with at((0, .02, H+.38), (-3, -4, 0)):
        FR(0, 0, 1.1, .74, .05, .09, "xbadge:gloss", .07, .02, 2)
        FR(0, -.01, .96, .58, -.03, .016, "vwhite:gloss", .03, .004, 1)
        for s in (-1, 1):
            portrait(s*.225, -.01, -.048)
        FR(0, .41, .34, .13, .03, .05, "xbadge:gloss", .04, .012, 1), pr(limb((-.07, 0), (.07, 0), .025, .025, 3), "vink", 0, .42, -.023)
        with at(rot=AWAY):
            FR(0, 0, .9, .54, -.045, .01, "xblueD:satin", .04, .003, 1), lines(0, .12, .6, 4, .09, "xwisp", -.0575, .01)
        T((0, -.0, .5), .05, .016, "vsteel:bare", (0, 90, 0), 9, 4), T((0, -.0, .59), .07, .016, "vsteel:bare", UP, 10, 4)
    band = curve([(.0, 0, H+.97), (.08, .0, H+1.14), (.26, .02, H+1.28), (.43, .03, H+1.2), (.5, .03, H+.98), (.5, .0, H+.78)], 3)
    other = curve([(.0, .02, H+.97), (.16, .06, H+1.08), (.3, .1, H+1.1), (.42, .1, H+.98), (.46, .06, H+.82), (.5, .0, H+.78)], 3)
    for pts in (band, other):                                         # the lanyard
        rows = []
        for i, p in enumerate(pts):
            rows.append([(p[0], p[1]-.065, p[2]), (p[0], p[1]+.065, p[2])])
        sheet(rows, [("xblue:cloth", "xblue:cloth", "xface:cloth")[i % 3] for i in range(len(rows)-1)], .016)


MODELS = {"Trophy"+n: f for n, f in dict(Bees=bees, Wizard=wizard, Devil=devil, Yeti=yeti, Brainrot=brainrot, Goose=goose, Teacher=teacher, Scarecrow=scarecrow, Snowman=snowman, Loafer=loafer, Tiger=tiger, Gingerbread=gingerbread, Gnome=gnome, Tornado=tornado, Octopus=octopus, Frog=frog, Grandma=grandma, Crocodile=crocodile, Santa=santa, Rat=rat, Doppelganger=doppelganger).items()}
