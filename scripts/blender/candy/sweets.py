"""The small things of Candyland. Studs, Z up, front -Y."""
from mathutils.bvhtree import BVHTree
from math import atan2
from candykit import *  # noqa: F403


def coilrope(y, R, turns, phase, n=42):
    """One rope of the drum: three liquorice strands twisted round each other on a ring of radius R in the XZ plane at y."""
    for k in range(3):
        rows = []
        for i in range(n):
            a = 2 * pi * i / n
            out = Vector((cos(a), 0, sin(a)))
            b = turns * a + k * 2 * pi / 3 + phase
            c = Vector((0, y, 13)) + out * (R + cos(b) * .6) + Vector((0, sin(b) * .6, 0))
            rows.append([c + out * cos(2 * pi * j / 6) * .68 + Vector((0, sin(2 * pi * j / 6) * .68, 0)) for j in range(6)])
        rows.append(rows[0])
        grid(rows, "cliqL:ceramic" if k == 0 else "cliq:ceramic", 75, closed=True)


def LiquoriceWheel():
    for i, y in enumerate((-1.85, 0, 1.85)):
        coilrope(y, 11.68, 14, i * 1.1)
    cyl((0, 0, 13), 10.7, 3.6, "cliq:ceramic", (90, 0, 0), 0, 32)          # the wound core behind the spokes
    red = "cwheel:ceramic"
    for side in (-1, 1):
        y = side * 2.55
        with at((0, y, 13), (90, 0, 0)):
            lathe([(8.3, -.3), (9.5, -.3), (9.5, .3), (8.3, .3), (8.3, -.3)], red, n=24)
            lathe([(9.7, -.2), (10.2, -.2), (10.2, .2), (9.7, .2), (9.7, -.2)], COPPER, n=24)
        for i in range(8):
            a = i * pi / 4 + pi / 8
            d = Vector((cos(a), 0, sin(a)))
            box(tuple(Vector((0, y + side * .15, 13)) + d * 6.1), (7.6, .65, 1.5), red, .14, (0, -a * 180 / pi, 0), seg=1)
            for q in (4.9, 8.9):
                ico(tuple(Vector((0, side * 3.1, 13)) + d * q), .36, GOLD, 1)
        cyl((0, side * 2.8, 13), 3.3, .7, red, (90, 0, 0), .2, 20)
        for i in range(8):
            a = i * pi / 4
            ico((cos(a) * 2.7, side * 3.2, 13 + sin(a) * 2.7), .3, GOLD, 1)
        cyl((0, side * 2.95, 13), 1.9, .7, GOLD, (90, 0, 0), .18, 16)          # the bearing and the end of the axle
        cyl((0, side * 3.2, 13), 1.15, .55, COPPER, (90, 0, 0), .2, 14)


def decal(spot, pts, m, lift=.05):
    """A flat shape laid on a surface given by spot(a, b) -> (point, outward normal), lifted a little."""
    got = [spot(a, b) for a, b in pts]
    q = [p + n * lift for p, n in got]
    n = sum((n for _, n in got), Vector())
    c = sum(q, Vector()) / len(q) + n.normalized() * .03
    for i in range(len(q)):
        tri = [c, q[i], q[(i + 1) % len(q)]]
        face(tri if (tri[1] - tri[0]).cross(tri[2] - tri[0]).dot(n) > 0 else tri[::-1], m)


def blob(a, b, ra, rb, k, turn=0., rough=0.):
    return [(a + ra * cos(2 * pi * i / k + turn) * (1 + rough * sin(i * 2.7 + turn * 5)), b + rb * sin(2 * pi * i / k + turn) * (1 + rough * cos(i * 1.9 + turn * 3))) for i in range(k)]


def JellyHill():
    cols = 70
    levels = [(0, 10.3), (.25, 10.95), (.8, 11.1), (1.7, 10.75), (3.0, 10.35), (4.5, 10.0), (5.9, 9.65), (7.2, 9.1), (8.5, 8.35), (9.4, 7.45), (10.1, 6.3), (10.45, 5.1), (10.2, 4.0), (10.05, 3.3), (10.6, 2.6), (10.95, 1.4), (11.0, .01)]

    def at_(th, z, r):
        f = 1 if .5 < z < 9 else .5
        wave = (abs(sin(th * 5)) ** .6 - .7) * .26 * f
        sag = 1 + .02 * sin(th * 3 + 1)
        return Vector((cos(th) * r * (1 + wave) * sag * .96, sin(th) * r * (1 + wave) * sag * .96, z + (wave * 3 if 8 < z < 10.5 else 0)))

    def radius(z):
        for (z0, r0), (z1, r1) in zip(levels[:10], levels[1:11]):
            if z <= z1:
                return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
        return levels[10][1]

    def spot(th, z):
        p = at_(th, z, radius(z))
        u, v = at_(th + .03, z, radius(z)) - p, at_(th, z + .25, radius(z + .25)) - p
        return p, u.cross(v).normalized()

    def shade(i, j):
        th = 2 * pi * (j + .5) / cols
        ridge = abs(sin(th * 5))
        z = levels[i][0]
        if i < 9:
            k = 1.0 + 7.4 * max(0, ridge - .2) * max(0, 1 - ((z - 3.6) / 7.5) ** 2) + (i > 0) * .8
        else:
            k = 2.5 + 4.0 * max(0, ridge - .25) - 2.0 * (i in (12, 13)) + 2.0 * (i >= 15)
        return "cjG%d:ceramic" % max(0, min(8, round(k if i else 0)))

    grid([[at_(2 * pi * j / cols, z, r) for j in range(cols)] for z, r in levels], shade, 75, closed=True)
    ridge = lambda k: pi / 10 + k * pi / 5
    for k in range(10):                                         # fruit set in the jelly, and bubbles
        th, z = ridge(k) + .03, 2.4 + 2.8 * ((k * .618) % 1)
        decal(spot, blob(th, z, .085, .85, 7, k, .3), "cjY2:ceramic" if k % 2 else "cjR6:ceramic")
        decal(spot, blob(th - .02, z, .035, .36, 5, k * 2, .2), "cjY6:ceramic" if k % 2 else "cjR8:ceramic", .12)
        for i in range(3):
            t, h = th + .14 * sin(k * 3.1 + i * 2.2), 1.4 + 6.4 * ((k * .414 + i * .33) % 1)
            decal(spot, blob(t, h, .018 + .006 * i, .18 + .06 * i, 6), "cjG8:ceramic", .13)
        decal(spot, [(th - .11, 4.6), (th - .075, 4.6), (th - .06, 7.4), (th - .085, 8.3), (th - .115, 7.2)], "cwhite:ceramic", .1)     # the wet shine on every ridge
        decal(spot, blob(th - .09, 3.7, .022, .24, 6), "cwhite:ceramic", .1)


def jellycube(hue):
    """A sagging cube of jelly: light inside, dark at the rim, fruit and bubbles in it, wet shine."""
    tone = lambda k: "cj%s%d:ceramic" % (hue, k)
    faces = {"front": ((1, 0, 0), (0, 0, 1), (0, -1, 0)), "back": ((-1, 0, 0), (0, 0, 1), (0, 1, 0)), "right": ((0, 1, 0), (0, 0, 1), (1, 0, 0)),
             "left": ((0, -1, 0), (0, 0, 1), (-1, 0, 0)), "top": ((1, 0, 0), (0, 1, 0), (0, 0, 1))}

    def point(name, u, v):
        a, b, n = (Vector(t) for t in faces[name])
        p = a * u + b * v + n
        r = .42
        core = Vector((max(-1 + r, min(1 - r, p.x)), max(-1 + r, min(1 - r, p.y)), max(-1, min(1 - r, p.z))))
        d = p - core
        if d.length > 1e-6:
            p = core + d.normalized() * r
        z = (p.z + 1) / 2
        k = .99 + .13 * (1 - z) ** 2.5 + .035 * sin(pi * z)
        dip = .42 * max(0, 1 - (p.x * p.x + p.y * p.y) * 1.3) * (z > .9)
        return Vector((p.x * 3.42 * k, p.y * 3.42 * k, z * 6.0 - dip - .12 * p.x * z * z))

    def spot(name):
        def f(u, v):
            p = point(name, u, v)
            n = (point(name, u + .02, v) - p).cross(point(name, u, v + .02) - p).normalized()
            return p, n if n.dot(p - Vector((0, 0, 3))) > 0 else -n
        return f

    cuts = (-1, -.94, -.86, -.74, -.59, -.42, -.25, -.08, .08, .25, .42, .59, .74, .86, .94, 1)
    for name in faces:
        a, b, n = (Vector(t) for t in faces[name])
        flip = a.cross(b).dot(n) < 0

        def shade(i, j, name=name):
            u, v = (cuts[j] + cuts[j + 1]) / 2, (cuts[i] + cuts[i + 1]) / 2
            edge = max(0, (u ** 6 + v ** 6) ** (1 / 6))
            glow = .72 - .42 * v if name != "top" else .66 - .2 * (u * u + v * v)        # the light gathers low down
            k = glow - .75 * edge ** 4 + .09 * noise.noise(Vector((u * 2.6, v * 2.6, len(name))))
            return tone(max(0, min(8, round(k * 9))))

        rows = [[point(name, u, v) for u in cuts] for v in cuts]
        if flip:
            grid([row[::-1] for row in rows], lambda i, j, s=shade: s(i, len(cuts) - 2 - j), 75)
        else:
            grid(rows, shade, 75)
    for k, name in enumerate(("front", "right", "back", "left", "top")):
        f = spot(name)
        for i, (cu, cv, size) in enumerate(((-.28, -.3, .23), (.34, .1, .18), (-.05, .36, .14))):
            cu, cv = cu * (1 if k % 2 else -1), cv + .06 * sin(k * 2 + i)
            if name == "top" and i == 2:
                continue
            decal(f, blob(cu, cv, size, size * .82, 7, k + i * 2, .25), tone(2 if i != 1 else 4), .04)          # a piece of fruit
            decal(f, blob(cu - .03, cv + .03, size * .45, size * .36, 5, k * 3 + i, .15), tone(5), .08)
        for i in range(5):                                          # bubbles with a bright rim
            cu, cv = .62 * sin(k * 2.9 + i * 2.1), .6 * sin(k * 1.3 + i * 4.3)
            size = .04 + .014 * (i % 3)
            decal(f, blob(cu, cv, size, size, 6), tone(7), .1)
            decal(f, blob(cu + size * .2, cv - size * .2, size * .5, size * .5, 5), tone(4), .14)
    for name in ("front", "right", "back", "left"):
        f = spot(name)
        decal(f, [(-.66, .2), (-.56, .2), (-.53, .5), (-.57, .66), (-.68, .7), (-.7, .46)], "cwhite:ceramic", .09)
        decal(f, blob(-.63, 0, .055, .07, 6), "cwhite:ceramic", .09)
    f = spot("top")
    decal(f, [(-.66, -.5), (-.55, -.62), (-.2, -.66), (.05, -.62), (-.2, -.55), (-.48, -.52), (-.57, -.36), (-.66, -.3)], "cwhite:ceramic", .09)
    decal(f, blob(.28, -.6, .07, .055, 6), "cwhite:ceramic", .09)
    decal(f, blob(.55, .5, .1, .06, 6, .8), "cwhite:ceramic", .09)


def JellyCube():
    jellycube("R")


def JellyCubeGreen():
    jellycube("G")


def JellyCubeYellow():
    jellycube("Y")


def JellyCubePurple():
    jellycube("P")


def LollipopTree():
    lathe(soft([(0, 0), (1.6, 0), (1.6, .55), (1.15, .95), (0, .95)], .2, 2), BISCUIT, n=12)
    cane([(0, 0, .6), (0, 0, 11.6)], 1.0, 10, twist=.5, step=.85)
    coil((0, 0, 15.45), .55, 3.95, .72, RED, 1.75, 0, 7, 15)
    coil((0, 0, 15.45), .55, 3.95, .72, ICING, 1.75, pi, 7, 15)
    ball((0, 0, 15.45), (.95, .8, .95), RED, n=8)
    cyl((0, 0, 15.45), 3.9, .5, "cpinkD:food", (90, 0, 0), 0, 20)


def CottonTree():
    lathe(soft([(0, 0), (2.6, 0), (2.5, .6), (1.7, 1.1), (0, 1.1)], .25, 2), BISCUIT, n=12)
    cane([(0, 0, .7), (.15, 0, 4.5), (0, 0, 8), (0, 0, 11.5)], 1.55, 10, twist=.42, step=.85)
    for x, y in ((3.0, -.4), (-2.8, .8), (.3, -2.6)):
        cane([(0, 0, 7.4), (x * .6, y * .6, 9.6), (x, y, 12.2)], .65, 8, twist=.5)
    golden = pi * (3 - 5 ** .5)
    a, b = "cpinkM:food", "cpink:food"
    lump((0, 0, 15.1), (5.0, 5.0, 3.6), a, 2, .1, 1.6)
    n = 24
    for i in range(n):
        z = 1 - 2 * (i + .5) / n
        q = (1 - z * z) ** .5
        x, y = cos(golden * i) * q, sin(golden * i) * q
        r = 2.05 + .3 * rnd.random()
        lump((x * 4.95, y * 4.95, 15.1 + z * (3.25 if z > 0 else 2.7)), (r, r, r * .9), b if z < -.45 or i % 7 == 3 else a, 2, .22, 1.9, i)


def IceCreamMountain():
    cols = 66
    prof = [(0, 1.0), (5, .9), (10, .78), (15, .64), (20, .5), (24, .39), (27.5, .28), (30, .16), (31.6, .02)]

    def f(z):
        for (z0, f0), (z1, f1) in zip(prof, prof[1:]):
            if z <= z1:
                return f0 + (f1 - f0) * (z - z0) / (z1 - z0)
        return .02

    def spot(th, z, grow=0.):
        q = f(z) * (1 + grow + .05 * sin(th * 5 + z * .4) + .07 * noise.noise(Vector((cos(th) * 3, sin(th) * 3, z * .22))))
        return (cos(th) * 20.4 * q, sin(th) * 10.1 * q, z)

    def layer(low, high, m, rows, grow=0., lip=False):
        out = []
        for i in range(rows + 1):
            row = []
            for j in range(cols):
                th = 2 * pi * j / cols
                z0, z1 = low(th), high(th)
                row.append(spot(th, z0 + (z1 - z0) * i / rows, grow))
            out.append(row)
        if lip:
            out.insert(0, [spot(2 * pi * j / cols, low(2 * pi * j / cols) + .9, -.07) for j in range(cols)])
        grid(out, m, 75, closed=True)
        if lip:                                                  # the round bead along the drips
            ring = [spot(2 * pi * j / cols, low(2 * pi * j / cols) + .25, grow - .012) for j in range(cols)]
            sweep(ring + [ring[0]], .55, m, 5, caps=False, angle=80)

    wave = lambda base, a, n, p: (lambda th: base + a * sin(th * n + p) + a * .4 * sin(th * (n + 2) + 1))
    drips = lambda base, deep, n, p: (lambda th: base - deep * (.5 + .5 * sin(th * n + p)) ** .6 - deep * .2 * (.5 + .5 * sin(th * 2 + p * 2)))
    # every layer runs up behind the next one, so that no slit can open between them
    layer(lambda th: 0, lambda th: 16.0, "cpink:food", 4)
    layer(drips(13.0, 3.6, 7, .3), lambda th: 23.0, "cchocM:food", 3, .06, True)
    layer(drips(21.2, 4.0, 8, 1.4), lambda th: 31.6, "cicing:food", 4, .12, True)
    swirl = []
    for i in range(61):                                          # the cream swirled on top like soft ice
        q = i / 60
        a = q * 3.3 * 2 * pi
        r = 4.3 * (1 - q) + .2
        swirl.append((cos(a) * r, sin(a) * r, 28.6 + q * 4.2))
    sweep(swirl, [1.55 - .95 * i / 60 for i in range(61)], "cicingD:food", 8, angle=80)
    ball((0, 0, 31.9), 1.8, "cred:ceramic", n=14)
    ball((-.55, -1.3, 32.5), .35, "cwhite:ceramic", n=6)
    sweep([(0, 0, 33.3), (.4, 0, 34.0), (1.4, 0, 34.3), (2.3, 0, 34.0)], .2, "cchocM:food", 5, angle=60)
    for i in range(40):
        th, z = i * 2.39996 + rnd.uniform(-.4, .4), rnd.uniform(21.8, 28.0)
        box(spot(th, z, .14), (1.5, .5, .5), BALLS[i % len(BALLS)], .14, (rnd.uniform(-30, 30), rnd.uniform(-50, 50), th * 180 / pi + 90), seg=1)
    for i in range(9):                                           # pink scoops round the foot
        th = i * 2 * pi / 9 + .35
        sc = 3.4 + rnd.random() * .9
        lump((cos(th) * (19.6 - sc), sin(th) * (9.6 - sc * .55), 4.4), (sc * 1.25, sc, sc * .9), "cpink:food", 2, .14, 1.6, i)
    for i in range(14):                                          # the soft cream the mountain stands in
        th = i * 2 * pi / 14 + .1 + rnd.uniform(-.1, .1)
        sc = 2.4 + rnd.random() * 1.4
        lump((cos(th) * (21.4 - sc), sin(th) * (10.2 - sc * .6), sc * .6), (sc * 1.3, sc * 1.05, sc * .75), "cicingD:food" if i % 3 == 0 else "cicing:food", 2, .24, 1.2, i)


def cookie(c, s, chips, seed, sub=3, bite=(), cracks=0, chip=.26):
    """A cookie boulder: lumpy dough, a bitten edge with pale crumb, cracks and raised chocolate chips."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    c = Vector(c)
    for v in bm.verts:
        d = v.co.normalized()
        k = 1 + .2 * noise.noise(d * 2.2 + Vector((seed, 0, 0))) + .22 * abs(noise.noise(d * 3.6 + Vector((0, seed, 0)))) - .05
        v.co = Vector((d.x * s[0] * k, d.y * s[1] * k, d.z * s[2] * k)) + c
        v.co.z = max(v.co.z, 0)
    if bite:
        cutters = []
        for p, r in bite:
            cut = bmesh.new()
            bmesh.ops.create_icosphere(cut, subdivisions=1, radius=r)
            bmesh.ops.translate(cut, verts=cut.verts, vec=Vector(p))
            cutters.append((cut, 1))
        bm = kit.carve(bm, cutters)
    bm.normal_update()
    tree = BVHTree.FromBMesh(bm)

    def skin(d):
        hit, n, _, _ = tree.ray_cast(c + d.normalized() * 20, -d.normalized())
        return (hit, n) if hit else (None, None)

    def eaten(p, f=1.12):
        return any((p - Vector(q)).length < r * f for q, r in bite)

    emit(bm, ["ccookie:food", "ccookieL:food"], 48)
    taken = []
    for i in range(200):                                        # chips spread by the golden angle
        z = .95 - 1.3 * ((i * .7548 + seed * .17) % 1)
        a = i * 2.39996 + seed
        d = Vector((cos(a) * (1 - z * z) ** .5, sin(a) * (1 - z * z) ** .5, z))
        p, n = skin(d)
        if p is None or p.z < .5 or eaten(p, 2.0) or any((p - q).length < s[0] * .62 for q, _ in taken):
            continue
        taken.append((p, n))
        if len(taken) >= chips:
            break
    for k, (p, n) in enumerate(taken):
        r = s[0] * chip * (1.0, .72, .9, .62)[k % 4]
        q = n.to_track_quat("Z", "Y").to_euler()
        with at(tuple(p - n * .1), tuple(a * 180 / pi for a in q)):
            with at((0, 0, 0), (0, 0, k * 47)):
                lathe([(r, -.3), (r * 1.05, r * .28), (r * .74, r * .66), (r * .28, r * .86), (0, r * 1.14)], "ccookieC:ceramic", n=7, angle=55)
    done = 0
    for i in range(300):                                        # cracks that wander over the crust
        if done >= cracks:
            break
        z = .85 - 1.1 * ((i * .5698 + seed * .31) % 1)
        a = i * 1.9 + seed * 2
        d = Vector((cos(a) * (1 - z * z) ** .5, sin(a) * (1 - z * z) ** .5, z))
        go = d.orthogonal().normalized()
        line = []
        for k in range(7):
            p, n = skin(d)
            if p is None or p.z < .25 or eaten(p) or any((p - q).length < s[0] * chip * 1.1 for q, _ in taken):
                break
            line.append((p, n))
            go = (go + d.cross(go) * (.9 if k % 2 else -.8)).normalized()
            d = (d + go * .17).normalized()
            go = (go - d * go.dot(d)).normalized()
        if len(line) < 5:
            continue
        done += 1
        edge = []
        for k, (p, n) in enumerate(line):
            side = (line[min(k + 1, len(line) - 1)][0] - line[max(k - 1, 0)][0]).cross(n).normalized()
            w = (.02, .11, .15, .13, .1, .06, .02)[k]
            edge.append((p + n * .07 - side * w, p + n * .07 + side * w, n))
        for (a0, b0, n), (a1, b1, _) in zip(edge, edge[1:]):
            q = [a0, b0, b1, a1]
            if (q[1] - q[0]).cross(q[2] - q[0]).dot(n) < 0:
                q = q[::-1]
            face(q, "ccookieD:food")


def CookieRock():
    cookie((-.6, .2, 3.0), (3.9, 3.7, 3.4), 11, 3, bite=(((2.3, -1.6, 5.8), 1.5), ((3.2, -.1, 5.0), 1.35), ((1.0, -2.3, 6.2), 1.05)), cracks=9)
    cookie((2.9, -2.6, 1.0), (2.05, 1.75, 1.45), 4, 8, sub=2, cracks=2, chip=.25)
    for x, y, s in ((-4.4, -3.3, .5), (4.5, .9, .5), (-2.8, -4.1, .3), (.3, -4.3, .35), (4.6, -3.9, .28), (3.9, 2.3, .3)):
        lump((x, y, s * .6), s, "ccookie:food", 1, .3, 2, int(x * 7) % 9)


def CaneFence():
    for x in (-4.3, 0, 4.3):
        lathe([(0, 0), (.74, 0), (.72, .3), (.5, .45), (0, .45)], BISCUIT, (x, 0, 0), n=8)
        cane([(x, 0, .3), (x, 0, 3.8)], .62, 6, twist=.6, step=.7, w=1, cap=False)
        lathe([(0, 3.65), (.62, 3.75), (.75, 4.25), (.55, 4.75), (0, 5.0)], "cred:food", (x, 0, 0), n=8, angle=80)
    for z in (1.5, 3.0):
        cane([(-5, 0, z), (5, 0, z)], .34, 5 if False else 6, twist=.6, step=1.25, w=1)


def CaneLamp():
    px = -.55
    lathe(soft([(0, 0), (1.4, 0), (1.4, .4), (1.0, .55), (.95, .95), (0, .95)], .15, 2), GOLD, (px, 0, 0), n=14)
    hook = curve([(px, 0, 9.6), (px + .15, 0, 11.6), (px + .95, 0, 12.55), (px + 1.9, 0, 12.4), (px + 2.2, 0, 11.3)], 4)
    cane([(px, 0, .7), (px, 0, 9.6)] + hook[1:], .65, 8, twist=.5, step=.6)
    x = px + 2.2
    lathe([(0, 11.45), (.3, 11.35), (.4, 11.0), (.9, 10.75), (1.32, 10.35), (1.32, 10.1), (1.0, 10.05), (0, 10.05)], GOLD, (x, 0, 0), n=12)
    cyl((x, 0, 9.1), 1.08, 1.95, GLOW, b=.05, n=8)
    for i in range(4):
        a = i * pi / 2 + pi / 4
        box((x + cos(a) * 1.13, sin(a) * 1.13, 9.1), (.22, .22, 2.0), GOLD, .04, seg=1)
    lathe([(0, 7.55), (.25, 7.6), (.35, 7.85), (1.25, 8.0), (1.3, 8.3), (0, 8.3)], GOLD, (x, 0, 0), n=12)
    ico((x, 0, 7.4), .25, GOLD, 1)
    ico((x, 0, 11.55), .3, GOLD, 1)


def ChocolateFountain():
    lathe(soft([(0, 0), (6.35, 0), (6.5, .5), (6.0, 1.0), (6.3, 2.5), (6.4, 3.0), (5.6, 3.0), (5.5, 2.3), (0, 2.3)], .2, 2), [BISCUIT] * 40, n=20)
    lathe([(5.95, 2.95), (6.55, 2.75), (6.6, 3.1), (6.2, 3.35), (5.7, 3.2), (5.5, 2.9)], ICING, n=20)
    lathe([(0, 2.55), (5.55, 2.45)], CHOC, n=20)
    for i in range(10):
        a = i * 2 * pi / 10 - .2
        p = (cos(a) * 6.3, sin(a) * 6.3, 1.4)
        if i % 2:
            gumdrop((p[0], p[1], .7), .78, "cred:food" if i % 4 == 1 else "cyellow:food", 1.3)
        else:
            pebble((cos(a) * 6.3, sin(a) * 6.3, 2.55), (.32, .32, .7), ICING, 1)
    lathe([(0, 2.3), (1.9, 2.4), (1.25, 3.4), (1.0, 5.6), (1.6, 6.0)], CHOC, n=14)
    for z, r, n in ((6.0, 4.5, 9), (9.2, 3.4, 7), (12.0, 2.3, 5)):
        lathe([(.8, z - .2), (r * .75, z), (r, z + .65), (r * .96, z + .95), (r * .72, z + .85), (.6, z + 1.0)], CHOC, n=14)
        torus((0, 0, z + .72), r * .95, .34, CHOC, n=12, k=3)
        for i in range(n - 1):
            a = i * 2 * pi / (n - 1) + z
            d = 1.2 + rnd.random() * 1.1
            x, y = cos(a) * r * .97, sin(a) * r * .97
            sweep([(x, y, z + .75), (x * 1.04, y * 1.04, z + .2), (x * 1.03, y * 1.03, z + .5 - d)], [.7, .4, .46], CHOC, 4, caps=False)
            pebble((x * 1.03, y * 1.03, z + .5 - d), (.52, .52, .55), CHOC, 1)
        lathe([(0, z + .8), (r * .5, z + .9)], CHOC, n=12)
    for z0, z1 in ((6.8, 9.2), (10.0, 12.0)):
        lathe([(.95, z0), (.6, (z0 + z1) / 2), (.9, z1)], CHOC, n=10)
    lathe([(.7, 12.8), (1.25, 13.1), (1.05, 13.55), (.5, 13.9), (0, 14.0)], CHOC, n=14, angle=75)


def SweetJar():
    edge = "cglint:ceramic"
    lathe([(0, 0), (2.6, 0), (2.95, .45), (2.98, 4.9), (2.7, 5.7), (2.15, 6.05), (2.15, 6.4)], "glass", n=16, angle=60)
    lathe([(0, .28), (2.55, .28)], edge, n=12)
    torus((0, 0, .32), 2.72, .2, edge, n=12, k=3)
    torus((0, 0, 6.15), 2.2, .17, edge, n=12, k=3)
    lathe([(2.15, 6.35), (2.6, 6.45), (2.6, 6.8), (1.6, 7.05), (.45, 7.15), (.4, 7.3)], "glass", n=14, angle=50)
    torus((0, 0, 6.45), 2.55, .14, edge, n=12, k=3)
    ball((0, 0, 7.5), .55, edge, n=8)
    pal = (("corange:ceramic", ICING), ("cred:ceramic", "cpink:ceramic"), ("cyellow:ceramic", "corange:ceramic"), ("cpink:ceramic", ICING), ("cred:ceramic", "corange:ceramic"))
    k = 0
    for z, rr, n in ((1.0, 1.5, 3), (2.35, 1.5, 3), (3.6, 1.3, 3)):
        for i in range(n):
            a = i * 2 * pi / n + z
            m, m2 = pal[k % 5]
            wrapped((cos(a) * rr, sin(a) * rr, z), 1.0, m, m2, (rnd.uniform(-15, 15), rnd.uniform(-20, 20), a * 180 / pi + 90), seg=6)
            k += 1
        wrapped((0, 0, z - .1), .95, *pal[(k + 2) % 5], (0, 8, z * 70), seg=6)
    wrapped((.3, -.4, 4.55), .9, "corange:ceramic", ICING, (10, -10, 30), seg=6)


def DoughnutArch():
    path = [(-8, 0, z) for z in (0.0, 1.6, 3.2, 4.8)]
    n = 18
    path += [(-8 * cos(pi * i / n), 0, 7 + 8 * sin(pi * i / n)) for i in range(n + 1)]
    path += [(8, 0, z) for z in (4.8, 3.2, 1.6, 0.0)]
    pts = [Vector(p) for p in path]

    def frame(i):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        out = Vector((-t.z, 0, t.x))
        half = 2.0 + max(0, (pts[i].z - 7) / 8)
        return out, half

    def spot(i, a, grow=0.):
        out, half = frame(i)
        c, s = cos(a), sin(a)
        pw = lambda v: (1 if v >= 0 else -1) * abs(v) ** .75
        return pts[i] + out * pw(c) * (half + grow) + Vector((0, pw(s) * (2.85 + grow), 0))
    k = 16
    grid([[spot(i, -2 * pi * j / k) for j in range(k)] for i in range(len(pts))], "cbiscuit:food", 75, closed=True)
    for i in (0, len(pts) - 1):
        ring = [spot(i, 2 * pi * j / k) for j in range(k)]
        face(ring[::-1] if i else ring, "cbiscuit:food")
    first, last = 2, len(pts) - 3
    cols = 14

    def reach(i, side):
        """How far round towards the hole the icing runs here."""
        return 1.55 + .42 * sin(i * 1.9 + side * 2) + .22 * sin(i * .83 + side)
    rows = []
    for i in range(first, last + 1):
        a0, a1 = -reach(i, 0), reach(i, 1)
        if i in (first, last):
            a0, a1 = a0 * .5, a1 * .5
        row = [spot(i, a0, -.05)]
        row += [spot(i, a0 + (a1 - a0) * j / cols, .28) for j in range(cols + 1)]
        row.append(spot(i, a1, -.05))
        rows.append(row)
    grid([r[::-1] for r in rows], "cpink:ceramic", 75)
    for q in range(84):
        i = rnd.randrange(first + 1, last - 1)
        a = rnd.uniform(-1.25, 1.25)
        u = rnd.random()
        p = spot(i, a, .32).lerp(spot(i + 1, a, .32), u)
        n_ = (p - pts[i].lerp(pts[i + 1], u)).normalized()
        e = n_.to_track_quat("Z", "Y").to_euler()
        with at(tuple(p), tuple(v * 180 / pi for v in e)):
            box((0, 0, 0), (.95, .3, .26), ("cwhite:ceramic", "cyellow:ceramic", "cblue:ceramic", "cgreen:ceramic", "cred:ceramic", "cicing:ceramic")[q % 6], 0, (0, 0, rnd.uniform(0, 180)))


def WaferStack():
    z = 0.0
    for h, m in ((.62, "cwafer:food"), (.5, "cicingD:food"), (.55, "cwafer:food"), (.62, "cchocM:food"), (.45, "cbiscuitL:food"), (.75, "cpink:food"), (.45, "cwafer:food"), (.5, "cchoc:food"), (.45, "cwafer:food")):
        wafer = m.startswith(("cwafer", "cbiscuit"))
        w, d = (6.85, 4.85) if wafer else (6.55, 4.6)
        with at((rnd.uniform(-.08, .08), rnd.uniform(-.08, .08), z), (0, 0, rnd.uniform(-1, 1))):
            box((0, 0, h / 2), (w, d, h + .02), m, .14 if wafer else .22, seg=1)
        z += h
    top = z
    for s in (-1, 1):                     # the pressed grid on the top wafer
        for k in range(-6, 7):
            c = k * 1.05
            lo, hi = max(-3.3, -2.3 - s * c if s > 0 else s * -2.3 + c), 0
            xs = [x for x in (-3.3 + i * .05 for i in range(133)) if abs(s * (x - c)) <= 2.3]
            if len(xs) < 12:
                continue
            a, b = xs[0], xs[-1]
            p, q = Vector((a, s * (a - c), top)), Vector((b, s * (b - c), top))
            box(tuple((p + q) / 2), ((q - p).length, .24, .2), "cbiscuitL:food", 0, (0, 0, 45 * s))
    for x, y in ((-3.2, -2.6), (3.3, -2.3), (2.5, -2.7), (-2.0, -2.7)):
        ico((x, y, .14), .18, "cbiscuit:food", 1)


def GumballMachine():
    red = "cwheel:ceramic"
    lathe(soft([(0, 0), (2.25, 0), (2.3, .5), (1.85, .75), (1.45, 3.0), (1.6, 3.3), (2.0, 3.55), (2.05, 4.0), (1.6, 4.25), (0, 4.25)], .18, 2), red, n=16)
    torus((0, 0, 3.55), 1.85, .16, GOLD, n=14, k=4)
    flat(arched(1.3, 1.25, 6), (0, -1.93, .75), "cliq:ceramic", "-y", .12, GOLD)
    box((0, -1.75, 2.5), (1.35, .55, 1.15), GOLD, .15, seg=1)
    cyl((0, -2.1, 2.5), .34, .35, GOLD, (90, 0, 0), .08, 8)
    box((0, -2.3, 2.5), (.95, .22, .24), GOLD, .08, seg=1)
    k = 0
    for z, rr, n, s in ((4.65, 1.25, 7, .6), (5.45, 1.72, 9, .6), (6.4, 1.55, 8, .6), (7.1, .85, 4, .58)):
        for i in range(n):
            a = i * 2 * pi / n + z * 2
            ball((cos(a) * rr, sin(a) * rr, z + rnd.uniform(-.1, .1)), s, BALLS[(k * 5 + k // 3) % len(BALLS)], n=6) if i % 9 != 8 else None
            k += 1
    ball((0, 0, 5.6), 1.35, "corange:ceramic", n=8)
    ball((0, 0, 6.5), 2.45, "glass", n=14)
    lathe([(0, 8.45), (1.55, 8.55), (1.75, 8.8), (1.5, 9.05), (1.0, 9.35), (.3, 9.5), (.22, 9.7)], red, n=16)
    torus((0, 0, 8.75), 1.7, .14, GOLD, n=14, k=4)
    ball((0, 0, 9.72), .32, GOLD, n=8)


def MarshmallowBench():
    def roll(y, z, r, half):
        cane([(-half, y, z), (half, y, z)], r, 8, "cpink:food", "cicing:food", twist=.62, step=1.5, w=2)
        for s in (-1, 1):
            coil((s * (half + .05), y, z), 0, 0, 0, "", 0) if False else None
            with at((s * (half + .05), y, z), (0, 0, 90 * s)):
                coil((0, 0, 0), .12, r * .68, .13, "cicing:food", 1.5, 0, 3, 8)
    roll(-.45, 1.75, .97, 3.4)
    roll(1.05, 3.04, .95, 3.65)
    for x in (-3.9, 3.9):
        box((x, -.35, .65), (.85, 1.0, 1.35), BISCUIT, 0)
        box((x, 1.2, 1.25), (.75, .7, 2.5), BISCUIT, 0)
        cyl((x, -.45, 1.9), .72, 1.5, "cpink:food", (90, 0, 0), 0, 10)
        coil((x, -1.2, 1.9), .08, .52, .12, "cicing:food", 1.6, 0, 3, 8)
    box((0, .3, .95), (7.6, 1.7, .5), BISCUIT, 0)


def crystal(base, top, r, turn, m):
    base, top = Vector(base), Vector(top)
    axis = top - base
    q = axis.to_track_quat("Z", "Y").to_matrix()
    ring = lambda t, k: [base + axis * t + q @ Vector((cos(turn + i * pi / 3) * k, sin(turn + i * pi / 3) * k, 0)) for i in range(6)]
    lo, hi = ring(0, r * .85), ring(1 - min(.35, r * 1.25 / axis.length), r)
    shades = (m, "cblueL:ceramic", m, "cblueD:ceramic", m, "cblue:ceramic")
    for i in range(6):
        j = (i + 1) % 6
        face([lo[i], lo[j], hi[j], hi[i]], shades[i])
        face([hi[i], hi[j], top], shades[(i + 3) % 6])


def SugarCrystal():
    for base, top, r, m in (((0, .2, .3), (.1, .3, 9.0), 1.15, "cblue:ceramic"), ((-1.3, -.2, .3), (-2.5, -.5, 6.7), .9, "cblueD:ceramic"),
                            ((1.3, .1, .3), (2.6, .2, 6.2), .9, "cblue:ceramic"), ((-.4, -1.2, .2), (-.9, -2.3, 4.2), .75, "cblueL:ceramic"),
                            ((.8, -1.1, .2), (1.5, -2.2, 3.4), .65, "cblue:ceramic"), ((.5, 1.1, .2), (1.1, 2.2, 5.0), .75, "cblueD:ceramic"),
                            ((-1.6, .9, .2), (-2.6, 1.6, 3.6), .6, "cblue:ceramic")):
        crystal(base, top, r * 1.25, base[0] * 3, m)
    for i in range(9):
        a = i * 2 * pi / 9
        s = .55 + rnd.random() * .3
        x, y = cos(a) * 2.35, sin(a) * 2.35
        crystal((x, y, .02), (x * 1.08, y * 1.08, s * 1.9), s * .75, a, "cblueL:ceramic" if i % 2 else "cblue:ceramic")
    lump((0, 0, .5), (2.6, 2.4, .65), "cblueL:food", 2, .25, 2)


def cupcake(x, y, z, i):
    liner = ("cpink:food", "cbiscuit:food", "cred:food", "cyellow:food")[i % 4]
    cream = ("cicing:food", "cicingD:food", "cpinkL:food", "cicing:food", "cpink:food")[i % 5]
    lathe([(0, 0), (.46, 0), (.66, .66), (0, .66)], liner, (x, y, z), n=7, angle=30)
    lathe([(.72, .58), (.8, .8), (.52, .98), (.55, 1.1), (.28, 1.35), (0, 1.5)], cream, (x, y, z), n=7, angle=50)
    ico((x, y, z + 1.55), .22, DROPS[(i * 3) % 4], 1)


def CupcakeStand():
    gold = GOLD
    lathe(soft([(0, 0), (2.3, 0), (2.2, .35), (.8, .7), (.4, 1.2), (0, 1.2)], .15, 2), gold, n=14)
    cyl((0, 0, 5.2), .28, 9.4, gold, b=.04, n=8)
    i = 0
    for z, a, b, n, turn in ((1.45, 5.35, 3.85, 7, 0), (4.6, 3.95, 3.0, 6, .5), (7.6, 2.55, 2.05, 4, .3)):
        with at((0, 0, 0), (0, 0, 0), (a, b, 1)):
            lathe([(.05, z - .25), (.9, z - .05), (1.0, z), (1.0, z + .22), (.93, z + .24), (.05, z + .2)], gold, n=14)
        for k in range(n):
            t = k * 2 * pi / n + turn - pi / 2
            cupcake(cos(t) * (a - .85), sin(t) * (b - .8), z + .18, i)
            i += 1
        torus((0, 0, z + .5), .38, .18, gold, n=8, k=4)
    torus((0, 0, 10.2), .66, .18, gold, (90, 0, 0), 12, 4)


def WaferBridge():
    """A humped bridge of wafer and biscuit stone with three open arches under it."""
    top = lambda y: .5 + 1.45 * cos(pi * y / 18)
    piers = (-9.0, -3.3, 3.3, 9.0)

    def low(y):
        for a, b in zip(piers, piers[1:]):
            a, b = a + (.0 if a == -9 else .55), b - (.0 if b == 9 else .55)
            a, b = (a + .9 if a == -9 else a), (b - .9 if b == 9 else b)
            if a < y < b:
                q = (y - (a + b) / 2) / ((b - a) / 2)
                return max(.02, (top(y) - .5) * (1 - q * q) ** .5)
        return 0.0

    ys = sorted({round(-9 + 18 * i / 60, 3) for i in range(61)} | {-8.1, -3.85, -2.75, 2.75, 3.85, 8.1})
    X = 4.3
    for a, b in zip(ys, ys[1:]):
        za, zb, la, lb = top(a), top(b), low(a), low(b)
        face([(-X, a, za), (X, a, za), (X, b, zb), (-X, b, zb)], "cwafer:food")           # the deck
        face([(-X, a, la), (-X, b, lb), (X, b, lb), (X, a, la)], "cchoc:food")            # the vault
        face([(X, a, la), (X, b, lb), (X, b, zb), (X, a, za)], "cginger:food")
        face([(-X, b, lb), (-X, a, la), (-X, a, za), (-X, b, zb)], "cginger:food")
    for y, s in ((-9, -1), (9, 1)):
        q = [(-X, y, 0), (X, y, 0), (X, y, top(y)), (-X, y, top(y))]
        face(q if s < 0 else q[::-1], "cbiscuit:food")

    def lean(y):
        return atan2(top(y + .1) - top(y - .1), .2) * 180 / pi

    for s in (-1, 1):
        for a, b in zip(piers, piers[1:]):                        # the stones of each arch
            a2, b2 = a + (.9 if a == -9 else .55), b - (.9 if b == 9 else .55)
            mid, half = (a2 + b2) / 2, (b2 - a2) / 2
            h = top(mid) - .5
            for i in range(9):
                t = pi * (i + .5) / 9
                y, z = mid - cos(t) * (half + .1), max(.18, sin(t) * h + .06)
                tilt = atan2(cos(t) * h, sin(t) * half) * 180 / pi
                box((s * (X + .12), y, z), (.3, half * pi / 9 * .92, .48), "cbiscuitL:food" if i % 2 else "cbiscuit:food", .09, (tilt, 0, 0), seg=1)
        for y in (-8.55, -3.3, 3.3, 8.55):                        # pier stones in courses
            z = .0
            k = 0
            while z + .4 < top(y) - .45:
                box((s * (X + .14), y, z + .24), (.34, .9 if k % 2 else 1.05, .44), "cbiscuit:food" if k % 2 else "cbiscuitL:food", .1, seg=1)
                z, k = z + .48, k + 1
        n = 14
        for i in range(n):                                       # the kerb: biscuits along the hump, chocolate under it
            y = -9 + 18 * (i + .5) / n
            box((s * 4.35, y, top(y) - .02), (.95, 18 / n * .95, .5), "cbiscuit:food" if i % 2 else "cbiscuitL:food", .14, (lean(y), 0, 0), seg=1)
            box((s * (X + .1), y, top(y) - .42), (.18, 18 / n * 1.04, .2), "cchoc:food", 0, (lean(y), 0, 0))
        posts = (-8.5, -5.1, -1.7, 1.7, 5.1, 8.5)
        for y in posts:
            cane([(s * 4.35, y, top(y)), (s * 4.35, y, top(y) + 2.6)], .42, 8, twist=.85, step=.65)
            lathe([(0, 2.45), (.55, 2.55), (.53, 3.0), (.3, 3.3), (0, 3.4)], "cred:food", (s * 4.35, y, top(y)), n=10, angle=80)
        for h in (1.25, 2.15):
            cane([(s * 4.35, y, top(y) + h) for y in posts], .22, 5, twist=.85, step=.85)
    for k in range(-8, 9):                                       # the pressed lattice of the wafer, over the hump
        for s in (-1, 1):
            c = k * 2.1
            line = [(x, c + s * x, top(c + s * x) + .03) for x in (-3.8 + 7.6 * i / 6 for i in range(7)) if -8.95 < c + s * x < 8.95]
            for p, q in zip(line, line[1:]):
                p, q = Vector(p), Vector(q)
                side = Vector((-(q - p).y, (q - p).x, 0)).normalized() * .11
                quad = [p - side, q - side, q + side, p + side]
                if (quad[1] - quad[0]).cross(quad[2] - quad[0]).z < 0:
                    quad = quad[::-1]
                face(quad, "cbiscuitL:food")


THINGS = {f.__name__: f for f in (LiquoriceWheel, WaferBridge, JellyHill, JellyCube, JellyCubeGreen, JellyCubeYellow, JellyCubePurple, LollipopTree, CottonTree, IceCreamMountain, CookieRock, CaneFence, CaneLamp,
                                  ChocolateFountain, SweetJar, DoughnutArch, WaferStack, GumballMachine, MarshmallowBench, SugarCrystal, CupcakeStand)}
