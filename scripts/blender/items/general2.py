"""General items after assets/previews/Concept_Items_General2.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *


def cake():
    red, X, D, H = "vred:chipped", .56, .42, 1.45
    B((0, D-.04, H/2), (2*X, .1, H), red, .02)
    for s in (-1, 1):
        B((s*(X-.05), 0, H/2), (.1, 2*D, H), red, .03)
    for z in (.05, H-.05):
        B((0, 0, z), (2*X, 2*D, .1), red, .03)
    for s in (-1, 1):                                                               # the door
        B((s*(X-.09), -D-.02, H/2), (.2, .09, H-.02), red, .025)
    for z in (.13, H-.13):
        B((0, -D-.02, z), (2*X-.36, .09, .25), red, .02)
        for k in (-1, 0, 1):
            F([(-.1+k*.22, z-.06), (0+k*.22, z-.06), (.09+k*.22, z+.06), (-.01+k*.22, z+.06)], .012, "white", (0, -D-.058, 0), 0)
        for s in (-1, 1):
            C((s*.47, -D-.07, z), .04, .03, "steel", UP, .01, 8)
            B((s*.47, -D-.087, z), (.05, .006, .012), "ink", 0, (0, 40, 0))
    for z in (.42, 1.02):
        C((-X+.02, -D-.07, z), .035, .2, "chrome", n=8, b=.01)
        B((-X+.09, -D-.07, z), (.1, .02, .18), "chrome", .006)
    for x, w in ((-.12, .07), (.04, .03)):                                            # a full pane would hide the cake
        F([(x-.2, .3), (x-.2+w, .3), (x+.2+w, 1.15), (x+.2, 1.15)], .008, "glass", (0, -D-.01, 0), 0)
    B((0, D-.1, H/2), (.9, .02, 1.2), "vcrimson:velvet", 0)
    R((0, 0, .1), (.88, .7, .09), "vcrimson:velvet", .06, .03)
    slice_ = [(-.36, -.2), (.3, -.3), (.36, -.1), (.36, .12), (.28, .24)]
    grow = lambda k: [(x*k, y*k) for x, y in slice_]
    P(slice_, .17, "vtan:food", (0, -.02, .19), b=.015), P(grow(1.02), .05, "vpink:gloss", (0, -.02, .35), b=.015)
    P(slice_, .17, "vtan:food", (0, -.02, .39), b=.015), P(grow(1.06), .08, "vpink:gloss", (0, -.02, .54), b=.03, seg=2)
    for t, l in ((.06, .1), (.22, .17), (.38, .09), (.54, .15), (.7, .08), (.86, .16)):
        x, y = -.37+.68*t, -.215-.1*t
        W([(x, y-.022, .58), (x, y-.025, .56-l*.6), (x, y-.022, .56-l)], [.045, .042, .03], "vpink:gloss", 6)
    for x, y, c in ((-.2, -.13, "blue"), (-.08, -.2, "yellow"), (.05, -.08, "orange"), (.12, -.22, "blue"), (-.05, -.02, "yellow")):
        B((x, y, .625), (.05, .02, .02), c+":plastic", .004, (0, 0, x*900))
    for x, y in ((.27, -.12), (.3, .03), (.25, .13)):
        ball((x, y, .64), (.07, .07, .06), "snow:food", n=8)
    C((.06, -.06, .74), .042, .24, "white:plastic", n=8, b=.008)
    for z in (.67, .74, .81):
        T((.06, -.06, z), .041, .014, "vred:gloss", (18, 0, 0), 8, 4)
    lathe([(0, .85), (.035, .88), (.04, .93), (.018, 1.0), (0, 1.05)], "g_fire", (.06, -.06, 0), n=8, angle=80)
    x = X+.03                                                                       # the hammer in case of emergency
    B((X+.01, -.12, 1.16), (.03, .2, .26), "gunmetal", .01)
    T((x+.03, -.12, 1.14), .05, .016, "brass", (0, 90, 90), 8, 4)
    chain([(x+.05, -.12, 1.07-.085*i) for i in range(6)], .035, "chrome", .014, 6, 4)
    with at((x+.07, -.12, .56), (0, 0, -90)):
        C((0, 0, .02), .036, .22, "woodL", n=8), C((0, 0, -.27), .05, .4, "ink:rubber", n=8, b=.02)
        for z in (-.36, -.27, -.18):
            T((0, 0, z), .05, .012, "ink:rubber", (0, 0, 0), 8, 4)
        B((0, 0, .15), (.16, .12, .12), "steel", .02), C((.13, 0, .15), .07, .12, "steel", (0, 90, 0), .02, 10)
        W([(-.05, 0, .16), (-.15, 0, .165), (-.24, 0, .1)], [.055, .045, .018], "steel", 6)


def suggestions():
    m = "vblue:chipped"
    for x in (-.5, .5):
        for y in (-.32, .32):
            C((x, y, .06), .085, .12, "ink:rubber", n=10, b=.02, r2=.1)
    B((0, 0, .57), (1.24, .9, .92), m, .035, seg=2)
    lid, hole = kit._box((1.36, 1.02, .2)), kit._box((.86, .34, .5))
    bevel(lid, .035, 1)
    with at((0, 0, 1.1)):
        emit(carve(lid, [(hole, 0)]), m, 30)
    B((0, 0, 1.035), (1, .5, .01), "ink:plastic", 0)
    for i in range(12):                                                             # nobody has ever emptied it
        x = -.36+.066*i
        with at((x, (-.09, .08, 0)[i % 3], 1.08), (u(-16, 12), (i-5.5)*7+u(-9, 9), u(-40, 40))):
            w, h = u(.14, .2), u(.3, .46)
            c = ("ceramic:paper", "bone:paper", "paper:paper")[i % 3]
            sheet([[(-w, .06, -.05), (0, -.04, -.05), (w, .06, -.05)], [(-w, .06, h*u(.6, 1)), (0, -.04, h*1.05), (w, .06, h*u(.5, .9))]], c, .016, 20)
    y = -.47
    B((0, y, .93), (.2, .05, .3), "steel", .015), B((0, y-.025, .86), (.07, .06, .14), "gunmetal", .01)
    for x in (-.07, .07):
        for z in (.85, 1.03):
            C((x, y-.03, z), .016, .02, "gunmetal", UP, .004, 6)
    W(arcpts(.075, 0, 180, 6) and [(.075*cos(rad(a)), y-.05, .74+.1*sin(rad(a))) for a in range(0, 181, 30)], .024, "chrome", 6)
    for s in (-1, 1):
        C((s*.075, y-.05, .71), .024, .1, "chrome", n=6, b=0)
    R((0, y-.06, .4), (.3, .13, .3), "vgold:gilt", .04, .025, seg=2)
    F([(px, pz+.57) for px, pz in disc(.035, 8)], .012, "ink", (0, y-.122, 0), 0), F([(-.014, .47), (.014, .47), (.01, .56), (-.01, .56)], .012, "ink", (0, y-.122, 0), 0)
    hub, web, y = (.2, .64), "ceramic:cloth", -.455                                  # the spider moved in and out again
    ends = [(.13, .97), (.36, .99), (.6, .95), (.61, .66), (.59, .36), (.36, .3), (.16, .4)]
    for e in ends:
        W([(hub[0], y, hub[1]), (e[0], y+.004, e[1])], .0075, web, 4, caps=False)
    for t in (.3, .52, .74, .93):
        p = [(hub[0]+(e[0]-hub[0])*t, hub[1]+(e[1]-hub[1])*t) for e in ends]
        line = []
        for a, b_ in zip(p, p[1:]):
            line += [(a[0], y-.002, a[1]), ((a[0]+b_[0])/2*.94+hub[0]*.06, y, (a[1]+b_[1])/2*.94+hub[1]*.06)]
        W(line+[(p[-1][0], y, p[-1][1])], .0065, web, 3, caps=False)


def coffee():
    r, cz = .57, .53
    wall = lambda z, k=1: k*math.sqrt(max(0, r*r-(z-cz)**2))
    lathe([(wall(z), z) for z in (.1, .2, .35, .53, .7, .85, .97, 1.03)][4:], "glass", n=22, angle=80)
    k, top = 1, .72
    depth = lambda q: top-.42*max(0, 1-q/.5)**2.2-(.0 if q > .1 else .05)
    down = [.53, .5, .42, .33, .24, .16, .09, .04]
    lathe([(0, 0), (.27, 0)]+[(wall(z, k), z) for z in (.12, .22, .36, .53, .7)]+[(q, depth(q)) for q in down]+[(0, .1)],
          ["vcoffee:gloss"]*(6+5)+["vcoffee:gloss", "ink", "ink", "ink"], n=22, angle=80)
    for a0, c, w in ((0, "vcrema", .03), (72, "vbrown", .022), (130, "vcrema", .024), (190, "vbrown", .03), (250, "vcrema", .03), (310, "vbrown", .02)):
        pts = []
        for i in range(10):
            q = .5-.044*i
            a = rad(a0+34*i)
            pts.append((q*cos(a), q*sin(a), depth(q)+.004))
        W(pts, [w*(1-.075*i) for i in range(10)], c+":gloss", 4)
    for a0 in (-150, -85, -20, 45, 120):
        zs = [.71-.055*i for i in range(9)]
        W([((wall(z)+.002)*cos(rad(a0+15*i)), (wall(z)+.002)*sin(rad(a0+15*i)), z) for i, z in enumerate(zs)], [.03*(1-.1*i) for i in range(9)], "vbrown:gloss", 4)
    for i in range(12):
        a = rad(i*31)
        ico((.515*cos(a), .515*sin(a), top-.01), .022+.012*(i % 3), "vcrema:gloss", 1)
    lathe([(.29, .99), (.335, .98), (.35, 1.0), (.35, 1.12), (.33, 1.14), (.28, 1.14)], ["chrome", "vgold:gilt", "vgold:gilt", "vgold:gilt", "vgold:gilt"], n=20)
    bm = bmesh.new()                                                                 # collar with a spout
    rings = []
    n = 20
    for z, q, pull in ((1.13, .3, 0), (1.22, .27, .02), (1.38, .33, .14), (1.42, .335, .19), (1.41, .3, .17), (1.3, .25, .06), (1.26, .0, 0)):
        rings.append([bm.verts.new((q*cos(rad(360*i/n))-pull*max(0, -cos(rad(360*i/n)))**4*1.3, q*sin(rad(360*i/n))*(1-.25*pull), z+pull*.35*max(0, -cos(rad(360*i/n)))**4)) for i in range(n)])
    for a, b_ in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
    emit(bm, "ink:plastic", 50)
    flat = [(-1, -.65), (1, -.65), (1, .65), (-1, .65)]
    W(soft([(.24, 0, 1.33), (.55, 0, 1.38), (.86, 0, 1.34), (.9, 0, .95), (.8, 0, .5)], .16, 3), [.08]*9+[.09, .085], "ink:plastic", section=[(-.7, -1), (.7, -1), (1, -.6), (1, .6), (.7, 1), (-.7, 1), (-1, .6), (-1, -.6)], angle=50)
    T((0, 0, 1.03), .325, .02, "vgold:gilt", n=20, k=4)


def parachute():
    with at(scale=(.95, .95, 1.14)):
        base = S.join(S.block((0, 0, .5), (1.24, .74, .98), .3), S.block((0, -.1, .3), (1.34, .8, .5), .24), k=.2)
        def quilt(p):
            a = p[:, 0]+p[:, 1]*.0
            b_ = p[:, 2]
            s = np.where(np.abs(p[:, 0]) > .52, p[:, 1]+.4, a)
            g = np.minimum(np.abs(np.sin((s+b_)*pi/.34)), np.abs(np.sin((s-b_)*pi/.34)))
            return base(p)+.05-.1*np.sqrt(np.clip(g*1.6, 0, 1))
        S.sculpt(quilt, (-.75, -.6, 0), (.75, .5, 1.1), "vgold:satin", 1500, 150)
        leather, gold = "vbrown:leather", "vgoldD:gilt"
        band = [(-1, -.22), (1, -.22), (1, .22), (-1, .22)]
        def strap(pts, w=.075, m=leather):
            W(pts, w, m, section=band, angle=40)
        for s in (-1, 1):
            x = s*.33
            strap(soft([(x, .1, 1.02), (x, -.3, .98), (x, -.47, .72), (x, -.55, .3), (x, -.5, .03)], .12, 2))
            for y, z, rot in ((-.475, .64, 14),):
                with at((x, y-.045, z), (-rot, 0, 0)):
                    W(soft([(-.1, 0, -.1), (.1, 0, -.1), (.1, 0, .1), (-.1, 0, .1)], .03, 1, True), .02, gold, 5, closed=True), C((0, 0, 0), .014, .18, gold, (0, 90, 0), 0, 5)
            strap(soft([(s*.4, .3, .98), (s*.46, .46, 1.12), (s*.58, .58, .95), (s*.6, .56, .5), (s*.5, .36, .12)], .15, 2), .07)
            C((s*.6, .58, .55), .05, .06, gold, (0, 90, 90), .01, 8)
        W([(-.3, -.515, .52), (.3, -.515, .52)], .06, leather, section=[(-.22, -1), (.22, -1), (.22, 1), (-.22, 1)], angle=40)
        B((0, -.55, .5), (.1, .03, .22), "steel:cloth", .008)
        loop = [(-.12, .1), (.12, .1), (.17, .16), (.05, .33), (-.05, .33), (-.17, .16)]
        W(soft([(x, -.6, z) for x, z in loop], .05, 2, True), .032, "vred:gloss", 6, closed=True)
        B((0, -.585, .36), (.05, .04, .1), "vred:gloss", .01)
    rows = []                                                                        # the silk that wanted out
    for z, r, t in ((1.05, .3, 0), (1.2, .23, .3), (1.35, .27, .55), (1.5, .33, .8), (1.66, .24, 1)):
        rows.append([((r*(1+.42*(-1)**k*(.4+.6*t)))*cos(rad(k*36))+.1*t*t, .66*r*(1+.42*(-1)**k*(.4+.6*t))*sin(rad(k*36)), z+(.1*sin(k*2.1+1)*t+(.13 if k == 2 else 0)*t)) for k in range(10)])
    loft(rows, "vgold:satin", 60)


def parking():
    n = 30
    out = [((1.22+.1*sin(i*2.7)+.07*sin(i*5.1))*cos(rad(i*360/n))*(1+.1*abs(sin(rad(i*720/n)))), (.93+.08*sin(i*3.3)+.05*sin(i*4.7))*sin(rad(i*360/n))*(1+.1*abs(sin(rad(i*720/n))))) for i in range(n)]
    out = [(x*(1+.035*(-1)**i), y*(1+.05*(-1)**(i//2))) for i, (x, y) in enumerate(out)]
    tar = "charcoal:stone"
    P(out, .16, tar, (0, 0, .2), b=.035)
    P([(x*.93, y*.93) for x, y in out], .12, "trunkD:soil", (0, 0, .1), b=.02)
    P([(x*.84, y*.84) for x, y in out], .12, "trunkD:soil", (0, 0, 0), b=.02)
    for i in range(34):
        j = int(i*n/34) % n
        k = u(.9, .99)
        ico((out[j][0]*k, out[j][1]*k, u(.07, .2)), (u(.1, .17), u(.1, .17), u(.07, .11)), ("trunkD:stone", "charcoal:stone", "greyrockD:stone")[i % 3], 1, .3, 1.4, (i*40, i*70, 0), flat=True, seed=i)
    z, w = .358, "ceramic:concrete"
    P([(-.98, -.62), (.9, -.62), (.9, -.5), (-.86, -.5), (-.86, .5), (-.98, .5)], .014, w, (0, 0, z), b=0)
    P(star(5, .34, .14, 100), .014, w, (.2, 0, z), b=0)
    for line in ([(.95, .1), (.7, .02), (.62, -.2), (.5, -.32)], [(-.5, .55), (-.42, .3), (-.6, .12), (-.5, -.1)], [(.5, .75), (.62, .5), (.5, .34)]):
        for a, b_ in zip(line, line[1:]):
            P(limb(a, b_, .014, .009, 2), .008, "ink:rubber", (0, 0, z-.002), b=0)
    with at((-.55, .52, .36), (0, 0, 12)):
        B((0, 0, .02), (.32, .26, .05), "rust" if False else "copper:rust", .012)
        for x in (-.11, .11):
            for y in (-.08, .08):
                C((x, y, .05), .025, .03, "steel", b=.006, n=6)
        W(soft([(0, 0, .02), (0, 0, .3), (.13, -.02, .46), (.13, 0, .75)], .08, 2), .055, "steel:rust", 8)
        with at((.12, -.06, .86), (6, 5, 0)):
            R((0, .03, -.17), (.78, .055, .36), "steel", .05, .015, seg=2)
            B((0, -.008, .01), (.72, .02, .3), "vblue:chipped", .01)
            text("RESERVED", (0, -.02, .012), .125, "white:paint", depth=.008, fine=1)
            for s in (-1, 1):
                C((s*.325, -.02, .12), .018, .015, "chrome", UP, 0, 6)
    for i in range(3):
        with at((-.33+.05*i, .62, .36), (0, -25+25*i, 40*i)):
            lathe([(.02, 0), (0, .16)], "leafB:leaf", n=3)


def printer():
    cush = S.join(S.block((0, 0, .21), (2.06, 1.74, .4), .2), S.block((0, 0, .24), (1.7, 1.4, .46), .2), k=.25)
    puffy = lambda p: cush(p)+.03*np.abs(np.sin(p[:, 0]*3.1+1.6))*np.abs(np.sin(p[:, 1]*3.4+1.6))*(p[:, 2] > .2)
    S.sculpt(puffy, (-1.15, -1, 0), (1.15, 1, .5), "vcrimson:velvet", 700, 90)
    W(soft([(-1.02, -.86, .2), (1.02, -.86, .2), (1.02, .86, .2), (-1.02, .86, .2)], .25, 3, True), .035, "vgold:cloth", 6, closed=True)
    for x in (-1, 1):
        for y in (-1, 1):
            with at((x*1.0, y*.84, .0)):
                lathe([(0, 0), (.09, 0), (.07, .14), (.035, .17), (.06, .21), (.035, .26), (0, .27)], "vgold:cloth", n=8)
    iv, tr = "vivory:satin", "vgold:gilt"
    z = .43
    R((0, .06, z), (1.7, 1.0, .5), iv, .1, .02, seg=2)
    R((0, .06, z+.5), (1.74, 1.04, .05), tr, .11, .012, seg=2)
    R((0, .06, z+.54), (1.7, 1.0, .32), iv, .12, .1, seg=2, bseg=2)
    B((0, -.44, z+.27), (1.06, .03, .36), "ink:plastic", .01)
    with at((0, -.62, z+.1), (4, 0, 0)):                                            # one perfect sheet
        B((0, 0, 0), (.98, .5, .04), tr, .012), B((0, -.25, .03), (.98, .05, .08), tr, .012)
        for s in (-1, 1):
            B((s*.47, 0, .03), (.05, .5, .08), tr, .012)
        B((0, .05, .045), (.76, .56, .018), "snow:paper", .003)
    with at((-.1, -.445, z+.72), (-12, 0, 0)):
        R((0, .03, -.14), (.5, .06, .28), tr, .04, .012, seg=2), B((0, -.003, 0), (.41, .02, .2), "ink:plastic", .004)
        F(limb((-.1, .0), (-.03, -.065), .024, .024, 2), .014, "g_mint", (0, -.01, 0), 0), F(limb((-.03, -.065), (.11, .07), .024, .024, 2), .016, "g_mint", (0, -.009, 0), 0)
    C((.33, -.455, z+.7), .06, .04, tr, (78, 0, 0), .012, 12)
    for s in (-1, 1):
        for k in range(4):
            B((s*.855, .2, z+.18+.06*k), (.02, .3, .025), "charcoal:plastic", 0)
    with at((0, .36, z+.82), (-14, 0, 0)):
        for s in (-1, 1):
            B((s*.46, 0, .2), (.09, .07, .48), tr, .015), B((s*.55, 0, .03), (.08, .1, .2), "gunmetal", .015)
        B((0, .03, .2), (.86, .02, .44), iv, .006), B((0, -.005, .26), (.8, .02, .52), "snow:paper", .003)


def weekend():
    g = "glass"
    lathe([(.6, .44), (.6, 1.06), (.55, 1.2), (.45, 1.29), (.45, 1.36)], g, n=22, angle=60)
    T((0, 0, 1.38), .47, .04, "vorange:satin", n=22, k=6)
    lathe([(.47, 1.42), (.49, 1.45), (.47, 1.5)], "chrome", n=22), lathe([(.47, 1.5), (.38, 1.53), (0, 1.53)], g, n=18)
    T((0, 0, 1.3), .465, .018, "chrome", n=22, k=5)
    lathe([(0, 0), (.47, 0), (.57, .04), (.605, .12), (.605, .28), (.605, .43), (.56, .43), (0, .39)], ["vsea:gloss", "vsea:gloss", "vsea:gloss", "vsea:gloss", "vaqua:gloss", "snow:ceramic", "vsea:gloss"], n=22)
    for i in range(7):
        a = rad(i*51)
        W([(.49*cos(a+t), .49*sin(a+t), .43+.012*sin(t*18)) for t in (0, .13, .26)], .012, "snow:ceramic", 4)
    lathe([(.42, .385), (.4, .405), (.36, .4)], "snow:ceramic", n=16), lathe([(.38, .39), (.3, .45), (.18, .485), (0, .5)], "beach:sand", n=14, angle=80)
    trunk = curve([(-.16, .02, .42), (-.2, .02, .62), (-.17, .02, .8), (-.08, .0, .96)], 3)
    W(trunk, [.05-.0022*i for i in range(len(trunk))], "trunk:palm", 7)
    for i in range(1, len(trunk)-1, 2):
        T(trunk[i], .046, .01, "trunkD:palm", n=7, k=3)
    for i in range(7):
        a, l = rad(i*51.4+10), .3+.05*(i % 2)
        c, s = cos(a), sin(a)
        rows = []
        for t, w, d in ((0, .03, 0), (.3, .075, .055), (.65, .07, .02), (1, .012, -.13)):
            rows.append([(-.08+c*l*t-s*w*k, c*w*k+s*l*t, .96+d-.035*abs(k)) for k in (-1, 0, 1)])
        sheet(rows, "vlime:leaf" if i % 2 else "vgreen:leaf", .012, 50)
    for x, y in ((-.05, -.05), (-.12, -.04), (-.06, .05)):
        ico((x, y, .93), .038, "olive" if False else "kelpL:plastic", 1)
    with at((.08, -.12, .455), (0, 0, 28), .92):                                      # deck chair
        for s in (-1, 1):
            W([(s*.1, -.13, .02), (s*.1, .13, .25)], .013, "woodL", 4), W([(s*.115, .11, .0), (s*.115, -.1, .13)], .013, "woodL", 4)
        line = [(-.12, .1), (-.03, .055), (.05, .1), (.13, .255)]
        for i in range(5):
            a, b_ = -.095+i*.038, -.095+(i+1)*.038
            sheet([[(a, y, z), (b_, y, z)] for y, z in line], "vred:canvas" if i % 2 == 0 else "snow:canvas", .012)
    W([(.24, .06, .42), (.21, .06, .8)], .013, "woodL", 5)
    with at((.21, .06, .8), (0, -6, 0)):
        for i in range(8):
            a = [rad(45*i), rad(45*i+45)]
            sheet([[(.02*cos(q), .02*sin(q), .02) for q in a], [(.12*cos(q), .12*sin(q), -.01) for q in a], [(.2*cos(q), .2*sin(q), -.075) for q in a]], "vred:canvas" if i % 2 else "snow:canvas", .012)
        ico((0, 0, .03), .018, "vred:gloss", 1)
    ico((-.25, -.16, .42), (.06, .05, .04), "stone:stone", 1, .3, flat=True)
    ball((.25, .02, 1.12), .11, "g_warm", n=14), C((.25, .02, 1.36), .006, .3, "chrome", b=0, n=4)
    for s in (-1, 1):                                                                # wire clip
        for y in (-.09, .09):
            W(soft([(s*.47, y, 1.3), (s*.6, y, 1.32), (s*.6, y, 1.48), (s*.42, y, 1.55)], .05, 2), .017, "chrome", 5)
        W([(s*.42, -.1, 1.55), (s*.42, .1, 1.55)], .017, "chrome", 5)
    W(soft([(.6, -.09, 1.33), (.67, -.09, 1.0), (.67, .09, 1.0), (.6, .09, 1.33)], .05, 2), .018, "chrome", 5)


if __name__ == "__main__":
    models({"Cake": cake, "Suggestions": suggestions, "Coffee": coffee, "Parachute": parachute, "Parking": parking, "Printer": printer, "Weekend": weekend})
