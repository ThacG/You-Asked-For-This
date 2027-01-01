"""The six finds of the cruise ship, after the lower row of assets/previews/Concept_Items_ZooCruise.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

MAHOG, OLD = "vmahog:oldpaint", "vbrassD:gilt"


def swan():
    """A napkin somebody folded with far too much time, on its saucer."""
    lathe([(0, .0), (.34, .0), (.37, .03), (.37, .05), (.62, .11), (.745, .175), (.755, .2), (.74, .205), (.6, .155), (.58, .15), (.36, .1), (0, .095)],
          ["vcream:ceramic"]*5+["vbrassY:gilt"]+["vnavy:gloss"]*2+["vbrassY:gilt"]+["vcream:ceramic"]*2, n=34, angle=50)
    c = "vlinen:cloth"
    crest = curve([(0, -.2, .3), (0, -.43, .5), (0, -.45, .76), (0, -.3, 1.0), (0, -.17, 1.2), (0, -.21, 1.36), (0, -.36, 1.42)], 2)
    n = len(crest)
    neck = S.path(crest, [.24-.15*min(1, (i/(n-1))**.6) for i in range(n)], .04)
    head = S.join(S.ball((0, -.38, 1.405), (.095, .15, .09)), S.rod((0, -.46, 1.37), (0, -.68, 1.19), .07, .012), k=.05)
    body = S.join(S.ball((0, -.1, .3), (.35, .42, .24)), S.ball((0, .2, .24), (.34, .36, .17)), k=.1)
    shape = S.join(S.join(neck, head, k=.03), body, k=.07)
    S.sculpt(lambda p: np.maximum(shape(p), .1-p[:, 2]), (-.5, -.8, .09), (.5, .7, 1.6), c, 1000, 100)
    for s in (-1, 1):                                                                # the folds run up the neck
        W([(s*(.1-.006*i), y-.07+.01*i, z) for i, (_, y, z) in enumerate(crest[1:-3])], [.006]+[.014]*(n-6)+[.006], c, 4)
    for k, (tip, out, low) in enumerate((((.2, 1.13), .05, .0), ((.5, .93), .15, .03), ((.66, .68), .26, .05))):   # a fan of three folds on each side
        for s in (-1, 1):
            y1, z1 = tip
            rows = []
            for i in range(6):                                                       # from the breast to the tip, folded along its middle
                t = i/5
                mid = (-.22+(y1+.22)*t, .2+(z1-.2)*t**.85)
                w = .25*(1-t)**.55*(1 if t < .99 else 0)+.004
                x = s*(.1+out*1.0*min(1, .55+t*.6))
                rows.append([(x*.72, mid[0]-w*.75, mid[1]+w*.55), (x+s*.085*(1-t), mid[0], mid[1]), (x*1.02, mid[0]+w*.95, mid[1]-w*.95+low)][::s])
            sheet(rows, c, .03, 35)
    sheet([[(x*(1-t)*.24, -.05+.45*t+abs(x)*.03, .35+.72*t) for x in (-1, 0, 1)] for t in (0, .33, .66, .97)], c, .035, 35)


def gong():
    w = MAHOG
    for s in (-1, 1):
        R((s*.66, .02, .09), (.2, .62, .17), w, .03, .02, seg=1)                      # feet with brass shoes
        with at((s*.66, 0, 0)):
            F([(-.345, .0), (-.17, .0), (-.17, .17), (-.24, .195), (-.32, .15), (-.35, .07)], .224, OLD, (-.112, 0, 0), .012, SIDE)
        for z in (.06,):
            ball((s*.66, -.35, .1), (.024, .012, .024), "vbrassY:gilt", n=6)
        B((s*.66, .05, .82), (.155, .155, 1.36), w, .022)
        R((s*.66, .05, 1.5), (.2, .2, .2), w, .05, .03, seg=2)
        with at((s*.66, -.055, 1.42), UP):
            lathe([(.05, 0), (.05, .012), (.03, .035), (0, .042)], "vbrassY:gilt", n=10, angle=60)
        B((s*.83, .05, 1.42), (.16, .13, .14), w, .035)
    B((0, .05, 1.42), (1.3, .13, .16), w, .022), B((0, .05, .24), (1.24, .11, .11), w, .018)
    with at((0, .0, .79), (90, 0, 0)):                                               # the gong: its rim is turned back, its heart is beaten out
        prof = [(.47, -.1), (.53, -.09), (.545, -.05), (.53, 0), (.49, .018), (.47, .012), (.38, .02), (.37, .012), (.27, .024), (.26, .016), (.165, .03), (.15, .03), (.125, .075), (.07, .105), (0, .115)]
        lathe(prof, ["vbronzeD:gilt", "vbronzeD:gilt", OLD, OLD, "vbronzeD:gilt", OLD, "vbronzeD:gilt", "vbrassY:gilt", "vbronzeD:gilt", "vbrassY:gilt", "vbronzeD:gilt", OLD, "vbrassY:gilt", "vbrassY:gilt"], n=36, angle=30)
        lathe([(0, -.03), (.48, -.03)], "vbronzeD:gilt", n=24, inside=True)
    for s in (-1, 1):
        link((s*.26, .03, 1.37), .1, .17, .02, "vrope:cloth", UP, 12, 5)
        W(curve([(s*.26, -.04, 1.24), (s*.27, -.06, 1.16), (s*.27, -.02, 1.1), (s*.27, .06, 1.13)], 2), .02, "vrope:cloth", 5)
    with at((.5, -.46, .0), (-15, 15, 0)):                                            # the mallet leans on the post
        lathe([(0, .0), (.06, .0), (.072, .04), (.055, .1), (.042, .2), (.045, .72), (.0, .73)], "vbrown:wood", n=10, angle=50)
        lathe([(.058, .66), (.07, .68), (.07, .72), (.05, .75)], "vcrimson:cloth", n=12, angle=50)
        ball((0, 0, .85), (.15, .15, .145), "vcream:cloth", n=12)


def lantern():
    b, g = OLD, "vbronzeD:gilt"
    lathe([(0, 0), (.5, 0), (.53, .03), (.53, .2), (.5, .22), (.5, .26), (.46, .285), (.42, .29)], [g, b, b, b, g, b, b], n=28, angle=35)
    ribs = []
    for i in range(7):                                                               # red glass in rings
        z = .3+.083*i
        ribs += [(.385, z), (.415, z+.02), (.415, z+.06), (.385, z+.08)]
    lathe(ribs, "vred:gloss", n=24, angle=50)
    for i in range(4):                                                               # and the flame behind it
        a = 90*i
        for r, m, lift in ((1.0, "vopalR:gloss", .034), (.66, "g_fire", .04), (.34, "g_warm", .046)):
            pts = [(a+22*r*math.sin(rad(q))*(1 if q > 90 or q < -90 else max(.25, 1-.55*abs(math.cos(rad(q))))), .56+.235*r*math.cos(rad(q))) for q in range(-180, 180, 30)]
            wrap(pts, lambda z: .385, m, lift, rings=1)
    lathe([(.42, .875), (.5, .89), (.54, .91), (.54, 1.0), (.5, 1.02), (.46, 1.03), (.47, 1.05), (.44, 1.14), (.3, 1.235), (.2, 1.26), (.19, 1.4), (.15, 1.43), (.1, 1.47), (0, 1.48)], [b, b, b, b, g, b, b, b, g, b, b, b, b], n=28, angle=35)
    for i in range(8):
        a = 45*i+22.5
        ca, sa = cos(rad(a)), sin(rad(a))
        W([(q*ca, q*sa, z) for q, z in ((.49, .25), (.555, .36), (.58, .58), (.555, .8), (.5, .92))], .026, b, 6)
        for q, z in ((.535, .11), (.545, .955)):
            ball((q*ca, q*sa, z), .032, "vbrassY:gilt", n=6)
        if i % 2 == 0:                                                               # holes that let the smoke out
            with at((.385*ca, .385*sa, 1.187), (0, 42, a)):
                C((0, 0, .0), .05, .014, "vink", b=0, n=10)
    T((0, 0, .58), .58, .026, b, n=28, k=6)
    for s in (-1, 1):
        with at((s*.2, 0, 1.36), (0, 90, 0)):
            C((0, 0, 0), .045, .06, "vbrassY:gilt", n=8)
    T((0, 0, 1.66), .2, .032, "vbrassY:gilt", UP, 20, 6)


def anchor():
    """Hand luggage: an anchor with a handle that pulls out, and two wheels."""
    iron, steel = "viron:carved", "vsteelL:bare"
    shank = S.join(S.block((0, 0, .72), (.25, .22, .95), .05), S.block((0, 0, .36), (.31, .24, .3), .06), k=.08)
    eye = S.cut(S.join(S.ball((0, 0, 1.24), (.25, .13, .19)), k=0), S.ball((0, 0, 1.25), (.135, .5, .082)), k=.03)
    arms = []
    for s in (-1, 1):
        arms.append(S.path([(0, 0, .2), (s*.28, 0, .22), (s*.5, 0, .36), (s*.62, 0, .62)], [.17, .145, .12, .085], .06))
        fl = S.both(S.ball((s*.63, 0, .68), (.24, .115, .24)), lambda p, s=s: np.maximum(np.abs((p[:, 0]-s*.6)*.94+s*(p[:, 2]-.9)*.3)-(.93-p[:, 2])*.62, .52-p[:, 2]+s*(p[:, 0]-s*.6)*.35), .03)
        arms.append(fl)
    shape = S.join(S.join(shank, eye, k=.06), *arms, k=.07)
    shape = S.join(shape, S.block((0, 0, .17), (.34, .25, .26), .07), k=.08)
    shape = S.rough(shape, .008, .1)
    edge = lambda p: "vbronzeD:bare" if (abs(p[0]) > .8 and p[2] > .6) or p[2] > .97 and abs(p[0]) < .3 and abs(abs(p[1])-.1) < .03 and math.sin(p[0]*40+p[2]*31) > .55 else None
    S.sculpt(shape, (-.95, -.22, .02), (.95, .22, 1.5), iron, 1350, 110, tone=edge)
    for s in (-1, 1):                                                                # wheels in their forks
        x = s*.38
        with at((x, -.03, .13), (0, 90, 0)):
            lathe([(0, -.05), (.08, -.05), (.125, -.045), (.135, -.02), (.135, .02), (.125, .045), (.08, .05), (0, .05)], ["vsteel:bare"]+["vink:rubber"]*5+["vsteel:bare"], n=16, angle=35)
        for q in (-1, 1):
            B((x+q*.072, -.03, .2), (.024, .15, .2), OLD, .008)
            with at((x+q*.084, -.03, .13), (0, q*90, 0)):
                lathe([(.03, 0), (.026, .014), (0, .018)], "vbrassY:gilt", n=8)
        B((x, -.03, .3), (.19, .18, .05), OLD, .012)
        x = s*.19                                                                    # the handle
        C((x, .03, 1.4), .05, .34, steel, n=10), C((x, .03, 1.55), .058, .05, "vsteelD:bare", n=10), C((x, .03, 1.7), .036, .34, steel, n=10)
        C((x, .03, 1.27), .062, .1, "vsteelD:bare", n=10)
    W(curve([(-.19, .03, 1.82), (-.2, .03, 1.92), (-.13, .03, 1.955), (0, .03, 1.96), (.13, .03, 1.955), (.2, .03, 1.92), (.19, .03, 1.82)], 2), .058, "vink:rubber", 8)
    W(curve([(.1, -.08, 1.17), (.13, -.15, 1.08), (.2, -.17, 1.02), (.27, -.17, .98), (.2, -.15, 1.04), (.12, -.1, 1.17)], 2), .014, "vrope:cloth", 4)    # its tag
    with at((.35, -.175, .78), (90, 0, 0)):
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
    R((0, 0, .2), (1.02, .3, .16), w, .03, .02, seg=1)
    for s in (-1, 1):                                                                # the cradle
        pts = [(-.34, 0), (-.2, 0), (-.16, .08), (.16, .08), (.2, 0), (.34, 0), (.3, .42), (.24, .44)]
        arc = [(.52*cos(rad(a)), Z+.52*sin(rad(a))) for a in (-54, -70, -90, -110, -126)]
        F(pts+[(y, z) for y, z in arc]+[(-.24, .44), (-.3, .42)], .15, w, (s*.47-.075, 0, 0), .012, SIDE)
    with at((0, -.152, .2), UP):
        R((0, 0, .004), (.36, .1, .016), OLD, .02, .0)
        for s in (-1, 1):
            ball((s*.15, 0, .014), .012, "vbrassY:gilt", n=6)
    with at((0, 0, Z), (0, 90, 0)):
        lathe([(0, -.79), (.36, -.79), (.45, -.76), (.5, -.68), (.505, -.5), (.505, .36), (.48, .52), (.38, .66), (.24, .74), (.175, .78), (.165, .98)], "glass", n=26, angle=80)
        lathe([(.165, .97), (.205, .97), (.215, 1.0), (.205, 1.04), (.165, 1.045)], "vglassC:gloss", n=18, angle=80)
        lathe([(0, .86), (.135, .86), (.155, 1.04), (.175, 1.06), (.18, 1.24), (.165, 1.265), (0, 1.27)], "vcork:stone", n=14, angle=50)
    sea = lambda x, y: .55+.03*math.sin(x*13+y*5)+.02*math.sin(y*17-x*6)
    rows = []
    for i in range(15):
        x = -.72+1.3*i/14
        half = math.sqrt(max(.001, .475**2-(sea(x, 0)-Z)**2))*(1 if -.66 < x < .42 else .8)
        rows.append([(x, half*t, sea(x, t*half)) for t in (-1, -.66, -.33, 0, .33, .66, 1)])
    sheet(rows, "vblue2D:gloss", .03, 50)
    lathe([(.0, -.7), (.43, -.68), (.47, -.5), (.475, .34), (.42, .46), (0, .48)], "vnavy:gloss", (0, 0, Z), (0, 90, 0), n=12, arc=96, start=-48)
    for i in range(13):                                                              # foam
        x = -.6+.085*i
        y = -.3+.1*math.sin(i*2.1)
        W([(x-.045, y, sea(x, y)+.02), (x, y-.02, sea(x, y)+.045), (x+.05, y+.01, sea(x+.05, y)+.02)], [.006, .015, .006], "vsnow:satin", 4)
    hull = [(-.42, .0, .17), (-.4, .1, .13), (-.28, .135, .07), (-.05, .14, .03), (.2, .12, .05), (.34, .06, .09), (.46, .0, .14)]
    with at((-.04, -.03, .56), (0, -4, 0)):                                          # the ship: hull, deck, three masts, sails
        for s in (-1, 1):
            sheet([[(x, s*y*f, z*g+h) for f, g, h in ((.18, 0, -.03), (.75, .0, .03), (1, .55, .09), (1.02, 1, .13))][::s] for x, y, z in hull], "vbrown:wood", .016, 50)
            sheet([[(x, s*(y*1.03+.008), z+h) for h in (.118, .14)][::s] for x, y, z in hull], "vhoney:wood", .014, 50)
            for i in range(6):
                C((-.29+.1*i, s*(.137 if 0 < i < 5 else .125), .11), .016, .012, "vink", (90, 0, 0), 0, 6)
        sheet([[(x, t*y*.95, z+.1) for t in (-1, 0, 1)] for x, y, z in hull], "vtan:wood", .014, 50)
        B((-.33, 0, .25), (.16, .16, .09), "vbrown:wood", .01)
        W([(.42, 0, .25), (.62, 0, .35)], [.014, .007], "vdark:wood", 5)
        cream = "vcream:cloth"
        for x, h, sails in ((-.24, .62, ((.27, .2, .15), (.46, .15, .13))), (.02, .76, ((.24, .27, .2), (.47, .22, .17), (.64, .14, .09))), (.24, .64, ((.26, .2, .17), (.46, .14, .13)))):
            W([(x, 0, .1), (x, 0, h)], [.016, .009], "vdark:wood", 6)
            for z, half, high in sails:                                              # full of wind, and there is none in there
                sheet([[(x+.018+.06*math.sin(pi*v)*(1-.3*u*u), u*half*(1-.16*v), z+high*v) for v in (0, .5, 1)] for u in (-1, -.5, 0, .5, 1)], cream, .012, 70)
                W([(x+.01, -half*.9, z+high), (x+.01, half*.9, z+high)], .009, "vdark:wood", 4)
        for p, q, r in (((.27, 0, .6), (.58, 0, .34), (.3, 0, .27)),):
            F([(p[0], p[2]), (r[0], r[2]), (q[0], q[2])][::-1], .012, cream, (0, .006, 0), 0)
        F([(.02, .76), (.02, .7), (-.1, .715), (-.07, .735), (-.1, .76)][::-1], .01, "vred:cloth", (0, .005, 0), 0)


def compass():
    g, d = GOLD, GOLDD
    with at((0, -.06, .02), (28, 0, 0)):
        with at((0, .0, .0)):
            lathe([(0, .0), (.5, .0), (.6, .05), (.645, .13), (.645, .29), (.665, .3), (.665, .35), (.645, .37), (.59, .37), (.565, .35), (.56, .27)], [d, d, g, g, d, g, g, g, d, d], n=40, angle=35)
            lathe([(.562, .27), (.53, .272), (.46, .272), (.45, .274), (0, .276)], ["vcream:satin", "vblue2E:satin", "vbrassY:gilt", "vblue2E:satin"], n=40, angle=30)
            for i in range(36):
                big = i % 9 == 0
                with at((0, 0, .277), (0, 0, 10*i)):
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
                    lathe([(0, -.12), (.3, -.11), (.52, -.07), (.63, -.01), (.655, .05), (.655, .085), (.62, .095), (.6, .07), (.56, .03), (.44, -.02), (.43, -.03), (.3, -.05), (.29, -.06), (0, -.08)], [g, d, g, g, g, g, d, g, g, d, g, d, g], n=40, angle=35)
            with at((0, -.66, .17), (90, 0, 0)):
                lathe([(.07, -.02), (.075, .03), (.05, .06), (.06, .1), (.05, .14), (0, .15)], g, n=12, angle=50)
    T((0, -.80, .17), .145, .034, g, (62, 0, 0), 20, 7)


if __name__ == "__main__":
    models({"CruiseRoll": swan, "CruiseLoud": gong, "CruiseGlow": lantern, "CruiseHeavy": anchor, "CruiseFragile": bottle, "CruiseTreasure": compass})
