"""The six finds of the farm, after assets/previews/Concept_Items_Farm.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def egg():
    prof = [(0, .1)]+[(.46*sin(rad(a)), .1+.5*(1-cos(rad(a)))+(.17*(-cos(rad(a))) if a > 90 else 0)) for a in range(15, 180, 15)]+[(0, 1.27)]
    lathe(prof, "vivory:ceramic", n=22, angle=80)
    zs, rs = [p[1] for p in prof], [p[0] for p in prof]
    rf = lambda z: float(np.interp(z, zs, rs))
    rnd.seed(12)
    for i in range(48):
        a, z, r = u(0, 360), u(.45, 1.2), u(.013, .034)
        d = 57/max(.1, rf(z))
        wrap([(a+r*d*cos(rad(t)), z+r*sin(rad(t))) for t in range(0, 360, 60)], rf, "vterra:ceramic", .005, rings=1)
    ms = ["vwhite:paper", "vwhite:paper", "vpink3:paper", "vmanila:paper", "vice:paper"]
    lathe([(0, 0), (.36, 0), (.48, .08), (.5, .2), (.42, .26), (.3, .2), (0, .14)], "vmanila:paper", n=14, angle=20)
    for i in range(20):                                                              # a nest of forms, in triplicate
        a = i*360/20*1.0+(7 if i % 2 else 0)
        with at((.45*cos(rad(a)), .45*sin(rad(a)), .16+.06*(i % 2)), (u(-12, 12), 0, a+90)), at(rot=((34 if i % 2 else 50)+u(-8, 8), u(-16, 16), 0)):
            w, h, m = u(.15, .22), u(.34, .48), ms[i % 5]
            sheet([[(-w, 0, -.12), (0, -.03, -.13), (w, 0, -.12)], [(-w*1.05, -.02, h*.4), (0, -.045, h*.42), (w, -.01, h*.4)], [(-w*.95, .02, h*u(.8, 1)), (0, 0, h), (w*.9, .03, h*u(.7, 1))]], m, .014, 20)
            if i % 5 < 2:
                for k in range(3):
                    B((0, -.047, h*.12+.055*k), (w*1.3, .008, .012), "vblue", 0)
    with at((.5, -.52, 0), (0, 0, 14)):
        B((0, 0, .02), (.34, .24, .04), "vcrimson:rubber", .006), B((0, 0, .085), (.36, .26, .1), "vcone:wood", .02)
        lathe([(.06, .13), (.05, .2), (.06, .28), (.1, .34), (.115, .4), (.09, .46), (0, .48)], "vcone:gloss", n=12)


def triangle():
    st, z0, r = "vsteelD:bare", .12, .05
    W(soft([(-.12, 0, z0), (.6, 0, z0), (0, 0, 1.12), (-.6, 0, z0), (-.42, 0, z0)], .1, 4), r, st, 9)
    for s, q in ((-1, 1), (1, -1)):                                                  # a goat was here
        x = -.27+s*.15
        lathe([(.05, 0), (.045, .035), (.02, .05), (0, .02)], "vsteel:bare", (x, 0, z0), (0, -s*90, 0), n=9)
        ico((x-s*.02, -.0, z0+.03), (.035, .04, .025), "vsteel:bare", 1, .3, flat=True)
    W([(-.4, .012, z0-.022), (-.14, .012, z0-.022)], .024, st, 6)
    W(curve([(0, -.06, 1.02), (-.03, -.07, 1.16), (-.1, 0, 1.33), (-.06, 0, 1.52), (0, 0, 1.56), (.06, 0, 1.52), (.1, 0, 1.33), (.03, .07, 1.16), (0, .06, 1.02)], 2), .026, "vtan:cloth", 6)
    for z in (1.13, 1.18, 1.23):
        T((0, 0, z), .06, .026, "vtan:cloth", (8, 4, 0), 10, 5)
    W([(.36, -.06, .92), (.68, -.2, .09)], .032, st, 8), ball((.36, -.06, .92), .034, st, n=8), ball((.68, -.2, .085), .085, "vsteel:bare", n=12)


def pumpkin():
    prof = [(.0, .05), (.3, .0), (.55, .06), (.74, .24), (.8, .5), (.74, .78), (.55, .98), (.3, 1.04), (.12, .98), (0, .95)]
    spun(prof, "vpump:gloss", lambda a, i, r, z: (r*(1-.13*abs(cos(rad(a*5)))**5), z-(.03*abs(cos(rad(a*5)))**5 if i > 5 else 0)), 60, angle=80)
    for a, z, w in ((-50, .62, 7), (-44, .5, 4), (30, .2, 6)):
        rf = lambda q: float(np.interp(q, [p[1] for p in prof[1:8]], [p[0] for p in prof[1:8]]))
        wrap([(a+w*cos(rad(t))*(1+.3*sin(t)), z+.05*sin(rad(t))) for t in range(0, 360, 51)], rf, "vtan:wood", .004, rings=1)
    t = curve([(0, 0, .93), (.02, 0, 1.1), (-.03, 0, 1.24), (-.16, 0, 1.33), (-.29, 0, 1.29), (-.31, 0, 1.18), (-.24, 0, 1.14)], 3)
    W(t, [max(.022, .15-.0085*i) for i in range(len(t))], "vfelt:wood", section=[(cos(rad(60*i+30*k))*(1 if k else .72), sin(rad(60*i+30*k))*(1 if k else .72)) for i in range(6) for k in (0, 1)], angle=30)
    for i in range(6):
        W([(0, 0, .97), (.12*cos(i*1.05), .12*sin(i*1.05), .99), (.24*cos(i*1.05), .24*sin(i*1.05), 1.0)], [.05, .04, .012], "vfelt:wood", 5)
    with onto((0, 0, .5), (.8, .8, .62), 32, 14), at(rot=(-4, 0, -4)):
        rosette(.23, "vred", 14, .95)


def haybale():
    X, Y, H = 1.12, .74, 1.5
    f = S.rough(S.block((0, 0, H/2), (2*X-.06, 2*Y-.06, H-.04), .1), .03, .18)
    nip = lambda p: f(p)+.05*np.exp(-((np.abs(p[:, 0])-.62)/.05)**2)
    S.sculpt(S.both(nip, lambda p: .01-p[:, 2], .01), (-1.25, -.9, 0), (1.25, .9, 1.65), "vhay:hay", 760, 90)
    rnd.seed(5)
    for i in range(170):                                                             # loose straw
        side = i % 5
        a, b_ = u(-1, 1), u(-1, 1)
        if side < 2:
            c, r = (a*(X-.05), -(Y-.02), .1+(H-.2)*(b_+1)/2), (0, u(-60, 60)+90*(i % 2), 0)
        elif side == 2:
            c, r = (a*(X-.05), b_*(Y-.05), H-.03), (90, 0, u(0, 180))
        else:
            s = 1 if side == 3 else -1
            c, r = (s*(X-.03), a*(Y-.05), .1+(H-.2)*(b_+1)/2), (0, u(-60, 60), 90)
        if c[1] < -.6 and .45 < c[2] < 1.05:
            continue
        with at(c, r):
            l = u(.1, .2)
            loft([[(-.018, 0, -l), (.018, -.02, -l), (0, .02, -l)], [(-.018, -.03, l), (.018, -.05, l), (0, -.02, l)]], ("vhay:straw", "vyellow:straw", "vtan:straw")[i % 3], 10)
    for x in (-.62, .62):
        W([(x, -Y-.0, .03), (x, -Y+.0, H-.06), (x, -Y+.1, H), (x, Y-.1, H), (x, Y, H-.06), (x, Y, .03)], .035, "vcream:cloth", 6)
    l, g = "vdark:leather", GOLD
    zc = .75
    flat_ = [(-.12, -1), (.12, -1), (.12, 1), (-.12, 1)]
    W([(-.4, -Y-.08, zc), (-X+.02, -Y-.05, zc), (-X-.05, -Y+.03, zc), (-X-.05, Y-.03, zc), (-X+.02, Y+.05, zc), (X-.02, Y+.05, zc), (X+.05, Y-.03, zc), (X+.05, -Y+.03, zc), (X-.02, -Y-.05, zc), (.4, -Y-.08, zc)], .19, l, section=flat_, angle=40)
    oc = lambda x, z: [(-x, zc-z*.45), (-x*.62, zc-z), (x*.62, zc-z), (x, zc-z*.45), (x, zc+z*.45), (x*.62, zc+z), (-x*.62, zc+z), (-x, zc+z*.45)]
    F(oc(.56, .44), .05, l, (0, -Y-.05, 0), .012), F(oc(.5, .38), .05, g, (0, -Y-.09, 0), .012), F(oc(.41, .3), .015, "vgoldD:gilt", (0, -Y-.135, 0), 0)
    y = -Y-.148
    for s in (-1, 1):
        for k in range(6):
            a = rad(-60+24*k)
            x, z = s*.33*cos(a), zc+.25*sin(a)
            t = a+pi/2
            for d in (-.6, .6):
                F([(x+s*q*cos(t+d)-0*s, z+q*sin(t+d)+w) for q, w in ((0, 0), (.04, .018), (.085, 0), (.04, -.018))][::s], .014, g, (0, y, 0), 0)
        F([(s*.75+p, zc+q) for p, q in rect(.26, .26)], .05, g, (0, -Y-.075, 0), .015), F([(s*.75+p, zc+q) for p, q in star(5, .09, .04)], .02, "vyellow:gilt", (0, -Y-.12, 0), 0)
    F([(-.16, zc-.09), (0, zc-.15), (.16, zc-.09), (0, zc-.02)], .02, g, (0, y, 0), 0)                   # the ring
    for x, h in ((-.16, 0), (0, -.06), (.16, 0)):
        F([(x-.012, zc-.09+h), (x+.012, zc-.09+h), (x+.012, zc+.13+h), (x-.012, zc+.13+h)], .025, g, (0, y, 0), 0)
    for d in (.0, .06, .12):
        strokes([(-.16, zc-.01+d), (0, zc-.07+d), (.16, zc-.01+d)], .008, g, .02, y=y)


def turnip():
    t = "vterra:oldpaint"
    lathe([(0, 0), (.32, 0), (.34, .03), (.44, .48), (.48, .48), (.5, .5), (.5, .62), (.47, .64), (.42, .62), (.41, .54), (0, .54)], [t]*9+["vdark:soil"], n=24)
    for i in range(12):
        a = i*30
        ico((.37*cos(rad(a)), .37*sin(rad(a)), .55), (.07, .07, .05), "vdark:soil", 1, .35, 2, flat=True, seed=i)
    prof = [(.16, .5), (.3, .58), (.39, .7), (.42, .82), (.38, .95), (.27, 1.05), (.12, 1.09), (0, 1.09)]
    lathe(prof, ["vivory:satin", "vivory:satin", "vpink4:satin", "vviolet2:satin", "vviolet2:satin", "vviolet2:satin", "vviolet2:satin"], n=24, angle=80)
    rf = lambda z: float(np.interp(z, [p[1] for p in prof[:7]], [p[0] for p in prof[:7]]))
    pt = lambda a, z, l=.004: ((rf(z)+l)*sin(rad(a)), -(rf(z)+l)*cos(rad(a)), z)
    for s in (-1, 1):                                                                # sound asleep
        W([pt(s*(22+10*cos(rad(b_))), .86-.035*sin(rad(b_))) for b_ in range(0, 181, 36)], .013, "vwine:satin", 4)
    W([pt(a, .755+.0006*a*a*.1) for a in (-7, 0, 7)], .011, "vwine:satin", 4)
    for i, (a, l, h, b_) in enumerate(((200, .5, .22, .16), (330, .5, .24, .2), (80, .42, .42, .02), (265, .32, .36, .02), (140, .36, .32, .08))):
        c, s = cos(rad(a)), sin(rad(a))
        stem = curve([(.03*c, .03*s, 1.06), (.09*c, .09*s, 1.06+h*.55), (l*.45*c, l*.45*s, 1.06+h)], 2)
        W(stem, .028, "g_violet", 5)
        rows = []
        for k in range(6):
            t_ = k/5
            q = (.05, .13, .17, .165, .12, .03)[k]*(1+.12*(-1)**k)
            x, z = l*(.38+.75*t_), 1.06+h*(.92+.5*t_-.9*t_*t_)-b_*t_*t_
            rows.append([(x*c-s*e*q, x*s+c*e*q, z+.05*abs(e)*(1 if k % 2 else .5)) for e in (-1, -.5, 0, .5, 1)])
        sheet(rows, "g_violet", .014, 40)
        W([(rows[k][2][0], rows[k][2][1], rows[k][2][2]+.008) for k in range(6)], [.014, .013, .012, .01, .008, .005], "vviolet2:gloss", 3)


def buttercow():
    st = "vsteelD:bare"
    spun([(0, .0), (.42, 0), (.5, .03), (.7, .07), (.74, .09), (.72, .115), (.55, .075), (0, .06)], st, lambda a, i, r, z: (r, z), 32)
    for i in range(28):
        a = rad(360*i/28)
        ico((.725*cos(a), .725*sin(a), .108), .02, "vsteel:bare", 1)
    b_ = "vbutter:food"
    with at((-.05, .1, .06)):
        body = S.join(S.block((.18, 0, .28), (.78, .46, .5), .17), S.ball((-.2, 0, .3), (.28, .24, .27)), k=.08)
        head = S.join(S.ball((-.42, -.06, .56), (.2, .19, .2)), S.ball((-.55, -.15, .47), (.16, .2, .135), (0, 0, 40)), S.ball((-.34, .15, .64), (.07, .12, .05), (30, 0, 0)), S.ball((-.24, -.2, .64), (.12, .06, .05), (0, -10, -30)), S.path([(-.42, .05, .72), (-.45, .08, .83)], [.04, .02]), S.path([(-.32, -.08, .73), (-.31, -.1, .84)], [.04, .02]), k=.04)
        legs = [S.path([(-.2, s*.2, .14), (-.44, s*.22, .07)], [.09, .075], .04) for s in (-1, 1)]+[S.path([(.3, -.24, .16), (.1, -.28, .08), (.34, -.3, .06)], [.13, .08, .06], .05), S.path([(.5, -.2, .1), (.3, -.36, .05), (.12, -.36, .05)], [.03, .03, .045], .03)]
        spots = [S.ball((.1, -.02, .55), (.14, .13, .045)), S.ball((.36, -.23, .36), (.1, .03, .1)), S.ball((.02, -.24, .4), (.08, .03, .07)), S.ball((.38, .1, .55), (.09, .1, .04))]
        f = S.join(S.join(body, head, k=.07), *legs, k=.03)
        f = S.join(f, *spots, k=.012)
        f = S.both(S.cut(f, *[S.ball((-.7+.11*k, -.2-.13*k, (.5)), .03) for k in (0, 1)], k=.01), lambda p: p[:, 0]-.5, .012)
        S.sculpt(S.both(f, lambda p: .005-p[:, 2], .01), (-.8, -.5, 0), (.6, .4, .95), b_, 1500, 130)
        W([(-.6, -.07, .585), (-.585, -.11, .61), (-.555, -.15, .59)], .011, "vamberD", 4), W([(-.45, -.235, .59), (-.41, -.25, .615), (-.365, -.25, .595)], .011, "vamberD", 4)
        R((.62, -.12, .0), (.1, .3, .0+.36), b_, .03, .012, (0, 78, 20), seg=2)
    with at((-.02, -.6, .33), (66, 0, 0)):
        rosette(.19, "vblue", 14, .85)


if __name__ == "__main__":
    models({"FarmFragile": egg, "FarmLoud": triangle, "FarmRoll": pumpkin, "FarmHeavy": haybale, "FarmGlow": turnip, "FarmTreasure": buttercow})
