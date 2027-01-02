"""Shared pieces of the gear a player carries: colours, round handles, screws, sheets with bubbles, organic ink. Front -Y, Z up.
Hand pieces are modelled five times as large as they are, because every tool here thinks in studs. go.py makes them small again, see FIT."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'moon')]
from moonkit import *  # noqa: F403,E402
import kit  # noqa: E402
import tones  # noqa: E402
import gearpaint  # noqa: E402,F401
import sculpt as S  # noqa: E402

tones.add(kit)
kit.FAMILIES += tuple(k for k in gearpaint.FINISHES if k not in kit.FAMILIES)
_slot = kit.slot
kit.slot = lambda m: 'Ice' if m == 'ice' else _slot(m)
LACQ, LACQD, CUTW = "glacq:lacquer", "glacqD:lacquer", "glacqL:lacquer"
BRASS, BRASSD = "gbrass:polished", "gbrassD:polished"
RUB, RUBD, GRIP = "grub:pad", "grubD:pad", "ggrip:hide"
INKV, INKVL = "gviolet:wet", "gvioletL:wet"
RED, REDD = "gred:enamel", "gredD:enamel"
ORG, ORGD = "gorange:enamel", "gorangeD:enamel"
IV, IVD, IVL = "givory:enamel", "givoryD:enamel", "givoryL:paper"
STL, STLD, WIRE, HOLE = "gsteel:brushed", "gsteelD:brushed", "gwire:polished", "ghole:pad"
FOIL, FOILD, BUB = "gfoil:film", "gfoilD:film", "gbub:bubble"
CARD, CORE, INK = "gcard:stock", "gcore:stock", "gink:pad"
SIDE = (90, 0, 90)                                                   # turns an outline (y, z) upright, pulled along x


def side(pts, x0, x1, m, b=.15, seg=2):
    """An outline seen from the side, pulled from x0 to x1."""
    with at((x0, 0, 0), SIDE):
        plate(pts, x1 - x0, m, b=b, seg=seg)


def front(pts, y0, y1, m, b=.15, seg=2):
    """An outline seen from the front (x, z), pulled from y0 back to y1."""
    with at((0, y1, 0), (90, 0, 0)):
        plate(pts, y1 - y0, m, b=b, seg=seg)


def rounded(x0, x1, z0, z1, r, n=4):
    """A rectangle with round corners. r may be four radii: lower left, lower right, upper right, upper left."""
    r = r if isinstance(r, (tuple, list)) else (r,) * 4
    out = []
    for (cx, cz, a), q in zip(((x0, z0, 180), (x1, z0, 270), (x1, z1, 0), (x0, z1, 90)), r):
        px, pz = cx + (q if cx == x0 else -q), cz + (q if cz == z0 else -q)
        out += [(px + q * cos(rad(a + 90 * k / n)), pz + q * sin(rad(a + 90 * k / n))) for k in range(n + 1)] if q else [(cx, cz)]
    return out


def screw(p, r, way, m=STL, n=8, slot=True):
    """A round screw head. way: degrees around Z it looks to, 0 is the front, or 'up' and 'down'."""
    rot = {'up': (-90, 0, 0), 'down': (90, 0, 0)}.get(way) or (0, 0, way)
    with at(p, rot):
        lathe([(r, -.3 * r), (r, .18 * r), (r * .72, .42 * r), (0, .52 * r)], m, rot=(90, 0, 0), n=n, angle=50)
        if slot:
            box((0, -.5 * r, 0), (r * 1.25, r * .12, r * .2), HOLE, 0, (0, 35, 0))


def studs(pts, r, m=BRASS, n=8):
    """Rivets on a round collar: (angle, radius, z)."""
    for a, q, z in pts:
        with around(a, q, z):
            lathe([(r, -.1 * r), (r * .9, .4 * r), (r * .5, .74 * r), (0, .85 * r)], m, rot=(90, 0, 0), n=n, angle=80)


def turnery(prof, m, n=32, dents=(), angle=60):
    """Turned wood: (radius, height) from the foot upwards. dents: (angle, z, size, depth), pushed in."""
    rows = []
    for r, z in prof:
        row = ringat(max(r, 1e-3), z, [360 * i / n for i in range(n)])
        for a, dz, s, d in dents:
            c = Vector((r * sin(rad(a)), -r * cos(rad(a)), dz))
            row = [tuple(Vector(p) - Vector((p[0], p[1], 0)).normalized() * d * max(0, 1 - (Vector(p) - c).length / s) ** 1.5) if r > .1 else p for p in row]
        rows.append(row)
    grid(rows, m, angle, True)


def slabs(rows, m, n=5, mid=(-.33, .33), angle=42, y=1.):
    """Rings of a square with round corners: (half width, corner radius, z). y: how deep it is compared with its width."""
    grid([[(px, py * y, pz) for px, py, pz in squircle(a, r, z, n, mid)] for a, r, z in rows], m, angle, True)


def lid(a, r, z, m, up=True, n=5, mid=(-.33, .33), y=1.):
    pts = [(px, py * y, pz) for px, py, pz in squircle(a, r, z, n, mid)]
    face(pts if up else pts[::-1], m)


def letters(s, c, size, m, depth, turn=0., bevel=.05, fine=2, spacing=1.04, mirror=True):
    """Raised letters on the underside of a stamp. What it prints can be read from above, so the letters themselves are mirrored."""
    cu = bpy.data.curves.new("t", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u, cu.align_x, cu.align_y, cu.space_character = s, size, depth / 2, fine, "CENTER", "CENTER", spacing
    cu.bevel_depth, cu.bevel_resolution, cu.offset = bevel, 0, -bevel * .5
    cu.font = bpy.data.fonts.load("C:/Windows/Fonts/ariblk.ttf", check_existing=True)
    o = bpy.data.objects.new("t", cu)
    bpy.context.collection.objects.link(o)
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    bm = bmesh.new()
    bm.from_mesh(o.evaluated_get(dg).to_mesh())
    bpy.data.objects.remove(o)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.012 * size)                # slivers between two bevels
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.z < -.9], context="FACES")
    with at(c, (0, 0, turn), (1, 1, -1 if mirror else 1)):
        emit(bm, m, 24)


def sheet(surf, nu, nv, m, m2=None, angle=75, thick=.05):
    """A thin sheet, seen from both sides. surf(u, v) gives a point, the outside is the left of u seen from above."""
    P = [[surf(i / nu, j / nv) for i in range(nu + 1)] for j in range(nv + 1)]
    grid(P, m, angle)
    Q = [[tuple(Vector(surf(i / nu, j / nv)) - normal_of(surf, i / nu, j / nv) * thick) for i in range(nu + 1)] for j in range(nv + 1)]
    grid([r[::-1] for r in Q], m2 or m, angle)


def normal_of(surf, u, v, e=.004):
    a = Vector(surf(min(1, u + e), v)) - Vector(surf(max(0, u - e), v))
    b = Vector(surf(u, min(1, v + e))) - Vector(surf(u, max(0, v - e)))
    return a.cross(b).normalized()


def bubble(surf, u, v, r, m=BUB, n=7, h=.62, steps=2):
    """An air bubble on a sheet, a flat dome."""
    p, k = Vector(surf(u, v)), normal_of(surf, u, v)
    q = k.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    kit.STACK.append(kit.STACK[-1] @ Matrix.Translation(p - k * r * .06) @ q)
    lathe([(r * cos(pi / 2 * i / steps), r * h * sin(pi / 2 * i / steps)) for i in range(steps)] + [(0, r * h)], m, n=n, angle=85)
    kit.STACK.pop()


def chainlink(p, way, up, long=.95, wide=.5, r=.075, m=WIRE, k=4):
    """One link of a chain: p its middle, way along the chain, up the side its flat face looks to."""
    a, n = Vector(way).normalized(), Vector(up).normalized()
    b = a.cross(n).normalized()
    half, w = long / 2 - wide / 2, wide / 2
    pts = [Vector(p) + a * x + b * y for x, y in ((-half, w), (half, w), (half + w, 0), (half, -w), (-half, -w), (-half - w, 0))]
    sweep([tuple(q) for q in pts], r, m, k, closed=True, angle=80)


def runs(shape, lo, hi, tris, m=INKV, fine=44):
    S.sculpt(shape, lo, hi, m, tris, fine)
