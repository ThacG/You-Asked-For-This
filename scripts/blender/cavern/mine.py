"""What the mine left behind: cart, rails, frame, tools, lift, crates. And the shop, which came later, with its bats."""
from cave import *

YEL, YELD = "cyellow:chipped", "cyellowD:chipped"


def loose_wheel(x, y, z, r, w, side):
    """A cast wheel with a flange. side: which way its outside looks along X."""
    with at((x, y, z), (0, 90*side, 0)):
        lathe([(0, -w*.5), (r*1.14, -w*.5), (r*1.16, -w*.25), (r, -w*.12), (r*.98, w*.4), (r*.8, w*.5), (r*.74, w*.3), (r*.34, w*.3), (r*.3, w*.72), (r*.16, w*.8), (0, w*.8)], [IRON, IRON, IRONL, IRONL, IRONL, IRONL, IRON, IRONL, IRONL, IRONL], n=16, angle=34)
        for i in range(5):
            with at(rot=(0, 0, i*72)):
                box((r*.55, 0, w*.34), (r*.44, r*.18, w*.16), IRONL, .02, seg=1)


def cart():
    """Ran by itself once. Nobody asked where it wanted to go."""
    rnd.seed(1)
    z0, z1 = 1.65, 4.3
    ring4 = lambda w, d, z: [(-w/2, -d/2, z), (w/2, -d/2, z), (w/2, d/2, z), (-w/2, d/2, z)]
    loft([ring4(3.9, 6.2, z0), ring4(5.3, 8.1, z1)], IRON, 20)
    # rim, straps and rivets on all four sides
    for s in range(4):
        hw, w0, w1 = ((8.1, 3.9, 5.3) if s % 2 else (5.3, 6.2, 8.1))
        l0, l1 = (6.2, 8.1) if s % 2 else (3.9, 5.3)
        with at(rot=(0, 0, 90*s)):
            y0, y1 = -(3.9 if s % 2 else 6.2)/2, -(5.3 if s % 2 else 8.1)/2
            box((0, y1-.02, z1-.05), (l1+.5, .34, .62), IRONL, .07, seg=1), box((0, y0-.06, z0+.1), (l0+.3, .3, .5), IRONL, .06, seg=1)
            n = 7 if s % 2 else 5
            for i in range(n):
                x = (i/(n-1)-.5)*(l1-.1)
                bolt(x, y1-.19, z1-.05, .13, "csteel:ironwork")
            for sx in sides2:
                beam((sx*(l0/2-.18), y0-.05, z0+.1), (sx*(l1/2-.18), y1-.05, z1-.2), .62, .2, IRONL, .05)
                for t in (.3, .55, .8):
                    bolt(sx*((l0+(l1-l0)*t)/2-.18), (y0+(y1-y0)*t)-.17, z0+(z1-z0)*t, .1, "csteel:ironwork", (68, 0, 0))
            if s % 2:
                beam((0, y0-.03, z0+.1), (0, y1-.03, z1-.2), .42, .16, IRONL, .04)
    # load
    for i in range(10):                                      # small pieces, so that none is taken for hidden
        for j in range(5):
            box(((j-2)*1.04, (i-4.5)*.8, 4.32+u(0, .05)), (1.06, .82, .1), GRITD, 0, seg=1)
    S.sculpt(S.rough(S.ball((0, 0, 4.0), (2.7, 4.1, .95)), .12, .8, 3), (-2.6, -4, 4.1), (2.6, 4, 5.1), GRITD, 260, 40)
    for i, (x, y, z, r) in enumerate([(.3, -.1, 4.85, 1.45), (-1.1, 1.8, 4.6, 1.1), (1.2, 1.9, 4.55, 1.0), (-1.5, -.6, 4.5, .7), (1.7, -.4, 4.45, .7), (.2, 2.9, 4.5, .85), (-.6, -2.0, 4.5, .75), (1.0, -2.0, 4.5, .85), (-1.6, 3.0, 4.4, .6), (1.7, 3.1, 4.4, .55), (-1.8, -3.1, 4.35, .45), (1.9, -3.1, 4.35, .5)]):
        boulder(x, y, z, (r*1.8, r*1.8, r*(2.3 if i < 3 else 1.8)), (GRITD, GRIT, GRIT)[i % 3], int(170*r+30), faces=12, chips=5, square=.35, wild=.06)
    for i, (x, y, w, r, h) in enumerate([(.3, -2.6, (.05, -.15, 1), .72, 2.9), (1.4, -2.9, (.3, -.3, 1), .52, 1.9), (-.8, -3.0, (-.3, -.3, 1), .5, 1.8), (1.9, 1.0, (.5, 0, 1), .4, 1.4), (-1.8, .6, (-.5, .1, 1), .4, 1.4), (1.7, 3.2, (.3, .4, 1), .36, 1.2)]):
        crystal((x, y, 4.3), w, r, h, i+2)
    # underneath
    for s in sides2:
        box((s*1.35, 0, 1.38), (.5, 7.0, .6), IRON, .06, seg=1)
        for y in (-2.05, 2.05):
            loose_wheel(s*2.45, y, 1.0, .92, .62, s), box((s*1.75, y, 1.05), (.5, .9, .8), IRONL, .06, seg=1)
    for y in (-2.05, 2.05):
        cyl((0, y, 1.0), .2, 4.6, IRONL, (0, 90, 0), 0, 8)
    for s in sides2:
        box((0, s*3.45, 1.4), (3.4, .4, .72), IRONL, .07, seg=1), box((0, s*3.75, 1.4), (.8, .4, .5), IRON, .06, seg=1), torus((0, s*4.06, 1.25), .38, .12, "csteel:ironwork", (0, 90, 0), n=10, k=5)


def rails():
    """Lead out of the picture, and nobody has come back in."""
    rnd.seed(2)
    for i in range(6):
        y = -8+16*(i+.5)/6
        timber((u(-.05, .05), y, .2), (5.1, 1.15, .34), (WOOD, WOODD, WOODL)[i % 3], .06, (0, 0, u(-1.5, 1.5)), cuts=2)
        for s in sides2:
            box((s*1.75, y, .39), (.95, .62, .06), IRON, .02, seg=1)
            for q in sides2:
                with at((s*1.75+q*.36, y, .41)):
                    lathe([(.12, 0), (.1, .07), (0, .09)], BRASS, n=6)
    prof = [(-.3, .36), (.3, .36), (.3, .41), (.08, .44), (.07, .53), (.17, .56), (.17, .64), (-.17, .64), (-.17, .56), (-.07, .53), (-.08, .44), (-.3, .41)]
    for s in sides2:
        bm = bmesh.new()
        a, b = [[bm.verts.new((s*1.75+x, y, z)) for x, z in prof] for y in (-8, 8)]
        for i in range(len(prof)):
            j = (i+1) % len(prof)
            bm.faces.new((a[i], a[j], b[j], b[i]))
        bm.faces.new(a[::-1]), bm.faces.new(b)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, "csteel:ironwork", 20)
    bm = bmesh.new()                                         # the bed of gravel, straight at both ends
    L, R = [], []
    for i in range(17):
        y = -8+i
        L.append(bm.verts.new((-2.75+(u(-.2, .2) if 0 < i < 16 else 0), y, .02))), R.append(bm.verts.new((2.75+(u(-.2, .2) if 0 < i < 16 else 0), y, .02)))
    M_ = [[bm.verts.new((x, -8+i, .11+u(-.02, .02))) for x in (-2.2, 0, 2.2)] for i in range(17)]
    for i in range(16):
        rows = [(L[i], *M_[i], R[i]), (L[i+1], *M_[i+1], R[i+1])]
        for k in range(4):
            bm.faces.new((rows[0][k], rows[0][k+1], rows[1][k+1], rows[1][k]))
    emit(bm, "cgrit:gravel", 60)
    for i in range(84):
        r = u(.2, .42) if i % 3 else u(.12, .24)
        y, x = -7.7+15.4*rnd.random(), rnd.choice(sides2)*(2.98-r-abs(rnd.gauss(0, .3))) if i % 3 else u(-1.4, 1.4)
        x = max(-2.99+r, min(2.99-r, x))
        ico((x, y, .1), (r, r*u(.7, 1), min(.3, r*u(.6, .8))), (GRIT, GRITD, GRIT)[i % 3], 0, .3, 1.1, (0, 0, u(0, 90)), 20, seed=i)


def frame():
    """Holds the ceiling up. The ceiling has been told."""
    rnd.seed(3)
    for s in sides2:
        S.sculpt(S.rough(S.join(S.block((s*5.1, 0, 5.2), (2.5, 2.5, 10.6), .18, (0, -s*2.6, 0)), k=.05), .045, .9, int(5+s)), (s*5.1-1.9, -1.5, .2), (s*5.1+1.9, 1.5, 10.4), WOOD, 260, 70)
        for i in range(3):
            crack([(s*5.1+(-.6, .1, .5)[i], -1.27, 9-i*1.3), (s*5.1+(-.5, .15, .45)[i], -1.27, 6.5-i), (s*5.1+(-.6, .05, .55)[i], -1.27, 4.8-i)], .03)
        beam((s*4.4, 0, 7.2), (s*2.0, 0, 10.0), .95, .8, WOODL, .1, spin=0)
        for x, z in ((4.3, 7.6), (2.4, 9.65)):
            bolt(s*x, -.42, z, .24)
        bolt(s*5.3, -1.17, 9.7, .28) if False else None
        foot([(s*5.2-1.0, -.85, 1.05), (s*5.2+.25, -1.0, 1.15), (s*5.2+1.15, -.5, .95), (s*5.2+1.05, .8, 1.0), (s*5.2-.1, 1.0, 1.05), (s*5.2-1.2, .5, .95)], (ROCK, ROCKL, ROCKD), tris=150)
    timber((0, 0, 11.0), (13.8, 2.7, 2.2), WOOD, .18, cuts=6, wild=.05)
    for s in sides2:
        bolt(s*5.5, -1.38, 11.0, .4)
        timber((s*6.75, 0, 11.0), (.3, 2.8, 2.3), WOODD, .1, cuts=1)
    crack([(-4, -1.36, 11.4), (-1.5, -1.36, 11.2), (.5, -1.36, 11.35)], .03), crack([(1.5, -1.36, 10.5), (4.2, -1.36, 10.7)], .03)
    torus((0, 0, 9.95), .24, .07, IRON, (90, 0, 0), n=8, k=4)
    lantern(0, 0, 9.8, 1.6)


def pick(x, z, y=-.3, k=1.):
    with at((x, y, z), scale=k):
        sweep([(0, 0, -4.4), (0, 0, -4.2), (0, 0, -1.5), (0, 0, .35)], [.2, .23, .17, .2], WOODL, 7)
        rope([(.0, -.0, -3.5+i*.18) for i in range(2)], .27, steps=3) if False else None
        for i in range(4):
            torus((0, 0, -3.4+i*.19), .23, .09, ROPE, n=7, k=4)
        box((0, 0, 0), (.6, .5, .62), IRON, .07, seg=1)
        for s in sides2:                                     # a bow that ends in a point
            sweep([(s*.2, 0, .02), (s*.62, 0, .02), (s*.98, 0, -.16), (s*1.22, 0, -.42)], [.22, .2, .15, .02], STEEL, 4, section=[(-.7, -1), (.7, -1), (.7, 1), (-.7, 1)], angle=30)


def shovel(x, z, y=-.3):
    with at((x, y, z)):
        torus((0, 0, .15), .34, .1, WOODL, (90, 0, 0), n=9, k=5, arc=180), beam((-.42, 0, .15), (.42, 0, .15), .2, .2, WOODL, .04)
        sweep([(-.36, 0, .15), (-.2, 0, -.2), (0, 0, -.45)], .1, WOODL, 5), sweep([(.36, 0, .15), (.2, 0, -.2), (0, 0, -.45)], .1, WOODL, 5)
        sweep([(0, 0, -.35), (0, 0, -2.6)], .13, WOODL, 6), sweep([(0, 0, -2.2), (0, 0, -2.9)], [.19, .16], IRON, 6)
        rows = []
        for z_, w in ((-2.75, .34), (-2.95, .49), (-3.6, .53), (-4.1, .42), (-4.5, .15), (-4.7, .02)):
            rows.append([(t*w, .1-.2*(1-t*t)*(1 if w > .1 else .3), z_) for t in (-1, -.5, 0, .5, 1)])
        both(rows[::-1], STEEL, 60, .035)


def pick_rack():
    """Take one, sign here, bring yourself back."""
    rnd.seed(4)
    for i in range(6):
        z = 1.35+i*.82
        timber((0, .35, z+.41), (7.4+u(-.1, .1), .34, .78), (WOOD, WOODD, WOOD, WOODR)[i % 4], .05, cuts=3)
    timber((0, .1, 5.75), (7.5, .62, .95), WOODL, .1, cuts=4), timber((0, .28, 1.35), (7.5, .5, .4), WOOD, .07, cuts=3)
    for s in sides2:
        timber((s*4.0, .2, 3.5), (.95, 1.15, 7), WOOD, .12, cuts=4, wild=.05)
        for z in (5.75, 1.6):
            bolt(s*4.0, -.4, z, .22)
        timber((s*4.0, .1, .14), (1.0, 2.6, .28), WOODD, .06, cuts=1), beam((s*4.0, -1.05, .2), (s*4.0, -.3, 1.4), .4, .34, WOODD, .05), beam((s*4.0, 1.3, .2), (s*4.0, .6, 1.4), .4, .34, WOODD, .05)
    for x in (-2.7, -1.05, .6):
        box((x, -.26, 5.7), (.36, .14, .66), IRON, .04, seg=1), sweep([(x, -.3, 5.65), (x, -.75, 5.5), (x, -.8, 5.7)], .07, IRON, 4)
        pick(x, 5.0, -.52, .85)
    for x in (1.95, 3.05):
        box((x, -.26, 5.9), (.34, .14, .5), IRON, .04, seg=1), sweep([(x, -.3, 5.85), (x, -.72, 5.72), (x, -.75, 5.9)], .07, IRON, 4)
        shovel(x, 5.45, -.52)


def lift():
    """Goes down. It has only ever been asked about going down."""
    rnd.seed(5)
    H, w = 8.6, 3.55
    box((0, 0, .3), (7.6, 7.6, .6), YELD, .1, seg=1), box((0, 0, .62), (6.7, 6.9, .1), IRON, 0, seg=1)
    for i in range(6):
        for j in range(6):                                   # a tread pattern
            box((-2.8+i*1.12, -2.8+j*1.12, .69), (.62, .12, .05), IRONL, 0, (0, 0, 45 if (i+j) % 2 else -45), seg=1)
    for sx in sides2:
        for sy in sides2:
            box((sx*w, sy*w, H/2), (.8, .8, H), YEL, .1, seg=1)
            for z in (.5, H-.45):
                box((sx*w, sy*w, z), (1.05, 1.05, 1.0), YEL, .12, seg=1)
                bolt(sx*w, sy*w-.52, z, .17, IRONL), bolt(sx*(w+.52), sy*w, z, .17, IRONL, (90, 0, 90*sx))
    for s in range(4):
        with at(rot=(0, 0, 90*s)):
            box((0, -w, H-.4), (6.4, .66, .7), YEL, .08, seg=1)
            for x in (-1.6, 0, 1.6):
                bolt(x, -w-.33, H-.4, .12, IRONL)
            if s:                                            # open at the front
                box((0, -w, .75), (6.4, .5, .5), YEL, .06, seg=1), box((0, -w, 4.0), (6.4, .36, .4), YEL, .05, seg=1)
                for i in range(5):
                    x = -2.4+i*1.2
                    box((x, -w, 2.4), (.26, .24, 3.2), YELD, 0, seg=1)
                    if i % 2 == 0 or True:
                        box((x, -w, 6.1), (.26, .24, 4.0), YELD, 0, seg=1) if i in (0, 4) else None
                for sx in sides2:
                    beam((sx*3.1, -w, 7.0), (sx*2.0, -w, 8.0), .34, .3, YELD, .04)
            else:
                for sx in sides2:
                    beam((sx*3.1, -w, 6.8), (sx*1.9, -w, 8.0), .42, .4, YELD, .05)
    for y in (-1.1, 1.1):                                    # carries the wheel
        box((0, y, H+.05), (6.6, .7, .7), YEL, .08, seg=1)
        beam((-2.3, y, H+.2), (-.25, y, 10.6), .62, .4, YEL, .06), beam((2.3, y, H+.2), (.25, y, 10.6), .62, .4, YEL, .06)
        box((0, y, 10.55), (.95, .5, .95), IRONL, .1, seg=1)
        for s in sides2:
            bolt(s*2.1, y-.4, H+.1, .14, IRONL)
    with at((0, 0, 10.5), (90, 0, 0)):
        lathe([(1.3, -.42), (1.62, -.42), (1.62, -.26), (1.36, -.12), (1.36, .12), (1.62, .26), (1.62, .42), (1.3, .42), (1.3, -.42)], IRON, n=22, angle=30)
        lathe([(0, -.5), (.42, -.5), (.42, .5), (0, .5)], IRONL, n=10)
        for i in range(6):
            with at(rot=(0, 0, i*60)):
                box((.86, 0, 0), (1.0, .3, .36), IRONL, .04, seg=1)
    cyl((0, 0, 10.5), .2, 3.0, IRON, (90, 0, 0), .04, 8)
    # the cable comes down from above, runs around the wheel and holds the cage
    pts = [(-1.5, 0, 13), (-1.5, 0, 10.6)]+[(1.5*cos(rad(a)), 0, 10.5+1.5*sin(rad(a))) for a in range(180, 361, 30)]
    pts = [(1.5, 0, 13), (1.5, 0, 11.6), (1.5, 0, 10.5)]+[(1.5*cos(rad(a)), 0, 10.5+1.5*sin(rad(a))) for a in range(0, 181, 30)][1:]
    rope(pts, .14, "cironL:ironwork", k=6, gap=1.2)
    beam((-1.5, 0, 10.5), (-1.5, 0, H+.2), .2, .2, IRONL, 0)


def crates():
    """Biscuits, bandages and a third crate that hums. It is only the straw."""
    rnd.seed(6)
    crate((-1.5, .1, 0), (2.75, 2.75, 2.45), 3, (WOOD, WOODD), WOOD, handles=2, lean=True)
    crate((1.45, -.55, 0), (2.8, 2.9, 2.4), -4, (WOOD, WOODD), WOOD, handles=2, lean=True, full=False)
    crate((-.15, .75, 2.45), (2.7, 2.7, 2.5), 6, (WOOD, WOODD), WOOD, handles=2, lean=True)
    for i in range(20):                                      # straw that stands out
        a = u(0, 360)
        with at((1.45+u(-.9, .9), -.55+u(-.9, .9), 2.08), (u(-60, 60), u(-60, 60), a)):
            lathe([(.045, 0), (0, u(.35, .75))], "cstraw:hay", n=3)


def plush(x, y, z, m, k=1.):
    """A bat to take home. It does not look at anybody."""
    with at((x, y, z), scale=k):
        ico((0, 0, .5), (.62, .5, .55), m, 2), ico((0, -.12, 1.15), (.52, .46, .46), m, 2)
        ico((0, -.52, 1.02), (.2, .12, .15), "cpink:cloth", 1), ico((0, -.45, .45), (.36, .2, .34), "cfur:cloth", 1)
        for s in sides2:
            ico((s*.21, -.53, 1.24), .1, "cblack:plastic", 1), ico((s*.24, -.61, 1.28), .035, "cwhite:plastic", 0)
            with at((s*.36, -.05, 1.45), (0, s*22, 0)):
                lathe([(.26, 0), (.23, .3), (0, .72)], m, n=6, angle=60, scale=(1, .5, 1))
                one([[(-.15, -.14, .06), (.15, -.14, .06)], [(-.02, -.07, .56), (.02, -.07, .56)]], "cpink:cloth")
            both([[(s*.4, .0, .4), (s*.4, 0, .85)], [(s*.62, -.08, .16), (s*.75, -.05, 1.12)], [(s*.84, -.05, .42), (s*1.0, .0, 1.3)], [(s*1.12, -.02, .2), (s*1.2, .02, 1.02)], [(s*1.42, .02, .46), (s*1.44, .05, .52)]][::s], "cbatD:cloth", 60, .03)
            ico((s*.3, -.4, .12), (.2, .24, .13), m, 1)


def card(x, y, z, art, k=1.):
    """A picture postcard on a stand, painted without words."""
    with at((x, y, z), (-12, 0, 0), k):
        box((0, 0, .72), (1.75, .1, 1.3), "cwhite:paper", 0, seg=1)
        put = lambda pts, m, d=.06: plate(pts, .012, m, (0, -d, .72), (90, 0, 0), 0)
        put([(-.76, -.54), (.76, -.54), (.76, .54), (-.76, .54)], ("cpurple:paper", "csky:paper", "cwoodD:paper")[art])
        if art == 0:
            for a, h in ((-40, .6), (-12, .95), (15, .8), (42, .55)):
                c, s = sin(rad(a)), cos(rad(a))
                put([(-.1*s+c*.05, -.5+.1*c), (.1*s+c*.05, -.5-.1*c), (c*h*.8+.1*s, -.5+s*h*.8), (c*h, -.5+s*h), (c*h*.8-.1*s, -.5+s*h*.8)], "cvioletL:paper", .075)
        elif art == 1:
            put([(-.76, -.54), (.76, -.54), (.76, -.2), (.2, .05), (-.3, -.25), (-.76, -.05)], "cwoodD:paper", .075), put([(.1, -.1), (.42, -.1), (.36, .32), (.16, .32)], "cblack:paper", .085), put([(-.35+.13*cos(i), .2+.13*sin(i)) for i in range(6)], "cstraw:paper", .075)
        else:
            for i in range(6):
                q = -.65+i*.25
                put([(q, .54), (q+.09, -.1+.12*(i % 3)), (q+.2, .54)], "cdrip:paper", .075), put([(q, -.54), (q+.2, -.54), (q+.1, -.25+.1*(i % 2))], "csky:paper", .075)
    timber((x, y-.18, z+.12), (1.9*k, .34, .26), WOODL, .04, cuts=1)
    for s in sides2:
        box((x+s*.95*k, y-.05, z+.3), (.16, .5, .55), WOOD, .03, seg=1)


def geode(x, y, z, r, seed=0):
    """A stone egg that has been cut open."""
    g = random.Random(seed)
    with at((x, y, z+r*.9), (0, 0, g.uniform(-8, 8))):
        lathe([(0, .55*r), (.6*r, .45*r), (.95*r, .05*r), (r, -.3*r), (.94*r, -.42*r), (.76*r, -.36*r)], ["cgrey:chalk"]*4+["cwhite:chalk"], (0, 0, 0), (-90, 0, 0), n=12, angle=50, scale=(1, 1.12, 1)) if False else None
        with at(rot=(90, 0, 0), scale=(1, 1.12, 1)):
            lathe([(0, -.6*r), (.6*r, -.5*r), (.95*r, -.1*r), (r, .26*r), (.94*r, .36*r), (.78*r, .3*r), (.5*r, -.05*r), (0, -.2*r)], ["cgrey:chalk"]*3+["cgrey:chalk", "cwhite:chalk", "cviolet:crystal", "cviolet:crystal"], n=11, angle=40)
            for i in range(7):
                a, k = i*2.4, .55*r*(i/7)**.5
                crystal((k*cos(a), k*sin(a), -.1*r), (-cos(a)*.3*k/r, -sin(a)*.3*k/r, 1), r*.15, r*.42, i, "cvioletL:crystal", bev=0)


def souvenirs():
    """Everything must go. So must you, at closing time."""
    rnd.seed(7)
    w, y0, y1 = 12.4, -1.35, 1.35
    boards(-w/2, w/2, .6, 7.0, y1-.3, (WOOD, WOODD, WOOD), 12, .3)
    box((0, y1-.3, 3.75), (w-.2, .06, 6.2), WOODD, 0, seg=1)          # no light between the boards
    for s in sides2:
        for y in (y0+.1, y1-.1):
            timber((s*(w/2+.05), y, 3.45), (.7, .6, 6.9), WOOD, .09, cuts=3)
        for i in range(5):
            box((s*(w/2+.05), 0, 1.25+i*1.3), (.3, y1-y0-.3, 1.2), (WOOD, WOODD)[i % 2], .04, seg=1)
        for z in (.75, 2.75, 4.75, 6.6):
            bolt(s*(w/2+.05), y0-.22, z, .13)
    for z, d in ((.8, .5), (2.75, .3), (4.75, .3)):
        timber((0, -.2, z), (w-.4, y1-y0-.3, d), WOODL, .06, cuts=3)
    timber((0, y0+.05, .72), (w+1.0, .5, .55), WOOD, .08, cuts=3), timber((0, y0+.1, 6.75), (w+.4, .5, .5), WOOD, .07, cuts=3)
    for s in sides2:
        beam((s*(w/2-.3), y0+.1, 5.9), (s*(w/2-1.1), y0+.1, 6.6), .28, .26, WOODL, .04)
    # stones and gold on top, bats in the middle, cards below
    for i, (x, r) in enumerate([(-4.9, .62), (-3.6, .62), (-2.45, .42), (-1.65, .42)]):
        geode(x, -.65, 4.92, r, i)
    for i in range(9):
        a = i*2.4
        crystal((.5+.28*(i/9)**.5*cos(a)*2, -.55+.2*sin(a), 4.9), (cos(a)*.75*(i/9), sin(a)*.4-.1, 1), .16, 1.2-.4*(i/9), i, "cwhite:ceramic", bev=0)
    for i in range(20):
        x, r = 3.6+u(-1.05, 1.05), u(.26, .4)
        ico((x, -.55+u(-.4, .4), 5.05+max(0, .75-abs(x-3.6)*.7)*u(.1, 1)), (r, r*.9, r*.8), GOLD, 1, .35, 1.2, (u(0, 90), 0, u(0, 90)), 24, seed=i)
    for x, m in ((-3.9, "cgrey:cloth"), (0, "cpurple:cloth"), (3.9, "cbat:cloth")):
        plush(x, -.6, 2.88, m, .84)
    for i, x in enumerate((-3.9, 0, 3.9)):
        card(x, -.75, 1.05, i, 1.08)
    # roof cloth
    awning(-6.7, 6.7, 8.0, ("cpurple:canvas", "ccream:canvas"), .1, 1.85, .85, 11, .95), awning(-6.7, 6.7, 8.0, ("cpurple:canvas", "ccream:canvas"), .1, 1.85, .85, 11, .95) if False else None
    with at(rot=(0, 0, 180)):
        awning(-6.7, 6.7, 8.0, ("cpurple:canvas", "ccream:canvas"), -.1, 1.85, .85, 11, .5)
    timber((0, .1, 7.86), (13.3, .42, .4), WOODD, .05, cuts=2)


def bat(x, seed):
    """Asleep, wrapped up, upside down. Do not clap."""
    g = random.Random(seed)
    k = g.uniform(1.04, 1.12)
    with at((x, -.68, .52), (0, g.uniform(-3, 3), 0), k):
        sweep([(0, 0, .3), (0, 0, .02)], .035, IRON, 4), torus((0, 0, -.02), .06, .025, IRON, (90, 0, 0), n=6, k=4)
        lathe([(0, 0), (.09, -.04), (.17, -.22), (.27, -.55), (.35, -.9), (.36, -1.12), (.28, -1.24), (0, -1.2)], "cbat:cloth", n=12, angle=80, scale=(1.2, .9, 1))
        for s, z0, z1 in ((1, -.12, -.98), (-1, -.3, -1.12)):        # the wings cross in front
            p = [(s*.13, -.14, z0), (s*-.02, -.26, (z0*2+z1)/3), (-s*.22, -.27, (z0+2*z1)/3), (-s*.4, -.1, z1)]
            sweep(p, .04, "cbatD:cloth", 4)
        for s, z0, z1 in ((1, -.55, -1.14),):
            sweep([(s*.27, -.14, z0), (0, -.31, (z0+z1)/2), (-s*.3, -.17, z1)], .03, "cbatD:cloth", 4)
        ico((0, -.04, -1.3), (.31, .27, .26), "cfur:cloth", 2)
        ico((0, -.27, -1.27), (.1, .07, .07), "cpink:cloth", 1)
        for s in sides2:
            sweep([(s*.06, -.285, -1.4), (s*.12, -.27, -1.37), (s*.17, -.235, -1.4)], .017, "cblack:plastic", 3)      # closed eyes
            with at((s*.17, -.02, -1.42), (180, -s*24, 0)):
                lathe([(.13, 0), (.12, .16), (0, .42)], "cbat:cloth", n=6, angle=60, scale=(1, .5, 1)), one([[(.08, .068, .03), (-.08, .068, .03)], [(.01, .04, .33), (-.01, .04, .33)]], "cpink:cloth")


def bats():
    rnd.seed(8)
    timber((0, -.62, .95), (5.4, .42, .44), WOOD, .06, cuts=5)
    for s in sides2:
        timber((s*2.72, -.55, .92), (.52, 1.1, .74), WOOD, .08, cuts=1)
        bolt(s*2.72, -1.1, .92, .12), bolt(s*3.0, -.5, .92, .11, BRASS, (90, 0, 90*s))
    for i in range(5):
        x = (i-2)*1.02
        box((x, -.62, .72), (.3, .46, .06), IRON, 0, seg=1), bat(x, i)


MODELS = {"MineCart": cart, "MineRails": rails, "MineFrame": frame, "PickRack": pick_rack, "MineLift": lift, "PowderCrates": crates, "CaveSouvenirs": souvenirs, "BatRow": bats}
