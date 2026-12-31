"""Shared pieces of the volcano: faceted rocks, beams, rails, lanterns. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import math
import paints  # noqa: F401
import bmesh
from mathutils import Matrix, Vector

kit.FAMILIES += tuple(k for k in ("vpaint", "vscrew", "vlava", "vglow", "vplate", "vface") if k not in kit.FAMILIES)
SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
IRON, RUST, RUSTD = "vsteelD:ironwork", "vrust:rustpaint", "vrustD:rustpaint"
YEL, YELD = "vyel:coat", "vyelD:coat"
STEEL, STEELD = "vsteel:shiny", "vsteelD:shiny"
BRASS, COPPER = "vbrass:shiny", "vcopper:shiny"
WOOD, WOODD, WOODL = "vwood:beam", "vwoodD:beam", "vwoodL:planks"
ROCK, ROCKD, ROCKL = "vrock:crag", "vrockD:crag", "vrockL:crag"
BLOCK, BLOCKD = "vblock:sett", "vblockD:sett"
FIRE, WARM = "g_fire", "g_warm"


def face(pts, m, angle=30):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=True)


def twoface(pts, m, thick=.02):
    a = [Vector(p) for p in pts]
    n = sum(((a[i] - a[0]).cross(a[i + 1] - a[0]) for i in range(1, len(a) - 1)), Vector()).normalized()
    face([p + n * thick for p in a], m)
    face([p - n * thick for p in a][::-1], m)


def beam(a, b, w, m=WOOD, d=None):
    """A square bar between two points, closed at both ends."""
    bar(a, b, w, m, d)


def chunk(a, b, w, m, bv=.18):
    """A bevelled beam between two points."""
    a, b = Vector(a), Vector(b)
    q = (b - a).to_track_quat("Z", "Y").to_matrix().to_4x4()
    kit.STACK.append(kit.STACK[-1] @ Matrix.Translation((a + b) / 2) @ q)
    box((0, 0, 0), (w, w, (b - a).length), m, bv, seg=1)
    kit.STACK.pop()


def rope(a, b, w=.12, m=IRON, k=4):
    sweep([a, b], w, m, k)


def bulb(p, s, m):
    """A rivet or a bolt: ten triangles."""
    p = Vector(p)
    bm = bmesh.new()
    v = [bm.verts.new(p + Vector((cos(i * 1.2566) * s, sin(i * 1.2566) * s, 0))) for i in range(5)]
    top, low = bm.verts.new(p + Vector((0, 0, s))), bm.verts.new(p - Vector((0, 0, s)))
    for i in range(5):
        bm.faces.new((v[i], v[(i + 1) % 5], top))
        bm.faces.new((v[(i + 1) % 5], v[i], low))
    emit(bm, m, 70)


def crag(c, s, m=ROCK, n=16, seed=1, bv=.16, vein=0., veinm="vorange:coat", floor=0., turn=0):
    """A faceted rock with soft edges. s is its size. Some of the edges glow with orange, and nothing goes under floor."""
    r = kit.random.Random(seed)
    bm = bmesh.new()
    for i in range(n):
        z = 1 - 2 * (i + .5) / n
        a = i * 2.39996 + r.uniform(-.3, .3) + turn
        q = math.sqrt(1 - z * z)
        k = r.uniform(.74, 1.14)
        # pushed towards a box, so that the rock is blocky
        p = [max(-1, min(1, v * k * 1.18)) for v in (cos(a) * q, sin(a) * q, z)]
        bm.verts.new((p[0] * s[0] / 2, p[1] * s[1] / 2, max(floor - c[2], p[2] * s[2] / 2)))
    out = bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[v for v in out["geom_interior"] if isinstance(v, bmesh.types.BMVert)], context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.dissolve_limit(bm, angle_limit=rad(12), verts=bm.verts, edges=bm.edges)
    made = []
    if bv:
        es = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > rad(14)]
        made = bmesh.ops.bevel(bm, geom=es, offset=bv, offset_type="OFFSET", segments=1, profile=.5, affect="EDGES", clamp_overlap=True)["faces"]
    blots = []
    if vein:
        bm.normal_update()
        for f in sorted(bm.faces, key=lambda f: -f.calc_area()):
            mid = f.calc_center_median()
            if f in made or len(f.verts) < 3 or mid.z + c[2] < .5 or r.random() > vein * 2.2:
                continue
            up = f.normal * .05
            ring = []
            for i, v in enumerate(f.verts):
                nxt = f.verts[(i + 1) % len(f.verts)]
                ring.append(mid.lerp(v.co, r.uniform(.12, .72)) + up)
                ring.append(mid.lerp((v.co + nxt.co) / 2, r.uniform(.06, .3)) + up)
            blots.append((mid + up, ring))
    with at(c):
        emit(bm, m, 34)
        for mid, ring in blots:
            for a, b in zip(ring, ring[1:] + ring[:1]):
                face([mid, a, b], veinm)


def cylb(a, b, r, m, n=10, bv=.12):
    """A cylinder between two points."""
    a, b = Vector(a), Vector(b)
    q = (b - a).to_track_quat("Z", "Y").to_matrix().to_4x4()
    kit.STACK.append(kit.STACK[-1] @ Matrix.Translation((a + b) / 2) @ q)
    cyl((0, 0, 0), r, (b - a).length, m, b=bv, n=n)
    kit.STACK.pop()


def rail(pts, h=2.2, step=3.0, m=YEL, w=.34, mid=True, base=0.):
    """A railing along points (x, y, z of the floor)."""
    pts = [Vector(p) for p in pts]
    for a, b in zip(pts, pts[1:]):
        n = max(1, round((b - a).length / step))
        for i in range(n + 1):
            p = a.lerp(b, i / n)
            beam((p.x, p.y, p.z - base), (p.x, p.y, p.z + h), w, m)
        for z in ((h, h * .52) if mid else (h,)):
            beam(a + Vector((0, 0, z)), b + Vector((0, 0, z)), w * .85, m)


def lantern(p, s=1.0, m=IRON):
    """A small lamp that hangs at p: cap, glow and floor."""
    x, y, z = p
    lathe([(0, .1), (.55 * s, -.1 * s), (.6 * s, -.3 * s), (0, -.3 * s)], m, (x, y, z), n=8, angle=30)
    lathe([(.42 * s, -1.25 * s), (.45 * s, -.28 * s)], WARM, (x, y, z), n=8, angle=30)
    lathe([(0, -1.55 * s), (.5 * s, -1.42 * s), (.52 * s, -1.22 * s), (0, -1.2 * s)], m, (x, y, z), n=8, angle=30)
