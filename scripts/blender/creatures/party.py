"""The props of the tasks from Concept_Task_Models2.png: the pinata on its stand and burst, five sweets, the rainbow machine and the heat lamp.

Feet on z 0, front towards -Y. The pinata, its burst twin and its stand share one origin, on the floor under the ring of the stand. RainbowLens
and HeatLampCoil share the origin of their machine, the game switches them on.
Usage: ../boss_desk/make.sh build ../creatures/party.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403
from mathutils import Matrix

SIDES = (-1, 1)
B, P, R = S.ball, S.path, S.rod
unit = lambda v: Vector(v).normalized()


def toward(c, way):
    """Everything inside is built with z along way, from c."""
    return at(tuple(c), tuple(math.degrees(a) for a in unit(way).to_track_quat("Z", "Y").to_euler()))


def mesh(faces, m, angle=50):
    """Loose faces from lists of points."""
    bm = bmesh.new()
    for pts in faces:
        bm.faces.new([bm.verts.new(tuple(p)) for p in pts])
    emit(bm, m, angle)


def bolt(c, r, way=(0, -1, 0), m="steel:metal"):
    with toward(c, way):
        lathe([(r, -r * .2), (r * .75, r * .55), (0, r * .75)], m, n=5, angle=80)


def block(c, size, m, b=.07, rot=(0, 0, 0)):
    box(c, size, m, b, rot, seg=1)


# ---------------------------------------------------------------- the llama

PINK, DEEP, VIOLET, BLUE, GREEN, YELLOW, ORANGE = "pink:paper", "berry:paper", "violet:paper", "royal:paper", "leafB:paper", "yellow:paper", "orange:paper"
CREAM, HOOF, ROPE = "cream:paper", "trunk:paper", "tan:canvas"
BANDS = ((1.64, DEEP), (1.85, VIOLET), (2.06, BLUE), (2.28, GREEN), (2.5, YELLOW), (2.73, ORANGE))
RING = Vector((.12, 0, 3.2))
BARREL = S.join(B((.22, 0, 2.4), (1.22, 1.04, .92)), B((-.5, 0, 2.48), (.84, .94, .82)), k=.4)
NECK_ = P([(-.72, 0, 2.6), (-.95, -.06, 3.5)], [.55, .44])
HEAD_ = B((-1.02, -.1, 3.7), (.66, .62, .6))
HOLE = Vector((.78, -.72, 2.25))


def flap(form, hit, long, wide, m, out=.065):
    """One tongue of fringe paper, one quad: it starts on the skin and hangs down, its tip stands off a little."""
    n = normal(form, hit)
    p = Vector(hit)
    d = Vector((0, 0, -1)) - n * -n.z
    if d.length < .2:
        d = Vector((n.x, n.y, -.2))
    d.normalize()
    side = d.cross(n).normalized()
    a, t = p - n * .036, p + d * long + n * out
    f = [a - side * wide / 2, a + side * wide / 2, t + side * wide * .43, t - side * wide * .43 - d * .025]
    if (f[1] - f[0]).cross(f[2] - f[0]).dot(n) < 0:
        f = f[::-1]
    mesh([f], m, 70)


def fringe(form, centre, high, count, long, wide, colour, skip=None, seed=1, a0=0):
    """A row of fringe all around at one height. centre(a) gives the point inside that the ray aims at."""
    rr = random.Random(seed)
    for i in range(count):
        a = 2 * pi * (i + a0) / count
        c = Vector(centre(a))
        d = Vector((sin(a), -cos(a), 0))
        hit = S.touch(form, tuple(c + d * 3), tuple(-d), 3.2)
        if not hit or (skip and skip(Vector(hit))):
            continue
        flap(form, hit, long * rr.uniform(.9, 1.15), wide, DEEP if colour == PINK and i % 3 == 0 else colour)


def llama_hide(open_):
    skin_ = S.join(BARREL, NECK_, HEAD_, k=.14)
    if open_:
        hole = B(tuple(HOLE), (.95, .85, .85))
        skin_ = S.cut(skin_, hole, k=.04)
        clay(skin_, (-1.9, -1.1, 1.3), (1.6, 1.1, 4.45), PINK, 260, tones((lambda p: hole(p) - .03, "tan:canvas")), [lambda p: hole(p) - .03], 72)
    else:
        clay(skin_, (-1.9, -1.1, 1.3), (1.6, 1.1, 4.45), PINK, 340, None, (), 60)
    gone = (lambda p: (p - HOLE).length < 1.08) if open_ else None
    for k, (z, m) in enumerate(BANDS):
        fringe(BARREL, lambda a, z=z: (-.03, 0, z), z, 55 if 0 < k < 5 else 44, .36, .205, m, gone, k, .5 * (k % 2))
    for k, (z, n) in enumerate(((2.93, 34), (3.06, 30), (3.18, 26), (3.28, 18))):                                                  # the back
        fringe(BARREL, lambda a, z=z: (-.03, 0, z), z, n * 2, .34, .21, PINK, lambda p: (gone and gone(p)), 9 + k, .5 * (k % 2))
    for k, (z, n) in enumerate(((2.9, 16), (3.08, 15), (3.26, 15), (3.44, 14), (3.62, 14), (3.79, 14), (3.96, 13), (4.12, 11), (4.24, 8))):                                                  # the neck
        cx = -.72 - .23 * min(1, (z - 2.6) / .9)
        fringe(S.join(BARREL, NECK_, HEAD_, k=.14), lambda a, z=z, cx=cx: (cx, -.05, z), z, n * 2, .29, .19, PINK, lambda p: (p.x < -1.36 and 3.2 < p.z < 3.85) or (p.x < -.93 and 3.72 < p.z < 4.1 and abs(p.y + .1) > .39), 20 + k, .5 * (k % 2))
    for x, y in ((-.95, -.1), (-.72, -.35), (-.72, .15), (-.55, -.12), (-1.2, -.3), (-1.2, .1)):                     # the top of the head
        hit = S.touch(HEAD_, (x, y, 6), (0, 0, -1), 4)
        if hit:
            n = normal(HEAD_, hit)
            p = Vector(hit) + n * .04
            mesh([[p + Vector((-.17, -.16, -.03)), p + Vector((.0, -.2, .02)), p + Vector((.26, -.0, -.12)), p + Vector((0, .2, .02)), p + Vector((-.17, .16, -.03))]], PINK)


def llama_face():
    muzzle = B((-1.54, -.3, 3.5), (.42, .4, .33), (0, 0, 26))
    mouth_ = B((-1.9, -.48, 3.4), (.22, .25, .19))
    form = S.cut(muzzle, mouth_, k=.03)
    clay(form, (-2.1, -.85, 3.05), (-1.0, .25, 3.95), CREAM, 220, tones((lambda p: mouth_(p) - .025, "darkred:paper")), [lambda p: mouth_(p) - .025], 56)
    ball((-1.73, -.4, 3.31), (.14, .17, .06), "coral2:paper", (0, 0, 26), 9)
    with toward((-1.9, -.48, 3.67), (-.85, -.45, .25)):
        ball((0, 0, .0), (.1, .08, .06), "woodD:paper", n=8)
    for way in ((-.28, -1, .05), (-.28, 1, .05)):                                                                    # a star for an eye
        d = unit(way)
        hit = Vector(S.touch(HEAD_, tuple(Vector((-1.02, -.1, 3.86)) + d * 3), tuple(-d), 3.2))
        with toward(hit + d * .02, d):
            for r, z, m, h in ((.37, 0, "ink:paper", .05), (.29, .05, YELLOW, .05)):
                pts = [((r if i % 2 == 0 else r * .46) * cos(rad(90 + 36 * i)), (r if i % 2 == 0 else r * .46) * sin(rad(90 + 36 * i))) for i in range(10)]
                plate(pts, h, m, (0, 0, z - .02), b=0)
    for s in SIDES:                                                                                                  # the ears
        base = Vector((-.82, s * .34 - .08, 4.12))
        with toward(base, (.12, s * .2, 1)):
            out = [(-.22, 0), (-.25, .28), (-.12, .58), (0, .72), (.12, .58), (.25, .28), (.22, 0)]
            plate(out, .13, PINK, (.065, 0, 0), (90, 0, 90), .035, 1)
            plate([(x * .55, y * .72 + .08) for x, y in out], .03, CREAM, (-.075, 0, 0), (90, 0, 90), 0)


def llama_legs():
    for x, y in ((-.55, -.42), (-.55, .42), (.68, -.42), (.68, .42)):
        lathe([(0, 1.02), (.26, 1.02), (.3, 1.45), (.34, 1.9), (0, 1.9)], PINK, (x, y, 0), n=9, angle=50)
        lathe([(0, .82), (.27, .82), (.29, .9), (.27, 1.08), (0, 1.08)], HOOF, (x, y, 0), n=9, angle=50)
        for z, m, turn in ((1.52, VIOLET, 0), (1.3, PINK, .5)):
            for i in range(12):
                a = 2 * pi * (i + turn) / 12
                d = Vector((cos(a), sin(a), 0))
                p = Vector((x, y, z)) + d * .3
                t = Vector((-d.y, d.x, 0)) * .13
                mesh([[p - t * .7 + d * .05 - Vector((0, 0, .3)), p + t * .7 + d * .05 - Vector((0, 0, .3)), p + t, p - t]], m)


def llama_tail():
    for k, m in enumerate((VIOLET, BLUE, GREEN, YELLOW, ORANGE, PINK)):
        y = -.22 + .09 * k
        h = .11 * k
        sweep(curve([(1.22, y * .6, 2.75), (1.55, y, 3.0 + h), (1.92, y * 1.2, 2.95 + h), (2.0 - .03 * k, y * 1.3, 2.55 + h * .6)], 2), [.09, .12, .12, .11, .09, .06, .02], m, 5)


def hanger(end):
    torus(tuple(RING + Vector((0, 0, .1))), .14, .045, "gunmetal:metal", (90, 0, 0), 12, 5)
    a, b = RING + Vector((0, 0, .2)), Vector(end)
    rope([a.lerp(b, i / 24) for i in range(25)], .085, ROPE, .7, 6)
    for p in (a, b):
        lathe([(0, -.1), (.12, -.07), (.13, .07), (0, .1)], ROPE, tuple(p), n=8)


def llama():
    with at(tuple(-RING * .15), (0, 0, 0), 1.15):
        llama_hide(False), llama_face(), llama_legs(), llama_tail()
    hanger((0, 0, 5.82))


SWEET_COLOURS = ("red:plastic", "yellow:plastic", "blue:plastic", "green:plastic", "orange:plastic", "violet:plastic")


def llama_open():
    """Burst: the side is open, sweets sit inside and scraps lie under it. It has slumped on its rope."""
    with at(tuple(RING), (0, 18, 0), 1.15):
        with at(tuple(-RING)):
            llama_hide(True), llama_face(), llama_legs(), llama_tail()
            rr = random.Random(5)
            for i in range(24):                                                                                      # the sweets inside
                c = HOLE + Vector((rr.uniform(-.42, .38), rr.uniform(.06, .36), -.52 + .26 * (i // 6) + rr.uniform(-.06, .08)))
                ball(tuple(c), (.24, .18, .145), SWEET_COLOURS[i % 6], (rr.uniform(-40, 40), rr.uniform(-40, 40), rr.uniform(0, 180)), 6)
            # Split kraft lining, ragged white core, curling dyed outer paper.
            outward = normal(BARREL, HOLE)
            u = Vector((0, 0, 1)).cross(outward).normalized()
            v = outward.cross(u)
            def edge(i, radius, depth):
                a = 2 * pi * (i % 32) / 32
                along = u * cos(a) + v * sin(a)
                # Find the actual seam of the ellipsoidal cut with the round shell.
                low, high = -.15, 1.4
                for _ in range(10):
                    t = (low + high) / 2
                    d = along * cos(t) - outward * sin(t)
                    q = HOLE + Vector((.95 * d.x, .85 * d.y, .85 * d.z))
                    if one(BARREL, q) > 0:
                        low = t
                    else:
                        high = t
                return q + along * (radius - 1) * .72 - outward * (depth + .055)

            for i in range(32):
                k = rr.uniform(.63, .8) if i % 2 else rr.uniform(.87, .99)
                j = i + 1
                for layer, material in enumerate(("woodM:paper", ROPE, CREAM)):
                    h = -.035 - .043 * layer
                    mesh([[edge(i, 1.13, .14), edge(j, 1.13, .14), edge(j, .92, h - .03),
                           edge(i + .45, k + layer * .05, h - .12), edge(i, .92, h - .03)]], material)
                if i in (1, 4, 9, 15, 18, 21, 26, 30):
                    colour = BANDS[min(5, max(0, int((edge(i, 1, 0).z - 1.56) / .22)))][1]
                    row = [[edge(t, r, y) for t in (i, i + 1.35)] for r, y in
                           ((1.15, .14), (.98, -.15), (.94, -.26), (1.04, -.33), (1.11, -.29))]
                    sheet(row, .018, colour, ROPE)
    for i, (x, y) in enumerate(((.6, -.95), (1.05, -.75), (1.3, -1.05))):                                            # some have fallen out
        ball((x, y, .16), (.24, .18, .16), SWEET_COLOURS[(i * 2) % 6], (0, 0, 40 * i), 6)
    hanger((0, 0, 5.82))
    rr = random.Random(11)
    for i in range(12):                                                                                              # scraps on the floor
        x, y, a = rr.uniform(-1.9, 2.1), rr.uniform(-1.3, .8), rr.uniform(0, pi)
        u, v = Vector((cos(a), sin(a), 0)) * .17, Vector((-sin(a), cos(a), 0)) * .09
        c = Vector((x, y, .03 + .002 * i))
        mesh([[c - u - v, c + u - v, c + u + v, c - u + v]], (VIOLET, BLUE, GREEN, YELLOW, ORANGE, PINK)[i % 6])


def stand():
    wood, iron = "bus:paint", "gunmetal:rust"
    for s in SIDES:
        a, b = Vector((s * 3.0, 0, .35)), Vector((s * 2.02, 0, 6.3))
        d = (b - a).normalized()
        with toward(a, d):
            box((0, 0, (b - a).length / 2), (.52, .5, (b - a).length), wood, .08, grain=2)
        for k, t in enumerate((.04, .96)):
            with toward(a.lerp(b, t), d):
                box((0, 0, 0), (.66, .64, .5), "mustard:paint", .06)
                for u in (-.14, .14):
                    bolt((0, -.32, u), .09)
        for t, x in ((.3, .1), (.55, -.08), (.74, .06)):
            with toward(a.lerp(b, t), d):
                ball((x, -.255, 0), (.08, .02, .13), "trunk:rust", n=6)
        with toward(a, d):
            for k, z in enumerate((1.3, 2.2, 3.7, 4.9)):
                ball((.268 * (1 if k % 2 else -1), .08 * (k % 3 - 1), z), (.018, .1, .16), "trunk:rust", n=5)
        box((s * 3.02, 0, .18), (.85, 1.05, .36), iron, .09)
        box((s * 3.02, 0, .4), (.62, .72, .12), "mustard:paint", .03)
    box((0, 0, 6.3), (4.3, .48, .5), wood, .08, grain=0)
    for s in SIDES:
        box((s * 2.02, 0, 6.3), (.66, .64, .64), "mustard:paint", .08)
        for z in (-.13, .13):
            bolt((s * 2.02 + z, -.33, 6.3 + z), .1)
    box((0, 0, 6.3), (.3, .58, .6), iron, .06)
    torus((0, 0, 5.94), .13, .045, iron, (90, 0, 0), 12, 5)


# ---------------------------------------------------------------- five sweets, about 1.2 studs, lying on the floor


def striped_ball():
    n, m, r = 20, 11, .56
    bm, rows = bmesh.new(), []
    for j in range(m + 1):
        t = pi * j / m - pi / 2
        ring = [bm.verts.new((r * cos(t) * cos(2 * pi * i / n + j * .2), r * cos(t) * sin(2 * pi * i / n + j * .2), r * sin(t))) for i in range(n)] if 0 < j < m else [bm.verts.new((0, 0, r * sin(t)))] * n
        rows.append(ring)
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            vs = list(dict.fromkeys((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])))
            bm.faces.new(vs).material_index = (j // 2) % 2
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    with at((0, 0, r), (-12, -55, 0)):
        emit(bm, ["red:ceramic", "shell:ceramic"], 80)


def star(c, way, r, m, lift=.015):
    with toward(c, way):
        pts = [((r if i % 2 == 0 else r * .46) * cos(rad(90 + 36 * i)), (r if i % 2 == 0 else r * .46) * sin(rad(90 + 36 * i))) for i in range(10)]
        mid = (0, 0, lift + .012)
        mesh([[(*pts[i], lift), (*pts[(i + 1) % 10], lift), mid] for i in range(10)], m)


def twist():
    with at((0, 0, .32), (0, 0, -28)):
        with at((0, 0, 0), (0, 90, 0)):
            lathe([(0, -.4), (.25, -.37), (.32, -.13), (.32, .13), (.25, .37), (0, .4)], "violet:plastic", n=12, angle=70)
        for s in SIDES:                                                                                              # the twisted ends
            with at((s * .38, 0, 0), (0, s * 90, 0)):
                spin([(.14, -.03), (.09, .05), (.29, .3), (.04, .17)], "violet:plastic", 20, lambda a, j, z: (.06 * cos(5 * a), .04 * cos(5 * a)) if j == 2 else 0, angle=20, caps=False, deep=.6)
                torus((0, 0, .04), .09, .03, "violet:plastic", n=8, k=3)
                mesh([[(.06, 0, .165), (0, .06, .165), (-.06, 0, .165), (0, -.06, .165)]], "violet:plastic")
        for x, a in ((-.17, 15), (.08, -38), (.18, 45), (-.04, 75), (-.19, -55), (.16, 140)):
            d = Vector((0, -sin(rad(a)), cos(rad(a))))
            star(Vector((x, 0, 0)) + d * (.315 - .3 * max(0, abs(x) - .13)), d, .1, "yellow:plastic", .006)


def lolly():
    r, rows, n = .5, 6, 18
    with at((-.04, .08, .34), (30, 0, 0)):                                                                           # leaning on its stick
        cols = ("red:ceramic", "orange:ceramic", "yellow:ceramic", "green:ceramic", "blue:ceramic", "violet:ceramic")
        bm, rings = bmesh.new(), []
        for j in range(rows + 1):
            q = r * j / rows
            rings.append([bm.verts.new((q * cos(2 * pi * i / n + q * 7.5), q * sin(2 * pi * i / n + q * 7.5), .11 * (1 - (q / r) ** 2) + .09)) for i in range(n)] if j else [bm.verts.new((0, 0, .2))] * n)
        for a, b in zip(rings, rings[1:]):
            for i in range(n):
                vs = list(dict.fromkeys((a[i], b[i], b[(i + 1) % n], a[(i + 1) % n])))
                bm.faces.new(vs).material_index = (i // 3) % 6
        emit(bm, list(cols), 70)
        lathe([(0, -.09), (.48, -.08), (.53, 0), (.5, .09)], "violet:ceramic", n=18, angle=60)
        torus((0, 0, .09), .5, .022, "snow:ceramic", n=18, k=3)
    sweep([(-.02, -.2, .2), (.12, -.55, .11), (.22, -.82, .07)], [.065, .065, .065], "tan:wood", 5)
    ball((.22, -.82, .07), .066, "tan:wood", n=6)


def jelly():
    with at((0, 0, 0), (0, 0, 24)):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.scale(bm, vec=(.82, .82, .8), verts=bm.verts)
        bmesh.ops.translate(bm, vec=(0, 0, .4), verts=bm.verts)
        bevel(bm, .14, 2)
        for h in (.16, .3):
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, h), plane_no=(0, 0, 1))
        for fa in bm.faces:
            z = fa.calc_center_median().z
            fa.material_index = 2 if z > .3 else 1 if z > .16 else 0
        emit(bm, ["yellow:food", "orange:food", "tomato:food"], 50)
        rr = random.Random(3)
        for face in range(5):                                                                                        # sugar, spread evenly
            for i in range(16):
                u, v = -.22 + .147 * (i % 4) + rr.uniform(-.045, .045), -.22 + .147 * (i // 4) + rr.uniform(-.045, .045)
                if face == 4:
                    p, n = Vector((u, v, .796)), Vector((0, 0, 1))
                else:
                    n = Vector(((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0))[face])
                    p = n * .41 + Vector((-n.y, n.x, 0)) * u + Vector((0, 0, .4 + v))
                t = n.orthogonal().normalized() * rr.uniform(.018, .03)
                t.rotate(Matrix.Rotation(rr.uniform(0, pi), 3, n))
                w = n.cross(t) * .6
                mesh([[p + t + n * .004, p + w + n * .004, p + n * .018], [p + w + n * .004, p - t + n * .004, p + n * .018], [p - t + n * .004, p - w + n * .004, p + n * .018], [p - w + n * .004, p + t + n * .004, p + n * .018]], "snow:ceramic")


def coin():
    teeth = lambda a, j, z: .018 * (1 if int(a / (2 * pi) * 32 + .5) % 2 else -1) if j in (2, 3) else 0
    spin([(.03, 0), (.55, 0), (.6, .04), (.6, .19), (.55, .23), (.5, .25), (.43, .18), (.03, .18)], "gold:metal", 32, teeth, angle=25, caps=False)
    pts = [((.34 if i % 2 == 0 else .15) * cos(rad(90 + 36 * i)), (.34 if i % 2 == 0 else .15) * sin(rad(90 + 36 * i))) for i in range(10)]
    mesh([[(*pts[i], .19), (*pts[(i + 1) % 10], .19), (0, 0, .29)] for i in range(10)], "gold:metal", 20)


# ---------------------------------------------------------------- the rainbow machine

SLATE, BRASS, RUSTY = "streamw:rustpaint", "brass:metal", "gunmetal:rust"
MOUTH_AT = Vector((1.0, -.7, 4.62))
AIM = unit((.42, -.34, .84))


def pipe_run(pts, r=.17, flanges=()):
    line_ = curve(pts, 2)
    sweep(line_, r, BRASS, 6)
    for k in flanges:
        i = int(k * (len(line_) - 2))
        with toward(line_[i], Vector(line_[i + 1]) - Vector(line_[i])):
            lathe([(0, -.09), (r * 1.34, -.09), (r * 1.45, 0), (r * 1.34, .09), (0, .09)], "steel:metal", n=8)


def cloud_outline():
    balls = ((-1.45, 2.3, .72), (-.6, 2.95, 1.02), (.62, 2.85, .9), (1.45, 2.3, .72), (0, 2.2, 1.25))
    c, pts = Vector((0, 2.35)), []
    for i in range(36):
        a = 2 * pi * i / 36
        d = Vector((cos(a), sin(a)))
        far = .1
        for x, z, r in balls:
            o = c - Vector((x, z))
            b = o.dot(d)
            disc = b * b - o.length_squared + r * r
            if disc > 0:
                far = max(far, -b + disc ** .5)
        p = c + d * far
        pts.append((p.x, max(p.y, 1.72)))
    return pts


def rainbow():
    for a in (45, 135, 225, 315):
        with at((2.0 * cos(rad(a)), 2.0 * sin(rad(a)), 0), (0, 0, a)):
            block((0, 0, .19), (.9, .95, .38), RUSTY, .09)
            block((-.06, 0, .5), (.72, .78, .28), "bus:paint", .08)
            bolt((.3, 0, .52), .11, (1, 0, 0))
    lathe([(0, .42), (1.85, .42), (2.02, .52), (2.02, .68), (1.92, .74), (1.92, 1.2), (2.02, 1.26), (2.02, 1.38), (1.9, 1.46), (0, 1.5)], SLATE, n=24, angle=35)
    lathe([(0, 1.45), (1.38, 1.45), (1.42, 1.56), (1.42, 1.84), (0, 1.86)], SLATE, n=18, angle=35)
    for i in range(8):
        a = 2 * pi * (i + .5) / 8
        bolt((1.92 * cos(a), 1.92 * sin(a), .97), .09, (cos(a), sin(a), 0))
    block((-.35, -1.4, 1.58), (1.25, .2, .48), "steel:metal", .05)
    for x in (-.68, -.35, -.02):
        rbox((x, -1.52, 1.4), (.15, .06, .34), "ink:plastic", .06, .015, seg=1, bseg=1)
    plate(cloud_outline(), 1.9, "cream:paint", (0, .95, 0), (90, 0, 0), .1, 1)
    for k, m in enumerate(("red:plastic", "orange:plastic", "yellow:plastic", "leafB:plastic", "royal:plastic", "violet:plastic")):
        r1, r0 = 1.02 - .12 * k, .9 - .12 * k
        y = -1.14 - .002 * k
        a, b = arcpts(r1, 0, 180, 10), arcpts(r0, 0, 180, 10)
        mesh([[(-.72 + p[i][0], y, 2.12 + p[i][1]) for p, i in ((b, j), (a, j), (a, j + 1), (b, j + 1))][::-1] for j in range(10)], m, 80)
    for x, z in ((-1.78, 2.05), (-1.3, 3.05), (.75, 3.45), (1.75, 2.05), (-.55, 3.7)):
        bolt((x, -.96, z), .11)
    block((1.22, -1.02, 2.5), (.82, .18, .82), "steel:metal", .08)                                                   # the crank
    block((-.3, 1.0, 2.55), (1.5, .14, .95), "steel:metal", .05)                                                    # a hatch at the back
    for x in (-.9, .3):
        for z in (2.2, 2.9):
            bolt((x, 1.06, z), .09, (0, 1, 0), RUSTY)
    for x in (-.29, .29):
        for z in (-.29, .29):
            bolt((1.22 + x, -1.12, 2.5 + z), .09, m=RUSTY)
    with at((1.22, -1.14, 2.5), (90, 0, 0)):
        lathe([(0, 0), (.27, 0), (.25, .16), (.14, .24), (0, .25)], BRASS, n=14, angle=35)
    sweep([(1.22, -1.36, 2.5), (1.55, -1.4, 2.12), (1.8, -1.42, 1.9)], [.13, .11, .12], BRASS, 6)
    with at((1.8, -1.42, 1.9), (0, 90, -4)):
        lathe([(0, 0), (.14, 0), (.17, .14), (.15, .2), (0, .2)], BRASS, n=10)
        lathe([(0, .18), (.17, .18), (.24, .45), (.27, .75), (.24, .98), (.14, 1.06), (0, 1.07)], "darkred:wood", n=14, angle=50)
    pipe_run([(-1.3, .1, 2.4), (-2.2, .0, 2.55), (-2.28, -.05, 3.15), (-1.7, -.05, 3.5), (-.6, -.05, 3.55)], .19, (.2, .62))
    pipe_run([(.55, -.92, 2.0), (.62, -1.35, 1.95), (.95, -1.5, 1.6), (1.55, -1.45, 1.5), (1.6, -1.1, 1.45)], .15, (.02, .93))
    pipe_run([(1.5, .3, 2.9), (2.15, .1, 2.75), (2.2, 0, 2.05), (1.6, 0, 1.5)], .15, (.25, .8))
    sweep(curve([(-1.85, -.55, 1.3), (-2.28, -.66, 1.28), (-2.3, -.66, .82), (-1.86, -.56, .8)], 2), .08, BRASS, 5)
    base = MOUTH_AT - AIM * 2.35
    with toward(base, AIM):                                                                                           # the barrel, open at the top
        lathe([(0, 0), (.6, .02), (.72, .2), (.75, .55), (.82, .62), (.82, .8), (.75, .86), (.75, 1.85), (.84, 1.9)], SLATE, n=16, angle=35)
        lathe([(.84, 1.9), (1.0, 1.96), (1.04, 2.12), (1.0, 2.36), (.9, 2.42), (.8, 2.36), (.76, 2.18)], BRASS, n=20, angle=35)
        lathe([(0, 2.12), (.78, 2.12)], "ink:plastic", n=16)
        for i in range(8):
            a = 2 * pi * i / 8
            bolt((1.02 * cos(a), 1.02 * sin(a), 2.13), .09, (cos(a), sin(a), 0))
            bolt((.81 * cos(a), .81 * sin(a), .71), .09, (cos(a), sin(a), 0))


def lens():
    with toward(MOUTH_AT - AIM * 2.35, AIM):
        lathe([(.79, 2.17), (.7, 2.27), (.52, 2.35)], "glazeL:ceramic", n=18, angle=60)
        lathe([(.52, 2.35), (.28, 2.42), (0, 2.45)], "glaze:ceramic", n=18, angle=60)
        torus((0, 0, 2.2), .77, .04, "steel:metal", n=18, k=3)
        sweep([(.52 * cos(rad(a)), .52 * sin(rad(a)), 2.38) for a in (105, 125, 145, 165)], [.012, .045, .04, .01], "snow:ceramic", 5)
        ball((.2, -.24, 2.43), (.07, .07, .025), "snow:ceramic", n=8)


# ---------------------------------------------------------------- the heat lamp

IRON, COPPER, TIMBER = "gunmetal:rust", "copper:metal", "autumn:wood"
POLE = -2.75


def heat_stand():
    lathe([(0, 0), (.86, 0), (.92, .08), (.88, .34), (.62, .4), (.5, .62), (0, .62)], IRON, (POLE, 0, 0), n=10, angle=35)
    for i in range(4):
        a = 90 * i + 45
        with at((POLE, 0, 0), (0, 0, a)):
            mesh([[(.2, .05, .55), (.7, .05, .38), (.2, .05, 1.2)], [(.2, -.05, 1.2), (.7, -.05, .38), (.2, -.05, .55)], [(.7, .05, .38), (.7, -.05, .38), (.2, -.05, 1.2), (.2, .05, 1.2)]], IRON)
            bolt((.72, 0, .4), .11, (0, 0, 1))
    path_ = [(POLE, 0, .5), (POLE, 0, 4), (POLE, 0, 7.2), (POLE + .06, 0, 7.85), (POLE + .35, 0, 8.4), (POLE + .9, 0, 8.66), (-.6, 0, 8.7), (-.08, 0, 8.62), (0, 0, 8.45), (0, 0, 8.3)]
    sweep(path_, .25, IRON, 8)
    for p, way in (((POLE, 0, 1.3), (0, 0, 1)), ((POLE, 0, 4.9), (0, 0, 1)), ((POLE, 0, 7.15), (0, 0, 1)), ((-1.55, 0, 8.7), (1, 0, 0))):
        with toward(p, way):
            lathe([(.2, -.17), (.36, -.14), (.36, .14), (.2, .17)], IRON, n=8, angle=35)
            for i in (-1, 1):
                bolt((0, i * .35, 0), .1, (0, i, 0))
    block((POLE, -.16, 3.25), (.78, .52, .95), IRON, .08)
    block((POLE, -.44, 3.25), (.66, .06, .82), "copper:rust", .02)
    for x in (-.24, .24):
        for z in (-.32, .32):
            bolt((POLE + x, -.47, 3.25 + z), .065)
    with at((POLE, -.46, 3.22), (90, 0, 0)):
        lathe([(0, 0), (.25, 0), (.27, .07), (.22, .1)], "steel:metal", n=10, angle=35)
        lathe([(.2, .08), (.19, .17), (.13, .2), (0, .21)], "red:plastic", n=10, angle=40)
    block((POLE, -.69, 3.24), (.07, .05, .2), "darkred:plastic", .02)
    # the hood: a copper bowl, open below
    lathe([(0, 7.32), (.9, 7.24), (1.6, 7.0), (2.1, 6.62), (2.26, 6.52), (2.38, 6.58), (2.36, 6.72), (2.18, 6.78), (2.08, 7.05), (1.8, 7.45), (1.35, 7.76), (.8, 7.96), (0, 8.02)], COPPER, n=20, angle=40)
    torus((0, 0, 6.72), 2.3, .075, COPPER, n=20, k=3)
    lathe([(0, 7.94), (.66, 7.94), (.62, 8.02), (.62, 8.34), (.56, 8.4), (.3, 8.42), (.28, 8.52), (0, 8.52)], COPPER, n=14, angle=35)
    for i in range(9):
        a = 2 * pi * i / 9
        bolt((.62 * cos(a), .62 * sin(a), 8.19), .1, (cos(a), sin(a), 0))
    for i in range(8):                                                                                                # the guard around the coil
        a = 2 * pi * (i + .5) / 8
        d = Vector((cos(a), sin(a), 0))
        sweep([d * 1.78 + Vector((0, 0, 6.95)), d * 1.8 + Vector((0, 0, 6.3)), d * 1.72 + Vector((0, 0, 5.82))], .045, IRON, 5)
    for r, z in ((1.82, 6.2), (1.74, 5.86)):
        torus((0, 0, z), r, .055, IRON, n=16, k=3)
    # the bench around its foot
    for i in range(14):
        sector(1.08, 2.12, 360 / 14 * i + 1.3, 360 / 14 * (i + 1) - 1.3, .28, TIMBER, 1.5, .04, 1)
    torus((0, 0, 1.44), 1.6, .09, IRON, n=18, k=4)
    for i in range(6):
        a = 2 * pi * (i + .25) / 6
        p = (1.62 * cos(a), 1.62 * sin(a), 0)
        lathe([(0, 0), (.3, 0), (.3, .18), (.16, .24), (.16, 1.52)], IRON, p, n=7, angle=35)


def heat_coil():
    for r in (.34, .8, 1.26):
        torus((0, 0, 6.55), r, .1, "g_fire", n=max(10, int(r * 14)), k=4)
    for a in (0, 120, 240):
        d = Vector((cos(rad(a)), sin(rad(a)), 0))
        sweep([d * .3 + Vector((0, 0, 6.55)), d * 1.28 + Vector((0, 0, 6.55))], .055, "g_fire", 5)
        sweep([d * .8 + Vector((0, 0, 6.55)), d * .8 + Vector((0, 0, 7.3))], .055, "g_fire", 5)


def prop(build, **k):
    def run_():
        build()
        return {"ground": None, "reach": .9, "grad": .12, **k}
    return run_


MODELS = {
    "PinataLlama": llama, "PinataOpen": llama_open, "PinataStand": stand,
    "SweetBall": striped_ball, "SweetTwist": twist, "SweetLolly": lolly, "SweetJelly": jelly, "SweetCoin": coin,
    "RainbowMachine": rainbow, "RainbowLens": lens, "HeatLampStand": heat_stand, "HeatLampCoil": heat_coil,
}

if __name__ == "__main__":
    run({name: prop(build) for name, build in MODELS.items()})
