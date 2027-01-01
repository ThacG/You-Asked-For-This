"""The six finds of the airport, after the upper row of assets/previews/Concept_Items_Airport.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

PLANE = [(0, .5), (.05, .42), (.06, .16), (.44, -.06), (.44, -.14), (.06, -.04), (.045, -.3), (.16, -.4), (.16, -.46), (0, -.42)]
PLANE += [(-x, y) for x, y in PLANE[-2:0:-1]]


def pillow():
    m, r, q = "vquilt:cloth", .285, .43
    A = list(range(-66, 247, 11))
    way = [(q*cos(rad(a)), q*sin(rad(a))) for a in A]
    cap = lambda i: r*sin(rad(min(90, 14+i*28)))                                     # the ends are round and full
    with at((0, 0, .27)):                                                            # it lies on its back and sleeps
        W([(x, y, 0) for x, y in way], [cap(min(i, len(A)-1-i)) for i in range(len(A))], m, 14, angle=80)
        for s in (1,):                                                               # its seam runs all around the outside
            W([((q+cap(min(i, len(A)-1-i))+.004)*cos(rad(a)), (q+cap(min(i, len(A)-1-i))+.004)*sin(rad(a)), .0) for i, a in enumerate(A)], .013, "vblue2E:cloth", 4)
        for s in (-1, 1):                                                            # two eyes that stay shut
            skin = lambda x, y: .012+math.sqrt(max(.001, r*r-(math.hypot(x, y)-q)**2))
            X, Y = s*.27, .2
            lid = [(X+(-.125+.05*i), Y-.06*sin(pi*i/5)+.02) for i in range(6)]
            W([(x, y, skin(x, y)) for x, y in lid], .014, "vcream:cloth", 5)
            for i, (dx, dy) in ((0, (-.01, -.068)), (2, (-.012, -.06)), (4, (.02, -.055))) if s < 0 else ((5, (.01, -.068)), (3, (.012, -.06)), (1, (-.02, -.055))):
                x, y = lid[i]
                W([(x, y, skin(x, y)), (x+dx, y+dy, skin(x+dx, y+dy))], [.013, .009], "vcream:cloth", 4)


def gong():
    o = "vbrown:satin"
    for s in (-1, 1):
        B((s*.57, 0, .76), (.15, .15, 1.2), o, .02), B((s*.57, 0, .2), (.2, .3, .14), o, .03)
        P([(-.36, 0), (-.22, 0), (-.18, .03), (.18, .03), (.22, 0), (.36, 0), (.36, .07), (.27, .15), (-.27, .15), (-.36, .07)], .22, o, (s*.57-.11, 0, 0), SIDE, .018)
        with at((s*.72-.0, 0, 1.43), UP):
            lathe([(0, -.11), (.1, -.11), (.13, -.09), (.13, .09), (.1, .11), (0, .11)], o, n=14, angle=40)
    B((0, 0, .2), (1.0, .11, .11), o, .014), B((0, 0, 1.43), (1.44, .17, .17), o, .022)
    with at((0, 0, .8), UP):
        lathe([(0, -.06), (.44, -.06), (.475, -.045), (.485, 0), (.475, .045), (.45, .06), (.14, .068), (.1, .1), (.05, .118), (0, .12)], GOLD, n=32, angle=50)
        for r in (.4, .27):
            T((0, 0, .057), r, .013, "vbronze:gilt", n=32, k=4)
    for s in (-1, 1):
        for y in (-.02, .07):
            W([(s*.22, -.02, 1.19), (s*.23, y-.02, 1.25), (s*.24, -.1 if y < 0 else .1, 1.36)], .02, "vbrown:cloth", 5)
        T((s*.24, 0, 1.43), .125, .02, "vbrown:cloth", (0, 90, 0), 12, 5)
        C((s*.22, -.02, 1.19), .026, .17, BRASS, UP, 0, 8)
    W([(.37, -.34, .16), (.56, -.1, .84)], [.035, .045], "vclay:satin", 9), ball((.566, -.09, .87), .065, "vclay:satin", n=10)
    ball((.36, -.36, .15), (.15, .15, .15), "vivory:cloth", n=14), T((.388, -.315, .262), .046, .018, "vrope:cloth", (-18, 15, 0), 10, 4)


def lamp():
    y = "vhoney:chipped"
    lathe([(0, 0), (.47, 0), (.49, .02), (.49, .09), (.46, .115), (.29, .12), (.26, .15), (.25, .2), (.19, .22), (.19, .36), (.25, .38), (.25, .43), (.3, .45)], y, n=26, angle=40)
    lathe([(0, .44), (.47, .44), (.5, .46), (.5, .59), (.47, .61), (.39, .615), (0, .62)], y, n=26, angle=40)
    for i in range(6):
        a = 360/6*i+30
        C((.39*cos(rad(a)), .39*sin(rad(a)), .135), .052, .05, "vsteel:bare", b=.012, n=6), C((.435*cos(rad(a)), .435*sin(rad(a)), .625), .046, .05, "vsteel:bare", b=.012, n=6)
        with at(rot=(0, 0, a+30)):
            C((0, -.505, .525), .046, .04, "vsteel:bare", UP, .01, 6)
    lathe([(.375, .61), (.38, .66), (.35, .69), (.3, .69)], "vsapphire:gloss", n=26, angle=40)
    lathe([(.285, .69), (.29, 1.05), (.26, 1.17), (.19, 1.26), (.09, 1.3), (0, 1.305)], "g_blue", n=18, angle=80)
    out = [(.335, .67), (.34, 1.06), (.305, 1.205), (.215, 1.31), (.1, 1.355)]
    for i in range(20):                                                              # thick ribs of blue glass around the light
        with at(rot=(0, 0, 18*i)):
            W([(0, -r+.016, z) for r, z in out], [.027, .027, .024, .018, .011], "vsapphire:gloss", 4, angle=80)
    lathe([(.14, 1.325), (.12, 1.365), (.06, 1.385), (0, 1.39)], "vsapphire:gloss", n=16, angle=60)


def trunk():
    l, d, b_ = "vbrown:leather", "vbrownL:leather", BRASS
    X, Y, H = 1.26, .8, .86
    waist = lambda p: 1-.03*np.cos(p[:, 0]*2.2)
    base = S.block((0, 0, H/2), (2*X-.04, 2*Y-.04, H), .12)
    low = lambda p: base(p)+.03*np.sin(p[:, 0]*3.1+1)*np.sin(p[:, 2]*4+p[:, 1]*2.2)
    S.sculpt(low, (-1.4, -1, -.05), (1.4, 1, 1), l, 340, 64)
    hood = S.block((0, 0, H+.43), (2*X+.1, 2*Y+.1, .74), .2)
    def top(p):                                                                      # its flap hangs in waves over what it cannot hold
        q = p.copy()
        q[:, 2] += .05*np.cos(p[:, 0]*pi/.36)*(p[:, 2] < H+.4)+.16*(p[:, 0]/X)**2*(p[:, 2] > H+.4)+.1*(p[:, 1]/Y)**2*(p[:, 2] > H+.4)
        return hood(q)
    S.sculpt(top, (-1.5, -1.05, H-.05), (1.5, 1.05, 2), l, 520, 72)
    cloth = ["vivory:cloth", "vblue2:cloth", "vcream:cloth", "vtan:cloth"]
    for i in range(7):                                                               # shirts all around
        x = -1.06+.35*i
        ico((x, -Y+.02, H+.03+.015*sin(i*2)), (.24, .13, .11), cloth[i % 4], 1, .03, 2, (0, 14*sin(i*2), 0))
    for s in (-1, 1):
        for i in range(3):
            ico((s*(X-.02), -.5+.45*i, H+.03), (.13, .27, .11), cloth[(i+1) % 4], 1, .03, 2)
    for x in (-.74, 0, .74):                                                         # three belts that hold for now
        path_ = [(x, -Y-.045, .02), (x, -Y-.06, .5), (x, -Y-.12, H+.06), (x, -Y-.1, H+.5), (x, -Y+.1, H+.73), (x, 0, H+.83), (x, Y-.1, H+.73), (x, Y+.1, H+.5), (x, Y+.06, .02)]
        W(path_, .1, d, section=[(-.28, -1.1), (.28, -1.1), (.28, 1.1), (-.28, 1.1)], angle=40)
        with at((x, -Y-.14, H-.02), UP):
            W([(a, c_, .015) for a, c_ in soft(rect(.34, .32), .05, 2, True)], .036, b_, 5, closed=True), B((0, .0, .03), (.035, .3, .03), b_, .005)
        with at((x, -Y-.1, H-.32), UP):
            P([(-.1, .16), (-.1, -.14), (0, -.22), (.1, -.14), (.1, .16)], .035, d, b=.006)
            P(disc(.022, 6), .004, "vink", (0, -.04, .035), b=0)
    grow = lambda f: lambda p: f(p)-.022
    for x in (-1, 1):
        for y in (-1, 1):
            bit = lambda f, z, k: S.both(grow(f), S.ball((x*(X+.02), y*(Y+.02), z), (k, k, k)), .01)
            S.sculpt(bit(low, .0, .34), (min(x*.8, x*1.5), min(y*.4, y*1.1), -.05), (max(x*.8, x*1.5), max(y*.4, y*1.1), .5), b_, 70, 30)
            if y < 0:
                C((x*(X-.13), y*(Y+.01), .14), .035, .04, b_, UP, .01, 7)
            S.sculpt(bit(top, H+.68, .36), (min(x*.8, x*1.5), min(y*.3, y*1.1), H+.2), (max(x*.8, x*1.5), max(y*.3, y*1.1), H+1.1), b_, 80, 32)
    for s in (-1, 1):
        R((s*.3, 0, H+.83), (.16, .2, .08), b_, .03, .012, seg=2), T((s*.3, 0, H+.9), .06, .022, b_, (90, 0, 90), 10, 4)
    W(curve([(-.3, 0, H+.92), (-.27, 0, H+1.06), (-.1, 0, H+1.12), (.1, 0, H+1.12), (.27, 0, H+1.06), (.3, 0, H+.92)], 2), .06, d, 7)
    with at((.37, -Y-.1, H+.04)):                                                    # the sock that got away
        foot = [(.02, .06), (.02, -.3), (.0, -.4), (-.1, -.52), (-.22, -.58)]
        W([(x, 0, z) for x, z in foot], [.12, .12, .125, .13, .085], "vivory:cloth", 10, section=[(.42*cos(2*pi*i/10), sin(2*pi*i/10)) for i in range(10)])
        for z in (-.09, -.18):
            B((.02, 0, z), (.25, .115, .045), "vred:cloth", .01)


def globe():
    lathe([(0, 0), (.56, 0), (.585, .03), (.585, .1), (.55, .13), (.53, .15), (.5, .2), (.47, .31), (.5, .335), (.5, .37), (.46, .39), (0, .39)], "vbrown:satin", n=28, angle=35)
    T((0, 0, .385), .455, .02, BRASS, n=28, k=5)
    Z, r = .9, .56
    lathe([(r*cos(rad(a)), Z+r*sin(rad(a))) for a in [-62, -48, -34, -20, -6, 8, 22, 36, 50, 64, 77, 88]], "glass", n=24, angle=80)
    lathe([(.43, .4), (.44, .46), (.36, .5), (.2, .53), (0, .55)], "vsnow:cloth", n=18, angle=80)
    w = "vwhite:satin"                                                               # the tower
    lathe([(.11, .5), (.085, .62), (.075, .92), (.1, .96), (.13, .98)], w, n=10, angle=50)
    for i in range(3):
        B((0, -.085, .62+.1*i), (.035, .02, .05), "vnavy", 0)
    lathe([(.13, .98), (.185, 1.1), (.16, 1.105)], "vsea:gloss", n=8, angle=20), lathe([(0, .975), (.14, .975), (.14, .99), (.125, .995)], w, n=8, angle=20)
    for i in range(8):
        a = rad(45*i)
        W([(.133*cos(a), .133*sin(a), .98), (.188*cos(a), .188*sin(a), 1.1)], .009, w, 3)
    lathe([(.2, 1.1), (.205, 1.125), (.12, 1.16), (.05, 1.18), (.04, 1.24), (0, 1.25)], w, n=8, angle=40), C((0, 0, 1.3), .01, .12, "vred", b=0, n=5), ball((0, 0, 1.36), .02, "vred:gloss", n=6)
    g = np.random.default_rng(5)
    for i in range(6):                                                               # bushes under snow
        a, q = rad(60*i+25), .29
        ball((q*cos(a), q*sin(a), .55), (.09, .09, .075), "vsockD:cloth", n=7), ball((q*cos(a), q*sin(a), .59), (.075, .075, .05), "vsnow:cloth", n=7)
    ring_ = [(.36*cos(rad(a)), .36*sin(rad(a)), .9+.05*sin(rad(a+60))) for a in range(-335, -62, 17)]
    W(ring_, [.006+.02*min(1, i/8) for i in range(len(ring_))], "vsnow:cloth", 5)    # where it has been, round and round
    with at((.235, -.31, .93), (0, -14, -64+90), .68):                                   # the little plane, nose along its ring
        with at(rot=(0, 0, 90)):
            W([(0, .28, .0), (0, .2, 0), (0, .0, 0), (0, -.2, 0), (0, -.3, -.01)], [.02, .05, .065, .062, .02], w, 8)
            P([(-.34, .1), (-.34, .04), (-.04, -.1), (.04, -.1), (.34, .04), (.34, .1), (0, .04)], .025, "vred:satin", (0, 0, -.02), b=0), P([(-.13, .28), (-.13, .24), (0, .17), (.13, .24), (.13, .28), (0, .25)], .02, "vred:satin", (0, 0, .03), b=0)
            with at((-.012, .2, .03)):
                plate([(0, 0), (.1, 0), (.1, .14), (.06, .14)], .024, "vred:satin", rot=SIDE, b=0)
    for i in range(26):                                                              # snow that never lands
        v = Vector(g.normal(size=3)).normalized()*float(g.uniform(.3, .5))
        if v.z > -.28:
            ico((v.x, v.y, Z+v.z), float(g.uniform(.014, .024)), "vwhite", 0)


def ticket():
    v = "vcrimson:velvet"
    bm_ = [(-.46, -.3), (.46, -.3), (.46, .3), (-.46, .3)]
    rows = [[(x*k*1.12, y*k*1.05, z) for x, y in soft(bm_, .06, 2, True)] for k, z in ((1.02, .0), (1.05, .05), (1.0, .09), (.8, .33), (.72, .36))]
    loft(rows, v, 40), P([(x*.82, y*.76) for x, y in soft(bm_, .06, 2, True)], .02, v, (0, 0, .345), b=.008)
    rim = [Vector((x*1.18, y*1.11, .04)) for x, y in soft(bm_, .06, 3, True)]
    far = [0]
    for p, q in zip(rim, rim[1:]+rim[:1]):
        far.append(far[-1]+(q-p).length)
    cord, n = [], 64
    for i in range(n):
        d = far[-1]*((i/n+.65) % 1)                                                  # its ends meet at the back
        j = max(k for k in range(len(rim)) if far[k] <= d)
        cord.append(tuple(rim[j].lerp(rim[(j+1) % len(rim)], (d-far[j])/max(1e-6, far[j+1]-far[j]))))
    W(cord, [.045 if i % 2 else .03 for i in range(n)], GOLD, 6, closed=True, angle=25)
    with at((0, .02, .7), (-10, -13, 0)):
        w, h, n = .76, .35, .1                                                       # two notches, a dotted line and a plane
        bite = lambda s: [(s*w-s*n*sin(rad(a)), n*cos(rad(a))) for a in range(5, 176, 34)]
        corner = lambda x, y, a: arcpts(.06, a, a+90, 3, (x, y))
        pts = corner(-w+.06, -h+.06, 180)+corner(w-.06, -h+.06, 270)+bite(1)[::-1]+corner(w-.06, h-.06, 0)+corner(-w+.06, h-.06, 90)+bite(-1)
        with at((0, 0, 0), UP):
            plate(pts, .11, GOLD, (0, 0, -.055), b=.016, seg=1)
            for side in (0, 180):
                k = 1 if side == 0 else -1
                with at(rot=(0, side, 0)):
                    for i in range(8):
                        P(rect(.04, .052, .46*k, -.287+.082*i), .004, "vbronzeD:satin", (0, 0, .053), b=0)
                    with at((-.16*k, 0, .053), (0, 0, -62), .64):
                        flip = sum(a[0]*b_[1]-b_[0]*a[1] for a, b_ in zip(PLANE, PLANE[1:])) < 0
                        P(PLANE[::-1] if flip else PLANE, .008, "vbronzeD:satin", b=0)


if __name__ == "__main__":
    models({"AirportRoll": pillow, "AirportLoud": gong, "AirportGlow": lamp, "AirportHeavy": trunk, "AirportFragile": globe, "AirportTreasure": ticket})
