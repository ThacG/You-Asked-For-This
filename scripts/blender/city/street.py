"""What stands on the pavements of the town, after assets/previews/Concept_City_Models1.png."""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
from town import *

GREEN, GREENL = "tgreen:coat", "tgreenL:coat"


def globe_lamp(x, y, z, k=1.):
    """A milk glass ball on a green post."""
    lathe([(.62*k, 0), (.62*k, .3*k), (.36*k, .5*k), (.24*k, 1*k), (.24*k, 2*k), (.42*k, 2.15*k), (.5*k, 2.5*k), (.3*k, 2.6*k)], GREEN, (x, y, z), n=9)
    ico((x, y, z+3.35*k), .92*k, GLOW, 2)


def subway():
    """Out of order since the opening. The way down ends in the dark, a hand's breadth above the pavement."""
    rnd.seed(1)
    top = 3.2
    for y, top_ in ((-4.5, 2.1), (4.5, top)):             # walls around the opening, low at the front so that one looks in
        for i in range(5):
            box((-6.4+i*3.2, y, top_/2), (3.12, .95, top_), (STONE, STONEB, STONE, STONEC)[(i+int(y)) % 4], .12, seg=1)
    box((-7.5, 0, top/2), (.95, 8, top), STONE, .1, seg=1), box((7.55, 0, .35), (.8, 8, .7), STONEB, .1, seg=1)
    # inside: tiles, stairs that get darker, the black end
    one([[(-7, 4.02, .05), (7.4, 4.02, .05)], [(-7, 4.02, top), (7.4, 4.02, top)]], "ttile:tiles")
    one([[(7.4, -4.02, .05), (-7, -4.02, .05)], [(7.4, -4.02, 2.05), (-7, -4.02, 2.05)]], "ttile:tiles")
    tones_ = ("tstoneC:sett", "tstone:sett", "tstoneD:sett", "tironL:sett", "tiron:sett", "tblack:sett", "tblack:sett", "tblack:sett")
    for i, m in enumerate(tones_):
        x, z = 6.3-i*1.35, .08+1.1*(1-i/7.3)
        box((x, 0, z/2), (1.42, 8, z), m, .04, seg=1)
        if i < 4:
            plank(x-.62, 0, z+.02, .14, 7.9, .06, "tamber:plastic" if i < 1 else IRON)
    box((-5.9, 0, 1.4), (1.8, 8, 2.8), "tblack:plastic", 0, seg=1)
    box((-5.6, 0, 3.0), (3, 8.4, .5), STONE, .08, seg=1)
    quad(-2.6, .8, 2.0, 2.6, 3.96, GLOW)
    sweep([(6.6, 3.4, 4.2), (6.6, 3.4, 4.3), (-3.9, 3.4, 1.5)], .1, "tgold:metal", 6), bar((6.6, 3.4, 2), (6.6, 3.4, 4.3), .14, "tgold:metal")
    # railing on three sides
    def rail(a, b, n):
        a, b = Vector(a), Vector(b)
        for z, w in ((.35, .24), (2.9, .3), (3.25, .46)):
            bar(a+Vector((0, 0, z)), b+Vector((0, 0, z)), w, GREEN, .24)
        for i in range(n):
            p = a+(b-a)*((i+.5)/n)
            bar(p+Vector((0, 0, .35)), p+Vector((0, 0, 2.9)), .24, GREENL if i % 2 else GREEN)
    rail((-7.4, 4.5, top), (7.4, 4.5, top), 15), rail((-7.5, -4.4, top), (-7.5, 4.4, top), 9)
    rail((7.4, 4.5, top), (7.4, .6, top), 4)
    for x, y in ((-7.4, -4.4), (7.4, -4.4), (-7.4, 4.5), (0, 4.5), (7.4, 4.5)):
        lamp_ = y < 0
        h = 4 if lamp_ else 3.7
        if lamp_:
            box((x, y, top/2), (1.5, 1.5, top), STONE, .12, seg=1)
        box((x, y, top+h/2-.1), (1.15, 1.15, h), GREEN, .12, seg=1)
        box((x, y, top+.35), (1.5, 1.5, .7), GREEN, .1, seg=1), box((x, y, top+h), (1.5, 1.5, .35), GREENL, .1, seg=1)
        if lamp_:
            globe_lamp(x, y, top+h+.15, 1.25)
        else:
            lathe([(.5, 0), (.35, .3), (.2, .4), (0, .6)], GREEN, (x, y, top+h+.15), n=8)


def shelter():
    """The next bus comes. That is a threat."""
    rnd.seed(2)
    G = "tgreenS:coat"
    for x in (-6.5, 6.5):
        for y in (-2.3, 2.3):
            box((x, y, 3.6), (.6, .6, 7.2), G, .07, seg=1), box((x, y, .22), (1, 1, .44), STONEB, .1, seg=1)
        plank(x, 0, 7.1, .4, 5, .42, G), plank(x, 0, 1, .22, 4.4, .26, G)
        one([[(x, -2.1, 1.1), (x, 2.1, 1.1)], [(x, -2.1, 6.9), (x, 2.1, 6.9)]], "glass"), one([[(x-.03, 2.1, 1.1), (x-.03, -2.1, 1.1)], [(x-.03, 2.1, 6.9), (x-.03, -2.1, 6.9)]], "glass")
        plate([(-2.9, 0), (2.9, 0)]+[(2.9*cos(rad(a)), 1.65*sin(rad(a))) for a in range(20, 161, 20)], .22, G, (x-.11, 0, 7.25), (90, 0, 90), 0)
    box((-6.5, 0, 4), (.36, 3.5, 5.2), G, .06, seg=1)      # a frame for a poster that nobody put in
    for s in sides2:
        with at((-6.5, 0, 0), (0, 0, 90*s)):
            quad(-1.5, 1.5, 1.7, 6.3, -.2, "tcream:paper")
    for x in (-2.2, 2.2):
        plank(x, 2.3, 3.9, .28, .28, 6.4, G)
    for y in (-2.4, 2.4):
        plank(0, y, 7.1, 13.4, .4, .5, G)
    plank(0, 2.3, 1, 13, .24, .26, G)
    one([[(-6.4, 2.3, 1.1), (6.4, 2.3, 1.1)], [(-6.4, 2.3, 6.9), (6.4, 2.3, 6.9)]], "glass"), one([[(6.4, 2.33, 1.1), (-6.4, 2.33, 1.1)], [(6.4, 2.33, 6.9), (-6.4, 2.33, 6.9)]], "glass")
    # the arched roof
    arc = [(3*cos(rad(a)), 7.2+1.72*sin(rad(a))) for a in np.linspace(180, 0, 9)]
    both([[(-7, y, z), (7, y, z)] for y, z in arc], "tglassR:shiny", 60, .06)
    for x in (-7, -2.33, 2.33, 7):
        sweep([(x, y*1.01, z+.03) for y, z in arc], .15, G, 5)
    for y, z in (arc[0], arc[4], arc[-1]):
        bar((-7.1, y, z), (7.1, y, z), .2, G)
    plank(0, 0, 7.2, 13, .3, .3, G), box((0, 0, 7.05), (7, .7, .24), G, 0, seg=1), box((0, 0, 6.9), (7.4, .8, .3), GLOW, 0, seg=1)
    # wooden bench
    for x in (-2.7, 2.9):
        plank(x, .75, 1, .26, 1.9, .24, IRON), bar((x, 0, 0), (x, .1, 1.8), .26, IRON), bar((x, 1.5, 0), (x, 1.8, 3.6), .26, IRON), plank(x, .8, 1.75, .26, 1.9, .2, IRON)
        bar((x, 0, 1.8), (x, .1, 2.6), .18, IRON), bar((x, .1, 2.6), (x, 1.6, 2.6), .2, IRON)
    for i in range(3):
        box((.1, .1+i*.56, 1.95), (7, .48, .22), "twoodL:planks", .05, seg=1), box((.1, 1.52+i*.09, 2.45+i*.5), (7, .2, .42), "twoodL:planks", .05, seg=1)


def call_box():
    """Somebody is always on the line. Do not ask who."""
    R_ = RED
    box((0, 0, .3), (4.5, 4.5, .6), REDD, .1, seg=1), box((0, 0, .85), (4.2, 4.2, .6), R_, .1, seg=1)
    box((0, 0, 4.7), (3.5, 3.5, 7.4), REDD, 0, seg=1)
    for sx in sides2:
        for sy in sides2:
            box((sx*1.78, sy*1.78, 4.7), (.62, .62, 7.6), R_, .1, seg=2)
    for s in range(4):
        with wall(s, 3.6, 3.6):
            box((0, -.08, 1.55), (3, .3, .9), R_, .06, seg=1), box((0, -.08, 8.05), (3, .3, .5), R_, 0, seg=1)
            quad(-1.25, 1.25, 2, 7.8, -.06, GLOW if s != 2 else "tgold:coat")
            for x in (-1.32, 1.32):
                plank(x, -.14, 4.9, .3, .26, 5.9, R_)
            for x in (-.72, .72):
                plank(x, -.14, 4.9, .1, .16, 5.8, R_)
            for i in range(7):
                plank(0, -.14, 2.05+i*.95, 2.6, .18, .12, R_)
            box((0, -.2, 8.75), (3.3, .5, .85), R_, .08, seg=1), quad(-1.35, 1.35, 8.48, 9.02, -.47, "tcream:ceramic")
            plate([(-2, 0), (2, 0)]+[(2*cos(rad(a)), .62*sin(rad(a))) for a in range(30, 151, 30)], .3, R_, (0, .1, 9.2), (90, 0, 0), .06, 1)
    box((0, 0, 8.75), (3.9, 3.9, .95), R_, .06, seg=1), box((0, 0, 9.25), (4.3, 4.3, .24), R_, .08, seg=1)
    loft([[(sx*w, sy*w, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, z in ((1.95, 9.3), (1.8, 9.65), (1.3, 9.88), (.6, 10))], R_, 60)
    with wall(0, 3.6, 3.6):
        plank(1.32, -.4, 4.9, .12, .3, 1.1, "tgold:metal")
        for z in (2.6, 5, 7.2):
            plank(-1.62, -.3, z, .14, .16, .5, REDD)


def street_lamp():
    m = IRON
    lathe([(1.12, 0), (1.12, .35), (.92, .5), (.88, 1.1), (.6, 1.4), (.52, 2.2), (.62, 2.35), (.4, 2.6), (.3, 3.2), (.24, 8.4), (.42, 8.55), (.42, 8.8), (.24, 9), (.2, 9.5), (.5, 9.75), (.6, 9.95), (0, 9.95)], m, n=12)
    for i in range(8):
        a = rad(i*45)
        bar((.5*cos(a), .5*sin(a), 1.45), (.36*cos(a), .36*sin(a), 3.1), .1, m)
    bar((-1.05, 0, 9), (1.05, 0, 9), .16, m)
    for s in sides2:
        ico((s*1.1, 0, 9), .2, m, 1)
    lathe([(.62, 9.95), (1.04, 11.5)], GLOW, n=6)
    for i in range(6):
        a = rad(i*60)
        bar((.66*cos(a), .66*sin(a), 9.95), (1.1*cos(a), 1.1*sin(a), 11.5), .13, m)
    lathe([(1.2, 11.42), (1.36, 11.5), (1.3, 11.66), (.6, 12.3), (.42, 12.3), (.38, 12.55), (.14, 12.65), (.12, 12.85), (0, 13)], m, n=6, angle=30)
    lathe([(0, 11.42), (1.2, 11.42)], m, n=12, inside=True)


def traffic_light():
    m, box_ = IRON, "tblack:coat"
    lathe([(1, 0), (1, .4), (.72, .6), (.6, 1.5), (.36, 1.8), (.26, 2.2), (.24, 7.9), (0, 7.9)], m, n=12)
    lathe([(.4, 3.6), (.4, 3.8)], m, n=10), lathe([(.4, 6.2), (.4, 6.4)], m, n=10)
    box((0, 0, 9.7), (2.1, 1.3, 4.3), box_, .2, seg=2), box((0, .1, 9.7), (2.45, .16, 4.7), box_, .06, seg=1)
    lathe([(.6, 11.8), (.5, 12), (0, 12.05)], m, n=8)
    for z, c, dim in ((11, "g_red", 0), (9.7, "g_yellow", 0), (8.4, "tgreenD:ceramic", 1)):
        with at((0, -.64, z), (90, 0, 0)):
            lathe([(.64, 0), (.64, .14), (.52, .16)], m, n=14), lathe([(0, .2), (.3, .18), (.53, .1)], c, n=12)
            both([[(.64*cos(rad(a)), .64*sin(rad(a)), .1) for a in range(-20, 201, 22)], [(.66*cos(rad(a)), .66*sin(rad(a)), 1 if 0 < a < 180 else .4) for a in range(-20, 201, 22)]], box_, 80, .02)
    # the button for people on foot
    box((0, -.36, 4.6), (.85, .5, 1.5), box_, .1, seg=1), ico((0, -.62, 4.3), .2, "tamber:plastic", 1), quad(-.26, .26, 4.7, 5.15, -.625, "tcream:ceramic")
    with at((0, 0, 7.1), (0, 0, 90)):
        box((0, -.62, 0), (.95, .8, 1.6), box_, .1, seg=1), quad(-.32, .32, .1, .62, -1.03, "tredD:ceramic"), quad(-.32, .32, -.62, -.1, -1.03, "g_mint")


def crown(c, r, n):
    """Big lobed leaves that lie over each other and hang down a little, like tiles on a ball."""
    for i in range(n):
        h = 1-1.45*(i+.4)/n
        a, k = rad(i*137.5+c[0]*40), max(.05, 1-h*h)**.5
        out = Vector((k*cos(a), k*sin(a), h))
        down = (Vector((cos(a)*(h+.25), sin(a)*(h+.25), -k-.1))+out*.35).normalized()
        side = out.cross(down).normalized()
        up = down.cross(side)
        p = Vector(c)+Vector((out.x*r[0], out.y*r[1], out.z*r[2]))-down*.5
        s = u(1.45, 1.85)
        lobes = [(-.35, 0, 0), (-.1, .5, -.12), (.2, .38, 0), (.35, .82, -.16), (.6, .34, 0), (1.15, 0, -.2), (.6, -.34, 0), (.35, -.82, -.16), (.2, -.38, 0), (-.1, -.5, -.12)]
        pts = [p+(down*x+side*y+up*z)*s for x, y, z in lobes]
        mid = p+(down*.3+up*.16)*s
        bm = bmesh.new()
        vs, m = [bm.verts.new(v) for v in pts], bm.verts.new(mid)
        for j in range(len(vs)):
            bm.faces.new((m, vs[j-1], vs[j]))
        bm.normal_update()
        if sum((f.normal for f in bm.faces), Vector()).dot(up) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, (LEAF[1], LEAF[0], LEAF[1])[i % 3], 60)


def pavement_tree():
    """The only employee who grows here."""
    rnd.seed(4)
    for i in range(12):                                     # a ring of kerb stones
        with at(rot=(0, 0, i*30)):
            box((2.62, 0, .3), (.72, 1.42, .6), (STONE, STONEB, STONEC)[i % 3], .1, seg=1)
    lathe([(0, .52), (2.4, .4)], "soil", n=12)
    for i in range(18):                                     # low fence
        a = rad(i*20)
        bar((2.25*cos(a), 2.25*sin(a), .4), (2.25*cos(a), 2.25*sin(a), 2.2), .13 if i % 6 else .26, IRON)
    for z in (.95, 1.95):
        torus((0, 0, z), 2.25, .08, IRON, n=18, k=4)
    trunk = "tbark:oldbark"
    sweep([(0, 0, .2), (.05, 0, 1.2), (-.1, 0, 4), (.1, 0, 7), (0, .1, 9.4)], [1.15, .78, .62, .6, .5], trunk, 9, angle=80)
    ends = ((-4.6, -.6, 12.2), (4.7, -.4, 12.4), (-1.6, -2.6, 13), (2, 2.8, 13), (-2.4, 3, 12.6), (.4, -.2, 15.2))
    for i, e in enumerate(ends):
        s = (0, 0, 6.2+i*.5)
        sweep([s, tuple((Vector(s)*.45+Vector(e)*.55)-Vector((0, 0, .5))), e], [.46, .32, .16], trunk, 5, angle=80)
    clumps = [((-4.4, -.4, 12.6), 2.9), ((4.4, -.4, 12.8), 2.9), ((-1.7, -2.9, 12.4), 2.7), ((2.2, -2.5, 13.3), 2.6), ((-2.3, 2.8, 13), 2.8), ((2.4, 2.8, 12.7), 2.8), ((-2.6, -.6, 15.8), 2.9), ((2.7, 0, 15.9), 2.8), ((0, -.3, 17.2), 2.7)]
    for i, (c, r) in enumerate(clumps):
        ico(c, (r*.86, r*.86, r*.72), LEAF[2] if i < 6 else LEAF[0], 1, .22, 1.3, angle=60, seed=i)
        crown(c, (r*.93, r*.93, r*.8), 15)


def hydrant():
    """Red, patient, and full of water."""
    m, d = "tred:coat", "tredD:coat"
    lathe([(1.15, 0), (1.15, .3), (.82, .36), (.74, .6), (.7, 2.3), (.92, 2.36), (.92, 2.62), (.76, 2.7), (.74, 3), (.52, 3.4), (.2, 3.6), (.2, 3.64)], m, n=14)
    lathe([(.22, 3.6), (.22, 3.95), (.18, 4), (0, 4)], d, n=5, angle=10)
    for i in range(8):
        a = rad(i*45)
        cyl((.97*cos(a), .97*sin(a), .36), .1, .16, "tironL:ironwork", b=0, n=6)
        cyl((.83*cos(a), .83*sin(a), 2.68), .08, .12, d, b=0, n=5)
    with at((0, -.6, 1.75), (90, 0, 0)):
        lathe([(.4, 0), (.4, .25), (.5, .28), (.5, .46), (.36, .52), (.17, .54), (.17, .72), (0, .72)], m, n=12)
    for s in sides2:
        with at((s*.6, 0, 1.75), (0, 90*s, 0)):
            lathe([(.34, 0), (.34, .24), (.44, .26), (.44, .46), (.3, .5), (.15, .52), (.15, .65), (0, .65)], m, n=10)
    for s in sides2:                                       # chains to the caps
        sweep([(s*1, -.2, 1.6), (s*1.05, -.5, .95), (s*.75, -.85, .75), (s*.4, -1.05, 1.1), (s*.2, -1.1, 1.6)], .055, "tironL:ironwork", 5)


def bag(x, y, r, h):
    """A tied rubbish bag."""
    S.sculpt(S.rough(S.join(S.ball((x, y, h*.36), (r, r*.95, h*.4)), S.ball((x, y, h*.68), (r*.34, r*.34, h*.24)), k=.7), .16, .55, int(x*7)), (x-r*1.3, y-r*1.3, -.1), (x+r*1.3, y+r*1.3, h*1.02), "tbag:plastic", 330, 44)
    torus((x, y, h*.8), r*.24, .07, "tcream:plastic", n=8, k=4)
    for a in (20, 140, 260):
        with at((x, y, h*.82), (0, 0, a)):
            both([[(.02, -.1, 0), (.02, .1, 0)], [(r*.36, -r*.26, h*.17), (r*.36, r*.26, h*.17)]], "tbag:plastic", 60, .02)


def container():
    """Full since the company was founded."""
    rnd.seed(5)
    G, D_ = "tbin:rustpaint", "tbinD:rustpaint"
    X, z0, z1 = -.9, .95, 4.9
    with at((X, .9, 0)):
        ring4 = lambda w, d, z: [(-w/2, -d/2, z), (w/2, -d/2, z), (w/2, d/2, z), (-w/2, d/2, z)]
        loft([ring4(6.4, 3.9, z0), ring4(7, 4.7, z1)], G, 20)
        box((0, 0, z1), (7.4, 5.1, .36), D_, .08, seg=1)
        for s in range(4):
            w = 7 if s % 2 == 0 else 4.7
            with at(rot=(0, 0, 90*s)):
                o = (4.7 if s % 2 == 0 else 7)/2
                lo = (3.9 if s % 2 == 0 else 6.4)/2
                for x in ((-.94, 0, .94) if s % 2 == 0 else (-.9, .9)):
                    bar((x*w*.455, -lo-.06, z0+.05), (x*w/2, -o-.06, z1), .34, D_, .26)
                plank(0, -(lo+(o-lo)*.45)-.04, z0+1.8, w*.95, .2, .24, D_)
        for s in sides2:                                   # two arched lids
            line = [(-2.7+5.4*t, z1+.3+.8*sin(pi*(.1+.84*t))-.2) for t in np.linspace(0, 1, 7)]
            both([[(s*.06, y, z), (s*3.72, y, z)] for y, z in (line if s > 0 else line)], G, 50, .07)
            for k in (.3, 1.9, 3.5):
                sweep([(s*k, y, z+.08) for y, z in line], .13, D_, 4)
            pts = [(y, z) for y, z in line]+[(2.6, z1), (-2.6, z1)]
            bm = bmesh.new()
            bm.faces.new([bm.verts.new((s*3.66, y, z)) for y, z in (pts if s < 0 else pts[::-1])])
            emit(bm, D_)
            plank(s*1.9, -2.76, z1+.24, 1.2, .16, .22, IRON)
            bar((s*3.7, -.9, 3.6), (s*3.95, -.9, 3.6), .2, IRON), bar((s*3.7, .9, 3.6), (s*3.95, .9, 3.6), .2, IRON), bar((s*3.95, -1, 3.6), (s*3.95, 1, 3.6), .24, IRON)
            for y in (-1.5, 1.5):
                box((s*2.7, y, .85), (.7, .8, .3), IRONL, 0, seg=1), cyl((s*2.7, y, .42), .42, .34, "rubber:rubber", (0, 90, 0), .06, 10)
        for x, z, w, h in ((-2, 2, 1.3, .7), (1.7, 1.6, 1, .5), (.4, 3.9, .9, .4)):
            plate([(w/2*cos(a)*u(.6, 1), h/2*sin(a)*u(.6, 1)) for a in np.linspace(0, 2*pi, 9)[:-1]], .03, "trust:rust", (x, -1.95-(z-z0)*.1-.02, z), (90-5.8, 0, 0), 0)
    bag(1.9, -2.6, 1.2, 2.8), bag(3.7, -1.9, 1.1, 3.1)


def fountain():
    """Coins that are thrown in belong to the company."""
    rnd.seed(6)
    R_ = 8.95
    n = 18
    for i in range(n):                                      # the rim out of single stones
        a0, a1 = i*360/n+.5, (i+1)*360/n-.5
        m = (STONE, STONEB, STONE, STONEC, STONED)[(i*3) % 5]
        prof = [(8.2, 0), (8.95, 0), (8.95, .75), (8.55, 1.05), (8.45, 2.1), (8.9, 2.4), (8.95, 2.95), (8.7, 3.12), (7.3, 3.12), (7.1, 2.9), (7.1, 1.2)]
        lift = u(-.05, .05)
        loft([[(r*cos(rad(a)), r*sin(rad(a)), z+(lift if z > 2 else 0)) for r, z in prof] for a in (a0, (a0+a1)/2, a1)], m, 34)
    lathe([(0, .9), (7.4, .9)], "tskyD:ceramic", n=28)
    # the middle: pedestal, two bowls, a bud on top
    lathe([(2.5, .9), (2.5, 1.7), (2, 2), (1.75, 2.6), (1.15, 3.1), (1, 4.3), (1.35, 4.8), (1.6, 5.1)], STONE, n=16)
    lathe([(1.5, 4.9), (3.2, 5.3), (4.4, 6), (4.75, 6.6), (4.85, 6.95), (4.6, 7.1), (4.2, 6.7), (0, 6.3)], [STONEB, STONE, STONE, STONEC, STONEC, STONED, STONED], n=24)
    lathe([(1.15, 6.3), (1.15, 6.9), (.75, 7.3), (.65, 8.3), (.95, 8.7)], STONE, n=12)
    lathe([(.9, 8.5), (2, 8.85), (2.6, 9.4), (2.7, 9.7), (2.5, 9.8), (2.2, 9.55), (0, 9.3)], [STONEB, STONE, STONEC, STONEC, STONED, STONED], n=18)
    lathe([(.75, 9.3), (.6, 9.8), (.4, 10.3), (.75, 10.8), (.95, 11.4), (.85, 11.9), (.4, 12.4), (.2, 12.8), (0, 13)], STONE, n=12)
    for i in range(12):
        with at(rot=(0, 0, i*30)):
            box((4.68, 0, 6.45), (.4, 1.1, .5), STONE, .1, seg=1)


def fountain_water():
    """A part of its own: two surfaces and the streams that fall from the bowls."""
    W = ("tskyw:ceramic", "twhite:ceramic")
    lathe([(0, 2.35), (4, 2.42), (7.2, 2.35)], W[0], n=28)
    lathe([(.7, 6.85), (4.4, 6.85)], W[0], n=20), lathe([(.5, 9.62), (2.4, 9.62)], W[0], n=14)
    def stream(a, r0, z0, out, z1, w, m):
        t = np.linspace(0, 1, 6)
        rows = [[((r0+out*k**.6)*cos(rad(a)+d*w*(1-.35*k)), (r0+out*k**.6)*sin(rad(a)+d*w*(1-.35*k)), z0+.25*sin(pi*min(1, k*2.4))*(k < .42)-(z0-z1)*k**1.9) for d in (-1, 0, 1)] for k in t]
        both(rows, m, 80, .06)
    for i in range(16):
        stream(i*22.5+15+u(-4, 4), 4.6, 6.95, u(1.1, 1.6), 2.35, u(.02, .045), W[i % 3 == 0])
    for i in range(10):
        stream(i*36+10+u(-5, 5), 2.45, 9.7, u(.7, 1), 6.85, u(.035, .065), W[i % 3 == 0])
    for i in range(6):
        stream(i*60, .7, 11.6, 1, 9.6, .08, W[i % 2])
    for i in range(12):                                     # foam where the streams land
        a = rad(i*30+15)
        ico((6*cos(a), 6*sin(a), 2.4), (.5, .5, .22), W[1], 1, .3, 1.5, seed=i)
    return dict(ground=None)


def kiosk():
    """Yesterday's news, printed tomorrow."""
    rnd.seed(7)
    w, d, cy = 9.6, 6.4, .7
    G, L = GREEN, GREENL
    box((0, cy, .25), (w+1, d+1, .5), STONEB, .1, seg=1)
    box((0, cy, 2), (w, d, 3.2), G, 0, seg=1)
    box((0, cy+d/2-.2, 6), (w, .4, 6), G, 0, seg=1), box((0, cy, 8.9), (w, d, 1.4), G, 0, seg=1)
    for sx in sides2:
        for sy in sides2:
            box((sx*w/2, cy+sy*d/2, 5), (.6, .6, 9.2), L, .08, seg=1)
    for s, l in ((1, d), (3, d), (2, w)):
        with wall(s, w, d, cy):
            if s != 2:
                plank(0, .2, 6, l-.4, .4, 5, G)
            k = 2 if s != 2 else 3
            for i in range(k):
                x = (i-(k-1)/2)*l/k*.92
                box((x, -.06, 2.1), (l/k*.74, .14, 2.2), L, .05, seg=1)
                box((x, -.06, 6), (l/k*.74, .14, 3.8), L, .05, seg=1)
    # counter and papers
    y0 = cy-d/2
    box((0, y0-.35, 3.75), (w+.3, 1.5, .3), "twoodL:planks", .06, seg=1)
    papers = ("tpaperA:paper", "tpaperB:paper", "tpaperC:paper", "tcream:paper", "taqua:paper", "tred:paper")
    for i in range(3):
        box((-2.95+i*2.95, y0-.05, 2.05), (2.6, .14, 2.3), L, .05, seg=1)
    for i in range(6):
        for k in range(2):
            box((-3.9+i*1.56, y0-.45, 4.0+k*.2+(i % 2)*.1), (1.25, .9, .22), papers[(i+k*2) % 6], 0, (0, 0, u(-5, 5)), seg=1)
    quad(-w/2+.3, w/2-.3, 4, 8.2, y0+1.9, "twarmL:planks"), quad(-w/2+.4, w/2-.4, 8.1, 8.9, y0+1.7, GLOW)
    for r, z in enumerate((4.4, 5.75, 7.1)):
        plank(0, y0+1.6, z-.12, w-.7, .6, .14, "twoodL:planks")
        for i in range(8):
            x = -4+i*1.15
            one([[(x-.45, y0+1.32, z), (x+.45, y0+1.32, z)], [(x-.45, y0+1.62, z+1.08), (x+.45, y0+1.62, z+1.08)]], papers[(i*5+r*2) % 6])
            quad(x-.3, x+.3, z+.62, z+.9, y0+1.3+.17, papers[(i+r+3) % 6])
    for x in (-3, 0, 3):
        ico((x, y0+.9, 8), .3, GLOW, 1)
    awning(-w/2-.3, w/2+.3, 9.5, ("tgreenL:cloth2", "tcream:cloth2"), y0-.1, 1.7, 1.2, 13, .8)
    # racks on both sides
    for s in sides2:
        with at((s*(w/2+.1), cy-1.2, 0), (0, 0, 90*s)):
            with at((0, -.75, 3.9), (-14, 0, 0)):
                box((0, .1, 0), (2.9, .2, 5.6), "twoodL:planks", 0, seg=1)
                for r in range(3):
                    plank(0, -.12, -2.5+r*1.8, 2.8, .3, .16, "twood:planks")
                    for i in range(2):
                        quad(-1.25+i*1.3, -.1+i*1.3, -2.4+r*1.8, -.95+r*1.8, -.06, papers[(r*2+i+(s > 0)*3) % 6])
            for x in (-1.2, 1.2):
                bar((x, -1.4, .05), (x, -.2, 6), .16, IRON)
    # roof with four sides and a bulb on top
    box((0, cy, 9.75), (w+1.4, d+1.5, .4), L, .1, seg=1)
    a = lambda W_, D_, z: [(-W_/2, cy-D_/2, z), (W_/2, cy-D_/2, z), (W_/2, cy+D_/2, z), (-W_/2, cy+D_/2, z)]
    loft([a(w+1.2, d+1.3, 9.9), a(w-1.2, d-1, 10.7), a(3, 1.8, 11.7), a(.9, .9, 11.9)], "tgreen:slates", 30)
    for i in range(4):
        p, q, r = a(w+1.2, d+1.3, 9.95)[i], a(w-1.2, d-1, 10.75)[i], a(.9, .9, 11.95)[i]
        sweep([p, q, a(3, 1.8, 11.75)[i], r], .13, L, 4)
    lathe([(.6, 11.8), (.4, 12), (.35, 12.2), (.62, 12.45), (.55, 12.8), (.2, 13), (0, 13.05)], L, (0, cy, 0), n=9)


MODELS = {"SubwayStairs": subway, "BusShelter": shelter, "CallBox": call_box, "OldStreetLamp": street_lamp, "TrafficLight": traffic_light, "PavementTree": pavement_tree, "RedHydrant": hydrant,
          "WasteContainer": container, "StoneFountain": fountain, "Water": fountain_water, "PaperKiosk": kiosk}

if __name__ == "__main__":
    run(MODELS)
