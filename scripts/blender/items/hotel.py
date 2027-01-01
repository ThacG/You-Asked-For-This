"""The six finds of the hotel, after assets/previews/Concept_Items_Hotel.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

WINE = "vburg:velvet"


def stud():
    t = 42
    with at((.06, 0, .27*sin(rad(t))+.012), (0, 0, 38)), at(rot=(t, 0, 0)):          # it lies on the rim of its foot and looks up
        lathe([(0, 0), (.25, 0), (.27, .015), (.27, .045), (.25, .06), (0, .06)], BRASS, n=26, angle=40)
        lathe([(.12, .055), (.085, .09), (.08, .3), (.11, .34)], BRASS, n=16, angle=60)
        T((0, 0, .1), .085, .014, BRASS, n=16, k=4)
        n = 84
        spun([(0, .315), (.24, .315), (.3, .34), (.315, .36), (.315, .44), (.3, .465), (.275, .475), (.262, .46)], BRASS, lambda a, i, r, z: (r+(.005 if round(a/360*n) % 4 < 2 else -.007)*(i in (3, 4)), z), n, angle=35)
        dome = S.both(S.ball((0, 0, .36), (.3, .3, .2)), lambda p: .45-p[:, 2], .004)
        pearl = ["vpearlA:gloss", "vpearlB:gloss", "vpearlC:gloss", "vpearlA:gloss"]
        wave = lambda p: np.sin(p[:, 0]*17+2.2*np.sin(p[:, 1]*13))+.6*np.sin(p[:, 1]*21+p[:, 0]*9)
        S.sculpt(dome, (-.3, -.3, .44), (.3, .3, .58), pearl[0], 620, 90, tone=lambda p: pearl[0 if wave(p[None])[0] < -.45 else 1 if wave(p[None])[0] < .55 else 2], lines=(lambda p: wave(p)+.45, lambda p: wave(p)-.55))


def bell():
    lathe([(0, 0), (.55, 0), (.59, .03), (.59, .15), (.55, .19), (.53, .2), (.52, .25), (.48, .27), (0, .27)], "vmahog:satin", n=30, angle=40)
    lathe([(.47, .26), (.47, .285), (.44, .295), (.4, .285), (0, .275)], BRASS, n=26, angle=40), C((0, 0, .34), .05, .16, BRASS, n=10)
    k = [(.475, .36), (.49, .375), (.475, .4), (.445, .43), (.42, .52), (.36, .62), (.26, .7), (.14, .745), (0, .755)]
    lathe(k, BRASS, n=32, angle=50), lathe([(0, .7), (.24, .67), (.38, .54), (.43, .4), (.475, .36)], "vbrassD:gilt", n=26, inside=True)
    lathe([(.06, .74), (.065, .77), (.04, .785), (.04, .84), (.1, .855), (.115, .875), (.1, .895), (0, .905)], BRASS, n=16, angle=50)
    with at((-.25, .0, .735), (-6, -30, 0), 1.16):                                            # the cap slid off the button
        m = WINE
        lathe([(.3, 0), (.315, .01), (.3, .27), (.285, .29), (.2, .3), (0, .302)], m, n=30, angle=50), lathe([(0, .24), (.27, .23), (.285, .0), (.3, 0)], "vwinedark:velvet", n=26, inside=True)
        for z, r in ((.012, .312), (.277, .302)):
            T((0, 0, z), r, .012, GOLD, n=28, k=4)
        n = 30                                                                       # gold braid
        for s in (0, 1):
            W([((.314+.008*s)*cos(rad(360*i/n)), (.314+.008*s)*sin(rad(360*i/n)), .1+.05*cos(rad(360*i/n+90))+.022*s) for i in range(n)], .014, GOLD, 4, closed=True)
        a = -140
        with at((.325*cos(rad(a)), .325*sin(rad(a)), .145), (0, 0, a+90)), at(rot=UP):
            lathe([(.05, 0), (.05, .02), (.035, .03), (.02, .022), (0, .035)], GOLD, n=12)


def lantern():
    b_ = BRASS
    B((0, 0, .05), (.96, .96, .1), b_, .025, seg=2), B((0, 0, .12), (.84, .84, .07), b_, .015)
    w, h, z0 = .74, .66, .15
    B((0, 0, z0+h/2), (w-.1, w-.1, h), "vhoney:satin", 0)
    for x in (-1, 1):
        for y in (-1, 1):
            B((x*(w/2-.03), y*(w/2-.03), z0+h/2), (.09, .09, h), b_, .012)
            for z in (.24, .72):
                C((x*(w/2-.03), y*(w/2+.016), z), .016, .012, b_, UP, 0, 6)
    for k in range(4):
        with at(rot=(0, 0, 90*k)), at((0, -w/2+.045, z0)):
            r, hh = .26, .38                                                         # an arched window
            arch = [(-r, .05), (r, .05)]+[(r*cos(rad(a)), hh+r*sin(rad(a))*.8) for a in range(0, 181, 20)]
            F(arch, .012, "g_warm", (0, -.004, 0), 0)
            F([(x*.55, .07+y*.42) for x, y in [(p[0], p[1]) for p in arch]], .004, "g_yellow", (0, -.014, 0), 0)
            W([(x, -.02, z) for x, z in arch], .024, b_, 4, closed=True)
            B((0, -.022, .33), (.02, .018, .54), b_, 0), B((0, -.022, .4), (2*r, .018, .02), b_, 0)
            for s in (-1, 1):
                F([(s*.33, .66), (s*.33, .4), (s*r, .42), (s*r*.72, .56), (0, .62), (0, .66)][::s], .02, b_, (0, -.004, 0), 0)
    R((0, 0, .8), (.92, .92, .1), b_, .06, .02, seg=2)
    for x in (-1, 1):
        for y in (-1, 1):
            ball((x*.43, y*.43, .87), .05, b_, n=8)
    lathe([(.36, .89), (.34, .94), (.29, .96), (.29, 1.1), (.37, 1.115), (.38, 1.14), (.33, 1.21), (.22, 1.28), (.12, 1.31), (0, 1.32)], b_, n=28, angle=40)
    for i in range(14):
        with at((0, 0, 1.03), (0, 0, 360/14*i)):
            F(limb((0, -.03), (0, .03), .022, n=3), .008, "vink", (0, -.288, 0), 0)
    ball((0, 0, 1.37), .095, b_, n=14)
    T((0, 0, 1.62), .17, .036, b_, UP, 24, 8)
    with at((.17, -.05, 1.5), (0, 0, 0)):                                            # its ribbon
        ball((0, 0, 0), (.07, .065, .055), WINE, n=8), T((0, 0, 0), .05, .016, GOLD, (0, 50, 0), 10, 4)
        for s, l in ((0, .46), (1, .6)):
            rows = [[(.03+(.42-.2*s)*t+.03*sin(t*6), -.03-.06*t, .02-l*t**1.3), (.1+(.5-.2*s)*t+.03*sin(t*6), -.04+.02*t, .05-l*t**1.3+.07*t)] for t in (0, .25, .5, .75, 1)]
            sheet(rows, WINE, .018)
            for j in (0, 1):
                W([(x, y-.012, z) for x, y, z in (r[j] for r in rows)], .008, GOLD, 3)


def trunk():
    lth, wd, st = "vtrunk:leather", "voak:timber", "vburg:leather"
    X, Y, H = 1.24, .68, .86
    B((0, 0, H/2+.02), (2*X, 2*Y, H), lth, .02)
    prof = [(Y*cos(rad(a)), .2+.32*sin(rad(a))) for a in range(0, 181, 18)]
    lid = lambda k, dx: [(-Y*k, 0), (Y*k, 0)]+[(p[0]*k, (p[1]-.0)*k+(1-k)*.0) for p in prof]
    with at((-X, 0, H+.05)):
        plate(lid(1, 0), 2*X, lth, rot=SIDE, b=.015, seg=1)
    B((0, 0, H+.035), (2*X-.06, 2*Y-.06, .05), "vink", 0)
    for z, h in ((.09, .15), (H-.05, .12), (H+.13, .13)):                            # the slats that hold it together
        for y in (-1, 1):
            B((0, y*(Y+.01), z), (2*X+.04, .06, h), wd, .014)
        for x in (-1, 1):
            B((x*(X+.01), 0, z), (.06, 2*Y+.04, h), wd, .014)
    for x in (-1, 1):
        for y in (-1, 1):
            B((x*(X-.07), y*(Y+.012), .48), (.15, .055, .8), wd, .012), B((x*(X+.012), y*(Y-.07), .48), (.055, .15, .8), wd, .012)
        W([(x*(X-.05), -p[0]*1.02, H+.05+p[1]*1.03) for p in prof], .1, wd, section=[(-.3, -1), (.3, -1), (.3, 1), (-.3, 1)], angle=30)
        for y in (-1, 1):                                                            # brass where it hits every step
            B((x*(X-.06), y*(Y-.06), .1), (.25, .25, .22), BRASS, .05), B((x*(X-.05), y*(Y-.05), H-.04), (.22, .22, .17), BRASS, .035), B((x*(X-.05), y*(Y-.05), H+.17), (.22, .22, .19), BRASS, .035)
            C((x*(X-.06), y*(Y+.07), .1), .028, .03, BRASS, UP, 0, 6), C((x*(X-.05), y*(Y+.065), H+.17), .025, .03, BRASS, UP, 0, 6)
    for i in range(5):
        x = -.9+.45*i
        for z in (.09, H+.13):
            C((x, -Y-.045, z), .022, .02, BRASS, UP, 0, 5)
    for x in (-.62, .62):                                                            # straps
        path_ = [(x, -Y-.05, .03), (x, -Y-.05, H+.14)]+[(x, -p[0]*1.07, H+.05+p[1]*1.1+.02) for p in prof[1:-1]]+[(x, Y+.05, H+.14), (x, Y+.05, .03)]
        W(path_, .1, st, section=[(-1, -.17), (1, -.17), (1, .17), (-1, .17)][::1] if False else [(-.17, -1), (.17, -1), (.17, 1), (-.17, 1)], angle=40)
        for y in (-1, 1):
            if y > 0:
                continue
            with at((x, -Y-.072, .72), UP):
                W([(a, b_, .02) for a, b_ in rect(.28, .26)], .026, BRASS, 5, closed=True), B((0, 0, .03), (.03, .24, .02), BRASS, 0), B((0, -.19, .012), (.26, .07, .03), st, .008)
            with at((x, -Y-.07, .42), UP):
                P([(-.1, .1), (-.1, -.12), (0, -.2), (.1, -.12), (.1, .1)], .03, st, b=.006)
                for z in (-.08, .0):
                    P(disc(.018, 6), .004, "vink", (0, z, .03), b=0)
    with at((0, -.24, H+.05+.5), (20, 0, 12)):
        for q, m, z in ((1, "vgoldD:gilt", 0), (.94, GOLD, .02)):
            pts = star(5, .3*q, .135*q)
            bm = bmesh.new()
            mid, rim, low = bm.verts.new((0, 0, .11+z)), [bm.verts.new((a, b_, .045+z)) for a, b_ in pts], [bm.verts.new((a, b_, -.06)) for a, b_ in pts]
            for i in range(10):
                j = (i+1) % 10
                bm.faces.new((mid, rim[i], rim[j])), bm.faces.new((rim[i], low[i], low[j], rim[j]))
            bm.normal_update()
            emit(bm, m, 1)
            break
    y0 = -Y-.004                                                                     # where it has been
    with at((-.18, y0, .44), (0, -7, 0)), at(rot=UP):
        P(soft(rect(.4, .5), .06, 2, True), .014, "vcream:paper", b=0), P(soft(rect(.34, .44), .04, 2, True), .018, "vpeach:paper", b=0)
        P([(-.17, -.22), (.17, -.22), (.17, -.1), (-.17, -.1)], .021, "vteal:paper", b=0), P(disc(.07, 10), .0195, "vyellow:paper", (.07, -.07, 0), b=0)
        P([(-.03, -.17), (.02, -.17), (.035, .05), (.0, .05)], .025, "vbrownL:paper", b=0)
        for a in (20, 75, 130, 175, 235, 300):
            P([(0, -.02), (.08, .03), (.15, -.02), (.08, -.015), (0, .02)] if cos(rad(a)) > 0 else [(0, -.02), (.08, -.05), (.15, -.0), (.08, .02), (0, .02)], .03, "vgreen:paper", (.015, .07, 0), (0, 0, a), b=0)
    with at((.28, y0, .36), (0, 8, 0)), at(rot=UP):
        P(oval(.25, .19, 16) if False else [(.25*cos(rad(a)), .19*sin(rad(a))) for a in range(0, 360, 20)], .014, "vcream:paper", b=0), P([(.215*cos(rad(a)), .155*sin(rad(a))) for a in range(0, 360, 20)], .018, "vsky:paper", b=0)
        P([(.21*cos(rad(a)), .15*sin(rad(a))) for a in range(200, 341, 20)], .021, "vteal:paper", b=0), P([(-.17, -.02), (-.13, -.085), (.12, -.085), (.18, .0)], .025, "vnavy:paper", b=0), P(rect(.2, .045, -.01, .0), .025, "vwhite:paper", b=0)
        for x in (-.06, .0, .06):
            P(rect(.032, .07, x-.01, .05), .025, "vred:paper", b=0)
    with at((-X-.004, -.1, .5), (0, 0, -90)), at(rot=UP):
        P(disc(.2, 16), .014, "vcream:paper", b=0), P(disc(.165, 16), .018, "vburg:paper", b=0), P(star(5, .12, .05), .022, "vcream:paper", b=0)
    g = np.random.default_rng(5)                                                     # the end of a feather boa
    way = curve([(.34, -Y+.02, H+.03), (.52, -Y-.1, H+.04), (.84, -Y-.17, H-.06), (.98, -Y-.16, .62), (.95, -Y-.14, .34)], 3)
    W(way, .07, "vpink:fur", 5)
    for i, p in enumerate(way):
        for k in range(3):
            a = 120*k+47*i
            d = Vector((cos(rad(a))*.9, -abs(sin(rad(a)))*.7-.1, sin(rad(a))*.7-.35)).normalized()
            l, q = float(g.uniform(.15, .23)), .075
            s_ = d.cross(Vector((0, -1, .2))).normalized()
            o = Vector(p)
            sheet([[tuple(o+d*l*t+s_*q*w*j+Vector((0, 0, -.06*t*t))) for j in (-1, 1)] for t, w in ((.1, .6), (.55, 1), (1, .08))], ("vpink:fur", "vcandyP:fur", "vpink3:fur")[(i+k) % 3], .012)


def drop():
    lathe([(0, 0), (.44, 0), (.46, .03), (.44, .06), (.43, .1), (.45, .13), (.42, .155), (.36, .14), (0, .12)], BRASS, n=28, angle=40)
    n = 9
    prof = [(.12, .12), (.27, .18), (.37, .32), (.385, .48), (.32, .68), (.2, .87), (.045, 1.09)]
    ms = ["vcryA:gloss", "vcryB:gloss", "vcryC:gloss", "vcryD:gloss"]
    bm = bmesh.new()
    rows = [[bm.verts.new((r*cos(2*pi*(i+.5*(k % 2))/n), r*sin(2*pi*(i+.5*(k % 2))/n), z)) for i in range(n)] for k, (r, z) in enumerate(prof)]
    g = np.random.default_rng(7)
    for k, (a, b_) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            j = (i+1) % n
            f = ((a[i], a[j], b_[i]), (a[j], b_[j], b_[i])) if k % 2 == 0 else ((a[i], a[j], b_[j]), (a[i], b_[j], b_[i]))
            for q in f:
                bm.faces.new(q).material_index = int(g.choice(4, p=(.4, .25, .25, .1)))
    bm.faces.new(rows[-1]), bm.faces.new(rows[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ms, 1)
    for i in range(3):
        with at(rot=(0, 0, 120*i)):
            W(curve([(0, -.41, .1), (0, -.47, .2), (0, -.43, .31), (0, -.38, .38)], 2), [.045, .055, .06, .065, .06, .05, .035], BRASS, 7)
            ball((0, -.4, .37), .055, BRASS, n=8)
    lathe([(.07, 1.05), (.06, 1.09), (.03, 1.13), (0, 1.14)], BRASS, n=10)
    for z, r in ((1.2, .1), (1.37, .085)):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r)
        bmesh.ops.translate(bm, verts=bm.verts, vec=(0, 0, z))
        for i, f in enumerate(bm.faces):
            f.material_index = (i*7) % 4
        emit(bm, ms, 1)
        ball((0, 0, z+r), .028, BRASS, n=7)
    W([(0, 0, 1.44), (0, 0, 1.5), (.05, 0, 1.53), (.07, 0, 1.59), (.03, 0, 1.645), (-.04, 0, 1.645), (-.08, 0, 1.59)], .02, BRASS, 6)


def key():
    b_, y = BRASS, .05
    lathe([(0, 0), (.06, .005), (.07, .04), (.072, .07), (.072, .74), (.085, .76), (.085, .8), (.065, .82), (.065, .85), (.1, .88), (.14, .93), (0, .94)], b_, n=16, angle=50)
    for z in (.08, .1):
        T((0, 0, z), .062, .016, b_, n=14, k=4)
    F([(.03, .1), (.15, .1), (.15, .15), (.22, .15), (.22, .09), (.34, .09), (.34, .19), (.28, .19), (.28, .26), (.34, .26), (.34, .36), (.24, .36), (.24, .4), (.03, .4)], .08, b_, (0, .04, 0), .01)
    F(rect(.06, .07, .14, .24), .004, "vink", (0, -.041, 0), 0)
    for s in (-1, 1):                                                                # the hotel, front and back
        with at(rot=(0, 0, 0 if s < 0 else 180)):
            F(rect(.58, .54, 0, 1.2), y, b_, (0, 0, 0), .008)
            F(rect(.44, .36, 0, 1.2), .008, "vbrassD:gilt", (0, -y+.002, 0), 0)
            for x in (-.1, .1):
                for z in (1.1, 1.28):
                    F([(x-.055, z-.06), (x+.055, z-.06), (x+.055, z+.03), (x+.03, z+.06), (x-.03, z+.06), (x-.055, z+.03)], .012, "g_warm", (0, -y-.002, 0), 0)
                    B((x, -y-.016, z), (.014, .01, .12), b_, 0), B((x, -y-.016, z), (.11, .01, .014), b_, 0), B((x, -y-.014, z-.07), (.14, .03, .018), b_, 0)
            for x in (-.26, .26):                                                    # columns
                C((x, -y-.005, 1.19), .035, .38, b_, n=8), B((x, -y-.01, 1.39), (.11, .07, .04), b_, .008), B((x, -y-.01, .99), (.1, .07, .04), b_, .008)
            F([(-.36, 1.42), (.36, 1.42), (.36, 1.46), (0, 1.68), (-.36, 1.46)], y+.02, b_, (0, 0, 0), .01), F([(-.22, 1.465), (.22, 1.465), (0, 1.6)], .006, "vbrassD:gilt", (0, -y-.018, 0), 0)
            for a in range(-60, 61, 30):
                W([(0, -y-.026, 1.475), (.07*sin(rad(a)), -y-.03, 1.475+.085*cos(rad(a)))], [.008, .016], b_, 4)
            B((0, -y-.01, .95), (.66, .07, .035), b_, .008)
            for i in range(7):
                C((-.18+.06*i, -y-.02, .985), .014, .05, b_, b=0, n=5)
    for s in (-1, 1):
        ball((s*.32, 0, 1.49), .045, b_, n=8)
        W([(s*(.29+x), 0, z) for x, z in ((0, .99), (.09, .98), (.145, 1.04), (.14, 1.12), (.08, 1.15), (.04, 1.1), (.07, 1.07))], .03, b_, 6)
    T((0, 0, 1.72), .075, .024, b_, UP, 16, 6)
    c = "vburg:cloth"
    W(curve([(.06, 0, 1.73), (.2, -.02, 1.74), (.36, -.05, 1.62), (.42, -.06, 1.45), (.43, -.06, 1.32)], 3), .022, c, 6)
    lathe([(.04, 1.27), (.055, 1.3), (.035, 1.33)], GOLD, (.43, -.06, 0), n=12), lathe([(.05, 1.14), (.07, 1.2), (.05, 1.26), (0, 1.28)], c, (.43, -.06, 0), n=12), T((.43, -.06, 1.14), .052, .014, GOLD, n=12, k=4)
    spun([(0, .78), (.13, .75), (.15, .76), (.095, 1.0), (.05, 1.14)], c, lambda a, i, r, z: (r*(1+(.1 if round(a/18) % 2 else -.1)*(0 < i < 4)), z), 20, (.43, -.06, 0), angle=30)


if __name__ == "__main__":
    models({"HotelRoll": stud, "HotelLoud": bell, "HotelGlow": lantern, "HotelHeavy": trunk, "HotelFragile": drop, "HotelTreasure": key})
