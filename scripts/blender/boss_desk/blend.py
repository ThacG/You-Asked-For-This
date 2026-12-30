"""Puts built models into one .blend at their real size (1 metre is 1 stud), to open, look at and measure through the Blender MCP.

    make.sh blend <out name> <gap> <Name>..."""
import json
import os
import sys

import bpy
import numpy as np

base, out, gap, *names = sys.argv[sys.argv.index("--")+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene


def mat(slot, sheet):
    key = slot if slot != "Body" else sheet or "Palette"
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = m.use_backface_culling = True
    t, b = m.node_tree, m.node_tree.nodes["Principled BSDF"]
    for suffix, port in (("color", "Base Color"), ("rough", "Roughness"), ("metal", "Metallic"), ("normal", "Normal")):
        path = f"{base}/baked/textures/{sheet}_{suffix}.png" if sheet else f"{base}/textures/{key}{'' if suffix == 'color' else suffix.title()}.png"
        if slot != "Body" or not os.path.exists(path):
            continue
        i = t.nodes.new("ShaderNodeTexImage")
        i.image = bpy.data.images.load(path, check_existing=True)
        socket = i.outputs[0]
        if suffix != "color":
            i.image.colorspace_settings.name = "Non-Color"
        if suffix == "normal":
            n = t.nodes.new("ShaderNodeNormalMap")
            t.links.new(socket, n.inputs["Color"])
            socket = n.outputs[0]
        t.links.new(socket, b.inputs[port])
    return m


x = 0
for n in names:
    root = f"{base}/baked/models" if os.path.exists(f"{base}/baked/models/{n}.json") else f"{base}/models"
    e, z = json.load(open(f"{root}/{n}.json")), np.load(f"{root}/{n}.npz")
    x += e["size"][0]/2
    for s in z.files:
        a = z[s]
        p = (a[:, :3]+e["parts"][s]["centre"])[:, [0, 2, 1]]*[1, -1, 1]
        _, first, back = np.unique(np.round(p, 3), axis=0, return_index=True, return_inverse=True)   # corners that meet are one point
        me = bpy.data.meshes.new(n)
        me.from_pydata(p[first].tolist(), [], back.reshape(-1, 3).tolist())
        me.uv_layers.new(name="UV").data.foreach_set("uv", np.stack([a[:, 6], 1-a[:, 7]], 1).astype("f").ravel())
        me.polygons.foreach_set("use_smooth", [True]*len(me.polygons))
        me.normals_split_custom_set((a[:, [3, 5, 4]]*[1, -1, 1]).tolist())
        me.materials.append(mat(s, e.get("sheet")))
        o = bpy.data.objects.new(n if len(z.files) == 1 else f"{n}.{s}", me)
        o.location.x = x
        sc.collection.objects.link(o)
    x += e["size"][0]/2+float(gap)
bpy.ops.wm.save_as_mainfile(filepath=out, compress=True)
