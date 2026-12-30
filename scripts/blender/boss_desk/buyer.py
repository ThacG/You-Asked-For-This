"""The stand in the lobby that buys what a crew brings home, after assets/previews/Concept_Buyer_A.png: an old cash register that is a
shop, and a raccoon behind the counter. All pieces share one origin on the floor below the middle of the register, front towards -Y.
The head turns around HEAD and the arm with the magnifier around ARM, see src/lobby/client/Controllers/StallController.luau.

    BOSSDESK=<repo>/assets/.local/CapsuleRun/Lobby make.sh build buyer.py [names], then python scripts/materials/bake.py Lobby
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("KIT_FONT", "C:/Windows/Fonts/georgiab.ttf")
from kit import *
import sculpt as sc

SIDE = (90, 0, 90)                             # an outline of (y, z) that runs along +X
CREAM, GREEN, BRASS, WOOD, DARKW = "enamel:rustpaint", "enamelG:paint", "brass:metal", "woodM:wood", "woodD:wood"
L0, L1, R0, R1 = -10, -3.8, 7.2, 10            # the two cheeks of the register, the shop is between them
COON = (3.1, -.35)                              # where the raccoon stands
HEAD, ARM = (3.1, -.4, 6.2), (1.4, -.5, 5.6)


def rim(pts, w, m, x, z0=0):
    """A flat brass line around an outline that lies in a plane."""
    line = [(*p, z0) for p in pts]
    sweep(line, w, m, 4, closed=True)


def panel(c, size, rot=(0, 0, 0)):
    """Green enamel let into the cream, with a brass line around it. Lies in XY, faces up."""
    w, h = size
    with at(c, rot):
        emit(rbox_bm((w, h, .16), .34, .05, 3, 1), GREEN)
        q = soft([(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], .5, 3, True)
        rim(q, .09, BRASS, 0, .12)


def screws(pts, rot=(90, 0, 0)):
    for p in pts:
        with at(p, rot):
            lathe([(.2, 0), (.17, .09), (0, .14)], BRASS, n=7)


def cheeks():
    left = soft([(-5, .9), (5, .9), (5, 10.2), (4, 11.2), (.7, 11.2), (-.4, 10.4), (-3.9, 5.2), (-5, 4.4)], .7, 2, True)
    right = soft([(-4.2, .9), (5, .9), (5, 11), (3.8, 12), (.6, 12), (-1.2, 11), (-3.0, 7.6), (-3.7, 4.6)], .9, 2, True)
    for x0, x1, line in ((L0, L1, left), (R0, R1, right)):
        plate(line, x1 - x0, CREAM, (x0, 0, 0), SIDE, .32, 2)
    # sides
    def inner(line, k):
        cy, cz = sum(p[0] for p in line) / len(line), sum(p[1] for p in line) / len(line)
        return [(cy + (y - cy) * k, cz + (z - cz) * k) for y, z in line]
    for x, line, s in ((R1, inner(right, .8), 1), (L0, inner(left, .8), -1)):
        plate(line, .16, GREEN, (x - .04 if s > 0 else x - .12, 0, 0), SIDE, .04, 1)
        with at((x + s * .1, 0, 0), SIDE):
            rim(line, .1, BRASS, 0)
    # the skirt all around
    rbox((0, 0, 0), (20.5, 10.7, .62), BRASS, .6, .14, seg=3)
    rbox((0, 0, .5), (20.1, 10.3, .8), CREAM, .5, .2, seg=3)
    # keys
    turn = math.degrees(math.atan2(5.2, 3.5))
    with at((-6.9, -2.32, 7.92), (turn, 0, 0)):
        panel((0, 0, 0), (5.1, 5.5))
        for k, label in enumerate("789456123"):
            key((-1.5 + k % 3 * 1.5, 1.92 - k // 3 * 1.28, .16), label)
        key((-1.5, -1.92, .16), "0")
        with at((.75, -1.92, .16)):
            emit(rbox_bm((2.4, 1.1, .3), .5, .08, 4, 1), "ink:rubber")
            with at((0, 0, .26)):
                emit(rbox_bm((2.3, 1.0, .3), .46, .1, 4, 2), BRASS)
            with at((0, 0, .5)):
                emit(rbox_bm((2.05, .78, .12), .36, .04, 4, 1), "cream:plastic")
            sweep([(.45, .16, .64), (.45, -.08, .64), (-.4, -.08, .64)], .035, "ink:plastic", 4)
            plate([(-.62, -.08), (-.34, .1), (-.34, -.26)], .05, "ink:plastic", (0, 0, .61), b=0)
    panel((-6.9, -4.96, 2.75), (4.7, 2.3), UPRIGHT)
    screws([(x, -5.13, z) for x in (-9, -4.8) for z in (1.9, 3.6)])
    screws([(x, -3.98, 2.4) for x in (7.75, 9.45)])
    crank()


def key(c, label):
    with at(c):
        lathe([(.62, 0), (.6, .18)], "ink:rubber", n=12)
        lathe([(.5, .1), (.56, .4), (.45, .5)], BRASS, n=14)
        lathe([(.45, .46), (0, .51)], "cream:plastic", n=12)
        text(label, (0, 0, .51), .62, "ink:plastic", (0, 0, 0), .012, fine=1)


def crank():
    with at((R1 + .08, -.3, 6.3), (0, 90, 0)):
        lathe([(1.5, 0), (1.5, .16), (1.36, .26), (1.1, .2), (.95, .2), (.8, .34), (0, .36)], BRASS, n=28)
        cyl((0, 0, .5), .42, .5, BRASS, b=.1, n=14)
        sweep([(0, 0, .62), (0, -.5, .8), (0, -1.5, .9)], [.3, .24, .2], BRASS, 10)
        cyl((0, -1.55, 1.25), .13, .9, "steel:metal", b=.03, n=10)
        ball((0, -1.55, 1.85), (.46, .46, .56), BRASS, n=14)


def shop():
    x0, x1 = L1 - .1, R0 + .1
    mid, wide = (x0 + x1) / 2, x1 - x0
    box((mid, 4.6, 6), (wide, .7, 10.4), CREAM, .1)
    for k in range(9):                         # boards at the back
        w = wide / 9
        box((x0 + w * (k + .5), 4.12, 7), (w + .02, .22, 7), "woodM:planks" if k % 2 else "woodD:planks", .03, seg=1, grain=2)
    for s, x in ((1, x0 + .16), (-1, x1 - .16)):
        box((x, 1, 7), (.2, 6.4, 7), "woodD:planks", .03, seg=1, grain=1)
        box((x + s * .2, -1.9, 7.2), (.42, .5, 6), DARKW, .06, seg=1)                   # posts
    box((mid, 1.4, 10.7), (wide, 6.6, 1.1), CREAM, .2)
    box((mid, .6, 10.17), (wide - 1.6, .5, .14), "g_warm", 0)                              # light above the shopkeeper
    box((mid, .4, 3.6), (wide, 8, .5), DARKW, .05, seg=1)
    for z in (6.1, 7.9):                       # shelves with boxes and jars
        box((x0 + 1.5, 3.5, z), (2.6, 1, .14), WOOD, .03, seg=1)
        box((x1 - 1.4, 3.5, z), (2.3, 1, .14), WOOD, .03, seg=1)
    for x, z, w, h, m in ((-3.3, 6.17, .8, .7, "tan:paper"), (-2.3, 6.17, .7, 1.0, "crust:paper"), (-3.1, 7.97, 1.0, .6, "woodL:paper"), (-2.1, 7.97, .6, .9, "enamelG:paint"), (5.4, 6.17, .8, .9, "tan:paper"), (6.4, 6.17, .6, .5, "darkred:paint"), (5.9, 7.97, 1.2, .7, "crust:paper")):
        slab((x, 3.45, z), (w, .7, h), m, .05, seg=1)
    # counter
    box((mid, -3.25, 4.5), (wide + .1, 3.5, .46), WOOD, .1, grain=0)
    box((mid, -4.98, 4.5), (wide + .1, .12, .3), BRASS, .04, seg=1)
    box((mid, -4.5, 2.6), (wide, .5, 3.4), DARKW, .05, seg=1)


def drawer():
    x0, x1, y0, y1 = -3.7, 7.9, -8.1, -4.7
    mid, wide = (x0 + x1) / 2, x1 - x0
    box((mid, (y0 + y1) / 2, 1.35), (wide, y1 - y0, .3), DARKW, .05, seg=1)
    with at((mid, -6.4, 2.75), (18, 0, 0)):
        box((0, 0, 0), (wide - .2, 3.4, .16), DARKW, 0)
    cut = [(y0 + .1, 1.4), (y1, 1.4), (y1, 4.35), (y0 + .1, 3.1)]
    for k in range(6):
        w = .22 if 0 < k < 5 else .34
        plate(cut, w, WOOD if 0 < k < 5 else DARKW, (x0 + (wide - .34) * k / 5 + (.17 if k else 0) - (w / 2 if k else 0), 0, 0), SIDE, .04, 1)
    box((mid, y0, 2.0), (wide + .2, .42, 2.0), GREEN, .1)                              # its front
    for z in (1.02, 3.0):
        box((mid, y0 - .06, z), (wide + .34, .5, .17), BRASS, .05, seg=1)
    for x in (x0 - .02, x1 + .02):
        box((x, y0 - .06, 2.0), (.17, .5, 2.1), BRASS, .05, seg=1)
    screws([(x, y0 - .22, z) for x in (x0 + .4, x1 - .4) for z in (1.4, 2.62)])
    with at((1.7, y0 - .2, 1.85), UPRIGHT):     # the cup to pull it by
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=10, radius=1)
        for co, no in (((0, 0, 0), (0, 0, -1)), ((0, -.3, 0), (0, -1, 0))):
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no, clear_outer=True)
        with at((0, 0, 0), (0, 0, 0), (1.35, .92, .6)):
            emit(bm, BRASS, 60)
        lathe([(1.5, 0), (1.5, .07), (1.32, .1)], BRASS, scale=(1, .72, 1), n=20, arc=206, start=-13)
    goods([x0 + .17 + (wide - .34) * (k + .5) / 5 for k in range(5)])
    with at((6.3, y0 - .32, 1.95), (-4, 5, 0)):
        box((0, 0, 0), (2.5, .05, 2.3), "noteY:paper", .01, seg=1)
        os.environ["KIT_FONT"] = "C:/Windows/Fonts/arialbd.ttf"
        text("NO", (0, -.03, .45), .62, "ink:paper", UPRIGHT, .012, fine=1)
        text("QUESTIONS", (0, -.03, -.22), .4, "ink:paper", UPRIGHT, .012, spacing=.92, fine=1)
        os.environ["KIT_FONT"] = "C:/Windows/Fonts/georgiab.ttf"
        sweep([(-.75, -.05, -.62), (0, -.05, -.55), (.8, -.05, -.6)], .03, "ink:paper", 4)
        ball((0, -.12, .98), (.17, .14, .17), BRASS, n=10)


def goods(at_x):
    y, z, tilt = -6.55, 2.88, (18, 0, 0)
    with at((at_x[0], y, z), tilt):            # coins
        for x, yy, n, m in ((-.52, .35, 5, "gold:metal"), (.42, .4, 7, "gold:metal"), (-.6, -.55, 4, "steel:metal"), (.28, -.55, 5, "steel:metal")):
            for k in range(n):
                cyl((x + .03 * (k % 3 - 1), yy + .03 * (k % 2), .12 + k * .13), .42, .12, m, b=0, n=14)
    with at((at_x[1], y, z), (18, 14, 12)):
        lathe([(0, 0), (.5, 0), (.64, .14), (.64, 1.42), (.52, 1.6), (.5, 1.54), (0, 1.54)], ["steel:metal", "steel:metal", "red:paint", "steel:metal", "steel:metal", "steel:metal"], n=20)
        sector(.645, .65, 0, 1, .01, "red", 0)
        for k in range(6):                     # a white wave around it
            a = k * 22.5 - 170
            box((.65 * cos(rad(a)), .65 * sin(rad(a)), .62 + .22 * sin(rad(a * 2))), (.03, .27, .24), "white:paint", 0, (0, 0, a))
        box((0, .1, 1.58), (.16, .42, .04), "chrome:metal", .01, seg=1)
    with at((at_x[2], y, z), tilt):            # the mug that smiles, like the big one
        lathe([(0, 0), (.62, 0), (.72, .1), (.74, 1.5), (.7, 1.56), (.63, 1.5), (.61, .3), (0, .3)], "ceramic:ceramic", n=20)
        torus((.86, 0, .8), .4, .11, "ceramic:ceramic", UPRIGHT, 14, 6)
        for s in (-1, 1):
            ball((s * .24 - .1, -.72, .95), (.07, .04, .11), "ink:plastic", n=8)
        sweep([(-.36, -.69, .66), (-.22, -.72, .54), (.02, -.72, .54), (.16, -.71, .66)], .035, "ink:plastic", 5)
    with at((at_x[3], y, z), tilt):
        pineapple()
    with at((at_x[4], y - .05, z), tilt):
        squid()


def pineapple():
    ball((0, 0, .72), (.68, .68, .8), "crust:food", n=14)
    for k in range(5):
        t = -34 + k * 26
        for j in range(8):
            a = j * 45 + k * 22
            d = Vector((cos(rad(a)) * cos(rad(t)), sin(rad(a)) * cos(rad(t)), sin(rad(t))))
            with at((d.x * .67, d.y * .67, .72 + d.z * .79), (0, 90 - t, a)):
                lathe([(.24, -.03), (0, .1)], "gold:food", n=4)
    for ring, (n, tilt, long) in enumerate(((7, 62, .75), (6, 38, .95), (4, 14, 1.05))):
        for j in range(n):
            with at((0, 0, 1.42), (0, tilt, j * 360 / n + ring * 25)):
                loft([[(-.13, 0, 0), (0, -.05, 0), (.0, .05, 0)][:0] or [(0, -.15, 0), (.05, 0, 0), (0, .15, 0), (-.03, 0, 0)], [(.02, -.13, long * .5), (.07, 0, long * .5), (.02, .13, long * .5), (0, 0, long * .5)], [(.16, -.01, long), (.17, 0, long), (.16, .01, long), (.15, 0, long)]], "leafA:leaf", 60)


def squid():
    body = sc.join(sc.ball((0, 0, .8), (.62, .55, .55)), sc.rod((0, 0, 1.0), (.08, 0, 1.75), .45, .12), sc.ball((-.42, .05, 1.42), (.3, .12, .22), (0, 30, 0)), sc.ball((.5, .05, 1.42), (.3, .12, .22), (0, -30, 0)),
                   *[sc.path([(.4 * cos(a), .4 * sin(a), .5), (.8 * cos(a), .75 * sin(a), .2), (1.02 * cos(a), .95 * sin(a), .22)], [.2, .17, .1]) for a in (rad(t) for t in range(-170, 180, 45))], k=.2)
    sc.sculpt(body, (-1.3, -1.2, -.1), (1.3, 1.2, 2.0), "lilac:cloth", 420, 60)
    for s in (-1, 1):
        ball((s * .24, -.52, .84), (.09, .06, .11), "ink:plastic", n=8), ball((s * .42, -.44, .66), (.1, .05, .06), "pink:cloth", n=7)
    sweep([(-.1, -.56, .7), (0, -.58, .65), (.1, -.56, .7)], .025, "ink:plastic", 4)


def sign():
    top = [(-6.1, 0), (6.1, 0), (6.1, 1.55), (5.6, 2.1), (4.6, 2.2), (3.4, 2.35), (2.0, 2.95), (.9, 3.2), (0, 2.95), (-.9, 3.2), (-2.0, 2.95), (-3.4, 2.35), (-4.6, 2.2), (-5.6, 2.1), (-6.1, 1.55)]
    line = soft(top, .5, 2, True)
    def shrink(k):
        out, n = [], len(line)
        for i, (x, z) in enumerate(line):
            a, b = Vector(line[i - 1]), Vector(line[(i + 1) % n])
            t = (b - a).normalized()
            out.append((x - t.y * k, z + t.x * k))
        return out
    with at((1.5, -1.9, 11.5), (0, 0, 0)):
        with at((0, .5, 0), UPRIGHT):
            plate(line, .62, BRASS, b=.12)
        with at((0, -.05, 0), UPRIGHT):
            plate(shrink(.24), .16, GREEN, b=.04, seg=1)
        with at((0, -.2, 0), UPRIGHT):
            rim(shrink(.42), .045, "gold:metal", 0)
        for s in (-1, 1):                      # curls on top
            sweep([(s * x, -.1, z) for x, z in curve([(1.7, 2.9), (.95, 3.35), (.25, 3.25), (.12, 2.8), (.45, 2.6), (.66, 2.85), (.45, 3.0)], 4)], .11, BRASS, 6)
        text("WE BUY IT", (0, -.2, 1.22), 1.62, "coonL:paint", UPRIGHT, .1, spacing=1.04, fine=1)
        for s in (-1, 1):
            for a in (-22, 0, 22):
                box((s * (4.95 + .1 * abs(a) / 22 * -1), -.24, 1.22 + a * .024), (.62, .08, .09), "coonL:paint", .02, (0, s * -a, 0), 1)
        screws([(s * 5.65, -.2, .42) for s in (-1, 1)])


def awning():
    x0, n, w = -4.0, 12, 12.2 / 12
    fall = [(-1.4, 11.5), (-2.6, 11.42), (-3.6, 11.15), (-4.5, 10.75), (-5.1, 10.3)]
    for k in range(n):
        m = "awning:canvas" if k % 2 == 0 else "coonL:canvas"
        a, b = x0 + k * w, x0 + (k + 1) * w
        loft([[(a, y, z), (b, y, z), (b, y + .03, z - .1), (a, y + .03, z - .1)] for y, z in fall], m, 50)
        flap = [(a, 0), (b, 0), (b, -.4), (b - w * .25, -.72), (b - w * .5, -.4), (a + w * .25, -.72), (a, -.4)]
        with at((0, -5.06, 10.33), (90 - 6, 0, 0)):
            plate(flap, .07, m, b=0)
    sweep([(x0 - .7, -1.7, 11.12), (x0 + 12.2 + .1, -1.7, 11.12)], .16, BRASS, 8)
    # the roll of paper it is torn off
    with at((8.6, .6, 13.1)):
        for x in (-1.45, 1.17):
            cheek = soft([(-1.5, -1.3), (1.6, -1.3), (1.6, .3), (.9, 1.25), (-.4, 1.25), (-1.5, .1)], .5, 3, True)
            plate(cheek, .28, CREAM, (x, 0, 0), SIDE, .08, 2)
            with at((x + (0 if x < 0 else .28), 0, 0), (0, 90 if x > 0 else -90, 0)):
                lathe([(.34, 0), (.32, .1), (.16, .16), (0, .17)], BRASS, n=12)
        cyl((0, .1, .1), 1.12, 2.3, "paper:paper", (0, 90, 0), .04, 24)
        paper = [(-.6, 1.0), (-1.4, .55), (-1.9, -.4), (-2.3, -1.35)]
        loft([[(-1.0, y, z), (1.0, y, z), (1.0, y + .06, z - .05), (-1.0, y + .06, z - .05)] for y, z in paper], "paper:paper", 60)
        sweep([(-1.3, -1.5, -.3), (1.3, -1.5, -.3)], .09, BRASS, 8)


def lantern(c):
    with at(c):
        torus((0, 0, 1.2), .17, .05, BRASS, UPRIGHT, 10, 5)
        lathe([(.08, 1.05), (.12, .95), (.3, .85), (.62, .55), (.66, .47), (.5, .46), (0, .46)], BRASS, n=6)
        lathe([(0, .47), (.42, .47), (.36, -.5), (0, -.5)], "g_warm", n=6)
        for a in range(0, 360, 60):
            sweep([(.5 * cos(rad(a)), .5 * sin(rad(a)), .48), (.43 * cos(rad(a)), .43 * sin(rad(a)), -.52)], .045, BRASS, 4)
        lathe([(0, -.5), (.52, -.5), (.56, -.6), (.36, -.74), (.12, -.8), (0, -.92)], BRASS, n=6)


def pipes():
    for s, x, y in ((-1, -3.55, -5.0), (1, 7.75, -5.0)):
        a = (x + s * 1.35, -1.9 if s < 0 else -2.2, 9.6 if s > 0 else 9.9)
        sweep(curve([a, (x + s * 1.35, y + .9, 9.7), (x + s * .9, y + .1, 9.55), (x, y, 9.5)], 5), .17, BRASS, 10)
        for p, rot in ((a, UPRIGHT), ((x - s * .1, y, 9.5), (0, 90, 0))):
            with at(p, rot):
                lathe([(.3, -.14), (.36, 0), (.3, .14)], BRASS, n=12)
        sweep([(x, y, 9.4), (x, y, 8.62)], .045, BRASS, 5)
        lantern((x, y, 7.4))


def mat():
    rbox((1.4, -11.6, 0), (9.2, 3.9, .16), "mint:rubber", .5, .06, seg=4)
    with at((1.4, -11.6, .17)):
        q = soft([(-4.2, -1.55), (4.2, -1.55), (4.2, 1.55), (-4.2, 1.55)], .5, 3, True)
        sweep([(*p, 0) for p in q], .05, "white:rubber", 4, closed=True)
        for line in ([(-1.35, .85), (-.95, .85), (-.6, -.45), (.95, -.45)], [(-.85, .5), (1.2, .5), (.95, -.15), (-.68, -.15)], [(-.2, .5), (-.12, -.15)], [(.5, .5), (.42, -.15)]):
            sweep([(x, y, 0) for x, y in line], .055, "white:rubber", 3)
        for x in (-.4, .75):
            torus((x, -.8, 0), .16, .05, "white:rubber", n=12, k=5)
        for s in (-1, 1):
            for a in (-24, 0, 24):
                box((s * 2.6, a * .028, 0), (.75, .1, .06), "white:rubber", 0, (0, 0, s * a))


def stall():
    for part in (cheeks, shop, drawer, sign, awning, pipes, mat):
        before = len(TRIS)
        part()
        print("PART", part.__name__, len(TRIS) - before)
    with at((.6, -3.7, 4.74)):                # what the shopkeeper is looking at
        cyl((0, 0, .03), 1.0, .06, "leather:leather", b=.01, n=20)
        lathe([(0, .06), (.66, .06), (.74, .16), (.76, 1.3), (.72, 1.36), (.65, 1.3), (.62, .3), (0, .3)], "gold:metal", n=24)
        torus((.88, 0, .74), .36, .1, "gold:metal", UPRIGHT, 16, 7)
    return dict(reach=3)


# ---------------------------------------------------------------- the shopkeeper

FUR, MASK, PALE, SHIRT, VEST = "coon:fur", "coonD:fur", "coonL:fur", "cream:cloth", "mustard:cloth"


def body():
    with at((*COON, 0)):
        torso = sc.join(sc.ball((0, .1, 4.7), (1.72, 1.3, 1.75)), sc.ball((0, .1, 3.7), (1.75, 1.35, 1.0)), k=.6)
        opening = lambda p: np.abs(p[:, 0]) - .52 * (p[:, 2] - 4.75)
        sides, top = lambda p: np.abs(p[:, 0]) - 1.42, lambda p: p[:, 2] - 5.95

        def tone(p):
            q = np.array([p], np.float32)
            return SHIRT if p[1] < 0 and opening(q)[0] < 0 or sides(q)[0] > 0 or top(q)[0] > 0 else None
        sc.sculpt(torso, (-1.9, -1.5, 3.2), (1.9, 1.6, 6.6), VEST, 1300, 80, tone=tone, lines=(opening, sides, top))
        for s in (-1, 1):                      # collar
            with at((s * .42, -1.02, 6.0), (24, s * 22, s * -16)):
                plate([(-.42, .3), (.42, .3), (.36, -.12), (s * -.2, -.46), (-.36, -.12)], .1, SHIRT, (0, 0, 0), UPRIGHT, .03, 1)
        with at((0, -1.16, 5.82), (-14, 0, 0)):
            plate([(-.2, .2), (.2, .2), (.12, -.12), (-.12, -.12)], .16, "darkgreen:cloth", rot=UPRIGHT, b=.04, seg=1)
            plate([(-.12, -.12), (.12, -.12), (.26, -.85), (0, -1.1), (-.26, -.85)], .1, "darkgreen:cloth", rot=UPRIGHT, b=.03, seg=1)
        for z in (4.9, 4.45):
            ball((-.02, -1.27, z - .1), (.1, .06, .1), BRASS, n=8)
        with at((.92, -1.06, 5.22), (-10, 0, 26)):
            box((0, 0, 0), (.72, .08, .52), "coonL:paper", .03, seg=1)
            box((0, -.05, -.06), (.42, .03, .2), GREEN, 0), box((0, -.06, .1), (.46, .05, .1), "awning:cloth", 0)
        arm(1, ((1.45, 0, 5.55), (2.25, -.9, 5.2), (1.75, -2.75, 5.1)))
        hand((1.6, -3.05, 5.02), 0)
        # the tail stands up behind
        way = curve([(.9, 1.6, 3.5), (2.3, 2.1, 4.1), (3.2, 2.0, 5.5), (3.2, 1.8, 7.0), (2.6, 1.7, 8.2)], 5)
        n = len(way)
        size = [.62 + .42 * sin(rad(180 * min(1, i / (n - 1) * .85 + .1))) for i in range(n)]
        size[-1], size[-2], size[-3] = .22, .55, .8
        def rings(p):                          # above 0 in a dark ring
            return np.where(p[:, 2] > 7.75, 1, np.sin((p[:, 2] + .3 * p[:, 0] + .2 * p[:, 1]) * 2 * pi / 1.5) - .1)
        sc.sculpt(sc.path(way, size, .2), (-.2, .3, 2.7), (4.5, 3.2, 8.6), FUR, 1500, 90, tone=lambda p: MASK if rings(np.array([p], np.float32))[0] > 0 else None, lines=(rings,))
    return dict(ground=None, reach=2)


def arm(s, pts):
    sc.sculpt(sc.join(sc.rod(pts[0], pts[1], .56, .5), sc.rod(pts[1], pts[2], .52, .42), k=.3), (min(p[0] for p in pts) - .8, min(p[1] for p in pts) - .8, 4.3), (max(p[0] for p in pts) + .8, max(p[1] for p in pts) + .8, max(p[2] for p in pts) + .8), SHIRT, 420, 50)
    a, b = Vector(pts[0]), Vector(pts[1])
    mid, way = a.lerp(b, .72), (b - a).normalized()
    turn = way.to_track_quat("Z", "Y").to_euler()
    with at(mid, [math.degrees(v) for v in turn]):
        tube((0, 0, -.16), .5, .62, .32, "woodD:leather", b=.04, n=16)
        box((0, -.62, 0), (.26, .06, .3), BRASS, .02, seg=1)
    c = Vector(pts[2])
    way = (c - Vector(pts[1])).normalized()
    with at(c, [math.degrees(v) for v in way.to_track_quat("Z", "Y").to_euler()]):
        tube((0, 0, -.2), .34, .5, .3, SHIRT, b=.06, n=14)


def hand(c, turn):
    paw = sc.join(sc.ball((0, 0, 0), (.42, .46, .3)), *[sc.rod((x, -.2, .02), (x * 1.35, -.72, -.1), .15, .12) for x in (-.27, -.09, .1, .28)], sc.rod((-.3, .05, 0), (-.56, -.28, -.05), .14, .11), k=.12)
    with at(c, (0, 0, turn)):
        sc.sculpt(paw, (-.9, -1, -.5), (.7, .7, .5), MASK, 420, 46)


def lens():
    with at((*COON, 0)):
        arm(-1, ((-1.5, -.1, 5.5), (-2.6, -.8, 5.1), (-3.0, -1.9, 5.75)))
        with at((-3.0, -2.2, 6.05), (62, 0, 0)):
            fist = sc.join(sc.ball((0, 0, 0), (.44, .42, .4)), *[sc.rod((x, -.28, .1), (x, -.42, -.24), .15, .13) for x in (-.3, -.1, .1, .3)], sc.rod((.3, -.1, .2), (.48, -.4, .1), .14, .12), k=.1)
            sc.sculpt(fist, (-.8, -.8, -.7), (.8, .7, .6), MASK, 420, 46)
        with at((-3.0, -2.6, 6.2), (0, 14, 0)):                                         # handle, ring and glass
            lathe([(0, -.75), (.12, -.75), (.17, -.6), (.14, .1), (.17, .35), (.1, .5)], "woodD:wood", n=12)
            lathe([(.15, .3), (.2, .38), (.12, .72)], BRASS, n=12)
            with at((0, 0, 1.55), UPRIGHT):
                torus((0, 0, 0), .86, .13, BRASS, n=28, k=8)
                lathe([(0, .07), (.5, .05), (.8, .0)], "glass", n=24)
    return dict(ground=None, reach=2)


def head():
    with at((COON[0], COON[1] - .45, 7.62), scale=1.1):
        ears = [(s * 1.28, .25, 1.36) for s in (-1, 1)]
        skull = sc.join(sc.ball((0, 0, 0), (1.85, 1.45, 1.42)), sc.ball((0, -.1, -.45), (1.7, 1.3, 1.0)), sc.ball((0, -1.32, -.42), (.66, .74, .46)),
                        *[sc.path([(s * 1.3, -.2, -.3), (s * 1.95, -.1, -.5), (s * 2.25, 0, -.85)], [.75, .5, .1]) for s in (-1, 1)],
                        *[sc.path([(s * 1.4, -.1, -.6), (s * 1.75, -.1, -.95), (s * 1.8, 0, -1.3)], [.6, .4, .08]) for s in (-1, 1)],
                        *[sc.ball(e, (.62, .3, .84), (0, s * 28, 0)) for s, e in zip((-1, 1), ears)], k=.35)
        skull = sc.cut(skull, *[sc.ball((e[0], e[1] - .3, e[2] + .06), (.38, .24, .58), (0, s * 28, 0)) for s, e in zip((-1, 1), ears)], k=.15)

        def oval(cx, cz, rx, rz, turn):        # on both sides of the face, below 0 inside
            a = rad(turn)
            def f(p):
                x, z = np.abs(p[:, 0]) - cx, p[:, 2] - cz
                return ((x * cos(a) + z * sin(a)) / rx) ** 2 + ((z * cos(a) - x * sin(a)) / rz) ** 2 - 1
            return f
        mask, brow, inner = oval(.86, -.02, 1.02, .58, -20), oval(1.0, .5, 1.05, .46, -16), oval(1.32, 1.42, .4, .62, -28)
        stripe, muzzle, chin, side = lambda p: np.abs(p[:, 0]) - .15 - .08 * p[:, 2], oval(0, -.5, .62, .42, 0), lambda p: p[:, 2] + .5 + .18 * np.cos(p[:, 0] * 2), oval(2.05, -.75, .5, .62, 0)

        def tone(p):
            y, z, p = p[1], p[2], np.array([p], np.float32)
            if z > .95:
                return "coonP:fur" if y < .1 and inner(p)[0] < 0 else MASK if y < 0 and stripe(p)[0] < 0 and z < 1.5 else None
            if y > .4:
                return None
            for m, line in ((PALE, muzzle), (MASK, stripe), (MASK, mask), (PALE, brow), (PALE, chin), (PALE, side)):
                if line(p)[0] < 0 and not (line is stripe and z < -.2):
                    return m
        sc.sculpt(skull, (-2.5, -2.3, -1.6), (2.5, 1.7, 2.6), FUR, 4600, 150, tone=tone, lines=(muzzle, mask, stripe, brow, side, chin, inner))
        for s in (-1, 1):
            with at((s * .66, -1.26, .02), (4, 0, s * 20)):
                ball((0, 0, 0), (.34, .2, .37), "snow:ceramic", n=16)
                ball((s * -.05, -.13, .0), (.26, .12, .3), "ink:ceramic", n=14), ball((s * -.05 + .08, -.23, .11), (.07, .03, .08), "snow:ceramic", n=8)
            torus((s * .64, -1.72, -.2), .4, .045, BRASS, (90, 0, s * 14), 24, 6)
            sweep([(s * 1.03, -1.62, -.16), (s * 1.5, -1.0, -.02), (s * 1.75, -.2, .08)], .04, BRASS, 5)
            for k in range(3):                 # whiskers
                sweep([(s * .5, -1.75, -.5 - k * .07), (s * 1.35, -1.75, -.42 - k * .2)], [.018, .008], "coonL:fur", 3)
        sweep(curve([(-.27, -1.86, -.16), (0, -2.0, -.06), (.27, -1.86, -.16)], 4), .045, BRASS, 5)
        ball((0, -2.04, -.26), (.24, .17, .17), "ink:rubber", n=12), ball((.05, -2.17, -.2), (.06, .03, .04), "snow:ceramic", n=6)
        ball((0, -1.86, -.77), (.3, .2, .2), "darkred:skin", n=12), ball((0, -1.96, -.85), (.18, .1, .1), "pink:skin", n=10)
        for s in (-1, 1):
            sweep(curve([(0, -2.02, -.44), (s * .2, -1.99, -.58), (s * .44, -1.8, -.56)], 3), .035, "ink:rubber", 5)
        with at((0, .1, 1.0), (4, 0, 0)):      # a visor, like an accountant of the old days
            tube((0, .0, 0), 1.34, 1.5, .42, "awning:cloth", b=.05, n=36)
        with at((0, 0, 1.12), (7, 0, 0), (1, .95, 1)):
            brim = arcpts(1.98, 194, 346, 20, (0, -.28)) + arcpts(1.36, 344, 196, 16)
            plate(brim, .12, "awning:cloth", b=.04, seg=1)
            sweep([(x, y, .06) for x, y in arcpts(1.98, 194, 346, 20, (0, -.28))], .08, "enamelG:cloth", 5)
        ball((1.42, -.5, 1.24), (.14, .14, .14), BRASS, n=8)
    return dict(ground=None, reach=2)


if __name__ == "__main__":
    run({"BuyerStall": stall, "BuyerBody": body, "BuyerHead": head, "BuyerArm": lens})
