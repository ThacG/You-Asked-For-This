"""The six finds of the arctic, after assets/previews/Concept_Items_Arctic.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

SNOW, ICE = "vsnow:plaster", ["viceA:gloss", "viceB:gloss", "viceC:gloss"]


def heap(parts, amount=.02, tris=300, lo=None, hi=None, fine=70, k=.06, seed=0):
    """Snow that lies on something, made of balls."""
    f = S.rough(S.join(*[S.ball(c, r) for c, r in parts], k=k), amount, .12, seed)
    lo = lo or [min(c[i]-r[i] for c, r in parts)-.05 for i in range(3)]
    hi = hi or [max(c[i]+r[i] for c, r in parts)+.05 for i in range(3)]
    S.sculpt(f, lo, hi, SNOW, tris, fine)


def snowball():
    c, r = (0, 0, .59), .6
    thumb = S.ball(sp(c, r+.05, 14, 14), (.24, .15, .31), (0, 0, 14))
    ball_ = S.both(S.rough(S.ball(c, r), .013, .1), lambda p: .0-p[:, 2], .02)
    f = S.cut(ball_, thumb, k=.05)
    S.sculpt(f, (-.68, -.68, 0), (.68, .68, 1.25), SNOW, 1900, 120, tone=lambda p: "vsnowB:plaster" if thumb(p[None].astype("f"))[0] < .012 else None, lines=(lambda p: thumb(p)-.012,))
    with onto(c, r-.095, 14, 14), at(rot=(0, 0, 0)):                                 # whoever made it
        for i, q in enumerate((.03, .068, .106, .144, .182)):
            W([(q*.85*cos(rad(a)), q*1.35*sin(rad(a))-.02*i, .012+.1*q*q*8) for a in range(-40, 230, 30)], .011, "viceA", 3, caps=False)
    for x, y, h, q, rot in ((-.2, .05, .5, .15, (0, -14, 0)), (-.42, .0, .32, .1, (0, -38, 30)), (.05, .06, .3, .09, (0, 14, 60))):
        z = (r*r-x*x-y*y)**.5+c[2]-.08
        gem((x, y, z), q, h, rot, ICE, tip=.32)


def bell():
    w, b_ = "voak:timber", BRASS
    def beam(c, size, rot=(0, 0, 0)):
        B(c, size, w, .025, rot, 2)
    beam((0, 0, .09), (1.2, .46, .18)), beam((0, 0, 1.29), (1.2, .3, .2))
    for s in (-1, 1):
        beam((s*.44, 0, .7), (.2, .24, 1.08), (0, 2*s, 0))
        with at((s*.31, 0, 1.16), (0, 45*s, 0)):
            B((0, 0, 0), (.26, .22, .09), w, .02)
        for z, y in ((1.29, -.15), (.09, -.23)):
            with at((s*.45, y, z), UP):
                lathe([(.045, 0), (.04, .025), (.02, .04), (0, .045)], b_, n=10)
        heap([((s*.46, 0, 1.39), (.16, .17, .055)), ((s*.36, -.04, 1.385), (.12, .1, .035)), ((s*.52, -.1, 1.36), (.07, .08, .07))], .012, 170, fine=50, seed=s+3)
        heap([((s*.46, -.13, .19), (.16, .1, .06)), ((s*.38, -.14, .2), (.1, .07, .1)), ((s*.33, -.1, .18), (.1, .1, .04))], .012, 150, fine=50, seed=s+6)
    W(soft([(0, -.165, 1.1), (0, -.165, 1.41), (0, .165, 1.41), (0, .165, 1.1)], .05, 2), .075, b_, section=FLAT_X, angle=40)
    C((0, -.17, 1.27), .03, .05, b_, UP, .01, 8)
    C((0, 0, 1.13), .06, .14, b_, n=10)
    k = [(.39, .55), (.405, .585), (.36, .64), (.3, .73), (.265, .85), (.245, .97), (.2, 1.05), (.12, 1.1), (0, 1.11)]
    lathe(k, b_, n=26, angle=50), lathe([(0, 1.0), (.2, .97), (.24, .8), (.3, .66), (.37, .555), (.39, .55)], "vbrassD:gilt", n=22, inside=True)
    for z, r in ((.98, .246), (.72, .306)):
        T((0, 0, z), r, .013, b_, n=26, k=4)
    n = 28                                                                           # frost on the rim, hanging in small teeth
    spun([(.33, .675), (.352, .672), (.425, .6), (.425, .56), (.4, .535)], SNOW, lambda a, i, r, z: (r+.012*sin(rad(a*7)), z+((.022*sin(rad(a*5))+.018*sin(rad(a*11))) if i < 2 else -.022*abs(sin(rad(a*7))) if i > 2 else 0)), n, angle=70)
    ball((0, 0, .54), .09, b_, n=10), C((0, 0, .75), .022, .4, "viron:satin", n=6)
    W([(0, 0, .47), (0, 0, .33)], .03, "vred:cloth", 6), ball((0, 0, .34), (.065, .06, .05), "vred:cloth", n=8)
    for i in range(6):
        a = 60*i
        W([(0, 0, .32), (.04*cos(rad(a)), .04*sin(rad(a)), .27), (.055*cos(rad(a)), .055*sin(rad(a)), .2)], [.02, .02, .015], "vred:cloth", 4)


FLAT_X = [(-.16, -1), (.16, -1), (.16, 1), (-.16, 1)]


def aurora():
    body = [(.0, .03), (.33, .03), (.42, .12), (.51, .28), (.55, .48), (.53, .67), (.45, .84), (.32, .97), (.21, 1.05), (.18, 1.13), (.18, 1.25)]
    lathe(body, ["vtealD:gloss"]*3+["vnightB:gloss"]*2+["vnight:gloss"]*3+["viceB:gloss"]*2, n=30, angle=80)          # the bottle is full of night
    lathe([(0, 0), (.34, 0), (.385, .025), (.37, .07), (.33, .09)], "viceA:gloss", n=24), T((0, 0, 1.28), .205, .05, "viceA:gloss", n=22, k=6), T((0, 0, 1.08), .2, .018, "viceA:gloss", n=20, k=4)
    zs, rs = [p[1] for p in body], [p[0] for p in body]
    rf = lambda z: float(np.interp(z, zs, rs))
    def put(a, z, lift):
        z = min(max(z, .1), 1.1)
        return (sin(rad(a))*(rf(z)+lift), -cos(rad(a))*(rf(z)+lift), z)
    for turn in (0, 180):                                                            # curtains of light, one in front and one behind
        rows, n = [], 26
        for i in range(n+1):
            t = i/n
            a = turn+(50-14*t)*cos(2.15*pi*t+.15)+2
            z, w = .15+.66*t, (.3+.04*sin(11*t))*sin(pi*min(1, .2+.74*t))**.6
            rows.append([put(a, z+w*k, l) for k, l in ((0, .012), (.3, .028), (.62, .02), (1, .008))])
        for k, m, h in ((0, "g_mint", .02), (1, "vmintL:gloss", .012), (2, "vteal:gloss", .008)):
            sheet([[r[k], r[k+1]] for r in rows], m, h)
    for i in range(16):
        ico(put(97*i, .2+(i*.37) % .75, 0), .011, "vwhite", 1)
    for a, z0, z1 in ((-58, .5, .82), (-52, .3, .42), (66, .62, .78)):               # the shine that says glass
        sheet([[put(a-2.5, z0+(z1-z0)*t, .006), put(a+2.5, z0+(z1-z0)*t, .006)] for t in (0, .5, 1)], "vwhite:gloss", .006)
    g = S.rough(S.pipe((0, 0, 1.46), .19, .34, r2=.225), .008, .08)
    S.sculpt(g, (-.3, -.3, 1.24), (.3, .3, 1.7), "vcork:plaster", 260, 50)
    for i in range(2):
        T((0, 0, 1.12+.035*i), .2, .022, "vtan:cloth", (3-6*i, 0, 0), 18, 4)
    W(curve([(.17, -.09, 1.15), (.32, -.18, 1.17), (.45, -.27, 1.1), (.52, -.3, 1.01)], 3), .018, "vtan:cloth", 5)
    with at((.52, -.33, .99), (-6, -16, 22)):
        tag(.3, .5, "vmanila:paper")


def fish():
    Y = .9
    chunk((2.4, 2*Y, 1.8), ["viceA:gloss", "viceB:gloss", "viceC:gloss", "viceA:gloss"], (7, 5, 6), .09, 11, window=(1.75, 1.25, .95, .62), inner="viceD:gloss", seed=4)
    for x, z, r in ((-.62, 1.36, .055), (-.5, 1.47, .035), (-.7, 1.2, .03), (.68, 1.42, .04), (.6, .52, .03)):
        ball((x, -Y+.36, z), r, "viceC:gloss", n=6)
    for x, z, r, rot in ((-.8, .42, .13, (30, 35, 0)), (.82, .45, .12, (30, -40, 0)), (.8, 1.45, .1, (150, -30, 0)), (-.82, 1.42, .1, (150, 35, 0))):
        gem((x, -.45, z), r, .42, rot, ICE)                                          # ice that broke inside
    with at((-.08, -.5, 1.04), (0, -10, -34), .84):                                  # it looks out and cannot believe it
        body = S.join(S.ball((.05, 0, 0), (.62, .3, .42)), S.ball((.42, 0, .02), (.3, .25, .3)), S.path([(-.4, 0, 0), (-.72, 0, .02)], [.2, .09], .1), k=.12)
        mouth = S.ball((.77, 0, -.05), (.15, .12, .16))
        body = S.cut(S.join(body, S.ball((.66, 0, -.06), (.13, .18, .22)), k=.05), mouth, k=.02)
        S.sculpt(body, (-.9, -.4, -.5), (.85, .4, .5), "vfish:gloss", 900, 110, tone=lambda p: "vwine" if mouth(p[None].astype("f"))[0] < .01 and p[0] > .62 else "vbutter:gloss" if p[2] < -.17-.1*max(0, -p[0]) else None, lines=(lambda p: p[:, 2]+.17+.1*np.maximum(0, -p[:, 0]),))
        o, r_ = "vfishD:gloss", "vorange:gloss"
        for s in (-1, 1):
            ball((.45, s*.215, .15), (.145, .1, .15), "vwhite:gloss", n=12), ball((.49, s*.3, .15), (.055, .035, .06), "vink:gloss", n=8), ball((.475, s*.33, .175), .016, "vwhite", n=5)
            sheet([[(.12, s*.29, -.06), (.12, s*.29, -.2)], [(-.06, s*.4, -.02), (-.02, s*.4, -.24)], [(-.22, s*.46, .0), (-.16, s*.46, -.32)]], r_, .035)
            for k in range(3):                                                       # scales
                for j in range(3):
                    x, z = -.02-.17*k-.05*(j % 2), .15-.14*j
                    q = S.touch(body, (x, s*1, z), (0, -s, 0), 2)
                    if q:
                        T((q[0], q[1]*1.0, q[2]), .06, .012, o, (90, 0, 0), 6, 3, 180, 90)
        sheet([[(.3, 0, .36), (.3, 0, .4)], [(.12, 0, .38), (.06, 0, .66)], [(-.12, 0, .36), (-.22, 0, .62)], [(-.34, 0, .24), (-.5, 0, .4)]], o, .05)
        for z, e in ((.02, .36), (-.02, -.32)):
            sheet([[(-.62, 0, z+.05), (-.62, 0, z-.05)], [(-.84, 0, z+e*.6), (-.88, 0, z+e*.05)], [(-1.02, 0, z+e*1.15), (-1.08, 0, z+e*.35)]], r_, .045)
    with at((.2, -.955, .42), (86, 0, 0)):
        label(1.2, .5)


def flake():
    m = ICE
    c = (0, 0, .92)
    lathe([(0, 0), (.46, 0), (.48, .03), (.44, .13), (.41, .15), (.36, .14), (.36, .1), (0, .1)], BRASS, n=28)
    n = 24
    spun([(.37, .12), (.385, .19), (.35, .26), (.26, .28), (.18, .24), (.15, .17), (0, .16)], "vnavyD:velvet", lambda a, i, r, z: (r*(1-.12*(round(a/15) % 2)*(0 < i < 5)), z), n, angle=70)
    def bar(a, b_, r, seed=0):                                                       # a flat crystal between two points in XZ
        a, b_ = Vector((a[0], 0, a[1])), Vector((b_[0], 0, b_[1]))
        t = (b_-a).normalized()
        s = Vector((t.z, 0, -t.x))
        y = Vector((0, 1, 0))
        bm = bmesh.new()
        ring_ = lambda p, k: [bm.verts.new(p+s*x*k+y*d*k*1.0) for x, d in ((r, 0), (r*.5, r*.9), (-r*.5, r*.9), (-r, 0), (-r*.5, -r*.9), (r*.5, -r*.9))]
        rows = [ring_(a, 1), ring_(b_-t*r*1.1, 1.08), ring_(b_, .25)]
        for k, (p, q) in enumerate(zip(rows, rows[1:])):
            for i in range(6):
                bm.faces.new((p[i], p[(i+1) % 6], q[(i+1) % 6], q[i])).material_index = (i+k+seed) % 3
        bm.faces.new(rows[2]).material_index = 2
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, m, 1)
    for i in range(6):
        a = 60*i+90
        at_ = lambda q, off=0, e=0: (c[0]+q*cos(rad(a))+e*cos(rad(a+off)), c[2]+q*sin(rad(a))+e*sin(rad(a+off)))
        long = .68 if a != 270 else .74
        bar(at_(0), at_(long), .1, i)
        for s in (-1, 1):
            if a != 270:
                bar(at_(.38), at_(.38, 58*s, .31), .08, i+1)
            else:
                bar(at_(.34), at_(.34, 58*s, .27), .08, i+1)
            bar(at_(.1), at_(.1, 40*s, .22), .06, i+2)
    for s in (-1, 1):
        C((0, s*.075, c[2]), .075, .06, "viceC:gloss", (90, 0, 0), .02, 6)


def present():
    r, g = "vred:chipped", "vgold:gilt"
    B((0, 0, .5), (1.34, 1.34, 1.0), r, .025), B((0, 0, 1.06), (1.44, 1.44, .3), r, .03)
    for s in (-1, 1):                                                                # the ribbon goes around both ways
        for rot in (0, 90):
            with at(rot=(0, 0, rot)):
                B((.0, s*.675, .46), (.26, .03, .92), g, .008), B((0, s*.725, 1.06), (.27, .03, .33), g, .008)
    for rot in (0, 90):
        with at(rot=(0, 0, rot)):
            B((0, 0, 1.215), (.27, 1.48, .03), g, .008)
    bow((0, 0, 1.22), .56, g, True, .13)
    heap([((-.5, -.5, 1.21), (.26, .26, .075)), ((-.66, -.4, 1.16), (.09, .3, .1)), ((-.42, -.68, 1.14), (.3, .07, .12)), ((-.6, -.7, 1.08), (.09, .06, .14)), ((-.35, -.71, 1.05), (.06, .05, .12))], .018, 420, seed=1)
    heap([((.5, -.48, 1.21), (.26, .28, .075)), ((.67, -.42, 1.16), (.08, .3, .1)), ((.46, -.68, 1.15), (.27, .07, .1)), ((.7, -.55, 1.05), (.05, .07, .14))], .018, 380, seed=2)
    heap([((-.46, .48, 1.21), (.27, .27, .08)), ((-.68, .42, 1.15), (.07, .24, .12))], .018, 200, seed=3), heap([((.48, .5, 1.21), (.27, .25, .08)), ((.68, .5, 1.15), (.07, .2, .13))], .018, 200, seed=4)
    W(curve([(.05, -.2, 1.3), (.16, -.6, 1.3), (.24, -.77, 1.2), (.27, -.79, 1.03)], 3), .022, "vtan:cloth", 5)
    with at((.28, -.8, .99), (-4, -10, 4)):
        tag(.6, .68, "vcream:paper")
        with at((0, -.016, -.38), (0, 0, 0), 1.3):                                                   # it turns around: back to where it came from
            pts = [(.12, .1), (-.02, .1)]
            strokes([(-.02, .1), (.07, .09), (.12, .03), (.09, -.04), (.0, -.06), (-.08, -.06)], .022, "vred", .008, y=0)
            F([(-.08, -.13), (-.08, .01), (-.18, -.06)], .008, "vred", (0, 0, 0), 0)


if __name__ == "__main__":
    models({"ArcticRoll": snowball, "ArcticLoud": bell, "ArcticGlow": aurora, "ArcticHeavy": fish, "ArcticFragile": flake, "ArcticTreasure": present})
