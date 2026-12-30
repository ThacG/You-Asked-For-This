"""Castle items after assets/previews/Concept_Items_Castle.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *

GOLD, GOLDD = "vgold:gilt", "vgoldD:gilt"


def crown_mark(x, z, w, y, m, side=None):
    """A small crown in relief."""
    pts = [(-.5, 0), (.5, 0), (.62, .62), (.28, .3), (0, .8), (-.28, .3), (-.62, .62)]
    F([(x+a*w, z+b_*w) for a, b_ in pts], .02, m, (0, y, 0), .004)
    for a, b_ in ((.62, .68), (0, .88), (-.62, .68)):
        ico((x+a*w, y-.012, z+b_*w), .1*w, m, 1)


def cannonball():
    R_, c = .64, (0, 0, .62)
    pits = []
    for i in range(34):
        z = 1-2*(i+.5)/34
        a = i*2.39996
        q = math.sqrt(1-z*z)
        if q*sin(a) < -.75 and abs(z) < .6 and q*cos(a) > -.3:
            continue
        r = u(.04, .11)
        k = R_+r*.45
        pits.append(S.ball((k*q*cos(a), k*q*sin(a), c[2]+k*z), r))
    ball_ = S.both(S.rough(S.cut(S.ball(c, R_), *pits, k=.03), .008, .3), lambda p: .012-p[:, 2], .02)
    S.sculpt(ball_, (-.7, -.7, 0), (.7, .7, 1.3), "viron:bare", 1300, 110)
    rf = lambda z: math.sqrt(max(1e-4, R_*R_-z*z))
    def patch(x, z, w, h, m, lift, pts=None, turn=0):
        pts = pts or rect(w, h)
        out = []
        for p, q in pts:
            p, q = p*cos(rad(turn))-q*sin(rad(turn)), p*sin(rad(turn))+q*cos(rad(turn))
            zz = z+q
            out.append((x+p*57.3/rf(zz), zz))
        wrap(out, rf, m, lift, c, 2)
    n, zig = 7, []
    for (x0, y0), (x1, y1) in zip([(-1, -1), (1, -1), (1, 1), (-1, 1)], [(1, -1), (1, 1), (-1, 1), (-1, -1)]):
        for i in range(n):
            for t, k in ((i/n, 1), ((i+.5)/n, .88)):
                x, y = x0+(x1-x0)*t, y0+(y1-y0)*t
                nx, ny = (y1-y0)/2, (x0-x1)/2
                zig.append(((x+nx*(k-1))*.17, (y+ny*(k-1))*.17))
    sx, sz, t = 24, .22, -8
    patch(sx, sz, 0, 0, "vcream:paper", .022, zig, t), patch(sx, sz, .25, .25, "vsky:paper", .03, None, t)
    patch(sx, sz, 0, 0, "vgreen:paper", .034, [(-.125, -.125), (.125, -.125), (.125, -.07), (.03, -.04), (-.06, -.05), (-.125, -.08)], t)
    patch(sx, sz, 0, 0, "vnavy:paper", .038, [(-.07, -.06), (.07, -.06), (.07, .02), (.03, .02), (.03, .07), (-.02, .07), (-.02, .01), (-.07, .01)], t)
    patch(sx, sz, 0, 0, "vred:paper", .042, [(0, .06), (.008, .06), (.008, .085), (.05, .098), (0, .115)], t)
    patch(14, -.12, .42, .19, "vtan:paper", .022, [(-.21, -.095), (.21, -.095), (.21, .075), (.19, .095), (-.19, .095), (-.21, .07)], 12), patch(14, -.12, .35, .13, "vcream:paper", .03, None, 12)
    for q in (.025, -.02):
        patch(14, -.12, 0, 0, "vblue:paper", .036, rect(.24, .014, -.02, q), 12)


def trumpet():
    with at((0, 0, .72), (90, 0, 0)):                                                # along the depth, bell to the front
        def dent(a, i, r, z):
            d = max(0, 1-abs((a-250+180) % 360-180)/38)
            k = (0, 0, 0, 0, 0, 0, .35, .8, 1, 1, .8, .4, 0, 0)[i] if i < 14 else 0
            return r*(1-.24*d*k), z-.03*d*k
        prof = [(.0, -.86), (.075, -.86), (.085, -.8), (.045, -.74), (.04, -.2), (.05, .2), (.085, .4), (.16, .58), (.27, .7), (.31, .735), (.3, .75), (.25, .7), (.14, .56), (.05, .4), (0, .36)]
        spun(prof, [GOLD]*11+[GOLDD]*3, dent, 22)
        for z, r in ((-.7, .06), (-.28, .062), (.02, .068), (.3, .085)):
            C((0, 0, z), r, .07, GOLD, n=12, b=.015)
    lathe([(0, 0), (.22, 0), (.24, .03), (.2, .07), (.1, .11), (.05, .15), (.035, .2), (.06, .24), (.035, .28), (.032, .68)], GOLD, (0, -.12, 0), n=16)
    for y in (.0, .5):
        T((0, y-.02 if y else y+.02, .7), .068, .018, GOLD, UP, 10, 4), W([(0, y, .64), (0, y, .58)], .014, GOLDD, 4)
    X = .02
    rows = [[(X*sin(j*2+i), .0+.5*j/4, .6-.42*i/4-(.0 if i < 4 else .0)-(.12*(abs(j-2)/2) if i == 4 else 0)+(.05 if i == 4 else 0)) for j in range(5)] for i in range(5)]
    sheet(rows, "vblue:cloth", .022, 60)
    e = [rows[i][0] for i in range(5)]+[rows[4][j] for j in range(1, 5)]+[rows[i][4] for i in range(3, -1, -1)]
    W(e, .02, "vyellow:cloth", 4), W([(0, -.03, .6), (0, .53, .6)], .022, GOLD, 5)
    for s in (0, 180):
        with at((0, .25, 0), (0, 0, 90+s)):
            crown_mark(0, .34, .2, -.012, "vyellow:satin")


def teacup():
    j, g = "vjade:gloss", GOLD
    lathe([(0, 0), (.28, 0), (.3, .03), (.52, .08), (.6, .14), (.585, .155), (.5, .115), (.3, .07), (0, .07)], [j]*4+[g, j, j, j], n=26)
    prof = [(.2, .07), (.24, .09), (.17, .14), (.16, .18), (.28, .26), (.39, .4), (.43, .56), (.45, .74), (.455, .77), (.43, .78), (.415, .74), (.4, .69), (0, .69)]
    lathe(prof, [g, g, g, j, j, j, j, g, g, "vcream:gloss", "vcream:gloss", "vtea:gloss"], n=26, angle=60)
    rf = lambda z: float(np.interp(z, [p[1] for p in prof[3:8]], [p[0] for p in prof[3:8]]))
    leaf = lambda a, z, l, t, w=.03: wrap([(a+x*57/rf(z), z+q) for x, q in [(cos(rad(t))*p-sin(rad(t))*s, sin(rad(t))*p+cos(rad(t))*s) for p, s in ((0, 0), (l*.3, w), (l*.65, w*.9), (l, 0), (l*.65, -w*.9), (l*.3, -w))]], rf, "vcream:gloss", .006, rings=1)
    for a0 in (-28, 62, 152, 242):
        for t in (30, 90, 150):
            leaf(a0, .5, .13, t)
        for i in range(6):
            a, z = a0+9+i*9, .48+.05*sin(i*1.25)
            wrap([(a+x*57/rf(z), z+q) for x, q in limb((-.04, -.03*cos(i*1.25)), (.04, .03*cos(i*1.25)), .009, .009, 1)], rf, "vcream:gloss", .006, rings=1)
            if i in (1, 3, 4):
                leaf(a, z, .09, (70, 0, -60, 60, -70)[i], .022)
    d, b_ = "vdragon:satin", "vyellow:satin"                                         # the handle has opinions
    body = curve([(.36, 0, .28), (.5, 0, .24), (.6, 0, .31), (.57, 0, .4), (.5, 0, .36)], 3)
    W(body[::-1], [.022+.0035*i for i in range(len(body))], d, 6)
    main = curve([(.38, 0, .29), (.56, 0, .32), (.72, 0, .44), (.74, 0, .62), (.63, 0, .78), (.58, 0, .92), (.52, 0, 1.03)], 3)
    W(main, [.05, .055, .06, .068, .075, .08, .085, .088, .09, .09, .088, .085, .08, .075, .07, .066, .062, .06, .06][:len(main)], d, 8)
    for i in range(2, len(main)-1, 1):
        x, _, z = main[i]
        way = (Vector(main[i+1])-Vector(main[i-1])).normalized()
        n = Vector((way.z, 0, -way.x))
        p = Vector(main[i])+n*.075
        with at(tuple(p), (0, degrees(math.atan2(n.x, n.z)), 0)):
            lathe([(.022, 0), (0, .06)], b_, n=4, angle=10)
    ball((.45, 0, 1.06), (.1, .075, .075), d, (0, 12, 0), 10), ball((.33, 0, 1.03), (.085, .055, .045), d, (0, 8, 0), 9)
    for s in (-1, 1):
        ball((.42, s*.05, 1.11), (.03, .025, .035), "vwhite:gloss", n=7), ico((.405, s*.068, 1.115), .013, "vink:gloss", 1), ico((.265, s*.025, 1.055), .014, d, 1)
        W([(.49, s*.045, 1.12), (.56, s*.07, 1.19), (.6, s*.07, 1.25)], [.022, .016, .003], b_, 5)
        W(curve([(.6, s*.05, .86), (.52, s*.1, .84), (.44, s*.09, .8), (.36, s*.06 if s < 0 else s*.09, .76 if s > 0 else .7)], 2), .03, d, 6)
        for k in (-1, 0, 1):
            W([(.36, s*.075+.02*k, .77 if s > 0 else .71), (.32, s*.075+.034*k, .735 if s > 0 else .67)], [.016, .005], b_, 4)
        ribs = [[(.66, s*.06, .8), (.68, s*.06, .74), (.7, s*.06, .68)], [(.78, s*.2, 1.02), (.8, s*.17, .86), (.78, s*.12, .7)], [(.9, s*.3, 1.12), (.92, s*.26, .9), (.86, s*.18, .74)]]
        sheet(ribs, "vlime:satin", .016, 60)
        W([ribs[0][0], ribs[1][0], ribs[2][0]], [.026, .02, .006], d, 5)


def winch():
    w, l, ir = "vbrown:wood", "vbrownL:wood", "viron:bare"
    for x in (-.78, .78):
        B((x, 0, .13), (.28, 1.6, .24), l, .03)
        for s in (-1, 1):
            W([(x, s*.62, .2), (x, s*.12, 1.36)], .15, w, section=[(-1, -.8), (1, -.8), (1, .8), (-1, .8)], angle=30), C((x*1.0, s*.66, .13), .06, .3, ir, (0, 90, 0), .015, 8)
        B((x, 0, 1.42), (.32, .5, .2), l, .035)
    B((0, 0, 1.42), (1.4, .24, .2), w, .03), B((0, .62, .12), (1.4, .2, .16), w, .02), B((0, -.62, .12), (1.4, .2, .16), w, .02)
    z = .78
    C((0, 0, z), .4, 1.26, l, (0, 90, 0), .02, 16)
    for x in (-.52, .52):
        with at((x, 0, z), (0, 90, 0)):
            tube((0, 0, -.09), .3, .5, .18, ir, b=.02, n=16)
        for a in range(8):
            ico((x, .5*cos(rad(45*a)), z+.5*sin(rad(45*a))), .035, "vsteel:bare", 1)
    for i in range(6):
        T((-.35+.14*i, 0, z), .43, .078, "vtan:canvas", (0, 93, 0), 14, 5)
    W(curve([(.35, -.44, z), (.36, -.5, .5), (.3, -.55, .28)], 3), .06, "vtan:canvas", 6)
    C((.98, 0, z), .07, .42, ir, (0, 90, 0), .02, 10)
    with at((1.1, 0, z), (0, 90, 0)):
        T((0, 0, 0), .4, .055, ir, n=18, k=6), C((0, 0, .01), .1, .16, ir, n=10, b=.02)
        for a in range(6):
            with at(rot=(0, 0, 60*a+20)):
                W([(.05, 0, 0), (.42, 0, 0)], .035, w, 6), lathe([(0, .42), (.035, .42), (.045, .5), (.07, .58), (.05, .66), (0, .67)], l, rot=(0, 90, 0), n=8)
    B((-.05, 0, 1.55), (.34, .2, .06), ir, .012), C((-.05, 0, 1.6), .05, .1, "vsteel", n=8)
    lathe([(.24, 1.62), (.25, 1.63), (.24, 1.7), (.18, 1.79), (.07, 1.83), (.06, 1.86), (0, 1.87)], "vsteel:gloss", (-.05, 0, 0), n=18)
    lathe([(0, 1.625), (.24, 1.62)], "viron", (-.05, 0, 0), n=18)
    W([(.1, -.05, 1.64), (.26, -.12, 1.66)], .022, "vsteelD", 5), ball((.32, -.14, 1.67), (.09, .05, .03), "viron:satin", n=8)


def helmet():
    st, dk = "vsteelD:bare", "viron:bare"
    lathe([(0, 0), (.36, 0), (.4, .03), (.4, .1), (.35, .14)], st, (0, 0, 0), n=20, scale=(1, 1, 1))
    for i in range(10):
        a = rad(36*i+18)
        ico((.4*cos(a), .4*sin(a), .065), .025, "vwhite:bare", 1)
    lathe([(.35, .12), (.37, .3), (.41, .55), (.41, .7), (.36, .87), (.25, 1.0), (.1, 1.06), (0, 1.07)], st, n=20)
    W([(0, -.38, .84)]+[(0, .42*cos(rad(a)), .66+.43*sin(rad(a))) for a in range(150, -1, -25)], .03, st, 5)
    def face(rows, m, push, thick=.03, r=.43):
        out = []
        for z, k, p in rows:
            row = []
            for a in range(-84, 85, 14):
                q = r*k
                nose = p*max(0, 1-abs(a)/60)
                row.append((q*sin(rad(a)), -q*cos(rad(a))-nose, z+nose*push))
            out.append(row)
        sheet(out, m, thick, 40)
    face([(.88, .9, .0), (.8, 1.02, .08), (.71, 1.06, .2)], st, 0)
    face([(.72, 1.0, .165), (.5, 1.0, .165)], "g_warm", 0, .01)
    face([(.52, 1.05, .2), (.42, 1.05, .2), (.3, 1.0, .14), (.17, .92, .04)], st, 0)
    for a in (-70, -46, -23, 0, 23, 46, 70):
        nose = .185*max(0, 1-abs(a)/60)
        q = .435
        W([(q*sin(rad(a)), -q*cos(rad(a))-nose, .73), (q*sin(rad(a)), -q*cos(rad(a))-nose, .49)], .022, st, 4)
    for s in (-1, 1):
        C((s*.43, 0, .62), .12, .07, dk, (0, 90, 0), .02, 14), C((s*.46, 0, .62), .06, .06, st, (0, 90, 0), .015, 10)
        for i in range(3):
            ico((s*(.12+.09*i), -.5+.05*i, .33+.0*i), .018, "vink", 1)
    C((0, .02, 1.1), .1, .12, dk, n=12, b=.015)
    for x, l, k, m in ((0, 1, 1, "vred"), (-.05, .92, .9, "vcrimson"), (.05, .92, .9, "vcrimson"), (0, .78, .78, "vred")):   # feather
        p = curve([(x*.4, .02, 1.14), (x, -.04*k, 1.32*k+.18*(1-k)*6*.18+.0), (x*1.4, .12, 1.52*k+(1-k)*1.2), (x*1.8, .36*l, 1.5*k+(1-k)*1.1), (x*1.6, .52*l, 1.28*k+(1-k)*.9), (x, .56*l, 1.06+.1*(1-l)*5)], 3)
        n = len(p)
        W(p, [.05+.085*sin(pi*min(1, (i+1)/n))**.8 for i in range(n-1)]+[.01], m+":cloth", section=[(-.55, -1), (.55, -1), (.8, 0), (.55, 1), (-.55, 1), (-.8, 0)], angle=50)
    R((0, .47, .3), (.34, .16, .44), "vivory:satin", .05, .03, seg=2)
    B((0, .4, .5), (.2, .14, .24), dk, .02)
    for x in (-.08, .08):
        B((x, .6, .52), (.03, .2, .08), "vsteel:satin", .01)


def crown():
    g = GOLD
    lathe([(.54, 0), (.6, 0), (.62, .03), (.62, .09), (.585, .12), (.6, .4), (.64, .43), (.64, .47), (.6, .49), (.57, .46), (.55, .12), (.54, 0)], [g]*9+[GOLDD]*2, n=24)
    for i in range(6):
        a = 60*i
        with at(rot=(0, 0, a)):
            with at((0, -.6, .27), (93, 0, 0)):                                      # a small clock instead of a jewel
                lathe([(.0, .03), (.13, .03)], "vwhite:gloss", n=12), lathe([(.13, .02), (.135, .05), (.165, .05), (.175, .0)], g, n=12)
                P(limb((0, 0), (0, .09), .011, .005, 1), .008, "vink:satin", (0, 0, .031), b=0), P(limb((0, 0), (.06*cos(i), .06*sin(i)), .012, .008, 1), .008, "vink:satin", (0, 0, .031), b=0)
                for k in range(4):
                    P(rect(.014, .03, 0, .108), .006, "vink:satin", (0, 0, .031), (0, 0, 90*k), b=0)
            with at((0, -.63, .46), (7, 0, 0)):                                      # and a hand instead of a point
                hh = 1.0 if i == 0 else .82
                F([(-.045, 0), (.045, 0), (.035, .34*hh), (.09, .46*hh), (0, .8*hh), (-.09, .46*hh), (-.035, .34*hh)], .05, g, (0, .025, 0), .012)
                F([(-.028, .45*hh), (0, .39*hh), (.028, .45*hh), (0, .62*hh)], .06, "vdark:satin", (0, .03, 0), 0)
                C((0, 0, .02), .075, .08, g, UP, .015, 8), C((0, -.03, .02), .03, .06, GOLDD, UP, 0, 6)
        with at(rot=(0, 0, a+30)):
            ball((0, -.62, .5), .045, g, n=6)
    v = lambda p: np.minimum(S.ball((0, 0, .42), (.55, .55, .36))(p)+.05*np.abs(np.sin(np.arctan2(p[:, 1], p[:, 0])*2))**.5*0-.03+.05*np.exp(-(np.sin(np.arctan2(p[:, 1], p[:, 0])*2.5)/.25)**2)*np.clip(np.hypot(p[:, 0], p[:, 1])*2, 0, 1), 9)
    S.sculpt(v, (-.6, -.6, .3), (.6, .6, .9), "vcrimson:velvet", 260, 80, keep=lambda q: q[2] > .4)
    top = lambda x, y: .42+.385*math.sqrt(max(0, 1-(x*x+y*y)/.335))
    def stain(r0, r1, a0, a1, lift):
        n, bm = 18, bmesh.new()
        rows = []
        for r in (r0, r1):
            rows.append([bm.verts.new((.17+(r+.01*sin(i*2.3))*cos(rad(a0+(a1-a0)*i/n)), -.13+(r+.01*sin(i*2.3))*sin(rad(a0+(a1-a0)*i/n)), top(.17+r*cos(rad(a0+(a1-a0)*i/n)), -.13+r*sin(rad(a0+(a1-a0)*i/n)))+lift)) for i in range(n+1)])
        for i in range(n):
            bm.faces.new((rows[0][i], rows[1][i], rows[1][i+1], rows[0][i+1]))
        emit(bm, "vtea:velvet", 80)
    stain(.13, .175, 0, 360, .005)


if __name__ == "__main__":
    models({"CastleRoll": cannonball, "CastleLoud": trumpet, "CastleFragile": teacup, "CastleHeavy": winch, "CastleGlow": helmet, "CastleTreasure": crown})
