"""The six finds of the desert, after assets/previews/Concept_Items_Desert.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def tumbleweed():
    c = (0, 0, .66)
    ball(c, .4, "vdark:bark", n=10)
    g = np.random.default_rng(4)
    ms = ["vcone:gloss", "vbrown:gloss", "vamberD:gloss"]
    for i in range(17):                                                              # great circles, each one a little off
        a, t, r, s0 = g.uniform(0, 360), g.uniform(15, 165), .5+.03*(i % 4), g.uniform(0, 360)
        pts = []
        for k in range(12):
            q = s0+25*k
            rr = r+.025*sin(k*2.1+i)
            x, y = rr*cos(rad(q)), rr*sin(rad(q))
            y, z = y*cos(rad(t)), y*sin(rad(t))
            pts.append((c[0]+x*cos(rad(a))-y*sin(rad(a)), c[1]+x*sin(rad(a))+y*cos(rad(a)), c[2]+z))
        W(pts, [.026]+[.042-.0012*k for k in range(10)]+[.016], ms[i % 3], 5)
        e, f = Vector(pts[-1]), Vector(pts[-2])
        o = (e-Vector(c)).normalized()
        if i % 2 and e.z > .25:
            W([f, e+o*.04, e+(e-f).normalized()*.12+o*.1], [.024, .02, .008], ms[(i+1) % 3], 4)
            if i % 4 == 1:
                with at(tuple(e+o*.06), (20*i, -20, 40*i)):
                    leaf(.17, .05, "vtan:leaf", .05, .01, 3)
    with onto(c, .6, 6, 8, -8), at(rot=(0, 0, 10)):
        P([(-.2, -.1), (-.24, -.06), (-.24, .06), (-.2, .1), (.2, .1), (.24, .06), (.24, -.06), (.2, -.1)][::-1], .03, "vgold:gilt", b=.008)
        for s in (-1, 1):
            T((s*.27, 0, .0), .06, .012, "vsteelD:bare", (90, 0, 0), 10, 4)
            W([(s*.3, 0, .0), (s*.4, .03, -.05), (s*.46, .05, -.14)], .014, "vsteelD:bare", 5)


def canteen():
    m, l = "vfelt:velvet", "vcone:leather"
    cz, r = .56, .54
    with at((0, 0, cz), UP):
        f = S.join(S.pipe((0, 0, 0), .47, .26, 2), S.ball((0, 0, 0), (.55, .55, .22)), k=.1)
        S.sculpt(S.cut(f, S.ball((.3, .08, .36), .22), k=.06), (-.62, -.62, -.35), (.62, .62, .35), m, 900, 90)
        for i in range(26):
            a = rad(360*i/26)
            if abs(cos(a)) > .24:
                q = [(.47*cos(a+d), .47*sin(a+d)) for d in (-.07, .07)]
                p = [stick_z(f, *v) for v in q]
                W(p, .011, "vmanila:cloth", 4)
    st = "vsteel:bare"
    lathe([(.17, 1.02), (.17, 1.13), (.14, 1.16), (.14, 1.2)], "vsteelD:bare", n=16)
    prof, n = [(.19, 1.18), (.2, 1.2), (.2, 1.33), (.18, 1.36), (0, 1.37)], 28
    spun(prof, st, lambda a, i, q, z: (q*(1+(.035*(-1)**round(a/(360/n)) if i in (1, 2) else 0)), z), n)
    T((0, 0, 1.39), .04, .013, st, UP, 8, 4)
    chain([(.06+.055*i, -.02, 1.41-.02*max(0, i-1)**1.55) for i in range(7)], .028, st, .01, 6, 3)
    band = [(-1, -.16), (1, -.16), (1, .16), (-1, .16)]
    ring_ = [(0, y, z) for y, z in ((-.17, 1.05), (-.24, .85), (-.29, .56), (-.24, .25), (-.12, .05), (.12, .05), (.24, .25), (.29, .56), (.24, .85), (.17, 1.05))]
    W(ring_, .11, l, section=[(-.16, -1), (.16, -1), (.16, 1), (-.16, 1)], angle=40)
    with at((0, -.325, .56)):
        W(soft([(-.12, 0, -.09), (.12, 0, -.09), (.12, 0, .09), (-.12, 0, .09)], .03, 2, True), .02, GOLDD, 5, closed=True), C((0, -.01, 0), .014, .2, GOLDD, (0, 90, 0), 0, 5)
    for s in (-1, 1):
        T((s*.56, 0, .76), .06, .018, GOLDD, UP, 10, 4)
    side = [(-.16, -.7), (.16, -.7), (.16, .7), (-.16, .7)]
    W(curve([(-.55, 0, .82), (-.67, 0, .72), (-.72, 0, .45), (-.68, -.02, .14), (-.5, -.05, .05), (-.3, -.1, .03)], 3), .1, l, section=side, angle=40)
    W(curve([(.55, 0, .82), (.66, 0, .72), (.74, 0, .4), (.82, -.08, .12), (.8, -.3, .1), (.55, -.4, .1), (.5, -.25, .1)], 3), .1, l, section=side, angle=40)


def stick_z(shape, x, y):
    p = S.touch(shape, (x, y, 3), (0, 0, -1), 6)
    return p or (x, y, .13)


def mirage():
    lathe([(.42, .26), (.42, .74), (.38, .9), (.26, 1.02), (.18, 1.09), (.165, 1.24), (.21, 1.27), (.21, 1.33), (.18, 1.36)], "glass", n=24, angle=80)
    lathe([(0, 0), (.37, 0), (.41, .04), (.42, .12), (.42, .27), (.36, .29), (.26, .27), (.2, .235), (0, .235)], "vsandy:sand", n=20, angle=80)
    P([(.05+.23*cos(rad(a))*(1+.12*sin(rad(a*3))), -.1+.15*sin(rad(a))) for a in range(0, 360, 24)], .02, "vsky:gloss", (0, 0, .25), b=0), P([(.05+.15*cos(rad(a)), -.1+.085*sin(rad(a))) for a in range(0, 360, 30)], .006, "vaqua:gloss", (0, 0, .27), b=0)
    ico((-.18, .1, .24), (.18, .14, .09), "vsandy:sand", 1, .15, flat=False), ico((.22, .14, .24), (.15, .12, .08), "vsandy:sand", 1, .15)
    for x, y, h, b_, k in ((-.17, .06, .55, .12, 1.0), (.2, .1, .36, -.05, .72)):
        t = curve([(x, y, .26), (x+b_*.2, y, .26+h*.4), (x+b_, y-.02, .26+h)], 3)
        W(t, [.045*k-.0025*i for i in range(len(t))], "vtan:palm", 6)
        top = t[-1]
        for i in range(7):
            with at((top[0], top[1], top[2]+.0), (0, 0, 51*i+20), k):
                leaf(.24, .06, "vlime:leaf" if i % 2 else "vgreen:leaf", .13, .012, 3)
        for i in range(3):
            ico((top[0]+.035*cos(i*2.1), top[1]+.035*sin(i*2.1), top[2]-.03), .025*k, "vbrown", 1)
    for x, y in ((-.27, -.06), (.28, -.02), (-.1, -.24), (.02, .1)):
        for i in range(3):
            with at((x, y, .26), (0, -28+28*i, 50*i)):
                lathe([(.02, 0), (0, .12)], "vgreen:leaf", n=3)
    for x, y, r in ((-.17, -.14, .05), (.26, -.13, .045), (-.05, -.28, .035)):
        ico((x, y, .27), (r, r*.9, r*.7), "vrock:stone", 1, .2, flat=True)
    lathe([(.13, 1.2), (.165, 1.33), (.2, 1.52), (.18, 1.57), (0, 1.58)], "vtan:soil", n=14)


def camel():
    st = "vsandstone:carved"
    body = S.join(S.ball((.2, 0, .62), (.85, .44, .5)), S.ball((-.45, 0, .55), (.42, .4, .42)), k=.2)
    humps = S.join(S.path([(.08, 0, .9), (.1, 0, 1.42)], [.5, .24], .1), S.ball((.72, 0, 1.0), (.24, .24, .24)), k=.12)
    neck = S.path([(-.55, 0, .6), (-.85, 0, .85), (-.86, 0, 1.2), (-.84, 0, 1.6)], [.36, .28, .22, .22], .15)
    head = S.join(S.block((-.92, 0, 1.78), (.5, .42, .42), .15), S.block((-1.17, 0, 1.68), (.36, .36, .3), .12), S.ball((-.78, 0, 1.98), (.2, .18, .1)), k=.1)
    ears = [S.ball((-.72, s*.27, 1.92), (.09, .11, .06), (0, 0, s*20)) for s in (-1, 1)]
    legs = [S.path([(-.55, s*.34, .36), (-.95, s*.36, .16), (-.4, s*.4, .13)], [.2, .16, .13], .06) for s in (-1, 1)]+[S.path([(.75, s*.3, .4), (.3, s*.44, .2), (.95, s*.42, .12)], [.28, .19, .14], .08) for s in (-1, 1)]
    f = S.join(S.join(body, humps, neck, k=.18), head, *ears, *legs, S.rod((1.0, 0, .75), (1.1, .1, .35), .07, .05), k=.05)
    f = S.cut(f, *[S.ball((-1.36, s*.09, 1.72), .035) for s in (-1, 1)], S.block((-1.26, 0, 1.6), (.3, .5, .025), .01, (0, 12, 0)), *[S.ball((-1.06, s*.24, 1.86), (.1, .07, .07)) for s in (-1, 1)], k=.02)
    g = S.rough(f, .012, .2)
    S.sculpt(S.both(g, lambda p: .01-p[:, 2], .02), (-1.45, -.7, 0), (1.35, .7, 2.1), st, 1950, 160)
    for s in (-1, 1):                                                                # it has seen every tourist
        ball((-1.05, s*.17, 1.85), (.085, .06, .07), "vivory:carved", n=8), ball((-1.08, s*.215, 1.835), (.035, .025, .04), "vink", n=6)
        W([(-1.16, s*.21, 1.9), (-1.05, s*.245, 1.89), (-.94, s*.23, 1.88)], .035, st, 5)
    for i in range(10):
        a = 36*i
        P([(-.05, -.05), (.05, -.05), (0, .06)], .03, "vamberD:carved", (-.86+.31*cos(rad(a)), .3*sin(rad(a)), 1.0-.05*cos(rad(a))), (90, 0, a+90), b=0)
    T((-.86, 0, 1.08), .275, .04, "vamberD:carved", (0, 12, 0), 16, 4)
    l, b_ = "vcone:leather", "vgoldD:gilt"
    for s in (-1,):
        with at((.42, s*.58, .74), (0, 3, 0)):
            B((0, 0, 0), (.72, .22, .5), l, .03)
            for x in (-.2, .2):
                B((x, 0, 0), (.09, .24, .52), "vdark:leather", .008), B((x, -.125, .1), (.13, .02, .11), b_, .006), B((x, -.13, .1), (.07, .02, .05), "vdark", 0)
            for x in (-1, 1):
                for z in (-1, 1):
                    B((x*.33, 0, z*.22), (.09, .24, .09), b_, .012)
            W(soft([(-.12, 0, .24), (-.12, 0, .34), (.12, 0, .34), (.12, 0, .24)], .04, 2), .022, "vdark:leather", 5)
    W([(.35, -.6, .98), (.33, -.3, 1.23), (.32, .1, 1.24), (.34, .42, .9), (.36, .5, .5)], .05, "vdark:leather", section=[(-1, -.3), (1, -.3), (1, .3), (-1, .3)], angle=40)


def sunshard():
    amber = ["vhoney:gloss", "vamber2:gloss", "vember:gloss"]
    def crystal(c, r, h, rot, glow=False, n=6, tip=.3):
        with at(c, rot):
            a = [(r*cos(rad(360*i/n)), r*.85*sin(rad(360*i/n)), 0) for i in range(n)]
            b_ = [(x*1.1, y*1.1, h*(1-tip)*(1+.14*sin(i*2.1))) for i, (x, y, _) in enumerate(a)]
            t = [(r*.25+.1*x, .1*y, h*(1+.02*i)) for i, (x, y, _) in enumerate(a)]
            if glow:
                loft([a, b_, t], "g_fire", 1)
                return
            bm = bmesh.new()                                                         # every side another shade of amber
            rows = [[bm.verts.new(p) for p in q] for q in (a, b_, t)]
            for k, (p, q) in enumerate(zip(rows, rows[1:])):
                for i in range(n):
                    bm.faces.new((p[i], p[(i+1) % n], q[(i+1) % n], q[i])).material_index = (i+k*2) % 3
            bm.faces.new(rows[2]).material_index = 0
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            emit(bm, amber, 1)
            for i in (3, 4, 5):                                                      # light runs up the edges
                W([(a[i][0]*1.01, a[i][1]*1.01, 0), (b_[i][0]*1.01, b_[i][1]*1.01, b_[i][2])], [.026, .008], "g_fire", 4)
    crystal((-.02, .03, .12), .27, 1.56, (0, 7, 15)), crystal((.24, .02, .1), .17, .9, (0, 18, 40)), crystal((-.24, -.02, .1), .13, .62, (4, -18, 0))
    crystal((.06, -.22, .1), .1, .5, (12, 6, 20), True), crystal((-.13, -.22, .1), .08, .4, (14, -12, 20), True), crystal((.28, -.16, .1), .08, .42, (8, 24, 0), True)
    k = "vink:gloss"
    for i in range(9):
        a = 40*i+8
        with at((.42*cos(rad(a)), .35*sin(rad(a)), 0), (0, 0, a+90)):
            w, h = .2+.03*sin(i*2.3), .36+.09*sin(i*3.1)
            loft([[(-w, -.17, 0), (w, -.17, 0), (w*.9, .14, 0), (-w*.9, .14, 0)], [(-w*.95, -.16, h*.55), (w*1.02, -.14, h*.45), (w*.8, .12, h*.6), (-w*.85, .13, h*.6)], [(-w*.3, -.02, h), (w*.4, -.04, h*.92), (w*.35, .08, h*.95), (-w*.25, .09, h)]], k, 1)
            W([(-w*.93, -.162, h*.55), (-w*.3, -.025, h), (w*.4, -.045, h*.92), (w*1.0, -.145, h*.45)], .009, "vgoldD:gloss", 3)


def receipt():
    p = curve([(0, -.42, .025), (0, -.3, .07), (0, -.12, .16), (0, .0, .42), (0, .04, .8), (0, .06, 1.15), (0, .02, 1.42), (0, -.14, 1.56), (0, -.32, 1.5), (0, -.4, 1.34)], 3)
    w = .27
    lean = lambda z: .1*z
    n = len(p)
    rows = []
    for i, (_, y, z) in enumerate(p):
        rows.append([(x+lean(z), y+.012*sin(i*1.9+x*9), z+.008*sin(i*2.7+x*7)) for x in (-w, -w/3, w/3, w)])
    m = "vgold:gilt"
    sheet(rows, m, .018, 25)
    for k in range(6):                                                               # torn off at the till
        x0 = -w+2*w*k/6
        P([(x0, 0), (x0+w/3, 0), (x0+w/6, -.06)][::-1], .014, m, (lean(.02), -.415, .012), b=0)
    P_ = [Vector(q) for q in p]
    for i in range(4, n-7):
        t = (P_[i+1]-P_[i]).normalized()
        a = degrees(math.atan2(t.z, t.y))
        for s, l in (((-1, .16), (1, .06)) if i % 3 else ((0, .3),)):
            if i in (9, 15):
                continue
            x = {-1: -.12, 0: 0, 1: .17}[s]+lean(p[i][2])
            with at((x, p[i][1], p[i][2]), (a, 0, 0)):
                P(rect(l, .028)[::-1], .036, "vdark:satin", (0, 0, -.018), b=0)
    x, y, z = lean(1.34), p[-1][1], p[-1][2]
    W([(x, y, z+.02), (x, y, z-.06)], .014, GOLDD, 5)
    lathe([(0, -.32), (.06, -.3), (.1, -.24), (.1, -.18), (.06, -.08), (.02, 0), (0, .03)], "vsky:gloss", (x, y, z-.06), n=14, angle=80), ball((x-.035, y-.08, z-.27), (.018, .012, .03), "vwhite:gloss", n=6)


if __name__ == "__main__":
    models({"DesertRoll": tumbleweed, "DesertLoud": canteen, "DesertFragile": mirage, "DesertHeavy": camel, "DesertGlow": sunshard, "DesertTreasure": receipt})
