"""The big top: walls of striped canvas with two ways through, a roof that rises over four masts, lamps on ropes."""
from fairkit import *  # noqa: F403

EAVE, TOP = 16.6, 52.0
W, D, CORNER = 43.4, 33.7, 4.0


def outline():
    """Points of the wall, anticlockwise from above, with a break at every edge of the two ways."""
    def run(a, b, n):
        return [a + (b - a) * i / n for i in range(n)]
    xs = run(-W + CORNER, -13, 4) + run(-13, -8, 1) + run(-8, 8, 3) + run(8, 13, 1) + run(13, W - CORNER, 4)
    ys = run(-D + CORNER, D - CORNER, 9)
    arc = lambda cx, cy, a0: [(cx + CORNER * cos(rad(a0 + 30 * i)), cy + CORNER * sin(rad(a0 + 30 * i))) for i in range(3)]
    return ([(x, -D) for x in xs] + arc(W - CORNER, -D + CORNER, -90) + [(W, y) for y in ys] + arc(W - CORNER, D - CORNER, 0)
            + [(-x, D) for x in xs] + arc(-W + CORNER, D - CORNER, 90) + [(-W, -y) for y in ys] + arc(-W + CORNER, -D + CORNER, 180))


PTS = [Vector((x, y, 0)) for x, y in outline()]
N = len(PTS)
ANG = [math.atan2(p.y, p.x) for p in PTS]
RAD = [math.hypot(p.x, p.y) for p in PTS]
PROFILE = [(0, EAVE), (.16, 19.6), (.34, 24.2), (.54, 30.8), (.74, 39.0), (.9, 46.5), (1, TOP)]
CROWN = 2.2


def out(i):
    """Outward direction of the wall at point i."""
    t = (PTS[(i + 1) % N] - PTS[i - 1]).normalized()
    return Vector((t.y, -t.x, 0))


def rise(t):
    for (a, za), (b, zb) in zip(PROFILE, PROFILE[1:]):
        if t <= b:
            return za + (zb - za) * (t - a) / (b - a)
    return TOP


def roofpoint(i, t, sag=0.):
    """A point of the roof on the line from wall point i (i may be a half) to the crown."""
    a, b = int(math.floor(i)) % N, int(math.ceil(i)) % N
    p = PTS[a].lerp(PTS[b], i - math.floor(i))
    o = out(a).lerp(out(b), i - math.floor(i)).normalized()
    p = p + o * 1.25
    d = Vector((p.x, p.y, 0))
    crown = d.normalized() * CROWN
    q = d.lerp(crown, t)
    q.z = rise(t) - sag * sin(pi * min(1, t * 1.02))
    return q


def roof_z(x, y):
    """Height of the roof above a spot."""
    a, rho = math.atan2(y, x), math.hypot(x, y)
    best = min(range(N), key=lambda i: abs((ANG[i] - a + pi) % (2 * pi) - pi))
    r = RAD[best] + 1.25
    return rise(max(0, min(1, (r - rho) / (r - CROWN))))


def opening(i):
    """Whether wall segment i lies in one of the two ways."""
    mid = (PTS[i] + PTS[(i + 1) % N]) / 2
    return abs(mid.x) < 7.9 and abs(mid.y) > D - 1


def stripe(i):
    return RED if i % 2 == 0 else CREAM


def walls():
    for i in range(N):
        a, b = PTS[i], PTS[(i + 1) % N]
        o, oa, ob = out(i).lerp(out((i + 1) % N), .5).normalized(), out(i), out((i + 1) % N)
        mid = (a + b) / 2
        m = stripe(i)
        low = 14.0 if opening(i) else 0.
        belly = 0. if opening(i) else .45
        worn = REDD if m == RED else CREAMD
        for z0, z1, mat, push in ([(low, EAVE, m, belly)] if opening(i) else [(0, 3.6, REDD, .1), (4.1, 6.4 + (i * 7 % 5) * .35, worn, belly), (6.4 + (i * 7 % 5) * .35, EAVE, m, belly)]):
            bulge = lambda z: push if 0 < z < EAVE and z != 4.1 and z != 3.6 else push * .3
            rows = [[a + oa * .25 + Vector((0, 0, z)), mid + o * (.25 + bulge(z)) + Vector((0, 0, z)), b + ob * .25 + Vector((0, 0, z))] for z in (z0, z1)]
            grid(rows, mat, 50)
        # the inside of the canvas
        rows = [[a - oa * .45 + Vector((0, 0, z)), mid - o * (.45 - belly * .4) + Vector((0, 0, z)), b - ob * .45 + Vector((0, 0, z))][::-1] for z in (low, EAVE + .4)]
        grid(rows, m, 50)
        if opening(i):
            face([b - ob * .45 + Vector((0, 0, low)), a - oa * .45 + Vector((0, 0, low)), a + oa * .25 + Vector((0, 0, low)), b + ob * .25 + Vector((0, 0, low))], GOLD)
        else:
            rope(a + oa * .5 + Vector((0, 0, 3.85)), b + ob * .5 + Vector((0, 0, 3.85)), .3, GOLD)
            if abs(abs(a.x) - 8) > .1:
                rope(a + oa * .28, a + oa * .28 + Vector((0, 0, EAVE)), .14, GOLD if i % 4 == 0 else REDD)
            if i % 2 == 0:
                way = o
                with at(mid + o * .5 + Vector((0, 0, 1.9)), (0, 0, math.degrees(math.atan2(way.y, way.x)) + 90)):
                    star((0, 0, 0), 1.35, GOLD, "-y", .2)
        # eave: gold cord, hanging tongues and lamps
        e, f = a + oa * 1.25 + Vector((0, 0, EAVE)), b + ob * 1.25 + Vector((0, 0, EAVE))
        rope(e, f, .4, GOLD)
        scallop(e, f, 2.3 if not opening(i) else 1.9, RED if i % 2 else CREAM)
        rope(e + Vector((0, 0, -.55)), f + Vector((0, 0, -.55)), .12, GOLD)
        k = max(1, round((f - e).length / 2.9))
        for j in range(k):
            bulb(e.lerp(f, (j + .5) / k) + out(i) * .55 + Vector((0, 0, .05)), .55)


def roof():
    ts = [t for t, _ in PROFILE]
    for i in range(N):
        cols = (i, i + .5, i + 1)
        rows = [[roofpoint(c, t, .55 if c == i + .5 else 0) for c in cols] for t in ts]
        grid(rows, stripe(i), 40)
        inner = [[roofpoint(c, t, .55 if c == i + .5 else 0) - Vector((0, 0, .45)) for c in cols][::-1] for t in ts]
        grid(inner, stripe(i), 40)
        if i % 2 == 0:
            for t0, t1 in zip(ts, ts[1:]):
                rope(roofpoint(i, t0) + Vector((0, 0, .18)), roofpoint(i, t1) + Vector((0, 0, .18)), .22, GOLD if i % 4 == 0 else CREAMD)
    # the cap on top
    lathe([(CROWN + 1.6, TOP - 2.2), (CROWN + .3, TOP + .6), (1.2, TOP + 1.6), (0, TOP + 1.8)], GOLD, n=14)
    lathe([(CROWN + 1.6, TOP - 2.2), (CROWN - .4, TOP - .8)], GOLD, n=14, inside=True)
    pennant(0, 0, TOP + 1.2, 8.3, 8.5, RED, -12, r=.35)


def peak(x, y, apex):
    """A smaller peak that a mast pushes up."""
    n = 14
    rings = []
    base = [roof_z(x + 10.5 * cos(2 * pi * i / n), y + 10.5 * sin(2 * pi * i / n)) - .35 for i in range(n + 1)]
    for r, f in ((10.5, 0), (6.4, .3), (3.0, .66), (.5, 1)):
        ring = []
        for i in range(n + 1):
            px, py = x + r * cos(2 * pi * i / n), y + r * sin(2 * pi * i / n)
            z = base[i] + (apex - base[i]) * f
            ring.append(Vector((px, py, z if f == 0 else max(z, roof_z(px, py) + .4))))
        rings.append(ring)
    grid(rings, lambda i, j: RED if j % 2 else CREAM, 40)
    for i in range(0, n, 2):
        for a, b in zip(rings, rings[1:]):
            rope(a[i] + Vector((0, 0, .15)), b[i] + Vector((0, 0, .15)), .18, CREAMD)
    lathe([(1.3, apex - 1.1), (.8, apex + .2), (0, apex + .5)], GOLD, (x, y, 0), n=8)
    pennant(x, y, apex, 7.2, 6.4, RED, -12, r=.28)


def mast(x, y):
    top = roof_z(x, y) - .3
    lathe([(1.15, 0), (1.05, 1), (.95, top), (0, top)], WOOD, (x, y, 0), n=8, angle=30)
    for z in (.6, 9, 17.5, top - 1):
        lathe([(1.02, z - .4), (1.3, z - .3), (1.3, z + .3), (1.0, z + .4)], IRON if z != 17.5 else GOLD, (x, y, 0), n=8)
    # a lamp that looks into the middle
    a = math.degrees(math.atan2(-y, -x))
    with at((x, y, 15.4), (0, 0, a)):
        box((1.5, 0, 0), (1.4, 1.6, 1.4), IRON, 0)
        disc((2.25, 0, 0), .65, LAMP, "+x", .15, 8)


def curtain(s, u_):
    """Red curtain tied back beside a way. s is the side (-1, 1), u_ front or back."""
    y = u_ * (D + 1.0)
    shape = [(16.4, 8.1, 18.2), (11, 8.7, 16.4), (6.4, 11.4, 14.2), (5.4, 11.6, 14.0), (3, 9.8, 15.4), (0, 8.4, 16.8)]
    n = 7
    rows = []
    for z, x0, x1 in shape:
        rows.append([Vector((s * (x0 + (x1 - x0) * j / n), y + u_ * (.55 * (j % 2) - .1 + (.35 if z in (6.4, 5.4) else 0)), z)) for j in range(n + 1)])
    front = [r if s * u_ < 0 else r[::-1] for r in rows[::-1]]
    grid(front, lambda i, j: RED if j % 2 else REDD, 55)
    grid([[p - Vector((0, u_ * .25, 0)) for p in r][::-1] for r in front], REDD, 55)
    a, b = Vector((s * 11.2, y + u_ * .9, 5.9)), Vector((s * 14.4, y + u_ * .9, 5.9))
    bar(a, b, .7, GOLD, 1.0)
    cyl((s * 14.2, y + u_ * 1.0, 4.1), .45, 2.8, GOLD, b=.05, n=6, r2=.75)


def porch(u_):
    """The pointed hood over a way, with its star and lamps."""
    way = "-y" if u_ < 0 else "+y"
    y = u_ * (D + 1.5)
    top = [(-16.4, 15.2), (-9, 17.6), (-4, 20.8), (0, 24.6), (4, 20.8), (9, 17.6), (16.4, 15.2)]
    low = [(8, 16.0), (0, 16.6), (-8, 16.0)]
    flat(top + low, (0, y, 0), REDD, way, .5, GOLD)
    inner = [(-12.4, 16.6), (-6, 18.0), (0, 22.6), (6, 18.0), (12.4, 16.6), (0, 17.2)]
    flat(inner, (0, y + u_ * .5, 0), RED, way, .1, GOLD)
    for (x0, z0), (x1, z1) in zip(top, top[1:]):
        a, b = Vector((x0, y + u_ * .65, z0)), Vector((x1, y + u_ * .65, z1))
        rope(a, b, .55, GOLD)
        for j in range(3):
            bulb(a.lerp(b, (j + .5) / 3) + Vector((0, u_ * .2, .6)), .55)
    ico((0, y + u_ * .3, 25.4), .8, GOLD, 1)
    star((0, y + u_ * .55, 20.0), 2.2, GOLD, way, .3)
    # a golden arch of lamps over the way
    arch = [(8.6 * cos(pi - pi * i / 10), 14.5 + 3.0 * sin(pi * i / 10)) for i in range(11)]
    for (x0, z0), (x1, z1) in zip(arch, arch[1:]):
        rope((x0, y + u_ * .75, z0), (x1, y + u_ * .75, z1), .5, GOLD)
        bulb(((x0 + x1) / 2, y + u_ * 1.1, (z0 + z1) / 2), .46)
    for s in (-1, 1):
        rope((s * 8.6, y + u_ * .75, 0), (s * 8.6, y + u_ * .75, 14.5), .42, GOLD)
    # swags of red cloth along the top of the way, never below 14
    for i in range(4):
        a, b = -8.4 + i * 4.2, -4.2 + i * 4.2
        scallop((a, y + u_ * .1, 16.45), (b, y + u_ * .1, 16.45), 2.35, REDD if i % 2 else RED, depth=.7)
        bulb((a, y + u_ * .7, 16.2), .5)
    bulb((8.4, y + u_ * .7, 16.2), .5)
    rope((-8.4, y + u_ * .35, 16.45), (8.4, y + u_ * .35, 16.45), .4, GOLD)


def patch(i, t, w=1.0, h=.12, m="fpatch:canvas"):
    """A patch sewn on the roof, on the stripe after point i."""
    q = [roofpoint(i + .5 - w / 2, t, .55), roofpoint(i + .5 + w / 2, t, .55), roofpoint(i + .5 + w / 2, t + h, .55), roofpoint(i + .5 - w / 2, t + h, .55)]
    n = (q[1] - q[0]).cross(q[3] - q[0]).normalized()
    q = [p + n * .75 for p in q]
    face(q, m)
    for a, b in zip(q, q[1:] + q[:1]):
        for k in range(3):
            c = a.lerp(b, (k + .5) / 3)
            d = (b - a).normalized().cross(n) * .42
            e = (b - a).normalized() * .09
            face([c - d - e + n * .05, c - d + e + n * .05, c + d + e + n * .05, c + d - e + n * .05][::-1], "fwoodD:canvas")


def tent():
    walls()
    roof()
    for s in (-1, 1):
        for t in (-1, 1):
            peak(s * 21, t * 13, 45.5)
            mast(s * 21, t * 13)
    for u_ in (-1, 1):
        porch(u_)
        for s in (-1, 1):
            curtain(s, u_)
    for i, t, w, m in ((2, .2, 1.2, "fpatch:canvas"), (13, .36, 1.0, "ftan:canvas"), (21, .12, 1.3, "fpatch:canvas"), (33, .3, 1.1, "ftan:canvas"), (44, .18, 1.2, "fpatch:canvas"), (52, .4, 1.0, "fpatch:canvas")):
        patch(i, t, w, .11, m)
    for x, u_, m in ((-27, -1, "fpatch:canvas"), (31, -1, "ftan:canvas"), (24, 1, "fpatch:canvas")):
        y = u_ * (D + 1.0)
        way = "-y" if u_ < 0 else "+y"
        flat([(-2, -1.6), (2.2, -1.4), (1.8, 1.7), (-1.9, 1.5)], (x, y, 8.6), m, way, .12)
        for dx, dz in ((-2, -.4), (-2, .8), (2.1, -.4), (2, .8), (-.8, -1.55), (.8, -1.5), (-.8, 1.6), (.8, 1.65)):
            flat([(-.3, -.08), (.3, -.08), (.3, .08), (-.3, .08)], (x + dx, y + u_ * .14, 8.6 + dz), "fwoodD:canvas", way, .05)
    # guy ropes down to their pegs, never in a way
    for i in range(N):
        p, o = PTS[i], out(i)
        if i % 3 or abs(p.x) < 16 and abs(p.y) > D - 2:
            continue
        a, b = p + o * 1.3 + Vector((0, 0, EAVE - .3)), p + o * 1.75 + Vector((0, 0, .5))
        rope(a, b, .16, "ftan:canvas")
        bar(b + Vector((0, 0, -.5)), b - o * .5 + Vector((0, 0, .7)), .42, WOODD)
    # strings of lamps over the roof, from the top to the peaks and between them
    for s in (-1, 1):
        for t in (-1, 1):
            lights((0, 0, TOP + 5.6), (s * 21, t * 13, 49.8), 11, 2.6, .8)
        lights((s * 21, -13, 49.8), (s * 21, 13, 49.8), 8, 2.2, .8)
        lights((-21, s * 13, 49.8), (21, s * 13, 49.8), 13, 3.4, .8)
    # and inside, from mast to mast
    for s in (-1, 1):
        lights((s * 21, -13, 21), (s * 21, 13, 21), 8, 2.2, .45)
        lights((-21, s * 13, 21), (21, s * 13, 21), 13, 3.0, .45)


TENT = {"CircusTent": tent}
