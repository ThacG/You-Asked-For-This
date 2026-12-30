"""Supermarket items after assets/previews/Concept_Items_Supermarket.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *


def melon():
    X, R_, cz = .76, .59, .57
    n, m = 28, 14
    bm = bmesh.new()
    skin = lambda x, a, k=1: (x, k*R_*math.sqrt(max(0, 1-(x/X)**2))**.92*cos(a), max(.0, cz+k*R_*math.sqrt(max(0, 1-(x/X)**2))**.92*sin(a)))
    rows = []
    for j in range(m+1):
        x = -X*cos(pi*j/m)
        rows.append([bm.verts.new(skin(x, 2*pi*(i+.32*(-1)**j*((i//2) % 2*2-1)*(0 < j < m))/n)) for i in range(n)])
    for j in range(m):
        for i in range(n):
            f = bm.faces.new((rows[j][i], rows[j][(i+1) % n], rows[j+1][(i+1) % n], rows[j+1][i]))
            f.material_index = (0, 0, 1, 1)[i % 4] if 0 < j < m-1 else 0
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["vmelonD:satin", "vlime:satin"], 80)
    C((-X-.02, 0, cz), .06, .1, "vbrown:bark", (0, 82, 0), .02, 8, .045)
    T((-X+.02, 0, cz), .075, .025, "vcrema:bark", (0, 90, 0), 9, 4)
    for x0, x1, a, w in ((-.32, .3, 214, .035), (-.2, .42, 221, .05), (-.38, .16, 229, .04), (.02, .5, 209, .022), (-.1, .36, 236, .03), (-.48, -.1, 219, .02)):
        for k in range(1):
            pts = [skin(x0+(x1-x0)*t, rad(-a+90+90-4*t), 1.0) for t in (0, .25, .5, .75, 1)]
            pts = [(p[0], -abs(p[1]), p[2]) for p in pts]
            W(pts, [w*.3, w, w*.8, w*.7, w*.2], "vcrema:soil" if w < .04 else "vbrown:soil", 4)
    a, x = rad(38), .3
    p = Vector(skin(x, pi-a))
    nrm = Vector((x/X**2, p.y/R_**2, (p.z-cz)/R_**2)).normalized()
    with at(tuple(p-nrm*.012), tuple(degrees(q) for q in nrm.to_track_quat("Z", "Y").to_euler())):
        dome = lambda r: .034-r*r*.8
        lathe([(0, dome(0)), (.13, dome(.13)), (.15, dome(.15)), (.185, dome(.185)), (.19, dome(.19)-.03)], ["vcream:paper", "vred:paper", "vcream:paper", "vcream:paper"], n=16)
        sheet([[(.09, .1, .03), (.16, .06, .02)], [(.11, .15, .07), (.17, .1, .06)], [(.07, .13, .1), (.13, .07, .09)]], "vtan:paper", .01)


def bell():
    lathe([(0, 0), (.55, 0), (.6, .03), (.61, .1), (.58, .17), (.5, .2), (0, .2)], "vwine:oldpaint", n=24)
    dome = S.cut(S.both(S.ball((0, 0, .22), (.5, .5, .42)), lambda p: .2-p[:, 2], .03), S.ball((.27, -.36, .56), (.17, .15, .15)), k=.04)
    S.sculpt(dome, (-.55, -.55, .15), (.55, .55, .7), "vgold:gilt", 900, 90)
    T((0, 0, .235), .5, .03, "vgold:gilt", n=24, k=6)
    lathe([(.14, .6), (.14, .66), (.1, .68), (.1, .72), (.07, .73), (.07, .84)], "vgoldD:gilt", n=14)
    lathe([(0, .8), (.2, .8), (.24, .82), (.245, .9), (.22, .94), (0, .95)], "vink:satin", n=20)


def soup():
    r, st = .45, "vsteel:bare"
    lathe([(0, 0), (r-.02, 0), (r+.02, .03), (r+.02, .07), (r-.02, .09), (r-.015, .1), (r-.015, .16), (r-.015, .72), (r-.015, .78), (r-.02, .79), (r+.02, .81), (r+.02, .86), (r-.02, .88), (r-.05, .85), (r-.05, .74), (0, .74)],
          [st]*5+["vcream:paper", "vgreen:paper", "vcream:paper"]+[st]*6+["vorange:gloss"], n=22)
    q = r-.013
    w = "vwhite:paper"
    on([(x+.1, z+.63) for x, z in disc(.055, 10)], q, w)
    for a, b_, r1, r2 in (((.05, .53), (-.02, .38), .055, .05), ((.05, .54), (-.1, .5), .028, .026), ((-.1, .5), (-.14, .42), .026, .024), ((.07, .54), (.15, .47), .026, .024), ((.15, .47), (.24, .5), .024, .022),
                          ((-.01, .38), (.11, .33), .036, .032), ((.11, .33), (.1, .2), .032, .028), ((-.03, .38), (-.09, .27), .036, .032), ((-.09, .27), (-.21, .24), .032, .028)):
        on(limb(a, b_, r1, r2, 3), q, w)
    for x, y, s in ((-.25, .12, .04), (.02, -.28, .03), (.3, .05, .045), (-.05, .1, .05), (-.32, -.08, .03), (.12, .25, .04)):
        ico((x, y, .742), (s, s, s*.5), "coral:gloss", 1)
    g, z, k = "g_mint", .765, .026
    W(curve([(-.27, 0, z), (-.26, -.13, z), (-.18, -.16, z), (-.13, -.09, z), (-.14, .03, z)], 2), k, g, 5)
    T((.24, -.1, z), .07, k, g, n=10, k=5)
    W([(-.02, -.2, z), (.13, -.17, z)], k, g, 5), W([(.055, -.185, z), (.08, -.32, z)], k, g, 5)
    W(curve([(.1, .1, z), (.03, .13, z), (-.03, .07, z), (.01, 0, z), (.08, .02, z), (.07, .06, z)], 2), k, g, 5)
    rows = []                                                                        # the lid, peeled back
    for t in np.linspace(0, 1, 7):
        y = .32-.62*t
        half = .4*math.sqrt(max(.03, 1-(2*t-1)**2))**.8
        ang = t*1.15
        cx, cy, cz = 0, .4-.52*sin(ang), .84+.5*(1-cos(ang))+.34*t
        rows.append([(half*j, cy, cz-.07*j*j) for j in (-1, -.5, 0, .5, 1)])
    with at(rot=(0, 0, -24)):
        sheet(rows, st, .022, 60)
        e = rows[-1][2]
        with at((0, e[1]+.02, e[2]+.03), (24, 0, 0)):
            T((0, -.12, .03), .085, .022, "vsteel:bare", n=10, k=5), B((0, -.0, .015), (.09, .14, .025), "vsteel:bare", .008)


def ham():
    wood = "vtan:timber"
    for y in (-.8, 0, .8):
        B((0, y, .25), (2.4, .36, .07), wood, .015, seg=1)
        for x in (-1, 0, 1):
            B((x, y, .11), (.34, .3, .22), "vcrema:timber", .015)
    for y in (-.4, .4):
        B((0, y, .25), (2.4, .3, .07), wood, .015)
    w, d, h = .37, .43, .74
    def level(k, z):
        x, y, c = w*k, d*k, .1
        return [(x-c, -y, z), (x, -y+c, z), (x, y-c, z), (x-c, y, z), (-x+c, y, z), (-x, y-c, z), (-x, -y+c, z), (-x+c, -y, z)]
    for ix in range(3):
        for iy in range(2):
            for iz in range(2):
                with at((-.79+.79*ix+u(-.015, .015), -.46+.92*iy, .285+iz*(h+.01)), (0, 0, u(-2, 2))):
                    bm = bmesh.new()
                    rings = [[bm.verts.new(p) for p in level(k, z)] for k, z in ((.97, 0), (1.03, .03), (.95, .08), (.95, .25), (.95, h-.09), (1.03, h-.03), (.97, h))]
                    for i, (a, b_) in enumerate(zip(rings, rings[1:])):
                        for j in range(8):
                            bm.faces.new((a[j], a[(j+1) % 8], b_[(j+1) % 8], b_[j])).material_index = (0, 0, 1, 2, 0, 0)[i]
                    bm.faces.new(rings[-1])
                    emit(bm, ["vgold:gilt", "vred:satin", "vpink:satin"], 40)
                    if iz:
                        T((.0, -.05, h+.01), .09, .022, "vsteelD:bare", n=8, k=3), B((0, .07, h-.01), (.07, .16, .03), "vsteelD:bare", .008)
                    def meat():
                        F([(x*1.25+.03, z+.39) for x, z in disc(.17, 8)], .012, "vham:food", (0, 0, 0), 0)
                        F([(x*.8-.12, z+.37) for x, z in disc(.13, 7)], .018, "vpink:food", (0, 0, 0), 0)
                        F([(x-.12, z+.37) for x, z in disc(.03, 4)], .022, "vwhite:food", (0, 0, 0), 0)
                    if iy == 0:
                        with at((0, -d*.95+.004, 0)):
                            meat()
                    if ix == 2 and iz:
                        with at((w*.95-.004, 0, 0), (0, 0, 90)):
                            meat()
    y, x, t = -.92, 1.2, 1.8                                                         # what is left of the plastic film
    g = "glass"
    sheet([[(-.1+.1*(i % 2)+.09*i, y-.02*(i % 2), 1.78-.24*i), (.5, y-.04*(i % 3), 1.79-.22*i), (x, y-.01, 1.79-.24*i)] for i in range(6)], g, .008, 20)
    sheet([[(-.1+.12*(i % 2), y+.46*i, 1.81+.03*(i % 2)), (.5, y+.46*i, 1.83-.02*(i % 2)), (x, y+.46*i, 1.8)] for i in range(5)], g, .008, 20)
    sheet([[(x+.015*(i % 2), y+.45*j, 1.8-.24*i-(.16 if j % 2 and i == 6 else 0)) for j in range(5)] for i in range(7)], g, .008, 20)


def sample():
    st = "vsteel:bare"
    lathe([(0, 0), (.48, 0), (.53, .04), (.56, .1), (.55, .13), (.5, .13), (.47, .1), (0, .1)], st, n=26)
    lathe([(.44, .11), (.44, .5), (.4, .78), (.29, .98), (.14, 1.08), (.07, 1.1)], "glass", n=22, angle=80)
    T((0, 0, .125), .44, .014, "vsteel:bare", n=22, k=4)
    lathe([(.07, 1.09), (.05, 1.13), (.09, 1.17), (.13, 1.25), (.12, 1.33), (.06, 1.39), (0, 1.4)], st, n=14, angle=80)
    bm = kit._box((.44, .44, .4))
    bevel(bm, .035, 1)
    cuts = []
    for p, r in (((-.08, -.24, .02), .07), ((.12, -.23, -.1), .06), ((.1, -.23, .12), .035), ((-.16, -.23, -.12), .035), ((.24, .02, .04), .075), ((.23, -.14, -.12), .04), ((-.24, 0, -.03), .07), ((-.06, .05, .22), .06), ((.13, -.12, .21), .035), ((0, .24, 0), .08)):
        c = bmesh.new()
        bmesh.ops.create_icosphere(c, subdivisions=2, radius=r)
        bmesh.ops.translate(c, vec=p, verts=c.verts)
        cuts.append((c, 1))
    with at((0, 0, .3), (0, 0, 14)):
        emit(carve(bm, cuts), ["vyellow:food", "vcheese:food"], 40)
    C((0, 0, .7), .016, .5, "vtan:wood", b=0, n=6)
    sheet([[(.012, 0, .93), (.012, 0, .76)], [(.12, -.03, .905), (.12, -.03, .785)], [(.27, .01, .85), (.27, .01, .84)]], "vred:cloth", .014)


def token():
    g, gd = "vgold:gilt", "vgoldD:gilt"
    n, cz = 40, .62
    rim = [((.6 if i % 2 else .625)*cos(2*pi*i/(2*n)), (.6 if i % 2 else .625)*sin(2*pi*i/(2*n))) for i in range(2*n)]
    F([(x, z+cz) for x, z in rim], .22, "vgoldD:satin", (0, .11, 0), 0)
    for s in (0, 180):
        with at(rot=(0, 0, s)):
            with at((0, -.11, cz), UP):
                lathe([(.61, -.012), (.6, .02), (.52, .02), (.5, .0)], g, n=32)
                flat(disc(.51, 24), g, lambda x, y: .003)
            c = lambda a, b_, r=.024: F(limb((a[0], a[1]+cz), (b_[0], b_[1]+cz), r, r, 2), .05, g, (0, -.1, 0), .008)
            c((-.36, .27), (-.25, .26), .03), c((-.25, .26), (-.13, -.14), .03), c((-.13, -.14), (.24, -.12)), c((.24, -.12), (.33, .2)), c((.33, .2), (-.22, .17))
            c((-.18, .03), (.28, .05), .016), c((-.02, .17), (.0, -.13), .016), c((.15, .18), (.13, -.13), .016)
            c((-.13, -.14), (-.17, -.23)), c((-.17, -.23), (.24, -.22))
            for x in (-.12, .2):
                F([(p+x, q-.32+cz) for p, q in disc(.05, 10)], .055, g, (0, -.1, 0), .01)
    T((0, 0, 1.28), .1, .045, g, UP, 14, 6)
    chain([(.09, 0, 1.3), (.19, -.01, 1.29), (.29, -.02, 1.24), (.37, -.03, 1.16)], .05, "vgoldD:gilt", .02, 8, 4)
    with at((.45, -.03, 1.08), (90, 40, 0)):
        T((0, 0, 0), .055, .021, "vgoldD:gilt", n=8, k=4, arc=230, start=70)


if __name__ == "__main__":
    models({"SupermarketRoll": melon, "SupermarketLoud": bell, "SupermarketGlow": soup, "SupermarketHeavy": ham, "SupermarketFragile": sample, "SupermarketTreasure": token})
