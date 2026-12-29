"""Giant stationery, café pieces and small robots. Origin at the centre of the footprint, front facing -Y."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from places import book, pencil, leaves, lantern, grass


def stack(items):
    """Books from the bottom up: width, depth, height, colour, title, turn, title colour."""
    def make():
        z = 0
        for w, d, h, m, t, a, tm in items:
            book(w, d, h, m, t, z=z, a=a, tm=tm)
            z += h + .02
        return dict(ground=0, reach=5)
    return make


STACKS = {
    "BooksCorner": [(34, 26, 5, "navy", "GOOD IDEAS", 0, "white"), (30, 22, 4, "orange", "BIGGER PLANS", -5, "white")],
    "BooksCornerB": [(34, 26, 5, "darkred", "SILLIER JOBS", 0, "gold"), (30, 22, 4, "teal", "A BRIGHTER MONDAY", 6, "white")],
    "BooksA": [(34, 26, 5, "violet", "SAME DESK", 0, "white"), (32, 24, 4, "teal", "DIFFERENT DAY", 3, "gold")],
    "BooksB": [(28, 22, 5.5, "darkred", "BLAME", 0, "gold"), (27, 21, 5, "navy", "A HISTORY OF", -4, "white"), (25, 20, 4.5, "yellow", "SNACK LAW", 5, "ink")],
    "BooksC": [(58, 28, 7, "blue", "MEETINGS THAT COULD HAVE BEEN A NAP", 0, "white")],
    "BooksD": [(38, 26, 6, "green", "MORE NONSENSE", 0, "gold"), (36, 25, 5, "orange", "LIFT ETIQUETTE", 4, "white"), (33, 23, 6, "violet", "WHO APPROVED THIS", -5, "white")],
    "BooksLow": [(44, 14, 5, "teal", "ORDERS, VOL. 1", 0, "white")],
    "BooksLowB": [(44, 14, 5, "orange", "PAPER JAMS, VOL. 9", 0, "white")],
    "BooksHighB": [(44, 14, 6, "violet", "HOW TO LOOK BUSY", 0, "white"), (41, 13, 5, "yellow", "NAPS AT WORK", -2, "ink")],
    "BooksHigh": [(44, 14, 6, "darkred", "ORDERS, VOL. 2", 0, "gold"), (42, 13, 5, "navy", "COMPLAINTS, VOL. 47", 2, "white")],
}


def keyboard():
    """Eight giant keys. Centres match the collision steps: x -18.5 + 11 i + 2 j, y 5 - 10 j, height 2 + i + 2 j."""
    for j, row in enumerate(("SEND", "HELP")):
        for i, ch in enumerate(row):
            x, y, h = -18.5 + 11 * i + 2 * j, 5 - 10 * j, 2 + i + 2 * j
            m = "red" if ch == "P" else ("white", "cream")[(i + j) % 2]
            rbox((x, y, -.02), (9.8, 8.8, max(.4, h - 1.5)), "charcoal", 1.2, .15)
            rbox((x, y, h - 1.62), (9.2, 8.2, .24), ("g_cyan", "g_violet")[j], 1.2, 0)
            rbox((x, y, h - 1.4), (9, 8, 1.4), m, 1.4, .45, bseg=3)
            text(ch, (x - 1.6, y + 1.0, h), 3.6, "ink" if m != "red" else "white", (0, 0, 0), .03)
            box((x + 2.9, y - 2.8, h), (1.2, .5, .06), "g_mint", 0)
    return dict(ground=0, reach=4)


def notepad(m, w, h, title, face=False):
    def make():
        n = max(2, int(h / .5))
        for k in range(n):
            rbox((rnd.uniform(-.1, .1), rnd.uniform(-.1, .1), h * k / n), (w, w, h / n - .03), m if k % 3 else "paper", .2, .02, (0, 0, rnd.uniform(-1, 1)), 1, 1)
        rbox((0, 0, h - .06), (w, w, .08), m, .2, .02, (0, 0, .6), 1, 1)
        z = h + .02
        if face:
            tube((0, 0, z), w * .30, w * .325, .04, "navy", b=0, n=36)
            for s in (-1, 1):
                plate([(s * w * .1 + .035 * w * cos(t), w * .08 + .065 * w * sin(t)) for t in [2 * pi * i / 12 for i in range(12)]], .04, "navy", (0, 0, z), b=0)
            sector(w * .15, w * .18, 200, 340, .04, "navy", z, 0, 14)
        if title:
            text(title, (0, -w * .4 if face else 0, z), w * (1.22 / len(title) if face else .26), "navy", (0, 0, 0), .03)
        return dict(ground=0, reach=3)
    return make


def contract():
    """Loose contract sheet, 20 x 26, almost flat."""
    box((0, 0, .05), (20, 26, .1), "paper", 0)
    text("CONTRACT 404", (0, 10.2, .1), 1.9, "ink", (0, 0, 0), .02), box((0, 8.7, .11), (16, .16, .03), "ink", 0)
    for k in range(9):
        box((-.8 if k % 3 == 2 else 0, 7 - k * 1.25, .11), (12.4 if k % 3 == 2 else 15, .34, .03), "stone", 0)
    text("DELIVER ONE (1) MOON", (0, -5.6, .1), 1.05, "navy", (0, 0, 0), .02)
    with at((3.6, -9.4, .1), (0, 0, 14)):
        for w, d, m in ((9.6, 3.6, "red"), (9.0, 3.0, "paper")):
            box((0, 0, .02 if m == "red" else .03), (w, d, .04), m, 0)
        text("APPROVED-ISH", (0, 0, .05), .98, "red", (0, 0, 0), .02)
    sweep([(-8 + i * .5, -9.6 + .7 * sin(i * 1.9) * (1 - i / 22), .14) for i in range(20)], .09, "blue", 4)
    return dict(ground=0, reach=2)


def mousepad():
    rbox((0, 0, 0), (26, 26, .4), "matt", 2.4, .1, seg=5, bseg=1)
    bm = rbox_bm((25.6, 25.6, .1), 2.2, 0, 5)
    cut = rbox_bm((25, 25, 2), 1.9, 0, 5)
    bmesh.ops.translate(cut, vec=(0, 0, -1), verts=cut.verts)
    with at((0, 0, .36)):
        emit(carve(bm, [(cut, 0)]), "g_violet")
    text("PLEASE DO NOT CLICK", (0, 10.4, .42), 1.5, "mattL", (0, 0, 0), .02)
    with at((2, -2, .4)):                      # mouse, 10 x 14 x 5, with a cable leaving south
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=18, radius=1)
        for v in bm.verts:
            x, y, z = v.co
            v.co = (x * 5 * (1 - .12 * y), y * 7.1, max(0, z) * 4.9 * (1 - .16 * y) + (.0 if z > 0 else 0))
        emit(bm, "white", 60)
        rbox((0, 0, -.02), (10.3, 14.4, .5), "g_cyan", 5, 0, seg=8)
        box((0, 3.6, 4.0), (.16, 6, 1.6), "charcoal", 0, (-17, 0, 0))
        cyl((0, 3.4, 4.15), 1.05, .8, "charcoal", (0, 90, 0), .2), tube((-.45, 3.4, 4.15), .9, 1.12, .9, "g_mint", (0, 90, 0), 0)
        sweep(curve([(0, 7, .8), (0, 11, .5), (-5, 15, .4), (-4, 21, .4), (6, 26, .4), (4, 34, .4)], 7), .42, "charcoal", 8)
    return dict(ground=0, reach=4)


def pen():
    """Fountain pen, 62 long, 4 thick, along X."""
    with at((0, 0, 2.1), (0, 90, 0)):
        lathe([(0, -31), (1.1, -31), (1.7, -30), (1.95, -26), (2.05, -6), (2.0, 4)], "ink", n=20)
        lathe([(2.02, 4), (2.02, 4.8)], "g_cyan", n=20), lathe([(2.0, 4.8), (1.9, 16), (1.5, 21)], "ink", n=20)
        for z0, z1, r in ((-6.6, -5.4, 2.12), (15.4, 16.4, 2.0), (-31, -30, 1.75)):
            lathe([(r - .2, z0), (r, z0 + .15), (r, z1 - .15), (r - .2, z1)], "gold", n=20)
        lathe([(1.5, 21), (.9, 22.5), (0, 22.5)], "charcoal", n=16)
    with at((21.6, 0, 2.1)):
        plate([(0, -1.35), (3, -1.5), (9.4, 0), (3, 1.5), (0, 1.35)], .22, "gold", (0, 0, .2), b=.05), box((5.6, 0, .43), (6.4, .1, .04), "ink", 0)
    rbox((-19, 0, 4.1), (18, .9, .4), "gold", .4, .1), ball((-10.4, 0, 4.0), .65, "gold")
    return dict(ground=0, reach=3)


def eraser():
    rbox((-2.4, 0, 0), (7.6, 8, 5), "white", .7, .3), rbox((2.6, 0, -.0), (6.8, 8.2, 5.1), "blue", .3, .12), rbox((5.4, 0, 0), (1.4, 8.22, 5.12), "red", .3, .1)
    text("OOPS", (2.0, -4.12, 2.6), 1.9, "white"), text("OOPS", (2.0, 0, 5.12), 1.9, "white", (0, 0, 0), .03)
    return dict(ground=0, reach=3)


def crayon():
    pencil((-15, 0, 1.3), 30, 1.3, "orange")
    return dict(ground=0, reach=2)


def clip():
    """Oversized paperclip lying down, 14 long."""
    w = [(-5, -2), (4.6, -2), (6.6, 0), (4.6, 2), (-5.2, 2), (-6.8, .4), (-5.2, -1.2), (3.2, -1.2), (4.2, 0), (3.2, 1.2), (-3.4, 1.2)]
    sweep([(x, y, .36) for x, y in soft([(*p, 0) for p in w], 1.2, 4) for x, y in [(x, y)]] if False else [(p[0], p[1], .36) for p in soft([(a, b, 0) for a, b in w], 1.1, 4)], .34, "chrome", 8)
    return dict(ground=0, reach=2)


def pushpin():
    lathe([(0, 2.6), (1.9, 2.6), (2.2, 2.9), (2.1, 3.4), (1.1, 4.1), (.95, 6.4), (1.8, 7.0), (1.9, 7.5), (1.4, 7.9), (0, 7.9)], "red", n=20), cyl((0, 0, 1.3), .2, 2.7, "chrome", n=8, b=0)
    return dict(ground=0, reach=2)


def bigmug():
    """The other mug, 32 wide."""
    lathe([(0, .4), (13.6, .4), (14, 0), (15, 0), (15.8, 1), (16, 3), (16, 18), (16, 33), (16.1, 35), (15.6, 35.8), (14.8, 35.4), (14.6, 33), (14.6, 28)], "matt", n=56, angle=60)
    lathe([(0, 29), (14.6, 29)], "coffee", n=40)
    p = curve([(15, 0, 29), (20, 0, 30), (25, 0, 26), (25.6, 0, 18), (22, 0, 11.6), (15, 0, 10)], 6)
    sweep(p, 1.9, "matt", 14), tube((0, 0, 2.2), 15.9, 16.3, .5, "g_pink", b=0, n=56)
    for k, s in enumerate(("SMALL", "STAFF", "BIG", "PROBLEMS")):
        n = len(s)
        for i, ch in enumerate(s):
            a = (i - (n - 1) / 2) * 12.2
            with at((0, 0, 0), (0, 0, a)):
                text(ch, (0, -16.05, 26 - k * 5.2), 4.2, "white", depth=.08)
    return dict(ground=0, reach=6)


def phone():
    """Desk phone with a holo screen, 44 wide."""
    with at((0, 0, 0)):
        plate([(-17, 0), (17, 0), (17, 13), (13, 14.6), (-17, 5)], 40, "darkred", (-20, 0, 0), (90, 0, 90), 1.2, 3)
        with at((4, -2.4, 10.3), (15.4, 0, 0)):
            rbox((0, 0, -.2), (28, 26, .8), "charcoal", 2, .2), rbox((0, 8.6, .4), (24, 6.6, .4), "screen", 1, .1), text("99 MISSED CALLS", (0, 8.6, .82), 2.1, "g_cyan", (0, 0, 0), .03)
            for i in range(4):
                for j in range(3):
                    rbox((-8.4 + j * 5.8, 2.6 - i * 4.2, .3), (4.6, 3.2, 1.0), "cream", .8, .3), text("123456789*0#"[i * 3 + j], (-8.4 + j * 5.8, 2.6 - i * 4.2, 1.32), 2, "ink", (0, 0, 0), .02)
                rbox((10, 2.6 - i * 4.2, .3), (3.6, 3.2, 1.0), "charcoal", .8, .3), box((10, 2.6 - i * 4.2, 1.32), (2, .7, .1), "g_red" if i == 0 else "g_warm", 0)
    with at((-16.6, 0, 12.4), (15.4, 0, 0)):
        sweep(curve([(0, -16, 1), (0, -12, 4.2), (0, 0, 5.4), (0, 12, 4.2), (0, 16, 1)], 5), [2.6, 2.4, 2.2, 2.1, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.1, 2.2, 2.4, 2.6][:21], "darkred", 12)
        for s in (-1, 1):
            cyl((0, s * 15.4, .4), 4.0, 3.4, "darkred", b=.8), cyl((0, s * 15.4, -1.5), 3.1, .6, "charcoal", b=.1)
    sweep([(-21 - 2.4 * cos(i * .8), -14 - i * .19, 2.2 + 1.5 * sin(i * .8)) for i in range(90)], .42, "charcoal", 5)
    return dict(ground=0, reach=7)


def succulent():
    """Potted succulent, about 40 wide."""
    lathe([(0, 0), (11, 0), (12, .6), (15.6, 18), (16.6, 18.4), (16.8, 22), (16.2, 22.6), (15, 22.4), (14.6, 19.6)], "terra" if False else "brick", n=44), lathe([(0, 20), (14.8, 20)], "soil", n=40), tube((0, 0, 9), 13.8, 14.6, .7, "g_mint", b=0, n=44)
    for ring, (n, L, tilt, w) in enumerate(((9, 17, 24, 4.6), (8, 14.5, 44, 4.4), (6, 11.5, 62, 3.8), (4, 8.5, 78, 3.0))):
        for i in range(n):
            a = 360 / n * i + ring * 23
            with at((0, 0, 20.4), (0, 0, a)):
                t = rad(tilt)
                pts = [(1 + L * s * cos(t + s * .35), 0, L * s * sin(t + s * .35)) for s in [k / 6 for k in range(7)]]
                sweep(pts, [w * .5, w * .8, w * .96, w, w * .85, w * .5, .15], "leafA" if ring % 2 else "leafB", section=[(-1, 0), (-.55, -.34), (0, -.44), (.55, -.34), (1, 0), (.5, .16), (0, .2), (-.5, .16)], angle=70)
    return dict(ground=0, reach=7)


def speaker():
    """Smart speaker with a listening ring, 24 wide."""
    lathe([(0, 0), (11, 0), (12, 1.4), (12.4, 10), (12, 24), (10.6, 27.4), (8, 28.4), (0, 28.4)], "gunmetal", n=48)
    for k in range(16):
        tube((0, 0, 3.2 + k * 1.25), 12.0, 12.62, .6, "charcoal", b=0, n=48)
    tube((0, 0, 28.3), 7.0, 8.0, .3, "g_cyan", b=0, n=48), cyl((0, 0, 28.5), 2, .5, "white", b=.1)
    return dict(ground=0, reach=5)


def frame():
    """Photo of the original full-sized team, 40 wide."""
    with at((0, 0, 0), (-12, 0, 0)):
        rbox((0, 0, 17), (40, 34, 2.4), "brass", 1.4, .5, UPRIGHT), rbox((0, -2.2, 17), (34.6, 28.6, .5), "paper", .4, .1, UPRIGHT)
        rbox((0, -2.6, 19), (31, 21, .3), "teal", .3, 0, UPRIGHT), text("BEFORE BUDGET CUTS", (0, -2.8, 5.8), 2.0, "ink")
        for i, (m, h) in enumerate((("red", 9), ("yellow", 11), ("blue", 13), ("pink", 10), ("orange", 12))):
            x = -11 + i * 5.5
            rbox((x, -2.95, 9 + h / 2 - .6), (4.6, h * .62, .4), m, .8, 0, UPRIGHT), cyl((x, -3.05, 9 + h * .84), 1.75, .4, "tan", (90, 0, 0), 0, 14)
            for s in (-1, 1):
                box((x + s * .6, -3.3, 9 + h * .87), (.34, .06, .6), "ink", 0)
    box((0, 8.6, 12), (5, .8, 26), "woodD", .2, (22, 0, 0))
    return dict(ground=0, reach=5)


def trays():
    """In-tray, out-tray and the honest one."""
    for k, (t, m) in enumerate((("IN", "g_red"), ("OUT", "g_mint"), ("LATER", "g_warm"))):
        z = k * 9
        rbox((0, 0, z), (40, 30, 1), "gunmetal", 2, .2)
        for s in (-1, 1):
            rbox((s * 19.4, 0, z + .4), (1.2, 30, 4.6), "gunmetal", .4, .2)
            for y in (-13, 13):
                cyl((s * 19.4, y, z + 6.6), .55, 5, "chrome", n=10, b=0) if k < 2 else None
        rbox((0, 14.4, z + .4), (40, 1.2, 4.6), "gunmetal", .4, .2), rbox((0, -15.2, z + .2), (14, .8, 3.4), "white", .5, .15), text(t, (0, -15.66, z + 1.9), 2.2, "ink"), box((9.4, -15.1, z + .8), (2.4, .3, .5), m, 0)
        for j in range((7, 2, 9)[k]):
            box((rnd.uniform(-.8, .8), rnd.uniform(-1, .6), z + 1.2 + j * .42), (33, 26, .34), rnd.choice(("paper", "paper", "noteY", "noteB")), 0, (0, 0, rnd.uniform(-4, 4)))
    return dict(ground=0, reach=5)


# --- player-sized pieces -----------------------------------------------------------------------------

def bench():
    """Bench made from an eraser and two binder clips, 9 wide."""
    rbox((0, 0, 1.7), (9, 2.6, .6), "woodL", .4, .15), rbox((0, 1.25, 2.9), (9, .4, 1.7), "woodL", .15, .12, (-8, 0, 0))
    for s in (-1, 1):
        rbox((s * 3.4, .1, 0), (.7, 2.8, 1.75), "charcoal", .2, .12), rbox((s * 3.4, 1.4, 1.6), (.5, .4, 2.8), "charcoal", .1, .08, (-8, 0, 0)), box((s * 3.4, -1.34, .9), (.4, .08, .9), "g_cyan", 0)
    return dict(ground=0, reach=2)


def cafe(m):
    def make():
        lathe([(0, 0), (1.5, 0), (1.6, .2), (.3, .5), (.22, 2.7), (1.2, 2.9), (0, 2.9)], "charcoal", n=20), cyl((0, 0, 3.05), 2.5, .34, "white", b=.1, n=30), tube((0, 0, 2.86), 2.44, 2.56, .14, "g_warm", b=0, n=30)
        cyl((0, 0, 6), .16, 6, "steel", n=8, b=0)
        with at((0, 0, 8.4), (4, 3, 0)):         # cocktail umbrella
            n = 10
            for i in range(n):
                a0, a1 = 2 * pi * i / n, 2 * pi * (i + 1) / n
                am, R = (a0 + a1) / 2, 4.9
                bm = bmesh.new()
                v = [bm.verts.new(p) for p in ((0, 0, 1.7), (R * .55 * cos(a0), R * .55 * sin(a0), 1.0), (R * .55 * cos(a1), R * .55 * sin(a1), 1.0), (R * cos(a0), R * sin(a0), -.25), (R * .95 * cos(am), R * .95 * sin(am), .05), (R * cos(a1), R * sin(a1), -.25))]
                bm.faces.new((v[0], v[1], v[2])), bm.faces.new((v[1], v[3], v[4])), bm.faces.new((v[1], v[4], v[2])), bm.faces.new((v[2], v[4], v[5]))
                geo = bmesh.ops.duplicate(bm, geom=list(bm.faces))
                bmesh.ops.reverse_faces(bm, faces=[f for f in geo["geom"] if isinstance(f, bmesh.types.BMFace)])
                bmesh.ops.translate(bm, vec=(0, 0, -.05), verts=[f for f in geo["geom"] if isinstance(f, bmesh.types.BMVert)])
                emit(bm, m if i % 2 else "white", 30)
            ball((0, 0, 1.85), .3, "gold")
        for a in (20, 140, 260):
            x, y = 4.2 * cos(rad(a)), 4.2 * sin(rad(a))
            cyl((x, y, 1.75), .95, .4, m, b=.14, n=18), cyl((x, y, .85), .15, 1.6, "steel", n=8, b=0), cyl((x, y, .1), .8, .2, "charcoal", b=.05, n=16)
        for x, y in ((1.1, .5), (-1, -.8)):
            cyl((x, y, 3.5), .3, .6, "ceramic", n=10, b=.05), cyl((x, y, 3.82), .24, .05, "coffee", n=10, b=0)
        return dict(ground=0, reach=3)
    return make


def lamppost():
    """Futuristic lantern, 11 tall."""
    lathe([(0, 0), (1.05, 0), (1.1, .5), (.5, .9), (.3, 1.4), (.26, 8.6), (0, 8.6)], "charcoal", n=14), tube((0, 0, 1.6), .28, .42, .3, "g_cyan", b=0, n=14)
    sweep(soft([(0, 0, 8), (0, 0, 10.6), (0, -2.0, 10.6), (0, -2.0, 9.9)], .9, 4), .2, "charcoal", 8)
    with at((0, -2.0, 10.3)):
        lantern((0, 0, 0), 1.35, .3)
    return dict(ground=0, reach=2)


def planter():
    """Bottle-cap planter with leaves and flowers, 6 wide."""
    n = 21
    plate([((3 + .16 * (i % 2)) * cos(pi * i / n), (3 + .16 * (i % 2)) * sin(pi * i / n)) for i in range(2 * n)], 1.7, "teal", b=.1, seg=1), cyl((0, 0, 1.68), 2.75, .1, "soil", b=0, n=24)
    ico((0, 0, 2.4), (2.3, 2.3, 1.5), "leafC", 2, .3, .8, seed=3), leaves((0, 0, 2.4), (2.4, 2.4, 1.7), 110, ("leafA", "leafB", "leafB"), (.45, .8))
    for i in range(7):
        a = i * 2.4
        x, y, z = 1.7 * cos(a), 1.7 * sin(a), 3.5 + .5 * sin(i * 3)
        m = ("pink", "noteY", "white")[i % 3]
        for k in range(5):
            ball((x + .26 * cos(1.257 * k), y + .26 * sin(1.257 * k), z), (.21, .21, .11), m, n=6)
        ball((x, y, z + .06), .16, "gold", n=6)
    return dict(ground=0, reach=2)


def string(L=26, sag=2.6, n=9):
    """Bulbs on a wire along X. Ends at z 0."""
    def make():
        f = lambda t: (-L / 2 + L * t, 0, -sag * 4 * t * (1 - t))
        sweep([f(i / 16) for i in range(17)], .07, "charcoal", 5)
        for i in range(n):
            x, y, z = f((i + .5) / n)
            cyl((x, y, z - .18), .14, .3, "charcoal", n=6, b=0), ball((x, y, z - .56), (.32, .32, .4), "g_warm", n=8)
        return dict(ground=None, reach=1)
    return make


def drone():
    """Delivery drone carrying a very small parcel, 5 wide."""
    rbox((0, 0, 0), (2.4, 3, 1.1), "white", .6, .3), rbox((0, -1.5, .3), (1.6, .2, .5), "ink", .2, .05)
    for s in (-1, 1):
        cyl((s * .4, -1.62, .55), .16, .1, "g_cyan", (90, 0, 0), 0, 8)
        for t in (-1, 1):
            sweep([(s * .9, t * 1.1, .8), (s * 2.1, t * 2.0, 1.1)], .15, "charcoal", 6), cyl((s * 2.1, t * 2.0, 1.2), .25, .5, "charcoal", n=8, b=.05), tube((s * 2.1, t * 2.0, 1.1), .95, 1.1, .25, "yellow", b=.05, n=16), cyl((s * 2.1, t * 2.0, 1.36), .92, .04, "gunmetal", n=14, b=0)
        box((s * .8, 0, -.5), (.12, .12, 1.1), "steel", 0)
    rbox((0, 0, -2.1), (1.9, 1.9, 1.6), "tan", .1, .08), box((0, 0, -1.3), (.4, 1.94, 1.64), "red", 0), box((0, 0, -1.3), (1.94, .4, 1.64), "red", 0)
    return dict(ground=None, reach=1.5)


def robot():
    """Greeter robot, 5 tall."""
    lathe([(0, .5), (.9, .5), (1.05, .8), (.9, 1.3), (0, 1.3)], "charcoal", n=18), tube((0, 0, .55), .7, .95, .12, "g_cyan", b=0, n=18)
    rbox((0, 0, 1.4), (2.1, 1.6, 1.9), "white", .5, .3), rbox((0, -.78, 1.9), (1.2, .14, .8), "charcoal", .15, .04), box((-.25, -.87, 2.3), (.4, .05, .3), "g_mint", 0), box((.3, -.87, 2.3), (.22, .05, .3), "g_warm", 0)
    cyl((0, 0, 3.4), .3, .3, "charcoal", n=10, b=0), rbox((0, 0, 3.5), (2.5, 1.9, 1.6), "white", .6, .35), rbox((0, -.93, 3.8), (1.9, .16, 1.0), "ink", .4, .05)
    for s in (-1, 1):
        cyl((s * .42, -1.04, 4.36), .2, .08, "g_cyan", (90, 0, 0), 0, 10), ball((s * 1.35, 0, 2.9), .32, "charcoal", n=8)
    sector(.2, .28, 200, 340, .06, "g_cyan", 0, 0, 8) if False else None
    sweep([(-1.35, 0, 2.9), (-1.8, -.2, 2.1), (-1.6, -.7, 1.6)], .2, "white", 7), sweep([(1.35, 0, 2.9), (2.1, -.3, 3.5), (2.2, -.4, 4.4)], .2, "white", 7), ball((2.2, -.4, 4.6), .36, "charcoal", n=8), ball((-1.55, -.8, 1.5), .32, "charcoal", n=8)
    cyl((0, 0, 5.4), .07, .7, "steel", n=6, b=0), ball((0, 0, 5.8), .2, "g_red", n=8), box((.0, -1.06, 1.62), (.9, .04, .16), "navy", 0)
    return dict(ground=0, reach=1.5)


MODELS = {**{k: stack(v) for k, v in STACKS.items()}, "Keyboard": keyboard, "Note1": notepad("noteY", 10, 1, "GOOD"), "Note2": notepad("noteP", 10, 2, "JOB"),
          "Note3": notepad("noteB", 10, 3, "SO"), "Note4": notepad("noteG", 10, 4.5, "FAR"), "NoteBig": notepad("noteY", 18, 4, "THANK YOU, PROBABLY", True), "NoteBigLow": notepad("noteP", 18, 2, "MISTAKES WELCOME", True),
          "Contract": contract, "MousePad": mousepad, "Pen": pen, "Eraser": eraser, "Pencil": crayon, "Clip": clip, "PushPin": pushpin, "BigMug": bigmug, "Phone": phone, "Succulent": succulent,
          "Speaker": speaker, "PhotoFrame": frame, "Trays": trays, "Bench": bench, "CafeRed": cafe("red"), "CafeTeal": cafe("teal"), "CafeYellow": cafe("yellow"), "LampPost": lamppost, "Planter": planter,
          "StringLights": string(), "Drone": drone, "Greeter": robot}
if __name__ == "__main__":
    run(MODELS)
