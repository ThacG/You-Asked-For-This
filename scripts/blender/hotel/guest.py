"""What stands in a guest room: the door and its leaf, the bed, the night table and the wardrobe."""
import math
from hotelkit import *  # noqa: F403

QUILT, QUILTD = "hteal:velvet", "htealD:velvet"


def guestdoor():
    for s in (-1, 1):
        x = s * 3.25
        span(x - .25, x + .25, -.55, .55, 0, 9.0, WAL, .06)
        for y in (-.62, .62):
            B((x, y, .55), (.5, .24, 1.1), WALD, .05)
            B((x, y, 5.0), (.3, .14, 7.4), WALL, .04)
            B((x, y, 8.85), (.5, .24, .3), WAL, .05)
            for k in (-.09, .09):
                B((x + k, y * 1.12, 5.0), (.07, .05, 6.8), WALD, 0)
    span(-3.5, 3.5, -.6, .6, 9.0, 9.7, WAL, .08)
    span(-3.5, 3.5, -.75, .75, 9.7, 10.0, WALL, .08)
    for y in (-.64, .64):
        B((0, y, 9.35), (5.6, .1, .34), WALD, .02)
    span(-3.0, 3.0, -.4, .4, 0, .1, BRASSD, .02)


def guestleaf():
    """Centred on its middle: 6 wide, 9 high."""
    B((0, 0, 0), (6, .26, 9), WAL, .04)
    for s in (-1, 1):                                       # both sides of the leaf
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            for z, h in ((2.15, 3.3), (-2.0, 3.6)):
                frame(0, z, 4.3, h, -.13, WALL, .22, .08)
                B((0, -.15, z), (3.2, .05, h - 1.1), WAL, 0)
            x = 2.35 if s < 0 else -2.35
            ball_((x, -.3, -.2), .17, BRASSL)
            cyl((x, -.15, -.2), .25, .08, BRASS, (90, 0, 0), 0, 8)
    B((0, -.17, 2.6), (1.9, .06, .62), BRASSL, .02)         # a blank brass plate
    # the red tag on the knob
    torus((2.35, -.21, -.33), .2, .04, "hred:cloth", (90, 0, 0), 8, 3)
    xz([(2.0, -1.75), (2.7, -1.75), (2.7, -.75), (2.55, -.45), (2.15, -.45), (2.0, -.75)], -.19, .05, "hred:cloth", 0)


def sheet_grid(pts, m):
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in r] for r in pts]
    for a, b in zip(rows, rows[1:]):
        for j in range(len(a) - 1):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    emit(bm, m, 50)


def quiltbed():
    # frame and legs, 2.6 free underneath
    span(-4.2, 4.2, -5.2, 5.2, 2.6, 3.1, WAL, .07)
    for s in (-1, 1):
        turned(s * 3.95, -4.95, 0, 2.65, .3, WAL, 8)
        B((s * 4.2, 5.22, 2.75), (.55, .5, 5.5), WAL, .08)
        ball_((s * 4.2, 5.22, 5.72), .34, WAL, 1)
    # headboard with an arched crest and a buttoned pad
    xz([(-4.0, 3.0), (4.0, 3.0), (4.0, 5.4)] + [(4.0 * cos(pi * i / 12), 5.4 + 1.55 * sin(pi * i / 12)) for i in range(1, 12)] + [(-4.0, 5.4)], 5.48, .36, WAL, .08)
    sweep([(4.0 * cos(pi * i / 12), 5.1, 5.4 + 1.45 * sin(pi * i / 12)) for i in range(13)], .14, WALL, 5)
    xz([(-3.2, 4.0), (3.2, 4.0), (3.2, 5.3)] + [(3.2 * cos(pi * i / 8), 5.3 + 1.0 * sin(pi * i / 8)) for i in range(1, 8)] + [(-3.2, 5.3)], 5.14, .2, QUILT, .08)
    for x, z in ((-2.0, 5.0), (0, 5.0), (2.0, 5.0), (-1.0, 5.75), (1.0, 5.75)):
        ball_((x, 4.93, z), .12, QUILTD)
    # mattress and quilt
    span(-4.25, 4.25, -5.2, 5.0, 3.0, 3.95, LINEN, .25)
    # puffed diamonds: a lattice whose seams are real edges, so the stitching lies on them
    node = lambda i, j: (-4.4 + 1.1 * i, -5.4 + 1.1 * j, 4.34 if (i + j) % 2 == 0 and 0 < i < 8 and j > 0 else 4.03)
    for i in range(8):
        for j in range(7):
            p = [node(i, j), node(i + 1, j), node(i + 1, j + 1), node(i, j + 1)]
            tris = ((p[0], p[1], p[3]), (p[1], p[2], p[3])) if (i + j) % 2 == 0 else ((p[0], p[1], p[2]), (p[0], p[2], p[3]))
            for t in tris:
                face(list(t), QUILT)
    for way in (-1, 1):
        for k in range(-5, 5):
            c = k * 2.2 - way * .1
            ends_ = [(x, way * (x - c)) for x in [-4.4 + 1.1 * i for i in range(9)] if -5.41 <= way * (x - c) <= 2.31]
            if len(ends_) > 1:
                rod((*ends_[0], 4.05), (*ends_[-1], 4.05), .05, "hbrassL:cloth", 3)
    # the quilt falls to just above the floor on the two sides and the foot, in soft folds
    path = [(-4.4, 2.3 - 7.7 * i / 14, -1, 0) for i in range(15)]
    path += [(-4.4 + 8.8 * i / 16, -5.4, 0, -1) for i in range(1, 16)]
    path += [(4.4, -5.4 + 7.7 * i / 14, 1, 0) for i in range(15)]

    def fold(i, z, deep):
        x, y, nx, ny = path[i]
        w = deep * (1, 0, -1.4, 0)[i % 4]
        return (x + nx * w, y + ny * w, z)

    levels = [(4.03, 0), (3.6, .03), (2.0, .07), (.5, .11), (.18, .12)]
    mats = [QUILT, QUILT, QUILT, "hbrassL:cloth"]
    for (z0, d0), (z1, d1), m in zip(levels, levels[1:], mats):
        for i in range(len(path) - 1):
            quad_ = [fold(i, z1, d1), fold(i + 1, z1, d1), fold(i + 1, z0, d0), fold(i, z0, d0)]
            face(quad_, m, 60)
            face([Vector(v) - Vector((path[i][2], path[i][3], 0)) * .05 for v in quad_][::-1], QUILTD, 60)
    out_ = lambda i, z, deep: Vector(fold(i, z, deep)) + Vector((path[i][2], path[i][3], 0)) * .04
    for i in range(0, len(path) - 2, 2):                       # the stitched diamonds go on down the sides
        hi, lo = (3.6, .03), (2.0, .07)
        a, b = (hi, lo) if i % 4 == 0 else (lo, hi)
        for p0, p1 in ((a, b), (b, a)):
            rod(out_(i, *p0), out_(i + 2, *p1), .04, "hbrassL:cloth", 3)
    # turned down sheet and pillows
    span(-4.4, 4.4, 2.1, 3.1, 4.0, 4.33, LINEN, .14)
    for s in (-1, 1):
        rbox((s * 2.05, 3.95, 3.95), (3.6, 1.7, .8), LINEN, .6, .35, (8, 0, s * 3), 3, 2)


def nighttable():
    for sx in (-1, 1):
        for sy in (-1, 1):
            turned(sx * 1.65, sy * 1.15, 0, .75, .27, WALD, 8)
            B((sx * 1.7, sy * 1.2, 1.85), (.4, .4, 2.3), WAL, .06)
    B((0, 0, .95), (3.6, 2.6, .25), WAL, .06)
    B((0, 1.2, 1.9), (3.2, .18, 1.9), WALD, .02)
    B((0, 0, 2.45), (3.7, 2.7, .95), WAL, .05)
    frame(0, 2.45, 2.8, .7, -1.35, WALL, .1, .08)
    ball_((0, -1.5, 2.45), .18, BRASSL)
    plate([(-2, -1.5), (2, -1.5), (2, 1.5), (-2, 1.5)], .28, WAL, (0, 0, 2.93), b=.1)
    lamp(0, 0, 3.2)


def lamp(x, y, z):
    """A brass table lamp with a pleated shade, 2.8 high."""
    lathe([(.7, z), (.72, z + .14), (.3, z + .3), (.18, z + .55), (.48, z + .95), (.4, z + 1.25), (.12, z + 1.45), (.1, z + 2.0)], BRASS, (x, y, 0), n=12, angle=50)
    shade(x, y, z + 1.6, z + 2.8, .98, .58)


def shade(x, y, z0, z1, r0, r1, n=14):
    ring = lambda r, z, k: [(x + r * (1 if i % 2 == 0 else k) * cos(2 * pi * i / (2 * n)), y + r * (1 if i % 2 == 0 else k) * sin(2 * pi * i / (2 * n)), z) for i in range(2 * n + 1)]
    for a, b in zip(ring(r0, z0, .91), ring(r0, z0, .91)[1:]):
        pass
    sheet_grid([ring(r0, z0, .91), ring(r1, z1, .91)], "hcream:cloth")
    lathe([(r0 * .955, z0 + .05), (r1 * .955, z1 - .05)], SOFT, (x, y, 0), n=n, angle=20)    # lit through, between the pleats
    lathe([(r0 * .86, z0 + .04), (r1 * .86, z1 - .04)], GLOW, (x, y, 0), n=n, inside=True)
    torus((x, y, z0), r0 * .95, .06, BRASSL, n=n, k=3)
    torus((x, y, z1), r1 * .95, .05, BRASSL, n=n, k=3)
    lathe([(0, z1 - .05), (r1 * .9, z1 - .05)], "hsand:cloth", (x, y, 0), n=n)
    ball_((x, y, z1 + .1), .12, BRASS)
    for i in range(3):
        a = i * 2 * pi / 3
        rod((x, y, z0 + .4), (x + cos(a) * r0 * .9, y + sin(a) * r0 * .9, z0), .04, BRASSD, 3)
    ico((x, y, z0 + .45), .28, GLOW, 1)


def tallwardrobe():
    for sx in (-1, 1):
        for sy in (-1, 1):
            lathe([(.22, 0), (.5, .2), (.42, .5), (.3, .7)], WALD, (sx * 3.4, sy * 1.4, 0), n=8)
    span(-4, 4, -2, 2, .65, 1.3, WAL, .1)
    span(-3.7, 3.7, -1.65, 1.85, 1.3, 9.3, WAL, .06)
    for s in (-1, 1):
        B((s * 3.5, -1.72, 5.3), (.5, .2, 8.0), WALL, .05)
        x = s * 1.6
        B((x, -1.72, 5.3), (3.1, .16, 7.6), WAL, .05)
        pane = [(x + px, z) for px, z in arched(2.3, 5.0, 8.0, .65, 8)]
        xz(pane, -1.8, .06, WAL, 0)
        sweep([(px, -1.86, z) for px, z in pane[1:] + pane[:2]], .11, WALL, 4, caps=False)
        frame(x, 3.1, 2.4, 2.6, -1.8, WALL, .2, .09)
        ball_((s * .3, -2.0, 4.9), .15, BRASSL)
        with at((s * 3.7, 0, 0), (0, 0, s * 90)):
            frame(0, 5.3, 2.8, 7.2, 0, WALL, .2, .1)
    span(-4, 4, -2, 2, 9.3, 9.75, WAL, .12)
    out = [(-3.8, 9.75), (3.8, 9.75), (3.6, 10.0), (2.2, 10.05)] + [(2.1 * cos(pi * i / 10), 9.95 + 1.0 * sin(pi * i / 10)) for i in range(11)] + [(-2.2, 10.05), (-3.6, 10.0)]
    xz(out, -1.3, .55, WAL, .08)
    sweep([(2.05 * cos(pi * i / 10), -1.9, 9.95 + .92 * sin(pi * i / 10)) for i in range(11)], .09, WALL, 4)
    ball_((0, -1.9, 10.25), .24, WALL)


ROOMS = {"GuestDoor": guestdoor, "GuestLeaf": guestleaf, "QuiltBed": quiltbed, "NightTable": nighttable, "TallWardrobe": tallwardrobe}
