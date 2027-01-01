"""Cut stone: the boulder, the stand with its plate, the golden sloth, column, wall and flame bowl."""
from junglekit import *  # noqa: F403


def on_ball(r, a, e, h=0.):
    """A point of a ball, a round its axis, e up."""
    return Vector(((r + h) * cos(rad(e)) * sin(rad(a)), -(r + h) * cos(rad(e)) * cos(rad(a)), (r + h) * sin(rad(e))))


def ball_spiral(R, a, e, w, turn=0., h=.34, m=STL, flip=1):
    """The square spiral, bent around a ball."""
    k, q, band = w / 2 - w * .075, w * .29, w * .15
    path = [(-k, -k), (-k, k), (k, k), (k, -k), (-k + q, -k), (-k + q, k - q), (k - q, k - q), (k - q, -k + q)]
    L, Rr = [], []
    P = [Vector(p) for p in path]
    for i, p in enumerate(P):
        d0 = (p - P[i - 1]).normalized() if i else (P[1] - P[0]).normalized()
        d1 = (P[i + 1] - p).normalized() if i < len(P) - 1 else d0
        n0, n1 = Vector((-d0.y, d0.x)), Vector((-d1.y, d1.x))
        o = (n0 + n1) * (band / 2) if (n0 - n1).length > .1 else n0 * (band / 2)
        L.append(p + o), Rr.append(p - o)
    M = Matrix.Rotation(rad(a), 3, 'Z') @ Matrix.Rotation(rad(-e), 3, 'X')
    c, s = cos(rad(turn)), sin(rad(turn))

    def on(v, lift):
        x, z = (v.x * c - v.y * s) * flip, v.x * s + v.y * c
        d = math.hypot(x, z) / R
        f = sin(d) / max(d, 1e-6) * (R + lift) / R
        return M @ Vector((x * f, -(R + lift) * cos(d), z * f))
    up, walls = [], []
    for i in range(len(P) - 1):
        n = 2 if (P[i + 1] - P[i]).length > w * .55 else 1
        for j in range(n):
            a0, a1, b0, b1 = L[i].lerp(L[i + 1], j / n), L[i].lerp(L[i + 1], (j + 1) / n), Rr[i].lerp(Rr[i + 1], j / n), Rr[i].lerp(Rr[i + 1], (j + 1) / n)
            out = on((a0 + b1) / 2, 0)
            up.append(((on(a0, h), on(a1, h), on(b1, h), on(b0, h)), out))
            d = on((a0 + a1) / 2, 0) - on((b0 + b1) / 2, 0)
            walls += [((on(a0, h), on(a1, h), on(a1, -.1), on(a0, -.1)), d), ((on(b0, h), on(b1, h), on(b1, -.1), on(b0, -.1)), -d)]
    skin(up, m, 40)
    skin(walls, STB, 30)


def templeboulder():
    """Twelve studs across, its origin in the middle. Stones in rings, spirals on four sides, moss all around because it rolls."""
    R = 5.55
    ico((0, 0, 0), (R - .1,) * 3, STD, 2)
    rings = [(-90, -62, 4), (-62, -36, 7), (-36, -12, 9), (-12, 12, 10), (12, 36, 9), (36, 62, 7), (62, 90, 4)]
    with at((0, 0, 0), (18, 24, 0)):
        for k, (e0, e1, n) in enumerate(rings):
            for i in range(n):
                a0, a1 = 360 / n * (i + .5 * (k % 2)), 360 / n * (i + 1 + .5 * (k % 2))
                h, g = rnd.uniform(.16, .42), 1.9
                steps = 2 if abs(e0) < 40 or abs(e1) < 40 else 1
                g2 = g / max(.3, cos(rad((e0 + e1) / 2)))
                aa = [a0, (a0 + a1) / 2, a1]
                low, high = [], []
                for ring, lift, ga, ge in ((low, -.12, 0, 0), (high, h, g2, g)):
                    lo = [on_ball(R, a0 + ga, max(e0 + ge, -89.5), lift), on_ball(R, aa[1], max(e0 + ge, -89.5), lift), on_ball(R, a1 - ga, max(e0 + ge, -89.5), lift)]
                    hi = [on_ball(R, a1 - ga, min(e1 - ge, 89.5), lift), on_ball(R, aa[1], min(e1 - ge, 89.5), lift), on_ball(R, a0 + ga, min(e1 - ge, 89.5), lift)]
                    ring += lo + hi
                mid = sum(high, Vector()) / 6
                mid = mid.normalized() * (R + h + .1)
                out = mid.normalized()
                skin([((mid, high[j], high[(j + 1) % 6]), out) for j in range(6)] + [((low[j], low[(j + 1) % 6], high[(j + 1) % 6], high[j]), out + (high[j] - mid) * .3) for j in range(6) if j not in ((2, 5) if steps == 1 and n == 0 else ())], rnd.choice(CUT), 28)
    for a, e, t, f in ((4, 6, 0, 1), (94, -4, 90, 1), (184, 6, 0, -1), (-86, 2, 180, 1)):
        ball_spiral(R + .25, a, e, 4.9, t, .36, STL, f)
    for a, e, ra, re in ((-40, 52, 46, 17), (130, 46, 40, 15), (48, -38, 26, 15), (-130, -30, 30, 14), (46, 20, 13, 20), (-134, 24, 14, 16)):      # moss
        n = 10
        mid = on_ball(R, a, e, .72)
        ring = lambda k, lift, wob: [on_ball(R, a + ra * k * w * cos(2 * pi * i / n) / max(.4, cos(rad(e))) * .7, max(-88, min(88, e + re * k * w * sin(2 * pi * i / n))), lift) for i, w in enumerate(wob)]
        wob = [rnd.uniform(.9, 1.2) if i % 2 else rnd.uniform(.6, .85) for i in range(n)]
        r1, r2 = ring(.6, .68, [1] * n), ring(1, .2, wob)
        q = []
        for i in range(n):
            j = (i + 1) % n
            q += [((mid, r1[i], r1[j]), mid), ((r1[i], r2[i], r2[j], r1[j]), mid)]
        skin(q, rnd.choice((MO, MO, MOL)), 80)


def idolstand():
    """Built like an altar: feet, body with spirals, slabs, and a round socket for the plate."""
    box((0, 0, 2.3), (3.9, 3.9, 4.0), STB, 0, seg=1)
    for sx in SIDES:
        for sy in SIDES:
            block((sx * 1.95, sy * 1.95, .5), (1.2, 1.2, 1.0), CUT, .13, .05)
            block((sx * 1.78, sy * 1.78, 2.15), (.98, .98, 2.35), CUT, .12, .04, hide=('bottom', 'top'))
            block((sx * 1.86, sy * 1.86, 3.86), (1.32, 1.32, 1.2), CUT, .14, .05)
    for a in range(4):
        with at((0, 0, 0), (0, 0, 90 * a)):
            block((0, -2.0, .42), (2.75, .9, .84), CUT, .12, .04, hide=('bottom', 'back'))
            for s in SIDES:
                block((s * .62, -1.86, 3.9), (1.22, 1.2, .95), CUT, .1, .04, hide=('bottom', 'back'))
                meander(1.02, STL, .09, c=(s * .62, -1.95, 2.28), flip=s, rounds=6, wall=False)
            box((0, -1.96, 1.5), (2.5, .12, .18), STL, 0, seg=1)
            box((0, -1.96, 3.1), (2.5, .12, .18), STL, 0, seg=1)
    lathe([(1.98, 4.3), (1.98, 4.52), (1.8, 4.56), (1.76, 4.44)], [STD, STD, STD], n=18, angle=35)
    lathe([(0, 4.45), (1.8, 4.45)], DARKH, n=18)
    fringe((-2.5, -2.52, 4.46), (-.9, -2.52, 4.46), .9, 1.5, MO, 5, out=(0, -1, 0))
    fringe((2.52, -1.6, 4.46), (2.52, .9, 4.46), .9, 1.7, MO, 6, out=(1, 0, 0))
    fringe((1.2, 2.52, 4.46), (-1.5, 2.52, 4.46), .7, 1.2, MO, 5, out=(0, 1, 0))
    creeper([(-2.2, -2.3, 4.55), (-2.3, -2.58, 4.1), (-2.2, -2.6, 2.6), (-2.5, -2.62, 1.2), (-2.3, -2.75, .2)], 11, .5, .06)
    for a in (-60, 40, 200):
        rosette(tuple(dirv(a) * 2.6), 5, .75, .36, (LF, LFL))


def idolplate():
    """The plate that sinks when nothing lies on it. Its origin is the middle of its underside."""
    lathe([(1.66, 0), (1.7, .1), (1.7, .36), (1.6, .47)], ["jstRD:jslab", "jstR:jslab", "jstRL:jslab"], n=18, angle=35)
    lathe([(1.6, .47), (1.08, .47), (1.04, .41), (.98, .41), (.94, .5), (0, .5)], ["jstR:jslab", "jstRD:jslab", "jstRD:jslab", "jstRD:jslab", "jstRL:jslab"], n=18, angle=35)
    lathe([(0, 0), (1.66, 0)], "jstRD:jslab", n=12, inside=True)
    for i in range(8):
        a = i * 45 + 10
        p, q, s = dirv(a) * 1.1, dirv(a) * 1.62, dirv(a + 90) * .035
        skin([((p - s + Z * .485, q - s + Z * .485, q + s + Z * .485, p + s + Z * .485), Z)], DARKH)


def goldensloth():
    """Asleep on its own pedestal. Drawn ten times as big."""
    G, GL, GD, GM = "jgold:jgilt", "jgoldL:jgilt", "jgoldD:jgilt", "jgoldM:jgilt"
    with at((0, 0, 0), (0, 0, 0), .1):
        box((0, 0, 2.4), (23.4, 15.4, 4.8), STB, .5, seg=1)
        for z, h, w in ((.55, 1.1, .6), (5.1, 1.4, .7)):
            box((0, 0, z), (23.4 + w, 15.4 + w, h), ST if z < 1 else STC, .3, seg=1)
        for a, n, off, w in ((0, 5, -7.75, 4.1), (180, 5, -7.75, 4.1), (90, 3, -11.75, 4.1), (270, 3, -11.75, 4.1)):
            with at((0, 0, 0), (0, 0, a)):
                for i in range(n):
                    meander(2.9, STL, .3, c=((i - (n - 1) / 2) * w, off + .02, 2.75), rounds=6, wall=False, flip=1 if i % 2 else -1)
        B = S
        head_c, rot = (-5.6, -2.6, 11.6), (0, 14, -6)
        fwd = (0, -1, 0)
        body = B.join(B.ball((4.2, 1.2, 10.2), (7.4, 5.9, 5.6), (0, 8, 0)), B.ball((-.4, 1.0, 10.6), (5.6, 5.2, 5.0)), B.ball((7.3, -1.8, 9.0), (3.9, 4.0, 3.9)), k=1.4)
        arm1 = B.path([(.6, -2.2, 11.6), (1.6, -5.0, 8.6), (-2.2, -6.0, 7.3), (-5.2, -6.2, 7.2)], [2.7, 2.4, 2.1, 1.7], .8)            # the arm that lies in front
        arm2 = B.path([(-7.4, .8, 9.0), (-10.2, -2.8, 7.9), (-9.0, -5.6, 7.3), (-5.6, -5.7, 7.25)], [2.3, 1.8, 1.55, 1.4], .8)
        leg = B.path([(7.6, -2.8, 9.0), (6.0, -5.8, 7.5), (2.8, -6.5, 7.1)], [3.1, 2.1, 1.5], .9)
        head = B.ball(head_c, (5.3, 4.7, 4.6), rot)
        muzzle = B.ball((-5.4, -6.5, 10.6), (2.6, 1.7, 1.7), rot)
        brow = B.ball((-5.7, -5.6, 13.2), (3.7, 1.5, 1.2), rot)
        shape = B.join(B.join(body, arm1, arm2, leg, k=.12), B.join(head, muzzle, brow, k=1.1), k=.3)
        eyes = [B.ball((-5.6 + s * 2.75, -6.3, 12.0 - s * .55), (1.75, 1.2, 1.15), (0, s * 20 + 12, 0)) for s in SIDES]
        sockets = B.join(*eyes, k=.1)
        shape = B.cut(shape, sockets, k=.5)
        lids = [B.ball((-5.6 + s * 2.7, -5.85, 11.95 - s * .55), (1.25, .95, .85), (0, s * 20 + 12, 0)) for s in SIDES]
        shape = B.join(shape, *lids, k=.15)
        mask = lambda p: .62 - np.minimum(*(B.ball((-5.6 + s * 3.1, -6.0, 11.9 - s * .6), (2.5, 3.0, 1.5), (0, s * 24 + 12, 0))(p) for s in SIDES)) - .62
        S.sculpt(lambda p: np.maximum(shape(p), 5.75 - p[:, 2]), (-12.5, -8.6, 5.6), (12.3, 7.6, 17.4), G, 1750, 104,
                 tone=lambda m: GM if mask(np.array([m], np.float32))[0] > 0 and m[1] < -4.5 else GL if muzzle(np.array([m], np.float32))[0] < .25 else G, lines=(mask,))
        ico((-5.45, -8.25, 11.35), (1.05, .62, .72), "jnose:jsmooth", 1)
        for s in SIDES:                                       # closed eyes and a smile
            c = Vector((-5.6 + s * 2.7, -6.78, 11.75 - s * .5))
            sweep([c + Vector((-s * 1.1 * k, .22 * abs(k) + .0, -.42 + .38 * k * k - s * s * 0 + .12 * k)) for k in (-1, -.5, 0, .5, 1)], [.06, .15, .17, .15, .06], "jnose:jsmooth", 4)
        sweep([(-7.5, -7.15, 10.3), (-6.7, -7.85, 9.75), (-5.4, -8.2, 9.65), (-4.0, -7.9, 9.55), (-3.2, -7.2, 9.95)], [.05, .13, .15, .13, .05], "jnose:jsmooth", 4)
        for i in range(3):
            z = 8.5 - 1.05 * i                                # three long claws on the paw, side by side from above to below
            sweep([(-4.9, -6.9 - .3 * (i == 1), z), (-6.3, -8.15 - .2 * (i == 1), z + .1), (-7.6, -8.45, z - .2), (-8.7, -8.0, z - .75)], [.5, .5, .36, .08], GL, 5)
            z = 7.9 - .85 * i
            sweep([(2.9, -7.3, z), (1.6, -8.1, z), (.4, -8.0, z - .4)], [.45, .42, .08], GL, 5)
        for i in range(5):                                    # old lines cut into the back
            x, pts = 2.3 + 1.9 * i, []
            for e in (28, 42, 56, 70, 84, 98, 112):
                way = Vector((0, cos(rad(e)), -sin(rad(e))))
                p = S.touch(shape, tuple(Vector((x, 1.2, 10.0)) - way * 11), tuple(way))
                if p is not None:
                    pts.append(tuple(Vector(p) - way * .05))
            if len(pts) > 2:
                sweep(pts, [.05] + [.2] * (len(pts) - 2) + [.05], GM, 3, caps=False)
        for i in range(6):                                    # combed fur on the head and the back, as thin ridges
            a = -48 + i * 16
            pts = []
            for e in (52, 66, 80, 94, 108, 122):
                v = Matrix.Rotation(rad(14), 3, 'Y') @ Vector((5.3 * sin(rad(a)), -4.7 * cos(rad(e)), 4.6 * sin(rad(e)) * cos(rad(a)))).normalized()
                p = S.touch(shape, tuple(Vector(head_c) + v * 9), tuple(-v), 9)
                if p is not None:
                    pts.append(tuple(Vector(p) + v * .05))
            if len(pts) > 2:
                sweep(pts, [.06] + [.2] * (len(pts) - 2) + [.06], GM, 3, caps=False)
        for a, b in (((-11.9, -7.8, 5.8), (-7, -7.8, 5.8)), ((7.6, -7.9, 5.8), (11.6, -7.9, 5.8))):
            fringe(a, b, 1.6, 2.6, MO, 5, out=(0, -1, 0))
        fringe((11.95, -2, 5.8), (11.95, 6, 5.8), 1.6, 2.4, MO, 6, out=(1, 0, 0))
        for p in ((-10.6, -8.6, 0), (10.8, -8.6, 0)):
            rosette(p, 5, 3.2, 1.5, (LF, LFL))


def fluted(r0, r1, z0, z1, n, m, turn=0., c=(0, 0), rows=3):
    """The shaft of a column with hollow flutes."""
    out = []
    for k in range(rows + 1):
        t = k / rows
        r = r0 + (r1 - r0) * t
        ring = []
        for i in range(n):
            for j, d in ((-.5, 1), (-.28, 1), (.0, .86), (.28, 1)):
                a = turn + 360 / n * (i + j)
                ring.append((c[0] + r * d * sin(rad(a)), c[1] - r * d * cos(rad(a)), z0 + (z1 - z0) * t + (rnd.uniform(-.06, .06) if k in (0, rows) else 0)))
        out.append(ring)
    grid(out, m, 34, True)


def brokencolumn():
    with at((-.35, .3, 0)):
        block((0, 0, .75), (4.5, 4.5, 1.5), CUT, .2, .08, (0, 0, 4))
        with at((0, 0, 1.45), (1.5, 2.5, 0)):
            lathe([(1.95, 0), (2.02, .22), (1.95, .48), (1.66, .6), (1.62, .78)], STC, n=14, angle=50)
            lathe([(1.4, .6), (1.3, 8.0)], STD, n=9)
            for k, (z0, z1, o, t) in enumerate(((.7, 3.5, 0, 0), (3.5, 6.0, .1, 7), (6.0, 8.05, -.05, -4))):
                fluted(1.6 - .05 * k, 1.55 - .05 * k, z0, z1 - .04, 8, (ST, STC, STB)[k], t, (o, 0), 2)
            lathe([(1.36, 7.95), (1.74, 8.1), (1.74, 8.4), (1.5, 8.5), (1.95, 8.95)], STC, n=14, angle=45)
            for x, y, w, d, h in ((-1.4, -1.1, 1.75, 2.0, 1.25), (.35, -1.15, 1.7, 1.9, 1.3), (1.75, -.9, 1.15, 2.2, 1.2), (-1.3, 1.0, 1.9, 2.1, 1.2), (.75, 1.1, 2.1, 1.9, 1.0)):    # what is left of the capital
                block((x, y, 8.9 + h / 2), (w, d, h), CUT, .16, .09)
            fringe((-2.3, -2.1, 10.15), (.2, -2.1, 10.15), 1.2, 1.7, MO, 6, out=(0, -1, 0))
            fringe((2.35, -1.2, 10.1), (2.35, .8, 10.1), 1.0, 1.9, MO, 5, out=(1, 0, 0))
            pad((-.6, .8, 10.1), 1.3, 1.0, .3, MO, n=9)
        fringe((-2.2, -2.28, 1.5), (-.3, -2.28, 1.5), .5, 1.1, MO, 5, out=(0, -1, 0))
        fringe((2.28, 1.9, 1.5), (2.28, -.4, 1.5), .5, 1.0, MO, 5, out=(1, 0, 0))
    root([(.9, -1.0, 10.0), (1.5, -1.75, 8.2), (1.0, -1.75, 6.2), (1.7, -1.7, 3.6), (2.3, -2.1, 1.4), (2.5, -2.6, .1)], .2, .34, BK, 5, 2)
    root([(1.6, -1.7, 5.6), (.6, -1.75, 3.8), (-.3, -1.95, 2.0), (-.6, -2.5, 1.5), (-.9, -2.9, .1)], .2, .22, BKD, 4, 2)
    strands((-2.0, -1.75, 9.9), (1.2, -1.75, 9.9), 4, 1.4, MOD, .1)
    pebble((-2.1, -2.5, 0), (1.7, 1.3, 1.1), STC, 5, 10)
    pebble((2.5, 2.4, 0), (1.4, 1.5, 1.0), STB, 8, 9, False)
    for a, l in ((-95, 1.9), (150, 1.6), (62, 1.5)):
        rosette(tuple(dirv(a) * 2.3 + Vector((-.2, .2, 0))), 6, l, l * .42, (LF, LFD, LFL))


def templewall():
    """A piece of wall whose panel still shows the old carving, on both sides."""
    box((-1.1, .1, 3.3), (11.6, 1.5, 5.6), STB, 0, seg=1)
    box((0, .1, .7), (14.6, 2.2, 1.1), STD, 0, seg=1)
    for xs, z0, z1, d in (((-7.5, -4.6, -1.6, 1.5, 4.4, 7.6), 0, 1.35, 2.7),):
        for a, b in zip(xs, xs[1:]):
            block(((a + b) / 2, .1, (z0 + z1) / 2), (b - a - .04, d, z1 - z0), CUT, .15, .07)
    for a, b, z0, z1 in ((-7.2, -5.3, 1.35, 3.6), (-7.1, -5.35, 3.6, 5.9), (3.3, 5.0, 1.35, 3.3), (3.2, 4.9, 3.3, 5.9), (5.0, 7.3, 1.35, 3.0), (5.0, 6.8, 3.0, 4.6)):
        block(((a + b) / 2, .1, (z0 + z1) / 2), (b - a - .04, 2.3, z1 - z0), CUT, .15, .07, hide=())
    for a, b in ((-7.2, -5.1), (-5.1, -2.9), (-2.9, -.8), (-.8, 1.4), (1.4, 3.4), (3.4, 5.0)):
        block(((a + b) / 2, .1, 6.45), (b - a - .04, 2.4, 1.1), CUT, .14, .06)
    for x, w, h, t in ((-6.2, 1.9, 1.0, 3), (-3.4, 2.3, 1.9, -4), (.6, 2.2, 1.55, 5)):
        block((x, .1, 7.0 + h / 2), (w, 2.0, h), CUT, .28, .12, (0, 0, t))
    for s, turn in ((1, 0), (-1, 180)):
        with at((-1.0, .1, 0), (0, 0, turn)):
            for x in (-2.1, 2.1):
                meander(3.3, STL, .18, c=(x, -.75, 3.65), flip=1 if x < 0 else -1, rounds=7, wall=s > 0)
    for a, b, z, y in ((-7.1, -4.9, 7.0, -1.1), (-2.2, 1.0, 7.0, -1.1), (5.1, 6.8, 4.6, -1.05)):
        fringe((a, y, z), (b, y, z), .9, 1.5, MO, None, out=(0, -1, 0))
    for a, b, z in ((3.2, -.4, 7.0), (-4, -6.9, 7.0)):
        fringe((a, 1.3, z), (b, 1.3, z), .9, 1.4, MO, None, out=(0, 1, 0))
    pad((-3.4, .1, 8.85), .95, .8, .25, MO, n=8)
    root([(-4.6, .1, 7.3), (-4.5, -1.3, 6.9), (-4.2, -1.2, 4.6), (-3.5, -1.3, 2.4), (-3.2, -1.7, .9), (-2.6, -2.1, 0)], .24, .3, BK, 5, 2)
    root([(-4.4, -1.35, 5.6), (-5.3, -1.35, 3.6), (-5.9, -1.7, 1.5), (-6.4, -2.0, 0)], .2, .24, BKD, 4, 2)
    root([(-4.0, -1.3, 4.2), (-2.4, -1.15, 2.6), (-1.3, -1.7, 1.2), (-.6, -2.0, 0)], .17, .22, BKL, 4, 2)
    creeper([(2.2, -1.2, 7.1), (2.4, -1.25, 5.4), (2.2, -1.1, 3.6), (2.6, -1.45, 1.4)], 9, .7, .07)
    for x, y, l in ((-6.3, -1.5, 1.2), (3.6, -1.5, 1.2), (-1, 1.5, 1.1), (6.3, 1.5, 1.0)):
        rosette((x, y, 0), 5, l, l * .44, (LF, LFD, LFL))
    pebble((6.0, -1.75, 0), (1.6, 1.0, .9), STC, 4, 9, False)


def flamebowl():
    block((0, 0, .55), (3.4, 3.4, 1.1), CUT, .18, .05)
    lathe([(1.5, 1.0), (1.36, 1.3), (1.2, 2.8), (1.16, 4.5), (1.42, 4.65), (1.5, 4.95), (1.4, 5.25), (1.08, 5.35), (1.1, 5.6), (1.75, 6.05), (2.18, 6.5)], [STC, ST, STB, STC, STC, STC, STC, STB, ST, ST], n=10, angle=30)
    lathe([(2.18, 6.5), (2.26, 7.7), (2.18, 7.85), (1.85, 7.85), (1.74, 7.2)], [ST, STC, STC, STD], n=18, angle=35)
    lathe([(0, 7.3), (1.8, 7.2)], "jcof:jrusty", n=10, angle=60)
    for i in range(9):
        a = i * 40 + 10
        with at(tuple(dirv(a) * 2.19 + Z * 7.1), (-3.5, 0, a)):
            meander(.9, STL, .07, rounds=5, wall=False, c=(0, 0, 0), flip=1 if i % 2 else -1)
    for i in range(6):                                        # coals, some still glow. The flames are an effect of the game
        a = i * 60
        bulb(tuple(dirv(a) * (.85 if i % 2 else .45) + Z * 7.35), .33, "g_fire" if i % 2 else DARKH)
    creeper([tuple(dirv(a) * r + Z * z) for a, r, z in ((-120, 2.1, .05), (-60, 1.95, 1.1), (0, 1.4, 2.0), (60, 1.34, 3.0), (120, 1.3, 3.8), (170, 1.5, 4.6))], 9, .55, .12, out=(.3, -1, 0), m=BK, k=4, fine=2)
    fringe((-1.72, -1.72, 1.1), (.1, -1.72, 1.1), .5, .7, MO, 4, out=(0, -1, 0))
    fringe((1.72, -.6, 1.1), (1.72, 1.2, 1.1), .5, .7, MO, 4, out=(1, 0, 0))
    rosette((-1.4, -.9, 0), 6, 1.25, .55, (LF, LFD))
    rosette((1.5, .9, 0), 5, 1.0, .45, (LF, LFL))


MODELS = {"TempleBoulder": templeboulder, "IdolStand": idolstand, "IdolPlate": idolplate, "GoldenSloth": goldensloth, "BrokenColumn": brokencolumn, "TempleWall": templewall, "FlameBowl": flamebowl}
