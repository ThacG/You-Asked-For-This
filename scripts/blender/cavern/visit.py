"""What was put up for the visitors: hut, helmets, ropes, lamps, signs, jetty and boat."""
from cave import *


def emblem(x, y, z, k=1.):
    """The company's cave: an arch with teeth, no letters."""
    arc = [(-1.25*k, 0), (-1.25*k, .45*k)]+[(1.25*k*cos(rad(a)), .45*k+.85*k*sin(rad(a))) for a in range(160, 10, -20)]+[(1.25*k, .45*k), (1.25*k, 0)]
    low = [(.98*k, 0), (.9*k, .45*k), (.72*k, .2*k), (.55*k, .72*k), (.36*k, .3*k), (.16*k, .86*k), (-.02*k, .26*k), (-.22*k, .84*k), (-.42*k, .3*k), (-.58*k, .72*k), (-.76*k, .22*k), (-.92*k, .45*k), (-.98*k, 0)]
    plate((arc+low)[::-1], .06, "cwoodD:paint", (x, y, z), (90, 0, 0), 0)


def hut():
    """Two tickets, please. One down, one maybe up again."""
    rnd.seed(1)
    w, y0, y1 = 6.5, -1.5, 3.1
    ym = (y0+y1)/2
    timber((0, ym, .22), (w+.5, y1-y0+.4, .44), WOODR, .08)
    # back and sides out of boards, so that one may walk around it
    boards(-w/2, w/2, .4, 8, y1-.3, (WOODR, WOODD, WOODR), 7, .3)
    boards(-w/2+.3, w/2-.3, 3, 7.7, y1-.42, (WOOD, WOODL, WOOD), 6, .1)
    for s in sides2:
        with at((s*w/2, ym, 0), (0, 0, 90*s)):
            boards(-(y1-y0)/2, (y1-y0)/2, .4, 7.8, 0, (WOODR, WOODD, WOODR, WOODR), 5, .3)
    boards(-w/2+.3, w/2-.3, .5, 3.1, y0+.05, (WOODR, WOODD, WOODR), 7, .3)
    quadz = [(-w/2+.3, y0+.3, 7.7), (w/2-.3, y0+.3, 7.7), (w/2-.3, y1-.2, 7.7), (-w/2+.3, y1-.2, 7.7)]
    one([[quadz[3], quadz[2]], [quadz[0], quadz[1]]], WOOD), one([[(-w/2+.3, y0, 3.0), (w/2-.3, y0, 3.0)], [(-w/2+.3, y1-.3, 3.0), (w/2-.3, y1-.3, 3.0)]], WOODD)
    timber((0, y0-.18, 3.32), (w-.2, 1.5, .36), WOODL, .08), timber((0, y0-.02, .75), (w-.6, .24, .4), WOOD, .05), timber((0, y0-.02, 2.95), (w-.6, .24, .36), WOOD, .05)
    for s in sides2:
        for y in (y0, y1-.1):
            timber((s*(w/2), y, 4.1), (.66, .66, 7.8), WOOD, .08)
            box((s*(w/2), y, .32), (.95, .95, .64), WOODR, .08, seg=1), bolt(s*w/2, y-.48, .34, .12)
        beam((s*(w/2-.3), y0-.1, 6.2), (s*(w/2-1.2), y0-.1, 7.2), .3, .26, WOOD)
    timber((0, y0, 7.35), (w, .5, .5), WOOD, .07)
    # inside: a shelf, the bell, a box, the lantern
    box((.2, y1-.7, 5.1), (w-1.2, .7, .16), WOODL, .03, seg=1)
    for x, k, m in ((-.9, .55, WOODD), (0, .7, BOARD), (.8, .5, WOOD)):
        box((x, y1-.75, 5.18+k/2), (k*1.2, .5, k), m, .04, seg=1)
    lathe([(.42, 0), (.44, .08), (.4, .14), (.34, .14), (.31, .3), (.2, .44), (.06, .5), (.06, .6), (0, .62)], GOLD, (-.35, y0-.35, 3.5), n=14)
    crate((1.55, y0+.0, 3.5), (1.0, .7, .62), 0, (BOARD, WOODL), BOARD, diag=False, iron_=False, k=.12)
    sweep([(-1.85, y0+.6, 7.7), (-1.85, y0+.6, 6.5)], .05, IRON, 4), lantern(-1.85, y0+.6, 6.65, 1.0)
    # roof boards on both sides, steep, the ridge along the depth
    pitched(7.4, y1-y0+.7, 2.0, .35, lambda r, c, s: (WOODR, WOODD, WOODR)[(r*3+c+int(s)) % 3], 4, 5, .26, .3, .04) if False else None
    for s in sides2:
        for r in range(4):
            t0 = r/4
            x, z = s*(4.05-t0*3.7), 7.75+t0*2.0
            with at((x-s*.55, ym+.1, z+.36), (0, s*28.4, 0)):
                for c in range(4):
                    box((0, (c-1.5)*1.3+(.3 if r % 2 else -.1), u(-.03, .03)), (1.3, 1.26, .2), (WOODR, WOODD, WOODR, WOOD)[(r*3+c) % 4], .05, seg=1)
    timber((0, ym+.1, 9.72), (1.0, y1-y0+.9, .4), WOOD, .07)
    for y in (y0+.02, y1+.12):
        plate([(-3.7, 7.7), (3.7, 7.7), (0, 9.62)], .22, WOODD, (0, y, 0), (90, 0, 0), 0)
    awning(-3.85, 3.85, 8.2, ("cred:canvas", "ccream:canvas"), y0-.15, 1.9, 1.05, 9, .85)
    # the sign
    out = [(-2.75, 0), (2.75, 0), (2.75, 1.55), (2.1, 1.75)]+[(2.0*cos(rad(a)), 1.75+1.12*sin(rad(a))) for a in range(12, 170, 13)]+[(-2.1, 1.75), (-2.75, 1.55)]
    plate(out, .3, WOODR, (0, y0-.25, 8.3), (90, 0, 0), .06, 1), plate([(x*.9, .16+z*.88) for x, z in out], .08, BOARD, (0, y0-.54, 8.3), (90, 0, 0), .03, 1)
    emblem(0, y0-.6, 8.75, 1.0)
    for s in sides2:
        for z in (8.62, 9.55):
            bolt(s*2.28, y0-.6, z, .1)
        timber((s*2.0, y0-.1, 7.9), (.3, .3, 1.2), WOOD, .04, cuts=1)
    for s, h in ((-1, 2.7), (1, 2.4)):
        crate((s*4.0, y0-.25, 0), (1.2, 1.35, h), 0, (WOODL, WOOD), WOOD, k=.2)
    crate((-4.0, y0-.25, 2.7), (1.05, 1.15, .75), 0, (WOODL, WOOD), WOOD, k=.16, diag=False)


def rack():
    """Three helmets for four people. The fourth one is brave."""
    rnd.seed(2)
    boards(-3.4, 3.4, .5, 6.3, .55, (WOOD, WOODR, WOOD, WOODD), 9, .34)
    timber((0, .5, 6.35), (6.6, .62, .75), WOOD, .1), timber((0, .5, .55), (6.6, .62, .75), WOOD, .1)
    for s in sides2:
        timber((s*3.5, .5, 3.4), (.8, .85, 6.8), WOOD, .1), timber((s*3.5, .4, .42), (1.0, 1.35, .84), WOOD, .1), timber((s*3.5, .5, 6.62), (.98, 1.02, .76), WOOD, .1)
        for z in (6.62, .5):
            bolt(s*3.5, -.03 if z > 1 else -.3, z, .14)
    for i in range(3):
        x = (i-1)*2.05-.05
        box((x, .3, 5.45), (.36, .12, .75), IRON, .04, seg=1), sweep([(x, .3, 5.6), (x, -.25, 5.5), (x, -.4, 5.15), (x, -.25, 4.95)], .08, IRON, 5), bolt(x, .22, 5.68, .08, STEEL)
        helmet(x, -.45, 4.0, .86)
        lathe([(0, -.9), (.5, -.75), (.66, -.3), (.6, .1)], "cblack:cloth", (x, -.35, 3.95), n=10, angle=80)
    crate((.45, -.65, 0), (3.5, 1.7, 2.4), 0, (WOOD, WOODL), WOODL, k=.3)


def fence():
    """Please stay behind the rope. The rope stays behind nothing."""
    rnd.seed(3)
    for s in sides2:
        x = s*4.2
        timber((x, 0, 1.85), (1.15, 1.15, 3.9), WOOD, .12, cuts=2)
        lathe([(.79, 0), (.62, .26), (0, .3)], WOODL, (x, 0, 3.72), (0, 0, 45), n=4, angle=20)
        coil(x, 0, 2.75, 1.15, 2, .25)
    rope(sag((-3.55, 0, 2.75), (3.55, 0, 2.75), 1.35, 14), .24, gap=.7)


def work_lamp():
    """Makes everything visible, also what would rather not be."""
    rnd.seed(4)
    for i in range(3):
        with at((0, 0, 0), (0, 0, -90+i*120)):
            beam((1.62, 0, .1), (.42, 0, 4.0), .5, .58, WOODL, .07), beam((1.72, 0, -.1), (1.56, 0, .45), .6, .68, IRON, .05)
            bolt(.62, 0, 3.6, .1, BRASS, (0, 90, 0))
        a, b = rad(-90+i*120), rad(30+i*120)
        beam((1.15*cos(a), 1.15*sin(a), 1.45), (1.15*cos(b), 1.15*sin(b), 1.45), .24, .26, WOODD, .04)
    lathe([(0, 3.7), (.7, 3.7), (.98, 3.8), (.98, 4.3), (.8, 4.42), (0, 4.42)], BRASSD, n=6, angle=20)
    for i in range(6):
        with at(rot=(0, 0, 30+i*60)):
            bolt(0, -.84, 4.05, .1)
    lathe([(.5, 4.42), (.42, 4.6), (.2, 4.7), (.2, 5.0)], BRASSD, n=10)
    # fork, drum, light behind a grid
    c = 5.95
    sweep([(-1.5, 0, c), (-1.42, 0, c-.8), (-.8, 0, c-1.38), (0, 0, c-1.46), (.8, 0, c-1.38), (1.42, 0, c-.8), (1.5, 0, c)], .12, BRASSD, 5)
    for s in sides2:
        cyl((s*1.5, 0, c), .34, .3, BRASS, (0, 90, 0), .06, 10), cyl((s*1.72, 0, c), .2, .2, BRASSD, (0, 90, 0), .04, 8)
    with at((0, 0, c), (84, 0, 0), 1.16):
        lathe([(0, -1.15), (.5, -1.1), (.8, -.85), (1.02, -.5), (1.05, .45), (1.24, .5), (1.27, .85), (1.16, .95), (.98, .92), (.95, .72)], [BRASSD]*3+[BRASS]*2+[BRASSD]*4, n=20)
        lathe([(0, .82), (.55, .8), (.98, .7)], GLOW, n=20, angle=80)
        for t in (-.48, 0, .48):
            l = 2*(1-t*t)**.5
            box((t, 0, .93), (.07, l*.96, .07), BRASSD, 0, seg=1), box((0, t, .95), (l*.96, .07, .07), BRASSD, 0, seg=1)
        for i in range(8):
            a = rad(i*45+22)
            with at((1.14*cos(a), 1.14*sin(a), .93)):
                lathe([(.08, 0), (0, .07)], GOLD, n=5)
    sweep([(-.42, 0, c+1.1), (-.42, 0, c+1.7), (-.3, 0, c+1.9), (.3, 0, c+1.9), (.42, 0, c+1.7), (.42, 0, c+1.1)], .1, BRASSD, 5)


def signpost():
    """Three ways. The boards are empty, so that nobody can say they were not told."""
    rnd.seed(5)
    timber((.95, .2, 4.0), (.68, .68, 8.2), WOOD, .09), timber((.95, .2, 8.2), (.84, .84, .5), WOODL, .1)
    timber((-.35, .2, 7.55), (2.3, .46, .5), WOOD, .07), beam((.75, .2, 6.3), (-.15, .2, 7.35), .32, .32, WOOD, .05)
    sweep([(-1.05, .2, 7.85), (-1.05, -.1, 7.82), (-1.05, -.1, 7.25), (-1.05, .2, 7.22)], .07, IRON, 4)
    lantern(-1.05, .2, 7.3, .88)
    for i, z in enumerate((4.85, 3.55, 2.25)):
        o = u(-.04, .04)
        out = [(-1.75, -.5), (-1.68, -.56), (1.05, -.55), (1.62, 0), (1.05, .55), (-1.68, .56), (-1.75, .5)]
        plate(out, .26, BOARD, (-.02+o, -.14, z), (90, 0, u(-1, 1)), .07, 1)
        for x, y in ((-1.45, .3), (-1.45, -.3), (.95, .3), (.95, -.3)):
            bolt(x, -.4, z+y, .08, IRONL)
    foot([(.95, -.55, .5), (.1, -.35, .42), (1.35, .75, .45), (-.55, .1, .34), (.3, .9, .4), (-.9, -.35, .25)], tris=90)


def jetty():
    """Ends where the budget did."""
    rnd.seed(6)
    top = 2.35
    for i in range(6):
        y, x, k = -2.0+i*.8, -6.5, 0
        cuts = [(-6.5, u(-2.5, 1), 6.5), (-6.5, u(-1, 3), 6.5)][i % 2]
        for a, b in zip(cuts, cuts[1:]):
            timber(((a+b)/2, y+u(-.02, .02), top-.18+u(-.03, .03)), (b-a-.05, .75, .36), (WOOD, WOODL, WOOD, WOODD, WOOD)[(i*2+int(a > -6)) % 5], .06)
            for q in (a+.35, b-.35):
                with at((q, y, top)):
                    lathe([(.1, 0), (0, .06)], IRON, n=5)
    for y in (-2.1, 2.1):
        timber((0, y, 1.82), (13, .4, .55), WOODD, .06, cuts=4)
    timber((0, -2.42, 1.95), (12.4, .22, .6), WOOD, .05, cuts=4), timber((0, 2.42, 1.95), (12.4, .22, .6), WOOD, .05, cuts=4)
    for x in (-6.4, 0, 6.4):
        timber((x, 0, 1.55), (.5, 4.4, .5), WOODD, .06)
        for y in (-2.05, 2.05):
            h = 4.35 if x else 2.2
            timber((x, y, h/2), (.85, .85, h), WOOD, .1, cuts=2)
            box((x, y, .3), (1.0, 1.0, .6), IRON, .06, seg=1)
            if x:
                lathe([(.58, 0), (.42, .24), (0, .27)], WOODL, (x, y, h-.02), (0, 0, 45), n=4, angle=20)
                coil(x, y, 3.6, .85, 2, .19)
                for s in ((1,) if x < 0 else (-1,)):
                    beam((x+s*.3, y, .7), (x+s*1.6, y, 1.75), .34, .3, WOODD, .05)
            else:
                for s in sides2:
                    beam((x+s*.3, y, .7), (x+s*1.4, y, 1.75), .34, .3, WOODD, .05)
    for x in (-6.4, 6.4):
        rope(sag((x, -1.55, 3.65), (x, 1.55, 3.65), .5, 8), .17, gap=.6)


def lake_boat():
    """Seats four, floats two."""
    rnd.seed(7)
    n = 28
    def ring_(L, W, z, up=0.):
        out = []
        for i in range(n):
            a = 2*pi*i/n
            c, s = cos(a), sin(a)
            x = L*abs(c)**.97*(1 if c > 0 else -1)
            out.append((x, W*abs(s)**.95*(1 if s > 0 else -1), z+up*(abs(x)/4)**2))
        return out
    def skin(rows, mats, angle=60):
        for (a, b), m in zip(zip(rows, rows[1:]), mats):
            one([a+a[:1], b+b[:1]], m, angle)
    G, GD = "cgalv:chipped", "cgalvD:chipped"
    skin([ring_(2.5, 1.2, .02), ring_(2.95, 1.55, .12, .05), ring_(3.4, 1.86, .62, .12), ring_(3.44, 1.9, .7, .13), ring_(3.66, 2.05, 1.2, .2), ring_(3.7, 2.09, 1.28, .2), ring_(3.86, 2.19, 1.85, .28)], [GD, G, GD, G, GD, G], 34)
    skin([ring_(3.86, 2.19, 1.85, .28), ring_(4.0, 2.28, 1.88, .3), ring_(4.02, 2.3, 2.02, .3), ring_(3.95, 2.24, 2.12, .3), ring_(3.72, 2.06, 2.12, .3), ring_(3.66, 2.0, 2.0, .3), ring_(3.44, 1.86, 1.2, .2), ring_(3.1, 1.6, .5, .1)], [GD, GD, G, G, G, GD, GD], 40)
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in ring_(3.12, 1.62, .5)])
    emit(bm, WOODD)
    for i in range(5):
        y = -1.2+i*.6
        l = 5.7*(1-(y/1.9)**2)**.5
        box((0, y, .56), (l, .55, .12), (WOOD, WOODD)[i % 2], .03, seg=1)
    for x, w, l in ((-2.35, 1.1, 3.05), (.1, .8, 3.75), (2.4, 1.0, 3.0)):
        timber((x, 0, 1.5), (w, l, .2), WOODL if x else WOOD, .05), timber((x, 0, 1.0), (.2, l*.7, .9), WOODD, .04, cuts=1)
    for i in range(20):                                      # rivets along the rim
        x, y, z = ring_(4.03, 2.31, 1.95, .3)[int(i*n/20)]
        ico((x, y, z), .06, "csteel:ironwork", 0)
    for s in sides2:
        box((s*3.96, 0, 2.1), (.16, .7, .5), IRONL, .04, seg=1), torus((s*4.02, 0, 2.02), .27, .06, IRON, (90, 0, 0), n=10, k=5)
    # the oar lies across the rim
    a, b = Vector((-1.75, -2.5, 1.95)), Vector((2.55, 1.35, 3.3))
    way = (b-a).normalized()
    sweep([a+way*1.1, a+way*2, b], [.1, .11, .12], WOODL, 7), sweep([b-way*.42, b-way*.38, b+way*.02, b+way*.06], [.12, .17, .17, .1], WOODD, 7)
    q = way.to_track_quat("X", "Z").to_matrix().to_4x4()
    STACK.append(STACK[-1] @ Matrix.Translation(a) @ q)
    plate([(-.12, -.28), (.1, -.36), (1.0, -.3), (1.3, -.1), (1.3, .1), (1.0, .3), (.1, .36), (-.12, .28)], .12, WOODL, (0, 0, -.06), b=.04, seg=1)
    STACK.pop()


def wall_lantern():
    timber((0, -.14, .3), (.46, .28, 2.2), WOOD, .06), timber((0, -.85, 1.12), (.34, 1.5, .34), WOOD, .05), beam((0, -.25, .2), (0, -1.0, .98), .22, .24, WOODD, .04)
    for z in (-.55, .75):
        bolt(0, -.3, z, .1)
    torus((0, -1.32, .92), .14, .04, IRON, (0, 0, 0), n=7, k=4)
    lantern(0, -1.32, 1.02, 1.05)


def map_board():
    """The way out is not on it."""
    rnd.seed(8)
    def bolt(x,y,z,r,m=BRASS):
        lathe([(0,-.045),(r,-.045),(r,0),(r*.8,r*.45),(0,r*.62)],m,(x,y,z),(90,0,0),n=7,angle=80)
    for i in range(13):
        box(((i-6)*.51,-.39,2.15),(.505,.93,.15),WOOD if i%4 else WOODD,.035,(28,0,0),seg=1)
    timber((0,-.23,2.04),(5.94,.36,.39),WOODD,.04)
    timber((0,-.1,2.39),(6.77,.21,.18),WOODD,.04)
    timber((3.34,-.2,1.87),(1.18,.3,.19),WOOD,.035)
    lantern(3.63,-.34,1.84,.53,hook=.18,closed=True)
    box((0,-.052,0),(5.6,.104,3.7),WOODD,0)
    boards(-2.75, 2.75, -1.8, 1.8, -.14, (WOOD, WOODD), 4, .14, up=False)
    for s in sides2:
        timber((0, -.2, s*1.82), (5.9, .3, .36), WOOD, .06), timber((s*2.82, -.21, 0), (.36, .32, 4), WOOD, .06)
        for z in (-1.82, 1.82):
            bolt(s*2.82, -.37, z, .09)
    P = [(x+u(-.05, .05), z+u(-.05, .05)) for x, z in [(-2.4, -1.4), (-1.2, -1.45), (0, -1.38), (1.2, -1.45), (2.4, -1.4), (2.42, -.5), (2.36, .5), (2.42, 1.4), (1.2, 1.42), (0, 1.36), (-1.2, 1.44), (-2.4, 1.4), (-2.36, .5), (-2.42, -.5)]]
    plate(P, .112, "cmap:paper", (0, -.084, 0), (90, 0, 0), 0)
    flat = lambda pts, m, y=-.2: plate(pts, .04, m, (0, y+.026, 0), (90, 0, 0), 0)
    blob = lambda x, z, rx, rz, n=14, s=0: [(x+rx*cos(2*pi*i/n)*(1+.13*sin(i*2.3+s)), z+rz*sin(2*pi*i/n)*(1+.13*sin(i*1.7+s))) for i in range(n)]
    for i, (x, z, rx, rz) in enumerate([(-1.6, -.7, .55, .42), (-.7, .75, .7, .4), (.75, -.55, .85, .5), (1.7, .7, .5, .45)]):
        flat(blob(x, z, rx+.07, rz+.07, s=i), "cwoodD:paper"), flat(blob(x, z, rx, rz, s=i), "cmapD:paper", -.215)
    way = curve([(-1.6, 0, -.7), (-1.3, 0, .2), (-.7, 0, .7), (.2, 0, .5), (.35, 0, -.2), (.9, 0, .15), (1.7, 0, .7)], 5)
    for i in range(0, len(way)-1, 2):                        # a dotted line from the start to the cross
        a, b = way[i], way[i+1]
        box(((a[0]+b[0])/2, -.235, (a[2]+b[2])/2), (((b[0]-a[0])**2+(b[2]-a[2])**2)**.5, .09, .07), "cred:paper", 0, (0, -degrees(math.atan2(b[2]-a[2], b[0]-a[0])), 0), seg=1)
    for t in (45, -45):
        box((1.7, -.24, .7), (.42, .09, .1), "cred:paper", 0, (0, t, 0), seg=1)
    cyl((-1.6, -.25, -.7), .13, .1, "cred:plastic", (90, 0, 0), .03, 8)
    for x, z in ((-2.25, 1.25), (2.25, 1.25), (-2.25, -1.25), (2.25, -1.25)):
        bolt(x, -.2, z, .09, BRASS)
    for x, z in ((-.2, -1.0), (0, -1.0), (-.1, -.85), (1.0, 1.05), (1.18, 1.05)):       # stalagmites, drawn small
        flat([(x-.08, z-.12), (x+.08, z-.12), (x, z+.17)], "cwoodD:paper")


MODELS = {"CaveTicketHut": hut, "CaveHelmetRack": rack, "CaveRopeFence": fence, "CaveWorkLamp": work_lamp, "CaveSignpost": signpost, "LakeJetty": jetty, "LakeBoat": lake_boat, "CaveLantern": wall_lantern, "CaveMapBoard": map_board}
