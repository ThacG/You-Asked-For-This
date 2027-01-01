"""Every model of the office hall. The measures come from layout.py, so that models and plan always fit together.
Usage: blender -b -P models.py -- <out> [names]"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from officekit import *  # noqa: F403
import layout as L

W, D, H, S = L.PITCH, L.DEEP, L.CLEAR, L.STOREY            # 26 wide, 24 deep, 13 clear, 15 from floor to floor


# ---------------------------------------------------------------- the front of an office: a folder with a door cut into it
def post(x, m=PINE):
    """A bundle of planed pencils, held by two clips."""
    for i, (dx, dy) in enumerate(((-.62, .1), (0, -.12), (.62, .1))):
        with at((x+dx, -1.05+dy, 0)):
            cyl((0, 0, 5.55), .43, 10.9, m if i != 1 else PINE, b=.06, n=6)
    for dx in (-.42, .42):
        with at((x+dx, -1.62, 10.35), (0, 90, 0)):
            clip(2.5, .8, .085, k=4)


def front(sheet, back, tabs=(), low=True):
    top = S-1.55 if low else S+.7
    hole = rounded(19.2, -1, 11.15, 1.7, 4)
    if not low:                                             # the sheet behind it, with its tabs
        for x, w, m, up in tabs:
            F(rounded(w, top-1, top+up, .9, 3), .5, m, .75, .12, x=x)
        holed(rounded(W-.1, 0, top+.75, 1.9, 5), rounded(20.4, -1, 11.7, 1.8, 3), .55, back, .3, .12)
    holed(rounded(W-(.1 if low else 1.5), 0, top, .5 if low else 1.6, 4), hole, .75, sheet, -.2, .16, 2)
    # a second edge around the door, darker
    holed(rounded(21.3, 0, 12.1, 2.2, 4), hole, .3, VD if sheet != VD else V, -.9, .08)
    for s in (-1, 1):
        post(s*10.35)
        B((s*10.35, -1.05, .18), (2.5, 1.6, .36), VD, .1)
    # threshold
    B((0, -.55, .04), (19.2, 1.5, .1), BRD, .03)


FRONTS = {"FrontLowA": (V, VD), "FrontLowB": ("oplum:board", VD),
          "FrontUpA": (V, TE, ((-6.4, 10.5, "oamber:board", 3.2), (2.2, 8.5, "orose:board", 2.3))),
          "FrontUpB": ("oplum:board", BL, ((5.2, 9, "ogreen:board", 3.0), (-3.4, 7.5, V, 2.2))),
          "FrontUpC": (BL, V, ((-2, 9.5, "orose:board", 2.9), (6.6, 6.5, TE, 2.1)))}


def nameplate():
    F(rounded(8.4, -1.05, 1.05, .42, 3, .42), .34, BR, 0, .12, 2)
    holed(rounded(7.8, -.78, .78, .3, 2, .3), rounded(7.5, -.65, .65, .22, 2, .22), .1, BRD, -.3, .02)
    for s in (-1, 1):
        screw((s*3.93, -.34, 0), .13, BRD)


# ---------------------------------------------------------------- the room
def wall():
    """Three walls in one, painted by the game. The back one has the window."""
    x, h, d = W/2-1, H, D
    a, lo, hi = L.WINDOW[0]/2, L.WINDOW[1], L.WINDOW[2]
    quad((-x, 0, 0), (-x, d, 0), (-x, d, h), (-x, 0, h), "t_wall")
    quad((x, d, 0), (x, 0, 0), (x, 0, h), (x, d, h), "t_wall")
    for p, q, u, v in ((-x, -a, 0, h), (a, x, 0, h), (-a, a, 0, lo), (-a, a, hi, h)):
        quad((p, d, u), (q, d, u), (q, d, v), (p, d, v), "t_wall")


def floor():
    x = W/2-1
    quad((-x, 0, 0), (x, 0, 0), (x, D, 0), (-x, D, 0), "t_floor")


def trim():
    """What no paint changes: ceiling, skirting, picture rail, window frame and the small brass light."""
    x, h, d = W/2-1, H, D
    a, lo, hi = L.WINDOW[0]/2, L.WINDOW[1], L.WINDOW[2]
    quad((-x, 0, h), (-x, d, h), (x, d, h), (x, 0, h), "oplum:board")
    for z, t, m in ((.32, .64, DESKD), (h-.25, .5, DESKD)):
        for s in (-1, 1):
            B((s*(x-.12), d/2, z), (.24, d, t), m, .06)
        B((0, d-.12, z), (2*x, .24, t), m, .06)
    out, hole = [(-a-.5, lo-.5), (a+.5, lo-.5), (a+.5, hi+.5), (-a-.5, hi+.5)], [(-a, lo), (a, lo), (a, hi), (-a, hi)]
    holed(out, hole, .9, PINE, d+.5, .1)
    B((0, d-.45, lo-.45), (2*a+1.8, .9, .3), PINE, .08)
    B((0, d+.1, (lo+hi)/2), (.28, .3, hi-lo), PINE, .05)
    B((0, d+.1, lo+(hi-lo)*.62), (2*a, .3, .28), PINE, .05)
    with at((0, 11, h)):
        cyl((0, 0, -.18), 1.5, .36, BR, b=.1, n=20)
        cyl((0, 0, -.38), 1.12, .1, "g_warm", b=0, n=16)


# ---------------------------------------------------------------- stands
def label(y, z, w=2.5, lean=0):
    with at((0, y, z), (lean, 0, 0)):
        F(rounded(w, -.32, .32, .12, 1, .12), .1, BR, 0, 0)
        F([(-w/2+.14, -.2), (w/2-.14, -.2), (w/2-.14, .2), (-w/2+.14, .2)], .03, "opaper:paper", -.095, 0)


def plinth(h):
    def build():
        rbox((0, 0, 0), (3.5, 3.4, h-.34), "oplinth:board", .3, 0, seg=1)
        rbox((0, 0, h-.36), (3.72, 3.6, .36), "oviolet:board", .34, .1, seg=1, bseg=1)
        plate([(-1.45, -1.4), (1.45, -1.4), (1.45, 1.4), (-1.45, 1.4)], .03, "oplum:felt", (0, 0, h-.01), b=0)
        label(-1.7, h*.5-.12)
        return {"ground": 0}
    return build


def shelf():
    """Origin: middle of the top, at the wall side y = 1.7."""
    B((0, 0, -.2), (3.76, 3.4, .4), DESK, .08)
    B((0, 1.58, -.62), (3.4, .24, .6), DESKD, .05)
    for s in (-1, 1):
        with at((s*1.25, 1.6, -.38), (90, 0, -90)):
            plate([(0, 0), (2.2, 0), (1.9, -.28), (.5, -1.25), (0, -1.3)], .22, BR, (0, 0, -.11), b=.04, seg=1)
    label(-1.7, -.22, 2.2)


# ---------------------------------------------------------------- furniture
def desk():
    """Front: the side where one sits, -Y. Top at 3.1."""
    w, d, h = 7.2, 3.5, 3.1
    rbox((0, 0, h-.32), (w, d, .32), DESK, .25, .1, seg=2)
    rbox((0, .1, h-.29), (w*.5, d*.62, .3), "ofelt:felt", .15, .02, seg=2, bseg=1)
    for s, k in ((-1, 3), (1, 0)):
        if k:
            B((s*2.55, .1, 1.4), (1.7, 2.9, 2.8), DESK, .08)
            for i in range(k):
                B((s*2.55, -1.4, .55+i*.86), (1.46, .16, .74), "odesk:pine", .05)
                cyl((s*2.55, -1.55, .55+i*.86), .11, .2, BR, (90, 0, 0), .03, 8)
        else:
            for y in (-1.2, 1.3):
                B((3.2, y, 1.4), (.42, .42, 2.8), DESKD, .07)
            B((3.2, .05, .5), (.26, 2.4, .26), DESKD, .04)
    B((.7, 1.45, 1.9), (4.6, .18, 1.7), DESKD, .04)
    return {"ground": 0}


def desk_bits():
    """Things on a desk: papers, a cup of pencils, a mug. Stands at desk height, origin like the desk."""
    for i, (x, y, a) in enumerate(((-.1, -.1, 6), (.2, .1, -9))):
        B((x, y, .03+i*.05), (1.7, 1.25, .045), "opaper:paper", 0, (0, 0, a))
    for k in range(4):
        B((.2-.1*k*.2, .46-k*.24, .085), (1.1-.25*(k % 2), .05, .012), "oink:paper", 0, (0, 0, -9))
    with at((-2.7, .75, 0)):
        tube((0, 0, 0), .34, .43, .95, "oviolet:satin", b=.03, n=12)
        cyl((0, 0, .1), .34, .1, "oink", b=0, n=10)
        for i, (a, m) in enumerate(((10, "oruler"), (130, "ored"), (250, "oteal"))):
            with at((.12*cos(rad(a)), .12*sin(rad(a)), .1), (12*sin(rad(a)), -12*cos(rad(a)), 0)):
                cyl((0, 0, .75), .085, 1.3, m, b=0, n=6)
                cyl((0, 0, 1.5), .085, .2, PINE, b=0, n=6, r2=.02)
    with at((2.35, -.75, 0)):
        lathe([(0, 0), (.3, 0), (.36, .06), (.38, .72), (.34, .74), (.32, .6), (0, .6)], ["opot:ceramic"]*5+["coffee:satin"], n=14)
        with at((.36, 0, .38), (90, 0, 0)):
            torus((0, 0, 0), .22, .055, "opot:ceramic", n=8, k=5, arc=200, start=-100)


def chair():
    for i in range(5):
        with at((0, 0, .32), (0, 0, 72*i+18)):
            sweep([(0, 0, .16), (.7, 0, .08), (1.15, 0, -.06)], [.16, .13, .1], "oink:satin", 6)
            cyl((1.15, 0, -.16), .17, .2, "oink:rubber", (90, 0, 0), .05, 8)
    cyl((0, 0, 1.0), .15, 1.2, "ogreyL:satin", b=.03, n=8)
    cyl((0, 0, .5), .24, .5, "oink:satin", b=.05, n=10)
    rbox((0, 0, 1.55), (2.3, 2.2, .52), "ochair:felt", .55, .2, seg=4, bseg=2)
    B((0, 1.02, 2.3), (.4, .18, 1.5), "oink:satin", .06, (-8, 0, 0))
    with at((0, 1.0, 2.35), (-8, 0, 0)):
        F(rounded(2.2, 0, 2.3, .75, 4, .45), .42, "ochair:felt", .22, .15, 2)
    for s in (-1, 1):
        sweep(soft([(s*1.0, .3, 1.75), (s*1.35, .3, 1.9), (s*1.35, .3, 2.6)], .2, 2), .09, "oink:satin", 5)
        B((s*1.35, .05, 2.68), (.3, 1.3, .18), "ochairD:satin", .07)
    return {"ground": 0}


def lamp():
    cyl((0, 0, .1), .55, .2, BR, b=.07, n=16)
    a, b, c = (0, .1, .2), (0, .75, 1.35), (0, -.35, 2.15)
    for p, q in ((a, b), (b, c)):
        sweep([p, q], .075, BR, 6)
    for p in (b, c):
        ball(p, .14, BRD, n=8)
    with at((0, -.55, 2.1), (-32, 0, 0)):
        lathe([(.12, .42), (.26, .36), (.36, .1), (.78, -.42)], BR, n=16)
        lathe([(.3, .06), (.74, -.41)], "opaper:satin", n=16, inside=True)
        lathe([(0, .5), (.12, .42)], BRD, n=10)
        ball((0, 0, -.18), (.3, .3, .32), "g_warm", n=8)
    return {"ground": None}


def planter():
    lathe(soft([(0, 0), (1.1, 0), (1.45, .5), (1.5, 1.5)], .35, 3)+[(1.56, 1.6), (1.56, 1.85), (1.3, 1.85), (1.26, 1.6)], "opot:ceramic", n=20)
    lathe([(0, 1.6), (1.28, 1.6)], "osoil", n=12)
    for ring, n, r, up, long, w in ((0, 6, .45, 30, 1.95, 1.35), (1, 5, .3, 58, 1.9, 1.3), (2, 3, .1, 82, 1.8, 1.15)):
        for i in range(n):
            a = 360*i/n+ring*31+rnd.uniform(-8, 8)
            with at((r*cos(rad(a)), r*sin(rad(a)), 1.55), (0, 0, a)):
                leaf(long*rnd.uniform(.92, 1.08), w, up, ("oleaf:leaf", "oleafD:leaf", "oleaf:leaf")[(i+ring) % 3])
    return {"ground": 0}


def leaf(long, w, up, m):
    """A thick spoon-shaped leaf that grows outwards along X and bends down at its end."""
    bm = bmesh.new()
    rows = []
    x = z = before = 0
    for t, half in ((0, .16), (.25, .34), (.5, .82), (.72, 1), (.9, .74), (1, .3)):
        a = rad(up-62*t*t)
        x, z, before = x+long*(t-before)*cos(a), z+long*(t-before)*sin(a), t
        h = w/2*half
        out = Vector((-sin(a), 0, cos(a)))
        c = Vector((x, 0, z))
        rows.append([bm.verts.new(c+Vector((0, -h, 0))), bm.verts.new(c-out*.16*half), bm.verts.new(c+Vector((0, h, 0))), bm.verts.new(c-out*(.16*half+.1))])
    for p, q in zip(rows, rows[1:]):
        for f in ((p[0], q[0], q[1], p[1]), (p[1], q[1], q[2], p[2]), (p[0], p[3], q[3], q[0]), (p[2], q[2], q[3], p[3])):
            bm.faces.new(f)
    bm.faces.new(rows[-1]), bm.faces.new(rows[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 75)


def like():
    """A stamp on a stand: press it and a heart lands in the visitors' book."""
    cyl((0, 0, .14), .85, .28, VD, b=.1, n=16)
    cyl((0, 0, 1.5), .2, 2.6, BR, b=.05, n=10)
    with at((0, 0, 2.9), (24, 0, 0)):
        rbox((0, 0, -.1), (2.0, 1.7, .3), V, .3, .09, seg=3, bseg=1)
        rbox((0, 0, .17), (1.7, 1.4, .08), "opaper:paper", .2, .02, seg=2, bseg=1)
        heart = []
        for i in range(20):
            t = 2*pi*i/20
            heart.append((.038*16*sin(t)**3, .038*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))+.04))
        plate(heart, .26, "opink:satin", (0, 0, .24), b=.09, seg=2)
    return {"ground": 0}


def vacant():
    with at((0, 0, 0), (0, -3, 0)):
        F([(-2.6, -1.35), (2.55, -1.4), (2.6, 1.3), (-2.5, 1.38)], .06, "opaper:paper", 0, 0)
        text("VACANT", (0, -.065, .0), 1.02, "oink:paper", depth=.012, spacing=1.02, fine=1)
        for x, z, a in ((-2.4, 1.25, 38), (2.45, 1.2, -40), (-2.45, -1.25, -36), (2.45, -1.3, 40)):
            B((x, -.075, z), (1.1, .03, .42), "oruler:paper", 0, (0, a, 0))


# ---------------------------------------------------------------- the hall
def ruler():
    """The edge of the upper floor, one bay long, its top at z 0. Front face at y = -.55."""
    w, h = W, 2.3
    B((0, 0, -h/2), (w, 1.1, h), "oruler:pine", .14, seg=2)
    B((0, .02, -h+.05), (w, 1.24, .22), BRD, .05)
    for i in range(53):
        x = -w/2+.25+i*(w-.5)/52
        long = 1.1 if i % 8 == 0 else .72 if i % 4 == 0 else .42
        B((x, -.55, -.12-long/2), (.09 if i % 4 else .13, .03, long), "oink:paper", 0)
    for i in range(1, 7):
        text(str(i), (-w/2+.25+i*8*(w-.5)/52, -.56, -1.62), .72, "oink:paper", depth=.012, fine=1)
    screw((-w/2+.95, -.56, -1.15), .42)


def rail():
    """A paper clip as a railing, 8.4 long, 3.3 high, on two small feet."""
    with at((0, 0, 1.78)):
        clip(8.3, 2.9, .15, k=6)
    for s in (-1, 1):
        B((s*2.3, 0, .2), (.7, .7, .4), BRD, .08)
    return {"ground": 0}


def carpet():
    """Green felt with a sewn edge, along the whole hall. Origin: the middle of its length."""
    w, l = L.CARPET
    pts = rounded(w, -l/2, l/2, 2.2, 5, 2.2)
    bm = plate_bm(pts, .16, .05, 1)
    emit(bm, "t_felt")
    n = int((l-8)/2.7)
    for s in (-1, 1):
        for i in range(n):
            B((s*(w/2-.95), -l/2+4+(i+.5)*(l-8)/n, .16), (.2, 1.5, .09), "ostitch:cloth", 0)
        k = int((w-7)/2.7)
        for i in range(k):
            B((-w/2+3.5+(i+.5)*(w-7)/k, s*(l/2-.95), .16), (1.5, .2, .09), "ostitch:cloth", 0)
    return {"ground": 0}


def stairs():
    """Rises along +X from x 0 to the edge of the upper floor. Felt treads between two folder boards, wire rails on top."""
    run, rise, wide, n = L.STAIR["run"], S, L.STAIR["wide"], 15
    for i in range(n):
        x, z = i*run/n, (i+1)*rise/n
        B((x+run/n/2+.08, 0, z-.16), (run/n+.2, wide-.9, .32), "oruler:pine", .07)
        B((x+run/n/2+.1, 0, z-.005), (run/n-.12, wide-2.2, .05), "ochairD:felt", 0)
        B((x+.12, 0, z-.62), (.12, wide-.9, .68), VD, 0)
    for s in (-1, 1):
        out = [(-1.0, 0), (.5, 0), (run, rise-2.2), (run, rise+.55), (-.1, 1.7), (-1.0, .9)]
        plate(out, .5, "oruler:pine", (0, s*(wide/2-.2)+.25, 0), (90, 0, 0), .1, 1)
        top = [(-.7, s*(wide/2-.2), 1.0), (-.7, s*(wide/2-.2), 3.4), (-.35, s*(wide/2-.2), 4.2), (run-.6, s*(wide/2-.2), rise+3.4), (run-.1, s*(wide/2-.2), rise+3.3), (run-.1, s*(wide/2-.2), rise+.4)]
        sweep(soft(top, .6, 3), .17, CLIP, 6)
        a, b = (0, 2.6), (run-.4, rise+1.95)
        sweep([(-.7, s*(wide/2-.2), 2.05), (0, s*(wide/2-.2), 2.75), (run-.1, s*(wide/2-.2), rise+2.05)], .11, CLIP, 5)
        for i in range(1, 5):
            t = i/5
            x = t*run
            z = 1.7+t*(rise-1.15)
            sweep([(x, s*(wide/2-.2), z-.3), (x, s*(wide/2-.2), z+2.75)], .11, CLIP, 5)
    return {"ground": 0}


def handle():
    """The brass handle of the drawer, as wide as a bus, on its panel. Hangs on a wall whose face is y = 0."""
    holed(rounded(41, -9.5, 8.5, 1, 2, 1), rounded(37.5, -7.8, 6.8, .8, 2, .8), .8, "odeskD:wood", 0, .25, 2)
    for s in (-1, 1):
        with at((s*8.4, 0, 0), (90, 0, 0)):
            lathe([(0, 1.0), (.9, .95), (1.5, .62), (2.1, .5), (2.35, .2), (2.35, 0)], BR, n=22)
            lathe([(1.02, .9), (1.02, 2.3), (.8, 2.6), (0, 2.65)], BR, n=14)
        ball((s*8.4, -2.1, 0), (1.25, 1.1, 1.25), BR, n=14)
        ball((s*9.75, -2.1, .55), (.62, .6, .62), BR, n=10)
        ball((s*10.4, -2.1, .95), (.36, .36, .36), BRD, n=8)
    pts = curve([(-8.4, -2.1, 0), (-7.3, -2.2, -1.3), (-5.2, -2.4, -2.35), (0, -2.6, -2.75), (5.2, -2.4, -2.35), (7.3, -2.2, -1.3), (8.4, -2.1, 0)], 3)
    n = len(pts)
    sweep(pts, [.72+.34*sin(pi*i/(n-1)) for i in range(n)], BR, 12)
    for x in (-2.3, 2.3):
        with at((x, -2.55, -2.72), (0, 90, 0)):
            torus((0, 0, 0), 1.06, .17, BRD, n=16, k=6)


def pencil_lamp():
    """The landmark: a pencil as long as an office is wide twice, with a tube of light, hung from brass pipes. Along Y, the eraser in front. Origin: the ceiling."""
    r, long, z = 2.6, 27, -13
    hexa = [(r*cos(rad(60*i+30)), r*sin(rad(60*i+30))) for i in range(6)]
    with at((0, 0, z), (7, 0, 0)):
        with at((0, long/2-6, 0), (90, 0, 0)):
            # body: a hexagon with a groove below for the tube
            body = plate_bm(hexa, long-4, .22, 2)
            slot_ = plate_bm([(-1.45, -4), (1.45, -4), (1.45, -1.35), (-1.45, -1.35)], long-8)
            bmesh.ops.translate(slot_, vec=(0, 0, 2), verts=slot_.verts)
            emit(carve(body, [(slot_, 1)]), ["oruler:satin", "opaper:satin"])
            cyl((0, -1.75, (long-4)/2), .82, long-8.6, "g_yellow", b=.2, n=14)
            for q in (2.35, long-6.35):
                cyl((0, -1.75, q), .95, .5, BR, b=.08, n=14)
            # the band and the eraser
            lathe([(0, long-4), (2.75, long-4), (2.95, long-3.8), (2.95, long-3.3), (2.7, long-3.1), (2.7, long-2.7), (2.95, long-2.5), (2.95, long-2.0), (2.7, long-1.8), (2.6, long-1.75)], BR, n=24)
            lathe(soft([(2.5, long-1.8), (2.55, long+1.6), (1.9, long+2.5), (0, long+2.6)], .7, 4), "opink:rubber", n=24)
            # the sharpened end
            lathe([(0, -.0), (2.5, 0)], PINE, n=18, inside=True)
            lathe([(2.42, .1), (2.0, -1.4), (1.0, -4.3)], PINE, n=18, inside=False)
            lathe([(1.02, -4.28), (0, -6.6)], "oink:satin", n=12)
    # pipes
    for y, zz in ((-7.5, z+3.4), (6.5, z+1.9)):
        sweep(soft([(-3.2, y, 0), (-3.2, y, zz-2.7), (-2.4, y, zz-3.6), (-1.5, y, zz-3.6)], .8, 3), .3, BR, 8)
        sweep(soft([(3.2, y, 0), (3.2, y, zz-2.7), (2.4, y, zz-3.6), (1.5, y, zz-3.6)], .8, 3), .3, BR, 8)
        for s in (-1, 1):
            cyl((s*3.2, y, -.2), .85, .4, BR, b=.1, n=14)
            cyl((s*3.2, y, zz-1.4), .46, .6, BRD, b=.08, n=10)
        tube_ = [(-3.2, y, zz-1.2), (3.2, y, zz-1.2)]
        sweep(tube_, .22, BR, 8)


def archive(w=15, d=12, h=11, m="obox:board", m2="oboxD:board"):
    def build():
        rbox((0, 0, 0), (w, d, h-1.9), m2, .55, .1, seg=3, bseg=1)
        rbox((0, 0, h-2.6), (w+.9, d+.9, 2.6), m, .7, .3, seg=4, bseg=2)
        with at((0, -d/2, h*.42)):
            holed(rounded(6.2, -1.75, 1.75, .5, 3, .5), rounded(5.1, -1.15, 1.15, .25, 2, .25), .36, BR, 0, .1)
            F(rounded(5.3, -1.25, 1.25, .2, 1, .2), .1, "opaper:paper", 0, 0)
            for s in (-1, 1):
                screw((s*2.85, -.3, 0), .14)
        return {"ground": 0}
    return build


def notes():
    """A block of sticky notes with a clip on it."""
    for i in range(3):
        rbox((0, 0, i*.55), (8.2, 7.6, .57), "onote:paper", .15, .05, (0, 0, (-4, 3, 0)[i]), seg=1, bseg=1)
    with at((.4, .2, 1.85), (90, 0, 24)):
        clip(6.4, 2.4, .2, k=6)
    return {"ground": 0}


def lift_car():
    """The platform of the lift: an ink pad. Top at z 0, 7.4 square."""
    rbox((0, 0, -.9), (7.6, 7.6, .82), VD, .8, .15, seg=3, bseg=1)
    rbox((0, 0, -.14), (6.9, 6.9, .14), "ofelt:felt", .5, .04, seg=3, bseg=1)
    for s in (-1, 1):
        B((0, s*3.62, -.38), (6, .1, .3), BR, .03)
    plate([(-1.1, .3), (1.1, .3), (0, 1.9)], .04, "ostitch:cloth", (0, 0, 0), b=0)
    plate([(1.1, -.3), (-1.1, -.3), (0, -1.9)], .04, "ostitch:cloth", (0, 0, 0), b=0)


def lift_frame():
    """Four pencils and a brass head. Stands on the ground floor, open at the front (-Y) and, upstairs, at the back too."""
    h = S+12
    for sx in (-1, 1):
        for sy in (-1, 1):
            with at((sx*4.25, sy*4.25, 0), (0, 0, 30)):
                cyl((0, 0, .5), .58, 1, BR, b=.12, n=10)
                cyl((0, 0, h/2), .36, h-1.4, "oruler:satin" if sx*sy > 0 else V, b=.05, n=6)
                cyl((0, 0, h-.2), .42, 1.2, BR, b=.06, n=10)
                cyl((0, 0, h+1.0), .4, 1.5, "opink:rubber", b=.25, n=10)
    for s in (-1, 1):
        B((s*4.25, 0, h-.9), (.5, 8.4, .8), BRD, .1)
        B((0, s*4.25, h-.9), (8.4, .5, .8), BRD, .1)
    rbox((0, 0, h-1.1), (8.2, 8.2, .5), V, .3, .1, seg=2, bseg=1)
    cyl((0, 0, h-1.25), 1.6, .3, "g_warm", b=0, n=16)
    F(rounded(5.6, -.95, .95, .4, 3, .4), .3, BR, -4.45, .1, z=11.6)
    B((0, -4.4, 11.6), (8.6, .24, .4), BRD, .05)
    text("LIFT", (0, -4.76, 11.55), 1.25, "oink:satin", depth=.02, fine=1)
    return {"ground": 0}


def button():
    """The bell that calls the lift."""
    cyl((0, 0, .15), .75, .3, VD, b=.1, n=14)
    cyl((0, 0, 1.6), .22, 2.8, BR, b=.05, n=10)
    cyl((0, 0, 3.0), .95, .24, "oink:satin", b=.08, n=16)
    lathe([(.86, 3.12), (.84, 3.3), (.66, 3.62), (.3, 3.82), (0, 3.86)], BR, n=18)
    cyl((0, 0, 3.98), .16, .3, "ored:satin", b=.06, n=10)
    return {"ground": 0}


def exit_door():
    """The way back to the desk: a folder with a lit door. The wall behind it is y = 0."""
    holed(rounded(17, 0, 16, 2, 5), rounded(9.6, -1, 10.5, 1.8, 4), .9, V, 0, .2, 2)
    holed(rounded(12, 0, 11.8, 2.4, 4), rounded(9.6, -1, 10.5, 1.8, 4), .4, BR, -.85, .1)
    F(rounded(9.6, 0, 10.5, 1.8, 4), .06, "g_mint", -.06, 0)      # build.luau brings it forward: FORWARD
    F(rounded(13.4, 12.5, 15.1, .6, 3, .6), .3, "opaper:paper", -.85, .08)
    text("BACK TO THE DESK", (0, -1.16, 13.75), 1.18, "oink:paper", depth=.015, fine=1)
    for s in (-1, 1):
        post(s*7.2)
    return {"ground": 0}


def end_door():
    """One more door, at the end of the hall: the frame. Older and plainer than the fronts of the offices. The wall is y = 0, the way through 5.2 x 9."""
    a, top = L.END_DOOR["wide"]/2, L.END_DOOR["high"]
    hole = rounded(2*a, -1, top, .45, 3)
    F(rounded(3.6, 11, 13.1, .6, 3), .4, "oplinthD:paintwood", 0, .1, x=-1.3)
    holed(rounded(8.6, 0, 12.1, .9, 4), hole, .7, VD.split(":")[0]+":paintwood", .1, .14, 2)
    holed(rounded(2*a+.9, 0, top+.45, .7, 3), hole, .22, "oplinthD:paintwood", -.6, .06)
    for s in (-1, 1):                                       # one old pencil on each side, cut off at different heights
        with at((s*(a+1.0), -.95, 0)):
            h = 9.9 if s < 0 else 10.5
            cyl((0, 0, h/2+.3), .42, h, PINED, b=.07, n=6)
            B((0, .05, .16), (1.15, 1.1, .32), "oplinthD:paintwood", .08)
            B((0, .1, 3 if s < 0 else 6.2), (1.0, 1.0, .5), "opaper:paper", .05, (0, 4*s, 0))      # held by tape
    F(rounded(4.6, 9.72, 11.12, .22, 2, .22), .2, BRD, -.55, .06)                                   # the plate, empty
    holed(rounded(4.3, 9.86, 10.98, .16, 1, .16), rounded(4.06, 9.96, 10.88, .12, 1, .12), .07, BR, -.74, .01)
    for s in (-1, 1):
        screw((s*2.1, -.75, 10.42), .09, BRD)
    B((0, .1, .03), (2*a, 1.6, .08), BRD, .02)
    return {"ground": 0}


def end_leaf():
    """Its leaf. The origin is on the axis of the hinges, on the floor: it turns around the height. The gap below it stays open."""
    w, h, low = L.END_DOOR["wide"]-.12, L.END_DOOR["high"]-.1, L.END_DOOR["gap"]
    x, old = w/2+.06, "oviolet:paintwood"
    B((x, 0, (h+low)/2), (w-.02, .22, h-low-.02), "ovioletD:paintwood", .03)
    for y in (-.16, .16):
        for s in (-1, 1):
            B((x+s*(w/2-.38), y, (h+low)/2), (.76, .14, h-low), old, .04)
        for z, t in ((low+.5, 1.0), (4.3, .7), (h-.4, .8)):
            B((x, y, z), (w-1.4, .14, t), old, .04)
        with at((w-.34, y*1.3, 4.35), (90 if y < 0 else -90, 0, 0)):
            lathe([(.27, 0), (.27, .05), (.1, .08), (.1, .22), (.25, .32), (.27, .44), (.17, .55), (0, .57)], BR, n=14)
    for z in (1.4, h-1.3):
        cyl((.02, -.2, z), .11, .8, BRD, b=.03, n=8)
        B((.42, -.25, z), (.7, .05, .5), BRD, .02)


def end_room():
    """What the room behind it has besides its walls and its floor: the wall with the way in, the ceiling, the skirting and a blind window. y = 0 is its front."""
    x, a, top = W/2-1, L.END_DOOR["wide"]/2, L.END_DOOR["high"]
    b, lo, hi = L.WINDOW[0]/2, L.WINDOW[1], L.WINDOW[2]
    m = "oplum:board"
    quad((-x, 0, H), (-x, D, H), (x, D, H), (x, 0, H), m)
    for p, q, u, v in ((-x, -a, 0, H), (a, x, 0, H), (-a, a, top, H)):
        quad((q, 0, u), (p, 0, u), (p, 0, v), (q, 0, v), m)
    for s in (-1, 1):                                       # through the wall of the drawer
        quad(*[(s*a, *q) for q in (((-2, 0), (0, 0), (0, top), (-2, top)) if s < 0 else ((0, 0), (-2, 0), (-2, top), (0, top)))], "ovioletD:board")
        B((s*(x-.12), D/2, .32), (.24, D, .64), DESKD, .06), B((s*(x+a)/2, .12, .32), (x-a, .24, .64), DESKD, .06)
    quad((-a, -2, top), (-a, 0, top), (a, 0, top), (a, -2, top), "ovioletD:board")
    quad((-a, -2, .03), (a, -2, .03), (a, 0, .03), (-a, 0, .03), PINED)
    B((0, D-.12, .32), (2*x, .24, .64), DESKD, .06)
    out, hole = [(-b-.5, lo-.5), (b+.5, lo-.5), (b+.5, hi+.5), (-b-.5, hi+.5)], [(-b, lo), (b, lo), (b, hi), (-b, hi)]
    holed(out, hole, .9, PINED, D+.5, .1)
    B((0, D-.45, lo-.45), (2*b+1.8, .9, .3), PINED, .08)
    B((0, D+.1, (lo+hi)/2), (.28, .3, hi-lo), PINED, .05), B((0, D+.1, lo+(hi-lo)*.62), (2*b, .3, .28), PINED, .05)
    quad((-b, D+.3, lo), (b, D+.3, lo), (b, D+.3, hi), (-b, D+.3, hi), "oclip:satin")


def yonder():
    """What lies in the drawer behind the offices, seen through the windows: forgotten things as large as houses. 44 along X, front -Y."""
    z = 0
    for i, (w, d, h, m, a) in enumerate(((15, 11, 3.2, "ored:leather", 4), (14, 10.5, 2.6, "oteal:leather", -6), (14.5, 11, 4, "oblue:leather", 3), (13, 10, 2.8, "oamber:leather", -9), (12.5, 9.5, 3.4, "oplum:leather", 5), (13.5, 10, 3.6, "ogreen:leather", -4), (11.5, 9, 3, "ored:leather", 7))):
        with at((-13, 0, z), (0, 0, a)):
            B((0, 0, h/2), (w-.5, d-.5, h-.7), "opaper:paper", 0)
            for k in (0, h-.45):
                B((0, 0, k+.22), (w, d, .45), m, .1)
            B((0, -d/2+.1, h/2), (w, .5, h), m, .15)
        z += h
    with at((3.4, .5, 0)):                                   # a cup of pens
        lathe([(0, .2), (4.5, 0), (4.7, .4), (4.7, 13), (4.3, 13.2), (4.1, 12.6), (4.1, 9)], "opot:ceramic", n=22)
        lathe([(4.76, 4.5), (4.76, 8.5)], "ored:satin", n=22)
        for a, m, h in ((20, "oruler:satin", 24), (140, "oteal:satin", 26), (260, "ored:satin", 22), (80, "oviolet:satin", 25)):
            with at((2.3*cos(rad(a)), 2.3*sin(rad(a)), 3), (-9*sin(rad(a)), 9*cos(rad(a)), 0)):
                cyl((0, 0, h/2), 1.0, h, m, b=.1, n=6)
                cyl((0, 0, h+.9), 1.0, 2, "opink:rubber", b=.3, n=10)
    with at((15.5, -.5, 0)):                                 # a tape roll and a marble on a die
        with at((0, 2, 5.4), (90, 0, 12)):
            tube((0, 0, -2.2), 3.0, 5.4, 4.4, "oamber:satin", b=.2, n=24)
            tube((0, 0, -2.3), 2.5, 3.1, 4.6, "opaper:paper", b=.1, n=20)
        B((-3.5, -3.6, 2.2), (4.4, 4.4, 4.4), "opaper:satin", .6, (0, 0, 24), 2)
        ball((3.6, -4, 1.9), 1.9, "oteal:satin", n=16)
    with at((4, -5.4, 1.1), (0, 0, 8)):                      # a torch that somebody left on
        cyl((0, 0, 0), 1.0, 7, "ored:satin", (0, 90, 0), .15, 14)
        cyl((-4.2, 0, 0), 1.1, 1.8, BR, (0, 90, 0), .1, 16, 1.7)
        cyl((-5.12, 0, 0), 1.45, .1, "g_warm", (0, 90, 0), 0, 16)
    return {"ground": 0}


MODELS = {"Nameplate": nameplate, "RoomWall": wall, "RoomFloor": floor, "RoomTrim": trim, "Plinth": plinth(1.9), "PlinthHigh": plinth(2.9), "Shelf": shelf, "OfficeDesk": desk, "DeskBits": desk_bits,
          "OfficeChair": chair, "OfficeLamp": lamp, "Planter": planter, "LikeStamp": like, "VacantNote": vacant, "RulerEdge": ruler, "ClipRail": rail, "Carpet": carpet, "FoldStairs": stairs, "DrawerHandle": handle,
          "PencilLamp": pencil_lamp, "ArchiveBox": archive(), "ArchiveBoxB": archive(16, 13, 15, "oblue:board", "ochairD:board"), "NoteBlock": notes, "LiftCar": lift_car, "LiftFrame": lift_frame, "LiftBell": button,
          "ExitDoor": exit_door, "Yonder": yonder, "EndDoor": end_door, "EndDoorLeaf": end_leaf, "EndRoom": end_room}
for _name, _look in FRONTS.items():
    MODELS[_name] = lambda look=_look, low=_name.startswith("FrontLow"): front(*look, low=low)

if __name__ == "__main__":
    models(MODELS)
