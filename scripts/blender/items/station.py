"""The six finds of the station, after assets/previews/Concept_Items_Station.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def biscuit():
    n = 32
    rows = []
    for i in range(7):                                                              # half a wrapper
        row = []
        for j in range(8):
            x, y = -.6+1.2*j/7, -.6+1.2*i/6
            e = max(abs(x), abs(y))/.6
            row.append((x*(1+.05*(-1)**i), y*(1+.05*(-1)**j), .03+.2*max(0, e-.62)*(1.2+sin(i*2.3+j*1.7))+.018*(-1)**(i+j)))
        rows.append(row)
    sheet(rows, "vsteel:bare", .012, 25)
    def out(r):
        p = []
        for i in range(n*2):
            a = rad(180*i/n)
            q = r*(1+(.02 if i % 2 else -.02))
            for bx, by, br in ((.4, -.3, .17), (.28, -.44, .13), (.5, -.12, .12)):    # the bite ends each spoke earlier
                k = bx*cos(a)+by*sin(a)
                d = br*br-(bx*bx+by*by-k*k)
                if k > 0 and d > 0:
                    q = min(q, k-math.sqrt(d))
            p.append((q*cos(a), q*sin(a)))
        return p
    P(out(.5), .13, "vchoc:food", (0, 0, .07), b=.025), P(out(.465), .1, "g_cyan", (0, 0, .19), b=0), P(out(.5), .13, "vchoc:food", (0, 0, .28), b=.03)
    for x, y in ((-.28, .1), (-.1, -.05), (-.1, .26), (.1, .12), (.27, .22), (-.24, -.18), (.02, -.28), (.08, .36)):
        P(disc(.032, 8), .006, "vdark:food", (x, y, .408), b=0)
    for x, y, r in ((.42, -.4, .03), (.5, -.33, .022), (.36, -.52, .025)):
        ico((x, y, .07), r, "vchoc:food", 1)


def buzzer():
    st = "vsteelD:bare"
    hexa = lambda r: [(r*cos(rad(60*i+30)), r*sin(rad(60*i+30))) for i in range(6)]
    P(hexa(.62), .05, st, b=.01), P(hexa(.6), .28, "vyellow:chipped", (0, 0, .04), b=.01), P(hexa(.63), .06, st, (0, 0, .31), b=.015), P(hexa(.52), .05, st, (0, 0, .36), b=.02)
    for i in range(6):
        with at(rot=(0, 0, 60*i)):
            for k in (-1, 0, 1):
                F([(k*.2-.11, .05), (k*.2+.0, .05), (k*.2+.11, .31), (k*.2+.0, .31)], .012, "vink:satin", (0, -.515, 0), 0)
    lathe([(.36, .39), (.36, .56), (.33, .7), (.25, .81), (.13, .87), (0, .89)], "vred:gloss", n=22, angle=80), lathe([(.4, .39), (.4, .44), (.36, .45)], st, n=22)
    for i in range(6):
        a = rad(60*i)
        W(curve([(.43*cos(a), .43*sin(a), .4), (.43*cos(a), .43*sin(a), .62), (.33*cos(a), .33*sin(a), .84), (.1*cos(a), .1*sin(a), .96)], 2), .026, st, 5)
        C((.46*cos(a), .46*sin(a), .42), .045, .05, st, n=6, b=.01)
    T((0, 0, .64), .43, .026, st, n=24, k=5), C((0, 0, .96), .13, .06, st, n=14, b=.02)
    with at((.52, -.18, .18), (0, 0, -30)):
        C((.06, 0, 0), .075, .1, st, (0, 90, 0), .015, 6), W([(.08, 0, 0), (.26, 0, -.03)], .045, "vink:rubber", 8)
        for y, m, z in ((-.02, "vblue", -.08), (.02, "vred", -.05)):
            W([(.25, y, -.03), (.34, y*1.8, -.04), (.42, y*3.2, z)], .017, m, 5), W([(.42, y*3.2, z), (.46, y*3.6, z-.01)], .01, "copper", 4)


def gyro():
    st = "vsteelD:alloy"
    lathe([(0, 0), (.27, 0), (.29, .02), (.29, .06), (.26, .09), (.17, .1), (.13, .13), (.1, .15), (.09, .2), (0, .2)], st, n=20)
    c = (0, 0, .82)
    band = [(-.55, -1), (.55, -1), (.55, 1), (-.55, 1)]
    def hoop(r, w, rot, n):
        with at(c, rot):
            W([(r*cos(2*pi*i/n), 0, r*sin(2*pi*i/n)) for i in range(n)], w, st, section=band, closed=True, angle=30)
    hoop(.58, .06, (0, 0, 0), 30), hoop(.45, .05, (0, 30, 52), 26), hoop(.33, .045, (62, 24, 0), 22)
    for z in (.21, 1.43):
        C((0, 0, z), .06, .07, GOLD, n=8), C((0, 0, z), .1, .02, st, n=8, b=0)
    for s in (-1, 1):
        C((s*.63, 0, .82), .07, .06, GOLD, (0, 90, 0), .02, 12)
    C((0, 0, .82), .02, 1.2, GOLD, n=6, b=0)
    for z in (.58, 1.06):
        C((0, 0, z), .035, .07, GOLD, n=8)
    ball(c, .19, "vblue:gloss", n=14)
    rf = lambda z: math.sqrt(max(.0004, .19**2-(z-.82)**2))
    for a, z, w, h in ((-30, .86, 26, .035), (24, .78, 30, .03), (60, .9, 26, .03), (-50, .75, 22, .025), (150, .85, 34, .04), (210, .77, 28, .03), (0, .94, 30, .02)):
        wrap([(a+w*cos(rad(q)), z+h*sin(rad(q))*(1+.3*sin(rad(q*3)))) for q in range(0, 360, 40)], rf, "vsky:gloss", .006)


def airlock():
    w, st = "vwhite:chipped", "vsteelD:bare"
    X, H, D = .95, 1.86, .3
    F([(-X, .16), (-X+.16, 0), (X-.16, 0), (X, .16), (X, H-.16), (X-.16, H), (-X+.16, H), (-X, H-.16)], 2*D, w, (0, D, 0), .05)
    with at((0, -D, .92), UP):
        lathe([(.76, -.02), (.76, .08), (.72, .11), (.64, .11), (.62, .07), (.6, .07)], st, n=30)
        lathe([(.61, .05), (.58, .1), (.46, .13), (.2, .16), (0, .16)], "vsteel:bare", n=26)
        for i in range(5):
            a = 72*i+18
            P(arcpts(.5, a-17, a+17, 4)+arcpts(.27, a+15, a-15, 3), .012, "viron:satin", (0, 0, .13), b=0)
        for i in range(10):
            a = rad(36*i+18)
            C((.68*cos(a), .68*sin(a), .12), .028, .03, "vsteel:bare", n=6, b=0)
        T((0, 0, .32), .28, .045, "vred:chipped", n=22, k=6), lathe([(.08, .15), (.08, .34), (.05, .38), (0, .38)], st, n=10)
        for i in range(4):
            a = rad(90*i+45)
            W([(.05*cos(a), .05*sin(a), .33), (.27*cos(a), .27*sin(a), .32)], .035, "vred:chipped", 5)
        for s in (-1, 1):
            B((.7, s*.27, .15), (.22, .14, .1), st, .02), C((.8, s*.27, .16), .06, .18, "vsteel:bare", (90, 0, 0), .01, 8)
    for x in (-1, 1):
        for z in (.2, H-.2):
            C((x*.74, -D-.02, z), .06, .06, "vsteel:bare", UP, .015, 6)
        for k in range(2):
            F([(x*.86-.07, .62+.2*k), (x*.86+.07, .7+.2*k), (x*.86+.07, .81+.2*k), (x*.86-.07, .73+.2*k)], .012, "vorange:chipped", (0, -D, 0), 0)
    B((0, -D+.02, H-.05), (.52, .2, .16), w, .03), B((0, -D-.085, H-.05), (.38, .03, .08), "g_warm", .01)
    for x in (-.24, .24):
        T((x, -D-.1, .2), .06, .016, st, (0, 90, 0), 8, 4)
    with at((0, -D-.1, .13)):                                                        # wipe your feet
        W([(0, 0, .04), (0, -.05, 0), (0, -.3, -.11), (0, -.42, -.12)], .4, "vamberD:fur", section=[(-1, -.05), (1, -.05), (1, .05), (-1, .05)], angle=30)
        W([(0, -.07, .015), (0, -.3, -.085), (0, -.37, -.095)], .3, "vdark:fur", section=[(-1, -.03), (1, -.03), (1, .03), (-1, .03)], angle=30)


def vial():
    st = "vsteelD:bare"
    lathe([(0, 0), (.34, 0), (.36, .03), (.36, .24), (.32, .28), (.3, .34), (.27, .36), (.26, .33), (0, .33)], [st]*7+["g_cyan"], n=24)
    for i in range(6):
        with at(rot=(0, 0, 60*i)):
            B((0, -.355, .14), (.14, .03, .06), "g_cyan" if i % 2 == 0 else "vsteel:bare", .008)
    lathe([(.29, .35), (.29, 1.2)], "glass", n=24)
    lathe([(.27, 1.18), (.31, 1.2), (.33, 1.23), (.33, 1.4), (.3, 1.44), (.2, 1.46), (.2, 1.54), (.17, 1.57), (0, 1.57)], st, n=24), lathe([(0, 1.19), (.3, 1.19)], st, n=20)
    for i in range(6):
        C((.33*cos(rad(60*i+30)), .33*sin(rad(60*i+30)), 1.32), .035, .03, "vsteel:bare", (90, 0, 60*i+120), .008, 6)
    ico((0, 0, .8), (.12, .1, .1), "vsteel:stone", 2, .28, 2.2, flat=True, seed=4)
    W([(0, 0, .33), (0, 0, .72)], .006, "vsteel", 3), W([(0, 0, .88), (0, 0, 1.2)], .006, "vsteel", 3)
    W(curve([(.1, -.3, 1.44), (.24, -.33, 1.4), (.32, -.38, 1.24), (.36, -.4, 1.05)], 3), .02, "vtan:cloth", 5)
    with at((.4, -.41, .72), (0, -9, 14)):
        F([(-.17, -.28), (.17, -.28), (.17, .26), (.08, .38), (-.08, .38), (-.17, .26)], .035, "vyellow:chipped", (0, 0, 0), .008)
        T((0, -.036, .28), .045, .013, "vsteel", UP, 10, 4)
        F([(-.12, -.04), (.12, -.04), (0, .17)], .008, "vink", (0, -.034, 0), 0), F([(-.065, -.01), (.065, -.01), (0, .11)], .008, "vyellow", (0, -.041, 0), 0)
        F(rect(.022, .06, 0, .045), .006, "vink", (0, -.048, 0), 0)
        for z in (-.12, -.19):
            F(rect(.22, .025, 0, z), .008, "vink", (0, -.034, 0), 0)


def recorder():
    o, st = "vflight:chipped", "vsteelD:bare"
    X, Y, H = .74, .44, .78
    for x in (-.5, .5):
        for y in (-.28, .28):
            B((x, y, .05), (.2, .16, .1), st, .015)
    B((0, 0, .08+H/2), (2*X-.06, 2*Y-.06, H-.04), o, .05, seg=2)
    for x in (-1, 1):
        for z in (.12, .08+H-.06):
            B((x*(X-.1), 0, z), (.24, 2*Y, .13), o, .03)
        B((x*(X-.03), 0, .08+H/2), (.07, 2*Y-.12, H-.2), o, .02)
    for x in (-.34, -.06):
        for y in (-1, 1):
            B((x, y*(Y-.028), .08+H/2), (.13, .015, H-.08), "vwhite:alloy", .003)
        B((x, 0, .08+H-.018), (.13, 2*Y-.1, .015), "vwhite:alloy", .003)
    with at((.4, -Y+.03, .42), UP):
        lathe([(.17, 0), (.17, .03), (.14, .045), (.13, .025), (0, .025)], [st, st, st, "viron"], n=18)
        for x, y in [(0, 0)]+[(.05*cos(rad(60*k)), .05*sin(rad(60*k))) for k in range(6)]+[(.095*cos(rad(36*k)), .095*sin(rad(36*k))) for k in range(10)]:
            P(disc(.015, 5), .006, "vink", (x, y, .024), b=0)
    for x, z in ((-.62, .3), (-.62, .68), (.14, .26), (.14, .62)):
        C((x, -Y+.02, z), .035, .03, "vsteel:bare", UP, .008, 6)
    for x in (-.32, .3):
        B((x, 0, .88), (.2, .22, .08), st, .02)
    W(soft([(-.32, 0, .88), (-.32, 0, 1.08), (.3, 0, 1.08), (.3, 0, .88)], .1, 3), .055, "viron:bare", section=[(-.7, -1), (.7, -1), (.7, 1), (-.7, 1)], angle=30)
    g = S.rough(S.cut(S.block((X-.13, -Y+.16, H-.08), (.31, .37, .37), .05), S.block((X+.07, -Y-.04, H+.15), (.2, .24, .2), .03, (20, 30, 40)), k=.02), .014, .1)
    S.sculpt(g, (.3, -.6, .4), (.95, .2, 1.05), "vink:rustpaint", 260, 60)


if __name__ == "__main__":
    models({"StationGlow": biscuit, "StationLoud": buzzer, "StationRoll": gyro, "StationHeavy": airlock, "StationFragile": vial, "StationTreasure": recorder})
