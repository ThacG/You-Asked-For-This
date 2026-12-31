"""The pieces that stand on the floor of the hospital hall."""
from hospkit import *  # noqa: F403


def ring(rows, m, n=48, inside=False, angle=35):
    lathe(rows, m, n=n, angle=angle, inside=inside)


def reception():
    n = 64
    out = []                                                    # the wooden slats, one outline round the desk
    for i in range(n):
        a = 2 * pi * i / n
        w = 2 * pi / n
        out += [(12.45 * cos(a + w * k), 12.45 * sin(a + w * k)) if deep else (12.08 * cos(a + w * k), 12.08 * sin(a + w * k)) for k, deep in ((.08, 0), (.16, 1), (.78, 1), (.86, 0))]
    bm = bmesh.new()
    lo, hi = [[bm.verts.new((x, y, z)) for x, y in out] for z in (.9, 3.55)]
    for i in range(len(out)):
        j = (i + 1) % len(out)
        f = bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
        f.material_index = 0 if i % 4 == 1 else 1
    emit(bm, ["hhwood:paintwood", "hhwoodD:paintwood"], 25)
    ring([(12.0, 0), (12.9, 0), (12.9, .22), (12.7, .34), (12.0, .34)], "hhwood:paintwood")
    ring([(12.0, .3), (12.72, .3), (12.72, .68), (12.0, .68)], LAMP)
    ring([(12.0, .64), (12.8, .64), (12.8, .85), (12.5, .98), (12.0, .98)], "hhwoodL:paintwood")
    ring([(9.8, 3.5), (12.8, 3.5), (13.0, 3.7), (13.0, 4.05), (12.8, 4.25), (9.8, 4.25), (9.6, 4.1), (9.6, 3.65), (9.8, 3.5)], WHITE, 56)
    ring([(12.4, 3.36), (12.7, 3.36), (12.7, 3.54), (12.4, 3.54)], "hhgold:hhgloss")
    ring([(9.9, 0), (9.9, 3.6)], CREAM, 40, True)
    ring([(8.2, 2.85), (9.95, 2.85), (9.95, 3.05), (8.2, 3.05), (8.2, 2.85)], "hhwoodL:paintwood", 40)
    for k in range(10):                                        # drawers under the inner table
        with at((0, 0, 0), (0, 0, 36 * k + 18)):
            B((0, 9.3, 1.45), (3.2, 1.1, 2.7), WHITE, .1)
            for z in (.8, 1.6, 2.35):
                B((0, 8.72, z), (2.8, .1, .62), CREAM, .04)
                B((0, 8.62, z), (.9, .12, .14), STEEL, 0)
    for turn in (-34, 34, 146, 214):                           # screens that look inwards
        with at((0, 0, 4.2), (0, 0, turn)):
            with at((0, -10.7, 0)):
                rbox((0, 0, 0), (1.7, 1.2, .16), DARK, .3, .05, seg=2, bseg=1)
                B((0, -.12, .65), (.38, .22, 1.1), DARK, .06)
                with at((0, .1, 1.25), (12, 0, 0)):
                    B((0, 0, 0), (3.3, .26, 1.95), "hhblack:hhgloss", .1)
                    face([(1.45, .14, -.78), (-1.45, .14, -.78), (-1.45, .14, .8), (1.45, .14, .8)], "g_cyan" if turn < 90 else "hhtealL:hhgloss")
                B((0, -.17, 1.3), (1.4, .12, .8), DARK, .05)
    for x in (-11.2, 11.2):                                    # the two lamps
        with at((x, 0, 4.2), (0, 0, 0), .95):
            lathe([(.85, 0), (.85, .16), (.55, .3), (.2, .4), (.18, 1.1), (.3, 1.2), (.14, 1.35), (.14, 1.6)], "hhgold:hhbrush", n=14, angle=40)
            lathe([(1.3, 1.45), (1.26, 1.75), (1.0, 2.25), (.55, 2.55), (0, 2.65)], LAMP, n=16, angle=70)
            lathe([(0, 1.44), (1.34, 1.44), (1.34, 1.56), (0, 1.56)], "hhgold:hhbrush", n=16)
            ico((0, 0, 2.72), .16, "hhgold:hhbrush", 1)
    with at((0, 2.6, 0)):                                      # the chair
        for k in range(5):
            with at((0, 0, 0), (0, 0, 72 * k)):
                B((.8, 0, .42), (1.5, .3, .2), STEEL, .05)
                ico((1.5, 0, .22), .22, BLACK, 1)
        cyl((0, 0, 1.4), .2, 2.0, STEELD, b=0, n=8)
        rbox((0, 0, 2.2), (3.0, 2.8, .7), SEAT, .7, .25, seg=3)
        with at((0, 1.3, 2.7), (-8, 0, 0)):
            rbox((0, .55, 1.8), (2.9, 3.5, .65), SEAT, .7, .22, (90, 0, 0), 3)
        for s in (-1, 1):
            sweep(soft([(s * 1.4, 1.1, 2.6), (s * 1.75, 1.0, 3.9), (s * 1.75, -.9, 3.9)], .4, 2), .2, DARK, 6)
    B((3.6, -10.9, 4.3), (1.3, .95, .1), "hhlinen:paper", 0, (0, 0, 20))
    B((3.75, -10.85, 4.37), (1.3, .95, .06), "hhlinen:paper", 0, (0, 0, 12))
    with at((-2.6, -11, 4.25), (0, 0, -8)):                    # a clipboard
        B((0, 0, .08), (1.3, 1.7, .14), ORANGE, .04)
        B((0, 0, .17), (1.1, 1.35, .04), "hhlinen:paper", 0)
        B((0, .72, .22), (.6, .22, .14), STEEL, .04)


def tubestation():
    # the cabinet
    span(.02, 3, -1.7, 2, .3, 5.4, TEAL, .12, 2)
    span(.1, 2.95, -1.65, 1.95, 0, .35, TEALD, .05)
    rbox((1.5, .13, 5.35), (3.1, 3.85, .8), WHITE, .4, .25, seg=3)
    B((1.5, -.1, 6.16), (2.0, .6, .12), LAMP, .05)
    rbox((1.55, -1.68, 3.0), (2.1, 3.4, .16), WHITE, .3, .06, (90, 0, 0), 3, 1)
    B((.85, -1.9, 2.3), (.12, .16, .5), STEEL, .04)
    for z in (.75, 5.0):
        cyl((2.7, -1.72, z), .1, .08, STEEL, (90, 0, 0), 0, 6)
    for k in range(4):
        B((3.0, .2, 3.6 + .35 * k), (.08, 1.8, .14), TEALD, 0)
    # the pedestal with the slot
    span(-3, -.05, -1.95, 1.4, .3, 1.75, TEAL, .1, 2)
    span(-2.95, -.1, -1.9, 1.4, 0, .35, TEALD, .05)
    span(-3.05, 0, -2.0, 1.45, 1.7, 3.15, WHITE, .16, 2)
    rbox((-1.52, -1.98, 2.4), (2.1, .72, .12), ORANGE, .2, .04, (90, 0, 0), 2, 1)
    B((-1.52, -2.1, 2.42), (1.7, .06, .4), "hhblack:hhgloss", 0)
    B((-1.52, -1.99, 1.1), (1.2, .1, .1), TEALD, 0)
    x, y, r = -1.52, -.35, 1.08
    # chamber, collars and the carrier in it
    lathe([(r + .2, 3.1), (r + .2, 3.4), (r + .05, 3.5), (0, 3.5)], ORANGE, (x, y, 0), n=20)
    cyl((x, y, 4.95), r, 2.95, GLASS, b=0, n=20)
    lathe([(r - .1, 6.3), (r + .22, 6.3), (r + .3, 6.4), (r + .3, 6.85), (r + .2, 6.98), (0, 6.98)], ORANGE, (x, y, 0), n=20)
    lathe([(0, 3.5), (.5, 3.5), (.6, 3.62), (.6, 4.75), (.42, 5.1), (.2, 5.2), (0, 5.2)], WHITE, (x, y, 0), n=14, angle=50)
    lathe([(.62, 4.35), (.62, 4.55)], ORANGE, (x, y, 0), n=14)
    lathe([(.22, 5.15), (.26, 5.35), (0, 5.45)], ORANGE, (x, y, 0), n=10)
    # the pipe: up, over to the right, up again and into the wall
    q, low = .72, 8.55
    path = [(x, y, 6.9)] + [(px, y, pz) for px, pz in arcpts(1.3, 180, 90, 7, (x + 1.3, low - 1.3))] + [(.2, y, low)]
    sweep(path, q, GLASS, 14, caps=False)
    more = [(.2, y, low)] + [(px, y, pz) for px, pz in arcpts(.9, -90, 0, 6, (.4, low + .9)) + arcpts(.9, 180, 90, 6, (2.2, low + .9))[1:]] + [(2.6, y, low + 1.8)]
    sweep(more, q, GLASS, 14, caps=False)
    with at((.2, y, low), (0, 90, 0)):
        lathe([(.64, -.22), (.84, -.22), (.92, -.14), (.92, .14), (.84, .22), (.64, .22), (.64, -.22)], ORANGE, n=18)
    with at((2.75, y, 10.35), (0, 90, 0)):
        rbox((0, 0, -.55), (1.5, 1.95, 1.1), ORANGE, .45, .14, seg=3, bseg=1)


def sofa():
    for x in (-4.1, 0, 4.1):
        rbox((x, -.55, 1.55), (4.06, 3.9, 1.0), SEAT, .45, .28, seg=2, bseg=2)
        with at((x, 1.55, 2.3), (-7, 0, 0)):
            rbox((0, .5, 1.35), (4.06, 2.85, .85), SEAT, .45, .2, (90, 0, 0), 2, 1)
    B((0, -.4, 1.42), (12.4, .5, .4), STEELD, .06)
    B((0, 1.5, 1.42), (12.4, .4, .4), STEELD, .06)
    for s in (-1, 1):
        x = s * 6.55
        sweep(soft([(x, -2.1, 0), (x, -2.1, 3.3), (x, 1.9, 3.3), (x, 1.9, 0)], .9, 3), .36, STEEL, section=OCT, angle=50)
        B((x, -.1, 1.55), (.55, 3.6, .45), STEEL, .08)
        B((x, -.1, 2.45), (.4, 3.6, .3), STEEL, .06)
        for y in (-2.1, 1.9):
            B((x, y, .12), (.9, .9, .24), BLACK, .06)


def leaf(turn, tilt, long, wide, m, z0=4.0, drop=1.0):
    """One long leaf with a fold along its middle that rises from the pot and bends over."""
    n = 8
    d = Vector((cos(rad(turn)), sin(rad(turn)), 0))
    side_ = Vector((-d.y, d.x, 0))
    rows, p, a = [], Vector((d.x * .25, d.y * .25, z0)), tilt
    for i in range(n + 1):
        t = i / n
        w = wide * (sin(pi * min(1, t * .96 + .04)**.8)**.8 if 0 < t < 1 else .06 if t else .12)
        up = Vector((-d.x * sin(rad(a)), -d.y * sin(rad(a)), cos(rad(a))))
        rows.append([p + side_ * w + up * w * .34, p, p - side_ * w + up * w * .34, p - up * .09])
        p = p + (d * cos(rad(a)) + Vector((0, 0, sin(rad(a))))) * long / n
        a -= drop * 112 / n * (.35 + 1.3 * t)
    bm = bmesh.new()
    rows = [[bm.verts.new(v) for v in r] for r in rows]
    for a_, b_ in zip(rows, rows[1:]):
        for i in range(4):
            j = (i + 1) % 4
            bm.faces.new((a_[i], a_[j], b_[j], b_[i]))
    bm.faces.new(rows[0]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 24)


def planter():
    lathe([(0, 0), (2.0, 0), (2.4, .15), (3.2, 1.1), (3.5, 2.3), (3.3, 3.5), (2.85, 4.25), (2.75, 4.45), (2.45, 4.45), (2.35, 4.1), (0, 4.1)], "hhwhite:ceramic", n=26, angle=50)
    lathe([(2.36, 3.95), (1.2, 4.25), (0, 4.35)], "hhsoil:soil", n=14)
    for k in range(9):
        a = 2.4 * k
        ico((1.6 * cos(a), 1.6 * sin(a), 4.2), .32, "hhsoil:soil", 0)
    L, M, D = "hhleafL:leaf", "hhleaf:leaf", "hhleafD:leaf"
    for k in range(7):
        leaf(51.4 * k + 10, 46, 6.0, 1.25, D if k % 2 else M, 4.0, 1.15)
    for k in range(7):
        leaf(51.4 * k + 36, 62, 7.2, 1.45, M if k % 3 else L, 4.2, 1.08)
    for k in range(5):
        leaf(72 * k + 5, 76, 8.6, 1.5, L if k % 2 else M, 4.4, .98)
    for k in range(3):
        leaf(120 * k + 40, 85, 9.8, 1.3, L, 4.5, .8)


def bed():
    """The pillow lies at the back (+Y), the foot with the orange frame looks to the front."""
    span(-2.2, 2.2, -5.1, 5.0, 1.65, 2.15, CREAM, .1)
    span(-1.5, 1.5, -3.6, 3.6, 1.25, 1.7, STEELD, .08)
    for x in (-1.85, 1.85):
        for y in (-4.4, 4.2):
            cyl((x, y, 1.45), .2, .7, STEEL, b=0, n=8)
            B((x, y + .1, 1.12), (.62, .6, .26), DARK, .06)
            wheel((x, y + .15, .62), .62, .42, n=11)
    rbox((0, 0, 2.12), (4.2, 9.8, 1.0), "hhlinen:cloth", .45, .2, seg=2, bseg=1)
    rbox((0, -1.4, 2.2), (4.45, 6.7, 1.1), "hhblue:cloth", .4, .28, seg=3)
    rbox((0, 1.85, 2.35), (4.5, .95, 1.02), "hhlinen:cloth", .3, .15, seg=2, bseg=1)
    with at((0, 3.75, 3.0), (16, 0, 0)):
        rbox((0, 0, 0), (3.5, 1.9, .85), "hhlinen:cloth", .6, .38, seg=3, bseg=3)
    xz(rr(4.9, 3.9, .75, 4, (0, 4.05)), 5.4, .5, CREAM, .14)
    xz(rr(3.7, 2.6, .5, 3, (0, 4.3)), 4.95, .1, WHITE, .04)
    xz(rr(4.9, 2.6, .5, 3, (0, 2.95)), -5.0, .45, CREAM, .13)
    frame_xz(rr(2.6, 1.8, .35, 3, (0, 3.0)), rr(2.1, 1.3, .2, 3, (0, 3.0)), .16, ORANGE, -5.42, .05)
    for s in (-1, 1):
        for y0, y1 in ((-4.4, -.6), (.3, 4.2)):
            pts = [(s * 2.42, y, z) for y, z in soft([(y0, 2.0), (y0, 4.25), (y1, 4.25), (y1, 2.0)], .6, 3)]
            sweep(pts, .17, CREAM, 6)
            sweep([(s * 2.42, y0, 3.3), (s * 2.42, y1, 3.3)], .12, CREAM, 5)
            sweep([(s * 2.42, (y0 + y1) / 2, 2.1), (s * 2.42, (y0 + y1) / 2, 4.2)], .12, CREAM, 5)


def drip():
    for k in range(5):
        with at((0, 0, 0), (0, 0, 72 * k - 90)):
            plate([(0, -.32), (1.2, -.2), (1.2, .2), (0, .32)], .22, CREAM, (0, 0, .72), b=0)
            cyl((1.14, 0, .34), .34, .3, BLACK, (90, 0, 0), 0, 8)
    lathe([(.42, .8), (.3, 1.15), (0, 1.15)], CREAM, n=8)
    cyl((0, 0, 4.9), .17, 7.8, STEEL, b=0, n=7)
    B((0, 0, 4.1), (.52, .52, .7), STEELD, .06)
    B((.28, -.05, 4.05), (.3, .2, .2), STEELD, 0)
    B((0, 0, 8.8), (.4, .36, .36), STEELD, .05)
    for s in (-1, 1):
        hook = soft([(0, 0, 8.8), (s * 1.1, 0, 8.8), (s * 1.1, 0, 8.25), (s * .85, 0, 8.05)], .3, 2)
        sweep(hook, .12, STEEL, 5)
    with at((.98, 0, 0)):
        B((0, 0, 8.02), (.3, .16, .34), CREAM, 0)
        span(-.62, .6, -.28, .28, 5.9, 7.9, "hhwhite:plastic", .12)
        span(-.55, .53, -.33, .33, 6.0, 7.2, "hhyellow:plastic", .1)
        cyl((0, 0, 5.75), .13, .5, CREAM, b=0, n=6)
        sweep(soft([(0, 0, 5.6), (0, 0, 3.0), (-.55, 0, 2.6), (-.8, 0, 3.8)], .5, 2), .085, "hhyellow:plastic", 4)


def warddoor():
    span(-5.2, 5.2, -.2, .9, 0, 11.2, TEALD, 0)
    outer = [(-6, 0), (6, 0)] + arcpts(1.6, 0, 90, 4, (4.4, 10.4)) + arcpts(1.6, 90, 180, 4, (-4.4, 10.4))
    inner = [(-5, 0), (5, 0)] + arcpts(.7, 0, 90, 4, (4.3, 10.3)) + arcpts(.7, 90, 180, 4, (-4.3, 10.3))
    frame_xz(outer, inner, 1.9, TEAL, 1, .2)
    for s in (-1, 1):
        x = s * 2.5
        B((x, -.3, 5.45), (4.88, .5, 10.9), TEAL, .06)
        B((x, -.56, 3.6), (4.8, .1, 2.0), ORANGE, .03)
        B((x, -.55, .7), (4.6, .08, 1.1), TEALD, .03)
        frame_xz(rr(2.1, 4.1, .4, 3, (s * 2.3, 7.8)), rr(1.55, 3.55, .25, 3, (s * 2.3, 7.8)), .18, TEALD, -.52, .05)
        xz(rr(1.6, 3.6, .25, 2, (s * 2.3, 7.8)), -.53, .06, LAMP, 0)
        sweep([(s * .55, -.98, 3.4), (s * .55, -.98, 6.0)], .22, STEEL, 8)
        for z in (3.7, 5.7):
            B((s * .55, -.75, z), (.2, .5, .2), STEEL, 0)
        span(*sorted((s * 4.85, s * 6.15)), -1.05, .95, 0, 1.5, STEEL, .1)
        for z in (2.2, 9.4):
            B((s * 4.93, -.6, z), (.2, .2, .9), STEEL, 0)


def floorsign():
    with at((0, 0, 0)):
        frame_xz(rr(8, 7.4, 1.0, 4, (0, 6.3)), rr(6.7, 6.1, .55, 4, (0, 6.3)), .9, TEAL, .45, .14)
        xz(rr(6.9, 6.3, .6, 3, (0, 6.3)), .3, .55, "hhwhite:hhgloss", 0)
        for back in (0, 180):                                  # a bed and an arrow, twice, on both sides
            with at((0, 0, 0), (0, 0, back)):
                for z, m in ((7.75, TEAL), (4.75, ORANGE)):
                    def flat(pts):
                        face([(x, -.33 if back == 0 else -.38, zz) for x, zz in pts], m)  # noqa: B023
                    flat([(-2.9, z - 1.0), (-2.6, z - 1.0), (-2.6, z + .95), (-2.9, z + .95)])
                    flat([(-2.6, z - .6), (-.1, z - .6), (-.1, z - 1.0), (.2, z - 1.0), (.2, z + .1), (-2.6, z + .1)])
                    flat(dots(.33, 10, (-2.15, z + .5)))
                    flat([(-1.7, z + .2), (.2, z + .2), (.2, z + .5), (-.1, z + .75), (-1.7, z + .75)])
                    flat([(.9, z - .15), (2.45, z - .15), (1.95, z - .65), (2.2, z - .9), (3.05, z), (2.2, z + .9), (1.95, z + .65), (2.45, z + .15), (.9, z + .15)])
        for s in (-1, 1):
            cyl((s * 2.2, 0, 1.6), .32, 2.4, STEEL, b=0, n=10)
            rbox((s * 2.2, 0, 0), (2.0, 1.7, .6), TEAL, .25, .15, seg=1, bseg=1)


LOBBY = {"RoundReception": reception, "TubeStation": tubestation, "WaitingSofa": sofa, "RoundPlanter": planter, "WheelBed": bed, "DripStand": drip, "WardDoor": warddoor, "FloorSign": floorsign}
