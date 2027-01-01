"""The six finds of the moon, after assets/previews/Concept_Items_Moon.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def crescent(r, k=.72, off=.42, turn=0, n=14):
    """Outline of a moon that opens to the right."""
    a0 = math.acos(max(-1, min(1, (r*r+(off*r)**2-(k*r)**2)/(2*r*off*r))))
    a1 = math.atan2(r*sin(a0), r*cos(a0)-off*r)
    out = [(r*cos(a0+(2*pi-2*a0)*i/n), r*sin(a0+(2*pi-2*a0)*i/n)) for i in range(n+1)]
    inn = [(off*r+k*r*cos(-a1-(2*pi-2*a1)*i/n), k*r*sin(-a1-(2*pi-2*a1)*i/n)) for i in range(n+1)][1:-1]
    c, e = cos(rad(turn)), sin(rad(turn))
    return [(x*c-y*e, x*e+y*c) for x, y in out+inn]


def cheese():
    f = S.both(S.pipe((0, 0, .52), .69, 1.0), S.ball((0, 0, .44), (.8, .8, .68)), .1)
    a0, a1 = -74, -32                                                                # somebody had a slice
    n0, n1 = np.array((-sin(rad(a0)), cos(rad(a0)), 0)), np.array((sin(rad(a1)), -cos(rad(a1)), 0))
    wedge = lambda p: -np.minimum(p @ n0.astype("f"), p @ n1.astype("f"))
    f = S.both(f, lambda p: -wedge(p), .02)
    g = np.random.default_rng(5)
    pits = [((-.1, -.24, 1.05), .2), ((.24, .16, 1.06), .23), ((-.36, .14, 1.02), .15), ((.05, .5, 1.0), .14), ((-.46, -.24, .93), .1), ((.52, -.02, .93), .12), ((-.02, .1, 1.08), .07), ((-.24, .42, 1.0), .09)]
    for i in range(20):
        a, z = 47*i+20, .2+.6*((i*.37) % 1)
        if -122 < (a+180) % 360-180 < -76:
            continue                                                                 # room for the seal
        pits.append(((.72*cos(rad(a)), .72*sin(rad(a)), z), float(g.uniform(.06, .15))))
    for t, z, r, a in ((.3, .6, .1, a1), (.5, .36, .07, a1), (.52, .74, .06, a1), (.2, .32, .05, a1), (.35, .5, .09, a0), (.55, .7, .06, a0), (.5, .28, .06, a0)):
        pits.append(((t*cos(rad(a)), t*sin(rad(a)), z), r))
    f = S.cut(f, *[S.ball(c, r) for c, r in pits], k=.025)
    S.sculpt(f, (-.75, -.75, 0), (.75, .75, 1.15), "vcheeseR:food", 2300, 130, tone=lambda p: "vcheeseL:food" if abs(wedge(p[None].astype("f"))[0]) < .012 and np.hypot(p[0], p[1]) < .665 else None)
    a = -112
    with at((.7*cos(rad(a)), .7*sin(rad(a)), .58), (0, 0, a+90)), at(rot=UP):        # certified
        for s in (-1, 1):
            b_ = [(s*.02, -.12), (s*.2, -.1), (s*.27, -.46), (s*.16, -.4), (s*.07, -.5)][::s]
            P(b_, .02, "vgold:cloth", (0, 0, .0), b=0), P([(s*.11+(x-s*.11)*.78, y*.97-.005) for x, y in b_], .026, "vblue:cloth", b=0)
        n = 16
        spun([(0, .0), (.22, .0), (.24, .03), (.2, .065), (.17, .05), (0, .05)], "vred:gloss", lambda q, i, r, z: (r*(1+.06*cos(rad(q*8)))*(1 if i in (1, 2, 3) else 1), z), 40, angle=50)
        P(crescent(.11, turn=20), .068, "vcrimson:gloss", (.0, .0, 0), b=.004)


def radio():
    o, k, st = "vpump:chipped", "viron:plastic", "vgrille:bare"
    X, Y, H = .37, .22, 1.16
    with at(rot=(0, 0, 0)):
        R((0, 0, .05), (2*X, 2*Y, H), o, .07, .03, seg=2)
        for x in (-1, 1):
            B((x*.24, 0, .035), (.14, .3, .07), o, .02)
            for i in range(4):                                                       # grip on the sides
                B((x*(X+.005), 0, .25+.1*i), (.04, .3, .05), o, .015)
        with at((0, -Y, .05)):
            F(soft(rect(.52, .3, 0, .93), .04, 1, True), .025, k, (0, .004, 0), .01), F(rect(.42, .21, 0, .93), .03, "vscreen:gloss", (0, .0, 0), 0)
            F([(.16*cos(rad(a)), .84+.1*sin(rad(a))) for a in range(0, 181, 20)], .034, "vmint:gloss", (0, 0, 0), 0), F([(x*.45-.14, y*.45+.97) for x, y in crescent(.1, turn=20, n=8)], .034, "vmintL:gloss", (0, 0, 0), 0)
            for x, t in ((-.18, 10), (.18, -50)):                                    # two knobs look at you
                with at((x, 0, .67), UP):
                    n = 24
                    spun([(.1, 0), (.1, .03), (.085, .03), (.08, .1), (.065, .115), (0, .115)], k, lambda a, i, r, z: (r*(1-.07*(round(a/15) % 2)*(i in (2, 3))), z), n, angle=35)
                    with at(rot=(0, 0, t)):
                        P(rect(.016, .06, 0, .04), .118, "vwhite", b=0)
            mouth = [(-.28, .48), (.28, .48)]+[(.28*cos(rad(a)), .46+.34*sin(rad(a))) for a in range(-10, -171, -16)]
            F(mouth[::-1], .03, st, (0, .004, 0), .01)
            inner = [(-.23, .44), (.23, .44)]+[(.23*cos(rad(a)), .43+.28*sin(rad(a))) for a in range(-10, -171, -16)]
            F(inner[::-1], .034, "vink", (0, .004, 0), 0)
            for i in range(-2, 3):
                x = .088*i
                h = .28*(1-(x/.235)**2)**.5
                B((x, -.036, .44-h/2), (.024, .02, h), st, 0)
            for z in (.37, .29, .21):
                w = .23*(1-((.43-z)/.29)**2)**.5
                B((0, -.034, z), (2*w, .02, .024), st, 0)
            for x, z in ((-.3, .1), (.3, .1)):
                screw((x, -.0, z), .035)
        with at((X, -.02, .86), (0, 90, 0)):                                         # press to talk
            R((0, 0, 0), (.3, .2, .05), k, .03, .012, seg=2), R((0, 0, .04), (.2, .11, .05), "vred:gloss", .02, .012, seg=2)
        for i in range(3):
            B((-.18+.085*i, -.02, H+.05), (.035, .2, .012), "vink", 0, (0, 0, -14))
        with at((.22, .02, H+.04), (0, 0, 0)):
            lathe([(.125, 0), (.13, .02), (.13, .06), (.1, .075), (.085, .075), (.085, .2), (.09, .21), (.09, .24), (.075, .25), (.08, .27), (.08, .29), (.07, .3), (.065, .44), (.045, .485), (0, .5)], [st, st, st, st]+["vink:rubber"]*10, n=16, angle=40)
        R((0, Y+.005, .2), (.5, .03, .7), o, .04, .01, seg=2), B((0, Y+.03, .8), (.16, .05, .3), k, .015)


def sock():
    l, d, glow = "vsockL:cloth", "vsockD:cloth", "g_mint"
    way = curve([(0, .22, 1.22), (0, .22, .98), (0, .21, .74), (0, .15, .5), (0, .0, .34), (0, -.2, .28), (0, -.42, .26), (0, -.62, .25)], 3)
    P_ = [Vector(p) for p in way]
    n, k = 28, len(P_)
    r = [.3-.02*min(1, i/8)-.0*i for i in range(k)]
    r[-3:] = [.26, .2, .09]
    u_ = Vector((1, 0, 0))
    bm = bmesh.new()
    rows, ms = [], [l, d, glow]
    at_ = lambda i, a, q: P_[i]+(u_*cos(a)+(P_[min(i+1, k-1)]-P_[max(i-1, 0)]).normalized().cross(u_)*sin(a)*(1 if i < k-6 else .96))*q
    for i in range(k):                                                               # knitted in rings, each rib a little higher than the next
        rows.append([bm.verts.new(at_(i, 2*pi*j/n, r[i]+(.011 if j % 2 else -.011))) for j in range(n)])
    strip = [0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0]+[1]*9
    for i, (a, b_) in enumerate(zip(rows, rows[1:])):
        for j in range(n):
            bm.faces.new((a[j], a[(j+1) % n], b_[(j+1) % n], b_[j])).material_index = strip[i]
    bm.faces.new(rows[-1]).material_index = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ms, 50)
    for i in range(1, k-5):                                                          # the yarn that glows runs between the stripes
        if strip[i] and not strip[i-1]:
            W([tuple(at_(i, 2*pi*j/16, r[i]+.01)) for j in range(16)], .026, glow, 4, closed=True)
    heel = S.ball((0, .33, .25), (.262, .25, .25))
    S.sculpt(S.both(heel, lambda p: .004-p[:, 2], .01), (-.3, 0, 0), (.3, .62, .55), d, 260, 50)
    C((0, .22, .95), .2, .5, "vsockD:cloth", n=12) if False else None
    w = 36                                                                           # the turned-down top
    spun([(.3, 1.1), (.36, 1.1), (.385, 1.16), (.385, 1.38), (.36, 1.45), (.3, 1.48), (.25, 1.44), (.24, 1.2), (0, 1.16)], [l]*6+[d]*2, lambda a, i, q, z: (q+(.014 if round(a/360*w) % 2 else -.014)*(0 < i < 7), z), w, (0, .22, 0), angle=40)
    for s in (-1, 1):
        with at((s*.283, .2, .8), (0, 0, 90*s)), at(rot=UP):
            P([(x, y) for x, y in crescent(.19, turn=25)], .035, "vbutter:cloth", b=.006), P(crescent(.14, turn=25), .039, "g_yellow", (-.008, 0, 0), b=0)


def anvil():
    with at(scale=(.95, 1, .86)):
        anvil_()


def anvil_():
    m = "vanvil:bare"
    with at((0, 0, .5), (0, -9, 0)):                                                 # it would leave if nobody had tied it down
        f = S.join(S.block((-.2, 0, .13), (1.1, .74, .24), .03), S.block((-.18, 0, .36), (.62, .46, .5), .05), k=.14)
        f = S.cut(f, S.pipe((-.2, 0, .02), .2, 1.2, 1), k=.02) if False else f
        f = S.join(f, S.block((-.28, 0, .68), (1.3, .62, .36), .035), k=.1)
        horn = S.path([(.3, 0, .68), (.75, 0, .7), (1.12, 0, .76)], [.19, .13, .05], .04)
        f = S.join(f, horn, k=.04)
        f = S.cut(f, *[S.ball(c, r) for c, r in (((-.94, -.32, .86), .07), ((-.6, -.33, .87), .05), ((.36, -.3, .5), .06), ((-.75, -.38, .02), .07), ((.3, -.38, .27), .06), ((-.94, .3, .5), .07))], k=.01)
        S.sculpt(f, (-1.05, -.45, -.02), (1.3, .45, .95), m, 1150, 120)
        for c, r, rot in (((-.55, -.315, .66), .05, 0), ((.12, -.315, .72), .035, 0), ((-.72, -.315, .75), .03, 0)):
            T(c, r, .012, "vmoonrockD:stone", UP, 10, 4)
    g = S.rough(S.ball((-.12, 0, .28), (.34, .33, .28)), .012, .12)
    pits = [((-.12+.34*sin(rad(a))*cos(rad(e)), -.33*cos(rad(a))*cos(rad(e)), .28+.28*sin(rad(e))), r) for a, e, r in ((-30, 10, .08), (20, 22, .07), (45, -10, .09), (-5, -28, .06), (-60, -14, .07), (75, 15, .07), (130, 5, .09), (190, -10, .08), (230, 15, .07))]
    S.sculpt(S.both(S.cut(g, *[S.ball(c, r) for c, r in pits], k=.015), lambda p: .004-p[:, 2], .02), (-.55, -.45, 0), (.3, .45, .62), "vmoonrock:stone", 620, 80)
    st = "vpump:canvas"
    loop = [(0, -.35, .14), (0, -.36, .34), (0, -.43, .55), (0, -.42, .72), (0, -.34, 1.0), (0, -.35, 1.36), (0, -.28, 1.42), (0, .28, 1.42), (0, .35, 1.36), (0, .34, 1.0), (0, .42, .72), (0, .43, .55), (0, .36, .34), (0, .35, .14), (0, .2, .0), (0, -.2, .0)]
    with at((-.13, 0, 0), (0, -6, 0)):
        W([(0, y, max(.016, z)) for _, y, z in loop], .1, st, section=[(-.18, -1), (.18, -1), (.18, 1), (-.18, 1)], closed=True, angle=40)
        with at((0, -.375, 1.16), UP):
            W([(a, b_, .02) for a, b_ in rect(.3, .3)], .03, "vsteel:bare", 5, closed=True), B((0, 0, .035), (.035, .3, .025), "vsteel:bare", .006)
    tip = (1.0, 0, 1.38)
    b_ = (1.02, 0, 1.68)
    for i in range(2):
        T((.99-.03*i, 0, 1.38-.01*i), .085, .018, "vrope:cloth", (0, 82, 0), 12, 4)
    W(curve([(.99, 0, 1.46), (1.03, -.01, 1.55), (1.02, 0, 1.65)], 2), .014, "vrope:cloth", 4)
    lathe([(0, 0), (.045, 0), (.02, .03), (.05, .07), (.15, .18), (.225, .34), (.215, .47), (.14, .57), (0, .6)], "vyellow:gloss", b_, n=18, angle=80)
    for a, e, r in ((-20, 10, .035), (25, -12, .045), (10, 35, .03), (160, 5, .05), (110, 20, .035), (-80, -5, .04)):
        with onto((1.02, 0, 1.68+.37), (.222, .222, .23), a, e):
            P(disc(r, 9), .006, "vhoney:gloss", b=0)


def jar():
    lathe([(.47, .06), (.54, .12), (.56, .25), (.56, 1.05), (.52, 1.2), (.45, 1.28), (.45, 1.36)], "glass", n=24, angle=80)
    lathe([(0, 0), (.46, 0), (.53, .03), (.54, .08), (.5, .1), (0, .1)], "vglassC:gloss", n=24)
    q = "vquilt:cloth"
    n = 20                                                                           # the lid, padded against every sound
    spun([(.45, 1.36), (.56, 1.27), (.6, 1.24)][::-1], q, lambda a, i, r, z: (r+(.03*cos(rad(a*5)) if i == 0 else 0), z+(.02*sin(rad(a*5)) if i == 0 else 0)), n, angle=70)
    spun([(.45, 1.36), (.58, 1.27), (.6, 1.24)], "vstitch:cloth", lambda a, i, r, z: (r+(.03*cos(rad(a*5)) if i == 2 else 0)-.006, z+(.02*sin(rad(a*5)) if i == 2 else 0)-.006), n, angle=70)
    dome = lambda r: 1.5+.24*(1-(r/.5)**2.6)
    lathe([(.46, 1.37), (.5, 1.42), (.51, 1.48)]+[(.5*cos(rad(a)), 1.5+.24*sin(rad(a))**.8) for a in range(8, 91, 12)], q, n=24, angle=80)
    for s in (-1, 1):
        for i in (-1, 0, 1):
            o = .25*i
            l = (.5**2-o*o)**.5*.985
            p = []
            for k in range(7):
                t = l*(2*k/6-1)
                a, b_ = (o*.707-t*.707*s, o*.707*s+t*.707) if s > 0 else (o*.707+t*.707, -o*.707+t*.707)
                r = min(.499, (a*a+b_*b_)**.5)
                e = math.acos(min(1, r/.5))
                p.append((a, b_, 1.5+.24*sin(e)**.8+.003))
            W(p, .009, "vblue2E:cloth", 3, caps=False)
    st = "vsteelD:bare"
    T((0, 0, 1.37), .475, .022, st, n=26, k=4)
    with at((.2, -.47, 1.37), (0, 0, 22)):
        W([(a, -.02-.02*(b_ > 0), b_) for a, b_ in soft(rect(.24, .2, 0, .05), .03, 2, True)], .02, st, 5, closed=True)
        W([(a, -.05, b_) for a, b_ in soft(rect(.14, .3, .05, -.1), .03, 2, True)], .018, st, 5, closed=True)
    cloud = [S.ball((.3*cos(rad(a))*(1 if i % 2 else .8), .3*sin(rad(a))*(1 if i % 2 else .8), .19+.04*sin(i*2.1)), .19+.03*cos(i*1.7)) for i, a in enumerate(range(0, 360, 45))]+[S.ball((0, 0, .2), (.35, .35, .16))]
    S.sculpt(S.both(S.join(*cloud, k=.03), S.pipe((0, 0, .5), .5, .84), .01), (-.56, -.56, .05), (.56, .56, .6), "vwhite:fur", 340, 70)
    with at((.03, -.1, .46), (0, 15, 0), 1.25):                                            # a bell that is not allowed to ring
        b_ = GOLD
        lathe([(.24, .0), (.265, .015), (.255, .05), (.22, .1), (.19, .2), (.165, .33), (.12, .41), (0, .43)], b_, n=22, angle=50), lathe([(0, .2), (.16, .15), (.24, .0)], GOLDD, n=18, inside=True), ball((0, 0, .0), .06, b_, n=8)
        T((0, 0, .48), .06, .02, b_, UP, 12, 5)
        for i, z in enumerate((.3, .37)):
            T((0, 0, z), .185-.02*i, .055, q, (6-12*i, 0, 20), 18, 6)
        with at((-.12, -.18, .31), (12, 24, 0)):
            sheet([[(-.07, -.02-.03*t, -.36*t), (0, -.05-.03*t, -.36*t), (.07, -.02-.03*t, -.36*t)] for t in (0, .5, 1)], q, .045)
            B((0, -.06, -.27), (.155, .06, .03), "vstitch:cloth", .005)
            for i in range(4):
                W([(-.052+.035*i, -.06, -.35), (-.054+.036*i, -.065, -.44)], .016, q, 4)
    W([(0, -.02, .92), (0, 0, 1.3)], .014, st, 4)


def key():
    m, d = "vkey:bare", "vkeyD:satin"
    lathe([(0, 0), (.09, 0), (.11, .02), (.11, .95), (.14, .96), (.155, .99), (.155, 1.03), (.14, 1.06), (.105, 1.07), (.1, 1.16), (0, 1.17)], m, n=18, angle=40)
    T((0, 0, 1.13), .105, .022, m, n=16, k=5)
    F([(.06, .06), (.5, .06), (.5, .2), (.38, .2), (.38, .32), (.27, .32), (.27, .44), (.17, .44), (.17, .52), (.06, .52)], .15, m, (0, .075, 0), .018)
    c, r = (.07, 1.54), .42
    out = [(x+c[0], y+c[1]) for x, y in crescent(r, .7, .46, 28, 20)]
    F(out, .17, m, (0, .085, 0), .025)
    for s in (-1, 1):
        for a, q, k in ((205, .78, .075), (165, .76, .045), (240, .76, .05), (130, .74, .05), (272, .8, .04), (186, .93, .03)):
            with at((c[0]+r*q*cos(rad(a+14)), s*.086, c[1]+r*q*sin(rad(a+14))), UP if s < 0 else (-90, 0, 0)):
                P(disc(k, 12), .003, d, b=0), P(disc(k*.7, 10), .005, "vkeyE:satin", (k*.12, -k*.12, 0), b=0)
    def hang(x, z):
        return x, z
    top = max(out, key=lambda p: p[1]+p[0]*1.2)
    sx, sz = top[0]-.05, top[1]-.03
    T((sx, 0, sz-.05), .04, .014, GOLD, UP, 12, 5), T((sx, 0, sz-.12), .035, .013, GOLD, (0, 90, 0), 12, 5) if False else None
    with at((sx, 0, sz-.24), UP):
        for s in (-1, 1):
            bm = bmesh.new()
            pts = star(5, .15, .07)
            q, rim = bm.verts.new((0, 0, s*.06)), [bm.verts.new((a, b_, s*.02)) for a, b_ in pts]
            for i in range(10):
                f = (q, rim[i], rim[(i+1) % 10])
                bm.faces.new(f if s > 0 else f[::-1])
            emit(bm, "vhoney:gilt", 1)
        P(star(5, .152, .072), .044, "vhoney:gilt", (0, 0, -.022), b=0)
    low = max(out, key=lambda p: p[0]-p[1]*1.3)
    lx, lz = low[0]-.06, low[1]+.02
    for i in range(5):                                                               # the chain with a piece of home
        link((lx+.035*i, -.0, lz-.085*i-.05), .03, .055, .014, d, (90, 0, 90 if i % 2 else 0), 8, 4)
    ball_ = S.cut(S.ball((0, 0, 0), .15), *[S.ball(sp((0, 0, 0), .16, a, e), k) for a, e, k in ((-20, 15, .05), (30, -15, .045), (10, 45, .035), (-50, -20, .04), (80, 10, .05), (150, 0, .05), (210, 30, .045), (-5, -45, .04))], k=.01)
    with at((lx+.17, 0, lz-.6)):
        S.sculpt(ball_, (-.17, -.17, -.17), (.17, .17, .17), "vmoonrock:stone", 380, 60)
        T((0, 0, .165), .03, .013, d, UP, 10, 4)


if __name__ == "__main__":
    models({"MoonRoll": cheese, "MoonLoud": radio, "MoonGlow": sock, "MoonHeavy": anvil, "MoonFragile": jar, "MoonTreasure": key})
