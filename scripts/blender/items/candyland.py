"""The six finds of the candy land, after assets/previews/Concept_Items_Candyland.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def jawbreaker():
    c, r = np.array((0, 0, .65), "f"), .65
    way = np.array(sp((0, 0, 0), 1, -18, -6), "f")                                   # the middle of its rings looks to the front
    lick = S.join(S.ball(sp(c, .84, 52, 50), .47), S.ball(sp(c, .84, 34, 62), .37), S.ball(sp(c, .86, 74, 44), .39), S.ball(sp(c, .84, 60, 30), .36), k=.03)
    rings = [.93, .74, .46, .12, -.26, -.62, -.88]
    turn = lambda p: (p-c) @ way/np.maximum(np.linalg.norm(p-c, axis=1), 1e-5)
    f = S.cut(S.both(S.ball(c, r), lambda p: .012-p[:, 2], .01), lick, k=.03)
    deep = (.54, .43)
    def tone(p):
        q = p[None].astype("f")
        if lick(q)[0] < .014:
            d = np.linalg.norm(p-c)
            return "vyellow:gloss" if d > deep[0] else "vaqua:gloss" if d > deep[1] else "vpink:gloss"
        return ("vcandyR:gloss", "vcream:gloss")[sum(turn(q)[0] < k for k in rings) % 2]
    S.sculpt(f, (-.7, -.7, 0), (.7, .7, 1.35), "vcream:gloss", 2300, 130, tone=tone, lines=(lambda p: lick(p)-.014, *[(lambda p, k=k: np.where(lick(p) > .02, turn(p)-k, 1)) for k in rings], *[(lambda p, k=k: np.where(lick(p) < .008, np.linalg.norm(p-c, axis=1)-k, 1)) for k in deep]))


def lemonade():
    body = [(0, 0), (.38, 0), (.425, .03), (.44, .08), (.445, .3), (.445, .55), (.44, .78), (.41, .92), (.33, 1.03), (.235, 1.1), (.21, 1.16), (.21, 1.24)]
    lathe(body, ["vhoney:gloss"]*3+["vyellow:gloss"]+["vlemon:gloss"]*3+["vlemonL:gloss", "vglassC:gloss", "vglassC:gloss", "vglassC:gloss"], n=28, angle=80)
    T((0, 0, 1.26), .215, .04, "vglassC:gloss", n=20, k=6), T((0, 0, .04), .425, .022, "vbutter:gloss", n=24, k=4), T((0, 0, .925), .405, .012, "vbutter:gloss", n=24, k=4)
    zs, rs = [p[1] for p in body[2:]], [p[0] for p in body[2:]]
    rf = lambda z: float(np.interp(z, zs, rs))
    dot = lambda a, z, r, m, l: wrap([(a+degrees(r/rf(z))*cos(rad(q)), z+r*sin(rad(q))) for q in range(0, 360, 45)], rf, m, l, rings=1)
    for i in range(22):                                                              # bubbles against the glass
        a, z = (47*i+15) % 360-180, .12+(i*.37) % .82
        if abs(a) < 50 and .2 < z < .84:
            continue
        q = .022+.024*((i*.61) % 1)
        dot(a, z, q, "vbutter:gloss", .006), dot(a-2, z+q*.35, q*.3, "vwhite:gloss", .012)
    frame_ = [(-.36, -.2), (-.3, -.26), (.3, -.26), (.36, -.2), (.36, .2), (.3, .26), (-.3, .26), (-.36, .2)]
    def curved(pts, m, r, z=.52, rows=1):
        wrap([(degrees(x/.44), z+q) for x, q in pts], lambda q: .444, m, r, rings=rows)
    fine = lambda pts, k=3: [(a[0]+(b_[0]-a[0])*i/k, a[1]+(b_[1]-a[1])*i/k) for a, b_ in zip(pts, pts[1:]+pts[:1]) for i in range(k)]
    curved(fine(frame_, 3), "vamber:paper", .008, rows=2), curved(fine([(x*.92, y*.89) for x, y in frame_], 3), "vcream:paper", .02, rows=2)
    lemon = [(.17*cos(rad(a))*(1+.28*max(0, abs(cos(rad(a)))-.86)*7*.35), .115*sin(rad(a))) for a in range(0, 360, 20)]
    rot = lambda pts, a, dx=0, dy=0: [(x*cos(rad(a))-y*sin(rad(a))+dx, x*sin(rad(a))+y*cos(rad(a))+dy) for x, y in pts]
    curved(rot(lemon, 28, -.02, -.05), "vhoney:satin", .026), curved(rot([(x*.86, y*.8) for x, y in lemon], 28, -.035, -.035), "vyellow:satin", .032), curved(rot([(x*.3, y*.22) for x, y in lemon], 28, -.07, .0), "vbutter:satin", .037)
    for a, dx, dy in ((165, .1, .12), (-50, .16, .1)):
        curved(rot([(0, 0), (.05, -.035), (.12, -.03), (.18, 0), (.12, .035), (.05, .035)], a, dx, dy), "vgreen:satin", .034)
    curved([(.085, .06), (.1, .05), (.17, .15), (.155, .16)], "vgreen:satin", .038)
    with at((.02, 0, 1.24), (0, 7, 0)):                                              # the cork is on its way
        cork = S.rough(S.join(S.pipe((0, 0, .32), .25, .28, r2=.27), S.pipe((0, 0, .08), .17, .3, r2=.21), k=.06), .008, .09)
        S.sculpt(cork, (-.35, -.35, -.06), (.35, .35, .52), "vcork:plaster", 300, 60)
    foam = [S.ball((.27*cos(rad(a)), .27*sin(rad(a)), 1.3+.035*sin(a)), (.09, .09, .075)) for a in range(0, 360, 36)]+[S.ball((-.24, -.17, 1.2), (.09, .08, .1)), S.ball((-.3, -.12, 1.12), (.055, .055, .1)), S.ball((.2, .22, 1.2), (.08, .08, .1)), S.ball((-.26, -.08, 1.4), .08), S.ball((.25, .02, 1.41), .075)]
    S.sculpt(S.join(*foam, k=.025), (-.45, -.45, .98), (.45, .45, 1.52), "vwhite:gloss", 430, 80)
    for x, y, z, q in ((-.36, -.06, 1.42, .05), (.36, -.08, 1.38, .045), (-.4, -.16, 1.24, .035)):
        ico((x, y, z), q, "vglassC:gloss", 1)
    red = "vred:cloth"
    for i in range(2):
        T((0, 0, 1.125+.035*i), .245, .024, red, (3*(-1)**i, 0, 0), 18, 4)
    T((.03, 0, 1.54), .275, .022, red, (0, 7, 0), 18, 4)
    W([(.02, -.25, 1.13), (.04, -.36, 1.3), (.04, -.27, 1.53)], .022, red, 4), W([(-.0, .25, 1.13), (.02, .36, 1.3), (.03, .27, 1.53)], .022, red, 4)
    with at((.06, -.32, 1.13), (0, 14, 14)):
        for s in (-1, 1):
            W(curve([(0, 0, 0), (s*.12, -.03, .1), (s*.26, -.04, .11), (s*.27, -.03, 0), (s*.13, -.01, -.05), (0, 0, 0)], 2), .024, red, 5)
            W(curve([(0, 0, 0), (s*.09, -.05, -.12), (s*.15, -.07, -.27)], 2), .024, red, 5)
        ball((0, -.02, 0), (.055, .045, .05), red, n=7)


def gummy():
    m, d, n = "vgummy:gloss", "vgummyD:gloss", 12
    way = along_([(.0, -.68), (.2, -.44), (.24, -.16), (.06, .1), (-.16, .32), (-.2, .56), (.0, .76), (.2, .74)])
    parts = []
    for i in range(n):
        t = i/(n-1)
        (x, y), r = way(t), (.27 if i == 0 else .215-.1*t**1.6)
        parts.append((x, y, r*.98+.32*max(0, t-.62)**1.3*2, r))
    for i, (x, y, z, r) in enumerate(parts):
        k = 18 if i == 0 else 14
        lathe([(r*cos(rad(a)), z+r*1.0*sin(rad(a))) for a in range(-90, 91, 18 if i == 0 else 30)], m if i % 2 == 0 else "vgummyL:gloss", (x, y, 0), n=k, angle=80)
        if i:
            px, py, pz, pr = parts[i-1]
            a, e = degrees(math.atan2(y-py, x-px)), degrees(math.atan2(z-pz, math.hypot(x-px, y-py)))
            f = .5 if i > 1 else .62
            with at((px+(x-px)*f, py+(y-py)*f, pz+(z-pz)*f), (0, 90-e, a)):          # light comes out between the rings
                q = min(r, pr)
                gap = math.dist((x, y, z), (px, py, pz))/2
                T((0, 0, 0), max(q*.5, (q*q-gap*gap)**.5 if q > gap else q*.5)+.004, .017, "g_yellow", n=14, k=4)
        if 0 < i < n-1:
            for k in range(3):
                ico(sp((x, y, z), r*.985, 130*i+110*k+30, 20+22*k), .02, "vgummyL:gloss", 1)
    x, y, z, r = parts[0]
    c = (x, y, z)
    for s in (-1, 1):                                                                # half asleep
        with onto(c, r*.97, s*27, 16):
            ball((0, 0, 0), (.085, .08, .04), "vcream:gloss", n=12), ball((-s*.012, -.026, .028), (.036, .034, .02), "vink:gloss", n=8)
            b_ = S.both(S.ball((0, 0, 0), (.098, .096, .062)), lambda p: .008-p[:, 1], .004)
            S.sculpt(b_, (-.12, -.12, -.02), (.12, .12, .09), d, 90, 40)
            W([(-.1, 0, .012), (-.05, 0, .05), (0, 0, .063), (.05, 0, .05), (.1, 0, .012)], .01, "vink", 3)
    W([sp(c, r*1.01, a, -4-11*cos(rad(a*4.2))) for a in range(-20, 21, 8)], .014, "vink", 4)


def along_(pts):
    P_ = curve([(x, y, 0) for x, y in pts], 8)
    V = [Vector(p) for p in P_]
    d = [0]
    for a, b_ in zip(V, V[1:]):
        d.append(d[-1]+(b_-a).length)
    def f(t):
        t *= d[-1]
        i = next((k for k in range(1, len(d)) if d[k] >= t-1e-9), len(d)-1)
        q = V[i-1].lerp(V[i], (t-d[i-1])/max(d[i]-d[i-1], 1e-9))
        return q.x, q.y
    return f


def anvil():
    m = "vchocM:chipped"
    f = S.join(S.block((.08, 0, .15), (1.7, 1.24, .3), .05), S.block((.12, 0, .36), (1.2, .84, .3), .06), k=.12)
    f = S.join(f, S.block((.14, 0, .72), (.92, .66, .7), .06), k=.24)
    f = S.cut(f, S.pipe((.08, 0, -.12), .34, 1.6, 1), k=.03)
    f = S.join(f, S.join(S.block((.32, 0, 1.36), (1.42, .92, .62), .05), S.block((.9, 0, 1.14), (.3, .8, .24), .05), k=.05), k=.16)
    horn = S.path([(-.25, 0, 1.33), (-.7, 0, 1.33), (-1.08, 0, 1.42), (-1.2, 0, 1.46)], [.34, .31, .22, .15], .05)
    bites = [S.ball(c, r) for c, r in (((-1.12, -.05, 1.72), .22), ((-.9, -.05, 1.74), .19), ((-1.3, -.12, 1.55), .16), ((-1.0, .18, 1.7), .18), ((-.98, -.24, 1.68), .14))]
    bite = S.join(*bites, k=.015)
    f = S.cut(S.join(f, horn, k=.05), bite, k=.012)
    f = S.cut(f, S.join(*[S.ball(c, r) for c, r in (((-.42, -.47, 1.68), .09), ((1.04, -.45, 1.66), .08), ((.93, -.62, .02), .1), ((-.77, -.62, .28), .07), ((.5, -.47, 1.7), .05), ((1.05, .3, 1.68), .08))], k=.01), k=.01)
    S.sculpt(f, (-1.42, -.68, 0), (1.12, .68, 1.75), m, 1900, 150, tone=lambda p: "vchocL:food" if bite(p[None].astype("f"))[0] < .012 else None, lines=(lambda p: bite(p)-.012,))
    for y in (-1, 1):                                                                # squares, as in a bar
        with at((.36, y*.452, 1.35), (90, 0, 0 if y < 0 else 180)):
            P(rect(.7, .56), .012, "vdark:gloss", (0, 0, 0), b=0)
            for x in (-.165, .165):
                for z in (-.13, .13):
                    P(rect(.31, .24, x, z), .06, m, (0, 0, .005), b=.03)
    for x, y, z, r in ((-1.05, -.14, 1.52, .035), (-.93, .03, 1.555, .04), (-1.12, .07, 1.51, .03)):
        ico((x, y, z), (r, r, r*.6), "vdark:food", 1)


def swan():
    w, p_, h = "vswan:fur", "vpink3:fur", "vpink:fur"
    n = 24
    lathe([(0, 0), (.46, 0), (.49, .02), (.49, .1), (.46, .12), (0, .12)], "vhoney:food", n=n)
    for i in range(n):
        a = 360*i/n
        B((.49*cos(rad(a)), .49*sin(rad(a)), .06), (.03, .045, .1), "vamber:food", 0, (0, 0, a))
    for i in range(-3, 4):
        l = (.45**2-(.125*i)**2)**.5*2
        B((0, .125*i, .125), (l, .022, .02), "vamber:food", 0), B((.125*i, 0, .125), (.022, l, .02), "vamber:food", 0)
    body = S.join(S.ball((0, .04, .44), (.36, .5, .33)), S.ball((0, -.2, .47), (.3, .32, .32)), S.path([(0, .42, .47), (0, .64, .66)], [.2, .06], .1), k=.12)
    bow_ = curve([(0, -.34, .6), (0, -.52, .85), (0, -.46, 1.12), (0, -.32, 1.34), (0, -.4, 1.55), (0, -.6, 1.56)], 3)
    neck = S.path(bow_, [.21-.0075*i for i in range(16)], .06)
    f = S.join(body, neck, S.ball((0, -.64, 1.54), (.125, .17, .125), (18, 0, 0)), k=.09)
    S.sculpt(f, (-.45, -.9, .1), (.45, .76, 1.75), w, 900, 130)
    def hair(pts, m, r=.016):                                                        # one strand of spun sugar, combed along the body
        q = [S.touch(f, p, d, 2) for p, d in pts]
        q = [tuple(p) for p in q if p is not None]
        if len(q) > 2:
            W(q, [r*(.35+.65*sin(pi*i/(len(q)-1))) for i in range(len(q))], m, 3)
    for s in (-1, 1):
        for k in range(6):                                                           # from the breast around the side to the tail
            z = .26+.09*k
            hair([((s*1.2*sin(rad(a)), -.12-1.2*cos(rad(a)), z+.16*(a/150)**2+.05*sin(a*.05+k)), (-s*sin(rad(a)), cos(rad(a)), 0)) for a in range(12+5*(k % 3), 150, 22)], (h, p_, "vwhite:fur", p_)[k % 4], .02)
        for k in range(3):                                                           # up the neck
            hair([((s*1, y+.05-.06*k, z), (-s, 0, 0)) for _, y, z in bow_[1+k:13:2]], (p_, h, "vwhite:fur")[k], .014)
    beak = "vpump:gloss"
    sheet([[(-.07, -.76, 1.53), (0, -.765, 1.59), (.07, -.76, 1.53)], [(-.05, -.88, 1.44), (0, -.885, 1.485), (.05, -.88, 1.44)], [(-.022, -.97, 1.36), (0, -.975, 1.375), (.022, -.97, 1.36)]], beak, .045)
    for s in (-1, 1):
        W([(s*.1, -.75, 1.56), (s*.124, -.69, 1.55), (s*.122, -.635, 1.565)], .012, "vink", 3)
        for k in range(5):                                                           # broad feathers that sweep up and end in a curl
            a, l, q0 = -6+17*k, (.74, .9, 1.02, 1.02, .84)[k], (.15, .18, .2, .18, .15)[k]
            c = Vector((s*(.27+.03*k), -.14+.05*k, .5+.035*k))
            rows, N = [], 6
            for i in range(N+1):
                t = i/N
                e = rad(a+50*t**1.4)
                if i:
                    c = c+Vector((s*.045*(1-t*.6), l/N*cos(e), l/N*sin(e)))
                q = q0*(.35+.65*sin(pi*min(1, .1+.62*t)))*(1-t**3)+.004
                u_ = Vector((s*.12, -sin(e), cos(e)))
                rows.append([tuple(c+u_*q*j+Vector((s*.03*(1-j*j), 0, 0))) for j in (-1, 0, 1)])
            sheet(rows, (h, p_, w, p_, h)[k], .03, 70)
            W([(x+s*.022, y, z) for x, y, z in (r[1] for r in rows[1:-1])], .012, (h, p_, h, p_, h)[k], 3)


def crown():
    bl, ms = "vliq:gloss", (["vamethyst:gloss", "vviolet:gloss", "vamethystL:gloss"], ["vcandyP:gloss", "vpink:gloss", "vmagenta:gloss"])
    r = .6
    lathe([(r-.07, .04), (r+.03, .04), (r+.03, .36), (r-.07, .36), (r-.07, .04)], bl, n=28)
    n = 15
    for i in range(n):                                                               # liquorice plaited all the way around
        for s in (-1, 1):
            a = 360/n*(i+.25*s)
            W([((r+.05+l)*cos(rad(a+q)), (r+.05+l)*sin(rad(a+q)), .2+s*.085+z) for q, z, l in ((-15, -.085*s, .0), (-6, -.04*s, .045), (6, .04*s, .045), (15, .085*s, .0))], [.02, .078, .078, .02], bl, 6, angle=80)
    rows = [(0, 1.12, .19, 0), (24, .62, .135, 1), (-24, .6, .135, 1), (46, .92, .135, 1), (-46, .96, .14, 1), (68, .68, .12, 0), (-68, .7, .12, 0), (92, .78, .12, 1), (-92, .72, .12, 1), (116, .6, .12, 0), (-116, .62, .12, 0), (140, .8, .14, 1), (-140, .78, .14, 0), (165, .6, .11, 1), (-168, .86, .14, 0)]
    for i, (a, h, q, k) in enumerate(rows):
        a -= 90
        with at(((r-.03)*cos(rad(a)), (r-.03)*sin(rad(a)), .24), (0, 0, a)):
            gem((0, 0, 0), q*1.22, h*.8, (0, 7, 23*i), ms[k], tip=.24)
    for i in range(22):                                                              # sugar between them
        a = 360/22*i+8
        ico(((r+.03)*cos(rad(a)), (r+.03)*sin(rad(a)), .39+.02*sin(i*2.2)), .055, ms[i % 2][i % 3], 1, flat=True)
    for i in range(6):
        a = 60*i-90
        ico(((r+.12)*cos(rad(a)), (r+.12)*sin(rad(a)), .2), .145 if i == 0 else .115, ("vamethyst:sand", "vcandyP:sand", "vcandyP:sand", "vamethyst:sand", "vcandyP:sand", "vcandyP:sand")[i], 2)


if __name__ == "__main__":
    models({"CandylandRoll": jawbreaker, "CandylandLoud": lemonade, "CandylandGlow": gummy, "CandylandHeavy": anvil, "CandylandFragile": swan, "CandylandTreasure": crown})
