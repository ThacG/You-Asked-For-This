"""Short words for the item models. Everything is written in studs, Z up, front -Y, and built four times as large, because the bevels,
photos and shadows of the surface pipeline are meant for things the size of furniture. make.py shrinks the finished files again."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk"), os.path.join(here, "../../materials")]
import kit
import sculpt as S
from kit import *  # noqa: F403
import colours

colours.add(kit)
_slot = kit.slot
kit.slot = lambda m: "Ice" if m == "ice" else _slot(m)          # clearer than plastic and not Glass, which hides what shines behind it

K = 4
SIDE = (90, 0, 90)         # the same for an outline in YZ, which gets its width towards +X
UP = (90, 0, 0)              # an outline in XY becomes one in XZ that gets its thickness towards the front
u = lambda a, b: rnd.uniform(a, b)


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see. The shade comes from the baked surface, so nothing is cut up for it."""
    solid = [t for t in tris if t[2] not in ("glass", "ice")]
    bvh = BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(3*i, 3*i+1, 3*i+2) for i in range(len(solid))])
    rays, out = kit._rays(180), []
    for p, n, m, g in tris:
        f = (p[1]-p[0]).cross(p[2]-p[0]).normalized()
        c = (p[0]+p[1]+p[2])/3
        k = min(9, 2+int(max((p[1]-p[0]).length, (p[2]-p[1]).length, (p[0]-p[2]).length)/.8))
        spots = [c]+[c*.012+(p[0]*a+p[1]*b+p[2]*(k-a-b))*(.988/k) for a in range(k+1) for b in range(k+1-a)]
        if m in ("glass", "ice") or any(d.dot(f) > .05 and bvh.ray_cast(q+f*.004, d, 400)[0] is None for q in spots for d in rays):
            if m in kit.palette.MORE:                # these colours have no material of their own yet
                m += ":plastic"
            out.append(([Vector(v) for v in p], [Vector(v) for v in n], m, g, [1, 1, 1]))
    return out


kit.shade = seen


def B(c, size, m, b=.02, rot=(0, 0, 0), seg=1):
    box(c, size, m, b, rot, seg)


def R(c, size, m, r=.1, b=.04, rot=(0, 0, 0), seg=3, bseg=1):
    rbox(c, size, m, r, b, rot, seg, bseg)


def C(c, r, h, m, rot=(0, 0, 0), b=.015, n=12, r2=None):
    cyl(c, r, h, m, rot, b, n, r2)


def T(c, R_, r, m, rot=(0, 0, 0), n=16, k=6, arc=360, start=0):
    torus(c, R_, r, m, rot, n, k, arc, start)


def W(pts, r, m, k=6, **o):
    sweep(pts, r, m, k, **o)


def P(pts, h, m, c=(0, 0, 0), rot=(0, 0, 0), b=.01, seg=1):
    plate(pts, h, m, c, rot, b, seg)


def F(pts, h, m, c=(0, 0, 0), b=.01, rot=(0, 0, 0)):
    """A flat shape standing up, seen from the front. c is a point on its back side."""
    with at(c, rot):
        plate(pts, h, m, (0, 0, 0), UP, b, 1)


def sheet(rows, m, thick=.02, angle=60):
    """Paper, cloth or a leaf: a grid of points with a front, a back and an edge."""
    bm = bmesh.new()
    V = [[Vector(p) for p in r] for r in rows]
    a, b = len(V), len(V[0])
    many = isinstance(m, (list, tuple))          # one colour for each strip between two rows
    N = [[None]*b for _ in V]
    for i in range(a):
        for j in range(b):
            du, dv = V[min(i+1, a-1)][j]-V[max(i-1, 0)][j], V[i][min(j+1, b-1)]-V[i][max(j-1, 0)]
            N[i][j] = du.cross(dv).normalized()
    top = [[bm.verts.new(V[i][j]+N[i][j]*thick/2) for j in range(b)] for i in range(a)]
    low = [[bm.verts.new(V[i][j]-N[i][j]*thick/2) for j in range(b)] for i in range(a)]
    for i in range(a-1):
        for j in range(b-1):
            for f in (bm.faces.new((top[i][j], top[i+1][j], top[i+1][j+1], top[i][j+1])), bm.faces.new((low[i][j], low[i][j+1], low[i+1][j+1], low[i+1][j]))):
                f.material_index = i if many else 0
    rim = [(i, 0) for i in range(a)]+[(a-1, j) for j in range(1, b)]+[(i, b-1) for i in range(a-2, -1, -1)]+[(0, j) for j in range(b-2, 0, -1)]
    for (i, j), (p, q) in zip(rim, rim[1:]+rim[:1]):
        bm.faces.new((top[i][j], low[i][j], low[p][q], top[p][q])).material_index = min(i, p, a-2) if many else 0
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0008)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)


def on(pts, r, m, z=0, h=.012, b=0):
    """A flat shape stuck on an upright drum of radius r. x is measured along its skin, 0 is the front."""
    xs = [p[0] for p in pts]
    x = (min(xs)+max(xs))/2
    with at((0, 0, z), (0, 0, degrees(x/r))):
        F([(a-x, q) for a, q in pts], h+.01, m, (0, -r+.01, 0), b)


def flat(pts, m, up=None):
    """A stain or print without thickness: a fan of triangles that faces the way its outline turns. up gives the height at x, y."""
    c = [sum(p[i] for p in pts)/len(pts) for i in (0, 1)]
    bm = bmesh.new()
    put = lambda p: bm.verts.new((p[0], p[1], (up(p[0], p[1]) if up else 0) if len(p) < 3 else p[2]))
    mid, rim = put(c), [put(p) for p in pts]
    for a, b_ in zip(rim, rim[1:]+rim[:1]):
        bm.faces.new((mid, a, b_))
    emit(bm, m, 80)


def wrap(pts, rf, m, lift=.008, c=(0, 0, 0), rings=2):
    """A print on something round. pts are (degrees, z) with 0 degrees in front and more to the right, rf gives the radius at z."""
    a0, z0 = (sum(p[i] for p in pts)/len(pts) for i in (0, 1))
    bm = bmesh.new()
    def put(a, z):
        r, d = rf(z), .002
        slope = (rf(z+d)-rf(z-d))/(2*d)
        n = Vector((1, -slope)).normalized()*lift
        r, z, t = r+n.x, z+n.y, rad(a-90)
        return bm.verts.new((c[0]+r*cos(t), c[1]+r*sin(t), c[2]+z))
    mid = put(a0, z0)
    row = [[put(a0+(a-a0)*k/rings, z0+(z-z0)*k/rings) for a, z in pts] for k in range(1, rings+1)]
    n = len(pts)
    for i in range(n):
        j = (i+1) % n
        bm.faces.new((mid, row[0][i], row[0][j]))
        for a, b_ in zip(row, row[1:]):
            bm.faces.new((a[i], b_[i], b_[j], a[j]))
    bm.normal_update()
    if sum(f.normal.dot(f.calc_center_median()-Vector((c[0], c[1], f.calc_center_median().z)))*f.calc_area() for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, 80)


def spun(profile, m, shape=None, n=20, c=(0, 0, 0), rot=(0, 0, 0), angle=60):
    """Like lathe from bottom to top, but shape(degrees, i, r, z) may move every point: ribs, dents, spouts. m may be one colour for each band."""
    bm = bmesh.new()
    rows = []
    for i, (r, z) in enumerate(profile):
        row = []
        for k in range(n):
            a = 360*k/n
            q, h = shape(a, i, r, z) if shape else (r, z)
            row.append(bm.verts.new((q*cos(rad(a)), q*sin(rad(a)), h)))
        rows.append(row)
    for i, (a, b_) in enumerate(zip(rows, rows[1:])):
        for k in range(n):
            bm.faces.new((a[k], a[(k+1) % n], b_[(k+1) % n], b_[k])).material_index = i if isinstance(m, (list, tuple)) else 0
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    with at(c, rot):
        emit(bm, m, angle)


def ring(n, r=1, start=0):
    return [(r*cos(rad(start+360*i/n)), r*sin(rad(start+360*i/n)), start+360*i/n) for i in range(n)]


def limb(a, b, r, r2=None, n=4):
    """Outline of a rounded stroke from a to b, to draw figures and signs with."""
    r2 = r if r2 is None else r2
    t = degrees(math.atan2(b[1]-a[1], b[0]-a[0]))
    return arcpts(r, t+90, t+270, n, a)+arcpts(r2, t-90, t+90, n, b)


def star(n, r, r2, turn=90):
    return [((r if i % 2 == 0 else r2)*cos(rad(turn+180*i/n)), (r if i % 2 == 0 else r2)*sin(rad(turn+180*i/n))) for i in range(2*n)]


def disc(r, n=12):
    return [(x, y) for x, y, _ in ring(n, r)]


def rect(w, h, x=0, y=0):
    return [(x-w/2, y-h/2), (x+w/2, y-h/2), (x+w/2, y+h/2), (x-w/2, y+h/2)]


def chain(pts, r, m, thick=None, n=8, k=4):
    """Links along a line, each one turned against the one before."""
    p = [Vector(q) for q in pts]
    for i, q in enumerate(p):
        way = (p[min(i+1, len(p)-1)]-p[max(i-1, 0)]).normalized()
        e = way.to_track_quat("X", "Z").to_euler()
        with at(tuple(q), tuple(degrees(a) for a in e)):
            with at(rot=(0 if i % 2 else 90, 0, 0), scale=(1.45, 1, 1)):
                torus((0, 0, 0), r, thick or r*.36, m, n=n, k=k)


degrees = math.degrees


def models(table):
    args = sys.argv[sys.argv.index("--")+1:]
    for name, fn in table.items():
        if len(args) > 1 and name not in args[1:]:
            continue
        rnd.seed(name)
        with at(scale=K):
            fn()
        kit.export(name, args[0], ground=None)
