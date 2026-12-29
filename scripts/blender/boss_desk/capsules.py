"""The five ride capsules: desk objects refitted as little ships. Front faces -Y, boarding deck level is z 0."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *


def chassis(w, d, glow="g_cyan"):
    """Shared hover frame under every capsule: low white hull, light seam and four thrusters."""
    rbox((0, 0, .75), (w - 2.2, d - 2.2, 1.0), "charcoal", 2, .3)
    rbox((0, 0, 1.15), (w - 1, d - 1, .22), glow, 2.4, .02, bseg=1)
    for x in (-1, 1):
        for y in (-1, 1):
            thruster((x * (w / 2 - 2.6), y * (d / 2 - 2.4), .28), 1.15, "white")


def lunchbox():
    W, D, H, z0 = 24, 15, 10.4, 1.5
    chassis(W, D)
    dx = 3.6
    with at((0, 0, z0)):
        # lower shell and lid, each a soft rounded tin with the cabin cut through
        for z, h, col in ((0, 6.0, "blue"), (6.35, H - 6.35, "blue")):
            bm = rbox_bm((W, D, h), 2.6, .7, 6, 3)
            bmesh.ops.translate(bm, vec=(0, 0, z), verts=bm.verts)
            emit(hollow(bm, 9.2, 8.6, 0, 0, dx, y1=4.6), [col, "warmwall"])
        bm = rbox_bm((W - .5, D - .5, .5), 2.4, .0, 6)
        bmesh.ops.translate(bm, vec=(0, 0, 5.93), verts=bm.verts)
        emit(hollow(bm, 9.2, 8.6, 0, 0, dx, y1=4.6), ["g_cyan", "warmwall"])
        for z in (5.45, 6.4):                                    # rolled steel lips around the seam
            bm = rbox_bm((W + .5, D + .5, .5), 2.8, .2, 6)
            bmesh.ops.translate(bm, vec=(0, 0, z), verts=bm.verts)
            emit(hollow(bm, 9.2, 8.6, 0, 0, dx, y1=4.6), ["chrome", "warmwall"])
        for x in (-1, 1):                                        # corner armour
            for y in (-1, 1):
                with at((x * (W / 2 - 2.6), y * (D / 2 - 2.6), 0)):
                    a = 0 if x > 0 and y > 0 else 90 if y > 0 else 180 if x < 0 else 270
                    for z, h in ((.2, 1.7), (H - 1.9, 1.7)):
                        lathe([(2.5, z), (2.78, z + .15), (2.78, z + h - .15), (2.5, z + h)], "chrome", n=7, arc=90, start=a)
        with at((dx, -D / 2 + .1, 0)):
            portal(9, 8.4)
            room(8.8, 8.3, D / 2 + 4.2, "orange", .4)
        # sandwich badge
        with at((-6.4, -D / 2 - .02, 4.9)):
            bread = [(-2.9, -1.7), (2.9, -1.7), (2.9, 1.0), (3.2, 1.7), (2.6, 2.5), (1.2, 2.7), (-1.2, 2.7), (-2.6, 2.5), (-3.2, 1.7), (-2.9, 1.0)]
            with at((0, 0, .2), (0, -8, 0)):
                plate([(x * 1.32, z * 1.32 + .1) for x, z in soft(bread, .5, 2, True)], .3, "white", rot=UPRIGHT, b=.1)
                for k, (m, dy, s) in enumerate((("crust", .28, 1.06), ("paper", .5, .9))):
                    plate([(x * s + .35 * (1 - k), z * s + .3 * (1 - k)) for x, z in soft(bread, .5, 2, True)], .32 + dy, m, rot=UPRIGHT, b=.12)
                for m, z, w, y in (("lettuce", -1.15, 6.5, -.95), ("tomato", -.65, 6.0, -.9), ("cheese", -.25, 6.3, -.95)):
                    box((0, y, z), (w, .5, .42), m, .14)
        # latch, handle and vents
        rbox((dx, -D / 2 - .5, H - 1.1), (3.4, .9, 1.3), "chrome", .3, .15)
        for x in (-6, 6):
            rbox((x, 0, H - .1), (2.4, 2.6, .9), "chrome", .5, .2)
        sweep(soft([(-6, 0, H + .4), (-6, 0, H + 2.9), (6, 0, H + 2.9), (6, 0, H + .4)], 1.6, 6), 1, "charcoal", section=[(a * .62, b * .5) for a, b in soft([(-1, -1), (1, -1), (1, 1), (-1, 1)], .5, 2, True)])
        for k in range(5):
            tube((-2.6 + k * 1.3, 0, H + 2.9), .5, .82, .36, "g_cyan" if k == 2 else "rubber", (0, 90, 0), .06, 12)
        for s in (-1, 1):
            with at((s * (W / 2 - .02), 1, 3.1), (0, 0, s * 90)):
                vent((0, 0, 0), 5, 2.6, 4)
            cyl((s * W / 2, -3.6, 8.3), .9, .5, "white", (0, 90, 0), .15)
            cyl((s * (W / 2 + .2), -3.6, 8.3), .55, .3, "g_warm", (0, 90, 0), 0)
        for s in (-1, 1):                                        # tail engines
            thruster((s * 6.5, D / 2 + .9, 3.4), 1.9, "white", (-70, 0, 0))
        rbox((0, D / 2 + .2, 6.9), (13, 1.2, 1.6), "charcoal", .5, .25)
        cyl((-9, 3.5, H + 1.2), .12, 3, "steel", n=6), ball((-9, 3.5, H + 2.9), .42, "g_red")
    return dict(ground=-.05)


def stapler():
    W, D, z0 = 24, 14, 1.5
    chassis(W, D)
    with at((0, 0, z0)):
        rbox((0, 0, 0), (W, D - 1, 1.5), "charcoal", 1.6, .3)
        bm = rbox_bm((21.5, 11.6, 8.7), 2.2, .7, 5, 3)
        bmesh.ops.translate(bm, vec=(.4, 0, 1.2), verts=bm.verts)
        emit(hollow(bm, 9.2, 8.6, 0, 0, 0, y1=4.4), ["red", "warmwall"])
        for s in (-1, 1):                                        # white side panels with vents
            rbox((s * 7.9 + .3, -5.72, 3), (3.6, .35, 4.6), "white", .5, .12)
            vent((s * 7.9 + .3, -5.98, 5.2), 2.5, 2.6, 4)
        with at((0, -5.7, 0)):
            portal(9, 8.4)
            room(8.8, 8.3, 9.6, "yellow", .4)
        # staple magazine and glow seam
        rbox((-.4, 0, 9.8), (23.4, 6.4, .9), "steel", .5, .15)
        for k in range(24):
            box((-10.6 + k * .62, 0, 10.75), (.3, 5.4, .3), "chrome", 0)
        rbox((0, 0, 10.05), (21, 9, .3), "g_cyan", 1, 0)
        jaw = soft([(11.6, 10.9), (12.1, 13.4), (8.6, 15.6), (-5.5, 16.6), (-11.4, 15.9), (-13.1, 13.9), (-12.9, 12.3), (-9.6, 11.9)], 1.8, 5, True)
        plate(jaw, 11.4, "red", (0, 5.7, 0), UPRIGHT, .9, 3)
        cx, cz = 0, 13.6
        plate([(cx + (x - cx) * 1.012, cz + (z - cz) * 1.05) for x, z in jaw], 2.6, "white", (0, 1.3, 0), UPRIGHT, .1)
        for s in (-1, 1):
            plate(soft([(-8.6, 13.6), (7.2, 12.9), (7.2, 13.3), (-8.6, 14.1)], .1, 1, True), .12, "g_cyan", (0, s * 5.72 + .06, 0), UPRIGHT, 0)
        rbox((-12.4, 0, 9.9), (1.7, 8.2, 2.9), "chrome", .5, .3)   # nose
        cyl((10.7, 0, 10.6), 1.7, 12.6, "chrome", (90, 0, 0), .3)
        for s in (-1, 1):
            cyl((10.7, s * 6.35, 10.6), .95, .3, "charcoal", (90, 0, 0), .08)
        coil = [(-9 + 1.05 * cos(t), 1.05 * sin(t), 10.6 + 1.5 * t / (2 * pi * 4)) for t in [2 * pi * 4 * i / 44 for i in range(45)]]
        sweep(coil, .17, "chrome", 5)
        for s in (-1, 1):
            thruster((12.2, s * 3.1, 5.2), 1.7, "white", (0, -72, 0))
        cyl((6, 3, 16.8), .12, 3, "steel", n=6), ball((6, 3, 18.4), .4, "g_red")
        text("01", (-9.6, -5.78, 14.9), 1.5, "white")
    return dict(ground=-.05)


def clock():
    z0, R, D = 1.5, 10.2, 11
    chassis(18, 13)
    with at((0, 0, z0)):
        cz = 10.8
        def disc(r, h, y, b, mat, seg=2, y1=4.6):
            bm = plate_bm([(r * cos(2 * pi * i / 56), r * sin(2 * pi * i / 56)) for i in range(56)], h, b, seg)
            if mat == "cream":                                    # rings instead of one big face, so the soft shading stays clean
                face = max(bm.faces, key=lambda q: q.calc_center_median().z)
                for _ in range(4):
                    bmesh.ops.inset_individual(bm, faces=[face], thickness=1.9, use_even_offset=True)
            bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Euler((pi / 2, 0, 0)).to_matrix(), verts=bm.verts)
            bmesh.ops.translate(bm, vec=(0, y, cz), verts=bm.verts)
            emit(hollow(bm, 9.2, 8.6, 0, 0, 0, y1=y1), [mat, "warmwall"])
        disc(R, D, D / 2, 1.0, "red", 3)
        disc(R + .35, .9, -D / 2 + .7, .25, "chrome")
        disc(R + .35, .9, D / 2 - .1, .25, "chrome")
        disc(9.1, .5, -D / 2 + .25, .1, "cream")
        disc(9.45, .42, -D / 2 + .2, 0, "g_cyan", 1)
        f = -D / 2 - .3
        for k in range(60):
            a = rad(6 * k)
            x, z = 8.55 * sin(a), cz + 8.55 * cos(a)
            if z < 9.4 and abs(x) < 6.4:
                continue
            big = k % 5 == 0
            box((x, f, z), (.42 if big else .16, .16, 1.2 if big else .5), "ink" if big else "gunmetal", 0, (0, 6 * k, 0))
        for s, a in (("12", 0), ("10", 300), ("2", 60), ("11", 330), ("1", 30)):
            text(s, (6.5 * sin(rad(a)), f, cz + 6.5 * cos(rad(a))), 1.7, "ink")
        with at((0, f - .2, cz + 1.2)):
            for a, L, w, m in ((-52, 4.1, .75, "ink"), (38, 5.4, .55, "ink"), (12, 5.6, .16, "g_red")):
                with at((0, 0, 0), (0, a, 0)):
                    plate([(-w / 2, -.6), (w / 2, -.6), (w * .4, L * .8), (0, L), (-w * .4, L * .8)], .2, m, rot=UPRIGHT, b=0)
            cyl((0, -.3, 0), .7, .5, "brass", (90, 0, 0), .12)
        with at((0, -D / 2 + .1, 0)):
            portal(9, 8.4)
            room(8.8, 8.3, 9.4, "teal", .4)
        for s in (-1, 1):                                        # bells
            with at((s * 6.1, 0, cz + 8.9), (0, s * 32, 0)):
                cyl((0, 0, .3), .55, 2.2, "chrome")
                lathe([(4.3, 1.0), (4.45, 1.1), (4.45, 1.5), (4.2, 2.6), (3.3, 4.1), (1.9, 5.0), (.7, 5.3), (0, 5.35)], "brass", n=28)
                lathe([(0, 1.6), (4.1, 1.2), (4.35, 1.0)], "copper", n=28, inside=True)
                tube((0, 0, 1.5), 4.3, 4.62, .28, "g_warm", b=.04, n=28)
                ball((0, 0, 5.5), .55, "chrome")
        sweep(curve([(-3.2, 0, cz + 9.6), (-2.9, 0, cz + 13.2), (0, 0, cz + 14.8), (2.9, 0, cz + 13.2), (3.2, 0, cz + 9.6)], 6), .5, "chrome", 10)
        cyl((0, 0, cz + 11.4), .28, 3, "steel", n=8), rbox((0, 0, cz + 12.4), (1.9, 1.5, 1.2), "charcoal", .3, .2)
        for s in (-1, 1):
            thruster((s * 4.6, D / 2 + .9, 6.2), 1.8, "white", (-70, 0, 0))
            with at((s * (R - .1), 0, cz - .5), (0, 0, s * 90)):
                cyl((0, 0, 0), 1.5, .7, "white", (90, 0, 0), .15), cyl((0, -.3, 0), 1.0, .3, "g_warm", (90, 0, 0), 0)
        for x in (-1, 1):                                        # splayed feet
            sweep([(x * 5.6, -2, 2.6), (x * 8.6, -3.4, -.2)], [.9, .6], "chrome", 10)
            ball((x * 8.7, -3.5, -.4), .95, "charcoal")
    return dict(ground=-.05)


def tape():
    W, D, z0 = 24, 15, 1.5
    chassis(W, D)
    with at((0, 0, z0)):
        cheek = soft([(-7.4, 0), (7.6, 0), (7.9, 6), (7.0, 11.6), (3.6, 14.8), (-.6, 15), (-3.8, 12.6), (-5.4, 8), (-7.4, 4)], 1.9, 5, True)
        for s in (-1, 1):
            with at((s * 9.1 - 2.9, 0, 0), (90, 0, 90)):
                plate(cheek, 5.8, "green", b=.85, seg=3)
            with at((s * 12 - (0 if s > 0 else .14), 0, 0), (90, 0, 90)):
                plate([(.2 + (y - .2) * .72, 7 + (z - 7) * .7) for y, z in cheek], .14, "darkgreen", b=0)
            cyl((s * 12.15, 2.4, 11.3 - 1), 2.2, .5, "white", (0, 90, 0), .15), cyl((s * 12.35, 2.4, 10.3), 1.5, .3, "g_cyan", (0, 90, 0), 0)
            with at((s * 9.1, -7.2, 2.6), (0, 0, 0)):
                rbox((0, .2, -1), (3.4, .5, 1.4), "yellow", .3, .12)
        rbox((0, .2, 0), (13, 14.6, 1.4), "charcoal", .6, .2)
        rbox((0, 4.6, 1), (12.4, 6, 6), "darkgreen", .6, .3)
        bm = rbox_bm((11.9, 7.4, 10.2), 1.1, .5, 4, 3)
        bmesh.ops.translate(bm, vec=(0, -4.0, 0), verts=bm.verts)
        emit(hollow(bm, 9.2, 8.6, 0, 0, 0, y1=-1.2), ["white", "warmwall"])
        with at((0, -7.6, 0)):
            portal(9, 8.4)
            room(8.8, 8.3, 6.2, "pink", .4)
        # tape roll
        with at((0, 2.5, 12.3), (0, 90, 0)):
            with at((0, 0, -5.2)):
                tube((0, 0, 0), 3.6, 5.9, 10.4, "paper", b=.12, n=44)
                tube((0, 0, .05), 5.1, 5.3, 10.5, "crust", b=.0, n=44)
                tube((0, 0, -.25), 3.0, 3.7, 10.9, "charcoal", b=.12, n=36)
                tube((0, 0, -.35), 2.55, 3.1, 11.1, "g_cyan", b=.05, n=36)
            cyl((0, 0, 0), 1.1, 13, "chrome", b=.1)
            for k in range(3):
                box((0, 0, 0), (5.6, .7, 9.6), "steel", .1, (0, 0, 60 * k))
        # cutter and the loose end of tape
        rbox((0, -7.1, 10.3), (11.4, 1.5, 1.2), "chrome", .3, .15)
        for k in range(15):
            plate([(-.36, 0), (.36, 0), (0, .85)], .3, "chrome", (-5.25 + k * .75, -7.55, 11.3), UPRIGHT, 0)
        pts = [(0, 2.5 + 5.95 * cos(rad(a)), 12.3 + 5.95 * sin(rad(a))) for a in range(100, 160, 8)] + [(0, -5.2, 12.6), (0, -7.0, 11.75), (0, -8.3, 11.5), (0, -9.4, 10.9)]
        sweep(curve(pts, 2), 1, "paper", section=[(4.7, .05), (-4.7, .05), (-4.7, -.05), (4.7, -.05)])
        for s in (-1, 1):
            thruster((s * 9.1, 8.2, 5), 1.9, "white", (-72, 0, 0))
        text("04", (-9.1, -6.55, 5.6), 1.7, "white", (62, 0, 0))
    return dict(ground=-.05)


def pine(c, h):
    x, y, z = c
    cyl((x, y, z + h * .08), h * .05, h * .2, "bark", n=7, b=0)
    for k, (r, a, b) in enumerate(((.3, .1, .5), (.24, .34, .74), (.16, .6, 1))):
        lathe([(0, h * a + .1), (h * r, h * a), (h * r * .92, h * a + h * .03), (h * .02, h * b)], "leafC" if k % 2 else "leafA", c, n=9, angle=30)
        lathe([(h * r * .6, h * a + h * (b - a) * .36), (h * r * .5, h * a + h * (b - a) * .5), (h * .015, h * b + h * .02)], "snow", c, n=9)


def globe():
    for r, z, h, b, m in ((10.6, .8, 1.3, .3, "charcoal"), (10.85, 2.05, .35, 0, "g_cyan"), (11.1, 2.35, 1.6, .5, "woodD"), (10.85, 3.9, .6, .18, "brass"), (10.3, 4.4, .55, 0, "snow")):
        bm = plate_bm([(r * cos(2 * pi * k / 48), r * sin(2 * pi * k / 48)) for k in range(48)], h, b, 3)
        bmesh.ops.translate(bm, vec=(0, 0, z), verts=bm.verts)
        emit(hollow(bm, 9.2, 8.6, 0, 1.5, 0, y1=-3.9), [m, "warmwall"])
    for a in (45, 135, 225, 315):
        thruster((8.6 * cos(rad(a)), 8.6 * sin(rad(a)), .28), 1.2, "white")
    z = 11.9
    lathe([(10.35 * cos(rad(a)), z + 10.35 * sin(rad(a))) for a in range(-44, 91, 8)] + [(0, z + 10.35)], "glass", n=40, angle=80)
    ico((0, 3.4, 3.6), (8.8, 6.6, 5.4), "snow", 3, .16, .7, seed=3)
    # cottage on the hill
    with at((1.2, 2.2, 8.4), (0, 0, 12)):
        rbox((0, 0, -.6), (5.4, 4.2, 4), "brick", .2, .12)
        for s in (-1, 1):
            box((s * 1.55, 0, 4.3), (4.1, 5.4, .5), "snow", .18, (0, s * 40, 0))
        plate([(-2.6, 3.2), (2.6, 3.2), (0, 5.4)], 4.0, "brick", (0, 2, 0), UPRIGHT, 0)
        rbox((1.5, .6, 4), (.9, .9, 2.4), "stoneD", .1, .08), slab((1.5, .6, 6.3), (1.15, 1.15, .35), "snow", .12)
        for x in (-1.5, 1.5):
            box((x, -2.12, 1.7), (1.3, .2, 1.4), "g_warm", 0), box((x, -2.2, 1.7), (.14, .2, 1.4), "white", 0), box((x, -2.2, 1.7), (1.3, .2, .14), "white", 0)
        rbox((0, -2.1, -.4), (1.2, .3, 2.4), "woodD", .1, .08)
        cyl((0, -2.05, 3.9), .55, .3, "g_warm", (90, 0, 0), 0)
    for c, h in (((-5.4, 1.2, 6.0), 10.8), ((6.2, .8, 5.4), 9.2), ((-2.6, 5.6, 7.0), 10.4), ((4.4, 5.4, 6.2), 8.2), ((-6.9, -2.2, 4.4), 5.6), ((7.2, -2.4, 4.2), 5)):
        pine(c, h)
    for side, lo, hi, w in ((-1, 14, 56, .34), (-1, 62, 68, .26), (1, 30, 44, .2)):      # painted shine, so the dome reads as glass
        pts = [(side * 10.45 * cos(rad(e)) * sin(rad(52)), -10.45 * cos(rad(e)) * cos(rad(52)), z + 10.45 * sin(rad(e))) for e in np.linspace(lo, hi, 9)]
        sweep(pts, [w * sin(pi * (k + .35) / 8.7) for k in range(9)], "snow", 6)
    # entrance pod pushed through the glass
    bm = rbox_bm((11.8, 7.6, 9.9), 1.5, .5, 5, 3)
    bmesh.ops.translate(bm, vec=(0, -7.0, 1.2), verts=bm.verts)
    emit(hollow(bm, 9.2, 8.6, 0, 1.5, 0, y1=-3.8), ["white", "warmwall"])
    ico((0, -6.8, 11.0), (6.1, 3.9, 1.1), "snow", 3, .25, 1, seed=5)
    for k, x in enumerate((-4.6, -3.1, -1.2, 1.7, 3.4, 4.8)):
        lathe([(0, 0), (.24, -.1), (.02, -1.1 - .5 * (k % 3))], "snow", (x, -10.45, 11.0), n=6)
    with at((0, -10.7, 1.5)):
        portal(9, 8.4)
        room(8.8, 8.3, 6.8, "blue", .4)
    for s in (-1, 1):
        thruster((s * 4.4, 10.9, 4.2), 1.7, "white", (-68, 0, 0))
    return dict(ground=-.05)


def pad():
    """Boarding deck, 14 wide and 12 deep, 0.4 high. The door side is +Y."""
    rbox((0, 0, 0), (14, 12, .3), "charcoal", 1.6, .12)
    bm = rbox_bm((13.3, 11.3, .1), 1.4, 0, 5)
    cut = rbox_bm((12.6, 10.6, 1), 1.1, 0, 5)
    bmesh.ops.translate(cut, vec=(0, 0, -.5), verts=cut.verts)
    with at((0, 0, .29)):
        emit(carve(bm, [(cut, 0)]), "g_state")
    rbox((0, 0, .28), (12.1, 10.1, .1), "navy", .9, .03)
    for x in (-2.7, 2.7):                                        # four standing spots, one per player
        for y in (-3, 1.4):
            tube((x, y, .37), 1.32, 1.5, .04, "g_state", b=0, n=20)
            tube((x, y, .36), .0, 1.2, .03, "matt", b=0, n=20)
    for k in range(3):                                           # chevrons towards the door
        y = 3.4 + k * .62
        for s in (-1, 1):
            box((s * .78, y - .05, .4), (1.8, .26, .05), "g_state", 0, (0, 0, -s * 24))
    for x in (-1, 1):                                            # corner beacons
        for y in (-1, 1):
            with at((x * 6.45, y * 5.45, .3)):
                rbox((0, 0, 0), (.8, .8, 1.5), "white", .25, .12)
                rbox((0, 0, 1.45), (.62, .62, .3), "g_state", .2, .0)
                rbox((0, 0, 1.72), (.8, .8, .22), "charcoal", .25, .08)
    return dict(ground=0)


def sign():
    """Hovering room sign, centred on the origin. The screen is a 9.5 x 5.1 Studio part at y -0.72."""
    with at((0, .65, 0), UPRIGHT):
        emit(rbox_bm((11, 6.6, 1.1), 1.2, .3, 6, 3), "white")
    with at((0, -.4, 0), UPRIGHT):
        emit(rbox_bm((10.5, 6.1, .2), 1.0, .06, 6, 1), "g_state")
    with at((0, -.55, 0), UPRIGHT):
        emit(rbox_bm((10.1, 5.7, .16), .8, .05, 6, 1), "ink")
    with at((0, .74, 0), UPRIGHT):
        emit(rbox_bm((8.8, 4.4, .2), .7, .05, 5, 1), "charcoal")
    with at((0, .72, 0), (0, 0, 180)):                              # the back is seen from behind the capsules
        vent((0, 0, -.5), 6.4, 2.2, 6), text("DOUBLEG", (0, -.06, 1.35), .9, "white"), box((0, -.05, -1.85), (6.4, .1, .16), "g_state", 0)
    for s in (-1, 1):
        rbox((s * 5.75, .1, -1.3), (.7, 1.5, 2.6), "charcoal", .25, .15)
        thruster((s * 3.6, .15, -4.15), .6, "white")
    cyl((0, .1, 4.2), .1, 1.9, "steel", n=6), ball((0, .1, 5.2), .28, "g_state", n=8)
    return dict(ground=None)


def console():
    """Host console: the tilted screen is a 3.6 x 2.4 Studio part at (0, -.62, 4.05), leaning back 28 degrees."""
    rbox((0, 0, 0), (2.8, 2.4, .5), "charcoal", .7, .15)
    rbox((0, .1, .4), (1.5, 1.2, 2.7), "white", .45, .1)
    box((0, -.52, 1.7), (.3, .1, 1.9), "g_state", 0)
    with at((0, -.25, 4.05), (-28, 0, 0)):
        with at((0, .3, 0), UPRIGHT):
            emit(rbox_bm((4.4, 3.2, .5), .5, .14, 4, 2), "white")
        with at((0, -.15, 0), UPRIGHT):
            emit(rbox_bm((4.0, 2.8, .1), .4, 0, 4, 1), "g_state")
        with at((0, -.2, 0), UPRIGHT):
            emit(rbox_bm((3.8, 2.6, .1), .3, 0, 4, 1), "ink")
    return dict(ground=0)


def barrier():
    """Queue barrier, 7 wide."""
    for s in (-1, 1):
        with at((s * 3.5, 0, 0)):
            lathe([(0, .45), (.5, .45), (.95, .2), (1, 0)], "charcoal", n=14)
            cyl((0, 0, 1.9), .17, 3.2, "white", n=10, b=.03), tube((0, 0, 2.7), .17, .24, .3, "g_state", b=0, n=10), ball((0, 0, 3.6), .34, "brass", n=10)
    sweep([(3.4 * t, 0, 3.15 - 1.1 * (1 - t * t)) for t in [i / 7 - 1 for i in range(15)]], .16, "red", 6)
    return dict(ground=0)


MODELS = {"CapsuleLunchbox": lunchbox, "CapsuleStapler": stapler, "CapsuleClock": clock, "CapsuleTape": tape, "CapsuleGlobe": globe, "Pad": pad, "SignFrame": sign, "Console": console, "Barrier": barrier}
if __name__ == "__main__":
    run(MODELS)
