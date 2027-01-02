"""The six finds of the theme park, after assets/previews/Concept_Items_Park.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *
import numpy as np

RED, CREAM, GILT, OLD, DARKW = "vfair:chipped", "vcream:chipped", "vbrassY:gilt", "vbrassD:aged", "vdark:oldpaint"
SIDES = (-1, 1)


def gored(rows, pick, c=(0, 0, 0), rot=(0, 0, 0), angle=50, close=True):
    """A skin over rows of points where every field may have its own colour. Rows go upwards, points against the clock."""
    ms, bm = [], bmesh.new()
    V = [[bm.verts.new(p) for p in r] for r in rows]
    n = len(V[0])
    for i, (a, b) in enumerate(zip(V, V[1:])):
        for k in range(n if close else n-1):
            m = pick(i, k)
            if m not in ms:
                ms.append(m)
            j = (k+1) % n
            bm.faces.new((a[k], a[j], b[j], b[k])).material_index = ms.index(m)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.0005)
    with at(c, rot):
        emit(bm, ms, angle)


def round_(r, z, n, start=0., wave=None):
    return [((r+(wave(k) if wave else 0))*cos(2*pi*k/n+start), (r+(wave(k) if wave else 0))*sin(2*pi*k/n+start), z) for k in range(n)]


def lamp(p, r, rot=UP, n=8, rim=GILT, glow="g_warm"):
    with at(p, rot):
        lathe([(r*1.42, 0), (r*1.42, r*.3), (r*1.05, r*.5)], rim, n=n, angle=50)
        lathe([(r, r*.3), (r*.94, r*.8), (r*.6, r*1.25), (0, r*1.45)], glow, n=n, angle=80)


def coconut():
    """Many have thrown at it. It wears a plaster and a medal."""
    n = 24
    prof = [(.27, 0), (.285, .035), (.27, .085), (.13, .115), (.105, .17), (.17, .215), (.33, .27), (.425, .36), (.455, .45)]
    gored([round_(r, z, n) for r, z in prof], lambda i, k: RED if (k//2) % 2 or i == 1 else CREAM)
    T((0, 0, .455), .45, .022, RED, n=24, k=5)
    lathe([(.43, .45), (.3, .34), (0, .3)], "vwine", n=16, inside=False)
    c, r = (0, 0, .79), .5
    dents = [(-19, 50, .075, .055), (9, 46, .07, .055), (-6, 66, .065, .05), (-36, 20, .11, .045), (14, 17, .095, .042), (42, 30, .08, .04), (18, -22, .11, .042), (-62, 44, .08, .03), (100, 15, .12, .04), (170, 30, .12, .04), (-120, 0, .12, .04), (-150, 45, .09, .035), (64, 4, .07, .03)]
    nut = S.ball(c, (r, r, r*1.02))
    holes = [S.ball(sp(c, r+q-d, a, e), q) for a, e, q, d in dents]
    shape = S.cut(nut, *holes, k=.03)
    eyes_ = holes[:3]
    S.sculpt(shape, (-.56, -.56, .2), (.56, .56, 1.34), "vcoco:fur", 1300, 110, tone=lambda p: "vdark:fur" if min(f(p[None].astype("f"))[0] for f in eyes_) < .02 else "vbrown:fur" if min(f(p[None].astype("f"))[0] for f in holes[3:]) < .012 else None)
    for i in range(150):                                                            # fibres that stick out
        a, e = i*137.5, 86-i*.82+u(-6, 6)
        if abs(((a+180) % 360)-180) < 60 and -35 < e < 22:
            continue
        o = Vector(sp(c, r*.98, a, e))
        out = (o-Vector(c)).normalized()
        s = out.cross(Vector((0, 0, 1))+Vector((u(-.5, .5), u(-.5, .5), 0))).normalized()
        w = (out*.55+s*u(-1, 1)+Vector((0, 0, -.25+e/120))).normalized()
        l = u(.1, .23)
        b = [o+s*.01, o-s*.01, o+w*l]
        bm = bmesh.new()
        v = [bm.verts.new(q) for q in b]+[bm.verts.new(q-out*.003) for q in b]
        bm.faces.new(v[:3]), bm.faces.new(v[3:][::-1])
        emit(bm, "vbrownL:fur" if i % 3 else "vcoco:fur", 20)
    with onto(c, r*1.005, -30, -14):                                                # the plaster
        with at(rot=(0, 0, -28)):
            rows = []
            for i in range(9):
                x = -.18+.36*i/8
                h = .062*math.sqrt(max(.04, 1-max(0, (abs(x)-.118)/.062)**2)) if abs(x) > .118 else .062
                rows.append([(x, k*h, -((x*x+(k*h)**2)/(2*r))+.012) for k in (-1, 0, 1)])
            sheet(rows, "vskin:cloth", .018, 60)
            sheet([[(x, y, -((x*x+y*y)/(2*r))+.024) for y in (-.045, .045)] for x in (-.055, 0, .055)], "vamber:cloth", .01, 60)
            for x in (-.13, -.1, .1, .13):
                for y in (-.022, .022):
                    P(disc(.006, 5), .003, "vbear", (x, y, -((x*x+y*y)/(2*r))+.02), b=0)
    with at(), onto(c, r*1.0, 36, -6), at(scale=1.3):
        P([(-.07, -.05), (0, -.05), (-.02, -.235), (-.055, -.2), (-.1, -.225)], .014, "vred:cloth", b=0), P([(0, -.05), (.07, -.05), (.1, -.225), (.05, -.2), (.02, -.235)], .014, "vred:cloth", b=0)
        P(star(14, .108, .088), .03, OLD, (0, 0, .01), b=.006)
        lathe([(.08, .035), (.082, .052), (.066, .056), (.06, .046), (0, .046)], GILT, n=14, angle=40)
        P(star(5, .05, .022), .016, GILT, (0, 0, .046), b=.004)


def organ():
    """Small enough to carry, loud enough for the whole park."""
    w, d = .47, .33
    with at(scale=(1.27, 1, 1)):
        for s in SIDES:                                                                # feet
            for t in SIDES:
                B((s*(w-.06), t*(d-.06), .045), (.2, .2, .09), CREAM, .015)
        B((0, 0, .115), (2*w+.1, 2*d+.1, .06), CREAM, .015)
        B((0, 0, .27), (2*w, 2*d, .27), RED, .015)
        B((0, 0, .42), (2*w+.08, 2*d+.08, .045), RED, .014)
        for s in SIDES:
            B((s*(w-.045), 0, .78), (.09, 2*d-.02, .7), RED, .012)
        B((0, .2, .78), (2*w-.1, .24, .7), "vwine:chipped", .0)                         # the back of the niche
        # front with its arch and its crest
        n = 12
        arch_ = [(.355*cos(pi*i/n), .86+.18*sin(pi*i/n)+(.03 if i in (4, 5, 6, 7, 8) else 0)) for i in range(n+1)]
        inner = [(.355, .46)]+arch_+[(-.355, .46)]
        crest = [(w, 1.1), (w-.02, 1.19), (.33, 1.2), (.24, 1.29), (.12, 1.37), (0, 1.395), (-.12, 1.37), (-.24, 1.29), (-.33, 1.2), (-w+.02, 1.19), (-w, 1.1), (-w, 1.05), (-w, 1.0)]
        outer = [(w, .46)]+crest+[(-w, .46)]
        bm = bmesh.new()
        def both(y):
            return [bm.verts.new((x, y, z)) for x, z in outer], [bm.verts.new((x, y, z)) for x, z in inner]
        (fo, fi), (bo, bi) = both(-d-.01), both(-d+.09)
        for i in range(len(outer)-1):
            for q in ((fo[i], fo[i+1], fi[i+1], fi[i]), (fo[i+1], fo[i], bo[i], bo[i+1]), (fi[i], fi[i+1], bi[i+1], bi[i]), (bo[i+1], bo[i], bi[i], bi[i+1])):
                bm.faces.new(q)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, RED, 30)
        W([(x, -d-.015, z) for x, z in inner], .022, CREAM, 5, angle=70)
        roof = [(w+.02, 1.13), (w+.0, 1.17), (.33, 1.18), (.24, 1.27), (.12, 1.35), (0, 1.375), (-.12, 1.35), (-.24, 1.27), (-.33, 1.18), (-w, 1.17), (-w-.02, 1.13)]
        sheet([[(x, y, z) for y in (-d+.06, d)] for x, z in roof], RED, .04, 40)
        F([(w-.0, 1.12), (w-.02, 1.16), (.33, 1.17), (.24, 1.26), (.12, 1.34), (0, 1.365), (-.12, 1.34), (-.24, 1.26), (-.33, 1.17), (-w+.02, 1.16), (-w, 1.12), (-w, .46), (w, .46)], .04, RED, (0, d, 0), .0)
        # the pipes
        for i, h in enumerate((.25, .34, .43, .52, .5, .41, .32, .24)):
            x, r = -.295+.0843*i, .036
            lathe([(.018, 0), (r, .06), (r, h-.03), (r*.82, h), (0, h-.006)], GILT, (x, -.1, .445), n=8, angle=50)
            B((x, -.1-r, .445+.105), (.036, .012, .035), "vink", 0)
        # gold: a shell on the crest, scrolls and a fan below
        def shell(z, k, y):
            for i in range(7):
                a = rad(90+26*(i-3))
                W([(0, y, z), (.5*k*cos(a), y-.02, z+.5*k*sin(a)), (k*cos(a)*(1-.06*abs(i-3)), y-.005, z+k*sin(a)*(1-.06*abs(i-3)))], [.008, .018, .02], GILT, 4)
            ball((0, y-.012, z), .026, GILT, n=8)
        shell(1.17, .15, -d-.03), shell(.225, .11, -d-.012)
        def curl(pts, r=.016, y=-d-.025):
            W(curve([(x, y, z) for x, z in pts], 2), r, GILT, 4, caps=False)
        for s in SIDES:
            curl([(s*x, z) for x, z in ((.18, 1.27), (.27, 1.2), (.36, 1.15), (.42, 1.1), (.4, 1.04), (.345, 1.06), (.36, 1.1))], .02)
            curl([(s*x, z) for x, z in ((.1, .24), (.17, .2), (.25, .25), (.33, .33), (.405, .31), (.4, .24), (.345, .235), (.35, .275))], .017, -d-.01)
            B((s*(w+.006), 0, .78), (.012, .42, .5), CREAM, .004)
    w *= 1.27
    # the drum
    with at((-.76, -.16, .74), (90, 0, -24)):
        lathe([(.24, -.13), (.25, -.12), (.25, -.08), (.235, -.075), (.235, .075), (.25, .08), (.25, .12), (.235, .13), (.215, .118), (0, .118)], [GILT]*3+["vred:chipped"]+[GILT]*4+["vivory:paper"], n=16, angle=40)
        for i in range(8):
            a = 2*pi*i/8
            C((.25*cos(a), .25*sin(a), 0), .012, .2, OLD, b=0, n=5)
    W([(-.6, -.2, .5), (-.65, -.34, .5), (-.675, -.36, .6), (-.69, -.35, .74)], .015, OLD, 5)
    ico((-.695, -.345, .8), .05, "vlinen:cloth", 2)
    # cymbal and crank
    W(curve([(w-.02, .1, 1.1), (w+.12, .08, 1.14), (w+.1, .06, 1.28), (w+.16, .05, 1.4), (w+.13, .05, 1.52)], 2), .018, OLD, 4)
    lathe([(0, -.014), (.1, -.004), (.19, -.012), (.2, -.006), (.1, .016), (.07, .034), (.03, .05), (0, .055)], ["vbrassD:gilt"]*3+[GILT]*4, (w+.13, .05, 1.54), n=14, angle=60)
    lathe([(.022, .0), (.03, .03), (.02, .055), (0, .06)], GILT, (w+.13, .05, 1.585), n=8)
    with at((w, -.08, .82), (0, 90, 0)):
        lathe([(.075, 0), (.075, .03), (.05, .05), (.045, .12), (0, .125)], GILT, n=12, angle=40)
    W(curve([(w+.09, -.08, .82), (w+.17, -.1, .8), (w+.17, -.12, .68), (w+.19, -.13, .58), (w+.27, -.13, .565)], 2), .024, GILT, 5)
    with at((w+.25, -.13, .565), (0, 90, 0)):
        lathe([(.02, -.01), (.04, .01), (.045, .08), (.034, .14), (0, .15)], "vcrimson:gloss", n=10, angle=60)


def bulbstar():
    """Fell off the middle of the wheel and never went out."""
    r, r2, z0 = .9, .4, .755
    O = [(x, z+z0) for x, z in star(5, r, r2)]
    def scaled(k):
        return [(x*k, (z-z0)*k+z0) for x, z in O]
    with at((0, 0, 0)):
        F(O, .2, "vwine:chipped", (0, .1, 0), .012)
        bm = bmesh.new()                                                            # a golden rim
        A, C_ = scaled(1.0), scaled(.91)
        lv = lambda P_, y: [bm.verts.new((x, y, z)) for x, z in P_]
        rows = [lv(A, -.08), lv(scaled(1.012), -.13), lv(scaled(.985), -.155), lv(C_, -.15), lv(C_, -.1)]
        for a, b in zip(rows, rows[1:]):
            for i in range(10):
                j = (i+1) % 10
                bm.faces.new((a[i], a[j], b[j], b[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, GILT, 25)
        I = scaled(.915)
        for i in range(10):                                                         # ten fields that rise to the middle
            a, b = I[i], I[(i+1) % 10]
            bm = bmesh.new()
            q = [bm.verts.new(p) for p in ((a[0], -.112, a[1]), (b[0], -.112, b[1]), (0, -.165, z0))]
            f = bm.faces.new(q)
            bm.normal_update()
            if f.normal.y > 0:
                bmesh.ops.reverse_faces(bm, faces=[f])
            emit(bm, RED if i % 2 else CREAM, 10)
        for i in range(5):
            a = rad(90+72*i)
            way = (cos(a), sin(a))
            lamp((way[0]*.72, -.125, z0+way[1]*.72), .05)
            for s in SIDES:
                for t, side_ in ((.475, .128),):
                    lamp((way[0]*t-s*way[1]*side_, -.13, z0+way[1]*t+s*way[0]*side_), .05, n=8)
            for t in (.3, .6):
                with at((way[0]*t, -.135-.02*(.6-t), z0+way[1]*t), UP):
                    lathe([(.018, 0), (.012, .014), (0, .018)], OLD, n=6)
        lamp((0, -.15, z0), .125, n=16)
        with at((0, .095, z0), (-90, 0, 0)):                                        # its back: a tin lid with screws
            lathe([(.3, 0), (.3, .03), (.27, .05), (0, .05)], "vsteelD:bare", n=18, angle=40)
            for i in range(4):
                with at((.22*cos(pi/4+pi/2*i), .22*sin(pi/4+pi/2*i), .05)):
                    lathe([(.03, 0), (.02, .018), (0, .02)], OLD, n=6)
        W([(-.3, .1, .62), (0, .3, .02), (.3, .1, .62)], .018, "viron:iron", 5)
        W(curve([(.3, .1, .6), (.42, .2, .5), (.6, .16, .42), (.62, .05, .2), (.7, .0, .1)], 3), .018, "vink:rubber", 5)
        with at((.72, -.01, .075), (0, 62, -20)):
            lathe([(.02, -.05), (.05, -.03), (.055, .05), (0, .055)], "vink:rubber", n=8, angle=50)
            for s in SIDES:
                C((s*.024, 0, .08), .009, .07, GILT, b=0, n=5)


def bumper():
    """It has hit a great many friends, so somebody screwed a bell on."""
    def line(t):                                                                    # from the left end to the right, bulging to the front
        a = rad(78*t)
        return 1.0*sin(a)/sin(rad(78)), .42-.8*cos(a)+.12, a
    def body(prof, pick, n=20, angle=45, hump=lambda x, z: z):
        rows = []
        for i in range(n+1):
            x, y, a = line(-1+2*i/n)
            o = (sin(a)*.8, -cos(a))
            rows.append([(x+o[0]*q, y+o[1]*q, hump(x, z)) for q, z in prof])
        bm, ms = bmesh.new(), []
        V = [[bm.verts.new(p) for p in r] for r in rows]
        k = len(prof)
        for i in range(n):
            for j in range(k):
                m = pick(j)
                if m not in ms:
                    ms.append(m)
                bm.faces.new((V[i][j], V[i+1][j], V[i+1][(j+1) % k], V[i][(j+1) % k])).material_index = ms.index(m)
        bm.faces.new(V[0][::-1]), bm.faces.new(V[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, ms, angle)
    blue, chrome, rub = "vcoast:beaten", "vsteelD:bare", "vink:rubber"
    with at(scale=(1, 1, 1.18)):
        body([(-.16, .02), (.09, .0), (.15, .06), (.16, .16), (.13, .25), (.05, .28), (-.16, .28)], lambda j: rub)
        hump = lambda x: .09*max(0, min(1, (.46-abs(x))/.14))
        body([(-.12, .27), (.05, .27), (.1, .3), (.1, .35), (.06, .38), (.04, .39), (.035, .82), (.07, .83), (.085, .88), (.05, .92), (-.06, .92), (-.09, .88), (-.09, .39)], lambda j: blue if j in (5, 11, 12) else chrome, hump=lambda x, z: z+hump(x) if z > .6 else z)
        def on_it(t, z, lift=.0):
            x, y, a = line(t)
            q = .04+lift
            return at((x+sin(a)*.8*q, y-cos(a)*q, z), (0, 0, degrees(math.atan2(sin(a)*.8, cos(a)))))
        for s in SIDES:                                                                  # cream lightning on both wings
            for z0, t0, t1 in ((.74, .98, .58), (.62, .98, .62), (.5, .98, .7)):
                rows = []
                for i in range(5):
                    f = i/4
                    x, y, a = line(s*(t0+(t1-t0)*f))
                    q = .046
                    h = .046*(1-f)+.004
                    z = z0-.07*f
                    rows.append([(x+sin(a)*.8*q, y-cos(a)*q, z-h), (x+sin(a)*.8*q, y-cos(a)*q, z+h)])
                sheet(rows, "vcream:beaten", .008, 50)
            with on_it(s*.45, .61), at(rot=UP, scale=(1, .85, 1)):                                         # headlamps
                lathe([(.2, -.05), (.215, .02), (.205, .055), (.18, .07), (.165, .055)], chrome, n=18, angle=40)
                lathe([(.167, .05), (.155, .08), (.095, .11), (0, .12)], "g_warm", n=18, angle=80)
                for i in range(-2, 3):
                    B((i*.052, 0, .093-.006*i*i), (.009, .22-.022*i*i, .03), "vsteelD", 0)
            for k in range(3):
                with on_it(s*(.2+.3*k), .15, .1), at(rot=UP):
                    lathe([(.024, 0), (.02, .02), (0, .026)], chrome, n=7)
            # two iron arms that held it to the car
            R((s*.56, .1, .91), (.32, .32, .05), "viron:iron", .03, .01, seg=1)
            F([(-.1, 0), (.1, 0), (.11, .3), (.07, .35), (-.07, .35), (-.11, .3)], .09, "viron:iron", (s*.56, .22, .91), .012)
            for x, y, z, rt in ((s*.56-.045, .125, 1.15, UP), (s*.56+.05, .125, 1.06, UP), (s*.56-.09, -.0, .935, (0, 0, 0)), (s*.56+.09, -.0, .935, (0, 0, 0))):
                with at((x, y, z), rt):
                    lathe([(.05, 0), (.05, .012), (.034, .014), (.034, .05), (0, .055)], "vsteelD:bare", n=6, angle=30)
        # the bell on its bracket
        W(curve([(-.13, -.28, .93), (-.19, -.4, .9), (-.12, -.48, 1.0), (0, -.48, .98)], 2), .032, OLD, 6)
        lathe([(0, .4), (.2, .405), (.25, .4), (.258, .435), (.215, .495), (.165, .6), (.148, .74), (.118, .82), (.06, .87), (.035, .89), (.045, .94), (.035, .97), (0, .98)], ["vbrassD:aged"]*2+[GILT]*10, (0, -.48, 0), n=18, angle=55)
        lathe([(0, .31), (.035, .32), (.042, .35), (.024, .41)], GILT, (0, -.48, 0), n=8, angle=80)


def horse(c, turn, m, md, s=1.):
    """Sugar, in full gallop, 0.5 long."""
    with at(c, (0, 0, turn), s):
        body = S.join(S.ball((0, 0, .0), (.145, .058, .068)), S.ball((.1, 0, .015), (.07, .058, .07)), S.ball((-.1, 0, .012), (.075, .06, .072)), k=.03)
        neck = S.rod((.12, 0, .03), (.2, 0, .16), .055, .036)
        head = S.join(S.rod((.2, 0, .165), (.27, 0, .105), .036, .022), S.rod((.195, .0, .18), (.185, 0, .225), .014, .005), k=.02)
        legs = [S.path(p, [.026, .019, .017, .02], .008) for p in (
            [(.13, .032, -.02), (.2, .034, -.05), (.235, .034, -.12), (.215, .034, -.15)], [(.12, -.032, -.02), (.18, -.034, -.09), (.14, -.034, -.145), (.115, -.034, -.14)],
            [(-.13, .032, -.01), (-.175, .034, -.08), (-.15, .034, -.14), (-.18, .034, -.19)], [(-.12, -.032, -.01), (-.2, -.034, -.07), (-.245, -.034, -.12), (-.275, -.034, -.11)])]
        tail = S.path([(-.16, 0, .03), (-.23, 0, .05), (-.27, 0, .0), (-.29, 0, -.06)], [.02, .034, .03, .008], .01)
        mane = S.path([(.17, 0, .2), (.135, 0, .15), (.095, 0, .09), (.06, 0, .06)], [.022, .03, .028, .012], .01)
        S.sculpt(S.join(S.join(body, neck, head, k=.03), *legs, tail, mane, k=.014), (-.33, -.09, -.24), (.33, .09, .26), m, 330, 110)
        P([(-.06, -.062), (.05, -.062), (.05, .062), (-.06, .062)], .02, md, (0, 0, .062), b=.006)


def carousel():
    """Made of sugar, and it still turns. Do not lick it."""
    pink, pinkD, amber, amberL = "vpink2:gloss", "vrasp:gloss", "vsugar:gloss", "vsugar:gloss"
    dust = "vpink3:plaster"
    n = 20
    base = [(.66, .0), (.71, .05), (.66, .09), (.65, .22), (.7, .26), (.66, .3)]
    gored([round_(r, z, n) for r, z in base], lambda i, k: dust if i in (1, 4) else (pinkD if (k//2) % 2 else amber) if i in (2, 3) else pinkD)
    lathe([(.67, .3), (.3, .325), (0, .325)], [dust, "vpink2:gloss"], n=n)
    for i in range(10):                                                             # scallops of sugar around the base
        a = 36*i+18
        with turned_(a):
            W([(-.2, -.645, .225), (-.11, -.665, .13), (0, -.672, .1), (.11, -.665, .13), (.2, -.645, .225)], .016, dust, 3, caps=False)
    def twist(x, y, z0, z1, r, turns, k=8, rows=9):
        gored([round_(r, z0+(z1-z0)*i/rows, k, 2*pi*turns*i/rows) + [] for i in range(rows+1)], lambda i, j: "vred:gloss" if j % 6 < 3 else "vcream:gloss", (x, y, 0), angle=70)
    twist(0, 0, .32, 1.42, .055, .9, 6, 7)
    for i in range(3):
        a = rad(-90+120*i)
        x, y = .5*cos(a), .5*sin(a)
        twist(x, y, .32, 1.4, .036, 1.0, 6, 7)
        horse((x, y, .82+(.05 if i == 1 else 0)), degrees(a)+90, pink if i == 0 else amberL, pinkD if i else amber, 1.16)
    # the roof
    m = 14
    roof = [(.74, 1.42), (.56, 1.55), (.36, 1.66), (.17, 1.77), (.06, 1.84)]
    gored([round_(r, z, m, pi/m) for r, z in roof], lambda i, k: pinkD if k % 2 else amber, angle=30)
    lathe([(.0, 1.415), (.73, 1.415)], "vpink2:gloss", n=m, inside=True)
    T((0, 0, 1.425), .735, .024, dust, n=20, k=4), T((0, 0, 1.84), .065, .022, dust, n=8, k=4)
    for i in range(m):
        a0, a1 = 2*pi*i/m+pi/m, 2*pi*(i+1)/m+pi/m
        rows = []
        for j in range(4):
            t = j/3
            a = a0+(a1-a0)*t
            drop = .07+.085*math.sin(pi*t)
            rows.append([(.745*cos(a), .745*sin(a), 1.42), (.765*cos(a), .765*sin(a), 1.42-drop)])
        sheet(rows, amber if i % 2 else pinkD, .022, 60)
    lathe(sphere(.088, 1.935, -70, 88, 5), amber, n=12, angle=80)


def turned_(a):
    return at((0, 0, 0), (0, 0, a))


def ticket():
    """Free entry for ever, in solid gold."""
    w, h, k = .8, .46, .11
    def outline(g=0):
        W_, H_, K_ = w-g, h-g, k
        out = []
        for sx, sz, a0 in ((1, -1, 180), (1, 1, 270), (-1, 1, 0), (-1, -1, 90)):
            cx, cz = sx*w, sz*h
            r = K_+g
            arc = [(cx+r*cos(rad(a0-90*i/4)), cz+r*sin(rad(a0-90*i/4))) for i in range(5)]
            out += arc
        return [(x, z) for x, z in out]
    with at((0, .02, .6), (-7, 4, 0)):
        F(outline(), .07, "vbrassY:aged", (0, .035, 0), .012)
        line = outline(.035)
        W([(x, -.038, z) for x, z in line], .012, GILT, 4, closed=True)
        y = -.036
        c = (-.1, .02)
        with at((c[0], y, c[1]), UP):                                               # the wheel
            T((0, 0, 0), .27, .014, GILT, n=20, k=4), T((0, 0, 0), .215, .009, GILT, n=20, k=3)
            lathe([(.045, 0), (.045, .025), (.03, .035), (0, .035)], GILT, n=10, angle=40)
            for i in range(10):
                a = 2*pi*i/10+.3
                W([(0, 0, .006), (.27*cos(a), .27*sin(a), .006)], .0075, GILT, 3, caps=False)
                x, z = .292*cos(a), .292*sin(a)
                P([(x-.034, z-.035), (x+.034, z-.035), (x+.03, z+.005), (x-.03, z+.005)], .034, GILT, b=.005)
                P([(x-.034, z+.018), (x+.034, z+.018), (x, z+.045)], .03, GILT, b=0)
            for s in SIDES:
                P(limb((0, 0), (s*.17, -.37), .014, .018, 2), .03, GILT, b=0)
            P(rect(.5, .03, 0, -.385), .03, GILT, b=.004)
        for x in (-.57, .36):
            with at((x, y, .0), UP):
                pts = star(5, .115, .05)
                bm = bmesh.new()
                top = bm.verts.new((0, 0, .04))
                vs = [bm.verts.new((a, b, 0)) for a, b in pts]
                for a, b in zip(vs, vs[1:]+vs[:1]):
                    bm.faces.new((a, b, top))
                emit(bm, GILT, 5)
        for i in range(13):                                                         # where it would be torn off
            with at((.52, y-.001, -.39+.065*i), UP):
                P(disc(.015, 6), .004, "vink", b=0)
        with at((.67, y, .2), UP):
            lathe([(.062, 0), (.062, .014), (.04, .016)], GILT, n=12, angle=40), P(disc(.04, 10), .006, "vink", b=0)
        red = "vcrimson:cloth"
        W(curve([(.67, -.04, .2), (.72, -.085, .25), (.79, -.06, .24), (.82, -.0, .2)], 2), .03, red, section=[(-1, -.3), (1, -.3), (1, .3), (-1, .3)], angle=40)
        ico((.75, -.07, .215), (.042, .04, .038), red, 1)
        for x1, z1, q in ((.72, -.34, 0), (.86, -.27, 1)):
            rows = []
            for i in range(6):
                t = i/5
                x = .75+(x1-.75)*t+.02*math.sin(t*6+q*2)
                v = .04+.018*t
                rows.append([(x-v, -.085-.02*math.sin(t*5+q), .2+(z1-.2)*t), (x+v, -.085-.02*math.cos(t*4+q), .2+(z1-.2)*t+(.03 if i == 5 else 0))])
            sheet(rows, red, .012, 60)
    dark = "vdark:wood"
    for s in SIDES:                                                                # the stand
        P([(-.15, 0), (.15, 0), (.115, .1), (.1, .27), (.05, .27), (.045, .125), (-.045, .125), (-.07, .2), (-.11, .2)], .15, dark, (s*.44-.075, .0, 0), SIDE, .012)
    B((0, .02, .09), (.78, .09, .075), dark, .01)


if __name__ == "__main__":
    models({"ThemeParkRoll": coconut, "ThemeParkLoud": organ, "ThemeParkGlow": bulbstar, "ThemeParkHeavy": bumper, "ThemeParkFragile": carousel, "ThemeParkTreasure": ticket})
