"""Everything that hunts and does not walk on two legs: a visitor's ghost, a spider in sneakers, a loan shark, a security robot, a slime.

Every piece is modelled in one shared space (feet on z 0, front towards -Y) and turns around its joint in src/run/shared/CreatureArt.luau.
Usage: ../boss_desk/make.sh build ../creatures/critters.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from people import *  # noqa: F403


def cloth(rows, m, n=30, waves=5, angle=50):
    """A sheet that hangs: level rings of (x, y, z, half width, half depth, how deep the folds are). Folds grow towards the hem."""
    bm = bmesh.new()
    rings = []
    for x, y, z, w, d, fold in rows:
        ring = []
        for i in range(n):
            a = 2 * pi * i / n
            k = 1 + fold * cos(a * waves)
            ring.append(bm.verts.new((x + w * k * sin(a), y - d * k * cos(a), z + fold * .9 * sin(a * waves * 2 + x))))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)


# ---------------------------------------------------------------- the ghost: signed in years ago, never signed out

SHEET = "snow"


def ghost_body():
    cloth([(0, .1, 2.7, 1.5, 1.3, .1), (0, .06, 3.3, 1.42, 1.22, .07), (0, 0, 4.1, 1.3, 1.12, .035), (0, -.02, 4.7, 1.26, 1.1, .01), (0, -.05, 5.4, 1.28, 1.16, 0), (0, -.05, 6.1, 1.18, 1.1, 0), (0, 0, 6.65, .84, .8, 0), (0, 0, 6.95, .4, .4, 0), (0, 0, 7.02, .12, .12, 0)], SHEET)
    for s in (-1, 1):
        with at((s * .46, -1.12, 5.72), (6, s * 8, s * 20)):                                         # holes cut with blunt scissors
            plate([(.3 * sin(rad(a)) * (1 + .1 * (a % 80 == 0)), .42 * cos(rad(a)) * (1 + .1 * (a % 120 == 0))) for a in range(0, 360, 40)][::-1], .12, "ink", (0, .05, 0), UPRIGHT, 0)
            ball((s * -.03, -.08, -.04), (.13, .05, .17), "g_cyan", n=8)
    with at((0, -1.2, 4.86), (2, 0, 0)):
        plate([(.3 * sin(rad(a)), .4 * cos(rad(a))) for a in range(0, 360, 36)][::-1], .12, "ink", (0, .05, 0), UPRIGHT, 0)
    for s in (-1, 1):
        sweep([(s * .95, -.62, 4.75), (s * .72, -1.02, 4.2), (s * .36, -1.26, 3.66)], .05, "red", 5)                                                 # a lanyard
    with at((.0, -1.34, 3.28), (-9, 0, 4)):
        box((0, 0, 0), (.98, .08, .72), "white", .04, seg=1), box((0, -.05, .22), (.98, .03, .26), "red", 0)
        text("VISITOR", (0, -.07, .22), .17, "white", (90, 0, 0), .01)
        box((-.26, -.05, -.12), (.28, .03, .32), "ink", 0)
        for k in range(3):
            box((.18, -.05, -.02 - k * .1), (.4, .02, .04), "charcoal", 0)
    box((.5, -1.06, 6.36), (.4, .06, .4), "noteY", .02, (-28, 14, 30), 1)                                                                             # a patch


def ghost_hem():
    cloth([(.2, .62, .55, 1.0, .9, .26), (.1, .42, 1.05, 1.28, 1.12, .19), (0, .24, 1.8, 1.44, 1.26, .14), (0, .1, 2.7, 1.5, 1.3, .1), (0, .1, 2.86, 1.2, 1.0, 0)], SHEET)


def ghost_arm(s):
    def f():
        cloth([(s * 1.05, 0, 5.0, .2, .3, 0), (s * 1.3, -.1, 4.9, .4, .44, 0), (s * 1.66, -.35, 4.25, .42, .42, .05), (s * 1.8, -.66, 3.6, .5, .46, .12), (s * 1.82, -.72, 3.3, .56, .5, .18)][::-1], SHEET, 16, 4)
        if s < 0:                                                                                                                                     # coffee, cold since 1998
            with at((-1.8, -1.12, 3.72), (0, 0, 40)):
                lathe([(0, 0), (.3, 0), (.34, .05), (.34, .7), (.29, .7), (.29, .58), (0, .58)], ["blue", "blue", "blue", "blue", "blue", "coffee"], n=12)
                torus((0, -.42, .36), .19, .055, "blue", (0, 90, 0), 10, 5)
    return f


# ---------------------------------------------------------------- the spider: eight legs, eight sneakers, no patience

FUZZ, NIGHT = "violet", "leather"
SHOES = ["red", "yellow", "teal", "orange"]
HIPS = [(-1.15, 34), (-.6, 74), (0, 104), (.55, 142)]                       # where a leg starts and which way it points, front to back


def spider_body():
    ball((0, -.35, 2.45), (1.2, 1.25, .92), FUZZ, n=14)
    ball((0, -.3, 2.12), (1.05, 1.1, .7), NIGHT, n=12)
    for x, y, a, b in ((-.5, -.5, 20, -20), (.5, -.5, 20, 20), (0, .1, -20, 0), (-.4, .4, -30, -24), (.4, .4, -30, 24)):
        lathe([(.24, 0), (.14, .3), (0, .56)], NIGHT, (x, y, 3.12), (-a, b, 0), 5)
    with at((0, -1.5, 2.75), (8, 0, 0)):                                   # the head
        ball((0, 0, 0), (1.05, .85, .82), FUZZ, n=14)
        for x, z, r in ((.38, .12, .36), (.86, .3, .2), (.3, .6, .17), (.68, .62, .14)):
            for s in (-1, 1):
                y = -.78 * math.sqrt(max(.05, 1 - (x / 1.12) ** 2 - (z / .9) ** 2 * .7))
                with at((s * x, y, z), (0, 0, s * 26 * x)):
                    ball((0, 0, 0), (r, r * .6, r), "snow", n=10), ball((s * -.1 * r, -r * .5, -.1 * r), (r * .5, r * .3, r * .5), "ink", n=8)
        for s in (-1, 1):
            with at((s * .44, -.92, .58), (0, s * -20, s * 14)):
                box((0, 0, 0), (.62, .16, .12), NIGHT, .03, seg=1)
        sweep([(-.6, -.62, -.36), (-.3, -.8, -.46), (0, -.84, -.42), (.3, -.8, -.46), (.6, -.62, -.36)], .07, "ink", 5)


def spider_jaw():
    for s in (-1, 1):
        ball((s * .3, -2.24, 2.12), (.26, .28, .34), NIGHT, n=8)
        lathe([(.16, 0), (.13, .3), (0, .72)], "cream", (s * .3, -2.32, 1.96), (170, s * 14, 0), 7)


def spider_back():
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=12, radius=1)
    for f in bm.faces:
        f.material_index = 1 if int((f.calc_center_median().z + 1) * 6) % 3 == 1 else 0
    with at((0, 2.1, 3.25), (64, 0, 0), (1.6, 1.5, 1.95)):
        emit(bm, [FUZZ, NIGHT], 50)
    skin([(0, .5, 2.2, .3, .3), (0, .9, 2.7, .42, .42)], NIGHT, None, 9)
    r = random.Random(8)
    for i in range(16):
        a, b = r.uniform(-70, 70), r.uniform(-60, 62)
        d = Vector((sin(rad(a)) * cos(rad(b)), sin(rad(b)), cos(rad(a)) * cos(rad(b))))
        with at((d.x * 1.5, 2.2 + d.y * 1.72, 3.25 + d.z * 1.4), (-b, a, 0)):
            lathe([(.17, 0), (0, .52)], NIGHT, (0, 0, -.06), n=5)
    with at((0, 1.95, 4.78), (-14, 0, 0)):                                   # a big yellow post-it. It says HI.
        box((0, 0, .1), (1.1, 1.1, .05), "noteY", .01, (0, 0, 8), 1), text("HI", (0, 0, .14), .55, "ink", (0, 0, 188), .012)


def spider_leg(s, i):
    def f():
        y, a = HIPS[i]
        out = Vector((sin(rad(a)) * s, -cos(rad(a)), 0))
        p = Vector((s * .85, y, 2.45))
        path = [p, p + out * 1.25 + Vector((0, 0, 1.5)), p + out * 2.1 + Vector((0, 0, 1.55)), p + out * 3.0 + Vector((0, 0, -.3)), p + out * 3.25 + Vector((0, 0, -2.0))]
        pts = curve(path, 3)
        k = len(pts) - 1
        sweep(pts, [.3 - .13 * j / k + .07 * sin(pi * min(1, j / k * 2)) for j in range(k + 1)], FUZZ, 7)
        ball(tuple(path[2]), (.28, .28, .26), NIGHT, n=8)
        foot = path[-1]
        with at((foot.x, foot.y, 0), (0, 0, math.degrees(math.atan2(out.x, -out.y)))):
            skin([(0, -.16, 0, .29, .56), (0, -.16, .13, .31, .58)], "white", None, 10)
            skin([(0, -.16, .11, .28, .54), (0, -.14, .28, .28, .5), (0, .04, .42, .24, .32), (0, .1, .62, .23, .25)], SHOES[(i + (s < 0) * 2) % 4], None, 10)
            for q in (.3, .42):
                box((0, -.2 + q * .3, q + .02), (.34, .06, .05), "white", 0, (40, 0, 0))
            lathe([(.2, 0), (.27, .06), (.27, .2), (.2, .26)], "white", (0, .1, .58), n=9)
    return f


# ---------------------------------------------------------------- the shark: a loan shark, to be exact

GREY, BELLY = "glaze", "ceramic"


def fish(rows, n=14, low=-.28, white=2):
    """Rings along y: (y, z, half width, half height). Everything below low is belly."""
    bm = bmesh.new()
    rings = [[bm.verts.new((w * sin(2 * pi * (i + .5) / n), y, z + h * cos(2 * pi * (i + .5) / n))) for i in range(n)] for y, z, w, h in rows]
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = 1 if cos(2 * pi * (i + 1) / n) < low else 0
    bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [GREY, BELLY], 44)


def shark_body():
    fish([(-4.6, 2.75, .3, .22), (-4.3, 2.75, .75, .5), (-3.6, 2.75, 1.2, .82), (-2.7, 2.62, 1.5, 1.12), (-2.0, 2.5, 1.66, 1.35), (-1.0, 2.4, 1.76, 1.6), (.2, 2.4, 1.62, 1.55), (1.4, 2.46, 1.24, 1.2)], low=-.42)
    box((0, -3.1, 1.95), (1.7, 1.9, .1), "darkred", .03, (6, 0, 0), 1)                                                                             # roof of the mouth
    for i in range(11):                                                                                                                             # a grin on credit
        a = -80 + i * 16
        with at((1.12 * sin(rad(a)), -2.95 - 1.28 * cos(rad(a)), 2.05), (0, 0, a)):
            plate([(-.17, .1), (.17, .1), (0, -.38)], .1, "gold" if i == 7 else "snow", (0, .05, 0), UPRIGHT, .01, 1)
    for s in (-1, 1):
        with at((s * 1.12, -3.05, 3.02), (0, s * 22, s * 52)):
            ball((0, 0, 0), (.3, .16, .3), "snow", n=10), ball((-s * .02, -.12, -.04), (.14, .08, .16), "ink", n=8)
            box((0, -.08, .25), (.72, .2, .16), "ink", .04, (0, s * -20, 0), 1)
        for k in range(3):
            box((s * (1.63 - k * .01), -1.55 + k * .32, 2.6), (.08, .1, .95 - k * .1), "ink", .03, (0, s * 6, 0), 1)
        ball((s * .3, -4.4, 2.95), (.09, .12, .07), "ink", n=6)
    # the dorsal fin: what you see of it
    loft([[(-.24, -.9, 3.7), (.24, -.9, 3.7), (.2, 1.5, 3.4), (-.2, 1.5, 3.4)], [(-.17, .1, 5.0), (.17, .1, 5.0), (.13, 1.5, 4.9), (-.13, 1.5, 4.9)], [(-.07, 1.15, 6.15), (.07, 1.15, 6.15), (.06, 1.72, 6.1), (-.06, 1.72, 6.1)]], GREY, 40)
    lathe([(.26, -.05), (.3, .02), (.26, .09)], "gold", (0, .62, 4.55), (0, 0, 0), 10, scale=(.8, 2.6, 1))                                             # and a ring on it
    # a tie, for the paperwork
    lathe([(1.7, -.12), (1.8, 0), (1.7, .12)], "white", (0, -1.55, 2.42), (90, 0, 0), 18, scale=(.98, .9, 1), angle=30)
    with at((0, -1.78, .98), (-64, 0, 0)):
        plate([(-.24, .2), (.24, .2), (.16, -.2), (-.16, -.2)], .2, "red", (0, 0, 0), UPRIGHT, .04, 1)
        plate([(-.15, -.16), (.15, -.16), (.34, -1.3), (0, -1.65), (-.34, -1.3)], .1, "red", (0, .03, 0), UPRIGHT, .03, 1)


def shark_jaw():
    loft([[(-1.2, -2.0, 1.98), (1.2, -2.0, 1.98), (.9, -2.0, 1.2), (-.9, -2.0, 1.2)], [(-1.12, -3.1, 1.98), (1.12, -3.1, 1.98), (.75, -3.0, 1.32), (-.75, -3.0, 1.32)], [(-.6, -4.05, 1.98), (.6, -4.05, 1.98), (.36, -3.8, 1.5), (-.36, -3.8, 1.5)]], BELLY, 60)
    box((0, -2.9, 1.99), (1.5, 1.7, .06), "darkred", 0)
    ball((0, -2.85, 2.02), (.46, .85, .1), "pink", n=9)
    for i in range(9):
        a = -76 + i * 19
        with at((1.0 * sin(rad(a)), -2.9 - 1.06 * cos(rad(a)), 1.95), (0, 0, a)):
            plate([(-.15, -.08), (.15, -.08), (0, .36)][::-1], .1, "snow", (0, .05, 0), UPRIGHT, .01, 1)


def shark_tail():
    fish([(1.3, 2.46, 1.26, 1.22), (2.2, 2.55, .92, .9), (3.1, 2.68, .6, .62), (3.9, 2.8, .36, .42)], 12, -.42)
    loft([[(-.12, 2.4, 3.3), (.12, 2.4, 3.3), (.1, 3.1, 3.15), (-.1, 3.1, 3.15)], [(-.05, 2.95, 3.95), (.05, 2.95, 3.95), (.05, 3.25, 3.9), (-.05, 3.25, 3.9)]], GREY, 40)


def shark_tip():
    for z1, z2, y in ((4.0, 5.3, 5.5), (2.0, 1.1, 5.0)):
        loft([[(-.24, 3.7, 2.85), (.24, 3.7, 2.85), (.18, 4.6, 2.85), (-.18, 4.6, 2.85)], [(-.17, 4.2, z1), (.17, 4.2, z1), (.12, 4.95, z1), (-.12, 4.95, z1)], [(-.05, y - .35, z2), (.05, y - .35, z2), (.05, y + .1, z2), (-.05, y + .1, z2)]], GREY, 40)


def shark_fin(s):
    return lambda: loft([[(s * 1.3, -.9, 1.75), (s * 1.3, .5, 1.75), (s * 1.3, .5, 1.45), (s * 1.3, -.9, 1.45)], [(s * 2.4, -.2, 1.3), (s * 2.4, .85, 1.3), (s * 2.4, .85, 1.12), (s * 2.4, -.2, 1.12)], [(s * 3.3, .8, .78), (s * 3.3, 1.3, .78), (s * 3.3, 1.3, .7), (s * 3.3, .8, .7)]], GREY, 40)


def shark_hat():
    with at((0, -2.75, 3.66), (-9, 0, 0)):                                   # a fedora. It never comes off.
        with at((0, 0, 0), (0, 0, 0), (1, 1.16, 1)):
            lathe([(0, 0), (1.2, -.04), (1.34, .06), (1.2, .12), (.76, .14), (.74, .78), (.6, .98), (0, .9)], "leather", n=18)
            lathe([(.76, .14), (.8, .18), (.79, .38), (.75, .42)], "red", n=18)
        box((0, -.1, .98), (.16, 1.1, .1), "ink", .04, (0, 0, 0), 1)


# ---------------------------------------------------------------- the robot: night shift security, one warning light too many

def robot_base():
    for s in (-1, 1):                                                        # tracks
        with at((s * 1.12, 0, .62), (0, 90, 0)):
            plate(arcpts(.6, 180, 360, 6, (0, -.75)) + arcpts(.6, 0, 180, 6, (0, .75)), .56, "rubber", (0, 0, -.28), b=.06, seg=1)
        for y in (-.75, 0, .75):
            cyl((s * 1.42, y, .62), .36 if y else .26, .08, "yellow" if y else "steel", (0, 90, 0), .03, 10)
        for i in range(7):
            box((s * 1.12, -1.15 + i * .38, 1.2), (.64, .16, .12), "charcoal", .03, seg=1)
    rbox((0, 0, .55), (1.9, 1.9, .8), "gunmetal", .4, .1, seg=3, bseg=1)
    cyl((0, 0, 1.5), .5, .5, "charcoal", n=12)


def robot_body():
    lathe([(0, 1.62), (.95, 1.62), (1.25, 1.85), (1.36, 2.4), (1.36, 3.7), (1.2, 4.12), (.7, 4.3), (0, 4.3)], ["teal", "teal", "teal", "white", "teal", "teal", "teal"], n=18)
    lathe([(1.36, 2.36), (1.42, 2.4), (1.42, 2.52), (1.36, 2.56)], "yellow", n=18), lathe([(1.36, 3.6), (1.42, 3.64), (1.42, 3.76), (1.36, 3.8)], "yellow", n=18)
    with at((0, -1.36, 3.1), (0, 0, 0)):                                     # its screen is not amused
        rbox((0, .02, -.46), (1.4, .24, .92), "ink", .1, .05, seg=2, bseg=1)
        for s in (-1, 1):
            box((s * .32, -.13, .16), (.34, .04, .09), "g_cyan", 0, (0, s * 18, 0))
        sweep([(-.36, -.13, -.24), (-.18, -.13, -.12), (.18, -.13, -.12), (.36, -.13, -.24)], .04, "g_cyan", 4)
    box((0, -1.2, 2.06), (.9, .12, .3), "yellow", .03, (-24, 0, 0), 1), text("SECURITY", (0, -1.28, 2.06), .15, "ink", (66, 0, 0), .01)
    for s in (-1, 1):
        ball((s * 1.42, 0, 3.6), (.34, .4, .4), "yellow", n=10)
        bolts([(s * .95, -1.02, 3.95)], "steel", .08, (60, 0, s * 40))
    vent((0, 1.36, 3.0), 1.1, .9, 4, "charcoal")
    sweep([(-.5, 1.2, 2.2), (-.7, 1.6, 2.0), (-.3, 1.7, 1.6), (.2, 1.3, 1.5)], .07, "red", 5)                                                          # a cable that should be inside


def robot_head():
    cyl((0, 0, 4.4), .42, .36, "charcoal", n=12)
    lathe([(0, 4.52), (.95, 4.52), (1.08, 4.66), (1.08, 5.1), (.92, 5.6), (.5, 5.9), (0, 5.98)], ["white", "white", "white", "teal", "teal", "teal"], n=16)
    with at((0, -.98, 5.1), (0, 0, 0)):                                      # one big lamp for an eye
        tube((0, .4, 0), .42, .58, .5, "charcoal", UPRIGHT, .05, 14)
        cyl((0, -.17, 0), .45, .1, "g_torch", UPRIGHT, .02, 14)
        box((0, -.02, .52), (1.24, .34, .14), "yellow", .04, (-14, 0, 0), 1)
    cyl((0, 0, 6.02), .3, .16, "charcoal", n=10), lathe([(.24, 6.08), (.24, 6.34), (.14, 6.5), (0, 6.52)], "g_red", n=10)
    for s in (-1, 1):
        cyl((s * 1.1, .05, 5.0), .24, .2, "yellow", (0, 90, 0), .04, 10)
    sweep([(1.16, .1, 5.05), (1.3, .2, 5.7), (1.24, .3, 6.35)], .035, "steel", 4), ball((1.24, .3, 6.38), .09, "red", n=6)
    cyl((-.58, .3, 5.86), .24, .3, "blue", (-18, -28, 0), .04, 10)                                                                                   # a mug somebody left up there
    torus((-.8, .16, 5.94), .12, .035, "blue", (70, 0, 40), 8, 4)


def robot_arm(s):
    def f():
        sweep(curve([(s * 1.55, 0, 3.6), (s * 1.95, -.1, 3.3), (s * 1.95, -.4, 2.8), (s * 1.8, -1.0, 2.62)], 3), .17, "charcoal", 7)
        with at((s * 1.8, -1.2, 2.62)):
            if s > 0:                                                         # it calls this a barcode scanner
                rbox((0, -.1, -.3), (.62, 1.1, .6), "yellow", .12, .06, seg=2, bseg=1)
                cyl((0, -.86, 0), .2, .5, "gunmetal", UPRIGHT, .04, 10), cyl((0, -1.14, 0), .15, .1, "g_red", UPRIGHT, .02, 10)
                box((0, .05, .36), (.2, .5, .16), "ink", .04, seg=1)
            else:                                                             # and a stamp
                cyl((0, -.2, .1), .15, .7, "woodM", n=8), ball((0, -.2, .5), .24, "woodM", n=8)
                rbox((0, -.2, -.5), (.86, .62, .3), "woodL", .08, .04, seg=2, bseg=1), box((0, -.2, -.54), (.8, .56, .1), "red", .02, seg=1)
                for k in (-1, 1):
                    sweep([(0, .1, 0), (k * .3, -.05, .05), (k * .2, -.36, .08)], .09, "gunmetal", 5)
    return f


# ---------------------------------------------------------------- the slime: ate the stationery cupboard

def slime_body():
    n = 20
    rows = [(.0, 2.75, .1), (.22, 2.95, .1), (.7, 2.6, .05), (1.5, 2.35, .02), (2.5, 2.12, .02), (3.4, 1.68, .02), (4.05, 1.1, .02), (4.42, .55, 0), (4.62, .16, 0)]
    bm = bmesh.new()
    rings = [[bm.verts.new((r * (1 + w * sin(i * 2.4 + 1) + w * .6 * cos(i * 1.7)) * sin(2 * pi * i / n), -r * (1 + w * sin(i * 2.4 + 1)) * .92 * cos(2 * pi * i / n), z)) for i in range(n)] for z, r, w in rows]
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, "glass", 70)


def slime_face():
    with at((0, .1, 0)):
        slime_look()


def slime_look():
    for s, r in ((-1, .5), (1, .62)):
        with at((s * .74, -1.94, 2.9), (-14, 0, s * 20)):
            ball((0, 0, 0), (r, r * .55, r), "snow", n=12), ball((s * -.08, -r * .42, -.04), (r * .46, r * .24, r * .5), "ink", n=9), ball((s * -.08 - .1, -r * .64, .12), (.09, .04, .09), "snow", n=6)
    with at((0, -2.14, 1.72), (-8, 0, 0)):
        plate([(-.95, .3), (-.5, .16), (0, .12), (.5, .16), (.95, .3), (.72, -.24), (.3, -.48), (-.3, -.48), (-.72, -.24)][::-1], .16, "darkred", (0, .06, 0), UPRIGHT, .03, 1)
        for x, h in ((-.42, .26), (.36, .34)):
            box((x, -.12, .12 - h / 2), (.28, .1, h), "cream", .03, seg=1)
        ball((.12, -.1, -.32), (.34, .08, .13), "pink", n=8)


def slime_bits():
    with at((-.9, .2, 2.0), (30, 24, 40)):                                    # a mug
        cyl((0, 0, 0), .42, .8, "red", n=12), torus((.5, 0, 0), .24, .07, "red", (90, 0, 0), 10, 5)
    with at((.9, .4, 1.3), (-20, 14, -50)):                                   # a stapler
        box((0, 0, 0), (.4, 1.5, .16), "ink", .05, seg=1), box((0, .06, .3), (.36, 1.4, .24), "blue", .08, (8, 0, 0), 1)
    with at((.35, .5, 3.3), (40, 40, 10)):                                    # a phone, still ringing
        box((0, 0, 0), (.9, .6, .22), "yellow", .08, seg=1), box((0, 0, .24), (1.0, .26, .16), "yellow", .06, seg=1)
    for x, y, z, a, m in ((-.4, -.3, 1.0, 20, "yellow"), (1.3, -.4, 2.3, 70, "teal"), (-1.4, .3, 1.1, -30, "orange")):
        with at((x, y, z), (a, 60, a)):                                       # pencils
            cyl((0, 0, 0), .1, 1.1, m, n=6, b=0), lathe([(.1, 0), (0, .24)], "woodL", (0, 0, .55), n=6)
    with at((0, .9, 2.4), (70, 20, 30)):
        box((0, 0, 0), (1.0, .06, .7), "white", .02, seg=1), box((0, -.05, .2), (1.0, .03, .22), "red", 0)                                               # somebody's badge
    sweep([(-.9, -.4, .6), (-.4, -.9, .5), (.3, -.8, .56), (.9, -.7, .5)], .13, "ceramic", 6)                                                            # best not to ask
    for p in ((-.98, -.4, .74), (-.98, -.3, .5), (.98, -.66, .62), (.94, -.74, .4)):
        ball(p, .18, "ceramic", n=7)


def models():
    G, S, F, R, B = "Ghost", "Spider", "Shark", "Robot", "Slime"
    out = {G + "Body": ghost_body, G + "Hem": ghost_hem, G + "ArmL": ghost_arm(1), G + "ArmR": ghost_arm(-1),
           S + "Body": spider_body, S + "Jaw": spider_jaw, S + "Back": spider_back,
           F + "Body": shark_body, F + "Jaw": shark_jaw, F + "Tail": shark_tail, F + "TailTip": shark_tip, F + "FinL": shark_fin(1), F + "FinR": shark_fin(-1), F + "Hat": shark_hat,
           R + "Base": robot_base, R + "Body": robot_body, R + "Head": robot_head, R + "ArmL": robot_arm(1), R + "ArmR": robot_arm(-1),
           B + "Body": slime_body, B + "Face": slime_face, B + "Bits": slime_bits}
    for i in range(4):
        out[f"{S}LegL{i + 1}"], out[f"{S}LegR{i + 1}"] = spider_leg(1, i), spider_leg(-1, i)
    return {name: piece(build) for name, build in out.items() if not name.startswith((G, F, B))}      # those three are in crowd.py


if __name__ == "__main__":
    run(models())
