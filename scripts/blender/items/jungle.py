"""The six finds of the jungle, after the upper row of assets/previews/Concept_Items_JunglePool.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def coconut():
    c, r = (0, 0, .6), .6
    hair = "vcoco:fur"
    nut = lambda p: np.linalg.norm((p-np.array(c))/np.array([1, 1, .98]), axis=1)-r+.016*np.sin(np.arctan2(p[:, 0], p[:, 1])*15+p[:, 2]*3)
    S.sculpt(nut, (-.7, -.7, -.05), (.7, .7, 1.25), hair, 560, 84)
    for a, e in ((20, 4), (50, 12), (40, -17)):                                      # three holes, like a face that is surprised
        with onto(c, r-.012, a, e):
            lathe([(.115, -.02), (.11, .026), (.095, .036), (.085, .026), (0, .03)], [hair, hair, "vcoffee:fur", "vink:fur"], n=14, angle=50)
    g = np.random.default_rng(3)
    for i in range(64):                                                              # threads, and a few that stand off
        a, e, l = float(g.uniform(0, 360)), float(g.uniform(-58, 30)), float(g.uniform(.22, .5))
        off = .07 if i % 4 == 0 else .0
        if i % 4 and (a < 72 and -32 < e < 40):
            continue
        pts = [sp(c, r+.006+off*t**3, a+l*18*sin(t*3+i), e-l*85*t) for t in (0, .33, .66, 1)]
        W([p for p in pts], [.013, .014, .012, .005], ("vbrownL:fur", "vtan:fur", "vbrown:fur")[i % 3], 3, caps=False)
    y = "vhoney:chipped"
    with at((-.03, -.02, .87), (8, -7, 0)):                                          # safety first
        ridge = lambda a, i, rr, z: (rr*(1+.13*max(0, 1-(a % 360-270)**2/2500)*(i in (1, 2, 3))), z)
        spun([(.5, 0), (.66, .0), (.68, .02), (.665, .045), (.575, .06), (.56, .16), (.5, .31), (.37, .43), (.18, .5), (0, .515)], y, ridge, 30, angle=50)
        spun([(0, .3), (.45, .2), (.52, .0)], "vorangeD:satin", None, 20)
        for x, w in ((0, .12), (-.27, .05), (.27, .05)):
            h = [(x*(1-.25*abs(sin(rad(a)))), -.565*cos(rad(a)), .08+.455*sin(rad(a))*(1-.3*abs(x))) for a in range(4, 177, 14)]
            W(h, w, y, 6, angle=70, section=[(1, -.4), (.75, .45), (-.75, .45), (-1, -.4)] if w > .1 else None)
        for a in (-62, 0, 62):
            with at(rot=(0, 0, a)):
                B((0, -.6, .1), (.13, .09, .11), y, .02)


def frog():
    wood, dark = "vbrown:leather", "vcoffee:satin"
    body = S.join(S.block((0, .14, .55), (.78, 1.06, .56), .17), S.block((0, -.42, .58), (.7, .56, .5), .15), S.block((0, -.66, .5), (.56, .34, .3), .1), k=.14)
    mouth = S.block((0, -.76, .5), (.9, .74, .13), .02, (-13, 0, 0))
    legs = [S.join(S.rod((s*.33, y, .4), (s*.43, y-.05, .2), .17, .14), S.block((s*.44, y-.13, .11), (.26, .42, .22), .06), k=.06) for s in (-1, 1) for y in (-.3, .5)]
    inside = lambda p: abs((p[2]-.5)+(p[1]+.76)*.23*-1) < .074 and p[1] < -.39 and abs(p[0]) < .43
    S.sculpt(S.cut(S.join(body, *legs, k=.05), mouth, k=.015), (-.7, -1.0, 0), (.7, .9, 1.0), wood, 1300, 96, tone=lambda p: dark if inside(p) else wood)
    for i in range(7):                                                               # the back that makes the sound
        y, h = -.33+.155*i, (.12, .17, .2, .2, .18, .15, .11)[i]
        with at((0, y, .8-.01*i), (0, 0, 0)):
            P([(-.1, -.03), (.09, -.03), (.02, h), (-.035, h)], .36, wood, (-.18, 0, 0), SIDE, .018)
    for s in (-1, 1):
        with at((s*.31, -.4, .74), (90, 0, s*80)):
            C((0, 0, .02), .17, .13, wood, b=.03, n=18), C((0, 0, .09), .11, .03, dark, b=.008, n=16), C((0, 0, .11), .075, .05, "vbrownL:leather", b=.012, n=12), C((0, 0, .14), .035, .02, "vink:gloss", b=.006, n=9)
        C((s*.1, -.832, .67), .022, .02, "vink", UP, 0, 7)
    W([(-.66, .22, .55), (.72, .14, .58)], .07, "voak:satin", 10), lathe([(0, 0), (.07, 0), (.09, .02), (.09, .07), (.07, .09), (0, .09)], "voak:satin", (.72, .14, .58), (0, 90, -3), n=12)
    for s in (-1, 1):
        C((s*.385, .18-.02*s, .565), .105, .03, dark, (0, 90, 0), .01, 14)


def beetle():
    b_, d = "vbrassD:gilt", "vbronzeD:gilt"
    c = (0, .02, .66)
    lathe(sphere(.395, c[2]-.03, -80, 60, 9), "g_warm", (0, -.05, 0), n=18, angle=80)
    shell = S.both(S.both(S.ball((c[0], c[1]+.06, c[2]+.03), (.58, .62, .6)), lambda p: -(np.linalg.norm((p-np.array([0, -.06, c[2]-.02]))/np.array([.44, .44, .46]), axis=1)-1)*.44, .02), lambda p: -(p[:, 1]+.0)-(p[:, 2]-c[2])*.55-.02, .03)
    groove = lambda f: lambda p: f(p)+.03*np.exp(-(p[:, 0]/.022)**2)+.014*np.exp(-((np.linalg.norm(p[:, [0, 2]]-np.array([0, 1.15]), axis=1) % .24-.12)/.02)**2)*(p[:, 2] > .3)
    S.sculpt(groove(shell), (-.7, -.6, .05), (.7, .8, 1.35), b_, 800, 90)
    for a in range(-75, 76, 30):                                                     # the bars of the lamp
        W([tuple(Vector(sp((0, -.05, c[2]-.03), (.415, .415, .415), a, e))) for e in range(-72, 49, 24)], .026, b_, 5)
    for e, r in ((-60, .22), (38, .33)):
        T((0, -.05, c[2]-.03+.415*sin(rad(e))), .415*cos(rad(e)), .03, b_, n=16, k=4)
    lathe([(0, .17), (.2, .18), (.23, .22), (.22, .28)], b_, (0, -.05, 0), n=16)
    with at((0, -.33, 1.06), (-18, 0, 0)):                                           # its head, looking ahead
        S.sculpt(S.join(S.ball((0, 0, 0), (.26, .2, .15)), S.ball((0, .12, .05), (.36, .2, .14)), k=.06), (-.5, -.3, -.3), (.5, .45, .3), b_, 300, 60)
        for s in (-1, 1):
            ball((s*.18, -.13, .03), .115, d, n=10), ball((s*.19, -.2, .05), .035, GOLD, n=6)
            W(curve([(s*.08, -.15, .1), (s*.14, -.26, .22), (s*.24, -.3, .31)], 3), .022, b_, 5), ball((s*.245, -.3, .33), .045, b_, n=8)
    for s in (-1, 1):                                                                # six feet
        for y, k in ((-.26, .9), (.06, 1.05), (.36, .85)):
            W([(s*.3*k, y*.8, .5), (s*.5*k, y, .44), (s*.56*k, y*1.05, .28), (s*.5*k, y*1.08, .05), (s*.52*k, y*1.1-.04, .02)], [.06, .07, .06, .05, .06], b_, 6)
    lathe([(.2, 1.18), (.19, 1.24), (.1, 1.28), (.08, 1.33), (0, 1.34)], b_, (0, .06, 0), n=16, angle=40)
    way = [(.2*cos(rad(a)), .06, 1.52+.27*sin(rad(a))) for a in range(-38, 219, 16)]
    W([(.17, .06, 1.22)]+way+[(-.17, .06, 1.22)], .055, b_, 7)
    for s in (-1, 1):
        ball((s*.17, .06, 1.24), .06, b_, n=9)


def doorstop():
    st, dk = "vrock:stone", "vrockD:stone"
    X, H = 1.06, 1.86
    def wedge(p):                                                                    # low in front, steep behind
        x, y, z = abs(p[:, 0]), p[:, 1], p[:, 2]
        t = z/H
        return np.maximum.reduce([x-(X-.14*t), -y-(.98-.36*t), y-(.98-.1*t), z-H, -z])-.0
    joints = S.masonry(lambda p: wedge(p)+.05, .62, .42, .035, .05, 3) if False else wedge
    def moss(p):                                                                     # it found the best places
        n = np.sin(p[:, 0]*3.3+1.7*np.sin(p[:, 1]*2.9+p[:, 2]))+np.sin(p[:, 1]*4.1+p[:, 2]*3.1+1.2)+.5*np.sin(p[:, 0]*9+p[:, 2]*7+p[:, 1]*8)
        return np.clip((n+.5*(p[:, 2] > H-.2)+.45*(p[:, 2] < .25)-.35*(p[:, 1] < -.5)-1.0)*3, 0, 1)
    def face_(p):
        d = wedge(p)
        x, z = p[:, 0], p[:, 2]
        front = p[:, 1] < -.3
        rows = np.abs((z+.03) % .46-.23)                                             # joints between its blocks
        cut = .035*np.exp(-((.23-rows)/.022)**2)
        side = (np.abs(x) > .8-.14*z/H)|(z > 1.5)|(z < .2)|(~front)
        cut = cut*side
        off = (np.floor((z+.03)/.46) % 2)*.34
        cut += .035*np.exp(-((.34-np.abs((np.where(np.abs(p[:, 0]) > .86-.14*z/H, p[:, 1], x)+off) % .68-.34))/.022)**2)*side
        return d+cut-moss(p)*.035
    brow = lambda s: S.block((s*.42, -.8, 1.43), (.76, .3, .2), .05, (0, -s*7, 0))
    parts = [face_]+[brow(s) for s in (-1, 1)]+[S.block((0, -.87, 1.06), (.27, .34, .58), .08), S.block((0, -.95, .84), (.44, .3, .18), .07)]
    shape = S.join(*parts, k=.05)
    eye = [S.pipe((s*.44, -.86, 1.16), .215, .5, 1) for s in (-1, 1)]
    frown = [S.rod((.33*cos(rad(a))*1.1, -1.0, .36+.17*sin(rad(a))), (.33*cos(rad(a+30))*1.1, -1.0, .36+.17*sin(rad(a+30))), .05) for a in range(0, 180, 30)]
    S.sculpt(shape, (-1.2, -1.25, 0), (1.2, 1.1, 1.95), st, 1900, 96, tone=lambda p: "vmoss:fur" if moss(p[None])[0] > .5 else st)
    for s in (-1, 1):                                                                # tired round eyes with heavy lids
        y = -.79
        with at((s*.45, y-.02, 1.15), (78, 0, 0)):
            T((0, 0, .0), .2, .045, st, n=18, k=6), C((0, 0, -.03), .2, .08, dk, b=0, n=16)
            lathe([(.15, 0), (.13, .05), (.07, .075), (0, .08)], "vsandstone:stone", n=14, angle=70), C((0, -.03, .08), .05, .03, "vink", b=0, n=10)
            P([(.2*cos(rad(a)), .2*sin(rad(a))) for a in range(10, 171, 20)], .11, st, b=.02)
        with at((s*.72, -.965, .42), (78, 0, 0)):                                    # carved squares on its cheeks
            for w, m, h in ((.38, st, .05), (.25, dk, .055), (.13, st, .08)):
                P(rect(w, w), h, m, b=.008 if m == st else 0)
    with at((0, -1.0, .36), (78, 0, 0)):                                             # a mouth that has heard every excuse
        for k, z, m in ((1, 0, st), (.72, .05, "vink")):
            W([(.34*cos(rad(a)), .2*sin(rad(a))+.0, z) for a in range(0, 181, 22)], .085 if k == 1 else .035, m, 6)


def orchid():
    lathe([(0, 0), (.56, 0), (.59, .03), (.59, .09), (.56, .12), (.53, .135), (.53, .17), (.56, .19), (.55, .22), (.5, .23), (0, .23)], "vbronze:gilt", n=30, angle=35)
    dome = [(.47, .22), (.475, 1.1)]+[(.475*cos(rad(a)), 1.1+.43*sin(rad(a))) for a in (12, 26, 40, 54, 68, 82)]
    lathe(dome, "glass", n=26, angle=80)
    lathe([(.07, 1.52), (.05, 1.55), (.05, 1.58), (.09, 1.63), (.1, 1.69), (.07, 1.75), (0, 1.77)], "vsnow:gloss", n=12, angle=60)
    pot = lambda a, i, r, z: (r*(1+.01*sin(a*.2)), z)
    spun([(0, .23), (.17, .23), (.18, .24), (.235, .46), (.27, .465), (.275, .55), (.25, .56), (.235, .52), (0, .52)], "vterra:cloth", pot, 20, angle=40)
    for a, e in ((200, .33), (300, .4), (250, .5)):
        ico((.215*cos(rad(a)), .215*sin(rad(a)), e), (.06, .05, .035), "vmoss:fur", 0)
    ball((0, 0, .53), (.22, .22, .05), "vcoffee:fur", n=10)
    for a, l in ((-160, .42), (-20, .42), (35, .32), (140, .32)):
        with at((0, 0, .55), (0, -24, a)):
            leaf(l, .11, "vgreen:gloss", .24, .018, 4)
    for s, pts in ((1, [(0, 0, .54), (.05, 0, .8), (.02, -.02, 1.05), (.04, -.04, 1.2), (.08, -.08, 1.28)]), (-1, [(.02, .03, .54), (.1, .02, .78), (.17, .0, .92), (.26, -.04, .98), (.32, -.07, .9)])):
        W(curve(pts, 3), .016, "vfelt:satin", 5)
    def bloom(c, k, rot):
        with at(c, rot, k):                                                          # five petals, a lip and a yellow heart
            for a, l, w, m in ((90, .2, .075, "vpink4:cloth"), (215, .19, .075, "vpink4:cloth"), (325, .19, .075, "vpink4:cloth"), (8, .225, .125, "vpink:cloth"), (172, .225, .125, "vpink:cloth")):
                with at((0, 0, .0 if w < .1 else .015), (0, 0, a)):
                    leaf(l, w, m, .05, .014, 4)
            P([(.0, .03), (-.055, -.02), (-.075, -.09), (-.03, -.15), (.03, -.15), (.075, -.09), (.055, -.02)], .03, "vmagenta:cloth", (0, 0, .02), b=.008)
            ball((0, .0, .05), (.04, .04, .03), "vyellow:gloss", n=8), ball((0, .045, .045), (.03, .03, .025), "vwhite:gloss", n=6)
    bloom((-.17, -.1, 1.02), 1.15, (78, 0, -14)), bloom((.09, -.13, 1.27), 1.15, (76, 0, 8))
    for c, r in (((.25, -.06, .98), .045), ((.33, -.07, .88), .04), ((.3, -.06, .79), .034)):
        ball(c, (r, r, r*1.3), "vmagenta:gloss", n=7)


def sloth():
    g_, d = GOLD, "vgoldD:gilt"
    st = "vrock:stone"
    R((0, 0, 0), (1.14, .84, .34), st, .05, .04), R((0, 0, .32), (1.0, .72, .07), st, .05, .02)
    for c, s_ in (((.3, -.1, .385), (.24, .2, .035)), ((.52, -.3, .3), (.09, .14, .09)), ((-.5, -.36, .08), (.12, .09, .1))):
        ico(c, s_, "vmoss:fur", 1, .02, 5)
    for s in (0, 1):                                                                 # its plinth wears an old pattern
        with at(rot=(0, 0, 180*s)):
            for x in (-.28, .28):
                key = [(-.21, -.1), (-.21, .1), (.21, .1), (.21, -.08), (-.1, -.08), (-.1, .03), (.1, .03)]
                strokes([(x+a, .17+b_) for a, b_ in key], .018, "vrockD", .01, 0, -.424)
    branch = curve([(.34, .04, .36), (.4, .05, .6), (.5, .04, .95), (.44, .02, 1.3), (.26, 0, 1.5), (-.1, 0, 1.56), (-.5, -.02, 1.62), (-.68, -.02, 1.66)], 3)
    W(branch, [.13-.06*i/len(branch) for i in range(len(branch))], g_, 9, angle=70)
    for c, r in (((.34, .04, .38), .17), ((.47, .04, 1.12), .11), ((-.68, -.02, 1.66), .08)):
        ico(c, (r, r, r*.55), g_, 1, .02, 4)
    for c, a, l in (((-.5, 0, 1.64), 120, .26), ((-.52, 0, 1.64), 60, .26), ((.47, .03, 1.32), 35, .28), ((.5, .03, 1.25), -30, .2)):
        with at(c, (90, 0, 0)), at(rot=(0, 0, a)):
            leaf(l, .08, g_, .03, .03, 4)
            W([(0, 0, .03), (l*.9, 0, .0)], .008, d, 3)
    body = S.join(S.ball((.02, -.08, .98), (.36, .27, .3)), S.ball((-.24, -.1, 1.04), (.26, .24, .25)), k=.14)
    head = S.join(S.ball((-.48, -.16, 1.18), (.27, .235, .26)), S.ball((-.52, -.3, 1.14), (.18, .13, .155)), k=.06)
    arms = [S.path([(-.3, -.22, 1.05), (-.18, -.24, 1.3), (-.16, -.1, 1.62)], [.1, .09, .075]), S.path([(-.36, .06, 1.05), (-.4, .12, 1.32), (-.38, .05, 1.66)], [.1, .085, .07]),
            S.path([(.22, -.2, .98), (.34, -.24, 1.24), (.2, -.1, 1.55)], [.12, .095, .075]), S.path([(.24, .1, 1.0), (.3, .14, 1.28), (.08, .06, 1.6)], [.11, .09, .07])]
    hair = lambda f: lambda p: f(p)+.006*np.sin(p[:, 0]*46+p[:, 2]*30+4*np.sin(p[:, 1]*9))
    S.sculpt(hair(S.join(S.join(body, head, k=.07), *arms, k=.05)), (-.8, -.5, .6), (.6, .4, 1.85), g_, 1250, 96)
    for x, y0 in ((-.16, -.1), (.18, -.1), (-.38, .05), (.08, .06)):                 # three claws over the branch each
        for k in (-1, 0, 1):
            W([(x+k*.045, y0+.0, 1.66), (x+k*.045, y0-.05, 1.72 if x < 0 else 1.66), (x+k*.045, y0-.13, 1.62), (x+k*.045, y0-.13, 1.54)], [.028, .028, .024, .01], "vgoldD:gilt", 5)
    with at((-.545, -.425, 1.165), (0, 0, -20), 1.35):                                       # a mask, two sleepy eyes, a nose and the smile
        for s in (-1, 1):
            with at((s*.085, .03, .05), (0, s*28, 0)):
                F(oval2(.085, .05), .03, "vbronzeD:satin", (0, .05, 0), .008)
            W([(s*(.05+.028*i), -.005-.0*i+abs(i-1)*.006, .055+(.018 if i == 1 else 0)) for i in range(3)], .011, GOLD, 4)
        ball((0, -.02, .0), (.045, .03, .032), "vbronzeD:satin", n=8)
        W([(.105*sin(rad(a)), .0+.03*abs(sin(rad(a))), -.005-.07*cos(rad(a))) for a in range(-75, 76, 25)], .011, "vbronzeD:satin", 4)


def oval2(a, b, n=14):
    return [(a*cos(2*pi*i/n), b*sin(2*pi*i/n)) for i in range(n)]


if __name__ == "__main__":
    models({"JungleRoll": coconut, "JungleLoud": frog, "JungleGlow": beetle, "JungleHeavy": doorstop, "JungleFragile": orchid, "JungleTreasure": sloth})
