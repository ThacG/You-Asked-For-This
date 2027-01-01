"""The six finds of the volcano, after assets/previews/Concept_Items_Volcano.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

BR, BRD, ROPE = "vbronze:gilt", "vbronzeD:gilt", "vrope:cloth"


def cells(p, seeds):
    """How far a point is from the seam between its two nearest seeds, and which one is nearest."""
    d = np.linalg.norm(p[:, None]-seeds[None], axis=2)
    o = np.sort(d, axis=1)
    return o[:, 1]-o[:, 0], d.argmin(axis=1)


def stone():
    g = np.random.default_rng(12)
    c = np.array((0, 0, .58), "f")
    seeds = []
    while len(seeds) < 15:                                                           # plates of cold lava
        v = g.normal(size=3)
        v /= np.linalg.norm(v)
        if all(np.linalg.norm(v-s) > .62 for s in seeds):
            seeds.append(v)
    seeds = np.array(seeds, "f")
    gap = lambda p: cells((p-c)/np.maximum(np.linalg.norm(p-c, axis=1, keepdims=True), 1e-6), seeds)[0]-.13-.04*np.sin(p[:, 0]*13+p[:, 2]*9)
    body = S.rough(S.ball(tuple(c), (.61, .6, .57)), .02, .16)
    pits = S.join(*[S.ball(sp(c, .62, a, e), .05) for a, e in ((-30, -12), (28, 8), (40, -6), (-10, 30), (-50, 18), (12, -34), (160, 10), (120, 30), (-140, -10))], k=.01)
    def f(p):
        return S.cut(body, pits, k=.02)(p)+.055*np.clip(-gap(p)/.1, 0, 1)
    flat_ = S.both(f, lambda p: .012-p[:, 2], .03)
    S.sculpt(flat_, (-.7, -.7, 0), (.7, .7, 1.25), "vbasalt:stone", 2700, 130, tone=lambda p: "g_fire" if gap(p[None].astype("f"))[0] < -.035 and np.linalg.norm(p-c) < .6 and p[2] > .03 else None, lines=(lambda p: gap(p)+.035,))


def quake():
    chunk((1.42, 1.08, .18), ["vash:stone", "vpebble:stone", "vash:stone"], (5, 4, 1), .04, 5, seed=3)
    path_ = [(-.5, 0, .17), (-.5, 0, .75)]+[(-.5*cos(rad(a)), 0, .78+.55*sin(rad(a))) for a in range(15, 166, 15)]+[(.5, 0, .75), (.5, 0, .17)]
    W(path_, .068, BR, section=[(-1, -.8), (-.8, -1), (.8, -1), (1, -.8), (1, .8), (.8, 1), (-.8, 1), (-1, .8)], angle=35)
    for s in (-1, 1):
        B((s*.5, 0, .22), (.24, .25, .12), BR, .025), B((s*.5, 0, .84), (.17, .18, .17), BR, .03)
        with at((s*.5, -.09, .84), UP):
            lathe([(.045, 0), (.04, .025), (.02, .04), (0, .045)], BR, n=10)
    B((0, 0, 1.35), (.22, .2, .2), BR, .035)
    T((0, 0, 1.2), .065, .024, BR, UP, 14, 6), T((0, 0, 1.11), .09, .026, BRD, (90, 0, 90), 14, 6) if False else T((0, 0, 1.1), .1, .03, BRD, UP, 16, 6)
    k = [(.44, .36), (.455, .375), (.45, .41), (.39, .48), (.33, .58), (.295, .7), (.275, .84), (.24, .96), (.16, 1.03), (0, 1.05)]
    lathe(k, BR, n=32, angle=45), lathe([(0, .98), (.2, .94), (.26, .8), (.31, .58), (.41, .43), (.44, .36)], BRD, n=26, inside=True)
    zs, rs = [p[1] for p in k[2:]], [p[0] for p in k[2:]]
    n = 28
    for m, w, l in (("vbronzeD:gilt", .04, .006), ("g_fire", .019, .014)):           # the crack that came with the last quake
        rows = []
        for i in range(n+1):
            a, z = 360*i/n, .76+(.03 if i % 2 else -.03)+.012*sin(i*2.3)*(0 < i < n)
            rows.append([((float(np.interp(z+q, zs, rs))+l)*cos(rad(a)), (float(np.interp(z+q, zs, rs))+l)*sin(rad(a)), z+q) for q in (-w, w)])
        sheet(rows, m, .01)
    C((0, 0, .5), .028, .36, BRD, n=8), ball((0, 0, .31), .1, BR, n=12)


def jar():
    lathe([(.42, .05), (.475, .1), (.48, .2), (.48, .95), (.45, 1.06), (.38, 1.12), (.37, 1.22)], "glass", n=28, angle=80)
    lathe([(0, 0), (.4, 0), (.46, .025), (.47, .07), (.44, .09), (0, .09)], "vglassC:gloss", n=28), T((0, 0, 1.115), .385, .02, "vglassC:gloss", n=22, k=4)
    ash = S.rough(S.both(S.pipe((0, 0, .2), .455, .26, r2=.44), lambda p: p[:, 2]-.27-.04*np.sin(p[:, 0]*7+1)-.03*np.cos(p[:, 1]*8), .02), .015, .07)
    S.sculpt(ash, (-.5, -.5, .06), (.5, .5, .45), "vash:soil", 420, 70)
    g = np.random.default_rng(4)
    for i in range(8):
        a = 45*i+g.uniform(-9, 9)
        q = float(g.uniform(.25, .4))
        ico((q*cos(rad(a)), q*sin(rad(a)), .32), float(g.uniform(.03, .055)), ("vbasaltL:stone", "vconcD:stone")[i % 2], 1, .3, 2, seed=i, flat=True)
    c = np.array((0, -.02, .5), "f")                                                 # the ember
    seeds = np.array([(.1, -.9, .5), (-.7, -.6, -.1), (.7, -.6, -.2), (0, .3, .95), (-.6, .5, .5), (.7, .6, .4), (0, .95, -.2), (-.1, -.8, -.7)], "f")
    gap = lambda p: cells((p-c)/np.maximum(np.linalg.norm(p-c, axis=1, keepdims=True), 1e-6), seeds)[0]-.3
    S.sculpt(S.boulder(tuple(c), (.5, .42, .48), 11, .03, .3, (0, 24, 0)), (-.32, -.3, .2), (.32, .3, .85), "vwine:stone", 500, 70, tone=lambda p: "g_fire" if gap(p[None].astype("f"))[0] < 0 else "vopalR:stone" if gap(p[None].astype("f"))[0] < .12 else None, lines=(gap, lambda p: gap(p)-.12))
    R_ = .47                                                                         # a lid in red and white squares
    lathe([(.4, 1.2), (R_-.02, 1.2), (R_, 1.215), (R_-.01, 1.24)], "vivory:chipped", n=32)
    bm = bmesh.new()
    n = 32
    ms = ["vcream:chipped", "vham:chipped", "vred:chipped"]
    rows = [[bm.verts.new((r*cos(2*pi*i/n), r*sin(2*pi*i/n), z)) for i in range(n)] for r, z in ((R_-.01, 1.235), (R_, 1.31), (R_, 1.385), (R_-.025, 1.41))]
    for k, (a, b_) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i])).material_index = ((i//2) % 2)+(k % 2)
    lid = bm.faces.new(rows[-1])                                                     # gingham, cut out of the round top
    sq = .118
    for ax in range(2):
        for i in range(-4, 5):
            co, no = [0, 0, 1.41], [0, 0, 0]
            co[ax], no[ax] = (i+.5)*sq, 1
            fs = [f for f in bm.faces if f.normal.length == 0 or all(abs(v.co.z-1.41) < .001 for v in f.verts)]
            bmesh.ops.bisect_plane(bm, geom=fs+list({e for f in fs for e in f.edges})+list({v for f in fs for v in f.verts}), dist=.0005, plane_co=co, plane_no=no)
    for f in bm.faces:
        if all(abs(v.co.z-1.41) < .001 for v in f.verts):
            c = f.calc_center_median()
            f.material_index = round(c.x/sq) % 2+round(c.y/sq) % 2
    bm.normal_update()
    emit(bm, ms, 50)
    for x, y in ((0, 0), (.24, .02), (-.24, .02), (.12, -.21), (-.12, -.21), (.12, .22), (-.12, .22)):
        C((x, y, 1.412), .026, .006, "vink", b=0, n=7)
    for i in range(2):
        T((0, 0, 1.13+.035*i), .4, .02, ROPE, (1-2*i, 0, 0), 20, 4)
    with at((.27, -.3, 1.14), (0, 0, 42)), at(rot=(0, 10, 0)):
        for s in (-1, 1):
            W(curve([(0, 0, 0), (s*.1, -.03, .07), (s*.2, -.04, .05), (s*.19, -.03, -.02), (s*.08, -.01, -.02), (0, 0, 0)], 2), .018, ROPE, 5)
            W(curve([(0, 0, 0), (s*.06, -.04, -.1), (s*.1, -.05, -.24)], 2), .018, ROPE, 5)
        ball((0, -.01, 0), .038, ROPE, n=7)


def basalt():
    a_, l_ = "vbasalt:stone", "vbasaltL:stone"
    cols = [(-.28, .1, .6, 1.78, 8), (.52, .22, .46, 1.4, 20), (.38, -.4, .4, 1.0, 2), (-.72, -.42, .42, .62, 14), (.86, -.28, .32, .78, 30), (-.84, .36, .38, 1.16, 4), (.1, .6, .36, 1.52, 11)]
    g = np.random.default_rng(3)
    ring_ = []
    for x, y, r, h, t in cols:
        pts = [(x+r*float(g.uniform(.93, 1.06))*cos(rad(60*i+t)), (y+r*float(g.uniform(.93, 1.06))*sin(rad(60*i+t)))*.92) for i in range(6)]
        ring_ += pts
        bm = bmesh.new()
        rows = []
        lean = [float(v) for v in g.uniform(-.05, .05, 6)]
        for k, (f, z) in enumerate(((1.02, 0), (1, h*.34), (.985, h*.68), (.97, h-.07), (.9, h))):
            rows.append([bm.verts.new((x+(px-x)*f*(1+.02*sin(i*3+k*2)), y+(py-y)*f*(1+.02*sin(i*3+k*2)), z+(lean[i] if k == 4 else lean[i]*2.4 if 0 < k < 3 else 0))) for i, (px, py) in enumerate(pts)])
        for k, (p, q) in enumerate(zip(rows, rows[1:])):
            for i in range(6):
                bm.faces.new((p[i], p[(i+1) % 6], q[(i+1) % 6], q[i])).material_index = 1 if k == 3 or (i+k) % 4 == 0 else 0
        mid = bm.verts.new((x+.04, y, h+.015))
        for i in range(6):
            bm.faces.new((rows[-1][i], rows[-1][(i+1) % 6], mid)).material_index = 1
        emit(bm, [a_, l_], 20)
        q = [(x+(px-x)*f, y+(py-y)*f, h+.008) for (px, py), f in ((pts[1], .8), ((x+.04, y+.05), 1), (pts[4], .75))]
        q = [(a, b_, z-.006) for a, b_, z in q]
        W(q, .014, "vink", 3)                                                        # cracks
    g2 = sorted(set(ring_))                                                          # the strap goes around all that reach it
    def half(ps):
        h_ = []
        for p in ps:
            while len(h_) > 1 and (h_[-1][0]-h_[-2][0])*(p[1]-h_[-2][1])-(h_[-1][1]-h_[-2][1])*(p[0]-h_[-2][0]) <= 0:
                h_.pop()
            h_.append(p)
        return h_[:-1]
    tall = [p for (x, y, r, h, t), i in zip(cols, range(9)) if h > .75 for p in ring_[6*i:6*i+6]]
    tall = sorted(tall)
    hull = half(tall)+half(tall[::-1])
    hull = soft([(x*1.02, y*1.02) for x, y in hull], .06, 1)
    W([(x, y, .88) for x, y in hull], .11, "vochre:canvas", section=[(-.2, -1), (.2, -1), (.2, 1), (-.2, 1)], closed=True, angle=40)
    low = min(hull, key=lambda p: p[1]-.15*p[0])
    F_y = min(p[1] for p in hull)-.03
    with at((.12, F_y, .88), UP):
        W([(a, b_, .02) for a, b_ in rect(.3, .32)], .032, "vsteel:bare", 5, closed=True), B((0, 0, .035), (.04, .3, .03), "vsteel:bare", .006), B((-.06, 0, .03), (.13, .2, .03), "vochre:canvas", .01)
    W(curve([(.46, F_y, .84), (.52, F_y-.04, .76), (.54, F_y-.05, .68)], 2), .018, ROPE, 5)
    with at((.54, F_y-.05, .66), (-7, -9, 6)):
        tag(.5, .62, "vmanila:paper")
        with at((0, -.016, -.3), UP):
            P([(.175*(1+.06*(i % 2))*cos(2*pi*i/24), .175*(1+.06*(i % 2))*sin(2*pi*i/24)) for i in range(24)], .005, "vcrimson:paper", b=0), P(disc(.145, 16), .008, "vmanila:paper", b=0)
            P([(-.11, -.07), (.11, -.07), (.035, .035), (-.03, .035)], .011, "vcrimson:paper", b=0)
            for x, y, r in ((-.03, .07, .03), (.02, .085, .035), (.055, .065, .025)):
                P(disc(r, 8), .011, "vcrimson:paper", (x, y, 0), b=0)


def mirror():
    lathe([(0, 0), (.36, 0), (.38, .02), (.38, .07), (.33, .1), (.3, .15), (.16, .2), (.1, .27), (.1, .31), (.14, .35), (.09, .39), (0, .4)], BR, n=28, angle=40)
    with at((0, 0, 1.03), UP):
        T((0, 0, 0), .63, .05, BR, n=40, k=8)
        n = 18
        for s in (0, 1):
            with at(rot=(180*s, 0, 0)):
                g = np.random.default_rng(6+s)
                rim = [(r*cos(2*pi*(i+e)/n), r*sin(2*pi*(i+e)/n)) for i in range(n) for r, e in ((.49+.03*float(g.uniform(-1, 1)), .0),)]
                bm = bmesh.new()                                                     # chipped flakes around its edge
                out = [bm.verts.new((.615*cos(2*pi*(i+.5)/n), .615*sin(2*pi*(i+.5)/n), .012)) for i in range(n)]
                inn = [bm.verts.new((x, y, .06)) for x, y in rim]
                for i in range(n):
                    j = (i+1) % n
                    bm.faces.new((inn[i], out[i], inn[j])).material_index = (i*5) % 3
                    bm.faces.new((inn[j], out[i], out[j])).material_index = (i*5+1) % 3
                emit(bm, ["vobsidL:gloss", "vobsid:gloss", "vobsidP:gloss"], 1)
                lathe([(0, .063), (.3, .0615), (.5, .05), (.53, .03)][::-1], "vobsid:gloss", n=30, angle=80)
                def blade(x, y, l, w, turn, m, z):                                   # its sheen in long soft streaks
                    up_ = [(l*(t-.5), w*sin(pi*t)**1.3*.62+.05*sin(2*pi*t)*l) for t in [k/8 for k in range(9)]]
                    dn = [(l*(t-.5), -w*sin(pi*t)**1.3*.38+.05*sin(2*pi*t)*l) for t in [k/8 for k in range(8, -1, -1)]][1:-1]
                    c, e = cos(rad(turn)), sin(rad(turn))
                    flat([(x+a*c-b_*e, y+a*e+b_*c) for a, b_ in (up_+dn)[::-1]], m, lambda a, b_: .0655-.045*(a*a+b_*b_)+z)
                for x, y, l, w, t in ((-.17, .15, .7, .34, 50), (.14, -.1, .82, .36, 40)):
                    blade(x, y, l, w, t, "vobsidL:gloss", .012), blade(x-.02, y+.02, l*.9, w*.42, t+2, "vobsidM:gloss", .017), blade(x-.03, y+.035, l*.72, w*.15, t+3, "vobsidP:gloss", .022)
    for s in (-1, 1):
        with at((s*.67, 0, 1.03), (0, 90*s, 0)):
            lathe([(.075, 0), (.075, .05), (.055, .07), (.05, .1), (0, .11)], BR, n=14, angle=40)
    for s in (-1, 1):
        B((0, 0, .4), (.16, .12, .06), BR, .015)


def opal():
    v = "vburg:velvet"
    pad = S.rough(S.join(S.block((0, 0, .25), (1.16, 1.16, .4), .19), k=.05), .012, .2)
    dent = S.ball((0, 0, .72), (.42, .42, .3))
    folds = lambda p: .014*np.sin(np.arctan2(p[:, 1], p[:, 0])*14)*np.clip(1-np.abs(np.linalg.norm(p[:, :2], axis=1)-.45)/.3, 0, 1)*(p[:, 2] > .25)
    f = S.cut(pad, dent, k=.08)
    S.sculpt(lambda p: f(p)+folds(p), (-.66, -.66, 0), (.66, .66, .55), v, 760, 90)
    sq = soft([(-.585, -.585), (.585, -.585), (.585, .585), (-.585, .585)], .16, 3, True)
    W([(x, y, .24) for x, y in sq], .03, ROPE, 5, closed=True)
    for x in (-1, 1):
        for y in (-1, 1):
            c = (x*.585, y*.585, 0)
            ball((c[0], c[1], .24), .065, ROPE, n=8), T((c[0], c[1], .19), .045, .014, GOLD, n=10, k=4)
            spun([(0, .015), (.075, .005), (.09, .01), (.045, .19)], ROPE, lambda a, i, r, z: (r*(1+(.12 if round(a/30) % 2 else -.1)*(0 < i < 3)), z), 12, c, angle=30)
    with at((0, .03, .83), (22, -30, 0)):
        R3 = (.54, .33, .43)
        wave = lambda p: np.sin(p[:, 0]*9+p[:, 2]*12+1.5*np.sin(p[:, 0]*11-p[:, 2]*8))+.55*np.sin(p[:, 2]*23+p[:, 1]*9+p[:, 0]*6)
        grn = lambda p: np.linalg.norm((p-np.array((.2, -.27, .08)))*np.array((1, .5, 1.5)), axis=1)-.1
        def tone(p):
            w = wave(p[None])[0]
            if min(grn(p[None])[0], grn(p[None]*np.array((-1, -1, 1)))[0]) < 0 and w > -.2:
                return "vopalG:gloss"
            return "vopalY:gloss" if w > .85 else "vopalO:gloss" if w > .05 else "vopalR:gloss"
        S.sculpt(S.ball((0, 0, 0), R3), (-.55, -.45, -.5), (.55, .45, .5), "vopalR:gloss", 1000, 110, tone=tone, lines=(lambda p: wave(p)-.85, lambda p: wave(p)-.05))
        for az, el in ((0, 1), (1, 1), (0, -1), (1, -1)):                            # four claws hold it
            sx, sz = (-1 if az == 0 else 1), el
            p = [(sx*.39*k, y, sz*.31*k) for k, y in ((1.02, .14), (1.07, .02), (1.04, -.13), (.9, -.23), (.7, -.3))]
            W(curve(p, 2), [.05, .07, .08, .085, .085, .08, .065, .045, .012], GOLD, 6)
        W([(.53*cos(rad(a)), .11, .42*sin(rad(a))) for a in range(0, 360, 15)], .045, GOLD, 6, closed=True)
    lathe([(.2, .36), (.3, .38), (.26, .46), (.16, .52)], GOLD, n=20)


if __name__ == "__main__":
    models({"VolcanoRoll": stone, "VolcanoLoud": quake, "VolcanoGlow": jar, "VolcanoHeavy": basalt, "VolcanoFragile": mirror, "VolcanoTreasure": opal})
