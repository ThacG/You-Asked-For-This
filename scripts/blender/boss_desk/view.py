"""Review render of exported models. Usage: blender -b -P view.py -- <models> <textures> <out.png> <spacing> <turn> <name>..."""
import json
import math
import sys

import bpy
import numpy as np
from mathutils import Vector

models, tex, out, sp, turn, *names = sys.argv[sys.argv.index("--") + 1:]
sp, turn = float(sp), float(turn)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
GLOW = {"state": (.15, 1, .6), "warm": (1, .62, .22), "cyan": (.2, .75, 1), "red": (1, .12, .1), "pink": (1, .25, .6), "violet": (.45, .25, 1), "yellow": (1, .7, .1), "mint": (.15, 1, .6), "torch": (1, .9, .6), "fire": (1, .3, .04), "iceA": (.6, .9, 1), "iceB": (.2, .58, 1), "iceC": (.06, .26, .8), "core": (.12, .5, 1)}


def mat(slot):
    m = bpy.data.materials.get(slot)
    if m:
        return m
    m = bpy.data.materials.new(slot)
    m.use_nodes = True
    m.use_backface_culling = True             # Roblox hides back faces too
    t = m.node_tree
    b = t.nodes["Principled BSDF"]
    if slot.startswith("Glow_"):
        c = GLOW[slot[5:]]
        b.inputs["Base Color"].default_value = (*c, 1)
        b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = (*c, 1), 1.1 if slot[5:8] in ("ice", "cor") else 3.2
    elif slot == "Glass":
        b.inputs["Base Color"].default_value, b.inputs["Alpha"].default_value, b.inputs["Roughness"].default_value = (.8, .95, 1, 1), .16, .05
        m.surface_render_method = "BLENDED"
    else:
        base = {"Body": "Palette", "Wood": "Wood", "WoodDark": "WoodDark", "Cork": "Cork", "Desk": "Desk"}[slot]
        for suffix, port in (("", "Base Color"), ("Rough", "Roughness"), ("Metal", "Metallic")):
            try:
                i = t.nodes.new("ShaderNodeTexImage")
                i.image = bpy.data.images.load(f"{tex}/{base}{suffix}.png", check_existing=True)
                if suffix:
                    i.image.colorspace_settings.name = "Non-Color"
                t.links.new(i.outputs[0], b.inputs[port])
            except RuntimeError:
                pass
    return m


cols = math.ceil(math.sqrt(len(names))) if len(names) > 3 else len(names)
top = 0
for i, n in enumerate(names):
    e, z = json.load(open(f"{models}/{n}.json")), np.load(f"{models}/{n}.npz")
    root = bpy.data.objects.new(n, None)
    sc.collection.objects.link(root)
    root.location = ((i % cols - (cols - 1) / 2) * sp, (i // cols) * sp, 0)
    root.rotation_euler.z = math.radians(turn)
    top = max(top, e["centre"][1] + e["size"][1] / 2)
    for s in z.files:
        A = z[s]
        c = e["parts"][s]["centre"]
        v = np.stack([A[:, 0] + c[0], -(A[:, 2] + c[2]), A[:, 1] + c[1]], 1)
        me = bpy.data.meshes.new(n + s)
        me.from_pydata(v.tolist(), [], [(3 * k, 3 * k + 1, 3 * k + 2) for k in range(len(v) // 3)])
        me.uv_layers.new(name="UV").data.foreach_set("uv", np.stack([A[:, 6], 1 - A[:, 7]], 1).ravel())
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        me.normals_split_custom_set([(a, -c_, b_) for a, b_, c_ in A[:, 3:6].tolist()])
        me.materials.append(mat(s))
        o = bpy.data.objects.new(n + s, me)
        o.parent = root
        sc.collection.objects.link(o)
w = bpy.data.worlds.new("w")
sc.world = w
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (.22, .17, .42, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = .75
for e, col, r in ((4.2, (1, .78, .5), (.8, 0, -.6)), (.8, (.5, .5, 1), (1.0, 0, 2.4))):
    s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    s.data.energy, s.data.color, s.rotation_euler = e, col, r
    sc.collection.objects.link(s)
bpy.ops.mesh.primitive_plane_add(size=900)
g = bpy.data.materials.new("floor")
g.use_nodes = True
g.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.17, .1, .07, 1)
g.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .45
bpy.context.object.data.materials.append(g)
rows = math.ceil(len(names) / cols)
W, H = cols * sp, (rows - 1) * sp
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
sc.collection.objects.link(cam)
t = Vector((0, H * .42, top * .42))
D = max(W * 1.25, H * 1.75, top * 2.3) if sp else top * 2.2
cam.location = t + Vector((D * .22, -D * 1.0, D * (.38 + .12 * (rows > 1))))
cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.data.lens, cam.data.clip_end = 40, 5000
sc.camera = cam
sc.render.engine = "BLENDER_EEVEE"
sc.eevee.taa_render_samples = 16
sc.eevee.use_raytracing = False
sc.render.resolution_x, sc.render.resolution_y = 1280, 800
sc.view_settings.view_transform = "AgX"
sc.render.filepath = out
bpy.ops.render.render(write_still=True)
