"""The six finds of the cavern, after assets/previews/Concept_Items_Cavern.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def gem(c, r, h, rot, ms, n=6, tip=.24, wide=1.14):
    """A crystal whose sides are three shades of one colour."""
    with at(c, rot):
        a = [(r*cos(rad(360*i/n)), r*sin(rad(360*i/n)), 0) for i in range(n)]
        b_ = [(x*wide, y*wide, h*(1-tip)*(1+.03*sin(i*2.1))) for i, (x, y, _) in enumerate(a)]
        bm = bmesh.new()
        va, vb, top = [bm.verts.new(p) for p in a], [bm.verts.new(p) for p in b_], bm.verts.new((.06*r, 0, h))
        for i in range(n):
            j = (i+1) % n
            bm.faces.new((va[i], va[j], vb[j], vb[i])).material_index = i % 3
            bm.faces.new((vb[i], vb[j], top)).material_index = (i+1) % 3
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, ms, 1)


VIOLET = ["vviolet:gloss", "vamethyst:gloss", "vamethystL:gloss"]


def pebble():
    c, r = (0, 0, .53), (.62, .58, .55)
    f = S.join(S.ball(c, r), S.ball((.12, 0, .48), (.5, .5, .46)), k=.1)
    wave = lambda p: p[:, 2]-.12*np.sin(p[:, 0]*3.2+.6)-.1*p[:, 0]
    bands = [lambda p, z=z, w=w: np.abs(wave(p)-z)-w for z, w in ((.34, .052), (.68, .075))]
    S.sculpt(S.both(f, lambda p: .012-p[:, 2], .02), (-.7, -.7, 0), (.7, .7, 1.15), "vpebble:gloss", 1350, 120, lines=bands, tone=lambda p: "vivory:gloss" if min(b(p[None].astype("f"))[0] for b in bands) < 0 else None)
    p = S.touch(f, (.25, -3, .74), (0, 1, 0), 6)
    with at((p[0], p[1]-.0, p[2]), (62, 0, 22)):
        rosette(.21, "vred", 14, .95)
        P(star(5, .085, .04), .03, GOLD, (0, 0, .105), b=0)


def whistle():
    y_, o, w = "vyellow:gloss", "vclay:gloss", "vbrown:wood"
    with at(rot=(0, 0, 90)):                                                         # the beak points at whoever looks
        B((0, 0, .05), (.86, .52, .1), w, .02)
        for x in (-.2, .2):
            P([(-.1, 0), (.1, 0), (.07, .13), (-.07, .13)], .34, w, (x, .17, .1), (90, 0, 0), b=.012)
            for s in (-1, 1):
                ball((x, s*.18, .16), .025, GOLDD, n=6)
        W([(-.36, 0, .3), (.36, 0, .3)], .085, "vcone:wood", 10)
        for x in (-.365, .365):
            C((x, 0, .3), .06, .012, "vtan:wood", (0, 90, 0), 0, 10)
        f = S.join(S.ball((0, 0, .64), (.33, .27, .26)), S.ball((-.13, 0, .89), (.2, .19, .19)), k=.1)
        f = S.join(f, S.path([(.2, 0, .68), (.36, 0, .8), (.5, 0, .9)], [.13, .09, .075], .06), k=.06)
        S.sculpt(f, (-.45, -.35, .3), (.62, .35, 1.15), y_, 900, 90)
        with at((-.29, 0, .88), (0, 6, 0)):                                          # blow here
            for s in (-1, 1):
                B((-.15, s*.075, 0), (.34, .03, .13), o, .006)
            B((-.15, 0, -.055), (.34, .15, .03), o, .006), B((-.07, 0, .055), (.18, .15, .03), o, .006), B((-.29, 0, .055), (.06, .15, .03), o, .006)
            B((-.02, 0, 0), (.04, .13, .1), "vink", 0)
        for s in (-1, 1):
            q = S.touch(f, (-.19, s*3, .94), (0, -s, 0), 6)
            ball((q[0], q[1]-s*.012, q[2]), .042, "vink:gloss", n=10), ball((q[0]-.012, q[1]+s*.024, q[2]+.016), .012, "vwhite:gloss", n=5)
            for i, (l, z) in enumerate(((.34, .7), (.3, .62), (.22, .54))):          # wing
                a, b2 = S.touch(f, (-.08, s*3, z), (0, -s, 0), 6), S.touch(f, (.06, s*3, z+.0), (0, -s, 0), 6)
                W([a, (b2[0], b2[1]+s*.03, b2[2]), (-.08+l, b2[1]+s*.035, z+.07)], [.05, .06, .025], "vhoney:gloss", 6)
            for k in (-1, 0, 1):
                W([(-.02+k*.04, s*.1, .4), (-.03+k*.05, s*.1, .385), (-.05+k*.055, s*.13, .32)], .024, o, 5)
        T((.52, 0, .98), .09, .022, GOLDD, (90, 0, 0), 14, 5)
        W(curve([(.6, 0, .96), (.625, .0, .84), (.6, .01, .74), (.62, 0, .64)], 3), .025, "vcrimson:cloth", 5)
        ball((.61, 0, .68), .045, "vcrimson:cloth", n=7), lathe([(.045, .52), (.03, .6), (.02, .66)], "vcrimson:cloth", (.62, 0, 0), n=7)


def glowcap():
    S.sculpt(S.rough(S.boulder((0, 0, .1), (1.16, 1.06, .22), 9, .04, .6), .01, .2), (-.65, -.6, 0), (.65, .6, .3), "vrock:crag", 170, 60)
    cap, sp_ = "vmint:gloss", "vmintL:gloss"
    def shroom(c, s, tilt, n, spots):
        with at(c, tilt, s):
            spun([(.23, 0), (.2, .1), (.155, .42), (.16, .72)], "vcream:ceramic", lambda a, i, r, z: (r*(1+.05*sin(rad(a*3))), z), max(8, n//2), angle=80)
            prof = [(.6, .66), (.635, .7), (.61, .8), (.5, .96), (.34, 1.11), (.16, 1.19), (0, 1.21)]
            spun(prof, cap, lambda a, i, r, z: (r*(1+.03*sin(rad(a*3))), z+.02*sin(rad(a*2))*(i < 3)), n, angle=80)

            lathe([(.6, .665), (.42, .725), (.15, .74)], "g_mint", n=n, inside=True)
            if n > 14:
                for i in range(16):
                    a = rad(360*i/16)
                    W([(.17*cos(a), .17*sin(a), .725), (.42*cos(a), .42*sin(a), .71), (.58*cos(a), .58*sin(a), .665)], [.012, .012, .006], "vjade:gloss", 3)
            rf = lambda z: float(np.interp(z, [p[1] for p in prof[1:]], [p[0] for p in prof[1:]]))
            for a, z, r in spots:
                d = 57/max(.2, rf(z))
                wrap([(a+r*d*cos(rad(t)), z+r*.72*sin(rad(t))) for t in range(0, 360, 36)], rf, sp_, .02, rings=2 if r > .07 else 1)
    shroom((0, .02, .12), 1.08, (-13, 4, 0), 24, ((-36, .9, .1), (14, .98, .085), (52, .84, .08), (-78, .8, .07), (-4, .8, .05), (100, .92, .1), (150, .86, .09), (-140, .95, .1), (-170, .8, .05), (-12, 1.1, .06)))
    shroom((-.38, -.28, .17), .38, (-10, -10, 0), 14, ((-30, .92, .12), (30, .85, .1), (100, .9, .1), (-120, .9, .1)))
    shroom((.38, -.3, .17), .3, (-10, 8, 0), 12, ((-20, .9, .13), (45, .86, .1), (160, .9, .1)))
    for x, y, r in ((-.5, -.36, .1), (.16, -.5, .08), (.52, -.12, .07)):
        ico((x, y, r*.6), (r, r, r*.8), "vrockD:crag", 1, .3, 2, flat=True, seed=int(r*99))
    for x, y in ((-.22, -.4), (.5, .12), (-.5, .1), (.1, .46)):
        ico((x, y, .2), (.13, .1, .04), "vmoss:moss", 1, .3, 2, seed=int(x*30))


def lunch():
    f = S.rough(S.boulder((0, 0, .58), (2.3, 1.8, 1.16), 13, .06, .75), .02, .3)
    S.sculpt(S.both(f, lambda p: .01-p[:, 2], .02), (-1.25, -1.0, 0), (1.25, 1.0, 1.35), "vrockD:crag", 620, 90)
    top = lambda x, y: (S.touch(f, (x, y, 3), (0, 0, -1), 6) or (x, y, 1.1))[2]
    for x, y, r in ((-1.0, -.72, .2), (-.72, -.86, .13), (.98, -.66, .12), (.85, .72, .16), (-.9, .7, .13)):
        ico((x, y, r*.6), (r, r, r*.85), "vrock:crag" if r < .15 else "vrockD:crag", 1, .3, 2, flat=True, seed=int(r*99))
    r_ = "vcrimson:chipped"
    z = min(top(-.5, .1), top(-.75, .3), top(-.2, .0))-.02
    with at((-.5, .12, z), (0, 0, 12)):
        B((0, 0, .17), (.78, .5, .34), r_, .03)
        W([(-.39, 0, .36), (.39, 0, .36)], 1, r_, section=[(.25*cos(rad(t)), .2*sin(rad(t))) for t in range(0, 360, 30)], angle=50)
        B((0, 0, .355), (.81, .53, .035), "vred:chipped", .008)
        B((0, -.27, .33), (.13, .04, .17), STEEL, .01), B((0, -.295, .35), (.07, .03, .08), DARK, .006)
        for x in (-.16, .16):
            C((x, 0, .57), .035, .08, STEEL, n=8)
        W(soft([(-.17, 0, .57), (-.13, 0, .7), (.13, 0, .7), (.17, 0, .57)], .05, 2), .035, "vbrown:leather", 6)
    z = min(top(.42, -.05), top(.7, -.1), top(.3, .1))
    with at((.46, -.02, z), (4, 5, 24), 1.05):                                       # its owner is only at lunch
        spun([(.4, .0), (.42, .03), (.36, .06), (.345, .16), (.29, .3), (.17, .39), (0, .42)], "vyellow:chipped", lambda a, i, r, q: (r*(1+(.28*max(0, cos(rad(a+90)))**3 if i < 2 else 0)), q), 24, angle=60)
        W([(0, y, q) for y, q in ((-.345, .16), (-.28, .34), (-.15, .43), (0, .46), (.15, .43), (.28, .34), (.345, .16))], .045, "vyellow:chipped", section=[(-1.1, -.6), (1.1, -.6), (.8, .5), (-.8, .5)], angle=30)
        lathe([(.36, .09), (.37, .11), (.365, .17), (.35, .18)], "vbrown:leather", n=20)
        with at((0, -.36, .19), (80, 0, 0)):
            lathe([(.0, 0), (.12, 0), (.14, .03), (.145, .14), (.12, .15), (.11, .12)], DARK, n=14), lathe([(.112, .125), (.06, .15), (0, .16)], "g_warm", n=14)
    z = top(-.32, -.5)
    with at((-.3, -.5, z+.01), (6, 0, -14)):
        slice_ = [(-.17, -.13), (.05, -.13), (.09, -.07), (.05, -.02), (.12, .03), (.1, .09), (.17, .13), (-.15, .14), (-.19, .06), (-.18, -.05)]
        for q, h, m, s in ((0, .06, "vskin:food", 1), (.06, .025, "vlime:leaf", 1.08), (.085, .03, "vred:gloss", .96), (.115, .02, "vcheese:gloss", 1.04), (.135, .06, "vskin:food", 1)):
            P([(x*s, y*s) for x, y in slice_], h, m, (0, 0, q), b=0)
        W([(x, y, .165) for x, y in slice_[7:]+slice_[:2]], .034, "vtea:food", 5)
    for x, y in ((-.02, -.6), (.06, -.52), (.0, -.42)):
        ico((x, y, top(x, y)+.015), .028, "vskin:food", 1, .2, 2, seed=int(x*50)+3)
    p = (.32, min(S.touch(f, (.32+x, -3, .55+z), (0, 1, 0), 6)[1] for x in (-.2, 0, .2) for z in (-.25, 0, .25)), .55)                                     # and lucky, so they say
    with at((p[0], p[1]-.02, p[2]), (2, 0, 6)):
        q = [(.2*cos(rad(a)), 0, .22*sin(rad(a))-.05) for a in range(-200, 21, 20)]
        q = [(-.15, 0, .27)]+q+[(.15, 0, .27)]
        W(q, .062, "vsteelD:rust", section=[(-.55, -1), (.55, -1), (.55, 1), (-.55, 1)], angle=30)
        for x, _, z in (q[0], q[3], q[5], q[8], q[10], q[-1]):
            C((x, -.036, z), .02, .012, GOLDD if z > .2 else "vink", (90, 0, 0), 0, 6)


def singer():
    S.sculpt(S.rough(S.join(S.boulder((0, 0, .1), (.98, .9, .22), 9, .04, .6), S.ball((0, 0, .15), (.36, .34, .2)), k=.06), .012, .2), (-.6, -.55, 0), (.6, .55, .45), "vrockD:crag", 220, 70)
    for x, y, r in ((-.2, -.4, .15), (.12, -.44, .13), (.4, -.26, .13), (-.44, -.16, .12), (.36, .3, .14), (-.3, .36, .14), (.05, .46, .1)):
        ico((x, y, r*.75), (r, r*.9, r), "vrock:crag" if r < .13 else "vrockD:crag", 1, .3, 2, flat=True, seed=int(r*99+x*10))
    n, r, h = 6, .285, 1.72
    with at((0, .06, .14), (0, 3, 0)):
        gem((0, 0, 0), r, h, (0, 0, 0), VIOLET[1:]+VIOLET[:1], wide=1.16)
        y0, y1 = -r*cos(rad(30)), -r*1.16*cos(rad(30))
        with at((0, y0, 0), (degrees(math.atan2(y0-y1, h*.76)), 0, 0)):               # the face lies on the front side
            k = "vink:gloss"
            for s in (-1, 1):
                W([(s*.08+.045*cos(rad(t)), -.008, 1.12+.035*sin(rad(t))) for t in range(0, 181, 45)], [.009, .015, .017, .015, .009], k, 4)
            F([(-.085, 1.03), (-.075, .95), (-.03, .885), (.03, .885), (.075, .95), (.085, 1.03), (0, 1.015)], .012, "vwinedark:gloss", (0, 0, 0), 0)
            F([(-.045, .915), (-.025, .892), (.025, .892), (.045, .915), (0, .945)], .012, "vpink2:gloss", (0, -.008, 0), 0)
        for i in (4, 5):                                                             # light runs up its edges
            a = rad(60*i)
            W([(r*1.01*cos(a), r*1.01*sin(a), .1), (r*1.17*cos(a), r*1.17*sin(a), h*.75)], [.02, .006], "g_violet", 4)
    for c, r, h, t in (((-.24, -.02, .12), .13, .86, (0, -20, 12)), ((.26, 0, .12), .125, 1.0, (0, 22, 20)), ((.2, -.22, .12), .115, .6, (10, 14, 0)), ((-.12, -.25, .12), .07, .38, (14, -6, 10)), ((.12, .28, .1), .13, .8, (-16, 6, 0)), ((-.2, .24, .1), .11, .62, (-16, -16, 10))):
        gem(c, r, h, t, VIOLET[1:]+VIOLET[:1])
    for c, r, h, t in (((.02, -.27, .16), .045, .22, (10, 0, 0)), ((-.3, -.18, .14), .045, .28, (10, -24, 0)), ((.34, -.12, .14), .04, .25, (6, 30, 0))):
        with at(c, t):
            lathe([(r, 0), (r*1.1, h*.7), (0, h)], "g_violet", n=5, angle=20)


def geode():
    c = np.array((0, 0, .56), "f")
    ball_ = S.rough(S.ball(tuple(c), (.7, .68, .57)), .035, .2)
    def crack(p):
        a = np.degrees(np.arctan2(p[:, 0], -p[:, 1]))
        zig = np.interp(a, [-180, -100, -72, -52, -34, -14, 4, 22, 42, 62, 100, 180], [.5, .52, .56, .48, .57, .5, .64, .58, .72, .64, .68, .68])
        half = np.interp(np.abs(a), [0, 70, 105, 125], [.085, .06, .012, -.05])
        return np.maximum(np.abs(p[:, 2]-zig)-half, .56-np.hypot(p[:, 0], p[:, 1]))
    f = S.cut(ball_, crack, k=.004)
    S.sculpt(S.both(f, lambda p: .012-p[:, 2], .02), (-.8, -.8, 0), (.8, .8, 1.25), "vrockD:crag", 1150, 120, flat=0, tone=lambda p: "vamethyst:gloss" if crack(p[None].astype("f"))[0] < .012 and np.hypot(p[0], p[1]) < .6 else None)
    for i in range(15):                                                              # nobody has ever looked inside
        a = -98+14*i
        z = float(np.interp(a, [-100, -72, -52, -34, -14, 4, 22, 42, 62, 100], [.52, .56, .48, .57, .5, .64, .58, .72, .64, .68]))
        with at((.54*sin(rad(a)), -.53*cos(rad(a)), z), (68+10*sin(i*2), 0, a)):
            r = .06+.014*sin(i*1.7)
            if i % 4 == 2:
                lathe([(r*.8, 0), (r*.8, .09), (0, .16)], "g_violet", n=5, angle=20)
            else:
                gem((0, 0, 0), r, .13+.02*sin(i*2.3), (0, 0, i*25), VIOLET[1:]+VIOLET[2:], 5, .5)
    g = "vgold:gilt"
    def band(az):                                                                    # ribbon all the way round
        out = lambda az, el: Vector((sin(rad(az))*cos(rad(el)), -cos(rad(az))*cos(rad(el)), sin(rad(el))))
        far = lambda az, el: (Vector(S.touch(ball_, tuple(Vector(c)+out(az, el)*3), tuple(-out(az, el)), 6) or c)-Vector(c)).length
        q = [tuple(Vector(c)+out(az, t)*(max(far(az+i, t+j) for i in (-7, 0, 7) for j in (-9, 0, 9))+.012)) for t in range(0, 360, 18)]
        q = [(x, y, max(.012, z)) for x, y, z in q]
        W(q, .095, g, section=[(-.15, -1), (.15, -1), (.15, 1), (-.15, 1)], angle=40, closed=True)
    band(-14)
    z = S.touch(ball_, (0, 0, 3), (0, 0, -1), 6)[2]
    with at((0, 0, z), (0, 0, -8)):
        for s in (-1, 1):
            q = curve([(0, 0, .05), (s*.18, 0, .2), (s*.38, 0, .27), (s*.47, 0, .18), (s*.38, 0, .06), (s*.18, 0, .02), (0, 0, .04)], 3)
            w = [.05+.05*sin(pi*i/(len(q)-1)) for i in range(len(q))]
            sheet([[(x, -k, z_), (x, 0, z_), (x, k, z_)] for (x, y, z_), k in zip(q, w)][::s], g, .016, 40)
            t = [(s*.04, -.02, .05), (s*.24, -.16, .05), (s*.42, -.3, -.06), (s*.56, -.4, -.2)]
            t = curve(t, 2)
            sheet([[(x+s*.05, y+.07, z_), (x, y, z_+.004), (x-s*.05, y-.07, z_)] for x, y, z_ in t][::-s], g, .016, 40)
        ball((0, -.01, .07), (.085, .09, .075), "vgoldD:gilt", n=9)


if __name__ == "__main__":
    models({"CavernRoll": pebble, "CavernLoud": whistle, "CavernGlow": glowcap, "CavernHeavy": lunch, "CavernFragile": singer, "CavernTreasure": geode})
