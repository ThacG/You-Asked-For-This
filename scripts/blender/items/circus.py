"""The six finds of the circus, after assets/previews/Concept_Items_Circus.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def unicycle():
    c, r = (0, 0, .56), .5
    ty, st = "vink:rubber", "vsteelD:bare"
    n = 28
    pts = []
    for i in range(n):
        a = rad(360*i/n)
        x, z = r*cos(a), .56+r*sin(a)
        pts.append((x*(1+.16*max(0, 1-z/.25)), 0, max(.075, z)))
    W(pts, .08, ty, 8, closed=True)
    T(c, .4, .03, st, UP, 24, 5), C(c, .085, .26, st, UP, .02, 12)
    for i, m in enumerate(["vred", "vyellow", "vblue", "vred", "vpurple", "vyellow", "vblue", "vyellow"]):
        a = rad(45*i+10)
        W([(.07*cos(a), 0, .56+.07*sin(a)), (.39*cos(a), 0, .56+.39*sin(a))], [.024, .036], m+":gloss", 6)
    y_ = "vyellow:chipped"
    for s in (-1, 1):
        B((0, s*.13, .86), (.1, .04, .66), y_, .012)
    B((0, 0, 1.2), (.12, .3, .1), y_, .02), C((0, 0, 1.33), .045, .2, st, n=10), B((0, 0, 1.41), (.14, .12, .07), st, .012)
    seat = S.join(S.path([(-.26, 0, 1.53), (-.08, 0, 1.5), (.12, 0, 1.5), (.28, 0, 1.55)], [.09, .1, .1, .085], .05), S.ball((-.2, 0, 1.52), (.13, .15, .08)), k=.05)
    S.sculpt(seat, (-.45, -.25, 1.35), (.45, .25, 1.7), "vred:leather", 260, 70, tone=lambda p: "vcream:leather" if .02 < p[0] < .13 else None, lines=(lambda p: p[:, 0]-.02, lambda p: p[:, 0]-.13))
    W([(0, -.15, .56), (.12, -.19, .46), (.24, -.2, .36)], .035, st, section=[(-1, -.6), (1, -.6), (1, .6), (-1, .6)], angle=30), W([(0, .15, .56), (-.14, .19, .66), (-.24, .2, .74)], .035, st, section=[(-1, -.6), (1, -.6), (1, .6), (-1, .6)], angle=30)
    B((.28, -.32, .32), (.24, .22, .05), st, .012), B((-.24, .3, .74), (.2, .18, .05), st, .012)
    with at((.24, -.33, .35), (0, 4, 0)):                                            # the rest of the clown is still missing
        sole = [(-.17, -.08), (.1, -.09), (.3, -.13), (.48, -.12), (.57, 0), (.48, .12), (.3, .13), (.1, .09), (-.17, .08)]
        P(soft(sole, .06, 1, True), .05, "vcream:rubber", b=.01)
        shoe = S.join(S.ball((.4, 0, .13), (.18, .135, .13)), S.ball((.08, 0, .1), (.28, .09, .1)), S.pipe((-.06, 0, .18), .1, .26, 2), k=.08)
        S.sculpt(S.both(shoe, lambda p: .045-p[:, 2], .005), (-.25, -.2, .03), (.65, .2, .4), "vred:gloss", 420, 80)
        T((-.06, 0, .31), .09, .018, "vcream:leather", n=12, k=4)
        for x, z in ((.06, .25), (.13, .22)):
            W([(x, -.075, z-.02), (x, 0, z+.02), (x, .075, z-.02)], .014, "vyellow:cloth", 4)
        for s in (-1, 1):
            link((.05, s*.08, .29), .06, .03, .012, "vyellow:cloth", (30*s, 0, 20*s), 8, 3)


def baton():
    r_, w_ = "vred:gloss", "vcream:gloss"
    def striped(prof, n=16):
        bm = bmesh.new()
        rows = [[bm.verts.new((r*cos(rad(360*i/n)), r*sin(rad(360*i/n)), z)) for i in range(n)] for r, z in prof]
        for a, b_ in zip(rows, rows[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i])).material_index = (i//2) % 2
        emit(bm, [r_, w_], 80)
    lathe([(0, 0), (.08, 0), (.12, .03), (.13, .08), (.11, .14), (.075, .17)], GOLDD, n=14)
    lathe([(.075, .16), (.08, .3), (.085, .6)], "vcream:cloth", n=10)
    for i in range(6):
        T((0, 0, .2+.065*i), .083, .012, "vmanila:cloth", (10*(-1)**i, 6, 0), 12, 3)
    lathe([(.095, .58), (.095, .62)], GOLDD, n=14)
    striped([(.085, .61), (.11, .7), (.17, .84), (.225, .98), (.24, 1.05)])
    T((0, 0, 1.06), .235, .018, GOLDD, n=20, k=4), lathe([(.24, 1.07), (.25, 1.13), (.24, 1.19)], "g_fire", n=20), T((0, 0, 1.2), .235, .018, GOLDD, n=20, k=4)
    striped([(.24, 1.21), (.235, 1.3), (.2, 1.42), (.15, 1.53), (.115, 1.58)])
    lathe([(.12, 1.57), (.13, 1.6), (.13, 1.65), (.1, 1.69), (0, 1.69)], GOLDD, n=14)


def sandbags():
    n = 20
    for x, y, a0 in ((0, -.42, 0), (-.62, .22, 40), (.62, .22, 80)):
        prof = [(0, 0), (.42, 0), (.5, .1), (.52, .3), (.46, .55), (.34, .78), (.2, .95), (.11, 1.03), (.14, 1.1), (.2, 1.2), (.17, 1.21), (0, 1.12)]
        bm = bmesh.new()
        rows = []
        for i, (r, z) in enumerate(prof):
            row = []
            for k in range(n):
                a = rad(360*k/n+a0)
                q = r*(1+.05*sin(a*3+x*7)+(.09*(-1)**(k//2) if i > 7 else 0))
                row.append(bm.verts.new((x+q*cos(a), y+q*sin(a)*.95, z*(1+.03*sin(a*2+x)))))
            rows.append(row)
        for a, b_ in zip(rows, rows[1:]):
            for k in range(n):
                bm.faces.new((a[k], a[(k+1) % n], b_[(k+1) % n], b_[k])).material_index = (k//2) % 2
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005), bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.0005), bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, ["vred:canvas", "vcream:canvas"], 70)
        wound((x, y), .125, 1.0, "vtan:cloth", .034, 2, 12)
        for i in range(5):
            t = rad(-90+35)
            zz = .25+.1*i
            q = float(np.interp(zz, [p[1] for p in prof[1:8]], [p[0] for p in prof[1:8]]))*1.03
            W([(x+q*cos(t-.12), y+q*sin(t-.12)*.95, zz), (x+(q+.01)*cos(t+.12), y+(q+.01)*sin(t+.12)*.95, zz+.04)], .012, "vdark:cloth", 3)
        W(curve([(x*.95, y*.9, 1.03), (x*.5, y*.5, 1.14), (x*.12, y*.12, 1.2)], 2), .034, "vtan:cloth", 5)
    st = "viron:bare"
    W([(0, .02, .3), (0, .02, 1.62)], [.1, .12], st, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
    F([(-.3, 1.58), (-.12, 1.6), (.12, 1.6), (.3, 1.53), (.33, 1.62), (.2, 1.72), (-.18, 1.73), (-.32, 1.68)], .28, st, (0, .16, 0), .03)
    wound((0, .02), .155, 1.14, "vtan:cloth", .036, 3, 12)


def applause():
    g, r_, c_ = GOLDD, "vred:chipped", "vcream:satin"
    X, Y, z0, z1 = .5, .4, .1, .7
    for x in (-1, 1):
        for y in (-1, 1):
            ball((x*(X-.06), y*(Y-.06), .06), .065, g, n=8), B((x*X, y*Y, (z0+z1)/2), (.09, .09, z1-z0+.06), g, .015)
            for z in (z0+.05, z1-.02):
                ball((x*X, y*(Y+.04), z), .045, GOLD, n=8)
    for z in (z0+.03, z1):
        B((0, 0, z), (2*X, 2*Y+.03, .08), g, .015)
    B((0, 0, .4), (2*X-.02, 2*Y-.04, .56), r_, 0), B((0, 0, z1+.03), (2*X-.06, 2*Y-.06, .03), GOLD, .008)
    for k in range(3):
        F([(-.42+.28*k, .65), (-.14+.28*k, .65), (-.28+.28*k, .16)], .01, c_, (0, -Y+.021, 0), 0)
    with at((X+.02, 0, .42), (0, 90, 0)):
        lathe([(.11, 0), (.11, .04), (.07, .07), (.04, .08), (.04, .12)], g, n=12)
    W(soft([(X+.1, 0, .42), (X+.2, 0, .42), (X+.2, -.1, .3), (X+.3, -.1, .3)], .04, 2), .028, "vsteel:bare", 6), C((X+.4, -.1, .3), .055, .2, "vred:gloss", (0, 90, 0), .025, 10)
    for s in (-1, 1):
        B((s*.2, .24, 1.0), (.05, .05, .62), g, .01), C((s*.42, .24, 1.22), .035, .24, g, n=8), lathe([(.04, 0), (.07, .02), (.07, .06), (.05, .07)], GOLD, (s*.42, .24, 1.33), n=10), ball((s*.42, .24, 1.46), .085, "g_warm", n=12)
        W([(s*.38, .24, 1.2), (s*.42, .24, 1.2)], .02, g, 4)
    sign = lambda k, d: [(-.36*k, 1.06+d), (.36*k, 1.06+d), (.38*k, 1.36-d*.3), (.24*k, 1.4-d*.6), (.15*k, 1.49-d), (-.15*k, 1.49-d), (-.24*k, 1.4-d*.6), (-.38*k, 1.36-d*.3)]
    F(sign(1, 0), .06, g, (0, .25, 0), .012), F(sign(.92, .025), .012, r_, (0, .192, 0), 0), F(sign(.8, .06), .012, c_, (0, .184, 0), 0)
    for a, h in ((-.18, .02), (-.06, .05), (.06, .05), (.18, .02)):                    # clap clap clap
        F([(a+p, 1.25+h*.6+q) for p, q in star(5, .05, .022)], .008, "vyellow:satin", (0, .174, 0), 0)
    for s in (-1, 1):
        spring((s*.27, -.12, z1+.04), .06, .2, 3, .016, "vsteel:bare", 8)
        with at((s*.29, -.13, .98), (8, s*16, 0), (s, 1, 1)):
            w = "vwhite:satin"
            hand = S.join(S.block((0, 0, .1), (.21, .11, .22), .05), *(S.path([(x*.6, 0, .17), (x*1.25, -.01, .3+h)], [.045, .042]) for x, h in ((-.12, .02), (-.02, .07), (.09, .04))), S.path([(.08, 0, .06), (.2, -.02, .14)], [.045, .04]), k=.04)
            S.sculpt(hand, (-.35, -.15, -.05), (.35, .15, .5), w, 280, 70)
            lathe([(.05, -.05), (.08, -.05), (.085, .0), (.07, .02)], w, n=12)


def nose():
    w = "vwhite:velvet"
    cu = S.join(S.block((0, 0, .15), (.98, .98, .28), .13), S.block((0, 0, .17), (.78, .78, .32), .13), k=.18)
    puff = lambda p: S.cut(cu, S.ball((0, 0, .62), .35), k=.08)(p)+.02*np.abs(np.sin(p[:, 0]*6+1.57))*np.abs(np.sin(p[:, 1]*6+1.57))*(p[:, 2] > .16)
    S.sculpt(puff, (-.6, -.6, 0), (.6, .6, .42), w, 620, 90)
    W(soft([(-.47, -.47, .14), (.47, -.47, .14), (.47, .47, .14), (-.47, .47, .14)], .12, 3, True), .024, GOLDD, 5, closed=True)
    for x in (-1, 1):
        for y in (-1, 1):
            lathe([(0, 0), (.06, 0), (.045, .1), (.025, .12), (.045, .16), (0, .19)], GOLDD, (x*.49, y*.49, 0), n=8)
    c, r = (0, 0, .66), .37
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r)
    for v in bm.verts:
        v.co += Vector(c)
    rnd.seed(8)
    for f in bm.faces:
        f.material_index = rnd.choice((0, 0, 1, 1, 2))
    emit(bm, ["vred:gloss", "vruby:gloss", "vrubyL:gloss"], 1, flat=True)
    with at(c, (24, 0, 0)):
        W([(.52*cos(rad(a)), .44*sin(rad(a))+.02, 0) for a in range(-22, 203, 15)], .032, "vsteel:bare", section=[(-.25, -1), (.25, -1), (.25, 1), (-.25, 1)], angle=30)
    for s in (-1, 1):
        ball((s*.385, -.03, .66), (.05, .05, .05), "vsteel:bare", n=8), W([(s*.38, -.03, .66), (s*.5, -.13, .6)], .025, "vsteel:bare", 5)


def laugh():
    v, g, c_ = "vviolet:chipped", GOLDD, "vcream:satin"
    X, Y, H = .46, .42, .62
    for s in (-1, 1):
        B((0, s*(Y-.03), H/2), (2*X-.04, .05, H-.04), v, 0), B((s*(X-.03), 0, H/2), (.05, 2*Y-.04, H-.04), v, 0)
    B((0, 0, .06), (2*X-.06, 2*Y-.06, .05), v, 0)
    for x in (-1, 1):
        for y in (-1, 1):
            B((x*(X-.02), y*(Y-.02), H/2), (.07, .07, H), g, .012)
            for z in (.05, H-.05):
                ball((x*(X-.03), y*(Y+.01), z), .04, GOLD, n=8)
    for z in (.04, H-.02):
        for s in (-1, 1):
            B((0, s*(Y-.02), z), (2*X, .07, .07), g, .01), B((s*(X-.02), 0, z), (.07, 2*Y, .07), g, .01)
    for k in range(3):
        d = [(-.28+.28*k, .32-.21), (-.28+.28*k+.115, .32), (-.28+.28*k, .32+.21), (-.28+.28*k-.115, .32)]
        F(d, .01, c_, (0, -Y+.006, 0), 0)
        for s in (-1, 1):
            with at((0, 0, 0), (0, 0, s*90)):
                F([(x*.88, z) for x, z in d], .01, c_, (0, -X+.006, 0), 0)
    with at((0, Y, H), (-20, 0, 0)):
        B((0, 0, .4), (2*X, .07, .8), v, .015), B((0, -.036, .4), (2*X-.16, .02, .64), "vviolet:velvet", .005)
        for x in (-1, 1):
            B((x*(X-.02), 0, .4), (.06, .09, .82), g, .01)
        B((0, 0, .78), (2*X, .09, .06), g, .01)
    spring((0, 0, .08), .13, .74, 5, .022, "vsteel:bare", 8)
    ruff = [((.27+.05*(-1)**i)*cos(rad(15*i)), (.24+.05*(-1)**i)*sin(rad(15*i)), .8+.035*(-1)**(i//2)) for i in range(24)]
    sheet([[(.1*cos(rad(15*i)), .1*sin(rad(15*i)), .86) for i in range(25)], ruff+ruff[:1]], "vyellow:cloth", .016, 30)
    hc = (0, 0, 1.1)
    ball(hc, (.27, .26, .27), "vcream:gloss", n=16)
    rf = lambda z: math.sqrt(max(.0004, .265**2-(z-1.1)**2))
    wrap([(a, z) for a, z in [(28*cos(rad(t)), 1.06+(.03*abs(cos(rad(t)))**2 if sin(rad(t)) >= 0 else .15*sin(rad(t))+.03*cos(rad(t))**2)) for t in range(0, 360, 24)]], rf, "vcrimson:gloss", .008), wrap([(14*cos(rad(t)), .95+.03*sin(rad(t))) for t in range(0, 360, 45)], rf, "vpink:gloss", .014, rings=1)
    for s in (-1, 1):
        W([sp(hc, .272, s*22+9*cos(rad(b_)), 12+11*sin(rad(b_))) for b_ in range(0, 181, 36)], .013, "vink", 4)
        wrap([(s*46+9*cos(rad(t)), 1.07+.035*sin(rad(t))) for t in range(0, 360, 45)], rf, "vpink:gloss", .006, rings=1)
    ball((0, -.29, 1.12), .055, "vred:gloss", n=10)
    for i in range(10):
        with at(hc, (0, 0, 36*i)), at((0, -.235, .15), (-22, 0, 0)):
            F([(-.07, 0), (.07, 0), (0, .11)], .02, "vyellow:satin", (0, 0, 0), 0)
    lathe([(.255, 1.2), (.262, 1.24), (.25, 1.28)], "vyellow:satin", n=18)
    for i, (pts, m) in enumerate((([(-.08, .02, 1.26), (-.24, 0, 1.4), (-.42, -.03, 1.36), (-.5, -.05, 1.18)], "vviolet:cloth"), ([(.02, .05, 1.26), (.04, .06, 1.48), (.18, .02, 1.58), (.33, -.02, 1.48)], "vyellow:cloth"), ([(.1, 0, 1.25), (.28, 0, 1.36), (.46, -.03, 1.3), (.53, -.05, 1.12)], "vviolet:cloth"))):
        q = curve(pts, 3)
        W(q, [.17-.014*k for k in range(len(q))], m, 9), ball((pts[-1][0], pts[-1][1], pts[-1][2]-.06), .065, GOLD, n=10)
        T((pts[-1][0], pts[-1][1], pts[-1][2]-.06), .064, .008, GOLDD, n=10, k=3)


if __name__ == "__main__":
    models({"CircusRoll": unicycle, "CircusGlow": baton, "CircusHeavy": sandbags, "CircusLoud": applause, "CircusFragile": nose, "CircusTreasure": laugh})
