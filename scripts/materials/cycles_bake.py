"""Headless Cycles worker. One linear bake carries bevel X/Y and occlusion."""
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

folder = Path(sys.argv[sys.argv.index("--")+1])
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.samples = 2
scene.cycles.max_bounces = 2
prefs = bpy.context.preferences.addons["cycles"].preferences
if "--cpu" not in sys.argv and any(d.type == "OPTIX" for d in prefs.get_devices_for_type("OPTIX")):
    prefs.compute_device_type = "OPTIX"
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    scene.cycles.device = "GPU"
    print("OptiX", flush=True)
else:
    print("Cycles CPU", flush=True)


def material(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    return m, m.node_tree.nodes, m.node_tree.links.new


def shader():
    m, nodes, link = material("Relief")
    image = bpy.data.images.new("Linear", 1024, 1024, float_buffer=True, alpha=True)
    image.colorspace_settings.name = "Non-Color"
    target = nodes.new("ShaderNodeTexImage")
    target.image = image
    bevel = nodes.new("ShaderNodeBevel")
    bevel.samples = 5
    bevel.inputs["Radius"].default_value = .055
    ao = nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 8
    ao.inputs["Distance"].default_value = .72
    rgb = nodes.new("ShaderNodeCombineXYZ")
    link(ao.outputs["AO"], rgb.inputs[2])
    for i, attr in enumerate(("U", "V")):
        axis = nodes.new("ShaderNodeAttribute")
        axis.attribute_name = attr
        dp = nodes.new("ShaderNodeVectorMath")
        dp.operation = "DOT_PRODUCT"
        link(bevel.outputs[0], dp.inputs[0])
        link(axis.outputs["Vector"], dp.inputs[1])
        bias = nodes.new("ShaderNodeMath")
        bias.operation = "MULTIPLY_ADD"
        bias.inputs[1].default_value = bias.inputs[2].default_value = .5
        link(dp.outputs["Value"], bias.inputs[0])
        link(bias.outputs[0], rgb.inputs[i])
    emit = nodes.new("ShaderNodeEmission")
    link(rgb.outputs[0], emit.inputs[0])
    link(emit.outputs[0], nodes["Material Output"].inputs[0])
    nodes.active = target
    return m, image


def mesh(name, p, faces, n, uv, mat):
    me = bpy.data.meshes.new(name)
    me.from_pydata(p.tolist(), [], faces.tolist())
    me.uv_layers.new(name="Atlas").data.foreach_set("uv", uv.astype("f").ravel())
    me.polygons.foreach_set("use_smooth", np.ones(len(faces), bool))
    me.normals_split_custom_set(n.reshape(-1,3).tolist())
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def bake(file, mat, image):
    with np.load(file) as data:
        side = int(data["side"])
        if image.size[0] != side:
            image.scale(side, side)
        ob = mesh("Batch", data["p"], data["f"], data["n"], data["uv"], mat)
        for key, values in (("U", data["t"]), ("V", np.cross(data["n"], data["t"]))):
            a = ob.data.attributes.new(key, "FLOAT_VECTOR", "CORNER")
            a.data.foreach_set("vector", values.astype("f").ravel())
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.bake(type="EMIT", margin=0, use_clear=True)
    px = np.empty((side,side,4), np.float32)
    image.pixels.foreach_get(px.ravel())
    if not np.any(px[:,:,:2]):
        raise RuntimeError("Empty Cycles bake")
    np.save(file.with_suffix(".npy"), px)
    bpy.data.meshes.remove(ob.data)
    print("BAKED", file.stem, flush=True)


if "--look" in sys.argv:
    from runpy import run_path
    run_path(str(Path(__file__).with_name("review.py")), init_globals=globals())
else:
    mat, image = shader()
    for file in sorted(folder.glob("job*.npz")):
        bake(file, mat, image)
