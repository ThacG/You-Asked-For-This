"""Basket, wall bars, climbing rope, benches, vaulting box and mat."""
from gymkit import *  # noqa: F403


def taper(x0, y0, x1, y1, z0, z1, m, b=.18, cy=0.0, cy1=None, dx=0.0):
    """A block that narrows upwards: half sizes at the foot and at the head."""
    bm = bmesh.new()
    cy1 = cy if cy1 is None else cy1
    v = [bm.verts.new((sx * x + dx, c + sy * y, z)) for x, y, c, z in ((x0, y0, cy, z0), (x1, y1, cy1, z1)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for q in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([v[i] for i in q])
    bevel(bm, b, 1)
    emit(bm, m, 35)


def basket():
    # the padded foot and the leaning neck
    taper(2.0, 1.45, 1.85, 1.3, 0, .9, NAVY, .2, 2.55)
    taper(1.75, 1.2, 1.1, .75, .9, 4.6, NAVY, .22, 2.55, 2.85)
    B((0, 2.85, 4.75), (2.5, 1.7, .5), NAVYL, .18)
    sec = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
    sweep([(0, 2.2, 4.7), (0, 3.85, 9.0)], .55, NAVY, section=sec, angle=30)
    sweep([(0, 3.85, 8.7), (0, 3.2, 13.6)], .45, NAVYL, section=sec, angle=30)
    for s in (-1, 1):
        sweep([(s * .3, 3.6, 8.4), (s * 1.9, 2.95, 12.1)], .2, NAVYD, 6)
    B((0, 3.25, 12.6), (1.6, .5, 2.4), NAVYD, .14)
    # the board
    span(-3.75, 3.75, 2.5, 2.98, 11.15, 15.85, "shtooth:shgloss", .14)
    frame = lambda x, z0, z1, r, y: sweep([(-x, y, z0), (x, y, z0), (x, y, z1), (-x, y, z1)], r, "shlred:shgloss", section=sec, closed=True, angle=30)
    frame(3.78, 11.15, 15.82, .2, 2.62)
    frame(1.35, 11.6, 13.65, .15, 2.45)
    # the ring, at 11 high where the ball goes through, and its bracket
    torus((0, .6, 11.0), 1.55, .17, "shball:shgloss", n=16, k=5)
    B((0, 2.3, 10.95), (1.1, .55, .7), "shball:shgloss", .12)
    for s in (-1, 1):
        rod((s * .4, 2.4, 10.65), (s * .85, 1.85, 10.95), .12, "shball:shgloss", 4)
    # the net: strings crossing both ways
    n = 10
    levels = ((10.9, 1.5, 0), (10.25, 1.3, .5), (9.55, 1.08, 1), (8.85, 1.0, 1.5))
    for way in (1, -1):
        for i in range(n):
            pts = []
            for z, r, t in levels:
                a = 2 * pi * (i + way * t) / n
                pts.append((r * cos(a), .6 + r * sin(a), z))
            sweep(pts, .065, "shwhite:coat", 3, caps=False)
    for z, r, t in levels[-1:]:
        torus((0, .6, z), r, .07, "shwhite:coat", n=10, k=3)


def wallbars():
    xs = (-5.55, -1.85, 1.85, 5.55)
    for x in xs:
        span(x - .42, x + .42, -.5, .6, 0, 13.55, "shwoodD:shwoodf", .14)
        span(x - .5, x + .5, -.6, .7, 13.35, 14.0, WOOD, .24)
        span(x - .5, x + .5, -.6, .7, 0, .5, WOOD, .14)
    for i in range(10):
        z = 1.45 + i * 1.28
        for a, b in zip(xs, xs[1:]):
            rod((a + .3, -.22, z), (b - .3, -.22, z), .26, WOODL if i % 3 else OAK, 8)


def climbrope():
    # the gold plate it hangs from
    span(-1.2, 1.2, -.4, .4, 22.5, 24.0, GOLD, .14)
    torus((0, 0, 22.2), .45, .17, GOLD, (90, 0, 0), n=5, k=3)
    # the rope: three lobes that twist as they go down
    k, steps = 6, 9
    rings = []
    for j in range(steps + 1):
        z = 1.3 + (21.9 - 1.3) * j / steps
        rings.append([((.56 if i % 2 == 0 else .36) * cos(2 * pi * i / k + j * .8), (.56 if i % 2 == 0 else .36) * sin(2 * pi * i / k + j * .8), z) for i in range(k)])
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rings]
    for a, b in zip(vs, vs[1:]):
        for i in range(k):
            bm.faces.new([a[i], a[(i + 1) % k], b[(i + 1) % k], b[i]])
    emit(bm, "shrope:canvas", 50)
    for z in (21.0, 14.6, 6.2):
        ico((0, 0, z), (.9, .9, .82), "shrope:canvas", 2, angle=80)
    # the cord from the plate up to the ceiling of the hall, 44 high
    rod((0, 0, 23.9), (0, 0, 43.8), .13, "shsteelD:shiny", 4)
    span(-.8, .8, -.5, .5, 43.6, 44.0, GOLDD, 0)
    lathe([(0, .1), (.7, .4), (.92, 1.0), (.66, 1.65), (0, 1.9)], "shrope:canvas", n=6, angle=70)


def gymbleachers():
    """Four benches, 24 wide: the lowest at the front. Seat heights 2.25, 4.5, 6.75 and 9."""
    for i in range(4):
        y0, y1, top = -5 + 2.5 * i, -2.5 + 2.5 * i, 2.25 * (i + 1)
        span(-11.75, 11.75, y0 + .22, y1 + (-.12 if i == 3 else .2), 0, top - .5, "shnavyD:coat", .02)
        # riser tiles
        for k in range(8):
            tile((-10.29 + k * 2.94, y0 + .22, top - 1.4), (1, 0, 0), (0, 0, 1), 2.82, 1.72, NAVY if (k + i) % 3 else NAVYL, .12, .14)
        # ends
        for s in (-1, 1):
            for r in range(i + 1):
                tile((s * 11.75, (y0 + y1) / 2, 2.25 * r + 1.1), (0, s, 0), (0, 0, 1), 2.36, 2.1, NAVY, .12, .14)
        # the seat: two boards
        for yy, w, m in ((y0 - .06, 1.3, WOODL), (y0 + 1.28, 1.22 if i < 3 else 1.18, WOOD)):
            span(-12, 12, max(-5, yy), min(5, yy + w), top - .55, top, m, .16)
    for k in range(8):
        for r in range(4):
            tile((-10.29 + k * 2.94, 4.88, 2.2 * r + 1.1), (-1, 0, 0), (0, 0, 1), 2.82, 2.08, NAVY, .12, .14)


def vaultingbox():
    hw = lambda z: 3.45 - .62 * z / 4.0
    hd = lambda z: 1.98 - .36 * z / 4.0
    for i, (z0, z1) in enumerate(((.35, 1.5), (1.58, 2.73), (2.81, 3.95))):
        taper(hw(z0), hd(z0), hw(z1), hd(z1), z0, z1, (WOOD, WOODL, WOOD)[i], .1)
        span(-hw(z1) + .2, hw(z1) - .2, -hd(z1) + .2, hd(z1) - .2, z1 - .05, z1 + .12, "shwoodD:shwoodf", .02)
        z = (z0 + z1) / 2
        for s in (-1, 1):
            y = s * (hd(z) + .02)
            for x in (-1.55,):
                tile((x, y - s * .04, z), (-s, 0, 0), (0, 0, 1), 1.3, .52, "shwoodD:coat", .1, .08)
                tile((x, y + s * .06, z), (-s, 0, 0), (0, 0, 1), 1.0, .3, "shblack:coat", .02, .1)
    # the leather top, soft and rounded
    rbox((0, 0, 3.97), (5.95, 3.42, 1.03), "shleather:shgloss", 1.1, .42, seg=2, bseg=2)
    for s in (-1, 1):
        for x in (-2.95, 2.95):
            taper(.45, .4, .36, .34, 0, .4, "shblack:plastic", 0, s * 1.62, dx=x)


def gymmat():
    for i in range(3):
        rbox((-3.0 + 3.0 * i, 0, 0), (2.96, 4.95, 1.0), "shmat:shgloss", .3, .26, seg=1, bseg=2)
    for x in (-1.5, 1.5):
        span(x - .08, x + .08, -2.2, 2.2, .7, .95, "shnavyD:coat", 0)


SPORT = {"BasketHoop": basket, "WallBars": wallbars, "ClimbRope": climbrope, "GymBleachers": gymbleachers, "VaultingBox": vaultingbox, "GymMat": gymmat}
