"""Soft, chunky forms such as bones, boulders, clay and faces, for models that are built after a picture.

A shape is a function that takes points (n, 3) and gives back how far they are outside. Blend shapes with join and cut, then call
sculpt, which turns them into a mesh with few triangles and with the normals of the smooth form. Studs, Z up, front -Y."""
import bmesh
import bpy
import numpy as np
import openvdb
from mathutils import Matrix, Vector, Euler

import kit
from kit import rad, rnd


def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.maximum(k-np.abs(a-b), 0)/k
    return np.minimum(a, b)-h*h*k*.25


def join(*shapes, k=.6):
    def f(p):
        d = shapes[0](p)
        for s in shapes[1:]:
            d = smin(d, s(p), k)
        return d
    return f


def cut(base, *cutters, k=.35):
    def f(p):
        d = base(p)
        for s in cutters:
            d = -smin(-d, s(p), k)
        return d
    return f


def both(a, b, k=.35):
    return lambda p: -smin(-a(p), -b(p), k)


def turned(c, rot):
    m = np.array(Euler([rad(r) for r in rot]).to_matrix(), np.float32)
    c = np.array(c, np.float32)
    return lambda p: (p-c) @ m


def ball(c, r, rot=(0, 0, 0)):
    """An ellipsoid with the radii r."""
    go, r = turned(c, rot), np.array((r, r, r) if np.isscalar(r) else r, np.float32)
    def f(p):
        q = go(p)
        a = np.linalg.norm(q/r, axis=1)
        return a*(a-1)/np.maximum(np.linalg.norm(q/(r*r), axis=1), 1e-6)
    return f


def block(c, size, r=.4, rot=(0, 0, 0)):
    go, h = turned(c, rot), np.array(size, np.float32)/2-r
    def f(p):
        q = np.abs(go(p))-h
        return np.linalg.norm(np.maximum(q, 0), axis=1)+np.minimum(q.max(1), 0)-r
    return f


def rod(a, b, ra, rb=None):
    """A bone or branch between two points, thinner or thicker at the other end."""
    a, b = np.array(a, np.float32), np.array(b, np.float32)
    ab, rb = b-a, ra if rb is None else rb
    def f(p):
        t = np.clip((p-a) @ ab/(ab @ ab), 0, 1)
        return np.linalg.norm(p-a-t[:, None]*ab, axis=1)-(ra+(rb-ra)*t)
    return f


def path(pts, radii, k=.3):
    radii = [radii]*len(pts) if np.isscalar(radii) else radii
    return join(*(rod(pts[i], pts[i+1], radii[i], radii[i+1]) for i in range(len(pts)-1)), k=k)


def limb(pts, radii, furrows=0, depth=.16, wind=1.2):
    """A branch along a line, with bark in long furrows that wind around it. Without furrows a smooth bone."""
    pts, radii = np.array(pts, np.float32), np.array(radii, np.float32)
    a, ab = pts[:-1], pts[1:]-pts[:-1]
    long = np.linalg.norm(ab, axis=1)
    before = np.concatenate([[0], np.cumsum(long)[:-1]])
    low, top = pts.min(0)-radii.max()-.5, pts.max(0)+radii.max()+.5
    def f(p):                                    # far away the distance to its box is enough, and much quicker
        away = np.linalg.norm(np.maximum(np.maximum(low-p, p-top), 0), axis=1)
        here = away == 0
        out = away+.5
        if here.any():
            out[here] = near(p[here])
        return out.astype(np.float32)
    def near(p):
        best = None
        for i in range(len(a)):
            t = np.clip((p-a[i]) @ ab[i]/(ab[i] @ ab[i]), 0, 1)
            out = p-a[i]-t[:, None]*ab[i]
            far, r = np.linalg.norm(out, axis=1), radii[i]+(radii[i+1]-radii[i])*t
            if furrows:
                way = ab[i]/long[i]
                side = np.cross(way, (0, 1, 0) if abs(way[1]) < .8 else (1, 0, 0))
                side = (side/np.linalg.norm(side)).astype(np.float32)
                turn = np.arctan2(out @ np.cross(way, side).astype(np.float32), out @ side)
                along = before[i]+t*long[i]
                r = r*(1+depth*.4-depth*np.abs(np.sin(turn*furrows/2+along*wind))-depth*.35*np.abs(np.sin(turn*(furrows/2+2)-along*.7+1)))
            d = far-r
            best = d if best is None else np.minimum(best, d)
        return best
    return f


def pipe(c, r, h, axis=2, r2=None):
    """A drum along an axis."""
    c, o, r2 = np.array(c, np.float32), [i for i in range(3) if i != axis], r if r2 is None else r2
    def f(p):
        q = p-c
        t = np.clip(q[:, axis]/h+.5, 0, 1)
        d = np.stack([np.linalg.norm(q[:, o], axis=1)-(r+(r2-r)*t), np.abs(q[:, axis])-h/2], 1)
        return np.minimum(d.max(1), 0)+np.linalg.norm(np.maximum(d, 0), axis=1)
    return f


def boulder(c, size, faces=12, k=.35, square=.5, rot=(0, 0, 0)):
    """A stone with flat chipped sides and round edges. square 1 is nearly a block."""
    go, h = turned(c, rot), np.array(size)/2
    ns = [np.array(n, float) for n in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]
    planes = []
    for n in ns:
        axis = int(np.argmax(np.abs(n)))        # the big sides of a flat stone lean less, or it would grow thicker
        m = n+np.array([rnd.uniform(-.13, .13) for _ in range(3)])*np.minimum(1, h[axis]/h)
        planes.append((m/np.linalg.norm(m), rnd.uniform(.9, 1)))
    for i in range(faces):
        z = 1-2*(i+.5)/faces
        a = i*2.39996+rnd.uniform(-.4, .4)
        m = np.array([np.cos(a)*(1-z*z)**.5, np.sin(a)*(1-z*z)**.5, z])
        planes.append((m, rnd.uniform(.86, .97)))
    out = []
    for i, (n, w) in enumerate(planes):
        hard = h[i//2]+.35*(np.abs(n) @ h-np.abs(n[i//2])*h[i//2]) if i < 6 else (np.linalg.norm(n*h)*(1-square)+(np.abs(n) @ h)*square)
        out.append((n.astype(np.float32), np.float32(hard*w)))
    def f(p):
        q = go(p)
        d = q @ out[0][0]-out[0][1]
        for n, w in out[1:]:
            d = -smin(-d, -(q @ n-w), k)
        return d
    return f


def rough(shape, amount, scale, seed=0):
    """Uneven, as if weather had been at it."""
    g = np.random.default_rng(seed+99)
    waves = [(g.normal(size=3).astype(np.float32)*2.2/scale, g.uniform(0, 6.28)) for _ in range(7)]
    def f(p):
        return shape(p)+amount*sum(np.sin(p @ w+o) for w, o in waves)/3
    return f


def tilted(shape, pivot, rot):
    """The whole form turned around a point."""
    pivot, m = np.array(pivot, np.float32), np.array(Euler([rad(r) for r in rot]).to_matrix(), np.float32)
    return lambda p: shape((p-pivot) @ m+pivot)


def strata(shape, step, depth, seed=0):
    """Rock in layers: each one stands out by a different amount, with a joint between them."""
    g = np.random.default_rng(seed+7)
    out = (g.uniform(-1, 1, 64)*depth).astype(np.float32)
    def f(p):
        z = p[:, 2]/step+.3*np.sin(p[:, 0]*.21+seed)+.24*np.sin(p[:, 1]*.27+1)+8
        i = np.floor(z).astype(int).clip(0, 62)
        t = z-i
        mix = np.clip((t-.9)/.1, 0, 1)
        return shape(p)+out[i]*(1-mix)+out[i+1]*mix+depth*.55*np.exp(-((t-.95)/.07)**2)
    return f


def courses(shape, joints, depth, wide=.16, seed=0):
    """Blocks on top of each other. joints: the heights where they meet. Every block stands out by its own amount."""
    out = (np.random.default_rng(seed+31).uniform(-1, 1, len(joints)+1)*depth*.6).astype(np.float32)
    lines = np.array(sorted(joints), np.float32)
    def f(p):
        z = p[:, 2]
        near = np.abs(z[:, None]-lines[None]).min(1)
        return shape(p)+out[np.searchsorted(lines, z)]+depth*np.exp(-(near/wide)**2)
    return f


def masonry(shape, long, high, depth, wide=.16, seed=0):
    """A wall of big blocks, each row moved by half a block. Works on walls that face x or y."""
    g = np.random.default_rng(seed+17)
    shift, out = g.uniform(-.12, .12, 64)*long, (g.uniform(-1, 1, 512)*depth*.5).astype(np.float32)
    def f(p):
        row = np.floor(p[:, 2]/high).astype(int)
        dz = np.abs(p[:, 2]/high-np.round(p[:, 2]/high))*high
        slide = (row % 2)*long*.5+shift[row % 64]
        d = shape(p)
        side = np.abs(p[:, 0])/18 > np.abs(p[:, 1]-2.6)/15.6      # which wall this is
        run = np.where(side, p[:, 1], p[:, 0])+slide
        at = np.floor(run/long).astype(int)
        dx = np.abs(run/long-np.round(run/long))*long
        return d+out[(row*37+at*11+side*5) % 512]+depth*np.maximum(np.exp(-(dz/wide)**2), np.exp(-(dx/wide)**2))
    return f


def touch(shape, at, way, far=16):
    """Where a line that starts at a point outside first meets the shape. None if it misses."""
    way = np.array(way, np.float32)/np.linalg.norm(way)
    line = np.array(at, np.float32)+np.arange(0, far, .02, dtype=np.float32)[:, None]*way
    inside = np.flatnonzero(shape(line) < 0)
    return tuple(map(float, line[inside[0]])) if len(inside) else None


def sculpt(shape, lo, hi, m, tris=2000, fine=96, bands=(), flat=0, keep=None, tone=None, lines=()):
    """Mesh a shape inside the box lo..hi. tone: gives the material for a point, for example a dark one inside a hole. bands: [(point, normal, material)] colours what lies beyond a plane, with a clean line.
    lines: functions of points that change sign where two colours of tone meet. Corners move onto them, so the colours meet in a smooth line."""
    lo, hi = np.array(lo, np.float32), np.array(hi, np.float32)
    step = float((hi-lo).max())/fine
    n = np.ceil((hi-lo)/step).astype(int)+3
    axes = [lo[i]-step+np.arange(n[i], dtype=np.float32)*step for i in range(3)]
    d = np.empty(n, np.float32)
    yz = np.stack(np.meshgrid(axes[1], axes[2], indexing="ij"), -1).reshape(-1, 2)
    for i in range(0, n[0], 8):
        xs = axes[0][i:i+8]
        p = np.concatenate([np.repeat(xs, len(yz))[:, None], np.tile(yz, (len(xs), 1))], 1).astype(np.float32)
        d[i:i+len(xs)] = shape(p).reshape(len(xs), n[1], n[2])
    for i in range(3):       # closed where the box ends
        for j in (0, -1):
            at = [slice(None)]*3
            at[i] = j
            d[tuple(at)] = np.maximum(d[tuple(at)], step*.5)
    grid = openvdb.FloatGrid(step*4)
    grid.copyFromArray(np.clip(d, -step*4, step*4))
    pts, tri, quads = grid.convertToPolygons(0, 0)
    pts = pts*step+lo-step
    faces = [tuple(int(v) for v in f) for f in np.concatenate([quads[:, [0, 1, 2]], quads[:, [0, 2, 3]]] + ([tri] if len(tri) else []))]
    me = bpy.data.meshes.new("form")
    me.from_pydata([tuple(map(float, v)) for v in pts], [], faces)
    ob = bpy.data.objects.new("form", me)
    bpy.context.collection.objects.link(ob)
    mod = ob.modifiers.new("less", "DECIMATE")
    mod.ratio = min(1, tris/len(faces))
    dg = bpy.context.evaluated_depsgraph_get()
    bm = bmesh.new()
    bm.from_mesh(ob.evaluated_get(dg).to_mesh())
    ob.evaluated_get(dg).to_mesh_clear()
    bpy.data.meshes.remove(me)
    for at, normal, _ in bands:
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=at, plane_no=normal, dist=step*.2)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=step*.16)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=step*.12)       # slivers cannot hold a surface
    bmesh.ops.triangulate(bm, faces=bm.faces)
    seen, crumbs = set(), []                      # tiny bits that came off along a groove
    for v in bm.verts:
        if v not in seen:
            seen.add(v)
            part = [v]
            for q in part:
                for e in q.link_edges:
                    o = e.other_vert(q)
                    if o not in seen:
                        seen.add(o)
                        part.append(o)
            if len(part) < min(40, len(bm.verts)*.04):
                crumbs += part
    bmesh.ops.delete(bm, geom=crumbs, context="VERTS")
    bm.verts.index_update()
    moved = set()
    for line in lines:
        value = line(np.array([v.co for v in bm.verts], np.float32))
        near = {}
        for edge in bm.edges:
            a, b = edge.verts
            x, y = value[a.index], value[b.index]
            if x*y < 0:
                t = float(x/(x-y))
                v, o, t = (a, b, t) if t < .5 else (b, a, 1-t)
                way = (o.co-v.co)*t
                if v not in moved and (v not in near or way.length < near[v].length):
                    near[v] = way
        for v, way in near.items():
            v.co += way
        moved |= near.keys()
    co = np.array([v.co for v in bm.verts], np.float32)
    e = step*(1+flat)
    grad = np.stack([shape(co+np.eye(3, dtype=np.float32)[i]*e)-shape(co-np.eye(3, dtype=np.float32)[i]*e) for i in range(3)], 1)
    grad /= np.maximum(np.linalg.norm(grad, axis=1), 1e-6)[:, None]
    # From volume to mesh the sides may be the wrong way round, so compare with the form.
    order = [[v.index for v in f.verts] for f in bm.faces]
    cross = np.array([np.cross(co[b]-co[a], co[c]-co[a]) for a, b, c in order])
    if (cross*grad[[o[0] for o in order]]).sum() < 0:
        order, cross = [o[::-1] for o in order], -cross
    M = kit.STACK[-1]
    N = M.to_3x3().inverted_safe().transposed()
    mirrored = M.determinant() < 0
    for o, c in zip(order, cross):
        size = np.linalg.norm(c)
        if size < max(np.linalg.norm(co[o]-co[o[1:]+o[:1]], axis=1))*step*.03:
            continue
        mid, face, paint = co[o].mean(0), c/size, m
        if keep and not keep(mid):
            continue
        for at, normal, other in bands:
            if (mid-np.array(at)) @ np.array(normal) > 0:
                paint = other
        paint = tone(mid) or paint if tone else paint
        ns = []
        for i in o:
            g = grad[i]
            ns.append(g if g @ face > .25 else face)
        if mirrored:
            o, ns = o[::-1], ns[::-1]
        kit.TRIS.append(([M @ Vector(co[i].tolist()) for i in o], [(N @ Vector(k.tolist())).normalized() for k in ns], paint, None))
    bm.free()
