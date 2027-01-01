"""What the monsters of wave seven leave behind, on the same brass base as the other trophies. Front -Y. The dummy, the sock and the headphones are
seen in Concept_Monsters8_A.png, the key on the robot dog in Concept_Targets6_A.png. The peanut, the ticket and the badge follow their neighbours in
Concept_Depth_Models4.png."""
from depthkit import *  # noqa: F403

H = .24


def post(z, r=.045, m=None):
    lathe([(.16, H-.01), (.15, H+.04), (r*1.3, H+.07), (r, H+.1), (r, z)], m or BRASSD, n=10)


def baby():
    plinth()
    post(.84)
    with at((0, .06, 1.0), (-8, 0, 0)):
        shield = S.join(S.ball((-.24, 0, .06), (.3, .13, .29)), S.ball((.24, 0, .06), (.3, .13, .29)), S.ball((0, 0, -.06), (.28, .11, .24)), k=.12)
        S.sculpt(shield, (-.6, -.2, -.4), (.6, .2, .42), "ydummy:gloss", 220, 40)
        for s in (-1, 1):
            pr(disc(.055, 8), "ydummyD", s*.35, .08, -.118)
        ball((0, .26, .0), (.15, .24, .15), "xhoney:gloss", n=9)                       # the teat, boiled twice
        lathe([(.2, 0), (.19, .05), (.13, .08)], "ydummyD:gloss", (0, -.09, -.02), UP, n=12)
        ball((0, -.24, -.02), (.16, .15, .16), "xjade:gloss", n=10)
        with at((0, -.31, -.27), (80, 0, 0)):
            T((0, 0, 0), .25, .062, "xyel:gloss", n=18, k=6)
        drip = S.join(S.path([(.3, -.1, -.1), (.33, -.11, -.26), (.33, -.1, -.37)], [.07, .045, .06], k=.05), S.path([(.16, -.1, -.15), (.18, -.1, -.28)], [.05, .04], k=.05), k=.04)
        S.sculpt(drip, (.05, -.2, -.48), (.45, .0, 0), "xhoney:gloss", 90, 30)         # still sticky


def elephant():
    plinth()
    post(H+.1, .2)
    def cushion(p):
        x, y, z = p[:, 0]/.55, p[:, 1]/.42, (p[:, 2]-.5)
        e = np.maximum(np.abs(x), np.abs(y))
        pinch = 1-.13*(1-np.minimum(np.abs(x), np.abs(y))/np.maximum(e, 1e-6))*e*e
        x, y = x/pinch, y/pinch
        thick = .17*np.sqrt(np.clip((1-np.abs(x)**3)*(1-np.abs(y)**3), 0, 1))+.005-.07*np.exp(-(x*x*3+y*y*6))*(z > 0)
        return np.maximum((np.abs(z)-thick)*.8, np.maximum(np.abs(x), np.abs(y))*.42-.42)
    S.sculpt(cushion, (-.62, -.5, .28), (.62, .5, .74), "xcushion:velvet", 290, 46)
    for sx in (-1, 1):
        for sy in (-1, 1):
            c = (sx*.53, sy*.4, .49)
            ico(c, .05, "xtassel:cloth", 1)
            lathe([(.02, 0), (.045, -.05), (.05, -.13), (0, -.13)][::-1], "xtassel:cloth", (c[0]*1.02, c[1]*1.02, c[2]-.02), n=6)
    shell = S.join(S.ball((-.2, 0, .0), (.25, .2, .2)), S.ball((.21, 0, .03), (.22, .18, .18)), S.rod((-.2, 0, 0), (.2, 0, .02), .13, .13), k=.08)
    nut_ = lambda p: shell(p)+.014*np.cos(9*np.arctan2(p[:, 2], p[:, 1]))*np.cos(p[:, 0]*24)
    with at((0, -.02, .83), (0, -14, 18)):
        S.sculpt(nut_, (-.5, -.25, -.25), (.48, .25, .25), "ypeanut:leather", 366, 64)
        ico((.43, 0, .04), (.04, .035, .035), "ypeanutD:leather", 1)


def troll():
    plinth()
    with at((.0, .03, H+.52), (-7, 9, 0)):
        w, h, n = .5, .44, .09
        o = [(-w, -h), (w, -h), (w, -n), *[(w-n*sin(rad(a)), -n*cos(rad(a))) for a in (45, 90, 135)], (w, n), (w, h), (-w, h), (-w, n), *[(-w+n*sin(rad(a)), n*cos(rad(a))) for a in (45, 90, 135)], (-w, -n)]
        F(o, .06, "xpaper:paper", (0, .03, 0), .008)
        y = -.034
        with at(rot=(0, 0, 0)):
            for a, b_ in (((-.36, .36), (.36, .36)), ((-.36, -.36), (.36, -.36))):
                line(a, b_, .016, "ymoss", y)
            pr([(-.34, -.12), (.14, -.12), (.14, .1), (.04, .16), (-.1, .19), (-.24, .16), (-.34, .1)], "ytroll", 0, .02, y)          # the bridge
            pr([(.09*cos(rad(a)), .12*sin(rad(a))) for a in range(0, 181, 30)], "xpaper", -.1, -.1, y-.003)
            for z, x0, x1 in ((.08, -.31, -.2), (.08, .0, .1), (-.0, -.32, -.23), (-.0, .03, .11), (.14, -.15, -.05)):
                scrib([(x0, z), (x1, z)], .006, "xpaperD", y-.004)
            pr([(-.14, -.03), (.03, -.03), (.03, -.08), (.14, 0), (.03, .08), (.03, .03), (-.14, .03)], "xred", -.1, -.26, y)           # one way
            for i in range(9):                                                         # the stub, where it is torn off
                pr(rect(.014, .04), "xwoodD", .22, -.3+.075*i, y)
            pr(disc(.065, 10), "xwoodD", .33, .2, y), pr(disc(.05, 10), "ymoss", .34, .19, y-.003)
            for i, k in enumerate((.1, .14, .07)):
                scrib([(.33-k/2, -.1-.07*i), (.33+k/2, -.1-.07*i)], .01, "vink", y)
        with at(rot=AWAY):
            lines(0, .12, .6, 4, .09, "xpaperD", y, .01)
    stone = S.rough(S.join(S.ball((-.2, -.13, H+.07), (.14, .1, .1)), S.ball((.08, -.16, H+.05), (.1, .08, .07)), S.ball((.24, .02, H+.05), (.09, .09, .07)), k=.02), .01, .1)
    S.sculpt(stone, (-.4, -.3, H-.02), (.4, .2, H+.24), "xstoneA:stone", 150, 34)
    moss = S.rough(S.join(S.ball((-.23, -.13, H+.15), (.1, .08, .045)), S.ball((.27, .0, H+.11), (.06, .07, .035)), k=.01), .012, .06)
    S.sculpt(moss, (-.4, -.3, H+.06), (.4, .2, H+.24), "ymoss:cloth", 90, 36)


def crab():
    plinth()
    post(H+.16)
    pts = curve([(-.1, 0, 1.56), (-.11, 0, 1.3), (-.1, 0, 1.05), (-.08, 0, .82), (-.0, 0, .58), (.18, -.0, .46), (.38, .0, .47), (.5, 0, .5)], 3)
    n = len(pts)
    wide = np.interp(np.linspace(0, 1, n), [0, .05, .3, .5, .64, .78, .92, 1], [.21, .2, .18, .18, .22, .2, .17, .07])
    ms = ["xlinen:cloth", "ysock:cloth"]
    bm, rows = bmesh.new(), []
    P_, T_, X_ = kit.frames(pts)
    for p, t, r_ in zip(P_, T_, wide):
        p, t = Vector(p), Vector(t).normalized()
        x = Vector((0, 1, 0))
        y = t.cross(x)
        rows.append([bm.verts.new(p+x*r_*.62*cos(2*pi*i/10)+y*r_*sin(2*pi*i/10)) for i in range(10)])
    for j, (a, b_) in enumerate(zip(rows, rows[1:])):
        q = 1 if j in (4, 6) or j >= n-5 else 0
        for i in range(10):
            bm.faces.new((a[i], a[(i+1) % 10], b_[(i+1) % 10], b_[i])).material_index = q
    bm.faces.new(rows[0][::-1])
    bm.faces.new(rows[-1]).material_index = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ms, 70)
    with at((-.1, 0, 1.5)):
        lathe([(.215, -.06), (.235, -.05), (.235, .05), (.2, .065)], "xlinen:cloth", n=14, scale=(1, .66, 1)), lathe([(.2, .067), (0, .078)], "ysockD:cloth", n=14, scale=(1, .66, 1))
    heel = [(-.16, .56), (-.02, .42), (.06, .5), (-.02, .62), (-.14, .68)]
    for s in (-1, 1):                                                                  # a darned heel and a button eye from a game nobody remembers
        with at(rot=AWAY if s > 0 else (0, 0, 0)):
            k = -1 if s > 0 else 1
            pr([(k*a, b_) for a, b_ in heel], "ysock", 0, 0, -.137)
            for i in range(3):
                scrib([(k*(-.12+.05*i), .52+.01*i), (k*(-.07+.05*i), .6-.01*i)], .007, "xlinen", -.141)
    for x, z, a in ((.2, -.22, 10), (-.22, -.17, -30)):                                    # sand from its walk
        ico((x, z, H+.01), .035, "xsack:satin", 1)


def bat():
    plinth()
    post(1.39, .05)
    c = .92
    band = [(.45*cos(rad(a)), 0, c+.08+.52*sin(rad(a))) for a in range(-6, 187, 16)]
    W(band, .05, "ybat:gloss", 7)
    W([(x*.9, 0, c+.08+(z-c-.08)*.9) for x, _, z in band[3:-3]], .055, "xrub:leather", 6)
    R((0, 0, 1.38), (.3, .16, .05), BRASSD, .03, .01, seg=1)
    for s in (-1, 1):
        W([(s*.45, 0, c+.1), (s*.5, 0, c-.02)], .035, "vsteel:bare", 6)
        with at((s*.47, -.02, c-.14), (0, s*90, s*-16)):
            lathe([(.12, -.19), (.21, -.18), (.24, -.12), (.2, -.07)], "xrub:leather", n=14), lathe([(0, -.15), (.13, -.19)], "ybatD:cloth", n=12, inside=True)
            lathe([(.2, -.08), (.23, -.06), (.23, .0), (.19, .07), (.1, .1), (0, .1)], "ybat:chipped", n=14)
            lathe([(.1, .1), (.09, .115), (0, .12)], "vsteel:bare", n=10)
    for s in (-1, 1):                                                                  # two small ears, so that everybody knows whose they were
        F([(-.09, 0), (.09, 0), (s*.03, .17)], .05, "ybatD:cloth", (s*.24, .025, c+.53), .01, (0, s*24, 0))


def nutcracker():
    plinth(.4)
    r, z0, z1, n = .42, H+.0, H+.3, 10                                                 # a drum no bigger than a cup
    ring_ = lambda z, o: [Vector((r*sin(2*pi*(i+o)/n), -r*cos(2*pi*(i+o)/n), z)) for i in range(n)]
    lo, hi = ring_(z0, 0), ring_(z1, .5)
    for m, tri in (("xyel:chipped", [(lo[i], lo[(i+1) % n], hi[i]) for i in range(n)]), ("xred:chipped", [(hi[(i+1) % n], hi[i], lo[(i+1) % n]) for i in range(n)])):
        bm = bmesh.new()
        for t in tri:
            bm.faces.new([bm.verts.new(v) for v in t])
        emit(bm, m, 60)
    for z in (z0+.03, z1):
        T((0, 0, z), r, .035, BRASS, n=18, k=5)
    pr_top(r, z1+.015)
    z = z1+.02                                                                         # the key
    lathe([(.1, z), (.11, z+.03), (.07, z+.06), (.065, z+.42), (.1, z+.45), (.1, z+.5), (.07, z+.53), (.07, z+.58)], BRASS, n=10)
    for s in (-1, 1):
        with at((s*.24, 0, z+.76), UP):
            lathe([(.1, -.06), (.2, -.065), (.235, 0), (.2, .065), (.1, .06), (.1, -.06)], BRASS, n=16, angle=45)
    R((0, 0, z+.56), (.24, .13, .2), BRASS, .05, .02, seg=1)
    pr(rect(.1, .1), BRASSD, 0, z+.66, -.069), nut(0, z+.66, -.07, .03, BRASSD)


def pr_top(r, z, m="xpaper:paper"):
    with at((0, 0, z)):
        lathe([(r, 0), (0, .004)], m, n=16)


def noob():
    plinth()
    post(H+.14)
    with at((0, .03, H+.52), (-7, -6, 0)):
        FR(0, 0, 1.06, .8, .04, .08, "ynoob:gloss", .1, .02, 2)
        FR(0, -.07, .94, .5, -.035, .014, "vwhite:paper", .05, .004, 1)
        y = -.0505
        scrib([(-.32, .25), (-.32, .35)], .018, "vwhite", y+.008), scrib([(-.24, .25), (-.24, .35)], .018, "vwhite", y+.008), scrib([(-.32, .3), (-.24, .3)], .016, "vwhite", y+.008)        # HI
        scrib([(-.15, .25), (-.15, .35)], .018, "vwhite", y+.008)
        pr(disc(.07, 14), "xyel", .32, .3, y+.007), scrib([(.285, .29), (.32, .268), (.355, .29)], .008, "vink", y+.004)
        for s in (-1, 1):
            pr(disc(.01, 6), "vink", .32+s*.025, .315, y+.004)
        for z, w, hand in ((.06, .5, 3), (-.07, .56, 5)):                              # his name, spelled wrong twice
            pts = [(-.4+w*i/(hand*4), 0, z+.035*(1 if i % 2 else -1)*(1 if i % 3 else 1.5)) for i in range(hand*4+1)]
            scrib([(a, b_) for a, _, b_ in pts], .009, "vink", y)
            scrib([(-.43, z-.015), (-.1, z+.012), (-.36+w, z-.005)], .014, "xred", y-.003)
        scrib([(-.38, -.25), (-.38, -.15), (-.3, -.25), (-.3, -.15)], .013, "xblueD", y), pr([(q[0], q[1]) for q in disc(.04, 10)], "xblueD", -.21, -.2, y), pr(disc(.022, 8), "vwhite", -.21, -.2, y-.002)
        pr(disc(.04, 10), "xblueD", -.1, -.2, y), pr(disc(.022, 8), "vwhite", -.1, -.2, y-.002)
        scrib([(-.02, -.25), (-.02, -.15), (.05, -.165), (.05, -.195), (-.01, -.205), (.05, -.225), (.04, -.25), (-.02, -.25)], .011, "xblueD", y)
        scrib([(.12, -.26), (.44, -.24)], .008, "xblueD", y)
        FR(0, .43, .3, .13, .03, .09, STEELD, .03, .015, 1), pr(rect(.14, .03), "vink", 0, .43, -.063)
        with at(rot=AWAY):
            FR(0, .05, .5, .07, -.04, .03, "vsteel:bare", .03, .01, 1)
    with at((.4, -.16, H+.26), (0, 24, -16)):                                          # a coffee stain of a start: his first pencil
        lathe([(0, -.27), (.035, -.18), (.035, .2), (.04, .21), (.04, .26), (0, .27)], ["xface", "xyel:gloss", "vsteel:bare", "vsteel:bare", "xpinkP:rubber"], n=6)


MODELS = dict(TrophyBaby=baby, TrophyElephant=elephant, TrophyTroll=troll, TrophyGiantCrab=crab, TrophyBat=bat, TrophyNutcracker=nutcracker, TrophyNoob=noob)
