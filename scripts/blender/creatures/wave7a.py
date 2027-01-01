"""The heavy ones of Concept_Monsters8_A.png: the baby, the elephant, the troll and the giant crab.

Feet on z 0, front towards -Y, one stud per unit, L is +X. The joints are in joints7.py and in src/run/shared/CrowdArt.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave7a.py [names]
Then whole.py Baby Elephant Troll GiantCrab, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave5 import *  # noqa: F403
from wave5b import eyes, lids, stitch  # noqa: E402,F401
from party import mesh  # noqa: E402
import joints7

_few = S.kit._rays
S.kit._rays = lambda n: _few(700 if n == 180 else n)                            # what can be seen through a narrow gap stays


# ---------------------------------------------------------------- what all of wave seven is made with

def mass(form, m, tris, *zones, lo=(-5.4, -7.2, 0), hi=(5.4, 5, 10.8), fine=90, pad=.12, **k):
    """clay() that finds its own room. zones are (form, material), the first one counts, and colours meet in a smooth line."""
    g = np.stack(np.meshgrid(*[np.arange(a, b + .17, .17, dtype=np.float32) for a, b in zip(lo, hi)], indexing="ij"), -1).reshape(-1, 3)
    q = g[form(g) < .1]
    clay(form, tuple(map(float, np.maximum(q.min(0) - pad, lo))), tuple(map(float, q.max(0) + pad)), m, tris, tones(*zones) if zones else None, [f for f, _ in zones], fine, **k)


def hose(pts, radii, mats, paint=None, k=12, n=1, flat=1.0, ends=(1, 1), ref=None, angle=80):
    """A limb or a sleeve with round ends. paint(ring, column) picks from mats. flat squeezes it across ref. ends: how long the round ends are, 0 is cut off."""
    full = curve(pts, n) if n > 1 else list(pts)
    rr = [float(v) for v in np.interp(np.linspace(0, 1, len(full)), np.linspace(0, 1, len(radii)), radii)] if isinstance(radii, (list, tuple)) else [radii] * len(full)
    P_, T, X = frames(full)
    if ref:
        X = [(Vector(ref) - t * Vector(ref).dot(t)).normalized() for t in T]
    rows = [(p, x, t.cross(x), r, i) for i, (p, t, x, r) in enumerate(zip(P_, T, X, rr))]
    for e, (p, x, y, r, i), way in ((ends[0], rows[0], -T[0]), (ends[1], rows[-1], T[-1])):
        more = [(p + way * r * e * a, x, y, r * b, i) for a, b in ((.5, .86), (.85, .5))] if e else []
        rows = more[::-1] + rows if way == -T[0] else rows + more
    bm = bmesh.new()
    V = [[bm.verts.new(p + (x * cos(a) + y * sin(a) * flat) * r) for a in (2 * pi * j / k for j in range(k))] for p, x, y, r, _ in rows]
    for i, (a, b) in enumerate(zip(V, V[1:])):
        for j in range(k):
            bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j])).material_index = paint(rows[i][4], j) if paint else 0
    bm.faces.new(V[0][::-1]), bm.faces.new(V[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, mats, angle)


def rind(form, c, heights, cols, m, paint=None, c1=None, lift=0, far=6):
    """A skin over an upright form, its columns straight up and down, so that stripes have clean edges. c: the axis. cols: turns from the front in degrees."""
    bm, rows = bmesh.new(), []
    for z in heights:
        row = []
        for a in cols:
            d = Vector((sin(rad(a)), -cos(rad(a)), 0))
            o = Vector((c[0], c[1], z))
            hit = S.touch(form, tuple(o + d * far), tuple(-d), far)
            row.append(bm.verts.new((Vector(hit) if hit else o) + d * lift))
        rows.append(row)
    shut = abs(cols[-1] - cols[0]) >= 359
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        for j in range(len(cols) - 1):
            q = (j + 1) % (len(cols) - 1) if shut else j + 1
            bm.faces.new((a[j], a[q], b[q], b[j])).material_index = paint(i, j) if paint else 0
    if shut:
        for r in rows:
            bm.verts.remove(r[-1])
        bm.faces.new([v for v in rows[0][:-1]][::-1]), bm.faces.new(rows[-1][:-1])
    emit(bm, m, 80)


def lay(form, c, outline, m, lift=.05, fine=.3, thick=True):
    """Something thin that lies on a form: outline in (turn from the front, height) degrees, seen from c."""
    def skin_(a, h):
        hit, d = around_at(form, c, a, h)
        return Vector(hit) if hit else None
    bm = bmesh.new()
    k = 100
    bm.faces.new([bm.verts.new((a / k, 0, h / k)) for a, h in outline])
    bmesh.ops.triangulate(bm, faces=bm.faces)
    for _ in range(3):
        long = [e for e in bm.edges if e.calc_length() * k * .035 > fine]
        if not long:
            break
        bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
        bmesh.ops.triangulate(bm, faces=bm.faces)
    rim = {v for e in bm.edges if len(e.link_faces) == 1 for v in e.verts}
    out = {}
    for v in bm.verts:
        p = skin_(v.co.x * k, v.co.z * k)
        if p is None:
            p = Vector(c)
        n = normal(form, p)
        out[v] = (p, n)
    edge = [e for e in bm.edges if len(e.link_faces) == 1]
    for v, (p, n) in out.items():
        v.co = p + n * lift
    bm.normal_update()
    if sum(f.normal.dot(out[f.verts[0]][1]) * f.calc_area() for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    if thick:                                                                  # its edge goes down into the form
        low = {v: bm.verts.new(out[v][0] - out[v][1] * .03) for v in rim}
        for e in edge:
            q = e.link_loops[0]
            a, b = q.vert, q.link_loop_next.vert
            bm.faces.new((b, a, low[a], low[b]))
    emit(bm, m, 50)


def blob(a, h, w, t, n=10, wild=.12, seed=0, tilt=0):
    """A soft outline for lay: w wide and t high in degrees."""
    r, out = random.Random(seed), []
    for i in range(n):
        q, s = 2 * pi * i / n, 1 + r.uniform(-wild, wild)
        x, y = w * cos(q) * s, t * sin(q) * s
        out.append((a + x * cos(rad(tilt)) - y * sin(rad(tilt)), h + x * sin(rad(tilt)) + y * cos(rad(tilt))))
    return out


def ragged(a, h, w, t, seed=0, tilt=0, n=4, wild=.16):
    """A torn piece of paper for lay."""
    r, out = random.Random(seed), []
    for (x0, y0), (x1, y1) in (((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))):
        for i in range(n):
            x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
            x, y = w * (x + r.uniform(-wild, wild)), t * (y + r.uniform(-wild, wild))
            out.append((a + x * cos(rad(tilt)) - y * sin(rad(tilt)), h + x * sin(rad(tilt)) + y * cos(rad(tilt))))
    return out


def posed(who, joint):
    """Inside this block everything is modelled where it is in the picture, and comes out where it hangs at rest."""
    b = at()
    b.m = Matrix(joints7.place(who, joint)).inverted()
    return b


def sock_ring(c, way, r, m, thick=.12, k=6, n=16):
    with toward(c, way):
        torus((0, 0, 0), r, thick, m, n=n, k=k)


def part(who, pieces, mirrored=()):
    """The table for build(): {piece: function}, mirrored ones get s = 1 and -1."""
    out = {f"{who}_{k}": f for k, f in pieces.items()}
    for k, f in dict(mirrored).items():
        out.update({f"{who}_{k}L": partial(f, 1), f"{who}_{k}R": partial(f, -1)})
    return out


# ---------------------------------------------------------------- the baby

SKIN, ROSY, BLUE_, LINEN = "baby:skin", "babyD:skin", "denim:cloth", "hull:cloth"
STRIPED = [BLUE_, LINEN]
BABY = S.join(B((0, .1, 2.2), (2.5, 2.05, 2.15)), B((0, .1, 3.7), (2.1, 1.75, 1.5)), k=.8)
BHEAD = S.join(B((0, .05, 7.35), (2.1, 1.95, 1.5)), B((0, -.2, 6.35), (2.6, 2.1, 1.45)), B((0, -.75, 5.7), (1.6, 1.35, .75)), k=.8)
BH_C = (0, 0, 6.6)


def baby_body():
    cols = [360 * i / 36 for i in range(37)]
    rind(BABY, (0, .1), [.06, .35, .95, 1.7, 2.5, 3.3, 4.0, 4.6, 4.95], cols, STRIPED, lambda i, j: (j + 1) // 2 % 2)
    bf = partial(front, BABY)
    seam = [S.touch(BABY, (5 * sin(rad(a)), .1 - 5 * cos(rad(a)), 3.72 + .1 * cos(rad(a))), (-sin(rad(a)), cos(rad(a)), 0), 6) for a in range(-48, 49, 12)]
    cord([Vector(p) + Vector((0, -.02, 0)) for p in seam], .07, LINEN, 4)                                     # the bib of the dungarees ends here
    for s in SIDES:
        pts = [(s * 1.02, 3.55), (s * 1.08, 3.95), (s * 1.16, 4.35), (s * 1.25, 4.75)]
        row = [Vector((x, bf(x, z), z)) for x, z in pts]
        sheet([[p + Vector((w, -.06, 0)) for w in (-.3, 0, .3)] for p in row], .1, BLUE_)
        p = Vector((s * 1.05, bf(1.05, 3.75) - .1, 3.75))
        with toward(p, normal(BABY, p)):
            lathe([(.0, .0), (.4, 0), (.43, .06), (.41, .15), (.33, .17), (.3, .11), (0, .11)], "mustard:plastic", n=9, angle=40)
            for i in range(4):
                ball((.1 * (-1) ** i, .1 * (-1) ** (i // 2), .11), (.05, .05, .02), "trunkD:plastic", n=5)
    # a collar with a wavy rim that hangs down in front
    n, rows = 25, []
    for t, r, z in ((0, 1.9, 5.35), (.6, 2.45, 5.14), (1, 2.76, 4.74)):
        row = []
        for i in range(n + 1):
            a = 2 * pi * i / n
            dip = (.24 * abs(sin(a * 5)) ** .7) * t
            row.append((r * sin(a) * (1 + .03 * dip), .05 - r * .88 * cos(a), z - dip - .42 * t * max(0, cos(a)) ** 2 - .05 * cos(2 * a)))
        rows.append(row)
    sheet(rows, .1, LINEN)
    for a in (150, -150):                                                       # the straps cross behind
        pts = []
        for i in range(6):
            t = i / 5
            z = 4.7 - 2.1 * t
            q = (a + (180 - abs(a)) * 2 * t * (1 if a > 0 else -1) * .85)
            d = Vector((sin(rad(q)), -cos(rad(q)), 0))
            hit = Vector(S.touch(BABY, tuple(Vector((0, .1, z)) + d * 5), tuple(-d), 6))
            pts.append((hit, normal(BABY, hit)))
        ways = [(pts[min(5, i + 1)][0] - pts[max(0, i - 1)][0]).normalized() for i in range(6)]
        rows = [[p + n_ * .06 + t.cross(n_) * w for w in (.28, 0, -.28)] for (p, n_), t in zip(pts, ways)]
        sheet(rows[::1], .1, BLUE_)
    lay(BABY, (0, .1, 2.2), ragged(166, -8, 15, 13, 3, 6, 2, .05), "mustard:cloth", .07)                       # somebody mended the seat
    for a, h, up in ((157, 6, 1), (171, 7, 1), (161, -22, 1), (173, -20, 1), (182, -2, 0), (184, -13, 0), (149, -2, 0), (150, -14, 0)):
        hit, _ = around_at(BABY, (0, .1, 2.2), a, h)
        stitch(BABY, hit, (0, 0, 1) if up else (1, 0, .1), .34, .04, "cream:cloth")


def baby_head():
    face, hole = grin(BHEAD, (0, 6.25), .62, .5, .5)
    inside = lambda p: hole(p) - .015
    cheeks = lambda p: np.minimum(B((-2.0, -1.45, 6.45), (.75, .9, .62))(p), B((2.0, -1.45, 6.45), (.75, .9, .62))(p))
    mass(face, SKIN, 860, (inside, "darkred:skin"), (cheeks, ROSY))
    y = partial(front, BHEAD)
    ball((0, y(0, 6.05) + .32, 6.0), (.4, .34, .14), "pink:skin", (-14, 0, 0), n=10)
    ball((0, y(0, 7.12) - .03, 7.14), (.34, .26, .23), "coral2:skin", n=10)
    for s in SIDES:
        ball((s * .3, y(.3, 7.08) + .02, 7.08), (.17, .14, .14), SKIN, n=8)
        ex, ez = s * 1.02, 7.52
        ey = y(ex, ez) + .22
        orb((ex, ey, ez), .56, (.06 - s * .1, -.18), s * 16, .8, "gunmetal:eye", .5, .32, 10)
        cap((ex, ey, ez), .56, "coral2:skin", s * 16, .84, 10, 1.07, 11)
        with at((ex, ey, ez), (0, 0, s * 16)):
            cord([(-.5, -.3, -.12), (-.28, -.45, -.42), (.05, -.48, -.52), (.36, -.4, -.38), (.54, -.22, -.1)], [.03, .07, .03], SKIN, 4, 1)
        cord([(s * .62, y(s * .62, 8.16) + .02, 8.16), (s * .95, y(s * .95, 8.28), 8.28), (s * 1.35, y(s * 1.35, 8.14) + .03, 8.12)], [.05, .12, .05], "mustard:cloth", 5, 2)
        spot(BHEAD, BH_C, s * 70, 9, .09, "babyD:skin", .1, .03, 5)
        # small pointed ears
        with at((s * 2.3, .1, 7.2), (0, s * 22, s * -14)):
            ear = S.join(B((s * .3, 0, .1), (.55, .22, .5)), R((s * .35, 0, .2), (s * .62, .05, .78), .3, .07), k=.2)
            ear = S.cut(ear, B((s * .38, -.24, .15), (.3, .18, .33)), k=.06)
            mass(ear, SKIN, 150, (lambda p, s=s: B((s * .38, -.24, .15), (.32, .2, .35))(p), "coral2:skin"), lo=(-2, -1, -1), hi=(2, 1, 2), fine=40)
    cord([(-.35, -.1, 8.72), (-.52, -.2, 9.15), (-.38, -.28, 9.62), (.02, -.3, 9.86), (.42, -.3, 9.7), (.54, -.3, 9.34), (.32, -.3, 9.12), (.12, -.3, 9.26), (.16, -.3, 9.42)], [.3, .44, .42, .34, .27, .22, .17, .12, .05], "bus:hay", 8, 2)
    cord([(.05, -.05, 8.7), (-.05, -.32, 9.12), (.0, -.5, 9.5)], [.2, .2, .04], "mustard:hay", 6, 2)


def baby_dummy():
    y = front(BHEAD, 0, 6.1) - .08
    shield = S.join(B((-.5, y + .1, 6.24), (.74, .28, .7)), B((.5, y + .1, 6.24), (.74, .28, .7)), B((0, y, 6.04), (.72, .24, .62)), k=.35)
    clay(shield, (-1.5, y - .5, 5.1), (1.5, y + .6, 7.2), "dummy:ceramic", 270, None, (), 60)
    for s in SIDES:
        ball((s * .84, y - .17, 6.34), (.13, .06, .13), "navy:rubber", n=7)
    lathe([(.48, 0), (.48, .08), (.42, .14)], "dummy:ceramic", (0, y - .2, 6.14), UPRIGHT, n=12, angle=60)
    ball((0, y - .46, 6.14), (.4, .36, .4), "awning:ceramic", n=12)
    with at((0, y - .62, 5.52), (78, 0, 0)):
        torus((0, 0, 0), .66, .19, "bus:ceramic", n=18, k=7)
    ball((0, y + .25, 6.1), (.3, .4, .3), "dune:rubber", n=8)


def baby_arm(s):
    hose([(s * 1.75, .05, 4.35), (s * 2.25, 0, 4.2), (s * 2.75, -.12, 3.8), (s * 3.02, -.25, 3.42)], [1.0, 1.08, 1.06, 1.0], STRIPED, lambda i, j: (j + 1) // 2 % 2, 16, 1, ends=(.9, .5))
    with toward((s * 3.05, -.26, 3.36), (s * .55, -.3, -.78)):
        torus((0, 0, 0), .93, .15, LINEN, n=16, k=4)


def baby_hand(c, s, way, up, size=1.0, toes=False):
    """A fat small hand with dimples: four fingers that lie side by side and a thumb. way: where the fingers point, up: the back of the hand."""
    w, u_ = Vector(way).normalized(), Vector(up).normalized()
    u_ = (u_ - w * u_.dot(w)).normalized()
    a = w.cross(u_)
    at_ = lambda x, y, z: tuple(Vector(c) + (a * x + w * y + u_ * z) * size)
    fingers = [S.path([at_(-.42 + .28 * i, .4, .05), at_(-.5 + .33 * i, .78 - .06 * abs(i - 1.5), -.02), at_(-.5 + .33 * i, .96 - .07 * abs(i - 1.5), -.22)], [.2 * size, .2 * size, .17 * size], .08) for i in range(4)]
    thumb = S.path([at_(.5 * s, .0, -.05), at_(.78 * s, .28, -.12), at_(.76 * s, .55, -.2)], [.24 * size, .22 * size, .17 * size], .08)
    return S.join(S.join(*fingers, k=.05), thumb, B(at_(0, .05, 0), .56 * size), k=.12)


def baby_fore(s):
    form = S.join(P([(s * 3.0, -.3, 3.3), (s * 2.95, -.95, 2.95), (s * 2.5, -1.7, 2.95)], [.88, .84, .62], .3), baby_hand((s * 2.2, -2.15, 2.95), s, (-s * .55, -.75, -.28), (0, -.25, 1), 1.0), k=.14)
    mass(form, SKIN, 450, fine=84)
    hit = S.touch(form, (s * 2.6, -4, 3.2), (0, 1, 0), 6)
    for a, z in ((0, 0), (.25, -.15), (.1, .2)):
        ball((s * (3.3 + a), -1.0, 3.35 + z), (.09, .06, .07), ROSY, n=5)


def baby_leg(s):
    hose([(s * 1.45, -.2, 1.45), (s * 2.3, -.75, 1.42), (s * 2.75, -1.6, 1.4), (s * 2.55, -2.5, 1.36)], [1.25, 1.4, 1.36, 1.1], STRIPED, lambda i, j: (j + 1) // 2 % 2, 16, 2, .95, ends=(.8, .4), ref=(0, 0, 1))
    sock_ring((s * 2.47, -2.72, 1.4), (s * -.2, -1, -.02), 1.0, LINEN, .22, 5, 16)
    c = Vector((s * 2.45, -3.1, 1.34))
    foot = S.join(B(tuple(c + Vector((0, .1, -.5))), (.72, .62, .72)), B(tuple(c + Vector((s * .04, -.05, .38))), (.84, .5, .72)), R(tuple(c + Vector((0, .7, .05))), tuple(c), .78, .7), k=.3)
    toes = [B(tuple(c + Vector((s * x, -.16, z))), (r, r * 1.05, r * 1.05)) for x, z, r in ((-.56, 1.02, .36), (-.03, 1.18, .25), (.39, 1.08, .235), (.72, .86, .215), (.92, .56, .19))]
    mass(S.join(foot, S.join(*toes, k=.01), k=.05), SKIN, 500, fine=90)


BABY_ = part("Baby", {"Body": baby_body, "Head": baby_head, "Jaw": baby_dummy}, {"Arm": baby_arm, "Fore": baby_fore, "Leg": baby_leg})

# ---------------------------------------------------------------- the elephant

HIDE, HIDED, NAIL = "hide:scales", "hideD:scales", "hull:skin"
ELE = S.join(B((0, .2, 4.35), (2.45, 3.1, 2.2)), B((0, 1.9, 4.2), (2.2, 2.0, 2.0)), B((0, -1.9, 4.4), (1.9, 1.5, 1.9)), k=.6)
EHEAD = S.join(B((0, -3.0, 7.0), (1.75, 1.6, 1.95)), B((0, -3.35, 5.75), (1.85, 1.5, 1.35)), B((0, -4.0, 5.9), (1.15, 1.05, 1.3)), B((0, -2.0, 5.2), (1.5, 1.4, 1.4)), k=.6)
EH_C = (0, -3.1, 6.5)

SCRAPS = [(-40, 57, 27, 19, 1, 10), (-69, 8, 13, 22, 2, 8), (-62, -24, 5, 10, 6, 4), (38, 58, 25, 17, 3, -10), (70, 8, 12, 25, 4, -6), (160, 46, 16, 12, 7, 20)]


def flowers(form, c, a, h, size, seed):
    """Roses on a wallpaper that nobody would put up again."""
    r = random.Random(seed)
    for i in range(3):
        q = 2 * pi * i / 3 + r.random()
        lay(form, c, blob(a + size * .95 * sin(q), h + size * .95 * cos(q), size * .5, size * .3, 5, .1, i, math.degrees(-q) + 90), "pineL:paper" if i % 2 else "awning:paper", .07, 9, False)
    lay(form, c, blob(a, h, size * .8, size * .8, 7, .1, seed), "coral:paper", .085, 9, False)
    lay(form, c, blob(a + .5, h + .5, size * .42, size * .42, 5, .1, seed), "berry:paper", .1, 9, False)


def elephant_body():
    mass(ELE, HIDE, 720, fine=80)
    # the vest: over the back, open in front, torn where it met the last wall
    def over(a, y, lift=.1):
        d = Vector((sin(rad(a)), 0, cos(rad(a))))
        o = Vector((0, y, 4.5))
        return Vector(S.touch(ELE, tuple(o + d * 5), tuple(-d), 6)) + normal(ELE, S.touch(ELE, tuple(o + d * 5), tuple(-d), 6)) * lift
    ys, angs = [-3.0, -2.6, -1.75, -1.45, -.7, .1, .9, 1.5], [-126, -110, -97, -87, -66, -44, -22, 0, 22, 44, 66, 87, 97, 110, 126]
    r = random.Random(5)
    rows = []
    for i, a in enumerate(angs):
        row = []
        for j, y in enumerate(ys):
            b = a + (r.uniform(-7, 5) if i in (0, len(angs) - 1) else 0) * (1 if a > 0 else -1)
            if j < 2 and abs(a) >= 66:                                         # the front hangs down beside the head, over the shoulders
                q, low = (1 if a > 0 else -1), over(b, -1.75, .3)
                row.append(Vector((q * (1.3, 2.55)[j], (-3.42, -3.12)[j] - .06 * sin(a * .2), low.z - (.35, .1)[j] * (abs(a) > 90))))
                continue
            row.append(over(b, y + (.16 * sin(a * .2) if j == len(ys) - 1 else 0) + (.55 * max(0, abs(a) / 100 - .55) if j == 0 else 0), .1 + .05 * sin(a * .11 + y * 2.4) + max(0, abs(a) / 126 - .6) * (1.2 if j < 4 else .8)))
        rows.append(row)
    shine = lambda i, j: 1 if i in (2, 11) or j in (2, 5) else 0
    sheet(rows[::-1], .12, ["yellow:cloth", "steel:cloth"], "bus:cloth", "gunmetal:cloth", shine, 60)
    for e in (0, -1):
        cord([r_[e] for r_ in rows], .075, "ink:cloth", 4)
    for k, (i, j) in enumerate(((0, 0), (-1, 0))):
        p = rows[i][1] + Vector((0, 0, .35))
        with toward(p + normal(ELE, p) * .03, normal(ELE, p)):
            lathe([(.13, 0), (.13, .05), (.08, .08), (0, .08)], "brass:metal", n=8)
    for s in SIDES:                                                            # a pocket on each side
        grid = [[over(s * (62 + 20 * t), -.6 + .7 * u_, .3) for u_ in (0, .5, 1)] for t in (0, .5, 1)]
        sheet(grid[::s], .08, "bus:cloth")
    cord([(0, 3.8, 5.3), (0, 4.25, 4.7), (.15, 4.35, 3.7), (.3, 4.3, 2.9)], [.24, .17, .12, .1], HIDE, 7, 2)
    ball((.3, 4.3, 2.95), (.15, .15, .17), "hideD:fur", n=7)
    for i in range(5):
        tuft((.3 + .05 * (i - 2), 4.3, 3.0), (180, (i - 2) * 14, i * 40), .75, .13, "hideD:fur", .2, 4)


def elephant_head():
    mass(EHEAD, HIDE, 780, fine=84)
    y = partial(front, EHEAD)
    for s in SIDES:
        # the ear: a big bent leaf with a scalloped rim
        inner = [(1.3, 8.0), (1.5, 7.6), (1.65, 7.0), (1.7, 6.4), (1.66, 5.8), (1.5, 5.3)]
        outer = [(1.75, 8.35), (2.75, 8.72), (3.75, 8.1), (3.98, 6.9), (3.5, 5.75), (2.1, 4.75)]
        outer = [(x, z) for x, _, z in curve([(a, 0, b) for a, b in outer], 3)]
        inner = [(x, z) for x, _, z in curve([(a, 0, b) for a, b in inner], 3)]
        rows = []
        for t in (0, .4, .85, 1):
            row = []
            for i, (a, b) in enumerate(zip(inner, outer)):
                u_ = i / 15
                dent = -.13 * abs(cos(pi * i / 3)) ** 3 * t ** 4 * min(1, max(0, (u_ - .4) * 5))
                x, z = a[0] + (b[0] - a[0]) * (t + dent), a[1] + (b[1] - a[1]) * (t + dent)
                row.append((s * x, -2.75 + .95 * t ** 1.5 - .5 * sin(pi * t) * (1 - .4 * u_) + .1 * sin(i * 2.1) * t, z))
            rows.append(row)
        sheet(rows[::-s], [.34, .28, .18, .1][::-s], HIDE)
        ex, ez = s * 1.0, 6.85
        ey = y(ex, ez) + .2
        orb((ex, ey, ez), .52, (.16 - s * .06, .02), s * 20, .84, "trunk:eye", .56, .36, 10)
        cap((ex, ey, ez), .52, HIDED, s * 20, .86, -8 if s > 0 else -14, 1.08, 10)
        with at((ex, ey, ez), (0, 0, s * 20)):
            cord([(-.42, -.24, -.16), (-.18, -.42, -.42), (.18, -.42, -.42), (.46, -.22, -.14)], [.03, .07, .03], HIDE, 5)
        cord([(s * .6, y(s * .6, 7.66) - .07, 7.66), (s * .98, y(s * .98, 7.74) - .07, 7.78), (s * 1.38, y(s * 1.38, 7.5) - .05, 7.54)], [.05, .14, .05], "trunk:fur", 6, 2)
        # the smile runs up into the cheek
        pts = [around_at(EHEAD, EH_C, s * a, h)[0] for a, h in ((18, -42), (32, -34), (44, -20), (49, -6))]
        cord([Vector(p) for p in pts], [.07, .1, .08, .03], "trunkD:skin", 5, 2)
    for k, (a, h, w, t, seed, tilt) in enumerate(SCRAPS):
        lay(EHEAD, EH_C, ragged(a, h, w, t, seed, tilt), "shell:paper", .055, .45)
        for i in range(2 if k in (0, 2, 3) else 1):
            flowers(EHEAD, EH_C, a + (w * .3 if i else -w * .25), h + (t * .42 if i else -t * .4), 6 if t > 12 and w > 9 else 4.5, k * 7 + i)
    # the lock of the door it came through
    p = Vector((.2, y(.2, 7.45), 7.45))
    with toward(p, (.06, -1, .32)), at((0, 0, .0), (0, 0, 4)):
        plate([(.33 * a, .72 * b) for a, b in ((-1, -.8), (-.75, -1), (.75, -1), (1, -.8), (1, .8), (.75, 1), (.3, 1.06), (-.3, 1.06), (-.75, 1), (-1, .8))], .16, "brass:metal", (0, 0, .0), b=.04, seg=1)
        for q in (-1, 1):
            for w in (-1, 1):
                lathe([(.06, 0), (.04, .035), (0, .04)], "mustard:metal", (.22 * q, .6 * w, .15), n=6)
        lathe([(.1, 0), (0, .0)][::-1], "ink:rubber", (0, -.2, .168), n=10), plate([(-.05, -.5), (.05, -.5), (.03, -.2), (-.03, -.2)], .01, "ink:rubber", (0, 0, .16), b=0)
        lathe([(.2, .1), (.2, .2), (.12, .24), (.1, .5), (.13, .55)], "gold:metal", (0, .3, 0), n=10, angle=50)
        cord([(-.02, .3, .55), (.2, .3, .62), (.6, .31, .6), (.95, .28, .57), (1.08, .22, .55)], [.13, .13, .09, .12, .07], "gold:metal", 8, 2)
    for a, h, q in ((-42, 6, .12), (-38, 2, .07), (-46, 1, .08), (40, -2, .07), (12, -6, .06)):
        spot(EHEAD, EH_C, a, h, q, "brick:cloth", .2, .02, 6)


def elephant_trunk():
    path = curve([(0, -4.1, 5.9), (0, -5.0, 5.45), (.02, -5.65, 4.7), (.02, -5.85, 3.8), (-.08, -5.8, 3.0), (-.5, -5.88, 2.3), (-1.2, -5.98, 2.2), (-1.72, -6.05, 2.66), (-1.64, -6.1, 3.2)], 4)
    n = len(path)
    base = np.interp(np.linspace(0, 1, n), [0, .14, .3, .5, .68, .85, 1], [.9, .88, .82, .74, .62, .49, .42])
    hose(path, [float(b) * (1 + (.045 if i % 2 else -.02) * (i > 2)) for i, b in enumerate(base)], HIDE, None, 13, ends=(.9, .12), angle=50)
    p, d = Vector(path[-1]), (Vector(path[-1]) - Vector(path[-2])).normalized()
    with toward(p + d * .06, d):
        lathe([(.44, -.08), (.45, .04), (.34, .08), (.24, .0)], HIDE, n=12, angle=60), ball((0, 0, 0), (.27, .27, .03), "trunkD:skin", n=9)


def elephant_leg(s, y):
    form = S.join(P([(s * 1.45, y, 3.6), (s * 1.5, y, 2.2), (s * 1.5, y, 1.0)], [1.02, 1.0, .98], .3), B((s * 1.5, y - .06, .42), (1.2, 1.22, .62)), k=.35)
    creased = lambda p: form(p) + .07 * sum(np.exp(-((p[:, 2] - z - .08 * np.sin(p[:, 0] * 2 + p[:, 1])) / .09) ** 2) for z in (1.12, 1.5, 2.2))
    mass(inter(creased, plane((0, 0, .02), (0, 0, -1)), k=.05), HIDE, 370, fine=64)
    for a in (-52, -18, 18, 52):
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        ball(tuple(Vector((s * 1.5, y - .06, .3)) + d * 1.12), (.33, .2, .32), NAIL, (0, 0, a), n=8)


ELEPHANT = part("Elephant", {"Body": elephant_body, "Head": elephant_head, "Jaw": elephant_trunk}, {"Arm": lambda s: elephant_leg(s, -1.9), "Leg": lambda s: elephant_leg(s, 2.0)})

# ---------------------------------------------------------------- the troll

HUDE, DEEP, WARM, MOSS_ = "troll:skin", "trollD:skin", "trollL:skin", "trollM:moss"
TROLL = S.join(B((0, .1, 2.35), (2.5, 2.05, 2.3)), B((0, .15, 4.0), (2.3, 1.65, 1.35)), k=.9)
THEAD = S.join(B((0, -.55, 6.45), (1.3, 1.2, 1.2)), B((0, -.8, 5.5), (1.58, 1.35, 1.02)), k=.6)
T_MOUTH = lambda p: p[:, 2] - 5.28 - .3 * np.minimum(p[:, 0] ** 2, 2.2)
TH_C = (0, -.6, 6.1)


def parted(form, seam, hole=None, gap=.002):
    """A head that is cut along its mouth: (upper part, lower part). seam is 0 where the lips meet, hole is what stands open as modelled."""
    up, low = inter(form, lambda p: -seam(p) + gap, k=.05), inter(form, lambda p: seam(p) + gap, k=.05)
    return (S.cut(up, hole, k=.05), S.cut(low, hole, k=.05)) if hole else (up, low)


def toadstool(p, n, h, r, m="dune:food"):
    with toward(p, n):
        cord([(0, 0, -.1), (0, 0, h)], [r * .32, r * .24], "shell:food", 5)
        lathe([(0, h - .02), (r, h - .02), (r * .8, h + r * .5), (0, h + r * .8)], ["shell:food", m, m], n=8, angle=70)


def moss_on(form, spots, tris, seed=1, **k):
    """A cushion of moss on a form. spots: (point outside, direction towards the form, size)."""
    r, parts_ = random.Random(seed), []
    for p, way, size in spots:
        hit = S.touch(form, p, way, 9)
        if not hit:
            continue
        for _ in range(3):
            q = [hit[i] + r.uniform(-.55, .55) * size for i in range(3)]
            parts_.append(B(tuple(q), size * r.uniform(.5, .85)))
    shape = S.join(*parts_, k=.05)
    near = lambda p: np.maximum(S.rough(shape, .07, .2, seed)(p), form(p) - .2 + .06 * np.sin(p[:, 0] * 19) * np.sin(p[:, 1] * 17 + 1) * np.sin(p[:, 2] * 18))
    if not tris:
        return near
    mass(near, MOSS_, tris, **k)


def overgrown(form, m, tris, spots, seed=1, *zones, grow=None, **k):
    """A form with moss on it, all in one skin: nothing is hidden under anything. grow: what the moss lies on, if that is not the form itself."""
    green = moss_on(grow or form, spots, 0, seed)
    mass(lambda p: np.minimum(form(p), green(p)), m, tris, (lambda p: np.maximum(green(p), -form(p)) - .012, MOSS_), *zones, **k)


def look_in(a, h, r=6, c=(0, 0, 0)):
    d = Vector((cos(rad(h)) * sin(rad(a)), -cos(rad(h)) * cos(rad(a)), sin(rad(h))))
    return tuple(Vector(c) + d * r), tuple(-d)


def troll_body():
    folded = lambda p: TROLL(p) + .07 * np.exp(-((p[:, 2] - 3.35 - .22 * np.abs(p[:, 0])) / .1) ** 2) + .05 * np.exp(-((p[:, 2] - 2.0 + .12 * p[:, 0] ** 2) / .08) ** 2)
    c = (0, .15, 4.1)
    overgrown(inter(folded, plane((0, 0, .03), (0, 0, -1)), k=.1), HUDE, 800, [(*look_in(a, h, 6, c), q) for a, h, q in ((78, 48, .62), (104, 40, .62), (128, 42, .6), (152, 38, .6), (180, 36, .62), (-152, 38, .6), (-128, 42, .6), (-104, 40, .62), (-78, 48, .62), (60, 52, .5), (-60, 52, .5), (165, 10, .55), (-165, 8, .5), (180, -14, .5), (148, 14, .45), (66, 24, .46), (-66, 24, .46), (74, 10, .36), (-76, 8, .36), (120, 16, .5), (-125, 18, .5))], 3, fine=100)
    for a, h, hh, r in ((96, 50, .62, .3), (110, 42, .42, .25), (82, 44, .36, .22), (-118, 46, .3, .2), (170, 34, .5, .27)):
        p, way = look_in(a, h, 6, c)
        hit = Vector(S.touch(TROLL, p, way, 9))
        toadstool(hit + normal(TROLL, hit) * .12, normal(TROLL, hit) * .5 + Vector((0, 0, 1)), hh, r)
    for a, h, q in ((30, 8, .13), (-36, 2, .1), (22, -22, .1), (-20, -30, .12), (48, -8, .08), (-52, -14, .11)):
        spot(TROLL, (0, .1, 3.2), a, h, q, DEEP, .15, .015, 7)
    # the cash box on its rope
    with at((.05, -2.42, 2.95), (-6, 0, 0)):
        block((0, 0, 0), (1.5, .85, .8), "gunmetal:paint", .05)
        for x in (-.72, .72):
            block((x, 0, 0), (.14, .9, .86), "greyrockD:metal", .03)
        block((0, 0, .41), (1.58, .93, .12), "greyrockD:metal", .03)
        block((0, 0, .46), (1.3, .68, .06), "ink:paint", 0)
        for i in range(5):
            with at((-.46 + .23 * i, .1 * (-1) ** i, .52), (62, (i * 37) % 30 - 15, (i * 50) % 40 - 20)):
                lathe([(0, -.03), (.19, -.03), (.19, .03), (0, .03)], "gold:metal", n=7)
        block((0, -.45, .22), (.26, .06, .36), "brass:metal", .02), block((0, -.5, .12), (.1, .04, .12), "ink:metal", 0)
    left = curve([(-.72, -2.36, 3.35), (-1.0, -2.1, 3.95), (-1.35, -1.45, 4.75), (-1.35, -.2, 5.35), (-.7, .85, 5.45), (0, 1.1, 5.45)], 2)
    rope(left + [(-x, y, z) for x, y, z in left[-2::-1]], .11, "driftw:canvas", .55, 5)
    for s in SIDES:
        ball((s * .72 + .02, -2.38, 3.34), .16, "driftw:canvas", n=7)


def troll_head():
    up, _ = parted(THEAD, T_MOUTH)
    up = S.cut(up, T_OPEN, k=.05)
    overgrown(up, HUDE, 820, [(*look_in(a, h, 6, TH_C), q) for a, h, q in ((62, 40, .4), (-66, 40, .36), (82, 26, .4), (-84, 26, .4), (110, 30, .5), (150, 30, .5), (180, 30, .5), (-150, 30, .5), (-110, 30, .5), (40, 62, .4), (-40, 62, .4), (20, 70, .4), (130, 0, .46), (160, 0, .46), (-160, 0, .46), (-130, 0, .46), (100, 6, .4), (-100, 6, .4))], 5, (lambda p: THEAD(p) + .15, "darkred:skin"), grow=THEAD, fine=100)
    y = partial(front, THEAD)
    ball((0, y(0, 6.12) - .2, 6.06), (.58, .56, .46), "trollN:skin", n=12)
    for s in SIDES:
        ball((s * .44, y(.44, 6.0) - .02, 6.0), (.22, .22, .22), HUDE, n=8)
        ex, ez = s * .44, 6.62
        ey = y(ex, ez) + .12
        orb((ex, ey, ez), .33, (.42, .22), s * 10, .86, None, .46, .46, 9)
        cap((ex, ey, ez), .33, HUDE, s * 10, .9, -34, 1.08, 10)
        cord([(s * .12, y(s * .12, 6.98) - .05, 6.94), (s * .48, y(s * .48, 7.1) - .07, 7.13 + .08 * s), (s * .9, y(s * .9, 6.86) - .02, 6.84)], [.09, .15, .08], "trunkD:fur", 6, 2)
        # ears like open hands
        with at((s * 1.2, -.35, 6.35), (0, s * -14, s * 12)):
            rows = []
            for t, w in ((0, .42), (.35, .62), (.7, .4), (1, .05)):
                rows.append([(s * (.0 + 1.25 * t), -.22 * (1 - q * q) * -1 - .12 * t, .1 + .5 * t + q * w) for q in (-1, -.4, .4, 1)])
            sheet(rows[::-s], [.2, .18, .14, .08][::-s], [HUDE, "coral2:skin"], HUDE, HUDE, lambda i, j: 1 if j == 1 else 0)
        pts = [around_at(THEAD, (0, -.7, 5.7), s * a, h)[0] for a, h in ((58, 6), (62, 14), (60, 22))]
        cord([Vector(p) for p in pts], [.03, .08, .03], DEEP, 5)
    # a cap from the railway, two sizes too small
    with at((-.42, -.5, 7.36), (-8, -17, -14), 1.12):
        lathe([(0, -.2), (.86, -.2), (.9, -.1), (.9, .26)], "hatblue:cloth", n=18, angle=50)
        lathe([(.9, .1), (.95, .12), (.95, .24), (.9, .26)], "mustard:cloth", n=18)
        lathe([(.9, .26), (1.16, .62), (1.2, .74), (1.1, .84), (0, .9)], "hatblue:cloth", n=18, angle=50)
        torus((0, 0, .74), 1.17, .05, "leatherL:cloth", n=18, k=4)
        rows = [[(r * sin(rad(a)), -r * cos(rad(a)) * (1 + .0 * r), .1 - d * cos(rad(a * .9))) for a in (-62, -40, -20, 0, 20, 40, 62)] for r, d in ((.88, .0), (1.15, .12), (1.36, .3))]
        sheet(rows[::-1], .07, "ink:leather")
        cord([(.96 * sin(rad(a)), -.96 * cos(rad(a)), .08) for a in range(-66, 67, 22)], .05, "gold:metal", 5)
        with at((0, -1.06, .52), (52, 0, 0)):
            block((0, 0, 0), (.62, .34, .08), "gold:metal", .03), block((0, 0, .045), (.44, .16, .03), "mustard:metal", 0)


T_MOUTH = lambda p: p[:, 2] - 4.96 - .62 * np.minimum(p[:, 0] ** 2, 1.4) + 1.3 * np.maximum(0, p[:, 1] + 1.45) + .9 * np.maximum(0, np.abs(p[:, 0]) - 1.15)
T_OPEN = lambda p: np.maximum(np.maximum(-T_MOUTH(p), p[:, 2] - 5.42 - .29 * p[:, 0] ** 2), np.maximum(p[:, 1] + 1.15, np.abs(p[:, 0]) - 1.3))


def troll_jaw():
    _, low = parted(THEAD, T_MOUTH)
    mass(low, HUDE, 300, (lambda p: THEAD(p) + .15, "darkred:skin"), fine=74)
    zs = lambda x: 4.96 + .62 * min(x * x, 1.4)
    spots_ = [(x, front(THEAD, x, zs(x))) for x in (-1.24, -.95, -.62, -.2, .2, .62, .95, 1.24)]
    cord([(x, y + .03, zs(x) - .03) for x, y in spots_], [.05] + [.1] * 6 + [.05], HUDE, 6)
    for s in SIDES:
        x = s * .74
        y = front(THEAD, x, zs(x)) + .14
        cord([(x, y, zs(x) - .1), (x + s * .03, y - .08, zs(x) + .2), (x - s * .02, y - .06, zs(x) + .5)], [.16, .14, .02], "bone:ceramic", 7, 2)
    for a, h, q in ((20, -36, .07), (-30, -30, .08), (6, -50, .06), (-12, -24, .05)):
        spot(THEAD, (0, -.7, 5.6), a, h, q, DEEP, .15, .015, 6)


def big_hand(c, s, way, up, size=1.0, lift=0):
    """Three thick fingers and a thumb. Gives the form and where the nails go: (point, way out)."""
    w, u_ = Vector(way).normalized(), Vector(up).normalized()
    u_ = (u_ - w * u_.dot(w)).normalized()
    a = w.cross(u_)
    at_ = lambda x, y, z: Vector(c) + (a * x + w * y + u_ * z) * size
    rows = [[at_(x, .35, 0), at_(x * 1.22, .85 - .1 * abs(x), .02), at_(x * 1.3, 1.22 - .12 * abs(x), -.16)] for x in (-.5, 0, .5)]
    rows.append([at_(.45 * s, -.1, -.05 - lift * .3), at_(.88 * s, .2 - lift * .2, -.16 - lift * .6), at_(1.02 * s, .58 - lift * .35, -.34 - lift)])
    form = S.join(B(tuple(at_(0, 0, 0)), .68 * size), *[S.path([tuple(p) for p in r], [.3 * size, .31 * size, .27 * size], .1) for r in rows], k=.1)
    return form, [(r[2], (r[2] - r[1]).normalized() * .45 + u_ * (.8)) for r in rows]


def nails(form, spots_, r, m="trollL:skin"):
    for p, d in spots_:
        d = Vector(d).normalized()
        hit = S.touch(form, tuple(p + d * 1.5), tuple(-d), 3)
        if hit:
            with toward(Vector(hit) - normal(form, hit) * r * .25, normal(form, hit)):
                ball((0, 0, 0), (r, r, r * .45), m, n=6)


def troll_arm(s):
    if s < 0:
        with posed("Troll", "ArmR"):
            overgrown(P([(-2.0, .05, 4.15), (-2.65, -.6, 4.1), (-3.05, -1.3, 3.87)], [1.05, .98, .86], .3), HUDE, 370, [((-3, 0, 9), (0, 0, -1), .4), ((-2.6, -.4, 9), (0, 0, -1), .36), ((-2.3, .3, 9), (0, 0, -1), .42), ((-5, .3, 4.4), (1, 0, 0), .4)], 8, lo=(-5, -4, 1), hi=(0, 2, 7), fine=66)
    else:
        form = P([(2.0, .05, 4.15), (2.7, -.05, 3.6), (3.0, -.3, 2.9)], [1.05, 1.04, .92], .3)
        overgrown(form, HUDE, 370, [((7, 0, 3.6), (-1, 0, 0), .42), ((3, 0, 9), (0, 0, -1), .42), ((6, 2, 4.0), (-1, -.4, 0), .4), ((7, -.6, 3.1), (-1, 0, 0), .34)], 9, fine=66)


def troll_fore(s):
    if s < 0:
        with posed("Troll", "ForeR"):
            hand, tips = big_hand((-3.5, -2.95, 3.72), -1, (-.5, -.85, .12), (.1, .1, -1), 1.15, .55)
            form = S.join(P([(-3.05, -1.3, 3.87), (-3.25, -1.95, 3.72), (-3.45, -2.7, 3.7)], [.84, .84, .62], .3), hand, k=.18)
            mass(form, HUDE, 470, lo=(-6, -6, 1), hi=(0, 1, 7), fine=84)
            nails(form, tips, .17)
            for p in ((-3.35, -2.75, 9), (-3.7, -3.2, 9)):                     # lines in the palm
                hit = Vector(S.touch(form, p, (0, 0, -1), 9))
                cord([Vector(S.touch(form, (hit.x - .32, hit.y + .1, 9), (0, 0, -1), 9)), hit, Vector(S.touch(form, (hit.x + .3, hit.y + .06, 9), (0, 0, -1), 9))], [.02, .045, .02], DEEP, 4)
    else:
        hand, tips = big_hand((2.05, -2.15, 2.68), 1, (-.62, -.62, -.38), (0, -.35, 1), 1.0)
        form = S.join(P([(3.0, -.3, 2.9), (3.05, -1.05, 2.75), (2.5, -1.75, 2.75)], [.9, .88, .66], .3), hand, k=.18)
        mass(form, HUDE, 450, fine=84)
        nails(form, tips, .16)


def troll_leg(s):
    limb_ = P([(s * 1.4, -.35, 1.4), (s * 2.35, -1.1, 1.52), (s * 2.45, -1.95, 1.35), (s * 1.5, -2.7, .95)], [1.3, 1.42, 1.25, .8], .35)
    c = Vector((s * 1.2, -3.1, .82))
    toes = [(c + Vector((s * x, -.42, z)), r) for x, z, r in ((-.5, .62, .36), (.0, .72, .28), (.42, .6, .26), (.76, .36, .23))]
    form = S.join(limb_, B(tuple(c), (.72, .72, .8)), S.join(*[B(tuple(p), (r, r * 1.15, r * 1.1)) for p, r in toes], k=.02), k=.16)
    form = inter(form, plane((0, 0, .03), (0, 0, -1)), k=.08)
    nails(form, [(p, (0, -1, .55)) for p, _ in toes], .15)
    knee = (s * 2.35, -1.3, 1.45)
    for a, h, w, t, seed in ((s * 62, 12, 30, 26, 1), (s * 100, 0, 17, 22, 2), (s * 30, -12, 12, 15, 3)):
        lay(form, knee, blob(a, h, w, t, 8, .14, seed), "mossrock:crag", .05, .8)
    overgrown(form, HUDE, 620, [(*look_in(s * a, h, 5, knee), q) for a, h, q in ((110, 52, .4), (60, 62, .38), (20, 56, .36), (150, 30, .42), (95, -28, .34), (-10, 40, .3))], 11 + s, fine=96)
    if s < 0:
        for a, h, hh in ((-116, 30, .36), (-98, 12, .3)):
            p, way = look_in(a, h, 5, knee)
            hit = Vector(S.touch(form, p, way, 9))
            toadstool(hit, normal(form, hit) + Vector((0, 0, .6)), hh, .22)


TROLL_ = part("Troll", {"Body": troll_body, "Head": troll_head, "Jaw": troll_jaw}, {"Arm": troll_arm, "Fore": troll_fore, "Leg": troll_leg})

# ---------------------------------------------------------------- the crab under the chest of drawers

SHELL, SHELLD, BELLY = "crab:skin", "crabD:skin", "crabL:skin"
CHEST, CHESTD = "drawers:paintwood", "drawersD:paintwood"
CRAB = S.join(B((0, -.1, 1.95), (2.35, 1.85, .95)), B((0, -1.05, 1.85), (1.55, 1.05, .9)), k=.4)
C_SMILE = lambda p: p[:, 2] - 1.72 - .2 * p[:, 0] ** 2
CX, CY0, CY1, CZ0, CZ1 = 2.55, -1.25, 1.95, 2.72, 6.9                         # the chest: half its width, front, back, from, to


def ring_pull(x, y, z):
    with at((x, y, z), UPRIGHT):
        lathe([(.17, 0), (.15, .05), (.06, .08), (.05, .14), (0, .15)], "brass:metal", n=8)
    torus((x, y - .12, z - .17), .18, .04, "brass:metal", (78, 0, 0), n=10, k=4)


def crab_body():
    bumpy = S.rough(CRAB, .025, .3, 4)
    mass(bumpy, SHELL, 620, (lambda p: np.maximum(C_SMILE(p), p[:, 1] + .2), BELLY), fine=80)
    pts = [(x, front(CRAB, x, 1.72 + .2 * x * x) - .01, 1.72 + .2 * x * x) for x in (-1.2, -.85, -.45, 0, .45, .85, 1.2)]
    cord(pts, [.03, .06, .06, .06, .06, .06, .03], "ink:rubber", 5)
    for s in SIDES:
        ball((s * 1.24, front(CRAB, 1.24, 2.05) + .08, 2.06), (.18, .16, .13), SHELL, n=7)
    for a, h, q in ((28, 26, .09), (-34, 24, .1), (50, 20, .1), (-52, 14, .07), (12, 32, .06), (-14, 30, .07)):
        spot(CRAB, (0, -.6, 1.9), a, h, q, BELLY, .2, .02, 6)
    mid = (CZ0 + CZ1) / 2
    # the carcass, open where one drawer has come out
    inner = dict(b=0)
    block((0, (.7 + CY1) / 2, mid), (2 * CX - .1, CY1 - .7, CZ1 - CZ0), "ink:wood", **inner)
    for z in (4.24, 5.55, 6.86):                                               # the frame between the drawers
        for x in (-1.25, 1.25):
            block((x, CY0 + .08, z), (2.4, .2, .28), CHESTD, **inner)
    for z in (3.5, 4.9, 6.2):
        for x in (-2.38, 0, 2.38):
            block((x, CY0 + .07, z), (.3, .2, 1.3), CHESTD, **inner)
    for c_, q in (((.06, -.2, 4.9), (.1, 1.9, 1.3)), ((2.34, -.2, 4.9), (.1, 1.9, 1.3)), ((1.2, -.2, 4.28), (2.3, 1.9, .1)), ((1.2, -.2, 5.52), (2.3, 1.9, .1))):
        block(c_, q, "ink:wood", **inner)
    for s in SIDES:                                                            # boards on both sides and behind
        for i in range(3):
            y0 = CY0 + .1 + (CY1 - CY0 - .15) * (i + .5) / 3
            block((s * (CX - .02), y0, mid), (.16, (CY1 - CY0 - .15) / 3 + .01, CZ1 - CZ0 - .1), CHEST, .035)
        for y in (CY0, CY1):
            block((s * (CX - .05), y + (.06 if y < 0 else -.06), mid), (.34, .34, CZ1 - CZ0), CHESTD, .05)
            for z in (CZ0 + .2, CZ1 - .2):                                     # iron on the corners
                block((s * (CX - .05), y + (.06 if y < 0 else -.06), z), (.42, .42, .34), "brass:rust", .04)
    for i in range(4):
        x = -CX + .2 + (2 * CX - .4) * (i + .5) / 4
        block((x, CY1, mid), ((2 * CX - .4) / 4 + .01, .12, CZ1 - CZ0 - .1), CHEST, .03)
    block((0, (CY0 + CY1) / 2, CZ1 + .14), (2 * CX + .6, CY1 - CY0 + .6, .3), CHEST, .1)
    block((0, (CY0 + CY1) / 2, CZ1 - .06), (2 * CX + .3, CY1 - CY0 + .3, .16), CHESTD, .05)
    block((0, (CY0 + CY1) / 2, CZ0), (2 * CX + .34, CY1 - CY0 + .34, .34), CHESTD, .08)
    r = random.Random(12)                                                      # bare wood where the paint has gone
    for s, y, z, q in ((-1, -.7, 6.1, .3), (-1, .5, 5.2, .34), (-1, -.5, 3.9, .38), (-1, 1.3, 3.4, .24), (1, -.6, 5.6, .3), (1, .7, 4.2, .36), (1, -.3, 3.3, .26), (1, 1.4, 6.2, .24)):
        k = 9
        ring = [Vector((s * (CX + .068), y + q * sin(2 * pi * i / k) * r.uniform(.45, 1.1) * .6, z + q * cos(2 * pi * i / k) * r.uniform(.6, 1.2))) for i in range(k)]
        mesh([ring[::-s]], "driftw:wood")
    for x, y, z, q in ((-2.0, 0, 6.48, .2), (-.3, 0, 4.6, .18), (.35, 0, 6.5, .17), (2.05, 0, 5.95, .18), (-2.02, 0, 3.3, .2), (-.35, 0, 5.18, .15), (1.9, 0, 3.3, .2)):
        ring = [Vector((x + q * cos(2 * pi * i / 8) * r.uniform(.6, 1.2), CY0 - .175, z + q * .6 * sin(2 * pi * i / 8) * r.uniform(.5, 1.1))) for i in range(8)]
        mesh([ring], "driftw:wood")
    for x in (-1.2, 1.2):
        for z in (3.58, 4.9, 6.2):
            if x > 0 and z == 4.9:
                continue
            block((x, CY0 - .03, z), (2.16, .2, 1.1), CHEST, .07)
            block((x, CY0 - .12, z), (1.86, .1, .82), CHESTD, .04)
            ring_pull(x, CY0 - .17, z + .08)


def crab_eyes():
    for s in SIDES:
        y = -2.05
        c = Vector((s * .68, y, 3.35))
        cord([(s * .5, -1.5, 2.3), (s * .55, -1.85, 2.65), (s * .66, y + .08, 3.0)], [.27, .2, .24], SHELL, 7, 2)
        ball(tuple(c + Vector((0, .07, 0))), (.62, .5, .62), SHELL, n=12)
        orb(tuple(c + Vector((0, -.1, 0))), .53, (-.28 if s > 0 else .3, .24), s * 6, .84, "trunk:eye", .6, .42, 11)
        with toward(c + Vector((0, -.2, 0)), (s * .1, -1, .0)):
            torus((0, 0, 0), .53, .1, SHELL, n=14, k=5)


def crab_drawer():
    x, z, y = 1.2, 4.9, -2.05
    for s in SIDES:
        block((x + s * .98, y + .95, z), (.12, 1.9, .92), "oldwood:wood", .03)
    block((x, y + .95, z - .44), (1.9, 1.9, .1), "oldwood:wood", 0)
    block((x, y + 1.86, z), (1.9, .1, .9), "oldwood:wood", 0)
    block((x, y, z), (2.2, .2, 1.1), CHEST, .07)
    block((x, y - .09, z), (1.86, .1, .82), CHESTD, .04)
    ring_pull(x - .25, y - .14, z + .08)
    # the left sock, over the edge
    sx, top = x + .66, z + .57
    line = [((0, .5, -.5), .24), ((0, .28, -.05), .24), ((0, .05, .07), .25), ((.0, -.2, .02), .25), ((.01, -.27, -.35), .25), ((.03, -.27, -.85), .24), ((.04, -.28, -1.1), .24), ((.05, -.28, -1.24), .24), ((.06, -.28, -1.38), .24), ((.07, -.28, -1.52), .25), ((.1, -.3, -1.85), .28), ((.24, -.31, -2.12), .27), ((.42, -.31, -2.34), .17)]
    rows = [[(sx + p[0] + w * r, y + p[1] - (.07 if abs(w) < .9 else 0) * (1 if i > 2 else 0), top + p[2] - .1 * w * (i > 10)) for w in (-1, -.5, .0, .5, 1)] for i, (p, r) in enumerate(line)]
    mats = ["cream:cloth", "denim:cloth"]
    sheet(rows[::-1], .13, mats, None, None, lambda i, j: 1 if i in (0, 1, 3, 5) else 0)
    ball((x - .5, y + .6, z + .25), (.4, .35, .3), "denim:cloth", n=8), ball((x - .05, y + .9, z + .2), (.45, .35, .3), "coral2:cloth", n=8)


def crab_arm(s):
    for (a, b), r in ((((s * 1.75, -.9, 2.1), (s * 2.5, -1.35, 2.5)), (.5, .62)), (((s * 2.5, -1.4, 2.5), (s * 3.15, -2.1, 2.45)), (.56, .68))):
        hose([a, tuple((Vector(a) + Vector(b)) / 2 + Vector((0, 0, .06))), b], [r[0], sum(r) / 2 * 1.05, r[1]], [SHELL], None, 10, ends=(.6, .6))


def claw(s):
    """The palm with its fixed finger, and the thumb over it."""
    q = 1.12 if s < 0 else .95
    c = Vector((s * 3.2, -2.75, 1.62))
    at_ = lambda x, y, z: tuple(c + Vector((s * x, y, z)) * q)
    palm = S.join(B(at_(.12, .1, .0), (1.25 * q, .95 * q, 1.45 * q)), P([at_(.1, -.3, -.75), at_(-.75, -.85, -1.0), at_(-1.5, -1.25, -.82), at_(-1.78, -1.38, -.6)], [.75 * q, .55 * q, .3 * q, .1 * q], .2), k=.35)
    teeth = S.join(*[B(at_(-.5 - .32 * i, -.72 - .2 * i, -.52 - .05 * i), (.17 - .03 * i) * q) for i in range(4)], k=.02)
    thumb = S.join(P([at_(-.35, -.5, .78), at_(-1.0, -.95, .72), at_(-1.5, -1.25, .3), at_(-1.66, -1.36, -.28)], [.6 * q, .52 * q, .36 * q, .1 * q], .15), k=.05)
    hand = inter(S.join(palm, teeth, k=.06), plane((0, 0, .03), (0, 0, -1)), k=.05)
    mass(S.rough(S.cut(hand, lambda p: thumb(p) - .02, k=.04), .03, .3, 7), SHELL, 620, (lambda p: p[:, 2] - .95 + .35 * (p[:, 0] * s - 2.6) + .1 * np.sin(p[:, 1] * 5 + p[:, 0] * 3), BELLY), fine=84)
    mass(S.rough(thumb, .02, .3, 8), SHELLD, 260, (lambda p: S.smin(p[:, 2] - 1.28, p[:, 2] - 1.28, .01), BELLY), fine=60)
    for a, h, r in ((20, 20, .11), (-15, 34, .1), (48, 4, .1), (5, -4, .08), (34, 42, .09), (65, 30, .1)):
        spot(palm, at_(.1, .1, .1), s * a, h, r, BELLY, .2, .02, 6)


def crab_legs(s):
    """Three legs on each side that walk as one."""
    for y, out, r in ((-.55, 3.75, 1.0), (.55, 4.05, 1.05), (1.6, 3.7, .95)):
        y2 = y * 1.35 + .1
        k = Vector((s * (out - .75), y2, 2.35))
        hose([(s * 1.75, y * .8, 1.95), tuple((Vector((s * 1.75, y * .8, 1.95)) + k) / 2 + Vector((0, 0, .12))), tuple(k)], [.36 * r, .44 * r, .4 * r], [SHELL], None, 8, ends=(0, .7))
        hose([tuple(k + Vector((s * .02, 0, .05))), (s * (out - .1), y2 + .05, 1.9), (s * (out + .12), y2 + .05, 1.25)], [.34 * r, .42 * r, .32 * r], [SHELL], None, 8, ends=(.5, .5))
        hose([(s * (out + .1), y2 + .05, 1.38), (s * (out + .18), y2 + .05, .8), (s * (out + .02), y2 + .02, .3), (s * (out - .1), y2, .04)], [.28 * r, .29 * r, .17 * r, .04], [SHELLD], None, 7, ends=(.4, 0))


GIANTCRAB = part("GiantCrab", {"Body": crab_body, "Head": crab_eyes, "Jaw": crab_drawer}, {"Arm": crab_arm, "Fore": claw, "Leg": crab_legs})

MODELS_A = {**BABY_, **ELEPHANT, **TROLL_, **GIANTCRAB}

if __name__ == "__main__":
    build(MODELS_A)
