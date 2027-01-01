"""Short words and colours for the boss. Built on boss_desk/kit.py and sculpt.py. 1 unit is 1 stud, Z up, front -Y."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk"), os.path.join(here, "../../materials")]
import kit
from kit import *  # noqa: F403
import numpy as np
import sculpt as S
import tones

tones.add()
kit.FAMILIES += ("felt", "denim", "shine", "satin", "eye")


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see from outside this piece."""
    bvh = BVHTree.FromPolygons([tuple(v) for p, *_ in tris for v in p], [(3*i, 3*i+1, 3*i+2) for i in range(len(tris))])
    rays, out = kit._rays(140), []
    for p, n, m, g in tris:
        f = (p[1]-p[0]).cross(p[2]-p[0])
        if f.length < 1e-9:
            continue
        f.normalize()
        spots = [(p[0]+p[1]+p[2])/3]+[p[i]*.8+p[(i+1) % 3]*.1+p[(i+2) % 3]*.1 for i in range(3)]
        if any(d.dot(f) > .05 and bvh.ray_cast(q+f*.004, d, 60)[0] is None for q in spots for d in rays):
            out.append((p, n, m, g, [1, 1, 1]))
    return out


kit.shade = seen


def skin(form, p, e=.04):
    """The way out of a form at a point."""
    q = np.array(p, np.float32)
    n = np.array([(form((q+d)[None])-form((q-d)[None]))[0] for d in np.eye(3, dtype=np.float32)*e])
    return Vector((n/max(np.linalg.norm(n), 1e-9)).tolist())


def hit(form, a, z, far=8, c=(0, 0)):
    """The point of a form in the direction a (degrees, 0 is in front, 90 is his left) at a height, and the way out of it there."""
    d = (sin(rad(a)), -cos(rad(a)))
    p = S.touch(form, (c[0]+d[0]*far, c[1]+d[1]*far, z), (-d[0], -d[1], 0), far)
    return (Vector(p), skin(form, p)) if p else (None, None)


def leaf(p, out, down, long, wide, m, form=None, lift=.1, flick=.16, thick=.13, sink=.07, turn=0):
    """A lock of felt fur: broad, pointed, with a soft ridge along the middle. It lies on the form and its tip stands off a little. One closed piece."""
    out, down = Vector(out).normalized(), Vector(down)
    down = (down-out*down.dot(out)).normalized()
    if turn:
        down = Matrix.Rotation(rad(turn), 3, out) @ down
    side = down.cross(out).normalized()
    q, rows, n, before = Vector(p), [], out, 0
    for t, w, h in ((0, .7, .5), (.34, 1, 1), (.72, .66, .8), (1, 0, .3)):
        q = q+(down-n*down.dot(n)).normalized()*long*(t-before)
        before = t
        if form is not None and t < 1:                         # follows the round of the body
            d = float(form(np.array([tuple(q)], np.float32))[0])
            n = skin(form, q)
            q = q-n*d
        up = lift*(.3+t)+flick*t*t*t-(sink if t == 0 else 0)
        c, v = q+n*up, wide*w/2
        rows.append([c-side*v, c+n*thick*h, c+side*v] if w else [c])
    bm = bmesh.new()
    V = [[bm.verts.new(x) for x in r] for r in rows]
    for a, b in zip(V, V[1:]):
        for i in range(2):
            bm.faces.new((a[i], b[i], b[i+1], a[i+1]) if len(b) > 1 else (a[i], b[0], a[i+1]))
        bm.faces.new((a[0], a[2], b[2], b[0]) if len(b) > 1 else (a[0], a[2], b[0]))
    bm.faces.new(V[0])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 70)


def closed(front, back, m, angle):
    bm = bmesh.new()
    F, B = ([[bm.verts.new(p) for p in r] for r in g] for g in (front, back))
    h, w = len(F)-1, len(F[0])-1
    for i in range(h):
        for j in range(w):
            bm.faces.new((F[i][j], F[i+1][j], F[i+1][j+1], F[i][j+1])), bm.faces.new((B[i][j], B[i][j+1], B[i+1][j+1], B[i+1][j]))
    for i in range(h):
        bm.faces.new((F[i][0], B[i][0], B[i+1][0], F[i+1][0])), bm.faces.new((F[i][w], F[i+1][w], B[i+1][w], B[i][w]))
    for j in range(w):
        bm.faces.new((F[0][j], F[0][j+1], B[0][j+1], B[0][j])), bm.faces.new((F[h][j], B[h][j], B[h][j+1], F[h][j+1]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.003)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)


def wrap(form, rows, m, thick=.12):
    """Cloth around a form. rows, top to bottom: lists of (angle, height, distance from the form)."""
    F, B = [], []
    for r in rows:
        f, b = [], []
        for a, z, d in r:
            p, n = hit(form, a, z)
            n = Vector((n.x, n.y, n.z*.3)).normalized()
            f.append(p+n*(d+thick)), b.append(p+n*d)
        F.append(f), B.append(b)
    closed(F, B, m, 50)


def quilt(grid, thick, m, angle=50):
    """A bent plate through points [row][column], thick towards the back (+Y)."""
    grid = [[Vector(p) for p in r] for r in grid]
    closed(grid, [[p+Vector((0, thick, 0)) for p in r] for r in grid], m, angle)


def models(table):
    args = sys.argv[sys.argv.index("--")+1:]
    for name, fn in table.items():
        if len(args) > 1 and name not in args[1:]:
            continue
        rnd.seed(name)
        fn()
        kit.export(name, args[0], ground=None)
