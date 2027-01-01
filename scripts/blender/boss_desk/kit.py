"""Modelling kit for the Boss's Desk lobby.

1 unit is 1 stud, Z up, front facing -Y (Roblox reads that as Y up, front +Z).
Every piece is bevelled, gets area-weighted normals and takes its colour from palette.py, so nothing is baked.
A material name picks the MeshPart it lands in: palette names go to Body, "wood" and "cork" to tiled surfaces,
"g_*" to a glowing part and "glass" to a clear one.
"red:cloth" is the colour red on cloth: what follows the colon is one of FAMILIES. The palette picture ignores it, the baked textures
do not. The names of all faces are saved with the model for scripts/materials/bake.py.
"""
import json
import math
import os
import random
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import palette

pi, sin, cos, rad = math.pi, math.sin, math.cos, math.radians
TILED = {"wood": 14.0, "woodk": 14.0, "cork": 16.0, "desk": 72.0}
FAMILIES = ("wood", "beam", "paintwood", "metal", "paint", "rust", "plastic", "cloth", "canvas", "leather", "fur", "paper", "stone", "brick", "plaster", "concrete", "ceramic", "bark", "oldbark", "carved", "blocks", "cliff", "bone", "oldhull", "rustpaint", "hay", "adobe", "leaf", "straw", "sand", "soil", "rubber", "skin", "food", "planks", "palm", "foliage", "timber", "sandblocks", "crag", "moss", "slate")
rnd = random.Random(7)
STACK = [Matrix.Identity(4)]
TRIS = []                  # positions, corner normals, material, piece grain axis


class at:
    """Move, turn (degrees) and scale everything built inside the block."""
    def __init__(self, pos=(0, 0, 0), rot=(0, 0, 0), scale=1):
        s = (scale,) * 3 if isinstance(scale, (int, float)) else scale
        self.m = Matrix.Translation(pos) @ Euler([rad(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Diagonal((*s, 1))

    def __enter__(self):
        STACK.append(STACK[-1] @ self.m)

    def __exit__(self, *_):
        STACK.pop()


def emit(bm, mats, angle=42, grain=None, flat=False):
    """Bake a bmesh into world triangles with weighted normals, then free it."""
    M = STACK[-1]
    if isinstance(mats, str):
        mats = [mats]
    bmesh.ops.dissolve_degenerate(bm, dist=1e-4, edges=bm.edges)
    bm.normal_update(), bm.faces.index_update(), bm.verts.index_update()
    area = {f: max(f.calc_area(), 1e-9) for f in bm.faces}
    limit = cos(rad(angle))
    corner = {}
    for v in bm.verts:
        for f in v.link_faces:
            n = f.normal.copy() * area[f]
            if not flat:
                for g in v.link_faces:
                    if g is not f and g.normal.dot(f.normal) > limit:
                        n += g.normal * area[g]
            corner[(f.index, v.index)] = n
    N = M.to_3x3().inverted_safe().transposed()
    mirrored = M.determinant() < 0
    pos = [M @ v.co for v in bm.verts]
    for f in bm.faces:
        vs = list(f.verts)
        if len(vs) == 3:
            tri = [(0, 1, 2)]
        elif len(vs) == 4:
            a = (vs[0].co - vs[2].co).length
            tri = [(0, 1, 2), (0, 2, 3)] if a <= (vs[1].co - vs[3].co).length else [(0, 1, 3), (1, 2, 3)]
        else:
            from mathutils.geometry import tessellate_polygon
            tri = tessellate_polygon([[v.co for v in vs]])
            ref = f.normal
            tri = [t if (vs[t[1]].co - vs[t[0]].co).cross(vs[t[2]].co - vs[t[0]].co).dot(ref) > 0 else t[::-1] for t in tri]
        for t in tri:
            if mirrored:
                t = t[::-1]
            p = [pos[vs[i].index] for i in t]
            if (p[1] - p[0]).cross(p[2] - p[0]).length < 1e-5:
                continue
            TRIS.append((p, [(N @ corner[(f.index, vs[i].index)]).normalized() for i in t], mats[min(f.material_index, len(mats) - 1)], grain))
    bm.free()


def bevel(bm, w, seg=2, sharp=30):
    if w <= 0:
        return
    bm.normal_update()
    es = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > rad(sharp)]
    if es:
        bmesh.ops.bevel(bm, geom=es, offset=w, offset_type="OFFSET", segments=seg, profile=.5, affect="EDGES", clamp_overlap=True)


def _box(size):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    return bm


def box(c, size, m, b=.15, rot=(0, 0, 0), seg=2, grain=None):
    bm = _box(size)
    bevel(bm, min(b, min(size) * .45), seg)
    with at(c, rot):
        emit(bm, m, grain=grain if grain is not None else max(range(3), key=lambda i: size[i]))


def slab(c, size, m, b=.15, **k):
    """Box placed by the centre of its underside."""
    box((c[0], c[1], c[2] + size[2] / 2), size, m, b, **k)


def rbox_bm(size, r, b, seg=4, bseg=2):
    """Box with large rounded vertical corners and a softer bevel top and bottom."""
    w, d, h = size
    r = min(r, w / 2 - .01, d / 2 - .01)
    b = min(b, h * .48, w * .4, d * .4)

    def ring(inset, z):
        q = max(r - inset, .015)
        x0, y0 = w / 2 - inset - q, d / 2 - inset - q
        return [bm.verts.new((sx * x0 + q * cos(rad(a0 + 90 * k / seg)), sy * y0 + q * sin(rad(a0 + 90 * k / seg)), z))
                for sx, sy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)) for k in range(seg + 1)]
    bm = bmesh.new()
    # the rim is drawn ring by ring, because a bevel operator pinches tight corners
    turn = [(b * (1 - sin(rad(90 * k / bseg))), b * (1 - cos(rad(90 * k / bseg)))) for k in range(bseg + 1)] if b > 0 else [(0, 0)]
    rings = [ring(i, z) for i, z in turn] + [ring(i, h - z) for i, z in turn[::-1]]
    for lo, hi in zip(rings, rings[1:]):
        for i in range(len(lo)):
            j = (i + 1) % len(lo)
            bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])
    return bm


def plate_bm(pts, h, b=0, seg=2, side=30):
    """Closed outline in XY, extruded up from 0 to h, with only the top and bottom rims bevelled."""
    bm = bmesh.new()
    lo = [bm.verts.new((x, y, 0)) for x, y in pts]
    hi = [bm.verts.new((x, y, h)) for x, y in pts]
    n = len(pts)
    if sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n)) < 0:
        lo.reverse(), hi.reverse()
    bm.faces.new(hi), bm.faces.new(lo[::-1])
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    if b > 0:
        rim = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6]
        bmesh.ops.bevel(bm, geom=rim, offset=min(b, h * .48), offset_type="OFFSET", segments=seg, profile=.5, affect="EDGES", clamp_overlap=True)
    return bm


def rbox(c, size, m, r=1, b=.3, rot=(0, 0, 0), seg=4, bseg=2):
    """Rounded box, placed by the centre of its underside."""
    with at(c, rot):
        emit(rbox_bm(size, r, b, seg, bseg), m)


def plate(pts, h, m, c=(0, 0, 0), rot=(0, 0, 0), b=.15, seg=2):
    with at(c, rot):
        emit(plate_bm(pts, h, b, seg), m)


def sides(r, k=1.0):
    return max(8, min(48, int(8 + r * 3.2 * k)))


def lathe(profile, m, c=(0, 0, 0), rot=(0, 0, 0), n=None, arc=360, start=0, angle=42, scale=1, inside=False):
    """Spin (radius, height) points around Z. A list of materials colours each band.

    Surfaces face away from the axis, and flat discs face up. inside=True turns them round, for linings and undersides.
    """
    profile = [tuple(p) for p in profile]
    loop = profile + [(0, profile[-1][1]), (0, profile[0][1])] if profile[0] != profile[-1] else profile
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(loop, loop[1:] + loop[:1]))
    turned = area < -1e-6 or (abs(area) <= 1e-6 and profile[0][0] < profile[-1][0])
    if turned != inside:
        profile = profile[::-1]
        m = list(m)[::-1] if isinstance(m, (list, tuple)) else m
    n = n or sides(max(p[0] for p in profile))
    bm = bmesh.new()
    full = arc >= 360
    cols = n if full else n + 1
    rings = []
    for r, z in profile:
        if r < 1e-4:
            rings.append([bm.verts.new((0, 0, z))] * cols)
        else:
            rings.append([bm.verts.new((r * cos(rad(start + arc * i / n)), r * sin(rad(start + arc * i / n)), z)) for i in range(cols)])
    for k in range(len(rings) - 1):
        a, b = rings[k], rings[k + 1]
        for i in range(n):
            j = (i + 1) % cols
            vs = []
            for v in (a[i], a[j], b[j], b[i]):
                if v not in vs:
                    vs.append(v)
            if len(vs) > 2:
                f = bm.faces.new(vs)
                f.material_index = k if isinstance(m, (list, tuple)) else 0
    with at(c, rot, scale):
        emit(bm, list(m) if isinstance(m, (list, tuple)) else m, angle)


def soft(pts, r=.3, n=3, closed=False):
    """Round the corners of a profile or path."""
    out, N = [], len(pts)
    for i, p in enumerate(pts):
        if not closed and i in (0, N - 1):
            out.append(tuple(p))
            continue
        p, a, b = Vector(p), Vector(pts[i - 1]), Vector(pts[(i + 1) % N])
        k = min(r, (a - p).length * .45, (b - p).length * .45)
        s, e = p + (a - p).normalized() * k, p + (b - p).normalized() * k
        for j in range(n + 1):
            t = j / n
            out.append(tuple(s * (1 - t) ** 2 + p * 2 * t * (1 - t) + e * t * t))
    return out


def cyl(c, r, h, m, rot=(0, 0, 0), b=.12, n=None, r2=None):
    """Upright cylinder or cone, placed by its centre, with bevelled rims."""
    r2 = r if r2 is None else r2
    b = min(b, h * .45, max(r, r2) * .45)
    p = [(0, -h / 2), (max(r - b, 0), -h / 2), (r, -h / 2 + b), (r2, h / 2 - b), (max(r2 - b, 0), h / 2), (0, h / 2)] if b > 0 else [(0, -h / 2), (r, -h / 2), (r2, h / 2), (0, h / 2)]
    lathe(p, m, c, rot, n)


def tube(c, r, R, h, m, rot=(0, 0, 0), b=.12, n=None):
    """Ring with a square, softened section: inner radius r, outer radius R."""
    p = [(r + b, 0), (R - b, 0), (R, b), (R, h - b), (R - b, h), (r + b, h), (r, h - b), (r, b), (r + b, 0)]
    lathe(p, m, c, rot, n or sides(R))


def torus(c, R, r, m, rot=(0, 0, 0), n=None, k=8, arc=360, start=0):
    lathe([(R + r * cos(2 * pi * i / k), r * sin(2 * pi * i / k)) for i in range(k + 1)], m, c, rot, n or sides(R), arc, start, 80)


def ball(c, s, m, rot=(0, 0, 0), n=None):
    s = (s,) * 3 if isinstance(s, (int, float)) else s
    n = n or max(8, min(32, int(8 + max(s) * 2.6)))
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=n, v_segments=max(5, n * 5 // 8), radius=1)
    with at(c, rot, s):
        emit(bm, m, 80)


def ico(c, s, m, sub=2, bump=0, freq=.6, rot=(0, 0, 0), angle=80, flat=False, seed=0):
    """Icosphere, optionally lumpy: rocks, foliage and snow."""
    s = (s,) * 3 if isinstance(s, (int, float)) else s
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    for v in bm.verts:
        d = v.co.normalized()
        v.co = d * (1 + bump * noise.noise(d * freq * 3 + Vector((seed * 7.3, seed * 3.1, seed))))
    with at(c, rot, s):
        emit(bm, m, angle, flat=flat)


def frames(pts):
    """Parallel-transport frames along a path."""
    P = [Vector(p) for p in pts]
    T = [((P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()) for i in range(len(P))]
    ref = Vector((0, 0, 1)) if abs(T[0].z) < .9 else Vector((1, 0, 0))
    X = [T[0].cross(ref).normalized()]
    for i in range(1, len(P)):
        q = T[i - 1].rotation_difference(T[i])
        X.append((q @ X[-1]).normalized())
    return P, T, X


def sweep(pts, r, m, k=8, section=None, closed=False, caps=True, angle=60):
    """Round or custom section pulled along a path. r may be a number or one value per point."""
    if closed:
        pts = list(pts) + [pts[0], pts[1]]
    P, T, X = frames(pts)
    if closed:
        P, T, X = P[:-1], T[:-1], X[:-1]
        T[0] = T[-1]
        X[0] = X[-1] = X[0]
    R = r if isinstance(r, (list, tuple)) else [r] * len(P)
    sec = section or [(cos(2 * pi * i / k), sin(2 * pi * i / k)) for i in range(k)]
    bm = bmesh.new()
    rings = []
    for p, t, x, q in zip(P, T, X, R):
        y = t.cross(x)
        rings.append([bm.verts.new(p + (x * a + y * b) * q) for a, b in sec])
    n = len(sec)
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    if caps and not closed:
        bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)


def loft(rings, m, angle=16):
    """Skin over rings of equal length, closed at both ends."""
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in ring] for ring in rings]
    n = len(rows[0])
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)


def curve(pts, n=6):
    """Catmull-Rom points through the given ones."""
    P = [Vector(p) for p in pts]
    P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]
    out = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return [tuple(v) for v in out + [P[-2]]]


def arcpts(r, a0, a1, n, c=(0, 0)):
    return [(c[0] + r * cos(rad(a0 + (a1 - a0) * i / n)), c[1] + r * sin(rad(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def sector(r0, r1, a0, a1, h, m, z=0, b=.05, n=None):
    """Flat ring segment, angles in degrees from +X."""
    n = n or max(3, int(abs(a1 - a0) / 360 * sides(r1) * 1.3))
    plate(arcpts(r1, a0, a1, n) + arcpts(r0, a1, a0, n), h, m, (0, 0, z), b=b, seg=1)


def strip(pts, w, h, m, z=0):
    """Flat ribbon of width w along a path on the ground."""
    P = [Vector((x, y)) for x, y in pts]
    L, R = [], []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        q = Vector((-t.y, t.x)) * w / 2
        L.append(tuple(p + q)), R.append(tuple(p - q))
    plate(L + R[::-1], h, m, (0, 0, z), b=0)


def arch(w, h, r=1.6, n=5):
    """Doorway outline in XZ: flat floor, rounded top corners."""
    return [(-w / 2, 0), (w / 2, 0)] + arcpts(r, 0, 90, n, (w / 2 - r, h - r)) + arcpts(r, 90, 180, n, (-w / 2 + r, h - r))


UPRIGHT = (90, 0, 0)       # turns an XY outline into an XZ one, extruding towards -Y


def carve(bm, cutters):
    """Subtract cutters [(bmesh, material index)] from bm. Cut faces keep the cutter's index."""
    me = bpy.data.meshes.new("a")
    bm.to_mesh(me), bm.free()
    slots = 1 + max(i for _, i in cutters)
    pool = [bpy.data.materials.get(f"slot{i}") or bpy.data.materials.new(f"slot{i}") for i in range(slots)]
    for p in pool:
        me.materials.append(p)
    ob = bpy.data.objects.new("a", me)
    bpy.context.collection.objects.link(ob)
    extra = []
    for cut, i in cutters:
        for f in cut.faces:
            f.material_index = i
        cm = bpy.data.meshes.new("b")
        bmesh.ops.recalc_face_normals(cut, faces=cut.faces)
        cut.to_mesh(cm), cut.free()
        for p in pool:
            cm.materials.append(p)
        co = bpy.data.objects.new("b", cm)
        bpy.context.collection.objects.link(co)
        mod = ob.modifiers.new("cut", "BOOLEAN")
        mod.operation, mod.object, mod.solver = "DIFFERENCE", co, "EXACT"
        extra.append(co)
    dg = bpy.context.evaluated_depsgraph_get()
    out = bmesh.new()
    out.from_mesh(ob.evaluated_get(dg).to_mesh())
    ob.evaluated_get(dg).to_mesh_clear()
    for o in [ob] + extra:
        bpy.data.meshes.remove(o.data)
    bmesh.ops.remove_doubles(out, verts=out.verts, dist=.002)
    return out


def text(s, c, size, m, rot=(90, 0, 0), depth=.06, align="CENTER", spacing=1, fine=2):
    cu = bpy.data.curves.new("t", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u, cu.align_x, cu.align_y, cu.space_character = s, size, depth, fine, align, "CENTER", spacing
    f = os.environ.get("KIT_FONT", "C:/Windows/Fonts/ariblk.ttf")
    if os.path.exists(f):
        cu.font = bpy.data.fonts.load(f, check_existing=True)
    o = bpy.data.objects.new("t", cu)
    bpy.context.collection.objects.link(o)
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    bm = bmesh.new()
    bm.from_mesh(o.evaluated_get(dg).to_mesh())
    bpy.data.objects.remove(o)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.z < -.9], context="FACES")
    with at(c, rot):
        emit(bm, m, 20)


# --- shared futuristic parts -------------------------------------------------------------------------

def portal(w=9, h=8.4, d=1.2, m="white", glow="g_state", step=True):
    """Lit doorway frame standing on z 0, its front at y = -d. Room behind it is open."""
    def frame(grow, depth, mat, y, inner=0, b=.12):
        o, i = arch(w + 2 * grow, h + grow, 1.7 + grow), arch(w + 2 * inner, h + inner, 1.7 + inner)
        bm = plate_bm(o, depth, b)
        cut = plate_bm([(x, z - .5 if z < .01 else z) for x, z in i], depth + 2)
        bmesh.ops.translate(cut, vec=(0, 0, -1), verts=cut.verts)
        with at((0, y, 0), UPRIGHT):
            emit(carve(bm, [(cut, 0)]), mat)
    frame(1.15, d, m, 0, .62, .22)
    frame(.66, d + .05, glow, 0, .34, .0)
    frame(.4, d + .3, "charcoal", 0, 0, .12)
    if step:
        slab((0, -d - 1.0, -.02), (w + 1.4, 2.6, .34), "gunmetal", .12)
        box((0, -d - 2.05, .36), (w + .2, .22, .1), glow, 0)


def room(w, h, d, seats="blue", y0=0, window=True):
    """Furnished cabin behind a portal: open at y = y0, reaching back to y0 + d."""
    t = .3
    box((0, y0 + d / 2, -.05 + t / 2), (w + .5, d, t), "gunmetal", 0)
    for k in range(3):
        box((0, y0 + 1.4 + k * 1.6, t + .06), (w - 2.4, .22, .06), "steel", 0)
    box((0, y0 + d / 2, h - .25), (w * .55, d * .62, .16), "g_warm", 0)
    for s in (-1, 1):
        box((s * (w / 2 - .12), y0 + d * .5, h * .52), (.1, d * .7, .28), "g_warm", 0)
        rbox((s * (w / 2 - 1.05), y0 + d * .55, t), (1.7, d * .62, 1.5), seats, .4, .25)
        rbox((s * (w / 2 - .45), y0 + d * .55, t + 1.4), (.6, d * .62, 2.2), seats, .25, .2)
    if window:
        cyl((0, y0 + d - .12, h * .56), 1.75, .3, "white", (90, 0, 0))
        cyl((0, y0 + d - .3, h * .56), 1.4, .1, "screen", (90, 0, 0), 0), tube((0, y0 + d - .3, h * .56), 1.28, 1.42, .16, "g_cyan", (90, 0, 0), 0, 24)
        rbox((0, y0 + d - .6, t), (3.6, 1, 1.9), "charcoal", .3, .15)
        for k in range(3):
            box((-.9 + k * .9, y0 + d - .72, t + 1.95), (.5, .5, .14), ("g_red", "g_warm", "g_cyan")[k], 0)


def hollow(bm, w, h, d, z=0, x=0, y0=-60, y1=None):
    """Cut the cabin space behind a doorway out of a solid body. y1 is the back wall."""
    cut = plate_bm([(a + x, b + z) for a, b in arch(w, h, 1.7)], y1 - y0)
    bmesh.ops.rotate(cut, cent=(0, 0, 0), matrix=Euler((pi / 2, 0, 0)).to_matrix(), verts=cut.verts)
    bmesh.ops.translate(cut, vec=(0, y1, 0), verts=cut.verts)
    return carve(bm, [(cut, 1)])


def thruster(c, r=1.6, m="white", rot=(0, 0, 0)):
    """Stubby hover engine pointing down, 2.4 r tall."""
    with at(c, rot, r):
        lathe([(0, 1.5), (.55, 1.5), (.95, 1.2), (1, .5), (.92, 0), (.8, -.1)], m)
        tube((0, 0, .55), .98, 1.08, .16, "gunmetal", b=.03)
        lathe([(.81, -.1), (.72, -.06), (.62, .3)], "charcoal", inside=True)
        lathe([(0, .12), (.68, .12)], "g_cyan", inside=True)


def bolts(pts, m="steel", r=.22, rot=(90, 0, 0)):
    for p in pts:
        cyl(p, r, .22, m, rot, .06, 8)


def vent(c, w, h, n=4, m="charcoal", rot=(0, 0, 0)):
    with at(c, rot):
        box((0, 0, 0), (w, .2, h), m, .08)
        for k in range(n):
            box((0, -.14, -h / 2 + h * (k + .5) / n), (w * .84, .14, h / n * .4), "gunmetal", 0)


# --- export ------------------------------------------------------------------------------------------

GOLD = pi * (3 - math.sqrt(5))


def _rays(n):
    return [Vector((cos(GOLD * i) * math.sqrt(1 - z * z), sin(GOLD * i) * math.sqrt(1 - z * z), z)) for i in range(n) for z in [1 - 2 * (i + .5) / n]]


KEEP = None      # a model that somebody can walk into says here which triangles stay although nobody sees them from outside


def shade(tris, ground, reach):
    """Ambient shade 0 to 1 per corner, and whether each triangle can be seen from outside."""
    solid = [t for t in tris if t[2] != "glass"]
    span = max(max(v[i] for p, *_ in tris for v in p) - min(v[i] for p, *_ in tris for v in p) for i in range(3))
    fine = max(1.6, span * .034)              # big scenery does not need small shading steps
    vs = [tuple(v) for p, *_ in solid for v in p]
    fs = [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(solid))]
    if ground is not None:
        k = len(vs)
        vs += [(-900, -900, ground), (900, -900, ground), (900, 900, ground), (-900, 900, ground)]
        fs += [(k, k + 1, k + 2), (k, k + 2, k + 3)]
    bvh = BVHTree.FromPolygons(vs, fs)
    A, S = _rays(36), _rays(180)
    cache = {}

    def occ(p, n):
        key = (round(p.x, 2), round(p.y, 2), round(p.z, 2), round(n.x, 1), round(n.y, 1), round(n.z, 1))
        if key not in cache:
            o, hit, tot = p + n * .3, 0, 0          # skip decals and trim that sit on the surface
            for d in A:
                w = d.dot(n)
                if w > .1:
                    tot += w
                    h = bvh.ray_cast(o, d, reach)
                    if h[0] is not None:
                        hit += w * (1 - .55 * h[3] / reach)
            cache[key] = 1 - hit / tot
        return cache[key]

    def edge(a, b, na, nb):
        """Midpoint when the shade along this edge is not a straight blend, else None. Both neighbours get the same answer."""
        L = (b - a).length
        if L < fine:
            return None
        oa, ob = occ(a, na), occ(b, nb)
        for t in ((.5,) if L < 5 else (.5, .25, .75, .1, .9)):
            if abs(occ(a + (b - a) * t, (na + (nb - na) * t).normalized()) - oa - (ob - oa) * t) > .13:
                return (a + b) / 2, (na + nb).normalized()
        return None

    def refine(p, n, m, g, depth):
        cut = [edge(p[i], p[(i + 1) % 3], n[i], n[(i + 1) % 3]) if depth else None for i in range(3)]
        k = sum(c is not None for c in cut)
        if not k:
            out.append((p, n, m, g, [occ(v, q) for v, q in zip(p, n)]))
            return
        i = next(i for i in range(3) if (cut[i] is not None and (k == 1 or (k == 2 and cut[(i + 1) % 3] is not None) or k == 3)))
        P, N = [p[(i + j) % 3] for j in range(3)], [n[(i + j) % 3] for j in range(3)]
        c = [cut[(i + j) % 3] for j in range(3)]
        V = {0: (P[0], N[0]), 1: (P[1], N[1]), 2: (P[2], N[2]), "a": c[0], "b": c[1], "c": c[2]}
        parts = [(0, "a", 2), ("a", 1, 2)] if k == 1 else [("a", 1, "b"), (0, "a", "b"), (0, "b", 2)] if k == 2 else [(0, "a", "c"), ("a", 1, "b"), ("c", "b", 2), ("a", "b", "c")]
        for t in parts:
            refine([V[j][0] for j in t], [V[j][1] for j in t], m, g, depth - 1)

    out = []
    for p, n, m, g in tris:
        f = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
        c = (p[0] + p[1] + p[2]) / 3
        if ground is not None and f.z < -.97 and c.z < ground + .2:
            continue
        ok = m in ("glass", "warmwall") or KEEP is not None and KEEP(p)      # linings are only seen through a small opening, which the rays can miss
        k = min(9, 2 + int(max((p[1] - p[0]).length, (p[2] - p[1]).length, (p[0] - p[2]).length) / 1.6))      # denser on big faces
        for q in [c] + [c * .012 + (p[0] * a + p[1] * b + p[2] * (k - a - b)) * (.988 / k) for a in range(k + 1) for b in range(k + 1 - a)]:
            if ok:
                break
            for d in S:
                if d.dot(f) > .05 and (ground is None or d.z > -.6) and bvh.ray_cast(q + f * .02, d, 400)[0] is None:
                    ok = True
                    break
        if ok:
            refine([Vector(v) for v in p], [Vector(v) for v in n], m, g, 4 if slot(m) == "Body" else 0)
    return out


def slot(m):
    if m.startswith("g_"):
        return "Glow_" + m[2:]
    return {"glass": "Glass", "wood": "Wood", "woodk": "WoodDark", "cork": "Cork", "desk": "Desk"}.get(m, "Body")


def export(name, out, ground=0, reach=None, grad=.16):
    """Write everything built since the last export as one model."""
    global TRIS
    tris = list(TRIS)
    TRIS.clear()
    P = np.array([[tuple(v) for v in t[0]] for t in tris])
    lo, hi = P.min((0, 1)), P.max((0, 1))
    reach = reach or max(1.5, min(9, float((hi - lo).max()) * .22))
    raw = len(tris)
    tris = shade(tris, ground, reach)
    rows, made = {}, []
    for p, n, m, g, ao in tris:
        s = slot(m)
        if s == "Body":
            made.append(m)
            if ":" in m and m.split(":")[1] not in FAMILIES:
                raise ValueError(f"{name}: {m} is not one of {FAMILIES}")
        for v, k, a in zip(p, n, ao):
            if m in TILED:
                ax = max(range(3), key=lambda i: abs((p[1] - p[0]).cross(p[2] - p[0])[i]))
                u, w = [i for i in range(3) if i != ax]
                if g == u:
                    u, w = w, u
                uvw = (v[u] / TILED[m], v[w] / TILED[m])
                tan = [0, 0, 0]
                tan[u] = 1
            elif s == "Body":
                h = (v.z - lo[2]) / max(hi[2] - lo[2], .01)
                uvw, tan = palette.uv(m, (.44 + .56 * a ** .8) * (1 - grad) + grad * h), (1, 0, 0)
            else:
                uvw, tan = (.5, .5), (1, 0, 0)
            rows.setdefault(s, []).append((v.x, v.z, -v.y, k.x, k.z, -k.y, uvw[0], uvw[1], tan[0], tan[2], -tan[1]))
    names = sorted(set(made))
    ent, blob = {"parts": {}, "raw": raw, "made": {"names": names, "faces": [names.index(m) for m in made]}}, {}      # one per triangle of Body, in order
    for s, r in rows.items():
        A = np.array(r, np.float32)
        a, b = A[:, :3].min(0), A[:, :3].max(0)
        c = (a + b) / 2
        A[:, :3] -= c
        blob[s] = A
        ent["parts"][s] = {"tris": len(A) // 3, "centre": [round(float(x), 4) for x in c], "size": [round(float(x), 4) for x in b - a]}
    C = np.array([p["centre"] for p in ent["parts"].values()])
    Z = np.array([p["size"] for p in ent["parts"].values()])
    a, b = (C - Z / 2).min(0), (C + Z / 2).max(0)
    ent["centre"], ent["size"] = [round(float(x), 4) for x in (a + b) / 2], [round(float(x), 4) for x in b - a]
    ent["tris"] = sum(p["tris"] for p in ent["parts"].values())
    os.makedirs(out, exist_ok=True)
    np.savez_compressed(os.path.join(out, name + ".npz"), **blob)
    with open(os.path.join(out, name + ".json"), "w") as f:
        json.dump(ent, f)
    print("MODEL", name, ent["tris"], "of", raw, {s: p["tris"] for s, p in ent["parts"].items()}, ent["size"], flush=True)


def run(models):
    """Build the models named on the command line, or all of them. Usage: blender -b -P file.py -- <out> [names]"""
    args = sys.argv[sys.argv.index("--") + 1:]
    for name, fn in models.items():
        if len(args) > 1 and name not in args[1:]:
            continue
        rnd.seed(name)
        opts = fn() or {}
        export(name, args[0], **opts)
