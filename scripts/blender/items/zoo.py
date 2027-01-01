"""The six finds of the zoo, after the upper row of assets/previews/Concept_Items_ZooCruise.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def egg_(a, b, n=12, c=(0, 0)):
    return [p[:2] for p in oval(a, b, n, 0, c)]


def schedule():
    paper, cord = "vcream:paper", "vfelt:cloth"
    L, zc = 1.16, .36                                                                # a real spiral, and its end runs out in front
    line = []
    turns, n = 3.1, 40
    for i in range(n+1):
        t = i/n
        a = rad(180-360*turns*(1-t))                                                 # ends at the front, on its way down
        r = .07+.27*t
        line.append((r*cos(a), zc+r*sin(a)*-1))
    slope = [(-.35, .3), (-.44, .225), (-.72, .135), (-1.0, .052), (-1.12, .03), (-1.2, .045), (-1.26, .085)]
    rows = [[(x, y, z) for x in (-L/2, L/2)] for y, z in line+slope[:2]]+[[(x, y, z) for x in (-L/2*w, L/2*w)] for (y, z), w in zip(slope[2:], (.95, .97, .94, .99, .96))]
    sheet(rows, paper, .028, 40)
    for s in (-1, 1):                                                                # its torn edge
        for i in range(4):
            x = s*(.08+.13*i)
            P([(x-.05, 0), (x+.05, 0), (x+.01, -.05)], .02, paper, (0, -1.25, .075), (-35, 0, 0), b=0)
    tilt = degrees(math.atan2(.225-.052, 1.0-.44))
    with at((0, -.72, .135+.019), (tilt, 0, 0)):                                     # the table: who gets what, and is it done
        ink = "vbrown:paper"
        for y in (-.30, -.1, .1, .3):
            B((0, y, 0), (1.0, .014, .006), ink, 0)
        for x in (-.5, .18, .5):
            B((x, 0, 0), (.014, .61, .006), ink, 0)
        for y in (-.2, 0, .2):
            for a, b_ in (((0, .055), (.124, .012)), ((0, -.055), (.124, .012)), ((.055, 0), (.012, .11)), ((-.055, 0), (.012, .11))):
                B((.34+a[0], y+a[1], 0), (b_[0], b_[1], .007), ink, 0)
        moon = [(.15*cos(rad(a)), .15*sin(rad(a))) for a in range(200, 341, 20)]+[(.025+.135*cos(rad(a)), .06+.115*sin(rad(a))) for a in range(330, 209, -20)]
        P([(x-.17, y+.262) for x, y in moon], .012, "vyellow:paper", b=0), ball((-.022, .215, .004), (.02, .02, .008), "vbrown:paper", n=6)
        P([(x-.19, y) for x, y in egg_(.15, .06, 12)], .012, "vsky:paper", b=0), P([(-.06, 0), (.02, .06), (-.005, 0), (.02, -.06)], .012, "vblue:paper", b=0)
        ball((-.28, .018, .01), (.014, .014, .006), "vink", n=6), P([(-.21, .05), (-.13, .05), (-.15, .09)], .012, "vblue:paper", b=0)
        P([(-.33, -.215), (-.09, -.255), (-.075, -.2), (-.09, -.155)], .012, "vorange:paper", b=0)
        for a in (-24, 0, 24):
            with at((-.08, -.2, 0), (0, 0, a)):
                P([(0, -.012), (.07, -.02), (.1, 0), (.07, .02), (0, .012)], .012, "vgreen:paper", b=0)
    for x in (.02, .07):
        T((x, 0, zc), .352, .022, cord, (0, 90, 0), 22, 5)
    with at((.045, 0, zc+.37)):
        ball((0, 0, 0), .045, cord, n=7)
        for s in (-1, 1):
            W(curve([(0, 0, 0), (s*.1, -.05, .1), (s*.22, -.05, .09), (s*.2, -.03, .0), (0, 0, 0)], 3), .02, cord, 5)
            W(curve([(0, 0, 0), (s*.07, -.12, -.01), (s*.12, -.22, -.1)], 2), .02, cord, 5)


def recorder():
    c, cd = "vpetrol:chipped", "vseaT:satin"
    W_, D, H = 1.16, .42, .86
    R((0, D/2, H/2+.03), (W_, H, D), c, .11, .045, UP)
    for x in (-.42, .42):
        for y in (-.1, .1):
            C((x, y, .02), .05, .05, "vink:rubber", b=.01, n=8)
    f = -D/2
    F(rect(.96, .36, 0, .66), .02, "vsteelD:satin", (0, f+.005, 0), .012), F(rect(.9, .3, 0, .66), .012, "vslateD:gloss", (0, f-.012, 0), 0)
    for s in (-1, 1):                                                                # two reels behind the window
        with at((s*.225, f-.022, .66), UP):
            lathe([(.142, 0), (.142, .014), (.0, .016)], "vgrille:satin", n=18, angle=40)
            lathe([(.095, .014), (.095, .02), (.03, .022)], "vcoffee:satin", n=14, angle=40) if s < 0 else lathe([(.07, .014), (.07, .02), (.03, .022)], "vcoffee:satin", n=14, angle=40)
            for i in range(3):
                a = 120*i+(20 if s > 0 else -10)
                with at(rot=(0, 0, a)):
                    P(egg_(.03, .022, 8, c=(.108, 0)), .004, "vink", (0, 0, .015), b=0), B((.06, 0, .022), (.09, .022, .006), "vgrille:satin", 0)
            lathe([(.036, .016), (.036, .034), (.016, .036), (.016, .02), (0, .02)], "vsteelL:gloss", n=10, angle=40)
    for i in range(7):                                                               # the loudspeaker
        R((-.3, f-.002, .36-.042*i), (.36, .022, .012), "vink", .01, .0, UP, 2)
    for i in range(4):
        x = .09+.13*i
        R((x, f, .27), (.118, .13, .07), "vorange:gloss", .02, .015, UP, 2)
        y = f-.068
        if i == 0:
            F([(x-.022, .24), (x+.03, .27), (x-.022, .3)], .005, "vink", (0, y, 0), 0)
        elif i == 1:
            F(rect(.045, .045, x, .27), .005, "vink", (0, y, 0), 0)
        else:
            s = -1 if i == 2 else 1
            for k in (-.014, .014):
                q = [(x+k-.014*s, .245), (x+k+.016*s, .27), (x+k-.014*s, .295)]
                F(q if s > 0 else q[::-1], .005, "vink", (0, y, 0), 0)
    ball((.47, f-.004, .44), (.028, .02, .028), "vred:gloss", n=8)
    with at((-W_/2-.01, 0, .68), (0, -90, 0)):
        lathe([(.07, 0), (.07, .05), (.055, .065), (0, .065)], "vsteelD:satin", n=12, angle=35)
    arc = curve([(-.44, 0, H-.01), (-.45, 0, H+.1), (-.36, 0, H+.17), (0, 0, H+.18), (.36, 0, H+.17), (.45, 0, H+.1), (.44, 0, H-.01)], 3)
    W(arc, .046, c, 7)
    for i, a in enumerate((-54, 54, -36, 36, -18, 18, 0)):                           # the fan of the one who sings on the tape
        l = (.56, .56, .66, .66, .74, .74, .78)[i]
        with at((a/54*.14, .13+.012*i*(1 if i < 6 else -1.5), H-.02), (0, a, 0)):
            pts = []
            for k in range(7):                                                       # a ragged edge
                t = k/6
                w = .15*math.sin(math.pi*min(1, .12+.88*t)**1.7)**.8+.008
                pts.append((w*(1.12 if k % 2 else .86), .08+t*l))
            F([(x, z) for x, z in pts]+[(0, l+.13)]+[(-x, z) for x, z in pts][::-1], .012, "vpeaG:satin", (0, 0, 0), 0)
            z = l-.1
            F(egg_(.1, .125, 10, c=(0, z)), .006, "vlime:satin", (0, -.012, 0), 0), F(egg_(.082, .104, 10, c=(0, z)), .006, "vpeaB:satin", (0, -.018, 0), 0)
            F(egg_(.06, .072, 8, c=(0, z-.01)), .006, "vpeaS:gloss", (0, -.024, 0), 0), F(egg_(.034, .04, 6, c=(0, z-.02)), .006, "vnavy:gloss", (0, -.03, 0), 0)
            W([(0, -.004, 0), (0, -.008, l*.5), (0, -.012, z-.1)], [.014, .01, .006], "vbrownL:satin", 4)


def fireflies():
    st, wire = "vsteelD:bare", "viron:satin"
    lathe([(.42, .03), (.5, .09), (.52, .2), (.52, .84), (.49, .98), (.4, 1.06), (.385, 1.12)], "glass", n=20, angle=80)
    lathe([(0, 0), (.44, 0), (.5, .03), (.51, .08), (.46, .1), (0, .1)], "vsage:gloss", n=18)
    lathe([(0, .1), (.44, .1), (.46, .13), (.3, .165), (0, .175)], "vcoffee:soil", n=14, angle=70)
    lathe([(.4, 1.1), (.425, 1.105), (.425, 1.14), (.405, 1.15), (.425, 1.16), (.425, 1.2), (.405, 1.21), (.425, 1.22), (.425, 1.27), (.4, 1.3), (.35, 1.305), (.33, 1.29), (0, 1.3)], st, n=22, angle=38)
    for k, r in ((1, 0), (5, .12), (8, .25)):
        for i in range(k):
            a = 360/k*i+8*k
            C((r*cos(rad(a)), r*sin(rad(a)), 1.302), .026, .006, "vink", b=0, n=5)
    T((0, 0, 1.075), .415, .018, wire, n=18, k=4)
    for s in (-1, 1):
        T((s*.47, 0, 1.08), .045, .016, wire, UP, 8, 4)
    W(curve([(-.47, 0, 1.04), (-.5, 0, 1.16), (-.44, 0, 1.46), (-.24, 0, 1.68), (0, 0, 1.74), (.24, 0, 1.68), (.44, 0, 1.46), (.5, 0, 1.16), (.47, 0, 1.04)], 2), .019, wire, 5)
    g = np.random.default_rng(3)
    for i in range(16):                                                              # a bit of meadow
        a, q = g.uniform(0, 360), g.uniform(.08, .36)
        x, y, h = q*cos(rad(a)), q*sin(rad(a)), float(g.uniform(.12, .3))
        dx, dy = x*.35+g.uniform(-.05, .05), y*.3
        W([(x, y, .14), (x+dx*.4, y+dy*.4, .14+h*.6), (x+dx, y+dy, .14+h)], [.02, .016, .003], ("vmoss", "vlime", "vweed")[i % 3]+":satin", 3)
    for x, y, z, t, k in ((-.2, -.2, .56, 20, 1), (.2, -.22, .74, -18, 1), (.02, -.28, .36, 8, 1.05), (.24, .0, .46, -30, 1), (-.16, .1, .82, 25, .9)):
        with at((x, y, z), (0, t, 30*t/20), k):                                      # fat ones, they ate well
            ball((0, 0, -.035), (.066, .062, .082), "g_yellow", n=8), ball((0, 0, .05), (.042, .04, .042), "vcoffee:satin", n=6), ball((0, -.012, .095), .028, "vink:satin", n=5)
            for s in (-1, 1):
                with at((0, .01, .06), (0, s*62, s*10)):
                    F([(-.012, 0), (.012, 0), (.042, .1), (.03, .16), (0, .175), (-.03, .16), (-.04, .1)], .006, "vcrema:gloss", (0, 0, 0), 0)
                W([(s*.01, -.02, .11), (s*.03, -.05, .15)], .005, "vink", 3)


def elephant():
    st = "vgranite:carved"
    smile = 1
    body = S.join(S.ball((0, .2, .46), (.45, .42, .5)), S.ball((0, .02, .38), (.38, .36, .38)), k=.15)
    head = S.join(S.ball((0, -.2, .98), (.34, .32, .31)), S.ball((0, -.32, .86), (.24, .24, .2)), k=.12)
    trunk = S.path(curve([(0, -.42, .9), (0, -.62, .86), (0, -.78, .95), (0, -.84, 1.14), (0, -.82, 1.34), (0, -.88, 1.47), (0, -.97, 1.49)], 2), [.19, .175, .16, .15, .14, .13, .122, .115, .108, .1, .098, .098, .1], .04)
    legs = [S.join(S.rod((s*.2, -.2, .5), (s*.19, -.38, .1), .15, .14), S.ball((s*.19, -.4, .06), (.155, .17, .1)), k=.05) for s in (-1, 1)]
    hind = [S.join(S.ball((s*.4, .1, .24), (.24, .3, .25)), S.rod((s*.42, -.05, .17), (s*.48, -.36, .17), .17, .165), k=.1) for s in (-1, 1)]
    ears = [S.ball((s*.47, -.1, .93), (.055, .25, .31), (0, s*12, s*-52)) for s in (-1, 1)]
    shape = S.join(S.join(body, head, k=.1), S.join(trunk, *legs, *hind, k=.06), k=.06)
    shape = S.join(shape, *ears, k=.02)
    shape = S.cut(shape, S.ball((0, -1.06, 1.49), (.06, .055, .05)), k=.02)
    shape = S.rough(shape, .012, .12)
    solid = lambda p: np.maximum(shape(p), .005-p[:, 2])
    def green(p):                                                                    # where rain and leaves collect
        x, y, z = p
        w = .07*math.sin(x*11+1)+.06*math.sin(y*13)+.05*math.sin(z*17+x*9)
        back = y > .24+w and z > .52+w and abs(x) < .4
        crown = z > 1.16+w*.6 and y > -.28 and abs(x) < .3
        lap = (x+.42)**2+(y+.02)**2 < (.17+w)**2 and .36 < z < .66
        return "vmossL:moss" if back or crown or lap else None
    S.sculpt(solid, (-.72, -1.15, 0), (.72, .72, 1.62), st, 1900, 110, tone=green)
    for s in (-1, 1):
        W([(s*(.2+.11*math.sin(rad(a))*1), -.2-.33*math.cos(rad(20+a*.45)), 1.0+.045*math.cos(rad(a))) for a in (-65, -30, 0, 30, 65)], [.006, .013, .016, .013, .006], "vdark2:stone", 4)
        for i in range(3):                                                           # toes
            ball((s*.19+(i-1)*.085, -.545+.018*abs(i-1), .05), (.035, .022, .035), "vconc:stone", n=6)
        with at((s*.485, -.51, .17), (90, 0, 0)):                                    # the sole of a foot
            lathe([(.13, .0), (.125, .018), (0, .022)], "vconc:stone", n=14, angle=60)
        for i in range(3):
            a = 50+40*i
            ball((s*.485+.14*cos(rad(a)), -.5, .17+.14*sin(rad(a))), (.032, .03, .03), "vconc:stone", n=6)
        W([(s*.1, -.5, .8), (s*.15, -.53, .84), (s*.2, -.5, .87)], [.005, .012, .005], "vdark2:stone", 4)
    for i in range(6):                                                               # folds of the trunk
        p = ((-.965, 1.02), (-.985, 1.12), (-.97, 1.22), (-.945, 1.31), (-.93, .9), (-.86, .81))[i]
        W([(-.085, p[0]+.045, p[1]), (0, p[0], p[1]), (.085, p[0]+.045, p[1])], [.004, .009, .004], "vdark2:stone", 3)
    g = np.random.default_rng(6)
    for i in range(26):                                                              # moss that stands up
        x, z = float(g.uniform(-.34, .34)), float(g.uniform(.45, 1.0))
        at_ = S.touch(shape, (x, 1.6, z+.5), (0, -1, -.3))
        if at_ is not None:
            ico(tuple(at_), (.085, .055, .07), ("vmossL:moss", "vmoss:moss")[i % 2], 1, .3, 2, seed=i)


def egg():
    w, d = "vwoodE", "vbrownL:satin"
    X, H = .62, .42
    for k in range(4):                                                               # a crate that was made for it
        with at(rot=(0, 0, 90*k)):
            for j in range(3):
                B((0, -X+.03, .07+.135*j), (2*X-.1, .05, .122), ("vbrown:wood", "vbrownL:wood", "vbrown:wood")[(j+k) % 3], .012)
            B((-X+.05, -X+.045, H/2), (.1, .1, H), "vdark:wood", .012)
            for z in (.07, .34):
                with at((-X+.05, -X-.006, z), UP):
                    lathe([(.024, 0), (.02, .012), (0, .016)], "vsteelD:satin", n=7, angle=50)
    B((0, 0, .03), (2*X-.1, 2*X-.1, .05), "vbrown:wood", 0)
    hump = S.rough(S.both(S.ball((0, 0, .26), (.6, .6, .26)), lambda p: np.maximum(np.abs(p[:, 0]), np.abs(p[:, 1]))-.545, .03), .02, .09)
    S.sculpt(hump, (-.6, -.6, .05), (.6, .6, .6), "vhay:paper", 300, 60)
    prof = [(0, .2), (.18, .215), (.32, .28), (.42, .4), (.47, .55), (.475, .68), (.45, .85), (.39, 1.03), (.3, 1.19), (.19, 1.3), (.09, 1.345), (0, 1.355)]
    lathe(prof, "veggP:skin", n=24, angle=80)
    rf = lambda z: float(np.interp(z, [p[1] for p in prof], [p[0] for p in prof]))
    g = np.random.default_rng(8)
    for i in range(84):
        a, z = float(g.uniform(0, 360)), float(g.uniform(.45, 1.27))
        r = float(g.choice([.013, .018, .024, .034], p=[.3, .35, .22, .13]))
        k = r/max(rf(z), .1)*57
        wrap([(a+k*cos(rad(q)), z+r*sin(rad(q))*.9) for q in range(0, 360, 72)], rf, ("vbrownL:skin", "vbrown:skin", "vdark:skin")[i % 3], .006, rings=1)
    for i in range(62):                                                              # straw, some of it over the edge
        a = float(g.uniform(0, 360))
        q = float(g.uniform(.42, .58))
        x, y = q*cos(rad(a)), q*sin(rad(a))
        t = a+float(g.uniform(-75, 75))
        l = float(g.uniform(.2, .42))
        z = .43+float(g.uniform(0, .07))
        W([(x, y, z), (x+l*.5*cos(rad(t)), y+l*.5*sin(rad(t)), z+.05), (x+l*cos(rad(t)), y+l*sin(rad(t)), z+float(g.uniform(-.05, .05)))], [.012, .012, .006], ("vhay:paper", "vwicker:paper", "vtan:paper")[i % 3], 3)


def giraffe():
    g_ = GOLD
    lathe([(0, 0), (.5, 0), (.53, .03), (.53, .19), (.5, .225), (0, .23)], "vmarbleG:gloss", n=32, angle=40)
    for a0, a1, z0, z1 in ((-150, -95, .05, .17), (-80, -20, .18, .06), (-40, 10, .08, .17), (20, 90, .17, .05), (110, 170, .06, .16), (-118, -100, .1, .2)):
        W([(.533*cos(rad(a0+(a1-a0)*t)), .533*sin(rad(a0+(a1-a0)*t)), z0+(z1-z0)*t+.02*math.sin(t*14)) for t in (0, .2, .4, .6, .8, 1)], [.005, .014, .008, .013, .008, .004], "vwhite:gloss", 3)
    for p, q in (((-.4, -.2), (.1, -.42)), ((.1, .4), (.45, .1)), ((-.42, .1), (-.1, .42))):
        W([(p[0]+(q[0]-p[0])*t, p[1]+(q[1]-p[1])*t+.03*math.sin(t*9), .231) for t in (0, .25, .5, .75, 1)], [.005, .014, .007, .012, .004], "vwhite:gloss", 3)
    z0 = .22
    body = S.join(S.ball((0, .08, .82), (.17, .3, .18)), S.ball((0, -.12, .87), (.165, .18, .19)), k=.1)
    neck = S.path([(0, -.16, .93), (0, -.24, 1.16), (0, -.3, 1.42), (0, -.33, 1.58)], [.14, .1, .085, .08], .05)
    head = S.join(S.ball((0, -.37, 1.66), (.1, .13, .1)), S.rod((0, -.42, 1.67), (0, -.6, 1.71), .07, .062), S.ball((0, -.63, 1.715), (.075, .065, .06)), k=.05)
    legs = []
    for s in (-1, 1):
        for y, kn in ((-.17, -.02), (.27, .03)):
            legs.append(S.join(S.rod((s*.1, y, .8), (s*.11, y+kn, .5), .07, .042), S.rod((s*.11, y+kn, .5), (s*.115, y, z0+.06), .042, .036), S.ball((s*.11, y+kn, .5), .05), k=.025))
    tail = S.path([(0, .36, .87), (0, .46, .8), (0, .48, .66)], [.03, .024, .02], .02)
    tuft = S.ball((0, .485, .58), (.045, .045, .085))
    ears = [S.ball((s*.17, -.3, 1.71), (.1, .035, .05), (0, s*-18, s*14)) for s in (-1, 1)]
    horns = [S.join(S.rod((s*.045, -.33, 1.73), (s*.055, -.31, 1.86), .024, .02), S.ball((s*.056, -.31, 1.875), .037), k=.01) for s in (-1, 1)]
    shape = S.join(S.join(body, neck, head, k=.07), S.join(*legs, k=.0), k=.05)
    shape = S.join(shape, S.join(tail, tuft, k=.02), *ears, *horns, k=.015)
    rng = np.random.default_rng(21)
    pts = np.stack([rng.uniform(-.2, .2, 150), rng.uniform(-.42, .42, 150), rng.uniform(.56, 1.56, 150)], 1)
    pts = pts[np.abs(shape(pts.astype("f"))) < .03]
    keep = []
    for p in pts:
        if all(np.linalg.norm(p-q) > .125 for q in keep):
            keep.append(p)
    keep = np.array(keep)
    def coat(p):                                                                     # patches with a groove between them
        p = np.array(p)
        if p[2] < .6 or p[2] > 1.53:
            return None
        d = np.sort(np.linalg.norm(keep-p, axis=1))
        return "vbronze:gilt" if d[1]-d[0] > .03 else None
    line = lambda q: np.array([(lambda d: d[1]-d[0]-.026)(np.sort(np.linalg.norm(keep-p, axis=1))) for p in np.atleast_2d(q)])
    S.sculpt(shape, (-.32, -.75, z0), (.32, .58, 1.95), g_, 1900, 130, tone=coat)
    for s in (-1, 1):
        for y in (-.17, .27):
            lathe([(.056, 0), (.06, .02), (.05, .075), (0, .08)], "vbronzeD:gilt", (s*.115, y-.005, z0), n=10, angle=50)
        W([(s*.094, -.4, 1.675), (s*.101, -.38, 1.695), (s*.1, -.355, 1.695), (s*.092, -.335, 1.675)], .008, "vbronzeD:satin", 4)
        ball((s*.03, -.692, 1.73), .01, "vbronzeD:satin", n=5)
        W([(s*.068, -.6, 1.69), (s*.07, -.56, 1.675), (s*.073, -.52, 1.69)], [.003, .007, .003], "vbronzeD:satin", 3)
    T((0, -.285, 1.36), .098, .024, "vlinen:cloth", (-12, 0, 0), 16, 6)                # dressed for the office
    with at((0, -.4, 1.34), (-7, 0, 0)):
        F([(-.03, .0), (.03, .0), (.042, -.045), (.0, -.062), (-.042, -.045)], .035, "vcrimson:cloth", (0, 0, 0), .006)
        F([(-.026, -.055), (.026, -.055), (.06, -.27), (0, -.335), (-.06, -.27)], .022, "vcrimson:cloth", (0, 0, 0), .005)
        for z in (-.13, -.2, -.265):
            w_ = .026+(-z-.055)*.155
            F([(-w_, z-.012), (w_, z+.02), (w_, z+.036), (-w_, z+.004)], .004, "vcream:cloth", (0, -.022, 0), 0)


if __name__ == "__main__":
    models({"ZooRoll": schedule, "ZooLoud": recorder, "ZooGlow": fireflies, "ZooHeavy": elephant, "ZooFragile": egg, "ZooTreasure": giraffe})
