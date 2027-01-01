"""The reception: the desk with its friendly computer, the bell, and the way in."""
from coursekit import *  # noqa: F403

VIO, VIOD, VIOL = "cviolet:board", "cvioletD:board", "cvioletL:board"


def dee(i=0., n=26):
    """Round in front, straight at the back, smaller by i."""
    a, b, y = 7-i, 3.1-i, .6
    return [(a*cos(rad(180+180*k/n)), y+b*sin(rad(180+180*k/n))) for k in range(n+1)]+[(a, 2.5-i*.5), (-a, 2.5-i*.5)]


def desk():
    plate(dee(.3), .42, "cwhite:gloss", b=.1, seg=1)
    plate(dee(.55), .5, "g_warm", (0, 0, .4), b=0)
    plate(dee(.35), .2, VIOD, (0, 0, .86), b=.06, seg=1)
    plate(dee(.5), 2.1, VIO, (0, 0, 1.0), b=.05, seg=1)
    for k in range(-3, 4):                                       # the joints between the panels
        t = rad(270+k*22)
        x, y = 6.5*cos(t), .6+2.6*sin(t)
        way = math.degrees(math.atan2(2.6*cos(t)*-1, 6.5*sin(t)*-1))
        nx, ny = cos(t)/6.5, sin(t)/2.6
        B((x, y, 2.0), (.1, .07, 1.72), VIOD, 0, (0, 0, math.degrees(math.atan2(ny, nx))+90))
    plate(dee(.32), .16, GOLD, (0, 0, 2.92), b=.04, seg=1)
    plate(dee(0), .95, "cwhite:gloss", (0, 0, 3.05), b=.2, seg=2)
    plate(dee(.9), .012, "cpage:sheet", (0, 0, 3.995), b=0)
    for x in (-4.6, 0, 4.6):                                     # drawers on the side of whoever works here
        for z, h in ((2.35, .9), (1.45, .7)):
            B((x, 2.3, z), (3.9, .12, h), VIOL, .04)
            ball((x, 2.4, z), .1, GOLD, n=8)


def computer():
    x, z = .28, 1.78
    rbox((x, -.02, 0), (1.5, 1.1, .16), GREY, .35, .06, seg=3, bseg=1)
    drum([(.34, .1), (.2, .3), (.2, .75), (0, .75)], GREYD, (x, .05, 0), n=14)
    up(x, z, 2.42, 2.36, .55, .95, WHITE, .42, .12, 4, 2)
    up(x, z, 1.7, 1.6, .98, .6, GREY, .3, .2, 3, 1)
    frame_xz([(x+a, z+b) for a, b in rr(2.3, 2.24, .38, 4)], [(x+a, z+.08+b) for a, b in rr(1.9, 1.66, .26, 4)], .1, WHITE, -.36, .035)
    xz([(x+a, z+.08+b) for a, b in rr(1.94, 1.7, .26, 4)], -.36, .05, "cscreen:gloss", 0)
    for s in (-1, 1):                                            # it is pleased to see you
        arc = [(x+s*.48+.2*cos(rad(a)), -.42, z+.16+.27*sin(rad(a))) for a in range(0, 181, 20)]
        sweep(arc, .052, "g_cyan", 6)
    sweep([(x+.3*cos(rad(a)), -.42, z-.12+.24*sin(rad(a))) for a in range(200, 341, 14)], .052, "g_cyan", 6)
    B((x+.85, -.44, z-.95), (.16, .06, .06), "g_mint", 0)
    for k in range(5):
        B((x, .985, z+.5-k*.22), (1.1, .03, .08), GREYD, 0)
    rbox((-1.05, -.35, 0), (.8, 1.15, 1.22), WHITE, .1, .05, seg=2, bseg=1)   # the box beside it
    B((-1.05, -.93, .98), (.5, .04, .07), INK, 0)
    B((-1.05, -.93, .8), (.5, .04, .03), GREYD, 0)
    front([(.0, .05), (.055, .05), (.055, 0)], "cgold:gilt", -.82, .3, -.92, 8)
    for k in range(4):
        B((-1.455, -.3, .45+k*.16), (.02, .7, .06), GREYD, 0)


def bell():
    drum([(0, 0), (.64, 0), (.7, .06), (.7, .12), (.62, .2), (.5, .22), (0, .22)], INK, n=28)
    drum([(.6, .2), (.63, .2), (.63, .245), (.5, .25)], GOLDD, n=28)


def dome():
    drum([(.56, .24), (.59, .25), (.59, .3), (.55, .33), (.53, .42), (.46, .57), (.34, .68), (.18, .75), (0, .77)], GOLD, n=28, angle=40)
    drum([(.12, .74), (.07, .78), (.07, .85), (0, .85)], GOLDD, n=10)
    drum([(.07, .84), (.14, .87), (.15, .92), (.1, .97), (0, .985)], GOLD, n=12, angle=70)


def leaf(a, long, out, rise, wide, m, z=1.9, n=7):
    """A thick round leaf that grows up from the pot and leans out towards a."""
    rows = []
    for i in range(n+1):
        t = i/n
        r, h = .12+out*(t**1.5), z+rise*(1-(1-t)**1.35)-out*.25*t**3
        w = wide*(math.sin(pi*min(1, t**.8*.96+.04))**.75)+.03
        row = []
        for k in (-1, -.55, 0, .55, 1):
            row.append((r-abs(k)*w*.0+abs(k)**1.5*w*.28, k*w, h+abs(k)**1.5*w*.1))
        rows.append(row)
    with at(rot=(0, 0, a)):
        sheet(rows, m, .11, 60)
        sweep([(p[2][0]-.075, 0, p[2][2]) for p in rows[:-1]], [.055*(1-.7*i/n) for i in range(n)], "cleafD:leaf", 5)


def plant():
    drum([(0, 0), (1.05, 0), (1.12, .08), (1.36, 1.5), (1.42, 1.52), (1.5, 1.6), (1.5, 2.02), (1.42, 2.1), (1.24, 2.1), (1.2, 1.95)], "cpot:card", n=28)
    drum([(1.24, 1.9), (.6, 1.98), (0, 2.02)], "csoil:soil", n=16)
    drum([(1.3, 0), (1.42, .05), (1.42, .2), (1.3, .22), (1.0, .22)], "cpot:card", n=24)
    leaf(20, 1, .5, 4.1, .92, "cleafL:leaf")
    for i, a in enumerate((-95, -25, 48, 118, 190, 258)):
        leaf(a, 1, 1.62, 2.35+.4*(i % 3), .8, ("cleaf:leaf", "cleafL:leaf", "cleaf:leaf")[i % 3])


def clock():
    z = 2.5
    front([(0, 0), (1.9, 0), (1.9, .6)], GOLDD, 0, z, .8, 24)                    # reaches back to the wall
    front([(0, 0), (2.3, 0), (2.5, .1), (2.5, .42), (2.38, .54), (2.2, .56), (2.1, .48), (2.06, .34), (0, .34)], [GOLDD, GOLD, GOLD, GOLD, GOLD, GOLD, GOLD, "cwhite:gloss"], 0, z, .28, 44)
    for k in range(12):
        a = rad(30*k)
        long = .42 if k % 3 == 0 else .26
        with at((0, -.06, z), (0, 30*k, 0)):
            B((0, 0, 1.78-long/2), (.13 if k % 3 == 0 else .085, .05, long), INK, .02)
    for a, long, w, y in ((-52, 1.02, .2, -.12), (44, 1.5, .15, -.17)):
        with at((0, y, z), (0, a, 0)):
            xz([(-w/2, -.3), (w/2, -.3), (w*.42, long-.1), (0, long), (-w*.42, long-.1)], .03, .06, INK, .015)
    front([(0, .24), (.1, .22), (.17, .15), (.17, 0)], GOLD, 0, z, -.05, 14)


def arch_line(w, top, n=9):
    """The line of an arch from its left foot over the top to the right one."""
    r = w/2
    return [(-r, 0)]+[(-r*cos(rad(180*k/n)), top-r+r*sin(rad(180*k/n))) for k in range(n+1)]+[(r, 0)]


def hoop(outer, inner, y0, y1, m, angle=30, b=0):
    """What lies between two such lines, from y0 to the front at y1."""
    if b:
        o2, i2 = [(x*(1-b/abs(outer[0][0])), z-(b if 0 < k < len(outer)-1 else 0)) for k, (x, z) in enumerate(outer)], [(x*(1+b/abs(inner[0][0])), z+(b if 0 < k < len(inner)-1 else 0)) for k, (x, z) in enumerate(inner)]
        loft([[(ox, y0, oz), (ox, y1+b, oz), (px, y1, pz), (qx, y1, qz), (ix, y1+b, iz), (ix, y0, iz)] for (ox, oz), (px, pz), (qx, qz), (ix, iz) in zip(outer, o2, i2, inner)], m, angle)
    else:
        loft([[(ox, y0, oz), (ox, y1, oz), (ix, y1, iz), (ix, y0, iz)] for (ox, oz), (ix, iz) in zip(outer, inner)], m, angle)


def door():
    n = 14
    hoop(arch_line(6.9, 9.9, n), arch_line(5.5, 9.2, n), 1.0, -.45, "corange:board", 40, .14)
    hoop(arch_line(5.9, 9.4, n), arch_line(5.1, 9.0, n), .6, -.56, CARDL, 40, .08)
    flutes((-3.1, -.57, 1.0), (-3.1, -.57, 6.2), .0, step=.3)
    xz(arch_line(5.3, 9.1, n), .5, .45, "credD:board", 0)
    def leaf_line(s, i):                                          # half an arch, smaller by i
        r = 2.58-i
        pts = [(s*(.05+i*.9), .14+i), (s*r, .14+i)]+[(s*r*cos(rad(a)), 6.4+r*sin(rad(a))) for a in range(0, 82, 9)]
        pts = [p for p in pts if abs(p[0]) >= .05+i*.9-1e-6]
        return pts+[(s*(.05+i*.9), 6.4+math.sqrt(max(0, r*r-(.05+i*.9)**2)))]
    for s in (-1, 1):
        xz(leaf_line(s, 0), .1, .3, "cred:board", .06)
        for z0, z1 in ((.7, 3.1), (5.6, 9)):                      # raised panels
            if z0 < 1:
                xz([(s*.45, z0), (s*2.2, z0), (s*2.2, z1), (s*.45, z1)], -.18, .1, "credD:board", .04)
                xz([(s*.62, z0+.18), (s*2.03, z0+.18), (s*2.03, z1-.18), (s*.62, z1-.18)], -.2, .16, "cred:board", .06)
            else:
                for i, y, h, m in ((.42, -.18, .1, "credD:board"), (.58, -.2, .16, "cred:board")):
                    r = 2.58-i
                    a0 = [(s*i, z0+i-.42), (s*r, z0+i-.42)]+[(s*r*cos(rad(a)), 6.4+r*sin(rad(a))) for a in range(0, 80, 10)]
                    a0 = [p for p in a0 if abs(p[0]) >= i-1e-6]+[(s*i, 6.4+math.sqrt(r*r-i*i))]
                    xz(a0, y, h, m, .04)
        for z in (1.4, 6.0):                                      # hinges
            B((s*2.3, -.24, z), (.5, .1, .5), GOLD, .03)
            cyl((s*2.55, -.27, z), .1, .62, GOLDD, b=.02, n=8)
    B((0, -.22, 4.6), (.14, .08, 8.6), GOLDD, 0)
    up(0, 4.35, .95, 1.7, -.2, .12, GOLD, .25, .04, 3)            # the lock
    for s in (-1, 1):
        front([(0, .34), (.14, .32), (.2, .2), (.12, 0)], GOLDD, s*.27, 4.75, -.3, 10)
        sweep([(s*.27, -.52, 4.75), (s*.6, -.58, 4.78), (s*1.15, -.52, 4.7)], [.09, .1, .07], GOLD, 7)
    front([(0, .05), (.13, .05), (.13, 0)], INK, 0, 4.15, -.31, 10)
    xz([(-.05, 3.72), (.05, 3.72), (.04, 4.1), (-.04, 4.1)], -.31, .05, INK, 0)
    B((0, -.25, .1), (5.2, .7, .2), CARDD, .05)
    tape([(2.7, -.62, 8.9), (3.1, -.6, 8.45), (3.5, -.3, 8.0), (3.55, .2, 7.95)], .9, way=(.62, 0, .78))
    tape([(-3.52, .3, 2.1), (-3.52, -.47, 2.1), (-3.1, -.62, 2.14), (-2.6, -.64, 2.16)], .8, way=(0, 0, 1))


def carpet():
    plate(rr(25.4, 8, .15, 2), .07, "cred:rug", b=.02, seg=1)
    for s in (-1, 1):
        B((0, s*3.45, .08), (25.0, .34, .05), "cgold:rug", 0)
        B((0, s*3.05, .078), (24.4, .08, .05), "credD:rug", 0)
        B((s*12.3, 0, .081), (.24, 6.56, .05), "cgold:rug", 0)
        for k in range(13):                                       # a fringe at both ends
            y = -3.72+k*.62
            plate([(s*12.6, y-.2), (s*13, y-.24), (s*12.95, y), (s*13, y+.24), (s*12.6, y+.2)], .06, "cgold:rug", b=0)
    for k in range(6):
        with at((-10+k*4, 0, .07)):
            plate([(-.8, 0), (0, -1.1), (.8, 0), (0, 1.1)], .032, "credD:rug", b=0)
            plate([(-.42, 0), (0, -.58), (.42, 0), (0, .58)], .045, "cgold:rug", b=0)


def post():
    drum([(0, 0), (.64, 0), (.7, .06), (.7, .2), (.6, .32), (.36, .4), (.24, .52), (.19, .7), (.18, 2.9), (.27, 2.98), (.27, 3.1), (.17, 3.18), (.17, 3.28), (.3, 3.34), (.4, 3.5), (.415, 3.63), (.36, 3.82), (.2, 3.96), (0, 4)], GOLD, n=18, angle=45)
    drum([(.18, .85), (.235, .88), (.235, 1.0), (.18, 1.03)], GOLDD, n=18)
    torus((0, -.24, 3.04), .12, .035, GOLDD, (0, 90, 0), 12, 5)


def lamp():
    front([(0, .18), (.42, .18), (.5, .1), (.5, -.2), (0, -.2)], "ciron:gilt", 0, 2.45, .8, 16)
    front([(0, .26), (.14, .24), (.2, .16), (.2, 0)], GOLDD, 0, 2.45, .64, 10)
    sweep(curve([(0, .6, 2.5), (0, .25, 2.84), (0, -.1, 2.86), (0, -.18, 2.5)], 4), .1, "ciron:gilt", 7)
    with at((0, -.18, 0)):
        drum([(.0, 2.66), (.16, 2.62), (.24, 2.5), (.5, 2.36), (.6, 2.14), (.62, 2.02), (.52, 1.98), (0, 1.98)], "ciron:gilt", n=18, angle=50)
        drum([(0, .42), (.44, .42), (.46, .5), (.46, 2.0), (0, 2.0)], "g_warm", n=16)
        for k in range(6):
            a = rad(60*k+30)
            B((.48*cos(a), .48*sin(a), 1.2), (.07, .07, 1.62), "ciron:gilt", 0, (0, 0, 60*k+30))
        drum([(0, .08), (.1, .1), (.16, .22), (.44, .26), (.56, .34), (.56, .46), (.48, .5), (0, .5)], "ciron:gilt", n=18, angle=50)
        drum([(0, 0), (.08, .02), (.1, .1), (0, .14)], GOLDD, n=8, angle=80)


MODELS = {"FrontDesk": desk, "Computer": computer, "Bell": bell, "Bell_Dome": dome, "PlantPot": plant, "WallClock": clock, "BossDoor": door, "Carpet": carpet, "RopePost": post, "WallLamp": lamp}
