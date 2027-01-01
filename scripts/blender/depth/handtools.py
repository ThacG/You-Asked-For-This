"""The hand tools, after assets/previews/Concept_Depth_Models2.png. They point away from whoever holds them, to +Y, and are held below the middle."""
from depthkit import *  # noqa: F403

GRIP = [(-.34, .02), (.0, .02), (-.04, -.12), (-.1, -.2), (-.09, -.28), (-.15, -.36), (-.14, -.44), (-.2, -.52), (-.2, -.6), (-.56, -.6), (-.56, -.5), (-.48, -.3)]


def handle(x=0, w=.26, dy=0, dz=0, s=1, m="xrub:rubber"):
    with at((x, dy, dz), scale=(1, s, s)):
        slab(GRIP, w, m, b=.035)
        slab([(-.53, -.56), (-.19, -.56), (-.17, -.64), (-.55, -.64)], w*1.08, "xironL:satin", b=.02)
        for q in (-1, 1):
            slab([(-.42, -.1), (-.2, -.1), (-.3, -.44), (-.48, -.44)], .012, "xiron:satin", q*(w/2+.004), .004)


def trigger(y, z, m=IRON, w=.1):
    slab([(y-.06, z), (y+.07, z), (y+.09, z-.14), (y+.15, z-.24), (y+.06, z-.25), (y-.02, z-.14)], w, m, b=.02)


def papernet():
    """Shoots paper that jams whatever it hits."""
    slab([(-.72, .06), (.42, .0), (.5, .1), (.5, .46), (.4, .56), (-.62, .5), (-.74, .38)], .52, JADE, b=.06, seg=2)
    handle(dy=-.1, dz=.08), trigger(.0, .04)
    for s in (-1, 1):
        for i in range(2):
            for j in range(2):
                slab([(-.5+.3*j, .25+.1*i), (-.26+.3*j, .262+.1*i), (-.26+.3*j, .3+.1*i), (-.5+.3*j, .288+.1*i)], .006, "vink", s*.263, 0)
        slab([(.34, .06), (.74, -.02), (.82, .06), (.82, .5), (.74, .56), (.34, .5)], .07, STEELD, s*.33, .02)
        for y, z in ((.7, .07), (.7, .43)):
            C((s*.38, y, z), .06, .05, "vsteel:bare", (0, 90, 0), .015, 8)
        C((s*.29, .2, .1), .045, .08, STEEL, (0, 90, 0), .012, 8)
    for y, z, r in ((.72, .07, .14), (.7, .44, .155), (.46, .46, .12)):
        C((0, y, z), r, .58, RUB, (0, 90, 0), .03, 14)
    for i in range(5):                                                # sheets on their way out
        a = -14+8*i
        with at((0, .62, .255+.004*(i-2)), (a, 0, (i-2)*3)):
            sheet([[(x, t, .05*t*t*(1 if i > 2 else -.5)+.012*sin(x*9+i)) for x in (-.25, 0, .25)] for t in (0, .3, .62-.03*(i % 2))], "vwhite:paper", .012)


def trap():
    """An open stapler that holds on to ankles."""
    def half(up):
        lo = [(-.66, 0), (.8, 0), (.84, .05), (.84, .13), (.78, .19), (-.5, .2), (-.66, .16)]
        hi = [(-.66, -.02), (-.4, -.1), (.76, -.06), (.86, .0), (.86, .12), (.74, .22), (.2, .29), (-.5, .24), (-.68, .14)]
        slab(hi if up else lo, .46, RED, b=.045, seg=2)
        z = -.1 if up else .2
        slab([(-.4, z-.04), (.74, z-.02), (.74, z+.05), (-.4, z+.05)], .3, STEELD, b=.012)
        for i in range(5):
            for q in (-1, 1):
                B((q*.11, .7-.14*i, z+(-.07 if up else .09)), (.11, .085, .15), "vsteel:bare", .03)
        zz = .1 if up else .1
        for q in (-1, 1):                                             # warning stripes on both flanks
            y0, y1, z0, z1 = (-.34, .44, .02, .17) if up else (-.3, .5, .05, .155)
            slab([(y0, z0), (y1, z0), (y1, z1), (y0, z1)], .012, "xyel:chipped", q*.232, .003)
            for i in range(4):
                a = y0+.04+i*(y1-y0)/4
                slab([(a, z0), (a+.08, z0), (a+.15, z1), (a+.07, z1)], .004, "vink", q*.24, 0)
    half(False)
    with at((0, -.5, .2), (27, 0, 0)), at((0, .5, .06)):
        half(True)
    for s in (-1, 1):
        slab([(-.68, .02), (-.34, .02), (-.34, .34), (-.5, .42), (-.68, .34)], .05, STEELD, s*.235, .015)
        C((s*.28, -.5, .25), .1, .06, "vsteel:bare", (0, 90, 0), .02, 12)
        spring((0, -.3, .2), .09, .14, 3, .018, "vsteel", 6)


def glove():
    """A boxing glove on a spring in a small yellow box."""
    R((0, -.42, .02), (.5, .62, .46), YEL, .05, .035)
    for s in (-1, 1):
        for y in (-.66, -.18):
            for z in (.09, .41):
                with at((s*.25, y, z), (0, 90*s, 0)):
                    lathe([(.035, 0), (.03, .014), (0, .02)], "vsteel:bare", n=6)
        slab([(-.6, .17), (-.26, .17), (-.26, .33), (-.6, .33)], .01, "xivory:satin", s*.254, .003)
        for i in range(3):
            slab([(-.55+.1*i, .18), (-.5+.1*i, .18), (-.44+.1*i, .25), (-.5+.1*i, .32), (-.55+.1*i, .32), (-.49+.1*i, .25)], .004, "vink", s*.261, 0)
    handle(dy=-.24, dz=.08, s=.94), trigger(-.14, .04, "xred:gloss")
    with at((0, -.14, .25), (-90, 0, 0)):
        lathe([(.17, 0), (.17, .05), (.11, .06), (.11, .0)], STEELD, n=12)
        spring((0, 0, .03), .125, .36, 4, .026, "vsteel:bare", 8)
    with at((0, .2, .25), (-90, 0, 0)):
        lathe([(.0, 0), (.15, 0), (.19, .03), (.19, .17), (.16, .2)], "xredD:leather", n=14)
    g = S.join(S.ball((0, .56, .27), (.27, .28, .27)), S.ball((0, .72, .2), (.25, .2, .2)), S.rod((0, .3, .25), (0, .5, .26), .16, .24), k=.12)
    thumb = S.path([(.2, .36, .36), (.27, .55, .4), (.2, .75, .37)], [.08, .105, .1], k=.04)
    S.sculpt(S.join(g, thumb, k=.015), (-.36, .25, -.08), (.44, 1.0, .62), "xred:gloss", 520, 54)


def cracker(m, m2, tips):
    """One paper cracker along Y with torn ribbons at both ends."""
    with at(rot=(90, 0, 0)):
        lathe([(.1, -.5), (.165, -.46), (.165, .46), (.1, .5)], m, n=12)
        for s in (-1, 1):
            lathe([(.1, .5), (.05, .56), (.11, .66)][::s] if s > 0 else [(.11, -.66), (.05, -.56), (.1, -.5)], m, n=8)
            lathe([(.168, s*.38-.03), (.168, s*.38+.03)], "xtassel:gilt", n=12)
            T((0, 0, s*.56), .06, .026, "xtassel:cloth", n=7, k=3)
            for i in range(5):
                a = rad(72*i+20)
                d = Vector((cos(a), sin(a), 0))
                p = [d*.05+Vector((0, 0, s*.56)), d*.15+Vector((0, 0, s*.72)), d*(.17+.05*(i % 2))+Vector((0, 0, s*(.86+.07*(i % 3))))]
                t = Vector((-d.y, d.x, 0))*.035
                sheet([[tuple(q-t), tuple(q+t)] for q in p], tips[i % len(tips)], .01)
    for i, (a, y) in enumerate(((0, -.22), (0, .2), (115, -.05), (-115, .05), (180, .25), (180, -.25))):
        with at((0, y, 0), (0, a, 0)):
            flat(star(5, .1, .045, 90+17*i), m2, lambda x, q: .174-.18*abs(x))


def crackers():
    tips = ["xgum:paper", "xwisp:paper", "xtassel:paper"]
    with at((0, 0, .17), (0, 0, 38)):
        cracker("xblue:paper", "xtassel:gilt", tips)
    with at((0, 0, .3), (0, 0, -38)):
        cracker("xgum:paper", "xtassel:gilt", tips[::-1])
    R((0, 0, .1), (.19, .44, .39), "xtassel:cloth", .05, .03)
    with at((0, 0, .48), scale=(1.15, 1, .62)):
        bow((0, 0, -.02), .26, "xtassel:cloth", True, .075)


def squeaky():
    """A rubber duck that lies on its belly with a loudspeaker in its side."""
    with at(rot=AWAY):
        form = S.join(S.ball((0, .16, .28), (.33, .44, .27)), S.ball((0, -.42, .47), (.245, .25, .24)), S.rod((0, -.05, .34), (0, -.36, .42), .2, .17), S.rod((0, .48, .28), (0, .74, .46), .15, .07), k=.07)
        wing = [S.join(S.ball((s*.27, .1, .42), (.08, .25, .13), (-14, 0, 0)), S.rod((s*.27, .2, .45), (s*.27, .42, .53), .08, .03), k=.06) for s in (-1, 1)]
        S.sculpt(S.join(form, *wing, k=.03), (-.5, -.8, -.02), (.5, .95, .8), "xduck:gloss", 700, 52)
        see(form, .125, .55, .054, 7)
        blush(form, .17, .43, .035, .026)
        bill((0, -.62, .43), .15, open_=32, wide=1.25, n=6)
        pr(disc(.1, 8), "xmouth", 0, .41, -.66)
        for s in (-1, 1):
            with at((s*.33, .15, .3), (0, 90*s, 0)):
                lathe([(.16, -.06), (.16, .03), (.13, .05), (.125, .025), (0, .025)], [BRASSD, BRASS, BRASS, BRASSD, BRASSD], n=14)
                for i in range(6):
                    flat([(.078*cos(rad(60*i))+.028*cos(rad(60*j)), .078*sin(rad(60*i))+.028*sin(rad(60*j))) for j in range(6)], "vink", lambda *_: .036)
                flat(disc(.024, 6), "vink", lambda *_: .036)
        with at((-.38, .15, .12)):                                    # the ring to pull
            B((.02, 0, .03), (.03, .05, .1), BRASS, .008)
            T((0, 0, -.06), .085, .018, BRASS, (0, 90, 0), 11, 4)


MODELS = dict(ToolNet=papernet, ToolTrap=trap, ToolGlove=glove, ToolCrackers=crackers, ToolDuck=squeaky)
