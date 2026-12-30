"""Backrooms items after assets/previews/Concept_Items_Backrooms.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *


def tile():
    bow = lambda x, y: .02+.17*((x/.8)**2*.75+(y/.8)**2*.45)
    n, rows = 8, []
    for i in range(n+1):
        row = []
        for j in range(n+1):
            x, y = -.8+1.6*i/n, -.8+1.6*j/n
            over = x-y-1.02
            if over > 0:                                                             # one corner has gone to crumbs
                x, y = x-over*.5+.05*sin(i*5+j*3), y+over*.5+.05*cos(i*4-j*7)
            row.append((x, y, bow(x, y)+.05))
        rows.append(row)
    sheet(rows, "vcream:plaster", .1, 30)
    top = lambda x, y: bow(x, y)+.108
    N = 32
    wob = lambda i, k: .37*k*(1+.13*sin(i*1.3)+.1*sin(i*2.9+1))
    bm = bmesh.new()
    rings = [[bm.verts.new((wob(i, k)*cos(2*pi*i/N), wob(i, k)*.82*sin(2*pi*i/N), top(wob(i, k)*cos(2*pi*i/N), wob(i, k)*.82*sin(2*pi*i/N))+.004)) for i in range(N)] for k in (.72, .9, 1.06, 1.12)]
    for a_, b_, mi in zip(rings, rings[1:], (0, 1, 2)):
        for i in range(N):
            bm.faces.new((a_[i], b_[i], b_[(i+1) % N], a_[(i+1) % N])).material_index = mi
    emit(bm, ["vtan:plaster", "vcrema:plaster", "vbrown:plaster"], 80)
    for i in range(70):
        x, y = u(-.74, .74), u(-.74, .74)
        if x-y < .9:
            r = u(.012, .024)
            flat([(x+r*cos(k*1.57+i), y+r*sin(k*1.57+i)) for k in range(4)], "vdark:plaster", lambda x, y: top(x, y)+.006)
    for i in range(11):
        t = -.42+.084*i
        x, y = .52+t*.62, -.52+t*.62
        ico((x+u(-.03, .03), y+u(-.03, .03), bow(x, y)+u(.02, .06)), (u(.05, .08), u(.05, .08), u(.035, .05)), "vtan:plaster", 1, .3, 1.5, flat=True, seed=i)
    for x, y, r in ((.62, -.72, .055), (.75, -.6, .04), (.72, -.76, .025)):
        ico((x, y, r*.7), r, "vcream:plaster", 1, .3, 1.5, flat=True, seed=int(r*99))


def ballast():
    st = "vsteel:bare"
    bm = kit._box((1.15, .42, .36))
    bevel(bm, .02, 1)
    cuts = []
    for x, a, b_ in ((.12, 38, 16), (.24, -30, -24)):
        c = kit._box((.26, .7, .26))
        bmesh.ops.rotate(c, cent=(0, 0, 0), matrix=Euler((rad(b_), rad(45), rad(a))).to_matrix(), verts=c.verts)
        bmesh.ops.translate(c, vec=(x, -.08, .29), verts=c.verts)
        cuts.append((c, 0))
    with at((-.02, 0, .23)):
        emit(carve(bm, cuts), st, 25)
    for s in (-1, 1):
        B((s*.66-.02, 0, .03), (.2, .5, .04), st, .012)
        for y in (-.17, .17):
            C((s*.69-.02, y, .055), .04, .02, "vink", b=0, n=8)
    for x0 in (-.42, .3):
        for i in range(4):
            for s in (-1, 1):
                R((x0+.055*i, s*.211, .16), (.026, .012, .17), "vink", .01, 0, seg=1)
    for x in (-.55, .5):
        for y in (-.16, .16):
            C((x, y, .415), .02, .014, "vsteel", b=0, n=6)
    T((-.6, 0, .24), .13, .035, st, (0, 90, 0), 12, 5), C((-.6, 0, .24), .12, .02, "vink", (0, 90, 0), 0, 10)
    for i, m in enumerate(("vred", "vblue", "vyellow", "vgreen")):
        y = .09-.06*i
        p = curve([(-.55, y*.7, .24+.03*(i % 2)), (-.72, y*1.6, .26-.02*i), (-.86-.02*i, y*2.6-.03, .15), (-.99+.05*i, y*3.4-.08, .05)], 3)
        W(p, .036, m+":satin", 7)
        d = (Vector(p[-1])-Vector(p[-2])).normalized()
        W([p[-1], tuple(Vector(p[-1])+d*.06)], .02, "copper", 5)
    iv = "vivory:satin"
    R((.58, 0, .4), (.24, .34, .1), iv, .05, .02, seg=2)
    for s in (-1, 1):
        F([(.47, .46), (.7, .46), (.7, .6), (.65, .68), (.55, .68), (.47, .6)], .07, iv, (0, s*.13+.035, 0), .015)
    with at((.6, 0, .56), (0, 38, 0)):
        rings, n = [], 14
        bm = bmesh.new()
        for z, r in ((0, .085), (.34, .085), (.34, .065), (.1, .065)):
            rings.append([bm.verts.new((r*cos(2*pi*i/n), r*sin(2*pi*i/n), z+(.07*((i*5) % 3) if z > .3 else 0))) for i in range(n)])
        for a, b_ in zip(rings, rings[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i]))
        emit(bm, "vwhite:gloss", 40)
        C((0, 0, .02), .1, .08, "vsteel:bare", n=12)


def arrow():
    iv = "vivory:oldpaint"
    R((0, 0, 0), (1.62, .36, .78), iv, .07, .04, seg=2)
    B((0, -.175, .4), (1.4, .04, .57), "g_mint", .01)
    for a, b_ in (((-.74, .09), (.74, .09)), ((-.74, .71), (.74, .71)), ((-.74, .09), (-.74, .71)), ((.74, .09), (.74, .71))):
        W([(a[0], -.18, a[1]), (b_[0], -.18, b_[1])], .032, iv, 5)
    for x in (-.74, .74):
        for z in (.08, .72):
            C((x, -.215, z), .032, .02, "vsteelD", UP, .005, 7)
    w, cx, cz = "vwhite:satin", .18, .42
    out, inn = arcpts(.24, 178, -90, 16, (cx-.02, cz)), arcpts(.135, 178, -90, 16, (cx-.02, cz))      # it bends round until it points at itself
    out, inn = [((x-cx)*1.35+cx-.1, z) for x, z in out], [((x-cx)*1.35+cx-.1, z) for x, z in inn]
    F(out+inn[::-1], .03, w, (0, -.19, 0), 0)
    F([(.07, .18), (.07, .285), (-.12, .285), (-.12, .18)], .03, w, (0, -.19, 0), 0)
    F([(-.12, .11), (-.12, .355), (-.38, .232)], .03, w, (0, -.19, 0), 0)
    with at((.2, .02, 1.0), (0, 10, 0)):
        B((0, 0, 0), (.86, .24, .06), iv, .015)
        for s in (-1, 1):
            C((s*.34, 0, .0), .04, .07, "vink", b=0, n=8)
        for i in range(5):
            ico((-.12+.06*i, 0, -.03), (.05, .09, .03+.012*(i % 2)), "vtan:plaster", 1, .3, flat=True, seed=i)
    for i in range(4):
        F([(-.12+.1*i, .76), (.0+.1*i, .76), (-.05+.1*i, .83+.03*(i % 2))], .1, iv, (.0, .05, 0), .005)
    for x, m, d in ((-.02, "vred", -.05), (.1, "vblue", .05)):
        W(curve([(x, 0, .76), (x+d, -.02, .84), (x+.08+d*.5, 0, .92), (x+.14, 0, .99)], 3), .032, m+":satin", 6)


def copier():
    y_, d = "vmanila:chipped", -.62
    B((0, .1, .1), (1.96, 1.5, .1), "vbrown:satin", .02)
    for x in (-.8, .8):
        for y in (-.5, .7):
            C((x, y, .035), .08, .07, "vink:rubber", n=8)
    bx = lambda x0, x1, y0, y1, z0, z1, m=y_, b=.025: B(((x0+x1)/2, (y0+y1)/2, (z0+z1)/2), (x1-x0, y1-y0, z1-z0), m, b)
    bx(-1, -.35, d, .84, .15, 1.0), bx(.9, 1.0, d, .84, .15, 1.0), bx(-.4, .95, .3, .84, .15, 1.0)
    bx(-.36, .92, d+.06, .3, .15, .22), bx(-.36, .92, d+.06, .3, .56, .6), bx(-.36, .92, -.2, .32, .2, .98, "vink:satin", 0)
    bx(-1.04, 1.04, d-.05, .88, 1.0, 1.26, y_, .04)
    bx(-.86, .38, d+.1, .62, 1.255, 1.275, "vsteelD:gloss", .005), bx(-.78, .3, d+.17, .55, 1.262, 1.282, "vnavy:gloss", 0)
    with at((.74, -.12, 1.27), (0, 0, 0)):
        R((0, 0, -.02), (.5, .8, .06), "vsteelD:satin", .05, .02, seg=2)
        for i, m in enumerate(("vsteel", "vsteel", "vgreen", "vorange")):
            B((-.1+.2*(i % 2), .14-.24*(i//2), .06), (.15, .17, .06), m+":satin", .015)
    for z, out in ((.63, .3), (.24, .5)):                                            # both drawers stick out
        y0 = d-out
        bx(-.34, .9, y0, y0+.07, z, z+.31), bx(-.3, -.26, y0+.05, .0, z+.02, z+.24, "vsteel:satin", 0), bx(.82, .86, y0+.05, .0, z+.02, z+.24, "vsteel:satin", 0), bx(-.3, .86, y0+.05, 0, z+.02, z+.05, "vsteel:satin", 0)
        bx(.08, .48, y0-.02, y0+.01, z+.09, z+.21, "vsteelD:satin", .01), bx(.12, .44, y0-.027, y0, z+.11, z+.17, "vink:satin", 0)
        bx(-.22, .78, y0+.1, 0, z+.05, z+.17, "vwhite:paper", .008)
    rows = []
    for i in range(13):
        x = -.3+.083*i
        z = .8+.15*(i % 2)
        rows.append([(x, d-.3, z-.08), (x, d+.1, z+.03), (x, -.2, z)])
    sheet(rows, "vwhite:paper", .014, 10)
    for i in range(5):
        bx(-1.012, -.99, -.2, .3, .5+.075*i, .53+.075*i, "vbrown:satin", 0)
    with at((-.24, .74, 1.28), (-56, 0, 0)):
        with at((0, -.66, .05)):
            R((0, 0, 0), (1.36, 1.24, .13), y_, .08, .035, seg=2)
            B((0, 0, -.008), (1.12, 1.0, .03), "vwhite:satin", .008)
    for x in (-.66, .18):
        C((x, .74, 1.29), .06, .22, "vsteelD:satin", (0, 90, 0), .015, 8)


def tape():
    t, side = "vtape:gloss", "vtapeD:satin"
    with at((.02, .22, .86), (90, 0, 0)):
        lathe([(.27, -.27), (.52, -.27), (.53, -.26), (.53, .26), (.52, .27), (.45, .262), (.42, .27), (.36, .262), (.33, .27), (.3, .265), (.27, .27)], [side, side, t, side, side, "vtape:satin", side, "vtape:satin", side, side], n=28)
        lathe([(.27, .28), (.22, .28), (.22, -.28), (.27, -.28)], "vtan:paper", n=22)
    rows = []
    for i in range(33):
        a = 2*pi*i/32
        k = 1/(1+sin(a)**2)
        x, y = .72*cos(a)*k, 1.25*sin(a)*cos(a)*k*.72
        lift = .035*sin(a)
        rows.append([(x, y-.3, .02+max(0, lift)), (x, y-.3, .35+max(0, lift))])
    sheet(rows, t, .024, 80)
    rows = [[(x-.13, y, z), (x+.13, y, z)] for x, y, z in curve([(-.36, -.6, .04), (-.24, -.6, .16), (-.12, -.52, .34), (-.02, -.36, .56), (.02, -.2, .645), (.02, .0, .625), (.02, .3, .62)], 2)]
    sheet(rows, t, .024, 80)


def floor():
    b_ = "vbrassD:gilt"
    R((0, 0, 0), (1.12, .4, 1.62), b_, .08, .035, seg=3)
    y = -.2
    for x in (-.48, .48):
        for z in (.09, 1.53):
            C((x, y-.008, z), .04, .03, "vgold:gilt", UP, .01, 9), B((x, y-.025, z), (.055, .006, .012), "vink", 0, (0, 35, 0))
    for i in range(12):
        x, z = (-.24, .24)[i % 2], .44+.2*(i//2)
        with at((x, y, z), UP):
            lathe([(.1, 0), (.1, .025), (.085, .035), (.078, .02)], "vgold:gilt", n=11)
            if i == 6:                                                               # nobody knows where the seventh went
                flat(disc(.08, 14), "vink", lambda *_: .004)
                W([(-.03, .02, .0), (-.02, -.02, .05), (.03, -.05, .06)], .012, "vred", 4), W([(.03, .03, 0), (.02, 0, .04), (-.01, -.06, .07)], .012, "vblue", 4)
            else:
                lathe([(.08, .02), (.076, .05), (.06, .062), (0, .064)], "vcream:satin", n=11)
                text(str(i+1), (0, -.004, .066), .1, "vink", (0, 0, 0), depth=.003, fine=1)
    with at((0, y, .22), UP):
        lathe([(.14, 0), (.14, .03), (.12, .04), (.112, .02)], "vgold:gilt", n=18)
        lathe([(.112, .02), (.106, .06), (.08, .078), (0, .082)], "g_warm", n=18)


if __name__ == "__main__":
    models({"BackroomsFragile": tile, "BackroomsLoud": ballast, "BackroomsGlow": arrow, "BackroomsHeavy": copier, "BackroomsRoll": tape, "BackroomsTreasure": floor})
