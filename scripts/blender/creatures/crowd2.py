"""Two monsters with their own concept pictures: the brainrot, half croissant and half trainer, and the goose that works here.

The joints of the brainrot are the row Brainrot in src/run/shared/CrowdArt.luau, those of the goose are GOOSE below. Feet on z 0, front towards -Y.
Usage: ../boss_desk/make.sh build ../creatures/crowd2.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../materials"))
import pastry

S.kit.FAMILIES += ("pastry", "horn", "crumb")

SIDES = (-1, 1)
B, P, R = S.ball, S.path, S.rod
unit = lambda v: Vector(v).normalized()


def solid(form, m, tris, *zones, pad=.2, fine=88):
    """clay() that finds its own room, also for tall bodies. zones are (form, material), the first one counts."""
    g = np.stack(np.meshgrid(np.arange(-5, 5, .17, dtype=np.float32), np.arange(-5, 6, .17, dtype=np.float32), np.arange(-.4, 10.6, .17, dtype=np.float32), indexing="ij"), -1).reshape(-1, 3)
    q = g[form(g) < .1]
    clay(form, tuple(map(float, q.min(0) - pad)), tuple(map(float, q.max(0) + pad)), m, tris, tones(*zones) if zones else None, [f for f, _ in zones], fine)


def petal(mid, side, up, wide, thick, m, angle=70):
    """A thick feather or flake along the points mid. side and up are directions (one, or one per point), wide the half widths."""
    n = len(mid)
    side, up = side if isinstance(side, list) else [side] * n, up if isinstance(up, list) else [up] * n
    bm, rows = bmesh.new(), []
    for k, (q, a, u, w) in enumerate(zip(mid, side, up, wide)):
        q, a, u, t = Vector(q), Vector(a), Vector(u), thick * (1 if k < n - 1 else .6)
        rows.append([bm.verts.new(q + a * w - u * t * .25), bm.verts.new(q + u * t * .6), bm.verts.new(q - a * w - u * t * .25), bm.verts.new(q - u * t * .5)])
    for a, b in zip(rows, rows[1:]):
        for i in range(4):
            bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)


ROUND = ((0, .66), (.5, 1), (.85, .8), (1, .32))                    # a broad feather with a round tip


def plume(form, at_, way, flow, long, wide, m, thick=.12, stand=14, bend=.12, sunk=.06):
    """One feather on a form. It grows where a ray at_ + way meets the form and lies along flow, its tip stands off a little."""
    hit = S.touch(form, at_, way, 9)
    if not hit:
        return
    n = normal(form, hit)
    d = Vector(flow(Vector(hit)) if callable(flow) else flow)
    d = (d - n * d.dot(n)).normalized()
    side, d2 = n.cross(d).normalized(), (d * cos(rad(stand)) + n * sin(rad(stand))).normalized()
    root = Vector(hit) - n * sunk
    mid = [root + d2 * long * t - n * bend * long * t * t for t, _ in ROUND]
    petal(mid, side, n, [w * wide for _, w in ROUND], thick, m)


def strap(form, spots, wide, m, lift=.045, thick=.07, middle=(0, 0)):
    """A flat band laid on a form through (angle, height), 0 degrees is in front."""
    pts, ns = [], []
    for a, z in spots:
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        c = Vector((middle[0], middle[1], z))
        hit = S.touch(form, tuple(c + d * 4), tuple(-d), 4)
        pts.append(Vector(hit)), ns.append(normal(form, hit))
    rows = [[], [], []]
    for i, (p, n) in enumerate(zip(pts, ns)):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        across = t.cross(n).normalized()
        for row, w in zip(rows, (-.5, 0, .5)):
            row.append(tuple(p + n * lift + across * w * wide))
    if Vector(rows[2][0]).z < Vector(rows[0][0]).z:
        rows.reverse()
    a, b = np.gradient(np.array(rows), axis=0)[1, 0], np.gradient(np.array(rows), axis=1)[1, 0]
    if Vector(np.cross(b, a)).dot(ns[0]) < 0:
        rows.reverse()
    sheet(rows, thick, m, None, None, None, 60)
    return pts, ns


# ---------------------------------------------------------------- the brainrot: half croissant, half trainer, all nonsense

GLAZE, CRUST_, DOUGH, BURNT = "autumn:ceramic", "dune:food", "straw:food", "trunk:ceramic"
BEAK, LACE = "dune:skin", "bus:cloth"
GOLD, FOLD, RIM, FLAKY = "straw:ceramic", "dune:ceramic", "autumn:ceramic", "shell:food"          # the rolled dough


CENTRE = Vector((0, .03, 3.42))
BANDS = (0, 40, 68, 95, 122, 150, 180)                                    # where the bands of the belly end, in degrees from the top, in front and behind


def layers(place, edges, cols, amp, tip=None, shut=False):
    """Bands of rolled dough that lie over each other. place(u, c) gives a point and the way out of it, u runs across the bands from edge to edge and c along
    them. Every band comes out from under the one before and ends in a dark rim that stands out.
    From tip on all is dark. shut: the last band has no rim, because it meets its mirror image."""
    us = []
    for a, b in zip(edges, edges[1:]):
        us += [(a + (b - a) * t, h, m) for t, h, m in ((0, 0, FOLD), (.42, .72, GOLD), (.89, 1, RIM), (.985, .9, RIM))]
    if shut:
        us = us[:-2] + [(edges[-1], .72, GOLD)]
    else:
        us.append((edges[-1], 0, RIM))
    bm, rows, outs = bmesh.new(), [], {}
    for u, h, _ in us:
        row = []
        for c in cols:
            p, out = place(u, c)
            row.append(bm.verts.new(p + out * h * amp(u, c)))
            outs[row[-1]] = out
        rows.append(row)
    mats = [GOLD, FOLD, RIM]
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(len(cols) - 1):
            fa = bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
            fa.material_index = 2 if tip is not None and us[j][0] >= tip else mats.index(us[j][2])
    bm.normal_update()
    if sum(fa.normal.dot(outs[fa.verts[0]]) * fa.calc_area() for fa in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
    emit(bm, mats, 48)


LOAF = S.join(B((0, .05, 3.35), (1.52, 1.3, 1.5)), P([(0, .02, 4.2), (0, .03, 4.95)], [.98, .7]), k=.7)
thick_ = lambda u, c: .21 * max(.12, cos(rad(c))) ** .6


def on_loaf(way):
    """The belly seen from the line between the arms: u degrees from the top, c degrees towards the arms. The bands run from arm to arm."""
    def place(u, c):
        q = rad(u + 1.6 * sin(rad(c * 3 + u * 2)) * sin(rad(u)))
        d = Vector((sin(rad(c)), -way * cos(rad(c)) * sin(q), cos(rad(c)) * cos(q)))
        hit = S.touch(LOAF, tuple(CENTRE + d * 3.2), tuple(-d), 3.2)
        return Vector(hit), normal(LOAF, hit)
    return place


def flaky(place, amp, u, c0, c1, wide=1.5, n=6):
    """A light line of flakes painted along a band. It lies on the flat part of the band, u is given with its height."""
    (u, h), rows = u, [[], []]
    for i in range(n + 1):
        t = i / n
        c, w = c0 + (c1 - c0) * t, wide * (.12 + sin(pi * t) * (.9 + .25 * (i % 2)))
        for row, q in zip(rows, (-1, 1)):
            p, out = place(u + q * w, c)
            row.append(p + out * (h * amp(u, c) + .028))
    p, out = place(u, (c0 + c1) / 2)
    bm = bmesh.new()
    lo, hi = [[bm.verts.new(q) for q in row] for row in rows]
    for i in range(n):
        bm.faces.new((lo[i], lo[i + 1], hi[i + 1], hi[i]))
    bm.normal_update()
    if sum(fa.normal.dot(out) for fa in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, FLAKY, 80)


ROLL = lambda p: LOAF(p) - .15                                                                                         # what lies on it touches the crests


def flake(form, at_, way, flow, long, wide, m):
    global ROUND
    keep, ROUND = ROUND, ((0, .5), (.35, 1), (.7, .62), (1, .08))
    plume(form, at_, way, flow, long * 1.25, wide * 1.1, m, .06, 17, -.1, .04)
    ROUND = keep


def wound(place, seams, cols, high, m):
    """One skin of dough wound around a body. place(s, c) gives a point and the way out of it, s counts the bands and c runs along them. Every band
    swells slowly and drops steeply onto the next one. seams: the first and the last s."""
    us = [(k + f, h) for k in range(*seams) for f, h in ((.03, 0), (.3, .62), (.62, 1), (.9, .86))] + [(seams[1] + .03, 0)]
    bm, rows, outs = bmesh.new(), [], {}
    for u, h in us:
        row = []
        for c in cols:
            p, out = place(u, c)
            row.append(bm.verts.new(p + out * h * high(u, c)))
            outs[row[-1]] = out
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for i in range(len(cols) - 1):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    bm.normal_update()
    if sum(fa.normal.dot(outs[fa.verts[0]]) * fa.calc_area() for fa in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
    emit(bm, m, 50)


def on_belly(s, c):
    """The opposite of pastry.belly: band s, c degrees towards the arms."""
    q = 2 * pi * (s - c / pastry.SLANT) / pastry.TURNS
    d = Vector((sin(rad(c)), -cos(rad(c)) * cos(q), cos(rad(c)) * sin(q)))
    hit = S.touch(LOAF, tuple(CENTRE + d * 3.2), tuple(-d), 3.2)
    return Vector(hit), normal(LOAF, hit)


def rot_body():
    wound(on_belly, (0, pastry.TURNS), [-84 + 168 * i / 18 for i in range(19)], lambda u, c: .15 * max(.1, cos(rad(c))) ** .5, "dune:pastry")
    for s, c, l in ((.62, -30, .5), (1.7, 22, .42), (2.6, -12, .5), (3.66, 34, .45), (4.6, -36, .5), (5.6, 8, .42), (.7, 40, .36), (5.5, -44, .4)):      # what is about to fall off
        p, out = on_belly(s, c)
        q, _ = on_belly(s + .2, c + 14)
        flake(LOAF, tuple(p + out * 2), tuple(-out), tuple(q - p), l, .15, "dune:crumb")
    path_ = [(180, 4.98), (150, 4.97), (120, 4.94), (90, 4.9), (66, 4.82), (45, 4.7), (27, 4.52), (2, 4.2)]
    for s in SIDES:
        strap(ROLL, [(s * a, z) for a, z in path_], .17, "royal:cloth", .06)
    y = front(ROLL, 0, 4.25) - .11
    with at((0, y, 4.26), (6, 0, 0)):
        rbox((0, 0, -.12), (.2, .1, .22), "royal:cloth", .03, .02, seg=1), rbox((0, -.02, -.34), (.24, .15, .24), "ink:plastic", .05, .03, seg=1), rbox((0, 0, -.5), (.13, .1, .18), "royal:cloth", .03, .02, seg=1)
        torus((0, -.01, -.58), .07, .022, "steel:alloy", UPRIGHT, 10, 4)
    y = min(front(ROLL, x, z) for x in (-.3, 0, .3) for z in (3.55, 3.1, 2.75)) - .08
    with at((0, y, 3.24), (0, 0, 0)):                                                                                       # a clear pocket with an empty card
        rbox((0, 0, -.37), (.7, .075, .76), "steel:plastic", .08, .03, seg=1), rbox((0, -.035, -.31), (.52, .03, .54), "shell:paper", .03, .01, seg=1)
        box((0, -.035, .3), (.2, .03, .06), "stoneD:plastic", 0), box((0, .02, .42), (.07, .03, .16), "steel:alloy", .01, seg=1)


def rot_arm(s):
    pts = [Vector((s * x, -z, y)) for x, y, z in map(tuple, pastry.CURVE.tolist())]
    P_, T, X = frames(pts)
    radii = np.interp(np.linspace(0, 1, len(pts)), (0, .2, .4, .6, .8, .93, 1), (.55, .73, .68, .5, .34, .17, .015))

    def place(a, v):
        i = min(int(v), len(pts) - 2)
        t = v - i
        p, w, x = P_[i].lerp(P_[i + 1], t), T[i].lerp(T[i + 1], t).normalized(), X[i].lerp(X[i + 1], t)
        x = (x - w * x.dot(w)).normalized()
        out = x * cos(a) + w.cross(x) * sin(a)
        return p + out * float(np.interp(v, range(len(pts)), radii)), out
    n = len(pts) - 1

    def ring(u, a):
        long = u / pastry.HORN
        for _ in range(3):                                          # the opposite of pastry.horn
            p, out = place(a, min(max(long, 0), .9999) * n)
            long = (u - .28 * sin(math.atan2(out.z, -out.y) + .6) * min(max(1 - long, 0), 1)) / pastry.HORN
        return p, out
    wound(ring, (0, 5), [2 * pi * i / 12 for i in range(13)], lambda u, a: .13 * min(1, (pastry.HORN - u) / pastry.HORN * 1.6), "dune:horn")


FACE = S.join(B((0, .06, 5.78), (.74, .74, .8)), P([(0, .06, 4.6), (0, .06, 5.2)], [.6, .7]), k=.4)
MOUTH_ = B((0, -.72, 5.52), (.4, .5, .3))


def rot_head():
    form = S.cut(FACE, MOUTH_, k=.06)
    solid(form, "dune:crumb", 560, (lambda p: MOUTH_(p) - .02, "darkred:skin"), fine=84)
    for a, z, l in [(i * 40 + 20, 5.32 + .05 * (i % 2), .42) for i in range(9)] + [(i * 45 + 45, 5.78 + .06 * (i % 2), .42) for i in range(7)]:
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        flake(form, tuple(Vector((0, 0, z)) + d * 3), tuple(-d), (0, 0, -1), l, .22, "dune:crumb")
    bill = S.join(B((0, -.72, 5.92), (.42, .3, .17)), P([(0, -.72, 5.97), (0, -1.08, 6.0), (0, -1.34, 5.93)], [.22, .16, .07], .15), k=.14)
    bill = inter(bill, plane((0, -1, 5.79), (0, .08, -1)), k=.05)
    solid(bill, BEAK, 200, (plane((0, -1, 5.808), (0, .08, 1)), "darkred:skin"), fine=66)
    for s in SIDES:
        ball((s * .1, -1.0, 6.14), (.03, .05, .02), "darkred:skin", n=5)
    rbox((.12, -1.2, 5.64), (.15, .09, .2), "gold:alloy", .035, .02, (4, 0, 0), 2, 1)
    for s in SIDES:
        with at((s * .4, -.56, 6.14)):
            gaze((0, 0, 0), .345, (.16 - s * .06, -.12), s * 20, .82, .44, "ceramic:eye", "ink", 9)
            with at((0, 0, 0), (0, 0, s * 20)):
                with at((0, 0, 0), (-13, s * 6, 0), (.38, .335, .385)):
                    lathe([(.94, .06), (1.05, .0), (1.05, .16), (.82, .6), (.48, .88), (0, 1.0)], "brick:skin", n=12, angle=80)
            with at((0, 0, 0), (0, 0, s * 20)):                                                                              # the bag under the eye
                sweep([(q * .3, -.2 + abs(q) * .12, -.2 + .1 * q * q) for q in (-1, 0, 1)], [.03, .07, .03], "brick:skin", 5)
        up, x = Vector((0, -.75, .66)), Vector((1, 0, 0))
        for (a, b, c, e), w, m in ((((.12, -.98, 5.86), (.5, -1.0, 5.68), (.9, -.8, 5.64), (1.2, -.62, 5.98)), .12, "straw:hay"), (((.16, -.94, 5.8), (.44, -.98, 5.52), (.78, -.82, 5.38), (1.06, -.66, 5.46)), .11, "cream:hay"), (((.3, -.86, 5.9), (.66, -.84, 5.8), (.98, -.62, 5.84), (1.16, -.46, 6.18)), .11, "dune:hay")):
            mid = [Vector(q) for q in curve([(s * q[0], q[1], q[2]) for q in (a, b, c, e)], 2)]
            n = len(mid)
            way = [(mid[min(i + 1, n - 1)] - mid[max(i - 1, 0)]).normalized() for i in range(n)]
            petal(mid, [Vector((s * .35, -.85, .4)).normalized().cross(t).normalized() for t in way], [t.cross(Vector((s * .35, -.85, .4)).normalized().cross(t)).normalized() * s ** 2 for t in way], [w * v for v in np.interp(np.linspace(0, 1, n), (0, .25, .6, .85, 1), (.55, 1, .95, .6, .12))], .13, m)
        petal(curve([(s * .1, -.72, 6.42), (s * .38, -.74, 6.55), (s * .72, -.45, 6.42)], 2), Vector((0, .5, .86)), Vector((0, -.86, .5)), [.05, .11, .13, .1, .03], .09, CRUST_)
    with at((-.13, .33, 6.36), (-20, -14, 0)):                                                                              # the lid of a coffee to go
        lathe([(0, 0), (.5, 0), (.55, .03), (.56, .09), (.48, .13), (.43, .33), (.4, .38), (.34, .37), (.33, .31), (0, .31)], "hull:plastic", n=14, angle=50)
        ball((.0, -.2, .315), (.1, .05, .02), "ink:plastic", n=8), rbox((0, .1, .3), (.3, .16, .04), "hull:plastic", .06, .015, seg=2, bseg=1)


def rot_jaw():
    """Shut as modelled, the game opens it."""
    low = S.join(B((0, -.72, 5.36), (.42, .42, .3)), P([(0, -.8, 5.42), (0, -1.12, 5.5)], [.3, .17], .15), k=.15)
    bowl = S.cut(inter(low, plane((0, -1, 5.62), (0, -.1, 1)), k=.05), B((0, -.7, 5.66), (.31, .5, .2)), k=.04)
    solid(bowl, BEAK, 210, (lambda p: B((0, -.7, 5.66), (.31, .5, .2))(p) - .02, "darkred:skin"), fine=70)
    with at((0, -.8, 5.52), (-6, 0, 0)):
        ball((0, 0, 0), (.21, .3, .08), "pink:skin", n=11)


def rot_leg(s):
    rows = []
    for k in range(5):
        z = .78 + .28 * k
        rows += [(.17, z), (.24, z + .07), (.23, z + .2)]
    lathe([(0, .78)] + rows[1:] + [(0, 2.18)], "coral:skin", (s * .65, .04, 0), n=8, angle=50)


def rot_shin(s):
    x = s * .68
    boot = S.join(P([(x, .2, 1.34), (x, .22, .6)], [.42, .47], .1), B((x, -.88, .42), (.5, .66, .44)), P([(x, .1, .62), (x, -.75, .48)], [.48, .42], .2), k=.22)
    boot = S.cut(inter(boot, plane((0, 0, 1.52), (0, -.16, 1)), plane((0, 0, .2), (0, 0, -1)), k=.06), P([(x, .14, 1.8), (x, .14, .95)], [.33, .28], .1), k=.05)
    hole = lambda p: P([(x, .14, 1.8), (x, .14, .9)], [.34, .3], .1)(p) - .012
    side = lambda p: np.abs(p[:, 0] - x)
    toe = lambda p: np.maximum(p[:, 1] + .62, p[:, 2] - .47 - .22 * np.clip(-(p[:, 1] + .62), 0, .5) ** 2)
    heel = lambda p: np.maximum(.1 - p[:, 1], p[:, 2] - 1.16)
    solid(boot, "enamel:canvas", 390, (hole, "greyrockD:cloth"), *[(f, "awning:skin") for f in (toe, heel)], fine=84)
    line_ = [(x + a, y) for a, y in ((.0, -1.62), (.3, -1.52), (.49, -1.2), (.53, -.75), (.47, -.2), (.5, .35), (.36, .7), (0, .8), (-.36, .7), (-.5, .35), (-.47, -.2), (-.53, -.75), (-.49, -1.2), (-.3, -1.52))]
    plate(line_, .3, "shell:rubber", (0, 0, 0), b=.05, seg=1)
    plate([(x + (a - x) * 1.02, b * 1.012) for a, b in line_], .07, "tarpD:rubber", (0, 0, .09), b=0)
    with at((x, -.24, 1.16), (16, 0, 0)):                                                                                     # the tongue looks out
        rbox((0, 0, -.1), (.5, .2, .5), "enamel:cloth", .07, .06, seg=1)
    top = lambda u, y: (S.touch(boot, (x + u, y, 2.6), (0, 0, -1), 4) or (0, 0, .8))[2]
    for k, y in enumerate((-.66, -.45)):
        for q in SIDES:
            pts = [(x + q * u, y + v, top(q * u, y + v) + .035) for u, v in ((-.25, -.05), (0, .02), (.25, .09))]
            sweep(pts, .05, LACE, 4)
    for q in SIDES:                                                                                                          # the strip with the holes, and the padded rim
        rows = []
        for d in (-.13, .13):
            rows.append([((S.touch(boot, (x + q * 2, y + d, z), (-q, 0, 0), 3) or (x + q * .25, 0, 0))[0] + q * .02, y + d, z) for y, z in ((-.16, 1.28), (-.2, .95), (-.34, .66), (-.42, .36))])
        sheet(rows if q < 0 else rows[::-1], .05, "awning:skin")
    sweep([(x + .4 * sin(rad(a)), .2 - .4 * cos(rad(a)), 1.49 - .07 * cos(rad(a))) for a in range(0, 360, 36)], .07, "awning:skin", 4, closed=True)
    knot = (x, -.44, 1.08)
    ball(knot, (.09, .08, .08), LACE, n=7)
    for q in SIDES:
        sweep(curve([knot, (x + q * .26, -.55, 1.24), (x + q * .46, -.55, 1.1), (x + q * .3, -.52, .98), knot], 1), .045, LACE, 4)
        out = q == s
        sweep(curve([knot, (x + q * .34, -.72, 1.0), (x + q * .56, -.72, .6), (x + q * .6, -.8, .2), (x + q * (.66 if out else .56), -1.02, .04), (x + q * (1.0 if out else .5), -1.3, .04)], 1), .045, LACE, 4)


# ---------------------------------------------------------------- the goose: has worked here longer than you

WHITE, SHADE, FOOT = "ceramic:paper", "birch:paper", "orange:skin"
GOOSE = {                                                                                                                  # joints, z up, front -y. In the game (x, y, z) is (x, z, -y).
    "Body": (None, (0, .2, 2.9)), "NeckA": ("Body", (0, -.8, 5.5)), "NeckB": ("NeckA", (0, -.72, 6.95)), "Head": ("NeckB", (0, -.66, 8.1)), "Beak": ("Head", (0, -1.0, 8.42)),
    "WingL": ("Body", (1.55, -1.0, 4.8)), "WingR": ("Body", (-1.55, -1.0, 4.8)), "LegL": (None, (1.25, .1, 2.15)), "LegR": (None, (-1.25, .1, 2.15)), "FootL": ("LegL", (1.32, .1, .62)), "FootR": ("LegR", (-1.32, .1, .62))}
GUT = S.join(B((0, .4, 3.6), (1.98, 2.25, 1.9)), B((0, -.72, 4.1), (1.5, 1.4, 1.5)), P([(0, -.8, 4.7), (0, -.8, 5.5)], [1.42, 1.02]), P([(0, 1.6, 3.9), (0, 2.4, 4.05)], [1.15, .6]), B((0, 2.5, 3.75), (.95, 1.1, .45)),
             *[B((s * 1.1, .15, 2.4), (.82, 1.05, .8)) for s in SIDES], k=.55)


def goose_body():
    solid(GUT, WHITE, 640, fine=92)
    ring = lambda a, z, c: (tuple(Vector((sin(rad(a)) * 6, c - cos(rad(a)) * 6, z))), (-sin(rad(a)), cos(rad(a)), 0))
    down = (0, .05, -1)
    for z, n, a0, a1, l, w, c in ((2.35, 15, 0, 336, .92, .5, .2), (3.2, 7, -72, 72, 1.0, .52, -.2), (4.05, 6, -62, 62, .95, .48, -.5)):            # three thick rows
        for i in range(n):
            a = a0 + (a1 - a0) * i / (n - 1)
            plume(GUT, *ring(a, z + rnd.uniform(-.06, .06), c), down, l * rnd.uniform(.94, 1.06), w, SHADE if z < 3 else WHITE, .17, 15)
    for a in (150, 180, 210):
        plume(GUT, *ring(a, 3.3, .2), down, 1.0, .55, SHADE, .15, 12)
    for y, n, half, l, w in ((-.05, 3, .75, 1.35, .52), (.75, 4, 1.05, 1.35, .52), (1.5, 3, .65, 1.5, .56)):                                      # down the back
        for i in range(n):
            x = -half + 2 * half * i / (n - 1)
            plume(GUT, (x, y, 9), (0, 0, -1), lambda p, x=x: (x * .25, 1, -.4), l, w, WHITE, .13, 9)
    for k, (z, n, spread, l, w, m) in enumerate(((3.5, 5, 28, 1.7, .46, SHADE), (3.78, 5, 30, 2.05, .48, WHITE), (4.06, 3, 15, 1.8, .52, WHITE))):            # the tail
        for i in range(n):
            a = -spread + 2 * spread * i / (n - 1)
            d = Vector((sin(rad(a)), cos(rad(a)), -.04 + .1 * k)).normalized()
            up = Vector((sin(rad(a)) * .3, -.1, 1)).normalized()
            side = up.cross(d).normalized()
            low = (a / 30) ** 2
            d, up = (d - Vector((0, 0, .16 * low))).normalized(), (up + Vector((sin(rad(a)) * 1.1, 0, 0))).normalized()
            side = up.cross(d).normalized()
            root = Vector((sin(rad(a)) * 1.3, 2.05, z - .55 * low))
            petal([root + d * l * t + up * .3 * t * t for t, _ in ROUND], side, side.cross(d).normalized() * -1, [w * q for _, q in ROUND], .15, m)
    spots = [(180, 5.42), (145, 5.42), (112, 5.4), (84, 5.34), (60, 5.2), (40, 5.0), (20, 4.72), (1, 4.36)]
    for s in SIDES:
        pts, ns = strap(GUT, [(s * a, z) for a, z in spots], .27, "patch:cloth", .075, .09, (0, -.7))
        for i in (1, 3, 5):                                                                                                # a pattern of crumbs
            p, n = (pts[i] + pts[i + 1]) / 2, (ns[i] + ns[i + 1]).normalized()
            ball(tuple(p + n * .11), (.075, .075, .05), "tan:cloth", n=5)
    y = front(GUT, 0, 4.36) - .16
    with at((0, y, 4.36)):
        rbox((0, 0, -.14), (.3, .16, .3), "stoneD:alloy", .06, .04, seg=2), torus((0, -.02, -.27), .12, .035, "steel:alloy", UPRIGHT, 12, 5)
    y = min(front(GUT, x, z) for x in (-.45, 0, .45) for z in (3.25, 3.6, 4)) - .24
    with at((0, y, 3.55), (0, 4, 0)):                                                                                        # a pass with nothing on it
        rbox((0, 0, -.42), (1.12, .13, .84), "stone:alloy", .14, .05, seg=2), rbox((0, -.06, -.31), (.88, .05, .6), "shell:paper", .08, .015, seg=2, bseg=1)
        rbox((0, 0, .38), (.34, .11, .2), "stone:alloy", .05, .03, seg=1)
        for a in SIDES:
            ball((a * .47, -.07, .33), (.04, .02, .04), "stoneD:alloy", n=5), ball((a * .47, -.07, -.33), (.04, .02, .04), "stoneD:alloy", n=5)


def collar_(form, y, z, n, l, w, m, turn=0, a0=0, a1=360):
    for i in range(n):
        a = a0 + (a1 - a0) * (i + .5) / n + turn
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        plume(form, tuple(Vector((0, y, z)) + d * 3), tuple(-d), (0, 0, -1), l * rnd.uniform(.92, 1.08), w, m, .15, 15, .1)


def goose_neck_low():
    form = P([(0, -.8, 5.5), (0, -.79, 6.1), (0, -.72, 6.95)], [1.03, .92, .76], .2)
    solid(form, WHITE, 200, fine=60)
    collar_(form, -.8, 5.95, 9, .74, .45, SHADE), collar_(form, -.76, 6.65, 8, .7, .4, WHITE, 20)


def goose_neck_high():
    form = P([(0, -.72, 6.95), (0, -.68, 7.5), (0, -.66, 8.1)], [.765, .72, .7], .1)
    solid(form, WHITE, 170, fine=60)
    collar_(form, -.7, 7.3, 8, .62, .35, SHADE), collar_(form, -.68, 7.85, 8, .55, .34, WHITE, 22)


SKULL = S.join(B((0, -.72, 8.72), (.76, .9, .78)), B((0, -.66, 8.15), (.7, .7, .5)), B((0, -1.25, 8.55), (.52, .42, .42)), k=.3)
SLIT = plane((0, 0, 8.36), (0, .02, 1))


def goose_head():
    gullet = B((0, -1.55, 8.34), (.4, .55, .17))
    form = S.cut(SKULL, gullet, k=.05)
    solid(form, WHITE, 440, (lambda p: gullet(p) - .02, "darkred:skin"), fine=80)
    collar_(SKULL, -.66, 8.18, 6, .6, .3, WHITE, 0, 70, 290)
    bill = S.join(B((0, -1.52, 8.6), (.56, .42, .3)), P([(0, -1.5, 8.68), (0, -2.1, 8.5), (0, -2.48, 8.4)], [.34, .26, .16], .2), B((0, -2.36, 8.4), (.27, .32, .13)), k=.2)
    bill = inter(bill, plane((0, -1.5, 8.38), (0, 0, -1)), k=.06)
    solid(bill, FOOT, 300, (plane((0, 0, 8.402), (0, 0, 1)), "darkred:skin"), fine=72)
    for s in SIDES:
        y = front(bill, s * .2, 8.68) or -1.9
        ball((s * .19, y - .0, 8.67), (.04, .08, .03), "darkred:skin", (0, 0, s * 25), 6)
        gaze((s * .46, -1.3, 8.88), .27, (-s * .12, -.05), s * 28, .8, .56, "ceramic:eye", "ink", 10)
        with at((s * .46, -1.3, 8.9), (0, 0, s * 28)):                                                                      # always cross
            sweep([(-s * .26, -.24, .09), (-s * .08, -.28, .17), (s * .1, -.24, .25), (s * .24, -.1, .29)], [.05, .08, .07, .03], "ink:hay", 5)
            with at((0, 0, 0), (0, s * -22, 0), (.28, .24, .28)):
                lathe([(1.0, .3), (1.07, .26), (1.08, .36), (.9, .6), (.5, .9), (0, 1.0)], WHITE, n=11, angle=80)
    for k, (x, t, l) in enumerate(((-.1, -14, .42), (.1, 14, .4), (0, 0, .5))):
        tuft((x, -.5 + .12 * (k == 2), 9.36), (-50, t, 0), l, .12, WHITE, -.2, 5)


def goose_beak():
    """The lower half, shut as modelled."""
    low = S.join(B((0, -1.45, 8.28), (.44, .5, .17)), P([(0, -1.5, 8.28), (0, -2.3, 8.29)], [.2, .13], .1), B((0, -2.2, 8.29), (.24, .3, .1)), k=.14)
    cup = B((0, -1.65, 8.42), (.34, .72, .13))
    low = S.cut(inter(low, plane((0, 0, 8.365), (0, 0, 1)), k=.03), cup, k=.03)
    solid(low, FOOT, 220, (lambda p: cup(p) - .015, "darkred:skin"), fine=66)
    ball((0, -1.72, 8.3), (.19, .42, .05), "pink:skin", n=9)


def wing_at(s, r, a, lift=0.0):
    """A place on the folded wing: r studs from the shoulder, a degrees around it (0 back and down, positive higher), lift out of it."""
    U, V, N = Vector((0, .72, -.694)), Vector((0, .694, .72)), Vector((1, 0, 0))
    u, v = r * cos(rad(a)), r * sin(rad(a))
    q = Vector((1.66, -1.0, 4.75)) + U * u + V * v + N * (.62 * u - .115 * u * u - .19 * v * v + lift)
    return Vector((q.x * s, q.y, q.z))


def goose_wing(s):
    def feather(r0, r1, a0, a1, w, lift, m, thick=.13):
        mid = [wing_at(s, r0 + (r1 - r0) * t, a0 + (a1 - a0) * t, lift + .1 * t) for t, _ in ROUND]
        side, up = [], []
        for t, _ in ROUND:
            r, a = r0 + (r1 - r0) * t, a0 + (a1 - a0) * t
            d, e = wing_at(s, r + .1, a) - wing_at(s, r - .1, a), wing_at(s, r, a + 3) - wing_at(s, r, a - 3)
            side.append((e - d * e.dot(d) / d.dot(d)).normalized())
            n = d.cross(e).normalized()
            up.append(n if n.x * s > 0 else -n)
        petal(mid, side, up, [w * q for _, q in ROUND], thick, m)

    U, V = np.array((0, .72, -.694)), np.array((0, .694, .72))
    c, d = np.array(wing_at(1, 1.35, 2, -.16)), None
    along = np.array(wing_at(1, 2.3, 2)) - np.array(wing_at(1, .5, 2))
    along /= np.linalg.norm(along)
    out = np.cross(along, V)
    out *= np.sign(out[0])
    out /= np.linalg.norm(out)
    M = np.stack([along, np.cross(out, along), out], 1)
    M[0] *= s
    c[0] *= s
    M = M.astype(np.float32)
    rr = np.array((1.75, 1.12, .33), np.float32)

    def slab(p):
        q = (p - c.astype(np.float32)) @ M
        k = np.linalg.norm(q / rr, axis=1)
        return k * (k - 1) / np.maximum(np.linalg.norm(q / rr ** 2, axis=1), 1e-6)
    core = S.join(slab, B((s * 1.62, -1.0, 4.75), (.42, .55, .55)), k=.35)
    solid(core, WHITE, 260, fine=62)
    for i in range(6):                                                                                                      # long ones, then two shorter rows over them
        t = i / 5
        feather(1.35, 4.35 - .9 * abs(t - .55) ** 1.3 * 2 - (.5 if i == 0 else 0), -58 + 82 * t, -50 + 74 * t, .56, -.12 + .03 * (i % 2), WHITE if i % 2 else SHADE, .15)
    for i in range(6):
        t = i / 5
        feather(.8, 2.95 - .3 * abs(t - .5), -68 + 100 * t, -58 + 86 * t, .56, .08 + .03 * (i % 2), WHITE, .14)
    for i in range(5):
        t = i / 4
        feather(.1, 1.7, -80 + 132 * t, -62 + 98 * t, .54, .2 + .03 * (i % 2), WHITE, .14)

    for y, z in ((-1.4, 4.75), (-.6, 4.95), (-1.0, 5.05)):
        plume(core, (s * 5, y, z), (-s, 0, 0), (0, .35, -1), .95, .42, WHITE, .14, 8, .3)

def goose_leg(s):
    form = P([(s * 1.25, .1, 2.3), (s * 1.28, .1, 1.5), (s * 1.32, .1, .62)], [.56, .5, .43], .15)
    solid(form, FOOT, 130, fine=54)


def goose_foot(s):
    x = s * 1.32
    tips = [(x - s * .62, -1.35, .17), (x + s * .22, -1.72, .17), (x + s * 1.05, -1.2, .17)]
    form = S.join(B((x, .1, .62), (.5, .5, .5)), *[P([(x, .1, .5), tuple(np.array(t) * (.45, .45, 0) + np.array((x, .1, 0)) * (.55, .55, 0) + np.array((0, 0, .36))), t], [.4, .3, .22], .1) for t in tips],
                  B((x + s * .2, -.72, .12), (.82, .8, .16)), P([(x, .1, .35), (x, .72, .2)], [.38, .2], .1), k=.17)
    solid(inter(form, plane((0, 0, 0), (0, 0, -1)), k=.04), FOOT, 370, fine=76)


def both(name, build):
    return {f"{name}{k}": partial(build, s) for k, s in (("L", 1), ("R", -1))}


MODELS = {
    "BrainrotBody": rot_body, "BrainrotHead": rot_head, "BrainrotJaw": rot_jaw, **both("BrainrotArm", rot_arm), **both("BrainrotLeg", rot_leg), **both("BrainrotShin", rot_shin),
    "GooseBody": goose_body, "GooseNeckA": goose_neck_low, "GooseNeckB": goose_neck_high, "GooseHead": goose_head, "GooseBeak": goose_beak,
    **both("GooseWing", goose_wing), **both("GooseLeg", goose_leg), **both("GooseFoot", goose_foot),
}

if __name__ == "__main__":
    run({name: piece(build) for name, build in MODELS.items()})
