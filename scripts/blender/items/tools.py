"""The tools of the tasks and what belongs to them, after assets/previews/Concept_Tools_A.png. docs/plans/OBJECTIVES.md has the list.

Length runs along Y, and +Y points away from whoever holds it. What they look at while they use it faces -Y. ToolNetCast, ToolCoverOn, ToolRack
and PhotoFrame are placed by their middle in the game, so stage.py gives them the pivot that PIVOT names."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

AWAY = (0, 0, 180)
ORANGE, CORD, JADE, YEL, BRASS = "vpump:chipped", "vwhite:cloth", "vjadeL:chipped", "vochre:chipped", "vbrassY:gilt"
FLATS = lambda k: [(-1, -k), (1, -k), (1, k), (-1, k)]


def along(pts, closed=True):
    """The point at a share of the way along a line."""
    p = [Vector(q) for q in pts]
    p = p+[p[0]] if closed else p
    d = [0]
    for a, b_ in zip(p, p[1:]):
        d.append(d[-1]+(b_-a).length)
    def f(t):
        t = (t % 1 if closed else min(1, max(0, t)))*d[-1]
        i = next((k for k in range(1, len(d)) if d[k] >= t-1e-9), len(d)-1)
        w = (t-d[i-1])/max(d[i]-d[i-1], 1e-9)
        return p[i-1].lerp(p[i], w)
    return f


def quilt(pos, cols, rows, m, amp=1.0, u_closed=False, v_closed=False):
    """Padding with thin zigzag seams. pos(u, v, k) gives the point, k is 0 in a seam and 1 on the padding between two of them."""
    bm = bmesh.new()
    nu, nv = cols if u_closed else cols+1, 3*rows if v_closed else 3*rows+1
    def put(i, j):
        v = (j//3+(0, .09, .91)[j % 3])/rows+(amp/2 if i % 2 else -amp/2)/rows*(1 if v_closed else min(1, 1.6*min(j, 3*rows-j)/(3*rows)*3))
        return bm.verts.new(pos(i/cols, v, 1 if j % 3 else 0))
    V = [[put(i, j) for j in range(nv)] for i in range(nu)]
    for i in range(cols):
        for j in range(3*rows):
            bm.faces.new((V[i][j], V[(i+1) % nu][j], V[(i+1) % nu][(j+1) % nv], V[i][(j+1) % nv])).material_index = 0 if j % 3 == 1 else 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [m, "vslateD:cloth"], 50)


def camera():
    g, w, k = JADE, "vivory:chipped", "viron:satin"
    with at(rot=AWAY):
        R((0, 0, 0), (1.0, .56, .2), g, .1, .03), R((0, .02, .19), (.95, .5, .47), w, .1, .035)
        R((0, .06, .64), (.8, .34, .05), g, .06, .015)
        for x in (-1, 1):                                                            # the two small windows
            B((x*.355, -.235, .56), (.17, .05, .13), g, .015), B((x*.355, -.262, .56), (.12, .02, .085), "vink:gloss", .006), B((x*.375, -.274, .572), (.04, .006, .03), "vsky:gloss", 0, (0, 20, 0))
        with at((.05, -.22, .43), UP):
            lathe([(.2, 0), (.225, .02), (.225, .11), (.2, .14), (.165, .14), (.155, .11)], g, n=22), lathe([(.155, .11), (.15, .15), (.125, .16), (.11, .1), (0, .125)], [k, k, k, "vnavy:gloss"], n=20)
            ico((-.045, .045, .125), (.026, .026, .01), "vwhite:gloss", 1), ico((.04, -.045, .118), (.014, .014, .008), "vsky:gloss", 1)
        with at((-.33, -.225, .34), UP):
            lathe([(.07, 0), (.07, .02), (.055, .025), (.052, .06), (.035, .072), (0, .074)], [w, w, "vred:gloss", "vred:gloss", "vred:gloss"], n=12)
        B((.05, -.285, .125), (.5, .02, .05), "vink:satin", .006)                    # the card comes out here
        with at((.05, -.27, .14), (17, 0, 0), 1.18):
            P(rect(.42, .36, 0, -.15), .014, "vcream:paper", b=0)
            z = .0142
            for i, m in enumerate(("vpurple", "vmagenta", "vorange")):
                P(rect(.34, .062, 0, -.07-.06*i), .003, m, (0, 0, z), b=0)
            for i, h in enumerate((.05, .09, .06, .11, .07, .1, .05)):               # a skyline, seen from the front
                P(rect(.046, h, -.145+.048*i, -.22+h/2), .005, "vnavy", (0, 0, z), b=0)
        B((-.02, .06, .7), (.14, .14, .05), "vsteel:bare", .01), R((-.02, .06, .715), (.4, .24, .285), k, .04, .02)
        with at((-.02, -.055, .857), UP):
            plate(soft(rect(.34, .225), .03, 1, True), .02, "vsteel:bare", b=.006, seg=1), plate(soft(rect(.29, .175), .02, 1, True), .026, "vcream:gloss", b=0), P(disc(.05, 12), .03, "g_warm", b=0)
        for x, z in ((-.155, -.04), (0, -.04), (-.155+.1, .04), (.1, .04)):          # the glass is cut
            B((x+.02, -.083, .857+z*.9), (.006, .006, .08), "vsteelL", 0, (0, 45 if z > 0 else -45, 0))
        st = "vsteelD:bare"
        C((-.49, .02, .56), .035, .08, st, (0, 90, 0), .01, 8), T((-.54, .02, .53), .05, .014, st, UP, 10, 4)
        W(curve([(-.545, .02, .49), (-.6, .0, .38), (-.67, -.03, .2), (-.66, -.05, .05), (-.58, -.06, .06), (-.55, -.04, .22), (-.54, .0, .4), (-.535, .02, .49)], 3), .055, "vcone:leather", section=FLATS(.24), angle=40)
        # the side of whoever takes the picture
        R((0, .27, .3), (.62, .03, .28), g, .04, .01, seg=2), B((.03, .29, .56), (.24, .05, .13), k, .02), B((.03, .315, .56), (.16, .012, .08), "vnavy:gloss", 0)
        with at((-.33, .265, .55), (-90, 0, 0)):
            lathe([(.075, 0), (.075, .02), (.06, .03), (0, .03)], ["vsteel:bare", "vsteel:bare", "vcream"], n=12), P(rect(.012, .05, 0, .02), .006, "vred", (0, 0, .03), b=0)
        for x in (-.26, .26):
            C((x, .29, .44), .018, .02, st, UP, 0, 6)


def bag(rim, tip, rows, turns, r, m, n=16):
    """A net between a rim and its end: threads that cross, winding both ways."""
    for s in (-1, 1):
        for i in range(n):
            pts = []
            for k in range(rows+1):
                t = k/rows
                pts.append(rim(360*(i+s*turns*t)/n, t))
            W(pts, r, m, 3, caps=False)
    if tip:
        ball(tip, r*2.2, m, n=6)


def net():
    hy, rx, ry, z = .86, .56, .62, .61
    W(oval(rx, ry, 26, z, (0, hy)), .052, ORANGE, 7, closed=True)
    W([(.54*cos(rad(a)), hy+.6*sin(rad(a)), z-.045) for a in range(0, 360, 20)], .03, CORD, 5, closed=True)
    def thread(a, t):
        q = 1-.16*t-.5*t**3
        return ((rx-.01)*q*cos(rad(a)), hy+(ry-.01)*q*sin(rad(a))-.22*t*t, z-.03-.56*t**.8)
    bag(thread, None, 5, 2.1, .0125, CORD, 15)
    W(oval((rx-.01)*.34, (ry-.01)*.34, 14, z-.59, (0, hy-.22)), .016, CORD, 4, closed=True)
    for a in (0, 60, 120):
        c, q = (cos(rad(a))*.2, sin(rad(a))*.21), .012
        W([(c[0], hy-.22+c[1], z-.59), (-c[0], hy-.22-c[1], z-.59)], q, CORD, 3)
    with at((0, 0, z), (90, 0, 0)):                                                  # Z runs towards the hand now
        st = "vsteelD:bare"
        lathe([(0, -.24), (.05, -.23), (.07, -.16), (.075, -.02), (.06, 0)], st, n=12), T((0, 0, -.15), .072, .014, st, n=12, k=4)
        lathe([(.058, 0), (.058, 1.1)], ORANGE, n=12)
        lathe([(.06, .4), (.085, .41), (.085, .56), (.06, .57)], "viron:rubber", n=12)
        grip = [(.06, .98)]
        for i in range(6):
            grip += [(.092, .99+.07*i), (.092, 1.04+.07*i), (.08, 1.05+.07*i)]
        lathe(grip+[(.092, 1.41)], "viron:rubber", n=12), lathe([(.092, 1.41), (.1, 1.43), (.1, 1.47), (.07, 1.5), (0, 1.51)], ORANGE, n=12)


def cast():
    R0, h, c = 1.72, .98, CORD
    W(oval(R0, R0, 36, .08), .075, ORANGE, 7, closed=True)
    def up(x, y):                                                                    # somebody is standing up in the middle
        q = min(1, (x*x+y*y)**.5/R0)
        return .09+h*(1-q)**1.7+.035*sin(x*5+y*3)*sin(pi*q)
    n = 3
    for i in range(-n, n+1):
        o = i*R0/(n+.5)
        l = (R0*R0-o*o)**.5
        k = 2*max(2, round(l/R0*4))
        for s in (0, 1):
            p = [(o*(1-.12*(1-abs(2*j/k-1))), l*(2*j/k-1)) for j in range(k+1)]
            p = [(a, b_) if s == 0 else (b_, a) for a, b_ in p]
            W([(a, b_, up(a, b_)) for a, b_ in p], .044, c, 4, caps=False)
    ball((0, 0, up(0, 0)), .07, c, n=7)
    for i in range(6):                                                               # weights keep it down
        with at(rot=(0, 0, 60*i)):
            for k in (-.045, .045):
                T((k, -R0, .085), .1, .034, c, (0, 90, 0), 10, 4)
            T((0, -R0-.1, .16), .05, .018, "vsteelD:bare", (0, 90, 0), 10, 4)
            ball((0, -R0-.16, .135), .135, "vsteelD:bare", n=12)


def whistle():
    b_ = BRASS
    cx, cz, r, d = .0, .25, .22, .3
    with at((0, d/2, 0), UP):                                                        # outline in XZ
        out = arcpts(r, 160, -148, 18, (cx, cz))+[(-.1, .075), (-.4, .015), (-.445, .045), (-.45, .17), (-.43, .19), (-.2, .3)]
        plate(out, d, b_, b=.022, seg=2)
    for s in (-1, 1):
        with at((cx, s*d/2, cz), (90*-s, 0, 0)):
            T((0, 0, .0), .155, .014, b_, n=20, k=4), lathe([(.15, -.01), (.13, .012), (0, .016)], b_, n=16)
    # the slot on the slope, and the mouth
    t = -degrees(math.atan2(.11, .23))
    with at((-.22, 0, .295), (0, t, 0)):
        B((0, 0, -.004), (.15, .22, .02), "vink", 0), B((-.085, 0, .004), (.03, .26, .03), b_, .008)
        for s in (-1, 1):
            B((0, s*.115, .004), (.2, .03, .028), b_, .008)
    B((-.449, 0, .1), (.012, .2, .07), "vink", 0)
    for z in (.047, .153):
        B((-.44, 0, z), (.05, .3, .03), b_, .01)
    T((-.02, 0, .505), .055, .022, b_, UP, 12, 5), T((.05, 0, .55), .085, .015, "vsteel:bare", (70, 0, 0), 14, 5)
    W(curve([(.12, 0, .55), (.26, 0, .66), (.44, -.02, .63), (.52, -.06, .42), (.48, -.1, .16), (.38, -.12, .045), (.31, -.08, .1), (.31, 0, .3), (.26, .02, .5), (.12, .01, .55)], 3), .045, "vyellow:canvas", section=FLATS(.22), angle=40)


def lunchbox():
    r, d = "vred:chipped", "vsteel:satin"
    X, Y, H = .74, .38, .4
    R((0, 0, 0), (2*X, 2*Y, .05), r, .08, .02), T((0, 0, .02), .01, .005, r, n=6, k=3)
    wall = lambda i, z: [(x, y, z) for x, y in soft([(-X+i, -Y+i), (X-i, -Y+i), (X-i, Y-i), (-X+i, Y-i)], .1, 3, True)]
    ring_ = [wall(.0, .03), wall(0, H), wall(.012, H+.02), wall(.045, H+.02), wall(.05, H), wall(.05, .07)]
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in q] for q in ring_]
    n = len(rows[0])
    for k, (a, b_) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i])).material_index = 0 if k < 3 else 1
    bm.faces.new(rows[-1]).material_index = 1
    emit(bm, [r, d], 40)
    for x in (-.235, .235):
        B((x, 0, .2), (.025, 2*Y-.1, .26), d, .006)
    for i, x in enumerate((-.47, 0, .47)):                                           # three snacks
        with at((x, -.04, .32), (16, 0, 25*i), 1.12):
            if i == 0:
                lathe([(0, -.05), (.15, -.05), (.185, 0), (.17, .05), (.1, .075), (0, .08)], "vamber:food", n=14)
                for k in range(8):
                    a = k*2.4
                    q = .03+.017*k
                    ico((q*cos(a), q*sin(a), .078-q*.12), (.026, .024, .02), "vdark", 1)
            elif i == 1:
                T((0, 0, 0), .115, .07, "vamber:food", n=16, k=7)
                lathe([(.05, .03), (.075, .07), (.12, .085), (.165, .068), (.185, .025)], "vpink:gloss", n=16)
                for k in range(10):
                    a = 36*k
                    B(((.1+.03*(k % 2))*cos(rad(a)), (.1+.03*(k % 2))*sin(rad(a)), .086), (.035, .012, .01), ("vaqua", "vyellow", "vwhite")[k % 3], 0, (0, 0, a*2.3))
            else:
                lathe([(0, -.06), (.15, -.06), (.185, -.01), (.16, .06), (.1, .1), (0, .115)], "vamber:food", n=14)
                for k in range(9):
                    a = k*2.4
                    q = .03+.013*k
                    ico((q*cos(a), q*sin(a), .118-q*q*2.6), (.018, .01, .008), "vcream", 1)
    with at((0, Y-.01, H+.02), (-14, 0, 0)):                                         # the lid leans back
        t = .16
        with at((0, .0, 0), UP):
            lid = soft([(-X, 0), (X, 0), (X, .6), (-X, .6)], .1, 3, True)
            plate(lid, .03, r, (0, 0, -t), b=.012, seg=1)
            L = lambda i, z: [(x*(1-i/X), .3+(y-.3)*(1-i/.3), z) for x, y in lid]
            bm = bmesh.new()
            rows = [[bm.verts.new(p) for p in q] for q in (L(0, -t+.02), L(0, 0), L(.012, .015), L(.04, .015), L(.045, 0), L(.045, -t+.05))]
            for k, (a, b_) in enumerate(zip(rows, rows[1:])):
                for i in range(len(a)):
                    bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i])).material_index = 0 if k < 3 else 1
            bm.faces.new(rows[-1]).material_index = 1
            emit(bm, [r, d], 40)
        st = "vsteelD:bare"
        for x in (-.15, .15):
            B((x, .07, .61), (.07, .07, .05), st, .012)
        W(soft([(-.15, .07, .62), (-.15, .07, .7), (.15, .07, .7), (.15, .07, .62)], .05, 2), .022, st, 6)
    for x in (-.5, .5):
        C((x, Y+.0, H+.015), .03, .2, "vsteelD:bare", (0, 90, 0), .006, 8)
    B((0, -Y-.012, .3), (.16, .03, .17), "vsteel:bare", .012), B((0, -Y-.035, .33), (.1, .03, .1), "vsteelD:bare", .012), T((0, -Y-.03, .24), .035, .01, "vsteel:bare", (70, 0, 0), 10, 4)
    B((-.45, -Y-.002, .2), (.3, .014, .15), "vcream:paper", .004, (0, 4, 0))         # whose it is
    for x, z in ((-.5, .22), (-.4, .22)):
        ball((x, -Y-.01, z), (.013, .006, .018), "vink", n=6)
    W([(-.51, -Y-.012, .18), (-.45, -Y-.012, .155), (-.39, -Y-.012, .18)], .007, "vink", 3)


def basket():
    w, n, rows = "vwicker:straw", 14, 6
    q = "vblue2D:cloth"
    with at(scale=(1.32, 1, 1)):
        r0, h = .42, .098
        lathe([(0, 0), (r0+.01, 0), (r0+.03, .03), (r0, .06), (r0-.02, .06), (r0+.07, .62)], ["vamberD:straw"]*5, n=16)
        for i in range(2*n):                                                         # the upright canes
            a = 180*i/n
            if i % 2 == 0:
                c, s = cos(rad(a)), sin(rad(a))
                W([((r0+.012)*c, (r0+.012)*s, .05), ((r0+.115)*c, (r0+.115)*s, .64)], .042, w, section=[(-1, -.35), (1, -.35), (1, .35), (-1, .35)], angle=30)
        for j in range(rows):                                                        # and the ones that go over and under them
            z = .085+h*j
            W([((r0+.022+.017*j+(.04 if (i//2+j) % 2 and i % 2 == 0 else .024 if i % 2 else 0))*cos(rad(180*i/n)), (r0+.022+.017*j+(.04 if (i//2+j) % 2 and i % 2 == 0 else .024 if i % 2 else 0))*sin(rad(180*i/n)), z) for i in range(2*n)], .042, w, section=[(-.32, -1), (.32, -1), (.32, 1), (-.32, 1)], closed=True, angle=40)
        def fold(a, i, r, z):                                                        # padded cloth, tied down, in soft folds
            c = abs(sin(rad(a*4)))**.6
            return (r+(.055*c if i < 6 else -.045*c), z+(.035*c if 2 <= i <= 5 else 0))
        spun([(.55, .56), (.595, .59), (.61, .68), (.6, .76), (.56, .8), (.505, .79), (.47, .72), (.45, .5), (.41, .22), (0, .2)], q, fold, 24, angle=50)
        for a in range(0, 360, 45):                                                 # seams
            c, e = cos(rad(a)), sin(rad(a))
            W([(r*c, r*e, z) for r, z in ((.598, .585), (.618, .68), (.607, .767), (.56, .81), (.5, .8), (.462, .72), (.445, .5))], .011, "vblue2E:cloth", 3, caps=False)
    for a in (-45, 45, 135, 225):
        c, s = cos(rad(a+(9 if a in (-45, 135) else -9))), sin(rad(a+(9 if a in (-45, 135) else -9)))
        W([(1.32*r*c, r*s, z) for r, z in ((.59, .53), (.645, .6), (.65, .72), (.6, .82), (.52, .835), (.46, .77))], .032, "vcream:cloth", section=FLATS(.3), angle=40)
    for s in (-1, 1):
        k = [(s*(.755+.05*sin((z-.6)*3)), y, z) for y, z in ((-.2, .56), (-.21, .8), (-.15, .98), (0, 1.05), (.15, .98), (.21, .8), (.2, .56))]
        W(curve(k, 2), .05, w, 7)
        for y in (-.205, .205):
            C((s*.775, y, .66), .068, .1, "vamberD:straw", (0, 5*s, 0), .02, 8)


def eye(c, r, hole, h, m, n=18, e=.022):
    """A flat ring lying in XY, from z 0 to h."""
    c = Vector(c)
    bm = bmesh.new()
    rows = [[bm.verts.new((c.x+q*cos(2*pi*i/n), c.y+q*sin(2*pi*i/n), z)) for i in range(n)] for q, z in ((r, e), (r, h-e), (r-e, h), (hole+e, h), (hole, h-e), (hole, e), (hole+e, 0), (r-e, 0))]
    for a, b_ in zip(rows, rows[1:]+rows[:1]):
        for i in range(n):
            bm.faces.new((a[i], a[(i+1) % n], b_[(i+1) % n], b_[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 50)


def wrench():
    y_, st = YEL, "vsteel:bare"
    with at((0, 0, .06)):
        eye((0, -.77), .19, .085, .18, y_, 18, .03)
        plate([(.12, -.62), (.185, -.72), (.19, -.76), (.09, -.68), (0, -.665), (-.09, -.68), (-.19, -.76), (-.185, -.72), (-.12, -.62), (-.13, -.3), (-.17, -.05), (-.27, .16), (-.31, .34), (-.2, .4), (.24, .4), (.27, .2), (.16, -.05), (.12, -.3)], .18, y_, b=.03, seg=1)
    with at((0, .3, 0), (0, 0, 14)):
        head = [(-.27, -.1), (.24, -.14), (.36, .02), (.44, .22), (.45, .42), (.38, .58), (.24, .68), (.09, .7), (.02, .66), (.07, .3), (.05, .2), (-.02, .16), (-.36, .13), (-.36, .02)]
        plate(soft(head, .05, 1, True), .27, st, (0, 0, .015), b=.035, seg=1)
        jaw = [(-.13, .13), (-.12, .3), (-.09, .56), (-.16, .6), (-.28, .52), (-.38, .38), (-.43, .22), (-.42, .1), (-.14, .08)]     # the one that slides
        plate(soft(jaw, .03, 1, True), .24, "vsteelL:bare", (0, 0, .03), b=.035, seg=1)
        B((-.08, .02, .15), (.32, .19, .25), "vink", .01)
        with at((-.08, .02, .19), (0, 90, 0)):                                       # the screw that moves it
            prof = []
            for i in range(5):
                prof += [(.085, -.14+.06*i), (.125, -.11+.06*i)]
            lathe([(0, -.15)]+prof+[(.085, .15), (0, .15)], "viron:bare", n=12)
    for z, up in ((.24, 1), (.06, -1)):                                              # rubber on both sides
        plate(soft([(-.1, -.56), (.1, -.56), (.13, -.12), (-.13, -.12)], .06, 2, True), .05, "viron:rubber", (0, 0, z-.02 if up > 0 else z-.03), b=.014, seg=1)
        for i in range(4):
            B((0, -.5+.105*i, z+.032 if up > 0 else z-.032), (.15+.012*i, .045, .02), "vink:rubber", .008)
    for x in (.13, -.13):
        C((x, .05, .15), .032, .2, "vsteelD:bare", b=.008, n=8)


def cover():
    q, g = "vslate:cloth", "vjadeL:cloth"
    X, D, H = .62, .5, .42
    loop = along([(x, 0, z) for x, z in soft([(-X, .04), (X, .04), (X, H), (-X, H)], .16, 4, True)])
    mid = Vector((0, 0, .23))
    def pos(u, v, k):
        p = loop(v)
        out = p-mid
        out = Vector((out.x*.2, 0, out.z)).normalized()
        e = 1-abs(2*u-1)
        return Vector((0, (2*u-1)*D, 0))+p+out*(.016*k*min(1, e*6))
    quilt(pos, 6, 20, q, 1.3, v_closed=True)
    rim = lambda i: soft([(-X+i, .045+i*.6), (X-i, .045+i*.6), (X-i, H-i*.6), (-X+i, H-i*.6)], .15, 3, True)
    for s in (-1, 1):
        F([(x, z) for x, z in rim(.03)], .02, "vink:cloth", (0, s*(D-.04)+(.02 if s > 0 else 0), 0), 0)
        W([(x, s*D, z) for x, z in rim(0)], .048, g, 6, closed=True)
        for i, z in enumerate((.145, .235, .325)):                                   # the layers inside
            W([(-X+(.05 if i % 2 else .1), s*D, z), (-.2, s*(D+.012), z+.012), (.2, s*(D+.012), z-.004), (X-(.1 if i % 2 else .05), s*D, z)], .046, q if i == 1 else g, 5)
    w = "vfeltT:canvas"
    for x in (-.29, .29):
        band = soft([(-D-.055, .0), (D+.055, .0), (D+.055, H+.045), (-D-.055, H+.045)], .15, 4, True)
        W([(x, y, max(.012, z)) for y, z in band], .062, w, section=[(-.2, -1), (.2, -1), (.2, 1), (-.2, 1)], closed=True, angle=40)
        with at((x, -.2, H+.045)):
            R((0, 0, 0), (.18, .2, .05), "vink:plastic", .03, .012, seg=2), B((0, 0, .055), (.09, .1, .02), "viron:plastic", .006), B((0, .16, .02), (.16, .06, .035), "vink:plastic", .008)


def cover_on():
    """Hollow: a parcel of 2.2 x 2 x 2.2 fits inside. Its middle is 1.12 above the floor."""
    q, g = "vslate:cloth", "vjadeP:cloth"
    X, z0, top = 1.2, 1.3, 2.42
    rim = soft([(-X, -X), (X, -X), (X, X), (-X, X)], .34, 3, True)
    loop = along([(x, y, 0) for x, y in rim])
    prof = [(1, .12), (1.025, .6), (1.01, 1.0)]+[(max(.0, cos(rad(a)))**.62, z0+(top-z0)*sin(rad(a))**.62) for a in range(0, 91, 9)]
    line = along([(s, z, 0) for s, z in prof], False)
    def pos(u, v, k):
        p, l = loop(u), line(v)
        n = Vector((p.x, p.y, 0)).normalized()
        e = line(min(1, v+.02))-line(max(0, v-.02))
        out = (n*e.y+Vector((0, 0, -e.x))).normalized()
        return Vector((p.x*l.x, p.y*l.x, l.y))+out*(.05*k)*min(1, l.x*4)
    rows, cols = 6, 28
    bm = bmesh.new()                                                                 # padding with a light zigzag seam
    nv = 3*rows+1
    def put(i, j):
        v = (j//3+(0, .055, .945)[j % 3])/rows+(.55 if i % 2 else -.55)/rows*min(1, 2*min(j, 3*rows-j)/3)
        return bm.verts.new(pos(i/cols, min(1, max(0, v)), 1 if j % 3 else .2))
    V = [[put(i, j) for j in range(nv)] for i in range(cols)]
    for i in range(cols):
        for j in range(3*rows):
            bm.faces.new((V[i][j], V[(i+1) % cols][j], V[(i+1) % cols][j+1], V[i][j+1])).material_index = 0 if j % 3 == 1 or j > 3*rows-5 else 1
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [q, "vstitch:cloth"], 50)
    W([(x*1.03, y*1.03, .1) for x, y in rim], .11, g, 6, closed=True)
    for s in (-1, 1):
        x = .52*s
        side = [(z, X*k+.07) for k, z in prof if k > .5]
        path_ = [(x, -y, z) for z, y in side]+[(x, 0, top+.04)]+[(x, y, z) for z, y in side[::-1]]
        W(path_, .11, "vfeltT:canvas", section=[(-.2, -1), (.2, -1), (.2, 1), (-.2, 1)], angle=40)
        with at((x, -X-.13, 1.08), UP):
            plate(soft(rect(.36, .24, 0, -.16), .03, 1, True), .08, "vink:plastic", b=.015, seg=1), plate(soft(rect(.36, .24, 0, .16), .03, 1, True), .08, "vink:plastic", b=.015, seg=1), B((0, 0, .05), (.2, .18, .07), "viron:plastic", .012)
    z = top+.34                                                                      # the bobble, tied out of wool
    ball((0, 0, z), .32, g, n=10)
    for i in range(46):
        e = math.asin(1-2*(i+.5)/46)
        a = i*137.5
        if degrees(e) < -62:
            continue
        with at(sp((0, 0, z), .29, a, degrees(e)), (90-degrees(e), 0, a)):
            lathe([(.085, 0), (.07, .09), (0, .135)], g if i % 3 else "vjadeL:cloth", n=5, angle=80)


def horn():
    r, w, st = "vred:chipped", "vwhite:chipped", "vsteelD:bare"
    lathe([(0, 0), (.24, 0), (.27, .02), (.275, .05), (.25, .08)], st, n=22), lathe([(.25, .06), (.25, .78)], w, n=22, start=90/11)
    lathe([(.25, .77), (.275, .79), (.27, .83), (.22, .87), (.16, .9), (.13, .93), (.13, .97), (0, .97)], st, n=22)
    bm = bmesh.new()                                                                 # a broad stripe that winds up the can
    rows = []
    for k in range(23):
        a, h = rad(360*k/22+90), .07+.5*k/22
        rows.append([bm.verts.new((q*cos(a), q*sin(a), h+e)) for q, e in ((.246, -.004), (.256, 0), (.256, .19), (.246, .194))])
    for p, q in zip(rows, rows[1:]):
        for k in range(3):
            bm.faces.new((p[k], q[k], q[k+1], p[k+1]))
    emit(bm, r, 60)
    with at((0, 0, .97)):
        lathe([(.1, 0), (.12, .02), (.12, .3), (.1, .32)], r, n=14), lathe([(.07, .31), (.07, .38), (.16, .39), (.18, .42), (.18, .48), (.15, .5), (0, .5)], r, n=14)
    with at((0, 0, 1.15), (-90, 0, 0)):                                              # Z points away from the hand
        lathe([(.12, -.17), (.12, -.13), (.1, -.12), (.1, .1)], r, n=12), lathe([(0, -.17), (.12, -.17)], st, n=12)
        lathe([(.1, .1), (.12, .11), (.12, .17), (.1, .18)], "vgoldD:gilt", n=14)
        out = [(.075, .16), (.085, .3), (.115, .45), (.18, .58), (.28, .68), (.35, .72)]
        lathe(out+[(.365, .735), (.35, .75)], r, n=24, angle=60)
        lathe([(.35, .75), (.27, .7), (.17, .6), (.1, .46), (.06, .35), (0, .34)][::-1], ["vink", "vwine:chipped", r, r, r], n=24, angle=60, inside=True)


def key():
    b_ = BRASS
    z = .15
    with at((0, 0, z-.08)):
        for s in (-1, 1):                                                            # two ears with a hole each
            eye((s*.315, -.42), .265, .115, .16, b_, 20)
        plate([(-.14, -.56), (.14, -.56), (.11, -.4), (.13, -.22), (.1, -.17), (-.1, -.17), (-.13, -.22), (-.11, -.4)], .16, b_, b=.022, seg=1)
    with at((0, -.26, z), (-90, 0, 0)):                                              # the pipe, open at its end
        lathe([(0, 0), (.09, 0), (.14, .03), (.14, .1), (.115, .13), (.115, .3), (.145, .32), (.145, .4), (.125, .42), (.125, .88), (.145, .9), (.15, .96), (.125, .98), (.09, .98), (.08, .95), (.08, .8), (0, .8)], [b_]*14+["vbrassD:gilt", "vink"], n=18)
    for i in range(3):
        T((0, .07+.05*i, z), .122, .032, "vred:cloth", (90, 0, 0), 12, 4)
    for s, l, w in ((-1, .5, .15), (1, .44, .14)):
        rows = []
        for t in (0, .2, .4, .6, .8, 1):
            c = Vector((s*(.06+t*l*.8), .12+t*l*(.55 if s < 0 else .2), .29-.2*t+.035*sin(t*8)))
            d = Vector((-.4*s, .9, 0))*(w*(.35+.65*t)/2)
            rows.append([tuple(c-d), tuple(c+(Vector((-s*.05, 0, 0)) if t == 1 else Vector())), tuple(c+d)])
        sheet(rows, "vred:cloth", .02)
        T((s*.09, .12, .3), .06, .028, "vred:cloth", (70, 0, 40*s), 10, 4)
    ico((0, .12, .3), (.06, .05, .045), "vred:cloth", 1)


def detector():
    g, k, st = JADE, "vink:rubber", "vsteelD:bare"
    R((-.17, .06, 0), (.36, .4, .07), k, .1, .025)                                   # it stands on its handle
    with at((-.16, .06, .05), (0, 5, 0)):
        R((0, 0, 0), (.32, .36, .56), g, .1, .02)
        R((.13, 0, .05), (.14, .28, .44), k, .06, .03)                               # ribs for the fingers
        for i in range(4):
            R((.18, 0, .075+.1*i), (.1, .3, .07), k, .04, .025, seg=2)
    R((0, .02, .54), (.86, .46, .5), g, .1, .05)
    for x in (-1, 1):
        for z in (.61, .97):
            C((x*.36, -.205, z), .026, .02, st, UP, .006, 6)
    with at((0, -.2, .79), UP):                                                      # the dial looks at whoever holds it
        half = [(-.3, -.12), (.3, -.12)]+arcpts(.3, 0, 180, 12, (0, -.1))
        plate([(x*1.12, y*1.12+.0) for x, y in half], .04, "viron:satin", b=.012, seg=1), plate(half, .044, "vcream:gloss", b=0)
        for i in range(7):
            a = 20+140*i/6
            P(limb((.2*cos(rad(a)), -.1+.2*sin(rad(a))), (.26*cos(rad(a)), -.1+.26*sin(rad(a))), .008 if i < 5 else .012, None, 1), .004, "vink" if i < 5 else "vred", (0, 0, .044), b=0)
        P([(-.012, -.1), (.012, -.1), (.165, .085), (.158, .09)], .01, "vred", (0, 0, .046), b=0), C((0, -.1, .055), .035, .03, "vink", b=.008, n=10)
    with at((-.43, .02, .8), (0, -90, 0)):
        lathe([(.12, 0), (.12, .02), (.1, .03), (.1, .1), (.08, .115), (0, .115)], k, n=14)
    with at((-.2, .02, 1.03)):
        lathe([(.13, 0), (.13, .03), (.11, .05), (.1, .05)], st, n=14), lathe([(.105, .04), (.105, .13), (.08, .19), (.04, .22), (0, .225)], "vred:gloss", n=16, angle=70), ico((-.035, -.075, .15), (.016, .012, .03), "vwhite:gloss", 1)
    with at((.24, .02, 1.03)):
        lathe([(.09, 0), (.09, .04), (.045, .06), (.04, .2)], st, n=10), ball((0, 0, .21), .055, st, n=8)
        with at((0, 0, .24), (30, 24, 0), 1.15):
            lathe([(.05, 0), (.14, .035), (.21, .1), (.235, .17), (.25, .175), (.245, .19)], "vsteel:bare", n=20), lathe([(0, .05), (.1, .065), (.18, .115), (.23, .185)], "vsteel:bare", n=20, inside=False)
            W([(0, 0, .05), (0, 0, .24)], .013, st, 5), ball((0, 0, .25), .03, st, n=7)


def stick_():
    z = .315
    cols = ["vmagenta:cloth", "vyellow:cloth", "vpurple:cloth"]
    with at((0, 0, z), (-90, 0, 0)):                                                 # Z points away from the hand
        lathe([(0, -1.5), (.09, -1.49), (.13, -1.45), (.13, -1.36), (.1, -1.29), (.085, -.62), (.095, -.46)], "vamber:wood", n=12)
        prof = [(.09, -.42), (.17, -.36), (.22, -.22), (.25, 0), (.275, .3), (.29, .6), (.295, .95), (.28, 1.2), (.24, 1.36), (.15, 1.46), (0, 1.5)]
        zs, n = along([(r, 0, h) for r, h in prof], False), 18
        rows = []
        bm = bmesh.new()
        m = 26
        for j in range(m+1):                                                         # strips of paper wound around soft padding
            p = zs(j/m)
            rows.append([bm.verts.new(((p.x+.014*sin(rad(60*i)+j*2.1)*min(1, p.x*8))*cos(rad(20*i)), (p.x+.014*sin(rad(60*i)+j*2.1)*min(1, p.x*8))*sin(rad(20*i)), p.z+.05*sin(rad(20*i))*min(1, p.x*6))) for i in range(n)])
        for j in range(m):
            for i in range(n):
                f = bm.faces.new((rows[j][i], rows[j][(i+1) % n], rows[j+1][(i+1) % n], rows[j+1][i]))
                f.material_index = int((j+.5)//4.4) % 3
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0008)
        emit(bm, cols, 70)
        for k in range(1, 6):                                                        # the edge of each strip
            p = zs(min(1, k*4.4/m))
            W([((p.x+.01)*cos(rad(20*i)), (p.x+.01)*sin(rad(20*i)), p.z+.05*sin(rad(20*i))) for i in range(18)], .014, cols[k % 3], 4, closed=True)
        for i in range(4):
            T((0, 0, -.56+.045*i), .1, .03, "vcream:cloth", n=12, k=4)
    W(curve([(0, -.55, .33), (.12, -.62, .3), (.17, -.85, .2), (.08, -1.0, .15), (.02, -.85, .2), (.05, -.62, .3), (0, -.52, .33)], 3), .02, "vpurple:cloth", 5)


def prism():
    b_ = BRASS
    lathe([(0, 0), (.15, 0), (.17, .025), (.17, .06), (.13, .09), (.1, .1)], b_, n=18)
    lathe([(.1, .09), (.12, .14), (.145, .24), (.13, .36), (.095, .43)], "vwine:gloss", n=16)
    lathe([(.095, .42), (.125, .44), (.125, .48), (.09, .5), (.085, .56), (.1, .58)], b_, n=16)
    B((0, 0, .6), (.98, .13, .08), b_, .02)
    for s in (-1, 1):
        B((s*.46, 0, .74), (.06, .12, .32), b_, .02)
        with at((s*.46, 0, .87), (0, 90*s, 0)):
            lathe([(0, -.045), (.075, -.045), (.075, .035), (.045, .045), (.045, .06), (.07, .07), (.07, .1), (0, .11)], b_, n=12)
    # cut glass: every side throws another colour
    tri, d = [(-.42, .67), (.42, .67), (0, 1.4)], .17
    c = (0, .91)
    shr = lambda p, k: (c[0]+(p[0]-c[0])*k, c[1]+(p[1]-c[1])*k)
    cols = ["vglassC:gloss", "vglassL:gloss", "vice:gloss", "vpink3:gloss", "vmintL:gloss", "vbutter:gloss", "vglassL:gloss"]
    bm = bmesh.new()
    face = lambda pts, i: setattr(bm.faces.new([bm.verts.new(p) for p in pts]), "material_index", i)
    for s in (-1, 1):
        inner, outer = [shr(p, .9) for p in tri], tri
        for i in range(3):
            j = (i+1) % 3
            face([(outer[i][0], s*(d-.05), outer[i][1]), (outer[j][0], s*(d-.05), outer[j][1]), (inner[j][0], s*d, inner[j][1]), (inner[i][0], s*d, inner[i][1])][::s], (2, 0, 3)[i])
        cut = [inner[0], inner[1], inner[2]]                                         # light breaks into a fan of colours inside
        a, b2, top = cut
        L = lambda p, q, t: (p[0]+(q[0]-p[0])*t, p[1]+(q[1]-p[1])*t)
        start = L(a, top, .45)
        fan = [top, L(top, b2, .3), L(top, b2, .45), L(top, b2, .58), L(top, b2, .7), L(top, b2, .82), b2, a]
        for i, (p, q) in enumerate(zip(fan, fan[1:])):
            face([(start[0], s*d, start[1]), (q[0], s*d, q[1]), (p[0], s*d, p[1])][::s], (0, 3, 5, 4, 0, 1, 2)[i])
    for i in range(3):
        j = (i+1) % 3
        p, q = tri[i], tri[j]
        face([(p[0], -(d-.05), p[1]), (p[0], d-.05, p[1]), (q[0], d-.05, q[1]), (q[0], -(d-.05), q[1])], (2, 6, 1)[i])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, cols, 5)
    for s in (-1, 1):                                                                # held by its corners
        C((s*.4, 0, .71), .05, .12, b_, (0, 90, 0), .01, 8)
    W([(-.4, 0, .66), (0, 0, .64), (.4, 0, .66)], .03, b_, 5)


def rack():
    y_, st = YEL, "vsteelD:bare"
    X, D, H = 1.7, .42, 2.2
    B((0, D-.12, 1.32), (2*X-.3, .1, 1.5), y_, .02, seg=1)                           # the panel
    for s in (-1, 1):
        x = s*(X-.16)
        B((x, D-.12, 1.1), (.24, .2, 2.0), y_, .035, seg=2)
        plate([(-D-.02, 0), (D+.02, 0), (D+.02, .13), (D-.02, .17), (D-.03, .66), (D-.24, .66), (D-.27, .24), (-D-.02, .13)], .2, y_, (x-.1, 0, 0), SIDE, b=.022, seg=1)
        for y, z in ((D-.13, .3), (D-.13, .56)):                                     # bolted to its feet
            with at((x+s*.1, y, z), (0, 90*s, 0)):
                lathe([(.055, 0), (.05, .03), (.025, .045), (0, .05)], st, n=9)
        for z in (.34, .58):
            with at((x, D-.23 if z > .5 else D-.25, z), UP):
                lathe([(.05, 0), (.045, .03), (.02, .045), (0, .05)], st, n=9)
    B((0, 0, H-.06), (2*X, 2*D, .12), y_, .03, seg=1)                                # the tray with a low rim in front and a high one behind
    B((0, D-.03, H+.06), (2*X, .07, .24), y_, .02), B((0, -D+.03, H+.005), (2*X, .07, .11), y_, .02)
    for s in (-1, 1):
        plate([(-D, -.12), (D, -.12), (D, .18), (D-.12, .18), (-D+.3, .06), (-D, .06)], .07, y_, (s*(X-.035)-.035, 0, H), SIDE, b=.014, seg=1)
    for x in (-.95, 0, .95):
        with at((x, D-.17, 1.0), UP):
            lathe([(.13, 0), (.13, .02), (.1, .04), (0, .045)], st, n=14)
            W(curve([(0, .0, .03), (0, .1, .1), (0, .19, .17)], 2), .032, st, 6), ball((0, .23, .19), .085, st, n=10)
            W(curve([(0, -.0, .03), (0, -.12, .07), (0, -.2, .17), (0, -.13, .27), (0, -.06, .27)], 2), .032, st, 6)
            for y in (-.08, .08):
                C((y, .0, .04), .018, .02, "vink", b=0, n=6)
    with at((0, D-.17, 1.62), UP):                                                   # its sign
        plate(soft(rect(2.3, .5), .05, 2, True), .03, "vcream:chipped", b=.01, seg=1)
        for x in (-1.07, 1.07):
            for y in (-.17, .17):
                lathe([(.035, .03), (.03, .045), (0, .05)], st, (x, y, 0), n=8)
    text("PLEASE RETURN", (0, D-.205, 1.62), .25, "vink:paint", depth=.005, fine=1)


def frame():
    w = "vframe:wood"
    with at(rot=AWAY):                                                               # it looks at the room with its other side
        X, Z, y0 = 1.7, 1.3, -.1
        with at((0, 0, 1.55)):
            B((0, .05, 0), (2*X, .06, 2*Z), "vcream:paper", 0)                       # the picture is drawn on top of this
            inn, mid, out = (X-.13, Z-.12), (X-.03, Z-.02), (X+.27, Z+.27)
            sq = lambda p, y: [(-p[0], y, -p[1]), (p[0], y, -p[1]), (p[0], y, p[1]), (-p[0], y, p[1])]
            bm = bmesh.new()
            rows = [[bm.verts.new(q) for q in sq(*r)] for r in ((inn, .03), (inn, y0+.02), (mid, y0-.02), (mid, y0-.07), ((X, Z), y0-.1), ((X+.24, Z+.24), y0-.1), (out, y0-.07), (out, .1), (inn, .1))]
            for a, b_ in zip(rows, rows[1:]):
                for i in range(4):
                    bm.faces.new((a[i], a[(i+1) % 4], b_[(i+1) % 4], b_[i])).material_index = 1 if a is rows[0] or a is rows[1] else 0
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            emit(bm, [w, "vdark:wood"], 20)
            for sx in (-1, 1):
                for sz in (-1, 1):
                    B((sx*(X+.03), y0-.103, sz*(Z+.03)), (.012, .006, .36), "vink", 0, (0, 45*sx*sz, 0))         # where its sides meet
                    with at((sx*(X+.3), y0-.085, sz*(Z+.3)), scale=(sx, 1, sz)):
                        F([(-.62, 0), (-.06, 0), (0, -.06), (0, -.62), (-.24, -.62), (-.3, -.42), (-.42, -.3), (-.62, -.24)], .07, BRASS, (0, 0, 0), .018)
                        B((-.25, .1, -.0), (.5, .22, .02), BRASS, .006), B((0, .1, -.25), (.02, .22, .5), BRASS, .006)
                    with at((sx*(X+.12), y0-.15, sz*(Z+.12)), UP):
                        lathe([(.07, 0), (.06, .03), (.03, .05), (0, .055)], "vbrassD:gilt", n=12)
            with at((0, y0-.09, Z+.2), UP):                                          # first prize
                r = .36
                for s in (-1, 1):
                    P([(s*.02, -.2), (s*.2, -.28), (s*.3, -.66), (s*.2, -.6), (s*.1, -.7)][::s], .03, "vred:cloth", (0, 0, .01), b=0)
                n = 20
                spun([(r*.55, .09), (r, .07), (r, .02), (r*.5, .0)][::-1], "vred:cloth", lambda a, i, q, z: (q*(1-.07*(round(a/9) % 2)*(i in (1, 2))), z+(.03 if round(a/9) % 2 else 0)*(i in (1, 2))), 40, angle=30)
                lathe([(.21, .08), (.225, .1), (.225, .13), (.19, .145), (.17, .12), (0, .12)], GOLD, n=22, angle=40)
                bm = bmesh.new()
                pts = star(5, .155, .065)
                c, rim_ = bm.verts.new((0, 0, .175)), [bm.verts.new((a, b_, .12)) for a, b_ in pts]
                for i in range(10):
                    bm.faces.new((c, rim_[i], rim_[(i+1) % 10]))
                emit(bm, "vhoney:gilt", 1)
            F([(a*1.0, b_) for a, b_ in [(-.62, .07), (-.55, .13), (.55, .13), (.62, .07), (.62, -.07), (.55, -.13), (-.55, -.13), (-.62, -.07)]], .05, BRASS, (0, y0-.09, -Z-.07), .012)
            for x in (-.52, .52):
                with at((x, y0-.135, -Z-.07), UP):
                    lathe([(.035, 0), (.03, .02), (0, .03)], "vbrassD:gilt", n=8)


def pen():
    """The red pen of the contracts: a marker as thick as a thumb. It lies on its cap and its grip, and its tip points away from the hand.
    The chips, the seal and the light on it are painted by red_pen in ../decor/brush.py."""
    r, st, ink = "vredP:chipped", "vgunm:bare", "vblood:gloss"
    with at((0, 0, .215)):
        with at(rot=(-90, 0, 0)):                                                    # Z points to the tip, -Y up
            lathe([(0, -.8), (.13, -.8), (.182, -.782), (.206, -.745), (.212, -.7), (.212, -.4)], r, n=22)
            lathe([(.2, -.405), (.224, -.402), (.228, -.39), (.228, -.36), (.224, -.348), (.18, -.345)], BRASS, n=22)
            lathe([(.185, -.35), (.185, .2)], r, n=22)
            lathe([(.184, -.2), (.19, -.199), (.19, .076), (.184, .077)], "vcream:paper", n=22)
            grip = [(.18, .185)]
            for i in range(3):
                grip += [(.208-.012*i, .2+.085*i), (.208-.012*i, .255+.085*i), (.178-.012*i, .27+.085*i)]
            lathe(grip+[(.17, .45), (.118, .6), (.098, .6), (.09, .57)], "viron:rubber", n=20)
        # the felt is cut at a slant and soaked with ink
        plate([(.5, -.07), (.5, .07), (.655, .074), (.755, -.03), (.75, -.072)], .135, "vcrimson:cloth", (-.0675, 0, 0), SIDE, b=.012, seg=1)
        wet = [(.625, -.05), (.64, .05), (.65, .084), (.668, .082), (.79, -.045), (.786, -.09), (.74, -.1), (.69, -.07)]
        plate(wet, .156, ink, (-.078, 0, 0), SIDE, b=.03, seg=1)
        with at((.01, .768, -.205)):
            lathe([(0, 0), (.026, .008), (.036, .032), (.028, .062), (.016, .095), (.026, .14)], ink, n=10, angle=80)
        with at(rot=(0, -14, 0)):                                                    # the clip is riveted to the cap at one end and springs at the other
            clip = [(-.79, .15), (-.79, .27), (-.75, .315), (-.4, .285), (-.33, .262), (-.33, .205), (-.4, .205), (-.43, .235), (-.72, .262), (-.738, .25), (-.738, .15)]
            plate(clip, .11, st, (-.055, 0, 0), SIDE, b=.022, seg=1)
            lathe([(.042, 0), (.04, .018), (.024, .034), (0, .038)], st, (0, -.385, .28), n=10)


if __name__ == "__main__":
    models({"ToolCamera": camera, "ToolNet": net, "ToolNetCast": cast, "ToolWhistle": whistle, "ToolLunchbox": lunchbox, "ToolBasket": basket, "ToolWrench": wrench, "ToolCover": cover, "ToolCoverOn": cover_on,
            "ToolHorn": horn, "ToolKey": key, "ToolDetector": detector, "ToolStick": stick_, "ToolPrism": prism, "ToolRack": rack, "PhotoFrame": frame, "ToolPen": pen})
