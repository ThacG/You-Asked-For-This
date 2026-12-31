"""The big igloo and the parcel cabin, both hollow, and the little hut on runners for ice fishing."""
from snowkit import *  # noqa: F403

IGLOO = dict(cy=3.0, a=12.75, b=11.9, top=14.6, low=1.5, p=2.4, n=3.4)
INNER = dict(cy=3.0, a=12.1, b=11.0, top=13.3, low=4.0, p=2.7, n=3.8)


def shell(f, t, z, out=0.):
    """A point of a rounded dome: t is the angle in plan (-90 is the front), z the height."""
    k = max(0., (z - f["low"]) / (f["top"] - f["low"]))
    s = max(0., 1 - min(1., k) ** f["p"]) ** (1 / f["p"])
    c, n = cos(t), sin(t)
    x = math.copysign(abs(c) ** (2 / f["n"]), c) * (f["a"] + out) * s
    y = math.copysign(abs(n) ** (2 / f["n"]), n) * (f["b"] + out) * s
    return Vector((x, f["cy"] + y, z))


def in_door(p):
    return p.y < f_cy() - 7 and abs(p.x) < 3.4 and p.z < 8.6


def f_cy():
    return IGLOO["cy"]


def shells():
    """The closed core of the dome, the outside and the inside, open only where the door is."""
    for f, inward, m in ((IGLOO, False, "asnowS:snow"), (INNER, True, "asnowW2:snow")):
        k, rows = 40, [0, 2.9, 5.8, 8.6, 10.6, 12.0, 13.0, f["top"] - .35, f["top"]]
        if f is IGLOO:
            rows = [0, 2.9, 5.8, 8.6, 10.6, 12.2, 13.4, 14.2, f["top"]]
        bm = bmesh.new()
        def spot(i, z):
            p = shell(f, -pi / 2 + 2 * pi * (i + .5) / k, z)
            if abs(p.x) > .8:
                return beside(f, p, p.x)
            if p.y < f["cy"] - 6 and 5 < p.z < 8.7:
                p.z = 8.7
            return p
        grid = [[bm.verts.new(spot(i, z)) for i in range(k)] for z in rows]
        for r in range(len(rows) - 1):
            for i in range(k):
                j = (i + 1) % k
                q = [grid[r][i], grid[r][j], grid[r + 1][j], grid[r + 1][i]]
                mid = sum((v.co for v in q), Vector()) / 4
                if mid.y < f["cy"] - 6 and abs(mid.x) < 3.9 and mid.z < 8.6:
                    continue
                if inward:
                    q = q[::-1]
                if len({tuple(round(c, 4) for c in v.co) for v in q}) > 2:
                    bm.faces.new(q)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-3)
        emit(bm, m, 50)


def pillow(corners, back, m, soft=True):
    """One block of snow: corners is a function of (u, v) in 0..1 on the surface, back the same a little deeper."""
    bm = bmesh.new()
    k = 2 if soft else 1
    us = [i / k for i in range(k + 1)]
    ring = [(u, 0) for u in us] + [(u, 1) for u in us[::-1]]
    deep = [bm.verts.new(back(u, v)) for u, v in ring]
    if soft:
        mid = [bm.verts.new(corners(min(.97, max(.03, u)), .03 if v == 0 else .97, -.14)) for u, v in ring]
        face = [bm.verts.new(corners(min(.86, max(.14, u)), .17 if v == 0 else .83, .06)) for u, v in ring]
        loops = [deep, mid, face]
    else:
        face = [bm.verts.new(corners(min(.93, max(.07, u)), .09 if v == 0 else .91, 0)) for u, v in ring]
        loops = [deep, face]
    n = len(ring)
    for a, b in zip(loops, loops[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    last = loops[-1]
    for i in range(k):
        bm.faces.new((last[i], last[i + 1], last[2 * k - i], last[2 * k + 1 - i]))
    bm.normal_update()
    out = sum((v.co for v in last), Vector()) / n - sum((v.co for v in deep), Vector()) / n
    if sum((f.normal.dot(out) for f in bm.faces if all(v in last for v in f.verts)), 0.) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, 55)


def beside(f, p, side):
    """Keeps a corner of a block out of the doorway."""
    if p.y < f["cy"] - 6 and p.z < 8.7 and p.x * math.copysign(1, side) < 3.35:
        p.x = math.copysign(3.35, side)
    return p


def blocks(f, rows, long, outer, soft, mats):
    for r, (z0, z1) in enumerate(zip(rows, rows[1:])):
        zm = (z0 + z1) / 2
        girth = sum((shell(f, 2 * pi * (i + 1) / 40, zm) - shell(f, 2 * pi * i / 40, zm)).length for i in range(40))
        n = max(4, round(girth / long))
        for i in range(n):
            t0 = -pi / 2 + 2 * pi * (i + (.5 if r % 2 else 0)) / n
            t1 = t0 + 2 * pi / n
            mid = shell(f, (t0 + t1) / 2, zm)
            if mid.y < f["cy"] - 6 and z0 < 9.4:          # the doorway: blocks stop at the tunnel
                if abs(mid.x) < 3.6:
                    continue
            sign = 1 if outer else -1

            def at_(u, v, lift=0., t0=t0, t1=t1, z0=z0, z1=z1, sign=sign, side=mid.x):
                return beside(f, shell(f, t0 + (t1 - t0) * u, z0 + (z1 - z0) * v, sign * (.42 + lift)), side)

            def behind(u, v, t0=t0, t1=t1, z0=z0, z1=z1, sign=sign, side=mid.x):
                return beside(f, shell(f, t0 + (t1 - t0) * u, z0 + (z1 - z0) * v, -sign * .1), side)
            pillow(at_, behind, pick(mats), soft)


def arch(y, hw, spring, rise, i, n):
    """A point on the tunnel arch: i of n from the right foot over the top to the left foot."""
    t = pi * i / n
    c, s = cos(t), sin(t)
    return Vector((math.copysign(abs(c) ** .7, c) * hw, y, spring + rise * s ** .7))


def plate_in(pts, towards):
    """The inside of the tunnel: one warm face that looks into it."""
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new(p) for p in pts])
    f.normal_update()
    if f.normal.dot(towards - f.calc_center_median()) < 0:
        f.normal_flip()
    emit(bm, "asnowW:snow", 40, flat=True)


def tunnel():
    inner, outer = (3.15, 5.4, 3.3), (4.85, 5.9, 4.2)
    n = 9
    for k, (ya, yb) in enumerate(((-14.9, -12.4), (-12.4, -10.0), (-10.0, -7.4))):
        def arc(d, y, t):
            return arch(y, d[0], d[1], d[2], t, n)
        pieces = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (7, 8), (8, 9)]
        for a, b in pieces:
            def face(u, v, lift=0., a=a, b=b, ya=ya, yb=yb):
                p = arc(outer, ya + (yb - ya) * v, a + (b - a) * u)
                return p * 1. + Vector((math.copysign(lift, p.x), 0, lift))

            def back(u, v, a=a, b=b, ya=ya, yb=yb):
                return arc(inner, ya + (yb - ya) * v, a + (b - a) * u)
            pillow(face, back, pick([SNOW, SNOW, SNOWB]))
            plate_in([arc(inner, ya, a), arc(inner, ya, b), arc(inner, yb, b), arc(inner, yb, a)], Vector((0, (ya + yb) / 2, 3.5)))
        for s in (-1, 1):
            plate_in([Vector((s * 3.15, ya, 0)), Vector((s * 3.15, yb, 0)), Vector((s * 3.15, yb, 5.55)), Vector((s * 3.15, ya, 5.55))], Vector((0, (ya + yb) / 2, 3)))                                   # the feet of the arch
            for z0, z1 in ((0, 2.8), (2.8, 5.55)):
                def face(u, v, lift=0., s=s, z0=z0, z1=z1, ya=ya, yb=yb):
                    return Vector((s * (4.85 + lift), ya + (yb - ya) * (u if s > 0 else 1 - u), z0 + (z1 - z0) * v))

                def back(u, v, s=s, z0=z0, z1=z1, ya=ya, yb=yb):
                    return Vector((s * 3.15, ya + (yb - ya) * (u if s > 0 else 1 - u), z0 + (z1 - z0) * v))
                pillow(face, back, pick([SNOW, SNOWB]))
    pad(0, -11.3, 9.6, 5.4, 6.8, 1.1, 180, 4, sag=False)


def big_igloo():
    shells()
    blocks(IGLOO, [0, 2.4, 4.8, 7.1, 9.3, 11.3, 13.0, 14.3], 5.4, True, True, [SNOW, SNOW, SNOW, SNOWB])
    blocks(INNER, [0, 3.0, 6.0, 9.0, 11.4], 7.4, False, False, ["asnowW:snow", "asnowW:snow", "asnowW2:snow"])
    tunnel()
    ico((0, 3, 14.1), (4.8, 4.2, .9), SNOW, 2, .08, 1, angle=75)
    # inside: a hard floor, a fur to sit on, a shelf and lamps
    block(0, 3, .02, 24, 22, .04, "asnowB:snow")
    block(0, -8, .03, 6.4, 13, .06, "asnowB:snow")
    for x, y, w, d, turn in ((0, 6, 9, 6, 8), (-6.5, 1, 4, 6, -20)):
        ico((x, y, .1), (w / 2, d / 2, .18), "afur:fur", 2, .12, 2.0, (0, 0, turn), 60, seed=int(x + y))
    block(9.4, 4.5, 1.2, 3.2, 8, 2.4, SNOWB, .4)
    pad(9.4, 4.5, 2.4, 3.2, 8, .5, 90, 8, sag=False)
    ico((9.4, 4.0, 3.0), (1.45, 3.2, .45), "afurD:fur", 2, .14, 2.0, angle=60)
    log((8.7, 7.3, 3.2), (10.1, 7.9, 3.2), .65, "ablanket:cloth", "ablanket:cloth")
    for i, x in enumerate((-9.6, -8.0)):
        parcel(x, 9.0, 0, 1.6, 1.4, 1.2 + i * .3, turn=14 * i)
    block(0, 13.2, 5.3, 7.0, 2.0, .4, SNOWB)
    plate(arcpts(2.6, 0, 180, 10), .2, "g_warm", (0, 12.1, .3), (90, 0, 0), 0)          # the little fire niche that lights the door
    lantern(-1.0, 12.6, 5.5, 2.2)
    lantern(2.4, 13.0, 5.5, 1.1)
    for s in (-1, 1):
        block(s * 5.4, -6.9, 1.5, 1.6, 1.4, 3.0, SNOWB, .3)
        lantern(s * 5.4, -6.9, 3.0, 1.1)
    beam((0, 3, 13.6), (0, 3, 10.9), .14, IRON)
    lantern(0, 3, 9.6, .85)
    # the glow that falls out of the door, and the snow around
    for i, a in enumerate((-.5, .05, .6, 1.15, 1.75, 2.35, 2.9, 3.5)):
        t = a - .1
        p = shell(IGLOO, t, .1, .2)
        drift(max(-10.4, min(10.4, p.x)), min(13.0, p.y), 4.4, 3.8, 1.5 + .4 * (i % 2), 60, 30 + i)
    drift(-6.6, -10.4, 4.6, 5.0, 1.4, 90, 50)
    drift(7.0, -10.0, 5.2, 4.6, 1.6, 90, 51)
    for x, y in ((-5.8, -13.4), (6.2, -13.0)):
        capstone(x, y, .35, .8, .7, .55, SNOW, False)
    icicles((-3.0, -14.9, 8.3), (3.0, -14.9, 8.3), 7, 1.1, .17, 3)


# ---------------------------------------------------------------- the parcel cabin

LOGS = ["alog:beam", "awood:beam", "awood:beam", "awoodL:beam"]


def roof_side(s, eave=18.2, z0=15.9, z1=25.2, d=30.8):
    """One slope of the cabin roof with its boards, the thick snow on it and icicles at the eave."""
    long = math.hypot(eave, z1 - z0)
    a = math.degrees(math.atan2(z1 - z0, eave))
    cx, cz = s * eave / 2, (z0 + z1) / 2
    with at((cx, 0, cz), (0, s * a, 0)):
        box((0, 0, -.25), (long, d - .9, .7), WOODD, 0, seg=1)
    for y in (-d / 2 + .55, d / 2 - .55):                     # barge boards
        beam((s * eave, y, z0 - .35), (0, y, z1 - .35), .9, WOODD, 1.0)
    pad(cx, 0, cz + .1, long - .2, d - .1, 1.75, 320, 20 + int(s), (0, s * a, 0), lumps=14)
    icicles((s * (eave - .35), -d / 2, z0 - .4), (s * (eave - .35), d / 2, z0 - .4), 12, 2.0, .34, 9 + int(s))
    icicles((0, -d / 2 - .1, z1 - .6), (s * eave, -d / 2 - .1, z0 - .6), 6, 3.0, .42, 14 + int(s))


def parcel_cabin():
    H, R = 16.0, 1.04
    zs = [R * .92 + i * 1.98 for i in range(8)]
    for i, z in enumerate(zs):
        for s in (-1, 1):
            front_ = not 2 <= i < 6                              # both sides of the front are wide open over a counter
            log((s * 17.9, -15.9, z), (s * 17.9, 15.9, z), R, pick(LOGS), n=6)
            if front_:
                log((s * 7.0, -14.4, z + .5 if i < 7 else z), (s * 18.95, -14.4, z + .5 if i < 7 else z), R, pick(LOGS), n=7)
        log((-18.95, 15.0, z + .5 if i < 7 else z), (18.95, 15.0, z + .5 if i < 7 else z), R, pick(["awoodD:beam", "awoodD:beam", "awood:beam"]), cap=False, n=6)
    block(0, 15.0, 8, 35.6, .9, 16, WOODD)                    # nothing shines through between the logs
    block(0, 13.9, 8, 34.0, .2, 16, "awoodW:planks", 0)          # pale boards inside, so the room reads as warm
    for s in (-1, 1):
        block(s * 17.9, 0, 8, .9, 30, 16, WOODD)
        block(s * 12.4, -14.4, 2.0, 10.6, .9, 4.0, WOODD)
        block(s * 12.4, -14.4, 14.6, 10.6, .9, 2.8, WOODD)
        block(s * 12.4, -14.6, 4.2, 10.4, 2.0, .5, "awoodL:beam", .1)
        block(s * 16.7, -.2, 8, .2, 28.2, 16, "awoodW:planks", 0)
        # the timber frame of the open front
        block(s * 7.55, -14.7, 6.0, 1.3, 2.2, 12.0, "awoodL:beam", .2)
        beam((s * 7.0, -15.0, 8.4), (s * 3.6, -15.0, 12.4), .9, "awoodL:beam")
        block(s * 7.55, -14.8, .5, 2.0, 2.4, 1.0, CONC, .2)
    log((-18.95, -14.7, 13.2), (18.95, -14.7, 13.2), 1.2, "awoodL:beam")
    log((-18.95, -14.4, 15.4), (18.95, -14.4, 15.4), 1.0, pick(LOGS))
    # gables, boards behind and a truss of beams in front
    for y, front in ((-12.4, True), (14.9, False)):
        def top(x):
            return 25.0 - abs(x) / 19.0 * 9.0
        if not front:                                             # the front gable is an open truss
            plankfill(-18.0, 18.0, 16.0, 25.2, y, .5, 2.0, top)
        if front:
            beam((-13, y - .7, 17.6), (13, y - .7, 17.6), .9, "awoodL:beam")
            beam((0, y - .7, 17.6), (0, y - .7, 24.4), .9, "awoodL:beam")
            for s in (-1, 1):
                beam((s * 6.4, y - .7, 17.6), (0, y - .7, 21.6), .75, "awoodL:beam")
                beam((s * 18.2, y - .9, 15.8), (0, y - .9, 24.6), 1.1, "awood:beam")
    for s in (-1, 1):
        roof_side(s)
    log((0, -15.6, 24.7), (0, 15.6, 24.7), .7, WOODD)
    for y in (-13.5, -4.5, 4.5, 13.5):
        with at((0, y, 0)):
            ico((0, 0, 26.0), (2.2, 2.4, .8), SNOW, 2, .08, 1, angle=75, seed=int(y))
    # the stone chimney
    for i in range(7):
        z = 17.8 + i * 1.3
        for k, (dx, dy) in enumerate(((-.9, -.9), (.9, -.9), (.9, .9), (-.9, .9))):
            block(10.5 + dx * 1.3 + u(-.08, .08), 4.5 + dy * 1.3 + u(-.08, .08), z, 2.3, 2.3, 1.24, pick([ROCK, ROCKD, "astone:sett"]), 0, (0, 0, u(-5, 5)))
    block(10.5, 4.5, 26.6, 5.4, 5.4, .45, "astoneD:sett", .12)
    pad(10.5, 4.5, 26.6, 5.2, 5.2, .5, 70, 3, sag=False)
    for s in (-1, 1):                                        # a lit window in each side wall
        with at((s * 18.6, -3.0, 0), (0, 0, s * 90)):
            window(0, 6.4, 6.4, 6.0, "awoodL:beam", 0, sill=False)
            block(0, -.1, 5.6, 7.6, .9, .45, "awoodL:beam")
            pad(0, -.1, 5.8, 7.2, .9, .45, 30, 2, sag=False)
    for x, z, w, h in ((-13.6, 4.45, 3.0, 2.6), (-10.2, 4.45, 2.4, 1.9)):
        parcel(x, -13.7, z, w, 2.4, h, pick(["akraft:paper", "akraftD:paper"]), pick(["aribR:cloth", "aribG:cloth"]), u(-9, 9))
    for x, y, z, w, h in ((10.0, -13.6, 4.4, 2.8, 2.6), (13.6, -13.7, 4.4, 3.4, 3.0), (13.4, -13.7, 7.4, 2.4, 2.2)):          # parcels waiting on the counter
        parcel(x, y, z, w, 2.4, h, pick(["akraft:paper", "akraftD:paper"]), pick(["aribR:cloth", "aribG:cloth"]), u(-9, 9))
    cabin_inside()
    for i in range(15):                                      # a string of little lamps along the front beam
        x = -16.1 + i * 2.3
        lathe([(0, -.42), (.4, 0), (0, .42)], "g_warm", (x, -16.0, 11.95 - .25 * (i % 2)), n=4)
    for x_ in (-12.4, 12.4):                                   # a lamp in each hatch
        beam((x_, -13.8, 16.4), (x_, -13.8, 10.6), .14, IRON)
        lathe([(1.4, 0), (.5, .8), (0, 1.2)], IRON, (x_, -13.8, 9.4), n=8)
        ico((x_, -13.8, 9.3), (.85, .85, .7), "g_warm", 1)
    for w, z in ((24.0, 17.3), (15.0, 19.9), (7.0, 22.3)):          # pale boards at the back of the open gable
        block(0, 14.3, z, w, .2, 2.5, "awoodW:planks", 0)
    for i, (x, y, w, d, h) in enumerate(((-13, -14.6, 8, 2.6, 1.6), (13.5, -14.6, 8, 2.6, 1.5), (-16.5, -4, 3.6, 10, 1.5), (16.5, 5, 3.6, 11, 1.6), (-16.5, 11, 3.6, 8, 1.8), (-6, 14.6, 13, 2.6, 1.6), (9, 14.6, 12, 2.6, 1.5))):
        drift(x, y, w, d, h, 56, 60 + i)


def plankfill(x0, x1, z0, z1, y, d, step, top):
    n = max(1, round((x1 - x0) / step))
    for i in range(n):
        a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
        t = min(z1, top((a + b) / 2))
        if t > z0 + .1:
            block((a + b) / 2, y, (z0 + t) / 2, b - a - .06, d + u(-.08, .08), t - z0, pick([WOODD, WOOD, WOOD]))


def table(x, y, w, d, h=3.6):
    block(x, y, h, w, d, .5, WOODL, .1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            block(x + sx * (w / 2 - .5), y + sy * (d / 2 - .5), h / 2, .6, .6, h, WOODD)
    block(x, y, h * .35, w - .8, d - .6, .3, WOOD)


def cabin_inside():
    block(0, .2, .03, 34.6, 29.8, .06, "awoodD:planks")
    for i in range(9):
        block(-15.45 + i * 3.86, .2, .12, 3.7, 29.6, .12, pick([WOOD, "awoodL:planks", WOOD]))
    block(0, -15.3, .12, 13.6, 2.2, .12, "awoodL:planks")
    ribbons = ["aribR:cloth", "aribR:cloth", "aribG:cloth", "agold:shiny"]
    # the packing table in the middle of the back, shelves full of parcels above it
    table(0, 10.7, 13, 3.8, 3.6)                                # the packing bench faces the open front
    block(0, 8.8, 1.9, 9.0, 1.1, .45, "awoodW:planks", .1)
    for x in (-3.8, 3.8):
        block(x, 8.8, .9, .5, .9, 1.7, WOODD)
    parcel(-4.2, 10.7, 3.85, 3.2, 2.8, 2.4, turn=12, ribbon="aribG:cloth")
    parcel(.2, 10.5, 3.85, 2.6, 2.6, 2.0, turn=-20)
    log((2.6, 10.1, 4.4), (6.4, 9.9, 4.4), .55, "aribR:paper", "akraft:paper")
    for z in (7.0, 10.2):
        block(0, 13.0, z, 22, 1.7, .4, "awoodW:planks")
        for x in (-10.4, -3.6, 3.6, 10.4):
            block(x, 13.5, z - .8, .4, .8, 1.3, WOODD)
        x = -10.0
        while x < 9:
            w = u(1.9, 2.8)
            parcel(x + w / 2, 12.9, z + .2, w, 1.5, u(1.6, 2.5), pick(["akraft:paper", "akraftD:paper", "akraft:paper"]), pick(ribbons), u(-7, 7), rnd.random() < .25)
            x += w + u(1.1, 1.9)
    # a rack of wrapping paper on the right, parcels and sacks on the floor at the sides
    for i, (z, m) in enumerate(((1.0, "aribR:paper"), (2.5, "aribG:paper"), (4.0, "agold:paper"), (5.5, "akraft:paper"))):
        for dy in (-.0,):
            log((15.7, 2.0, z), (15.7, 11.0, z), .65, m, "aend:paper", cap=True)
    for y in (2.4, 10.6):
        block(15.7, y, 3.2, 1.8, .5, 6.4, WOODD)
    table(13.6, -4.5, 4.4, 7, 3.2)
    parcel(13.6, -6.2, 3.45, 2.2, 2.2, 1.7, ribbon="aribG:cloth")
    parcel(13.6, -2.8, 3.45, 2.6, 2.4, 1.3, turn=30)
    for x, y, w, h, t, r in ((-14.6, 2, 3.4, 3.0, 8, "aribR:cloth"), (-14.4, 9.0, 3.6, 3.4, -8, "aribR:cloth")):
        parcel(x, y, .15, w, w * .9, h, pick(["akraft:paper", "akraftD:paper"]), r, t)
    for y in (-13.8, -9.0, 6.0):                                # tie beams that carry the lamps
        log((-18.4, y, 16.4), (18.4, y, 16.4), .4, WOODD, n=5)
    for x, y, z in ((-4.2, -13.8, 10.0), (4.2, -13.8, 10.0), (0, -9.0, 19.0), (0, 6.0, 11.2), (-12.5, -9, 10.4), (12.5, -9, 10.4)):          # big warm lamps
        beam((x, y, 16.4), (x, y, z + 1.3), .16, IRON)
        lathe([(1.7, 0), (.6, 1.0), (.2, 1.4), (0, 1.4)], IRON, (x, y, z), n=8)
        ico((x, y, z - .15), (1.0, 1.0, .8), "g_warm", 1)
    for x in (-9, 0, 9):
        log((x, -14.6, 16.0), (x, 14.6, 16.0), .55, WOODD)


# ---------------------------------------------------------------- the hut on runners

def ice_hut():
    for s in (-1, 1):
        x = s * 3.3
        pts = [(x, 4.3, .35), (x, -2.8, .35), (x, -3.8, .5), (x, -4.25, 1.2), (x, -3.8, 1.75)]
        sweep(pts, [.34, .34, .33, .3, .2], "awoodL:beam", 6)
        for y in (-2.0, 2.4):
            block(x, y, .95, .6, .7, 1.1, WOODD)
    for y in (-2.0, 2.4):
        block(0, y, 1.3, 7.0, .7, .45, WOODD)
    block(0, .2, 1.7, 7.6, 7.2, .5, "awood:planks", .1)
    W, Y0, Y1, z0, z1, ridge = 3.4, -2.9, 3.5, 1.9, 6.9, 9.0
    block(0, (Y0 + Y1) / 2, (z0 + z1) / 2, W * 2 - .5, Y1 - Y0 - .5, z1 - z0, "aredD:paintwood")
    for i in range(7):                                        # boards all around
        x = -W + .49 + i * .97
        for y in (Y0, Y1):
            block(x, y, (z0 + z1) / 2 + .0, .9, .3, z1 - z0, pick(["ared:paintwood", "ared:paintwood", "aredD:paintwood"]), .06)
    n = 7
    for i in range(n):
        y = Y0 + (Y1 - Y0) * (i + .5) / n
        for x in (-W, W):
            block(x, y, (z0 + z1) / 2, .3, (Y1 - Y0) / n - .06, z1 - z0, pick(["ared:paintwood", "ared:paintwood", "aredD:paintwood"]), .06)
    for x in (-W - .02, W + .02):
        for y in (Y0 - .02, Y1 + .02):
            block(x, y, (z0 + z1) / 2, .55, .55, z1 - z0, WOODL, .1)
    for s in (-1, 1):                                         # gables to the sides
        plate([(Y0 - .3, z1), (Y1 + .3, z1), ((Y0 + Y1) / 2, ridge - .2)], .35, "aredD:paintwood", (s * W - .17, 0, 0), (90, 0, 90), 0)
        beam((s * (W + .25), Y0 - .3, z1), (s * (W + .25), Y1 + .3, z1), .4, WOODL)
    cy, half = (Y0 + Y1) / 2, (Y1 - Y0) / 2 + .9
    long, a = math.hypot(half, ridge - z1 + .1), math.degrees(math.atan2(ridge - z1 + .1, half))
    for s in (-1, 1):
        my, mz = cy + s * half / 2, (z1 - .1 + ridge) / 2
        with at((0, my, mz), (-s * a, 0, 0)):
            box((0, 0, 0), (W * 2 + 1.4, long, .35), WOODD, 0, seg=1)
        pad(0, my, mz + .1, W * 2 + 1.5, long - .1, .8, 220, 4 + int(s), (-s * a, 0, 0), lumps=5)
        icicles((-W - .6, cy + s * half, z1 - .25), (W + .6, cy + s * half, z1 - .25), 8, .9, .14, int(s) + 3)
    ico((0, cy, ridge + .55), (4.0, .9, .45), SNOW, 2, .08, 1, angle=75)
    # door, window on the left wall, lantern, stove pipe
    block(0, Y0 - .24, 4.2, 2.8, .25, 4.6, "awood:planks", .08)
    for x in (-1.55, 1.55):
        block(x, Y0 - .3, 4.25, .35, .4, 4.9, WOODL)
    block(0, Y0 - .3, 6.65, 3.45, .4, .35, WOODL)
    for z in (3.0, 5.4):
        block(-.5, Y0 - .42, z, 1.6, .14, .26, IRON)
    block(.95, Y0 - .45, 4.2, .25, .2, .6, IRON)
    with at((-W - .16, cy, 0), (0, 0, -90)):
        window(0, 3.5, 2.6, 2.5, WOODL, 0)
    with at((W + .16, cy, 0), (0, 0, 90)):
        window(0, 3.7, 1.8, 2.0, WOODL, 0)
    lantern(3.45, Y0 - .75, 4.4, .75)
    beam((3.45, Y0 - .1, 5.95), (3.45, Y0 - .8, 5.95), .16, IRON)
    lathe([(.55, 0), (.55, 2.6), (.75, 2.75), (.75, 3.2), (0, 3.2)], IRON, (-1.9, 1.3, 7.7), n=8)
    ico((-1.9, 1.3, 10.85), (.7, .7, .25), SNOW, 1, .1, 1, angle=70)
    drift(-2.8, 3.0, 3.0, 2.6, .7, 70, 71)
    drift(3.0, 3.2, 2.8, 2.4, .6, 60, 72)


MODELS = {"BigIgloo": big_igloo, "ParcelCabin": parcel_cabin, "IceHut": ice_hut}
