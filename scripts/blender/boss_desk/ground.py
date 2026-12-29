"""Floors and the room: coaster plaza, boarding mat, desk, lamp, windows, chair. Drawn in map space, north is +Y."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

RAYS = (-60, -30, 0, 30, 60)                 # capsule directions, clockwise from north
PADS = (74, 75, 74, 74, 71)                  # distance of each boarding pad from the plaza centre
PAD_D = 12


def north(r, deg):
    return r * sin(rad(deg)), r * cos(rad(deg))


def chevron(c, turn, s, m, z, h=.05):
    """Arrow head pointing away from the plaza."""
    with at((c[0], c[1], z), (0, 0, -turn), (s, s, 1)):
        plate([(-1, -.6), (0, .4), (1, -.6), (1, -.05), (0, .95), (-1, -.05)], h, m, b=0)


def coaster():
    """Cork coaster, radius 44 at height 4, ringed by four rising stone steps."""
    for k in range(4):
        r1, r0, top = 50 - 2 * k, (47.6 - 2 * k if k < 3 else 43.75), k + 1
        lathe([(r1 - .35, top - 1), (r1 - .35, top - .34)], "charcoal", n=96)
        lathe([(r1 - .3, top - .5), (r1 - .3, top - .34)], "g_warm" if k < 3 else "g_cyan", n=96)
        n = 40
        for i in range(n):
            a = 360 / n * (i + .5 * (k % 2))
            sector(r0, r1, a + .22, a + 360 / n - .22, .36, rnd.choice(("cream", "cream", "white", "tan") if k < 3 else ("cream", "white")), top - .36, .09, 3)
    lathe([(0, 4), (15, 4), (30, 4), (43.1, 4)], "cork", n=96)
    tube((0, 0, 3.6), 43.0, 43.7, .56, "brass", b=.12, n=96)
    tube((0, 0, 3.6), 42.3, 42.6, .44, "g_cyan", b=0, n=96)
    # spawn emblem
    with at((0, 10, 4)):
        plate(arcpts(7.4, 0, 360, 48)[:-1], .08, "charcoal", b=0)
        for r0, r1, m, z in ((6.7, 7.0, "g_mint", .08), (4.5, 6.2, "white", .06), (3.9, 4.1, "g_mint", .08)):
            tube((0, 0, 0), r0, r1, z + .06, m, b=0, n=48)
        for a in range(0, 360, 45):
            box((5.35 * cos(rad(a + 22.5)), 5.35 * sin(rad(a + 22.5)), .1), (1.1, .2, .1), "charcoal", 0, (0, 0, a + 22.5))
        text("GG", (0, -.05, .12), 4.2, "white", (0, 0, 0), .03)
        chevron((0, 8.9), 0, 1.3, "g_mint", .02)
    # guide lines from the emblem to every capsule
    for a, m in zip(RAYS, ("red", "red", "blue", "green", "lilac")):
        for r in range(19, 42, 4):
            chevron(north(r, a), a, .95, "g_mint", 4.02)
        x, y = north(41, a)
    # printed ring and the traditional coffee stains
    sector(35.6, 35.9, 0, 359.9, .03, "woodD", 4.01, 0, 96)
    for x, y, r, a0, a1 in ((26, -14, 5.4, 20, 335), (-29, -9, 4.6, -120, 170), (31, 13, 3.6, 60, 390)):
        with at((x, y, 0)):
            sector(r - .28, r, a0, a1, .03, "woodM", 4.012, 0, 40), sector(r - .7, r - .5, a0 + 40, a1 - 90, .03, "woodM", 4.012, 0, 26)
    return dict(ground=0, reach=5)


def mat():
    """Dark desk mat under the capsules: ring from 52.5 to 113 around the plaza, 82 degrees either side of north."""
    R0, R1, A = 52.6, 113, 82
    a0, a1 = 90 - A, 90 + A
    line = soft(arcpts(R1, a0, a1, 72) + arcpts(R0, a1, a0, 40), .01, 1, True)
    plate(line, .3, "matt", b=.12, seg=1)
    for r0, r1, m, z in ((R1 - 1.5, R1 - 1.2, "g_violet", .3), (R0 + 1.1, R0 + 1.35, "g_violet", .3)):
        sector(r0, r1, a0 + 1, a1 - 1, .04, m, z, 0, 80)
    for k in range(120):                      # stitching
        a = a0 + 1 + (a1 - a0 - 2) * (k + .5) / 120
        with at((0, 0, .3), (0, 0, a)):
            box((R1 - .55, 0, 0), (.14, 1.5, .06), "lilac", 0)
    for r in (62, 101):                       # quiet printed arcs
        sector(r, r + .16, a0 + 2, a1 - 2, .02, "mattL", .3, 0, 72)
    for a in range(-75, 80, 15):
        if a in RAYS:
            continue
        x, y = north(82, a)
        box((x, y, .3), (.16, 58, .03), "mattL", 0, (0, 0, -a))
    for k, (a, r) in enumerate(zip(RAYS, PADS)):
        with at((0, 0, .3), (0, 0, -a)):
            end = r - PAD_D / 2 - .7
            for s in (-1, 1):
                box((s * 6.6, (R0 + 2 + end) / 2, 0), (.3, end - R0 - 2, .05), "g_cyan", 0)
            for j in range(3):
                chevron((0, R0 + 4 + j * 3), 0, 1.5, "g_cyan", .0, .05)
            for s in (-1, 1):                 # bay markings
                box((s * 13.6, 88, 0), (.35, 30, .04), "noteY", 0)
                for j in range(6):
                    box((s * 14.6, 76 + j * 5, 0), (1.5, .5, .04), "noteY", 0, (0, 0, s * 35))
            text(str(k + 1), (-10.2, end - 2.6, .02), 6.6, "paper", (0, 0, 0), .02)
    return dict(ground=0, reach=3)


def desk():
    """Desk top 560 x 380, surface at z 0, with a lit front edge."""
    W, D = 560, 380
    for x in range(8):                        # split so the lighting and streaming have something to work with
        for y in range(4):
            w, d = W / 8, D / 4
            cx, cy = -W / 2 + w * (x + .5), -D / 2 + d * (y + .5)
            bm = bmesh.new()
            bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=.5)
            bmesh.ops.scale(bm, vec=(w, d, 1), verts=bm.verts)
            with at((cx, cy, 0)):
                emit(bm, "desk", grain=0)
    for s in (-1, 1):
        box((0, s * (D / 2 + 1), -5), (W + 6, 3, 10.6), "woodk", 1.1, grain=0), box((0, s * (D / 2 + 2.55), -6), (W, .3, .7), "g_violet", 0)
        box((s * (W / 2 + 1), 0, -5), (3, D + 6, 10.6), "woodk", 1.1, grain=1), box((s * (W / 2 + 2.55), 0, -6), (.3, D, .7), "g_violet", 0)
    return dict(ground=None, reach=4)


def lamp():
    """Brass lamp. Base at the origin, elbow (6, 18, 78), shade over (-94, 56, 98)."""
    lathe([(0, 0), (9.6, 0), (10, .5), (10, 1.6), (9.2, 2.4), (5, 3.0), (2.6, 4.2), (2.2, 6), (0, 6)], "brass", n=48)
    tube((0, 0, .7), 9.9, 10.15, .35, "g_warm", b=0, n=48), tube((0, 0, 2.5), 6.0, 6.8, .3, "charcoal", b=.08, n=40)
    cyl((5.6, -5.2, 2.7), 1.3, .8, "g_mint", b=0, n=16)
    E, H = Vector((6, 18, 78)), Vector((-94, 56, 104))

    def arm(a, b, gap, r):
        a, b = Vector(a), Vector(b)
        d = (b - a).normalized()
        s = d.cross(Vector((0, 0, 1))).normalized() * gap
        for k in (-1, 1):
            sweep([tuple(a + s * k), tuple(b + s * k)], r, "brass", 12)
        for t in (.12, .5, .88):
            p = a + (b - a) * t
            sweep([tuple(p - s * 1.35), tuple(p + s * 1.35)], r * .55, "charcoal", 8)
        p, q = a + (b - a) * .16, a + (b - a) * .46      # spring
        up = s.cross(d).normalized() * gap * .9
        n = 70
        x = s.normalized()
        sweep([tuple(p + (q - p) * i / n + up + (x * cos(i * .9) + up.normalized() * sin(i * .9)) * .75) for i in range(n + 1)], .2, "steel", 5)
    arm((0, 0, 5), E, 1.8, 1.0), arm(E, H, 1.7, .95)
    for p, r in ((Vector((0, 0, 6)), 2.6), (E, 3.2), (H, 2.9)):
        ball(p, r, "brass"), cyl(p, r * .62, r * 2.5, "charcoal", (90, 0, 0), .2)
    sweep(curve([(3, 1, 3), (7, 8, 30), (9, 19, 60), (8, 20, 80), (-20, 30, 88), (-60, 45, 96), (-92, 57, 107)], 8), .45, "rubber", 8)
    # shade leans towards the plaza centre
    with at(H + Vector((0, 0, -2)), (13, 10, 0)):
        lathe([(0, 1), (3, .8), (4.2, -.6), (4.6, -5), (8, -8), (15, -13), (20, -20), (20.8, -21), (20.9, -22), (20.2, -22.2)], "brass", n=64)
        lathe([(20.2, -22.2), (19.4, -20.4), (14.4, -14), (0, -11.5)], "ceramic", n=64, inside=True)
        tube((0, 0, -7), 6.9, 7.9, .9, "charcoal", b=.15, n=40)
        for a in range(0, 360, 30):
            box((5.6 * cos(rad(a)), 5.6 * sin(rad(a)), -5.4), (1.4, .4, .5), "charcoal", .08, (0, 0, a))
        ball((0, 0, -17), (7, 7, 6), "g_warm", n=28), lathe([(0, -11), (3.4, -11), (3.6, -13.6), (0, -13.6)], "chrome", n=24)
    return dict(ground=None, reach=8)


def window():
    """Glass office wall, 1000 wide, standing on z 0, 620 tall, inside facing -Y. Openings are 214 x 360 from z 150."""
    n, w, W, z0, z1 = 4, 214, 1000, 150, 510
    step = W / n
    box((0, 3, z0 / 2), (W, 6, z0), "wall", 0), box((0, 3, (z1 + 620) / 2), (W, 6, 620 - z1), "wall", 0)
    for i in range(n + 1):
        x = -W / 2 + i * step
        box((x, 0, (z0 + z1) / 2), (step - w, 12, z1 - z0), "wallL", 1.5)
        box((x, -6.4, (z0 + z1) / 2), (1.2, .8, z1 - z0 - 40), "g_violet", 0)
    for i in range(n):
        x = -W / 2 + (i + .5) * step
        for dx in (-w / 6, w / 6):
            box((x + dx, 2, (z0 + z1) / 2), (3, 5, z1 - z0), "ink", 0)
        box((x, 2, z1 - 96), (w, 5, 3), "ink", 0)
        for s in (-1, 1):
            box((x + s * w / 2, 1, (z0 + z1) / 2), (4, 8, z1 - z0), "ink", .4)
        for k in range(5):                    # raised blind
            box((x, -3, z1 - 4 - k * 5), (w - 6, 8, .8), "leatherL", 0, (18, 0, 0))
    box((0, -4, z0), (W, 16, 5), "wallL", 1), box((0, -4, z1), (W, 12, 6), "wallL", 1)
    box((0, -11.6, z0 - 1), (W - 20, .5, 1.2), "g_warm", 0)
    # low cabinets with folders and plants as soft shapes in the dark
    x = -W / 2 + 30
    k = 0
    while x < W / 2 - 60:
        bw = 104
        box((x + bw / 2, -26, 46), (bw - 3, 36, 92), "leatherL", 1.5), box((x + bw / 2, -44.4, 46), (bw - 14, 1, 3), "steel", 0)
        for j in range(9):
            h = rnd.uniform(24, 40)
            box((x + 12 + j * 9.6, -26, 92 + h / 2), (8.4, 22, h), rnd.choice(("navy", "darkred", "teal", "violet", "wallL", "woodD")), .5)
        if k % 3 == 1:
            box((x + 52, -46, 70), (16, .8, 6), "g_cyan", 0)
        x += 118
        k += 1
    return dict(ground=0, reach=9)


def ceiling():
    """1000 x 1000 ceiling with thin light lines, facing down."""
    box((0, 0, 4), (1000, 1000, 8), "wall", 0)
    for y in range(-400, 401, 160):
        box((0, y, -.4), (760, 5, 1), "wallL", 0), box((0, y, -1.1), (740, 1.6, .5), "g_violet", 0)
    return dict(ground=None, reach=6)


def chair():
    """The boss's chair, 130 wide and about 230 tall above the seat post, facing -Y."""
    with at((0, 26, 96), (-9, 0, 0)):
        def pad(z, w, h, d, y, m, r, b):
            rbox((0, y, z + h / 2), (w, h, d), m, r, b, UPRIGHT, 7, 3)
        pad(0, 118, 120, 22, 11, "leather", 26, 3.4)
        for z in (13, 47, 81):
            pad(z, 96, 30, 9, -8, "leatherL", 9, 2.2)
        pad(126, 84, 36, 20, 10, "leather", 15, 3), pad(131, 68, 26, 7, -8, "leatherL", 9, 2)
        for s in (-1, 1):
            rbox((s * 24, 2, 112), (6, 8, 22), "steel", 2, 1)
        text("BOSS", (0, -15.2, 144), 12, "gold", depth=.4)
    rbox((0, -14, 78), (122, 92, 22), "leather", 24, 8, seg=6, bseg=3), rbox((0, -16, 96), (100, 74, 8), "leatherL", 18, 3, seg=5)
    for s in (-1, 1):
        sweep(soft([(s * 56, 14, 84), (s * 74, 14, 88), (s * 74, 14, 124), (s * 74, -10, 128)], 9, 5), 3.4, "steel", 10)
        rbox((s * 74, -14, 126), (17, 62, 8), "leather", 7, 3, seg=5)
    cyl((0, 0, 42), 7, 72, "steel"), cyl((0, 0, 24), 11, 34, "charcoal")
    for a in range(90, 450, 72):
        with at((0, 0, 0), (0, 0, a)):
            sweep([(6, 0, 15), (36, 0, 11), (62, 0, 7)], [6, 5, 3.6], "charcoal", 8), ball((62, 0, 3), (6, 4, 6), "rubber")
    return dict(ground=0, reach=12)


MODELS = {"Coaster": coaster, "Mat": mat, "Desk": desk, "Lamp": lamp, "WindowWall": window, "Ceiling": ceiling, "BossChair": chair}
if __name__ == "__main__":
    run(MODELS)
