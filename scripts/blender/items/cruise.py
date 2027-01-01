"""The six finds of the cruise ship, after the lower row of assets/previews/Concept_Items_ZooCruise.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

MAHOG, OLD = "vmahog:oldpaint", "vbrassO:aged"


def swan():
    """A napkin somebody folded with far too much time, on its saucer."""
    lathe([(0, .0), (.34, .0), (.37, .05), (.62, .11), (.745, .175), (.755, .2), (.74, .205), (.6, .155), (.58, .15), (.36, .1), (0, .095)],
          ["vcream:ceramic"]*4+["vbrassY:gilt"]+["vnavy:gloss"]*2+["vbrassY:gilt"]+["vcream:ceramic"]*2, n=32, angle=50)
    c = "vlinen:cloth"
    crest = curve([(0, -.2, .28), (0, -.43, .48), (0, -.45, .76), (0, -.3, 1.0), (0, -.17, 1.2), (0, -.21, 1.36), (0, -.36, 1.42)], 2)
    n = len(crest)
    neck = S.path(crest, [.22-.13*min(1, (i/(n-1))**.6) for i in range(n)], .04)
    head = S.join(S.ball((0, -.38, 1.405), (.095, .15, .09)), S.rod((0, -.46, 1.37), (0, -.68, 1.19), .07, .012), k=.05)
    shape = S.join(S.join(neck, head, k=.03), S.ball((0, -.08, .26), (.28, .38, .2)), k=.07)
    S.sculpt(lambda p: np.maximum(shape(p), .1-p[:, 2]), (-.5, -.8, .09), (.5, .7, 1.6), c, 900, 100)
    for s in (-1, 1):                                                                # a hem runs up each side of the neck
        W([(s*(.17-.009*i), y-.02, z) for i, (_, y, z) in enumerate(crest[1:-3])], [.012]+[.03]*(n-6)+[.012], c, 5)
    for k, (tip, out, wide) in enumerate((((.34, 1.24), .08, .2), ((.58, 1.0), .18, .23), ((.7, .68), .29, .25))):   # three folds on each side fan out from the breast
        for s in (-1, 1):
            a = Vector((-.32, .22+.03*(2-k)))
            d = Vector(tip)-a
            q = Vector((-d.y, d.x)).normalized()
            rows = []
            for t, w in ((0, .15), (.3, .7), (.66, 1), (.83, .6), (1, .03)):
                m = a+d*t
                x = s*(.12+(out-.04)*min(1, t*1.6)+.03)
                up, low = m+q*wide*w, m-q*wide*w*1.05
                rows.append([(x-s*.05*w, up.x, max(.12, up.y)), (x+s*.05*w, m.x, max(.12, m.y)), (x-s*.03*w, low.x, max(.12, low.y))][::s])
            sheet(rows, c, .035, 20)
    sheet([[(x*(1-t)*.24, -.05+.55*t+abs(x)*.03, .35+.9*t) for x in (-1, 0, 1)] for t in (0, .33, .66, .95)], c, .035, 20)


def gong():
    w = MAHOG
    for s in (-1, 1):
        R((s*.66, .02, .09), (.2, .62, .17), w, .03, .02, seg=1)                      # feet with brass shoes
        P([(-.345, .0), (-.17, .0), (-.17, .18), (-.24, .2), (-.32, .15), (-.35, .07)], .224, OLD, (s*.66-.112, 0, 0), SIDE, .012)
        B((s*.66, .05, .82), (.155, .155, 1.36), w, .022)
        R((s*.66, .05, 1.5), (.2, .2, .2), w, .05, .03, seg=2)
        with at((s*.66, -.055, 1.42), UP):
            lathe([(.05, 0), (.05, .012), (.03, .035), (0, .042)], "vbrassY:gilt", n=10, angle=60)
        B((s*.83, .05, 1.42), (.16, .13, .14), w, .035)
    B((0, .05, 1.42), (1.3, .13, .16), w, .022), B((0, .05, .24), (1.24, .11, .11), w, .018)
    with at((0, .0, .79), (90, 0, 0)):                                               # the gong: its rim is turned back, its heart is beaten out
        prof = [(.5, -.1), (.555, -.09), (.57, -.05), (.555, 0), (.5, .018), (.49, .012), (.4, .02), (.392, .014), (.3, .024), (.292, .018), (.18, .03), (.165, .03), (.135, .085), (.07, .125), (0, .135)]
        lathe(prof, ["vbronzeD:aged"]*2+[OLD]*2+["vbronzeD:aged", OLD, "vbronzeD:aged", OLD, "vbronzeD:aged", OLD, "vbronzeD:aged", OLD, "vbrassD:aged", "vbrassD:aged"], n=36, angle=30)
        lathe([(0, -.03), (.48, -.03)], "vbronzeD:gilt", n=24, inside=True)
    for s in (-1, 1):
        link((s*.26, .03, 1.37), .1, .17, .02, "vbear:cloth", UP, 12, 5)
        W(curve([(s*.26, -.04, 1.24), (s*.27, -.06, 1.16), (s*.27, -.02, 1.1), (s*.27, .06, 1.13)], 2), .02, "vbear:cloth", 5)
    with at((.24, -.52, .0), (-12, 27, 0)):                                            # the mallet leans on the post
        lathe([(0, .0), (.06, .0), (.072, .04), (.055, .1), (.042, .2), (.045, .72), (.0, .73)], "vbrown:wood", n=10, angle=50)
        lathe([(.058, .66), (.07, .68), (.07, .72), (.05, .75)], "vcrimson:cloth", n=12, angle=50)
        ball((0, 0, .85), (.15, .15, .145), "vcream:cloth", n=12)


def lantern():
    b, g, y = OLD, "vbronzeD:aged", "vbrassD:aged"
    lathe([(0, 0), (.5, 0), (.53, .03), (.53, .2), (.49, .22), (.49, .26), (.42, .29)], [g, b, b, b, g, b], n=24, angle=35)
    ribs = [(.4, .29)]
    for i in range(6):                                                               # red glass in rings
        z = .3+.097*i
        ribs += [(.385, z), (.425, z+.05)]
    lathe(ribs+[(.385, .885)], "vred:gloss", n=20, angle=20)
    for i in range(4):                                                               # and the flame behind it
        a = 90*i
        for r, m, lift in ((1.0, "vopalR:gloss", .045), (.68, "g_fire", .05), (.36, "g_warm", .055)):
            pts = [(a+22*r*math.sin(rad(q))*(1 if q > 90 or q < -90 else max(.25, 1-.55*abs(math.cos(rad(q))))), .56+.235*r*math.cos(rad(q))) for q in range(-180, 180, 45)]
            wrap(pts, lambda z: .385, m, lift, rings=1)
    lathe([(.42, .875), (.54, .9), (.54, 1.0), (.47, 1.02), (.47, 1.06), (.44, 1.14), (.3, 1.235), (.2, 1.26), (.19, 1.4), (.1, 1.46), (0, 1.47)], [b, b, b, g, b, b, b, g, b, b], n=24, angle=35)
    for i in range(8):
        a = 45*i+22.5
        ca, sa = cos(rad(a)), sin(rad(a))
        W([(q*ca, q*sa, z) for q, z in ((.49, .24), (.565, .4), (.575, .74), (.5, .93))], .026, b, 5)
        for q, z in ((.53, .11), (.54, .95)):
            with at((q*ca, q*sa, z), (0, 90, a)):
                lathe([(.036, 0), (.026, .02), (0, .026)], y, n=6, angle=80)
        if i % 2 == 0:                                                               # holes that let the smoke out
            with at((.385*ca, .385*sa, 1.187), (0, 34, a)):
                C((0, 0, .0), .055, .014, "vink", b=0, n=8)
    T((0, 0, .58), .585, .026, b, n=24, k=5)
    T((0, 0, 1.65), .2, .032, y, UP, 18, 6)


def anchor():
    """Hand luggage: an anchor with a handle that pulls out, and two wheels."""
    iron, steel = "vironW:iron", "vsteelL:bare"
    def arm(s, a0, a1, w0, w1, r=.66, z=.82):
        out = [((r+w0+(w1-w0)*t)*cos(rad(a0+(a1-a0)*t)), z+(r+w0+(w1-w0)*t)*sin(rad(a0+(a1-a0)*t))) for t in (0, .25, .5, .75, 1)]
        ins = [((r-w0-(w1-w0)*t)*cos(rad(a0+(a1-a0)*t)), z+(r-w0-(w1-w0)*t)*sin(rad(a0+(a1-a0)*t))) for t in (1, .75, .5, .25, 0)]
        pts = [(s*x, q) for x, q in out+ins]
        return pts if s > 0 else pts[::-1]
    for s in (-1, 1):
        F(arm(s, -94, -8, .17, .1), .22, iron, (0, .11, 0), .055)
        pts = [(.42, .64), (.46, .58), (.9, .5), (.94, .56), (.8, 1.06), (.74, 1.06)][::-1]
        F([(s*x, z) for x, z in pts][::-s], .3, iron, (0, .15, 0), .05)
    F([(-.16, .1), (0, .02), (.16, .1), (.17, .34), (.115, 1.06), (-.115, 1.06), (-.17, .34)], .26, iron, (0, .13, 0), .05)
    F([(-.24, .36), (-.14, .2), (.14, .2), (.24, .36), (.12, .48), (-.12, .48)], .25, iron, (0, .125, 0), .05)
    W([(.2*cos(rad(a)), 0, 1.17+.135*sin(rad(a))) for a in range(-90, 283, 12)], .078, iron, 8)
    for s in (-1, 1):                                                                # wheels in their forks
        x = s*.36
        with at((x, -.17, .13), (0, 90, 0)):
            lathe([(0, -.055), (.08, -.055), (.125, -.045), (.135, 0), (.125, .045), (.08, .055), (0, .055)], ["vsteel:bare"]+["vink:rubber"]*4+["vsteel:bare"], n=16, angle=35)
        for q in (-1, 1):
            B((x+q*.078, -.15, .2), (.026, .15, .22), OLD, .008)
            with at((x+q*.09, -.17, .13), (0, q*90, 0)):
                lathe([(.034, 0), (.026, .016), (0, .02)], "vbrassD:aged", n=7)
        B((x, -.15, .31), (.2, .18, .05), OLD, .012)
        x = s*.19                                                                    # the handle
        C((x, .05, 1.4), .05, .4, steel, n=10), C((x, .05, 1.59), .06, .05, "vsteelD:bare", n=10), C((x, .05, 1.74), .036, .34, steel, n=10)
    W(curve([(-.19, .05, 1.86), (-.2, .05, 1.96), (-.13, .05, 1.995), (0, .05, 2.0), (.13, .05, 1.995), (.2, .05, 1.96), (.19, .05, 1.86)], 2), .058, "vink:rubber", 8)
    W(curve([(.14, -.06, 1.1), (.16, -.15, 1.06), (.22, -.17, 1.0), (.29, -.17, .95), (.2, -.16, 1.02), (.12, -.1, 1.1)], 2), .014, "vbear:cloth", 4)    # its tag
    with at((.36, -.175, .76), (90, 0, 0)):
        with at(rot=(0, 0, 12)):
            P([(-.13, -.2), (.13, -.2), (.13, .1), (.07, .18), (-.07, .18), (-.13, .1)], .024, "vcream:paper", b=.004)
            lathe([(.034, .024), (.034, .03), (.016, .03)], "vred:satin", (0, .12, 0), n=10)
            T((0, -.06, .026), .058, .01, "vbrown:satin", n=14, k=4)
            for i in range(4):
                with at((0, -.06, .027), (0, 0, 45*i)):
                    B((0, 0, 0), (.19, .012, .008), "vbrown:satin", 0)


def bottle():
    w = MAHOG
    Z = .78
    R((0, 0, .2), (.94, .3, .17), w, .03, .02, seg=1)
    for s in (-1, 1):                                                                # the cradle
        arc = [(.515*cos(rad(a)), Z+.515*sin(rad(a))) for a in (-54, -72, -90, -108, -126)]
        P([(-.38, 0), (-.2, 0), (-.15, .07), (.15, .07), (.2, 0), (.38, 0), (.35, .43)]+arc+[(-.35, .43)], .17, w, (s*.5-.085, 0, 0), SIDE, .016)
    with at((0, -.152, .2), UP):
        R((0, 0, .004), (.4, .11, .016), "vbrassD:aged", .02, .0)
        for s in (-1, 1):
            ball((s*.165, 0, .014), .013, "vbrassY:gilt", n=6)
    with at((0, 0, Z), (0, 90, 0)):
        lathe([(0, -.79), (.36, -.79), (.47, -.74), (.505, -.62), (.505, .36), (.48, .52), (.38, .66), (.24, .74), (.175, .78), (.165, .98)], "glass", n=24, angle=80)
        lathe([(.165, .95), (.21, .96), (.22, 1.0), (.21, 1.04), (.165, 1.045)], "vglassC:gloss", n=18, angle=80)
        lathe([(0, .86), (.135, .86), (.155, 1.04), (.18, 1.06), (.185, 1.25), (.165, 1.275), (0, 1.28)], "vcork:stone", n=14, angle=50)
    sea = lambda x, y: .6+.03*math.sin(x*13+y*5)+.02*math.sin(y*17-x*6)
    top, low = [], []
    for i in range(13):
        x = -.72+1.24*i/12
        r = .45 if 0 < i < 12 else .38
        half = math.sqrt(r*r-(.6-Z)**2)
        e = math.degrees(math.atan2(half, Z-.6))
        top.append([(x, half*t, sea(x, t*half)) for t in (-1, -.6, -.2, .2, .6, 1)])
        low.append([(x, r*sin(rad(e*t)), (Z-r*cos(rad(e*t)) if 0 < i < 12 else .6) if abs(t) < 1 else sea(x, t*half)) for t in (1, .5, 0, -.5, -1)])
    sheet(top, "vblue2D:gloss", .015, 50), sheet(low, "vnavy:gloss", .012, 60)
    for i in range(12):                                                              # foam
        x = -.62+.092*i
        y = -.31+.07*math.sin(i*2.1)
        W([(x-.05, y, sea(x-.05, y)+.01), (x, y-.02, sea(x, y)+.04), (x+.06, y+.01, sea(x+.06, y)+.01)], [.008, .022, .008], "vsnow:satin", 4)
    hull = [(-.46, .0, .2), (-.44, .1, .16), (-.3, .135, .08), (-.05, .14, .03), (.2, .12, .05), (.36, .06, .1), (.5, .0, .16)]
    with at((-.06, -.05, .6), (0, -4, 0)):                                           # the ship: hull, deck, three masts, sails
        for s in (-1, 1):
            sheet([[(x, s*y*f, z*g+h) for f, g, h in ((.18, 0, -.05), (.8, .1, .0), (1, .6, .07), (1.02, 1, .13))][::s] for x, y, z in hull], "vbrown:wood", .016, 50)
            for h0, h1, m in ((.118, .145, "vhoney:wood"), (.02, .04, "vdark:wood")):
                sheet([[(x, s*(y*1.03+.01), z+h) for h in (h0, h1)][::s] for x, y, z in hull], m, .014, 50)
            for i in range(5):
                C((-.27+.115*i, s*.142, .145), .022, .014, "vink", (90, 0, 0), 0, 6)
        sheet([[(x, t*y*.95, z+.1) for t in (-1, 0, 1)] for x, y, z in hull], "vtan:wood", .014, 50)
        W([(.46, 0, .27), (.68, 0, .38)], [.014, .007], "vdark:wood", 5)
        cream, (dx, dy) = "vcream:cloth", (.86, -.5)
        for x, h, sails in ((-.27, .64, ((.24, .17, .17), (.44, .13, .14))), (.02, .75, ((.2, .21, .22), (.45, .16, .17))), (.29, .6, ((.25, .14, .2),))):
            W([(x, 0, .1), (x, 0, h)], [.016, .009], "vdark:wood", 5)
            for z, half, high in sails:                                              # full of wind, and there is none in there
                sheet([[(x+u*half*(1-.2*v)*dx+b*.45, u*half*(1-.2*v)*dy-b-.014, z+high*v) for u in (-1, 0, 1) for b in (.06*math.sin(pi*v)*(1-.4*u*u),)] for v in (0, .5, 1)], cream, .012, 70)
                W([(x-half*.9*dx, -half*.9*dy-.01, z+high), (x+half*.9*dx, half*.9*dy-.01, z+high)], .01, "vdark:wood", 4)
        F([(.3, .58), (.33, .3), (.64, .37)], .012, cream, (0, .006, 0), 0)
        F([(.02, .8), (-.12, .76), (-.08, .735), (-.12, .71), (.02, .7)][::-1], .012, "vred:cloth", (0, .006, 0), 0)


def compass():
    g, d = "vbrassD:aged", OLD
    W([(0, .47, .49), (0, .62, .03)], .03, d, 6), B((0, .63, .015), (.3, .07, .03), d, .01)          # a leg folds out behind it
    with at((0, -.06, .31), (28, 0, 0)):
        with at((0, .0, .0)):
            lathe([(0, .0), (.5, .0), (.6, .05), (.645, .13), (.645, .29), (.665, .3), (.665, .35), (.645, .37), (.59, .37), (.565, .35), (.56, .27)], [d, d, g, g, d, g, g, g, d, d], n=32, angle=35)
            lathe([(.562, .27), (.53, .272), (.46, .272), (.45, .274), (0, .276)], ["vcream:satin", "vblue2E:satin", "vbrassY:gilt", "vblue2E:satin"], n=32, angle=30)
            for i in range(24):
                big = i % 6 == 0
                with at((0, 0, .277), (0, 0, 15*i)):
                    B((0, .497, 0), (.016 if big else .009, .05 if i % 3 == 0 else .03, .006), "vcream:satin", 0)
            for k, l, w_, z in ((4, .3, .07, .278), (4, .43, .09, .284)):             # the rose, light and dark on each point
                for i in range(k):
                    with at((0, 0, z), (0, 0, 90*i+(45 if l < .4 else 0))):
                        P([(0, 0), (w_*.72, w_*.72), (0, l)], .012, "vcream:satin", b=0), P([(0, 0), (0, l), (-w_*.72, w_*.72)], .012, "vsteelD:satin" if l < .4 else "vbrassD:satin", b=0)
            with at((0, 0, .315), (0, 0, -52)):                                       # the needle points at the buffet
                P([(0, .46), (-.055, .04), (.055, .04)], .016, "vred:gloss", b=0), P([(0, .3), (-.046, .0), (.046, .0)], .026, "vbrassY:gilt", b=0), P([(-.05, 0), (0, -.44), (.05, 0)], .02, "vbrassY:gilt", b=0)
                lathe([(.075, -.02), (.08, .02), (.05, .045), (0, .05)], g, n=14, angle=50)
            C((0, .645, .36), .05, .36, d, (0, 90, 0), .01, 10)                       # hinge
            for x in (-.13, 0, .13):
                C((x, .645, .36), .058, .1, g, (0, 90, 0), .01, 10)
            with at((0, .66, .38), (88, 0, 0)):                                       # the lid stands open
                with at((0, .64, 0)):
                    lathe([(0, -.12), (.3, -.11), (.52, -.07), (.63, -.01), (.655, .05), (.655, .085), (.62, .095), (.6, .07), (.56, .03), (.44, -.02), (.43, -.03), (.3, -.05), (.29, -.06), (0, -.08)], [g, d, g, g, g, g, d, g, g, d, g, d, g], n=32, angle=35)
            with at((0, -.64, .17), (90, 0, 0)):
                lathe([(.07, -.02), (.075, .03), (.05, .06), (.06, .1), (.05, .14), (0, .15)], g, n=12, angle=50)
    T((0, -.97, .09), .15, .034, g, (22, 0, 0), 18, 6)


if __name__ == "__main__":
    models({"CruiseRoll": swan, "CruiseLoud": gong, "CruiseGlow": lantern, "CruiseHeavy": anchor, "CruiseFragile": bottle, "CruiseTreasure": compass})
