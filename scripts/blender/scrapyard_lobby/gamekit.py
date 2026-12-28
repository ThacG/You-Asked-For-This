"""Game-ready version of the concept kit: low segment counts, hidden-face removal, baked atlas, manifest.

Everything is modelled at 1 unit = 1 stud, Z up, front facing -Y. Roblox and Draft read it as Y up, front +Z.
"""
import sys, os, json, struct
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'lobby_v3'))
import kit3, kit
from kit3 import *
from mathutils.bvhtree import BVHTree
import numpy as np

GLOW = {'mintE': 'Rim', 'redE': 'Rim'}            # state light, a separate Neon mesh
GLASS = ('glass', 'glass3', 'glassb')
_add, _lathe, _cyl = kit.add, kit3.lathe, kit.cyl

def seg(r, lo=6, hi=22): return max(lo, min(hi, int(6 + r * 2.6)))
def add(me, c=(0,0,0), rot=(0,0,0), scale=(1,1,1), bev=0, seg=2):
    if bev:
        d = sorted(max(v.co[i] for v in me.vertices) - min(v.co[i] for v in me.vertices) for i in range(3))
        if d[0] < .9 or d[1] < 1.4: bev = 0
    return _add(me, c, rot, scale, bev, 1)
def cyl(c, r, h, m, rot=(0,0,0), b=.05, v=32, r2=None):
    o = _cyl(c, r, h, m, rot, b if b >= .15 and r > 1.2 else 0, v if v < 12 else seg(max(r, r2 or 0)), r2)
    return kit3.fin(o, 40)
def ball(c, s, m, rot=(0,0,0)):
    R_ = max(s); u = 8 if R_ < .7 else 12 if R_ < 2.2 else 16 if R_ < 4.6 else 22; w = max(5, int(u * .6))
    def f(bm): bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=w, radius=1)
    return add(mesh(('ball', u), f, m), c, rot, s)
def torus(c, R, r, m, rot=(0,0,0), n=64):
    n = seg(R, 10, 28); k = 4 if r < .22 else 6
    def f(bm):
        g = [[bm.verts.new(((R+r*math.cos(b))*math.cos(a), (R+r*math.cos(b))*math.sin(a), r*math.sin(b))) for b in [2*pi*j/k for j in range(k)]] for a in [2*pi*i/n for i in range(n)]]
        for i in range(n):
            for j in range(k): bm.faces.new((g[i][j], g[(i+1)%n][j], g[(i+1)%n][(j+1)%k], g[i][(j+1)%k]))
    return add(mesh(('tor', R, r, n, k), f, m), c, rot)
def lathe(pr, m, c=(0,0,0), rot=(0,0,0), scale=(1,1,1), n=40, a=35):
    if len(pr) > 9: pr = [pr[round(i*(len(pr)-1)/8)] for i in range(9)]
    return _lathe(pr, m, c, rot, scale, min(n, seg(max(r for r, _ in pr))), a)
def dome(c, r, m, rot=(0,0,0), scale=(1,1,1), a0=0, a1=90): return lathe(kit3.sph(r, a0, a1, 6 if r > 3 else 4), m, c, rot, scale)
def horn(pts, r0, r1, m, n=12):
    o = _horn(pts, r0, r1, m, n); o.data.bevel_resolution = 1 if max(r0, r1) > .3 else 0
    for s in o.data.splines: s.resolution_u = 3
    return o
_horn = kit3.horn
def text(t, c, size, m, rz=0, up=False, al='CENTER'):
    o = _text(t, c, size, m, rz, up, al); o.data.extrude = 0; o.data.resolution_u = 1; return o
_text = kit.text
for mod in (kit, kit3):
    for n_, f_ in dict(add=add, cyl=cyl, ball=ball, torus=torus, lathe=lathe, dome=dome, horn=horn, text=text).items(): setattr(mod, n_, f_)

GROUPS = {}
def group(name, fn, slot=None):
    """Build fn() far from the others and remember which objects belong to it."""
    before = set(bpy.data.objects); x = len(GROUPS) * 400.0
    with at((x, 0, 0)): fn()
    bpy.context.view_layer.update()
    GROUPS[name] = (x, [o for o in bpy.data.objects if o not in before and o.type in ('MESH', 'CURVE', 'FONT')])

def _tris(o, dg):
    """World-space triangles with corner normals of one evaluated object."""
    ev = o.evaluated_get(dg); me = ev.to_mesh()
    W = ev.matrix_world; N = W.to_3x3().inverted_safe().transposed(); flip = W.determinant() < 0
    me.calc_loop_triangles(); cn = me.corner_normals; vs = [W @ v.co for v in me.vertices]; out = []
    for t in me.loop_triangles:
        l = list(t.loops); l = l[::-1] if flip else l
        p = [vs[me.loops[i].vertex_index] for i in l]
        if (p[1]-p[0]).cross(p[2]-p[0]).length < 1e-6: continue
        out.append((p, [(N @ Vector(cn[i].vector)).normalized() for i in l]))
    ev.to_mesh_clear(); return out

def _dirs(n=40):
    g = pi * (3 - math.sqrt(5)); return [Vector((math.cos(g*i)*math.sqrt(1-z*z), math.sin(g*i)*math.sqrt(1-z*z), z)) for i in range(n) for z in [1-2*(i+.5)/n]]
def prune(tris):
    """Drop triangles that no outside viewer can see."""
    bvh = BVHTree.FromPolygons([tuple(v) for p, _, _ in tris for v in p], [(3*i, 3*i+1, 3*i+2) for i in range(len(tris))]); D = _dirs(); keep = []
    zmin = min(v.z for p, _, _ in tris for v in p)
    for p, n, m in tris:
        f = (p[1]-p[0]).cross(p[2]-p[0]).normalized(); c = (p[0]+p[1]+p[2]) / 3; seen = False
        if f.z < -.97 and c.z < zmin + .3: continue                         # flat underside on the ground
        for q in (c, p[0]*.8+c*.2, p[1]*.8+c*.2, p[2]*.8+c*.2):
            for d in D:
                if d.dot(f) > .06 and d.z > -.5 and bvh.ray_cast(q + f*.012, d, 60)[0] is None: seen = True; break
            if seen: break
        if seen: keep.append((p, n, m))
    return keep

def bake_mat(m, img):
    t = m.node_tree; N, L = t.nodes, t.links; b = N['Principled BSDF']; out = N['Material Output']
    col = tuple(b.inputs['Base Color'].default_value); e = N.new('ShaderNodeEmission')
    if b.inputs['Emission Strength'].default_value >= .9: e.inputs[0].default_value = col
    else:
        def mr(src, a, z, lo, hi):
            n = N.new('ShaderNodeMapRange'); [setattr(n.inputs[i], 'default_value', v) for i, v in ((1, lo), (2, hi), (3, a), (4, z))]; L.new(src, n.inputs[0]); return n.outputs[0]
        g = N.new('ShaderNodeNewGeometry'); no = N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value = .55; no.inputs['Detail'].default_value = 4; L.new(g.outputs['Position'], no.inputs['Vector'])
        ao = N.new('ShaderNodeAmbientOcclusion'); ao.samples = 16; ao.inputs['Distance'].default_value = 1.8
        x = N.new('ShaderNodeMath'); x.operation = 'MULTIPLY'; L.new(mr(no.outputs[0], .84, 1.12, .3, .7), x.inputs[0]); L.new(mr(ao.outputs['AO'], .42, 1.0, .1, .9), x.inputs[1])
        h = N.new('ShaderNodeHueSaturation'); h.inputs['Color'].default_value = col; h.inputs['Saturation'].default_value = 1.05; L.new(x.outputs[0], h.inputs['Value']); L.new(h.outputs[0], e.inputs[0])
    L.new(e.outputs[0], out.inputs[0]); ti = N.new('ShaderNodeTexImage'); ti.image = img; N.active = ti

def export(atlas, out, size=1024, tint=False):
    """Join each group into Body / Rim / Glass, bake one atlas, and write .glb, raw triangles and a manifest entry."""
    os.makedirs(out, exist_ok=True); dg = bpy.context.evaluated_depsgraph_get(); parts = {}; info = {}
    for g, (x, obs) in GROUPS.items():
        rows = {'Body': [], 'Rim': [], 'Glass': []}
        for o in obs:
            m = o.data.materials[0] if o.data.materials else kit.CH; slot = GLOW.get(m.name, 'Glass' if m.name in GLASS else 'Body')
            multi = len(o.data.materials) > 1
            for p, n in _tris(o, dg): rows[slot].append((p, n, m.name))
        raw = sum(map(len, rows.values())); rows['Body'] = prune(rows['Body'])
        for s, tr in rows.items():
            if not tr: continue
            me = bpy.data.meshes.new(g + '_' + s); ms = sorted({m for _, _, m in tr})
            me.from_pydata([v for p, _, _ in tr for v in p], [], [(3*i, 3*i+1, 3*i+2) for i in range(len(tr))]); [me.materials.append(bpy.data.materials[m]) for m in ms]
            me.polygons.foreach_set('material_index', [ms.index(m) for _, _, m in tr]); me.polygons.foreach_set('use_smooth', [True]*len(tr))
            me.normals_split_custom_set([tuple(v) for _, n, _ in tr for v in n]); o = bpy.data.objects.new(g + '_' + s, me); COL.objects.link(o); parts[(g, s)] = o
        info[g] = raw
    for g, (x, obs) in GROUPS.items():
        for o in obs: bpy.data.objects.remove(o, do_unlink=True)
    body = [o for (g, s), o in parts.items() if s == 'Body']; img = None
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in body]; bpy.context.view_layer.objects.active = body[0]
    for o in body: o.data.uv_layers.new(name='UV')
    for (g, s), o in parts.items():
        if s != 'Body': o.data.uv_layers.new(name='UV')
    if not tint:
        for o in body:                                                       # weld per part so islands stay whole
            bm = bmesh.new(); bm.from_mesh(o.data)
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=.0004, use_sharp_edge_from_normals=False)
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.0025, area_weight=.3); bpy.ops.object.mode_set(mode='OBJECT')
        img = bpy.data.images.new(atlas, size, size); used = {m.name for o in body for m in o.data.materials}
        for m in used: bake_mat(bpy.data.materials[m], img)
        for (g, s), o in parts.items(): o.hide_render = s != 'Body'
        sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = False; sc.render.bake.margin = 6
        bpy.ops.object.bake(type='EMIT'); img.filepath_raw = os.path.join(out, atlas + '.png'); img.file_format = 'PNG'; img.save()
    fm = bpy.data.materials.new('Painted'); fm.use_nodes = True; nt = fm.node_tree; bs = nt.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .6
    if img: ti = nt.nodes.new('ShaderNodeTexImage'); ti.image = img; nt.links.new(ti.outputs[0], bs.inputs['Base Color'])
    man = {}
    for g, (x, _) in GROUPS.items():
        obs = {s: o for (n, s), o in parts.items() if n == g}; ent = {'atlas': None if tint else atlas, 'raw_tris': info[g], 'parts': {}}; blob = {}
        for s, o in obs.items():
            me = o.data; me.transform(Matrix.Translation((-x, 0, 0)))
            if s == 'Body' and not tint: me.materials.clear(); me.materials.append(fm)
            me.calc_loop_triangles(); cn = me.corner_normals; uv = me.uv_layers[0].data; n = len(me.loop_triangles); A = np.zeros((n*3, 8), np.float32)
            for i, t in enumerate(me.loop_triangles):
                for j, l in enumerate(t.loops): v = me.vertices[me.loops[l].vertex_index].co; q = cn[l].vector; w = uv[l].uv; A[3*i+j] = (v.x, v.z, -v.y, q.x, q.z, -q.y, w.x, 1-w.y)
            lo, hi = A[:, :3].min(0), A[:, :3].max(0); c = (lo+hi)/2; A[:, :3] -= c; blob[s] = A
            ent['parts'][s] = {'tris': n, 'centre': [round(float(k), 4) for k in c], 'size': [round(float(k), 4) for k in hi-lo]}
        np.savez(os.path.join(out, g + '.npz'), **blob); ent['tris'] = sum(p['tris'] for p in ent['parts'].values())
        lo = np.min([np.array(p['centre'])-np.array(p['size'])/2 for p in ent['parts'].values()], 0); hi = np.max([np.array(p['centre'])+np.array(p['size'])/2 for p in ent['parts'].values()], 0)
        ent['centre'] = [round(float(k), 4) for k in (lo+hi)/2]; ent['size'] = [round(float(k), 4) for k in hi-lo]; man[g] = ent
        bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in obs.values()]; bpy.context.view_layer.objects.active = obs['Body']
        bpy.ops.export_scene.gltf(filepath=os.path.join(out, g + '.glb'), use_selection=True, export_apply=False, export_yup=True)
        print('MODEL', g, 'tris', ent['tris'], 'raw', info[g], {s: p['tris'] for s, p in ent['parts'].items()}, 'size', ent['size'], flush=True)
    json.dump(man, open(os.path.join(out, atlas + '.manifest.json'), 'w'), indent=1); GROUPS.clear()
